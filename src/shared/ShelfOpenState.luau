--!strict
-- État d'ouverture d'un colis sur son rayon (liaison L-112, Features.ShelfOpen) : ce que le serveur
-- (StoreHeistService) pose sur le colis et sur l'objet sorti, et la façon de le lire, commun au serveur et au
-- client (ShelfOpenController). Même principe que Shared/WitnessGauge : aucun remote vers le client et aucun
-- flux réseau pendant que la chance monte ; le serveur écrit les attributs une fois, chaque client calcule
-- (heure du serveur : Workspace:GetServerTimeNow des deux côtés). Valeurs : Config/ShelfOpen.
--
-- Posé par le serveur sur le Model du colis du rayon (tag ShelfBox), jamais enregistré dans la place :
--   BoxRarity (texte)         rareté de la CAISSE (Id de Config/Rarities), posée à la mise en rayon (vague 32,
--                             règle de Cantin du 2026-11-13) : son modèle BOX_<Rareté> et la seule ligne
--                             visible de son étiquette BB_Box. Ce n'est pas la rareté de l'objet : le
--                             contenu (objet, rareté, mutation, taille) n'existe pas avant la sortie, il est
--                             tiré à ShelfRevealAt dans Config/ShelfOpen.BoxRarityOdds[BoxRarity], avec la
--                             chance. Aucun attribut ItemId, Rarity ni Mutation* n'est posé sur un colis.
--   ShelfOpenState (texte)    absent = fermé ; "Opening" = rabats puis chance qui monte ; "Revealed" = l'objet
--                             est sorti (le colis disparaît alors, l'objet prend sa place).
--   ShelfOpenBy (nombre)      UserId de l'ouvreur.
--   ShelfOpenAt (nombre)      heure du serveur du lancement de l'ouverture.
--   ShelfLuck (nombre ≥ 1)    chance tirée par le serveur (la valeur finale du compteur « ×N LUCK »).
--   ShelfRevealAt (nombre)    heure du serveur de la sortie de l'objet = ShelfOpenAt + revealDelay(ShelfLuck).
--                             Le serveur peut l'avancer (police appelée pendant la montée) : le client
--                             relit l'attribut à chaque changement, la chance affichée s'arrête alors là.
--
-- L'objet sorti : un Model créé par le serveur à la place du colis, tourné comme le ShelfSlot, avec le tag
-- ItemTag et ces attributs (le contenu n'est jamais visible avant ShelfRevealAt : 5.7) :
--   SlotId (texte)            l'id à renvoyer dans GrabItem, le même que celui du colis (« <StoreId>/03 ») ;
--   Slot (texte), Tier (texte), Landed (booléen)  comme sur un colis du rayon : nom du ShelfSlot, type du
--                             colis d'origine (son temps de prise), false tant qu'un objet rendu vole ;
--   ItemId, Rarity (texte)    l'objet et sa rareté, tirés à la sortie (table de la caisse et chance) ;
--   MutationSize, MutationEffect (texte, absents sans mutation) : tirées à la sortie ;
--   Income (nombre)           $/s de l'objet, pour BB_Item ;
--   ShelfLuck (nombre)        la chance tirée, recopiée ;
--   ShelfReservedBy (nombre)  UserId de l'ouvreur ;
--   ShelfReservedUntil (nombre) heure du serveur jusqu'à laquelle seul l'ouvreur peut le prendre.

local ShelfOpen = require(script.Parent:WaitForChild("Config"):WaitForChild("ShelfOpen"))

local ShelfOpenState = {}

ShelfOpenState.ItemTag = "ShelfItem"
ShelfOpenState.BoxRarityAttribute = "BoxRarity" -- vague 32 : rareté de la caisse, sur le colis du rayon
ShelfOpenState.StateAttribute = "ShelfOpenState"
ShelfOpenState.ByAttribute = "ShelfOpenBy"
ShelfOpenState.AtAttribute = "ShelfOpenAt"
ShelfOpenState.LuckAttribute = "ShelfLuck"
ShelfOpenState.RevealAtAttribute = "ShelfRevealAt"
-- 05/12 (Cantin ; Features.TruckBoxZoneLuck) : zone de l'échelle d'affichage de la luck (Shared/ZoneLuckScale) d'un colis
-- de camion ou de fourgon, posée par le serveur avec les autres, avant ShelfOpenState ; absente : la vraie chance affichée.
ShelfOpenState.LuckZoneAttribute = "ShelfLuckZone"
ShelfOpenState.ReservedByAttribute = "ShelfReservedBy"
ShelfOpenState.ReservedUntilAttribute = "ShelfReservedUntil"

-- Vague 62 (Config/ShelfOpen.Reveal) : pendant la cinématique d'un colis (remotes
-- RevealStarted et RevealEnded), le serveur ne pose AUCUN des attributs ci-dessus sur le colis (a204 :
-- l'ouverture d'avant ne doit pas jouer chez le client par-dessus la cinématique) ; à la fin, le colis disparaît
-- et l'objet est porté par l'ouvreur. Sur le Player de l'ouvreur, de RevealStarted à RevealEnded :
-- RevealProtected = true (ProtectedAttribute) : vigiles figés pour lui, ni coup de batte, ni capture (GuardService, BatService) ; absent sinon.
-- Sur le magasin (Model tagué NPCStore) : plafond cassé par un gros objet (classe Large ou Colossal),
-- remis à false après Config/ShelfOpen.Reveal.CeilingRepairSeconds s ; visuel côté client (a204).
ShelfOpenState.CeilingAttribute = "CeilingBroken"
ShelfOpenState.ProtectedAttribute = "RevealProtected"
-- a421 (L-316) : sur le Model du colis, de RevealStarted à RevealEnded : RevealId (texte) = id de la cinématique (celui
-- des remotes). Il ne lance rien chez le client (ShelfOpenController ne le lit pas) : colis occupé, pas d'invite « Open »
-- (HeistController) ; tout contour ou étiquette posé hors du colis doit s'éteindre aussi tant qu'il est là.
ShelfOpenState.RevealIdAttribute = "RevealId"

export type State = "Opening" | "Revealed"

-- Nombre de tics pour monter de ×1 à `luck` (0 pour ×1 ou moins).
function ShelfOpenState.ticksTo(luck: number): number
	if not (luck > 1) then
		return 0
	end
	return math.ceil(math.log(luck) / math.log(ShelfOpen.LuckStep) - 1e-9)
end

-- Tics de la plus forte chance de LuckTable : sa montée dure ShelfOpen.RiseMax s.
local maxTicks = 1
for _, entry in ShelfOpen.LuckTable do
	maxTicks = math.max(maxTicks, ShelfOpenState.ticksTo(entry.Luck))
end

-- Durée de la montée de la chance, rabats non compris (L-118 point 4 : courte quelle que soit la chance) :
-- RiseMax × √(tics / tics de la plus forte chance de la table), RiseMax au plus.
function ShelfOpenState.riseTime(luck: number): number
	local ticks = ShelfOpenState.ticksTo(luck)
	if ticks == 0 then
		return 0
	end
	return ShelfOpen.RiseMax * math.min(1, math.sqrt(ticks / maxTicks))
end

-- Délai entre le lancement et la sortie de l'objet : rabats, puis montée.
function ShelfOpenState.revealDelay(luck: number): number
	return ShelfOpen.FlapsTime + ShelfOpenState.riseTime(luck)
end

-- Tics passés (nombre à virgule) `elapsed` s après le début de la montée : le tic k tombe à
-- riseTime × √(k / N), de plus en plus serrés (la montée accélère). Entre 0 et N = ticksTo(luck).
function ShelfOpenState.tickProgress(luck: number, elapsed: number): number
	local total = ShelfOpenState.ticksTo(luck)
	if total == 0 or not (elapsed > 0) then
		return 0
	end
	local rise = ShelfOpenState.riseTime(luck)
	if elapsed >= rise then
		return total
	end
	return total * (elapsed / rise) ^ 2
end

-- Chance affichée à l'instant `now` (heure du serveur) pour une ouverture lancée à `openAt` avec la chance
-- tirée `luck` : ×1 pendant les rabats, puis × LuckStep à chaque tic, sans jamais dépasser `luck`.
function ShelfOpenState.luckAt(openAt: number, luck: number, now: number): number
	local ticks = math.floor(ShelfOpenState.tickProgress(luck, now - openAt - ShelfOpen.FlapsTime) + 1e-9)
	return math.min(ShelfOpen.LuckStep ^ ticks, math.max(luck, 1))
end

return ShelfOpenState

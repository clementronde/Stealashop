--!strict
-- ChanceDetails (01/12, Cantin : « Détails des chances » avant la vente des boosts) : les VRAIES probabilités, en
-- pour cent, calculées à partir des mêmes tables que les tirages du serveur. Pur (aucun service, aucun yield) : commun au
-- serveur et au client, qui lit les mêmes Config. Rien n'est tiré ici et rien ne change le jeu : c'est la source des
-- nombres à afficher dans la vue d'achat (situation actuelle → après l'achat envisagé → pendant le boost).
-- Les grands nombres de la mise en scène (« ×N LUCK », « 1 IN N » à l'échelle de la zone, Shared/ZoneLuckScale) n'y
-- entrent pas.
--
-- Colis de rayon de magasin PNJ (StoreHeistService.startReveal, drawLuckV2, drawShelfContent) :
--   chance appliquée = OpenLuck.Combine({ Table = ×N tiré, Event, Server, Skill, Personal (modèle V2) }) ; ×N tiré dans
--   ShelfOpen.LuckTable (×1 seul si ShelfOpen.Reveal.TableLuck est coupé), et, en V2 avec une luck achetée > ×1, dans
--   OpenLuck.LuckTable(table, achetée) (×8 et ×10 multipliés, pris sur ×1) ; Event = le bonus que startReveal passe
--   (LiveEventShelfLuck si ShelfOpen.Reveal.EventLuck, sinon AdminAbuseShelfLuck : PartsOf choisit), puis le méga tirage
--   d'un admin (Mega, AdminLuckBoost) multiplié par-dessus. Rareté de l'objet : ShelfBoxes.ContentWeights(caisse, chance,
--   zone). Objet : par
--   DrawWeight dans sa rareté (Items.Pick), dans la zone, sinon la zone la plus proche qui en a (drawItemNear).
--   Probabilité d'un objet « toutes versions » : tailles et mutations d'effet confondues.
-- Roue (WheelService) : secteurs de Wheel.LuckyWeights(chance, OpenLuck.Shift), chance = OpenLuck.Bought({ Server,
--   Personal }) en V2 (×1 sinon) ; un secteur ZoneBox donne un colis de zone (Rewards.ZoneBox[Rule], zone par
--   ZoneBoxOdds.Zone(règle, meilleure zone), raretés par ZoneBoxOdds.Chances, objet par Items.Pick) : contenu à chances
--   fixes, la luck n'y joue pas. Chances par objet final sur un tour complet = P(secteur) × P(rareté) × part de l'objet.
--
-- API (toutes les probabilités en pour cent, 0 à 100) :
--   ChanceDetails.Parts : { Server: number?, Skill: number?, Personal: number?, Event: number?, Gift: number?, Mega: number? }
--        bonus du joueur ; Event : le bonus d'événement compté par le serveur (voir PartsOf), Mega : méga tirage d'un admin
--   ChanceDetails.Box(zone, boxRarity, parts) -> { Rarities: { Line }, Items: { Line } }?
--        Line = { Id: string, Rarity: string?, Percent: number } ; triés du plus rare au plus commun, puis par Id
--   ChanceDetails.Shelf(zone, parts) -> { { Box: string, BoxPercent: number, Rarities: { Line }, Items: { Line } } }
--        chaque caisse que la zone met en rayon (ShelfBoxes.ZoneOdds[zone]) avec sa part de rayon DE BASE (sans bonus ; la
--        part réelle des prochains colis mis en rayon : ShelfStock)
--   ChanceDetails.ShelfStock(zone, serverLuck?) -> { Line }   01/12 (L-583, Cantin : les rayons gardent la Server Luck) :
--        probabilité que le PROCHAIN colis mis en rayon dans cette zone soit de chaque rareté, avec les règles de
--        StoreHeistService.drawRarity (ShelfBoxes.ZoneOdds, OpenLuck.StockOdds avec la chance du serveur en V2) ;
--        serverLuck = facteur de Server Luck (nil : aucun). Les colis déjà en rayon gardent leur rareté. Stock commun du
--        serveur : le même pour tous les joueurs (comptes restreints compris).
--   ChanceDetails.ServerLuckNow() -> number?                  le facteur de Server Luck en cours (attribut du Workspace)
--   ChanceDetails.ServerLuckAfter(factor) -> number           celui qui tournera juste après l'achat d'un facteur : la file
--        de MonetizationService fait tourner le plus fort (un ×2 acheté pendant un ×8 attend la fin du ×8)
--   ChanceDetails.ServerLuckQueue(factor) -> "Active" | "Next" | "Queued"   01/12 (L-583) : où irait ce facteur acheté
--        maintenant : Active (aucun bonus, ou au moins aussi fort que celui qui tourne : il tourne ou le prolonge), Next
--        (il prendra le relais : aucune tranche en attente au moins aussi forte, la plus ancienne passant d'abord à
--        égalité), Queued (sinon). Lit ServerLuck et ServerLuckQueuedMax du Workspace (MonetizationService). Les chances
--        « quand il sera actif » : le facteur lui-même.
--   ChanceDetails.Wheel(parts, bestZone) -> { { Index: number, Label: string, Percent: number, Items: { Line }? } }
--        Items : pour un secteur colis, P(objet) sur un tour complet (déjà multipliée par la chance du secteur)
--   ChanceDetails.ItemPercent(zone, boxRarity, itemId, parts) -> number?   un objet d'une caisse, toutes versions
--   ChanceDetails.PartsOf(player) -> Parts   01/12 (L-583) : les bonus qui pèsent VRAIMENT sur ce joueur, comme le serveur
--        les lit (Server : OpenLuck.ServerLuckFor, rien pour un compte restreint ou inconnu ; Skill ; Personal ; Event :
--        LiveEventShelfLuck) ; pour « après l'achat », le facteur envisagé se pose ensuite dans Parts.
--        13/12 (audit, colis P3 ; décision n° 2 de Cantin) : Event comme StoreHeistService.startReveal, la luck de l'admin
--        abuse (AdminAbuse.LuckAttribute du Workspace) quand ShelfOpen.Reveal.EventLuck est coupé ; Mega : le méga tirage
--        posé par un admin sur ce joueur (AdminTarget.LuckAttribute), pris par sa prochaine ouverture.
--
-- 08/12 (L-583, plan de sortie section 6 : vue « Détails des chances » avant l'achat ; Features.ChanceDetailsView) :
--   ChanceDetails.Crate() -> { Rarities: { Line }, Items: { Line } }   caisse exclusive (Monetization.Crate : Odds et Items,
--        les tables de MonetizationService.drawCrate) : la chance de chaque objet et de chaque rareté sur une caisse
--   ChanceDetails.OfferKind(key) -> "ServerLuck" | "PersonalLuck" | "Crate" | nil   les offres Robux qui changent ou donnent
--        quelque chose au hasard : produits à Luck (ServerLuck2, 4, 8), Luck3, lots de la caisse (Crate1, Crate3, Crate10) ;
--        nil pour les autres (rien à montrer)
--   ChanceDetails.ForOffer(key, now, zone) -> OfferView?   ce que montre la vue d'achat, colonnes Now (situation
--        actuelle : `now`, d'habitude PartsOf), After (juste après l'achat envisagé) et Active (quand le boost acheté
--        tournera ; Server Luck en file seulement, « Next » ou « Queued ») :
--          ServerLuck : Shelf = ShelfStock(zone) (prochain colis mis en rayon), Boxes = Shelf(zone) avec Server =
--                       ServerLuckAfter(F) puis F ; Queue = ServerLuckQueue(F)
--          PersonalLuck : Boxes avec Personal = ShelfOpen.LuckV2.PersonalFactor (la dose posée par l'achat), sans Shelf
--          Crate : une seule « caisse » (Box = "Crate"), colonne Now seulement (chances fixes)
--        Row = { Id, Rarity, Now, After?, Active? } en pour cent ; une ligne qui n'existe que d'un côté vaut 0 de l'autre.
--   ChanceDetails.Text(percent) -> string   le texte affiché d'une probabilité (« 3.19% », « 0.0042% », « 0% ») :
--        2 décimales, plus pour les très petites (deux chiffres significatifs), jamais « 0% » pour une chance non nulle
--   ChanceDetails.Texts(percents) -> { string }   13/12 (L-885, Features.ChanceDropScreen) : les textes d'UNE colonne (lignes
--        qui s'additionnent, ordre conservé), jamais « < » : chaque chance arrondie à 4 décimales après son premier chiffre
--        non nul (au moins 2 décimales écrites, 10 au plus) ; si la colonne fait 100 % (à 1e-6 près), la plus grande ligne
--        prend l'écart d'arrondi pour que la somme écrite soit exactement 100 % (aucune autre ligne ne bouge)
--
-- Cantin 18/12 (Play : « le ×3 chance personnel, même pourcentage pour maintenant et après » ; « les odds de l'exclusive crate
-- doivent être en relation avec la chance actuelle du joueur ») :
--   Features.OddsBoostFix / …Dev : Parts.Pass = le gamepass ×2 Luck permanent du joueur (OpenLuck.PassFactorOf), que la dose
--        ×3 Luck multiplie (OpenLuck.PersonalFactorOf = dose × gamepass) : la colonne After de l'offre ×3 Luck pose
--        Personal = dose × Pass, comme le tirage après l'achat (avant : la dose seule, donc ×3 au lieu de ×6 pour un
--        possesseur du gamepass, et une colonne After plus basse que Now quand il avait déjà sa dose). Coupé : la dose seule.
--        Rappel de la règle du tirage (ShelfOpen.LuckBoost = "AboveBox") : la chance ne multiplie que les raretés AU-DESSUS de
--        la caisse ; la meilleure caisse d'une zone n'a aucune rareté de la zone au-dessus d'elle : Now = After y est le vrai
--        tirage (la chance n'y change que le poids de l'objet). Banc : tools/ironix/bancs/odds2-banc.
--   Features.CrateLuck / …Dev : la caisse exclusive tire avec la chance actuelle du joueur.
--        ChanceDetails.CrateLuckOn() -> boolean          l'interrupteur (Shared/LiveFeatures, sinon le fichier)
--        ChanceDetails.CrateLuck(parts) -> number        chance d'une caisse : OpenLuck.Combine des bonus du joueur (Server,
--             Skill, Personal, Gift), comme un colis SANS ×N tiré, sans crochetage, sans événement ni méga tirage ; ×1 coupé
--        ChanceDetails.CrateWeights(luck) -> { number }  poids de chaque case (ordre de Monetization.Crate.Items) : à ×1 (ou
--             moins) exactement Crate.Odds ; au-dessus, la règle des colis mis en rayon (OpenLuck.StockOdds, donc
--             OpenLuck.Shift) sur les RARETÉS de la caisse : celles au-dessus de la plus basse × chance, la hausse prise sur
--             la plus basse (jamais sous 0), chaque objet gardant sa part dans sa rareté. Lu par le tirage
--             (MonetizationService.grantCrate) et par l'affichage : mêmes nombres.
--        ChanceDetails.CratePercents(parts) -> { number } les chances en % de chaque case, avec la chance du joueur
--        ChanceDetails.CrateTexts(parts) -> { string }?   leur texte pour les cases Odd_n.Chance (« 30% », « 62.5% » ;
--             somme écrite = 100 %) ; nil quand CrateLuck est coupé (le lecteur écrit Crate.Odds comme avant)
--        ChanceDetails.Crate(parts?) : avec CrateLuck, les lignes à la chance de `parts` (une case tombée à 0 % reste listée).
--
-- Cantin 18/12 (Features.OddsConform / …Dev ; règle Roblox des objets payants au hasard : chances exactes, toutes les
-- conditions, effet d'un modificateur chiffré avant l'achat ; étude luck-1812, partie D, C1 et C2) :
--   C1 : OfferKind("DoubleLuck") = "PersonalLuck" (le gamepass ×2 Luck permanent a sa vue Odds) ; After = la chance
--        personnelle après l'achat, comme OpenLuck.PersonalFactorOf : dose en cours × gamepass (Parts.PassNow, Parts.PassBuy :
--        Monetization.DoubleLuck.Factor, ×1 pour un compte restreint, comme PassFactorOf).
--        L-1035 : de même chaque palier ×4 à ×64 (Monetization.IsLuckPass). Parts.PassOwned = les paliers que le joueur possède :
--        sans l'offre = le plus haut des AUTRES paliers possédés, avec = le plus haut avec elle (Monetization.LuckMultiplier, le
--        calcul du tirage) : ×2 possédé, carte ×4 : ×2 → ×4.
--   C2 : un joueur qui a le crochetage (ChanceDetails.LockpickOf : LockpickOnOpen, tuile Box Luck ≥ 1 avec LockpickSkill,
--        règle de Reveal/OpenPick.Windows) ouvre chaque colis de rayon par une série : le tirage prend
--        LuckRecal.DrawLuck(base, Lockpick.OpenLuck(base, réussites)) (StoreHeistService.startReveal et Pick.Resolve). Parts.Lockpick
--        (PartsOf) le dit ; Parts.Picks = réussites (0 à Lockpick.OpenSteps()) applique cette traduction à chaque ×N de
--        luckOutcomes ; ForOffer(key, now, zone, picks?) pose Picks (0 par défaut : le minimum garanti) dans toutes ses
--        colonnes et rend view.Picks et view.PickSteps (nil : pas de crochetage, la vue est déjà le vrai tirage).
--        ChanceDetails.PickDrawLuck(base, picks) -> number   chance du tirage après une série de `picks` réussites
--        ChanceDetails.PickSteps() -> number                 réussites d'une série complète (Lockpick.OpenSteps)
--        ChanceDetails.ConformOn() -> boolean                l'interrupteur
--   Mutations (même interrupteur ; étude luck-1812, partie B) : la Server Luck multiplie aussi les mutations d'effet de
--        chaque objet tiré d'un colis (StoreHeistService.drawMutation : Config/Mutations.Roll(random, Bought({ Server }))) :
--        ChanceDetails.Mutations(parts) -> { Line }   chaque effet (Mutations.Effects) et « None », en %, somme 100, avec
--             la règle de Roll (chaque chance × la Server Luck, prise sur « aucune », ramenée à 100 % au-delà) ;
--        ForOffer d'une Server Luck : view.Mutations (Now, After, Active). Les autres offres ne changent pas les mutations.
--   Coupé : comme avant (pas de vue pour DoubleLuck, Picks ignoré, PartsOf sans Lockpick, PassNow ni PassBuy, pas de Mutations).
--
-- Luck P3 (Cantin 18/12 ; Features.LuckP3 / LuckP3Dev, éteints ; Shared/LuckP3, Config/LuckP3) : allumé, un colis de rayon
-- n'a plus de ×N tiré et la vue refait le tirage de StoreHeistService.startReveal avec les mêmes fonctions :
--   ChanceDetails.P3Lucks(parts) -> { Rarity, Weight, Mutation, MutationFloor }?   les trois Luck de l'ouverture, Luck
--        ADDITIVE (validation finale de Cantin, 18/12 nuit) : (P3Sum − 1) + coefficient du crochetage (Parts.Picks ; nil =
--        aucune réussite : sans la compétence, ou le minimum garanti) ; nil quand l'interrupteur est coupé
--   ChanceDetails.P3Sum(parts, events?) -> number?   la somme des ×N : Parts.Dose, Pass, Server, Event (Luck Rush seul), Admin
--        (boost d'admin) et Mega ; Personal, Skill et Gift n'y entrent pas ; PartsOf les lit comme le tirage (OpenLuck.P3Parts)
--   Box : LuckP3.ContentWeights(caisse, Luck de rareté, zone), une seule issue ; ShelfStock : OpenLuck.ShelfOdds (par cran) ;
--   Mutations : LuckP3.EffectChances (toute la Luck des mutations, pas la Server Luck seule) ; Wheel : P3Sum sans événement ;
--   ForOffer : view.Sums = la somme des ×N de chaque colonne ;
--   ChanceDetails.Weights(parts) -> { Line }   classes de poids (« Normal » : moins que Huge ; Huge, Colossal, Titan, Cosmic :
--        ItemWeight.SizeChance à la Luck de poids), en %, somme 100 ; vide quand l'interrupteur est coupé ;
--   ForOffer : view.Mutations et view.Weights pour toutes les offres de chance (elles changent toutes ces tirages).
--   Caisse exclusive (décision définitive de Cantin, 18/12 : aucun ancien plafond ne neutralise un boost vendu) : allumé,
--        CrateLuck = P3Sum des bonus du joueur (dose + gamepass + Server Luck, sans événement) au lieu d'OpenLuck.Combine, et
--        CrateWeights ne sature plus à ×2,5 : jusqu'à ×2,5 exactement la règle publiée (OpenLuck.StockOdds) ; au-delà, quand
--        la rareté la plus basse est vidée, la même règle continue sur la suivante avec le reste de la chance (cascade :
--        ×2,5 : 0 / 0 / 62,5 / 25 / 10 / 2,5 ; puis la rareté de la case 3 fond à son tour, et ainsi de suite). Total
--        toujours 100 %, jamais une chance en baisse pour la meilleure case. La roue ne change pas.

local Shared = script.Parent
local Config = Shared:WaitForChild("Config")
local Items = require(Config:WaitForChild("Items")) :: any
local Rarities = require(Config:WaitForChild("Rarities")) :: any
local ShelfOpen = require(Config:WaitForChild("ShelfOpen")) :: any
local ShelfBoxes = require(Config:WaitForChild("ShelfBoxes")) :: any
local Zones = require(Config:WaitForChild("Zones")) :: any
local Wheel = require(Config:WaitForChild("Wheel")) :: any
local Rewards = require(Config:WaitForChild("Rewards")) :: any
local Monetization = require(Config:WaitForChild("Monetization")) :: any
local AdminAbuse = require(Config:WaitForChild("AdminAbuse")) :: any
local AdminTarget = require(Config:WaitForChild("AdminTarget")) :: any
local MutationRules = require(Config:WaitForChild("Mutations")) :: any
local OpenLuck = require(Shared:WaitForChild("OpenLuck")) :: any
local ZoneBoxOdds = require(Shared:WaitForChild("ZoneBoxOdds")) :: any

local ChanceDetails = {}

export type Parts = { Server: number?, Skill: number?, Personal: number?, Event: number?, Gift: number?, Mega: number?, Pass: number?, Lockpick: boolean?, Picks: number?, PassNow: number?, PassBuy: number?, PassOwned: { [string]: boolean }?, Dose: number?, Admin: number? } -- Gift : cadeau du groupe (12/12) ; Mega : méga tirage d'un admin (13/12) ; Pass : gamepass ×2 Luck (18/12, compris dans Personal) ; Luck P3 additive : Dose (dose ×3 seule), Pass, Server, Event (Luck Rush seul), Admin (boost d'admin) et Mega s'additionnent
export type Line = { Id: string, Rarity: string?, Percent: number }

-- Interrupteur `name` en vigueur maintenant : Shared/LiveFeatures.On (vrai jeu : la même valeur chez le serveur et chez ses
-- clients), sinon le fichier Config/Features et Config/ProductIds.IsDev (bancs à liste de modules fixe).
local function featureOn(name: string): boolean
	local ok, on = pcall(function(): any
		local module = Shared:FindFirstChild("LiveFeatures")
		if module ~= nil then
			local live = require(module :: any) :: any
			if type(live) == "table" and type(live.On) == "function" then
				return (live.On :: any)(name) == true
			end
		end
		local features = require(Config:WaitForChild("Features")) :: any
		if features[name] == true then
			return true
		end
		return features[name .. "Dev"] == true and (require(Config:WaitForChild("ProductIds")) :: any).IsDev == true
	end)
	return ok and on == true
end

function ChanceDetails.ConformOn(): boolean
	return featureOn("OddsConform")
end

-- Module voisin de Shared (Lockpick, LuckRecal), nil s'il manque (faux arbre d'un banc).
local function sibling(name: string): any
	local ok, result = pcall(function(): any
		local module = Shared:FindFirstChild(name)
		return if module ~= nil then (require(module :: any) :: any) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end

function ChanceDetails.PickSteps(): number
	local rule = sibling("Lockpick")
	local ok, steps = pcall(function(): any
		return rule.OpenSteps()
	end)
	return if ok and type(steps) == "number" and steps >= 1 then steps else 1
end

-- Comme StoreHeistService.Pick.Resolve (luck finale = Lockpick.OpenLuck(base, réussites), jamais sous la base) puis le
-- tirage de startReveal (LuckRecal.DrawLuck(base, finale)).
function ChanceDetails.PickDrawLuck(base: number, picks: number): number
	local rule, recal = sibling("Lockpick"), sibling("LuckRecal")
	if rule == nil or recal == nil then
		return base
	end
	local okLuck, final = pcall(rule.OpenLuck, base, picks)
	local luck = if okLuck and type(final) == "number" and final >= base and final < math.huge then final else base
	local okDraw, drawn = pcall(recal.DrawLuck, base, luck)
	return if okDraw and type(drawn) == "number" then drawn else luck
end

-- Le joueur ouvre ses colis de rayon par une série de crochetage : comme StoreHeistService.Pick.On et Allowed
-- (Reveal/OpenPick.Windows, lu ici dans les mêmes attributs répliqués).
function ChanceDetails.LockpickOf(player: Player): boolean
	if not featureOn("LockpickOnOpen") then
		return false
	end
	local ok, allowed = pcall(function(): boolean
		local module = Config:FindFirstChild("SkillTree")
		local tree: any = if module ~= nil then (require :: any)(module) else nil
		if type(tree) ~= "table" or tree.LockpickSkill ~= true then
			return true
		end
		local skill = tree.ById.BoxLuck
		if skill == nil then
			return false
		end
		local level = player:GetAttribute(tree.AttributePrefix .. skill.Id)
		if type(level) ~= "number" or level ~= level then
			return false
		end
		local rule = sibling("Lockpick")
		return rule ~= nil and rule.SkillWindows(math.min(level, skill.Coded, skill.MaxLevel)) ~= nil
	end)
	return ok and allowed == true
end

-- Luck P3 : Shared/LuckP3 si l'interrupteur est allumé, sinon nil.
local function p3Rule(): any
	local rule = sibling("LuckP3")
	local ok, on = pcall(function(): any
		return rule.On()
	end)
	return if ok and on == true then rule else nil
end

function ChanceDetails.P3Lucks(parts: Parts?): { Rarity: number, Weight: number, Mutation: number, MutationFloor: number? }?
	local rule = p3Rule()
	if rule == nil then
		return nil
	end
	local p: Parts = parts or ({} :: Parts)
	return rule.Lucks(ChanceDetails.P3Sum(p), p.Picks)
end

-- Luck P3 additive : la somme des ×N de `parts` pour un colis de rayon (comme startReveal : OpenLuck.P3Parts puis le méga
-- tirage, Shared/LuckP3.Boosts), ×1 sans aucun ; `events` = false : sans événement, boost d'admin ni méga tirage (caisse
-- exclusive, roue). nil quand l'interrupteur est coupé. C'est le « ×N » que montre le compteur avant le crochetage.
function ChanceDetails.P3Sum(parts: Parts?, events: boolean?): number?
	local rule = p3Rule()
	if rule == nil then
		return nil
	end
	local p: Parts = parts or ({} :: Parts)
	local counted = events ~= false
	return rule.Boosts({
		Dose = p.Dose,
		Pass = p.Pass,
		Server = p.Server,
		Event = if counted then p.Event else nil,
		Admin = if counted then p.Admin else nil,
		Mega = if counted then p.Mega else nil,
	})
end

-- Luck P3 : classes de poids de l'objet tiré (ItemWeight.SizeMutationFor), à la Luck de poids de l'ouverture.
local WEIGHT_SIZES: { string } = { "Huge", "Colossal", "Titan", "Cosmic" }
local function weightLines(rule: any, x: number): { Line }
	local out: { Line } = {}
	local weigh = sibling("ItemWeight")
	if weigh == nil then
		return out
	end
	local luck = rule.WeightLuck(x)
	local sized = 0
	for _, id in WEIGHT_SIZES do
		local percent = weigh.SizeChance(id, luck)
		sized += percent
		table.insert(out, { Id = id, Percent = percent })
	end
	table.insert(out, 1, { Id = "Normal", Percent = math.max(0, 100 - sized) })
	return out
end

function ChanceDetails.Weights(parts: Parts?): { Line }
	local rule, lucks = p3Rule(), ChanceDetails.P3Lucks(parts)
	if rule == nil or lucks == nil then
		return {}
	end
	return weightLines(rule, lucks.Weight)
end

-- Cantin 21/12 (Features.EventMutations) : pendant DISCO ou METEOR SHOWER, les chances avec la mutation de l'événement, comme
-- le tirage (StoreHeistService.drawMutation) ; coupé, sans événement ou module absent : les mêmes lignes.
local function withEvent(lines: { Line }): { Line }
	local module = Shared:FindFirstChild("EventMutations")
	return if module then (require(module :: any) :: any).Lines(lines) else lines
end

local function effectLines(rule: any, x: number, floor: number?): { Line }
	local chances, none = rule.EffectChances(x, floor)
	local lines: { Line } = {}
	for index, entry in MutationRules.Effects do
		table.insert(lines, { Id = entry.Id, Percent = chances[index] })
	end
	table.insert(lines, { Id = "None", Percent = none })
	return withEvent(lines)
end

-- Luck P3 additive, sources SANS crochetage (Cantin 18/12 nuit : « toutes les sources s'additionnent, partout ») : les
-- vraies chances d'un colis de rayon d'ÉVÉNEMENT (camion, fourgon blindé, Fortune Tower), par les fonctions du tirage
-- (StoreHeistService.startOpening et reveal : OpenLuck.P3Parts avec Luck Rush toujours compté, Shared/LuckP3.EventLucks).
--   ChanceDetails.EventPartsOf(player) -> Parts   comme PartsOf, Event = Luck Rush seul, toujours compté sur ces rayons
--   ChanceDetails.EventBox(boxRarity, parts, minLuck?) -> { Sum, Rarities, Mutations, Weights }?   nil si l'interrupteur est
--        coupé (le tirage publié de ces rayons garde son ×N tiré : aucune vue) ou si la caisse est inconnue. Sum = la somme
--        des ×N, ou le plancher du fourgon en Luck utile (le « ×N LUCK » montré, la vraie Luck du tirage) ; Rarities : rareté de l'objet, la rareté de la caisse est un minimum
--        (avant le repli sur une rareté présente dans la zone du colis) ; Mutations ; Weights (un colis à tailles imposées,
--        Fortune Tower, tire sa taille dans ses propres chances) ; minLuck : chance minimale du rayon (fourgon), un plancher.
--   ChanceDetails.Rain(zone, serverLuck?) -> { Sum, Boxes, Mutations, Weights }?   pluie d'objets (StoreHeistService.DrawForZone) :
--        Boxes = ShelfStock(zone, serverLuck) (rareté de la caisse tirée), le contenu de chaque caisse = Box(zone, caisse,
--        toutes les réussites) (référence ×1), Mutations à la somme = la Server Luck seule, Weights à la référence.
function ChanceDetails.EventPartsOf(player: Player): Parts
	local parts = ChanceDetails.PartsOf(player)
	if p3Rule() ~= nil then
		parts.Event, parts.Admin = OpenLuck.P3Event(true)
	end
	return parts
end

function ChanceDetails.EventBox(boxRarity: string, parts: Parts?, minLuck: number?): { Sum: number, Rarities: { Line }, Mutations: { Line }, Weights: { Line } }?
	local rule = p3Rule()
	local box = Rarities.ById[boxRarity]
	if rule == nil or box == nil then
		return nil
	end
	local sum = ChanceDetails.P3Sum(parts) :: number
	local lucks = rule.EventLucks(sum, minLuck)
	local weights: { [string]: number }? = rule.ContentWeights(boxRarity, lucks.Rarity, nil)
	local lines: { Line } = {}
	local total = 0
	if weights ~= nil then
		for _, rarity in Rarities.List do
			local weight = weights[rarity.Id]
			if weight ~= nil and weight > 0 and rarity.Order >= box.Order then -- la rareté de la caisse est un minimum (drawItemRarity, floor)
				total += weight
				table.insert(lines, { Id = rarity.Id, Rarity = rarity.Id, Percent = weight })
			end
		end
	end
	if total <= 0 then
		table.clear(lines)
		local only: Line = { Id = boxRarity, Rarity = boxRarity, Percent = 100 } -- comme le tirage : la rareté de la caisse
		table.insert(lines, only)
	else
		for _, line in lines do
			line.Percent = 100 * line.Percent / total
		end
	end
	table.sort(lines, function(a: Line, b: Line): boolean -- du plus rare au plus commun, comme Box
		return Rarities.ById[a.Id].Order > Rarities.ById[b.Id].Order
	end)
	-- Sum : la chance montrée = la vraie Luck utile de rareté et de poids (somme, ou plancher du fourgon).
	return { Sum = lucks.Rarity, Rarities = lines, Mutations = effectLines(rule, lucks.Mutation, lucks.MutationFloor), Weights = weightLines(rule, lucks.Weight) }
end

function ChanceDetails.Rain(zone: number, serverLuck: number?): { Sum: number, Boxes: { Line }, Mutations: { Line }, Weights: { Line } }?
	local rule = p3Rule()
	if rule == nil or Zones[zone] == nil then
		return nil
	end
	local sum = rule.Boosts({ Server = serverLuck })
	local base, boosted = rule.EventLucks(1), rule.EventLucks(sum)
	return { Sum = sum, Boxes = ChanceDetails.ShelfStock(zone, serverLuck), Mutations = effectLines(rule, boosted.Mutation, boosted.MutationFloor), Weights = weightLines(rule, base.Weight) }
end

-- Comme drawMutation puis Mutations.Roll : la Server Luck seule (V2), chaque effet × elle, pris sur « aucune ».
-- Luck P3 allumé : comme drawMutation avec `p3` (LuckP3.RollEffect) : LuckP3.EffectChances à la Luck des mutations.
function ChanceDetails.Mutations(parts: Parts?): { Line }
	local p: Parts = parts or ({} :: Parts)
	local lucks = ChanceDetails.P3Lucks(p)
	if lucks ~= nil then
		return effectLines(p3Rule(), lucks.Mutation, lucks.MutationFloor)
	end
	local luck = 1
	if OpenLuck.V2 then
		local value = OpenLuck.Bought({ Server = p.Server })
		luck = if type(value) == "number" and value == value and value > 1 and value < math.huge then value else 1
	end
	local boosted = 0
	for _, entry in MutationRules.Effects do
		boosted += entry.Chance * luck
	end
	local total = math.max(boosted, 100)
	local out: { Line } = {}
	for _, entry in MutationRules.Effects do
		table.insert(out, { Id = entry.Id, Percent = 100 * entry.Chance * luck / total })
	end
	table.insert(out, { Id = "None", Percent = 100 * math.max(0, 100 - boosted) / total })
	return withEvent(out)
end

local function orderOf(rarityId: string): number
	local info = Rarities.ById[rarityId]
	return if info then info.Order else 0
end

local function sortLines(lines: { Line })
	table.sort(lines, function(a: Line, b: Line): boolean
		local ra, rb = orderOf(a.Rarity or a.Id), orderOf(b.Rarity or b.Id)
		if ra ~= rb then
			return ra > rb
		end
		return a.Id < b.Id
	end)
end

-- Objets d'une rareté pour une zone, comme Items.Pick, sinon la zone la plus proche qui en a (drawItemNear).
local function poolOf(zone: number, rarityId: string): { any }?
	local function at(z: number): { any }?
		local list = Items.PoolFor(z, rarityId)
		return if list ~= nil and #list > 0 then list else nil
	end
	local found = at(zone)
	if found then
		return found
	end
	for distance = 1, #Zones do
		for _, other in { zone + distance, zone - distance } do
			if Zones[other] ~= nil then
				local list = at(other)
				if list then
					return list
				end
			end
		end
	end
	return nil
end

-- Ajoute à `items` (Id → %) les objets d'une rareté tirée avec la probabilité `percent`, au prorata de DrawWeight.
local function spread(items: { [string]: Line }, zone: number, rarityId: string, percent: number)
	local pool = poolOf(zone, rarityId)
	if pool == nil or percent <= 0 then
		return
	end
	local total = 0
	for _, item in pool do
		if not item.TutorialOnly then
			total += math.max(item.DrawWeight or 0, 0)
		end
	end
	if total <= 0 then
		return
	end
	for _, item in pool do
		local weight = if item.TutorialOnly then 0 else math.max(item.DrawWeight or 0, 0)
		if weight > 0 then
			local line = items[item.Id]
			if line == nil then
				line = { Id = item.Id, Rarity = item.Rarity, Percent = 0 }
				items[item.Id] = line
			end
			line.Percent += percent * weight / total
		end
	end
end

-- Les ×N possibles et leur probabilité (somme 1), et la chance appliquée pour chacun : comme drawLuckV2 (V2) ou
-- startReveal (avant V2), puis × le méga tirage (startReveal : luck *= boost).
local function luckOutcomes(parts: Parts): { { p: number, luck: number } }
	local reveal = ShelfOpen.Reveal or {}
	local event = parts.Event -- 13/12 : PartsOf y met déjà le bonus que startReveal compte (événement ou admin abuse)
	local mega = parts.Mega
	local boost = if type(mega) == "number" and mega > 1 and mega < math.huge then mega else 1
	local entries: { any } = if reveal.TableLuck then ShelfOpen.LuckTable else { { Luck = 1, Weight = 1 } }
	if OpenLuck.V2 and reveal.TableLuck then
		local bought = OpenLuck.Bought({ Server = parts.Server, Skill = parts.Skill, Personal = parts.Personal })
		if type(bought) == "number" and bought > 1 then
			entries = OpenLuck.LuckTable(ShelfOpen.LuckTable, bought)
		end
	end
	local total = 0
	for _, entry in entries do
		total += math.max(entry.Weight, 0)
	end
	local out = {}
	if total <= 0 then
		return out
	end
	for _, entry in entries do
		local weight = math.max(entry.Weight, 0)
		if weight > 0 then
			local combineParts: any = { Table = math.max(entry.Luck, 1), Event = event, Server = parts.Server, Skill = parts.Skill, Gift = parts.Gift } -- Gift : 12/12, cadeau du groupe
			if OpenLuck.V2 then
				combineParts.Personal = parts.Personal
			end
			local luck = OpenLuck.Combine(combineParts) * boost
			if type(parts.Picks) == "number" then
				luck = ChanceDetails.PickDrawLuck(luck, parts.Picks) -- OddsConform (C2) : la série de crochetage, puis le recalage
			end
			table.insert(out, { p = weight / total, luck = luck })
		end
	end
	return out
end

function ChanceDetails.Box(zone: number, boxRarity: string, parts: Parts?): { Rarities: { Line }, Items: { Line } }?
	if Zones[zone] == nil or Rarities.ById[boxRarity] == nil then
		return nil
	end
	local p: Parts = parts or ({} :: Parts)
	local rarities: { [string]: number } = {}
	-- Luck P3 : une seule issue (plus de ×N), la Luck de rareté de l'ouverture dans la règle du tirage (LuckP3.ContentWeights).
	local lucks = ChanceDetails.P3Lucks(p)
	local outcomes: { { p: number, luck: number } } = if lucks ~= nil then { { p = 1, luck = lucks.Rarity } } else luckOutcomes(p)
	for _, outcome in outcomes do
		local weights = if lucks ~= nil then p3Rule().ContentWeights(boxRarity, outcome.luck, zone) else ShelfBoxes.ContentWeights(boxRarity, outcome.luck, zone)
		if weights then
			local total = 0
			for _, weight in weights do
				total += math.max(weight, 0)
			end
			if total > 0 then
				for rarityId, weight in weights do
					if weight > 0 then
						rarities[rarityId] = (rarities[rarityId] or 0) + 100 * outcome.p * weight / total
					end
				end
			end
		end
	end
	local rarityLines: { Line } = {}
	local items: { [string]: Line } = {}
	for rarityId, percent in rarities do
		table.insert(rarityLines, { Id = rarityId, Rarity = rarityId, Percent = percent })
		spread(items, zone, rarityId, percent)
	end
	local itemLines: { Line } = {}
	for _, line in items do
		table.insert(itemLines, line)
	end
	sortLines(rarityLines)
	sortLines(itemLines)
	return { Rarities = rarityLines, Items = itemLines }
end

function ChanceDetails.PartsOf(player: Player): Parts
	local reveal = ShelfOpen.Reveal or {}
	local conform = ChanceDetails.ConformOn()
	local passBuy: number? = nil
	local passOwned: { [string]: boolean }? = nil
	if conform then
		local pass = Monetization.DoubleLuck
		local factor = if type(pass) == "table" and type(pass.Factor) == "number" and pass.Factor >= 1 then pass.Factor else 1
		local allowed = player:GetAttribute("PaidRandomItems") == "allowed" -- comme OpenLuck.PassFactorOf
		passBuy = if allowed then factor else 1
		if allowed then
			local owned: { [string]: boolean } = {}
			for _, step in Monetization.LuckTiers.Ladder do
				owned[step.Key] = player:GetAttribute("Pass" .. step.Key) == true
			end
			passOwned = owned
		end
	end
	local event: any = (workspace :: any):GetAttribute(if reveal.EventLuck then "LiveEventShelfLuck" else AdminAbuse.LuckAttribute)
	local dose: number?, admin: number? = nil, nil
	local pass: number? = if OpenLuck.V2 and featureOn("OddsBoostFix") then OpenLuck.PassFactorOf(player) else nil
	if p3Rule() ~= nil then
		-- Luck P3 additive : chaque ×N à part, par les lectures du tirage (OpenLuck.P3Parts, P3Event).
		dose, pass = OpenLuck.DoseFactorOf(player), OpenLuck.PassFactorOf(player)
		event, admin = OpenLuck.P3Event()
	end
	return {
		Dose = dose,
		Admin = admin,
		-- 18/12 (OddsConform) : crochetage à chaque ouverture (C2), gamepass ×2 Luck maintenant et après son achat (C1).
		Lockpick = if conform and ChanceDetails.LockpickOf(player) then true else nil,
		PassNow = if conform and OpenLuck.V2 then OpenLuck.PassFactorOf(player) else nil,
		PassBuy = passBuy,
		PassOwned = passOwned, -- L-1035 : paliers de Luck permanente possédés ; nil : compte restreint
		-- 18/12 (OddsBoostFix) : le gamepass ×2 Luck, déjà compris dans Personal ; ForOffer le garde sous la dose achetée.
		Pass = pass,
		Server = OpenLuck.ServerLuckFor(player),
		Skill = OpenLuck.SkillFactorOf(player),
		Personal = OpenLuck.PersonalFactorOf(player),
		Gift = OpenLuck.GiftFactorOf(player), -- 12/12 : cadeau du groupe (GroupGiftClaim)
		-- 13/12 (audit, colis P3) : le bonus que startReveal passe à drawLuckV2 ; l'admin abuse quand EventLuck est coupé.
		Event = event,
		Mega = (player :: any):GetAttribute(AdminTarget.LuckAttribute), -- 13/12 : méga tirage d'un admin (prochaine ouverture)
	}
end

function ChanceDetails.ItemPercent(zone: number, boxRarity: string, itemId: string, parts: Parts?): number?
	local box = ChanceDetails.Box(zone, boxRarity, parts)
	if box == nil then
		return nil
	end
	for _, line in box.Items do
		if line.Id == itemId then
			return line.Percent
		end
	end
	return 0
end

function ChanceDetails.Shelf(zone: number, parts: Parts?): { any }
	local out = {}
	local odds = ShelfBoxes.ZoneOdds[zone]
	if odds == nil then
		return out
	end
	local total = 0
	for _, weight in odds do
		total += math.max(weight, 0)
	end
	for boxRarity, weight in odds do
		if weight > 0 and total > 0 then
			local box = ChanceDetails.Box(zone, boxRarity, parts)
			if box then
				table.insert(out, { Box = boxRarity, BoxPercent = 100 * weight / total, Rarities = box.Rarities, Items = box.Items })
			end
		end
	end
	table.sort(out, function(a: any, b: any): boolean
		return orderOf(a.Box) > orderOf(b.Box)
	end)
	return out
end

function ChanceDetails.ShelfStock(zone: number, serverLuck: number?): { Line }
	local out: { Line } = {}
	local base = ShelfBoxes.ZoneOdds[zone]
	if base == nil then
		return out
	end
	local odds = base
	-- Comme StoreHeistService.drawRarity.
	local multiplier = if OpenLuck.V2 then OpenLuck.Bought({ Server = serverLuck }) else 1
	if type(multiplier) == "number" and multiplier > 1 then
		odds = OpenLuck.ShelfOdds(odds, Rarities.List, multiplier) -- Luck P3 (18/12) : K3 allumé ; coupé : StockOdds
	end
	local total = 0
	for _, rarity in Rarities.List do
		total += math.max(odds[rarity.Id] or 0, 0)
	end
	if total <= 0 then
		return out
	end
	for _, rarity in Rarities.List do
		-- Les raretés que la zone met en rayon sans bonus, même tombées à 0 % (maintenant et après l'achat : mêmes lignes).
		local weight = math.max(odds[rarity.Id] or 0, 0)
		if weight > 0 or (base[rarity.Id] or 0) > 0 then
			table.insert(out, { Id = rarity.Id, Rarity = rarity.Id, Percent = 100 * weight / total })
		end
	end
	sortLines(out)
	return out
end

function ChanceDetails.ServerLuckNow(): number?
	local value = (workspace :: any):GetAttribute("ServerLuck")
	return if type(value) == "number" and value == value and value > 1 then value else nil
end

function ChanceDetails.ServerLuckAfter(factor: number): number
	return math.max(ChanceDetails.ServerLuckNow() or 1, factor)
end

function ChanceDetails.ServerLuckQueue(factor: number): string
	local now = ChanceDetails.ServerLuckNow()
	if now == nil or factor >= now then
		return "Active"
	end
	local queued = (workspace :: any):GetAttribute(Monetization.ServerLuck.QueuedMaxAttribute)
	local waiting = if type(queued) == "number" and queued == queued then queued else 0
	return if waiting < factor then "Next" else "Queued"
end

function ChanceDetails.Wheel(parts: Parts?, bestZone: number): { any }
	local p: Parts = parts or ({} :: Parts)
	local luck = 1
	local sum = ChanceDetails.P3Sum(p, false) -- Luck P3 additive : comme OpenLuck.WheelLuck (dose + gamepass + Server Luck)
	if sum ~= nil then
		luck = sum
	elseif OpenLuck.V2 then
		local value = OpenLuck.Bought({ Server = p.Server, Personal = p.Personal })
		luck = if type(value) == "number" and value >= 1 then value else 1
	end
	local percents = Wheel.Percents(Wheel.LuckyWeights(luck, OpenLuck.Shift))
	local out = {}
	for index, sector in Wheel.Sectors do
		local percent = percents[index] or 0
		local entry: any = { Index = index, Label = sector.Label, Percent = percent }
		local prize = sector.Prize
		if type(prize) == "table" and prize.Kind == "ZoneBox" then
			local rule = Rewards.ZoneBox[prize.Rule or ""]
			local zone = if rule then ZoneBoxOdds.Zone(rule, bestZone) else nil
			if rule and zone then
				local items: { [string]: Line } = {}
				for _, chance in ZoneBoxOdds.Chances(rule, zone) do
					spread(items, zone, chance.Id, percent * chance.Chance / 100)
				end
				local lines: { Line } = {}
				for _, line in items do
					table.insert(lines, line)
				end
				sortLines(lines)
				entry.Zone = zone
				entry.Items = lines
			end
		end
		table.insert(out, entry)
	end
	return out
end

-- 08/12 (L-583) : vue « Détails des chances » avant l'achat (Features.ChanceDetailsView ; RobuxShop/ChanceView). -------

export type Row = { Id: string, Rarity: string?, Now: number, After: number?, Active: number? }
export type BoxView = { Box: string, BoxPercent: number?, Rarities: { Row }, Items: { Row } }
export type OfferView = {
	Key: string,
	Kind: string, -- "ServerLuck" | "PersonalLuck" | "Crate"
	Factor: number?, -- facteur acheté (Server Luck, ×3 Luck, palier de Luck) ; caisse : la chance du joueur
	Queue: string?, -- Server Luck : ServerLuckQueue(Factor)
	Columns: { string }, -- "Now", puis "After" et "Active" s'il y a lieu
	Shelf: { Row }?, -- Server Luck : prochain colis mis en rayon dans la zone
	Boxes: { BoxView },
	Mutations: { Row }?, -- OddsConform : Server Luck, mutation d'effet de chaque objet tiré (ordre de Mutations.Effects)
	Weights: { Row }?, -- Luck P3 : classes de poids de l'objet tiré (Normal, Huge, Colossal, Titan, Cosmic)
	Sums: { Now: number, After: number, Active: number? }?, -- Luck P3 additive : somme des ×N de chaque colonne (×1 sans aucun)
	Picks: number?, -- OddsConform : réussites au crochetage de toutes les colonnes (nil : pas de crochetage)
	PickSteps: number?, -- OddsConform : réussites d'une série complète
	WithoutWith: boolean?, -- OddsWithoutWith : Now = sans ce boost, After = avec ce boost (ChanceView : WITHOUT / WITH)
}

-- Lignes Now, After et Active réunies par Id (0 quand une ligne manque d'un côté), triées comme sortLines.
local function merge(now: { Line }, after: { Line }?, active: { Line }?): { Row }
	local byId: { [string]: Row } = {}
	local rows: { Row } = {}
	local function take(lines: { Line }?, field: string)
		if lines == nil then
			return
		end
		for _, line in lines do
			local row = byId[line.Id]
			if row == nil then
				local made: Row = {
					Id = line.Id,
					Rarity = line.Rarity,
					Now = 0,
					After = if after ~= nil then 0 else nil,
					Active = if active ~= nil then 0 else nil,
				}
				byId[line.Id] = made
				table.insert(rows, made)
				row = made
			end
			(row :: any)[field] = line.Percent
		end
	end
	take(now, "Now")
	take(after, "After")
	take(active, "Active")
	sortLines(rows :: any)
	return rows
end

local function crateBase(index: number): number
	local value = tonumber(Monetization.Crate.Odds[index]) or 0
	return if value == value and value > 0 and value < math.huge then value else 0
end

function ChanceDetails.CrateLuckOn(): boolean
	return featureOn("CrateLuck")
end

function ChanceDetails.CrateLuck(parts: Parts?): number
	if parts == nil or not ChanceDetails.CrateLuckOn() then
		return 1
	end
	local boost = ChanceDetails.P3Sum(parts, false)
	if boost ~= nil then
		-- Luck P3 additive : la somme des bonus du joueur (dose, gamepass, Server Luck ; ni événement ni crochetage pour la
		-- caisse, comme avant).
		return if boost == boost and boost > 1 and boost < math.huge then boost else 1
	end
	local combine: any = { Table = 1, Event = nil, Server = parts.Server, Skill = parts.Skill, Gift = parts.Gift }
	if OpenLuck.V2 then
		combine.Personal = parts.Personal
	end
	local luck = OpenLuck.Combine(combine)
	return if type(luck) == "number" and luck == luck and luck > 1 and luck < math.huge then luck else 1
end

function ChanceDetails.CrateWeights(luck: number?): { number }
	local crate = Monetization.Crate
	local weights: { number } = {}
	for index in crate.Items do
		weights[index] = crateBase(index)
	end
	if type(luck) ~= "number" or luck ~= luck or luck <= 1 or luck == math.huge then
		return weights
	end
	local byRarity: { [string]: number } = {}
	for index, itemId in crate.Items do
		local item = Items.ById[itemId]
		if item == nil or Rarities.ById[item.Rarity] == nil then
			return weights -- objet ou rareté inconnus : chances fixes
		end
		byRarity[item.Rarity] = (byRarity[item.Rarity] or 0) + weights[index]
	end
	local shifted = OpenLuck.StockOdds(byRarity, Rarities.List, luck)
	if p3Rule() ~= nil then
		-- Luck P3 : plus de saturation. Tant que la chance restante vide la rareté la plus basse encore présente, on la vide
		-- (facteur exact qui la met à 0), puis la même règle repart de la rareté suivante avec le reste de la chance.
		local left: number = luck
		shifted = table.clone(byRarity)
		for _ = 1, #Rarities.List do
			local baseId: string? = nil
			local above = 0
			for _, rarity in Rarities.List do
				local weight = math.max(shifted[rarity.Id] or 0, 0)
				if weight > 0 and baseId == nil then
					baseId = rarity.Id
				elseif weight > 0 then
					above += weight
				end
			end
			if baseId == nil or above <= 0 then
				break -- une seule rareté reste : rien à monter
			end
			local empties = 1 + shifted[baseId] / above -- chance qui vide juste la plus basse
			if left <= empties then
				shifted = OpenLuck.StockOdds(shifted, Rarities.List, left)
				break
			end
			for rarityId, weight in shifted do
				shifted[rarityId] = if rarityId == baseId then 0 else weight * empties
			end
			left /= empties
		end
	end
	for index, itemId in crate.Items do
		local rarity = Items.ById[itemId].Rarity
		local base = byRarity[rarity]
		weights[index] = if base > 0 then weights[index] * math.max(shifted[rarity] or 0, 0) / base else 0
	end
	return weights
end

function ChanceDetails.CratePercents(parts: Parts?): { number }
	local weights = ChanceDetails.CrateWeights(ChanceDetails.CrateLuck(parts))
	local total = 0
	for _, weight in weights do
		total += weight
	end
	local out: { number } = {}
	for index, weight in weights do
		out[index] = if total > 0 then 100 * weight / total else 0
	end
	return out
end

function ChanceDetails.CrateTexts(parts: Parts?): { string }?
	if not ChanceDetails.CrateLuckOn() then
		return nil
	end
	local texts = ChanceDetails.Texts(ChanceDetails.CratePercents(parts))
	for index, text in texts do
		-- « 30.00% » → « 30% », « 62.50% » → « 62.5% » : comme les cases d'avant pour un nombre rond.
		local number = string.match(text, "^(%d+%.%d+)%%$")
		if number ~= nil then
			number = string.gsub(string.gsub(number, "0+$", ""), "%.$", "")
			texts[index] = number .. "%"
		end
	end
	return texts
end

function ChanceDetails.Crate(parts: Parts?): { Rarities: { Line }, Items: { Line } }
	local crate = Monetization.Crate
	local weights = ChanceDetails.CrateWeights(ChanceDetails.CrateLuck(parts))
	local total = 0
	for index in crate.Items do
		total += weights[index]
	end
	local items: { Line } = {}
	local byRarity: { [string]: number } = {}
	if total > 0 then
		for index, itemId in crate.Items do
			if crateBase(index) > 0 then -- une case que la chance a vidée reste listée, à 0 %
				local item = Items.ById[itemId]
				local rarity: string? = if item then item.Rarity else nil
				local percent = 100 * weights[index] / total
				table.insert(items, { Id = itemId, Rarity = rarity, Percent = percent })
				if rarity then
					byRarity[rarity] = (byRarity[rarity] or 0) + percent
				end
			end
		end
	end
	local rarities: { Line } = {}
	for rarityId, percent in byRarity do
		table.insert(rarities, { Id = rarityId, Rarity = rarityId, Percent = percent })
	end
	sortLines(rarities)
	sortLines(items)
	return { Rarities = rarities, Items = items }
end

function ChanceDetails.OfferKind(key: string): string?
	if key == "Luck3" or (Monetization.IsLuckPass(key) and ChanceDetails.ConformOn()) then
		return "PersonalLuck"
	end
	local product = Monetization.ProductByKey[key]
	if product ~= nil and type(product.Luck) == "number" then
		return "ServerLuck"
	end
	local crate = Monetization.Crate
	if key == crate.KeyPrefix then
		return "Crate"
	end
	for _, pack in crate.Packs do
		if key == `{crate.KeyPrefix}{pack.Count}` then
			return "Crate"
		end
	end
	return nil
end

-- Lignes de `lines(parts)` (même ordre dans chaque colonne, pas triées par rareté) en colonnes Now, After et Active.
local function sameOrder(lines: (Parts?) -> { Line }, now: Parts, after: Parts, active: Parts?): { Row }
	local nowLines, afterLines = lines(now), lines(after)
	local activeLines = if active ~= nil then lines(active) else nil
	local rows: { Row } = {}
	for index, line in nowLines do
		table.insert(rows, {
			Id = line.Id,
			Now = line.Percent,
			After = afterLines[index].Percent,
			Active = if activeLines then activeLines[index].Percent else nil,
		})
	end
	return rows
end

local function valid(value: number?): number
	return if type(value) == "number" and value == value and value >= 1 and value < math.huge then value else 1
end

-- L-1035 : ×N de Luck permanente du joueur sans, puis avec, le gamepass `key` (le plus haut palier possédé compte seul). Sans
-- PassOwned (compte restreint : PassBuy = 1) : sans gamepass, puis PassBuy.
local function luckPassColumns(key: string, parts: Parts): (number, number)
	local owned = parts.PassOwned
	if owned == nil then
		return 1, valid(parts.PassBuy)
	end
	local function best(with: boolean): number
		return Monetization.LuckMultiplier(function(other: string): boolean
			return if other == key then with else owned[other] == true
		end)
	end
	return best(false), best(true)
end

function ChanceDetails.ForOffer(key: string, now: Parts?, zone: number, picks: number?): OfferView?
	local kind = ChanceDetails.OfferKind(key)
	if kind == nil then
		return nil
	end
	if kind == "Crate" then
		local crate = ChanceDetails.Crate(now) -- 18/12 (CrateLuck) : à la chance actuelle du joueur ; coupé : chances fixes
		local crateView: OfferView = {
			Key = key,
			Kind = kind,
			Factor = ChanceDetails.CrateLuck(now), -- L-1035 : la chance du tirage, écrite dans la note
			Columns = { "Now" },
			Boxes = { { Box = "Crate", Rarities = merge(crate.Rarities), Items = merge(crate.Items) } },
		}
		return crateView
	end
	local base: Parts = table.clone(now or ({} :: Parts))
	base.Picks = nil
	local pickSteps: number? = nil
	if ChanceDetails.ConformOn() and base.Lockpick == true then
		-- C2 : chaque colonne au même résultat de crochetage (0 par défaut : le minimum garanti).
		pickSteps = ChanceDetails.PickSteps()
		local wanted = if type(picks) == "number" and picks == picks then math.floor(picks) else 0
		base.Picks = math.clamp(wanted, 0, pickSteps :: number)
	end
	local after: Parts = table.clone(base)
	local active: Parts? = nil
	local view: OfferView = { Key = key, Kind = kind, Columns = { "Now", "After" }, Boxes = {}, Picks = base.Picks, PickSteps = pickSteps }
	if featureOn("OddsWithoutWith") then
		-- Cantin 18/12 (Play DEV : « avant et après, toujours les mêmes stats ») : colonne Now = les chances SANS ce boost (retiré
		-- des parts du joueur, tout le reste identique : Server, crochetage, événements), After = AVEC ce boost ; la différence
		-- se voit que le joueur l'ait déjà ou non. Server Luck : sans aucune Server Luck, puis avec ce facteur (pas de colonne
		-- Active : « avec » est déjà le facteur qui tourne). Chaque colonne = le tirage du serveur pour ces parts.
		local without: Parts = table.clone(base)
		local with: Parts = table.clone(base)
		view.WithoutWith = true
		if kind == "ServerLuck" then
			local factor = Monetization.ProductByKey[key].Luck :: number
			view.Factor = factor
			view.Queue = ChanceDetails.ServerLuckQueue(factor)
			without.Server = nil
			with.Server = factor
			if ChanceDetails.ConformOn() and p3Rule() == nil then
				view.Mutations = sameOrder(ChanceDetails.Mutations, without, with)
			end
			view.Shelf = merge(ChanceDetails.ShelfStock(zone, nil), ChanceDetails.ShelfStock(zone, factor))
		elseif Monetization.IsLuckPass(key) then
			-- Personal = dose × gamepass (OpenLuck.PersonalFactorOf) : la même dose, sans puis avec ce palier de Luck.
			local passWithout, passWith = luckPassColumns(key, base)
			local dose = valid(base.Personal) / valid(base.PassNow)
			view.Factor = passWith
			without.Personal = dose * passWithout
			with.Personal = dose * passWith
			without.Pass = passWithout -- Luck P3 additive : le gamepass est un ×N à part (×1 : pas un bonus)
			with.Pass = passWith
		else
			local config = ShelfOpen.LuckV2
			local factor = if type(config) == "table" and type(config.PersonalFactor) == "number" then config.PersonalFactor else 1
			-- Le gamepass ×2 Luck du joueur reste (Pass avec OddsBoostFix, sinon PassNow) ; seule la dose change.
			local pass = if base.Pass ~= nil then valid(base.Pass) else valid(base.PassNow)
			view.Factor = factor
			without.Personal = pass
			with.Personal = factor * pass
			without.Dose = nil -- Luck P3 additive : la dose est un ×N à part
			with.Dose = factor
		end
		base, after = without, with
	elseif kind == "ServerLuck" then
		local factor = Monetization.ProductByKey[key].Luck :: number
		local queue = ChanceDetails.ServerLuckQueue(factor)
		view.Factor = factor
		view.Queue = queue
		after.Server = ChanceDetails.ServerLuckAfter(factor)
		local activeShelf: { Line }? = nil
		if queue ~= "Active" then
			local whenActive: Parts = table.clone(base)
			whenActive.Server = factor
			active = whenActive
			table.insert(view.Columns, "Active")
			activeShelf = ChanceDetails.ShelfStock(zone, factor)
		end
		if ChanceDetails.ConformOn() and p3Rule() == nil then
			view.Mutations = sameOrder(ChanceDetails.Mutations, base, after, active)
		end
		view.Shelf = merge(
			ChanceDetails.ShelfStock(zone, ChanceDetails.ServerLuckNow()),
			ChanceDetails.ShelfStock(zone, ChanceDetails.ServerLuckAfter(factor)),
			activeShelf
		)
	elseif Monetization.IsLuckPass(key) then
		-- C1 : après l'achat du gamepass, PersonalFactorOf = dose en cours × gamepass (déjà possédé : rien ne change).
		local passNow = valid(base.PassNow)
		local _, passWith = luckPassColumns(key, base)
		local personal = if type(base.Personal) == "number" and base.Personal > 0 then base.Personal else 1
		view.Factor = passWith
		after.Personal = personal / passNow * math.max(passNow, passWith)
		-- Luck P3 additive : le gamepass est un ×N à part (déjà possédé : rien ne change).
		after.Pass = math.max(valid(base.Pass), passWith)
	else
		local dose = ShelfOpen.LuckV2
		local factor = if type(dose) == "table" and type(dose.PersonalFactor) == "number" then dose.PersonalFactor else 1
		view.Factor = factor
		-- 18/12 (OddsBoostFix) : après l'achat, PersonalFactorOf = dose × gamepass ×2 Luck (base.Pass ; nil coupé : la dose seule).
		local pass = base.Pass
		after.Personal = if type(pass) == "number" and pass == pass and pass > 1 and pass < math.huge then factor * pass else factor
		after.Dose = factor -- Luck P3 additive : la dose est un ×N à part (déjà en cours : un rachat la prolonge, même ×N)
	end
	if p3Rule() ~= nil then
		-- Luck P3 : toute offre de chance change les mutations et le poids de l'objet tiré.
		view.Mutations = sameOrder(ChanceDetails.Mutations, base, after, active)
		view.Weights = sameOrder(ChanceDetails.Weights, base, after, active)
		-- Luck P3 additive : la somme des ×N de chaque colonne (« Luck bonuses add up: ×5 → ×8 »), sans le crochetage.
		view.Sums = { Now = ChanceDetails.P3Sum(base) :: number, After = ChanceDetails.P3Sum(after) :: number, Active = if active ~= nil then ChanceDetails.P3Sum(active) else nil }
	end
	local afterBoxes: { [string]: any } = {}
	for _, box in ChanceDetails.Shelf(zone, after) do
		afterBoxes[box.Box] = box
	end
	local activeBoxes: { [string]: any } = {}
	if active ~= nil then
		for _, box in ChanceDetails.Shelf(zone, active) do
			activeBoxes[box.Box] = box
		end
	end
	local none: { Line } = {}
	for _, box in ChanceDetails.Shelf(zone, base) do
		local later = afterBoxes[box.Box]
		local running = activeBoxes[box.Box]
		local runningRarities: { Line }? = if active == nil then nil elseif running then running.Rarities else none
		local runningItems: { Line }? = if active == nil then nil elseif running then running.Items else none
		table.insert(view.Boxes, {
			Box = box.Box,
			BoxPercent = box.BoxPercent,
			Rarities = merge(box.Rarities, if later then later.Rarities else none, runningRarities),
			Items = merge(box.Items, if later then later.Items else none, runningItems),
		})
	end
	return view
end

-- L-885 : grille de 1e-10 point, en entiers (un double les tient exactement jusqu'à 100 %).
local GRID_DIGITS = 10
local GRID_ONE = 10 ^ GRID_DIGITS

local function decimalsFor(percent: number): number
	local exponent = math.floor(math.log10(percent))
	if percent >= 10 ^ (exponent + 1) then
		exponent += 1
	elseif percent < 10 ^ exponent then
		exponent -= 1
	end
	return math.clamp(4 - exponent, 2, GRID_DIGITS)
end

local function gridText(units: number, minDecimals: number): string
	local whole = math.floor(units / GRID_ONE)
	local fraction = string.format(`%0{GRID_DIGITS}d`, units - whole * GRID_ONE)
	local decimals = minDecimals
	while decimals < GRID_DIGITS and units % 10 ^ (GRID_DIGITS - decimals) ~= 0 do
		decimals += 1
	end
	local digits = string.sub(fraction, 1, decimals)
	while #digits > 2 and string.sub(digits, -1) == "0" do
		digits = string.sub(digits, 1, -2)
	end
	return string.format("%d.%s%%", whole, digits)
end

function ChanceDetails.Texts(percents: { number }): { string }
	local units: { number } = {}
	local decimals: { number } = {}
	local sum, total, largest = 0, 0, 0
	for index, percent in percents do
		local value = if percent ~= percent or percent <= 0 then 0 else percent
		sum += value
		decimals[index] = if value > 0 then decimalsFor(value) else 2
		local step = 10 ^ (GRID_DIGITS - decimals[index])
		local rounded = math.floor(value * 10 ^ decimals[index] + 0.5)
		units[index] = if value > 0 then math.max(rounded, 1) * step else 0 -- jamais 0 pour une chance non nulle
		total += units[index]
		if value > (percents[largest] or 0) then
			largest = index
		end
	end
	if largest > 0 and math.abs(sum - 100) < 1e-6 then
		local fixed = units[largest] + (100 * GRID_ONE - total)
		if fixed > 0 then
			units[largest] = fixed
		end
	end
	local out: { string } = {}
	for index in percents do
		out[index] = if units[index] <= 0 then "0%" else gridText(units[index], decimals[index])
	end
	return out
end

function ChanceDetails.Text(percent: number): string
	if percent ~= percent or percent <= 0 then
		return "0%"
	end
	local decimals = 2
	if percent < 0.01 then
		decimals = math.clamp(math.ceil(-math.log10(percent)) + 1, 2, 10)
	end
	return string.format(`%.{decimals}f%%`, percent)
end

return ChanceDetails

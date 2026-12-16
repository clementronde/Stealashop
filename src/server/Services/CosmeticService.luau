--!strict
-- CosmeticService (DEV-032) : auras et trails possédés, équipés, multiplicateurs et effets
-- (Partie 1, sections 5.10, 7.1 et 7.4 ; remote EquipCosmetic 9.4 ; sauvegarde 9.5 :
-- Cosmetics.Auras, Cosmetics.Trails, Cosmetics.EquippedAura et Cosmetics.EquippedTrail).
--
-- Rôle :
--   - possession : on garde tout ce qu'on a acheté (5.10). L'achat lui-même (prix, argent) est
--     fait par ShopService (BuyItem), qui appelle Grant une fois l'achat payé ;
--   - équipement : une aura et un trail à la fois. Le remote EquipCosmetic(cosmeticId) équipe une
--     aura ou un trail possédé, à la place de celui du même type ; le renvoyer pour l'objet déjà
--     équipé l'enlève. C'est enregistré dans le profil ;
--   - multiplicateurs (7.1) : remplace les points d'accroche ToolService.GetAuraMultiplier
--     (dégâts = puissance × (1 + Force / 100) × M aura) et StatsService.GetTrailMultiplier
--     (WalkSpeed = min(70, 16 + 0,05 × Vitesse × M trail)), puis appelle ToolService.RefreshDamage
--     et StatsService.Refresh au chargement du profil et à chaque changement : l'attribut Damage
--     du HUD et la WalkSpeed suivent ;
--   - effets visibles par tous (5.10), créés ici sur le personnage à chaque apparition, retirés à
--     la mort (code de construction dans Shared/CosmeticFx depuis le 06/12 ; Features.ClientCosmetics /
--     ClientCosmeticsDev allumé : le serveur n'en crée plus aucun, chaque client les construit lui-même avec le même
--     code, CosmeticFxController ; la décision, les attributs et les multiplicateurs restent ici) :
--       aura  : pièce invisible CosmeticAura soudée au HumanoidRootPart, autour du corps, avec des
--               particules et une lumière, plus fournies à chaque palier (étincelles en plus à
--               partir du palier 3) ;
--       trail : Trail CosmeticTrail entre deux Attachments du HumanoidRootPart, dans le dos
--               (CosmeticTrailTop et CosmeticTrailBottom) : il se voit surtout en courant.
--     Texture : celle de Clément (MOD-045), le Decal nommé comme le champ Texture de
--     Config/Cosmetics, cherché dans ReplicatedStorage/Assets, sous-dossiers compris. Tant qu'il
--     manque : V0, texture d'étincelles livrée avec Roblox (aura) ou ruban uni (trail). La couleur
--     du palier (Config/Cosmetics, Color) teinte particules, lumière et trail.
--     Objets natifs seulement (Part, WeldConstraint, Attachment, ParticleEmitter, PointLight,
--     Trail), aucun script dans le personnage.
--   - effets complets de Clément (vague 26, L-097 point 1), prioritaires sur ceux ci-dessus : le
--     modèle FX_Aura_<Nom> ou FX_Trail_<Nom> (même nom que le champ Texture de Config/Cosmetics,
--     cherché dans ReplicatedStorage/Assets, sous-dossiers compris : Assets/FX/Auras, Assets/FX/Trails)
--     reprend les pièces R15 (UpperTorso, Head, mains, pieds, HumanoidRootPart). Chaque Attachment
--     d'une pièce du modèle est copié, avec ses émetteurs, lumières, Beams et Trails, sur la pièce de
--     même nom du personnage (même CFrame relatif). Un Beam ou un Trail qui relie deux Attachments du
--     modèle est relié aux copies ; s'il vise une pièce que le personnage n'a pas, il est retiré.
--     Chaque copie porte l'attribut CosmeticFx (« Aura » ou « Trail ») et CosmeticId ; une copie
--     d'aura porte aussi le tag CosmeticAura, et ses ParticleEmitter l'attribut FullRate (comme la
--     pièce V0). Retirées au changement et à la mort ; le personnage part avec le joueur. Sans modèle
--     (ou sans aucune pièce commune avec le personnage) : l'effet V0 ci-dessus.
--   - pièces soudées (vague 63, a210, L-206) : toute BasePart ou tout Model du modèle FX_ qui porte l'attribut
--     WeldTo (« Head » ou « HumanoidRootPart » ; le plus haut seulement, ses enfants viennent avec) est cloné dans
--     le personnage et soudé à la pièce de ce nom par une Weld CosmeticWeld (C0 = CFrame relatif à la pièce WeldTo du
--     modèle ; un Model est d'abord soudé à son PrimaryPart). Pièces décrochées, sans collision, sans masse, sans
--     contact ni requête. Une pièce au sol (bas à moins de GROUND_HEIGHT du sol du modèle) soudée au
--     HumanoidRootPart garde sa hauteur au-dessus des pieds, comme les Attachments au sol. Chaque clone porte
--     CosmeticFx, CosmeticId et le tag CosmeticPiece (mouvement Spin, Orbit, Tumble, Period : CosmeticController) ;
--     ses pièces et Attachments portent CosmeticFx (et, pour une aura, le tag CosmeticAura et FullRate). Retirés
--     avec l'aura, au changement et à la mort.
--   - auras de Clément (vague 63, proposition a210 ; en jeu depuis la vague 66) : au chargement du profil, chaque ancienne
--     aura possédée ou équipée devient sa remplaçante (Config/Cosmetics.Migration) ; Grant, Equip et Owns lisent
--     l'Id à jour (Cosmetics.Current).
--   - auras retirées (L-645, Features.AurasRemoved / AurasRemovedDev, Config/AuraMerge, relu au moment de l'action) :
--     l'aura équipée reste dans la sauvegarde (Cosmetics.EquippedAura, comme les auras possédées) mais compte comme
--     aucune : pas d'attribut EquippedAura, pas d'effet, multiplicateur 1 ; Grant et Equip d'une aura rendent false et
--     le remote EquipCosmetic d'une aura est refusé (Notify). Au changement de l'interrupteur sur ce serveur, chaque
--     joueur est remis d'accord (Refresh). Trails : inchangés.
--   - trail le plus rapide équipé tout seul (Cantin 17/12, L-935 point 27, Features.AutoEquipFastestTrail /
--     AutoEquipFastestTrailDev, relu à chaque don et chargement) : au chargement du profil, et quand Grant donne un trail
--     plus rapide (Multiplier) que celui porté, le trail possédé le plus rapide est équipé ; égalité : celui porté reste.
--     Un trail moins rapide équipé à la main reste porté jusqu'au prochain trail plus rapide obtenu ou la prochaine
--     connexion (aucun champ ajouté au profil). Le bandeau (L-941) redemande l'équipement du trail qu'il vient de vendre :
--     dans les AUTO_EQUIP_GRACE s qui suivent, ce EquipCosmetic ne le retire pas. Coupé : comme avant.
-- Le serveur décide tout. Un refus qu'un joueur honnête peut rencontrer (objet pas possédé,
-- sauvegarde pas encore chargée) reçoit un Notify en anglais (L-036) ; un Id inconnu, impossible
-- depuis l'UI, n'est écrit que dans la sortie, en Studio.
--
-- API (serveur) :
--   CosmeticService.Owns(player, cosmeticId) -> boolean
--       true si le profil est chargé et que l'aura ou le trail est possédé.
--   CosmeticService.Grant(player, cosmeticId) -> boolean
--       Ajoute l'aura ou le trail aux possédés, sans l'équiper. true aussi s'il était déjà
--       possédé ; false si le profil n'est pas chargé ou si l'Id est inconnu de Config/Cosmetics.
--       Ne touche pas à l'argent : ShopService vérifie le prix et Owns, appelle
--       DataService.SpendCash, puis Grant.
--   CosmeticService.Equip(player, cosmeticId) -> boolean
--       Équipe un objet possédé à la place de celui du même type (rien ne change s'il l'est déjà).
--       false si le profil n'est pas chargé, l'Id inconnu ou l'objet pas possédé.
--   CosmeticService.Unequip(player, kind) -> boolean
--       Retire l'aura (kind = "Aura") ou le trail (kind = "Trail") équipé.
--   CosmeticService.GetEquippedId(player, kind) -> string?
--       Objet équipé de ce type ; un Id enregistré inconnu ou pas possédé compte comme rien.
--   CosmeticService.Refresh(player)
--       Attributs, effets, dégâts et vitesse remis d'accord avec le profil (vague 51 : renaissance).
--   CosmeticService.GetAuraMultiplier(player) -> number     M aura, 1 sans aura (7.1)
--   CosmeticService.GetTrailMultiplier(player) -> number    M trail, 1 sans trail (7.1)
--
-- Attributs du Player (écrits seulement ici, lus par AuraShopController) :
--   OwnedCosmetics   Id possédés connus de Config/Cosmetics, séparés par des virgules (« Spark,Dust »)
--   EquippedAura     Id de l'aura équipée ; absent sans aura
--   EquippedTrail    Id du trail équipé ; absent sans trail
-- Lu par CosmeticController (client) : les copies des modèles FX_ portent l'attribut CosmeticFx ;
-- la pièce CosmeticAura et chaque Attachment copié d'une aura portent le tag de code « CosmeticAura »
-- (pas un tag de la map) et chacun de ses ParticleEmitter l'attribut FullRate (débit plein).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Cosmetics = require(Shared.Config.Cosmetics)
local CosmeticFx = require(Shared.CosmeticFx)
local Net = require(Shared.Net.Net)
local ProfileTypes = require(Shared.Types.Profile)

local DataService = require(script.Parent.DataService)
local StatsService = require(script.Parent.StatsService)
local ToolService = require(script.Parent.ToolService)

-- L-645 (Features.AurasRemoved) : Config/AuraMerge, chargé s'il est là (bancs à liste de modules fixe : auras d'avant).
local AuraMerge: any = (function(): any
	local ok, result = pcall(function(): any
		local module = Shared.Config:FindFirstChild("AuraMerge")
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end)()

local function aurasRemoved(): boolean
	return AuraMerge ~= nil and AuraMerge.On() == true
end

-- Cantin 17/12, L-935 point 27 : Shared/LiveFeatures chargé s'il est là (bancs à liste de modules fixe : coupé).
local AUTO_TRAIL_SWITCH = "AutoEquipFastestTrail"
local LiveFeatures: any = (function(): any
	local ok, result = pcall(function(): any
		local module = Shared:FindFirstChild("LiveFeatures")
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end)()

local function autoTrailOn(): boolean
	if LiveFeatures == nil then
		return false
	end
	local ok, on = pcall(LiveFeatures.On, AUTO_TRAIL_SWITCH)
	return ok and on == true
end

-- V0 (17/12) : fenêtre pendant laquelle le EquipCosmetic du bandeau (L-941, son attente BUY_WAIT = 5 s) ne retire pas
-- le trail qui vient de s'équiper tout seul.
local AUTO_EQUIP_GRACE = 5

type Data = ProfileTypes.Data
type Cosmetic = Cosmetics.Cosmetic
type Kind = Cosmetics.CosmeticKind

-- Effets dans le personnage : construits par Shared/CosmeticFx (noms, attributs et tags dans son en-tête).
local ROOT_PART = "HumanoidRootPart"

-- Attributs du Player : mêmes noms dans AuraShopController (et CosmeticFxController).
local OWNED_ATTRIBUTE = "OwnedCosmetics"
local AURA_ATTRIBUTE = "EquippedAura"
local TRAIL_ATTRIBUTE = "EquippedTrail"

-- V0 proposé, absent du doc : attente max (s) du HumanoidRootPart d'un perso qui apparaît.
local ROOT_WAIT = 10

-- Refus honnêtes, lus par le joueur : en anglais (L-036).
local MESSAGES = {
	NotLoaded = "Your save is still loading. Try again in a moment.",
	AurasRemoved = "Auras are gone: weapons hit harder instead!", -- L-645, V0 proposé
}

local function notOwnedMessage(def: Cosmetic): string
	local word = if def.Kind == "Aura" then "aura" else "trail"
	return `You don't own the {def.DisplayName} {word} yet: buy it first.`
end

local IS_STUDIO = RunService:IsStudio()

local CosmeticService = {}

local watched: { [Player]: boolean } = {}
local reported: { [string]: boolean } = {}
-- L-935 point 27 : dernier trail équipé tout seul par Grant (Id, os.clock()), pour le EquipCosmetic du bandeau.
local autoEquipped: { [Player]: { id: string, at: number } } = {}

-- Une ligne de sortie par sujet, en Studio seulement.
local function reportOnce(key: string, message: string)
	if IS_STUDIO and not reported[key] then
		reported[key] = true
		print(message)
	end
end

local function notify(player: Player, message: string)
	local ok, err = pcall(function()
		Net.Server.Notify:Fire(player, message, "Warning")
	end)
	if not ok then
		warn(`[CosmeticService] Notify vers {player.Name} : {err}`)
	end
end

-- Profil ------------------------------------------------------------------------------------

local function ownedList(data: Data, kind: Kind): { string }
	return if kind == "Aura" then data.Cosmetics.Auras else data.Cosmetics.Trails
end

local function ownsDef(data: Data, def: Cosmetic): boolean
	return table.find(ownedList(data, def.Kind), def.Id) ~= nil
end

local function savedEquippedId(data: Data, kind: Kind): string?
	return if kind == "Aura" then data.Cosmetics.EquippedAura else data.Cosmetics.EquippedTrail
end

local function setEquippedId(data: Data, kind: Kind, id: string?)
	if kind == "Aura" then
		data.Cosmetics.EquippedAura = id
	else
		data.Cosmetics.EquippedTrail = id
	end
end

-- Objet équipé de ce type s'il est connu, du bon type et possédé ; sinon nil. Un Id inconnu
-- (aura d'une version plus récente du jeu) reste enregistré : on ne retire jamais un achat.
local function equippedDef(data: Data, kind: Kind): Cosmetic?
	local id = savedEquippedId(data, kind)
	local def: Cosmetic? = if type(id) == "string" then Cosmetics.ById[id] else nil
	if def ~= nil and def.Kind == kind and ownsDef(data, def) then
		return def
	end
	return nil
end

-- L-935 point 27 : trail possédé au plus grand multiplicateur ; égalité : le premier possédé.
local function fastestOwnedTrail(data: Data): Cosmetic?
	local best: Cosmetic? = nil
	for _, id in data.Cosmetics.Trails do
		local def: Cosmetic? = Cosmetics.ById[id]
		if def ~= nil and def.Kind == "Trail" and (best == nil or def.Multiplier > best.Multiplier) then
			best = def
		end
	end
	return best
end

-- L-935 point 27 : équipe dans le profil le trail possédé le plus rapide s'il va plus vite que celui porté (égalité :
-- celui porté reste). Renvoie le trail équipé, nil si rien n'a changé. Ne touche ni aux possédés ni aux attributs.
local function equipFastestTrail(data: Data): Cosmetic?
	local best = fastestOwnedTrail(data)
	local worn = equippedDef(data, "Trail")
	if best == nil or (worn ~= nil and worn.Multiplier >= best.Multiplier) then
		return nil
	end
	setEquippedId(data, "Trail", best.Id)
	return best
end

-- Objet qui compte en jeu (attribut, effet, multiplicateur) : l'objet équipé, sauf une aura quand les auras sont
-- retirées (L-645) : elle reste enregistrée, sans effet.
local function activeDef(data: Data, kind: Kind): Cosmetic?
	if kind == "Aura" and aurasRemoved() then
		return nil
	end
	return equippedDef(data, kind)
end

-- Vague 63 (a210, proposition) : chaque ancienne aura possédée devient sa remplaçante de même
-- multiplicateur (Config/Cosmetics.Migration), l'aura équipée aussi. Sans doublon. Renvoie le
-- nombre d'auras remplacées.
local function migrateLegacyAuras(data: Data): number
	local owned = data.Cosmetics.Auras
	local kept: { string } = {}
	local replaced = 0
	for _, id in owned do
		local newId: string? = Cosmetics.Migration[id]
		if newId ~= nil then
			replaced += 1
		end
		local final: string = newId or id
		if table.find(kept, final) == nil then
			table.insert(kept, final)
		end
	end
	if replaced > 0 then
		table.clear(owned)
		for _, id in kept do
			table.insert(owned, id)
		end
	end
	local equipped = data.Cosmetics.EquippedAura
	if type(equipped) == "string" and Cosmetics.Migration[equipped] ~= nil then
		data.Cosmetics.EquippedAura = Cosmetics.Migration[equipped]
	end
	return replaced
end

local function writeAttributes(player: Player, data: Data)
	local owned: { string } = {}
	local function collect(kind: Kind)
		for _, id in ownedList(data, kind) do
			local def: Cosmetic? = Cosmetics.ById[id]
			if def ~= nil and def.Kind == kind and table.find(owned, id) == nil then
				table.insert(owned, id)
			end
		end
	end
	collect("Aura")
	collect("Trail")
	player:SetAttribute(OWNED_ATTRIBUTE, table.concat(owned, ","))
	local aura = activeDef(data, "Aura")
	local trail = activeDef(data, "Trail")
	player:SetAttribute(AURA_ATTRIBUTE, if aura then aura.Id else nil)
	player:SetAttribute(TRAIL_ATTRIBUTE, if trail then trail.Id else nil)
end

-- Effets -------------------------------------------------------------------------------------

-- 06/12 (Cantin, audit L-566) : Features.ClientCosmetics / ClientCosmeticsDev, lu une fois dans Init. Allumé : le
-- serveur ne construit plus aucun effet (chaque client le fait, CosmeticFxController) ; coupé : comme avant.
local clientFx = false

local rootOf = CosmeticFx.RootOf
local isAlive = CosmeticFx.IsAlive

-- (Re)crée sur le personnage l'effet de `kind` ("Aura" ou "Trail"), ou des deux sans `kind`.
local function applyEffects(player: Player, kind: Kind?)
	if clientFx then
		return
	end
	local character = player.Character
	local data = DataService.Get(player)
	if character == nil or data == nil or not isAlive(character) then
		return
	end
	local root = rootOf(character)
	if root == nil then
		return
	end
	if kind ~= "Trail" then
		CosmeticFx.ApplyKind(character, root, "Aura", activeDef(data, "Aura"))
	end
	if kind ~= "Aura" then
		CosmeticFx.ApplyKind(character, root, "Trail", activeDef(data, "Trail"))
	end
end

local function clearEffects(character: Model)
	if clientFx then
		return
	end
	CosmeticFx.Clear(character)
end

local function onCharacter(player: Player, character: Model)
	if clientFx then
		return -- 06/12 : effets construits chez chaque client
	end
	local root = character:FindFirstChild(ROOT_PART) or character:WaitForChild(ROOT_PART, ROOT_WAIT)
	if player.Character ~= character or not watched[player] then
		return
	end
	if root == nil then
		reportOnce(ROOT_PART, `[CosmeticService] {player.Name} : pas de {ROOT_PART} dans le personnage, aura et trail non posés`)
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		-- Sans soudure à la mort, l'aura tomberait dans le vide en brillant jusqu'à la réapparition.
		humanoid.Died:Connect(function()
			clearEffects(character)
		end)
	end
	applyEffects(player)
end

local function watchPlayer(player: Player)
	if watched[player] then
		return
	end
	watched[player] = true
	player.CharacterAdded:Connect(function(character: Model)
		onCharacter(player, character)
	end)
	local character = player.Character
	if character then
		task.spawn(onCharacter, player, character)
	end
end

-- Après un équipement ou un retrait : attributs, effet et multiplicateurs.
local function onChanged(player: Player, data: Data, kind: Kind)
	writeAttributes(player, data)
	applyEffects(player, kind)
	ToolService.RefreshDamage(player)
	StatsService.Refresh(player)
	if IS_STUDIO then
		local def = activeDef(data, kind)
		local word = if kind == "Aura" then "aura" else "trail"
		print(
			if def
				then `[CosmeticService] {player.Name} : {word} {def.Id} équipé(e), ×{def.Multiplier}`
				else `[CosmeticService] {player.Name} : {word} retiré(e)`
		)
	end
end

-- API ----------------------------------------------------------------------------------------

function CosmeticService.Owns(player: Player, cosmeticId: string): boolean
	local data = DataService.Get(player)
	local def: Cosmetic? = Cosmetics.ById[Cosmetics.Current(cosmeticId)]
	return data ~= nil and def ~= nil and ownsDef(data, def)
end

function CosmeticService.Grant(player: Player, cosmeticId: string): boolean
	local data = DataService.Get(player)
	local def: Cosmetic? = Cosmetics.ById[Cosmetics.Current(cosmeticId)]
	if data == nil or def == nil then
		return false
	end
	if def.Kind == "Aura" and aurasRemoved() then
		return false -- L-645 : plus aucune aura donnée (l'appelant donne l'argent à la place : Config/AuraMerge.AuraCash)
	end
	if not ownsDef(data, def) then
		table.insert(ownedList(data, def.Kind), def.Id)
		writeAttributes(player, data)
		if def.Kind == "Trail" and autoTrailOn() then
			-- L-935 point 27 : le trail obtenu va plus vite que celui porté : le plus rapide possédé s'équipe. Protégé :
			-- le don est fait, Grant rend true quoi qu'il arrive (ShopService rendrait sinon l'argent d'un trail gardé).
			local profile: Data, granted: Cosmetic = data, def
			local ok, err = pcall(function()
				local worn = equippedDef(profile, "Trail")
				local equipped = if worn == nil or granted.Multiplier > worn.Multiplier then equipFastestTrail(profile) else nil
				if equipped ~= nil then
					autoEquipped[player] = { id = equipped.Id, at = os.clock() }
					onChanged(player, profile, "Trail")
				end
			end)
			if not ok then
				warn(`[CosmeticService] {player.Name} : trail le plus rapide pas équipé après {def.Id} : {err}`)
			end
		end
	end
	return true
end

function CosmeticService.Equip(player: Player, cosmeticId: string): boolean
	local data = DataService.Get(player)
	local def: Cosmetic? = Cosmetics.ById[Cosmetics.Current(cosmeticId)]
	if data == nil or def == nil or not ownsDef(data, def) then
		return false
	end
	if def.Kind == "Aura" and aurasRemoved() then
		return false -- L-645 : plus aucune aura équipée
	end
	if equippedDef(data, def.Kind) ~= def then
		setEquippedId(data, def.Kind, def.Id)
		onChanged(player, data, def.Kind)
	end
	return true
end

function CosmeticService.Unequip(player: Player, kind: Kind): boolean
	local data = DataService.Get(player)
	if data == nil or (kind ~= "Aura" and kind ~= "Trail") then
		return false
	end
	if savedEquippedId(data, kind) ~= nil then
		setEquippedId(data, kind, nil)
		onChanged(player, data, kind)
	end
	return true
end

-- Vague 51 (a164, RebirthService) : remet attributs, effets, dégâts et vitesse d'accord avec le profil après
-- un changement fait ailleurs (renaissance : auras et trails vidés). Sans yield.
function CosmeticService.Refresh(player: Player)
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	writeAttributes(player, data)
	applyEffects(player, "Aura")
	applyEffects(player, "Trail")
	ToolService.RefreshDamage(player)
	StatsService.Refresh(player)
end

function CosmeticService.GetEquippedId(player: Player, kind: Kind): string?
	local data = DataService.Get(player)
	local def = if data then activeDef(data, kind) else nil
	return if def then def.Id else nil
end

function CosmeticService.GetAuraMultiplier(player: Player): number
	local data = DataService.Get(player)
	local def = if data then activeDef(data, "Aura") else nil
	return if def then def.Multiplier else Cosmetics.NoneMultiplier
end

function CosmeticService.GetTrailMultiplier(player: Player): number
	local data = DataService.Get(player)
	local def = if data then activeDef(data, "Trail") else nil
	return if def then def.Multiplier else Cosmetics.NoneMultiplier
end

-- Remote EquipCosmetic(cosmeticId) : forme déjà contrôlée par Net (chaîne de 1 à 64 caractères,
-- 4 appels par seconde au plus).
local function onEquipCosmetic(player: Player, cosmeticId: string)
	local def: Cosmetic? = Cosmetics.ById[Cosmetics.Current(cosmeticId)]
	if def == nil then
		if IS_STUDIO then
			warn(`[CosmeticService] {player.Name} : EquipCosmetic « {cosmeticId} » inconnu de Config/Cosmetics, ignoré`)
		end
		return
	end
	if def.Kind == "Aura" and aurasRemoved() then
		notify(player, MESSAGES.AurasRemoved) -- L-645 : ni équipée ni retirée, la sauvegarde ne change pas
		return
	end
	local data = DataService.Get(player)
	if data == nil then
		notify(player, MESSAGES.NotLoaded)
		return
	end
	if not ownsDef(data, def) then
		notify(player, notOwnedMessage(def))
		return
	end
	local auto = if def.Kind == "Trail" then autoEquipped[player] else nil
	if def.Kind == "Trail" then
		autoEquipped[player] = nil -- une seule demande couverte
	end
	if equippedDef(data, def.Kind) == def then
		if auto ~= nil and auto.id == def.Id and os.clock() - auto.at <= AUTO_EQUIP_GRACE then
			return -- L-935 point 27 : le bandeau (L-941) redemande le trail qui vient de s'équiper tout seul : il reste
		end
		CosmeticService.Unequip(player, def.Kind)
	else
		CosmeticService.Equip(player, def.Id)
	end
end

function CosmeticService.Init()
	-- Points d'accroche de ToolService et StatsService (voir leurs en-têtes).
	ToolService.GetAuraMultiplier = CosmeticService.GetAuraMultiplier
	StatsService.GetTrailMultiplier = CosmeticService.GetTrailMultiplier
	-- 06/12 (audit L-566) : effets construits chez chaque client (CosmeticFxController) ; lu une fois, avant tout perso.
	clientFx = CosmeticFx.Enabled()
	if IS_STUDIO and clientFx then
		print("[CosmeticService] Features.ClientCosmetics : effets d'aura et de trail construits chez chaque client")
	end

	-- L-645 : interrupteur AurasRemoved changé sur ce serveur (Config/LiveFeatures.Hot) : attributs, effets, dégâts et
	-- vitesse de chaque joueur remis d'accord (l'aura équipée réapparaît ou disparaît, le HUD suit).
	if AuraMerge ~= nil then
		AuraMerge.OnChanged(function()
			for _, player in Players:GetPlayers() do
				CosmeticService.Refresh(player)
			end
			if IS_STUDIO then
				print(`[CosmeticService] Features.AurasRemoved : auras {if aurasRemoved() then "retirées" else "rendues"} (joueurs remis d'accord)`)
			end
		end)
	end

	Net.Server.EquipCosmetic:Connect(onEquipCosmetic)
	Players.PlayerAdded:Connect(watchPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		watched[player] = nil
		autoEquipped[player] = nil
	end)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end

	DataService.OnProfileLoaded(function(player: Player)
		local data = DataService.Get(player)
		if data == nil then
			return
		end
		local migrated = migrateLegacyAuras(data)
		if IS_STUDIO and migrated > 0 then
			print(`[CosmeticService] {player.Name} : {migrated} ancienne(s) aura(s) remplacée(s) (Cosmetics.Migration)`)
		end
		if autoTrailOn() then
			-- L-935 point 27 : le trail possédé le plus rapide équipé à chaque connexion (s'il va plus vite que celui porté).
			local ok, fastest: any = pcall(equipFastestTrail, data)
			if not ok then
				warn(`[CosmeticService] {player.Name} : trail le plus rapide pas équipé au chargement : {fastest}`)
			elseif IS_STUDIO and fastest ~= nil then
				print(`[CosmeticService] {player.Name} : trail le plus rapide équipé au chargement ({fastest.Id})`)
			end
		end
		writeAttributes(player, data)
		applyEffects(player)
		ToolService.RefreshDamage(player)
		StatsService.Refresh(player)
		local aura, trail = activeDef(data, "Aura"), activeDef(data, "Trail")
		if IS_STUDIO and (aura or trail) then
			print(`[CosmeticService] {player.Name} : aura {if aura then aura.Id else "aucune"}, trail {if trail then trail.Id else "aucun"}`)
		end
	end)
end

return CosmeticService

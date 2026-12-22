--!strict
-- RefusedHit (Cantin, 11/12, jeu public) : un coup que le serveur va refuser avec un message ne fait pas semblant de
-- toucher. Le geste (l'animation de l'arme) reste ; l'impact ne se joue pas : ni le son du marqueur Impact
-- (MarkerSounds), ni l'arrêt sur image (StrikeFeel), ni le retour local de verre (ShatterController.LocalHit : creux,
-- mini-éclats, son de verre, secousse), ni le son du coup sur le camion. Le coup part quand même au serveur, qui le
-- refuse et envoie son message, comme avant. Les chiffres de dégâts attendent déjà la réponse du serveur (WindowHit).
-- Allumé par Features.RefusedHitNoFx partout, ou Features.RefusedHitNoFxDev dans le jeu DEV (Config/ProductIds.IsDev),
-- lu à chaque appel (Config/LiveFeatures : se rallume sans republier). Coupé : rien ne change, et le serveur ne publie
-- pas les attributs de ce module.
--
-- Le client sait d'avance que le coup sera refusé : mêmes règles que le serveur, lues sur des attributs qu'il publie.
-- Pas d'attente de la réponse du serveur : un coup valide garde son impact au marqueur, sans le retard d'un aller-retour.
-- Refus prévus (coups de l'outil de casse, HitController) :
--   - « un seul braquage à la fois » (StoreHeistService.hitGate, Balance.Heist.OneAtATimeMessage, « greedy ») : vitrine
--     d'un magasin PNJ dont le StoreId n'est pas dans l'attribut HeistStoresAttribute du joueur alors que celui-ci n'est
--     pas vide (magasins de son braquage en cours, publiés par Heist/HeistStores à chaque pas de StoreHeistService) ;
--   - « une vitrine à la fois » (WindowService.startedElsewhere, Balance.Window.OneAtATimeMessage) : vitrine d'un magasin
--     PNJ autre que StartedWindowAttribute, tant que l'heure serveur est avant StartedUntilAttribute (WindowService) ;
--   - zone safe (WindowService, a157 ; refus sans message) : vitrine d'un magasin PNJ frappée depuis la zone safe
--     (Shared/SafeZone, même règle que le serveur) ;
--   - interdiction de voler une boutique (PvPService.canBeHit, « You can rob this shop again in %ds. », après un coup du
--     propriétaire ou une mort dedans) : porte d'une boutique dont l'attribut RobCooldown_<PlotIndex> du joueur est encore
--     dans le futur ;
--   - débutant protégé (PvPService.canBeHit, Cantin 21/12) : porte dont la parcelle a l'attribut NewPlayerShield ;
--   - bouclier de base (BaseShieldService, L-981) : porte dont la parcelle a l'attribut Config/BaseShield.UntilAttribute dans
--     le futur ;
--   - premier coup retenu (BaseShieldService, L-981) : porte d'un autre joueur, quand le frappeur a lui-même un bouclier et
--     n'est pas encore averti pour cette porte (attributs du Player, Config/BaseShield) ;
--   - boutique verrouillée (SkillTreeService.lockGate, « This shop is locked! Opens in %ds. ») : porte d'une boutique dont
--     l'attribut SkillTree.Lock.UntilAttribute est dans le futur, verrou allumé (SkillTree.LockOn).
-- Une prévision fausse dans un sens ou dans l'autre ne change que l'effet local : le serveur décide toujours.
--
-- API :
--   RefusedHit.on() -> boolean
--   RefusedHit.windowRefused(target) -> string?   raison du refus prévu, ou nil (le coup peut compter)
--       target = { Player, Model (magasin ou parcelle taggé), Kind ("NPC" | "Plot" | "Event"), WindowId, Position (son
--       HumanoidRootPart), Now (heure serveur) }
--   RefusedHit.setMuted(track, muted)   la lecture en cours de `track` (coup refusé) : pas d'impact à son marqueur
--   RefusedHit.isMuted(track) -> boolean
--   RefusedHit.encodeStores(ids) -> string?   liste triée, sans doublon, séparée par Separator (nil si vide)

local Shared = script.Parent
local ConfigFolder = Shared:WaitForChild("Config")

local function optional(parent: Instance, name: string): any
	local module = parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local Features: any = optional(ConfigFolder, "Features")
local ProductIds: any = optional(ConfigFolder, "ProductIds")
local SkillTree: any = optional(ConfigFolder, "SkillTree")
local SafeZone: any = optional(Shared, "SafeZone")
local BaseShield: any = optional(ConfigFolder, "BaseShield")

local RefusedHit = {}

-- Posés par le serveur sur le Player.
RefusedHit.HeistStoresAttribute = "HeistStores" -- StoreHeistService (Heist/HeistStores)
RefusedHit.StartedWindowAttribute = "StartedWindow" -- WindowService
RefusedHit.StartedUntilAttribute = "StartedWindowUntil" -- WindowService, heure serveur
RefusedHit.Separator = ","
-- V0 proposé, absent du doc : une lecture muette ne le reste pas plus longtemps (le marqueur Impact arrive à 0,233 s au
-- plus, ou le coup part à Shatter.Hit.ImpactMaxWait = 0,3 s) ; une piste rejouée plus tard par un autre code n'en hérite pas.
RefusedHit.MuteMax = 0.5

local ROB_COOLDOWN_FORMAT = "RobCooldown_%d" -- sur le Player, posé par PvPService
local NEW_PLAYER_ATTRIBUTE = "NewPlayerShield" -- sur la parcelle, posé par PvPService
local PLOT_INDEX_ATTRIBUTE = "PlotIndex" -- sur la parcelle, posé par PlotService
local OWNER_ATTRIBUTE = "OwnerUserId" -- sur la parcelle, posé par PlotService ; 0 : libre ou bot
local STORE_ID_ATTRIBUTE = "StoreId" -- sur le magasin PNJ, posé par StoreHeistService

function RefusedHit.on(): boolean
	local features = Features
	if features == nil then
		return false
	end
	return features.RefusedHitNoFx == true
		or (features.RefusedHitNoFxDev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end

local function attribute(instance: any, name: string): any
	local ok, value = pcall(function(): any
		return instance:GetAttribute(name)
	end)
	return if ok then value else nil
end

function RefusedHit.encodeStores(ids: { string }): string?
	local seen: { [string]: boolean } = {}
	local list: { string } = {}
	for _, id in ids do
		if not seen[id] then
			seen[id] = true
			table.insert(list, id)
		end
	end
	if #list == 0 then
		return nil
	end
	table.sort(list)
	return table.concat(list, RefusedHit.Separator)
end

export type Target = {
	Player: any,
	Model: any,
	Kind: string,
	WindowId: string,
	Position: Vector3,
	Now: number,
}

-- Un seul braquage à la fois : un magasin de son braquage en cours qui n'est pas celui-ci (même test qu'otherHeist).
local function greedy(target: Target): boolean
	local value = attribute(target.Player, RefusedHit.HeistStoresAttribute)
	if type(value) ~= "string" or value == "" then
		return false
	end
	local storeId = attribute(target.Model, STORE_ID_ATTRIBUTE)
	local id = if type(storeId) == "string" then storeId else target.WindowId
	for _, busy in string.split(value, RefusedHit.Separator) do
		if busy ~= "" and busy ~= id then
			return true
		end
	end
	return false
end

-- Une vitrine à la fois : une autre vitrine commencée, encore dans son délai.
local function startedElsewhere(target: Target): boolean
	local started = attribute(target.Player, RefusedHit.StartedWindowAttribute)
	local untilAt = attribute(target.Player, RefusedHit.StartedUntilAttribute)
	return type(started) == "string" and started ~= target.WindowId and type(untilAt) == "number" and untilAt > target.Now
end

local function inSafeZone(position: Vector3): boolean
	local zone = SafeZone
	if zone == nil then
		return false
	end
	local ok, inside = pcall(zone.Contains, position)
	return ok and inside == true
end

local function robBanned(target: Target): boolean
	local index = attribute(target.Model, PLOT_INDEX_ATTRIBUTE)
	if type(index) ~= "number" then
		return false
	end
	local endsAt = attribute(target.Player, string.format(ROB_COOLDOWN_FORMAT, index))
	return type(endsAt) == "number" and endsAt > target.Now
end

local function locked(target: Target): boolean
	local tree = SkillTree
	local lock = if tree then tree.Lock else nil
	if lock == nil or type(lock.UntilAttribute) ~= "string" then
		return false
	end
	local lockOn = tree.LockOn
	if type(lockOn) == "function" then
		local ok, on = pcall(lockOn)
		if not ok or on ~= true then
			return false
		end
	end
	local untilAt = attribute(target.Model, lock.UntilAttribute)
	return type(untilAt) == "number" and untilAt > target.Now
end

-- L-981 : le frappeur perdrait son propre bouclier en cassant cette porte ; son premier coup est retenu pour l'avertir.
local function shieldWarning(target: Target): boolean
	local config = BaseShield
	if config == nil or config.Left(target.Player, target.Now) <= 0 then
		return false
	end
	local owner = attribute(target.Model, OWNER_ATTRIBUTE)
	if type(owner) ~= "number" or owner == 0 or owner == target.Player.UserId then
		return false
	end
	local untilAt = attribute(target.Player, config.WarnedUntilAttribute)
	local known = attribute(target.Player, config.WarnedAttribute) == target.WindowId and type(untilAt) == "number" and untilAt > target.Now
	return not known
end

function RefusedHit.windowRefused(target: Target): string?
	if target.Kind == "NPC" then
		if inSafeZone(target.Position) then
			return "SafeZone"
		elseif greedy(target) then
			return "OneHeist"
		elseif startedElsewhere(target) then
			return "OneWindow"
		end
	elseif target.Kind == "Plot" then
		if robBanned(target) then
			return "RobCooldown"
		elseif attribute(target.Model, NEW_PLAYER_ATTRIBUTE) == true then
			return "NewPlayer"
		elseif BaseShield ~= nil and BaseShield.Left(target.Model, target.Now) > 0 then
			return "Shielded"
		elseif locked(target) then
			return "Locked"
		elseif shieldWarning(target) then
			return "ShieldWarning"
		end
	end
	return nil
end

-- Lectures muettes : la piste et l'heure (os.clock) où elle cesse de l'être.
local muted: { [AnimationTrack]: number } = setmetatable({}, { __mode = "k" }) :: any

function RefusedHit.setMuted(track: AnimationTrack, on: boolean)
	if on then
		muted[track] = os.clock() + RefusedHit.MuteMax
	else
		muted[track] = nil
	end
end

function RefusedHit.isMuted(track: AnimationTrack?): boolean
	if track == nil then
		return false
	end
	local untilAt = muted[track]
	if untilAt == nil then
		return false
	end
	if os.clock() > untilAt then
		muted[track] = nil
		return false
	end
	return true
end

return RefusedHit

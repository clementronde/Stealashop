--!strict
-- CosmeticFxController (06/12, Cantin, audit L-566 ; Features.ClientCosmetics / ClientCosmeticsDev) : chaque client
-- construit lui-même les effets d'aura et de trail des personnages, au lieu de recevoir les copies du serveur par le
-- réseau. Coupé : ne fait rien (CosmeticService les construit, comme avant).
--
-- Allumé :
--   - décision : celle du serveur seulement, lue dans les attributs EquippedAura et EquippedTrail du Player (posés
--     par CosmeticService : objet connu, du bon type et possédé). Rien de gameplay ici : ni achat, ni multiplicateur,
--     ni vitesse, ni dégâts, ni remote ;
--   - rendu : exactement celui du serveur, par le même code (Shared/CosmeticFx.ApplyKind : Attachments copiés des
--     modèles FX_ de Clément, pièces WeldTo soudées, attributs CosmeticFx, CosmeticId, FullRate, tags CosmeticAura et
--     CosmeticPiece, aura et trail V0). CosmeticController (débit à distance, VISUAL EFFECTS OFF, aura pendant le
--     port, mouvement des pièces) les lit comme avant : ses tags et attributs sont posés en local ;
--   - qui : le perso du joueur local, toujours et tout de suite ; celui d'un autre joueur à Cosmetics.ClientFx.Distance
--     studs ou moins (de la caméra à son HumanoidRootPart), retiré au-delà de Distance + Hysteresis, mesuré toutes les
--     ClientFx.CheckInterval s ;
--   - quand : équipement ou retrait (attribut changé), apparition, pièce du corps R15 arrivée après la pose (streaming),
--     effet disparu (pièce sortie du streaming) : reconstruit ; mort : retiré (comme le serveur), reposé à la
--     réapparition ; départ du joueur : retiré, connexions coupées, rien de gardé.
--
-- API (client) : CosmeticFxController.Live() -> boolean (allumé) ; CosmeticFxController.Shown() -> { [Player]: boolean }
--   (persos qui portent leurs effets en ce moment, pour un banc).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cosmetics = require(Shared:WaitForChild("Config"):WaitForChild("Cosmetics"))
local CosmeticFx = require(Shared:WaitForChild("CosmeticFx"))

type Cosmetic = Cosmetics.Cosmetic
type Kind = Cosmetics.CosmeticKind

-- Attributs du Player posés par CosmeticService (mêmes noms là-bas).
local AURA_ATTRIBUTE = "EquippedAura"
local TRAIL_ATTRIBUTE = "EquippedTrail"
local ROOT_PART = "HumanoidRootPart"
local FX_ATTRIBUTE = "CosmeticFx" -- Shared/CosmeticFx : sur ses pièces soudées (jamais une pièce du corps)
local ROOT_WAIT = 10 -- comme CosmeticService : attente max (s) du HumanoidRootPart d'un perso qui apparaît

-- Pièces du corps R15 : une qui arrive après la pose (streaming) fait reposer les effets (ses Attachments manquaient).
local BODY_PARTS: { [string]: boolean } = {
	Head = true,
	UpperTorso = true,
	LowerTorso = true,
	LeftUpperArm = true,
	LeftLowerArm = true,
	LeftHand = true,
	RightUpperArm = true,
	RightLowerArm = true,
	RightHand = true,
	LeftUpperLeg = true,
	LeftLowerLeg = true,
	LeftFoot = true,
	RightUpperLeg = true,
	RightLowerLeg = true,
	RightFoot = true,
	HumanoidRootPart = true,
}

local CosmeticFxController = {}

local localPlayer = Players.LocalPlayer
local live = false

type Watch = {
	player: Player,
	connections: { RBXScriptConnection }, -- du Player (attributs, CharacterAdded)
	character: Model?,
	characterConnections: { RBXScriptConnection }, -- du perso (Died, ChildAdded)
	dirty: boolean, -- à reposer à la prochaine mesure
	shown: boolean, -- effets voulus sur ce perso (proche ou joueur local)
	built: { [string]: string }, -- [Kind] = Id posé
	made: { [string]: { Instance } }, -- [Kind] = objets posés (contrôle : pièce sortie du streaming)
}

local watches: { [Player]: Watch } = {}

local function disconnectAll(list: { RBXScriptConnection })
	for _, connection in list do
		connection:Disconnect()
	end
	table.clear(list)
end

-- D'où l'on regarde : la caméra, sinon le perso du joueur local (comme CosmeticController).
local function viewPoint(): Vector3?
	local camera = Workspace.CurrentCamera
	if camera then
		return camera.CFrame.Position
	end
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild(ROOT_PART) else nil
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return nil
end

local function wantedDef(player: Player, kind: Kind): Cosmetic?
	local id = player:GetAttribute(if kind == "Aura" then AURA_ATTRIBUTE else TRAIL_ATTRIBUTE)
	local def: Cosmetic? = if type(id) == "string" then Cosmetics.ById[id] else nil
	return if def ~= nil and def.Kind == kind then def else nil
end

-- Retire tout ce qui a été posé sur le perso suivi.
local function clearAll(watch: Watch)
	local character = watch.character
	if character ~= nil and (next(watch.built) ~= nil or next(watch.made) ~= nil) then
		CosmeticFx.Clear(character)
	end
	table.clear(watch.built)
	table.clear(watch.made)
end

-- Ce qui a été posé pour `kind` est-il toujours là, dans ce perso ?
local function intact(watch: Watch, character: Model, kind: Kind): boolean
	local made = watch.made[kind]
	if made == nil then
		return watch.built[kind] == nil
	end
	for _, inst in made do
		if inst.Parent == nil or not inst:IsDescendantOf(character) then
			return false
		end
	end
	return true
end

local function refreshKind(watch: Watch, character: Model, root: BasePart, kind: Kind, rebuild: boolean)
	local def = wantedDef(watch.player, kind)
	local wanted = if def then def.Id else nil
	if rebuild or watch.built[kind] ~= wanted or not intact(watch, character, kind) then
		CosmeticFx.ApplyKind(character, root, kind, def)
		if def then
			watch.built[kind] = def.Id
			watch.made[kind] = CosmeticFx.Collect(character, kind)
		else
			watch.built[kind] = nil
			watch.made[kind] = nil
		end
	end
end

-- Met les effets du perso d'accord avec ce que le serveur a décidé et la distance.
local function refresh(watch: Watch)
	local character = watch.character
	if character == nil or watch.player.Character ~= character or character.Parent == nil then
		return
	end
	local root = CosmeticFx.RootOf(character)
	if not watch.shown or root == nil or not CosmeticFx.IsAlive(character) then
		clearAll(watch)
		return
	end
	local rebuild = watch.dirty
	watch.dirty = false
	-- Même ordre que le serveur (applyEffects) : l'aura, puis le trail.
	refreshKind(watch, character, root, "Aura", rebuild)
	refreshKind(watch, character, root, "Trail", rebuild)
end

-- Distance : le joueur local toujours ; un autre joueur montré à Distance ou moins, caché au-delà de Distance + Hysteresis.
local function measure(watch: Watch, from: Vector3?)
	if watch.player == localPlayer then
		watch.shown = true
		return
	end
	local character = watch.character
	local root = if character then CosmeticFx.RootOf(character) else nil
	if root == nil or from == nil then
		watch.shown = false
		return
	end
	local distance = (root.Position - from).Magnitude
	local config = Cosmetics.ClientFx
	if watch.shown then
		watch.shown = distance <= config.Distance + config.Hysteresis
	else
		watch.shown = distance <= config.Distance
	end
end

local function setCharacter(watch: Watch, character: Model?)
	if watch.character == character then
		return
	end
	disconnectAll(watch.characterConnections)
	clearAll(watch)
	watch.character = character
	watch.dirty = false
	if character == nil then
		return
	end
	local function hookHumanoid(humanoid: Humanoid)
		-- Comme le serveur : à la mort, tout est retiré (sinon l'aura tomberait dans le vide en brillant).
		table.insert(
			watch.characterConnections,
			humanoid.Died:Connect(function()
				if watch.character == character then
					clearAll(watch)
				end
			end)
		)
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		hookHumanoid(humanoid)
	end
	table.insert(
		watch.characterConnections,
		character.ChildAdded:Connect(function(child: Instance)
			if child:IsA("Humanoid") and humanoid == nil then
				humanoid = child :: Humanoid
				hookHumanoid(child :: Humanoid)
			elseif child:IsA("BasePart") and BODY_PARTS[child.Name] and child:GetAttribute(FX_ATTRIBUTE) == nil then
				watch.dirty = true -- pièce du corps arrivée après la pose : ses effets manquaient
				refresh(watch)
			end
		end)
	)
	measure(watch, viewPoint())
	refresh(watch)
	if CosmeticFx.RootOf(character) == nil then
		-- Perso pas encore complet : on repose dès que le HumanoidRootPart est là (joueur local : tout de suite).
		task.spawn(function()
			character:WaitForChild(ROOT_PART, ROOT_WAIT)
			if watch.character == character and watches[watch.player] == watch then
				measure(watch, viewPoint())
				refresh(watch)
			end
		end)
	end
end

local function unwatch(player: Player)
	local watch = watches[player]
	if watch == nil then
		return
	end
	watches[player] = nil
	disconnectAll(watch.connections)
	disconnectAll(watch.characterConnections)
	clearAll(watch)
	watch.character = nil
end

local function watchPlayer(player: Player)
	if watches[player] ~= nil then
		return
	end
	local watch: Watch = {
		player = player,
		connections = {},
		character = nil,
		characterConnections = {},
		dirty = false,
		shown = false,
		built = {},
		made = {},
	}
	watches[player] = watch
	local function onEquipped()
		refresh(watch)
	end
	table.insert(watch.connections, player:GetAttributeChangedSignal(AURA_ATTRIBUTE):Connect(onEquipped))
	table.insert(watch.connections, player:GetAttributeChangedSignal(TRAIL_ATTRIBUTE):Connect(onEquipped))
	table.insert(
		watch.connections,
		player.CharacterAdded:Connect(function(character: Model)
			setCharacter(watch, character)
		end)
	)
	setCharacter(watch, player.Character)
end

-- Une mesure : distance de chaque perso, effets posés ou retirés, perso changé sans CharacterAdded rattrapé.
local function step()
	local from = viewPoint()
	for player, watch in watches do
		if player.Parent ~= Players then
			unwatch(player)
			continue
		end
		if player.Character ~= watch.character then
			setCharacter(watch, player.Character)
		end
		measure(watch, from)
		refresh(watch)
	end
end

function CosmeticFxController.Live(): boolean
	return live
end

function CosmeticFxController.Shown(): { [Player]: boolean }
	local out: { [Player]: boolean } = {}
	for player, watch in watches do
		if next(watch.built) ~= nil then
			out[player] = true
		end
	end
	return out
end

function CosmeticFxController.Start()
	if not CosmeticFx.Enabled() then
		return -- coupé : CosmeticService construit les effets, comme avant
	end
	live = true
	CosmeticFx.SetLabel("CosmeticFxController")
	Players.PlayerAdded:Connect(watchPlayer)
	Players.PlayerRemoving:Connect(unwatch)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	local interval: number = Cosmetics.ClientFx.CheckInterval
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed >= interval then
			elapsed = 0
			step()
		end
	end)
end

return CosmeticFxController

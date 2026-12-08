--!strict
-- HideOthersController (client ; Cantin 08/12 : « lors de l'animation d'ouverture du colis, on voit encore ce qu'il y a
-- autour : le vigile, par exemple. Quand il passe, sa lumière tombe en plein sur l'animation et on ne voit plus rien. Il
-- faudrait cacher le vigile, et éventuellement les autres joueurs, en local pour la personne qui a l'animation »).
-- Interrupteur Features.UnboxHideOthers (PROD) / UnboxHideOthersDev (DEV et TEST), lu au début de chaque ouverture
-- (Config/LiveFeatures.Hot) ; valeurs : Config/Reveal.HideOthers. Coupé : rien n'est touché.
--
-- Quand : tant que le HUD de ce joueur est masqué par sa cinématique d'ouverture (Controllers/UI/HudMask, clé
-- Config/Reveal.MaskKey, posée par RevealController à l'ouvreur seulement : de l'ouverture, crochetage compris, jusqu'à
-- Land, la fin de la révélation de l'objet ; mort ou départ : aussi la fin). Aucun branchement dans RevealController.
-- Quoi, chez ce joueur seulement (rien n'est envoyé au serveur ; détection, poursuite et capture ne changent pas) :
--   - les vigiles (Workspace/<GuardFolder>, GuardService : vigiles de jour, de nuit, policiers) : corps, lampe et sa
--     lumière, faisceau du cône (Beams rangés dans le vigile), tache au sol du cône (Workspace/<ConeFolder>, un modèle
--     par vigile, à son nom), billboards (dans le vigile, ou dans PlayerGui avec le vigile pour Adornee) ;
--   - les autres joueurs : personnage, ce qu'il porte (objet sur la tête, outil), auras, trails, nom au-dessus ;
--   - les témoins (tag WitnessTag) et la foule (Workspace/<CrowdFolder>) à NpcRadius studs au plus de l'ouvreur.
-- Comment : chaque propriété touchée est notée avec sa valeur d'avant, puis remise à la fin : BasePart
-- LocalTransparencyModifier = 1 ; Decal, Texture : Transparency = 1 ; lumières : Brightness = 0 ; émetteurs, Beam,
-- Trail : Transparency = 1 (leur Enabled, que les auras et le cône allument et éteignent, n'est pas touché) ; Fire,
-- Smoke, Sparkles, Highlight, BillboardGui, SurfaceGui : Enabled = false ; Humanoid : DisplayDistanceType = None. Si un
-- autre code change une de ces propriétés pendant l'ouverture, la nouvelle valeur devient celle à remettre (limite :
-- une écriture de la valeur cachée elle-même, Enabled = false par exemple, ne se voit pas). Ce qui apparaît pendant
-- l'ouverture (streaming, nouveau vigile, personnage qui réapparaît) est caché aussi, puis rendu.
-- Sécurité : un vigile qui repère ce joueur (TargetUserId = lui : poursuite ; ou son GuardSign_<UserId> dans
-- ShowOnSigns) réapparaît aussitôt avec son cône, et reste visible jusqu'à la fin ; un témoin qui appelle (« ! »,
-- WitnessState = "Call") aussi.
-- API (banc, barre de commande) : HideOthersController.Step(), HideOthersController.GetState().

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Reveal = require(Config:WaitForChild("Reveal")) :: any
local H = Reveal.HideOthers

local HideOthersController = {}

local player = Players.LocalPlayer

-- Controllers/UI/HudMask (facultatif : absent, rien ne se cache).
local HudMask: any = (function(): any
	local found, module = pcall(function(): any
		local ui = script.Parent:FindFirstChild("UI")
		return if ui then ui:FindFirstChild("HudMask") else nil
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local function featureOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features[name] == true then
			return true
		end
		if Features[name .. "Dev"] ~= true then
			return false
		end
		local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
		return ProductIds.IsDev == true
	end)
	return ok and on == true
end

type Saved = { inst: Instance, prop: string, original: any, hidden: any, conn: RBXScriptConnection? }
type Kind = "Guard" | "Cone" | "Player" | "Npc"
type Root = { root: Instance, kind: Kind, saved: { Saved }, conns: { RBXScriptConnection }, shown: boolean }

local active = false
local roots: { [Instance]: Root } = {}
local order: { Root } = {}
local savedByInst: { [Instance]: Saved } = {}
local links: { RBXScriptConnection } = {}
local hiddenCount, shownCount = 0, 0

-- Propriétés que les autres codes allument et éteignent (Enabled des lampes, des émetteurs d'aura, du faisceau du cône)
-- ne sont pas touchées quand une autre suffit : leurs changements pendant l'ouverture restent les leurs.
local ENABLED_CLASSES = { "Fire", "Smoke", "Sparkles", "Highlight", "BillboardGui", "SurfaceGui" }
local SEQUENCE_CLASSES = { "ParticleEmitter", "Beam", "Trail" }
local HIDDEN_SEQUENCE = NumberSequence.new(1)

-- Propriété à cacher de `inst`, et sa valeur cachée ; nil : rien à cacher.
local function ruleOf(inst: Instance): (string?, any)
	if inst:IsA("BasePart") then
		return "LocalTransparencyModifier", 1
	elseif inst:IsA("Decal") then -- Texture compris
		return "Transparency", 1
	elseif inst:IsA("Humanoid") then
		return "DisplayDistanceType", Enum.HumanoidDisplayDistanceType.None
	elseif inst:IsA("Light") then
		return "Brightness", 0
	end
	for _, class in SEQUENCE_CLASSES do
		if inst:IsA(class) then
			return "Transparency", HIDDEN_SEQUENCE
		end
	end
	for _, class in ENABLED_CLASSES do
		if inst:IsA(class) then
			return "Enabled", false
		end
	end
	return nil, nil
end

local writing = false -- vrai pendant une écriture de ce contrôleur (son propre signal de changement est ignoré)

local function setProp(inst: Instance, prop: string, value: any)
	writing = true
	pcall(function()
		(inst :: any)[prop] = value
	end)
	writing = false
end

local function apply(rec: Root, inst: Instance)
	if rec.shown or savedByInst[inst] then
		return
	end
	local prop, hidden = ruleOf(inst)
	if prop == nil then
		return
	end
	local ok, original = pcall(function(): any
		return (inst :: any)[prop]
	end)
	if not ok then
		return
	end
	local entry: Saved = { inst = inst, prop = prop, original = original, hidden = hidden, conn = nil }
	savedByInst[inst] = entry
	table.insert(rec.saved, entry)
	setProp(inst, prop, hidden)
	entry.conn = inst:GetPropertyChangedSignal(prop):Connect(function()
		if writing then
			return
		end
		local ok2, now = pcall(function(): any
			return (inst :: any)[prop]
		end)
		if ok2 and savedByInst[inst] == entry then
			entry.original = now -- un autre code l'a changée : c'est cette valeur qu'il faudra remettre
			setProp(inst, prop, hidden)
		end
	end)
end

local function restoreRoot(rec: Root)
	for _, entry in rec.saved do
		if entry.conn then
			entry.conn:Disconnect()
		end
		if savedByInst[entry.inst] == entry then
			savedByInst[entry.inst] = nil
		end
		setProp(entry.inst, entry.prop, entry.original)
	end
	table.clear(rec.saved)
	for _, c in rec.conns do
		c:Disconnect()
	end
	table.clear(rec.conns)
end

-- Billboards et Highlight de PlayerGui dont l'Adornee est dans `rec.root`.
local function adorned(rec: Root, gui: Instance)
	if not (gui:IsA("BillboardGui") or gui:IsA("Highlight")) then
		return
	end
	local adornee: Instance? = (gui :: any).Adornee
	if adornee and (adornee == rec.root or adornee:IsDescendantOf(rec.root)) then
		apply(rec, gui)
	end
end

local function playerGui(): Instance?
	return player:FindFirstChildOfClass("PlayerGui")
end

local function hideRoot(root: Instance, kind: Kind)
	if not active or roots[root] then
		return
	end
	local rec: Root = { root = root, kind = kind, saved = {}, conns = {}, shown = false }
	roots[root] = rec
	table.insert(order, rec)
	hiddenCount += 1
	apply(rec, root)
	for _, d in root:GetDescendants() do
		apply(rec, d)
	end
	table.insert(rec.conns, root.DescendantAdded:Connect(function(d: Instance)
		apply(rec, d)
	end))
	local gui = playerGui()
	if gui then
		for _, d in gui:GetDescendants() do
			adorned(rec, d)
		end
	end
end

local function showRoot(rec: Root)
	if rec.shown then
		return
	end
	rec.shown = true
	shownCount += 1
	restoreRoot(rec)
end

local function rootPosition(): Vector3?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position else nil
end

local function near(model: Instance): boolean
	local at = rootPosition()
	if at == nil or not model:IsA("PVInstance") then
		return false
	end
	local ok, pivot = pcall(function(): CFrame
		return (model :: PVInstance):GetPivot()
	end)
	return ok and (pivot.Position - at).Magnitude <= H.NpcRadius
end

local function hideNpc(model: Instance)
	if near(model) then
		hideRoot(model, "Npc")
	end
end

local function hideCharacter(other: Player)
	local character = other.Character
	if character then
		hideRoot(character, "Player")
	end
end

-- Ce vigile repère-t-il ce joueur ? Poursuite (TargetUserId) ou GuardSign_<UserId> dans ShowOnSigns.
function HideOthersController.Spots(model: Instance, userId: number): boolean
	if model:GetAttribute("TargetUserId") == userId then
		return true
	end
	local sign = model:GetAttribute("GuardSign_" .. tostring(userId))
	return type(sign) == "string" and table.find(H.ShowOnSigns, sign) ~= nil
end

local function watchFolder(name: string, onChild: (Instance) -> ())
	local function follow(folder: Instance)
		for _, child in folder:GetChildren() do
			onChild(child)
		end
		table.insert(links, folder.ChildAdded:Connect(onChild))
	end
	local folder = Workspace:FindFirstChild(name)
	if folder then
		follow(folder)
	end
	table.insert(links, Workspace.ChildAdded:Connect(function(child: Instance)
		if child.Name == name then
			follow(child)
		end
	end))
end

local function guardShown(name: string): boolean
	for _, rec in order do
		if rec.kind == "Guard" and rec.shown and rec.root.Name == name then
			return true
		end
	end
	return false
end

local function begin()
	active = true
	watchFolder(H.GuardFolder, function(child: Instance)
		hideRoot(child, "Guard")
	end)
	watchFolder(H.ConeFolder, function(child: Instance)
		if not guardShown(child.Name) then
			hideRoot(child, "Cone")
		end
	end)
	watchFolder(H.CrowdFolder, hideNpc)
	for _, model in CollectionService:GetTagged(H.WitnessTag) do
		hideNpc(model)
	end
	table.insert(links, CollectionService:GetInstanceAddedSignal(H.WitnessTag):Connect(hideNpc))
	for _, other in Players:GetPlayers() do
		if other ~= player then
			hideCharacter(other)
			table.insert(links, other.CharacterAdded:Connect(function()
				hideCharacter(other)
			end))
		end
	end
	table.insert(links, Players.PlayerAdded:Connect(function(other: Player)
		table.insert(links, other.CharacterAdded:Connect(function()
			hideCharacter(other)
		end))
	end))
	local gui = playerGui()
	if gui then
		table.insert(links, gui.DescendantAdded:Connect(function(d: Instance)
			for _, rec in order do
				if not rec.shown then
					adorned(rec, d)
				end
			end
		end))
	end
end

local function finish()
	active = false
	for _, c in links do
		c:Disconnect()
	end
	table.clear(links)
	for _, rec in order do
		restoreRoot(rec)
	end
	table.clear(order)
	table.clear(roots)
	table.clear(savedByInst)
end

-- Une image : début et fin d'après le masque du HUD ; vigiles et témoins qui repèrent ce joueur, rendus.
function HideOthersController.Step()
	local masked = HudMask ~= nil and HudMask.IsActive(Reveal.MaskKey) == true
	if masked and not active then
		if not featureOn("UnboxHideOthers") then
			return
		end
		hiddenCount, shownCount = 0, 0
		begin()
	elseif not masked and active then
		finish()
		return
	end
	if not active then
		return
	end
	for _, rec in order do
		if not rec.shown then
			if rec.kind == "Guard" and HideOthersController.Spots(rec.root, player.UserId) then
				showRoot(rec)
				for _, cone in order do
					if cone.kind == "Cone" and cone.root.Name == rec.root.Name then
						showRoot(cone)
					end
				end
			elseif rec.kind == "Npc" and rec.root:GetAttribute("WitnessState") == "Call" then
				showRoot(rec)
			end
		end
	end
end

function HideOthersController.GetState(): { [string]: any }
	local hidden = 0
	for _, rec in order do
		if not rec.shown then
			hidden += 1
		end
	end
	return { Active = active, Hidden = hidden, Roots = hiddenCount, Shown = shownCount }
end

function HideOthersController.Start()
	RunService.Heartbeat:Connect(function()
		HideOthersController.Step()
	end)
end

return HideOthersController

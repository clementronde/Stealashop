--!strict
-- CovetedFxController (client, L-1007 ; Features.CovetedItems) : aura et texte de Clément sur un objet convoité.
-- Suit les modèles exposés (tag DisplayItem), portés ou tenus en main (CarriedItem) ; attributs StolenCount et StolenTier
-- posés par le serveur (Config/Coveted), absents quand l'interrupteur est coupé.
--   Texte : TextLabel StolenLabel dans l'étiquette du modèle (BB_Item, BB_Carry) : « STOLEN x{N} », montré dès le palier 1, caché
--     en dessous.
--   Aura : palier 1 à 3, une copie de ReplicatedStorage/Assets/FX/FX_Coveted_<palier> (Model). Les Attachment enfants de sa pièce
--     Root (particules, lumières, Beam dedans) vont sur l'objet, Root au centre de sa boîte ; rien à suivre par image. Attribut
--     ReferenceSize du modèle (studs), facultatif : l'aura est agrandie du plus grand côté de l'objet / ReferenceSize.
--     Même règle de distance que les halos des objets exposés (Config/DisplayHalo) ; rien avec VISUAL EFFECTS sur OFF.
-- Élément ou modèle pas livré : rien de montré, aucun visuel de remplacement.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Coveted = require(Config:WaitForChild("Coveted"))
local DisplayHalo = require(Config:WaitForChild("DisplayHalo"))
local Settings = require(Config:WaitForChild("Settings"))

local TAGS = { "DisplayItem", "CarriedItem" } -- DisplayService ; CarryService et HeldItemService
local STOLEN_LABEL = "StolenLabel"
local STOLEN_TEXT = "STOLEN x%d" -- Clément 22/12

type Watch = { connections: { RBXScriptConnection }, copies: { Attachment }, tier: number, near: boolean }

local CovetedFxController = {}

local watched: { [Model]: Watch } = {}

local function clear(entry: Watch)
	for _, copy in entry.copies do
		copy:Destroy()
	end
	table.clear(entry.copies)
	entry.near = false
end

local function anchorOf(model: Model): BasePart?
	return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
end

local function addEffect(model: Model, anchor: BasePart, entry: Watch)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("FX") else nil
	local fx = if folder then folder:FindFirstChild(Coveted.FxPrefix .. tostring(entry.tier)) else nil
	if fx == nil or not fx:IsA("Model") then
		return
	end
	local box, size = model:GetBoundingBox()
	local copy = fx:Clone()
	local reference = fx:GetAttribute("ReferenceSize")
	if type(reference) == "number" and reference > 0 then
		copy:ScaleTo(copy:GetScale() * math.max(size.X, size.Y, size.Z) / reference)
	end
	local root = copy:FindFirstChild("Root")
	local center = anchor.CFrame:ToObjectSpace(box)
	if root then
		for _, child in root:GetChildren() do
			if child:IsA("Attachment") then
				child.CFrame = center * child.CFrame
				child.Parent = anchor
				table.insert(entry.copies, child)
			end
		end
	end
	copy:Destroy()
end

-- Aura posée près de la caméra, retirée au loin (l'écart évite un clignotement à la limite).
local function review(model: Model, entry: Watch)
	if entry.tier < 1 then
		return
	end
	local anchor = anchorOf(model)
	local camera = Workspace.CurrentCamera
	if anchor == nil or camera == nil or Settings.VfxReduced(Players.LocalPlayer) then
		clear(entry)
		return
	end
	local limit = DisplayHalo.EffectsDistance
	local reach = if entry.near then limit + DisplayHalo.EffectsMargin else limit
	local near = limit <= 0 or (anchor.Position - camera.CFrame.Position).Magnitude <= reach
	if near and not entry.near then
		entry.near = true
		addEffect(model, anchor, entry)
	elseif not near and entry.near then
		clear(entry)
	end
end

local function refresh(model: Model, entry: Watch)
	clear(entry)
	local tier = model:GetAttribute(Coveted.TierAttribute)
	entry.tier = if type(tier) == "number" then tier else 0
	local label = model:FindFirstChild(STOLEN_LABEL, true)
	if label and label:IsA("TextLabel") then
		if entry.tier >= 1 then
			label.Text = string.format(STOLEN_TEXT, (model:GetAttribute(Coveted.CountAttribute) :: any) or 0)
		end
		label.Visible = entry.tier >= 1
	end
	review(model, entry)
end

local function unwatch(inst: Instance)
	local entry = watched[inst :: Model]
	if entry == nil then
		return
	end
	watched[inst :: Model] = nil
	for _, connection in entry.connections do
		connection:Disconnect()
	end
	clear(entry)
end

local function watch(inst: Instance)
	if not inst:IsA("Model") or watched[inst] ~= nil then
		return
	end
	local entry: Watch = { connections = {}, copies = {}, tier = 0, near = false }
	watched[inst] = entry
	for _, name in { Coveted.CountAttribute, Coveted.TierAttribute } do
		table.insert(
			entry.connections,
			inst:GetAttributeChangedSignal(name):Connect(function()
				refresh(inst, entry)
			end)
		)
	end
	refresh(inst, entry)
end

function CovetedFxController.Start()
	for _, tag in TAGS do
		CollectionService:GetInstanceAddedSignal(tag):Connect(watch)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(unwatch)
		for _, model in CollectionService:GetTagged(tag) do
			watch(model)
		end
	end
	while true do
		task.wait(DisplayHalo.EffectsInterval)
		for model, entry in watched do
			review(model, entry)
		end
	end
end

return CovetedFxController

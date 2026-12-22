--!strict
-- CovetedFxController (client, L-1007 ; Features.CovetedItems) : effet et signe de Clément sur un objet convoité.
-- Un modèle exposé (tag DisplayItem), porté ou tenu en main (CarriedItem) dont l'attribut StolenTier vaut 1 à 3 (serveur,
-- Config/Coveted) reçoit une copie de ReplicatedStorage/Assets/FX/FX_Coveted_<palier> (Model) :
--   Root   BasePart, facultatif : ses Attachment enfants (particules, lumières, Beam dedans) vont sur l'objet, Root au centre de
--          sa boîte ; rien à suivre par image. Attribut ReferenceSize du modèle (studs), facultatif : l'effet est agrandi du plus
--          grand côté de l'objet / ReferenceSize ; sans lui, à sa taille.
--   Sign   GuiObject, facultatif : copié à côté d'ItemName dans l'étiquette (BB_Item, BB_Carry) ; son TextLabel Count, s'il
--          existe, prend le nombre de vols.
-- Rien de livré : rien de montré, aucun visuel de remplacement.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Coveted = require(Shared:WaitForChild("Config"):WaitForChild("Coveted"))

local TAGS = { "DisplayItem", "CarriedItem" } -- DisplayService ; CarryService et HeldItemService
local LABELS = { "BB_Item", "BB_Carry" }

type Watch = { connections: { RBXScriptConnection }, copies: { Instance } }

local CovetedFxController = {}

local watched: { [Model]: Watch } = {}

local function clear(entry: Watch)
	for _, copy in entry.copies do
		copy:Destroy()
	end
	table.clear(entry.copies)
end

local function addEffect(model: Model, fx: Model, entry: Watch)
	local anchor = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	if anchor == nil then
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

local function addSign(model: Model, sign: GuiObject, entry: Watch)
	for _, name in LABELS do
		local label = model:FindFirstChild(name, true)
		local itemName = if label then label:FindFirstChild("ItemName", true) else nil
		if itemName then
			local copy = sign:Clone()
			local count = copy:FindFirstChild("Count", true)
			if count and count:IsA("TextLabel") then
				count.Text = tostring(model:GetAttribute(Coveted.CountAttribute) or 0)
			end
			copy.Parent = itemName.Parent
			table.insert(entry.copies, copy)
		end
	end
end

local function refresh(model: Model, entry: Watch)
	clear(entry)
	local tier = model:GetAttribute(Coveted.TierAttribute)
	if type(tier) ~= "number" or tier < 1 then
		return
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("FX") else nil
	local fx = if folder then folder:FindFirstChild(Coveted.FxPrefix .. tostring(tier)) else nil
	if fx == nil or not fx:IsA("Model") then
		return
	end
	addEffect(model, fx, entry)
	local sign = fx:FindFirstChild("Sign")
	if sign and sign:IsA("GuiObject") then
		addSign(model, sign, entry)
	end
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
	local entry: Watch = { connections = {}, copies = {} }
	watched[inst] = entry
	-- Le serveur pose toujours le nombre avant le palier.
	table.insert(
		entry.connections,
		inst:GetAttributeChangedSignal(Coveted.TierAttribute):Connect(function()
			refresh(inst, entry)
		end)
	)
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
end

return CovetedFxController

--!strict
-- Étiquette des objets proportionnelle à leur taille (Cantin, 17/12 tard ; Features.ItemLabelScale / ItemLabelScaleDev ;
-- règle : Shared/ItemLabelScale ; valeurs : Config/ItemLabelScale).
--
-- Chez chaque client, sur les étiquettes déjà posées :
--   - objet exposé (tag DisplayItem, DisplayService) : son BB_Item ;
--   - objet porté ou tombé au sol (tag CarriedItem, CarryService) : son BB_Carry ;
--   - objet tenu en main (tag CarriedItem, modèle HeldItem dans le Tool, HeldItemService) : son BB_Item et la copie locale de
--     BB_HeldIncome posée dans le Tool par HeldIncomeController.
-- Facteur calculé seulement depuis les attributs répliqués du modèle (Weight, MutationSize, FitScale) et son tag : le même
-- chez tous les joueurs. Recalcul à l'arrivée du modèle ou d'une étiquette, et quand l'un de ces attributs change ; rien
-- par image. Coupé : aucun abonnement, étiquettes de Clément telles quelles.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local HeldItem = require(Config:WaitForChild("HeldItem"))
local HudConfig = require(Config:WaitForChild("Hud"))
local LabelConfig = require(Config:WaitForChild("ItemLabelScale"))
local WeightConfig = require(Config:WaitForChild("Weight"))
local ItemLabelScale = require(Shared:WaitForChild("ItemLabelScale"))

local DISPLAY_TAG = "DisplayItem" -- DisplayService (Contract/Tags.CodeTags)
local CARRIED_TAG = HeldItem.CarriedTag -- CarryService et HeldItemService
local HELD_LABEL = HudConfig.HeldIncome.Name -- copie de BB_HeldIncome dans le Tool (HeldIncomeController)
local WATCHED_ATTRIBUTES: { [string]: boolean } = {
	[WeightConfig.Attribute] = true,
	MutationSize = true,
	[WeightConfig.FitScaleAttribute] = true,
}
local LABELS: { [string]: boolean } = {}
for _, name in LabelConfig.Labels do
	LABELS[name] = true
end

local ItemLabelScaleController = {}

type Watch = { connections: { RBXScriptConnection } }

local bases: { [BillboardGui]: ItemLabelScale.Base } = setmetatable({}, { __mode = "k" }) :: any
local watched: { [Instance]: Watch } = {}

-- Interrupteur lu au démarrage (table vivante de Features : rallumable sans republier).
local function switchOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local features: any = (require :: any)(Config:WaitForChild("Features"))
		if features[name] == true then
			return true
		end
		if features[name .. "Dev"] ~= true then
			return false
		end
		local ids: any = (require :: any)(Config:WaitForChild("ProductIds"))
		return ids.IsDev == true
	end)
	return ok and on == true
end

local function scaleLabel(gui: BillboardGui, factor: number)
	local base = bases[gui]
	if base == nil then
		base = ItemLabelScale.BaseOf(gui)
		bases[gui] = base
	end
	ItemLabelScale.Apply(gui, base :: ItemLabelScale.Base, factor)
end

local function isLabel(inst: Instance): boolean
	return inst:IsA("BillboardGui") and LABELS[inst.Name] == true
end

local function isHeldLabel(inst: Instance): boolean
	return inst:IsA("BillboardGui") and inst.Name == HELD_LABEL
end

local function factorOf(model: Instance): number
	return ItemLabelScale.FactorOf(model, CollectionService:HasTag(model, DISPLAY_TAG))
end

-- Tool qui tient `model` (objet en main), ou nil.
local function toolOf(model: Instance): Instance?
	local parent = model.Parent
	return if parent ~= nil and parent:IsA("Tool") and model.Name == HeldItem.ModelName then parent else nil
end

local function refresh(model: Instance)
	local factor = factorOf(model)
	for _, descendant in model:GetDescendants() do
		if isLabel(descendant) then
			scaleLabel(descendant :: BillboardGui, factor)
		end
	end
	local tool = toolOf(model)
	local held = if tool then tool:FindFirstChild(HELD_LABEL) else nil
	if held ~= nil and isHeldLabel(held) then
		scaleLabel(held :: BillboardGui, factor)
	end
end

local function unwatch(model: Instance)
	local watch = watched[model]
	if watch == nil then
		return
	end
	watched[model] = nil
	for _, connection in watch.connections do
		connection:Disconnect()
	end
end

local function watch(model: Instance)
	if watched[model] ~= nil or not model:IsA("Model") then
		return
	end
	local entry: Watch = { connections = {} }
	watched[model] = entry
	table.insert(
		entry.connections,
		model.DescendantAdded:Connect(function(inst: Instance)
			if isLabel(inst) then
				scaleLabel(inst :: BillboardGui, factorOf(model))
			end
		end)
	)
	table.insert(
		entry.connections,
		model.AttributeChanged:Connect(function(name: string)
			if WATCHED_ATTRIBUTES[name] then
				refresh(model)
			end
		end)
	)
	local tool = toolOf(model)
	if tool ~= nil then
		table.insert(
			entry.connections,
			tool.ChildAdded:Connect(function(inst: Instance)
				if isHeldLabel(inst) and watched[model] == entry then
					scaleLabel(inst :: BillboardGui, factorOf(model))
				end
			end)
		)
	end
	refresh(model)
end

function ItemLabelScaleController.Start()
	if not switchOn("ItemLabelScale") then
		return
	end
	for _, tag in { DISPLAY_TAG, CARRIED_TAG } do
		CollectionService:GetInstanceAddedSignal(tag):Connect(watch)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(unwatch)
		for _, model in CollectionService:GetTagged(tag) do
			watch(model)
		end
	end
end

return ItemLabelScaleController

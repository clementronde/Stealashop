--!nocheck
-- Banc coteobjet, socle : texte « 1 in N » du grand socle (VfxController) avec et sans l'attribut OpenedOdds.
local Items = requireModule(ReplicatedStorage.Shared.Config.Items, "client")
local ItemOdds = requireModule(ReplicatedStorage.Shared.ItemOdds, "client")
local VfxCfg = requireModule(ReplicatedStorage.Shared.Config.Vfx, "client")
for _, name in { "ShelfBoxController", "DisplayController" } do
	requireModule(CONTROLLERS[name], "client")
end
requireModule(CHASE_MODULE, "client")
requireModule(ReplicatedStorage.Shared.Net.Net, "server")
taskLib.spawn(requireModule(VFX_MODULE, "client").Start)
step(0.1)
local bb = new("BillboardGui", { Name = "BB_RarestDisplay", MaxDistance = 200 })
for _, name in { "Header", "Rarity", "ItemName", "Mutation", "Odds", "Income" } do
	new("TextLabel", { Name = name, Text = "?" }, bb)
end
bb.Parent = UI
local plot = new("Model", { Name = "PLOT_Shop_01" })
local display = new("Model", { Name = "RarestDisplay" }, plot)
local base = new("Part", { Name = "Base", CFrame = CFrame.new(20, 1, 0), Size = Vector3.new(12, 2, 8) }, display)
new("Attachment", { Name = "ItemPoint", CFrame = CFrame.new(0, 1, 0) }, base)
local labelPoint = new("Attachment", { Name = "LabelPoint", CFrame = CFrame.new(0, 12, 0) }, base)
local items = folder(plot, "DisplayItems")
plot.Parent = Workspace
addTag(plot, "PlayerPlot")
local def = Items.ById["Z1_ChocolatDeDubai"]
local m = new("Model", { Name = "DisplayItem_x" })
m.PrimaryPart = new("Part", { Name = "Body", CFrame = CFrame.new(-30, 2, 0), Size = Vector3.new(3, 4, 3) }, m)
for key, value in { ItemId = def.Id, Rarity = def.Rarity, Income = 10, ItemUid = "u1" } do
	m:SetAttribute(key, value)
end
m.Parent = items
local function odds()
	local gui = labelPoint:FindFirstChild(VfxCfg.Rarest.CopyName)
	local label = gui and gui:FindFirstChild("Odds", true)
	return label and label.Visible and label.Text
end
print("  socle " .. CO_PASS)
step(1.1)
local reference = ItemOdds.Format(ItemOdds.OneIn(def.Id, nil))
check(odds() == reference, `objet d'avant : cote de référence « {reference} » (lu {odds()})`)
m:SetAttribute("OpenedOdds", 23400000)
step(1.1)
check(odds() == "1 in 23,400,000", `cote de l'ouverture « 1 in 23,400,000 » (lu {odds()})`)
m:SetAttribute("OpenedOdds", nil)
step(1.1)
check(odds() == reference, "cote retirée : la référence revient")
summary()

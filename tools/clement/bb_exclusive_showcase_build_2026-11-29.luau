-- BB_ExclusiveShowcase (29/11) : billboard au-dessus de la caisse exclusive qui flotte sur le socle du hub
-- (Workspace/Map/Hub/Zones/ENV_Hub_ExclusiveShowcase, Root/LabelPoint à y 14,4 ; caisse du chef 3D de y 6,0 à 11,2).
-- Décision de Clément : « Mets par 3 alors » : une seule offre, le lot de 3 caisses (Config/Monetization.Crate.Packs,
-- 249 R$ aujourd'hui ; le prix est écrit par le code, « 249 » n'est qu'un texte d'exemple).
-- Reprend la section Crate de UI_RobuxShop_v2 (titre, chances) et le bouton violet Robux validé (RobuxBuyButton).
-- Noms (liaison L-467) : Header, Rarity, Odds (Odd_1..Odd_6, Chance), BuyButton (Count, Content.Price). Aucun script.
-- À lancer en Edit dans la barre de commande. Rangé dans ReplicatedStorage/Assets/UI ; le code le clone et règle
-- son Adornee sur Root/LabelPoint.

local RS = game:GetService("ReplicatedStorage")
local SG = game:GetService("StarterGui")
local UI = RS.Assets.UI

local old = UI:FindFirstChild("BB_ExclusiveShowcase")
if old then
	old:Destroy()
end

local W, H = 11, 7 -- studs : lisible à 20 studs (titre ≈ 1,3 stud)
local bb = Instance.new("BillboardGui")
bb.Name = "BB_ExclusiveShowcase"
bb.Size = UDim2.fromScale(W, H)
bb.StudsOffset = Vector3.new(0, 1.8, 0) -- bas à y 13,0 sur LabelPoint (y 14,4) : 1,8 stud au-dessus de la caisse
bb.LightInfluence = 0
bb.AlwaysOnTop = false
bb.MaxDistance = 90
bb.ResetOnSpawn = false
bb.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local root = Instance.new("Frame")
root.Name = "Root"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundTransparency = 1
root.Parent = bb

local crate = SG.UI_RobuxShop_v2.Root.Window.List.Content.Crate
local function title(name: string, text: string, y: number, h: number, color: Color3)
	local src = crate:FindFirstChild("ItemName")
	local t = src:Clone()
	t.Name = name
	t.Text = text
	t.TextColor3 = color
	t.AnchorPoint = Vector2.new(0.5, 0)
	t.Position = UDim2.fromScale(0.5, y)
	t.Size = UDim2.fromScale(0.96, h)
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.TextScaled = true
	for _, c in t:GetChildren() do
		if c:IsA("UITextSizeConstraint") then
			c:Destroy()
		end
	end
	t.Parent = root
	return t
end
title("Header", "EXCLUSIVE CRATE", 0, 0.19, Color3.new(1, 1, 1))
title("Rarity", "EPIC OR BETTER", 0.19, 0.12, Color3.fromHex("#A855F7"))

-- Les chances : copie de Crate.Odds (le code y écrit Chance), dans la même forme
local odds = crate.Odds:Clone()
odds.Name = "Odds"
local ar = Instance.new("UIAspectRatioConstraint")
ar.AspectRatio = crate.Odds.AbsoluteSize.X / math.max(1, crate.Odds.AbsoluteSize.Y)
ar.Parent = odds
odds.AnchorPoint = Vector2.new(0.5, 0)
odds.Position = UDim2.fromScale(0.5, 0.39)
odds.Size = UDim2.fromScale(0.96, 0.3)
for _, d in odds:GetDescendants() do
	if d.Name == "Tooltip" and d:IsA("GuiObject") then
		d.Visible = false
	end
end
odds.Parent = root

-- Le bouton violet validé, avec « 3 CRATES » au-dessus du prix
local violetSrc = SG.UI_WeaponShop.Root.List.Template:FindFirstChild("RobuxBuyButton", true)
if violetSrc == nil then
	return "RobuxBuyButton introuvable dans UI_WeaponShop.Root.List.Template : rien n'est posé"
end
local violet = violetSrc:Clone()
violet.Name = "BuyButton"
violet.AnchorPoint = Vector2.new(0.5, 1)
violet.Position = UDim2.fromScale(0.5, 1)
violet.Size = UDim2.fromScale(0.5, 0.2)
local sc = violet:FindFirstChildOfClass("UISizeConstraint")
if sc then
	sc:Destroy()
end
local price = violet:FindFirstChild("RobuxPrice", true)
if price then
	price.Name = "Price"
	price.Text = "249"
end
local count = crate.BuyRow.BuyButton2.Count:Clone()
count.Name = "Count"
count.Text = "3 CRATES"
count.AnchorPoint = Vector2.new(0.5, 1)
count.Position = UDim2.fromScale(0.5, 0.79)
count.Size = UDim2.fromScale(0.6, 0.085)
count.Parent = root
violet.Parent = root

bb.Parent = UI
return "BB_ExclusiveShowcase posé dans Assets/UI"

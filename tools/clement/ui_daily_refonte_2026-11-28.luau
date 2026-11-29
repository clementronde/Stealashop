-- Refonte du Daily Rewards (28/11), d'après la planche « ses références → ce qu'on en prend » validée par le Chef.
-- À lancer dans la barre de commande de Studio, en Edit. Sauvegarde d'abord dans ServerStorage/MapBackups.
-- Choix (Chef, 28/11) : Q1 (a) une rareté par palier ; Q2 (a) DAY N blanc à contour posé sur la case ; Q3 (c) pas de
-- badge OP! ; Q4 (a) ligne « Day 7 in N days! » (StreakLine, cachée tant que le code ne l'écrit pas).
--   1. Cases pleines à la couleur de la rareté, de plus en plus rare : J1 Commun, J2 Peu commun, J3 Rare, J4 et J5
--      Épique, J6 Légendaire, J7 arc-en-ciel (Secret). Couleurs de Config/Rarities.
--   2. Rayons derrière l'objet dans chaque case (RaysClip.Sunburst, copie de celle du jour 7, FigmaSpin : le code les
--      fait tourner).
--   3. L'objet en grand (Icon 0,74 de la hauteur, l'élément le plus gros), les icônes de colis par rareté
--      (ICON_BOX_* de Assets/Icons).
--   4. Jour 7 : colis énorme (0,72 de sa hauteur), DAY 7 1,8 fois plus grand ; arc-en-ciel, contour qui tourne, rayons
--      et reflet déjà en place.
--   5. Le jour à prendre : cadre Today (allumé par le code), pas d'étiquette TODAY.
--   6. DAY N posé sur la case (DayBadge caché), une taille pour les jours 1 à 6.
-- Noms lus par le code (RewardsController) gardés : Day1..Day7, Today, Claimed, Lock, Countdown, DailyClaimButton.

local SG = game:GetService("StarterGui")
local SS = game:GetService("ServerStorage")
local Icons = game:GetService("ReplicatedStorage").Assets.Icons

local backups = SS:FindFirstChild("MapBackups")
local NAME = "2026-11-28_UI_daily_refonte_avant"
if backups:FindFirstChild(NAME) == nil then
	local folder = Instance.new("Folder")
	folder.Name = NAME
	SG.UI_Rewards:Clone().Parent = folder
	folder.Parent = backups
end

local function hex(h: string): Color3
	return Color3.fromHex(h)
end
local function lighter(c: Color3, t: number): Color3
	return c:Lerp(Color3.new(1, 1, 1), t)
end
local function darker(c: Color3, k: number): Color3
	return Color3.new(c.R * k, c.G * k, c.B * k)
end
local function tex(name: string): string?
	local d = Icons:FindFirstChild(name)
	return if d and d:IsA("Decal") then d.Texture else nil
end

-- jour → couleur de rareté, icône (nil : on garde celle de Clément)
local DAYS = {
	{ hex("#B0B7C3"), nil }, -- J1 5 min d'argent, Commun
	{ hex("#2FE08F"), "ICON_BOX_Uncommon" }, -- J2 colis de zone, Peu commun
	{ hex("#2F9BFF"), nil }, -- J3 15 min, Rare
	{ hex("#A855F7"), "ICON_BOX_Epic" }, -- J4 colis BOX+, Épique
	{ hex("#A855F7"), nil }, -- J5 boost ×2, Épique
	{ hex("#FFC21A"), nil }, -- J6 30 min (coffre), Légendaire
}

local streak = SG.UI_Rewards:FindFirstChild("Streak", true)
local day7 = streak.Day7
local raysModel = day7:FindFirstChild("RaysClip")

for i, spec in DAYS do
	local day = streak:FindFirstChild("Day" .. i)
	local color, iconName = spec[1], spec[2]
	local g = day:FindFirstChildOfClass("UIGradient")
	g.Color = ColorSequence.new(lighter(color, 0.28), darker(color, 0.82))
	g.Rotation = 90
	local badge = day:FindFirstChild("DayBadge")
	if badge then
		badge.Visible = false
	end
	-- rayons
	local old = day:FindFirstChild("RaysClip")
	if old then
		old:Destroy()
	end
	if raysModel then
		local rays = raysModel:Clone()
		local sun = rays:FindFirstChild("Sunburst")
		if sun and sun:IsA("ImageLabel") then
			sun.ImageTransparency = 0.62
			sun.ImageColor3 = Color3.new(1, 1, 1)
			sun.Position = UDim2.fromScale(0.5, 0.52)
			sun.Size = UDim2.fromScale(1.6, 1.6)
			sun:SetAttribute("SpinSpeed", 12)
		end
		rays.Parent = day
	end
	-- objet en grand
	local icon = day.Icon
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Size = UDim2.fromScale(0.95, 0.74)
	if iconName then
		local t = tex(iconName)
		if t then
			icon.Image = t
		end
	end
	local glow = day:FindFirstChild("Glow")
	if glow then
		glow.Position = UDim2.fromScale(0.5, 0.5)
		glow.Size = UDim2.fromScale(1, 0.85)
	end
	-- DAY N posé sur la case, nom en bas, mêmes tailles partout
	local dl = day.DayLabel
	dl.AnchorPoint = Vector2.new(0.5, 0.5)
	dl.Position = UDim2.fromScale(0.5, 0.12)
	dl.Size = UDim2.fromScale(0.9, 0.15)
	local rn = day.RewardName
	rn.AnchorPoint = Vector2.new(0.5, 0)
	rn.Position = UDim2.fromScale(0.5, 0.82)
	rn.Size = UDim2.fromScale(0.94, 0.15)
	for _, t in { dl, rn } do
		local c = t:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
		c.MinTextSize = 11
		c.Parent = t
	end
end

-- Jour 7 : colis énorme, DAY 7 1,8 fois plus grand (case 2,08 fois plus haute : 0,15 × 1,8 / 2,08 ≈ 0,13)
do
	local badge = day7:FindFirstChild("DayBadge")
	if badge then
		badge.Visible = false
	end
	local icon = day7.Icon
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.49)
	icon.Size = UDim2.fromScale(0.95, 0.72)
	local t = tex("ICON_BOX_Epic")
	if t then
		icon.Image = t
	end
	local glow = day7:FindFirstChild("Glow")
	if glow then
		glow.Position = UDim2.fromScale(0.5, 0.49)
		glow.Size = UDim2.fromScale(1, 0.9)
	end
	local dl = day7.DayLabel
	dl.AnchorPoint = Vector2.new(0.5, 0.5)
	dl.Position = UDim2.fromScale(0.5, 0.085)
	dl.Size = UDim2.fromScale(0.9, 0.13)
	local rn = day7.RewardName
	rn.AnchorPoint = Vector2.new(0.5, 0)
	rn.Position = UDim2.fromScale(0.5, 0.86)
	rn.Size = UDim2.fromScale(0.92, 0.072)
end

-- Ligne d'appel (Q4 a), cachée : le code doit écrire le nombre de jours (ligne pour Cantin)
local page = SG.UI_Rewards:FindFirstChild("DailyPage", true)
if page:FindFirstChild("StreakLine") == nil then
	local claimName = page.DailyClaimButton.ClaimLabel
	local line = Instance.new("TextLabel")
	line.Name = "StreakLine"
	line.Visible = false
	line.BackgroundTransparency = 1
	line.AnchorPoint = Vector2.new(0, 0.5)
	line.Position = UDim2.new(0.03, 0, 0.975 - 0.115 / 2, 0)
	line.Size = UDim2.fromScale(0.28, 0.07)
	line.Text = "Day 7 in 4 days!"
	line.TextColor3 = hex("#FFD91C")
	line.FontFace = claimName.FontFace
	line.TextScaled = true
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.ZIndex = page.DailyClaimButton.ZIndex
	local s = Instance.new("UIStroke")
	s.Color = hex("#040435")
	s.Thickness = 0.12
	s.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	s.Parent = line
	local c = Instance.new("UITextSizeConstraint")
	c.MinTextSize = 11
	c.Parent = line
	line.Parent = page
end

return "Daily refait"

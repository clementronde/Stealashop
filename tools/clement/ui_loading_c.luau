--!nocheck
-- UI_Loading, proposition C (MINI MART, vitrine éclatée, mascotte qui file), choisie par Clément le 12/12.
-- Pour l'exécutant Studio, en Edit (barre de commande ou execute_luau), place LAB puis DEV. Rejouable.
-- Maquettes et note : StealAShop-Art/References/UI/Loading_2026-12-12 (propositions.md, planche_C.jpg).
--
--   1. DRY_RUN = true par défaut : le script vérifie tout et liste ce qu'il changerait, sans rien toucher (pas de LoadAsset).
--   2. FOND_C_ID : l'ID Decal noté par tools\clement\publier_loading_c.ps1 (images_a_publier\loading_ids.csv). Tant qu'il vaut 0,
--      le script s'arrête avant de changer quoi que ce soit (sauf en DRY_RUN, qui liste quand même).
--   3. Avant tout changement : copie de UI_Loading dans ServerStorage/MapBackups/UI_Loading_avant_C_<date> (jamais écrasée :
--      une copie de plus prend un suffixe _b2, _b3…).
--   4. Aucun nom changé : Root, Hero, Rays, Art, Logo, Tip, Bar, Fill, Shine, Percent, SkipButton, Label, Studs restent.
--      Le code d'Ironix (ReplicatedFirst/First, jamais touché ici) lit Root, Bar/Fill, Bar/Percent, Tip et SkipButton (GuiButton).
--   5. Aucun script posé ; si le bouton validé à cloner contient un script, le script s'arrête.
--
-- Ce qu'il fait (§ « Ce qui reste à faire dans Studio » de propositions.md, pour C) :
--   - Root : fond noir #06060A ;
--   - Hero : plein écran (Size 1 × 1, Position 1 × 1, AnchorPoint 1 × 1), son UIAspectRatioConstraint retiré (copie dans la sauvegarde) ;
--   - Hero/Rays : l'image du fond C, plein écran, ScaleType Crop, blanc, opaque, sans rotation ;
--   - Hero/Art : caché, image vidée (l'ancienne image IA n'est plus chargée) ;
--   - Logo : Y 0,12 → 0,15 (hors du bouton Roblox en haut à gauche sur téléphone) ;
--   - SkipButton : remplacé par un clone du rectangle rose-rouge validé d'Upgrades (UI_HUD.LeftRail.SkillTreeButton, règle
--     « refus = rouge » du 26/11), renommé SkipButton, même place (0,955 ; 0,92, AnchorPoint 1 ; 1), 44 px de haut au moins
--     sur téléphone ; Label et LabelShadow disent « SKIP », centrés ; Icon, soleil (Group 1) et pastille d'alerte cachés ;
--     l'ancien Studs est repris dedans, invisible (Clément n'aime pas le fond à tenons) ;
--   - Tip, Bar, Fill, Shine, Percent : rien ne change.
-- Ensuite : ContractChecker (aucune ligne rouge), captures PC, téléphone et iPad, save_place, journal de Studio.

local DRY_RUN = true -- true : vérifie et liste seulement. Passer à false pour poser vraiment.
local FOND_C_ID = 75146608995552 -- ID Decal de UI_Loading_Fond_C (CSV de publier_loading_c.ps1), à remplir après la publication

-- Fond du rectangle rose-rouge validé : deux ID circulent pour le même nom UI_Btn_Rect_Rose_bg.
-- 78893674434588 : _Vault/UI/Boutons_valides.md et tools\clement\ui_images_groupe.luau (republication au nom du groupe, 26/11).
-- 87376398980420 : UI/Images_UI_groupe/images_ui_ids.csv.
-- Le script lit l'image du vrai bouton validé (SkillTreeButton.Background) et dit lequel des deux il porte : le clone garde
-- toujours l'image du bouton validé, jamais un ID tapé ici.
local FOND_ROSE_VAULT = "rbxassetid://78893674434588"
local FOND_ROSE_CSV = "rbxassetid://87376398980420"

local NOIR = Color3.fromHex("06060A")
local LOGO_Y = 0.15
local SKIP_HAUTEUR = 0.095 -- part de la hauteur d'écran
local SKIP_RAPPORT = 3.2222 -- rapport du rectangle PC validé (290 × 90)
local SKIP_MIN = Vector2.new(148, 46) -- 44 px au moins sur téléphone, avec un peu d'air

local RF = game:GetService("ReplicatedFirst")
local SS = game:GetService("ServerStorage")
local SG = game:GetService("StarterGui")
local IS = game:GetService("InsertService")

local out = {}
local function say(s)
	table.insert(out, s)
end
local function stop(s)
	say("ARRÊT : " .. s .. " Rien n'a été touché.")
	return table.concat(out, "\n")
end

-- 0. Vérifications (rien n'est touché ici)
local gui = RF:FindFirstChild("UI_Loading")
if not gui or not gui:IsA("ScreenGui") then
	return stop("ReplicatedFirst.UI_Loading introuvable.")
end
local root = gui:FindFirstChild("Root")
local hero = root and root:FindFirstChild("Hero")
local rays = hero and hero:FindFirstChild("Rays")
local art = hero and hero:FindFirstChild("Art")
local logo = root and root:FindFirstChild("Logo")
local oldSkip = root and root:FindFirstChild("SkipButton")
local manque = {}
-- liste de paires (une table { Nom = nil } perdrait la clé et ne dirait rien)
for _, p in { { "Root", root }, { "Hero", hero }, { "Rays", rays }, { "Art", art }, { "Logo", logo }, { "SkipButton", oldSkip } } do
	if p[2] == nil then
		table.insert(manque, p[1])
	end
end
for _, nom in { "Tip", "Bar" } do
	if not (root and root:FindFirstChild(nom)) then
		table.insert(manque, nom)
	end
end
if #manque > 0 then
	return stop("UI_Loading n'a pas la forme attendue, il manque : " .. table.concat(manque, ", ") .. ".")
end
if not rays:IsA("ImageLabel") then
	return stop("Hero.Rays n'est pas une ImageLabel.")
end

local hud = SG:FindFirstChild("UI_HUD")
local rail = hud and hud:FindFirstChild("LeftRail") -- rectangles PC (LeftRailTouch = carrés : pas ceux-là)
local modele = rail and rail:FindFirstChild("SkillTreeButton")
if not modele or not modele:IsA("GuiButton") then
	return stop("StarterGui.UI_HUD.LeftRail.SkillTreeButton introuvable (bouton rose-rouge validé à cloner).")
end
for _, d in modele:GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		return stop("le bouton validé contient un script (" .. d:GetFullName() .. ") : aucun script dans l'UI.")
	end
end
local fond = modele:FindFirstChild("Background")
local fondImage = fond and fond:IsA("ImageLabel") and fond.Image or "?"
if fondImage == FOND_ROSE_VAULT then
	say("Fond du bouton validé : " .. fondImage .. " = ID du vault (Boutons_valides.md, ui_images_groupe.luau). Le CSV (" .. FOND_ROSE_CSV .. ") est l'ancien ou un doublon : à corriger dans images_ui_ids.csv.")
elseif fondImage == FOND_ROSE_CSV then
	say("Fond du bouton validé : " .. fondImage .. " = ID du CSV. Le vault dit " .. FOND_ROSE_VAULT .. " : à corriger dans Boutons_valides.md.")
else
	say("ATTENTION fond du bouton validé : " .. tostring(fondImage) .. ", ni l'ID du vault ni celui du CSV. Le clone garde quand même l'image du bouton validé ; le signaler au Chef de projet.")
end
for _, nom in { "Label", "LabelShadow" } do
	if not (modele:FindFirstChild(nom) and modele[nom]:IsA("TextLabel")) then
		return stop("SkillTreeButton n'a pas de TextLabel " .. nom .. ".")
	end
end

local heroRatio = hero:FindFirstChildOfClass("UIAspectRatioConstraint")
say(("Root.BackgroundColor3 %s → #06060A"):format(root.BackgroundColor3:ToHex()))
say(("Hero : Size %s → plein écran%s"):format(tostring(hero.Size), heroRatio and " ; UIAspectRatioConstraint retiré" or ""))
say(("Rays : image %s → fond C (%s), plein écran, Crop"):format(rays.Image, FOND_C_ID == 0 and "ID à remplir" or tostring(FOND_C_ID)))
say(("Art : image %s → vidée, cachée"):format(art:IsA("ImageLabel") and art.Image or art.ClassName))
say(("Logo : Position %s → Y %.2f"):format(tostring(logo.Position), LOGO_Y))
say(("SkipButton : %s actuel → clone de SkillTreeButton (rectangle rose-rouge validé), « SKIP », Studs %s"):format(
	oldSkip.ClassName, oldSkip:FindFirstChild("Studs") and "repris invisible" or "absent"))

if DRY_RUN then
	say("DRY_RUN : rien n'a été touché. Remplir FOND_C_ID, puis passer DRY_RUN à false.")
	return table.concat(out, "\n")
end
if FOND_C_ID == 0 then
	return stop("FOND_C_ID vaut 0 : publier d'abord l'image (tools\\clement\\publier_loading_c.ps1) et noter l'ID.")
end

-- 1. ID d'image à partir de l'ID Decal (comme les icônes ICON_)
local okLoad, modeleDecal = pcall(function()
	return IS:LoadAsset(FOND_C_ID)
end)
if not okLoad then
	return stop("LoadAsset(" .. FOND_C_ID .. ") refusé : " .. tostring(modeleDecal))
end
local decal = modeleDecal:FindFirstChildWhichIsA("Decal", true)
local imageFond = decal and decal.Texture
modeleDecal:Destroy()
if not imageFond or imageFond == "" then
	return stop("pas d'image dans le Decal " .. FOND_C_ID .. ".")
end
say("Image du fond C : " .. imageFond)

-- 2. Sauvegarde (rien n'est changé avant d'être copié)
local mb = SS:FindFirstChild("MapBackups")
if not mb then
	mb = Instance.new("Folder")
	mb.Name = "MapBackups"
	mb.Parent = SS
end
local base = "UI_Loading_avant_C_" .. os.date("%Y-%m-%d")
local nomSauvegarde, k = base, 1
while mb:FindFirstChild(nomSauvegarde) do
	k += 1
	nomSauvegarde = base .. "_b" .. k
end
local dossier = Instance.new("Folder")
dossier.Name = nomSauvegarde
dossier.Parent = mb
gui:Clone().Parent = dossier
say("Sauvegarde : ServerStorage/MapBackups/" .. nomSauvegarde .. "/UI_Loading")

-- 3. Fond noir, visuel plein écran
root.BackgroundColor3 = NOIR
if heroRatio then
	heroRatio:Destroy()
end
hero.AnchorPoint = Vector2.new(1, 1)
hero.Position = UDim2.fromScale(1, 1)
hero.Size = UDim2.fromScale(1, 1)

rays.Image = imageFond
rays.ScaleType = Enum.ScaleType.Crop
rays.AnchorPoint = Vector2.new(0.5, 0.5)
rays.Position = UDim2.fromScale(0.5, 0.5)
rays.Size = UDim2.fromScale(1, 1)
rays.Rotation = 0
rays.ImageColor3 = Color3.new(1, 1, 1)
rays.ImageTransparency = 0
rays.BackgroundTransparency = 1

if art:IsA("ImageLabel") then
	art.Image = ""
end
art.Visible = false

-- 4. Logo descendu
logo.Position = UDim2.new(logo.Position.X.Scale, logo.Position.X.Offset, LOGO_Y, 0)

-- 5. SKIP rouge validé
local skip = modele:Clone()
skip.Name = "SkipButton"
skip.Visible = oldSkip.Visible
skip.AnchorPoint = Vector2.new(1, 1)
skip.Position = UDim2.fromScale(0.955, 0.92)
skip.Size = UDim2.fromScale(0.3, SKIP_HAUTEUR)
skip.ZIndex = oldSkip.ZIndex
skip.LayoutOrder = 0
for _, c in skip:GetChildren() do
	if c:IsA("UIAspectRatioConstraint") or c:IsA("UISizeConstraint") then
		c:Destroy()
	end
end
local ratio = Instance.new("UIAspectRatioConstraint")
ratio.AspectRatio = SKIP_RAPPORT
ratio.AspectType = Enum.AspectType.FitWithinMaxSize
ratio.DominantAxis = Enum.DominantAxis.Height
ratio.Parent = skip
local mini = Instance.new("UISizeConstraint")
mini.MinSize = SKIP_MIN
mini.Parent = skip

for _, nom in { "Label", "LabelShadow" } do
	local t = skip[nom]
	t.Text = "SKIP"
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.Size = UDim2.fromScale(0.5, t.Size.Y.Scale)
	t.Position = UDim2.fromScale(0.5, t.Position.Y.Scale)
end
for _, nom in { "Icon", "Group 1", "SkillTreeAlert" } do
	local c = skip:FindFirstChild(nom)
	if c and c:IsA("GuiObject") then
		c.Visible = false
	end
end
local studs = oldSkip:FindFirstChild("Studs")
if studs then
	studs.Visible = false
	studs.Parent = skip
end

oldSkip:Destroy() -- copie dans la sauvegarde
skip.Parent = root
say("Fait. Lancer le ContractChecker (aucune ligne rouge), puis captures PC (1920 × 1080), téléphone (844 × 390) et iPad (1024 × 768), save_place, journal de Studio.")
return table.concat(out, "\n")

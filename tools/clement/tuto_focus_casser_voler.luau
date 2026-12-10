--!nonstrict
-- tuto_focus_casser_voler.luau (chef UI, 30/11 ; Clément : « top » quand un encadré montre où cliquer et que le reste
-- est un peu plus sombre, et l'objectif court en haut, d'après Casser et Voler). Aucun nom changé, aucun script.
--   - UI_TutorialFocus (mesures de la fiche A_image, 30/11) : Veil (UIStroke de 4000 px) à 50 % de noir ; Ring blanc
--     de 2 px semi-transparent, 20 px de marge, coins de 13 px ; Pointer en jaune. Le code allume le voile
--     (Config/Tutorial.Focus.Veil = true, ce qui annule L-262, voulu par Clément) et fait taper Pointer toutes les 0,8 s.
--   - UI_Tutorial.Bubble : devient l'objectif en une ligne, en haut au centre, sans fond (texte blanc Fredoka One à
--     contour sombre) ; Studs, BubbleShadow et Badge cachés ; NextButton (SKIP) garde sa place à droite.
-- Barre de commande, en Edit. Sauvegarde : ServerStorage/MapBackups/2026-11-30_UI_tuto_focus_avant.
local SG = game:GetService("StarterGui")
local SS = game:GetService("ServerStorage")
local mb = SS:FindFirstChild("MapBackups")
if mb and not mb:FindFirstChild("2026-11-30_UI_tuto_focus_avant") then
	local f = Instance.new("Folder")
	f.Name = "2026-11-30_UI_tuto_focus_avant"
	SG.UI_TutorialFocus:Clone().Parent = f
	SG.UI_Tutorial:Clone().Parent = f
	f.Parent = mb
end
local DARK = Color3.fromHex("#14141E")
local focus = SG.UI_TutorialFocus.Focus
local veil = focus:FindFirstChild("Veil")
veil.Color = Color3.new(0, 0, 0)
veil.Transparency = 0.5 -- 50 % (fiche A_image, 30/11)
local ring = focus.Ring
local rs = ring:FindFirstChildOfClass("UIStroke")
rs.Color = Color3.new(1, 1, 1)
rs.Thickness = 2
rs.Transparency = 0.6 -- fin et semi-transparent (fiche A_image)
ring.Size = UDim2.new(1, 40, 1, 40) -- 20 px de marge
local rc = ring:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
rc.CornerRadius = UDim.new(0, 13)
rc.Parent = ring
focus.Pointer.ImageColor3 = Color3.fromHex("#FFD91C") -- main jaune (le code la fait taper toutes les 0,8 s)
focus.Pointer.ZIndex = 10 -- à 3, le voile (UIStroke de 4000 px de Focus) la recouvrait : vu à la capture du LAB, 30/11
local oldGlow = focus:FindFirstChild("Glow") -- halo d'un premier essai, retiré : cadre fin de 2 px (fiche A_image)
if oldGlow then
	oldGlow:Destroy()
end
-- objectif en une ligne, en haut au centre
local bubble = SG.UI_Tutorial.Bubble
bubble.AnchorPoint = Vector2.new(0.5, 0.5)
bubble.Position = UDim2.fromScale(0.5, 0.13) -- 13 % (fiche A_image) ; taille gardée pour que SKIP reste assez gros sur téléphone
bubble.BackgroundTransparency = 1
local bst = bubble:FindFirstChildOfClass("UIStroke")
if bst then
	bst.Enabled = false
end
for _, n in { "Studs", "BubbleShadow", "Badge" } do
	local c = bubble:FindFirstChild(n)
	if c then
		c.Visible = false
	end
end
local label = bubble.Label
label.AnchorPoint = Vector2.new(0.5, 0.5)
label.Position = UDim2.fromScale(0.5, 0.5)
label.Size = UDim2.fromScale(0.98, 0.8)
label.TextXAlignment = Enum.TextXAlignment.Center
label.TextWrapped = true
label.FontFace = Font.fromEnum(Enum.Font.FredokaOne)
label.TextColor3 = Color3.new(1, 1, 1)
local ls = label:FindFirstChildOfClass("UIStroke")
ls.Color = DARK
ls.Thickness = 0.1
ls.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
return "Tuto : voile 50 %, cadre blanc 2 px (20 px de marge, coins 13 px), main jaune, objectif en haut au centre"

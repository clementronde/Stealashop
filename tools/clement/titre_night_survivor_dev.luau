--!nocheck
-- DEV, en Edit : ajoute TitleStyles/NightSurvivor a ReplicatedStorage/Assets/UI/BB_PlayerTag. NE PAS LANCER avant l'accord du Chef de projet et la publication de l'image.
-- Aucun script pose. Sans effet en jeu tant que Config/Titles n'a pas NightSurvivor. Relancable. ACTION : "ESSAI" (n'ecrit rien) puis "POSER".
local ACTION = "ESSAI"
-- IDS_DEBUT
local ETOILE_DECAL = 0
-- IDS_FIN (rempli par publier_titre_night_survivor.ps1 ; l'image du Decal est lue par LoadAsset)

-- ===== STYLE ET MOUVEMENT DE NIGHT SURVIVOR (identiques dans le LAB et le DEV) =====
local hex = Color3.fromHex
local NOIR = hex("#090616")
local POLICE = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local TEXTE, TOUR = "NIGHT SURVIVOR", 6 -- boucle des etoiles : 6 s ; reflet toutes les 3 s
local LIGNE, LARGEUR, CORPS_MAX = 1.219, 9.385, 40 -- hauteur de ligne et largeur du texte, en corps ; meme plafond que TitleLabel
local BAISSE = .2 -- le titre descend d'un cinquieme de sa hauteur : vrai ecart avec le nom du joueur
-- etoiles : rayon, hauteur, ouverture de l'orbite, taille (en corps), phase
local ETOILES = { { 4.95, .02, .70, .74, 0 }, { 4.75, -.08, .60, .50, 2.1 }, { 5.15, .06, .66, .60, 4.2 }, { 4.6, 0, .78, .42, 1.05 }, { 5.05, -.05, .56, .46, 5.3 } }

local function degrade(nom: string, couleurs, parent: Instance)
	local g = Instance.new("UIGradient")
	local k = {}
	for _, c in couleurs do table.insert(k, ColorSequenceKeypoint.new(c[1], hex(c[2]))) end
	g.Name, g.Rotation, g.Color, g.Parent = nom, 90, ColorSequence.new(k), parent
end
local function texte(nom: string, z: number, couleur: Color3, parent: Instance): TextLabel
	local l = Instance.new("TextLabel")
	l.Name, l.ZIndex, l.BackgroundTransparency, l.Size, l.FontFace = nom, z, 1, UDim2.fromScale(1, 1), POLICE
	l.Position = UDim2.fromScale(0, BAISSE)
	l.Text, l.TextScaled, l.TextWrapped, l.TextColor3 = TEXTE, true, true, couleur
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize, c.Parent = CORPS_MAX, l
	l.Parent = parent
	return l
end
local function contour(l: TextLabel, epaisseur: number, couleur: Color3): UIStroke
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode, s.StrokeSizingMode, s.LineJoinMode = Enum.ApplyStrokeMode.Contextual, Enum.StrokeSizingMode.ScaledSize, Enum.LineJoinMode.Round
	s.Thickness, s.Color, s.Parent = epaisseur, couleur, l
	return s
end
-- TitleStyles/NightSurvivor : attributs et TextGradient comme les autres styles (repli), plus Layout, le titre complet
local function creerStyle(image: string): Folder
	local f = Instance.new("Folder")
	f.Name = "NightSurvivor"
	for k, v in { Label = TEXTE, StrokeColor = NOIR, StrokeThickness = .14, LabelColor = Color3.new(1, 1, 1), Motion = "Shine", MotionPeriod = 3 } :: { [string]: any } do f:SetAttribute(k, v) end
	degrade("TextGradient", { { 0, "#E2D4FF" }, { 1, "#8E63FF" } }, f)
	degrade("TagGradient", { { 0, "#9B78FF" }, { 1, "#3E1FA8" } }, f)
	local m = Instance.new("Frame")
	m.Name, m.BackgroundTransparency, m.Size, m.LayoutOrder = "Layout", 1, UDim2.fromScale(1, .4), 2
	contour(texte("Outer", 3, NOIR, m), .165, NOIR) -- noir dehors
	local dedans = texte("Letters", 4, Color3.new(1, 1, 1), m)
	degrade("TextGradient", { { 0, "#9B78FF" }, { .5, "#6A3FEA" }, { 1, "#3E1FA8" } }, dedans)
	degrade("StrokeGradient", { { 0, "#FFFFFF" }, { .6, "#E2D4FF" }, { 1, "#B99BFF" } }, contour(dedans, .062, Color3.new(1, 1, 1))) -- lilas dedans
	local g = Instance.new("UIGradient")
	g.Name, g.Rotation, g.Offset = "Band", 20, Vector2.new(-1, 0)
	local k = {}
	for _, p in { { 0, 1 }, { .484, 1 }, { .487, .1 }, { .507, .1 }, { .51, 1 }, { .515, 1 }, { .517, .35 }, { .523, .35 }, { .525, 1 }, { 1, 1 } } do table.insert(k, NumberSequenceKeypoint.new(p[1], p[2])) end
	g.Transparency, g.Parent = NumberSequence.new(k), texte("Gleam", 5, Color3.new(1, 1, 1), m) -- dans les lettres seulement, jamais sur le contour
	for i = 1, #ETOILES do
		local e = Instance.new("ImageLabel")
		e.Name, e.BackgroundTransparency, e.AnchorPoint, e.Image, e.ScaleType, e.Parent = "Star_" .. i, 1, Vector2.new(.5, .5), image, Enum.ScaleType.Fit, m
	end
	m.Parent = f
	return f
end
-- Pose le titre a l'instant t (secondes) : fonction du temps seul, meme rendu chez tous avec workspace:GetServerTimeNow()
local DEVANT, DERRIERE, BLANC = hex("#C9A2FF"), hex("#7C4BE0"), Color3.new(1, 1, 1)
local function animer(m: any, t: number)
	local corps = math.min(m.AbsoluteSize.Y, CORPS_MAX * LIGNE, m.AbsoluteSize.X * LIGNE / LARGEUR) / LIGNE -- pixels
	local u = t % TOUR / TOUR
	local loin = 1 + .8 * math.clamp((30 - corps) / 25, 0, 1) -- de loin, etoiles plus grosses pour rester nettes
	m.Gleam.Visible = t % 3 < .85
	m.Gleam.Band.Offset = Vector2.new(-.7 + 1.4 * math.min(t % 3 / .85, 1), 0)
	for i, e in ETOILES do
		local a = 2 * math.pi * u + e[5]
		local z = math.sin(a) -- positif : devant les lettres
		local eclat = math.max(0, math.cos(2 * math.pi * (u * 2 - i / 5))) ^ 24
		local d = e[4] * corps * (.66 + .34 * z) * (1 + .55 * eclat) * 1.36 * loin
		local s = m["Star_" .. i]
		s.Visible = z > 0 or corps > 22 -- de loin, seulement celles de devant
		s.ZIndex = if z > 0 then 6 else 1
		s.Position, s.Size = UDim2.new(.5, e[1] * corps * math.cos(a), .5, (e[2] + e[3] * z) * corps + BAISSE * m.AbsoluteSize.Y), UDim2.fromOffset(d, d)
		s.ImageColor3 = (if z > 0 then DEVANT else DERRIERE):Lerp(BLANC, eclat)
	end
end
-- ===== FIN DU COMMUN =====

assert(not game:GetService("RunService"):IsRunning(), "En Edit seulement")
assert(game.PlaceId == 131580149465482, "DEV seulement")
local bb = game:GetService("ReplicatedStorage").Assets.UI.BB_PlayerTag
local styles = bb.TitleStyles
local avant = styles:FindFirstChild("NightSurvivor")
if ACTION ~= "POSER" then return ("essai : style present %s ; ClipsDescendants %s ; styles %d ; image %s"):format(tostring(avant ~= nil), tostring(bb.ClipsDescendants), #styles:GetChildren(), if ETOILE_DECAL == 0 then "MANQUE" else tostring(ETOILE_DECAL)) end
assert(ETOILE_DECAL ~= 0, "publier l'image d'abord")
local charge = game:GetService("InsertService"):LoadAsset(ETOILE_DECAL)
local ETOILE = charge:FindFirstChildWhichIsA("Decal", true).Texture
charge:Destroy()
assert(ETOILE:match("%d+"), "image illisible")
local SS = game:GetService("ServerStorage")
local dossier = SS:FindFirstChild("MapBackups")
if not dossier then
	dossier = Instance.new("Folder")
	dossier.Name, dossier.Parent = "MapBackups", SS
end
if not dossier:FindFirstChild("BB_PlayerTag_avant_NightSurvivor") then
	local s = bb:Clone()
	s.Name, s.Parent = "BB_PlayerTag_avant_NightSurvivor", dossier
end
if avant then avant:Destroy() end
bb.ClipsDescendants = false -- les etoiles depassent un peu du billboard
local f = creerStyle(ETOILE)
f.Parent = styles
return ("pose : NightSurvivor, %d objets ; styles %d"):format(#f:GetDescendants(), #styles:GetChildren())

--!nonstrict
-- ui013_tapis_objectif.luau (UI-013, demande de Clément du 12/12 : « un UI sur le tapis pour dire la valeur de speed à
-- atteindre pour aller à la prochaine zone »). À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le
-- TEST. NON LANCÉ à l'écriture de ce fichier.
--
-- Crée le billboard modèle `BB_TreadmillGoal` dans ReplicatedStorage/Assets/UI (contrat : un BillboardGui par nom, copié par le
-- code d'Ironix sur le tapis du joueur ; jamais posé dans le Workspace). Maquette Figma « Steal a Shop — UI », page Actuel,
-- section « UI-013 » (BB_TreadmillGoal : en cours / toutes les zones ouvertes).
--
-- Deux phases rejouables, par la constante STYLED :
--   STYLED = false : version GRISE, les bons noms et la bonne hiérarchie, aucun style (rectangles gris, texte par défaut).
--   STYLED = true  : habillage (fond noir bleuté, bandeau bleu en relief, gros mot en dégradé, barre verte, Luckiest Guy
--                    pour le titre, Montserrat Black (GothamBlack) pour le reste), SANS changer un seul nom.
-- Le script détruit puis recrée BB_TreadmillGoal à chaque lancement (sauvegarde de l'ancien s'il existe).
--
-- Noms lus par le code (contrat proposé ; l'écran d'Ironix écrit seulement Text, Size.X.Scale de Fill et Visible) :
--   BB_TreadmillGoal (BillboardGui, 260 × 114 px, MaxDistance 60, AlwaysOnTop false)
--     BandNext  (Frame)    bandeau bleu « prochaine zone » ; visible quand une zone reste à ouvrir
--     BandOpen  (Frame)    bandeau or « tout est ouvert » ; caché par défaut
--     Title     (TextLabel) « NEXT ZONE » ou « ALL ZONES OPEN »
--     ZoneBadge (Frame)    pastille avec le numéro de la zone visée (facultative) ; ZoneBadge.Number (TextLabel)
--     Panel     (Frame)
--       ZoneName  (TextLabel)  nom de la zone visée (Zones[n].Theme en capitales)
--       SpeedIcon (ImageLabel) icône Speed, jamais écrite
--       Goal      (TextLabel)  « 3K SPEED » ; tout ouvert : « NEW ZONE »
--       Progress  (Frame)      piste de la barre
--         Fill      (Frame)    Size = {ratio, 0},{1, 0} avec ratio = vitesse du joueur / vitesse requise, entre 0 et 1
--         Label     (TextLabel) « 1.2K / 3K »
--       Hint      (TextLabel)  tout ouvert seulement : « IN 2d 04h » (compte à rebours de la prochaine zone) ou « SOON » ; caché sinon
--
-- DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait. Aucun script laissé dans l'UI.

local DRY_RUN = true
local STYLED = true

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local NAME = "BB_TreadmillGoal"
local BACKUP_TAG = "UI_tapis_objectif_avant"

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

assert(RunService:IsEdit(), "ui013_tapis_objectif : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui013_tapis_objectif : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local assets = ReplicatedStorage:FindFirstChild("Assets")
local uiFolder = assets and assets:FindFirstChild("UI")
assert(uiFolder, "ui013_tapis_objectif : ReplicatedStorage/Assets/UI introuvable.")

-- Icône Speed : le Decal de Assets/Icons (nom donné par la page « _Icônes importées » de Figma), vide s'il n'existe pas.
local function decalImage(decalName)
	local icons = assets:FindFirstChild("Icons")
	local decal = icons and icons:FindFirstChild(decalName)
	if decal and decal:IsA("Decal") then
		return decal.Texture
	end
	warn(`[UI-013] Decal {decalName} introuvable dans Assets/Icons : image laissée vide.`)
	return ""
end

local existing = uiFolder:FindFirstChild(NAME)
print(`[UI-013] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; phase {if STYLED then "habillée" else "grise"} ; {if existing then "BB_TreadmillGoal existe (sera sauvegardé puis recréé)" else "BB_TreadmillGoal à créer"}`)
if DRY_RUN then
	return
end

if existing then
	local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = ServerStorage
	local copy = existing:Clone()
	copy.Name = `{os.date("!%Y-%m-%d")}_{BACKUP_TAG}`
	local old = backups:FindFirstChild(copy.Name)
	if old then
		old:Destroy() -- une seule sauvegarde par jour : la première reste utile, mais on ne garde pas de doublon de même nom
	end
	copy.Parent = backups
	existing:Destroy()
end

-- Aides de construction ---------------------------------------------------------------------------------------------
local function make(className, name, parent, props)
	local inst = Instance.new(className)
	inst.Name = name
	for key, value in props or {} do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end

local function frame(name, parent, pos, size, color)
	return make("Frame", name, parent, {
		Position = pos,
		Size = size,
		BackgroundColor3 = color or Color3.fromRGB(160, 160, 160),
		BorderSizePixel = 0,
		BackgroundTransparency = if STYLED then 0 else 0.3,
	})
end

local function label(name, parent, text, pos, size, o)
	o = o or {}
	local t = make("TextLabel", name, parent, {
		Position = pos,
		Size = size,
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = o.color or Color3.new(1, 1, 1),
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = o.z or 5,
	})
	make("UITextSizeConstraint", "UITextSizeConstraint", t, { MinTextSize = 11, MaxTextSize = o.max or 60 })
	if STYLED then
		t.Font = if o.title then Enum.Font.LuckiestGuy else Enum.Font.GothamBlack
		local stroke = make("UIStroke", "UIStroke", t, {
			Color = o.strokeColor or Color3.fromRGB(0, 0, 0),
			Thickness = o.stroke or 0.09,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			LineJoinMode = Enum.LineJoinMode.Round,
		})
		if o.gradient then
			make("UIGradient", "UIGradient", t, { Color = o.gradient, Rotation = 90 })
		end
	end
	return t
end

local function gradient(parent, top, bottom)
	if STYLED then
		make("UIGradient", "UIGradient", parent, { Color = ColorSequence.new(top, bottom), Rotation = 90 })
	end
end

local function corner(parent, scale)
	if STYLED then
		make("UICorner", "UICorner", parent, { CornerRadius = UDim.new(scale, 0) })
	end
end

local function outline(parent, thickness, color)
	if STYLED then
		make("UIStroke", "UIStroke", parent, {
			Color = color or Color3.fromRGB(0, 0, 0),
			Thickness = thickness,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
	end
end

-- Billboard (260 × 114 px comme la maquette ; Cantin pose Adornee, StudsOffset et la copie par joueur) -----------------
local bb = make("BillboardGui", NAME, uiFolder, {
	Size = UDim2.fromOffset(260, 114),
	AlwaysOnTop = false,
	MaxDistance = 60,
	LightInfluence = 0,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local W, H = 260, 114
local function px(x, y, w, h)
	return UDim2.fromScale(x / W, y / H), UDim2.fromScale(w / W, h / H)
end

-- Panneau
do
	local p, s = px(0, 22, 260, 92)
	local panel = frame("Panel", bb, p, s, Color3.fromRGB(14, 18, 28))
	panel.ZIndex = 1
	gradient(panel, Color3.fromRGB(27, 34, 51), Color3.fromRGB(10, 13, 21))
	corner(panel, 0.07)
	outline(panel, 0.04)

	local zp, zs = px(4, 14, 252, 18)
	label("ZoneName", panel, "PIRATE PORT", UDim2.fromScale(zp.X.Scale, 14 / 92), UDim2.fromScale(zs.X.Scale, 18 / 92), { max = 16, stroke = 0.1 })
	local ip = make("ImageLabel", "SpeedIcon", panel, {
		Position = UDim2.fromScale(12 / W, 30 / 92),
		Size = UDim2.fromScale(34 / W, 34 / 92),
		BackgroundTransparency = 1,
		Image = if STYLED then decalImage("UI_Icon_Speed") else "",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 5,
	})
	make("UIAspectRatioConstraint", "UIAspectRatioConstraint", ip, { AspectRatio = 1 })
	local gold = ColorSequence.new(Color3.fromRGB(255, 241, 118), Color3.fromRGB(124, 255, 26))
	label("Goal", panel, "3K SPEED", UDim2.fromScale(50 / W, 30 / 92), UDim2.fromScale(200 / W, 34 / 92), { max = 30, stroke = 0.12, gradient = gold })
	local track = frame("Progress", panel, UDim2.fromScale(14 / W, 66 / 92), UDim2.fromScale(232 / W, 20 / 92), Color3.fromRGB(5, 7, 12))
	track.ZIndex = 3
	corner(track, 0.2)
	outline(track, 0.12)
	local fill = frame("Fill", track, UDim2.fromScale(0, 0), UDim2.fromScale(0.4, 1), Color3.fromRGB(72, 255, 20))
	fill.ZIndex = 4
	gradient(fill, Color3.fromRGB(154, 255, 9), Color3.fromRGB(72, 255, 20))
	corner(fill, 0.2)
	label("Label", track, "1.2K / 3K", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), { max = 14, stroke = 0.12, z = 6 })
	local hint = label("Hint", panel, "IN 2d 04h", UDim2.fromScale(50 / W, 56 / 92), UDim2.fromScale(200 / W, 20 / 92), { max = 16, stroke = 0.1 })
	hint.Visible = false
end

-- Bandeaux en relief (dépassent du panneau de 8 px de chaque côté), puis titre et pastille
do
	local bp, bs = px(-8, 0, 276, 32)
	local bandNext = frame("BandNext", bb, bp, bs, Color3.fromRGB(98, 177, 232))
	bandNext.ZIndex = 2
	gradient(bandNext, Color3.fromRGB(165, 216, 253), Color3.fromRGB(98, 177, 232))
	corner(bandNext, 0.12)
	outline(bandNext, 0.1)
	local open = frame("BandOpen", bb, bp, bs, Color3.fromRGB(255, 194, 28))
	open.ZIndex = 2
	open.Visible = false
	gradient(open, Color3.fromRGB(255, 233, 138), Color3.fromRGB(255, 194, 28))
	corner(open, 0.12)
	outline(open, 0.1)

	label("Title", bb, "NEXT ZONE", UDim2.fromScale(0.12, 2 / H), UDim2.fromScale(0.76, 28 / H), { title = true, max = 24, stroke = 0.14, strokeColor = Color3.fromRGB(27, 27, 36), z = 6 })

	local zp, zs = px(-16, -8, 40, 44)
	local badge = frame("ZoneBadge", bb, zp, zs, Color3.fromRGB(255, 255, 255))
	badge.ZIndex = 7
	gradient(badge, Color3.fromRGB(255, 255, 255), Color3.fromRGB(201, 214, 230))
	corner(badge, 0.5) -- V0 : pastille ronde (la maquette montre un hexagone ; une image d'hexagone pourra la remplacer)
	outline(badge, 0.08)
	label("Number", badge, "2", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), { title = true, max = 26, stroke = 0, color = Color3.fromRGB(27, 27, 36), z = 8 })
end

print(`[UI-013] {NAME} créé dans ReplicatedStorage/Assets/UI ({if STYLED then "habillé" else "gris"}).`)

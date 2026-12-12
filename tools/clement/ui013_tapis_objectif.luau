--!nonstrict
-- ui013_tapis_objectif.luau (UI-013, demande de Clément du 12/12 : « un UI sur le tapis pour dire la valeur de speed à
-- atteindre pour aller à la prochaine zone » ; 2e retour : « pourquoi autant d'info ? » -> version épurée). À lancer en Edit
-- par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
--
-- Crée le billboard modèle `BB_TreadmillGoal` dans ReplicatedStorage/Assets/UI (un BillboardGui par nom, copié par le code
-- d'Ironix sur le tapis du joueur ; jamais posé dans le Workspace). Maquette Figma « Steal a Shop — UI », page Actuel, section
-- « UI-013 » : variante A (bandeau) et variante B (sans bandeau), chacune « en cours » / « toutes les zones ouvertes ».
-- Une seule chose à lire : la vitesse à atteindre, en gros. Pas de nom de zone, pas de chaussure, pas de badge, pas de texte
-- dans la barre.
--
-- Constantes :
--   VARIANT = "A" ou "B" (celle que Clément choisit ; la B n'a ni BandNext ni BandOpen).
--   STYLED  = false : version GRISE, les bons noms, aucun style ; true : habillage, SANS changer un nom.
--   DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait.
-- Le script détruit puis recrée BB_TreadmillGoal à chaque lancement (sauvegarde de l'ancien s'il existe). Rejouable.
--
-- Noms lus par le code (l'écran d'Ironix écrit seulement Text, Size de Fill et Visible) :
--   BB_TreadmillGoal (BillboardGui, 240 × 98 px (A) ou 240 × 92 px (B), MaxDistance 60, AlwaysOnTop false)
--     BandNext (Frame, variante A seulement) bandeau bleu ; visible quand une zone reste à ouvrir
--     BandOpen (Frame, variante A seulement) bandeau or ; caché par défaut, visible quand tout est ouvert
--     Title    (TextLabel) « NEXT ZONE » ou « ALL ZONES OPEN »
--     Panel    (Frame)
--       Goal     (TextLabel) « 3K SPEED » ; tout ouvert : « NEW ZONE »
--       Progress (Frame)     piste de la barre (sans texte) ; caché quand tout est ouvert
--         Fill     (Frame)     Size = {ratio, 0},{1, 0}, ratio = vitesse du joueur / vitesse requise, entre 0 et 1
--       Hint     (TextLabel) caché par défaut ; tout ouvert : « IN 2d 04h » (compte à rebours) ou « SOON »
-- Aucun script laissé dans l'UI.

local DRY_RUN = true
local VARIANT = "A"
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
assert(VARIANT == "A" or VARIANT == "B", "ui013_tapis_objectif : VARIANT doit valoir \"A\" ou \"B\".")

local assets = ReplicatedStorage:FindFirstChild("Assets")
local uiFolder = assets and assets:FindFirstChild("UI")
assert(uiFolder, "ui013_tapis_objectif : ReplicatedStorage/Assets/UI introuvable.")

local existing = uiFolder:FindFirstChild(NAME)
print(`[UI-013] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; variante {VARIANT} ; phase {if STYLED then "habillée" else "grise"} ; {if existing then "BB_TreadmillGoal existe (sauvegardé puis recréé)" else "BB_TreadmillGoal à créer"}`)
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
		old:Destroy()
	end
	copy.Parent = backups
	existing:Destroy()
end

-- Aides ---------------------------------------------------------------------------------------------------------------
local function make(className, name, parent, props)
	local inst = Instance.new(className)
	inst.Name = name
	for key, value in props or {} do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end

local function frame(name, parent, pos, size, color, z)
	return make("Frame", name, parent, {
		Position = pos,
		Size = size,
		BackgroundColor3 = color or Color3.fromRGB(160, 160, 160),
		BorderSizePixel = 0,
		BackgroundTransparency = if STYLED then 0 else 0.3,
		ZIndex = z or 1,
	})
end

local function look(parent, o)
	if not STYLED then
		return
	end
	if o.corner then
		make("UICorner", "UICorner", parent, { CornerRadius = UDim.new(o.corner, 0) })
	end
	if o.top then
		make("UIGradient", "UIGradient", parent, { Color = ColorSequence.new(o.top, o.bottom), Rotation = 90 })
	end
	if o.stroke then
		make("UIStroke", "UIStroke", parent, {
			Color = o.strokeColor or Color3.fromRGB(0, 0, 0),
			Thickness = o.stroke,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
	end
end

local function label(name, parent, text, pos, size, o)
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
	make("UITextSizeConstraint", "UITextSizeConstraint", t, { MinTextSize = 11, MaxTextSize = o.max })
	if STYLED then
		t.Font = if o.title then Enum.Font.LuckiestGuy else Enum.Font.GothamBlack
		make("UIStroke", "UIStroke", t, {
			Color = o.strokeColor or Color3.fromRGB(0, 0, 0),
			Thickness = o.stroke,
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			LineJoinMode = Enum.LineJoinMode.Round,
		})
		if o.top then
			make("UIGradient", "UIGradient", t, { Color = ColorSequence.new(o.top, o.bottom), Rotation = 90 })
		end
	end
	return t
end

-- Billboard : mêmes proportions que la maquette (240 × 98 ou 240 × 92 px) ------------------------------------------------
local W = 240
local H = if VARIANT == "A" then 98 else 92
local bb = make("BillboardGui", NAME, uiFolder, {
	Size = UDim2.fromOffset(W, H),
	AlwaysOnTop = false,
	MaxDistance = 60,
	LightInfluence = 0,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local function at(x, y, w, h, parentW, parentH)
	return UDim2.fromScale(x / parentW, y / parentH), UDim2.fromScale(w / parentW, h / parentH)
end

local LIME_TOP, LIME_BOTTOM = Color3.fromRGB(255, 241, 118), Color3.fromRGB(124, 255, 26)
local panelY = if VARIANT == "A" then 22 else 0
local panelH = H - panelY
local panelPos, panelSize = at(0, panelY, W, panelH, W, H)
local panel = frame("Panel", bb, panelPos, panelSize, Color3.fromRGB(14, 18, 28), 1)
look(panel, { corner = 0.08, top = if VARIANT == "A" then Color3.fromRGB(27, 34, 51) else Color3.fromRGB(34, 43, 64), bottom = Color3.fromRGB(10, 13, 21), stroke = 0.04 })

if VARIANT == "A" then
	local bp, bs = at(-6, 0, 252, 32, W, H)
	local bandNext = frame("BandNext", bb, bp, bs, Color3.fromRGB(98, 177, 232), 2)
	look(bandNext, { corner = 0.12, top = Color3.fromRGB(165, 216, 253), bottom = Color3.fromRGB(98, 177, 232), stroke = 0.09 })
	local bandOpen = frame("BandOpen", bb, bp, bs, Color3.fromRGB(255, 194, 28), 2)
	bandOpen.Visible = false
	look(bandOpen, { corner = 0.12, top = Color3.fromRGB(255, 233, 138), bottom = Color3.fromRGB(255, 194, 28), stroke = 0.09 })
	local tp, ts = at(-6, 2, 252, 28, W, H)
	label("Title", bb, "NEXT ZONE", tp, ts, { title = true, max = 24, stroke = 0.14, strokeColor = Color3.fromRGB(27, 27, 36), z = 6 })
	local gp, gs = at(6, 12, 228, 36, W, panelH)
	label("Goal", panel, "3K SPEED", gp, gs, { max = 34, stroke = 0.12, top = LIME_TOP, bottom = LIME_BOTTOM, z = 5 })
else
	local tp, ts = at(4, 6, 232, 18, W, H)
	label("Title", bb, "NEXT ZONE", tp, ts, { max = 16, stroke = 0.14, color = Color3.fromRGB(165, 216, 253), z = 6 })
	local gp, gs = at(4, 22, 232, 42, W, panelH)
	label("Goal", panel, "3K SPEED", gp, gs, { max = 42, stroke = 0.13, top = LIME_TOP, bottom = LIME_BOTTOM, z = 5 })
end

-- Barre de progression, sans texte
local barY = if VARIANT == "A" then 52 else 68
-- Variante A : le panneau commence à y = 22, la barre est à y = 52 dans le panneau (74 sur 98) ; variante B : y = 68.
local trackPos, trackSize = at(14, barY, 212, 14, W, panelH)
local track = frame("Progress", panel, trackPos, trackSize, Color3.fromRGB(5, 7, 12), 3)
look(track, { corner = 0.25, stroke = 0.2 })
local fill = frame("Fill", track, UDim2.fromScale(0, 0), UDim2.fromScale(0.4, 1), Color3.fromRGB(72, 255, 20), 4)
look(fill, { corner = 0.25, top = Color3.fromRGB(154, 255, 9), bottom = Color3.fromRGB(72, 255, 20) })

-- Indice (tout ouvert seulement)
local hp, hs = at(6, barY - 2, 228, 18, W, panelH)
local hint = label("Hint", panel, "IN 2d 04h", hp, hs, { max = 16, stroke = 0.12, z = 5 })
hint.Visible = false

print(`[UI-013] {NAME} créé dans ReplicatedStorage/Assets/UI (variante {VARIANT}, {if STYLED then "habillé" else "gris"}).`)

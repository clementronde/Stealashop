--!nonstrict
-- ui022_barres_style_pv.luau (UI-022, demande de Clément du 13/12 : « Tu le copies, et pour les vitres des joueurs et NPC, et pour
-- les barres de progression, quelles qu'elles soient »). À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le
-- TEST. NON LANCÉ à l'écriture de ce fichier. Recette complète : StealAShop-Art/_Vault/UI/Barres_style_PV.md. Maquette Figma :
-- « Steal a Shop — UI », page Actuel, section « UI-022 (13/12) » (v1) et section « UI-022 v2 (passe 2, 13/12) » (v2, critique
-- ChatGPT du 13/12 triée). V2 appliquée ici : texte plus lisible (TEXT_BOX_H 0,86, la maquette met la police à 72 % de la hauteur
-- du remplissage, contre 50 à 69 % en v1 ; contour 0,09 inchangé ; 11 px au moins). Le Rebirth passe en « x / y » d'argent (texte
-- écrit par le code, voir la liaison). Coups rapprochés : le code fusionne les flashs blancs et ne fait trembler que Bar (jamais
-- Label). Le vert lime reste partout (règle de Clément) : la couleur selon les PV est une question pour Clément, pas dans ce script.
--
-- V3 (13/12, PV de la vitre beaucoup plus visibles ; maquette Figma, section « UI-022 v3 (13/12) », planche
-- Captures/2026-12-13_UI022_v3/planche_UI022_v3.png) : le remplissage passe au dégradé lime en 6 points (cassure à 40 %) et le reflet
-- FillGloss devient une bande DROITE de 16 % de la hauteur, #F3FFD0, de 34 % à 0 % d'opacité (UIGradient de transparence), collée à la
-- part verte (elle est enfant de Fill : elle suit le vert et disparaît avec lui). Mêmes noms, mêmes tailles de billboard. Le placement
-- au point d'impact, l'apparition à moins de 10 studs, le -1 et les fissures sont du code (texte de liaison de UI-022 v3).
--
-- V4 (13/12 soir, « très cool, le style est joli » ; maquette Figma, section « UI-022 v4 (13/12 soir) », planche
-- Captures/2026-12-13_UI022_v4/planche_UI022_v4.png) : le STYLE ne change pas. La barre de la vitre (BB_WindowHP et BB_GlassHealth) est
-- posée SUR la vitre, à hauteur de frappe, et suit le joueur : le billboard reçoit des attributs de distance (DIST_ATTRS, valeurs à
-- tester par Cantin, lus par le code, aucun nom du contrat ne change). Le texte « x/y HP » passe au contour fort (GLASS_TEXT_STROKE 0,13,
-- jointure arrondie) et reste au-dessus de la part perdue blanche (ZIndex du Label au-dessus de Fill et Flash). Le « -1 », les fissures,
-- la distance et le placement sont du code (texte de liaison de UI-022 v4).
--
-- Une seule recette (style « barre de PV » de Clément) : COINS DROITS (aucun UICorner), piste bleu nuit #10152E un peu transparente,
-- bord sombre fin #05070F (jointure Miter), remplissage vert lime en dégradé (#C6FF4F > #7DE81A > #55C410, plus clair en haut) + reflet
-- FillGloss, texte « x/y » blanc GothamBlack à contour sombre #05070F en jointure ARRONDIE, centré sur toute la barre, sans tenons.
-- Comportement gardé (planche du 30/11) : la part perdue (Flash) flashe en blanc 0,2 s et la barre tremble de 3 px : c'est le code
-- (Config/Shatter.GlassHealth, WindowController) qui le joue, sur BB_GlassHealth seulement.
--
-- Ce que le script touche, SANS changer aucun nom du contrat ni aucune taille de billboard (Size, StudsOffset, SizeOffset) :
--   1. BB_WindowHP, BB_TruckHP, BB_FortuneHP (si présent) : le texte passe de « au-dessus » à « au centre de la barre » (UIListLayout
--      retiré ; Label et Bar restent enfants directs du billboard, mêmes noms) ; barre un peu plus haute dans le même cadre.
--   2. BB_ArmoredVanHP (HPText) et BB_VanGauge (ProgressText) : piste, bord, remplissage, reflet, tenons cachés, texte.
--   3. BB_GlassHealth : CRÉÉ s'il manque (CREATE_GLASS), ou refait s'il existe : Bar, Bar.Fill, Bar.Flash, Bar.Label, attribut FillWidth 0,93.
--      Inerte tant que Features.GlassHealthBar(Dev) est éteint : le code garde BB_WindowHP. Taille et décalage à caler en capture.
--   4. UI_Rebirth CashBar ; UI_Index_v3 ZoneBar des 7 sections ; ReplicatedFirst/UI_Loading Root.Bar.
--   5. BB_AntiTheft : une barre du temps (Bar, Bar.Fill) DERRIÈRE TimeLabel, seulement si ADD_ANTITHEFT_BAR = true (elle n'existe pas
--      aujourd'hui : texte seul ; nom proposé à Cantin dans le texte de liaison de UI-022).
-- Pas touchés : UI_Rewards (la barre NEXT GIFT est déjà à cette recette, UI-015 v4), UI_HUD (dont GuardMeter, caché), UI_Notify,
-- UI_Settings (curseurs), UI_Lockpick, tout ce qui n'est pas une jauge.
--
-- DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait. Rejouable (les billboards HP portent l'attribut UI022 : la mise en
-- page n'est refaite qu'une fois ; le style, lui, est reposé à chaque passage). Sauvegarde avant écriture :
-- ServerStorage/MapBackups/<date>_UI_barres_style_pv_avant. Aucun script laissé dans l'UI.

local DRY_RUN = true
local CREATE_GLASS = true
local ADD_ANTITHEFT_BAR = false

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_NAME = "2026-12-13_UI_barres_style_pv_avant"
local MARK = "UI022"

-- recette -------------------------------------------------------------------------------------------------------------------------
local TRACK_COLOR = Color3.fromHex("#10152E")
local TRACK_TRANSPARENCY = 0.06
local STROKE_COLOR = Color3.fromHex("#05070F")
local SCREEN_STROKE_PX = 1.5 -- bord d'une barre d'écran (FixedSize)
local BILLBOARD_STROKE = 0.07 -- bord d'une barre de billboard (ScaledSize), à régler en capture
local FILL_GRADIENT = ColorSequence.new({ -- V3 : 6 points, cassure nette entre 39 % et 41 %
	ColorSequenceKeypoint.new(0, Color3.fromHex("#C6FF4F")),
	ColorSequenceKeypoint.new(0.12, Color3.fromHex("#B9FC42")),
	ColorSequenceKeypoint.new(0.39, Color3.fromHex("#A3F632")),
	ColorSequenceKeypoint.new(0.41, Color3.fromHex("#7DE81A")),
	ColorSequenceKeypoint.new(0.72, Color3.fromHex("#6AD715")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#55C410")),
})
local GLOSS_COLOR = Color3.fromHex("#F3FFD0") -- V3 : reflet droit, jaune-vert très pâle
local GLOSS_HEIGHT = 0.16 -- V3 : 16 % de la hauteur du remplissage (avant 42 %)
local GLOSS_TRANSPARENCY = NumberSequence.new({ -- V3 : 34 % d'opacité en haut, 0 % en bas de la bande
	NumberSequenceKeypoint.new(0, 0.66),
	NumberSequenceKeypoint.new(0.25, 0.73),
	NumberSequenceKeypoint.new(0.75, 0.87),
	NumberSequenceKeypoint.new(1, 1),
})
local TEXT_STROKE = 0.09
local GLASS_TEXT_STROKE = 0.13 -- V4 : contour fort du texte de la vitre (maquette : 3,3 px sur 21 px)
-- V4 : la barre de la vitre s'estompe avec la distance au point de vitre visé (studs) ; Cantin règle les valeurs en jeu.
local DIST_ATTRS = {
	DistFull = 8, -- au contact : taille 100 %, opacité 100 %, texte
	DistMid = 14, -- moyen : taille 70 %, opacité 75 %
	DistFar = 20, -- loin : taille 45 %, opacité 35 %, texte caché sous 55 % de taille (11 px)
	DistHide = 20, -- au-delà : cachée (fondu 0,18 s)
	ScaleMid = 0.7,
	ScaleFar = 0.45,
	AlphaMid = 0.75,
	AlphaFar = 0.35,
	LabelMinScale = 0.55,
	TutorialDistHide = 26, -- première vitre du tuto : visible de plus loin, même sans arme
	AimLiftPx = 40, -- hauteur au-dessus du point visé puis du point d'impact (px écran, avant mise à l'échelle)
	HoldPx = 12, -- on ignore les écarts d'impact sous 12 px après le premier coup
}
local TEXT_BOX_H = 0.86 -- V2 : hauteur du Label (TextScaled) en fraction de la barre ; ≈ 72 % de la hauteur de la barre en corps de police (interligne ≈ 1,2)
local MIN_SCREEN_TEXT = 11
local GLASS_FILL_WIDTH = 0.93 -- attribut FillWidth lu par WindowController (Config/Shatter.GlassHealth.FillWidthAttribute)

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

assert(RunService:IsEdit(), "ui022 : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui022 : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local lines = {}
local function say(s)
	table.insert(lines, s)
end

local assetsUI = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("UI")
assert(assetsUI, "ui022 : ReplicatedStorage/Assets/UI introuvable.")

-- outils ----------------------------------------------------------------------------------------------------------------------------
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function dropCorners(...)
	for _, inst in { ... } do
		if inst then
			for _, c in inst:GetChildren() do
				if c:IsA("UICorner") then
					c:Destroy()
				end
			end
		end
	end
end

-- piste : fond bleu nuit un peu transparent, aucun coin, bord sombre fin (jointure Miter pour garder l'angle droit)
local function styleTrack(bar, billboard)
	bar.BackgroundColor3 = TRACK_COLOR
	bar.BackgroundTransparency = TRACK_TRANSPARENCY
	bar.BorderSizePixel = 0
	dropCorners(bar)
	local stroke = bar:FindFirstChildOfClass("UIStroke") or new("UIStroke", {}, bar)
	stroke.Color = STROKE_COLOR
	stroke.Transparency = 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Outer
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	if billboard then
		stroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		stroke.Thickness = BILLBOARD_STROKE
	else
		stroke.StrokeSizingMode = Enum.StrokeSizingMode.FixedSize
		stroke.Thickness = SCREEN_STROKE_PX
	end
end

-- remplissage : dégradé lime vertical (clair en haut), aucun coin, tenons cachés, reflet FillGloss
local function styleFill(fill)
	fill.BackgroundColor3 = Color3.new(1, 1, 1)
	fill.BackgroundTransparency = 0
	fill.BorderSizePixel = 0
	dropCorners(fill)
	local gradient = fill:FindFirstChildOfClass("UIGradient") or new("UIGradient", {}, fill)
	gradient.Enabled = true
	gradient.Rotation = 90
	gradient.Offset = Vector2.zero
	gradient.Color = FILL_GRADIENT
	gradient.Transparency = NumberSequence.new(0)
	local studs = fill:FindFirstChild("Studs")
	if studs and studs:IsA("GuiObject") then
		studs.Visible = false
	end
	local gloss = fill:FindFirstChild("FillGloss") or fill:FindFirstChild("Shine")
	if gloss == nil then
		gloss = new("Frame", { Name = "FillGloss" }, fill)
	end
	dropCorners(gloss)
	gloss.AnchorPoint = Vector2.zero
	gloss.Position = UDim2.fromScale(0, 0)
	gloss.Size = UDim2.fromScale(1, GLOSS_HEIGHT)
	gloss.BackgroundColor3 = GLOSS_COLOR
	gloss.BackgroundTransparency = 0 -- la transparence vient du UIGradient ci-dessous (V3)
	gloss.BorderSizePixel = 0
	gloss.ZIndex = fill.ZIndex
	local glossGradient = gloss:FindFirstChildOfClass("UIGradient") or new("UIGradient", {}, gloss)
	glossGradient.Rotation = 90
	glossGradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
	glossGradient.Transparency = GLOSS_TRANSPARENCY
end

-- texte : GothamBlack blanc, contour sombre en jointure ARRONDIE, TextScaled + TextWrapped ; center = centré sur toute la barre
local function styleText(label, center, screen, strokeThickness)
	label.Font = Enum.Font.GothamBlack
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextScaled = true
	label.TextWrapped = true
	label.TextStrokeTransparency = 1
	label.BackgroundTransparency = 1
	if center then
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextYAlignment = Enum.TextYAlignment.Center
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.fromScale(0.5, 0.5)
		label.Size = UDim2.fromScale(0.94, TEXT_BOX_H)
	end
	local stroke = label:FindFirstChildOfClass("UIStroke") or new("UIStroke", {}, label)
	stroke.Color = STROKE_COLOR
	stroke.Transparency = 0
	stroke.Thickness = strokeThickness or TEXT_STROKE
	stroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	if screen and not label:FindFirstChildOfClass("UITextSizeConstraint") then
		new("UITextSizeConstraint", { MinTextSize = MIN_SCREEN_TEXT }, label)
	end
end

-- sauvegarde ----------------------------------------------------------------------------------------------------------------------
local backupFolder = nil
local function backup(inst)
	if DRY_RUN or inst == nil then
		return
	end
	if backupFolder == nil then
		local mb = ServerStorage:FindFirstChild("MapBackups") or new("Folder", { Name = "MapBackups" }, ServerStorage)
		backupFolder = mb:FindFirstChild(BACKUP_NAME)
		if backupFolder == nil then
			backupFolder = new("Folder", { Name = BACKUP_NAME }, mb)
		end
	end
	if backupFolder:FindFirstChild(inst.Name) == nil then
		local clone = inst:Clone()
		clone.Parent = backupFolder
	end
end

local recording = nil
if not DRY_RUN then
	recording = ChangeHistoryService:TryBeginRecording("UI-022 barres style PV")
end

local done, skipped = 0, 0

-- 1. billboards HP « Label au-dessus » : BB_WindowHP, BB_TruckHP, BB_FortuneHP -----------------------------------------------------------
for _, name in { "BB_WindowHP", "BB_TruckHP", "BB_FortuneHP" } do
	local bb = assetsUI:FindFirstChild(name)
	if bb == nil then
		say(`{name} : absent, ignoré`)
		continue
	end
	local label, bar = bb:FindFirstChild("Label"), bb:FindFirstChild("Bar")
	local fill = bar and bar:FindFirstChild("Fill")
	if not (bb:IsA("BillboardGui") and label and label:IsA("TextLabel") and bar and bar:IsA("Frame") and fill and fill:IsA("Frame")) then
		say(`ARRET {name} : Label, Bar ou Bar.Fill manquant, rien changé`)
		skipped += 1
		continue
	end
	local firstTime = bb:GetAttribute(MARK) ~= true
	say(`{name} : piste, bord, remplissage lime, reflet, texte au centre de la barre{if firstTime then " (UIListLayout retiré, barre plus haute dans le même cadre)" else " (mise en page déjà faite, style reposé)"}`)
	if DRY_RUN then
		done += 1
		continue
	end
	backup(bb)
	if firstTime then
		local hL, hB = label.Size.Y.Scale, bar.Size.Y.Scale
		local bottom = math.min(hL + hB, 1) -- bas de l'ancienne barre dans le cadre
		local barH = math.min(hB + hL * 0.6, bottom)
		local layout = bb:FindFirstChildOfClass("UIListLayout")
		if layout then
			layout:Destroy()
		end
		bar.AnchorPoint = Vector2.new(0.5, 1)
		bar.Position = UDim2.fromScale(0.5, bottom)
		bar.Size = UDim2.fromScale(bar.Size.X.Scale, barH)
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.fromScale(0.5, bottom - barH / 2)
		label.Size = UDim2.fromScale(bar.Size.X.Scale * 0.94, barH * TEXT_BOX_H)
		bb:SetAttribute(MARK, true)
	end
	styleTrack(bar, true)
	styleFill(fill)
	local glass = (name == "BB_WindowHP")
	styleText(label, false, false, if glass then GLASS_TEXT_STROKE else nil)
	if glass then
		for attr, value in DIST_ATTRS do
			bb:SetAttribute(attr, value) -- V4 : lus par le code (distance, fondu, taille)
		end
	end
	label.ZIndex = fill.ZIndex + 3
	done += 1
end

-- 2. fourgon : BB_ArmoredVanHP (HPText) et BB_VanGauge (ProgressText), le texte est déjà dans la barre -------------------------------------
for name, textName in { BB_ArmoredVanHP = "HPText", BB_VanGauge = "ProgressText" } do
	local bb = assetsUI:FindFirstChild(name)
	local bar = bb and bb:FindFirstChild("Bar")
	local fill = bar and bar:FindFirstChild("Fill")
	local text = bar and bar:FindFirstChild(textName)
	if not (bar and fill and text and text:IsA("TextLabel")) then
		say(`ARRET {name} : Bar, Bar.Fill ou Bar.{textName} manquant, rien changé`)
		skipped += 1
		continue
	end
	say(`{name} : piste, bord, remplissage lime (l'orange disparaît), tenons cachés, reflet, {textName} centré`)
	if DRY_RUN then
		done += 1
		continue
	end
	backup(bb)
	styleTrack(bar, true)
	styleFill(fill)
	local studs = bar:FindFirstChild("Studs")
	if studs and studs:IsA("GuiObject") then
		studs.Visible = false
	end
	dropCorners(bb:FindFirstChild("BarShadow"))
	styleText(text, true, false)
	done += 1
end

-- 3. BB_GlassHealth : PV de la porte des boutiques de joueurs, avec Flash ------------------------------------------------------------------
if CREATE_GLASS then
	local existed = assetsUI:FindFirstChild("BB_GlassHealth")
	say(`BB_GlassHealth : {if existed then "refait (l'ancien est sauvegardé)" else "créé (absent du DEV)"} ; Size 16 x 2 studs, centré sur le point, à caler en capture ; inerte tant que Features.GlassHealthBar(Dev) est éteint`)
	if DRY_RUN then
		done += 1
	else
		if existed then
			backup(existed)
			existed:Destroy()
		end
		local bb = new("BillboardGui", {
			Name = "BB_GlassHealth",
			Size = UDim2.new(16, 0, 2, 0), -- studs : la porte d'une boutique de joueur fait 18 x 10,5 ; le code ne met pas cette barre à l'échelle
			StudsOffset = Vector3.zero,
			AlwaysOnTop = true,
			LightInfluence = 0,
			MaxDistance = 80,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Global,
		}, assetsUI)
		bb:SetAttribute("FillWidth", GLASS_FILL_WIDTH)
		local inset = (1 - GLASS_FILL_WIDTH) / 2
		local bar = new("Frame", { Name = "Bar", Size = UDim2.fromScale(1, 1), ZIndex = 1 }, bb)
		local fill = new("Frame", {
			Name = "Fill",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(inset, 0.5),
			Size = UDim2.fromScale(GLASS_FILL_WIDTH, 0.72), -- le code règle la largeur de 0 à FillWidth
			ZIndex = 3,
		}, bar)
		new("Frame", {
			Name = "Flash",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(inset, 0.5),
			Size = UDim2.fromScale(0, 0.72), -- la part perdue, écrite par le code
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 4,
		}, bar)
		local label = new("TextLabel", {
			Name = "Label",
			Text = "10/10 HP", -- écrit par le code
			ZIndex = 6,
		}, bar)
		styleTrack(bar, true)
		styleFill(fill)
		styleText(label, true, false, GLASS_TEXT_STROKE)
		for attr, value in DIST_ATTRS do
			bb:SetAttribute(attr, value)
		end
		done += 1
	end
end

-- 4a. UI_Rebirth : CashBar -------------------------------------------------------------------------------------------------------------
local rebirth = StarterGui:FindFirstChild("UI_Rebirth")
local cashBar = rebirth and rebirth:FindFirstChild("CashBar", true)
if cashBar and cashBar:FindFirstChild("Fill") then
	say("UI_Rebirth CashBar : piste, bord, remplissage lime, reflet, CashLabel centré (V2 : le code écrit « x / y » d'argent à la place de « 50% », voir la liaison)")
	if not DRY_RUN then
		backup(rebirth)
		styleTrack(cashBar, false)
		styleFill(cashBar.Fill)
		local text = cashBar:FindFirstChild("CashLabel")
		if text and text:IsA("TextLabel") then
			styleText(text, true, true)
			text.ZIndex = cashBar.Fill.ZIndex + 3
		end
	end
	done += 1
else
	say("ARRET UI_Rebirth : CashBar ou CashBar.Fill introuvable, rien changé")
	skipped += 1
end

-- 4b. UI_Index_v3 : les 7 ZoneBar (texte, icône et tailles inchangés : seuls piste, bord, remplissage et police) --------------------------------
local index = StarterGui:FindFirstChild("UI_Index_v3")
if index then
	local count = 0
	for _, d in index:GetDescendants() do
		if d.Name == "ZoneBar" and d:IsA("Frame") and d:FindFirstChild("Fill") then
			count += 1
			if not DRY_RUN then
				if count == 1 then
					backup(index)
				end
				styleTrack(d, false)
				styleFill(d.Fill)
				for _, textName in { "ZoneCount", "ZoneTitle" } do
					local text = d:FindFirstChild(textName)
					if text and text:IsA("TextLabel") then
						styleText(text, false, true)
					end
				end
			end
		end
	end
	say(`UI_Index_v3 : {count} ZoneBar (piste, bord, remplissage lime, tenons cachés, police des textes)`)
	done += count
else
	say("ARRET UI_Index_v3 introuvable")
	skipped += 1
end

-- 4c. UI_Loading (ReplicatedFirst) : Root.Bar ----------------------------------------------------------------------------------------------
local loading = ReplicatedFirst:FindFirstChild("UI_Loading")
local loadBar = loading and loading:FindFirstChild("Root") and loading.Root:FindFirstChild("Bar")
if loadBar and loadBar:FindFirstChild("Fill") then
	say("UI_Loading Root.Bar : piste, bord, remplissage lime (le jaune disparaît), reflet, Percent au centre")
	if not DRY_RUN then
		backup(loading)
		styleTrack(loadBar, false)
		styleFill(loadBar.Fill)
		local text = loadBar:FindFirstChild("Percent")
		if text and text:IsA("TextLabel") then
			styleText(text, true, true)
		end
	end
	done += 1
else
	say("ARRET UI_Loading : Root.Bar ou Root.Bar.Fill introuvable, rien changé")
	skipped += 1
end

-- 5. BB_AntiTheft : barre du temps derrière TimeLabel (facultatif, nom à faire brancher par Cantin) ---------------------------------------------
if ADD_ANTITHEFT_BAR then
	local bb = assetsUI:FindFirstChild("BB_AntiTheft")
	local time = bb and bb:FindFirstChild("TimeLabel")
	if bb and time and time:IsA("TextLabel") then
		say("BB_AntiTheft : Bar et Bar.Fill posées derrière TimeLabel (même cadre) ; à brancher par Cantin : Fill.Size = temps restant / temps total")
		if not DRY_RUN then
			backup(bb)
			local old = bb:FindFirstChild("Bar")
			if old then
				old:Destroy()
			end
			local bar = new("Frame", {
				Name = "Bar",
				AnchorPoint = time.AnchorPoint,
				Position = time.Position,
				Size = time.Size,
				ZIndex = math.max(time.ZIndex - 3, 1),
			}, bb)
			local fill = new("Frame", { Name = "Fill", Size = UDim2.fromScale(1, 1), ZIndex = bar.ZIndex + 1 }, bar)
			styleTrack(bar, true)
			styleFill(fill)
			styleText(time, false, false)
			time.ZIndex = bar.ZIndex + 4
		end
		done += 1
	else
		say("ARRET BB_AntiTheft ou TimeLabel introuvable, rien posé")
		skipped += 1
	end
else
	say("BB_AntiTheft : pas de barre posée (ADD_ANTITHEFT_BAR = false) ; texte seul comme aujourd'hui")
end

say("UI_Rewards (NEXT GIFT), UI_HUD (GuardMeter caché), UI_Notify, UI_Settings, UI_Lockpick : volontairement non touchés (voir la fiche Barres_style_PV).")

if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end

say(`{if DRY_RUN then "[DRY_RUN] " else ""}UI-022 : {done} barre(s) {if DRY_RUN then "à traiter" else "traitée(s)"}, {skipped} arrêt(s).`)
local text = table.concat(lines, "\n")
print(text)
return text

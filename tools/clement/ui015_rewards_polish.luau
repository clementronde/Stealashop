--!nonstrict
-- ui015_rewards_polish.luau (UI-015, demande de Clément du 12/12 : « Revoir point exclamation vraiment le designer + polish les
-- free reward car sunburst mettre fondu opacité au bout puis donner plus envie de rester longtemps et mettre les bonnes couleurs et
-- les bons objet : 1 heure mettre un objet a 140M/S retirer bouton claimed »).
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
-- Maquette Figma « Steal a Shop — UI », page Actuel, section « UI-015 » (téléphone, PC, détails).
--
-- Ce que fait le script (UI_Rewards seulement ; DailyPage (sauf la taille de DailyClaimButton, bloc v6), DailyTab, l'en-tête, la croix et les noms du contrat ne changent pas) :
--   1. PlaytimePage : remet en page List (rapport de la maquette), cases Preview_1 à Preview_7 : couleur par type de récompense
--      (liasse verte, colis de zone orange, boost ×2 turquoise, colis Rare bleu, objet de 1 h doré), icône de la grande case =
--      l'objet de JACKPOT_ITEM_ID (Decal ICON_<ItemId> de Assets/Icons), textes réduits à 11 px au moins (UITextSizeConstraint),
--      Studs des cases cachés (pas de tenons).
--   2. Soleil : un fondu aux 4 bords (FadeTop, FadeBottom, FadeLeft, FadeRight : Frames à UIGradient de transparence, dans
--      RaysClip) sur chaque case ; RaysClip est ajouté aux cases qui n'en avaient pas (copie de celui de Preview_4).
--      Le soleil tourne toujours (FigmaSpin du plugin) et n'est pas touché.
--   3. Plus de bouton CLAIMED : Claimed.Content.ClaimedLabel caché (la coche suffit) et Claimed.TimerMask recouvre Timer, où le code
--      écrit encore « CLAIMED » (RewardsController.paintRows) ; la vraie réponse est que le code cache Timer à ce moment (L-788).
--   4. Grande case : l'objet se balance doucement (attribut Idle = Wiggle de UiAttrFx sur Preview_7.Icon, rien à coder).
--   5. ClaimButton de chaque case : bandeau vert (Lip, Face, Shade, ClaimLabel replacés en bas de la case) + ReadyOutline (liseré
--      doré). Le bouton reste le bouton validé de la page : seule la place change. Toute la case se touche (≥ 44 px).
--   6. Pastille « ! » (TabAlert de chaque onglet, GiftTab compris s'il existe) : disque en dégradé rouge, anneau blanc, reflet,
--      barre et point dessinés (Ring, Gloss, Bar, Dot) ; AlertLabel (le « ! » de police) caché. Pulse et UIStroke ne bougent pas.
--   7. Barre de progression vers la prochaine case (PlaytimePage.Progress : NextLabel, Track, Track.Fill) : créée, CACHÉE tant que
--      SHOW_PROGRESS = false ; à passer à true quand Cantin l'aura branchée (texte de liaison de UI-015).
--   8. v4 (13/12) : tous les contours de texte (UIStroke des TextLabel de la fenêtre) en jointure ARRONDIE (LineJoinMode = Round, plus de
--      pointes) ; barre NEXT GIFT à coins DROITS façon barre de PV (UI-022) : fond bleu nuit, bord sombre fin, remplissage vert lime
--      plus clair en haut (UIGradient vertical) + reflet (FillGloss) ; objet de 1 h SANS contour, comme en 3D (Icon : aucun UIStroke,
--      et l'image ICON_<ItemId> sans bord ; en jeu le code peut y poser le vrai modèle en ViewportFrame, L-854).
--   9. v5 (13/12, critique ChatGPT retenue) : (a) CLAIM des cases ≥ 44 px réels : cases de 86 × 100 (maquette 844 × 390, avant 86 × 86),
--      bandeau CLAIM de 80 × 47 (avant 74 × 16), « Zone box » sur UNE ligne au-dessus ; la fenêtre passe de 483 × 296 à 483 × 316
--      (Window.Size.Y 0,9036 → 0,9099 de Root ; Header, onglets et pages suivent ; DailyPage s'étire de 8 % en hauteur, à revoir) ;
--      (b) NextLabel : « GIFT READY! » (vert) dès qu'une case est prête, à la place de « NEXT GIFT IN m:ss » (le code écrit le
--      texte : RewardsController.paintRows ; la couleur est celle du texte vert de la page du cadeau, FILL_READY ci-dessous).
-- Le cadeau (GiftTab, GiftPage) reste fait par ui013_cadeau_groupe.luau : à lancer AVANT celui-ci pour que la pastille de GiftTab
-- soit aussi redessinée (sinon la relancer après).
--
-- DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait. Rejouable (détruit puis recrée ce qu'il ajoute).
-- Aucun script laissé dans l'UI.

local DRY_RUN = true
local SHOW_PROGRESS = false
local JACKPOT_ITEM_ID = "Z6_DiamantGeant" -- PLACEHOLDER (Légendaire, zone 6) : à remplacer par l'ItemId à ≈ 140M/s choisi par Cantin (L-788)

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local SCREEN = "UI_Rewards"
local MIN_TEXT = 11

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui015_rewards_polish : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui015_rewards_polish : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local gui = StarterGui:FindFirstChild(SCREEN)
assert(gui and gui:IsA("ScreenGui"), `ui015_rewards_polish : {SCREEN} introuvable dans StarterGui.`)
local root = gui:FindFirstChild("Root")
local window = root and root:FindFirstChild("Window")
local tabs = root and root:FindFirstChild("Tabs")
local page = window and window:FindFirstChild("PlaytimePage")
local list = page and page:FindFirstChild("List")
assert(window and tabs and page and list, "ui015_rewards_polish : Root.Window, Root.Tabs, PlaytimePage ou List introuvable.")
local hint = page:FindFirstChild("PlaytimeHint")

-- Type de récompense de chaque case, d'après Config/Rewards.PlaytimeV2 (5 et 10 min liasse, 15 min colis de zone, 20 min boost
-- ×2, 30 min liasse, 45 min colis Rare, 60 min objet). Si Cantin change l'ordre des paliers, changer ce tableau.
local PALETTE = {
	cash = { Color3.fromHex("#3CE06A"), Color3.fromHex("#0C8F36") },
	zone = { Color3.fromHex("#FFB23A"), Color3.fromHex("#D1520A") },
	boost = { Color3.fromHex("#32E6D6"), Color3.fromHex("#0A7E9C") },
	rare = { Color3.fromHex("#4DA3FF"), Color3.fromHex("#1A44C2") }, -- Config/Rarities Rare #2F9BFF
	jackpot = { Color3.fromHex("#FFD54A"), Color3.fromHex("#D97A00") }, -- Légendaire #FFC21A ; un objet Mythique : rouge #FF3B5C
}
local KIND_BY_RANK = { "cash", "cash", "zone", "boost", "cash", "rare", "jackpot" }

-- Mise en page v5 (la maquette : page 483 × 271,6 ; List 455 × 204, cartes 86 × 100, grande carte 179 × 204 ; avant : 251 de haut,
-- List 176, cartes 86 × 86)
local LIST_POS, LIST_SIZE = UDim2.fromScale(0.03, 0.1546), UDim2.fromScale(0.94, 0.751)
local SMALL_X = { 0, 0.2022, 0.4044 }
local SMALL_Y = { 0, 0.5098 }
local SMALL_W, SMALL_H = 0.189, 0.4902
local FILL_READY = Color3.fromHex("#B8FF6A") -- vert du texte « READY! TAP CLAIM. » de la page du cadeau (à relire dans le LAB)
local BIG_X, BIG_W = 0.6066, 0.3934

local function place(card, rank)
	if rank == 7 then
		card.Position = UDim2.fromScale(BIG_X, 0)
		card.Size = UDim2.fromScale(BIG_W, 1)
	else
		local col = (rank - 1) % 3 + 1
		local row = if rank <= 3 then 1 else 2
		card.Position = UDim2.fromScale(SMALL_X[col], SMALL_Y[row])
		card.Size = UDim2.fromScale(SMALL_W, SMALL_H)
	end
end

-- Texte : fractions de la carte (x ancré au centre)
-- v5 (13/12) : case de 100 de haut ; icône de 20, « Zone box » sur une ligne (0,365 à 0,495) au-dessus du bandeau CLAIM de 47 px
-- (0,50 à 0,97) ; les autres cases gardent deux lignes de gain possibles (0,365 à 0,625) et leur minuteur en bas.
local LAYOUT_SMALL = {
	RewardName = { pos = UDim2.fromScale(0.5, 0.025), size = UDim2.fromScale(0.92, 0.13), anchor = Vector2.new(0.5, 0), max = 24 },
	Icon = { pos = UDim2.fromScale(0.5, 0.16), size = UDim2.fromScale(0.233, 0.20), anchor = Vector2.new(0.5, 0) },
	RewardDesc = { pos = UDim2.fromScale(0.5, 0.365), size = UDim2.fromScale(0.92, 0.26), anchor = Vector2.new(0.5, 0), max = 22 },
	Timer = { pos = UDim2.fromScale(0.5, 0.905), size = UDim2.fromScale(0.67, 0.14), anchor = Vector2.new(0.5, 0.5), max = 22 },
}
local LAYOUT_BIG = {
	RewardName = { pos = UDim2.fromScale(0.5, 0.025), size = UDim2.fromScale(0.92, 0.108), anchor = Vector2.new(0.5, 0), max = 44 },
	Icon = { pos = UDim2.fromScale(0.5, 0.196), size = UDim2.fromScale(0.514, 0.451), anchor = Vector2.new(0.5, 0) },
	RewardDesc = { pos = UDim2.fromScale(0.5, 0.72), size = UDim2.fromScale(0.92, 0.157), anchor = Vector2.new(0.5, 0), max = 30 },
	Timer = { pos = UDim2.fromScale(0.5, 0.9), size = UDim2.fromScale(0.425, 0.083), anchor = Vector2.new(0.5, 0.5), max = 26 },
}
-- bandeau CLAIM (fractions de ClaimButton = toute la case)
-- v5 : petite case 80 × 47 sur 86 × 100 (47 px de maquette ≈ 44 px réels au plus petit téléphone, 667 × 317)
local CLAIM_SMALL = { pos = UDim2.fromScale(0.035, 0.50), size = UDim2.fromScale(0.93, 0.47) }
local CLAIM_BIG = { pos = UDim2.fromScale(0.165, 0.80), size = UDim2.fromScale(0.67, 0.18) }

local assets = ReplicatedStorage:FindFirstChild("Assets")
local function decalImage(decalName)
	local icons = assets and assets:FindFirstChild("Icons")
	local decal = icons and icons:FindFirstChild(decalName)
	if decal and decal:IsA("Decal") then
		return decal.Texture
	end
	warn(`[UI-015] Decal {decalName} introuvable dans Assets/Icons : icône de la grande case laissée telle quelle.`)
	return nil
end

print(`[UI-015] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; Progress {if SHOW_PROGRESS then "visible" else "caché"} ; objet de 1 h : {JACKPOT_ITEM_ID} (placeholder)`)
for rank = 1, 7 do
	local card = list:FindFirstChild("Preview_" .. rank)
	print(`[UI-015] Preview_{rank} : {if card then KIND_BY_RANK[rank] else "ABSENTE (ignorée)"}`)
end
if DRY_RUN then
	return
end

-- Sauvegarde de UI_Rewards avant (une fois par jour)
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local backupName = `{os.date("!%Y-%m-%d")}_UI_015_rewards_avant`
if not backups:FindFirstChild(backupName) then
	local copy = gui:Clone()
	copy.Name = backupName
	copy.Parent = backups
end

-- Aides ------------------------------------------------------------------------------------------------------------
local function make(className, name, parent, props)
	local inst = Instance.new(className)
	inst.Name = name
	for key, value in props or {} do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end

local function clearChild(parent, name)
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local function constrainText(label, maxSize)
	if not label or not label:IsA("TextLabel") then
		return
	end
	label.TextScaled = true
	label.TextWrapped = true
	local c = label:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
	c.MinTextSize = MIN_TEXT
	c.MaxTextSize = maxSize
	c.Parent = label
end

local function layout(inst, spec)
	if not inst then
		return
	end
	inst.AnchorPoint = spec.anchor
	inst.Position = spec.pos
	inst.Size = spec.size
	if spec.max then
		constrainText(inst, spec.max)
	end
	if spec.centerY and inst:IsA("TextLabel") then
		inst.TextYAlignment = Enum.TextYAlignment.Center
	end
end

local function fadeStrip(clip, name, pos, size, color, rotation)
	clearChild(clip, name)
	local strip = make("Frame", name, clip, {
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Position = pos,
		Size = size,
		ZIndex = 6,
	})
	make("UIGradient", "Fade", strip, {
		Rotation = rotation,
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
	})
end

local template4 = list:FindFirstChild("Preview_4")
local clipSource = template4 and template4:FindFirstChild("RaysClip")

-- 1 à 5 : les 7 cases ------------------------------------------------------------------------------------------------
list.CanvasSize = UDim2.fromScale(1, 1)
list.Position = LIST_POS
list.Size = LIST_SIZE
local pad = list:FindFirstChildOfClass("UIPadding")
if pad then
	pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 0), UDim.new(0, 0), UDim.new(0, 0), UDim.new(0, 0)
end

for rank = 1, 7 do
	local card = list:FindFirstChild("Preview_" .. rank)
	if not card then
		continue
	end
	local big = rank == 7
	local palette = PALETTE[KIND_BY_RANK[rank]]
	local lay = if big then LAYOUT_BIG else LAYOUT_SMALL
	place(card, rank)

	-- fond de la case : dégradé du type de récompense, du haut vers le bas
	local grad = card:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
	grad.Color = ColorSequence.new(palette[1], palette[2])
	grad.Rotation = 90
	grad.Parent = card
	local studs = card:FindFirstChild("Studs")
	if studs then
		studs.Visible = false
	end

	-- textes et icône
	layout(card:FindFirstChild("RewardName"), lay.RewardName)
	layout(card:FindFirstChild("RewardDesc"), lay.RewardDesc)
	layout(card:FindFirstChild("Timer"), lay.Timer)
	local icon = card:FindFirstChild("Icon")
	layout(icon, lay.Icon)
	if icon and big then
		local image = decalImage("ICON_" .. JACKPOT_ITEM_ID)
		if image then
			icon.Image = image
		end
		icon:SetAttribute("Idle", "Wiggle") -- l'objet se balance doucement (UiAttrFx)
	end

	-- soleil avec fondu au bord
	local clip = card:FindFirstChild("RaysClip")
	if not clip and clipSource then
		clip = clipSource:Clone()
		clip.Parent = card
	end
	if clip then
		clip.Position, clip.Size, clip.AnchorPoint = UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Vector2.new(0, 0)
		clip.ClipsDescendants = true
		clip.BackgroundTransparency = 1
		local corner = card:FindFirstChildOfClass("UICorner")
		if corner and not clip:FindFirstChildOfClass("UICorner") then
			corner:Clone().Parent = clip
		end
		local sun = clip:FindFirstChild("Sunburst")
		if sun then
			sun.ImageTransparency = if big then 0.5 else 0.72
		end
		local side = palette[1]:Lerp(palette[2], 0.5)
		fadeStrip(clip, "FadeTop", UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.34), palette[1], 90)
		fadeStrip(clip, "FadeBottom", UDim2.fromScale(0, 0.66), UDim2.fromScale(1, 0.34), palette[2], 270)
		fadeStrip(clip, "FadeLeft", UDim2.fromScale(0, 0), UDim2.fromScale(0.3, 1), side, 0)
		fadeStrip(clip, "FadeRight", UDim2.fromScale(0.7, 0), UDim2.fromScale(0.3, 1), side, 180)
	end

	-- ClaimButton : le bouton validé de la page, replacé en bandeau en bas (la case entière reste la zone de toucher)
	local claim = card:FindFirstChild("ClaimButton")
	if claim then
		local c = if big then CLAIM_BIG else CLAIM_SMALL
		for _, partName in { "Shade", "Lip", "Face", "ClaimLabel" } do
			local part = claim:FindFirstChild(partName)
			if part then
				part.AnchorPoint = Vector2.new(0, 0)
				part.Position = c.pos
				part.Size = c.size
			end
		end
		clearChild(claim, "ReadyOutline")
		local outline = make("Frame", "ReadyOutline", claim, {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 12,
		})
		local corner = card:FindFirstChildOfClass("UICorner")
		if corner then
			corner:Clone().Parent = outline
		end
		make("UIStroke", "Stroke", outline, {
			Color = Color3.fromHex("#FFF08A"),
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
	end

	-- Claimed : plus de mot CLAIMED, la coche suffit ; TimerMask cache le texte « CLAIMED » que le code écrit dans Timer
	local claimed = card:FindFirstChild("Claimed")
	if claimed then
		local content = claimed:FindFirstChild("Content")
		if content then
			local label = content:FindFirstChild("ClaimedLabel")
			if label then
				label.Visible = false
			end
			local list2 = content:FindFirstChildOfClass("UIListLayout")
			if list2 then
				list2.HorizontalAlignment = Enum.HorizontalAlignment.Center
				list2.VerticalAlignment = Enum.VerticalAlignment.Center
			end
			content.AnchorPoint = Vector2.new(0.5, 0.5)
			content.Position = UDim2.fromScale(0.5, 0.42)
			content.Size = UDim2.fromScale(0.45, 0.45)
			local check = content:FindFirstChild("CheckIcon")
			if check then
				check.Size = UDim2.fromScale(1, 1)
			end
		end
		clearChild(claimed, "TimerMask")
		local timer = card:FindFirstChild("Timer")
		if timer then
			local mask = make("Frame", "TimerMask", claimed, {
				AnchorPoint = timer.AnchorPoint,
				Position = timer.Position,
				Size = timer.Size,
				BackgroundColor3 = timer.BackgroundColor3,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 15,
			})
			local tc = timer:FindFirstChildOfClass("UICorner")
			if tc then
				tc:Clone().Parent = mask
			end
			local ts = timer:FindFirstChildOfClass("UIStroke")
			if ts then
				ts:Clone().Parent = mask
			end
			local check = content and content:FindFirstChild("CheckIcon")
			if check then
				local small = check:Clone()
				small.Name = "CheckIcon"
				small.AnchorPoint = Vector2.new(0.5, 0.5)
				small.Position = UDim2.fromScale(0.5, 0.5)
				small.Size = UDim2.fromScale(0.8, 0.8)
				small.ZIndex = 16
				small.Visible = true
				small.Parent = mask
			end
		end
	end
end

-- v5 : la fenêtre passe de 483 × 296 à 483 × 316 (Root 571,8 × 327,3 → 347,3). Les fractions de Root.Window, WindowShadow et Tabs, puis
-- des enfants de Window (Header, CloseButton...) et des pages sont recalculées ; DailyPage s'étire de 8 % (à revoir par Clément).
do
	local K_ROOT = 327.3 / 347.3
	local K_WIN = 296 / 316
	local function scaleY(inst, k)
		if inst:IsA("GuiObject") then
			inst.Position = UDim2.new(inst.Position.X.Scale, inst.Position.X.Offset, inst.Position.Y.Scale * k, inst.Position.Y.Offset)
			inst.Size = UDim2.new(inst.Size.X.Scale, inst.Size.X.Offset, inst.Size.Y.Scale * k, inst.Size.Y.Offset)
		end
	end
	if not root:GetAttribute("V5Window") then
		scaleY(tabs, K_ROOT)
		for _, name in { "Window", "WindowShadow" } do
			local f = root:FindFirstChild(name)
			if f then
				f.Size = UDim2.new(f.Size.X.Scale, f.Size.X.Offset, 316 / 347.3, 0)
				f.Position = UDim2.new(f.Position.X.Scale, f.Position.X.Offset, (if name == "Window" then 15 else 18) / 347.3, 0)
			end
		end
		for _, child in window:GetChildren() do
			if child:IsA("GuiObject") then
				if child.Name == "DailyPage" or child.Name == "PlaytimePage" or child.Name == "GiftPage" then
					child.Position = UDim2.new(child.Position.X.Scale, child.Position.X.Offset, 44.4 / 316, 0)
					child.Size = UDim2.new(child.Size.X.Scale, child.Size.X.Offset, 271.6 / 316, 0)
				elseif child.Name == "Studs" or child.Name == "InnerLine" then
					-- plein cadre : inchangés
				else
					scaleY(child, K_WIN)
				end
			end
		end
		root:SetAttribute("V5Window", true) -- évite de recalculer deux fois si le script est rejoué
	end
end

-- texte du bas et barre de progression -----------------------------------------------------------------------------
if hint then
	hint.AnchorPoint = Vector2.new(0.5, 0.5)
	hint.Position = UDim2.fromScale(0.5, 0.961)
	hint.Size = UDim2.fromScale(0.94, 0.066)
	constrainText(hint, 28)
end

clearChild(page, "Progress")
local progress = make("Frame", "Progress", page, {
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.03, 0.018),
	Size = UDim2.fromScale(0.94, 0.125),
	Visible = SHOW_PROGRESS,
	ZIndex = 8,
})
local nextLabel = make("TextLabel", "NextLabel", progress, {
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0, 0),
	Size = UDim2.fromScale(1, 0.44),
	Text = "GIFT READY!", -- écrit par le code : « GIFT READY! » (FILL_READY) quand une case est prête, sinon « NEXT GIFT IN m:ss » (#FFD91C)
	TextColor3 = FILL_READY,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 9,
	-- le code remet #FFD91C pour « NEXT GIFT IN »
})
if hint then
	nextLabel.FontFace = hint.FontFace
	local stroke = hint:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke:Clone().Parent = nextLabel
	end
end
constrainText(nextLabel, 26)
-- v4 : coins DROITS (façon barre de PV, UI-022), fond bleu nuit un peu transparent, bord sombre fin
local track = make("Frame", "Track", progress, {
	BackgroundColor3 = Color3.fromHex("#10152E"),
	BackgroundTransparency = 0.06,
	BorderSizePixel = 0,
	Position = UDim2.fromScale(0, 0.55),
	Size = UDim2.fromScale(1, 0.4),
	ZIndex = 9,
})
make("UIStroke", "Stroke", track, { Color = Color3.fromHex("#05070F"), Thickness = 1.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter })
-- 7 repères (un par case) : sombres sous le remplissage, ils disparaissent quand le remplissage les a passés
local MARKER_MINUTES = { 5, 10, 15, 20, 30, 45, 60 } -- minutes de Preview_1 à Preview_7 (à relire dans Config/Rewards.PlaytimeV2 avant de lancer)
for i = 1, 7 do
	local last = i == 7
	-- v6 : repères au PRORATA DU TEMPS (minutes de chaque case / 60), l'étoile de 1 h calée sur le bout de la piste ;
	-- Fill.Size = fromScale(minutes jouées / 60, 1) (plus de calcul « case par case »).
	local dot = make("Frame", "Marker_" .. i, track, {
		AnchorPoint = if last then Vector2.new(1, 0.5) else Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(MARKER_MINUTES[i] / 60, 0.5),
		Size = UDim2.fromScale(0, if last then 1.5 else 1.1),
		BackgroundColor3 = if last then Color3.fromHex("#FFC21A") else Color3.fromHex("#3A4060"),
		BorderSizePixel = 0,
		ZIndex = 10,
	})
	make("UICorner", "Corner", dot, { CornerRadius = UDim.new(0.5, 0) })
	make("UIAspectRatioConstraint", "Ratio", dot, { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height })
	make("UIStroke", "Stroke", dot, { Color = Color3.new(0, 0, 0), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local fill = make("Frame", "Fill", track, {
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0,
	Size = UDim2.fromScale(15.8 / 60, 1), -- écrit par le code = minutes jouées / 60 (maquette : 15,8 min, soit 26,3 %)
	ZIndex = 11,
})
-- vert lime, plus clair en haut (même recette que la barre de PV) ; coins droits
make("UIGradient", "Gradient", fill, {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("#C6FF4F")),
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("#7DE81A")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#55C410")),
	}),
})
make("Frame", "FillGloss", fill, {
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.78,
	BorderSizePixel = 0,
	Size = UDim2.fromScale(1, 0.42),
	ZIndex = 12,
})

-- v4 : contours de texte en jointure ARRONDIE dans toute la fenêtre (plus de pointes)
local rounded = 0
for _, d in gui:GetDescendants() do
	if d:IsA("UIStroke") and d.Parent:IsA("TextLabel") then
		d.LineJoinMode = Enum.LineJoinMode.Round
		rounded += 1
	end
end
print(`[UI-015] v4 : {rounded} contour(s) de texte passés en jointure arrondie.`)

-- 6 : pastille « ! » dessinée ---------------------------------------------------------------------------------------
local RED_TOP, RED_BOTTOM = Color3.fromHex("#FF6A5A"), Color3.fromHex("#D8091C")
local DARK_RED = Color3.fromHex("#5A0008")
local function drawBadge(alert)
	for _, partName in { "Ring", "Gloss", "Bar", "Dot" } do
		clearChild(alert, partName)
	end
	local label = alert:FindFirstChild("AlertLabel")
	if label then
		label.Visible = false -- le « ! » de police n'est plus affiché
	end
	local grad = alert:FindFirstChildOfClass("UIGradient")
	if grad then
		grad.Color = ColorSequence.new(RED_TOP, RED_BOTTOM)
		grad.Rotation = 90
	end
	local ring = make("Frame", "Ring", alert, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.86, 0.86),
		BackgroundTransparency = 1,
		ZIndex = 3,
	})
	make("UICorner", "Corner", ring, { CornerRadius = UDim.new(0.5, 0) })
	make("UIStroke", "Stroke", ring, { Color = Color3.new(1, 1, 1), Transparency = 0.15, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	local gloss = make("Frame", "Gloss", alert, {
		Position = UDim2.fromScale(0.16, 0.1),
		Size = UDim2.fromScale(0.42, 0.2),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	make("UICorner", "Corner", gloss, { CornerRadius = UDim.new(0.5, 0) })
	local bar = make("Frame", "Bar", alert, {
		Position = UDim2.fromScale(0.4, 0.17),
		Size = UDim2.fromScale(0.2, 0.4),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	make("UICorner", "Corner", bar, { CornerRadius = UDim.new(0.5, 0) })
	make("UIStroke", "Stroke", bar, { Color = DARK_RED, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	local dot = make("Frame", "Dot", alert, {
		Position = UDim2.fromScale(0.395, 0.66),
		Size = UDim2.fromScale(0.21, 0.21),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	make("UICorner", "Corner", dot, { CornerRadius = UDim.new(0.5, 0) })
	make("UIStroke", "Stroke", dot, { Color = DARK_RED, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local badges = 0
for _, tab in tabs:GetChildren() do
	local alert = tab:FindFirstChild("TabAlert")
	if alert then
		drawBadge(alert)
		badges += 1
	end
end

-- v6 : cibles de 44 à 50 px ; l'onglet choisi montre un ANNEAU DORÉ (aucun fond blanc) ; croix de 44 px ----------------
-- `Selected` (déjà basculé par le code) devient l'anneau : pas de nouveau nom. Maquette : fenêtre 483 × 316, onglets 69 × 50.
-- Hypothèses à relire au premier DRY_RUN : tabs et ses onglets sont en Scale de Root (347,3 de haut en maquette) ; la croix est en
-- Scale de Window (483 × 316) avec AnchorPoint (0, 0).
do
	local GOLD = Color3.fromHex("#FFD91C")
	local WIN_W, WIN_H = 483, 316
	local TAB_H, TAB_GAP = 50, 4
	local tabList = {}
	for _, t in tabs:GetChildren() do
		if t:IsA("GuiObject") then
			table.insert(tabList, t)
		end
	end
	table.sort(tabList, function(a, b)
		return a.Position.Y.Scale < b.Position.Y.Scale
	end)
	local tabsH = #tabList * TAB_H + (#tabList - 1) * TAB_GAP -- 158 px de maquette pour 3 onglets
	tabs.Size = UDim2.new(tabs.Size.X.Scale, tabs.Size.X.Offset, tabsH / 347.3, 0)
	for i, t in tabList do
		t.Position = UDim2.new(t.Position.X.Scale, t.Position.X.Offset, ((i - 1) * (TAB_H + TAB_GAP)) / tabsH, 0)
		t.Size = UDim2.new(t.Size.X.Scale, t.Size.X.Offset, TAB_H / tabsH, 0)
		local sel = t:FindFirstChild("Selected")
		if sel and sel:IsA("GuiObject") then
			if sel:IsA("ImageLabel") then
				sel.Image = ""
				sel.ImageTransparency = 1
			end
			sel.BackgroundTransparency = 1
			sel.Position = UDim2.fromScale(0.015, -0.02)
			sel.Size = UDim2.fromScale(0.97, 1.04)
			local ring = sel:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
			ring.Color = GOLD
			ring.Thickness = 2.5
			ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			ring.LineJoinMode = Enum.LineJoinMode.Round
			ring.Parent = sel
			sel.ZIndex = 1 -- sous l'icône et la pastille « ! »
		end
	end
	local close = window:FindFirstChild("CloseButton")
	if close and close:IsA("GuiObject") then
		local w, h = 44, 44
		local cx = close.Position.X.Scale * WIN_W + close.Size.X.Scale * WIN_W / 2 + 3
		local cy = close.Position.Y.Scale * WIN_H + close.Size.Y.Scale * WIN_H / 2
		close.Size = UDim2.fromScale(w / WIN_W, h / WIN_H)
		close.Position = UDim2.fromScale((cx - w / 2) / WIN_W, (cy - h / 2) / WIN_H)
	end
	print(`[UI-015] v6 : {#tabList} onglet(s) à {TAB_H} px, anneau doré sur Selected, croix à 44 px.`)
end

-- v6 (13/12) : DailyClaimButton de DailyPage = 47 px de maquette (avant 29) ; DailyPage a 272 px de haut en maquette (483 de large).
-- Hypothèse à relire au premier DRY_RUN : le bouton est en Scale de DailyPage. Le haut reste en place (y 210 sur 272), le texte
-- « CLAIM » reste centré (ses enfants sont en Scale du bouton) ; la ligne StreakLine se recentre sur le bouton. DailyPage reste cachée.
do
	local DAILY_H = 272
	local BTN_H = 47
	local dailyPage = window:FindFirstChild("DailyPage")
	local claim = dailyPage and dailyPage:FindFirstChild("DailyClaimButton", true)
	if claim and claim:IsA("GuiObject") then
		claim.Size = UDim2.new(claim.Size.X.Scale, claim.Size.X.Offset, BTN_H / DAILY_H, 0)
		local streak = dailyPage:FindFirstChild("StreakLine", true)
		if streak and streak:IsA("GuiObject") then
			streak.AnchorPoint = Vector2.new(streak.AnchorPoint.X, 0.5)
			streak.Position = UDim2.new(streak.Position.X.Scale, streak.Position.X.Offset, claim.Position.Y.Scale + (BTN_H / DAILY_H) / 2, 0)
		end
		print(`[UI-015] v6 : DailyClaimButton à {BTN_H} px de maquette, StreakLine recentrée.`)
	else
		print("[UI-015] v6 : DailyClaimButton introuvable, rien changé.")
	end
end

print(`[UI-015] fait : 7 cases mises en page et colorées, Progress {if SHOW_PROGRESS then "visible" else "créé et caché"}, {badges} pastille(s) « ! » redessinée(s). DailyPage : seul DailyClaimButton passe à 47 px.`)

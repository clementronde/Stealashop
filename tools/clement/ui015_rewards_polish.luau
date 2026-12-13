--!nonstrict
-- ui015_rewards_polish.luau (UI-015, demande de Clément du 12/12 : « Revoir point exclamation vraiment le designer + polish les
-- free reward car sunburst mettre fondu opacité au bout puis donner plus envie de rester longtemps et mettre les bonnes couleurs et
-- les bons objet : 1 heure mettre un objet a 140M/S retirer bouton claimed »).
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
-- Maquette Figma « Steal a Shop — UI », page Actuel, section « UI-015 » (téléphone, PC, détails).
--
-- Ce que fait le script (UI_Rewards seulement ; DailyPage, DailyTab, l'en-tête, la croix, les onglets (sauf la pastille « ! ») et les noms du contrat ne changent pas) :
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
--   9. v5 (13/12, critique ChatGPT retenue ; ABANDONNÉ en v7, voir 10) : (a) CLAIM des cases ≥ 44 px réels : cases de 86 × 100 (maquette 844 × 390, avant 86 × 86),
--      bandeau CLAIM de 80 × 47 (avant 74 × 16), « Zone box » sur UNE ligne au-dessus ; la fenêtre passe de 483 × 296 à 483 × 316
--      (Window.Size.Y 0,9036 → 0,9099 de Root ; Header, onglets et pages suivent ; DailyPage s'étire de 8 % en hauteur, à revoir) ;
--      (b) NextLabel : « GIFT READY! » (vert) dès qu'une case est prête, à la place de « NEXT GIFT IN m:ss » (le code écrit le
--      texte : RewardsController.paintRows ; la couleur est celle du texte vert de la page du cadeau, FILL_READY ci-dessous).
--  10. v7 (13/12 matin, retour de Clément sur la v6 : « repars de la v3, n'applique que ce qui suit »). La page repart de la MISE EN PAGE
--      DE LA v3 : fenêtre 483 × 296 (plus de V5Window), cases 86 × 86, grande case 179 × 176, CLAIM petit (74 × 16 sur 86 × 86 : « le
--      bouton claim est beaucoup trop gros, c'était bien avant »), barre NEXT GIFT à repères régulièrement espacés et texte « NEXT GIFT
--      IN m:ss » (jaune). Les blocs v5 (fenêtre 316, bandeau CLAIM de 47) et v6 (onglets de 50 px, anneau doré, croix de 44 px,
--      DailyClaimButton de 47 px, repères au prorata du temps) sont RETIRÉS de ce script. Ce qui change vraiment par rapport à la v3 :
--        a. case déjà récupérée : seulement un ROND VERT À COCHE, centré dans la case ; Claimed est un fond opaque (plus de texte visible
--           dessous), plus de bande noire à coche (TimerMask supprimé) ;
--        b. repères de la barre : chaque repère (Marker_1 à Marker_7, au centre de la case i : (i - 0,5) / 7 de la piste) montre l'ICÔNE de
--           sa récompense (Icon = l'image de Preview_i.Icon : argent, argent, colis, ×2 Cash, argent, colis, puis l'objet d'1 h à la
--           place de l'étoile, Giant Diamond), dans un disque sombre ; ReadyRing (liseré jaune, caché) à montrer sur le repère de la case
--           prête ; ClaimedBadge (petite coche verte, cachée) à montrer sur un repère déjà récupéré ; GoldRing (Légendaire) fixe sur le
--           repère de l'objet.
--  11. v8 (13/12 matin, retours de Clément sur la v7 ; maquette « v8 (13/12 matin) » de la page Actuel) :
--        a. les repères de la barre (Marker_i et leurs enfants) passent AU PREMIER PLAN : Progress, Track, Fill et repères reçoivent des
--           ZIndex plus hauts que toutes les cases (Claimed 20, Content 21) ; rien ne les cache plus, ni la barre remplie, ni la case de 1 h ;
--           la liste des cases descend de 6 px de maquette (LIST_POS) pour que le repère de l'objet (anneau doré compris) reste ENTIER
--           au-dessus de la case de 1 h, et PlaytimeHint suit de 2 px ;
--        b. la case 1 HOUR (Preview_7) est MULTICOLORE comme le Day 7 du Daily (retour du 28/11) : mêmes couleurs que Streak.Day7.UIGradient
--           (copiées depuis Studio, repli : les 7 arrêts de la maquette #FF4D4D, #FFB21A, #FFF02A, #3CE15A, #2AD8FF, #4D6BFF, #D94DFF),
--           même sens, rayons (Sunburst, FigmaSpin) à 0,38 d'opacité sans le voile de fondu orange, motif de points du Day 7 (Pattern, 0,16)
--           s'il existe, et RainbowRing : contour arc-en-ciel qui TOURNE (attributs FigmaStroke = 1 et StrokeRotate = 90 °/s, lus par
--           FramewispFx, aucun code nouveau). Textes blancs à contour noir arrondi. Pas de lueur ronde derrière l'objet (IconGlow caché).
--  12. v9 (13/12, VARIANTE A = « T1 + C1 », la conseillée ; les variantes B et C ne sont que des maquettes Figma, rien à lancer) :
--        a. le soleil de la case 1 HOUR reste DANS la case : RaysClip est inséré de l'épaisseur du contour noir (2,4 px de maquette) ;
--        b. objet de 1 h = Flying Saucer (Z5_SoucoupeVolante, Épique, « $156M/s »), image sans contour (Decal OBJ3D_<ItemId> s'il existe
--           dans Assets/Icons, sinon ICON_<ItemId>), large : Icon passe en 130 × 56,5 (maquette) ; GoldRing du repère devient violet Épique ;
--        c. temps (T1) : plus de pastille noire à coins arrondis : Timer sans fond, chiffres jaunes #FFD91C (blancs et plus gros sur la
--           grande case), contour noir arrondi ; Timer est toujours écrit par le code ;
--        d. case prise (C1) : plus de rond vert ; la case GARDE son image, son nom et son gain sous un voile #05091A à 55 % (Claimed) et
--           porte une GROSSE COCHE blanche inclinée (−8°) à contour noir (BigCheck, dessinée avec des Frames) ;
--        e. repères de la barre : la coche d'un repère pris est une coche blanche seule (ClaimedBadge, sans rond ni vert).
--  13. v11 (13/12, retour de Clément « Claim trop gros et on ne voit pas tout » ; mesures du Play DEV, diagnostic.md partie 1) :
--        a. DailyPage.DailyClaimButton : même largeur que le CLAIM du Free Gift, CLAIM_W = 40 % de la page (une seule taille de CLAIM),
--           44 px de haut au moins (UISizeConstraint), toujours ancré par le bas ; DailyPage.Streak.Day1 à Day6 : DayLabel plus haut (0,15 -> 0,2
--           de la carte, TextScaled, une ligne, 11 à 24 px) ;
--        b. textes des petites cases du temps de jeu plus grands : RewardName 0,18 de haut (avant 0,151), RewardDesc 0,36 (avant 0,302), icône
--           0,2 (avant 0,279 : elle cède la place), Timer inchangé ; grande case : nom 0,136, gain 0,205, minuteur 0,148 ; rien n'est coupé
--           (nom < icône < gain < minuteur, sans chevauchement) ;
--        c. pastille « ! » (TabAlert) : plus grande (0,74 de la largeur de l'icône d'onglet), au coin HAUT DROIT de TabIcon (6 % sur l'icône,
--           17 % au-dessus), le « ! » est un vrai texte en police du jeu (AlertLabel visible, GothamBlack, contour rouge sombre) ; la barre et le
--           point dessinés (Bar, Dot) sont retirés.
-- Le cadeau (GiftTab, GiftPage) reste fait par ui013_cadeau_groupe.luau : à lancer AVANT celui-ci pour que la pastille de GiftTab
-- soit aussi redessinée (sinon la relancer après).
--
-- DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait. Rejouable (détruit puis recrée ce qu'il ajoute).
-- Aucun script laissé dans l'UI.

local DRY_RUN = true
local SHOW_PROGRESS = false
local CLAIM_W = 0.40 -- v11 : largeur du CLAIM en fraction de la page (même valeur que ui013_cadeau_groupe.luau)
local JACKPOT_ITEM_ID = "Z5_SoucoupeVolante" -- v9 : choix de Clément (Flying Saucer, Épique, zone 5, « $156M/s » ; Config/Rewards.PlaytimeFixedItem)
local JACKPOT_RING_HEX = "#A855F7" -- Config/Rarities Epic (anneau du repère de la barre)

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

-- Mise en page v7 = celle de la v3 (maquette 844 × 390 : page 483 × 251,6 ; List 455 × 176, cartes 86 × 86, grande carte 179 × 176 ;
-- v5 : cartes 86 × 100, List 204, page 271,6 : abandonné)
-- v8 : la liste descend de 6 px de maquette (0,1669 → 0,1908 de la page) pour que le repère de 1 h reste entier au-dessus de la grande case
local LIST_POS, LIST_SIZE = UDim2.fromScale(0.03, 0.1908), UDim2.fromScale(0.94, 0.6995)
local SMALL_X = { 0, 0.2022, 0.4044 }
local SMALL_Y = { 0, 0.5114 }
local SMALL_W, SMALL_H = 0.189, 0.4886
local FILL_NEXT = Color3.fromHex("#FFD91C") -- « NEXT GIFT IN m:ss » (le code écrit le texte et remet cette couleur)
local BIG_X, BIG_W = 0.6066, 0.3934
-- v8 : arc-en-ciel du Day 7 du Daily (maquette Figma : Streak.Day7, 7 arrêts) ; la vraie source est le UIGradient de Day7 dans Studio
local RAINBOW_STOPS = { "#FF4D4D", "#FFB21A", "#FFF02A", "#3CE15A", "#2AD8FF", "#4D6BFF", "#D94DFF" }
local function rainbowSequence(): ColorSequence
	local keys = {}
	for i, hex in RAINBOW_STOPS do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#RAINBOW_STOPS - 1), Color3.fromHex(hex)))
	end
	return ColorSequence.new(keys)
end
local day7 = window:FindFirstChild("DailyPage") and window.DailyPage:FindFirstChild("Streak") and window.DailyPage.Streak:FindFirstChild("Day7")
local day7Gradient = day7 and day7:FindFirstChildOfClass("UIGradient")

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

-- Texte : fractions de la carte (x ancré au centre). v7 = v3 : petite carte de 86 × 86 (nom y 2,5 ; icône de 24 en y 15 ; gain de 26 de haut en
-- y 40,5, centré ; minuteur de 14 en y 69,5), grande carte 179 × 176 (nom y 5 ; objet 62 × 77,5 en y 33 ; gain en y 119,5 ; minuteur en y 154).
local LAYOUT_SMALL = {
	-- v11 : textes plus hauts (nom 0,19 : 16 px sur 86 ; gain 0,36 : 31 px, 2 lignes de 13) ; l'icône passe à 0,2 de haut (17 px) ;
	-- bloc de haut en bas : nom 0,015-0,205, icône 0,21-0,41, gain 0,40-0,76, minuteur 0,755-0,975 (le bandeau CLAIM, 0,767-0,953, prend sa place)
	RewardName = { pos = UDim2.fromScale(0.5, 0.015), size = UDim2.fromScale(0.92, 0.19), anchor = Vector2.new(0.5, 0), max = 24 },
	Icon = { pos = UDim2.fromScale(0.5, 0.21), size = UDim2.fromScale(0.279, 0.2), anchor = Vector2.new(0.5, 0) },
	RewardDesc = { pos = UDim2.fromScale(0.5, 0.4), size = UDim2.fromScale(0.93, 0.36), anchor = Vector2.new(0.5, 0), max = 22, centerY = true },
	-- v9 (T1) : chiffres nus ; v11 : centre en y 0,865, boîte 80 × 19
	Timer = { pos = UDim2.fromScale(0.5, 0.865), size = UDim2.fromScale(0.93, 0.22), anchor = Vector2.new(0.5, 0.5), max = 28 },
}
local LAYOUT_BIG = {
	RewardName = { pos = UDim2.fromScale(0.5, 0.017), size = UDim2.fromScale(0.92, 0.136), anchor = Vector2.new(0.5, 0), max = 44 }, -- v11 : plus haut
	-- v9 : la soucoupe est LARGE (130 × 56,5 sur 179 × 176, en y 44) ; le Diamond était haut (62 × 77,5)
	Icon = { pos = UDim2.fromScale(0.5, 0.25), size = UDim2.fromScale(0.726, 0.321), anchor = Vector2.new(0.5, 0) },
	RewardDesc = { pos = UDim2.fromScale(0.5, 0.631), size = UDim2.fromScale(0.92, 0.205), anchor = Vector2.new(0.5, 0), max = 30 }, -- v11 : 2 lignes de 15 px de maquette
	Timer = { pos = UDim2.fromScale(0.5, 0.915), size = UDim2.fromScale(0.966, 0.148), anchor = Vector2.new(0.5, 0.5), max = 34 }, -- v9 : blanc, 22 px de maquette
}
-- bandeau CLAIM (fractions de ClaimButton = toute la case)
-- v7 : petit, comme en v3 (74 × 16 sur 86 × 86, en x 6, y 66). La zone de toucher reste toute la case (≥ 44 px).
local CLAIM_SMALL = { pos = UDim2.fromScale(0.07, 0.767), size = UDim2.fromScale(0.86, 0.186) }
local CLAIM_BIG = { pos = UDim2.fromScale(0.165, 0.80), size = UDim2.fromScale(0.67, 0.18) }

local assets = ReplicatedStorage:FindFirstChild("Assets")
local function decalImage(decalName, quiet)
	local icons = assets and assets:FindFirstChild("Icons")
	local decal = icons and icons:FindFirstChild(decalName)
	if decal and decal:IsA("Decal") then
		return decal.Texture
	end
	if not quiet then
		warn(`[UI-015] Decal {decalName} introuvable dans Assets/Icons : icône de la grande case laissée telle quelle.`)
	end
	return nil
end

print(`[UI-015] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; Progress {if SHOW_PROGRESS then "visible" else "caché"} ; objet de 1 h : {JACKPOT_ITEM_ID}`)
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

-- v9 : coche blanche à contour noir arrondi dessinée avec des Frames (aucune image) : deux segments à bouts ronds, le noir dessous (contour),
-- le blanc dessus ; la branche droite est plus longue. `container` doit garder le rapport 51 : 39 (UIAspectRatioConstraint posée par l'appelant).
local CHECK_W, CHECK_H = 51, 39
local CHECK_POINTS = { Vector2.new(6, 20.5), Vector2.new(19.5, 34), Vector2.new(45, 5) }
local function buildCheck(container, z, whiteThickness, blackThickness)
	for _, spec in { { "Outline", blackThickness, Color3.new(0, 0, 0), z }, { "Stroke", whiteThickness, Color3.new(1, 1, 1), z + 1 } } do
		for i = 1, 2 do
			local p1, p2 = CHECK_POINTS[i], CHECK_POINTS[i + 1]
			local delta = p2 - p1
			local mid = (p1 + p2) / 2
			local seg = make("Frame", `{spec[1]}_{i}`, container, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(mid.X / CHECK_W, mid.Y / CHECK_H),
				Size = UDim2.fromScale((delta.Magnitude + spec[2]) / CHECK_W, spec[2] / CHECK_H),
				Rotation = math.deg(math.atan2(delta.Y, delta.X)),
				BackgroundColor3 = spec[3],
				BorderSizePixel = 0,
				ZIndex = spec[4],
			})
			make("UICorner", "Corner", seg, { CornerRadius = UDim.new(0.5, 0) })
		end
	end
end

local template4 = list:FindFirstChild("Preview_4")
local clipSource = template4 and template4:FindFirstChild("RaysClip")

-- 1 à 5 : les 7 cases ------------------------------------------------------------------------------------------------
list.CanvasSize = UDim2.fromScale(0.94, 0.6995) -- 13/12 (exécutant) : (1, 1) coupait la 2e rangée et la case 1 HOUR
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
	-- v9 (T1) : plus de pastille noire à coins arrondis. Chiffres nus : jaune #FFD91C (blanc sur la grande case, où le jaune se perdrait
	-- dans l'arc-en-ciel), contour noir arrondi. Le code écrit le texte du Timer (m:ss) ; il ne doit pas remettre de fond.
	local timer = card:FindFirstChild("Timer")
	if timer and timer:IsA("TextLabel") then
		timer.BackgroundTransparency = 1
		timer.TextXAlignment = Enum.TextXAlignment.Center
		timer.TextYAlignment = Enum.TextYAlignment.Center
		timer.TextColor3 = if big then Color3.new(1, 1, 1) else Color3.fromHex("#FFD91C")
		local timerStroke = timer:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
		for _, child in timer:GetChildren() do
			if child:IsA("UICorner") then
				child:Destroy()
			end
		end
		timerStroke.Color = Color3.new(0, 0, 0)
		timerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		timerStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		timerStroke.Thickness = if big then 0.12 else 0.1
		timerStroke.LineJoinMode = Enum.LineJoinMode.Round
		timerStroke.Parent = timer
	end
	local icon = card:FindFirstChild("Icon")
	layout(icon, lay.Icon)
	if icon and big then
		-- v9 : l'objet SANS contour bleu nuit (recette « en 3D », Captures/2026-12-13_UI015_v9/objets_3d/OBJ3D_<ItemId>.png) : Decal OBJ3D_<ItemId>
		-- s'il est publié dans Assets/Icons (publication seulement avec l'accord de Clément), sinon l'icône ICON_<ItemId> habituelle
		local image = decalImage("OBJ3D_" .. JACKPOT_ITEM_ID, true) or decalImage("ICON_" .. JACKPOT_ITEM_ID)
		if image then
			icon.Image = image
		end
		icon.ScaleType = Enum.ScaleType.Fit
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
		if big then
			-- v9 : le soleil de la case 1 HOUR ne passe plus sur le contour noir : découpe à l'intérieur (2,4 px de maquette de chaque côté)
			clip.Position, clip.Size = UDim2.fromScale(0.0134, 0.0136), UDim2.fromScale(0.9732, 0.9728)
		end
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

	-- Claimed (v9, C1) : la case GARDE son image, son nom et son gain sous un VOILE #05091A à 55 % (BackgroundTransparency 0,45) et porte
	-- une GROSSE COCHE blanche inclinée (−8°) à contour noir arrondi (BigCheck), sans rond ni vert. Plus de TimerMask. Le code peut, en
	-- plus, mettre TextTransparency 0,5 sur RewardName et RewardDesc d'une case prise (facultatif : très atténués sous le voile).
	local claimed = card:FindFirstChild("Claimed")
	if claimed then
		claimed.BackgroundColor3 = Color3.fromHex("#05091A")
		claimed.BackgroundTransparency = 0.45
		claimed.ZIndex = 20
		local cardCorner = card:FindFirstChildOfClass("UICorner")
		if cardCorner and not claimed:FindFirstChildOfClass("UICorner") then
			cardCorner:Clone().Parent = claimed
		end
		clearChild(claimed, "TimerMask")
		local content = claimed:FindFirstChild("Content")
		if content then
			-- l'ancien rond vert à coche et le mot CLAIMED restent dans l'arbre (noms du contrat) mais ne s'affichent plus
			for _, d in content:GetDescendants() do
				if d:IsA("GuiObject") then
					d.Visible = false
				end
			end
		end
		clearChild(claimed, "BigCheck")
		local bigCheck = make("Frame", "BigCheck", claimed, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.477),
			Size = if big then UDim2.fromScale(0.28, 0.28) else UDim2.fromScale(0.593, 0.593),
			BackgroundTransparency = 1,
			Rotation = -8,
			ZIndex = 21,
		})
		make("UIAspectRatioConstraint", "Ratio", bigCheck, { AspectRatio = CHECK_W / CHECK_H, DominantAxis = Enum.DominantAxis.Width })
		buildCheck(bigCheck, 22, 10, 16)
	end
end

-- v8 : contour arc-en-ciel qui tourne sur la grande case (recette du Day 7 : RainbowRing, FigmaStroke 90 °/s, FramewispFx le fait tourner),
-- et plus de lueur ronde derrière l'objet.
do
	local big = list:FindFirstChild("Preview_7")
	if big then
		local glow = big:FindFirstChild("IconGlow")
		if glow and glow:IsA("GuiObject") then
			glow.Visible = false
		end
		clearChild(big, "RainbowRing")
		local source = day7 and day7:FindFirstChild("RainbowRing")
		local ring
		if source then
			ring = source:Clone()
		else
			ring = Instance.new("Frame")
			ring.Name = "RainbowRing"
			ring.BackgroundTransparency = 1
			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.new(1, 1, 1)
			stroke.Thickness = 0.03
			stroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = ring
			local g = Instance.new("UIGradient")
			g.Color = if day7Gradient then day7Gradient.Color else rainbowSequence()
			g.Parent = stroke
			ring:SetAttribute("FigmaStroke", 1)
			ring:SetAttribute("StrokeRotate", 90)
		end
		ring.AnchorPoint, ring.Position, ring.Size = Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(1, 1)
		ring.ZIndex = 9
		local corner = big:FindFirstChildOfClass("UICorner")
		if corner and not ring:FindFirstChildOfClass("UICorner") then
			corner:Clone().Parent = ring
		end
		ring.Parent = big
	end
end

-- v7 : la fenêtre garde sa taille de la v3 (483 × 296) : le bloc v5 (316 de haut) est retiré. Si une exécution v5 ou v6 a déjà eu lieu,
-- restaurer UI_Rewards depuis la sauvegarde avant de lancer celle-ci.

-- texte du bas et barre de progression -----------------------------------------------------------------------------
if hint then
	hint.AnchorPoint = Vector2.new(0.5, 0.5)
	hint.Position = UDim2.fromScale(0.5, 0.946) -- v8 : +2 px de maquette (la liste a descendu de 6)
	hint.Size = UDim2.fromScale(0.94, 0.0715)
	constrainText(hint, 28)
end

clearChild(page, "Progress")
local progress = make("Frame", "Progress", page, {
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0.03, 0.0199),
	Size = UDim2.fromScale(0.94, 0.1351),
	Visible = SHOW_PROGRESS,
	ZIndex = 40, -- v8 : au-dessus de toutes les cases (Claimed 20, Content 21)
})
local nextLabel = make("TextLabel", "NextLabel", progress, {
	BackgroundTransparency = 1,
	Position = UDim2.fromScale(0, -0.088),
	Size = UDim2.fromScale(1, 0.4),
	ZIndex = 41,
	Text = "NEXT GIFT IN 4:12", -- écrit par le code : « NEXT GIFT IN m:ss » (jaune FILL_NEXT) ; « GIFT READY! » n'existe plus (v3)
	TextColor3 = FILL_NEXT,
	TextXAlignment = Enum.TextXAlignment.Left,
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
	Position = UDim2.fromScale(0, 0.47),
	Size = UDim2.fromScale(1, 0.41),
	ZIndex = 41,
})
make("UIStroke", "Stroke", track, { Color = Color3.fromHex("#05070F"), Thickness = 1.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter })
-- v7 : 7 repères, un par case, régulièrement espacés (centre de la case i = (i - 0,5) / 7 de la piste, comme en v3). Chaque repère montre
-- l'ICÔNE de sa récompense (celle de Preview_i.Icon : argent, argent, colis, ×2 Cash, argent, colis, puis l'objet d'1 h). Disque de 24
-- (30 pour l'objet) pour une piste de 14 de haut, en maquette 844 × 390.
--   ReadyRing : liseré jaune, CACHÉ ; le code le montre sur le repère de la case prête (une seule à la fois).
--   ClaimedBadge (v9) : coche blanche seule, CACHÉE ; le code la montre sur un repère déjà récupéré.
--   GoldRing : liseré doré fixe sur le repère de l'objet d'1 h (Légendaire ; rouge si l'objet est Mythique).
for i = 1, 7 do
	local last = i == 7
	local card = list:FindFirstChild("Preview_" .. i)
	local cardIcon = card and card:FindFirstChild("Icon")
	local m = make("Frame", "Marker_" .. i, track, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale((i - 0.5) / 7, 0.5),
		Size = UDim2.fromScale(0, if last then 2.14 else 1.71),
		BackgroundTransparency = 1,
		ZIndex = 50, -- v8 : au-dessus de Fill (42) et de tout le reste, entier, jamais caché par la barre ni par une case
	})
	make("UIAspectRatioConstraint", "Ratio", m, { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height })
	local disc = make("Frame", "Disc", m, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromHex("#10152E"),
		BorderSizePixel = 0,
		ZIndex = 51,
	})
	make("UICorner", "Corner", disc, { CornerRadius = UDim.new(0.5, 0) })
	make("UIStroke", "Stroke", disc, {
		Color = if i <= 3 or last then Color3.new(0, 0, 0) else Color3.fromHex("#3A4060"),
		Thickness = 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	local icon = make("ImageLabel", "Icon", m, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = if last then UDim2.fromScale(0.83, 0.36) else UDim2.fromScale(0.62, 0.62), -- v9 : la soucoupe est large
		BackgroundTransparency = 1,
		Image = if cardIcon and cardIcon:IsA("ImageLabel") then cardIcon.Image else "",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 52,
	})
	local ring = make("Frame", if last then "GoldRing" else "ReadyRing", m, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.25, 1.25),
		BackgroundTransparency = 1,
		Visible = last,
		ZIndex = 53,
	})
	make("UICorner", "Corner", ring, { CornerRadius = UDim.new(0.5, 0) })
	make("UIStroke", "Stroke", ring, {
		Color = if last then Color3.fromHex(JACKPOT_RING_HEX) else Color3.fromHex("#FFD91C"), -- v9 : violet Épique
		Thickness = 2.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	if not last then
		-- v9 : le repère d'une case prise porte une coche blanche SEULE (contour noir arrondi), sans rond ni vert ; CACHÉE, le code la montre
		local badge = make("Frame", "ClaimedBadge", m, {
			Position = UDim2.fromScale(0.58, 0.6),
			Size = UDim2.fromScale(0.56, 0.56),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 54,
		})
		make("UIAspectRatioConstraint", "Ratio", badge, { AspectRatio = CHECK_W / CHECK_H, DominantAxis = Enum.DominantAxis.Width })
		buildCheck(badge, 54, 11, 21)
	end
end
local fill = make("Frame", "Fill", track, {
	BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0,
	Size = UDim2.fromScale(0.414, 1), -- écrit par le code (calcul « case par case » de la v3 : liaison UI-015, v7)
	ZIndex = 42,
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
	ZIndex = 43,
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
local function drawBadge(alert, tab)
	for _, partName in { "Ring", "Gloss", "Bar", "Dot" } do
		clearChild(alert, partName) -- v11 : Bar et Dot (barre et point dessinés) ne sont plus recréés
	end
	-- v11 : plus grande (0,74 de la largeur de TabIcon, carrée) et au coin HAUT DROIT de l'icône : 6 % sur l'icône, 17 % au-dessus
	local ic = tab:FindFirstChild("TabIcon")
	if ic and ic:IsA("GuiObject") then
		local sx, sy, px, py, ax, ay = ic.Size.X, ic.Size.Y, ic.Position.X, ic.Position.Y, ic.AnchorPoint.X, ic.AnchorPoint.Y
		local left = UDim.new(px.Scale - ax * sx.Scale, px.Offset - ax * sx.Offset)
		local top = UDim.new(py.Scale - ay * sy.Scale, py.Offset - ay * sy.Offset)
		alert.AnchorPoint = Vector2.new(0, 0)
		alert.Position = UDim2.new(left.Scale + sx.Scale * 0.94, left.Offset + sx.Offset * 0.94, top.Scale - sy.Scale * 0.17, top.Offset - sy.Offset * 0.17)
		alert.Size = UDim2.new(sx.Scale * 0.74, sx.Offset * 0.74, sx.Scale * 0.74, sx.Offset * 0.74)
		local aspect = alert:FindFirstChildOfClass("UIAspectRatioConstraint") or Instance.new("UIAspectRatioConstraint")
		aspect.AspectRatio = 1
		aspect.DominantAxis = Enum.DominantAxis.Width
		aspect.Parent = alert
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
	-- reflet petit, à gauche : il ne passe pas sur le « ! »
	local gloss = make("Frame", "Gloss", alert, {
		Position = UDim2.fromScale(0.12, 0.12),
		Size = UDim2.fromScale(0.3, 0.14),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	make("UICorner", "Corner", gloss, { CornerRadius = UDim.new(0.5, 0) })
	-- le « ! » est un vrai texte en police du jeu (Montserrat Black = GothamBlack), contour rouge sombre
	local label = alert:FindFirstChild("AlertLabel")
	if not label then
		label = make("TextLabel", "AlertLabel", alert, { BackgroundTransparency = 1, Text = "!" })
	end
	if label:IsA("TextLabel") then
		label.Visible = true
		label.Text = "!"
		label.Font = Enum.Font.GothamBlack
		label.TextColor3 = Color3.new(1, 1, 1)
		label.BackgroundTransparency = 1
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.fromScale(0.5, 0.52)
		label.Size = UDim2.fromScale(0.8, 0.8)
		label.ZIndex = 6
		label.TextScaled = true
		label.TextWrapped = false -- TextScaled remet TextWrapped à true : l'ordre compte
		local c = label:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
		c.MinTextSize = MIN_TEXT
		c.MaxTextSize = 40
		c.Parent = label
		local st = label:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
		st.Color = DARK_RED
		st.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		st.Thickness = 0.1
		st.LineJoinMode = Enum.LineJoinMode.Round
		st.Parent = label
	end
end
local badges = 0
for _, tab in tabs:GetChildren() do
	local alert = tab:FindFirstChild("TabAlert")
	if alert then
		drawBadge(alert, tab)
		badges += 1
	end
end

-- v11 : DailyPage (retour de Clément : CLAIM trop gros, textes trop petits). Seuls DailyClaimButton et DayLabel changent ; tous les noms restent.
local daily = window:FindFirstChild("DailyPage")
if daily then
	local streak = daily:FindFirstChild("Streak")
	local dayFixed = 0
	for i = 1, 6 do
		local day = streak and streak:FindFirstChild("Day" .. i)
		local dl = day and day:FindFirstChild("DayLabel")
		if dl and dl:IsA("TextLabel") then
			dl.AnchorPoint = Vector2.new(0.5, 0.5)
			dl.Position = UDim2.fromScale(0.5, 0.115)
			dl.Size = UDim2.fromScale(0.9, 0.2) -- avant 0,15 (12 px) : 16 px sur téléphone
			constrainText(dl, 24)
			dl.TextWrapped = false -- une seule ligne (« DAY 3 ») ; après TextScaled, qui remet TextWrapped à true
			dayFixed += 1
		end
	end
	local dc = daily:FindFirstChild("DailyClaimButton")
	if dc and dc:IsA("GuiObject") then
		local aspect = dc:FindFirstChildOfClass("UIAspectRatioConstraint")
		if aspect then
			aspect:Destroy() -- la taille vient de CLAIM_W et de la hauteur mini ci-dessous
		end
		local yScale = dc.Size.Y.Scale
		if yScale <= 0 then
			yScale = 47 / 251.6
		end
		dc.Size = UDim2.new(CLAIM_W, 0, yScale, dc.Size.Y.Offset) -- une seule taille de CLAIM : 40 % de la page, comme le Free Gift
		local minC = dc:FindFirstChildOfClass("UISizeConstraint") or Instance.new("UISizeConstraint")
		minC.Name = "MinHeight"
		minC.MinSize = Vector2.new(0, 44)
		minC.Parent = dc
	end
	print(`[UI-015] v11 : DailyClaimButton {if dc then `{CLAIM_W * 100} % de la page` else "ABSENT"} ; {dayFixed} DayLabel agrandi(s).`)
end

print(`[UI-015] v9 fait (variante A) : 7 cases colorées, CLAIM petit, case prise = voile + grosse coche blanche, temps jaunes sans fond, 7 repères à icône (coche blanche seule), Progress {if SHOW_PROGRESS then "visible" else "créé et caché"}, {badges} pastille(s) « ! » redessinée(s).`)

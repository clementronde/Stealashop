--!nocheck
-- v7.4 (13/12 soir, Clément : « toujours pas bon ») : (1) le titre du ruban est centré sur la face (boîte à y 2 ; 0,0 / 0,0 / +0,5 px à 844 / 667 / PC) ; (2) nom et prix à 13 px,
--   haut des lettres = haut de la tuile (0 px), billets de 10 px dont le centre est celui des chiffres, barre de temps y 63,2 (bas = bas de la tuile), sans chevauchement.
-- v7.3 (13/12 soir, Clément : « le titre et la frame du titre doivent être comme les autres UI ») : le ruban est le titre des fenêtres validées (lues dans le DEV :
--   UI_Rewards, UI_Index_v3, UI_RobuxShop_v2) : MÊME LARGEUR que le corps (272, plus de débord de 6 px de chaque côté), plus de rayures, titre à gauche (x 0,0286 de
--   la largeur), Luckiest Guy, 12 px ; croix = clone de celle des récompenses, 17 px (0,71 du ruban ; référence 0,70), dedans, en haut à droite (marge 0,0122).
--   Le libellé de BUY / GO est centré sur la FACE du bouton, sans la bande d'ombre (BUY_FACE_CENTER = 0,452 de la hauteur). Seule la couleur change selon le Kind.
-- v7.2 (13/12 soir, Clément : « comment tu peux me faire valider ça ») : (1) BUY ne dépasse plus du cadre : le cadre est le CORPS du bandeau, sous le ruban
--   (y 30 à 76 de maquette, contour du ruban compris, centre y 53) ; BUY (80 × 26, x 182, y 40, contour de 3 compris) garde 6 px de marge au moins à droite, en haut
--   et en bas ; (2) la tuile d'icône passe de 44 à 26 (x 10, y 40) : elle tient dans le corps avec 7 px de marge au moins ; (3) la ligne « nom + billets + prix »
--   (12 px), la tuile et BUY sont sur la MÊME ligne médiane, y 53 (ROW_CY) ; la barre de temps passe SOUS la ligne de texte (x 47, y 64, 124 × 3) ; (4) la zone de
--   toucher de BUY / GO reste de 44 px de haut au moins : BuyButton et GoButton sont un TextButton TRANSPARENT de 44 (dépasse en invisible) qui contient le bouton
--   vert validé Pill (80 × 26, texte 15 px). Les noms du contrat ne changent pas. Écart de centre mesuré (PIL, captures à taille réelle 844 et 667) : 0,5 px au pire.
-- v7.1 (13/12 soir) : le PRIX revient À DROITE DU NOM, sur la même ligne (« SNOW · $180K », « MACHETE · $2.7K ») ; en v7 il était SOUS le nom, ce que Clément
--   avait déjà refusé (v5). Taille du bandeau inchangée (272 × 76). Pour que la ligne tienne : BUY/GO passent de 96 à 84 de large (x 184, toujours 44 px de haut),
--   le nom et le prix font 12 px (v7 : 18 et 13). ItemName : boîte de 70 (x 58, y 31, 26 de haut), TextScaled + TextWrapped, 11 à 12 px : un nom court tient sur
--   une ligne (MACHETE 64 px), un nom long passe sur DEUX lignes dans la boîte (DISPLAY / STANDS) sans jamais descendre sous 11 px. Le code, après avoir écrit
--   ItemName, place PriceIcon juste après le texte (ItemName.Position X + TextBounds.X + 4) et Price juste après PriceIcon (comme en v5). Au pire : MACHETE
--   finit en x 177, BUY commence en x 184 (7 d'air). Les noms du contrat ne changent pas.
-- v7 (13/12 soir, retours de Clément sur la v6) : (1) NEW TRAIL / NEW WEAPON / NEW UPGRADE / NEW ZONE « beaucoup trop gros pour l'écran » : le bandeau est
--   réduit NETTEMENT, 272 × 76 px de maquette (avant 372 × 95), 36 % de la largeur de l'écran au plus (avant 50 %), 340 px de large au plus (avant 461) ;
--   le sous-titre disparaît (le ruban dit déjà « NEW TRAIL UNLOCKED! »), le prix passe SOUS le nom, BUY/GO font 84 × 44 px (v7.1 ; 44 px de haut au moins), la croix
--   fait 20 px dans le ruban de 24 px, texte de 11 px au moins. Le bandeau DESCEND du haut de l'écran (hors écran → sa place, sous la barre Roblox),
--   RESTE 7 SECONDES et REMONTE si le joueur ne clique pas (c'est le code qui l'anime : Banner.Position, à écrire dans la liaison) ;
--   (2) le BLOC de vitesse est REFUSÉ (« je ne comprends rien, beaucoup trop gros ») : l'écran UI_TreadmillGoal disparaît de ce script (l'ancien est copié
--   dans MapBackups puis supprimé). La vitesse du tapis revient au billboard BB_TreadmillGoal (L-778), version simple : tools/clement/ui013_tapis_objectif.luau.
-- v6 (13/12 nuit, retours de Clément sur la v5 : « c'est pas mal ») : (1) la CROIX du bandeau n'est plus aussi haute que son ruban : réduite par le centre
--   (30 px au lieu de 44, 80 % de la face du ruban au plus, règle du 13/12 ; UI-026), centrée sur la face du ruban ; (2) le panneau de vitesse du tapis devient
--   un BLOC comme les bandeaux : même cadre (372 × 95, 50 % × 30 % de l'écran), même fond sombre, ruban bleu « SPEED » en relief (même famille que NEW TRAIL),
--   puis en gros la vitesse (SpeedValue, avec la chaussure) et NEXT: ZONE n à droite, et la barre (même style qu'avant : rail #30394F, contour #070A12, lime
--   #A5F637 > #62CB12) pleine largeur dessous avec « 9.4K / 15K ». SpeedLabel (« Speed: ») disparaît : le ruban dit SPEED. Pas de croix sur ce bloc.
-- ui018_bandeau_achat.luau (UI-018 v5, 13/12 soir : retours de Clément sur la v4 ; v4 = critique ChatGPT appliquée sur la v3, modèle Snipe for Animals).
-- v5 : (1) le PRIX passe À DROITE DU NOM sur la même ligne (« SNOW · $180K », « MACHETE · $2.7K ») : billets validés (PriceIcon), vert, mêmes tailles ;
--   le nom tient dans une boîte de 100 px (TextScaled, 11 px au moins) et le prix dans 71 px : l'ensemble ne dépasse jamais x 236, donc ne touche jamais
--   BUY (x 244), même à 667 × 317 ; le code place PriceIcon juste après le texte du nom (voir « Ligne nom + prix » ci-dessous) ;
--   (2) bandeau de zone : sous-titre « YOU CAN NOW ENTER » puis « ZONE 2 » (ZONE 3, ZONE 4… : numéro de la zone) à la place de « PIRATE PORT » ; l'image
--   du bateau pirate est gardée (une image par zone) ; le panneau de vitesse écrit « NEXT: ZONE 2 » (même règle). Le reste ne bouge pas.
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
-- Maquette : Figma « Steal a Shop — UI », page Actuel, section « UI-018 v5 (13/12 soir) » (v1 à v4 restent à côté, intactes).
-- v4 (décisions du Chef de projet) : le bandeau ne dépasse JAMAIS 30 % de la hauteur de l'écran (667 × 317 : 95 px) ; marges réduites, pas les
-- textes ; BUY / GO et croix de 44 px au moins ; croix DANS le ruban ; sous-titre 13 px ; tuile claire pour la zone ; barre de temps à rail
-- visible, à gauche de BUY (décollée) ; panneau de vitesse : barre 280 × 28, rayon 14, rail visible, « Speed: » et « NEXT: » sans espace avant
-- les deux-points. RÈGLE DE PRIORITÉ : sur le tapis, le panneau de vitesse passe d'abord ; le bandeau attend que le joueur descende du tapis.
-- Références (mise en page seulement, jamais une entrée de générateur) : StealAShop-Art/References/UI/Snipe_for_Animals_2026-12-13/.
--
-- Construit DEUX écrans neufs (rien d'autre n'est touché ; UI_HUD et UI_Rewards sont seulement LUS pour cloner leurs boutons) :
--
-- 1. StarterGui/UI_NextPurchase : le bandeau « tu peux acheter » et « zone ouverte ».
--   UI_NextPurchase (ScreenGui, ScreenInsets = TopbarSafeInsets, ResetOnSpawn = false)
--     Banner (Frame, invisible au départ ; le code pose les attributs Kind = Trail | Weapon | Upgrade | Zone et ItemId)
--       StyleTrail, StyleWeapon, StyleUpgrade, StyleZone (Frame, invisibles : ruban en relief à rayures diagonales ;
--                         le code montre celui du Kind et cache les autres) ; chacun a RibbonLip, RibbonFace > Stripe_1..
--       Title (TextLabel, Luckiest Guy) « NEW TRAIL UNLOCKED! », « NEW WEAPON UNLOCKED! », « NEW UPGRADE UNLOCKED! », « NEW ZONE UNLOCKED! »
--       IconTile (Frame) > Icon (ImageLabel)   l'image de l'article, ou l'icône de la zone (le code écrit Image)
--       Subtitle (TextLabel)    « YOU CAN NOW BUY » (zone : « YOU CAN NOW ENTER »), 13 px, #D6DEEF
--       ItemName (TextLabel)    nom en grand, dégradé jaune #FFF58A > #FFCB32, depuis Config (jamais écrit ici), SUR LA MÊME LIGNE que le prix
--                               (boîte de 100 px, TextScaled, 11 px au moins) ; zone : « ZONE <n> » ; attributs PositionZone / SizeZone (UDim2) :
--                               pour Kind = Zone, le code les applique (nom plus grand, pas de prix)
--       PriceIcon (ImageLabel)  les billets validés (UI_Icon_Reward_Cash), à droite du nom ; caché pour une zone
--       Price (TextLabel)       montant en vert, depuis Config, à droite des billets (boîte de 50 px) ; caché pour une zone
--       BuyButton (TextButton)  « BUY » : ouvre la boutique sur l'article (clone du vert Shop validé)
--       GoButton (TextButton)   « GO » : pour Kind = Zone (BuyButton caché) ; le code téléporte le joueur sur la ligne SAFE ZONE
--       CloseButton (TextButton) la croix rouge des récompenses
--       TimerBar (Frame) > Fill (Frame, Size X de 1 à 0 en 6 s, par le code)
--
-- 2. StarterGui/UI_TreadmillGoal : la vitesse sur le tapis, en haut de l'écran (remplace le billboard BB_TreadmillGoal d'UI-013 :
--    un seul élément, pas deux ; modèle : « Portée : 30.6M / SUIVANT : CIRQUE / 30.6M / 40M » de Snipe for Animals).
--   UI_TreadmillGoal (ScreenGui, ScreenInsets = TopbarSafeInsets, ResetOnSpawn = false)
--     Panel (Frame, invisible au départ : le code le montre quand le joueur est sur son tapis)
--       SpeedRow (Frame) > SpeedIcon (ImageLabel), SpeedLabel (« Speed: »), SpeedValue (« 9.4K »)
--       NextLabel (TextLabel)   « NEXT: ZONE 2 » (ZONE 3, ZONE 4… ; tout ouvert : « ALL ZONES OPEN »)
--       Bar (Frame, rail #30394F, coins 0,5) > Fill (Frame, coins 0,5, Size X = vitesse / vitesse requise), BarLabel (« 9.4K / 15K »)
--       Hint (TextLabel, caché) tout ouvert : « NEW ZONE IN 2d 04h » ou « SOON »
--
-- Deux phases (comme ui013_cadeau_groupe) :
--   STYLED = false : version GRISE, bons noms, aucun style (boutons simples).
--   STYLED = true  : habillage, sans changer un nom. BuyButton et GoButton = clones de UI_HUD.LeftRail.RobuxShopButton (le vert Shop,
--                    sans soleil ni icône), CloseButton = clone de UI_Rewards.Root.Window.CloseButton. Jamais un bouton inventé.
-- Polices : titres en Luckiest Guy ; tout le reste en Montserrat Black (Enum.Font.GothamBlack), contour UIStroke ScaledSize 0,09,
-- jointure ROUND (sans pointes). Coins presque droits (0,055) ; la barre de vitesse et le Fill ont des coins DROITS (recette UI-022).
-- Tout en Scale : Banner a Size = (0,50 ; 0,30) de l'écran, UIAspectRatioConstraint 372/95 (FitWithinMaxSize, donc jamais plus de 30 % de la
-- hauteur) et UISizeConstraint (372 × 95 au moins pour que BUY fasse 44 px ; 461 × 117,7 au plus) ; Panel a UIAspectRatioConstraint 280/92
-- et UISizeConstraint (280 × 92 au moins ; 430 × 141 au plus). À mesurer dans le LAB aux 5 tailles (les deux contraintes ensemble).
--
-- Constantes :
--   DRY_RUN = true : rien n'est écrit ; le script dit ce qu'il ferait et imprime les mesures aux 6 tailles.
--   PREVIEW_KIND = nil | "Trail" | "Weapon" | "Upgrade" | "Zone" : pour une capture, montre le bandeau avec un exemple de la
--     maquette (Snow, Machete, Display Stands, Pirate Port : textes de maquette, le code écrit les vrais depuis Config).
-- Rejouable : un ancien écran est copié dans ServerStorage/MapBackups/<date>_UI_NextPurchase_avant (ou _UI_TreadmillGoal_avant)
-- puis remplacé. Aucun script laissé dans l'UI.

local DRY_RUN = true
local STYLED = false
local PREVIEW_KIND = nil

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui018_bandeau_achat : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui018_bandeau_achat : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local hex = Color3.fromHex
local SCREEN_BANNER, SCREEN_GOAL = "UI_NextPurchase", "UI_TreadmillGoal"

-- Maquette : le bandeau est dessiné à 372 × 95 (k = 1), le panneau de vitesse à 280 × 92 ; tout est posé en fractions de ces tailles ----
local W, H = 272, 76 -- v7 : 272 × 76 (avant 372 × 95)
local MIN_W, MAX_W = 272, 340 -- v7 : 340 = 0,18 de 1920 (avant 461)
local BOX_W_FRACTION, BOX_H_FRACTION = 0.36, 0.30 -- Banner.Size : au plus 36 % de la largeur et 30 % de la hauteur (v7 : avant 50 %)
local SHOW_SECONDS = 7 -- le bandeau reste 7 s puis remonte (animé par le code)
local TOPBAR_INSET = 36 -- barre Roblox ; ScreenInsets le règle en vrai
local SIZES = { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 }, { 844, 390 } }

local worst, worstBuy, worstShare = math.huge, math.huge, 0
for _, size in SIZES do
	local sw, sh = size[1], size[2]
	-- UIAspectRatioConstraint (FitWithinMaxSize) dans Size = (0,36 ; 0,30) de l'écran sous la barre Roblox, puis UISizeConstraint
	local k = math.clamp(math.min(BOX_W_FRACTION * sw / W, BOX_H_FRACTION * (sh - TOPBAR_INSET) / H), MIN_W / W, MAX_W / W)
	local bw, bh = W * k, H * k
	local small = 11 * k -- v7.1 : plus de sous-titre ; nom et prix à 12 px, un nom long réduit à 11 px au plus bas
	worst = math.min(worst, small)
	worstBuy = math.min(worstBuy, 44 * k)
	worstShare = math.max(worstShare, bh / sh)
	print(
		`[UI-018 v7.1] {sw}×{sh} : bandeau {math.floor(bw)}×{math.floor(bh)} px ({string.format("%.1f", 100 * bw / sw)} % de la largeur, {string.format("%.1f", 100 * bh / sh)} % de la hauteur), BUY/GO (zone de toucher) {math.floor(80 * k)}×{math.floor(44 * k)} px, Pill {math.floor(80 * k)}×{math.floor(26 * k)} px, `
			.. `croix {math.floor(20 * k)} px, ruban {math.floor(24 * k)} px, plus petit texte {string.format("%.1f", small)} px ; haut à {TOPBAR_INSET + 4} px, bas à {math.floor(TOPBAR_INSET + 4 + bh)} px`
	)
end
assert(worstShare <= 0.30 + 1e-6, `ui018_bandeau_achat : le bandeau prend {worstShare} de la hauteur, 30 % au plus.`)
assert(worst >= 11, `ui018_bandeau_achat : texte le plus petit {worst} px, il en faut 11 au moins.`)
assert(worstBuy >= 44, `ui018_bandeau_achat : BUY de {worstBuy} px, il en faut 44 au moins.`)

local hud = StarterGui:FindFirstChild("UI_HUD")
local leftRail = hud and hud:FindFirstChild("LeftRail")
local greenSrc = leftRail and leftRail:FindFirstChild("RobuxShopButton")
local rewards = StarterGui:FindFirstChild("UI_Rewards")
local rewardsWindow = rewards and rewards:FindFirstChild("Window", true)
local closeSrc = rewardsWindow and rewardsWindow:FindFirstChild("CloseButton")
if STYLED then
	assert(greenSrc, "ui018_bandeau_achat : UI_HUD.LeftRail.RobuxShopButton (le vert Shop à cloner) introuvable.")
	assert(closeSrc, "ui018_bandeau_achat : UI_Rewards...CloseButton (la croix à cloner) introuvable.")
end
local oldBanner, oldGoal = StarterGui:FindFirstChild(SCREEN_BANNER), StarterGui:FindFirstChild(SCREEN_GOAL)
print(
	`[UI-018 v7] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; phase {if STYLED then "habillée" else "grise"} ; `
		.. `{SCREEN_BANNER} {if oldBanner then "existe (copie en sauvegarde puis recréé)" else "à créer"} ; `
		.. `{SCREEN_GOAL} {if oldGoal then "existe : copié en sauvegarde puis SUPPRIMÉ (le bloc de vitesse est refusé)" else "absent"} ; `
		.. `plus petit texte {string.format("%.1f", worst)} px (≥ 11), BUY/GO {math.floor(worstBuy)} px (≥ 44), bandeau {string.format("%.1f", 100 * worstShare)} % de la hauteur au plus (≤ 30).`
)
if DRY_RUN then
	return
end

-- Sauvegarde ----------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local function backupAndRemove(old, suffix)
	if not old then
		return
	end
	local backupName = `{os.date("!%Y-%m-%d")}_{suffix}_avant`
	local previous = backups:FindFirstChild(backupName)
	if previous then
		previous:Destroy()
	end
	local copy = old:Clone()
	copy.Name = backupName
	copy.Parent = backups
	old:Destroy()
end
backupAndRemove(oldBanner, "UI_NextPurchase")
backupAndRemove(oldGoal, "UI_TreadmillGoal")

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

local function merge(a, b)
	for key, value in b do
		a[key] = value
	end
	return a
end

-- Position et taille en Scale, d'après la maquette (bw × bh px).
local function pxIn(bw, bh, x, y, w, h)
	return { Position = UDim2.fromScale(x / bw, y / bh), Size = UDim2.fromScale(w / bw, h / bh) }
end
local function px(x, y, w, h)
	return pxIn(W, H, x, y, w, h)
end
local function gpx(x, y, w, h)
	return pxIn(GW, GH, x, y, w, h)
end

local function frameIn(pos, name, parent, color, z, round)
	local f = make("Frame", name, parent, merge(pos, {
		BackgroundColor3 = if STYLED then color else Color3.fromRGB(160, 160, 160),
		BackgroundTransparency = if STYLED then 0 else 0.3,
		BorderSizePixel = 0,
		ZIndex = z,
	}))
	if STYLED and round and round > 0 then
		make("UICorner", "UICorner", f, { CornerRadius = UDim.new(round, 0) })
	end
	return f
end

local function stroke(parent, thickness, color, mode)
	make("UIStroke", "UIStroke", parent, {
		Color = color or Color3.new(0, 0, 0),
		Thickness = thickness,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Contextual,
		LineJoinMode = Enum.LineJoinMode.Round,
	})
end

local function gradient(parent, top, bottom)
	make("UIGradient", "UIGradient", parent, { Color = ColorSequence.new(hex(top), hex(bottom)), Rotation = 90 })
end

-- Texte : TextScaled posé AVANT TextWrapped (sinon TextScaled remet TextWrapped à true) ; 11 px au moins.
local function labelIn(pos, name, parent, str, z, align, top, bottom, opts)
	opts = opts or {}
	local t = make("TextLabel", name, parent, merge(pos, {
		BackgroundTransparency = 1,
		Text = str,
		TextColor3 = opts.color or Color3.new(1, 1, 1),
		TextXAlignment = align or Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = z,
	}))
	t.TextScaled = true
	t.TextWrapped = true
	make("UITextSizeConstraint", "UITextSizeConstraint", t, { MinTextSize = 11, MaxTextSize = 60 })
	if STYLED then
		if opts.title then
			t.FontFace = Font.fromEnum(Enum.Font.LuckiestGuy) -- les titres : Luckiest Guy
		else
			t.Font = Enum.Font.GothamBlack
		end
		if not opts.noStroke then
			stroke(t, 0.09)
		end
		if top then
			t.TextColor3 = Color3.new(1, 1, 1)
			gradient(t, top, bottom)
		end
	end
	return t
end
local function label(name, parent, str, x, y, w, h, z, align, top, bottom, opts)
	return labelIn(px(x, y, w, h), name, parent, str, z, align, top, bottom, opts)
end

local function icons(name)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Icons")
	local decal = folder and folder:FindFirstChild(name, true)
	return if decal and decal:IsA("Decal") then decal.Texture else nil
end

-- Bouton validé : clone du vert Shop, sans soleil ni icône (pas de soleil sur un bouton d'achat, règle du 26/11) ---------------
local BUY_FACE_CENTER = 23.5 / 2 / 26 -- v7.3 : centre vertical de la face (sans l'ombre) dans le bouton de 26 px
local function greenButton(name, text, x, y, w, h, parent, pw, ph)
	if STYLED then
		local b = greenSrc:Clone()
		b.Name = name
		for _, d in b:GetDescendants() do
			if d.Name == "Sunburst" or d.Name == "Sunburst_spin" or d.Name == "Icon" then
				d.Visible = false
			elseif d.Name == "Group 1" and d:IsA("GuiObject") then
				d.Visible = false
			elseif (d.Name == "Label" or d.Name == "LabelShadow") and d:IsA("TextLabel") then
				d.Text = text
				d.Position = UDim2.new(0.5, 0, d.Position.Y.Scale, 0) -- recentré : plus d'icône à gauche
			end
		end
		-- v7.3 : le libellé est centré sur la FACE du bouton, sans l'ombre : face = 23,5 px sur 26 (bande d'ombre de 2,5 px en bas),
		-- soit un centre à 0,452 de la hauteur (le vert Shop d'origine : 0,4585). LabelShadow garde son décalage d'origine.
		local labelNode, shadowNode = b:FindFirstChild("Label"), b:FindFirstChild("LabelShadow")
		if labelNode and labelNode:IsA("TextLabel") then
			local shadowDelta = if shadowNode and shadowNode:IsA("TextLabel") then shadowNode.Position.Y.Scale - labelNode.Position.Y.Scale else 0
			labelNode.Position = UDim2.new(labelNode.Position.X.Scale, 0, BUY_FACE_CENTER, 0)
			if shadowNode and shadowNode:IsA("TextLabel") then
				shadowNode.Position = UDim2.new(shadowNode.Position.X.Scale, 0, BUY_FACE_CENTER + shadowDelta, 0)
			end
		end
		b.AnchorPoint = Vector2.new(0, 0)
		b.Position = UDim2.fromScale(x / (pw or W), y / (ph or H))
		b.Size = UDim2.fromScale(w / (pw or W), h / (ph or H))
		b.Visible = true
		b.ZIndex = 7
		b.Parent = parent
		return b
	end
	return make("TextButton", name, parent, merge(px(x, y, w, h), {
		Text = text,
		BackgroundColor3 = Color3.fromRGB(160, 160, 160),
		ZIndex = 7,
	}))
end

-- 1. Bandeau -----------------------------------------------------------------------------------------------------------
-- Ruban par Kind : face en dégradé, rebord sombre à contour noir, rayures diagonales claires (10 % seulement, v4).
local STYLES = {
	Trail = { top = "#AADBFF", bottom = "#62B1E8", lip = "#366180" }, -- bleu Index
	Weapon = { top = "#FFC15A", bottom = "#FF8A1E", lip = "#B85A0A" }, -- orange de l'inventaire
	Upgrade = { top = "#FA8198", bottom = "#F7375C", lip = "#C11748" }, -- rose
	Zone = { top = "#FFF1A9", bottom = "#FFD91C", lip = "#D09F16" }, -- jaune or du Display
}
local TITLES = {
	Trail = "NEW TRAIL UNLOCKED!",
	Weapon = "NEW WEAPON UNLOCKED!",
	Upgrade = "NEW UPGRADE UNLOCKED!",
	Zone = "NEW ZONE UNLOCKED!",
}
-- Textes d'exemple de la maquette, pour une capture seulement (le code écrit les vrais depuis Config) :
local SAMPLE = {
	Trail = { name = "SNOW", price = "$180K", icon = "ICON_Trail_Neige", sub = "YOU CAN NOW BUY" },
	Weapon = { name = "MACHETE", price = "$2.7K", icon = "ICON_TOOL_Machete", sub = "YOU CAN NOW BUY" },
	Upgrade = { name = "DISPLAY STANDS", price = "$34K", icon = "UI_Icon_Upgrades", sub = "YOU CAN NOW BUY" },
	-- icône de zone : UI_Icon_Zone2 (à préparer, StealAShop-Art/Icons/Zones_2026-12-13/), sinon le bateau pirate de l'Index
	Zone = { name = "ZONE 2", price = "", icon = "UI_Icon_Zone2", fallbackIcon = "ICON_Z2_BateauPirate", sub = "YOU CAN NOW ENTER" },
}

local gui = make("ScreenGui", SCREEN_BANNER, StarterGui, {
	ResetOnSpawn = false,
	IgnoreGuiInset = false,
	ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 20,
})

-- Banner : au plus 50 % de la largeur et 30 % de la hauteur de l'écran (FitWithinMaxSize), jamais plus petit que 372 × 95
local banner = make("Frame", "Banner", gui, {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 4),
	Size = UDim2.fromScale(BOX_W_FRACTION, BOX_H_FRACTION),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = PREVIEW_KIND ~= nil,
	ClipsDescendants = false,
})
make("UIAspectRatioConstraint", "UIAspectRatioConstraint", banner, {
	AspectRatio = W / H,
	AspectType = Enum.AspectType.FitWithinMaxSize,
	DominantAxis = Enum.DominantAxis.Width,
})
make("UISizeConstraint", "UISizeConstraint", banner, {
	MinSize = Vector2.new(MIN_W, H),
	MaxSize = Vector2.new(MAX_W, MAX_W * H / W),
})
banner:SetAttribute("Kind", PREVIEW_KIND or "")
banner:SetAttribute("ItemId", "")

-- Corps sombre (fond noir bleuté, contour noir), commence sous le ruban
local body = frameIn(px(0, 14, 272, 62), "Body", banner, hex("#0B1226"), 1, 0.055)
if STYLED then
	gradient(body, "#142040", "#070C1A")
	stroke(body, 0.03, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border)
end

-- Un jeu de décors par Kind (le code montre celui du Kind, cache les autres). Ruban : face 38 px + rebord de 3 px, la croix de 44 px est dedans.
-- Ruban : lip + face (+ rayures et reflet habillés) dans `style` ; utilisé par les trois Kind du bandeau ET par le bloc de vitesse (v6)
local function buildRibbon(style, s)
local lip = frameIn(px(0, 3, 272, 24), "RibbonLip", style, hex(s.lip), 2, 0.055)
	if STYLED then
		stroke(lip, 0.03, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border)
	end
	local face = frameIn(px(0, 0, 272, 24), "RibbonFace", style, hex(s.top), 3, 0.055)
	face.ClipsDescendants = true
	if STYLED then
		gradient(face, s.top, s.bottom)
		-- v7.3 : plus de rayures (la fenêtre de référence a un ruban uni en dégradé, sans motif)
		local gloss = frameIn(px(2, 1.5, 268, 5), "RibbonGloss", style, Color3.new(1, 1, 1), 4, 0.1)
		gloss.BackgroundTransparency = 0.9
	end
end

for kind, s in STYLES do
	local style = make("Frame", `Style{kind}`, banner, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = PREVIEW_KIND == kind, ZIndex = 2 })
	buildRibbon(style, s)
end

-- Titre : Luckiest Guy, 20 px à la maquette, centré dans le ruban à gauche de la croix ; contour fin (la lettre reste lisible)
-- v7.3 : comme le titre des fenêtres validées (Rewards, Index) : à gauche (x 0,0286 de la largeur = 7,8 px), hauteur 0,86 du ruban, Luckiest Guy ;
-- une seule taille de police : 12 px (le rapport de la fenêtre de référence donnerait 10 px, sous le minimum de 11 px)
-- v7.4 : boîte posée 2 px plus bas (y 2) : le glyphe de Luckiest Guy est plus haut que le centre de sa boîte ; centré sur la face du ruban (24 px) à 0,5 px près
local titleLabel = label("Title", banner, "", 7.8, 2, 220, 24, 6, Enum.TextXAlignment.Left, nil, nil, { title = true })
titleLabel.Text = if PREVIEW_KIND then TITLES[PREVIEW_KIND] else ""
local titleLimit = titleLabel:FindFirstChildOfClass("UITextSizeConstraint")
if titleLimit then
	titleLimit.MinTextSize = 11
	titleLimit.MaxTextSize = 12
end
local sample = PREVIEW_KIND and SAMPLE[PREVIEW_KIND]

-- Tuile d'icône 42 px (bord clair, petits points) > Icon ; claire pour la zone (le bateau ne se perd plus), sombre pour le reste
local TILE = 26 -- v7.2 : 26 (avant 44), sur la ligne médiane
local tile = frameIn(px(10, 53.2 - TILE / 2, TILE, TILE), "IconTile", banner, hex("#2B4C9B"), 3, 0.08)
if STYLED then
	if PREVIEW_KIND == "Zone" then
		gradient(tile, "#A9E2FF", "#4C9DEB") -- le code pose la même chose quand Kind = Zone (couleurs du fond de IconTile)
	else
		gradient(tile, "#2B4C9B", "#142457")
	end
	stroke(tile, 0.04, Color3.new(0, 0, 0), Enum.ApplyStrokeMode.Border)
	local edge = make("Frame", "TileEdge", tile, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 4 })
	make("UICorner", "UICorner", edge, { CornerRadius = UDim.new(0.08, 0) })
	stroke(edge, 0.037, hex("#A5D9FF"), Enum.ApplyStrokeMode.Border)
end
tile:SetAttribute("ZoneFirstColor", "#A9E2FF")
tile:SetAttribute("ZoneSecondColor", "#4C9DEB")
local icon = make("ImageLabel", "Icon", tile, {
	Size = UDim2.fromScale(0.86, 0.86),
	Position = UDim2.fromScale(0.07, 0.07),
	BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Fit,
	Image = "",
	ZIndex = 7,
})
if sample then
	local image = icons(sample.icon) or (sample.fallbackIcon and icons(sample.fallbackIcon))
	if image then
		icon.Image = image
	else
		warn(`[UI-018 v7] Decal {sample.icon} introuvable dans Assets/Icons : Icon laissé vide.`)
	end
end

-- Colonne de texte x 62 à 236 (174 px) : sous-titre 13 px, puis UNE ligne « nom + prix » (v5) ; la barre de temps est dessous, à gauche de BUY.
-- Ligne nom + prix (y 60, 22 de haut) : nom dans x 62 à 162 (100 px), billets de 16 px, montant dans 50 px : 62 + 100 + 24 + 50 = 236 au plus,
-- donc jamais au-delà de x 236 ; BUY commence à x 244 (8 px d'air au pire). Texte du nom : TextScaled, 11 px au moins ; un nom long (DISPLAY STANDS) rétrécit.
-- Le code, après avoir écrit ItemName, place PriceIcon et Price juste après le texte : PriceIcon.Position X = ItemName.Position X + TextBounds.X + 4 px
-- (TextBounds de ItemName lu après l'écriture du texte), Price juste à droite de PriceIcon ; si le nom fait toute sa boîte, les positions d'ici s'appliquent.
-- v7 : plus de sous-titre (le ruban dit déjà NEW … UNLOCKED!) : Subtitle reste dans l'arbre (nom du contrat) mais caché.
-- v7.1 : colonne de texte x 58 à 178 : UNE ligne « nom + billets + prix » centrée en y 44 (centre de la tuile) ; BUY commence à x 184.
local subtitle = label("Subtitle", banner, sample and sample.sub or "", 58, 8, 106, 12, 7, Enum.TextXAlignment.Left, nil, nil, { noStroke = true })
subtitle.Visible = false
local ROW_CY = 53.2 -- v7.2 : ligne médiane du corps du bandeau, sous le ruban (y 30,3 à 76)
-- v7.4 : nom et prix à 13 px (12 avant), le HAUT des lettres à la hauteur du haut de la tuile (y 40,2) : le centre de la boîte est à 43,7 (cap 13 px = 9,1 px,
-- centre de la lettre 1 px sous le centre de la boîte). 14 px ne tient pas : MACHETE + billets + $2.7K ferait 134 px pour 129 px avant BUY.
local NAME_X, NAME_W, NAME_H = 46, 76, 26
local TEXT_CY = 43.7 -- centre vertical des boîtes du nom et du prix
local itemName = label("ItemName", banner, sample and sample.name or "", NAME_X, TEXT_CY - NAME_H / 2, NAME_W, NAME_H, 7, Enum.TextXAlignment.Left, "#FFF58A", "#FFCB32")
local nameCap = itemName:FindFirstChildOfClass("UITextSizeConstraint")
if nameCap then
	nameCap.MinTextSize, nameCap.MaxTextSize = 11, 13 -- v7.4 : 13 px au plus, 11 au pire (nom long sur deux lignes)
end
itemName.TextSize = 13
-- Kind = Zone : pas de ligne de prix, le nom prend la place (le code applique ces deux attributs)
itemName:SetAttribute("PositionZone", px(58, 28, 118, 34).Position)
itemName:SetAttribute("SizeZone", px(58, 28, 118, 34).Size)
if PREVIEW_KIND == "Zone" then
	itemName.Position, itemName.Size = itemName:GetAttribute("PositionZone"), itemName:GetAttribute("SizeZone")
end
-- position statique d'après la largeur du texte d'exemple (le code refait ce calcul avec ItemName.TextBounds.X)
local TextService = game:GetService("TextService")
local nameTextW = math.min(NAME_W, TextService:GetTextSize(sample and sample.name or "", 13, Enum.Font.GothamBlack, Vector2.new(1e4, 1e4)).X)
local iconX = NAME_X + nameTextW + 3
local BUY_X_LEFT = 182 - 3 -- bord gauche de BUY, contour de 3 compris
local priceIcon = make("ImageLabel", "PriceIcon", banner, merge(px(iconX, 39.2, 10, 10), {
	BackgroundTransparency = 1,
	ScaleType = Enum.ScaleType.Fit,
	Image = icons("UI_Icon_Reward_Cash") or "rbxassetid://122984746669099", -- les billets validés (liasse plate, motif « $ »)
	Visible = not (PREVIEW_KIND == "Zone"),
	ZIndex = 7,
}))
local price = label("Price", banner, sample and sample.price or "", iconX + 13, TEXT_CY - 8, 46, 16, 7, Enum.TextXAlignment.Left, "#C8FF5A", "#48FF14")
price.Visible = not (PREVIEW_KIND == "Zone")
local priceCap = price:FindFirstChildOfClass("UITextSizeConstraint")
if priceCap then
	priceCap.MinTextSize, priceCap.MaxTextSize = 11, 13
end
price.TextSize = 13
assert(iconX + 13 + 46 <= BUY_X_LEFT, "ui018_bandeau_achat : la ligne nom + prix touche BUY.")

-- BuyButton et GoButton au même endroit (120 × 44), un seul visible (GoButton pour Kind = Zone)
-- v7.2 : BUY / GO = TextButton transparent de 44 de haut (zone de toucher, dépasse en invisible) qui contient le bouton vert validé Pill (80 × 26)
local BUY_X, BUY_W, BUY_H = 182, 80, 26
assert(BUY_X + BUY_W + 3 + 6 <= W, "ui018_bandeau_achat : BUY a moins de 6 px de marge à droite (contour de 3 compris).")
assert(ROW_CY - BUY_H / 2 - 3 - 30.3 >= 6 and 76 - (ROW_CY + BUY_H / 2 + 3) >= 6, "ui018_bandeau_achat : BUY a moins de 6 px de marge en haut ou en bas.")
assert(10 - 3 >= 6 and ROW_CY - TILE / 2 - 3 - 30.3 >= 6 and 76 - (ROW_CY + TILE / 2 + 3) >= 6, "ui018_bandeau_achat : la tuile a moins de 6 px de marge.")
local function actionButton(name, text)
	local holder = make("TextButton", name, banner, merge(px(BUY_X, ROW_CY - 22, BUY_W, 44), {
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 7,
	}))
	make("UISizeConstraint", "MinHeight", holder, { MinSize = Vector2.new(0, 44) })
	if STYLED then
		greenButton("Pill", text, 0, (44 - BUY_H) / 2, BUY_W, BUY_H, holder, BUY_W, 44)
	else
		holder.Text = text
		holder.BackgroundTransparency = 0.3
	end
	return holder
end
local buy = actionButton("BuyButton", "BUY")
local go = actionButton("GoButton", "GO")
buy.Visible = PREVIEW_KIND ~= "Zone"
go.Visible = PREVIEW_KIND == "Zone"

-- CloseButton : en grise, un TextButton « X » ; habillé, la croix des récompenses, 44 px, DANS le ruban -------------------------
local close
if STYLED then
	close = closeSrc:Clone()
	close.Name = "CloseButton"
	close.AnchorPoint = Vector2.new(0, 0)
	close.Position = UDim2.fromScale((W - 3.3 - 17) / W, 4 / H) -- v7.3 : 17 px = 0,71 du ruban (la référence : 0,70), marge droite 0,0122 de la largeur (référence : 0,0122)
	close.Size = UDim2.fromScale(17 / W, 17 / H)
	local limit = close:FindFirstChildOfClass("UISizeConstraint") or Instance.new("UISizeConstraint")
	limit.MinSize = Vector2.new(17, 17) -- v7.3 : croix de 17 px ; zone de toucher à 44 px : voir la fiche (règle du 13/12)
	limit.Parent = close
	for _, d in close:GetDescendants() do
		if d:IsA("GuiObject") then
			d.ZIndex = d.ZIndex + (8 - closeSrc.ZIndex)
		end
	end
	close.ZIndex = 8
	close.Visible = true
	close.Parent = banner
else
	close = make("TextButton", "CloseButton", banner, merge(px(W - 3.3 - 17, 4, 17, 17), {
		Text = "X",
		BackgroundColor3 = Color3.fromRGB(160, 160, 160),
		ZIndex = 8,
	}))
end

-- Barre de temps : le code vide Fill (Size X de 1 à 0) en 6 s ; 4 px, rail #30394E visible, bouts arrondis, à gauche de BUY (8 px d'écart)
local bar = frameIn(px(46, 63.2, 124, 3), "TimerBar", banner, hex("#30394E"), 6, 0.5) -- v7.4 : sous le texte, x 46 à 170, le bas de la barre (y 66,2) = le bas de la tuile
bar.ClipsDescendants = true
local fill = make("Frame", "Fill", bar, {
	Size = UDim2.fromScale(if PREVIEW_KIND then 0.62 else 1, 1),
	BackgroundColor3 = if STYLED then hex("#FFA51F") else Color3.fromRGB(200, 200, 200),
	BackgroundTransparency = if STYLED then 0 else 0.3,
	BorderSizePixel = 0,
	ZIndex = 7,
})
if STYLED then
	make("UICorner", "UICorner", fill, { CornerRadius = UDim.new(0.5, 0) })
	gradient(fill, "#FFC21A", "#FFA51F")
	make("UIStroke", "UIStroke", bar, { Color = Color3.new(0, 0, 0), Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Round })
end

-- 2. (v7) Plus d'écran UI_TreadmillGoal : la vitesse du tapis est le billboard BB_TreadmillGoal (tools/clement/ui013_tapis_objectif.luau, L-778).

print(`[UI-018 v7] {SCREEN_BANNER} créé (phase {if STYLED then "habillée" else "grise"}, aperçu bandeau {tostring(PREVIEW_KIND)}). {SCREEN_GOAL} supprimé s'il existait (copie : MapBackups/{os.date("!%Y-%m-%d")}_UI_TreadmillGoal_avant). Sauvegarde du bandeau : MapBackups/{os.date("!%Y-%m-%d")}_UI_NextPurchase_avant.`)

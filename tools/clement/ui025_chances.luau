--!nocheck
-- v6.2 (13/12 soir) : onglets à 6 px d'écart (TAB_GAP), colonne sous le ruban (TAB_COL_Y 52, 6 px de fond au moins), 140 de large, noms à 12 px pour tous (TAB_FONT),
-- colonne rognée par son cadre (ClipsDescendants), contenu décalé à CONTENT_X 158. Voir UI-025.md, section v6.2.
-- v6 (13/12 soir, 3e demande de Clément : « écarte les onglets ») : (1) ONGLETS : écart VISIBLE d'au moins 12 px entre deux onglets (10 px au minimum à 667 x 317), contours noirs
--   compris (le contour de l'onglet fait 5 px de chaque côté : 44 + 2 x 5 = 54 px visibles, pas de 66 px) : UIListLayout Padding = 22 px (12 + 2 x 5) ; chaque onglet garde son
--   propre contour complet, AUCUN fond commun derrière la colonne ; BoxTabs mesure EXACTEMENT 3 onglets (188 px) : au-delà de 3 colis (zone 6 : 5) la colonne défile, jamais un
--   onglet coupé à moitié ; (2) prix : le groupe icône Robux + nombre est centré ensemble (horizontal et vertical) sur la face du bouton, même construction pour 49 et 19 ;
--   (3) ODDS : pastille 56 x 16 (même hauteur), contour de 1,5 px, texte de 11 px avec de l'air (contour du texte 0,4) ; (4) flèches ‹ › : ZoneBar ne coupe plus rien
--   (ClipsDescendants = false) : contour complet sur les 4 côtés. Mesures PIL sur les captures : voir UI-025.md, section v6.
-- v5 (13/12 soir, retours de Clément sur la v4) : retour à la MISE EN PAGE DE LA v3 (Root 792 x 346 : 0,94 de la largeur, 0,96 de la hauteur sous la barre Roblox,
--   1030 de large au plus ; 3 colonnes : colis / raretés / objets). Les onglets de colis restent sur UNE seule colonne (UIListLayout), plus ESPACES (3 px au lieu de 1) :
--   5 x 44 + 4 x 3 = 232 px <= colonne de 300 x k (k = 0,78 à 667 x 317 : 234 px) : la zone 6 (5 colis) tient entière ; BoxTabs défile au-delà de 5. Pas de grille.
--   Ce qui était trop grand en v4, c'est la PASTILLE « ODDS » des cartes de la boutique : elle passe de 56 x 22 à 40 x 16 (texte 11 px, contour fin) ; la zone de
--   tap du ChancesButton reste de 44 px de haut (invisible, sous la pastille). Boutique : UNE seule carte par échelle (la carte ×2 ; plus de cartes verrouillées
--   « REQUIRES », voir la section Paliers de UI-023) ; prix d'exemple 49 sur la maquette (prix à confirmer par Cantin : le code lit le vrai prix).
--   Rarities : Template de 38 px (×3 Luck) ; attribut RowHeightWithShelf = 26 (lignes de 26 px quand Shelf est visible).
-- v4 (13/12 nuit, retours de Clément sur la v3) : (1) la FENÊTRE est beaucoup plus petite : Root dessiné à 436 × 236 (cotes = pixels à 667 × 317), 0,66 de la
--   largeur et 84 % de la hauteur sous la barre Roblox au plus (667 × 317 : 436 × 236, 65 % × 74 % de l'écran ; avant 617 × 270, 92 % × 85 %) ; textes 11 px au moins
--   (UITextSizeConstraint), les listes défilent ; (2) les ONGLETS des colis sont en GRILLE de 2 colonnes (UIGridLayout), 44 px de haut, 6 px d'écart (avant 1 px) :
--   5 ou 6 colis tiennent sans défiler (3 rangées = 144 px) ; ZoneBar (‹ ZONE n ›, flèches de 44) passe au-dessus des onglets ; BoxTitle (« BOX ») est caché ;
--   (3) Raretés / Rayons / Objets empilés dans la colonne de droite (Rayons : 3 lignes de 19 ; Objets : 3 lignes de 22 qui défilent) ; Server Luck ne montre pas
--   Items dans la fenêtre compacte (Rayons + Raretés + Note) ; croix de 22 px (80 % du ruban de 28, règle du 13/12) ; Close garde ce nom.
--   (4) boutique (maquette seulement, script ui023) : les cartes verrouillées disent seulement « REQUIRES ×2 » / « REQUIRES ×4 » avec un cadenas, jamais une somme ;
--   le prix du ×2 est une VARIABLE dans la maquette (« {PRICE} ») : lu dans la config des produits, jamais écrit à la main.
-- ui025_chances.luau (UI-025 v3, 13/12 soir : retours de Clément sur la v2 ; v2 = critique ChatGPT appliquée ; réponse à L-583 et L-658).
-- v3 : (1) ODDS beaucoup plus petit : une pastille discrète de 56 × 22 (clone du bleu Index, TEXTE « ODDS » 11 px au moins) dans une zone de tap de
--   72 × 44 : ChancesButton (nom inchangé) est maintenant un TextButton TRANSPARENT de 44 px de haut au moins (UISizeConstraint) qui contient la pastille
--   (Pill, Interactable = false : le toucher passe au ChancesButton) ; (2) titre « DROP CHANCES (%) » (Cantin écrit Title : « DROP CHANCES (%) · <offre> ») ;
--   (3) la colonne BOX montre TOUS les colis de la zone (Rarities.ZoneOdds : zone 3 = Common, Uncommon, Rare ; zone 6 = Rare, Epic, Legendary, Mythic,
--   Secret), jusqu'à 5 onglets : onglets de 44 px, 1 px d'écart, colonne de 55 à 343 : 5 × 44 + 4 = 224 px <= 288 × k (k = 0,78 à 667 × 317 : 224,6 px) : rien
--   n'est coupé ; BoxTabs défile seulement au-delà de 5 colis ; aperçu PREVIEW = "Zone6" (5 colis). (4) le code ouvre l'écran sur la meilleure zone du joueur,
--   flèches toujours là : rien à changer ici. Note Server Luck de la v2 gardée.
-- (v2)  À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV),
-- jamais le TEST. NON LANCÉ à l'écriture de ce fichier (aucun accès à Studio).
-- Maquette : Figma « Steal a Shop — UI », page Actuel, section « UI-025 v2 (13/12) » (la v1 reste à côté, intacte).
-- v2 (décisions du Chef de projet) : titre « REAL CHANCES (%) » et contrat de Cantin gardés (pas de deux vues séparées) ; hausse en vert, baisse en
-- orange, égalité neutre ; deux étiquettes distinctes : « BOX » (la caisse, au-dessus des onglets) et « ITEM RARITY » (la rareté du résultat) ;
-- aucun texte sous 11 px ; 6 à 8 px entre les contours d'ODDS et du bouton vert ; au plus 8 lignes visibles sur téléphone (les lignes de rareté
-- d'abord, la liste des objets défile) ; Items et Note se replacent selon la présence de Shelf (attributs, voir plus bas).
--
-- Construit :
-- 1. StarterGui/UI_ChanceDetails : l'écran « Real chances (%) ». Noms du contrat (L-658, Contract/UI.luau) :
--   UI_ChanceDetails (ScreenGui, Enabled = false, ScreenInsets = TopbarSafeInsets, DisplayOrder 30)
--     Root (Frame, rapport 792/346 ; attributs UpColor, DownColor, SameColor : hausse, baisse, égalité des colonnes After / WhenActive)
--       décor : Body, RibbonLip, RibbonFace, RibbonGloss (ruban bleu Index qui dépasse du cadre)
--       Title (TextLabel, Luckiest Guy)     « REAL CHANCES (%) · <offre> » (écrit par le code)
--       Close (TextButton)                  la croix rouge des récompenses (clone), jamais une autre
--       BoxTitle (TextLabel « BOX »)        étiquette de la colonne des caisses, au-dessus des onglets (texte fixe)
--       BoxTabs (ScrollingFrame, onglets à gauche) > Template (TextButton = clone du bouton bleu Index) > BoxName (TextLabel),
--                                           SelectedRing (Frame invisible : le code le montre sur l'onglet Selected)
--       ZoneBar (Frame) > PrevButton, NextButton (boutons bleus Index « ‹ » « › »), ZoneName (TextLabel)
--       Note (TextLabel)                    file de la Server Luck (« takes over next ») ; vide pour ×3 Luck
--       Shelf (ScrollingFrame)              seulement Server Luck ; Heading fixe « BOX ON SHELF » ; Heading, NowTitle, AfterTitle, WhenActiveTitle (cachés ou non,
--                                           écrits par le code) + Template (Frame) > BoxName, Now, After, WhenActive
--       Rarities (ScrollingFrame)           Heading fixe « ITEM RARITY », NowTitle, AfterTitle, WhenActiveTitle + Template (Frame) >
--                                           RarityName, Now, After, WhenActive
--       Items (ScrollingFrame)              Heading, NowTitle, AfterTitle, WhenActiveTitle + Template (Frame) > ItemName, Now, After,
--                                           WhenActive
--     WhenActive est caché par défaut (3e colonne : « When your ×2 is active ») ; le code le montre quand il faut.
--     Root.Columns n'est PAS construit : les titres de colonnes sont dans chaque bloc (NowTitle, AfterTitle, WhenActiveTitle).
--     Rarities porte les attributs PositionNoShelf / SizeNoShelf (UDim2) : la place à prendre quand Shelf est caché (×3 Luck, caisse exclusive).
--     Items porte SizeWithShelf (2 lignes d'objets) et Note porte PositionWithShelf / SizeWithShelf : à prendre quand Shelf est visible.
--     Règle des 8 lignes : Shelf + Rarities + objets visibles <= 8 ; les lignes de rareté d'abord (taille de leur bloc = ses lignes), la liste
--     des objets prend le reste (au moins 2) et défile ; hauteur d'un bloc = 22 (Heading) + lignes × pas (rareté et rayon : 26 + 3 ; objet : 30 + 4).
--
-- 2. ChancesButton (« ODDS ») sur les cartes au hasard de UI_RobuxShop_v2 :
--   - BoostsSection.Grid.Template.ChancesButton (caché ; le code le montre sur les cartes Server Luck ×2/×4/×8 et ×3 Luck) et la
--     même chose sur les cartes d'aperçu de BoostsSection dont un texte dit « LUCK » (visible) ;
--   - Crate.ChancesButton (la carte de la caisse exclusive), s'il existe un Crate dans la boutique.
--   ChancesButton = copie telle quelle du bouton bleu Index du HUD (UI_HUD.LeftRail.IndexButton) : on change le texte (« ODDS »)
--   et on retire l'icône et la pastille. Position en haut à droite de la carte, au-dessus du prix ; UISizeConstraint de 44 px de haut.
--   La carte (prix, titre, effet) ne bouge pas.
--
-- Deux phases (comme ui018_bandeau_achat) : STYLED = false : version GRISE (bons noms, aucun style) ; STYLED = true : habillage sans
-- changer un nom. Polices : titres Luckiest Guy ; tout le reste Montserrat Black (Enum.Font.GothamBlack) ; UIStroke ScaledSize 0,09,
-- jointure ROUND. TextScaled posé AVANT TextWrapped. Aucun script dans l'UI. Aucune valeur écrite ici : les lignes d'exemple
-- viennent de la maquette (L-583) ; le code écrit les vrais pourcentages (Shared/ChanceDetails).
--
-- Constantes : DRY_RUN = true : rien n'est écrit, le script imprime les mesures aux 6 tailles.
--   PREVIEW = nil | "x3Luck" | "ServerLuck" | "Zone6" (5 colis de la zone 6) : montre l'écran avec les lignes d'exemple de la maquette (pour une capture).
-- Rejouable : l'ancien UI_ChanceDetails est copié dans ServerStorage/MapBackups/<date>_UI_ChanceDetails_avant ; les ChancesButton
-- sont recréés (copie de la grille avant dans <date>_UI_ChancesButton_avant).

local DRY_RUN = true
local STYLED = false
local PREVIEW = nil

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui025_chances : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui025_chances : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local hex = Color3.fromHex
local SCREEN = "UI_ChanceDetails"
local RW, RH = 792, 346 -- v5 : retour à la v3, Root dessiné à 792 × 346 ; tout est posé en fractions de ces tailles
local ROOT_W_FRACTION = 0.94
local ROOT_MAX_W = 1030
local ROOT_H_FRACTION = 0.96 -- 96 % de la hauteur sous la barre Roblox au plus
local TOPBAR = 36
local MIN_BUTTON = 44
local TAB_H, TAB_STROKE, TAB_GAP, TAB_VISIBLE = 44, 5, 6, 3 -- v6.2 : onglet 44 px, contour 5 px, vide visible 6 px (12 en v6 : « éloigne moins les onglets »), 3 onglets entiers visibles (le reste défile)
local TAB_PAD = TAB_GAP + 2 * TAB_STROKE -- Padding du UIListLayout : 16 px (le contour ne prend pas de place dans la liste)
local TAB_COL_PX = TAB_VISIBLE * TAB_H + (TAB_VISIBLE - 1) * TAB_PAD + 2 * 6 -- 176 px : 3 onglets, marge de 6 px pour contour et anneau jaune
local TAB_COL_X, TAB_COL_Y, TAB_COL_W = 10, 52, 140 -- v6.2 : la colonne COMMENCE SOUS le ruban (bas du ruban à 42 : 6 px de fond au moins entre le ruban et le premier contour) et mesure 140 de large (134 en v6) pour que LEGENDARY garde une marge nette à 667 ; cotes de maquette (Root 792 × 346)
local TAB_FONT = 12 -- v6.2 : une seule taille pour les noms des onglets (BoxName), 12 px partout
local CONTENT_X = 158 -- v6.2 : ZoneBar, Shelf et Rarities décalés de 152 à 158 (la colonne est plus large de 6)
local ODDS_PILL_W, ODDS_PILL_H, ODDS_TAP_W, ODDS_TAP_H = 56, 16, 72, 44 -- v6 : pastille visible 56 × 16 (v4 : 56 × 22), contour 1,5 px, zone de tap 72 × 44 invisible
local UP_COLOR, DOWN_COLOR, SAME_COLOR = "#C8FF5A", "#FFB054", "#DCE5F5" -- After > Now : vert ; After < Now : orange ; égal : neutre
local MAX_VISIBLE_ROWS = 8
local VISIBLE_ROWS = { x3Luck = { 3, 5 }, ServerLuck = { 3, 3, 2 }, Zone6 = { 3, 5 } } -- Raretés + Objets ; Rayons + Raretés + Objets (maquette, comme la v3)
local SIZES = { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 }, { 844, 390 } }

-- Mesures : Root est borné par la largeur (0,94) et par la hauteur (écran moins la barre Roblox, 4 % de marge) ------------
local worstK = math.huge
for _, size in SIZES do
	local sw, sh = size[1], size[2]
	local rootW = math.min(ROOT_W_FRACTION * sw, ROOT_MAX_W, (sh - TOPBAR) * ROOT_H_FRACTION * RW / RH)
	local k = rootW / RW
	worstK = math.min(worstK, k)
	print(
		`[UI-025 v5] {sw}×{sh} : Root {math.floor(rootW)}×{math.floor(rootW * RH / RW)} px (k {string.format("%.2f", k)}), `
			.. `haut à {TOPBAR + 2} px, bas à {math.floor(TOPBAR + 2 + rootW * RH / RW)} px ; `
			.. `Close/onglets/flèches/ODDS : 44 px au moins (UISizeConstraint), plus petit texte : 11 px (UITextSizeConstraint), `
			.. `titre {math.floor(24 * k)} px`
	)
end
assert(worstK >= 0.75, `ui025_chances : échelle trop petite ({worstK}), les blocs ne tiennent plus.`)
-- v6 : 3 onglets entiers (3 x 44 + 2 x 22 + 12 = 188 px) doivent tenir sous le ruban, dans la hauteur de Root, à toutes les tailles ; l'écart visible entre deux onglets (22 - 2 x 5) est >= 12
assert(TAB_PAD - 2 * TAB_STROKE >= 6, "ui025_chances : l'écart visible entre deux onglets doit faire 6 px au moins (v6.2).")
assert(TAB_COL_Y - 42 >= 6, "ui025_chances : la colonne d'onglets doit commencer 6 px au moins sous le ruban (bas du ruban à 42).")
for _, size in SIZES do
	local rootW = math.min(ROOT_W_FRACTION * size[1], ROOT_MAX_W, (size[2] - TOPBAR) * ROOT_H_FRACTION * RW / RH)
	local k = rootW / RW
	local rootH = rootW * RH / RW
	local colBottom = 44 * k + TAB_COL_PX
	print(`[UI-025 v6.2] {size[1]}×{size[2]} : colonne BOX de {TAB_COL_PX} px sous le ruban : bas à {string.format("%.0f", colBottom)} px pour une fenêtre de {string.format("%.0f", rootH)} px ; écart visible {TAB_PAD - 2 * TAB_STROKE} px`)
	assert(colBottom <= rootH - 4, `ui025_chances : {size[1]}×{size[2]} : la colonne des onglets ({colBottom} px) dépasse la fenêtre ({rootH} px).`)
end
for mode, rows in VISIBLE_ROWS do
	local total = 0
	for _, n in rows do
		total += n
	end
	assert(total <= MAX_VISIBLE_ROWS, `ui025_chances : {mode} montre {total} lignes, {MAX_VISIBLE_ROWS} au plus.`)
	print(`[UI-025 v5] {mode} : {total} lignes visibles (≤ {MAX_VISIBLE_ROWS})`)
end
-- ODDS (v3) : zone de tap de 72 × 44 en y = 5 (44 px au moins), pastille visible de 56 × 22 au centre (y 16 à 38) ; le bouton vert (59 px, contour 3,8)
-- commence à 62 : la zone de tap ne le touche pas (49 < 58,2) et la pastille en est à plus de 17 px.
local ODDS_Y, BUY_Y, BUY_STROKE = 5, 62, 3.8
assert(ODDS_Y + ODDS_TAP_H < BUY_Y - BUY_STROKE, "ui025_chances : la zone de tap d'ODDS touche le bouton vert.")
assert(ODDS_PILL_H >= 14 and ODDS_TAP_H >= 44, "ui025_chances : pastille ODDS 14 px au moins (v5 : 16) et zone de tap 44 px au moins.")
print(`[UI-025 v5] ODDS : pastille {ODDS_PILL_W} × {ODDS_PILL_H}, zone de tap {ODDS_TAP_W} × {ODDS_TAP_H} (44 px de haut au moins), écart au bouton vert {string.format("%.1f", BUY_Y - BUY_STROKE - (ODDS_Y + ODDS_TAP_H))} px`)

local hud = StarterGui:FindFirstChild("UI_HUD")
local indexSrc = hud and hud:FindFirstChild("LeftRail") and hud.LeftRail:FindFirstChild("IndexButton")
local rewards = StarterGui:FindFirstChild("UI_Rewards")
local rewardsWindow = rewards and rewards:FindFirstChild("Window", true)
local closeSrc = rewardsWindow and rewardsWindow:FindFirstChild("CloseButton")
local shop = StarterGui:FindFirstChild("UI_RobuxShop_v2")
if STYLED then
	assert(indexSrc, "ui025_chances : UI_HUD.LeftRail.IndexButton (le bleu Index à cloner) introuvable.")
	assert(closeSrc, "ui025_chances : UI_Rewards...CloseButton (la croix à cloner) introuvable.")
end
local old = StarterGui:FindFirstChild(SCREEN)
print(
	`[UI-025 v5] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; phase {if STYLED then "habillée" else "grise"} ; `
		.. `{SCREEN} {if old then "existe (copie en sauvegarde puis recréé)" else "à créer"} ; `
		.. `UI_RobuxShop_v2 {if shop then "trouvée (ChancesButton posé sur BoostsSection et Crate)" else "ABSENTE (ChancesButton non posé)"}.`
)
if DRY_RUN then
	return
end

-- Sauvegarde ----------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local function backup(inst, suffix)
	if not inst then
		return
	end
	local name = `{os.date("!%Y-%m-%d")}_{suffix}_avant`
	local previous = backups:FindFirstChild(name)
	if previous then
		previous:Destroy()
	end
	local copy = inst:Clone()
	copy.Name = name
	copy.Parent = backups
end
backup(old, "UI_ChanceDetails")
if old then
	old:Destroy()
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

local function pos(bw, bh, x, y, w, h)
	return { Position = UDim2.fromScale(x / bw, y / bh), Size = UDim2.fromScale(w / bw, h / bh) }
end
local function rpx(x, y, w, h)
	return pos(RW, RH, x, y, w, h)
end

local function stroke(parent, thickness, color)
	make("UIStroke", "UIStroke", parent, {
		Color = color or Color3.new(0, 0, 0),
		Thickness = thickness,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		LineJoinMode = Enum.LineJoinMode.Round,
	})
end

local function box(name, parent, p, color, z, round)
	local f = make("Frame", name, parent, {
		Position = p.Position,
		Size = p.Size,
		BackgroundColor3 = if STYLED then color else Color3.fromRGB(160, 160, 160),
		BackgroundTransparency = if STYLED then 0 else 0.3,
		BorderSizePixel = 0,
		ZIndex = z,
	})
	if STYLED and round then
		make("UICorner", "UICorner", f, { CornerRadius = UDim.new(round, 0) })
	end
	return f
end

-- Texte : TextScaled AVANT TextWrapped ; 11 px au moins ; Montserrat Black (titre : Luckiest Guy).
local function label(name, parent, str, p, z, align, opts)
	opts = opts or {}
	local t = make("TextLabel", name, parent, {
		Position = p.Position,
		Size = p.Size,
		BackgroundTransparency = 1,
		Text = str,
		TextColor3 = opts.color or Color3.new(1, 1, 1),
		TextXAlignment = align or Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = z,
	})
	t.TextScaled = true
	t.TextWrapped = true
	make("UITextSizeConstraint", "UITextSizeConstraint", t, { MinTextSize = 11, MaxTextSize = opts.max or 18 })
	if STYLED then
		if opts.title then
			t.FontFace = Font.fromEnum(Enum.Font.LuckiestGuy)
		else
			t.Font = Enum.Font.GothamBlack
		end
		if not opts.noStroke then
			stroke(t, 0.09)
		end
	end
	return t
end

-- Bouton bleu Index cloné tel quel : texte, sans icône ni pastille ; 44 px de haut au moins ------------------------------
local function indexButton(name, text, parent, p, small)
	if not STYLED then
		return make("TextButton", name, parent, {
			Position = p.Position,
			Size = p.Size,
			Text = text,
			BackgroundColor3 = Color3.fromRGB(160, 160, 160),
			ZIndex = 5,
		})
	end
	local b = indexSrc:Clone()
	b.Name = name
	local ratio = b:FindFirstChildOfClass("UIAspectRatioConstraint")
	if ratio then
		ratio:Destroy()
	end
	for _, d in b:GetDescendants() do
		if d.Name == "IndexAlert" or d.Name == "Sunburst" or d.Name == "Sunburst_spin" or d.Name == "Icon" then
			d.Visible = false
		elseif d.Name == "Group 1" and d:IsA("GuiObject") then
			d.Visible = false
		elseif (d.Name == "Label" or d.Name == "LabelShadow") and d:IsA("TextLabel") then
			d.Text = text
			d.Position = UDim2.new(0.5, 0, d.Position.Y.Scale, 0)
		end
	end
	b.AnchorPoint = Vector2.new(0, 0)
	b.Position = p.Position
	b.Size = p.Size
	b.Visible = true
	b.ZIndex = 5
	if small then
		-- v3 : pastille ODDS : pas de hauteur mini (la zone de tap de 44 px est le ChancesButton transparent au-dessus), texte 11 px au moins
		for _, d in b:GetDescendants() do
			if (d.Name == "Label" or d.Name == "LabelShadow") and d:IsA("TextLabel") then
				d.TextScaled = true
				local cap = d:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
				cap.MinTextSize = 11
				cap.MaxTextSize = 13
				cap.Parent = d
			end
		end
		b.Interactable = false -- le toucher passe au ChancesButton transparent
	else
		make("UISizeConstraint", "UISizeConstraint", b, { MinSize = Vector2.new(MIN_BUTTON, MIN_BUTTON) })
	end
	b.Parent = parent
	return b
end

-- Lignes : ScrollingFrame vertical, rangées entières (hauteur en pixels), Template invisible cloné par le code -------------
local function list(name, parent, p, rowH, pad)
	local s = make("ScrollingFrame", name, parent, {
		Position = p.Position,
		Size = p.Size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = hex("#55C410"),
		VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
		ClipsDescendants = true,
		Visible = PREVIEW ~= nil,
	})
	make("UIListLayout", "UIListLayout", s, {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, pad),
	})
	-- Heading (contrat : Root.<bloc>.Heading) : 1re ligne, nom de la caisse ; les titres de colonnes sont ses enfants statiques
	local head = label("Heading", s, "", { Position = UDim2.new(), Size = UDim2.new(1, 0, 0, 14) }, 3, Enum.TextXAlignment.Left,
		{ color = hex("#AEB6CC"), noStroke = true, max = 14 })
	head.LayoutOrder = 0
	label("NowTitle", head, "NOW", { Position = UDim2.fromScale(0.44, 0), Size = UDim2.fromScale(0.24, 1) }, 3, Enum.TextXAlignment.Right,
		{ color = hex("#AEB6CC"), noStroke = true, max = 14 })
	label("AfterTitle", head, "AFTER", { Position = UDim2.fromScale(0.70, 0), Size = UDim2.fromScale(0.30, 1) }, 3, Enum.TextXAlignment.Right,
		{ color = hex("#AEB6CC"), noStroke = true, max = 14 })
	local wa = label("WhenActiveTitle", head, "WHEN ACTIVE", { Position = UDim2.fromScale(0.70, 0), Size = UDim2.fromScale(0.30, 1) }, 3,
		Enum.TextXAlignment.Right, { color = hex("#AEB6CC"), noStroke = true, max = 14 })
	wa.Visible = false
	-- Template : une ligne
	local t = make("Frame", "Template", s, {
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundColor3 = if STYLED then hex("#131B38") else Color3.fromRGB(160, 160, 160),
		BackgroundTransparency = if STYLED then 0 else 0.3,
		BorderSizePixel = 0,
		LayoutOrder = 1,
		Visible = false,
	})
	return s, t
end

local function nameCell(t, childName, rowH, colorHex)
	local l = label(childName, t, "", { Position = UDim2.fromScale(0.015, 0.1), Size = UDim2.fromScale(0.40, 0.8) }, 3, Enum.TextXAlignment.Left,
		{ max = 16 })
	if colorHex and STYLED then
		l.BackgroundTransparency = 0
		l.BackgroundColor3 = hex(colorHex) -- le code recolore selon la rareté (Config/Rarities)
		l.TextXAlignment = Enum.TextXAlignment.Center
	end
	return l
end
local function numberCells(t)
	local now = label("Now", t, "", { Position = UDim2.fromScale(0.44, 0), Size = UDim2.fromScale(0.24, 1) }, 3, Enum.TextXAlignment.Right, { max = 16 })
	local after = label("After", t, "", { Position = UDim2.fromScale(0.70, 0), Size = UDim2.fromScale(0.28, 1) }, 3, Enum.TextXAlignment.Right,
		{ max = 17, color = hex(SAME_COLOR) })
	local wa = label("WhenActive", t, "", { Position = UDim2.fromScale(0.70, 0), Size = UDim2.fromScale(0.28, 1) }, 3, Enum.TextXAlignment.Right,
		{ max = 17, color = hex(SAME_COLOR) })
	wa.Visible = false
	return now, after, wa
end

-- 1. UI_ChanceDetails ---------------------------------------------------------------------------------------------------
local gui = make("ScreenGui", SCREEN, StarterGui, {
	ResetOnSpawn = false,
	Enabled = PREVIEW ~= nil,
	ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 30,
})
local root = make("Frame", "Root", gui, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(ROOT_W_FRACTION, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
})
root:SetAttribute("UpColor", hex(UP_COLOR))
root:SetAttribute("DownColor", hex(DOWN_COLOR))
root:SetAttribute("SameColor", hex(SAME_COLOR))
make("UIAspectRatioConstraint", "UIAspectRatioConstraint", root, {
	AspectRatio = RW / RH,
	AspectType = Enum.AspectType.FitWithinMaxSize,
	DominantAxis = Enum.DominantAxis.Width,
})
make("UISizeConstraint", "UISizeConstraint", root, { MaxSize = Vector2.new(ROOT_MAX_W, ROOT_MAX_W * RH / RW) })

-- Décor : corps sombre sous un ruban bleu Index qui dépasse (relief)
local body = box("Body", root, rpx(6, 22, 780, 324), hex("#0B1226"), 1, 0.01)
local lip = box("RibbonLip", root, rpx(0, 4, 792, 38), hex("#366180"), 2, 0.02)
local face = box("RibbonFace", root, rpx(0, 0, 792, 38), hex("#AADBFF"), 3, 0.02)
local gloss = box("RibbonGloss", root, rpx(2, 2, 788, 9), Color3.new(1, 1, 1), 4, 0.3)
if STYLED then
	body.BackgroundColor3 = Color3.new(1, 1, 1)
	make("UIGradient", "UIGradient", body, { Color = ColorSequence.new(hex("#0F1730"), hex("#060A16")), Rotation = 90 })
	make("UIGradient", "UIGradient", face, { Color = ColorSequence.new(hex("#AADBFF"), hex("#62B1E8")), Rotation = 90 })
	gloss.BackgroundTransparency = 0.72
	for _, f in { body, lip } do
		make("UIStroke", "UIStroke", f, { Color = Color3.new(0, 0, 0), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter })
	end
end
label("Title", root, "", rpx(0, 2, 730, 34), 6, Enum.TextXAlignment.Center, { title = true, max = 24 })

-- La croix rouge des récompenses (une seule croix), 44 px au moins
local close
if STYLED then
	close = closeSrc:Clone()
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(0, 0)
	local p = rpx(740, -4, 46, 46) -- v3 : la croix des récompenses, qui dépasse du ruban
	close.Position, close.Size = p.Position, p.Size
	close.Visible = true
	close.ZIndex = 8
	make("UISizeConstraint", "UISizeConstraint", close, { MinSize = Vector2.new(36, 36) }) -- v3 : 36 px au moins (35,9 px à 667 × 317)
	close.Parent = root
else
	close = make("TextButton", "Close", root, { Position = rpx(740, -4, 46, 46).Position, Size = rpx(740, -4, 46, 46).Size, Text = "X", ZIndex = 8 })
end

-- Étiquette « BOX » au-dessus des onglets des caisses (la rareté du résultat s'appelle « ITEM RARITY » : deux mots pour deux notions)
local boxTitle = label("BoxTitle", root, "BOX", rpx(16, 46, 122, 14), 3, Enum.TextXAlignment.Left, { color = hex("#AEB6CC"), noStroke = true, max = 14 })
boxTitle.Visible = false -- v5 : caché comme sur la maquette ; le nom est gardé

-- Onglets des caisses, à gauche
local tabs = make("ScrollingFrame", "BoxTabs", root, {
	Position = rpx(TAB_COL_X, TAB_COL_Y, TAB_COL_W, TAB_COL_H).Position,
	Size = UDim2.new(TAB_COL_W / RW, 0, 0, TAB_COL_PX), -- v6 : exactement 3 onglets, hauteur en pixels
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	ScrollBarThickness = 0,
	ClipsDescendants = true, -- v6.2 : la colonne qui défile est rognée par son cadre, aucun onglet n'en sort (jamais sur le ruban ni sur un autre cadre)
	ZIndex = 3,
	Visible = PREVIEW ~= nil,
})
-- v6 : UNE colonne (UIListLayout), onglets de 44 px, Padding 22 px = 12 px de vide visible entre deux contours de 5 px ; ScrollingFrame de 3 onglets exactement, chaque onglet a son propre contour, aucun fond commun
make("UIListLayout", "UIListLayout", tabs, {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, TAB_PAD),
})
local tabTemplate = indexButton("Template", "", tabs, { Position = UDim2.new(), Size = UDim2.new(1, -12, 0, TAB_H) }) -- 6 px de marge de chaque côté : le contour ne touche pas le bord
tabTemplate.Visible = false
-- le texte du bouton Index est remplacé par BoxName (le code n'écrit que lui) : plus de LabelShadow
for _, n in { "Label", "LabelShadow" } do
	local l = tabTemplate:FindFirstChild(n)
	if l then
		if n == "Label" then
			l.Name = "BoxName"
			l.Text = ""
			l.TextScaled = true
			l.TextWrapped = true
			-- v6.2 : même police pour tous les onglets (12 px fixes) ; texte pleine largeur moins 8 px de chaque côté
			local cap = l:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
			cap.MinTextSize = TAB_FONT
			cap.MaxTextSize = TAB_FONT
			cap.Parent = l
			l.AnchorPoint = Vector2.new(0.5, l.AnchorPoint.Y)
			l.Size = UDim2.new(1, -16, l.Size.Y.Scale, l.Size.Y.Offset)
		else
			l:Destroy()
		end
	end
end
if not STYLED then
	label("BoxName", tabTemplate, "", { Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 1) }, 6, Enum.TextXAlignment.Center, { max = 16 })
end
local ring = make("Frame", "SelectedRing", tabTemplate, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 9 })
make("UIStroke", "UIStroke", ring, { Color = hex("#FFD91C"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Round })

-- Barre de zone
local zbar = make("Frame", "ZoneBar", root, {
	ClipsDescendants = false, -- v6 : le contour des flèches (5 px) n'est coupé sur aucun côté
	Position = rpx(CONTENT_X, 62, 300, 44).Position,
	Size = rpx(CONTENT_X, 62, 300, 44).Size,
	BackgroundTransparency = 1,
	Visible = PREVIEW ~= nil,
})
-- v6.1 : le chevron n'est plus un glyphe de police (son contour épais était rogné net par le cadre du TextLabel, d'où la tache noire dentelée) mais une
-- IMAGE : UI_Icon_Chevron (PNG 512, chevron blanc, contour #040435 régulier et lisse sur tout le tour, Icons/Manquantes_2026-12-13/). ImageLabel carré
-- « Chevron » de 50 % de la face du bouton (la face fait 39/44 de la hauteur), centré sur la face hors ombre ; le Next est la même image tournée de 180 degrés
-- (le contour est symétrique). Label et LabelShadow restent dans l'arbre, vides (aucun texte).
local function chevronImage()
	local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Icons")
	local decal = folder and folder:FindFirstChild("UI_Icon_Chevron", true)
	if decal and decal:IsA("Decal") then
		return decal.Texture -- la Texture (ID d'image), pas l'ID du Decal
	end
	warn("[UI-025 v6.1] Decal UI_Icon_Chevron introuvable dans Assets/Icons (à publier) : chevrons laissés vides.")
	return ""
end
local function chevron(btn, flip)
	for _, d in btn:GetDescendants() do
		if (d.Name == "Label" or d.Name == "LabelShadow") and d:IsA("TextLabel") then
			d.Text = ""
		end
	end
	local img = make("ImageLabel", "Chevron", btn, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 39 / 44 / 2),
		Size = UDim2.fromScale(0, 0.5), -- hauteur 0,5 du bouton (22 px sur 44), largeur = hauteur (UIAspectRatioConstraint)
		BackgroundTransparency = 1,
		Image = chevronImage(),
		ScaleType = Enum.ScaleType.Fit,
		Rotation = if flip then 180 else 0,
		ZIndex = 8,
		ClipsDescendants = false,
	})
	make("UIAspectRatioConstraint", "UIAspectRatioConstraint", img, { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height })
	return img
end
chevron(indexButton("PrevButton", "", zbar, { Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(44 / 300, 1) }), false)
chevron(indexButton("NextButton", "", zbar, { Position = UDim2.fromScale(256 / 300, 0), Size = UDim2.fromScale(44 / 300, 1) }), true)
label("ZoneName", zbar, "", { Position = UDim2.fromScale(50 / 300, 0), Size = UDim2.fromScale(200 / 300, 1) }, 3, Enum.TextXAlignment.Center, { max = 19 })

local noteLabel = label("Note", root, "", rpx(468, 262, 304, 76), 3, Enum.TextXAlignment.Left, { color = hex("#AEB6CC"), noStroke = true, max = 15 })
noteLabel.TextYAlignment = Enum.TextYAlignment.Top
noteLabel:SetAttribute("PositionWithShelf", rpx(468, 160, 304, 100).Position)
noteLabel:SetAttribute("SizeWithShelf", rpx(468, 160, 304, 100).Size)

-- Blocs (colonne de gauche : Rayons au-dessus, Raretés dessous ; colonne de droite : Objets)
-- Hauteur d'un bloc = Heading 22 + lignes × pas : Rayons et Raretés 26 + 3 (3 lignes = 106), Objets 30 + 4 (5 lignes = 188, 2 lignes = 86)
local shelf, shelfT = list("Shelf", root, rpx(CONTENT_X, 116, 300, 109), 26, 3) -- Server Luck : 3 rayons de 26 px
nameCell(shelfT, "BoxName", 26, "#B0B7C3")
numberCells(shelfT)
shelf.Heading.Text = "BOX ON SHELF"
local rarities, rarT = list("Rarities", root, rpx(CONTENT_X, 116, 300, 150), 38, 4) -- ×3 Luck : 3 lignes de 38 px
nameCell(rarT, "RarityName", 38, "#B0B7C3")
numberCells(rarT)
rarities.Heading.Text = "ITEM RARITY"
rarities:SetAttribute("RowHeightWithShelf", 26) -- quand Shelf est visible : lignes de 26 px (le code l'applique ; sinon la liste défile)
local items, itemT = list("Items", root, rpx(468, 62, 304, 188), 30, 4) -- 5 lignes de 30 px visibles, la liste défile
nameCell(itemT, "ItemName", 30, nil)
numberCells(itemT)
items.Heading.Text = "ITEMS · ALL VERSIONS"
itemT.ItemName.Size = UDim2.fromScale(0.46, 0.8)
itemT.ItemName.TextTruncate = Enum.TextTruncate.AtEnd
itemT.Now.Position, itemT.Now.Size = UDim2.fromScale(0.48, 0), UDim2.fromScale(0.24, 1)
itemT.After.Position, itemT.After.Size = UDim2.fromScale(0.73, 0), UDim2.fromScale(0.25, 1)
items.Heading.NowTitle.Position, items.Heading.NowTitle.Size = itemT.Now.Position, itemT.Now.Size
items.Heading.AfterTitle.Position, items.Heading.AfterTitle.Size = itemT.After.Position, itemT.After.Size
rarities:SetAttribute("PositionNoShelf", rpx(CONTENT_X, 116, 300, 150).Position) -- sans Rayons, Raretés prend la place de Shelf
rarities:SetAttribute("SizeNoShelf", rpx(CONTENT_X, 116, 300, 150).Size)
rarities:SetAttribute("PositionWithShelf", rpx(CONTENT_X, 229, 300, 109).Position) -- avec Rayons : sous Shelf
rarities:SetAttribute("SizeWithShelf", rpx(CONTENT_X, 229, 300, 109).Size)
items:SetAttribute("SizeWithShelf", rpx(468, 62, 304, 86).Size) -- Server Luck : 2 lignes d'objets

-- Exemple de la maquette (capture seulement). Chiffres de L-583 ; les autres sont des gabarits « xx.xx% » (couleur neutre : aucune hausse inventée).
if PREVIEW then
	root.Title.Text = if PREVIEW == "ServerLuck" then "DROP CHANCES (%) · ×2 SERVER LUCK" else "DROP CHANCES (%) · ×3 LUCK" -- v3 : nouveau titre
	zbar.ZoneName.Text = if PREVIEW == "Zone6" then "ZONE 6" else "ZONE 3"
	root.Note.Text = if PREVIEW ~= "ServerLuck"
		then "×3 Luck boosts the boxes you open. Item chances: all versions."
		else "New boxes have better rarity odds. Boxes already on display keep their rarity. Item chances: all versions."
	local RC = { Common = "#B0B7C3", Uncommon = "#2FE08F", Rare = "#2F9BFF", Epic = "#A855F7", Legendary = "#FFC21A", Mythic = "#FF3B5C", Secret = "#FF3B3B" } -- Config/Rarities
	-- After > Now : vert ; After < Now : orange ; égal ou gabarit : neutre
	local function toneFor(now, after)
		local a, b = tonumber((string.gsub(now, "%%", ""))), tonumber((string.gsub(after, "%%", "")))
		if a and b then
			return if b > a then UP_COLOR elseif b < a then DOWN_COLOR else SAME_COLOR
		end
		return SAME_COLOR
	end
	local function fill(parent, template, rows, nameChild)
		for i, r in rows do
			local row = template:Clone()
			row.Name = `Row_{i}`
			row.Visible = true
			row.LayoutOrder = i
			row[nameChild].Text = r[1]
			if r[4] and STYLED then
				row[nameChild].BackgroundColor3 = hex(RC[r[4]])
			end
			row.Now.Text, row.After.Text = r[2], r[3]
			row.After.TextColor3 = hex(toneFor(r[2], r[3]))
			row.Parent = parent
		end
	end
	-- v3 : tous les colis de la zone (Rarities.ZoneOdds) ; zone 3 : Common, Uncommon, Rare ; zone 6 : Rare, Epic, Legendary, Mythic, Secret (5)
	local tabNames = if PREVIEW == "Zone6" then { "RARE", "EPIC", "LEGENDARY", "MYTHIC", "SECRET" } else { "COMMON", "UNCOMMON", "RARE" }
	for i, n in tabNames do
		local b = tabTemplate:Clone()
		b.Name = `Box_{n}`
		b.Visible = true
		b.LayoutOrder = i
		b.BoxName.Text = n
		b.SelectedRing.Visible = i == (if PREVIEW == "Zone6" then 3 else 2)
		b.Parent = tabs
	end
	local itemRows = 5 -- v5 : ×3 Luck : 3 raretés + 5 objets visibles (la liste défile)
	if PREVIEW == "Zone6" then
		-- colis Legendary sélectionné : gabarits « xx.xx% » (aucun chiffre inventé), 3 raretés + 5 objets = 8 lignes
		rarities.Position, rarities.Size = rarities:GetAttribute("PositionNoShelf"), rarities:GetAttribute("SizeNoShelf")
		fill(rarities, rarT, { { "LEGENDARY", "xx.xx%", "xx.xx%", "Legendary" }, { "EPIC", "xx.xx%", "xx.xx%", "Epic" }, { "RARE", "xx.xx%", "xx.xx%", "Rare" } }, "RarityName")
	elseif PREVIEW == "x3Luck" then
		rarities.Position, rarities.Size = rarities:GetAttribute("PositionNoShelf"), rarities:GetAttribute("SizeNoShelf")
		fill(rarities, rarT, { { "RARE", "0.94%", "3.19%", "Rare" }, { "UNCOMMON", "72.96%", "71.30%", "Uncommon" }, { "COMMON", "26.10%", "25.51%", "Common" } }, "RarityName")
	else
		itemRows = 2 -- Server Luck : 3 rayons + 3 raretés + 2 objets (8 lignes)
		items.Size = items:GetAttribute("SizeWithShelf")
		rarities.Position, rarities.Size = rarities:GetAttribute("PositionWithShelf"), rarities:GetAttribute("SizeWithShelf")
		rarT.Size = UDim2.new(1, 0, 0, rarities:GetAttribute("RowHeightWithShelf"))
		root.Note.Position, root.Note.Size = root.Note:GetAttribute("PositionWithShelf"), root.Note:GetAttribute("SizeWithShelf")
		shelf.Visible = true
		fill(shelf, shelfT, { { "RARE", "2%", "2.99%", "Rare" }, { "UNCOMMON", "65%", "97.01%", "Uncommon" }, { "COMMON", "33%", "0%", "Common" } }, "BoxName")
		fill(rarities, rarT, { { "RARE", "xx.xx%", "xx.xx%", "Rare" }, { "UNCOMMON", "xx.xx%", "xx.xx%", "Uncommon" }, { "COMMON", "xx.xx%", "xx.xx%", "Common" } }, "RarityName")
	end
	items.Visible = true
	rarities.Visible = true
	tabs.Visible = true
	zbar.Visible = true
	local names = if PREVIEW == "Zone6"
		then { "Item A", "Item B", "Item C", "Item D", "Item E", "Item F", "Item G", "Item H" } -- gabarits de zone 6 (les vrais noms viennent de Config)
		else { "Decorated Tree", "Golden Reindeer", "Crystal Snowflake", "Santa's Sleigh", "Snow Globe", "Nutcracker", "Candy Cane", "Snowman" }
	local rowsI = {}
	for i, n in names do -- la liste défile : 8 objets, 5 ou 2 visibles
		rowsI[i] = { n, "xx.xx%", "xx.xx%" }
	end
	fill(items, itemT, rowsI, "ItemName")
	print(`[UI-025 v5] aperçu {PREVIEW} : {itemRows} objets visibles sur {#names} (la liste défile).`)
end

-- 2. ChancesButton sur les cartes de UI_RobuxShop_v2 ------------------------------------------------------------------------
local function dig(rootInst, ...)
	local cur = rootInst
	for _, n in { ... } do
		cur = cur and cur:FindFirstChild(n)
	end
	return cur
end

local function addOdds(card, visible)
	local oldBtn = card:FindFirstChild("ChancesButton")
	if oldBtn then
		oldBtn:Destroy()
	end
	local top = card.ZIndex
	for _, d in card:GetDescendants() do
		if d:IsA("GuiObject") and d.ZIndex > top then
			top = d.ZIndex
		end
	end
	-- v3 (maquette : carte 714 × 134) : ChancesButton = zone de tap TRANSPARENTE de 72 × 44 en (627, 5), 44 px de haut au moins ; la pastille « Pill »
	-- (clone du bleu Index, 56 × 22, texte « ODDS » 11 px au moins) est au centre. Le code ne touche que ChancesButton (Visible, Activated).
	local p = pos(714, 134, 635, ODDS_Y, ODDS_TAP_W, ODDS_TAP_H) -- v5 : centrée sur la pastille de la maquette (671, 27)
	local b = make("TextButton", "ChancesButton", card, {
		Position = p.Position,
		Size = p.Size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = top + 1,
	})
	make("UISizeConstraint", "UISizeConstraint", b, { MinSize = Vector2.new(ODDS_TAP_W, MIN_BUTTON) }) -- 72 × 44 au moins : la pastille (0,56 × 0,36 de la zone) fait alors 40 × 16
	local pill
	if STYLED then
		pill = indexButton("Pill", "ODDS", b, { Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(ODDS_PILL_W / ODDS_TAP_W, ODDS_PILL_H / ODDS_TAP_H) }, true)
		pill.AnchorPoint = Vector2.new(0.5, 0.5)
		pill.ZIndex = top + 2
		for _, d in pill:GetDescendants() do
			if d:IsA("GuiObject") then
				d.ZIndex += top + 1
			end
		end
	else
		pill = make("Frame", "Pill", b, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(ODDS_PILL_W / ODDS_TAP_W, ODDS_PILL_H / ODDS_TAP_H),
			BackgroundColor3 = Color3.fromRGB(160, 160, 160),
			BorderSizePixel = 0,
			ZIndex = top + 2,
		})
		label("Label", pill, "ODDS", { Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 1) }, top + 3, Enum.TextXAlignment.Center, { max = 13 })
	end
	b.Visible = visible
	return b
end

if shop then
	backup(dig(shop, "Root", "Window", "List", "Content", "BoostsSection", "Grid"), "UI_ChancesButton")
	local made = {}
	local grid = dig(shop, "Root", "Window", "List", "Content", "BoostsSection", "Grid")
	if grid then
		local template = grid:FindFirstChild("Template")
		if template then
			addOdds(template, false)
			table.insert(made, "BoostsSection.Grid.Template (caché)")
		end
		for _, card in grid:GetChildren() do
			if card:IsA("Frame") and card ~= template then
				local isLuck = false
				for _, d in card:GetDescendants() do
					if d:IsA("TextLabel") and string.find(string.upper(d.Text), "LUCK", 1, true) then
						isLuck = true
						break
					end
				end
				if isLuck then
					addOdds(card, true)
					table.insert(made, `{card.Name} (visible)`)
				end
			end
		end
	else
		warn("[UI-025 v5] BoostsSection.Grid introuvable : ChancesButton non posé sur les boosts.")
	end
	local crate = shop:FindFirstChild("Crate", true)
	if crate and crate:IsA("GuiObject") then
		addOdds(crate, true)
		table.insert(made, "Crate (visible)")
	end
	print("[UI-025 v5] ChancesButton posé sur : " .. table.concat(made, " ; "))
end
print(`[UI-025 v5] {SCREEN} construit ({if STYLED then "habillé" else "gris"}). Sauvegardes : ServerStorage/MapBackups/*_UI_ChanceDetails_avant, *_UI_ChancesButton_avant.`)

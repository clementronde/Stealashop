--!nonstrict
-- boutique_v26_layouts.luau (liaison L-915 point 1 : « la v26 n'a ni UIGridLayout ni UIListLayout dans ses grilles ; pose les layouts »).
--
-- BUT : l'écran UI_RobuxShop_v2_F2R (boutique v26 validée par Clément, posée par f2r_ui_boutique_v9_code_pret.luau, SANS les cartes
-- d'aperçu) a 7 grilles de cartes dont le code de Cantin clone les modèles (Template, Template_Cash, Template_Speed, Template_OpenNow
-- et le Template de GridLarge / GridWide : RobuxShopController.cloneCard donne LayoutOrder = offer.order, Visible = true, Parent = le
-- parent du modèle). Sans layout, toutes les copies se poseraient au même endroit. Ce script ajoute à chaque grille le UIGridLayout
-- qui redonne EXACTEMENT le placement de la maquette (cartes Preview_* de f2r_ui_boutique_v9_pret.luau, Figma 844 x 390).
--
-- À LANCER par l'exécutant Studio, en Edit, dans le LAB ou le DEV (jamais le TEST ni la PROD : le script refuse leurs places).
-- DRY_RUN = true : rien n'est écrit, le script dit seulement ce qu'il ferait. Passer DRY_RUN à false pour écrire.
-- REJOUABLE : une grille qui a déjà un UIGridLayout ou un UIListLayout est laissée telle quelle (« déjà là ») ; une grille dont la
-- hauteur n'est plus celle de la maquette est laissée aussi (avertissement). Rien d'autre n'est touché (aucun script posé, aucun nom,
-- aucune couleur, aucune image). Après le lancement : save_place et une ligne dans docs/claude/journal-studio.md.
--
-- CE QUE LE SCRIPT FAIT SUR CHAQUE GRILLE (Grid de GamepassesSection, BoostsSection, CashSection, SpeedSection ; GridLarge et GridWide
-- de CashSection ; GridLarge de SpeedSection) :
--   1. UIGridLayout : CellSize et CellPadding en Scale de la grille (X sur sa largeur, Y sur sa hauteur), SortOrder = LayoutOrder,
--      FillDirection = Horizontal, FillDirectionMaxCells = nombre de colonnes de la maquette, HorizontalAlignment = Center (la maquette
--      centre aussi la dernière rangée incomplète : carte 3 des packs de gamepass), VerticalAlignment = Top, StartCorner = TopLeft.
--      Toujours un UIGridLayout, même pour une seule colonne (Boosts, GridWide) : readGridFit de Cantin ne lit que lui (un
--      UIListLayout ferait renoncer à fitGrid) ; une colonne = FillDirectionMaxCells 1.
--   2. La marge haute (= la marge basse) de la maquette est absorbée par le cadre de la grille : Position.Y monte de la marge et
--      Size.Y se réduit des deux marges (les Template y retrouvent leur place, les cartes s'alignent en haut du cadre quel que soit
--      leur nombre). Sans cela il faudrait un UIPadding, dont le Scale change la base des Scale des cellules. Le cadre de la grille
--      est transparent et ne porte rien : seul son rectangle change, de quelques pixels.
--   3. OMBRES (demande du chef de projet) : dans la maquette chaque modèle Template* a un frère F2R_Shadow_Template* (rectangle noir
--      à 45 % décalé vers le bas) que le code ne clone pas ; dans une grille à UIGridLayout ce frère prendrait une cellule et la copie
--      n'aurait plus d'ombre. Pour chaque modèle qui a son ombre, le script fabrique un cadre transparent du NOM du modèle (invisible,
--      même ZIndex, celui que le code clone et dont il règle LayoutOrder et Visible) qui contient : Shadow (l'ombre, en premier, décalée
--      comme dans la maquette, en fraction de la carte : dx, dy lus sur le modèle et son ombre) puis Card (le modèle d'origine renommé,
--      Size 1,1, Visible = true ; tout ce qu'il contient est inchangé). Contrôle fait dans le code de Cantin (origin/main,
--      RobuxShopController et Contract/Find) : tout y est cherché par Find.path = FindFirstChild(nom, true), donc Icon, Price, BuyButton,
--      Owned, Clip.Watermark, Count… se retrouvent dans Card ; aucune lecture de Size, Position, couleur ou enfant direct du modèle ;
--      paintCard (attribut CardColor et UIGradient / Studs enfants DIRECTS) ne fait rien aujourd'hui (aucun CardColor dans la v26) : si
--      CardColor est posé un jour sur un modèle, le script ne l'enveloppe pas (avertissement) et Cantin devra faire chercher ces
--      enfants dans Card. Le cadre porte la taille de la cellule : l'ombre dépasse de quelques px sous la cellule (pas de clip).
--   4. Attribut Columns posé s'il est absent (le code de Cantin le lit sur chaque Grid : L-204).
--   5. Contrôles (avertissements, rien n'est supprimé) : Template* et F2R_Shadow_Template* doivent être invisibles (un modèle visible
--      prendrait une cellule), plus aucun Preview_* ni F2R_Shadow_Preview_* visible (même raison).
--
-- MESURES PRISES DANS LA MAQUETTE (f2r_ui_boutique_v9_pret.luau, cartes Preview_*, toutes en fraction de la grille) :
--   GamepassesSection.Grid  (3 cartes, 2 colonnes, grille 542 x 236 px à 844 x 390) : cartes 0.484808 x 0.473059 ; positions (x ; y) en fraction de la grille : (0.005540 ; 0.009989), (0.509652 ; 0.009989), (0.257596 ; 0.516952)
--       marge haut = marge bas = 0.009989 de la grille ; écart X = 0.019304 ; écart Y (pas - hauteur) = 0.033904
--   BoostsSection.Grid  (12 cartes, 1 colonne, grille 541 x 1040 px à 844 x 390) : cartes 0.988919 x 0.075527 ; positions (x ; y) en fraction de la grille : (0.005541 ; 0.002262), (0.005541 ; 0.085379), (0.005541 ; 0.169063), (0.005541 ; 0.252746), (0.005541 ; 0.336429), (0.005541 ; 0.420112), (0.005541 ; 0.503795), (0.005541 ; 0.587478), (0.005541 ; 0.671161), (0.005541 ; 0.754845), (0.005541 ; 0.838528), (0.005541 ; 0.922211)
--       marge haut = marge bas = 0.002262 de la grille ; écart X = 0.000000 ; écart Y (pas - hauteur) = 0.008105
--   CashSection.Grid  (3 cartes, 3 colonnes, grille 541 x 116 px à 844 x 390) : cartes 0.316866 x 0.959596 ; positions (x ; y) en fraction de la grille : (0.005545 ; 0.020202), (0.341574 ; 0.020202), (0.677589 ; 0.020202)
--       marge haut = marge bas = 0.020202 de la grille ; écart X = 0.019156 ; écart Y (pas - hauteur) = 0.088971 (une seule rangée : écart Y choisi = écart X en px, hors maquette)
--   CashSection.GridLarge  (2 cartes, 2 colonnes, grille 541 x 140 px à 844 x 390) : cartes 0.484889 x 0.966429 ; positions (x ; y) en fraction de la grille : (0.005541 ; 0.016785), (0.509571 ; 0.016785)
--       marge haut = marge bas = 0.016785 de la grille ; écart X = 0.019141 ; écart Y (pas - hauteur) = 0.073925 (une seule rangée : écart Y choisi = écart X en px, hors maquette)
--   CashSection.GridWide  (1 cartes, 1 colonne, grille 541 x 133 px à 844 x 390) : cartes 0.988919 x 0.964725 ; positions (x ; y) en fraction de la grille : (0.005541 ; 0.017638)
--       marge haut = marge bas = 0.017638 de la grille ; écart X = 0.000000 ; écart Y (pas - hauteur) = 0.000000 (une seule rangée : écart Y choisi = écart X en px, hors maquette)
--   SpeedSection.Grid  (3 cartes, 3 colonnes, grille 541 x 116 px à 844 x 390) : cartes 0.316866 x 0.959596 ; positions (x ; y) en fraction de la grille : (0.005545 ; 0.020202), (0.341574 ; 0.020202), (0.677589 ; 0.020202)
--       marge haut = marge bas = 0.020202 de la grille ; écart X = 0.019156 ; écart Y (pas - hauteur) = 0.088971 (une seule rangée : écart Y choisi = écart X en px, hors maquette)
--   SpeedSection.GridLarge  (2 cartes, 2 colonnes, grille 541 x 140 px à 844 x 390) : cartes 0.484889 x 0.966429 ; positions (x ; y) en fraction de la grille : (0.005541 ; 0.016785), (0.509571 ; 0.016785)
--       marge haut = marge bas = 0.016785 de la grille ; écart X = 0.019141 ; écart Y (pas - hauteur) = 0.073925 (une seule rangée : écart Y choisi = écart X en px, hors maquette)
--
-- CALCUL (par grille ; x1, y1 = première carte, w, h = taille d'une carte, mh = marge haute = marge basse = y1 ; k = 1 - 2 mh) :
--   cols       = nombre de cartes de la première rangée
--   padX       = (x2 - x1) - w                       (moyenne des écarts de la rangée ; 0 pour une colonne)
--   gap        = ((y de la dernière rangée) - y1) / (rangées - 1) - h     (rangée unique : écart horizontal converti en px)
--   cellH      = h / k          padY = gap / k       (Scale Y relatifs à la grille RÉDUITE)
--   Position.Y = Position.Y de la maquette + mh * Size.Y de la maquette ;   Size.Y = Size.Y de la maquette * k
--   cellW = w ; CellPadding.X = padX (la grille garde sa largeur : le centrage horizontal redonne la marge gauche = droite de la maquette).
-- Boosts : la maquette a 12 cartes, la 1re à 0,002262 et la 2e à 0,085379 (pas 0,083117) puis un pas régulier de 0,083683 : le layout
-- prend le pas moyen 0,083632 (écart de 0,54 px au plus à 844 x 390, 0,85 px à 1920 x 1022). Aucune autre grille n'a d'écart de pas.
-- BANC : tools/clement/figma2roblox/banc_layouts_boutique.py relit les lignes GRIDS de CE fichier, simule UIGridLayout (colonnes,
-- centrage de chaque rangée, alignement haut) et compare chaque carte de la maquette (position et taille, en px) à 844 x 390, 844 x 332
-- (zone sûre sous la barre Roblox) et 1920 x 1022 : écart <= 1 px exigé.
--
-- À VÉRIFIER EN PLAY (Cantin ou Clément, DEV, 844 x 390 puis PC) : (a0) l'ombre sous chaque copie, au même décalage que la maquette ; (a) la dernière rangée incomplète des packs de gamepass est bien
-- centrée par Roblox (supposé d'après HorizontalAlignment = Center) ; (c) nombre réel de boosts : la grille Boosts garde la hauteur de 12 cartes (le code ne la réduit pas sans rapport d'aspect sur la
-- section) ; (d) ordre = LayoutOrder = offer.order.

local DRY_RUN = true

local SCREENS = { "UI_RobuxShop_v2_F2R", "UI_RobuxShop_v2" } -- traités s'ils existent dans StarterGui
local REFUSED_PLACES = { [121215476173365] = "PROD", [94785952318518] = "TEST" }

-- Une ligne par grille (le banc Python relit ce tableau tel quel : une ligne = une grille, ne pas la couper).
local GRIDS = {
	{ section = "GamepassesSection", grid = "Grid", cols = 2, cellW = 0.484808, cellH = 0.482702, padX = 0.019304, padY = 0.034595, posY0 = 0.416570, sizeY0 = 0.577659, posY = 0.422340, sizeY = 0.566119 },
	{ section = "BoostsSection", grid = "Grid", cols = 1, cellW = 0.988919, cellH = 0.075870, padX = 0.000000, padY = 0.008142, posY0 = 0.030625, sizeY0 = 0.967188, posY = 0.032813, sizeY = 0.962812 },
	{ section = "CashSection", grid = "Grid", cols = 3, cellW = 0.316866, cellH = 1.000000, padX = 0.019156, padY = 0.092718, posY0 = 0.076017, sizeY0 = 0.269546, posY = 0.081462, sizeY = 0.258655 },
	{ section = "CashSection", grid = "GridLarge", cols = 2, cellW = 0.484889, cellH = 1.000000, padX = 0.019141, padY = 0.076493, posY0 = 0.353487, sizeY0 = 0.324412, posY = 0.358932, sizeY = 0.313521 },
	{ section = "CashSection", grid = "GridWide", cols = 1, cellW = 0.988919, cellH = 1.000000, padX = 0.000000, padY = 0.000000, posY0 = 0.685818, sizeY0 = 0.308737, posY = 0.691264, sizeY = 0.297846 },
	{ section = "SpeedSection", grid = "Grid", cols = 3, cellW = 0.316866, cellH = 1.000000, padX = 0.019156, padY = 0.092717, posY0 = 0.111263, sizeY0 = 0.394451, posY = 0.119232, sizeY = 0.378514 },
	{ section = "SpeedSection", grid = "GridLarge", cols = 2, cellW = 0.484889, cellH = 1.000000, padX = 0.019141, padY = 0.076493, posY0 = 0.517289, sizeY0 = 0.474742, posY = 0.525258, sizeY = 0.458804 },
}

local StarterGui = game:GetService("StarterGui")
local EPS = 0.0005

local function log(message: string)
	print("[BoutiqueLayouts] " .. message)
end

local function warnLine(message: string)
	warn("[BoutiqueLayouts] " .. message)
end

local function near(a: number, b: number): boolean
	return math.abs(a - b) <= EPS
end

local function hasLayout(grid: Instance): Instance?
	for _, child in grid:GetChildren() do
		if child:IsA("UIGridLayout") or child:IsA("UIListLayout") or child:IsA("UIPageLayout") or child:IsA("UITableLayout") then
			return child
		end
	end
	return nil
end

-- Enveloppe chaque modèle Template* qui a son frère F2R_Shadow_<nom> : cadre transparent <nom> { Shadow, Card }.
local function wrapTemplates(grid: GuiObject, label: string): number
	local wrapped = 0
	for _, child in grid:GetChildren() do
		if child:IsA("Frame") and string.sub(child.Name, 1, 8) == "Template" and child:FindFirstChild("Card") == nil then
			local card = child :: Frame
			local shadowNode = grid:FindFirstChild("F2R_Shadow_" .. card.Name)
			if shadowNode == nil or not shadowNode:IsA("Frame") then
				continue
			end
			local shadow = shadowNode :: Frame
			if card:GetAttribute("CardColor") ~= nil then
				warnLine(label .. "." .. card.Name .. " : attribut CardColor posé, enveloppe non faite (paintCard lit les UIGradient enfants directs du modèle).")
				continue
			end
			local dx = (shadow.Position.X.Scale - card.Position.X.Scale) / card.Size.X.Scale
			local dy = (shadow.Position.Y.Scale - card.Position.Y.Scale) / card.Size.Y.Scale
			log(label .. "." .. card.Name .. " : enveloppe { Shadow (décalage " .. string.format("%.6f ; %.6f", dx, dy) .. " de la carte), Card }" .. (if DRY_RUN then " (DRY_RUN)" else ""))
			if not DRY_RUN then
				local wrapper = Instance.new("Frame")
				wrapper.Name = card.Name
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Position = card.Position
				wrapper.Size = card.Size
				wrapper.Visible = false -- modèle invisible : le code le clone puis met Visible = true sur la copie
				wrapper.ZIndex = card.ZIndex
				wrapper.LayoutOrder = card.LayoutOrder
				wrapper.ClipsDescendants = false
				shadow.Name = "Shadow"
				shadow.Position = UDim2.new(dx, 0, dy, 0)
				shadow.Size = UDim2.new(1, 0, 1, 0)
				shadow.Visible = true
				shadow.ZIndex = 1
				shadow.Parent = wrapper -- l'ombre d'abord
				card.Name = "Card"
				card.Position = UDim2.new(0, 0, 0, 0)
				card.Size = UDim2.new(1, 0, 1, 0)
				card.Visible = true
				card.Parent = wrapper
				wrapper.Parent = grid
			end
			wrapped += 1
		end
	end
	return wrapped
end

if REFUSED_PLACES[game.PlaceId] then
	error("[BoutiqueLayouts] refusé : place " .. REFUSED_PLACES[game.PlaceId] .. " (DEV ou LAB seulement).")
end

local added, already, skipped, missing, wrappedTotal = 0, 0, 0, 0, 0
for _, screenName in SCREENS do
	local gui = StarterGui:FindFirstChild(screenName)
	if gui == nil then
		log(screenName .. " absent de StarterGui : rien à faire pour lui.")
		continue
	end
	for _, spec in GRIDS do
		local label = screenName .. "." .. spec.section .. "." .. spec.grid
		local section = gui:FindFirstChild(spec.section, true)
		local grid = if section then section:FindFirstChild(spec.grid) else nil
		if grid == nil or not grid:IsA("GuiObject") then
			warnLine(label .. " introuvable : ignorée.")
			missing += 1
			continue
		end
		wrappedTotal += wrapTemplates(grid :: GuiObject, label)
		local existing = hasLayout(grid)
		if existing then
			log(label .. " : déjà là (" .. existing.ClassName .. " " .. existing.Name .. "), non touchée.")
			already += 1
			continue
		end
		local gridObject = grid :: GuiObject
		if not near(gridObject.Size.Y.Scale, spec.sizeY0) or not near(gridObject.Position.Y.Scale, spec.posY0) then
			warnLine(label .. " : position/hauteur différentes de la maquette (Y " .. gridObject.Position.Y.Scale .. " / " .. gridObject.Size.Y.Scale .. ", attendu " .. spec.posY0 .. " / " .. spec.sizeY0 .. ") : ignorée, à recalculer.")
			skipped += 1
			continue
		end
		for _, child in gridObject:GetChildren() do
			if child:IsA("GuiObject") then
				local object = child :: GuiObject
				local isModel = string.sub(object.Name, 1, 8) == "Template" or string.sub(object.Name, 1, 19) == "F2R_Shadow_Template"
				if object.Visible and (isModel or string.sub(object.Name, 1, 8) == "Preview_" or string.sub(object.Name, 1, 19) == "F2R_Shadow_Preview_") then
					warnLine(label .. " : " .. object.Name .. " est visible, il prendrait une cellule du layout (à cacher ou retirer).")
				end
			end
		end
		log(label .. " : UIGridLayout " .. spec.cols .. " col., CellSize (" .. spec.cellW .. ", " .. spec.cellH .. "), CellPadding (" .. spec.padX .. ", " .. spec.padY .. "), cadre Y " .. spec.posY0 .. " / " .. spec.sizeY0 .. " -> " .. spec.posY .. " / " .. spec.sizeY .. (if DRY_RUN then " (DRY_RUN)" else ""))
		if not DRY_RUN then
			local layout = Instance.new("UIGridLayout")
			layout.FillDirection = Enum.FillDirection.Horizontal
			layout.FillDirectionMaxCells = spec.cols
			layout.SortOrder = Enum.SortOrder.LayoutOrder
			layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			layout.VerticalAlignment = Enum.VerticalAlignment.Top
			layout.StartCorner = Enum.StartCorner.TopLeft
			layout.CellSize = UDim2.new(spec.cellW, 0, spec.cellH, 0)
			layout.CellPadding = UDim2.new(spec.padX, 0, spec.padY, 0)
			local position, size = gridObject.Position, gridObject.Size
			gridObject.Position = UDim2.new(position.X.Scale, position.X.Offset, spec.posY, position.Y.Offset)
			gridObject.Size = UDim2.new(size.X.Scale, size.X.Offset, spec.sizeY, size.Y.Offset)
			if gridObject:GetAttribute("Columns") == nil then
				gridObject:SetAttribute("Columns", spec.cols)
			end
			layout.Parent = gridObject
		end
		added += 1
	end
end

log((if DRY_RUN then "DRY_RUN : " else "") .. added .. " layout(s) " .. (if DRY_RUN then "seraient posés" else "posés") .. ", " .. already .. " déjà là, " .. skipped .. " ignorée(s) (hauteur changée), " .. missing .. " grille(s) introuvable(s) ; " .. wrappedTotal .. " modèle(s) " .. (if DRY_RUN then "seraient enveloppés" else "enveloppés") .. " avec leur ombre.")

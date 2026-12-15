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
-- REJOUABLE : une grille dont le layout a été posé par ce script (attribut BoutiqueLayoutsV26 sur la grille) est REPOSÉE (l'ancien
-- layout du script est détruit, le cadre est remis à la valeur absolue du tableau GRIDS) ; une grille avec un layout d'un autre auteur
-- est laissée telle quelle (« déjà là »). Rien d'autre n'est touché (aucun script posé, aucun nom,
-- aucune couleur, aucune image). Après le lancement : save_place et une ligne dans docs/claude/journal-studio.md.
--
-- CE QUE LE SCRIPT FAIT SUR CHAQUE GRILLE (Grid de GamepassesSection, BoostsSection, CashSection, SpeedSection ; GridLarge et GridWide
-- de CashSection ; GridLarge de SpeedSection) :
--   1. UIGridLayout : CellSize et CellPadding en Scale de la grille (X sur sa largeur, Y sur sa hauteur), SortOrder = LayoutOrder,
--      FillDirection = Horizontal, FillDirectionMaxCells = nombre de colonnes de la maquette, HorizontalAlignment = Center (la maquette
--      centre aussi la dernière rangée incomplète : carte 3 des packs de gamepass), VerticalAlignment = Top, StartCorner = TopLeft.
--      Un UIGridLayout aussi pour une seule colonne (Boosts, GridWide) : readGridFit de Cantin ne lit que lui ; une colonne =
--      FillDirectionMaxCells 1. Exception : Gamepasses.Grid (3c).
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
--   3b. RETRAIT des F2R_Shadow_Preview_* (ombres des cartes d'aperçu, faites par l'outil de conversion, jamais lues par le code) restés
--      dans les grilles : visibles, elles prendraient des cellules. Destroy, avec la liste dans le bilan.
--   3c. GAMEPASSES.GRID = UIListLayout (FillDirection Horizontal, Wraps = true, HorizontalAlignment Center, Padding 0), pas UIGridLayout :
--      UIGridLayout ne centre pas la dernière rangée incomplète (la 3e carte, centrée dans la maquette, resterait à gauche). Avec un
--      UIListLayout les éléments gardent leur Size : chaque modèle (cadre enveloppe) est donc taillé en cellule + écart (wrapW, wrapH,
--      avec Padding 0 pour ne pas dépendre de la façon dont Roblox applique Padding entre les rangées), et Card y est inscrite
--      (cardX, cardW, cardH). Le cadre de la grille est élargi de 0,002 de chaque côté (marge anti-retour à la ligne : posX, sizeX).
--      Le code de Cantin n'utilise pas fitGrid sur cette grille : readGridFit exige un UIAspectRatioConstraint sur la section ET un
--      UIGridLayout dans la grille, or GamepassesSection n'a pas de rapport d'aspect dans la v26 (nombre de cartes sans effet sur la
--      hauteur) ; le code ne lit ni CellSize ni Padding ailleurs. Pour les 6 autres grilles : UIGridLayout.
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
-- À VÉRIFIER EN PLAY (Cantin ou Clément, DEV, 844 x 390 puis PC) : (a0) l'ombre sous chaque copie, au même décalage que la maquette ; (a) la 3e carte des packs de gamepass est centrée (UIListLayout
-- Wraps ; centrage de chaque ligne par Roblox supposé) ; (c) nombre réel de boosts : la grille Boosts garde la hauteur de 12 cartes (le code ne la réduit pas sans rapport d'aspect sur la
-- section) ; (d) ordre = LayoutOrder = offer.order.

local DRY_RUN = true

local SCREENS = { "UI_RobuxShop_v2_F2R", "UI_RobuxShop_v2" } -- traités s'ils existent dans StarterGui
local REFUSED_PLACES = { [121215476173365] = "PROD", [94785952318518] = "TEST" }
local MARK = "BoutiqueLayoutsV26" -- attribut posé par ce script sur la grille (valeur "grid" ou "list") et sur les enveloppes

-- Une ligne par grille (le banc Python relit ce tableau tel quel : une ligne = une grille, ne pas la couper).
local GRIDS = {
	{ mode = "list", shadowDy = 0.018241, posX0 = 0.005479, sizeX0 = 0.989042, posX = -0.000566, sizeX = 1.001132, wrapW = 0.498024, wrapH = 0.517298, cardX = 0.019147, cardW = 0.961707, cardH = 0.933123, section = "GamepassesSection", grid = "Grid", cols = 2, cellW = 0.484808, cellH = 0.482702, padX = 0.019304, padY = 0.034595, posY0 = 0.416570, sizeY0 = 0.577659, posY = 0.422340, sizeY = 0.566119 },
	{ mode = "grid", shadowDy = 0.025858, posX0 = 0.005480, sizeX0 = 0.989040, posX = 0.005480, sizeX = 0.989040, wrapW = 0.000000, wrapH = 0.000000, cardX = 0.000000, cardW = 0.000000, cardH = 0.000000, section = "BoostsSection", grid = "Grid", cols = 1, cellW = 0.988919, cellH = 0.075870, padX = 0.000000, padY = 0.008142, posY0 = 0.030625, sizeY0 = 0.967188, posY = 0.032813, sizeY = 0.962812 },
	{ mode = "grid", shadowDy = 0.018185, posX0 = 0.005480, sizeX0 = 0.988252, posX = 0.005480, sizeX = 0.988252, wrapW = 0.000000, wrapH = 0.000000, cardX = 0.000000, cardW = 0.000000, cardH = 0.000000, section = "CashSection", grid = "Grid", cols = 3, cellW = 0.316866, cellH = 1.000000, padX = 0.019156, padY = 0.092718, posY0 = 0.076017, sizeY0 = 0.269546, posY = 0.081462, sizeY = 0.258655 },
	{ mode = "grid", shadowDy = 0.015003, posX0 = 0.005480, sizeX0 = 0.989040, posX = 0.005480, sizeX = 0.989040, wrapW = 0.000000, wrapH = 0.000000, cardX = 0.000000, cardW = 0.000000, cardH = 0.000000, section = "CashSection", grid = "GridLarge", cols = 2, cellW = 0.484889, cellH = 1.000000, padX = 0.019141, padY = 0.076493, posY0 = 0.353487, sizeY0 = 0.324412, posY = 0.358932, sizeY = 0.313521 },
	{ mode = "grid", shadowDy = 0.015791, posX0 = 0.005480, sizeX0 = 0.989037, posX = 0.005480, sizeX = 0.989037, wrapW = 0.000000, wrapH = 0.000000, cardX = 0.000000, cardW = 0.000000, cardH = 0.000000, section = "CashSection", grid = "GridWide", cols = 1, cellW = 0.988919, cellH = 1.000000, padX = 0.000000, padY = 0.000000, posY0 = 0.685818, sizeY0 = 0.308737, posY = 0.691264, sizeY = 0.297846 },
	{ mode = "grid", shadowDy = 0.018185, posX0 = 0.005480, sizeX0 = 0.988252, posX = 0.005480, sizeX = 0.988252, wrapW = 0.000000, wrapH = 0.000000, cardX = 0.000000, cardW = 0.000000, cardH = 0.000000, section = "SpeedSection", grid = "Grid", cols = 3, cellW = 0.316866, cellH = 1.000000, padX = 0.019156, padY = 0.092717, posY0 = 0.111263, sizeY0 = 0.394451, posY = 0.119232, sizeY = 0.378514 },
	{ mode = "grid", shadowDy = 0.015003, posX0 = 0.005480, sizeX0 = 0.989040, posX = 0.005480, sizeX = 0.989040, wrapW = 0.000000, wrapH = 0.000000, cardX = 0.000000, cardW = 0.000000, cardH = 0.000000, section = "SpeedSection", grid = "GridLarge", cols = 2, cellW = 0.484889, cellH = 1.000000, padX = 0.019141, padY = 0.076493, posY0 = 0.517289, sizeY0 = 0.474742, posY = 0.525258, sizeY = 0.458804 },
}

local StarterGui = game:GetService("StarterGui")
local EPS = 0.0005

local function log(message: string)
	print("[BoutiqueLayouts] " .. message)
end

local function warnLine(message: string)
	warn("[BoutiqueLayouts] " .. message)
end

local function isLayout(child: Instance): boolean
	return child:IsA("UIGridLayout") or child:IsA("UIListLayout") or child:IsA("UIPageLayout") or child:IsA("UITableLayout")
end

local function isShadowPreview(name: string): boolean
	return string.sub(name, 1, 19) == "F2R_Shadow_Preview_"
end

-- Ombres des cartes d'aperçu retirées (Destroy) : noms rendus pour le bilan.
local function removeShadowPreviews(grid: GuiObject, label: string, removed: { string })
	for _, child in grid:GetChildren() do
		if isShadowPreview(child.Name) then
			table.insert(removed, label .. "." .. child.Name)
			if not DRY_RUN then
				child:Destroy()
			end
		end
	end
end

-- Enveloppe chaque modèle Template* : cadre transparent <nom> { Shadow, Card }. Rejouable : un modèle déjà enveloppé
-- (enfant Card) est seulement remis aux valeurs du tableau.
local function wrapTemplates(grid: GuiObject, label: string, spec: any): number
	local wrapped = 0
	local list = spec.mode == "list"
	local cx, cy, cw, ch = 0, 0, 1, 1
	if list then
		cx, cy, cw, ch = spec.cardX, 0, spec.cardW, spec.cardH
	end
	for _, child in grid:GetChildren() do
		if child:IsA("Frame") and string.sub(child.Name, 1, 8) == "Template" then
			local wrapper = child :: Frame
			local card = wrapper:FindFirstChild("Card")
			local shadow = if card then wrapper:FindFirstChild("Shadow") else grid:FindFirstChild("F2R_Shadow_" .. wrapper.Name)
			if shadow == nil or not shadow:IsA("Frame") or (card ~= nil and not card:IsA("Frame")) then
				continue
			end
			if card == nil then
				card = wrapper
				if wrapper:GetAttribute("CardColor") ~= nil then
					warnLine(label .. "." .. wrapper.Name .. " : attribut CardColor posé, enveloppe non faite (paintCard lit les UIGradient enfants directs du modèle).")
					continue
				end
			end
			log(label .. "." .. wrapper.Name .. " : enveloppe { Shadow (décalage 0 ; " .. string.format("%.6f", spec.shadowDy) .. " de la carte), Card (" .. string.format("%.6f %.6f %.6f %.6f", cx, cy, cw, ch) .. ") }" .. (if DRY_RUN then " (DRY_RUN)" else ""))
			if not DRY_RUN then
				local shadowFrame = shadow :: Frame
				local cardFrame = card :: Frame
				local outer = wrapper
				if cardFrame == wrapper then
					outer = Instance.new("Frame")
					outer.Name = wrapper.Name
					outer.BackgroundTransparency = 1
					outer.BorderSizePixel = 0
					outer.Position = wrapper.Position
					outer.Size = wrapper.Size
					outer.Visible = false -- modèle invisible : le code le clone puis met Visible = true sur la copie
					outer.ZIndex = wrapper.ZIndex
					outer.LayoutOrder = wrapper.LayoutOrder
					outer.ClipsDescendants = false
					shadowFrame.Name = "Shadow"
					shadowFrame.Visible = true
					shadowFrame.ZIndex = 1
					shadowFrame.Parent = outer -- l'ombre d'abord
					cardFrame.Name = "Card"
					cardFrame.Visible = true
					cardFrame.Parent = outer
					outer:SetAttribute(MARK, true)
					outer.Parent = grid
				end
				if list then
					outer.Size = UDim2.new(spec.wrapW, 0, spec.wrapH, 0)
				end
				cardFrame.Position = UDim2.new(cx, 0, cy, 0)
				cardFrame.Size = UDim2.new(cw, 0, ch, 0)
				shadowFrame.Position = UDim2.new(cx, 0, cy + spec.shadowDy * ch, 0)
				shadowFrame.Size = UDim2.new(cw, 0, ch, 0)
			end
			wrapped += 1
		end
	end
	return wrapped
end

if REFUSED_PLACES[game.PlaceId] then
	error("[BoutiqueLayouts] refusé : place " .. REFUSED_PLACES[game.PlaceId] .. " (DEV ou LAB seulement).")
end

local added, already, missing, wrappedTotal = 0, 0, 0, 0
local removedShadows: { string } = {}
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
		local gridObject = grid :: GuiObject
		removeShadowPreviews(gridObject, label, removedShadows)
		wrappedTotal += wrapTemplates(gridObject, label, spec)
		-- Layout existant : le nôtre (attribut MARK) est reposé, celui d'un autre auteur est laissé.
		-- (ou posé par la 1re version du script, sans attribut : cadre déjà à la hauteur réduite sizeY)
		local mine = gridObject:GetAttribute(MARK) ~= nil or math.abs(gridObject.Size.Y.Scale - spec.sizeY) <= EPS
		local foreign = false
		for _, child in gridObject:GetChildren() do
			if isLayout(child) then
				if mine then
					log(label .. " : ancien layout du script (" .. child.ClassName .. ") remplacé" .. (if DRY_RUN then " (DRY_RUN)" else ""))
					if not DRY_RUN then
						child:Destroy()
					end
				else
					log(label .. " : déjà là (" .. child.ClassName .. " " .. child.Name .. ", autre auteur), non touchée.")
					foreign = true
				end
			end
		end
		if foreign then
			already += 1
			continue
		end
		for _, child in gridObject:GetChildren() do
			if child:IsA("GuiObject") and not isShadowPreview(child.Name) then
				local object = child :: GuiObject
				if object.Visible and (string.sub(object.Name, 1, 8) == "Template" or string.sub(object.Name, 1, 8) == "Preview_") then
					warnLine(label .. " : " .. object.Name .. " est visible, il prendrait une cellule du layout (à cacher ou retirer).")
				end
			end
		end
		log(label .. " : " .. (if spec.mode == "list" then "UIListLayout Wraps" else "UIGridLayout") .. " " .. spec.cols .. " col., CellSize (" .. spec.cellW .. ", " .. spec.cellH .. "), CellPadding (" .. spec.padX .. ", " .. spec.padY .. "), cadre X " .. spec.posX .. " / " .. spec.sizeX .. ", Y " .. spec.posY .. " / " .. spec.sizeY .. (if DRY_RUN then " (DRY_RUN)" else ""))
		if not DRY_RUN then
			if spec.mode == "list" then
				local layout = Instance.new("UIListLayout")
				layout.FillDirection = Enum.FillDirection.Horizontal
				layout.Wraps = true
				layout.SortOrder = Enum.SortOrder.LayoutOrder
				layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
				layout.VerticalAlignment = Enum.VerticalAlignment.Top
				layout.Padding = UDim.new(0, 0)
				layout.Parent = gridObject
			else
				local layout = Instance.new("UIGridLayout")
				layout.FillDirection = Enum.FillDirection.Horizontal
				layout.FillDirectionMaxCells = spec.cols
				layout.SortOrder = Enum.SortOrder.LayoutOrder
				layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
				layout.VerticalAlignment = Enum.VerticalAlignment.Top
				layout.StartCorner = Enum.StartCorner.TopLeft
				layout.CellSize = UDim2.new(spec.cellW, 0, spec.cellH, 0)
				layout.CellPadding = UDim2.new(spec.padX, 0, spec.padY, 0)
				layout.Parent = gridObject
			end
			-- valeurs absolues du tableau (jamais relatives à l'état courant) : rejouable
			gridObject.Position = UDim2.new(spec.posX, gridObject.Position.X.Offset, spec.posY, gridObject.Position.Y.Offset)
			gridObject.Size = UDim2.new(spec.sizeX, gridObject.Size.X.Offset, spec.sizeY, gridObject.Size.Y.Offset)
			if gridObject:GetAttribute("Columns") == nil then
				gridObject:SetAttribute("Columns", spec.cols)
			end
			gridObject:SetAttribute(MARK, spec.mode)
		end
		added += 1
	end
end

log((if DRY_RUN then "DRY_RUN : " else "") .. added .. " layout(s) " .. (if DRY_RUN then "seraient posés" else "posés") .. ", " .. already .. " déjà là (autre auteur), " .. missing .. " grille(s) introuvable(s) ; " .. wrappedTotal .. " modèle(s) enveloppé(s)/remis ; " .. #removedShadows .. " F2R_Shadow_Preview_* " .. (if DRY_RUN then "seraient retirés" else "retirés") .. (if #removedShadows > 0 then " : " .. table.concat(removedShadows, ", ") else "") .. ".")

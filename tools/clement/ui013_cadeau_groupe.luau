--!nonstrict
-- ui013_cadeau_groupe.luau (UI-013, demande de Clément du 12/12 : « un UI pour que les joueurs like le jeu et rejoignent la
-- communauté pour obtenir un cadeau »). À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST.
-- NON LANCÉ à l'écriture de ce fichier.
--
-- v11 (13/12, retour de Clément « Claim trop gros et on ne voit pas tout », mesures du Play DEV du 13/12, diagnostic.md partie 1) :
--   a. ClaimButton (et ClaimedPill) : 40 % de la largeur de la page (CLAIM_W), centré, au lieu de 65 % ; une vraie marge au-dessus (12) et
--      en dessous (9) ; DailyClaimButton (ui015) prend la même largeur : une seule taille de CLAIM. Hauteur 47 de maquette (44 px réels mini).
--   b. LIKE / FAVORITE / JOIN : la zone de texte du bouton (Label, LabelShadow) prend 90 % de sa largeur (avant 29 à 32 %, d'où TextFits
--      = false et « FAVORITE » sur 32 × 20) ; TextScaled posé avant TextWrapped = false : une ligne, sans débordement.
--   c. Cartes un peu plus courtes (180 au lieu de 186, en y 3,5) pour laisser la marge au CLAIM ; Title sous l'élément en y 95, 30 de haut,
--      sur 2 lignes permises (TextScaled + TextWrapped, 11 à 13 px) : « Favorite the game » ne passe plus sous le bouton.
--   d. HowToShot et GiftIcon CENTRÉS en largeur (AnchorPoint 0,5 ; Position X 0,5) : l'UIAspectRatioConstraint les rétrécissait vers la
--      gauche. Aucun changement de taille ni de hauteur.
--   e. Icône du cadeau : UI_Icon_Gift (PNG 512 de StealAShop-Art/Icons/Manquantes_2026-12-13, ajouté à publier_icones_manquantes.ps1
--      et poser_icones_manquantes.luau) ; l'onglet et le CLAIM la lisent dès que le Decal est posé dans Assets/Icons.
-- v10 (13/12, validée par Clément le 13/12, SANS flèches ; référence de Clément : free_reward_like_favori_groupe_reference_13-12.webp, un
-- autre jeu, seulement pour l'idée ; maquette Figma section « v10 (13/12) ») : le cadre HowToShot de chaque carte devient la
-- REPRODUCTION PROPRE de l'élément Roblox à toucher, et occupe tout le haut de la carte (96 × 96 en x 2, y 3, image carrée Fit, sans fond) :
--   LikeCard     : UI_HowTo_Like (pouce haut blanc, pouce bas en contour, barre de vote ; aucun chiffre) ;
--   FavoriteCard : UI_HowTo_Favorite (étoile blanche et « Favorite ») ;
--   GroupCard    : UI_HowTo_JoinGroup (logo du jeu en tuile = TT_Avatar_1080x1080.png, nom « RoundStone Studio », bouton bleu « Join Community »).
--   Chaque image est un Decal d'Assets/Icons (PNG 512 × 512 transparents, carte sombre arrondie en pleine image, à publier avec
--   l'accord de Clément ; vide tant que pas publiés). Textes DANS les images : 11,2 px et plus à l'écran sur 844 × 390.
--   Libellé SOUS l'élément (Title, y 99, 30 de haut, même taille de police pour les trois) : « Like the game », « Favorite the game »,
--   « Join group » (une ligne). Aucune flèche. Rien d'autre ne change : boutons LIKE / FAVORITE (bleu), JOIN (vert), CLAIM, gauche
--   (Golden Reindeer, « $68.8K/s »). Plus de ComingSoon.
-- v9 (13/12) : l'objet du cadeau devient le GOLDEN REINDEER (Z3_RenneDore, « $68.8K/s »), à la place de la Golden Graphics Card ; cadre de
-- l'objet 100 × 134 (il est haut), nom et gain en dessous. Cartes LIKE, FAVORITE, JOIN inchangées (même taille, HowToShot).
-- v8 (13/12 matin, retours de Clément sur la v7 ; maquette « v8 (13/12 matin) », page Actuel) :
--   a. À GAUCHE, seulement l'objet et ce qu'il rapporte : GiftIcon (140 × 97), RewardLabel (nom) et RewardIncome (NOUVEAU : « $83.2K/s »,
--      jaune, contour noir arrondi). GiftTitle, RarityLabel (« RARE »), RewardNote (« ONE TIME ONLY ») et ClaimHint (« JOIN THE GROUP TO
--      CLAIM! » / « READY! TAP CLAIM. ») restent créés mais CACHÉS (noms gardés, le code ne les montre plus). Pas de lueur ronde.
--      Gain lu par calcul sur le code, pas inventé : Golden Graphics Card (Z3_CarteGraphiqueEnOr, Rare, zone 3, rang 4 des Rares de la
--      zone dans Config/Items, catalogue v2), Formulas.ItemIncome en table 2 = 625 × 10^2 × 1,1^3 = 83 188 $/s, soit « $83.2K/s ».
--      L'objet n'est pas dans le catalogue v3 actif (ItemsV3 = true) : le code doit lire son revenu lui-même (voir la fiche UI-015, v8).
--   b. Ordre des cartes, de gauche à droite : LIKE (x 158), FAVORITE (x 266), JOIN (x 374). Même taille, mêmes noms ; seul le groupe
--      débloque CLAIM. La coche (Check) est à 20 px du bord droit de la carte (x 80) pour rester dans la fenêtre.
-- v7 (13/12 matin, retour de Clément sur la v6 : « JOIN, LIKE et FAVORITE font la même taille » ; chaque carte montre une capture de ce
-- qu'il faut faire sur Roblox) : TROIS cartes ÉGALES de 100 × 186 (maquette), côte à côte, dans l'ordre JOIN, LIKE, FAVORITE ; chacune :
-- Title (2 lignes), HowToShot (cadre carré 88 × 88, ImageLabel : la capture que Clément fournira ; en attendant un cadre sombre à
-- ComingSoon « capture à venir » en gris), bouton de 88 × 47. Les icônes de carte (GroupIcon, LikeIcon, FavoriteIcon) et GroupName
-- restent créés mais cachés (la capture les remplace). Le groupe seul débloque CLAIM ; JOIN garde le vert validé, LIKE et FAVORITE le
-- bleu validé ; Golden Graphics Card gardée. La fenêtre est celle de la v3 (483 × 296, page 251,6) : PAGE_H passe à 629. Format
-- attendu de HowToShot : image CARRÉE 1:1, PNG 512 × 512, rognée serrée sur le contrôle à toucher (pouce LIKE, étoile FAVORITE,
-- bouton JOIN du groupe RoundStone Studio) ; ScaleType Crop ; jamais de pseudo ni de liste de joueurs dans la capture.
-- v5 (13/12, critique ChatGPT retenue) : le GROUPE est l'action principale : GroupCard grande (180 × 196, icône de 64, titre 14,
-- JoinButton 164 × 47) à gauche des deux autres ; LikeCard et FavoriteCard deviennent des invitations discrètes (130 × 94 chacune,
-- empilées à droite, icône de 30, titre à côté, bouton de 114 × 47). ClaimButton large (316 × 47) sous les trois cartes, ClaimHint à
-- gauche. Tous les boutons font 47 (≥ 44 px réels sur 667 × 317). En état B (membre) seul le groupe affiche JOINED! + coche ;
-- like et favori restent des invitations (le groupe seul débloque CLAIM). Golden Graphics Card gardée. Les noms ne changent pas.
-- v4 (13/12, UI-015) : le gain n'est plus « ×2 LUCK · 30 MIN » mais un GROS OBJET, la Golden Graphics Card (Z3_CarteGraphiqueEnOr,
-- Rare, zone 3 ; le Diamond Chest avait été jugé trop fort par Clément) avec son nom (RewardLabel) et sa rareté (RarityLabel,
-- « RARE » en Montserrat Heavy, couleur de la rareté) ; TROIS cartes : LikeCard, GroupCard et FavoriteCard (nouvelle, « FAVORITE
-- THE GAME », étoile, bouton FAVORITE, FAVORITED!). Le GROUPE SEUL débloque le cadeau (DisabledShade ne suit que le groupe) ;
-- like et favori restent des invitations (L-782, L-845). Géométrie = maquette Figma v4 (page téléphone 482,8 × 251,2 en v4, 271,6 en v5, ×2,5 ici).
--
-- Ajoute à UI_Rewards un 3e onglet « Free Gift » (GiftTab) et sa page (GiftPage). Maquette Figma « Steal a Shop — UI », page
-- Actuel, section « UI-013 » (téléphone puis PC, états A « pas dans le groupe » et B « dans le groupe »). Rien d'autre ne
-- change dans UI_Rewards : DailyPage, PlaytimePage, leurs onglets, l'en-tête et la croix restent tels quels.
--
-- Boutons : seulement des clones de boutons validés du HUD (UI_HUD.LeftRail) : ClaimButton = clone du vert (RobuxShopButton,
-- texte « CLAIM », icône du cadeau), JoinButton, LikeButton et FavoriteButton = clones du bleu (IndexButton, textes « JOIN »,
-- « LIKE » et « FAVORITE », sans icône). Aucun bouton inventé.
-- Seuls le texte (Label et LabelShadow) et l'image de Icon changent.
--
-- Deux phases rejouables, par la constante STYLED :
--   STYLED = false : version GRISE, les bons noms et la bonne hiérarchie, rectangles gris, aucun style.
--   STYLED = true  : habillage (cartes saturées en dégradé, gros mot en dégradé, Luckiest Guy pour « FREE GIFT »,
--                    Montserrat Black pour le reste) sans changer un nom.
-- Le script détruit puis recrée GiftTab et GiftPage à chaque lancement (sauvegarde de UI_Rewards avant, une fois par jour).
--
-- Noms lus par le code (contrat proposé) :
--   UI_Rewards.Root.Tabs.GiftTab (TextButton, clone de PlaytimeTab) ; GiftTab.TabAlert (pastille « ! », visible tant que le
--     cadeau attend) ; GiftTab.TabLabel « Free Gift »
--   UI_Rewards.Root.Window.GiftPage (Frame, caché par défaut ; le code l'affiche avec son onglet)
--     GiftTitle (TextLabel « FREE GIFT ») ; GiftIcon (ImageLabel) ; RewardLabel (TextLabel : le gain, écrit par le code) ;
--     RarityLabel (TextLabel, NOUVEAU v4 : « RARE », Montserrat Heavy = GothamBlack ; le code écrit le nom de la rareté et sa couleur
--       depuis Config/Rarities) ; RewardNote (TextLabel « ONE TIME ONLY »)
--     (v7 : chaque carte a aussi HowToShot (ImageLabel carré, la capture ; ComingSoon à cacher quand l'image est posée))
--     LikeCard (Frame, invitation) : Title, LikeIcon, LikeButton (clone du bleu ; au toucher le code note « a touché LIKE »,
--       côté client ou serveur, une seule fois), LikedLabel (« LIKED! », caché), Check (coche verte, cachée).
--       Un like ne se vérifie pas : seul le toucher est noté. Pas de Hint en v4 (la ligne tient dans la carte étroite).
--     GroupCard (Frame, étape 2) : Title, GroupName (TextLabel, nom du groupe écrit par le code), GroupIcon,
--       JoinButton (clone du bleu ; ouvre l'invitation de Roblox pour le groupe), JoinedLabel (« JOINED! », caché),
--       Check (coche verte, cachée)
--     FavoriteCard (Frame, NOUVEAU v4, invitation) : Title « FAVORITE THE GAME », FavoriteIcon (ImageLabel : étoile, image à poser),
--       FavoriteButton (clone du bleu, « FAVORITE » ; ouvre l'invitation de Roblox à mettre le jeu en favori),
--       FavoritedLabel (« FAVORITED! », caché), Check (coche verte, cachée)
--     ClaimHint (TextLabel : « JOIN THE GROUP TO CLAIM! » / « READY! TAP CLAIM. » / « CLAIMED! »)
--     ClaimButton (clone du vert) ; ClaimButton.DisabledShade (Frame noir 55 %, visible = bouton grisé : tant que le joueur
--       n'est pas MEMBRE DU GROUPE ; like et favori ne comptent pas)
--     ClaimedPill (Frame « CLAIMED », caché ; remplace ClaimButton quand le cadeau est pris)
--
-- DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait. Aucun script laissé dans l'UI.

local DRY_RUN = true
local STYLED = true
local CLAIM_W = 0.40 -- v11 : largeur du CLAIM en fraction de la page (ui015 : DailyClaimButton, même valeur)

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local SCREEN = "UI_Rewards"
local HUD = "UI_HUD"

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "ui013_cadeau_groupe : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui013_cadeau_groupe : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local gui = StarterGui:FindFirstChild(SCREEN)
assert(gui and gui:IsA("ScreenGui"), `ui013_cadeau_groupe : {SCREEN} introuvable dans StarterGui.`)
local window = gui:FindFirstChild("Window", true)
local tabs = gui:FindFirstChild("Tabs", true)
assert(window and tabs, "ui013_cadeau_groupe : Window ou Tabs introuvable dans UI_Rewards.")
local playtimeTab = tabs:FindFirstChild("PlaytimeTab")
local playtimePage = window:FindFirstChild("PlaytimePage")
assert(playtimeTab and playtimePage, "ui013_cadeau_groupe : PlaytimeTab ou PlaytimePage introuvable.")

local hud = StarterGui:FindFirstChild(HUD)
local leftRail = hud and hud:FindFirstChild("LeftRail")
local greenSrc = leftRail and leftRail:FindFirstChild("RobuxShopButton")
local blueSrc = leftRail and leftRail:FindFirstChild("IndexButton")
assert(greenSrc and blueSrc, "ui013_cadeau_groupe : boutons validés RobuxShopButton / IndexButton introuvables dans UI_HUD.LeftRail.")

local assets = ReplicatedStorage:FindFirstChild("Assets")
local function decalImage(decalName, quiet)
	local icons = assets and assets:FindFirstChild("Icons")
	local decal = icons and icons:FindFirstChild(decalName)
	if decal and decal:IsA("Decal") then
		return decal.Texture
	end
	if not quiet then
		warn(`[UI-013] Decal {decalName} introuvable dans Assets/Icons : image laissée vide.`)
	end
	return nil
end

local oldTab = tabs:FindFirstChild("GiftTab")
local oldPage = window:FindFirstChild("GiftPage")
print(`[UI-013] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; phase {if STYLED then "habillée" else "grise"} ; GiftTab {if oldTab then "existe (recréé)" else "à créer"} ; GiftPage {if oldPage then "existe (recréée)" else "à créer"}`)
if DRY_RUN then
	return
end

-- Sauvegarde de UI_Rewards avant (une fois par jour)
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local backupName = `{os.date("!%Y-%m-%d")}_UI_cadeau_groupe_avant`
if not backups:FindFirstChild(backupName) then
	local copy = gui:Clone()
	copy.Name = backupName
	copy.Parent = backups
end
if oldTab then
	oldTab:Destroy()
end
if oldPage then
	oldPage:Destroy()
end

-- Aides ------------------------------------------------------------------------------------------------------------
local PAGE_W, PAGE_H = 1207, 629 -- v7 : page 482,8 × 251,6 (fenêtre 483 × 296 comme en v3, voir ui015_rewards_polish) ; tout est posé en Scale de cette page
local function make(className, name, parent, props)
	local inst = Instance.new(className)
	inst.Name = name
	for key, value in props or {} do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end

local function place(x, y, w, h, parentW, parentH)
	return UDim2.fromScale(x / (parentW or PAGE_W), y / (parentH or PAGE_H)), UDim2.fromScale(w / (parentW or PAGE_W), h / (parentH or PAGE_H))
end

local function box(name, parent, x, y, w, h, color, parentW, parentH)
	local p, s = place(x, y, w, h, parentW, parentH)
	local f = make("Frame", name, parent, {
		Position = p,
		Size = s,
		BackgroundColor3 = color or Color3.fromRGB(160, 160, 160),
		BackgroundTransparency = if STYLED then 0 else 0.3,
		BorderSizePixel = 0,
	})
	return f
end

local function style(parent, o)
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

local function text(name, parent, chars, x, y, w, h, o, parentW, parentH)
	o = o or {}
	local p, s = place(x, y, w, h, parentW, parentH)
	local t = make("TextLabel", name, parent, {
		Position = p,
		Size = s,
		BackgroundTransparency = 1,
		Text = chars,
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
		make("UIStroke", "UIStroke", t, {
			Color = o.strokeColor or Color3.fromRGB(0, 0, 0),
			Thickness = o.stroke or 0.09,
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

local function image(name, parent, x, y, w, h, img, parentW, parentH, aspect)
	local p, s = place(x, y, w, h, parentW, parentH)
	local i = make("ImageLabel", name, parent, {
		Position = p,
		Size = s,
		BackgroundTransparency = if STYLED then 1 else 0.3,
		BackgroundColor3 = Color3.fromRGB(160, 160, 160),
		Image = if STYLED then img else "",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 5,
	})
	make("UIAspectRatioConstraint", "UIAspectRatioConstraint", i, { AspectRatio = aspect or 1 })
	return i
end

-- Clone d'un bouton validé : seul le texte de Label et LabelShadow, et l'image de Icon, changent (v4 : Icon cachée quand
-- iconDecal est nil, étiquette centrée ; le rapport 3,22 du HUD est retiré car la taille vient de la carte ; hauteur mini 44 px).
local function cloneButton(src, name, parent, chars, iconDecal, x, y, w, h, parentW, parentH)
	local b = src:Clone()
	b.Name = name
	for _, d in b:GetDescendants() do
		if (d.Name == "Label" or d.Name == "LabelShadow") and d:IsA("TextLabel") then
			d.Text = chars
			if not iconDecal then
				d.Position = UDim2.new(0.5, 0, d.Position.Y.Scale, d.Position.Y.Offset)
			end
		end
	end
	local icon = b:FindFirstChild("Icon", true)
	if icon and icon:IsA("ImageLabel") then
		if iconDecal then
			icon.Image = decalImage(iconDecal) or "" -- 13/12 : UI_Icon_Gift absent d'Assets/Icons
		else
			icon.Visible = false
		end
	end
	local sun = b:FindFirstChild("Sunburst", true)
	if sun then
		sun.Visible = false -- pas de soleil sur un bouton d'action pas encore prêt ; le code le montre quand CLAIM est prêt
	end
	local ratio = b:FindFirstChildOfClass("UIAspectRatioConstraint")
	if ratio then
		ratio:Destroy()
	end
	local p, s = place(x, y, w, h, parentW, parentH)
	b.Position = p
	b.Size = s
	b.AnchorPoint = Vector2.new(0, 0)
	b.Visible = true
	make("UISizeConstraint", "MinHeight", b, { MinSize = Vector2.new(0, 44) }) -- v5 : boutons de 47 en maquette
	b.Parent = parent
	return b
end

-- Onglet --------------------------------------------------------------------------------------------------------------
local giftTab = playtimeTab:Clone()
giftTab.Name = "GiftTab"
giftTab.LayoutOrder = playtimeTab.LayoutOrder + 1
local selected = giftTab:FindFirstChild("Selected")
if selected then
	selected.Visible = false
end
local tabIcon = giftTab:FindFirstChild("TabIcon")
if tabIcon and tabIcon:IsA("ImageLabel") then
	tabIcon.Image = decalImage("UI_Icon_Gift") or ""
end
local tabLabel = giftTab:FindFirstChild("TabLabel")
if tabLabel and tabLabel:IsA("TextLabel") then
	tabLabel.Text = "Free Gift"
end
local alert = giftTab:FindFirstChild("TabAlert")
if alert then
	alert.Visible = true
end
giftTab.Parent = tabs

-- Page ----------------------------------------------------------------------------------------------------------------
local page = make("Frame", "GiftPage", window, {
	Position = playtimePage.Position,
	Size = playtimePage.Size,
	BackgroundTransparency = 1,
	Visible = false,
	ZIndex = playtimePage.ZIndex,
})

-- Les cotes ci-dessous sont celles de la maquette Figma v7 (page téléphone 482,8 × 251,6) ; K les ramène à la page de 1207 × 629.
local K = 2.5

local sunrise = ColorSequence.new(Color3.fromRGB(255, 241, 118), Color3.fromRGB(255, 154, 26))
local RARE_COLOR = Color3.fromHex("#2F9BFF") -- Config/Rarities, « Rare » ; le code lit la couleur de la rareté de l'objet donné
local giftTitle = text("GiftTitle", page, "FREE GIFT", 4 * K, 2.4 * K, 144 * K, 33.6 * K, { title = true, max = 72, stroke = 0.09, strokeColor = Color3.fromRGB(27, 27, 36), top = sunrise.Keypoints[1].Value, bottom = sunrise.Keypoints[2].Value })
giftTitle.Visible = false -- v8 : à gauche seulement l'objet et son gain
-- Le gros objet : v9 = Golden Reindeer (Z3_RenneDore, choix de Clément), sans contour : Decal OBJ3D_Z3_RenneDore s'il est publié dans
-- Assets/Icons (Captures/2026-12-13_UI015_v9/objets_3d/), sinon ICON_Z3_RenneDore ; en jeu le code peut y montrer le vrai modèle qui tourne
-- (ViewportFrame). L'objet est HAUT : cadre 100 × 134 (maquette) en x 26, y 4 ; nom en y 142 (une ligne), gain en y 166.
local giftIcon = image("GiftIcon", page, 30 * K, 2 * K, 92.5 * K, 124 * K, decalImage("OBJ3D_Z3_RenneDore", true) or decalImage("ICON_Z3_RenneDore") or "", nil, nil, 100 / 134)
giftIcon.AnchorPoint = Vector2.new(0.5, 0) -- v11 : centré dans la colonne de gauche (x 76), l'aspect ne le colle plus à gauche
giftIcon.Position = UDim2.fromScale(76 * K / PAGE_W, 2 * K / PAGE_H)
text("RewardLabel", page, "GOLDEN REINDEER", 2 * K, 129 * K, 148 * K, 18 * K, { max = 30, stroke = 0.12 })
-- v9 : le gain par seconde de l'objet, écrit par le code (valeur donnée par Clément : « $68.8K/s » pour le Golden Reindeer)
text("RewardIncome", page, "$68.8K/s", 2 * K, 150 * K, 148 * K, 24 * K, { max = 44, stroke = 0.12, color = Color3.fromRGB(255, 217, 28) })
local rarityLabel = text("RarityLabel", page, "RARE", 2 * K, 156 * K, 148 * K, 18 * K, { max = 36, stroke = 0.12, color = RARE_COLOR })
rarityLabel.Visible = false -- v8 : retiré de l'écran (nom gardé)
local rewardNote = text("RewardNote", page, "ONE TIME ONLY", 2 * K, 178 * K, 148 * K, 14.4 * K, { max = 28, stroke = 0.12, color = Color3.fromRGB(255, 217, 28) })
rewardNote.Visible = false -- v8 : retiré de l'écran (nom gardé)

-- Cartes (v5). Chaque carte a ses cotes de maquette (cw × ch) ; ses enfants sont posés en Scale de la carte.
local function card(name, xPhone, yPhone, cw, ch, topColor, bottomColor)
	local c = box(name, page, xPhone * K, yPhone * K, cw * K, ch * K, topColor)
	c.ZIndex = 2
	style(c, { corner = 0.02, top = topColor, bottom = bottomColor, stroke = 0.014 })
	return c
end
local function cardCheck(c, cw, ch)
	-- v8 : coche de 24 (maquette) au coin haut droit de la carte, un peu en dehors (x 80, y -9 sur une carte de 100 : la carte JOIN est la
-- dernière à droite, la coche doit rester dans la fenêtre)
	local chk = box("Check", c, (cw - 20) * K, -4.5 * K, 24 * K, 24 * K, Color3.fromRGB(72, 255, 20), cw * K, ch * K)
	chk.ZIndex = 8
	chk.Visible = false
	style(chk, { corner = 0.5, stroke = 0.06 })
	text("CheckMark", chk, "✓", 0, 0, 24 * K, 24 * K, { max = 60, stroke = 0.1, z = 9 }, 24 * K, 24 * K)
end
local function cardStatus(c, name, chars, x, y, w, h, cw, ch)
	local t = text(name, c, chars, x * K, y * K, w * K, h * K, { title = true, max = 64, stroke = 0.1, top = Color3.fromRGB(184, 255, 106), bottom = Color3.fromRGB(43, 224, 0), z = 6 }, cw * K, ch * K)
	t.Visible = false
end
-- v6 : JOIN (le groupe, seule étape qui débloque) est le VERT validé (RobuxShopButton) ; LIKE et FAVORITE restent le bleu validé (IndexButton).
local function cardButton(c, name, chars, x, y, w, cw, ch, src)
	-- 13/12 (Clément) : « tout vert les boutons, pas de différence de couleur, le texte des boutons sur une ligne »
	local b = cloneButton(src or greenSrc or blueSrc, name, c, chars, nil, x * K, y * K, w * K, 47 * K, cw * K, ch * K)
	b.ZIndex = 6
	for _, d in b:GetDescendants() do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			d.TextScaled = true
			d.TextWrapped = false -- TextScaled remet TextWrapped à true : l'ordre compte
			if d.Name == "Label" or d.Name == "LabelShadow" then
				-- v11 : zone de texte large (le bouton validé la réserve à l'icône : 29 à 32 % de la largeur), centrée ; le contour reste
				d.AnchorPoint = Vector2.new(0.5, d.AnchorPoint.Y)
				d.Position = UDim2.new(0.5, 0, d.Position.Y.Scale, d.Position.Y.Offset)
				d.Size = UDim2.new(0.9, 0, math.max(d.Size.Y.Scale, 0.5), 0)
			end
		end
	end
	return b
end

-- v7 : trois cartes ÉGALES de 100 × 186 (x 158, 266, 374 ; y 8). Même contenu : Title (2 lignes, 12 px de maquette), HowToShot
-- (88 × 88 en x 6, y 36), bouton de 88 × 47 en x 6, y 130.
local CW, CH = 100, 180 -- v11 : 180 (avant 186), cartes en y 3,5
local function howToShot(c, decalName)
	-- v10 : la reproduction de l'élément Roblox (PNG 512 × 512 transparent, un Decal d'Assets/Icons), 96 × 96 en x 2, y 3 ; plus de fond
	-- sombre, de ComingSoon ni de flèche.
	local shot = image("HowToShot", c, 2 * K, 1 * K, 96 * K, 96 * K, decalImage(decalName, true) or "", CW * K, CH * K)
	shot.AnchorPoint = Vector2.new(0.5, 0) -- v11 : centrée en largeur (l'UIAspectRatioConstraint la collait à gauche)
	shot.Position = UDim2.fromScale(0.5, 1 * K / (CH * K))
	shot.ScaleType = Enum.ScaleType.Fit
	shot.ZIndex = 4
	return shot
end
-- Libellé SOUS l'élément (v11 : y 95, 30 de haut ; le bouton commence en y 127).
local function equalCard(name, x, topColor, bottomColor, titleChars, decalName)
	local c = card(name, x, 3.5, CW, CH, topColor, bottomColor)
	-- v11 : Title en y 95, 30 de haut, 2 lignes permises (TextScaled + TextWrapped, 11 à 13 px) : plus de ligne cachée sous le bouton
	text("Title", c, titleChars, 4 * K, 95 * K, 92 * K, 30 * K, { max = 13, stroke = 0.11, z = 6 }, CW * K, CH * K)
	howToShot(c, decalName)
	return c
end
local function hiddenIcon(c, name, decal)
	local i = image(name, c, 6 * K, 6 * K, 30 * K, 30 * K, decal or "", CW * K, CH * K)
	i.Visible = false -- v7 : la capture remplace l'icône ; le nom reste (facultatif)
	return i
end

-- Invitation facultative 1 : LIKE (un like ne se vérifie pas)
local like = equalCard("LikeCard", 158, Color3.fromRGB(77, 163, 255), Color3.fromRGB(26, 68, 194), "Like the game", "UI_HowTo_Like")
hiddenIcon(like, "LikeIcon") -- pouce levé : image à poser (pas de Decal au dépôt)
cardButton(like, "LikeButton", "LIKE", 6, 127, 88, CW, CH)
cardStatus(like, "LikedLabel", "LIKED!", 6, 138.5, 88, 24, CW, CH)
cardCheck(like, CW, CH)

-- Invitation facultative 2 : FAVORITE THE GAME (L-845 dit si Roblox permet de vérifier ou de récompenser un favori)
local favorite = equalCard("FavoriteCard", 266, Color3.fromRGB(255, 182, 46), Color3.fromRGB(224, 101, 10), "Favorite the game", "UI_HowTo_Favorite")
hiddenIcon(favorite, "FavoriteIcon") -- étoile : image à poser (pas de Decal au dépôt)
cardButton(favorite, "FavoriteButton", "FAVORITE", 6, 127, 88, CW, CH)
cardStatus(favorite, "FavoritedLabel", "FAVORITED!", 6, 138.5, 88, 24, CW, CH)
cardCheck(favorite, CW, CH)

-- Étape qui débloque le cadeau : JOIN (membre du groupe), en DERNIER à droite (v8 : ordre LIKE, FAVORITE, JOIN)
local group = equalCard("GroupCard", 374, Color3.fromRGB(213, 139, 242), Color3.fromRGB(116, 36, 176), "Join group", "UI_HowTo_JoinGroup")
local groupName = text("GroupName", group, "ROUNDSTONE STUDIO", 4 * K, 100 * K, 92 * K, 16 * K, { max = 30, stroke = 0.1, z = 6 }, CW * K, CH * K)
groupName.Visible = false -- v7 : le nom du groupe est dans la capture ; le code peut l'écrire, il reste caché
hiddenIcon(group, "GroupIcon", decalImage("UI_Icon_Invite") or "")
cardButton(group, "JoinButton", "JOIN", 6, 127, 88, CW, CH, greenSrc)
cardStatus(group, "JoinedLabel", "JOINED!", 6, 138.5, 88, 24, CW, CH)
cardCheck(group, CW, CH)

-- Pas de pastilles « 1 » et « 2 » (Clément, 12/12 : « revoit les numéros ») : l'ordre se lit de gauche à droite.

-- Pied : indice, bouton CLAIM (clone du vert) et pastille CLAIMED
local claimHint = text("ClaimHint", page, "JOIN THE GROUP TO CLAIM!", 2 * K, 203 * K, 148 * K, 32 * K, { max = 30, stroke = 0.11, color = Color3.fromRGB(255, 217, 28) })
claimHint.Visible = false -- v8 : plus d'indice écrit ; le CLAIM grisé / allumé et la coche de JOIN suffisent
-- v11 : CLAIM_W de la largeur de la page, centré, en y 195,5 (cartes jusqu'à 183,5 : 12 d'air au-dessus, 9 en dessous)
local CLAIM_WPX = CLAIM_W * PAGE_W / K -- largeur en cotes de maquette (193,2)
local CLAIM_X = (PAGE_W / K - CLAIM_WPX) / 2
local claim = cloneButton(greenSrc, "ClaimButton", page, "CLAIM", "UI_Icon_Gift", CLAIM_X * K, 195.5 * K, CLAIM_WPX * K, 47 * K)
claim.ZIndex = 3
local shade = make("Frame", "DisabledShade", claim, {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	ZIndex = 30,
	Visible = true, -- visible tant que le joueur n'est pas membre du groupe (le code l'éteint)
})
if STYLED then
	make("UICorner", "UICorner", shade, { CornerRadius = UDim.new(0.055, 0) })
end
local claimed = box("ClaimedPill", page, CLAIM_X * K, 195.5 * K, CLAIM_WPX * K, 47 * K, Color3.fromRGB(110, 114, 124))
claimed.Visible = false
claimed.ZIndex = 3
style(claimed, { corner = 0.055, stroke = 0.05 })
text("ClaimedLabel", claimed, "CLAIMED", 0, 0, CLAIM_WPX * K, 47 * K, { max = 40, stroke = 0.1, z = 6 }, CLAIM_WPX * K, 47 * K)

print(`[UI-013] GiftTab et GiftPage créés dans {SCREEN} ({if STYLED then "habillés" else "gris"}) : v8, objet et gain à gauche, trois cartes égales LIKE / FAVORITE / JOIN avec l'élément Roblox dans HowToShot (v10, sans flèche), Golden Reindeer (v9).`)

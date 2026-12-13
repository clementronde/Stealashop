--!nonstrict
-- v18b (13/12 soir) : LikePopup validée par Clément avec UNE correction : CancelButton (la croix) en haut à droite, À L'INTÉRIEUR du cadre, centrée
-- verticalement dans le bandeau et nettement plus petite que lui (bandeau 78 au lieu de 70 ; croix visible = 72 % d'une zone de toucher de 44 px).
-- FavoritePopup est ABANDONNÉE (Favorite et Join ouvrent les fenêtres natives de Roblox) : plus construite ; une ancienne copie est supprimée au lancement.
-- v18 (13/12 soir, L-884) : LikePopup aux noms lus par le code : ConfirmButton, Checking > Spinner + CheckingLabel, CancelButton (voir
-- « v18 : fenêtre LikePopup » plus bas). Rien d'autre ne change.
-- ui013_cadeau_groupe.luau (UI-013, demande de Clément du 12/12 : « un UI pour que les joueurs like le jeu et rejoignent la
-- communauté pour obtenir un cadeau »). À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST.
-- NON LANCÉ à l'écriture de ce fichier.
--
-- v18c (13/12 soir, retours de Clément sur la v18b ; maquette Figma « UI-015 v18c » 1031:4294, planche Captures/2026-12-13_UI015_v18/planche_UI015_v18c.png) :
--   LikePopup : croix à 0,70 de la hauteur du bandeau (CrossArt, clone de la croix des récompenses, à côté de CancelButton qui reste la zone de toucher
--   de 44 px au moins), centrée verticalement dans le bandeau ; ConfirmButton centré verticalement sur la carte du pouce ; texte du bouton centré sur la face
--   (ombre exclue) ; titre centré dans le bandeau.
--
-- v19 (13/12 soir, retours de Clément sur la v17, planche validée ; maquette Figma « UI-015 v19 (13/12 soir) » 1014:5066) : piste A (tampon DONE) CHOISIE,
--   la piste B (CheckMark) est retirée. Titres sur UNE ligne, même taille : « Like the game », « Favorite » (au lieu de « Favorite the game »), « Join group ».
--   Cartes plus hautes (192), image 96, titre y 114, boutons y 153 (marge basse 9), CLAIM y 206,6 de 35 de haut (plus de bande vide), colonne de gauche agrandie
--   (renne 124 de large en y 6, nom y 178, gain y 216). Le texte du bas des cartes est remonté (marge 9 de maquette).
--
-- v17 (13/12 soir, retours de Clément sur la v16 ; maquette Figma « UI-015 v17 », planche Captures/2026-12-13_UI015_v17) :
--   1. L'indicateur « fait » (disque vert + coche blanche, « trop IA ») est RETIRÉ. Check devient un cadre plein de la carte (caché) qui porte :
--      DoneVeil (voile noir 38 % de transparence : la carte « s'éteint ») et, selon DONE_STYLE, soit DoneStamp (piste A : tampon « DONE » vert
--      citron, contour 3 px, penché de 12 degrés, Luckiest Guy), soit CheckMark (piste B : grosse coche blanche à contour #040435, sans pastille).
--      DONE_STYLE = "STAMP" par défaut ; Clément choisit entre A et B sur la planche.
--   2. LIKE, FAVORITE et JOIN beaucoup plus petits : bouton visible de 90 × 30 (face 26), centré (x 11), calé en bas de la carte (y 117 sur 156).
--      Pour garder une zone de toucher de 44 px, le nom du contrat (LikeButton, FavoriteButton, JoinButton) est un TextButton TRANSPARENT de 44 px
--      de haut au moins (même précédent que ChancesButton / Pill dans ui025) ; le bouton validé cloné est son enfant Pill. Titre de la carte en y 84.
--   3. CLAIM : le cadeau est plus petit (36 × 32 de maquette, centré à 0,397 de la largeur), le Sunburst ne tourne que DERRIÈRE le cadeau (carré, 2 fois
--      la hauteur du bouton, coupé par le bouton), le mot CLAIM est calé à droite du cadeau (x 0,472). Rien d'autre ne change.
-- v15 (13/12 nuit, relecture ChatGPT) :
--   a. « GOLDEN REINDEER » coupé à 667 × 317 : RewardLabel passe sur DEUX lignes (boîte 122 × 36 de maquette, TextWrapped, police 11 px au minimum
--      imposée par UITextSizeConstraint), RewardIncome descend à y 165. Jamais de texte sous 11 px.
--   b. CLAIM débloqué trop sombre sur la maquette (elle le montrait à 45 % d'opacité, état verrouillé) : en jeu, DisabledShade éteint, ClaimButton
--      reste le clone du vert validé, sans transparence, comme DailyClaimButton. Le script ne touche à aucune transparence et vérifie
--      CLAIM_H (44 px mini) : même hauteur et même vert que le Daily.
-- 
-- v12 (13/12 soir, corrections demandées par Clément sur la v11 posée dans le DEV v2369, « Yes, fix them ») :
--   a. Petits textes des cartes illisibles sur téléphone : cartes plus LARGES (CW 112 au lieu de 100, écart 4, x 130 / 246 / 362 ; la colonne de
--      gauche rétrécit à 124), Title (« Like the game », « Favorite the game », « Join group ») sur une ligne de 108 de large, 26 de haut
--      (deux lignes possibles en secours, jamais sous 11 px), police 11 à 15 px (avant 11 à 13 dans 92 de large), HowToShot 100 × 100
--      (avant 96 : les textes DANS les images, « RoundStone Studio » / « Join Community » / « Favorite », gagnent 4 %). Le vide de la carte est repris
--      par la largeur et par HowToShot ; le bouton (x 8, w 96) garde sa place (y 127).
--   b. FAVORITE à 79/80 px à 667 × 317 : le texte d'un bouton de carte a une marge de 4 px de chaque côté (UIPadding sur Label et LabelShadow) et le
--      bouton est plus large (96 au lieu de 88) : TextBounds <= largeur - 8 par construction.
--   c. CLAIM : même hauteur que DailyClaimButton (ui015) : CLAIM_H = 0,115 de la page, 44 px au moins, tous deux sur une page de même taille
--      (avant : Gift 0,1868 = 53 px, Daily 0,115 -> 44 px à 844 × 390). ClaimedPill idem.
--   d. Icône du cadeau (onglet GiftTab.TabIcon et CLAIM.Icon) : ID d'image posé directement (GIFT_ICON_IMAGE ci-dessous).
--   f. NOUVEAU (décision de Clément, 13/12) : les trois étapes se font dans l'ordre 1 LIKE, 2 FAVORITE, 3 JOIN. FAVORITE et JOIN ouvrent les vraies
--      fenêtres de Roblox (rien à dessiner) ; LIKE ouvre NOTRE fenêtre, LikePopup (enfant de UI_Rewards, cachée), avec LikeDim (voile derrière) :
--        LikePopup : Header (bandeau bleu) > Title « LIKE THE GAME » ; LikeCloseButton (clone de la croix des récompenses) ; Instruction (une ligne) ;
--        HowToShot (UI_HowTo_Like, en grand) ; LikedButton (clone du vert validé, « I LIKED IT ») ;
--        CheckingState (caché) > Spinner (ImageLabel rond, anneau dessiné : le code le fait tourner) + CheckingLabel « CHECKING… » ;
--        DoneState (caché) > DoneCheck (coche blanche épaisse à contour #040435, sans disque ; v17) + DoneLabel « DONE! ». Tout est caché par défaut (LikePopup, LikeDim, états).
--   e. text() : TextSize posé AVANT TextScaled (assigner TextSize remet TextScaled à false), puis TextWrapped.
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
-- v13 (13/12 nuit, retours de Clément) : (4) les images des cartes (pouce, étoile, logo du groupe) passent de 100 à 72 de côté, les
-- libellés à 13 px au plus, les boutons LIKE / FAVORITE / JOIN à 14 px au plus et 42 de haut (44 px réels au moins) : cartes de 112 x 156 ;
-- (5) CLAIM prend toute la largeur des 3 cartes (de la gauche de LIKE à la droite de JOIN) et est VERROUILLÉ tant que les 3 étapes ne sont pas
-- faites : DisabledShade (gris, visible) porte un cadenas (LockIcon) et le mot CLAIM (LockLabel) ; le code éteint DisabledShade quand LIKE,
-- FAVORITE et JOIN sont tous les trois faits (règle dans UI-015.md, section v13).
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
local CLAIM_H = 0.139 -- v19 : 35 de maquette (v12 : 0,115) ; v12 : hauteur du CLAIM en fraction de la page (ui015 : DailyClaimButton, même valeur) ; 44 px au moins (MinHeight)
-- v12 : icône du cadeau (UI_Icon_Gift, publiée par Clément le 13/12). Decal 106708535699544 ; c'est l'ID d'IMAGE (Texture, lue par LoadAsset)
-- qui va dans ImageLabel.Image, jamais l'ID du Decal.
local GIFT_ICON_IMAGE = "rbxassetid://76202664011512"
-- v19 : piste A (tampon DONE) choisie par Clément ; plus de piste B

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
-- v12 : la croix de la fenêtre du LIKE s'appelait « CloseButton » comme celle de l'écran (ContractChecker : « CloseButton en double ») ;
-- elle s'appelle maintenant LikeCloseButton, et l'ancienne croix en double est supprimée ici avant de recréer la fenêtre
for _, stray in gui:GetDescendants() do
	if (stray.Name == "CloseButton" or stray.Name == "LikeCloseButton") and (stray:FindFirstAncestor("LikePopup") or stray:FindFirstAncestor("FavoritePopup")) then -- FavoritePopup : ancienne copie abandonnée, supprimée aussi
		stray:Destroy()
	end
end
for _, popupName in { "LikePopup", "FavoritePopup", "LikeDim" } do -- v12 : fenêtre du LIKE, recréée à chaque lancement
	local oldPopup = gui:FindFirstChild(popupName)
	if oldPopup then
		oldPopup:Destroy()
	end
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
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = o.z or 5,
	})
	-- v12 : TextSize d'abord (l'assigner remet TextScaled à false), puis TextScaled, puis TextWrapped (TextScaled le remet à true)
	t.TextSize = math.clamp(o.max or 60, 11, 24)
	t.TextScaled = true
	t.TextWrapped = not o.oneLine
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
				-- v12 : un ID d'image (« rbxassetid://… ») est posé tel quel ; un nom est cherché comme Decal d'Assets/Icons (Texture)
			icon.Image = if string.sub(iconDecal, 1, 13) == "rbxassetid://" then iconDecal else decalImage(iconDecal) or ""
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
	tabIcon.Image = GIFT_ICON_IMAGE -- v12 : ID d'image direct (Decal 106708535699544)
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
local giftIcon = image("GiftIcon", page, 1 * K, 6 * K, 124 * K, 166.2 * K, decalImage("OBJ3D_Z3_RenneDore", true) or decalImage("ICON_Z3_RenneDore") or "", nil, nil, 100 / 134)
giftIcon.AnchorPoint = Vector2.new(0.5, 0) -- v11 : centré dans la colonne de gauche, l'aspect ne le colle plus à gauche
giftIcon.Position = UDim2.fromScale(63 * K / PAGE_W, 6 * K / PAGE_H) -- v12 : colonne de gauche x 2 à 124 (centre 63) ; les cartes commencent en x 130
text("RewardLabel", page, "GOLDEN REINDEER", 2 * K, 178 * K, 122 * K, 36 * K, { max = 22, stroke = 0.12 }) -- v15 : deux lignes, nom entier
-- v9 : le gain par seconde de l'objet, écrit par le code (valeur donnée par Clément : « $68.8K/s » pour le Golden Reindeer)
text("RewardIncome", page, "$68.8K/s", 2 * K, 216 * K, 122 * K, 24 * K, { max = 44, stroke = 0.12, color = Color3.fromRGB(255, 217, 28) })
local rarityLabel = text("RarityLabel", page, "RARE", 2 * K, 156 * K, 122 * K, 18 * K, { max = 36, stroke = 0.12, color = RARE_COLOR })
rarityLabel.Visible = false -- v8 : retiré de l'écran (nom gardé)
local rewardNote = text("RewardNote", page, "ONE TIME ONLY", 2 * K, 178 * K, 122 * K, 14.4 * K, { max = 28, stroke = 0.12, color = Color3.fromRGB(255, 217, 28) })
rewardNote.Visible = false -- v8 : retiré de l'écran (nom gardé)

-- Cartes (v5). Chaque carte a ses cotes de maquette (cw × ch) ; ses enfants sont posés en Scale de la carte.
local function card(name, xPhone, yPhone, cw, ch, topColor, bottomColor)
	local c = box(name, page, xPhone * K, yPhone * K, cw * K, ch * K, topColor)
	c.ZIndex = 2
	style(c, { corner = 0.02, top = topColor, bottom = bottomColor, stroke = 0.014 })
	return c
end
local function cardCheck(c, cw, ch)
	-- v17 : plus de disque vert ni de coche blanche. Check = cadre plein de la carte, CACHÉ (le code l'allume quand l'étape est faite). Il porte le
	-- voile DoneVeil et, au choix (DONE_STYLE), le tampon DoneStamp ou la grosse coche CheckMark.
	local chk = box("Check", c, 0, 0, cw * K, ch * K, Color3.new(0, 0, 0), cw * K, ch * K)
	chk.BackgroundTransparency = 1
	chk.ZIndex = 8
	chk.Visible = false
	local veil = box("DoneVeil", chk, 0, 0, cw * K, ch * K, Color3.new(0, 0, 0), cw * K, ch * K)
	veil.BackgroundTransparency = if STYLED then 0.38 else 0.6
	veil.ZIndex = 8
	style(veil, { corner = 0.02 })
	local stamp = box("DoneStamp", chk, 12 * K, 70 * K, 88 * K, 36 * K, Color3.new(0, 0, 0), cw * K, ch * K)
	stamp.BackgroundTransparency = 1
	stamp.ZIndex = 9
	stamp.Rotation = 12
	style(stamp, { corner = 0.14, stroke = 0.075, strokeColor = Color3.fromRGB(140, 255, 58) })
	text("DoneLabel", stamp, "DONE", 0, 0, 88 * K, 36 * K, { title = true, max = 26, stroke = 0.1, color = Color3.fromRGB(140, 255, 58), strokeColor = Color3.fromRGB(4, 4, 53), z = 10, oneLine = true }, 88 * K, 36 * K)
end
local function cardStatus(c, name, chars, x, y, w, h, cw, ch)
	local t = text(name, c, chars, x * K, y * K, w * K, h * K, { title = true, max = 64, stroke = 0.1, top = Color3.fromRGB(184, 255, 106), bottom = Color3.fromRGB(43, 224, 0), z = 6 }, cw * K, ch * K)
	t.Visible = false
end
-- v6 : JOIN (le groupe, seule étape qui débloque) est le VERT validé (RobuxShopButton) ; LIKE et FAVORITE restent le bleu validé (IndexButton).
-- v17 : bouton visible de 90 × 30 (Pill, le bouton validé cloné) dans un TextButton transparent de 44 px au moins (le nom du contrat : zone de toucher).
local PILL_W, PILL_H, HOLD_H = 90, 30, 44
local function cardButton(c, name, chars, x, y, w, cw, ch, src, h)
	-- 13/12 (Clément) : « tout vert les boutons, pas de différence de couleur, le texte des boutons sur une ligne »
	local holdY = y + (PILL_H - HOLD_H) / 2
	local p, s = place(x * K, holdY * K, PILL_W * K, HOLD_H * K, cw * K, ch * K)
	local holder = make("TextButton", name, c, {
		Position = p,
		Size = s,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	})
	make("UISizeConstraint", "MinHeight", holder, { MinSize = Vector2.new(0, 44) }) -- 44 px de haut au moins, invisible
	local b = cloneButton(src or greenSrc or blueSrc, "Pill", holder, chars, nil, 0, (HOLD_H - PILL_H) / 2 * K, PILL_W * K, PILL_H * K, PILL_W * K, HOLD_H * K)
	local minH = b:FindFirstChild("MinHeight")
	if minH then
		minH:Destroy() -- la hauteur mini de 44 px est portée par le TextButton transparent, pas par le bouton visible
	end
	b.ZIndex = 6
	for _, d in b:GetDescendants() do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			if d:IsA("TextLabel") then
				d.TextSize = 12 -- v12 : TextSize avant TextScaled (l'assigner après remettrait TextScaled à false)
			end
			d.TextScaled = true
			d.TextWrapped = false -- TextScaled remet TextWrapped à true : l'ordre compte
			if d.Name == "Label" or d.Name == "LabelShadow" then
				-- v11 : zone de texte large (le bouton validé la réserve à l'icône : 29 à 32 % de la largeur), centrée ; le contour reste
				d.AnchorPoint = Vector2.new(0.5, d.AnchorPoint.Y)
				d.Position = UDim2.new(0.5, 0, d.Position.Y.Scale, d.Position.Y.Offset)
				d.Size = UDim2.new(0.92, 0, math.max(d.Size.Y.Scale, 0.5), 0)
				if d:IsA("TextLabel") then
					local sizeCap = d:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
					sizeCap.MinTextSize = 11
					sizeCap.MaxTextSize = 12 -- v17 : 12 px au plus (avant 14), un bouton de 90 de large
					sizeCap.Parent = d
					-- v12 : marge de 4 px de chaque côté du texte : TextBounds <= largeur - 8
					local padding = d:FindFirstChildOfClass("UIPadding") or Instance.new("UIPadding")
					padding.PaddingLeft = UDim.new(0, 4)
					padding.PaddingRight = UDim.new(0, 4)
					padding.Parent = d
				end
			end
		end
	end
	return holder
end

-- v7 : trois cartes ÉGALES de 100 × 186 (x 158, 266, 374 ; y 8). Même contenu : Title (2 lignes, 12 px de maquette), HowToShot
-- (88 × 88 en x 6, y 36), bouton de 88 × 47 en x 6, y 130.
local CW, CH = 112, 192 -- v19 : 192 ; v13 : v11 : 180 (avant 186), cartes en y 3,5 ; v12 : 112 de large (avant 100), x 130 / 246 / 362 (écart 4) ; v13 : 156 de haut, y 6
local CARD_Y = 6
local SHOT = 96 -- v19 : 96 ; v13 : image de la carte 72 x 72 (avant 100)
local TITLE_Y, TITLE_H = 114, 18 -- v19 : une ligne de 13 px ; v17 : y 84 (avant 80) ; v13 : libellé de y 80 à 108 (2 lignes de 11 px au plus), juste sous HowToShot (6 à 78) et au-dessus du bouton (y 109)
local BTN_Y, BTN_H = 153, 30 -- v19 : de y 153 à 183 sur 192 (marge basse 9) ; v17 : bouton visible de 30, de y 117 à 147 sur 156 (marge basse 9) ; zone de toucher de 44 px (voir cardButton)
local function howToShot(c, decalName)
	-- v10 : la reproduction de l'élément Roblox (PNG 512 × 512 transparent, un Decal d'Assets/Icons) ; plus de fond sombre, de ComingSoon
	-- ni de flèche. v12 : 100 × 100 en y 1, centrée (avant 96) : les textes dans les images grossissent de 4 %.
	local shot = image("HowToShot", c, 6 * K, 6 * K, SHOT * K, SHOT * K, decalImage(decalName, true) or "", CW * K, CH * K)
	shot.AnchorPoint = Vector2.new(0.5, 0) -- v11 : centrée en largeur (l'UIAspectRatioConstraint la collait à gauche)
	shot.Position = UDim2.fromScale(0.5, 10 / CH) -- v19 : y 10
	shot.ScaleType = Enum.ScaleType.Fit
	shot.ZIndex = 4
	return shot
end
-- Libellé SOUS l'élément (v11 : y 95, 30 de haut ; le bouton commence en y 127).
local function equalCard(name, x, topColor, bottomColor, titleChars, decalName)
	local c = card(name, x, CARD_Y, CW, CH, topColor, bottomColor)
	-- v11 : Title en y 95, 30 de haut, 2 lignes permises (TextScaled + TextWrapped, 11 à 13 px) : plus de ligne cachée sous le bouton
	-- v12 : Title de 108 de large (0,96 de la carte), 26 de haut, y 101 ; 11 à 15 px ; une ligne tant que ça tient, deux en secours (jamais sous 11 px)
	text("Title", c, titleChars, 2 * K, TITLE_Y * K, 108 * K, TITLE_H * K, { max = 13, stroke = 0.11, z = 6, oneLine = true }, CW * K, CH * K) -- v19 : une ligne, même taille sur les trois
	howToShot(c, decalName)
	return c
end
local function hiddenIcon(c, name, decal)
	local i = image(name, c, 6 * K, 6 * K, 30 * K, 30 * K, decal or "", CW * K, CH * K)
	i.Visible = false -- v7 : la capture remplace l'icône ; le nom reste (facultatif)
	return i
end

-- Invitation facultative 1 : LIKE (un like ne se vérifie pas)
local like = equalCard("LikeCard", 130, Color3.fromRGB(77, 163, 255), Color3.fromRGB(26, 68, 194), "Like the game", "UI_HowTo_Like")
hiddenIcon(like, "LikeIcon") -- pouce levé : image à poser (pas de Decal au dépôt)
cardButton(like, "LikeButton", "LIKE", 11, BTN_Y, 90, CW, CH, nil, BTN_H)
cardStatus(like, "LikedLabel", "LIKED!", 11, BTN_Y, 90, 30, CW, CH)
cardCheck(like, CW, CH)

-- Invitation facultative 2 : FAVORITE THE GAME (L-845 dit si Roblox permet de vérifier ou de récompenser un favori)
local favorite = equalCard("FavoriteCard", 246, Color3.fromRGB(255, 182, 46), Color3.fromRGB(224, 101, 10), "Favorite", "UI_HowTo_Favorite")
hiddenIcon(favorite, "FavoriteIcon") -- étoile : image à poser (pas de Decal au dépôt)
cardButton(favorite, "FavoriteButton", "FAVORITE", 11, BTN_Y, 90, CW, CH, nil, BTN_H)
cardStatus(favorite, "FavoritedLabel", "FAVORITED!", 11, BTN_Y, 90, 30, CW, CH)
cardCheck(favorite, CW, CH)

-- Étape qui débloque le cadeau : JOIN (membre du groupe), en DERNIER à droite (v8 : ordre LIKE, FAVORITE, JOIN)
local group = equalCard("GroupCard", 362, Color3.fromRGB(213, 139, 242), Color3.fromRGB(116, 36, 176), "Join group", "UI_HowTo_JoinGroup")
local groupName = text("GroupName", group, "ROUNDSTONE STUDIO", 4 * K, 100 * K, 104 * K, 16 * K, { max = 30, stroke = 0.1, z = 6 }, CW * K, CH * K)
groupName.Visible = false -- v7 : le nom du groupe est dans la capture ; le code peut l'écrire, il reste caché
hiddenIcon(group, "GroupIcon", decalImage("UI_Icon_Invite") or "")
cardButton(group, "JoinButton", "JOIN", 11, BTN_Y, 90, CW, CH, greenSrc, BTN_H)
cardStatus(group, "JoinedLabel", "JOINED!", 11, BTN_Y, 90, 30, CW, CH)
cardCheck(group, CW, CH)

-- Pas de pastilles « 1 » et « 2 » (Clément, 12/12 : « revoit les numéros ») : l'ordre se lit de gauche à droite.

-- Pied : indice, bouton CLAIM (clone du vert) et pastille CLAIMED
local claimHint = text("ClaimHint", page, "JOIN THE GROUP TO CLAIM!", 2 * K, 203 * K, 148 * K, 32 * K, { max = 30, stroke = 0.11, color = Color3.fromRGB(255, 217, 28) })
claimHint.Visible = false -- v8 : plus d'indice écrit ; le CLAIM grisé / allumé et la coche de JOIN suffisent
-- v13 : en y 174 (cartes de y 6 à 162 : 12 d'air au-dessus)
-- v13 : CLAIM aussi large que les trois cartes : de x 130 (gauche de LIKE) à x 474 (droite de JOIN) = 344 de maquette (0,71 de la page)
local CLAIM_X, CLAIM_WPX = 130, 344
local CLAIM_HPX = CLAIM_H * PAGE_H / K -- v12 : hauteur en cotes de maquette (28,9) ; MinHeight impose 44 px réels
local claim = cloneButton(greenSrc, "ClaimButton", page, "CLAIM", GIFT_ICON_IMAGE, CLAIM_X * K, 206.6 * K, CLAIM_WPX * K, CLAIM_HPX * K)
claim.ZIndex = 3
-- v17 : cadeau plus petit, Sunburst seulement derrière lui, mot CLAIM à sa droite (positions en fractions du bouton ; maquette 344 × 35 : gift 36 × 32
-- en x 118,5, mot en x 162,5)
do
	local GIFT_CX = 0.397
	local gift = claim:FindFirstChild("Icon", true)
	if gift and gift:IsA("ImageLabel") then
		gift.AnchorPoint = Vector2.new(0.5, 0.5)
		gift.Position = UDim2.fromScale(GIFT_CX, 0.5)
		gift.Size = UDim2.fromScale(0.105, 0.92)
		gift.ScaleType = Enum.ScaleType.Fit
	end
	local sun = claim:FindFirstChild("Sunburst", true)
	if sun and sun:IsA("GuiObject") then
		sun.AnchorPoint = Vector2.new(0.5, 0.5)
		sun.Position = UDim2.fromScale(GIFT_CX, 0.5)
		sun.Size = UDim2.fromScale(0, 2) -- carré (UIAspectRatio 1, axe dominant = hauteur) : 2 fois la hauteur du bouton, coupé par le bouton
		local ar = sun:FindFirstChildOfClass("UIAspectRatioConstraint") or Instance.new("UIAspectRatioConstraint")
		ar.AspectRatio = 1
		ar.DominantAxis = Enum.DominantAxis.Height
		ar.Parent = sun
		if sun.Parent and sun.Parent:IsA("GuiObject") then
			sun.Parent.ClipsDescendants = true
		end
	end
	for _, d in claim:GetDescendants() do
		if (d.Name == "Label" or d.Name == "LabelShadow") and d:IsA("TextLabel") then
			d.AnchorPoint = Vector2.new(0, d.AnchorPoint.Y)
			d.Position = UDim2.new(0.472, 0, d.Position.Y.Scale, d.Position.Y.Offset)
			d.Size = UDim2.new(0.3, 0, d.Size.Y.Scale, d.Size.Y.Offset)
			d.TextXAlignment = Enum.TextXAlignment.Left
		end
	end
end
-- v15 : même vert que le CLAIM du Daily, jamais estompé (aucune transparence ajoutée ; DisabledShade seul grise le bouton)
local shade = make("Frame", "DisabledShade", claim, {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(86, 92, 108), -- v13 : gris (verrouillé), plus un voile noir
	BackgroundTransparency = 0.04,
	BorderSizePixel = 0,
	ZIndex = 30,
	Visible = true, -- v13 : visible tant que LIKE, FAVORITE et JOIN ne sont pas TOUS faits (le code l'éteint)
})
if STYLED then
	make("UICorner", "UICorner", shade, { CornerRadius = UDim.new(0.055, 0) })
	make("UIStroke", "UIStroke", shade, { Color = Color3.fromRGB(34, 38, 50), Thickness = 0.04, StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
-- v13 : cadenas (même image que Streak.DayN.Lock du Daily, 112359396081383) et mot CLAIM, enfants de DisabledShade : ils disparaissent avec lui
local lockIcon = make("ImageLabel", "LockIcon", shade, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.36, 0.5),
	Size = UDim2.fromScale(0.5, 0.62),
	BackgroundTransparency = 1,
	Image = "rbxassetid://112359396081383",
	ScaleType = Enum.ScaleType.Fit,
	ZIndex = 31,
})
make("UIAspectRatioConstraint", "UIAspectRatioConstraint", lockIcon, { AspectRatio = 1 })
local lockLabel = text("LockLabel", shade, "CLAIM", 0.44 * CLAIM_WPX * K, 0.12 * CLAIM_HPX * K, 0.4 * CLAIM_WPX * K, 0.76 * CLAIM_HPX * K, { max = 24, stroke = 0.12, color = Color3.fromRGB(205, 210, 222), z = 31 }, CLAIM_WPX * K, CLAIM_HPX * K)
local claimed = box("ClaimedPill", page, CLAIM_X * K, 206.6 * K, CLAIM_WPX * K, CLAIM_HPX * K, Color3.fromRGB(110, 114, 124))
claimed.Visible = false
claimed.ZIndex = 3
style(claimed, { corner = 0.055, stroke = 0.05 })
text("ClaimedLabel", claimed, "CLAIMED", 0, 0, CLAIM_WPX * K, CLAIM_HPX * K, { max = 40, stroke = 0.1, z = 6 }, CLAIM_WPX * K, CLAIM_HPX * K)

-- v18b : fenêtre LikePopup (L-884 : noms lus par le code d'Ironix, tous facultatifs) ------------------------------------
-- LikePopup > ConfirmButton (« I LIKED IT »), Checking (Frame) > Spinner (ImageLabel, le code le fait tourner) + CheckingLabel (« CHECKING... »),
-- CancelButton. (FavoritePopup abandonnée le 13/12 : fenêtres natives de Roblox.) Règle « on montre au joueur exactement quoi faire » : HowToShot est
-- le dessin propre de l'élément Roblox à toucher (UI_HowTo_Like / UI_HowTo_Favorite, PNG 512 publiés), pas une capture avec des pseudos.
-- Version GRISE : STYLED = false (bons noms, aucun style) ; habillée : STYLED = true. v18 : CloseButton / LikeCloseButton disparaît, CancelButton (clone de
-- la seule croix du jeu) la remplace ; LikedButton devient ConfirmButton ; CheckingState devient Checking.
-- Cotes de maquette 600 × 400 (rapport 1,5, règle des 580 px : à 667 × 317 la fenêtre fait environ 399 × 266 px). ScreenGui en ZIndexBehavior
-- Global : tout ce qui est dans la fenêtre reçoit PZ de plus pour passer au-dessus de Root (Window, onglets, pastilles).
local PZ = 200
local PW, PH = 600, 400
make("Frame", "LikeDim", gui, {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.4,
	BorderSizePixel = 0,
	Active = true, -- avale les touchers derrière la fenêtre
	Visible = false,
	ZIndex = PZ - 1,
})
local function buildPopup(popupName, titleChars, instructionChars, shotDecal, confirmChars, headerTop, headerBottom)
	local popup = make("Frame", popupName, gui, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.9, 0.84),
		BackgroundColor3 = Color3.fromRGB(6, 11, 30), -- fond noir bleu nuit
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = PZ,
	})
	make("UIAspectRatioConstraint", "UIAspectRatioConstraint", popup, { AspectRatio = PW / PH, AspectType = Enum.AspectType.FitWithinMaxSize, DominantAxis = Enum.DominantAxis.Height })
	make("UISizeConstraint", "UISizeConstraint", popup, { MaxSize = Vector2.new(640, 427) })
	style(popup, { stroke = 0.01, strokeColor = Color3.fromRGB(5, 7, 15) })

	-- Bandeau de titre de la couleur de la carte (bleu LIKE, orange FAVORITE), un peu plus large et plus haut que le cadre, en relief
	local HEADER_Y, HEADER_H = -22, 78 -- v18b : bandeau un peu plus haut pour que la croix y tienne avec de la marge
	local header = box("Header", popup, -10, HEADER_Y, 620, HEADER_H, headerTop, PW, PH)
	header.ZIndex = 2
	style(header, { top = headerTop, bottom = headerBottom, stroke = 0.012 })
	text("Title", header, titleChars, 70, 6, 460, 66, { title = true, max = 60, stroke = 0.09, top = Color3.fromRGB(255, 255, 255), bottom = Color3.fromRGB(196, 228, 255), z = 3 }, 620, HEADER_H)

	-- CancelButton (v18c) : zone de toucher TRANSPARENTE (TextButton, c'est lui que le code lit), 44 px au moins (UISizeConstraint), centrée verticalement
	-- sur le bandeau, bord droit à 590 / 600. La croix visible, CrossArt (clone de la croix des récompenses, la seule croix du jeu, Interactable = false), est
	-- à côté, dans la fenêtre : 0,70 de la hauteur du bandeau (54,6 de 78), même rapport à toutes les tailles, même centre et même bord droit que CancelButton.
	local CROSS_H = 0.70 * HEADER_H -- 54,6 unités : 44,7 px à 844 × 390 (bandeau de 63,9), 36,3 px à 667 × 317 (bandeau de 51,9)
	local closeSrc = window:FindFirstChild("CloseButton")
	if closeSrc then
		local headerCenterY = HEADER_Y + HEADER_H / 2
		local crossPos = UDim2.fromScale((PW - 10) / PW, headerCenterY / PH)
		local cancel = make("TextButton", "CancelButton", popup, {
			Text = "",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = crossPos,
			Size = UDim2.fromScale(0, CROSS_H / PH),
			ZIndex = 6,
		})
		make("UIAspectRatioConstraint", "UIAspectRatioConstraint", cancel, { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height })
		make("UISizeConstraint", "UISizeConstraint", cancel, { MinSize = Vector2.new(44, 44) })
		local art = closeSrc:Clone()
		art.Name = "CrossArt"
		for _, c in art:GetChildren() do
			if c:IsA("UISizeConstraint") or c:IsA("UIAspectRatioConstraint") then
				c:Destroy()
			end
		end
		make("UIAspectRatioConstraint", "UIAspectRatioConstraint", art, { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height })
		art.AnchorPoint = Vector2.new(1, 0.5)
		art.Position = crossPos
		art.Size = UDim2.fromScale(0, CROSS_H / PH)
		art.Interactable = false -- le toucher passe à CancelButton
		art.Visible = true
		art.ZIndex = 5
		art.Parent = popup
	else
		warn("[UI-013] CloseButton de Window introuvable : fenêtre sans CancelButton.")
	end

	-- Consigne en deux lignes au plus (TextScaled + TextWrapped, 11 px au moins)
	text("Instruction", popup, instructionChars, 24, 62, 552, 40, { max = 30, stroke = 0.1, z = 3 }, PW, PH)

	-- Le dessin de l'élément Roblox à toucher, en grand (512 × 512, publié)
	image("HowToShot", popup, 24, 110, 262, 262, decalImage(shotDecal, true) or "", PW, PH).ZIndex = 4

	-- ConfirmButton : bouton vert validé (clone de RobuxShopButton dans un TextButton transparent, zone de toucher de 44 px au moins), seul le texte change
	-- v18c : bouton centré verticalement sur la carte du pouce (carte y 110 à 372, centre 241 ; bouton de 70 de haut en y 206), de x 341 à 551 (centre 446
	-- dans la colonne de droite) ; le texte est centré sur la FACE seule (la face du bouton validé = Group 1, 0,889 de la hauteur, centre 0,444 ; l'ombre
	-- en dessous est exclue), pas sur le bouton entier.
	local CONFIRM_X, CONFIRM_W, CONFIRM_H = 341, 210, 70
	local CONFIRM_Y = 110 + 262 / 2 - CONFIRM_H / 2
	local cp, cs = place(CONFIRM_X, CONFIRM_Y, CONFIRM_W, CONFIRM_H, PW, PH)
	local confirm = make("TextButton", "ConfirmButton", popup, {
		Position = cp,
		Size = cs,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6,
	})
	make("UISizeConstraint", "MinHeight", confirm, { MinSize = Vector2.new(0, 44) }) -- zone de toucher de 44 px au moins
	local pill = cloneButton(greenSrc, "Pill", confirm, confirmChars, nil, 0, 0, CONFIRM_W, CONFIRM_H, CONFIRM_W, CONFIRM_H)
	local pillMin = pill:FindFirstChild("MinHeight")
	if pillMin then
		pillMin:Destroy()
	end
	pill.ZIndex = 6
	local FACE_CENTER_Y = 0.444 -- Group 1 (la face) : centre à 0,444 du bouton ; le Label d'origine était à 0,4585
	local labelSrc = pill:FindFirstChild("Label", true)
	local shadowOffset = 0
	local shadowSrc = pill:FindFirstChild("LabelShadow", true)
	if labelSrc and shadowSrc then
		shadowOffset = shadowSrc.Position.Y.Scale - labelSrc.Position.Y.Scale
	end
	for _, d in pill:GetDescendants() do
		if d:IsA("TextLabel") and (d.Name == "Label" or d.Name == "LabelShadow") then
			d.TextSize = 24 -- TextSize avant TextScaled
			d.TextScaled = true
			d.TextWrapped = false
			d.TextXAlignment = Enum.TextXAlignment.Center
			d.TextYAlignment = Enum.TextYAlignment.Center
			d.AnchorPoint = Vector2.new(0.5, 0.5)
			d.Position = UDim2.fromScale(0.5, FACE_CENTER_Y + (if d.Name == "LabelShadow" then shadowOffset else 0))
			d.Size = UDim2.fromScale(0.84, 0.56)
			if d.Name == "Label" then
				local cap = d:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
				cap.MinTextSize = 11
				cap.MaxTextSize = 30
				cap.Parent = d
			end
		end
	end

	-- Checking : « CHECKING... » pendant environ 2,5 s ; le code l'affiche à la place de la consigne et du bouton et fait tourner Spinner
	local checking = make("Frame", "Checking", popup, {
		Position = UDim2.fromScale(310 / PW, 112 / PH),
		Size = UDim2.fromScale(270 / PW, 250 / PH),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 4,
	})
	local spinner = make("ImageLabel", "Spinner", checking, {
		Position = UDim2.fromScale(85 / 270, 30 / 250),
		Size = UDim2.fromScale(100 / 270, 100 / 250),
		BackgroundTransparency = 1,
		Image = "", -- le jour où Clément fournit une image ronde de chargement, elle se pose ici
		ZIndex = 5,
	})
	make("UIAspectRatioConstraint", "UIAspectRatioConstraint", spinner, { AspectRatio = 1 })
	make("UICorner", "UICorner", spinner, { CornerRadius = UDim.new(0.5, 0) })
	local ringStroke = make("UIStroke", "UIStroke", spinner, { Color = Color3.new(1, 1, 1), Thickness = 7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	-- anneau qui s'efface sur le dernier quart : on voit tourner l'arc quand le code fait tourner Spinner.Rotation
	make("UIGradient", "UIGradient", ringStroke, {
		Rotation = 0,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.65, 0.1),
			NumberSequenceKeypoint.new(0.8, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	text("CheckingLabel", checking, "CHECKING...", 0, 150, 270, 44, { max = 36, stroke = 0.1, z = 5 }, 270, 250)

	-- État « fait » (nom gardé de la v12, facultatif) : grosse coche blanche à contour #040435, sans pastille, puis le code ferme la fenêtre
	local done = make("Frame", "DoneState", popup, {
		Position = UDim2.fromScale(310 / PW, 112 / PH),
		Size = UDim2.fromScale(270 / PW, 250 / PH),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 4,
	})
	local doneCheck = box("DoneCheck", done, 85, 30, 100, 100, Color3.new(1, 1, 1), 270, 250)
	doneCheck.BackgroundTransparency = 1
	doneCheck.ZIndex = 5
	make("UIAspectRatioConstraint", "UIAspectRatioConstraint", doneCheck, { AspectRatio = 1 })
	local popupMark = text("CheckMark", doneCheck, "✓", 0, 0, 100, 100, { max = 90, stroke = 0.14, strokeColor = Color3.fromRGB(4, 4, 53), z = 6 }, 100, 100)
	popupMark.Font = Enum.Font.GothamBlack
	text("DoneLabel", done, "DONE!", 0, 150, 270, 44, { title = true, max = 44, stroke = 0.09, top = Color3.fromRGB(184, 255, 106), bottom = Color3.fromRGB(43, 224, 0), z = 5 }, 270, 250)

	-- Tout ce qui est dans la fenêtre passe au-dessus de Root (ZIndex global)
	for _, d in popup:GetDescendants() do
		if d:IsA("GuiObject") then
			d.ZIndex += PZ
		end
	end
	return popup
end
buildPopup("LikePopup", "LIKE THE GAME", "TAP THE THUMBS-UP ON THE GAME PAGE", "UI_HowTo_Like", "I LIKED IT", Color3.fromRGB(77, 163, 255), Color3.fromRGB(26, 68, 194))

print(`[UI-013] GiftTab et GiftPage créés dans {SCREEN} ({if STYLED then "habillés" else "gris"}) : v8, objet et gain à gauche, trois cartes égales LIKE / FAVORITE / JOIN avec l'élément Roblox dans HowToShot (v10, sans flèche), Golden Reindeer (v9).`)

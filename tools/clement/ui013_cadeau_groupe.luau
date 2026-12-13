--!nonstrict
-- ui013_cadeau_groupe.luau (UI-013, demande de Clément du 12/12 : « un UI pour que les joueurs like le jeu et rejoignent la
-- communauté pour obtenir un cadeau »). À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST.
-- NON LANCÉ à l'écriture de ce fichier.
--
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
local function decalImage(decalName)
	local icons = assets and assets:FindFirstChild("Icons")
	local decal = icons and icons:FindFirstChild(decalName)
	if decal and decal:IsA("Decal") then
		return decal.Texture
	end
	warn(`[UI-013] Decal {decalName} introuvable dans Assets/Icons : image laissée vide.`)
	return ""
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
local PAGE_W, PAGE_H = 1207, 679 -- v5 : page 482,8 × 271,6 (fenêtre 483 × 316, voir ui015_rewards_polish) ; la page de la maquette PC ; tout est posé en Scale de cette page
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
			icon.Image = decalImage(iconDecal)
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
	tabIcon.Image = decalImage("UI_Icon_Gift")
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

-- Les cotes ci-dessous sont celles de la maquette Figma v5 (page téléphone 482,8 × 271,6) ; K les ramène à la page de 1207 × 628.
local K = 2.5

local sunrise = ColorSequence.new(Color3.fromRGB(255, 241, 118), Color3.fromRGB(255, 154, 26))
local RARE_COLOR = Color3.fromHex("#2F9BFF") -- Config/Rarities, « Rare » ; le code lit la couleur de la rareté de l'objet donné
text("GiftTitle", page, "FREE GIFT", 4 * K, 2.4 * K, 144 * K, 33.6 * K, { title = true, max = 72, stroke = 0.09, strokeColor = Color3.fromRGB(27, 27, 36), top = sunrise.Keypoints[1].Value, bottom = sunrise.Keypoints[2].Value })
-- Le gros objet : image sans contour (icône ICON_Z3_CarteGraphiqueEnOr) ; en jeu le code peut y montrer le vrai modèle qui tourne (ViewportFrame).
image("GiftIcon", page, 13 * K, 36 * K, 126 * K, 87 * K, decalImage("ICON_Z3_CarteGraphiqueEnOr"), nil, nil, 126 / 87)
text("RewardLabel", page, "GOLDEN GRAPHICS CARD", 2 * K, 124 * K, 148 * K, 30 * K, { max = 30, stroke = 0.12 })
text("RarityLabel", page, "RARE", 2 * K, 156 * K, 148 * K, 18 * K, { max = 36, stroke = 0.12, color = RARE_COLOR })
text("RewardNote", page, "ONE TIME ONLY", 2 * K, 178 * K, 148 * K, 14.4 * K, { max = 28, stroke = 0.12, color = Color3.fromRGB(255, 217, 28) })

-- Cartes (v5). Chaque carte a ses cotes de maquette (cw × ch) ; ses enfants sont posés en Scale de la carte.
local function card(name, xPhone, yPhone, cw, ch, topColor, bottomColor)
	local c = box(name, page, xPhone * K, yPhone * K, cw * K, ch * K, topColor)
	c.ZIndex = 2
	style(c, { corner = 0.02, top = topColor, bottom = bottomColor, stroke = 0.014 })
	return c
end
local function cardCheck(c, cw, ch)
	local chk = box("Check", c, (cw - 24) * K, -9 * K, 32 * K, 32 * K, Color3.fromRGB(72, 255, 20), cw * K, ch * K)
	chk.ZIndex = 8
	chk.Visible = false
	style(chk, { corner = 0.5, stroke = 0.06 })
	text("CheckMark", chk, "✓", 0, 0, 32 * K, 32 * K, { max = 60, stroke = 0.1, z = 9 }, 32 * K, 32 * K)
end
local function cardStatus(c, name, chars, x, y, w, h, cw, ch)
	local t = text(name, c, chars, x * K, y * K, w * K, h * K, { title = true, max = 64, stroke = 0.1, top = Color3.fromRGB(184, 255, 106), bottom = Color3.fromRGB(43, 224, 0), z = 6 }, cw * K, ch * K)
	t.Visible = false
end
-- v6 : JOIN (le groupe, seule étape qui débloque) est le VERT validé (RobuxShopButton) ; LIKE et FAVORITE restent le bleu validé (IndexButton).
local function cardButton(c, name, chars, x, y, w, cw, ch, src)
	local b = cloneButton(src or blueSrc, name, c, chars, nil, x * K, y * K, w * K, 47 * K, cw * K, ch * K)
	b.ZIndex = 6
	return b
end

-- Étape 2, la seule qui débloque le cadeau, ACTION PRINCIPALE : JOIN (membre du groupe), carte 180 × 196
local group = card("GroupCard", 158, 16, 180, 196, Color3.fromRGB(213, 139, 242), Color3.fromRGB(116, 36, 176))
text("Title", group, "JOIN THE GROUP", 4 * K, 78 * K, 172 * K, 20 * K, { max = 40, stroke = 0.11, z = 6 }, 180 * K, 196 * K)
text("GroupName", group, "ROUNDSTONE STUDIO", 4 * K, 100 * K, 172 * K, 16 * K, { max = 30, stroke = 0.1, z = 6 }, 180 * K, 196 * K)
image("GroupIcon", group, 58 * K, 8 * K, 64 * K, 64 * K, decalImage("UI_Icon_Invite"), 180 * K, 196 * K)
cardButton(group, "JoinButton", "JOIN", 8, 141, 164, 180, 196, greenSrc)
cardStatus(group, "JoinedLabel", "JOINED!", 8, 152, 164, 24, 180, 196)
cardCheck(group, 180, 196)

-- Invitation facultative 1 : LIKE (un like ne se vérifie pas), carte discrète 130 × 94
local like = card("LikeCard", 346, 16, 130, 94, Color3.fromRGB(77, 163, 255), Color3.fromRGB(26, 68, 194))
text("Title", like, "LIKE THE GAME", 40 * K, 7 * K, 84 * K, 30 * K, { max = 28, stroke = 0.11, z = 6 }, 130 * K, 94 * K)
image("LikeIcon", like, 8 * K, 7 * K, 30 * K, 30 * K, "", 130 * K, 94 * K) -- pouce levé : image à poser (pas de Decal au dépôt), voir la maquette
cardButton(like, "LikeButton", "LIKE", 8, 40, 114, 130, 94)
cardStatus(like, "LikedLabel", "LIKED!", 8, 46, 114, 30, 130, 94)
cardCheck(like, 130, 94)

-- Invitation facultative 2 : FAVORITE THE GAME (L-845 dit si Roblox permet de vérifier ou de récompenser un favori), 130 × 94
local favorite = card("FavoriteCard", 346, 116, 130, 94, Color3.fromRGB(255, 182, 46), Color3.fromRGB(224, 101, 10))
text("Title", favorite, "FAVORITE THE GAME", 40 * K, 7 * K, 84 * K, 30 * K, { max = 28, stroke = 0.11, z = 6 }, 130 * K, 94 * K)
image("FavoriteIcon", favorite, 8 * K, 7 * K, 30 * K, 30 * K, "", 130 * K, 94 * K) -- étoile : image à poser (pas de Decal au dépôt), voir la maquette
cardButton(favorite, "FavoriteButton", "FAVORITE", 8, 40, 114, 130, 94)
cardStatus(favorite, "FavoritedLabel", "FAVORITED!", 8, 46, 114, 30, 130, 94)
cardCheck(favorite, 130, 94)

-- Pas de pastilles « 1 » et « 2 » (Clément, 12/12 : « revoit les numéros ») : l'ordre se lit de gauche à droite.

-- Pied : indice, bouton CLAIM (clone du vert) et pastille CLAIMED
text("ClaimHint", page, "JOIN THE GROUP TO CLAIM!", 2 * K, 226 * K, 148 * K, 32 * K, { max = 30, stroke = 0.11, color = Color3.fromRGB(255, 217, 28) })
local claim = cloneButton(greenSrc, "ClaimButton", page, "CLAIM", "UI_Icon_Gift", 158 * K, 220 * K, 316 * K, 47 * K)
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
local claimed = box("ClaimedPill", page, 158 * K, 220 * K, 316 * K, 47 * K, Color3.fromRGB(110, 114, 124))
claimed.Visible = false
claimed.ZIndex = 3
style(claimed, { corner = 0.055, stroke = 0.05 })
text("ClaimedLabel", claimed, "CLAIMED", 0, 0, 316 * K, 47 * K, { max = 40, stroke = 0.1, z = 6 }, 316 * K, 47 * K)

print(`[UI-013] GiftTab et GiftPage créés dans {SCREEN} ({if STYLED then "habillés" else "gris"}) : v5, groupe en action principale, like et favori discrets, Golden Graphics Card.`)

--!nonstrict
-- ui013_cadeau_groupe.luau (UI-013, demande de Clément du 12/12 : « un UI pour que les joueurs like le jeu et rejoignent la
-- communauté pour obtenir un cadeau »). À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST.
-- NON LANCÉ à l'écriture de ce fichier.
--
-- Ajoute à UI_Rewards un 3e onglet « Free Gift » (GiftTab) et sa page (GiftPage). Maquette Figma « Steal a Shop — UI », page
-- Actuel, section « UI-013 » (téléphone puis PC, états A « pas dans le groupe » et B « dans le groupe »). Rien d'autre ne
-- change dans UI_Rewards : DailyPage, PlaytimePage, leurs onglets, l'en-tête et la croix restent tels quels.
--
-- Boutons : seulement des clones de boutons validés du HUD (UI_HUD.LeftRail) : ClaimButton = clone du vert (RobuxShopButton,
-- texte « CLAIM », icône du cadeau), JoinButton et LikeButton = clones du bleu (IndexButton, textes « JOIN » et « LIKE »). Aucun bouton inventé.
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
--     RewardNote (TextLabel « ONE TIME ONLY »)
--     LikeCard (Frame, étape 1, obligatoire) : Title, Hint, LikeIcon,
--       LikeButton (clone du bleu ; au toucher le code note « a touché LIKE », côté serveur, une seule fois),
--       LikedLabel (« LIKED! », caché), Check (coche verte, cachée). Un like ne se vérifie pas : seul le toucher est noté.
--     GroupCard (Frame, étape 2) : Title, GroupName (TextLabel, nom du groupe écrit par le code), GroupIcon,
--       JoinButton (clone du bleu ; ouvre l'invitation de Roblox pour le groupe), JoinedLabel (« JOINED! », caché),
--       Check (coche verte, cachée)
--     ClaimHint (TextLabel : « DO THE 2 STEPS TO CLAIM! » / « READY TO CLAIM! » / « CLAIMED! »)
--     ClaimButton (clone du vert) ; ClaimButton.DisabledShade (Frame noir 55 %, visible = bouton grisé : tant que les DEUX
--       étapes ne sont pas cochées)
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
local PAGE_W, PAGE_H = 1207, 628 -- la page de la maquette PC ; tout est posé en Scale de cette page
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

local function image(name, parent, x, y, w, h, img, parentW, parentH)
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
	make("UIAspectRatioConstraint", "UIAspectRatioConstraint", i, { AspectRatio = 1 })
	return i
end

-- Clone d'un bouton validé : seul le texte de Label et LabelShadow, et l'image de Icon, changent.
local function cloneButton(src, name, parent, chars, iconDecal, x, y, w, h)
	local b = src:Clone()
	b.Name = name
	for _, d in b:GetDescendants() do
		if (d.Name == "Label" or d.Name == "LabelShadow") and d:IsA("TextLabel") then
			d.Text = chars
		end
	end
	local icon = b:FindFirstChild("Icon", true)
	if icon and icon:IsA("ImageLabel") then
		icon.Image = decalImage(iconDecal)
	end
	local sun = b:FindFirstChild("Sunburst", true)
	if sun then
		sun.Visible = false -- pas de soleil sur un bouton d'action pas encore prêt ; le code le montre quand CLAIM est prêt
	end
	local p, s = place(x, y, w, h)
	b.Position = p
	b.Size = s
	b.AnchorPoint = Vector2.new(0, 0)
	b.Visible = true
	make("UISizeConstraint", "MinHeight", b, { MinSize = Vector2.new(142, 44) })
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

local sunrise = ColorSequence.new(Color3.fromRGB(255, 241, 118), Color3.fromRGB(255, 154, 26))
text("GiftTitle", page, "FREE GIFT", 30, 6, 360, 84, { title = true, max = 72, stroke = 0.09, strokeColor = Color3.fromRGB(27, 27, 36), top = sunrise.Keypoints[1].Value, bottom = sunrise.Keypoints[2].Value })
image("GiftIcon", page, 80, 100, 260, 260, decalImage("UI_Icon_Gift"))
text("RewardLabel", page, "BEST ZONE CRATE", 20, 372, 380, 44, { max = 34, stroke = 0.12 })
text("RewardNote", page, "ONE TIME ONLY", 20, 420, 380, 36, { max = 28, stroke = 0.12, color = Color3.fromRGB(255, 217, 28) })

-- Cartes (370 × 420 dans la page ; leurs enfants sont posés en Scale de la carte)
local CW, CH = 370, 420
local function card(name, x, topColor, bottomColor)
	local c = box(name, page, x, 40, CW, CH, topColor)
	c.ZIndex = 2
	style(c, { corner = 0.02, top = topColor, bottom = bottomColor, stroke = 0.014 })
	return c
end
local like = card("LikeCard", 410, Color3.fromRGB(77, 163, 255), Color3.fromRGB(26, 68, 194))
local group = card("GroupCard", 797, Color3.fromRGB(213, 139, 242), Color3.fromRGB(116, 36, 176))

text("Title", like, "LIKE THE GAME", 10, 140, 350, 48, { max = 32, stroke = 0.11, z = 6 }, CW, CH)
text("Hint", like, "HIT THE THUMBS-UP ON THE GAME PAGE", 20, 200, 330, 80, { max = 28, stroke = 0.1, z = 6 }, CW, CH)
image("LikeIcon", like, 130, 20, 110, 110, "", CW, CH) -- pouce levé : image à poser (pas de Decal au dépôt), voir la maquette
-- Étape 1 obligatoire (Clément, 12/12 : « Pas optionnal de like ») : LikeButton (clone du bleu validé) puis LIKED! + coche.
local likeButton = cloneButton(blueSrc, "LikeButton", like, "LIKE", "UI_Icon_Invite", 25, 290, 330, 102)
do
	local p, s = place(25, 290, 330, 102, CW, CH)
	likeButton.Position = p
	likeButton.Size = s
	likeButton.ZIndex = 6
	-- pas de Decal de pouce au dépôt : l'icône du clone est celle de LikeIcon (même image à poser), sinon vide
	local icon = likeButton:FindFirstChild("Icon", true)
	if icon and icon:IsA("ImageLabel") then
		icon.Image = ""
	end
end
local liked = text("LikedLabel", like, "LIKED!", 15, 290, 340, 80, { title = true, max = 64, stroke = 0.1, top = Color3.fromRGB(184, 255, 106), bottom = Color3.fromRGB(43, 224, 0), z = 6 }, CW, CH)
liked.Visible = false
local likeCheck = box("Check", like, 305, -22, 80, 80, Color3.fromRGB(72, 255, 20), CW, CH)
likeCheck.ZIndex = 8
likeCheck.Visible = false
style(likeCheck, { corner = 0.5, stroke = 0.06 })
text("CheckMark", likeCheck, "✓", 0, 0, 80, 80, { max = 60, stroke = 0.1, z = 9 }, 80, 80)

text("Title", group, "JOIN THE GROUP", 10, 140, 350, 48, { max = 32, stroke = 0.11, z = 6 }, CW, CH)
text("GroupName", group, "ROUNDSTONE STUDIO", 20, 200, 330, 70, { max = 28, stroke = 0.1, z = 6 }, CW, CH)
image("GroupIcon", group, 130, 20, 110, 110, decalImage("UI_Icon_Invite"), CW, CH)
local joinButton = cloneButton(blueSrc, "JoinButton", group, "JOIN", "UI_Icon_Invite", 25, 290, 330, 102)
joinButton.Parent = group
-- le clone a été posé en Scale de la PAGE ; on le recale en Scale de la carte
do
	local p, s = place(25, 290, 330, 102, CW, CH)
	joinButton.Position = p
	joinButton.Size = s
end
joinButton.ZIndex = 6
local joined = text("JoinedLabel", group, "JOINED!", 15, 290, 340, 80, { title = true, max = 64, stroke = 0.1, top = Color3.fromRGB(184, 255, 106), bottom = Color3.fromRGB(43, 224, 0), z = 6 }, CW, CH)
joined.Visible = false
local check = box("Check", group, 305, -22, 80, 80, Color3.fromRGB(72, 255, 20), CW, CH)
check.ZIndex = 8
check.Visible = false
style(check, { corner = 0.5, stroke = 0.06 })
text("CheckMark", check, "✓", 0, 0, 80, 80, { max = 60, stroke = 0.1, z = 9 }, 80, 80)

-- Pas de pastilles « 1 » et « 2 » (Clément, 12/12 : « revoit les numéros ») : l'ordre se lit de gauche à droite.

-- Pied : indice, bouton CLAIM (clone du vert) et pastille CLAIMED
text("ClaimHint", page, "DO THE 2 STEPS TO CLAIM!", 20, 500, 380, 80, { max = 30, stroke = 0.11, color = Color3.fromRGB(255, 217, 28) })
local claim = cloneButton(greenSrc, "ClaimButton", page, "CLAIM", "UI_Icon_Gift", 640, 490, 360, 112)
claim.ZIndex = 3
local shade = make("Frame", "DisabledShade", claim, {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(0, 0, 0),
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	ZIndex = 30,
	Visible = true,
})
if STYLED then
	make("UICorner", "UICorner", shade, { CornerRadius = UDim.new(0.055, 0) })
end
local claimed = box("ClaimedPill", page, 640, 490, 360, 112, Color3.fromRGB(110, 114, 124))
claimed.Visible = false
claimed.ZIndex = 3
style(claimed, { corner = 0.055, stroke = 0.05 })
text("ClaimedLabel", claimed, "CLAIMED", 0, 0, 360, 112, { max = 40, stroke = 0.1, z = 6 }, 360, 112)

print(`[UI-013] GiftTab et GiftPage créés dans {SCREEN} ({if STYLED then "habillés" else "gris"}).`)

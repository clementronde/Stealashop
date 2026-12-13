--!nocheck
-- UI_Loading : nouvelle barre (bords arrondis en pilule, voleur qui court au bout de la barre, policier derrière), demandée par Clément le 12/12.
-- Pour l'exécutant Studio, en Edit (barre de commande ou execute_luau), place LAB puis DEV. Rejouable (s'arrête si la barre est déjà posée).
-- Maquette et planche : StealAShop-Art/Captures/2026-12-13_Loading_barre/planche_loading_barre.png (simulation de cette mise en page).
-- Images : StealAShop-Art/References/UI/Loading_2026-12-12/barre/Loading_Voleur.png et Loading_Policier.png, publiées par
-- tools\clement\publier_loading_coureurs.ps1 (barre\coureurs_ids.csv) : mettre les deux ID Decal ci-dessous.
--
--   1. DRY_RUN = true par défaut : vérifie tout et liste ce qui changerait, sans rien toucher (pas de LoadAsset).
--   2. Garde : Edit seulement (pas de Play) et jamais la PROD ni la place TEST ; le LAB et le DEV passent.
--   3. VOLEUR_ID / POLICIER_ID = ID Decal du CSV. Tant qu'un des deux vaut 0, le script s'arrête avant de rien changer
--      (sauf en DRY_RUN, qui liste quand même).
--   4. Avant tout changement : copie de UI_Loading dans ServerStorage/MapBackups/<date>_UI_loading_barre (jamais écrasée :
--      une copie de plus prend un suffixe _b2, _b3…).
--   5. Aucun nom lu par le code d'Ironix ne change : Root, Bar, Bar/Fill, Bar/Percent, Tip, SkipButton. Aucun script posé.
--
-- Ce qu'il fait (la barre seulement ; Tip, Logo, SkipButton, Hero ne bougent pas) :
--   - Bar devient un cadre transparent plus haut (K = 2,8 fois l'ancienne barre), bas ancré au même 0,92 que SkipButton ;
--     son UIStroke, son fond et ses bords vont dans un nouveau cadre Track (pilule : UICorner 0,5) en bas de Bar.
--     Raison : Fill (que le code agrandit par Size = (p, 1)) prend la hauteur de Bar ; les coureurs, enfants de Fill, ont
--     donc la place de se tenir DEBOUT sur la barre, et Fill, ClipsDescendants, les rogne à gauche tant que la barre est presque vide.
--   - Fill devient transparent, ClipsDescendants ; son UIGradient (même couleur) et Shine (même reflet, rentré de 11 px de
--     chaque côté pour suivre l'arrondi) passent dans un nouveau cadre Pill (UICorner 0,5) collé en bas de Fill.
--   - Percent : même texte, recentré sur Track (le code écrit toujours dans Bar/Percent).
--   - Runner (voleur) et Chaser (policier) : ImageLabel enfants de Fill, bord droit sur le bord droit de Fill, pieds sur le
--     haut de la pilule ; taille = 0,62 de la hauteur de Fill (SizeConstraint RelativeYY : carrés). Chaser est juste derrière.

local DRY_RUN = true -- true : vérifie et liste seulement. Passer à false pour poser vraiment.
local VOLEUR_ID = 110764806588331 -- ID Decal de UI_Loading_Voleur (coureurs_ids.csv de publier_loading_coureurs.ps1)
local POLICIER_ID = 72382338571386 -- ID Decal de UI_Loading_Policier

local K = 2.8 -- Bar = K fois la hauteur de la barre d'avant (0,078 de l'écran, 26 px au moins)
local BAR_BAS = 0.92 -- bas de la barre = bas du SkipButton
local RUN = 0.62 -- taille des coureurs, en hauteur de Fill
local PIEDS = 0.69 -- les pieds, en hauteur de Fill (le haut de la pilule est à 1 − 1/K = 0,643)
local CHASE_ANCRE = 1.5 -- AnchorPoint X du policier : son bord droit est à 0,5 coureur à gauche du bord droit de Fill
local SHINE_RENTRE = 22 -- px retirés à la largeur de Shine (11 de chaque côté)

local PLACE_PROD = 121215476173365
local PLACE_TEST = 94785952318518

local RS = game:GetService("RunService")
local RF = game:GetService("ReplicatedFirst")
local SS = game:GetService("ServerStorage")
local IS = game:GetService("InsertService")
local CG = game:GetService("CoreGui")

local out = {}
local function say(s)
	table.insert(out, s)
end
local function stop(s)
	say("ARRÊT : " .. s .. " Rien n'a été touché.")
	return table.concat(out, "\n")
end

-- 0. Gardes et vérifications (rien n'est touché ici)
if RS:IsRunning() then
	return stop("un Play est en cours : ce script ne tourne qu'en Edit.")
end
if game.PlaceId == PLACE_PROD or game.PlaceId == PLACE_TEST then
	return stop("place PROD ou TEST (" .. game.PlaceId .. ") : ce script ne tourne que dans le LAB ou le DEV.")
end
say("Place " .. tostring(game.PlaceId) .. " (Edit), ni PROD ni TEST.")

local gui = RF:FindFirstChild("UI_Loading")
if not gui or not gui:IsA("ScreenGui") then
	return stop("ReplicatedFirst.UI_Loading introuvable.")
end
for _, d in gui:GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		return stop("UI_Loading contient un script (" .. d:GetFullName() .. ") : aucun script dans l'UI.")
	end
end
local root = gui:FindFirstChild("Root")
local bar = root and root:FindFirstChild("Bar")
local fill = bar and bar:FindFirstChild("Fill")
local percent = bar and bar:FindFirstChild("Percent")
local stroke = bar and bar:FindFirstChildOfClass("UIStroke")
local minBar = bar and bar:FindFirstChildOfClass("UISizeConstraint")
local shine = fill and fill:FindFirstChild("Shine")
local grad = fill and fill:FindFirstChildOfClass("UIGradient")
local manque = {}
for _, p in { { "Root", root }, { "Bar", bar }, { "Bar/Fill", fill }, { "Bar/Percent", percent }, { "Bar/UIStroke", stroke }, { "Bar/UISizeConstraint", minBar }, { "Fill/Shine", shine }, { "Fill/UIGradient", grad } } do
	if p[2] == nil then
		table.insert(manque, p[1])
	end
end
if #manque > 0 then
	return stop("UI_Loading n'a pas la forme attendue, il manque : " .. table.concat(manque, ", ") .. ".")
end
if not (bar:IsA("Frame") and fill:IsA("Frame") and shine:IsA("Frame") and percent:IsA("TextLabel")) then
	return stop("Bar, Fill ou Shine n'est pas un Frame, ou Percent n'est pas un TextLabel.")
end
if bar:FindFirstChild("Track") or fill:FindFirstChild("Pill") or fill:FindFirstChild("Runner") then
	return stop("la barre est déjà posée (Track, Pill ou Runner existe).")
end
say(("Bar : %s, %s, fond %s (transp. %.2f) → cadre transparent, ancré en bas à (0,07 ; %.2f), taille (0,5 ; %.4f), hauteur mini %d px"):format(
	tostring(bar.Position), tostring(bar.Size), bar.BackgroundColor3:ToHex(), bar.BackgroundTransparency, BAR_BAS, 0.078 * K, 26 * K))
say("Track (nouveau) : reprend fond, transparence et UIStroke de Bar ; UICorner 0,5 (pilule)")
say("Fill : fond blanc → transparent, ClipsDescendants ; UIGradient et Shine passent dans Pill (nouveau, UICorner 0,5)")
say(("Shine : rentré de %d px, y 0,14"):format(SHINE_RENTRE))
say("Percent : recentré sur Track, même texte et même police")
say(("Runner (voleur, ZIndex 8) et Chaser (policier, ZIndex 7) : ImageLabel enfants de Fill, taille %.2f de Fill, pieds à %.2f, Chaser ancre X %.1f"):format(RUN, PIEDS, CHASE_ANCRE))

if DRY_RUN then
	say("DRY_RUN : rien n'a été touché. Mettre VOLEUR_ID et POLICIER_ID, puis passer DRY_RUN à false.")
	return table.concat(out, "\n")
end
if VOLEUR_ID == 0 or POLICIER_ID == 0 then
	return stop("VOLEUR_ID ou POLICIER_ID vaut 0 : publier d'abord les images (tools\\clement\\publier_loading_coureurs.ps1) et noter les ID.")
end

-- 1. ID d'image à partir des ID Decal (comme les icônes ICON_)
local function imageDe(decalId)
	local ok, modele = pcall(function()
		return IS:LoadAsset(decalId)
	end)
	if not ok then
		return nil, "LoadAsset(" .. decalId .. ") refusé : " .. tostring(modele)
	end
	local decal = modele:FindFirstChildWhichIsA("Decal", true)
	local image = decal and decal.Texture
	modele:Destroy()
	if not image or image == "" then
		return nil, "pas d'image dans le Decal " .. decalId .. "."
	end
	return image
end
local imgVoleur, e1 = imageDe(VOLEUR_ID)
if not imgVoleur then
	return stop(e1)
end
local imgPolicier, e2 = imageDe(POLICIER_ID)
if not imgPolicier then
	return stop(e2)
end
say("Images : voleur " .. imgVoleur .. ", policier " .. imgPolicier)

-- 2. Sauvegarde (rien n'est changé avant d'être copié)
local mb = SS:FindFirstChild("MapBackups")
if not mb then
	mb = Instance.new("Folder")
	mb.Name = "MapBackups"
	mb.Parent = SS
end
local base = os.date("%Y-%m-%d") .. "_UI_loading_barre"
local nomSauvegarde, k = base, 1
while mb:FindFirstChild(nomSauvegarde) do
	k += 1
	nomSauvegarde = base .. "_b" .. k
end
local dossier = Instance.new("Folder")
dossier.Name = nomSauvegarde
dossier.Parent = mb
gui:Clone().Parent = dossier
say("Sauvegarde : ServerStorage/MapBackups/" .. nomSauvegarde .. "/UI_Loading")

-- 3. Track : la barre vide (pilule), à la place des anciens fond et contour de Bar
local rondeur = UDim.new(0.5, 0)
local track = Instance.new("Frame")
track.Name = "Track"
track.AnchorPoint = Vector2.new(0, 1)
track.Position = UDim2.fromScale(0, 1)
track.Size = UDim2.fromScale(1, 1 / K)
track.BackgroundColor3 = bar.BackgroundColor3
track.BackgroundTransparency = bar.BackgroundTransparency
track.BorderSizePixel = 0
track.ZIndex = bar.ZIndex
local c1 = Instance.new("UICorner")
c1.CornerRadius = rondeur
c1.Parent = track
stroke.Parent = track
stroke.LineJoinMode = Enum.LineJoinMode.Round
track.Parent = bar

bar.BackgroundTransparency = 1
bar.AnchorPoint = Vector2.new(0, 1)
bar.Position = UDim2.fromScale(bar.Position.X.Scale, BAR_BAS)
bar.Size = UDim2.fromScale(bar.Size.X.Scale, bar.Size.Y.Scale * K)
minBar.MinSize = Vector2.new(minBar.MinSize.X, minBar.MinSize.Y * K)
bar.ClipsDescendants = false

-- 4. Fill (que le code agrandit) devient le cadre qui rogne ; la pilule verte passe dans Pill
local pill = Instance.new("Frame")
pill.Name = "Pill"
pill.AnchorPoint = Vector2.new(0, 1)
pill.Position = UDim2.fromScale(0, 1)
pill.Size = UDim2.fromScale(1, 1 / K)
pill.BackgroundColor3 = fill.BackgroundColor3
pill.BorderSizePixel = 0
pill.ZIndex = fill.ZIndex
local c2 = Instance.new("UICorner")
c2.CornerRadius = rondeur
c2.Parent = pill
grad.Parent = pill
shine.Parent = pill
shine.AnchorPoint = Vector2.new(0.5, 0)
shine.Position = UDim2.fromScale(0.5, 0.14)
shine.Size = UDim2.new(1, -SHINE_RENTRE, shine.Size.Y.Scale, 0)
local c3 = Instance.new("UICorner")
c3.CornerRadius = rondeur
c3.Parent = shine
pill.Parent = fill

fill.BackgroundTransparency = 1
fill.AnchorPoint = Vector2.new(0, 0)
fill.Position = UDim2.fromScale(0, 0)
fill.Size = UDim2.fromScale(fill.Size.X.Scale, 1)
fill.ClipsDescendants = true

-- 5. Percent : recentré sur Track
percent.AnchorPoint = Vector2.new(0.5, 0.5)
percent.Position = UDim2.fromScale(0.5, 1 - 0.5 / K)
percent.Size = UDim2.fromScale(percent.Size.X.Scale, percent.Size.Y.Scale / K)

-- 6. Les coureurs
local function coureur(nom, image, ancreX, zindex)
	local im = Instance.new("ImageLabel")
	im.Name = nom
	im.BackgroundTransparency = 1
	im.BorderSizePixel = 0
	im.Image = image
	im.ScaleType = Enum.ScaleType.Fit
	im.SizeConstraint = Enum.SizeConstraint.RelativeYY -- X et Y en hauteur de Fill : l'image reste carrée, Fill change de largeur
	im.Size = UDim2.fromScale(RUN, RUN)
	im.AnchorPoint = Vector2.new(ancreX, 1)
	im.Position = UDim2.fromScale(1, PIEDS)
	im.ZIndex = zindex
	im.Parent = fill
	return im
end
local chaser = coureur("Chaser", imgPolicier, CHASE_ANCRE, 7)
local runner = coureur("Runner", imgVoleur, 1, 8)

-- 7. Mesure (si CoreGui est accessible depuis ce script : copie temporaire, détruite aussitôt)
local ok, mesure = pcall(function()
	local copie = gui:Clone()
	copie.Name = "_MESURE_BARRE"
	copie.Parent = CG
	local r = copie.Root
	local b = r.Bar
	local texte = ("Mesure (vue de Studio) : Bar %s, Track %s, Fill %s, Runner %s, Chaser %s, Percent.TextBounds %s")
		:format(tostring(b.AbsoluteSize), tostring(b.Track.AbsoluteSize), tostring(b.Fill.AbsoluteSize),
			tostring(b.Fill.Runner.AbsoluteSize), tostring(b.Fill.Chaser.AbsoluteSize), tostring(b.Percent.TextBounds))
	copie:Destroy()
	return texte
end)
say(ok and mesure or ("Mesure impossible depuis ce script (CoreGui : " .. tostring(mesure) .. ") : la faire sur une copie _PHONE_CLAUDE dans StarterGui aux 5 tailles."))
say("Fait. Lancer le ContractChecker (aucune ligne rouge), captures aux 5 tailles (844 × 332, 667 × 317, 1024 × 710, 1366 × 710, 1920 × 1022) avec Fill à 10 %, 50 %, 95 %, save_place, journal de Studio.")
return table.concat(out, "\n")

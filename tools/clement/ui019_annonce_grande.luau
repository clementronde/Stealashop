--!nocheck
-- UI-019 / L-895, annonces de l'Admin (Cantin et Clément, 13/12 soir) : « minuscules en Play, au moins 5 fois plus gros »,
-- avec « un voile sombre derrière, comme NIGHT IN ». Ce script pose la taille ET la bande ensemble ; il remplace
-- tools\clement\ui019_annonce_bande.luau (à ne plus lancer : sa Band, posée dans la Line qui a un UIListLayout, prendrait une place dans la ligne).
-- Pour l'exécutant Studio, en Edit (barre de commande ou execute_luau), LAB puis DEV. Rejouable : toutes les valeurs sont écrites
-- en dur (pas de « × 4 » sur l'existant), donc le résultat est le même que l'écran soit l'ancien (v2336) ou celui de ui_announce_chat.luau.
-- Maquette : StealAShop-Art/Captures/2026-12-13_UI019_annonce/planche_annonce_grande.png (simulation de cette mise en page).
--
--   1. DRY_RUN = true par défaut : vérifie, mesure (TextService) et liste ce qui changerait, sans rien toucher.
--   2. Garde : Edit seulement ; place DEV ou LAB (jamais PROD ni TEST).
--   3. Avant tout changement : copie de UI_AnnounceChat dans ServerStorage/MapBackups/<date>_UI_annonce_grande (suffixe _b2, _b3… si elle existe).
--   4. Aucun nom lu par le code ne change : Root, Root.Line, AvatarRing, Avatar, TextCol, AuthorLabel, MessageLabel (le code les trouve
--      à toute profondeur, Contract/Find). Aucun script posé.
--
-- Comment c'est agrandi (sans code, et jusqu'à ×4,4 avec un petit code) :
--   - Tailles de base (UIScale = 1, pensées pour 667 × 317) : nom 18 px, message 22 px, avatar 60 px (image 46 dans un cercle),
--     Root 620 px de large (avant : 0,8 de l'écran, 640 au plus ; nom 12, message 14, cercle 40).
--   - Root reçoit un UIScale « FitScale » (Scale 1). Si le code y écrit Scale = clamp(min(W / 667, H / 317), 0,8 ; 2,8)
--     (W, H = taille de l'écran), tout (textes, avatar, contours, bande) grandit d'un bloc : 844 × 390 → 1,23 ; 1920 × 1022 → 2,8,
--     soit message 62 px, nom 50 px, avatar 168 px = environ ×4,4 de l'ancien. Rien ne déborde à aucune taille : 620 × s ≤ 0,93 de la largeur
--     et la hauteur de la pile grandit comme l'écran. Sans ce code, la taille reste celle de 667 × 317 (environ ×1,6).
--   - Line n'a plus de UIListLayout : il passe dans un nouveau cadre Content (ring + TextCol côte à côte, centrés), pour que Band
--     (le voile) reste derrière sans prendre de place dans la ligne. Band = cadre noir plein-ligne (Size 1 × 1) avec le UIGradient cloné de
--     UI_HUD.NightCountdown.Band (transparence 1, 0,65 de 0,3 à 0,79, 1) ; les lignes se touchent (Padding 0), donc un seul voile continu.
--   - Le fondu du code (dropLine) joue BackgroundTransparency des Frame (Band comprise) et la Transparency des UIStroke : le voile s'efface
--     avec la ligne, tant que L-880 (l880On) est allumé.
--   - Message : au plus 2 lignes puis « … » (TextTruncate AtEnd), largeur max 520 px (Content 620 − 2 × 14 de marge − 60 − 12).

local DRY_RUN = true -- true : vérifie et liste seulement. Passer à false pour poser vraiment.

local PLACES = { [131580149465482] = "DEV", [97573431489081] = "LAB" }
local PLACE_PROD, PLACE_TEST = 121215476173365, 94785952318518

-- valeurs de base (px à UIScale = 1)
local ROOT_W, ROOT_MAX = 620, 700
local RING, IMG, RING_STROKE = 60, 46, 3
local GAP, PADX, PADY, COLGAP = 12, 14, 6, 2
local AUTH_PX, MSG_PX = 18, 22
local MSG_MAX_LINES = 2
local TEXT_MAX = ROOT_W - 2 * PADX - RING - GAP -- 520
local TOP_PX = 4 -- sous la barre Roblox (ScreenInsets = CoreUISafeInsets)
local FIT_MIN, FIT_MAX = 0.8, 2.8
local FIT_W, FIT_H = 667, 317

local RS = game:GetService("RunService")
local SS = game:GetService("ServerStorage")
local SG = game:GetService("StarterGui")
local TS = game:GetService("TextService")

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
if game.PlaceId == PLACE_PROD or game.PlaceId == PLACE_TEST or not PLACES[game.PlaceId] then
	return stop("place " .. tostring(game.PlaceId) .. " refusée (seulement le DEV ou le LAB).")
end
say("Place " .. PLACES[game.PlaceId] .. " (Edit).")

local gui = SG:FindFirstChild("UI_AnnounceChat")
if not gui or not gui:IsA("ScreenGui") then
	return stop("StarterGui.UI_AnnounceChat introuvable.")
end
for _, d in gui:GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		return stop("UI_AnnounceChat contient un script (" .. d:GetFullName() .. ") : aucun script dans l'UI.")
	end
end
local root = gui:FindFirstChild("Root")
local line = root and root:FindFirstChild("Line")
local ring = line and line:FindFirstChild("AvatarRing", true)
local avatar = ring and ring:FindFirstChild("Avatar")
local col = line and line:FindFirstChild("TextCol", true)
local author = col and col:FindFirstChild("AuthorLabel")
local message = col and col:FindFirstChild("MessageLabel")
local hudBand = SG:FindFirstChild("UI_HUD") and SG.UI_HUD:FindFirstChild("NightCountdown") and SG.UI_HUD.NightCountdown:FindFirstChild("Band")
local srcGrad = hudBand and hudBand:FindFirstChildOfClass("UIGradient")
local manque = {}
for _, p in { { "Root", root }, { "Root/Line", line }, { "AvatarRing", ring }, { "Avatar", avatar }, { "TextCol", col }, { "AuthorLabel", author }, { "MessageLabel", message }, { "UI_HUD/NightCountdown/Band/UIGradient", srcGrad } } do
	if p[2] == nil then
		table.insert(manque, p[1])
	end
end
if #manque > 0 then
	return stop("il manque : " .. table.concat(manque, ", ") .. ".")
end
if not (root:IsA("Frame") and line:IsA("Frame") and ring:IsA("Frame") and avatar:IsA("ImageLabel") and author:IsA("TextLabel") and message:IsA("TextLabel")) then
	return stop("un des éléments n'a pas la bonne classe (Root, Line, AvatarRing : Frame ; Avatar : ImageLabel ; AuthorLabel, MessageLabel : TextLabel).")
end

-- 1. Mesures avec la vraie police (rien n'est écrit) : combien de lignes pour un message de 60 signes, à 3 tailles d'écran.
local FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local function bounds(text, px, width)
	local p = Instance.new("GetTextBoundsParams")
	p.Text, p.Font, p.Size, p.Width = text, FONT, px, width
	local ok, v = pcall(function()
		return TS:GetTextBoundsAsync(p)
	end)
	return ok and v or nil
end
local ligne1 = bounds("Ag", MSG_PX, 1e4)
local LM = ligne1 and math.ceil(ligne1.Y) or math.ceil(MSG_PX * 1.22) -- hauteur d'une ligne de message
local aligne = bounds("Ag", AUTH_PX, 1e4)
local LA = aligne and math.ceil(aligne.Y) or math.ceil(AUTH_PX * 1.22)
say(("Hauteur de ligne : message %d px (police %d), nom %d px (police %d)%s"):format(LM, MSG_PX, LA, AUTH_PX, ligne1 and " [mesurée]" or " [estimée : TextService indisponible]"))
local TEST60 = "Double luck for everyone starts in 5 minutes. Get ready now!"
local worstInner = math.max(RING, LA + COLGAP + MSG_MAX_LINES * LM)
local worstLine = worstInner + 2 * PADY
local nb = bounds(TEST60, MSG_PX, TEXT_MAX)
local lignes = nb and math.round(nb.Y / LM) or 0
say(("Message de %d signes à %d px sur %d px de large : %s ligne(s) (%s)"):format(#TEST60, MSG_PX, TEXT_MAX, nb and tostring(lignes) or "?", lignes >= 1 and lignes <= 2 and "OK, 2 au plus" or "À REVOIR"))
for _, t in { { 844, 390 }, { 667, 317 }, { 1920, 1022 } } do
	local W, H = t[1], t[2]
	local s = math.clamp(math.min(W / FIT_W, H / FIT_H), FIT_MIN, FIT_MAX)
	local bas3 = 36 + TOP_PX + 3 * worstLine * s
	say(("  %d × %d : FitScale %.2f → message %.0f px, nom %.0f px, avatar %.0f px ; Root %.0f px de large (écran %d) ; 3 annonces de 2 lignes : bas à %.0f px sur %d %s"):format(
		W, H, s, MSG_PX * s, AUTH_PX * s, RING * s, ROOT_W * s, W, bas3, H, (bas3 <= H and ROOT_W * s <= W) and "[tient]" or "[DÉPASSE]"))
end
local stack4 = 36 + TOP_PX + 4 * worstLine
say(("À 667 × 317 : 3 lignes tiennent (bas à %d), 4 non (%d) : proposer ChatMaxLines = 3 à Cantin."):format(36 + TOP_PX + 3 * worstLine, stack4))

say("Root : 620 px de large, AutomaticSize Y, UIScale FitScale (1), UIListLayout sans espace entre les lignes")
say("Line : sans UIListLayout ; nouveau Content (ring + TextCol), nouveau Band (voile, dégradé cloné de NightCountdown.Band)")
say(("AvatarRing %d px (liseré %d), Avatar %d px rond ; AuthorLabel %d px ; MessageLabel %d px, %d lignes puis « … »"):format(RING, RING_STROKE, IMG, AUTH_PX, MSG_PX, MSG_MAX_LINES))
if DRY_RUN then
	say("DRY_RUN : rien n'a été touché.")
	return table.concat(out, "\n")
end

-- 2. Sauvegarde (rien n'est changé avant d'être copié)
local mb = SS:FindFirstChild("MapBackups")
if not mb then
	mb = Instance.new("Folder")
	mb.Name = "MapBackups"
	mb.Parent = SS
end
local base = os.date("%Y-%m-%d") .. "_UI_annonce_grande"
local nomSauvegarde, k = base, 1
while mb:FindFirstChild(nomSauvegarde) do
	k += 1
	nomSauvegarde = base .. "_b" .. k
end
local dossier = Instance.new("Folder")
dossier.Name = nomSauvegarde
dossier.Parent = mb
gui:Clone().Parent = dossier
say("Sauvegarde : ServerStorage/MapBackups/" .. nomSauvegarde .. "/UI_AnnounceChat")

-- 3. Pose
local function enfant(parent, classe, nom)
	local c = parent:FindFirstChild(nom)
	if c and c.ClassName ~= classe then
		c:Destroy()
		c = nil
	end
	if not c then
		c = Instance.new(classe)
		c.Name = nom
		c.Parent = parent
	end
	return c
end

-- Root
root.AnchorPoint = Vector2.new(0.5, 0)
root.Position = UDim2.new(0.5, 0, 0, TOP_PX)
root.Size = UDim2.fromOffset(ROOT_W, 0)
root.AutomaticSize = Enum.AutomaticSize.Y
root.BackgroundTransparency = 1
local rc = root:FindFirstChildOfClass("UISizeConstraint") or Instance.new("UISizeConstraint")
rc.MinSize = Vector2.new(0, 0)
rc.MaxSize = Vector2.new(ROOT_MAX, math.huge)
rc.Parent = root
local fit = enfant(root, "UIScale", "FitScale")
fit.Scale = 1 -- le code d'Ironix peut l'écrire (voir la liaison) ; sinon la taille de 667 × 317 reste
local rl = root:FindFirstChildOfClass("UIListLayout") or Instance.new("UIListLayout")
rl.FillDirection = Enum.FillDirection.Vertical
rl.HorizontalAlignment = Enum.HorizontalAlignment.Center
rl.SortOrder = Enum.SortOrder.LayoutOrder
rl.Padding = UDim.new(0, 0)
rl.Parent = root

-- Line : sans liste, hauteur automatique ; Content porte la liste horizontale
line.Size = UDim2.new(1, 0, 0, 0)
line.AutomaticSize = Enum.AutomaticSize.Y
line.BackgroundTransparency = 1
local content = enfant(line, "Frame", "Content")
content.BackgroundTransparency = 1
content.AnchorPoint = Vector2.new(0.5, 0)
content.Position = UDim2.fromScale(0.5, 0)
content.Size = UDim2.fromOffset(0, 0)
content.AutomaticSize = Enum.AutomaticSize.XY
content.ZIndex = 2
local cp = enfant(content, "UIPadding", "UIPadding")
cp.PaddingTop, cp.PaddingBottom = UDim.new(0, PADY), UDim.new(0, PADY)
cp.PaddingLeft, cp.PaddingRight = UDim.new(0, PADX), UDim.new(0, PADX)
local ll = line:FindFirstChildOfClass("UIListLayout") -- l'ancienne liste de Line passe dans Content
if ll then
	ll.Parent = content
else
	ll = enfant(content, "UIListLayout", "UIListLayout")
end
ll.FillDirection = Enum.FillDirection.Horizontal
ll.HorizontalAlignment = Enum.HorizontalAlignment.Center
ll.VerticalAlignment = Enum.VerticalAlignment.Center
ll.SortOrder = Enum.SortOrder.LayoutOrder
ll.Padding = UDim.new(0, GAP)
ring.Parent = content
col.Parent = content
ring.LayoutOrder, col.LayoutOrder = 1, 2

-- Band : le voile, derrière (ZIndex 0), sans place dans la ligne (Line n'a plus de liste)
local old = line:FindFirstChild("Band")
if old then
	old:Destroy()
end
local band = Instance.new("Frame")
band.Name = "Band"
band.AnchorPoint = Vector2.new(0.5, 0.5)
band.Position = UDim2.fromScale(0.5, 0.5)
band.Size = UDim2.fromScale(1, 1) -- uniquement en Scale : ne compte pas dans AutomaticSize de Line
band.BackgroundColor3 = Color3.new(0, 0, 0)
band.BackgroundTransparency = 0
band.BorderSizePixel = 0
band.ZIndex = 0
band.Active = false
srcGrad:Clone().Parent = band
band.Parent = line

-- Avatar
ring.Size = UDim2.fromOffset(RING, RING)
ring.BorderSizePixel = 0
local rs = ring:FindFirstChildOfClass("UIStroke")
if rs then
	rs.Thickness = RING_STROKE
	rs.StrokeSizingMode = Enum.StrokeSizingMode.FixedSize
end
local rcn = enfant(ring, "UICorner", "UICorner")
rcn.CornerRadius = UDim.new(0.5, 0)
avatar.AnchorPoint = Vector2.new(0.5, 0.5)
avatar.Position = UDim2.fromScale(0.5, 0.5)
avatar.Size = UDim2.fromOffset(IMG, IMG)
avatar.ScaleType = Enum.ScaleType.Fit
avatar.BackgroundTransparency = 1
local acn = enfant(avatar, "UICorner", "UICorner") -- tête ronde dans le cercle (ses coins carrés dépasseraient)
acn.CornerRadius = UDim.new(0.5, 0)

-- Textes
col.BackgroundTransparency = 1
col.AutomaticSize = Enum.AutomaticSize.XY
col.Size = UDim2.fromOffset(0, 0)
local cl = col:FindFirstChildOfClass("UIListLayout") or Instance.new("UIListLayout")
cl.FillDirection = Enum.FillDirection.Vertical
cl.HorizontalAlignment = Enum.HorizontalAlignment.Left
cl.SortOrder = Enum.SortOrder.LayoutOrder
cl.Padding = UDim.new(0, COLGAP)
cl.Parent = col
local colPad = col:FindFirstChildOfClass("UIPadding")
if colPad then
	colPad.PaddingLeft, colPad.PaddingRight = UDim.new(0, 2), UDim.new(0, 2)
end
local function texte(label, px, lignes, largeurMax, hauteurLigne)
	label.TextScaled = false
	label.TextSize = px
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.Size = UDim2.fromOffset(0, 0)
	label.BackgroundTransparency = 1
	local c = label:FindFirstChildOfClass("UISizeConstraint") or Instance.new("UISizeConstraint")
	c.MinSize = Vector2.new(0, 0)
	c.MaxSize = Vector2.new(largeurMax, lignes * hauteurLigne)
	c.Parent = label
	local st = label:FindFirstChildOfClass("UIStroke")
	if st then
		st.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		st.Thickness = 0.09
	end
end
texte(author, AUTH_PX, 1, 300, LA)
texte(message, MSG_PX, MSG_MAX_LINES, TEXT_MAX, LM)
author.LayoutOrder, message.LayoutOrder = 1, 2

say("Fait. Lancer le ContractChecker (aucune ligne rouge), puis captures sur la copie _PHONE_CLAUDE (1, 2 puis 3 annonces) à 844 × 332, 667 × 317, 1024 × 710, 1366 × 710, 1920 × 1022, avec FitScale à 1 puis à la valeur de la formule ; save_place ; journal de Studio.")
return table.concat(out, "\n")

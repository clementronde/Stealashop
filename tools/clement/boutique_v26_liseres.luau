--!nonstrict
-- boutique_v26_liseres.luau (15/12 soir, retours de Clément sur la boutique v26 du DEV).
--   v1 : « Il manque le contour interne blanc des boutons » (données v12, posé en v2623).
--   v2 : « contour blanc vers le bas », « Pas de cadeau pour luck server » (données v13, figma2roblox/f2r_boutique_v13.py).
--   v3 : validé, avec « moins d'opacité le contour blanc, mais fine » : côté fort à 0,40 de transparence au lieu de 0,10
--        (données v14, figma2roblox/f2r_boutique_v14.py). Repasse sans souci sur un écran déjà traité par la v1 ou la v2.
--
-- Pose SUR PLACE, dans l'écran déjà posé, ce que donnent les données v14, sans détruire l'écran :
--   1. Liseré blanc intérieur (Face > Rim > UIStroke > UIGradient) de chaque BuyButton* et GiftButton* : fort en BAS, effacé vers
--      le haut (UIGradient.Rotation -90 au lieu de 90, mêmes arrêts), transparence 0,4 / 0,4 / 1 aux arrêts 0 / 0,55 / 0,9.
--      Hors caisse : Thickness 0,05958 (la v1). Caisse (BuyRow > BuyButton1-3) : sens et transparence, épaisseur gardée.
--      La croix n'est pas touchée (Rim de la croix commune à toutes les fenêtres).
--   2. GiftButton « bouton-icône seul » des boosts (cadre rose + UI_Icon_Gift, sans Face) : reçoit un cadre Rim (premier enfant,
--      juste à l'intérieur du contour sombre, même liseré, ZIndex 1 ; l'icône passe à ZIndex 2), comme dans le script régénéré ;
--      un Rim déjà ajouté (v2) reçoit le sens et la transparence de la v3.
--   3. Server Luck : ses cartes sont des copies de BoostsSection > Grid > Template (modèle partagé avec les autres boosts du code).
--      Son GiftButton est caché dans les données (comme dans les 3 autres modèles de boost) et le code n'y touche jamais :
--      s'il est visible ici, il est caché. Le prix est déjà à la place d'une carte sans cadeau (rien à recentrer).
-- Rien d'autre n'est touché (contour noir, rebord, images, tailles, couleurs, noms, grilles). Modèles enveloppés par
-- boutique_v26_layouts (Template > Card > …) compris.
-- À LANCER par l'exécutant Studio, en Edit, dans le LAB ou le DEV (refusé dans le TEST et la PROD). DRY_RUN = true d'abord.
-- REJOUABLE : ce qui est déjà à la recette est compté « déjà fait ».

local DRY_RUN = true

local SCREENS = { "UI_RobuxShop_v2_F2R", "UI_RobuxShop_v2" }
local REFUSED_PLACES = { [121215476173365] = "PROD", [94785952318518] = "TEST" }
local THICK = 0.05958 -- 2,6 / 43,64 : liseré des BuyButton1-3 de la caisse, rapporté à la face (0,875 de la hauteur du bouton)
local ROT = -90 -- dégradé de bas en haut : fort en bas
local TRANSP = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.4), -- v3 : 0,1 -> 0,4 (« moins d'opacité, mais fine »)
	NumberSequenceKeypoint.new(0.55, 0.4),
	NumberSequenceKeypoint.new(0.9, 1),
	NumberSequenceKeypoint.new(1, 1),
})
-- Rim ajouté aux GiftButton roses des boosts : valeurs du script régénéré (f2r_ui_boutique_v9_code_pret.luau, v13 et v14)
local GIFT_RIM = {
	Position = UDim2.new(0.024996, 0, 0.024996, 0),
	Size = UDim2.new(0.950008, 0, 0.950008, 0),
	Corner = 0.0965,
	Thickness = 0.05488,
}

if REFUSED_PLACES[game.PlaceId] then
	error("boutique_v26_liseres.luau : place " .. REFUSED_PLACES[game.PlaceId] .. " refusée (LAB ou DEV seulement)")
end

local function log(message: string)
	print("[BoutiqueLiseres] " .. message)
end

local function sameSeq(a: NumberSequence, b: NumberSequence): boolean
	if #a.Keypoints ~= #b.Keypoints then
		return false
	end
	for i, k in a.Keypoints do
		local o = b.Keypoints[i]
		if math.abs(k.Time - o.Time) > 1e-3 or math.abs(k.Value - o.Value) > 1e-3 then
			return false
		end
	end
	return true
end

local function isRot(value: number): boolean
	return math.abs(((value - ROT) + 180) % 360 - 180) < 0.5 -- -90 et 270 se valent
end

local function isButton(name: string): boolean
	return string.match(name, "^BuyButton") ~= nil or string.match(name, "^GiftButton") ~= nil
end

local function insideBoosts(object: Instance): boolean
	local p = object.Parent
	while p do
		if p.Name == "BoostsSection" then
			return true
		end
		p = p.Parent
	end
	return false
end

local function newRim(button: GuiObject)
	local rim = Instance.new("Frame")
	rim.Name = "Rim"
	rim.BorderSizePixel = 0
	rim.BackgroundTransparency = 1
	rim.Position = GIFT_RIM.Position
	rim.Size = GIFT_RIM.Size
	rim.ZIndex = 1
	rim:SetAttribute("F2R", tostring(button:GetAttribute("F2R") or "") .. "r")
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(GIFT_RIM.Corner, 0)
	corner.Parent = rim
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromHex("#ffffff")
	stroke.Thickness = GIFT_RIM.Thickness
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
	stroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(Color3.fromHex("#ffffff"))
	grad.Rotation = ROT
	grad.Transparency = TRANSP
	grad.Parent = stroke
	stroke.Parent = rim
	rim.Parent = button
end

local StarterGui = game:GetService("StarterGui")
local n = { flipped = 0, rimSet = 0, crate = 0, done = 0, giftRim = 0, giftRimSet = 0, giftRimDone = 0, luckHidden = 0, luckDone = 0 }
local bad, other = {}, {}
for _, screenName in SCREENS do
	local screen = StarterGui:FindFirstChild(screenName)
	if not screen then
		log(screenName .. " absent : passé")
		continue
	end
	for _, object in screen:GetDescendants() do
		-- 1. Face > Rim des boutons Lip / Face
		local face = object.Parent
		local button = face and face.Parent
		if object.Name == "Rim" and face and face.Name == "Face" and button and isButton(button.Name) then
			local stroke = object:FindFirstChildOfClass("UIStroke")
			local grad = stroke and stroke:FindFirstChildOfClass("UIGradient")
			if not (stroke and grad) then
				table.insert(bad, object:GetFullName())
				continue
			end
			local crate = button.Parent ~= nil and button.Parent.Name == "BuyRow"
			local needRot = not isRot(grad.Rotation)
			local needThick = not crate and math.abs(stroke.Thickness - THICK) >= 1e-4
			local needRecipe = needThick or not sameSeq(grad.Transparency, TRANSP)
			if not needRot and not needRecipe then
				n.done += 1
				continue
			end
			n.rimSet += 1
			if needRot then
				n.flipped += 1
			end
			if crate then
				n.crate += 1
			end
			if not DRY_RUN then
				grad.Rotation = ROT
				if needThick then
					stroke.Thickness = THICK
				end
				grad.Transparency = TRANSP
			end
		-- 2. GiftButton sans Face : bouton-icône seul
		elseif string.match(object.Name, "^GiftButton") and object:IsA("GuiObject") and not object:FindFirstChild("Face") then
			local icon = object:FindFirstChild("UI_Icon_Gift")
			local rim = object:FindFirstChild("Rim")
			if rim then
				local stroke = rim:FindFirstChildOfClass("UIStroke")
				local grad = stroke and stroke:FindFirstChildOfClass("UIGradient")
				if not (stroke and grad) then
					table.insert(bad, rim:GetFullName())
				elseif isRot(grad.Rotation) and sameSeq(grad.Transparency, TRANSP) then
					n.giftRimDone += 1
				else
					n.giftRimSet += 1
					if not DRY_RUN then
						grad.Rotation = ROT
						grad.Transparency = TRANSP
					end
				end
			elseif icon and icon:IsA("GuiObject") and insideBoosts(object) then
				n.giftRim += 1
				if not DRY_RUN then
					newRim(object)
					if icon.ZIndex < 2 then
						icon.ZIndex = 2
					end
				end
			else
				table.insert(other, object:GetFullName()) -- autre construction : non touché
			end
		end
	end
	-- 3. Server Luck : cadeau caché du modèle Template de BoostsSection.Grid (enveloppé ou non)
	local boosts = screen:FindFirstChild("BoostsSection", true)
	local grid = boosts and boosts:FindFirstChild("Grid")
	local template = grid and grid:FindFirstChild("Template")
	local gift = template and template:FindFirstChild("GiftButton", true)
	if gift and gift:IsA("GuiObject") then
		if gift.Visible then
			n.luckHidden += 1
			if not DRY_RUN then
				gift.Visible = false
			end
		else
			n.luckDone += 1
		end
	else
		log(screenName .. " : pas de BoostsSection.Grid.Template.GiftButton (rien à cacher)")
	end
end

local verb = if DRY_RUN then "DRY_RUN, ferait : " else "fait : "
log(verb .. n.rimSet .. " liseré(s) mis à la recette v3 (dont " .. n.crate .. " de la caisse ; " .. n.flipped
	.. " retourné(s) vers le bas), " .. n.done .. " déjà faits")
log(verb .. n.giftRim .. " Rim ajouté(s) aux GiftButton des boosts, " .. n.giftRimSet .. " remis à la recette v3, "
	.. n.giftRimDone .. " déjà faits"
	.. (if #other > 0 then " ; GiftButton d'une autre construction, non touchés : " .. table.concat(other, ", ") else ""))
log(verb .. n.luckHidden .. " cadeau(x) Server Luck caché(s), " .. n.luckDone .. " déjà caché(s)")
if #bad > 0 then
	log("Rim sans UIStroke/UIGradient : " .. table.concat(bad, ", "))
end

--!nocheck
-- tools/clement/ui_robuxshop_v7_telephone.luau — Chef UI (session de Clément), 12/12/2026.
-- Boutique Robux v7 (StarterGui/UI_RobuxShop_v2) lisible sur téléphone, SANS changer le design : aucune couleur, aucune
-- forme, aucun bouton, aucun nom. Seulement des tailles. À lancer en Edit, sans Play, dans le LAB d'abord puis dans le DEV.
--
-- Constat (DEV v2206, 11/12) : onglets à 32 px de haut (Tabs a un rapport 3,222 : la hauteur suit la largeur, 0,135 de la
-- fenêtre) et textes de 5 à 10 px sur téléphone (sous-titre de la caisse, perks, minuteur et noms de rareté de l'offre).
-- Les cartes grandissent avec la largeur de List ; sur 844 px, List ne fait que 625 px (1000 px sur PC).
--
-- Ce que fait MODE = "APPLIQUER" :
--   1. Root.Size 0,90 × 0,94 -> 0,95 × 0,97 (MaxSize 1240 × 674 gardé : sur 1366 × 710 et 1920 × 1022, rien ne bouge à
--      1 px près ; seule la taille 1024 × 710 grossit de 5 %). Les cartes et les textes gagnent 5,6 % sur téléphone.
--   2. Onglets : UISizeConstraint.MinSize.Y = 44 (rapport gardé sur PC : 52 px à 1366 × 710, inchangé) ; le cadre Tabs
--      passe de 0,62 à 0,68 de la hauteur de Root et l'écart entre onglets de 0,04 à 0,0365 (écart en px identique) pour
--      que 4 × 44 px + 3 écarts rentrent dans le cadre à 667 × 317.
--   3. Textes : tout TextLabel à TextScaled de l'écran reçoit un UITextSizeConstraint de MinTextSize 11 (créé si absent,
--      MaxTextSize gardé). Sur PC aucun texte n'est sous 11 : rien ne change. Deux plafonds à 9, car ils se toucheraient
--      sinon sur 667 px : le nom de rareté LEGENDARY (Crate/Odds/Odd_3/RarityLabel) et le perk « ×2 Cash 1h ».
--   4. Cases de texte trop basses ou trop étroites sur téléphone (agrandies, avec un MaxTextSize qui garde la taille
--      actuelle du texte sur PC) : Crate/Subtitle (0,30 × 0,052 -> 0,58 × 0,085, une ligne), Featured/Subtitle (0,292 ×
--      0,153 -> 0,36 × 0,20), Featured/Timer (0,2124 × 0,173 -> 0,32 × 0,20, collé à droite par AnchorPoint (1, 0) pour
--      que son bord droit ne bouge pas), Featured/Perks (hauteur 0,267 -> 0,31) et ses 3 libellés (plus près de l'icône
--      et plus larges), les 6 RarityLabel (hauteur 0,241 -> 0,27).
--   5. GiftButton : UISizeConstraint MinSize 44 × 44 (déjà plus grand partout, c'est une sécurité).
--   Déjà bon et laissé tel quel : BuyButton / Owned (MinSize 44 partout), CloseButton (44 × 44).
--
-- Ce que le script ne fait pas : aucun nom, aucune couleur, aucune image, aucun Visible, aucune position de bouton,
-- aucun script laissé dans l'UI. RobuxShopController (fitGrid, fitContent) n'est pas touché.
--
-- MODE = "RESTAURER" : remet l'écran tel qu'il était (copie de la sauvegarde).
-- MODE = "MESURER" : ne change rien ; mesure aux 5 tailles (844 × 332, 667 × 317, 1024 × 710, 1366 × 710, 1920 × 1022) dans
--   une copie temporaire `_MESURE_CLAUDE` (détruite à la fin) : hauteur des onglets, croix, boutons d'achat, cadeau, et
--   taille de police de chaque texte (calculée comme TextScaled, par TextService, bornes du UITextSizeConstraint comprises).
--   MESURER_SOURCE = "SAUVEGARDE" mesure la copie d'avant (chiffres « avant »), "ECRAN" l'écran actuel (chiffres « après »).
--   Si les tailles reviennent à 0 (mise en page non calculée en Edit), refaire la mesure sur une copie `_PHONE_CLAUDE`.
--
-- Sauvegarde unique, jamais écrasée : ServerStorage/MapBackups/2026-12-12_UI_RobuxShop_avant_telephone/UI_RobuxShop_v2.

local DRY_RUN = true
local MODE = "APPLIQUER" -- "APPLIQUER" | "RESTAURER" | "MESURER"
local MESURER_SOURCE = "ECRAN" -- "ECRAN" | "SAUVEGARDE"

local SCREEN = "UI_RobuxShop_v2"
local BACKUP_NAME = "2026-12-12_UI_RobuxShop_avant_telephone"

-- Valeurs
local ROOT_SIZE = UDim2.fromScale(0.95, 0.97) -- avant 0,90 × 0,94
local TABS_HEIGHT_SCALE = 0.68 -- avant 0,62
local TABS_PADDING = UDim.new(0.0365, 0) -- avant 0,04 (0,04 × 0,62 = 0,0365 × 0,68 : même écart en px sur PC)
local TAB_MIN_HEIGHT = 44
local TEXT_FLOOR = 11
local TEXT_FLOOR_EXCEPTIONS = { -- chemin sous List.Content -> plancher
	["Crate/Odds/Odd_3/RarityLabel"] = 9,
	["Featured/Perks/Perk1/Label"] = 9,
}
-- MaxTextSize = taille actuelle du texte sur PC (1920 × 1022), pour que la case agrandie ne grossisse pas le texte sur PC.
local TEXT_CAPS = {
	["Crate/Subtitle"] = 11,
	["Featured/Subtitle"] = 18,
	["Featured/Timer/Label"] = 18,
	["Featured/Perks/Perk1/Label"] = 16,
	["Featured/Perks/Perk2/Label"] = 19,
	["Featured/Perks/Perk3/Label"] = 18,
	["Crate/Odds/Odd_1/RarityLabel"] = 20,
	["Crate/Odds/Odd_2/RarityLabel"] = 20,
	["Crate/Odds/Odd_3/RarityLabel"] = 17,
	["Crate/Odds/Odd_4/RarityLabel"] = 20,
	["Crate/Odds/Odd_5/RarityLabel"] = 20,
	["Crate/Odds/Odd_6/RarityLabel"] = 20,
}

local SG = game:GetService("StarterGui")
local SS = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")
local TextService = game:GetService("TextService")

local lines = {}
local changed = 0
local function log(s)
	table.insert(lines, s)
end

local function short(inst)
	return (string.gsub(inst:GetFullName(), "^StarterGui%.", ""))
end

local function fmt(v)
	if typeof(v) == "number" then
		return string.format("%.4g", v)
	elseif typeof(v) == "UDim2" then
		return string.format("{%.4g, %d, %.4g, %d}", v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset)
	elseif typeof(v) == "UDim" then
		return string.format("{%.4g, %d}", v.Scale, v.Offset)
	elseif typeof(v) == "Vector2" then
		return string.format("(%.4g, %.4g)", v.X, v.Y)
	end
	return tostring(v)
end

-- Pose une propriété (ou la simule) et note « chemin.Propriété : avant -> après » ; rien si déjà bonne.
local function setProp(inst, prop, value)
	local old = inst[prop]
	if old == value then
		return
	end
	changed += 1
	log(string.format("  %s.%s : %s -> %s", short(inst), prop, fmt(old), fmt(value)))
	if not DRY_RUN then
		inst[prop] = value
	end
end

local function at(root, path)
	local cur = root
	for part in string.gmatch(path, "[^/]+") do
		cur = cur and cur:FindFirstChild(part)
	end
	return cur
end

local function backupFolder(create)
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then
		if not create then
			return nil
		end
		mb = Instance.new("Folder")
		mb.Name = "MapBackups"
		mb.Parent = SS
	end
	local f = mb:FindFirstChild(BACKUP_NAME)
	if not f and create then
		f = Instance.new("Folder")
		f.Name = BACKUP_NAME
		f.Parent = mb
	end
	return f
end

---------------------------------------------------------------------------------------------------------
-- RESTAURER
---------------------------------------------------------------------------------------------------------
local function restaurer()
	local f = backupFolder(false)
	local saved = f and f:FindFirstChild(SCREEN)
	if not saved then
		error("Pas de sauvegarde " .. BACKUP_NAME .. " : rien à restaurer.")
	end
	log("  " .. SCREEN .. " : sera remplacé par la copie de la sauvegarde (" .. #saved:GetDescendants() .. " objets)")
	changed += 1
	if not DRY_RUN then
		local cur = SG:FindFirstChild(SCREEN)
		if cur then
			cur:Destroy()
		end
		local copy = saved:Clone()
		copy.Parent = SG
	end
end

---------------------------------------------------------------------------------------------------------
-- APPLIQUER
---------------------------------------------------------------------------------------------------------
local function ensureConstraint(parent, className, setter, label)
	local c = parent:FindFirstChildOfClass(className)
	if c then
		return c
	end
	changed += 1
	log(string.format("  %s : + %s%s", short(parent), className, label and (" (" .. label .. ")") or ""))
	if DRY_RUN then
		return nil
	end
	c = Instance.new(className)
	setter(c)
	c.Parent = parent
	return c
end

local function appliquer(gui)
	local root = gui:FindFirstChild("Root")
	local tabs = root and root:FindFirstChild("Tabs")
	local content = root and at(root, "Window/List/Content")
	if not (root and tabs and content) then
		error("Root, Root.Tabs ou Window.List.Content introuvable : mauvais écran ?")
	end

	-- 1. Fenêtre
	log("1. Fenêtre")
	local rsc = root:FindFirstChildOfClass("UISizeConstraint")
	log("  Root.UISizeConstraint.MaxSize gardé : " .. (rsc and fmt(rsc.MaxSize) or "absent"))
	setProp(root, "Size", ROOT_SIZE)

	-- 2. Onglets
	log("2. Onglets (44 px au moins)")
	setProp(tabs, "Size", UDim2.new(tabs.Size.X.Scale, tabs.Size.X.Offset, TABS_HEIGHT_SCALE, tabs.Size.Y.Offset))
	local lay = tabs:FindFirstChildOfClass("UIListLayout")
	if lay then
		setProp(lay, "Padding", TABS_PADDING)
	end
	for _, name in { "OffersTab", "GamepassesTab", "CashTab", "BoostsTab" } do
		local tab = tabs:FindFirstChild(name)
		if tab then
			local sc = ensureConstraint(tab, "UISizeConstraint", function(c)
				c.MinSize = Vector2.new(0, TAB_MIN_HEIGHT)
			end, "MinSize 0 × 44")
			if sc then
				setProp(sc, "MinSize", Vector2.new(sc.MinSize.X, math.max(sc.MinSize.Y, TAB_MIN_HEIGHT)))
			end
		else
			log("  " .. name .. " introuvable")
		end
	end

	-- 3. Boutons cadeau (sécurité)
	log("3. Boutons cadeau (44 × 44 au moins)")
	local gifts = 0
	for _, d in gui:GetDescendants() do
		if d:IsA("ImageButton") and d.Name == "GiftButton" then
			gifts += 1
			local sc = ensureConstraint(d, "UISizeConstraint", function(c)
				c.MinSize = Vector2.new(TAB_MIN_HEIGHT, TAB_MIN_HEIGHT)
			end, "MinSize 44 × 44")
			if sc then
				setProp(sc, "MinSize", Vector2.new(math.max(sc.MinSize.X, 44), math.max(sc.MinSize.Y, 44)))
			end
		end
	end
	log("  " .. gifts .. " GiftButton examinés")

	-- 4. Cases de texte agrandies (noms sous List.Content)
	log("4. Cases de texte de l'offre (Crate et Featured)")
	local function resize(path, size, position, anchor)
		local o = at(content, path)
		if not o then
			log("  " .. path .. " introuvable (ignoré)")
			return
		end
		if size then
			setProp(o, "Size", size)
		end
		if anchor then
			setProp(o, "AnchorPoint", anchor)
		end
		if position then
			setProp(o, "Position", position)
		end
	end
	resize("Crate/Subtitle", UDim2.fromScale(0.58, 0.085))
	resize("Featured/Subtitle", UDim2.fromScale(0.36, 0.2))
	resize("Featured/Timer", UDim2.fromScale(0.32, 0.2), UDim2.fromScale(0.9624, 0.0933), Vector2.new(1, 0))
	resize("Featured/Perks", UDim2.fromScale(0.372, 0.31))
	-- libellés des perks : plus près de l'icône, plus larges ; Y gardé
	for perk, geo in { Perk1 = { 0.25, 0.73 }, Perk2 = { 0.28, 0.70 }, Perk3 = { 0.37, 0.62 } } do
		local lbl = at(content, "Featured/Perks/" .. perk .. "/Label")
		if lbl then
			setProp(lbl, "Position", UDim2.new(geo[1], 0, lbl.Position.Y.Scale, lbl.Position.Y.Offset))
			setProp(lbl, "Size", UDim2.new(geo[2], 0, lbl.Size.Y.Scale, lbl.Size.Y.Offset))
		else
			log("  Featured/Perks/" .. perk .. "/Label introuvable (ignoré)")
		end
	end
	for i = 1, 6 do
		local lbl = at(content, "Crate/Odds/Odd_" .. i .. "/RarityLabel")
		if lbl then
			setProp(lbl, "Size", UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0.27, 0))
		else
			log("  Crate/Odds/Odd_" .. i .. "/RarityLabel introuvable (ignoré)")
		end
	end

	-- 5. Plancher de texte : tout TextLabel à TextScaled, plafonds sur PC pour les cases agrandies
	log("5. Plancher de texte (MinTextSize " .. TEXT_FLOOR .. ")")
	local labels, raised, created, capped = 0, 0, 0, 0
	for _, d in gui:GetDescendants() do
		if d:IsA("TextLabel") and d.TextScaled then
			labels += 1
			local rel
			if d:IsDescendantOf(content) then
				rel = string.sub(d:GetFullName(), #content:GetFullName() + 2)
				rel = string.gsub(rel, "Preview_%d+", "Preview_N")
			end
			local floor = (rel and TEXT_FLOOR_EXCEPTIONS[rel]) or TEXT_FLOOR
			local cap = rel and TEXT_CAPS[rel]
			local c = d:FindFirstChildOfClass("UITextSizeConstraint")
			if not c then
				created += 1
				changed += 1
				if not DRY_RUN then
					c = Instance.new("UITextSizeConstraint")
					c.MinTextSize = floor
					c.MaxTextSize = cap or 100
					c.Parent = d
				end
			else
				if c.MinTextSize < floor then
					raised += 1
					changed += 1
					if not DRY_RUN then
						c.MinTextSize = floor
					end
				end
			end
			if c and cap and c.MaxTextSize > cap then
				capped += 1
				changed += 1
				if not DRY_RUN then
					c.MaxTextSize = cap
				end
			end
			if rel and (TEXT_FLOOR_EXCEPTIONS[rel] or TEXT_CAPS[rel]) then
				log(string.format("  %s : plancher %d, plafond %s", rel, floor, tostring(cap)))
			end
		end
	end
	log(string.format("  %d TextLabel à TextScaled : %d contraintes créées, %d planchers relevés, %d plafonds posés", labels, created, raised, capped))
end

---------------------------------------------------------------------------------------------------------
-- MESURER
---------------------------------------------------------------------------------------------------------
local VIEWS = { { 844, 332 }, { 667, 317 }, { 1024, 710 }, { 1366, 710 }, { 1920, 1022 } }

local function shown(obj, stop)
	local cur = obj
	while cur and cur ~= stop do
		if cur:IsA("GuiObject") and not cur.Visible then
			return false
		end
		if cur.Name == "Template" then
			return false
		end
		local n = tonumber(string.match(cur.Name, "^Preview_(%d+)$"))
		if n and n ~= 1 then
			return false
		end
		cur = cur.Parent
	end
	return true
end

local function scaledSize(label, w, h)
	local params = Instance.new("GetTextBoundsParams")
	params.Text = label.Text
	params.Font = label.FontFace
	params.RichText = label.RichText
	params.Width = math.max(1, w)
	local lo, hi, best = 1, 100, 0
	while lo <= hi do
		local mid = (lo + hi) // 2
		params.Size = mid
		local ok, b = pcall(function()
			return TextService:GetTextBoundsAsync(params)
		end)
		if ok and b.Y <= h + 0.5 and b.X <= w + 0.5 then
			best = mid
			lo = mid + 1
		else
			hi = mid - 1
		end
	end
	local c = label:FindFirstChildOfClass("UITextSizeConstraint")
	local mn = c and c.MinTextSize or 1
	local mx = c and c.MaxTextSize or 100
	return math.clamp(math.max(best, 1), mn, mx)
end

local function mesurer()
	local src
	if MESURER_SOURCE == "SAUVEGARDE" then
		local f = backupFolder(false)
		src = f and f:FindFirstChild(SCREEN)
	else
		src = SG:FindFirstChild(SCREEN)
	end
	if not (src and src:FindFirstChild("Root")) then
		error("Écran à mesurer introuvable (" .. MESURER_SOURCE .. ")")
	end
	log("Mesures de " .. MESURER_SOURCE .. " (copie temporaire _MESURE_CLAUDE)")
	local holder = Instance.new("ScreenGui")
	holder.Name = "_MESURE_CLAUDE"
	holder.IgnoreGuiInset = true
	holder.ResetOnSpawn = false
	holder.Parent = SG
	local ok, err = pcall(function()
		for _, v in VIEWS do
			local W, H = v[1], v[2]
			local cadre = Instance.new("Frame")
			cadre.Name = "Cadre"
			cadre.BackgroundTransparency = 1
			cadre.Size = UDim2.fromOffset(W, H)
			cadre.Parent = holder
			local copy = src.Root:Clone()
			copy.Parent = cadre
			task.wait(0.3)
			local rootSize = copy.AbsoluteSize
			local minTab, minClose, minBuy, minGift = math.huge, math.huge, math.huge, math.huge
			local minText, bad = math.huge, {}
			for _, d in copy:GetDescendants() do
				if d:IsA("GuiObject") and d.AbsoluteSize.X > 0 and shown(d, copy) then
					if d:IsA("GuiButton") then
						if string.match(d.Name, "Tab$") then
							minTab = math.min(minTab, d.AbsoluteSize.Y)
						elseif d.Name == "CloseButton" then
							minClose = math.min(minClose, d.AbsoluteSize.Y)
						elseif string.match(d.Name, "^BuyButton") then
							minBuy = math.min(minBuy, d.AbsoluteSize.Y)
						elseif d.Name == "GiftButton" then
							minGift = math.min(minGift, d.AbsoluteSize.Y)
						end
					elseif d:IsA("TextLabel") and d.TextScaled and d.Text ~= "" and d.Name ~= "LabelShadow" and d.Name ~= "Shadow" then
						local s = scaledSize(d, d.AbsoluteSize.X, d.AbsoluteSize.Y)
						minText = math.min(minText, s)
						if s < TEXT_FLOOR then
							table.insert(bad, string.format("%s=%d (%.0fx%.0f)", d:GetFullName():gsub("^.*Cadre%.Root%.", ""), s, d.AbsoluteSize.X, d.AbsoluteSize.Y))
						end
					end
				end
			end
			log(string.format(
				"%d x %d : Root %.0fx%.0f | onglet min %.1f | croix %.1f | achat min %.1f | cadeau min %.1f | texte min %s | %d texte(s) < %d",
				W, H, rootSize.X, rootSize.Y, minTab, minClose, minBuy, minGift, tostring(minText), #bad, TEXT_FLOOR
			))
			for _, b in bad do
				log("    " .. b)
			end
			cadre:Destroy()
		end
	end)
	holder:Destroy()
	if not ok then
		error(err)
	end
end

---------------------------------------------------------------------------------------------------------
-- Lancement
---------------------------------------------------------------------------------------------------------
local rec = if (DRY_RUN or MODE == "MESURER") then nil else CHS:TryBeginRecording("UI : boutique Robux v7 sur téléphone (12/12)")
local ok, err = pcall(function()
	log(string.format("MODE %s, DRY_RUN %s, PlaceId %d", MODE, tostring(DRY_RUN), game.PlaceId))
	if MODE == "MESURER" then
		mesurer()
		return
	end
	if MODE == "RESTAURER" then
		restaurer()
		return
	end
	local gui = SG:FindFirstChild(SCREEN)
	if not gui then
		error(SCREEN .. " absent de StarterGui : mauvais endroit ?")
	end
	-- Sauvegarde d'abord, jamais écrasée.
	if DRY_RUN then
		local f = backupFolder(false)
		log("Sauvegarde : " .. ((f and f:FindFirstChild(SCREEN)) and "déjà là" or "serait créée") .. " (" .. BACKUP_NAME .. ")")
	else
		local f = backupFolder(true)
		if f:FindFirstChild(SCREEN) then
			log("Sauvegarde : déjà là (conservée telle quelle)")
		else
			gui:Clone().Parent = f
			log("Sauvegarde : " .. SCREEN .. " copié dans MapBackups/" .. BACKUP_NAME)
		end
	end
	appliquer(gui)
	-- Contrôle : aucun script dans l'UI.
	for _, d in gui:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			error("Script trouvé dans l'UI : " .. short(d))
		end
	end
end)
if rec then
	CHS:FinishRecording(rec, ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel)
end

print(table.concat(lines, "\n"))
if not ok then
	error(err)
end
return string.format("%s : %d changement(s)%s", MODE, changed, DRY_RUN and " (simulation, rien d'écrit)" or "")

-- Retouches d'UI de Clément, 11/12 (jeu en ligne depuis 16 h ; petites retouches, pas une refonte).
-- Écrans touchés : StarterGui.UI_RobuxShop_v2 et StarterGui.UI_Index_v3. Rien d'autre.
-- À lancer en Edit, dans le LAB d'abord, dans la barre de commande. Aucun script laissé dans l'UI, aucun nom changé,
-- aucune couleur validée touchée en dehors des 4 points.
--
--   1. Boutique Robux « trop grosse » : Root.Size 0,90 × 0,94 → 0,82 × 0,856 et UISizeConstraint.MaxSize
--      1360 × 740 → 1240 × 674 (tout × 0,911 : la fenêtre, les onglets et le décor sont en Scale de Root,
--      ils suivent d'un seul bloc ; le rapport de la fenêtre ne change pas).
--   2. Contours des prix en Robux trop épais : tout TextLabel dont le nom contient « Price » (Price, OldPrice,
--      RobuxPrice), dans UI_RobuxShop_v2 (cartes, Template, Preview_*, Featured, caisse), dont le UIStroke est en
--      ScaledSize : Thickness 0,16 (0,14 / 0,11 pour OldPrice) → 0,09 au plus (règle uistroke-scaledsize).
--   3. Onglets de la boutique : Root.Tabs.BackgroundTransparency 0,18 → 1 (le rectangle noir 0E1016 derrière
--      les 4 onglets disparaît ; les boutons d'onglet, leurs images et leurs textes ne bougent pas).
--   4. Index : l'onglet choisi (Selected, allumé par IndexController, Visible jamais touché) n'a plus son contour
--      blanc de 0,11 : il prend un anneau d'or (#FFD91C → #FFF1A9, les jaunes déjà validés du bouton Display),
--      Thickness 0,13, avec son dégradé. Valable pour Categories (Normal, Mutations, Limited) et pour les
--      7 onglets de MutationTabs, pour que tous les onglets de l'Index se lisent pareil.
--
-- DRY_RUN = true : rien ne change, le rapport dit ce qui changerait (valeurs avant → après).
-- MODE = "RESTAURER" : remet les deux écrans tels qu'ils étaient (copies de la sauvegarde) ; attention, cela efface
-- aussi toute autre retouche faite à ces deux écrans depuis la sauvegarde.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-11_UI_avant_retouches (créée une seule fois, jamais écrasée).

local DRY_RUN = true
local MODE = "APPLIQUER" -- "APPLIQUER" ou "RESTAURER"

local POINT_1_TAILLE_BOUTIQUE = true
local POINT_2_CONTOURS_PRIX = true
local POINT_3_FOND_ONGLETS_BOUTIQUE = true
local POINT_4_ONGLET_CHOISI_INDEX = true

-- Valeurs (avant → après)
local SHOP_ROOT_SIZE = UDim2.fromScale(0.82, 0.856) -- avant 0,90 × 0,94
local SHOP_MAX_SIZE = Vector2.new(1240, 674) -- avant 1360 × 740
local PRICE_STROKE_MAX = 0.09 -- ScaledSize ; avant 0,16 (Price), 0,14 et 0,11 (OldPrice)
local SELECTED_THICKNESS = 0.13 -- avant 0,1096 (blanc)
local GOLD_TOP = Color3.fromHex("#FFD91C")
local GOLD_BOTTOM = Color3.fromHex("#FFF1A9")

local CHS = game:GetService("ChangeHistoryService")
local SG = game:GetService("StarterGui")
local SS = game:GetService("ServerStorage")

local SCREENS = { "UI_RobuxShop_v2", "UI_Index_v3" }
local BACKUP_NAME = "2026-12-11_UI_avant_retouches"

local lines: { string } = {}
local changed = 0
local function log(s: string)
	table.insert(lines, s)
end

local function short(inst: Instance): string
	local full = inst:GetFullName()
	return (string.gsub(full, "^StarterGui%.", ""))
end

local function fmt(v: any): string
	if typeof(v) == "number" then
		return string.format("%.4g", v)
	end
	return tostring(v)
end

-- Pose une propriété (ou la simule) et note « chemin.Propriété : avant → après » ; rien si déjà bonne.
local function setProp(inst: Instance, prop: string, value: any)
	local old = (inst :: any)[prop]
	if old == value then
		return
	end
	changed += 1
	log(string.format("  %s.%s : %s -> %s", short(inst), prop, fmt(old), fmt(value)))
	if not DRY_RUN then
		(inst :: any)[prop] = value
	end
end

local function backupFolder(create: boolean): Folder?
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then
		if not create then
			return nil
		end
		mb = Instance.new("Folder")
		mb.Name = "MapBackups"
		mb.Parent = SS
	end
	local f = (mb :: Instance):FindFirstChild(BACKUP_NAME)
	if not f and create then
		f = Instance.new("Folder")
		f.Name = BACKUP_NAME
		f.Parent = mb
	end
	return f :: Folder?
end

---------------------------------------------------------------------------------------------------------
-- RESTAURER
---------------------------------------------------------------------------------------------------------
local function restaurer()
	local f = backupFolder(false)
	if not f then
		error("Pas de sauvegarde " .. BACKUP_NAME .. " : rien à restaurer.")
	end
	for _, name in SCREENS do
		local saved = f:FindFirstChild(name)
		if not saved then
			log("  " .. name .. " : absent de la sauvegarde, ignoré")
		else
			log("  " .. name .. " : sera remplacé par la copie de la sauvegarde")
			changed += 1
			if not DRY_RUN then
				local cur = SG:FindFirstChild(name)
				if cur then
					cur:Destroy()
				end
				local copy = saved:Clone()
				copy.Parent = SG
			end
		end
	end
end

---------------------------------------------------------------------------------------------------------
-- APPLIQUER
---------------------------------------------------------------------------------------------------------
local function simulationTailles(root: Frame, size: UISizeConstraint)
	local views = {
		{ 844, 332 },
		{ 667, 317 },
		{ 1024, 710 },
		{ 1366, 710 },
		{ 1920, 1022 },
	}
	log("  Simulation de la fenêtre (px, avant -> après) :")
	for _, v in views do
		local w, h = v[1], v[2]
		local bw = math.min(root.Size.X.Scale * w, size.MaxSize.X)
		local bh = math.min(root.Size.Y.Scale * h, size.MaxSize.Y)
		local aw = math.min(SHOP_ROOT_SIZE.X.Scale * w, SHOP_MAX_SIZE.X)
		local ah = math.min(SHOP_ROOT_SIZE.Y.Scale * h, SHOP_MAX_SIZE.Y)
		log(string.format("    %d x %d : %d x %d -> %d x %d", w, h, bw, bh, aw, ah))
	end
end

local function boutique(gui: ScreenGui)
	local root = gui:FindFirstChild("Root") :: Frame?
	if not root then
		log("  UI_RobuxShop_v2.Root introuvable")
		return
	end

	if POINT_1_TAILLE_BOUTIQUE then
		log("Point 1 : taille de la boutique")
		local size = root:FindFirstChildOfClass("UISizeConstraint")
		if size then
			simulationTailles(root, size)
			setProp(root, "Size", SHOP_ROOT_SIZE)
			setProp(size, "MaxSize", SHOP_MAX_SIZE)
		else
			log("  Root.UISizeConstraint introuvable, Size seule")
			setProp(root, "Size", SHOP_ROOT_SIZE)
		end
	end

	if POINT_2_CONTOURS_PRIX then
		log("Point 2 : contours des prix (ScaledSize, plafond " .. PRICE_STROKE_MAX .. ")")
		local n = 0
		for _, d in gui:GetDescendants() do
			if d:IsA("TextLabel") and string.find(d.Name, "Price", 1, true) then
				local st = d:FindFirstChildOfClass("UIStroke")
				if st and st.StrokeSizingMode == Enum.StrokeSizingMode.ScaledSize then
					n += 1
					if st.Thickness > PRICE_STROKE_MAX + 0.0005 then
						setProp(st, "Thickness", PRICE_STROKE_MAX)
					end
				end
			end
		end
		log("  " .. n .. " textes de prix examinés")
	end

	if POINT_3_FOND_ONGLETS_BOUTIQUE then
		log("Point 3 : fond noir derrière les onglets")
		local tabs = root:FindFirstChild("Tabs")
		if tabs and tabs:IsA("Frame") then
			setProp(tabs, "BackgroundTransparency", 1)
		else
			log("  Root.Tabs introuvable")
		end
	end
end

local function index(gui: ScreenGui)
	if not POINT_4_ONGLET_CHOISI_INDEX then
		return
	end
	log("Point 4 : onglet choisi de l'Index (anneau d'or à la place du blanc)")
	local root = gui:FindFirstChild("Root")
	if not root then
		log("  UI_Index_v3.Root introuvable")
		return
	end
	local n = 0
	for _, groupName in { "Categories", "MutationTabs" } do
		local group = root:FindFirstChild(groupName)
		if group then
			for _, btn in group:GetChildren() do
				if btn:IsA("TextButton") then
					local sel = btn:FindFirstChild("Selected")
					local st = if sel then sel:FindFirstChildOfClass("UIStroke") else nil
					if sel and st then
						n += 1
						setProp(st, "Color", GOLD_TOP)
						setProp(st, "Thickness", SELECTED_THICKNESS)
						local g = st:FindFirstChild("SelectedGold")
						if not g then
							changed += 1
							log("  " .. short(st) .. " : + UIGradient SelectedGold (#FFD91C -> #FFF1A9, rotation 90)")
							if not DRY_RUN then
								local ng = Instance.new("UIGradient")
								ng.Name = "SelectedGold"
								ng.Rotation = 90
								ng.Color = ColorSequence.new(GOLD_TOP, GOLD_BOTTOM)
								ng.Parent = st
							end
						end
					end
				end
			end
		end
	end
	log("  " .. n .. " onglets traités (Selected garde sa visibilité : c'est IndexController qui l'allume)")
end

---------------------------------------------------------------------------------------------------------
-- Lancement
---------------------------------------------------------------------------------------------------------
local rec = if DRY_RUN then nil else CHS:TryBeginRecording("UI : retouches boutique Robux et Index (11/12)")
local ok, err = pcall(function()
	log(string.format("MODE %s, DRY_RUN %s", MODE, tostring(DRY_RUN)))

	if MODE == "RESTAURER" then
		restaurer()
		return
	end

	local shop = SG:FindFirstChild("UI_RobuxShop_v2")
	local idx = SG:FindFirstChild("UI_Index_v3")
	if not (shop and idx) then
		error("UI_RobuxShop_v2 ou UI_Index_v3 absent de StarterGui : mauvais endroit ?")
	end

	-- Sauvegarde d'abord, jamais écrasée.
	if DRY_RUN then
		log("Sauvegarde : " .. (if backupFolder(false) then "déjà là" else "serait créée") .. " (" .. BACKUP_NAME .. ")")
	else
		local f = backupFolder(true) :: Folder
		for _, name in SCREENS do
			if not f:FindFirstChild(name) then
				local src = SG:FindFirstChild(name)
				if src then
					local c = src:Clone()
					c.Parent = f
					log("Sauvegarde : " .. name .. " copié")
				end
			else
				log("Sauvegarde : " .. name .. " déjà sauvegardé (conservé tel quel)")
			end
		end
	end

	boutique(shop :: ScreenGui)
	index(idx :: ScreenGui)
end)
if rec then
	CHS:FinishRecording(rec, if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel)
end

print(table.concat(lines, "\n"))
if not ok then
	error(err)
end
return string.format("%s : %d changement(s)%s", MODE, changed, if DRY_RUN then " (simulation, rien d'écrit)" else "")

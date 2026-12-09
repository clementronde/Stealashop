--!nonstrict
-- ui_index_noms_zones.luau (UI-011, L-683 réduite par Clément le 10/12 : « les noms de zone seulement »).
-- À lancer en Edit, dans le DEV ou le LAB (jamais le TEST), par l'exécutant Studio. NON LANCÉ au moment de l'écriture.
--
-- Dans UI_Index_v3, seuls les `Text` des noms de zone de la zone 2 et de la zone 3 changent : « LONDON », « TOYS »,
-- « LONDON · TOYS », « TOKYO », « ELECTRONICS », « TOKYO · ELECTRONICS » deviennent « PIRATE PORT » et « CHRISTMAS
-- VILLAGE » (Config/Zones.Theme sur origin/main, commit 88f82d0c, Cantin 09/12 : bandeau sans ville, comme la zone 1).
-- Rien d'autre : ni taille, ni carte, ni ZoneArt, ni police, ni couleur, ni nom d'élément.
--   - Zone 1 : déjà « MINI MART » / « KIOSK » / « MINI MART · KIOSK » (= Config.Stores) : le script n'y touche pas.
--   - Zones 4, 5, 6 : « LOS ANGELES / JEWELRY », « PARIS / GALLERY », « NEW YORK / BANK » = Config.City et Config.Theme
--     d'aujourd'hui (zone 4 pas encore portée) : le script n'y touche pas.
--   - SecretsSection : « SECRETS », pas une zone de Config : pas touché.
-- Le code (IndexController.paintCity) n'écrit ni ZoneTheme ni ZoneTitle, et n'écrit ZoneName que pour une zone avec ville
-- ou un ZoneName vide : ces textes sont donc en dur dans l'écran et il faut les changer ici.
--
-- SUBLINE : que mettre dans ZoneTheme (la petite ligne dorée sous le nom) pour les zones 2 et 3, qui n'ont qu'un Theme ?
--   "EMPTY"  (défaut) : texte vide, la ligne ne montre rien (seul le Text change).
--   "STORES" : les deux magasins de Config.Stores, comme le fait le code pour l'écran v4 (« PIRATE SHIP · TREASURE
--              SHIP ») ; plus long, à vérifier à la mesure sur téléphone.
--
-- DRY_RUN = true : rien n'est écrit, le bilan « avant → après » est seulement affiché.
-- Sauvegarde : ServerStorage/MapBackups/<date>_UI_index_noms_avant (copie de UI_Index_v3 ; gardée telle quelle si elle
-- existe déjà, pour ne pas écraser l'original à un 2e passage). Rejouable : un 2e passage ne trouve rien à changer.
-- Aucun script laissé dans l'UI.

local DRY_RUN = true
local SUBLINE = "EMPTY" -- "EMPTY" ou "STORES"

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local SCREEN = "UI_Index_v3"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

-- Garde : Edit seulement, DEV ou LAB seulement (jamais le TEST ni une autre place).
assert(RunService:IsEdit(), "ui_index_noms_zones : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui_index_noms_zones : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- Noms d'aujourd'hui : Config/Zones sur origin/main (commit 88f82d0c). Recopiés ici ; comparés au module de la place
-- s'il se lit (la copie de Studio peut être en retard : un écart est signalé, le script garde les valeurs d'origin/main).
local ZONES = {
	[2] = { Theme = "Pirate Port", Stores = { "Pirate Ship", "Treasure Ship" } },
	[3] = { Theme = "Christmas Village", Stores = { "Santa's Workshop", "North Pole Post" } },
}
do
	local ok, zonesModule = pcall(function()
		return require(ReplicatedStorage.Shared.Config.Zones)
	end)
	if ok and type(zonesModule) == "table" then
		for zone, wanted in ZONES do
			local info = zonesModule[zone]
			if info == nil or info.Theme ~= wanted.Theme then
				warn(
					`[UI-011] Config/Zones de la place : zone {zone} = {info and info.Theme or "absente"}, origin/main = {wanted.Theme}. Valeur d'origin/main gardée.`
				)
			end
		end
	else
		print("[UI-011] Config/Zones de la place illisible : valeurs d'origin/main utilisées.")
	end
end

local gui = StarterGui:FindFirstChild(SCREEN)
assert(gui and gui:IsA("ScreenGui"), `ui_index_noms_zones : {SCREEN} introuvable dans StarterGui.`)
local list = gui:FindFirstChild("List", true)
assert(list, "ui_index_noms_zones : List introuvable dans " .. SCREEN)

-- Les 3 éléments de nom de zone d'une section : ZoneArt.NameShade.ZoneName, ZoneArt.NameShade.ZoneTheme,
-- Content.ZoneBar.ZoneTitle.
local function nameElements(zone)
	local section = list:FindFirstChild(`Zone{zone}Section`)
	if section == nil then
		return nil
	end
	local shade = section:FindFirstChild("NameShade", true)
	local bar = section:FindFirstChild("ZoneBar", true)
	return {
		ZoneName = shade and shade:FindFirstChild("ZoneName"),
		ZoneTheme = shade and shade:FindFirstChild("ZoneTheme"),
		ZoneTitle = bar and bar:FindFirstChild("ZoneTitle"),
	}
end

-- Textes voulus.
local function wantedTexts(zone)
	local info = ZONES[zone]
	local upperTheme = string.upper(info.Theme)
	local subline = ""
	if SUBLINE == "STORES" then
		subline = string.upper(table.concat(info.Stores, " · "))
	end
	return { ZoneName = upperTheme, ZoneTheme = subline, ZoneTitle = upperTheme }
end

-- Instantané de tout l'écran (propriétés visibles) pour prouver que seuls des Text changent.
local PROPS = {
	GuiObject = { "Position", "Size", "AnchorPoint", "Visible", "BackgroundColor3", "BackgroundTransparency", "ZIndex", "LayoutOrder", "Rotation" },
	TextLabel = { "Text", "TextColor3", "TextSize", "TextScaled", "TextWrapped", "FontFace", "TextXAlignment", "TextYAlignment", "TextTransparency" },
	TextButton = { "Text", "TextColor3", "TextSize", "TextScaled", "TextWrapped", "FontFace", "TextXAlignment", "TextYAlignment", "TextTransparency" },
	ImageLabel = { "Image", "ImageColor3", "ImageTransparency", "ScaleType" },
	UIStroke = { "Thickness", "Color", "Transparency", "Enabled" },
	UITextSizeConstraint = { "MaxTextSize", "MinTextSize" },
	UIAspectRatioConstraint = { "AspectRatio" },
}
local function snapshot()
	local snap = {}
	local count = 0
	local function take(inst)
		count += 1
		local record = { Name = inst.Name, Class = inst.ClassName, Parent = inst.Parent }
		for className, props in PROPS do
			if inst:IsA(className) then
				for _, prop in props do
					local ok, value = pcall(function()
						return inst[prop]
					end)
					if ok then
						record[prop] = value
					end
				end
			end
		end
		snap[inst] = record
	end
	take(gui)
	for _, inst in gui:GetDescendants() do
		take(inst)
	end
	return snap, count
end

-- Bilan avant → après.
local changes = {} -- { {zone, key, element, before, after} }
local lines = {}
for zone = 1, 6 do
	local elements = nameElements(zone)
	if elements == nil then
		table.insert(lines, `Zone {zone} : section introuvable`)
	elseif ZONES[zone] == nil then
		local names = {}
		for _, key in { "ZoneName", "ZoneTheme", "ZoneTitle" } do
			local element = elements[key]
			table.insert(names, `{key}="{element and element.Text or "?"}"`)
		end
		table.insert(lines, `Zone {zone} : inchangée ({table.concat(names, ", ")})`)
	else
		local wanted = wantedTexts(zone)
		for _, key in { "ZoneName", "ZoneTheme", "ZoneTitle" } do
			local element = elements[key]
			if element == nil then
				warn(`[UI-011] Zone {zone} : {key} introuvable, rien d'écrit pour lui.`)
			elseif element.Text ~= wanted[key] then
				table.insert(changes, { zone = zone, key = key, element = element, before = element.Text, after = wanted[key] })
				table.insert(lines, `Zone {zone} {key} : "{element.Text}" → "{wanted[key]}"`)
			else
				table.insert(lines, `Zone {zone} {key} : "{element.Text}" (déjà bon)`)
			end
		end
	end
end
print(`[UI-011] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; SUBLINE = {SUBLINE}`)
for _, line in lines do
	print("[UI-011] " .. line)
end
if #changes == 0 then
	print("[UI-011] Rien à changer (déjà fait).")
	return
end
if DRY_RUN then
	print(`[UI-011] {#changes} texte(s) changeraient. Passer DRY_RUN à false pour écrire.`)
	return
end

-- Sauvegarde (une seule fois : jamais écrasée).
local backups = ServerStorage:FindFirstChild("MapBackups")
if backups == nil then
	backups = Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = ServerStorage
end
local backupName = `{os.date("!%Y-%m-%d")}_UI_index_noms_avant`
if backups:FindFirstChild(backupName) == nil then
	local wasArchivable = gui.Archivable
	gui.Archivable = true
	local copy = gui:Clone()
	gui.Archivable = wasArchivable
	copy.Name = backupName
	copy.Enabled = false
	copy.Parent = backups
	print(`[UI-011] Sauvegarde : ServerStorage/MapBackups/{backupName}`)
else
	print(`[UI-011] Sauvegarde déjà là, gardée : ServerStorage/MapBackups/{backupName}`)
end

local before, countBefore = snapshot()
local recording = ChangeHistoryService:TryBeginRecording("UI-011 noms de zone")
for _, change in changes do
	change.element.Text = change.after
end
if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end

-- Vérification : seuls les Text des éléments listés ont changé, rien d'autre dans l'écran.
local after, countAfter = snapshot()
local allowed = {}
for _, change in changes do
	allowed[change.element] = true
end
local problems = 0
if countBefore ~= countAfter then
	problems += 1
	warn(`[UI-011] Nombre d'instances : {countBefore} avant, {countAfter} après.`)
end
for inst, recordBefore in before do
	local recordAfter = after[inst]
	if recordAfter == nil then
		problems += 1
		warn(`[UI-011] Instance disparue : {recordBefore.Name}`)
	else
		for prop, valueBefore in recordBefore do
			if recordAfter[prop] ~= valueBefore and not (prop == "Text" and allowed[inst]) then
				problems += 1
				warn(`[UI-011] Propriété changée hors des noms : {inst:GetFullName()}.{prop}`)
			end
		end
	end
end
print(
	`[UI-011] {#changes} texte(s) changé(s) ; {countAfter} instances comparées ; `
		.. (if problems == 0 then "tout le reste est identique." else `{problems} PROBLÈME(S), voir les avertissements.`)
)

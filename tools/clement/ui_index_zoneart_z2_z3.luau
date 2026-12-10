--!nonstrict
-- ui_index_zoneart_z2_z3.luau (UI-012, réponse de Clément le 10/12 : « Yes, replace »). À lancer en Edit, dans le DEV ou le
-- LAB (jamais le TEST), par l'exécutant Studio. Lancé dans le DEV le 2026-12-10 (images publiées par Clément le 10/12).
--
-- Dans UI_Index_v3, seule la propriété `Image` du ZoneArt des zones 2 et 3 change : Big Ben devient une vue du port pirate,
-- le torii une vue du village de Noël. Même cadre, même taille, même ScaleType (Crop). Rien d'autre : ni la zone 1, ni les
-- zones 4 à 6, ni les Secrets, ni la mise en page, ni les cartes.
--
-- Pourquoi ça tient : l'écran UI_Index_v3 est branché par l'ancien chemin d'IndexController (origin/main), qui n'écrit jamais
-- ZoneArt.Image (seul le chemin de l'écran « UI_Index_v4 », absent du DEV, le fait, depuis les Decals UI_ZoneArt_Z<n>).
-- Si un jour un écran UI_Index_v4 est livré, passer par assets_zoneart_z2_z3.luau.
--
-- IMAGE_Z2 / IMAGE_Z3 : « rbxassetid://<ID de l'image> » relevé par relever_image_zoneart.luau (publication par
-- tools/clement/publier_zoneart_z2_z3.ps1) : Decal 76305972034205 (Z2 v2, republiée le 10/12) -> image 77191378470659 (avant : Decal 111105788286379 -> image 137097338421160) ; Decal 88294692198623 -> image
-- 132959078478138. Vides, le script ne ferait rien.
--
-- DRY_RUN = true : rien n'est écrit. Sauvegarde : ServerStorage/MapBackups/<date>_UI_index_zoneart_avant (copie de
-- UI_Index_v3, jamais écrasée). Vérifie après écriture que tout le reste de l'écran est identique. Rejouable. Aucun script
-- laissé dans l'UI.

local DRY_RUN = true
local IMAGE_Z2 = "rbxassetid://77191378470659"
local IMAGE_Z3 = "rbxassetid://132959078478138"

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local SCREEN = "UI_Index_v3"
local WANTED = { [2] = IMAGE_Z2, [3] = IMAGE_Z3 }

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

assert(RunService:IsEdit(), "ui_index_zoneart_z2_z3 : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui_index_zoneart_z2_z3 : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)
for zone, texture in WANTED do
	assert(
		texture == "" or string.match(texture, "^rbxassetid://%d+$") ~= nil,
		`ui_index_zoneart_z2_z3 : image de la zone {zone} invalide : "{texture}".`
	)
end

local gui = StarterGui:FindFirstChild(SCREEN)
assert(gui and gui:IsA("ScreenGui"), `ui_index_zoneart_z2_z3 : {SCREEN} introuvable dans StarterGui.`)
local list = gui:FindFirstChild("List", true)
assert(list, "ui_index_zoneart_z2_z3 : List introuvable dans " .. SCREEN)

local PROPS = {
	GuiObject = { "Position", "Size", "AnchorPoint", "Visible", "BackgroundColor3", "BackgroundTransparency", "ZIndex", "LayoutOrder", "Rotation", "SizeConstraint", "AutomaticSize" },
	TextLabel = { "Text", "TextColor3", "TextSize", "TextScaled", "TextWrapped", "FontFace", "TextXAlignment", "TextYAlignment", "TextTransparency" },
	TextButton = { "Text", "TextColor3", "TextSize", "TextScaled", "TextWrapped", "FontFace", "TextXAlignment", "TextYAlignment", "TextTransparency" },
	ImageLabel = { "Image", "ImageColor3", "ImageTransparency", "ScaleType", "ImageRectOffset", "ImageRectSize" },
	UIStroke = { "Thickness", "Color", "Transparency", "Enabled" },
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

-- Bilan : le ZoneArt de chaque section voulue, et seulement lui.
local changes = {} -- { zone, element, before, after }
local lines = {}
for zone, texture in WANTED do
	local section = list:FindFirstChild(`Zone{zone}Section`)
	local art = section and section:FindFirstChild("ZoneArt")
	if art == nil or not art:IsA("ImageLabel") then
		warn(`[UI-012] Zone {zone} : ZoneArt (ImageLabel) introuvable, rien d'écrit.`)
	elseif texture == "" then
		table.insert(lines, `Zone {zone} : image pas encore publiée (vide), rien à faire`)
	elseif art.Image ~= texture then
		table.insert(changes, { zone = zone, element = art, before = art.Image, after = texture })
		table.insert(lines, `Zone {zone} ZoneArt.Image : "{art.Image}" → "{texture}" (ScaleType {art.ScaleType.Name}, inchangé)`)
	else
		table.insert(lines, `Zone {zone} : déjà bon`)
	end
end
print(`[UI-012] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"}`)
for _, line in lines do
	print("[UI-012] " .. line)
end
if #changes == 0 then
	print("[UI-012] Rien à changer.")
	return
end
if DRY_RUN then
	print(`[UI-012] {#changes} Image(s) changeraient. Passer DRY_RUN à false pour écrire.`)
	return
end

local backups = ServerStorage:FindFirstChild("MapBackups")
if backups == nil then
	backups = Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = ServerStorage
end
local backupName = `{os.date("!%Y-%m-%d")}_UI_index_zoneart_avant`
if backups:FindFirstChild(backupName) == nil then
	local wasArchivable = gui.Archivable
	gui.Archivable = true
	local copy = gui:Clone()
	gui.Archivable = wasArchivable
	copy.Name = backupName
	copy.Enabled = false
	copy.Parent = backups
	print(`[UI-012] Sauvegarde : ServerStorage/MapBackups/{backupName}`)
else
	print(`[UI-012] Sauvegarde déjà là, gardée : ServerStorage/MapBackups/{backupName}`)
end

local before, countBefore = snapshot()
local recording = ChangeHistoryService:TryBeginRecording("UI-012 images de zone")
for _, change in changes do
	change.element.Image = change.after
end
if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end

local after, countAfter = snapshot()
local allowed = {}
for _, change in changes do
	allowed[change.element] = true
end
local problems = 0
if countBefore ~= countAfter then
	problems += 1
	warn(`[UI-012] Nombre d'instances : {countBefore} avant, {countAfter} après.`)
end
for inst, recordBefore in before do
	local recordAfter = after[inst]
	if recordAfter == nil then
		problems += 1
		warn(`[UI-012] Instance disparue : {recordBefore.Name}`)
	else
		for prop, valueBefore in recordBefore do
			if recordAfter[prop] ~= valueBefore and not (prop == "Image" and allowed[inst]) then
				problems += 1
				warn(`[UI-012] Propriété changée hors des deux Image : {inst:GetFullName()}.{prop}`)
			end
		end
	end
end
print(
	`[UI-012] {#changes} Image(s) changée(s) ; {countAfter} instances comparées ; `
		.. (if problems == 0 then "tout le reste est identique." else `{problems} PROBLÈME(S), voir les avertissements.`)
)

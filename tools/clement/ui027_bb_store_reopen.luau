--!nonstrict
-- ui027_bb_store_reopen.luau (UI-027, L-868 : « mettre un temps de rafraîchissement quand la boutique PNJ est fermée »).
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
-- Crée ReplicatedStorage/Assets/UI/BB_StoreReopen (BillboardGui) : Title (TextLabel : « OPENS IN » ou « RESTOCK AT NIGHT ») et Timer
-- (TextLabel : « 0:18 »). Le code clone le billboard sur chaque magasin fermé et n'écrit que ces deux textes ; taille, couleurs et position sont
-- à nous. Title et Timer sont des enfants DIRECTS du billboard (le code les trouve par leur nom) ; Plate et PlateRim sont du décor.
-- Maquette : Figma « Steal a Shop — UI », page Actuel, section « UI-027 (13/12 soir) : BB_StoreReopen », planche
-- Captures/2026-12-13_UI027/planche_UI027.png.
--
-- STYLED = false : version GRISE (bons noms, deux TextLabel sans style). STYLED = true : plaque bleu nuit #0A1030 à bord sombre #040435 et
-- liseré or, Title blanc, Timer or en gros, contours #040435 arrondis (ScaledSize 0,09), Montserrat Black. Aucun bouton, aucune forme qui
-- imite un halo. Pas AlwaysOnTop : un rideau devant le billboard le cache (il se lit devant le rideau, pas à travers).
-- DRY_RUN = true : rien n'est écrit. Rejouable (l'ancien BB_StoreReopen est sauvegardé puis refait). Sauvegarde :
-- ServerStorage/MapBackups/2026-12-13_UI_StoreReopen_avant. Aucun script laissé dans l'UI.

local DRY_RUN = true
local STYLED = true

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_NAME = "2026-12-13_UI_StoreReopen_avant"

local PLATE_COLOR = Color3.fromHex("#0A1030")
local DARK = Color3.fromHex("#040435")
local GOLD = Color3.fromHex("#FFD23A")
local TEXT_STROKE = 0.09
local BB_SIZE = UDim2.new(12, 0, 4.8, 0) -- studs, rapport 2,5 (300 × 120 sur la maquette) ; à caler en capture

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

assert(RunService:IsEdit(), "ui027 : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui027 : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

local lines = {}
local function say(s)
	table.insert(lines, s)
end

local assetsUI = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("UI")
assert(assetsUI, "ui027 : ReplicatedStorage/Assets/UI introuvable.")

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do
		o[k] = v
	end
	o.Parent = parent
	return o
end

local function textStroke(label)
	new("UIStroke", {
		Color = DARK,
		Thickness = TEXT_STROKE,
		StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, label)
end

local function label(parent, name, text, pos, size, color, z)
	local l = new("TextLabel", {
		Name = name,
		Text = text, -- écrit par le code
		Position = pos,
		Size = size,
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack,
		TextColor3 = color,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = z,
	}, parent)
	textStroke(l)
	return l
end

local backupFolder = nil
local function backup(inst)
	if DRY_RUN or inst == nil then
		return
	end
	if backupFolder == nil then
		local mb = ServerStorage:FindFirstChild("MapBackups") or new("Folder", { Name = "MapBackups" }, ServerStorage)
		backupFolder = mb:FindFirstChild(BACKUP_NAME) or new("Folder", { Name = BACKUP_NAME }, mb)
	end
	if backupFolder:FindFirstChild(inst.Name) == nil then
		inst:Clone().Parent = backupFolder
	end
end

local recording = nil
if not DRY_RUN then
	recording = ChangeHistoryService:TryBeginRecording("UI-027 BB_StoreReopen")
end

local existed = assetsUI:FindFirstChild("BB_StoreReopen")
say(`BB_StoreReopen : {if existed then "refait (l'ancien est sauvegardé)" else "créé"} ({if STYLED then "habillé" else "gris"}), Size 12 x 4,8 studs, MaxDistance 80, pas AlwaysOnTop.`)

if not DRY_RUN then
	if existed then
		backup(existed)
		existed:Destroy()
	end
	local bb = new("BillboardGui", {
		Name = "BB_StoreReopen",
		Size = BB_SIZE,
		StudsOffset = Vector3.zero,
		AlwaysOnTop = false,
		LightInfluence = 0,
		MaxDistance = 80,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
	}, assetsUI)
	if STYLED then
		local plate = new("Frame", {
			Name = "Plate",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = PLATE_COLOR,
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			ZIndex = 1,
		}, bb)
		new("UIStroke", { Color = DARK, Thickness = 4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter }, plate)
		local rim = new("Frame", {
			Name = "PlateRim",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, bb)
		new("UIStroke", { Color = GOLD, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Miter }, rim)
		-- cadres droits : aucun UICorner
		label(bb, "Title", "OPENS IN", UDim2.fromScale(0.033, 0.067), UDim2.fromScale(0.933, 0.267), Color3.new(1, 1, 1), 3)
		label(bb, "Timer", "0:18", UDim2.fromScale(0.033, 0.35), UDim2.fromScale(0.933, 0.583), GOLD, 3)
	else
		new("TextLabel", { Name = "Title", Text = "OPENS IN", Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 0.4) }, bb)
		new("TextLabel", { Name = "Timer", Text = "0:18", Position = UDim2.fromScale(0, 0.4), Size = UDim2.fromScale(1, 0.6) }, bb)
	end
end

if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end

say(`{if DRY_RUN then "[DRY_RUN] " else ""}UI-027 : BB_StoreReopen {if DRY_RUN then "à créer" else "posé"} (Title, Timer).`)
local text = table.concat(lines, "\n")
print(text)
return text

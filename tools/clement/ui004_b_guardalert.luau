--!nocheck
-- ui004_b_guardalert.luau (UI-004, partie B, L-654) : à lancer en Edit dans le LAB, par l'exécutant Studio.
--
-- Crée ReplicatedStorage/Assets/UI/BB_GuardAlert = copie de BB_Witness (Mark, Mark.Back, Mark.Fill.FillMark, Alert,
-- Alert.Bang, Alert.PhoneIcon : tout tel quel) + un ImageLabel `Search` (la loupe), directement sous le BillboardGui, à la
-- même place et à la même taille que Mark et Alert (Size 1 × 1, centré, même UIAspectRatioConstraint que Mark ; le
-- billboard fait 72 × 96 px comme celui des témoins). BB_Witness n'est pas touché.
-- Search est caché à la création : WitnessController le montre et le cache lui-même (Visible).
--
-- L'IMAGE de la loupe n'est pas dans ce script. Ordre de lecture :
--   1. la constante SEARCH_IMAGE_ID ci-dessous (« rbxassetid://… », l'ID de l'image) ;
--   2. sinon le Decal ReplicatedStorage/Assets/Icons/UI_Icon_Search (posé par poser_decal_loupe.luau, écrit par
--      tools/clement/publier_icone_loupe.ps1 après la publication de Search_512.png au nom du groupe).
-- Image introuvable : repli propre = BB_GuardAlert est créé SANS Search (le code pose alors sa loupe de secours « 🔍 »
-- et le dit une fois) ; relancer ce script quand l'image est publiée (il remplace sa propre copie, jamais BB_Witness).
-- Rejouable : un ancien BB_GuardAlert est copié dans la sauvegarde puis remplacé (c'est notre propre construction).
-- Sauvegarde : ServerStorage/MapBackups/2026-12-08_UI004_B_GuardAlert. Aucun script laissé dans l'UI.

local SEARCH_IMAGE_ID = "" -- ex. "rbxassetid://123456789" (facultatif : sinon le Decal UI_Icon_Search)

local LAB_PLACE_ID = 97573431489081
if game.PlaceId ~= LAB_PLACE_ID then
	error(("ui004_b_guardalert : refus, ce n'est pas le LAB (PlaceId %d, attendu %d)"):format(game.PlaceId, LAB_PLACE_ID))
end

local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")

local uiFolder = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("UI") or error("ReplicatedStorage/Assets/UI introuvable")
local witness = uiFolder:FindFirstChild("BB_Witness") or error("BB_Witness introuvable (la bulle à copier)")
local mark = witness:FindFirstChild("Mark") or error("BB_Witness.Mark introuvable")

-- L'image de la loupe.
local image = SEARCH_IMAGE_ID
if image == "" then
	local icons = RS.Assets:FindFirstChild("Icons")
	local decal = icons and icons:FindFirstChild("UI_Icon_Search")
	if decal and decal:IsA("Decal") and decal.Texture ~= "" then
		image = decal.Texture
	end
end

-- Sauvegarde.
local mapBackups = SS:FindFirstChild("MapBackups")
if not mapBackups then
	mapBackups = Instance.new("Folder")
	mapBackups.Name = "MapBackups"
	mapBackups.Parent = SS
end
local backupName = "2026-12-08_UI004_B_GuardAlert"
local suffix = 1
while mapBackups:FindFirstChild(backupName) do
	suffix += 1
	backupName = "2026-12-08_UI004_B_GuardAlert_" .. suffix
end
local backup = Instance.new("Folder")
backup.Name = backupName
backup:SetAttribute("Note", "BB_Witness (intact) et l'ancien BB_GuardAlert éventuel, avant ui004_b_guardalert.luau")
backup.Parent = mapBackups
witness:Clone().Parent = backup
local previous = uiFolder:FindFirstChild("BB_GuardAlert")
if previous then
	previous:Clone().Parent = backup
end

local recording = CHS:TryBeginRecording("UI004 B GuardAlert")

if previous then
	previous:Destroy()
end
local guard = witness:Clone()
guard.Name = "BB_GuardAlert"

local note
if image ~= "" then
	local search = Instance.new("ImageLabel")
	search.Name = "Search"
	search.AnchorPoint = mark.AnchorPoint -- (0,5 ; 0,5)
	search.Position = mark.Position -- (0,5 ; 0,5)
	search.Size = mark.Size -- (1 ; 1) du billboard
	search.BackgroundTransparency = 1
	search.Image = image
	search.ScaleType = Enum.ScaleType.Fit
	search.ImageColor3 = Color3.new(1, 1, 1)
	search.ZIndex = 2
	search.Visible = false -- le code le montre au calme
	local ratio = mark:FindFirstChildOfClass("UIAspectRatioConstraint")
	if ratio then
		ratio:Clone().Parent = search
	end
	search.Parent = guard
	note = "Search posé (" .. image .. ")"
else
	note = "Search NON posé : image absente (SEARCH_IMAGE_ID vide et Decal UI_Icon_Search absent) ; le code garde sa loupe de secours"
end
guard.Parent = uiFolder

if recording then
	CHS:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end
print("[ui004_b_guardalert] BB_GuardAlert créé à côté de BB_Witness. " .. note)
print("[ui004_b_guardalert] sauvegarde : ServerStorage/MapBackups/" .. backupName)
if image == "" then
	warn("[ui004_b_guardalert] " .. note)
end

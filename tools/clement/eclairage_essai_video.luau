--!nonstrict
-- eclairage_essai_video.luau (08/12, demande de Clément : « Améliore le lighting de notre jeu »). A lancer en Edit, sans Play,
-- dans la place LAB d'abord. Pose l'un des trois réglages de Lighting ci-dessous, choisi par PRESET :
--   "Actuel"  les réglages relevés dans le LAB le 08/12 (ceux de Clément ; remet tout comme avant) ;
--   "Video"   la recette du tuto TikTok @dminer_rbx rangée dans le vault (StealAShop-Art/References/Style/
--             Lighting_Lavande_2026-12-08) : Ambient lavande-rose, OutdoorAmbient lavande, ColorShift_Top chaud,
--             reflets à 0,3, ColorCorrection 0,05 / 0,1 / 0,2 ; Bloom, SunRays, Atmosphere et ciel gardés ;
--   "Adapte"  la même idée, tenue dans la règle « jamais la nuit » de Clément (L-514 : Brightness >= 1,9, OutdoorAmbient
--             >= 140 en moyenne) et moins forte que le jour actuel dans la zone safe (L-087), brume moins laiteuse.
-- Au premier lancement, sauvegarde l'état d'avant dans ServerStorage/MapBackups/2026-12-08_Lighting_avant_video
-- (attributs + copies des effets). Annulable (ChangeHistoryService). Le jour seulement : la nuit reste celle du code
-- (SkyController lit ces réglages au démarrage et y revient à l'aube). Aucun script posé, rien dans Assets.
local PRESET = "Adapte"

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local PRESETS = {
	Actuel = {
		Lighting = { Ambient = rgb(120, 115, 130), OutdoorAmbient = rgb(150, 155, 172), Brightness = 2.6,
			ColorShift_Top = rgb(255, 120, 190), ColorShift_Bottom = rgb(0, 0, 0), EnvironmentDiffuseScale = 1,
			EnvironmentSpecularScale = 1, ClockTime = 14.5, GeographicLatitude = 35, ExposureCompensation = 0 },
		ColorCorrection = { Brightness = 0.01, Contrast = 0.15, Saturation = 0.28, TintColor = rgb(255, 250, 240) },
		Atmosphere = { Density = 0.30, Offset = 0.35, Haze = 1.2, Glare = 0 },
	},
	Video = {
		Lighting = { Ambient = rgb(225, 170, 240), OutdoorAmbient = rgb(97, 76, 107), Brightness = 2,
			ColorShift_Top = rgb(235, 202, 162), ColorShift_Bottom = rgb(0, 0, 0), EnvironmentDiffuseScale = 1,
			EnvironmentSpecularScale = 0.3, ClockTime = 14, GeographicLatitude = 40, ExposureCompensation = 0 },
		ColorCorrection = { Brightness = 0.05, Contrast = 0.1, Saturation = 0.2, TintColor = rgb(255, 255, 255) },
		Atmosphere = { Density = 0.30, Offset = 0.35, Haze = 1.2, Glare = 0 },
	},
	Adapte = {
		Lighting = { Ambient = rgb(200, 165, 215), OutdoorAmbient = rgb(150, 135, 165), Brightness = 2.2,
			ColorShift_Top = rgb(235, 202, 162), ColorShift_Bottom = rgb(0, 0, 0), EnvironmentDiffuseScale = 1,
			EnvironmentSpecularScale = 0.3, ClockTime = 14.5, GeographicLatitude = 40, ExposureCompensation = 0 },
		ColorCorrection = { Brightness = 0.05, Contrast = 0.12, Saturation = 0.22, TintColor = rgb(255, 255, 255) },
		Atmosphere = { Density = 0.30, Offset = 0.35, Haze = 0.6, Glare = 0 },
	},
}

local Lighting = game:GetService("Lighting")
local CHS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")

local preset = PRESETS[PRESET]
assert(preset, "PRESET inconnu : " .. tostring(PRESET))

local rec = CHS:TryBeginRecording("Lighting : réglage " .. PRESET)
local ok, err = pcall(function()
	-- Sauvegarde de l'état d'avant (une seule fois).
	local backups = SS:FindFirstChild("MapBackups") or Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = SS
	if not backups:FindFirstChild("2026-12-08_Lighting_avant_video") then
		local b = Instance.new("Folder")
		b.Name = "2026-12-08_Lighting_avant_video"
		for k in PRESETS.Actuel.Lighting do b:SetAttribute(k, Lighting[k]) end
		for _, c in Lighting:GetChildren() do c:Clone().Parent = b end
		b.Parent = backups
	end
	for k, v in preset.Lighting do Lighting[k] = v end
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if cc then for k, v in preset.ColorCorrection do cc[k] = v end end
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	if atm then for k, v in preset.Atmosphere do atm[k] = v end end
end)
if rec then CHS:FinishRecording(rec, ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel) end
if not ok then return "ERREUR : " .. tostring(err) end
return "Lighting : réglage " .. PRESET .. " posé"

--!nocheck
-- Tuto v6 (TUT-002, 14/12) : chemin de chevrons jaunes au sol (modèle FX_Tuto_GroundArrows, un seul « Chevron » que le code clone ; image validée FX_Tutorial_Arrow_B)
-- À LANCER (exécutant Studio) : Edit, dans le LAB ou le DEV (jamais le TEST ni la PROD). Ne crée aucun Script.
--   DRY_RUN = true  : dit ce qui serait fait, ne change rien (par défaut) ;
--   ROLLBACK = true : retire ce que ce script a posé (le modèle ; la sauvegarde reste).
-- Sauvegarde : ServerStorage/MapBackups/2026-12-14_UI_TUT002V6 (copie de l'ancien modèle s'il existe).
-- Rejouable : si le modèle existe déjà, il est remplacé (même nom, même dossier).
local DRY_RUN = true
local ROLLBACK = false
local PLACES = { [131580149465482] = "DEV", [97573431489081] = "LAB" }
local lieu = PLACES[game.PlaceId]
if not lieu then error("refus : ni le DEV ni le LAB (PlaceId " .. game.PlaceId .. ")") end
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local assets = RS:FindFirstChild("Assets")
local fx = assets and assets:FindFirstChild("FX")
if not fx then error("ReplicatedStorage/Assets/FX introuvable") end
local NAME = "FX_Tuto_GroundArrows"
local CHEV_IMAGE = 140627678955200 -- FX_Tutorial_Arrow_B (ID d'Image ; le Decal 71395170386812 échoue)
local CHEV_W, CHEV_L = 3.0, 6.0
local CHEV_ROT = -90 -- -90 : la pointe du PNG regarde à droite

local function build()
	local model = Instance.new("Model")
	model.Name = NAME
	-- Un chevron : une Part invisible (face = le dessus) qui porte l'image validée ; la pointe du dessin regarde -Z.
	-- Le code le pose avec CFrame.lookAt (-Z vers l'objectif), la pointe à CHEV_TIP studs devant le centre de la Part.
	local chevron = Instance.new("Model")
	chevron.Name = "Chevron"
	local face = Instance.new("Part")
	face.Name = "Face"; face.Size = Vector3.new(CHEV_W, 0.1, CHEV_L); face.Transparency = 1
	face.Anchored = true; face.CanCollide = false; face.CanQuery = false; face.CanTouch = false; face.CastShadow = false
	face.CFrame = CFrame.new(0, 0.05, 0)
	face.Parent = chevron
	chevron.PrimaryPart = face
	local surface = Instance.new("SurfaceGui")
	surface.Name = "Surface"
	surface.Face = Enum.NormalId.Top
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 50
	surface.LightInfluence = 0 -- jamais assombri par la lumière du monde
	surface.AlwaysOnTop = false
	surface.ResetOnSpawn = false
	surface.Adornee = face
	surface.Parent = face
	local image = Instance.new("ImageLabel")
	image.Name = "Arrow"
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.Image = "rbxassetid://" .. CHEV_IMAGE
	image.ScaleType = Enum.ScaleType.Fit
	image.Rotation = CHEV_ROT
	image.Parent = surface
	chevron.Parent = model
	return model
end

local old = fx:FindFirstChild(NAME)
print(("[tut002_v6] %s : %s ; ancien modèle %s ; DRY_RUN=%s ROLLBACK=%s"):format(lieu, NAME, old and "présent" or "absent", tostring(DRY_RUN), tostring(ROLLBACK)))
if DRY_RUN then return end
local backups = SS:FindFirstChild("MapBackups")
if not backups then backups = Instance.new("Folder"); backups.Name = "MapBackups"; backups.Parent = SS end
local day = backups:FindFirstChild("2026-12-14_UI_TUT002V6")
if not day then day = Instance.new("Folder"); day.Name = "2026-12-14_UI_TUT002V6"; day.Parent = backups end
if old and not day:FindFirstChild(NAME) then old:Clone().Parent = day end
if old then old:Destroy() end
if ROLLBACK then
	if day:FindFirstChild(NAME) then day:FindFirstChild(NAME):Clone().Parent = fx end
	print("[tut002_v6] rollback fait")
	return
end
local model = build()
model.Parent = fx
print("[tut002_v6] posé : " .. model:GetFullName() .. " (" .. #model:GetDescendants() .. " éléments)")

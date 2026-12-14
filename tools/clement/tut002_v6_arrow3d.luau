--!nocheck
-- Tuto v6 (TUT-002, 14/12) : flèche rouge 3D au-dessus de la cible (modèle FX_Tuto_Arrow3D : Part invisible + BillboardGui + ImageLabel du PNG validé)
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
local NAME = "FX_Tuto_Arrow3D"
local ARROW_IMAGE = 101161860039872 -- UI_Tuto_ArrowRed (Image ; le Decal publié est 108657823130433)
local BB_SIZE = 5.4 -- studs

local function build()
	local model = Instance.new("Model")
	model.Name = NAME
	-- Part invisible (ancrée, sans collision) + BillboardGui en studs + ImageLabel : rendu dans le monde, suit la caméra sans saccade.
	local anchor = Instance.new("Part")
	anchor.Name = "Anchor"; anchor.Size = Vector3.new(0.2, 0.2, 0.2); anchor.Transparency = 1
	anchor.Anchored = true; anchor.CanCollide = false; anchor.CanQuery = false; anchor.CanTouch = false; anchor.CastShadow = false
	anchor.Parent = model
	model.PrimaryPart = anchor
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Billboard"
	billboard.Size = UDim2.fromScale(BB_SIZE, BB_SIZE) -- Scale = studs (pas de SizeOffset, pas d'Offset)
	billboard.AlwaysOnTop = true -- visible à travers un mur
	billboard.LightInfluence = 0 -- jamais assombrie par la lumière du monde
	billboard.ResetOnSpawn = false
	billboard.Adornee = anchor
	billboard.Parent = anchor
	local image = Instance.new("ImageLabel")
	image.Name = "Arrow"
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.Image = "rbxassetid://" .. ARROW_IMAGE
	image.ScaleType = Enum.ScaleType.Fit
	image.Rotation = 180 -- le PNG pointe vers le haut ; ici la pointe regarde la cible, en dessous
	image.Parent = billboard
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

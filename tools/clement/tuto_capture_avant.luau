--!nonstrict
-- tuto_capture_avant.luau (demande de Clément du 10/12, relayée par le Chef de projet : Cantin trouve le tuto
-- « horrible » ; capture « avant » du tuto tel qu'il est dans le DEV). À lancer en Edit par l'exécutant Studio, avec le
-- jeton, dans le DEV ou le LAB (jamais le TEST). Rien n'est modifié dans le jeu : tout est posé en COPIE, puis retiré.
--
-- MODE = "POSE" :
--   - copies de StarterGui/UI_Tutorial et UI_TutorialFocus dans CoreGui (_CAPTURE_UI_Tutorial, _CAPTURE_UI_TutorialFocus),
--     allumées, avec le texte de l'étape 1 ;
--   - dans Workspace/_CAPTURE_Tuto : la flèche au sol (copie de Assets/FX/FX_Tutorial_Arrow, entre un point de la rue et
--     la vitre de la Superette, le Mini Mart de l'étape 1) et le repère (copie de FX_Tutorial_Marker, pivot sur la vitre,
--     comme le fait TutorialController) ;
--   - la caméra en Scriptable, dans la rue, face à la vitre (à remettre en Fixed après, voir MODE RETIRE) ;
--   - Focus posé autour de la vitre à l'écran (rectangle de ses 8 coins), voile allumé comme avec TutorialV2Dev (DEV).
--     Approximation de ce que fait le code, pour la capture seulement.
-- Capture : screen_capture en Edit, à 1920 × 1080 puis en vue téléphone si possible. Nommer les fichiers
--   StealAShop-Art/Captures/2026-12-10_Tuto_avant/1_pc_etape1.png, 2_tel_etape1.png.
-- MODE = "RETIRE" : détruit les copies et le dossier, caméra remise en Fixed. À lancer juste après la capture.
-- Aucun script laissé dans l'UI ni dans la map.

local MODE = "POSE" -- "POSE" ou "RETIRE"

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local STORE_NAME = "STORE_Z1_Superette" -- le Mini Mart (étape 1 : « Smash the Mini Mart window! »)
local STREET_DISTANCE = 45 -- studs (vitre de 77 × 34 studs) entre la vitre et le point de départ de la flèche, côté rue

local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

assert(RunService:IsEdit(), "tuto_capture_avant : à lancer en Edit.")
assert(game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID, `tuto_capture_avant : place {game.PlaceId} refusée.`)

local camera = workspace.CurrentCamera

local function retire(): string
	for _, name in { "_CAPTURE_UI_Tutorial", "_CAPTURE_UI_TutorialFocus" } do
		local g = CoreGui:FindFirstChild(name)
		if g then
			g:Destroy()
		end
	end
	local folder = workspace:FindFirstChild("_CAPTURE_Tuto")
	if folder then
		folder:Destroy()
	end
	camera.CameraType = Enum.CameraType.Fixed
	return "tuto_capture_avant : copies retirées, caméra en Fixed (vérifier par inspect_instance)."
end

if MODE == "RETIRE" then
	local text = retire()
	print(text)
	return text
end
retire() -- rejouable : on repart de zéro

local store = workspace:FindFirstChild(STORE_NAME, true)
assert(store, `tuto_capture_avant : {STORE_NAME} introuvable.`)
local window = store:FindFirstChild("Window", true)
local bounds = store:FindFirstChild("Bounds", true)
assert(window and window:IsA("BasePart") and bounds, "tuto_capture_avant : Window ou Bounds introuvable.")
local fx = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("FX")
local arrowAsset = fx:FindFirstChild("FX_Tutorial_Arrow", true)
local markerAsset = fx:FindFirstChild("FX_Tutorial_Marker", true)

-- côté rue : de l'intérieur du magasin (centre de Bounds) vers la vitre
local target = window.Position
local outward = Vector3.new(target.X - bounds:GetPivot().Position.X, 0, target.Z - bounds:GetPivot().Position.Z).Unit
local ground = target.Y - window.Size.Y / 2
local start = Vector3.new(target.X, ground + 0.2, target.Z) + outward * STREET_DISTANCE

local folder = Instance.new("Folder")
folder.Name = "_CAPTURE_Tuto"
local anchor = Instance.new("Part")
anchor.Name = "Anchor"
anchor.Anchored = true
anchor.CanCollide = false
anchor.CanQuery = false
anchor.CanTouch = false
anchor.Transparency = 1
anchor.Size = Vector3.one
anchor.CFrame = CFrame.new(start)
anchor.Parent = folder
local a0 = Instance.new("Attachment")
a0.Name = "From"
a0.Parent = anchor
local a1 = Instance.new("Attachment")
a1.Name = "To"
a1.Parent = anchor
a1.WorldPosition = Vector3.new(target.X, ground + 0.2, target.Z)
if arrowAsset and arrowAsset:IsA("Beam") then
	local beam = arrowAsset:Clone()
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	beam.Enabled = true
	beam.Parent = anchor
end
if markerAsset then
	local marker = markerAsset:Clone()
	marker.Parent = folder
	marker:PivotTo(CFrame.new(target))
end
folder.Parent = workspace

-- caméra : dans la rue, derrière le départ de la flèche, à hauteur de joueur, face à la vitre
camera.CameraType = Enum.CameraType.Scriptable
local eye = start + outward * 15 + Vector3.new(0, 9, 0)
camera.CFrame = CFrame.lookAt(eye, target)

-- écrans en copie
local tut = StarterGui.UI_Tutorial:Clone()
tut.Name = "_CAPTURE_UI_Tutorial"
tut.Enabled = true
tut.Parent = CoreGui
local focusGui = StarterGui.UI_TutorialFocus:Clone()
focusGui.Name = "_CAPTURE_UI_TutorialFocus"
focusGui.Enabled = true
focusGui.Parent = CoreGui

-- Focus autour de la vitre (rectangle à l'écran de ses 8 coins)
local focus = focusGui:FindFirstChild("Focus")
if focus then
	local cf, size = window.CFrame, window.Size / 2
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local p = camera:WorldToViewportPoint(cf:PointToWorldSpace(Vector3.new(sx * size.X, sy * size.Y, sz * size.Z)))
				minX, minY = math.min(minX, p.X), math.min(minY, p.Y)
				maxX, maxY = math.max(maxX, p.X), math.max(maxY, p.Y)
			end
		end
	end
	local margin = 12
	focus.AnchorPoint = Vector2.new(0.5, 0.5)
	focus.Position = UDim2.fromOffset((minX + maxX) / 2, (minY + maxY) / 2)
	focus.Size = UDim2.fromOffset(maxX - minX + 2 * margin, maxY - minY + 2 * margin)
	local veil = focus:FindFirstChild("Veil")
	if veil then
		veil.Enabled = true
	end
	local pointer = focus:FindFirstChild("Pointer")
	if pointer then
		pointer.Visible = false -- caché sur une cible du monde (TutorialController, L-603)
	end
end

local text = "tuto_capture_avant : bulle, cadre, flèche au sol et repère posés en copie ; caméra Scriptable face à la vitre de la Superette. Capturer, puis MODE = \"RETIRE\"."
print(text)
return text

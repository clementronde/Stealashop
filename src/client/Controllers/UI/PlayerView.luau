--!strict
-- PlayerView (L-1002 ; client) : l'avatar d'un joueur en 3D dans un ViewportFrame de Clément, en boucle sur une de ses animations
-- (UI_Revenge.ThiefView, UI_StealWin.VictimView). Copie de son personnage déjà chargé, sans scripts, sons, effets ni outils,
-- dans un WorldModel et une Camera créés ici. Repli : son portrait Roblox (ImageLabel de Clément), s'il est parti ou pas
-- chargé, si la copie échoue ou si l'appareil est faible (ShatterController.IsLowEnd). Module d'aide (le Loader ne le démarre pas).
--
-- API (client) :
--   PlayerView.Show(view, portrait, userId, animation) -> () -> ()   rend la fonction qui retire tout

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FIELD_OF_VIEW = 30 -- V0
local MARGIN = 1.25 -- V0 : hauteur montrée, en hauteurs du personnage
local ANIMATIONS = { "Assets", "Animations", "Player" }
local REMOVED = {
	"LuaSourceContainer", "Sound", "ParticleEmitter", "Trail", "Beam", "Light", "Fire", "Smoke", "Sparkles", "LayerCollector",
	"Highlight", "ProximityPrompt", "Tool", "ForceField",
}
local CARRIED = "CarryVisual" -- objet porté (CarryService), s'il est dans le personnage

local PlayerView = {}

local function lowEnd(): boolean
	local module = script.Parent.Parent:FindFirstChild("ShatterController")
	local ok, low = pcall(function(): any
		return (require(module :: any) :: any).IsLowEnd()
	end)
	return ok and low == true
end

local function copyOf(character: Model): Model?
	local archivable = character.Archivable
	character.Archivable = true -- un personnage ne se copie pas sinon
	local copy = character:Clone()
	character.Archivable = archivable
	if copy == nil then
		return nil
	end
	for _, descendant in copy:GetDescendants() do
		if descendant.Name == CARRIED then
			descendant:Destroy()
			continue
		end
		for _, class in REMOVED do
			if descendant:IsA(class) then
				descendant:Destroy()
				break
			end
		end
	end
	return copy
end

local function animate(copy: Model, name: string)
	local folder: Instance? = ReplicatedStorage
	for _, segment in ANIMATIONS do
		folder = if folder then folder:FindFirstChild(segment) else nil
	end
	local animation = if folder then folder:FindFirstChild(name) else nil
	local humanoid = copy:FindFirstChildOfClass("Humanoid")
	if animation == nil or not animation:IsA("Animation") or humanoid == nil then
		return -- debout, sans bouger
	end
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if animator == nil then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	local track = (animator :: Animator):LoadAnimation(animation)
	track.Looped = true
	track:Play(0)
end

-- true : l'avatar est dans `view` ; tout ce qui est créé va dans `made`.
local function show3D(view: ViewportFrame, userId: number, animation: string, made: { Instance }): boolean
	local player = Players:GetPlayerByUserId(userId)
	local character = if player then player.Character else nil
	if character == nil or character:FindFirstChild("HumanoidRootPart") == nil or lowEnd() then
		return false
	end
	local copy = copyOf(character)
	local root = if copy then copy:FindFirstChild("HumanoidRootPart") else nil
	if copy == nil or root == nil or not root:IsA("BasePart") then
		return false
	end
	table.insert(made, copy)
	root.Anchored = true
	copy.PrimaryPart = root
	copy:PivotTo(CFrame.Angles(0, math.pi, 0)) -- tourné vers +Z : la lumière de Clément (LightDirection) éclaire ce côté
	local world = Instance.new("WorldModel")
	table.insert(made, world)
	copy.Parent = world
	world.Parent = view
	local camera = Instance.new("Camera")
	table.insert(made, camera)
	camera.FieldOfView = FIELD_OF_VIEW
	-- De face, à la distance qui montre tout le corps.
	local center, size = copy:GetBoundingBox()
	local distance = math.max(size.Y, 1) * MARGIN / 2 / math.tan(math.rad(FIELD_OF_VIEW / 2))
	local focus = Vector3.new(0, center.Position.Y, 0)
	camera.CFrame = CFrame.lookAt(focus + Vector3.new(0, 0, distance), focus)
	camera.Parent = view
	view.CurrentCamera = camera
	animate(copy, animation)
	return true
end

function PlayerView.Show(view: Instance?, portrait: Instance?, userId: number, animation: string): () -> ()
	local made: { Instance } = {}
	local gone = false
	local shown = false
	local function clear()
		if view and view:IsA("ViewportFrame") then
			view.CurrentCamera = nil
		end
		for _, instance in made do
			instance:Destroy()
		end
		table.clear(made)
	end
	if view and view:IsA("ViewportFrame") then
		local ok, result = pcall(show3D, view, userId, animation, made)
		shown = ok and result == true
		if not shown then
			clear()
		end
		if not ok then
			warn(`[PlayerView] avatar de {userId} : {result} (portrait à la place)`)
		end
		view.Visible = shown
	end
	if portrait and portrait:IsA("ImageLabel") then
		portrait.Visible = false
		if not shown then
			task.spawn(function()
				local ok, url = pcall(function(): string
					return (Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150))
				end)
				if ok and type(url) == "string" and url ~= "" and not gone then
					portrait.Image = url
					portrait.Visible = true
				end
			end)
		end
	end
	return function()
		gone = true
		clear()
	end
end

return PlayerView

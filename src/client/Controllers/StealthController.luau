--!strict
-- StealthController (client, L-616 ; Cantin 05/12 : braquage sous surveillance, Features.StoreStealth côté serveur).
--
-- Image assombrie pour le seul joueur entré dans un magasin PNJ : le serveur (StoreHeistService.StealthStep) pose sur
-- son Player l'attribut StealthStore (StoreId) tant qu'il est entré, vivant et dans le volume Bounds ; ce client met
-- alors un ColorCorrectionEffect sur SA caméra (Workspace.CurrentCamera) et l'amène en Guards.Stealth.Darkness.FadeIn s
-- aux valeurs d'aperçu (Brightness, Contrast, Saturation, TintColor). Attribut retiré (sortie, capture, mort,
-- réapparition) : retour au neutre en FadeOut s, puis l'effet est détruit. Le monde (Lighting, jour et nuit) n'est
-- jamais touché : à la sortie, le joueur retrouve l'ambiance réelle du moment, nuit comprise. Les autres joueurs ne
-- voient rien. Pendant la cinématique d'ouverture (RevealProtected), l'image revient au neutre (V0, pour l'objet).
-- Rien n'est décidé ici ; la lecture du danger tient aussi par le faisceau et le « ? » si l'effet est faible.
-- Cantin (06/12, Features.StealthLightOnCarry) : dès qu'il porte un objet (attribut Carrying de CarryService, posé à la
-- prise de l'objet sorti du colis), l'image revient au neutre en FadeOut s et le reste tant qu'il porte, même dans le
-- magasin. Fait ici et pas dans StoreHeistService.StealthStep : l'attribut StealthStore sert aussi au tuto, à la
-- musique et au chrono caché, qui ne doivent pas changer. Interrupteur coupé : comme avant.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Guards = require(Shared:WaitForChild("Config"):WaitForChild("Guards")) :: any

local ATTRIBUTE = "StealthStore" -- StoreHeistService.Stealth.Attribute
local PROTECTED_ATTRIBUTE = "RevealProtected" -- Shared/ShelfOpenState.ProtectedAttribute
local CARRYING_ATTRIBUTE = "Carrying" -- CarryService, sur le Player (rareté de l'objet porté)
local LIGHT_ON_CARRY_SWITCH = "StealthLightOnCarry"
local EFFECT_NAME = "StealthDarkness"

local player = Players.LocalPlayer

local StealthController = {}

local effect: ColorCorrectionEffect? = nil
local tween: Tween? = nil
local dark = false

local function config(): any
	local stealth = Guards.Stealth
	return if stealth then stealth.Darkness else nil
end

-- Cantin (05/12, cône de lumière : Features.GuardLightCone) : image plus sombre, Config/Guards.LightCone.Darkness au lieu
-- des valeurs de Stealth.Darkness (fondus inchangés) ; interrupteur coupé : comme avant. Lu à l'entrée.
local function darkTarget(c: any): { [string]: any }
	local source = c
	local okCone, cone = pcall(function(): any
		local module = Shared:FindFirstChild("GuardLightCone")
		local api = if module and module:IsA("ModuleScript") then (require(module) :: any) else nil
		return if api and api.On() then (Guards :: any).LightCone.Darkness else nil
	end)
	if okCone and cone ~= nil then
		source = cone
	end
	return {
		Brightness = source.Brightness,
		Contrast = source.Contrast,
		Saturation = source.Saturation,
		TintColor = source.TintColor,
	}
end

local function neutral(): { [string]: any }
	return { Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) }
end

local function ensureEffect(): ColorCorrectionEffect?
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return nil
	end
	local current = effect
	if current and current.Parent == camera then
		return current
	end
	if current then
		current:Destroy()
	end
	local created = Instance.new("ColorCorrectionEffect")
	created.Name = EFFECT_NAME
	for key, value in neutral() do
		(created :: any)[key] = value
	end
	created.Parent = camera
	effect = created
	return created
end

local function apply(want: boolean)
	local c = config()
	if c == nil or want == dark then
		return
	end
	dark = want
	if tween then
		tween:Cancel()
		tween = nil
	end
	if want then
		local target = ensureEffect()
		if target == nil then
			return
		end
		local t = TweenService:Create(target, TweenInfo.new(c.FadeIn, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), darkTarget(c))
		tween = t
		t:Play()
	else
		local target = effect
		if target == nil then
			return
		end
		local t = TweenService:Create(target, TweenInfo.new(c.FadeOut, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), neutral())
		tween = t
		t.Completed:Connect(function(state: Enum.PlaybackState)
			if state == Enum.PlaybackState.Completed and not dark and effect == target then
				target:Destroy()
				effect = nil
			end
		end)
		t:Play()
	end
end

-- Features.StealthLightOnCarry (ou …Dev dans le jeu DEV), lu à chaque appel ; module absent ou erreur : coupé.
local function lightOnCarry(): boolean
	local ok, on = pcall(function(): boolean
		local module = Shared:FindFirstChild("LiveFeatures")
		local live = if module and module:IsA("ModuleScript") then (require(module) :: any) else nil
		return live ~= nil and live.On(LIGHT_ON_CARRY_SWITCH) == true
	end)
	return ok and on == true
end

local function refresh()
	local store = player:GetAttribute(ATTRIBUTE)
	local protected = player:GetAttribute(PROTECTED_ATTRIBUTE) == true
	local carrying = player:GetAttribute(CARRYING_ATTRIBUTE) ~= nil and lightOnCarry()
	apply(type(store) == "string" and store ~= "" and not protected and not carrying)
end

function StealthController.Start()
	player:GetAttributeChangedSignal(ATTRIBUTE):Connect(refresh)
	player:GetAttributeChangedSignal(PROTECTED_ATTRIBUTE):Connect(refresh)
	player:GetAttributeChangedSignal(CARRYING_ATTRIBUTE):Connect(refresh)
	-- Nouvelle caméra (réapparition, changement de caméra) : l'effet suit, sur l'état du moment.
	Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		if effect then
			effect:Destroy()
			effect = nil
		end
		if tween then
			tween:Cancel()
			tween = nil
		end
		dark = false
		refresh()
	end)
	player.CharacterAdded:Connect(refresh)
	refresh()
end

return StealthController

--!strict
-- SpendFx (chantier de fidélité du 16/12, lot D, F-063 ; L-338 de Clément, 24/11 ; client) : la gerbe d'achat. Module
-- d'aide rangé dans Controllers/UI (le Loader ne le démarre pas). Features.SpendFxL338 / …Dev, lu à chaque achat : coupé,
-- rien ne part et rien n'est retenu (exactement comme avant).
--
-- Quand un achat est CONFIRMÉ (jamais au clic, jamais sur un refus), des copies du gabarit de Clément jaillissent du milieu
-- du bouton cliqué : UI_HUD.CashFly.SpendBit (argent du jeu) ou UI_HUD.CashFly.RobuxBit (Robux, avec son bord Edge),
-- posés par tools/clement/ui_achat_jaillit.luau. Valeurs V0 écrites par Clément dans L-338 : 10 à 14 copies, en éventail
-- vers le haut entre −160° et −20°, 300 à 520 px/s, gravité 1 400 px/s², 26 à 40 px, vie de 0,55 à 0,75 s. Ce que L-338
-- ne chiffre pas est repris de la gerbe Framewisp de Clément (UI/FramewispFx, UiMotion.AttrFx.Framewisp.Burst), sans
-- valeur neuve : rotation de départ au hasard, rotation de SpinSpeed °/s (× 0,7 à 1,3, sens au hasard), effacement à
-- partir de 40 % de la vie (courbe ^1,5). Le « −$X » SpendPop de L-338 n'est pas joué ici (sa place n'est pas donnée et
-- HudController montre déjà CashSpent) : question à Clément.
-- Les copies vont dans un calque SpendFxLayer (Frame transparent, écran entier, ZIndex du gabarit) posé dans l'écran du
-- bouton (ScreenGui ou SurfaceGui), détruit quand la dernière copie a fini. Sans gabarit, sans bouton affiché, ou avec
-- « animations réduites » : rien.
--
-- API (client) :
--   SpendFx.On() -> boolean
--   SpendFx.Ask(key, button)            au clic d'achat : retient le bouton (rien sans l'interrupteur)
--   SpendFx.Confirm(key, robux?) -> boolean   achat confirmé : gerbe depuis le bouton retenu (argent : retenu depuis
--                                        CASH_WAIT s au plus ; Robux : la fenêtre de Roblox a pu rester ouverte longtemps)
--   SpendFx.Forget(key)                 refus ou fenêtre fermée sans achat
--   SpendFx.Burst(button, robux?) -> boolean   la gerbe tout de suite
--   SpendFx.GetState() -> { Bursts, Live, Asked }   (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local UiMotion = require(Config:WaitForChild("UiMotion"))
local Motion = require(script.Parent:WaitForChild("Motion"))

local SWITCH = "SpendFxL338"
local HUD = "UI_HUD"
local FLY = "CashFly"
local CASH_BIT = "SpendBit"
local ROBUX_BIT = "RobuxBit"
local LAYER = "SpendFxLayer"
local CASH_WAIT = 5 -- s entre le clic et la confirmation du serveur (comme BUY_SOUND_WAIT de la boutique d'armes)

-- L-338 (Clément, 24/11), V0 à régler en jeu avec lui.
local COUNT_MIN, COUNT_MAX = 10, 14
local ANGLE_MIN, ANGLE_MAX = -160, -20 -- degrés, 0 = vers la droite, −90 = vers le haut
local SPEED_MIN, SPEED_MAX = 300, 520 -- px/s
local GRAVITY = 1400 -- px/s²
local SIZE_MIN, SIZE_MAX = 26, 40 -- px
local LIFE_MIN, LIFE_MAX = 0.55, 0.75 -- s
-- Repris de la gerbe Framewisp (FramewispFx.paintBit et emit) : rotation et effacement.
local SPIN = UiMotion.AttrFx.Framewisp.Burst.SpinSpeed -- °/s
local FADE_FROM = 0.4 -- part de la vie
local FADE_POWER = 1.5

type Bit = {
	frame: GuiObject,
	images: { { image: ImageLabel, base: number } },
	born: number,
	life: number,
	x0: number,
	y0: number,
	vx: number,
	vy: number,
	rot0: number,
	spin: number,
}
type Layer = { frame: Frame, bits: { Bit } }

local SpendFx = {}

local localPlayer = Players.LocalPlayer
local random = Random.new()
local layers: { Layer } = {}
local asked: { [string]: { button: GuiObject, at: number } } = {}
local bursts = 0
local live = 0
local loop: RBXScriptConnection? = nil

function SpendFx.On(): boolean
	return LiveFeatures.On(SWITCH)
end

local function template(robux: boolean): ImageLabel?
	local gui = localPlayer and localPlayer:FindFirstChild("PlayerGui")
	local hud = if gui then gui:FindFirstChild(HUD) else nil
	local fly = if hud then hud:FindFirstChild(FLY, true) else nil
	local found = if fly then fly:FindFirstChild(if robux then ROBUX_BIT else CASH_BIT) else nil
	return if found ~= nil and found:IsA("ImageLabel") then found :: ImageLabel else nil
end

local function collectorOf(object: Instance): LayerCollector?
	local current: Instance? = object.Parent
	while current ~= nil do
		if current:IsA("LayerCollector") then
			return current :: LayerCollector
		end
		current = current.Parent
	end
	return nil
end

local function reduced(): boolean
	local ok, value = pcall(Motion.IsReduced)
	return ok and value == true
end

local function paint(bit: Bit, now: number): boolean
	local t = now - bit.born
	if t >= bit.life then
		return false
	end
	local p = t / bit.life
	local fade = if p <= FADE_FROM then 0 else ((p - FADE_FROM) / (1 - FADE_FROM)) ^ FADE_POWER
	bit.frame.Position = UDim2.fromOffset(bit.x0 + bit.vx * t, bit.y0 + bit.vy * t + 0.5 * GRAVITY * t * t)
	bit.frame.Rotation = bit.rot0 + bit.spin * t
	for _, entry in bit.images do
		entry.image.ImageTransparency = entry.base + (1 - entry.base) * fade
	end
	return true
end

local function step()
	local now = os.clock()
	for index = #layers, 1, -1 do
		local layer = layers[index]
		for b = #layer.bits, 1, -1 do
			local bit = layer.bits[b]
			if layer.frame.Parent == nil or not paint(bit, now) then
				bit.frame:Destroy()
				table.remove(layer.bits, b)
				live -= 1
			end
		end
		if #layer.bits == 0 then
			layer.frame:Destroy()
			table.remove(layers, index)
		end
	end
	if #layers == 0 and loop ~= nil then
		loop:Disconnect()
		loop = nil
	end
end

function SpendFx.Burst(button: GuiObject, robux: boolean?): boolean
	if not SpendFx.On() or reduced() then
		return false
	end
	local source = template(robux == true)
	local collector = collectorOf(button)
	if source == nil or collector == nil or button.Parent == nil then
		return false
	end
	if collector:IsA("ScreenGui") and not (collector :: ScreenGui).Enabled then
		return false -- écran du bouton fermé : rien ne se verrait
	end
	local size = button.AbsoluteSize
	if size.X < 1 or size.Y < 1 then
		return false
	end
	local origin = (collector :: any).AbsolutePosition
	local ox, oy = 0, 0
	if typeof(origin) == "Vector2" then
		ox, oy = origin.X, origin.Y
	end
	local at = button.AbsolutePosition
	local cx, cy = at.X + size.X / 2 - ox, at.Y + size.Y / 2 - oy
	local frame = Instance.new("Frame")
	frame.Name = LAYER
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Size = UDim2.fromScale(1, 1)
	frame.Position = UDim2.fromScale(0, 0)
	frame.Active = false
	frame.ZIndex = source.ZIndex
	frame.Parent = collector
	local layer: Layer = { frame = frame, bits = {} }
	local now = os.clock()
	for _ = 1, random:NextInteger(COUNT_MIN, COUNT_MAX) do
		local copy = source:Clone()
		local angle = math.rad(ANGLE_MIN + (ANGLE_MAX - ANGLE_MIN) * random:NextNumber())
		local speed = SPEED_MIN + (SPEED_MAX - SPEED_MIN) * random:NextNumber()
		local side = SIZE_MIN + (SIZE_MAX - SIZE_MIN) * random:NextNumber()
		copy.Name = source.Name
		copy.AnchorPoint = Vector2.new(0.5, 0.5)
		copy.Size = UDim2.fromOffset(side, side)
		copy.Visible = true
		local images: { { image: ImageLabel, base: number } } = { { image = copy, base = source.ImageTransparency } }
		for _, inner in copy:GetDescendants() do
			if inner:IsA("ImageLabel") then
				table.insert(images, { image = inner, base = inner.ImageTransparency }) -- Edge de RobuxBit
			end
		end
		local bit: Bit = {
			frame = copy,
			images = images,
			born = now,
			life = LIFE_MIN + (LIFE_MAX - LIFE_MIN) * random:NextNumber(),
			x0 = cx,
			y0 = cy,
			vx = math.cos(angle) * speed,
			vy = math.sin(angle) * speed,
			rot0 = random:NextNumber() * 360,
			spin = SPIN * (if random:NextNumber() < 0.5 then -1 else 1) * (0.7 + random:NextNumber() * 0.6),
		}
		paint(bit, now)
		copy.Parent = frame
		table.insert(layer.bits, bit)
		live += 1
	end
	table.insert(layers, layer)
	bursts += 1
	if loop == nil then
		local heartbeat = (RunService :: any).Heartbeat
		if heartbeat ~= nil then
			loop = heartbeat:Connect(step)
		end
	end
	return true
end

function SpendFx.Ask(key: string, button: GuiObject?)
	if button == nil or not SpendFx.On() then
		return
	end
	asked[key] = { button = button :: GuiObject, at = os.clock() }
end

function SpendFx.Forget(key: string)
	asked[key] = nil
end

function SpendFx.Confirm(key: string, robux: boolean?): boolean
	local entry = asked[key]
	asked[key] = nil
	if entry == nil or (robux ~= true and os.clock() - entry.at > CASH_WAIT) then
		return false
	end
	return SpendFx.Burst(entry.button, robux)
end

function SpendFx.GetState(): { Bursts: number, Live: number, Asked: number }
	local count = 0
	for _ in asked do
		count += 1
	end
	return { Bursts = bursts, Live = live, Asked = count }
end

return SpendFx

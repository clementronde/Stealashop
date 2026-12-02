--!strict
-- RarityVeil (client, L-567 point 1 ; chef UI 29/11, « l'effet premium de Break and Steal an Egg ») : voile de rareté à
-- l'éclatement du colis de l'ouverture, chez l'ouvreur seulement (Controllers/Reveal/Unbox.burst). Module d'aide
-- (sous-dossier : le Loader ne le démarre pas). Interrupteur Features.RarityVeil (partout) ou RarityVeilDev (jeu DEV,
-- Config/ProductIds.IsDev) ; réglages Config/Unbox.New.RarityVeil.
--   - écran de Clément UI_RarityVeil (ScreenGui, Enabled false au repos), enfant Veil (ImageLabel plein écran) : Enabled
--     true, Veil.ImageColor3 = la couleur de la rareté (Config/Rarities ; Secret : ses RainbowColors l'une après l'autre),
--     ImageTransparency de 1 à Peak en In s (Quad Out), tenu Hold s, de retour à 1 en Out s (Quad In), puis Enabled false ;
--   - seulement à partir de la rareté From, ou de celle de l'attribut VeilFrom de l'écran s'il est posé (Id ou nom affiché
--     d'une rareté ; illisible : From) ;
--   - deux éclatements de suite : le voile repart de sa transparence du moment, l'écran reste allumé ;
--   - écran ou Veil absent, image pas encore publiée (Image vide) ou interrupteur coupé : rien, sans erreur ;
--   - animations réduites (Settings.VfxReduced ou « Réduire les mouvements » de Roblox) : simple fondu (linéaire, couleur
--     fixe).
-- Active() : un voile est en cours (Reveal/Unbox n'allume pas UI_Unbox.EdgeGlow par-dessus).

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Rarities = require(Config:WaitForChild("Rarities"))
local VEIL = require(Config:WaitForChild("Unbox")).New.RarityVeil

local RarityVeil = {}

type Run = {
	screen: ScreenGui,
	image: ImageLabel,
	t: number,
	from: number, -- ImageTransparency au départ (1, ou celle du voile en cours)
	colors: { Color3 },
	reduced: boolean,
}

local current: Run? = nil
local connection: RBXScriptConnection? = nil

local function featureOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local Features = require(Config:WaitForChild("Features")) :: any
		if Features[name] == true then
			return true
		end
		if Features[name .. "Dev"] ~= true then
			return false
		end
		local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
		return ProductIds.IsDev == true
	end)
	return ok and on == true
end

local function reduced(): boolean
	local ok, value = pcall(function(): any
		local Settings = require(Config:WaitForChild("Settings")) :: any
		if Settings.VfxReduced(Players.LocalPlayer) then
			return true
		end
		return (GuiService :: any).ReducedMotionEnabled
	end)
	return ok and value == true
end

-- Rareté par son Id (« Rare ») ou son nom affiché, sans tenir compte des majuscules ; nil sinon.
local function rarityNamed(name: any): Rarities.Rarity?
	if type(name) ~= "string" then
		return nil
	end
	local found = Rarities.ById[name]
	if found then
		return found
	end
	local lower = string.lower(name)
	for _, rarity in Rarities.List do
		if string.lower(rarity.Id) == lower or string.lower(rarity.DisplayName) == lower then
			return rarity
		end
	end
	return nil
end

-- Rang à partir duquel le voile joue : l'attribut VeilFrom de l'écran, sinon From.
local function threshold(screen: ScreenGui): number
	local fromAttribute = rarityNamed(screen:GetAttribute(VEIL.FromAttribute))
	if fromAttribute then
		return fromAttribute.Order
	end
	local fromConfig = rarityNamed(VEIL.From)
	return if fromConfig then fromConfig.Order else math.huge
end

local function total(): number
	return math.max(VEIL.In, 0) + math.max(VEIL.Hold, 0) + math.max(VEIL.Out, 0)
end

local function transparencyAt(run: Run): number
	local t = run.t
	local fadeIn, hold, fadeOut = math.max(VEIL.In, 0), math.max(VEIL.Hold, 0), math.max(VEIL.Out, 0)
	if t < fadeIn then
		local x = t / fadeIn
		local e = if run.reduced then x else 1 - (1 - x) * (1 - x)
		return run.from + (VEIL.Peak - run.from) * e
	elseif t < fadeIn + hold then
		return VEIL.Peak
	elseif t < fadeIn + hold + fadeOut then
		local x = (t - fadeIn - hold) / fadeOut
		local e = if run.reduced then x else x * x
		return VEIL.Peak + (1 - VEIL.Peak) * e
	end
	return 1
end

-- Arc-en-ciel : les couleurs l'une après l'autre sur toute la durée du voile, en fondu.
local function colorAt(run: Run): Color3
	local colors = run.colors
	if #colors <= 1 then
		return colors[1]
	end
	local p = math.clamp(run.t / math.max(total(), 1e-3), 0, 1) * (#colors - 1)
	local index = math.min(math.floor(p) + 1, #colors - 1)
	return colors[index]:Lerp(colors[index + 1], p - (index - 1))
end

local function stop()
	local run = current
	current = nil
	local link = connection
	connection = nil
	if link then
		link:Disconnect()
	end
	if run then
		pcall(function()
			run.image.ImageTransparency = 1
			run.screen.Enabled = false
		end)
	end
end

local function step(dt: number)
	local run = current
	if run == nil then
		stop()
		return
	end
	if run.image.Parent == nil or run.screen.Parent == nil then
		stop()
		return
	end
	run.t += dt
	if run.t >= total() then
		stop()
		return
	end
	run.image.ImageTransparency = transparencyAt(run)
	run.image.ImageColor3 = colorAt(run)
end

function RarityVeil.Active(): boolean
	return current ~= nil
end

-- Voile de la rareté `rarity` (chez l'ouvreur). true s'il joue.
function RarityVeil.Play(rarity: string): boolean
	if not featureOn("RarityVeil") then
		return false
	end
	local info = Rarities.ById[rarity]
	local player = Players.LocalPlayer
	local gui = if player then player:FindFirstChildOfClass("PlayerGui") else nil
	local screen = if gui then gui:FindFirstChild(VEIL.Screen) else nil
	if info == nil or screen == nil or not screen:IsA("ScreenGui") then
		return false
	end
	local image = screen:FindFirstChild(VEIL.Image, true)
	if image == nil or not image:IsA("ImageLabel") or image.Image == "" then
		return false
	end
	if info.Order < threshold(screen) then
		return false
	end
	local calm = reduced()
	local rainbow = info.RainbowColors
	local colors: { Color3 } = if not calm and rainbow and #rainbow > 0 then table.clone(rainbow) else { info.Color }
	local previous = current
	local from = 1
	if previous and previous.image == image then
		from = image.ImageTransparency -- deux de suite : on repart d'où il en est, sans l'éteindre
	elseif previous then
		stop()
	end
	current = {
		screen = screen,
		image = image,
		t = 0,
		from = math.clamp(from, 0, 1),
		colors = colors,
		reduced = calm,
	}
	image.ImageColor3 = colors[1]
	image.ImageTransparency = from
	screen.Enabled = true
	if connection == nil then
		connection = RunService.RenderStepped:Connect(step)
	end
	return true
end

return RarityVeil

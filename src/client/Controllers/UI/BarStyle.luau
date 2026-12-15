--!strict
-- BarStyle (client, L-853, Clément 13/12 : « toutes les barres du jeu au même style que la barre de PV », UI-022) : pose la
-- recette de la barre de PV (Config/BarStyle) sur une barre CRÉÉE PAR LE CODE. Module d'aide (sous-dossier UI : le Loader
-- ne le démarre pas). Derrière Features.BarsHpStyle (partout) ou BarsHpStyleDev (jeu DEV, TEST, LAB), lu à chaque appel ;
-- coupé : rien n'est touché, la barre reste exactement comme avant. Jamais appelé sur une barre de Clément (StarterGui,
-- Assets/UI) : son script ui022_barres_style_pv.luau s'en charge.
--
-- API (client) :
--   BarStyle.On() -> boolean
--   BarStyle.Track(track)     piste : fond bleu nuit, bord sombre fin (UIStroke, FixedSize), aucun coin
--   BarStyle.Fill(fill)       remplissage : dégradé lime vertical, reflet FillGloss, aucun coin
--   BarStyle.Apply(track, fill?)   les deux ; rend true si le style est posé (interrupteur allumé)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Style = require(Shared:WaitForChild("Config"):WaitForChild("BarStyle"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) :: any

local BarStyle = {}

function BarStyle.On(): boolean
	return LiveFeatures.On("BarsHpStyle") == true
end

local function dropCorners(object: Instance)
	for _, child in object:GetChildren() do
		if child:IsA("UICorner") then
			child:Destroy()
		end
	end
end

function BarStyle.Track(track: GuiObject)
	track.BackgroundColor3 = Style.TrackColor
	track.BackgroundTransparency = Style.TrackTransparency
	track.BorderSizePixel = 0
	dropCorners(track)
	local stroke = track:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	stroke.Color = Style.StrokeColor
	stroke.Transparency = 0
	stroke.Thickness = Style.ScreenStrokePx
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	stroke.Parent = track
end

function BarStyle.Fill(fill: GuiObject)
	fill.BackgroundColor3 = Color3.new(1, 1, 1) -- la couleur vient du dégradé
	fill.BackgroundTransparency = 0
	fill.BorderSizePixel = 0
	dropCorners(fill)
	local gradient = fill:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = Style.FillGradient
	gradient.Parent = fill
	local found = fill:FindFirstChild(Style.GlossName)
	local frame: Frame
	if found ~= nil and found:IsA("Frame") then
		frame = found :: Frame
	else
		frame = Instance.new("Frame")
		frame.Name = Style.GlossName
	end
	frame.Position = UDim2.fromScale(0, 0)
	frame.Size = UDim2.fromScale(1, Style.GlossHeight)
	frame.BackgroundColor3 = Style.GlossColor
	frame.BackgroundTransparency = 0
	frame.BorderSizePixel = 0
	frame.ZIndex = fill.ZIndex
	local glossGradient = frame:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
	glossGradient.Rotation = 90
	glossGradient.Transparency = Style.GlossTransparency
	glossGradient.Parent = frame
	frame.Parent = fill
end

function BarStyle.Apply(track: GuiObject?, fill: GuiObject?): boolean
	if not BarStyle.On() then
		return false
	end
	if track then
		BarStyle.Track(track)
	end
	if fill then
		BarStyle.Fill(fill)
	end
	return true
end

return BarStyle

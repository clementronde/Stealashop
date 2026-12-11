--!strict
-- Carry/WeightLabel (serveur, L-755 point 3b, Cantin 11/12) : module d'aide de CarryService (sous-dossier : le Loader ne
-- le démarre pas). Interrupteur Features.CarryWeightLabel (PROD) / CarryWeightLabelDev (DEV et TEST).
--
-- Clément (11/12) : le poids de l'objet doit se voir sur l'objet porté pendant la poursuite. CarryService écrit déjà le
-- poids (ItemWeight.Format, « 12.5 kg ») dans l'élément facultatif Weight de BB_Carry ; quand cet élément n'est pas livré
-- (ou que l'étiquette est le repli du code), rien ne s'affichait. Ici : un TextLabel de repli nommé Weight, construit par
-- le code au-dessus de l'étiquette (aucun visuel de Clément modifié ; BB_Carry livré avec son Weight : rien ne change).
-- L'étiquette vit tant que l'objet est porté (jusqu'à la zone safe) et est répliquée à tous les joueurs proches.
--
-- API :
--   WeightLabel.Add(gui, text) -> boolean   true si le repli a été ajouté

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Find = require(Shared.Contract.Find) :: any
local WeightConfig = require(Shared.Config.Weight) :: any
local Switch = require(script.Parent.Parent.Guard.Switch) :: any

local SWITCH = "CarryWeightLabel"
local STROKE = Color3.fromHex("#1B1B24")

local WeightLabel = {}

function WeightLabel.On(): boolean
	return Switch.On(SWITCH)
end

function WeightLabel.Add(gui: BillboardGui, text: string?): boolean
	if text == nil or text == "" or not WeightLabel.On() then
		return false
	end
	if Find.path(gui, WeightConfig.Field) ~= nil then
		return false -- l'élément de Clément existe : CarryService l'a rempli
	end
	local label = Instance.new("TextLabel")
	label.Name = WeightConfig.Field
	label.AnchorPoint = Vector2.new(0.5, 1) -- au-dessus de l'étiquette
	label.Position = UDim2.fromScale(0.5, 0)
	label.Size = UDim2.fromScale(0.8, 0.45) -- V0 proposé (Cantin, 11/12)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = STROKE
	label.Text = text
	label.Parent = gui
	return true
end

return WeightLabel

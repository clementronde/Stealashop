--!strict
-- Guard/GlassMark (serveur, L-933 / L-931, Clément 16/12 : « le vigile ne se retourne pas » à la casse de la vitrine ; au
-- plus un « ? » au-dessus de sa tête) : module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas).
-- Interrupteur Features.GuardNoTurnOnGlass / …Dev (Guard/Switch, lu à chaque appel). Allumé : GuardService._InspectObserve
-- ne lance plus le regard vers la vitrine cassée (Guard/Inspect.Noise) et appelle Show à la place.
-- « ? » : copie du BillboardGui facultatif BB_GuardSuspicious de Clément (ReplicatedStorage/Assets/UI, comme les autres BB_*),
-- posée dans la Head du vigile telle que Clément l'a réglée (taille, décalage, AlwaysOnTop : rien n'est touché), retirée
-- après Guards.Inspect.NoiseMarkTime s. Absent : rien n'est créé (le vigile ne réagit simplement pas).
--
-- API :
--   GlassMark.On() -> boolean
--   GlassMark.Show(model) -> boolean      true : un « ? » posé (copie de BB_GuardSuspicious)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = (ReplicatedStorage :: any).Shared.Config
local Guards = require(Config.Guards) :: any
local Switch = require(script.Parent.Switch)

local SWITCH = "GuardNoTurnOnGlass"
local NAME = "BB_GuardSuspicious"

local GlassMark = {}

GlassMark.Name = NAME

function GlassMark.On(): boolean
	return Switch.On(SWITCH)
end

local function template(): BillboardGui?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local ui = if assets then assets:FindFirstChild("UI") else nil
	local found = if ui then ui:FindFirstChild(NAME) else nil
	return if found ~= nil and found:IsA("BillboardGui") then found else nil
end

function GlassMark.Show(model: Model): boolean
	local source = template()
	local head = model:FindFirstChild("Head")
	if source == nil or head == nil or not head:IsA("BasePart") then
		return false
	end
	local old = head:FindFirstChild(NAME)
	if old ~= nil then
		old:Destroy()
	end
	local copy = source:Clone()
	copy.Parent = head
	local seconds = Guards.Inspect and Guards.Inspect.NoiseMarkTime
	task.delay(if type(seconds) == "number" and seconds > 0 then seconds else 1.5, function()
		if copy.Parent ~= nil then
			copy:Destroy()
		end
	end)
	return true
end

return GlassMark

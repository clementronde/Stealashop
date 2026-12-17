--!strict
-- Guard/GlassMark (serveur, L-933 / L-931, Clément 16/12 : « le vigile ne se retourne pas » à la casse de la vitrine ; au
-- plus un « ? » au-dessus de sa tête) : module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas).
-- Interrupteur Features.GuardNoTurnOnGlass / …Dev (Guard/Switch, lu à chaque appel). Allumé : GuardService._InspectObserve
-- ne lance plus le regard vers la vitrine cassée (Guard/Inspect.Noise) et appelle Show à la place.
-- « ? » : copie du BillboardGui facultatif BB_GuardSuspicious de Clément (ReplicatedStorage/Assets/UI, comme les autres BB_*),
-- posée dans la Head du vigile telle que Clément l'a réglée (taille, décalage, AlwaysOnTop : rien n'est touché), retirée
-- après Guards.Inspect.NoiseMarkTime s. Absent : rien n'est créé (le vigile ne réagit simplement pas).
-- Cantin 17/12 tard (« quand on casse la vitrine, le vigile ne doit plus regarder vers la vitrine qui est cassée, il doit
-- continuer sa ronde comme d'habitude ») : Features.GuardRoundPastGlass / …Dev, lu à chaque pause. La casse ne le faisait
-- déjà plus réagir (ci-dessus), mais sa ronde de jour (Guard/DayPatrol, a518) le tourne vers la vitrine à chaque pause :
-- vitrine cassée, le voleur est juste devant, sur le seuil surveillé (GuardConeEdgeFix), et ce pivot le repérait. Allumé,
-- vitrine cassée (attribut Broken de `Window`) : à la pause, il tourne le dos à la vitrine (vers l'intérieur) au lieu de la
-- regarder, puis vers le point suivant comme avant, y compris pour une pause commencée avant la casse (GuardService,
-- patrolStep) ; vitrine intacte ou refaite : la pause d'avant. Coupé : la pause d'avant, toujours.
--
-- API :
--   GlassMark.On() -> boolean
--   GlassMark.Show(model) -> boolean      true : un « ? » posé (copie de BB_GuardSuspicious)
--   GlassMark.PastGlass(store) -> boolean true : GuardRoundPastGlass allumé et la vitrine `Window` du magasin cassée

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = (ReplicatedStorage :: any).Shared.Config
local Guards = require(Config.Guards) :: any
local Find = require((ReplicatedStorage :: any).Shared.Contract.Find) :: any
local Switch = require(script.Parent.Switch)

local SWITCH = "GuardNoTurnOnGlass"
local ROUND_SWITCH = "GuardRoundPastGlass" -- Cantin 17/12 tard : vitrine cassée, plus de regard vers elle à la pause
local WINDOW = "Window" -- la vitrine (Contract/Models)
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

-- Vitrine de chaque magasin, cherchée une fois (false sans) : PastGlass est lu à chaque pas d'une pause.
local windows: { [Model]: Instance | false } = setmetatable({}, { __mode = "k" }) :: any

function GlassMark.PastGlass(store: Model): boolean
	if not Switch.On(ROUND_SWITCH) then
		return false
	end
	local window = windows[store]
	if window == nil then
		window = Find.path(store, WINDOW) or false
		windows[store] = window
	end
	return window ~= false and (window :: Instance):GetAttribute("Broken") == true
end

return GlassMark

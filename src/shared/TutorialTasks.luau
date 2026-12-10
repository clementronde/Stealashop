--!strict
-- Liste des tâches du tutoriel (vague 60, a197 ; Cantin : « je savais pas qu'est-ce qu'il fallait qu'on fasse, où on
-- en était et pourquoi on faisait ça »). ReplicatedStorage/Shared/TutorialTasks, sans état, lu par TutorialController
-- (et les bancs). Textes : Config/Tutorial.Tasks (but, raison) et Config/Tutorial.Todos (ce qu'il faut faire,
-- progression) ; progression : have et need envoyés par le serveur avec l'étape (remote TutorialStep).
--
--   TutorialTasks.TaskIndex(step) -> number?      tâche de cette étape (nil : étape 0 ou inconnue)
--   TutorialTasks.Line(step, have?, need?) -> string?
--       ce qu'il faut faire : le texte Need rempli (« Earn cash: $100 / $300 to buy the Wrench ») tant que
--       have < need, sinon le texte Do (« Go to the Weapon Shop and buy it »)
--   TutorialTasks.Rows(step, have?, need?) -> { Row }
--       lignes à montrer : les tâches faites (cochées), la tâche en cours (Line, Why), puis TasksAhead tâches à
--       venir ; TasksMax lignes au plus (les tâches faites les plus anciennes partent d'abord)
--   TutorialTasks.Compact(step, have?, need?) -> string?
--       une ligne pour l'élément de texte de la bulle, tant que Clément n'a pas de panneau Tasks :
--       « Buy the Wrench (5/10): Earn cash: $100 / $300 to buy the Wrench »
--   TutorialTasks.Progress(step, have?, need?) -> string?
--       L-603 : la progression seule (« 4s / 10s »), pour l'objectif en une ligne ; nil si finie ou sans texte Need
--   TutorialTasks.Todo(step) -> Todo?   la ligne de Config/Tutorial.Todos de l'étape (tuto v3 : V3.Todos d'abord)
--   TutorialTasks.Bubble(step) -> string?   la bulle de l'étape (tuto v3 : V3.Bubbles d'abord)
--   Tuto v3 (Cantin 05/12, Config/Tutorial.V3On) : tâches V3.Tasks (sans « Reach Zone 2 ») et textes V3, relus à chaque appel.
--   Auras retirées (L-645, Features.AurasRemoved : Config/AuraMerge, relu à chaque appel) : sans la tâche de l'étape
--   Tutorial.AuraStep (« Buy an Aura »), sautée par le serveur.
--   Sans boutique du bot (Cantin 10/12 au soir, Features.BotShop = false : Config/Tutorial.BotShopOn, relu à chaque appel) :
--   sans les tâches des étapes du bot (Tutorial.BotSteps), numéros resserrés.

local Tutorial = require(script.Parent.Config.Tutorial)
local Format = require(script.Parent.Format)

-- L-645 : Config/AuraMerge, chargé s'il est là (bancs à liste de modules fixe : la liste d'avant).
local AuraMerge: any = (function(): any
	local ok, result = pcall(function(): any
		local module = script.Parent.Config:FindFirstChild("AuraMerge")
		return if module ~= nil then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end)()

export type Row = {
	Index: number, -- numéro de la tâche (1 à #Tasks)
	Id: string,
	Goal: string,
	Why: string,
	Done: boolean,
	Current: boolean,
	Line: string?, -- tâche en cours seulement
}

local TutorialTasks = {}

-- Étape → numéro de sa tâche, pour une liste de tâches.
local function indexOf(tasks: { Tutorial.Task }): { [number]: number }
	local byStep: { [number]: number } = {}
	for index, task in tasks do
		for _, step in task.Steps do
			byStep[step] = index
		end
	end
	return byStep
end
local byStepV2 = indexOf(Tutorial.Tasks)
local byStepV3 = indexOf(Tutorial.V3.Tasks)

-- L-645 : les mêmes listes sans la tâche de l'étape de l'aura (Tutorial.AuraStep), pour les auras retirées.
local function withoutAura(tasks: { Tutorial.Task }): { Tutorial.Task }
	local kept: { Tutorial.Task } = {}
	for _, task in tasks do
		if not (#task.Steps == 1 and task.Steps[1] == Tutorial.AuraStep) then
			table.insert(kept, task)
		end
	end
	return kept
end
local tasksV2NoAura = withoutAura(Tutorial.Tasks)
local tasksV3NoAura = withoutAura(Tutorial.V3.Tasks)
local byStepV2NoAura = indexOf(tasksV2NoAura)
local byStepV3NoAura = indexOf(tasksV3NoAura)

-- Cantin (10/12 au soir, Features.BotShop = false : Config/Tutorial.BotShopOn) : une liste sans les tâches faites seulement
-- des étapes du bot (Tutorial.BotSteps : « Rob another shop », « Bring the stolen item home ») ; les numéros se resserrent.
local function withoutBot(tasks: { Tutorial.Task }): { Tutorial.Task }
	local botSteps = Tutorial.BotSteps
	local kept: { Tutorial.Task } = {}
	for _, task in tasks do
		local botOnly = #task.Steps > 0
		for _, step in task.Steps do
			if not botSteps[step] then
				botOnly = false
			end
		end
		if not botOnly then
			table.insert(kept, task)
		end
	end
	return kept
end
type List = { tasks: { Tutorial.Task }, byStep: { [number]: number } }
local function list(tasks: { Tutorial.Task }): List
	return { tasks = tasks, byStep = indexOf(tasks) }
end
local noBotLists: { [string]: List } = {
	V2 = list(withoutBot(Tutorial.Tasks)),
	V3 = list(withoutBot(Tutorial.V3.Tasks)),
	V2NoAura = list(withoutBot(tasksV2NoAura)),
	V3NoAura = list(withoutBot(tasksV3NoAura)),
}

-- Boutique du bot dans ce jeu ? (Config/Tutorial.BotShopOn ; absent de Features : oui)
local function botShopOn(): boolean
	return Tutorial.BotShopOn() ~= false
end

-- Tâches et index du tuto en cours (v3 ou celui d'aujourd'hui ; L-645 : sans l'aura quand elles sont retirées ; Cantin
-- 10/12 : sans les tâches du bot quand sa boutique n'existe plus).
local function active(): ({ Tutorial.Task }, { [number]: number })
	local noAura = AuraMerge ~= nil and AuraMerge.On() == true
	local v3 = Tutorial.V3On()
	if not botShopOn() then
		local found = noBotLists[(if v3 then "V3" else "V2") .. (if noAura then "NoAura" else "")]
		return found.tasks, found.byStep
	end
	if v3 then
		if noAura then
			return tasksV3NoAura, byStepV3NoAura
		end
		return Tutorial.V3.Tasks, byStepV3
	end
	if noAura then
		return tasksV2NoAura, byStepV2NoAura
	end
	return Tutorial.Tasks, byStepV2
end

function TutorialTasks.TaskIndex(step: number): number?
	local _, byStep = active()
	return byStep[step]
end

function TutorialTasks.Todo(step: number): Tutorial.Todo?
	if Tutorial.V3On() then
		local todo = Tutorial.V3.Todos[step]
		if todo then
			return todo
		end
	end
	return Tutorial.Todos[step]
end

function TutorialTasks.Bubble(step: number): string?
	if Tutorial.V3On() then
		local text = Tutorial.V3.Bubbles[step]
		if text then
			return text
		end
	end
	local def = Tutorial.Steps[step]
	return if def then def.Bubble else nil
end

local function finite(value: any): number?
	if type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge then
		return value
	end
	return nil
end

local function formatValue(value: number, kind: string?): string
	value = math.max(0, value)
	if kind == "Money" then
		return Format.money(math.floor(value))
	elseif kind == "Seconds" then
		return `{math.floor(value)}s`
	elseif kind == "Time" then
		local seconds = math.ceil(value)
		return string.format("%d:%02d", seconds // 60, seconds % 60)
	end
	return Format.short(math.floor(value))
end

function TutorialTasks.Line(step: number, have: number?, need: number?): string?
	local todo = TutorialTasks.Todo(step)
	if todo == nil then
		return nil
	end
	local h, n = finite(have), finite(need)
	local template = todo.Need
	if template and h and n and n > 0 and h < n then
		local kind = todo.NeedFormat
		local values: { [string]: string } = {
			["{have}"] = formatValue(h, kind),
			["{need}"] = formatValue(n, kind),
			["{left}"] = formatValue(n - h, kind),
		}
		return (string.gsub(template, "{%a+}", values))
	end
	return todo.Do
end

-- L-603 (Features.TutorialV2) : la progression seule, « 4s / 10s » ou « $100 / $300 », tant que have < need et que
-- l'étape a un texte Need ; sinon nil.
function TutorialTasks.Progress(step: number, have: number?, need: number?): string?
	local todo = TutorialTasks.Todo(step)
	local h, n = finite(have), finite(need)
	if todo == nil or todo.Need == nil or h == nil or n == nil or n <= 0 or h >= n then
		return nil
	end
	return `{formatValue(h, todo.NeedFormat)} / {formatValue(n, todo.NeedFormat)}`
end

function TutorialTasks.Rows(step: number, have: number?, need: number?): { Row }
	local tasks, byStep = active()
	local current = byStep[step]
	local rows: { Row } = {}
	if current == nil then
		return rows
	end
	local last = math.min(#tasks, current + Tutorial.TasksAhead)
	local first = math.max(1, last - Tutorial.TasksMax + 1)
	first = math.min(first, current) -- la tâche en cours est toujours montrée
	for index = first, last do
		local task = tasks[index]
		table.insert(rows, {
			Index = index,
			Id = task.Id,
			Goal = task.Goal,
			Why = task.Why,
			Done = index < current,
			Current = index == current,
			Line = if index == current then TutorialTasks.Line(step, have, need) else nil,
		})
	end
	return rows
end

function TutorialTasks.Compact(step: number, have: number?, need: number?): string?
	local tasks, byStep = active()
	local current = byStep[step]
	if current == nil then
		return nil
	end
	local task = tasks[current]
	local line = TutorialTasks.Line(step, have, need)
	local head = `{task.Goal} ({current}/{#tasks})`
	return if line then `{head}: {line}` else head
end

return TutorialTasks

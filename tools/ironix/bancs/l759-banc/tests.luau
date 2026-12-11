-- Banc l759 (11/12, L-759) : la révélation « façon œuf » (L-706) a la place de jouer ses étapes sans animation Grow<Classe>.
-- SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh. En-tête (check, src, config) repris du banc l725.

local checks, fails = 0, 0

local function check(cond: any, label: string)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end

local function near(a: any, b: number, eps: number?): boolean
	return type(a) == "number" and math.abs(a - b) <= (eps or 1e-6)
end

local function src(name: string): string
	local s = SOURCES[name]
	assert(type(s) == "string", "source absente : " .. name)
	return s
end

local function at(name: string, needle: string): number
	local a = string.find(src(name), needle, 1, true)
	return a or -1
end

local function color(...: any): any
	return { ... }
end
Color3 = { fromHex = color, new = color, fromRGB = color }
local function vec(x: number, y: number, z: number): any
	return { X = x, Y = y, Z = z }
end
Vector3 = { new = vec, zero = vec(0, 0, 0) }
CFrame = { new = function(...: any): any
	return { ... }
end }

------------------------------------------------------------------------------
-- Vrais modules (faux script.Parent)
------------------------------------------------------------------------------

local DEEP = (assert(loadstring(src("shared/Config/DeepFreeze.luau"), "DeepFreeze")) :: any)()
local loaded: { [string]: any } = { DeepFreeze = DEEP }

local function config(name: string): any
	local chunk = assert(loadstring("local script, require = ...\n" .. src("shared/Config/" .. name .. ".luau"), name)) :: any
	local parent = {}
	setmetatable(parent, {
		__index = function(_, key)
			if key == "FindFirstChild" then
				return function(): any
					return nil
				end
			end
			return key
		end,
	})
	return chunk({ Parent = parent }, function(x: any): any
		if loaded[x] == nil then
			loaded[x] = config(x)
		end
		return loaded[x]
	end)
end

local RevealCfg = config("Reveal")
local UnboxCfg = config("Unbox")
local Fallback = RevealCfg.Fallback
local Vfx = UnboxCfg.RevealVfx
local Logic = (assert(loadstring(src("client/Controllers/Reveal/Logic.luau"), "Logic")) :: any)()
local GrowPlan = (assert(loadstring(src("client/Controllers/Reveal/GrowPlan.luau"), "GrowPlan")) :: any)()
local RevealGrow = (assert(loadstring("local script, require = ...\n" .. src("client/Controllers/Reveal/RevealGrow.luau"), "RevealGrow")) :: any)(
	{ Parent = { WaitForChild = function()
		return "GrowPlan"
	end } },
	function(x: any): any
		assert(x == "GrowPlan", "require inattendu : " .. tostring(x))
		return GrowPlan
	end
)

local CLASSES = { "Small", "Large", "Colossal" }
local WANT_STEPS = { Small = 3, Large = 4, Colossal = 6 }

------------------------------------------------------------------------------
-- A. Fenêtre de Grow à Top (GrowPlan.window, Config/Unbox.RevealVfx.GrowWindow)
------------------------------------------------------------------------------

check(type(GrowPlan.window) == "function" and type(RevealGrow.Window) == "function", "A0 GrowPlan.window et RevealGrow.Window existent")
check(type(Vfx.GrowWindow) == "table", "A1 Config/Unbox.RevealVfx.GrowWindow existe")

-- Ce que fait RevealController (après Begin) : base = repli de la classe ; fenêtre plus longue : chronologie refaite.
local function timelineFor(class: string): (any, number, number)
	local timeline = Logic.fallback(Fallback, class)
	local base = timeline.Grow.Top - timeline.Grow.Grow
	local state = RevealGrow.Begin({
		Config = Vfx, Templates = nil, Folder = {}, LowEnd = true, Reduced = false, Weight = 10,
		Format = tostring, RarityColor = function()
			return nil
		end, SizeWord = nil, View = nil,
	})
	local window = RevealGrow.Window(state, class, base)
	if window > base then
		timeline = Logic.fallback(setmetatable({ GrowTime = { Small = window, [class] = window } }, { __index = Fallback }), class)
	end
	return timeline, base, window
end

for _, class in CLASSES do
	local timeline, base, window = timelineFor(class)
	local before = GrowPlan.build(Vfx, 3140, base)
	print(`INFO {class} : repli {base} s → {before and #before.Steps} étape(s) avant L-759 ; fenêtre {window} s`)
	check(near(base, Fallback.GrowTime[class]), `A2 {class} : base = Fallback.GrowTime ({base} s)`)
	check(window > base, `A3 {class} : fenêtre rallongée ({base} → {window} s)`)
	check(near(timeline.Grow.Top - timeline.Grow.Grow, window), `A4 {class} : Top à la fin de la fenêtre`)
	check(near(timeline.Grow.Land, window + Fallback.LandHold[class]) and near(timeline.GrowEnd, timeline.Grow.Land), `A5 {class} : Land et fin d'étape décalés d'autant`)
	if Logic.breaksCeiling(class) then
		check(near(timeline.Grow.Explode, window * Fallback.ExplodeAt), `A6 {class} : Explode à ExplodeAt de la fenêtre`)
	end
	check(near(timeline.Open.Open, Fallback.OpenAt) and near(timeline.OpenEnd, Fallback.OpenEnd), `A7 {class} : étape Open inchangée`)
	local plan = GrowPlan.build(Vfx, 3140, window)
	check(plan ~= nil and #plan.Steps == WANT_STEPS[class], `A8 {class} : {WANT_STEPS[class]} étapes (pas une seule) : {plan and #plan.Steps}`)
	-- Budgets : la fin de scène tient dans ce que les plafonds lui gardent (UnboxPlan.longest : MaxSeconds − OpenEnd).
	local budget = RevealCfg.MaxSeconds[class] - Fallback.OpenEnd
	check(window + Fallback.LandHold[class] <= budget + 1e-9, `A9 {class} : Grow + Land ({window + Fallback.LandHold[class]} s) ≤ budget du plafond ({budget} s)`)
end
-- Colis offert : le serveur prend son plafond avec la classe Small, quelle que soit la classe de l'objet.
local smallBudget = RevealCfg.MaxSeconds.Small - Fallback.OpenEnd + UnboxCfg.New.ServerMargin
local colossalTail = Vfx.GrowWindow.Colossal + Fallback.LandHold.Colossal
check(colossalTail <= smallBudget, `A10 Colossal d'un colis offert : {colossalTail} s ≤ budget Small + ServerMargin ({smallBudget} s)`)
-- Replis de GrowPlan.window.
check(GrowPlan.window(Vfx, "Small", 7) == 7, "A11 une piste Grow<Classe> plus longue garde sa durée")
check(GrowPlan.window(Vfx, "Inconnue", 0.8) == Vfx.GrowWindow.Small, "A12 classe inconnue : celle de Small")
check(GrowPlan.window({}, "Small", 0.8) == 0.8, "A13 sans GrowWindow : la base")
check(GrowPlan.window({ GrowWindow = { Small = -1 } }, "Small", 0.8) == 0.8, "A14 GrowWindow illisible : la base")

------------------------------------------------------------------------------
-- B. RevealGrow joue ses étapes entre Grow et Top (boucle de repli de RevealController.stepStage)
------------------------------------------------------------------------------

-- fire(Grow) : RevealGrow.Grow(state, Top − Grow) ; fire(Top) : RevealGrow.Top ; Step à chaque image.
local function play(class: string, weight: number, old: boolean): { string }
	local timeline = if old then Logic.fallback(Fallback, class) else (timelineFor(class))
	local state = RevealGrow.Begin({
		Config = Vfx, Templates = nil, Folder = {}, LowEnd = true, Reduced = false, Weight = weight,
		Format = tostring, RarityColor = function()
			return nil
		end, SizeWord = "COLOSSAL!", View = nil,
	})
	local times = timeline.Grow
	local fired: { [string]: boolean } = {}
	local t, dt = 0, 1 / 60
	while t <= timeline.GrowEnd + dt do
		for _, marker in Logic.markers("Grow", class) do
			if times[marker] and t >= times[marker] and not fired[marker] then
				fired[marker] = true
				if marker == "Grow" then
					RevealGrow.Grow(state, times.Top - times.Grow)
				elseif marker == "Top" then
					RevealGrow.Top(state)
				elseif marker == "Land" then
					RevealGrow.Land(state)
				end
			end
		end
		RevealGrow.Step(state, dt, nil)
		t += dt
	end
	return RevealGrow.GetState(state).Moments
end

local function count(moments: { string }, prefix: string): number
	local n = 0
	for _, m in moments do
		if string.sub(m, 1, #prefix) == prefix then
			n += 1
		end
	end
	return n
end

local function steps(moments: { string }): number
	return count(moments, "Flash:") + count(moments, "Step:")
end

local oldSmall = play("Small", 150, true)
local newSmall = play("Small", 150, false)
print(`INFO Small 150 kg, avant : {table.concat(oldSmall, " ")}`)
print(`INFO Small 150 kg, après : {table.concat(newSmall, " ")}`)
check(steps(oldSmall) == 1 and count(oldSmall, "Milestone:") == 0, "B1 avant L-759 (repli 0,8 s) : 1 étape, aucun palier (le défaut)")
check(steps(newSmall) == 3, `B2 Small 150 kg : 3 étapes jouées entre Grow et Top ({steps(newSmall)})`)
check(count(newSmall, "Milestone:") == 1, "B3 Small 150 kg : le palier 99 → 100 claque")
check(newSmall[1] == "Grow" and newSmall[#newSmall] == "Land" and table.find(newSmall, "Top") ~= nil, "B4 ordre : Grow, étapes, Top, Land")
local topAt = table.find(newSmall, "Top") :: number
check(topAt > 1 + 3, "B5 toutes les étapes avant Top")

local oldColossal = play("Colossal", 3140, true)
local newColossal = play("Colossal", 3140, false)
print(`INFO Colossal 3 140 kg, avant : {table.concat(oldColossal, " ")}`)
print(`INFO Colossal 3 140 kg, après : {table.concat(newColossal, " ")}`)
check(count(oldColossal, "Milestone:") < 2, "B6 avant L-759 (repli 2,4 s) : pas les deux paliers (le défaut)")
check(steps(newColossal) == 6 and count(newColossal, "Milestone:") == 2, `B7 Colossal 3 140 kg : 6 étapes, paliers 100 et 1 000 ({steps(newColossal)}, {count(newColossal, "Milestone:")})`)
check(count(newColossal, "Side:") == 1 and count(newColossal, "Accent:") == 1, "B8 Colossal : colonnes de côté et dernier accent")

local newLarge = play("Large", 15, false)
check(steps(newLarge) == 4 and count(newLarge, "Milestone:") == 0, `B9 Large 15 kg : 4 étapes, aucun palier ({steps(newLarge)})`)

------------------------------------------------------------------------------
-- C. Branchement dans RevealController (source)
------------------------------------------------------------------------------

local RC = "client/Controllers/RevealController.luau"
local destroy = at(RC, "if scene.grow and scene.unbox == nil then")
local window = at(RC, "local ok, window = pcall(RevealGrow.Window, scene.grow, payload.SizeClass, base)")
local rebuilt = at(RC, "scene.timeline = Logic.fallback(setmetatable({ GrowTime = growTime }, { __index = Reveal.Fallback }), payload.SizeClass)")
local pick = at(RC, "if scene.pick then\n\t\t-- L-604 : une scène de crochetage est comptée à part")
check(destroy > 0 and window > destroy and rebuilt > window and pick > rebuilt, "C1 RevealController : fenêtre lue après la nouvelle ouverture, chronologie refaite avant la suite")
check(string.find(src(RC), "if ok and type(window) == \"number\" and window > base then", 1, true) ~= nil, "C2 seulement plus longue que le repli (piste Grow<Classe> ou erreur : rien ne change)")
check(string.find(src(RC), "local window = scene.timeline.Grow.Top - scene.timeline.Grow.Grow", 1, true) ~= nil, "C3 marqueur Grow : RevealGrow.Grow reçoit la fenêtre de la chronologie")

print(`banc l759 : {checks} vérification(s), {fails} échec(s)`)

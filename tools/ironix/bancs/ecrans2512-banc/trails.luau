-- Banc ecrans2512, liste des trails : le vrai fitCanvas d'AuraShopController (extrait par run.sh dans FIT), sur un ScrollingFrame et un
-- UIGridLayout simulés avec ce qui a été mesuré dans la place : CellSize en Scale lue sur la fenêtre (canvas nul) ou sur le canvas
-- (canvas fixé) ; AutomaticCanvasSize trop courte de 48 px pour 21 cartes (03/12). Attentes en littéraux.
local total, failed = 0, 0
local function check(ok, name)
	total += 1
	if not ok then failed += 1 end
	if not ok or VERBOSE then print((if ok then "  ok   " else "  ÉCHEC ") .. name) end
end
local UD = {}
UD.new = function(xs, xo, ys, yo) return { X = { Scale = xs, Offset = xo }, Y = { Scale = ys, Offset = yo }, key = `{xs},{xo},{ys},{yo}` } end
UD.fromOffset = function(x, y) return UD.new(0, x, 0, y) end
UD.fromScale = function(x, y) return UD.new(x, 0, y, 0) end
local UDmt = { __eq = function(a, b) return a.key == b.key end }
for name, make in table.clone(UD) do UD[name] = function(...) return setmetatable(make(...), UDmt) end end

local steps = 0
local function engine(cards, parent, cellSize, canvasSize, auto)
	local signals = {}
	local raw = { AutomaticCanvasSize = auto, CanvasSize = canvasSize, CellSize = cellSize }
	local pub = { list = {}, grid = {} }
	local window = parent * 0.97 -- largeur de List dans Root
	local state = { window = window, canvas = 0, content = 0, cell = 0 }
	local pending = false
	local function fire(name) for _, fn in signals[name] or {} do fn() end end
	local function relayout()
		if pending then return end
		pending = true
		repeat
			steps += 1
			if steps > 500 then error("mise en page sans fin") end
			pending = false
			local fixed = raw.CanvasSize.X.Scale * state.parent + raw.CanvasSize.X.Offset
			local base = if fixed > 0 then math.max(fixed, state.window) else state.window
			state.cell = raw.CellSize.X.Scale * base + raw.CellSize.X.Offset
			local content = cards * state.cell
			state.canvas = if raw.AutomaticCanvasSize == "X" then content - 48 / 21 * cards else math.max(fixed, state.window)
			if content ~= state.content then
				state.content = content
				pending = true
				fire("AbsoluteContentSize")
				pending = steps <= 500 and state.dirty == true
				state.dirty = false
			end
		until not pending
	end
	state.parent = parent
	local function object(kind, fields)
		return setmetatable({}, {
			__index = function(_, key)
				if key == "IsA" then return function(_, class) return class == kind end
				elseif key == "GetPropertyChangedSignal" then
					return function(_, name) return { Connect = function(_, fn) signals[name] = signals[name] or {}; table.insert(signals[name], fn); return { Disconnect = function() end } end } end
				end
				return fields(key)
			end,
			__newindex = function(_, key, value) raw[key] = value; state.dirty = true; relayout() end,
		})
	end
	pub.grid = object("UIGridLayout", function(key)
		if key == "AbsoluteContentSize" then return { X = state.content, Y = 400 } end
		return raw[key]
	end)
	local padding = { PaddingLeft = { Scale = 0, Offset = 4 }, PaddingRight = { Scale = 0, Offset = 4 } }
	pub.list = object("ScrollingFrame", function(key)
		if key == "AbsoluteWindowSize" or key == "AbsoluteSize" then return { X = state.window, Y = 450 }
		elseif key == "ScrollingDirection" then return "X"
		elseif key == "FindFirstChildOfClass" then return function(_, class) return if class == "UIGridLayout" then pub.grid elseif class == "UIPadding" then padding else nil end end
		return raw[key]
	end)
	function pub.resize(p)
		state.parent, state.window = p, p * 0.97
		relayout()
		fire("AbsoluteWindowSize")
		fire("AbsoluteSize")
	end
	relayout()
	pub.state = state
	return pub
end
-- Bord droit de la dernière carte (marge de 4 px à gauche) moins le bout du défilement : 0 ou moins = elle se voit en entier.
local function hidden(e, cards) return 4 + cards * e.state.cell - math.max(e.state.canvas, e.state.window) end

for _, case in {
	{ "ancien écran, 27 trails", UD.new(1 / 3, 0, 0.9325, 0), UD.new(0, 0, 0, 0), "X" },
	{ "écran du 25/12, 27 trails", UD.new(1 / 27, 0, 0.9325, 0), UD.new(9, 0, 0, 0), "None" },
} do
	local name = case[1]
	for _, on in { false, true } do
		SWITCH, steps = on, 0
		local e = engine(27, 1200, case[2], case[3], case[4])
		local kept = {}
		local before = `{e.list.CanvasSize.key} {e.grid.CellSize.key} {e.list.AutomaticCanvasSize}`
		local fit = FIT()
		local fine, problem = pcall(fit, e.list, function(connection) table.insert(kept, connection) end)
		check(fine, `{name} : posé sans erreur ni boucle ({if fine then "ok" else problem})`)
		if not fine then continue end
		if on then
			check(e.state.cell == 388, `{name} : 3 cartes par fenêtre de 1 164 px ({e.state.cell} px)`)
			check(hidden(e, 27) <= 0 and hidden(e, 27) > -6, `{name} : la 27e carte se voit en entier, sans vide après elle ({hidden(e, 27)} px)`)
			e.resize(700)
			check(e.state.cell == 226 and hidden(e, 27) <= 0, `{name} : fenêtre de 679 px (téléphone) : cartes de {e.state.cell} px, dernière entière`)
			e.resize(1200)
			check(e.state.cell == 388 and hidden(e, 27) <= 0, `{name} : retour à 1 164 px`)
			fit(e.list, function() end)
			check(e.state.cell == 388, `{name} : écran rebranché, même taille de carte ({e.state.cell} px)`)
			check(#kept == 3 and steps < 60, `{name} : aucune boucle de mise en page ({steps} pas)`)
		else
			check(#kept == 0 and `{e.list.CanvasSize.key} {e.grid.CellSize.key} {e.list.AutomaticCanvasSize}` == before, `{name}, coupé : rien n'est touché`)
			if case[4] == "X" then
				check(hidden(e, 27) > 50, `{name}, coupé : la dernière carte est coupée de {math.floor(hidden(e, 27))} px (le défaut signalé)`)
			end
		end
	end
end
SWITCH = true
local other = 0
FIT()(nil, function() other += 1 end)
check(other == 0, "liste absente : rien, sans erreur")
print(`{total} vérification(s), {failed} échec(s)`)

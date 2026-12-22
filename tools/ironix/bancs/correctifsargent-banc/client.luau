--!nocheck
-- Banc correctifs-argent, partie « client » (numéro d'offre du receleur ; voir run.sh). VRAI PawnShopController, écran sans boutons
-- (les choix passent par les touches 1, 2, 3), remotes notés. Attentes en littéraux.
local CHECKS, FAILS = 0, 0
local function check(cond, label)
	CHECKS += 1
	if not cond then
		FAILS += 1
		print("  ÉCHEC " .. label)
	elseif VERBOSE then
		print("  ok   " .. label)
	end
end
-- Objet qui répond à tout par lui-même : tout ce qui n'est pas la vente (interface, animations, textes).
local any
any = setmetatable({}, {
	__index = function(_, key)
		if key == "IsA" then
			return function() return true end
		elseif key == "GetTagged" then
			return function() return {} end
		end
		return any
	end,
	__newindex = function() end,
	__call = function() return any end,
	__iter = function() return next, {} end, -- sans lui, `for` appellerait __call sans fin
})
local sent, handlers, key = {}, {}, nil
local function remote(name)
	return {
		Fire = function(_, ...) table.insert(sent, { name = name, n = select("#", ...), ... }) end,
		Connect = function(_, fn) handlers[name] = fn end,
	}
end
local NET = { Client = setmetatable({}, { __index = function(_, name) return remote(name) end }) }
local gui = setmetatable({}, { __index = function(_, k) return any[k] end, __newindex = function() end })
local playerGui = { FindFirstChild = function() return gui end, ChildAdded = any }
local modules = {
	Items = { ById = {} },
	Pawn = { ConfirmFrom = "Mythic", Lines = setmetatable({}, { __index = function(_, k) return if k == "ConfirmAll" then "%d %s" else "%s" end }), FarewellTime = 1 },
	Rarities = { ById = {} },
	Find = { path = function() return nil end },
	Format = { money = tostring },
	Gamepad = { Config = function() return nil end, IsActive = function() return false end, OnChanged = function() end },
	Net = NET,
	Motion = any,
	UiMotion = any,
	InventoryState = any,
}
local function folder(name)
	return { module = name, WaitForChild = function(_, child) return folder(child) end, FindFirstChild = function() return nil end }
end
local services = {
	ReplicatedStorage = { WaitForChild = function(_, child) return folder(child) end, FindFirstChild = function() return nil end },
	Players = { LocalPlayer = {
		WaitForChild = function() return playerGui end,
		FindFirstChildOfClass = function() return playerGui end,
		GetAttribute = function() return nil end,
		GetAttributeChangedSignal = function() return any end,
	} },
	RunService = { IsStudio = function() return false end, Heartbeat = any },
	ContextActionService = { BindActionAtPriority = function(_, _, fn) key = fn end, UnbindAction = function() end },
}
local fn, err = loadstring(SOURCES["client/Controllers/PawnShopController.luau"], "PawnShopController")
assert(fn, err)
setfenv(fn, setmetatable({
	game = { GetService = function(_, name) return services[name] or any end },
	require = function(node) return assert(modules[node.module], node.module) end,
	script = { Parent = folder("Controllers") },
	task = { delay = function() end, spawn = function() end, wait = function() end },
	Enum = setmetatable({}, { __index = function(_, kind) return setmetatable({}, { __index = function(_, name) return if kind == "ContextActionPriority" then { Value = 1 } else kind .. name end }) end }),
	TweenInfo = any,
	UDim2 = any,
}, { __index = getfenv(1) }))
local controller = fn()
controller.Start()
local function press(name)
	key("PawnShopKeys", "UserInputStateBegin", { KeyCode = "KeyCode" .. name })
end
local function last()
	return sent[#sent]
end

print(`--- client : numéro de l'offre ({CA_PASS})`)
controller.Open(any)
check(last().name == "PawnAsk", "ouverture : offre demandée")
handlers.PawnOffer("", "", 0, 2, 100, 7)
press("Two")
check(controller.GetState().Mode == "ConfirmAll", `« tout vendre » : confirmation ({controller.GetState().Mode})`)
handlers.PawnOffer("", "", 0, 2, 900, 8) -- offre rafraîchie, confirmation de la 7 encore à l'écran
press("One")
check(last().name == "PawnSellAll" and last()[1] == 2 and last()[2] == 7, `numéro de l'offre confirmée, pas de la dernière ({last()[2]})`)
handlers.PawnSold(0, 0)
press("Two")
press("One")
check(last()[1] == 2 and last()[2] == 8, `après le refus : numéro de la nouvelle offre ({last()[2]})`)
handlers.PawnSold(900, 2)
handlers.PawnOffer("", "", 0, 3, 50)
press("Two")
press("One")
check(last().name == "PawnSellAll" and last()[1] == 3 and last().n == 1, `offre sans numéro : le nombre seul, comme avant ({last().n} argument)`)

print(`client {CA_PASS} : {CHECKS} vérification(s), {FAILS} échec(s)`)

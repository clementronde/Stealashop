-- Banc bandeau2212, origine de l'objet : les vrais morceaux d'UnboxService et de PvPService qui envoient ItemSecured (découpés
-- par run.sh), avec un faux Net. Le 5e argument dit d'où vient l'objet ; Net/Validate accepte l'envoi.
local checks, fails = 0, 0
local function check(cond, label)
	checks += 1
	if not cond then fails += 1 end
	print((if cond then "  ok   " else "  ÉCHEC ") .. label)
end
local function run(source, env)
	local sent = {}
	env.Net = { Server = { ItemSecured = { Fire = function(_, ...) table.insert(sent, table.pack(...)) end } } }
	local fn = assert(loadstring(source))
	setfenv(fn, setmetatable(env, { __index = getfenv(1) }))
	fn()
	return sent
end
local store = run(CUTS.unbox .. "\nend)", {
	itemIncomeOf = function() return 77 end, luckyOf = function() return nil end,
	data = { Items = { u1 = { Weight = 4 } } }, itemUid = "u1", def = { Id = "Z1_Banane" }, player = "P",
})
check(#store == 1 and store[1][2] == "Z1_Banane" and store[1][3] == 77 and store[1][4] == 4 and store[1][5] == nil, "magasin PNJ : objet, revenu, poids inchangés")
check(store[1][6] == "Store" and store[1].n == 6, `magasin PNJ : from = "Store" ({store[1][6]})`)
for _, bot in { false, true } do
	local player = run(CUTS.pvp .. "\nend)", {
		Formulas = { RoundIncome = function(v) return v end, ItemIncome = function() return 5 end }, Mutations = { IncomeMultiplier = function() return 2 end },
		thiefData = { Items = { u2 = { Weight = 9 } } }, theft = { Uid = "u2", ItemId = "Z2_Or", Bot = bot }, thief = "T",
	})
	check(#player == 1 and player[1][2] == "Z2_Or" and player[1][3] == 10 and player[1][4] == 9 and player[1][5] == nil, "joueur : objet, revenu, poids inchangés")
	check(player[1][6] == "Player", `volé à un joueur (bot : {bot}) : from = "Player" ({player[1][6]})`)
end
print(`{checks} vérification(s), {fails} échec(s)`)

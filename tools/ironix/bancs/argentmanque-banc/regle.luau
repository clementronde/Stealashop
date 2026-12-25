--!nocheck
-- Banc argentmanque, règle : le vrai Shared/CashShort (SOURCE), sans Roblox. Attentes en littéraux.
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
local NOW, ON, SENT = 0, true, {}
local LF = { value = { On = function(name) return name == "CashShortOffer" and ON end } }
local NET = { value = { Server = { CashShort = { Fire = function(_, player, missing, name, icon) table.insert(SENT, { player, missing, name, icon }) end } } } }
local fn = assert(loadstring(SOURCE, "CashShort"))
setfenv(fn, setmetatable({
	script = { Parent = { LiveFeatures = LF, Net = { Net = NET } } },
	require = function(m) return m.value end,
	os = { clock = function() return NOW end },
}, { __index = getfenv() }))
local C = fn()

-- Ce qui manque
check(C.Missing(100, 40) == 60, "100 $ pour 40 $ : il manque 60")
check(C.Missing(100, 99.5) == 1, "il manque moins d'un dollar : 1")
check(C.Missing(100, 100) == nil and C.Missing(100, 250) == nil, "assez d'argent : rien")
check(C.Missing(100, nil) == 100, "argent illisible : tout le prix")
check(C.Missing(0 / 0, 10) == nil and C.Missing(-5, 0) == nil and C.Missing(math.huge, 0) == nil, "prix illisible : rien")
check(C.Missing(50e15, 50e15 - 8) == 8, "un cran sous 50 Qa : 8")

-- Le bon pack pour trois montants (et aucun au-delà du plus gros)
local PACKS = {
	{ Key = "Cash720", Amount = 36000, Price = 699 }, { Key = "Cash10", Amount = 500, Price = 29 }, { Key = "Cash30", Amount = 1500, Price = 69 },
	{ Key = "Cash60", Amount = 3000, Price = 119 }, { Key = "Cash180", Amount = 9000, Price = 249 }, { Key = "Cash300", Amount = 15000, Price = 349 },
}
local function pick(missing)
	local pack = C.PickPack(missing, PACKS)
	return if pack then pack.Key else "aucun"
end
check(pick(1) == "Cash10" and pick(500) == "Cash10", `il manque 1 $ ou 500 $ : Cash10 ({pick(1)}, {pick(500)})`)
check(pick(501) == "Cash30", `il manque 501 $ : Cash30 ({pick(501)})`)
check(pick(9000) == "Cash180" and pick(9001) == "Cash300", `il manque 9 000 $ : Cash180 ; 9 001 $ : Cash300 ({pick(9000)}, {pick(9001)})`)
check(pick(36001) == "aucun", `il manque plus que le plus gros pack : aucun ({pick(36001)})`)

-- Moments interdits : le message seul
local function ctx(key)
	local c = { Tutorial = false, Carrying = false, Chased = false, InStore = false, Scene = false }
	if key then
		c[key] = true
	end
	return c
end
for _, key in { "Tutorial", "Carrying", "Chased", "InStore", "Scene" } do
	local shop, card = C.Plan(600, PACKS, ctx(key), false), C.Plan(600, PACKS, ctx(key), true)
	check(shop.Mode == "None" and shop.Why == key and card.Mode == "None", `{key} : rien ne s'ouvre ({shop.Mode}, {tostring(shop.Why)}, {card.Mode})`)
end
check(C.Plan(600, nil, ctx(), false).Mode == "None" and C.Plan(600, nil, ctx(), true).Why == "Closed", "achats fermés (aucune liste de packs) : rien")
check(C.Plan(600, {}, ctx(), true).Why == "Closed", "aucun pack en vente : rien")
-- Carte présente ou absente
local p = C.Plan(600, PACKS, ctx(), false)
check(p.Mode == "Shop" and p.Key == "Cash30", `sans carte : boutique, arrêtée sur Cash30 ({p.Mode}, {tostring(p.Key)})`)
local function plan(missing, packs)
	local got = C.Plan(missing, packs or PACKS, ctx(), true)
	local keys = {}
	for _, pack in got.Packs or {} do table.insert(keys, pack.Key) end
	return `{got.Mode}/{tostring(got.Why)}/{table.concat(keys, " ")}`
end
-- L-1039 (Clément et Cantin 25/12) : UI_CashShop dans la place, seulement les packs qui suffisent, du plus petit au plus gros.
check(plan(600) == "Window/nil/Cash30 Cash60 Cash180 Cash300 Cash720", `il manque 600 $ : tous sauf Cash10 ({plan(600)})`)
check(plan(9000) == "Window/nil/Cash180 Cash300 Cash720" and plan(9001) == "Window/nil/Cash300 Cash720", `au dollar près ({plan(9000)}, {plan(9001)})`)
check(plan(36000) == "Window/nil/Cash720", `36 000 $ : le plus gros seul ({plan(36000)})`)
check(plan(36001) == "None/NoPack/" and plan(40000) == "None/NoPack/", `aucun ne suffit : rien ne s'ouvre ({plan(36001)})`)
check(PACKS[1].Key == "Cash720", "la liste reçue n'est pas changée")
p = C.Plan(40000, PACKS, ctx(), false)
check(p.Mode == "Shop" and p.Key == nil, `sans carte, aucun pack ne couvre : boutique, section seule ({p.Mode})`)

-- Plaque : une fois par passage, et par 30 s
local state = { last = {} }
local function turn(pad, t) return C.PadTurn(state, pad, t) end
check(turn("A", 0) == true, "plaque A, 1er refus : offre")
check(turn("A", 1) == false and turn("A", 2.5) == false and turn("A", 5) == false, "le joueur marche sur la plaque (refus à 1, 2,5 et 5 s) : rien de plus")
check(turn("A", 10) == false, "il redescend et remonte à 10 s : moins de 30 s, rien")
check(turn("A", 29.9) == false, "nouveau passage à 29,9 s : rien")
check(turn("A", 34) == true, "nouveau passage à 34 s : offre")
check(turn("B", 36) == false, "autre plaque 2 s après : rien")
local stayed = false
for t = 38, 100, 2 do
	stayed = turn("B", t) or stayed
end
check(stayed == false, "il reste sur la plaque B plus de 30 s (refus toutes les 2 s) : toujours le même passage, rien")
check(turn("B", 104) == true, "il en descend 4 s puis remonte : offre")

-- Envoi du serveur (Refuse)
local function player(cash) return { Name = "Ada", GetAttribute = function(_, name) return if name == "Cash" then cash else nil end } end
local ada = player(40)
C.Refuse(ada, 100, "Hammer", nil, "TOOL_Hammer")
check(#SENT == 1 and SENT[1][1] == ada and SENT[1][2] == 60 and SENT[1][3] == "Hammer" and SENT[1][4] == "TOOL_Hammer", `bouton : envoi (joueur, 60, "Hammer", son image) ({#SENT})`)
C.Refuse(ada, 100, "Hammer")
C.Refuse(ada, 250, "Trail")
check(#SENT == 3 and SENT[3][2] == 210, `bouton : à chaque refus ({#SENT})`)
C.Refuse(player(500), 100, "Hammer")
check(#SENT == 3, "argent suffisant : aucun envoi")
ON = false
C.Refuse(ada, 100, "Hammer")
C.Refuse(ada, 100, "Hammer", "P1")
check(#SENT == 3, `interrupteur coupé : aucun envoi ({#SENT})`)
ON = true
table.clear(SENT)
local bo = player(0)
for _, t in { 200, 201, 203, 210, 229, 234, 235 } do
	NOW = t
	C.Refuse(bo, 100, "Trap", "P1")
end
check(#SENT == 2, `plaque : refus à 200, 201, 203, 210, 229, 234, 235 s : 2 envois (200 et 234) ({#SENT})`)
NOW = 236
C.Refuse(ada, 100, "Trap", "P1")
check(#SENT == 3 and SENT[3][1] == ada, "plaque : un autre joueur a son propre compte")
C.Refuse(bo, 100, "Hammer")
check(#SENT == 4, "un achat par bouton n'attend jamais la plaque")
print(string.format("regle : %d vérification(s), %d échec(s)", CHECKS, FAILS))

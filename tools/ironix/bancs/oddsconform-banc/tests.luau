--!nocheck
-- Banc oddsconform (voir run.sh). Harnais repris du banc odds2 (faux arbre de modules, faux Workspace, faux joueur).

local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("ok " .. label)
	end
end
local function has(path, text)
	local source = SOURCES[path]
	return source ~= nil and string.find(source, text, 1, true) ~= nil
end

---------------------------------------------------------------- faux arbre de modules
local Node = {}
local function node(name, parent, value)
	local n = setmetatable({ Name = name, kids = {}, value = value, _parent = parent }, Node)
	if parent then
		rawget(parent, "kids")[name] = n
	end
	return n
end
Node.__index = function(t, k)
	if k == "Parent" then
		return rawget(t, "_parent")
	elseif k == "WaitForChild" or k == "FindFirstChild" then
		return function(self, name)
			return rawget(self, "kids")[name]
		end
	elseif k == "IsA" then
		return function(_, class)
			return class == "ModuleScript"
		end
	end
	return rawget(t, "kids")[k]
end

local FAKES = {}
local cache = {}
local fakeRequire
local function loadNode(n)
	if cache[n] ~= nil then
		return cache[n]
	end
	local value = rawget(n, "value")
	if type(value) ~= "string" then
		cache[n] = value
		return value
	end
	local fn = assert(loadstring(value, rawget(n, "Name")))
	setfenv(fn, setmetatable({ script = n, require = fakeRequire }, { __index = function(_, k)
		return FAKES[k] or _G[k]
	end }))
	local result = fn()
	cache[n] = result
	return result
end
fakeRequire = function(n)
	assert(type(n) == "table" and getmetatable(n) == Node, "require d'autre chose qu'un module du faux arbre")
	return loadNode(n)
end

-- Shared/{Config/*, modules communs}, ProductIds remplacé (jeu PROD ou DEV).
local function tree(isDev)
	table.clear(cache)
	local shared = node("Shared", nil, nil)
	local config = node("Config", shared, nil)
	for path, source in SOURCES do
		local name = string.match(path, "^shared/Config/([%w_]+)%.luau$")
		if name then
			node(name, config, source)
		end
	end
	node("ProductIds", config, { IsDev = isDev, Pick = function(_, id) return id end, PurchasesDisabled = false })
	for _, name in { "BoxZoneTag", "ZoneBoxEverywhere", "ZoneBoxOdds", "ItemWeight", "OpenLuck", "ItemOdds", "Format", "ChanceDetails" } do
		node(name, shared, SOURCES[`shared/{name}.luau`])
	end
	return shared
end
local any = setmetatable({}, { __index = function(_, k) return k end })
local function ctor()
	return setmetatable({}, { __index = function() return function(...) return { ... } end end })
end
FAKES.Color3 = ctor()
FAKES.Enum = setmetatable({}, { __index = function() return any end })
for _, name in { "UDim2", "UDim", "Vector2", "ColorSequence", "ColorSequenceKeypoint", "NumberSequence", "NumberSequenceKeypoint", "NumberRange", "Vector3", "CFrame", "BrickColor", "Instance", "TweenInfo" } do
	FAKES[name] = ctor()
end
FAKES.game = setmetatable({ GameId = 0, PlaceId = 0 }, { __index = function() return function() return setmetatable({}, { __index = function() return function() return nil end end }) end end })
-- Attributs du Workspace (ServerLuck, LiveEventShelfLuck, AdminAbuseShelfLuck) ; heure du serveur fixe.
local ATTR = {}
FAKES.workspace = { GetAttribute = function(_, k) return ATTR[k] end, GetServerTimeNow = function() return 1000 end }

local ON = VARIANTE ~= "off" -- OddsConform
local WW = VARIANTE == "on" -- OddsWithoutWith : Now = sans le boost de l'offre, After = avec
local shared = tree(false)
local kids = rawget(shared, "kids")
node("LuckRecal", shared, SOURCES["shared/LuckRecal.luau"])
node("Lockpick", shared, SOURCES["shared/Lockpick.luau"])
local cfg = rawget(kids.Config, "kids")
local Rarities = loadNode(cfg.Rarities)
local Zones = loadNode(cfg.Zones)
local Monetization = loadNode(cfg.Monetization)
local Features = loadNode(cfg.Features)
local OpenLuck = loadNode(kids.OpenLuck)
local ShelfOpen = loadNode(cfg.ShelfOpen)
local ChanceDetails = loadNode(kids.ChanceDetails)

local ShelfBoxes = loadNode(cfg.ShelfBoxes)
local LuckRecal = loadNode(kids.LuckRecal)
local Lockpick = loadNode(kids.Lockpick)
local SkillTree = loadNode(cfg.SkillTree)

---------------------------------------------------------------- 0. le terrain
print(`  0. interrupteurs et règles ({VARIANTE})`)
check(Features.OddsConform == ON and Features.OddsConformDev == ON, `Features.OddsConform et …Dev = {tostring(ON)}`)
check(Features.OddsWithoutWith == WW and Features.OddsWithoutWithDev == WW, `Features.OddsWithoutWith et …Dev = {tostring(WW)}`)
check(ChanceDetails.ConformOn() == ON, `ChanceDetails.ConformOn() = {tostring(ON)}`)
check(Features.LockpickOnOpen == true and Features.LockpickSkill == true and Features.LuckRecalLockpick == true and LuckRecal.On() == true, "crochetage à l'ouverture, compétence et recalage allumés (le cas à rendre conforme)")
local OnOpen = loadNode(cfg.Lockpick).OnOpen
check(OnOpen.LuckStep == 1.5 and OnOpen.LuckMax == 6 and OnOpen.CombineMode == "Add" and Lockpick.OpenSteps() == 4, "série : + 1,5 par réussite, + 6 au plus, 4 tests (sinon : revoir l'attente ci-dessous)")
check(SkillTree.AttributePrefix == "Skill_" and SkillTree.ById.BoxLuck ~= nil, "compétence : attribut Skill_BoxLuck")
check(OpenLuck.V2 == true and ShelfOpen.Reveal.TableLuck == true, "modèle de chance V2, table du ×N")

---------------------------------------------------------------- le VRAI tirage (StoreHeistService)
local HEIST = SOURCES["server/Services/StoreHeistService.luau"]
local function grab(src, pattern)
	local body = string.match(src, pattern)
	assert(body, "introuvable : " .. pattern)
	return body
end
local chunk = table.concat({
	grab(HEIST, "(local function drawLuck%(.-\nend\n)"),
	grab(HEIST, "(local lastTableLuck = 1\ndo\n.-\nend\n)"),
	grab(HEIST, "(local function drawLuckV2%(.-\nend\n)"),
	grab(HEIST, "(local function drawItem%(.-\nend\n)"), grab(HEIST, "(local function drawItemNear%(.-\nend\n)"),
	grab(HEIST, "(local function itemRarityWeights%(.-\nend\n)"), grab(HEIST, "(local function drawItemRarity%(.-\nend\n)"),
	grab(HEIST, "(local function drawItemIn%(.-\nend\n)"), grab(HEIST, "(local function drawShelfContent%(.-\nend\n)"),
}, "\n") .. "\nreturn drawLuck, drawLuckV2, drawShelfContent"
local fn = assert(loadstring(chunk, "StoreHeistService (extrait)"))
local random = { NextNumber = function() return math.random() end, NextInteger = function(_, a, b) return math.random(a, b) end }
setfenv(fn, setmetatable({
	Items = loadNode(cfg.Items), Rarities = Rarities, ShelfBoxes = ShelfBoxes, ShelfOpen = ShelfOpen,
	Zones = Zones, OpenLuck = OpenLuck, random = random, warnOnce = function() end, drawMutation = function() return nil end,
	Mutations = loadNode(cfg.Mutations), ItemWeight = loadNode(kids.ItemWeight),
}, { __index = _G }))
local drawLuck, drawLuckV2, drawShelfContent = fn()
-- La composition du serveur, telle qu'écrite : la série part de la chance de l'ouverture (méga tirage compris), la luck
-- finale = Lockpick.OpenLuck(base, réussites) (jamais sous la base), le tirage = LuckRecal.DrawLuck(base, finale).
local revealBody = string.match(HEIST, "\nlocal function startReveal%(.-\nend\n") or ""
check(string.find(revealBody, "Pick = { Id = waitingId, Base = luck, Luck = luck },", 1, true) ~= nil, "startReveal : la série part de la chance de l'ouverture (Base)")
check(string.find(revealBody, "and StoreHeistService.Pick.On() and StoreHeistService.Pick.Allowed(player) then", 1, true) ~= nil, "startReveal : série seulement si crochetage allumé et compétence")
check(string.find(revealBody, "(require(recal) :: any).DrawLuck(picked.Base, luck) else luck", 1, true) ~= nil, "startReveal : tirage = LuckRecal.DrawLuck(base, finale)")
check(string.find(HEIST, "local okLuck, luck = pcall(StoreHeistService.Pick.Rule.OpenLuck, pick.Base, hits)", 1, true) ~= nil
	and string.find(HEIST, "pick.Luck = if okLuck and type(luck) == \"number\" and luck >= pick.Base and luck < math.huge then luck else pick.Base", 1, true) ~= nil,
	"Pick.Resolve : finale = Lockpick.OpenLuck(base, réussites), jamais sous la base")
local OPENPICK = SOURCES["server/Services/Reveal/OpenPick.luau"]
check(string.find(OPENPICK, "if SkillTree == nil or SkillTree.LockpickSkill ~= true then\n\t\treturn nil, true", 1, true) ~= nil
	and string.find(OPENPICK, "local windows = Lockpick.SkillWindows(math.min(level, skill.Coded, skill.MaxLevel))", 1, true) ~= nil,
	"OpenPick.Windows : règle de la compétence (celle que ChanceDetails.LockpickOf refait)")

local ATTRS = {}
local player = { GetAttribute = function(_, k) return ATTRS[k] end, UserId = 1, Name = "Ada" }
local STATES = {
	none = {},
	luck3 = { PersonalLuck = 3, PersonalLuckEndsAt = 5000 },
	server2 = { ws = { ServerLuck = 2 } },
	server4 = { ws = { ServerLuck = 4 } },
	server8 = { ws = { ServerLuck = 8 } },
	pass2 = { PassDoubleLuck = true },
	pass2luck3 = { PassDoubleLuck = true, PersonalLuck = 3, PersonalLuckEndsAt = 5000 },
	server2luck3 = { PersonalLuck = 3, PersonalLuckEndsAt = 5000, ws = { ServerLuck = 2 } },
	restricted = { policy = "restricted" },
}
local skillLevel = nil -- niveau de la tuile Box Luck du joueur (nil : aucun)
local function setState(name)
	local state = STATES[name]
	table.clear(ATTRS)
	table.clear(ATTR)
	for k, v in state do
		if k ~= "ws" and k ~= "policy" then
			ATTRS[k] = v
		end
	end
	ATTRS.PaidRandomItems = state.policy or "allowed"
	ATTRS.Skill_BoxLuck = skillLevel
	for k, v in state.ws or {} do
		ATTR[k] = v
	end
end
local function near(a, b)
	return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= 1e-6
end

---------------------------------------------------------------- attente calculée à part
-- La chance de l'ouverture (table du ×N et OpenLuck.Combine, vrais modules), puis la règle du crochetage ÉCRITE ICI :
-- finale = base + 1,5 × réussites (au plus + 6) ; tirage = base × finale ÷ (base + 6) (recalage de Cantin, 17/12).
-- picks = nil : pas de série (la chance de l'ouverture telle quelle).
local function expected(zone, box, stateName, picks)
	setState(stateName)
	local server = OpenLuck.ServerLuckFor(player)
	local skill = OpenLuck.SkillFactorOf(player)
	local personal = OpenLuck.PersonalFactorOf(player)
	local bought = OpenLuck.Bought({ Server = server, Skill = skill, Personal = personal })
	local entries = if type(bought) == "number" and bought > 1 then OpenLuck.LuckTable(ShelfOpen.LuckTable, bought) else ShelfOpen.LuckTable
	local total = 0
	for _, entry in entries do
		total += math.max(entry.Weight, 0)
	end
	local out = {}
	for _, entry in entries do
		local weight = math.max(entry.Weight, 0)
		if weight > 0 then
			local base = OpenLuck.Combine({ Table = math.max(entry.Luck, 1), Server = server, Skill = skill, Personal = personal, Gift = OpenLuck.GiftFactorOf(player) })
			local luck = base
			if picks ~= nil then
				local final = base + math.min(1.5 * picks, 6)
				luck = base * final / (base + 6)
			end
			local weights = ShelfBoxes.ContentWeights(box, luck, zone)
			local sum = 0
			for _, w in weights do
				sum += math.max(w, 0)
			end
			for rarity, w in weights do
				if w > 0 then
					out[rarity] = (out[rarity] or 0) + 100 * (weight / total) * w / sum
				end
			end
		end
	end
	return out
end
local function sameLines(lines, field, want)
	local seen, why = 0, ""
	for _, line in lines do
		local got = line[field] or line.Percent
		if (got or 0) > 0 or (want[line.Id] or 0) > 0 then
			if not near(got, want[line.Id] or 0) then
				why = string.format("%s %s %.6f pour %.6f", line.Id, field, got or -1, want[line.Id] or 0)
				return false, why
			end
		end
		seen += 1
	end
	for id, p in want do
		local found = false
		for _, line in lines do
			found = found or line.Id == id
		end
		if not found and p > 0 then
			return false, `{id} manquant`
		end
	end
	return true, ""
end
local function boxesOf(zone)
	local list = {}
	for box, weight in ShelfBoxes.ZoneOdds[zone] do
		if weight > 0 then
			table.insert(list, box)
		end
	end
	table.sort(list, function(a, b) return Rarities.ById[a].Order < Rarities.ById[b].Order end)
	return list
end

---------------------------------------------------------------- 1. compétence (LockpickOf, PartsOf.Lockpick)
print("  1. le joueur a-t-il le crochetage (règle d'OpenPick.Windows)")
for _, case in { { nil, false }, { 0, false }, { 1, true }, { 4, true }, { 9, true } } do
	skillLevel = case[1]
	setState("none")
	check(ChanceDetails.LockpickOf(player) == case[2], `tuile Box Luck {tostring(case[1])} : crochetage {tostring(case[2])}`)
	check(ChanceDetails.PartsOf(player).Lockpick == (if ON and case[2] then true else nil), `tuile Box Luck {tostring(case[1])} : Parts.Lockpick`)
end

---------------------------------------------------------------- 2. vue d'une caisse = attente, pour chaque résultat de crochetage
print("  2. ChanceDetails.Box avec Picks 0 à 4 = attente calculée à part (toutes zones, toutes caisses)")
local SCEN = { "none", "luck3", "server2", "server8", "pass2", "pass2luck3" }
skillLevel = 1
for zone = 1, 6 do
	for _, box in boxesOf(zone) do
		for _, scenario in SCEN do
			for picks = 0, 4 do
				setState(scenario)
				local parts = ChanceDetails.PartsOf(player)
				parts.Picks = picks
				local shown = ChanceDetails.Box(zone, box, parts)
				local ok, why = sameLines(shown.Rarities, "Percent", expected(zone, box, scenario, picks))
				check(ok, `zone {zone}, caisse {box}, {scenario}, crochetage {picks}/4 : vue = attente {why}`)
			end
		end
	end
end
-- L'attente n'est pas vide de sens : sur une caisse sous la meilleure, 0/4 < 4/4 = sans crochetage pour la rareté du dessus.
do
	local z3 = boxesOf(3)
	local low, top = z3[1], z3[#z3]
	local e0, e4, eNone = expected(3, low, "none", 0), expected(3, low, "none", 4), expected(3, low, "none", nil)
	check((e0[top] or 0) < (e4[top] or 0) * 0.6 and near(e4[top], eNone[top]), string.format("zone 3, caisse %s : %s à 0/4 %.4f %% < 4/4 %.4f %% = sans série %.4f %%", low, top, e0[top] or 0, e4[top] or 0, eNone[top] or 0))
end

---------------------------------------------------------------- 3. le VRAI tirage après une série = vue
print("  3. vrai tirage du serveur après une série de k réussites = vue (20 000 tirages par cas)")
math.randomseed(1812)
local N = 20000
local function tolerance(percent)
	local p = math.clamp(percent / 100, 0, 1)
	return math.max(0.03, 4.5 * 100 * math.sqrt(p * (1 - p) / N))
end
for _, case in { { 3, "none", 0 }, { 3, "luck3", 0 }, { 3, "server8", 2 }, { 3, "pass2", 4 }, { 4, "luck3", 1 }, { 2, "server2", 3 } } do
	local zone, scenario, picks = case[1], case[2], case[3]
	local list = boxesOf(zone)
	local box = list[math.max(#list - 1, 1)] -- la caisse sous la meilleure : la chance y change la rareté
	setState(scenario)
	local parts = ChanceDetails.PartsOf(player)
	parts.Picks = picks
	local shown = ChanceDetails.Box(zone, box, parts)
	local counts = {}
	for _ = 1, N do
		drawLuck()
		local base = drawLuckV2(player, true, ATTR.AdminAbuseShelfLuck)
		local final = Lockpick.OpenLuck(base, picks)
		local luck = LuckRecal.DrawLuck(base, if final >= base then final else base)
		local rarity = drawShelfContent(box, zone, luck, nil, nil, nil, nil, player).Rarity
		counts[rarity] = (counts[rarity] or 0) + 1
	end
	local ok, worst = true, ""
	for _, line in shown.Rarities do
		local got = (counts[line.Id] or 0) / N * 100
		if math.abs(got - line.Percent) > tolerance(line.Percent) then
			ok = false
			worst = string.format("%s tiré %.3f %% pour %.3f %%", line.Id, got, line.Percent)
		end
	end
	check(ok, `zone {zone}, caisse {box}, {scenario}, {picks}/4 : tirage = vue {worst}`)
end

---------------------------------------------------------------- 4. vues d'achat (ForOffer)
print("  4. vues d'achat : ×3 Luck, Server Luck ×2 / ×4 / ×8, ×2 Luck permanent, avec et sans crochetage")
-- key, état avant l'achat, scénario attendu Now, scénario attendu After
local OFFERS = {
	{ "Luck3", "none", "none", "luck3" },
	{ "Luck3", "pass2", "pass2", "pass2luck3" },
	{ "ServerLuck2", "none", "none", "server2" },
	{ "ServerLuck4", "none", "none", "server4" },
	{ "ServerLuck8", "luck3", "luck3", nil }, -- After : Server ×8 et dose ×3 (scénario construit plus bas)
	{ "DoubleLuck", "none", "none", "pass2" },
	{ "DoubleLuck", "luck3", "luck3", "pass2luck3" },
	{ "DoubleLuck", "pass2", if WW then "none" else "pass2", "pass2" }, -- déjà possédé : sans / avec (avant : rien ne change)
	{ "DoubleLuck", "restricted", "none", "none" }, -- compte restreint : le gamepass n'a pas d'effet (PassFactorOf)
	-- OddsWithoutWith : le boost déjà actif ou possédé est retiré de la colonne Now, tout le reste identique.
	{ "Luck3", "luck3", if WW then "none" else "luck3", "luck3" },
	{ "Luck3", "pass2luck3", if WW then "pass2" else "pass2luck3", "pass2luck3" },
	{ "DoubleLuck", "pass2luck3", if WW then "luck3" else "pass2luck3", "pass2luck3" },
	{ "Luck3", "server2luck3", if WW then "server2" else "server2luck3", "server2luck3" },
}
STATES.server8luck3 = { PersonalLuck = 3, PersonalLuckEndsAt = 5000, ws = { ServerLuck = 8 } }
OFFERS[5][4] = "server8luck3"
local function offerCheck(key, state, now, after, level, picks)
	skillLevel = level
	setState(state)
	local parts = ChanceDetails.PartsOf(player)
	local wantPicks = if ON and level ~= nil and level >= 1 then (picks or 0) else nil
	local okAll, why = true, ""
	for zone = 1, 6 do
		local view = ChanceDetails.ForOffer(key, parts, zone, picks)
		if view == nil then
			okAll, why = false, "aucune vue"
			break
		end
		if view.Picks ~= wantPicks or view.PickSteps ~= (if wantPicks ~= nil then 4 else nil) then
			okAll, why = false, `Picks {tostring(view.Picks)} / {tostring(view.PickSteps)}`
		end
		for _, entry in view.Boxes do
			local ok1, w1 = sameLines(entry.Rarities, "Now", expected(zone, entry.Box, now, wantPicks))
			local ok2, w2 = sameLines(entry.Rarities, "After", expected(zone, entry.Box, after, wantPicks))
			if not (ok1 and ok2) then
				okAll, why = false, `zone {zone} {entry.Box} : {w1}{w2}`
			end
		end
		skillLevel = level
		setState(state)
	end
	check(okAll, `{key}, joueur « {state} », Box Luck {tostring(level)}, crochetage {tostring(picks)} : Now = {now}, After = {after} {why}`)
end
if ON then
	for _, offer in OFFERS do
		for _, picks in { 0, 1, 2, 3, 4 } do
			offerCheck(offer[1], offer[2], offer[3], offer[4], 1, picks)
		end
		offerCheck(offer[1], offer[2], offer[3], offer[4], 1, nil) -- défaut : 0/4, le minimum garanti
		offerCheck(offer[1], offer[2], offer[3], offer[4], nil, nil) -- sans compétence : pas de série
		offerCheck(offer[1], offer[2], offer[3], offer[4], 0, 3) -- niveau 0 : pas de série, le choix est ignoré
	end
	check(ChanceDetails.OfferKind("DoubleLuck") == "PersonalLuck", "×2 Luck permanent : vue Odds (PersonalLuck)")
	skillLevel = nil
	setState("none")
	local view = ChanceDetails.ForOffer("DoubleLuck", ChanceDetails.PartsOf(player), 3)
	check(view ~= nil and view.Factor == 2 and view.Columns[2] == "After", "×2 Luck permanent : facteur ×2, colonnes Now et After")
	check(Monetization.ProductByKey.Luck3.Effect == (if Monetization.LuckP3Texts == true then "Better items for 30 min · wheel & crate too · adds up" else "Better items for 30 min"), `carte ×3 Luck : texte exact selon la Luck additive (18/12 soir) ({Monetization.ProductByKey.Luck3.Effect})`)
else
	check(ChanceDetails.OfferKind("DoubleLuck") == nil, "coupé : pas de vue pour le ×2 Luck permanent")
	skillLevel = 1
	setState("none")
	local parts = ChanceDetails.PartsOf(player)
	check(parts.Lockpick == nil and parts.PassNow == nil and parts.PassBuy == nil, "coupé : PartsOf comme avant")
	local view = ChanceDetails.ForOffer("Luck3", parts, 3, 0)
	local ok = view ~= nil and view.Picks == nil and view.PickSteps == nil
	for _, entry in (view and view.Boxes) or {} do
		ok = ok and sameLines(entry.Rarities, "Now", expected(3, entry.Box, "none", nil))
	end
	check(ok, "coupé : vue ×3 Luck sans crochetage, comme avant")
	check(Monetization.ProductByKey.Luck3.Effect == (if Monetization.LuckP3Texts == true then "Better items for 30 min · wheel & crate too · adds up" else "Rarer boxes for 30 min"), "coupé : carte ×3 Luck (texte de la Luck additive si elle est allumée, sinon « Rarer boxes for 30 min »)")
end

---------------------------------------------------------------- 5. mutations d'effet (Server Luck)
print("  5. mutations d'effet : vue = vrai drawMutation (balayage exact du nombre au hasard), ×1, ×2, ×4, ×8")
local MutationsCfg = loadNode(cfg.Mutations)
local drawMutationFn
local MUT_ENV
do
	local f = assert(loadstring(grab(HEIST, "(local function drawMutation%(.-\nend\n)") .. "\nreturn drawMutation", "drawMutation"))
	MUT_ENV = { Items = loadNode(cfg.Items), OpenLuck = OpenLuck, Mutations = MutationsCfg, random = nil }
	setfenv(f, setmetatable(MUT_ENV, { __index = _G }))
	drawMutationFn = f()
end
local anyItem
for id, item in loadNode(cfg.Items).ById do
	if not item.TutorialOnly then
		anyItem = id
		break
	end
end
local M = 200000
local function sweep()
	local counts = {}
	local x = 0
	MUT_ENV.random = { NextNumber = function() return x end }
	for i = 0, M - 1 do
		x = (i + 0.5) / M
		local m = drawMutationFn(anyItem, player)
		local id = if m then m.Effect else "None"
		counts[id] = (counts[id] or 0) + 100 / M
	end
	return counts
end
local function mutationsMatch(lines, field, want)
	local ok, why, sum = #lines == 8, "", 0
	for _, line in lines do
		local got = line[field] or line.Percent
		sum += got
		if math.abs(got - (want[line.Id] or 0)) > 2 * 100 / M then
			ok, why = false, string.format("%s %.5f pour %.5f", line.Id, got, want[line.Id] or 0)
		end
	end
	return ok and math.abs(sum - 100) < 1e-6, why
end
skillLevel = nil
local SWEEP = {}
for _, case in { { "none", 1 }, { "server2", 2 }, { "server4", 4 }, { "server8", 8 }, { "restricted8", 1 } } do
	STATES.restricted8 = { policy = "restricted", ws = { ServerLuck = 8 } }
	setState(case[1])
	SWEEP[case[2]] = SWEEP[case[2]] or sweep()
	setState(case[1])
	local ok, why = mutationsMatch(ChanceDetails.Mutations(ChanceDetails.PartsOf(player)), "Percent", sweep())
	check(ok, `{case[1]} (Server Luck ×{case[2]} pour ce joueur) : ChanceDetails.Mutations = drawMutation {why}`)
end
check(math.abs((SWEEP[1].None or 0) - 85.8) < 0.01 and math.abs((SWEEP[8].None or 0) - 0) < 0.01 and math.abs((SWEEP[8].Rainbow or 0) - 0.2 * 8 / 113.6 * 100) < 0.01,
	string.format("ordres de grandeur : ×1 aucune %.2f %% (85,8), ×8 aucune %.2f %% (0), Rainbow %.3f %% (1,408)", SWEEP[1].None or 0, SWEEP[8].None or 0, SWEEP[8].Rainbow or 0))
-- Vues d'achat Server Luck : Now, After, Active.
local MUTCASES = if WW
	then { { "ServerLuck2", "none", 1, 2, nil }, { "ServerLuck4", "none", 1, 4, nil }, { "ServerLuck8", "none", 1, 8, nil }, { "ServerLuck8", "server2", 1, 8, nil }, { "ServerLuck2", "server4", 1, 2, nil }, { "ServerLuck8", "server8", 1, 8, nil } }
	else { { "ServerLuck2", "none", 1, 2, nil }, { "ServerLuck4", "none", 1, 4, nil }, { "ServerLuck8", "none", 1, 8, nil }, { "ServerLuck8", "server2", 2, 8, nil }, { "ServerLuck2", "server4", 4, 4, 2 } }
for _, case in MUTCASES do
	setState(case[2])
	local view = ChanceDetails.ForOffer(case[1], ChanceDetails.PartsOf(player), 3)
	if ON then
		local rows = (view and view.Mutations) or {}
		local ok1, w1 = mutationsMatch(rows, "Now", SWEEP[case[3]])
		local ok2, w2 = mutationsMatch(rows, "After", SWEEP[case[4]])
		local ok3, w3 = true, ""
		if case[5] then
			ok3, w3 = mutationsMatch(rows, "Active", SWEEP[case[5]])
		else
			for _, row in rows do
				ok3 = ok3 and row.Active == nil
			end
		end
		check(ok1 and ok2 and ok3, `{case[1]}, serveur « {case[2]} » : mutations Now ×{case[3]}, After ×{case[4]}, Active {tostring(case[5])} {w1}{w2}{w3}`)
	else
		check(view ~= nil and view.Mutations == nil, `coupé : {case[1]} sans mutations`)
	end
end
setState("none")
local luckView = ChanceDetails.ForOffer("Luck3", ChanceDetails.PartsOf(player), 3)
check(luckView ~= nil and luckView.Mutations == nil, "×3 Luck : pas de mutations (la chance perso ne les change pas)")
if WW then
	setState("server4")
	local v = ChanceDetails.ForOffer("ServerLuck2", ChanceDetails.PartsOf(player), 3)
	check(v ~= nil and v.WithoutWith == true and #v.Columns == 2 and v.Columns[2] == "After" and v.Queue ~= "Active", "Server ×2 pendant un ×4 : colonnes sans / avec seulement (pas d'Active), file toujours dite")
	local okShelf = v ~= nil and v.Shelf ~= nil
	for _, row in (v and v.Shelf) or {} do
		local wantNow, wantAfter = 0, 0
		for _, line in ChanceDetails.ShelfStock(3, nil) do
			if line.Id == row.Id then wantNow = line.Percent end
		end
		for _, line in ChanceDetails.ShelfStock(3, 2) do
			if line.Id == row.Id then wantAfter = line.Percent end
		end
		okShelf = okShelf and near(row.Now, wantNow) and near(row.After, wantAfter)
	end
	check(okShelf, "Server ×2 pendant un ×4 : rayon sans Server Luck puis sous ×2")
else
	setState("none")
	local v = ChanceDetails.ForOffer("Luck3", ChanceDetails.PartsOf(player), 3)
	check(v ~= nil and v.WithoutWith == nil, "OddsWithoutWith coupé : vue « maintenant / après » (pas de WithoutWith)")
end

---------------------------------------------------------------- 6. jeu DEV, Luck P3 additive : sans / avec le boost
print("  6. jeu DEV (Luck P3 additive) : vues ×3 Luck, ×2 Luck, Server ×8 = tirage sans le boost, puis avec")
if ON then -- coupé (OddsConform) : pas de vue ×2 Luck ni de crochetage dans la vue, voir section 4
	local dev = tree(true)
	local devKids = rawget(dev, "kids")
	node("LuckRecal", dev, SOURCES["shared/LuckRecal.luau"])
	node("Lockpick", dev, SOURCES["shared/Lockpick.luau"])
	node("LuckP3", dev, SOURCES["shared/LuckP3.luau"])
	local D = loadNode(devKids.ChanceDetails)
	check(D.P3Sum({}) ~= nil, "jeu DEV : Luck P3 allumé (la vue refait le tirage additif)")
	-- Joueur de Cantin (Play DEV du 18/12) : dose ×3 active, gamepass ×2 possédé, Server ×2 ; et un joueur sans rien.
	STATES.cantin = { PassDoubleLuck = true, PersonalLuck = 3, PersonalLuckEndsAt = 5000, ws = { ServerLuck = 2 } }
	STATES.pass2server2 = { PassDoubleLuck = true, ws = { ServerLuck = 2 } }
	STATES.pass2server8luck3 = { PassDoubleLuck = true, PersonalLuck = 3, PersonalLuckEndsAt = 5000, ws = { ServerLuck = 8 } }
	-- Sommes attendues écrites à la main : ×N actifs additionnés (×1 sans aucun) ; colonne gauche sans le boost de l'offre.
	local CASES = {
		{ "Luck3", "cantin", "pass2server2", "cantin", 4, 7 },
		{ "DoubleLuck", "cantin", "server2luck3", "cantin", 5, 7 },
		{ "ServerLuck8", "cantin", "pass2luck3", "pass2server8luck3", 5, 13 },
		{ "Luck3", "none", "none", "luck3", 1, 3 },
		{ "DoubleLuck", "none", "none", "pass2", 1, 2 },
		{ "ServerLuck8", "none", "none", "server8", 1, 8 },
	}
	local function rowsOf(zone, box, state, picks)
		setState(state)
		local parts = D.PartsOf(player)
		parts.Picks = picks
		local out = {}
		for _, line in D.Box(zone, box, parts).Rarities do
			out[line.Id] = line.Percent
		end
		return out
	end
	for _, level in { 0, 1 } do -- 0 : pas de crochetage
		for _, case in CASES do
			local key, state, without, with, sumWithout, sumWith = case[1], case[2], case[3], case[4], case[5], case[6]
			for _, picks in (if level >= 1 then { 0, 4 } else { 0 }) do
				skillLevel = level
				local wantPicks = if level >= 1 then picks else nil
				local okAll, why, differs = true, "", false
				local sums = nil
				for zone = 1, 6 do
					skillLevel = level
					setState(state)
					local view = D.ForOffer(key, D.PartsOf(player), zone, picks)
					if view == nil then
						okAll, why = false, "aucune vue"
						break
					end
					sums = view.Sums
					local nowWW = if WW then view.WithoutWith == true else view.WithoutWith == nil
					if not nowWW then
						okAll, why = false, "WithoutWith"
					end
					for _, entry in view.Boxes do
						local wantNow = rowsOf(zone, entry.Box, if WW then without else state, wantPicks)
						local wantAfter = rowsOf(zone, entry.Box, with, wantPicks)
						local ok1, w1 = sameLines(entry.Rarities, "Now", wantNow)
						local ok2, w2 = sameLines(entry.Rarities, "After", wantAfter)
						if not (ok1 and ok2) then
							okAll, why = false, `zone {zone} {entry.Box} : {w1}{w2}`
						end
						for _, row in entry.Rarities do
							differs = differs or math.abs((row.Now or 0) - (row.After or 0)) > 1e-6
						end
					end
				end
				local label = `DEV {key}, joueur « {state} », Box Luck {tostring(level)}, crochetage {picks}`
				check(okAll, `{label} : Now = tirage {if WW then without else state}, After = tirage {with} {why}`)
				if WW then
					check(sums ~= nil and sums.Now == sumWithout and sums.After == sumWith and sums.Active == nil, `{label} : sommes ×{sumWithout} → ×{sumWith} ({sums and sums.Now} → {sums and sums.After})`)
					check(differs, `{label} : gauche ≠ droite`)
				end
			end
		end
	end
	skillLevel = nil
end

print(`{checks} vérification(s), {fails} échec(s)`)

--!nocheck
-- Banc odds2 (voir run.sh). Sources fournies par run.sh : SOURCES[chemin relatif à src] = texte ; attentes.luau (EXPECT, CRATE) collé avant.
-- Harnais repris de chancesvraies : faux arbre de modules (vrais Config, OpenLuck, ChanceDetails…), faux Workspace et faux joueur.
-- serveur par les vraies fonctions de StoreHeistService, extraites du texte.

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

local ON = VARIANTE == "on"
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

---------------------------------------------------------------- 0. le terrain (sinon : refaire attentes.py)
print(`  0. interrupteurs et Config ({VARIANTE})`)
check(Features.OddsBoostFix == ON and Features.OddsBoostFixDev == ON, `Features.OddsBoostFix et …Dev = {tostring(ON)}`)
check(Features.CrateLuck == ON and Features.CrateLuckDev == ON, `Features.CrateLuck et …Dev = {tostring(ON)}`)
check(ChanceDetails.CrateLuckOn() == ON, `ChanceDetails.CrateLuckOn() = {tostring(ON)}`)
check(OpenLuck.V2 == true and OpenLuck.Additive == true, "modèle de chance : V2 et additif")
check(ShelfOpen.LuckBoost == "AboveBox" and ShelfOpen.ShelfStepUp == 0.05 and ShelfOpen.Reveal.TableLuck == true, "ShelfOpen : LuckBoost AboveBox, ShelfStepUp 0,05, TableLuck")
local zoneCount = 0
for zone in Zones do
	zoneCount += 1
	check(EXPECT[zone] ~= nil, `zone {zone} : attentes présentes`)
end
check(zoneCount == 6, `6 zones ({zoneCount})`)
local SERVER_KEYS = { [2] = "ServerLuck2", [4] = "ServerLuck4", [8] = "ServerLuck8" }
for factor, key in SERVER_KEYS do
	local product = Monetization.ProductByKey[key]
	check(product ~= nil and product.Luck == factor and ChanceDetails.OfferKind(key) == "ServerLuck", `{key} : Server Luck ×{factor}`)
end
check(ChanceDetails.OfferKind("Luck3") == "PersonalLuck" and ShelfOpen.LuckV2.PersonalFactor == 3, "Luck3 : dose ×3")
check(Monetization.DoubleLuck.Attribute == "PassDoubleLuck" and Monetization.DoubleLuck.Factor == 2, "×2 Luck permanent : attribut PassDoubleLuck, ×2")
check(ChanceDetails.OfferKind("DoubleLuck") == (if Features.OddsConform == true then "PersonalLuck" else nil), "×2 Luck permanent : vue d'achat avec OddsConform (banc oddsconform), aucune sans")

---------------------------------------------------------------- le VRAI tirage (StoreHeistService, MonetizationService)
local HEIST = SOURCES["server/Services/StoreHeistService.luau"]
local MONEY = SOURCES["server/Services/MonetizationService.luau"]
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
	Items = loadNode(cfg.Items), Rarities = Rarities, ShelfBoxes = loadNode(cfg.ShelfBoxes), ShelfOpen = ShelfOpen,
	Zones = Zones, OpenLuck = OpenLuck, random = random, warnOnce = function() end, drawMutation = function() return nil end,
	Mutations = loadNode(cfg.Mutations), ItemWeight = loadNode(kids.ItemWeight),
}, { __index = _G }))
local drawLuck, drawLuckV2, drawShelfContent = fn()
-- startReveal : la chance passe bien par ces fonctions, et l'objet est tiré avec elle (sans crochetage : pas de recalage).
local revealBody = string.match(HEIST, "\nlocal function startReveal%(.-\nend\n") or ""
check(string.find(revealBody, "luck = drawLuckV2(player, config.TableLuck,", 1, true) ~= nil, "startReveal : chance = drawLuckV2 (modèle V2)")
check(string.find(revealBody, "drawShelfContent(box.Rarity, store.Zone, luck, nil, nil, nil, nil, player)", 1, true) ~= nil, "startReveal : objet tiré par drawShelfContent avec cette chance")
check(string.find(revealBody, "local recal: any = if picked ~= nil then", 1, true) ~= nil, "startReveal : recalage (LuckRecal) seulement après une série de crochetage")

local ATTRS = {}
local player = { GetAttribute = function(_, k) return ATTRS[k] end, UserId = 1, Name = "Ada" }
-- États du joueur et du serveur (attributs posés par le serveur seul dans le jeu).
local STATES = {
	none = {},
	luck3 = { PersonalLuck = 3, PersonalLuckEndsAt = 5000 },
	server2 = { ws = { ServerLuck = 2 } },
	server4 = { ws = { ServerLuck = 4 } },
	server8 = { ws = { ServerLuck = 8 } },
	pass2 = { PassDoubleLuck = true },
	pass2luck3 = { PassDoubleLuck = true, PersonalLuck = 3, PersonalLuckEndsAt = 5000 },
	server2luck3 = { PersonalLuck = 3, PersonalLuckEndsAt = 5000, ws = { ServerLuck = 2 } },
	gift2 = { GiftLuck = 2, GiftLuckEndsAt = 5000 },
	luck3fini = { PersonalLuck = 3, PersonalLuckEndsAt = 999 }, -- dose finie (heure du serveur : 1000)
	restreint8 = { policy = "restricted", ws = { ServerLuck = 8 } },
}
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
	for k, v in state.ws or {} do
		ATTR[k] = v
	end
end
local function serverDraw(boxRarity, zone)
	local reveal = ShelfOpen.Reveal
	if reveal.TableLuck then
		drawLuck()
	end
	local luck = drawLuckV2(player, reveal.TableLuck, if reveal.EventLuck then ATTR.LiveEventShelfLuck else ATTR.AdminAbuseShelfLuck)
	return drawShelfContent(boxRarity, zone, luck, nil, nil, nil, nil, player).Rarity
end
local N = 25000
local function tolerance(percent) -- 4,5 écarts types du tirage, 0,03 point au moins
	local p = math.clamp(percent / 100, 0, 1)
	return math.max(0.03, 4.5 * 100 * math.sqrt(p * (1 - p) / N))
end
local function simulate(zone, box, state)
	setState(state)
	local counts = {}
	for _ = 1, N do
		local rarity = serverDraw(box, zone)
		counts[rarity] = (counts[rarity] or 0) + 1
	end
	for rarity, count in counts do
		counts[rarity] = count / N * 100
	end
	return counts
end
local function orderOf(id)
	return Rarities.ById[id].Order
end
local function near(a, b)
	return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= 1e-6
end

---------------------------------------------------------------- 1. vue = attentes, chaque zone, chaque caisse, chaque bonus
print("  1. ChanceDetails.Box = attentes calculées à part (toutes zones, toutes caisses, tous bonus)")
local SCENARIOS = { "none", "luck3", "server2", "server4", "server8", "pass2", "pass2luck3", "server2luck3" }
local BEST, SECOND = {}, {}
for zone, boxes in EXPECT do
	local shelf = Rarities.ZoneOdds[zone]
	local listed = 0
	for box in boxes do
		listed += 1
		check(shelf ~= nil and (shelf[box] or 0) > 0, `zone {zone} : la caisse {box} des attentes est en rayon`)
		if BEST[zone] == nil or orderOf(box) > orderOf(BEST[zone]) then
			BEST[zone] = box
		end
	end
	for box in boxes do
		if box ~= BEST[zone] and (SECOND[zone] == nil or orderOf(box) > orderOf(SECOND[zone])) then
			SECOND[zone] = box
		end
	end
	local inGame = 0
	for _, weight in shelf or {} do
		if weight > 0 then
			inGame += 1
		end
	end
	check(inGame == listed, `zone {zone} : {listed} caisse(s) attendue(s), {inGame} en rayon`)
	for box, byScenario in boxes do
		for _, scenario in SCENARIOS do
			setState(scenario)
			local want = byScenario[scenario]
			local shown = ChanceDetails.Box(zone, box, ChanceDetails.PartsOf(player))
			local okAll, lines, sum = shown ~= nil, 0, 0
			for _, line in (shown and shown.Rarities) or {} do
				lines += 1
				sum += line.Percent
				if not near(line.Percent, want[line.Id]) then
					okAll = false
					print(string.format("     zone %d %s %s : %s affiché %.9f, attendu %s", zone, box, scenario, line.Id, line.Percent, tostring(want[line.Id])))
				end
			end
			local wanted = 0
			for _ in want do
				wanted += 1
			end
			check(okAll and lines == wanted and math.abs(sum - 100) < 1e-6, `zone {zone}, caisse {box}, {scenario} : vue = attentes ({lines} rareté(s), total {sum})`)
		end
	end
end
check(BEST[1] == "Uncommon" and BEST[2] == "Rare" and BEST[3] == "Rare" and BEST[4] == "Epic" and BEST[5] == "Legendary" and BEST[6] == "Secret", "meilleure caisse par zone : Peu commun, Rare, Rare, Épique, Légendaire, Secret")
-- Les mots de Cantin : zone 6, caisse Secret, 63 % et 22,3 %.
check(near(EXPECT[6].Secret.none.Secret, 63.45177665) and near(EXPECT[6].Secret.none.Mythic, 22.335025381), "zone 6, caisse Secret sans bonus : Secret 63,45 %, Mythique 22,34 % (les nombres vus par Cantin)")

---------------------------------------------------------------- 2. le VRAI tirage = attentes
print(`  2. vrai tirage du serveur = attentes ({N} tirages par cas)`)
math.randomseed(1812)
local SIM = {}
local function simCheck(zone, box, scenario)
	local drawn = simulate(zone, box, scenario)
	SIM[`{zone}.{box}.{scenario}`] = drawn
	local want = EXPECT[zone][box][scenario]
	local okAll, worst = true, ""
	for rarity, percent in want do
		local got = drawn[rarity] or 0
		if math.abs(got - percent) > tolerance(percent) then
			okAll = false
			worst = string.format("%s tiré %.3f %% pour %.3f %%", rarity, got, percent)
		end
	end
	for rarity in drawn do
		if want[rarity] == nil then
			okAll = false
			worst = `{rarity} tiré mais absent des attentes`
		end
	end
	check(okAll, `zone {zone}, caisse {box}, {scenario} : tirage = attentes {worst}`)
end
for zone = 1, 6 do
	for _, scenario in SCENARIOS do
		simCheck(zone, BEST[zone], scenario)
	end
	for _, scenario in { "none", "luck3", "server4", "pass2luck3" } do
		simCheck(zone, SECOND[zone], scenario)
	end
end

---------------------------------------------------------------- 3. meilleure caisse : la chance n'y change pas la rareté (règle du tirage)
print("  3. meilleure caisse de la zone : Now = After ET tirage inchangé ; caisse en dessous : After ≠ Now ET tirage différent")
for zone = 1, 6 do
	local best, second = BEST[zone], SECOND[zone]
	local top = best -- la rareté la plus haute de la zone
	local same = true
	for _, scenario in SCENARIOS do
		for rarity, percent in EXPECT[zone][best][scenario] do
			if not near(percent, EXPECT[zone][best].none[rarity]) then
				same = false
			end
		end
	end
	check(same, `zone {zone}, caisse {best} : attentes identiques avec ou sans bonus (aucune rareté de la zone au-dessus d'elle)`)
	local drawnSame = true
	for _, scenario in SCENARIOS do
		for rarity, percent in EXPECT[zone][best].none do
			local a, b = SIM[`{zone}.{best}.none`][rarity] or 0, SIM[`{zone}.{best}.{scenario}`][rarity] or 0
			if math.abs(a - b) > 2 * tolerance(percent) then
				drawnSame = false
			end
		end
	end
	check(drawnSame, `zone {zone}, caisse {best} : le vrai tirage ne bouge pas non plus (×3 Luck, Server Luck ×2 / ×4 / ×8, ×2 Luck)`)
	-- Caisse en dessous : la rareté du dessus monte, dans les attentes ET dans le tirage.
	local before, after = EXPECT[zone][second].none[top], EXPECT[zone][second].luck3[top]
	check(after > before * 2.5, string.format("zone %d, caisse %s : %s attendu %.3f %% → %.3f %% avec ×3 Luck", zone, second, top, before, after))
	local drawnBefore, drawnAfter = SIM[`{zone}.{second}.none`][top] or 0, SIM[`{zone}.{second}.luck3`][top] or 0
	check(drawnAfter - drawnBefore > (after - before) / 2, string.format("zone %d, caisse %s : %s tiré %.3f %% → %.3f %% avec ×3 Luck", zone, second, top, drawnBefore, drawnAfter))
end

---------------------------------------------------------------- 4. vue d'achat (ForOffer) : Now et After
print("  4. vue d'achat : colonnes Now et After = attentes")
-- offer : clé ; state : état avant l'achat ; now, after : scénarios attendus dans chaque colonne.
-- active : Server Luck achetée pendant une plus forte (en file) : 3e colonne « quand il tournera ».
local function offerCase(key, state, now, after, active)
	setState(state)
	local parts = ChanceDetails.PartsOf(player)
	for zone = 1, 6 do
		local view = ChanceDetails.ForOffer(key, parts, zone)
		local okAll, boxes, why = view ~= nil and view.Columns[1] == "Now" and view.Columns[2] == "After" and view.Columns[3] == (if active then "Active" else nil), 0, ""
		for _, box in (view and view.Boxes) or {} do
			boxes += 1
			local expected = EXPECT[zone][box.Box]
			for _, row in box.Rarities do
				local wantNow, wantAfter = expected and expected[now][row.Id], expected and expected[after][row.Id]
				if not near(row.Now, wantNow) or not near(row.After, wantAfter) or (active ~= nil and not near(row.Active, expected and expected[active][row.Id])) then
					okAll = false
					why = string.format("(caisse %s, %s : Now %.6f pour %s, After %.6f pour %s)", box.Box, row.Id, row.Now, tostring(wantNow), row.After or -1, tostring(wantAfter))
				end
			end
			if box.Box == BEST[zone] and now == "none" then
				for _, row in box.Rarities do
					if not near(row.Now, row.After) then
						okAll = false
						why = `(meilleure caisse {box.Box} : Now ≠ After)`
					end
				end
			end
		end
		local wantBoxes = 0
		for _ in EXPECT[zone] do
			wantBoxes += 1
		end
		check(okAll and boxes == wantBoxes, `{key}, joueur « {state} », zone {zone} : Now = {now}, After = {after} {why}`)
	end
end
offerCase("Luck3", "none", "none", "luck3")
offerCase("Luck3", "luck3", "luck3", "luck3") -- dose en cours : un rachat ajoute du temps, pas de chance
offerCase("Luck3", "luck3fini", "none", "luck3")
offerCase("Luck3", "server2", "server2", "server2luck3")
offerCase("ServerLuck2", "none", "none", "server2")
offerCase("ServerLuck4", "none", "none", "server4")
offerCase("ServerLuck8", "none", "none", "server8")
offerCase("ServerLuck2", "luck3", "luck3", "server2luck3")
offerCase("ServerLuck2", "server4", "server4", "server4", "server2") -- un ×2 acheté pendant un ×4 attend : After = ce qui tourne
-- ×2 Luck permanent : compris dans Now ; la dose ×3 le multiplie (OpenLuck.PersonalFactorOf = dose × gamepass).
setState("pass2")
local partsPass = ChanceDetails.PartsOf(player)
check(partsPass.Personal == 2, `×2 Luck permanent : Parts.Personal = 2 ({tostring(partsPass.Personal)})`)
check(partsPass.Pass == (if ON then 2 else nil), `×2 Luck permanent : Parts.Pass = {if ON then "2" else "nil (coupé)"} ({tostring(partsPass.Pass)})`)
setState("pass2luck3")
check(OpenLuck.PersonalFactorOf(player) == 6, "tirage : gamepass ×2 et dose ×3 = chance personnelle ×6 (OpenLuck.PersonalFactorOf)")
if ON then
	offerCase("Luck3", "pass2", "pass2", "pass2luck3")
	offerCase("Luck3", "pass2luck3", "pass2luck3", "pass2luck3")
else
	offerCase("Luck3", "pass2", "pass2", "luck3") -- comme avant : la dose seule dans After
	offerCase("Luck3", "pass2luck3", "pass2luck3", "luck3")
end
setState("none")
check(ChanceDetails.PartsOf(player).Pass == (if ON then 1 else nil), "sans gamepass : Parts.Pass = 1 (nil coupé)")

---------------------------------------------------------------- 5. caisse exclusive
print("  5. caisse exclusive : chance du joueur, vue = tirage")
local CRATE_IDS = { "Exclusive_DiscoBall", "Exclusive_GoldenGramophone", "Exclusive_GoldenRocket", "Exclusive_CrystalSkull", "Exclusive_NeonJukebox", "Exclusive_GoldenPlanet" }
local crate = Monetization.Crate
-- L-985 (Cantin 22/12) : ExclusiveCrateFive allumé, 5 cases. Mêmes totaux par rareté : la Disco Ball porte les 60 % d'Épique, le
-- Golden Gramophone les 25 % de Légendaire ; attentes et textes écrits à la main.
local FIVE = Features.ExclusiveCrateFive == true
local BASE = { 30, 30, 25, 10, 4, 1 }
if FIVE then
	CRATE_IDS = { "Exclusive_DiscoBall", "Exclusive_GoldenGramophone", "Exclusive_CrystalSkull", "Exclusive_NeonJukebox", "Exclusive_GoldenPlanet" }
	BASE = { 60, 25, 10, 4, 1 }
	CRATE = {
		[1] = { 60, 25, 10, 4, 1 }, [1.5] = { 40, 37.5, 15, 6, 1.5 }, [2] = { 20, 50, 20, 8, 2 }, [2.5] = { 0, 62.5, 25, 10, 2.5 },
		[3] = { 0, 62.5, 25, 10, 2.5 }, [5] = { 0, 62.5, 25, 10, 2.5 }, [6] = { 0, 62.5, 25, 10, 2.5 }, [8] = { 0, 62.5, 25, 10, 2.5 },
	}
end
local CELLS = #BASE
local sameConfig = #crate.Items == CELLS and #crate.Odds == CELLS
for index, want in BASE do
	sameConfig = sameConfig and crate.Odds[index] == want and crate.Items[index] == CRATE_IDS[index]
end
check(sameConfig, `Monetization.Crate : {CELLS} cases à {table.concat(BASE, " / ")}`)
-- Le vrai tirage : drawCrate, et le bloc de grantCrate qui lui donne ses poids, extraits de MonetizationService.
local drawCrate = (function()
	local f = assert(loadstring(grab(MONEY, "(local function drawCrate%(.-\nend\n)") .. "\nreturn drawCrate", "drawCrate"))
	setfenv(f, setmetatable({ CRATE = crate, crateRandom = random, finite = function(v)
		return if type(v) == "number" and v == v and math.abs(v) < math.huge then v else 0
	end }, { __index = _G }))
	return f()
end)()
-- Le bloc de grantCrate qui calcule les poids, puis SON appel de drawCrate, tel qu'écrit : grantOdds rend les poids que le
-- vrai appel passe au tirage (nil : Crate.Odds) et la chance notée.
local wiring, call = string.match(MONEY, "\n(\tlocal luckOdds: { number }%? = nil\n.-)\n\tfor _ = 1, pack%.Count do\n\t\ttable%.insert%(got, (drawCrate%([^\n]-%))%)\n\tend\n")
check(wiring ~= nil and call ~= nil, "grantCrate : bloc de la chance de la caisse et appel de drawCrate trouvés")
wiring, call = wiring or "local luckOdds, crateLuck = nil, 1", call or "drawCrate()"
local grantOdds = (function()
	local f = assert(loadstring("local player = ...\n" .. wiring .. "\nlocal passed = nil\nlocal function drawCrate(odds) passed = odds return \"\" end\nlocal _ = " .. call .. "\nreturn passed, crateLuck", "grantCrate (extrait)"))
	setfenv(f, setmetatable({ CRATE = crate, Shared = shared, warn = function(text) print("     warn " .. text) end, lazy = function(_, parent, name)
		return loadNode(rawget(parent, "kids")[name])
	end }, { __index = _G }))
	return f
end)()
local TEXTS = {
	[1] = { "30%", "30%", "25%", "10%", "4%", "1%" },
	[2] = { "10%", "10%", "50%", "20%", "8%", "2%" },
	[3] = { "0%", "0%", "62.5%", "25%", "10%", "2.5%" },
}
if FIVE then
	TEXTS = { [1] = { "60%", "25%", "10%", "4%", "1%" }, [2] = { "20%", "50%", "20%", "8%", "2%" }, [3] = { "0%", "62.5%", "25%", "10%", "2.5%" } }
end
TEXTS[5], TEXTS[6], TEXTS[8] = TEXTS[3], TEXTS[3], TEXTS[3]
-- état → chance de la caisse attendue (avec CrateLuck) : bonus additifs, cadeau du groupe multiplié, compte restreint sans
-- Server Luck, dose finie sans effet.
local CRATE_CASES = {
	{ "none", 1 }, { "luck3", 3 }, { "server2", 2 }, { "server8", 8 }, { "pass2", 2 }, { "pass2luck3", 6 }, { "server2luck3", 5 },
	{ "gift2", 2 }, { "luck3fini", 1 }, { "restreint8", 1 },
}
local M = 200000
for _, case in CRATE_CASES do
	local state, luckOn = case[1], case[2]
	local luck = if ON then luckOn else 1
	local want = CRATE[luck]
	setState(state)
	local parts = ChanceDetails.PartsOf(player)
	check(ChanceDetails.CrateLuck(parts) == luck, `caisse, joueur « {state} » : chance ×{luck} ({tostring(ChanceDetails.CrateLuck(parts))})`)
	local percents = ChanceDetails.CratePercents(parts)
	local okPercents = #percents == CELLS
	for index = 1, CELLS do
		okPercents = okPercents and near(percents[index], want[index])
	end
	check(okPercents, `caisse, « {state} » : chances de chaque case = attentes ({table.concat(percents, " / ")})`)
	if luck == 1 then
		local weights = ChanceDetails.CrateWeights(ChanceDetails.CrateLuck(parts))
		local exact = true
		for index, base in BASE do
			exact = exact and weights[index] == base and percents[index] == base
		end
		check(exact, `caisse, « {state} » : à ×1, exactement {table.concat(BASE, " / ")}`)
	end
	local texts = ChanceDetails.CrateTexts(parts)
	if ON then
		check(type(texts) == "table" and table.concat(texts, " ") == table.concat(TEXTS[luck], " "), `caisse, « {state} » : textes des cases « {table.concat(TEXTS[luck], " ")} » (lu : {if texts then table.concat(texts, " ") else "nil"})`)
	else
		check(texts == nil, `caisse, « {state} » : CrateTexts nil (coupé : le contrôleur écrit Crate.Odds)`)
	end
	-- Vue d'achat des trois lots.
	for _, key in { "Crate1", "Crate3", "Crate10" } do
		local view = ChanceDetails.ForOffer(key, parts, 1)
		local box = view and view.Boxes[1]
		local okView = view ~= nil and view.Kind == "Crate" and #view.Columns == 1 and view.Columns[1] == "Now" and box ~= nil and #box.Items == CELLS
		local seen = 0
		for _, row in (box and box.Items) or {} do
			local index = table.find(CRATE_IDS, row.Id)
			if index and near(row.Now, want[index]) and row.After == nil then
				seen += 1
			end
		end
		check(okView and seen == CELLS, `{key}, « {state} » : vue d'achat = {CELLS} objets aux chances attendues, colonne Now seule ({seen})`)
	end
	-- Le vrai tirage, avec les poids que grantCrate lui passe.
	local odds, crateLuck = grantOdds(player)
	check(crateLuck == luck and (odds == nil) == (not ON), `grantCrate, « {state} » : chance ×{luck}{if ON then "" else ", aucun poids (coupé : Crate.Odds)"} (lu : ×{tostring(crateLuck)}, poids {tostring(odds ~= nil)})`)
	local counts = {}
	for _ = 1, M do
		local id = drawCrate(odds)
		counts[id] = (counts[id] or 0) + 1
	end
	local okDraw, detail = true, {}
	for index, id in CRATE_IDS do
		local got = (counts[id] or 0) / M * 100
		local p = want[index] / 100
		table.insert(detail, string.format("%.2f", got))
		if want[index] == 0 then
			okDraw = okDraw and counts[id] == nil
		elseif math.abs(got - want[index]) > math.max(0.03, 4.5 * 100 * math.sqrt(p * (1 - p) / M)) then
			okDraw = false
		end
	end
	check(okDraw, `caisse, « {state} » : {M} vrais tirages = attentes ({table.concat(detail, " / ")})`)
end
-- Chances intermédiaires (bonus fractionnaires possibles : arbre, cadeau) : la règle seule.
for _, luck in { 1.5, 2.5 } do
	local weights = ChanceDetails.CrateWeights(luck)
	local total = 0
	for _, weight in weights do
		total += weight
	end
	local okAll = true
	for index = 1, CELLS do
		okAll = okAll and near(100 * weights[index] / total, CRATE[luck][index])
	end
	check(okAll, `caisse, chance ×{luck} : poids = attentes`)
end
check(string.find(MONEY, "local function crateOdds(index: number): number?", 1, true) ~= nil, "cote « 1 IN N » de l'ouverture (crateOdds) : inchangée, celle de l'objet")

print(`{checks} vérification(s), {fails} échec(s)`)

--!nocheck
-- Banc chancesvraies (voir run.sh). Sources fournies par run.sh : SOURCES[chemin relatif à src] = texte.
-- Faux arbre de modules (vrais Config, vrais Shared/OpenLuck, ChanceDetails…), faux Workspace et faux joueur ; tirage du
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

---------------------------------------------------------------- 1. les offres de Luck montrent leurs chances
print("  1. offres de Luck : chances montrées (Features.LuckOddsHidden, LuckOddsHiddenDev)")
local FEATURES = SOURCES["shared/Config/Features.luau"]
check(string.find(FEATURES, "\n\tLuckOddsHidden = false,", 1, true) ~= nil, "Features.LuckOddsHidden = false (chances des offres de Luck montrées en PROD)")
check(string.find(FEATURES, "\n\tLuckOddsHiddenDev = false,", 1, true) ~= nil, "Features.LuckOddsHiddenDev = false (et dans le jeu DEV)")
for _, isDev in { false, true } do
	local shared = tree(isDev)
	local Monetization = loadNode(rawget(rawget(shared, "kids").Config, "kids").Monetization)
	check(Monetization.LuckOddsHidden == false, `Monetization.LuckOddsHidden faux dans le jeu {if isDev then "DEV" else "PROD"} ({tostring(Monetization.LuckOddsHidden)})`)
	check(Monetization.ChanceView == true, `Monetization.ChanceView vrai dans le jeu {if isDev then "DEV" else "PROD"} (vue des chances allumée)`)
end

---------------------------------------------------------------- 2. sources du serveur : la vue suit ces règles
print("  2. sources du serveur (startReveal, admin abuse, méga tirage)")
local HEIST = "server/Services/StoreHeistService.luau"
local revealBody = string.match(SOURCES[HEIST] or "", "\nlocal function startReveal%(.-\nend\n")
check(revealBody ~= nil, "StoreHeistService.startReveal trouvé")
revealBody = revealBody or ""
local function inReveal(text)
	return string.find(revealBody, text, 1, true)
end
local eventAt = inReveal('luck = drawLuckV2(player, config.TableLuck, if config.EventLuck then Workspace:GetAttribute("LiveEventShelfLuck") else Workspace:GetAttribute("AdminAbuseShelfLuck"))')
check(eventAt ~= nil, "startReveal : bonus d'événement = LiveEventShelfLuck si Reveal.EventLuck, sinon AdminAbuseShelfLuck (règle recopiée par ChanceDetails.PartsOf)")
local megaAt = inReveal("pcall(StoreHeistService.AdminLuckBoost :: any, player)")
local megaMul = megaAt and string.find(revealBody, "luck *= boost", megaAt, true)
check(eventAt ~= nil and megaAt ~= nil and megaMul ~= nil and megaAt > eventAt, "startReveal : méga tirage (AdminLuckBoost) multiplié après drawLuckV2 (luck *= boost)")
local drawAt = inReveal("drawShelfContent(box.Rarity, store.Zone, luck,")
check(megaMul ~= nil and drawAt ~= nil and drawAt > megaMul, "startReveal : l'objet est tiré avec la luck qui comprend le méga tirage")
check(has("server/Services/AdminTargetService.luau", "setAttribute(target, AdminTarget.LuckAttribute, factor)"), "AdminTargetService : le méga tirage en cours est l'attribut AdminTarget.LuckAttribute du joueur")
check(has("server/Services/AdminAbuseService.luau", "Workspace:SetAttribute(AdminAbuse.LuckAttribute, effects.ShelfLuck)"), "AdminAbuseService : la luck de l'admin abuse est l'attribut AdminAbuse.LuckAttribute du Workspace")

---------------------------------------------------------------- 3. vue contre tirage du serveur
local shared = tree(false)
local kids = rawget(shared, "kids")
local cfg = rawget(kids.Config, "kids")
local ChanceDetails = loadNode(kids.ChanceDetails)
local OpenLuck = loadNode(kids.OpenLuck)
local ShelfOpen = loadNode(cfg.ShelfOpen)
local AdminAbuse = loadNode(cfg.AdminAbuse)
local AdminTarget = loadNode(cfg.AdminTarget)
local SkillTree = loadNode(cfg.SkillTree)
print("  3. vue « Détails des chances » contre le tirage du serveur (100 000 tirages par cas)")
check(OpenLuck.V2 == true and OpenLuck.Additive == true, `modèle de chance du 13/12 : V2 et additif (V2 {tostring(OpenLuck.V2)}, additif {tostring(OpenLuck.Additive)})`)
-- 18/12 (odds2) : attentes refaites pour la Config du 18/12, calculées à part (tools/ironix/bancs/odds2-banc/attentes.py :
-- zone 4, caisse Rare, Server ×2 + ×3 Luck = ×5 additif, BoxLuck sans effet depuis le crochetage (L-941), bonus d'événement
-- rallumé par LuckRushEffect : Reveal.EventLuck vrai, donc LiveEventShelfLuck compte et AdminAbuseShelfLuck seul ne compte plus).
check(ShelfOpen.Reveal.TableLuck == true and ShelfOpen.Reveal.EventLuck == true, "Config du 18/12 : Reveal.TableLuck vrai, Reveal.EventLuck vrai (sinon : refaire les attentes)")
check(AdminAbuse.LuckAttribute == "AdminAbuseShelfLuck" and AdminTarget.LuckAttribute == "AdminMegaLuck", "attributs AdminAbuseShelfLuck (Workspace) et AdminMegaLuck (joueur)")

local src = SOURCES[HEIST]
local function grab(pattern)
	local body = string.match(src, pattern)
	assert(body, "introuvable dans StoreHeistService : " .. pattern)
	return body
end
local chunk = table.concat({
	grab("(local function drawLuck%(.-\nend\n)"),
	grab("(local lastTableLuck = 1\ndo\n.-\nend\n)"),
	grab("(local function drawLuckV2%(.-\nend\n)"),
	grab("(local function drawItem%(.-\nend\n)"), grab("(local function drawItemNear%(.-\nend\n)"),
	grab("(local function itemRarityWeights%(.-\nend\n)"), grab("(local function drawItemRarity%(.-\nend\n)"),
	grab("(local function drawItemIn%(.-\nend\n)"), grab("(local function drawShelfContent%(.-\nend\n)"),
}, "\n") .. "\nreturn drawLuck, drawLuckV2, drawShelfContent"
local fn = assert(loadstring(chunk, "StoreHeistService (extrait)"))
local random = { NextNumber = function() return math.random() end, NextInteger = function(_, a, b) return math.random(a, b) end }
setfenv(fn, setmetatable({
	Items = loadNode(cfg.Items), Rarities = loadNode(cfg.Rarities), ShelfBoxes = loadNode(cfg.ShelfBoxes), ShelfOpen = ShelfOpen,
	Zones = loadNode(cfg.Zones), OpenLuck = OpenLuck, random = random, warnOnce = function() end, drawMutation = function() return nil end,
	Mutations = loadNode(cfg.Mutations), ItemWeight = loadNode(kids.ItemWeight),
}, { __index = _G }))
local drawLuck, drawLuckV2, drawShelfContent = fn()

-- Joueur : Server Luck ×2 (Workspace), ×3 Luck en cours, BoxLuck niveau 2, compte non restreint ; méga tirage selon le cas.
local PLAYER_ATTR = { PaidRandomItems = "allowed", PersonalLuck = 3, PersonalLuckEndsAt = 5000, [SkillTree.AttributePrefix .. "BoxLuck"] = 2 }
local player = { GetAttribute = function(_, k) return PLAYER_ATTR[k] end, UserId = 1, Name = "Ada" }

-- Le tirage du serveur pour une ouverture, dans l'ordre de startReveal (sans tuto ni choix de l'admin ni crochetage).
local function serverDraw(boxRarity, zone)
	local reveal = ShelfOpen.Reveal
	if reveal.TableLuck then
		drawLuck()
	end
	local luck = drawLuckV2(player, reveal.TableLuck, if reveal.EventLuck then ATTR.LiveEventShelfLuck else ATTR.AdminAbuseShelfLuck)
	local boost = PLAYER_ATTR.AdminMegaLuck -- AdminTargetService.TakeLuck : le facteur posé par l'admin
	if type(boost) == "number" and boost > 1 and boost < math.huge then
		luck *= boost
	end
	local content = drawShelfContent(boxRarity, zone, luck, nil, nil, nil, nil, player)
	return content.Rarity
end

local N = 100000
-- expected : bornes littérales du % d'Épique (mesuré sur le tirage du serveur, Config du 13/12).
local function case(label, zone, boxRarity, workspaceAttr, mega, epicLow, epicHigh)
	table.clear(ATTR)
	for k, v in workspaceAttr do
		ATTR[k] = v
	end
	PLAYER_ATTR.AdminMegaLuck = mega
	local parts = ChanceDetails.PartsOf(player)
	local shown = ChanceDetails.Box(zone, boxRarity, parts)
	check(shown ~= nil, `{label} : ChanceDetails.Box rend une vue`)
	if shown == nil then
		return
	end
	local counts = {}
	for _ = 1, N do
		local rarity = serverDraw(boxRarity, zone)
		counts[rarity] = (counts[rarity] or 0) + 1
	end
	local sum, shownEpic, drawnEpic = 0, 0, 0
	local seen = {}
	for _, line in shown.Rarities do
		seen[line.Id] = true
		sum += line.Percent
		local drawn = (counts[line.Id] or 0) / N * 100
		if line.Id == "Epic" then
			shownEpic, drawnEpic = line.Percent, drawn
		end
		print(string.format("     %-22s %-9s affiché %8.4f %%   tiré %8.4f %%", label, line.Id, line.Percent, drawn))
		check(math.abs(line.Percent - drawn) <= 0.5, string.format("%s : %s affiché %.3f %% = tiré %.3f %% (écart ≤ 0,5 point)", label, line.Id, line.Percent, drawn))
	end
	for rarity, count in counts do
		check(seen[rarity] == true, `{label} : {rarity} tiré {count} fois mais absent de la vue`)
	end
	check(math.abs(sum - 100) < 1e-6, string.format("%s : la vue fait 100 %% (%.6f)", label, sum))
	check(drawnEpic >= epicLow and drawnEpic <= epicHigh, string.format("%s : Épique tiré par le serveur %.3f %% dans [%s ; %s]", label, drawnEpic, epicLow, epicHigh))
	check(shownEpic >= epicLow and shownEpic <= epicHigh, string.format("%s : Épique affiché %.3f %% dans [%s ; %s]", label, shownEpic, epicLow, epicHigh))
	return parts, shown
end

math.randomseed(1312)
-- A. Témoin : ni admin abuse ni méga tirage (la vue était déjà juste ici).
case("A sans admin abuse", 4, "Rare", { ServerLuck = 2 }, nil, 5.0, 5.75) -- calcul à part : 5,373 %
-- B. Admin abuse Luck ×2 (événement en cours, bonus des événements coupé dans la cinématique) : le défaut de l'audit.
--    LiveEventShelfLuck = 4 en même temps : la vue ne doit pas le prendre (Reveal.EventLuck coupé).
--    18/12 : Reveal.EventLuck vrai : c'est LiveEventShelfLuck (×4, qui comprend déjà le boost de l'admin abuse) qui compte.
local partsB = case("B admin abuse ×2", 4, "Rare", { ServerLuck = 2, AdminAbuseShelfLuck = 2, LiveEventShelfLuck = 4 }, nil, 16.6, 17.55) -- calcul à part : 17,076 %
check(partsB ~= nil and partsB.Event == 4, `B : PartsOf.Event = 4, le bonus d'événement que startReveal compte (lu : {tostring(partsB and partsB.Event)})`)
-- C. Admin abuse ×2 et méga tirage ×3 d'un admin sur ce joueur (prochaine ouverture).
local partsC = case("C admin abuse ×2, méga ×3", 4, "Rare", { ServerLuck = 2, AdminAbuseShelfLuck = 2 }, 3, 13.2, 14.15) -- calcul à part : 13,685 % (AdminAbuseShelfLuck seul ne compte plus)
check(partsC ~= nil and partsC.Mega == 3, `C : PartsOf.Mega = 3, le méga tirage en cours (lu : {tostring(partsC and partsC.Mega)})`)

-- D. La vue d'achat (ForOffer, colonne Now) suit le même calcul : offre ×3 Luck, admin abuse ×2, zone 4, caisse Rare.
table.clear(ATTR)
ATTR.ServerLuck = 2
ATTR.AdminAbuseShelfLuck = 2
PLAYER_ATTR.AdminMegaLuck = nil
local view = ChanceDetails.ForOffer("Luck3", ChanceDetails.PartsOf(player), 4)
local epicNow = nil
for _, box in (view and view.Boxes) or {} do
	if box.Box == "Rare" then
		for _, row in box.Rarities do
			if row.Id == "Epic" then
				epicNow = row.Now
			end
		end
	end
end
check(type(epicNow) == "number" and epicNow >= 5.0 and epicNow <= 5.75, `D : offre ×3 Luck, caisse Rare, colonne Now : Épique {tostring(epicNow)} % dans [5.0 ; 5.75] (comme A : AdminAbuseShelfLuck seul ne compte plus)`)

print(`{checks} vérification(s), {fails} échec(s)`)

-- Banc coteobjet, règles pures. Attentes en littéraux (calculées à la main d'après Config : Shiny 6, Gold 3, Neon 2,
-- Diamond 1,5, Glitch 1, Hacked 0,5, Rainbow 0,2, aucune 85,8 ; Disco 5 % ×3, Meteor 4 % ×4 ; échelle de cote de la zone 1 :
-- 2 à 50, de la zone 6 : 5 à 500 milliards, haut à 1e9).
local ON = CO_PASS == "on"
local space = { GetAttribute = function(_, k) return ATTR[k] end, GetServerTimeNow = function() return 1000 end }
FAKES.game = setmetatable({ GameId = 0, PlaceId = 0 }, { __index = function(_, key)
	if key == "GetService" then
		return function(_, name)
			return if name == "Workspace" then space else setmetatable({}, { __index = function() return function() return nil end end })
		end
	end
	return function() return nil end
end })
FAKES.workspace = space
local function build(names)
	local shared = tree(false)
	local kids = rawget(shared, "kids")
	for _, name in names do
		node(name, shared, SOURCES[`shared/{name}.luau`])
	end
	local Features = loadNode(rawget(kids.Config, "kids").Features)
	node("LiveFeatures", shared, { On = function(name) return Features[name] == true end })
	return shared, kids, rawget(kids.Config, "kids")
end
local function near(a, b, tol)
	return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= (tol or 1e-9)
end
local function rows(lines)
	local out, sum = {}, 0
	for _, line in lines do
		out[line.Id] = line.Percent
		sum += line.Percent
	end
	return out, sum
end
local shared, kids, cfg = build({ "KeptOdds", "EventMutations", "ZoneLuckScale" })
local Mutations = loadNode(cfg.Mutations)
local KeptOdds = loadNode(kids.KeptOdds)
local EventMutations = loadNode(kids.EventMutations)
local ItemOdds = loadNode(kids.ItemOdds)
local ChanceDetails = loadNode(kids.ChanceDetails)

-- 1. KeptOdds
check(KeptOdds.On() == ON, `ItemKeepsOdds = {ON}`)
local mid = 10 ^ 4.5
if ON then
	check(KeptOdds.Shown(mid, 1) == 10, `zone 1, cote au milieu de l'échelle : 10 (lu {KeptOdds.Shown(mid, 1)})`)
	check(near(KeptOdds.Shown(mid, 6), 50e9, 10), `zone 6, milieu : 50 milliards (lu {KeptOdds.Shown(mid, 6)})`)
	check(near(KeptOdds.Shown(1e12, 6), 500e9, 10), "au-delà du haut : 500 milliards")
	check(KeptOdds.Shown(5300, nil) == 5300, "sans échelle de zone : la cote du plan (caisse exclusive)")
	check(KeptOdds.Gift(0.1, 1) == 6, `colis offert, 0,1 % (1 sur 1 000), zone 1 : 6 (2 × 25^(1/3) = 5,85 ; lu {KeptOdds.Gift(0.1, 1)})`)
else
	check(KeptOdds.Shown(mid, 1) == nil and KeptOdds.Shown(5300, nil) == nil and KeptOdds.Gift(0.1, 1) == nil, "coupé : aucune cote")
end
for _, bad in { "12", 0 / 0, math.huge, -5, 0, {}, true } do
	check(KeptOdds.Sanitize(bad) == nil, `valeur illisible refusée ({tostring(bad)})`)
end
check(KeptOdds.Sanitize(nil) == nil and KeptOdds.Sanitize(1) == 2 and KeptOdds.Sanitize(37.4) == 37 and KeptOdds.Sanitize(1e300) == 1e15, "bornes 2 et 1e15, entier")

-- 2. mutations connues, même coupées
check(Mutations.IsValid({ Effect = "Disco" }) and Mutations.Sanitize({ Effect = "Meteor" }).Effect == "Meteor", "Disco et Meteor gardées par Sanitize et IsValid")
check(near(Mutations.IncomeMultiplier({ Effect = "Disco" }, 10), 3) and near(Mutations.IncomeMultiplier({ Effect = "Meteor" }, 10), 4), "revenu ×3 et ×4")
check(Mutations.Label({ Effect = "Disco" }) == "DISCO" and Mutations.ItemName("Soda", { Effect = "Meteor" }) == "Meteor Soda", "étiquettes")
check(#Mutations.Effects == 7, "les 7 effets ordinaires seuls dans les tirages et l'index")

-- 3. tirage : la fonction du serveur, extraite
local body = string.match(SOURCES["server/Services/StoreHeistService.luau"], "(local function drawMutation%(.-\nend\n)")
check(body ~= nil, "StoreHeistService.drawMutation trouvée")
local draws, state = 0, 7
local rng = { NextNumber = function()
	draws += 1
	state = (state * 16807) % 2147483647
	return state / 2147483647
end }
local Items = loadNode(cfg.Items)
local fn = assert(loadstring(body .. "\nreturn drawMutation"))
setfenv(fn, setmetatable({ Items = Items, Mutations = Mutations, OpenLuck = { V2 = false }, random = rng }, { __index = _G }))
local drawMutation = fn()
local ITEM = "Z1_ChocolatDeDubai"
local NATURAL = { Shiny = 6, Gold = 3, Neon = 2, Diamond = 1.5, Glitch = 1, Hacked = 0.5, Rainbow = 0.2, None = 85.8 }
local EXPECTED = {
	Disco = { Shiny = 5.7, Gold = 2.85, Neon = 1.9, Diamond = 1.425, Glitch = 1, Hacked = 0.5, Rainbow = 0.2, Disco = 4.915, None = 81.51 },
	MeteorShower = { Shiny = 5.76, Gold = 2.88, Neon = 1.92, Diamond = 1.44, Glitch = 0.96, Hacked = 0.5, Rainbow = 0.2, Meteor = 3.972, None = 82.368 },
}
local TUTORIAL
for _, item in Items.List do
	if item.TutorialOnly then
		TUTORIAL = item.Id
	end
end
for _, theme in { "Disco", "MeteorShower", "MoneyRain", "" } do
	ATTR.AdminAbuseTheme = if theme ~= "" then theme else nil
	local want = if ON and EXPECTED[theme] then EXPECTED[theme] else NATURAL
	local name = if theme == "" then "sans événement" else theme
	local lines = ChanceDetails.Mutations({})
	local seen, sum = rows(lines)
	local same = near(sum, 100, 1e-6) and lines[#lines].Id == "None"
	for id, percent in want do
		same = same and near(seen[id], percent, 1e-6)
	end
	for id in seen do
		same = same and want[id] ~= nil
	end
	check(same, `{name} : la vue des chances = les valeurs attendues, somme 100, « None » en dernier`)
	local count = {}
	draws = 0
	for _ = 1, 100000 do
		local got = drawMutation(ITEM)
		local id = if got then got.Effect else "None"
		count[id] = (count[id] or 0) + 1
	end
	local worst = 0
	for id, percent in want do
		worst = math.max(worst, math.abs((count[id] or 0) / 1000 - percent))
	end
	for id in count do
		if want[id] == nil then
			worst = 100
		end
	end
	check(worst < 0.4, `{name} : 100 000 tirages = la vue (écart max {worst} point)`)
	check(draws == (if want == NATURAL then 100000 else 200000), `{name} : {if want == NATURAL then "aucun tirage en plus" else "un tirage en plus"}`)
	if TUTORIAL then
		check(drawMutation(TUTORIAL) == nil, `{name} : jamais sur l'objet du tuto`)
	end
end
ATTR.AdminAbuseTheme = "Disco"
local zero = { NextNumber = function() return 0 end }
if ON then
	check(EventMutations.Roll(zero, { Effect = "Rainbow" }).Effect == "Rainbow", "Rainbow (×10) jamais remplacé")
	local got = EventMutations.Roll(zero, { Size = "Huge", Effect = "Gold" })
	check(got.Effect == "Disco" and got.Size == "Huge", "Gold remplacé, la taille reste")
end

-- le même tirage avec Luck P3 (règle fausse, effet connu) : l'événement passe aussi
do
	local seen = {}
	for _ = 1, 2000 do
		local got = drawMutation(ITEM, nil, { Rule = { RollEffect = function() return { Effect = "Gold" } end }, Mutation = 1 })
		seen[got.Effect] = true
	end
	check((seen.Disco == true) == ON and seen.Gold == true, "colis de magasin (Luck additive) : l'événement passe aussi")
end

-- 4. cote de référence d'un objet Disco : sa chance (4,915 %) sur celle d'un objet sans mutation (85,8 %)
local plain, disco = ItemOdds.Chance(ITEM, nil), ItemOdds.Chance(ITEM, { Effect = "Disco" })
check(near(disco / plain, 4.915 / 85.8, 1e-9), "ItemOdds : cote d'un objet Disco")

-- 5. vue d'une offre payante (Luck additive allumée) : la ligne de l'événement, dans chaque colonne, somme 100
local _, kids2, cfg2 = build({ "KeptOdds", "EventMutations", "ZoneLuckScale", "LuckRecal", "Lockpick", "LuckP3" })
local details = loadNode(kids2.ChanceDetails)
local key
for _, product in loadNode(cfg2.Monetization).Products do
	if product.Luck then
		key = key or product.Key
	end
end
local view = details.ForOffer(key, {}, 3)
local now, after, found = 0, 0, false
for _, row in view.Mutations do
	now += row.Now
	after += row.After
	found = found or row.Id == "Disco"
end
check(found == ON, `offre {key} : ligne Disco {if ON then "montrée" else "absente"}`)
check(near(now, 100, 1e-6) and near(after, 100, 1e-6), `offre {key} : colonnes à 100 % ({now}, {after})`)
local odds2 = loadNode(kids2.ItemOdds)
check(odds2.Chance(ITEM, { Effect = "Disco" }) < odds2.Chance(ITEM, nil) * 0.07, "Luck additive : un objet Disco n'a pas la cote d'un objet sans mutation")
print(string.format("%d vérification(s), %d échec(s)", checks, fails))

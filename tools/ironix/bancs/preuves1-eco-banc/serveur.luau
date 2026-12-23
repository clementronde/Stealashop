--!nocheck
-- Banc preuves1-eco, partie serveur (lot PREUVES-1, 17/12). Vrais DisplayService, HubService, EventService,
-- MonetizationService, BubbleService, DataService… sur le faux Roblox d'a53 (comme achats1312 et l821). Vue PROD : les
-- variantes …Dev valent leur X (passe.sh). Attendus en littéraux, jamais recalculés par le code testé.
-- Chaque assertion nomme son T- et son critère (suivi technique du 17/12). Passe P1_PASS : coupee | candidate.
local PASS = P1_PASS
-- Bague (Commun de zone 4, rang 1), économie table 2 et prix du début (EarlyPrices, L-977 point 3, Cantin 22/12 : un Commun
-- rapporte 3 au lieu de 1) : 3 × 10^3 = 3 000 $/s ; ×1,15 = 3 450 ; ×1,6 = 4 800.
BASE_INCOME, INCOME_1F, INCOME_CAP = 3000, 3450, 4800

moduleScript(SERVICES, "CosmeticService", "server/Services/CosmeticService.luau")
moduleScript(SERVICES, "BubbleService", "server/Services/BubbleService.luau")
moduleScript(SERVICES, "HubService", "server/Services/HubService.luau")
moduleScript(SERVICES, "EventService", "server/Services/EventService.luau")

-- Amitiés Roblox (faux Player:IsFriendsWithAsync, comme le patch a437 du banc a160) : paires « a:b » d'UserId.
FRIENDS = {}
function Methods.IsFriendsWithAsync(self, userId)
	return FRIENDS[`{self.UserId}:{userId}`] == true or FRIENDS[`{userId}:{self.UserId}`] == true
end
local function befriend(a, b)
	FRIENDS[`{a}:{b}`] = true
end

advance(1000)
startServer()
local Mon = sharedModule("Config/Monetization")
local LiveEvents = sharedModule("Config/LiveEvents")
local Hub = sharedModule("Config/Hub")
local ES = serverModule("EventService")
local BS = serverModule("BubbleService")
local TS = serverModule("TrainingService")

local function serverNow()
	return Workspace:GetServerTimeNow()
end
-- Met l'horloge du serveur (Workspace:GetServerTimeNow) à l'heure Unix `t` sans toucher au temps simulé.
local function setServerTime(t)
	SERVER_TIME_OFFSET = t - now()
end
local function income(player)
	return player:GetAttribute("Income")
end
local function register(player)
	return DisplayService.GetRegister(player)
end

section(`0 réglages (passe {PASS})`)
check(Hub.FriendBonus.PerFriend == 0.15 and Hub.FriendBonus.MaxFriends == 4, "T-071 réglage : +15 % par ami, au plus 4 amis")
check(LiveEvents.ById.AdminAbuse ~= nil and LiveEvents.ById.AdminAbuse.Effects.Income == 2, "T-092 réglage : Admin Abuse = ×2 revenus")

---------------------------------------------------------------- T-071 bonus d'amis
-- Régressions attrapées : bonus d'amis pas branché sur DisplayService.GetIncomeBonus ; +15 % mal compté (×1,5, ×0,15) ;
-- plafond oublié ou faux ; un non-ami compté ; un ami parti toujours compté ; le revenu affiché ≠ argent versé.
section("T-071 revenu des présentoirs ×1,15 avec un ami")
local function profileWith(itemId)
	local data = newProfile8()
	addItem(data, "u-ada-1", itemId, 1, 1, 0)
	return data
end
local ada = join("Ada", profileWith("Z4_Bague"), 701)
advance(3, 0.5)
local base = income(ada)
print(`  mesure T-071 : revenu de base d'Ada {tostring(base)} $/s`)
check(base == BASE_INCOME, `T-071 sans ami : revenu de base {BASE_INCOME} $/s ({tostring(base)})`)
local r0 = register(ada)
advance(10, 0.5)
local paid0 = register(ada) - r0
check(paid0 == BASE_INCOME * 10, `T-071 sans ami : 10 s versent {BASE_INCOME * 10} $ ({paid0})`)

befriend(701, 702)
local bo = join("Bo", newProfile8(), 702)
advance(2, 0.5)
check(ada:GetAttribute("FriendsInServer") == 1 and math.abs((ada:GetAttribute("FriendBonus") or 0) - 0.15) < 1e-9, `T-071 un ami présent : FriendsInServer 1, FriendBonus 0,15 ({tostring(ada:GetAttribute("FriendsInServer"))}, {tostring(ada:GetAttribute("FriendBonus"))})`)
check(math.abs(income(ada) - INCOME_1F) < 1e-6, `T-071 un ami : revenu des présentoirs ×1,15 = {INCOME_1F} $/s ({tostring(income(ada))})`)
local r1 = register(ada)
advance(10, 0.5)
local paid1 = register(ada) - r1
check(math.abs(paid1 - INCOME_1F * 10) <= 1, `T-071 un ami : 10 s versent {INCOME_1F * 10} $ ±1 ({paid1})`)

local gus = join("Gus", newProfile8(), 709) -- pas ami
advance(2, 0.5)
check(ada:GetAttribute("FriendsInServer") == 1 and math.abs(income(ada) - INCOME_1F) < 1e-6, `T-071 un non-ami arrive : rien ne change ({tostring(ada:GetAttribute("FriendsInServer"))}, {tostring(income(ada))})`)

local others = {}
for i, name in { "Cy", "Di", "Ed", "Fy" } do
	befriend(701, 702 + i)
	table.insert(others, join(name, newProfile8(), 702 + i))
	advance(1, 0.5)
end
advance(2, 0.5)
check(ada:GetAttribute("FriendsInServer") == 5 and math.abs((ada:GetAttribute("FriendBonus") or 0) - 0.6) < 1e-9, `T-071 cinq amis : plafond FriendBonus 0,6 ({tostring(ada:GetAttribute("FriendsInServer"))}, {tostring(ada:GetAttribute("FriendBonus"))})`)
check(income(ada) == INCOME_CAP, `T-071 cinq amis : revenu ×1,6 (plafond 4 amis) = {INCOME_CAP} $/s ({tostring(income(ada))})`)
for _, p in others do
	leave(p)
end
leave(bo)
advance(2, 0.5)
check(ada:GetAttribute("FriendsInServer") == 0 and income(ada) == BASE_INCOME, `T-071 amis partis : revenu de base revenu ({tostring(ada:GetAttribute("FriendsInServer"))}, {tostring(income(ada))})`)

---------------------------------------------------------------- T-092 Admin Abuse du samedi
-- Régressions attrapées : mauvais jour ou mauvaise heure ; heure d'été de Paris fausse ; durée ≠ 30 min ; pas répété la
-- semaine suivante ; lancé avant l'heure ; pas ×2 sur les revenus ; source « Admin » au lieu de « Schedule ».
section("T-092 planning (Config/LiveEvents)")
-- Débuts attendus (16:00 à Paris), calculés hors du jeu (fuseau « Romance Standard Time » de Windows) :
local SAT = {
	{ "2026-12-19 (hiver)", 1797692400 },
	{ "2026-12-26 (semaine suivante)", 1798297200 },
	{ "2026-07-04 (été)", 1783173600 },
	{ "2026-10-24 (veille du passage à l'hiver)", 1792850400 },
	{ "2026-10-31 (hiver)", 1793458800 },
	{ "2027-03-27 (veille du passage à l'été)", 1806159600 },
	{ "2027-04-03 (été)", 1806760800 },
}
local function abuseAt(t)
	for _, slot in LiveEvents.SlotsAt(t) do
		if slot.Event == "AdminAbuse" and slot.StartsAt <= t and t < slot.EndsAt then
			return slot
		end
	end
	return nil
end
for _, case in SAT do
	local label, start = case[1], case[2]
	local s = abuseAt(start)
	check(s ~= nil and s.StartsAt == start and s.EndsAt == start + 1800, `T-092 samedi {label} : Admin Abuse de 16:00 à 16:30 Paris ({s and s.StartsAt}, {s and s.EndsAt})`)
	check(abuseAt(start - 1) == nil, `T-092 samedi {label} : rien à 15:59:59`)
	check(abuseAt(start + 1799) ~= nil and abuseAt(start + 1800) == nil, `T-092 samedi {label} : encore à 16:29:59, fini à 16:30:00`)
	check(LiveEvents.NextWeeklyStart(start - 3600) == start, `T-092 samedi {label} : prochain rendez-vous annoncé à 16:00`)
end
check(abuseAt(1797692400 - 86400) == nil and abuseAt(1797692400 + 86400) == nil, "T-092 vendredi et dimanche à 16:00 : rien")

section("T-092 vrai EventService sur l'horloge du serveur")
local function liveId()
	return Workspace:GetAttribute(LiveEvents.IdAttribute)
end
local logged = {}
local realLog = serverModule("TelemetryService").LogEvent
serverModule("TelemetryService").LogEvent = function(player, key, fields, value)
	table.insert(logged, { key = key, fields = fields })
	return realLog(player, key, fields, value)
end
check(ES.GetCurrent() == nil and liveId() == nil, "T-092 hors créneau (jeudi 1970) : aucun événement")
local START = 1797692400 -- samedi 19/12/2026, 16:00 à Paris
local baseIncome = income(ada)
setServerTime(START - 3)
advance(2.9, 0.1) -- au moins un tour du planning (toutes les 1 s) tombe entre 15:59:59 et 16:00
check(ES.GetCurrent() == nil and liveId() == nil, "T-092 de 15:59:57 à 15:59:59,9 : pas encore lancé")
advance(4, 0.5)
local cur = ES.GetCurrent()
check(cur ~= nil and cur.Id == "AdminAbuse" and cur.Source == "Schedule" and cur.EndsAt == START + 1800, `T-092 16:00 : Admin Abuse part seul (Schedule), fin à 16:30 ({cur and cur.Id}, {cur and cur.Source}, {cur and cur.EndsAt})`)
check(liveId() == "AdminAbuse" and Workspace:GetAttribute("LiveEventIncome") == 2, "T-092 attributs du Workspace : LiveEvent AdminAbuse, LiveEventIncome 2")
local started = false
for _, e in logged do
	if e.key == "LiveEventStart" and table.find(e.fields, "Source - Schedule") and table.find(e.fields, "Event - AdminAbuse") then
		started = true
	end
end
check(started, "T-092 télémétrie LiveEventStart « Event - AdminAbuse », « Source - Schedule »")
advance(2, 0.5)
check(income(ada) == baseIncome * 2, `T-092 pendant : revenu des présentoirs ×2 ({baseIncome} → {tostring(income(ada))})`)
setServerTime(START + 1800 - 2)
advance(1, 0.5)
check(ES.GetCurrent() ~= nil, "T-092 16:29:58 : toujours en cours")
advance(4, 0.5)
check(ES.GetCurrent() == nil and liveId() == nil and Workspace:GetAttribute("LiveEventIncome") == nil, "T-092 16:30 : fini, attributs retirés")
advance(2, 0.5)
check(income(ada) == baseIncome, `T-092 après : revenu revenu à la normale ({tostring(income(ada))})`)
setServerTime(START + 7 * 86400 - 2)
advance(1, 0.5)
check(ES.GetCurrent() == nil, "T-092 samedi suivant 15:59:59 : rien")
advance(4, 0.5)
local nxt = ES.GetCurrent()
check(nxt ~= nil and nxt.Id == "AdminAbuse" and nxt.Source == "Schedule" and nxt.EndsAt == 1798297200 + 1800, `T-092 samedi suivant 16:00 : relancé seul ({nxt and nxt.EndsAt})`)
setServerTime(1798297200 + 1810)
advance(3, 0.5)
check(ES.GetCurrent() == nil, "T-092 samedi suivant après 16:30 : fini")
SERVER_TIME_OFFSET = 5000 -- retour à l'horloge d'avant (jeudi 1970)
advance(2, 0.5)

---------------------------------------------------------------- T-214 ×2 Server Luck
-- Régressions attrapées : ×2 pas posé pour tout le serveur ; durée ≠ 30 min ; annonce envoyée au seul acheteur ; chrono
-- mal formé.
section("T-214 achat ×2 Server Luck")
local function heard(player, pattern)
	local n = 0
	for _, e in REMOTE_LOG do
		if (e.name == "Announce" or e.name == "Notify") and (e.to == nil or e.to == player) then
			for i = 1, e.args.n do
				if type(e.args[i]) == "string" and string.find(e.args[i], pattern, 1, true) then
					n += 1
					break
				end
			end
		end
	end
	return n
end
local p2 = Mon.ProductByKey.ServerLuck2
check(p2 ~= nil and p2.Id ~= 0 and p2.Ready == true and p2.Luck == 2 and p2.LuckMinutes == 30, `T-214 produit ServerLuck2 en vente, ×2, 30 min ({p2 and p2.Id})`)
local t0 = serverNow()
local entry = receipt(ada, p2.Id, "P1-SL2")
settle(entry, 10)
local decision = if type(entry.decision) == "table" or type(entry.decision) == "userdata" then entry.decision.Name else tostring(entry.decision)
check(decision == "PurchaseGranted", `T-214 reçu ×2 : PurchaseGranted ({decision})`)
check(Workspace:GetAttribute("ServerLuck") == 2, `T-214 ×2 pour tout le serveur (attribut ServerLuck du Workspace : {tostring(Workspace:GetAttribute("ServerLuck"))})`)
local endsAt = Workspace:GetAttribute("ServerLuckEndsAt")
check(type(endsAt) == "number" and math.abs((endsAt - t0) - 1800) <= 1, `T-214 fin dans 30 min (1 800 s ; {type(endsAt) == "number" and endsAt - t0 or "?"})`)
check(heard(gus, "×2 LUCK") >= 1, `T-214 annonce « ×2 LUCK » reçue par l'autre joueur (Gus : {heard(gus, "×2 LUCK")})`)
check(heard(gus, "for 30 min") >= 1 or heard(gus, "30 min") >= 1, "T-214 annonce : « 30 min » reçue par l'autre joueur")
check(heard(ada, "×2 LUCK") >= 1, "T-214 annonce reçue aussi par l'acheteuse")
if type(endsAt) == "number" then
	check(LiveEvents.FormatTimer(endsAt - (t0 + 1)) == "29:59", `T-214 chrono de la bannière 1 s après : « 29:59 » ({LiveEvents.FormatTimer(endsAt - (t0 + 1))})`)
	check(LiveEvents.FormatTimer(endsAt - t0) == "30:00", "T-214 chrono au reçu : « 30:00 »")
end

---------------------------------------------------------------- T-756 bulle payante
-- Régressions attrapées : clic qui n'ouvre pas la fenêtre ; deux fenêtres pour un clic (double envoi, double clic) ;
-- fenêtre d'un autre produit ; bulle payante donnée sans reçu ; prix pas envoyé au client.
section("T-756 bulle ×50 payante : un clic, une fenêtre")
local b50 = Mon.ProductByKey.Bubble50 or (function()
	for _, o in Mon.BubbleOffers or {} do
		if o.Key == "Bubble50" then
			return o
		end
	end
	return nil
end)()
TS.BubbleBoost = function() return true end
TS.BubbleMultiplier = function() return 1 end
TS.GainPerSecond = function() return 7 end
local kim = join("Kim", newProfile8(), 760)
advance(2)
TRAINING[kim] = true
advance(0.2)
BS.Draw = function() return 50, "Bubble50" end
local before = #remotes("BubbleSpawn", function(e) return e.to == kim end)
local spawned
for _ = 1, 100 do
	advance(0.1)
	local list = remotes("BubbleSpawn", function(e) return e.to == kim end)
	if #list > before then
		spawned = list[#list]
		break
	end
end
local function prompts(player)
	local out = {}
	for _, p in MARKET.prompts do
		if p.player == player and p.kind == "Product" then
			table.insert(out, p)
		end
	end
	return out
end
check(spawned ~= nil and spawned.args[2] == 50 and spawned.args[4] == 9, `T-756 bulle ×50 envoyée avec son prix 9 R$ ({spawned and spawned.args[2]}, {spawned and tostring(spawned.args[4])})`)
advance(0.5)
local id = spawned and spawned.args[1]
local ok, why = BS.Claim(kim, id)
check(ok == false and why == "Prompted", `T-756 un clic : fenêtre d'achat ({tostring(ok)}, {tostring(why)})`)
local p = prompts(kim)
check(#p == 1 and p[1].id == 3744209809, `T-756 une seule fenêtre, celle du produit Bubble50 ({#p}, {p[1] and p[1].id})`)
advance(0.2)
local ok2, why2 = BS.Claim(kim, id)
check(#prompts(kim) == 1 and why2 == "PromptGap", `T-756 2e clic tout de suite : pas de 2e fenêtre ({#prompts(kim)}, {tostring(why2)})`)
advance(0.2)
fireAs(kim, "ClaimBubble", id)
flush()
check(#prompts(kim) == 1, `T-756 clic par le remote 0,4 s après : toujours une seule fenêtre ({#prompts(kim)})`)
check(dataOf(kim).Stats.Speed == 0, "T-756 sans reçu : rien donné")

summary(`scénario preuves1-eco serveur {PASS}`)

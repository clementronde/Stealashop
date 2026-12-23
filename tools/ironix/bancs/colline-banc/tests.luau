--!nocheck
-- Banc colline (Cantin 21/12). SCENARIO : « on », « off » (Features du fichier), « mut-<nom> ». Voir run.sh.
-- Attendus écrits à la main : manche de 180 s, 10 s tenues au moins, 2 joueurs au moins, immobile à 15 s.

local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
local ON = SCENARIO ~= "off"
local function patch(key, from, to)
	local source = string.gsub(SOURCES[key], "\r", "")
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
local function setFeature(name, value)
	local key = "shared/Config/Features.luau"
	local text, n = string.gsub(SOURCES[key], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[key] = text
end
-- Les lignes proposées au chef, tant que le format n'est pas dans Config/LiveEvents.
local EVENTS = "shared/Config/LiveEvents.luau"
if not string.find(SOURCES[EVENTS], '"HillKing"', 1, true) then
	patch(EVENTS, "-- Le rendez-vous du samedi, 16 h à Paris", POSE_format .. "-- Le rendez-vous du samedi, 16 h à Paris")
	patch(EVENTS, "for id in Pills do", POSE_pastille .. "for id in Pills do")
end
if ON then
	setFeature("HillEvent", true)
end
for _, name in { "BatFreePvP", "HeistZoneReference", "GiftZoneFromHeist" } do
	setFeature(name, true)
end
local HILL = "server/Services/HillService.luau"
local MUTANTS = {
	du = { HILL, "		owed[player] = nil\n	end", "		owed[player] = count\n	end" }, -- le lot reste dû après le don
	manche = { HILL, "round = nil -- avant tout le reste : une manche ne se règle qu'une fois", "" },
	arret = { HILL, "if not completed then", "if false then" },
	conteste = { HILL, "if #counted == 1 and", "if #counted >= 1 and" },
	egalite = { HILL, "score.At < bestScore.At", "score.At > bestScore.At" },
	seul = { HILL, "and #list >= Hill.MinPlayers then", "then" },
	bouclier = { HILL, 'return "Shield"', "return nil" },
	plein = { HILL, "		owed[player] = count\n", "" },
	reste = { HILL, "	removeFallback()\n	publish(nil, nil)", "	publish(nil, nil)" }, -- la zone provisoire reste après la manche
	double = { HILL, "local bounds = (findBounds()) or placeFallback()", "placeFallback()\n\tlocal bounds = (findBounds()) or placeFallback()" }, -- posée même avec la zone de Clément
	hub = { HILL, "Vector3.new(60, 0, 0) -- au sol", "Vector3.new(20, 0, 0) -- au sol" }, -- encore dans la zone safe
}
if MUTANT then
	patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu"))))
end

CORRIDOR_FROM = 300 -- début du couloir du faux hub
NIGHT, TUTO, CAUGHT, SCENES = { on = false }, {}, {}, { n = 0 }
SOURCES["stub/NightCycleService"] = [==[
local N = { Priority = 115 }
function N.IsShielded(player) return SHIELDED[player] == true end
function N.IsNight() return NIGHT.on end
function N.IsInCorridor(position) return position.X > CORRIDOR_FROM end
function N.OnPhaseChanged() return function() end end
return N
]==]
SOURCES["stub/TutorialService"] = "local T = {} function T.IsActive(p) return TUTO[p] == true end return T"
SOURCES["stub/GuardService"] = "local G = {} function G.IsStunned(p) return CAUGHT[p] == true end return G"
SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
SOURCES["stub/TrainingService"] = "local T = {} function T.IsTraining() return false end function T.GetGainMultiplier() return 1 end return T"
SOURCES["stub/PotionService"] = "local P = {} function P.AddStock() return true end return P"
SOURCES["stub/MonetizationService"] = [==[
local M = {}
function M.GetTemporaryIncomeMultiplier() return 1 end
function M.GetRewardTemporary() return 1 end
function M.AddCashBoost() return true end
function M.StartGiftReveal() SCENES.n += 1 return true end
return M
]==]
for _, name in { "TutorialService", "GuardService", "TelemetryService", "TrainingService", "PotionService", "MonetizationService" } do
	moduleScript(SERVICES, name, `stub/{name}`)
end
for _, name in { "HillService", "EventService", "UnboxService" } do
	moduleScript(SERVICES, name, `server/Services/{name}.luau`)
end
local prize = folder(SERVICES, "Prize")
moduleScript(prize, "Grant", "server/Services/Prize/Grant.luau")
moduleScript(prize, "Weigh", "server/Services/Prize/Weigh.luau")
moduleScript(CONTROLLERS:FindFirstChild("UI"), "HudMask", "client/Controllers/UI/HudMask.luau")
moduleScript(CONTROLLERS, "HillController", "client/Controllers/HillController.luau")
OverlapParams = OverlapParams or { new = function() return { FilterType = "Enum.RaycastFilterType.Exclude", FilterDescendantsInstances = {} } end }
Methods.GetPartsInPart = Methods.GetPartsInPart or function() return {} end
Methods.GetUserThumbnailAsync = function(_self, userId) return `rbxthumb://{userId}` end

local ZONE = Vector3.new(400, 3, 0) -- couloir (x > 300), hors de la zone safe du faux hub
local function placeZone()
	local zone = make("Model", { Name = "ENV_Hill" })
	make("Part", { Name = "Bounds", Anchored = true, Transparency = 1, CanCollide = false, CanQuery = false, Size = Vector3.new(18, 12, 18), CFrame = CFrame.new(400, 6, 0) }, zone)
	addTag(zone, "HillZone")
	zone.Parent = MAP
	return zone
end

startServer()
local EventService, HillService = serverModule("EventService"), serverModule("HillService")
local LiveEvents = sharedModule("Config/LiveEvents")
Workspace:SetAttribute("NightFallsAt", Workspace:GetServerTimeNow() + 1e6)

local COMMON = nil -- un Commun de la table d'objets en service
for id, item in sharedModule("Config/Items").ById do
	if item.Rarity == "Common" and (COMMON == nil or id < COMMON) then
		COMMON = id
	end
end

local function profile(zone)
	local data = newProfile()
	data.BestHeistZone = zone
	return data
end
local function itemsOf(player)
	local n = 0
	for _ in DataService.Get(player).Items do
		n += 1
	end
	return n
end
local function out(player, n)
	moveTo(player, ZONE + Vector3.new(60 + 10 * (n or 0), 0, 0))
end
local function inZone(player, n)
	moveTo(player, ZONE + Vector3.new(0, 0, n or 0))
end
-- `player` reste dans la zone en bougeant de 4 studs toutes les 5 s.
local function hold(player, seconds)
	local side = 2
	while seconds > 0 do
		inZone(player, side)
		side = -side
		local part = math.min(seconds, 5)
		advance(part)
		seconds -= part
	end
end
local function scoreOf(player)
	return HillService.GetScores()[player.UserId] or 0
end
local function live()
	return Workspace:GetAttribute("LiveEvent")
end
local function toastsWith(text) -- messages à tout le monde ou à un joueur
	return #remotes("Notify", function(e)
		return string.find(tostring(e.args[1]), text, 1, true) ~= nil or string.find(tostring(e.args[2]), text, 1, true) ~= nil
	end)
end
local function launch()
	local ok, why = EventService.Launch("HillKing", "banc")
	advance(0.5)
	return ok, why
end
-- Jusqu'au bout de la manche, tout le monde dehors.
local function runOut(players)
	for n, player in players do
		out(player, n)
	end
	local guard = 0
	while live() ~= nil and guard < 400 do
		advance(1)
		guard += 1
	end
	advance(1.5)
end

local ada = join("Ada", profile(4))
out(ada, 1)

if not ON then
	section("coupé")
	placeZone()
	local bob = join("Bob", profile(1))
	inZone(ada)
	check(LiveEvents.ById.HillKing == nil, "aucun format dans Config/LiveEvents")
	check(LiveEvents.Pills.HillKing == nil, "aucune pastille")
	local ok, why = EventService.Launch("HillKing", "banc")
	check(ok == false and why == LiveEvents.Messages.Unknown, `lancement inconnu (trouvé {why})`)
	Workspace:SetAttribute("LiveEvent", "HillKing")
	Workspace:SetAttribute("LiveEventEndsAt", Workspace:GetServerTimeNow() + 60)
	hold(ada, 30)
	check(Workspace:GetAttribute("HillState") == nil and ada:GetAttribute("HillScore") == nil, "attributs forcés : le service ne fait rien")
	check(toastsWith("HILL") == 0, "aucun message")
	advance(60)
	check(itemsOf(ada) == 0 and itemsOf(bob) == 0, "aucun objet")
	check(not logHas("HillService"), "aucune ligne du service")
	summary(`scénario {SCENARIO}`)
	return
end

section("zone absente")
local ok, why = launch()
check(ok == false and string.find(why, "outside the safe zone", 1, true) ~= nil and live() == nil, `place provisoire en zone safe : refusé (trouvé {why})`)

section("zone provisoire du code")
-- Hub et mur de la vraie place, relevés le 23/12 : zone safe jusqu'à x = 24, mur de nuit à x = 27, rue de z = -64 à 64.
local hubSize, hubFrame = SAFE_ZONE.Size, SAFE_ZONE.CFrame
SAFE_ZONE.Size, SAFE_ZONE.CFrame, CORRIDOR_FROM = Vector3.new(303, 170, 550), CFrame.new(-127.5, 75, 0), 27
local function provisional()
	return Workspace:FindFirstChild("HillZoneV0")
end
local cleo = join("Cleo", profile(1))
moveTo(ada, Vector3.new(200, 3, 0))
moveTo(cleo, Vector3.new(210, 3, 0))
check(provisional() == nil, "rien dans la rue hors manche")
ok, why = launch()
check(ok == true and live() == "HillKing" and provisional() ~= nil, `lancé sans zone de Clément (trouvé {why})`)
local box = provisional() and provisional():FindFirstChild("Bounds")
check(box ~= nil and box.Size == Vector3.new(18, 12, 18) and math.abs(box.Position.Y - 6) < 0.01 and box.Transparency == 1, "volume de 18 × 12 × 18, posé au sol, invisible")
if box then
	check(box.Position.X - 9 > 27 and math.abs(box.Position.Z) + 9 < 64, "tout entier dans la rue, après le mur de nuit")
	for _, part in provisional():GetChildren() do
		if part.CanCollide or part.CanQuery or part.CanTouch or not part.Anchored then
			box = nil
		end
	end
	check(box ~= nil and #provisional():GetChildren() >= 3, "carré et drapeau visibles, rien ne bute dedans")
end
-- Dedans (centre de la rue, x = 60), puis dehors à 10 studs : la zone fait 9 studs de part et d'autre.
local side = 2
for _ = 1, 4 do
	moveTo(ada, Vector3.new(60, 3, side))
	side = -side
	advance(3)
end
check(math.abs(scoreOf(ada) - 12) <= 0.4, `Ada marque dedans (trouvé {scoreOf(ada)})`)
moveTo(ada, Vector3.new(70, 3, 0))
advance(0.3)
local stopped = scoreOf(ada)
advance(3)
check(scoreOf(ada) == stopped, "à 10 studs du drapeau : dehors")
local had = itemsOf(ada)
local wait = 0
while live() ~= nil and wait < 400 do
	advance(1)
	wait += 1
end
advance(1.5)
check(itemsOf(ada) == had + 1 and provisional() == nil, "fin : un objet pour Ada, zone provisoire retirée")
launch()
check(provisional() ~= nil, "deuxième manche : reposée")
EventService.Stop("banc")
advance(1)
check(provisional() == nil, "arrêt par un admin : retirée")
for uid in DataService.Get(ada).Items do
	DataService.Get(ada).Items[uid] = nil
end
leave(cleo)
SAFE_ZONE.Size, SAFE_ZONE.CFrame, CORRIDOR_FROM = hubSize, hubFrame, 300
out(ada, 1)
advance(1)

local broken = make("Model", { Name = "ENV_Hill" })
addTag(broken, "HillZone")
broken.Parent = MAP
ok, why = launch()
check(ok == false and string.find(why, "no hill", 1, true) ~= nil and provisional() == nil, `zone taggée sans volume : refusé, rien de provisoire (trouvé {why})`)
broken:Destroy()
local zone = placeZone()

section("un joueur")
ok, why = launch()
check(ok == false and string.find(why, "2 players", 1, true) ~= nil and live() == nil, `seul : refusé (trouvé {why})`)

section("deux joueurs")
local bob = join("Bob", profile(1))
out(bob, 2)
Workspace:SetAttribute("NightFallsAt", Workspace:GetServerTimeNow() + 59)
ok, why = launch()
check(ok == false and string.find(why, "night", 1, true) ~= nil, "59 s avant la nuit : refusé")
Workspace:SetAttribute("NightFallsAt", Workspace:GetServerTimeNow() + 1e6)
ok = launch()
check(ok == true and live() == "HillKing" and Workspace:GetAttribute("HillState") == "Empty", "lancé, colline libre")
check(provisional() == nil, "zone de Clément posée : jamais la provisoire")
check(toastsWith("KING OF THE HILL! Stay ALONE") >= 1, "annonce de départ")
hold(ada, 20)
check(math.abs(scoreOf(ada) - 20) <= 0.3, `Ada seule 20 s (trouvé {scoreOf(ada)})`)
check(Workspace:GetAttribute("HillState") == "Held" and Workspace:GetAttribute("HillKing") == ada.UserId, "Ada tient la colline")
check(math.abs((ada:GetAttribute("HillScore") or 0) - 20) <= 1, "temps d'Ada répliqué")

local before = scoreOf(ada)
inZone(ada, -2)
moveTo(bob, ZONE + Vector3.new(0, 0, 2))
advance(0.3)
local mid = scoreOf(ada)
advance(8)
check(scoreOf(ada) == mid and mid - before <= 0.3 and scoreOf(bob) == 0, "deux dedans : contesté, personne ne marque")
check(Workspace:GetAttribute("HillState") == "Contested" and Workspace:GetAttribute("HillKing") == nil, "état contesté")

giveBat(ada).Parent = ada.Character
moveTo(ada, ZONE + Vector3.new(0, 0, -2), Vector3.new(0, 0, 1))
fireAs(ada, "SwingBat")
flush()
check(BatService.IsStunned(bob), "le vrai coup de batte met Bob à terre")
before = scoreOf(ada)
advance(1.5)
check(scoreOf(ada) - before >= 1.2, "Bob à terre dans la zone ne bloque plus : Ada marque")
out(bob, 2)
advance(2)

section("moins de deux joueurs en route")
leave(bob)
advance(0.3)
before = scoreOf(ada)
hold(ada, 20)
check(scoreOf(ada) == before, "Bob parti : seule sur le serveur, Ada ne marque plus")
bob = join("Bob2", profile(1))
out(bob, 2)
out(ada, 1)
hold(bob, 14)
check(math.abs(scoreOf(bob) - 14) <= 0.3, "un nouveau venu peut marquer")
runOut({ ada, bob })
check(live() == nil and Workspace:GetAttribute("HillState") == nil and ada:GetAttribute("HillScore") == nil, "fin : attributs retirés")
check(itemsOf(ada) == 1 and itemsOf(bob) == 0, `un objet pour Ada seule (trouvé {itemsOf(ada)}, {itemsOf(bob)})`)
local given = nil
for _, entry in DataService.Get(ada).Items do
	given = entry
end
check(given ~= nil and given.Zone == 4, `objet de sa zone 4 (trouvé {given and given.Zone})`)
check(toastsWith("Ada is the KING OF THE HILL") >= 1, "gagnante annoncée")
advance(60)
check(itemsOf(ada) == 1, `une minute après, toujours un seul (trouvé {itemsOf(ada)})`)
check(SCENES.n == 0, "aucune scène d'ouverture lancée")

section("égalité : le premier arrivé à ce temps")
launch()
hold(bob, 12)
out(bob, 2)
advance(0.5)
local target = scoreOf(bob)
inZone(ada)
while scoreOf(ada) < target do
	advance(1 / 60)
end
out(ada, 1)
advance(0.5)
check(target > 11 and scoreOf(ada) == target, `temps égaux (trouvé {scoreOf(ada)} et {target})`)
runOut({ ada, bob })
check(itemsOf(bob) == 1 and itemsOf(ada) == 1, "Bob gagne : il avait ce temps avant")

section("arrêt par un admin")
launch()
hold(ada, 30)
EventService.Stop("banc")
advance(5)
check(itemsOf(ada) == 1 and toastsWith("was stopped") >= 1, "arrêté : aucun lot")

section("moins de 10 s")
launch()
hold(ada, 9)
runOut({ ada, bob })
check(itemsOf(ada) == 1 and toastsWith("no one held it") >= 1, "9 s ne suffisent pas")

section("qui ne compte pas")
launch()
SHIELDED[bob] = true
inZone(bob, 2)
hold(ada, 10)
check(scoreOf(bob) == 0 and math.abs(scoreOf(ada) - 10) <= 0.3, "protégé : ne marque pas, ne bloque pas")
SHIELDED[bob] = nil
TUTO[bob] = true
before = scoreOf(ada)
hold(ada, 5)
check(scoreOf(bob) == 0 and scoreOf(ada) - before >= 4.7, "en tuto : pareil")
TUTO[bob] = nil
inZone(bob, 3)
CAUGHT[bob] = true
before = scoreOf(ada)
hold(ada, 5)
check(scoreOf(ada) - before >= 4.7, "attrapé par un vigile : pareil")
CAUGHT[bob] = nil
inZone(bob, -3)
CarryService.StartCarry(bob, { Kind = "NPCItem", ItemId = COMMON, Rarity = "Common", Zone = 1, Luck = 1, StoreId = "Truck_Banc", SlotId = "S" })
check(CarryService.IsCarrying(bob), "Bob porte un objet")
before = scoreOf(ada)
hold(ada, 5)
check(scoreOf(bob) == 0 and scoreOf(ada) - before >= 4.7, "porteur : ne marque pas, ne bloque pas")
check(toastsWith("while carrying") >= 1 and toastsWith("beginner shield") >= 1, "raisons dites au joueur")
CarryService.Fail(bob, "Left")
out(ada, 1)
inZone(bob)
advance(1)
before = scoreOf(bob)
advance(40)
check(scoreOf(bob) - before <= 15.3 and scoreOf(bob) - before >= 13, `immobile : compté 15 s au plus (trouvé {scoreOf(bob) - before})`)
kill(ada)
before = scoreOf(ada)
hold(bob, 5)
check(scoreOf(ada) == before, "morte : temps gardé, rien de plus")
spawnCharacter(ada, ZONE + Vector3.new(70, 0, 0))
EventService.Stop("banc")
advance(1)

section("nuit")
out(bob, 2)
launch()
hold(ada, 12)
NIGHT.on = true
advance(1)
check(live() == nil and itemsOf(ada) == 2, `la nuit finit la manche, Ada gagne (trouvé {itemsOf(ada)})`)
ok = launch()
check(ok == false, "pas de lancement la nuit")
NIGHT.on = false

section("inventaire plein")
local adaItems = DataService.Get(ada).Items
for n = itemsOf(ada) + 1, 30 do
	adaItems[`plein{n}`] = { Id = COMMON, Source = "NPC", At = 0, Zone = 1 }
end
launch()
hold(ada, 12)
runOut({ ada, bob })
check(itemsOf(ada) == 30 and toastsWith("inventory is full") >= 1, `plein : rien de donné, message (trouvé {itemsOf(ada)}, {toastsWith("inventory is full")})`)
advance(20)
check(itemsOf(ada) == 30 and toastsWith("inventory is full") == 1, "toujours plein : pas de message répété")
adaItems.plein30 = nil
adaItems.plein29 = nil
advance(5)
check(itemsOf(ada) == 29, `une place : l'objet arrive (trouvé {itemsOf(ada)})`)
advance(30)
check(itemsOf(ada) == 29, "une seule fois")

section("six joueurs, et un meneur qui part")
local all = { ada, bob }
for _, name in { "Cy", "Dan", "Eve", "Fay" } do
	table.insert(all, join(name, profile(1)))
end
local cy, dan = all[3], all[4]
local counts = {}
for n, player in all do
	out(player, n)
	counts[player] = itemsOf(player)
end
launch()
for n, player in all do
	inZone(player, n - 3)
end
advance(10)
for _, player in all do
	if scoreOf(player) > 0 then
		counts.bad = player.Name
	end
end
check(counts.bad == nil, `six dedans : personne ne marque (trouvé {counts.bad})`)
for n, player in all do
	out(player, n)
end
hold(dan, 30)
out(dan, 4)
hold(cy, 25)
out(cy, 3)
hold(bob, 15)
out(bob, 2)

-- Écran de Clément simulé, au contrat proposé.
local gui = make("ScreenGui", { Name = "UI_Hill", Enabled = true })
make("TextLabel", { Name = "Timer", Text = "" }, gui)
make("TextLabel", { Name = "Status", Text = "" }, gui)
local template = make("Frame", { Name = "Template", Visible = true }, make("Frame", { Name = "List", Visible = true }, gui))
for _, name in { "Rank", "PlayerName", "Score" } do
	make("TextLabel", { Name = name, Text = "" }, template)
end
make("ImageLabel", { Name = "Avatar", Image = "" }, template)
make("Frame", { Name = "Crown", Visible = false }, template)
make("Frame", { Name = "You", Visible = false }, template)
CLIENT_PLAYER = cy
Players.LocalPlayer = cy
local Controller = clientModule("HillController")
taskLib.spawn(Controller.Start)
flush()
gui.Parent = cy.PlayerGui
cy.PlayerGui.ChildAdded:Fire(gui)
advance(0.6)
local function row(player)
	return gui:FindFirstChild(`Hill_{player.UserId}`, true)
end
check(gui.Enabled and template.Visible == false, "écran allumé, modèle caché")
check(row(dan) and row(dan).LayoutOrder == 1 and row(cy).LayoutOrder == 2 and row(bob).LayoutOrder == 3 and row(ada) == nil, "classement : Dan, Cy, Bob")
check(row(cy):FindFirstChild("You").Visible and not row(dan):FindFirstChild("You").Visible, "ma ligne marquée")
check(gui.Status.Text == "THE HILL IS FREE", `état (trouvé {gui.Status.Text})`)
hold(cy, 1)
check(row(cy):FindFirstChild("Crown").Visible and gui.Status.Text == "Cy HOLDS THE HILL", "couronne sur celui qui tient")
out(cy, 3)

leave(dan)
table.remove(all, 4)
runOut(all)
check(itemsOf(cy) == counts[cy] + 1, "Dan parti : Cy, deuxième, gagne")
local total = 0
for _, player in all do
	total += itemsOf(player) - counts[player]
end
check(total == 1, `un seul objet pour tout le serveur (trouvé {total})`)
check(gui.Enabled == false and row(cy) == nil, "écran éteint et vidé")

section("départ en cours et retour, zone retirée")
launch()
local eve = all[4]
hold(eve, 20)
local eveId = eve.UserId
leave(eve)
advance(2)
eve = join("Eve", profile(1))
rawset(eve, "UserId", eveId)
advance(1)
check(math.abs((HillService.GetScores()[eveId] or 0) - 20) <= 0.3, "revenue : son temps est gardé")
zone.Parent = nil
advance(1)
check(live() == nil, "zone retirée : l'événement s'arrête")
check(launch() == false, "et ne repart pas")
check(not logHas("HillService", "WARN") and not logHas("HillController", "WARN"), "aucune erreur du service ni du contrôleur")
summary(`scénario {SCENARIO}`)

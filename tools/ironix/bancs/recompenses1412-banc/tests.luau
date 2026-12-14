--!nocheck
-- Banc recompenses1412 (L-904) : vrais RewardService, StatsService, MonetizationService, RewardsController et UI/UiAttrFx sur
-- le harnais d'a53 et a166. Passes on et off (run.sh). Attentes en littéraux : économie table 2 (tapis : 6 par seconde au
-- niveau 1, ×2 par niveau ; niveau enregistré 2 = 24 par seconde), argent au plancher (50 $ par minute, aucun objet exposé).
-- « Quelle régression passerait encore au vert ? » couvert ici : Vitesse donnée deux fois (double clic, reconnexion), Vitesse
-- sur un jour sans argent, Vitesse qui ne suit pas les minutes de l'argent (5, 15, 30 ; 2, 5, 25) ou le niveau du tapis,
-- Vitesse donnée coupé ; Dragon Egg donné deux fois, perdu avec un inventaire plein, ou un autre objet ; jour 7 changé coupé ;
-- textes de la case (min cash, min speed, nom, $/s) faux ou écrits coupé ; contour du jour sur la mauvaise case ; case
-- touchée qui ne réclame pas ou qui réclame une case pas prête ; étoile immobile, qui ne revient pas écran fermé, ou qui
-- bouge coupé.

local ON = SCENARIO == "on"

-- Faux Roblox : petits manques pour UiAttrFx (FindFirstAncestorOfClass, comme a285) et InputBegan d'un cadre (un signal par
-- instance, créé à la première lecture, comme Activated).
if Methods.FindFirstAncestorOfClass == nil then
	function Methods.FindFirstAncestorOfClass(self, class)
		local current = self.Parent
		while current ~= nil do
			if current.ClassName == class then
				return current
			end
			current = current.Parent
		end
		return nil
	end
end
do
	local mt = getmetatable(make("Frame", {}))
	local baseIndex = mt.__index
	mt.__index = function(self, key)
		local value = baseIndex(self, key)
		if value == nil and key == "InputBegan" then
			local signals = rawget(self, "_signals")
			signals.InputBegan = signals.InputBegan or newSignal()
			return signals.InputBegan
		end
		return value
	end
end

advance(1000)
startServer()
days(10)
local Features = sharedModule("Config/Features")
local StatsService = serverModule("StatsService")
local MAX = sharedModule("Config/Balance").Display.InventoryMax

local EGG = "Z5_OeufDeDragon"
local EGG_MESSAGE = "Legendary Item: Dragon Egg"
local FULL_MESSAGE = "Your inventory is full: display or sell an item first."

local function profile(treadmill)
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	data.BestHeistZone = 1
	data.Upgrades = data.Upgrades or {}
	data.Upgrades.Treadmill = treadmill
	return data
end
local function speedOf(p)
	return dataOf(p).Stats.Speed
end
local function itemCount(p, id)
	local n = 0
	for _, entry in dataOf(p).Items do
		if entry.Id == id then
			n += 1
		end
	end
	return n
end
local function fill(data)
	for n = 1, MAX do
		addItem(data, string.format("full-%02d", n), "Z1_Banane", nil, 1, n)
	end
end
local function near(a, b, tolerance)
	return type(a) == "number" and math.abs(a - b) <= (tolerance or 1e-3)
end

section(`config (passe {SCENARIO})`)
local on8 = Features.RewardCashSpeed == ON and Features.RewardCashSpeedDev == ON and Features.DailyDragonEgg == ON and Features.DailyDragonEggDev == ON
	and Features.UiTwinkle == ON and Features.UiTwinkleDev == ON and Features.RewardsCardsV23 == ON and Features.RewardsCardsV23Dev == ON
check(on8, `les 8 interrupteurs à {tostring(ON)}`)
check(Rewards.DailyDragonEgg.Day == 7 and Rewards.DailyDragonEgg.ItemId == EGG, "Config/Rewards.DailyDragonEgg : jour 7, Z5_OeufDeDragon")
check(Rewards.DragonEgg == ON, `Rewards.DragonEgg = {tostring(ON)}`)
local d = Rewards.Daily
check(d[1].Kind == "Cash" and d[1].Minutes == 5 and d[3].Kind == "Cash" and d[3].Minutes == 15 and d[6].Kind == "Cash" and d[6].Minutes == 30, "jours d'argent 1, 3, 6 : 5, 15, 30 min")
check(d[2].Kind == "ZoneBox" and d[2].Rule == "Zone3", "jour 2 : colis de zone 3 (L-738, inchangé)")
if ON then
	check(d[7].Kind == "Item" and d[7].ItemId == EGG, "jour 7 : l'objet Z5_OeufDeDragon")
	check(Rewards.DailyJ2J7[7].Rule == "LegendaryAnyZone", "table DailyJ2J7 gardée telle quelle")
else
	check(d[7].Kind == "ZoneBox" and d[7].Rule == "LegendaryAnyZone", "coupé : jour 7 d'avant (Légendaire de n'importe quelle zone)")
end
check(Items.ById[EGG] ~= nil and Items.ById[EGG].DisplayName == "Dragon Egg" and Items.ById[EGG].Rarity == "Legendary", "Dragon Egg au catalogue, Légendaire")
local tw = sharedModule("Config/UiMotion").AttrFx.Twinkle
check(tw.Period == 1.6 and tw.SizeMin == 0.6 and tw.SizeMax == 1.1 and tw.Fade == 0.6 and tw.Spin == 40, "UiMotion.AttrFx.Twinkle : 1,6 s, 0,6 à 1,1, 0,6, 40°/s")

section("calendrier : Vitesse avec l'argent, Dragon Egg au jour 7")
do
	local p = join("Ada", profile(2), 5001)
	advance(1.5)
	local speed, cash = speedOf(p), dataOf(p).Cash
	claimDaily(p)
	check(dataOf(p).Cash == cash + 250, `J1 : +250 $ ({dataOf(p).Cash - cash})`)
	if ON then
		check(speedOf(p) == speed + 7200, `J1 : +7200 de Vitesse (5 min × 60 × 24) ({speedOf(p) - speed})`)
		check(#notifies(p, "+$250 cash, +7.2K speed!") == 1, "message « +$250 cash, +7.2K speed! »")
		check(p:GetAttribute("Speed") == speedOf(p), "attribut Speed à jour (StatsService)")
	else
		check(speedOf(p) == speed, "coupé : J1 sans Vitesse")
		check(#notifies(p, "+$250 cash!") == 1 and #notifies(p, "speed") == 0, "coupé : message d'avant « +$250 cash! »")
	end
	local after1 = speedOf(p)
	claimDaily(p)
	check(speedOf(p) == after1 and #notifies(p, "Already claimed") == 1, "J1 redemandé : rien de plus")
	days(1)
	claimDaily(p)
	check(stateOf(p).DailyClaimed == true and speedOf(p) == after1, "J2 (colis) : aucune Vitesse")
	days(1)
	cash = dataOf(p).Cash
	claimDaily(p)
	check(dataOf(p).Cash == cash + 750, `J3 : +750 $ ({dataOf(p).Cash - cash})`)
	check(speedOf(p) == after1 + (if ON then 21600 else 0), `J3 : {if ON then "+21600 (15 min)" else "aucune Vitesse (coupé)"} ({speedOf(p) - after1})`)
	local after3 = speedOf(p)
	days(1)
	claimDaily(p) -- J4 colis
	days(1)
	claimDaily(p) -- J5 boost
	check(speedOf(p) == after3, "J4 et J5 (colis, boost) : aucune Vitesse")
	days(1)
	claimDaily(p)
	check(speedOf(p) == after3 + (if ON then 43200 else 0), `J6 : {if ON then "+43200 (30 min)" else "aucune Vitesse"} ({speedOf(p) - after3})`)
	local after6 = speedOf(p)
	days(1)
	local eggs = itemCount(p, EGG)
	local items = countKeys(dataOf(p).Items)
	claimDaily(p)
	check(stateOf(p).Day == 7 and stateOf(p).DailyClaimed == true, "J7 réclamé")
	if ON then
		check(itemCount(p, EGG) == eggs + 1, "J7 : un Dragon Egg de plus")
		check(#notifies(p, EGG_MESSAGE) == 1, "message « Legendary Item: Dragon Egg »")
		local entry
		for _, e in dataOf(p).Items do
			if e.Id == EGG then
				entry = e
			end
		end
		check(entry ~= nil and entry.Mutation == nil and entry.Zone == 5, "objet fixe : sans mutation, zone 5")
	else
		-- Coupé : le colis Légendaire de n'importe quelle zone d'avant (le tirage peut tomber sur Dragon Egg : on ne compte pas l'œuf).
		local legendary = 0
		for _, e in dataOf(p).Items do
			if Items.ById[e.Id] and Items.ById[e.Id].Rarity == "Legendary" then
				legendary += 1
			end
		end
		check(countKeys(dataOf(p).Items) == items + 1 and legendary >= 1, "coupé : J7 donne un objet Légendaire (colis d'avant)")
	end
	check(speedOf(p) == after6, "J7 : aucune Vitesse")
	local total = countKeys(dataOf(p).Items)
	claimDaily(p)
	check(countKeys(dataOf(p).Items) == total, "J7 redemandé : rien de plus")
	leave(p)
	advance(2)
	p = join("Ada", nil, 5001)
	advance(1.5)
	claimDaily(p)
	check(countKeys(dataOf(p).Items) == total and speedOf(p) == after6, "reconnexion le même jour : rien de plus")
	leave(p)
end

if ON then
	section("jour 7, inventaire plein : rien de perdu, réclamable ensuite")
	local data = profile(0)
	fill(data)
	data.Rewards.Daily = { Streak = 6, LastDay = 0 }
	local p = join("Plein", data, 5002)
	advance(1.5)
	-- Streak 6 réclamé « hier » : le jour d'aujourd'hui est J7.
	dataOf(p).Rewards.Daily.LastDay = RewardService.GetDay() - 1
	advance(1.1)
	check(stateOf(p).Day == 7 and stateOf(p).DailyClaimed == false, "jour 7 à réclamer")
	claimDaily(p)
	check(#notifies(p, FULL_MESSAGE) == 1 and itemCount(p, EGG) == 0, "inventaire plein : message, aucun objet")
	check(stateOf(p).DailyClaimed == false, "jour 7 PAS noté pris")
	dataOf(p).Items["full-01"] = nil
	claimDaily(p)
	check(itemCount(p, EGG) == 1 and stateOf(p).DailyClaimed == true, "place libre : Dragon Egg donné, jour noté")
	claimDaily(p)
	check(itemCount(p, EGG) == 1, "puis plus jamais aujourd'hui")
	leave(p)
end

if ON then
	-- Relecture (a) : pass ×2 Speed (vitesse ×2), événement TrainingGain ×2 (le tapis ×2, la récompense non), trail ×1,5 (le
	-- message montre la Speed du HUD, la Speed donnée ne change pas).
	section("pass ×2 Speed, événement TrainingGain, trail")
	local Mon = sharedModule("Config/Monetization")
	local MS = serverModule("MonetizationService")
	local Training = serverModule("TrainingService")
	MARKET.owns[5010] = { [Mon.PassByKey.DoubleSpeed.Id] = true }
	local p = join("Pass", profile(2), 5010)
	advance(3)
	check(MS.HasPass(p, "DoubleSpeed"), "pass ×2 Speed lu chez Roblox")
	-- Événement live TrainingGain ×2 : la même accroche qu'EventService.Init (GetGainMultiplier × Factor("TrainingGain")).
	local baseGain = Training.GetGainMultiplier
	Training.GetGainMultiplier = function(player, kind)
		return baseGain(player, kind) * 2
	end
	check(Training.GainPerSecond(p) == 96, `tapis pendant l'événement : 24 × pass 2 × événement 2 = 96 par seconde ({Training.GainPerSecond(p)})`)
	local baseTrail = StatsService.GetTrailMultiplier
	StatsService.GetTrailMultiplier = function(player)
		return if player == p then 1.5 else baseTrail(player)
	end
	local speed, cash = speedOf(p), dataOf(p).Cash
	claimDaily(p)
	check(speedOf(p) == speed + 14400, `J1 : +14400 (5 min × 60 × 24 × pass 2, sans l'événement) ({speedOf(p) - speed})`)
	check(dataOf(p).Cash == cash + 250, "J1 : +250 $")
	check(#notifies(p, "+$250 cash, +21.6K speed!") == 1, "message : Speed du HUD (14400 × trail 1,5 = 21.6K)")
	Training.GetGainMultiplier = baseGain
	StatsService.GetTrailMultiplier = baseTrail
	leave(p)

	-- Relecture (b) : AddSpeed qui attend (task.wait) ; deux ClaimDaily sans flush entre eux : un seul don.
	section("AddSpeed qui attend : deux réclamations, un seul don")
	local q = join("Attente", profile(2), 5011)
	advance(1.5)
	local baseAdd = StatsService.AddSpeed
	StatsService.AddSpeed = function(player, amount)
		taskLib.wait(0.3) -- task du faux Roblox (taskLib)
		return baseAdd(player, amount)
	end
	speed, cash = speedOf(q), dataOf(q).Cash
	advance(0.6)
	fireAs(q, "ClaimDaily")
	fireAs(q, "ClaimDaily")
	flush()
	advance(1)
	StatsService.AddSpeed = baseAdd
	check(logHas("Day1 ignoré, une réclamation est déjà en cours"), "2e ClaimDaily arrivée pendant l'attente : ignorée")
	check(dataOf(q).Cash == cash + 250, `une seule somme d'argent : +250 ({dataOf(q).Cash - cash})`)
	check(speedOf(q) == speed + 7200, `une seule Vitesse : +7200 ({speedOf(q) - speed})`)
	check(#telemetryOf(q, "DailyReward") == 1 and stateOf(q).DailyClaimed == true, "un seul gain noté, jour pris")
	advance(0.6)
	fireAs(q, "ClaimDaily")
	flush()
	advance(0.5)
	check(dataOf(q).Cash == cash + 250 and #notifies(q, "Already claimed") == 1, "3e ClaimDaily après la fin : « already claimed »")
	leave(q)

	-- Relecture (c) : AddSpeed refusé (nil), puis en erreur : argent une seule fois, jour noté, message RewardPartial.
	section("AddSpeed refusé ou en erreur : argent une fois, jour noté, RewardPartial")
	local PARTIAL = "Something went wrong with your gift. If something is missing, ask for help in our Roblox group."
	local r = join("Refus", profile(2), 5012)
	advance(1.5)
	StatsService.AddSpeed = function()
		return nil
	end
	speed, cash = speedOf(r), dataOf(r).Cash
	claimDaily(r)
	check(dataOf(r).Cash == cash + 250 and speedOf(r) == speed, `refus (nil) : +250 $, aucune Vitesse ({dataOf(r).Cash - cash}, {speedOf(r) - speed})`)
	check(stateOf(r).DailyClaimed == true and #notifies(r, PARTIAL) == 1, "refus (nil) : jour noté, message RewardPartial")
	claimDaily(r)
	check(dataOf(r).Cash == cash + 250, "refus (nil) : redemandé, rien de plus")
	days(1)
	claimDaily(r) -- J2 (colis) : AddSpeed jamais appelé
	days(1)
	StatsService.AddSpeed = function()
		error("panne du banc")
	end
	cash = dataOf(r).Cash
	claimDaily(r)
	check(dataOf(r).Cash == cash + 750 and speedOf(r) == speed, `erreur : J3 +750 $, aucune Vitesse ({dataOf(r).Cash - cash})`)
	check(stateOf(r).Day == 3 and stateOf(r).DailyClaimed == true and #notifies(r, PARTIAL) == 2, "erreur : jour noté, message RewardPartial")
	claimDaily(r)
	check(dataOf(r).Cash == cash + 750, "erreur : redemandé, rien de plus")
	StatsService.AddSpeed = baseAdd
	leave(r)
end

section("temps de jeu : Vitesse avec l'argent (2, 5 et 25 min), niveau du tapis")
do
	local p = join("Bob", profile(0), 5003)
	advance(1.5)
	addPlay(p, 300)
	local speed = speedOf(p)
	claimPlay(p, 5)
	check(speedOf(p) == speed + (if ON then 720 else 0), `5 min (2 min d'argent, tapis niveau 1 : 6 par seconde) : {if ON then "+720" else "rien"} ({speedOf(p) - speed})`)
	claimPlay(p, 5)
	check(speedOf(p) == speed + (if ON then 720 else 0), "5 min redemandé : rien de plus")
	dataOf(p).Upgrades.Treadmill = 3 -- tapis amélioré : 48 par seconde
	addPlay(p, 300)
	speed = speedOf(p)
	claimPlay(p, 10)
	check(speedOf(p) == speed + (if ON then 14400 else 0), `10 min (5 min, tapis niveau 4 : 48 par seconde) : {if ON then "+14400" else "rien"} ({speedOf(p) - speed})`)
	addPlay(p, 300)
	speed = speedOf(p)
	claimPlay(p, 15)
	check(speedOf(p) == speed, "15 min (colis) : aucune Vitesse")
	addPlay(p, 900)
	claimPlay(p, 20)
	speed = speedOf(p)
	claimPlay(p, 30)
	check(speedOf(p) == speed + (if ON then 72000 else 0), `30 min (25 min) : {if ON then "+72000" else "rien"} ({speedOf(p) - speed})`)
	check(#telemetryOf(p, "PlaytimeReward") == 3, "télémétrie de l'argent inchangée : 3 gains")
	leave(p)
end

section("écran UI_Rewards : cases v22 et v23")
local u = join("Ecran", profile(0), 5004)
advance(1.5)
buildUi(u)
-- Icône de l'œuf dans Assets/Icons du harnais (ICON_ seulement, pas d'image 3D OBJ3D_ qui passerait devant).
for _, name in { "ICON_Z5_OeufDeDragon", "OBJ3D_Z5_OeufDeDragon" } do
	local found = ICONS:FindFirstChild(name, true)
	while found do
		found:Destroy()
		found = ICONS:FindFirstChild(name, true)
	end
end
make("Decal", { Name = "ICON_Z5_OeufDeDragon", Texture = "rbxassetid://116843921147225" }, ICONS)
local streak = UI.dailyPage:FindFirstChild("Streak")
local outlines = {}
for n = 1, 7 do
	local day = UI.days[n].frame
	make("ImageLabel", { Name = "SpeedIcon", Visible = true }, day)
	make("TextLabel", { Name = "RewardSpeed", Text = "SPD", Visible = true }, day)
	outlines[n] = make("Frame", { Name = `Today_Day{n}`, Visible = false }, streak)
end
local day7Value = make("TextLabel", { Name = "RewardValue", Text = "$1.2M/s" }, UI.days[7].frame)
make("TextLabel", { Name = "RewardDesc", Text = "" }, UI.template)
make("TextLabel", { Name = "RewardSpeed", Text = "SPD", Visible = true }, UI.template)
make("ImageLabel", { Name = "SpeedIcon", Visible = true }, UI.template)
make("TextLabel", { Name = "RewardValue", Text = "" }, UI.template)
local readyOutlines = {}
for n = 1, 7 do
	readyOutlines[n] = make("Frame", { Name = `Today_Preview_{n}`, Visible = false }, UI.list)
end
startClient(u)
advance(1)
local Controller = clientModule("RewardsController")
Controller.Open()
advance(1)
local function day(n, name)
	return UI.days[n].frame:FindFirstChild(name)
end
local function rowPart(minutes, name)
	local f = UI.list:FindFirstChild(`Tier_{minutes}`)
	return f and f:FindFirstChild(name)
end
if ON then
	check(day(1, "RewardName").Text == "5 min cash" and day(3, "RewardName").Text == "15 min cash" and day(6, "RewardName").Text == "30 min cash", "Daily : « 5 / 15 / 30 min cash »")
	check(day(1, "RewardSpeed").Text == "+5 min speed" and day(3, "RewardSpeed").Text == "+15 min speed" and day(6, "RewardSpeed").Text == "+30 min speed", "Daily : « +5 / +15 / +30 min speed »")
	check(day(1, "RewardSpeed").Visible and day(1, "SpeedIcon").Visible and day(6, "SpeedIcon").Visible, "Daily : RewardSpeed et SpeedIcon visibles sur l'argent")
	check(not day(2, "RewardSpeed").Visible and not day(2, "SpeedIcon").Visible and not day(5, "SpeedIcon").Visible and not day(7, "RewardSpeed").Visible, "Daily : cachés hors argent (J2, J5, J7)")
	check(day(7, "RewardName").Text == "Dragon Egg", `Day7.RewardName « Dragon Egg » ({day(7, "RewardName").Text})`)
	-- Économie du banc : table 3 (jeu hors DEV) ; Clément a lu $4.30B/s avec la table 2 du DEV.
	check(day7Value.Text == "$4.2B/s", `Day7.RewardValue « $4.2B/s » ({day7Value.Text})`)
	check(day(7, "Icon").Image == "rbxassetid://116843921147225", `Day7.Icon = ICON_Z5_OeufDeDragon ({day(7, "Icon").Image})`)
	check(outlines[1].Visible and not outlines[2].Visible and not outlines[7].Visible, "contour Streak.Today_Day1 sur le jour 1 seulement")
	check(rowPart(5, "RewardDesc").Text == "2 min cash" and rowPart(10, "RewardDesc").Text == "5 min cash" and rowPart(30, "RewardDesc").Text == "25 min cash", "Playtime : « 2 / 5 / 25 min cash »")
	check(rowPart(5, "RewardSpeed").Text == "+2 min speed" and rowPart(30, "RewardSpeed").Text == "+25 min speed" and rowPart(5, "SpeedIcon").Visible, "Playtime : « +2 / +25 min speed », basket visible")
	check(not rowPart(15, "RewardSpeed").Visible and not rowPart(15, "SpeedIcon").Visible and not rowPart(60, "SpeedIcon").Visible, "Playtime : cachés hors argent (15, 60 min)")
	check(rowPart(60, "RewardDesc").Text == "Flying Saucer" and rowPart(60, "RewardValue").Text == "$156M/s", `1 h : « Flying Saucer » et « $156M/s » ({rowPart(60, "RewardDesc").Text} / {rowPart(60, "RewardValue").Text})`)
	check(not readyOutlines[1].Visible and rowPart(5, "RewardName").Text ~= "READY!", "rien de prêt : aucun contour, pas de READY!")
	addPlay(u, 300)
	advance(1)
	check(readyOutlines[1].Visible and not readyOutlines[2].Visible, "5 min prête : contour Today_Preview_1 seulement")
	check(rowPart(5, "RewardName").Text == "READY!" and rowPart(10, "RewardName").Text ~= "READY!", "« READY! » sur la case de 5 min seulement")
	local speed = speedOf(u)
	advance(1.05)
	UI.list:FindFirstChild("Tier_10").InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1 })
	flush()
	advance(0.2)
	check(table.concat(stateOf(u).PlayClaimed, ",") == "", "case de 10 min touchée, pas prête : rien")
	advance(1.05)
	UI.list:FindFirstChild("Tier_5").InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1 })
	flush()
	advance(1)
	check(table.concat(stateOf(u).PlayClaimed, ",") == "5", "case de 5 min touchée : réclamée")
	check(speedOf(u) == speed + 720, `et sa Vitesse : +720 ({speedOf(u) - speed})`)
	check(not readyOutlines[1].Visible and rowPart(5, "RewardName").Text ~= "READY!", "case prise : contour caché, plus de READY!")
else
	-- Coupé : le vrai gain d'avant (Features.RewardsRealGain, allumé partout) : la somme du serveur, 50 $ par minute ici.
	check(day(1, "RewardName").Text == "$250" and day(6, "RewardName").Text == "$1.5K", `coupé : somme d'avant sur les jours d'argent ({day(1, "RewardName").Text}, {day(6, "RewardName").Text})`)
	check(day(1, "RewardSpeed").Text == "SPD" and day(1, "RewardSpeed").Visible and day(2, "SpeedIcon").Visible, "coupé : RewardSpeed et SpeedIcon pas touchés")
	check(day7Value.Text == "$1.2M/s" and day(7, "Icon").Image == "rbxassetid://507", "coupé : Day7 de Clément (valeur, image)")
	check(not outlines[1].Visible and UI.days[1].today.Visible, "coupé : DayN.Today d'avant, pas de Today_Day1")
	check(rowPart(5, "RewardSpeed").Text == "SPD" and rowPart(60, "RewardValue").Text == "", "coupé : cases du temps de jeu pas touchées")
	addPlay(u, 300)
	advance(1)
	check(not readyOutlines[1].Visible, "coupé : pas de contour de case prête")
	advance(1.05)
	UI.list:FindFirstChild("Tier_5").InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1 })
	flush()
	advance(1)
	check(table.concat(stateOf(u).PlayClaimed, ",") == "", "coupé : toucher la case ne réclame rien")
end
check(not logHas("[RewardsController]", "ERROR"), "aucune erreur du contrôleur")

section("étoiles UIAnim = Twinkle (UiAttrFx)")
do
	local Fx = requireModule(moduleScript(CONTROLLERS:FindFirstChild("UI"), "UiAttrFx", "client/Controllers/UI/UiAttrFx.luau"), "client")
	local gui = make("ScreenGui", { Name = "UI_Twinkle", Enabled = true }, u:FindFirstChildOfClass("PlayerGui"))
	local holder = make("Frame", { Name = "Day7", Visible = true }, gui)
	local function star(name, rotation)
		local s = make("ImageLabel", {
			Name = name,
			Visible = true,
			Size = UDim2.new(0.05, 0, 0.06, 0),
			Position = UDim2.new(0.1, 0, 0.2, 0),
			AnchorPoint = Vector2.new(0, 0),
			Rotation = rotation,
			ImageTransparency = 0,
		}, holder)
		s:SetAttribute("UIAnim", "Twinkle")
		s:SetAttribute("UIAnimPeriod", 1.6)
		return s
	end
	local a, b = star("Particle_1", 0), star("Particle_2", 10)
	local scroll = make("ImageLabel", { Name = "Pattern", Visible = true, Size = UDim2.new(1, 0, 1, 0), Rotation = 0 }, holder)
	scroll:SetAttribute("UIAnim", "Scroll")
	Fx.Wire(a)
	Fx.Wire(b)
	Fx.Wire(scroll)
	if ON then
		check(Fx.GetState().Twinkles == 2, `deux étoiles suivies, pas le Scroll ({Fx.GetState().Twinkles})`)
		Fx.Step(0)
		check(near(a.Size.X.Scale, 0.0425) and near(a.Size.Y.Scale, 0.051), `t = 0 : taille × 0,85 ({a.Size})`)
		check(near(a.Position.X.Scale, 0.10375) and near(a.Position.Y.Scale, 0.2045), `t = 0 : autour de son centre ({a.Position})`)
		check(near(a.ImageTransparency, 0.3) and near(a.Rotation, 0), `t = 0 : transparence 0,3, rotation 0 ({a.ImageTransparency}, {a.Rotation})`)
		check(near(b.Size.X.Scale, 0.054607, 1e-4) and near(b.Rotation, 85.6, 1e-3), `2e étoile décalée de 0,21 période ({b.Size.X.Scale}, {b.Rotation})`)
		Fx.Step(0.4)
		check(near(a.Size.X.Scale, 0.055) and near(a.ImageTransparency, 0) and near(a.Rotation, 16), `t = 0,4 (sommet) : × 1,1, opaque, 16° ({a.Size.X.Scale}, {a.ImageTransparency}, {a.Rotation})`)
		Fx.Step(1.2)
		check(near(a.Size.X.Scale, 0.03) and near(a.ImageTransparency, 0.6) and near(a.Rotation, 48), `t = 1,2 (creux) : × 0,6, 0,6, 48° ({a.Size.X.Scale}, {a.ImageTransparency}, {a.Rotation})`)
		gui.Enabled = false
		Fx.Step(1.5)
		check(a.Size == UDim2.new(0.05, 0, 0.06, 0) and a.Position == UDim2.new(0.1, 0, 0.2, 0) and a.Rotation == 0 and a.ImageTransparency == 0, "écran fermé : l'étoile revient à l'état de Clément")
		check(b.Rotation == 10 and b.Size == UDim2.new(0.05, 0, 0.06, 0), "2e étoile aussi")
		Fx.Step(1.7)
		check(a.Rotation == 0, "écran fermé : plus rien ne bouge")
	else
		check(Fx.GetState().Twinkles == 0, "coupé : aucune étoile suivie")
		Fx.Step(0.4)
		check(a.Size == UDim2.new(0.05, 0, 0.06, 0) and a.Rotation == 0 and a.ImageTransparency == 0, "coupé : l'étoile ne bouge pas")
	end
	check(scroll.Size == UDim2.new(1, 0, 1, 0), "UIAnim = Scroll : pas touché")
end

summary(`scénario recompenses1412-{SCENARIO}`)

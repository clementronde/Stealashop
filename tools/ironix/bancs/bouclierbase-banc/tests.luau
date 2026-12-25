--!nocheck
-- Banc bouclierbase (L-981, Cantin 22/12). Scénarios et bouchons : run.sh.
-- Attendus écrits à la main : essai 600 s, 1 h = 3600 s, 24 h = 86400 s, 72 h = 259200 s.

local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
local ON = SCENARIO == "on" or MUTANT ~= nil
local SHIELD = "server/Services/BaseShieldService.luau"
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
if SCENARIO == "dev" or SCENARIO == "prod" then
	local gameId = if SCENARIO == "dev" then "10774974820" else "10774998269"
	for _, key in { "shared/Config/GameEnv.luau", "shared/Config/ProductIds.luau" } do
		patch(key, 'return if ok and type(id) == "number" then id else nil', "return " .. gameId)
	end
else
	setFeature("BaseShield", ON)
	setFeature("BaseShieldDev", false)
end
setFeature("BeginnerRobShield", true)
setFeature("BeginnerRobShieldDev", false)
local MUTANTS = {
	unefois = { SHIELD, "data.BaseShieldTrial == true or ", "" },
	drapeau = { SHIELD, "data.BaseShieldTrial = true", "local _ = data" },
	tuto = { SHIELD, " or TutorialService.IsActive(victim)", "" },
	debutant = { SHIELD, "PvPService.IsBeginnerProtected(victim) or ", "" },
	rendu = { SHIELD, 'result ~= "Stolen" or ', "" },
	ajout = { SHIELD, "math.max(serverNow(), before) + seconds", "serverNow() + seconds" },
	palier = { SHIELD, "math.max(BaseShield.TierOf(seconds), if", "math.max(BaseShield.TierOf(seconds), if false and" },
	palierfin = { SHIELD, "data.BaseShieldUntil, data.BaseShieldTier = nil, nil", "data.BaseShieldUntil = nil" },
	palierexpire = { SHIELD, "if before > serverNow() then finite(data.BaseShieldTier) or 1 else 1", "finite(data.BaseShieldTier) or 1" },
	palierheritier = { SHIELD, "plot:SetAttribute(BaseShield.UntilAttribute, nil)\n\t\tplot:SetAttribute(BaseShield.TierAttribute, nil)\n\tend)", "plot:SetAttribute(BaseShield.UntilAttribute, nil)\n\tend)" },
	porte = { SHIELD, "if left > 0 then\n\t\tif now", "if false then\n\t\tif now" },
	avertir = { SHIELD, "return known\nend", "return true\nend" },
	chute = { SHIELD, "or not BaseShieldService.IsShielded(breaker) then", "or true then" },
	heritier = { SHIELD, "stopTimer(player)\n\t\tplot:SetAttribute(BaseShield.UntilAttribute, nil)", "" },
	retour = { SHIELD, "PlotService.OnPlotAssigned(function(player: Player, _plot: Model)\n\t\trefresh(player)", "PlotService.OnPlotAssigned(function(player: Player, _plot: Model)" },
	fin = { SHIELD, "if data == nil then\n\t\t\treturn\n\t\tend\n\t\tlocal left = (finite", "if true then\n\t\t\treturn\n\t\tend\n\t\tlocal left = (finite" },
	minuteur = { SHIELD, "\tstopTimer(player)\n\ttimers[player] = task.delay", "\ttimers[player] = task.delay" },
	depart = { SHIELD, "\t\tstopTimer(player)\n\t\tplot:", "\t\tplot:", SHIELD, "DataService.OnProfileReleasing(stopTimer)", "" },
	impact = { "shared/RefusedHit.luau", "return not known", "return false" },
	refaite = { SHIELD, "WindowService.Rebuild(windowId)", "" },
}
if MUTANT then
	local steps = assert(MUTANTS[MUTANT], "mutant inconnu")
	for i = 1, #steps, 3 do
		patch(steps[i], steps[i + 1], steps[i + 2])
	end
end

SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
SOURCES["stub/TutorialService"] = "local T = {} function T.IsActive(p) return IN_TUTO[p] == true end return T"
SOURCES["stub/NightCycleService"] = [==[
local N = { Priority = 115 }
function N.IsShielded(player) return false end
function N.GetShieldPlayed(player)
	local data = STORE[player.UserId]
	return PLAYED[player] or (data and data.Lifetime.PlaySeconds)
end
return N
]==]
-- Boutique de bot : la vraie parcelle réservée (PlotService.ReserveForBot), sans avatar ni objet.
SOURCES["stub/BotService"] = [==[
local PlotService = require(script.Parent.PlotService)
local B = { Priority = 125, IsBotPlot = PlotService.IsBotPlot }
return setmetatable(B, { __index = function() return function() return nil end end })
]==]
SOURCES["stub/AdminService"] = "local A = {} function A.IsAdmin(p) return p.Name ~= 'Cy' end return A"
IN_TUTO, PLAYED = {}, {}
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "TutorialService", "stub/TutorialService")
moduleScript(SERVICES, "BotService", "stub/BotService")
moduleScript(SERVICES, "AdminService", "stub/AdminService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")
moduleScript(SERVICES, "BaseShieldService", SHIELD)
moduleScript(folder(SERVICES, "PvP"), "ShopAttack", "server/Services/PvP/ShopAttack.luau")
moduleScript(SERVICES:FindFirstChild("PvP"), "RobRules", "server/Services/PvP/RobRules.luau")

startServer()
local Shield = serverModule("BaseShieldService")
local RefusedHit = sharedModule("RefusedHit")
local GRAB = sharedModule("Config/PvP").StealGrabTime

local function serverNow()
	return Workspace:GetServerTimeNow()
end
-- Le temps réel passe (`seconds`) sans que le serveur tourne : le joueur est ailleurs, ou le jeu est fermé.
local function skipClock(seconds)
	SERVER_TIME_OFFSET += seconds
end
local function untilOf(player)
	return shopOf(player):GetAttribute("BaseShieldUntil")
end
local function left(player)
	local value = if shopOf(player) then untilOf(player) else nil
	return if value then value - serverNow() else 0 -- 0 : pas de bouclier
end
local function profile(played, extra)
	local data = victimProfile()
	data.Upgrades.DisplaySlots = 6
	data.Lifetime.PlaySeconds = played or 3600
	for key, value in extra or {} do
		data[key] = value
	end
	return data
end
-- Le même joueur revient (même UserId, profil tel qu'écrit au départ) : nouveau Player, comme dans un autre serveur.
local function rejoin(player)
	local data = STORE[player.UserId]
	local again = newPlayer(player.Name)
	again.UserId = player.UserId
	spawnCharacter(again, Vector3.new(0, 3, 0))
	DataService._load(again, data)
	advance(0.3)
	return again
end
local function grab(thief, plot, slot)
	standBy(thief, plot, slot)
	local index = plot:GetAttribute("PlotIndex")
	fireAs(thief, "StealItem", index, slot, "Begin")
	advance(GRAB + 0.1)
	fireAs(thief, "StealItem", index, slot, "End")
	flush()
	return CarryService.IsCarrying(thief)
end
-- Un vol complet : porte cassée, objet pris, rapporté chez le voleur.
local function rob(thief, victim, slot, untilHome)
	local plot = shopOf(victim)
	if not breakDoor(thief, plot, 300) or not grab(thief, plot, slot) then
		check(false, `vol du présentoir {slot} impossible`)
		return
	end
	if untilHome then
		untilHome()
	end
	runHome(thief, plot)
end
local GIFT = "You got robbed! Here's a FREE shield: nobody can rob your shop for 10m."
local ENDED = "Your shield is over: other players can rob your shop again!"
local AWAY = "Your shield ended while you were away: other players can rob your shop again!"
local WARNING = "Breaking this door will end YOUR shield! Hit again to do it."
local DROPPED = "You broke a player's door: your shield is gone!"

-- Délais encore en attente dans plus de `seconds` s, pas annulés (tâches du faux Roblox) : ceux des boucliers.
local function longTimers(seconds)
	local count = 0
	for _, entry in queue do
		if entry.t - simTime > seconds and not cancelled[entry.co] then
			count += 1
		end
	end
	return count
end

local bobData = newProfile() -- rien d'exposé : les objets des victimes ont les mêmes identifiants
bobData.Upgrades.DisplaySlots = 6
local bob = join("Bob", bobData)

if SCENARIO == "dev" or SCENARIO == "prod" then
	section(`valeurs du dépôt, serveur {SCENARIO}`)
	local DEV = SCENARIO == "dev"
	check(Shield.IsOn() == DEV, `allumé dans le DEV seulement (trouvé {Shield.IsOn()})`)
	check(Shield.TestAllowed() == DEV, "commandes d'essai : DEV seulement, même en Studio sur la place PROD")
	local ok = Shield.Handle(bob, "/shield trial")
	check(ok == DEV and (STORE[bob.UserId].BaseShieldTrial == true) == DEV, "/shield trial : donné au DEV, inerte en PROD")
	check((left(bob) > 0) == DEV, "bouclier posé au DEV seulement")
	local Live = sharedModule("LiveFeatures")
	check(Live.On("BaseShieldShop") == DEV, "vente au DEV seulement (Cantin, 26/12)")
elseif not ON then
	section("coupé : rien n'est lu, refusé ni écrit")
	local ada = join("Ada", profile(3600, { BaseShieldUntil = serverNow() + 86400 }))
	local before = STORE[ada.UserId].BaseShieldUntil
	check(untilOf(ada) == nil and not Shield.IsShielded(ada), "profil avec un bouclier : aucun attribut, aucune protection")
	rob(bob, ada, 1)
	check(STORE[ada.UserId].Items["v-soda"] == nil, "le vol va au bout")
	check(STORE[ada.UserId].BaseShieldTrial == nil and STORE[ada.UserId].BaseShieldUntil == before, "profil : champs du bouclier intacts")
	check(#notifies(ada, "shield") == 0 and #notifies(bob, "shield") == 0, "aucun message de bouclier")
	local ok, why = Shield.GrantFor(ada, 3600)
	check(ok == false and why == "shield disabled" and STORE[ada.UserId].BaseShieldUntil == before, "GrantFor refusé, avec sa raison, rien écrit")
	check(shopOf(ada):GetAttribute("BaseShieldTier") == nil and untilOf(ada) == nil and ada:GetAttribute("BaseShieldUntil") == nil and not Shield.IsShielded(ada) and #notifies(ada, "hield") == 0, "sans effet ni message")
	check(longTimers(3000) == 0, "aucun délai")
	check(Shield.Handle(ada, "/shield trial") == false and STORE[ada.UserId].BaseShieldTrial == nil, "/shield refusé")
	check(breakDoor(ada, shopOf(bob), 300) and #notifies(ada, WARNING) == 0, "Ada casse une porte sans avertissement")
else
	section("1. jamais pendant la protection débutant ni le tuto, ni pour un vol raté")
	local ada = join("Ada", profile(3600))
	local data = STORE[ada.UserId]
	local plotA = shopOf(ada)
	check(untilOf(ada) == nil and data.BaseShieldTrial == nil, "ancien profil sans les champs : aucun bouclier, rien écrit")
	rob(bob, ada, 1, function()
		IN_TUTO[ada] = true -- la porte d'un joueur en tuto est déjà refusée (PvPService) : tuto relancé pendant la fuite
	end)
	check(data.Items["v-soda"] == nil and data.BaseShieldTrial == nil and untilOf(ada) == nil, "volée pendant son tuto : pas d'essai")
	IN_TUTO[ada] = nil
	rob(bob, ada, 2, function()
		PLAYED[ada] = 60 -- débutante à la fin du vol
	end)
	check(data.Items["v-chips"] == nil and data.BaseShieldTrial == nil and untilOf(ada) == nil, "volée, encore débutante : pas d'essai")
	PLAYED[ada] = nil
	advance(1)
	check(breakDoor(bob, plotA, 300) and grab(bob, plotA, 3), "(prise du vol raté)")
	kill(bob)
	advance(1)
	spawnCharacter(bob, HUB_CENTER)
	check(data.Items["v-noodles"] ~= nil and data.BaseShieldTrial == nil and untilOf(ada) == nil, "voleur mort, objet rendu : pas d'essai")

	section("2. essai au premier vol réussi, une seule fois")
	advance(61) -- fin de l'interdiction de revoler après la mort
	check(breakDoor(bob, plotA, 300) and grab(bob, plotA, 4), "(prise du vol réussi)")
	runHome(bob, plotA)
	check(data.Items["v-donut"] == nil, "objet perdu pour de bon")
	check(data.BaseShieldTrial == true, "essai marqué comme donné")
	check(left(ada) > 590 and left(ada) <= 600, `600 s depuis le dépôt, quelques secondes avant sur la parcelle (trouvé {left(ada)})`)
	check(data.BaseShieldUntil == untilOf(ada), "profil et parcelle : même date de fin")
	check(#notifies(ada, GIFT) == 1, "Ada est prévenue")
	check(not WindowService.IsBroken(windowIdOf(plotA)), "porte refaite")
	local half = false
	for _, save in DataService.saves do
		local s = save.snapshot
		if save.userId == ada.UserId and (s.BaseShieldTrial == true) ~= (s.BaseShieldUntil ~= nil) then
			half = true
		end
	end
	check(not half, "aucune sauvegarde avec l'essai sans la fin, ni l'inverse")
	local last = DataService.saves[#DataService.saves]
	check(last.snapshot.BaseShieldTrial == true and last.userId == ada.UserId, "sauvegarde demandée tout de suite")

	section("3. porte refusée, panneau, coup sans impact")
	local dan = join("Dan", profile())
	check(not breakDoor(dan, plotA, 200), "Dan : 200 coups, porte intacte")
	check(plotA.PlotDoor.Window:GetAttribute("Broken") ~= true, "porte pas marquée cassée")
	local told = #notifies(dan, "This shop has a shield! It ends in 9m")
	check(told >= 7 and told <= 9, `Dan prévenu toutes les 3 s, sans rafale (22 s de coups, {told} messages)`)
	Players.LocalPlayer = dan
	CLASS_EVENTS.TriggerEnded = true -- L-1051 : absent du faux Roblox d'a32 (PvPController, StealFirstCome)
	local panel = requireModule(moduleScript(CONTROLLERS, "PvPController", "client/Controllers/PvPController.luau"), "client")
	taskLib.spawn(panel.Start)
	moveTo(dan, refsOfShop(plotA).outside)
	advance(0.6)
	local text = panel.GetPanelText(plotA)
	check(text ~= nil and string.match(text.Status or "", "^SHIELDED 9m %d+s$") ~= nil, `panneau : « {text and text.Status} »`)
	local target = { Player = dan, Model = plotA, Kind = "Plot", WindowId = windowIdOf(plotA), Position = Vector3.new(), Now = serverNow() }
	check(RefusedHit.windowRefused(target) == "Shielded", "RefusedHit : coup sans impact")
	target.Now += 601
	check(RefusedHit.windowRefused(target) == nil, "RefusedHit : bouclier fini, coup normal")

	section("4. fin à l'heure, puis second vol : pas de second essai")
	advance(left(ada) - 3, 0.5)
	check(untilOf(ada) ~= nil, "3 s avant la fin : encore là")
	advance(4, 0.1)
	check(untilOf(ada) == nil and data.BaseShieldUntil == nil, "fini : parcelle et profil propres")
	check(#notifies(ada, ENDED) == 1, "Ada prévenue de la fin, une fois")
	rob(bob, ada, 5)
	check(data.Items["v-banana"] == nil, "second vol réussi")
	check(untilOf(ada) == nil and data.BaseShieldUntil == nil, "pas de second essai")
	check(#notifies(ada, GIFT) == 1, "pas de second message")
	leave(ada)
	ada = rejoin(ada)
	data = STORE[ada.UserId]
	addItem(data, "again", "Z1_Donut")
	check(data.BaseShieldTrial == true and not (select(1, Shield.Handle(ada, "/shield trial"))), "après une reconnexion : essai toujours marqué, refusé")

	section("5. achat : ajouté à la fin en cours, heures réelles, déconnexion")
	local co = coroutine.create(function()
		return Shield.GrantFor(ada, 3600)
	end)
	local _, ok = coroutine.resume(co)
	check(ok == true and coroutine.status(co) == "dead", "GrantFor sans yield")
	check(math.abs(left(ada) - 3600) < 0.01, "1 h")
	check(#notifies(ada, "Shield on! Nobody can rob your shop for 1h.") == 1, "message d'achat")
	Shield.GrantFor(ada, 86400)
	check(math.abs(left(ada) - 90000) < 0.01, `1 h + 24 h = 90000 s (trouvé {left(ada)})`)
	check(longTimers(3000) == 1, `un seul délai après deux achats (trouvé {longTimers(3000)})`)
	local endAt = untilOf(ada)
	local oldPlot = shopOf(ada)
	leave(ada)
	advance(0.2)
	check(longTimers(3000) == 0, `départ : délai annulé (trouvé {longTimers(3000)})`)
	check(oldPlot:GetAttribute("BaseShieldUntil") == nil, "parcelle rendue sans bouclier")
	local cy = join("Cy", profile())
	check(shopOf(cy) == oldPlot and untilOf(cy) == nil and not Shield.IsShielded(cy), "le suivant sur la parcelle n'en hérite pas")
	skipClock(80000)
	ada = rejoin(ada)
	check(untilOf(ada) == endAt, "de retour 80000 s plus tard, sur une autre parcelle : même date de fin")
	check(shopOf(ada) ~= oldPlot, "(autre parcelle)")
	check(math.abs(left(ada) - 10000) < 3, `il reste 10000 s (trouvé {left(ada)})`)
	check(not breakDoor(bob, shopOf(ada), 200), "porte toujours refusée")
	leave(ada)
	skipClock(20000)
	ada = rejoin(ada)
	check(untilOf(ada) == nil and STORE[ada.UserId].BaseShieldUntil == nil, "fini pendant l'absence : rien sur la parcelle ni au profil")
	check(#notifies(ada, AWAY) == 1, "prévenue au retour, une fois")
	check(breakDoor(bob, shopOf(ada), 300), "porte de nouveau cassable")
	for _, bad in { 0, -5, 0 / 0, math.huge } do
		check(Shield.GrantFor(ada, bad) == false, `durée {bad} refusée`)
	end
	check(STORE[ada.UserId].BaseShieldUntil == nil, "aucune durée refusée n'écrit")

	section("6. le bouclier tombe si elle casse la porte d'un joueur, après un avertissement")
	Shield.GrantFor(ada, 259200)
	check(math.abs(left(ada) - 259200) < 0.01, "72 h")
	check(not WindowService.IsBroken(windowIdOf(shopOf(ada))), "achat porte cassée : porte refaite")
	WindowService.GetFreePlotHP = function(model)
		return if PlotService.IsBotPlot(model) then 5 else 0
	end
	local bot = PlotService.ReserveForBot("Botty")
	advance(2) -- PV de sa porte relus
	check(breakDoor(ada, bot, 60), "porte du bot cassée")
	check(Shield.IsShielded(ada) and #notifies(ada, WARNING) == 0, "bot : bouclier gardé, aucun avertissement")
	local plotB = shopOf(bob)
	local idB = windowIdOf(plotB)
	local counted = 0
	WindowService.OnHit(function(player)
		if player == ada then
			counted += 1
		end
	end)
	advance(3) -- débit du remote HitWindow
	local function muted(model)
		return RefusedHit.windowRefused({ Player = ada, Model = model, Kind = "Plot", WindowId = windowIdOf(model), Position = Vector3.new(), Now = serverNow() })
	end
	check(muted(plotB) == "ShieldWarning", "RefusedHit : premier coup sans impact")
	check(muted(bot) == nil and muted(shopOf(ada)) ~= "ShieldWarning", "RefusedHit : pas sur la porte du bot, ni la sienne pour cette raison")
	breakDoor(ada, plotB, 1)
	check(muted(plotB) == nil, "RefusedHit : averti, le coup suivant garde son impact")
	check(counted == 0 and #notifies(ada, WARNING) == 1 and Shield.IsShielded(ada), "premier coup : retenu et averti, bouclier gardé")
	breakDoor(ada, plotB, 1)
	check(counted == 1 and #notifies(ada, WARNING) == 1 and Shield.IsShielded(ada), "deuxième coup : compté, bouclier gardé")
	advance(31)
	check(muted(plotB) == "ShieldWarning", "RefusedHit : 31 s plus tard, de nouveau sans impact")
	breakDoor(ada, plotB, 1)
	check(counted == 1 and #notifies(ada, WARNING) == 2, "31 s sans frapper : avertie de nouveau")
	check(breakDoor(ada, plotB, 300), "porte de Bob cassée")
	advance(0.2)
	check(untilOf(ada) == nil and STORE[ada.UserId].BaseShieldUntil == nil and not Shield.IsShielded(ada), "bouclier tombé, profil propre")
	check(#notifies(ada, DROPPED) == 1, "Ada prévenue")
	check(ada:GetAttribute("BaseShieldUntil") == nil and ada:GetAttribute("BaseShieldWarned") == nil and longTimers(3000) == 0, "attributs retirés, délai annulé")
	check(muted(plotB) == nil, "RefusedHit : plus de bouclier, plus de coup retenu")
	check(#notifies(ada, ENDED) == 0, "pas de message de fin en plus")

	section("7. arrivée sans parcelle libre : bouclier posé quand une parcelle se libère")
	local eve = join("Eve", profile(3600, { BaseShieldUntil = serverNow() + 5000 }))
	check(shopOf(eve) == nil and Shield.IsShielded(eve), "5 parcelles prises : Eve attend, son temps court")
	leave(dan)
	advance(0.5)
	check(shopOf(eve) ~= nil and left(eve) > 4990 and left(eve) <= 5000, "parcelle de Dan : bouclier posé, même date de fin")

	section("8. commandes d'essai (Studio)")
	check(Shield.Handle(ada, "/shield reset") == true and STORE[ada.UserId].BaseShieldTrial == nil, "Reset : essai de nouveau possible")
	check(Shield.Handle(ada, "/shield trial") == true and math.abs(left(ada) - 600) < 0.01, "Trial : 600 s")
	check(Shield.Handle(ada, "/shield 60") == true and math.abs(left(ada) - 660) < 0.01, "/shield 60 : 660 s")
	check(Shield.Handle(ada, "/shield reset") == true and untilOf(ada) == nil, "Reset : bouclier retiré")
	for _, bad in { "/shield", "/shield nope", "/shield -5", "/shield nan" } do
		check(Shield.Handle(ada, bad) == false and untilOf(ada) == nil, `« {bad} » refusé`)
	end
	check(Shield.Handle(cy, "/shield 60") == false and untilOf(cy) == nil, "pas admin : refusé")

	section("9. palier (couleur du dôme) : le plus grand reçu tant que le bouclier dure")
	local function tier(player)
		return shopOf(player):GetAttribute("BaseShieldTier")
	end
	check(tier(ada) == nil and STORE[ada.UserId].BaseShieldTier == nil, "sans bouclier : aucun palier")
	Shield.Handle(ada, "/shield trial")
	check(tier(ada) == 1 and STORE[ada.UserId].BaseShieldTier == nil, "essai : 1 (rien d'écrit de plus au profil)")
	Shield.GrantFor(ada, 86400)
	check(tier(ada) == 2 and STORE[ada.UserId].BaseShieldTier == 2, "essai puis 24 h : 2")
	Shield.GrantFor(ada, 259200)
	check(tier(ada) == 3, "puis 72 h : 3")
	Shield.GrantFor(ada, 3600)
	check(tier(ada) == 3 and STORE[ada.UserId].BaseShieldTier == 3, "puis 1 h : reste 3")
	local tierPlot, tierEnd = shopOf(ada), untilOf(ada)
	leave(ada)
	advance(0.2)
	check(tierPlot:GetAttribute("BaseShieldTier") == nil, "parcelle rendue sans palier")
	ada = rejoin(ada)
	check(tier(ada) == 3 and untilOf(ada) == tierEnd, "retour sur un autre serveur : même palier, même fin")
	Shield.GrantFor(ada, 86400)
	check(tier(ada) == 3, "24 h après le retour : reste 3")
	skipClock(left(ada) - 2)
	leave(ada)
	ada = rejoin(ada)
	advance(4)
	check(untilOf(ada) == nil and tier(ada) == nil and STORE[ada.UserId].BaseShieldTier == nil, "fin : palier parti avec le bouclier")
	Shield.GrantFor(ada, 3600)
	check(tier(ada) == 1 and STORE[ada.UserId].BaseShieldTier == nil, "nouvel achat 1 h : 1")
	STORE[ada.UserId].BaseShieldUntil, STORE[ada.UserId].BaseShieldTier = serverNow() - 5, 3
	Shield.GrantFor(ada, 3600)
	check(tier(ada) == 1, "vieux palier d'un bouclier déjà fini : pas repris")

	section("10. textes de durée")
	local format = sharedModule("Config/BaseShield").FormatTime
	for seconds, expected in { [45] = "45s", [59.2] = "1m", [600] = "10m", [599] = "9m 59s", [3600] = "1h", [86399] = "23h 59m", [86400] = "1d", [259199] = "2d 23h", [0] = "0s" } do
		check(format(seconds) == expected, `{seconds} s : « {format(seconds)} », attendu « {expected} »`)
	end
end

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("AddHitGate : erreur", "WARN"), "aucune erreur dans les accroches de coup")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
summary(`scénario {SCENARIO}`)

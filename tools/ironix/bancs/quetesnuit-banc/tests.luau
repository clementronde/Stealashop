--!nocheck
-- Banc quetesnuit : scénarios (run.sh). Attendus écrits à la main : jour de 480 s, nuit de 240 s, 3 joueurs au moins, deux alarmes
-- dès 5, absent à 120 s, débutant sous 600 s (colis) et sous 900 s (boutique), objets rangés : la moitié du revenu, 20 s ; textes exacts.

local ALARM, REFUSED = "AlarmBroken", "Your alarm is broken: no lock until dawn!"
local function plotOf(player)
	return shopOf(player)
end
local function isBroken(player)
	return plotOf(player):GetAttribute(ALARM) == true
end
-- Noms des propriétaires en panne, dans l'ordre alphabétique : « Ada », « Ada Eve », « ».
local function broken()
	local names = {}
	for _, player in Players:GetPlayers() do
		local plot = plotOf(player)
		if plot and plot:GetAttribute(ALARM) == true then
			table.insert(names, player.Name)
		end
	end
	table.sort(names)
	return table.concat(names, " ")
end
local function brokenPlots()
	local count = 0
	for _, entry in SHOPS do
		count += if entry.model:GetAttribute(ALARM) ~= nil then 1 else 0
	end
	return count
end
-- Cinq objets exposés du catalogue du jour (communs de la zone 1), un uid par joueur : « Ada-1 » à « Ada-5 ».
local COMMONS = {}
for id, item in sharedModule("Config/Items").ById do
	if item.Zone == 1 and item.Rarity == "Common" then
		table.insert(COMMONS, id)
	end
end
table.sort(COMMONS)
assert(#COMMONS >= 5, "catalogue de la zone 1 trop court")
local function stock(data, owner)
	for slot = 1, 5 do
		addItem(data, `{owner}-{slot}`, COMMONS[slot], slot)
	end
end
local function profile(owner, extra)
	local data = newProfile()
	data.Upgrades.DisplaySlots = 6
	if owner then
		stock(data, owner)
	end
	for key, value in extra or {} do
		data[key] = value
	end
	return data
end
-- Annonces reçues par `player` depuis `from` (rang dans REMOTE_LOG) : { « message | détail » }.
local function mark()
	return #REMOTE_LOG
end
local function said(player, from)
	local list = {}
	for index = from + 1, #REMOTE_LOG do
		local entry = REMOTE_LOG[index]
		if entry.name == "Announce" and entry.to == player then
			table.insert(list, `{entry.args[1]} | {entry.args[2]}`)
		end
	end
	return table.concat(list, " ; ")
end
local function told(player, text, from)
	local count = 0
	for index = (from or 0) + 1, #REMOTE_LOG do
		local entry = REMOTE_LOG[index]
		count += if entry.name == "Notify" and entry.to == player and entry.args[1] == text then 1 else 0
	end
	return count
end
-- Le temps passe et chacun bouge un peu toutes les 30 s (personne n'est absent), sauf `still`.
local function idle(seconds, still)
	while seconds > 0 do
		local step = math.min(seconds, 30)
		advance(step, 0.25)
		seconds -= step
		for _, player in Players:GetPlayers() do
			local root = rootOf(player)
			if root and player ~= still then
				local side = if player:GetAttribute("BancCote") then -5 else 5
				player:SetAttribute("BancCote", if side > 0 then true else nil)
				moveTo(player, root.Position + Vector3.new(side, 0, 0))
			end
		end
	end
end
local function nightNow()
	assert(Night.SkipTo("Night"), "SkipTo refusé")
	flush()
end
local function dawnNow()
	assert(Night.SkipTo("Day"), "SkipTo refusé")
	flush()
	advance(0.2)
end
local function phase()
	return Workspace:GetAttribute("NightPhase")
end
-- Attend la phase `wanted` au rythme du vrai cycle.
local function wait(wanted)
	for _ = 1, 150 do
		if phase() == wanted then
			return
		end
		idle(5)
	end
	error(`phase {wanted} jamais venue`)
end
local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function lockLeft(player)
	local value = plotOf(player):GetAttribute("LockedUntil")
	return if type(value) == "number" then math.max(0, value - serverNow()) else 0
end
local function lock(player)
	advance(0.6) -- débit du remote
	fireAs(player, "LockShop")
	flush()
	return lockLeft(player) > 0
end
local function won(player)
	return STORE[player.UserId].NightsSurvived
end
local function owns(player, id)
	return table.find(TitleService.Owned(player) or {}, id) ~= nil
end
local function rejoin(player)
	local data = STORE[player.UserId]
	local again = newPlayer(player.Name)
	again.UserId = player.UserId
	spawnCharacter(again, Vector3.new(0, 3, 0))
	DataService._load(again, data)
	advance(0.5)
	return again
end
-- Vols, par les vrais services : porte cassée, prise en deux appels, course jusque chez soi.
local GRAB = sharedModule("Config/PvP").StealGrabTime
local function open(thief, victim)
	local id = windowIdOf(plotOf(victim))
	return WindowService.IsBroken(id) or (breakDoor(thief, plotOf(victim), 400))
end
local function take(thief, victim, slot)
	local plot = plotOf(victim)
	open(thief, victim)
	standBy(thief, plot, slot)
	local index = plot:GetAttribute("PlotIndex")
	fireAs(thief, "StealItem", index, slot, "Begin")
	advance(GRAB + 0.1)
	fireAs(thief, "StealItem", index, slot, "End")
	flush()
	return CarryService.IsCarrying(thief)
end
local HOLDING, WON, LOST = "Holding", "Won", "Lost"

if SCENARIO == "nuits" then
	section("première nuit, au rythme du vrai cycle : tenue")
	local ada = join("Ada", profile("Ada"))
	local bob = join("Bob", profile("Bob", { Title = "OG", TitleOG = true }))
	local cyd = join("Cyd", profile("Cyd", { NightsSurvived = 1, Title = "" }))
	check(Quest.IsActive(), "actif au DEV avec les valeurs du dépôt")
	check(cyd:GetAttribute("NightsSurvived") == 1 and ada:GetAttribute("NightsSurvived") == 0, "nuits gagnées lues à l'arrivée")
	check(owns(cyd, "NightSurvivor") and not owns(ada, "NightSurvivor"), "titre à qui a déjà gagné une nuit, pas aux autres")
	check(cyd:GetAttribute("PlayerTitle") == nil, "Cyd avait choisi de ne montrer aucun titre")
	idle(470)
	check(phase() == "Warning" and brokenPlots() == 0, "le jour : aucune alarme en panne")
	local from = mark()
	idle(12)
	check(phase() == "Night", "la nuit est tombée")
	check(broken() == "Ada", `une seule panne, la première arrivée (trouvé « {broken()} »)`)
	check(ada:GetAttribute("NightQuest") == HOLDING and bob:GetAttribute("NightQuest") == nil, "l'état de la nuit est sur la propriétaire seule")
	local left = Workspace:GetAttribute("NightPhaseEndsAt") - serverNow()
	check(left > 236 and left <= 240, `l'heure de l'aube est publiée : 4 min (trouvé {left})`)
	check(said(ada, from) == "YOUR ALARM IS BROKEN! | No shop lock: survive until dawn", `annonce à la propriétaire (trouvé « {said(ada, from)} »)`)
	check(said(bob, from) == "ADA'S ALARM IS BROKEN! | No shop lock until dawn" and said(cyd, from) == said(bob, from), `annonce à chacun (trouvé « {said(bob, from)} »)`)
	idle(230)
	check(phase() == "Night" and broken() == "Ada" and won(ada) == nil, "10 s avant l'aube : toujours en panne, rien de gagné")
	local saves = #DataService.saves
	from = mark()
	idle(12)
	check(phase() == "Day" and brokenPlots() == 0 and ada:GetAttribute("NightQuest") == WON and ada:GetAttribute("NightQuestSpot") == nil, "l'aube : l'alarme est réparée, verdict lisible par l'écran")
	check(won(ada) == 1 and ada:GetAttribute("NightsSurvived") == 1, `une nuit gagnée (trouvé {won(ada)})`)
	check(owns(ada, "NightSurvivor") and ada:GetAttribute("PlayerTitle") == "NightSurvivor", "titre reçu et montré tout de suite")
	check(TITLE_LIST.ById.NightSurvivor.Label == "NIGHT SURVIVOR" and select(2, TitleService.AdminGrant(bob, "NightSurvivor")) == "Unknown", "son texte ; GIVE TITLE ne le donne jamais")
	check(said(ada, from) == "YOU SURVIVED THE NIGHT! | NIGHT SURVIVOR unlocked!", `annonce du palier (trouvé « {said(ada, from)} »)`)
	check(said(bob, from) == "Ada survived the night! | Broken alarm, nothing lost", `annonce à chacun (trouvé « {said(bob, from)} »)`)
	local snapshot = nil
	for index = saves + 1, #DataService.saves do
		local save = DataService.saves[index]
		snapshot = if save.player == ada then save.snapshot else snapshot
	end
	check(snapshot ~= nil and snapshot.NightsSurvived == 1 and snapshot.Title == "NightSurvivor", "sauvegarde demandée à l'aube, nuit et titre dedans")
	check(won(bob) == nil and won(cyd) == 1, "les autres n'ont rien gagné")

	section("deuxième nuit : une autre, jamais deux nuits de suite")
	wait("Night")
	from = mark()
	check(broken() == "Bob", `Bob, qui attend depuis plus longtemps que Cyd (trouvé « {broken()} »)`)
	wait("Day")
	check(won(bob) == 1 and owns(bob, "NightSurvivor") and bob:GetAttribute("PlayerTitle") == "OG", "Bob gagne ; son titre choisi reste montré")

	section("partir et revenir")
	leave(ada)
	check(STORE[ada.UserId].NightsSurvived == 1, "profil écrit au départ : une nuit")
	idle(30)
	ada = rejoin(ada)
	check(ada:GetAttribute("NightsSurvived") == 1 and owns(ada, "NightSurvivor") and ada:GetAttribute("PlayerTitle") == "NightSurvivor", "revenue : nuit, titre et choix gardés")

	section("troisième nuit : un vol, puis quatrième : un vol repris")
	wait("Night")
	check(broken() == "Cyd", `Cyd (trouvé « {broken()} »)`)
	from = mark()
	check(take(bob, cyd, 1), "(Bob prend le soda)")
	runHome(bob, plotOf(cyd))
	check(STORE[cyd.UserId].Items["Cyd-1"] == nil, "(objet perdu)")
	check(said(cyd, from) == "" and cyd:GetAttribute("NightQuest") == HOLDING, "au moment du vol : rien n'est joué, elle peut encore reprendre son objet")
	from = mark()
	wait("Day")
	check(won(cyd) == 1 and cyd:GetAttribute("NightQuest") == LOST, "à l'aube, il manque : perdue ; ses nuits d'avant restent")
	check(said(cyd, from) == "ROBBED BEFORE DAWN! | You keep 1 OF 5", `dit à elle seule (trouvé « {said(cyd, from)} »)`)
	check(said(ada, from) == "" and said(bob, from) == "", "les autres ne l'entendent pas")
	wait("Night")
	check(broken() == "Bob", `Bob attend depuis la 2e nuit, Ada depuis son retour (trouvé « {broken()} »)`)
	wait("Day")
	wait("Night")
	check(broken() == "Ada", `puis Ada (trouvé « {broken()} »)`)
	check(take(bob, ada, 2), "(Bob prend les chips d'Ada)")
	CarryService.Fail(bob, "Bat")
	advance(0.3)
	from = mark()
	wait("Day")
	check(won(ada) == 2, `objet repris en chemin : la nuit est gagnée (trouvé {won(ada)})`)
	check(said(ada, from) == "YOU SURVIVED THE NIGHT! | Night 2 OF 5", `palier pas livré : seulement le compte (trouvé « {said(ada, from)} »)`)

	section("aucun titre voulu : jamais remis de force")
	wait("Night")
	check(broken() == "Cyd", `(Cyd ; trouvé « {broken()} »)`)
	wait("Day")
	check(won(cyd) == 2 and cyd:GetAttribute("PlayerTitle") == nil and STORE[cyd.UserId].Title == "", "2e nuit de Cyd : son choix de ne rien montrer reste")
elseif SCENARIO == "choix" then
	local ada = join("Ada", profile("Ada"))
	local bob = join("Bob", profile("Bob"))
	section("moins de 3 joueurs : aucune panne")
	idle(30)
	nightNow()
	check(phase() == "Night" and broken() == "", `2 joueurs (trouvé « {broken()} »)`)
	dawnNow()
	local cyd = join("Cyd", profile("Cyd"))
	idle(30)
	nightNow()
	check(broken() == "Ada", `3 joueurs : une boutique, celle qui attend depuis le plus longtemps (trouvé « {broken()} »)`)
	dawnNow()

	-- La file tenue par le banc : { le suivant, l'autre, celui de la nuit d'avant }.
	local line = { bob, cyd, ada }
	DisplayService.IsHidden = function(player)
		return HIDDEN[player] == true
	end
	-- `exclude(x)` rend la fonction qui annule : x, premier de la file, est sauté ; la nuit d'après, règle levée, c'est lui.
	local function rule(label, reason, exclude, still)
		section(label)
		local x, y, last = line[1], line[2], line[3]
		local undo = exclude(x)
		idle(if still then 125 else 5, if still then x else nil)
		check(Quest.Refusal(x) == reason, `raison {reason} (trouvé {tostring(Quest.Refusal(x))})`)
		nightNow()
		check(broken() == y.Name, `{x.Name} sauté, {y.Name} choisi (trouvé « {broken()} »)`)
		dawnNow()
		if undo then
			undo()
		end
		idle(5)
		if still then
			moveTo(x, rootOf(x).Position + Vector3.new(4, 0, 0))
			advance(6)
		end
		nightNow()
		check(broken() == x.Name, `contrôle, règle levée : {x.Name} (trouvé « {broken()} »)`)
		dawnNow()
		line = { last, y, x }
	end
	local function played(seconds)
		return function(player)
			local data = STORE[player.UserId]
			data.Lifetime.PlaySeconds += seconds - Night.GetShieldPlayed(player)
			return function()
				data.Lifetime.PlaySeconds += 5000
			end
		end
	end
	rule("dans le tuto", "Tutorial", function(player)
		IN_TUTO[player] = true
		return function()
			IN_TUTO[player] = nil
		end
	end)
	rule("débutant : moins de 10 min de jeu, même s'il a déjà cassé une porte", "Beginner", function(player)
		STORE[player.UserId].BrokePlayerDoor = true
		return played(100)(player)
	end)
	rule("débutant : boutique protégée jusqu'à 15 min", "Beginner", function(player)
		STORE[player.UserId].BrokePlayerDoor = nil
		return played(700)(player)
	end)
	rule("absent : 2 min sans bouger", "Afk", function() end, true)
	rule("sous bouclier", "Shield", function(player)
		assert(Shield.GrantFor(player, 3600))
		return function()
			STORE[player.UserId].BaseShieldUntil = nil
			plotOf(player):SetAttribute("BaseShieldUntil", nil)
		end
	end)
	local function unlockLater(player)
		return function()
			plotOf(player):SetAttribute("LockedUntil", nil)
		end
	end
	rule("sous verrou payé", "PaidLock", function(player)
		assert(SkillTree.LockFor(player, 600))
		return unlockLater(player)
	end)
	rule("verrou gratuit, puis prolongé par un achat", "PaidLock", function(player)
		assert(lock(player), "verrou gratuit refusé")
		assert(SkillTree.LockFor(player, 600))
		return unlockLater(player)
	end)
	rule("boutique vide", "Empty", function(player)
		local slots = DisplayService.GetExposed(player)
		for _, item in slots do
			DisplayService.Unplace(player, item.Uid)
		end
		advance(0.5)
		return function()
			for slot, item in slots do
				DisplayService.PlaceItem(player, item.Uid, slot)
			end
			advance(0.5)
		end
	end)
	rule("encore sur l'écran de chargement", "Loading", function(player)
		HIDDEN[player] = true
		return function()
			HIDDEN[player] = nil
		end
	end)

	section("un verrou gratuit qui court ne protège pas")
	local x = line[1]
	check(lock(x), "(verrou gratuit)")
	nightNow()
	check(broken() == x.Name and lockLeft(x) == 0, `{x.Name} choisi, verrou arrêté`)
	dawnNow()
	line = { line[2], line[3], x }

	section("seul possible : jamais deux nuits de suite")
	local only = line[1]
	for _, player in { ada, bob, cyd } do
		IN_TUTO[player] = if player ~= only then true else nil
	end
	nightNow()
	check(broken() == only.Name, `({only.Name})`)
	dawnNow()
	nightNow()
	check(broken() == "" and Quest.Refusal(only) == "LastNight", `la nuit d'après : personne (trouvé « {broken()} »)`)
	dawnNow()
	nightNow()
	check(broken() == only.Name, `la suivante : lui de nouveau (trouvé « {broken()} »)`)
	dawnNow()
	local other = if only == cyd then bob else cyd
	leave(other)
	nightNow()
	check(broken() == "", "nuit à 2 joueurs")
	dawnNow()
	other = rejoin(other)
	IN_TUTO[other] = true
	idle(5)
	nightNow()
	check(broken() == only.Name, `une nuit sans panne compte comme une nuit passée (trouvé « {broken()} »)`)
	dawnNow()
	table.clear(IN_TUTO)
	for _, player in { ada, bob, cyd, other } do
		if player.Parent then
			STORE[player.UserId].Lifetime.PlaySeconds += 5000
		end
	end

	section("4 joueurs : une panne ; 5 joueurs : deux")
	local dan = join("Dan", profile("Dan"))
	idle(5)
	nightNow()
	check(#string.split(broken(), " ") == 1 and broken() ~= "", `4 joueurs : une (trouvé « {broken()} »)`)
	dawnNow()
	join("Eve", profile("Eve"))
	idle(5)
	check(#Players:GetPlayers() == 5, "(5 joueurs)")
	nightNow()
	check(#string.split(broken(), " ") == 2, `5 joueurs : deux (trouvé « {broken()} »)`)
	local from = mark()
	dawnNow()
	local held = select(2, string.gsub(said(dan, from), "survived the night!", ""))
	check(held + (if string.find(said(dan, from), "YOU SURVIVED", 1, true) then 1 else 0) == 2, `deux nuits gagnées à l'aube (trouvé « {said(dan, from)} »)`)
elseif SCENARIO == "verrou" then
	local ada = join("Ada", profile("Ada"))
	local bob = join("Bob", profile("Bob"))
	join("Cyd", profile("Cyd"))
	idle(10)
	local plot, S = plotOf(ada), refsOfShop(plotOf(ada))
	section("le verrou gratuit s'arrête et ne se relance plus")
	check(lock(ada) and lockLeft(ada) > 20, `(verrou gratuit de {math.ceil(lockLeft(ada))} s)`)
	check(not breakDoor(bob, plot, 30), "(verrouillée : la porte ne se casse pas)")
	nightNow()
	check(broken() == "Ada" and plot:GetAttribute("LockedUntil") == nil, "à la panne : verrou levé tout de suite")
	check(not lock(ada) and told(ada, REFUSED) == 1, "l'invite est refusée, avec la raison")
	moveTo(ada, S.center)
	advance(2.5)
	rootOf(ada).AssemblyLinearVelocity = Vector3.new(10, 0, 0)
	FLOOR_BUTTON.Touched:Fire(rootOf(ada))
	flush()
	check(lockLeft(ada) == 0 and told(ada, REFUSED) == 2, `le bouton au sol aussi (trouvé {told(ada, REFUSED)} refus)`)
	check(lock(bob), "le verrou des autres boutiques marche")
	check(breakDoor(bob, plot, 400), "la porte d'Ada se casse comme une autre")

	section("ce qui est payé garde son effet")
	check(SkillTree.LockFor(ada, 600) == true and lockLeft(ada) > 599, "verrou acheté pendant la panne : 600 s")
	check(not WindowService.IsBroken(windowIdOf(plot)) and not breakDoor(bob, plot, 30), "porte refaite, coups refusés")
	SkillTree.StopFreeLock(plot)
	check(lockLeft(ada) > 590, "la panne ne lève jamais un verrou acheté")
	plot:SetAttribute("LockedUntil", nil)
	check(breakDoor(bob, plot, 400), "(contrôle : sans lui, la porte se casse)")
	check(Shield.GrantFor(ada, 3600) == true, "(bouclier acheté pendant la panne)")
	check(not breakDoor(bob, plot, 30), "le bouclier protège")
	STORE[ada.UserId].BaseShieldUntil = nil
	plot:SetAttribute("BaseShieldUntil", nil)

	-- Décision en attente (question à Cantin, 24/12) : Long Lock (gamepass FastOpen) rallonge le verrou gratuit ; en panne, il n'y a plus
	-- rien à rallonger. S'il doit garder son verrou, passer cette ligne à true.
	local LONG_LOCK_KEPT = false
	section(`Long Lock : son verrou {if LONG_LOCK_KEPT then "marche" else "ne marche pas non plus"} pendant la panne`)
	PASSES[bob] = { FastOpen = true }
	plotOf(bob):SetAttribute("LockedUntil", nil)
	bob:SetAttribute("LockReadyAt", nil)
	check(lock(bob) and lockLeft(bob) > 59, `(verrou de Long Lock : 60 s, trouvé {math.ceil(lockLeft(bob))})`)
	check(Quest.Test(bob, "break") == true and (lockLeft(bob) > 0) == LONG_LOCK_KEPT, "celui qui court")
	bob:SetAttribute("LockReadyAt", nil)
	check(lock(bob) == LONG_LOCK_KEPT, "un nouveau")

	section("à l'aube, tout remarche")
	check(isBroken(ada), "(toujours en panne)")
	dawnNow()
	check(not isBroken(ada) and plot:GetAttribute(ALARM) == nil, "attribut retiré")
	idle(10) -- fin de la recharge du verrou arrêté
	check(lock(ada) and lockLeft(ada) > 20, "le verrou gratuit marche de nouveau")
elseif SCENARIO == "vols" or SCENARIO == "renaissance" then
	local ada = join("Ada", profile("Ada", { BaseShieldTrial = true, Monetization = { Passes = {} } })) -- bouclier offert au premier vol subi : déjà eu
	local bob = join("Bob", profile("Bob", { BaseShieldTrial = true }))
	local cyd = join("Cyd", profile("Cyd"))
	join("Dan", profile("Dan"))
	WindowService.GetPlotRegen = function()
		return 0
	end
	idle(5)
	local plot = plotOf(ada)
	-- Seule Ada peut être choisie : une nuit sur deux (les autres sont dans le tuto au moment du choix).
	local function adaNight(before)
		idle(6)
		advance(5)
		for _, player in Players:GetPlayers() do
			IN_TUTO[player] = true -- une nuit sans personne, pour qu'Ada ne soit pas « choisie hier »
		end
		nightNow()
		dawnNow()
		IN_TUTO[ada] = nil
		if before then
			table.clear(IN_TUTO)
			before()
			for _, player in Players:GetPlayers() do
				IN_TUTO[player] = if player ~= ada then true else nil
			end
		end
		nightNow()
		table.clear(IN_TUTO)
		assert(broken() == "Ada", `panne d'Ada attendue (trouvé « {broken()} »)`)
	end
	-- Remet les objets d'Ada et chacun chez soi, mains vides.
	local function refill()
		for _, player in Players:GetPlayers() do
			if CarryService.IsCarrying(player) then
				CarryService.Fail(player, "Bat")
			end
			moveTo(player, refsOfShop(plotOf(player)).center)
		end
		local data = STORE[ada.UserId]
		for slot = 1, 2 do
			local uid = `Ada-{slot}`
			for _, player in { bob, cyd } do
				DisplayService.Unplace(player, uid)
				STORE[player.UserId].Items[uid] = nil
			end
			data.Items[uid] = data.Items[uid] or { Id = COMMONS[slot], Source = "NPC", At = 0, Zone = 1 }
			local there = DisplayService.GetExposed(ada)[slot]
			if there and there.Uid ~= uid then
				DisplayService.Unplace(ada, there.Uid)
			end
			DisplayService.PlaceItem(ada, uid, slot)
		end
		advance(1)
	end
	local count = 0
	local function verdict(label, wins)
		dawnNow()
		count += if wins then 1 else 0
		check((won(ada) or 0) == count, `{label} : nuit {if wins then "gagnée" else "perdue"} (trouvé {won(ada)}, attendu {count})`)
		refill()
	end

	-- L'objet d'Ada, déposé chez Bob, qu'elle revole et rapporte.
	local function takeBack()
		assert(take(bob, ada, 1), "prise de Bob")
		runHome(bob, plot)
		assert(STORE[bob.UserId].Items["Ada-1"], "pas déposé chez Bob")
		local shown = nil -- présentoir où Bob l'expose
		for slot, item in DisplayService.GetExposed(bob) do
			shown = if item.Uid == "Ada-1" then slot else shown
		end
		if shown == nil then
			DisplayService.Unplace(bob, "Bob-1")
			assert(DisplayService.PlaceItem(bob, "Ada-1", 1), "objet pas exposé chez Bob")
			shown = 1
		end
		check(take(ada, bob, shown), "(Ada le reprend chez Bob)")
		runHome(ada, plotOf(bob))
		check(STORE[ada.UserId].Items["Ada-1"] ~= nil and STORE[bob.UserId].Items["Ada-1"] == nil, "(de retour dans son profil)")
	end
	if SCENARIO == "renaissance" then
		section("déposé, revolé, puis donné à la vraie renaissance")
		local Rebirths = sharedModule("Config/Rebirths")
		local data = STORE[ada.UserId]
		data.Items["Ada-1"].Id = Rebirths.Get(1).ItemId -- l'objet que demande la première renaissance
		data.Cash, data.BestHeistZone, data.Offline = 1e30, 6, {}
		adaNight()
		takeBack()
		advance(1)
		local ok, why = serverModule("RebirthService").Request(ada, 1)
		check(ok == true and data.Items["Ada-1"] == nil and data.Rebirths == 1, `(renaissance faite, l'objet est parti ; {tostring(why)})`)
		verdict("repris puis donné", true)
	else
	section("pris et mis en sûreté pendant la nuit")
	adaNight()
	check(take(bob, ada, 1), "(prise)")
	runHome(bob, plot)
	check(STORE[bob.UserId].Items["Ada-1"] ~= nil and ada:GetAttribute("NightQuest") == HOLDING, "déposé chez lui : elle a jusqu'à l'aube pour le reprendre")
	check(isBroken(ada) and not lock(ada), "l'alarme reste en panne jusqu'à l'aube")
	local before = mark()
	verdict("vol réussi, pas repris", false)
	check(said(ada, before) == "ROBBED BEFORE DAWN! | ", `aucune nuit à garder (trouvé « {said(ada, before)} »)`)

	section("repris chez le voleur avant l'aube")
	adaNight()
	takeBack()
	verdict("revolé au voleur", true)

	section("repris chez le voleur, puis vendu")
	adaNight()
	takeBack()
	DisplayService.Unplace(ada, "Ada-1")
	STORE[ada.UserId].Items["Ada-1"] = nil
	advance(1)
	verdict("revolé, puis vendu", true)

	section("racheté avec Revenge avant l'aube")
	-- La copie de l'objet volé par `thief`, livrée par le vrai chemin du reçu (la fenêtre d'achat, ouverte avant, marque sa fiche).
	local function buyBack(thief, before)
		local data = STORE[ada.UserId]
		local last = nil -- sa dernière fiche, ou la dernière d'avant `before`
		for _, theft in data.Monetization.Revenge.Thefts do
			theft.Asked = nil
			last = if theft.Thief == thief.UserId and theft.At < (before or math.huge) and (last == nil or theft.At > last.At) then theft else last
		end
		assert(last, "aucune fiche Revenge")
		last.Asked, last.Seen, last.Windows = 1, 1, 1
		local price = sharedModule("Config/Monetization").RevengeOfferFor("Common")
		assert(price, "aucune offre Revenge pour un commun")
		assert(serverModule("MonetizationService").Revenge.problem(ada, data, price) == nil, "reçu refusé")
		serverModule("MonetizationService").Revenge.grant(ada, data, price)
		flush()
	end
	adaNight()
	check(take(bob, ada, 1), "(prise)")
	runHome(bob, plot)
	advance(1)
	buyBack(bob)
	check(STORE[ada.UserId].Items["Ada-1"] == nil and STORE[bob.UserId].Items["Ada-1"] ~= nil, "(le voleur garde le sien, elle a sa copie)")
	verdict("copie rachetée", true)

	section("deux objets volés, un seul repris")
	adaNight()
	check(take(cyd, ada, 1), "(prise de Cyd)")
	runHome(cyd, plot)
	check(take(bob, ada, 2), "(prise de Bob)")
	runHome(bob, plot)
	advance(1)
	buyBack(cyd)
	verdict("il en manque un", false)

	section("repris en chemin par la batte de la propriétaire, qui le vend ensuite")
	adaNight()
	check(take(bob, ada, 1), "(prise)")
	CarryService.Fail(bob, "Bat")
	advance(0.3)
	check(STORE[ada.UserId].Items["Ada-1"] ~= nil, "(revenu chez elle)")
	DisplayService.Unplace(ada, "Ada-1")
	STORE[ada.UserId].Items["Ada-1"] = nil
	verdict("objet repris", true)

	section("repris, puis repris de nouveau et déposé")
	adaNight()
	take(bob, ada, 1)
	CarryService.Fail(bob, "Bat")
	advance(0.3)
	check(take(cyd, ada, 1), "(deuxième prise)")
	runHome(cyd, plot)
	verdict("deuxième vol réussi", false)

	section("copie rachetée d'un vol du jour : elle n'efface pas celui de la nuit")
	local twin = COMMONS[1]
	adaNight(function()
		assert(take(bob, ada, 1), "prise de jour")
		runHome(bob, plot)
		STORE[ada.UserId].Items["Ada-2"].Id = twin -- le même objet, en deux exemplaires
		advance(3)
	end)
	local nightAt = math.floor(now())
	check(take(bob, ada, 2), "(le jumeau, pris la nuit)")
	runHome(bob, plot)
	advance(1)
	buyBack(bob, nightAt)
	verdict("copie du vol de jour", false)
	STORE[ada.UserId].Items["Ada-2"].Id = COMMONS[2]

	section("parti avant la nuit, déposé pendant la nuit")
	adaNight(function()
		assert(take(bob, ada, 1), "prise de jour")
	end)
	check(CarryService.IsCarrying(bob), "(Bob porte encore l'objet à la tombée de la nuit)")
	runHome(bob, plot)
	check(STORE[bob.UserId].Items["Ada-1"] ~= nil, "(déposé)")
	verdict("pris avant la nuit", true)

	local function dropAndPass(first, second)
		walkTo(first, refsOfShop(plot).outside)
		walkTo(first, HUB_CENTER)
		local dropId = CarryService.DropStolen(first, rootOf(first).Position)
		assert(dropId, "objet pas lâché")
		advance(1.5)
		moveTo(second, rootOf(first).Position + Vector3.new(2, 0, 0))
		assert(CarryService.PickUpDrop(second, dropId), "objet pas ramassé")
		advance(0.2)
		assert(PvPService.IsThiefOf(second, ada), "pas devenu le voleur")
	end
	section("lâché dehors, ramassé par un autre")
	adaNight()
	check(take(bob, ada, 1), "(prise)")
	dropAndPass(bob, cyd)
	runHome(cyd, plot)
	check(STORE[cyd.UserId].Items["Ada-1"] ~= nil, "(déposé par Cyd)")
	verdict("pris la nuit, déposé par un autre", false)

	adaNight(function()
		assert(take(bob, ada, 1), "prise de jour")
	end)
	dropAndPass(bob, cyd)
	runHome(cyd, plot)
	check(STORE[cyd.UserId].Items["Ada-1"] ~= nil, "(déposé par Cyd)")
	verdict("pris le jour, passé à un autre la nuit", true)

	section("encore en route à l'aube")
	adaNight()
	check(take(bob, ada, 1), "(prise)")
	verdict("dans les bras du voleur", false)
	adaNight()
	check(take(bob, ada, 1), "(prise)")
	walkTo(bob, refsOfShop(plot).outside)
	walkTo(bob, HUB_CENTER)
	assert(CarryService.DropStolen(bob, rootOf(bob).Position), "objet pas lâché")
	advance(1)
	verdict("au sol dehors, pas ramassé", false)
	advance(95) -- 90 s au sol, puis il rentre chez Ada
	adaNight(function()
		assert(take(bob, ada, 1), "prise de jour")
	end)
	verdict("pris le jour, encore dans ses bras", true)

	section("objet au sol, sous antivol")
	adaNight()
	addItem(STORE[ada.UserId], "f-0", COMMONS[1])
	FLOOR["f-0"] = { Owner = ada, ItemId = COMMONS[1], Position = refsOfShop(plot).origin * Vector3.new(5, 0, 0) }
	open(bob, ada)
	moveTo(bob, FLOOR["f-0"].Position + Vector3.new(0, 3, 0))
	fireAs(bob, "StealFloorItem", plot:GetAttribute("PlotIndex"), "f-0", "Begin")
	advance(GRAB + 0.1)
	fireAs(bob, "StealFloorItem", plot:GetAttribute("PlotIndex"), "f-0", "End")
	flush()
	check(CarryService.IsCarrying(bob), "(pris au sol)")
	verdict("objet du sol dans les bras du voleur", false)
	FLOOR["f-0"] = nil
	STORE[ada.UserId].Items["f-0"] = nil
	adaNight()
	addItem(STORE[ada.UserId], "f-1", COMMONS[1])
	FLOOR["f-1"] = { Owner = ada, ItemId = COMMONS[1], Position = refsOfShop(plot).origin * Vector3.new(5, 0, 0) }
	open(bob, ada)
	moveTo(bob, FLOOR["f-1"].Position + Vector3.new(0, 3, 0))
	fireAs(bob, "StealFloorItem", plot:GetAttribute("PlotIndex"), "f-1", "Begin")
	advance(GRAB + 0.1)
	fireAs(bob, "StealFloorItem", plot:GetAttribute("PlotIndex"), "f-1", "End")
	flush()
	check(CarryService.IsCarrying(bob), "(pris au sol)")
	runHome(bob, plot)
	verdict("objet au sol volé", false)

	section("un vol chez quelqu'un d'autre")
	adaNight()
	local slot = next(DisplayService.GetExposed(bob))
	local uid = DisplayService.GetExposed(bob)[slot].Uid
	check(take(cyd, bob, slot), "(Cyd vole Bob)")
	runHome(cyd, plotOf(bob))
	check(STORE[bob.UserId].Items[uid] == nil, "(déposé)")
	verdict("vol chez Bob", true)
	end
elseif SCENARIO == "range" then
	-- Cinq objets du même revenu : 2 rangés = 40 %, 3 = 60 %.
	local STASHED = "Too many items put away: put them back, or this night won't count!"
	local ada = join("Ada", profile("Ada", { BaseShieldTrial = true }))
	local bob = join("Bob", profile("Bob"))
	join("Cyd", profile("Cyd"))
	WindowService.GetPlotRegen = function()
		return 0
	end
	local data = STORE[ada.UserId]
	for slot = 1, 5 do
		local uid = `Ada-{slot}`
		DisplayService.Unplace(ada, uid)
		data.Items[uid].Id = COMMONS[1]
		DisplayService.PlaceItem(ada, uid, slot)
	end
	local count = 0
	local function start()
		for _, player in Players:GetPlayers() do
			moveTo(player, refsOfShop(plotOf(player)).center)
		end
		assert(Quest.Test(ada, "break"))
		advance(1.5)
		return mark()
	end
	local function verdict(label, state, from, warnings)
		dawnNow()
		count += if state == WON then 1 else 0
		check(ada:GetAttribute("NightQuest") == state and (won(ada) or 0) == count, `{label} (trouvé {tostring(ada:GetAttribute("NightQuest"))}, {won(ada)} nuit(s))`)
		check(told(ada, STASHED, from) == warnings, `{warnings} avertissement (trouvé {told(ada, STASHED, from)})`)
		check(not isBroken(ada), "(alarme réparée)")
		for slot = 1, 5 do
			DisplayService.PlaceItem(ada, `Ada-{slot}`, slot)
		end
		advance(0.5)
	end
	local function putAway(first, last)
		for slot = first, last do
			DisplayService.Unplace(ada, `Ada-{slot}`)
		end
		advance(1.5)
	end
	section("deux objets sur cinq rangés")
	local from = start()
	putAway(1, 2)
	advance(30)
	verdict("40 % : la nuit compte", WON, from, 0)

	section("trois objets sur cinq rangés")
	from = start()
	putAway(1, 3)
	check(told(ada, STASHED, from) == 1 and ada:GetAttribute("NightQuest") == HOLDING, "60 % : prévenue tout de suite")
	advance(20)
	check(ada:GetAttribute("NightQuest") == "Void" and isBroken(ada), "20 s plus tard : la nuit ne compte plus, l'alarme reste en panne")
	for slot = 1, 3 do
		DisplayService.PlaceItem(ada, `Ada-{slot}`, slot)
	end
	advance(2)
	local before = mark()
	verdict("remis juste avant l'aube : ni gagnée ni perdue", nil, from, 1)
	local heard = said(ada, before) .. said(bob, before)
	check(not string.find(heard, "Ada", 1, true) and not string.find(said(ada, before), "YOU", 1, true) and not string.find(said(ada, before), "ROBBED", 1, true), "aucune annonce pour elle")

	section("déplacés, puis remis en place")
	from = start()
	putAway(1, 3)
	advance(5)
	for slot = 1, 3 do
		DisplayService.PlaceItem(ada, `Ada-{slot}`, slot)
	end
	advance(30)
	verdict("remis à temps : la nuit compte", WON, from, 1)

	section("remplacés par d'autres")
	from = start()
	for slot = 1, 3 do
		DisplayService.Unplace(ada, `Ada-{slot}`)
		addItem(data, `Neuf-{slot}`, COMMONS[1])
		DisplayService.PlaceItem(ada, `Neuf-{slot}`, slot)
	end
	advance(30)
	verdict("aussi bien garnie : la nuit compte", WON, from, 0)
	for slot = 1, 3 do
		DisplayService.Unplace(ada, `Neuf-{slot}`)
		data.Items[`Neuf-{slot}`] = nil
		DisplayService.PlaceItem(ada, `Ada-{slot}`, slot)
	end

	section("trois volés, l'un repris et vendu")
	from = start()
	for slot = 1, 2 do
		check(take(bob, ada, slot), `(prise {slot})`)
		runHome(bob, plotOf(ada))
	end
	check(take(bob, ada, 3), "(prise 3)")
	CarryService.Fail(bob, "Bat")
	advance(0.5)
	DisplayService.Unplace(ada, "Ada-3")
	data.Items["Ada-3"] = nil
	advance(30)
	verdict("volés, pas rangés : perdue, sans avertissement", LOST, from, 0)
elseif SCENARIO == "erreur" then
	section("une erreur au moment de créditer ne laisse aucune alarme en panne")
	for _, name in { "Ada", "Bob", "Cyd", "Dan", "Eve" } do
		join(name, profile(name))
	end
	idle(5)
	nightNow()
	local first, second = table.unpack(string.split(broken(), " "))
	check(second ~= nil, "(deux boutiques)")
	local players = {}
	for _, player in Players:GetPlayers() do
		players[player.Name] = player
	end
	local republish = TitleService.Republish
	TitleService.Republish = function(player)
		if player.Name == first then
			error("panne simulée")
		end
		republish(player)
	end
	dawnNow()
	check(brokenPlots() == 0, "les deux alarmes sont réparées")
	check(won(players[second]) == 1 and players[second]:GetAttribute("NightQuest") == WON, "l'autre nuit est jugée")
	check(logHas("panne simulée", "WARN"), "l'erreur est dite dans la sortie")
elseif SCENARIO == "depart" then
	local ada = join("Ada", profile("Ada"))
	local bob = join("Bob", profile("Bob"))
	local cyd = join("Cyd", profile("Cyd"))
	section("la propriétaire part")
	idle(10)
	nightNow()
	check(broken() == "Ada", "(Ada)")
	local from = mark()
	leave(ada)
	advance(0.5)
	check(brokenPlots() == 0, "plus aucune boutique en panne")
	check(STORE[ada.UserId].NightsSurvived == nil, "rien de gagné")
	ada = rejoin(ada)
	check(not isBroken(ada) and lock(ada), "revenue la même nuit : son alarme marche, la nuit est finie pour elle")
	dawnNow()
	check(STORE[ada.UserId].NightsSurvived == nil and said(bob, from) == "", "à l'aube : rien, ni gagnée ni perdue, aucune annonce")
	local dan = join("Dan", profile("Dan"))
	for _, player in { bob, cyd, dan } do
		IN_TUTO[player] = true
	end
	idle(5)
	nightNow()
	check(broken() == "", "la nuit d'après : partir et revenir n'efface pas « choisie hier »")
	dawnNow()

	section("plus que 2 joueurs à l'aube")
	leave(dan)
	idle(5)
	nightNow()
	check(broken() == "Ada", "(3 joueurs : Ada)")
	leave(cyd)
	advance(0.5)
	check(isBroken(ada), "(elle tient, à 2)")
	from = mark()
	dawnNow()
	check(STORE[ada.UserId].NightsSurvived == nil and not isBroken(ada), "la nuit ne compte pas")
	check(told(ada, "Not enough players at dawn: this night doesn't count.", from) == 1 and said(bob, from) == "", "elle sait pourquoi, sans annonce")
elseif SCENARIO == "prive" or SCENARIO == "fermee" then
	section(if SCENARIO == "prive" then "serveur privé payant" else "rue fermée la nuit")
	local ada = join("Ada", profile("Ada", { NightsSurvived = 1, Title = "NightSurvivor" }))
	local bob = join("Bob", profile("Bob"))
	join("Cyd", profile("Cyd"))
	check(not Quest.IsActive(), "inactif")
	idle(478)
	check(lock(bob), "(verrou gratuit)")
	idle(6)
	check(phase() == "Night" and brokenPlots() == 0, "la nuit : aucune alarme en panne")
	check(lockLeft(bob) > 0 or lock(bob), "le verrou marche")
	idle(245)
	check(phase() == "Day" and STORE[ada.UserId].NightsSurvived == 1 and STORE[bob.UserId].NightsSurvived == nil, "rien ne compte")
	check(owns(ada, "NightSurvivor") and ada:GetAttribute("PlayerTitle") == "NightSurvivor", "un titre déjà gagné reste")
	local ok = Quest.Test(ada, "break")
	check(ok == false and brokenPlots() == 0, "l'essai est refusé")
elseif SCENARIO == "forcee" then
	section("sur la PROD (Studio ouvert dessus) : nuit lancée par SkipTo")
	local ada = join("Ada", profile("Ada"))
	local bob = join("Bob", profile("Bob"))
	join("Cyd", profile("Cyd"))
	check(Quest.IsActive() and not Shield.TestAllowed(), "(actif, place d'essai : non)")
	idle(10)
	nightNow()
	check(broken() == "Ada", "(Ada)")
	idle(241)
	check(phase() == "Day" and STORE[ada.UserId].NightsSurvived == nil, "nuit lancée à la main, finie toute seule : ne compte pas")
	check(told(ada, "This night was cut short: it doesn't count.") == 1, "elle le sait")
	section("nuit naturelle")
	idle(480)
	check(phase() == "Night" and broken() == "Bob", "(Bob)")
	idle(241)
	check(STORE[bob.UserId].NightsSurvived == 1, "compte")
	section("nuit naturelle écourtée")
	idle(480)
	check(phase() == "Night" and broken() == "Cyd", `(Cyd ; trouvé « {broken()} »)`)
	idle(30)
	dawnNow()
	check(told(Players:GetPlayers()[3], "This night was cut short: it doesn't count.") == 1 and brokenPlots() == 0, "ne compte pas")
elseif SCENARIO == "livre" then
	section("l'aura du 2e palier est livrée : elle arrive seule à qui l'a déjà méritée")
	local before = profile("Ada", { NightsSurvived = 2 })
	local keys = {}
	for key in before do
		keys[key] = true
	end
	local ada = join("Ada", before)
	local bob = join("Bob", profile("Bob", { NightsSurvived = 1 }))
	local cyd = join("Cyd", profile("Cyd", { NightsSurvived = 7.9 }))
	local has = NIGHT_QUESTS.Has
	check(has(ada:GetAttribute("NightsSurvived"), "Aura") == true, "Ada, 2 nuits avant la livraison : l'aura est à elle")
	check(has(bob:GetAttribute("NightsSurvived"), "Aura") == false, "Bob, 1 nuit : pas encore")
	check(owns(ada, "NightSurvivor") and owns(bob, "NightSurvivor"), "le titre aux deux")
	check(cyd:GetAttribute("NightsSurvived") == 7 and has(7, "Weapon") == false and has(7, "Shop") == false and has(7, "Item") == false, "paliers pas livrés : rien, même à 7 nuits")
	check(has(nil, "Title") == false and has(0, "Title") == false and has(1, "Title") == true, "titre : dès une nuit")
	local added = ""
	for key in STORE[ada.UserId] do
		added ..= if keys[key] then "" else key .. " "
	end
	check(added == "Reserve ", `rien d'écrit dans le profil pour une récompense (Reserve : DisplayService ; trouvé « {added}»)`)
	idle(5)
	IN_TUTO[ada], IN_TUTO[cyd] = true, true
	nightNow()
	check(broken() == "Bob", "(Bob)")
	local from = mark()
	dawnNow()
	check(said(bob, from) == "YOU SURVIVED THE NIGHT! | BAT WINGS unlocked!" and has(bob:GetAttribute("NightsSurvived"), "Aura") == true, `Bob gagne sa 2e nuit : l'aura (trouvé « {said(bob, from)} »)`)
elseif SCENARIO == "essai" then
	section("Test : une nuit de panne tout de suite, seul, au DEV")
	local ada = join("Ada", profile("Ada"))
	idle(5)
	check(select(1, Quest.Test(ada, "dawn")) == false and select(1, Quest.Test(ada, "autre")) == false, "« dawn » le jour, action inconnue : refusés")
	check(lock(ada), "(verrou gratuit)")
	local ok, message = Quest.Test(ada, "break")
	check(ok == true and phase() == "Night" and isBroken(ada), `la nuit tombe, sa boutique est en panne (« {message} »)`)
	check(lockLeft(ada) == 0 and not lock(ada), "verrou arrêté, refusé")
	check(select(1, Quest.Test(ada, "dawn")) == true, "(aube maintenant)")
	advance(0.3)
	check(phase() == "Day" and STORE[ada.UserId].NightsSurvived == 1 and ada:GetAttribute("PlayerTitle") == "NightSurvivor", "la vraie fin : une nuit gagnée, même seul")
	section("en pleine nuit, juste après sa dernière panne, avec un verrou payé")
	nightNow()
	check(brokenPlots() == 0, "(seul : aucune panne naturelle)")
	SkillTree.LockFor(ada, 600)
	check(select(1, Quest.Test(ada, "break")) == true and isBroken(ada) and lockLeft(ada) > 590, "en panne sans aucune règle de choix ; le verrou payé garde son effet")
elseif SCENARIO == "essaiprod" or SCENARIO == "prod" then
	section(if SCENARIO == "prod" then "valeurs du dépôt, serveur de la PROD" else "Studio ouvert sur la place PROD : Test refusé")
	local ada = join("Ada", profile("Ada", { NightsSurvived = 1, Title = "NightSurvivor" }))
	join("Bob", profile("Bob"))
	join("Cyd", profile("Cyd"))
	idle(5)
	check(select(1, Quest.Test(ada, "break")) == false and phase() == "Day" and brokenPlots() == 0, "Test : refusé, rien ne change")
	if SCENARIO == "prod" then
		check(not Quest.IsActive() and Night.SkipTo("Night") == false and phase() == "Day", "coupé en PROD ; SkipTo refusé hors de Studio et du DEV")
		check(TITLE_LIST.ById.NightSurvivor == nil and ada:GetAttribute("PlayerTitle") == nil and STORE[ada.UserId].Title == "NightSurvivor", "titre hors de la liste, choix gardé dans le profil")
		check(ada:GetAttribute("NightsSurvived") == nil, "aucun attribut")
	end
elseif SCENARIO == "off" then
	section("coupé : la nuit d'aujourd'hui, verrou compris")
	check(Night.SkipTo("Night") == false and phase() == "Day", "SkipTo refusé au DEV, comme avant")
	local ada = join("Ada", profile("Ada", { NightsSurvived = 1, Title = "NightSurvivor" }))
	local bob = join("Bob", profile("Bob"))
	join("Cyd", profile("Cyd"))
	check(not Quest.IsActive() and ada:GetAttribute("NightsSurvived") == nil, "rien de posé")
	check(TITLE_LIST.ById.NightSurvivor == nil and ada:GetAttribute("PlayerTitle") == nil, "pas de titre")
	idle(470)
	check(lock(ada), "(verrou gratuit avant la nuit)")
	local fullUntil = plotOf(ada):GetAttribute("LockedUntil")
	local from, saves = mark(), #DataService.saves
	idle(12)
	check(phase() == "Night" and #RESETS == 1, "(la nuit tombe, magasins remis à neuf)")
	check(plotOf(ada):GetAttribute("LockedUntil") == fullUntil, "le verrou qui court passe la tombée de la nuit")
	idle(60)
	check(lock(ada) and lock(bob), "la nuit, le verrou se relance")
	idle(200)
	check(phase() == "Day" and #RESETS == 2 and brokenPlots() == 0, "(l'aube)")
	check(said(ada, from) == "" and said(bob, from) == "", "aucune annonce")
	check(#DataService.saves == saves and STORE[ada.UserId].NightsSurvived == 1 and STORE[bob.UserId].NightsSurvived == nil and STORE[ada.UserId].Title == "NightSurvivor", "aucune écriture de profil")
elseif SCENARIO == "client" or SCENARIO == "autres" or SCENARIO == "panneau" then
	-- Un joueur local par passe (des contrôleurs le lisent au chargement) : Bob, propriétaire en panne ; Ada, une autre joueuse ;
	-- Max, propriétaire, pour l'état de son verrou.
	local ada = join("Ada", profile("Ada", { NightsSurvived = 2 }))
	local bob = join("Bob", profile("Bob", { BaseShieldTrial = true }))
	local cyd = join("Max", profile("Max"))
	-- La panne de `player` seul : les autres sont dans le tuto au moment du choix.
	local function breakOnly(player)
		for _, other in Players:GetPlayers() do
			IN_TUTO[other] = if other ~= player then true else nil
		end
		assert(Quest.Test(player, "break"))
		table.clear(IN_TUTO)
	end
	local me = if SCENARIO == "client" then bob elseif SCENARIO == "autres" then ada else cyd
	CLIENT_PLAYER, Players.LocalPlayer = me, me
	local gui = me:FindFirstChild("PlayerGui")
	local Client = clientModule("NightQuestController")
	local Marker = requireModule(CONTROLLERS:FindFirstChild("NightQuest"):FindFirstChild("Marker"), "client")
	-- Le contrôleur passe toutes les 0,25 s, comme dans Start.
	local function play(seconds)
		for _ = 1, math.round(seconds / 0.25) do
			Client.Refresh()
			advance(0.25, 1 / 30)
		end
	end
	idle(5)
	section("sans aucun élément de Clément : rien ne manque, rien ne plante")
	play(0.5)
	nightNow()
	check(broken() == "Ada", "(Ada)")
	local ok = pcall(play, 1)
	check(ok and #gui:GetChildren() == 0, "ni erreur, ni écran construit par le code")
	dawnNow()
	play(1)

	-- Écrans de Clément, aux noms de sa note ; tout éteint.
	local function piece(class, name, parent, props)
		local all = { Name = name, Visible = false, BackgroundTransparency = 1 }
		if class == "TextLabel" then
			all.Text, all.TextTransparency, all.TextStrokeTransparency = "?", 0, 1
		elseif class == "ImageLabel" then
			all.ImageTransparency, all.ImageColor3 = 0, Color3.new(1, 1, 1)
		end
		for key, value in props or {} do
			all[key] = value
		end
		return make(class, all, parent)
	end
	local function text(name, parent)
		piece("TextLabel", name, parent, { Visible = true })
		piece("TextLabel", name .. "Shadow", parent, { Visible = true })
	end
	local WORDS = { "TITLE", "AURA", "WEAPON", "SHOP", "ITEM" }
	local function content(parent, texts, extra)
		local pop = piece("Frame", "Pop", parent, { Visible = true })
		make("UIScale", { Name = "PopScale", Scale = 1 }, pop)
		local tilt = piece("Frame", "Tilt", pop, { Visible = true })
		for _, name in texts do
			text(name, tilt)
		end
		if extra.Reward then
			local reward = piece("Frame", "Reward", tilt, { Visible = true })
			for index, word in WORDS do
				piece("ImageLabel", `Night_{index}`, reward):SetAttribute("RewardWord", word)
			end
		end
		if extra.Nights then
			local nights = piece("Frame", "Nights", tilt, { Visible = true })
			for index = 1, 5 do
				piece("Frame", "Won", piece("Frame", `Cell_{index}`, nights, { Visible = true }))
			end
		end
	end
	local function screens(parent)
		local bands = make("ScreenGui", { Name = "UI_AlarmBands", Enabled = false }, parent)
		for name, spec in {
			Broken = { 2.6, { "TitleTop", "TitleBottom", "Goal", "RewardText" }, { Reward = true } },
			DawnWon = { 2.4, { "TitleTop", "TitleBottom", "NightText" }, { Reward = true, Nights = true } },
			DawnLost = { 2, { "TitleTop", "TitleBottom", "KeepText", "KeepCount" }, { Nights = true } },
		} do
			local moment = piece("Frame", name, bands)
			moment:SetAttribute("Seconds", spec[1])
			content(piece("Frame", "Stage", moment, { Visible = true }), spec[2], spec[3])
		end
		local top = make("ScreenGui", { Name = "UI_AlarmTop", Enabled = false }, parent)
		content(piece("Frame", "Reminder", top, { Position = UDim2.new(0.5, 0, 0, 5) }), { "DawnText", "DawnTimer", "GoalTop", "GoalBottom" }, { Reward = true })
		content(piece("Frame", "Announce", top, { Position = UDim2.new(0.5, 0, 0, 5) }), { "OwnerLabel", "BrokenText" }, {})
		local marker = piece("Frame", "Marker", top, { AbsoluteSize = Vector2.new(180, 90), Position = UDim2.new(0, 0, 0, 0) })
		text("OwnerLabel", marker)
		text("DistanceLabel", marker)
		piece("ImageLabel", "ArrowSide", marker, { Position = UDim2.new(0.9, 4, 0.5, 0), Rotation = 0 })
		return bands, top
	end
	local function part(root, path)
		local current = root
		for name in string.gmatch(path, "[^/]+") do
			current = current and current:FindFirstChild(name, true)
		end
		return current
	end
	local function reads(root, name)
		local a, b = part(root, name), part(root, name .. "Shadow")
		return if a and b and a.Text == b.Text then a.Text else `{a and a.Text} / {b and b.Text}`
	end
	local function rewards(root)
		local list = {}
		for index = 1, 5 do
			if part(root, `Reward/Night_{index}`).Visible then
				table.insert(list, index)
			end
		end
		return table.concat(list, " ")
	end
	local function cells(root)
		local count = 0
		for index = 1, 5 do
			count += if part(root, `Nights/Cell_{index}/Won`).Visible then 1 else 0
		end
		return count
	end
	CAMERA.ViewportSize = Vector2.new(800, 360)
	VIEW = Vector3.new(400, 120, 30) -- où la boutique tombe à l'écran
	Methods.WorldToViewportPoint = function()
		return VIEW, true
	end

	if SCENARIO == "client" then
	section("le serveur ne double pas les écrans posés")
	screens(StarterGui)
	local from = mark()
	idle(5)
	nightNow()
	check(broken() == "Bob", "(Bob)")
	check(said(bob, from) == "" and said(ada, from) == "", `écrans posés : aucune annonce ordinaire (trouvé « {said(bob, from)} », « {said(ada, from)} »)`)
	from = mark()
	dawnNow()
	check(said(bob, from) == "" and said(ada, from) == "Bob survived the night! | Broken alarm, nothing lost", "à l'aube : son écran pour lui, l'annonce ordinaire pour les autres")

	play(1) -- le client a vu cette nuit, sans écran chez lui
	section("le propriétaire : bandeau, rappel, puis l'aube")
	local hud = make("ScreenGui", { Name = "UI_HUD", Enabled = true }, gui)
	local clock = piece("TextLabel", "NightCountdown", hud, { Visible = true })
	local bands, top = screens(gui)
	play(0.5)
	check(bands.Enabled == false and top.Enabled == false, "le jour : rien, même avec le verdict de la nuit d'avant")
	breakOnly(bob)
	play(1)
	local band = part(bands, "Broken")
	check(bands.Enabled and band.Visible and reads(band, "RewardText") == "" and rewards(band) == "", `bandeau de la panne ; 2e nuit : l'aura n'est pas livrée, rien n'est promis (trouvé « {reads(band, "RewardText")} », images « {rewards(band)} »)`)
	check(part(top, "Reminder").Visible == false, "le rappel attend la fin du bandeau")
	play(3)
	local reminder = part(top, "Reminder")
	check(bands.Enabled == false and band.Visible == false and part(band, "TitleTop").TextTransparency == 0, "bandeau sorti après 2,6 s et son fondu, transparences rendues")
	check(top.Enabled and reminder.Visible and reads(reminder, "DawnTimer") == "3:57", `rappel (trouvé « {reads(reminder, "DawnTimer")} »)`)
	check(clock.Visible == false, "« Dawn in » du HUD caché : le rappel le remplace")
	check(part(top, "Marker").Visible == false and #top:GetChildren() == 3, "aucun repère vers sa propre boutique")
	bob:SetAttribute("RevealProtected", true)
	play(0.5)
	check(top.Enabled == false and clock.Visible == true, "pendant une ouverture : caché")
	bob:SetAttribute("RevealProtected", nil)
	bob:SetAttribute("NightQuest", "Void")
	play(0.5)
	check(top.Enabled == false and clock.Visible == true and bands.Enabled == false, "objets rangés, la nuit ne compte plus : rappel retiré")
	bob:SetAttribute("NightQuest", "Holding")
	play(4) -- le bandeau repart avec cet état remis à la main
	part(reminder, "Pop/PopScale").Scale = 0.5
	play(0.5)
	check(top.Enabled and reminder.Visible and part(reminder, "Pop/PopScale").Scale == 0.5, "il revient sans rejouer son entrée")
	dawnNow()
	play(1)
	local wonBand = part(bands, "DawnWon")
	check(bands.Enabled and wonBand.Visible and reads(wonBand, "NightText") == "NIGHT 2 OF 5" and cells(wonBand) == 2, `aube tenue (trouvé « {reads(wonBand, "NightText")} », {cells(wonBand)} cases)`)
	check(top.Enabled == false and clock.Visible == true, "rappel éteint, « Night in » rendu")
	play(4)
	check(bands.Enabled == false, "puis plus rien")

	section("volé, pas repris")
	STORE[bob.UserId].NightsSurvived = nil
	bob:SetAttribute("NightsSurvived", 0)
	breakOnly(bob)
	play(5)
	check(take(ada, bob, 1), "(Ada vole Bob)")
	runHome(ada, plotOf(bob))
	dawnNow()
	play(1)
	local lostBand = part(bands, "DawnLost")
	check(lostBand.Visible and part(lostBand, "KeepText").Visible == false and part(lostBand, "KeepCountShadow").Visible == false and part(lostBand, "Nights").Visible == false, "sans nuit gagnée : ni « YOU KEEP », ni cases")
	play(4)
	STORE[bob.UserId].NightsSurvived = 2
	breakOnly(bob)
	play(5)
	check(take(ada, bob, 2), "(Ada vole encore Bob)")
	runHome(ada, plotOf(bob))
	bob:SetAttribute("NightsSurvived", 2)
	dawnNow()
	play(1)
	check(lostBand.Visible and part(lostBand, "KeepText").Visible and reads(lostBand, "KeepCount") == "2 OF 5" and cells(lostBand) == 2, `deux nuits gardées (trouvé « {reads(lostBand, "KeepCount")} »)`)
	play(4)

	elseif SCENARIO == "autres" then
	section("les autres : l'annonce, puis le repère")
	local bands, top = screens(gui)
	local row = make("ScreenGui", { Name = "UI_EventTop", Enabled = true }, gui)
	play(0.5)
	breakOnly(cyd)
	play(0.75)
	local band2 = part(top, "Announce")
	check(top.Enabled and band2.Visible and reads(band2, "OwnerLabel") == "MAX'S", `annonce (trouvé « {reads(band2, "OwnerLabel")} »)`)
	check(row.Enabled == false, "la rangée des événements lui laisse la place")
	check(part(bands, "Broken").Visible == false, "pas de bandeau du propriétaire")
	play(3.5)
	check(band2.Visible == false and row.Enabled == true, "sortie, rangée rendue")
	local copy = part(top, `Marker_{cyd.UserId}`)
	check(copy ~= nil and copy.Visible and reads(copy, "OwnerLabel") == "MAX" and string.match(reads(copy, "DistanceLabel"), "^%d+ m$") ~= nil, `repère (trouvé « {copy and reads(copy, "DistanceLabel")} »)`)
	check(copy.Position.X.Offset == 400 and copy.Position.Y.Offset == 120 and part(copy, "ArrowSide").Visible == false, "au-dessus de la porte, sans flèche")
	VIEW = Vector3.new(-300, 100, -5) -- derrière la caméra
	CAMERA.CFrame = CFrame.lookAt(Vector3.new(0, 10, 0), Vector3.new(0, 10, 0) - (cyd:GetAttribute("NightQuestSpot") - Vector3.new(0, 10, 0)))
	play(0.25)
	local x = copy.Position.X.Offset
	check((x == 98 or x == 702) and part(copy, "ArrowSide").Visible and part(copy, "ArrowSide").Rotation == (if x == 98 then 180 else 0), `hors champ : à 98 px du bord, flèche du bon côté (trouvé {x})`)
	local px, _, side = Marker.Place(Vector3.new(900, 50, 10), Vector2.new(800, 360), -1)
	check(px == 98 and side == -1, "à gauche : 98 px")
	px, _, side = Marker.Place(Vector3.new(900, 50, 10), Vector2.new(800, 360), 1)
	check(px == 702 and side == 1, "à droite : 702 px sur 800")
	px = Marker.Place(Vector3.new(20, 5, 10), Vector2.new(800, 360), 1)
	check(px == 98, "près du bord : jamais à moins de 98 px")
	moveTo(ada, refsOfShop(plotOf(cyd)).center)
	play(0.25)
	check(copy.Visible == false, "dans la boutique : caché")
	moveTo(ada, HUB_CENTER)
	ada:SetAttribute("TutorialStep", 3)
	play(0.5)
	check(top.Enabled == false and part(top, `Marker_{cyd.UserId}`) == nil, "jamais pendant le tuto")
	ada:SetAttribute("TutorialStep", nil)
	play(0.5)
	check(top.Enabled and part(top, "Announce").Visible == false, "le repère revient, l'annonce ne se rejoue pas")

	section("gyrophares et ouvriers, posés en pleine nuit")
	local plot = plotOf(cyd)
	local floor = plot:FindFirstChild("PlotFloor")
	make("Attachment", { Name = "AlarmLight_01" }, floor).CFrame = CFrame.new(3, 10, 0)
	make("Attachment", { Name = "AlarmLight_02" }, floor).CFrame = CFrame.new(-3, 10, 0)
	make("Attachment", { Name = "RepairWorker_01" }, floor)
	make("Attachment", { Name = "RepairWorker_02" }, floor)
	make("Attachment", { Name = "AlarmLight_01" }, plotOf(bob):FindFirstChild("PlotFloor"))
	local function model(name)
		local source = make("Model", { Name = name }, ASSETS)
		source.PrimaryPart = make("Part", { Name = "Base", CanCollide = true, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(0, 0, 0) }, source)
		return source
	end
	model("ENV_Night_AlarmLight")
	local worker = model("ENV_Night_RepairWorker_01")
	make("Animator", { Name = "Animator" }, make("Humanoid", { Name = "Humanoid" }, worker))
	make("Animation", { Name = "Repair" }, make("Folder", { Name = "Animations" }, worker))
	make("Script", { Name = "Oubli" }, worker)
	local function copies(name)
		local list = {}
		for _, child in Workspace:GetChildren() do
			if child.Name == name then
				table.insert(list, child)
			end
		end
		return list
	end
	play(4)
	local lights, workers = copies("ENV_Night_AlarmLight"), copies("ENV_Night_RepairWorker_01")
	check(#lights == 2 and #workers == 1, `deux gyrophares et un ouvrier, sur la seule boutique en panne, une fois chacun (trouvé {#lights} et {#workers})`)
	check(lights[1] and lights[1].PrimaryPart.CanCollide == false and lights[1].PrimaryPart.Anchored == true, "sans collision, ancrés")
	check(workers[1] and workers[1]:FindFirstChild("Oubli") == nil and ANIM_LOG[#ANIM_LOG] and ANIM_LOG[#ANIM_LOG].name == "Repair", "script oublié retiré, animation jouée")

	section("l'aube : tout s'éteint")
	dawnNow()
	play(4)
	check(top.Enabled == false and part(top, `Marker_{cyd.UserId}`) == nil, "repère retiré")
	check(#copies("ENV_Night_AlarmLight") == 0 and #copies("ENV_Night_RepairWorker_01") == 0, "gyrophares et ouvrier retirés")
	else
	section("le verrou, sans le panneau de Clément")
	local plot = plotOf(cyd)
	for _, player in { ada, cyd } do -- bouton de la porte (contrat PlayerPlot), absent des boutiques d'a32
		make("Part", { Name = "ShutterButton", Anchored = true, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(0, 5, 0) }, plotOf(player):FindFirstChild("PlotDoor"))
	end
	breakOnly(cyd)
	FLOOR_BUTTON.Parent = plot -- le bouton au sol de cette boutique
	FLOOR_BUTTON.Color, FLOOR_BUTTON.Material = Color3.new(1, 0, 0), "Néon"
	local timer = make("BillboardGui", { Name = "Timer" }, FLOOR_BUTTON)
	local timerLabel = piece("TextLabel", "Label", timer, { Visible = true, Text = "LOCK" })
	taskLib.spawn(clientModule("ShopLockController").Start)
	advance(4)
	local prompt = plot:FindFirstChild("LockPrompt", true)
	check(prompt ~= nil and prompt.Enabled == false, "invite de la propriétaire coupée")
	check(string.match(timerLabel.Text, "^Broken %d:%d%d$") ~= nil, `repli : le temps avant l'aube (trouvé « {timerLabel.Text} »)`)
	check(FLOOR_BUTTON.Color.R < 0.5, "dalle éteinte")
	local label = gui:FindFirstChild("ShopLockLabel")
	check(label ~= nil and label.Enabled == false, "étiquette « LOCK » cachée")

	section("puis avec LockButton.OutOfOrder et BB_OutOfOrder")
	local function outOfOrder(name, parent)
		local board = make("BillboardGui", { Name = name, Enabled = false }, parent)
		piece("ImageLabel", "Siren", piece("Frame", "Panel", board, { Visible = true }), { Visible = true })
		return board
	end
	local panel = outOfOrder("OutOfOrder", FLOOR_BUTTON)
	outOfOrder("BB_OutOfOrder", ASSETS)
	advance(0.5)
	check(panel.Enabled and timer.Enabled == false, "dalle : le panneau à la place du Timer")
	local function doors() -- boutiques dont la porte porte le panneau
		local list = {}
		for _, child in gui:GetChildren() do
			if child.Name == "BB_OutOfOrder" and child.Enabled then
				list[child.Adornee] = true
			end
		end
		return list
	end
	local mine, theirs = plot:FindFirstChild("ShutterButton", true), plotOf(ada):FindFirstChild("ShutterButton", true)
	check(doors()[mine] == true and #gui:GetChildren() == 2, "porte : une copie du modèle, sur son bouton")
	local seen = {}
	for _ = 1, 8 do
		advance(0.5)
		seen[tostring(part(panel, "Siren").ImageColor3.R)] = true
	end
	check(seen["1"] and next(seen, next(seen)) ~= nil, "la sirène clignote")
	SkillTree.LockFor(cyd, 100)
	advance(0.5)
	check(panel.Enabled == false and timer.Enabled and timerLabel.Text == "Locked 100s" and prompt.Enabled and label.Enabled and FLOOR_BUTTON.Color.R == 1 and next(doors()) == nil, `un verrou acheté passe devant (trouvé « {timerLabel.Text} »)`)
	plot:SetAttribute("LockedUntil", nil)
	plotOf(ada):SetAttribute(ALARM, true) -- une deuxième boutique en panne, vue par Max
	advance(0.5)
	check(doors()[mine] == true and doors()[theirs] == true, "le panneau se voit aussi sur la porte d'un autre")
	plotOf(ada):SetAttribute(ALARM, nil)
	advance(0.5)
	check(doors()[theirs] == nil and doors()[mine] == true, "et s'en va avec sa panne")

	section("l'aube : le verrou comme avant")
	dawnNow()
	advance(1)
	check(panel.Enabled == false and timer.Enabled and timerLabel.Text == "LOCK" and next(doors()) == nil and part(panel, "Siren").ImageColor3.R == 1 and label.Enabled and prompt.Enabled and FLOOR_BUTTON.Color.R == 1 and FLOOR_BUTTON.Material == "Néon", "verrou comme avant")
	end
end

section("sortie")
check(not logHas("tick :", "WARN") and not logHas("mal formé", "WARN") and not logHas("Init :", "WARN"), "aucune erreur dans les services")
summary(`scénario {SCENARIO}`)

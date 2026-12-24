--!nocheck
-- Banc quetesnuit : scénarios (run.sh). Attendus écrits à la main : jour de 480 s, nuit de 240 s, 3 joueurs au moins, deux alarmes
-- dès 5, absent à 120 s, débutant sous 600 s (colis) et sous 900 s (boutique), textes exacts.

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
	return STORE[player.UserId].NightsWon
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
local HOLDING, LOST = "Holding", "Lost"

if SCENARIO == "nuits" then
	section("première nuit, au rythme du vrai cycle : tenue")
	local ada = join("Ada", profile("Ada"))
	local bob = join("Bob", profile("Bob", { Title = "OG", TitleOG = true }))
	local cyd = join("Cyd", profile("Cyd", { NightsWon = 1, Title = "" }))
	check(Quest.IsActive() and Workspace:GetAttribute("NightQuests") == true, "actif au DEV avec les valeurs du dépôt")
	check(cyd:GetAttribute("NightsWon") == 1 and ada:GetAttribute("NightsWon") == 0, "nuits gagnées lues à l'arrivée")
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
	check(said(ada, from) == "YOUR ALARM IS BROKEN! | No lock! Hold until dawn without being robbed", `annonce à la propriétaire (trouvé « {said(ada, from)} »)`)
	check(said(bob, from) == "Ada's alarm is BROKEN! | No shop lock until dawn" and said(cyd, from) == said(bob, from), `annonce à chacun (trouvé « {said(bob, from)} »)`)
	idle(230)
	check(phase() == "Night" and broken() == "Ada" and won(ada) == nil, "10 s avant l'aube : toujours en panne, rien de gagné")
	local saves = #DataService.saves
	from = mark()
	idle(12)
	check(phase() == "Day" and brokenPlots() == 0 and ada:GetAttribute("NightQuest") == nil, "l'aube : l'alarme est réparée")
	check(won(ada) == 1 and ada:GetAttribute("NightsWon") == 1, `une nuit gagnée (trouvé {won(ada)})`)
	check(owns(ada, "NightSurvivor") and ada:GetAttribute("PlayerTitle") == "NightSurvivor", "titre reçu et montré tout de suite")
	check(TITLE_LIST.ById.NightSurvivor.Label == "NIGHT SURVIVOR", "son texte : NIGHT SURVIVOR")
	check(said(ada, from) == "YOU HELD THE NIGHT! | NIGHT SURVIVOR unlocked!", `annonce du palier (trouvé « {said(ada, from)} »)`)
	check(said(bob, from) == "Ada held the night! | Broken alarm, nothing stolen", `annonce à chacun (trouvé « {said(bob, from)} »)`)
	local snapshot = nil
	for index = saves + 1, #DataService.saves do
		local save = DataService.saves[index]
		snapshot = if save.player == ada then save.snapshot else snapshot
	end
	check(snapshot ~= nil and snapshot.NightsWon == 1 and snapshot.Title == "NightSurvivor", "sauvegarde demandée à l'aube, nuit et titre dedans")
	check(won(bob) == nil and won(cyd) == 1, "les autres n'ont rien gagné")

	section("deuxième nuit : une autre, jamais deux nuits de suite")
	wait("Night")
	from = mark()
	check(broken() == "Bob", `Bob, qui attend depuis plus longtemps que Cyd (trouvé « {broken()} »)`)
	wait("Day")
	check(won(bob) == 1 and owns(bob, "NightSurvivor") and bob:GetAttribute("PlayerTitle") == "OG", "Bob gagne ; son titre choisi reste montré")

	section("partir et revenir")
	leave(ada)
	check(STORE[ada.UserId].NightsWon == 1, "profil écrit au départ : une nuit")
	idle(30)
	ada = rejoin(ada)
	check(ada:GetAttribute("NightsWon") == 1 and owns(ada, "NightSurvivor") and ada:GetAttribute("PlayerTitle") == "NightSurvivor", "revenue : nuit, titre et choix gardés")

	section("troisième nuit : un vol, puis quatrième : un vol repris")
	wait("Night")
	check(broken() == "Cyd", `Cyd (trouvé « {broken()} »)`)
	from = mark()
	check(take(bob, cyd, 1), "(Bob prend le soda)")
	runHome(bob, plotOf(cyd))
	check(STORE[cyd.UserId].Items["Cyd-1"] == nil, "(objet perdu)")
	check(said(cyd, from) == "NIGHT LOST! | A thief got away with your item", `dit à elle seule (trouvé « {said(cyd, from)} »)`)
	check(not string.find(said(ada, from), "NIGHT LOST", 1, true) and not string.find(said(bob, from), "NIGHT LOST", 1, true), "les autres ne l'entendent pas")
	from = mark()
	wait("Day")
	check(won(cyd) == 1 and said(cyd, from) == "", "à l'aube : rien de plus, ses nuits d'avant restent")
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
	check(said(ada, from) == "YOU HELD THE NIGHT! | Nights won: 2", `palier pas livré : seulement le compte (trouvé « {said(ada, from)} »)`)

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
	local held = select(2, string.gsub(said(dan, from), "held the night!", ""))
	check(held + (if string.find(said(dan, from), "YOU HELD", 1, true) then 1 else 0) == 2, `deux nuits gagnées à l'aube (trouvé « {said(dan, from)} »)`)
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

	section("à l'aube, tout remarche")
	check(isBroken(ada), "(toujours en panne)")
	dawnNow()
	check(not isBroken(ada) and plot:GetAttribute(ALARM) == nil, "attribut retiré")
	idle(10) -- fin de la recharge du verrou arrêté
	check(lock(ada) and lockLeft(ada) > 20, "le verrou gratuit marche de nouveau")
elseif SCENARIO == "vols" then
	local ada = join("Ada", profile("Ada", { BaseShieldTrial = true })) -- bouclier offert au premier vol subi : déjà eu
	local bob = join("Bob", profile("Bob"))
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
		if data.Items["Ada-1"] == nil then
			for _, player in { bob, cyd } do
				STORE[player.UserId].Items["Ada-1"] = nil
			end
			addItem(data, "Ada-1", COMMONS[1])
			DisplayService.PlaceItem(ada, "Ada-1", 1)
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

	section("pris et mis en sûreté pendant la nuit")
	adaNight()
	check(take(bob, ada, 1), "(prise)")
	check(ada:GetAttribute("NightQuest") == HOLDING, "tant qu'il court, rien n'est perdu")
	runHome(bob, plot)
	check(STORE[bob.UserId].Items["Ada-1"] ~= nil and ada:GetAttribute("NightQuest") == LOST, "déposé chez lui : perdue")
	check(isBroken(ada) and not lock(ada), "l'alarme reste en panne jusqu'à l'aube")
	verdict("vol réussi", false)

	section("repris en chemin par la batte de la propriétaire")
	adaNight()
	check(take(bob, ada, 1), "(prise)")
	CarryService.Fail(bob, "Bat")
	advance(0.3)
	check(ada:GetAttribute("NightQuest") == HOLDING, "revenu sur son présentoir")
	verdict("objet repris", true)

	section("repris, puis repris de nouveau et déposé")
	adaNight()
	take(bob, ada, 1)
	CarryService.Fail(bob, "Bat")
	advance(0.3)
	check(take(cyd, ada, 1), "(deuxième prise)")
	runHome(cyd, plot)
	verdict("deuxième vol réussi", false)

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
	check(ada:GetAttribute("NightQuest") == HOLDING, "au sol, puis ramassé : pas encore perdue")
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
	verdict("vol en cours à l'aube", true)

	section("objet au sol, sous antivol")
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
	check(take(cyd, bob, 1), "(Cyd vole Bob)")
	runHome(cyd, plotOf(bob))
	check(STORE[bob.UserId].Items["Bob-1"] == nil, "(déposé)")
	verdict("vol chez Bob", true)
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
	check(STORE[ada.UserId].NightsWon == nil, "rien de gagné")
	ada = rejoin(ada)
	check(not isBroken(ada) and lock(ada), "revenue la même nuit : son alarme marche, la nuit est finie pour elle")
	dawnNow()
	check(STORE[ada.UserId].NightsWon == nil and said(bob, from) == "", "à l'aube : rien, ni gagnée ni perdue, aucune annonce")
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
	check(STORE[ada.UserId].NightsWon == nil and not isBroken(ada), "la nuit ne compte pas")
	check(told(ada, "Not enough players at dawn: this night doesn't count.", from) == 1 and said(bob, from) == "", "elle sait pourquoi, sans annonce")
elseif SCENARIO == "prive" or SCENARIO == "fermee" then
	section(if SCENARIO == "prive" then "serveur privé payant" else "rue fermée la nuit")
	local ada = join("Ada", profile("Ada", { NightsWon = 1, Title = "NightSurvivor" }))
	local bob = join("Bob", profile("Bob"))
	join("Cyd", profile("Cyd"))
	check(not Quest.IsActive() and Workspace:GetAttribute("NightQuests") == nil, "inactif, et le client le sait")
	idle(478)
	check(lock(bob), "(verrou gratuit)")
	idle(6)
	check(phase() == "Night" and brokenPlots() == 0, "la nuit : aucune alarme en panne")
	check(lockLeft(bob) > 0 or lock(bob), "le verrou marche")
	idle(245)
	check(phase() == "Day" and STORE[ada.UserId].NightsWon == 1 and STORE[bob.UserId].NightsWon == nil, "rien ne compte")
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
	check(phase() == "Day" and STORE[ada.UserId].NightsWon == nil, "nuit lancée à la main, finie toute seule : ne compte pas")
	check(told(ada, "This night was cut short: it doesn't count.") == 1, "elle le sait")
	section("nuit naturelle")
	idle(480)
	check(phase() == "Night" and broken() == "Bob", "(Bob)")
	idle(241)
	check(STORE[bob.UserId].NightsWon == 1, "compte")
	section("nuit naturelle écourtée")
	idle(480)
	check(phase() == "Night" and broken() == "Cyd", `(Cyd ; trouvé « {broken()} »)`)
	idle(30)
	dawnNow()
	check(told(Players:GetPlayers()[3], "This night was cut short: it doesn't count.") == 1 and brokenPlots() == 0, "ne compte pas")
elseif SCENARIO == "livre" then
	section("l'aura du 2e palier est livrée : elle arrive seule à qui l'a déjà méritée")
	local before = profile("Ada", { NightsWon = 2 })
	local keys = {}
	for key in before do
		keys[key] = true
	end
	local ada = join("Ada", before)
	local bob = join("Bob", profile("Bob", { NightsWon = 1 }))
	local cyd = join("Cyd", profile("Cyd", { NightsWon = 7.9 }))
	local has = NIGHT_QUESTS.Has
	check(has(ada:GetAttribute("NightsWon"), "Aura") == true, "Ada, 2 nuits avant la livraison : l'aura est à elle")
	check(has(bob:GetAttribute("NightsWon"), "Aura") == false, "Bob, 1 nuit : pas encore")
	check(owns(ada, "NightSurvivor") and owns(bob, "NightSurvivor"), "le titre aux deux")
	check(cyd:GetAttribute("NightsWon") == 7 and has(7, "Weapon") == false and has(7, "Shop") == false and has(7, "Item") == false, "paliers pas livrés : rien, même à 7 nuits")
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
	check(said(bob, from) == "YOU HELD THE NIGHT! | AURA unlocked!" and has(bob:GetAttribute("NightsWon"), "Aura") == true, `Bob gagne sa 2e nuit : l'aura (trouvé « {said(bob, from)} »)`)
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
	check(phase() == "Day" and STORE[ada.UserId].NightsWon == 1 and ada:GetAttribute("PlayerTitle") == "NightSurvivor", "la vraie fin : une nuit gagnée, même seul")
	section("en pleine nuit, juste après sa dernière panne, avec un verrou payé")
	nightNow()
	check(brokenPlots() == 0, "(seul : aucune panne naturelle)")
	SkillTree.LockFor(ada, 600)
	check(select(1, Quest.Test(ada, "break")) == true and isBroken(ada) and lockLeft(ada) > 590, "en panne sans aucune règle de choix ; le verrou payé garde son effet")
elseif SCENARIO == "essaiprod" or SCENARIO == "prod" then
	section(if SCENARIO == "prod" then "valeurs du dépôt, serveur de la PROD" else "Studio ouvert sur la place PROD : Test refusé")
	local ada = join("Ada", profile("Ada", { NightsWon = 1, Title = "NightSurvivor" }))
	join("Bob", profile("Bob"))
	join("Cyd", profile("Cyd"))
	idle(5)
	check(select(1, Quest.Test(ada, "break")) == false and phase() == "Day" and brokenPlots() == 0, "Test : refusé, rien ne change")
	if SCENARIO == "prod" then
		check(not Quest.IsActive() and Night.SkipTo("Night") == false and phase() == "Day", "coupé en PROD ; SkipTo refusé hors de Studio et du DEV")
		check(TITLE_LIST.ById.NightSurvivor == nil and ada:GetAttribute("PlayerTitle") == nil and STORE[ada.UserId].Title == "NightSurvivor", "titre hors de la liste, choix gardé dans le profil")
		check(ada:GetAttribute("NightsWon") == nil, "aucun attribut")
	end
elseif SCENARIO == "off" then
	section("coupé : la nuit d'aujourd'hui, verrou compris")
	local ada = join("Ada", profile("Ada", { NightsWon = 1, Title = "NightSurvivor" }))
	local bob = join("Bob", profile("Bob"))
	join("Cyd", profile("Cyd"))
	check(not Quest.IsActive() and Workspace:GetAttribute("NightQuests") == nil and ada:GetAttribute("NightsWon") == nil, "rien de posé")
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
	check(#DataService.saves == saves and STORE[ada.UserId].NightsWon == 1 and STORE[bob.UserId].NightsWon == nil and STORE[ada.UserId].Title == "NightSurvivor", "aucune écriture de profil")
elseif SCENARIO == "client" then
	local ada = join("Ada", profile("Ada", { NightsWon = 1 }))
	local bob = join("Bob", profile("Bob"))
	join("Cyd", profile("Cyd"))
	CLIENT_PLAYER, Players.LocalPlayer = bob, bob
	local Client = clientModule("NightQuestController")
	local gui = bob:FindFirstChild("PlayerGui")
	idle(5)
	section("sans aucun élément de Clément : rien ne manque, rien ne plante")
	Client.Refresh()
	nightNow()
	check(broken() == "Ada", "(Ada)")
	local ok = pcall(Client.Refresh)
	check(ok and #gui:GetChildren() == 0, "ni erreur, ni écran construit par le code")

	section("l'écran, posé en pleine nuit")
	local screen = make("ScreenGui", { Name = "UI_NightQuests", Enabled = false }, gui)
	local function text(name, parent)
		return make("TextLabel", { Name = name, Text = "?" }, parent or screen)
	end
	local timer, status, wonLabel = text("Timer"), text("Status"), text("WonLabel")
	local tiers = {}
	for index = 1, 4 do -- le 5e palier n'est pas dessiné
		local tier = make("Frame", { Name = `Tier_0{index}` }, screen)
		tiers[index] = { need = text("NeedLabel", tier), reward = text("RewardLabel", tier), unlocked = make("Frame", { Name = "Unlocked", Visible = true }, tier), soon = make("Frame", { Name = "Soon", Visible = true }, tier) }
	end
	Client.Refresh()
	check(screen.Enabled == true and timer.Text == "Dawn in 4:00", `allumé la nuit (trouvé « {timer.Text} »)`)
	check(status.Text == "BROKEN ALARM: Ada" and wonLabel.Text == "NIGHTS WON: 0", `pour Bob (trouvé « {status.Text} », « {wonLabel.Text} »)`)
	check(tiers[1].need.Text == "1 NIGHT" and tiers[2].need.Text == "2 NIGHTS" and tiers[1].reward.Text == "NIGHT SURVIVOR", "paliers écrits")
	check(tiers[1].unlocked.Visible == false and tiers[1].soon.Visible == false and tiers[2].soon.Visible == true, "titre à gagner, aura « bientôt »")
	bob:SetAttribute("TutorialStep", 3)
	Client.Refresh()
	check(screen.Enabled == false, "jamais pendant le tuto")
	bob:SetAttribute("TutorialStep", nil)

	section("gyrophares, ouvriers et panneau, posés en pleine nuit")
	local plot = plotOf(ada)
	local floor = plot:FindFirstChild("PlotFloor")
	make("Attachment", { Name = "AlarmLight_01" }, floor).CFrame = CFrame.new(3, 10, 0)
	make("Attachment", { Name = "AlarmLight_02" }, floor).CFrame = CFrame.new(-3, 10, 0)
	make("Attachment", { Name = "RepairWorker_01" }, floor)
	make("Attachment", { Name = "AlarmLight_01" }, plotOf(bob):FindFirstChild("PlotFloor"))
	local function model(name)
		local source = make("Model", { Name = name }, ASSETS)
		source.PrimaryPart = make("Part", { Name = "Base", CanCollide = true, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(0, 0, 0) }, source)
		return source
	end
	model("ENV_Night_AlarmLight")
	local worker = model("ENV_Night_RepairWorker")
	make("Animator", { Name = "Animator" }, make("Humanoid", { Name = "Humanoid" }, worker))
	make("Animation", { Name = "Repair" }, make("Folder", { Name = "Animations" }, worker))
	make("Script", { Name = "Oubli" }, worker)
	local panel = make("BillboardGui", { Name = "BB_LockBroken", Enabled = false }, ASSETS)
	make("TextLabel", { Name = "Label", Text = "?" }, panel)
	local function copies(name)
		local list = {}
		for _, child in Workspace:GetChildren() do
			if child.Name == name then
				table.insert(list, child)
			end
		end
		return list
	end
	advance(3.1)
	Client.Refresh()
	Client.Refresh()
	local lights, workers = copies("ENV_Night_AlarmLight"), copies("ENV_Night_RepairWorker")
	check(#lights == 2 and #workers == 1, `deux gyrophares et un ouvrier, sur la seule boutique en panne, une fois chacun (trouvé {#lights} et {#workers})`)
	check(lights[1] and lights[1].PrimaryPart.CanCollide == false and lights[1].PrimaryPart.Anchored == true, "sans collision, ancrés")
	check(workers[1] and workers[1]:FindFirstChild("Oubli") == nil and ANIM_LOG[#ANIM_LOG] and ANIM_LOG[#ANIM_LOG].name == "Repair", "script oublié retiré, animation jouée")
	local shown = gui:FindFirstChild("BB_LockBroken")
	check(shown ~= nil and shown.Enabled == true and shown.Adornee == plot:FindFirstChild("LockButton", true) and shown:FindFirstChild("Label").Text == "3:57", `panneau sur le bouton du verrou, avec le temps (trouvé « {shown and shown:FindFirstChild("Label").Text} »)`)

	section("le texte du verrou")
	CLIENT_PLAYER, Players.LocalPlayer = ada, ada
	taskLib.spawn(clientModule("ShopLockController").Start)
	advance(0.5)
	local prompt = plot:FindFirstChild("LockPrompt", true)
	check(prompt ~= nil and prompt.ActionText == "Broken 3:57", `invite de la propriétaire (trouvé « {prompt and prompt.ActionText} »)`)
	SkillTree.LockFor(ada, 100)
	advance(0.5)
	check(prompt.ActionText == "Locked 100s", `un verrou acheté passe devant (trouvé « {prompt.ActionText} »)`)
	plot:SetAttribute("LockedUntil", nil)
	CLIENT_PLAYER, Players.LocalPlayer = bob, bob

	section("l'aube : tout s'éteint")
	dawnNow()
	Client.Refresh()
	check(screen.Enabled == false, "écran éteint le jour")
	check(#copies("ENV_Night_AlarmLight") == 0 and #copies("ENV_Night_RepairWorker") == 0 and gui:FindFirstChild("BB_LockBroken") == nil, "gyrophares, ouvrier et panneau retirés")
	advance(0.5)
	check(string.sub(prompt.ActionText, 1, 6) == "Lock (", `invite d'avant (trouvé « {prompt.ActionText} »)`)
end

section("sortie")
check(not logHas("tick :", "WARN") and not logHas("mal formé", "WARN") and not logHas("Init :", "WARN"), "aucune erreur dans les services")
summary(`scénario {SCENARIO}`)

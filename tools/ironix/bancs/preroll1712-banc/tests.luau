--!nocheck
-- Banc preroll1712 (lot PREROLL-1712, Cantin 17/12). Recommandation Roblox du 14/12 : le jeu se charge derrière la pub de
-- chargement, le joueur reste neutre jusqu'à Player.Presence = Connected. Vrais DataService, PlotService, Shared/PreRoll,
-- Shared/LiveFeatures sur le faux Roblox d'a53 (faux ProfileStore : LOAD_DELAY, LOAD_NEVER, SAVED, SESSIONS, KICKS),
-- copie du DEV de référence vue PROD. PASS = "on" (PreRollWait allumé) ou "off" (coupé). Attentes en littéraux.
-- Régressions attrapées (mutants.sh) :
--   sequentiel  le profil ne se charge qu'après la pub (ancien L-911)       → Q1 (session pendant la pub, départ à Connected)
--   sansgarde   profil donné au jeu même si le joueur est parti pendant la pub → Q6
--   delai120    secours remis à 120 s                                        → Q0, Q5
--   logpc       « pub de chargement finie » écrit pour une attente sous PreRoll.Step (joueur PC) → Q3
--   sansplancher délai restant négatif passé tel quel (math.max retiré)     → Q10
-- Relecture profonde (17/12) : le faux ProfileStore est complété ici (avant startServer) : EndSession déclenche OnLastSave
-- (« Manual ») puis OnSessionEnd, comme le vrai ; takeOver(session) simule une reprise par un autre serveur (« External »).
-- RELEASED[player] compte les appels des écouteurs OnProfileReleasing.
-- Cas (on) :
--   Q0 réglages : interrupteur allumé, secours 30 s ;
--   Q1 pub normale, chargement 3 s : session ouverte et profil chargé pendant la pub, mais rien de donné au jeu (Get nil,
--      pas de parcelle, pas d'attribut ProfileLoaded) ; à Connected (20 s) : profil et parcelle en moins de 0,4 s ;
--   Q2 pub finie avant la fin du chargement : départ à la fin du chargement (3 s), aucune attente de plus ;
--   Q3 pub absente ou refusée (Connected dès l'arrivée) : départ à la fin du chargement, aucun avertissement ;
--   Q4 Presence absente (nil) ou illisible : départ immédiat ;
--   Q5 Connected ne vient jamais : départ à 30 s depuis l'arrivée (pas 30 s après le chargement), avertissement ;
--   Q6 départ pendant la pub (profil déjà chargé) : session fermée, sauvegarde existante intacte (temps de jeu, braquages,
--      tuto), aucune parcelle ; revenu : même sauvegarde ;
--   Q7 départ pendant le chargement : aucune session, sauvegarde intacte ;
--   Q8 chargement en échec : expulsé, jamais de jeu avec un profil par défaut, sauvegarde intacte ;
--   Q9 session reprise par un autre serveur pendant la pub : expulsé, rien donné au jeu à Connected, aucun écouteur du départ ;
--   Q10 chargement de 35 s (plus long que le secours), pub jamais finie : donné au jeu dès la fin du chargement (vers 35 s).
-- Cas (off) : O0 coupé ; O1 profil donné au jeu à la fin du chargement sans attendre la pub ; O2 départ pendant le
-- chargement : sauvegarde intacte ; O3 chargement en échec : expulsé.
do
	local stub = SOURCES["stub/ProfileStore"]
	local function swap(from, to)
		local i, j = string.find(stub, from, 1, true)
		assert(i, "faux ProfileStore : motif introuvable : " .. from)
		stub = string.sub(stub, 1, i - 1) .. to .. string.sub(stub, j + 1)
	end
	swap("OnSessionEnd = newSignal() }", "OnSessionEnd = newSignal(), OnLastSave = newSignal() }")
	swap("\t\t\tself.active = false\n\t\t\tSAVED[key] = deepCopy(self.Data)", "\t\t\tself.OnLastSave:Fire(\"Manual\")\n\t\t\tself.active = false\n\t\t\tself.OnSessionEnd:Fire()\n\t\t\tSAVED[key] = deepCopy(self.Data)")
	SOURCES["stub/ProfileStore"] = stub
end
local function takeOver(session)
	session.OnLastSave:Fire("External")
	session.active = false
	session.OnSessionEnd:Fire()
	SAVED[session.Key] = table.clone(session.Data)
end
startServer()
local DS = serverModule("DataService")
RELEASED = {}
DS.OnProfileReleasing(function(p)
	RELEASED[p] = (RELEASED[p] or 0) + 1
end)
local PreRoll = sharedModule("PreRoll")
local LOADED = "Enum.PlayerPresence.Connected"
local LOADING = "Enum.PlayerPresence.Loading"

local function existing(heists)
	local data = newProfile8()
	data.Lifetime.Heists = heists
	data.Lifetime.PlaySeconds = 7200
	data.Tutorial = { Step = 10, Done = true }
	return data
end
local function arrive(name, userId, presence)
	local player = make("Player", { Name = name, DisplayName = name, UserId = userId, Presence = presence }, nil)
	make("Backpack", { Name = "Backpack" }, player)
	make("PlayerGui", { Name = "PlayerGui" }, player)
	player.Parent = Players
	Players.PlayerAdded:Fire(player)
	return player
end
local function given(p)
	return DS.Get(p) ~= nil and p:GetAttribute("PlotIndex") ~= nil and p:GetAttribute("ProfileLoaded") == true
end
local function neutral(p)
	return DS.Get(p) == nil and p:GetAttribute("PlotIndex") == nil and p:GetAttribute("ProfileLoaded") == nil
end
-- Avance par pas de 0,1 s jusqu'à ce que le profil soit donné au jeu (au plus `limit` s) ; secondes depuis t0, ou nil.
local function untilGiven(p, t0, limit)
	local stop = now() + limit
	while now() < stop do
		if given(p) then
			return now() - t0
		end
		advance(0.1)
	end
	return if given(p) then now() - t0 else nil
end
local function kicked(p)
	for _, k in KICKS do
		if k.player == p then
			return true
		end
	end
	return false
end
local function fmt(x)
	return if x then string.format("%.1f", x) else "jamais"
end

if PASS == "on" then
	section("Q0 réglages")
	check(PreRoll.On() == true, "Q0 vue PROD de référence : PreRollWait allumé")
	check(PreRoll.MaxWait == 30, `Q0 délai de secours 30 s ({PreRoll.MaxWait})`)

	section("Q1 pub normale, profil chargé pendant la pub")
	LOAD_DELAY = 3
	SAVED["Player_301"] = existing(11)
	local t0 = now()
	local ana = arrive("Ana", 301, LOADING)
	advance(3.5)
	local session = SESSIONS["Player_301"]
	check(session ~= nil and session.active == true, "Q1 à 3,5 s, pub en cours : session ouverte, profil chargé (en parallèle de la pub)")
	check(neutral(ana), "Q1 à 3,5 s : rien donné au jeu (Get nil, pas de parcelle, pas de ProfileLoaded)")
	advance(16.5)
	check(neutral(ana), `Q1 à {fmt(now() - t0)} s, pub toujours en cours : toujours neutre`)
	local tc = now()
	ana.Presence = LOADED
	local after = untilGiven(ana, tc, 5)
	check(after ~= nil and after <= 0.4, `Q1 Connected : profil et parcelle {fmt(after)} s après la fin de la pub (au plus 0,4 : lecture toutes les 0,25 s, pas du banc 0,1 s)`)
	check(DS.Get(ana) and DS.Get(ana).Lifetime.Heists == 11, "Q1 le profil donné est la sauvegarde existante (11 braquages)")
	check(SESSIONS["Player_301"] == session, "Q1 une seule session ouverte")
	check(logHas("pub de chargement finie", nil, "server"), "Q1 ligne « pub de chargement finie »")
	leave(ana)
	check(RELEASED[ana] == 1, `Q1 départ en jeu : écouteurs du départ appelés 1 fois ({tostring(RELEASED[ana])}) (compteur du banc vivant)`)

	section("Q2 pub finie avant la fin du chargement")
	t0 = now()
	local bob = arrive("Bob", 302, LOADING)
	advance(1)
	bob.Presence = LOADED
	local at = untilGiven(bob, t0, 6)
	check(at ~= nil and at >= 2.9 and at <= 3.3, `Q2 donné au jeu à {fmt(at)} s : fin du chargement (3 s), aucune attente de plus`)
	leave(bob)

	section("Q3 pub absente ou refusée")
	clearLog()
	-- Horloge qui avance comme en vrai : chaque lecture de Enum.PlayerPresence prend 1 ms (os.clock du serveur bouge entre
	-- le début et la fin de WaitConnected, sans aucune pub).
	rawset(Enum, "PlayerPresence", setmetatable({}, { __index = function(_, name)
		simTime += 0.001
		return `Enum.PlayerPresence.{name}`
	end }))
	t0 = now()
	local cid = arrive("Cid", 303, LOADED)
	at = untilGiven(cid, t0, 6)
	rawset(Enum, "PlayerPresence", nil)
	check(at ~= nil and at >= 2.9 and at <= 3.3, `Q3 Connected dès l'arrivée : donné au jeu à {fmt(at)} s (fin du chargement)`)
	check(not logHas("toujours pas Connected", "WARN", "server"), "Q3 aucun avertissement d'attente")
	check(not logHas("pub de chargement finie", nil, "server"), "Q3 joueur sans pub (horloge qui avance) : aucune ligne « pub de chargement finie »")
	leave(cid)

	section("Q4 Presence absente ou illisible")
	LOAD_DELAY = 0
	t0 = now()
	local dan = arrive("Dan", 304, nil)
	at = untilGiven(dan, t0, 3)
	check(at ~= nil and at <= 0.5, `Q4 Presence nil : donné au jeu à {fmt(at)} s`)
	leave(dan)
	rawset(Enum, "PlayerPresence", setmetatable({}, { __index = function()
		error("PlayerPresence illisible (banc)")
	end }))
	t0 = now()
	local eli = arrive("Eli", 305, LOADING)
	at = untilGiven(eli, t0, 3)
	rawset(Enum, "PlayerPresence", nil)
	check(at ~= nil and at <= 0.5, `Q4 Presence illisible : donné au jeu à {fmt(at)} s (jamais d'attente sur un doute)`)
	check(Enum.PlayerPresence.Connected == LOADED, "Q4 Enum rendu")
	leave(eli)

	section("Q5 Connected ne vient jamais")
	LOAD_DELAY = 3
	clearLog()
	t0 = now()
	local fay = arrive("Fay", 306, LOADING)
	advance(29.4)
	check(neutral(fay), `Q5 à {fmt(now() - t0)} s : toujours neutre (profil chargé, pas donné)`)
	at = untilGiven(fay, t0, 6)
	check(at ~= nil and at >= 29.5 and at <= 30.4, `Q5 donné au jeu quand même à {fmt(at)} s depuis l'arrivée (entre 29,5 et 30,4)`)
	check(logHas("toujours pas Connected", "WARN", "server"), "Q5 avertissement « toujours pas Connected »")
	leave(fay)

	section("Q6 départ pendant la pub, profil déjà chargé")
	SAVED["Player_307"] = existing(42)
	local gil = arrive("Gil", 307, LOADING)
	advance(10)
	local s7 = SESSIONS["Player_307"]
	check(s7 ~= nil and s7.active == true, "Q6 à 10 s : session ouverte pendant la pub")
	leave(gil)
	advance(1)
	check(s7 ~= nil and s7.active == false, "Q6 parti : session fermée")
	check(DS.Get(gil) == nil and gil:GetAttribute("PlotIndex") == nil, "Q6 parti : jamais donné au jeu, aucune parcelle")
	local saved = SAVED["Player_307"]
	check(saved ~= nil and saved.Lifetime.Heists == 42, `Q6 sauvegarde intacte : 42 braquages ({tostring(saved and saved.Lifetime.Heists)})`)
	check(saved ~= nil and saved.Lifetime.PlaySeconds == 7200, `Q6 temps de jeu intact, pub pas comptée : 7200 s ({tostring(saved and saved.Lifetime.PlaySeconds)})`)
	check(saved ~= nil and saved.Tutorial.Done == true, "Q6 tuto fini gardé (pas de profil par défaut écrit)")
	check(RELEASED[gil] == nil, `Q6 aucun écouteur du départ appelé ({tostring(RELEASED[gil])}), OnLastSave compris`)
	LOAD_DELAY = 0
	local gil2 = arrive("Gil", 307, LOADED)
	at = untilGiven(gil2, now(), 2)
	check(at ~= nil and DS.Get(gil2).Lifetime.Heists == 42 and DS.Get(gil2).Tutorial.Done == true, "Q6 revenu : la même sauvegarde (42 braquages, tuto fini)")
	leave(gil2)

	section("Q7 départ pendant le chargement")
	LOAD_DELAY = 3
	SAVED["Player_308"] = existing(43)
	local hal = arrive("Hal", 308, LOADING)
	advance(1)
	leave(hal)
	advance(4)
	check(SESSIONS["Player_308"] == nil, "Q7 aucune session ouverte (chargement annulé)")
	check(DS.Get(hal) == nil and hal:GetAttribute("PlotIndex") == nil, "Q7 jamais donné au jeu")
	check(SAVED["Player_308"].Lifetime.Heists == 43 and SAVED["Player_308"].Tutorial.Done == true, "Q7 sauvegarde intacte (43 braquages, tuto fini)")

	section("Q8 chargement en échec")
	SAVED["Player_309"] = existing(44)
	LOAD_NEVER["Player_309"] = true
	local ivy = arrive("Ivy", 309, LOADING)
	advance(2)
	ivy.Presence = LOADED
	advance(35)
	check(kicked(ivy), "Q8 expulsé (« Your save couldn't be loaded »)")
	check(neutral(ivy), "Q8 jamais de jeu avec un profil par défaut (Get nil, pas de parcelle)")
	check(SAVED["Player_309"].Lifetime.Heists == 44 and SAVED["Player_309"].Tutorial.Done == true, "Q8 sauvegarde intacte (44 braquages, tuto fini)")
	LOAD_NEVER["Player_309"] = nil
	leave(ivy)

	section("Q9 session reprise par un autre serveur pendant la pub")
	SAVED["Player_310"] = existing(45)
	local jon = arrive("Jon", 310, LOADING)
	advance(5)
	local s10 = SESSIONS["Player_310"]
	check(s10 ~= nil and s10.active == true, "Q9 session ouverte pendant la pub")
	if s10 then
		takeOver(s10) -- reprise ailleurs : OnLastSave « External », puis OnSessionEnd
	end
	advance(0.5)
	check(kicked(jon), "Q9 reprise : expulsé (OnSessionEnd)")
	check(RELEASED[jon] == nil, `Q9 reprise : aucun écouteur du départ appelé ({tostring(RELEASED[jon])})`)
	jon.Presence = LOADED
	advance(2)
	check(neutral(jon), "Q9 Connected : rien donné au jeu (session perdue)")
	leave(jon)

	section("Q10 chargement plus long que le secours")
	LOAD_DELAY = 35
	SAVED["Player_311"] = existing(46)
	t0 = now()
	local kim = arrive("Kim", 311, LOADING)
	advance(34.5)
	check(neutral(kim), `Q10 à {fmt(now() - t0)} s : chargement en cours, rien donné`)
	at = untilGiven(kim, t0, 40)
	check(at ~= nil and at >= 34.9 and at <= 35.4, `Q10 donné au jeu à {fmt(at)} s : dès la fin du chargement (35 s), pas 30 s de plus`)
	check(at ~= nil and DS.Get(kim).Lifetime.Heists == 46, "Q10 sauvegarde existante (46 braquages)")
	leave(kim)
	LOAD_DELAY = 0
else
	section("O0 coupé")
	check(PreRoll.On() == false, "O0 PreRollWait et PreRollWaitDev coupés : PreRoll.On() faux")

	section("O1 profil donné au jeu dès la fin du chargement, comme avant")
	LOAD_DELAY = 3
	clearLog()
	SAVED["Player_321"] = existing(51)
	local t0 = now()
	local kai = arrive("Kai", 321, LOADING)
	local at = untilGiven(kai, t0, 6)
	check(at ~= nil and at >= 2.9 and at <= 3.3, `O1 pub en cours mais coupé : donné au jeu à {fmt(at)} s (fin du chargement)`)
	check(DS.Get(kai) and DS.Get(kai).Lifetime.Heists == 51, "O1 sauvegarde existante chargée")
	check(not logHas("pub de chargement", nil, "server") and not logHas("toujours pas Connected", nil, "server"), "O1 aucune ligne sur la pub de chargement")
	leave(kai)

	section("O2 départ pendant le chargement")
	SAVED["Player_322"] = existing(52)
	local lia = arrive("Lia", 322, LOADING)
	advance(1)
	leave(lia)
	advance(4)
	check(SESSIONS["Player_322"] == nil and DS.Get(lia) == nil, "O2 aucune session, jamais donné au jeu")
	check(SAVED["Player_322"].Lifetime.Heists == 52, "O2 sauvegarde intacte")

	section("O3 chargement en échec")
	SAVED["Player_323"] = existing(53)
	LOAD_NEVER["Player_323"] = true
	local mia = arrive("Mia", 323, LOADED)
	advance(5)
	check(kicked(mia) and neutral(mia), "O3 expulsé, jamais de profil par défaut")
	check(SAVED["Player_323"].Lifetime.Heists == 53, "O3 sauvegarde intacte")
	LOAD_NEVER["Player_323"] = nil
	leave(mia)
end

summary(`banc preroll1712 ({PASS})`)

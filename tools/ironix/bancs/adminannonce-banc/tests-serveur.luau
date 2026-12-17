
------------------------------------------------------------------------------
-- Tests serveur (Cantin 17/12 : plus de délai entre deux annonces écrites, retrait de l'annonce en cours). MODE = "on"
-- (AdminAnnounceNoCooldownDev et AdminAnnounceClearDev allumés, jeu DEV) ou "coupe" (les deux coupés : comme avant).
-- Attentes écrites en dur (textes, UserIds, nombres).
------------------------------------------------------------------------------
local ON = MODE == "on"
local P = "[serveur " .. MODE .. "] "
local A = newServer("A", { on = ON })
local B = newServer("B", { on = ON })
TASKLIB.spawn(A.svc.Start) -- abonnement, remote AdminAnnounceClear, tours (task.wait)
TASKLIB.spawn(B.svc.Start)
local cfg = A.cfg
local adminA = A.player(IRONIX, "IRONIX01")
local clementA = A.player(CLEMENT, "charmentvideo")
local guestA = A.player(STRANGER, "Guest")
local function lastResult(server)
	return server.results[#server.results] or {}
end
local function kinds()
	local list = {}
	for _, p in topic(cfg) do
		table.insert(list, p.data.Kind)
	end
	return table.concat(list, ",")
end

check(P .. "remote AdminAnnounceClear branché par Start", #A.handlers == 1 and #B.handlers == 1, #A.handlers)

if ON then
	---------------------------------------------------------------- 1. plus de délai
	local ok1, msg1 = A.svc.Command(adminA, "First message", 8)
	local ok2, msg2 = A.svc.Command(adminA, "Second message", 8) -- même seconde (os.clock inchangé)
	check(P .. "D1 deux annonces de suite : les deux passent", ok1 == true and ok2 == true, tostring(msg2))
	check(P .. "D2 aucune réponse « Wait »", not string.find(msg1, "Wait", 1, true) and not string.find(msg2, "Wait", 1, true), msg2)
	check(P .. "D3 réponse d'envoi à tous les serveurs (8 s)", msg2 == "Announcement sent to all servers (8 s).", msg2)
	check(P .. "D4 les deux montrées ici et sur B", #A.fired == 2 and #B.fired == 2 and B.fired[2].text == "Second message", #B.fired)
	CLOCK.c += 0.5
	local ok3 = A.svc.Command(clementA, "Clement here", 8)
	check(P .. "D5 un autre admin juste après : passe aussi", ok3 == true)

	---------------------------------------------------------------- 2. retrait, portée « tous les serveurs »
	local published = #topic(cfg)
	A.handlers[1](adminA)
	local res = lastResult(A)
	check(P .. "R1 réponse au seul admin : AnnounceClear, ok", res.player == adminA and res.id == "AnnounceClear" and res.ok == true, res.msg)
	check(P .. "R2 message : retirée sur tous les serveurs", res.msg == "Your announcement was removed on all servers.", res.msg)
	check(P .. "R3 ce serveur : effacement des annonces d'IRONIX01 (une fois, malgré le retour par l'abonnement)", #A.clears == 1 and A.clears[1] == 296770611, #A.clears)
	check(P .. "R4 autre serveur : effacement d'IRONIX01", #B.clears == 1 and B.clears[1] == 296770611, #B.clears)
	check(P .. "R5 un seul message publié, de sorte Clear", #topic(cfg) == published + 1 and topic(cfg)[#topic(cfg)].data.Kind == "Clear" and topic(cfg)[#topic(cfg)].data.By == 296770611, kinds())
	check(P .. "R6 dernière annonce de B : celle de charmentvideo, gardée (pas la sienne)", (B.svc.GetState().Last or {}).By == 5011925897)
	check(P .. "R7 compteur Cleared", A.svc.GetState().Counts.Cleared == 1 and B.svc.GetState().Counts.Cleared == 1)
	check(P .. "R8 aucune annonce montrée en plus", #A.fired == 3 and #B.fired == 3, #A.fired)

	---------------------------------------------------------------- 3. retrait, portée « ce serveur »
	CLOCK.c += 1
	local okHere = A.svc.Command(adminA, "Only here", 8, true)
	check(P .. "H1 annonce « ce serveur » : montrée ici seulement", okHere == true and #A.fired == 4 and #B.fired == 3)
	published = #topic(cfg)
	A.handlers[1](adminA)
	res = lastResult(A)
	check(P .. "H2 retrait : ce serveur seulement", res.ok == true and res.msg == "Your announcement was removed on THIS server.", res.msg)
	check(P .. "H3 rien publié, B pas effacé", #topic(cfg) == published and #B.clears == 1 and #A.clears == 2, #B.clears)

	---------------------------------------------------------------- 4. refus
	published = #topic(cfg)
	A.handlers[1](guestA)
	res = lastResult(A)
	check(P .. "N1 joueur hors de Admin.UserIds : refusé", res.player == guestA and res.ok == false and res.msg == "Announcements: listed admins only.", res.msg)
	check(P .. "N2 refus : rien effacé, rien publié", #A.clears == 2 and #B.clears == 1 and #topic(cfg) == published)
	local before = #B.clears
	B.svc.Receive({ V = 1, Kind = "Clear", Nonce = "forged-1", SentAt = CLOCK.t, By = 4242, ByName = "Guest" })
	B.svc.Receive({ V = 1, Kind = "Clear", Nonce = "old-1", SentAt = CLOCK.t - 61, By = 296770611 })
	B.svc.Receive({ V = 1, Kind = "Clear", Nonce = "future-1", SentAt = CLOCK.t + 61, By = 296770611 })
	B.svc.Receive({ V = 2, Kind = "Clear", Nonce = "v2-1", SentAt = CLOCK.t, By = 296770611 })
	B.svc.Receive({ V = 1, Kind = "Clear", SentAt = CLOCK.t, By = 296770611 })
	check(P .. "N3 retraits reçus faux (pas admin, trop vieux, futur, version, sans nonce) : rien effacé", #B.clears == before, #B.clears)
	check(P .. "N4 un retrait reçu valide : effacé une fois", B.svc.Receive({ V = 1, Kind = "Clear", Nonce = "ok-1", SentAt = CLOCK.t - 5, By = 5011925897 }) == true
		and not B.svc.Receive({ V = 1, Kind = "Clear", Nonce = "ok-1", SentAt = CLOCK.t - 5, By = 5011925897 }) and B.clears[#B.clears] == 5011925897 and #B.clears == before + 1)
	check(P .. "N5 un retrait n'est jamais pris pour une annonce (rien montré)", #B.fired == 3, #B.fired)

	---------------------------------------------------------------- 5. MessagingService en panne
	CLOCK.c += 1
	A.svc.Command(adminA, "All again", 8)
	BUS.fail = true
	A.handlers[1](adminA)
	res = lastResult(A)
	BUS.fail = false
	check(P .. "M1 publication ratée : effacé ici, réponse « THIS server only »", res.ok == true and string.find(res.msg, "removed on THIS server only", 1, true) ~= nil and A.clears[#A.clears] == 296770611, res.msg)
else
	---------------------------------------------------------------- coupé : comme avant
	local ok1 = A.svc.Command(adminA, "First message", 8)
	local ok2, msg2 = A.svc.Command(adminA, "Second message", 8)
	check(P .. "C1 deuxième annonce dans les 10 s : refusée", ok1 == true and ok2 == false, tostring(ok2))
	check(P .. "C2 message « Wait 10 s »", msg2 == "Wait 10 s before the next announcement.", msg2)
	CLOCK.c += 10
	check(P .. "C3 10 s plus tard : passe", (A.svc.Command(adminA, "Third message", 8)) == true)
	local published = #topic(cfg)
	A.handlers[1](adminA)
	local res = lastResult(A)
	check(P .. "C4 bouton de retrait : refusé (interrupteur coupé)", res.id == "AnnounceClear" and res.ok == false and res.msg == "Clearing announcements is off (Features.AdminAnnounceClear).", res.msg)
	check(P .. "C5 rien effacé, rien publié", #A.clears == 0 and #B.clears == 0 and #topic(cfg) == published)
	check(P .. "C6 retrait reçu valide : ignoré", B.svc.Receive({ V = 1, Kind = "Clear", Nonce = "ok-1", SentAt = CLOCK.t, By = 296770611 }) == false and #B.clears == 0)
	check(P .. "C7 annonces montrées comme avant (2 ici, 2 sur B)", #A.fired == 2 and #B.fired == 2, #A.fired)
end

print(`banc adminannonce serveur {MODE} : {checks} vérification(s), {fails} échec(s)`)

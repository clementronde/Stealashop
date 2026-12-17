
------------------------------------------------------------------------------
-- Tests client (Cantin 17/12 : retrait de l'annonce en cours) sur les vrais TopSlot, AnnouncementController, AdminAnnouncement-
-- Controller et Config/Features (harnais du banc fileannonces). MODE = "on" (vrai Features, jeu DEV : AdminAnnounceClearDev et
-- TopAnnounceQueueDev allumés) ou "coupe" (Features où AdminAnnounceClearDev est remis à false : comme avant).
------------------------------------------------------------------------------
local ON = MODE == "on"
local P = "[client " .. MODE .. "] "
local IRONIX, CLEMENT = 296770611, 5011925897
local function waiting(w)
	return table.concat(w.TopSlot.GetState().Waiting, ",")
end
local function adminLines(w)
	local out = {}
	for _, item in inSlot(w) do
		if item[1] == "Admin" then
			table.insert(out, item[2])
		end
	end
	return table.concat(out, " / ")
end

---------------------------------------------------------------- 1. annonces en attente : seules celles de l'admin partent
do
	CLOCK.t = 0
	local w = newWorld(true)
	check(P .. "file du haut allumée (jeu DEV)", w.TopSlot.On() == true)
	w.Announce.Push("Ann gave the whole server ×2 LUCK!", "", "", nil, 5)
	w.Admin.Show("Ironix one", 8, IRONIX, "IRONIX01")
	w.Admin.Show("Ironix two", 8, IRONIX, "IRONIX01")
	w.Admin.Show("Clement says hi", 8, CLEMENT, "charmentvideo")
	w.Announce.Push("Bob gave the whole server ×4 LUCK!", "", "", nil, 5)
	advance(0.1)
	check(P .. "à l'arrivée : l'achat montré, 3 annonces admin et un achat en attente", waiting(w) == "Admin,Admin,Admin,Announce", waiting(w))
	w.Admin.Clear(IRONIX)
	advance(0.1)
	if ON then
		check(P .. "retrait d'IRONIX01 : ses 2 annonces en attente retirées, celle de charmentvideo et l'achat gardés dans l'ordre", waiting(w) == "Admin,Announce", waiting(w))
	else
		check(P .. "coupé : rien retiré de l'attente", waiting(w) == "Admin,Admin,Admin,Announce", waiting(w))
	end
	check(P .. "l'achat montré n'est jamais touché", #inSlot(w) == 1 and inSlot(w)[1][2] == "Ann gave the whole server ×2 LUCK!", #inSlot(w))
	advance(5.5)
	if ON then
		check(P .. "après l'achat : la ligne de charmentvideo (jamais celles d'IRONIX01)", adminLines(w) == "Clement says hi", adminLines(w))
		w.Admin.Clear(IRONIX)
		advance(0.6)
		check(P .. "retrait d'IRONIX01 : la ligne de charmentvideo reste", adminLines(w) == "Clement says hi", adminLines(w))
	else
		check(P .. "coupé : après l'achat, la première ligne d'IRONIX01 comme avant", adminLines(w) == "Ironix one", adminLines(w))
	end
end

---------------------------------------------------------------- 2. annonce montrée : retirée tout de suite, la suivante arrive
do
	CLOCK.t = 0
	local w = newWorld(true)
	w.Admin.Show("Oops typo", 30, IRONIX, "IRONIX01")
	advance(0.5)
	check(P .. "la ligne d'IRONIX01 est montrée", adminLines(w) == "Oops typo", adminLines(w))
	w.Announce.Push("Cid gave the whole server ×8 LUCK!", "", "", nil, 5)
	w.Admin.Clear(IRONIX)
	advance(0.6)
	if ON then
		check(P .. "0,6 s après le retrait : la ligne a disparu", adminLines(w) == "", adminLines(w))
		advance(0.5)
		local now = inSlot(w)
		check(P .. "1,1 s après le retrait : l'achat suivant est montré (emplacement libéré)", #now == 1 and now[1][2] == "Cid gave the whole server ×8 LUCK!", #now)
		check(P .. "compteur Cleared", w.Admin.GetState().Cleared == 1, w.Admin.GetState().Cleared)
	else
		check(P .. "coupé : la ligne reste", adminLines(w) == "Oops typo", adminLines(w))
		advance(5)
		check(P .. "coupé : l'achat attend toujours la fin de la ligne (7,4 s)", #inSlot(w) == 1 and inSlot(w)[1][1] == "Admin", #inSlot(w))
		check(P .. "coupé : compteur Cleared à 0", w.Admin.GetState().Cleared == 0, w.Admin.GetState().Cleared)
	end
end

---------------------------------------------------------------- 3. annonce d'un autre admin montrée : rien ne bouge
do
	CLOCK.t = 0
	local w = newWorld(true)
	w.Admin.Show("Clement live", 8, CLEMENT, "charmentvideo")
	w.Announce.Push("Dan gave the whole server ×2 LUCK!", "", "", nil, 5)
	advance(0.5)
	w.Admin.Clear(IRONIX)
	advance(3)
	check(P .. "retrait d'IRONIX01 : la ligne de charmentvideo reste et l'achat attend", adminLines(w) == "Clement live" and waiting(w) == "Announce", waiting(w))
	advance(5)
	check(P .. "fin normale de la ligne de charmentvideo puis l'achat", adminLines(w) == "" and #inSlot(w) == 1 and inSlot(w)[1][2] == "Dan gave the whole server ×2 LUCK!", #inSlot(w))
end

print(`banc adminannonce client {MODE} : {checks} vérification(s), {fails} échec(s)`)

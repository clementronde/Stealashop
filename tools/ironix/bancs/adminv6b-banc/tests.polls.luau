-- Banc adminv6b, partie P (L-856 POLLS, Features.AdminPollsTab / …Dev) : vrai AdminPollService, vrais Config/Admin, faux filtre de
-- Roblox, AdminService bouché (journal noté). Attentes en littéraux.

local notes = {}
local adminStub = {
	Recent = function() return {} end,
	RealEnv = function() return "DEV" end,
	Note = function(admin, cmd, args, ok, msg)
		table.insert(notes, { uid = admin.UserId, cmd = cmd, args = args, ok = ok, msg = msg })
	end,
}
local FEATURES = { AdminPanelV5 = false, AdminPanelV5Dev = true, AdminPollsTab = false, AdminPollsTabDev = true }
local srv = newServer({ studio = false, jobId = "jobpoll-1234", features = FEATURES, isDev = true, modules = { AdminService = adminStub } })
local Polls = srv.load("AdminPollService")
Polls.Init()
local owner = srv.newPlayer("Ironix", 296770611)
local clement = srv.newPlayer("Clement", 5011925897)
local guest = srv.newPlayer("Guest", 42)
local net = srv.net.Server

local function lastState(player)
	for i = #net.PollState.fired, 1, -1 do
		local f = net.PollState.fired[i]
		if f[1] == player then
			return if f[2] == "" then "" else PAYLOAD_BY[f[2]]
		end
	end
	return nil
end
local function lastReply()
	local r = net.AdminResult.fired[#net.AdminResult.fired]
	return if r then r[4] else nil
end

-- 1. Refus ------------------------------------------------------------------------------------------------------------------------
do
	local ok, msg = Polls.Launch(guest, 30, "Which zone?", { "Zone 3", "Zone 4", "", "" })
	check("P1 non-admin : refusé, rien de montré, aucun filtre, aucun journal", ok == false and msg == "Not an admin." and #net.PollState.fired == 0 and FILTER_CALLS == 0 and #notes == 0, msg)
	check("P2 non-admin : aucune réponse AdminResult", #net.AdminResult.fired == 0)
	ok, msg = Polls.End(guest)
	check("P3 non-admin : END NOW refusé", ok == false and msg == "Not an admin.")
	FEATURES.AdminPollsTabDev = false
	ok, msg = Polls.Launch(owner, 30, "Which zone?", { "Zone 3", "Zone 4", "", "" })
	check("P4 interrupteur coupé : refusé, rien de montré", ok == false and msg == "This admin tab is off." and #net.PollState.fired == 0 and FILTER_CALLS == 0, msg)
	FEATURES.AdminPollsTabDev = true
	FEATURES.AdminPanelV5Dev = false
	ok, msg = Polls.Launch(owner, 30, "Which zone?", { "Zone 3", "Zone 4", "", "" })
	check("P4b panneau v5 coupé : refusé aussi", ok == false and msg == "This admin tab is off." and #net.PollState.fired == 0, msg)
	FEATURES.AdminPanelV5Dev = true
	check("P4c caractères invisibles et d'inversion de sens retirés", Polls.Clean("a\u{200B}b\u{202E}c\u{2066}d", 80) == "abcd", Polls.Clean("a\u{200B}b\u{202E}c\u{2066}d", 80))
	ok, msg = Polls.Launch(owner, 45, "Which zone?", { "Zone 3", "Zone 4", "", "" })
	check("P5 durée hors de 30 / 60 / 120 : refusée", ok == false and msg == "Pick 30 s, 1 min or 2 min.", msg)
	ok, msg = Polls.Launch(owner, 30, "Which zone?", { "Zone 3", "", "", "" })
	check("P6 une seule réponse : refusé", ok == false and msg == "Type a question and 2 to 4 answers.", msg)
	ok, msg = Polls.Launch(owner, 30, string.rep("q", 81), { "a", "b", "", "" })
	check("P7 question de 81 caractères : refusée", ok == false and msg == "Type a question and 2 to 4 answers.", msg)
	ok, msg = Polls.Launch(owner, 30, "   ", { "a", "b", "", "" })
	check("P8 question vide (espaces) : refusée", ok == false and FILTER_CALLS == 0)
	FILTER = "error"
	ok, msg = Polls.Launch(owner, 30, "Which zone?", { "Zone 3", "Zone 4", "", "" })
	check("P9 filtre en erreur : refusé, rien de montré", ok == false and msg == "Text filter unavailable: poll not sent." and #net.PollState.fired == 0, msg)
	check("P10 refus d'un admin au journal (coupé ×2, durée, réponses, question ×2, filtre)", #notes == 7 and notes[7].cmd == "Poll" and notes[7].ok == false and notes[7].msg == "Text filter unavailable: poll not sent." and notes[1].msg == "This admin tab is off." and notes[2].msg == "This admin tab is off.", (function() local t = {} for _, n in notes do table.insert(t, n.msg) end return table.concat(t, " | ") end)())
	FILTER = "ok"
end

-- 2. Lancer et voter ---------------------------------------------------------------------------------------------------------------
local pollId
do
	local ok, msg = Polls.Launch(owner, 30, "Which <b>zone</b> badword?", { "Zone 3", "Zone 4", "Other", "" })
	check("P11 lancé : réponse", ok == true and msg == "Poll launched on THIS server (30 s)." and lastReply() == msg, msg)
	local s = lastState(guest)
	check("P12 état envoyé à chaque joueur", lastState(owner) ~= nil and lastState(clement) ~= nil and type(s) == "table")
	check("P13 texte nettoyé (balises) puis filtré", s.Question == "Which bzone/b #######?", s.Question)
	check("P14 3 réponses, 0 vote, Id du serveur", #s.Answers == 3 and s.Answers[3] == "Other" and s.Total == 0 and s.Counts[1] == 0 and s.Id == "jobpoll--1" and s.Ended == false, s.Id)
	check("P15 fin dans 30 s (heure du serveur)", s.EndsAt == TIME + 30)
	check("P16 journal : commande Poll réussie", #notes == 8 and notes[8].cmd == "Poll" and notes[8].ok == true and notes[8].uid == 296770611, #notes)
	pollId = s.Id
	ok, msg = Polls.Launch(clement, 60, "Another?", { "a", "b", "", "" })
	check("P17 un sondage en cours : second refusé", ok == false and msg == "A poll is running: END NOW first.", msg)

	ok, msg = Polls.Vote(guest, "wrong-id", 1)
	check("P18 vote sur un autre Id : refusé", ok == false and msg == "NoPoll")
	ok, msg = Polls.Vote(guest, pollId, 4)
	check("P19 choix 4 sur 3 réponses : refusé", ok == false and msg == "BadChoice")
	ok, msg = Polls.Vote(guest, pollId, 1.5)
	check("P20 choix non entier : refusé", ok == false and msg == "BadChoice")
	ok = Polls.Vote(guest, pollId, 2)
	s = lastState(guest)
	check("P21 vote accepté : état du votant tout de suite (Mine = 2)", ok == true and s.Mine == 2 and s.Counts[2] == 1 and s.Total == 1)
	ok, msg = Polls.Vote(guest, pollId, 1)
	check("P22 second vote du même joueur : refusé, compte inchangé", ok == false and msg == "Voted" and Polls.State().Counts[1] == 0 and Polls.State().Total == 1)
	Polls.Vote(owner, pollId, 2)
	Polls.Vote(clement, pollId, 3)
	advance(1)
	s = lastState(clement)
	check("P23 état des autres envoyé après StateGap (1 s)", s.Total == 3 and s.Counts[2] == 2 and s.Counts[3] == 1 and s.Mine == 3)
	check("P24 Mine propre à chaque joueur", lastState(owner).Mine == 2 and lastState(guest).Mine == 2)
end

-- 3. Fin ---------------------------------------------------------------------------------------------------------------------------
do
	local ok, msg = Polls.End(owner)
	check("P25 END NOW : fini", ok == true and msg == "Poll ended." and Polls.State().Ended == true)
	check("P26 journal PollEnd", notes[#notes].cmd == "PollEnd" and notes[#notes].ok == true)
	local s = lastState(guest)
	check("P27 état final à tous (Ended, résultat gardé)", s.Ended == true and s.Total == 3)
	ok, msg = Polls.Vote(srv.newPlayer("Late", 77), pollId, 1)
	check("P28 vote après la fin : refusé", ok == false and msg == "NoPoll")
	ok, msg = Polls.End(owner)
	check("P29 END NOW sur un sondage fini : refusé", ok == false and msg == "No poll running.")
	advance(10)
	check("P30 résultat montré 10 s puis écran fermé (PollState vide)", lastState(guest) == "" and Polls.State() == nil)
end

-- 4. Fin automatique ---------------------------------------------------------------------------------------------------------------
do
	local ok = Polls.Launch(clement, 60, "Again?", { "yes", "no", "maybe", "never" })
	check("P32 autre admin : 4 réponses acceptées", ok == true and #Polls.State().Answers == 4)
	advance(59)
	check("P33 avant la fin : en cours", Polls.State().Ended == false)
	advance(1)
	check("P34 au bout de 60 s : fini tout seul", Polls.State().Ended == true and lastState(owner).Ended == true)
	advance(10)
	check("P35 puis fermé", Polls.State() == nil)
end

-- 5. Coupé en cours de route : plus de vote ---------------------------------------------------------------------------------------
do
	advance(10)
	Polls.Launch(owner, 30, "Cut?", { "a", "b", "", "" })
	local id = Polls.State().Id
	FEATURES.AdminPollsTabDev = false
	local ok, msg = Polls.Vote(guest, id, 1)
	check("P36 interrupteur coupé : vote ignoré", ok == false and msg == "Off" and Polls.State().Total == 0)
	FEATURES.AdminPollsTabDev = true
	TIME = Polls.State().EndsAt -- heure de fin atteinte, fin programmée pas encore passée
	ok, msg = Polls.Vote(guest, id, 1)
	check("P37 vote à l'heure de fin, avant la fin programmée : refusé", ok == false and msg == "NoPoll" and Polls.State().Ended == false and Polls.State().Total == 0, msg)
end

results("P")

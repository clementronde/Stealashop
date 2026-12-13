-- Banc adminv6, partie W (L-857 onglet 4, Features.AdminSwitchesTab / …Dev ; règle acceptée : noms de Hot seulement, 24 h) : vrais
-- AdminPanelService et AdminSwitchesService, vrais Config/Admin et Config/LiveFeatures, sur plusieurs faux serveurs qui partagent
-- un faux MessagingService et un faux MemoryStore ; Shared/LiveFeatures et AdminService bouchés. Attentes en littéraux.

local NOTES = {}
local function adminStub()
	return {
		Recent = function() return {} end,
		RealEnv = function() return "DEV" end,
		Note = function(admin, cmd, args, ok, msg)
			table.insert(NOTES, { by = admin.Name, cmd = cmd, args = args, ok = ok, msg = msg })
		end,
	}
end
local function features()
	return { AdminPanelV5 = false, AdminPanelV5Dev = true, AdminSwitchesTab = false, AdminSwitchesTabDev = true, ChaseOnTake = true, NightGuards = true }
end
local function server(job, flags)
	local srv = newServer({ studio = false, jobId = job, features = flags or features(), isDev = true, modules = { AdminService = adminStub() } })
	srv.switches = srv.load("AdminSwitchesService")
	srv.panel = srv.load("AdminPanelService")
	srv.panel.Init()
	return srv
end
local A = server("job-A")
local B = server("job-B")
A.switches.Connect()
B.switches.Connect()
local owner = A.newPlayer("Ironix", 296770611)
local guest = A.newPlayer("Guest", 42)
local function lastPayload(srv)
	local f = srv.net.Server.AdminPanelData.fired[#srv.net.Server.AdminPanelData.fired]
	return if f then PAYLOAD_BY[f[3]] else nil
end
local function lastReply(srv)
	local r = srv.net.Server.AdminResult.fired[#srv.net.Server.AdminResult.fired]
	return if r then r[3] else nil, if r then r[4] else nil
end
local function find(payload, name)
	for _, e in payload.Entries do
		if e.Name == name then
			return e
		end
	end
	return nil
end
local function request(...)
	advance(2)
	return A.panel.Request(owner, "Switches", ...)
end

-- 1. Refus --------------------------------------------------------------------------------------------------------------------------
do
	local ok, msg = A.panel.Request(guest, "Switches", "ChaseOnTake", "off", "all")
	check("W1 non-admin : ignoré, rien de changé ni d'envoyé", ok == false and msg == "Not an admin." and next(A.live.overrides) == nil and next(MEMORY["AdminSwitches_v1"] or {}) == nil and #A.net.Server.AdminPanelData.fired == 0)
	ok, msg = A.switches.Command(guest, "ChaseOnTake", "off", "all")
	check("W2 non-admin appelé directement : refusé", ok == false and msg == "Not an admin." and next(A.live.overrides) == nil)
	local off = server("job-off", (function()
		local f = features()
		f.AdminSwitchesTabDev = false
		return f
	end)())
	local me = off.newPlayer("Ironix", 296770611)
	ok, msg = off.panel.Request(me, "Switches", "ChaseOnTake", "off", "here")
	check("W3 AdminSwitchesTab coupé : refusé, rien de changé", ok == false and msg == "This admin tab is off." and next(off.live.overrides) == nil)
	check("W4 coupé : messages des autres serveurs ignorés", off.switches.Receive({ V = 1, Kind = "Switch", Nonce = "n", Name = "ChaseOnTake", Value = false, At = TIME, EndsAt = TIME + 60, By = 296770611, ByName = "x" }) == false and next(off.live.overrides) == nil)
	local subsBefore = #BUS
	off.switches.Start()
	check("W5 coupé : Start ne s'abonne pas", #BUS == subsBefore, #BUS)
end

-- 2. Liste ------------------------------------------------------------------------------------------------------------------------
do
	local ok = request()
	local p = lastPayload(A)
	local chase = find(p, "ChaseOnTake")
	check("W6 liste : interrupteurs de Hot, valeur et source", ok == true and chase ~= nil and chase.Value == true and chase.Source == "File" and p.Hours == 24)
	check("W7 liste : un nom hors de Hot n'y est pas (AdminLogTab)", find(p, "AdminLogTab") == nil)
	check("W8 liste : PromiseFixes verrouillé", find(p, "PromiseFixes") ~= nil and find(p, "PromiseFixes").Locked == true)
	local sorted = true
	for i = 2, #p.Entries do
		if p.Entries[i - 1].Name > p.Entries[i].Name then
			sorted = false
		end
	end
	check("W9 liste triée par nom", sorted)
end

-- 3. Refus d'arguments ---------------------------------------------------------------------------------------------------------------
do
	local ok = request("AdminLogTab", "on", "here")
	local good, msg = lastReply(A)
	check("W10 nom hors de Hot : refusé, rien de changé", ok == false and good == false and msg == "AdminLogTab is not a live switch (Config/LiveFeatures.Hot)." and next(A.live.overrides) == nil, msg)
	ok = request("PromiseFixes", "off", "all")
	good, msg = lastReply(A)
	check("W11 verrouillé (reçus Robux) : refusé, rien envoyé", ok == false and msg == "PromiseFixes is locked here (Robux, receipts or saves): Creator Hub only." and next(MEMORY["AdminSwitches_v1"] or {}) == nil, msg)
	ok = request("ChaseOnTake", "maybe", "here")
	good, msg = lastReply(A)
	check("W12 action inconnue : refusée", ok == false and msg == "Use on, off or reset.", msg)
	ok = request("ChaseOnTake", "off", "galaxy")
	good, msg = lastReply(A)
	check("W13 portée inconnue : refusée", ok == false and msg == "Pick THIS SERVER or ALL SERVERS." and next(A.live.overrides) == nil, msg)
end

-- 4. THIS SERVER -----------------------------------------------------------------------------------------------------------------------
do
	table.clear(NOTES)
	local ok = request("ChaseOnTake", "off", "here")
	local p = lastPayload(A)
	check("W14 THIS SERVER : surcharge sur ce serveur seulement", ok == true and A.live.overrides.ChaseOnTake == false and B.live.overrides.ChaseOnTake == nil and next(MEMORY["AdminSwitches_v1"] or {}) == nil)
	check("W15 THIS SERVER : la liste revient à jour (OFF, admin, ce serveur)", find(p, "ChaseOnTake").Value == false and find(p, "ChaseOnTake").Scope == "Here" and find(p, "ChaseOnTake").EndsAt == TIME + 86400)
	check("W16 au journal (AdminService.Note)", #NOTES == 1 and NOTES[1].cmd == "Switch" and NOTES[1].args == "ChaseOnTake=off here" and NOTES[1].ok == true)
	request("ChaseOnTake", "reset", "here")
	check("W17 reset THIS SERVER : surcharge retirée", A.live.overrides.ChaseOnTake == nil)
end

-- 5. ALL SERVERS ------------------------------------------------------------------------------------------------------------------------
local C
do
	local ok = request("NightGuards", "off", "all")
	check("W18 ALL SERVERS : appliqué ici et sur l'autre serveur", ok == true and A.live.overrides.NightGuards == false and B.live.overrides.NightGuards == false)
	local item = MEMORY["AdminSwitches_v1"] and MEMORY["AdminSwitches_v1"]["Switch_NightGuards"]
	check("W19 écrit dans le MemoryStore pour 24 h (+ marge)", item ~= nil and item.ends == TIME + 86400 + 120 and item.value.By == 296770611)
	C = server("job-C")
	C.switches.Connect()
	check("W20 un serveur qui démarre après le reprend (MemoryStore)", C.live.overrides.NightGuards == false)
	local _, msg = lastReply(A)
	check("W21 réponse : envoyé à tous les serveurs", msg == "NightGuards off sent to ALL servers (24 h).", msg)
end

-- 6. Messages forgés ou périmés --------------------------------------------------------------------------------------------------------
do
	local function packet(over)
		local p = { V = 1, Kind = "Switch", Nonce = "forged-" .. tostring(math.random(1, 1e9)), Name = "ChaseOnTake", Value = false, Reset = false, At = TIME, EndsAt = TIME + 3600, By = 296770611, ByName = "x" }
		for k, v in over do
			p[k] = v
		end
		return p
	end
	check("W22 expéditeur hors de la liste : ignoré", B.switches.Receive(packet({ By = 42 })) == false and B.live.overrides.ChaseOnTake == nil)
	check("W23 nom hors de Hot : ignoré", B.switches.Receive(packet({ Name = "RobuxShop" })) == false and B.live.overrides.RobuxShop == nil)
	check("W24 nom verrouillé : ignoré", B.switches.Receive(packet({ Name = "ServerLuckStairs" })) == false)
	check("W25 plus de 24 h : ignoré", B.switches.Receive(packet({ EndsAt = TIME + 86400 + 100 })) == false)
	check("W26 daté du futur (au-delà de 60 s) : ignoré", B.switches.Receive(packet({ At = TIME + 600, EndsAt = TIME + 900 })) == false)
	check("W27 déjà fini : ignoré", B.switches.Receive(packet({ At = TIME - 7200, EndsAt = TIME - 10 })) == false)
	check("W28 valeur pas booléenne : ignoré", B.switches.Receive(packet({ Value = "yes" })) == false)
	check("W29 version inconnue : ignoré", B.switches.Receive(packet({ V = 2 })) == false)
	check("W30 rien n'a changé sur B", B.live.overrides.ChaseOnTake == nil)
end

-- 7. Ordre et reset de tous les serveurs -------------------------------------------------------------------------------------------
do
	local older = { V = 1, Kind = "Switch", Nonce = "old-1", Name = "NightGuards", Value = true, Reset = false, At = TIME - 30, EndsAt = TIME + 3000, By = 296770611, ByName = "x" }
	check("W31 message plus ancien que le changement en cours : ignoré", B.switches.Receive(older) == false and B.live.overrides.NightGuards == false)
	request("NightGuards", "reset", "all")
	check("W32 reset ALL SERVERS : retiré partout", A.live.overrides.NightGuards == nil and B.live.overrides.NightGuards == nil and C.live.overrides.NightGuards == nil)
	older.Nonce = "old-2"
	check("W33 après le reset, un message plus ancien rejoué : ignoré", B.switches.Receive(older) == false and B.live.overrides.NightGuards == nil)
	request("NightGuards", "off", "all")
	advance(1)
	C.live.overrides.NightGuards = false
	request("NightGuards", "reset", "here") -- sur A seulement
	A.switches.Poll()
	check("W34 reset THIS SERVER après un ALL : la relecture ne le remet pas ici", A.live.overrides.NightGuards == nil and B.live.overrides.NightGuards == false, tostring(A.live.overrides.NightGuards))
end

-- 8. Fin au bout de 24 h --------------------------------------------------------------------------------------------------------
do
	advance(86400 + 5)
	check("W35 24 h après : surcharge retirée sur chaque serveur", B.live.overrides.NightGuards == nil and C.live.overrides.NightGuards == nil)
	B.switches.Poll()
	check("W36 la relecture du MemoryStore ne la remet pas (finie)", B.live.overrides.NightGuards == nil)
end

-- 9. Messagerie en panne : le MemoryStore suffit --------------------------------------------------------------------------------
do
	BUS_DOWN = true
	local ok = request("ChaseOnTake", "off", "all")
	BUS_DOWN = false
	check("W37 MessagingService en panne : appliqué ici, écrit pour les autres", ok == true and A.live.overrides.ChaseOnTake == false and B.live.overrides.ChaseOnTake == nil)
	B.switches.Poll()
	check("W38 l'autre serveur le reprend à la relecture", B.live.overrides.ChaseOnTake == false)
end

-- 10. Relecture de sécurité du 14/12 ---------------------------------------------------------------------------------------
do
	local ok = request("RemoteGuards", "off", "all")
	check("W39 RemoteGuards (garde anti-triche) verrouillé : refusé", ok == false and A.live.overrides.RemoteGuards == nil)
	ok = request("SettingsFix", "off", "here")
	check("W40 SettingsFix (écriture du profil) verrouillé : refusé", ok == false and A.live.overrides.SettingsFix == nil)
	request("ChaseOnTake", "on", "here")
	A.live.overrides.ChaseOnTake = false -- « /feature ChaseOnTake off » posé entre-temps par un admin
	request()
	local p = lastPayload(A)
	check("W41 /feature changé depuis : la liste ne montre plus la portée du panneau", find(p, "ChaseOnTake").Scope == nil and find(p, "ChaseOnTake").Value == false)
	advance(86400 + 5)
	check("W42 fin des 24 h : le /feature posé entre-temps n'est pas effacé", A.live.overrides.ChaseOnTake == false)
end

results("W")

-- Banc adminv6, partie M (L-857 onglet 6, Features.AdminMailTab / …Dev) : vrai AdminPanelService, vrais Config/Admin et
-- Config/Feedback, AdminService bouché, faux DataStore Feedback_v1. Attentes en littéraux.

local adminStub = { Recent = function() return {} end, RealEnv = function() return "DEV" end, Note = function() end }
local FEATURES = { AdminPanelV5 = false, AdminPanelV5Dev = true, AdminMailTab = false, AdminMailTabDev = true }
local srv = newServer({ studio = false, jobId = "job-mail", features = FEATURES, isDev = true, modules = { AdminService = adminStub } })
local Panel = srv.load("AdminPanelService")
Panel.Init()
local owner = srv.newPlayer("Ironix", 296770611)
local guest = srv.newPlayer("Guest", 42)
local net = srv.net.Server
local function lastPayload()
	local f = net.AdminPanelData.fired[#net.AdminPanelData.fired]
	return if f then PAYLOAD_BY[f[3]] else nil
end
local function lastReply()
	local r = net.AdminResult.fired[#net.AdminResult.fired]
	return if r then r[4] else nil
end
local today = os.date("!%Y-%m-%d", TIME)
local sixAgo = os.date("!%Y-%m-%d", TIME - 6 * 86400)
local sevenAgo = os.date("!%Y-%m-%d", TIME - 7 * 86400)
DATASTORE.days["Feedback_v1/" .. today] = { Entries = {
	{ t = TIME - 300, uid = 101, v = 5, zone = 2, job = "j", text = "The guard is too fast", kind = "bug" },
	{ t = TIME - 100, uid = 102, v = 5, zone = 1, job = "j", text = string.rep("a", 400) },
	{ uid = 103, text = "sans heure" }, -- ignoré
} }
DATASTORE.days["Feedback_v1/" .. sixAgo] = { Entries = { { t = TIME - 6 * 86400, uid = 104, zone = 3, text = "old one" } } }

-- 1. Refus -----------------------------------------------------------------------------------------------------------------------
do
	local ok, msg = Panel.Request(guest, "Mail")
	check("M1 non-admin : ignoré, aucune lecture", ok == false and msg == "Not an admin." and DATASTORE.calls == 0 and #net.AdminPanelData.fired == 0)
	FEATURES.AdminMailTabDev = false
	ok, msg = Panel.Request(owner, "Mail")
	check("M2 AdminMailTab coupé : refusé, aucune lecture", ok == false and msg == "This admin tab is off." and DATASTORE.calls == 0, msg)
	check("M3 coupé : MAIL absent de l'attribut", Panel.TabsFor(owner) == nil)
	FEATURES.AdminMailTabDev = true
	check("M4 allumé : attribut Mail", Panel.TabsFor(owner) == "Mail", Panel.TabsFor(owner))
	advance(2)
	ok, msg = Panel.Request(owner, "Mail", sevenAgo)
	check("M5 jour d'il y a 7 jours : refusé (bornes), aucune lecture", ok == false and msg == "Pick one of the last 7 days." and lastReply() == msg and DATASTORE.calls == 0, msg)
	advance(2)
	ok, msg = Panel.Request(owner, "Mail", "../../x")
	check("M6 jour mal formé : refusé", ok == false and DATASTORE.calls == 0)
end

-- 2. Lecture -----------------------------------------------------------------------------------------------------------------
do
	advance(2)
	local ok = Panel.Request(owner, "Mail")
	local p = lastPayload()
	check("M7 sans jour : aujourd'hui, le plus récent d'abord, ligne cassée ignorée", ok == true and p.Day == today and p.Count == 2 and #p.Entries == 2 and p.Entries[1].uid == 102 and p.Entries[2].uid == 101)
	check("M8 texte coupé à 300 caractères, catégorie gardée", #p.Entries[1].text == 300 and p.Entries[2].kind == "bug" and p.Entries[2].zone == 2)
	check("M9 7 jours proposés, aujourd'hui d'abord", #p.Days == 7 and p.Days[1] == today and p.Days[7] == sixAgo)
	check("M10 une clé lue", DATASTORE.calls == 1, DATASTORE.calls)
	advance(2)
	Panel.Request(owner, "Mail", sixAgo)
	p = lastPayload()
	check("M11 un jour d'avant", p.Day == sixAgo and p.Count == 1 and p.Entries[1].text == "old one" and DATASTORE.calls == 2)
	advance(2)
	Panel.Request(owner, "Mail", today)
	check("M12 copie gardée 30 s : aucune nouvelle lecture", DATASTORE.calls == 2, DATASTORE.calls)
	local list = {}
	for i = 1, 70 do
		table.insert(list, { t = TIME + i, uid = i, zone = 1, text = "m" .. i })
	end
	DATASTORE.days["Feedback_v1/" .. today] = { Entries = list }
	advance(40)
	Panel.Request(owner, "Mail")
	p = lastPayload()
	check("M13 au plus 50 messages (les plus récents), Count = tous", #p.Entries == 50 and p.Count == 70 and p.Entries[1].text == "m70" and p.Entries[50].text == "m21", p.Entries[50].text)
	DATASTORE.fail = true
	advance(40)
	local before = #WARNS
	ok = Panel.Request(owner, "Mail")
	p = lastPayload()
	check("M14 DataStore en panne : liste vide, une ligne dans la sortie, pas d'erreur", ok == true and #p.Entries == 0 and #WARNS == before + 1)
	DATASTORE.fail = false
end

-- 3. Studio : jamais de DataStore --------------------------------------------------------------------------------------------
do
	local studio = newServer({ studio = true, jobId = "", features = FEATURES, isDev = true, modules = { AdminService = adminStub } })
	local P2 = studio.load("AdminPanelService")
	local me = studio.newPlayer("Me", 7)
	local calls = DATASTORE.calls
	local ok = P2.Request(me, "Mail")
	local f = studio.net.Server.AdminPanelData.fired[1]
	local reply = studio.net.Server.AdminResult.fired[1]
	check("M15 Studio : aucune lecture de la DataStore, liste vide et note", ok == true and DATASTORE.calls == calls and PAYLOAD_BY[f[3]].Count == 0 and reply[4] == "Studio: mailbox messages are read on the online game only.")
end

-- 4. Relecture de sécurité du 14/12 : coupe sans caractère cassé (sinon JSONEncode refuse la réponse) -----------------------------
do
	DATASTORE.days["Feedback_v1/" .. today] = { Entries = { { t = TIME, uid = 1, zone = 1, text = string.rep("a", 299) .. "éé" } } }
	advance(40)
	Panel.Request(owner, "Mail")
	local p = lastPayload()
	local cut = p.Entries[1].text
	check("M16 300 caractères (et pas 300 octets) : « é » gardé entier", utf8.len(cut) == 300 and string.sub(cut, -2) == "é", tostring(#cut))
end

results("M")

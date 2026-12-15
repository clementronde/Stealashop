-- Banc rtbf, partie L : vrai AdminPanelService sur le faux serveur du banc adminv6, AdminService bouché (PROD réelle).
-- LOG : allumé, les clés « User_<UserId> » des admins de Config/Admin.UserIds (296770611, 5011925897) sont lues en plus des
-- clés de jour, seulement les lignes des mêmes jours ; coupé, les clés de jour seules. MAIL : entrées sans uid lues (uid 0).
-- Attentes en littéraux.

local RECENT = {}
local adminStub = { Recent = function() return table.clone(RECENT) end, RealEnv = function() return "PROD" end, Note = function() end }
local FEATURES = {
	AdminPanelV5 = true, AdminLogTab = true, AdminMailTab = true, RtbfKeysFix = true,
}
local srv = newServer({ studio = false, jobId = "job-rtbf", features = FEATURES, isDev = false, modules = { AdminService = adminStub } })
local Panel = srv.load("AdminPanelService")
Panel.Init()
local owner = srv.newPlayer("Ironix", 296770611)
local net = srv.net.Server
local function lastPayload()
	local f = net.AdminPanelData.fired[#net.AdminPanelData.fired]
	return if f then PAYLOAD_BY[f[3]] else nil
end
local function cmds(payload)
	local out = {}
	for _, e in (if payload then payload.Entries else {}) do
		table.insert(out, e.cmd)
	end
	return table.concat(out, ",")
end

local today = os.date("!%Y-%m-%d", TIME)
DATASTORE.days["AdminLog_v1/" .. today] = { Entries = {
	{ t = TIME - 40, cmd = "GiveCash", ok = false, msg = "Not an admin.", job = "j1", env = "PROD", na = true }, -- anonyme (allumé)
	{ t = TIME - 30, by = "Old", uid = 5011925897, cmd = "Announce", args = "", ok = true, msg = "m", job = "j0", env = "PROD" }, -- ancienne ligne
} }
DATASTORE.days["AdminLog_v1/User_296770611"] = { Entries = {
	{ t = TIME - 200000, by = "Ironix", uid = 296770611, cmd = "TooOld", args = "", ok = true, msg = "m", job = "j2", env = "PROD" },
	{ t = TIME - 20, by = "Ironix", uid = 296770611, cmd = "GiveItem", args = "text=\"X\"", ok = true, msg = "Gave X to a player", job = "j2", env = "PROD" },
} }
DATASTORE.days["AdminLog_v1/User_5011925897"] = { Entries = {
	{ t = TIME - 10, by = "Clement", uid = 5011925897, cmd = "MegaLuck", args = "", ok = true, msg = "target ok", job = "j3", env = "PROD" },
} }

-- 1. LOG allumé -----------------------------------------------------------------------------------------------------------------
do
	advance(2)
	local ok = Panel.Request(owner, "Log")
	local payload = lastPayload()
	check("L1 allumé : clés de jour et clés des deux admins, la plus récente d'abord, sans les lignes trop vieilles",
		ok == true and cmds(payload) == "MegaLuck,GiveItem,Announce,GiveCash", cmds(payload))
	check("L2 allumé : 2 clés de jour + 2 clés d'admin lues", DATASTORE.calls == 4, DATASTORE.calls)
	local denied = payload and payload.Entries[4]
	check("L3 ligne anonyme de non-admin : « not admin », UserId 0", denied ~= nil and denied.by == "not admin" and denied.uid == 0 and denied.na == true)
	local mine = payload and payload.Entries[2]
	check("L4 ligne de la clé d'un admin : qui, UserId (filtre « moi »)", mine ~= nil and mine.by == "Ironix" and mine.uid == 296770611)
	advance(2)
	Panel.Request(owner, "Log")
	check("L5 copie gardée : aucune nouvelle lecture", DATASTORE.calls == 4, DATASTORE.calls)
end

-- 2. LOG coupé : les clés de jour seules, comme avant -------------------------------------------------------------------------------
do
	FEATURES.RtbfKeysFix = false
	advance(40)
	local before = DATASTORE.calls
	Panel.Request(owner, "Log")
	local payload = lastPayload()
	check("L6 coupé : les clés de jour seules", cmds(payload) == "Announce,GiveCash", cmds(payload))
	check("L7 coupé : 2 lectures (aujourd'hui, hier)", DATASTORE.calls - before == 2, DATASTORE.calls - before)
	FEATURES.RtbfKeysFix = true
end

-- 2 bis. Une tentative de non-admin en mémoire (avec UserId) et sa copie durable anonyme : une seule ligne ------------------------
do
	RECENT = { { t = TIME - 5, by = "Troll", uid = 42, cmd = "VictimPlayer", args = "", ok = false, msg = "", job = "j9", env = "PROD", na = true } }
	DATASTORE.days["AdminLog_v1/" .. today] = { Entries = {
		{ t = TIME - 5, cmd = "?", ok = false, msg = "Not an admin.", job = "j9", env = "PROD", na = true },
	} }
	DATASTORE.days["AdminLog_v1/User_296770611"] = nil
	DATASTORE.days["AdminLog_v1/User_5011925897"] = nil
	advance(40)
	Panel.Request(owner, "Log")
	local payload = lastPayload()
	check("L8 allumé : ligne na en mémoire + sa version anonyme durable : affichée une seule fois (celle de la mémoire)",
		payload ~= nil and #payload.Entries == 1 and payload.Entries[1].uid == 42, payload and #payload.Entries)
	FEATURES.RtbfKeysFix = false
	advance(40)
	Panel.Request(owner, "Log")
	payload = lastPayload()
	check("L9 coupé : les deux, comme avant", payload ~= nil and #payload.Entries == 2, payload and #payload.Entries)
	FEATURES.RtbfKeysFix = true
	RECENT = {}
end

-- 3. MAIL : entrées sans uid ---------------------------------------------------------------------------------------------------
do
	DATASTORE.days["Feedback_v1/" .. today] = { Entries = {
		{ t = TIME - 300, uid = 101, v = 5, zone = 2, job = "j", text = "Old entry with uid" },
		{ t = TIME - 100, v = 5, zone = 4, job = "j", text = "New entry without uid", kind = "bug" },
	} }
	advance(2)
	local ok = Panel.Request(owner, "Mail")
	local payload = lastPayload()
	local entries = payload and payload.Entries or {}
	check("M1 MAIL : deux messages, le plus récent d'abord", ok == true and #entries == 2 and payload.Count == 2, #entries)
	check("M2 MAIL : entrée sans uid lue (uid 0, texte, zone, kind)", entries[1] ~= nil and entries[1].uid == 0 and entries[1].text == "New entry without uid"
		and entries[1].zone == 4 and entries[1].kind == "bug")
	check("M3 MAIL : ancienne entrée lue telle quelle", entries[2] ~= nil and entries[2].uid == 101)
end

local realPrint = print
print = function(text, ...)
	realPrint((string.gsub(tostring(text), "^banc adminv6", "banc rtbf")), ...)
end
results("L")

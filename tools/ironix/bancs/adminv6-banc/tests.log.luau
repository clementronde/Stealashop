-- Banc adminv6, partie L (L-857 onglet 9, Features.AdminLogTab / …Dev) : vrai AdminPanelService, vrai Config/Admin, AdminService
-- bouché (Recent, RealEnv, Note), faux DataStore du journal AdminLog_v1. Attentes en littéraux.
-- Admins de Config/Admin.UserIds : 296770611 (IRONIX01). Joueur de la liste : 296770611 ; non-admin : 42.

local RECENT = {}
local REAL_ENV = "DEV"
local adminStub = {
	Recent = function()
		return table.clone(RECENT)
	end,
	RealEnv = function()
		return REAL_ENV
	end,
	Note = function() end,
}
local FEATURES = { AdminPanelV5 = false, AdminPanelV5Dev = true, AdminLogTab = false, AdminLogTabDev = true }
local srv = newServer({ studio = false, jobId = "abcdef123456", features = FEATURES, isDev = true, modules = { AdminService = adminStub } })
local Panel = srv.load("AdminPanelService")
Panel.Init()
local owner = srv.newPlayer("Ironix", 296770611)
local guest = srv.newPlayer("Guest", 42)
local net = srv.net.Server

local function entry(t, by, cmd, job, ok)
	return { t = t, by = by, uid = if by == "Ironix" then 296770611 else 5011925897, cmd = cmd, args = "", ok = ok ~= false, msg = "m", job = job, env = "DEV" }
end
local function lastPayload()
	local f = net.AdminPanelData.fired[#net.AdminPanelData.fired]
	return if f then PAYLOAD_BY[f[3]] else nil, if f then f[2] else nil
end
local function cmds(payload)
	local out = {}
	for _, e in payload.Entries do
		table.insert(out, e.cmd)
	end
	return table.concat(out, ",")
end

-- 1. Refus ----------------------------------------------------------------------------------------------------------------------
do
	local ok, msg = Panel.Request(guest, "Log")
	check("L1 non-admin : ignoré, rien d'envoyé", ok == false and msg == "Not an admin." and #net.AdminPanelData.fired == 0 and #net.AdminResult.fired == 0, msg)
	check("L2 non-admin : une ligne dans la sortie", #WARNS == 1 and string.find(WARNS[1], "Guest", 1, true) ~= nil)
	Panel.Request(guest, "Log")
	check("L3 non-admin : une ligne par minute au plus", #WARNS == 1, #WARNS)
	check("L4 TabsFor d'un non-admin : nil", Panel.TabsFor(guest) == nil)
	ok, msg = Panel.Request(owner, "Nope")
	check("L5 onglet inconnu : refusé", ok == false and msg == "Unknown admin tab.", msg)
	FEATURES.AdminLogTabDev = false
	advance(2)
	ok, msg = Panel.Request(owner, "Log")
	check("L6 AdminLogTab coupé : refusé, rien d'envoyé", ok == false and msg == "This admin tab is off." and #net.AdminPanelData.fired == 0, msg)
	check("L7 coupé : TabsFor nil (aucun onglet, aucun attribut)", Panel.TabsFor(owner) == nil)
	FEATURES.AdminLogTabDev = true
	FEATURES.AdminPanelV5Dev = false
	advance(2)
	ok, msg = Panel.Request(owner, "Log")
	check("L8 panneau v5 coupé : refusé", ok == false and msg == "This admin tab is off.", msg)
	FEATURES.AdminPanelV5Dev = true
	check("L9 allumé : TabsFor = Log", Panel.TabsFor(owner) == "Log", Panel.TabsFor(owner))
end

-- 2. Lignes de ce serveur (DEV : le journal durable n'est pas lu) ---------------------------------------------------------------
do
	RECENT = { entry(TIME - 50, "Ironix", "GiveCash", "abcdef123456"), entry(TIME - 10, "Ironix", "StartEvent", "abcdef123456", false) }
	advance(2)
	local ok = Panel.Request(owner, "Log")
	local payload, tab = lastPayload()
	check("L10 DEV : lignes de ce serveur, la plus récente d'abord", ok == true and tab == "Log" and payload ~= nil and cmds(payload) == "StartEvent,GiveCash", if payload then cmds(payload) else "nil")
	check("L11 DEV : le journal AdminLog_v1 n'est pas lu", DATASTORE.calls == 0, DATASTORE.calls)
	check("L12 serveur court (8 signes) et environnement", payload.Entries[1].job == "abcdef12" and payload.Env == "DEV" and payload.Entries[1].ok == false)
	ok = Panel.Request(owner, "Log")
	check("L13 deuxième appel aussitôt : refusé (QueryGap)", ok == false and net.AdminResult.fired[#net.AdminResult.fired][4] == "Too fast, wait a second.")
end

-- 3. PROD réelle : journal durable (aujourd'hui et hier), sans doublon --------------------------------------------------------------
do
	REAL_ENV = "PROD"
	local today = os.date("!%Y-%m-%d", TIME)
	local yesterday = os.date("!%Y-%m-%d", TIME - 86400)
	DATASTORE.days["AdminLog_v1/" .. today] = { Entries = {
		RECENT[1], -- déjà en mémoire : pas de doublon
		entry(TIME - 30, "Charment", "AdminAbuse", "zzzz9999"),
		{ cmd = "Broken" }, -- sans heure : ignorée
	} }
	DATASTORE.days["AdminLog_v1/" .. yesterday] = { Entries = { entry(TIME - 90000, "Charment", "Announce", "yyyy8888") } }
	advance(2)
	Panel.Request(owner, "Log")
	local payload = lastPayload()
	check("L14 PROD : mémoire + clés d'aujourd'hui et d'hier, sans doublon ni ligne cassée", cmds(payload) == "StartEvent,AdminAbuse,GiveCash,Announce", cmds(payload))
	check("L15 PROD : deux clés lues", DATASTORE.calls == 2, DATASTORE.calls)
	advance(2)
	Panel.Request(owner, "Log")
	check("L16 copie gardée 30 s : aucune nouvelle lecture", DATASTORE.calls == 2, DATASTORE.calls)
	advance(40)
	Panel.Request(owner, "Log")
	check("L17 copie périmée : relue", DATASTORE.calls == 4, DATASTORE.calls)
	DATASTORE.fail = true
	advance(40)
	local before = #WARNS
	local ok = Panel.Request(owner, "Log")
	payload = lastPayload()
	check("L18 DataStore en panne : les lignes de ce serveur partent quand même", ok == true and cmds(payload) == "StartEvent,GiveCash" and #WARNS == before + 2, cmds(payload))
	DATASTORE.fail = false
	REAL_ENV = "DEV"
end

-- 4. Plafond ------------------------------------------------------------------------------------------------------------------
do
	RECENT = {}
	local base = TIME
	for i = 1, 150 do
		table.insert(RECENT, entry(base - 1000 + i, "Ironix", "GiveCash", "abcdef123456"))
	end
	advance(2)
	Panel.Request(owner, "Log")
	local payload = lastPayload()
	check("L19 au plus 100 lignes, les plus récentes", #payload.Entries == 100 and payload.Entries[1].t == base - 850 and payload.Entries[100].t == base - 949, #payload.Entries)
end

-- 5. Attribut ----------------------------------------------------------------------------------------------------------------
do
	Panel.Start()
	check("L20 attribut de l'admin de la liste : Log ; aucun pour un non-admin", owner:GetAttribute("AdminPanelTabs") == "Log" and guest:GetAttribute("AdminPanelTabs") == nil)
end

-- 6. Relecture de sécurité du 14/12 : une ligne coupée au milieu d'un caractère (clip à 120 octets) ne casse pas la réponse ----------
do
	RECENT = { { t = TIME, by = "Ironix", uid = 296770611, cmd = "Announce", args = "text=\"caf\xC3", ok = true, msg = "m", job = "j", env = "DEV" } }
	advance(2)
	local ok = Panel.Request(owner, "Log")
	local payload = lastPayload()
	check("L21 octets d'un caractère incomplet retirés", ok == true and payload.Entries[1].args == "text=\"caf" and utf8.len(payload.Entries[1].args) ~= nil, payload.Entries[1].args)
	-- Relecture profonde du 14/12 : d'une tentative de non-admin (na, ici du journal durable), seulement commande, UserId, heure.
	REAL_ENV = "PROD"
	DATASTORE.days["AdminLog_v1/" .. os.date("!%Y-%m-%d", TIME)] = { Entries = {
		{ t = TIME - 5, by = "Troll", uid = 42, cmd = "Announce", target = "Victim", args = "text=\"insult\"", ok = false, msg = "Not an admin.", job = "j", env = "PROD", na = true },
	} }
	RECENT = {}
	advance(40)
	Panel.Request(owner, "Log")
	payload = lastPayload()
	local e = payload.Entries[1]
	check("L22 non-admin : ni arguments, ni message, ni cible, ni pseudo envoyés aux admins", e ~= nil and e.cmd == "Announce" and e.uid == 42 and e.args == "" and e.msg == "" and e.target == nil and e.by == "not admin" and e.na == true, if e then e.args else "nil")
	REAL_ENV = "DEV"
end

do
	-- L-1055 (26/12) : deux onglets différents l'un après l'autre passent ; le même, moins d'une seconde après, attend.
	FEATURES.AdminMailTabDev = true
	advance(2)
	Panel.Request(owner, "Log")
	local before = #net.AdminPanelData.fired
	Panel.Request(owner, "Mail")
	check("L23 deux onglets de suite : le second a sa réponse", #net.AdminPanelData.fired == before + 1 and net.AdminPanelData.fired[before + 1][2] == "Mail", #net.AdminPanelData.fired - before)
	Panel.Request(owner, "Log")
	check("L24 retour au premier trop tôt : pas de nouvelle réponse", #net.AdminPanelData.fired == before + 1)
end

results("L")

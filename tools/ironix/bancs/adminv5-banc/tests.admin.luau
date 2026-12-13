-- Banc adminv5, partie A (L-856, panneau admin v5) : vrai AdminService, configs réelles, faux Roblox et bouchons du banc a98
-- (harness.luau), services des commandes bouchés (ils notent leurs appels). Jeu publié (STUDIO = false, sans Config/GameEnv :
-- « PROD » quand AdminProdSafety est allumé). Attentes en littéraux, jamais recalculées avec le code testé.
local Services = game.Services
local Shared = ReplicatedStorage.Shared

ABUSE_CALLS = {}
ANNOUNCE_CALLS = {}
TITLE_CALLS = {}
TARGET_CALLS = {}
for _, name in { "EventService", "FeedbackService", "NightCycleService", "ArmoredVanService" } do
	if Services:FindFirstChild(name) == nil then
		local stub = node("ModuleScript", name, Services)
		stub._value = {
			Launch = function() return false, "stub" end,
			Stop = function() return false, "stub" end,
			GetPhase = function() return "Day" end,
			IsActive = function() return false end,
		}
	end
end
node("ModuleScript", "AdminAbuseService", Services)._value = {
	Command = function(admin, text, value, text2, here)
		table.insert(ABUSE_CALLS, { admin = admin, text = text, value = value, text2 = text2, here = here })
		return true, "abuse ok"
	end,
}
node("ModuleScript", "AdminAnnounceService", Services)._value = {
	Command = function(admin, text, value, here)
		table.insert(ANNOUNCE_CALLS, { admin = admin, text = text, value = value, here = here })
		return true, "announce ok"
	end,
}
node("ModuleScript", "PlayerTitleService", Services)._value = {
	AdminGrant = function(player, id)
		table.insert(TITLE_CALLS, { player = player, id = id, kind = "Grant" })
		return true, nil
	end,
	AdminClearGranted = function(player)
		table.insert(TITLE_CALLS, { player = player, kind = "ClearGranted" })
		return true, nil
	end,
}
node("ModuleScript", "AdminTargetService", Services)._value = {
	Command = function(admin, id, target, value, text)
		table.insert(TARGET_CALLS, { admin = admin, id = id, target = target, value = value, text = text })
		return true, "cleared"
	end,
}
do
	local config = Shared.Config
	for _, name in { "LiveEvents", "Boosts", "Weight", "Tools", "Disguise" } do
		if config:FindFirstChild(name) == nil then
			local m = node("ModuleScript", name, config)
			m._key = "shared/Config/" .. name .. ".luau"
		end
	end
	node("ModuleScript", "AdminTarget", config)._value = { ClearText = "Clear", TitleAttribute = "AdminGivenTitle" }
	local itemWeight = node("ModuleScript", "ItemWeight", Shared)
	itemWeight._key = "shared/ItemWeight.luau"
	local find = node("ModuleScript", "Find", node("Folder", "Contract", Shared))
	find._value = { inMap = function() return true end }
end
-- Bouchons de DataService et StatsService complétés (le banc a98 ne connaît pas SpendCash ni Refresh).
local dataStub = Services.DataService._value
dataStub.SpendCash = function(p, n)
	local d = DATA[p]
	if d == nil or type(n) ~= "number" or n < 0 or d.Cash < n then
		return false
	end
	d.Cash -= n
	note("SpendCash", p, n)
	return true
end
Services.StatsService._value.Refresh = function(p)
	note("StatsRefresh", p)
end
INCOME = {}
Services.DisplayService._value.GetIncome = function(p)
	return INCOME[p] or 0
end

local sss = { GetAttribute = function() return nil end }
local baseGetService = game.GetService
function game.GetService(self, name)
	if name == "ServerScriptService" then
		return sss
	elseif name == "DataStoreService" then
		return { GetDataStore = function() return { UpdateAsync = function() end } end }
	end
	return baseGetService(self, name)
end
function game.BindToClose() end
game.JobId = "job-adminv5"

local ORIGINAL_FEATURES = SOURCES["shared/Config/Features.luau"]
local ORIGINAL_ADMIN = SOURCES["shared/Config/Admin.luau"]
local function boot(v5: boolean, safety: boolean, smallFloors: boolean?)
	-- Bornes de faute de frappe : planchers abaissés pour les essayer sous MaxAmount (1e15 dans ce banc, table 1).
	SOURCES["shared/Config/Admin.luau"] = if smallFloors
		then (string.gsub((string.gsub(ORIGINAL_ADMIN, "CashFloor = 1e15", "CashFloor = 1e6")), "SpeedFloor = 1e12", "SpeedFloor = 1e6"))
		else ORIGINAL_ADMIN
	local text = ORIGINAL_FEATURES
	text = string.gsub(text, "\tAdminPanelV5 = %a+", "\tAdminPanelV5 = " .. tostring(v5))
	text = string.gsub(text, "\tAdminPanelV5Dev = %a+", "\tAdminPanelV5Dev = false")
	text = string.gsub(text, "\tAdminProdSafety = %a+", "\tAdminProdSafety = " .. tostring(safety))
	text = string.gsub(text, "\tAdminProdSafetyDev = %a+", "\tAdminProdSafetyDev = false")
	SOURCES["shared/Config/Features.luau"] = text
	cache[Shared.Config.Features] = nil
	cache[Shared.Config.Admin] = nil
	table.clear(ABUSE_CALLS)
	table.clear(ANNOUNCE_CALLS)
	table.clear(TITLE_CALLS)
	table.clear(TARGET_CALLS)
	table.clear(LOGS)
	return loadAdmin()
end

STUDIO = false
RANKS = { Owner = 255 }
local owner = newPlayer("Owner")
owner.GetRankInGroupAsync = function() return 255 end
local guest = newPlayer("Guest")
guest.GetRankInGroupAsync = function() return 0 end
local victim = newPlayer("Victim")
victim.GetRankInGroupAsync = function() return 0 end

-- Profil de la cible : chaque poste a une valeur à lui.
local function seed(p)
	local d = DATA[p]
	d.Cash = 5000
	d.Stats.Speed = 300
	d.Upgrades.Treadmill = 7
	d.Upgrades.DisplaySlots = 9
	d.Items = { a = { Id = "Z1_Thing" }, b = { Id = "Z1_Other" } }
	d.Purchases = { ["p-1"] = 123 }
end
local function snapshot(p)
	local d = DATA[p]
	local items = 0
	for _ in d.Items do
		items += 1
	end
	return { cash = d.Cash, speed = d.Stats.Speed, treadmill = d.Upgrades.Treadmill, slots = d.Upgrades.DisplaySlots, items = items, purchase = d.Purchases["p-1"] }
end
local function reply()
	local r = lastReply()
	return if r then r[2] else nil, if r then r[3] else nil
end
local function deniedFor(name)
	for _, l in LOGS do
		if string.find(l, name .. " (", 1, true) and string.find(l, "n'est pas admin", 1, true) then
			return true
		end
	end
	return false
end

local Admin = requireShared("Shared.Config.Admin")
local OFF = "Admin panel v5 is off (Features.AdminPanelV5)."

check("K1 Config/Admin : commande AdminAbuseHere (section AdminAbuse, sans cible)", Admin.ById.AdminAbuseHere ~= nil and Admin.ById.AdminAbuseHere.Section == "AdminAbuse" and Admin.ById.AdminAbuseHere.Target == false)
check("K2 Config/Admin : commande ResetStat (cible)", Admin.ById.ResetStat ~= nil and Admin.ById.ResetStat.Target == true)
check("K3 ResetStat absente de la liste blanche de PROD", table.find(Admin.ProdSafety.Allowed, "ResetStat") == nil)
check("K4 GiveCash et GiveSpeed toujours absentes de la liste blanche de PROD", table.find(Admin.ProdSafety.Allowed, "GiveCash") == nil and table.find(Admin.ProdSafety.Allowed, "GiveSpeed") == nil)

-- Coupé : le panneau d'avant ----------------------------------------------------------------------------------------------------
do
	boot(false, false)
	seed(victim)
	fire(owner, "AdminAbuseHere", nil, 2, "Luck", "6")
	local ok, msg = reply()
	check("OFF1 AdminAbuseHere refusée coupé", ok == false and msg == OFF and #ABUSE_CALLS == 0, msg)
	fire(owner, "ResetStat", victim, nil, "Cash", "RESET")
	ok, msg = reply()
	check("OFF2 ResetStat refusée coupé, rien ne change", ok == false and msg == OFF and DATA[victim].Cash == 5000, msg)
	HANDLERS.AdminAnnounce(owner, "Hello", 8, true)
	ok, msg = reply()
	check("OFF3 annonce « ce serveur » refusée coupé (jamais envoyée à tous les serveurs)", #ANNOUNCE_CALLS == 0 and ok == false and msg == OFF, msg)
	HANDLERS.AdminAnnounce(owner, "Hello", 8)
	check("OFF3b annonce sans portée : comme avant", #ANNOUNCE_CALLS == 1 and ANNOUNCE_CALLS[1].here == nil)
	fire(owner, "AdminAbuse", nil, 2, "Luck", "6")
	check("OFF4 AdminAbuse comme avant (sans here)", #ABUSE_CALLS == 1 and ABUSE_CALLS[1].here == nil and ABUSE_CALLS[1].text == "Luck")
end

-- Allumé : un non-admin est refusé partout --------------------------------------------------------------------------------------
do
	boot(true, false)
	seed(victim)
	local before = #REPLIES
	fire(guest, "AdminAbuseHere", nil, 2, "Luck", "6")
	check("N1 non-admin : AdminAbuseHere ignorée (aucun appel, aucune réponse)", #ABUSE_CALLS == 0 and #REPLIES == before and deniedFor("Guest"))
	fire(guest, "ResetStat", victim, nil, "Cash", "RESET")
	check("N2 non-admin : ResetStat ignorée, l'argent reste", DATA[victim].Cash == 5000 and #REPLIES == before)
	HANDLERS.AdminAnnounce(guest, "Hello", 8, true)
	check("N3 non-admin : annonce de ce serveur ignorée", #ANNOUNCE_CALLS == 0 and #REPLIES == before)
	fire(guest, "AdminAbuseHere", nil, 2, "StopAll")
	check("N4 non-admin : arrêt de ce serveur ignoré", #ABUSE_CALLS == 0)
end

-- Allumé : les arguments --------------------------------------------------------------------------------------------------------
do
	boot(true, false)
	seed(victim)
	fire(owner, "AdminAbuseHere", nil, 2, "Luck", "6")
	local call = ABUSE_CALLS[1]
	check("A1 AdminAbuseHere : AdminAbuseService.Command avec here = true", call ~= nil and call.here == true and call.text == "Luck" and call.value == 2 and call.text2 == "6")
	fire(owner, "AdminAbuse", nil, 3, "Cash", "10")
	check("A2 AdminAbuse : sans here (tous les serveurs)", ABUSE_CALLS[2] ~= nil and ABUSE_CALLS[2].here == nil)
	HANDLERS.AdminAnnounce(owner, "Hello", 8, true)
	HANDLERS.AdminAnnounce(owner, "Hello all", 8)
	check("A3 annonce : here = true pour THIS SERVER, rien sinon", #ANNOUNCE_CALLS == 2 and ANNOUNCE_CALLS[1].here == true and ANNOUNCE_CALLS[2].here == nil)
	local reason = fire(owner, "AdminAbuseHere", nil, -1, "Luck", "6")
	check("A4 multiplicateur négatif : refusé par la forme du remote", reason ~= nil and #ABUSE_CALLS == 2, reason)
	reason = fire(owner, "ResetStat", victim, nil, string.rep("x", 70), "RESET")
	check("A5 poste trop long : refusé par la forme du remote", reason ~= nil and DATA[victim].Cash == 5000, reason)
	fire(owner, "ResetStat", victim, nil, "Gold", "RESET")
	local ok, msg = reply()
	check("A6 poste inconnu : refusé, rien ne change", ok == false and msg == "Unknown reset." and DATA[victim].Cash == 5000, msg)
	fire(owner, "ResetStat", victim, nil, "Cash")
	ok, msg = reply()
	check("A7 sans confirmation : refusé", ok == false and msg == "Type RESET to confirm." and DATA[victim].Cash == 5000, msg)
	fire(owner, "ResetStat", victim, nil, "Cash", "reset")
	ok, msg = reply()
	check("A8 confirmation en minuscules : refusé", ok == false and DATA[victim].Cash == 5000, msg)
	fire(owner, "ResetStat", nil, nil, nil, "RESET")
	ok, msg = reply()
	check("A9 sans poste : refusé", ok == false and msg == "Unknown reset.", msg)
	removePlayer(guest)
	fire(owner, "ResetStat", guest, nil, "Cash", "RESET")
	ok, msg = reply()
	check("A10 cible partie : refusé", ok == false and msg == "That player is not on this server.", msg)
end

-- Allumé : un RESET ne touche que le poste choisi, et seulement la cible -------------------------------------------------------
do
	boot(true, false)
	seed(victim)
	seed(owner)
	fire(owner, "ResetStat", victim, nil, "Cash", "RESET")
	local ok, msg = reply()
	local v = snapshot(victim)
	check("R1 RESET cash : accepté", ok == true and msg == "Victim: Cash reset", msg)
	check("R2 RESET cash : l'argent à 0", v.cash == 0, v.cash)
	check("R3 RESET cash : vitesse, machine, présentoirs, objets et achats Robux inchangés", v.speed == 300 and v.treadmill == 7 and v.slots == 9 and v.items == 2 and v.purchase == 123)
	local o = snapshot(owner)
	check("R4 RESET cash : l'admin n'est pas touché", o.cash == 5000 and o.speed == 300)
	check("R5 RESET cash : aucun titre ni boost retiré", #TITLE_CALLS == 0 and #TARGET_CALLS == 0)
	fire(owner, "ResetStat", victim, nil, "Cash", "RESET")
	check("R6 RESET cash à 0 : accepté sans rien dépenser", lastReply()[2] == true and DATA[victim].Cash == 0)

	seed(victim)
	fire(owner, "ResetStat", victim, nil, "Speed", "RESET")
	v = snapshot(victim)
	check("R7 RESET speed : la vitesse seule", lastReply()[2] == true and v.speed == 0 and v.cash == 5000 and v.treadmill == 7 and v.slots == 9 and v.items == 2)
	check("R8 RESET speed : vitesse recalculée (StatsService.Refresh)", #called("StatsRefresh") >= 1)

	seed(victim)
	fire(owner, "ResetStat", victim, nil, "Base", "RESET")
	v = snapshot(victim)
	check("R9 RESET base : machine et présentoirs à 0, le reste inchangé", lastReply()[2] == true and v.treadmill == 0 and v.slots == 0 and v.cash == 5000 and v.speed == 300 and v.items == 2)

	seed(victim)
	victim:SetAttribute("AdminGivenTitle", "Owner")
	fire(owner, "ResetStat", victim, nil, "Titles", "RESET")
	v = snapshot(victim)
	check("R10b RESET titres : l'attribut AdminGivenTitle de la cible est retiré", victim:GetAttribute("AdminGivenTitle") == nil)
	check("R10 RESET titres : PlayerTitleService.AdminClearGranted(cible) (titre choisi gardé)", #TITLE_CALLS == 1 and TITLE_CALLS[1].player == victim and TITLE_CALLS[1].kind == "ClearGranted")
	check("R11 RESET titres : argent, vitesse, niveaux inchangés", v.cash == 5000 and v.speed == 300 and v.treadmill == 7)

	fire(owner, "ResetStat", victim, nil, "Boosts", "RESET")
	local ids = {}
	for _, c in TARGET_CALLS do
		table.insert(ids, c.id .. ":" .. tostring(c.text) .. ":" .. c.target.Name)
	end
	check("R12 RESET boosts : MegaLuck, MegaLock, MegaForce retirés de la cible", table.concat(ids, ",") == "MegaLuck:Clear:Victim,MegaLock:Clear:Victim,MegaForce:Clear:Victim", table.concat(ids, ","))
	check("R13 RESET boosts : argent inchangé", DATA[victim].Cash == 5000)

	fire(owner, "ResetStat", victim, nil, "Profile", "RESET")
	check("R14 RESET profil : comme ResetProfile (renvoyé du serveur)", lastReply()[2] == true and victim._kicked ~= nil)
end

-- PROD (AdminProdSafety allumé) : rien de plus n'est permis --------------------------------------------------------------------
do
	local service = boot(true, true)
	local target = newPlayer("Target")
	seed(target)
	fire(owner, "ResetStat", target, nil, "Cash", "RESET")
	local ok, msg = reply()
	check("P1 PROD : ResetStat refusée", ok == false and msg == Admin.ProdSafety.Messages.Refused and DATA[target].Cash == 5000, msg)
	fire(owner, "GiveCash", target, 100)
	ok, msg = reply()
	check("P2 PROD : don d'argent refusé à un admin par le seul rang du groupe", ok == false and msg == Admin.ProdSafety.Messages.Refused and DATA[target].Cash == 5000, msg)
	fire(owner, "GiveSpeed", target, 100)
	ok, msg = reply()
	check("P3 PROD : don de vitesse refusé à un admin par le seul rang du groupe", ok == false and DATA[target].Stats.Speed == 300, msg)
	fire(owner, "AdminAbuseHere", nil, 2, "Luck", "6")
	ok, msg = reply()
	check("P4 PROD : AdminAbuseHere permise (le service décide)", ok == true and #ABUSE_CALLS == 1 and ABUSE_CALLS[1].here == true, msg)
	local queue = service.PeekLog()
	local found = false
	for _, e in queue do
		if e.cmd == "AdminAbuseHere" and e.by == "Owner" then
			found = true
		end
	end
	check("P5 PROD : AdminAbuseHere au journal", found)
	-- Cantin 14/12 : don d'argent et de vitesse permis en PROD à un admin de Admin.UserIds (296770611, IRONIX01).
	local listed = newPlayer("IRONIX01")
	listed.UserId = 296770611
	fire(listed, "GiveCash", target, 100)
	ok, msg = reply()
	check("P6 PROD : don d'argent accepté pour un admin de la liste", ok == true and DATA[target].Cash == 5100, msg)
	fire(listed, "GiveSpeed", target, 50)
	ok, msg = reply()
	check("P7 PROD : don de vitesse accepté pour un admin de la liste", ok == true and DATA[target].Stats.Speed == 350, msg)
	local gifts = 0
	for _, e in service.PeekLog() do
		if (e.cmd == "GiveCash" or e.cmd == "GiveSpeed") and e.by == "IRONIX01" and e.ok == true and e.tuid == target.UserId then
			gifts += 1
		end
	end
	check("P8 PROD : chaque don au journal (qui, cible, accepté)", gifts == 2, gifts)
	local intruder = newPlayer("Intruder")
	intruder.GetRankInGroupAsync = function() return 0 end
	local before = #REPLIES
	fire(intruder, "GiveCash", target, 100)
	check("P9 PROD : don refusé pour un non-admin (aucun effet, aucune réponse)", DATA[target].Cash == 5100 and #REPLIES == before and deniedFor("Intruder"))
	fire(listed, "GiveCash", target, 0.5)
	ok, msg = reply()
	check("P10 PROD : montant sous 1 refusé par le serveur", ok == false and DATA[target].Cash == 5100, msg)
	local reason = fire(listed, "GiveCash", target, 1e40)
	check("P11 PROD : montant au-dessus de la borne refusé (forme du remote)", reason ~= nil and DATA[target].Cash == 5100, reason)
	fire(listed, "SetTreadmill", target, 3)
	ok, msg = reply()
	check("P12 PROD : le reste reste refusé (niveau de machine)", ok == false and msg == Admin.ProdSafety.Messages.Refused and DATA[target].Upgrades.Treadmill == 7, msg)
	fire(listed, "ResetStat", target, nil, "Cash", "RESET")
	ok = reply()
	check("P13 PROD : ResetStat refusée même pour un admin de la liste", ok == false and DATA[target].Cash == 5100)
end

-- PROD, panneau v5 coupé : les dons restent refusés comme avant ------------------------------------------------------------------
do
	boot(false, true)
	local target = newPlayer("Target2")
	seed(target)
	local listed = newPlayer("IRONIX01b")
	listed.UserId = 296770611
	fire(listed, "GiveCash", target, 100)
	local ok, msg = reply()
	check("P14 PROD, panneau v5 coupé : don d'argent refusé (comme avant)", ok == false and msg == Admin.ProdSafety.Messages.Refused and DATA[target].Cash == 5000, msg)
end

-- Sans PROD, AdminAbuseHere va aussi au journal (comme AdminAbuse) ---------------------------------------------------------------
do
	local service = boot(true, false)
	fire(owner, "AdminAbuseHere", nil, 2, "Luck", "6")
	local found = false
	for _, e in service.PeekLog() do
		if e.cmd == "AdminAbuseHere" then
			found = true
		end
	end
	check("J1 AdminAbuseHere au journal, même sans AdminProdSafety", found)
	local target = newPlayer("Target3")
	seed(target)
	fire(owner, "GiveCash", target, 10)
	local ok, msg = reply()
	check("J2a PROD réelle, AdminProdSafety coupé : don refusé à un admin par le seul rang du groupe", ok == false and msg == Admin.ProdSafety.Messages.Refused and DATA[target].Cash == 5000, msg)
	fire(owner, "GiveSpeed", target, 10)
	ok = reply()
	check("J2b idem pour la vitesse", ok == false and DATA[target].Stats.Speed == 300)
	local listed = newPlayer("IRONIX01j")
	listed.UserId = 296770611
	fire(listed, "GiveCash", target, 10)
	local gift = false
	for _, e in service.PeekLog() do
		if e.cmd == "GiveCash" and e.tuid == target.UserId and e.ok == true then
			gift = true
		end
	end
	check("J2 don d'argent d'un admin de la liste : accepté et au journal sur un serveur PROD, même sans AdminProdSafety", gift and DATA[target].Cash == 5010)
	fire(owner, "ResetStat", target, nil, "Speed", "RESET")
	local reset = false
	for _, e in service.PeekLog() do
		if e.cmd == "ResetStat" and e.tuid == target.UserId and e.ok == true then
			reset = true
		end
	end
	check("J3 RESET d'un poste au journal", reset)
end

-- Bornes de faute de frappe (panneau v5 ; planchers 1e6 ici, 1e15 et 1e12 dans le jeu) ----------------------------------------
do
	boot(true, false, true)
	local giver = newPlayer("IRONIX01c")
	giver.UserId = 296770611
	local rich = newPlayer("Rich")
	seed(rich)
	INCOME[rich] = 1e4
	fire(giver, "GiveCash", rich, 2e7)
	local ok, msg = reply()
	check("C1 argent : 2e7 > 1 000 × 1e4 $/s : refusé (faute de frappe)", ok == false and DATA[rich].Cash == 5000 and string.find(msg, "typo", 1, true) ~= nil, msg)
	fire(giver, "GiveCash", rich, 1e7)
	check("C2 argent : 1e7 = 1 000 × 1e4 $/s : accepté", reply() == true and DATA[rich].Cash == 5000 + 1e7)
	local poor = newPlayer("Poor")
	seed(poor)
	fire(giver, "GiveCash", poor, 2e6)
	check("C3 argent sans revenu : au-dessus du plancher (1e6) refusé", reply() == false and DATA[poor].Cash == 5000)
	fire(giver, "GiveCash", poor, 1e6)
	check("C4 argent sans revenu : le plancher passe", reply() == true and DATA[poor].Cash == 5000 + 1e6)
	fire(giver, "GiveSpeed", poor, 2e6)
	check("C5 vitesse 300 : 2e6 > plancher (1e6) refusé", reply() == false and DATA[poor].Stats.Speed == 300)
	DATA[poor].Stats.Speed = 1e6
	fire(giver, "GiveSpeed", poor, 5e6)
	check("C6 vitesse 1e6 : 5e6 ≤ 10 × 1e6 accepté", reply() == true and DATA[poor].Stats.Speed == 6e6)
	fire(giver, "GiveSpeed", poor, 6e7)
	check("C7 vitesse 6e6 : 6e7 = 10 × 6e6 accepté, 6e7 + 1 non", reply() == true and DATA[poor].Stats.Speed == 6.6e7)
	DATA[poor].Stats.Speed = 1152921504606846976 -- 2^60
	fire(giver, "GiveSpeed", poor, 1)
	local okInexact, msgInexact = reply()
	check("C8 au-delà de 2^53 : un don qui se perdrait dans l'arrondi est refusé", okInexact == false and msgInexact == "Speed too big for an exact gift." and DATA[poor].Stats.Speed == 1152921504606846976, msgInexact)
	fire(giver, "GiveSpeed", poor, 1024)
	check("C9 au-delà de 2^53 : un don exact passe", reply() == true and DATA[poor].Stats.Speed == 1152921504606848000)
	boot(false, false, true)
	fire(giver, "GiveCash", rich, 1e9)
	check("C10 panneau v5 coupé : pas de borne de plus (comme avant)", reply() == true and DATA[rich].Cash == 5000 + 1e7 + 1e9)
end

print(`banc adminv5 A : {CHECKS} vérification(s), {FAILS} échec(s)`)

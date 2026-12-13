-- Banc adminv6, partie S (L-857 onglet 5) : les lignes remplies par un préréglage partent par la commande AdminAbuse d'avant ;
-- le vrai AdminAbuseService les revalide (admin de la liste, bornes). Faux MessagingService et MemoryStore de fauxserveur.luau.
local FEATURES = { AdminAbuse = false, AdminAbuseDev = true, AdminPanelV5 = false, AdminPanelV5Dev = true }
local srv = newServer({ studio = false, jobId = "job-abuse", features = FEATURES, isDev = true })
local Abuse = srv.load("AdminAbuseService")
local AdminAbuse = srv.config("AdminAbuse")
local owner = srv.newPlayer("Ironix", 296770611)
local guest = srv.newPlayer("Guest", 42)
local okAll, refusedGuest = true, true
for _, preset in AdminAbuse.BoostPresets do
	for _, entry in preset.Boosts do
		local ok, msg = Abuse.Command(guest, entry.Boost, entry.Factor, tostring(entry.Minutes))
		if ok or msg ~= "Admin abuse: listed admins only." then
			refusedGuest = false
		end
		ok, msg = Abuse.Command(owner, entry.Boost, entry.Factor, tostring(entry.Minutes), true)
		if not ok then
			okAll = false
			print("  refusé : " .. preset.Id .. " " .. entry.Boost .. " " .. tostring(msg))
		end
	end
end
check("S1 non-admin : chaque ligne d'un préréglage refusée par le serveur", refusedGuest)
check("S2 admin de la liste : chaque ligne d'un préréglage acceptée (THIS SERVER)", okAll)
local ok, msg = Abuse.Command(owner, "Luck", 101, "60", true)
check("S3 la même commande hors bornes (×101) : refusée", ok == false, msg)
results("S")

--!nocheck
-- Banc ref1712-rtbf, partie « lecture » (lot REF-1712, D5 clés de sauvegarde, Features.RtbfKeysFix) : quels fichiers lisent
-- l'interrupteur, et le profil d'un joueur n'en dépend pas. SOURCES : tous les .luau de la copie (posé par run.sh). Lignes de
-- code lues sans leurs commentaires « -- … ». Attentes en littéraux.
--   K1  RtbfKeysFix lu seulement par FeedbackService, AdminService, AdminPanelService, AdminTitlesService (journaux partagés) ;
--   K2  profil : DataService, OfflineService, classements (WeeklyLeaderboardService, LeaderboardService) et Types/Profile ne
--       le lisent pas ; la clé du profil reste « Player_<UserId> » dans la DataStore « PlayerData » ;
--   K3  les quatre lecteurs n'écrivent que Feedback_v1, AdminLog_v1 (et AdminWeeklyTitles_v1 pour les titres), jamais la
--       DataStore des profils.
local total, failed = 0, 0
local function check(cond, label)
	total += 1
	if cond then
		if VERBOSE then
			print("  ok   " .. label)
		end
	else
		failed += 1
		print("  ÉCHEC " .. label)
	end
end
local function code(text)
	local out = {}
	for line in string.gmatch(text .. "\n", "([^\n]*)\n") do
		local cut = string.find(line, "--", 1, true)
		table.insert(out, if cut then string.sub(line, 1, cut - 1) else line)
	end
	return table.concat(out, "\n")
end
local CODE = {}
for key, text in SOURCES do
	CODE[key] = code(text)
end

local readers = {}
for key, text in CODE do
	if key ~= "shared/Config/Features.luau" and key ~= "shared/Config/LiveFeatures.luau" and key ~= "shared/Config/Admin.luau"
		and (string.find(text, "%f[%w]RtbfKeysFix%f[^%w]") or string.find(text, "%f[%w]RtbfKeysFixDev%f[^%w]")) then
		table.insert(readers, key)
	end
end
table.sort(readers)
check(table.concat(readers, ", ") == "server/Services/AdminPanelService.luau, server/Services/AdminService.luau, server/Services/AdminTitlesService.luau, server/Services/FeedbackService.luau",
	`K1 RtbfKeysFix lu seulement par les journaux partagés (lu par : {table.concat(readers, ", ")})`)

for _, key in { "server/Services/DataService.luau", "server/Services/OfflineService.luau", "server/Services/WeeklyLeaderboardService.luau", "server/Services/LeaderboardService.luau", "shared/Types/Profile.luau" } do
	local text = CODE[key]
	check(text ~= nil and string.find(text, "Rtbf", 1, true) == nil and string.find(text, "Feedback_v1", 1, true) == nil and string.find(text, "AdminLog_v1", 1, true) == nil,
		`K2 {key} : présent, ne lit ni RtbfKeysFix ni les journaux partagés`)
end
check(string.find(CODE["server/Services/DataService.luau"] or "", "\tlocal key = `Player_{player.UserId}`\n", 1, true) ~= nil, "K2 clé du profil : Player_<UserId> (DataService.loadProfile)")
check(string.find(CODE["shared/Config/Balance.luau"] or "", "StoreName = \"PlayerData\"", 1, true) ~= nil, "K2 DataStore des profils : PlayerData (Config/Balance)")

for _, key in { "server/Services/FeedbackService.luau", "server/Services/AdminService.luau", "server/Services/AdminPanelService.luau", "server/Services/AdminTitlesService.luau" } do
	local text = CODE[key] or ""
	check(string.find(text, "PlayerData", 1, true) == nil and string.find(text, "StartSessionAsync", 1, true) == nil and string.find(text, "Player_", 1, true) == nil,
		`K3 {key} : ni la DataStore des profils, ni une session de profil, ni une clé Player_`)
end
check(string.find(CODE["shared/Config/Feedback.luau"] or "", "\"Feedback_v1\"", 1, true) ~= nil and string.find(CODE["shared/Config/Admin.luau"] or "", "LogStore = \"AdminLog_v1\"", 1, true) ~= nil,
	"K3 journaux partagés : Feedback_v1 et AdminLog_v1")

print(`banc ref1712-rtbf lecture : {total} vérification(s), {failed} échec(s)`)

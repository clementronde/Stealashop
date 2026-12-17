-- Banc ref1712-rtbf, partie « anciennes clés, journal admin » (lot REF-1712, D5). Lu APRÈS le test J du banc rtbf (vrai
-- AdminService, harnais a98, boot(), scenario(), DS, DAY), sans sa ligne de bilan. Données de la PROD d'avant (clés de jour
-- d'AdminLog_v1 écrites avec by, uid, target, tuid) déjà là quand l'interrupteur s'allume :
--   B1 les lignes d'avant de la clé du jour restent telles quelles (champs et ordre), Lost gardé ; la tentative du non-admin
--      s'y ajoute, anonyme ; les lignes des admins vont dans leurs clés User_<UserId> ;
--   B2 une clé de jour plus ancienne n'est jamais réécrite ; aucune autre clé que le jour, User_1, User_2 ;
--   B3 coupé : la clé du jour seule, lignes d'avant gardées, comme avant.
-- Attentes en littéraux.
local OLDDAY = "2026-12-01"
local function oldLines()
	return {
		{ t = 100, by = "Owner", uid = 1, cmd = "GiveItem", args = "", ok = true, msg = "Gave X to VictimPlayer", job = "j-old", env = "PROD", target = "VictimPlayer", tuid = 3 },
		{ t = 101, by = "Boss", uid = 2, cmd = "Announce", args = "", ok = true, msg = "m", job = "j-old", env = "PROD" },
	}
end
local function sameLine(a, b)
	if a == nil or b == nil then
		return false
	end
	for _, k in { "t", "by", "uid", "cmd", "args", "ok", "msg", "job", "env", "target", "tuid" } do
		if a[k] ~= b[k] then
			return false
		end
	end
	return true
end
for _, rtbf in { true, false } do
	local tag = if rtbf then "allumé" else "coupé"
	local service = boot(rtbf)
	DS.AdminLog_v1 = DS.AdminLog_v1 or {}
	DS.AdminLog_v1[DAY] = { Entries = oldLines(), Lost = 3, Trimmed = 0 }
	DS.AdminLog_v1[OLDDAY] = { Entries = oldLines(), Lost = 0, Trimmed = 0 }
	scenario(service)
	local store = DS.AdminLog_v1
	local day = store[DAY]
	local ref = oldLines()
	check(`B1 {tag} : lignes d'avant de la clé du jour gardées telles quelles`, day ~= nil and sameLine(day.Entries[1], ref[1]) and sameLine(day.Entries[2], ref[2]), day and #day.Entries)
	check(`B1 {tag} : Lost d'avant gardé (3)`, day ~= nil and day.Lost == 3, day and day.Lost)
	local old = store[OLDDAY]
	check(`B2 {tag} : clé de jour plus ancienne intacte`, old ~= nil and #old.Entries == 2 and sameLine(old.Entries[1], ref[1]) and sameLine(old.Entries[2], ref[2]) and old.Lost == 0)
	local written = {}
	for _, call in DS_CALLS do
		if call.store == "AdminLog_v1" then
			written[call.key] = true
		end
	end
	local keys = {}
	for key in written do
		table.insert(keys, key)
	end
	table.sort(keys)
	if rtbf then
		check("B1 allumé : 3 lignes dans la clé du jour (2 d'avant, 1 tentative anonyme)", #day.Entries == 3 and day.Entries[3].na == true and day.Entries[3].uid == nil and day.Entries[3].by == nil, #day.Entries)
		check("B1 allumé : lignes des admins dans User_1 et User_2", store["User_1"] ~= nil and store["User_2"] ~= nil)
		local want = { DAY, "User_1", "User_2" }
		table.sort(want)
		check("B2 allumé : écrit seulement le jour, User_1, User_2", table.concat(keys, ",") == table.concat(want, ","), table.concat(keys, ","))
	else
		check("B3 coupé : 6 lignes dans la clé du jour (2 d'avant, 4 nouvelles), comme avant", #day.Entries == 6, #day.Entries)
		check("B3 coupé : écrit seulement la clé du jour", table.concat(keys, ",") == DAY, table.concat(keys, ","))
	end
end

print(`banc ref1712-rtbf anciennes-journal : {CHECKS} vérification(s), {FAILS} échec(s)`)

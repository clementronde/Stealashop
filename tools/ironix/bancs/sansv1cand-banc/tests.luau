-- Banc sansv1cand (Cantin 14/12 : profil « V1 candidate » supprimé) : sans le profil, chaque environnement lit exactement
-- ce qu'il lisait avant. Référence relevée sur la base 5f4de7f7 (profil encore là, aucun profil demandé) et écrite en
-- littéraux dans reference.tsv ; le banc ne recalcule rien avec le code qu'il teste.
-- Mesuré, monde par monde (serveur et client, `game` userdata, faux ConfigService) :
--   F|<X>   pour chaque interrupteur de Config/Features : LiveFeatures.On et Source côté serveur et côté client, dans
--           DEV publié, TEST, LAB, PROD, Studio (place DEV), Studio hors ligne (GameId 0), DEV publié sans ConfigService ;
--   V|...   Config/ProductIds (IsDev, IsTest, PurchasesDisabled, PurchasesCut, InStudio, PurchasesBlocked, Pick),
--           Config/Monetization (PurchasesDisabled, Luck3OnHold, caisse, PurchasesBlocked), Config/Economy et
--           Shared/EconomyProfile, Config/Disguise, Config/Potions, Config/SkillTree, Status de LiveFeatures ;
--   C|...   clés Feature_X de ConfigService au démarrage, puis à chaud (Hot et hors Hot), commande d'admin (DEV, PROD) ;
--   P|...   client qui n'a pas encore l'état du serveur, puis l'a reçu : attente, achats fermés (DEV, TEST, PROD, Studio).
-- Interrupteur renommé (RENAMED) : sa ligne de référence est comparée sous son nouveau nom. Interrupteur absent de la
-- référence (ajouté après la base) : listé, pas compté. RELEVE = true : imprime la mesure (lignes « R\t<clé>\t<valeur> »).

local RENAMED = { V1CandidatePurchases = "DevPublishedPurchases" }
local RENAMED_BACK = {}
for old, new in RENAMED do
	RENAMED_BACK[new] = old
end

local M = {} -- clé -> valeur (texte)
local function put(key, value)
	M[key] = tostring(value)
end

local function letter(source)
	return string.sub(tostring(source), 1, 1)
end

local function boolText(b)
	return if b == true then "1" elseif b == false then "0" else "?"
end

local function pendingOf(live)
	local fn = live.ServerPending or live.LaunchPending
	if fn == nil then
		return "absent"
	end
	return boolText(fn())
end

local function both(a, b)
	return tostring(a) .. " / " .. tostring(b)
end

local function blockedText(fn)
	local ok, blocked, why = pcall(fn)
	if not ok then
		return "erreur " .. tostring(blocked)
	end
	return boolText(blocked) .. "/" .. tostring(why)
end

local SCENARIOS = {
	{ id = "DEV", gameId = DEV_GAME_ID, studio = false, cfg = "ok" },
	{ id = "TEST", gameId = TEST_GAME_ID, studio = false, cfg = "ok" },
	{ id = "LAB", gameId = LAB_GAME_ID, studio = false, cfg = "ok" },
	{ id = "PROD", gameId = PROD_GAME_ID, studio = false, cfg = "ok" },
	{ id = "STUDIO", gameId = DEV_GAME_ID, studio = true, cfg = "ok" },
	{ id = "STUDIO0", gameId = 0, studio = true, cfg = nil },
	{ id = "DEVERR", gameId = DEV_GAME_ID, studio = false, cfg = "error" },
}

local function makeWorld(sc, values, hold)
	local cfg = if sc.cfg ~= nil then fakeConfigService(sc.cfg, values or {}) else nil
	local world = newWorld({ gameId = sc.gameId, studio = sc.studio, configService = cfg, client = true, holdClient = hold, patch = sc.patch })
	return world, cfg
end

local flagCells = {} -- nom -> { cellule par scénario }

for _, sc in SCENARIOS do
	local world = makeWorld(sc)
	local fs = world.features("server")
	local liveS = world.live("server")
	local fc = world.features("client")
	local liveC = world.live("client")
	local names = {}
	for name, value in fs do
		if type(value) == "boolean" then
			table.insert(names, name)
		end
	end
	table.sort(names)
	for _, name in names do
		local cell = boolText(liveS.On(name)) .. letter(liveS.Source(name)) .. boolText(liveC.On(name)) .. letter(liveC.Source(name))
		if fc[name] ~= fs[name] then
			cell ..= "!" -- client et serveur en désaccord sur la valeur brute
		end
		flagCells[name] = flagCells[name] or {}
		flagCells[name][sc.id] = cell
	end
	local pre = "V|" .. sc.id .. "|"
	for _, side in { "server", "client" } do
		local p = pre .. side .. "|"
		local PID = world.shared("Config/ProductIds", side)
		put(p .. "PID.Environment", PID.Environment)
		put(p .. "PID.IsDev", PID.IsDev)
		put(p .. "PID.IsTest", PID.IsTest)
		put(p .. "PID.PurchasesDisabled", PID.PurchasesDisabled)
		put(p .. "PID.PurchasesCut", PID.PurchasesCut)
		put(p .. "PID.InStudio", PID.InStudio)
		put(p .. "PID.PurchasesBlocked", blockedText(PID.PurchasesBlocked))
		put(p .. "PID.Pick(DoubleCash,111)", PID.Pick("DoubleCash", 111))
		put(p .. "PID.Pick(VIP,222)", PID.Pick("VIP", 222))
		local Mon = world.shared("Config/Monetization", side)
		put(p .. "Mon.PurchasesDisabled", Mon.PurchasesDisabled)
		put(p .. "Mon.Luck3OnHold", Mon.Luck3OnHold)
		put(p .. "Mon.Crate.Live", Mon.Crate.Live)
		put(p .. "Mon.PurchasesBlocked", blockedText(Mon.PurchasesBlocked))
		local Eco = world.shared("Config/Economy", side)
		put(p .. "Eco.Version", Eco.Version)
		put(p .. "Eco.IsDev", Eco.IsDev)
		put(p .. "Eco.IsTest", Eco.IsTest)
		put(p .. "Eco.WeightIncomeV2", Eco.WeightIncomeV2)
		put(p .. "Eco.ProfileKey", Eco.ProfileKey)
		put(p .. "Eco.RebirthAllowed", Eco.RebirthAllowed)
		local EP = world.shared("EconomyProfile", side)
		put(p .. "EP.ProfileVersion({})", EP.ProfileVersion({}))
		put(p .. "EP.ProfileVersion(Economy=2)", EP.ProfileVersion({ Economy = 2 }))
		put(p .. "EP.ProfileVersion(Economy=2,W=false)", EP.ProfileVersion({ Economy = 2, EconomyWeightV2 = false }))
		put(p .. "EP.ConvertMoney(1e6,1,2)", EP.ConvertMoney(1e6, 1, 2))
		put(p .. "EP.ConvertMoney(1e6,2,3)", EP.ConvertMoney(1e6, 2, 3))
		put(p .. "EP.ConvertMoney(12345,3,1)", EP.ConvertMoney(12345, 3, 1))
		put(p .. "EP.ConvertShownSpeed(100,1,3)", EP.ConvertShownSpeed(100, 1, 3))
		put(p .. "EP.ConvertSpeed(50,2,1,3)", EP.ConvertSpeed(50, 2, 1, 3))
		put(p .. "EP.BackupKeys", table.concat(EP.BackupKeys, ","))
		local Dis = world.shared("Config/Disguise", side)
		put(p .. "Disguise.On", Dis.On)
		put(p .. "Disguise.RemovedHere", Dis.RemovedHere)
		local Pot = world.shared("Config/Potions", side)
		put(p .. "Potions.On", Pot.On)
		local ST = world.shared("Config/SkillTree", side)
		put(p .. "SkillTree.LockOn", ST.LockOn())
		put(p .. "SkillTree.LockBrokenDoorOn", ST.LockBrokenDoorOn())
		local skills = {}
		for _, skill in ST.List do
			local opens = if skill.OpensWhen ~= nil then tostring(skill.OpensWhen.Id) else "-"
			table.insert(skills, `{skill.Id}:{tostring(skill.Coded)}:{tostring(skill.HiddenHere)}:{opens}`)
		end
		put(p .. "SkillTree.List", table.concat(skills, " "))
		local live = if side == "server" then liveS else liveC
		local status = live.Status()
		put(p .. "Status", `{status.side} {status.config} [{table.concat(status.overrides, ";")}] [{table.concat(status.pending, ";")}] hot={#status.hot}`)
		put(p .. "Pending", pendingOf(live))
	end
	put(pre .. "erreurs", world.logCount("", "ERROR"))
end

for name, cells in flagCells do
	local row = {}
	for _, sc in SCENARIOS do
		table.insert(row, sc.id .. "=" .. tostring(cells[sc.id]))
	end
	put("F|" .. name, table.concat(row, " "))
end

-- Clés de ConfigService (DEV publié et PROD) : au démarrage, à chaud, commande d'admin.
local WATCH = { "GuardScale", "NightGuards", "RobuxShop", "AdminAnnounceBig", "BatFreePvP", "ShopLock" }
for _, sc in { SCENARIOS[1], SCENARIOS[4] } do
	local pre = "C|" .. sc.id .. "|"
	local world, cfg = makeWorld(sc, {
		Feature_GuardScale = false,
		Feature_RobuxShop = false,
		Feature_AdminAnnounceBig = true,
		Feature_NightGuards = "oui",
	})
	world.features("server")
	world.features("client")
	local liveS, liveC = world.live("server"), world.live("client")
	local function snap(step)
		for _, name in WATCH do
			put(`{pre}{step}|{name}`, boolText(liveS.On(name)) .. letter(liveS.Source(name)) .. boolText(liveC.On(name)) .. letter(liveC.Source(name)))
		end
		local st = liveS.Status()
		put(`{pre}{step}|Status`, `{st.config} [{table.concat(st.overrides, ";")}] [{table.concat(st.pending, ";")}]`)
	end
	snap("boot")
	cfg:publish({ Feature_GuardScale = true, Feature_RobuxShop = true, Feature_NightGuards = false })
	snap("chaud")
	liveS.SetAdminRule(function(player)
		return rawget(player, "_admin") == true
	end)
	local admin = world.addPlayer("Admin", 1, true)
	local guest = world.addPlayer("Invite", 2, false)
	put(pre .. "admin|BatFreePvP=false", both(liveS.SetAdmin(admin, "BatFreePvP", false)))
	put(pre .. "admin|RobuxShop=true", both(liveS.SetAdmin(admin, "RobuxShop", true)))
	put(pre .. "invite|ShopLock=false", both(liveS.SetAdmin(guest, "ShopLock", false)))
	snap("admin")
	put(pre .. "admin|BatFreePvP=nil", both(liveS.SetAdmin(admin, "BatFreePvP", nil)))
	snap("retour")
	put(pre .. "erreurs", world.logCount("", "ERROR"))
end

-- Client sans l'état du serveur, puis avec (DEV publié, TEST, PROD, Studio) ; DEVOPEN : DEV publié dont la soupape des
-- achats est ouverte dans le fichier (achats permis) : le client sans l'état du serveur n'ouvre aucun achat (« Pending »).
local function soupape()
	local text = SOURCES["shared/Config/Features.luau"]
	for old, new in RENAMED do
		for _, name in { old, new } do
			if string.find(text, "\n\t" .. name .. " = false,", 1, true) then
				return { ["shared/Config/Features.luau"] = { { "\n\t" .. name .. " = false,", "\n\t" .. name .. " = true," } } }
			end
		end
	end
	error("soupape des achats introuvable dans Config/Features")
end
local DEVOPEN = { id = "DEVOPEN", gameId = DEV_GAME_ID, studio = false, cfg = "ok", patch = soupape() }
for _, sc in { SCENARIOS[1], SCENARIOS[2], SCENARIOS[4], SCENARIOS[5], DEVOPEN } do
	local pre = "P|" .. sc.id .. "|"
	local world = makeWorld(sc, {}, true)
	world.features("server")
	world.features("client")
	local liveC = world.live("client")
	local PID = world.shared("Config/ProductIds", "client")
	local Mon = world.shared("Config/Monetization", "client")
	put(pre .. "avant|Pending", pendingOf(liveC))
	put(pre .. "avant|PID.PurchasesBlocked", blockedText(PID.PurchasesBlocked))
	put(pre .. "avant|Mon.PurchasesBlocked", blockedText(Mon.PurchasesBlocked))
	put(pre .. "avant|PID.PurchasesDisabled", PID.PurchasesDisabled)
	world.replicate()
	put(pre .. "apres|Pending", pendingOf(liveC))
	put(pre .. "apres|PID.PurchasesBlocked", blockedText(PID.PurchasesBlocked))
	put(pre .. "apres|Mon.PurchasesBlocked", blockedText(Mon.PurchasesBlocked))
	put(pre .. "erreurs", world.logCount("", "ERROR"))
end

local keys = {}
for key in M do
	table.insert(keys, key)
end
table.sort(keys)

if RELEVE then
	for _, key in keys do
		print("R\t" .. key .. "\t" .. M[key])
	end
	return
end

-- Comparaison avec la référence de la base.
local REF = {}
local refCount = 0
for line in string.gmatch(REFERENCE, "[^\n]+") do
	local key, value = string.match(line, "^([^\t]+)\t(.*)$")
	if key ~= nil and string.sub(key, 1, 1) ~= "#" then
		REF[key] = value
		refCount += 1
	end
end
check(refCount > 1000, `référence lue ({refCount} lignes)`)

local function actualKey(refKey)
	local flag = string.match(refKey, "^F|(.+)$")
	if flag ~= nil and M[refKey] == nil and RENAMED[flag] ~= nil then
		return "F|" .. RENAMED[flag]
	end
	return refKey
end

local compared = 0
for refKey, refValue in REF do
	local key = actualKey(refKey)
	local value = M[key]
	compared += 1
	check(value == refValue, `{key} : {tostring(value)} (avant : {refValue})`)
end
local extra = {}
for _, key in keys do
	local flag = string.match(key, "^F|(.+)$")
	local refKey = if flag ~= nil and RENAMED_BACK[flag] ~= nil then "F|" .. RENAMED_BACK[flag] else key
	if REF[refKey] == nil then
		table.insert(extra, key)
	end
end
if #extra > 0 then
	print(`  hors référence (ajoutés après la base, non comptés) : {table.concat(extra, ", ")}`)
end
-- Le renommage a bien eu lieu (sinon la ligne de référence se compare sous l'ancien nom).
for old, new in RENAMED do
	check(M["F|" .. old] == nil and M["F|" .. new] ~= nil, `{old} renommé {new}`)
end
print(`  {compared} valeurs comparées à la base`)
print(`banc sansv1cand : {CHECKS} vérification(s), {FAILS} échec(s)`)

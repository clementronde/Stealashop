--!nocheck
-- Essai de sauvegarde du LAB (29/11, décidé par Cantin), étape 3 sur 4 : session2.luau.
--
-- ORDRE EXACT (une seule session Studio, celle dont placeId = 97573431489081 ; aucun autre Play en cours) :
--   1. ecrire.luau    en EDIT (Play arrêté)                                      ~10 s
--   2. Play n° 1 ; session1.luau en SERVER ; arrêter le Play n° 1                ~2 min en tout
--   3. Play n° 2 (NOUVELLE session serveur) ; attendre « [DataService] … : profil Player_<UserId> chargé (v8) »
--      (~30 à 60 s ; jusqu'à ~40 s de plus si la session 1 n'a pas rendu son verrou) ;
--      coller ci-dessous, entre les crochets de RELEVE_S1_JSON, tout ce qui suit la DERNIÈRE « RELEVE_S1_JSON= » de la sortie
--      du Play n° 1 (sinon la colonne « 1er » reste vide et la référence « écrit S1 » est la clé brute lue ici) ;
--      CE SCRIPT en SERVER (execute_luau)                                         ~10 à 20 s
--      puis arrêter le Play n° 2 (sauvegarde normale de fin de Play)
--   4. nettoyer.luau  en EDIT                                                    ~5 s
--
-- Ce que fait ce script, sans rien changer au code du jeu ni écrire dans les DataStores : un Script temporaire
-- « _SauvegardeS2 » (disparaît au Stop) attend le chargement normal du profil par DataService, relève la même
-- configuration et les mêmes champs que session1, lit la clé brute (GetAsync sans cache : ce que la session 1 a écrit
-- en dernier), compare l'attendu (attendu.md, recopié ci-dessous dans ATTENDU), le 1er chargement, l'écriture de fin
-- de la session 1 et ce 2e chargement, puis imprime un REÇU court : version du code, réglages chargés, champ par champ
-- attendu / 1er / écrit S1 / 2e, et les écarts (objet perdu, dupliqué ou renommé deux fois, solde reconverti, achats).
--
-- LIRE (en Server, si l'attente de 55 s a expiré) :
--   local S = game:GetService("ServerStorage") print(S:GetAttribute("SauvegardeS2_Etat")) print(S:GetAttribute("SauvegardeS2_Recu"))

-- Coller ici la ligne de la session 1 (le JSON seul, sans « RELEVE_S1_JSON= »).
local RELEVE_S1_JSON = [=====[
]=====]

local LAB_GAME_ID = 10779757060
local LAB_PLACE_ID = 97573431489081
local PARAMS = {
	Store = "PlayerData_LABTEST_SAUVEGARDE1_20261126",
	Marqueur = "1ABE0001-0000-4000-8000-000000000001",
	AttrEtat = "SauvegardeS2_Etat",
	AttrRecu = "SauvegardeS2_Recu",
	Sizes = "",
	S1 = nil,
}
local ATTENTE = 55

-- Tailles attendues à 40036831 : voir l'en-tête de session1.luau.
local MODULES = {
	"ServerScriptService.Server.Services.DataService",
	"ServerScriptService.Server.Packages.ProfileStore",
	"ReplicatedStorage.Shared.EconomyProfile",
	"ReplicatedStorage.Shared.Config.Economy",
	"ReplicatedStorage.Shared.Config.Items",
	"ReplicatedStorage.Shared.Config.Features",
	"ReplicatedStorage.Shared.Config.GameEnv",
}

local INNER = [===[
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")
local LogService = game:GetService("LogService")

local P = HttpService:JSONDecode([====[@@PARAMS@@]====])
local recu = {}
local function line(text)
	table.insert(recu, text)
end
local function fin(etat)
	line("ÉTAT : " .. etat)
	local text = table.concat(recu, "\n")
	print("[SAUVEGARDE-S2] REÇU\n" .. text)
	ServerStorage:SetAttribute(P.AttrRecu, text)
	ServerStorage:SetAttribute(P.AttrEtat, etat)
end

local function sortedList(t)
	local out = {}
	if type(t) == "table" then
		for _, v in t do
			table.insert(out, tostring(v))
		end
	end
	table.sort(out)
	return out
end
local function copyTable(t)
	if type(t) ~= "table" then
		return t
	end
	local out = {}
	for k, v in t do
		out[k] = copyTable(v)
	end
	return out
end
local function fmt(v)
	if v == nil then
		return "—"
	end
	if type(v) == "number" then
		return if v == math.floor(v) and math.abs(v) < 1e15 then string.format("%d", v) else string.format("%.6g", v)
	end
	if type(v) == "table" then
		local keys = {}
		for k in v do
			table.insert(keys, k)
		end
		table.sort(keys, function(a, b)
			return tostring(a) < tostring(b)
		end)
		local parts = {}
		local isList = #v > 0
		for _, k in keys do
			local value = v[k]
			local shown = if type(value) == "string" and #value > 20 then "…" .. string.sub(value, -4) else fmt(value)
			local name = tostring(k)
			if #name > 20 then
				name = "…" .. string.sub(name, -4)
			end
			table.insert(parts, if isList then shown else `{name}={shown}`)
		end
		return "{" .. table.concat(parts, ",") .. "}"
	end
	return tostring(v)
end
local function empty(x)
	return x == nil or (type(x) == "table" and next(x) == nil)
end
-- Égalité profonde ; tol : écart relatif permis sur les nombres (valeurs relues depuis le JSON de la session 1).
local function same(a, b, tol)
	if type(a) == "number" and type(b) == "number" then
		if a == b then
			return true
		end
		return tol ~= nil and math.abs(a - b) <= tol * math.max(math.abs(a), math.abs(b))
	end
	if type(a) ~= type(b) then
		return empty(a) and empty(b) -- table vide écrite [] ou {} par le JSON
	end
	if type(a) ~= "table" then
		return a == b
	end
	for k, v in a do
		if not same(v, b[k], tol) then
			return false
		end
	end
	for k, v in b do
		if a[k] == nil and not empty(v) then
			return false
		end
	end
	return true
end

-- Les champs de attendu.md (même fonction que session1.luau).
local function snapshot(d)
	if type(d) ~= "table" then
		return nil
	end
	local stats = if type(d.Stats) == "table" then d.Stats else {}
	local upgrades = if type(d.Upgrades) == "table" then d.Upgrades else {}
	local tools = if type(d.Tools) == "table" then d.Tools else {}
	local cosmetics = if type(d.Cosmetics) == "table" then d.Cosmetics else {}
	local offline = if type(d.Offline) == "table" then d.Offline else {}
	local lifetime = if type(d.Lifetime) == "table" then d.Lifetime else {}
	local monetization = if type(d.Monetization) == "table" then d.Monetization else {}
	local tutorial = if type(d.Tutorial) == "table" then d.Tutorial else {}
	local s = {
		Version = d.Version,
		Economy = d.Economy,
		ItemCatalog = d.ItemCatalog,
		Cash = d.Cash,
		Speed = stats.Speed,
		Treadmill = upgrades.Treadmill,
		DisplaySlots = upgrades.DisplaySlots,
		ShopLayout = d.ShopLayout,
		DefensesRetired = d.DefensesRetired,
		Rebirths = d.Rebirths,
		Diamonds = d.Diamonds,
		Pending = offline.Pending,
		BestIncome = lifetime.BestIncome,
		Backup = copyTable(d.EconomyBackup),
		Items = {},
		ItemCount = 0,
		IdCount = {},
		Display = copyTable(d.Display),
		Vault = copyTable(d.Vault),
		ToolsOwned = sortedList(tools.Owned),
		ToolEquipped = tools.Equipped,
		Auras = sortedList(cosmetics.Auras),
		EquippedAura = cosmetics.EquippedAura,
		Purchases = copyTable(d.Purchases),
		PendingGrants = copyTable(d.PendingGrants),
		Passes = copyTable(monetization.Passes),
		StarterPack = monetization.StarterPack,
		OpenNowCredit = monetization.OpenNowCredit,
		IndexKeys = {},
		SkillTree = copyTable(d.SkillTree),
		TutorialDone = tutorial.Done,
	}
	if type(d.Items) == "table" then
		for uid, e in d.Items do
			if type(e) == "table" then
				s.Items[tostring(uid)] = { Id = e.Id, Weight = e.Weight, Zone = e.Zone, Source = e.Source, At = e.At }
				local id = tostring(e.Id)
				s.IdCount[id] = (s.IdCount[id] or 0) + 1
			else
				s.Items[tostring(uid)] = { Id = "<illisible>" }
			end
			s.ItemCount += 1
		end
	end
	if type(d.Index) == "table" then
		for id in d.Index do
			table.insert(s.IndexKeys, tostring(id))
		end
		table.sort(s.IndexKeys)
	end
	return s
end

local function journal(key)
	local out = { Catalogue = 0, Economie = 0, Lignes = {} }
	local ok, history = pcall(function()
		return LogService:GetLogHistory()
	end)
	if not ok or type(history) ~= "table" then
		out.Illisible = true
		return out
	end
	for _, entry in history do
		local message = tostring(entry.message)
		if string.find(message, "[DataService]", 1, true) and string.find(message, "(" .. key .. ")", 1, true) then
			if string.find(message, "catalogue d'objets v", 1, true) then
				out.Catalogue += 1
				table.insert(out.Lignes, message)
			elseif string.find(message, "économie table", 1, true) then
				out.Economie += 1
				table.insert(out.Lignes, message)
			end
		end
	end
	return out
end

local function main()
	local t0 = os.clock()
	local player = Players:GetPlayers()[1]
	while player == nil and os.clock() - t0 < 30 do
		task.wait(0.5)
		player = Players:GetPlayers()[1]
	end
	if player == nil then
		return fin("ARRÊT : aucun joueur dans le Play")
	end
	local key = "Player_" .. player.UserId
	local Server = ServerScriptService:WaitForChild("Server", 10)
	local DataService = require(Server.Services.DataService)
	local ProfileStore = require(Server.Packages.ProfileStore)
	local Config = ReplicatedStorage.Shared.Config
	local Features = require(Config.Features)
	local Economy = require(Config.Economy)
	local Items = require(Config.Items)
	local GameEnv = require(Config.GameEnv)
	local c = {
		EconomyBT = Features.EconomyBT,
		EconomyBTDev = Features.EconomyBTDev,
		ItemsV3 = Features.ItemsV3,
		ItemsV3Dev = Features.ItemsV3Dev,
		WeightIncomeV2 = Features.WeightIncomeV2,
		WeightIncomeV2Dev = Features.WeightIncomeV2Dev,
		RobuxShop = Features.RobuxShop,
		EconomyVersion = Economy.Version,
		EconomyWeightV2 = Economy.WeightIncomeV2,
		ItemsVersion = Items.Version,
		IsLab = GameEnv.IsLab,
		IsTest = GameEnv.IsTest,
		TestStoreName = GameEnv.TestStoreName,
		Store = DataService.GetStoreName(),
		DataSuffix = DataService.GetDataSuffix(),
		DataStoreState = ProfileStore.DataStoreState,
	}
	local S1 = P.S1
	line("REÇU — essai de sauvegarde du LAB (ancienne sauvegarde → conversion → sauvegarde → 2e chargement)")
	line(`code : PlaceVersion {game.PlaceVersion} ; tailles (octets) {P.Sizes}`)
	line(`réglages chargés (2e) : Economy.Version {fmt(c.EconomyVersion)} (EconomyBT {fmt(c.EconomyBT)}, Dev {fmt(c.EconomyBTDev)}) ; Items.Version {fmt(c.ItemsVersion)} (ItemsV3 {fmt(c.ItemsV3)}, Dev {fmt(c.ItemsV3Dev)}) ; poids V2 {fmt(c.EconomyWeightV2)} ; RobuxShop {fmt(c.RobuxShop)} ; IsLab {fmt(c.IsLab)} ; magasin « {c.Store} » ; ProfileStore {fmt(c.DataStoreState)}`)
	if S1 and type(S1.Config) == "table" then
		local diff = {}
		for k, v in c do
			if k ~= "DataStoreState" and not same(v, S1.Config[k]) then
				table.insert(diff, `{k} {fmt(S1.Config[k])} → {fmt(v)}`)
			end
		end
		line(if #diff == 0 then "réglages du 1er Play : identiques" else "RÉGLAGES DIFFÉRENTS du 1er Play : " .. table.concat(diff, " ; "))
	else
		line("relevé de la session 1 : NON COLLÉ (colonne « 1er » vide ; « écrit S1 » = clé brute lue au 2e Play)")
	end
	if c.Store ~= P.Store then
		return fin(`ARRÊT : le jeu lit « {c.Store} », pas le magasin dédié (réglage temporaire absent)`)
	end
	if c.DataStoreState ~= "Access" then
		return fin("ARRÊT : ProfileStore en mode mock : le 2e chargement ne lit pas la vraie sauvegarde")
	end
	if c.EconomyVersion ~= 2 or c.ItemsVersion ~= 3 then
		line("ATTENTION : ce Play n'a pas EconomyBT (table 2) et ItemsV3 (v3) allumés : il ne teste pas la V1")
	end
	local data = DataService.WaitFor(player, 90)
	if data == nil then
		return fin("ARRÊT : profil pas chargé en 90 s")
	end
	if type(data.Items) ~= "table" or data.Items[P.Marqueur] == nil then
		return fin("ARRÊT : le profil chargé n'est pas le profil fabriqué (uid marqueur absent)")
	end
	local s2 = snapshot(data)
	local j2 = journal(key)
	local store = DataStoreService:GetDataStore(P.Store)
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local okRaw, raw, info = pcall(function()
		return store:GetAsync(key, options)
	end)
	local brut = if okRaw and type(raw) == "table" then snapshot(raw.Data) else nil
	local s1 = if S1 then S1.Charge else nil
	local ecrit = if S1 and S1.Final then S1.Final else brut
	local tolEcrit = if S1 and S1.Final then 1e-12 else nil
	line(`clé : « {P.Store} » / {key} ; écriture de fin de session 1 : version {fmt(S1 and S1.FinalVersion)} ; lue au 2e Play : version {fmt(info and info.Version)} (verrou du 2e Play, Data inchangée)`)
	if ecrit == nil then
		return fin("ARRÊT : ni relevé de la session 1 ni clé brute lisible")
	end

	-- L'attendu (attendu.md, section 3), selon la table 2 chargée (poids V2 ou non).
	local V2 = c.EconomyWeightV2 == true
	local function U(n)
		return string.format("1ABE0001-0000-4000-8000-%012d", n)
	end
	local A = {
		Items = {
			[U(1)] = "Z1_ChocolatDeDubai",
			[U(2)] = "Z4_LunettesDeStar",
			[U(3)] = "Z4_MicroDePopStar",
			[U(4)] = "Z3_ProjecteurGalaxie",
			[U(5)] = "Z6_BilletQuiCourt",
			[U(6)] = "Z6_BilletQuiCourt",
			[U(7)] = "Z6_CerveauDore",
			[U(8)] = "Secret_ToilettesEnOr",
		},
		Weights = { [U(1)] = 3, [U(2)] = 8, [U(3)] = 15, [U(4)] = 22, [U(5)] = 40, [U(6)] = 12, [U(7)] = 60, [U(8)] = 5 },
		IdCount = { Z1_ChocolatDeDubai = 1, Z4_LunettesDeStar = 1, Z4_MicroDePopStar = 1, Z3_ProjecteurGalaxie = 1, Z6_BilletQuiCourt = 2, Z6_CerveauDore = 1, Secret_ToilettesEnOr = 1 },
		IndexKeys = { "Secret_ToilettesEnOr", "Z1_ChocolatDeDubai", "Z2_BusEnGelatine", "Z3_ProjecteurGalaxie", "Z4_LunettesDeStar", "Z4_MicroDePopStar", "Z6_BilletQuiCourt", "Z6_CerveauDore" },
		OldIds = { "Z1_CanetteDeSoda", "Z4_Bague", "Z3_PcGamer", "Z6_TroneEnOr", "Z6_CleDuCoffreUltime", "Secret_ChatPorteBonheurDore", "Z1_PotDeNouilles" },
	}
	local AFTER_CASH = if V2 then 800e12 else 160e12
	local AFTER_PENDING = if V2 then 1900000 else 550000

	local ecarts = {}
	local function ecart(kind, text)
		table.insert(ecarts, kind .. " : " .. text)
	end
	local function backup(s, part, field)
		local b = s and s.Backup
		if type(b) ~= "table" then
			return nil
		end
		if part == nil then
			return b[field]
		end
		return if type(b[part]) == "table" then b[part][field] else nil
	end
	-- mode : "fixe" (attendu = 1er = écrit = 2e), "min" (1er ≥ attendu, écrit ≥ 1er, 2e = écrit),
	-- "pending" (1er = écrit = attendu, 2e ≥ écrit : gain hors ligne), "stable" (1er = écrit = 2e, attendu décrit).
	local function row(name, kind, expected, get, mode, check)
		local v1 = if s1 then get(s1) else nil
		local vw = get(ecrit)
		local v2 = get(s2)
		local ok = true
		local why = {}
		if mode == "fixe" then
			if not same(expected, v2) then ok = false table.insert(why, "2e ≠ attendu") end
			if not same(vw, v2, tolEcrit) then ok = false table.insert(why, "2e ≠ écrit S1") end
			if s1 and not same(v1, v2, 1e-12) then ok = false table.insert(why, "2e ≠ 1er") end
		elseif mode == "min" then
			-- 2e = écrit S1 ; plus haut seulement si le joueur a ramassé une plaque (ou couru sur le tapis) avant le relevé,
			-- ce que la sortie montre (« [DisplayService] … encaisse ») ; une reconversion multiplierait par des millions.
			if type(v2) ~= "number" or type(vw) ~= "number" or v2 < vw * (1 - 1e-12) then
				ok = false
				table.insert(why, "2e < écrit S1")
			elseif v2 > vw * 10 then
				ok = false
				table.insert(why, `2e = {fmt(v2 / vw)} × écrit S1 : reconversion ?`)
			elseif not same(vw, v2, tolEcrit) then
				table.insert(why, `monté de {fmt(v2 - vw)} depuis l'écriture (plaque ou tapis : voir la sortie), pas un écart`)
			end
			if s1 and not (type(v1) == "number" and v1 >= expected * (1 - 1e-12)) then ok = false table.insert(why, "1er < attendu") end
			if s1 and type(vw) == "number" and type(v1) == "number" and vw < v1 * (1 - 1e-12) then ok = false table.insert(why, "écrit S1 < 1er") end
			if type(v2) ~= "number" or v2 < expected * (1 - 1e-12) then ok = false table.insert(why, "2e < attendu") end
		elseif mode == "pending" then
			if s1 and not same(v1, expected, 1e-12) then ok = false table.insert(why, "1er ≠ attendu") end
			if not same(vw, expected, 1e-12) then ok = false table.insert(why, "écrit S1 ≠ attendu") end
			if type(v2) ~= "number" or type(vw) ~= "number" or v2 < vw * (1 - 1e-12) then ok = false table.insert(why, "2e < écrit S1") end
		elseif mode == "stable" then
			if not same(vw, v2, tolEcrit) then ok = false table.insert(why, "2e ≠ écrit S1") end
			if s1 and not same(v1, v2, 1e-12) then ok = false table.insert(why, "2e ≠ 1er") end
		end
		local note = ""
		if check then
			-- check -> (bon, texte, grave) : grave = écart, sinon simple note.
			local good, text, severe = check(v1, vw, v2)
			if not good and severe then
				ok = false
				table.insert(why, text)
			elseif not good then
				note = " (" .. text .. ")"
			end
		end
		local verdict = if ok then (if #why > 0 then "OK (" .. table.concat(why, ", ") .. ")" else "OK") else "ÉCART : " .. table.concat(why, ", ")
		local shown2 = fmt(v2)
		if ok and #shown2 > 60 then
			-- Reçu court : une valeur longue identique partout n'est écrite qu'une fois.
			line(`{name} | 1er, écrit S1 et 2e identiques : {shown2} | {verdict}{note}`)
		else
			line(`{name} | attendu {fmt(expected)} | 1er {if s1 then fmt(v1) else "—"} | écrit S1 {fmt(vw)} | 2e {shown2} | {verdict}{note}`)
		end
		if not ok then
			local values = `1er {fmt(v1)}, écrit {fmt(vw)}, 2e {fmt(v2)}`
			ecart(kind, `{name} : {table.concat(why, ", ")}` .. (if #values <= 120 then ` ({values})` else ""))
		end
	end
	local function get(field)
		return function(s)
			return s and s[field]
		end
	end

	line("champ | attendu | 1er (S1 chargé) | écrit S1 (fin de session) | 2e (S2 chargé) | verdict")
	row("Version", "autre", 8, get("Version"), "fixe")
	row("Economy", "SOLDE", 2, get("Economy"), "fixe")
	row("ItemCatalog", "OBJETS", 3, get("ItemCatalog"), "fixe")
	row("EconomyBackup.From/To", "SOLDE", "1→2", function(s)
		return if s and s.Backup then `{fmt(backup(s, nil, "From"))}→{fmt(backup(s, nil, "To"))}` else nil
	end, "fixe")
	row("Backup.Before.Cash", "SOLDE", 9900000, function(s) return backup(s, "Before", "Cash") end, "fixe")
	row("Backup.After.Cash", "SOLDE", AFTER_CASH, function(s) return backup(s, "After", "Cash") end, "fixe")
	row("Backup.Before.Speed", "SOLDE", 100000000, function(s) return backup(s, "Before", "Speed") end, "fixe")
	row("Backup.After.Speed", "SOLDE", 19000000000, function(s) return backup(s, "After", "Speed") end, "fixe")
	row("Backup.Before.OfflinePending", "SOLDE", 3100, function(s) return backup(s, "Before", "OfflinePending") end, "fixe")
	row("Backup.After.OfflinePending", "SOLDE", AFTER_PENDING, function(s) return backup(s, "After", "OfflinePending") end, "fixe")
	row("Backup.Before.BestIncome", "SOLDE", 12000, function(s) return backup(s, "Before", "BestIncome") end, "fixe")
	row("Backup.After.BestIncome", "SOLDE", "> 12000 (non prédit)", function(s) return backup(s, "After", "BestIncome") end, "stable", function(v1, vw, v2)
		local v = v1 or vw
		return type(v) == "number" and v > 12000, "rapport des revenus non calculé : record gardé, pas un écart de sauvegarde"
	end)
	row("Backup.WeekBestIncome", "SOLDE", nil, function(s) return backup(s, "After", "WeekBestIncome") end, "fixe")
	row("Cash", "SOLDE", AFTER_CASH, get("Cash"), "min")
	row("Stats.Speed", "SOLDE", 19000000000, get("Speed"), "min")
	row("Offline.Pending", "SOLDE", AFTER_PENDING, get("Pending"), "pending")
	row("nombre d'objets", "OBJETS", 8, get("ItemCount"), "fixe")
	for n = 1, 8 do
		local uid = U(n)
		row(`objet …{string.format("%04d", n)} Id`, "OBJETS", A.Items[uid], function(s)
			return s and s.Items[uid] and s.Items[uid].Id
		end, "fixe")
	end
	row("objets : poids", "OBJETS", A.Weights, function(s)
		if s == nil then
			return nil
		end
		local out = {}
		for uid, e in s.Items do
			out[uid] = e.Weight
		end
		return out
	end, "fixe")
	row("objets : zone, source, date", "OBJETS", "inchangés", function(s)
		if s == nil then
			return nil
		end
		local out = {}
		for uid, e in s.Items do
			out[uid] = `{fmt(e.Zone)}/{tostring(e.Source)}/{fmt(e.At)}`
		end
		return out
	end, "stable")
	row("exemplaires par ItemId", "OBJETS", A.IdCount, get("IdCount"), "fixe")
	row("Display", "OBJETS", { ["1"] = U(7) }, get("Display"), "fixe")
	row("Vault", "OBJETS", { ["1"] = U(8) }, get("Vault"), "fixe")
	row("Index (clés)", "OBJETS", "les 8 ItemId v3, plus ceux découverts en jeu", get("IndexKeys"), "stable", function(v1, vw, v2)
		local set = {}
		for _, id in v2 or {} do
			set[id] = true
		end
		for _, id in A.IndexKeys do
			if not set[id] then
				return false, "clé v3 manquante : " .. id, true
			end
		end
		for _, id in A.OldIds do
			if set[id] then
				return false, "clé v2 restée : " .. id, true
			end
		end
		return true, ""
	end)
	row("Tools.Owned", "autre", { "Crowbar", "FireAxe", "Fists", "Hammer", "Sledgehammer", "Wrench" }, get("ToolsOwned"), "fixe")
	row("Tools.Equipped", "autre", "FireAxe", get("ToolEquipped"), "fixe")
	row("Cosmetics.Auras", "autre", { "Fire", "Poison", "Shine", "Storm" }, get("Auras"), "fixe")
	row("Cosmetics.EquippedAura", "autre", "Poison", get("EquippedAura"), "fixe")
	row("Upgrades.Treadmill", "autre", 12, get("Treadmill"), "fixe")
	row("Upgrades.DisplaySlots", "autre", 4, get("DisplaySlots"), "fixe")
	row("ShopLayout", "autre", 1, get("ShopLayout"), "fixe")
	row("DefensesRetired", "autre", true, get("DefensesRetired"), "fixe")
	row("Rebirths", "autre", 0, get("Rebirths"), "fixe")
	row("Diamonds", "autre", 25, get("Diamonds"), "fixe")
	row("SkillTree", "autre", { Walls = 2, BoxLuck = 1 }, get("SkillTree"), "fixe")
	row("Tutorial.Done", "autre", true, get("TutorialDone"), "fixe")
	row("Purchases (PurchaseId → date)", "ACHATS", {
		["1ABE0F00-0000-4000-8000-0000000000A1"] = 1795200101,
		["1ABE0F00-0000-4000-8000-0000000000A2"] = 1795300102,
		["1ABE0F00-0000-4000-8000-0000000000A3"] = 1795400103,
	}, get("Purchases"), "fixe")
	row("PendingGrants", "ACHATS", {}, get("PendingGrants"), "fixe")
	row("Monetization.Passes (cache)", "ACHATS", { DoubleCash = true, DoubleSpeed = true }, get("Passes"), "fixe")
	row("Monetization.StarterPack", "ACHATS", true, get("StarterPack"), "fixe")
	row("Monetization.OpenNowCredit", "ACHATS", 30, get("OpenNowCredit"), "fixe")

	-- Contrôles d'ensemble : perdu, dupliqué, renommé deux fois, reconverti.
	for uid, id in A.Items do
		local e = s2.Items[uid]
		if e == nil then
			ecart("OBJET PERDU", `uid …{string.sub(uid, -4)} ({id}) absent du 2e chargement`)
		end
	end
	for uid in s2.Items do
		if A.Items[uid] == nil then
			ecart("OBJET EN TROP", `uid {uid} (pas dans le profil fabriqué)`)
		end
	end
	for id, n in s2.IdCount do
		if n > (A.IdCount[id] or 0) then
			ecart("OBJET DUPLIQUÉ", `{id} ×{n} au 2e chargement (attendu ×{A.IdCount[id] or 0})`)
		end
	end
	if s2.Items[U(2)] and s2.Items[U(2)].Id == "Z4_MicroDePopStar" then
		ecart("RENOMMÉ DEUX FOIS", "la Bague (…0002) est devenue Z4_MicroDePopStar au lieu de Z4_LunettesDeStar")
	end
	if j2.Economie > 0 then
		ecart("SOLDE RECONVERTI", `{j2.Economie} ligne(s) « économie table » au 2e chargement : ` .. table.concat(j2.Lignes, " / "))
	end
	if j2.Catalogue > 0 then
		ecart("CATALOGUE RECONVERTI", `{j2.Catalogue} ligne(s) « catalogue d'objets » au 2e chargement`)
	end
	if S1 and S1.Journal and (S1.Journal.Economie ~= 1 or S1.Journal.Catalogue ~= 1) then
		line(`note : au 1er chargement, {S1.Journal.Economie} ligne(s) « économie » et {S1.Journal.Catalogue} ligne(s) « catalogue » (attendu 1 et 1)`)
	end
	if S1 and S1.SauvegardeConfirmee ~= true then
		line("note : la sauvegarde demandée de la session 1 n'a pas été confirmée (voir son résumé)")
	end
	if S1 and S1.FinalSessionRendue ~= true then
		line("note : la session 1 n'avait pas rendu son verrou (le 2e Play l'a repris)")
	end
	line(`sortie du 2e chargement : {j2.Economie} ligne(s) « économie », {j2.Catalogue} ligne(s) « catalogue »{if j2.Illisible then " (journal illisible : contrôle non fait)" else ""} (attendu 0 et 0)`)

	local achats = true
	for _, text in ecarts do
		if string.sub(text, 1, 6) == "ACHATS" then
			achats = false
		end
	end
	line(`Conservation de nos données d'achat (PurchaseIds, PendingGrants, cache des gamepass, pack de départ, crédit Ouvrir maintenant) : vérifiée par cet essai : {if achats then "OK" else "ÉCART"}`)
	line("Propriété réelle d'un gamepass (Roblox, MarketplaceService:UserOwnsGamePassAsync) : non vérifiée par cet essai (boutique Robux et achats coupés dans le LAB)")
	if #ecarts == 0 then
		fin("AUCUN ÉCART : aucun objet perdu ni dupliqué, aucune 2e conversion, achats gardés. Arrêter le Play n° 2, puis nettoyer.luau")
	else
		for _, text in ecarts do
			line("ÉCART " .. text)
		end
		fin(`{#ecarts} ÉCART(S) : voir les lignes ÉCART. Arrêter le Play n° 2, puis nettoyer.luau`)
	end
end

local ok, err = pcall(main)
if not ok then
	fin("ERREUR : " .. tostring(err))
end
]===]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local function stop(text: string)
	error("[SAUVEGARDE-S2] ARRÊT : " .. text, 0)
end
if game.GameId ~= LAB_GAME_ID or game.PlaceId ~= LAB_PLACE_ID then
	stop(`pas le LAB (GameId {game.GameId}, PlaceId {game.PlaceId})`)
end
if not (RunService:IsRunning() and RunService:IsServer()) then
	stop("à exécuter côté Server pendant le Play n° 2")
end
if #Players:GetPlayers() ~= 1 then
	stop(`il faut exactement 1 joueur dans le Play ({#Players:GetPlayers()})`)
end

local pasted = string.gsub(RELEVE_S1_JSON, "^%s*RELEVE_S1_JSON=", "")
pasted = string.match(pasted, "^%s*(.-)%s*$")
if pasted ~= "" then
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, pasted)
	if not ok or type(decoded) ~= "table" or decoded.Etape ~= "session1" then
		stop("RELEVE_S1_JSON collé mais illisible : recoller tout ce qui suit « RELEVE_S1_JSON= »")
	end
	PARAMS.S1 = decoded
end

local function find(path: string): Instance?
	local current: Instance? = game
	for part in string.gmatch(path, "[^%.]+") do
		if current == game then
			local ok, service = pcall(game.GetService, game, part)
			current = if ok then service else nil
		else
			current = current and current:FindFirstChild(part)
		end
	end
	return current
end
local sizes = {}
for _, path in MODULES do
	local module = find(path)
	local ok, size = pcall(function()
		return #(module :: any).Source
	end)
	table.insert(sizes, `{string.match(path, "[^%.]+$")} {if ok then size else "?"}`)
end
PARAMS.Sizes = table.concat(sizes, ", ")

for _, name in { PARAMS.AttrEtat, PARAMS.AttrRecu } do
	ServerStorage:SetAttribute(name, nil)
end
local old = ServerScriptService:FindFirstChild("_SauvegardeS2")
if old then
	old:Destroy()
end
local paramsJson = HttpService:JSONEncode(PARAMS)
local source = string.gsub(INNER, "@@PARAMS@@", function()
	return paramsJson
end)
local runner = Instance.new("Script")
runner.Name = "_SauvegardeS2"
runner.Source = source
runner.Parent = ServerScriptService

local started = os.clock()
while ServerStorage:GetAttribute(PARAMS.AttrEtat) == nil and os.clock() - started < ATTENTE do
	task.wait(0.5)
end
if ServerStorage:GetAttribute(PARAMS.AttrEtat) == nil then
	print(`[SAUVEGARDE-S2] toujours en cours après {ATTENTE} s : relancer le bloc LIRE de l'en-tête dans quelques secondes`)
else
	print("[SAUVEGARDE-S2] REÇU\n" .. tostring(ServerStorage:GetAttribute(PARAMS.AttrRecu)))
end

--!nocheck
-- Essai de sauvegarde du LAB (29/11, décidé par Cantin), étape 2 sur 4 : session1.luau.
--
-- ORDRE EXACT (une seule session Studio, celle dont placeId = 97573431489081 ; aucun autre Play en cours) :
--   1. ecrire.luau    en EDIT (Play arrêté)                                      ~10 s
--   2. Play n° 1 ; attendre « [DataService] … : profil Player_<UserId> chargé (v8) » dans la sortie (~30 à 60 s) ;
--      CE SCRIPT en SERVER (execute_luau, contexte serveur du Play)              ~20 à 60 s
--      puis arrêter le Play n° 1 (le script a déjà fait sortir le joueur : la fenêtre du client affiche l'expulsion)
--   3. Play n° 2 ; session2.luau en SERVER (après y avoir collé la ligne RELEVE_S1_JSON= imprimée ici)   ~10 à 20 s
--   4. nettoyer.luau  en EDIT                                                    ~5 s
--
-- Ce que fait ce script, sans rien changer au code du jeu :
--   execute_luau a sa propre copie des modules ; pour lire les VRAIS services, il pose un Script temporaire
--   « _SauvegardeS1 » dans ServerScriptService (disparaît au Stop), qui :
--   a. attend le chargement normal du profil par DataService (DataService.WaitFor) ;
--   b. relève la configuration réellement chargée (Features.EconomyBT / EconomyBTDev, ItemsV3 / ItemsV3Dev,
--      WeightIncomeV2 / WeightIncomeV2Dev, RobuxShop, Economy.Version, Economy.WeightIncomeV2, Items.Version,
--      GameEnv.IsLab / IsTest, DataService.GetStoreName(), ProfileStore.DataStoreState) ; s'arrête sans rien
--      sauvegarder si le magasin n'est pas le magasin dédié, si ProfileStore est en mode mock ou si le profil chargé
--      n'est pas le profil fabriqué (uid marqueur) ;
--   c. copie l'état du profil chargé (champs de attendu.md) et les lignes de conversion de la sortie ;
--   d. demande une sauvegarde et attend qu'elle soit écrite (DataService.SaveAsync : confirmée par LastSavedData, qui
--      doit porter Economy, ItemCatalog et EconomyBackup) ;
--   e. fait sortir le joueur (player:Kick : Players.PlayerRemoving, donc la sortie habituelle de DataService :
--      écouteurs de départ, fin de session ProfileStore, verrou rendu), puis relit la clé brute (GetAsync sans cache)
--      jusqu'à voir la session rendue : version DataStore et contenu de la dernière écriture ;
--   f. imprime un résumé et la ligne « RELEVE_S1_JSON=… » à coller dans session2.luau (elle sort deux fois : avant la
--      sortie du joueur, puis complète à la fin ; coller la DERNIÈRE).
-- Ce script n'écrit rien lui-même dans les DataStores : seule la sauvegarde normale du jeu écrit.
-- S'il rend la main avant la fin (attente de 55 s), relancer seulement le petit bloc « LIRE » en bas de l'en-tête.
--
-- LIRE (à exécuter en Server si l'attente a expiré) :
--   local S = game:GetService("ServerStorage") print(S:GetAttribute("SauvegardeS1_Etat")) print(S:GetAttribute("SauvegardeS1_Resume"))

local LAB_GAME_ID = 10779757060
local LAB_PLACE_ID = 97573431489081
local PARAMS = {
	Store = "PlayerData_LABTEST_SAUVEGARDE1_20261126",
	Marqueur = "1ABE0001-0000-4000-8000-000000000001",
	AttrEtat = "SauvegardeS1_Etat",
	AttrResume = "SauvegardeS1_Resume",
	AttrReleve = "SauvegardeS1_Releve",
	Sortie = true, -- false : sauvegarde demandée seulement, sans faire sortir le joueur (la fin du Play sauvegarde)
	DelaiSauvegarde = 30,
	DelaiSortie = 45,
}
local ATTENTE = 55 -- secondes d'attente de ce script (garder chaque appel sous ~60 s)

-- Modules dont la taille dit la révision des scripts du LAB (à comparer à `git show HEAD:<fichier> | wc -c`).
-- À 40036831 : DataService 57920, EconomyProfile 12553, Config/Economy 21531, Config/Items 57294,
-- Config/Features 72134, Config/GameEnv 3699 (3776 avec le réglage de l'essai), ProfileStore 65681.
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
local resume = {}
local function say(text)
	print("[SAUVEGARDE-S1] " .. text)
	table.insert(resume, text)
end
-- Publie le relevé (attribut et ligne RELEVE_S1_JSON=) ; appelé avant la sortie du joueur, puis à la fin : coller la DERNIÈRE ligne.
local function publier(releve)
	local okJson, json = pcall(HttpService.JSONEncode, HttpService, releve or {})
	if okJson then
		ServerStorage:SetAttribute(P.AttrReleve, json)
		print("RELEVE_S1_JSON=" .. json)
	end
end
local function fin(etat, releve)
	say("ÉTAT : " .. etat)
	publier(releve)
	ServerStorage:SetAttribute(P.AttrResume, table.concat(resume, "\n"))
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
	if type(v) == "number" then
		return if v == math.floor(v) and math.abs(v) < 1e15 then string.format("%d", v) else string.format("%.6g", v)
	end
	return tostring(v)
end

-- Les champs de attendu.md, d'un profil (chargé, sauvegardé ou brut).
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

-- Lignes de conversion de DataService pour cette clé, dans la sortie du serveur.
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
		return fin("ARRÊT : aucun joueur dans le Play", {})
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
	local releve = { Etape = "session1", UserId = player.UserId, Cle = key, Heure = os.time(), JobId = game.JobId, PlaceVersion = game.PlaceVersion }
	releve.Config = {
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
	local c = releve.Config
	say(`joueur {player.Name}, clé {key}, JobId « {game.JobId} », PlaceVersion {game.PlaceVersion}`)
	say(`réglages : EconomyBT {tostring(c.EconomyBT)} / Dev {tostring(c.EconomyBTDev)} → Economy.Version {tostring(c.EconomyVersion)} ; ItemsV3 {tostring(c.ItemsV3)} / Dev {tostring(c.ItemsV3Dev)} → Items.Version {tostring(c.ItemsVersion)} ; WeightIncomeV2 {tostring(c.WeightIncomeV2)} / Dev {tostring(c.WeightIncomeV2Dev)} → {tostring(c.EconomyWeightV2)} ; RobuxShop {tostring(c.RobuxShop)} ; IsLab {tostring(c.IsLab)}, IsTest {tostring(c.IsTest)}`)
	say(`magasin des profils : « {c.Store} » (suffixe des classements « {c.DataSuffix} ») ; ProfileStore : {tostring(c.DataStoreState)}`)
	if c.Store ~= P.Store then
		return fin(`ARRÊT : le jeu lit « {c.Store} », pas le magasin dédié « {P.Store} » : réglage temporaire absent (ecrire.luau en Edit, CHANGER_REGLAGE). Rien n'est sauvegardé par ce script.`, releve)
	end
	if c.DataStoreState ~= "Access" then
		return fin("ARRÊT : ProfileStore en mode mock (« Accès Studio aux services d'API » ?) : rien ne serait sauvegardé", releve)
	end
	local data = DataService.WaitFor(player, 90)
	if data == nil then
		return fin("ARRÊT : profil pas chargé en 90 s (voir la sortie de DataService)", releve)
	end
	if type(data.Items) ~= "table" or data.Items[P.Marqueur] == nil then
		return fin("ARRÊT : le profil chargé n'est pas le profil fabriqué (uid marqueur absent) : ecrire.luau a-t-il écrit la clé de ce compte ?", releve)
	end
	releve.Charge = snapshot(data)
	releve.Journal = journal(key)
	local s = releve.Charge
	local b = if type(s.Backup) == "table" then s.Backup else {}
	local before = if type(b.Before) == "table" then b.Before else {}
	local after = if type(b.After) == "table" then b.After else {}
	say(`1er chargement : Version {fmt(s.Version)}, Economy {fmt(s.Economy)}, ItemCatalog {fmt(s.ItemCatalog)}, Cash {fmt(s.Cash)}, Speed {fmt(s.Speed)}, Pending {fmt(s.Pending)}, {s.ItemCount} objets`)
	say(`EconomyBackup : {fmt(b.From)} → {fmt(b.To)} ; Cash {fmt(before.Cash)} → {fmt(after.Cash)} ; Speed {fmt(before.Speed)} → {fmt(after.Speed)} ; Pending {fmt(before.OfflinePending)} → {fmt(after.OfflinePending)} ; BestIncome {fmt(before.BestIncome)} → {fmt(after.BestIncome)}`)
	local ids = {}
	for uid, e in s.Items do
		table.insert(ids, `{string.sub(uid, -4)}={e.Id}`)
	end
	table.sort(ids)
	say("objets : " .. table.concat(ids, ", "))
	say(`sortie : {releve.Journal.Catalogue} ligne(s) « catalogue », {releve.Journal.Economie} ligne(s) « économie »{if releve.Journal.Illisible then " (journal illisible)" else ""}`)

	-- d. Sauvegarde demandée, confirmée par LastSavedData.
	local finished, confirmed, savedCopy = false, false, nil
	task.spawn(function()
		local ok, result = pcall(DataService.SaveAsync, player, function(saved)
			local good = type(saved) == "table" and saved.Economy == data.Economy and saved.ItemCatalog == data.ItemCatalog and type(saved.EconomyBackup) == "table"
			if good then
				savedCopy = snapshot(saved)
			end
			return good
		end)
		confirmed = ok and result == true
		finished = true
	end)
	local t1 = os.clock()
	while not finished and os.clock() - t1 < P.DelaiSauvegarde do
		task.wait(0.25)
	end
	releve.Sauve = savedCopy
	releve.SauvegardeConfirmee = confirmed
	say(`sauvegarde demandée : {if confirmed then "ÉCRITE (LastSavedData porte Economy " .. fmt(savedCopy and savedCopy.Economy) .. ", ItemCatalog " .. fmt(savedCopy and savedCopy.ItemCatalog) .. ", Cash " .. fmt(savedCopy and savedCopy.Cash) .. ")" else "PAS CONFIRMÉE en " .. P.DelaiSauvegarde .. " s"}`)

	-- e. Sortie du joueur (sauvegarde de fin de session), puis la clé brute.
	publier(releve) -- au cas où le Play s'arrêterait avec la sortie du joueur
	if P.Sortie then
		player:Kick("Essai de sauvegarde : fin de la session 1, profil sauvegardé. Arrêtez le Play.")
		local store = DataStoreService:GetDataStore(P.Store)
		local options = Instance.new("DataStoreGetOptions")
		options.UseCache = false
		local t2 = os.clock()
		local raw, info
		repeat
			task.wait(2)
			local ok, value, keyInfo = pcall(function()
				return store:GetAsync(key, options)
			end)
			if ok and type(value) == "table" then
				raw, info = value, keyInfo
			end
		until (raw and type(raw.MetaData) == "table" and raw.MetaData.ActiveSession == nil and type(raw.Data) == "table" and raw.Data.Economy ~= nil) or os.clock() - t2 > P.DelaiSortie
		if raw and type(raw.Data) == "table" then
			releve.Final = snapshot(raw.Data)
			releve.FinalVersion = if info then info.Version else nil
			releve.FinalSessionRendue = type(raw.MetaData) == "table" and raw.MetaData.ActiveSession == nil
			releve.FinalLastUpdate = if type(raw.MetaData) == "table" then raw.MetaData.LastUpdate else nil
			releve.FinalSessionLoadCount = if type(raw.MetaData) == "table" then raw.MetaData.SessionLoadCount else nil
			say(`écriture de fin de session : version DataStore {tostring(releve.FinalVersion)}, session {if releve.FinalSessionRendue then "rendue" else "ENCORE OUVERTE (le 2e Play la reprendra en ~40 s)"}, Economy {fmt(releve.Final.Economy)}, ItemCatalog {fmt(releve.Final.ItemCatalog)}, Cash {fmt(releve.Final.Cash)}, {releve.Final.ItemCount} objets`)
		else
			say("clé brute illisible après la sortie")
		end
	end
	local probleme = not confirmed or (P.Sortie and not releve.FinalSessionRendue)
	fin(if probleme then "fini AVEC RÉSERVE (voir les lignes ci-dessus) : arrêter le Play" else "fini : arrêter le Play n° 1, puis Play n° 2 et session2.luau", releve)
end

local ok, err = pcall(main)
if not ok then
	fin("ERREUR : " .. tostring(err), {})
end
]===]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local function stop(text: string)
	error("[SAUVEGARDE-S1] ARRÊT : " .. text, 0)
end
if game.GameId ~= LAB_GAME_ID or game.PlaceId ~= LAB_PLACE_ID then
	stop(`pas le LAB (GameId {game.GameId}, PlaceId {game.PlaceId})`)
end
if not (RunService:IsRunning() and RunService:IsServer()) then
	stop("à exécuter côté Server pendant le Play n° 1")
end
if #Players:GetPlayers() ~= 1 then
	stop(`il faut exactement 1 joueur dans le Play ({#Players:GetPlayers()})`)
end

-- Révision des scripts du LAB : taille de quelques modules (lue ici : un Script du jeu ne lit pas Source).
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
print("[SAUVEGARDE-S1] révision des scripts (octets) : " .. table.concat(sizes, ", "))

for _, name in { PARAMS.AttrEtat, PARAMS.AttrResume, PARAMS.AttrReleve } do
	ServerStorage:SetAttribute(name, nil)
end
local old = ServerScriptService:FindFirstChild("_SauvegardeS1")
if old then
	old:Destroy()
end
local paramsJson = HttpService:JSONEncode(PARAMS)
local source = string.gsub(INNER, "@@PARAMS@@", function()
	return paramsJson
end)
local runner = Instance.new("Script")
runner.Name = "_SauvegardeS1"
runner.Source = source
runner.Parent = ServerScriptService

local started = os.clock()
while ServerStorage:GetAttribute(PARAMS.AttrEtat) == nil and os.clock() - started < ATTENTE do
	task.wait(0.5)
end
local etat = ServerStorage:GetAttribute(PARAMS.AttrEtat)
if etat == nil then
	print(`[SAUVEGARDE-S1] toujours en cours après {ATTENTE} s : relancer le bloc LIRE de l'en-tête dans quelques secondes`)
else
	print("[SAUVEGARDE-S1] résumé :\n" .. tostring(ServerStorage:GetAttribute(PARAMS.AttrResume)))
	print("[SAUVEGARDE-S1] la ligne RELEVE_S1_JSON= est dans la sortie (et dans l'attribut ServerStorage." .. PARAMS.AttrReleve .. ")")
end

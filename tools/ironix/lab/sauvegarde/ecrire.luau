--!nocheck
-- Essai de sauvegarde du LAB (29/11, décidé par Cantin), étape 1 sur 4 : ecrire.luau.
--
-- ORDRE EXACT (une seule session Studio, celle dont placeId = 97573431489081 ; aucun autre Play en cours) :
--   1. ecrire.luau    en EDIT (execute_luau, Play arrêté)                       ~10 s
--   2. Play n° 1 (start_stop_play), attendre « profil Player_<UserId> chargé » dans la sortie (~30 à 60 s),
--      puis session1.luau en SERVER (execute_luau)                              ~20 à 60 s
--      puis arrêter le Play n° 1 (le joueur a déjà été sorti par le script)
--   3. Play n° 2 (nouvelle session serveur), attendre le chargement, coller dans session2.luau la ligne
--      RELEVE_S1_JSON= imprimée par session1, puis session2.luau en SERVER       ~10 à 20 s
--      puis arrêter le Play n° 2
--   4. nettoyer.luau  en EDIT (Play arrêté)                                      ~5 s
--   Durée totale : 5 à 10 min. Ne pas publier le LAB entre l'étape 1 et l'étape 4.
--
-- Ce que fait ce script (autorisation ponctuelle de Cantin : un profil fabriqué sur une clé de test dédiée des
-- données du LAB, rien d'autre) :
--   a. vérifie qu'il tourne dans le LAB (GameId 10779757060, place 97573431489081), en Edit ;
--   b. écrit le profil ancien (copie exacte de profil-ancien.json, ci-dessous) dans le magasin DÉDIÉ
--      PlayerData_LABTEST_SAUVEGARDE1_20261126, clé Player_<UserId du compte connecté à Studio>, dans l'enveloppe
--      de ProfileStore 1.0.3 ({ Data, MetaData, RobloxMetaData, UserIds, GlobalUpdates }, sans session ouverte) ;
--      refuse d'écraser une clé déjà là (ECRASER = false) ; relit la clé et affiche la version DataStore écrite ;
--   c. RÉGLAGE TEMPORAIRE (CHANGER_REGLAGE = true) : DataService lit les profils du LAB dans GameEnv.TestStoreName ;
--      dans la place LAB seulement (pas de Script Sync sur le LAB, rien dans src/), la ligne
--        local TEST_STORE_NAME = "PlayerData_TEST_20261126"
--      de ReplicatedStorage.Shared.Config.GameEnv devient le nom du magasin dédié, par
--      ScriptEditorService:UpdateSourceAsync. nettoyer.luau la remet à l'identique. Le nom dédié finit par les mêmes
--      chiffres : GameEnv.TestDataSuffix reste « _T20261126 » (classements du LAB inchangés).
-- Le profil LAB habituel (PlayerData_TEST_20261126, Player_<UserId>) n'est ni lu ni écrit.
--
-- Si l'Edit refuse les DataStores (« DataStore can't be accessed… ») : lancer un Play SANS le réglage (CHANGER_REGLAGE
-- ne s'applique qu'en Edit), exécuter ce script côté Server avec ECRIRE_EN_PLAY = true (il n'écrit alors que la clé
-- du magasin dédié, que ce Play ne lit pas), arrêter le Play, puis le relancer en Edit avec ECRIRE_PROFIL = false pour
-- poser le seul réglage.

local LAB_GAME_ID = 10779757060
local LAB_PLACE_ID = 97573431489081
local STORE_HABITUEL = "PlayerData_TEST_20261126"
local STORE_DEDIE = "PlayerData_LABTEST_SAUVEGARDE1_20261126"
local USER_ID = 0 -- 0 = le compte connecté à Studio (StudioService:GetUserId()) ; sinon l'UserId du joueur du Play
local ECRIRE_PROFIL = true
local CHANGER_REGLAGE = true
local ECRASER = false -- true seulement pour refaire l'essai sur la même clé (mieux : un magasin SAUVEGARDE2)
local ECRIRE_EN_PLAY = false -- voir l'en-tête (repli si l'Edit refuse les DataStores)
local MARQUEUR_UID = "1ABE0001-0000-4000-8000-000000000001" -- un uid du profil fabriqué (session1 et session2 le cherchent)

local LIGNE_HABITUELLE = 'local TEST_STORE_NAME = "' .. STORE_HABITUEL .. '"'
local LIGNE_ESSAI = 'local TEST_STORE_NAME = "' .. STORE_DEDIE .. '" -- ESSAI SAUVEGARDE (temporaire : remettre par nettoyer.luau)'

-- Copie exacte de tools/ironix/lab/sauvegarde/profil-ancien.json (ne rien changer ici sans changer le fichier).
local PROFIL_JSON = [==[
{
  "Version": 8,
  "Cash": 9900000,
  "Stats": { "Speed": 100000000, "Strength": 0 },
  "Upgrades": { "Treadmill": 12, "Bench": 0, "DisplaySlots": 4, "UnboxBenches": 0 },
  "Tools": { "Owned": ["Fists", "Wrench", "Crowbar", "Hammer", "Sledgehammer", "FireAxe"], "Equipped": "FireAxe" },
  "Cosmetics": { "Auras": ["Shine", "Fire", "Storm", "Poison"], "Trails": [], "EquippedAura": "Poison" },
  "Items": {
    "1ABE0001-0000-4000-8000-000000000001": { "Id": "Z1_CanetteDeSoda", "Source": "NPC", "At": 1795300001, "Zone": 1, "Weight": 3 },
    "1ABE0001-0000-4000-8000-000000000002": { "Id": "Z4_Bague", "Source": "NPC", "At": 1795400002, "Zone": 4, "Weight": 8 },
    "1ABE0001-0000-4000-8000-000000000003": { "Id": "Z4_LunettesDeStar", "Source": "NPC", "At": 1795400003, "Zone": 4, "Weight": 15 },
    "1ABE0001-0000-4000-8000-000000000004": { "Id": "Z3_PcGamer", "Source": "PvP", "At": 1795450004, "Zone": 3, "Weight": 22 },
    "1ABE0001-0000-4000-8000-000000000005": { "Id": "Z6_TroneEnOr", "Source": "NPC", "At": 1795500005, "Zone": 6, "Weight": 40 },
    "1ABE0001-0000-4000-8000-000000000006": { "Id": "Z6_TroneEnOr", "Source": "PvP", "At": 1795550006, "Zone": 6, "Weight": 12 },
    "1ABE0001-0000-4000-8000-000000000007": { "Id": "Z6_CleDuCoffreUltime", "Source": "NPC", "At": 1795600007, "Zone": 6, "Weight": 60 },
    "1ABE0001-0000-4000-8000-000000000008": { "Id": "Secret_ChatPorteBonheurDore", "Source": "NPC", "At": 1795650008, "Zone": 6, "Weight": 5 }
  },
  "Display": { "1": "1ABE0001-0000-4000-8000-000000000007" },
  "Vault": { "1": "1ABE0001-0000-4000-8000-000000000008" },
  "Boxes": {},
  "Tutorial": { "Step": 13, "Done": true, "Gifts": { "Tool": true, "Aura": true } },
  "Lifetime": { "Heists": 85, "Steals": 6, "Defenses": 2, "PlaySeconds": 72000, "BestIncome": 12000 },
  "Purchases": {
    "1ABE0F00-0000-4000-8000-0000000000A1": 1795200101,
    "1ABE0F00-0000-4000-8000-0000000000A2": 1795300102,
    "1ABE0F00-0000-4000-8000-0000000000A3": 1795400103
  },
  "PendingGrants": {},
  "Monetization": { "Passes": { "DoubleCash": true, "DoubleSpeed": true }, "StarterPack": true, "OpenNowCredit": 30 },
  "Boosts": { "Cash": 0 },
  "Index": {
    "Z1_PotDeNouilles": 1795200000,
    "Z1_CanetteDeSoda": 1795300001,
    "Z4_Bague": 1795400002,
    "Z4_LunettesDeStar": 1795400003,
    "Z3_PcGamer": 1795450004,
    "Z6_TroneEnOr": 1795500005,
    "Z6_CleDuCoffreUltime": 1795600007,
    "Secret_ChatPorteBonheurDore": 1795650008
  },
  "Offline": { "LastSeenAt": 0, "Income": 0, "Pending": 3100 },
  "Rewards": {
    "Daily": { "Streak": 3, "LastDay": 20784 },
    "Playtime": { "Day": 0, "Seconds": 0, "Claimed": {} },
    "Weekly": { "Week": 0, "Days": 0, "LastDay": 0, "ClaimedWeek": 0 }
  },
  "Rebirths": 0,
  "Diamonds": 25,
  "IndexMutations": {},
  "ShopLayout": 1,
  "WeeklyBoard": { "Week": 0, "BestIncome": 0, "StealsAt": 0, "Rewarded": {}, "Pending": [] },
  "ItemCatalog": 2,
  "DefensesRetired": false,
  "SkillTree": { "Walls": 2, "BoxLuck": 1 }
}
]==]

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local function say(text: string)
	print("[SAUVEGARDE-ECRIRE] " .. text)
end
local function stop(text: string)
	error("[SAUVEGARDE-ECRIRE] ARRÊT : " .. text, 0)
end

-- a. Bon jeu, bonne place, bon mode.
if game.GameId ~= LAB_GAME_ID or game.PlaceId ~= LAB_PLACE_ID then
	stop(`pas le LAB (GameId {game.GameId}, PlaceId {game.PlaceId}) : rien n'est écrit`)
end
local enPlay = RunService:IsRunning()
if enPlay and not ECRIRE_EN_PLAY then
	stop("un Play tourne : à exécuter en Edit (ou ECRIRE_EN_PLAY = true, voir l'en-tête)")
end
if STORE_DEDIE == STORE_HABITUEL or not string.find(STORE_DEDIE, "LABTEST", 1, true) then
	stop("le magasin dédié doit être un nom à part contenant LABTEST")
end
if string.match(STORE_DEDIE, "(%d+)$") ~= string.match(STORE_HABITUEL, "(%d+)$") then
	stop("le magasin dédié doit finir par les mêmes chiffres que le magasin habituel (suffixe des classements)")
end
if #STORE_DEDIE > 50 then
	stop("nom de magasin de plus de 50 caractères")
end

local userId = USER_ID
if userId == 0 then
	local ok, id = pcall(function()
		return game:GetService("StudioService"):GetUserId()
	end)
	if not ok or type(id) ~= "number" or id <= 0 then
		stop("UserId du compte de Studio illisible : le mettre dans USER_ID")
	end
	userId = id
end
local key = `Player_{userId}`
say(`jeu LAB vérifié (GameId {game.GameId}, place {game.PlaceId}) ; mode {if enPlay then "Play (repli)" else "Edit"}`)
say(`magasin dédié « {STORE_DEDIE} », clé « {key} » (magasin habituel « {STORE_HABITUEL} » : pas touché)`)

-- b. Le profil fabriqué.
if ECRIRE_PROFIL then
	local okDecode, profil = pcall(HttpService.JSONDecode, HttpService, PROFIL_JSON)
	if not okDecode or type(profil) ~= "table" or profil.Version ~= 8 or profil.Economy ~= nil or profil.ItemCatalog ~= 2 then
		stop(`profil illisible ou pas au format ancien ({tostring(profil)})`)
	end
	if type(profil.Items) ~= "table" or profil.Items[MARQUEUR_UID] == nil then
		stop("le profil n'a pas l'uid marqueur")
	end
	local store = DataStoreService:GetDataStore(STORE_DEDIE)
	local okRead, existing = pcall(function()
		return store:GetAsync(key)
	end)
	if not okRead then
		stop(`lecture du magasin dédié impossible : {existing} (voir le repli de l'en-tête)`)
	end
	if existing ~= nil and not ECRASER then
		stop(`la clé {key} existe déjà dans {STORE_DEDIE} : rien n'est écrasé (ECRASER = true, ou un magasin SAUVEGARDE2)`)
	end
	local now = os.time()
	-- Enveloppe de ProfileStore 1.0.3 (« Saved profile structure »), sans ActiveSession : aucune session ouverte.
	local enveloppe = {
		Data = profil,
		MetaData = { ProfileCreateTime = now, SessionLoadCount = 0, LastUpdate = now, MetaTags = {} },
		RobloxMetaData = {},
		UserIds = { userId },
		GlobalUpdates = { 0, {} },
	}
	local okWrite, version = pcall(function()
		return store:SetAsync(key, enveloppe, { userId })
	end)
	if not okWrite then
		stop(`écriture impossible : {version}`)
	end
	local options = Instance.new("DataStoreGetOptions")
	options.UseCache = false
	local okBack, back, info = pcall(function()
		return store:GetAsync(key, options)
	end)
	if not okBack or type(back) ~= "table" or type(back.Data) ~= "table" or back.Data.Items[MARQUEUR_UID] == nil then
		stop(`relecture ratée ({tostring(back)})`)
	end
	local count = 0
	for _ in back.Data.Items do
		count += 1
	end
	say(`profil écrit : version DataStore {tostring(version)} (relue : {if info then info.Version else "?"}), {count} objets, Cash {back.Data.Cash}, Economy {tostring(back.Data.Economy)}, ItemCatalog {back.Data.ItemCatalog}, Version {back.Data.Version}`)
end

-- c. Réglage temporaire du LAB (Edit seulement).
if CHANGER_REGLAGE then
	if enPlay then
		say("réglage NON posé : un Play tourne (il se pose en Edit, ECRIRE_PROFIL = false)")
	else
		local shared = ReplicatedStorage:FindFirstChild("Shared")
		local config = shared and shared:FindFirstChild("Config")
		local module = config and config:FindFirstChild("GameEnv")
		if module == nil or not module:IsA("ModuleScript") then
			stop("ReplicatedStorage.Shared.Config.GameEnv introuvable")
		end
		local ScriptEditorService = game:GetService("ScriptEditorService")
		local before = ScriptEditorService:GetEditorSource(module)
		local function count(text: string, pattern: string): number
			local n, from = 0, 1
			while true do
				local s, e = string.find(text, pattern, from, true)
				if s == nil then
					return n
				end
				n += 1
				from = e + 1
			end
		end
		if count(before, LIGNE_ESSAI) == 1 then
			say(`réglage déjà posé (GameEnv : {#before} octets) : rien à faire`)
		else
			if count(before, LIGNE_HABITUELLE) ~= 1 then
				stop(`GameEnv du LAB n'a pas exactement une ligne « {LIGNE_HABITUELLE} » : réglage NON posé (le LAB est-il à la révision de main ?)`)
			end
			local s, e = string.find(before, LIGNE_HABITUELLE, 1, true)
			local after = string.sub(before, 1, s - 1) .. LIGNE_ESSAI .. string.sub(before, e + 1)
			ScriptEditorService:UpdateSourceAsync(module, function()
				return after
			end)
			local now = ScriptEditorService:GetEditorSource(module)
			if count(now, LIGNE_ESSAI) ~= 1 then
				stop("la ligne d'essai n'est pas dans GameEnv après la mise à jour")
			end
			say(`réglage posé : GameEnv {#before} → {#now} octets ; TEST_STORE_NAME = « {STORE_DEDIE} » (à remettre par nettoyer.luau ; ne pas publier le LAB d'ici là)`)
		end
	end
end
say("fini. Étape suivante : Play n° 1, attendre le chargement du profil, puis session1.luau côté Server.")

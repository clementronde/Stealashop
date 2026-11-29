--!nocheck
-- Essai de sauvegarde du LAB (29/11, décidé par Cantin), étape 4 sur 4 : nettoyer.luau.
--
-- ORDRE EXACT (une seule session Studio, celle dont placeId = 97573431489081) :
--   1. ecrire.luau    en EDIT                                                    ~10 s
--   2. Play n° 1 ; session1.luau en SERVER ; arrêter le Play                     ~2 min
--   3. Play n° 2 ; session2.luau en SERVER ; arrêter le Play                     ~2 min
--   4. CE SCRIPT en EDIT (Play arrêté)                                            ~5 s
--   À lancer aussi si l'essai est abandonné en route : le LAB ne doit jamais rester avec le réglage d'essai.
--
-- Ce que fait ce script :
--   a. vérifie le LAB (GameId 10779757060, place 97573431489081) et le mode Edit ;
--   b. remet dans ReplicatedStorage.Shared.Config.GameEnv la ligne d'origine
--        local TEST_STORE_NAME = "PlayerData_TEST_20261126"
--      à la place de la ligne d'essai posée par ecrire.luau (ScriptEditorService:UpdateSourceAsync), puis affiche la
--      taille du module : 3 699 octets si le LAB est à la révision 40036831 de main (comparer à
--      `git show HEAD:src/shared/Config/GameEnv.luau | wc -c`) ; sans ligne d'essai, ne touche à rien ;
--   c. EFFACER_CLE = true SEULEMENT si Cantin le veut : efface la clé de test Player_<UserId> du magasin dédié
--      PlayerData_LABTEST_SAUVEGARDE1_20261126 (RemoveAsync ; Roblox garde ses anciennes versions 30 jours). Refuse tout
--      autre magasin. Le profil LAB habituel n'est jamais touché.

local LAB_GAME_ID = 10779757060
local LAB_PLACE_ID = 97573431489081
local STORE_HABITUEL = "PlayerData_TEST_20261126"
local STORE_DEDIE = "PlayerData_LABTEST_SAUVEGARDE1_20261126"
local USER_ID = 0 -- 0 = le compte connecté à Studio, comme ecrire.luau
local REMETTRE_REGLAGE = true
local EFFACER_CLE = false -- seulement sur décision de Cantin

local LIGNE_HABITUELLE = 'local TEST_STORE_NAME = "' .. STORE_HABITUEL .. '"'
local LIGNE_ESSAI = 'local TEST_STORE_NAME = "' .. STORE_DEDIE .. '" -- ESSAI SAUVEGARDE (temporaire : remettre par nettoyer.luau)'

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local function say(text: string)
	print("[SAUVEGARDE-NETTOYER] " .. text)
end
local function stop(text: string)
	error("[SAUVEGARDE-NETTOYER] ARRÊT : " .. text, 0)
end

if game.GameId ~= LAB_GAME_ID or game.PlaceId ~= LAB_PLACE_ID then
	stop(`pas le LAB (GameId {game.GameId}, PlaceId {game.PlaceId}) : rien n'est touché`)
end
if RunService:IsRunning() then
	stop("un Play tourne : l'arrêter, puis relancer ce script en Edit")
end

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

-- b. Réglage remis.
if REMETTRE_REGLAGE then
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	local config = shared and shared:FindFirstChild("Config")
	local module = config and config:FindFirstChild("GameEnv")
	if module == nil or not module:IsA("ModuleScript") then
		stop("ReplicatedStorage.Shared.Config.GameEnv introuvable")
	end
	local ScriptEditorService = game:GetService("ScriptEditorService")
	local before = ScriptEditorService:GetEditorSource(module)
	local essai = count(before, LIGNE_ESSAI)
	if essai == 0 then
		say(`aucune ligne d'essai dans GameEnv ({#before} octets ; ligne d'origine présente : {count(before, LIGNE_HABITUELLE) == 1}) : rien à remettre`)
	elseif essai > 1 then
		stop("plusieurs lignes d'essai dans GameEnv : le remettre à la main depuis main (git show HEAD:src/shared/Config/GameEnv.luau)")
	else
		local s, e = string.find(before, LIGNE_ESSAI, 1, true)
		local after = string.sub(before, 1, s - 1) .. LIGNE_HABITUELLE .. string.sub(before, e + 1)
		ScriptEditorService:UpdateSourceAsync(module, function()
			return after
		end)
		local now = ScriptEditorService:GetEditorSource(module)
		if count(now, LIGNE_ESSAI) ~= 0 or count(now, LIGNE_HABITUELLE) ~= 1 then
			stop("GameEnv n'a pas repris sa ligne d'origine : le remettre à la main depuis main")
		end
		say(`réglage remis : GameEnv {#before} → {#now} octets (3699 à 40036831) ; TEST_STORE_NAME = « {STORE_HABITUEL} »`)
	end
end

-- c. Clé de test effacée (seulement si demandé).
if EFFACER_CLE then
	if STORE_DEDIE == STORE_HABITUEL or not string.find(STORE_DEDIE, "LABTEST", 1, true) then
		stop("refus : on n'efface que dans un magasin dédié LABTEST")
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
	local store = DataStoreService:GetDataStore(STORE_DEDIE)
	local ok, err = pcall(function()
		return store:RemoveAsync(key)
	end)
	if not ok then
		stop(`effacement impossible : {err}`)
	end
	say(`clé {key} effacée du magasin « {STORE_DEDIE} » (anciennes versions gardées 30 jours par Roblox)`)
else
	say(`clé de test gardée (EFFACER_CLE = false) : magasin « {STORE_DEDIE} »`)
end
say("fini. Le LAB est revenu au réglage habituel (ne le publier qu'ensuite).")

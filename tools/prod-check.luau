--!strict
--[[
	tools/prod-check.luau : contrôle avant la publication en PROD (DEV-063, liaison L-032 et L-143 ;
	check-up a417, M1, R16, R17, R18, R22, R23)
	Mode d'emploi complet : docs/claude/notes/publication-prod.md, étape 4.

	À exécuter dans Studio, en mode Edit (barre de commande ou MCP execute_luau), sur une COPIE
	locale de la place DEV : Fichier > Enregistrer dans un fichier, puis ouvrir ce fichier. Jamais
	dans la session Team Create de la place DEV : un retrait y serait appliqué pour tout le monde,
	vitrine de Clément comprise.

	Vérifications en lecture seule (09/12), en tête du rapport, rouge = ne pas publier, orange = à regarder, vert = bon :
	  Ids PROD (jamais 0 pour ce qui est vendu, jamais un Id de DEV), Config/GameEnv et ProductIds.Environment, interrupteurs de
	  Config/Features contre Config/LaunchProfile, attribut LaunchProfile de ServerScriptService, attributs de test, dossiers de
	  travail sans « _ ». Elles passent avant le nettoyage et ne modifient jamais rien (RETIRER ou non).

	Rapport du nettoyage, toujours :
	  - dossiers de travail à retirer avant la PROD, règle par règle, avec leur nombre d'objets :
	      1. tout enfant de Workspace dont le nom commence par « _ » (_SHOWROOM_CLEMENT, _INBOX_CLEMENT,
	         _SANDBOX_IRONIX, _PROTO_*, _BENCH_*, _PREVIEW_*, _APERCU_*, _EXEMPLE_STUDS…, R16) ;
	      2. tout enfant de ServerStorage dont le nom commence par « _ » (_GREYBOX_REMPLACE,
	         _BENCH_AURAS, _UI_RETIREE, _HUB_RETIRE, _ARBRES_REMPLACES…, R17) ;
	      3. ServerStorage/MapBackups (sauvegardes de la map, R18) ;
	      4. ServerStorage/Assets/MapBackup_* et ServerStorage/Assets/_Sauvegarde_* (R18) ;
	      5. FX_Auras_Import et FX_Eclair_Cloud (imports bruts d'effets), à la racine de ServerStorage,
	         de ServerStorage/Assets, de ReplicatedStorage ou du Workspace ;
	      6. ReplicatedStorage/GuiAnimatorPlugin (restes d'un plugin, R22) ;
	      7. tout enfant de TestService (LuauLSP_Settings…, R23) ;
	  - packs piégés du Creator Store (L-143), cherchés dans toute la place, même hors des dossiers :
	    « Aura Pack Premium By Sanzzzzz » et « THE ULTRA VFX AND PARTICLES PACK » ;
	  - scripts suspects, où qu'ils soient : Script « Runtime », LocalScript « ScreenBuilder »,
	    attribut DesactiveParClaude (scripts des packs désactivés le 2026-11-14), source qui contient
	    require(<numéro>), loadstring, getfenv/setfenv ou HttpService ;
	  - scripts rangés hors des dossiers de code (ServerScriptService/Server,
	    StarterPlayerScripts/Client, ReplicatedStorage/Shared, ReplicatedStorage/Packages) : seuls
	    les FX_<Nom> (Script, RunContext = Client) sont admis (CLAUDE.md), ils sont listés à part ;
	  - HttpService.HttpEnabled (doit être false : le jeu n'appelle aucun site) ;
	  - attributs de test laissés sur le Workspace : tout nom qui finit par Test, Debug, Now, SkipTo
	    ou Reset, plus AntiCheatStrict (crochets réservés à Studio, inoffensifs en ligne, mais à ne
	    pas publier) ;
	  - un bilan : nombre d'objets trouvés (puis retirés) par règle ;
	  - rappel : la sortie du ContractChecker se lit en Play (aucune ligne rouge).
	Retrait : mettre RETIRER = true ci-dessous. Sont retirés les dossiers de travail des règles 1 à 7,
	les packs piégés, les scripts du piège nommés Runtime ou ScreenBuilder et les attributs de test.
	Les autres alertes (require d'un numéro, script hors des dossiers de code…) se regardent à la
	main : le script ne les supprime jamais seul. Il refuse si la place est publiée
	(game.PlaceId ~= 0) : un fichier ouvert depuis le disque a un PlaceId de 0. Un point
	d'historique est posé avant, Ctrl+Z annule.
	Jamais retirés : ServerStorage/AnimRigs et ServerStorage/RBX_ANIMSAVES, les rigs et brouillons
	d'animation de Clément (CLAUDE.md), ni rien dans les dossiers de code. Ils restent côté serveur,
	aucun joueur ne les reçoit.
	Ensuite : relancer avec RETIRER = false (rapport propre attendu), Play, puis
	Fichier > Publier sur Roblox sous… > la place PROD du groupe, puis fermer la copie.
]]

local RETIRER = false

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local TestService = game:GetService("TestService")
local Workspace = game:GetService("Workspace")

-- Jamais retirés, même s'ils tombent sous une règle (CLAUDE.md : rigs et brouillons de Clément).
local PROTECTED: { Instance } = {}
for _, name in { "AnimRigs", "RBX_ANIMSAVES" } do
	local inst = ServerStorage:FindFirstChild(name)
	if inst then
		table.insert(PROTECTED, inst)
	end
end

-- Packs du Creator Store aux scripts piégés (L-143), cherchés par nom dans toute la place.
local TRAPPED_PACKS = { "Aura Pack Premium By Sanzzzzz", "THE ULTRA VFX AND PARTICLES PACK" }

-- Noms des scripts du piège (L-143) : retirés avec RETIRER = true.
local TRAP_SCRIPT_NAMES: { [string]: string } = { Runtime = "Script", ScreenBuilder = "LocalScript" }

-- Motifs suspects dans une source (L-143 : HttpService active, puis require d'un numéro).
local SUSPECT_PATTERNS: { { pattern: string, why: string } } = {
	{ pattern = "require%s*%(%s*%d", why = "require d'un numéro (module chargé depuis le site)" },
	{ pattern = "loadstring", why = "loadstring" },
	{ pattern = "[gs]etfenv", why = "getfenv/setfenv" },
	{ pattern = "HttpService", why = "HttpService" },
	{ pattern = "HttpEnabled", why = "HttpEnabled" },
}

-- Attributs de test lus par le code en Studio seulement, tous sur le Workspace (SkillTest,
-- PotionTest, TruckSpawnNow, NightSkipTo, TutorialReset, ChaseDebug…) : reconnus par leur suffixe.
-- Vérifié le 2026-11-24 : aucun attribut de jeu de src/ ne finit ainsi. Un attribut de jeu nouveau
-- ne doit pas prendre un de ces suffixes.
local TEST_SUFFIXES = { "Test", "Debug", "Now", "SkipTo", "Reset" }
-- Attributs de test sans ces suffixes (AntiCheatService).
local TEST_ATTRIBUTES = { "AntiCheatStrict" }

-- Dossiers de code d'Ironix (Script Sync) et dépendances : leurs scripts sont attendus.
local CODE_ROOTS: { Instance } = {}
for _, pair in { { ServerScriptService, "Server" }, { ReplicatedStorage, "Shared" }, { ReplicatedStorage, "Packages" } } do
	local root = (pair[1] :: Instance):FindFirstChild(pair[2] :: string)
	if root then
		table.insert(CODE_ROOTS, root)
	end
end
local playerScripts = StarterPlayer:FindFirstChild("StarterPlayerScripts")
local clientRoot = playerScripts and playerScripts:FindFirstChild("Client")
if clientRoot then
	table.insert(CODE_ROOTS, clientRoot)
end

local function inCodeRoot(inst: Instance): boolean
	for _, root in CODE_ROOTS do
		if inst:IsDescendantOf(root) then
			return true
		end
	end
	return false
end

local function isProtected(inst: Instance): boolean
	for _, keep in PROTECTED do
		-- protégé lui-même, dedans, ou le contenant (retirer le parent emporterait les rigs)
		if inst == keep or inst:IsDescendantOf(keep) or keep:IsDescendantOf(inst) then
			return true
		end
	end
	return inCodeRoot(inst)
end

local function readSource(inst: Instance): string?
	local ok, source = pcall(function()
		return (inst :: any).Source
	end)
	return if ok and type(source) == "string" then source else nil
end

local function startsWith(text: string, prefix: string): boolean
	return string.sub(text, 1, #prefix) == prefix
end

local function endsWith(text: string, suffix: string): boolean
	return #text > #suffix and string.sub(text, -#suffix) == suffix
end

local lines: { string } = {}
-- Objets à retirer, chacun avec sa règle ; bilan par règle (objets = l'objet et ses descendants).
type Rule = { label: string, roots: number, objects: number, removed: number }
local rules: { Rule } = {}
local toRemove: { { inst: Instance, rule: Rule } } = {}

local function newRule(label: string): Rule
	local rule: Rule = { label = label, roots = 0, objects = 0, removed = 0 }
	table.insert(rules, rule)
	return rule
end

local function insideRemoved(inst: Instance): boolean
	for _, entry in toRemove do
		if inst == entry.inst or inst:IsDescendantOf(entry.inst) then
			return true
		end
	end
	return false
end

local function mark(inst: Instance, rule: Rule, why: string)
	if insideRemoved(inst) then
		return
	end
	if isProtected(inst) then
		table.insert(lines, `Gardé (protégé) : {inst:GetFullName()} (règle « {rule.label} »)`)
		return
	end
	local count = 1 + #inst:GetDescendants()
	rule.roots += 1
	rule.objects += count
	table.insert(toRemove, { inst = inst, rule = rule })
	table.insert(lines, `À retirer : {inst:GetFullName()} ({count} objets, {why})`)
end

-- 0. Vérifications en lecture seule (rouge = ne pas publier, orange = à regarder, vert = bon). Elles passent avant tout
-- retrait et ne modifient rien : les modules de Config sont seulement lus (require ; en Edit, Config/Features rend le
-- fichier tel quel, sans clé distante ni profil). Un module illisible est un rouge, jamais une erreur du script.
local PROD_GAME_ID = 10774998269 -- le jeu PROD (CLAUDE.md), à comparer à Config/GameEnv
local PROD_PLACE_ID = 121215476173365 -- la place PROD
local verdicts: { { level: string, text: string } } = {}
local function say(level: string, text: string)
	table.insert(verdicts, { level = level, text = text })
end

local function joinNames(names: { string }, limit: number): string
	local shown: { string } = {}
	for index = 1, math.min(#names, limit) do
		shown[index] = names[index]
	end
	local text = table.concat(shown, ", ")
	if #names > limit then
		text ..= ` … ({#names} en tout)`
	end
	return text
end

-- Un module de ReplicatedStorage/Shared (chemin sous Shared), ou nil avec un rouge.
local function loadShared(path: string): any?
	local inst: Instance? = ReplicatedStorage:FindFirstChild("Shared")
	for part in string.gmatch(path, "[^/]+") do
		inst = if inst then inst:FindFirstChild(part) else nil
	end
	if inst == nil or not inst:IsA("ModuleScript") then
		say("ROUGE", `module introuvable : ReplicatedStorage/Shared/{path} (contrôles liés non faits)`)
		return nil
	end
	local ok, result = pcall(require, inst :: any)
	if not ok then
		say("ROUGE", `module illisible : Shared/{path} : {tostring(result)}`)
		return nil
	end
	return result
end

local Features: any = loadShared("Config/Features")
local GameEnv: any = loadShared("Config/GameEnv")
local ProductIds: any = loadShared("Config/ProductIds")
local Monetization: any = loadShared("Config/Monetization")
local Badges: any = loadShared("Config/Badges")
local LaunchMode: any = loadShared("Config/LaunchMode")
local LaunchProfileData: any = loadShared("Config/LaunchProfile")
local LaunchProfile: any = loadShared("LaunchProfile")

-- 0.1 Environnement : ce jeu doit être lu comme la PROD (ni DEV, ni TEST, ni LAB).
do
	local gameId: number = game.GameId
	local placeId: number = game.PlaceId
	if placeId ~= 0 and placeId ~= PROD_PLACE_ID then
		say("ROUGE", `Environnement : PlaceId {placeId} n'est pas la place PROD ({PROD_PLACE_ID}) : ne pas publier depuis cette place`)
	elseif placeId == 0 then
		say("VERT", "Environnement : copie locale (PlaceId 0), la place PROD se reconnaît à la publication")
	else
		say("VERT", `Environnement : place PROD {placeId}`)
	end
	if GameEnv ~= nil then
		if GameEnv.ProdGameId ~= PROD_GAME_ID then
			say("ROUGE", `Environnement : Config/GameEnv.ProdGameId = {tostring(GameEnv.ProdGameId)}, attendu {PROD_GAME_ID}`)
		end
		local who: { string } = {}
		if GameEnv.IsDevFor(gameId) then
			table.insert(who, "DEV")
		end
		if GameEnv.IsTestFor(gameId) then
			table.insert(who, "TEST ou LAB")
		end
		if #who > 0 then
			say("ROUGE", `Environnement : GameId {gameId} est reconnu comme {table.concat(who, " et ")} par Config/GameEnv, pas comme la PROD`)
		elseif gameId == PROD_GAME_ID then
			say("VERT", `Environnement : GameId {gameId} reconnu comme la PROD par Config/GameEnv`)
		elseif gameId == 0 then
			say("VERT", "Environnement : GameId 0 (copie locale) : ni DEV ni TEST pour Config/GameEnv, lu comme la PROD")
		else
			say("ORANGE", `Environnement : GameId {gameId} inconnu de Config/GameEnv (lu comme la PROD : à confirmer)`)
		end
	end
	if ProductIds ~= nil then
		if ProductIds.Environment == "Dev" then
			say("ROUGE", "Environnement : Config/ProductIds.Environment = « Dev » (les Ids de DEV seraient vendus en PROD) ; remettre « Auto »")
		elseif ProductIds.Environment == "Prod" then
			say("ORANGE", "Environnement : Config/ProductIds.Environment = « Prod » (forcé) ; le réglage normal est « Auto »")
		elseif ProductIds.Environment ~= "Auto" then
			say("ROUGE", `Environnement : Config/ProductIds.Environment = {tostring(ProductIds.Environment)} (attendu « Auto »)`)
		end
		if ProductIds.IsDev == true or ProductIds.IsTest == true then
			say("ROUGE", `Environnement : Config/ProductIds lit ce jeu comme DEV ou TEST (IsDev {tostring(ProductIds.IsDev)}, IsTest {tostring(ProductIds.IsTest)})`)
		elseif ProductIds.PurchasesDisabled == true then
			say("ROUGE", "Environnement : Config/ProductIds.PurchasesDisabled = true (aucun achat Robux ne passerait)")
		else
			say("VERT", `Environnement : Config/ProductIds.Environment = {tostring(ProductIds.Environment)}, ce jeu est lu comme la PROD, achats ouverts`)
		end
	end
end

-- 0.2 Ids PROD des gamepasses, produits, paliers, boosts, caisse et badges.
do
	local devIds: { [number]: string } = {}
	if ProductIds ~= nil and type(ProductIds.Dev) == "table" then
		for key, id in ProductIds.Dev do
			if type(id) == "number" and id ~= 0 then
				devIds[id] = tostring(key)
			end
		end
	end
	if Badges ~= nil and type(Badges.List) == "table" then
		for _, badge in Badges.List do
			if type(badge.DevId) == "number" and badge.DevId ~= 0 then
				devIds[badge.DevId] = `badge {tostring(badge.Key)}`
			end
		end
	end
	if Monetization ~= nil then
		local offers: { { label: string, id: any, ready: boolean, retired: boolean, key: string } } = {}
		for _, pass in Monetization.Passes do
			table.insert(offers, { label = `gamepass {pass.Key}`, id = pass.Id, ready = pass.Ready == true, retired = false, key = pass.Key })
		end
		for _, product in Monetization.Products do
			if type(product.Tiers) == "table" then
				for index, tier in product.Tiers do
					table.insert(offers, { label = `produit {product.Key}{index}`, id = tier.Id, ready = product.Ready == true, retired = false, key = product.Key })
				end
				if type(product.RetiredTiers) == "table" then
					for index, tier in product.RetiredTiers do
						table.insert(offers, { label = `produit {product.Key}{index} (palier coupé)`, id = tier.Id, ready = true, retired = true, key = product.Key })
					end
				end
			else
				table.insert(offers, { label = `produit {product.Key}`, id = product.Id, ready = product.Ready == true, retired = false, key = product.Key })
			end
		end
		for _, shopBoost in Monetization.ShopBoosts do
			local boost: any = shopBoost.Boost
			table.insert(offers, { label = `boost {shopBoost.Key}`, id = boost.Id, ready = boost.Ready == true, retired = false, key = shopBoost.Key })
		end
		if Monetization.Crate ~= nil and Monetization.Crate.Live == true then
			for _, pack in Monetization.Crate.Packs do
				table.insert(offers, { label = `caisse exclusive x{pack.Count}`, id = pack.Id, ready = true, retired = false, key = "Crate" })
			end
		end
		-- L-440 : armes et trails en Robux (Monetization.ItemRobux) ; vendus seulement avec Features.CosmeticRobuxBuy allumé
		-- en PROD : un Id à 0 avec Ready est alors un rouge (le bouton dirait « Soon » sur toutes les cartes).
		if type(Monetization.ItemRobux) == "table" and type(Monetization.ItemRobux.Offers) == "table" then
			local itemsOn = Features ~= nil and Features.CosmeticRobuxBuy == true
			for _, offer in Monetization.ItemRobux.Offers do
				table.insert(offers, { label = `produit {offer.Key} (arme ou trail en Robux)`, id = offer.Id, ready = itemsOn and offer.Ready == true, retired = false, key = offer.Key })
			end
		end
		local sold, unready = 0, 0
		local seen: { [number]: string } = {}
		for _, offer in offers do
			local id = offer.id
			if type(id) ~= "number" then
				say("ROUGE", `Id PROD : {offer.label} : Id absent ou illisible ({tostring(id)})`)
			elseif id == 0 then
				if offer.retired then
					say("ORANGE", `Id PROD : {offer.label} : Id à 0 (l'Id d'un palier coupé ne se supprime jamais : à remettre)`)
				elseif offer.ready and offer.key == "Luck3" and Features ~= nil and Features.Luck3OnHold == true then
					say("ORANGE", "Id PROD : produit Luck3 lu 0 exprès (Features.Luck3OnHold : ×3 Luck en attente d'une décision de Cantin)")
				elseif offer.ready then
					say("ROUGE", `Id PROD : {offer.label} est vendu (Ready) mais son Id vaut 0`)
				else
					unready += 1
				end
			else
				if devIds[id] ~= nil then
					say("ROUGE", `Id PROD : {offer.label} = {id} est un Id de DEV ({devIds[id]})`)
				end
				if seen[id] ~= nil then
					say("ROUGE", `Id PROD : {offer.label} = {id} déjà utilisé par {seen[id]}`)
				end
				seen[id] = offer.label
				if offer.ready and not offer.retired then
					sold += 1
				end
			end
		end
		say("VERT", `Id PROD : {#offers} offres lues, {sold} vendues avec un Id non nul, {unready} pas encore créées (non vendues)`)
		if sold > 0 and Features ~= nil and Features.RobuxShop ~= true then
			say("ORANGE", "Id PROD : Features.RobuxShop est éteint dans Config/Features : aucune de ces offres ne se vendrait en PROD")
		end
	end
	if Badges ~= nil and type(Badges.List) == "table" then
		local badgeIds: { [number]: string } = {}
		local bad = 0
		for _, badge in Badges.List do
			local id = badge.Id
			local key = tostring(badge.Key)
			if type(id) ~= "number" or id == 0 then
				bad += 1
				say(if Features ~= nil and Features.Badges == false then "ORANGE" else "ROUGE", `Badge {key} : Id PROD absent ou à 0`)
			elseif devIds[id] ~= nil then
				bad += 1
				say("ROUGE", `Badge {key} : Id PROD {id} est un Id de DEV ({devIds[id]})`)
			elseif badgeIds[id] ~= nil then
				bad += 1
				say("ROUGE", `Badge {key} : Id PROD {id} déjà utilisé par {badgeIds[id]}`)
			else
				badgeIds[id] = key
			end
		end
		if bad == 0 then
			say("VERT", `Badges : {#Badges.List} Ids PROD non nuls, distincts, aucun n'est un Id de DEV`)
		end
	end
end

-- 0.3 Interrupteurs PROD de Config/Features contre le profil de Config/LaunchProfile (même calcul que le jeu :
-- Shared/LaunchProfile.Gaps ; les variantes XDev, lues false en PROD, ne comptent pas).
do
	if Features ~= nil and LaunchProfile ~= nil and LaunchMode ~= nil then
		local names: { string } = LaunchProfile.Names()
		if #names == 0 then
			say("ROUGE", "Interrupteurs : aucun profil dans Config/LaunchProfile (rien à comparer)")
		end
		for _, name in names do
			local okGaps, gaps = pcall(LaunchProfile.Gaps, name, Features)
			if not okGaps then
				say("ROUGE", `Interrupteurs : comparaison au profil « {name} » impossible : {tostring(gaps)}`)
				continue
			end
			local shouldBeOn: { string } = {}
			local shouldBeOff: { string } = {}
			for _, gap in gaps do
				local base = string.sub(gap.Switch, 1, -4)
				local isVariant = #gap.Switch > 3 and string.sub(gap.Switch, -3) == "Dev" and type(Features[base]) == "boolean"
				if not isVariant then
					table.insert(if gap.Want then shouldBeOn else shouldBeOff, gap.Switch)
				end
			end
			if #shouldBeOn + #shouldBeOff == 0 then
				say("VERT", `Interrupteurs : Config/Features (valeurs PROD) = profil « {name} » de Config/LaunchProfile`)
			else
				if #shouldBeOn > 0 then
					say("ROUGE", `Interrupteurs : {#shouldBeOn} allumé(s) par le profil « {name} » mais éteint(s) dans Config/Features : {joinNames(shouldBeOn, 40)}`)
				end
				if #shouldBeOff > 0 then
					say("ROUGE", `Interrupteurs : {#shouldBeOff} éteint(s) par le profil « {name} » mais allumé(s) dans Config/Features : {joinNames(shouldBeOff, 40)}`)
				end
			end
		end
		local okFp, fingerprint = pcall(LaunchProfile.Fingerprint)
		if okFp and LaunchProfileData ~= nil and LaunchProfileData.Fingerprint ~= fingerprint then
			say("ROUGE", `Interrupteurs : Config/LaunchProfile retouché à la main (empreinte {tostring(LaunchProfileData.Fingerprint)} ≠ recalculée {tostring(fingerprint)}) ; relancer tools/ironix/profil-lancement.pl`)
		end
		local okStruct, structureRaw = pcall(LaunchProfile.Structure, Features)
		local structure: any = structureRaw
		if okStruct and (#structure.NoSwitch > 0 or #structure.NotInTable > 0) then
			say("ORANGE", `Interrupteurs : le profil n'est plus à jour de Config/Features ({#structure.NoSwitch} fonction(s) du tableau sans interrupteur, {#structure.NotInTable} interrupteur(s) absent(s) du tableau, lus comme le fichier) ; perl tools/ironix/profil-lancement.pl --verifier`)
		end
	end
end

-- 0.4 Attribut LaunchProfile de ServerScriptService (posé pour la séance V1 candidate : ne vaut jamais en PROD, mais ne doit pas rester).
do
	local attributeName = "LaunchProfile"
	if LaunchMode ~= nil and type(LaunchMode.StudioAttribute) == "string" then
		attributeName = LaunchMode.StudioAttribute
	end
	local value = ServerScriptService:GetAttribute(attributeName)
	if value ~= nil then
		say("ROUGE", `Attribut {attributeName} = {tostring(value)} sur ServerScriptService : l'effacer avant de publier (game.ServerScriptService:SetAttribute("{attributeName}", nil))`)
	else
		say("VERT", `Attribut {attributeName} absent de ServerScriptService`)
	end
end

-- 0.5 Attributs de test restés sur le Workspace et dossiers de travail sans préfixe « _ ».
do
	local found: { string } = {}
	for name in Workspace:GetAttributes() do
		local isTest = table.find(TEST_ATTRIBUTES, name) ~= nil
		for _, suffix in TEST_SUFFIXES do
			if endsWith(name, suffix) then
				isTest = true
			end
		end
		if isTest then
			table.insert(found, name)
		end
	end
	table.sort(found)
	if #found > 0 then
		say("ORANGE", `Attributs de test sur le Workspace : {joinNames(found, 30)} (RETIRER = true les efface)`)
	else
		say("VERT", "Aucun attribut de test sur le Workspace")
	end

	-- Noms de travail (en minuscules) cherchés dans les enfants directs des conteneurs ; ceux en « _ » ou déjà
	-- couverts par les règles de nettoyage (MapBackups, MapBackup_*) ne sont pas redits.
	local WORK_WORDS = { "greybox", "grey_", "gray", "backup", "sauvegarde", "sandbox", "inbox", "showroom", "proto", "preview", "apercu", "ancien", "old_", "_old", "tmp", "temp_", "copie", "copy" }
	local containers: { Instance } = { Workspace, ServerStorage, ReplicatedStorage }
	local subPairs: { { any } } = { { Workspace, "Map" }, { ServerStorage, "Assets" }, { ReplicatedStorage, "Assets" } }
	for _, pair in subPairs do
		local sub = (pair[1] :: Instance):FindFirstChild(pair[2] :: string)
		if sub then
			table.insert(containers, sub)
		end
	end
	local work: { string } = {}
	for _, container in containers do
		for _, child in container:GetChildren() do
			if startsWith(child.Name, "_") or child.Name == "MapBackups" or startsWith(child.Name, "MapBackup_") then
				continue
			end
			local lower = string.lower(child.Name)
			for _, word in WORK_WORDS do
				if string.find(lower, word, 1, true) then
					table.insert(work, child:GetFullName())
					break
				end
			end
		end
	end
	if #work > 0 then
		say("ORANGE", `Dossiers de travail sans préfixe « _ » : {joinNames(work, 20)} (à renommer en _… ou à retirer ; le nettoyage ne les voit pas)`)
	else
		say("VERT", "Aucun dossier de travail sans préfixe « _ » (Greybox, Backup, Sandbox, Proto…)")
	end
end

-- Bilan des vérifications : rouges d'abord, puis orange, puis vert.
local verdictLines: { string } = {}
local colorCount: { [string]: number } = { ROUGE = 0, ORANGE = 0, VERT = 0 }
for _, level in { "ROUGE", "ORANGE", "VERT" } do
	for _, verdict in verdicts do
		if verdict.level == level then
			colorCount[level] += 1
			table.insert(verdictLines, `[{level}] {verdict.text}`)
		end
	end
end
local verdictTitle = if colorCount.ROUGE > 0
	then "NE PAS PUBLIER"
	elseif colorCount.ORANGE > 0 then "À REGARDER avant de publier"
	else "RIEN À SIGNALER"
table.insert(verdictLines, 1, `=== VÉRIFICATIONS PROD (lecture seule) : {colorCount.ROUGE} rouge(s), {colorCount.ORANGE} orange(s), {colorCount.VERT} vert(s) : {verdictTitle} ===`)
table.insert(verdictLines, "=== Nettoyage de la place (détail) ===")

-- 1. Dossiers de travail.
local ruleWorkspace = newRule("Workspace/_*")
for _, child in Workspace:GetChildren() do
	if startsWith(child.Name, "_") then
		mark(child, ruleWorkspace, "dossier de travail du Workspace")
	end
end
local ruleServerStorage = newRule("ServerStorage/_*")
for _, child in ServerStorage:GetChildren() do
	if startsWith(child.Name, "_") then
		mark(child, ruleServerStorage, "dossier de travail de ServerStorage")
	end
end
local ruleBackups = newRule("ServerStorage/MapBackups")
local mapBackups = ServerStorage:FindFirstChild("MapBackups")
if mapBackups then
	mark(mapBackups, ruleBackups, "sauvegardes de la map")
end
local ruleAssetBackups = newRule("ServerStorage/Assets/MapBackup_* et _Sauvegarde_*")
local serverAssets = ServerStorage:FindFirstChild("Assets")
if serverAssets then
	for _, child in serverAssets:GetChildren() do
		if startsWith(child.Name, "MapBackup_") or startsWith(child.Name, "_Sauvegarde_") then
			mark(child, ruleAssetBackups, "sauvegarde rangée dans les assets")
		end
	end
end
local ruleFxImports = newRule("FX_Auras_Import, FX_Eclair_Cloud")
local fxParents: { Instance } = { ServerStorage, ReplicatedStorage, Workspace }
if serverAssets then
	table.insert(fxParents, serverAssets)
end
for _, parent in fxParents do
	for _, name in { "FX_Auras_Import", "FX_Eclair_Cloud" } do
		local inst = parent:FindFirstChild(name)
		if inst then
			mark(inst, ruleFxImports, "import brut d'effets")
		end
	end
end
local rulePlugin = newRule("ReplicatedStorage/GuiAnimatorPlugin")
local guiPlugin = ReplicatedStorage:FindFirstChild("GuiAnimatorPlugin")
if guiPlugin then
	mark(guiPlugin, rulePlugin, "restes d'un plugin, envoyés à chaque joueur")
end
local ruleTestService = newRule("TestService/*")
for _, child in TestService:GetChildren() do
	mark(child, ruleTestService, "réglages d'outils de développement")
end
if #toRemove == 0 then
	table.insert(lines, "Aucun dossier de travail : rien à retirer")
end

-- 2. Packs piégés (L-143), dans toute la place.
local rulePacks = newRule("Packs piégés (L-143)")
local packCount = 0
for _, inst in game:GetDescendants() do
	if table.find(TRAPPED_PACKS, inst.Name) then
		packCount += 1
		if insideRemoved(inst) then
			table.insert(lines, `Pack piégé (L-143) : {inst:GetFullName()} (dans un dossier déjà retiré)`)
		else
			mark(inst, rulePacks, "pack piégé de L-143")
		end
	end
end
if packCount == 0 then
	table.insert(lines, "Aucun pack piégé de L-143")
end

-- 3. Scripts : pièges, sources suspectes, scripts hors des dossiers de code.
local ruleTrapScripts = newRule("Scripts du piège (Runtime, ScreenBuilder)")
local suspects, outside, fxScripts = 0, 0, 0
for _, inst in game:GetDescendants() do
	if not inst:IsA("LuaSourceContainer") then
		continue
	end
	local where = inst:GetFullName()
	local reasons: { string } = {}
	local expected = TRAP_SCRIPT_NAMES[inst.Name]
	if expected and inst.ClassName == expected then
		table.insert(reasons, `{expected} « {inst.Name} » du piège`)
		mark(inst, ruleTrapScripts, "script du piège de L-143")
	end
	if inst:GetAttribute("DesactiveParClaude") ~= nil then
		table.insert(reasons, "désactivé par Claude (pack de L-143)")
	end
	if not inCodeRoot(inst) then
		local source = readSource(inst)
		if source then
			for _, p in SUSPECT_PATTERNS do
				if string.find(source, p.pattern) then
					table.insert(reasons, p.why)
				end
			end
		end
	end
	if #reasons > 0 then
		suspects += 1
		table.insert(lines, `Script suspect : {where} [{inst.ClassName}] : {table.concat(reasons, ", ")}`)
	elseif not inCodeRoot(inst) and not insideRemoved(inst) then
		local isFx = inst:IsA("Script") and string.sub(inst.Name, 1, 3) == "FX_"
			and (inst :: Script).RunContext == Enum.RunContext.Client
		if isFx then
			fxScripts += 1
			table.insert(lines, `Effet visuel admis : {where} (vérifier : décor unique, visuel seulement)`)
		else
			outside += 1
			table.insert(lines, `Script hors des dossiers de code : {where} [{inst.ClassName}] (à regarder, à retirer s'il ne sert pas)`)
		end
	end
end
if suspects == 0 then
	table.insert(lines, "Aucun script suspect (Runtime, ScreenBuilder, require d'un numéro, loadstring, HttpService)")
end
if outside == 0 then
	table.insert(lines, `Aucun script hors des dossiers de code ({fxScripts} effet(s) FX_ admis)`)
end

-- 4. HttpService : le jeu n'appelle aucun site.
if HttpService.HttpEnabled then
	table.insert(lines, "ALERTE : HttpService.HttpEnabled = true. Le couper (Paramètres du jeu > Sécurité) et chercher qui l'a activé (L-143)")
else
	table.insert(lines, "HttpService.HttpEnabled = false : bien")
end

-- 5. Attributs de test (suffixes, plus la liste à part).
local function isTestAttribute(name: string): boolean
	if table.find(TEST_ATTRIBUTES, name) then
		return true
	end
	for _, suffix in TEST_SUFFIXES do
		if endsWith(name, suffix) then
			return true
		end
	end
	return false
end

local canRemove = RETIRER and game.PlaceId == 0
local testAttributes: { string } = {}
for name in Workspace:GetAttributes() do
	if isTestAttribute(name) then
		table.insert(testAttributes, name)
	end
end
table.sort(testAttributes)
for _, name in testAttributes do
	table.insert(lines, `Attribut de test sur le Workspace : {name} = {tostring(Workspace:GetAttribute(name))} (à effacer)`)
end
if #testAttributes == 0 then
	table.insert(lines, "Aucun attribut de test sur le Workspace")
end

-- Retrait sur la copie locale.
local attributesRemoved = 0
if RETIRER and (#toRemove > 0 or #testAttributes > 0) then
	if not canRemove then
		table.insert(lines, `Retrait refusé : place publiée (PlaceId {game.PlaceId}). Ouvre une copie locale (Fichier > Enregistrer dans un fichier)`)
	else
		ChangeHistoryService:SetWaypoint("Avant prod-check")
		for _, entry in toRemove do
			if entry.inst.Parent then
				entry.rule.removed += 1 + #entry.inst:GetDescendants()
				entry.inst:Destroy()
			end
		end
		for _, name in testAttributes do
			Workspace:SetAttribute(name, nil)
			attributesRemoved += 1
		end
		ChangeHistoryService:SetWaypoint("prod-check : dossiers de travail, pièges et attributs de test retirés")
	end
end

-- Bilan par règle.
local verb = if canRemove then "retirés" else "à retirer"
table.insert(lines, `Bilan ({verb}) :`)
local totalRoots, totalObjects = 0, 0
for _, rule in rules do
	local objects = if canRemove then rule.removed else rule.objects
	totalRoots += rule.roots
	totalObjects += objects
	table.insert(lines, `  {rule.label} : {rule.roots} dossier(s) ou objet(s), {objects} objets en tout`)
end
local attributesCount = if canRemove then attributesRemoved else #testAttributes
table.insert(lines, `  Attributs de test du Workspace : {attributesCount}`)
table.insert(lines, `  Total : {totalRoots} racine(s), {totalObjects} objets, {attributesCount} attribut(s)`)
if canRemove and (totalObjects > 0 or attributesCount > 0) then
	table.insert(lines, "Ctrl+Z pour annuler le retrait")
end
table.insert(lines, "Reste à faire : relancer avec RETIRER = false (rapport propre), Play sur la copie, aucune ligne rouge du ContractChecker, puis publier sur la place PROD")

local report = table.concat(verdictLines, "\n") .. "\n" .. table.concat(lines, "\n")
print(report)
return report

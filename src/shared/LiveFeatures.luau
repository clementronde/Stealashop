--!strict
-- LiveFeatures (a442, 25/11 ; check-up a417 P5, condition de la décision C2 de Cantin du 24/11) : rallumer ou
-- éteindre un interrupteur de Config/Features en PROD sans republier. Réglages : Config/LiveFeatures ; commande
-- d'admin : server/Services/LiveFeaturesService.
--
-- Branché sur le seul point commun de toutes les lectures, le module Config/Features lui-même : dans un vrai jeu
-- Roblox lancé (Play, serveur en ligne), il renvoie à la place de sa table gelée une table gelée « vivante »
-- (LiveFeatures.Wrap) où chaque `Features.X` lit la valeur en vigueur. Aucun lecteur n'est changé. Hors jeu (Edit,
-- bancs hors Studio où `game` n'est pas un userdata, outils) : la table du fichier, comme avant.
--
-- Valeur en vigueur d'un interrupteur X (booléen de Config/Features), de la plus forte à la plus faible :
--   1. la commande d'admin de ce serveur (interrupteurs de Config/LiveFeatures.Hot seulement, jusqu'à sa fermeture) ;
--   2. ConfigService (Creator Hub > Configs du jeu), clé booléenne KeyPrefix .. X (« Feature_X ») ;
--   3. le profil de fonctions chargé au démarrage (Cantin, 07/12 : « V1Candidate » sur le jeu DEV seulement ; règles et
--      mode d'emploi : Config/LaunchMode, logique : Shared/LaunchProfile) ; profil « Dev » (le défaut) : rien ;
--   4. le fichier Config/Features (clé absente, service muet ou en erreur, valeur qui n'est pas un booléen).
-- Le profil est choisi AVANT toute lecture d'interrupteur (attribut de Studio, ou clé distante lue dans la même réponse
-- de ConfigService que les Feature_X) et ne change plus sur un serveur lancé ; le serveur le dit aux clients par un
-- attribut du module Config/Features posé avant ReadyAttribute, et chaque client applique le même profil.
-- Quand :
--   - au démarrage du serveur, ConfigService est lu AVANT toute lecture d'interrupteur (le premier require de
--     Config/Features attend au plus BootWaitSeconds) : tous les interrupteurs prennent leur valeur au prochain serveur ;
--   - sur un serveur lancé, seuls ceux de Hot changent (ConfigService à chaud, commande d'admin) ; pour les autres,
--     une ligne dans la sortie dit « pris au prochain serveur » : ils sont lus au chargement d'un module ou dans
--     Init / Start (inventaire d'a442), et un changement en route laisserait client et serveur en désaccord ;
--   - ConfigService en erreur au démarrage : le fichier, puis un nouvel essai toutes les RetrySeconds s (réponse
--     tardive : Hot seulement, comme un changement à chaud).
-- Paire X / XDev : inchangée. Chaque clé se surcharge seule ; chaque lecteur garde son « X or (XDev and IsDev) ».
-- LiveFeatures.On(X) fait ce calcul au moment de l'appel (lecture recommandée pour le code neuf).
-- Clients : en lecture seule. Le serveur pose la valeur en vigueur en attribut du module Config/Features (un attribut
-- par interrupteur surchargé, plus ReadyAttribute quand son état est prêt) ; le client attend ReadyAttribute au plus
-- ClientWaitSeconds à son premier require, puis suit AttributeChanged. Le serveur ne lit jamais ces attributs et
-- aucun remote ne touche un interrupteur : un client ne peut rien changer, ni pour lui côté serveur ni pour les autres.
-- Client sans l'état du serveur (chef code, 07/12) : passé ClientWaitSeconds il lit le fichier, et Launch().pending
-- reste vrai jusqu'à l'arrivée de ReadyAttribute (LaunchPending() le dit sans rien allouer, OnLaunch prévient). Lu par
-- Config/ProductIds : un client du jeu DEV publié n'ouvre aucun achat Robux tant qu'il ignore le profil du serveur.
--
-- API
--   LiveFeatures.Wrap(raw, module) -> table      appelé par Config/Features seulement (une fois)
--   LiveFeatures.Get(name) -> any                valeur en vigueur (nil : pas une clé de Config/Features)
--   LiveFeatures.On(name) -> boolean             Get(name) == true, ou Get(name .. "Dev") == true dans le jeu DEV
--   LiveFeatures.Source(name) -> string          "File", "Config", "Admin" (serveur) ; "File" ou "Server" (client)
--   LiveFeatures.OnChanged(fn(name, value)) -> () -> ()   changement à chaud d'un interrupteur ; rend la déconnexion
--   LiveFeatures.SetAdminRule(rule)              serveur : qui est admin de la commande (LiveFeaturesService y branche
--                                                AdminService.IsAdmin, la règle de Config/Admin) ; sans règle, personne
--   LiveFeatures.IsAdmin(player) -> boolean      serveur : la règle branchée (jamais le client, jamais un attribut)
--   LiveFeatures.SetAdmin(player, name, value?) -> (boolean, string)
--       serveur, admin, interrupteur de Hot ; value nil = retire la surcharge d'admin (retour à ConfigService ou au fichier)
--   LiveFeatures.Status() -> Status              état pour la sortie (LiveFeaturesService)
--   LiveFeatures.Launch() -> Launch?             profil de fonctions en vigueur et demandé (LaunchProfileService)
--   LiveFeatures.LaunchPending() -> boolean      client : l'état du serveur n'est pas encore reçu (son profil est inconnu)
--   LiveFeatures.OnLaunch(fn(launch)) -> () -> ()   profil demandé trop tard (jamais appliqué), ou état du serveur
--                                                enfin reçu par le client ; rend la déconnexion
--   LiveFeatures.new(raw, env) -> Live           bancs : une instance sur un environnement simulé

local Settings = require(script.Parent.Config.LiveFeatures)

export type Settings = typeof(Settings)

-- Environnement d'une instance (le vrai jeu : realEnv ; les bancs : un faux).
export type Env = {
	side: string, -- "server" ou "client"
	settings: any, -- Config/LiveFeatures
	module: any, -- Config/Features : SetAttribute, GetAttribute, AttributeChanged (nil : aucun attribut)
	launch: any, -- Shared/LaunchProfile (nil : aucun profil de fonctions, comme avant)
	configService: any, -- ConfigService (serveur ; nil : service absent)
	isDev: () -> boolean,
	clock: () -> number,
	wait: (seconds: number) -> (),
	spawn: (fn: () -> ()) -> (),
	delay: (seconds: number, fn: () -> ()) -> (),
	print: (message: string) -> (),
	warn: (message: string) -> (),
}

export type Status = {
	side: string,
	config: string, -- "ok", "error", "waiting", "absent" (serveur) ; "client"
	overrides: { string }, -- « Nom = valeur (Source) », triés
	hot: { string },
	-- Serveur : clés de ConfigService changées en route pour un interrupteur hors de Hot (« Nom = valeur », triés) :
	-- prises au prochain serveur seulement, ce serveur garde l'ancienne valeur.
	pending: { string },
}

-- Profil de fonctions de ce serveur ou de ce client (Config/LaunchMode).
export type Launch = {
	active: string, -- profil en vigueur (« Dev » : le fichier seul)
	source: string, -- "Default", "Studio", "Config" (serveur) ; "Default", "Server" (client)
	requested: string?, -- profil demandé, même s'il n'a pas pu être chargé
	requestedBy: string?, -- "Studio", "Config", "ConfigLate" (serveur) ; "Server", "ServerLate" (client)
	refused: string?, -- pourquoi le profil demandé n'est pas en vigueur
	late: boolean, -- client : profil reçu après le premier require (modules déjà chargés avec le fichier)
	pending: boolean, -- client : état du serveur pas encore reçu (ReadyAttribute absent) : son profil est inconnu
	fingerprint: string?, -- client : empreinte du module généré annoncée par le serveur
	notes: { string }, -- remarques du choix (clé distante ignorée, attribut mal typé…)
}

export type Live = {
	features: any,
	Get: (name: string) -> any,
	Source: (name: string) -> string,
	On: (name: string) -> boolean,
	OnChanged: (fn: (name: string, value: any) -> ()) -> () -> (),
	SetAdminRule: (rule: (player: any) -> boolean) -> (),
	IsAdmin: (player: any) -> boolean,
	SetAdmin: (player: any, name: string, value: boolean?) -> (boolean, string),
	Status: () -> Status,
	Launch: () -> Launch,
	LaunchPending: () -> boolean,
	OnLaunch: (fn: (launch: Launch) -> ()) -> () -> (),
}

local LiveFeatures = {}

local current: Live? = nil

-- Une instance sur `raw` (la table gelée du fichier) et `env`.
function LiveFeatures.new(raw: { [string]: any }, env: Env): Live
	local settings = env.settings
	local hot: { [string]: boolean } = settings.Hot or {}
	local messages = settings.Messages
	local effective: { [string]: any } = table.clone(raw)
	local fromConfig: { [string]: boolean } = {} -- valeurs de ConfigService en vigueur sur ce serveur
	local fromAdmin: { [string]: boolean } = {} -- surcharges d'admin de ce serveur (Hot)
	local seen: { [string]: string } = {} -- serveur : dernière valeur de ConfigService notée « prochain serveur »
	local listeners: { (string, any) -> () } = {}
	local warned: { [string]: boolean } = {}
	local configState = if env.side == "server" then "absent" else "client"
	local booted = false
	-- Profil de fonctions (Shared/LaunchProfile ; nil : aucun, comme avant) : `layer` = ses valeurs, posées sous les clés
	-- de ConfigService et la commande d'admin, au-dessus du fichier. nil = profil par défaut, le fichier seul.
	local launch: any = env.launch
	local launchDefault: string = if launch ~= nil then launch.Default else "Dev"
	local launchPrefix: string = if launch ~= nil then launch.Settings.LogPrefix else "[LaunchProfile]"
	local layer: { [string]: boolean }? = nil
	local launchState: Launch = { active = launchDefault, source = "Default", late = false, pending = false, notes = {} }
	local launchListeners: { (Launch) -> () } = {}
	local studioChoice: string? = nil
	local seenRemote: string? = nil

	local function warnOnce(key: string, message: string)
		if not warned[key] then
			warned[key] = true
			env.warn(message)
		end
	end

	local function isFlag(name: any): boolean
		return type(name) == "string" and type(raw[name]) == "boolean"
	end

	local function fire(name: string, value: any)
		for _, fn in table.clone(listeners) do
			local ok, err = pcall(fn :: any, name, value)
			if not ok then
				env.warn(`[LiveFeatures] écouteur de {name} en erreur : {err}`)
			end
		end
	end

	-- Serveur : valeur en vigueur et sa source.
	local function resolve(name: string): (any, string)
		local admin = fromAdmin[name]
		if admin ~= nil then
			return admin, "Admin"
		end
		local config = fromConfig[name]
		if config ~= nil then
			return config, "Config"
		end
		local profiled = if layer ~= nil then layer[name] else nil
		if profiled ~= nil then
			return profiled, "Profile"
		end
		return raw[name], "File"
	end

	-- Serveur : la valeur en vigueur part aux clients (attribut du module ; absent = le fichier).
	local function publish(name: string)
		local module = env.module
		if module == nil then
			return
		end
		local value, source = resolve(name)
		local ok, err = pcall(function()
			-- Une valeur du profil ne part pas interrupteur par interrupteur : le client applique le même profil.
			module:SetAttribute(name, if source == "File" or source == "Profile" then nil else value)
		end)
		if not ok then
			warnOnce(`attr:{name}`, `[LiveFeatures] attribut {name} pas posé : {err}`)
		end
	end

	-- Serveur : recalcule un interrupteur, le publie, prévient les écouteurs s'il a changé.
	local function apply(name: string)
		local value = resolve(name)
		local before = effective[name]
		effective[name] = value
		publish(name)
		if before ~= value then
			fire(name, value)
		end
	end

	-- Serveur : les valeurs booléennes de ConfigService, par interrupteur (les autres types : ignorés, une ligne).
	local function readConfig(snapshot: any): { [string]: boolean }
		local out: { [string]: boolean } = {}
		for name, fileValue in raw do
			if type(fileValue) == "boolean" then
				local key = settings.KeyPrefix .. name
				local ok, value = pcall(function(): any
					return snapshot:GetValue(key)
				end)
				if not ok then
					warnOnce(`read:{key}`, `[LiveFeatures] ConfigService : {key} illisible ({value}) : le fichier`)
				elseif type(value) == "boolean" then
					out[name] = value
				elseif value ~= nil then
					warnOnce(`type:{key}:{tostring(value)}`, `[LiveFeatures] ConfigService : {key} = {tostring(value)} n'est pas un booléen : ignoré, le fichier vaut {tostring(fileValue)}`)
				end
			end
		end
		return out
	end

	-- Serveur : prend les valeurs lues dans ConfigService. Au démarrage : tous les interrupteurs ; ensuite : Hot seul.
	local function takeConfig(values: { [string]: boolean }, atBoot: boolean)
		local changed: { string } = {}
		for name, fileValue in raw do
			if type(fileValue) ~= "boolean" then
				continue
			end
			local new = values[name]
			if new == fromConfig[name] then
				seen[name] = nil
				continue
			end
			if atBoot or hot[name] == true then
				fromConfig[name] = new
				apply(name)
				table.insert(changed, `{name} = {tostring(effective[name])}{if new == nil then " (fichier)" else ""}`)
			else
				local mark = tostring(new)
				if seen[name] ~= mark then
					seen[name] = mark
					env.print(`[LiveFeatures] {settings.KeyPrefix}{name} = {if new == nil then "(retirée)" else mark} dans ConfigService : pris au prochain serveur ({name} n'est pas dans Config/LiveFeatures.Hot ; ce serveur garde {tostring(effective[name])})`)
				end
			end
		end
		if #changed > 0 then
			table.sort(changed)
			local when = if atBoot then "au démarrage" else "à chaud"
			env.print(`[LiveFeatures] ConfigService {when} : {table.concat(changed, ", ")}`)
		end
	end

	local function launchCopy(): Launch
		local copy = table.clone(launchState)
		copy.notes = table.clone(launchState.notes)
		return copy
	end

	local function launchNote(message: string)
		table.insert(launchState.notes, message)
		env.warn(`{launchPrefix} {message}`)
	end

	local function launchFire()
		local snapshot = launchCopy()
		for _, fn in table.clone(launchListeners) do
			local ok, err = pcall(fn :: any, snapshot)
			if not ok then
				env.warn(`{launchPrefix} écouteur du profil en erreur : {err}`)
			end
		end
	end

	-- Charge le profil `name` (demandé par `by`), avant toute lecture d'interrupteur, ou dit pourquoi il ne l'est pas.
	-- Jamais hors des jeux permis (Shared/LaunchProfile.Allowed : le jeu DEV), quelle que soit la valeur posée.
	local function adopt(name: string, by: string)
		launchState.requested, launchState.requestedBy = name, by
		if name == launchDefault then
			launchState.source = by -- le profil par défaut demandé exprès : rien à poser
			return
		end
		local values: { [string]: boolean }? = nil
		local ok, allowed, why = pcall(launch.Allowed)
		if not ok then
			why = tostring(allowed)
		elseif allowed == true then
			local okLayer, result, reason = pcall(launch.Layer, name, raw)
			if okLayer and type(result) == "table" then
				values = result
			else
				why = tostring(if okLayer then reason else result)
			end
		end
		if values == nil then
			launchState.refused = if why ~= nil then tostring(why) else "?"
			env.warn(`{launchPrefix} profil « {name} » demandé ({by}) mais PAS chargé : {launchState.refused} ; ce {env.side} garde le profil {launchState.active}`)
			return
		end
		layer = values
		launchState.active, launchState.source, launchState.refused = name, by, nil
		local count = 0
		for flag in values do
			count += 1
			if env.side == "server" then
				effective[flag] = (resolve(flag))
			end
		end
		local when = if by == "ServerLate" then "APRÈS le premier require de Config/Features" else "avant toute lecture de Config/Features"
		env.print(`{launchPrefix} profil « {name} » chargé ({by}) {when} : {count} interrupteur(s) posés`)
	end

	-- Serveur : la clé distante du profil. Au démarrage (`atBoot`) elle choisit le profil, sauf attribut de Studio. Plus
	-- tard (réponse tardive de ConfigService, changement à chaud) elle n'est JAMAIS appliquée : un profil à moitié chargé
	-- serait un mélange jamais joué ; `late` (réponse arrivée après le démarrage) le signale comme une séance annoncée
	-- sur le mauvais profil.
	local function remoteChoice(snapshot: any, atBoot: boolean, late: boolean)
		if launch == nil then
			return
		end
		local ok, choice, problem = pcall(launch.ConfigChoice, snapshot)
		if not ok then
			launchNote(`clé distante du profil illisible : {tostring(choice)}`)
			return
		end
		if problem ~= nil and atBoot then
			launchNote(`clé distante du profil : {tostring(problem)}`)
		end
		local key: string = launch.Settings.KeyPrefix
		if atBoot then
			seenRemote = choice
			if choice == nil then
				return
			end
			if studioChoice ~= nil then
				if choice ~= studioChoice then
					launchNote(`clé distante {key}{choice} = true ignorée : l'attribut de Studio demande « {studioChoice} »`)
				end
				return
			end
			adopt(choice, "Config")
			return
		end
		-- Après le démarrage, dans un jeu qui ne charge jamais de profil (PROD, TEST, LAB) : la clé est ignorée, dite une fois.
		local okAllowed, allowed, why = pcall(launch.Allowed)
		if not (okAllowed and allowed == true) then
			if choice ~= seenRemote then
				seenRemote = choice
				if choice ~= nil then
					launchNote(`clé distante {key}{choice} = true ignorée dans ce jeu : {tostring(why)}`)
				end
			end
			return
		end
		local wanted: string = if choice ~= nil then choice else launchDefault
		if late then
			seenRemote = choice
			if studioChoice ~= nil or wanted == launchState.active then
				return
			end
			launchState.requested, launchState.requestedBy = wanted, "ConfigLate"
			launchState.refused = `ConfigService a répondu après le démarrage (plus de {settings.BootWaitSeconds} s) : un profil ne se charge qu'au démarrage`
			env.warn(`{launchPrefix} séance annoncée « {wanted} » ({key}{wanted}) mais ce serveur tourne sur le profil « {launchState.active} » : {launchState.refused}. Rien n'est appliqué ; lancer un nouveau serveur.`)
			launchFire()
			return
		end
		if choice ~= seenRemote then
			seenRemote = choice
			if launchState.requestedBy == "ConfigLate" and wanted == launchState.active then
				-- La demande tardive est retirée : ce serveur est de nouveau sur le profil demandé.
				launchState.requested, launchState.requestedBy, launchState.refused = nil, nil, nil
				env.print(`{launchPrefix} clé distante du profil retirée : ce serveur est de nouveau sur le profil demandé (« {launchState.active} »)`)
				launchFire()
			else
				env.print(`{launchPrefix} clé distante du profil changée ({wanted}) : prise au prochain serveur ; ce serveur garde le profil « {launchState.active} »`)
			end
		end
	end

	local function fetch(): (boolean, any)
		local service = env.configService
		if service == nil then
			return false, "ConfigService absent"
		end
		return pcall(function(): any
			return service:GetConfigAsync()
		end)
	end

	local function subscribe(snapshot: any)
		local ok, err = pcall(function()
			snapshot.UpdateAvailable:Connect(function()
				local refreshed, why = pcall(function()
					snapshot:Refresh()
				end)
				if not refreshed then
					env.warn(`[LiveFeatures] ConfigService : Refresh en erreur ({why}) : rien ne change`)
					return
				end
				takeConfig(readConfig(snapshot), false)
				remoteChoice(snapshot, false, false)
			end)
		end)
		if not ok then
			env.warn(`[LiveFeatures] ConfigService : UpdateAvailable pas branché ({err}) : plus de changement à chaud`)
		end
	end

	local retryLater: () -> ()
	-- Serveur : une réponse de ConfigService arrivée après le démarrage (Hot seulement).
	local function lateAnswer(ok: boolean, snapshot: any)
		if ok and snapshot ~= nil then
			configState = "ok"
			env.print("[LiveFeatures] ConfigService joint après le démarrage : seuls les interrupteurs de Hot changent sur ce serveur")
			takeConfig(readConfig(snapshot), false)
			remoteChoice(snapshot, false, true)
			subscribe(snapshot)
		else
			configState = "error"
			warnOnce("late", `[LiveFeatures] ConfigService en erreur ({snapshot}) : le fichier ; nouvel essai toutes les {settings.RetrySeconds} s`)
			retryLater()
		end
	end
	retryLater = function()
		env.delay(settings.RetrySeconds, function()
			local ok, snapshot = fetch()
			lateAnswer(ok, snapshot)
		end)
	end

	-- Démarrage.
	if env.side == "server" then
		if launch ~= nil then
			-- Studio : l'attribut de ServerScriptService, lu tout de suite (il ne dépend pas de ConfigService).
			local okChoice, choice, problem = pcall(launch.StudioChoice)
			if okChoice and problem ~= nil then
				launchNote(tostring(problem))
			end
			if okChoice and type(choice) == "string" then
				studioChoice = choice
				adopt(choice, "Studio")
			end
		end
		if env.configService ~= nil then
			configState = "waiting"
			local done, okFetch, answer = false, false, nil :: any
			env.spawn(function()
				local ok, snapshot = fetch()
				if booted then
					lateAnswer(ok, snapshot)
					return
				end
				done, okFetch, answer = true, ok, snapshot
			end)
			-- Attente bornée ; un contexte où l'on ne peut pas attendre (erreur de yield) vaut « pas de réponse ».
			pcall(function()
				local deadline = env.clock() + settings.BootWaitSeconds
				while not done and env.clock() < deadline do
					env.wait(0.05)
				end
			end)
			booted = true
			if not done then
				env.warn(`[LiveFeatures] ConfigService n'a pas répondu en {settings.BootWaitSeconds} s : le fichier ; sa réponse tardive ne vaudra que pour Config/LiveFeatures.Hot`)
			elseif okFetch and answer ~= nil then
				configState = "ok"
				remoteChoice(answer, true, false) -- le profil d'abord : les clés Feature_X se posent par-dessus
				takeConfig(readConfig(answer), true)
				subscribe(answer)
			else
				configState = "error"
				env.warn(`[LiveFeatures] ConfigService en erreur au démarrage ({answer}) : le fichier ; nouvel essai toutes les {settings.RetrySeconds} s`)
				retryLater()
			end
		else
			booted = true
			env.warn("[LiveFeatures] ConfigService absent : le fichier seul (commande d'admin seulement)")
		end
		local module = env.module
		if module ~= nil then
			if launch ~= nil and launchState.active ~= launchDefault then
				-- Le profil part aux clients avant ReadyAttribute : ils le lisent dans la même attente.
				local okProfile, err = pcall(function()
					module:SetAttribute(launch.Settings.FingerprintAttribute, launch.Fingerprint())
					module:SetAttribute(launch.Settings.ProfileAttribute, launchState.active)
				end)
				if not okProfile then
					launchNote(`attribut du profil pas posé ({tostring(err)}) : les clients restent sur le fichier`)
				end
			end
			pcall(function()
				module:SetAttribute(settings.ReadyAttribute, true)
			end)
		end
	elseif env.side == "client" then
		local module = env.module
		if module ~= nil then
			local ready = pcall(function()
				local deadline = env.clock() + settings.ClientWaitSeconds
				while module:GetAttribute(settings.ReadyAttribute) ~= true and env.clock() < deadline do
					env.wait(0.1)
				end
			end)
			local okReady, isReady = pcall(function(): any
				return module:GetAttribute(settings.ReadyAttribute)
			end)
			if not ready or not okReady or isReady ~= true then
				-- Chef code (07/12) : `pending` jusqu'à l'arrivée de ReadyAttribute (plus bas) : ce client ne sait pas encore
				-- sur quel profil tourne le serveur.
				launchState.pending = true
				env.warn(`[LiveFeatures] état du serveur pas reçu en {settings.ClientWaitSeconds} s : le fichier, puis ce que le serveur enverra`)
			end
			-- Le profil dit par le serveur (attribut posé avant ReadyAttribute) ; `late` : arrivé après le premier require.
			local function serverProfile(late: boolean): boolean
				if launch == nil then
					return false
				end
				local okName, name = pcall(function(): any
					return module:GetAttribute(launch.Settings.ProfileAttribute)
				end)
				if not okName or type(name) ~= "string" or name == "" or name == launchState.active then
					return false
				end
				local before = layer
				adopt(name, if late then "ServerLate" else "Server")
				if layer == before then
					return false
				end
				launchState.source = "Server"
				local okSaid, announced = pcall(function(): any
					return module:GetAttribute(launch.Settings.FingerprintAttribute)
				end)
				launchState.fingerprint = if okSaid and type(announced) == "string" then announced else nil
				local okMine, mine = pcall(launch.Fingerprint)
				if not okMine or launchState.fingerprint ~= mine then
					launchNote(`empreinte du profil : serveur {tostring(launchState.fingerprint)}, ce client {tostring(mine)} : les deux n'ont pas le même module généré`)
				end
				if late then
					launchState.late = true
					launchNote(`profil « {name} » reçu du serveur APRÈS le premier require de Config/Features : les modules déjà chargés gardent les valeurs du fichier`)
				end
				return true
			end
			serverProfile(false)
			local function read(name: string): any
				local ok, value = pcall(function(): any
					return module:GetAttribute(name)
				end)
				if ok and type(value) == "boolean" then
					return value
				end
				local profiled = if layer ~= nil then layer[name] else nil
				return if profiled ~= nil then profiled else raw[name]
			end
			for name, fileValue in raw do
				if type(fileValue) == "boolean" then
					effective[name] = read(name)
				end
			end
			-- Profil arrivé en retard (état du serveur pas reçu à temps) : pris, et dit. Rend vrai s'il vient d'être pris.
			local function lateProfile(): boolean
				if not serverProfile(true) then
					return false
				end
				for flag, fileValue in raw do
					if type(fileValue) == "boolean" then
						local value = read(flag)
						if effective[flag] ~= value then
							effective[flag] = value
							fire(flag, value)
						end
					end
				end
				return true
			end
			pcall(function()
				module.AttributeChanged:Connect(function(name: string)
					if launch ~= nil and name == launch.Settings.ProfileAttribute then
						-- Tant que ReadyAttribute n'est pas là, c'est son arrivée (juste après) qui prévient les écouteurs.
						if lateProfile() and not launchState.pending then
							launchFire()
						end
						return
					end
					if name == settings.ReadyAttribute then
						-- État du serveur enfin reçu : le profil d'abord s'il est annoncé (attribut posé avant ReadyAttribute),
						-- puis la fin de l'attente, dite aux écouteurs (une seule fois).
						local okNow, isNow = pcall(function(): any
							return module:GetAttribute(settings.ReadyAttribute)
						end)
						if launchState.pending and okNow and isNow == true then
							lateProfile()
							launchState.pending = false
							env.print(`[LiveFeatures] état du serveur reçu après le premier require (profil « {launchState.active} ») : les modules déjà chargés gardent les valeurs du fichier`)
							launchFire()
						end
						return
					end
					if not isFlag(name) then
						return
					end
					local value = read(name)
					if effective[name] ~= value then
						effective[name] = value
						fire(name, value)
					end
				end)
			end)
		end
	end

	-- Table vide, gelée, métatable gelée : `Features.X` lit `effective` (jamais exposée), toute écriture lève une erreur.
	local meta = {
		__index = function(_: any, key: any): any
			return effective[key]
		end,
		__newindex = function(_: any, key: any)
			error(`Config/Features est en lecture seule ({tostring(key)})`, 2)
		end,
		__iter = function(): (any, any)
			return next, table.clone(effective)
		end,
		__tostring = function(): string
			return "LiveFeatures"
		end,
	}
	table.freeze(meta)
	local proxy = setmetatable({}, meta)
	table.freeze(proxy)

	local live = {} :: Live
	live.features = proxy

	function live.Get(name: string): any
		return effective[name]
	end

	function live.Source(name: string): string
		if not isFlag(name) then
			return "File"
		end
		if env.side == "server" then
			local _, source = resolve(name)
			return source
		end
		local module = env.module
		if module == nil then
			return "File"
		end
		local ok, value = pcall(function(): any
			return module:GetAttribute(name)
		end)
		if ok and type(value) == "boolean" then
			return "Server"
		end
		return if layer ~= nil and layer[name] ~= nil then "Profile" else "File"
	end

	function live.On(name: string): boolean
		if effective[name] == true then
			return true
		end
		return effective[name .. "Dev"] == true and env.isDev()
	end

	function live.OnChanged(fn: (name: string, value: any) -> ()): () -> ()
		table.insert(listeners, fn)
		return function()
			local index = table.find(listeners, fn)
			if index ~= nil then
				table.remove(listeners, index)
			end
		end
	end

	-- Qui est admin : la règle que le serveur branche (LiveFeaturesService : AdminService.IsAdmin, Config/Admin) ;
	-- pas de liste à part ici, et un require d'AdminService depuis ce module serait circulaire (il lit Config/Features).
	local adminRule: ((player: any) -> boolean)? = nil

	function live.SetAdminRule(rule: (player: any) -> boolean)
		if env.side == "server" and type(rule) == "function" then
			adminRule = rule
		end
	end

	function live.IsAdmin(player: any): boolean
		local rule = adminRule
		if env.side ~= "server" or rule == nil then
			return false
		end
		local ok, allowed = pcall(rule, player)
		return ok and allowed == true
	end

	function live.SetAdmin(player: any, name: string, value: boolean?): (boolean, string)
		if env.side ~= "server" then
			return false, messages.ServerOnly
		end
		local okWho, who = pcall(function(): string
			return `{player.Name} ({player.UserId})`
		end)
		local label = if okWho then who else "?"
		if not live.IsAdmin(player) then
			env.warn(`[LiveFeatures] refusé : {label} n'est pas admin des interrupteurs ({tostring(name)})`)
			return false, messages.NotAdmin
		end
		if not isFlag(name) then
			return false, string.format(messages.Unknown, tostring(name))
		end
		if hot[name] ~= true then
			return false, string.format(messages.NotHot, name)
		end
		if value ~= nil and type(value) ~= "boolean" then
			return false, messages.BadValue
		end
		fromAdmin[name] = value :: any
		apply(name)
		local now, source = resolve(name)
		local how = if value == nil then "surcharge d'admin retirée, " .. source else "admin, ce serveur"
		env.print(`[LiveFeatures] {label} : {name} = {tostring(now)} ({how})`)
		if value == nil then
			return true, string.format(messages.Cleared, name, tostring(now), source)
		end
		return true, string.format(messages.Set, name, tostring(now))
	end

	function live.Status(): Status
		local overrides: { string } = {}
		for name in raw do
			if isFlag(name) then
				local source = live.Source(name)
				if source ~= "File" and source ~= "Profile" then
					table.insert(overrides, `{name} = {tostring(effective[name])} ({source})`)
				end
			end
		end
		table.sort(overrides)
		local hotList: { string } = {}
		for name, on in hot do
			if on == true then
				table.insert(hotList, name)
			end
		end
		table.sort(hotList)
		local pending: { string } = {}
		for name, mark in seen do
			table.insert(pending, `{name} = {mark}`)
		end
		table.sort(pending)
		return { side = env.side, config = configState, overrides = overrides, hot = hotList, pending = pending }
	end

	function live.Launch(): Launch
		return launchCopy()
	end

	function live.LaunchPending(): boolean
		return launchState.pending
	end

	function live.OnLaunch(fn: (launch: Launch) -> ()): () -> ()
		table.insert(launchListeners, fn)
		return function()
			local index = table.find(launchListeners, fn)
			if index ~= nil then
				table.remove(launchListeners, index)
			end
		end
	end

	return live
end

-- L'environnement du vrai jeu, ou nil hors d'un jeu lancé (Edit, outils) ou si Config/LiveFeatures.Enabled est faux.
local function realEnv(module: any): Env?
	if Settings.Enabled ~= true then
		return nil
	end
	local okRun, RunService = pcall(function(): any
		return game:GetService("RunService")
	end)
	if not okRun or RunService == nil then
		return nil
	end
	local okRunning, running = pcall(function(): any
		return RunService:IsRunning()
	end)
	if not okRunning or running ~= true then
		return nil
	end
	local isServer = RunService:IsServer()
	local configService: any = nil
	if isServer then
		local okService, service = pcall(function(): any
			return game:GetService("ConfigService")
		end)
		configService = if okService then service else nil
	end
	-- Profils de fonctions (Cantin, 07/12) : Shared/LaunchProfile s'il est là et allumé ; absent ou en erreur : aucun
	-- profil, le fichier et ConfigService comme avant.
	local launch: any = nil
	local okFind, launchModule = pcall(function(): any
		return script.Parent:FindFirstChild("LaunchProfile")
	end)
	if okFind and launchModule ~= nil then
		local okLaunch, result = pcall(require, launchModule :: any)
		if okLaunch and type(result) == "table" then
			launch = if result.Settings.Enabled == true then result else nil
		else
			warn(`[LiveFeatures] Shared/LaunchProfile en erreur, aucun profil de fonctions : {tostring(result)}`)
		end
	end
	local devCache: boolean? = nil
	return {
		side = if isServer then "server" else "client",
		settings = Settings,
		module = module,
		launch = launch,
		configService = configService,
		isDev = function(): boolean
			if devCache == nil then
				local ok, productIds = pcall(function(): any
					return require(script.Parent.Config.ProductIds) :: any
				end)
				devCache = ok and type(productIds) == "table" and productIds.IsDev == true
			end
			return devCache == true
		end,
		clock = os.clock,
		wait = function(seconds: number)
			task.wait(seconds)
		end,
		spawn = function(fn: () -> ())
			task.spawn(fn)
		end,
		delay = function(seconds: number, fn: () -> ())
			task.delay(seconds, fn)
		end,
		print = function(message: string)
			print(message)
		end,
		warn = function(message: string)
			warn(message)
		end,
	}
end

-- Appelé par Config/Features (une fois, à son premier require) : la table vivante, ou `raw` hors d'un jeu lancé.
function LiveFeatures.Wrap(raw: { [string]: any }, module: any): any
	if current ~= nil then
		return current.features
	end
	local env = realEnv(module)
	if env == nil then
		return raw
	end
	local live = LiveFeatures.new(raw, env)
	current = live
	return live.features
end

-- L'instance du jeu (Config/Features chargé d'abord s'il ne l'est pas : c'est lui qui appelle Wrap), ou nil.
local function live(): Live?
	if current == nil then
		pcall(function()
			require(script.Parent.Config.Features)
		end)
	end
	return current
end

local function fileValue(name: string): any
	local ok, features = pcall(function(): any
		return require(script.Parent.Config.Features) :: any
	end)
	return if ok and type(features) == "table" then features[name] else nil
end

function LiveFeatures.Get(name: string): any
	local l = live()
	return if l ~= nil then l.Get(name) else fileValue(name)
end

function LiveFeatures.On(name: string): boolean
	local l = live()
	if l ~= nil then
		return l.On(name)
	end
	if fileValue(name) == true then
		return true
	end
	if fileValue(name .. "Dev") ~= true then
		return false
	end
	local ok, productIds = pcall(function(): any
		return require(script.Parent.Config.ProductIds) :: any
	end)
	return ok and type(productIds) == "table" and productIds.IsDev == true
end

function LiveFeatures.Source(name: string): string
	local l = live()
	return if l ~= nil then l.Source(name) else "File"
end

function LiveFeatures.OnChanged(fn: (name: string, value: any) -> ()): () -> ()
	local l = live()
	if l == nil then
		return function() end
	end
	return l.OnChanged(fn)
end

function LiveFeatures.SetAdminRule(rule: (player: any) -> boolean)
	local l = live()
	if l ~= nil then
		l.SetAdminRule(rule)
	end
end

function LiveFeatures.IsAdmin(player: any): boolean
	local l = live()
	return l ~= nil and l.IsAdmin(player)
end

function LiveFeatures.SetAdmin(player: any, name: string, value: boolean?): (boolean, string)
	local l = live()
	if l == nil then
		return false, Settings.Messages.Off
	end
	return l.SetAdmin(player, name, value)
end

function LiveFeatures.Status(): Status?
	local l = live()
	return if l ~= nil then l.Status() else nil
end

function LiveFeatures.Launch(): Launch?
	local l = live()
	return if l ~= nil then l.Launch() else nil
end

-- Client : l'état du serveur n'est pas encore reçu. Lu au clic et à chaque mise à jour d'écran : ne charge rien, n'alloue
-- rien (faux hors d'un jeu lancé et avant le premier require de Config/Features).
function LiveFeatures.LaunchPending(): boolean
	local l = current
	return l ~= nil and l.LaunchPending()
end

function LiveFeatures.OnLaunch(fn: (launch: Launch) -> ()): () -> ()
	local l = live()
	if l == nil then
		return function() end
	end
	return l.OnLaunch(fn)
end

return LiveFeatures

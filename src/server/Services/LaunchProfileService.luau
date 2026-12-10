--!strict
-- LaunchProfileService (Cantin, 07/12 : mode « V1 candidate » sur le DEV) : rapport de démarrage du profil de fonctions
-- côté serveur, alerte quand la séance ne tourne pas sur ce qui est annoncé, et lignes datées du premier parcours.
-- Choix du profil et mode d'emploi : Config/LaunchMode ; contenu : Config/LaunchProfile (généré) ; logique :
-- Shared/LaunchProfile, branchée dans Shared/LiveFeatures. Ce service ne choisit rien et ne change aucun interrupteur :
-- il lit, compare et dit. Toutes ses lignes commencent par Config/LaunchMode.LogPrefix (« [V1Candidate] »).
--
-- Hors des jeux permis (Config/LaunchMode.Games : le jeu DEV) et sans profil demandé : rien n'est écrit, rien ne tourne.
-- Jeu permis, profil « Dev » : une seule ligne (« le DEV habituel »).
--
-- Rapport de démarrage (Start, une fois tous les services chargés) quand un profil est chargé ou a été demandé :
--   - profil chargé et qui l'a choisi (attribut de Studio, clé distante) ; module généré (date, commits, empreinte
--     écrite et recalculée) ;
--   - nombre d'interrupteurs lus, de fonctions allumées et éteintes ; règle du profil (Cantin, 10/12 : « DEV moins les
--     exclusions de Cantin ») avec les exclusions, les « non » d'avant allumés par la règle, les outils de test et les
--     fonctions allumées hors du DEV sur décision de Cantin ;
--   - ÉCARTS entre le profil (le DEV moins les exclusions) et les valeurs en vigueur après ConfigService : clé
--     distante ou commande d'admin qui contredit le profil (avec « à chaud » ou « lu au démarrage seulement »), clés
--     changées en route (prises au prochain serveur), interrupteurs ajoutés après le profil généré, lignes sans
--     interrupteur, valeurs lues par les modules de Config (économie, renaissance, catalogue, boutique) différentes
--     de celles que le profil veut ;
--   - boutique Robux : offres en vente, « Soon », en attente de décision, cachées ;
--   - conditions et décisions ouvertes du module généré.
-- Le serveur pose aussi sur le module Config/Features ce que le client compare (FlagsAttribute, ReadingsAttribute).
--
-- Alerte (ligne d'erreur dans la sortie dès qu'elle apparaît, message Notify aux admins à leur arrivée puis toutes les
-- AlertRepeatSeconds s, attribut AlertAttribute pour les clients ; rien n'est bloqué) :
--   NotLoaded   un profil a été demandé (attribut, clé distante, réponse tardive de ConfigService) mais n'est pas chargé :
--               le serveur tourne sur le DEV habituel pour toute sa vie ;
--   OldEconomy  le profil est chargé mais Config/Economy a lu une autre table que celle du profil (ancienne économie) :
--               les profils des joueurs qui arrivent sont convertis vers cette table, comme toujours (DataService).
--
-- Configuration distante pas lue au démarrage d'un serveur publié du jeu DEV (ConfigService muet ou en erreur) : la clé
-- du profil n'a pas pu être lue, le serveur ne peut pas savoir si une séance candidate était annoncée. Il le dit tout de
-- suite (une ligne, puis un message aux admins à leur arrivée) avec la table de l'économie en vigueur. Si la réponse
-- tardive demande un profil : alerte NotLoaded ; si elle n'en demande aucun : le message est retiré. Jamais dans Studio
-- (le profil s'y choisit par l'attribut, sans ConfigService).
--
-- Parcours (Config/LaunchMode.Course, profil chargé seulement) : lignes « [V1Candidate] hh:mm:ss (+N s) … » au
-- chargement d'un profil de joueur (BestHeistZone, renaissances, table du profil), à chaque changement de BestHeistZone
-- ou du nombre de renaissances, des attributs RebirthZoneReady et RebirthItemOwned, et à chaque demande de renaissance
-- (ce que le serveur avait sous les yeux : zone braquée, objet requis, argent). Lecture seule.
--
-- API (bancs) : LaunchProfileService.Report() -> Report? ; LaunchProfileService.Alert() -> (string?, string?)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Features = require(Shared.Config.Features)
local LiveSettings = require(Shared.Config.LiveFeatures)
local Rebirths = require(Shared.Config.Rebirths)
local LaunchProfile = require(Shared.LaunchProfile)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

local AdminService = require(script.Parent.AdminService)
local DataService = require(script.Parent.DataService)

local Settings = LaunchProfile.Settings
local Data = LaunchProfile.Data
local PREFIX = Settings.LogPrefix
local DEFAULT = LaunchProfile.Default
local MAX_NOTIFY = 200 -- caractères d'un message Notify (Net/Definitions)

export type Report = {
	profile: string, -- profil en vigueur
	requested: string?, -- profil demandé
	lines: { string }, -- le rapport, ligne par ligne (sans le préfixe)
	gaps: number, -- écarts de valeurs (interrupteurs, valeurs lues, empreinte, lignes sans interrupteur)
	on: number, -- fonctions allumées
	off: number, -- fonctions éteintes
	alertKind: string?, -- "NotLoaded", "OldEconomy"
	alert: string?, -- texte de l'alerte (français, sortie)
}

local LaunchProfileService = {}
LaunchProfileService.Priority = 950 -- après tous les autres : le rapport lit ce qu'ils ont chargé

local startedAt = os.clock()

local function say(message: string)
	print(`{PREFIX} {message}`)
end

-- Ligne d'erreur (rouge) dans la sortie, sans rien arrêter.
local function errorLine(message: string)
	task.spawn(function()
		error(`{PREFIX} {message}`, 0)
	end)
end

local function stamp(): string
	return `{os.date("%H:%M:%S")} (+{string.format("%.1f", os.clock() - startedAt)} s)`
end

local function featuresModule(): Instance?
	local config = Shared:FindFirstChild("Config")
	return if config then config:FindFirstChild("Features") else nil
end

local function setAttribute(name: string, value: any)
	local module = featuresModule()
	if module ~= nil then
		pcall(function()
			module:SetAttribute(name, value)
		end)
	end
end

local function sourceLabel(launch: LiveFeatures.Launch): string
	if launch.source == "Studio" then
		return `attribut de Studio ServerScriptService.{Settings.StudioAttribute}`
	elseif launch.source == "Config" then
		return `clé distante {Settings.KeyPrefix}{launch.active}`
	end
	return "aucun choix : profil par défaut"
end

-- L'alerte en cours : son genre, son texte pour la sortie, son message pour les admins.
local function alertOf(): (string?, string?, string?)
	local launch = LiveFeatures.Launch()
	if launch == nil or not LaunchProfile.Allowed() then
		return nil, nil, nil -- hors des jeux permis (PROD, TEST, LAB) : aucun profil ne peut se charger, aucune alerte
	end
	local readings = LaunchProfile.Readings()
	local economy = readings.Economy or "?"
	local requested = launch.requested
	if requested ~= nil and requested ~= launch.active then
		local expected = LaunchProfile.Expected(requested, Features)
		local economyText = if expected.Economy == nil
			then `économie : table {economy} (profil demandé inconnu : rien à comparer)`
			elseif expected.Economy == economy then `économie : table {economy}, la même que celle du profil demandé`
			else `économie : table {economy}, l'ANCIENNE (le profil demandé veut la table {expected.Economy}) : les profils des joueurs qui arrivent sont convertis vers la table {economy}`
		local why = if launch.requestedBy == "ConfigLate" then "remote config answered late" else "refused, see output"
		local old = expected.Economy ~= nil and expected.Economy ~= economy
		return "NotLoaded",
			`ALERTE : séance annoncée « {requested} » mais le profil n'est PAS chargé ({tostring(launch.refused)}). Ce serveur tourne sur le profil « {launch.active} » pour toute sa vie ; {economyText}. Rien n'est appliqué en route : lancer un nouveau serveur.`,
			string.format(if old then Settings.Messages.NotLoadedOld else Settings.Messages.NotLoaded, why, economy)
	end
	if launch.active ~= DEFAULT then
		local expected = LaunchProfile.Expected(launch.active, Features)
		if expected.Economy ~= nil and expected.Economy ~= economy then
			return "OldEconomy",
				`ALERTE : profil « {launch.active} » chargé, mais Config/Economy a lu la table {economy} au lieu de la table {expected.Economy} (ancienne économie). Le jeu continue ; les profils des joueurs qui arrivent sont convertis vers la table {economy} (DataService). Arrêter la séance et lire les écarts ci-dessus.`,
				string.format(Settings.Messages.OldEconomy, economy)
		end
	end
	return nil, nil, nil
end

-- Le rapport de démarrage ; nil hors d'un jeu lancé.
local function compute(): Report?
	local launch = LiveFeatures.Launch()
	if launch == nil then
		return nil
	end
	local lines: { string } = {}
	local function add(line: string)
		table.insert(lines, line)
	end
	local names = LaunchProfile.FlagNames(Features)
	local on, off = 0, 0
	local structure = LaunchProfile.Structure(Features)
	for _, name in names do
		local isVariant = #name > 3 and string.sub(name, -3) == "Dev" and type((Features :: any)[string.sub(name, 1, -4)]) == "boolean"
		if not isVariant then
			if LiveFeatures.On(name) then
				on += 1
			else
				off += 1
			end
		end
	end
	local gaps = 0
	local active = launch.active
	local requested = launch.requested

	if active == DEFAULT and (requested == nil or requested == DEFAULT) then
		add(`profil « {DEFAULT} » : le DEV habituel, Config/Features tel qu'il est écrit ({#names} interrupteurs, {on} fonctions allumées, {off} éteintes). Séance V1 candidate : voir Config/LaunchMode.`)
		return { profile = active, requested = requested, lines = lines, gaps = 0, on = on, off = off }
	end

	add("===== rapport de démarrage (serveur) =====")
	if active ~= DEFAULT then
		add(`profil chargé : « {active} », choisi par : {sourceLabel(launch)}`)
	else
		add(`profil demandé : « {tostring(requested)} » ({tostring(launch.requestedBy)}), PAS chargé : {tostring(launch.refused)} ; profil en vigueur : « {active} »`)
	end
	for _, note in launch.notes do
		add(`remarque : {note}`)
	end
	local source = Data.Source
	local recomputed = LaunchProfile.Fingerprint()
	add(`module généré le {Data.GeneratedAt} sur le commit {source.BaseCommit} (tableau {source.Table} au commit {source.TableCommit}) ; empreinte {Data.Fingerprint}`)
	if recomputed ~= Data.Fingerprint then
		gaps += 1
		add(`ÉCART : empreinte recalculée {recomputed} : Config/LaunchProfile a été modifié sans le script (relancer tools/ironix/profil-lancement.pl)`)
	end
	add(`{#names} interrupteurs lus ; fonctions : {on} allumées, {off} éteintes (profil : {Data.Counts.On} à allumer, {Data.Counts.Off} à éteindre ; {structure.DevVariants} variantes Dev éteintes par le profil)`)
	-- Règle du profil (Cantin, 10/12) : tout ce qui est allumé dans le DEV, moins les exclusions explicites de Cantin.
	local wasOff: { string } = {}
	for _, entry in Data.WasOff do
		table.insert(wasOff, entry.Switch)
	end
	local excluded: { string } = {}
	for _, entry in Data.Excluded do
		table.insert(excluded, `{entry.Switch} ({entry.Source})`)
	end
	add(`règle du profil : {Data.Rule} ; {#excluded} exclusion(s) de Cantin{if #excluded > 0 then " : " .. table.concat(excluded, ", ") else ""} ; {#wasOff} fonction(s) que l'ancienne règle éteignait (« non » du tableau, V0 du chef, absente du tableau) allumée(s) parce qu'allumée(s) dans le DEV, à exclure par Cantin s'il ne les veut pas{if #wasOff > 0 then " : " .. table.concat(wasOff, ", ") else ""}`)
	local tools: { string } = {}
	for _, tool in Data.Tools do
		table.insert(tools, `{tool.Switch} = {tool.Value}{if tool.Value == "non" and tool.Dev then " (coupé : raison technique)" else " (suit le DEV)"}`)
	end
	local beyond: { string } = {}
	for _, entry in Data.BeyondDev do
		table.insert(beyond, entry.Switch)
	end
	add(`outils de test ({#tools}), à exclure par Cantin s'il le veut : {if #tools > 0 then table.concat(tools, ", ") else "aucun"} ; allumées hors du DEV sur décision de Cantin ({#beyond}) : {if #beyond > 0 then table.concat(beyond, ", ") else "aucune"}`)

	if active ~= DEFAULT then
		-- Interrupteurs dont la valeur en vigueur n'est pas celle du profil.
		local flagGaps = LaunchProfile.Gaps(active, Features, LiveFeatures.Source)
		gaps += #flagGaps
		add(if #flagGaps == 0
			then "écarts d'interrupteurs avec le tableau : aucun (chaque valeur en vigueur est celle du profil)"
			else `écarts d'interrupteurs avec le tableau : {#flagGaps}`)
		for _, gap in flagGaps do
			local when = if LiveSettings.Hot[gap.Switch] == true
				then "à chaud : peut encore changer sur ce serveur"
				else "lu au démarrage seulement : vaut pour toute la vie de ce serveur"
			add(`  ÉCART {gap.Switch} = {tostring(gap.Have)} en vigueur (source : {gap.Source}), profil : {tostring(gap.Want)} ({when})`)
		end
	end
	local status = LiveFeatures.Status()
	if status ~= nil then
		add(`ConfigService : {status.config} ; clés distantes et commandes d'admin en vigueur : {if #status.overrides > 0 then table.concat(status.overrides, ", ") else "aucune"}`)
		if #status.pending > 0 then
			add(`clés distantes changées en route, prises au prochain serveur seulement : {table.concat(status.pending, ", ")}`)
		end
	end
	-- Interrupteurs ajoutés à Config/Features après la génération du profil : la règle du 10/12 ne les a pas rangés (un
	-- interrupteur allumé dans le DEV serait lu éteint) : écart, le profil est à régénérer.
	if #structure.NotInTable > 0 then
		gaps += #structure.NotInTable
		add(`ÉCART : interrupteurs absents du profil généré ({#structure.NotInTable}), ajoutés après lui : lus comme en PROD (X du fichier, variante Dev éteinte) ; relancer tools/ironix/profil-lancement.pl : {table.concat(structure.NotInTable, ", ")}`)
	else
		add("interrupteurs absents du profil généré : aucun")
	end
	if #structure.NoSwitch > 0 then
		gaps += #structure.NoSwitch
		add(`ÉCART : lignes du tableau ou des exceptions sans interrupteur dans Config/Features ({#structure.NoSwitch}) : {table.concat(structure.NoSwitch, ", ")}`)
	end

	-- Valeurs lues par les modules de Config.
	local readings = LaunchProfile.Readings()
	add(`valeurs lues par les modules : {LaunchProfile.Pack(readings)}`)
	if active ~= DEFAULT then
		local expected = LaunchProfile.Expected(active, Features)
		local keys: { string } = {}
		for key in expected do
			table.insert(keys, key)
		end
		table.sort(keys)
		local wrong = 0
		for _, key in keys do
			if readings[key] ~= expected[key] then
				wrong += 1
				add(`  ÉCART valeur lue {key} = {tostring(readings[key])}, le profil veut {expected[key]}`)
			end
		end
		gaps += wrong
		if wrong == 0 then
			add(`valeurs lues : toutes celles que le profil veut ({#keys} contrôlées : économie table {tostring(readings.Economy)}, renaissance {tostring(readings.Rebirth)} avec verrou zone {tostring(readings.RebirthZone)}, catalogue v{tostring(readings.Items)})`)
		end
	end

	-- Boutique Robux.
	local shop = LaunchProfile.Shop()
	-- Achats coupés pour la séance (Features.V1CandidatePurchases à false, jeu DEV publié) : la boutique s'ouvre, rien ne
	-- s'achète. Dans Studio (Cantin, 07/12) : achats de test, permis, pour tester les prix et les achats.
	local state = if shop.Cut
		then "interface ouverte, achats COUPÉS pour cette séance (V1CandidatePurchases) : chaque carte dit « Not available in test », aucune fenêtre d'achat, aucun reçu accordé"
		elseif shop.PurchasesOff then "achats coupés (jeu TEST ou LAB)"
		elseif shop.Live and shop.StudioTest then "ouverte, achats PERMIS dans Studio : achats de test (aucun Robux pris, ProcessReceipt appelé comme d'habitude) ; la même séance dans le jeu DEV publié les coupe (V1CandidatePurchases)"
		elseif shop.Live then "ouverte, achats possibles"
		else "vitrine (Features.RobuxShop éteint) : rien ne s'achète"
	add(`boutique Robux : {state}`)
	add(`  {if shop.Cut then "offres du jour J, qui se vendraient si les achats étaient permis" else "en vente"} ({#shop.Sale}) : {table.concat(shop.Sale, ", ")}`)
	add(`  {if shop.Cut then "indisponibles même achats permis, « Soon »" else "visibles avec « Soon »"} ({#shop.Soon}) : {table.concat(shop.Soon, ", ")}`)
	add(`  dont en attente d'une décision ({#shop.Hold}) : {if #shop.Hold > 0 then table.concat(shop.Hold, ", ") else "aucune"}`)
	add(`  cachées ({#shop.Hidden}) : {table.concat(shop.Hidden, ", ")}`)

	-- Conditions et décisions ouvertes du module généré.
	local conditions: { string } = {}
	for name, note in Data.Notes do
		if note.Status == "condition" then
			table.insert(conditions, `{name} : {note.Note}`)
		end
	end
	table.sort(conditions)
	add(`conditions à garder en tête ({#conditions}) :`)
	for _, line in conditions do
		add(`  - {line}`)
	end
	add(`décisions ouvertes ({#Data.Open}) : la valeur du profil est une V0`)
	for _, open in Data.Open do
		add(`  - {if open.Switch ~= "" then `{open.Switch} = {open.V0} : ` else ""}{open.Text} [{open.Source}]`)
	end

	local alertKind, alertText = alertOf()
	if alertText ~= nil then
		add(alertText)
	end
	add(`===== fin du rapport : profil « {active} », {gaps} écart(s){if alertKind then `, ALERTE {alertKind}` else ""} =====`)
	return { profile = active, requested = requested, lines = lines, gaps = gaps, on = on, off = off, alertKind = alertKind, alert = alertText }
end

function LaunchProfileService.Report(): Report?
	return compute()
end

function LaunchProfileService.Alert(): (string?, string?)
	local kind, text = alertOf()
	return kind, text
end

------------------------------------------------------------------------------
-- Alerte et messages aux admins
------------------------------------------------------------------------------

local notified: { [Player]: { key: string, at: number } } = {}
local shownAlert: string? = nil
local loadedMessage: string? = nil
local unreadNotice: string? = nil -- configuration distante pas lue au démarrage : message aux admins (jeu publié)
local watching = false

local function notify(player: Player, message: string, kind: string)
	pcall(function()
		Net.Server.Notify:Fire(player, string.sub(message, 1, MAX_NOTIFY), kind)
	end)
end

-- Un tour de garde : l'alerte du moment dans la sortie (une fois par changement), puis aux admins présents.
local function watchOnce()
	local kind, text, message = alertOf()
	if kind ~= shownAlert then
		shownAlert = kind
		setAttribute(Settings.AlertAttribute, if kind ~= nil then message else nil)
		if text ~= nil then
			errorLine(text)
		elseif kind == nil then
			say("alerte levée : ce serveur tourne de nouveau sur ce qui est annoncé")
		end
	end
	if unreadNotice ~= nil and kind == nil then
		-- ConfigService a fini par répondre sans demander de profil : ce serveur est bien sur ce qui est annoncé.
		local status = LiveFeatures.Status()
		if status ~= nil and status.config == "ok" then
			unreadNotice = nil
			say("configuration distante jointe après le démarrage : aucun profil n'y est demandé, ce serveur est bien sur le profil annoncé")
		end
	end
	local now = os.clock()
	for _, player in Players:GetPlayers() do
		if not AdminService.IsAdmin(player) then
			continue
		end
		local last = notified[player]
		if kind ~= nil and message ~= nil then
			if last == nil or last.key ~= kind or now - last.at >= Settings.AlertRepeatSeconds then
				notified[player] = { key = kind, at = now }
				notify(player, message, "Warning")
			end
		elseif unreadNotice ~= nil then
			if last == nil or last.key ~= "Unread" then
				notified[player] = { key = "Unread", at = now }
				notify(player, unreadNotice :: string, "Warning")
			end
		elseif loadedMessage ~= nil and (last == nil or last.key ~= "Loaded") then
			notified[player] = { key = "Loaded", at = now }
			notify(player, loadedMessage :: string, "Info")
		end
	end
end

local function watch()
	if watching then
		return
	end
	watching = true
	Players.PlayerRemoving:Connect(function(player: Player)
		notified[player] = nil
	end)
	task.spawn(function()
		while true do
			local ok, err = pcall(watchOnce :: any)
			if not ok then
				warn(`{PREFIX} garde de l'alerte en erreur : {tostring(err)}`)
			end
			task.wait(Settings.WatchSeconds)
		end
	end)
end

------------------------------------------------------------------------------
-- Ce que le client compare
------------------------------------------------------------------------------

local function publishFlags()
	setAttribute(Settings.FlagsAttribute, LaunchProfile.Encode(Features, LaunchProfile.FlagNames(Features)))
end

------------------------------------------------------------------------------
-- Parcours : lignes datées
------------------------------------------------------------------------------

type Seen = { best: any, rebirths: any, heists: any, zoneReady: any, itemOwned: any }
local seen: { [Player]: Seen } = {}

local function field(value: any): string
	return if value == nil then "absent" else tostring(value)
end

local function rebirthsOf(data: any): number
	local value = if data then data.Rebirths else nil
	return if type(value) == "number" and value == value and value >= 1 then math.floor(value) else 0
end

local function snapshot(player: Player): Seen
	local data: any = DataService.Get(player)
	return {
		best = if data then data.BestHeistZone else nil,
		rebirths = if data then rebirthsOf(data) else nil,
		heists = if data and type(data.Lifetime) == "table" then data.Lifetime.Heists else nil,
		zoneReady = player:GetAttribute("RebirthZoneReady"),
		itemOwned = player:GetAttribute("RebirthItemOwned"),
	}
end

local function courseProfileLoaded(player: Player)
	local data: any = DataService.Get(player)
	if data == nil then
		return
	end
	seen[player] = snapshot(player)
	local need = Rebirths.RequiredHeistZone
	local best = data.BestHeistZone
	local zoneText = if need == nil
		then "aucun verrou de zone (table 1)"
		elseif type(best) == "number" and best >= need then `zone {need} braquée : la renaissance est ouverte côté zone`
		else `zone {need} pas encore braquée : renaissance refusée tant que BestHeistZone < {need}`
	say(`{stamp()} profil chargé de {player.Name} : BestHeistZone = {field(best)} ({zoneText}) ; renaissances faites = {rebirthsOf(data)} ; argent = {field(data.Cash)} ; table du profil = {field(data.Economy)} ; store « {DataService.GetStoreName()} »`)
end

local function coursePoll()
	for _, player in Players:GetPlayers() do
		local before = seen[player]
		if before == nil or DataService.Get(player) == nil then
			continue
		end
		local now = snapshot(player)
		if now.best ~= before.best then
			say(`{stamp()} {player.Name} : BestHeistZone {field(before.best)} → {field(now.best)} (objet d'un magasin PNJ rapporté à l'abri : seul un vrai braquage le fait monter)`)
		end
		if now.heists ~= before.heists then
			say(`{stamp()} {player.Name} : braquages comptés {field(before.heists)} → {field(now.heists)} (objet rapporté à l'abri)`)
		end
		if now.rebirths ~= before.rebirths then
			say(`{stamp()} {player.Name} : renaissances faites {field(before.rebirths)} → {field(now.rebirths)}`)
		end
		if now.zoneReady ~= before.zoneReady then
			say(`{stamp()} {player.Name} : attribut RebirthZoneReady {field(before.zoneReady)} → {field(now.zoneReady)}`)
		end
		if now.itemOwned ~= before.itemOwned then
			say(`{stamp()} {player.Name} : attribut RebirthItemOwned {field(before.itemOwned)} → {field(now.itemOwned)}`)
		end
		seen[player] = now
	end
end

-- Une demande de renaissance : ce que le serveur avait sous les yeux, une fois RebirthService passé.
local function courseRebirth(player: Player, level: any)
	task.defer(function()
		local data: any = DataService.Get(player)
		if data == nil or type(level) ~= "number" then
			return
		end
		local done = rebirthsOf(data)
		if done >= level then
			say(`{stamp()} {player.Name} : demande de renaissance {level} ACCEPTÉE (renaissances faites = {done} ; BestHeistZone = {field(data.BestHeistZone)})`)
			return
		end
		local tier = Rebirths.Get(level)
		local need = Rebirths.RequiredHeistZone
		local owned = false
		if tier ~= nil and type(data.Items) == "table" then
			for _, entry in data.Items do
				if type(entry) == "table" and entry.Id == tier.ItemId and entry.Spot == nil then
					owned = true
					break
				end
			end
		end
		local zoneText = if need == nil
			then "aucun verrou de zone"
			else `BestHeistZone = {field(data.BestHeistZone)}, requis {need} : {if type(data.BestHeistZone) == "number" and data.BestHeistZone >= need then "bon" else "PAS BON (« Rob the zone first »)"}`
		say(`{stamp()} {player.Name} : demande de renaissance {level} REFUSÉE ou ignorée (renaissances faites = {done}) ; {zoneText} ; objet requis {if tier then tier.ItemId else "?"} : {if owned then "présent" else "absent"} ; argent = {field(data.Cash)}, requis {if tier then tostring(tier.Cash) else "?"} (plaques non comptées ici)`)
	end)
end

local function startCourse()
	if Settings.Course.Enabled ~= true then
		return
	end
	DataService.OnProfileLoaded(function(player: Player)
		local ok, err = pcall(courseProfileLoaded :: any, player)
		if not ok then
			warn(`{PREFIX} parcours, profil de {player.Name} : {tostring(err)}`)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		seen[player] = nil
	end)
	pcall(function()
		Net.Server.Rebirth:Connect(function(player: Player, level: any)
			courseRebirth(player, level)
		end)
	end)
	task.spawn(function()
		while true do
			task.wait(Settings.Course.PollSeconds)
			local ok, err = pcall(coursePoll :: any)
			if not ok then
				warn(`{PREFIX} parcours : {tostring(err)}`)
			end
		end
	end)
	say(`{stamp()} parcours : lignes datées allumées (profil de joueur, BestHeistZone, renaissance)`)
end

------------------------------------------------------------------------------
-- Démarrage
------------------------------------------------------------------------------

function LaunchProfileService.Start()
	local launch = LiveFeatures.Launch()
	if launch == nil or Settings.Enabled ~= true then
		return
	end
	local allowed = LaunchProfile.Allowed()
	local requested = launch.requested ~= nil and launch.requested ~= DEFAULT
	if not allowed then
		-- PROD, TEST, LAB ou autre jeu : jamais de profil. Une demande posée par erreur est dite une fois, sans alerte.
		if requested then
			say(`profil « {tostring(launch.requested)} » demandé ({tostring(launch.requestedBy)}) mais ignoré dans ce jeu : {tostring(launch.refused)} ; Config/Features est lu tel quel`)
		end
		return
	end
	local okReport, report = pcall(compute)
	if not okReport or report == nil then
		warn(`{PREFIX} rapport de démarrage en erreur : {tostring(report)}`)
	else
		for _, line in report.lines do
			say(line)
		end
		if launch.active ~= DEFAULT then
			loadedMessage = string.format(Settings.Messages.Loaded, report.on, report.off, report.gaps)
		end
	end
	-- Un profil demandé après le démarrage (réponse tardive de ConfigService) : alerte tout de suite.
	LiveFeatures.OnLaunch(function()
		pcall(watchOnce)
		watch()
	end)
	if launch.active == DEFAULT and not requested then
		-- Serveur publié dont la configuration distante n'a pas été lue : dit tout de suite, avec l'économie en vigueur.
		local status = LiveFeatures.Status()
		if status ~= nil and status.config ~= "ok" and not RunService:IsStudio() then
			local economy = LaunchProfile.Readings().Economy or "?"
			warn(`{PREFIX} configuration distante pas lue au démarrage (ConfigService : {status.config}) : la clé {Settings.KeyPrefix}<profil> n'a pas pu être lue. Si une séance candidate était annoncée, elle n'est PAS chargée : ce serveur tourne sur le profil « {DEFAULT} », économie table {economy}. Une réponse tardive ne chargera rien : il faudra un nouveau serveur.`)
			unreadNotice = string.format(Settings.Messages.ConfigUnread, economy)
			pcall(watchOnce :: any)
			watch()
		end
		return
	end
	if launch.active ~= DEFAULT then
		setAttribute(Settings.ReadingsAttribute, LaunchProfile.Pack(LaunchProfile.Readings()))
		publishFlags()
		LiveFeatures.OnChanged(function()
			publishFlags()
		end)
		startCourse()
	end
	pcall(watchOnce)
	watch()
end

return LaunchProfileService

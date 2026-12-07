--!strict
-- LaunchProfileController (client ; Cantin, 07/12 : mode « V1 candidate » sur le DEV) : rapport de démarrage du profil
-- de fonctions côté client. Le profil lui-même est déjà posé par Shared/LiveFeatures au premier require de
-- Config/Features (attribut du module, lu avant ReadyAttribute) : ce contrôleur ne choisit rien, il lit, compare avec
-- ce que le serveur annonce et dit. Réglages : Config/LaunchMode ; logique : Shared/LaunchProfile ; côté serveur :
-- LaunchProfileService. Lignes « [V1Candidate] (client) … ».
--
-- Profil « Dev » (le DEV habituel, la PROD, tout autre jeu) : rien n'est écrit, rien ne tourne.
-- Profil chargé :
--   - profil, empreinte du module généré (celle du serveur, celle de ce client), nombre de fonctions allumées et éteintes ;
--   - ÉCARTS avec le profil (interrupteur dont la valeur chez ce client n'est pas celle du tableau) ;
--   - ÉCARTS avec le serveur : chaque interrupteur lu autrement que lui (attribut FlagsAttribute du module, attendu au
--     plus ClientCompareWaitSeconds), chaque valeur lue par les modules de Config autrement que lui (ReadingsAttribute) ;
--   - boutique Robux vue par ce client (en vente, « Soon », en attente de décision, cachées) ;
--   - un écart : ligne d'erreur dans la sortie et, pour un admin, un message à l'écran (NotifyController.Show).
-- Profil reçu en retard (état du serveur pas arrivé dans ClientWaitSeconds) : le rapport est refait et le dit.
-- Chef code (07/12) : dans le jeu DEV publié, tant que l'état du serveur n'est pas reçu, les achats Robux de ce client
-- sont fermés (Config/ProductIds.PurchasesBlocked) : une ligne le dit tout de suite, une autre à la réception (profil
-- Dev compris ; jamais dans Studio, où un achat est un achat de test).
-- Parcours (Config/LaunchMode.Course) : à chaque ouverture de l'écran de la boutique Robux, les cartes visibles et leur
-- texte de prix sont relevés dans la sortie (« Soon », prix, « Owned »…), sans rien toucher à l'écran.
--
-- API (bancs) : LaunchProfileController.Report() -> Report?

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Features = require(Shared:WaitForChild("Config"):WaitForChild("Features"))
local LaunchProfile = require(Shared:WaitForChild("LaunchProfile"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))

local Settings = LaunchProfile.Settings
local Data = LaunchProfile.Data
local PREFIX = Settings.LogPrefix
local DEFAULT = LaunchProfile.Default
local ADMIN_ATTRIBUTE = "IsAdmin" -- posé par AdminService
local ADMIN_WAIT = 10 -- s : attente de l'attribut IsAdmin avant le message à l'écran
local SHOP_SETTLE = 1 -- s après l'ouverture de la boutique : ses cartes sont posées

export type Report = {
	profile: string,
	lines: { string },
	gaps: number, -- écarts avec le profil
	serverGaps: number, -- écarts avec le serveur (interrupteurs et valeurs lues)
	compared: boolean, -- l'état du serveur est arrivé à temps
}

local LaunchProfileController = {}
LaunchProfileController.Priority = 950

local startedAt = os.clock()

local function say(message: string)
	print(`{PREFIX} (client) {message}`)
end

local function errorLine(message: string)
	task.spawn(function()
		error(`{PREFIX} (client) {message}`, 0)
	end)
end

local function stamp(): string
	return `{os.date("%H:%M:%S")} (+{string.format("%.1f", os.clock() - startedAt)} s)`
end

local function featuresModule(): Instance?
	local config = Shared:FindFirstChild("Config")
	return if config then config:FindFirstChild("Features") else nil
end

local function attribute(name: string): any
	local module = featuresModule()
	if module == nil then
		return nil
	end
	local ok, value = pcall(function(): any
		return module:GetAttribute(name)
	end)
	return if ok then value else nil
end

-- Attend au plus `seconds` qu'un attribut du module soit posé par le serveur.
local function waitAttribute(name: string, seconds: number): any
	local deadline = os.clock() + seconds
	local value = attribute(name)
	while value == nil and os.clock() < deadline do
		task.wait(0.25)
		value = attribute(name)
	end
	return value
end

-- Le rapport ; `wait` : attendre l'état du serveur (FlagsAttribute) avant de comparer.
local function compute(wait: boolean): Report?
	local launch = LiveFeatures.Launch()
	if launch == nil or launch.active == DEFAULT then
		return nil
	end
	local lines: { string } = {}
	local function add(line: string)
		table.insert(lines, line)
	end
	local names = LaunchProfile.FlagNames(Features)
	local on, off = 0, 0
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
	add("===== rapport de démarrage (client) =====")
	add(`profil chargé : « {launch.active} », dit par le serveur{if launch.late then " EN RETARD (après le premier require de Config/Features : les modules déjà chargés gardent les valeurs du fichier)" else ", avant toute lecture de Config/Features"}`)
	for _, note in launch.notes do
		add(`remarque : {note}`)
	end
	local mine = LaunchProfile.Fingerprint()
	add(`module généré le {Data.GeneratedAt} ; empreinte de ce client {mine}, annoncée par le serveur {tostring(launch.fingerprint)}`)
	add(`{#names} interrupteurs lus ; fonctions : {on} allumées, {off} éteintes`)

	local gaps = 0
	if launch.late then
		gaps += 1
	end
	if launch.fingerprint ~= mine then
		gaps += 1
		add("ÉCART : le serveur et ce client n'ont pas le même module généré (empreintes différentes)")
	end
	local flagGaps = LaunchProfile.Gaps(launch.active, Features, LiveFeatures.Source)
	gaps += #flagGaps
	add(if #flagGaps == 0
		then "écarts d'interrupteurs avec le tableau : aucun"
		else `écarts d'interrupteurs avec le tableau : {#flagGaps} (valeurs envoyées par le serveur : clé distante ou commande d'admin)`)
	for _, gap in flagGaps do
		add(`  ÉCART {gap.Switch} = {tostring(gap.Have)} chez ce client (source : {gap.Source}), profil : {tostring(gap.Want)}`)
	end

	-- Avec le serveur : interrupteur par interrupteur, puis les valeurs lues par les modules de Config.
	local serverGaps = 0
	local serverFlags = if wait then waitAttribute(Settings.FlagsAttribute, Settings.ClientCompareWaitSeconds) else attribute(Settings.FlagsAttribute)
	local compared = type(serverFlags) == "string"
	if not compared then
		add(`état du serveur pas reçu ({Settings.FlagsAttribute} absent{if wait then ` après {Settings.ClientCompareWaitSeconds} s` else ""}) : comparaison avec le serveur impossible`)
	elseif #(serverFlags :: string) ~= #names then
		serverGaps += 1
		add(`ÉCART client/serveur : le serveur annonce {#(serverFlags :: string)} interrupteurs, ce client en lit {#names} : pas la même version de Config/Features`)
	else
		local text = serverFlags :: string
		for index, name in names do
			local server = string.sub(text, index, index) == "1"
			local client = (Features :: any)[name] == true
			if server ~= client then
				serverGaps += 1
				add(`  ÉCART client/serveur : {name} = {tostring(client)} chez ce client, {tostring(server)} sur le serveur`)
			end
		end
		add(if serverGaps == 0 then `interrupteurs : ce client lit les {#names} comme le serveur` else `interrupteurs lus autrement que le serveur : {serverGaps}`)
	end
	local readings = LaunchProfile.Readings()
	local serverReadings = LaunchProfile.Unpack(attribute(Settings.ReadingsAttribute))
	local keys: { string } = {}
	for key in serverReadings do
		table.insert(keys, key)
	end
	table.sort(keys)
	local wrong = 0
	for _, key in keys do
		if readings[key] ~= nil and readings[key] ~= serverReadings[key] then
			wrong += 1
			add(`  ÉCART client/serveur, valeur lue {key} : {readings[key]} chez ce client, {serverReadings[key]} sur le serveur`)
		end
	end
	serverGaps += wrong
	add(`valeurs lues par les modules : {LaunchProfile.Pack(readings)}{if #keys == 0 then " (celles du serveur pas reçues)" elseif wrong == 0 then " : comme le serveur" else ""}`)

	local shop = LaunchProfile.Shop()
	local state = if shop.Cut
		then "interface ouverte, achats COUPÉS pour cette séance (V1CandidatePurchases)"
		elseif shop.PurchasesOff then "achats coupés (jeu TEST ou LAB)"
		elseif shop.Blocked then `achats FERMÉS sur ce client ({if shop.Why == "Pending" then "état du serveur pas encore reçu" else "profil reçu en retard, qui coupe les achats"}) : les cartes disent « Not available in test », aucune fenêtre d'achat`
		elseif shop.Live and shop.StudioTest then "ouverte, achats permis dans Studio (achats de test : aucun Robux pris)"
		elseif shop.Live then "ouverte"
		else "vitrine"
	add(`boutique Robux : {state} ; {if shop.Cut then "offres du jour J" elseif shop.Blocked then "se vendraient si les achats étaient ouverts" else "en vente"} ({#shop.Sale}) : {table.concat(shop.Sale, ", ")}`)
	add(`  {if shop.Cut then "indisponibles même achats permis, « Soon »" else "visibles avec « Soon »"} ({#shop.Soon}) : {table.concat(shop.Soon, ", ")} ; en attente d'une décision : {if #shop.Hold > 0 then table.concat(shop.Hold, ", ") else "aucune"} ; cachées : {table.concat(shop.Hidden, ", ")}`)
	local alert = attribute(Settings.AlertAttribute)
	if type(alert) == "string" then
		add(`alerte du serveur : {alert}`)
	end
	add(`===== fin du rapport (client) : profil « {launch.active} », {gaps} écart(s) avec le tableau, {serverGaps} avec le serveur =====`)
	return { profile = launch.active, lines = lines, gaps = gaps, serverGaps = serverGaps, compared = compared }
end

function LaunchProfileController.Report(): Report?
	return compute(false)
end

-- Message à l'écran d'un admin (NotifyController, s'il est là).
local function showAdmin(message: string)
	local player = Players.LocalPlayer
	local deadline = os.clock() + ADMIN_WAIT
	while player:GetAttribute(ADMIN_ATTRIBUTE) ~= true and os.clock() < deadline do
		task.wait(0.5)
	end
	if player:GetAttribute(ADMIN_ATTRIBUTE) ~= true then
		return
	end
	local module = script.Parent:FindFirstChild("NotifyController")
	if module == nil or not module:IsA("ModuleScript") then
		return
	end
	local ok, notify = pcall(require, module :: any)
	if ok and type(notify) == "table" and type(notify.Show) == "function" then
		pcall(notify.Show, message, "Warning")
	end
end

local function report()
	local ok, result = pcall(compute, true)
	if not ok or result == nil then
		if not ok then
			warn(`{PREFIX} (client) rapport de démarrage en erreur : {tostring(result)}`)
		end
		return
	end
	for _, line in result.lines do
		say(line)
	end
	if result.serverGaps > 0 or not result.compared then
		errorLine(if result.compared
			then `ALERTE : ce client lit {result.serverGaps} valeur(s) autrement que le serveur (lignes « ÉCART client/serveur » ci-dessus)`
			else "ALERTE : l'état du serveur n'est pas arrivé : ce client n'a pas pu se comparer à lui")
		showAdmin(string.format(Settings.Messages.ClientGap, result.serverGaps))
	end
end

------------------------------------------------------------------------------
-- Parcours : relevé de la boutique Robux à chaque ouverture
------------------------------------------------------------------------------

local function textOf(inst: Instance): string?
	if inst:IsA("TextLabel") or inst:IsA("TextButton") then
		return inst.Text
	end
	local label = inst:FindFirstChildWhichIsA("TextLabel", true)
	return if label then label.Text else nil
end

local function shown(inst: Instance, root: Instance): boolean
	local current: Instance? = inst
	while current ~= nil and current ~= root do
		if current:IsA("GuiObject") and not current.Visible then
			return false
		end
		current = current.Parent
	end
	return true
end

-- Chaque texte de prix visible de l'écran, avec le nom de sa carte (ItemName) ou de son lot (Count).
local function shopLines(screen: Instance): { string }
	local lines: { string } = {}
	for _, descendant in screen:GetDescendants() do
		if descendant.Name ~= "Price" or not shown(descendant, screen) then
			continue
		end
		local card: Instance? = descendant.Parent
		local label: string? = nil
		for _ = 1, 4 do
			if card == nil or card == screen then
				break
			end
			local named = card:FindFirstChild("ItemName") or card:FindFirstChild("Count")
			if named ~= nil then
				label = textOf(named)
				break
			end
			card = card.Parent
		end
		table.insert(lines, `{label or (if card then card.Name else "?")} → {textOf(descendant) or "?"}`)
	end
	table.sort(lines)
	return lines
end

local function watchShop()
	local player = Players.LocalPlayer
	local gui = player:WaitForChild("PlayerGui", 30)
	if gui == nil then
		return
	end
	local watched: { [Instance]: boolean } = {}
	local function hook(child: Instance)
		if watched[child] or child.Name ~= Settings.Course.ShopScreen or not child:IsA("ScreenGui") then
			return
		end
		watched[child] = true
		local screen = child :: ScreenGui
		local function dump()
			if not screen.Enabled then
				return
			end
			task.wait(SHOP_SETTLE)
			if not screen.Enabled then
				return
			end
			local ok, lines = pcall(shopLines, screen)
			if not ok then
				warn(`{PREFIX} (client) relevé de la boutique en erreur : {tostring(lines)}`)
				return
			end
			say(`{stamp()} boutique Robux ouverte : {#lines} prix visibles (nom de la carte → texte du prix)`)
			for _, line in lines do
				say(`  {line}`)
			end
		end
		screen:GetPropertyChangedSignal("Enabled"):Connect(function()
			task.spawn(dump)
		end)
		task.spawn(dump)
	end
	for _, child in gui:GetChildren() do
		hook(child)
	end
	gui.ChildAdded:Connect(hook)
end

function LaunchProfileController.Start()
	if Settings.Enabled ~= true then
		return
	end
	local launch = LiveFeatures.Launch()
	if launch == nil then
		return
	end
	local started = false
	local function begin()
		report()
		if not started and Settings.Course.Enabled == true then
			started = true
			task.spawn(watchShop)
		end
	end
	-- Chef code (07/12) : jeu DEV publié, ce client n'a pas encore reçu l'état du serveur : il ne sait pas si le serveur
	-- est en séance V1 candidate, ses achats Robux sont fermés jusqu'à la réception (Config/ProductIds.PurchasesBlocked).
	-- Dit tout de suite, puis à la réception, même sur le profil Dev.
	local waiting = false
	local function purchasesLine(now: LiveFeatures.Launch)
		local blocked, why = LaunchProfile.PurchasesBlocked()
		if blocked and why == "Pending" then
			if not waiting then
				waiting = true
				warn(`{PREFIX} (client) état du serveur pas encore reçu : ce client ne sait pas si le serveur est en séance V1 candidate. Achats Robux FERMÉS sur ce client jusqu'à sa réception (cartes « Not available in test », aucune fenêtre d'achat).`)
			end
		elseif waiting then
			waiting = false
			say(`état du serveur reçu : profil « {now.active} » ; achats Robux {if blocked then "toujours fermés sur ce client (ce profil les coupe)" else "de nouveau comme sur le serveur"}`)
		end
	end
	purchasesLine(launch)
	-- Profil reçu en retard : le rapport est refait. État du serveur reçu en retard avec le profil Dev : la ligne des achats.
	LiveFeatures.OnLaunch(function(now: LiveFeatures.Launch)
		purchasesLine(now)
		if now.active ~= DEFAULT then
			task.spawn(begin)
		end
	end)
	if launch.active ~= DEFAULT then
		begin()
		return
	end
	-- Le serveur annonce un profil que ce client n'a pas chargé (profil inconnu de ce client, module absent, refus) :
	-- il lit Config/Features autrement que le serveur. Dit tout de suite, dans les jeux permis seulement.
	local announced = attribute(Settings.ProfileAttribute)
	if type(announced) == "string" and announced ~= launch.active and LaunchProfile.Allowed() then
		errorLine(`ALERTE : le serveur annonce le profil « {announced} », ce client est resté sur « {launch.active} » ({tostring(launch.refused)}) : il lit Config/Features autrement que le serveur`)
		showAdmin(string.format(Settings.Messages.ClientProfile, announced))
	end
end

return LaunchProfileController

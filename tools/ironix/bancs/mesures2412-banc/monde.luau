--!nocheck
-- Banc mesures2412, monde des parties regles et heure : vrais TelemetryService, Telemetry/Quit, Telemetry/Friction, FunnelService et
-- TutorialTelemetry ; les services de jeu sont des signaux que le scénario lance.
advance(1000)
plante()
local serveur = folder(ServerScriptService, "Server")
SERVICES = folder(serveur, "Services")
FAUX = {}
local ecoute = {}
local function abonne(nom)
	ecoute[nom] = {}
	return function(fn) table.insert(ecoute[nom], fn) return function() end end
end
local function lance(nom, ...)
	for _, fn in ecoute[nom] do taskLib.spawn(fn, ...) end
end
PROFILS, PHASE = {}, "Day"
FAUX.BatService = { OnHit = abonne("bat") }
FAUX.CarryService = { OnCarryStarted = abonne("prise"), OnCarryEnded = abonne("fin") }
FAUX.DataService = { Get = function(p) return PROFILS[p] end, OnProfileLoaded = abonne("charge"), OnProfileReleasing = abonne("depart"), CreatedAt = function() return 1 end }
FAUX.DisplayService = { OnCashOut = abonne("caisse") }
FAUX.GuardService = { OnCatch = abonne("capture"), IsInSafeZone = function() return false end, IsChased = function() return false end }
FAUX.NightCycleService = { GetPhase = function() return PHASE end }
FAUX.PvPService = { OnTheftStarted = abonne("volDebut"), OnTheftEnded = abonne("volFin"), GetIntruders = function() return {} end, GetTheft = function() return nil end }
FAUX.ShopService = { OnPurchase = abonne("achat") }
FAUX.WindowService = { OnHit = abonne("coup"), OnBroken = abonne("casse") }
FAUX.UnboxService = { OnItemStowed = abonne("range") }
FAUX.TutorialService = { OnStepChanged = function() end }
FAUX.PlotService = { GetPlot = function() return nil end }
for nom in FAUX do
	SOURCES["faux/" .. nom] = `return FAUX.{nom}`
	moduleScript(SERVICES, nom, "faux/" .. nom)
end
SOURCES["faux/ProfileStore"] = "return FERMETURE"
FERMETURE = { IsClosing = false } -- serveur qui ferme
moduleScript(folder(serveur, "Packages"), "ProfileStore", "faux/ProfileStore")
brancheMesures()
moduleScript(SERVICES, "FunnelService", "server/Services/FunnelService.luau")
moduleScript(SERVICES, "TutorialTelemetry", "server/Services/TutorialTelemetry.luau")
local function module(nom) return requireModule(SERVICES:FindFirstChild(nom), "server") end
local Net = partage("Net/Net")
local T = module("TelemetryService")
T.Init()
module("FunnelService").Init()
local Tuto = module("TutorialTelemetry")
local Quit = requireModule(SERVICES:FindFirstChild("Telemetry"):FindFirstChild("Quit"), "server")
local Bus = partage("Friction")
local magasin = make("Model", { Name = "STORE" }, Workspace)

local function remote(player, nom, ...)
	ReplicatedStorage.Remotes:FindFirstChild(nom).OnServerEvent:Fire(player, ...)
end
local ids = 0
local function arrive(neuf)
	ids += 1
	local player = make("Player", { Name = "Joueur" .. ids, UserId = ids }, Players)
	Players.PlayerAdded:Fire(player)
	PROFILS[player] = {
		Cash = 500, Items = {}, Display = {}, Index = {}, Tutorial = { Step = if neuf then 1 else 13, Done = not neuf },
		Lifetime = { Heists = if neuf then 0 else 40, Steals = 0, Defenses = 0, PlaySeconds = if neuf then 0 else 90000 },
		LastLeaveAt = if neuf then nil else 500,
	}
	lance("charge", player)
	remote(player, "FunnelStep", "Loaded", 8)
	remote(player, "Friction", "Fps", 41)
	return player
end
local function part(player)
	lance("depart", player)
	Players.PlayerRemoving:Fire(player)
	flush()
	PROFILS[player] = nil
	player.Parent = nil
end
local function envoi(player, cle, champs, valeur) T.LogEvent(player, cle, champs, valeur) end

-- Un braquage, tel que les services de jeu l'annoncent aujourd'hui.
local function braquage(player, zone, n)
	local data = PROFILS[player]
	magasin:SetAttribute("Zone", zone)
	Quit.Zone(player, zone)
	for _ = 1, 12 do lance("coup", player, "W" .. zone, "NPC", magasin, 5) end
	if n % 5 == 0 then
		Bus.Blocked(player, "Weapon", zone) -- pas cassée à temps
		return
	end
	lance("casse", { Kind = "NPC", Model = magasin, Breaker = player, WindowId = "W" .. zone })
	local objet = { Kind = "NPCItem", ItemId = "Z1_ChocolatDeDubai", Rarity = if n % 9 == 0 then "Legendary" else "Rare", Zone = zone, StoreId = "STORE_Z" .. zone, SlotId = "S/" .. n }
	envoi(player, "LockpickSeries", { "Level - 2", "Device - Touch", `End - Picked_Z{zone}` }, 3)
	lance("prise", player, objet)
	if n % 4 == 0 then
		lance("capture", player, zone, false, true)
		lance("fin", player, objet, "Dropped", "Caught")
		return
	end
	lance("fin", player, objet, "Consumed", "Consumed")
	data.Lifetime.Heists += 1
	lance("range", player, "uid" .. n, objet.ItemId, objet.StoreId)
	envoi(player, "HeistSecured", { "Day - 0", `Zone - {zone}`, "Gift - NotClaimed" })
	Quit.Zone(player, 0)
end


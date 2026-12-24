--!nocheck
-- Banc mesures2412, partie boutique : vrais ShopService, WindowService, InventoryService, DisplayService, TrainingService, ToolService,
-- UnboxService, DataService, FunnelService, TelemetryService, Telemetry/Quit et Telemetry/Friction, avec le vrai Net (faux Roblox d'a53).
-- ALLUME : la mesure doit partir. Attentes en littéraux.
advance(1000)
local STUBS = {
	GuardService = [[
return { IsChased = function(p) return POURSUIVI == p end, IsStunned = function() return false end, OnCatch = function() return function() end end,
	IsInSafeZone = function(position) return position.X < 250 end }
]],
	BatService = [[ return { OnHit = function() return function() end end } ]],
	NightCycleService = [[ return { GetPhase = function() return PHASE end, OnPhaseChanged = function() return function() end end } ]],
}
PHASE, POURSUIVI = "Day", nil
for nom, source in STUBS do
	SOURCES["stub/mesures/" .. nom] = source
	moduleScript(SERVICES, nom, "stub/mesures/" .. nom)
end
SOURCES["stub/PvPService"] = [[
local PvPService = {}
function PvPService.OnTheftStarted(_fn) return function() end end
function PvPService.OnTheftEnded(fn) table.insert(PVP_ENDED, fn) return function() end end
function PvPService.GetIntruders() return {} end
function PvPService.GetTheft() return nil end
return PvPService
]]
moduleScript(SERVICES, "CosmeticService", "server/Services/CosmeticService.luau")
moduleScript(SERVICES, "FunnelService", "server/Services/FunnelService.luau")
brancheMesures()
-- Arches : zone 1 à x = 500, zone 2 à x = 1500 ; magasin de la zone 2 à x = 2000.
for zone, x in { 500, 1500 } do
	local arche = make("Part", { Name = "Gate" .. zone, Anchored = true, CFrame = CFrame.new(x, 5, 0), Size = Vector3.new(1, 10, 60) }, MAP)
	arche:SetAttribute("Zone", zone)
	addTag(arche, "ZoneGate")
end
local store = make("Model", { Name = "STORE_Z2_Bijouterie" })
make("Part", { Name = "Window", Anchored = true, Size = Vector3.new(12, 8, 0.4), CFrame = CFrame.new(2000, 4, 0) }, store)
store:SetAttribute("Zone", 2)
store.Parent = MAP
addTag(store, "NPCStore")
SERVICES:FindFirstChild("WindowService").Name = "WindowService_Harnais" -- le bouchon d'a266 : un seul module de ce nom, comme en jeu
moduleScript(SERVICES, "WindowService", "server/Services/WindowService.luau")
startServer()
local Data, ToolS = serverModule("DataService"), serverModule("ToolService")
if DIAG then for _, l in LOG do if l.kind == "WARN" or string.find(l.text, "Telemetry", 1, true) then print(l.text) end end end
local window = store.Window
local id = window:GetAttribute("WindowId")
local FRONT = Vector3.new(2000, 3, 4)

local function profil(neuf)
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	if neuf then
		data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	end
	return data
end
local function argent(player, amount)
	local cash = dataOf(player).Cash
	if cash > amount then Data.SpendCash(player, cash - amount) elseif cash < amount then Data.AddCash(player, amount - cash) end
	flush()
end
local function acheter(player, item)
	fireAs(player, "BuyItem", item)
	flush()
end
local function outil(player)
	for _, tool in player:FindFirstChild("Backpack"):GetChildren() do
		if tool:IsA("Tool") and not ToolS.IsHoldingTool(player) then
			tool.Parent = player.Character
			if not ToolS.IsHoldingTool(player) then tool.Parent = player:FindFirstChild("Backpack") end
		end
	end
	assert(ToolS.IsHoldingTool(player), "outil pas en main")
end
local function coup(player)
	outil(player)
	fireAs(player, "HitWindow", id)
	flush()
end
local function dernier(player, texteVoulu)
	return #notifies(player, texteVoulu)
end

section("pas assez d'argent : un envoi par joueur, par raison et par minute")
local ada, bob = join("Ada", profil(true), 71), join("Bob", profil(false), 72)
fireAs(ada, "FunnelStep", "Loaded", 3)
fireAs(bob, "FunnelStep", "Loaded", 3)
advance(2)
argent(ada, 30)
argent(bob, 30)
local depuis = #ENVOIS
acheter(ada, "Machete")
attendu("Blocked", ada, depuis, "Blocked (Reason - NotEnoughCash, Zone - 0, Cohort - New) = 1", "premier refus")
check(dernier(ada, "Not enough cash") == 1, "le message du jeu part toujours")
for _ = 1, 5 do
	advance(5)
	acheter(ada, "Machete")
end
attendu("Blocked", ada, depuis, "Blocked (Reason - NotEnoughCash, Zone - 0, Cohort - New) = 1", "cinq refus de plus en 25 s : aucun envoi")
acheter(bob, "Machete")
attendu("Blocked", bob, depuis, "Blocked (Reason - NotEnoughCash, Zone - 0, Cohort - Back) = 1", "un autre joueur a sa propre limite")
depuis = #ENVOIS
advance(34) -- 59 s après le premier
acheter(ada, "Machete")
attendu("Blocked", ada, depuis, "", "59 s après : toujours rien")
advance(2)
acheter(ada, "Machete")
attendu("Blocked", ada, depuis, "Blocked (Reason - NotEnoughCash, Zone - 0, Cohort - New) = 7", "61 s après : un envoi, qui compte les six refus gardés et celui-ci")
acheter(ada, "Cooler9000")
argent(ada, 1e9)
depuis = #ENVOIS
advance(61)
acheter(ada, "Machete")
attendu("Blocked", ada, depuis, "", "achat réussi : aucun refus")
check(ToolS.Owns(ada, "Machete"), "l'achat est bien passé")
attendu("FirstSession", ada, depuis, `FirstSession (Step - Weapon1, nil, nil) = {math.floor(now() - 1000.3)}`, "première arme de la première partie, une fois")

section("vitrine trop dure, vitrine laissée")
advance(1)
moveTo(bob, FRONT)
advance(1)
depuis = #ENVOIS
coup(bob)
advance(7)
attendu("Blocked", bob, depuis, "", "7 s après le coup : rien")
advance(2)
attendu("Blocked", bob, depuis, "Blocked (Reason - GlassTooHard, Zone - 2, Cohort - Back) = 1", "chrono fini, force sous celle du panneau")
advance(12)
attendu("GaveUp", bob, depuis, "", "déjà compté comme un blocage : pas un abandon en plus")
moveTo(ada, FRONT)
advance(1)
table.insert(dataOf(ada).Tools.Owned, "Plunger") -- force 2, celle du panneau de la zone 2 ; vitrine de 54 PV
ToolS.Equip(ada, "Plunger")
advance(1)
check(ada:GetAttribute("Damage") == 2 and sharedModule("Config/Zones")[2].AdvisedDamage == 2 and window:GetAttribute("MaxHP") == 54, "la Plunger d'Ada a la force du panneau")
depuis = #ENVOIS
coup(ada)
advance(2)
coup(ada)
check(window:GetAttribute("Broken") ~= true, "deux coups ne cassent pas la vitrine")
advance(9.5)
attendu("GaveUp", ada, depuis, "", "9,5 s après le dernier coup : pas encore")
advance(2)
attendu("GaveUp", ada, depuis, "GaveUp (What - Window, Zone - 2, Cohort - New) = 2", "assez fort mais parti : vitrine laissée, 2 s de coups")
attendu("Blocked", ada, depuis, "", "assez fort : pas un blocage")
advance(20)
attendu("GaveUp", ada, depuis, "GaveUp (What - Window, Zone - 2, Cohort - New) = 2", "une seule fois")
depuis = #ENVOIS
ToolS.Equip(ada, "Machete")
advance(1)
coup(ada)
for _ = 1, 60 do
	if window:GetAttribute("Broken") == true then break end
	advance(0.25)
	coup(ada)
end
check(window:GetAttribute("Broken") == true, "vitrine cassée")
advance(13)
attendu("GaveUp", ada, depuis, "", "cassée : rien de laissé")
check(#envois("WindowBroken", ada, depuis) == 1, "WindowBroken, la mesure d'avant, part toujours")

section("présentoirs pleins")
local cleoData = profil(true)
for index = 1, 5 do addItem(cleoData, "objet" .. index, "Z1_ChocolatDeDubai", nil, 1, 2) end
local cleo = join("Cleo", cleoData, 73)
fireAs(cleo, "FunnelStep", "Loaded", 3)
advance(2)
depuis = #ENVOIS
for index = 1, 4 do
	advance(1)
	fireAs(cleo, "PlaceItemAuto", "objet" .. index)
	flush()
end
attendu("Blocked", cleo, depuis, "", "quatre objets posés : rien")
advance(1)
fireAs(cleo, "PlaceItemAuto", "objet5")
flush()
check(#notifies(cleo, "All your displays are full!") == 1, "le message du jeu part toujours")
attendu("Blocked", cleo, depuis, "Blocked (Reason - DisplaysFull, Zone - 0, Cohort - New) = 1", "5e objet refusé")
argent(cleo, 0)
acheter(cleo, "Machete")
check(#envois("Blocked", cleo, depuis) == (if ALLUME then 2 else 0) and (not ALLUME or envois("Blocked", cleo, depuis)[2].a == "Reason - NotEnoughCash"), "une autre raison, tout de suite après : comptée à part")

section("tapis quitté tout de suite")
local tapis = refsOfShop(shopOf(cleo)).treadmill + Vector3.new(0, 3, 0)
local function seance(player, duree)
	moveTo(player, tapis)
	advance(0.5)
	local debut = now()
	while player:GetAttribute("TrainingMachine") == nil and now() - debut < 5 do advance(0.1) end
	assert(player:GetAttribute("TrainingMachine") ~= nil, "pas monté sur le tapis")
	advance(duree)
	moveTo(player, refsOfShop(shopOf(player)).center)
	humanoidStop(player)
	advance(1)
	check(player:GetAttribute("TrainingMachine") == nil, `descendu après {duree} s`)
end
function humanoidStop(player)
	fireAs(player, "TrainLeave")
	flush()
end
depuis = #ENVOIS
seance(cleo, 4)
local laisse = envois("GaveUp", cleo, depuis)
check(if ALLUME then #laisse == 1 and laisse[1].a == "What - Treadmill" and laisse[1].b == "Zone - 0" and laisse[1].valeur >= 4 and laisse[1].valeur <= 6 else #laisse == 0, `tapis quitté après 4 s ({liste(laisse)})`)
advance(3)
depuis = #ENVOIS
seance(cleo, 11)
attendu("GaveUp", cleo, depuis, "", "séance de plus de 10 s : rien")

section("perdu : 30 s sans action utile")
advance(1)
argent(cleo, 1e6)
moveTo(cleo, refsOfShop(shopOf(cleo)).center)
advance(20)
acheter(cleo, "Machete") -- action utile : le compte repart
depuis = #ENVOIS
advance(28)
attendu("Lost", cleo, depuis, "", "28 s sans action : pas encore")
advance(4)
local perdu = envois("Lost", cleo, depuis)
check(if ALLUME then #perdu == 1 and perdu[1].a == "Zone - 0" and perdu[1].b == "Phase - PostTuto" and perdu[1].c == "Cohort - New" else #perdu == 0, `après 30 s : perdu, avec la zone et l'étape ({liste(perdu)})`)
advance(120, 0.1)
check(#envois("Lost", cleo, depuis) == (if ALLUME then 1 else 0), "une fois par passage à vide, même après 2 min")
acheter(cleo, "Machete")
argent(cleo, 0)
acheter(cleo, "DisplaySlots")
depuis = #ENVOIS
serverModule("TelemetryService").LogEvent(cleo, "RewardClaim", { "Source - Daily" }) -- une récompense réclamée est une action utile
advance(28)
attendu("Lost", cleo, depuis, "", "récompense réclamée : le compte repart")
advance(4)
check(#envois("Lost", cleo, depuis) == (if ALLUME then 1 else 0), "nouveau passage à vide : compté")
depuis = #ENVOIS
serverModule("TelemetryService").LogEvent(cleo, "RewardClaim", { "Source - Daily" })
POURSUIVI = cleo
advance(60, 0.1)
attendu("Lost", cleo, depuis, "", "poursuivi 60 s : pas perdu")
POURSUIVI = nil
moveTo(cleo, tapis)
advance(45, 0.1)
check(cleo:GetAttribute("TrainingMachine") ~= nil, "sur le tapis")
attendu("Lost", cleo, depuis, "", "45 s sur le tapis : pas perdu")
humanoidStop(cleo)
moveTo(cleo, CORRIDOR)
advance(1)
CarryService.Give(cleo, { Kind = "NPCItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", Zone = 1, StoreId = "S", SlotId = "S/01" })
advance(45, 0.1)
attendu("Lost", cleo, depuis, "", "45 s en portant un objet : pas perdu")
CarryService.Fail(cleo, "Bat")
flush()
local perte = envois("GaveUp", cleo, depuis)
check(#perte == (if ALLUME then 1 else 0) and (not ALLUME or (perte[1].a == "What - LootBat" and perte[1].b == "Zone - 1" and perte[1].valeur == 45)), `objet perdu sur un coup, après 45 s de portage ({liste(perte)})`)
local dan = join("Dan", profil(false), 74) -- écran de chargement jamais fermé
depuis = #ENVOIS
advance(60, 0.1)
attendu("Lost", dan, depuis, "", "chargement pas fini : pas perdu")

section("fenêtres refermées tout de suite, menu de Roblox")
depuis = #ENVOIS
client(ada, "Screen_Weapons", 1.4)
attendu("GaveUp", ada, depuis, "GaveUp (What - Screen_Weapons, Zone - 2, Cohort - New) = 1", "fenêtre refermée après 1,4 s")
depuis = #ENVOIS
client(ada, "Screen_Weapons", 2.5)
client(ada, "Screen_Pirate", 1)
client(ada, "Bonjour", 1)
advance(1)
client(ada, "Screen_Weapons")
attendu("GaveUp", ada, depuis, "", "2,5 s, fenêtre inconnue, genre inconnu, sans durée : ignorés")
advance(61)
acheter(ada, "Machete")
depuis = #ENVOIS
client(ada, "Menu")
advance(58)
attendu("EscMenu", ada, depuis, "", "58 s après l'ouverture : rien")
advance(4)
local menu = envois("EscMenu", ada, depuis)
check(if ALLUME then #menu == 1 and menu[1].a == "Outcome - Stayed" and menu[1].b == "LastAction - ZoneEnter" or #menu == 1 and menu[1].a == "Outcome - Stayed" else #menu == 0, `resté 60 s de plus ({liste(menu)})`)

section("six envois par joueur et par minute au plus")
advance(61)
depuis = #ENVOIS
for _ = 1, 20 do
	client(ada, "Screen_Weapons", 1)
	advance(1)
end
check(#envois("GaveUp", ada, depuis) == (if ALLUME then 6 else 0), `20 fenêtres refermées en 20 s : 6 envois ({#envois("GaveUp", ada, depuis)})`)
client(bob, "Screen_Weapons", 1)
check(#envois("GaveUp", bob, depuis) == (if ALLUME then 1 else 0), "l'autre joueur garde ses places")
advance(60)
depuis = #ENVOIS
client(ada, "Screen_Weapons", 1)
check(#envois("GaveUp", ada, depuis) == (if ALLUME then 1 else 0), "la minute d'après : de nouveau")

section("première partie : nuit, vol subi, vol réussi, durées")
depuis = #ENVOIS
PHASE = "Night"
advance(2)
check(#envois("FirstSession", bob) == 0, "ancien joueur : aucune étape")
local function etapes(player)
	local noms = {}
	for _, e in envois("FirstSession", player) do table.insert(noms, (string.gsub(e.a, "Step %- ", ""))) end
	table.sort(noms)
	return table.concat(noms, " ")
end
PHASE = "Day"
for _, fn in PVP_ENDED do fn(cleo, ada, "Z1_ChocolatDeDubai", "Stolen", "Deposited") end
for _, fn in PVP_ENDED do fn(cleo, ada, "Z1_ChocolatDeDubai", "Stolen", "Deposited") end
for _, fn in PVP_ENDED do fn(cleo, bob, "Z1_ChocolatDeDubai", "Returned", "Bat") end
flush()
check(etapes(cleo) == (if ALLUME then "Min05 Min10 Night1 Steal1 TutoDone Weapon1" else ""), `Cleo ({etapes(cleo)})`)
argent(ada, 1e9)
advance(61)
moveTo(ada, shopOf(ada):GetPivot().Position + Vector3.new(0, 3, 0))
advance(1)
acheter(ada, "DisplaySlots")
advance(1)
acheter(ada, "DisplaySlots")
advance(30)
local tuto = envois("FirstSession", ada)
check(etapes(ada) == (if ALLUME then "Min05 Min10 Night1 Robbed1 TutoDone Upgrade1 Weapon1" else ""), `Ada, chaque étape une seule fois ({etapes(ada)})`)

section("départ")
client(ada, "Fps", 27.6)
acheter(ada, "Cooler9000")
argent(ada, 0)
advance(1)
acheter(ada, "DisplaySlots")
client(ada, "Menu")
advance(9)
depuis = #ENVOIS
local duree = math.floor(now() - 1000)
leave(ada)
attendu("LeaveSpot", ada, depuis, "LeaveSpot (Zone - 0, Blocked - NotEnoughCash, Cohort - New) = 2", "zone, dernier refus, deux vols subis")
attendu("EscMenu", ada, depuis, "EscMenu (Outcome - Left, LastAction - Purchase, Cohort - New) = 9", "menu ouvert, puis parti 9 s après")
local tech = envois("SessionTech", ada, depuis)
check(if ALLUME then #tech == 1 and tech[1].a == "Fps - 20-30" and tech[1].b == "Ping - 80-150" and tech[1].c == "Cohort - New" and math.abs(tech[1].valeur - duree) <= 1 else #tech == 0, `technique : images, ping, durée {duree} ({liste(tech)})`)
check(#envois("SessionEnd", ada, depuis) == 1, "SessionEnd, la mesure d'avant, part toujours, une fois")
depuis = #ENVOIS
moveTo(bob, FRONT)
advance(130, 0.1)
leave(bob)
attendu("LeaveSpot", bob, depuis, "LeaveSpot (Zone - 2, Blocked - None, Cohort - Back) = 0", "parti de la zone 2 ; le refus d'il y a plus de 2 min ne compte plus")
local techBob = envois("SessionTech", bob, depuis)
check(if ALLUME then #techBob == 1 and techBob[1].a == "Fps - Unknown" and techBob[1].b == "Ping - Unknown" else #techBob == 0, `rien reçu du client : Unknown ({liste(techBob)})`)
attendu("EscMenu", bob, depuis, "", "menu jamais ouvert : rien")

section("envois en panne : le jeu ne s'en aperçoit pas")
advance(61)
argent(cleo, 30)
PANNE = true
local essais = ESSAIS
local messages = #notifies(cleo, "Not enough cash")
acheter(cleo, "TikiClub")
check(#notifies(cleo, "Not enough cash") > messages, "refus et message comme d'habitude")
argent(cleo, 1e9)
advance(1)
local argentAvant = dataOf(cleo).Cash
moveTo(cleo, refsOfShop(shopOf(cleo)).center)
advance(1)
acheter(cleo, "DisplaySlots")
check(dataOf(cleo).Cash < argentAvant, "achat payé malgré la panne")
local calme = pcall(serverModule("TelemetryService").LogEvent, cleo, "RewardClaim", { "Source - Daily" })
check(calme, "un envoi refusé ne lève jamais d'erreur chez le service qui l'appelle")
check(ESSAIS > essais, `des envois ont bien été tentés ({ESSAIS - essais})`)
PANNE = false
advance(61)
argent(cleo, 0)
depuis = #ENVOIS
acheter(cleo, "DisplaySlots")
check(#envois("Blocked", cleo, depuis) == (if ALLUME then 1 else 0), "panne finie : les mesures repartent")
check(not logHas("Friction :", "WARN"), "aucune erreur dans le relevé")
depose()
summary("boutique")

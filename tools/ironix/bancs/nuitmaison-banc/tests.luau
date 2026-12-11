--!nocheck
-- Banc nuitmaison (Cantin 11/12, V1 candidate : vigiles de nuit retirés, téléportation de tous à leur boutique à la
-- tombée de la nuit ; Features.NightGuards, Features.NightTeleportHome) : vrais NightCycleService, GuardService,
-- StoreHeistService, CarryService, PlotService, AntiCheatService (strict) sur le harnais du banc a426 (zone safe :
-- x de −425 à 25 ; couloir : x > 25 ; magasins PNJ STORE_A en (65, 45), STORE_B en (65, −45) ; points de ronde de nuit
-- de la zone 1 en x = 150 et 250). Cinq boutiques pour six joueurs : Finn n'a pas de boutique.
--   on       : dans le couloir, dans un magasin PNJ, assis, porteur, sans boutique → téléportés (boutique, sinon côté
--              safe) ; dans la zone safe → ne bouge pas ; aucun vigile de nuit ; aucune détection de l'anti-triche ;
--              objet porté perdu (« NightClosed »), jamais gardé ; ouverture annulée (CancelReveal) ; messages.
--   dev      : fichier tel quel : personne ne bouge, vigiles de nuit lancés, message d'avant.
--   noguards : vigiles coupés, téléportation coupée : personne ne bouge, aucun vigile, message sans vigiles.

makeShop(3, CFrame.new(-300, 0, 100))
makeShop(4, CFrame.new(-100, 0, -100))
makeShop(5, CFrame.new(-200, 0, -100))

startServer()
setStrict(true)
local Features = sharedModule("Config/Features")
local Items = sharedModule("Config/Items")
local S = SCENARIO
local TELEPORT = S == "on"
local GUARDS = S == "dev"

local function insideBox(cframe, size, position)
	local p = cframe:PointToObjectSpace(position)
	return math.abs(p.X) <= size.X / 2 and math.abs(p.Y) <= size.Y / 2 and math.abs(p.Z) <= size.Z / 2
end
local function inOwnShop(player)
	local plot = Plot.GetPlot(player)
	local bounds = plot and plot:FindFirstChild("Bounds")
	local root = rootOf(player)
	return bounds ~= nil and root ~= nil and insideBox(bounds.CFrame, bounds.Size, root.Position)
end
local function inSafeZone(player)
	local root = rootOf(player)
	return root ~= nil and insideBox(SAFE_ZONE.CFrame, SAFE_ZONE.Size, root.Position)
end
local function nightGuards()
	local n = 0
	for _, d in Workspace:GetDescendants() do
		if string.match(d.Name, "^NightGuard_Z%d+_%d+$") then
			n += 1
		end
	end
	return n
end
local function notified(player, text)
	return #remotes("Notify", function(e)
		return e.to == player and e.args[1] == text
	end) > 0
end

section(`N0 Réglages ({S})`)
check(Features.NightGuards == not (S == "on" or S == "noguards"), `N0a Features.NightGuards = {Features.NightGuards}`)
check(Features.NightTeleportHome == TELEPORT, `N0b Features.NightTeleportHome = {Features.NightTeleportHome}`)
check(type(Heist.CancelReveal) == "function", "N0c StoreHeistService.CancelReveal existe")

-- Joueurs, dans l'ordre d'attribution des boutiques (Finn, le 6e, n'en a pas).
local ada = join("Ada", newProfile())
local bob = join("Bob", newProfile())
local cara = join("Cara", newProfile())
local danData = newProfile()
local dan = join("Dan", danData)
local eve = join("Eve", newProfile())
local finn = join("Finn", newProfile())
advance(1)
check(Plot.GetPlot(finn) == nil and Plot.GetPlot(eve) ~= nil, "N0d Finn sans boutique, Eve avec")

-- Positions à la tombée de la nuit. Dev : loin des points de ronde (les vigiles de nuit ne doivent attraper personne
-- pendant le banc).
local FAR = if S == "dev" then 400 else 0
local ROAD_ADA = Vector3.new(150 + FAR, 3, 0)
local IN_STORE = Vector3.new(65, 3, 45) -- Bounds de STORE_A
local CARA_AT = HUB_CENTER
local ROAD_DAN = Vector3.new(120 + FAR, 3, -5)
local ROAD_EVE = Vector3.new(180 + FAR, 3, 8)
local ROAD_FINN = Vector3.new(200 + FAR, 3, -8)
place(ada, ROAD_ADA)
place(bob, IN_STORE)
place(cara, CARA_AT)
place(dan, ROAD_DAN)
place(eve, ROAD_EVE)
place(finn, ROAD_FINN)
settle()

-- Dan porte un objet sorti d'un colis (NPCItem) ; profil : aucun objet.
local item = Items.List[1]
local payload = {
	Kind = "NPCItem",
	ItemId = item.Id,
	Rarity = item.Rarity,
	Zone = 1,
	StoreId = "BancNuitMaison", -- aucun magasin : pas de vigile de jour sur Dan (hors sujet ici)
	SlotId = "BancNuitMaison",
	Luck = 1,
}
check(Carry.StartCarry(dan, payload) == true, "N0e Dan porte un objet")
local ended = {}
Carry.OnCarryEnded(function(player, p, result, reason)
	table.insert(ended, { player = player, payload = p, result = result, reason = reason })
end)
local itemsBefore = 0
for _ in danData.Items do
	itemsBefore += 1
end

-- Eve est assise (siège dans la rue, SeatWeld comme Roblox).
local seat = make("Part", { Name = "BancSeat", Anchored = true, Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(ROAD_EVE - Vector3.new(0, 2, 0)) }, MAP)
local seatWeld = make("Weld", { Name = "SeatWeld" }, seat)
local eveHumanoid = humanoidOf(eve)
eveHumanoid.SeatPart = seat
eveHumanoid.Sit = true

-- Espion de CancelReveal (même table que celle que lit NightCycleService).
local cancelled = {}
local realCancel = Heist.CancelReveal
Heist.CancelReveal = function(player, why)
	cancelled[player] = why
	return realCancel(player, why)
end

local before = {}
for _, p in { ada, bob, cara, dan, eve, finn } do
	before[p] = rootOf(p).Position
end
-- Avertissements attendus exclus : points de ronde absents des zones 2 à 6 du harnais (vigiles allumés seulement).
local function nightWarns()
	return logCount("[NightCycleService]", "WARN") + logCount("[GuardService]", "WARN") - logCount("aucun point de ronde", "WARN")
end
local warnsBefore = nightWarns()
Night.SkipTo("Night", 60)
advance(4)

section(`N1 Tombée de la nuit ({S})`)
check(Night.IsNight(), "N1a c'est la nuit")
check(nightWarns() == warnsBefore, `N1b aucun avertissement nouveau de NightCycleService ni de GuardService ({warnsBefore} → {nightWarns()})`)
if GUARDS then
	check(nightGuards() > 0, `N1c vigiles de nuit lancés (lu {nightGuards()})`)
else
	check(nightGuards() == 0, `N1c aucun vigile de nuit (lu {nightGuards()})`)
end
check(horizontal(rootOf(cara).Position, before[cara]) < 0.5, `N1d Cara (zone safe) n'a pas bougé ({rootOf(cara).Position})`)
check(cancelled[cara] == nil, "N1e Cara : aucune ouverture annulée")
check(notified(cara, "Night has fallen: the street is closed."), "N1f Cara : message de la zone safe")
check(strikes(ada) + strikes(bob) + strikes(cara) + strikes(dan) + strikes(eve) + strikes(finn) == 0 and detections() == 0, `N1g aucune détection de l'anti-triche (journal {detections()})`)

if TELEPORT then
	section("N2 Téléportés (NightTeleportHome)")
	for _, p in { ada, bob, dan, eve } do
		check(inOwnShop(p), `N2a {p.Name} dans sa boutique ({rootOf(p).Position})`)
		check(notified(p, "Night has fallen: back to your shop!"), `N2b {p.Name} : « Night has fallen: back to your shop! »`)
		check(not notified(p, "Night guards are out: get back to the safe zone!"), `N2c {p.Name} : pas l'annonce des vigiles`)
		check(cancelled[p] == "renvoi de nuit", `N2d {p.Name} : ouverture en cours annulée avant (CancelReveal)`)
	end
	check(not inOwnShop(finn) and inSafeZone(finn), `N2e Finn (sans boutique) côté safe ({rootOf(finn).Position})`)
	check(cancelled[finn] == "renvoi de nuit", "N2f Finn : CancelReveal appelé")
	check(Night.IsInCorridor(rootOf(bob).Position) == false, "N2g Bob, sorti du magasin PNJ, n'est plus côté couloir")
	section("N3 Objet porté : perdu (règle des renvois de nuit), jamais gardé")
	check(Carry.IsCarrying(dan) == false, "N3a Dan ne porte plus rien")
	local mine
	for _, e in ended do
		if e.player == dan then
			mine = e
		end
	end
	check(mine ~= nil and mine.result == "Failed" and mine.reason == "NightClosed", `N3b fin du portage : Failed, NightClosed (lu {mine and mine.result}, {mine and mine.reason})`)
	check(mine ~= nil and mine.payload == payload, "N3c le même objet (aucune copie)")
	local itemsAfter = 0
	for _ in danData.Items do
		itemsAfter += 1
	end
	check(itemsAfter == itemsBefore, `N3d aucun objet ajouté au profil de Dan ({itemsBefore} → {itemsAfter})`)
	section("N4 Assise, passage, nuit")
	check(seatWeld.Parent == nil or isDestroyed(seatWeld), "N4a Eve : SeatWeld retiré")
	check(eveHumanoid.Sit == false, "N4b Eve : debout")
	advance(0.5)
	for _, p in { ada, bob, dan, eve, finn } do
		check(p:GetAttribute("NightPass") == nil, `N4c {p.Name} : passage de nuit retiré une fois côté safe`)
	end
	-- Un tour de plus : personne n'est renvoyé une 2e fois (« The street is closed at night. »).
	advance(2)
	local closed = 0
	for _, p in { ada, bob, cara, dan, eve, finn } do
		if notified(p, "The street is closed at night.") then
			closed += 1
		end
	end
	check(closed == 0, `N4d aucun second renvoi (lu {closed})`)
	check(strikes(ada) + strikes(bob) + strikes(dan) + strikes(eve) + strikes(finn) == 0 and detections() == 0, `N4e toujours aucune détection (journal {detections()})`)
	-- CancelReveal sans ouverture : rien, false.
	check(realCancel(cara, "banc") == false, "N4f CancelReveal sans ouverture en cours : false")
else
	section(`N2 Personne n'est téléporté ({S})`)
	for _, p in { ada, bob, dan, eve, finn } do
		check(horizontal(rootOf(p).Position, before[p]) < 1, `N2a {p.Name} n'a pas bougé ({rootOf(p).Position})`)
		check(cancelled[p] == nil, `N2b {p.Name} : aucune ouverture annulée`)
		check(not notified(p, "Night has fallen: back to your shop!"), `N2c {p.Name} : pas le message de téléportation`)
	end
	local corridorText = if GUARDS then "Night guards are out: get back to the safe zone!" else "Night has fallen: get back to the safe zone!"
	check(notified(ada, corridorText), `N2d Ada : « {corridorText} »`)
	check(Carry.IsCarrying(dan) == true, "N2e Dan porte toujours son objet (rien ne change)")
	check(ada:GetAttribute("NightPass") == true, "N2f Ada garde le passage de nuit")
	check(eveHumanoid.Sit == true and seatWeld.Parent == seat, "N2g Eve toujours assise")
end

summary(`scénario nuitmaison {S}`)

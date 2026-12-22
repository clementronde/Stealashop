--!nocheck
-- Banc rarete2212, partie « prise » (Cantin 22/12 : « c'est la personne qui le ramène en dernier qui obtient l'index rareté et qui
-- débloque la vitesse ») : le chemin entier, de la caisse à la zone safe. Vrais StoreHeistService, CarryService, UnboxService,
-- IndexService, StatsService, GuardService, BatService et vrais remotes, faux Roblox d'a202 comme coteobjet. Magasin de zone 1 :
-- une prime vaut 150.
SOURCES["stub/DisplayService"] = [==[
return setmetatable({ Priority = 1, Init = function() end, Start = function() end, HasInventoryRoom = function() return true end }, { __index = function() return function() return nil end end })
]==]
SOURCES["stub/PlotService"] = [==[
return setmetatable({ Priority = 1, Init = function() end, Start = function() end, OnPlotAssigned = function() end, OnPlotReleased = function() end }, { __index = function() return function() return nil end end })
]==]
SOURCES["stub/PvPService"] = [==[
local S = { ended = {} }
function S.OnTheftEnded(fn) table.insert(S.ended, fn) end
return S
]==]
for _, name in { "DisplayService", "PlotService", "PvPService" } do
	moduleScript(SERVICES, name, "stub/" .. name)
end
for _, name in { "UnboxService", "IndexService" } do
	moduleScript(SERVICES, name, `server/Services/{name}.luau`)
end
local profileOf = newProfile
function newProfile()
	local data = profileOf()
	data.Index, data.IndexRewards, data.RarityFinds, data.Display, data.BestHeistZone = {}, {}, {}, {}, 0
	return data
end
startAll(true)
local A = player("Alice", Vector3.new(60, 3, 10))
local B = player("Bob", Vector3.new(60, 3, 6))
flush()
local STREET = Vector3.new(60, 0, 4)
local HOME = Vector3.new(-40, 3, 0)

local function count(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end
-- Nouveau cas : les deux joueurs à zéro, dans le couloir, le magasin ouvert.
local since = 0
local function start()
	for _, p in { A, B } do
		local data = PROFILES[p]
		data.Stats.Speed, data.Items, data.Index, data.RarityFinds = 0, {}, {}, {}
		moveTo(p, Vector3.new(40, 3, 10))
	end
	since = now()
	advance(1)
end
local function open(p)
	if STORE_A:GetAttribute("HeistOpen") ~= true then
		reopen(p, STORE_A)
	end
end
local shelf = 0
local function steal(p)
	open(p)
	shelf += 1
	check(openAndCarry(p, STORE_A, shelf) ~= nil and Carry.IsCarrying(p), `{p.Name} vole un objet du magasin (rayon {shelf})`)
	return Carry.GetPayload(p)
end
local function lets(p)
	moveTo(p, STREET + Vector3.new(0, 3, 0))
	flush()
	local drop = Carry.Drop(p, STREET)
	flush()
	moveTo(p, Vector3.new(40, 3, 10))
	check(drop ~= nil and not Carry.IsCarrying(p), `{p.Name} le lâche dans le couloir`)
	return drop
end
local function pickUp(p, dropId)
	local _, position = Carry.GetDrop(dropId)
	moveTo(p, position + Vector3.new(0, 3, 2), Vector3.new(0, 0, -1))
	flush()
	fireAs(p, "GrabDropped", dropId, "Begin")
	advance(BatCfg.DroppedGrabTime + 0.05)
	fireAs(p, "GrabDropped", dropId, "End")
	flush()
	check(Carry.IsCarrying(p), `{p.Name} le ramasse`)
end
local function home(p)
	moveTo(p, HOME)
	advance(1)
	flush()
	check(not Carry.IsCarrying(p) and count(PROFILES[p].Items) == 1, `{p.Name} le range`)
end
-- `paid` a eu 150 et le couple, une fois ; l'autre rien, même rentré chez lui. nil : personne.
local function verdict(paid, what)
	for _, p in { A, B } do
		if not Carry.IsCarrying(p) then
			moveTo(p, HOME)
		end
	end
	advance(1)
	for _, p in { A, B } do
		local data, want = PROFILES[p], if p == paid then 1 else 0
		local messages = #notifiesSince("NEW RARITY!", since, p)
		check(data.Stats.Speed == 150 * want and count(data.RarityFinds) == want and messages == want,
			`{what} : {p.Name} {if want == 1 then "+150, un couple, un message" else "rien"} (vu +{data.Stats.Speed}, {count(data.RarityFinds)} couple(s), {messages} message(s))`)
	end
end

section("1 Alice vole et range")
start()
steal(A)
home(A)
verdict(A, "sans relais")

section("2 Alice prend, Bob ramasse et range")
start()
local stolen = steal(A)
pickUp(B, lets(A))
check(Carry.GetPayload(B) == stolen, "le même objet")
home(B)
verdict(B, "ramassé par Bob")

section("3 Alice prend, Bob le porte, Alice le reprend et range")
start()
steal(A)
pickUp(B, lets(A))
pickUp(A, lets(B))
home(A)
verdict(A, "repris par Alice")

section("4 dénonciation (CarryService.Transfer) : Bob range")
start()
steal(A)
check(Carry.Transfer(A, B, "Recovered") and Carry.IsCarrying(B), "l'objet passe à Bob")
home(B)
verdict(B, "dénoncé")

section("5 revenu sur le rayon, pris par Bob")
start()
stolen = steal(A)
Carry.Fail(A, "Died") -- l'objet revole vers son rayon
advance(4)
open(B)
check(takeItem(B, STORE_A, shelf), "Bob le prend sur le rayon (GrabItem)")
home(B)
verdict(B, "repris au rayon")

section("6 pluie d'objets")
start()
local ItemRain = sharedModule("Config/ItemRain")
local dropId = Carry.PlaceItemDrop({ Kind = "NPCItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", Zone = 1, StoreId = ItemRain.StoreId, SlotId = ItemRain.SlotId, Luck = 1 }, STREET, 60)
pickUp(B, dropId)
home(B)
verdict(nil, "pluie")

section("7 rayons d'événement : camion, tour ; tour retirée pendant le portage")
for _, case in { { "Truck_1", false }, { "Tour", false }, { "Tour_2", true } } do
	start()
	local id, removed = case[1], case[2]
	local model = Heist.AddEventShelf({ Id = id, Zone = 1, Spots = { { CFrame = CFrame.new(40, 0.5, 44), Rarity = "Common" } }, Lifetime = 600 })
	moveTo(B, Vector3.new(40, 3, 47), Vector3.new(0, 0, -1))
	flush()
	fireOpen(B, id .. "/01")
	local item = waitFor(function()
		for _, m in model:FindFirstChild("ShelfBoxes"):GetChildren() do
			if hasTag(m, "ShelfItem") and m:GetAttribute("Landed") ~= false then
				return m
			end
		end
		return nil
	end, 20)
	advance(1)
	fireAs(B, "GrabItem", id .. "/01", "Begin")
	advance(grabTimeOf(item) + 0.05)
	fireAs(B, "GrabItem", id .. "/01", "End")
	flush()
	check(Carry.IsCarrying(B), `Bob prend l'objet de {id}`)
	if removed then
		Heist.RemoveEventShelf(id)
	end
	home(B)
	verdict(nil, id)
	Heist.RemoveEventShelf(id)
end

section("8 objet volé dans la boutique d'un joueur")
start()
check(Carry.StartCarry(B, { Kind = "PlayerItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", ItemUid = "uid", Income = 1, VictimUserId = A.UserId, SlotIndex = 1 }), "Bob porte un objet d'Alice")
moveTo(B, HOME)
advance(1)
check(Carry.IsCarrying(B) and count(PROFILES[B].Items) == 0, "UnboxService n'y touche pas")
Carry.Consume(B)
for _, fn in serverModule("PvPService").ended do -- dépôt réussi, comme PvPService
	fn(B, A, "Z1_ChocolatDeDubai", "Stolen", "Deposited")
end
check(PROFILES[B].Index.Z1_ChocolatDeDubai ~= nil, "l'objet entre dans son Index")
verdict(nil, "volé à un joueur")

summary("banc rarete2212 prise")

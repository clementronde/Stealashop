--!nocheck
-- Banc correctifsvol, partie « capture » (B2) : voir run.sh. Vrais UnboxService, CarryService et Guard/CatchPickUp (le
-- vigile est un faux GuardInfo) sur le faux Roblox du banc a53. Le vigile reprend l'objet (3e capture, ou capture dans le
-- magasin) : il reste porté 2,2 s au plus, le joueur est projeté et atterrit en zone safe avant la fin.
local ON = CV_PASS == "on"
SOURCES["stub/CarryService"] = SOURCES["server/Services/CarryService.luau"] -- le vrai, à la place du bouchon
moduleScript(folder(SERVICES, "Guard"), "CatchPickUp", "server/Services/Guard/CatchPickUp.luau")
advance(1000)
startServer()
local Features = sharedModule("Config/Features")
local Carry = serverModule("CarryService")
local PickUp = requireModule(SERVICES:FindFirstChild("Guard"):FindFirstChild("CatchPickUp"), "server")
local ITEM = "Z1_ChocolatDeDubai"
local ENDS = {}
Carry.OnCarryEnded(function(p, payload, result, reason)
	table.insert(ENDS, { player = p, payload = payload, result = result, reason = reason })
end)

section("0. Réglages (" .. CV_PASS .. ")")
if ON then
	check(Features.HeistFixes2212 == true and Features.HeistFixes2212Dev == true, "0a HeistFixes2212 et …Dev allumés")
else
	check(not Features.HeistFixes2212 and not Features.HeistFixes2212Dev, "0a HeistFixes2212 et …Dev coupés (ou absents)")
end
check(PickUp.Attribute == "CatchPickUp", "0b nom de l'attribut lu par UnboxService")

local function fresh()
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	return data
end
local serial = 0
local function lift(p)
	serial += 1
	moveTo(p, CORRIDOR)
	advance(0.3)
	local payload = { Kind = "NPCItem", ItemId = ITEM, Rarity = "Common", Zone = 1, StoreId = "STORE_Z1_Superette", SlotId = "STORE_Z1_Superette/" .. serial, Weight = 10, Luck = 1 }
	assert(Carry.StartCarry(p, payload), "portage refusé")
	advance(0.3)
	return payload
end
local guardModel = make("Model", { Name = "Guard" }, Workspace)
local guardRoot = make("Part", { Name = "HumanoidRootPart", Anchored = true, Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(1003, 3, 0) }, guardModel)
local GUARD = { model = guardModel, root = guardRoot, play = function() return nil end, extend = function() end }
local function home(p)
	moveTo(p, refsOfShop(shopOf(p)).center)
end
local function secured(p)
	return #remotes("ItemSecured", function(e)
		return e.to == p
	end)
end
local ana = join("Ana", fresh(), 801)
local bob = join("Bob", fresh(), 802)
advance(1.5)

for _, case in { "sans coup", "avec le coup", "renvoi de nuit à 2,0 s" } do
	section("1. Objet repris par le vigile, joueuse projetée en zone safe : " .. case)
	local keys, before = itemKeys(ana), secured(ana)
	local heists = dataOf(ana).Lifetime.Heists
	local payload = lift(ana)
	check(PickUp.Wants(ana, true, Carry) == true, "1a l'objet passe par la main du vigile (CatchPickUp.Wants)")
	PickUp.Begin(ana, GUARD, Carry)
	if case == "avec le coup" then
		advance(0.2)
		PickUp.Impact(ana)
	end
	advance(if case == "renvoi de nuit à 2,0 s" then 1.7 else 0.3)
	home(ana)
	advance(0.4) -- un pas de stowArrivals au moins (0,25 s), capture pas finie
	local ended = ENDS[#ENDS]
	if ON then
		check(#giftsSince(ana, keys) == 0 and dataOf(ana).Lifetime.Heists == heists, "1b rien de rangé, aucun braquage compté")
		check(secured(ana) == before, "1c aucun écran d'arrivée réussie (ItemSecured)")
		advance(2.2)
		ended = ENDS[#ENDS]
		check(not Carry.IsCarrying(ana) and ended ~= nil and ended.payload == payload and ended.result == "Failed" and ended.reason == "Caught", "1d à la fin l'objet repart au rayon (Failed, Caught)")
		check(#giftsSince(ana, keys) == 0 and secured(ana) == before, "1e toujours rien chez la joueuse")
	else
		check(#giftsSince(ana, keys) == 1 and secured(ana) == before + 1, "1b coupé : rangé chez elle, comme avant (le défaut)")
		advance(2.2)
	end
	check(ana:GetAttribute("CatchPickUp") == nil, "1f attribut retiré à la fin")
end

section("2. Les autres arrivées ne changent pas")
local keysA, keysB = itemKeys(ana), itemKeys(bob)
lift(ana)
lift(bob)
PickUp.Begin(ana, GUARD, Carry)
home(ana)
home(bob)
advance(0.6)
check(#giftsSince(bob, keysB) == 1, "2a Bob, pas attrapé, range son objet pendant la capture d'Ana")
advance(2.5)
keysA = itemKeys(ana)
lift(ana)
home(ana)
advance(0.6)
check(#giftsSince(ana, keysA) == 1, "2b Ana range normalement son objet suivant")
summary("banc correctifsvol capture " .. CV_PASS)

--!nocheck
-- Banc mesures2412, partie verrou : vrais SkillTreeService, PvPService, WindowService, CarryService, DisplayService, TelemetryService,
-- Telemetry/Quit et Telemetry/Friction (faux Roblox d'a32). Attentes en littéraux.
local FEATURES = "shared/Config/Features.luau"
local function regle(name, value) -- le même jeu dans toutes les passes : ce n'est pas l'objet du banc
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
regle("ShopLock", true)
for _, nom in { "ItemsV3", "ItemsV3Dev", "ItemsPrehistoGreece", "ItemsPrehistoGreeceDev" } do regle(nom, false) end
local STUBS = {
	GuardService = [[ return { IsChased = function() return false end, IsStunned = function() return false end, OnCatch = function() return function() end end, IsInSafeZone = function() return true end } ]],
	ShopService = [[ return { OnPurchase = function() return function() end end } ]],
}
for nom, source in STUBS do
	SOURCES["stub/mesures/" .. nom] = source
	moduleScript(SERVICES, nom, "stub/mesures/" .. nom)
end
SOURCES["stub/NightCycleService"] = [[
return { Priority = 115, IsShielded = function(player) return SHIELDED[player] == true end, GetPhase = function() return "Day" end, OnPhaseChanged = function() return function() end end }
]]
brancheMesures()
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")
completeCorps()
startServer()
local ada, bob = join("Ada", victimProfile()), join("Bob", newProfile())
advance(1.2)
local shop = shopOf(ada)
local dataOfAda = DataService.Get(ada)
local S = refsOfShop(shop)

section("porte d'une boutique verrouillée")
moveTo(ada, S.outside)
advance(0.5)
fireAs(ada, "LockShop")
flush()
check(type(shop:GetAttribute("LockedUntil")) == "number", "boutique verrouillée")
local depuis = #ENVOIS
local casse = breakDoor(bob, shop, 12)
check(not casse and #notifies(bob, "This shop is locked!") >= 1, "12 coups refusés, le message du jeu part toujours")
attendu("Blocked", bob, depuis, "Blocked (Reason - ShopLocked, Zone - 0, Cohort - Back) = 1", "12 coups refusés : un seul envoi")
attendu("Blocked", ada, depuis, "", "rien chez la propriétaire")
advance(35)

section("vol subi")
depuis = #ENVOIS
check(breakDoor(bob, shop, 300), "porte cassée une fois le verrou fini")
advance(0.5)
local place = nil -- le présentoir occupé dépend de l'ordre de pose, qui n'est pas le même au DEV
for cle in dataOfAda.Display do place = tonumber(cle) end
standBy(bob, shop, place)
local index = shop:GetAttribute("PlotIndex")
fireAs(bob, "StealItem", index, place, "Begin")
advance(sharedModule("Config/PvP").StealGrabTime + 0.1)
fireAs(bob, "StealItem", index, place, "End")
flush()
check(CarryService.IsCarrying(bob), "Bob prend un objet")
runHome(bob, shop)
check(#envois("PvPTheftSuccess", bob, depuis) == 1, "vol réussi (PvPTheftSuccess, la mesure d'avant)")
leave(ada)
flush()
attendu("LeaveSpot", ada, depuis, "LeaveSpot (Zone - 0, Blocked - None, Cohort - Back) = 1", "partie après un vol subi")
check(not logHas("Friction :", "WARN"), "aucune erreur dans le relevé")
depose()
summary("verrou")

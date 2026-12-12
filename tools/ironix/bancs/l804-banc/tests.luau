--!nocheck
-- Banc l804 (12/12, L-804) : offre VIP (Features.VIPPass). Vrais MonetizationService, DataService, DisplayService,
-- Config/Titles, Config/Monetization et VipChatTagController sur le faux Roblox d'a53 ; faux SkillTreeService et
-- PlayerTitleService (appels notés). Passe L804_PASS (run.sh) : « on » ou « off », gamepass VIP à l'Id de banc 9100.
-- Revue pr-test-analyzer : chaque section dit quelle régression elle attrape.
local PASS = L804_PASS
local ON = PASS == "on"
local CALLS = { republish = {}, equip = {} }
SOURCES["fake/SkillTreeService"] = [[
local SkillTreeService = {}
function SkillTreeService.GetLockBonus(_player)
	return 0
end
return SkillTreeService
]]
SOURCES["fake/PlayerTitleService"] = [[
local PlayerTitleService = {}
function PlayerTitleService.Republish(player)
	table.insert(L804_CALLS.republish, player)
end
function PlayerTitleService.Equip(player, id)
	table.insert(L804_CALLS.equip, { player = player, id = id })
	player:SetAttribute("PlayerTitle", id)
	return true
end
return PlayerTitleService
]]
L804_CALLS = CALLS
moduleScript(SERVICES, "SkillTreeService", "fake/SkillTreeService")
moduleScript(SERVICES, "PlayerTitleService", "fake/PlayerTitleService")
moduleScript(CONTROLLERS, "VipChatTagController", "client/Controllers/VipChatTagController.luau")
advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local ST = serverModule("SkillTreeService")
local Mon = sharedModule("Config/Monetization")
local Titles = sharedModule("Config/Titles")

local function near(a, b)
	return type(a) == "number" and math.abs(a - b) < 1e-9
end
local function count(list, player)
	local n = 0
	for _, entry in list do
		if entry == player or (type(entry) == "table" and entry.player == player) then
			n += 1
		end
	end
	return n
end
local function same(a, b)
	if #a ~= #b then
		return false
	end
	for i = 1, #a do
		if a[i] ~= b[i] then
			return false
		end
	end
	return true
end

---------------------------------------------------------------- 0. carte et réglages
-- Régressions attrapées : carte VIP vendue coupée ; effet qui parle encore d'aura ; prix changé ; interrupteur pas suivi.
section(`0 carte VIP (passe {PASS})`)
do
	local vip = Mon.PassByKey.VIP
	check(vip.Price == 249 and vip.Id == 9100, `prix 249 inchangé, Id de banc ({vip.Price}, {vip.Id})`)
	check(vip.Ready == ON, `Ready = {tostring(vip.Ready)} (attendu {tostring(ON)})`)
	check(string.find(vip.Effect, "aura", 1, true) == nil and string.find(vip.Effect, "VIP title", 1, true) ~= nil and string.find(vip.Effect, "+10% income", 1, true) ~= nil, `effet sans aura : « {vip.Effect} »`)
	check(Mon.VIP.Live == ON and near(Mon.VIP.IncomeBonus, 0.1) and vip.CurtainBonus == 10, "Monetization.VIP : Live, +10 %, +10 s")
end

---------------------------------------------------------------- 1. titres (Config/Titles)
-- Régressions attrapées : titre VIP absent ou présent coupé ; titre VIP donné sans le gamepass ; ordre des autres changé.
section("1 Config/Titles")
do
	local base = { UserId = 1, Rank = 0, Role = "", Studio = false }
	local withVip = { UserId = 1, Rank = 0, Role = "", Studio = false, VIP = true }
	check(same(Titles.Owned(base), {}), "sans VIP : aucun titre")
	check(Titles.List[1].Id == "Owner" and Titles.List[2].Id == "OG" and Titles.List[3].Id == "Tester", "Owner, OG, Tester d'abord, comme avant")
	if ON then
		check(Titles.ById.VIP ~= nil and Titles.ById.VIP.Label == "VIP" and #Titles.List == 4, "titre VIP dans la liste (4e)")
		check(same(Titles.Owned(withVip), { "VIP" }), "porteur du gamepass : VIP")
		check(Titles.Sanitize("VIP") == "VIP" and Titles.CanEquip({ "VIP" }, "VIP") and not Titles.CanEquip({}, "VIP"), "VIP choisi seulement s'il est possédé")
	else
		check(Titles.ById.VIP == nil and #Titles.List == 3 and same(Titles.Owned(withVip), {}), "coupé : aucun titre VIP, comme avant")
	end
end

---------------------------------------------------------------- 2. revenus et verrou
-- Régressions attrapées : bonus VIP multiplié au lieu d'additionné à Premium ; VIP qui compte coupé ou sans le gamepass ;
-- ×2 Cash qui ne s'applique plus par-dessus ; +10 s de verrou absents, donnés sans VIP ou coupé.
section("2 revenus et verrou")
MARKET.owns[81] = { [9100] = true }
MARKET.owns[83] = { [9100] = true, [Mon.PassByKey.DoubleCash.Id] = true }
local vic = join("Vic", newProfile8(), 81)
local nov = join("Nov", newProfile8(), 82)
local duo = join("Duo", newProfile8(), 83)
local pre = join("Pre", newProfile8(), 84)
MARKET.owns[84] = { [9100] = true }
advance(3)
check(MS.HasPass(vic, "VIP") and not MS.HasPass(nov, "VIP"), "gamepass VIP lu chez Roblox")
check(near(MS.GetIncomeMultiplier(vic), if ON then 1.1 else 1), `Vic (VIP) : ×{MS.GetIncomeMultiplier(vic)}`)
check(near(MS.GetIncomeMultiplier(nov), 1), "Nov (sans VIP) : ×1")
check(near(MS.GetIncomeMultiplier(duo), if ON then 2.2 else 2), `Duo (VIP + ×2 Cash) : ×{MS.GetIncomeMultiplier(duo)}`)
pre.MembershipType = Enum.MembershipType.Premium
check(near(MS.GetIncomeMultiplier(pre), if ON then 1.2 else 1.1), `Pre (VIP + Premium) : +10 % et +10 % additionnés (×{MS.GetIncomeMultiplier(pre)})`)
check(ST.GetLockBonus(vic) == (if ON then 10 else 0) and ST.GetLockBonus(nov) == 0, `verrou : Vic +{ST.GetLockBonus(vic)} s, Nov +{ST.GetLockBonus(nov)} s`)

---------------------------------------------------------------- 3. titre à l'achat
-- Régressions attrapées : titre pas remis à l'achat (le joueur doit rejoindre) ; titre VIP qui écrase un titre choisi ;
-- titre mis coupé.
section("3 titre à l'achat")
do
	local ada = join("Ada", newProfile8(), 85)
	local bo = join("Bo", newProfile8(), 86)
	advance(2)
	bo:SetAttribute("PlayerTitle", "OG")
	local r0 = count(CALLS.republish, ada)
	Workspace:SetAttribute("MonetizationTest", "Ada VIP")
	flush()
	advance(1)
	Workspace:SetAttribute("MonetizationTest", "Bo VIP")
	flush()
	advance(1)
	check(MS.HasPass(ada, "VIP") and ada:GetAttribute("PassVIP") == true, "achat (crochet de Studio) : gamepass VIP noté")
	if ON then
		check(count(CALLS.republish, ada) > r0, "titres republiés à l'achat")
		check(count(CALLS.equip, ada) == 1 and ada:GetAttribute("PlayerTitle") == "VIP", "Ada (aucun titre) : VIP mis tout de suite")
		check(count(CALLS.equip, bo) == 0 and bo:GetAttribute("PlayerTitle") == "OG", "Bo (OG choisi) : son titre gardé")
		check(count(CALLS.republish, vic) >= 1, "Vic : titres republiés à la réponse de Roblox")
	else
		check(#CALLS.equip == 0 and #CALLS.republish == 0, "coupé : aucun titre touché")
	end
end

---------------------------------------------------------------- 4. tag du chat
-- Régressions attrapées : tag absent, mis à un joueur sans VIP, ou mis coupé ; préfixe d'origine (nom) perdu.
section("4 tag [VIP] du chat")
do
	local Tag = clientModule("VipChatTagController")
	local text = Tag.PrefixFor(vic, "Vic:")
	if ON then
		check(text ~= nil and string.find(text, "[VIP]", 1, true) ~= nil and string.find(text, "Vic:", 1, true) ~= nil and string.find(text, Mon.VIP.ChatTagColor, 1, true) ~= nil, `Vic : « {tostring(text)} »`)
	else
		check(text == nil, "coupé : aucun tag")
	end
	check(Tag.PrefixFor(nov, "Nov:") == nil, "Nov (sans VIP) : aucun tag")
	check(Tag.PrefixFor(nil, "Sys:") == nil, "message sans joueur : aucun tag")
end

summary(`scénario l804 {PASS}`)

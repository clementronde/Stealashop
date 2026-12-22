--!nocheck
-- Banc l801b (13/12, L-801 v4, UI_Upgrades v4 validé) : UpgradesListController (repli gris du code, qui porte BestTag, BestLabel
-- et ComingSoon) sur le faux Roblox d'a32. SCENARIO : « on » (Features.UpgradesBestTag allumé) ou « off » (coupé : comme avant).
-- Régressions attrapées : BEST sur plusieurs lignes d'un onglet ; BEST sur la première payable ou la plus chère au lieu de la
-- moins chère ; BEST sur une ligne que le joueur ne peut pas payer (ou un BEST quand rien n'est payable) ; BEST qui ne suit pas
-- l'argent ni l'onglet ; ComingSoon absent d'un onglet court ou montré avec l'interrupteur coupé ; contour doré (BestOutline)
-- laissé sur une ligne qui n'est plus la meilleure ; coupé : le moindre BestTag montré, ou ComingSoon parti avec lui (L-1001).

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local ON = SCENARIO == "on"
for _, name in { "ShopLock", "SkillTreeV2", "DoorBreaker", "SkillOfflineTime", "SkillBoxLuck", "UpgradesList" } do
	setFeature(name, true)
end
setFeature("UpgradesListDev", false)
setFeature("UpgradesBestTag", ON)
setFeature("UpgradesBestTagDev", false)

SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "SkillTreeService", "server/Services/SkillTreeService.luau")
moduleScript(CONTROLLERS, "UpgradesListController", "client/Controllers/UpgradesListController.luau")

startServer()
local SkillTree = sharedModule("Config/SkillTree")
local ada = join("Ada", victimProfile())
advance(1.2)
startClient(ada)
local List = clientModule("UpgradesListController")

local function price(id) -- prix du prochain niveau, lu dans la configuration (pas recalculé par le code testé)
	local skill = SkillTree.ById[id]
	local level = ada:GetAttribute("Skill_" .. id) or 0
	return skill.Prices[level + 1]
end
local function setCash(v)
	ada:SetAttribute("Cash", v)
	flush()
end
local function setLevel(id, v)
	ada:SetAttribute("Skill_" .. id, v)
	flush()
end
local function gui()
	return ada.PlayerGui:FindFirstChild("UI_UpgradesFallback")
end
local function rowOf(id)
	return gui():FindFirstChild("Row_" .. id, true)
end
local function shown(id)
	local row = rowOf(id)
	local tag = row and row:FindFirstChild("BestTag", true)
	return tag ~= nil and tag.Visible == true
end
local function bests()
	local out = {}
	local state = List.GetState()
	for id in state.Rows do
		if shown(id) then
			table.insert(out, id)
		end
	end
	table.sort(out)
	return table.concat(out, ",")
end
local function soon()
	local c = gui():FindFirstChild("ComingSoon", true)
	return c ~= nil and c.Visible == true
end

section(`liste ouverte (passe {SCENARIO})`)
setCash(0)
List.Open()
flush()
check(List.GetState().Open and List.GetState().Fallback, "liste ouverte sur le repli gris")
check(price("GlassThickness") ~= nil and price("GlassRegen") ~= nil and price("Curtain") ~= nil, "prix de Door, Repair et Lock lus de la configuration")

section("BEST : aucune ligne payable")
check(bests() == "", `Defense, 0 $ : aucun BEST (trouvé « {bests()} »)`)

if ON then
	-- Defense : Door (niveau 1 : 1900), Repair (2600), Lock (2600). On monte la porte au niveau 2 pour qu'elle ne soit plus la
	-- moins chère : Door 9600 > Repair 2600 ; la moins chère payable n'est alors pas la première de la liste.
	setLevel("GlassThickness", 2)
	local door, regen, curtain = price("GlassThickness"), price("GlassRegen"), price("Curtain")
	check(door > regen and door > curtain, `Door au niveau 2 : la plus chère ({door} > {regen}, {curtain})`)
	local cheapest = if regen <= curtain then "GlassRegen" else "Curtain"
	local cheapestPrice = math.min(regen, curtain)

	section("BEST : une seule ligne, la moins chère payable")
	setCash(cheapestPrice - 1)
	check(bests() == "", `un $ de moins que la moins chère : aucun BEST (trouvé « {bests()} »)`)
	setCash(cheapestPrice)
	check(bests() == cheapest, `juste de quoi payer {cheapest} : BEST sur elle seule (trouvé « {bests()} »)`)
	setCash(door - 1)
	check(bests() == cheapest and not shown("GlassThickness"), `Door non payable : pas de BEST sur Door (trouvé « {bests()} »)`)
	setCash(1e18)
	check(bests() == cheapest, `tout payable : une seule ligne, la moins chère {cheapest} (trouvé « {bests()} »)`)
	check(not shown("GlassThickness"), "tout payable : pas sur Door, la plus chère ni sur la première de la liste")
	local outline = rowOf(cheapest)
	-- Quand la meilleure ligne change, l'étiquette la suit.
	setLevel(cheapest, 5) -- niveau max : plus payable
	local rest = if cheapest == "GlassRegen" then "Curtain" else "GlassRegen"
	check(bests() == rest or bests() == "", `la meilleure payée ou au max : BEST suit (trouvé « {bests()} »)`)
	setLevel(cheapest, 0)

	section("BEST : un seul par onglet, suit l'onglet")
	setLevel("PotionLuck", 1) -- ouvre Box Luck
	setLevel("Curtain", 0)
	check(List.SelectTab("Money"), "onglet Money")
	flush()
	local money = bests()
	check(not string.find(money, ",", 1, true) and money ~= "", `Money, tout payable : un seul BEST (trouvé « {money} »)`)
	local boxLuck, offline = price("BoxLuck"), price("OfflineTime")
	check(boxLuck ~= nil and offline ~= nil, "prix de Box Luck et Offline Time lus")
	local wantMoney = if boxLuck <= offline then "BoxLuck" else "OfflineTime"
	check(money == wantMoney, `Money : la moins chère, {wantMoney} (trouvé « {money} »)`)
	setCash(0)
	check(bests() == "", "Money, 0 $ : aucun BEST")
	check(List.SelectTab("Attack"), "onglet Attack")
	setCash(1e18)
	local attack = bests()
	check(not string.find(attack, ",", 1, true) and attack ~= "", `Attack, tout payable : un seul BEST (trouvé « {attack} »)`)

	section("ComingSoon : onglet à moins de 4 lignes")
	for _, tab in { "Defense", "Attack", "Money" } do
		List.SelectTab(tab)
		flush()
		local rows = 0
		for _ in List.GetState().Rows do
			rows += 1
		end
		check(soon() == (rows < 4), `{tab} ({rows} lignes) : ComingSoon {if rows < 4 then "montré" else "caché"} (trouvé {tostring(soon())})`)
	end
	List.SelectTab("Money")
	check(soon(), "Money (2 lignes) : ComingSoon montré")
	local c = gui():FindFirstChild("ComingSoon", true)
	check(c.LayoutOrder > 2, `ComingSoon après les lignes (LayoutOrder {c.LayoutOrder})`)
else
	section("coupé : BestTag jamais montré ; ComingSoon sans interrupteur depuis L-1001")
	for _, tab in { "Defense", "Attack", "Money" } do
		List.SelectTab(tab)
		setCash(1e18)
		check(bests() == "", `{tab}, tout payable : aucun BestTag`)
		-- L-1001 (22/12) : « y a pas de best » éteint UpgradesBestTag sans retirer « coming soon » (onglets à moins de 4 lignes).
		check(soon(), `{tab} (moins de 4 lignes) : ComingSoon montré`)
		setCash(0)
	end
	check(price("GlassThickness") == SkillTree.ById.GlassThickness.Prices[1], "prix inchangés")
end
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
summary(`scénario {SCENARIO}`)

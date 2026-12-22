--!nocheck
-- Banc l801 (12/12, L-801, UPG-001 : améliorations en liste). SCENARIO (posé par run.sh) : « on » (Features.UpgradesList
-- allumé) ou « off » (coupé). Voir run.sh.
-- Régressions attrapées : Lock encore à 2 niveaux ou encore fermé par la renaissance ; niveaux 3 et 4 sans prix ; Offline
-- Time à 2 niveaux ou plafond hors ligne qui ne suit pas ; prix adoucis faux, ou table de Config/Economy changée ; coupé,
-- un seul de ces changements (le module doit être celui d'avant) ; liste vide, mauvais onglet, ligne fermée achetable,
-- BuyButton qui n'achète pas ; contrôleur actif coupé.

local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local ON = SCENARIO ~= "off"
-- 22/12 : Clément, précisé par Cantin (14/12) : « chaque amélioration du Lock donne plus 5 secondes » (Features.LockPlusFive,
-- partout depuis l'alignement du 17/12) : 35, 40, 45, 50 s. La passe « onavant » garde les 60 à 150 s de L-801, LockPlusFive coupé.
local PLUS5 = SCENARIO == "on"
local LOCK_SECONDS = if PLUS5 then { 35, 40, 45, 50 } else { 60, 90, 120, 150 }
local LAST = LOCK_SECONDS[4]
for _, name in { "ShopLock", "SkillTreeV2", "DoorBreaker", "SkillOfflineTime", "SkillBoxLuck" } do
	setFeature(name, true)
end
setFeature("UpgradesList", ON)
setFeature("UpgradesListDev", false)
setFeature("LockPlusFive", PLUS5)
setFeature("LockPlusFiveDev", false)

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
local Offline = sharedModule("Config/Offline")
local Economy = sharedModule("Config/Economy")
local ById = SkillTree.ById
local eco = Economy.Override
-- Prix d'avant : la table active de Config/Economy, sinon ceux écrits dans Config/SkillTree (table 1).
local BEFORE = if eco
	then eco.SkillPrices
	else {
		GlassThickness = { 1_900, 9_600, 88_000, 630_000, 6_000_000 },
		GlassRegen = { 2_600, 15_000, 100_000, 630_000, 5_000_000 },
		BoxLuck = { 6_000, 50_000, 450_000, 4_000_000, 35_000_000 },
		Curtain = { 2_600, 27_000 },
		OfflineTime1 = { 250_000 },
		OfflineTime2 = { 2_500_000 },
	}
local function round2(v)
	local scale = 10 ^ (math.floor(math.log10(v)) - 1)
	return math.floor(v / scale + 0.5) * scale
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
local function list(t)
	local out = {}
	for i = 1, #t do
		out[i] = tostring(t[i])
	end
	return table.concat(out, ", ")
end

section(`configuration (passe {SCENARIO})`)
local curtain, door, offline = ById.Curtain, ById.GlassThickness, ById.OfflineTime
check(curtain ~= nil and door ~= nil and offline ~= nil and ById.DoorBreaker ~= nil, "nœuds Curtain, GlassThickness, OfflineTime et DoorBreaker présents")
if ON then
	check(SkillTree.UpgradesList == true, "SkillTree.UpgradesList = true")
	local cats = {}
	for _, skill in SkillTree.List do
		if skill.Category then
			cats[skill.Id] = skill.Category
		end
	end
	check(cats.GlassThickness == "Defense" and cats.GlassRegen == "Defense" and cats.Curtain == "Defense" and cats.DoorBreaker == "Attack" and cats.BoxLuck == "Money" and cats.OfflineTime == "Money", "Category : Defense (porte, réparation, Lock), Attack (Door Breaker), Money (Box Luck, Offline Time)")
	check(cats.Traps == nil and cats.FittingRoom == nil, "Traps et Fitting Room hors de la liste")
	check(curtain.MaxLevel == 4 and same(curtain.Effects, LOCK_SECONDS) and curtain.Labels[0] == "30s" and curtain.Labels[4] == `{LAST}s`, `Lock : 4 niveaux, {LOCK_SECONDS[1]} à {LAST} s (trouvé {curtain.MaxLevel} : {list(curtain.Effects)})`)
	check(curtain.RequiresRebirth == nil and curtain.Coded == 4, "Lock sans renaissance, 4 niveaux achetables")
	check(SkillTree.NeedsRebirth(curtain, 0, nil) == nil, "Lock ouvert renaissance coupée")
	local wantCurtain = { BEFORE.Curtain[1], BEFORE.Curtain[2], BEFORE.GlassThickness[4], BEFORE.GlassThickness[5] }
	check(same(curtain.Prices, wantCurtain), `prix du Lock {list(curtain.Prices)} (attendu {list(wantCurtain)})`)
	for _, id in { "GlassThickness", "DoorBreaker", "GlassRegen", "BoxLuck" } do
		local base = BEFORE[if id == "DoorBreaker" then "GlassThickness" else id]
		local want = { base[1], round2(base[2] / 4), round2(base[3] / 2), base[4], base[5] }
		check(same(ById[id].Prices, want), `{id} : {list(ById[id].Prices)} (attendu {list(want)})`)
	end
	if eco then
		check(eco.SkillPrices.GlassThickness[2] == BEFORE.GlassThickness[2], "table de Config/Economy pas changée")
	end
	local p1, p2 = BEFORE.OfflineTime1[1], BEFORE.OfflineTime2[1]
	local mid = round2(math.sqrt(p1 * p2))
	local wantOffline = { p1, mid, p2, round2(p2 * p2 / mid) }
	check(offline.MaxLevel == 4 and same(offline.Prices, wantOffline), `Offline Time : 4 niveaux, {list(offline.Prices)} (attendu {list(wantOffline)})`)
	check(same(offline.Effects, { 0.5, 1, 1.5, 2 }) and offline.Coded == 4, "Offline Time : +30 min par niveau, codé")
	check(Offline.CapHours({ OfflineTime = 4 }) == Offline.MaxHours + 2, `plafond hors ligne au niveau 4 : {Offline.CapHours({ OfflineTime = 4 })} h (base {Offline.MaxHours} + 2)`)
	check(offline.Labels[4] == string.format("%dh max", Offline.MaxHours + 2), `étiquette du niveau 4 : « {offline.Labels[4]} »`)
else
	check(SkillTree.UpgradesList == nil, "SkillTree.UpgradesList absent")
	local cats = 0
	for _, skill in SkillTree.List do
		if skill.Category then
			cats += 1
		end
	end
	check(cats == 0, "aucune Category")
	check(curtain.MaxLevel == 2 and curtain.RequiresRebirth == 1 and same(curtain.Prices, BEFORE.Curtain), "Lock d'avant : 2 niveaux, renaissance 1, prix d'avant")
	check(same(door.Prices, BEFORE.GlassThickness) and same(ById.BoxLuck.Prices, BEFORE.BoxLuck) and same(ById.GlassRegen.Prices, BEFORE.GlassRegen), "prix d'avant")
	check(offline.MaxLevel == 2 and Offline.CapHours({ OfflineTime = 4 }) == Offline.MaxHours + 1, "Offline Time d'avant : 2 niveaux, +1 h au plus")
end

section("serveur : achat du Lock et verrou")
local ada = join("Ada", victimProfile())
advance(1.2)
DataService.Get(ada).Cash = 1e18
ada:SetAttribute("Cash", 1e18)
local shop = shopOf(ada)
local function serverNow()
	return Workspace:GetServerTimeNow()
end
fireAs(ada, "BuySkill", "GlassThickness")
advance(0.5)
for _ = 1, 4 do
	fireAs(ada, "BuySkill", "Curtain")
	advance(0.5) -- Net : 4 BuySkill par seconde au plus
end
local want = if ON then 4 else 0 -- coupé : fermé par la renaissance (attribut Rebirths absent)
check((ada:GetAttribute("Skill_Curtain") or 0) == want, `Lock au niveau {want} (trouvé {ada:GetAttribute("Skill_Curtain")})`)
moveTo(ada, refsOfShop(shop).outside) -- LockShopServerRange (audit du 15/12) : le verrou se pose devant sa porte
fireAs(ada, "LockShop")
flush()
local u = shop:GetAttribute("LockedUntil")
local left = if type(u) == "number" then u - serverNow() else 0
check(math.abs(left - (if ON then LAST else 30)) < 0.5, `verrou de {if ON then LAST else 30} s (trouvé {left})`)

section("profil acheté avec la liste : rien de perdu coupé")
local beaData = newProfile()
beaData.SkillTree = { GlassThickness = 1, Curtain = 4, OfflineTime = 3 }
local bea = join("Bea", beaData)
advance(1)
local tree = DataService.Get(bea).SkillTree
check(tree.Curtain == 4 and tree.OfflineTime == 3, `niveaux gardés dans le profil (Curtain {tree.Curtain}, OfflineTime {tree.OfflineTime})`)
check(bea:GetAttribute("Skill_Curtain") == (if ON then 4 else 2) and bea:GetAttribute("Skill_OfflineTime") == (if ON then 3 else 2), `effet borné au MaxLevel (attributs {bea:GetAttribute("Skill_Curtain")}, {bea:GetAttribute("Skill_OfflineTime")})`)
check(Offline.CapHours(tree) == Offline.MaxHours + (if ON then 1.5 else 1), `plafond hors ligne {Offline.CapHours(tree)} h`)

section("client : liste à 3 onglets")
startClient(ada)
local List = clientModule("UpgradesListController")
List.Open()
flush()
local state = List.GetState()
if ON then
	check(state.Enabled and state.Open and state.Fallback, "liste ouverte, repli gris du code (UI_Upgrades absent)")
	local gui = ada.PlayerGui:FindFirstChild("UI_UpgradesFallback")
	check(gui ~= nil and gui:FindFirstChild("Row_Curtain", true) ~= nil, "lignes clonées du Template dans le repli")
	check(state.Tab == "Defense" and state.Rows.GlassThickness ~= nil and state.Rows.GlassRegen ~= nil and state.Rows.Curtain == "Max" and state.Rows.BoxLuck == nil, `onglet Defense : porte, réparation, Lock au max (Lock : {state.Rows.Curtain})`)
	check(state.Rows.GlassThickness == "Buy", `Reinforced Door achetable (trouvé {state.Rows.GlassThickness})`)
	advance(1.5)
	local doorLevel = ada:GetAttribute("Skill_GlassThickness")
	local row = gui:FindFirstChild("Row_GlassThickness", true)
	local buy = row and row:FindFirstChild("BuyButton", true)
	if buy then
		buy.Activated:Fire()
	end
	flush()
	advance(0.3)
	check(ada:GetAttribute("Skill_GlassThickness") == doorLevel + 1, `BuyButton achète Reinforced Door (niveau {doorLevel} → {ada:GetAttribute("Skill_GlassThickness")})`)
	check(List.SelectTab("Attack") and List.GetState().Rows.DoorBreaker ~= nil, "onglet Attack : Door Breaker")
	check(List.SelectTab("Money"), "onglet Money")
	state = List.GetState()
	check(state.Rows.BoxLuck ~= nil and state.Rows.OfflineTime ~= nil and state.Rows.Curtain == nil, "onglet Money : Box Luck et Offline Time")
	check(not List.SelectTab("Potions"), "onglet inconnu refusé")
	List.Close()
	check(not List.GetState().Open, "liste fermée")
else
	check(not state.Enabled and not state.Open, "coupé : le contrôleur ne fait rien")
	check(ada.PlayerGui:FindFirstChild("UI_UpgradesFallback") == nil, "coupé : aucun repli créé")
end
check(string.find(SOURCES["client/Controllers/SkillTreeController.luau"], "SkillTree.UpgradesList == true", 1, true) ~= nil, "l'arbre ne s'ouvre plus avec la liste (SkillTreeController.open)")

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("UpgradesList", "WARN") or logHas("repli gris", "WARN"), "UpgradesListController sans erreur")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
summary(`scénario {SCENARIO}`)

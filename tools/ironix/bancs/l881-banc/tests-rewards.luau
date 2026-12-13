--!nocheck
-- Banc l881, partie récompenses (L-881 point 1). Le diagnostic de Clément (13/12) : 14 Tier_* dans PlaytimePage.List,
-- 7 bien placées puis 7 copies du Template empilées en (0, 0) sur la case 1, parce que bind passe 2 fois sur le même
-- écran. Ici le 2e passage vient d'une 2e copie du module (comme l'exécution de Luau du MCP de Studio, qui a son propre
-- cache de require) qui appelle Open() : l'écran déjà branché est rebranché. SCENARIO = "on" ou "off" (rewards.sh).

advance(1000)
startServer()
days(10)
local Features = sharedModule("Config/Features")
local ON = SCENARIO == "on"

section("interrupteur")
check((Features.RewardsUnboxTidy == true) == ON and Features.RewardsUnboxTidyDev ~= true, `RewardsUnboxTidy = {tostring(ON)}, Dev coupé dans ce banc`)

local function tiers()
	local list = {}
	for _, child in UI.list:GetChildren() do
		if string.sub(child.Name, 1, 5) == "Tier_" then
			table.insert(list, child)
		end
	end
	return list
end

section("1er branchement")
local u = join("Ecran", newProfile8(), 900)
advance(1.5)
buildUi(u)
startClient(u)
advance(1)
local before = tiers()
check(#before == 7, `7 lignes Tier_<minutes> ({#before})`)
local firstOf = {}
for _, row in before do
	firstOf[row.Name] = row
end

section("2e branchement du même écran")
local copy = moduleScript(CONTROLLERS, "RewardsControllerCopie", "client/Controllers/RewardsController.luau")
local second = requireModule(copy, "client")
second.Open()
flush()
advance(1)
local after = tiers()
local names = {}
local dup = false
for _, row in after do
	if names[row.Name] then
		dup = true
	end
	names[row.Name] = true
end
if ON then
	check(#after == 7, `allumé : toujours 7 lignes ({#after})`)
	check(not dup, "allumé : aucun nom de ligne en double")
	local same = true
	for _, row in after do
		if firstOf[row.Name] ~= row then
			same = false
		end
	end
	check(same, "allumé : chaque ligne est celle du 1er branchement (reprise, pas recopiée)")
	local r5 = UI.list:FindFirstChild("Tier_5")
	check(r5 ~= nil and r5.Visible == true and r5.LayoutOrder == 1, "allumé : Tier_5 visible, 1er rang")
	local name60 = UI.list:FindFirstChild("Tier_60") and UI.list.Tier_60:FindFirstChild("RewardName")
	check(name60 ~= nil and string.find(name60.Text, "60", 1, true) ~= nil, `allumé : texte de la case 60 gardé ({name60 and name60.Text})`)
else
	check(#after == 14 and dup, `coupé : 14 lignes, 7 en double, comme avant ({#after})`)
end
check(not logHas("[RewardsController]", "ERROR"), "aucune erreur du contrôleur")

summary("scénario l881-rewards")

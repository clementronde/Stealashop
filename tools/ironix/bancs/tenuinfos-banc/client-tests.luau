--!nocheck
-- Banc tenuinfos, partie client (Features.HeldItemInfo) : vrai HeldIncomeController sur le harnais d'a469 (a60, a190, a230).
-- MODE_TENU = "on" (HeldItemInfo = true dans le texte de Features) ou "off" (HeldItemInfo = false, hors DEV).
-- Les Tools imitent ce que HeldItemService pose : modèle HeldItem avec (ou sans) BB_Item, attributs AntiTheft / UnlockAt.
local Inv = requireModule(INV_MODULE, "client")
local Held = requireModule(HELD_MODULE, "client")
local NAME = HudCfgC.HeldIncome.Name
local ON = MODE_TENU == "on"

local others = {}
local function addPlayer(name, id)
	local player = new("Player", { Name = name, UserId = id, DisplayName = name })
	local character = new("Model", { Name = name })
	new("Part", { Name = "HumanoidRootPart", CFrame = CFrame.new(id, 3, 0) }, character)
	character.Parent = Workspace
	player.Character = character
	player.Parent = Players
	table.insert(others, player)
	return player
end
-- board : BB_Item posé par le serveur ; locked : AntiTheft ; unlockAt : heure serveur de fin (nil : pas de minuteur).
local function makeTool(uid, income, board, locked, unlockAt)
	local tool = new("Tool", { Name = "Item " .. uid })
	tool:SetAttribute("HeldItemUid", uid)
	if income ~= nil then
		tool:SetAttribute("HeldIncome", income)
	end
	new("Part", { Name = "Handle", Size = Vector3.new(0.2, 0.2, 0.2), CFrame = CFrame.new(0, 5, 0) }, tool)
	local model = new("Model", { Name = "HeldItem" }, tool)
	new("Part", { Name = "Body", Size = Vector3.new(2, 2, 2), CFrame = CFrame.new(0, 5, 0) }, model)
	if locked then
		model:SetAttribute("AntiTheft", true)
		if unlockAt then
			model:SetAttribute("UnlockAt", unlockAt)
		end
	end
	if board then
		local gui = new("BillboardGui", { Name = "BB_Item", Enabled = true }, model)
		new("TextLabel", { Name = "Income", Text = "$" .. tostring(income) .. "/s" }, gui)
	end
	return tool
end
local function incomeGui(tool)
	return tool:FindFirstChild(NAME)
end
local function itemGui(tool)
	return tool:FindFirstChild("HeldItem"):FindFirstChild("BB_Item")
end
-- Nombre de « $/s » allumés au-dessus de l'objet (BB_HeldIncome + BB_Item).
local function shownIncomes(tool)
	local n = 0
	local a = incomeGui(tool)
	if a and a.Enabled then
		n += 1
	end
	local b = itemGui(tool)
	if b and b.Enabled then
		n += 1
	end
	return n
end
local function viewOf(name)
	for _, v in Held.GetViews() do
		if v.Player == name then
			return v
		end
	end
	return nil
end

local B = addPlayer("Bob", 102)
local C = addPlayer("Cleo", 103)
local D = addPlayer("Dan", 104)
local E = addPlayer("Eve", 105)
local F = addPlayer("Fay", 106)
local G = addPlayer("Gus", 107)
Inv.state = { Items = { { Uid = "a1", Income = 300 } } }
taskLib.spawn(Held.Start)
step(0.1)
local now = Workspace:GetServerTimeNow()

print(`\n== 1. Objets tenus (mode {MODE_TENU})`)
local toolA = makeTool("a1", nil, true) -- joueur local : revenu de l'inventaire
toolA.Parent = P1.Character
local toolB = makeTool("b1", 1234, true)
toolB.Parent = B.Character
local toolC = makeTool("c1", 50, true, true, now + 5) -- sous antivol, fin dans 5 s
toolC.Parent = C.Character
local toolD = makeTool("d1", 60, true, true, nil) -- sous antivol, sans minuteur
toolD.Parent = D.Character
local toolE = makeTool("e1", 70, false) -- BB_Item pas (encore) là
toolE.Parent = E.Character
local toolG = makeTool("g1", 90, true, true, now - 1) -- antivol déjà fini
toolG.Parent = G.Character
step(0.1)

if ON then
	check(incomeGui(toolA) ~= nil and incomeGui(toolA).Enabled == false and itemGui(toolA).Enabled == true, "C1 joueur local : BB_Item allumé, BB_HeldIncome éteint")
	check(Held.GetState().Info == true and Held.GetState().Shown == false, "C2 GetState : Info, BB_HeldIncome pas montré")
	check(incomeGui(toolB).Enabled == false and itemGui(toolB).Enabled == true and viewOf("Bob").Info == true, "C3 autre joueur : BB_Item allumé, BB_HeldIncome éteint")
	for _, t in { toolA, toolB, toolC, toolD, toolE, toolG } do
		check(shownIncomes(t) == 1, `C4 {t.Name} : un seul « $/s » allumé ({shownIncomes(t)})`)
	end
	check(itemGui(toolC).Enabled == false and incomeGui(toolC).Enabled == true and incomeGui(toolC).Income.Text == "$50/s", "C5 sous antivol : BB_Item éteint, BB_HeldIncome « $50/s » comme avant")
	check(itemGui(toolD).Enabled == false and incomeGui(toolD).Enabled == true, "C6 sous antivol sans minuteur : comme avant")
	check(incomeGui(toolE).Enabled == true and incomeGui(toolE).Income.Text == "$70/s", "C7 sans BB_Item : BB_HeldIncome comme avant")
	check(itemGui(toolG).Enabled == true and incomeGui(toolG).Enabled == false, "C8 antivol déjà fini : BB_Item")

	print("\n== 2. Fin de l'antivol en main, BB_Item arrivé en retard")
	step(4)
	check(itemGui(toolC).Enabled == false and incomeGui(toolC).Enabled == true, "L1 4 s : toujours sous antivol")
	step(1.5)
	check(itemGui(toolC).Enabled == true and incomeGui(toolC).Enabled == false and viewOf("Cleo").Info == true, "L2 5,5 s : antivol fini, BB_Item seul")
	step(10)
	check(itemGui(toolD).Enabled == false and incomeGui(toolD).Enabled == true, "L3 sans minuteur : rien ne change")
	local late = new("BillboardGui", { Name = "BB_Item", Enabled = true }, toolE:FindFirstChild("HeldItem"))
	new("TextLabel", { Name = "Income", Text = "$70/s" }, late)
	step(0.1)
	check(late.Enabled == true and incomeGui(toolE).Enabled == false, "L4 BB_Item arrivé après le Tool : BB_HeldIncome s'éteint")

	print("\n== 3. Nettoyage et nouvel objet")
	toolB.Parent = nil
	step(0.1)
	check(viewOf("Bob") == nil, "N1 rangé : plus suivi")
	local toolB2 = makeTool("b2", 5, true)
	toolB2.Parent = B.Character
	step(0.1)
	check(incomeGui(toolB2).Enabled == false and itemGui(toolB2).Enabled == true, "N2 autre objet repris : BB_Item")
	toolC:Destroy()
	step(10)
	check(viewOf("Cleo") == nil, "N3 Tool détruit pendant l'attente : plus rien")
else
	for _, t in { toolA, toolB, toolC, toolD, toolE, toolG } do
		check(incomeGui(t) ~= nil and incomeGui(t).Enabled == true, `O1 {t.Name} : BB_HeldIncome comme avant`)
	end
	check(incomeGui(toolA).Income.Text == "$300/s" and incomeGui(toolB).Income.Text == "$1.2K/s", "O2 textes comme avant")
	check(itemGui(toolC).Enabled == true and itemGui(toolB).Enabled == true, "O3 coupé : le client ne touche pas à un BB_Item")
	check(Held.GetState().Info ~= true and viewOf("Bob").Info == false, "O4 Info faux")
	step(10)
	check(incomeGui(toolC).Enabled == true, "O5 coupé : rien à la fin de l'antivol")
end
check(not logHas("ERREUR"), "Z aucune erreur")
summary()

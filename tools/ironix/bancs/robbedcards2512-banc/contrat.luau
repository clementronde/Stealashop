---------------------------------------------------------------- robbedcards2512 : vrai ContractChecker sur les écrans concernés
-- StarterGui ne contient que UI_TheftAlert, UI_Wanted et UI_LockTrap ; seules leurs lignes comptent. « Rouge » : ligne « problème ».
local Folder = folder(ServerScriptService, "Services")
SOURCES["probe/contrat"] = SOURCES["server/Services/ContractChecker.luau"]
local before = {
	alert = function()
		local gui = nouvelleAlerte()
		gui.Banner.TimerPlate:Destroy()
		new("TextLabel", { Name = "ThiefName" }, gui.Banner)
		new("TextLabel", { Name = "ItemName" }, gui.Banner)
		new("TextLabel", { Name = "HintLabel" }, new("Frame", { Name = "Hint" }, gui.Banner))
		return gui
	end,
	cards = function()
		local gui = nouvellesCartes()
		new("TextLabel", { Name = "ItemRate" }, gui.List.Template.Holding)
		return gui
	end,
}
local function run(alert, cards)
	for _, child in StarterGuiStub:GetChildren() do child:Destroy() end
	for _, gui in { alert, cards, verrou() } do gui.Parent = StarterGuiStub end
	local module = moduleScript(Folder, "ContractChecker" .. math.random(1e9), "server/Services/ContractChecker.luau")
	local from = #LOG
	local checker = requireModule(module, "server")
	local ok, err = pcall(checker.Start)
	step(5)
	local red, orange, done = {}, {}, false
	for i = from + 1, #LOG do
		local text = LOG[i].text
		if string.find(text, "Contrat : ", 1, true) then done = true end
		if string.find(text, "UI_TheftAlert", 1, true) or string.find(text, "UI_Wanted", 1, true) or string.find(text, "UI_LockTrap", 1, true) then
			table.insert(if string.find(text, "facultatif", 1, true) then orange else red, text)
		end
	end
	return red, orange, done, ok, err
end
for _, case in {
	{ "l'écran d'aujourd'hui", before.alert, before.cards, 0 },
	{ "le nouvel écran", nouvelleAlerte, nouvellesCartes, 0 },
	{ "le nouveau bandeau, les cartes d'aujourd'hui", nouvelleAlerte, before.cards, 0 },
	{ "abîmé : Timer n'est pas un texte", function()
		local gui = nouvelleAlerte()
		gui.Banner.TimerPlate.Timer:Destroy()
		new("Frame", { Name = "Timer" }, gui.Banner.TimerPlate)
		return gui
	end, nouvellesCartes, 1 },
	{ "abîmé : pas de Banner", function()
		local gui = nouvelleAlerte()
		gui.Banner.Name = "Bandeau"
		return gui
	end, nouvellesCartes, 1 },
} do
	local red, orange, done, ok, err = run(case[2](), case[3]())
	check(ok and done, `{case[1]} : le contrôle est allé au bout ({err})`)
	check(#red == case[4], `{case[1]} : {#red} ligne(s) rouge(s) {table.concat(red, " ; ")}`)
	print(`     orange : {table.concat(orange, " ; ")}`)
end
summary()

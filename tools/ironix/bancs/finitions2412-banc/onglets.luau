---------------------------------------------------------------- finitions2412 : L-1042 point 10, texte de l'onglet choisi
do
local ON = FIN_PASS == "on"
section(`onglets de la vue des chances ({FIN_PASS})`)
click(hudButton(HUD, "RobuxShopButton"))
advance(1.2)
P1:SetAttribute(sharedModule("Config/SkillTree").AttributePrefix .. "BoxLuck", 1) -- les onglets Lockpick
openFor("ServerLuck2")
check(view() ~= nil and view().Enabled == true, "vue des chances ouverte")
local function tabs(sectionName, prefix)
	local list = {}
	for _, tab in el("Root." .. sectionName):GetChildren() do
		if string.sub(tab.Name, 1, #prefix) == prefix then
			table.insert(list, tab)
		end
	end
	table.sort(list, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	return list
end
local function near4(value, wanted)
	return math.abs(value - wanted) < 1e-4
end
-- Un seul onglet enfoncé ; son texte et son ombre 0,1136 plus bas (allumé), les autres à leur place.
local function verify(what, list, chosen)
	for _, tab in list do
		local down = tab == chosen
		check(tab.Pressed.Visible == down and tab.Relief.Visible == not down, `{what} : {tab.Name} {if down then "enfoncé" else "en relief"}`)
		local drop = if down and ON then 0.1136 else 0
		local y = tab.BoxName.Position.Y.Scale
		check(near4(y, 0.1682 + drop), `{what} : texte de {tab.Name} à {0.1682 + drop} ({y})`)
		check(near4(tab.BoxName.Position.X.Scale, 0.0411), `{what} : {tab.Name}, X inchangé`)
		local shadow = tab:FindFirstChild("F2R_Shadow_BoxName")
		check(shadow == nil or near4(shadow.Position.Y.Scale, 0.3068 + drop), `{what} : ombre de {tab.Name}`)
	end
end
local boxes = tabs("BoxTabs", "Box_")
check(#boxes >= 2, `au moins deux onglets de caisse ({#boxes})`)
for _, index in { 2, 1, 2 } do
	click(boxes[index])
	advance(0.1)
	verify(`caisse {index}`, tabs("BoxTabs", "Box_"), tabs("BoxTabs", "Box_")[index])
end
check(#tabs("PickTabs", "Pick_") == 5, "cinq onglets de crochetage")
for _, index in { 5, 2 } do
	click(tabs("PickTabs", "Pick_")[index])
	advance(0.1)
	verify(`crochetage {index}`, tabs("PickTabs", "Pick_"), tabs("PickTabs", "Pick_")[index])
end

section(`les onglets déjà justes ne changent pas ({FIN_PASS})`)
local PressedState = requireModule(CONTROLLERS:FindFirstChild("UI"):FindFirstChild("PressedState"), "client")
-- Places relevées le 24/12 : { nom, posé enfoncé, texte, face enfoncée (nil : pas de « Rectangle 2 ») }.
local function group(rows)
	local list = {}
	for _, row in rows do
		local button = make("TextButton", { Name = row[1], Text = "" }, PLAYER_GUI)
		local relief = make("Frame", { Name = "Relief", Visible = not row[2] }, button)
		local pressed = make("Frame", { Name = "Pressed", Visible = row[2] }, button)
		if row[4] then
			make("Frame", { Name = "Rectangle 2", Position = UDim2.fromScale(0, 0) }, relief)
			make("Frame", { Name = "Rectangle 2", Position = UDim2.fromScale(0, row[4]) }, pressed)
		end
		make("TextLabel", { Name = "Label", Text = row[1], Position = UDim2.fromScale(0.05, row[3]) }, button)
		table.insert(list, button)
	end
	return list
end
local feedback = group({ { "BUG", true, 0.362386, 0.111159 }, { "IDEA", false, 0.25125, 0.111114 } })
local read = PressedState.Group(feedback, "Label")
PressedState.Set(read, feedback[2])
check(near(feedback[2].Label.Position.Y.Scale, 0.362386) and near(feedback[1].Label.Position.Y.Scale, 0.25125), "Feedback, IDEA choisi : les deux places de la maquette, comme avant")
PressedState.Set(read, nil)
check(near(feedback[2].Label.Position.Y.Scale, 0.25125) and near(feedback[1].Label.Position.Y.Scale, 0.25125), "Feedback, aucun choix : les deux en relief")
local upgrades = group({ { "DEFENSE", true, 0.340291 }, { "ATTACK", false, 0.215329 }, { "MONEY", false, 0.215329 } })
PressedState.Set(PressedState.Group(upgrades, "Label"), upgrades[3])
check(near(upgrades[3].Label.Position.Y.Scale, 0.340291) and near(upgrades[1].Label.Position.Y.Scale, 0.215329), "Upgrades, MONEY choisi : comme avant")
local plain = group({ { "A", false, 0.3 }, { "B", false, 0.3 } })
PressedState.Set(PressedState.Group(plain, "Label"), plain[1])
check(near(plain[1].Label.Position.Y.Scale, 0.3) and plain[1].Pressed.Visible, "tous en relief, sans « Rectangle 2 » : le texte ne bouge pas")
local down = group({ { "A", true, 0.4, 0.1 }, { "B", true, 0.4, 0.1 } })
PressedState.Set(PressedState.Group(down, "Label"), down[1])
check(near(down[1].Label.Position.Y.Scale, 0.4) and near(down[2].Label.Position.Y.Scale, if ON then 0.3 else 0.4), "tous posés enfoncés : celui qui n'est pas choisi remonte (allumé)")
summary(`onglets {FIN_PASS}`)
end

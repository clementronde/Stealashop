-- Vidage (base.sh) : une ligne « chemin = valeur » par feuille, interrupteurs tels quels.
local function dump(path, value, seen)
	if type(value) == "table" then
		if seen[value] then print(path .. " = (vu)") return end
		seen[value] = true
		local keys = {}
		for k in value do table.insert(keys, k) end
		table.sort(keys, function(a, b)
			if type(a) == type(b) then return if type(a) == "number" then a < b else tostring(a) < tostring(b) end
			return type(a) == "number"
		end)
		for _, k in keys do dump(`{path}.{if type(k) == "table" then "?" else k}`, value[k], seen) end
		seen[value] = nil
	elseif type(value) == "function" then
		print(path .. " = fonction")
	else
		print(`{path} = {if type(value) == "number" then string.format("%.17g", value) elseif type(value) == "string" then string.format("%q", value) else tostring(value)}`)
	end
end
for _, case in { { "DEV", DEV_GAME }, { "PROD", 0 } } do
	local tag, W = case[1], world({}, case[2])
	local names = {}
	for path in SOURCES do
		local name = string.match(path, "^shared/(Config/.+)%.luau$") or string.match(path, "^shared/(Contract/.+)%.luau$") or string.match(path, "^shared/(BoxModel)%.luau$")
		if name then table.insert(names, name) end
	end
	table.sort(names)
	for _, name in names do
		local ok, module = pcall(W.shared, name)
		if ok then dump(`{tag} {string.gsub(name, "^Config/", "")}`, module, {}) else print(`{tag} {name} : pas chargé`) end
	end
	local Formulas, Items = W.config("Formulas"), W.config("Items")
	for level = 0, 30 do
		print(`{tag} tapis {level} : {Formulas.TreadmillGain(level)} {tostring(Formulas.UpgradeCost("Treadmill", level))}`)
	end
	for _, item in Items.List do print(`{tag} {item.Id} : {Formulas.ItemIncome(item.Id)} {tostring(W.shared("ItemOdds").OneIn(item.Id))}`) end
	for zone = 1, 6 do
		dump(`{tag} rayon {zone}`, W.shared("ChanceDetails").Shelf(zone, { Picks = W.shared("LuckP3").Steps() }), {})
		for name, rule in W.config("Rewards").ZoneBox do
			local target = W.shared("ZoneBoxOdds").Zone(rule, zone)
			dump(`{tag} colis {name} {zone}`, W.shared("ZoneBoxOdds").Chances(rule, target), {})
		end
	end
end
print("FIN")

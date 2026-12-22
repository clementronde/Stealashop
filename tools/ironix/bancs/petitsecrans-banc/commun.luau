--!nocheck
-- Banc petitsecrans : interrupteurs posés sur la copie de Features (ajoutés s'ils n'existent pas : arbre de base) et fonctions privées
-- d'un module rendues au banc (nil si l'arbre testé ne les a pas).
local FEATURES = "shared/Config/Features.luau"
function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	if n == 0 then
		text, n = string.gsub(SOURCES[FEATURES], "\n}\n\nexport type Features", "\n\t" .. name .. " = " .. tostring(value) .. ",\n}\n\nexport type Features")
	end
	assert(n == 1, `Features.{name} : {n} ligne(s)`)
	SOURCES[FEATURES] = text
end
function exposeLocals(key, module, names)
	local fields = {}
	for _, name in names do
		table.insert(fields, `{name} = {name}`)
	end
	local text, n = string.gsub(SOURCES[key], "\nreturn " .. module .. "%s*$", "\n" .. module .. ".__bench = { " .. table.concat(fields, ", ") .. " }\nreturn " .. module .. "\n")
	assert(n == 1, `{key} : fin de module introuvable`)
	SOURCES[key] = text
end
ON = SCENARIO ~= "off"
setFeature("SmallScreens2212", ON)
setFeature("SmallScreens2212Dev", false)
setFeature("BubbleScreenSize", SCENARIO == "taille")
setFeature("BubbleScreenSizeDev", false)

--!nocheck
-- Banc caisse5, partie écrans : interrupteurs de la caisse du hub et de la boutique allumés dans les sources (comme caisseraccords).
do
	local key = "shared/Config/Features.luau"
	for _, name in { "ExclusiveShowcase", "ShowcaseItemInfo", "RobuxShop", "RobuxCrate" } do
		SOURCES[key] = string.gsub(SOURCES[key], "\n\t" .. name .. " = false,", "\n\t" .. name .. " = true,")
		assert(string.find(SOURCES[key], "\n\t" .. name .. " = true,", 1, true), `caisse5 : {name} introuvable`)
	end
end

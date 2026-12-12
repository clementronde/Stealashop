--!nocheck
-- Interrupteurs posés en texte avant le chargement du faux jeu (SCENARIO vient de run.sh) : Config/Features lu une
-- fois, tôt, par la mise en place des autres bancs.
local function setIf(name, value)
	local key = "shared/Config/Features.luau"
	local source = SOURCES[key]
	local from = `{name} = {tostring(not value)}`
	local first, last = string.find(source, from, 1, true)
	if first then
		SOURCES[key] = string.sub(source, 1, first - 1) .. `{name} = {tostring(value)}` .. string.sub(source, last + 1)
	end
end
setIf("OwnerInventoryState", true)
setIf("InventoryStateResend", SCENARIO == "lost")

--!nocheck
-- Banc caisseraccords : interrupteurs selon CR_PASS, faux UserInputService (toucher, dernier appareil) posé sur le jeu client.
local function replaceIn(key, from, to)
	local first, last = string.find(SOURCES[key], from, 1, true)
	assert(first, `caisseraccords : remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, first - 1) .. to .. string.sub(SOURCES[key], last + 1)
end
local FEATURES = "shared/Config/Features.luau"
REPO_TOOLTIP = {}
for _, name in { "ShowcaseTooltip", "ShowcaseTooltipDev" } do
	REPO_TOOLTIP[name] = string.match(SOURCES[FEATURES], "\n\t" .. name .. " = (%a+),")
end
for _, name in { "ExclusiveShowcase", "ShowcaseItemInfo" } do
	if string.find(SOURCES[FEATURES], "\n\t" .. name .. " = true,", 1, true) == nil then
		replaceIn(FEATURES, "\n\t" .. name .. " = false,", "\n\t" .. name .. " = true,")
	end
end
if CR_PASS == "off" then
	replaceIn(FEATURES, "\n\tShowcaseTooltip = true,", "\n\tShowcaseTooltip = false,")
	replaceIn(FEATURES, "\n\tShowcaseTooltipDev = true,", "\n\tShowcaseTooltipDev = false,")
end

-- Faux UserInputService : InputBegan (signal), dernier appareil réglable.
FAKE_UIS = { InputBegan = newSignal(), _last = "Enum.UserInputType.MouseMovement" }
function FAKE_UIS:GetLastInputType()
	return self._last
end
local realGetService = games.client.GetService
games.client.GetService = function(self, name)
	if name == "UserInputService" then
		return FAKE_UIS
	end
	return realGetService(self, name)
end


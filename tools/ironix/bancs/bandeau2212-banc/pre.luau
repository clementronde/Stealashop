-- Banc bandeau2212 : compléments du faux Roblox (collé juste après stubs, ext-motion, ext-a60 et ext-a75 : voit leurs locales).
SOURCES["fake/VfxController.luau"] = [[
local calls = {}
return { Calls = calls, Escape = function(skip) table.insert(calls, skip or false) return nil end }
]]
StarterGuiStub = newInstance("Folder")
StarterGuiStub.Name = "StarterGui"
ColorSequenceKeypoint = { new = function(t, c) return { Time = t, Value = c } end }
ColorSequence = { new = function(points) return { Keypoints = points } end }
for k, v in { Offset = Vector2.new(0, 0), Color = false, Rotation = 0, Enabled = true } do -- RarityFx pose un UIGradient
	PROPS.UIGradient[k] = v
end
PROPS.TextLabel.TextXAlignment = "Enum.TextXAlignment.Center"
for _, class in { "Frame", "TextLabel", "TextButton", "ImageLabel", "ImageButton" } do
	PROPS[class].Selectable = PROPS[class].Selectable or false
	PROPS[class].Rotation = PROPS[class].Rotation or 0
end
for side, old in table.clone(games) do
	games[side] = {
		GetService = function(_, name)
			if name == "StarterGui" then
				return StarterGuiStub
			end
			return old:GetService(name)
		end,
	}
end
-- Images de 1/120 s : les temps de la note se lisent à 0,01 s près.
function fine(seconds)
	local frames = math.floor(seconds * 120 + 0.5)
	for _ = 1, frames do
		advance(1 / 120)
		Heartbeat:Fire(1 / 120)
	end
end
-- Aucun objet Divin au catalogue : un faux, pour la règle « Divin prend StyleSecret » (appelé après les SOURCES, écran seul).
function addDivine()
	local key, changed = "shared/Config/Items.luau", 0
	SOURCES[key], changed = string.gsub(SOURCES[key], "\nreturn DeepFreeze%(Items%)", [[

do
	local copy = table.clone(Items.List[1])
	copy.Id, copy.Rarity, copy.DisplayName = "Z1_Divin", "Divine", "Divin"
	Items.ById.Z1_Divin = copy
end
return DeepFreeze(Items)]])
	assert(changed == 1, "fin de Config/Items introuvable")
end

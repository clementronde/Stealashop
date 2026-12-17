-- Banc wheelnopotions : scénarios (voir run.sh). PASS et SOURCES posés par run.sh.
local checks, fails = 0, 0
local function check(ok, what) checks += 1 if not ok then fails += 1 print("ÉCHEC : " .. what) end end
-- Faux Roblox minimal : un dossier Config dont les enfants sont des « modules » chargés depuis SOURCES.
local cache = {}
local folder = {}
local function moduleFor(name)
	return { Name = name, __module = true }
end
function folder:FindFirstChild(name)
	if SOURCES[name] then return moduleFor(name) end
	return nil
end
game = { PlaceId = 0, GameId = 0 } -- jeu non DEV
local realRequire = require
local function load(name)
	if cache[name] ~= nil then return cache[name] end
	local chunk = assert(loadstring(SOURCES[name], name))
	local env = setmetatable({ script = { Parent = folder, Name = name } }, { __index = _G })
	env.require = function(m)
		if type(m) == "table" and m.__module then return load(m.Name) end
		return realRequire(m)
	end
	setfenv(chunk, env)
	local result = chunk()
	cache[name] = result
	return result
end
folder.DeepFreeze = moduleFor("DeepFreeze")
local Wheel = load("Wheel")
local sectors = Wheel.Sectors
check(#sectors == 8, `8 secteurs ({#sectors})`)
local potions, cash30 = 0, {}
for i, s in sectors do
	if s.Prize.Kind == "Potion" then potions += 1 end
	if s.Label == "30 MIN CASH" then table.insert(cash30, i) end
end
check(sectors[1].Label == "5 MIN CASH" and sectors[2].Label == "BOX" and sectors[3].Label == "×2 CASH 10 MIN" and sectors[5].Label == "15 MIN CASH" and sectors[6].Label == "RARE BOX" and sectors[8].Label == "60 MIN CASH", "autres secteurs inchangés")
if PASS == "on" then
	check(potions == 0, `aucune potion ({potions})`)
	check(#cash30 == 2 and cash30[1] == 4 and cash30[2] == 7, `« 30 MIN CASH » aux places 4 et 7 ({table.concat(cash30, ",")})`)
	for _, i in cash30 do
		local s = sectors[i]
		check(s.Weight == 5 and s.Prize.Kind == "Cash" and s.Prize.Minutes == 30 and s.Icon == "WHEEL_Cash", `secteur {i} : poids 5, 30 min de cash, icône WHEEL_Cash`)
	end
	check(sectors[4] ~= sectors[7], "deux tables distinctes (pas la même référence gelée deux fois)")
else
	check(potions == 2 and sectors[4].Label == "MONEY POTION" and sectors[7].Label == "STRENGTH POTION", "coupé : les deux potions, comme avant")
	check(#cash30 == 0, "coupé : pas de « 30 MIN CASH »")
end
print(`{checks} vérification(s), {fails} échec(s)`)

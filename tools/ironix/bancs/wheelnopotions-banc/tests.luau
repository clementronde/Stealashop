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
-- Cantin 17/12 (WheelMinOnePercent) : une chance ×24 qui vide le plus lourd (5 MIN CASH). Décalage de test (pas OpenLuck) :
-- les secteurs rares (poids ≤ 7) multipliés, l'ajout pris sur le plus lourd, jamais sous 0.
local function shift(weights, heaviest, isRare, luck)
	local out, added = {}, 0
	for i, w in weights do
		out[i] = if isRare(i) then w * luck else w
		added += out[i] - w
	end
	out[heaviest] = math.max(0, out[heaviest] - added)
	return out
end
local lw = Wheel.LuckyWeights(24, shift)
local total = 0
for _, w in lw do total += w end
if PASS == "on" then
	-- Rares : 5→120, 7→168, 5→120, 3→72 (avec les deux « 30 MIN CASH » de poids 5) ; 5 MIN CASH vidé puis remonté à 1 % de 530.
	check(math.abs(total - 530) < 1e-6, `total gardé : 530 ({total})`)
	check(math.abs(lw[1] - 5.3) < 1e-6, `5 MIN CASH remonté à 1 % (5,3 ; reçu {lw[1]})`)
	check(math.abs(lw[6] - 162.7) < 1e-6, `manque pris sur le plus lourd (RARE BOX 168 → 162,7 ; reçu {lw[6]})`)
	local pct = Wheel.Percents(lw)
	check(pct[1] == 1, `chance affichée de 5 MIN CASH : 1 % ({pct[1]})`)
	local low = math.huge
	for _, p in pct do low = math.min(low, p) end
	check(low >= 1, `aucun secteur affiché sous 1 % (plus bas : {low})`)
else
	check(lw[1] == 0, `coupé : 5 MIN CASH peut tomber à 0 %, comme avant ({lw[1]})`)
end
print(`{checks} vérification(s), {fails} échec(s)`)

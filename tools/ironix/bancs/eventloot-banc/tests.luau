-- Banc eventloot : scénarios (voir run.sh). PASS et SOURCES posés par run.sh.
local checks, fails = 0, 0
-- Types Roblox réduits au strict nécessaire pour charger les deux modules de Config.
local function anything() return setmetatable({}, { __index = function() return function() return {} end end, __call = function() return {} end }) end
Vector3 = Vector3 or { new = function(x, y, z) return { X = x, Y = y, Z = z } end, zero = {} }
Vector2 = Vector2 or { new = function(x, y) return { X = x, Y = y } end }
Color3 = Color3 or { new = function() return {} end, fromRGB = function() return {} end, fromHex = function() return {} end }
CFrame = CFrame or anything()
UDim2 = UDim2 or anything()
NumberRange = NumberRange or anything()
ColorSequence = ColorSequence or anything()
NumberSequence = NumberSequence or anything()
Enum = Enum or setmetatable({}, { __index = function() return anything() end })
local function check(ok, what) checks += 1 if not ok then fails += 1 print("ÉCHEC : " .. what) end end
local cache = {}
local folder = {}
local function moduleFor(name) return { Name = name, __module = true } end
function folder:FindFirstChild(name) if SOURCES[name] then return moduleFor(name) end return nil end
local realRequire = require
local function load(name)
	if cache[name] ~= nil then return cache[name] end
	local chunk = assert(loadstring(SOURCES[name], name))
	local env = setmetatable({ script = { Parent = folder, Name = name } }, { __index = getfenv() })
	env.require = function(m)
		if type(m) == "table" and m.__module then return load(m.Name) end
		return realRequire(m)
	end
	setfenv(chunk, env)
	cache[name] = chunk()
	return cache[name]
end
folder.DeepFreeze = moduleFor("DeepFreeze")
folder.Balance = moduleFor("Balance")
local Truck = load("TruckEvent")
local Van = load("ArmoredVan")
local function count(list, key, value) local n = 0 for _, e in list do if e[key] == value then n += e.Count end end return n end
local function total(list) local n = 0 for _, e in list do n += e.Count end return n end
if PASS == "on" then
	check(total(Truck.Boxes) == 4 and count(Truck.Boxes, "Tier", "Luxe") == 1 and count(Truck.Boxes, "Tier", "Premium") == 1 and count(Truck.Boxes, "Tier", "Standard") == 2, `camion : 4 colis, 1 Luxe + 1 Premium + 2 Standard (Cantin 21/12) ({total(Truck.Boxes)})`)
	local vb = Van.V2.Boxes
	check(total(vb) == 4 and count(vb, "Rule", "NextZone") == 2 and count(vb, "Rule", "BestZone") == 2 and count(vb, "Rule", "Zone") == 0, `fourgon : 4 colis, 2 NextZone + 2 BestZone (Cantin 21/12) ({total(vb)})`)
else
	check(total(Truck.Boxes) == 12 and count(Truck.Boxes, "Tier", "Standard") == 6, `coupé : camion 12 colis comme avant ({total(Truck.Boxes)})`)
	check(total(Van.V2.Boxes) == 12 and count(Van.V2.Boxes, "Rule", "Zone") == 5, `coupé : fourgon 12 colis comme avant ({total(Van.V2.Boxes)})`)
end
-- Cantin 17/12 tard : plus de ×0,75, seulement le minimum ×2 du fourgon.
check(Van.V2.Softer ~= nil and Van.V2.Softer.LuckFactor == nil and Van.V2.Softer.MinLuck == 2 and Van.V2.MinLuck == 3, "réglage Softer : minimum ×2 seulement, sans facteur (MinLuck d'avant gardé à 3)")
print(`{checks} vérification(s), {fails} échec(s)`)

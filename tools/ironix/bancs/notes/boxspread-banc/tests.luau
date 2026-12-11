local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then fails += 1 print("ÉCHEC " .. label) end
end
local function load(source, name, env)
	local fn = assert(loadstring(source, name))
	setfenv(fn, setmetatable(env or {}, { __index = _G }))
	return fn()
end
local id = function(m) return m end
local DeepFreeze = load(FREEZE_SOURCE, "DeepFreeze")
local AV = load(AVCFG_SOURCE, "AV", { script = { Parent = { DeepFreeze = DeepFreeze } }, require = id,
	Vector3 = { new = function(x, y, z) return { X = x, Y = y, Z = z } end }, Vector2 = { new = function(x, y) return { X = x, Y = y } end } })
local TE = load(TRUCK_SOURCE, "TE", { script = { Parent = { DeepFreeze = DeepFreeze, Balance = { Stats = { RealSpeedScale = 1 } } } }, require = id })
-- Anciennes valeurs : BoxGap 1, rayon 6 à 15, DropSpacing 4. Largeurs de colis : 2 à 3,2 (BOX_SIZES).
for _, w in { 2, 2.4, 3.2 } do
	check((w + TE.BoxGap) >= 3 * (w + 1), `S1 camion : centre à centre {w + TE.BoxGap} >= 3 x {w + 1} (largeur {w})`)
end
check(TE.ScatterRadius == 45 and TE.ScatterMinRadius == 18, "S2 rayon de dispersion x3 (18 à 45), pour que les 12 colis tiennent")
check(AV.DropSpacing >= 3 * 4, "S3 fourgon : colis côte à côte à 12 studs au moins (x3)")
check(TE.ScatterMinRadius < TE.ScatterRadius, "S4 rayon min < max")
print(`{checks} vérification(s), {fails} échec(s)`)

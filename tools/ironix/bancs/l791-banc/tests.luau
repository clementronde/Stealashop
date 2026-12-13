-- Banc l791 (12/12, L-791 : admin abuse à thème ; Features.AdminAbuseThemes / …Dev). Lu APRÈS le harnais du banc
-- adminabuse (run.sh en recopie le début : faux Roblox, plusieurs serveurs, BUS, STORE, CLOCK, newServer). Vrais
-- Config/AdminAbuse, Config/LiveEvents, DeepFreeze, AdminAbuseService, EventService ; EventThemeController chargé à part
-- pour ses deux fonctions pures (Blend, Wanted). Attendus écrits en dur.

local function has(text, part)
	return type(text) == "string" and string.find(text, part, 1, true) ~= nil
end
local function published(kind, version)
	local n = 0
	for _, entry in BUS.published do
		if entry.data.Kind == kind and (version == nil or entry.data.V == version) then
			n += 1
		end
	end
	return n
end

local A = newServer("A")
local B = newServer("B")
local cfg = A.cfg
local M = cfg.Messages
A.abuse.Connect()
B.abuse.Connect()
local adminA = A.player(IRONIX, "IRONIX01")
local guestA = A.player(STRANGER, "Guest")
local THEME = "Theme:Cloverfall"

------------------------------------------------------------------------------
-- 0. Config
------------------------------------------------------------------------------
do
	local def = cfg.ThemeById.Cloverfall
	check("K1 un seul thème validé : Cloverfall", #cfg.Themes == 1 and def ~= nil)
	check("K2 Cloverfall : ×2 Luck, 6 min, décor FX_Event_Cloverfall", def ~= nil and #def.Boosts == 1 and def.Boosts[1].Boost == "Luck" and def.Boosts[1].Factor == 2 and def.DefaultMinutes == 6 and def.Fx == "FX_Event_Cloverfall")
	check("K3 format 3 pour le thème, formats 1 et 2 gardés", cfg.ThemeVersion == 3 and cfg.Version == 2 and table.concat(cfg.Versions, ",") == "1,2")
	-- Cantin 14/12 : LUCK ×3 (LuckRush) prend le décor CLOVERFALL ; ITEM RAIN reste sans thème.
	check("K4 LuckRush → Cloverfall, ITEM RAIN sans thème", cfg.LiveEventThemes.LuckRush == "Cloverfall" and cfg.LiveEventThemes.ItemRain == nil)
	check("K5 Config gelée", table.isfrozen(cfg.Themes) and table.isfrozen(cfg.ThemeById.Cloverfall.Boosts))
end

------------------------------------------------------------------------------
-- 1. Thèmes coupés : comme avant
------------------------------------------------------------------------------
do
	local ok, msg = A.abuse.Command(adminA, THEME, nil, nil)
	check("O1 coupé : lancement refusé, rien publié", ok == false and msg == M.ThemesOff and #BUS.published == 0, msg)
	ok, msg = A.abuse.Command(adminA, cfg.StopOneId, nil, cfg.ThemeStopId)
	check("O2 coupé : arrêt du thème refusé", ok == false)
	local v3 = { V = 3, Kind = "Theme", Nonce = "x", Theme = "Cloverfall", StartsAt = CLOCK.t, EndsAt = CLOCK.t + 60, By = IRONIX, ByName = "IRONIX01" }
	check("O3 coupé : message de format 3 refusé (version inconnue)", A.abuse.Validate(v3, CLOCK.t) == nil and A.abuse.Receive(v3) == false)
	A.abuse.Step()
	check("O4 coupé : aucun attribut de thème ni AdminAbuseThemesOn", A.attr(cfg.ThemeAttribute) == nil and adminA:GetAttribute(cfg.ThemesOnAttribute) == nil)
	ok = A.abuse.Command(adminA, "Luck", 3, "10")
	check("O5 coupé : un boost à la main marche comme avant (format 2)", ok == true and published("Start", 2) == 1 and A.attr(cfg.ThemeAttribute) == nil)
	A.abuse.Command(adminA, cfg.StopId, nil, nil)
end

------------------------------------------------------------------------------
-- 2. Thèmes allumés (DEV)
------------------------------------------------------------------------------
A.features.AdminAbuseThemesDev = true
B.features.AdminAbuseThemesDev = true
CLOCK.t += 10
do
	A.abuse.Step()
	check("A1 AdminAbuseThemesOn sur l'admin de la liste", adminA:GetAttribute(cfg.ThemesOnAttribute) == true and guestA:GetAttribute(cfg.ThemesOnAttribute) == nil)
	local ok, msg = A.abuse.Command(guestA, THEME, nil, nil)
	check("A2 admin hors liste : refusé", ok == false and msg == M.NotListed)
	ok, msg = A.abuse.Command(adminA, "Theme:Godmode", nil, nil)
	check("A3 thème inconnu : refusé", ok == false and msg == M.UnknownTheme)
	ok = A.abuse.Command(adminA, THEME, nil, "25h")
	check("A4 durée hors bornes : refusé", ok == false)
	local before = #BUS.published
	ok, msg = A.abuse.Command(adminA, THEME, nil, nil)
	check("A5 CLOVERFALL lancé (×2 LUCK, 6 min, tous les serveurs)", ok == true and has(msg, "CLOVERFALL") and has(msg, "×2 LUCK") and has(msg, "6 min") and has(msg, "all servers"), msg)
	check("A6 un Start de format 2 (Luck) et un Theme de format 3 publiés", #BUS.published == before + 2 and published("Theme", 3) == 1)
	for _, S in { A, B } do
		check(`A7 {S.name} : boost Luck ×2 en cours`, S.boost("Luck") ~= nil and S.boost("Luck").Factor == 2)
		check(`A8 {S.name} : attributs du thème (Id, fin à 6 min)`, S.attr(cfg.ThemeAttribute) == "Cloverfall" and S.attr(cfg.ThemeEndsAtAttribute) == S.abuse.GetState().Theme.EndsAt and math.abs(S.attr(cfg.ThemeEndsAtAttribute) - CLOCK.t - 360) < 0.01)
	end
	local read = cfg.ReadTheme(A.Workspace, CLOCK.t)
	check("A9 AdminAbuse.ReadTheme (client) : Cloverfall, 6 min", read ~= nil and read.Theme.Id == "Cloverfall" and math.abs(read.Remaining - 360) < 0.01)
	check("A10 écrit dans le MemoryStore (clé Theme)", STORE.maps[cfg.StoreName] ~= nil and STORE.maps[cfg.StoreName][cfg.ThemeKey] ~= nil and STORE.maps[cfg.StoreName][cfg.ThemeKey].value.Kind == "Theme")
	-- Un serveur qui démarre pendant le thème le rejoint (relecture du MemoryStore).
	local C = newServer("C")
	C.features.AdminAbuseThemesDev = true
	C.abuse.Connect()
	check("A11 serveur neuf : thème et boost rejoints", C.attr(cfg.ThemeAttribute) == "Cloverfall" and C.boost("Luck") ~= nil)
	C.down = true
end

------------------------------------------------------------------------------
-- 3. Arrêt du seul thème, relance, STOP ALL, fin à l'heure
------------------------------------------------------------------------------
do
	CLOCK.t += 5
	local ok, msg = A.abuse.Command(adminA, cfg.StopOneId, nil, cfg.ThemeStopId)
	check("S1 arrêt du thème seul", ok == true and msg == M.ThemeStopped, msg)
	for _, S in { A, B } do
		check(`S2 {S.name} : thème retiré, boost Luck gardé`, S.attr(cfg.ThemeAttribute) == nil and S.attr(cfg.ThemeEndsAtAttribute) == nil and S.boost("Luck") ~= nil)
	end
	-- Un vieux message de thème qui arrive après l'arrêt est ignoré.
	local old = { V = 3, Kind = "Theme", Nonce = "old", Theme = "Cloverfall", StartsAt = CLOCK.t - 3, EndsAt = CLOCK.t + 300, By = IRONIX, ByName = "IRONIX01" }
	check("S3 thème plus ancien que l'arrêt : ignoré", B.abuse.Receive(old) == false and B.attr(cfg.ThemeAttribute) == nil)
	CLOCK.t += 1
	ok = A.abuse.Command(adminA, THEME, nil, "2")
	check("S4 relancé pour 2 min", ok == true and math.abs(A.attr(cfg.ThemeEndsAtAttribute) - CLOCK.t - 120) < 0.01 and B.attr(cfg.ThemeAttribute) == "Cloverfall")
	local first = A.abuse.GetState().Theme.Nonce
	CLOCK.t += 1
	A.abuse.Command(adminA, THEME, nil, "3")
	check("S5 relancé : le plus récent remplace (un seul thème)", A.abuse.GetState().Theme.Nonce ~= first and math.abs(B.attr(cfg.ThemeEndsAtAttribute) - CLOCK.t - 180) < 0.01)
	CLOCK.t += 1
	ok = A.abuse.Command(adminA, cfg.StopId, nil, nil)
	for _, S in { A, B } do
		check(`S6 {S.name} : STOP ALL arrête boosts et thème`, ok == true and S.attr(cfg.ThemeAttribute) == nil and #S.active() == 0)
	end
	CLOCK.t += 1
	A.abuse.Command(adminA, THEME, nil, "1")
	check("S7 relancé après STOP ALL", B.attr(cfg.ThemeAttribute) == "Cloverfall")
	CLOCK.t += 61
	A.abuse.Step()
	B.abuse.Step()
	check("S8 fin à l'heure : thème et boost retirés", A.attr(cfg.ThemeAttribute) == nil and B.attr(cfg.ThemeAttribute) == nil and #A.active() == 0)
	CLOCK.t += 1
	A.abuse.Command(adminA, THEME, nil, "5")
	A.features.AdminAbuseThemesDev = false
	A.abuse.Step()
	check("S9 thèmes coupés en route : thème retiré, boost gardé", A.attr(cfg.ThemeAttribute) == nil and A.boost("Luck") ~= nil and adminA:GetAttribute(cfg.ThemesOnAttribute) == nil)
	A.features.AdminAbuseThemesDev = true
end

------------------------------------------------------------------------------
-- 4. Validation des messages de format 3
------------------------------------------------------------------------------
do
	local t = CLOCK.t
	local V = A.abuse.Validate
	local base = { V = 3, Kind = "Theme", Nonce = "v", Theme = "Cloverfall", StartsAt = t, EndsAt = t + 60, By = IRONIX, ByName = "IRONIX01" }
	local function with(over)
		local m = table.clone(base)
		for k, v in over do
			m[k] = v
		end
		return m
	end
	check("V1 message valide", V(base, t) ~= nil and V(base, t).Theme == "Cloverfall")
	check("V2 thème inconnu : refusé", V(with({ Theme = "Godmode" }), t) == nil)
	check("V3 expéditeur pas admin : refusé", V(with({ By = STRANGER }), t) == nil)
	check("V4 daté du futur : refusé", V(with({ StartsAt = t + 3600, EndsAt = t + 3700 }), t) == nil)
	check("V5 déjà fini : refusé", V(with({ StartsAt = t - 100, EndsAt = t - 1 }), t) == nil)
	check("V6 durée de plus de 24 h : refusée", V(with({ EndsAt = t + 90000 }), t) == nil)
	check("V7 sorte inconnue : refusée", V(with({ Kind = "Boom" }), t) == nil)
	check("V8 ThemeStop valide", V({ V = 3, Kind = "ThemeStop", Nonce = "s", At = t, By = IRONIX }, t) ~= nil)
	check("V9 format 2 toujours lu", V({ V = 2, Kind = "Start", Nonce = "b", Boost = "Cash", Factor = 2, StartsAt = t, EndsAt = t + 60, By = IRONIX }, t) ~= nil)
end

------------------------------------------------------------------------------
-- 5. EventThemeController : fonctions pures (Blend, Wanted)
------------------------------------------------------------------------------
do
	local C3 = {}
	C3.__index = C3
	local function rgb(r, g, b)
		return setmetatable({ R = r, G = g, B = b }, C3)
	end
	function C3:Lerp(o, t)
		return rgb(self.R + (o.R - self.R) * t, self.G + (o.G - self.G) * t, self.B + (o.B - self.B) * t)
	end
	local Color3 = { new = rgb }
	local function fakeTypeof(v)
		if type(v) == "table" and getmetatable(v) == C3 then
			return "Color3"
		end
		return typeof(v)
	end
	local function same(a, b)
		return a ~= nil and b ~= nil and math.abs(a.R - b.R) < 1e-9 and math.abs(a.G - b.G) < 1e-9 and math.abs(a.B - b.B) < 1e-9
	end
	local cfgModule = { Name = "AdminAbuse" }
	local folder = {}
	function folder:FindFirstChild(n)
		return if n == "AdminAbuse" then cfgModule else nil
	end
	folder.WaitForChild = folder.FindFirstChild
	local shared = {}
	function shared:WaitForChild(n)
		return if n == "Config" then folder else nil
	end
	local rs = {}
	function rs:WaitForChild(n)
		return if n == "Shared" then shared else nil
	end
	local services = { ReplicatedStorage = rs, Lighting = {}, Players = {}, RunService = {}, Workspace = {} }
	local env = setmetatable({
		game = { GetService = function(_, n)
			return services[n]
		end },
		script = { Parent = { FindFirstChild = function()
			return nil
		end } },
		require = function(m)
			return if m == cfgModule then cfg else error("module inconnu")
		end,
		typeof = fakeTypeof,
		Color3 = Color3,
		warn = function() end,
	}, { __index = _G })
	local fn = assert(loadstring(assert(SOURCES["src/client/Controllers/EventThemeController.luau"]), "=EventThemeController"))
	setfenv(fn, env)
	local ETC = fn()
	local orig = { AtmColor = rgb(0.7, 0.8, 1), AtmDecay = rgb(0.4, 0.6, 0.9), AtmDensity = 0.3, AtmHaze = 0.6, AtmGlare = 0, AtmOffset = 0.35, CcTint = rgb(1, 1, 1), CcSaturation = 0.22, CcContrast = 0.12, CcBrightness = 0.05, ShiftTop = rgb(0.92, 0.79, 0.64) }
	local attrs = { AtmColor = rgb(0.75, 0.95, 0.69), AtmDecay = rgb(0.33, 0.76, 0.41), AtmDensity = 0.36, AtmHaze = 2, CcTint = rgb(0.9, 1, 0.88), CcSaturationDelta = 0.1, ColorShiftTop = rgb(0.08, 0.24, 0.1) }
	local zero = ETC.Blend(orig, attrs, 0)
	check("B1 force 0 : valeurs d'origine exactes", same(zero.AtmColor, orig.AtmColor) and zero.AtmHaze == 0.6 and zero.CcSaturation == 0.22 and same(zero.CcTint, orig.CcTint) and same(zero.ShiftTop, orig.ShiftTop))
	local full = ETC.Blend(orig, attrs, 1)
	check("B2 force 1 : valeurs du thème, écarts ajoutés", same(full.AtmColor, attrs.AtmColor) and math.abs(full.AtmHaze - 2) < 1e-9 and math.abs(full.AtmDensity - 0.36) < 1e-9 and math.abs(full.CcSaturation - 0.32) < 1e-9 and full.CcContrast == 0.12 and same(full.ShiftTop, attrs.ColorShiftTop))
	check("B3 attribut absent (AtmGlare, AtmOffset) : valeur d'origine", full.AtmGlare == 0 and full.AtmOffset == 0.35)
	local half = ETC.Blend(orig, attrs, 0.5)
	check("B4 force 0,5 (nuit) : à mi-chemin", math.abs(half.AtmHaze - 1.3) < 1e-9 and math.abs(half.CcSaturation - 0.27) < 1e-9)
	check("B5 force bornée à 1", math.abs(ETC.Blend(orig, attrs, 3).AtmHaze - 2) < 1e-9)
	local tinted = ETC.Blend(orig, attrs, 1, rgb(1, 0.8, 0.9))
	check("B6 Disco : la teinte remplace CcTint, ColorShiftTop au quart", same(tinted.CcTint, rgb(1, 0.8, 0.9)) and same(tinted.ShiftTop, rgb(0.25, 0.2, 0.225)))
	local noAtm = ETC.Blend({ ShiftTop = rgb(0, 0, 0) }, attrs, 1)
	check("B7 Lighting sans Atmosphere ni ColorCorrection : rien d'autre que ColorShift_Top", noAtm.AtmColor == nil and noAtm.CcTint == nil and same(noAtm.ShiftTop, attrs.ColorShiftTop))
	local map = { ItemRain = "Cloverfall" }
	check("W1 thème d'admin abuse d'abord", ETC.Wanted("Cloverfall", "ItemRain", 9e9, 0, {}) == "Cloverfall")
	check("W2 ITEM RAIN qui porte un thème", ETC.Wanted(nil, "ItemRain", 100, 50, map) == "Cloverfall")
	check("W3 événement fini : rien", ETC.Wanted(nil, "ItemRain", 40, 50, map) == nil)
	check("W4 événement sans thème : rien", ETC.Wanted(nil, "LuckRush", 100, 50, map) == nil and ETC.Wanted(nil, nil, nil, 0, map) == nil)
end

print(`banc l791 : {checks} vérification(s), {fails} échec(s)`)

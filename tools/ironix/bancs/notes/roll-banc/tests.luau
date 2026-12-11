-- Banc roll (Cantin 06/12) : suite de head.luau (copie de celle du banc l600 : check, near, src, has, body, config,
-- Rarities, Features, RevealCfg, UnboxCfg, New, U, PLAN).
--   F  interrupteurs et réglages ;  P  plan pur (UnboxPlan) ;  D  durées et plafonds inchangés ;
--   R  défilement exécuté (showRollItem, stepRoll, rollPose… sur de faux objets) ;  S  même présentation que les
--   silhouettes (showSilhouette exécutée à côté) ;  C  RollChoice ;  T  textes.
-- Retour de Cantin (06/12, « il faut que ça garde l animation de base ») : copie d avant, tests.luau.avant-rollbase
-- (run.sh la lance encore sur un arbre d avant, sans rollPose dans Reveal/Unbox).
-- V0 Cantin 07/12 (« on ne voit pas bien tous les items qui pop, c est trop rapide », règle New.ItemRoll.Slow) :
--   - sections F, P, D, R, S d avant : jouées avec la règle COUPÉE (Config/Unbox relu avec Slow.Enabled = false, plan
--     `On`) : coupé = comme avant, contrôle par contrôle, plus les empreintes G (plans de l arbre d avant, chiffre à
--     chiffre) ;
--   - section L : la règle allumée (vraie Config, plan `Slow`) : 8 objets, premier ≥ 0,40 s, aucun intervalle sous
--     0,15 s, phase = max(fenêtre, besoin), feinte, plafonds, tout le reste décalé d autant, défilement exécuté.
-- Cantin 09/12 (« beaucoup trop rapide », « au moins le double ») : Land, FeintPause, JoltTime, Slow.FirstInterval et
--   Slow.MinInterval doublés, Squeeze coupé dans la vraie Config ; section L jouée sur la variante Squeeze = true (plan
--   `Slow`, relu de la Config), la vraie Config (`Whole`) en L10, L11 et L22 ; empreintes G recalculées. Copie d avant :
--   tests.luau.avant-ralenti.
-- Copie d avant : tests.luau.avant-rollslow (run.sh la lance sur un arbre sans slowRoll dans UnboxPlan).

local LiveCfg = config("LiveFeatures")
local R = New.ItemRoll

-- Config/Unbox relue après `patch` de son texte (la vraie est gelée).
local function unboxWith(patch: (string) -> string): any
	local text = patch(src("shared/Config/Unbox.luau"))
	local chunk = assert(loadstring("local script, require = ...\n" .. text, "Unbox modifié")) :: any
	local parent = {}
	setmetatable(parent, {
		__index = function(_, key)
			if key == "FindFirstChild" then
				return function(): any
					return nil
				end
			end
			return key
		end,
	})
	return chunk({ Parent = parent }, function(x: any): any
		if loaded[x] == nil then
			loaded[x] = config(x)
		end
		return loaded[x]
	end)
end
local function swap(text: string, old: string, new: string): string
	local a, b = string.find(text, old, 1, true)
	assert(a ~= nil and string.find(text, old, (b :: number) + 1, true) == nil, "texte absent ou en double dans Config/Unbox : " .. old)
	return string.sub(text, 1, (a :: number) - 1) .. new .. string.sub(text, (b :: number) + 1)
end
local SLOW_ON = "Enabled = true, -- interrupteur de la règle (V0 Cantin 07/12)"
-- Cantin 09/12 (« au moins le double ») : la vraie Config a Squeeze = false ; la variante Squeeze = true reste testée (section L).
local SQUEEZE_REAL = "Squeeze = false, -- Cantin 09/12 : doublé (avant true, V0)"
local UnboxOff = unboxWith(function(text: string): string
	return swap(text, SLOW_ON, "Enabled = false,")
end)
local UnboxSqueeze = unboxWith(function(text: string): string
	return swap(text, SQUEEZE_REAL, "Squeeze = true, --")
end)

local function loadPlan(isDev: boolean, overrides: { [string]: any }?, unbox: any?): any
	local f = if overrides then setmetatable(overrides, { __index = Features }) else Features
	local mods = { Unbox = unbox or UnboxCfg, Rarities = Rarities, Reveal = RevealCfg, Formulas = {}, Features = f, ProductIds = { IsDev = isDev } }
	local Config = { WaitForChild = function(_, n: string): string
		return n
	end }
	local parent = { WaitForChild = function(): any
		return Config
	end, FindFirstChild = function(): any
		return nil
	end }
	local chunk = assert(loadstring("local script, require = ...\n" .. src(PLAN), "UnboxPlan")) :: any
	return chunk({ Parent = parent }, function(x: any): any
		local m = mods[x]
		if m == nil then
			error("module absent : " .. tostring(x))
		end
		return m
	end)
end
local Off = loadPlan(false) -- jeu PROD
local Slow = loadPlan(true, nil, UnboxSqueeze) -- jeu DEV, règle Slow allumée, variante Squeeze = true (section L)
local On = loadPlan(true, nil, UnboxOff) -- jeu DEV, règle Slow coupée : le défilement d'avant (sections P, D, R, S)
local Whole = loadPlan(true) -- jeu DEV, vraie Config : règle Slow allumée, sans resserrement (Squeeze = false, Cantin 09/12)

-- Section O (Cantin 09/12, UnboxRollOdds) : UnboxPlan avec le vrai Formulas.UnboxOdds (arrondi de la cote) et, au
-- besoin, une échelle de zone (ZoneLuckScale) de banc, monotone, pour vérifier que l'objet gagné a le N de la carte.
local FORMULAS = (assert(loadstring("local Formulas = {}\n" .. body("shared/Config/Formulas.luau", "function Formulas.UnboxOdds(") .. "return Formulas\n", "Formulas.UnboxOdds")) :: any)()
local function loadPlanWith(isDev: boolean, overrides: { [string]: any }?, zoneScale: any?): any
	local f = if overrides then setmetatable(overrides, { __index = Features }) else Features
	local ZS = { Name = "ZoneLuckScale" }
	local mods = { Unbox = UnboxCfg, Rarities = Rarities, Reveal = RevealCfg, Formulas = FORMULAS, Features = f, ProductIds = { IsDev = isDev } }
	local Config = { WaitForChild = function(_, n: string): string
		return n
	end }
	local parent = { WaitForChild = function(): any
		return Config
	end, FindFirstChild = function(_, n: string): any
		return if n == "ZoneLuckScale" and zoneScale then ZS else nil
	end }
	local chunk = assert(loadstring("local script, require = ...\n" .. src(PLAN), "UnboxPlan")) :: any
	return chunk({ Parent = parent }, function(x: any): any
		if x == ZS then
			return zoneScale
		end
		local m = mods[x]
		if m == nil then
			error("module absent : " .. tostring(x))
		end
		return m
	end)
end
-- Échelle de banc : cote montrée = n × 10^zone (croissante), montée géométrique du bas de la zone (10^zone) à l'arrivée.
local FAKE_ZONES = {
	on = function(): boolean
		return true
	end,
	zone = function(z: any): number?
		return if type(z) == "number" and z >= 1 and z <= 6 then z else nil
	end,
	odds = function(zone: number, n: number): number
		return n * 10 ^ zone
	end,
	rise = function(zone: number, _: string, final: number, t: number): number
		local lo = 10 ^ zone
		local top = math.max(final, lo)
		return lo * (top / lo) ^ math.clamp(t, 0, 1)
	end,
	progress = function(value: number, from: number, to: number): number
		if to <= from * (1 + 1e-9) then
			return 1
		end
		return math.clamp(math.log(math.max(value, 1e-12) / from) / math.log(to / from), 0, 1)
	end,
	luck = function(_: number, s: number): number
		return s
	end,
}
local OddsOn = loadPlanWith(true) -- jeu DEV : UnboxRollOdds allumé, sans échelle
local OddsScaled = loadPlanWith(true, nil, FAKE_ZONES) -- jeu DEV, avec une échelle de zone
local OddsProd = loadPlanWith(false) -- jeu PROD : UnboxRollOdds éteint
local OddsCut = loadPlanWith(true, { UnboxRollOdds = false, UnboxRollOddsDev = false }) -- DEV, interrupteur coupé

------------------------------------------------------------------------------
-- F. Interrupteurs et réglages
------------------------------------------------------------------------------

check(Features.UnboxItemRoll == false and Features.UnboxItemRollDev == true, "F1 UnboxItemRoll : PROD éteint (C2), DEV allumé")
check(Features.UnboxSilhouettesPrevZone == false and Features.UnboxSilhouettesPrevZoneDev == false, "F2 l'essai L-600 reste éteint (Cantin 05/12)")
local fsrc = src("shared/Config/Features.luau")
local a, b, c = string.find(fsrc, "UnboxSilhouettesPrevZoneDev = false", 1, true), string.find(fsrc, "UnboxItemRoll = false", 1, true), string.find(fsrc, "UnboxItemRollDev = true", 1, true)
check(a ~= nil and b ~= nil and c ~= nil and a < b and b < c, "F3 placé juste après le bloc UnboxSilhouettesPrevZoneDev")
check(LiveCfg.Hot.UnboxItemRoll == true and LiveCfg.Hot.UnboxItemRollDev == true, "F4 LiveFeatures.Hot : lu à chaque ouverture")
check(Off.itemRoll() == false and On.itemRoll() == true, "F5 itemRoll : coupé en PROD, allumé en DEV")
check(type(R) == "table" and R.Count == 8 and near(R.FirstInterval, 0.32) and near(R.LastInterval, 0.09) and type(R.Curve) == "number"
	and R.FeintPause > 0 and R.JoltTime <= R.FeintPause / 2 and R.FeintAfter[1] == 2 and R.FeintAfter[2] == 3 and R.FeintChance > 0 and R.FeintChance < 1,
	"F6 New.ItemRoll : 8 objets, 0,32 à 0,09 s, courbe, pause FeintPause > 0 lue dans la Config (Cantin : 09/12 doublée, 10/12 20 % plus rapide), sursaut au plus la moitié de la pause, 2 à 3 objets, FeintChance")
check(has("shared/Config/Unbox.luau", "V0 Cantin 06/12, valeurs d'aperçu"), "F7 bloc commenté « V0 Cantin 06/12, valeurs d'aperçu »")
check(R.Fit == nil and R.Above == nil and R.Hop == nil and R.HopTime == nil and R.Tremble == nil and R.TickSound == nil and R.TickPitch == nil
	and R.RunSound == nil and R.JoltForce == nil and near(R.JoltHop, 0.35) and R.JoltTime > 0 and R.Land > 0 and type(R.JoltSound) == "string",
	"F8 réglages de l'ancienne présentation retirés (au-dessus du colis, petit saut, tremblement du colis, tics, son en boucle) ; sursaut de la feinte : JoltHop, JoltTime, JoltSound ; Land (JoltTime et Land > 0, valeurs de Cantin lues dans la Config : 09/12 doublées, 10/12 20 % plus rapides)")

------------------------------------------------------------------------------
-- P. Plan pur
------------------------------------------------------------------------------

local iv = On.rollIntervals(8)
local dec = #iv == 7 and near(iv[1], 0.32) and near(iv[7], 0.09)
for k = 2, #iv do
	dec = dec and iv[k] < iv[k - 1]
end
check(dec, `P1 7 intervalles décroissants de 0,32 à 0,09 s ({table.concat(iv, ", ")})`)
local sumIv = 0
for _, x in iv do
	sumIv += x
end
local natural = sumIv + R.Land
local function increasing(times: { number }): boolean
	for k = 2, #times do
		if times[k] <= times[k - 1] then
			return false
		end
	end
	return true
end

-- Normal, fenêtre juste suffisante : les intervalles tels quels, objet gagné à la fin.
local r = On.roll(natural, false)
local okIv = #r.Times == 8 and r.Count == 8 and near(r.Factor, 1) and near(r.Lead, 0) and near(r.FirstHold, 0)
for k = 1, 7 do
	okIv = okIv and near(r.Times[k + 1] - r.Times[k], iv[k], 1e-9) and r.Kinds[k] == "Roll"
end
check(okIv and r.Kinds[8] == "Real" and r.FeintAt == nil and r.JoltAt == nil, "P2 normal : 8 objets, intervalles 0,32 → 0,09, le dernier = l'objet gagné")
check(near(r.RealAt + R.Land, r.Window, 1e-9) and near(r.Times[8], r.RealAt), "P3 normal : l'objet gagné finit à la fin de la fenêtre pile")

-- Feinte : 8 objets (le 8e se pose), pause, 2 ou 3 objets à LastInterval, puis l'objet gagné.
for _, after in { 2, 3 } do
	local need = sumIv + R.FeintPause + after * R.LastInterval + R.Land
	local f = On.roll(need, true, after)
	local kinds = table.concat(f.Kinds, ",")
	local want = "Roll,Roll,Roll,Roll,Roll,Roll,Roll,Feint" .. string.rep(",After", after) .. ",Real"
	check(kinds == want, `P4 feinte ({after}) : {kinds}`)
	check(f.FeintAt ~= nil and near(f.FeintAt :: number, f.Times[8]) and near((f.JoltAt :: number) - (f.FeintAt :: number), R.FeintPause, 1e-9)
		and near(f.CutAt :: number, f.FeintAt :: number), `P5 feinte ({after}) : pose {R.FeintPause} s (FeintPause de la Config), son coupé à la pose, tressautement ensuite`)
	local okAfter = near(f.Times[9], f.JoltAt :: number, 1e-9)
	for k = 9, #f.Times - 1 do
		okAfter = okAfter and near(f.Times[k + 1] - f.Times[k], R.LastInterval, 1e-9)
	end
	check(okAfter and f.Kinds[#f.Kinds] == "Real" and near(f.RealAt + R.Land, f.Window, 1e-9), `P6 feinte ({after}) : objets rapides à 0,09 s, objet gagné à la fin pile`)
end
check(On.roll(10, true, 9).After == 3 and On.roll(10, true, 0).After == 2, "P7 objets après la feinte bornés à 2..3")

-- Toutes les raretés : fenêtre = temps des silhouettes ; fin pile ; un temps trop court accélère sans jamais déborder.
local step = New.SilhouetteStep
for _, info in Rarities.List do
	local n = math.max(info.Order, 1)
	local w = On.rollWindow(n, nil)
	check(near(w, (n - 1) * step + New.Suspense, 1e-9), `P8 {info.Id} : fenêtre = {n - 1} × {step} + {New.Suspense} = {w} s (silhouettes)`)
	for _, feint in { false, true } do
		local x = On.roll(w, feint, 3)
		check(increasing(x.Times) and x.Times[1] >= -1e-9 and near(x.RealAt + R.Land * x.Factor, w, 1e-9) and x.Factor <= 1 + 1e-9
			and x.Count >= R.MinCount and x.Count <= R.Count and x.Kinds[#x.Kinds] == "Real",
			`P9 {info.Id} {if feint then "feinte" else "normal"} : {#x.Times} objets, ×{string.format("%.2f", x.Factor)}, attente {string.format("%.2f", x.Lead)} s, fin à {w} s`)
	end
end
-- Retour de Cantin (06/12, « la feinte ne marche pas ») : la pause de la feinte n'est plus accélérée avec le reste (elle
-- tombait à 0,16 s en Commun, autant que la pose de l'objet gagné) : FeintPause, au plus la moitié de la fenêtre.
for _, info in Rarities.List do
	local w = On.rollWindow(math.max(info.Order, 1), nil)
	for _, after in { 2, 3 } do
		local x = On.roll(w, true, after)
		local want = math.min(R.FeintPause, w / 2)
		local landShown = w - x.RealAt
		check(near(x.Pause, want, 1e-9) and near((x.JoltAt :: number) - (x.FeintAt :: number), x.Pause, 1e-9) and x.Pause > landShown + 0.05
			and near(x.CutAt :: number, x.FeintAt :: number, 1e-9) and near(landShown, R.Land * x.Factor, 1e-9) and x.Factor <= 1 + 1e-9,
			`P17 {info.Id} feinte ({after}) : pause {string.format("%.2f", x.Pause)} s (voulu {string.format("%.2f", want)}), nettement plus que la pose de l'objet gagné ({string.format("%.2f", landShown)} s), même fin`)
	end
	check(On.roll(w, false).Pause == 0, `P18 {info.Id} normal : pas de pause`)
end
local cf = On.roll(0.6, true, 2)
check(near(cf.Pause, 0.3, 1e-9) and cf.Kinds[cf.Count] == "Feint" and near(cf.RealAt + R.Land * cf.Factor, 0.6, 1e-9),
	`P19 Commun (0,6 s), feinte : pause 0,30 s (avant : 0,16 s), le reste accéléré (×{string.format("%.2f", cf.Factor)})`)
local uf = On.roll(1.05, true, 2)
check(near(uf.Pause, 0.525, 1e-9) and near(uf.Pause, 1.05 / 2, 1e-9), `P20 Peu commun (1,05 s), feinte : pause {uf.Pause} s, la moitié de la fenêtre (FeintPause {R.FeintPause} s n y tient plus, Cantin 09/12)`)
local ef = On.roll(1.95, true, 2)
check(near(ef.Pause, R.FeintPause, 1e-9) and R.FeintPause <= 1.95 / 2, `P20b Épique (1,95 s), feinte : pause entière {R.FeintPause} s`)
local short = On.roll(0.6, false)
check(short.Count == R.MinCount and short.Factor < 1, `P10 Commun (0,6 s) : ramené à {R.MinCount} objets puis accéléré (×{string.format("%.2f", short.Factor)})`)
local long = On.roll(3.3, false)
check(near(long.FirstHold, 3.3 - natural, 1e-9) and near(long.Lead, 0, 1e-9) and near(long.Factor, 1) and near(long.Times[1], 0, 1e-9),
	"P11 Secret (3,3 s) : intervalles gardés, le 1er objet apparaît tout de suite et reste tout le temps en trop")
-- Le colis disparaît à l'éclatement : la scène n'est jamais vide, le premier objet apparaît dès le début de la phase.
for _, info in Rarities.List do
	local w = On.rollWindow(math.max(info.Order, 1), nil)
	for _, feint in { false, true } do
		local x = On.roll(w, feint, 3)
		check(near(x.Lead, 0, 1e-9) and near(x.Times[1], 0, 1e-9), `P21 {info.Id} {if feint then "feinte" else "normal"} : premier objet à 0 s (reste {string.format("%.2f", x.Times[2] - x.Times[1])} s)`)
	end
end

-- Tirages décoratifs.
local h = On.rollHash("abc")
check(h >= 0 and h < 1 and On.rollHash("abc") == h and On.rollHash("abd") ~= h, "P12 rollHash : 0..1, déterministe")
local fe, af = On.rollFeint("x", "Feint")
local no = On.rollFeint("x", "Normal")
check(fe == true and no == false and (af == 2 or af == 3), "P13 rollFeint : variante imposée (Feint, Normal)")
local feints, twos, threes = 0, 0, 0
for i = 1, 4000 do
	local yes, n = On.rollFeint(`scene{i}|ITM_{i % 37}`, nil)
	feints += if yes then 1 else 0
	twos += if n == 2 then 1 else 0
	threes += if n == 3 then 1 else 0
end
check(math.abs(feints / 4000 - R.FeintChance) < 0.03 and twos > 1000 and threes > 1000,
	`P14 tirage naturel : {feints / 40} % de feintes (FeintChance {R.FeintChance * 100} %), 2 et 3 objets après`)
local pool = { "A", "B", "C", "D", "E", "F", "G", "H", "I", "J" }
local pick = On.rollPick(pool, 7, "s")
local seen, distinct = {}, true
for _, id in pick do
	distinct = distinct and not seen[id] and table.find(pool, id) ~= nil
	seen[id] = true
end
check(#pick == 7 and distinct and table.concat(pick) == table.concat(On.rollPick(pool, 7, "s")), "P15 rollPick : 7 objets différents du pool, déterministe")
local small = On.rollPick({ "A", "B", "C" }, 11, "t")
local noRepeat = #small == 11
for k = 2, #small do
	noRepeat = noRepeat and small[k] ~= small[k - 1]
end
check(noRepeat and #On.rollPick({}, 5, "u") == 0, "P16 pool plus petit : jamais deux fois le même de suite ; pool vide : rien")

------------------------------------------------------------------------------
-- D. Durées et plafonds inchangés (la scène dure autant, la révélation tombe au même instant)
------------------------------------------------------------------------------

local WithRoll, NoRoll = loadPlan(true, { UnboxItemRollDev = true }, UnboxOff), loadPlan(true, { UnboxItemRollDev = false }, UnboxOff)
check(WithRoll.itemRoll() == true and NoRoll.itemRoll() == false, "D1 plans de comparaison (DEV, avec et sans défilement)")
local TEXT = "Saw:Common,Drill:Common,Kick:Common,Hammer:Common|3|1.50|1121"
local p = WithRoll.parse(TEXT)
local same = p ~= nil
for _, info in Rarities.List do
	same = same and near(WithRoll.longest(info.Id, "Small"), NoRoll.longest(info.Id, "Small"))
		and near(WithRoll.serverMaxSeconds(info.Id, "Small"), NoRoll.serverMaxSeconds(info.Id, "Small"))
		and near(WithRoll.clientMaxSeconds(info.Id, "Small"), NoRoll.clientMaxSeconds(info.Id, "Small"))
		and near(WithRoll.revealAt(p, info.Id), NoRoll.revealAt(p, info.Id))
end
check(same, "D2 plafonds du serveur et du client, instant de révélation : identiques allumé ou coupé, toutes raretés")
check(has(PLAN, "local span = (silhouettes - 1) * New.SilhouetteStep") and has(PLAN, "return New.BurstHold + span + New.Suspense + New.Overexpose"),
	"D3 afterBurst inchangé (BurstHold + silhouettes + Suspense + Overexpose)")
local heist = src("server/Services/StoreHeistService.luau")
check(string.find(heist, "ItemRoll", 1, true) == nil and string.find(heist, "RollChoice", 1, true) == nil,
	"D4 serveur intact : résultat, RevealProtected et grâce ne lisent rien du défilement")

------------------------------------------------------------------------------
-- R. Défilement exécuté (fonctions de Reveal/Unbox sur de faux objets)
------------------------------------------------------------------------------
-- Retour de Cantin (06/12, « il faut que ça garde l'animation de base ») : le défilement a la présentation des
-- silhouettes. Les fonctions du défilement (rollModel, rollRarity, rollPosed, joltTime, cutRoll, showRollItem, stepRoll,
-- rollPose, dropRoll) et celles des silhouettes (dropSilhouette, silhouetteTop, showSilhouette) sont exécutées telles
-- quelles sur de faux objets ; leurs aides (spawnFx, flash, sound, showRarity, rollOdds…) notent ce qu'elles reçoivent.

local chunkText = body(U, "local function dropSilhouette(")
	.. body(U, "local function silhouetteTop(")
	.. body(U, "local function showSilhouette(")
	.. body(U, "local function rollModel(")
	.. body(U, "local function rollRarity(")
	.. body(U, "local function rollPosed(")
	.. body(U, "local function joltTime(")
	.. body(U, "local function cutRoll(")
	.. body(U, "local function rollLabelOf(")
	.. body(U, "local function showRollOdds(")
	.. body(U, "local function showRollItem(")
	.. body(U, "local function stepRoll(")
	.. body(U, "local function rollPose(")
	.. body(U, "local function dropRoll(")
	.. "return { showSilhouette = showSilhouette, rollModel = rollModel, showRollItem = showRollItem, stepRoll = stepRoll,"
	.. " rollPose = rollPose, dropRoll = dropRoll, joltTime = joltTime, rollLabelOf = rollLabelOf, showRollOdds = showRollOdds }\n"

-- Faux Vector3 et faux CFrame (position + angle autour de Y) : ce qu'il faut aux fonctions exécutées.
local Vm = {}
Vm.__index = Vm
local function v3(x: number?, y: number?, z: number?): any
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, Vm)
end
Vm.__add = function(p: any, q: any): any
	return v3(p.X + q.X, p.Y + q.Y, p.Z + q.Z)
end
Vm.__sub = function(p: any, q: any): any
	return v3(p.X - q.X, p.Y - q.Y, p.Z - q.Z)
end
Vm.__mul = function(p: any, q: any): any
	if type(p) == "number" then
		p, q = q, p
	end
	return v3(p.X * q, p.Y * q, p.Z * q)
end
function Vm.Lerp(p: any, q: any, f: number): any
	return p + (q - p) * f
end
local function same(p: any, q: any, eps: number?): boolean
	local e = eps or 1e-9
	return p ~= nil and q ~= nil and math.abs(p.X - q.X) <= e and math.abs(p.Y - q.Y) <= e and math.abs(p.Z - q.Z) <= e
end
local Cm = {}
Cm.__index = Cm
local function cf(pos: any, angle: number?): any
	return setmetatable({ Position = pos, angle = angle or 0 }, Cm)
end
Cm.__mul = function(p: any, q: any): any
	return cf(p.Position + q.Position, p.angle + q.angle)
end
Cm.__add = function(p: any, q: any): any
	return cf(p.Position + q, p.angle)
end

local rec: any
local function note(kind: string, fields: { [string]: any })
	fields.kind = kind
	fields.t = rec.clock
	table.insert(rec.events, fields)
end
local FOLDER = { Name = "_RevealFX" }
local function newModel(id: string): any
	local m = { Name = id, Parent = nil, destroyed = false, height = 2, scale = 1 }
	function m:PivotTo(to)
		self.cf = to
	end
	function m:Destroy()
		self.Parent = nil
		self.destroyed = true
	end
	function m:Clone()
		return newModel(self.Name)
	end
	return m
end
local stubs: { [string]: any } = {
	New = New,
	Rarities = Rarities,
	UP = v3(0, 1, 0),
	WHITE = "blanc",
	BLACK = "noir",
	Enum = { Material = { SmoothPlastic = "SmoothPlastic", Neon = "Neon" }, Font = { GothamBlack = "GothamBlack" } },
	Vector3 = { new = v3, zero = v3() },
	-- Section O (UnboxRollOdds) : billboard, textes et instances de banc.
	UnboxConfig = UnboxCfg,
	label = function(board: any, name: string): any
		return board.kids[name]
	end,
	Instance = { new = function(class: string): any
		local made = { ClassName = class, Visible = true }
		if rec then
			rec.made = (rec.made or 0) + 1
		end
		return setmetatable({}, { __index = made, __newindex = function(_, k, v)
			made[k] = v
			if k == "Parent" and type(v) == "table" and v.kids then
				v.kids[made.Name] = made
			end
		end })
	end },
	Vector2 = { new = function(x: number, y: number): any
		return { X = x, Y = y }
	end },
	UDim2 = { fromScale = function(x: number, y: number): any
		return { X = { Scale = x, Offset = 0 }, Y = { Scale = y, Offset = 0 } }
	end },
	CFrame = { new = function(p: any): any
		return cf(p, 0)
	end, Angles = function(_: number, y: number): any
		return cf(v3(), y)
	end },
	Items = { ById = {} },
	UnboxPlan = { climbs = function(): boolean
		return true
	end, climbSilhouette = function(_: any, index: number): number
		return 100 + index
	end, oddsText = OddsOn.oddsText },
	colorOf =function(rarity: string): string
		return "couleur de " .. rarity
	end,
	extents = function(model: any): any
		return v3(2, model.height, 1)
	end,
	scaleOf = function(model: any): number
		return model.scale
	end,
	scaleTo = function(model: any, scale: number)
		model.scale = scale
	end,
	asModel = function(inst: any): any
		return inst
	end,
	inert = function() end,
	block = function(_: any, color: any): any
		local m = newModel("bloc")
		m.color = color
		return m
	end,
	itemTemplate = function(): any
		return nil
	end,
	silhouetteItem = function(): any
		return nil
	end,
	blacken = function(_: any, color: any, material: any)
		note("blacken", { color = color, material = material })
	end,
	showRarity = function(_: any, rarity: string)
		note("rarity", { rarity = rarity })
	end,
	showOdds = function(_: any, value: number)
		note("odds", { value = value })
	end,
	rollOdds = function(_: any, target: number)
		note("odds", { value = target })
	end,
	spawnFx = function(_: any, name: any, at: any, top: any, color: any, emit: boolean)
		note("fx", { name = name, pos = at.Position, top = top, color = color, emit = emit })
		return nil
	end,
	flash = function(_: any, rarity: string, reveal: boolean)
		note("flash", { rarity = rarity, reveal = reveal })
	end,
	sound = function(_: any, name: any, pitch: any): any
		if name == nil then
			return nil
		end
		local s = { Name = name, stopped = false }
		function s:Stop()
			self.stopped = true
			note("stop", { name = self.Name })
		end
		function s:Destroy() end
		note("sound", { name = name, pitch = pitch, obj = s })
		return s
	end,
}
local env = setmetatable({}, { __index = function(_, k)
	local s = stubs[k]
	if s ~= nil then
		return s
	end
	return (getfenv(0) :: any)[k]
end })
local fn = assert(loadstring(chunkText, "roll Unbox")) :: any
setfenv(fn, env)
local F = fn()

local BASE = cf(v3(10, 0.5, -20), 0)
local DECOYS = { "Common", "Uncommon", "Rare" }
local function newState(roll: any, rarity: string): (any, any)
	local ids, models, byId = {}, {}, {}
	for k = 1, #roll.Times do
		local last = k == #roll.Times
		ids[k] = if last then "ITM_Gagne" else `ITM_Leurre{k}`
		models[k] = newModel(ids[k])
		byId[ids[k]] = { Rarity = if last then rarity else DECOYS[(k - 1) % #DECOYS + 1] }
	end
	stubs.Items = { ById = byId }
	local state: any = {
		ctx = { Folder = FOLDER, Rarity = rarity, ItemId = "ITM_Gagne", ItemScale = 0.5, Plan = { Odds = 1000 }, Opener = true },
		roll = roll, rollIds = ids, rollModels = models, rollIndex = 0, rollSounds = {}, rollCut = false, rollJolted = false,
		silhouette = nil, silhouetteHome = nil, silhouetteIndex = 0, silhouetteCount = math.max(Rarities.ById[rarity].Order, 1),
		base = BASE, spin = 1.25, anchor = {}, t = 0, phase = "Roll",
	}
	return state, models
end
local function rarityAt(state: any, index: number): string
	return if index >= #state.rollIds then state.ctx.Rarity else stubs.Items.ById[state.rollIds[index]].Rarity
end

local DT = 1 / 60
-- Joue la phase « Roll » image par image, comme Unbox.Step : stepRoll, puis la pose de l'objet montré (rollPose).
local function play(roll: any, rarity: string): (any, any)
	local state, models = newState(roll, rarity)
	rec = { events = {}, clock = 0, shown = {}, poses = {}, maxVisible = 0, endAt = nil }
	local last = 0
	local function frame()
		F.stepRoll(state)
		local visible = 0
		for _, m in models do
			if m.Parent ~= nil then
				visible += 1
			end
		end
		rec.maxVisible = math.max(rec.maxVisible, visible)
		if state.rollIndex ~= last then
			local m = state.silhouette
			table.insert(rec.shown, { index = state.rollIndex, t = state.t, clock = rec.clock, kind = roll.Kinds[state.rollIndex], model = m,
				pos = m and m.cf.Position, angle = m and m.cf.angle, spin = state.spin, anchor = state.anchor.CFrame.Position, home = state.silhouetteHome })
			last = state.rollIndex
		end
		local posed, shake = F.rollPose(state, roll)
		table.insert(rec.poses, { t = state.t, index = state.rollIndex, kind = roll.Kinds[state.rollIndex], posed = posed, shake = shake })
	end
	frame() -- comme Unbox.Step à l'entrée de la phase
	while state.t < roll.Window - 1e-9 do
		rec.clock += DT
		state.t += DT
		state.spin += 3 * DT
		frame()
	end
	rec.endAt = state.t -- Unbox.Step passe ici à Overexpose (même instant que la fin des silhouettes)
	return state, models
end
local function eventsOf(kind: string, name: string?): { any }
	local out = {}
	for _, e in rec.events do
		if e.kind == kind and (name == nil or e.name == name) then
			table.insert(out, e)
		end
	end
	return out
end
local function at(list: { any }, t: number): { any }
	local out = {}
	for _, e in list do
		if math.abs(e.t - t) <= 1e-9 then
			table.insert(out, e)
		end
	end
	return out
end

local FX = New.Fx
local half = v3(0, 1, 0) -- milieu d'un faux objet de 2 studs de haut
local topAnchor = BASE.Position + v3(0, 2 - New.OddsBelowTop, 0)

-- Normal, Légendaire (fenêtre 2,4 s).
local wLeg = On.rollWindow(Rarities.ById.Legendary.Order, nil)
local rn = On.roll(wLeg, false)
local sn, mn = play(rn, "Legendary")
check(rec.maxVisible == 1 and #rec.shown == #rn.Times, `R1 normal : un seul objet visible à la fois (au plus {rec.maxVisible}), {#rec.shown} objets montrés`)
local lastShown = rec.shown[#rec.shown]
check(sn.rollIndex == #rn.Times and sn.silhouette == mn[#mn] and mn[#mn].Name == "ITM_Gagne" and mn[#mn].Parent == FOLDER
	and lastShown.kind == "Real" and lastShown.angle == 0, "R2 normal : le dernier montré est l'objet gagné, posé sans tourner (comme la dernière silhouette)")
local placed, spun = true, true
for _, s in rec.shown do
	placed = placed and same(s.pos, BASE.Position) and s.home == BASE and same(s.anchor, topAnchor)
	if s.kind ~= "Real" then
		spun = spun and s.angle == s.spin and s.angle ~= 0
	end
end
check(placed, "R3 chaque objet est posé à la place des silhouettes (state.base, plus au-dessus du colis), même ancre du billboard")
check(spun, "R4 les objets du défilement tournent comme les silhouettes (state.spin)")
local snd = eventsOf("sound")
local sil = eventsOf("sound", New.SilhouetteSound)
local pitchOk = #sil == #rn.Times and #snd == #rn.Times + 1
for k, e in sil do
	pitchOk = pitchOk and near(e.pitch, 1 + 0.06 * (k - 1), 1e-9)
end
local sus = eventsOf("sound", New.SuspenseSound)
check(pitchOk and #sus == 1 and near(sus[1].t, lastShown.clock, 1e-9) and #eventsOf("stop") == 0,
	"R5 normal : sons des silhouettes (SilhouetteSound + 6 % par objet, SuspenseSound à l'objet gagné), rien d'autre, aucune coupure")
check(near(rec.endAt, wLeg, DT + 1e-9), `R6 normal : fin de la phase à {wLeg} s (comme les silhouettes)`)
local fxOk = #eventsOf("fx") == 2 * #rn.Times and #eventsOf("flash") == #rn.Times
for _, s in rec.shown do
	local fx = at(eventsOf("fx"), s.clock)
	local fl = at(eventsOf("flash"), s.clock)
	local want = "couleur de " .. rarityAt(sn, s.index)
	fxOk = fxOk and #fx == 2 and fx[1].name == FX.Silhouette and fx[2].name == FX.Puff and same(fx[1].pos, BASE.Position + half) and same(fx[2].pos, BASE.Position + half)
		and fx[1].color == want and fx[2].color == want and fx[1].emit == true and fx[2].emit == true and fx[1].top == nil
		and #fl == 1 and fl[1].rarity == rarityAt(sn, s.index) and fl[1].reveal == false
end
check(fxOk, "R7 à chaque objet : FX_Unbox_Silhouette + FX_Unbox_Puff au milieu de l'objet, à la couleur de sa rareté, zoom et bords (flash)")
local timesOk = true
for _, s in rec.shown do
	timesOk = timesOk and s.t + 1e-9 >= rn.Times[s.index] and s.t < rn.Times[s.index] + DT + 1e-9
end
check(timesOk and near(rn.Times[1], 0, 1e-9), "R8 chaque objet à son instant (à une image près), le premier dès le début de la phase")
local poseOk, shook, grew = true, false, true
for _, p in rec.poses do
	if p.kind == "Real" then
		local bound = New.SilhouetteShake * math.clamp((p.t - rn.RealAt) / (rn.Window - rn.RealAt), 0, 1) + 1e-9
		poseOk = poseOk and p.posed == true and p.shake.Y == 0 and math.abs(p.shake.X) <= bound and math.abs(p.shake.Z) <= bound
		shook = shook or p.shake.X ~= 0 or p.shake.Z ~= 0
		grew = grew and bound <= New.SilhouetteShake + 1e-9
	elseif p.kind == "Roll" then
		poseOk = poseOk and p.posed == false and same(p.shake, v3())
	end
end
check(poseOk and shook and grew, "R9 l'objet gagné tremble de plus en plus (SilhouetteShake au plus), les autres tournent sans trembler")
check(#eventsOf("rarity") == 0 and #eventsOf("odds") == 0 and #eventsOf("blacken") == 0,
	"R10 pendant le défilement : ni nom de rareté, ni cote, ni objet noirci (couleurs gardées)")
sn.phase = "Overexpose"
local posedAfter, shakeAfter = F.rollPose(sn, rn)
check(posedAfter == true and same(shakeAfter, v3()), "R11 surexposition : l'objet gagné reste posé, immobile (comme la dernière silhouette)")

-- Feinte, Légendaire, 3 objets après.
local rf = On.roll(wLeg, true, 3)
local sf, mf = play(rf, "Legendary")
local jt = F.joltTime(rf)
local feintShown, realShown
for _, s in rec.shown do
	if s.kind == "Feint" then
		feintShown = s
	elseif s.kind == "Real" then
		realShown = s
	end
end
check(rec.maxVisible == 1 and mf[#mf].Name == "ITM_Gagne" and sf.silhouette == mf[#mf] and realShown ~= nil and realShown.angle == 0,
	"R12 feinte : un seul visible, finit sur l'objet gagné")
check(feintShown ~= nil and feintShown.index == rf.Count and feintShown.angle == 0 and same(feintShown.pos, BASE.Position),
	"R13 feinte : l'objet de la feinte est posé à la place des silhouettes, sans tourner (comme l'objet gagné)")
local stops = eventsOf("stop")
local cutOk = #stops == rf.Count and sf.rollCut == true and #sf.rollSounds == 0
for _, e in stops do
	cutOk = cutOk and e.name == New.SilhouetteSound and near(e.t, feintShown.clock, 1e-9)
end
check(cutOk, `R14 feinte : à la pose, les sons des {rf.Count} objets déjà passés se coupent net`)
local joltSnd = eventsOf("sound", R.JoltSound)
local joltAt = if #joltSnd == 1 then joltSnd[1].t else -1
local silent = true
for _, e in eventsOf("sound") do
	silent = silent and not (e.t > feintShown.clock + 1e-9 and e.t < joltAt - 1e-9)
end
check(#joltSnd == 1 and near(joltAt, rf.JoltAt - jt, DT + 1e-9) and joltAt >= rf.JoltAt - jt - 1e-9 and silent and sf.rollJolted == true,
	`R15 feinte : silence pendant la pause, puis le sursaut à {string.format("%.2f", rf.JoltAt - jt)} s ({R.JoltSound})`)
local joltFx, joltFlash = at(eventsOf("fx"), joltAt), at(eventsOf("flash"), joltAt)
local feintRarity = rarityAt(sf, rf.Count)
check(#joltFx == 1 and joltFx[1].name == FX.Puff and same(joltFx[1].pos, BASE.Position + half) and joltFx[1].color == "couleur de " .. feintRarity
	and #joltFlash == 1 and joltFlash[1].rarity == feintRarity and joltFlash[1].reveal == false
	and #eventsOf("fx", FX.Puff) == #rf.Times + 1 and #eventsOf("fx", FX.Silhouette) == #rf.Times and #eventsOf("flash") == #rf.Times + 1,
	"R16 sursaut : un FX_Unbox_Puff sur l'objet posé et un coup de caméra (zoom et bords, comme à un UPGRADE!)")
local hopOk, top, before, after = true, 0, true, 0
for _, p in rec.poses do
	if p.kind == "Feint" then
		hopOk = hopOk and p.posed == true and p.shake.X == 0 and p.shake.Z == 0 and p.shake.Y >= 0
		top = math.max(top, p.shake.Y)
		if p.t < rf.JoltAt - jt - 1e-9 then
			before = before and p.shake.Y == 0
		end
	elseif p.kind == "After" then
		after += 1
		hopOk = hopOk and p.posed == false and same(p.shake, v3())
	end
end
check(hopOk and before and top > 0.8 * R.JoltHop and top <= R.JoltHop + 1e-9 and after > 0 and near(jt, math.min(R.JoltTime, rf.Pause / 2), 1e-9),
	`R17 sursaut : l'objet posé reste immobile, puis monte de {string.format("%.2f", top)} studs et retombe en {jt} s, à la fin de sa pause`)
local afterCount, afterOk = 0, true
for _, s in rec.shown do
	if s.kind == "After" then
		afterCount += 1
		afterOk = afterOk and s.t >= rf.JoltAt - 1e-9 and s.angle == s.spin and same(s.pos, BASE.Position)
	end
end
local silF = eventsOf("sound", New.SilhouetteSound)
local kept = #silF == #rf.Times
for k, e in silF do
	kept = kept and near(e.pitch, 1 + 0.06 * (k - 1), 1e-9) and (k <= rf.Count) == e.obj.stopped
end
check(afterCount == 3 and afterOk and kept and #eventsOf("sound", New.SuspenseSound) == 1,
	"R18 feinte : 3 objets rapides après le sursaut (leurs sons ne sont pas coupés), puis l'objet gagné et son suspense")
check(near(rec.endAt, wLeg, DT + 1e-9) and #eventsOf("rarity") == 0 and #eventsOf("odds") == 0, "R19 feinte : même fin de phase, ni rareté ni cote")
F.dropRoll(sf)
local allGone = sf.silhouette == nil and #sf.rollModels == 0 and #sf.rollSounds == 0
for _, m in mf do
	allGone = allGone and m.destroyed
end
check(allGone, "R20 dropRoll : toutes les copies retirées, plus d'objet montré")

-- Commun (0,6 s), feinte imposée : tout accéléré, toujours dans le temps.
local rc = On.roll(On.rollWindow(1, nil), true, 2)
local sc = play(rc, "Common")
check(rec.maxVisible == 1 and near(rec.endAt, New.Suspense, DT + 1e-9) and rec.shown[#rec.shown].kind == "Real",
	`R21 Commun, feinte : {#rc.Times} objets en {New.Suspense} s (×{string.format("%.2f", rc.Factor)}), finit sur l'objet gagné`)
local feintC
for _, s in rec.shown do
	if s.kind == "Feint" then
		feintC = s
	end
end
local joltC = eventsOf("sound", R.JoltSound)
local jtC = F.joltTime(rc)
check(feintC ~= nil and #joltC == 1 and near(rc.Pause, 0.3, 1e-9) and jtC <= rc.Pause / 2 + 1e-9
	and near(joltC[1].t - feintC.clock, rc.Pause - jtC, DT + 1e-9) and #eventsOf("stop") == rc.Count and sc.rollJolted == true,
	`R22 Commun, feinte : objet posé {string.format("%.2f", rc.Pause)} s (sons coupés), dont le sursaut de {jtC} s à la fin`)

-- Tailles des copies (rollModel) : celles des silhouettes.
stubs.itemTemplate = function(): any
	return newModel("ITM_Modele")
end
local ctxM = { ItemScale = 0.5 }
local sizes = true
for index = 1, 10 do
	local m = F.rollModel(ctxM, "ITM_X", "Rare", index, false)
	sizes = sizes and near(m.scale, New.SilhouetteFit * (1 + New.SilhouetteGrow * (index - 1)) / 2, 1e-9) and m.Name == "UnboxRollItem"
end
local won = F.rollModel(ctxM, "ITM_X", "Rare", 9, true)
check(sizes and near(won.scale, 0.5, 1e-9), "R23 tailles des silhouettes : SilhouetteFit, + SilhouetteGrow par objet ; l'objet gagné à sa taille de révélation (ItemScale)")
stubs.itemTemplate = function(): any
	return nil
end
local blockM = F.rollModel(ctxM, "ITM_SansModele", "Rare", 1, false)
check(blockM.color == "couleur de Rare" and #eventsOf("blacken") == 0, "R24 objet sans modèle : un bloc à la couleur de sa rareté ; aucune copie noircie")

------------------------------------------------------------------------------
-- S. Même présentation que les silhouettes (showSilhouette exécutée à côté de showRollItem)
------------------------------------------------------------------------------

local COUNT = Rarities.ById.Legendary.Order
local function showBase(index: number): (any, { any })
	local state: any = { ctx = { Folder = FOLDER, Rarity = "Legendary", ItemId = "ITM_Gagne", ItemScale = 0.5, Plan = { Odds = 1000 } }, shadows = nil,
		silhouette = nil, silhouetteIndex = 0, silhouetteCount = COUNT, silhouetteHome = nil, base = BASE, spin = 1.25, anchor = {}, counterHidden = true }
	rec = { events = {}, clock = 0 }
	F.showSilhouette(state, index)
	return state, rec.events
end
local function showRoll(index: number): (any, { any })
	local state = newState(rn, "Legendary")
	rec = { events = {}, clock = 0 }
	F.showRollItem(state, index)
	return state, rec.events
end
local function pick(events: { any }, kind: string): { any }
	local out = {}
	for _, e in events do
		if e.kind == kind then
			table.insert(out, e)
		end
	end
	return out
end
-- Compare la silhouette `i` et l'objet `j` du défilement : place, angle, ancre, effets, zoom et bords, sons.
local function alike(i: number, j: number): (boolean, any, any)
	local sb, eb = showBase(i)
	local sr, er = showRoll(j)
	local fb, fr = pick(eb, "fx"), pick(er, "fx")
	local ok = sb.silhouette ~= nil and sr.silhouette ~= nil and sb.silhouette.Parent == FOLDER and sr.silhouette.Parent == FOLDER
		and same(sb.silhouette.cf.Position, sr.silhouette.cf.Position) and sb.silhouette.cf.angle == sr.silhouette.cf.angle
		and sb.silhouetteHome == sr.silhouetteHome and same(sb.anchor.CFrame.Position, sr.anchor.CFrame.Position)
		and #fb == 2 and #fr == 2
	for k = 1, 2 do
		ok = ok and fb[k] ~= nil and fr[k] ~= nil and fb[k].name == fr[k].name and same(fb[k].pos, fr[k].pos) and fb[k].emit == fr[k].emit and fb[k].top == fr[k].top
	end
	local lb, lr = pick(eb, "flash"), pick(er, "flash")
	ok = ok and #lb == 1 and #lr == 1 and lb[1].reveal == lr[1].reveal
	local ob, orr = pick(eb, "sound"), pick(er, "sound")
	ok = ok and #ob == #orr
	for k = 1, #ob do
		ok = ok and orr[k] ~= nil and ob[k].name == orr[k].name
	end
	return ok, { fx = fb, flash = lb, sound = ob, all = eb }, { fx = fr, flash = lr, sound = orr, all = er }
end
for k = 1, COUNT - 1 do
	local ok, b, r = alike(k, k)
	check(ok and near(b.sound[1].pitch, r.sound[1].pitch, 1e-9) and #b.sound == 1,
		`S1 objet {k} : même place, même rotation, même ancre, mêmes effets, zoom, bords et son que la silhouette {k}`)
	check(#pick(b.all, "blacken") == 1 and #pick(b.all, "rarity") == 1 and #pick(b.all, "odds") == 1
		and #pick(r.all, "blacken") == 0 and #pick(r.all, "rarity") == 0 and #pick(r.all, "odds") == 0,
		`S2 objet {k} : seules différences, pas noirci, ni nom de rareté ni cote (la silhouette {k} : noire, rareté, cote)`)
end
local okLast, bl, rl = alike(COUNT, #rn.Times)
check(okLast and #bl.sound == 2 and bl.sound[2].name == New.SuspenseSound and bl.fx[1].color == rl.fx[1].color and bl.fx[2].color == rl.fx[2].color
	and bl.flash[1].rarity == rl.flash[1].rarity and rl.flash[1].rarity == "Legendary",
	"S3 objet gagné : posé comme la dernière silhouette (sans tourner), mêmes effets à la couleur de la rareté gagnée, suspense")
check(near(bl.sound[1].pitch, 1 + 0.06 * (COUNT - 1), 1e-9) and near(rl.sound[1].pitch, 1 + 0.06 * (#rn.Times - 1), 1e-9),
	"S4 son de plus en plus aigu : + 6 % par objet, comme par silhouette")
rec = { events = {}, clock = 0 }

------------------------------------------------------------------------------
-- C. RollChoice (choix local de l'admin)
------------------------------------------------------------------------------

local RC = (assert(loadstring(src("client/Controllers/Reveal/RollChoice.luau"), "RollChoice")) :: any)()
check(RC.Get() == "Natural" and RC.Forced() == nil, "C1 par défaut : tirage naturel")
check(RC.Set("Feint") and RC.Forced() == "Feint" and RC.Set("Normal") and RC.Forced() == "Normal", "C2 Feint, Normal imposés")
check(RC.Set("Banane") == false and RC.Forced() == "Normal" and RC.Set("Natural") and RC.Forced() == nil, "C3 nom inconnu refusé ; Natural : le tirage")


------------------------------------------------------------------------------
-- T. Textes (branchements)
------------------------------------------------------------------------------

local setup = body(U, "local function setupRoll(")
check(string.find(setup, "if not UnboxPlan.itemRoll() or not storeShelf(ctx) then\n\t\treturn", 1, true) ~= nil, "T1 coupé ou pas un rayon de magasin PNJ : rien (les silhouettes)")
check(string.find(setup, "UnboxPlan.roll(UnboxPlan.rollWindow(state.silhouetteCount, state.silhouetteStep), feint, after)", 1, true) ~= nil
	and string.find(setup, "table.insert(ids, ctx.ItemId)", 1, true) ~= nil, "T2 fenêtre = phase des silhouettes de la scène ; dernier objet = ctx.ItemId (le serveur)")
check(string.find(setup, "if ctx.Opener and RollChoice then", 1, true) ~= nil, "T3 variante imposée seulement aux ouvertures de l'admin lui-même")
local shelf = body(U, "local function storeShelf(")
check(string.find(shelf, "CollectionService:HasTag(store, NPC_STORE_TAG)", 1, true) ~= nil and has(U, "local NPC_STORE_TAG = \"NPCStore\"")
	and string.find(shelf, "ctx.ShelfBox == nil", 1, true) ~= nil, "T4 seulement un colis de rayon d'un magasin PNJ")
local pool = body(U, "local function rollPool(")
check(string.find(pool, "for z = 1, math.max(zone - 1, 1) do", 1, true) ~= nil and string.find(pool, "item.Id ~= ctx.ItemId", 1, true) ~= nil
	and string.find(pool, "itemTemplate(item.Id) ~= nil", 1, true) ~= nil, "T5 zones d'avant (zone 1 : la zone 1), jamais l'objet gagné, modèles ITM_ seulement")
local step2 = body(U, "function Unbox.Step(")
check(string.find(step2, "if state.t >= New.BurstHold and state.roll then", 1, true) ~= nil
	and string.find(step2, "elseif state.t >= New.BurstHold then\n\t\t\tdropTool(state)\n\t\t\tstate.phase = \"Silhouettes\"", 1, true) ~= nil,
	"T6 Burst : le défilement si son plan existe, sinon les silhouettes d'avant")
check(string.find(step2, "if roll == nil or state.t >= roll.Window - 1e-9 then", 1, true) ~= nil and string.find(step2, "state.phase = \"Overexpose\"", 1, true) ~= nil
	and string.find(step2, "if state.t >= New.Overexpose then\n\t\t\ttable.insert(state.events, \"Reveal\")", 1, true) ~= nil,
	"T7 fin du défilement à la fin de sa fenêtre, puis la surexposition et la révélation d'avant")
check(string.find(step2, "state.counterHidden = true", 1, true) ~= nil, "T8 ni cote ni compteur pendant le défilement (ils reviennent à la révélation)")

-- Retour de Cantin (06/12, « il faut que ça garde l'animation de base ») : le colis, la surexposition, la pose.
local function count(text: string, needle: string): number
	local n, from = 0, 1
	while true do
		local a, b = string.find(text, needle, from, true)
		if a == nil then
			return n
		end
		n += 1
		from = (b :: number) + 1
	end
end
local burstBody = body(U, "local function burst(")
check(string.find(burstBody, "\n\tdropBox(state)\n\tlocal climbs = UnboxPlan.climbs()", 1, true) ~= nil and string.find(burstBody, "state.roll", 1, true) == nil,
	"T9 le colis disparaît à l'éclatement, avec ou sans défilement (comme avant)")
local poseBody = body(U, "local function poseBox(")
check(string.find(poseBody, "Roll", 1, true) == nil and string.find(poseBody, "roll", 1, true) == nil and not has(U, "rollLift")
	and string.find(poseBody, "\n\tstate.anchor.CFrame = CFrame.new(pivot.Position + UP * math.max(state.boxHeight * state.tierScale - New.OddsBelowTop, 0))\nend", 1, true) ~= nil,
	"T15 poseBox comme avant : le colis ne tremble plus et ne tressaute plus pour le défilement, plus de rollLift")
check(count(step2, "blacken(silhouette, WHITE, Enum.Material.Neon)") == 2
	and count(step2, "spawnFx(state, New.Fx.Overexpose, CFrame.new(state.base.Position:Lerp(silhouetteTop(state), 0.5)), nil, colorOf(state.ctx.Rarity), true)") == 2,
	"T16 surexposition : l'objet gagné tout blanc et FX_Unbox_Overexpose, les mêmes lignes que pour la dernière silhouette")
check(string.find(step2, "posed, shake = rollPose(state, roll)", 1, true) ~= nil
	and string.find(step2, "silhouette:PivotTo((state.silhouetteHome + shake) * CFrame.Angles(0, angle, 0))", 1, true) ~= nil
	and string.find(step2, "elseif state.phase == \"Silhouettes\" and posed then\n\t\t\tlocal amplitude = New.SilhouetteShake * math.min(state.t / New.Suspense, 1)", 1, true) ~= nil,
	"T17 pose à chaque image : la même ligne que les silhouettes (rotation, tremblement), le défilement par rollPose")
local showRoll2 = body(U, "local function showRollItem(")
local showSil = body(U, "local function showSilhouette(")
local shared = true
for _, line in {
	"state.silhouetteHome = state.base",
	"model.Parent = ",
	"state.silhouette = model",
	"local top = silhouetteTop(state)",
	"local center = state.base.Position:Lerp(top, 0.5)",
	"state.anchor.CFrame = CFrame.new(top - UP * New.OddsBelowTop)",
	"spawnFx(state, New.Fx.Silhouette, CFrame.new(center), nil, color, true)",
	"spawnFx(state, New.Fx.Puff, CFrame.new(center), nil, color, true)",
	"flash(state, rarity, false)",
	"sound(state, New.SuspenseSound)",
} do
	shared = shared and string.find(showRoll2, line, 1, true) ~= nil and string.find(showSil, line, 1, true) ~= nil
end
check(shared, "T18 showRollItem reprend les lignes de showSilhouette (place, ancre, effets, zoom et bords, suspense)")
-- Cantin 09/12 (UnboxRollOdds) : la seule cote permise est le « 1 IN N » du défilement (showRollOdds, section O), sans
-- compteur (ni showOdds, ni rollOdds, ni oddsLabel).
local showRollNoOdds, oddsCalls = string.gsub(showRoll2, "\n\tshowRollOdds%(state, index%)[^\n]*", "")
check(oddsCalls == 1 and string.find(showRollNoOdds, "blacken(", 1, true) == nil and string.find(showRollNoOdds, "showRarity(", 1, true) == nil
	and string.find(showRollNoOdds, "Odds(", 1, true) == nil and string.find(showRollNoOdds, "oddsLabel", 1, true) == nil,
	"T19 showRollItem : ni noir, ni nom de rareté, ni compteur ; le « 1 IN N » du défilement seul (showRollOdds)")
check(string.find(showSil, "state.roll", 1, true) == nil and string.find(showSil, "ItemRoll", 1, true) == nil,
	"T20 showSilhouette ne lit rien du défilement (coupé : l'animation de base, inchangée)")
local stepRollBody = body(U, "local function stepRoll(")
check(string.find(stepRollBody, "reactNow", 1, true) == nil and string.find(stepRollBody, "spawnFx(state, New.Fx.Puff, CFrame.new(center), nil, colorOf(rarity), true)", 1, true) ~= nil
	and string.find(stepRollBody, "flash(state, rarity, false)", 1, true) ~= nil and string.find(stepRollBody, "sound(state, New.ItemRoll.JoltSound)", 1, true) ~= nil,
	"T21 feinte : plus de colis qui tressaute ; sursaut de l'objet posé avec FX_Unbox_Puff, coup de caméra (flash) et son")
check(not has(U, "rollFoot") and not has(U, "startRollRun") and not has(U, "rollShownT") and not has(U, "ItemRoll.Tremble") and not has(U, "ItemRoll.Fit")
	and not has(U, "ItemRoll.Above") and not has(U, "local R = New.ItemRoll") and not has(U, "RunSound"),
	"T22 retirés : objet au-dessus du colis, petit saut à chaque objet, tremblement du colis, tics et son en boucle du défilement")
check(string.find(step2, "showOdds(state, math.max(state.odds, UnboxPlan.climbSilhouette(state.ctx.Plan, count, count)))", 1, true) ~= nil,
	"T23 fin du défilement : la cote cachée prend la valeur où la dernière silhouette l'aurait laissée (révélation comme avant)")

local onReveal = body(U, "function Unbox.OnReveal(")
check(string.find(onReveal, "dropRoll(state)", 1, true) ~= nil and string.find(onReveal, "state.oddsTo = math.max(ctx.Plan.Odds, 1)", 1, true) ~= nil
	and string.find(onReveal, "dropBox(state)", 1, true) ~= nil and string.find(onReveal, "dropSilhouette(state)", 1, true) ~= nil,
	"T10 révélation : objets retirés, cote finale du serveur inchangée")
check(string.find(body(U, "function Unbox.Destroy("), "dropRoll(state)", 1, true) ~= nil, "T11 fin de scène : copies retirées")
check(has(U, "state.climbTime = math.max(UnboxPlan.movesTime(state.moves) - first + state.chargeTime, New.OddsRoll)"),
	"T12 compteur de luck : montée jusqu'à la fin de la charge, valeur finale inchangée")
local admin = src("client/Controllers/AdminController.luau")
local rollBlock = string.match(admin, "if rollSection%(gui%) then(.-)\n\tend\n") or ""
check(rollBlock ~= "" and string.find(rollBlock, "send(", 1, true) == nil and string.find(rollBlock, "choice.Set(info.mode)", 1, true) ~= nil,
	"T13 panneau admin : choix local (RollChoice), aucune commande envoyée au serveur")
check(string.find(body("client/Controllers/AdminController.luau", "local function rollAllowed("), "if not (dev or IS_STUDIO) then", 1, true) ~= nil,
	"T14 RollSection seulement dans le jeu DEV ou en Studio, interrupteur allumé")

------------------------------------------------------------------------------
-- G. Règle Slow coupée = l'arbre d'avant, chiffre à chiffre (empreintes prises sur 695830a4, avant la règle)
------------------------------------------------------------------------------
-- Par rareté : normal, feinte 2, feinte 3 (objets, Count, Window, Factor, Pause, RealAt, FirstHold, FeintAt, JoltAt,
-- somme des instants pondérée, sortes), puis trois plafonds (longest Small, serveur Large 5 actions, client Colossal 3).

local function fingerprint(P: any): { string }
	local parts = {}
	for _, info in Rarities.List do
		local w = P.rollWindow(math.max(info.Order, 1), nil)
		for _, v in { { false, 0 }, { true, 2 }, { true, 3 } } do
			local x = P.roll(w, v[1], v[2])
			local s = 0
			for k, t in x.Times do
				s += t * k
			end
			table.insert(parts, string.format("%s%d:%d/%d/%.9f/%.9f/%.9f/%.9f/%.9f/%.9f/%.9f/%.9f/%s", info.Id, v[2], #x.Times, x.Count, x.Window, x.Factor, x.Pause,
				x.RealAt, x.FirstHold, x.FeintAt or -1, x.JoltAt or -1, s, table.concat(x.Kinds, "")))
		end
		table.insert(parts, string.format("%s:%.9f/%.9f/%.9f", info.Id, P.longest(info.Id, "Small"), P.serverMaxSeconds(info.Id, "Large", 5), P.clientMaxSeconds(info.Id, "Colossal", 3)))
	end
	return parts
end
-- Cantin 09/12 (Land 0,4 et FeintPause 0,7, doublés) : les plans de la règle coupée changent avec eux ; empreintes
-- recalculées par le code (UnboxPlan.roll) puis vérifiées à la main sur Légendaire normal (RealAt 2,4 − 0,4 = 2,0 ;
-- FirstHold 0,759 − 0,2 ; somme pondérée − 0,2 × 35) et Mythique feinte 2 (FeintAt 2,45 − 2 × 0,09 − 0,7 = 1,57 ;
-- JoltAt 2,27 ; FirstHold 0,679 − 0,55). Les plafonds (longest, serveur, client) ne bougent pas.
local GOLD = {
	"Common0:4/4/0.600000000/0.591511769/0.000000000/0.363395292/0.000000000/-1.000000000/-1.000000000/2.762626401/RollRollRollReal",
	"Common2:7/4/0.600000000/0.251182639/0.300000000/0.499526945/0.000000000/0.154314070/0.454314070/9.802918067/RollRollRollFeintAfterAfterReal",
	"Common3:8/4/0.600000000/0.233581178/0.300000000/0.506567529/0.000000000/0.143500611/0.443500611/13.546926663/RollRollRollFeintAfterAfterAfterReal",
	"Common:22.398500000/27.398500000/22.919500000",
	"Uncommon0:4/4/1.050000000/1.000000000/0.000000000/0.650000000/0.035649938/-1.000000000/-1.000000000/4.991299875/RollRollRollReal",
	"Uncommon2:7/4/1.050000000/0.439569617/0.525000000/0.874172153/0.000000000/0.270049622/0.795049622/17.155106617/RollRollRollFeintAfterAfterReal",
	"Uncommon3:8/4/1.050000000/0.408767061/0.525000000/0.886493176/0.000000000/0.251126069/0.776126069/23.707121660/RollRollRollFeintAfterAfterAfterReal",
	"Uncommon:25.338000000/27.848500000/23.369500000",
	"Rare0:6/6/1.500000000/1.000000000/0.000000000/1.100000000/0.072185630/-1.000000000/-1.000000000/17.908616173/RollRollRollRollRollReal",
	"Rare2:7/4/1.500000000/0.669820369/0.700000000/1.232071852/0.000000000/0.411504186/1.111504186/24.341114846/RollRollRollFeintAfterAfterReal",
	"Rare3:8/4/1.500000000/0.622883140/0.700000000/1.250846744/0.000000000/0.382668296/1.082668296/33.525137768/RollRollRollFeintAfterAfterAfterReal",
	"Rare:28.277500000/28.298500000/23.819500000",
	"Epic0:8/8/1.950000000/1.000000000/0.000000000/1.550000000/0.109084860/-1.000000000/-1.000000000/43.456070091/RollRollRollRollRollRollRollReal",
	"Epic2:7/4/1.950000000/1.000000000/0.700000000/1.550000000/0.055649938/0.670000000/1.370000000/31.631299875/RollRollRollFeintAfterAfterReal",
	"Epic3:8/4/1.950000000/0.973254907/0.700000000/1.560698037/0.000000000/0.597919213/1.297919213/42.145527762/RollRollRollFeintAfterAfterAfterReal",
	"Epic:31.217000000/28.748500000/24.269500000",
	"Legendary0:8/8/2.400000000/1.000000000/0.000000000/2.000000000/0.559084860/-1.000000000/-1.000000000/59.206070091/RollRollRollRollRollRollRollReal",
	"Legendary2:9/6/2.400000000/1.000000000/0.700000000/2.000000000/0.092185630/1.120000000/1.820000000/64.328616173/RollRollRollRollRollFeintAfterAfterReal",
	"Legendary3:10/6/2.400000000/1.000000000/0.700000000/2.000000000/0.002185630/1.030000000/1.730000000/80.368616173/RollRollRollRollRollFeintAfterAfterAfterReal",
	"Legendary:34.156500000/29.198500000/24.719500000",
	"Mythic0:8/8/2.850000000/1.000000000/0.000000000/2.450000000/1.009084860/-1.000000000/-1.000000000/74.956070091/RollRollRollRollRollRollRollReal",
	"Mythic2:11/8/2.850000000/1.000000000/0.700000000/2.450000000/0.129084860/1.570000000/2.270000000/115.136070091/RollRollRollRollRollRollRollFeintAfterAfterReal",
	"Mythic3:12/8/2.850000000/1.000000000/0.700000000/2.450000000/0.039084860/1.480000000/2.180000000/138.686070091/RollRollRollRollRollRollRollFeintAfterAfterAfterReal",
	"Mythic:37.096000000/29.648500000/25.169500000",
	"Secret0:8/8/3.300000000/1.000000000/0.000000000/2.900000000/1.459084860/-1.000000000/-1.000000000/90.706070091/RollRollRollRollRollRollRollReal",
	"Secret2:11/8/3.300000000/1.000000000/0.700000000/2.900000000/0.579084860/2.020000000/2.720000000/144.386070091/RollRollRollRollRollRollRollFeintAfterAfterReal",
	"Secret3:12/8/3.300000000/1.000000000/0.700000000/2.900000000/0.489084860/1.930000000/2.630000000/173.336070091/RollRollRollRollRollRollRollFeintAfterAfterAfterReal",
	"Secret:40.035500000/30.098500000/25.619500000",
	"Divine0:8/8/3.750000000/1.000000000/0.000000000/3.350000000/1.909084860/-1.000000000/-1.000000000/106.456070091/RollRollRollRollRollRollRollReal",
	"Divine2:11/8/3.750000000/1.000000000/0.700000000/3.350000000/1.029084860/2.470000000/3.170000000/173.636070091/RollRollRollRollRollRollRollFeintAfterAfterReal",
	"Divine3:12/8/3.750000000/1.000000000/0.700000000/3.350000000/0.939084860/2.380000000/3.080000000/207.986070091/RollRollRollRollRollRollRollFeintAfterAfterAfterReal",
	"Divine:42.975000000/30.548500000/26.069500000",
}
check(UnboxCfg.New.ItemRoll.Slow.Enabled == true and UnboxOff.New.ItemRoll.Slow.Enabled == false and Slow.rollSlow() == true and On.rollSlow() == false,
	"G1 Slow.Enabled : allumé dans la vraie Config, coupé dans la Config relue (UnboxPlan.rollSlow)")
-- Cantin 10/12 (Land 0,33, FeintPause 0,58 : 20 % plus rapides) : les empreintes ci-dessus restent celles de l'arbre
-- d'avant (Land 0,4, FeintPause 0,7 du 09/12) ; le plan comparé est la règle coupée avec ces deux valeurs remises dans
-- la Config relue. Les valeurs de la vraie Config sont couvertes par P, D, R, S et L, qui les lisent.
local UnboxGold = unboxWith(function(text: string): string
	local t = swap(text, SLOW_ON, "Enabled = false,")
	local n1, n2
	t, n1 = string.gsub(t, "(\n\t+Land = )[%d%.]+,", function(a: string): string
		return a .. "0.4,"
	end)
	t, n2 = string.gsub(t, "(\n\t+FeintPause = )[%d%.]+,", function(a: string): string
		return a .. "0.7,"
	end)
	assert(n1 == 1 and n2 == 1, "Land ou FeintPause : une seule ligne attendue dans Config/Unbox")
	return t
end)
local printed = fingerprint(loadPlan(true, nil, UnboxGold))
local goldOk = #printed == #GOLD
for k, line in GOLD do
	if printed[k] ~= line then
		goldOk = false
		if VERBOSE then
			print(`     attendu {line}\n     obtenu  {tostring(printed[k])}`)
		end
	end
end
check(goldOk, `G2 règle coupée : les {#GOLD} empreintes de l'arbre d'avant (plans du défilement de chaque rareté et plafonds), chiffre à chiffre`)
local offExtra = true
for _, info in Rarities.List do
	local w = On.rollWindow(math.max(info.Order, 1), nil)
	offExtra = offExtra and On.roll(w, true, 3).Extra == 0 and On.roll(w, false).Extra == 0 and On.roll(w, false).Window == w
		and On.rollExtra(w, true, 3) == 0 and On.rollExtraMax(w) == 0
end
check(offExtra, "G3 règle coupée : Window = la fenêtre des silhouettes, Extra 0, rollExtra 0, toutes raretés")

------------------------------------------------------------------------------
-- L. Règle Slow allumée (V0 Cantin 07/12 : 8 objets lisibles, la phase s'allonge là où il le faut)
------------------------------------------------------------------------------

local SL = R.Slow
check(type(SL) == "table" and SL.Enabled == true and SL.FirstInterval > SL.MinInterval and SL.MinInterval > R.LastInterval and SL.Squeeze == false and Slow.rollSlow() == true
	and UnboxSqueeze.New.ItemRoll.Slow.Squeeze == true and has("shared/Config/Unbox.luau", SQUEEZE_REAL)
	and has("shared/Config/Unbox.luau", "V0 Cantin 07/12") and R.Count == 8 and near(R.FirstInterval, 0.32) and near(R.LastInterval, 0.09) and R.MinCount == 4,
	"L1 New.ItemRoll.Slow : bloc « V0 Cantin 07/12 », premier et minimum lus dans la Config (FirstInterval > MinInterval > 0,09 s ; Cantin 09/12 : doublés, 10/12 : 20 % plus rapides), Squeeze coupé (variante allumée testée ici) ; réglages d'avant gardés (0,32, 0,09, MinCount) pour la règle coupée")
local sv = Slow.rollIntervals(8)
local svOk = #sv == 7 and near(sv[1], SL.FirstInterval) and near(sv[7], SL.MinInterval)
for k = 2, #sv do
	svOk = svOk and sv[k] < sv[k - 1]
end
local whole = 0
for _, x in sv do
	whole += x
end
check(svOk, `L2 courbe entière : 7 intervalles décroissants de {SL.FirstInterval} à {SL.MinInterval} s (Config), même courbe (Curve) : {string.format("%.3f", whole)} s`)
local FLOOR, FIRST = SL.MinInterval, SL.FirstInterval
local least = FIRST + 6 * FLOOR
-- Allongement attendu (s), calculé ici sans UnboxPlan : besoin le plus court = 0,80 + 6 × 0,30 + pause + objets rapides × 0,30 + Land (Cantin 09/12 : tout doublé).
local function wantExtra(w: number, feint: boolean, after: number): number
	local fixed = (if feint then R.FeintPause + after * FLOOR else 0) + R.Land
	return math.max(least + fixed - w, 0)
end
local TABLE: { [string]: { number } } = { -- normal, feinte 2, feinte 3 (s ajoutées à la phase)
}
-- Cantin 10/12 : recalculé depuis la Config (et plus recopié) : besoin = premier + 6 × minimum + Land (+ FeintPause + objets
-- rapides × minimum), moins la fenêtre des silhouettes de la rareté (0,45 s de plus par rareté, depuis 0,60 s), au moins 0.
-- Variante Squeeze = true : 2,50 s (normal), 3,58 s (feinte 2), 3,83 s (feinte 3).
for k, id in { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine" } do
	local win = 0.6 + (k - 1) * 0.45
	local base = SL.FirstInterval + 6 * SL.MinInterval + R.Land
	TABLE[id] = {
		math.max(base - win, 0),
		math.max(base + R.FeintPause + 2 * SL.MinInterval - win, 0),
		math.max(base + R.FeintPause + 3 * SL.MinInterval - win, 0),
	}
end
for _, info in Rarities.List do
	local w = Slow.rollWindow(math.max(info.Order, 1), nil)
	for column, v in { { false, 0 }, { true, 2 }, { true, 3 } } do
		local feint, after = v[1], v[2]
		local name = `{info.Id} {if feint then `feinte ({after})` else "normal"}`
		local x = Slow.roll(w, feint, after)
		local kinds = table.concat(x.Kinds, ",")
		local wantKinds = if feint then "Roll,Roll,Roll,Roll,Roll,Roll,Roll,Feint" .. string.rep(",After", after) .. ",Real" else "Roll,Roll,Roll,Roll,Roll,Roll,Roll,Real"
		check(x.Count == 8 and #x.Times == (if feint then 8 + after + 1 else 8) and kinds == wantKinds and near(x.Factor, 1),
			`L3 {name} : 8 objets au défilement (aucun retiré, rien d'accéléré){if feint then `, puis {after} rapides et l'objet gagné` else ", le dernier = l'objet gagné"}`)
		local minGap, gaps = math.huge, {}
		for k = 1, #x.Times - 1 do
			local gap = x.Times[k + 1] - x.Times[k]
			gaps[k] = gap
			minGap = math.min(minGap, gap)
		end
		local landShown = x.Window - x.RealAt
		check(minGap >= FLOOR - 1e-9 and landShown >= FLOOR - 1e-9 and near(landShown, R.Land, 1e-9) and near(x.Times[#x.Times], x.RealAt, 1e-12),
			`L4 {name} : aucun objet sous {FLOOR} s (le plus court {string.format("%.3f", minGap)} s ; l'objet gagné {string.format("%.2f", landShown)} s avant la surexposition)`)
		check(gaps[1] >= FIRST - 1e-9 and near(x.Lead, 0, 1e-9) and near(x.Times[1], 0, 1e-9),
			`L5 {name} : premier objet dès le début de la phase, {string.format("%.2f", gaps[1])} s (au moins {FIRST})`)
		local want = wantExtra(w, feint, after)
		check(near(x.Extra, want, 1e-9) and near(x.Window, math.max(w, w + want), 1e-9) and near(x.Window - w, x.Extra, 1e-12) and x.Window >= w
			and near(x.Extra, TABLE[info.Id][column], 1e-9) and near(Slow.rollExtra(w, feint, after), x.Extra, 1e-12),
			`L6 {name} : phase = max(fenêtre {w} s, besoin) = {string.format("%.2f", x.Window)} s, + {string.format("%.2f", x.Extra)} s`)
		-- Forme : allongée = tous au minimum ; fenêtre entre le minimum et la courbe entière = resserrée, toujours
		-- décroissante, pile dans la fenêtre ; fenêtre plus longue = courbe entière, le temps en trop au premier objet.
		local shape = true
		local fixed = (if feint then R.FeintPause + after * FLOOR else 0) + R.Land
		if want > 1e-9 then
			shape = near(x.Squeeze, 0, 1e-9) and near(gaps[1], FIRST, 1e-9) and near(x.FirstHold, 0, 1e-9)
			for k = 2, 7 do
				shape = shape and near(gaps[k], FLOOR, 1e-9)
			end
		elseif w < whole + fixed - 1e-9 then
			shape = x.Squeeze >= 0 and x.Squeeze < 1 and near(x.FirstHold, 0, 1e-9) and near(gaps[1], FIRST, 1e-9)
			for k = 2, 7 do
				shape = shape and gaps[k] <= gaps[k - 1] + 1e-12 and gaps[k] >= FLOOR - 1e-9 and gaps[k] <= sv[k] + 1e-9
					and near(gaps[k], FLOOR + (sv[k] - FLOOR) * x.Squeeze, 1e-9)
			end
		else
			shape = near(x.Squeeze, 1) and near(x.FirstHold, w - whole - fixed, 1e-9) and near(gaps[1], sv[1] + x.FirstHold, 1e-9)
			for k = 2, 7 do
				shape = shape and near(gaps[k], sv[k], 1e-9)
			end
		end
		check(shape, `L7 {name} : forme ({if want > 1e-9 then `allongée : {FIRST} s puis 6 × {FLOOR} s` elseif x.Squeeze < 1e-9 then `{FIRST} s puis 6 × {FLOOR} s, pile dans la fenêtre` elseif x.Squeeze < 1 then `courbe resserrée à {string.format("%.0f", x.Squeeze * 100)} %, toujours de plus en plus vite` else `courbe entière, premier objet {string.format("%.2f", gaps[1])} s`})`)
		if feint then
			local afterOk = near(x.Times[9], x.JoltAt :: number, 1e-9)
			for k = 9, #x.Times - 1 do
				afterOk = afterOk and near(x.Times[k + 1] - x.Times[k], FLOOR, 1e-9)
			end
			check(near(x.Pause, R.FeintPause, 1e-12) and near((x.JoltAt :: number) - (x.FeintAt :: number), R.FeintPause, 1e-9) and near(x.FeintAt :: number, x.Times[8], 1e-12)
				and near(x.CutAt :: number, x.FeintAt :: number, 1e-12) and afterOk and x.After == after,
				`L8 {name} : pause entière {R.FeintPause} s (sons coupés à la pose), puis {after} objets rapides à {FLOOR} s chacun`)
		else
			check(x.Pause == 0 and x.FeintAt == nil and x.JoltAt == nil and x.CutAt == nil and x.After == 0, `L8 {name} : ni pause ni objets rapides`)
		end
	end
end
check(Slow.roll(10, true, 9).After == 3 and Slow.roll(10, true, 0).After == 2 and near(Slow.roll(0, false).Window, least + R.Land, 1e-9) and near(least + R.Land, SL.FirstInterval + 6 * SL.MinInterval + R.Land, 1e-9),
	`L9 objets après la feinte bornés à 2..3 ; fenêtre nulle : le besoin le plus court ({string.format("%.2f", least + R.Land)} s, recalculé depuis la Config)`)

-- Squeeze = false : la courbe entière partout, la phase s'allonge d'autant.
local wholeOk = Whole.rollSlow() == true
for _, info in Rarities.List do
	local w = Whole.rollWindow(math.max(info.Order, 1), nil)
	for _, v in { { false, 0 }, { true, 3 } } do
		local x = Whole.roll(w, v[1], v[2])
		local fixed = (if v[1] then R.FeintPause + v[2] * FLOOR else 0) + R.Land
		wholeOk = wholeOk and near(x.Squeeze, 1) and near(x.Extra, math.max(whole + fixed - w, 0), 1e-9) and near(x.Window, math.max(w, whole + fixed), 1e-9)
		for k = 2, 7 do
			wholeOk = wholeOk and near(x.Times[k + 1] - x.Times[k], sv[k], 1e-9)
		end
	end
end
check(wholeOk and near(Whole.roll(0.6, false).Extra, whole + R.Land - 0.6, 1e-9),
	`L10 Squeeze = false : courbe entière gardée, phase allongée d'autant (Commun normal : + {string.format("%.2f", Whole.roll(0.6, false).Extra)} s)`)

-- Plafonds du serveur et du client : montés du plus long allongement (feinte, 3 objets) ; rien d'autre ne bouge.
local SlowNoRoll, SlowProd, OffProd = loadPlan(true, { UnboxItemRollDev = false }), loadPlan(false), loadPlan(false, nil, UnboxOff)
local capOk, capSame, revealSame = true, true, true
-- Un plan relu par chaque UnboxPlan (ses actions sont comparées par identité avec celles de sa Config).
local planL, planOn, planProd, planOffProd = Slow.parse(TEXT), On.parse(TEXT), SlowProd.parse(TEXT), OffProd.parse(TEXT)
for _, info in Rarities.List do
	local w = Slow.rollWindow(math.max(info.Order, 1), nil)
	local most = Slow.roll(w, true, 3).Extra
	for _, class in { "Small", "Large", "Colossal" } do
		capOk = capOk and near(Slow.longest(info.Id, class) - On.longest(info.Id, class), most, 1e-9)
			and near(Slow.serverMaxSeconds(info.Id, class, 4) - On.serverMaxSeconds(info.Id, class, 4), most, 1e-9)
			and near(Slow.clientMaxSeconds(info.Id, class, 4) - On.clientMaxSeconds(info.Id, class, 4), most, 1e-9)
			and Slow.clientMaxSeconds(info.Id, class, 4) < Slow.serverMaxSeconds(info.Id, class, 4)
		capSame = capSame and near(SlowNoRoll.longest(info.Id, class), On.longest(info.Id, class), 1e-12) and near(SlowProd.longest(info.Id, class), OffProd.longest(info.Id, class), 1e-12)
			and near(SlowNoRoll.serverMaxSeconds(info.Id, class, 4), On.serverMaxSeconds(info.Id, class, 4), 1e-12)
			and near(SlowNoRoll.clientMaxSeconds(info.Id, class, 4), On.clientMaxSeconds(info.Id, class, 4), 1e-12)
			and near(SlowProd.serverMaxSeconds(info.Id, class, 4), OffProd.serverMaxSeconds(info.Id, class, 4), 1e-12)
			and near(SlowProd.clientMaxSeconds(info.Id, class, 4), OffProd.clientMaxSeconds(info.Id, class, 4), 1e-12)
	end
	capOk = capOk and near(Slow.rollExtraMax(w), most, 1e-12) and most >= Slow.roll(w, false).Extra and most >= Slow.roll(w, true, 2).Extra
	capSame = capSame and SlowNoRoll.rollExtra(w, true, 3) == 0 and SlowProd.rollExtraMax(w) == 0
	revealSame = revealSame and near(Slow.revealAt(planL, info.Id), On.revealAt(planOn, info.Id), 1e-12)
		and near(SlowProd.revealAt(planProd, info.Id), OffProd.revealAt(planOffProd, info.Id), 1e-12)
end
-- Cantin 09/12 : la vraie Config (Squeeze = false, tout doublé) : plafonds montés de son plus long allongement aussi.
for _, info in Rarities.List do
	local w = Whole.rollWindow(math.max(info.Order, 1), nil)
	local most = Whole.roll(w, true, 3).Extra
	for _, class in { "Small", "Large", "Colossal" } do
		capOk = capOk and near(Whole.longest(info.Id, class) - On.longest(info.Id, class), most, 1e-9)
			and near(Whole.serverMaxSeconds(info.Id, class, 4) - On.serverMaxSeconds(info.Id, class, 4), most, 1e-9)
			and near(Whole.clientMaxSeconds(info.Id, class, 4) - On.clientMaxSeconds(info.Id, class, 4), most, 1e-9)
			and Whole.clientMaxSeconds(info.Id, class, 4) < Whole.serverMaxSeconds(info.Id, class, 4)
	end
	capOk = capOk and near(Whole.rollExtraMax(w), most, 1e-12) and most >= Whole.roll(w, false).Extra and most >= Whole.roll(w, true, 2).Extra
end
check(capOk, "L11plafonds (longest, serveur, client ; Small, Large, Colossal) : + le plus long allongement de la rareté (feinte, 3 objets), le client toujours sous le serveur")
check(capSame, "L12 défilement coupé (DEV) ou jeu PROD : plafonds d'avant, rollExtra 0, même avec la règle allumée")
check(revealSame, "L13 instant de révélation des silhouettes (revealAt, colis sans défilement) : inchangé")
check(has(PLAN, "\tif bound then\n\t\tspan += UnboxPlan.rollExtraMax(span + New.Suspense)\n\tend\n") and has(PLAN, "if not (UnboxPlan.itemRoll() and UnboxPlan.rollSlow()) then\n\t\treturn 0\n\tend"),
	"L14 afterBurst : l'allongement seulement aux plafonds (bound), 0 quand le défilement ou la règle sont coupés")
check(string.find(heist, "UnboxPlan.serverMaxSeconds(final.Rarity, sizeClass, if parsed then #parsed.Steps else nil)", 1, true) ~= nil
	and string.find(heist, "maxSeconds = math.max(maxSeconds, seconds)", 1, true) ~= nil and string.find(heist, "task.delay(maxSeconds, function()", 1, true) ~= nil
	and string.find(heist, "rollExtra", 1, true) == nil and string.find(heist, "rollSlow", 1, true) == nil,
	"L15 serveur : seule borne de durée = son plafond (UnboxPlan.serverMaxSeconds), qui suit ; fin sur RevealDone comme avant (RevealProtected, prise, grâce, vigile)")

-- Tout le reste décalé d'autant : la phase « Roll » finit à roll.Window, chaque phase suivante repart de t = 0.
check(string.find(step2, "if roll == nil or state.t >= roll.Window - 1e-9 then", 1, true) ~= nil
	and string.find(step2, "\t\t\tstate.phase = \"Overexpose\"\n\t\t\tstate.t = 0\n\t\tend\n\telseif phase == \"Silhouettes\" then", 1, true) ~= nil
	and string.find(step2, "if state.t >= New.Overexpose then\n\t\t\ttable.insert(state.events, \"Reveal\")\n\t\t\tstate.phase = \"Wait\" -- RevealController appelle OnReveal\n\t\t\tstate.t = 0", 1, true) ~= nil
	and string.find(step2, "if state.t >= New.AfterReveal then\n\t\t\ttable.insert(state.events, \"Done\")", 1, true) ~= nil,
	"L16 suite de la scène : surexposition, « Reveal » (carte, cote finale, son de récompense), « Done » comptés depuis la fin de la phase : décalés de Extra, durées inchangées")
check(has("client/Controllers/Reveal/Unbox.luau", "V0 Cantin 07/12") and string.find(setup, "roll.Extra", 1, true) == nil,
	"L17 Reveal/Unbox : même appel du plan (la fenêtre des silhouettes en entrée), l'allongement vient du plan (roll.Window)")

-- Défilement exécuté, Commun (fenêtre 0,6 s) : normal puis feinte (3 objets).
local wCommon = Slow.rollWindow(1, nil)
local function visibleOk(roll: any): (boolean, number)
	local ok, shortest = #rec.shown == #roll.Times, math.huge
	for k = 1, #rec.shown - 1 do
		local stay = rec.shown[k + 1].t - rec.shown[k].t
		shortest = math.min(shortest, stay)
		ok = ok and stay >= FLOOR - DT - 1e-9
	end
	for _, s in rec.shown do
		ok = ok and s.t + 1e-9 >= roll.Times[s.index] and s.t < roll.Times[s.index] + DT + 1e-9
	end
	return ok, shortest
end
local ln = Slow.roll(wCommon, false)
local sl = play(ln, "Common")
local okN, shortN = visibleOk(ln)
check(rec.maxVisible == 1 and okN and #rec.shown == 8 and rec.shown[8].kind == "Real" and rec.shown[2].t - rec.shown[1].t >= FIRST - DT - 1e-9,
	`L18 Commun normal exécuté : 8 objets montrés un par un, le premier {string.format("%.2f", rec.shown[2].t - rec.shown[1].t)} s, le plus court {string.format("%.2f", shortN)} s (à une image près)`)
check(near(rec.endAt, ln.Window, DT + 1e-9) and near(ln.Window, FIRST + 6 * FLOOR + R.Land, 1e-9) and rec.endAt >= ln.Window - 1e-9 and sl.rollIndex == 8
	and #eventsOf("sound", New.SuspenseSound) == 1 and #eventsOf("sound", New.SilhouetteSound) == 8 and #eventsOf("stop") == 0
	and #eventsOf("rarity") == 0 and #eventsOf("odds") == 0,
	`L19 Commun normal exécuté : fin de la phase à {string.format("%.2f", ln.Window)} s (avant : {wCommon} s), mêmes sons et effets, ni rareté ni cote`)
local lf = Slow.roll(wCommon, true, 3)
local sfl = play(lf, "Common")
local okF, shortF = visibleOk(lf)
local feintL
for _, s in rec.shown do
	if s.kind == "Feint" then
		feintL = s
	end
end
local joltL = eventsOf("sound", R.JoltSound)
local jtL = F.joltTime(lf)
check(rec.maxVisible == 1 and okF and #rec.shown == 12 and rec.shown[12].kind == "Real" and feintL ~= nil and feintL.index == 8,
	`L20 Commun feinte exécuté : 12 objets montrés un par un (8, puis 3 rapides, puis l'objet gagné), le plus court {string.format("%.2f", shortF)} s`)
check(#joltL == 1 and near(jtL, R.JoltTime, 1e-9) and near(joltL[1].t - feintL.clock, lf.Pause - jtL, DT + 1e-9) and #eventsOf("stop") == 8 and sfl.rollJolted == true
	and near(rec.endAt, lf.Window, DT + 1e-9) and near(lf.Window, FIRST + 6 * FLOOR + R.Land + R.FeintPause + 3 * FLOOR, 1e-9),
	`L21 Commun feinte exécuté : objet posé {lf.Pause} s (sons des 8 coupés, sursaut entier de {jtL} s), fin de la phase à {string.format("%.2f", lf.Window)} s`)
-- Cantin 09/12 : défilement exécuté avec la vraie Config (tout doublé, courbe entière) : Commun et Légendaire.
for _, case in { { "Common", 1 }, { "Legendary", Rarities.ById.Legendary.Order } } do
	local w = Whole.rollWindow(case[2], nil)
	for _, v in { { false, 0 }, { true, 3 } } do
		local x = Whole.roll(w, v[1], v[2])
		play(x, case[1])
		local ok, shortest = visibleOk(x)
		local want = whole + R.Land + (if v[1] then R.FeintPause + v[2] * FLOOR else 0)
		check(rec.maxVisible == 1 and ok and #rec.shown == #x.Times and near(rec.endAt, x.Window, DT + 1e-9) and near(x.Window, math.max(w, want), 1e-9)
			and near(x.Window, if v[1] then 4.942 else 3.612, 2e-3) and shortest >= FLOOR - DT - 1e-9 and rec.shown[2].t - rec.shown[1].t >= FIRST - DT - 1e-9,
			`L22 {case[1]} {if v[1] then "feinte (3)" else "normal"} exécuté, vraie Config : {#x.Times} objets, phase {string.format("%.2f", x.Window)} s, le plus court {string.format("%.2f", shortest)} s`)
	end
end
rec = { events = {}, clock = 0 }

------------------------------------------------------------------------------
-- O. Décision de Cantin (09/12, V0 validée ; Features.UnboxRollOdds) : « 1 IN N » de chaque objet du défilement
------------------------------------------------------------------------------

check(Features.UnboxRollOdds == false and Features.UnboxRollOddsDev == true, "O1 UnboxRollOdds : PROD éteint (C2), DEV allumé")
check(LiveCfg.Hot.UnboxRollOdds == true and LiveCfg.Hot.UnboxRollOddsDev == true and OddsOn.rollOdds() == true and OddsProd.rollOdds() == false
	and OddsCut.rollOdds() == false, "O2 relu à chaque ouverture (LiveFeatures.Hot) ; rollOdds : DEV oui, PROD non, coupé non")
local RO = UnboxCfg.RollOdds
local uiSrc = src("shared/Contract/UI.luau")
local bbStart = string.find(uiSrc, "Name = \"BB_UnboxOdds\"", 1, true)
local bbEnd = if bbStart then string.find(uiSrc, "} :: { Element },", bbStart, true) else nil
local bbBlock = if bbStart and bbEnd then string.sub(uiSrc, bbStart, bbEnd) else ""
check(type(RO) == "table" and RO.Label == "RollOdds" and type(RO.Size) == "number" and RO.Size > 0
	and string.find(bbBlock, "{ Path = \"RollOdds\", Class = \"TextLabel\", Optional = true,", 1, true) ~= nil,
	"O3 Config/Unbox.RollOdds (nom, taille V0) et BB_UnboxOdds.RollOdds facultatif au contrat UI")
local unboxSrc = src("shared/Config/Unbox.luau")
check(string.find(unboxSrc, "\nUnbox.RollOdds = {", 1, true) ~= nil and string.find(unboxSrc, "\nUnbox.RollOdds = {", 1, true) > (string.find(unboxSrc, "\tRevealSpot = {", 1, true) or math.huge),
	"O4 réglages dans une table à part, à la fin de Config/Unbox (bloc ItemRoll non touché)")

-- Format de la carte (UnboxPlan.oddsText) : abréviations, aucune décimale inutile ; inchangé pour toute valeur.
local FMT = {
	{ 37, "1 IN 37" }, { 37.4, "1 IN 37" }, { 8.4, "1 IN 8" }, { 5, "1 IN 5" }, { 100, "1 IN 100" }, { 1234, "1 IN 1.2K" }, { 9_960, "1 IN 10K" },
	{ 12_345, "1 IN 12K" }, { 150_000, "1 IN 150K" }, { 1_234_567, "1 IN 1.2M" }, { 2.4e9, "1 IN 2.4B" }, { 1.2e12, "1 IN 1.2T" },
}
local fmtOk, fmtBad = true, ""
for _, case in FMT do
	local text = OddsOn.oddsText(case[1])
	if text ~= case[2] or string.find(text, "%.0[KMBT]?$") then
		fmtOk, fmtBad = false, fmtBad .. ` {case[1]} -> {text}`
	end
end
check(fmtOk, "O5 format de la carte : 1 IN 37, 1 IN 1.2K, 1 IN 12K, 1 IN 1.2M, 1 IN 2.4B, 1 IN 1.2T, sans « .0 »" .. fmtBad)
local sameText = true
for k = -20, 300 do
	local v = 1.13 ^ k * 0.7
	local old = string.format(New.OddsText, OddsOn.formatOdds(FORMULAS.UnboxOdds(1 / v) or v))
	local oldShown = math.max(if v >= 1 then FORMULAS.UnboxOdds(1 / v) or v else v, 2) -- plancher 1 IN 2 (11/12)
	sameText = sameText and OddsOn.oddsText(v) == (if v >= 1 then old else string.format(New.OddsText, OddsOn.formatOdds(2)))
		and OddsOn.oddsShown(v) == oldShown
end
check(sameText, "O6 oddsText inchangé (même arrondi Formulas.UnboxOdds) ; oddsShown = le nombre écrit")

-- Plan pur : UnboxPlan.rollRise.
local shownOf = OddsOn.oddsShown
local function riseCheck(rise: any, kinds: { string }, won: number, wonId: string): (boolean, string)
	if rise == nil then
		return false, "nil"
	end
	if #rise ~= #kinds - 1 then
		return false, `{#rise} objets pour {#kinds - 1} places`
	end
	local prev = -math.huge
	for index = 1, #kinds - 1 do
		local entry = rise[index]
		if entry == nil or type(entry.Id) ~= "string" or type(entry.Value) ~= "number" then
			return false, `place {index} vide`
		end
		local s = shownOf(entry.Value)
		if kinds[index] == "Feint" then
			if not (s > shownOf(won)) then
				return false, `feinte {entry.Id} pas plus rare ({s} ≤ {shownOf(won)})`
			end
		else
			if s > shownOf(won) then
				return false, `{entry.Id} au-dessus de l'objet gagné ({s} > {shownOf(won)})`
			end
			if s < prev then
				return false, `ordre cassé à la place {index} ({s} < {prev})`
			end
			if entry.Id == wonId and s ~= shownOf(won) then
				return false, "objet gagné avec une autre cote"
			end
			prev = s
		end
	end
	return true, ""
end
local POOL: { any } = {}
for k = 1, 12 do
	table.insert(POOL, { Id = string.format("P%02d", k), Value = 10 * 2 ^ k }) -- 20 à 40 960
end
local wRise = OddsOn.rollWindow(4, nil)
local kN = OddsOn.roll(wRise, false).Kinds
local kF = OddsOn.roll(wRise, true, 3).Kinds
local riseN = OddsOn.rollRise(POOL, kN, 1000, "WON", "s1")
local okN2, whyN = riseCheck(riseN, kN, 1000, "WON")
local wonUsed = false
for _, e in riseN or {} do
	wonUsed = wonUsed or e.Id == "WON"
end
local riseN2 = OddsOn.rollRise(POOL, kN, 1000, "WON", "s1")
local sameN = riseN ~= nil and riseN2 ~= nil
for k, e in riseN or {} do
	sameN = sameN and riseN2[k].Id == e.Id
end
check(okN2 and not wonUsed and sameN, `O7 normal : {#kN - 1} objets, N croissant, tous ≤ l'objet gagné, jamais lui, même tirage partout {whyN}`)
local riseF = OddsOn.rollRise(POOL, kF, 1000, "WON", "s1")
local okF2, whyF = riseCheck(riseF, kF, 1000, "WON")
local feintIdx = table.find(kF, "Feint")
local afterMin = math.huge
local beforeMax = -math.huge
for k, kind in kF do
	if riseF and kind == "Roll" then
		beforeMax = math.max(beforeMax, shownOf(riseF[k].Value))
	elseif riseF and kind == "After" then
		afterMin = math.min(afterMin, shownOf(riseF[k].Value))
	end
end
check(okF2 and feintIdx ~= nil and riseF ~= nil and shownOf(riseF[feintIdx :: number].Value) > 1000 and afterMin >= beforeMax,
	`O8 feinte : l'objet de la feinte plus rare ({if riseF and feintIdx then OddsOn.oddsText(riseF[feintIdx].Value) else "?"}), puis 3 objets rapides croissants ≤ l'objet gagné {whyF}`)
-- Arrondi : un objet écrit comme l'objet gagné (1 040 -> « 1K ») n'est jamais « plus rare » ; seul : pas de feinte (nil).
local riseR = OddsOn.rollRise({ { Id = "Q", Value = 1040 } }, kN, 1000, "WON", "s2")
local okR = riseR ~= nil
for _, e in riseR or {} do
	okR = okR and e.Id == "Q"
end
check(okR and OddsOn.rollRise({ { Id = "Q", Value = 1040 } }, kF, 1000, "WON", "s2") == nil,
	"O9 comparaison sur le nombre écrit : « 1 IN 1K » contre « 1 IN 1K » n'est pas plus rare (feinte impossible : nil)")
-- Aucun objet éligible, pool vide, pool trop petit : jamais d'erreur.
local riseE = OddsOn.rollRise(POOL, kN, 10, "WON", "s3")
local allWon = riseE ~= nil
for _, e in riseE or {} do
	allWon = allWon and e.Id == "WON" and e.Value == 10
end
local riseEF = OddsOn.rollRise(POOL, kF, 10, "WON", "s3")
local okEF, whyEF = riseCheck(riseEF, kF, 10, "WON")
local okEmpty, emptyN = pcall(OddsOn.rollRise, {}, kN, 500, "WON", "s4")
local okEmptyF, emptyF = pcall(OddsOn.rollRise, {}, kF, 500, "WON", "s4")
local emptyAll = okEmpty and emptyN ~= nil and #emptyN == #kN - 1
for _, e in (if okEmpty and emptyN then emptyN else {}) do
	emptyAll = emptyAll and e.Id == "WON"
end
check(allWon and okEF and emptyAll and okEmptyF and emptyF == nil,
	`O10 aucun objet éligible : l'objet gagné seul à leur place (avec feinte : la feinte puis lui) ; pool vide : pas d'erreur, feinte impossible {whyEF}`)
local riseS = OddsOn.rollRise({ POOL[1], POOL[2], POOL[11] }, kN, 1000, "WON", "s5")
local okS, whyS = riseCheck(riseS, kN, 1000, "WON")
local onlyS = riseS ~= nil
for _, e in riseS or {} do
	onlyS = onlyS and (e.Id == "P01" or e.Id == "P02")
end
check(okS and onlyS, `O11 deux objets éligibles pour {#kN - 1} places : doublons, croissant, jamais le trop rare {whyS}`)
-- Balayage : 400 tirages au hasard (pools, objet gagné, avec et sans feinte).
local sweepOk, sweepWhy = true, ""
local lcg = 9122026
local function rnd(): number -- de 0 à 1 (générateur congruentiel du banc, le même à chaque lancement)
	lcg = (lcg * 16807) % 2147483647
	return lcg / 2147483647
end
for n = 1, 400 do
	local pool: { any } = {}
	for k = 1, math.floor(rnd() * 15) do
		table.insert(pool, { Id = `I{k}`, Value = 10 ^ (rnd() * 9) })
	end
	local won = 10 ^ (rnd() * 9)
	local kinds = if n % 2 == 0 then kF else kN
	local rise = OddsOn.rollRise(pool, kinds, won, "WON", `w{n}`)
	if rise ~= nil or kinds == kN then
		local ok, why = riseCheck(rise, kinds, won, "WON")
		if not ok then
			sweepOk, sweepWhy = false, `tirage {n} : {why}`
			break
		end
	else
		for _, e in pool do
			if shownOf(e.Value) > shownOf(won) then
				sweepOk, sweepWhy = false, `tirage {n} : feinte refusée alors qu'un objet est plus rare`
			end
		end
	end
end
check(sweepOk, "O12 400 tirages au hasard : N croissant, ≤ l'objet gagné, feinte plus rare (nil seulement sans objet plus rare) " .. sweepWhy)

-- setupRoll exécuté (rollPool, rollOddsPool, setupRoll de Reveal/Unbox) sur un faux catalogue.
local CAT = {
	{ "A1", 1, "Common", 3 }, { "A2", 1, "Common", 4 }, { "B1", 1, "Uncommon", 12 }, { "C1", 1, "Rare", 40 },
	{ "T1", 1, "Common", 2, "tuto" }, { "D1", 2, "Common", 5 }, { "E1", 2, "Rare", 150 }, { "F1", 2, "Epic", 900 },
	{ "G1", 2, "Legendary", 5000 }, { "H1", 2, "Mythic", 80000, "sans modèle" }, { "X1", 3, "Rare", 7 },
}
local function catalogue(entries: { any }): (any, { [string]: any }, { [string]: number })
	local byZone, byId, oneIn = {}, {}, {}
	for _, c in entries do
		local item = { Id = c[1], Zone = c[2], Rarity = c[3], TutorialOnly = c[5] == "tuto", OutOfDraw = false }
		byZone[c[2]] = byZone[c[2]] or {}
		byZone[c[2]][c[3]] = byZone[c[2]][c[3]] or {}
		table.insert(byZone[c[2]][c[3]], item)
		byId[c[1]] = item
		oneIn[c[1]] = c[4]
	end
	return byZone, byId, oneIn
end
local setupText = body(U, "local function rollPool(") .. body(U, "local function rollOddsPool(") .. body(U, "local function setupRoll(") .. "return setupRoll\n"
local forcedMode: string? = nil
local setupStubs: { [string]: any } = {
	Rarities = Rarities,
	storeShelf = function(): boolean
		return true
	end,
	RollChoice = { Forced = function(): string?
		return forcedMode
	end },
	rollModel = function(_: any, id: string): any
		return { Id = id }
	end,
	rollRarity = function(): string
		return "Common"
	end,
	itemTemplate = function(id: string): any
		return if id == "H1" then nil else {}
	end,
}
local setupFn = assert(loadstring(setupText, "setupRoll")) :: any
setfenv(setupFn, setmetatable({}, { __index = function(_, k)
	local s = setupStubs[k]
	if s ~= nil then
		return s
	end
	return (getfenv(0) :: any)[k]
end }))
local setupRoll = setupFn()
local function planFor(P: any, rarity: string, odds: number): string
	return assert(P.draw(rarity, function(): number
		return 1
	end, rarity, 0, odds), "plan " .. rarity)
end
local function runSetup(P: any, entries: { any }, storeZone: number, itemId: string, odds: number, scaled: boolean, mode: string?): (any, string)
	local byZone, byId, oneIn = catalogue(entries)
	setupStubs.UnboxPlan = P
	setupStubs.Items = { ByZone = byZone, ById = byId }
	setupStubs.ItemOdds = { OneIn = function(id: string): number?
		return oneIn[id]
	end }
	forcedMode = mode
	local rarity = if byId[itemId] then byId[itemId].Rarity else "Rare"
	local text = planFor(P, rarity, odds)
	local ctx = {
		Id = "scene-9",
		ItemId = itemId,
		Opener = true,
		ShelfBox = {},
		Store = { GetAttribute = function(_, key: string): any
			return if key == "Zone" then storeZone else nil
		end },
		Plan = P.parse(text),
		Scale = if scaled then P.scaleOf(storeZone, 1) else nil,
	}
	local state = { ctx = ctx, silhouetteCount = 4, silhouetteStep = nil, rollModels = {}, rollIds = {}, roll = nil, rollValues = nil }
	setupRoll(state)
	return state, text
end
local RARER = { F1 = true, G1 = true }
local ELIGIBLE = { A1 = true, A2 = true, B1 = true, C1 = true, D1 = true }
local function setupCheck(P: any, st: any, text: string, eligible: { [string]: boolean }, rarer: { [string]: boolean }): (boolean, string)
	local roll, ids, values = st.roll, st.rollIds, st.rollValues
	if roll == nil or values == nil or #ids ~= #roll.Times or #values ~= #ids then
		return false, "plan, objets ou cotes absents"
	end
	local scale = st.ctx.Scale
	if P.oddsText(values[#values]) ~= P.finalOddsText(text, scale) or ids[#ids] ~= st.ctx.ItemId then
		return false, `objet gagné {P.oddsText(values[#values])} ≠ carte {tostring(P.finalOddsText(text, scale))}`
	end
	local rise = {}
	for k = 1, #ids - 1 do
		local wanted = if roll.Kinds[k] == "Feint" then rarer else eligible
		if not wanted[ids[k]] and not (ids[k] == st.ctx.ItemId and next(eligible) == nil) then
			return false, `{ids[k]} à la place {k} ({roll.Kinds[k]}) : pas un objet permis`
		end
		rise[k] = { Id = ids[k], Value = values[k] }
	end
	return riseCheck(rise, roll.Kinds, values[#values], st.ctx.ItemId)
end
-- Même N que la carte : chaque objet du défilement porte la cote que la carte montrerait s'il était gagné dans sa zone.
local function cardOf(P: any, id: string, scaled: boolean): string?
	local byZone, byId, oneIn = catalogue(CAT)
	local item = byId[id]
	return P.finalOddsText(planFor(P, item.Rarity, oneIn[id]), if scaled then P.scaleOf(item.Zone, 1) else nil)
end
for _, case in { { OddsScaled, true, "avec l'échelle de zone" }, { OddsOn, false, "sans échelle" } } do
	local P, scaled, label = case[1], case[2], case[3]
	local stN, textN = runSetup(P, CAT, 2, "E1", 150, scaled, "Normal")
	local okSN, whySN = setupCheck(P, stN, textN, ELIGIBLE, {})
	local cardsOk = true
	for k = 1, #stN.rollIds - 1 do
		cardsOk = cardsOk and P.oddsText(stN.rollValues[k]) == cardOf(P, stN.rollIds[k], scaled)
	end
	check(okSN and not stN.roll.Feint and cardsOk,
		`O13 setupRoll normal ({label}) : zone 2, objet gagné « {P.oddsText(stN.rollValues[#stN.rollValues])} » = la carte ; zones 1 et 2, ni tuto, ni sans modèle, ni zone 3 ; chaque N = celui de sa carte {whySN}`)
	local stF, textF = runSetup(P, CAT, 2, "E1", 150, scaled, "Feint")
	local okSF, whySF = setupCheck(P, stF, textF, ELIGIBLE, RARER)
	local fi = table.find(stF.roll.Kinds, "Feint")
	check(okSF and stF.roll.Feint and fi ~= nil and RARER[stF.rollIds[fi :: number]] == true,
		`O14 setupRoll feinte ({label}) : {if fi then stF.rollIds[fi] .. " « " .. P.oddsText(stF.rollValues[fi]) .. " »" else "?"} plus rare que l'objet gagné, puis les objets rapides ≤ lui {whySF}`)
end
-- Aucun objet éligible : l'objet le plus courant gagné (A1, zone 1).
local stE, textE = runSetup(OddsScaled, CAT, 1, "A1", 3, true, "Normal")
local okE2, whyE2 = setupCheck(OddsScaled, stE, textE, {}, {})
local stEF, textEF = runSetup(OddsScaled, CAT, 1, "A1", 3, true, "Feint")
local okEF2, whyEF2 = setupCheck(OddsScaled, stEF, textEF, {}, { A2 = true, B1 = true, C1 = true, T1 = false })
local okNone, stNone = pcall(runSetup, OddsScaled, {}, 2, "E1", 150, true, "Feint")
local noneOk = okNone and stNone.roll ~= nil and stNone.roll.Feint == false
for _, id in (if okNone then stNone.rollIds else {}) do
	noneOk = noneOk and id == "E1"
end
check(okE2 and okEF2 and noneOk, `O15 aucun objet éligible : l'objet gagné seul (feinte permise si un objet est plus rare) ; catalogue vide : sans feinte, sans erreur {whyE2}{whyEF2}`)
-- Coupé : comme avant, exactement (zones d'avant, rollPick, ni cote).
local cutOk = true
for _, mode in { "Normal", "Feint" } do
	local st = runSetup(OddsCut, CAT, 2, "E1", 150, true, mode)
	local seed = "scene-9|E1"
	local feint, after = OddsCut.rollFeint(seed, mode)
	local want = OddsCut.roll(OddsCut.rollWindow(4, nil), feint, after)
	local ids = OddsCut.rollPick({ "A1", "A2", "B1", "C1" }, #want.Times - 1, seed)
	table.insert(ids, "E1")
	cutOk = cutOk and st.rollValues == nil and st.roll ~= nil and #st.roll.Times == #want.Times and table.concat(st.roll.Kinds, ",") == table.concat(want.Kinds, ",")
		and table.concat(st.rollIds, ",") == table.concat(ids, ",")
end
check(cutOk, "O16 interrupteur coupé : zones d'avant, mêmes objets (rollPick), même plan, aucune cote (comme avant)")

-- Affichage exécuté (showRollItem → showRollOdds → rollLabelOf) : texte V0 du code, puis celui de Clément.
local rollF = On.roll(wLeg, true, 3)
local function showAll(values: { number }?, board: any): (any, { string })
	local state = newState(rollF, "Legendary")
	state.rollValues = values
	state.board = board
	rec = { events = {}, clock = 0, made = 0 }
	local texts = {}
	for index = 1, #rollF.Times do
		F.showRollItem(state, index)
		local text = board.kids[RO.Label]
		table.insert(texts, if text and text.Visible then text.Text else "")
	end
	return state, texts
end
local VALUES = {}
for k = 1, #rollF.Times do
	VALUES[k] = 7 * 3 ^ k
end
local board1 = { kids = {} }
local st1, texts1 = showAll(VALUES, board1)
local v0 = board1.kids[RO.Label]
local textsOk = #texts1 == #rollF.Times
local noRarity = true
for k, t in texts1 do
	textsOk = textsOk and t == OddsOn.oddsText(VALUES[k]) and string.match(t, "^1 IN [%d%.]+[KMBT]?$") ~= nil
	for _, info in Rarities.List do
		noRarity = noRarity and string.find(string.upper(t), string.upper(info.Id), 1, true) == nil
			and string.find(string.upper(t), string.upper(info.DisplayName), 1, true) == nil
	end
end
check(textsOk and rec.made == 1 and v0 ~= nil and v0.Name == "RollOdds" and v0.ClassName == "TextLabel" and v0.TextScaled == true and v0.TextStrokeTransparency == 0
	and v0.Size.Y.Scale > 0 and v0.Size.Y.Offset == 0 and v0.Size.X.Offset == 0,
	`O17 chaque objet montre son « 1 IN N » ({texts1[1]} … {texts1[#texts1]}) dans un texte V0 RollOdds du code (taille en Scale, contour), créé une fois`)
check(noRarity and #eventsOf("rarity") == 0 and #eventsOf("odds") == 0 and #eventsOf("blacken") == 0,
	"O18 aucun nom de rareté avant la révélation (ni dans le texte, ni showRarity), ni compteur")
F.dropRoll(st1)
check(v0 ~= nil and v0.Visible == false, "O19 le « 1 IN N » part avec les objets (dropRoll, révélation et fin de scène)")
local mine = { Name = "RollOdds", Visible = false, Text = "" }
local board2 = { kids = { RollOdds = mine } }
local _, texts2 = showAll(VALUES, board2)
check(rec.made == 0 and mine.Visible == true and texts2[#texts2] == OddsOn.oddsText(VALUES[#VALUES]), "O20 BB_UnboxOdds.RollOdds de Clément utilisé s'il existe (aucun texte du code)")
local board3 = { kids = {} }
local _, texts3 = showAll(nil, board3)
check(rec.made == 0 and board3.kids.RollOdds == nil and table.concat(texts3) == "", "O21 coupé (sans cotes) : aucun texte, comme avant")
local bb = body(U, "local function buildBoard(")
check(string.find(bb, "local rollText = label(board, UnboxConfig.RollOdds.Label)", 1, true) ~= nil and string.find(bb, "rollText.Visible = false", 1, true) ~= nil,
	"O22 le RollOdds de Clément est caché à la construction du billboard (hors du défilement)")
rec = { events = {}, clock = 0 }

print(`{checks} vérification(s), {fails} échec(s)`)

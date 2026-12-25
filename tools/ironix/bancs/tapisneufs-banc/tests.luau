-- Suite de fidelitemonde-banc/monde.luau (faux Roblox) ; MODE = "on", "today" ou "off" ; SOURCES (vrais fichiers) et
-- SOURCES.note (fonction motion de la note de Clément).
local ON = MODE ~= "off"
print(`== tapisneufs, passe {MODE}`)

-- Ajouts au faux Roblox -----------------------------------------------------------------------------
Vector2 = { new = function(x, y) return { X = x, Y = y } end, zero = { X = 0, Y = 0 } }
UDim2 = { new = function(...) return { ... } end, fromScale = function(...) return { ... } end, fromOffset = function(...) return { ... } end }
UDim = { new = function(...) return { ... } end }
Rect = { new = function(...) return { ... } end }
NumberRange = { new = function(a, b) return { Min = a, Max = b or a } end }
NumberSequence = { new = function(...) return { ... } end }
NumberSequenceKeypoint = NumberSequence
ColorSequence = NumberSequence
ColorSequenceKeypoint = NumberSequence
local fromHex = Color3.fromHex
Color3.fromHex = function(h) return fromHex((string.gsub(h, "#", ""))) end
Color3.fromHSV = function(h, s, v) return Color3.new(h, s, v) end
CFrame.fromAxisAngle = function(axis, angle) -- axes du monde seulement, écrits à la main
	local c, s = math.cos(angle), math.sin(angle)
	assert(axis.X + axis.Y + axis.Z == 1)
	return if axis.X == 1 then CFrame.Angles(angle, 0, 0) elseif axis.Y == 1 then CFrame.Angles(0, angle, 0) else CFrame.Angles(0, 0, angle)
end
local probe = newInst("Folder", "probe")
local proto = getmetatable(probe)
local oldIndex = proto.__index
proto.__index = function(self, k)
	if k == "GetAttributes" then
		return function(inst) return table.clone(inst._attrs) end
	end
	return oldIndex(self, k)
end
local tags = {}
local addTag = CollectionService.AddTag
CollectionService.AddTag = function(self, inst, tag)
	tags[inst] = tags[inst] or {}
	tags[inst][tag] = true
	return addTag(self, inst, tag)
end
CollectionService.HasTag = function(_, inst, tag) return tags[inst] ~= nil and tags[inst][tag] == true end
warns = {}
function warn(...) table.insert(warns, table.concat({ ... }, " ")) end

for path, source in SOURCES do
	local name = string.match(path, "^shared/Config/(%w+)%.luau$")
	if name then addModule("Config", name, source) end
end
addModule("Shared", "LiveFeatures", [[
	local F = require(script.Parent.Config.Features)
	return { On = function(name)
		if name == "MobilePerfLite" then return PERFLITE == true end
		return F[name] == true
	end }
]])
addModule("Shared", "PerfLite", SOURCES["shared/PerfLite.luau"])
addModule("Shared", "TreadmillRhythm", SOURCES["shared/TreadmillRhythm.luau"])
local Config = ReplicatedStorage.Shared.Config
local Upgrades = require(Config.Upgrades)
local Formulas = require(Config.Formulas)

-- 1. Quel tapis à quel niveau -------------------------------------------------------------------------
local OLD = { "Base", "Silver", "Silver", "Gold", "Gold", "CashRegister", "CashRegister", "Police", "Police", "LaserVault", "LaserVault", "Ice", "Ice",
	"Toxic", "Toxic", "Candy", "Candy", "Fire", "Fire", "Void", "Void", "Casino", "Casino", "Casino", "Casino" }
-- Tableau de Clément, recopié de tapis_regle_25_niveaux.md (1 à 25, puis un par zone).
local NEW = { "Base", "Silver", "Supermarket", "Gold", "Ring", "CashRegister", "Pizzeria", "Police", "Bowling", "LaserVault", "Garage", "Ice", "Sorting",
	"Toxic", "FireTruck", "Candy", "Cinema", "Fire", "Concert", "Void", "UFO", "Casino", "MoneyPress", "Vault", "SkyMall" }
local ZONES = { "Japan", "Hamster", "Forge", "Egypt", "Castle", "Turtle" }
-- La place au 23/12 (dix tapis et Japan posés) : un modèle pas encore posé laisse le tapis du niveau d'avant.
local POSED = { "Ring", "Vault", "MoneyPress", "Bowling", "Pizzeria", "FireTruck", "Hamster", "Forge", "Castle", "Turtle", "Japan" }
local NOW = { "Base", "Silver", "Silver", "Gold", "Ring", "CashRegister", "Pizzeria", "Police", "Bowling", "LaserVault", "LaserVault", "Ice", "Ice",
	"Toxic", "FireTruck", "Candy", "Candy", "Fire", "Fire", "Void", "Void", "Casino", "MoneyPress", "Vault", "Vault" }

local plots = newInst("Folder", "Plots", newInst("Folder", "Assets", ReplicatedStorage))
local function template(name)
	local model = newInst("Model", "PLOT_Treadmill_" .. name)
	newInst("Attachment", "UsePoint", newInst("Part", "Belt", model))
	newInst("Attachment", "UpgradePoint", model)
	model.Parent = plots
	return model
end
local function deliver(names)
	for _, child in plots:GetChildren() do child:Destroy() end
	for _, name in names do template(name) end
end

local plot = newInst("Model", "PLOT_Shop_01", workspace)
plot:SetAttribute("OwnerUserId", 1)
CollectionService:AddTag(plot, "PlayerPlot")
local base = newInst("Model", "Treadmill", plot)
newInst("Attachment", "UsePoint", newInst("Part", "Belt", base))
newInst("Attachment", "UpgradePoint", base)
CollectionService:AddTag(base, "Treadmill")

local me = Players.LocalPlayer
local profile = { Upgrades = { Treadmill = 0 }, Cash = 12345 }
local owner, assigned, released = nil, nil, nil
local services = newInst("Folder", "Services")
local function service(name, value)
	local module = newInst("ModuleScript", name, services)
	module._source = "return FAKE_" .. name
	getfenv(1)["FAKE_" .. name] = value
end
service("DataService", { Get = function() return profile end })
service("PlotService", {
	GetPlots = function() return { plot } end,
	GetOwner = function() return owner end,
	GetPlot = function(player) return if player == owner then plot else nil end,
	OnPlotAssigned = function(f) assigned = f end,
	OnPlotReleased = function(f) released = f end,
})
RunService.IsStudio = function() return false end
task.wait = function() coroutine.yield() end
local mvs = newInst("ModuleScript", "MachineVariantService", services)
mvs._source = SOURCES["server/Services/MachineVariantService.luau"]
local MVS = require(mvs)
coroutine.resume(coroutine.create(MVS.Start))

local ALL = {}
for _, list in { OLD, NEW, ZONES } do
	for _, name in list do if not table.find(ALL, name) then table.insert(ALL, name) end end
end
deliver(ALL)
-- L-1050 point 17 (Clément 25/12) : « les nouveaux viennent après le dernier tapis de la PROD ». Écrit à la main : 1 à 22 comme la PROD
-- (commit 47120c77, liste OLD), puis 23 à 25, puis un par zone.
if MODE == "last" then
	local LAST = table.clone(OLD)
	LAST[23], LAST[24], LAST[25] = "MoneyPress", "Vault", "SkyMall"
	for i, name in ZONES do LAST[25 + i] = name end
	for level = 1, 31 do
		check(MVS.VariantFor(level - 1) == LAST[level], `niveau {level} : {LAST[level]} (reçu {MVS.VariantFor(level - 1)})`)
	end
	-- Un joueur de la PROD au niveau 22 (Casino) : chaque achat suivant apporte un tapis qu'il n'a jamais eu.
	local had: { [string]: boolean } = {}
	for level = 1, 22 do had[OLD[level]] = true end
	local fresh = 0
	for level = 23, 31 do
		local name = MVS.VariantFor(level - 1)
		if not had[name] then fresh += 1 end
		had[name] = true
	end
	check(fresh == 9, `après Casino : 9 achats, 9 tapis jamais vus ({fresh})`)
	check(Upgrades.ById.Treadmill.MaxLevel == 30 and Formulas.TreadmillGain(2) == 24 and Formulas.TreadmillGain(24) == 100663296 and Formulas.UpgradeCost("Treadmill", 23) == 2.5e15, "niveaux vendus, gains et prix inchangés")
	deliver({ "Base", "Silver", "Gold", "CashRegister", "Police", "LaserVault", "Ice", "Toxic", "Candy", "Fire", "Void", "Casino" })
	for level = 1, 25 do
		check(MVS.VariantFor(level - 1) == OLD[level], `rien de neuf livré, niveau {level} : {OLD[level]} (reçu {MVS.VariantFor(level - 1)})`)
	end
	print(`banc tapisneufs {MODE} : {CHECKS} vérification(s), {FAILS} échec(s)`)
	return
end
local zones = MODE ~= "today" or Upgrades.TreadmillLevelVariants ~= nil
local expected = if ON then NEW else OLD
for level = 1, 25 do
	check(MVS.VariantFor(level - 1) == expected[level], `niveau {level} : {expected[level]} (reçu {MVS.VariantFor(level - 1)})`)
end
for i, name in ZONES do
	local want = if MODE == "today" then (if zones and i == 1 then "Japan" elseif zones then nil elseif ON then "SkyMall" else "Casino") else name
	if want then check(MVS.VariantFor(24 + i) == want, `niveau {25 + i} : {want} (reçu {MVS.VariantFor(24 + i)})`) end
end
check(Upgrades.ById.Treadmill.MaxLevel == (if MODE == "today" then (if zones then Upgrades.ById.Treadmill.MaxLevel else 24) else 30), "nombre de niveaux vendus inchangé")
check(Formulas.TreadmillGain(2) == 24 and Formulas.TreadmillGain(14) == 98304 and Formulas.TreadmillGain(24) == 100663296, "Speed par seconde inchangée (24, 98 304, 100 663 296)")
check(Formulas.UpgradeCost("Treadmill", 23) == 2.5e15, "prix du niveau 25 inchangé (2,5 Qa)")

-- Modèles neufs pas livrés (PROD avant la pose) : le tapis d'avant, à chaque niveau.
local PLACED = { "Base", "Silver", "Gold", "CashRegister", "Police", "LaserVault", "Ice", "Toxic", "Candy", "Fire", "Void", "Casino" }
deliver(PLACED)
for level = 1, 25 do
	check(MVS.VariantFor(level - 1) == OLD[level], `rien de neuf livré, niveau {level} : {OLD[level]} (reçu {MVS.VariantFor(level - 1)})`)
end
check(MVS.VariantFor(30) == "Casino", "rien de neuf livré, niveau 31 : Casino")
for _, name in POSED do template(name) end
for level = 1, 25 do
	local want = if ON then NOW[level] else OLD[level]
	check(MVS.VariantFor(level - 1) == want, `place du 23/12, niveau {level} : {want} (reçu {MVS.VariantFor(level - 1)})`)
end
if MODE ~= "today" then check(MVS.VariantFor(28) == "Forge" and MVS.VariantFor(29) == "Castle", "Egypt pas posé : Forge au niveau 29, Castle au 30") end
-- Deux absents à la suite : les autres restent à leur niveau.
deliver(ALL)
plots:FindFirstChild("PLOT_Treadmill_MoneyPress"):Destroy()
plots:FindFirstChild("PLOT_Treadmill_Vault"):Destroy()
check(MVS.VariantFor(22) == "Casino" and MVS.VariantFor(23) == "Casino", "MoneyPress et Vault absents : Casino aux niveaux 23 et 24")
check(MVS.VariantFor(24) == (if ON then "SkyMall" else "Casino"), "MoneyPress et Vault absents : le niveau 25 ne change pas")
-- Sans UsePoint : inutilisable, comme absent.
plots:FindFirstChild("PLOT_Treadmill_Pizzeria"):FindFirstChild("UsePoint", true):Destroy()
check(MVS.VariantFor(6) == "CashRegister", "Pizzeria sans UsePoint : CashRegister")

-- Joueur existant de niveau 5 (4 achats) qui arrive : son tapis change, son profil non ; amélioration ; départ.
deliver(ALL)
local function treadmill()
	local found = {}
	for _, c in plot:GetChildren() do if c.Name == "Treadmill" then table.insert(found, c) end end
	return found
end
profile.Upgrades.Treadmill = 4
owner = me
assigned(me, plot)
local got = treadmill()
check(#got == 1 and got[1] ~= base and CollectionService:HasTag(got[1], "Treadmill"), "arrivée au niveau 5 : un seul tapis, neuf, taggé")
check(MVS.GetVariant(plot) == (if ON then "Ring" else "Gold"), `arrivée au niveau 5 : {MVS.GetVariant(plot)}`)
check(profile.Upgrades.Treadmill == 4 and profile.Cash == 12345, "profil intact")
profile.Upgrades.Treadmill = 5
me:SetAttribute("TreadmillLevel", 5)
check(MVS.GetVariant(plot) == "CashRegister" and #treadmill() == 1, "achat du niveau 6 : CashRegister")
owner = nil
released(me, plot)
check(treadmill()[1] == base and MVS.GetVariant(plot) == "Base", "départ : tapis de base rendu")
base.Parent = nil

-- 2. Course ------------------------------------------------------------------------------------------
local motion = loadstring("local AXES = { X = Vector3.xAxis, Y = Vector3.yAxis, Z = Vector3.zAxis }\n" .. SOURCES.note .. "\nreturn motion")
setfenv(motion, getfenv(1))
motion = motion()
local V2 = Vector2.new
-- Attributs relevés dans la place DEV ouverte dans Studio le 23/12 ; bursts : { nom, HitEmit ou nil }.
local MODELS = {
	Ring = { period = 0.6, bursts = { { "Ray", 1 }, { "Chalk", 3 } }, pieces = {
		Bag = { RunAxis = "Z", RunDecay = 5.33, RunPeriod = 0.6, RunSwing = 18, RunTempo = 1.667 },
		Ropes = { RunDecay = 6.67, RunPeriod = 0.6, RunStep = V2(0.09, 0), RunTempo = 11.667 } } },
	Vault = { bursts = { { "Coins" } }, pieces = { Wheel = { RunAxis = "Z", RunSpin = 0.3 } } },
	MoneyPress = { bursts = { { "Bills" } }, pieces = {
		Bills1 = { RunAxis = "Z", RunSwing = 7, RunTempo = 1.1 }, Bills2 = { RunAxis = "Z", RunSwing = 9, RunTempo = 0.9 },
		Plate = { RunAxis = "X", RunSpin = -1 }, Rolls = { RunAxis = "X", RunSpin = 1 } } },
	Bowling = { period = 1.2, bursts = { { "Pin", 1 }, { "Chips", 10 } }, pieces = {
		Ball1 = { RunAxis = "X", RunSpin = 1 }, Ball3 = { RunAxis = "X", RunPeriod = 1.2, RunRoll = 0.75 },
		Pins1 = { RunAxis = "Z", RunFall = 66, RunPeriod = 1.2 }, Pins3 = { RunAxis = "Z", RunFall = -62, RunPeriod = 1.2 } } },
	Pizzeria = { bursts = { { "Embers" } }, pieces = { Fire = { RunAxis = "Z", RunSwing = 4, RunTempo = 3 } } },
	FireTruck = { bursts = { { "Water" } }, pieces = { Reel = { RunAxis = "X", RunSpin = 1 } } },
	Hamster = { bursts = { { "Shavings" } }, pieces = {
		HamBody = { RunAxis = "X", RunStep = V2(0.3, 0), RunSwing = 4, RunTempo = 2.5 },
		HamBL = { RunAxis = "X", RunPhase = 0.5, RunStep = V2(0.35, 0.45), RunSwing = 22, RunTempo = 2.5 },
		HamFL = { RunAxis = "X", RunPhase = 0, RunStep = V2(0.35, 0.45), RunSwing = 22, RunTempo = 2.5 },
		Wheel = { RunAxis = "X", RunSpin = 0.45 } } },
	Forge = { first = 1, hit = 0.6, bursts = { { "Sparks", 16 }, { "Coals" } }, pieces = {
		Cam = { RunAxis = "X", RunSpin = 0.55556 }, Hammer = { RunAxis = "X", RunHit = 16, RunPeriod = 0.6 } } },
	Castle = { bursts = { { "Smoke" } }, pieces = {
		Dragon = { RunStep = V2(0.05, 0), RunTempo = 0.5 }, Flag = { RunAxis = "Y", RunSwing = 14, RunTempo = 1.5 } } },
	Turtle = { bursts = { { "Bubbles" } }, pieces = {
		FlipL = { RunAxis = "Z", RunOneWay = true, RunSwing = -13, RunTempo = 0.9 },
		Head = { RunAxis = "X", RunOneWay = true, RunSwing = -4, RunTempo = 0.9 },
		PaddleR = { RunAxis = "Y", RunSwing = 12, RunTempo = 0.9 } } },
}
local other = newPlayer(2)
local plot2 = newInst("Model", "PLOT_Shop_02", workspace)
plot2:SetAttribute("OwnerUserId", 2)
CollectionService:AddTag(plot2, "PlayerPlot")

local AT = CFrame.new(30, 4, -20) * CFrame.Angles(0, 0.7, 0) -- parcelle tournée
local function build(name, parent)
	local spec = MODELS[name]
	local m = newInst("Model", "Treadmill")
	setp(m, "Pivot", AT)
	newInst("Texture", "BeltTexture", newInst("Part", "Belt", m))
	setp(newInst("Part", "Frame", m), "CFrame", AT)
	local fx = newInst("Folder", name .. "FX", m)
	if spec.period then fx:SetAttribute("RunPeriod", spec.period) end
	local burst = newInst("Folder", "RunBurst", fx)
	local bursts, pieces, x = {}, {}, 0
	for _, b in spec.bursts do
		local e = newInst("ParticleEmitter", b[1], newInst("Part", b[1] .. "At", burst))
		setp(e, "Enabled", false)
		setp(e, "Rate", if b[2] then 0 else 20)
		if b[2] then e:SetAttribute("HitEmit", b[2]) end
		table.insert(bursts, { e = e, hit = b[2] })
	end
	for piece, attrs in spec.pieces do
		x += 1
		local p = newInst("MeshPart", piece, m)
		setp(p, "CFrame", AT * CFrame.new(x, 2, -1) * CFrame.Angles(0.1 * x, 0, 0.3))
		for k, v in attrs do p:SetAttribute(k, v) end
		pieces[piece] = { part = p, rest = p.CFrame, attrs = attrs }
	end
	m.Parent = parent
	CollectionService:AddTag(m, "Treadmill")
	return m, pieces, bursts
end
local function same(a, b)
	return nearV(a.Position, b.Position, 1e-4) and nearV(a.RightVector, b.RightVector, 1e-4) and nearV(a.UpVector, b.UpVector, 1e-4)
end
workspace.CurrentCamera.CFrame = CFrame.new(30, 10, 0)
local Ctl = loadSource(SOURCES["client/Controllers/TreadmillFxController.luau"], "TreadmillFxController")
Ctl.Start()
local STEP = 0.05
local function run(player, on) player:SetAttribute("TrainingMachine", if on then "Treadmill" else nil) flush() end
local function allAtRest(pieces, bursts)
	for _, p in pieces do if not same(p.part.CFrame, p.rest) then return false end end
	for _, b in bursts do if b.e.Enabled then return false end end
	return true
end
local names = {}
for name in MODELS do table.insert(names, name) end
table.sort(names)
for _, name in names do
	local spec = MODELS[name]
	local m, pieces, bursts = build(name, plot)
	run(me, true)
	check(Ctl.IsAnimating(m), `{name} : animé en course`)
	check(allAtRest(pieces, {}), `{name} : rien ne saute au départ`)
	for _, b in bursts do check(b.e.Enabled == ON, `{name} : {b.e.Name} {if ON then "allumé" else "éteint"} en course`) end
	local t, wrong, moved = 0, 0, {}
	for _ = 1, 61 do -- 3,05 s
		tick(STEP)
		t += STEP
		for piece, p in pieces do
			local want = if ON then p.rest * motion(p.attrs, t) else p.rest
			if not same(p.part.CFrame, want) then wrong += 1 end
			if not same(p.part.CFrame, p.rest) then moved[piece] = true end
		end
	end
	check(wrong == 0, `{name} : 61 instants, chaque pièce où la note de Clément la met (écarts : {wrong})`)
	for piece in pieces do check(moved[piece] == (if ON then true else nil), `{name}.{piece} : {if ON then "bouge" else "immobile"}`) end
	-- Coups sur 3,05 s : tous les 0,6 s dès le départ (Ring : 0 à 3,0), tous les 1,2 s (Bowling : 0, 1,2, 2,4) ; la forge à partir de 0,6.
	local hits = if name == "Ring" then 6 elseif name == "Bowling" then 3 elseif name == "Forge" then 5 else 0
	for _, b in bursts do
		local want = if ON and b.hit then hits * b.hit else 0
		check(b.e._emits == want, `{name} : {want} particules {b.e.Name} par coups (reçu {b.e._emits})`)
	end
	-- Loin de la caméra (plus de 150 studs) : tout s'arrête et revient ; de retour : reprend.
	workspace.CurrentCamera.CFrame = CFrame.new(30, 10, 200)
	tick(0.5, 2)
	check(not Ctl.IsAnimating(m) and allAtRest(pieces, bursts), `{name} : à plus de 150 studs, arrêté et rendu`)
	workspace.CurrentCamera.CFrame = CFrame.new(30, 10, 0)
	tick(0.5, 2)
	check(Ctl.IsAnimating(m), `{name} : de près, repart`)
	-- VISUAL EFFECTS OFF : la bande seule.
	me:SetAttribute("VfxEnabled", false)
	tick(STEP, 7)
	check(Ctl.IsAnimating(m) and allAtRest(pieces, bursts), `{name} : VISUAL EFFECTS OFF, rien ne bouge`)
	me:SetAttribute("VfxEnabled", nil)
	tick(STEP, 7)
	run(me, false)
	check(not Ctl.IsAnimating(m) and allAtRest(pieces, bursts), `{name} : arrêt, tout est rendu`)
	m.Parent = nil
	tick(STEP)
end

-- Angles et places écrits à la main (indépendants de la note) : { modèle, pièce, instant, axe, degrés, hauteur, avant }.
if ON then
	local HAND = {
		{ "Vault", "Wheel", 1, "Z", 108, 0, 0 }, -- 0,3 tour/s
		{ "Bowling", "Pins1", 0.6, "Z", 66, 0, 0 }, -- couchées entre deux coups
		{ "Bowling", "Pins1", 1.2, "Z", 0, 0, 0 }, -- relevées au coup suivant
		{ "Bowling", "Ball3", 0.6, "X", 0, 0, -0.75 }, -- avancée de 0,75
		{ "Forge", "Hammer", 0.6, "X", 0, 0, 0 }, -- marteau retombé au coup
		{ "Turtle", "FlipL", 5 / 9, "Z", -13, 0, 0 }, -- demi-battement : angle plein, d'un seul côté
		{ "Hamster", "HamBody", 0.6, "X", 0, 0, 0 }, -- 1,5 aller-retour : en haut du pas, 0,3
		{ "Castle", "Dragon", 1, "X", 0, 0.05, 0 },
		{ "Pizzeria", "Fire", 5 / 12, "Z", 4, 0, 0 }, -- quart de battement après 1 : 4°
	}
	HAND[7][6] = 0.3
	for _, h in HAND do
		local m, pieces = build(h[1], plot)
		run(me, true)
		HEARTBEAT:Fire(h[3])
		local p = pieces[h[2]]
		local r = math.rad(h[5])
		local turn = CFrame.Angles(if h[4] == "X" then r else 0, 0, if h[4] == "Z" then r else 0)
		check(same(p.part.CFrame, p.rest * CFrame.new(0, h[6], h[7]) * turn), `{h[1]}.{h[2]} à {string.format("%.2f", h[3])} s : {h[5]}°, {h[6]}, {h[7]}`)
		run(me, false)
		m.Parent = nil
		flush()
	end
end

-- Autre joueur : vu animé chez moi aussi. Hors champ (téléphone, MobilePerfLite) : aucune écriture, puis juste à l'image du retour.
local m, pieces = build("Turtle", plot2)
run(other, true)
tick(STEP)
local p = pieces.FlipL
check(Ctl.IsAnimating(m) and same(p.part.CFrame, p.rest) == not ON, "tapis d'un autre joueur : animé aussi")
PERFLITE = true
workspace.CurrentCamera.ViewportSize = V2(800, 400)
workspace.CurrentCamera.FieldOfView = 70
workspace.CurrentCamera.CFrame = CFrame.new(30, 10, 60) * CFrame.Angles(0, math.pi, 0) -- dos au tapis
local before = p.part._writes.CFrame or 0
tick(STEP, 4)
check((p.part._writes.CFrame or 0) == before, "hors du champ : aucune écriture")
workspace.CurrentCamera.CFrame = CFrame.new(30, 10, 60)
tick(STEP)
check(same(p.part.CFrame, if ON then p.rest * motion(p.attrs, 6 * STEP) else p.rest), "retour dans le champ : la pièce est où elle doit être")
run(other, false)
PERFLITE = false

-- Attribut mal posé (RunHit sans RunPeriod) : une ligne, la bande défile, pas d'erreur à chaque image.
MODELS.Bad = { bursts = { { "Sparks" } }, pieces = { Hammer = { RunAxis = "X", RunHit = 16 } } }
warns = {}
local bad = build("Bad", plot)
run(me, true)
tick(STEP, 5)
check(Ctl.IsAnimating(bad) and #warns == (if ON then 1 else 0) and bad.Belt.BeltTexture.OffsetStudsV > 0, `attribut mal posé : {#warns} ligne, bande en marche`)

-- 3. Sorting (L-1016, Clément 24/12) : les colis suivent le convoyeur et reviennent en boucle -----------------------
-- Ligne écrite à la main, 37 attaches comme son modèle : 9 studs vers +X (Path01 à Path19), virage à 90° vers la droite, puis
-- 9 studs vers +Z (Path19 à Path37) : 18 studs, un tour en 1 / 0,15 s, donc 2,7 studs par seconde.
bad.Parent = nil
run(me, false)
do
	local mt = getmetatable(CFrame.new()) -- Lerp de Roblox pour ces lignes : droites, tournées autour de Y seulement
	local before = mt.__index
	mt.__index = function(cf, k)
		if k ~= "Lerp" then return before(cf, k) end
		return function(a, b, f)
			local angle = math.atan2(a.RightVector:Cross(b.RightVector).Y, a.RightVector:Dot(b.RightVector))
			return CFrame.new(a.Position + (b.Position - a.Position) * f) * a.Rotation * CFrame.Angles(0, angle * f, 0)
		end
	end
end
local PHASES = { 0.05, 0.2, 0.35, 0.5, 0.65, 0.9 }
local function sorting(points)
	local model = newInst("Model", "Treadmill")
	setp(model, "Pivot", AT)
	newInst("Texture", "BeltTexture", newInst("Part", "Belt", model))
	local frame = newInst("Part", "Frame", model)
	setp(frame, "CFrame", AT)
	for i = 1, points do
		local at = if i <= 19 then CFrame.new((i - 1) * 0.5, 2, 5) else CFrame.new(9, 2, 5 + (i - 19) * 0.5)
		setp(newInst("Attachment", string.format("Path%02d", i), frame), "WorldCFrame", AT * at * CFrame.Angles(0, if i <= 19 then 0 else -math.pi / 2, 0))
	end
	newInst("Folder", "RunBurst", newInst("Folder", "SortingFX", model))
	local parcels = {}
	for i, phase in PHASES do
		-- Posé sur la ligne à sa place, 0,4 stud au-dessus et un peu tourné ; un colis en deux pièces (carton et étiquette).
		local x = phase * 18
		local on = if x <= 9 then CFrame.new(x, 2, 5) else CFrame.new(9, 2, 5 + x - 9) * CFrame.Angles(0, -math.pi / 2, 0)
		local rest = AT * on * CFrame.new(0, 0.4, 0.1) * CFrame.Angles(0, 0.2, 0)
		local parcel = newInst("Model", `Parcel{i}`)
		setp(parcel, "Pivot", rest)
		local box, tag = newInst("MeshPart", "Box", parcel), newInst("MeshPart", "Tag", parcel)
		setp(box, "CFrame", rest) setp(box, "Size", Vector3.new(1.2, 0.8, 1))
		setp(tag, "CFrame", rest * CFrame.new(0.2, 0.42, 0)) setp(tag, "Size", Vector3.new(0.4, 0.04, 0.4))
		for k, v in { RunPath = 0.15, RunPhase = phase, RunStep = V2(0.05, 0), RunTempo = 3 } do parcel:SetAttribute(k, v) end
		parcel.Parent = model
		parcels[i] = { box = box, tag = tag, box0 = box.CFrame, tag0 = tag.CFrame }
	end
	model.Parent = plot
	CollectionService:AddTag(model, "Treadmill")
	return model, parcels
end
local function size(p, k) return nearV(p.box.Size, Vector3.new(1.2, 0.8, 1) * k, 1e-6) and nearV(p.tag.Size, Vector3.new(0.4, 0.04, 0.4) * k, 1e-6) end
local function rest(parcels) for _, p in parcels do if not (same(p.box.CFrame, p.box0) and same(p.tag.CFrame, p.tag0) and size(p, 1)) then return false end end return true end
do
	local model, parcels = sorting(37)
	run(me, true)
	check(rest(parcels), "Sorting : au départ, chaque colis est exactement à sa place")
	HEARTBEAT:Fire(1) -- une seconde : 2,7 studs plus loin sur la ligne
	local line = AT * CFrame.new(0, 0.4, 0) -- places écrites à la main, à 0,4 au-dessus de la ligne
	local want = { -- { x, z } de la ligne après 1 s : départ 0,9 / 3,6 / 6,3 (droite), 9 / 11,7 / 16,2 (après le virage)
		{ 3.6, 5 }, { 6.3, 5 }, { 9, 5 }, { 9, 7.7 }, { 9, 10.4 }, { 0.9, 5 }, -- le 6e a fini la ligne (18) et repart du début
	}
	for i, w in want do
		local p = parcels[i]
		local turned = i == 4 or i == 5
		if i == 3 then continue end -- au point du virage : son décalage de 0,1 dépend du demi-angle, pas noté ici
		local at = line * CFrame.new(w[1], 2, w[2]) * CFrame.Angles(0, if turned then -math.pi / 2 else 0, 0) * CFrame.new(0, 0, 0.1) * CFrame.Angles(0, 0.2, 0)
		check(same(p.box.CFrame, if ON then at else p.box0), `Sorting : colis {i} après 1 s : {if ON then "avancé de 2,7 studs" else "immobile"}`)
		check(same(p.tag.CFrame, p.box.CFrame * CFrame.new(0.2, 0.42, 0)) and size(p, 1), `Sorting : colis {i}, étiquette collée, taille entière`)
	end
	-- Un tour, image par image : aucun saut visible (0,045 stud par image), et chacun revient à sa place.
	run(me, false)
	run(me, true)
	local worst, small, moved = 0, 1, 0
	local last = {}
	for i, p in parcels do last[i] = p.box.CFrame.Position end
	for _ = 1, 400 do -- 400 images à 60 par seconde = 6,667 s = un tour
		HEARTBEAT:Fire(1 / 60)
		for i, p in parcels do
			local d = (p.box.CFrame.Position - last[i]).Magnitude
			last[i] = p.box.CFrame.Position
			local k = p.box.Size.X / 1.2
			small = math.min(small, k)
			moved += d
			if k > 0.06 then worst = math.max(worst, d) end -- le retour au début se fait à 5 % de la taille
		end
	end
	if ON then
		check(worst > 0.04 and worst <= 0.1, `Sorting : jamais plus de 0,1 stud par image quand le colis se voit ({worst})`)
		check(math.abs(small - 0.05) < 1e-6, `Sorting : réduit à 5 % au bout de la ligne ({small})`)
		check(moved > 100, `Sorting : les six colis avancent ({moved} studs)`)
	else
		check(moved == 0, "Sorting, coupé : rien ne bouge")
	end
	check(rest(parcels), "Sorting : après un tour, chaque colis est revenu à sa place, à sa taille")
	HEARTBEAT:Fire(0.6) -- le 6e est presque au bout : petit
	me:SetAttribute("VfxEnabled", false)
	tick(STEP, 3)
	check(rest(parcels), "Sorting : VISUAL EFFECTS OFF, places et tailles rendues")
	me:SetAttribute("VfxEnabled", nil)
	tick(STEP, 3)
	run(me, false)
	check(rest(parcels), "Sorting : arrêt, places et tailles rendues")
	model.Parent = nil
	-- Sans la ligne (ancien modèle) : les colis tremblent sur place, comme avant.
	local old, still = sorting(0)
	run(me, true)
	HEARTBEAT:Fire(1 / 6) -- 0,05 stud × 0,5556 (départ en 0,3 s) × 0,9755 (sinus à 0,55 tour) = 0,0271
	local up = still[1].box.CFrame.Position - still[1].box0.Position
	check(nearV(up, Vector3.new(0, if ON then 0.0271 else 0, 0), 1e-4), `sans Path01 : le mouvement d'avant ({up})`)
	run(me, false)
	old.Parent = nil
end

print(`banc tapisneufs {MODE} : {CHECKS} vérification(s), {FAILS} échec(s)`)

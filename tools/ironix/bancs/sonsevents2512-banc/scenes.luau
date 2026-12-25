-- sonsevents2512, partie « scènes » (collé après court.luau de scenes2412-banc) : vrais CutsceneController, Scene, Shared/Cutscene/Sounds,
-- MomentSounds et BatController. Attentes en littéraux : heures de la note de Clément (film court : du clic ; long et police : de la première
-- image). VARIANTE : pose, absent, coupe (voir ecrans.luau).
local ALL = { "HomeRun_Launch", "HomeRun_Glass", "HomeRun_Wall", "HomeRun_Flight", "HomeRun_Star", "HomeRun_Catch", "HomeRun_Crash", "Police_Cage" }
local POSE = VARIANTE == "pose"
local sounds = folder(ASSETS, "Sounds")
make("Sound", { Name = "SwingBat_Hit" }, sounds)
if VARIANTE ~= "absent" then
	for _, name in ALL do make("Sound", { Name = name }, sounds) end
end
local gone = {} -- heure où chaque son joué est retiré
local function journal()
	local list = {}
	for _, e in SOUND_LOG do
		if e.action == "Play" and table.find(ALL, e.name) then table.insert(list, e) end
	end
	return list
end
local function one(name)
	local list = {}
	for _, e in journal() do
		if e.name == name then table.insert(list, e) end
	end
	return list
end
HEARTBEAT:Connect(function()
	for _, e in journal() do
		if gone[e.sound] == nil and e.sound.Parent == nil then gone[e.sound] = serverNow() end
	end
end)
local OFFSET = serverNow() - now() -- SOUND_LOG est à l'horloge locale
local function heard(name, from, want, eps)
	local list = one(name)
	if not POSE then
		check(#list == 0, `{name} : rien`)
		return
	end
	check(#list == 1, `{name} : une fois ({#list})`)
	if list[1] then
		local t = list[1].t + OFFSET - from
		check(near(t, want, eps or 0.03), `{name} à {want} s ({t})`)
		check(list[1].sound.ClassName == "Sound", `{name} : un son`)
	end
end
local function never(...)
	for _, name in { ... } do check(#one(name) == 0, `{name} : pas dans ce film`) end
end
local function flightEnds(from, want)
	local e = one("HomeRun_Flight")[1]
	if POSE then check(e and gone[e.sound] and near(gone[e.sound] - from, want, 0.05), `le vol se tait à {want} s ({e and gone[e.sound] and gone[e.sound] - from})`) end
end
local function batHits() -- le vrai coup encore audible sur quelqu'un
	local n = 0
	for _, e in SOUND_LOG do
		n += if e.action == "Play" and e.name == "SwingBat_Hit" and e.sound.Parent ~= nil then 1 else 0
	end
	return n
end

-- Film court : une vitre, chez le frappeur (H) ou l'éjecté (V).
function RUN.courtsons()
	local viewer = start()
	robbed(20, -10)
	assert(hitNow() == 2, "le coup porte")
	at2(0.62)
	check(soundCount("Play", "SwingBat_Hit") >= 1, "le vrai coup de batte part")
	check(batHits() == (if POSE then 0 else soundCount("Play", "SwingBat_Hit")), `un seul son pour le coup : le neuf s'il est posé ({batHits()})`)
	if POSE then
		check(#one("HomeRun_Launch") == 1 and one("HomeRun_Launch")[1].t + OFFSET - T0 < 0.25, "le coup, dès la première image")
	end
	never("HomeRun_Flight", "HomeRun_Glass")
	at2(0.9)
	heard("HomeRun_Flight", T0, 0.634)
	at2(1.1)
	heard("HomeRun_Glass", T0, 0.97, 0.05) -- vitre à 29,4 studs, 0,98 s pour 30 d'après sa note
	at2(2.7)
	never("HomeRun_Star", "HomeRun_Crash")
	atServer(9)
	flightEnds(T0, if VIEW == "Hitter" then 2.83 else 5.583)
	if VIEW == "Hitter" then
		heard("HomeRun_Star", T0, 2.83)
		never("HomeRun_Crash")
	else
		heard("HomeRun_Crash", T0, 5.583)
		never("HomeRun_Star")
	end
	never("HomeRun_Wall", "HomeRun_Catch", "Police_Cage")
	check(#one("HomeRun_Launch") == (if POSE then 1 else 0) and stage() == nil and viewer ~= nil, "le coup une fois, scène rendue")
end
-- Film court : un mur.
function RUN.courtsonsmur()
	start()
	for index = 0, 7 do
		local turn = CFrame.Angles(0, math.rad(45 * index), 0)
		make("Part", { Name = "Batiment", Anchored = true, CFrame = CFrame.new(-60, 20, 0) * turn * CFrame.new(0, 0, -12), Size = Vector3.new(14, 60, 1) }, HUB)
	end
	chased(-60, 0)
	assert(hitNow() == 2, "le coup porte")
	at2(0.7)
	never("HomeRun_Wall")
	at2(1.2)
	heard("HomeRun_Wall", T0, 0.78, 0.05) -- mur à 11,5 studs : entre 0,74 et 0,82 s
	never("HomeRun_Glass")
end
-- Film court coupé en plein vol : plus un son.
function RUN.courtsonscoupe()
	local viewer = start()
	robbed(20, -10)
	assert(hitNow() == 2, "le coup porte")
	at2(1.2)
	check(#one("HomeRun_Flight") == (if POSE then 1 else 0), "il vole")
	viewer:SetAttribute("RevealProtected", true) -- une caisse s'ouvre
	advance(0.05)
	local alive = 0
	for _, e in journal() do alive += if e.sound.Parent ~= nil then 1 else 0 end
	check(stage() == nil and playing().Last == "Unbox", "scène coupée")
	check(alive == 0, `le vol et le reste se taisent avec elle ({alive})`)
	local count = #journal()
	advance(6)
	check(#journal() == count, "et rien ne part après")
end
-- Film long.
function RUN.sonslong()
	start()
	heist()
	assert(strike(), "le coup porte")
	at(2.7)
	never(table.unpack(ALL))
	at(12)
	heard("HomeRun_Launch", T0, 2.85, 0.06)
	heard("HomeRun_Flight", T0, 3.317, 0.06)
	heard("HomeRun_Glass", T0, 3.5, 0.06)
	flightEnds(T0, if VIEW == "Hitter" then 5.51 else 8.266)
	if VIEW == "Hitter" then heard("HomeRun_Star", T0, 5.51, 0.06) else heard("HomeRun_Crash", T0, 8.266, 0.06) end
	never(if VIEW == "Hitter" then "HomeRun_Crash" else "HomeRun_Star", "HomeRun_Wall", "HomeRun_Catch", "Police_Cage")
end
-- Arrestation.
function RUN.sonspolice()
	start()
	assert(arrest(60, "attrapé"), "la scène part")
	at(3.8)
	heard("HomeRun_Catch", T0, 0.95, 0.06)
	never("Police_Cage")
	at(9)
	heard("Police_Cage", T0, 3.91, 0.06) -- 3,900 s : 19° ; 3,917 s : 3°
	check(#one("Police_Cage") == (if POSE then 1 else 0), "sa réouverture dans la boutique ne claque pas")
	never("HomeRun_Launch", "HomeRun_Flight", "HomeRun_Glass", "HomeRun_Wall", "HomeRun_Star", "HomeRun_Crash")
end

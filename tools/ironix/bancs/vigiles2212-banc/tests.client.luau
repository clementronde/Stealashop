--!nocheck
-- Banc vigiles2212, partie client (vrais GuardLifeController, ChaseFeelController, WitnessController, ChaseController). Les
-- attributs du serveur sont posés à la main ; attentes en littéraux, reprises de la note de Clément.
buildFeelAssets()
make("BillboardGui", { Name = "BB_Witness", Size = UDim2.new(2, 0, 2, 0) }, UI_FOLDER)
make("TextLabel", { Name = "Mark", Text = "?" }, UI_FOLDER.BB_Witness)
if ACCESSOIRES then
	local note = make("BillboardGui", { Name = "BB_GuardNote", Size = UDim2.new(1, 0, 1, 0), Enabled = false }, UI_FOLDER)
	make("ImageLabel", { Name = "Icon", ImageTransparency = 0 }, note)
	make("ImageLabel", { Name = "IconDouble", ImageTransparency = 0 }, note)
	local z = make("BillboardGui", { Name = "BB_GuardSnore", Size = UDim2.new(1, 0, 1, 0), Enabled = false }, UI_FOLDER)
	make("ImageLabel", { Name = "Icon", ImageTransparency = 0 }, z)
	local box = folder(folder(ASSETS, "Guards"), "Vigile_Accessoires")
	local chair = make("Model", { Name = "Chaise" }, box)
	chair.PrimaryPart = make("Part", { Name = "Seat", Size = Vector3.new(2, 1, 2), CFrame = CFrame.new(0, 0.5, 0), PivotOffset = CFrame.new(0, -0.5, 0) }, chair)
	local whistle = make("Model", { Name = "Sifflet" }, box)
	whistle.PrimaryPart = make("Part", { Name = "Handle", Size = Vector3.new(0.3, 0.3, 0.3) }, whistle)
	for i = 1, 3 do
		make("Sound", { Name = "Guard_Hum_" .. i, SoundId = "rbxassetid://90" .. i, Volume = 0.8 }, SOUNDS_FOLDER)
	end
end
for _, store in STORES do
	store.Window:SetAttribute("Broken", false)
end

local alice = newPlayer("Alice")
local X = 65 -- STORE_Z1_Left
spawnCharacter(alice, Vector3.new(X, 3, -30), Vector3.new(0, 0, -1))
aimCamera(Vector3.new(X, 8, -20), Vector3.new(0, 0, -1))
local ACTIVE = folder(Workspace, "ActiveGuards")
startClient(alice)
local Life = clientModule("GuardLifeController")

local ANIMS = { "GuardStrollIdle", "GuardHuh", "GuardHush", "WhistleRun", "WhistleGiant", "GuardDoze", "GuardWake" }
local function guardAt(x, z, scale)
	local model = make("Model", { Name = "Guard_Z1" })
	local root = make("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(x, 3, z) }, model)
	make("Part", { Name = "Head", CFrame = CFrame.new(x, 5, z) }, model)
	make("Part", { Name = "RightHand", CFrame = CFrame.new(x + 1, 3, z) }, model)
	model.PrimaryPart = root
	local acc = make("Model", { Name = "ACC_Z1_Hachoir" }, model)
	make("Part", { Name = "Blade" }, acc)
	local lamp = make("Model", { Name = "TOOL_Guard_Flashlight" }, model)
	make("Part", { Name = "Handle" }, lamp)
	local humanoid = make("Humanoid", { Name = "Humanoid", HipHeight = 2 }, model)
	make("Animator", { Name = "Animator" }, humanoid)
	local anims = folder(model, "Animations")
	for i, name in ANIMS do
		make("Animation", { Name = name, AnimationId = "rbxassetid://" .. 700 + i }, anims)
	end
	rawset(model, "_scale", scale)
	model.Parent = ACTIVE
	return model
end
-- Comme Guard/Life : l'état en dernier.
local function post(model, state, duration, since)
	local t = Workspace:GetServerTimeNow()
	model:SetAttribute("GuardLifeStore", if state then "STORE_Z1_Left" else nil)
	model:SetAttribute("GuardLifeAt", if state then t - (since or 0) else nil)
	model:SetAttribute("GuardLifeUntil", if duration then t + duration else nil)
	model:SetAttribute("GuardLife", state)
end
local function signs(name)
	local out = {}
	for _, child in alice.PlayerGui:GetChildren() do
		if child.Name == name then
			table.insert(out, child)
		end
	end
	return out
end
local function clientFolder(name)
	local f = Workspace:FindFirstChild("GuardLife")
	return if f then f:FindFirstChild(name) else nil
end
local function count(name, from)
	local n = 0
	for i = (from or 0) + 1, #PLAYED do
		if PLAYED[i].name == name then
			n += 1
		end
	end
	return n
end
local function near(a, b, eps)
	return math.abs(a - b) <= (eps or 0.05)
end
local maxNotes = 0
ON_FRAME = function()
	stepTracks(1 / 30)
	maxNotes = math.max(maxNotes, #signs("BB_GuardNote"))
end
local g = guardAt(X, -45)
local blade, lamp = g.ACC_Z1_Hachoir.Blade, g.TOOL_Guard_Flashlight.Handle
local N = if ACCESSOIRES then 1 else 0

section("A. Vigile sans état (nuit, police, animations absentes, interrupteur coupé)")
advance(2)
check(#PLAYED == 0 and blade.LocalTransparencyModifier == 0 and clientFolder("Chaise") == nil, "A1 rien joué, rien caché, rien posé")
if not LIFE_ON then
	g:SetAttribute("TargetUserId", alice.UserId)
	serverFire("ChaseState", alice, true, g)
	advance(0.4)
	check(#sfx("Chase_Whistle") == 0, "A2 coupé : pas encore de sifflet à 0,4 s")
	advance(0.2)
	check(#sfx("Chase_Whistle") == 1, "A3 coupé : Chase_Whistle à 0,5 s, comme avant, même avec les animations dans le modèle")
	advance(5)
	check(#sfx("Chase_Whistle") == 1 and #PLAYED == 0, "A4 une seule fois, aucune animation")
	summary("scénario")
	return
end

section("B. Ronde et pauses")
post(g, "Walk")
advance(0.3)
check(#PLAYED == 0, "B1 en marche : aucune animation du client par-dessus Walk")
check(blade.LocalTransparencyModifier == 1 and lamp.LocalTransparencyModifier == 0, "B2 objet de la main gauche caché, lampe gardée")
local rec = Life.GetState(g)
rec.silenceUntil = 0
post(g, "Pause", 3)
local began = now()
advance(0.1)
local pose = playing(g, "GuardStrollIdle")
check(pose ~= nil and pose.Priority == "Enum.AnimationPriority.Movement", "B3 pause : GuardStrollIdle au-dessus de l'Idle du serveur (" .. tostring(pose and pose.Priority) .. ")")
local duration = if SON_ON then { 2.7, 2.5 } else { 2.4 }
check(playing(g, "GuardHush") == nil and table.find(duration, math.round((rec.phraseEnd - began) * 10) / 10) ~= nil, "B4 une phrase de 4 battements, lèvres qui sifflent (" .. rec.phraseEnd - began .. " s)")
check(#signs("BB_GuardNote") == N, "B5 une note au premier battement")
advance(2.75)
check(playing(g, "GuardHush") ~= nil and rec.phraseEnd == nil, "B6 phrase finie : lèvres fermées (GuardHush)")
check(maxNotes == 3 * N, "B7 trois notes en l'air au plus (" .. maxNotes .. ")")
local wait = rec.silenceUntil - now()
check(wait > 5 and wait <= 15, "B8 silence de 6 à 15 s ensuite")
post(g, "Walk")
advance(0.1)
check(playing(g, "GuardStrollIdle") == nil and playing(g, "GuardHush") == nil, "B9 il repart : poses du client arrêtées")
advance(2)
check(#signs("BB_GuardNote") == 0, "B10 les notes ont fini leur vie")
rec.silenceUntil = 0
post(g, "Pause", 2)
advance(0.1)
check(rec.phraseEnd == nil and playing(g, "GuardHush") ~= nil, "B11 pause de 2 s : pas de phrase coupée en deux, il se tait")
post(g, "Walk")
advance(0.3)

section("C. Dix minutes de ronde (pauses de 1,5 à 3 s)")
local rng, cut, starts, last, shortest = Random.new(4), 0, 0, nil, math.huge
local t0 = now()
while now() - t0 < 600 do
	local pause = rng:NextNumber(1.5, 3)
	local ends = now() + pause
	post(g, "Pause", pause)
	while now() < ends do
		local was = rec.phraseEnd
		advance(1 / 30)
		if rec.phraseEnd and not was then
			starts += 1
			if last then
				shortest = math.min(shortest, now() - last)
			end
			if rec.phraseEnd > ends + 0.05 then
				cut += 1
			end
		elseif was and not rec.phraseEnd then
			last = now()
		end
	end
	post(g, "Walk")
	advance(5.6)
end
print(string.format("  mesure : %d phrases en 10 min (une toutes les %.0f s), silence le plus court %.1f s", starts, 600 / math.max(starts, 1), shortest))
check(starts >= 5 and cut == 0, "C1 des phrases, toutes entières dans leur pause (" .. starts .. ", dépassant " .. cut .. ")")
check(shortest >= 5.9, "C2 jamais moins de 6 s de silence entre deux phrases")
if SON_ON then
	local repeats = 0
	for i = 2, #AUDIO_PLAYS do
		if AUDIO_PLAYS[i].asset == AUDIO_PLAYS[i - 1].asset then
			repeats += 1
		end
	end
	check(#AUDIO_PLAYS >= starts and repeats == 0, "C3 jamais deux fois la même phrase de suite")
end

section("D. Il remarque quelqu'un")
advance(3)
rec.silenceUntil = 0
post(g, "Pause", 3)
advance(1)
local before = #PLAYED
post(g, "Notice")
advance(0.1)
check(count("GuardHuh", before) == 1 and playing(g, "GuardStrollIdle") == nil, "D1 GuardHuh à la place de la pose")
advance(0.2)
check(rec.phraseEnd == nil, "D2 mélodie coupée à Freeze")
advance(0.9)
if ACCESSOIRES then
	local note = signs("BB_GuardNote")[1]
	check(note ~= nil and near(note.StudsOffsetWorldSpace.Y, -4.7, 0.3), "D3 note tombée au sol (décalage " .. tostring(note and note.StudsOffsetWorldSpace.Y) .. " sous la tête)")
	check(note ~= nil and note.StudsOffsetWorldSpace.Z > 1, "D4 devant lui, côté caméra")
end
advance(0.6)
check(#signs("BB_GuardNote") == 0, "D5 notes effacées vers 1,5 s")
post(g, nil)
advance(0.1)
check(playing(g, "GuardHuh") == nil and blade.LocalTransparencyModifier == 0, "D6 il trotte : GuardHuh coupé, objet rendu")
advance(1)
post(g, "Pause", 3)
advance(0.1)
check(rec.phraseEnd ~= nil, "D7 rien vu : il reprend par une phrase, sans silence")
post(g, "Walk")
advance(3)

section("E. Départ en poursuite")
before = #PLAYED
g:SetAttribute("TargetUserId", alice.UserId)
post(g, nil)
serverFire("ChaseState", alice, true, g)
advance(1)
check(#sfx("Chase_Whistle") == 0, "E1 annoncé mais pas parti : le sifflet attend son geste")
post(g, "Chase")
advance(0.2)
check(playing(g, "WhistleRun") ~= nil and lamp.LocalTransparencyModifier == 1 and blade.LocalTransparencyModifier == 1, "E2 WhistleRun, lampe et objet cachés")
check((clientFolder("Sifflet") ~= nil) == ACCESSOIRES, "E3 sifflet en main")
if ACCESSOIRES then
	local handle = clientFolder("Sifflet").Handle
	check(handle.Anchored == false and handle.CanCollide == false and near((handle.Position - g.RightHand.Position).Magnitude, 0), "E3b sifflet dans la main droite, ni ancré ni solide (il ne retient pas le vigile)")
end
check(#sfx("Chase_Whistle") == 0, "E4 pas de son avant le marqueur")
advance(0.15)
check(#sfx("Chase_Whistle") == 1, "E5 son au marqueur Whistle (0,27 s)")
advance(0.55)
check(clientFolder("Sifflet") == nil, "E6 sifflet rangé après 0,83 s")
advance(0.2)
check(lamp.LocalTransparencyModifier == 0 and blade.LocalTransparencyModifier == 0, "E7 après le geste, lampe et objet rendus")
advance(4)
check(#sfx("Chase_Whistle") == 1, "E8 un seul coup de sifflet dans la poursuite")
post(g, nil)
serverFire("ChaseState", alice, false)
advance(0.5)
NO_MARKER = "Whistle"
serverFire("ChaseState", alice, true, g)
post(g, "Chase")
advance(2.3)
check(#sfx("Chase_Whistle") == 1, "E9 marqueur absent : on attend")
advance(0.4)
check(#sfx("Chase_Whistle") == 2, "E10 puis le sifflet part quand même (secours)")
NO_MARKER = nil
post(g, nil)
advance(0.1)
post(g, "Chase")
advance(0.3)
post(g, nil) -- capture pendant le geste
advance(0.1)
check(playing(g, "WhistleRun") == nil and clientFolder("Sifflet") == nil and lamp.LocalTransparencyModifier == 0 and blade.LocalTransparencyModifier == 0, "E11 geste coupé : tout est rendu")
serverFire("ChaseState", alice, false)
advance(0.5)
before = #PLAYED
post(g, "Chase", nil, 3)
advance(0.3)
check(#PLAYED == before and lamp.LocalTransparencyModifier == 0, "E12 joueur arrivé 3 s après le départ : pas de sifflet en retard")
post(g, nil)
rawset(g, "_scale", 1.5)
advance(0.1)
post(g, "Chase")
advance(0.1)
check(playing(g, "WhistleGiant") ~= nil and playing(g, "WhistleRun") == nil, "E13 vigile agrandi : WhistleGiant")
post(g, nil)
advance(2)

section("F. Sommeil")
g:SetAttribute("WitnessState", "Watch")
post(g, "Sleep", 20)
local slept = now()
advance(0.1)
local doze = playing(g, "GuardDoze")
check(doze ~= nil and doze.Priority == "Enum.AnimationPriority.Movement", "F1 GuardDoze")
local chair = clientFolder("Chaise")
check((chair ~= nil) == ACCESSOIRES, "F2 chaise sous lui")
if chair then
	local seat = chair.Seat
	check(not seat.CanCollide and not seat.CanQuery and not seat.CanTouch and seat.Anchored, "F3 chaise sans collision, ni rayon, ni contact")
	check(chair:GetScale() == 1.5, "F4 chaise à l'échelle du vigile")
	check(near(chair:GetPivot().Position.X, X) and near(chair:GetPivot().Position.Y, 0) and near(chair:GetPivot().Position.Z, -45), "F5 posée au sol, sous lui")
end
advance(1.4)
local z = signs("BB_GuardSnore")
check(#z == 3 * N, "F6 trois « Z » au premier ronflement")
if #z == 3 then
	check(near(z[1].Size.X.Scale, 0.6) and near(z[2].Size.X.Scale, 0.8) and near(z[3].Size.X.Scale, 1), "F7 petit, moyen, grand")
	check(z[1].StudsOffset.X < z[2].StudsOffset.X and z[2].StudsOffset.Y < z[3].StudsOffset.Y, "F8 en diagonale")
end
advance(slept + 19 - now())
check(playing(g, "GuardWake") == nil and playing(g, "GuardDoze") ~= nil, "F9 une seconde avant la fin : il dort encore")
advance(0.3)
check(playing(g, "GuardWake") ~= nil and playing(g, "GuardDoze") == nil, "F10 GuardWake dans les 0,87 dernières secondes")
g:SetAttribute("GuardLifeUntil", Workspace:GetServerTimeNow() + 20) -- boost racheté pendant le réveil
advance(0.1)
check(playing(g, "GuardWake") == nil and playing(g, "GuardDoze") ~= nil, "F11 racheté : il se rendort")
if ACCESSOIRES then
	check(clientFolder("Chaise") ~= nil and near(clientFolder("Chaise"):GetPivot().Position.Z, -45), "F12 et la chaise revient sous lui")
end
advance(20.2)
post(g, "Walk")
advance(0.3)
if ACCESSOIRES then
	local p = clientFolder("Chaise"):GetPivot()
	check(math.abs(p.Position.Z + 45) > 2.5, "F13 la chaise a reculé (" .. fmt(math.abs(p.Position.Z + 45)) .. " studs)")
	check(math.abs(p.UpVector.Y) < 0.05, "F14 et elle est tombée")
end
advance(1.4)
check((clientFolder("Chaise") ~= nil) == ACCESSOIRES, "F15 encore là 1,7 s après le réveil")
advance(0.6)
check(clientFolder("Chaise") == nil and #signs("BB_GuardSnore") == 0, "F16 disparue 2 s après, plus de « Z »")

section("G. Distance, arrivée en cours, départ du vigile")
local far = guardAt(X + 110, -45)
before = #PLAYED
post(far, "Sleep", 60, 20)
advance(1)
check(#PLAYED == before and far.ACC_Z1_Hachoir.Blade.LocalTransparencyModifier == 0, "G1 à plus de 80 studs : rien")
moveTo(alice, Vector3.new(X + 110, 3, -30))
advance(0.4)
local late = playing(far, "GuardDoze")
check(late ~= nil and near(late.TimePosition, 20 + now() % 0.001 + 1.4 - 12, 0.4), "G2 il s'approche : endormi, au bon moment de la boucle (" .. tostring(late and late.TimePosition) .. ")")
check((clientFolder("Chaise") ~= nil) == ACCESSOIRES, "G3 avec sa chaise")
moveTo(alice, Vector3.new(X, 3, -30))
advance(0.4)
check(playing(far, "GuardDoze") == nil and clientFolder("Chaise") == nil and far.ACC_Z1_Hachoir.Blade.LocalTransparencyModifier == 0, "G4 il s'éloigne : tout est démonté")
moveTo(alice, Vector3.new(X + 110, 3, -30))
advance(1)
far:Destroy()
advance(0.1)
check(clientFolder("Chaise") == nil and #signs("BB_GuardSnore") == 0, "G5 vigile retiré : rien ne reste")
moveTo(alice, Vector3.new(X, 3, -30))
advance(1)

section("H. Loupe et « ! » de BB_Witness")
local Gauge = sharedModule("WitnessGauge", "client")
addTag(g, Gauge.GuardTag)
g:SetAttribute(Gauge.StateAttribute, "Call")
g:SetAttribute(Gauge.FillAttribute, 1)
g:SetAttribute(Gauge.RateAttribute, 0)
g:SetAttribute(Gauge.AtAttribute, Workspace:GetServerTimeNow())
post(g, "Walk")
advance(0.2)
check(#signs("BB_Witness") == 1, "H1 témoin : éveillé, la bulle se montre")
post(g, "Sleep", 10)
advance(0.2)
check(#signs("BB_Witness") == 0, "H2 endormi : ni loupe ni « ! »")
post(g, "Walk")
g:SetAttribute(Gauge.StateAttribute, nil)
advance(4)

section("I. Son du sifflotement")
if SON_ON and ACCESSOIRES then
	rec.silenceUntil = 0
	local plays = #AUDIO_PLAYS
	post(g, "Pause", 3)
	advance(0.1)
	local a = rec.audio
	check(#AUDIO_PLAYS == plays + 1 and a ~= nil and a.filter.Frequency == 1100 and near(a.fader.Volume, 0.6, 0.001), "I1 étouffé derrière la vitre : 1100 Hz, 0,6")
	local curve = g.Head.GuardLife_AudioEmitter.Curve
	check(curve[15] == 1 and curve[30] == 0.6 and curve[50] == 0.25 and curve[75] == 0, "I2 portée 75 studs")
	STORES[1].Window:SetAttribute("Broken", true)
	advance(0.1)
	check(a.filter.Frequency > 3000 and a.filter.Frequency < 8000, "I3 vitre cassée : passage progressif (" .. fmt(a.filter.Frequency) .. " Hz à mi-chemin)")
	advance(0.15)
	check(near(a.filter.Frequency, 20000, 1) and near(a.fader.Volume, 1, 0.001) and #AUDIO_PLAYS == plays + 1, "I4 clair en 0,2 s sans relancer le son")
	STORES[1].Window:SetAttribute("Broken", false)
	advance(0.55)
	check(near(a.filter.Frequency, 1100, 1), "I5 vitre refaite : étouffé en 0,5 s")
	post(g, "Notice")
	advance(0.3)
	check(a.player.IsPlaying == false and near(a.fader.Volume, 0, 0.001), "I6 repéré : mélodie coupée")
	local n = 0
	for _, inst in g:GetDescendants() do
		if string.find(inst.ClassName, "^Audio") or inst.ClassName == "Wire" then
			n += 1
		end
	end
	check(n == 7, "I7 un seul montage par vigile (" .. n .. " instances)")
	post(g, "Walk")
	alice:SetAttribute("SfxVolume", 0)
	rec.silenceUntil = 0
	post(g, "Pause", 3)
	advance(0.1)
	check(a.player.Volume == 0, "I8 réglage SOUND EFFECTS à 0 : muet")
	moveTo(alice, Vector3.new(X, 3, 33))
	post(g, "Walk")
	advance(1)
	plays = #AUDIO_PLAYS
	rec.silenceUntil = 0
	post(g, "Pause", 3)
	advance(0.2)
	check(rec.phraseEnd ~= nil and #AUDIO_PLAYS == plays, "I9 à 78 studs : il sifflote sans son")
	moveTo(alice, Vector3.new(X + 300, 3, -30))
	advance(0.5)
	check(g.Head:FindFirstChild("GuardLife_AudioPlayer") == nil, "I10 plus loin : montage retiré")
else
	local found = false
	for _, root in { g, CAMERA, SoundService } do
		for _, inst in root:GetDescendants() do
			found = found or string.find(inst.ClassName, "^Audio") ~= nil
		end
	end
	check(not found and #AUDIO_PLAYS == 0, "I0 son coupé : aucun instrument audio, aucun son")
end
check(not logHas("GuardLifeController]", nil, "client"), "Z aucune erreur du contrôleur")
summary("scénario")

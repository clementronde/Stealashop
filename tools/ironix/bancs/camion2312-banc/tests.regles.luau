--!nocheck
-- Règles de calcul et de contrat. Nombres : scene_camion.md (23/12), écrits à la main.
section("A. Interrupteurs et contrat")
for _, line in { "TruckCutscene = false", "TruckCutsceneDev = true", "TruckGuide = false", "TruckGuideDev = true" } do
	check(select(2, string.gsub(FEATURES_FILE, `\n\t{line},`, "")) == 1, `Config/Features : {line}, une fois`)
end
local ui = sharedModule("Contract/UI")
local spec
for _, s in ui.Screens do if s.Name == "UI_TruckGuide" then spec = s end end
check(spec ~= nil and spec.Optional == true, "UI_TruckGuide facultatif au contrat")
local Find = sharedModule("Contract/Find")
for _, e in spec.Elements do
	local found = Find.path(SCREEN, e.Path)
	check(found ~= nil and (e.Class == nil or found:IsA(e.Class)), `contrat : {e.Path} est dans l'écran de Clément, bonne classe`)
end
local listed = {}
for _, a in sharedModule("Contract/Attributes").FreeAttributes or {} do listed[a.Name] = true end
for _, group in sharedModule("Contract/Attributes") do
	if type(group) == "table" then for _, a in group do if type(a) == "table" and a.Name then listed[a.Name] = true end end end
end
for _, name in { "TruckZone", "TruckPosition", "TruckEndsAt", "TruckHP", "TruckMaxHP" } do check(listed[name], `attribut {name} au contrat`) end
for key, source in SOURCES do
	if string.find(key, "Truck") and not string.find(key, "Contract") and not string.find(key, "Config") then
		check(string.find(source, 'FindFirstChild("UI_EventTop")', 1, true) == nil, `{key} ne touche pas UI_EventTop (L-1030, autre lot)`)
	end
end

section("B. Protection lue par la batte et les vigiles (vrai code)")
for _, name in { "BatService", "GuardService" } do
	local source = SOURCES[`server/Services/{name}.luau`]
	local from = string.find(source, "local RevealState = {}", 1, true)
	local to = select(2, string.find(source, "return ok and value == true\nend", from, true))
	local state = loadstring(string.sub(source, from, to) .. "\nreturn RevealState")()
	local p = make("Player", { Name = "X" })
	check(state.IsProtected(p) == false, `{name} : personne n'est protégé au départ`)
	p:SetAttribute("TruckSceneSafe", true)
	check(state.IsProtected(p) == true, `{name} : protégé pendant la scène du camion`)
	p:SetAttribute("TruckSceneSafe", nil)
	p:SetAttribute("RevealProtected", true)
	check(state.IsProtected(p) == true, `{name} : l'ouverture d'une caisse protège toujours`)
end

section("C. Caméra : les places de la note")
local IMPACT = 2.205
check(near(TruckConfig.ArriveDriveTime + TruckConfig.ArriveSkidTime + TruckConfig.ArriveTipTime, IMPACT, 1e-9), "impact de la map courte : 2,205 s")
local X = Vector3.new(1, 0, 0)
local function view(spawnX, side, playerX, look, fov, root)
	root = root or Vector3.new(playerX, 0, 8)
	look = look or Vector3.new(79, 5, 0).Unit
	local flat = Vector3.new(look.X, 0, look.Z).Unit
	return Shots.New({ Impact = IMPACT, Spawn = Vector3.new(spawnX, 0, 0), Street = X, Side = side, Eye = root - flat * 29 + Vector3.new(0, 13.5, 0), Look = look, Fov = fov or 70, Root = root }), root
end
check(Shots.Side(Vector3.new(0.866, 0, 0.5), X) == 1 and Shots.Side(Vector3.new(0.866, 0, -0.5), X) == -1, "sens : zone 1 +1, zones 2 à 12 −1")
-- instant ; œil (X, haut, Z) ; champ : lignes « Zone 1 » et « Zone 4 » du tableau, puis les regards et champs de la recette
local TABLE = {
	{ 89.9, 1, { { 1.25, 43.9, 8.5, -10, 64 }, { 2.105, 47.9, 9.5, -13, 60 }, { 2.505, 50.9, 12, -14, 56 }, { 4.005, 53.9, 11.5, -14, 53 } }, { { 99.9, 13.5, 0 }, { 87.9, 11, -2 }, { 83.9, 9.2, -3.5 }, { 83.9, 9, -3.5 } } },
	{ 643.2, -1, { { 1.25, 597.2, 8.5, 10, 64 }, { 2.105, 601.2, 9.5, 13, 60 }, { 2.505, 604.2, 12, 14, 56 }, { 4.005, 607.2, 11.5, 14, 53 } }, { { 653.2, 13.5, 0 }, { 641.2, 11, 2 }, { 637.2, 9.2, 3.5 }, { 637.2, 9, 3.5 } } },
}
for zoneIndex, row in TABLE do
	for _, playerX in { 0, 260, 900 } do
		local v = view(row[1], row[2], playerX)
		for i, p in row[3] do
			local eye, at, fov = Shots.At(v, p[1])
			local want, look = Vector3.new(p[2], p[3], p[4]), Vector3.new(row[4][i][1], row[4][i][2], row[4][i][3])
			check(close(eye, want, 1e-6) and close((at - eye).Unit, (look - want).Unit, 1e-6) and near(fov, p[5]), `zone {({ 1, 4 })[zoneIndex]}, joueur à x {playerX}, {p[1]} s : œil {want}, champ {p[5]}`)
		end
		check(near(Shots.End(v), 4.555, 1e-9), "fin : impact + 2,35")
	end
end
local v = view(425.7, -1, 55)
local at0, recoil = Shots.At(v, 0), Shots.At(v, 0.28)
check(close(at0, Vector3.new(26, 13.5, 8)) and close(recoil, Vector3.new(23.5, 14.2, 8)), "0,28 s : la caméra du joueur, 2,5 studs plus loin")
check(near(Shots.Shake(v, IMPACT).Magnitude, 0.55, 1e-9) and near(Shots.Shake(v, IMPACT + 0.11).Magnitude, 0.2023, 1e-4) and Shots.Shake(v, IMPACT - 0.001).Magnitude == 0, "secousse : 0,55 à l'impact, 0,202 à + 0,11, rien avant")

section("D. Caméra : le code de Clément (cameraAt), image par image")
local from = string.find(LAB_SOURCE, "-- Caméras de la scène A", 1, true)
local to = string.find(LAB_SOURCE, "local function aim(", from, true)
assert(from and to, "cameraAt introuvable dans le fichier du LAB")
local function clement(spawnPos, spawnLook, playerPos)
	local fn = loadstring("local corridor, UP, spawnPos, spawnLook, playerPos, gates, ZONE, IMPACT = ...\n" .. string.sub(LAB_SOURCE, from, to - 1) .. "\nreturn cameraAt")
	return fn(X, Vector3.new(0, 1, 0), spawnPos, spawnLook, playerPos, { [1] = spawnPos }, 1, IMPACT)
end
for _, case in { { "à moins de 400 studs", 425.7, 55 }, { "à plus de 400 studs", 1113.5, 55 }, { "juste à 400 studs", 460, 91.5 }, { "plus loin que le camion", 235.2, 700 }, { "à côté du camion", 235.2, 235 } } do
	local spawnPos, playerPos = Vector3.new(case[2], 0, 0), Vector3.new(case[3], 0, 8)
	local cameraAt = clement(spawnPos, Vector3.new(0.866, 0, -0.5), playerPos)
	local mine = Shots.New({ Impact = IMPACT, Spawn = spawnPos, Street = X, Side = -1, Eye = playerPos - X * 29 + Vector3.new(0, 13.5, 0), Look = Vector3.new(79, 5, 0).Unit, Fov = 65, Root = playerPos })
	local worst, worstAt, count = 0, 0, 0
	for i = 0, 455 do
		local t = i / 100 + 0.0003 -- jamais pile au milieu du retour (4,28 s) : le saut y tombe à un arrondi près
		local eye, at, fov = cameraAt(t)
		local e2, a2, f2 = Shots.At(mine, t)
		local gap = math.max((eye - e2).Magnitude, 50 * ((at - eye).Unit - (a2 - e2).Unit).Magnitude, math.abs(fov - f2))
		count += 1
		if gap > worst then worst, worstAt = gap, t end
	end
	check(worst < 0.02 and count == 456, `joueur {case[1]} : même caméra que Clément sur {count} instants (pire écart {string.format("%.5f à %.2f s", worst, worstAt)})`)
end

section("E. Joueur tourné n'importe où")
local function angle(a, b) return math.deg(math.acos(math.clamp(a:Dot(b), -1, 1))) end
for _, spawnX in { 235.2, 1113.5, 89.9 } do
	for _, playerX in { 20, 700 } do
		for degrees = 0, 315, 45 do
			local a = math.rad(degrees)
			local look = Vector3.new(math.cos(a), -0.2, math.sin(a)).Unit
			local v2, root = view(spawnX, -1, playerX, look, 70)
			local eye, at, fov = Shots.At(v2, 0)
			local home = root - Vector3.new(look.X, 0, look.Z).Unit * 29 + Vector3.new(0, 13.5, 0)
			local ok = close(eye, home, 1e-3) and angle((at - eye).Unit, look) < 0.1 and fov == 70
			local shift = Vector3.new(3, 0, -2)
			local e2, a2, f2 = Shots.At(v2, 4.555, shift)
			ok = ok and close(e2, home + shift, 1e-3) and angle((a2 - e2).Unit, look) < 0.1 and near(f2, 70)
			-- au bout du demi-tour, la caméra regarde vers la course ; jamais plus de 25° par image (60 par s)
			local previous, spin, wide = nil, 0, 0
			for i = 0, 273 do
				local e, p, f = Shots.At(v2, i / 60, shift)
				local dir = (p - e).Unit
				ok = ok and dir.X == dir.X and f >= 53 and f <= 70
				wide = math.max(wide, math.abs(e.Z))
				if previous then
					local flatStep = angle(dir, previous)
					-- le saut d'une course « plus loin que le camion » retourne la caméra dans le monde, pas à l'écran
					if flatStep < 170 and not (flatStep > 25 and (i / 60 > 4 or i / 60 < 1.25) and not v2.Direct) then spin = math.max(spin, flatStep) end
				end
				previous = dir
			end
			check(ok, `camion x {spawnX}, joueur x {playerX}, regard {degrees}° : part de sa caméra et y revient (décalée de son déplacement)`)
			check(spin <= 25, `… sans à-coup à l'écran (au plus {math.round(spin)}° par image)`)
			check(wide <= 45, `… et reste dans la rue (|z| au plus {math.round(wide)})`)
		end
	end
end

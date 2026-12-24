-- Interrupteur coupé : exactement comme avant. Attendus écrits à la main ; BASE=<commit> : en plus, chaque image comparée à
-- celle du même parcours joué avec les fichiers de ce commit.
local vec = Vector3.new
local function drapeaux(zone, lock) return { TreadmillMoveExit = false, TreadmillZoneEnter = zone, TreadmillLock = lock, TreadmillRhythm = true } end

for _, lat in { 0.05, 0.3 } do
	local nom = `coupé, {lat * 1000} ms`
	local S = scene({ lat = lat, flags = drapeaux(true, true) })
	check(S.monte(true), `{nom} : monté`)
	S.joue(4)
	S.lache() S.joue(0.5) S.pousse(1, 0) S.joue(2)
	check(S.course and S.session() and S.envois.TrainLeave == 0 and math.abs(S.pos().X) < 0.01, `{nom} : bouger ne fait rien, il court toujours ({S.pos()})`)
	check(S.total() >= 6 * GAIN - GAIN and S.envois.TrainTap == 0, `{nom} : il gagne, aucune demande de plus au serveur ({S.total()}, {S.envois.TrainTap})`)
	S.lache() S.joue(0.2)
	S.saute()
	local t = S.joue(0.5, function() return not S.course end)
	check(not S.course and t <= 0.034, `{nom} : le saut fait descendre ({string.format("%.3f", t)} s)`)
	S.joue(1.5)
	check(math.abs(S.pos().X) < 0.01 and math.abs(S.pos().Z) < 0.01 and not S.session(), `{nom} : sur place, sur la bande ({S.pos()})`)
	check(S.A.joueur:GetAttribute("TreadmillLeaves") == nil and S.pivots == 1, `{nom} : ni attribut neuf, et le serveur place comme avant ({S.pivots})`)
	check(S.detections == 0 and S.erreur() == nil, `{nom} : aucune erreur ({tostring(S.erreur())})`)
	-- Avant L-608 (TreadmillLock coupé) : bouger fait descendre, sur place, il marche hors du tapis.
	S = scene({ lat = lat, flags = drapeaux(false, false) })
	S.monte() S.joue(0.8)
	S.pousse(1, 0)
	t = S.joue(0.5, function() return not S.course end)
	S.joue(2 * lat + 0.05)
	check(not S.course and t <= 0.034 and S.saccade == 0, `{nom}, sans TreadmillLock : le premier mouvement fait descendre`)
	S.joue(1)
	check(S.pos().X > 20 and S.envois.TrainTap == 0, `{nom}, sans TreadmillLock : il s'éloigne en marchant ({S.pos()})`)
end

-- Le même parcours, image par image, avec les fichiers d'avant.
if SOURCES_BASE then
	local neuf, images, ecarts = SOURCES, 0, 0
	local function parcours(sources, o)
		SOURCES = sources
		local S, r = scene(table.clone(o)), {}
		S.apres = function()
			local p, h = S.pos(), S.B.hum
			table.insert(r, `{p.X} {p.Y} {p.Z} {S.course} {S.session()} {h.WalkSpeed} {h.AutoRotate} {S.total()} {S.envois.TrainLeave} {S.envois.TrainTap} {S.pivots}`)
		end
		S.monte(true) S.joue(1.3) S.pousse(1, 0) S.joue(0.4) S.lache() S.joue(0.5) S.pousse(0.6, 0.8) S.joue(1)
		S.saute() S.joue(0.7) S.lache() S.joue(0.6) S.pousse(-1, 0) S.joue(0.8) S.pousse(1, 0) S.joue(1.2) S.lache()
		S.monte() S.joue(2) S.saute() S.pousse(0, 1) S.joue(0.6) S.pousse(0, -1) S.joue(1.5) S.lache() S.joue(1)
		S.service.Stop(S.A.joueur) S.joue(1) S.net.Client.TrainLeave:Fire() S.joue(0.5) S.monte() S.joue(0.3) S.saute() S.joue(1)
		SOURCES = neuf
		return r
	end
	for _, regle in { { true, true }, { false, true }, { true, false }, { false, false } } do
		for genre in TAPIS do
			for _, lat in { 0.05, 0.3 } do
				local o = { lat = lat, genre = genre, flags = drapeaux(regle[1], regle[2]) }
				local a, b = parcours(SOURCES_BASE, o), parcours(neuf, o)
				for i = 1, math.max(#a, #b) do
					images += 1
					if a[i] ~= b[i] then ecarts += 1 end
				end
			end
		end
	end
	check(images > 10000 and ecarts == 0, `coupé : {images} images comparées au commit d'avant, {ecarts} écart`)
	print(`INFO coupé : {images} images comparées au commit d'avant, {ecarts} écart`)
end

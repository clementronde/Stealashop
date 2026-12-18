--!nocheck
-- Banc poseauto (Cantin 18/12, Features.AutoFloorPlace) : le vrai Shared/AutoFloorSpot (chargé tel quel) sur le gabarit
-- relevé dans la place (fixture.luau : les 6 parcelles réelles, chacune avec sa vraie position et sa vraie rotation, et la
-- boutique complète avec l'étage). Les attentes sont des littéraux tirés du relevé (intérieur, présentoirs, cabine,
-- porte), vérifiées dans le repère de chaque boutique par le calcul du banc (transposée), pas par celui du module.
local checks, fails = 0, 0
local function check(ok, label)
	checks += 1
	if not ok then
		fails += 1
		print("  ÉCHEC " .. label)
	elseif VERBOSE then
		print("  ok " .. label)
	end
end
local function section(name)
	print("== " .. name)
end

local A = AutoFloorSpot
local P = A.Params()

-- Composition de repères (CFrame en 12 nombres) : monde = B * L.
local function compose(b, l)
	local out = {}
	for i = 1, 3 do
		out[i] = b[i] + b[3 + (i - 1) * 3 + 1] * l[1] + b[3 + (i - 1) * 3 + 2] * l[2] + b[3 + (i - 1) * 3 + 3] * l[3]
	end
	for i = 1, 3 do
		for j = 1, 3 do
			local s = 0
			for k = 1, 3 do
				s += b[3 + (i - 1) * 3 + k] * l[3 + (k - 1) * 3 + j]
			end
			out[3 + (i - 1) * 3 + j] = s
		end
	end
	return out
end
local function boundsOf(k)
	local r = BOUNDS[k]
	-- la rotation relevée est arrondie au millième (0,707) : on la renormalise pour garder un repère orthonormé
	local cf = { table.unpack(r, 1, 12) }
	for col = 1, 3 do
		local n = math.sqrt(cf[3 + col] ^ 2 + cf[6 + col] ^ 2 + cf[9 + col] ^ 2)
		for row = 0, 2 do
			cf[4 + row * 3 + col - 1] /= n
		end
	end
	return { cf = cf, size = { r[13], r[14], r[15] } }
end
-- Point local (x, hauteur au-dessus du sol, z) d'une boutique → monde.
local function worldPoint(bounds, x, h, z)
	local w = compose(bounds.cf, { x, h - bounds.size[2] / 2, z, 1, 0, 0, 0, 1, 0, 0, 0, 1 })
	return { w[1], w[2], w[3] }
end
-- Monde → local, calcul du banc : R^T (p - b).
local function localOf(bounds, p)
	local c = bounds.cf
	local d = { p[1] - c[1], p[2] - c[2], p[3] - c[3] }
	local x = c[4] * d[1] + c[7] * d[2] + c[10] * d[3]
	local y = c[5] * d[1] + c[8] * d[2] + c[11] * d[3]
	local z = c[6] * d[1] + c[9] * d[2] + c[12] * d[3]
	return x, y + bounds.size[2] / 2, z
end
local function layoutIn(bounds, layout)
	local parts = {}
	for _, r in layout.Parts do
		table.insert(parts, {
			cf = compose(bounds.cf, { table.unpack(r, 1, 12) }),
			size = { r[13], r[14], r[15] },
			Collide = r[16] == 1,
			Query = r[17] == 1,
			Glass = r[18] == 1,
		})
	end
	local slots = {}
	for _, s in layout.Slots do
		local w = compose(bounds.cf, { s[1], s[2], s[3], 1, 0, 0, 0, 1, 0, 0, 0, 1 })
		table.insert(slots, { w[1], w[2], w[3] })
	end
	local d = layout.Door
	local door = { cf = compose(bounds.cf, { table.unpack(d, 1, 12) }), size = { d[13], d[14], d[15] } }
	return parts, slots, door
end
-- Boîte posée (monde) d'un objet de taille sx × sz dont le pied est au point local (x, 0, z).
local function itemBox(bounds, x, z, sx, sz)
	return { cf = compose(bounds.cf, { x, 1 - bounds.size[2] / 2, z, 1, 0, 0, 0, 1, 0, 0, 0, 1 }), size = { sx, 2, sz } }
end

-- Attentes littérales (relevé du 18/12, repère de Bounds, rez-de-chaussée Stage_1) :
local INSIDE = { -31.1, 31.1, -39.0, 6.5 } -- faces intérieures des plinthes (x ±31,6 − 0,5 ; z −39,55 + 0,55 et 7,05 − 0,55)
local DOOR = { -10.1, 10.1, -41, -32.1 } -- PlotDoor (20,13 de large) et son passage, 6 studs vers l'intérieur
local CABIN = { 23.3, 30.3, 0.57, 5.83 } -- cabine d'essayage (FittingRoom : poteaux, murs, socle)
local SLOT_Z = { -33, -23, -13, -4, -3, 3, 10, 17, 24, 31 } -- présentoirs du rez-de-chaussée, x = ±24
local TRUSS = { -2, 2, 4.6, 6.6 } -- échelles ClimbTruss (boutique complète)

local function rectOf(x, z, sx, sz)
	return { x - sx / 2, x + sx / 2, z - sz / 2, z + sz / 2 }
end
local function overlaps(a, b)
	return a[1] < b[2] - 1e-6 and b[1] < a[2] - 1e-6 and a[3] < b[4] - 1e-6 and b[3] < a[4] - 1e-6
end
local function gapOf(a, b)
	local dx = math.max(a[1] - b[2], b[1] - a[2], 0)
	local dz = math.max(a[3] - b[4], b[3] - a[4], 0)
	return math.max(dx, dz)
end
local function slotDistance(rect, sx, sz)
	local dx = math.max(rect[1] - sx, 0, sx - rect[2])
	local dz = math.max(rect[3] - sz, 0, sz - rect[4])
	return math.sqrt(dx * dx + dz * dz)
end
-- Le rectangle respecte-t-il le décor relevé ? (texte de l'écart, ou nil)
local function decorProblem(rect, full)
	local inside = if full then { -31.0, 31.0, -39.0, 6.5 } else INSIDE
	if rect[1] < inside[1] - 1e-6 or rect[2] > inside[2] + 1e-6 or rect[3] < inside[3] - 1e-6 or rect[4] > inside[4] + 1e-6 then
		if not (full and rect[3] >= 8.2 and rect[4] <= 38.9 and rect[1] >= -31.0 and rect[2] <= 31.0) then
			return "hors de l'intérieur"
		end
	end
	if overlaps(rect, DOOR) then
		return "dans le passage de la porte"
	end
	if overlaps(rect, CABIN) then
		return "dans la cabine d'essayage"
	end
	if full and overlaps(rect, TRUSS) then
		return "dans l'échelle"
	end
	for _, side in { -24, 24 } do
		for _, z in SLOT_Z do
			if slotDistance(rect, side, z) < 2.5 - 1e-6 then
				return string.format("à %.2f stud du présentoir (%d, %d)", slotDistance(rect, side, z), side, z)
			end
		end
	end
	return nil
end

-- Pose de n objets à la suite dans la boutique k ; aims(i) rend le point visé (monde) ou nil ; sizes(i) la taille.
local function placeMany(k, layout, n, aims, sizes)
	local bounds = boundsOf(k)
	local parts, slots, door = layoutIn(bounds, layout)
	local occupied, rects, results = {}, {}, {}
	for i = 1, n do
		local sx, sz = sizes(i)
		local world, pass = A.Choose(P, bounds, parts, door, slots, occupied, sx, sz, aims(i, bounds, k))
		if world == nil then
			table.insert(results, { nil, nil })
		else
			local x, h, z = localOf(bounds, world)
			local ex, ez = math.max(sx, 2), math.max(sz, 2)
			if pass ~= nil and pass >= 4 then
				ex, ez = 2, 2
			end
			table.insert(occupied, itemBox(bounds, x, z, ex, ez))
			table.insert(rects, rectOf(x, z, ex, ez))
			table.insert(results, { x, z, h, pass })
		end
	end
	return results, rects
end

section("0. réglages lus dans Config/Unbox (vrai fichier)")
check(P.Cell == 1 and P.Gap == 1 and P.ClearHeight == 5 and P.DoorClearance == 6, "Auto : Cell 1, Gap 1, ClearHeight 5, DoorClearance 6")
check(P.StandClearance == 2.5 and P.EdgeMargin == 1 and P.MinSizeX == 2 and P.MinSizeZ == 2, "StandClearance 2,5, EdgeMargin 1, BoxFootprint 2 × 2")

-- Visées variées (repère local de la boutique, puis monde) : centre, sur un présentoir, porte, mur du fond, étage, autre
-- boutique, rien, NaN, cabine, dehors devant la porte (tapis).
local AIMS = {
	function(b) return worldPoint(b, 0, 0, -20) end,
	function(b) return worldPoint(b, -24, 2, -23) end,
	function(b) return worldPoint(b, 0, 0, -39) end,
	function(b) return worldPoint(b, 0, 5, 7.5) end,
	function(b) return worldPoint(b, 10, 23.4, -16) end,
	function(_, k) return worldPoint(boundsOf(k % 6 + 1), 0, 0, -20) end,
	function(_) return nil end,
	function(_) return { 0 / 0, 0, 0 } end,
	function(b) return worldPoint(b, 27, 1, 3) end,
	function(b) return worldPoint(b, -24.6, 0, -49) end,
	function(b) return worldPoint(b, 30.9, 0, -20) end,
	function(b) return worldPoint(b, -12, 0, -30) end,
}

for k = 1, 6 do
	section(string.format("1.%d parcelle PLOT_Shop_0%d (rotation réelle) : 30 objets à la suite", k, k))
	local results, rects = placeMany(k, STAGE1, 30, function(i, b, k)
		return AIMS[(i - 1) % #AIMS + 1](b, k)
	end, function(i)
		if i % 7 == 0 then
			return 4.2, 3.1 -- un objet plus gros de temps en temps
		end
		return 1.4, 1.8 -- objet ordinaire (plus petit que BoxFootprint)
	end)
	local refused, badDecor, badOverlap, minGap, worstPass, offFloor = 0, nil, 0, math.huge, 0, 0
	for i, r in results do
		if r[1] == nil then
			refused += 1
		else
			worstPass = math.max(worstPass, r[4])
			if math.abs(r[3]) > 0.01 then
				offFloor += 1
			end
			local problem = decorProblem(rects[i], false)
			if problem and badDecor == nil then
				badDecor = string.format("objet %d en (%.1f, %.1f) : %s", i, r[1], r[2], problem)
			end
			for j = 1, i - 1 do
				if rects[j] then
					if overlaps(rects[i], rects[j]) then
						badOverlap += 1
					end
					minGap = math.min(minGap, gapOf(rects[i], rects[j]))
				end
			end
		end
	end
	check(refused == 0, string.format("aucun refus sur 30 (%d)", refused))
	check(offFloor == 0, string.format("tous au sol du rez-de-chaussée (hauteur 0 ; %d ailleurs)", offFloor))
	check(badDecor == nil, "jamais hors de l'intérieur, sur un présentoir, dans la cabine ni la porte" .. (if badDecor then " : " .. badDecor else ""))
	check(badOverlap == 0, string.format("aucun chevauchement (%d)", badOverlap))
	check(minGap >= 1 - 1e-6, string.format("écart d'au moins 1 stud entre deux objets (plus petit : %.2f)", minGap))
	check(worstPass == 1, string.format("30 objets sans repli (passe la plus haute : %d)", worstPass))
	-- Visée sur un sol libre : posé là (1er objet visé au centre (0, -20)).
	local first = results[1]
	check(first[1] ~= nil and math.abs(first[1]) <= 0.6 and math.abs(first[2] + 20) <= 0.6, string.format("1er objet au point visé (0, -20) : (%.2f, %.2f)", first[1] or 0 / 0, first[2] or 0 / 0))
end

section("2. clic à l'étage (boutique complète) → rez-de-chaussée, sous le point visé")
do
	local results, rects = placeMany(1, FULL, 1, function(_, b)
		return worldPoint(b, 6, 23.4, -16)
	end, function()
		return 2, 2
	end)
	local r = results[1]
	check(r[1] ~= nil and math.abs(r[3]) <= 0.01, string.format("hauteur 0 (rez-de-chaussée) : %.2f", r[3] or 0 / 0))
	check(r[1] ~= nil and math.abs(r[1] - 6) <= 0.6 and math.abs(r[2] + 16) <= 0.6, string.format("à l'aplomb du clic (6, -16) : (%.2f, %.2f)", r[1] or 0 / 0, r[2] or 0 / 0))
	check(rects[1] ~= nil and decorProblem(rects[1], true) == nil, "boutique complète : hors décor")
	-- Clic sur le pied de l'échelle : ailleurs, pas dedans.
	local results2, rects2 = placeMany(1, FULL, 1, function(_, b)
		return worldPoint(b, 0, 23.4, 5.6)
	end, function()
		return 2, 2
	end)
	check(results2[1][1] ~= nil and decorProblem(rects2[1], true) == nil, "clic au-dessus de l'échelle : posé à côté, hors décor")
	-- 30 objets dans la boutique complète.
	local res3, rects3 = placeMany(1, FULL, 30, function(i, b)
		return worldPoint(b, ((i * 7) % 50) - 25, 23.4, ((i * 11) % 70) - 38)
	end, function()
		return 2, 2
	end)
	local bad = 0
	for i, r3 in res3 do
		if r3[1] == nil or decorProblem(rects3[i], true) ~= nil or math.abs(r3[3]) > 0.01 then
			bad += 1
		end
		for j = 1, i - 1 do
			if rects3[i] and rects3[j] and overlaps(rects3[i], rects3[j]) then
				bad += 1
			end
		end
	end
	check(bad == 0, string.format("boutique complète : 30 objets, tous au rez-de-chaussée, hors décor, sans chevauchement (%d écarts)", bad))
end

section("3. client menteur : point hors boutique ou dans une autre boutique")
for _, case in {
	{ "autre boutique (PLOT_Shop_02)", function(_) return worldPoint(boundsOf(2), 0, 0, -20) end },
	{ "très loin", function(_) return { 5000, 3, -5000 } end },
	{ "dehors devant la porte (tapis)", function(b) return worldPoint(b, -24.6, 0, -49) end },
	{ "infini", function(_) return { math.huge, 0, 0 } end },
} do
	local results, rects = placeMany(1, STAGE1, 1, function(_, b)
		return case[2](b)
	end, function()
		return 2, 2
	end)
	local r = results[1]
	-- Entrée : porte z −39,525 + 1,425 (face intérieure −38,1) + 6 (passage) + 3 = −29,1, x = 0.
	check(r[1] ~= nil and math.abs(r[1]) <= 0.6 and math.abs(r[2] + 29.1) <= 0.6, string.format("%s : posé à l'entrée de SA boutique (0, -29,1) : (%.2f, %.2f)", case[1], r[1] or 0 / 0, r[2] or 0 / 0))
	check(rects[1] ~= nil and decorProblem(rects[1], false) == nil, case[1] .. " : hors décor")
end

section("4. boutique pleine : repli garanti, jamais un refus")
do
	local results, rects = placeMany(3, STAGE1, 400, function(i, b)
		return worldPoint(b, ((i * 13) % 60) - 30, 0, ((i * 17) % 46) - 39)
	end, function()
		return 2, 2
	end)
	local refused, bad, fallback, strict = 0, 0, 0, 0
	for i, r in results do
		if r[1] == nil then
			refused += 1
		else
			if decorProblem(rects[i], false) ~= nil then
				bad += 1
			end
			if r[4] >= 3 then
				fallback += 1
			else
				strict += 1
			end
		end
	end
	check(refused == 0, string.format("400 objets : aucun refus (%d)", refused))
	check(bad == 0, string.format("400 objets : jamais hors de l'intérieur, sur un présentoir, dans la cabine ni la porte (%d)", bad))
	check(strict >= 150 and fallback >= 1, string.format("d'abord sans chevauchement (%d), puis le repli (%d)", strict, fallback))
end

section("5. objet trop grand pour la boutique : posé quand même, à la taille d'un colis")
do
	local results, rects = placeMany(4, STAGE1, 1, function(_, b)
		return worldPoint(b, 0, 0, -20)
	end, function()
		return 90, 90
	end)
	local r = results[1]
	check(r[1] ~= nil and r[4] == 4, string.format("posé (passe %s, attendue 4 : taille BoxFootprint)", tostring(r[4])))
	check(rects[1] ~= nil and decorProblem(rects[1], false) == nil, "hors décor")
end

section("6. pas de sol lisible : refus (comme avant), jamais n'importe où")
do
	local bounds = boundsOf(1)
	local world = A.Choose(P, bounds, {}, nil, {}, {}, 2, 2, worldPoint(bounds, 0, 0, -20))
	check(world == nil, "aucune pièce de sol : nil")
end

print(string.format("%d vérification(s), %d échec(s)", checks, fails))

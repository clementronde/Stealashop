--!nocheck
-- zone2_bateau_gabarit_v2.luau — zone 2 « pirate » : GABARIT GRIS v2 du magasin PNJ en navire, posé sur l'eau (MAP-002, 06/12).
-- Suite de la v1 (jugée par Clément le 06/12) : eau visible depuis la rue, coque courbe avec ligne de flottaison, ponton jusqu'à la vitre,
-- navire plus grand. Concept 3 « coque en coupe » (vitre géante sur le flanc, charpente derrière les rayons) + château arrière du concept 2.
-- Gris seulement : volumes justes, aucun détail ni couleur.
--
-- Dossier créé : Workspace/_PROTO_ZONE2_PIRATE (supprimé puis recréé à chaque lancement : il remplace la v1 au même endroit ; rien d'autre
-- n'est touché, donc pas de sauvegarde). Aucun tag, aucun attribut de jeu (ni NPCStore ni Zone), aucun script dans le modèle, aucun Highlight.
-- Lighting, Terrain et les 4 dossiers d'Ironix ne sont pas touchés.
--
-- Emplacement : x = OX .. OX+240, z = -300 .. +120 (OX = 6000 par défaut). Le script contrôle que la boîte est vide
-- (hors Terrain) ; sinon il essaie OX = 6600, 7200, 7800. Forcer : _G.Z2G = { OX = 9000 } avant de lancer.
--
-- Repère local (x de 0 à 240 le long de la rue, z = 0 au milieu de la rue, y = 0 sur la chaussée) :
--   chaussée z -64..64 ; promenade nord z -74..-64 (quai de pierre, dessus à 0,4) ; eau juste derrière, dessus à -0,5, fond à -3,7 ;
--   trottoir sud z 64..117,3 (façade grise d'en face). Flanc du navire côté rue sur le plan z = -117,3 (240 d'une façade à l'autre,
--   comme la v1), axe de la coque z = -141,3, largeur 48. Proue vers x = 0, poupe (château) vers x = 240.
--
-- Après le lancement (dans la barre de commande de l'exécutant) :
--   _G.Z2_GABARIT_CAMS(1..4)   -- 4 vues à hauteur de joueur (caméra Scriptable : remettre CameraType = Fixed après la prise)
--   _G.Z2_GABARIT_RAYS()       -- relance le test par rayons rue/ponton -> vitre
--   _G.Z2_GABARIT_CHECK()      -- rien devant la vitre, décor hors du cône, z-fighting, eau vue de la rue, nombre de pièces
-- Export pour le rendu Blender : tools/clement/zones/zone2_gabarit_export.luau (lecture seule).

local NAME = "_PROTO_ZONE2_PIRATE"
local LEN = 240
local CFG = _G.Z2G or {}
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")

local old = workspace:FindFirstChild(NAME)
if old then old:Destroy() end

-- ===== emplacement dégagé (lecture seule de l'existant) =====
local function busyCount(ox)
	local params = OverlapParams.new()
	local parts = workspace:GetPartBoundsInBox(CFrame.new(ox + LEN / 2, 40, -90), Vector3.new(LEN + 160, 400, 560), params)
	local n = 0
	for _, p in parts do
		if not p:IsA("Terrain") then n += 1 end
	end
	return n
end
local OX
for _, ox in (CFG.OX and { CFG.OX } or { 6000, 6600, 7200, 7800 }) do
	local n = busyCount(ox)
	print(string.format("[Z2] OX=%d : %d pièces déjà dans la boîte", ox, n))
	if n == 0 then OX = ox break end
end
assert(OX, "[Z2] aucun emplacement dégagé : donner _G.Z2G = { OX = ... }")

-- ===== constantes =====
local ZF = -117.3          -- plan du flanc côté rue (façade)
local HB = 24              -- demi-largeur de la coque
local ZC = ZF - HB         -- axe de la coque
local TOP = 0.4            -- dessus de la promenade, du sable et des trottoirs
local WATER = -0.2         -- dessus de l'eau (0,6 sous le quai : on la voit de la chaussée)
local BED = -3.7           -- fond de la mer (3,2 d'eau)
local DECKTOP = 0.8        -- dessus du ponton
local QUAYZ = -74          -- bord nord de la promenade (le quai)
local GL = { x0 = 80, x1 = 150, y0 = 3, y1 = 33 }   -- vitre 70 x 30
local GLZ0, GLZ1 = -119.0, -118.6                   -- vitre en retrait de 1,3 du plan de façade
local XC = 115                                      -- centre de la zone et de la vitre
local HDECK = 54                                    -- hauteur du pont au milieu
local TILT = 4.5 / (HDECK - 33)                     -- rentrée du haut de la coque (tumblehome) par stud de hauteur

local G = { ROUTE = 70, TROT = 150, SABLE = 205, HUMIDE = 168, EAU = 112, FOND = 60, COQUE = 118, CARENE = 52, FLOT = 205,
	RAIL = 168, PONT = 150, PONTHULL = 140, QUAI = 138, ECUME = 238, PILOTIS = 98, ROCHE = 120,
	CHAT = 135, MAT = 92, VOILE = 224, ETAG = 128, CHARP = 98, VITRE = 200, ENS = 228, DECOR = 186, PNJ = 240,
	MUR = 120, PORTE = 88, FEN = 238, DALLE = 135, FONDINT = 150, PLAFOND = 110 }
local function gray(v) return Color3.fromRGB(v, v, v) end

local DST = Instance.new("Folder")
DST.Name = NAME
DST:SetAttribute("Note", "Gabarit gris zone 2 pirate v2 (MAP-002) ; tools/clement/zones/zone2_bateau_gabarit_v2.luau ; pilote, jamais lu par le jeu")
DST:SetAttribute("OX", OX)
DST.Parent = workspace

local function folder(parent, name, class)
	local f = Instance.new(class or "Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local function finish(p, parent, name, g, o)
	p.Name = name
	p.Anchored = true
	p.Material = Enum.Material.SmoothPlastic
	p.Color = gray(g)
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Transparency = o.t or 0
	p.CanCollide = o.collide ~= false
	p.CanQuery = o.query ~= false
	p.CanTouch = false
	p.CastShadow = o.shadow ~= false
	p.Parent = parent
	return p
end

-- boîte par bornes locales (x, y, z) ; o = { t = transparence, collide, query, shadow, rot }
local function box(parent, name, x0, x1, y0, y1, z0, z1, g, o)
	o = o or {}
	local p = Instance.new("Part")
	p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	p.CFrame = CFrame.new(OX + (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2) * (o.rot or CFrame.new())
	return finish(p, parent, name, g, o)
end
-- boîte par centre et taille
local function boxC(parent, name, cx, cy, cz, sx, sy, sz, g, o)
	return box(parent, name, cx - sx / 2, cx + sx / 2, cy - sy / 2, cy + sy / 2, cz - sz / 2, cz + sz / 2, g, o)
end
local function mirX(x0, x1) return LEN - x1, LEN - x0 end
local SMALL = { collide = false, shadow = false }

-- plaque : face extérieure = plan (pa, pb, pc) (pa->pb le long de la coque, pa->pc vers le haut), épaisseur vers l'intérieur de la coque
local function plate(parent, name, pa, pb, pc, thick, g, o)
	o = o or {}
	local u = pb - pa
	local Lu = u.Magnitude
	local ux = u / Lu
	local v = pc - pa
	local vp = v - ux * v:Dot(ux)
	local Lv = vp.Magnitude
	local uz = vp / Lv
	local uy = uz:Cross(ux)
	local mid = pa + u * 0.5 + vp * 0.5
	if (mid - Vector3.new(mid.X, 28, ZC)):Dot(uy) < 0 then
		uz = uz * -1
		uy = uz:Cross(ux)
	end
	if o.down and uy.Y > 0 then   -- plaque horizontale : face visible vers le bas
		uz = uz * -1
		uy = uz:Cross(ux)
	end
	local c = mid - uy * (thick / 2)
	local p = Instance.new("Part")
	p.Size = Vector3.new(Lu + (o.ext or 0), thick, Lv)
	p.CFrame = CFrame.fromMatrix(Vector3.new(OX, 0, 0) + c, ux, uy, uz)
	return finish(p, parent, name, g, o)
end

-- barre fine entre deux points (gréement, bompresse)
local function line(parent, name, P, Q, t, g, o)
	o = o or { collide = false, shadow = false }
	local L = (Q - P).Magnitude
	local mid = (P + Q) * 0.5
	local p = Instance.new("Part")
	p.Size = Vector3.new(t, t, L)
	p.CFrame = CFrame.lookAt(Vector3.new(OX, 0, 0) + mid, Vector3.new(OX, 0, 0) + Q)
	return finish(p, parent, name, g, o)
end

-- cylindre vertical (pilotis, mâts) : axe Y, de y0 à y1
local function cylV(parent, name, cx, y0, y1, cz, dia, g, o)
	o = o or { collide = false, shadow = false }
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(y1 - y0, dia, dia)
	p.CFrame = CFrame.new(OX + cx, (y0 + y1) / 2, cz) * CFrame.Angles(0, 0, math.pi / 2)
	return finish(p, parent, name, g, o)
end

-- bande plate horizontale entre deux points (x, z), largeur w, de y0 à y1 (écume)
local function strip(parent, name, ax, az, bx, bz, w, y0, y1, g, ext)
	local dx, dz = bx - ax, bz - az
	local L = math.sqrt(dx * dx + dz * dz)
	local ux = Vector3.new(dx / L, 0, dz / L)
	local uy = Vector3.new(0, 1, 0)
	local uz = ux:Cross(uy)
	local p = Instance.new("Part")
	p.Size = Vector3.new(L + (ext or 0), y1 - y0, w)
	p.CFrame = CFrame.fromMatrix(Vector3.new(OX + (ax + bx) / 2, (y0 + y1) / 2, (az + bz) / 2), ux, uy, uz)
	return finish(p, parent, name, g, { collide = false, shadow = false, query = false })
end

-- ===== dossiers =====
local Sol = folder(DST, "Sol")
local Plage = folder(DST, "Plage")
local Eau = folder(DST, "Eau")
local Ponton = folder(DST, "Ponton")
local Navire = folder(DST, "PROTO_Z2_Navire", "Model")   -- contrat : enfants directs Window, Shutter, Door, Bounds, ShelfSlot_xx, GuardSpawn, SignPart
local Coque = folder(Navire, "Coque")
local Interieur = folder(Navire, "Interieur")
local Greement = folder(Navire, "Greement")
local Chateau = folder(Navire, "Chateau")
local Decor = folder(DST, "Decor_Plage")
local Trajets = folder(DST, "Trajets_PNJ")
local Mannequins = folder(DST, "Mannequins")

-- ===== 1. rue, trottoir sud, promenade (quai), sable qui déborde =====
box(Sol, "Chaussee", 0, LEN, -1, 0, -64, 64, G.ROUTE)
box(Sol, "Trottoir_Sud", 0, LEN, -0.6, TOP, 64, 117.3, G.TROT)
box(Sol, "Facade_Sud_Gabarit", 0, LEN, -0.6, 44, 117.3, 120.3, G.MUR)   -- stand-in du magasin d'en face (hors périmètre)
box(Sol, "Promenade_Nord", 0, LEN, BED - 1, TOP, QUAYZ, -64, G.QUAI)    -- quai de pierre : couloir de fuite, rien dessus
for i, s in ipairs({
	{ 0, 46, -64, -52, 0.10, G.SABLE }, { 0, 32, -52, -40, 0.14, G.HUMIDE }, { 12, 26, -40, -30, 0.10, G.SABLE },
	{ 34, 56, -58, -46, 0.13, G.HUMIDE }, { 0, 14, -30, -22, 0.16, G.SABLE },
}) do
	box(Plage, string.format("Sable_Deborde_%02d", i), s[1], s[2], 0, s[5], s[3], s[4], s[6], SMALL)
end

-- ===== 2. plage des deux bouts : plaques de sable à décrochements, rampe de sortie de l'eau =====
local shore = {   -- bord de l'eau, côté ouest : (x, z) successifs ; l'est est le miroir
	{ 62, QUAYZ }, { 62, -92 }, { 52, -92 }, { 52, -104 }, { 40, -104 }, { 40, -114 }, { 26, -114 }, { 26, -126 }, { 8, -126 }, { 8, -150 }, { 0, -150 },
}
local function beach(prefix, mir)
	local function X(a, b) if mir then return mirX(a, b) else return a, b end end
	-- plaques : (nom, x0, x1, z0, z1)
	for i, b in ipairs({ { 0, 62, -92, QUAYZ }, { 0, 52, -104, -92 }, { 0, 40, -114, -104 }, { 0, 26, -126, -114 }, { 0, 8, -150, -126 } }) do
		local x0, x1 = X(b[1], b[2])
		box(Plage, string.format("%sSable_%d", prefix, i), x0, x1, BED, TOP, b[3], b[4], G.SABLE)
	end
	-- rampe de sortie : 3 marches de 3 studs, hautes de 1,1 chacune (x 12..20), au nord de la plaque 4
	for i, top in ipairs({ -0.6, -1.7, -2.8 }) do
		local x0, x1 = X(12, 20)
		box(Plage, string.format("%sRampe_%d", prefix, i), x0, x1, BED, top, -126 - 3 * i, -126 - 3 * (i - 1), G.HUMIDE)
	end
end
beach("O_", false)
beach("E_", true)

-- ===== 3. eau : volume gris + fond + écume (la zone de l'eau soignée) =====
local ev = box(Eau, "Eau_Volume", -20, LEN + 20, BED, WATER, -300.3, QUAYZ, G.EAU, { t = 0.35, collide = false, shadow = false, query = false })
ev:SetAttribute("Note", "Volume de l'eau soignee : x -20..260, z -300..-74, y -3,7..-0,5. A remplacer par Parts + texture (voir MAP-002).")
box(Eau, "Fond_Mer", -20, LEN + 20, BED - 1, BED, -300.3, QUAYZ, G.FOND)
local FY0, FY1 = WATER - 0.1, WATER + 0.1    -- écume : 0,1 au-dessus de l'eau
-- écume le long du quai (côté bassin), coupée au ponton
for i, s in ipairs({ { 63.4, 105.6 }, { 124.4, 176.6 } }) do
	strip(Eau, "Ecume_Quai_" .. i, s[1], QUAYZ - 0.7, s[2], QUAYZ - 0.7, 1.4, FY0, FY1, G.ECUME)
end
-- houle : une vingtaine de traits clairs courts et irréguliers à plat dans le bassin, pour qu'on lise l'eau même de biais
-- (tirage fixe, sans recouvrement ; l'eau soignée viendra en texture)
do
	local seed = 11
	local function rnd() seed = (seed * 1103515245 + 12345) % 2147483648 return seed / 2147483648 end
	local placed = {}
	local n = 0
	for _ = 1, 80 do
		if n >= 20 then break end
		local west = rnd() < 0.5
		local cx = west and (68 + rnd() * 30) or (132 + rnd() * 40)
		local cz = -79.5 - rnd() * 22
		local len = 5 + rnd() * 9
		local w = 0.7 + rnd() * 0.7
		local ok = true
		for _, q in ipairs(placed) do
			if math.abs(q[1] - cx) < (q[3] + len) / 2 + 1 and math.abs(q[2] - cz) < (q[4] + w) / 2 + 1 then ok = false break end
		end
		if ok then
			n += 1
			table.insert(placed, { cx, cz, len, w })
			strip(Eau, string.format("Houle_%02d", n), cx - len / 2, cz, cx + len / 2, cz, w, WATER - 0.05, WATER + 0.07, G.ECUME)
		end
	end
end
-- écume le long du rivage (un bord vertical = x constant ; un bord horizontal = z constant ; sans recouvrement)
local function shoreFoam(prefix, mir)
	local prevH = false
	for i = 1, #shore - 1 do
		local a, b = shore[i], shore[i + 1]
		if a[1] == b[1] then   -- vertical : l'eau est à l'est (ouest) ou à l'ouest (est)
			local zhi = a[2]
			if prevH then zhi = zhi - 1.4 end
			local x0, x1 = a[1], a[1] + 1.4
			if mir then x0, x1 = LEN - x1, LEN - x0 end
			box(Eau, string.format("%sEcume_V%02d", prefix, i), x0, x1, FY0, FY1, b[2], zhi, G.ECUME, { collide = false, shadow = false, query = false })
			prevH = false
		else   -- horizontal : l'eau est au nord
			local xa, xb = math.min(a[1], b[1]), math.max(a[1], b[1])
			local x0, x1 = xa, xb
			if mir then x0, x1 = LEN - xb, LEN - xa end
			box(Eau, string.format("%sEcume_H%02d", prefix, i), x0, x1, FY0, FY1, a[2] - 1.4, a[2], G.ECUME, { collide = false, shadow = false, query = false })
			prevH = true
		end
	end
end
shoreFoam("O_", false)
shoreFoam("E_", true)

-- ===== 4. navire : coque courbe =====
-- Coque en 3 étages (carène/ventre y -3,1..3 ; flanc y 3..33 ; haut de coque y 33..pont, rentré de 4,5 en haut) construits en plaques
-- inclinées ou tournées le long d'une ogive (plan) ; la proue s'allonge d'étage en étage (étrave en surplomb), la tonture relève le pont
-- vers la proue. La flottaison est à y = -0,5 : bande claire juste au-dessus, carène sombre dessous.
local function H(x)
	if x < 64 then return HDECK + 22 * ((64 - x) / 46) ^ 2 end
	if x > 176 then return HDECK + 10 * ((x - 176) / 48) ^ 2 end
	return HDECK
end
local UB = { 0, 0.2, 0.4, 0.55, 0.7, 0.82, 0.91, 0.97 }
local US = { 0, 0.3, 0.55, 0.75, 0.9 }
local function stationsOf(xsB, xtip, xsS, xend)
	local st = {}
	for i = #UB, 1, -1 do
		local u = UB[i]
		table.insert(st, { xsB - (xsB - xtip) * u, HB * math.sqrt(1 - u * u) })
	end
	for i = 1, #US do
		local u = US[i]
		table.insert(st, { xsS + (xend - xsS) * u, HB * math.sqrt(1 - u * u) })
	end
	return st
end
-- point de la coque : station st = { x, demi-largeur }, décalage ds (proportionnel à la demi-largeur), hauteur y
local function sp(side, st, ds, y)
	local hw = st[2]
	return Vector3.new(st[1], y, ZC + side * (hw + ds * hw / HB))
end
local SIDES = { { 1, "Rue" }, { -1, "Mer" } }

-- tronçons de la coque, de bas en haut : ventre (y -3,1..3), 2 étages de flanc (3..18, 18..33), 2 étages de haut de coque (33..46, 46..pont).
-- Chaque étage a sa propre ogive : la proue s'allonge d'étage en étage (rake) et le haut de coque rentre vers le haut (tumblehome).
local BEL = { { -12, -2.8 }, { -3.7, -0.2 }, { -1.6, 1.4 }, { 0, 3.0 } }   -- profil du ventre : (décalage, y)
local BELC = { G.CARENE, G.FLOT, G.COQUE }
local TIERS = {
	{ kind = "ventre", xsB = 76, tip = 44, xend = 214 },
	{ kind = "flanc", y0 = 3, y1 = 18, xsB = 70, tip = 38, xend = 216 },
	{ kind = "flanc", y0 = 18, y1 = 33, xsB = 70, tip = 31, xend = 218 },
	{ kind = "haut", y0 = 33, y1 = 46, xsB = 64, tip = 24, xend = 221 },
	{ kind = "haut", y0 = 46, y1 = false, xsB = 64, tip = 17, xend = 224 },
}
-- bouchons d'extrémité (étrave et tableau arrière) de chaque étage
local function cap(name, st, atTip, y0, y1, g, shrink)
	local half = st[2] * (shrink or 1) - 0.3
	if half < 0.6 then half = 0.6 end
	if atTip then
		box(Coque, name, st[1] - 0.3, st[1] + 2, y0 + 0.1, y1 - 0.1, ZC - half, ZC + half, g)
	else
		box(Coque, name, st[1] - 2, st[1] + 0.3, y0 + 0.1, y1 - 0.1, ZC - half, ZC + half, g)
	end
end
local st0, st2
for ti, T in ipairs(TIERS) do
	local st = stationsOf(T.xsB, T.tip, 176, T.xend)
	if ti == 1 then st0 = st end
	if ti == #TIERS then st2 = st end
	for i = 1, #st - 1 do
		local A, B = st[i], st[i + 1]
		local middle = (A[1] == T.xsB and B[1] == 176)
		local Hm = H((A[1] + B[1]) / 2)
		if T.kind ~= "ventre" and not middle and B[1] <= T.xsB then   -- (proue seulement) plancher sous le tronçon : ferme le dessous du surplomb (proue et poupe en retrait d'étage en étage)
			local fk = (T.kind == "haut") and (1 - TILT * (T.y0 - 33) / HB) or 1
			local fh = math.min(A[2], B[2]) * fk - 0.55
			if fh > 0.6 then
				box(Coque, string.format("Plancher_%d_%02d", ti - 1, i), A[1], B[1], T.y0 - 0.7, T.y0 - 0.05, ZC - fh, ZC + fh, G.CARENE)
			end
			-- bandes de rive du plancher : bouchent les crans entre le plancher et le flanc du tronçon
			for _, sd in SIDES do
				local yb = T.y0 - ((i % 2 == 0) and 0.25 or 0.1)
				local function rv(stn, inward) return Vector3.new(stn[1], yb, ZC + sd[1] * (stn[2] * fk - 0.1 - inward)) end
				plate(Coque, string.format("Rive_%d_%s_%02d", ti - 1, sd[2], i), rv(A, 0), rv(B, 0), rv(A, 4.5), 0.45, G.CARENE, { ext = 0.4, down = true })
			end
		end
		for _, sd in SIDES do
			local side = sd[1]
			if T.kind == "ventre" then
				for k = 1, #BEL - 1 do
					plate(Coque, string.format("Carene_%s_%02d_%d", sd[2], i, k),
						sp(side, A, BEL[k][1], BEL[k][2]), sp(side, B, BEL[k][1], BEL[k][2]), sp(side, A, BEL[k + 1][1], BEL[k + 1][2]),
						2, BELC[k], { ext = 0.5 })
				end
			elseif T.kind == "flanc" then
				local nm = string.format("Flanc%d_%s_%02d", ti - 1, sd[2], i)
				if side == 1 and middle then   -- la vitre s'ouvre dans le flanc côté rue (x 80..150) : deux jambages
					plate(Coque, string.format("Jambage_Proue_%d", ti - 1), sp(1, { T.xsB, HB }, 0, T.y0), sp(1, { 80, HB }, 0, T.y0), sp(1, { T.xsB, HB }, 0, T.y1), 2, G.COQUE, { ext = 0.3 })
					plate(Coque, string.format("Jambage_Poupe_%d", ti - 1), sp(1, { 150, HB }, 0, T.y0), sp(1, { 176, HB }, 0, T.y0), sp(1, { 150, HB }, 0, T.y1), 2, G.COQUE, { ext = 0.3 })
				else
					plate(Coque, nm, sp(side, A, 0, T.y0), sp(side, B, 0, T.y0), sp(side, A, 0, T.y1), 2, G.COQUE, { ext = 0.5 })
				end
			else
				local y1 = T.y1 or Hm
				if y1 > Hm then y1 = Hm end
				if y1 > T.y0 + 0.5 then
					plate(Coque, string.format("Haut%d_%s_%02d", ti - 3, sd[2], i),
						sp(side, A, -TILT * (T.y0 - 33), T.y0), sp(side, B, -TILT * (T.y0 - 33), T.y0), sp(side, A, -TILT * (y1 - 33), y1),
						2, G.COQUE, { ext = 0.5 })
				end
				if not T.y1 then   -- étage du pont : lisse de plat-bord qui suit la tonture
					local function rp(stn, y)
						local hw = stn[2]
						return Vector3.new(stn[1], y, ZC + side * (hw + (-TILT * (y - 33)) * hw / HB + 0.5))
					end
					plate(Coque, string.format("Lisse_%s_%02d", sd[2], i), rp(A, H(A[1]) - 2.4), rp(B, H(B[1]) - 2.4), rp(A, H(A[1]) + 2.0), 4.0, G.RAIL, { ext = 0.8 })
				end
			end
		end
		if T.kind == "haut" and not T.y1 then   -- pont
			local half = math.min(A[2], B[2]) * (1 - TILT * (Hm - 33) / HB) - 0.8
			if half > 0.6 then
				box(Coque, string.format("Pont_%02d", i), A[1], B[1], Hm - 0.8, Hm, ZC - half, ZC + half, G.PONTHULL)
			end
		end
	end
	local ylo, yhi = T.y0 or -2.7, T.y1 or H(st[1][1])
	local g = (T.kind == "ventre") and G.CARENE or G.COQUE
	local sh = (T.kind == "ventre") and 0.75 or ((T.kind == "haut") and 0.8 or 1)
	local yhiS = T.y1 or H(st[#st][1])
	cap(string.format("Etrave_%d", ti - 1), st[1], true, ylo, yhi, g, sh)
	cap(string.format("Tableau_%d", ti - 1), st[#st], false, ylo, yhiS, g, sh)
end

-- écume autour de la coque, à la flottaison (sauf sous le ponton, côté rue entre x 76 et 176)
for i = 1, #st0 - 1 do
	local A, B = st0[i], st0[i + 1]
	for _, sd in SIDES do
		if not (sd[1] == 1 and A[1] == 76 and B[1] == 176) then
			local function wz(st) return ZC + sd[1] * (st[2] * (1 - 3.7 / HB) + 0.8) end
			local top = (i % 2 == 0) and FY1 or (FY1 - 0.04)
			strip(Eau, string.format("Ecume_Coque_%s_%02d", sd[2], i), A[1], wz(A), B[1], wz(B), 1.6, FY0 - 0.1, top, G.ECUME, 0.6)
		end
	end
end

-- ===== 5. château arrière : blocs droits, porte, fenêtres, départ du vigile =====
local ZCF = ZC + 18      -- face du château côté rue (sur le pont rentré)
box(Chateau, "Chateau_Bas", 152, 210, HDECK - 1, HDECK + 20, ZC - 18, ZCF, G.CHAT)
box(Chateau, "Chateau_Haut", 164, 206, HDECK + 20, HDECK + 34, ZC - 14, ZC + 14, G.CHAT)
box(Chateau, "Fenetre_01", 157, 164, HDECK + 5, HDECK + 13, ZCF, ZCF + 0.3, G.FEN, SMALL)
box(Chateau, "Fenetre_02", 194, 201, HDECK + 5, HDECK + 13, ZCF, ZCF + 0.3, G.FEN, SMALL)
box(Chateau, "Fenetre_03", 170, 177, HDECK + 24, HDECK + 30, ZC + 14, ZC + 14.3, G.FEN, SMALL)
box(Chateau, "Fenetre_04", 192, 199, HDECK + 24, HDECK + 30, ZC + 14, ZC + 14.3, G.FEN, SMALL)
-- contrat (enfants directs du modèle)
box(Navire, "Door", 165.5, 174.5, 0.8, 15.2, ZF - 2.4, ZF + 0.6, G.PORTE, { collide = false })
box(Navire, "GuardSpawn", 168.5, 171.5, 0.8, 1.2, ZF + 4.5, ZF + 7.5, G.PNJ, { t = 1, collide = false, query = false })

-- ===== 6. vitrine, enseigne, intérieur : étagère à 8 derrière le verre, fond à 16 =====
local win = box(Navire, "Window", GL.x0, GL.x1, GL.y0, GL.y1, GLZ0, GLZ1, G.VITRE, { t = 0.55, collide = true })
win.Material = Enum.Material.Glass
box(Navire, "SignPart", 77, 153, 34, 44, ZF - 3.8, ZF + 1, G.ENS)      -- 76 x 10 au-dessus de la vitre (épaisse : elle comble la rentrée de la coque)
-- rideau : taille de la vitre (70 x 30), invisible et sans collision tant qu'il n'est pas baissé (tranché par Clément le 05/12)
box(Navire, "Shutter", GL.x0, GL.x1, 33, 63, -121.7, -121.3, G.MUR, { t = 1, collide = false, query = false })
box(Navire, "Bounds", GL.x0, GL.x1, TOP, 34, -137, ZF, G.PNJ, { t = 1, collide = false, query = false })
-- pièces de la pièce intérieure
box(Interieur, "Sol_Interieur", GL.x0, GL.x1, -0.6, TOP, -137, ZF - 3, G.FONDINT)
box(Interieur, "Fond_Interieur", GL.x0, GL.x1, TOP, 33, -137, -135, G.FONDINT)
box(Interieur, "Plafond_Interieur", GL.x0, GL.x1, 33, 34, -137, ZF - 3, G.PLAFOND)
box(Interieur, "Mur_Interieur_Ouest", GL.x0 - 0.8, GL.x0, TOP, 33, -137, ZF - 2, G.FONDINT)
box(Interieur, "Mur_Interieur_Est", GL.x1, GL.x1 + 0.8, TOP, 33, -137, ZF - 2, G.FONDINT)
-- arcs de blocs (membrures vues de face) contre le fond : deux anneaux elliptiques de blocs droits
local function ring(prefix, a, b, n, thick, depth, zc, g)
	local cy = (TOP + 33) / 2 + 0.1
	for k = 0, n - 1 do
		local t0, t1 = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n
		local x0, y0 = a * math.cos(t0), b * math.sin(t0)
		local x1, y1 = a * math.cos(t1), b * math.sin(t1)
		local mx, my = (x0 + x1) / 2, (y0 + y1) / 2
		local len = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2) * 0.97
		boxC(Interieur, string.format("%s_%02d", prefix, k + 1), XC + mx, cy + my, zc, len, thick, depth, g,
			{ rot = CFrame.Angles(0, 0, math.atan2(y1 - y0, x1 - x0)), collide = false, shadow = false })
	end
end
ring("Arc_Ext", 32, 14.2, 26, 2.4, 2, -134, G.CHARP)
ring("Arc_Int", 26, 9.6, 20, 2.4, 2, -132, G.CHARP)
-- barrots de pont (sous le plafond)
for k = 0, 6 do
	boxC(Interieur, string.format("Barrot_%02d", k + 1), 85 + 10 * k, 32, -126, 2, 2, 10, G.CHARP, SMALL)
end
-- étagère : 2 rangs x 5 travées, avant à 8 studs derrière le verre
local planks = { 9.5, 20.5 }
for r, y in ipairs(planks) do
	box(Interieur, string.format("Etagere_Rang_%d", r), 82, 148, y, y + 1, -131, -127, G.ETAG)
end
for i, dx in ipairs({ -21, -7, 7, 21 }) do
	boxC(Interieur, string.format("Travee_%d", i), XC + dx, 15.7, -129, 1, 31 - TOP, 3, G.ETAG, SMALL)
end
local slot = 0
for r, y in ipairs(planks) do
	for c = 1, 5 do
		slot += 1
		local cx = XC + (c - 3) * 14
		boxC(Navire, string.format("ShelfSlot_%02d", slot), cx, y + 1.2, -129, 6, 0.4, 4, G.PNJ, { t = 1, collide = false, query = false })
		boxC(Interieur, string.format("Colis_Gabarit_%02d", slot), cx, y + 3, -129, 4, 4, 4, G.DECOR, SMALL)
	end
end

-- ===== 7. ponton sur pilotis : de la promenade jusqu'au pied de la vitre =====
-- Allée de 16 de large (x 107..123) de la promenade au quai de la vitrine ; quai de 14 de profondeur (12 libres + 2) le long du flanc,
-- x 64..186 (122 de large pour une vitre de 70) ; dessus à 0,8 (marche de 0,4 depuis la promenade). Rien dessus.
box(Ponton, "Ponton_Allee", 107, 123, 0, DECKTOP, -103.3, QUAYZ + 2, G.PONT)
box(Ponton, "Ponton_Quai", 64, 186, 0, DECKTOP, ZF - 3.5, -103.3, G.PONT)
for i = 0, 12 do   -- pilotis du bord avant du quai
	cylV(Ponton, string.format("Pilotis_Quai_%02d", i + 1), 66 + i * 9.9, BED, 0, -104.2, 1.5, G.PILOTIS)
end
for i = 0, 3 do    -- pilotis de l'allée
	cylV(Ponton, string.format("Pilotis_AlleeO_%02d", i + 1), 108.4, BED, 0, -78 - i * 8, 1.5, G.PILOTIS)
	cylV(Ponton, string.format("Pilotis_AlleeE_%02d", i + 1), 121.6, BED, 0, -78 - i * 8, 1.5, G.PILOTIS)
end
-- écume le long de l'allée et du bord avant du quai
strip(Eau, "Ecume_Allee_O", 106.2, -103.3, 106.2, QUAYZ - 1.4, 1.4, FY0, FY1, G.ECUME)
strip(Eau, "Ecume_Allee_E", 123.8, -103.3, 123.8, QUAYZ - 1.4, 1.4, FY0, FY1, G.ECUME)
strip(Eau, "Ecume_Quai_Avant", 64, -104.0, 186, -104.0, 1.4, FY0, FY1, G.ECUME)
-- marches de sortie de l'eau aux deux bouts du quai (3 marches de 1,1)
for _, e in ipairs({ { "O", -1, 64 }, { "E", 1, 186 } }) do
	for i, top in ipairs({ -0.3, -1.4, -2.5 }) do
		local xa = e[3] + e[2] * 2.7 * (i - 1)
		local xb = e[3] + e[2] * 2.7 * i
		box(Ponton, string.format("Marche_%s_%d", e[1], i), math.min(xa, xb), math.max(xa, xb), BED, top, ZF + 2, ZF + 8, G.HUMIDE)
	end
end
-- bornes d'amarrage et lampadaires aux deux bouts (hors des 12 studs libres et hors du cône des rayons)
for _, x in ipairs({ 70, 182 }) do
	boxC(Ponton, string.format("Bitte_%d", x), x, DECKTOP + 1.2, ZF + 12.5, 1.6, 2.4, 1.6, G.PILOTIS, SMALL)
end
for i, x in ipairs({ 66, 184 }) do
	cylV(Ponton, string.format("Lampadaire_%d_Mat", i), x, DECKTOP, DECKTOP + 15, ZF + 10, 0.9, G.PILOTIS)
	boxC(Ponton, string.format("Lampadaire_%d_Lanterne", i), x, DECKTOP + 16.3, ZF + 10, 2.2, 2.6, 2.2, G.FEN, SMALL)
end

-- ===== 8. gréement : au-dessus de l'enseigne, jamais devant la vitre =====
-- (nom, x, hauteur du mât, [sails: y0, y1, largeur])
local masts = {
	{ "Avant", 50, 142, { { 74, 106, 42 }, { 110, 134, 32 } } },
	{ "Grand", 100, 164, { { 74, 112, 50 }, { 116, 146, 38 } } },
	{ "Artimon", 144, 128, { { 72, 98, 34 }, { 102, 120, 26 } } },
}
for _, m in ipairs(masts) do
	local n, x, top = m[1], m[2], m[3]
	cylV(Greement, "Mat_" .. n, x, HDECK, top, ZC, 2.4, G.MAT, { collide = false, shadow = true })
	for k, s in ipairs(m[4]) do
		local y0, y1, w = s[1], s[2], s[3]
		local sw = w / 3
		for j = 0, 2 do   -- voile gonflée : la bande du milieu avance de 1,6
			local x0 = x - w / 2 + j * sw
			box(Greement, string.format("Voile_%s_%d_%d", n, k, j + 1), x0, x0 + sw, y0, y1, ZC - 0.4 + (j == 1 and 1.6 or 0), ZC + 0.4 + (j == 1 and 1.6 or 0), G.VOILE, SMALL)
		end
		box(Greement, string.format("Vergue_Haute_%s_%d", n, k), x - w / 2 - 2, x + w / 2 + 2, y1, y1 + 1.6, ZC - 0.8, ZC + 0.8, G.MAT, SMALL)
		box(Greement, string.format("Vergue_Basse_%s_%d", n, k), x - w / 2 - 2, x + w / 2 + 2, y0 - 1.6, y0, ZC - 0.8, ZC + 0.8, G.MAT, SMALL)
	end
end
-- bompresse et étais
line(Greement, "Beaupre", Vector3.new(24, 72, ZC), Vector3.new(1, 88, ZC), 1.8, G.MAT)
line(Greement, "Etai_Avant", Vector3.new(50, 142, ZC), Vector3.new(1, 88, ZC), 0.6, G.MAT)
line(Greement, "Etai_Milieu", Vector3.new(100, 164, ZC), Vector3.new(50, 142, ZC), 0.6, G.MAT)
line(Greement, "Etai_Arriere", Vector3.new(100, 164, ZC), Vector3.new(144, 128, ZC), 0.6, G.MAT)
-- haubans : du mât au plat-bord, des deux côtés
for _, m in ipairs(masts) do
	local x = m[2]
	for _, side in ipairs({ 1, -1 }) do
		for _, dx in ipairs({ -9, 9 }) do
			line(Greement, string.format("Hauban_%s_%s_%d", m[1], side == 1 and "Rue" or "Mer", dx), Vector3.new(x, 104, ZC), Vector3.new(x + dx, HDECK + 2, ZC + side * (HB - 3.2)), 0.5, G.MAT)
		end
	end
end

-- ===== 9. décor de plage : blocs gris nommés (emplacements), hors du cône de la vitre =====
-- (nom, x, z, taille x, y, z, hauteur du bas)
local decor = {
	{ "Palmier_01", 10, -84, 9, 14, 9, TOP }, { "Palmier_02", 46, -98, 9, 14, 9, TOP },
	{ "Palmier_03", 230, -84, 9, 14, 9, TOP }, { "Palmier_04", 194, -98, 9, 14, 9, TOP },
	{ "Transat_01", 21, -99, 3, 2, 7, TOP }, { "Transat_02", 27, -99, 3, 2, 7, TOP }, { "Transat_03", 36, -98, 3, 2, 7, TOP },
	{ "Transat_04", 219, -99, 3, 2, 7, TOP }, { "Transat_05", 213, -99, 3, 2, 7, TOP }, { "Transat_06", 204, -98, 3, 2, 7, TOP },
	{ "Parasol_01", 24, -99, 8, 1.5, 8, 8 }, { "Parasol_02", 36, -98, 8, 1.5, 8, 8 }, { "Parasol_03", 216, -99, 8, 1.5, 8, 8 },
	{ "Coffre_01", 6, -110, 3.4, 2.1, 2.2, TOP }, { "Coffre_02", 234, -110, 3.4, 2.1, 2.2, TOP },
	{ "Tonneau_01", 56, -80, 2.4, 3.4, 2.4, TOP }, { "Tonneau_02", 56, -84, 2.4, 3.4, 2.4, TOP },
	{ "Tonneau_03", 184, -80, 2.4, 3.4, 2.4, TOP }, { "Tonneau_04", 184, -84, 2.4, 3.4, 2.4, TOP },
	{ "Barque_01", 4, -136, 5, 2, 12, TOP },
	{ "Rocher_01", 4, -146, 6, 4, 5, TOP }, { "Rocher_02", 3, -120, 5, 3.5, 4, TOP },
	{ "Rocher_03", 236, -146, 6, 4, 5, TOP }, { "Rocher_04", 237, -120, 5, 3.5, 4, TOP }, { "Rocher_05", 60, -76, 4, 3, 4, TOP },
	{ "Rocher_06", 180, -76, 4, 3, 4, TOP },
}
for _, d in ipairs(decor) do
	local n, x, z, sx, sy, sz, y0 = d[1], d[2], d[3], d[4], d[5], d[6], d[7]
	boxC(Decor, n, x, y0 + sy / 2, z, sx, sy, sz, G.DECOR, SMALL)
end
-- masses de roche qui cadrent la mer, au bout des langues de sable (hors des 12 studs et du cône)
for _, side in ipairs({ { "O", false }, { "E", true } }) do
	local function X(a, b) if side[2] then return mirX(a, b) else return a, b end end
	local a0, a1 = X(0, 11)
	box(Decor, "Roche_Masse_" .. side[1] .. "_1", a0, a1, BED, 7, -164, -152, G.ROCHE, SMALL)
	local b0, b1 = X(0.5, 7)
	box(Decor, "Roche_Masse_" .. side[1] .. "_2", b0, b1, 7, 13, -161, -155, G.ROCHE, SMALL)
end

-- ===== 10. trajets de PNJ : marqueurs gris, sans script (le code et les animations sont à Ironix et Clément) =====
local function mark(parent, name, x, y, z)
	local p = boxC(parent, name, x, y, z, 1.6, 1.6, 1.6, G.PNJ, SMALL)
	p.Shape = Enum.PartType.Ball
	p.CanQuery = false
	return p
end
local Pir = folder(Trajets, "Pirates")
local Pla = folder(Trajets, "Plagistes")
-- pirates dans la rue : 3 passants, va-et-vient (marqueurs dans l'ordre du trajet, retour par les mêmes points)
local xs = { 6, 45, 85, 125, 165, 205, 234 }
for i, x in ipairs(xs) do mark(Pir, string.format("Pirate1_Rue_Nord_P%02d", i), x, 2.6, -30) end
for i, x in ipairs(xs) do mark(Pir, string.format("Pirate2_Rue_Sud_P%02d", i), 240 - x, 2.6, 30) end
for i, x in ipairs({ 8, 40, 90, 140, 200, 232 }) do mark(Pir, string.format("Pirate3_Promenade_P%02d", i), x, 3.0, -69) end
-- plagistes assis : sur 4 des 6 transats
for i, t in ipairs({ "Transat_01", "Transat_02", "Transat_04", "Transat_05" }) do
	local d = Decor:FindFirstChild(t)
	mark(Pla, string.format("Plagiste%d_Assis_%s", i, t), d.Position.X - OX, 3.4, d.Position.Z)
end
-- baigneurs : plage -> rampe de 3 marches -> eau, aller-retour lent (ouest, puis miroir est)
local bath = { { -118, 3.0 }, { -124, 3.0 }, { -127.5, 2.0 }, { -130.5, 0.9 }, { -133.5, -0.2 }, { -139, -1.1 } }
for i, b in ipairs(bath) do mark(Pla, string.format("Baigneur1_Ouest_P%02d", i), 16, b[2], b[1]) end
for i, b in ipairs(bath) do mark(Pla, string.format("Baigneur2_Est_P%02d", i), LEN - 16, b[2], b[1]) end

-- ===== 11. mannequins R15 pour l'échelle (5 studs) =====
local function mannequin(name, x, feetY, z)
	local rigs = ServerStorage:FindFirstChild("AnimRigs")
	local src = rigs and rigs:FindFirstChild("Rig_Player")
	local m
	if src then
		m = src:Clone()
		for _, d in m:GetDescendants() do
			if d:IsA("BaseScript") or d:IsA("BodyColors") or d:IsA("Accessory") or d:IsA("Animation") or d:IsA("ObjectValue") then
				d:Destroy()
			end
		end
		for _, d in m:GetDescendants() do
			for _, tg in CollectionService:GetTags(d) do CollectionService:RemoveTag(d, tg) end
		end
		for _, tg in CollectionService:GetTags(m) do CollectionService:RemoveTag(m, tg) end
		local hum = m:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	else
		m = Instance.new("Model")   -- repli hors Studio : silhouette de 5,4 studs
		local function pc(n, sx, sy, sz, px, py)
			local p = Instance.new("Part")
			p.Name = n
			p.Size = Vector3.new(sx, sy, sz)
			p.CFrame = CFrame.new(px, py, 0)
			p.Parent = m
		end
		pc("Torse", 2, 2, 1, 0, 3)
		pc("Tete", 1.2, 1.2, 1.2, 0, 4.8)
		pc("BrasG", 1, 2, 1, -1.5, 3)
		pc("BrasD", 1, 2, 1, 1.5, 3)
		pc("JambeG", 1, 2, 1, -0.5, 1)
		pc("JambeD", 1, 2, 1, 0.5, 1)
	end
	m.Name = name
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.Color = gray(235)
			if d:IsA("MeshPart") then d.TextureID = "" end
		end
	end
	m.Parent = Mannequins
	local cf, size = m:GetBoundingBox()
	local bottom = cf.Position.Y - size.Y / 2
	m:PivotTo(m:GetPivot() + Vector3.new(OX + x - cf.Position.X, feetY - bottom, z - cf.Position.Z))
	local _, s2 = m:GetBoundingBox()
	print(string.format("[Z2] mannequin %s : hauteur %.2f studs", name, s2.Y))
	return m
end
mannequin("Mannequin_Rue", 82, 0, -48)
mannequin("Mannequin_Vitre", 98, DECKTOP, ZF + 6)

-- ===== caméras : 4 vues à hauteur de joueur (yeux à 5 au-dessus du sol où il se tient) =====
local function V(x, y, z) return Vector3.new(OX + x, y, z) end
_G.Z2_GABARIT_CAMS = function(i)
	local cam = workspace.CurrentCamera
	local views = {
		{ V(30, 5.4, 78), V(135, 40, -125), "1 trottoir d'en face, trois-quarts" },
		{ V(XC, 5.4, -36), V(XC, 30, -118), "2 rue cote bassin (voie nord), face a la vitre" },
		{ V(XC, DECKTOP + 5, QUAYZ - 3), V(XC, 18, -118), "3 debut du ponton, vers la vitre" },
		{ V(45, 150, 110), V(120, 0, -118), "4 de haut, trois-quarts : bassin, plage, navire" },
	}
	local v = views[i]
	assert(v, "Z2_GABARIT_CAMS(1..4)")
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 70
	cam.CFrame = CFrame.lookAt(v[1], v[2])
	cam.Focus = CFrame.new(v[2])
	return v[3]
end

-- ===== test par rayons : de la rue (et de l'allée du ponton) vers chaque point de la vitre =====
_G.Z2_GABARIT_RAYS = function()
	local window = Navire:FindFirstChild("Window")
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { Mannequins, Trajets }
	params.RespectCanCollide = false
	local total, blocked = 0, 0
	local culprits = {}
	local zMid = (GLZ0 + GLZ1) / 2
	local origins = {}
	for _, oz in ipairs({ -60, -30, 0 }) do
		for _, ox in ipairs({ 65, 90, 115, 140, 165 }) do table.insert(origins, { ox, 5.5, oz }) end
	end
	for _, ox in ipairs({ 110, 115, 120 }) do table.insert(origins, { ox, DECKTOP + 5, -90 }) end   -- depuis l'allée du ponton
	for _, o in ipairs(origins) do
		local origin = Vector3.new(OX + o[1], o[2], o[3])
		for ix = 0, 14 do
			for iy = 0, 6 do
				local target = Vector3.new(OX + 82 + ix * (66 / 14), 5 + iy * (26 / 6), zMid)
				local dir = target - origin
				local hit = workspace:Raycast(origin, dir.Unit * (dir.Magnitude + 1), params)
				total += 1
				if not hit or hit.Instance ~= window then
					blocked += 1
					local nm = hit and hit.Instance:GetFullName() or "(rien)"
					culprits[nm] = (culprits[nm] or 0) + 1
				end
			end
		end
	end
	print(string.format("[Z2] rayons rue/ponton -> vitre : %d lances, %d arretes", total, blocked))
	for nm, n in culprits do print("   arrete par " .. nm .. " : " .. n) end
	return total, blocked
end

-- ===== l'eau se voit-elle de la chaussée ? rayons de l'oeil (y 5,4) vers 27 points de la surface du bassin ouvert (z -77..-101, devant le quai
-- du ponton), à 0,05 au-dessus de l'eau ; la mer sous le ponton et derrière la coque n'est pas comptée =====
_G.Z2_GABARIT_EAU = function()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { Mannequins, Trajets }
	params.RespectCanCollide = false
	local out = {}
	for _, oz in ipairs({ 64, 30, 8, -30, -60 }) do
		local seen, tot, nearest = 0, 0, nil
		for _, ox in ipairs({ 90, 115, 140 }) do
			local origin = Vector3.new(OX + ox, 5.4, oz)
			for tz = -77, -101, -3 do
				local target = Vector3.new(OX + ox, WATER + 0.05, tz)
				local dir = target - origin
				local hit = workspace:Raycast(origin, dir, params)
				tot += 1
				if not hit then
					seen += 1
					if not nearest or tz > nearest then nearest = tz end
				end
			end
		end
		print(string.format("[Z2] eau vue depuis la chaussee (yeux a z=%d) : %d / %d points libres de la surface, le plus proche a z=%s", oz, seen, tot, tostring(nearest)))
		out[oz] = seen
	end
	return out
end

-- ===== contrôles : devant la vitre, décor hors du cône, z-fighting, pièces =====
local function bounds(p)
	local r = p.CFrame
	local s = p.Size
	local hx = (math.abs(r.XVector.X) * s.X + math.abs(r.YVector.X) * s.Y + math.abs(r.ZVector.X) * s.Z) / 2
	local hy = (math.abs(r.XVector.Y) * s.X + math.abs(r.YVector.Y) * s.Y + math.abs(r.ZVector.Y) * s.Z) / 2
	local hz = (math.abs(r.XVector.Z) * s.X + math.abs(r.YVector.Z) * s.Y + math.abs(r.ZVector.Z) * s.Z) / 2
	local c = r.Position
	return { c.X - hx, c.Y - hy, c.Z - hz }, { c.X + hx, c.Y + hy, c.Z + hz }
end
local function aligned(p)
	local r = p.CFrame
	local function near1(a) return math.abs(math.abs(a) - 1) < 1e-3 end
	return near1(r.XVector.X) and near1(r.YVector.Y) and near1(r.ZVector.Z)
end

_G.Z2_GABARIT_CHECK = function()
	-- a) rien dans les 12 studs devant la vitre (hors ponton, navire, eau, mannequins)
	local ok = true
	local a0 = Vector3.new(OX + 76, 0.5, ZF)
	local a1 = Vector3.new(OX + 154, 40, ZF + 12)
	for _, p in DST:GetDescendants() do
		if p:IsA("BasePart") and not p:IsDescendantOf(Mannequins) and not p:IsDescendantOf(Trajets)
			and not p:IsDescendantOf(Navire) and not p:IsDescendantOf(Eau) and not p:IsDescendantOf(Ponton) then
			local lo, hi = bounds(p)
			if hi[1] > a0.X and lo[1] < a1.X and hi[2] > a0.Y and lo[2] < a1.Y and hi[3] > a0.Z and lo[3] < a1.Z then
				print("[Z2] DANS les 12 studs devant la vitre : " .. p:GetFullName())
				ok = false
			end
		end
	end
	-- a bis) sur le ponton, seuls le tablier, les pilotis, les marches, les bittes et les lampadaires ; rien dans la boîte (hors tablier)
	for _, p in Ponton:GetChildren() do
		if p.Name ~= "Ponton_Quai" and p.Name ~= "Ponton_Allee" then
			local lo, hi = bounds(p)
			if hi[1] > a0.X and lo[1] < a1.X and hi[2] > a0.Y and lo[2] < a1.Y and hi[3] > a0.Z and lo[3] < a1.Z then
				print("[Z2] objet du ponton dans les 12 studs : " .. p.Name)
				ok = false
			end
		end
	end
	-- b) décor hors du cône x 62..178 (rayons depuis x 65..165)
	for _, p in Decor:GetChildren() do
		local lo, hi = bounds(p)
		if hi[1] > OX + 62 and lo[1] < OX + 178 then
			print("[Z2] decor dans le cone de la vitre : " .. p.Name)
			ok = false
		end
	end
	-- c) chevauchements du décor entre eux
	local dec = Decor:GetChildren()
	for i = 1, #dec do
		for j = i + 1, #dec do
			local l1, h1 = bounds(dec[i])
			local l2, h2 = bounds(dec[j])
			if h1[1] > l2[1] and h2[1] > l1[1] and h1[2] > l2[2] and h2[2] > l1[2] and h1[3] > l2[3] and h2[3] > l1[3] then
				print("[Z2] decor qui se chevauche : " .. dec[i].Name .. " / " .. dec[j].Name)
				ok = false
			end
		end
	end
	-- d) z-fighting : deux faces visibles de même sens, dans le même plan, qui se recouvrent (pièces alignées, sans le dessous)
	local items = {}
	for _, p in DST:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 and aligned(p) and not p:IsDescendantOf(Mannequins) and not p:IsDescendantOf(Trajets)
			and p.Name ~= "Eau_Volume" then
			local lo, hi = bounds(p)
			table.insert(items, { p = p, lo = lo, hi = hi })
		end
	end
	local zf = 0
	for i = 1, #items do
		for j = i + 1, #items do
			local A, B = items[i], items[j]
			for ax = 1, 3 do
				local o1, o2 = ax % 3 + 1, (ax + 1) % 3 + 1
				local ovl1 = math.min(A.hi[o1], B.hi[o1]) - math.max(A.lo[o1], B.lo[o1])
				local ovl2 = math.min(A.hi[o2], B.hi[o2]) - math.max(A.lo[o2], B.lo[o2])
				if ovl1 > 0.05 and ovl2 > 0.05 then
					if math.abs(A.hi[ax] - B.hi[ax]) < 0.02 or (ax ~= 2 and math.abs(A.lo[ax] - B.lo[ax]) < 0.02) then
						zf += 1
						if zf <= 15 then print("[Z2] z-fighting possible : " .. A.p.Name .. " / " .. B.p.Name .. " (axe " .. ax .. ")") end
						break
					end
				end
			end
		end
	end
	if zf > 0 then ok = false end
	-- e) nombre de pièces
	local total, mann, marks = 0, 0, 0
	for _, p in DST:GetDescendants() do
		if p:IsA("BasePart") then
			total += 1
			if p:IsDescendantOf(Mannequins) then mann += 1 elseif p:IsDescendantOf(Trajets) then marks += 1 end
		end
	end
	print(string.format("[Z2] pieces : %d au total (dont %d de mannequins, %d marqueurs de trajets) ; z-fighting possible : %d ; controle %s",
		total, mann, marks, zf, ok and "OK" or "A REVOIR"))
	return total, zf, ok
end

-- ===== lancement =====
print(string.format("[Z2] gabarit v2 pose : x %d..%d, z -300..120 (OX=%d). Vitre au centre x=%d, y 3..33.", OX, OX + LEN, OX, OX + XC))
_G.Z2_GABARIT_RAYS()
_G.Z2_GABARIT_EAU()
_G.Z2_GABARIT_CHECK()

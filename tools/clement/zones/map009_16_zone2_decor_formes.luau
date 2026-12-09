-- map009_16_zone2_decor_formes.luau — MAP-009, cinquieme passe : les FORMES du decor de la zone 2 (plage pirate).
-- Demande de Clement (09/12) : « des erreurs sur les elements du decor : palmiers en rondins decales, ancre en rectangles croises, retire les studs
-- sur les elements de decor, inspire-toi de la zone 1 ; formes un peu ondulees ou triangulaires comme sur la zone 3 ».
--
-- Cause : le decor de la zone 2 a ete ecrit a la main avec des boites et des cylindres poses en tranches (une piece par rondin, decalee pour
-- « pencher », deux barres posees en croix pour l'ancre, cinq blocs gris tournes pour les rochers) et toutes ces pieces portent la variante Studs,
-- alors qu'en zone 1 (et en zone 3) les sujets sont des volumes droits ou des WedgeParts, et le mobilier est lisse.
--
-- Ce que fait le script (tout dans _PROTO_ZONE2_PIRATE_V6/Decor_Plage, Decor_Plage_V2, Decor_Plage_V3, rien d'autre) :
--   (a) plus de tenons : MaterialVariant vide et SmoothPlastic sur toutes les pieces du decor (comme les etals, bancs, abri, lampadaires de la zone 1 ;
--       la zone 1 ne garde les tenons que sur ses facades, immeubles, murs de fond et le sol de la route) ;
--   (b) palmiers refaits sur place (meme pied, meme sommet, meme nombre) : tronc courbe de 7 a 12 cylindres courts qui se chevauchent de moitie, chacun couche sur la
--       tangente (angle partage au joint), effile de 100 % a 50 %, sans socle ; couronne de 7 palmes de 46 a 54 % de la hauteur du tronc, chacune de 3 lames
--       triangulaires en WedgeParts (angle croissant : elles montent d'environ 20 degres puis retombent, pointes sous la cime, plus larges pres du tronc), 2 verts, 3 noix ;
--   (c) ancre refaite : anneau, jas, verge inclinee de 14 degres, bras en arc, pattes triangulaires ; plantee de biais dans une butte de sable a facettes (coque de
--       triangles, couleur du sable) qui couvre le pied et la moitie basse de la patte la plus basse ;
--   (d) rochers : chaque rocher (grand et petits) est une coque de triangles (enveloppe convexe de points irreguliers : plus large en bas, dessus en pans inclines,
--       3 gris de la famille A) ; plus aucune boite ;
--   (e) tonneaux : trois tranches octogonales (ventre) et deux cerceaux de fer ; coffre : couvercle a pans coupes et sangles qui l'epousent ;
--       caisses du grand mat : prisme octogonal ; parasols : toit en huit secteurs triangulaires ; etoiles de mer : cinq lames triangulaires ;
--       cabines : pignons en WedgeParts. Bouees, serviettes, seaux, ballons : seulement lisses (leur forme se lit deja).
--   Plafond : REF_PARTS + MAX_EXTRA (700). Rien n'est abandonne : si le total prevu depasse, le script s'arrete avant d'ecrire et affiche le depassement
--   (ALLOW_OVER = true pour passer outre, sur decision du Chef).
-- Rien n'est ajoute : meme nombre d'objets, memes positions (la grappe garde son sable vide autour). Aucun Script, aucun Highlight.
--
-- Garde DEV par PlaceId ; sauvegarde des trois dossiers de decor dans ServerStorage/MapBackups/2026-12-09_MAP009_decor_formes ;
-- attribut MAP009_Z2_DECOR_FORMES sur le pilote contre un second passage ; ChangeHistoryService ; compte rendu imprime.
-- DRY_RUN = true : construit en memoire, controle et affiche, n'ecrit rien dans la place.
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE2_PIRATE_V6"
local ATTR = "MAP009_Z2_DECOR_FORMES"
local BACKUP = "2026-12-09_MAP009_decor_formes"
local DRY_RUN = false
local REF_PARTS = 4457            -- pieces de la zone 2 avant la cinquieme passe (quatrieme passe + objets enfonces)
local MAX_EXTRA = 950            -- plafond du Chef (09/12, releve apres les retouches) : au plus 950 pieces de plus que REF_PARTS
local ALLOW_OVER = false          -- true : ecrire meme au-dessus du plafond (a ne mettre que sur decision du Chef)
local ZMAX = 90.5                 -- le decor ne depasse jamais |z| = 90,5
local LANE_Z = 20                 -- voie de course libre
local FRONDS = 7

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 16] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not (pilote and pilote:FindFirstChild("Sol_Z2")) then
	note("[MAP009 16] ARRET : pilote de la zone 2 incomplet. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute(ATTR) then
	note("[MAP009 16] deja fait (attribut " .. ATTR .. ") : rien a faire. Pour rejouer : restaurer la sauvegarde puis retirer l'attribut.")
	return fin()
end
local roots = {}
for _, n in ipairs({ "Decor_Plage", "Decor_Plage_V2", "Decor_Plage_V3" }) do
	local f = pilote:FindFirstChild(n)
	if f then roots[#roots + 1] = f end
end
if #roots == 0 then
	note("[MAP009 16] ARRET : aucun dossier Decor_Plage*. Rien n'a ete touche.")
	return fin()
end

-- ---------------------------------------------------------------- aides de mesure
local function countParts(r)
	local n = 0
	for _, d in r:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	return n
end
local function halfExt(cf, s)
	return Vector3.new(
		(math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z) / 2,
		(math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2,
		(math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z) / 2)
end
-- bas reel d'une piece : pour un WedgePart, ses six sommets (la boite englobante deborde du triangle)
local function lowY(p)
	if p.ClassName == "WedgePart" then
		local sx, sy, sz = p.Size.X / 2, p.Size.Y / 2, p.Size.Z / 2
		local m = 1e9
		for _, vx in { -sx, sx } do
			for _, vyz in { { -sy, -sz }, { -sy, sz }, { sy, sz } } do
				m = math.min(m, p.CFrame:PointToWorldSpace(Vector3.new(vx, vyz[1], vyz[2])).Y)
			end
		end
		return m
	end
	if p.ClassName == "Part" and p.Shape == Enum.PartType.Cylinder then
		local ay = math.abs(p.CFrame.RightVector.Y)
		return p.Position.Y - (p.Size.X / 2 * ay + p.Size.Y / 2 * math.sqrt(math.max(0, 1 - ay * ay)))
	end
	return p.Position.Y - halfExt(p.CFrame, p.Size).Y
end
local function boxOfParts(parts)
	local mn, mx = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
	for _, p in ipairs(parts) do
		local h = halfExt(p.CFrame, p.Size)
		local a, b = p.Position - h, p.Position + h
		mn = Vector3.new(math.min(mn.X, a.X), math.min(mn.Y, a.Y), math.min(mn.Z, a.Z))
		mx = Vector3.new(math.max(mx.X, b.X), math.max(mx.Y, b.Y), math.max(mx.Z, b.Z))
	end
	return mn, mx
end
local function childParts(f)
	local t = {}
	for _, c in f:GetChildren() do if c:IsA("BasePart") then t[#t + 1] = c end end
	return t
end
local function insideBox(nmn, nmx, omn, omx, mxz, my)
	return nmn.X >= omn.X - mxz and nmx.X <= omx.X + mxz and nmn.Z >= omn.Z - mxz and nmx.Z <= omx.Z + mxz and nmx.Y <= omx.Y + my
end

local before = countParts(pilote)
local beforeRoots = {}
for _, r in ipairs(roots) do beforeRoots[r.Name] = countParts(r) end
local studsBefore = 0
for _, r in ipairs(roots) do
	for _, d in r:GetDescendants() do if d:IsA("BasePart") and d.MaterialVariant ~= "" then studsBefore += 1 end end
end

-- ---------------------------------------------------------------- constructeurs de pieces
local function V(x, y, z) return Vector3.new(x, y, z) end
local UPV = Vector3.new(0, 1, 0)
local nBuilt = 0
local function mk(class, par, name, size, cf, color, shape)
	local p = Instance.new(class)
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = Color3.fromHex(color)
	p.Material = Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.Parent = par
	nBuilt += 1
	return p
end
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
local function box(par, name, size, cf, color) return mk("Part", par, name, size, cf, color) end
local function cylV(par, name, d, h, cf, color) return mk("Part", par, name, V(h, d, d), cf * CFrame.Angles(0, 0, math.pi / 2), color, CYL) end
local function ball(par, name, d, cf, color) return mk("Part", par, name, V(d, d, d), cf, color, BALL) end
-- prisme triangulaire (un WedgePart) : angle droit en R, jambe P1 sur le Z local (pointe fine), jambe P2 sur le Y local, epaisseur t centree sur le plan du triangle
local function wedgeRA(par, name, R, P1, P2, t, color)
	local zl, yl = R - P1, P2 - R
	local sz, sy = zl.Magnitude, yl.Magnitude
	if sz < 0.02 or sy < 0.02 then return nil end
	local Z, Y = zl / sz, yl / sy
	local X = Y:Cross(Z)
	return mk("WedgePart", par, name, V(t, sy, sz), CFrame.fromMatrix(R + Y * (sy / 2) - Z * (sz / 2), X, Y, Z), color)
end
-- triangle quelconque, epaisseur t : coupe par la hauteur sur le plus grand cote, deux WedgeParts
local function triPlate(par, name, A, B, C, t, color, off)
	if off then A, B, C = A + off, B + off, C + off end
	local ab, bc, ca = (B - A).Magnitude, (C - B).Magnitude, (A - C).Magnitude
	local P, Q, Rr
	if ab >= bc and ab >= ca then P, Q, Rr = A, B, C elseif bc >= ca then P, Q, Rr = B, C, A else P, Q, Rr = C, A, B end
	local u = (Q - P).Unit
	local F = P + u * (Rr - P):Dot(u)
	wedgeRA(par, name .. "a", F, P, Rr, t, color)
	wedgeRA(par, name .. "b", F, Q, Rr, t, color)
end
-- barre entre deux points (boite longue)
local function bar(par, name, a, b, w, h, color)
	local len = (b - a).Magnitude
	return box(par, name, V(w, h, len), CFrame.lookAt((a + b) / 2, b), color)
end
local function T(x, y, z, yawDeg) return CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yawDeg or 0), 0) end

-- ---------------------------------------------------------------- coques facettees (palmes exclues) : enveloppe convexe d'un petit nuage de points
local JIT = { 0.93, 1.06, 0.88, 1.04, 0.97, 1.08 }
-- force brute (quelques dizaines de triplets) : liste de triangles { i, j, k, normale sortante, aire x 2 }
local function hullFaces(pts)
	local faces, n = {}, #pts
	for i = 1, n - 2 do
		for j = i + 1, n - 1 do
			for k = j + 1, n do
				local nn = (pts[j] - pts[i]):Cross(pts[k] - pts[i])
				local m = nn.Magnitude
				if m > 1e-3 then
					nn = nn / m
					local d = nn:Dot(pts[i])
					local pos, neg, cop = 0, 0, 0
					for q = 1, n do
						if q ~= i and q ~= j and q ~= k then
							local e = nn:Dot(pts[q]) - d
							if e > 0.02 then pos += 1 elseif e < -0.02 then neg += 1 else cop += 1 end
						end
					end
					if cop == 0 and (pos == 0 or neg == 0) then
						faces[#faces + 1] = { i, j, k, pos == 0 and nn or -nn, m }
					end
				end
			end
		end
	end
	return faces
end
-- chaque triangle de l'enveloppe devient un petit prisme (2 WedgeParts) dont la face exterieure est sur la surface ; pal = { bas, milieu, haut } par pente
local function shellFromPoints(par, nm, pts, pal, tmax)
	local k = 0
	for _, fc in ipairs(hullFaces(pts)) do
		local nn = fc[4]
		if nn.Y > -0.85 then
			k += 1
			local col = nn.Y > 0.6 and pal[3] or (nn.Y > 0.25 and pal[2] or pal[1])
			local le = math.max((pts[fc[2]] - pts[fc[1]]).Magnitude, (pts[fc[3]] - pts[fc[2]]).Magnitude, (pts[fc[1]] - pts[fc[3]]).Magnitude)
			local t = math.clamp(fc[5] / le * 0.55, 0.08, tmax)
			triPlate(par, nm .. "_F" .. k, pts[fc[1]], pts[fc[2]], pts[fc[3]], t, col, -nn * (t / 2))
		end
	end
	return k
end
-- anneau de points irreguliers : n points a la hauteur y, rayons rx, rz, jitter j
local function ring(F, n, rx, rz, y, phase, jit, off)
	local r = {}
	for i = 1, n do
		local a = phase + (i - 1) * 2 * math.pi / n + (JIT[(i * 2 + off) % 6 + 1] - 1) * 0.9
		local rr = 1 + (JIT[(i + off) % 6 + 1] - 1) * jit
		r[#r + 1] = F:PointToWorldSpace(V(math.cos(a) * rx * rr, y, math.sin(a) * rz * rr))
	end
	return r
end

-- ---------------------------------------------------------------- 1. palmier
local TRUNK1, TRUNK2, CROWN_C, GREEN1, GREEN2, NUT = "A86438", "89502F", "744124", "2FA66B", "1E8A57", "54301F"
-- base : pied au sol ; top : sommet du tronc (x, y, z) ; psi0 : phase des palmes ; k : echelle des palmes (1 = normal)
-- tronc : cylindres courts qui se chevauchent de moitie, chacun couche sur la tangente de la courbe (l'angle est donc partage a chaque joint), effile de 100 % a 50 % ;
-- palmes : 7, de 46 a 54 % de la hauteur du tronc, chacune faite de 3 lames triangulaires (2 WedgeParts chacune) qui s'enchainent avec un angle croissant :
-- elles montent d'environ 20 degres, puis tombent nettement ; les pointes finissent plus bas que la base de la cime ; plus larges pres du tronc
local function palmier(par, base, top, psi0, k)
	local H = top.Y - base.Y
	local lean = V(top.X - base.X, 0, top.Z - base.Z)
	local n = math.max(7, math.floor(H / 1.3 + 0.5))
	local D0 = 0.12 * H + 0.5
	local D1 = D0 * 0.5
	local function pt(t) return V(base.X + lean.X * t ^ 1.6, base.Y + H * t, base.Z + lean.Z * t ^ 1.6) end
	for i = 1, n do
		local t0, t1 = (i - 1) / n, i / n
		local tm = (t0 + t1) / 2
		local dir = (pt(math.min(1, tm + 0.02)) - pt(math.max(0, tm - 0.02))).Unit
		local len = (pt(t1) - pt(t0)).Magnitude
		local d = D0 + (D1 - D0) * tm
		local cf = CFrame.lookAt(pt(tm), pt(tm) + dir) * CFrame.Angles(0, math.pi / 2, 0)
		local tr = mk("Part", par, "Palmier_Tronc" .. i, V(len * 1.5, d, d), cf, i <= 2 and TRUNK2 or ((i % 2 == 0) and TRUNK1 or "9C5C34"), CYL)
		if i == 1 then
			-- le premier cylindre ne passe pas sous le sol : on le releve, son bas touche le sable
			local ay = math.abs(dir.Y)
			local dz = (tr.Size.X / 2 * ay + d / 2 * math.sqrt(math.max(0, 1 - ay * ay))) - (tr.Position.Y - base.Y)
			if dz > 0 then tr.CFrame = CFrame.new(0, dz, 0) * tr.CFrame end
		end
	end
	local tp = V(top.X, base.Y + H, top.Z)
	local dcime = D1 * 1.7
	ball(par, "Palmier_Cime", dcime, CFrame.new(tp + V(0, 0.1, 0)), CROWN_C)
	local C0 = tp + V(0, 0.4, 0)
	for f = 0, FRONDS - 1 do
		local psi = psi0 + f * 2 * math.pi / FRONDS + math.rad(((f * 5) % 3 - 1) * 8)
		local Lf = 0.5 * H * k * (f % 2 == 0 and 1.04 or 0.92)
		local dirH = V(math.sin(psi), 0, math.cos(psi))
		local rr = V(math.cos(psi), 0, -math.sin(psi))
		local el = { math.rad(20 + (f % 3) * 3), math.rad(-12 - ((f + 1) % 3) * 3), math.rad(-50 - (f % 2) * 6) }
		local fr = { 0.30, 0.34, 0.36 }
		local P = { C0 }
		for i = 1, 3 do P[i + 1] = P[i] + (dirH * math.cos(el[i]) + UPV * math.sin(el[i])) * (Lf * fr[i]) end
		local W = { Lf * 0.25, Lf * 0.25, Lf * 0.13 }
		local base_i = { P[2], P[2], P[3] }      -- centre de la base de chaque lame
		local apex = { P[1], P[3], P[4] }        -- pointe de chaque lame
		local phi = math.rad(18)
		for i = 1, 3 do
			local nrm = UPV * math.cos(el[i]) - dirH * math.sin(el[i])
			local col = ((f + i) % 2 == 0) and GREEN1 or GREEN2
			for _, sg in { -1, 1 } do
				local side = rr * (sg * math.cos(phi)) + nrm * math.sin(phi)
				wedgeRA(par, "Palmier_Palme" .. f .. "_" .. i .. (sg > 0 and "a" or "b"), base_i[i], apex[i], base_i[i] + side * W[i], 0.16, col)
			end
		end
	end
	for i = 0, 2 do
		local a = math.rad(i * 120 + 30)
		ball(par, "Palmier_Noix" .. i, 0.75, CFrame.new(C0 + V(math.cos(a) * 0.75, -0.75, math.sin(a) * 0.75)), NUT)
	end
end

-- ---------------------------------------------------------------- 2. ancre (repere A : y = 0 au sol, plan de l'ancre = XY, bras le long de X)
local STEEL, STEEL2, STEEL3 = "4A5568", "6B7A90", "354154"
local DUNE1, DUNE2, DUNE3 = "D9B867", "E4C47A", "EDD08C"
local function ancre(par, O, yawDeg, leanDeg, sc)
	local L = CFrame.new(O) * CFrame.Angles(0, math.rad(yawDeg), 0) * CFrame.Angles(0, 0, math.rad(leanDeg))
	local function Pw(x, y) return L:PointToWorldSpace(V(x * sc, y * sc, 0)) end
	local Ls = 5.2
	box(par, "Ancre_Verge", V(0.55 * sc, Ls * sc, 0.55 * sc), L * CFrame.new(0, Ls * sc / 2, 0), STEEL)
	box(par, "Ancre_Jas", V(3.0 * sc, 0.38 * sc, 0.5 * sc), L * CFrame.new(0, (Ls - 0.55) * sc, 0), STEEL2)
	for i, z in { -1.5, 1.5 } do box(par, "Ancre_JasBout" .. i, V(0.5 * sc, 0.5 * sc, 0.62 * sc), L * CFrame.new(z * sc, (Ls - 0.55) * sc, 0), STEEL3) end
	local rc = Ls + 0.72
	for k = 0, 7 do
		local a = math.rad(k * 45)
		box(par, "Ancre_Anneau" .. k, V(0.28 * sc, 0.69 * sc, (0.32 - 0.012 * (k % 2)) * sc), L * CFrame.new(math.cos(a) * 0.72 * sc, (rc + math.sin(a) * 0.72) * sc, 0) * CFrame.Angles(0, 0, a), STEEL)
	end
	box(par, "Ancre_Couronne", V(0.95 * sc, 0.7 * sc, 0.8 * sc), L * CFrame.new(0, 0.12 * sc, 0), STEEL3)
	local th = { 0, 15.5, 31, 46.5, 62 }
	for _, sx in { -1, 1 } do
		for i = 1, 4 do
			local a0, a1 = math.rad(th[i]), math.rad(th[i + 1])
			local p0 = V(sx * 2 * math.sin(a0), 2 - 2 * math.cos(a0), 0)
			local p1 = V(sx * 2 * math.sin(a1), 2 - 2 * math.cos(a1), 0)
			local m = (p0 + p1) / 2
			local len = (p1 - p0).Magnitude
			local ang = math.atan2(p1.Y - p0.Y, p1.X - p0.X)
			box(par, "Ancre_Bras" .. (sx > 0 and "D" or "G") .. i, V(len * 1.1 * sc, 0.5 * sc, (0.5 - 0.014 * ((i + (sx > 0 and 1 or 0)) % 2)) * sc), L * CFrame.new(m.X * sc, m.Y * sc, 0) * CFrame.Angles(0, 0, ang), STEEL)
		end
		local ae = math.rad(62)
		local E = V(sx * 2 * math.sin(ae), 2 - 2 * math.cos(ae), 0)
		local tg = V(sx * math.cos(ae), math.sin(ae), 0)
		local nn = V(sx * math.sin(ae), -math.cos(ae), 0)
		local apex = E + tg * 1.5
		local b1, b2 = E + nn * 0.8, E - nn * 0.8
		triPlate(par, "Ancre_Patte" .. (sx > 0 and "D" or "G"), Pw(b1.X, b1.Y), Pw(b2.X, b2.Y), Pw(apex.X, apex.Y), 0.5 * sc, STEEL2)
	end
	-- remonter l'ensemble pour qu'aucune piece ne passe sous le sol
	local mn = boxOfParts(childParts(par))
	local lift = 0.2 - mn.Y
	if lift > 0 then for _, p in childParts(par) do p.CFrame = CFrame.new(0, lift, 0) * p.CFrame end end
	-- butte de sable a facettes, basse et irreguliere : couvre le pied et la moitie basse de la patte la plus basse (l'ancre est plantee de biais)
	local low, lowY = nil, 1e9
	for _, p in childParts(par) do
		if p.Name:sub(1, 11) == "Ancre_Patte" and p.Position.Y < lowY then low, lowY = p, p.Position.Y end
	end
	local crown = par:FindFirstChild("Ancre_Couronne")
	local c = crown and crown.Position or V(O.X, 0.3, O.Z)
	local lp = low and low.Position or c
	local cen = V((c.X * 0.3 + lp.X * 0.7), 0, (c.Z * 0.3 + lp.Z * 0.7))
	local hb = math.max(0.9, math.min(1.8, (low and low.Position.Y or 1.0) * 1.1))
	local axis = (V(lp.X - c.X, 0, lp.Z - c.Z))
	local ang0 = axis.Magnitude > 0.1 and math.atan2(axis.Z, axis.X) or 0
	local F = CFrame.new(cen) * CFrame.Angles(0, -ang0, 0)
	local pts = ring(F, 6, 3.4 * sc, 2.0 * sc, 0.2, 0.2, 0.2, 1)
	pts[#pts + 1] = F:PointToWorldSpace(V(-0.2 * sc, hb, 0.15 * sc))
	pts[#pts + 1] = F:PointToWorldSpace(V(1.0 * sc, hb * 0.95, -0.4 * sc))
	pts[#pts + 1] = F:PointToWorldSpace(V(-1.2 * sc, hb * 0.7, 0.55 * sc))
	shellFromPoints(par, "Ancre_Butte", pts, { DUNE1, DUNE2, DUNE3 }, 0.2)
end

-- ---------------------------------------------------------------- 3. rochers (repere F : y = 0 au sol ; w le long de X, d le long de Z)
-- Chaque rocher est une COQUE de triangles (famille A de Clement : plus large en bas, flancs inclines, dessus en pans de pentes differentes, contour irregulier,
-- 3 gris) : nb points au sol, ns epaules, un sommet decentre ; aucune boite.
local ROCK_D, ROCK_M, ROCK_T = "6E665C", "8F877B", "ADA597" -- gris chauds le 09/12 (scripts 17 et 18 : le Lighting violet teinte les gris neutres)
local function rockShell(par, nm, F, w, d, h, nb, ns, phase)
	local pts = ring(F, nb, w / 2, d / 2, 0.2, phase, 1, 0)
	if ns > 0 then
		for i = 1, ns do
			local a = phase + 0.45 + (i - 1) * 2 * math.pi / ns + (JIT[(i * 3) % 6 + 1] - 1) * 0.8
			local rs = 0.84 * JIT[(i + 2) % 6 + 1]
			pts[#pts + 1] = F:PointToWorldSpace(V(math.cos(a) * w / 2 * rs, h * (0.74 + 0.16 * (JIT[(i + 1) % 6 + 1] - 0.97)), math.sin(a) * d / 2 * rs))
		end
	end
	pts[#pts + 1] = F:PointToWorldSpace(V(0.12 * w, h * (nb >= 5 and 1 or 0.9), -0.08 * d))
	shellFromPoints(par, nm, pts, { ROCK_D, ROCK_M, ROCK_T }, nb >= 5 and 0.22 or 0.12)
end
-- groupe de rochers : memes positions que l'ancien (R4, pose sur le premier, est retire) ; { numero, x, z, lacet, largeur, profondeur, hauteur, points au sol, epaules, phase }
local ROCKS = {
	{ 1, 0, 0, 20, 3.4, 2.8, 2.2, 5, 3, 0.3 },
	{ 2, 2.5, 0.9, -30, 2.6, 2.4, 1.5, 4, 1, 0.8 },
	{ 3, -1.9, -0.7, 50, 2.2, 2.0, 2.4, 4, 1, 1.4 },
	{ 5, -3.2, 1.6, 35, 1.3, 1.2, 0.8, 3, 0, 0.5 },
	{ 6, -0.2, -2.4, -15, 2.4, 2.2, 2.1, 4, 1, 2.1 },
}
local function rockGroup(par, B, s, has6, shrink)
	for _, r in ipairs(ROCKS) do
		if r[1] ~= 6 or has6 then
			local F = B * T(r[2] * s, 0, r[3] * s, r[4])
			rockShell(par, "Rocher_" .. r[1], F, r[5] * s * shrink * 1.05, r[6] * s * shrink * 1.05, r[7] * s, r[8], r[9], r[10])
		end
	end
end

-- ---------------------------------------------------------------- 4. petits objets
-- prisme octogonal (regle de la fiche de repasse) : deux blocs en croix + quatre coins en WedgePart ; D = largeur entre faces, h = hauteur, C = centre du dessous
local function oct(par, name, C, yawRad, D, h, color)
	local s = D * 0.4142
	local c = (D - s) / 2
	local F = CFrame.new(C) * CFrame.Angles(0, yawRad, 0)
	box(par, name, V(D, h, s), F * CFrame.new(0, h / 2, 0), color)
	box(par, name .. "b", V(s, h - 0.012, D), F * CFrame.new(0, h / 2, 0), color)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			wedgeRA(par, name .. "c", F:PointToWorldSpace(V(sx * s / 2, h / 2, sz * s / 2)), F:PointToWorldSpace(V(sx * (s / 2 + c), h / 2, sz * s / 2)),
				F:PointToWorldSpace(V(sx * s / 2, h / 2, sz * (s / 2 + c))), h - 0.006, color)
		end
	end
end
-- tonneau : trois tranches octogonales (le ventre gonfle) et deux cerceaux de fer ; le fond de l'ancien (disque du dessus) reste
local function tonneau(par, O, h, d)
	local k, kd = h / 3.0, d / 2.2
	oct(par, "Tonneau_Pied", V(O.X, O.Y, O.Z), math.rad(10), 1.98 * kd, 0.88 * k, "925026")
	oct(par, "Tonneau", V(O.X, O.Y + 0.88 * k, O.Z), math.rad(10), 2.2 * kd, 1.28 * k, "B96930")
	oct(par, "Tonneau_Tete", V(O.X, O.Y + 2.16 * k, O.Z), math.rad(10), 2.02 * kd, 0.84 * k, "C67D3A")
	cylV(par, "Tonneau_Cerceau1", 2.5 * kd, 0.17, CFrame.new(O.X, O.Y + 0.88 * k, O.Z), "303B50")
	cylV(par, "Tonneau_Cerceau2", 2.5 * kd, 0.17, CFrame.new(O.X, O.Y + 2.16 * k, O.Z), "303B50")
end
-- caisse aux coins coupes (le bandeau sombre de l'ancien reste)
local function caisse(par, O, D, h, yawRad)
	oct(par, "Caisse", O, yawRad, D, h, "AB622F")
end
-- parasol : toit en huit secteurs triangulaires (le mat et le pommeau de l'ancien restent) ; R = rayon du toit, y0 = bord, y1 = sommet
local function parasolToit(par, O, R, y0, y1, c1, c2)
	local apex = V(O.X, y1, O.Z)
	for k = 0, 7 do
		local a0, a1 = math.rad(k * 45), math.rad((k + 1) * 45)
		triPlate(par, "Parasol_Toit" .. k, apex, V(O.X + math.cos(a0) * R, y0, O.Z + math.sin(a0) * R), V(O.X + math.cos(a1) * R, y0, O.Z + math.sin(a1) * R), 0.2, (k % 2 == 0) and c1 or c2)
	end
end
-- couvercle de coffre : dalle, plateau et deux pans coupes ; sangles qui epousent le profil (repere Bc : y = 0 au sol, dessus du corps a 1,4)
local GOLDD = "C39443"
local function coffreCouvercle(par, Bc, W, D, xs)
	local y0 = 1.4
	box(par, "Coffre_Couvercle_Dalle", V(W, 0.16, D), Bc * CFrame.new(0, y0 + 0.08, 0), "8A5A2B")
	box(par, "Coffre_Couvercle_Plateau", V(W - 0.04, 0.46, 1.2), Bc * CFrame.new(0, y0 + 0.16 + 0.23, 0), "8A5A2B")
	for _, sg in { -1, 1 } do
		wedgeRA(par, "Coffre_Couvercle_Pan", Bc:PointToWorldSpace(V(0, y0 + 0.16, sg * 0.6)), Bc:PointToWorldSpace(V(0, y0 + 0.16, sg * (D / 2 - 0.02))),
			Bc:PointToWorldSpace(V(0, y0 + 0.62, sg * 0.6)), W - 0.04, "9A6A3A")
	end
	for _, x in ipairs(xs) do
		box(par, "Coffre_Sangle", V(0.34, 0.07, 1.22), Bc * CFrame.new(x, y0 + 0.62 + 0.035, 0), GOLDD)
		for _, sg in { -1, 1 } do
			local a = Bc:PointToWorldSpace(V(x, y0 + 0.62 + 0.035, sg * 0.6))
			local b = Bc:PointToWorldSpace(V(x, y0 + 0.16 + 0.035, sg * (D / 2 - 0.02)))
			bar(par, "Coffre_Sangle", a, b, 0.32, 0.066, GOLDD)
		end
	end
end
-- etoile de mer : cinq lames triangulaires (le centre de l'ancien reste)
local function etoile(par, O, u0, color)
	for k = 0, 4 do
		local a = k * 2 * math.pi / 5
		local ca, sa = math.cos(a), math.sin(a)
		local u = V(u0.X * ca - u0.Z * sa, 0, u0.X * sa + u0.Z * ca)
		local pp = V(-u.Z, 0, u.X)
		local y = 0.07 + 0.003 * k
		local c = V(O.X, y, O.Z)
		triPlate(par, "Etoile_Bras" .. k, c + pp * 0.32, c - pp * 0.32, c + u * 1.25, 0.14, color)
	end
end
-- pignons de cabine (le toit en deux pans laissait deux triangles ouverts, devant et derriere) : repere Bk = sol de la cabine, y = 0 au sol
local function cabinePignons(par, Bk, color)
	for _, z in { -1.95, 2.075 } do
		triPlate(par, "Cabine_Pignon", Bk:PointToWorldSpace(V(-2.2, 4.9, z)), Bk:PointToWorldSpace(V(2.2, 4.9, z)), Bk:PointToWorldSpace(V(0, 6.05, z)), 0.25, color)
	end
end

-- ---------------------------------------------------------------- reperage des objets existants (par noms et par proximite, jamais par l'ordre des enfants)
local function leafFolders(root, acc)
	local has = false
	for _, c in root:GetChildren() do if c:IsA("BasePart") then has = true break end end
	if has then acc[#acc + 1] = root end
	for _, c in root:GetChildren() do
		if c:IsA("Folder") or c:IsA("Model") then leafFolders(c, acc) end
	end
end
local folders = {}
for _, r in ipairs(roots) do leafFolders(r, folders) end
local allParts = {}
for _, r in ipairs(roots) do
	for _, d in r:GetDescendants() do if d:IsA("BasePart") then allParts[#allParts + 1] = d end end
end
local function hdist(a, b) return math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2) end

local entries = {}      -- { kind, folder, old = { parts }, new = Folder, flag = texte }
local function newFolder(name) local f = Instance.new("Folder"); f.Name = name; return f end
local function destroyFolder(f) f:Destroy() end

-- true si aucune piece de `par` ne chevauche une autre piece du decor (hors `ignore`)
local function freeOfOthers(par, ignore)
	local ig = {}
	for _, p in ipairs(ignore) do ig[p] = true end
	for _, p in ipairs(childParts(par)) do
		local h = halfExt(p.CFrame, p.Size)
		local a, b = p.Position - h, p.Position + h
		for _, o in ipairs(allParts) do
			if not ig[o] and o.Transparency < 0.95 and o.CanQuery then
				local ho = halfExt(o.CFrame, o.Size)
				local oa, ob = o.Position - ho, o.Position + ho
				if a.X < ob.X - 0.05 and b.X > oa.X + 0.05 and a.Y < ob.Y - 0.05 and b.Y > oa.Y + 0.05 and a.Z < ob.Z - 0.05 and b.Z > oa.Z + 0.05 then return false end
			end
		end
	end
	return true
end

local function planAll()
	for _, e in ipairs(entries) do destroyFolder(e.new) end
	entries = {}
	local nPalms, nAnchors, nRocks, nBarrels, nChests, nStars, nCabins, nCrates, nParasols = 0, 0, 0, 0, 0, 0, 0, 0, 0
	local flags = {}
	local nShrunk = 0
	for _, folder in ipairs(folders) do
		local parts = childParts(folder)
		-- ---- palmiers
		local bases, cimes, leaf0, palmOld = {}, {}, {}, {}
		for _, c in ipairs(parts) do
			local nm = c.Name
			if nm:sub(1, 8) == "Palmier_" then
				palmOld[#palmOld + 1] = c
				if nm == "Palmier_Tronc1" then bases[#bases + 1] = c
				elseif nm == "Palmier_Cime" then cimes[#cimes + 1] = c
				elseif nm == "Palmier_Feuille0" or nm == "Palmier_FeuilleBase0" then leaf0[#leaf0 + 1] = c end
			end
		end
		if #bases > 0 and #cimes > 0 then
			local up = -bases[1].CFrame.UpVector
			local xb = V(up.X, 0, up.Z)
			if xb.Magnitude < 0.5 then xb = V(1, 0, 0) end
			xb = xb.Unit
			local zb = V(-xb.Z, 0, xb.X)
			local omn, omx = boxOfParts(palmOld)
			local nf = newFolder("Palmiers_new"); nShrunk = 0
			local usedC = {}
			local okAll = true
			for _, b in ipairs(bases) do
				local best, bestS = nil, 1e9
				for _, c in ipairs(cimes) do
					if not usedC[c] then
						local dv = V(c.Position.X - b.Position.X, 0, c.Position.Z - b.Position.Z)
						local score = math.abs(dv:Dot(zb)) * 3 + math.abs(dv:Dot(xb)) * 0.05
						if score < bestS then best, bestS = c, score end
					end
				end
				if best then
					usedC[best] = true
					local gy = math.max(0, b.Position.Y - halfExt(b.CFrame, b.Size).Y)
					local base = V(b.Position.X, gy, b.Position.Z)
					local topY = best.Position.Y - best.Size.X / 2 + 0.08
					local top = V(best.Position.X, topY, best.Position.Z)
					local psi0, bl = 0, 1e9
					for _, l in ipairs(leaf0) do
						local dd = (l.Position - best.Position).Magnitude
						if dd < bl then
							bl = dd
							psi0 = math.atan2(l.Position.X - best.Position.X, l.Position.Z - best.Position.Z)
						end
					end
					local near = {}
					for _, o in ipairs(palmOld) do if hdist(o.Position, best.Position) < 6.5 then near[#near + 1] = o end end
					local pmn, pmx = boxOfParts(near)
					local k = 1.0
					for it = 1, 10 do
						local tmp = newFolder("p")
						palmier(tmp, base, top, psi0, k)
						local nmn, nmx = boxOfParts(childParts(tmp))
						local fits = insideBox(nmn, nmx, pmn, pmx, 2.6, 4.0) and nmn.Z >= -ZMAX and nmx.Z <= ZMAX
						if fits or it == 10 then
							for _, c in ipairs(tmp:GetChildren()) do c.Parent = nf end
							tmp:Destroy()
							if not fits then okAll = false end
							if k < 0.999 then nShrunk += 1 end
							break
						end
						tmp:Destroy()
						k = k * 0.93
					end
					nPalms += 1
				end
			end
			if #palmOld > 0 then
				entries[#entries + 1] = { kind = "palmiers", prio = 0, folder = folder, old = palmOld, new = nf }
				if not okAll then flags[#flags + 1] = "palmiers de " .. folder:GetFullName() .. " : couronne reduite de moitie et encore hors de l'ancienne boite" end
				if nShrunk > 0 then flags[#flags + 1] = ("palmiers de %s : %d couronne(s) reduite(s) pour rester dans l'emprise de l'ancienne"):format(folder:GetFullName(), nShrunk) end
			else
				nf:Destroy()
			end
		end
		-- ---- ancre
		local futs, ancOld = {}, {}
		for _, c in ipairs(parts) do
			if c.Name == "Ancre_Fut" then futs[#futs + 1] = c end
			if c.Name:sub(1, 6) == "Ancre_" then ancOld[#ancOld + 1] = c end
		end
		for _, fut in ipairs(futs) do
			local mine = {}
			for _, c in ipairs(ancOld) do if hdist(c.Position, fut.Position) < 5.5 then mine[#mine + 1] = c end end
			local O = V(fut.Position.X, 0, fut.Position.Z)
			local sc, built = 1.0, nil
			for _ = 1, 6 do
				local nf = newFolder("Ancre_new")
				ancre(nf, O, math.deg(math.atan2(-fut.CFrame.RightVector.Z, fut.CFrame.RightVector.X)), 14, sc)
				if freeOfOthers(nf, mine) or sc < 0.6 then built = nf; break end
				nf:Destroy()
				sc = sc * 0.88
			end
			if built then
				entries[#entries + 1] = { kind = "ancre", prio = 2, folder = folder, old = mine, new = built }
				nAnchors += 1
				if sc < 1 then flags[#flags + 1] = ("ancre de %s : echelle %.2f pour ne rien toucher"):format(folder.Name, sc) end
			end
		end
		-- ---- rochers : chaque Rocher_1 ouvre un groupe ; les autres blocs (Rocher_2 a 6, Rocher_Mousse) vont au Rocher_1 le plus proche
		local rocksByS = {}
		for _, c in ipairs(parts) do
			if c.Name == "Rocher_1" then rocksByS[#rocksByS + 1] = { s = c.Size.Y / 2.2, parts = { c }, has6 = false, r1 = c } end
		end
		for _, c in ipairs(parts) do
			local idx = c.Name:match("^Rocher_(%d+)$")
			if (idx and idx ~= "1") or c.Name:sub(1, 14) == "Rocher_Mousse" then
				local best, bd = nil, 1e9
				for _, g in ipairs(rocksByS) do
					local dd = hdist(c.Position, g.r1.Position)
					if dd < bd then best, bd = g, dd end
				end
				if best and bd < 6.5 * best.s then
					best.parts[#best.parts + 1] = c
					if idx == "6" then best.has6 = true end
				end
			end
		end
		for _, g in ipairs(rocksByS) do
			if g.r1 then
				local old = g.parts
				local B = g.r1.CFrame * T(0, 1.1 * g.s, 0, 20):Inverse()
				local omn, omx = boxOfParts(old)
				local shrink, built = 1.0, nil
				for _ = 1, 6 do
					local nf = newFolder("Rochers_new")
					rockGroup(nf, B, g.s, g.has6, shrink)
					local nmn, nmx = boxOfParts(childParts(nf))
					if insideBox(nmn, nmx, omn, omx, 0.6, 0.6) or shrink < 0.6 then built = nf; break end
					nf:Destroy()
					shrink = shrink * 0.93
				end
				if built then
					entries[#entries + 1] = { kind = "rochers", prio = 1, folder = folder, old = old, new = built }
					nRocks += 1
					if shrink < 1 then flags[#flags + 1] = ("rochers de %s (echelle %.2f) : largeur reduite de %d %%"):format(folder.Name, g.s, math.floor((1 - shrink) * 100)) end
				end
			end
		end
		-- ---- tonneaux (corps et cerceaux ; le disque du dessus reste)
		for _, c in ipairs(parts) do
			if c.Name == "Tonneau" then
				local O = V(c.Position.X, c.Position.Y - c.Size.X / 2, c.Position.Z)
				local old = { c }
				for _, s in ipairs(parts) do
					if (s.Name == "Tonneau_Cercle1" or s.Name == "Tonneau_Cercle2") and hdist(s.Position, c.Position) < 0.4 then old[#old + 1] = s end
				end
				local nf = newFolder("Tonneau_new")
				tonneau(nf, O, c.Size.X, c.Size.Y)
				entries[#entries + 1] = { kind = "tonneaux", prio = 3, folder = folder, old = old, new = nf }
				nBarrels += 1
			end
		end
		-- ---- caisses (celles du grand mat : le bloc seulement, les sangles restent)
		for _, c in ipairs(parts) do
			if c.Name:match("^Mat_Caisse%d$") then
				local nf = newFolder("Caisse_new")
				caisse(nf, V(c.Position.X, c.Position.Y - c.Size.Y / 2, c.Position.Z), c.Size.X, c.Size.Y, math.atan2(-c.CFrame.LookVector.X, -c.CFrame.LookVector.Z))
				entries[#entries + 1] = { kind = "caisses", prio = 5, folder = folder, old = { c }, new = nf }
				nCrates += 1
			end
		end
		-- ---- parasols (le toit en trois disques devient huit secteurs ; mat et pommeau restent)
		for _, c in ipairs(parts) do
			if c.Name == "Parasol_Mat" then
				local s = c.Size.X / 7.2
				local toiles, c1, c2 = {}, nil, nil
				for _, t in ipairs(parts) do
					local idx = t.Name:match("^Parasol_Toile(%d)$")
					if idx and hdist(t.Position, c.Position) < 0.5 then
						toiles[#toiles + 1] = t
						if idx == "1" then c1 = t.Color:ToHex() elseif idx == "2" then c2 = t.Color:ToHex() end
					end
				end
				if #toiles > 0 and c1 and c2 then
					local nf = newFolder("Parasol_new")
					local gy = c.Position.Y - c.Size.X / 2
					parasolToit(nf, V(c.Position.X, gy, c.Position.Z), 5.2 * s, gy + 6.3 * s, gy + 7.75 * s, c1, c2)
					entries[#entries + 1] = { kind = "parasols", prio = 6, folder = folder, old = toiles, new = nf }
					nParasols += 1
				end
			end
		end
		-- ---- coffres (couvercle et sangles du dessus)
		for _, c in ipairs(parts) do
			if c.Name == "Coffre_Couvercle" then
				local Bc = c.CFrame * CFrame.new(0, -1.7, 0)
				local old, xs = { c }, {}
				for _, s in ipairs(parts) do
					if (s.Name == "Coffre_FerrureH1" or s.Name == "Coffre_FerrureH2") and (s.Position - c.Position).Magnitude < 3 then
						old[#old + 1] = s
						xs[#xs + 1] = Bc:PointToObjectSpace(s.Position).X
					end
				end
				if #xs == 0 then xs = { -0.9, 0.9 } end
				local nf = newFolder("Coffre_new")
				coffreCouvercle(nf, Bc, c.Size.X, c.Size.Z, xs)
				entries[#entries + 1] = { kind = "coffres", prio = 4, folder = folder, old = old, new = nf }
				nChests += 1
			end
		end
		-- ---- etoiles de mer (lames seulement, le centre reste)
		do
			for _, c in ipairs(parts) do
				if c.Name == "Etoile_Centre" then
					local arms = {}
					for _, s in ipairs(parts) do
						if s.Name:match("^Etoile_Bras%d$") and hdist(s.Position, c.Position) < 1.5 then arms[#arms + 1] = s end
					end
					if #arms > 0 then
						local u0 = V(arms[1].Position.X - c.Position.X, 0, arms[1].Position.Z - c.Position.Z)
						local bi = 1e9
						for _, s in ipairs(arms) do
							if s.Name == "Etoile_Bras0" then u0 = V(s.Position.X - c.Position.X, 0, s.Position.Z - c.Position.Z); bi = 0 end
						end
						if u0.Magnitude < 0.05 then u0 = V(0, 0, -1) end
						local nf = newFolder("Etoile_new")
						etoile(nf, c.Position, u0.Unit, arms[1].Color:ToHex())
						entries[#entries + 1] = { kind = "etoiles", prio = 7, folder = folder, old = arms, new = nf }
						nStars += 1
					end
				end
			end
		end
		-- ---- cabines (pignons ajoutes, rien ne part)
		do
			for _, c in ipairs(parts) do
				if c.Name == "Cabine_Sol" then
					local wall
					for _, s in ipairs(parts) do
						if s.Name == "Cabine_MurArriere" and (s.Position - c.Position).Magnitude < 4 then wall = s end
					end
					if wall then
						local nf = newFolder("Cabine_new")
						cabinePignons(nf, c.CFrame * CFrame.new(0, -0.15, 0), wall.Color:ToHex())
						entries[#entries + 1] = { kind = "cabines", prio = 8, folder = folder, old = {}, new = nf }
						nCabins += 1
					end
				end
			end
		end
	end
	return { palms = nPalms, anchors = nAnchors, rocks = nRocks, barrels = nBarrels, chests = nChests, crates = nCrates, parasols = nParasols, stars = nStars, cabins = nCabins, flags = flags }
end

-- ---------------------------------------------------------------- plan : rien n'est abandonne ; si le total depasse le plafond, le script s'arrete et le dit
local cap = REF_PARTS + MAX_EXTRA
local function projected()
	local removed, added = 0, 0
	for _, e in ipairs(entries) do
		removed += #e.old
		added += #e.new:GetChildren()
	end
	return before - removed + added, removed, added
end
local plan = planAll()
local proj, removed, added = projected()
note(("[MAP009 16] zone 2 AVANT : %d pieces (Decor_Plage %d, V2 %d, V3 %d) ; %d pieces avec une variante de materiau (tenons)."):format(before,
	beforeRoots.Decor_Plage or 0, beforeRoots.Decor_Plage_V2 or 0, beforeRoots.Decor_Plage_V3 or 0, studsBefore))
note(("   plan : %d palmier(s), %d ancre(s), %d groupe(s) de rochers, %d tonneau(x), %d coffre(s), %d caisse(s), %d parasol(s), %d etoile(s), %d pignon(s) de cabine reperes ; %d pieces retirees, %d pieces posees ; total prevu %d (plafond %d = %d + %d)."):format(
	plan.palms, plan.anchors, plan.rocks, plan.barrels, plan.chests, plan.crates, plan.parasols, plan.stars, plan.cabins, removed, added, proj, cap, REF_PARTS, MAX_EXTRA))
for _, f in ipairs(plan.flags) do note("   ECART : " .. f) end
if proj > cap and not ALLOW_OVER then
	for _, e in ipairs(entries) do destroyFolder(e.new) end
	note(("[MAP009 16] ARRET : %d pieces prevues, plafond %d (%d de plus que %d) : depassement de %d. Rien n'a ete touche. Decision du Chef : monter MAX_EXTRA ou mettre ALLOW_OVER = true."):format(proj, cap, MAX_EXTRA, REF_PARTS, proj - cap))
	return fin()
end

-- ---------------------------------------------------------------- controles sur les pieces neuves (avant d'ecrire)
local newParts = {}
for _, e in ipairs(entries) do for _, p in ipairs(e.new:GetChildren()) do newParts[#newParts + 1] = p end end
local below, lane, collide, shadow, tri = 0, 0, 0, 0, 0
for _, p in ipairs(newParts) do
	local h = halfExt(p.CFrame, p.Size)
	if lowY(p) < -0.02 then below += 1; if below <= 6 then note(("   sous le sol : %s (%s) bas a %.3f"):format(p.Name, p.ClassName, lowY(p))) end end
	if math.abs(p.Position.Z) - h.Z < LANE_Z then lane += 1 end
	if p.CanCollide then collide += 1 end
	if p.CastShadow then shadow += 1 end
	if p:IsA("WedgePart") then tri += 8 elseif p.Shape == Enum.PartType.Ball then tri += 128 elseif p.Shape == Enum.PartType.Cylinder then tri += 64 else tri += 12 end
end
-- z-fighting : deux blocs dont une face est dans le meme plan (a 2 mm), tournee du meme cote, avec un recouvrement reel (plus de 1 cm dans les deux sens).
-- Seuls les blocs (Part rectangulaires) sont testes : les WedgeParts d'un meme triangle partagent des faces sans se recouvrir.
local ZNOTE = {}
local function axesOf(cf) return { cf.RightVector, cf.UpVector, cf.LookVector } end
local function zfight(parts)
	local n = 0
	for i = 1, #parts do
		local a = parts[i]
		if a.ClassName == "Part" and a.Shape == Enum.PartType.Block then
			local ha = halfExt(a.CFrame, a.Size)
			local axa, sa = axesOf(a.CFrame), { a.Size.X, a.Size.Y, a.Size.Z }
			for j = i + 1, #parts do
				local b = parts[j]
				if b.ClassName == "Part" and b.Shape == Enum.PartType.Block then
					local hb = halfExt(b.CFrame, b.Size)
					local d = b.Position - a.Position
					if math.abs(d.X) < ha.X + hb.X and math.abs(d.Y) < ha.Y + hb.Y and math.abs(d.Z) < ha.Z + hb.Z then
						local axb, sb = axesOf(b.CFrame), { b.Size.X, b.Size.Y, b.Size.Z }
						local hit = false
						for ia = 1, 3 do
							for ib = 1, 3 do
								local dot = axa[ia]:Dot(axb[ib])
								if math.abs(dot) > 0.9999 then
									for _, sga in { -1, 1 } do
										local pa = a.Position:Dot(axa[ia]) + sga * sa[ia] / 2
										local sgb = sga * (dot > 0 and 1 or -1)
										local pb = b.Position:Dot(axa[ia]) + sgb * (sb[ib] / 2) * (dot > 0 and 1 or -1)
										if math.abs(pa - pb) < 0.002 and a.Position.Y + sga * axa[ia].Y * sa[ia] / 2 > 0.02 then
											local over = true
											for ka = 1, 3 do
												if ka ~= ia then
													local rb = 0
													for kb = 1, 3 do rb += math.abs(axb[kb]:Dot(axa[ka])) * sb[kb] / 2 end
													local c = d:Dot(axa[ka])
													if math.min(sa[ka] / 2, c + rb) - math.max(-sa[ka] / 2, c - rb) < 0.01 then over = false end
												end
											end
											if over then hit = true end
										end
									end
								end
							end
						end
						if hit then n += 1; if n <= 4 then ZNOTE[#ZNOTE + 1] = a.Name .. " / " .. b.Name end end
					end
				end
			end
		end
	end
	return n
end
local zf = 0
for _, e in ipairs(entries) do
	local ps = childParts(e.new)
	if #ps <= 140 then zf += zfight(ps) end
end
if #ZNOTE > 0 then note("   exemples de faces coplanaires : " .. table.concat(ZNOTE, " ; ")) end
note(("   controles avant ecriture : %d piece(s) neuve(s) sous le sol, %d dans la voie libre |z| < %d, %d avec collision, %d avec ombre, %d couple(s) de blocs a faces coplanaires recouvrantes dans un meme objet ; environ %d triangles neufs."):format(
	below, lane, LANE_Z, collide, shadow, zf, tri))
if below > 0 or lane > 0 or collide > 0 then
	for _, e in ipairs(entries) do destroyFolder(e.new) end
	note("[MAP009 16] ARRET : un controle est rouge, rien n'a ete ecrit.")
	return fin()
end
if DRY_RUN then
	for _, e in ipairs(entries) do destroyFolder(e.new) end
	note("[MAP009 16] DRY_RUN : rien n'a ete ecrit.")
	return fin()
end

-- ---------------------------------------------------------------- ecriture : sauvegarde, remplacements, tenons
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("map009_16 debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname, kk = BACKUP, 1
while mb:FindFirstChild(bname) do kk += 1; bname = BACKUP .. "_" .. kk end
local bk = Instance.new("Folder")
bk.Name = bname
for _, r in ipairs(roots) do r:Clone().Parent = bk end
bk.Parent = mb
local bkParts = 0
for _, d in bk:GetDescendants() do if d:IsA("BasePart") then bkParts += 1 end end
if bkParts ~= countParts(roots[1]) + (roots[2] and countParts(roots[2]) or 0) + (roots[3] and countParts(roots[3]) or 0) then
	bk:Destroy()
	for _, e in ipairs(entries) do destroyFolder(e.new) end
	note("[MAP009 16] ARRET : la sauvegarde ne correspond pas aux dossiers, rien n'a ete modifie.")
	return fin()
end
note(("   sauvegarde : ServerStorage/MapBackups/%s (%d pieces, egale aux trois dossiers)."):format(bname, bkParts))

local counts = {}
for _, e in ipairs(entries) do
	for _, p in ipairs(e.old) do p:Destroy() end
	for _, p in ipairs(e.new:GetChildren()) do p.Parent = e.folder end
	e.new:Destroy()
	counts[e.kind] = (counts[e.kind] or 0) + 1
end
local stripped = 0
for _, r in ipairs(roots) do
	for _, d in r:GetDescendants() do
		if d:IsA("BasePart") and d.MaterialVariant ~= "" then
			d.MaterialVariant = ""
			if d.Material == Enum.Material.Plastic then d.Material = Enum.Material.SmoothPlastic end
			stripped += 1
		end
	end
end
pilote:SetAttribute(ATTR, true)
CS:SetWaypoint("map009_16 fin")

-- ---------------------------------------------------------------- compte rendu
local after = countParts(pilote)
local afterRoots = {}
for _, r in ipairs(roots) do afterRoots[r.Name] = countParts(r) end
local nScript, nHl, stillVar = 0, 0, 0
for _, d in pilote:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
end
for _, r in ipairs(roots) do for _, d in r:GetDescendants() do if d:IsA("BasePart") and d.MaterialVariant ~= "" then stillVar += 1 end end end
note(("[MAP009 16] zone 2 APRES : %d pieces (avant %d ; %+d, soit %+.1f %% ; plafond %d) ; Decor_Plage %d -> %d, V2 %d -> %d, V3 %d -> %d."):format(
	after, before, after - before, (after - before) / before * 100, cap, beforeRoots.Decor_Plage or 0, afterRoots.Decor_Plage or 0,
	beforeRoots.Decor_Plage_V2 or 0, afterRoots.Decor_Plage_V2 or 0, beforeRoots.Decor_Plage_V3 or 0, afterRoots.Decor_Plage_V3 or 0))
note(("   remplaces : palmiers (dossiers) %d, ancre %d, rochers (groupes) %d, tonneaux %d, coffres %d, etoiles %d, pignons de cabine %d, caisses %d, parasols %d ; tenons retires sur %d pieces ; %d piece(s) du decor avec variante restante."):format(
	counts.palmiers or 0, counts.ancre or 0, counts.rochers or 0, counts.tonneaux or 0, counts.coffres or 0, counts.etoiles or 0, counts.cabines or 0, counts.caisses or 0, counts.parasols or 0, stripped, stillVar))
note(("   controles : %d Script, %d Highlight dans le pilote ; attribut %s posé."):format(nScript, nHl, ATTR))
note("   a capturer : 05 et 06 (rue depuis chaque bout, cadrages v5), 16 (palmiers, tour, coffre, tonneaux), 17 (ligne de bouees, ancre, tonneaux), 30 (rochers) ; puis relancer map009_00_controles.luau.")
return fin()

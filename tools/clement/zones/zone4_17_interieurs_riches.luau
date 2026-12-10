--!nocheck
-- MAP-027 (suite) : INTERIEURS RICHES des 2 magasins de la zone 4 Prehistoire (MAMMOTH MART au nord, REX & CO. au sud), dans le pilote Workspace/_PROTO_ZONE4_PREHISTOIRE (map-zones, 10/12).
-- Retour du Chef sur zone4_16 : « pas au niveau du navire de la zone 2 » : vu de la rue, 10 presentoirs petits, bas, alignes au ras de la vitre, une salle vide derriere ; vu de l'interieur, une grande boite brune nue.
-- Ce script REMPLACE le dossier Interieur_Z4 de zone4_16 par un dossier Interieur_Z4 plus riche (l'ancien est RANGE dans la sauvegarde, jamais detruit ; Version = 17 sur le nouveau).
--
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton, APRES zone4_16 (et avant map024_porter_zone4).
-- DRY_RUN = true par defaut : tout est construit dans un dossier temporaire du Workspace, tous les controles tournent, puis le dossier est detruit ; rien d'autre n'est ecrit.
-- Garde DEV par PlaceId. MODE = "RESTAURER" remet l'Interieur_Z4 de zone4_16 et les ShelfSlot_06..10 de zone4_16, et retire le dossier riche.
--
-- CE QUE FAIT LE SCRIPT (MODE = "POSER") :
--   1. SAUVEGARDE : ServerStorage/MapBackups/<date>_zone4_17_interieurs_riches (suffixe _2, _3 a la relance) : l'Interieur_Z4 de zone4_16 y est range (OrigParent), les positions actuelles des 10 ShelfSlot y sont notees
--      (attributs du dossier). Un dossier Interieur_Z4 de Version 17 (relance) est detruit : c'est le seul dossier que ce script detruit.
--   2. PRESENTOIRS (un par ShelfSlot, Parts seulement, 0 MeshPart) : un peu plus gros (jusqu'a 7,4 x 5,4 au 1er rang), plus varies (dessus rehausses d'un socle a deux marches pour le 2e rang), avec un dossier
--      d'arriere-plans dans le dos de la caisse. Le 1er rang reste a 2,2 au-dessus du sol (dessus des presentoirs = ShelfSlot). 2E RANG : 4,0 au lieu de 3,05 (etage, 8 au plus : L-671) pour qu'on voie ces caisses
--      par-dessus le 1er rang depuis la rue. Seule la POSITION de ShelfSlot_06..10 change (y), OrigCFrame de zone4_16 est garde (attribut deja la).
--   3. MURS : panneaux de teintes variees (ocre, brun, sable) et strates, en Parts de 0,2 a 0,4 collees aux faces interieures (coque et Collision_Coque jamais touchees) ; sur ce fond, des FRESQUES (cadre de bois,
--      panneau, figures plates a facettes : mains, mammouths, chasseurs, bisons, dinosaures, squelette, SANS lettres).
--   4. DECOR (contre les murs, dans les coins et au plafond ; centre et allees de 5 studs jamais pris) : Mammoth Mart = portiques de grandes defenses, peaux tendues sur cadres, banderoles de peaux, foyer de pierres eteint,
--      crane de mammouth, lances posees, jarres, paniers, rochers ; Rex & Co. = cotes en arches sous le plafond, crane de T-Rex, colonnes de vertebres, fosses et tamis de fouille, caisses, nids d'oeufs, cairns.
--      Les deux magasins sont differents. Poutres de plafond. Aucune lumiere (foyer et torches ETEINTS).
--   5. Mammouth : la coque bouchee de zone4_16 (10 dalles opaques) est reprise telle quelle dans le nouveau dossier.
--   6. CONTROLES : 0 Script / 0 Highlight / 0 lumiere ajoutee ; triangles (budget 15 000 dedans) ; salle 112,5 x 157,5 ; >= 300 rayons de la rue vers chaque ShelfSlot, 0 arrete ; allees de 5 studs ; contrat inchange
--      (seuls ShelfSlot_06..10 changent) ; fuite : rayons de l'interieur VERS LES MURS ET LE PLAFOND seulement, sol dans les cibles ; rien a moins de 5,5 derriere la facade (coque exclue) ; zone4_07 lignes 5 et 6.
-- Jamais touches : Window, WindowFractured, Shutter, Door, Bounds, SignPart, InfoPoint, ReqSignPoint, GuardSpawn, Floor, Collision_Coque, Maillages (ENV_Z4_*), coque, FX_Torche*, lanternes, ShelfSlot_01..05.
-- Aucun Script, aucun Highlight, aucune lumiere, aucun tag, aucun attribut de jeu (seulement OrigParent / Version / Etape / Restaure).
local MODE = "POSER"            -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DATE = "2026-12-10"
local STEP = "zone4_17"
local NOM_SAUVEGARDE = "zone4_17_interieurs_riches"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local MAGASINS = { { nom = "GAB_Magasin_Nord", label = "MAMMOTH MART (Nord)", style = "N" }, { nom = "GAB_Magasin_Sud", label = "REX & CO. (Sud)", style = "S" } }
local FACADE_Z = 120                 -- plan de la facade : z = signe * (120 + profondeur d)
local DEMI = 56.25                   -- demi-largeur de la salle
local D_MIN, D_MAX = 1.5, 159.0      -- profondeur de la salle : 157,5
local ROW1_U = { -30, -15, 0, 15, 30 }              -- ShelfSlot_01..05 (non touches)
local ROW1_D = 9
local ROW2_U = { -22.5, -7.5, 7.5, 22.5, 37.5 }     -- ShelfSlot_06..10 (x et z comme zone4_16 ; seul y change)
local ROW2_D = 22
local MAX_HAUT = 8.0                 -- un colis est a 8 studs au plus au-dessus du sol (L-671)
local ROW1_H = 2.2                   -- dessus du 1er rang au-dessus du sol (regle du navire de la zone 2)
local ROW2_H = 4.0                   -- dessus du 2e rang : etage (3,05 dans le navire, 4,0 ici pour la vue depuis la rue)
local ROW1_YMAX = 4.8               -- rien du 1er rang plus haut que ca (les rayons vers le 2e rang passent a 5,0 et plus)
local TRI_BLOC, TRI_CYL, TRI_BOULE = 12, 100, 250
local TRI_MAILLAGE_SALLE = { N = 54, S = 79 }   -- ENV_Z4_<...>_CoqueInterieur (MAP-016) : seul maillage a l'interieur
local BUDGET_TRI = 15000

-- ===================================================================================================================================================================
-- GEOMETRIE PURE (aucune API Roblox : peut etre lancee avec luau.exe pour mesurer)
-- Chaque piece : { n, g, shape = "Block"|"Cylinder"|"Ball", c = {u, y, d}, s = {sx, sy, sz}, r = matrice 3x3 (9 nombres, a plat), col = "#RRGGBB", mat, coll }
-- Repere local d'un magasin : u = x - XC (vers l'est, la porte est a +49), y = hauteur au-dessus de la rue, d = profondeur depuis le plan de la facade ; le Sud est le Nord miroite en z.
-- <<GEO
local F0 = 0.45          -- dessus du sol de la salle
local WP = DEMI - 0.22   -- plan des murs de cote (face interieure, un peu enfoncee dans la coque)
local DB = D_MAX - 0.22  -- plan du mur du fond
local function rad(d) return d * math.pi / 180 end
local function mmul(a, b)
	local r = table.create(9, 0)
	for i = 0, 2 do
		for j = 0, 2 do
			local s = 0
			for k = 0, 2 do s += a[i * 3 + k + 1] * b[k * 3 + j + 1] end
			r[i * 3 + j + 1] = s
		end
	end
	return r
end
local function mrx(d) local c, s = math.cos(rad(d)), math.sin(rad(d)); return { 1, 0, 0, 0, c, -s, 0, s, c } end
local function mry(d) local c, s = math.cos(rad(d)), math.sin(rad(d)); return { c, 0, s, 0, 1, 0, -s, 0, c } end
local function mrz(d) local c, s = math.cos(rad(d)), math.sin(rad(d)); return { c, -s, 0, s, c, 0, 0, 0, 1 } end
local function eul(x, y, z) return mmul(mrx(x or 0), mmul(mry(y or 0), mrz(z or 0))) end
local function vsub(a, b) return { a[1] - b[1], a[2] - b[2], a[3] - b[3] } end
local function vlen(a) return math.sqrt(a[1] * a[1] + a[2] * a[2] + a[3] * a[3]) end
local function vnorm(a) local l = vlen(a); return { a[1] / l, a[2] / l, a[3] / l } end
local function vcross(a, b) return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] } end

local function newBuilder(emit, stem)
	local n = 0
	local b = {}
	local function add(shape, cu, cy, cd, sx, sy, sz, r, col, mat, coll)
		n += 1
		emit({ n = ("%s_%02d"):format(stem, n), g = stem, shape = shape, c = { cu, cy, cd }, s = { sx, sy, sz }, r = r, col = col, mat = mat, coll = coll or false })
	end
	-- bloc : taille (sx, sy, sz), centre (cu, cy, cd), rotations en degres (yaw = autour de y)
	function b.blk(sx, sy, sz, cu, cy, cd, col, mat, yaw, rxd, rzd, coll)
		add("Block", cu, cy, cd, sx, sy, sz, eul(rxd, yaw, rzd), col, mat, coll)
	end
	-- facettes : « cylindre » a 6 pans = trois blocs plats (dia x 0,577 dia) tournes de 60 degres autour de l'axe ("y" debout, "u" vers l'est, "d" en profondeur) ; dia = largeur entre deux pans
	function b.fac(axis, len, dia, cu, cy, cd, col, mat, coll, yaw)
		yaw = yaw or 0
		local w = dia * 0.5774
		for i = 0, 2 do
			local a = yaw + 60 * i
			local cc = (i == 0) and coll or false
			if axis == "y" then add("Block", cu, cy, cd, dia, len, w, eul(0, a, 0), col, mat, cc)
			elseif axis == "u" then add("Block", cu, cy, cd, len, dia, w, eul(a, 0, 0), col, mat, cc)
			else add("Block", cu, cy, cd, dia, w, len, eul(0, 0, a), col, mat, cc) end
		end
	end
	function b.ball(dx, dy, dz, cu, cy, cd, col, mat) add("Ball", cu, cy, cd, dx, dy, dz, eul(0, 0, 0), col, mat, false) end
	-- poutre entre deux points {u, y, d}, section carree t
	function b.beam(p1, p2, t, col, mat, ext)
		local dir = vsub(p2, p1)
		local len = vlen(dir) + (ext or 0.3)
		local z = vnorm(dir)
		local ref = (math.abs(z[2]) > 0.98) and { 1, 0, 0 } or { 0, 1, 0 }
		local x = vnorm(vcross(ref, z))
		local y = vcross(z, x)
		local r = { x[1], y[1], z[1], x[2], y[2], z[2], x[3], y[3], z[3] }
		add("Block", (p1[1] + p2[1]) / 2, (p1[2] + p2[2]) / 2, (p1[3] + p2[3]) / 2, t, t, len, r, col, mat, false)
	end
	-- plaque collee a un mur : wall = -1 (ouest), 1 (est), 0 (fond) ; e = distance de la face ARRIERE au plan du mur ; a = position le long du mur (d sur les flancs, u au fond) ; sa = largeur le long du mur ;
	-- st = epaisseur ; ang = inclinaison dans le plan du mur (vers +a)
	function b.wall(wall, e, a, y, sa, sy, st, col, mat, ang)
		ang = ang or 0
		if wall == 0 then add("Block", a, y, DB - e - st / 2, sa, sy, st, eul(0, 0, -ang), col, mat, false)
		else add("Block", wall * (WP - e - st / 2), y, a, st, sy, sa, eul(ang, 0, 0), col, mat, false) end
	end
	function b.count() return n end
	return b
end

-- palettes (gris chauds seulement : R > G > B)
local PAL = {
	N = {
		roche = "#8C7B66", rocheC = "#A8957A", rocheD = "#B9A685", rocheF = "#6E5E4C",
		bois = "#8A5A2B", boisC = "#A8763C", boisF = "#5C3E28", os = "#EBDCB4", osC = "#FDEFC8", osF = "#CDB88E",
		peau = "#B55420", peauC = "#D8742A", cuir = "#9A5527", corde = "#B79B6A", argile = "#B8703C", argileF = "#8C5028",
		sable = "#D9B88A", sableF = "#BF9A6A", ocre = "#C98B4A", ocreF = "#A8672F", noir = "#3B2A1A", cendre = "#4A4038",
		mur = { "#B98A55", "#9C6A3E", "#C9A56E", "#8C5E38" }, fond = "#D4AD78", trait = "#4A2E1A", trait2 = "#9C3B1E", trait3 = "#2B1B14",
	},
	S = {
		roche = "#9A8A70", rocheC = "#B5A486", rocheD = "#C8B792", rocheF = "#76664F",
		bois = "#8A5A2B", boisC = "#A8763C", boisF = "#5C3E28", os = "#F2E6C4", osC = "#FFF3D6", osF = "#D6C49A",
		peau = "#A8672F", peauC = "#C98B4A", cuir = "#8A5A2B", corde = "#B79B6A", argile = "#B8703C", argileF = "#8C5028",
		sable = "#DCC08F", sableF = "#C4A574", ocre = "#C98B4A", ocreF = "#A8672F", noir = "#3B2A1A", cendre = "#4A4038",
		mur = { "#C4A574", "#A9835A", "#D2B98C", "#8E7455" }, fond = "#DDC595", trait = "#5A3A22", trait2 = "#A8481E", trait3 = "#2B1B14",
	},
}

-- ---- presentoirs : (b, T, P, v, Fb) ; T = dessus (= hauteur du ShelfSlot), Fb = dessus du support de depart (sol, ou 2e marche pour le 2e rang), v = 1 ou 2 (variante).
-- Origine locale = le ShelfSlot. Au 1er rang rien ne depasse ROW1_YMAX ; le decor haut est derriere la caisse (d >= +1,9) et seulement au 2e rang.
local K = {}
local function dalle(b, T, w, dp, col, mat, yaw, th)
	th = th or 0.45
	b.blk(w, th, dp, 0, T - th / 2, 0, col, mat, yaw or 0)
end

-- pierre plate sur trois rochers, rochers et un fragment de defense
function K.rocher(b, T, P, v, Fb)
	local h = T - Fb
	local s = (v == 2) and -1 or 1
	local h1, h2 = 0.40 * h, 0.30 * h
	local h3 = h - h1 - h2 - 0.45
	b.blk(6.8, h1, 4.8, 0, Fb + h1 / 2, 0, P.roche, "Slate", 6 * s, 0, 0, true)
	b.blk(6.0, h2, 4.2, 0.2 * s, Fb + h1 + h2 / 2, 0.1, P.rocheC, "Slate", -12 * s)
	b.blk(5.2, h3, 3.8, -0.2 * s, Fb + h1 + h2 + h3 / 2, -0.1, P.roche, "Slate", 17 * s)
	dalle(b, T, 7.3, 4.9, P.rocheD, "Sandstone", 4 * s)
	b.blk(1.4, 0.9, 1.1, 3.2 * s, Fb + 0.45, -2.2, P.rocheF, "Slate", 33)
	b.blk(1.0, 0.7, 0.9, -3.2 * s, Fb + 0.35, 2.0, P.roche, "Slate", -21)
	b.beam({ -2.6 * s, T, 2.0 }, { -2.2 * s, T + 1.7, 2.1 }, 0.5, P.osC, "SmoothPlastic", 0.2)
end

-- rondins debout lies, plateau de planches, cordes
function K.rondins(b, T, P, v, Fb)
	local h = T - Fb
	local L = h - 0.5
	local cols = (v == 2) and { P.boisC, P.bois } or { P.bois, P.boisC }
	local pos = { { -2.7, -1.5 }, { 0, -1.7 }, { 2.7, -1.5 }, { -2.0, 1.3 }, { 0.2, 1.7 }, { 2.2, 1.3 } }
	for i, p in pos do
		local l = L - 0.12 * (i % 3)
		b.fac("y", l, 1.7, p[1], Fb + l / 2, p[2], cols[(i % 2) + 1], "Wood", i == 2 or i == 5)
	end
	b.blk(7.2, 0.35, 0.35, 0, Fb + 0.3 * h, -2.45, P.corde, "Fabric", 1)
	b.blk(7.2, 0.35, 0.35, 0, Fb + 0.65 * h, -2.45, P.corde, "Fabric", -1)
	dalle(b, T, 7.3, 5.1, P.boisC, "WoodPlanks", 3)
end

-- peau tendue sur cadre de bois, deux montants hauts derriere avec une peau roulee
function K.peau(b, T, P, v, Fb)
	local h = T - Fb
	local hp = 0.3
	for _, u in { -3.2, 3.2 } do
		for _, d in { -2.0, 2.0 } do b.blk(0.9, h - hp - 0.45, 0.9, u, Fb + (h - hp - 0.45) / 2, d, P.bois, "Wood", 3, 0, 0, true) end
	end
	b.blk(6.9, 0.5, 0.55, 0, T - hp - 0.25, -2.0, P.boisF, "Wood", 2)
	b.blk(6.9, 0.5, 0.55, 0, T - hp - 0.25, 2.0, P.boisF, "Wood", -2)
	b.blk(0.55, 0.5, 4.3, -3.2, T - hp - 0.25, 0, P.boisF, "Wood", 0)
	b.blk(0.55, 0.5, 4.3, 3.2, T - hp - 0.25, 0, P.boisF, "Wood", 0)
	b.blk(7.1, hp, 4.9, 0, T - hp / 2, 0, (v == 2) and P.peauC or P.peau, "Fabric", 2)
	for _, u in { -3.4, 3.4 } do for _, d in { -2.2, 2.2 } do b.blk(0.5, 0.4, 0.5, u, T + 0.05, d, P.corde, "Fabric", 20) end end
	b.blk(0.5, 1.5, 0.5, -3.0, T + 0.75, 2.3, P.boisF, "Wood", 0)
	b.blk(0.5, 1.5, 0.5, 3.0, T + 0.75, 2.3, P.boisF, "Wood", 0)
	b.fac("u", 5.4, 0.8, 0, T + 1.3, 2.3, P.cuir, "Fabric", false)
end

-- treteau d'os : deux X d'os croises, os en travers, planches, deux femurs couches devant
function K.treteau(b, T, P, v, Fb)
	local top = T - 0.5
	b.blk(6.4, 1.0, 1.1, 0, top - 0.5, 0, P.os, "SmoothPlastic", 1)
	for _, u in { -3.0, 3.0 } do b.blk(1.4, 1.5, 1.4, u, top - 0.5, 0, P.osC, "SmoothPlastic", 30) end
	dalle(b, T, 7.2, 4.8, P.boisC, "WoodPlanks", 2, 0.5)
	for _, e in { -2.1, 2.1 } do
		b.beam({ e - 1.3, Fb + 0.7, 0 }, { e + 1.3, top - 0.8, 0 }, 1.0, P.os, "SmoothPlastic", 0.2)
		b.beam({ e + 1.3, Fb + 0.7, 0 }, { e - 1.3, top - 0.8, 0 }, 1.0, P.osF, "SmoothPlastic", 0.2)
		b.blk(1.3, 0.4, 1.3, e, (Fb + top) / 2 - 0.2, 0, P.corde, "Fabric", 45)
	end
	b.beam({ -3.0, Fb + 0.6, -2.2 }, { 3.0, Fb + 0.6, -2.4 }, 0.8, P.osC, "SmoothPlastic", 0.5)
	b.blk(1.2, 1.1, 1.2, 3.5, Fb + 0.55, -2.2, P.osF, "SmoothPlastic", 40)
end

-- tour de jarres d'argile (facettes), deux petites jarres au pied
function K.jarres(b, T, P, v, Fb)
	local h = T - Fb
	local hh = h - 0.5
	local hs = { 0.20 * hh, 0.32 * hh, 0.26 * hh, 0.22 * hh }
	local ds = { 4.4, 5.0, 4.6, 3.6 }
	local cols = (v == 2) and { P.argileF, P.argile, P.argileF, P.argile } or { P.argile, P.argileF, P.argile, P.argileF }
	local y = Fb
	for i = 1, 4 do
		b.fac("y", hs[i], ds[i], 0, y + hs[i] / 2, 0, cols[i], "SmoothPlastic", i == 2, 10 * i)
		y += hs[i]
	end
	b.fac("y", 0.3, 5.0, 0, Fb + hs[1] + 0.9, 0, P.ocreF, "SmoothPlastic")
	dalle(b, T, 5.8, 4.8, P.sableF, "SmoothPlastic", 0, 0.5)
	for _, u in { -3.1, 3.1 } do
		b.fac("y", 1.5, 1.4, u, Fb + 0.75, -2.0, P.argileF, "SmoothPlastic", false, 20)
		b.fac("y", 0.4, 0.9, u, Fb + 1.7, -2.0, P.argile, "SmoothPlastic")
	end
end

-- trepied de bois, plateau dessus, trois perches et une peau a secher derriere (2e rang)
function K.trepied(b, T, P, v, Fb)
	local top = T - 0.5
	local s = (v == 2) and -1 or 1
	local base = { { 0, -2.0 }, { -2.3 * s, 1.2 }, { 2.3 * s, 1.2 } }
	local tp = { { 0, -0.5 }, { -0.7 * s, 0.5 }, { 0.7 * s, 0.5 } }
	for i = 1, 3 do
		b.beam({ base[i][1], Fb + 0.5, base[i][2] }, { tp[i][1], top - 0.1, tp[i][2] }, 0.9, (i == 1) and P.bois or P.boisC, "Wood", 0.2)
		b.blk(1.5, 0.9, 1.5, base[i][1], Fb + 0.45, base[i][2], P.rocheC, "Slate", 20 + 25 * i)
	end
	b.blk(1.9, 0.4, 1.9, 0, top - 1.0, 0.1, P.corde, "Fabric", 45)
	dalle(b, T, 6.2, 4.8, P.boisC, "WoodPlanks", 6 * s, 0.5)
	b.beam({ -3.0, T, 2.35 }, { -3.0, T + 4.6, 2.35 }, 0.5, P.boisF, "Wood", 0.1)
	b.beam({ 3.0, T, 2.35 }, { 3.0, T + 4.6, 2.35 }, 0.5, P.boisF, "Wood", 0.1)
	b.blk(6.6, 0.4, 0.4, 0, T + 4.45, 2.35, P.boisF, "Wood", 0)
	b.blk(5.2, 3.4, 0.3, 0, T + 2.7, 2.35, (v == 2) and P.peauC or P.peau, "Fabric", 0, 0, 1.5)
end

-- defenses couchees qui portent une dalle d'os ; une lyre de deux grandes defenses derriere (2e rang)
function K.defenses(b, T, P, v, Fb)
	local top = T - 0.5
	local us = { -3.5, -1.75, 0, 1.75, 3.5 }
	local ys = { top - 0.5, top - 0.85, top - 1.05, top - 0.85, top - 0.5 }
	for _, d in { -1.2, 1.2 } do
		for i = 1, 4 do b.beam({ us[i], ys[i], d }, { us[i + 1], ys[i + 1], d }, 1.0, (d < 0) and P.osC or P.os, "SmoothPlastic", 0.25) end
	end
	b.blk(1.5, 0.6, 3.2, 0, Fb + 0.3, 0, P.rocheC, "Slate", 8, 0, 0, true)
	dalle(b, T, 7.0, 4.4, P.osC, "SmoothPlastic", 2, 0.5)
	for _, sg in { -1, 1 } do
		local pts = { { 3.6 * sg, T, 2.4 }, { 3.9 * sg, T + 1.8, 2.4 }, { 3.3 * sg, T + 3.6, 2.4 }, { 2.2 * sg, T + 5.2, 2.4 }, { 1.0 * sg, T + 6.1, 2.4 } }
		for i = 1, 4 do b.beam(pts[i], pts[i + 1], 1.0 - 0.15 * i, P.osC, "SmoothPlastic", 0.2) end
	end
end

-- totem d'os : pilier de pierre et de cranes empiles, dalle (2e rang)
function K.totem(b, T, P, v, Fb)
	local h = T - Fb
	b.blk(6.0, 0.6, 4.4, 0, Fb + 0.3, 0, P.rocheF, "Slate", 5, 0, 0, true)
	b.blk(4.6, h - 1.05, 3.4, 0, Fb + 0.6 + (h - 1.05) / 2, 0, P.rocheC, "Slate", -8)
	dalle(b, T, 6.8, 4.8, P.rocheD, "Sandstone", 3, 0.45)
	for i, u in { -2.8, 0, 2.8 } do
		b.blk(1.5, 1.2, 1.3, u, T + 0.55, 2.0, P.os, "SmoothPlastic", 10 * i)
		b.blk(1.0, 0.5, 0.9, u, T + 0.75, 2.6, P.noir, "Slate", 0)
	end
	b.beam({ 0, T, 2.2 }, { 0, T + 5.5, 2.2 }, 0.7, P.os, "SmoothPlastic", 0.2)
	b.blk(2.6, 1.9, 1.6, 0, T + 5.9, 2.2, P.osC, "SmoothPlastic", 0)
	b.beam({ -1.1, T + 5.6, 2.9 }, { -2.8, T + 4.4, 3.0 }, 0.4, P.osC, "SmoothPlastic", 0.1)
	b.beam({ 1.1, T + 5.6, 2.9 }, { 2.8, T + 4.4, 3.0 }, 0.4, P.osC, "SmoothPlastic", 0.1)
end

-- dolmen : deux montants de pierre et une dalle (la caisse est dessus)
function K.dolmen(b, T, P, v, Fb)
	local h = T - Fb
	b.blk(1.7, h - 0.65, 4.0, -2.6, Fb + (h - 0.65) / 2, 0, P.roche, "Slate", 4, 0, 0, true)
	b.blk(1.7, h - 0.65, 4.0, 2.6, Fb + (h - 0.65) / 2, 0, P.rocheC, "Slate", -5, 0, 0, true)
	b.blk(3.4, h - 1.3, 3.0, 0, Fb + 0.5 + (h - 1.3) / 2, 0.2, P.rocheF, "Slate", 8)
	dalle(b, T, 7.4, 5.2, P.rocheD, "Sandstone", 3, 0.65)
	b.blk(1.2, 0.8, 1.0, -3.4, Fb + 0.4, -2.6, P.rocheC, "Slate", 25)
	b.blk(1.1, 0.7, 0.9, 3.4, Fb + 0.35, 2.7, P.roche, "Slate", -18)
	b.beam({ -2.0, T + 0.1, 2.3 }, { 2.4, T + 1.5, 2.3 }, 0.5, P.osC, "SmoothPlastic", 0.3)
	b.blk(0.8, 1.4, 0.8, 3.0, T + 0.7, 2.3, P.argile, "SmoothPlastic", 0)
end

-- cairn en gradins (4 marches de pierres), os plantes au sommet (2e rang)
function K.cairn(b, T, P, v, Fb)
	local h = T - Fb
	local n = 4
	local lh = (h - 0.4) / n
	local ws = { 7.4, 6.4, 5.4, 4.8 }
	local ds = { 5.3, 4.7, 4.2, 4.0 }
	local cols = { P.rocheF, P.roche, P.rocheC, P.roche }
	local yw = { 5, -9, 14, -6 }
	for i = 1, n do b.blk(ws[i], lh, ds[i], 0.15 * ((i % 2 == 0) and 1 or -1), Fb + lh * (i - 0.5), 0, cols[i], "Slate", yw[i], 0, 0, i == 1) end
	dalle(b, T, 5.6, 4.4, P.rocheD, "Sandstone", 2, 0.4)
	b.beam({ -2.0, T, 1.8 }, { -1.6, T + 4.0, 2.0 }, 0.55, P.os, "SmoothPlastic", 0.2)
	b.beam({ 2.0, T, 1.9 }, { 2.6, T + 3.2, 2.1 }, 0.55, P.osC, "SmoothPlastic", 0.2)
	b.blk(2.0, 1.2, 1.2, -1.6, T + 4.3, 2.0, P.osC, "SmoothPlastic", 10)
	b.blk(1.0, 0.7, 0.9, 3.0, Fb + 0.35, -2.7, P.rocheC, "Slate", 12)
end

-- ---- Rex & Co.
-- strates : couches de sediments, un os pris dans la roche, pioche plantee
function K.strates(b, T, P, v, Fb)
	local h = T - Fb
	local n = 5
	local lh = h / n
	local cols = (v == 2) and { P.sableF, P.ocreF, P.sable, P.peauC, P.ocre } or { P.sable, P.ocre, P.sableF, P.peauC, P.ocreF }
	local ws = { 6.8, 6.4, 6.8, 6.2, 6.6 }
	local ds = { 4.8, 5.0, 4.6, 5.0, 4.8 }
	local ys = { 3, -4, 5, -3, 4 }
	for i = 1, n do b.blk(ws[i], lh, ds[i], 0.15 * ((i % 2 == 0) and 1 or -1), Fb + lh * (i - 0.5), 0, cols[i], "Sandstone", ys[i], 0, 0, i == 1) end
	b.beam({ -2.4, Fb + h * 0.5, -2.8 }, { 2.0, Fb + h * 0.5 + 0.5, -2.8 }, 0.6, P.osC, "SmoothPlastic", 0.2)
	b.beam({ 2.6, T, -0.5 }, { 3.4, T + 1.9, 0.2 }, 0.35, P.boisF, "Wood", 0.1)
	b.blk(1.5, 0.35, 0.5, 3.4, T + 1.9, 0.2, P.rocheF, "Slate", 0)
end

-- vertebres de dinosaure empilees, epines, entretoise
function K.vertebres(b, T, P, v, Fb)
	local h = T - Fb
	local dh = 1.0
	local sh = h - 2 * dh
	b.fac("y", dh, 5.0, 0, Fb + dh / 2, 0, P.osC, "SmoothPlastic", true)
	b.fac("y", sh, 3.4, 0, Fb + dh + sh / 2, 0, P.osF, "SmoothPlastic")
	b.fac("y", dh, 5.0, 0, T - dh / 2, 0, P.os, "SmoothPlastic")
	local s = (v == 2) and -1 or 1
	b.beam({ 2.6 * s, T - 0.3, 0 }, { 3.4 * s, T + 1.6, 0 }, 0.7, P.os, "SmoothPlastic", 0.2)
	b.beam({ -2.6 * s, T - 0.3, 0 }, { -3.3 * s, T + 1.2, 0 }, 0.7, P.os, "SmoothPlastic", 0.2)
	b.blk(1.4, 1.1, 1.4, 3.4 * s, Fb + 0.55, -2.2, P.rocheC, "Slate", 30)
end

-- arche de cotes derriere la caisse (tres haute au 2e rang, basse au 1er : T < 3 -> 1,7 au-dessus)
function K.cotes(b, T, P, v, Fb)
	local h = T - Fb
	local haut = (T > 3.5) and 5.2 or 1.7
	b.blk(6.0, h - 0.5, 4.2, 0, Fb + (h - 0.5) / 2, 0.2, (v == 2) and P.sable or P.rocheC, "Sandstone", 3, 0, 0, true)
	dalle(b, T, 7.0, 4.8, P.rocheD, "Sandstone", 2, 0.5)
	local pts = {}
	local N = 8
	for i = 0, N do
		local a = math.pi * (1 - i / N)
		pts[#pts + 1] = { 3.0 * math.cos(a), T + haut * math.sin(a) + ((i == 0 or i == N) and 0.1 or 0), 2.2 }
	end
	for i = 1, N do b.beam(pts[i], pts[i + 1], 0.8, P.os, "SmoothPlastic", 0.2) end
end

-- nid d'oeufs sur une colonne de rochers (bord ouvert vers la vitre)
function K.nid(b, T, P, v, Fb)
	local h = T - Fb
	local hh = h - 0.5
	local y = Fb
	local hs = { 0.45 * hh, 0.30 * hh, 0.25 * hh }
	local ws = { 6.4, 5.4, 4.8 }
	local ds = { 5.0, 4.5, 4.1 }
	local ys = { 7, -10, 15 }
	for i = 1, 3 do
		b.blk(ws[i], hs[i], ds[i], 0.15 * i, y + hs[i] / 2, 0, (i == 2) and P.rocheC or P.roche, "Slate", ys[i], 0, 0, i == 1)
		y += hs[i]
	end
	dalle(b, T, 6.0, 5.0, P.sableF, "Fabric", 8, 0.5)
	local pts = { { -2.9, 0.3 }, { -2.4, 1.8 }, { -0.9, 2.5 }, { 0.9, 2.5 }, { 2.4, 1.8 }, { 2.9, 0.3 } }
	for i = 1, 5 do b.beam({ pts[i][1], T + 0.25, pts[i][2] }, { pts[i + 1][1], T + 0.25, pts[i + 1][2] }, 0.5, P.boisF, "Wood", 0.3) end
	local s = (v == 2) and -1 or 1
	b.ball(1.3, 1.8, 1.3, 2.1 * s, T + 0.95, 0.9, P.osC, "SmoothPlastic")
	b.ball(1.2, 1.7, 1.2, -2.0 * s, T + 0.9, 1.1, P.os, "SmoothPlastic")
	b.ball(1.2, 1.7, 1.2, 0.1, T + 0.9, 1.8, P.osC, "SmoothPlastic")
	b.blk(1.6, 1.2, 1.4, 3.3 * s, Fb + 0.6, -2.3, P.rocheC, "Slate", 18)
end

-- bloc de fouille : bloc de roche dans lequel un fossile est pris
function K.fossile(b, T, P, v, Fb)
	local h = T - Fb
	local s = (v == 2) and -1 or 1
	b.blk(7.0, h * 0.55, 5.0, 0, Fb + h * 0.275, 0, P.rocheF, "Slate", 4 * s, 0, 0, true)
	b.blk(6.2, h * 0.45 - 0.45, 4.4, 0.3 * s, Fb + h * 0.55 + (h * 0.45 - 0.45) / 2, 0, P.roche, "Slate", -9 * s)
	dalle(b, T, 6.8, 4.9, P.rocheC, "Sandstone", 5 * s)
	for i = 0, 4 do b.blk(0.55, 0.12, 0.9, -2.4 + i * 1.2, T + 0.04, -1.9, P.osC, "SmoothPlastic", 10 * i - 15) end
	b.beam({ -2.8, T, -1.5 }, { 2.8, T + 0.1, -1.5 }, 0.45, P.osC, "SmoothPlastic", 0.2)
	b.blk(1.0, 0.9, 0.9, 3.4 * s, Fb + 0.45, 2.7, P.rocheD, "Slate", 40)
end

-- caisses de fouille : pile de 3 caisses de bois cerclees de cordes
function K.caisses(b, T, P, v, Fb)
	local h = T - Fb
	local hb = (h - 0.4) / 2
	b.blk(7.0, hb, 4.8, 0, Fb + hb / 2, 0, P.boisC, "WoodPlanks", 2, 0, 0, true)
	b.blk(6.4, hb, 4.5, 0.2, Fb + hb + hb / 2, 0.1, P.bois, "WoodPlanks", -5)
	dalle(b, T, 7.1, 5.0, P.boisC, "WoodPlanks", 3, 0.4)
	for _, u in { -2.3, 2.3 } do b.blk(0.4, h - 0.4, 5.0, u, Fb + (h - 0.4) / 2, 0.1, P.corde, "Fabric", 0) end
	b.blk(1.4, 1.0, 1.4, 3.5, Fb + 0.5, -2.4, P.boisF, "WoodPlanks", 22)
	b.blk(1.5, 0.3, 0.9, -3.0, T + 0.15, 1.6, P.sableF, "Fabric", 15)
end

-- table de tamisage : plateau, deux tamis inclines derriere, pieds de bois (2e rang)
function K.tamis(b, T, P, v, Fb)
	local h = T - Fb
	for _, u in { -3.0, 3.0 } do
		for _, d in { -1.9, 1.9 } do b.blk(0.9, h - 0.5, 0.9, u, Fb + (h - 0.5) / 2, d, P.bois, "Wood", 3, 0, 0, true) end
	end
	b.blk(6.8, 0.4, 0.4, 0, Fb + 0.9, 0, P.boisF, "Wood", 0)
	dalle(b, T, 7.2, 4.6, P.boisC, "WoodPlanks", 2, 0.5)
	for _, u in { -2.2, 2.2 } do
		b.beam({ u - 1.1, T, 2.0 }, { u - 0.9, T + 3.2, 2.3 }, 0.4, P.boisF, "Wood", 0.1)
		b.beam({ u + 1.1, T, 2.0 }, { u + 0.9, T + 3.2, 2.3 }, 0.4, P.boisF, "Wood", 0.1)
		b.blk(2.3, 0.35, 0.35, u, T + 3.3, 2.3, P.boisF, "Wood", 0)
		b.blk(2.0, 2.4, 0.15, u, T + 1.9, 2.15, P.corde, "Fabric", 0, 0, 0)
	end
	b.blk(1.5, 0.9, 1.3, 3.4, Fb + 0.45, -2.4, P.rocheC, "Slate", 25)
end

-- crane de dinosaure : la caisse repose sur le crane, machoire dessous
function K.crane(b, T, P, v, Fb)
	local h = T - Fb
	b.blk(7.2, h * 0.35, 4.6, 0, Fb + h * 0.175, 0, P.rocheF, "Slate", 3, 0, 0, true)
	b.blk(6.8, h * 0.4, 4.2, 0, Fb + h * 0.35 + h * 0.2, 0, P.os, "SmoothPlastic", 0)
	dalle(b, T, 6.8, 4.4, P.osC, "SmoothPlastic", 0, h * 0.25)
	for i = 0, 5 do
		b.blk(0.55, 0.9, 0.5, -2.75 + i * 1.1, Fb + h * 0.35 - 0.05, -2.3, P.osC, "SmoothPlastic", 0)
		b.blk(0.55, 0.9, 0.5, -2.75 + i * 1.1, T - h * 0.25 - 0.4, -2.3, P.osC, "SmoothPlastic", 0)
	end
	b.blk(1.5, 1.2, 0.4, -2.3, T - 0.5, -2.45, P.noir, "Slate", 0)
	b.blk(1.5, 1.2, 0.4, 2.3, T - 0.5, -2.45, P.noir, "Slate", 0)
	b.blk(1.0, 1.4, 1.0, 3.5, Fb + 0.7, 2.5, P.rocheC, "Slate", 20)
end

-- ---- decor des murs ---------------------------------------------------------------------------------------------------------------------------------------
-- figures plates (parts : { x, y, largeur, hauteur, angle, cle de couleur }), posees sur le panneau d'une fresque
local function fig(b, wall, e0, a0, y0, sc, dir, cols, parts)
	for j, p in parts do
		local ang = (dir == 1) and p[5] or -p[5]
		b.wall(wall, e0 + 0.015 * (j - 1), a0 + dir * p[1] * sc, y0 + p[2] * sc, p[3] * sc, p[4] * sc, 0.1, cols[p[6] or "main"], "SmoothPlastic", ang)
	end
end
local MAMMOUTH = { { 0, 0.2, 5.0, 2.8, 0 }, { 0.9, 2.0, 2.4, 2.4, 45 }, { 2.9, 0.8, 2.0, 2.4, -8 }, { 3.9, -0.7, 0.6, 2.8, -12 }, { 3.5, -1.0, 0.28, 2.0, 28, "os" }, { 4.2, -2.0, 0.28, 1.3, -6, "os" },
	{ -1.8, -2.2, 0.8, 2.2, 0 }, { -0.7, -2.2, 0.8, 2.2, 0 }, { 1.1, -2.2, 0.8, 2.2, 0 }, { 2.2, -2.2, 0.8, 2.2, 0 }, { 2.2, 1.3, 0.9, 1.3, 20 }, { -2.9, 0.0, 0.3, 1.5, -15 } }
local CHASSEUR = { { 0, 2.3, 0.9, 0.9, 45 }, { 0, 1.0, 0.7, 2.0, 0 }, { 0.3, 1.6, 2.0, 0.3, 20 }, { -0.3, -0.9, 0.35, 1.8, 12 }, { 0.4, -0.9, 0.35, 1.8, -12 }, { 1.4, 1.2, 0.18, 5.4, -25, "rouge" } }
local BISON = { { 0, 0, 2.8, 1.4, 0 }, { 0.6, 0.9, 1.4, 1.2, 45 }, { 1.8, 0.7, 1.0, 1.0, 30 }, { 2.2, 1.4, 0.25, 0.8, 30, "os" }, { 1.4, 1.5, 0.25, 0.8, -20, "os" },
	{ -1.0, -1.5, 0.4, 1.6, 0 }, { -0.3, -1.5, 0.4, 1.6, 0 }, { 0.9, -1.5, 0.4, 1.6, 0 }, { 1.4, -1.5, 0.4, 1.6, 0 } }
local DINO = { { 0, 0, 5.0, 1.8, 0 }, { 3.2, 0.7, 1.8, 0.8, 15 }, { 4.2, 1.1, 1.0, 0.9, 0 }, { -3.6, -0.4, 3.0, 0.8, -8 }, { -6.0, -0.9, 1.6, 0.5, -10 },
	{ -1.8, -1.8, 0.7, 1.8, 0 }, { -0.4, -1.8, 0.7, 1.8, 0 }, { 1.4, -1.8, 0.7, 1.8, 0 }, { 2.6, -1.8, 0.7, 1.8, 0 },
	{ -2.0, 1.5, 0.9, 1.0, 45, "rouge" }, { -0.8, 1.7, 1.0, 1.2, 45, "rouge" }, { 0.5, 1.7, 1.0, 1.2, 45, "rouge" }, { 1.7, 1.4, 0.9, 1.0, 45, "rouge" } }
local function mainParts()
	local t = { { 0, 0, 1.7, 1.9, 0 }, { 0, -1.6, 1.0, 1.5, 0 } }
	for _, f in { { -38, 1.4 }, { -19, 1.9 }, { 0, 2.2 }, { 19, 1.9 }, { 38, 1.3 } } do
		local th = math.rad(f[1])
		t[#t + 1] = { math.sin(th) * 0.4 + math.sin(th) * f[2] / 2, 0.85 + math.cos(th) * f[2] / 2, 0.38, f[2], f[1] }
	end
	return t
end
local MAIN = mainParts()
local function squeletteParts()
	local t = {}
	for i = 0, 13 do
		local x = -14 + i * 2.1
		t[#t + 1] = { x, 0.4 * math.sin(i / 3) + ((i > 9) and -(i - 9) * 0.25 or 0), 1.5 - ((i > 9) and (i - 9) * 0.12 or 0), 1.3, 0 }
	end
	for i = 3, 8 do
		local x = -14 + i * 2.1
		t[#t + 1] = { x - 0.3, -1.9, 0.45, 2.8, 14, "os" }
		t[#t + 1] = { x + 0.3, -1.9, 0.45, 2.8, -14, "os" }
	end
	t[#t + 1] = { -18.5, 0.8, 4.2, 2.6, -6, "os" }
	t[#t + 1] = { -19.4, -0.7, 3.4, 1.0, 4, "os" }
	for i = 0, 4 do t[#t + 1] = { -20.4 + i * 0.85, -1.4, 0.35, 0.8, 0, "rouge" } end
	t[#t + 1] = { -5.0, -4.2, 1.0, 3.2, 8 }
	t[#t + 1] = { 3.0, -4.2, 1.0, 3.2, -8 }
	return t
end
local SQUELETTE = squeletteParts()

-- fresque : panneau, cadre de bois, figures. kind = "chasse" | "mains" | "troupeau" | "squelette" | "dinos"
local function fresque(emit, stem, wall, a, yc, w, h, kind, P, k)
	local b = newBuilder(emit, stem)
	local e0 = 0.45
	b.wall(wall, e0, a, yc, w, h, 0.35, P.fond, "Sandstone")
	b.wall(wall, e0, a, yc + h / 2 + 0.35, w + 1.4, 0.7, 0.55, P.boisF, "Wood")
	b.wall(wall, e0, a, yc - h / 2 - 0.35, w + 1.4, 0.7, 0.55, P.boisF, "Wood")
	b.wall(wall, e0, a - w / 2 - 0.35, yc, 0.7, h, 0.55, P.boisF, "Wood")
	b.wall(wall, e0, a + w / 2 + 0.35, yc, 0.7, h, 0.55, P.boisF, "Wood")
	local ef = e0 + 0.35
	local cols = { main = P.trait, rouge = P.trait2, os = P.os, noir = P.trait3 }
	local colsS = { main = P.trait3, rouge = P.trait2, os = P.osC, noir = P.trait3 }
	if kind == "chasse" then
		fig(b, wall, ef, a - 14, yc - 1.0, 1.6, 1, cols, MAMMOUTH)
		fig(b, wall, ef, a + 9, yc - 0.8, 1.2, -1, cols, MAMMOUTH)
		fig(b, wall, ef, a + 18, yc - 3.0, 0.7, -1, cols, MAMMOUTH)
		for i, x in { -4.5, -2.7, -0.9 } do fig(b, wall, ef, a + x, yc - 2.0 + 0.5 * (i % 2), 1.25, 1, colsS, CHASSEUR) end
		for i, x in { 1.8, 3.6 } do fig(b, wall, ef, a + x, yc - 2.2, 1.2, -1, colsS, CHASSEUR) end
		fig(b, wall, ef, a - 20, yc + 4.2, 0.55, 1, cols, MAIN)
		fig(b, wall, ef, a + 20, yc + 4.2, 0.55, -1, cols, MAIN)
	elseif kind == "mains" then
		for i, x in { -6.6, -2.2, 2.2, 6.6 } do fig(b, wall, ef, a + x, yc + 0.3 * ((i % 2 == 0) and 1 or -1), 1.15 - 0.1 * (i % 2), (i % 2 == 0) and 1 or -1, cols, MAIN) end
	elseif kind == "troupeau" then
		fig(b, wall, ef, a - 4.2, yc, 0.95, 1, cols, MAMMOUTH)
		fig(b, wall, ef, a + 5.0, yc - 0.8, 1.0, -1, cols, BISON)
		fig(b, wall, ef, a + 7.6, yc - 1.6, 0.9, -1, colsS, CHASSEUR)
	elseif kind == "squelette" then
		fig(b, wall, ef, a, yc + 0.5, 1.0, 1, { main = P.trait, rouge = P.trait2, os = P.trait3 }, SQUELETTE)
	else
		fig(b, wall, ef, a - 4.2, yc + 0.3, 0.95, 1, cols, DINO)
		fig(b, wall, ef, a + 6.0, yc - 1.2, 0.6, -1, cols, DINO)
	end
end

-- panneaux de mur : bandes de teintes (strates) sur les 2 flancs et le fond ; epaisseur 0,2 a 0,4 (les fresques, dessus, partent a 0,45)
local function murs(emit, style)
	local P = PAL[style]
	local k = 0
	local function bande(wall, a0, a1, i)
		k += 1
		local b = newBuilder(emit, ("Mur%02d_Strate"):format(k))
		local lim = { F0, 5.4 + ((i * 7) % 5) * 0.35, 11.2 + ((i * 3) % 4) * 0.5, 17.4 + ((i * 5) % 4) * 0.4, 23.85 - 0.2 }
		for j = 1, 4 do
			local th = 0.2 + ((i * 3 + j) % 4) * 0.07
			local col = P.mur[((i + j * 2 + ((wall == 0) and 1 or ((wall == 1) and 2 or 0))) % 4) + 1]
			b.wall(wall, 0, (a0 + a1) / 2, (lim[j] + lim[j + 1]) / 2, a1 - a0, lim[j + 1] - lim[j], th, col, (j % 2 == 0) and "Sandstone" or "Slate")
		end
	end
	local n = 11
	local step = (D_MAX - 0.3 - (D_MIN + 0.3)) / n
	for _, wall in { -1, 1 } do
		for i = 0, n - 1 do bande(wall, D_MIN + 0.3 + i * step, D_MIN + 0.3 + (i + 1) * step, i + ((wall == 1) and 5 or 0)) end
	end
	local m = 8
	local su = 2 * (WP - 0.5) / m
	for i = 0, m - 1 do bande(0, -(WP - 0.5) + i * su, -(WP - 0.5) + (i + 1) * su, i + 2) end
end

-- ---- decor de sol et de plafond : (b, ...) ---------------------------------------------------------------------------------------------------------------
local function jarreMur(b, side, d, P, style)
	local u = side * (DEMI - 3.0)
	local kk = { { 0, 0, 3.4, 3.6 }, { 2.4, 1.6, 2.6, 2.8 }, { -0.6, 2.9, 2.2, 2.4 } }
	for i, j in kk do
		local uu, dd = u - side * j[1], d + j[2] * ((i == 2) and 1 or -1) * ((i == 3) and 0.6 or 1)
		b.fac("y", j[4], j[3], uu, F0 + j[4] / 2, dd, (i % 2 == 1) and P.argile or P.argileF, "SmoothPlastic", i == 1, 10 * i)
		b.blk(j[3] * 0.55, 0.5, j[3] * 0.55, uu, F0 + j[4] + 0.2, dd, P.ocreF, "SmoothPlastic", 45)
	end
end
local function caisseFouille(b, side, d, P)
	local u = side * (DEMI - 3.2)
	b.blk(3.8, 2.6, 3.4, u, F0 + 1.3, d, P.boisC, "WoodPlanks", 12 * side)
	b.blk(3.0, 2.2, 2.8, u - side * 0.2, F0 + 2.6 + 1.1, d + 0.3, P.bois, "WoodPlanks", -9 * side)
	b.blk(0.4, 4.8, 3.6, u + side * 0.1, F0 + 2.4, d, P.corde, "Fabric", 12 * side)
	b.blk(2.2, 1.5, 2.0, u - side * 0.1, F0 + 4.8 + 0.7, d - 0.2, P.boisC, "WoodPlanks", 25)
	b.blk(1.8, 0.5, 1.4, u - side * 3.4, F0 + 0.25, d + 1.8, P.sableF, "Fabric", 20)
end
local function cairnMur(b, side, d, P)
	local u = side * (DEMI - 3.4)
	b.blk(4.4, 1.7, 3.6, u, F0 + 0.85, d, P.roche, "Slate", 14)
	b.blk(3.3, 1.4, 2.8, u + 0.1, F0 + 2.4, d, P.rocheC, "Slate", -20)
	b.blk(2.0, 1.2, 1.7, u, F0 + 3.7, d, P.rocheD, "Slate", 35)
	b.blk(1.0, 0.8, 1.0, u + side * 0.6, F0 + 4.7, d + 0.3, P.rocheC, "Slate", 10)
end
local function osMur(b, side, d, P)
	local u = side * (DEMI - 3.2)
	b.beam({ u - 1.9, F0 + 0.55, d - 0.6 }, { u + 1.9, F0 + 0.7, d + 0.5 }, 0.8, P.os, "SmoothPlastic", 0.5)
	b.beam({ u - 1.0, F0 + 0.55, d + 1.6 }, { u + 1.4, F0 + 1.4, d - 1.4 }, 0.7, P.osC, "SmoothPlastic", 0.5)
	b.blk(1.5, 1.3, 1.5, u - side * 2.2, F0 + 0.65, d + 0.5, P.osF, "SmoothPlastic", 40)
	b.blk(1.1, 0.9, 1.1, u - 2.3, F0 + 0.45, d + 2.0, P.os, "SmoothPlastic", 15)
end
local function paniers(b, side, d, P)
	local u = side * (DEMI - 3.0)
	for i, p in { { 0, 0, 3.0, 2.0 }, { 2.9, 1.8, 2.4, 1.6 }, { 0.8, -2.8, 2.0, 1.3 } } do
		local uu, dd = u - side * p[1], d + p[2]
		b.fac("y", p[4], p[3], uu, F0 + p[4] / 2, dd, P.corde, "Fabric", i == 1)
		b.fac("y", 0.35, p[3] + 0.4, uu, F0 + p[4] + 0.1, dd, P.ocreF, "Fabric")
		b.blk(p[3] * 0.7, 0.3, 0.3, uu, F0 + p[4] + 0.5, dd, P.boisF, "Wood", 0)
	end
end
local function lances(b, side, d, P)
	local u = side * (DEMI - 1.6)
	for i = 0, 4 do
		local dd = d - 2.4 + i * 1.2
		b.beam({ u - side * 3.2, F0 + 0.35, dd }, { u, F0 + 8.2 - 0.5 * (i % 2), dd + 0.15 }, 0.28, P.bois, "Wood", 0.2)
		b.blk(0.5, 1.0, 0.35, u - side * 0.1, F0 + 8.3 - 0.5 * (i % 2), dd + 0.15, P.rocheF, "Slate", 0, 0, 0)
	end
	b.blk(0.4, 0.4, 5.6, u - side * 2.6, F0 + 2.0, d, P.corde, "Fabric", 0)
	b.blk(0.7, 2.4, 0.7, u - side * 3.2, F0 + 1.2, d - 2.9, P.boisF, "Wood", 0)
	b.blk(0.7, 2.4, 0.7, u - side * 3.2, F0 + 1.2, d + 2.9, P.boisF, "Wood", 0)
end
local function rochers(b, u, d, P, k)
	local sg = (k % 2 == 0) and 1 or -1
	b.blk(5.2, 3.4, 4.4, u, F0 + 1.7, d, P.roche, "Slate", 12 * sg, 0, 0, true)
	b.blk(3.6, 2.6, 3.4, u + 2.6 * sg, F0 + 1.3, d - 2.6, P.rocheC, "Slate", -23 * sg)
	b.blk(2.8, 2.0, 2.6, u - 2.4 * sg, F0 + 1.0, d + 2.8, P.rocheF, "Slate", 31)
	b.blk(2.6, 2.0, 2.4, u + 0.2, F0 + 3.4 + 0.8, d + 0.2, P.rocheD, "Slate", -8 * sg)
	b.blk(1.5, 1.1, 1.3, u + 4.2 * sg, F0 + 0.55, d + 1.0, P.roche, "Slate", 40)
end
local function peauCadre(b, side, d, P, k)
	local u = side * (DEMI - 2.0)
	local ang = 6 * ((k % 2 == 0) and 1 or -1)
	-- cadre incline contre le mur : 2 montants, 2 traverses, peau, 6 liens
	b.beam({ u - side * 1.4, F0 + 0.3, d - 3.4 }, { u + side * 0.5, F0 + 9.6, d - 3.2 }, 0.55, P.boisF, "Wood", 0.2)
	b.beam({ u - side * 1.4, F0 + 0.3, d + 3.4 }, { u + side * 0.5, F0 + 9.6, d + 3.2 }, 0.55, P.boisF, "Wood", 0.2)
	b.blk(0.55, 0.55, 7.4, u - side * 0.0, F0 + 9.5, d, P.boisF, "Wood", 0)
	b.blk(0.55, 0.55, 7.2, u - side * 1.3, F0 + 0.5, d, P.boisF, "Wood", 0)
	b.blk(0.3, 8.0, 6.2, u - side * 0.65, F0 + 5.0, d, (k % 2 == 0) and P.peau or P.peauC, "Fabric", 0, ang)
	for i = 0, 2 do for _, dd in { -3.1, 3.1 } do b.blk(0.55, 0.4, 0.5, u - side * 0.65, F0 + 1.5 + i * 3.4, d + dd, P.corde, "Fabric", 0) end end
end
local function foyer(b, u, d, P)
	for i = 0, 11 do
		local a = i * math.pi / 6
		b.blk(1.5, 1.0, 1.1, u + 3.4 * math.cos(a), F0 + 0.5, d + 3.4 * math.sin(a), (i % 3 == 0) and P.rocheC or P.roche, "Slate", -math.deg(a) + 90 + 8 * (i % 2), 0, 0, i == 0)
	end
	b.fac("y", 0.3, 5.6, u, F0 + 0.15, d, P.cendre, "Slate", false)
	for i = 0, 3 do
		local a = i * math.pi / 2 + 0.4
		b.beam({ u + 2.2 * math.cos(a), F0 + 0.6, d + 2.2 * math.sin(a) }, { u + 0.3 * math.cos(a), F0 + 2.0, d + 0.3 * math.sin(a) }, 0.45, P.noir, "Wood", 0.2)
	end
	b.blk(0.8, 0.8, 0.8, u + 4.9, F0 + 0.4, d - 2.6, P.rocheC, "Slate", 17)
	b.beam({ u - 5.2, F0 + 0.4, d + 1.2 }, { u - 3.8, F0 + 0.7, d + 3.8 }, 0.6, P.bois, "Wood", 0.3)
end
local function craneMammouth(b, u, d, P)
	-- crane de mammouth face a la rue (vers d decroissant), sur un tertre
	b.blk(9.0, 1.6, 7.0, u, F0 + 0.8, d, P.rocheF, "Slate", 10, 0, 0, true)
	b.blk(6.4, 1.6, 5.6, u, F0 + 2.4, d, P.rocheC, "Slate", -8)
	b.blk(5.0, 4.4, 5.0, u, F0 + 5.4, d, P.os, "SmoothPlastic", 0)
	b.blk(4.2, 3.0, 2.4, u, F0 + 4.6, d - 3.4, P.osC, "SmoothPlastic", 0)
	b.blk(1.5, 1.5, 0.5, u - 1.5, F0 + 6.0, d - 2.65, P.noir, "Slate", 0)
	b.blk(1.5, 1.5, 0.5, u + 1.5, F0 + 6.0, d - 2.65, P.noir, "Slate", 0)
	for _, sg in { -1, 1 } do
		local pts = { { u + 1.8 * sg, F0 + 3.6, d - 4.4 }, { u + 3.2 * sg, F0 + 3.0, d - 6.6 }, { u + 4.6 * sg, F0 + 3.4, d - 8.8 }, { u + 5.6 * sg, F0 + 5.0, d - 10.4 }, { u + 5.4 * sg, F0 + 7.2, d - 11.4 } }
		for i = 1, 4 do b.beam(pts[i], pts[i + 1], 1.3 - 0.2 * i, P.osC, "SmoothPlastic", 0.2) end
	end
	for i = 0, 3 do b.blk(0.7, 0.9, 0.6, u - 1.5 + i, F0 + 2.8, d - 4.4, P.osC, "SmoothPlastic", 0) end
end
local function craneRex(b, u, d, P)
	-- crane de T-Rex face a la rue (vers d decroissant), machoire entrouverte, sur un tertre
	b.blk(11.0, 1.4, 7.0, u, F0 + 0.7, d, P.rocheF, "Slate", 6, 0, 0, true)
	b.blk(7.0, 1.4, 5.8, u + 0.4, F0 + 2.1, d + 0.5, P.rocheC, "Slate", -7)
	b.blk(7.4, 3.4, 8.0, u, F0 + 4.5, d + 1.0, P.os, "SmoothPlastic", 0)
	b.blk(5.4, 2.6, 5.0, u, F0 + 4.0, d - 4.2, P.osC, "SmoothPlastic", 0)
	b.blk(4.6, 1.2, 3.6, u, F0 + 3.0, d - 7.2, P.os, "SmoothPlastic", 0)
	b.blk(5.8, 1.4, 5.0, u, F0 + 2.9, d - 1.8, P.osF, "SmoothPlastic", 0)
	b.blk(2.0, 1.6, 0.6, u - 2.9, F0 + 5.2, d - 0.8, P.noir, "Slate", 0)
	b.blk(2.0, 1.6, 0.6, u + 2.9, F0 + 5.2, d - 0.8, P.noir, "Slate", 0)
	for i = 0, 6 do
		b.blk(0.55, 1.3, 0.6, u - 2.4 + i * 0.8, F0 + 2.65, d - 6.8 + 0.05 * (i % 2), P.osC, "SmoothPlastic", 0)
		b.blk(0.55, 1.1, 0.6, u - 2.4 + i * 0.8, F0 + 3.55, d - 7.2, P.osC, "SmoothPlastic", 0)
	end
	b.blk(4.2, 0.6, 0.5, u, F0 + 2.1, d - 6.2, P.osF, "SmoothPlastic", 0)
end
local function colonneVertebres(b, side, d0, P)
	local u = side * (DEMI - 3.6)
	for i = 0, 6 do
		local dd = d0 + i * 3.0
		local s = 1.0 - 0.07 * i
		b.fac("d", 2.2, 4.6 * s, u, F0 + 2.7 * s, dd, (i % 2 == 0) and P.osC or P.os, "SmoothPlastic", i == 0)
		b.blk(0.9 * s, 2.0 * s, 1.4, u, F0 + 5.9 * s, dd, P.os, "SmoothPlastic", 0)
		b.blk(0.7, 0.7, 2.0, u + side * 2.0 * s, F0 + 0.8, dd + 0.3, P.rocheC, "Slate", 12 * i)
	end
end
local function fosse(b, side, d, P)
	local u = side * (DEMI - 7.0)
	b.blk(8.0, 0.5, 8.0, u, F0 + 0.25, d, P.sableF, "Sandstone", 0, 0, 0, true)
	for _, du in { -3.8, 3.8 } do for _, dd in { -3.8, 3.8 } do b.blk(0.7, 5.2, 0.7, u + du, F0 + 2.6, d + dd, P.bois, "Wood", 4) end end
	for _, y in { 2.0, 4.6 } do
		b.blk(8.4, 0.35, 0.4, u, F0 + y, d - 3.8, P.corde, "Fabric", 0)
		b.blk(8.4, 0.35, 0.4, u, F0 + y, d + 3.8, P.corde, "Fabric", 0)
		b.blk(0.4, 0.35, 8.4, u - 3.8, F0 + y, d, P.corde, "Fabric", 0)
		b.blk(0.4, 0.35, 8.4, u + 3.8, F0 + y, d, P.corde, "Fabric", 0)
	end
	b.blk(3.4, 0.25, 2.6, u - 1.0, F0 + 0.65, d + 1.0, P.osC, "SmoothPlastic", 20)
	b.beam({ u - 2.0, F0 + 0.7, d - 1.4 }, { u + 2.4, F0 + 0.7, d - 1.8 }, 0.5, P.os, "SmoothPlastic", 0.3)
	b.blk(1.4, 0.6, 1.0, u + 2.0, F0 + 0.6, d + 2.0, P.noir, "Slate", 30)
end
local function eufs(b, u, d, P)
	b.fac("y", 0.6, 7.0, u, F0 + 0.3, d, P.sableF, "Fabric", true)
	for i, p in { { 0, 0, 2.6, 3.4 }, { 2.2, 1.4, 2.3, 3.0 }, { -1.8, 1.8, 2.2, 2.9 }, { 0.6, -2.0, 2.2, 2.9 } } do
		b.ball(p[3], p[4], p[3], u + p[1], F0 + 0.6 + p[4] / 2 - 0.4, d + p[2], (i % 2 == 1) and P.osC or P.os, "SmoothPlastic")
	end
	for i = 0, 7 do
		local a = i * math.pi / 4
		b.blk(1.2, 0.8, 1.0, u + 3.4 * math.cos(a), F0 + 0.45, d + 3.4 * math.sin(a), P.rocheC, "Slate", -math.deg(a) + 90)
	end
end
local function bannieres(b, side, d, P, style, k)
	local u = side * (DEMI - 6.5)
	b.blk(0.5, 0.5, 6.4, u, F0 + 22.2, d, P.boisF, "Wood", 0)
	b.blk(0.3, 8.4, 5.4, u, F0 + 17.8, d, (k % 2 == 0) and P.peau or P.cuir, "Fabric", 0, 0, 1.5)
	for i = 0, 3 do b.blk(0.45, 1.1, 0.5, u, F0 + 13.0, d - 2.2 + i * 1.46, P.os, "SmoothPlastic", 0, 0, 0) end
	b.blk(0.4, 2.2, 0.9, u, F0 + 16.6, d + 0.6, P.trait2, "Fabric", 0)
end
local function poutres(b, P)
	-- poutres de plafond en travers, collees sous le plafond
	for i, d in { 20, 40, 60, 80, 100, 120, 140 } do
		b.blk(2 * (DEMI - 0.4), 1.1, 1.2, 0, 23.85 - 0.55 - 0.1, d, (i % 2 == 0) and P.boisF or P.bois, "Wood", 0)
		b.blk(2.0, 3.2, 1.6, -(DEMI - 3), 23.85 - 1.6 - 0.3, d, P.boisC, "Wood", 0)
		b.blk(2.0, 3.2, 1.6, DEMI - 3, 23.85 - 1.6 - 0.3, d, P.boisC, "Wood", 0)
	end
end
-- portique de defenses (N) : deux grandes defenses en arc, tenues au sol dans un socle de roche
local function portiqueDefenses(b, d, P)
	local a, bb = 52, 18.5
	for _, sg in { -1, 1 } do
		local N = 9
		local pts = {}
		for i = 0, N do
			local th = rad(i * 78 / N)
			pts[#pts + 1] = { sg * a * math.cos(th), 1.0 + bb * math.sin(th), d }
		end
		for i = 1, N do b.beam(pts[i], pts[i + 1], 2.3 - 1.7 * (i / N), (i % 2 == 0) and P.osC or P.os, "SmoothPlastic", 0.3) end
		b.blk(4.6, 1.8, 4.0, sg * (a + 0.2), F0 + 0.9, d, P.rocheF, "Slate", 8 * sg, 0, 0, true)
	end
end
-- arches de cotes (S) : une cote geante en travers de la salle, du sol d'un flanc a celui de l'autre
local function archeCotes(b, d, P, k)
	local a, bb = 53, 19.0 + 0.6 * (k % 2)
	local N = 18
	local pts = {}
	for i = 0, N do
		local th = math.pi * i / N
		pts[#pts + 1] = { a * math.cos(th), 1.0 + bb * math.sin(th), d }
	end
	for i = 1, N do b.beam(pts[i], pts[i + 1], 1.5, (i % 2 == 0) and P.osC or P.os, "SmoothPlastic", 0.3) end
	for _, sg in { -1, 1 } do b.blk(3.6, 1.6, 3.2, sg * (a + 0.2), F0 + 0.8, d, P.rocheF, "Slate", 8 * sg, 0, 0, true) end
end

-- ambiance de tout le magasin (origine = centre de la vitre, d depuis le plan de la facade)
local function ambiance(emit, style)
	local P = PAL[style]
	local k = 0
	local function nb(nom) k += 1; return newBuilder(emit, ("Ambi%02d_%s"):format(k, nom)) end
	murs(emit, style)
	-- fresques
	if style == "N" then
		fresque(emit, "Fresque_Fond", 0, 0, 12.4, 44, 12.5, "chasse", P, 1)
		for i, w in { { -1, 44, "mains" }, { -1, 84, "troupeau" }, { -1, 124, "mains" }, { 1, 44, "troupeau" }, { 1, 84, "mains" }, { 1, 124, "troupeau" } } do
			fresque(emit, ("Fresque_%02d"):format(i), w[1], w[2], 11.0, 18, 9, w[3], P, i)
		end
	else
		fresque(emit, "Fresque_Fond", 0, 0, 12.4, 44, 12.5, "squelette", P, 1)
		for i, w in { { -1, 44, "dinos" }, { -1, 84, "mains" }, { -1, 124, "dinos" }, { 1, 44, "mains" }, { 1, 84, "dinos" }, { 1, 124, "mains" } } do
			fresque(emit, ("Fresque_%02d"):format(i), w[1], w[2], 11.0, 18, 9, w[3], P, i)
		end
	end
	poutres(nb("Poutres"), P)
	if style == "N" then
		for i, d in { 48, 80, 145 } do portiqueDefenses(nb("PortiqueDefenses"), d, P) end
		for i, e in { { -1, 64 }, { -1, 104 }, { -1, 144 }, { 1, 64 }, { 1, 104 }, { 1, 144 } } do bannieres(nb("BanderolePeau"), e[1], e[2], P, style, i) end
		jarreMur(nb("Jarres"), -1, 33, P, style)
		peauCadre(nb("PeauCadre"), -1, 58, P, 1)
		lances(nb("Lances"), -1, 70, P)
		rochers(nb("Rochers"), -50, 104, P, 1)
		cairnMur(nb("Cairn"), -1, 114, P)
		paniers(nb("Paniers"), -1, 135, P)
		lances(nb("Lances"), 1, 36, P)
		jarreMur(nb("Jarres"), 1, 62, P, style)
		peauCadre(nb("PeauCadre"), 1, 96, P, 2)
		paniers(nb("Paniers"), 1, 112, P)
		rochers(nb("Rochers"), 50, 134, P, 2)
		foyer(nb("Foyer"), -40, 142, P)
		craneMammouth(nb("CraneMammouth"), 38, 150, P)
		rochers(nb("Rochers"), -50, 154, P, 3)
		osMur(nb("Os"), -1, 90, P)
		osMur(nb("Os"), 1, 120, P)
		jarreMur(nb("Jarres"), -1, 10, P, style)       -- cote de la facade, dans le retour a gauche de la vitre
		peauCadre(nb("PeauCadre"), -1, 22, P, 3)
	else
		for i, d in { 45, 82, 108, 142 } do archeCotes(nb("ArcheCotes"), d, P, i) end
		caisseFouille(nb("Caisses"), -1, 33, P)
		colonneVertebres(nb("Vertebres"), -1, 52, P)
		fosse(nb("Fosse"), -1, 94, P)
		cairnMur(nb("Cairn"), -1, 114, P)
		eufs(nb("NidEufs"), -40, 138, P)
		lances(nb("Outils"), 1, 36, P)
		caisseFouille(nb("Caisses"), 1, 64, P)
		fosse(nb("Fosse"), 1, 100, P)
		colonneVertebres(nb("Vertebres"), 1, 118, P)
		craneRex(nb("CraneRex"), 38, 148, P)
		rochers(nb("Rochers"), -50, 153.5, P, 3)
		rochers(nb("Rochers"), 47.5, 153.5, P, 2)
		osMur(nb("Os"), -1, 126, P)
		osMur(nb("Os"), 1, 76, P)
		for i, e in { { 1, 55 } } do paniers(nb("Paniers"), e[1], e[2], P) end
		caisseFouille(nb("Caisses"), -1, 10, P)
		peauCadre(nb("Panneau"), -1, 22, P, 1)
	end
end

-- coque interieure BOUCHEE (Mammouth seulement) : reprise de zone4_16, dalles opaques de 0,2 collees aux faces interieures
local COQUE_COL = "#7A5A3C"
local function coqueBouchee(emit)
	local b = newBuilder(emit, "Coque_Bouche")
	local t, H = 0.2, 23.85 - F0
	local cy = F0 + H / 2
	local W = 2 * (DEMI - 0.22)
	local function bl(sx, sy, sz, cu, cyy, cd) b.blk(sx, sy, sz, cu, cyy, cd, COQUE_COL, "SmoothPlastic", 0) end
	bl(t, H, D_MAX - D_MIN, -(DEMI - 0.12), cy, (D_MIN + D_MAX) / 2)
	bl(t, H, D_MAX - D_MIN, DEMI - 0.12, cy, (D_MIN + D_MAX) / 2)
	bl(W, H, t, 0, cy, D_MAX - 0.12)
	bl(W, t, D_MAX - D_MIN, 0, 23.85 - 0.12, (D_MIN + D_MAX) / 2)
	local df = D_MIN + 0.12
	bl(56.03 - 38.5, H, t, -(56.03 + 38.5) / 2, cy, df)
	bl(44.5 - 38.5, H, t, (44.5 + 38.5) / 2, cy, df)
	bl(53.5 - 44.5, 23.85 - 14.9, t, 49, (23.85 + 14.9) / 2, df)
	bl(56.03 - 53.5, H, t, (56.03 + 53.5) / 2, cy, df)
	bl(77, 1.037 - F0, t, 0, (F0 + 1.037) / 2, df)
	bl(76.9, 35.04 - 23.85, 0.3, 0, (23.85 + 35.04) / 2, D_MIN + 0.3)
end

-- plan des presentoirs : 1er rang (ShelfSlot_01..05), 2e rang (06..10) ; le 2e rang est sur un socle a deux marches
local PLAN = {
	N = { "rocher", "rondins", "peau", "treteau", "jarres", "trepied", "defenses", "totem", "dolmen", "cairn" },
	S = { "strates", "vertebres", "caisses", "nid", "fossile", "tamis", "strates", "cotes", "crane", "nid" },
}
local VAR = { N = { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 }, S = { 1, 1, 1, 1, 1, 1, 2, 1, 1, 2 } }
local NOMS = { rocher = "Rocher", rondins = "Rondins", peau = "PeauTendue", treteau = "TreteauOs", jarres = "Jarres", trepied = "Trepied", defenses = "LyreDefenses", totem = "TotemOs", dolmen = "Dolmen", cairn = "CairnGradins",
	strates = "Strates", vertebres = "Vertebres", caisses = "Caisses", nid = "NidOeufs", fossile = "BlocFossile", tamis = "TableTamis", cotes = "ArcheCotes", crane = "CraneDino" }
local function presentoir(emit, style, k, T, u0, d0)
	local kind = PLAN[style][k]
	local P = PAL[style]
	local b = newBuilder(function(sp) sp.c[1] += u0; sp.c[3] += d0; emit(sp) end, ("Pres%02d_%s"):format(k, NOMS[kind]))
	local Fb = F0
	if k > 5 then
		-- socle a deux marches
		b.blk(8.8, 0.6, 6.6, 0, F0 + 0.3, 0, P.rocheF, "Slate", 0, 0, 0, true)
		b.blk(8.1, 0.6, 6.0, 0, F0 + 0.9, 0, P.rocheC, "Slate", 0)
		Fb = F0 + 1.2
	end
	K[kind](b, T, P, VAR[style][k], Fb)
	return kind, b.count()
end
-- GEO>>

local ROW1_Y, ROW2_Y = F0 + ROW1_H, F0 + ROW2_H
local GARDER_DANS_SALLE = { Lanterne_G = true, Lanterne_D = true, Lanterne_Corde_G = true, Lanterne_Corde_D = true }

-- ===================================================================================================================================================================
-- COUCHE ROBLOX
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z4 17] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local RS = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
note(("[Z4 17] interieurs riches de la zone 4 : %s, %s"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))
if MODE ~= "POSER" and MODE ~= "RESTAURER" then note("ARRET : MODE doit valoir POSER ou RESTAURER."); return fin() end
if RS:IsRunning() then note("ARRET : Play en cours (ce script se lance en Edit)."); return fin() end
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then note("ARRET : " .. PILOTE .. " absent de Workspace."); return fin() end

local function hex(s) return Color3.fromHex(s) end
local function f(x) return ("%.2f"):format(x) end

-- description de chaque magasin
local stores = {}
for _, def in MAGASINS do
	local m = pilote:FindFirstChild(def.nom)
	if not m then note("ARRET : " .. def.nom .. " absent du pilote."); return fin() end
	local win, floor = m:FindFirstChild("Window", true), m:FindFirstChild("Floor")
	if not (win and win:IsA("BasePart") and floor and floor:IsA("BasePart")) then note("ARRET : " .. def.nom .. " sans Window ou Floor (contrat)."); return fin() end
	local sg = win.Position.Z >= 0 and 1 or -1
	local s = { def = def, m = m, win = win, floor = floor, sg = sg, XC = win.Position.X, salle = m:FindFirstChild("Salle"), slots = {} }
	s.sol = floor.Position.Y + floor.Size.Y / 2
	for i = 1, 10 do
		local a = m:FindFirstChild(("ShelfSlot_%02d"):format(i), true)
		if not (a and a:IsA("Attachment")) then note(("ARRET : %s n'a pas ShelfSlot_%02d."):format(def.nom, i)); return fin() end
		s.slots[i] = a
	end
	s.guard = m:FindFirstChild("GuardSpawn", true)
	if not s.guard then note("ARRET : " .. def.nom .. " sans GuardSpawn."); return fin() end
	if math.abs(math.abs(win.Position.Z) - 120.375) > 0.6 or math.abs(math.abs(floor.Position.Z) - 200.25) > 1 then
		note(("ARRET : le repere de %s a change (vitre z %s, sol z %s) : ce script ne sait pas poser ici."):format(def.nom, f(win.Position.Z), f(floor.Position.Z)))
		return fin()
	end
	stores[#stores + 1] = s
end

local function pos(s, u, y, d) return Vector3.new(s.XC + u, y, s.sg * (FACADE_Z + d)) end
local function slotTarget(s, i)
	if i <= 5 then return pos(s, ROW1_U[i], ROW1_Y, ROW1_D) end  -- 1er rang : meme x et z, descendu a 2,2 au-dessus du sol
	return pos(s, ROW2_U[i - 5], ROW2_Y, ROW2_D)                 -- 2e rang : decale, descendu a 3,05
end

-- ---- nombres de lumieres, scripts, highlights, pieces du magasin (avant / apres) ------------------------------------------------------------------------------
local function comptes(m, sans)
	local c = { scripts = 0, highlights = 0, lumieres = 0, pieces = 0, tags = 0 }
	for _, d in m:GetDescendants() do
		if not (sans and (d == sans or d:IsDescendantOf(sans))) then
			if d:IsA("LuaSourceContainer") then c.scripts += 1 end
			if d:IsA("Highlight") then c.highlights += 1 end
			if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then c.lumieres += 1 end
			if d:IsA("BasePart") then c.pieces += 1 end
		end
	end
	return c
end
local function empreinte(s)
	local e = {}
	local m = s.m
	for _, nm in { "Window", "Shutter", "Door", "Bounds", "SignPart", "Floor" } do
		local d = m:FindFirstChild(nm, true)
		if d and d:IsA("BasePart") then e[nm] = ("%s|%s"):format(tostring(d.Position), tostring(d.Size)) end
	end
	for _, nm in { "InfoPoint", "ReqSignPoint", "GuardSpawn" } do
		local d = m:FindFirstChild(nm, true)
		if d and d:IsA("Attachment") then e[nm] = tostring(d.WorldPosition) end
	end
	for i = 1, 10 do e[("ShelfSlot_%02d"):format(i)] = tostring(s.slots[i].WorldPosition) end
	local wf = m:FindFirstChild("WindowFractured")
	e.WindowFractured = wf and tostring(wf:GetPivot().Position) .. "|" .. #wf:GetChildren() or "absent"
	for _, nm in { "Maillages", "Collision_Coque" } do
		local fo = m:FindFirstChild(nm)
		if fo then
			local sx, sy, sz, n = 0, 0, 0, 0
			for _, d in fo:GetDescendants() do
				if d:IsA("BasePart") then sx += d.Position.X; sy += d.Position.Y; sz += d.Position.Z; n += 1 end
			end
			e[nm] = ("%d|%.3f|%.3f|%.3f"):format(n, sx, sy, sz)
		else e[nm] = "absent" end
	end
	return e
end

-- ---- salle mesuree par rayons sur Collision_Coque et Floor (reference 112,5 x 157,5 x 23,4) ---------------------------------------------------------------------
local function mesureSalle(s)
	local cc = s.m:FindFirstChild("Collision_Coque")
	if not cc then return nil end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { cc, s.floor }
	rp.RespectCanCollide = false
	local zmid = s.sg * (FACADE_Z + 80)
	local o = Vector3.new(s.XC, 10, zmid)
	local rG = workspace:Raycast(o, Vector3.new(-200, 0, 0), rp)
	local rD = workspace:Raycast(o, Vector3.new(200, 0, 0), rp)
	local larg = (rG and rD) and ((rD.Position.X - rG.Position.X)) or nil
	local o2 = Vector3.new(s.XC - 46, 10, s.sg * (FACADE_Z + 40))
	local rF = workspace:Raycast(o2, Vector3.new(0, 0, -s.sg * 200), rp)     -- vers la facade
	local rB = workspace:Raycast(o2, Vector3.new(0, 0, s.sg * 300), rp)      -- vers le fond
	local prof = (rF and rB) and math.abs(rB.Position.Z - rF.Position.Z) or nil
	local rUp = workspace:Raycast(Vector3.new(s.XC, 10, zmid), Vector3.new(0, 100, 0), rp)
	local rDn = workspace:Raycast(Vector3.new(s.XC, 10, zmid), Vector3.new(0, -100, 0), rp)
	local haut = (rUp and rDn) and (rUp.Position.Y - rDn.Position.Y) or nil
	return larg, prof, haut
end

local avant = {}
for _, s in stores do
	local c = comptes(s.m)
	local larg, prof, haut = mesureSalle(s)
	avant[s.def.nom] = { c = c, e = empreinte(s), larg = larg, prof = prof, haut = haut }
	note(("avant %s : %d pieces, %d Script, %d Highlight, %d lumieres ; salle %s x %s x %s (rayons sur Collision_Coque et Floor) ; ShelfSlot : %s"):format(
		s.def.label, c.pieces, c.scripts, c.highlights, c.lumieres, larg and f(larg) or "?", prof and f(prof) or "?", haut and f(haut) or "?",
		(function()
			local t = {}
			for i = 1, 10 do t[#t + 1] = f(s.slots[i].WorldPosition.Y - s.sol) end
			return "hauteurs au-dessus du sol " .. table.concat(t, " ")
		end)()))
end

-- ---- RESTAURER -------------------------------------------------------------------------------------------------------------------------------------------------------
if MODE == "RESTAURER" then
	local mb = SS:FindFirstChild("MapBackups")
	local bks = {}
	if mb then for _, fo in mb:GetChildren() do if fo:GetAttribute("Etape") == STEP and not fo:GetAttribute("Restaure") then bks[#bks + 1] = fo end end end
	table.sort(bks, function(x, y) return (x:GetAttribute("Horodatage") or 0) < (y:GetAttribute("Horodatage") or 0) end)
	if #bks == 0 then note("ARRET : aucune sauvegarde zone4_17 non restauree dans ServerStorage/MapBackups."); return fin() end
	note(("sauvegardes zone4_17 non restaurees : %d (la plus ancienne garde l'Interieur_Z4 de zone4_16 et les positions d'avant)."):format(#bks))
	if DRY_RUN then
		note("[Z4 17] DRY_RUN termine : la restauration retirerait l'Interieur_Z4 riche, remettrait celui de zone4_16 et les ShelfSlot_06..10 de zone4_16.")
		return fin()
	end
	CS:SetWaypoint("zone4_17 restaurer debut")
	local n = 0
	for _, s in stores do
		local nm = s.def.nom
		local v16
		for _, bk in bks do
			local fo = bk:FindFirstChild(nm .. "_Interieur_Z4_v16")
			if fo then v16 = fo; break end
		end
		if v16 then
			local cur = s.m:FindFirstChild("Interieur_Z4")
			if cur then cur:Destroy() end
			v16.Name = "Interieur_Z4"
			v16:SetAttribute("OrigParent", nil)
			v16.Parent = s.m
			n += 1
		end
		for i = 6, 10 do
			local nom = ("ShelfSlot_%02d"):format(i)
			for _, bk in bks do
				local cf = bk:GetAttribute(("Slot_%s_%s"):format(nm, nom))
				if cf then s.slots[i].WorldCFrame = cf; break end
			end
		end
	end
	for _, bk in bks do bk:SetAttribute("Restaure", true) end
	CS:SetWaypoint("zone4_17 restaurer fin")
	note(("[Z4 17] RESTAURATION terminee : %d Interieur_Z4 de zone4_16 remis, ShelfSlot_06..10 revenus, dossier riche retire (les sauvegardes restent, marquees Restaure)."):format(n))
	return fin()
end

-- ===================================================================================================================================================================
-- POSER : 1) la geometrie
local specs = {}          -- par magasin : liste de pieces
local groupes = {}        -- par magasin : { [stem] = { kind, rang, k, emprise = {u0,u1,d0,d1} } }
for _, s in stores do
	local list = {}
	local grp = {}
	local function emit(sp) list[#list + 1] = sp end
	for k = 1, 10 do
		local T, u0, d0
		local w = slotTarget(s, k)
		T, u0, d0 = w.Y, w.X - s.XC, math.abs(w.Z) - FACADE_Z
		local i0 = #list
		local kind = presentoir(emit, s.def.style, k, T, u0, d0)
		grp[k] = { kind = kind, T = T, u0 = u0, d0 = d0, i0 = i0 + 1, i1 = #list }
	end
	local nPres = #list
	ambiance(emit, s.def.style)
	if s.def.style == "N" then coqueBouchee(emit) end
	specs[s.def.nom] = { list = list, nPres = nPres }
	groupes[s.def.nom] = grp
end

-- emprise (u, d) et hauteur d'une piece (boite englobante conservatrice)
local function aabb(sp)
	local r, s = sp.r, sp.s
	local hx = (math.abs(r[1]) * s[1] + math.abs(r[2]) * s[2] + math.abs(r[3]) * s[3]) / 2
	local hy = (math.abs(r[4]) * s[1] + math.abs(r[5]) * s[2] + math.abs(r[6]) * s[3]) / 2
	local hz = (math.abs(r[7]) * s[1] + math.abs(r[8]) * s[2] + math.abs(r[9]) * s[3]) / 2
	return sp.c[1] - hx, sp.c[1] + hx, sp.c[2] - hy, sp.c[2] + hy, sp.c[3] - hz, sp.c[3] + hz
end

-- 2) construction des Parts
local function fabrique(s, parent)
	local sg, XC = s.sg, s.XC
	local pres = Instance.new("Folder"); pres.Name = "Presentoirs"; pres.Parent = parent
	local ambi = Instance.new("Folder"); ambi.Name = "Ambiance"; ambi.Parent = parent
	local sp = specs[s.def.nom]
	local S = { 1, 1, sg }
	for i, spec in sp.list do
		local p = Instance.new("Part")
		p.Name = spec.n
		p.Anchored = true
		p.CanCollide = spec.coll
		p.CanTouch = false
		p.CanQuery = true
		p.CastShadow = false
		p.Massless = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Material = Enum.Material[spec.mat]
		p.Color = hex(spec.col)
		p.Shape = (spec.shape == "Cylinder") and Enum.PartType.Cylinder or ((spec.shape == "Ball") and Enum.PartType.Ball or Enum.PartType.Block)
		p.Size = Vector3.new(spec.s[1], spec.s[2], spec.s[3])
		local r = spec.r
		-- miroir en z du Sud : R' = S R S (blocs, cylindres et boules sont symetriques : le miroir est exact)
		local m = {}
		for a = 0, 2 do for b = 0, 2 do m[a * 3 + b + 1] = r[a * 3 + b + 1] * S[a + 1] * S[b + 1] end end
		p.CFrame = CFrame.new(XC + spec.c[1], spec.c[2], sg * (FACADE_Z + spec.c[3]), m[1], m[2], m[3], m[4], m[5], m[6], m[7], m[8], m[9])
		p.Parent = (i <= sp.nPres) and pres or ambi
	end
end

-- 3) controles geometriques purs (hauteurs, empreintes, triangles, allees)
local function triangles(list)
	local t = 0
	for _, sp in list do t += (sp.shape == "Cylinder") and TRI_CYL or ((sp.shape == "Ball") and TRI_BOULE or TRI_BLOC) end
	return t
end
local function empriseGroupe(list, i0, i1)
	local u0, u1, d0, d1, y1 = math.huge, -math.huge, math.huge, -math.huge, -math.huge
	for i = i0, i1 do
		local a, b, _, hy, c, d = aabb(list[i])
		u0, u1, d0, d1, y1 = math.min(u0, a), math.max(u1, b), math.min(d0, c), math.max(d1, d), math.max(y1, hy)
	end
	return u0, u1, d0, d1, y1
end

local function alleesBFS(s, list, nPres)
	-- grille de 0,5 stud : obstacles = pieces dont le bas est a moins de 8 au-dessus du sol et le haut a plus de 1,2 ; gonflees de 2,5 (demi-largeur d'une allee de 5)
	local RES, MARGE = 0.5, 2.5
	local nu, nd = math.floor((2 * DEMI) / RES), math.floor((D_MAX - D_MIN) / RES)
	local blocked = {}
	local function idx(iu, id) return id * nu + iu + 1 end
	local function cellU(u) return math.floor((u + DEMI) / RES) end
	local function cellD(d) return math.floor((d - D_MIN) / RES) end
	local R = math.ceil(MARGE / RES)
	local offs = {}
	for a = -R, R do for b = -R, R do if (a * a + b * b) * RES * RES <= MARGE * MARGE then offs[#offs + 1] = { a, b } end end end
	for _, sp in list do
		local u0, u1, y0, y1, d0, d1 = aabb(sp)
		if sp.g ~= "Coque_Bouche" and y0 < F0 + MAX_HAUT and y1 > F0 + 0.8 then
			for iu = cellU(u0), cellU(u1) do
				for id = cellD(d0), cellD(d1) do
					for _, o in offs do
						local a, b = iu + o[1], id + o[2]
						if a >= 0 and a < nu and b >= 0 and b < nd then blocked[idx(a, b)] = true end
					end
				end
			end
		end
	end
	-- murs : les centres a moins de MARGE des murs sont interdits
	for iu = 0, nu - 1 do
		for id = 0, nd - 1 do
			local u, d = -DEMI + (iu + 0.5) * RES, D_MIN + (id + 0.5) * RES
			if u < -DEMI + MARGE or u > DEMI - MARGE or d < D_MIN + MARGE or d > D_MAX - MARGE then blocked[idx(iu, id)] = true end
		end
	end
	local gu, gd = s.guard.WorldPosition.X - s.XC, math.abs(s.guard.WorldPosition.Z) - FACADE_Z
	local start = idx(cellU(gu), cellD(gd))
	if blocked[start] then return nil, "GuardSpawn dans un obstacle gonfle (u " .. f(gu) .. ", d " .. f(gd) .. ")" end
	local seen = { [start] = true }
	local queue, qh = { start }, 1
	while qh <= #queue do
		local c = queue[qh]; qh += 1
		local iu, id = (c - 1) % nu, (c - 1) // nu
		for _, o in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local a, b = iu + o[1], id + o[2]
			if a >= 0 and a < nu and b >= 0 and b < nd then
				local k = idx(a, b)
				if not blocked[k] and not seen[k] then seen[k] = true; queue[#queue + 1] = k end
			end
		end
	end
	local res = {}
	for i = 1, 10 do
		local tp = slotTarget(s, i)
		local su, sd = tp.X - s.XC, math.abs(tp.Z) - FACADE_Z
		local best = math.huge
		for _, c in queue do
			local iu, id = (c - 1) % nu, (c - 1) // nu
			local u, d = -DEMI + (iu + 0.5) * RES, D_MIN + (id + 0.5) * RES
			local dist = math.sqrt((u - su) ^ 2 + (d - sd) ^ 2)
			if dist < best then best = dist end
		end
		res[i] = best
	end
	return res, #queue * RES * RES
end

-- 4) rayons de la rue vers chaque ShelfSlot (les vitres sont traversees ; tout le reste arrete)
local function rayonsSlots(s, dossierInterieur)
	local excl = {}
	for _, nm in { "Window", "WindowFractured", "Shutter", "Bounds" } do
		for _, d in s.m:GetDescendants() do if d.Name == nm then excl[#excl + 1] = d end end
	end
	if s.salle then excl[#excl + 1] = s.salle end        -- le mobilier du gabarit (range par zone4_16) ne compte pas
	if s.old then excl[#excl + 1] = s.old end            -- DRY_RUN : Interieur_Z4 de zone4_16 est encore la, il ne compte pas
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = excl
	rp.RespectCanCollide = false
	local total, stop, noms = 0, 0, {}
	local parSlot = {}
	for i = 1, 10 do
		local cible = slotTarget(s, i) + Vector3.new(0, 0.6, 0)
		local n, b = 0, 0
		for _, r in { 14, 30, 60 } do
			for _, ey in { 5.4, 12 } do
				for off = -45, 45, 15 do
					local o = Vector3.new(cible.X + off, ey, s.sg * (FACADE_Z - r))
					-- le rayon doit passer par le verre (|x| <= 36,5 et 2 <= y <= 33,5 au plan de la facade) sinon c'est la facade qui l'arrete, pas un presentoir
					local dz = cible.Z - o.Z
					local t = (s.sg * FACADE_Z - o.Z) / dz
					local px, py = o.X + (cible.X - o.X) * t, o.Y + (cible.Y - o.Y) * t
					if t > 0 and t < 1 and math.abs(px - s.XC) <= 36.5 and py >= 2 and py <= 33.5 then
						n += 1
						local res = workspace:Raycast(o, (cible - o) * 0.995, rp)
						if res then b += 1; if #noms < 8 then noms[#noms + 1] = ("slot %02d <- %s"):format(i, res.Instance:GetFullName()) end end
					end
				end
			end
		end
		parSlot[i] = { n, b }
		total += n; stop += b
	end
	return total, stop, noms, parSlot
end

-- 4 bis) fuites (Mammouth, coque bouchee) : rayons de l'interieur VERS LES MURS ET LE PLAFOND seulement (elevation 0 a 80 degres, jamais vers le bas) ; les cibles sont les 10 dalles de la coque ET LE SOL (Floor) :
-- un rayon qui touche l'une d'elles n'est pas une fuite ; un rayon qui ne touche rien doit sortir par le verre ou la porte.
local function fuites(s, dossier)
	local pieces = { s.floor }
	local nd = 0
	for _, p in dossier:GetDescendants() do if p:IsA("BasePart") and p.Name:sub(1, 12) == "Coque_Bouche" then pieces[#pieces + 1] = p; nd += 1 end end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = pieces
	rp.RespectCanCollide = false
	local n, fuite, vitre, noms = 0, 0, 0, {}
	for _, o in { { 0, 10, 40 }, { -30, 18, 120 }, { 30, 6, 80 }, { 45, 5, 100 }, { -45, 12, 20 }, { 0, 14, 150 }, { -45, 8, 150 } } do
		local O = pos(s, o[1], o[2], o[3])
		for az = 0, 359, 10 do
			for _, el in { 0, 20, 40, 60, 80 } do
				local ca, sa, ce, se = math.cos(math.rad(az)), math.sin(math.rad(az)), math.cos(math.rad(el)), math.sin(math.rad(el))
				local dir = Vector3.new(ca * ce, se, sa * ce * s.sg)
				n += 1
				local res = workspace:Raycast(O, dir * 400, rp)
				if not res then
					-- sortie par le verre ou la porte : le plan de la facade est coupe dans la vitre ou la porte
					local dz = (s.sg * (FACADE_Z + D_MIN)) - O.Z
					local t = (dir.Z ~= 0) and dz / (dir.Z * 400) or -1
					local ux, uy = O.X + dir.X * 400 * t - s.XC, O.Y + dir.Y * 400 * t
					if t > 0 and ((math.abs(ux) <= 38.5 and uy >= 1.04 and uy <= 23.85) or (ux >= 44.5 and ux <= 53.5 and uy <= 14.9)) then vitre += 1
					else fuite += 1; if #noms < 5 then noms[#noms + 1] = ("(%s,%s,%s) az %d el %d"):format(f(o[1]), f(o[2]), f(o[3]), az, el) end end
				end
			end
		end
	end
	return n, fuite, vitre, noms, nd
end

-- 5) zone4_07 lignes 5 et 6 reproduites sur les blocs alignes du magasin (le reste du pilote n'est pas rescanne ici)
local function repasse07(s, folderNeuf)
	local function family(n) return (n:gsub("_%d+", ""):gsub("_[GDNS]$", "")) end
	local intentional = { "^Pilier_", "^Pignon", "^Flanc_", "^Toit", "^Crane_Toit", "^Mur_", "^Plafond", "^Revet", "^Coque", "^Sol$", "^Herbe", "^Terre", "^Decor_Facade" }
	local function skip(n) for _, pat in intentional do if n:match(pat) then return true end end return false end
	local function axisOk(p)
		local c = p.CFrame
		local function ax(v) return math.abs(v) > 0.999 or math.abs(v) < 0.001 end
		return p.ClassName == "Part" and p.Shape == Enum.PartType.Block and ax(c.RightVector.X) and ax(c.RightVector.Y) and ax(c.RightVector.Z) and ax(c.UpVector.X) and ax(c.UpVector.Y) and ax(c.UpVector.Z)
	end
	local function box(p)
		local c, sz = p.CFrame, p.Size
		local hx = (math.abs(c.RightVector.X) * sz.X + math.abs(c.UpVector.X) * sz.Y + math.abs(c.LookVector.X) * sz.Z) / 2
		local hy = (math.abs(c.RightVector.Y) * sz.X + math.abs(c.UpVector.Y) * sz.Y + math.abs(c.LookVector.Y) * sz.Z) / 2
		local hz = (math.abs(c.RightVector.Z) * sz.X + math.abs(c.UpVector.Z) * sz.Y + math.abs(c.LookVector.Z) * sz.Z) / 2
		return { c.X - hx, c.X + hx, c.Y - hy, c.Y + hy, c.Z - hz, c.Z + hz }
	end
	local mine, others = {}, {}
	for _, p in folderNeuf:GetDescendants() do if p:IsA("BasePart") and axisOk(p) and p.Transparency < 0.95 then mine[#mine + 1] = { p = p, b = box(p) } end end
	-- voisins : les pieces alignees du magasin hors mobilier du gabarit range et hors collisions invisibles
	for _, p in s.m:GetDescendants() do
		if p:IsA("BasePart") and not p:IsDescendantOf(folderNeuf) and not (s.old and p:IsDescendantOf(s.old)) and not (s.salle and p:IsDescendantOf(s.salle) and not GARDER_DANS_SALLE[p.Name]) and axisOk(p) and p.Transparency < 0.95 and p.Name:sub(1, 5) ~= "Shard" then
			others[#others + 1] = { p = p, b = box(p) }
		end
	end
	local function ov(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) end
	local chev, zf, liste = 0, 0, {}
	local function pair(A, B)
		local x, y, z = ov(A.b[1], A.b[2], B.b[1], B.b[2]), ov(A.b[3], A.b[4], B.b[3], B.b[4]), ov(A.b[5], A.b[6], B.b[5], B.b[6])
		if x > 0.35 and y > 0.35 and z > 0.35 and family(A.p.Name) ~= family(B.p.Name) and not skip(A.p.Name) and not skip(B.p.Name) then
			chev += 1
			if #liste < 6 then liste[#liste + 1] = ("%s <> %s"):format(A.p.Name, B.p.Name) end
		end
		local diff = A.p.Color ~= B.p.Color or A.p.Material ~= B.p.Material
		local function hit(a0, a1, b0, b1) return math.abs(a1 - b1) < 0.012 or math.abs(a0 - b0) < 0.012 end
		if diff and ((hit(A.b[1], A.b[2], B.b[1], B.b[2]) and y > 0.05 and z > 0.05) or (hit(A.b[3], A.b[4], B.b[3], B.b[4]) and x > 0.05 and z > 0.05) or (hit(A.b[5], A.b[6], B.b[5], B.b[6]) and x > 0.05 and y > 0.05)) then zf += 1 end
	end
	for i = 1, #mine do
		for j = i + 1, #mine do pair(mine[i], mine[j]) end
		for _, o in others do pair(mine[i], o) end
	end
	return chev, zf, liste, #mine
end



-- ===================================================================================================================================================================
-- DRY_RUN et ECRITURE : meme chemin ; l'ecriture range l'Interieur_Z4 de zone4_16, descend/monte les emplacements et pose le dossier riche.
local bk
local temp
for _, s in stores do s.old = s.m:FindFirstChild("Interieur_Z4") end
if DRY_RUN then
	temp = Instance.new("Folder"); temp.Name = "_TMP_zone4_17"; temp.Parent = workspace
else
	CS:SetWaypoint("zone4_17 debut")
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	local nom = DATE .. "_" .. NOM_SAUVEGARDE
	local n = 1
	while mb:FindFirstChild(nom) do n += 1; nom = ("%s_%s_%d"):format(DATE, NOM_SAUVEGARDE, n) end
	bk = Instance.new("Folder"); bk.Name = nom; bk.Parent = mb
	bk:SetAttribute("Etape", STEP)
	bk:SetAttribute("Horodatage", os.time())
end

local deplaces = {}
for _, s in stores do
	local nm = s.def.nom
	if not DRY_RUN then
		-- a) l'Interieur_Z4 de zone4_16 est range (jamais detruit) ; un Interieur_Z4 de Version 17 (relance) est detruit : c'est le propre dossier de ce script
		local old = s.old
		if old then
			if old:GetAttribute("Version") == 17 then
				old:Destroy()
			else
				old.Name = nm .. "_Interieur_Z4_v16"
				old:SetAttribute("OrigParent", nm)
				old.Parent = bk
			end
			s.old = nil
		end
		-- b) emplacements 06..10 : seule la position change (OrigCFrame de zone4_16 intact) ; la position d'avant est notee dans la sauvegarde
		for i = 6, 10 do
			local a = s.slots[i]
			local w = slotTarget(s, i)
			if (a.WorldPosition - w).Magnitude > 0.01 then
				bk:SetAttribute(("Slot_%s_%s"):format(nm, a.Name), a.WorldCFrame)
				a.CFrame = s.floor.CFrame:ToObjectSpace(CFrame.new(w) * a.WorldCFrame.Rotation)
				deplaces[#deplaces + 1] = nm .. "." .. a.Name
			end
		end
	end
	local parent
	if DRY_RUN then
		parent = Instance.new("Folder"); parent.Name = nm; parent.Parent = temp
	else
		parent = Instance.new("Folder"); parent.Name = "Interieur_Z4"; parent:SetAttribute("Version", 17); parent.Parent = s.m
	end
	fabrique(s, parent)
	s.parent = parent
end

-- ===================================================================================================================================================================
-- CONTROLES (apres)
local ecarts = {}
local function bad(t) ecarts[#ecarts + 1] = t; note("   ECART : " .. t) end
for _, s in stores do
	local nm = s.def.nom
	local sp = specs[nm]
	local grp = groupes[nm]
	note(("---- %s : %d presentoirs ou elements d'ambiance (%d pieces : %d de presentoirs, %d d'ambiance) ----"):format(s.def.label, #sp.list, #sp.list, sp.nPres, #sp.list - sp.nPres))
	-- A. presentoirs : type, dessus, empreinte
	local lignes = {}
	for k = 1, 10 do
		local g = grp[k]
		local u0, u1, d0, d1, y1 = empriseGroupe(sp.list, g.i0, g.i1)
		local larg, prof = u1 - u0, d1 - d0
		local tp = slotTarget(s, k)
		local hSol = tp.Y - s.sol
		-- le plus haut des plateaux (partie de largeur) est a T : on verifie que le dessus du support est a T (hors decor qui depasse : cordons, oeufs, arche, torche)
		lignes[#lignes + 1] = ("%02d %s (dessus a %s, %s au-dessus du sol, emprise %s x %s)"):format(k, g.kind, f(g.T), f(hSol), f(larg), f(prof))
		if hSol > MAX_HAUT + 0.001 then bad(("ShelfSlot_%02d a %s au-dessus du sol (8 au plus)"):format(k, f(hSol))) end
		local limL, limP = (k > 5) and 8.9 or 8.8, (k > 5) and 6.7 or 6.4   -- le 2e rang porte un socle a deux marches (8,8 x 6,6)
		if larg > limL then bad(("presentoir %02d (%s) large de %s (> %s)"):format(k, g.kind, f(larg), f(limL))) end
		if k <= 5 and y1 > ROW1_YMAX + 0.001 then bad(("presentoir %02d (%s) haut de %s (1er rang : %s au plus, sinon il cache le 2e rang)"):format(k, g.kind, f(y1), f(ROW1_YMAX))) end
		if d0 < 5.5 then bad(("presentoir %02d (%s) a %s de la facade (5,5 au moins)"):format(k, g.kind, f(d0))) end
		if prof > limP then bad(("presentoir %02d (%s) profond de %s (> %s)"):format(k, g.kind, f(prof), f(limP))) end
		if not DRY_RUN and (s.slots[k].WorldPosition - tp).Magnitude > 0.02 then bad(("ShelfSlot_%02d pas a la cible (%s)"):format(k, tostring(s.slots[k].WorldPosition))) end
	end
	note("presentoirs : " .. table.concat(lignes, " ; "))
	-- B. hauteur et position des emplacements, rang 1 inchange
	for k = 1, 5 do
		local w0, w1 = tostring(s.slots[k].WorldPosition), slotTarget(s, k)
		local a = avant[nm].e[("ShelfSlot_%02d"):format(k)]
		local ox, oz = w1.X, w1.Z
		if math.abs(ox - s.slots[k].WorldPosition.X) > 0.01 or math.abs(oz - s.slots[k].WorldPosition.Z) > 0.01 then bad(("ShelfSlot_%02d : x ou z different de l'ancien (%s -> %s)"):format(k, a, w0)) end
	end
	-- C. triangles
	local tri = triangles(sp.list) + TRI_MAILLAGE_SALLE[s.def.style]
	note(("triangles de l'interieur : %d (presentoirs et ambiance en Parts + maillage de salle %d ; budget 15 000) : %s"):format(tri, TRI_MAILLAGE_SALLE[s.def.style], tri <= 15000 and "ok" or "DEPASSE"))
	if tri > 15000 then bad("triangles > 15 000") end
	-- D. allees
	local res, aire = alleesBFS(s, sp.list, sp.nPres)
	if not res then
		bad("allees : " .. tostring(aire))
	else
		local ok, pire = true, 0
		local t = {}
		for i = 1, 10 do
			t[#t + 1] = f(res[i])
			if res[i] > 7.4 then ok = false end
			pire = math.max(pire, res[i])
		end
		note(("allees de 5 studs (vigile : marge 2,5, grille 0,5) : du GuardSpawn, surface atteignable %s m2 ; distance au plus proche point atteint, par ShelfSlot : %s (portee 7,5) : %s"):format(f(aire), table.concat(t, " "), ok and "ok" or "NON"))
		if not ok then bad("allees : un ShelfSlot n'est pas atteignable par une allee de 5 studs") end
	end
	-- E. rayons de la rue
	local total, stop, noms, par = rayonsSlots(s, s.parent)
	note(("rayons de la rue vers les 10 ShelfSlot (passant par le verre ; yeux 5,4 et 12 ; 3 distances) : %d rayons, %d arrete(s) %s"):format(total, stop, #noms > 0 and ("(" .. table.concat(noms, " ; ") .. ")") or ""))
	if total < 300 then bad("moins de 300 rayons valides (" .. total .. ")") end
	if stop > 0 then bad(stop .. " rayon(s) arrete(s) avant un ShelfSlot") end
	-- F. salle
	local larg, prof, haut = mesureSalle(s)
	local a = avant[nm]
	note(("salle apres : %s x %s x %s (avant %s x %s x %s ; reference 112,5 x 157,5 x 23,4)"):format(larg and f(larg) or "?", prof and f(prof) or "?", haut and f(haut) or "?", a.larg and f(a.larg) or "?", a.prof and f(a.prof) or "?", a.haut and f(a.haut) or "?"))
	if not (larg and prof and haut) or math.abs(larg - a.larg) > 0.01 or math.abs(prof - a.prof) > 0.01 or math.abs(haut - a.haut) > 0.01 then bad("la salle a change") end
	if larg and (math.abs(larg - 112.5) > 0.5 or math.abs(prof - 157.5) > 0.5 or math.abs(haut - 23.4) > 0.5) then bad("la salle n'est pas 112,5 x 157,5 x 23,4") end
	-- G. 0 Script, 0 Highlight, 0 lumiere ajoutee (la lanterne garde son PointLight)
	local c = comptes(s.m, s.parent)
	local cn = comptes(s.parent)
	note(("comptes : Script %d (avant %d), Highlight %d (avant %d), lumieres %d (avant %d) ; dans les presentoirs : %d Script, %d Highlight, %d lumiere ; pieces du magasin hors presentoirs %d (avant %d), presentoirs et ambiance %d"):format(
		c.scripts + cn.scripts, a.c.scripts, c.highlights + cn.highlights, a.c.highlights, c.lumieres + cn.lumieres, a.c.lumieres, cn.scripts, cn.highlights, cn.lumieres, c.pieces, a.c.pieces, cn.pieces))
	if cn.scripts + cn.highlights + cn.lumieres > 0 then bad("script, highlight ou lumiere dans les presentoirs") end
	if c.scripts + cn.scripts ~= a.c.scripts or c.highlights + cn.highlights ~= a.c.highlights or c.lumieres + cn.lumieres ~= a.c.lumieres then bad("scripts, highlights ou lumieres differents d'avant") end
	-- H. contrat inchange hors ShelfSlot_06..10
	local e2 = empreinte(s)
	local diff = {}
	for kx, vx in avant[nm].e do
		if e2[kx] ~= vx then diff[#diff + 1] = kx end
	end
	table.sort(diff)
	local attendu = {}
	if not DRY_RUN then for i = 6, 10 do attendu[#attendu + 1] = ("ShelfSlot_%02d"):format(i) end end
	local sup = {}
	for _, kx in diff do
		local ok = false
		for _, w in attendu do if w == kx then ok = true end end
		if not ok then sup[#sup + 1] = kx end
	end
	note(("contrat apres : %s (modifies : %s)"):format(#sup == 0 and "inchange hors ShelfSlot_06..10" or ("MODIFIE : " .. table.concat(sup, ", ")), #diff > 0 and table.concat(diff, ", ") or "aucun, DRY_RUN"))
	if #sup > 0 then bad("contrat modifie : " .. table.concat(sup, ", ")) end
	-- I. zone4_07 lignes 5 et 6
	local chev, zf, liste, nblocs = repasse07(s, s.parent)
	note(("zone4_07 reproduit sur les blocs alignes (%d du magasin) : ligne 6 chevauchements %d %s ; ligne 5 z-fighting %d"):format(nblocs, chev, #liste > 0 and ("(" .. table.concat(liste, " ; ") .. ")") or "", zf))
	if chev > 0 or zf > 0 then bad("chevauchements ou z-fighting sur les blocs alignes") end
	-- I bis. coque bouchee (Mammouth) : 0 fuite vers l'exterieur ; entree libre
	if s.def.style == "N" then
		local n, fu, vi, nn, np = fuites(s, s.parent)
		note(("coque bouchee : %d dalles (+ le sol en cible) ; %d rayons de l'interieur vers murs et plafond seulement (elevation 0 a 80) : %d fuite(s) hors vitre et porte, %d sortent par le verre ou la porte %s"):format(np, n, fu, vi, #nn > 0 and ("(" .. table.concat(nn, " ; ") .. ")") or ""))
		if fu > 0 or np < 10 then bad("fuite(s) vers l'exterieur") end
	else
		note("coque bouchee : sans objet (le Rex n'a pas le defaut).")
	end
	local entree = 0
	for _, spc in sp.list do
		local u0, u1, _, _, d0, d1 = aabb(spc)
		if spc.g ~= "Coque_Bouche" and u1 > 44 and u0 < 54 and d0 < 14 and d1 > D_MIN then entree += 1 end
	end
	note(("entree : %d piece(s) du nouveau mobilier dans le couloir de la porte (u 44 a 54, d 1,5 a 14) : 0 attendu"):format(entree))
	if entree > 0 then bad("mobilier dans l'entree") end
	-- J. espace libre devant la vitre : aucune piece du magasin entre le verre et 5 studs derriere
	local devant = 0
	for _, p in s.parent:GetDescendants() do
		if p:IsA("BasePart") and p.Name:sub(1, 12) ~= "Coque_Bouche" then
			local d = math.abs(p.Position.Z) - FACADE_Z
			local _, _, _, _, d0 = aabb({ r = { p.CFrame.RightVector.X, p.CFrame.UpVector.X, p.CFrame.LookVector.X, p.CFrame.RightVector.Y, p.CFrame.UpVector.Y, p.CFrame.LookVector.Y, p.CFrame.RightVector.Z, p.CFrame.UpVector.Z, p.CFrame.LookVector.Z }, s = { p.Size.X, p.Size.Y, p.Size.Z }, c = { 0, 0, d } })
			if d0 < 5.5 and math.abs(p.Position.X - s.XC) < 40 then devant += 1 end
		end
	end
	note(("rien entre la vitre et les presentoirs : %d piece(s) a moins de 5,5 studs derriere la facade dans la largeur de la vitre (0 attendu ; la coque bouchee est exclue : ce sont les dalles de la facade)"):format(devant))
	if devant > 0 then bad(devant .. " piece(s) devant les presentoirs") end
end
-- K. emprises des presentoirs : ecart minimal entre deux presentoirs (info)
for _, s in stores do
	local sp, grp = specs[s.def.nom], groupes[s.def.nom]
	local pire, qui = math.huge, ""
	for i = 1, 10 do
		for j = i + 1, 10 do
			local a0, a1, ad0, ad1 = empriseGroupe(sp.list, grp[i].i0, grp[i].i1)
			local b0, b1, bd0, bd1 = empriseGroupe(sp.list, grp[j].i0, grp[j].i1)
			local gu = math.max(a0 - b1, b0 - a1, 0)
			local gd = math.max(ad0 - bd1, bd0 - ad1, 0)
			local g = math.sqrt(gu * gu + gd * gd)
			if g < pire then pire, qui = g, ("%02d-%02d"):format(i, j) end
		end
	end
	note(("%s : plus petit ecart entre deux presentoirs %s (%s)"):format(s.def.label, f(pire), qui))
end

if DRY_RUN then
	temp:Destroy()
	note(("[Z4 17] DRY_RUN termine : rien n'est ecrit (dossier temporaire detruit). %s"):format(#ecarts == 0 and "Aucun ecart : l'ecriture peut partir." or (#ecarts .. " ecart(s) a regarder avant l'ecriture.")))
else
	bk:SetAttribute("Deplaces", table.concat(deplaces, ","))
	CS:SetWaypoint("zone4_17 fin")
	note(("[Z4 17] ECRITURE terminee : Interieur_Z4 de zone4_16 range dans MapBackups/%s, %d emplacements deplaces (%s), dossier riche Interieur_Z4 (Version 17) pose dans chaque magasin. %s"):format(bk.Name, #deplaces, table.concat(deplaces, " "), #ecarts == 0 and "Controles : aucun ecart." or (#ecarts .. " ecart(s) : voir plus haut.")))
end
return fin()

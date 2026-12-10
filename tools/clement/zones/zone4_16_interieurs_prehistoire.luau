--!nocheck
-- MAP-027 : INTERIEURS A THEME des 2 magasins de la zone 4 Prehistoire (MAMMOTH MART au nord, REX & CO. au sud), dans le pilote Workspace/_PROTO_ZONE4_PREHISTOIRE (map-zones, 10/12).
-- Demande de Clement (10/12) : « retire ce qui est devant la vitre ... des etageres, des machins pour mettre les trucs et faire une DA interne a cette zone ». Regle pour toutes les zones :
-- derriere la vitre, seulement les presentoirs des colis ; chaque magasin a un interieur au theme de sa zone.
--
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton, APRES zone4_13 (Rex v17b) et zone4_14 (Mammouth v11), et AVANT map024_porter_zone4 (le portage renomme le pilote).
-- DRY_RUN = true par defaut : les presentoirs sont construits dans un dossier temporaire du Workspace, tous les controles tournent, puis le dossier est detruit ; rien d'autre n'est ecrit.
-- Garde DEV par PlaceId. MODE = "RESTAURER" remet le gabarit (mobilier range, lanternes, emplacements) et retire les presentoirs.
--
-- CE QUE FAIT LE SCRIPT (MODE = "POSER") :
--   1. SAUVEGARDE : ServerStorage/MapBackups/<date>_zone4_16_interieurs (suffixe _2, _3 a la relance) : tout ce qui est dans la Salle du gabarit (etagere de fond, montants, planches, pots, cranes, fourrures,
--      oeufs...) est RANGE (deplace, jamais detruit) dans <GAB>_Salle_retiree, attribut OrigParent = « GAB_Magasin_Nord.Salle ». Les 2 lanternes et leurs cordes (PointLight deja la : aucune lumiere ajoutee)
--      restent dans la Salle mais sont deplacees (attribut OrigCFrame = ancienne position).
--   2. EMPLACEMENTS (REGLE COMMUNE a toutes les zones, prise sur le navire de la zone 2 valide : 10 presentoirs, dessus a 2,2 ou 3,05 au-dessus du sol) : ShelfSlot_01 a _05 gardent leur x et z mais passent
--      a 2,2 au-dessus du sol ; ShelfSlot_06 a _10 (a 19,55 ou 20 de haut : hors portee, L-671) passent a 3,05, en 2e rang decale de 7,5 en x et de 13 en profondeur : on voit chaque caisse entre deux
--      presentoirs du 1er rang. Seule la POSITION change (nom, classe, attributs : inchanges) ; l'ancienne position est gardee dans l'attribut OrigCFrame.
--      Retour de Clement : TOUT le mobilier du gabarit est range (etageres, montants, planches : plus rien dans l'entree ni devant la porte) ; seules les 2 lanternes (leur PointLight) restent, deplacees.
--      MAMMOUTH : coque interieure bouchee (dalles opaques #7A5A3C collees aux faces interieures de la salle, sauf vitre et porte) ; controle : 0 rayon de l'interieur vers l'exterieur.
--   3. PRESENTOIRS : un par ShelfSlot, en Parts (blocs, cylindres, quelques boules d'oeufs), sans MeshPart ni publication ; le dessus du presentoir est EXACTEMENT a la hauteur du ShelfSlot : le code pose la
--      caisse BOX_ en pivot au centre-bas sur le ShelfSlot (StoreHeistService.placeBox : model:PivotTo(slot.Attachment.WorldCFrame), pivot « en bas au centre », 10.1) ; la caisse repose donc sur le dessus.
--      Dossier Interieur_Z4 (Presentoirs, Ambiance) dans chaque magasin. Un peu d'ambiance seulement le long des murs de cote et du fond (peaux, jarres ou caisses de fouille, cairns, os, torches ETEINTES sans lumiere).
--   4. CONTROLES avant / apres (imprimes) : 0 Script, 0 Highlight, 0 lumiere ajoutee, triangles (budget 15 000 dedans), salle 112,5 x 157,5 x 23,4 mesuree par rayons sur Collision_Coque et Floor,
--      rayons de la rue vers chaque ShelfSlot, contrat inchange hors ShelfSlot_01..10 (position seule), hauteur des 10 emplacements (8 au plus au-dessus du sol), allees de 5 studs du GuardSpawn a chaque emplacement
--      (grille, vigile : marge de 2,5), ligne 6 de zone4_07 (chevauchements) et ligne 5 (z-fighting) reproduites sur les pieces du magasin : 0 attendu.
-- Jamais touches : Window, WindowFractured, Shutter, Door, Bounds, SignPart, InfoPoint, ReqSignPoint, GuardSpawn, Floor, Collision_Coque, Maillages (ENV_Z4_*), coque, FX_Torche*, ShelfSlot_01..05.
-- Aucun Script, aucun Highlight, aucune lumiere, aucun tag, aucun attribut de jeu (seulement OrigParent / OrigCFrame / Etape pour la restauration). Les 2 magasins : les memes regles, deux jeux de presentoirs.
local MODE = "POSER"            -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DATE = "2026-12-10"
local STEP = "zone4_16"
local NOM_SAUVEGARDE = "zone4_16_interieurs"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local MAGASINS = { { nom = "GAB_Magasin_Nord", label = "MAMMOTH MART (Nord)", style = "N" }, { nom = "GAB_Magasin_Sud", label = "REX & CO. (Sud)", style = "S" } }
local FACADE_Z = 120                 -- plan de la facade : z = signe * (120 + profondeur d)
local F0_SOL = 0.45
local DEMI = 56.25                   -- demi-largeur de la salle
local D_MIN, D_MAX = 1.5, 159.0      -- profondeur de la salle (facade interieure a 1,5, fond a 159) : 157,5
local ROW1_U = { -30, -15, 0, 15, 30 }          -- ShelfSlot_01..05 (non touches) : u = decalage en x par rapport au centre de la vitre
local ROW1_D = 9
local ROW2_U = { -22.5, -7.5, 7.5, 22.5, 37.5 } -- ShelfSlot_06..10 apres descente : decales de 7,5 par rapport au 1er rang
local ROW2_D = 22
local ROW1_Y = F0_SOL + 2.2          -- REGLE COMMUNE (navire de la zone 2, zone2_navire_salle_pirate : 6 plots a 2,2 et 4 plots a 3,05 au-dessus du sol, 10 presentoirs) :
local ROW2_Y = F0_SOL + 3.05         -- dessus des presentoirs = 2,2 (1er rang, devant) et 3,05 (2e rang, derriere) au-dessus du sol ; limite L-671 : 8
local MAX_HAUT = 8.0                 -- un colis est a 8 studs au plus au-dessus du sol
local LANTERNES = { { "Lanterne_G", "Lanterne_Corde_G", -34 }, { "Lanterne_D", "Lanterne_Corde_D", 34 } }   -- deplacees (rien d'ajoute) a u = +-34, d = 15 : entre les 2 rangs, hors de la vue des caisses
local LANTERNE_D = 15
local GARDER_DANS_SALLE = { Lanterne_G = true, Lanterne_D = true, Lanterne_Corde_G = true, Lanterne_Corde_D = true }
local TRI_BLOC, TRI_CYL, TRI_BOULE, TRI_COIN = 12, 100, 250, 8
local TRI_MAILLAGE_SALLE = { N = 54, S = 79 }   -- ENV_Z4_<...>_CoqueInterieur (MAP-016) : seul maillage a l'interieur

-- ===================================================================================================================================================================
-- GEOMETRIE PURE (aucune API Roblox : peut etre lancee avec luau.exe pour mesurer les empreintes et dessiner les rendus Blender)
-- Chaque piece : { n, shape = "Block"|"Cylinder"|"Ball", c = {u, y, d}, s = {sx, sy, sz}, r = matrice 3x3 (9 nombres, a plat), col = "#RRGGBB", mat, coll }
-- Repere local d'un magasin : u = x - XC (vers l'est, la porte est a +49), y = hauteur au-dessus de la rue, d = profondeur depuis le plan de la facade ; le Sud est le Nord miroite en z (sg = -1).
-- <<GEO
local F0 = 0.45          -- dessus du sol de la salle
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
	-- bloc : taille (sx, sy, sz), centre (cu, cy, cd), couleur, matiere, rotations en degres (yaw = autour de y)
	function b.blk(sx, sy, sz, cu, cy, cd, col, mat, yaw, rxd, rzd, coll)
		add("Block", cu, cy, cd, sx, sy, sz, eul(rxd, yaw, rzd), col, mat, coll)
	end
	-- cylindre : axis = "x", "y" (debout) ou "z" ; len = longueur sur l'axe, dia = diametre
	function b.cyl(axis, len, dia, cu, cy, cd, col, mat, coll)
		local r = (axis == "y") and mrz(90) or ((axis == "z") and mry(90) or eul(0, 0, 0))
		add("Cylinder", cu, cy, cd, len, dia, dia, r, col, mat, coll)
	end
	function b.ball(dx, dy, dz, cu, cy, cd, col, mat) add("Ball", cu, cy, cd, dx, dy, dz, eul(0, 0, 0), col, mat, false) end
	-- poutre entre deux points {u, y, d}, section carree t (le bloc est symetrique : le miroir du Sud est exact)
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
	function b.count() return n end
	return b
end

-- palettes (gris chauds seulement : R > G > B) : Nord = ocre, peau, bois ; Sud = os clair, sable, roche
local PAL = {
	N = {
		roche = "#8C7B66", rocheC = "#A8957A", rocheD = "#B9A685", rocheF = "#6E5E4C",
		bois = "#8A5A2B", boisC = "#A8763C", boisF = "#5C3E28", os = "#EBDCB4", osC = "#FDEFC8", osF = "#CDB88E",
		peau = "#B55420", peauC = "#D8742A", cuir = "#9A5527", corde = "#B79B6A", argile = "#B8703C", argileF = "#8C5028",
		sable = "#D9B88A", sableF = "#BF9A6A", ocre = "#C98B4A", ocreF = "#A8672F", noir = "#3B2A1A",
	},
	S = {
		roche = "#9A8A70", rocheC = "#B5A486", rocheD = "#C8B792", rocheF = "#76664F",
		bois = "#8A5A2B", boisC = "#A8763C", boisF = "#5C3E28", os = "#F2E6C4", osC = "#FFF3D6", osF = "#D6C49A",
		peau = "#A8672F", peauC = "#C98B4A", cuir = "#8A5A2B", corde = "#B79B6A", argile = "#B8703C", argileF = "#8C5028",
		sable = "#DCC08F", sableF = "#C4A574", ocre = "#C98B4A", ocreF = "#A8672F", noir = "#3B2A1A",
	},
}

-- ---- presentoirs : (b, T, P, v) ; T = hauteur du dessus (= hauteur du ShelfSlot), P = palette, v = 1 ou 2 (variante). Origine locale = le ShelfSlot ; largeur <= 7, profondeur <= 4,8.
local K = {}

-- pierre plate sur rocher
function K.rocher(b, T, P, v)
	local h = T - F0
	local s = (v == 2) and -1 or 1
	local plate = 0.4
	local h1, h2 = 0.42 * h, 0.30 * h
	local h3 = h - h1 - h2 - plate
	local y = F0
	b.blk(5.6, h1, 3.9, 0, y + h1 / 2, 0, P.roche, "Slate", 6 * s, 0, 0, true)
	y += h1
	b.blk(4.9, h2, 3.5, 0.2 * s, y + h2 / 2, 0.1, P.rocheC, "Slate", -12 * s)
	y += h2
	b.blk(4.2, h3, 3.2, -0.2 * s, y + h3 / 2, -0.1, P.roche, "Slate", 17 * s)
	y += h3
	b.blk(5.8, plate, 4.2, 0, y + plate / 2, 0, P.rocheD, "Sandstone", 4 * s)
	b.blk(1.1, 0.7, 0.9, 2.7 * s, F0 + 0.35, -1.8, P.rocheF, "Slate", 33)
	b.blk(0.8, 0.5, 0.7, -2.7 * s, F0 + 0.25, 1.4, P.roche, "Slate", -21)
end

-- rondins lies (5 troncs debout, cordes, plateau de planches)
function K.rondins(b, T, P, v)
	local h = T - F0
	local L = h - 0.5
	local cols = (v == 2) and { P.boisC, P.bois } or { P.bois, P.boisC }
	local front = { -2.5, 0, 2.5 }
	for i, u in front do b.cyl("y", L - 0.1 * (i % 2), 1.6, u, F0 + (L - 0.1 * (i % 2)) / 2, -1.2, cols[(i % 2) + 1], "Wood", i == 2) end
	b.cyl("y", L - 0.15, 1.5, -1.25, F0 + (L - 0.15) / 2, 0.8, cols[2], "Wood")
	b.cyl("y", L - 0.05, 1.5, 1.25, F0 + (L - 0.05) / 2, 0.8, cols[1], "Wood")
	b.blk(6.9, 0.35, 0.35, 0, F0 + 0.28 * h, -2.0, P.corde, "Fabric", 1)
	b.blk(6.9, 0.35, 0.35, 0, F0 + 0.62 * h, -2.0, P.corde, "Fabric", -1)
	b.blk(6.8, 0.5, 4.4, 0, T - 0.25, -0.2, P.boisC, "WoodPlanks", 3)
end

-- peau tendue sur cadre de bois
function K.peau(b, T, P, v)
	local h = T - F0
	local hp = 0.28
	local railTop = T - hp
	for _, u in { -2.9, 2.9 } do
		for _, d in { -1.8, 1.8 } do
			b.blk(0.8, h - hp - 0.45, 0.8, u, F0 + (h - hp - 0.45) / 2, d, P.bois, "Wood", 3, 0, 0, true)
		end
	end
	b.blk(6.0, 0.45, 0.5, 0, railTop - 0.225, -1.8, P.boisF, "Wood", 2)
	b.blk(6.0, 0.45, 0.5, 0, railTop - 0.225, 1.8, P.boisF, "Wood", -2)
	b.blk(5.0, 0.35, 0.4, 0, F0 + 0.28 * h, -1.8, P.boisF, "Wood", 1)
	b.blk(6.5, hp, 4.5, 0, T - hp / 2, 0, (v == 2) and P.peauC or P.peau, "Fabric", 3)
	for _, u in { -2.95, 2.95 } do
		for _, d in { -2.0, 2.0 } do b.blk(0.5, 0.4, 0.5, u, T + 0.05, d, P.corde, "Fabric", 20) end
	end
end

-- treteau d'os (deux X d'os croises, os en travers, planches dessus)
function K.treteau(b, T, P, v)
	local top = T - 0.5
	b.blk(5.8, 0.9, 1.0, 0, top - 0.45, 0, P.os, "SmoothPlastic", 1)
	for _, u in { -2.7, 2.7 } do b.blk(1.2, 1.3, 1.2, u, top - 0.45, 0, P.osC, "SmoothPlastic", 30) end
	b.blk(6.2, 0.5, 3.8, 0, T - 0.25, 0, P.boisC, "WoodPlanks", 2)
	for _, e in { -1.9, 1.9 } do
		b.beam({ e - 1.2, F0 + 0.4, 0 }, { e + 1.2, top - 0.7, 0 }, 0.9, P.os, "SmoothPlastic", 0.2)
		b.beam({ e + 1.2, F0 + 0.4, 0 }, { e - 1.2, top - 0.7, 0 }, 0.9, P.osF, "SmoothPlastic", 0.2)
		b.blk(1.2, 0.4, 1.2, e, (F0 + top) / 2 - 0.2, 0, P.corde, "Fabric", 45)
	end
end

-- tour de jarres d'argile
function K.jarres(b, T, P, v)
	local h = T - F0
	local hh = h - 0.5
	local hs = { 0.20 * hh, 0.32 * hh, 0.26 * hh, 0.22 * hh }
	local ds = { 4.0, 4.8, 4.4, 3.4 }
	local cols = (v == 2) and { P.argileF, P.argile, P.argileF, P.argile } or { P.argile, P.argileF, P.argile, P.argileF }
	local y = F0
	for i = 1, 4 do
		b.cyl("y", hs[i], ds[i], 0, y + hs[i] / 2, 0, cols[i], "SmoothPlastic", i == 2)
		y += hs[i]
	end
	b.cyl("y", 0.3, 5.0, 0, F0 + hs[1] + 0.9, 0, P.ocreF, "SmoothPlastic")
	b.cyl("y", 0.5, 5.2, 0, T - 0.25, 0, P.sableF, "SmoothPlastic")
end

-- trepied de bois, plateau dessus
function K.trepied(b, T, P, v)
	local top = T - 0.5
	local s = (v == 2) and -1 or 1
	local base = { { 0, -2.1 }, { -2.0 * s, 1.3 }, { 2.0 * s, 1.3 } }
	local tp = { { 0, -0.5 }, { -0.6 * s, 0.5 }, { 0.6 * s, 0.5 } }
	for i = 1, 3 do
		b.beam({ base[i][1], F0 + 0.5, base[i][2] }, { tp[i][1], top - 0.1, tp[i][2] }, 0.8, (i == 1) and P.bois or P.boisC, "Wood", 0.2)
		b.blk(1.3, 0.8, 1.3, base[i][1], F0 + 0.4, base[i][2], P.rocheC, "Slate", 20 + 25 * i)
	end
	b.blk(1.7, 0.4, 1.7, 0, top - 1.0, 0.1, P.corde, "Fabric", 45)
	b.blk(5.2, 0.5, 4.4, 0, T - 0.25, 0, P.boisC, "WoodPlanks", 6 * s)
end

-- defenses couchees (2 defenses courbes, pointes relevees) qui portent une dalle d'os
function K.defenses(b, T, P, v)
	local top = T - 0.5
	local us = { -3.2, -1.6, 0, 1.6, 3.2 }
	local ys = { top - 0.45, top - 0.75, top - 0.95, top - 0.75, top - 0.45 }
	for _, d in { -1.1, 1.1 } do
		for i = 1, 4 do b.beam({ us[i], ys[i], d }, { us[i + 1], ys[i + 1], d }, 0.9, (d < 0) and P.osC or P.os, "SmoothPlastic", 0.25) end
	end
	b.blk(1.3, 0.5, 2.8, 0, F0 + 0.25, 0, P.rocheC, "Slate", 8, 0, 0, true)
	b.blk(5.8, 0.5, 4.0, 0, T - 0.25, 0, P.osC, "SmoothPlastic", 2)
end

-- strates : couches de sediments empilees, un os pris dans la roche
function K.strates(b, T, P, v)
	local h = T - F0
	local n = 5
	local lh = h / n
	local cols = (v == 2) and { P.sableF, P.ocreF, P.sable, P.peauC, P.ocre } or { P.sable, P.ocre, P.sableF, P.peauC, P.ocreF }
	local ws = { 6.2, 5.8, 6.3, 5.7, 6.0 }
	local ds = { 4.2, 4.4, 4.0, 4.4, 4.2 }
	local ys = { 3, -4, 5, -3, 4 }
	for i = 1, n do
		b.blk(ws[i], lh, ds[i], 0.15 * ((i % 2 == 0) and 1 or -1), F0 + lh * (i - 0.5), 0, cols[i], "Sandstone", ys[i], 0, 0, i == 1)
	end
	b.beam({ -1.8, F0 + h * 0.5, -2.3 }, { 1.6, F0 + h * 0.5 + 0.4, -2.3 }, 0.5, P.osC, "SmoothPlastic", 0.2)
end

-- vertebres de dinosaure empilees (2 disques et une entretoise d'os), epines sur les cotes
function K.vertebres(b, T, P, v)
	local h = T - F0
	local dh = 0.95
	local sh = h - 2 * dh
	b.cyl("y", dh, 5.2, 0, F0 + dh / 2, 0, P.osC, "SmoothPlastic", true)
	b.cyl("y", sh, 3.4, 0, F0 + dh + sh / 2, 0, P.osF, "SmoothPlastic")
	b.cyl("y", dh, 5.2, 0, T - dh / 2, 0, P.os, "SmoothPlastic")
	local s = (v == 2) and -1 or 1
	b.beam({ 2.2 * s, T - 0.3, 0 }, { 3.2 * s, T + 1.2, 0 }, 0.6, P.os, "SmoothPlastic", 0.2)
	b.beam({ -2.2 * s, T - 0.3, 0 }, { -3.1 * s, T + 0.9, 0 }, 0.6, P.os, "SmoothPlastic", 0.2)
end

-- arche de cotes derriere la caisse, sur un socle de pierre
function K.cotes(b, T, P, v)
	local h = T - F0
	b.blk(5.2, h - 0.5, 3.6, 0, F0 + (h - 0.5) / 2, 0.2, (v == 2) and P.sable or P.rocheC, "Sandstone", 3, 0, 0, true)
	b.blk(5.8, 0.5, 4.0, 0, T - 0.25, 0.2, P.rocheD, "Sandstone", 2)
	local pts = {}
	for i = 0, 6 do
		local a = math.pi * (1 - i / 6)
		pts[#pts + 1] = { 2.5 * math.cos(a), T + 4.2 * math.sin(a) + ((i == 0 or i == 6) and 0.1 or 0), 1.9 }
	end
	for i = 1, 6 do b.beam(pts[i], pts[i + 1], 0.75, P.os, "SmoothPlastic", 0.2) end
end

-- nid d'oeufs sur une colonne de rochers (bord ouvert vers la vitre)
function K.nid(b, T, P, v)
	local h = T - F0
	local hh = h - 0.5
	local y = F0
	local hs = { 0.45 * hh, 0.30 * hh, 0.25 * hh }
	local ws = { 5.4, 4.6, 4.0 }
	local ds = { 4.2, 3.8, 3.4 }
	local ys = { 7, -10, 15 }
	for i = 1, 3 do
		b.blk(ws[i], hs[i], ds[i], 0.15 * i, y + hs[i] / 2, 0, (i == 2) and P.rocheC or P.roche, "Slate", ys[i], 0, 0, i == 1)
		y += hs[i]
	end
	b.blk(5.2, 0.5, 4.4, 0, T - 0.25, 0, P.sableF, "Fabric", 8)
	-- bord du nid : seulement le fond et les cotes (rien devant la caisse)
	local pts = { { -2.5, 0.3 }, { -2.0, 1.6 }, { -0.8, 2.2 }, { 0.8, 2.2 }, { 2.0, 1.6 }, { 2.5, 0.3 } }
	for i = 1, 5 do
		b.beam({ pts[i][1], T + 0.25, pts[i][2] }, { pts[i + 1][1], T + 0.25, pts[i + 1][2] }, 0.45, P.boisF, "Wood", 0.3)
	end
	local s = (v == 2) and -1 or 1
	b.ball(1.1, 1.5, 1.1, 1.9 * s, T + 0.78, 0.7, P.osC, "SmoothPlastic")
	b.ball(1.0, 1.4, 1.0, -1.8 * s, T + 0.72, 0.9, P.os, "SmoothPlastic")
	b.ball(1.0, 1.4, 1.0, 0.1, T + 0.72, 1.55, P.osC, "SmoothPlastic")
end

-- ---- ambiance le long des murs (jamais entre la vitre et les presentoirs, centre libre) : (b, cote, d, P, style)
local function peauMurale(b, side, d, y0, P, style, k)
	local u = side * (DEMI - 0.6)
	if style == "N" then
		local cols = { P.peau, P.cuir, P.peauC, P.cuir }
		b.blk(0.35, 6.4, 4.6, u, y0 + 3.2, d, cols[(k % 4) + 1], "Fabric", 0, 0, (k % 2 == 0) and 2 or -2)
		b.blk(0.55, 0.5, 5.4, side * (DEMI - 0.7), y0 + 6.55, d, P.os, "SmoothPlastic", 0, 0, 0)
		b.blk(0.55, 0.5, 5.4, side * (DEMI - 0.7), y0 - 0.1, d, P.os, "SmoothPlastic", 0, 0, 0)
	else
		local cols = { P.sableF, P.ocre, P.peau }
		for i = 1, 3 do b.blk(0.5, 2.1, 4.6 - 0.3 * i, side * (DEMI - 0.8), y0 + 1.05 + 2.1 * (i - 1), d + 0.1 * i * side, cols[((i + k) % 3) + 1], "Sandstone", 0, 0, 0) end
		b.beam({ side * (DEMI - 1.1), y0 + 2.4, d - 1.6 }, { side * (DEMI - 1.1), y0 + 3.0, d + 1.6 }, 0.4, P.osC, "SmoothPlastic", 0.2)
	end
end
local function jarreMur(b, side, d, P, style)
	local u = side * (DEMI - 3.0)
	if style == "N" then
		b.cyl("y", 3.0, 2.6, u, F0 + 1.5, d, P.argile, "SmoothPlastic")
		b.cyl("y", 0.35, 3.0, u, F0 + 3.15, d, P.argileF, "SmoothPlastic")
	else
		b.blk(2.6, 2.2, 2.6, u, F0 + 1.1, d, P.boisC, "WoodPlanks", 12)
		b.blk(2.0, 0.6, 2.0, u, F0 + 2.4, d, P.sable, "Sandstone", -8)
		b.beam({ u - 0.6, F0 + 2.6, d }, { u + 0.8, F0 + 3.2, d + 0.5 }, 0.4, P.osC, "SmoothPlastic", 0.2)
	end
end
local function cairnMur(b, side, d, P)
	local u = side * (DEMI - 3.2)
	b.blk(3.8, 1.5, 3.2, u, F0 + 0.75, d, P.roche, "Slate", 14)
	b.blk(2.8, 1.2, 2.4, u + 0.1, F0 + 2.1, d, P.rocheC, "Slate", -20)
	b.blk(1.7, 1.0, 1.5, u, F0 + 3.2, d, P.rocheD, "Slate", 35)
end
local function osMur(b, side, d, P)
	local u = side * (DEMI - 3.0)
	b.beam({ u - 1.7, F0 + 0.5, d - 0.6 }, { u + 1.7, F0 + 0.6, d + 0.5 }, 0.7, P.os, "SmoothPlastic", 0.5)
	b.beam({ u - 1.0, F0 + 0.5, d + 1.4 }, { u + 1.2, F0 + 1.2, d - 1.2 }, 0.6, P.osC, "SmoothPlastic", 0.5)
	b.blk(1.3, 1.1, 1.3, u + 1.9, F0 + 0.55, d + 0.5, P.osF, "SmoothPlastic", 40)
end
local function torche(b, u, d, P, h)
	b.blk(0.7, h, 0.7, u, F0 + h / 2, d, P.boisF, "Wood", 10)
	b.blk(1.3, 1.1, 1.3, u, F0 + h + 0.45, d, P.noir, "Slate", 25)
	b.blk(1.0, 0.35, 1.0, u, F0 + h - 0.9, d, P.corde, "Fabric", 45)
end

-- ambiance de tout le magasin (origine = centre de la vitre, d depuis le plan de la facade)
local function ambiance(emit, style)
	local P = PAL[style]
	local k = 0
	-- peaux (Nord) ou panneaux de strates (Sud) sur les 2 murs de cote, a partir de d = 36 (la porte et l'allee du vigile restent libres)
	for _, side in { -1, 1 } do
		for i, d in { 36, 68, 100, 132 } do
			k += 1
			local b = newBuilder(emit, ("Ambi%02d_%s"):format(k, style == "N" and "Peau" or "Strate"))
			peauMurale(b, side, d, 5.0, P, style, k)
		end
	end
	local plan = {
		{ -1, 52, "jarre" }, { -1, 84, "cairn" }, { -1, 116, "os" }, { 1, 52, "cairn" }, { 1, 84, "jarre" }, { 1, 116, "os" },
	}
	for _, e in plan do
		k += 1
		local b = newBuilder(emit, ("Ambi%02d_%s"):format(k, e[3] == "jarre" and (style == "N" and "Jarre" or "Caisse") or (e[3] == "cairn" and "Cairn" or "Os")))
		if e[3] == "jarre" then jarreMur(b, e[1], e[2], P, style) elseif e[3] == "cairn" then cairnMur(b, e[1], e[2], P) else osMur(b, e[1], e[2], P) end
	end
	-- mur du fond : une grande peau (ou une grande strate) et deux torches eteintes
	k += 1
	local b = newBuilder(emit, ("Ambi%02d_Fond"):format(k))
	if style == "N" then
		b.blk(22, 10.5, 0.35, 0, 11.4, D_MAX - 0.7, P.cuir, "Fabric", 0, 0, 1)
		b.blk(23, 0.55, 0.55, 0, 16.9, D_MAX - 0.8, P.os, "SmoothPlastic", 0)
		b.blk(23, 0.55, 0.55, 0, 5.9, D_MAX - 0.8, P.os, "SmoothPlastic", 0)
	else
		for i, c in { P.sableF, P.ocre, P.peau } do b.blk(22 - 1.5 * i, 3.5, 0.5, 0, 6.0 + 3.5 * (i - 1) + 1.75, D_MAX - 0.8, c, "Sandstone", 0) end
		b.beam({ -8, 9.0, D_MAX - 1.2 }, { 7, 9.6, D_MAX - 1.2 }, 0.6, P.osC, "SmoothPlastic", 0.3)
	end
	for _, u in { -16, 16 } do
		k += 1
		local bt = newBuilder(emit, ("Ambi%02d_Torche"):format(k))
		torche(bt, u, D_MAX - 1.2, P, 4.6)
	end
	for _, u in { -50, 50 } do
		k += 1
		local bt = newBuilder(emit, ("Ambi%02d_Cairn"):format(k))
		cairnMur(bt, (u < 0) and -1 or 1, D_MAX - 3.2, P)
	end
end

-- coque interieure BOUCHEE (Mammouth seulement : on voyait l'exterieur par des trous dans les murs et le toit) : dalles opaques de 0,2 collees aux faces interieures de la salle
-- (flancs, fond, plafond, facade sauf vitre et porte), a la couleur de CoqueInterieur, plus un panneau sombre au-dessus du plafond derriere la partie haute de la vitre.
local COQUE_COL = "#7A5A3C"
local function coqueBouchee(emit)
	local b = newBuilder(emit, "Coque_Bouche")
	local t, H, y0 = 0.2, 23.85 - F0, F0
	local cy = F0 + H / 2
	local W = 2 * (DEMI - 0.22)
	local function bl(sx, sy, sz, cu, cyy, cd) b.blk(sx, sy, sz, cu, cyy, cd, COQUE_COL, "SmoothPlastic", 0) end
	bl(t, H, D_MAX - D_MIN, -(DEMI - 0.12), cy, (D_MIN + D_MAX) / 2)
	bl(t, H, D_MAX - D_MIN, DEMI - 0.12, cy, (D_MIN + D_MAX) / 2)
	bl(W, H, t, 0, cy, D_MAX - 0.12)
	bl(W, t, D_MAX - D_MIN, 0, 23.85 - 0.12, (D_MIN + D_MAX) / 2)
	local df = D_MIN + 0.12
	bl(56.03 - 38.5, H, t, -(56.03 + 38.5) / 2, cy, df)                 -- facade a gauche de la vitre
	bl(44.5 - 38.5, H, t, (44.5 + 38.5) / 2, cy, df)                    -- entre la vitre et la porte
	bl(53.5 - 44.5, 23.85 - 14.9, t, 49, (23.85 + 14.9) / 2, df)         -- au-dessus de la porte (la porte, elle, reste libre)
	bl(56.03 - 53.5, H, t, (56.03 + 53.5) / 2, cy, df)                  -- apres la porte
	bl(77, 1.037 - F0, t, 0, (F0 + 1.037) / 2, df)                      -- sous la vitre
	bl(76.9, 35.04 - 23.85, 0.3, 0, (23.85 + 35.04) / 2, D_MIN + 0.3)   -- au-dessus du plafond, derriere la vitre haute
end

-- plan des presentoirs : 1er rang (ShelfSlot_01..05), 2e rang (06..10)
local PLAN = {
	N = { "rocher", "rondins", "peau", "treteau", "jarres", "trepied", "defenses", "rondins", "peau", "rocher" },
	S = { "strates", "vertebres", "cotes", "nid", "rocher", "treteau", "strates", "vertebres", "cotes", "nid" },
}
local VAR = { N = { 1, 1, 1, 1, 1, 1, 1, 2, 2, 2 }, S = { 1, 1, 1, 1, 2, 2, 2, 2, 2, 2 } }
local NOMS = { rocher = "Rocher", rondins = "Rondins", peau = "PeauTendue", treteau = "TreteauOs", jarres = "Jarres", trepied = "Trepied", defenses = "LyreDefenses", strates = "Strates", vertebres = "Vertebres", cotes = "ArcheCotes", nid = "NidOeufs" }
local function presentoir(emit, style, k, T, u0, d0)
	local kind = PLAN[style][k]
	local b = newBuilder(function(sp) sp.c[1] += u0; sp.c[3] += d0; emit(sp) end, ("Pres%02d_%s"):format(k, NOMS[kind]))
	K[kind](b, T, PAL[style], VAR[style][k])
	return kind, b.count()
end
-- GEO>>

-- ===================================================================================================================================================================
-- COUCHE ROBLOX
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z4 16] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local RS = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
note(("[Z4 16] interieurs de la zone 4 : %s, %s"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))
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
local function cheminVersInstance(chemin)
	local cur = pilote
	for part in string.gmatch(chemin, "[^%.]+") do
		cur = cur and cur:FindFirstChild(part)
	end
	return cur
end
if MODE == "RESTAURER" then
	local mb = SS:FindFirstChild("MapBackups")
	local bk, bt = nil, -1
	if mb then
		for _, fo in mb:GetChildren() do
			if fo:GetAttribute("Etape") == STEP and not fo:GetAttribute("Restaure") and (fo:GetAttribute("Horodatage") or 0) > bt then bk, bt = fo, fo:GetAttribute("Horodatage") or 0 end
		end
	end
	if not bk then note("ARRET : aucune sauvegarde zone4_16 non restauree dans ServerStorage/MapBackups."); return fin() end
	local total = 0
	for _, fo in bk:GetChildren() do total += #fo:GetChildren() end
	note(("sauvegarde choisie : MapBackups/%s (%d pieces rangees)."):format(bk.Name, total))
	if DRY_RUN then
		note("[Z4 16] DRY_RUN termine : la restauration remettrait les pieces rangees a leur OrigParent, les lanternes et les ShelfSlot_06..10 a leur OrigCFrame, et retirerait Interieur_Z4.")
		return fin()
	end
	CS:SetWaypoint("zone4_16 restaurer debut")
	local n = 0
	for _, fo in bk:GetChildren() do
		for _, p in fo:GetChildren() do
			local dest = cheminVersInstance(p:GetAttribute("OrigParent") or "")
			if dest then p:SetAttribute("OrigParent", nil); p.Parent = dest; n += 1 end
		end
	end
	for _, s in stores do
		local it = s.m:FindFirstChild("Interieur_Z4")
		if it then it:Destroy() end
		for _, d in s.m:GetDescendants() do
			local o = d:GetAttribute("OrigCFrame")
			if o and typeof(o) == "CFrame" and (d:IsA("Attachment") or (d:IsA("BasePart") and GARDER_DANS_SALLE[d.Name])) then
				if d:IsA("Attachment") then d.WorldCFrame = o else d.CFrame = o end
				d:SetAttribute("OrigCFrame", nil)
			end
		end
	end
	bk:SetAttribute("Restaure", true)
	CS:SetWaypoint("zone4_16 restaurer fin")
	note(("[Z4 16] RESTAURATION terminee : %d pieces remises, lanternes et emplacements revenus, presentoirs retires (la sauvegarde reste, marquee Restaure)."):format(n))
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
	if s.salle then excl[#excl + 1] = s.salle end        -- le mobilier du gabarit (range par le script) ne compte pas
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

-- 4 bis) fuites : rayons de l'interieur vers les murs et le plafond sur la coque bouchee (Mammouth) : 0 rayon vers le ciel ou l'exterieur hors vitre et porte
local function fuites(s, dossier)
	local pieces = {}
	for _, p in dossier:GetDescendants() do if p:IsA("BasePart") and p.Name:sub(1, 12) == "Coque_Bouche" then pieces[#pieces + 1] = p end end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = pieces
	rp.RespectCanCollide = false
	local n, fuite, vitre, noms = 0, 0, 0, {}
	for _, o in { { 0, 10, 40 }, { -30, 18, 120 }, { 30, 6, 80 }, { 45, 5, 100 }, { -45, 12, 20 } } do
		local O = pos(s, o[1], o[2], o[3])
		for az = 0, 359, 10 do
			for el = -80, 80, 20 do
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
	return n, fuite, vitre, noms, #pieces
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
		if p:IsA("BasePart") and not p:IsDescendantOf(folderNeuf) and not (s.salle and p:IsDescendantOf(s.salle) and not GARDER_DANS_SALLE[p.Name]) and axisOk(p) and p.Transparency < 0.95 and p.Name:sub(1, 5) ~= "Shard" then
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
-- DRY_RUN et ECRITURE : meme chemin ; l'ecriture range le gabarit, deplace les lanternes et les emplacements, et garde les presentoirs.
local bk
local temp
if DRY_RUN then
	temp = Instance.new("Folder"); temp.Name = "_TMP_zone4_16"; temp.Parent = workspace
else
	CS:SetWaypoint("zone4_16 debut")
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
	-- a) rangement du gabarit (ecriture seulement)
	local rangees = 0
	if not DRY_RUN and s.salle then
		local rg = Instance.new("Folder"); rg.Name = nm .. "_Salle_retiree"; rg.Parent = bk
		for _, d in s.salle:GetChildren() do
			if not GARDER_DANS_SALLE[d.Name] then
				d:SetAttribute("OrigParent", PILOTE and (nm .. ".Salle"))
				d.Parent = rg
				rangees += 1
			end
		end
	end
	-- b) lanternes deplacees (rien d'ajoute)
	if not DRY_RUN and s.salle then
		for _, l in LANTERNES do
			for _, nom in { l[1], l[2] } do
				local p = s.salle:FindFirstChild(nom)
				if p and p:IsA("BasePart") then
					if p:GetAttribute("OrigCFrame") == nil then p:SetAttribute("OrigCFrame", p.CFrame) end
					local cible = pos(s, l[3], p.Position.Y, LANTERNE_D)
					p.CFrame = p.CFrame + (cible - p.Position)
				end
			end
		end
	end
	-- c) emplacements 06..10 descendus (position seulement)
	if not DRY_RUN then
		for i = 1, 10 do
			local a = s.slots[i]
			local w = slotTarget(s, i)
			if (a.WorldPosition - w).Magnitude > 0.01 then
				if a:GetAttribute("OrigCFrame") == nil then a:SetAttribute("OrigCFrame", a.WorldCFrame) end
				bk:SetAttribute(("OrigCFrame_%s_%s"):format(nm, a.Name), a.WorldCFrame)
				a.CFrame = s.floor.CFrame:ToObjectSpace(CFrame.new(w) * a.WorldCFrame.Rotation)
				deplaces[#deplaces + 1] = nm .. "." .. a.Name
			end
		end
	end
	-- d) presentoirs
	local parent
	if DRY_RUN then
		parent = Instance.new("Folder"); parent.Name = nm; parent.Parent = temp
	else
		local ancien = s.m:FindFirstChild("Interieur_Z4")
		if ancien then ancien:Destroy() end
		parent = Instance.new("Folder"); parent.Name = "Interieur_Z4"; parent.Parent = s.m
	end
	fabrique(s, parent)
	s.parent = parent
	s.rangees = rangees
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
		if larg > 7.6 then bad(("presentoir %02d (%s) large de %s (> 7,6)"):format(k, g.kind, f(larg))) end
		if prof > 5.3 then bad(("presentoir %02d (%s) profond de %s (> 5,3)"):format(k, g.kind, f(prof))) end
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
	if not DRY_RUN then for i = 1, 10 do attendu[#attendu + 1] = ("ShelfSlot_%02d"):format(i) end end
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
		note(("coque bouchee : %d dalles ; %d rayons de l'interieur vers murs et plafond : %d fuite(s) hors vitre et porte, %d sortent par le verre ou la porte %s"):format(np, n, fu, vi, #nn > 0 and ("(" .. table.concat(nn, " ; ") .. ")") or ""))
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
		if p:IsA("BasePart") then
			local d = math.abs(p.Position.Z) - FACADE_Z
			local _, _, _, _, d0 = aabb({ r = { p.CFrame.RightVector.X, p.CFrame.UpVector.X, p.CFrame.LookVector.X, p.CFrame.RightVector.Y, p.CFrame.UpVector.Y, p.CFrame.LookVector.Y, p.CFrame.RightVector.Z, p.CFrame.UpVector.Z, p.CFrame.LookVector.Z }, s = { p.Size.X, p.Size.Y, p.Size.Z }, c = { 0, 0, d } })
			if d0 < 5.5 and math.abs(p.Position.X - s.XC) < 40 then devant += 1 end
		end
	end
	note(("rien entre la vitre et les presentoirs : %d piece(s) a moins de 5,5 studs derriere la facade dans la largeur de la vitre (0 attendu ; le plus proche presentoir est a 6,5)"):format(devant))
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
	note(("[Z4 16] DRY_RUN termine : rien n'est ecrit (dossier temporaire detruit). %s"):format(#ecarts == 0 and "Aucun ecart : l'ecriture peut partir." or (#ecarts .. " ecart(s) a regarder avant l'ecriture.")))
else
	bk:SetAttribute("Deplaces", table.concat(deplaces, ","))
	CS:SetWaypoint("zone4_16 fin")
	local nr = 0
	for _, s in stores do nr += s.rangees end
	note(("[Z4 16] ECRITURE terminee : %d pieces du gabarit rangees dans MapBackups/%s, %d emplacements descendus (%s), %d lanternes deplacees, presentoirs dans <magasin>/Interieur_Z4. %s"):format(nr, bk.Name, #deplaces, table.concat(deplaces, " "), 4, #ecarts == 0 and "Controles : aucun ecart." or (#ecarts .. " ecart(s) : voir plus haut.")))
end
return fin()

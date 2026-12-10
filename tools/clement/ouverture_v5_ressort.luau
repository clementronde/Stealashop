--[[ VFX-005 v5, essai 3 (chef VFX, 10/12) : le ressort de l'objet, mesuré image par image sur la référence.
Demande de Clément (10/12) : l'objet « fait comme un ressort », il s'étire, se recompacte, se réétire, et le texte monte,
descend et change de taille avec lui. Mesures : StealAShop-Art/References/VFX/Benchmarks/2026-12-09_ouverture_ref_mutation/
analyse/ressort_mesures.md (suivi du contour blanc de l'œuf, 24 i/s, 6 étapes de 9,80 à 15,03 s).

À charger AVANT ouverture_lab_v4.luau (côté client, pendant un Play du LAB) :
  _G.OV4_HAUTEUR_ECRAN : hauteur de l'œuf à l'écran (fraction de la hauteur), mesurée de 9,97 à 14,93 s (lissée sur
    3 images) ; la v4 s'en sert pour placer la caméra, et la pile de textes suit le haut de l'œuf (monte et descend).
  _G.V5R_ETIREMENT(t) : écart du rapport hauteur/largeur à la forme au repos (+0,23 = étiré, -0,15 = écrasé). Le pilote
    (ouverture_v5_sequence.luau) garde la hauteur et divise la largeur par (1 + écart) : même rapport que la référence.
  _G.OV4_POIDS(t), _G.OV4_SEUILS_PALIERS : paliers de poids (le compteur bute sur 99 et 999, puis 100 et 1 000
    claquent), lus par la v4 ; _G.V5R_PALIER(t), _G.V5R_HAUTEUR(t) et _G.V5R_PALIERS : vibration, écrasement, gel
    et gerbe, lus par le pilote (essai 4 ; l'essai 3 avait _G.V5R_TENSION).
Rien n'est enregistré : tout disparaît à l'arrêt du Play.
]]

_G.OV4_HAUTEUR_ECRAN = {
	{ 5.667, 0.0980 }, { 6.267, 0.0880 }, { 7.200, 0.0700 }, { 8.467, 0.0680 }, { 8.600, 0.0480 }, { 8.767, 0.0480 },
	{ 9.167, 0.0840 }, { 9.767, 0.0960 }, { 9.967, 0.1160 }, { 10.009, 0.1186 }, { 10.050, 0.1228 }, { 10.092, 0.1257 },
	{ 10.134, 0.1261 }, { 10.175, 0.1248 }, { 10.217, 0.1218 }, { 10.259, 0.1159 }, { 10.300, 0.1089 }, { 10.342, 0.1049 },
	{ 10.384, 0.1034 }, { 10.425, 0.1032 }, { 10.467, 0.1049 }, { 10.509, 0.1078 }, { 10.550, 0.1106 }, { 10.592, 0.1123 },
	{ 10.634, 0.1131 }, { 10.675, 0.1150 }, { 10.717, 0.1193 }, { 10.759, 0.1263 }, { 10.800, 0.1338 }, { 10.842, 0.1398 },
	{ 10.884, 0.1455 }, { 10.925, 0.1515 }, { 10.967, 0.1557 }, { 11.009, 0.1570 }, { 11.050, 0.1559 }, { 11.092, 0.1515 },
	{ 11.134, 0.1454 }, { 11.175, 0.1412 }, { 11.217, 0.1372 }, { 11.259, 0.1335 }, { 11.300, 0.1331 }, { 11.342, 0.1355 },
	{ 11.384, 0.1387 }, { 11.425, 0.1406 }, { 11.467, 0.1408 }, { 11.509, 0.1414 }, { 11.550, 0.1454 }, { 11.592, 0.1534 },
	{ 11.634, 0.1624 }, { 11.675, 0.1701 }, { 11.717, 0.1771 }, { 11.759, 0.1842 }, { 11.800, 0.1900 }, { 11.842, 0.1925 },
	{ 11.884, 0.1923 }, { 11.925, 0.1895 }, { 11.967, 0.1843 }, { 12.009, 0.1782 }, { 12.050, 0.1720 }, { 12.092, 0.1658 },
	{ 12.134, 0.1615 }, { 12.175, 0.1611 }, { 12.217, 0.1642 }, { 12.259, 0.1676 }, { 12.300, 0.1687 }, { 12.342, 0.1679 },
	{ 12.384, 0.1683 }, { 12.425, 0.1735 }, { 12.467, 0.1822 }, { 12.509, 0.1905 }, { 12.550, 0.1997 }, { 12.592, 0.2092 },
	{ 12.634, 0.2163 }, { 12.675, 0.2209 }, { 12.717, 0.2223 }, { 12.759, 0.2210 }, { 12.800, 0.2187 }, { 12.842, 0.2134 },
	{ 12.884, 0.2023 }, { 12.925, 0.1902 }, { 12.967, 0.1829 }, { 13.009, 0.1801 }, { 13.050, 0.1812 }, { 13.092, 0.1851 },
	{ 13.134, 0.1882 }, { 13.175, 0.1889 }, { 13.217, 0.1893 }, { 13.259, 0.1927 }, { 13.300, 0.1991 }, { 13.342, 0.2063 },
	{ 13.384, 0.2139 }, { 13.425, 0.2231 }, { 13.467, 0.2340 }, { 13.509, 0.2444 }, { 13.550, 0.2516 }, { 13.592, 0.2541 },
	{ 13.634, 0.2519 }, { 13.675, 0.2434 }, { 13.717, 0.2297 }, { 13.759, 0.2172 }, { 13.800, 0.2088 }, { 13.842, 0.2033 },
	{ 13.884, 0.2011 }, { 13.925, 0.2027 }, { 13.967, 0.2061 }, { 14.009, 0.2087 }, { 14.050, 0.2088 }, { 14.092, 0.2071 },
	{ 14.134, 0.2055 }, { 14.175, 0.2095 }, { 14.217, 0.2224 }, { 14.259, 0.2372 }, { 14.300, 0.2481 }, { 14.342, 0.2576 },
	{ 14.384, 0.2664 }, { 14.425, 0.2715 }, { 14.467, 0.2722 }, { 14.509, 0.2689 }, { 14.550, 0.2598 }, { 14.592, 0.2472 },
	{ 14.634, 0.2359 }, { 14.675, 0.2255 }, { 14.717, 0.2162 }, { 14.759, 0.2116 }, { 14.800, 0.2125 }, { 14.842, 0.2158 },
	{ 14.884, 0.2182 }, { 14.925, 0.2186 }, { 15.033, 0.2100 }, { 15.500, 0.2400 }, { 15.867, 0.2030 }, { 16.667, 0.2070 },
	{ 17.530, 0.2000 }, { 18.300, 0.2000 }, { 18.600, 0.1680 },
}

-- une étape = une rafale du poids (0,45 s) + un palier ; même forme aux 6 étapes mesurées (écart type 0,03)
local ETAPES = { 9.80, 10.733, 11.567, 12.40, 13.267, 14.167, 15.033 }
local GABARIT = { -- secondes depuis le début de l'étape, écart du rapport hauteur/largeur
	{ 0.00, 0.00 }, { 0.03, 0.10 }, { 0.07, 0.16 }, { 0.13, 0.19 }, { 0.20, 0.23 }, { 0.27, 0.22 }, { 0.33, 0.16 }, { 0.40, 0.06 },
	{ 0.45, 0.00 }, { 0.50, -0.09 }, { 0.57, -0.14 }, { 0.60, -0.15 }, { 0.65, -0.11 }, { 0.70, -0.04 }, { 0.77, -0.02 }, { 0.85, 0.00 },
}
local function lerp(a, b, x)
	return a + (b - a) * x
end
local function courbe(pts, t)
	if t <= pts[1][1] then
		return pts[1][2]
	end
	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]
		if t <= b[1] then
			return lerp(a[2], b[2], (t - a[1]) / (b[1] - a[1]))
		end
	end
	return pts[#pts][2]
end
local GEL = {} -- essai 4 : aux deux paliers de poids, l'étirement repart après le gel de la pose (rempli plus bas)
_G.V5R_ETIREMENT = function(t)
	for i = #ETAPES, 1, -1 do
		local u = t - ETAPES[i]
		if u >= 0 then
			u = math.max(0, u - (GEL[ETAPES[i]] or 0))
			return u <= GABARIT[#GABARIT][1] and courbe(GABARIT, u) or 0
		end
	end
	return 0
end
------------------------------------------------------------------------------- paliers de poids (Clément, 10/12)
-- « il arrive à 100 kg, il passe 99, il vibre un peu, bam, et après 100 avec des particules. Et après, il remonte.
-- Pareil, entre 999 et 1000. » La référence n'a pas ces pauses : son compteur traverse x100, x1 000 000 et
-- x10 000 000 en pleine rafale et ne s'arrête qu'en fin de rafale, sur une valeur quelconque. C'est donc notre ajout.
-- Les deux paliers tombent sur des étapes qui ont déjà un flash (11,567 et 13,267) : la rafale d'avant finit sur 99
-- (puis 999) et y reste ; l'objet vibre de plus en plus fort pendant 0,35 s en se tassant un peu ; puis le chiffre rond
-- claque avec le flash, une gerbe et le ressort, reste 0,17 s, et la montée reprend.
-- Essai 4 (10/12, relecture du DA et avis de ChatGPT, fiche analyse/ressort_chatgpt_2026-12-10.md) : le compteur
-- bloque 0,25 s sur 99 et 0,375 s sur 999 ; l'objet vibre de gauche à droite en sinus piloté par le temps (9 puis 7 Hz),
-- de 50 % à 100 % de l'amplitude (fraction de la hauteur de l'écran : 18 puis 23 px au plus sur une image de 816 px ;
-- essai 3 : 3 à 5 px, jugé trop faible par le DA ; premier tournage de l'essai 4 : 6 à 10 px, encore discret) ;
-- il s'écrase 2 puis 3 images (24 i/s) juste avant le bam, sa pose se fige 1 puis 2 images au bam pendant que le
-- chiffre rond et les particules partent tout de suite, puis l'étirement repart. Chiffre rond tenu 0,17 puis 0,25 s.
local I = 1 / 24
local PALIERS_POIDS = {
	{ t = 11.567, avant = 99, rond = 100, bloc = 0.25, tenu = 0.17, freq = 9, amp = 0.022, ecrase = 2 * I, ecY = 0.05, ecX = 0.03, gel = I },
	{ t = 13.267, avant = 999, rond = 1000, bloc = 0.375, tenu = 0.25, freq = 7, amp = 0.028, ecrase = 3 * I, ecY = 0.09, ecX = 0.06, gel = 2 * I },
}
local P1, P2 = PALIERS_POIDS[1], PALIERS_POIDS[2]
for _, p in PALIERS_POIDS do
	GEL[p.t] = p.gel
end
local RAFALES = { -- début, de, à, durée (courbe en S sur le logarithme, comme la v4)
	{ 10.733, 10, 99, P1.t - P1.bloc - 10.733 }, -- finit sur 99 à 0,25 s du bam
	{ P1.t + P1.tenu, 100, 330, 0.40 },
	{ 12.40, 330, 999, P2.t - P2.bloc - 12.40 }, -- finit sur 999 à 0,375 s du bam
	{ P2.t + P2.tenu, 1000, 1500, 0.40 },
	{ 14.167, 1500, 2200, 0.45 },
	{ 15.033, 2200, 3140, 0.45 }, -- 3 140 kg : KG_FINAL de la v4
}
-- seuils de couleur de la ligne du poids : blanc, vert, jaune (100), orange, rouge (820 → 1 000), rose
_G.OV4_SEUILS_PALIERS = { 0, 10, 100, 250, 1000, 2500 }
_G.OV4_POIDS = function(t)
	if t < RAFALES[1][1] then
		return nil -- montée lente de la v4
	end
	for _, p in PALIERS_POIDS do
		if t >= p.t and t < p.t + p.tenu then
			return p.rond
		end
	end
	for i = #RAFALES, 1, -1 do
		local r = RAFALES[i]
		if t >= r[1] then
			local u = math.clamp((t - r[1]) / r[4], 0, 1)
			local e = (1 - math.cos(math.pi * u)) / 2
			local a, b = math.log(r[2]), math.log(r[3])
			return math.floor(math.exp(a + (b - a) * e) + 0.5)
		end
	end
	return nil
end
_G.V5R_PALIERS = PALIERS_POIDS
-- état d'un palier à l'instant t, lu par le pilote : nil hors des paliers, sinon { phase, p, k }
--   "bloc"   : le compteur bute, l'objet vibre (k de 0,5 à 1, en t²) ;
--   "ecrase" : 2 ou 3 images avant le bam, l'objet s'écrase (k de 0 à 1 en une image et demie au plus), sans vibrer ;
--   "gel"    : 1 ou 2 images au bam, la pose écrasée reste figée (taille comprise).
_G.V5R_PALIER = function(t)
	for _, p in PALIERS_POIDS do
		local debut, ecrase = p.t - p.bloc, p.t - p.ecrase
		if t >= debut and t < ecrase then
			local u = (t - debut) / (ecrase - debut)
			return { phase = "bloc", p = p, k = 0.5 + 0.5 * u * u }
		elseif t >= ecrase and t < p.t then
			return { phase = "ecrase", p = p, k = math.clamp((t - ecrase) / (p.ecrase * 0.5), 0, 1) }
		elseif t >= p.t and t < p.t + p.gel then
			return { phase = "gel", p = p, k = 1 }
		end
	end
	return nil
end
-- hauteur de l'objet à l'écran (table ci-dessus, interpolée) : le pilote s'en sert pour figer sa taille pendant le gel
_G.V5R_HAUTEUR = function(t)
	return courbe(_G.OV4_HAUTEUR_ECRAN, t)
end

return "ressort prêt"

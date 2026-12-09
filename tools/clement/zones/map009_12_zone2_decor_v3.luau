--!nocheck
-- MAP-009, script 12 : zone 2 (pirate), la plage encore plus garnie, en grand et plus pres du centre (troisieme passe, map-zones, 09/12).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, APRES les scripts 01 a 10 et le 11. Les scripts 01 a 07 ne se relancent pas.
-- Retour de Clement (09/12, captures de la deuxieme passe) : « densifie la plage ». Vu de la rue le decor reste petit, colle aux cotes, et le milieu est vide.
-- Ce que fait le script : ajoute un dossier Decor_Plage_V3 dans le pilote de la zone 2, SANS toucher a Decor_Plage ni a Decor_Plage_V2 (les deux restent). Cinq sous-dossiers :
--   Reperes     : grands elements bas ou moyens : 2 cabanes de plage (7,6 de haut), 2 epaves de barque retournees (4,2), 2 grands mats echoues (6,2), 4 groupes de rochers (5,1 a 7,0).
--   Palmiers    : 6 grappes de 2 ou 3 palmiers de 10 a 14 de haut (tronc en tranches rondes, penche vers la rue, couronne de feuilles qui retombent) = 16 palmiers.
--   Bande_Basse : elements de moins de 1,5 de haut : (A) dans la bande |z| 20,8 a 26,3, entre la voie de course et le trajet des passants (z = +-30) ; (B) dans |z| 34 a 44 ;
--                 serviettes, chateaux de sable, etoiles de mer, seaux, bouees posees, coquillages, traces de pas.
--   Sol_Mouille : sable mouille plus sombre le long de l'eau, par plaques irregulieres (deux tons), sur les deux rives (|z| 66 a 74,4).
--   Sol_Rides   : plaques de rides de sable (fines cretes alternees, claires et sombres), a plat, parallelement a la rue.
--   Les plaques du sol sont a +0,05 / +0,06 du sable (une couleur, pas une marche : sans collision ni requete, CanQuery coupe), chaque ton a sa hauteur : aucun z-fighting.
-- Regles tenues : voie de course libre |z| < 20 (rien dedans, ni plaque de rides) ; les deux trajets de passants (|z| 26,5 a 33,5 et 65,5 a 72,5) sans aucun objet ; rien de plus de 4,5 de haut
-- dans les 62 studs de chaque cote du centre des vitres (x 2805), rien de plus de 1,5 dans les 46 studs ; decor a |z| <= 90 (vitres a 118,6, zone des 12 studs des 106,6).
-- Chaque element est teste (sol de sable plat a y 0 sous cinq points, emprise sur les pieces existantes et sur les autres elements, visibilite depuis la rue) ; sinon il est tire ailleurs
-- (jusqu'a 250 essais) puis saute et signale. Le script lance a la fin 512 rayons de la rue vers les vitres et verifie que le V3 n'en arrete aucun.
-- DA de la zone 1 : Plastic + MaterialVariant "Studs", couleurs saturees, or du decor #C39443, aucun texte, ombrage en L par briques decalees. Aucun pack. Tout en Parts, sans collision ni ombre.
-- Budget : environ 1 500 pieces de plus au plus (plafond dur MAX_PARTS ; au-dela le script arrete de poser et le dit).
-- Les palmiers sont des arbres : demandes par le Chef (09/12) ; Clement a dit « densifie la plage » apres les avoir vus.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-09_MAP009_zone2_decor_v3 (copie de Decor_Plage_V2). Un second lancement ne fait rien (attribut MAP009_Z2_DECOR3).
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE2_PIRATE_V6"
local DATE = "2026-12-09"
local SEED = 29
local WIN_X = 2805
local CORRIDOR = 62                   -- rien de plus de LOW_TOP a moins de 62 studs du centre des vitres
local LOW_TOP = 4.5
local MIDZONE = 46                    -- rien de plus de 1,5 de haut a moins de 46 studs du centre des vitres (les rayons de la rue ne sont jamais coupes)
local MAX_PARTS = 1500
local RIPPLE_RESERVE = 130            -- pieces gardees pour les rides, posees en dernier
local X_MIN, X_MAX = 2618, 3002
local STRIPS = { { 26.5, 33.5 }, { 65.5, 72.5 } }   -- trajets des passants (MAP-002), z = +-30 et +-69
local A_LO, A_HI = 20.8, 26.3         -- bande A : entre la voie libre et le trajet z = +-30
local B_LO, B_HI = 34.0, 44.0         -- bande B : juste apres le trajet z = +-30
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 12] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not (pilote and pilote:FindFirstChild("Sol_Z2") and pilote:FindFirstChild("Navires")) then
	note("[MAP009 12] ARRET : pilote de la zone 2 incomplet. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute("MAP009_Z2_DECOR3") then
	note("[MAP009 12] deja fait (attribut MAP009_Z2_DECOR3) : rien a faire.")
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local MS = game:GetService("MaterialService")
CS:SetWaypoint("map009_12 debut")
local STUDS_OK = MS:FindFirstChild("Studs") ~= nil

local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local v2 = pilote:FindFirstChild("Decor_Plage_V2")
if v2 then
	local bname = DATE .. "_MAP009_zone2_decor_v3"
	local nm, kk = bname, 1
	while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
	local bk = v2:Clone(); bk.Name = nm; bk.Parent = mb
	note(("[MAP009 12] sauvegarde : MapBackups/%s (copie de Decor_Plage_V2, %d descendants) ; Decor_Plage et Decor_Plage_V2 restent en place."):format(nm, #bk:GetDescendants()))
else
	note("[MAP009 12] ATTENTION : pas de Decor_Plage_V2 (script 08 non lance ?) ; le decor V3 est pose seul.")
end
local stray = pilote:FindFirstChild("Decor_Plage_V3")
if stray then stray:Destroy(); note("   un Decor_Plage_V3 isole (sans attribut) a ete remplace.") end
local root = Instance.new("Folder")
root.Name = "Decor_Plage_V3"
root.Parent = pilote
local function sub(name) local f = Instance.new("Folder"); f.Name = name; f.Parent = root; return f end
local fMouille, fRides, fReperes, fPalmiers, fBasse = sub("Sol_Mouille"), sub("Sol_Rides"), sub("Reperes"), sub("Palmiers"), sub("Bande_Basse")

-- ---------------------------------------------------------------- aides de construction (copiees du script 08)
local function hex(h) return Color3.fromHex(h) end
local RED, CREAM, BLUE, TEAL, YELLOW, GREEN, ORANGE, BROWN, WOOD, DARK, GOLD, PINK, STEEL, ROPE =
	"C8362C", "FFF4D9", "2F6FB5", "2FA6A6", "F2B53B", "2FA36B", "E8782A", "6B3E1F", "B5793C", "3A2E2E", "C39443", "E05A7B", "4A4F5A", "C9A66B"
local WOOD2, GREY1, GREY2, GREY3, MOSS = "8A5A2B", "6B6F78", "8A8F99", "5B606C", "4F9A48"
local nParts = 0
local function P(parent, name, size, cf, color, shape, mat)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Color = hex(color)
	p.Material = mat or Enum.Material.Plastic
	if p.Material == Enum.Material.Plastic and STUDS_OK then p.MaterialVariant = "Studs" end
	if shape then p.Shape = shape end
	p.Parent = parent
	nParts += 1
	return p
end
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
local function cylV(parent, name, d, h, cf, color) return P(parent, name, Vector3.new(h, d, d), cf * CFrame.Angles(0, 0, math.pi / 2), color, CYL) end
local function ball(parent, name, d, cf, color) return P(parent, name, Vector3.new(d, d, d), cf, color, BALL) end
local function T(x, y, z, yawDeg) return CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yawDeg or 0), 0) end
-- barre ronde entre deux points du repere B (diametre d)
local function rod(par, name, B, a, b, d, color)
	local wa, wb = B:PointToWorldSpace(a), B:PointToWorldSpace(b)
	return P(par, name, Vector3.new((wb - wa).Magnitude, d, d), CFrame.lookAt((wa + wb) / 2, wb) * CFrame.Angles(0, math.pi / 2, 0), color, CYL)
end
-- plaque inclinee entre deux points du repere B : largeur (x), epaisseur, longueur entre a et b
local function plate(par, name, B, a, b, width, thick, color)
	local wa, wb = B:PointToWorldSpace(a), B:PointToWorldSpace(b)
	return P(par, name, Vector3.new(width, thick, (wb - wa).Magnitude), CFrame.lookAt((wa + wb) / 2, wb), color)
end
local function flat(par, name, size, cf, color)   -- plaque de sol : sable, sans collision, sans requete
	local p = P(par, name, size, cf, color, nil, Enum.Material.Sand)
	p.CanQuery = false
	return p
end

-- ---------------------------------------------------------------- petits objets bas (B = repere local, y 0 = dessus du sable)
local function serviette(par, B, c1, c2, s)
	P(par, "Serviette", Vector3.new(4.6 * s, 0.12, 7.0 * s), B * T(0, 0.06, 0), c1)
	for i, x in { -1.4, 0, 1.4 } do P(par, "Serviette_Bande" .. i, Vector3.new(0.55 * s, 0.04, 7.0 * s), B * T(x * s, 0.14, 0), c2) end
end
local function seau(par, B, c)
	cylV(par, "Seau", 1.9, 1.3, B * T(0, 0.65, 0), c)
	cylV(par, "Seau_Bord", 2.1, 0.2, B * T(0, 1.2, 0), c == RED and "8E1C22" or "1E3F8A")
	cylV(par, "Seau_Sable", 1.7, 0.1, B * T(0, 1.24, 0), "D9B66A")
end
local function coquillage(par, B, c)
	cylV(par, "Coquillage", 0.9, 0.22, B * T(0, 0.11, 0), c)
	ball(par, "Coquillage_Charniere", 0.35, B * T(0, 0.18, -0.35), CREAM)
end
local function etoile(par, B, c)
	for k = 0, 4 do P(par, "Etoile_Bras" .. k, Vector3.new(0.34, 0.14, 1.3), B * T(0, 0.07, 0) * CFrame.Angles(0, math.rad(k * 72), 0) * CFrame.new(0, 0, -0.55), c) end
	cylV(par, "Etoile_Centre", 0.7, 0.18, B * T(0, 0.09, 0), c)
end
local function bouee_sable(par, B)
	for k = 0, 7 do
		local a = math.rad(k * 45)
		P(par, "Bouee_" .. k, Vector3.new(0.9, k % 2 == 0 and 0.55 or 0.5, 0.82), B * CFrame.new(math.cos(a) * 1.5, (k % 2 == 0 and 0.275 or 0.25), math.sin(a) * 1.5) * CFrame.Angles(0, -a, 0), k % 2 == 0 and RED or CREAM)
	end
end
-- chateau de sable bas (1,4 de haut) : socle, quatre tours rondes, donjon, murs
local function chateau(par, B)
	P(par, "Chateau_Base", Vector3.new(4.6, 0.6, 4.6), B * T(0, 0.3, 0), "D9B66A")
	for i, c in { { 1.9, 1.9 }, { -1.9, 1.9 }, { 1.9, -1.9 }, { -1.9, -1.9 } } do
		cylV(par, "Chateau_Tour" .. i, 1.2, 0.8, B * T(c[1], 1.0, c[2]), "D2AE63")
	end
	P(par, "Chateau_Donjon", Vector3.new(2.2, 0.8, 2.2), B * T(0, 1.0, 0), "E3C27A")
	for i, c in { { 0, 1.9, 2.7, 0.5 }, { 0, -1.9, 2.7, 0.5 }, { 1.9, 0, 0.5, 2.7 }, { -1.9, 0, 0.5, 2.7 } } do
		P(par, "Chateau_Mur" .. i, Vector3.new(c[3], 0.5, c[4]), B * T(c[1] == 0 and 0 or c[1], 0.85, c[2] == 0 and 0 or c[2]), "E3C27A")
	end
	P(par, "Chateau_Porte", Vector3.new(0.9, 0.5, 0.1), B * T(0, 0.35, -2.34), "6B4A2A")
end
-- traces de pas : n empreintes qui alternent gauche et droite (a plat, sable fonce)
local function traces(par, B, n)
	for i = 1, n do
		local s = i % 2 == 0 and 1 or -1
		flat(par, "Pas" .. i, Vector3.new(0.95, 0.05, 0.45), B * T((i - (n + 1) / 2) * 1.9, 0.025, s * 0.45, s * 6), "C9A860")
	end
end

local TOWELS = { { BLUE, CREAM }, { YELLOW, RED }, { GREEN, CREAM }, { TEAL, CREAM }, { PINK, CREAM }, { RED, CREAM }, { ORANGE, CREAM } }

-- ---------------------------------------------------------------- grands elements
local GREENS = { "3FA14A", "2E8A3E", "6FBF4A" }
-- palmier haut : tronc en tranches rondes qui se decalent (penche), couronne de 7 feuilles en deux troncons qui retombent, noix de coco ; H = hauteur du tronc, lean = decalage en x au sommet
local function palmierG(par, B, H, lean)
	local n = math.max(6, math.floor(H / 1.15 + 0.5))
	local segH = H / n
	local function off(i) return lean * (i / n) ^ 1.6 end
	for i = 1, n do
		cylV(par, "Palmier_Tronc" .. i, 1.9 - 0.9 * (i / n), segH, B * T(off(i - 0.5), (i - 0.5) * segH, 0), i % 2 == 0 and "9A6A3A" or "84572B")
	end
	local cx = off(n)
	cylV(par, "Palmier_Cime", 1.3, 0.7, B * T(cx, H + 0.25, 0), "6B4A2A")
	local Lb, Lt, Lc = 0.26 * H, 0.24 * H, 0.12 * H
	local e1 = Vector3.new(0, Lb * math.sin(math.rad(20)), -Lb * math.cos(math.rad(20)))
	local e2 = Vector3.new(0, -Lt * math.sin(math.rad(38)), -Lt * math.cos(math.rad(38)))
	for k = 0, 6 do
		local yaw = k * 360 / 7 + 12 * (k % 2)
		local F1 = B * T(cx, H + 0.45, 0, yaw)
		P(par, "Palmier_FeuilleBase" .. k, Vector3.new(1.2, 0.24, Lb), F1 * CFrame.Angles(math.rad(20), 0, 0) * CFrame.new(0, 0, -Lb / 2), k % 2 == 0 and "2FA36B" or "1F8A4F")
		local F2 = F1 * CFrame.new(e1)
		P(par, "Palmier_FeuilleBout" .. k, Vector3.new(1.0, 0.2, Lt), F2 * CFrame.Angles(math.rad(-38), 0, 0) * CFrame.new(0, 0, -Lt / 2), k % 2 == 0 and "3FB06A" or "5BC46A")
		local F3 = F2 * CFrame.new(e2)
		P(par, "Palmier_FeuillePointe" .. k, Vector3.new(0.7, 0.16, Lc), F3 * CFrame.Angles(math.rad(-65), 0, 0) * CFrame.new(0, 0, -Lc / 2), "2FA36B")
	end
	for k = 0, 2 do
		local a = math.rad(k * 120 + 30)
		ball(par, "Palmier_Noix" .. k, 0.8, B * T(cx + math.cos(a) * 0.65, H - 0.2, math.sin(a) * 0.65), "6B3E1F")
	end
end
-- epave de barque retournee : coque a l'envers (planches en bandes), quille en haut, bouts en gradins ; s = echelle
local function epave(par, B, s, c1, c2)
	for sg = -1, 1, 2 do
		local a, b = Vector3.new(0, 2.2 * s, sg * 0.3 * s), Vector3.new(0, 0.1, sg * 2.1 * s)
		for i = 0, 2 do
			local p0, p1 = a:Lerp(b, i / 3), a:Lerp(b, (i + 1) / 3)
			plate(par, ("Epave_Planche%d_%d"):format(sg > 0 and 1 or 2, i), B, p0, p1, 7.0 * s, 0.3, (i == 1) and c2 or c1)
		end
	end
	P(par, "Epave_Quille", Vector3.new(7.4 * s, 0.5, 0.8 * s), B * T(0, 2.2 * s + 0.1, 0), "5A3A22")
	for e = -1, 1, 2 do
		local x = e * 3.68 * s
		P(par, "Epave_Bout1_" .. e, Vector3.new(0.35 * s, 0.7 * s - 0.05, 3.4 * s), B * T(x, (0.7 * s + 0.05) / 2, 0), c1)
		P(par, "Epave_Bout2_" .. e, Vector3.new(0.35 * s, 0.75 * s, 2.4 * s), B * T(x, 1.125 * s, 0), c2)
		P(par, "Epave_Bout3_" .. e, Vector3.new(0.35 * s, 0.7 * s, 1.2 * s), B * T(x, 1.85 * s, 0), c1)
	end
end
-- grand mat echoue : mat en cinq troncons (qui s'amincissent) pose sur deux caisses, vergue brisee et voile dechiree a terre, nid de pie, cordages
local function mat(par, B)
	local A, E = Vector3.new(-10, 0.72, 0), Vector3.new(10, 5.1, 0.4)
	local ds = { 1.3, 1.2, 1.1, 1.0, 0.9 }
	for i = 1, 5 do
		rod(par, "Mat_Troncon" .. i, B, A:Lerp(E, (i - 1) / 5), A:Lerp(E, i / 5), ds[i], i % 2 == 0 and "9A6A3A" or WOOD2)
	end
	for i, f in { 0.18, 0.5, 0.82 } do
		local c = A:Lerp(E, f)
		rod(par, "Mat_Cercle" .. i, B, c - (E - A).Unit * 0.17, c + (E - A).Unit * 0.17, ds[math.min(5, math.ceil(f * 5))] + 0.18, DARK)
	end
	for i, y in { 1.1, 3.3 } do
		P(par, "Mat_Caisse" .. i, Vector3.new(2.2, 2.2, 2.2), B * T(9.4, y, 0.4), WOOD)
		P(par, "Mat_Sangle" .. i, Vector3.new(2.26, 0.24, 2.26), B * T(9.4, y, 0.4), DARK)
	end
	rod(par, "Mat_Vergue", B, Vector3.new(-3.0, 0.4, 2.4), Vector3.new(5.4, 0.4, 3.2), 0.7, WOOD2)
	P(par, "Mat_Voile", Vector3.new(5.6, 0.12, 3.6), B * T(-1.0, 0.06, 3.4, 8), CREAM)
	for i, dz in { -1.1, 0, 1.1 } do P(par, "Mat_VoileRaie" .. i, Vector3.new(5.6, 0.04, 0.4), B * T(-1.0, 0.14, 3.4 + dz, 8), RED) end
	cylV(par, "Mat_Nid", 2.6, 0.9, B * T(8.2, 5.7, 0.4), WOOD2)
	cylV(par, "Mat_NidBord", 2.9, 0.2, B * T(8.2, 6.25, 0.4), DARK)
	rod(par, "Mat_Cordage1", B, Vector3.new(8.2, 5.5, 0.4), Vector3.new(5.0, 0.12, 2.6), 0.14, ROPE)
	rod(par, "Mat_Cordage2", B, Vector3.new(8.2, 5.5, 0.4), Vector3.new(9.0, 0.12, 2.2), 0.14, ROPE)
end
-- groupe de rochers (hauteur 3,2 x s) : blocs gris decales, coiffe de mousse sur le plus large
local function rochersG(par, B, s)
	P(par, "Rocher_1", Vector3.new(3.4 * s, 2.2 * s, 2.8 * s), B * T(0, 1.1 * s, 0, 20), GREY1)
	P(par, "Rocher_2", Vector3.new(2.4 * s, 1.8 * s, 2.2 * s), B * T(2.5 * s, 0.9 * s, 0.9 * s, -30), GREY2)
	P(par, "Rocher_3", Vector3.new(2.0 * s, 3.0 * s, 1.8 * s), B * T(-1.9 * s, 1.5 * s, -0.7 * s, 50), GREY3)
	P(par, "Rocher_4", Vector3.new(1.6 * s, 1.0 * s, 1.4 * s), B * T(0.2 * s, 2.7 * s, 0.2 * s, 10), GREY2)
	P(par, "Rocher_5", Vector3.new(1.2 * s, 0.9 * s, 1.1 * s), B * T(-3.2 * s, 0.45 * s, 1.6 * s, 35), GREY1)
	P(par, "Rocher_6", Vector3.new(2.2 * s, 2.6 * s, 2.0 * s), B * T(-0.2 * s, 1.3 * s, -2.4 * s, -15), GREY2)
	P(par, "Rocher_Mousse1", Vector3.new(2.2 * s, 0.14, 1.8 * s), B * T(0, 2.2 * s + 0.07, 0, 20), MOSS)
	P(par, "Rocher_Mousse2", Vector3.new(1.3 * s, 0.14, 1.2 * s), B * T(-0.2 * s, 2.6 * s + 0.07, -2.4 * s, -15), MOSS)
	P(par, "Rocher_Mousse3", Vector3.new(1.0 * s, 0.14, 0.9 * s), B * T(2.5 * s, 1.8 * s + 0.07, 0.9 * s, -30), MOSS)
end
-- cabane de plage (7,6 de haut) sur pilotis, facade et auvent vers -Z ; c1 murs, c2 volets et auvent
local function cabane(par, B, c1, c2)
	P(par, "Cabane_Sol", Vector3.new(10.4, 0.3, 8.4), B * T(0, 1.05, 0), WOOD2)
	for i, c in { { -4.6, -3.6 }, { 4.6, -3.6 }, { -4.6, 3.6 }, { 4.6, 3.6 } } do P(par, "Cabane_Pilotis" .. i, Vector3.new(0.5, 0.9, 0.5), B * T(c[1], 0.45, c[2]), WOOD) end
	P(par, "Cabane_MurArriere", Vector3.new(9.0, 4.0, 0.3), B * T(0, 3.2, 3.45), c1)
	for i, sx in { -4.35, 4.35 } do P(par, "Cabane_MurCote" .. i, Vector3.new(0.3, 4.0, 7.2), B * T(sx, 3.2, 0), c1) end
	P(par, "Cabane_FaceA", Vector3.new(1.7, 4.0, 0.3), B * T(-3.65, 3.2, -3.45), c1)
	P(par, "Cabane_Linteau", Vector3.new(2.0, 1.2, 0.3), B * T(-1.8, 4.6, -3.45), c1)
	P(par, "Cabane_FaceC", Vector3.new(2.2, 4.0, 0.3), B * T(0.3, 3.2, -3.45), c1)
	P(par, "Cabane_FenetreBas", Vector3.new(2.4, 1.2, 0.3), B * T(2.6, 1.8, -3.45), c1)
	P(par, "Cabane_FenetreHaut", Vector3.new(2.4, 1.3, 0.3), B * T(2.6, 4.55, -3.45), c1)
	P(par, "Cabane_FaceF", Vector3.new(0.7, 4.0, 0.3), B * T(4.15, 3.2, -3.45), c1)
	for i, sx in { -2.78, -0.82 } do P(par, "Cabane_Chambranle" .. i, Vector3.new(0.25, 2.8, 0.3), B * T(sx, 2.6, -3.75), c2) end
	P(par, "Cabane_VoletG", Vector3.new(0.85, 1.3, 0.12), B * T(0.975, 3.15, -3.67), c2)
	P(par, "Cabane_VoletD", Vector3.new(0.7, 1.3, 0.12), B * T(4.15, 3.15, -3.67), c2)
	for i = 0, 3 do
		local xc = -3.375 + i * 2.25
		plate(par, "Cabane_Auvent" .. i, B, Vector3.new(xc, 5.4, -3.7), Vector3.new(xc, 4.6, -5.4), 2.25, 0.12, (i % 2 == 0) and c2 or CREAM)
	end
	for sg = -1, 1, 2 do plate(par, "Cabane_Toit" .. (sg > 0 and 1 or 2), B, Vector3.new(0, 7.4, sg * 0.1), Vector3.new(0, 5.2, sg * 4.6), 10.6, 0.3, ROPE) end
	P(par, "Cabane_Faite", Vector3.new(10.8, 0.45, 0.6), B * T(0, 7.55, 0), DARK)
	for sg, sx in { -4.35, 4.35 } do
		for i, wz in { 7.4, 5.0, 2.6 } do P(par, ("Cabane_Pignon%d_%d"):format(sg, i), Vector3.new(0.3, 0.7, wz), B * T(sx, 5.2 + 0.35 + (i - 1) * 0.7, 0), c1) end
	end
	P(par, "Cabane_Marche1", Vector3.new(2.4, 0.8, 0.9), B * T(-1.8, 0.4, -4.65), WOOD2)
	P(par, "Cabane_Marche2", Vector3.new(2.4, 0.4, 0.9), B * T(-1.8, 0.2, -5.5), WOOD2)
	P(par, "Cabane_Planche", Vector3.new(0.9, 5.0, 0.22), B * T(5.0, 2.6, -3.8) * CFrame.Angles(0, 0, math.rad(-8)), TEAL)
	P(par, "Cabane_PlancheBande", Vector3.new(0.3, 5.0, 0.26), B * T(5.0, 2.6, -3.8) * CFrame.Angles(0, 0, math.rad(-8)), CREAM)
end
-- rides de sable : cretes fines a plat, claires et sombres en alternance
local function rides(par, B, rnd)
	for i = 1, 6 do
		local len = 8.4 - rnd:NextNumber() * 2.4
		flat(par, "Ride" .. i, Vector3.new(len, 0.06, 0.34), B * T((rnd:NextNumber() - 0.5) * 1.2, 0.03, (i - 3.5) * 0.9), i % 2 == 0 and "EFD592" or "D6B46A")
	end
end

-- ---------------------------------------------------------------- controles de place
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = { root }
local rparams = RaycastParams.new()
rparams.FilterType = Enum.RaycastFilterType.Exclude
rparams.FilterDescendantsInstances = { root }
local sandParams = RaycastParams.new()   -- pour trouver le bord du sable : on ignore le decor deja la
sandParams.FilterType = Enum.RaycastFilterType.Exclude
do
	local ex = { root }
	for _, n in { "Decor_Plage", "Decor_Plage_V2", "Figurants" } do local f = pilote:FindFirstChild(n); if f then ex[#ex + 1] = f end end
	sandParams.FilterDescendantsInstances = ex
end
local function groundOK(x, z)
	local r = workspace:Raycast(Vector3.new(x, 6, z), Vector3.new(0, -12, 0), rparams)
	return r ~= nil and math.abs(r.Position.Y) < 0.06 and r.Material == Enum.Material.Sand and r.Instance:IsDescendantOf(pilote)
end
local function sandOK(x, z)
	local r = workspace:Raycast(Vector3.new(x, 6, z), Vector3.new(0, -12, 0), sandParams)
	return r ~= nil and math.abs(r.Position.Y) < 0.06 and r.Material == Enum.Material.Sand and r.Instance:IsDescendantOf(pilote)
end
local function emprise(x, z, hx, hz, y0, y1)
	local hits = workspace:GetPartBoundsInBox(CFrame.new(x, (y0 + y1) / 2, z), Vector3.new(hx * 2, y1 - y0, hz * 2), ovp)
	local n = 0
	for _, p in hits do if p.Transparency < 0.95 and not p:IsDescendantOf(root) then n += 1 end end
	return n
end
local function visible(x, z, top)
	local sgn = z >= 0 and 1 or -1
	local target = Vector3.new(x, top, z)
	for _, o in { Vector3.new(x, 5.4, 0), Vector3.new(x, 5.4, sgn * 20), Vector3.new(x - 14, 5.4, 0), Vector3.new(x + 14, 5.4, 0) } do
		local res = workspace:Raycast(o, target - o, rparams)
		if not res or (res.Position - target).Magnitude < 0.6 then return true end
	end
	return false
end
local function stripsOK(zabs, ez)
	for _, s in STRIPS do
		if zabs + ez > s[1] and zabs - ez < s[2] then return false end
	end
	return true
end
local function half(w, d, yawDeg)
	local a = math.rad(yawDeg)
	local c, s = math.abs(math.cos(a)), math.abs(math.sin(a))
	return (c * w + s * d) / 2, (s * w + c * d) / 2
end
local rects, crowns = {}, {}
local function rectFree(x, z, ex, ez, gap)
	for _, r in rects do
		if math.abs(x - r.x) < ex + r.ex + gap and math.abs(z - r.z) < ez + r.ez + gap then return false end
	end
	return true
end
-- def : w, d (emprise locale), top (hauteur), boxTop (hauteur testee), vis (hauteur visee), novis, gap
local function spotOK(def, x, z, yaw, zlo, zhi)
	local ex, ez = half(def.w, def.d, yaw)
	local za = math.abs(z)
	if za - ez < zlo or za + ez > zhi then return false end
	if x - ex < X_MIN or x + ex > X_MAX then return false end
	if not stripsOK(za, ez) then return false end
	if def.top > LOW_TOP and math.abs(x - WIN_X) - ex < CORRIDOR then return false end
	if def.top > 1.5 and math.abs(x - WIN_X) - ex < MIDZONE then return false end
	for _, p in { { 0, 0 }, { 0.9, 0 }, { -0.9, 0 }, { 0, 0.9 }, { 0, -0.9 } } do
		if not groundOK(x + p[1] * ex, z + p[2] * ez) then return false end
	end
	if not rectFree(x, z, ex, ez, def.gap or 1.0) then return false end
	if emprise(x, z, ex, ez, 0.08, math.max(0.5, (def.boxTop or def.top) + 0.3)) ~= 0 then return false end
	if not def.novis and not visible(x, z, def.vis or math.max(0.2, math.min(def.top * 0.7, 6))) then return false end
	return true
end
local function register(x, z, def, yaw)
	local ex, ez = half(def.w, def.d, yaw)
	rects[#rects + 1] = { x = x, z = z, ex = ex, ez = ez }
end
local rng = Random.new(SEED)
local stopped = false
local counts, skipped = {}, {}
-- construit un element dans un dossier ; annule si le plafond est depasse
local function build(def, kind, parent, idx, x, z, yaw)
	local f = Instance.new("Folder")
	f.Name = ("%02d_%s_%s_x%d"):format(idx, kind, z > 0 and "N" or "S", x)
	f.Parent = parent
	local before = nParts
	def.f(f, CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(yaw), 0))
	if nParts > MAX_PARTS then
		f:Destroy()
		nParts = before
		stopped = true
		return false
	end
	counts[kind] = (counts[kind] or 0) + 1
	return true
end

-- ---------------------------------------------------------------- 1. sable mouille le long de l'eau
local function edgeAt(x, sgn)
	local found
	for zc = 100, 60, -1 do
		if sandOK(x, sgn * zc) then found = zc; break end
	end
	if not found then return nil end
	local e = found
	for k = 1, 10 do
		if sandOK(x, sgn * (found + k * 0.1)) then e = found + k * 0.1 else break end
	end
	return e
end
local wetTiles, wetSkipped = 0, 0
for _, sgn in { 1, -1 } do
	local x = 2628
	while x < 2994 do
		local len = math.min(10 + rng:NextNumber() * 10, 2994 - x)
		if len < 4 then break end
		local e1, e2, e3 = edgeAt(x + 0.3, sgn), edgeAt(x + len / 2, sgn), edgeAt(x + len - 0.3, sgn)
		if e1 and e2 and e3 then
			local edge = math.min(e1, e2, e3) - 0.04
			local innerMid = 66.3 + rng:NextNumber() * 2.8
			local innerDark = 70.4 + rng:NextNumber() * 1.6
			if innerDark < edge - 0.8 then
				flat(fMouille, "Mouille_Moyen" .. wetTiles, Vector3.new(len, 0.06, innerDark - innerMid), CFrame.new(x + len / 2, 0.03, sgn * (innerMid + innerDark) / 2), "D5B46C")
				flat(fMouille, "Mouille_Sombre" .. wetTiles, Vector3.new(len, 0.06, edge - innerDark), CFrame.new(x + len / 2, 0.03, sgn * (innerDark + edge) / 2), "B8935A")
				wetTiles += 1
			else
				wetSkipped += 1
			end
		else
			wetSkipped += 1
		end
		x += len
	end
end
local wetParts = nParts
note(("[MAP009 12] sable mouille : %d plaque(s) posee(s) (deux tons), %d sautee(s) ; %d pieces."):format(wetTiles, wetSkipped, wetParts))

-- ---------------------------------------------------------------- 2. grands reperes (cabanes, epaves, mats, rochers)
local function xin(ranges) local r = ranges[rng:NextInteger(1, #ranges)]; return r[1] + rng:NextNumber() * (r[2] - r[1]) end
local WEST, EAST, ALLX = { { 2640, 2745 } }, { { 2865, 2985 } }, { { 2640, 2985 } }
local REPERES = {
	{ "Cabane", 1, WEST, 11.4, 12.2, 7.6, function(par, B) cabane(par, B, RED, CREAM) end, -2, 2 },
	{ "Cabane", -1, EAST, 11.4, 12.2, 7.6, function(par, B) cabane(par, B, BLUE, YELLOW) end, -2, 2 },
	{ "Mat", 1, EAST, 23.0, 10.0, 6.4, function(par, B) mat(par, B) end, -12, 12 },
	{ "Mat", -1, WEST, 23.0, 10.0, 6.4, function(par, B) mat(par, B) end, -12, 12 },
	{ "Epave", 1, ALLX, 13.4, 8.0, 4.4, function(par, B) epave(par, B, 1.7, RED, CREAM) end, -15, 15 },
	{ "Epave", -1, ALLX, 13.4, 8.0, 4.4, function(par, B) epave(par, B, 1.7, BLUE, CREAM) end, -15, 15 },
	{ "Rochers", 1, EAST, 16.5, 13.0, 7.2, function(par, B) rochersG(par, B, 2.2) end, 0, 360 },
	{ "Rochers", -1, WEST, 15.0, 11.8, 6.5, function(par, B) rochersG(par, B, 2.0) end, 0, 360 },
	{ "Rochers", 1, WEST, 12.6, 10.0, 5.5, function(par, B) rochersG(par, B, 1.7) end, 0, 360 },
	{ "Rochers", -1, EAST, 11.8, 9.4, 5.2, function(par, B) rochersG(par, B, 1.6) end, 0, 360 },
}
for i, r in REPERES do
	local kind, sgn, xr, w, d, top, f, ylo, yhi = r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9]
	if nParts >= MAX_PARTS then
		stopped = true
		skipped[#skipped + 1] = ("%s (cote %s) : plafond de pieces atteint"):format(kind, sgn > 0 and "N" or "S")
	else
		local def = { w = w, d = d, top = top, f = f, gap = 2.0 }
		local ok = false
		for _ = 1, 250 do
			local x = xin(xr)
			local z = sgn * (36 + rng:NextNumber() * 26)
			local yaw = (sgn > 0 and 0 or 180) + ylo + rng:NextNumber() * (yhi - ylo)
			if kind == "Rochers" then yaw = rng:NextNumber() * 360 end
			if spotOK(def, x, z, yaw, 36, 63) then
				x = math.floor(x + 0.5)
				if build(def, kind, fReperes, i, x, z, yaw) then register(x, z, def, yaw) ; ok = true end
				break
			end
		end
		if not ok then skipped[#skipped + 1] = ("%s (cote %s)"):format(kind, sgn > 0 and "N" or "S") end
	end
end
note(("   reperes : %d pose(s) sur %d prevus ; %d pieces cumulees."):format((counts.Cabane or 0) + (counts.Mat or 0) + (counts.Epave or 0) + (counts.Rochers or 0), #REPERES, nParts))

-- ---------------------------------------------------------------- 3. grappes de palmiers (2 ou 3, 10 a 14 de haut, penches vers la rue)
local G3A = { { 0, 0, 13.5, 3.8 }, { -3.6, 2.4, 11.2, 3.0 }, { 2.8, -3.0, 10.2, 2.6 } }
local G2 = { { 0, 0, 12.5, 3.4 }, { 3.4, 2.2, 10.4, 2.8 } }
local G3B = { { 0, 0, 14.0, 4.0 }, { -3.2, -2.6, 11.8, 3.2 }, { 3.0, 2.8, 10.0, 2.4 } }
local PALMS = { { 1, G3A, WEST }, { 1, G2, ALLX }, { 1, G3B, EAST }, { -1, G2, WEST }, { -1, G3B, ALLX }, { -1, G3A, EAST } }
local palmGroups, palmCount = 0, 0
for i, pg in PALMS do
	local sgn, pals, xr = pg[1], pg[2], pg[3]
	if nParts >= MAX_PARTS then
		stopped = true
		skipped[#skipped + 1] = ("Palmiers (cote %s) : plafond de pieces atteint"):format(sgn > 0 and "N" or "S")
	else
		local def = { w = 9.4, d = 8.6, top = 15, boxTop = 8, vis = 7, gap = 3.0, f = function(par, B) for _, p in pals do palmierG(par, B * T(p[1], 0, p[2]), p[3], p[4]) end end }
		local ok = false
		for _ = 1, 250 do
			local x = xin(xr)
			local z = sgn * (38 + rng:NextNumber() * 22)
			local yaw = (sgn > 0 and 90 or -90) + (rng:NextNumber() - 0.5) * 60
			if spotOK(def, x, z, yaw, 36, 63) then
				x = math.floor(x + 0.5)
				-- couronnes : voie libre, couloir des vitres, pieces existantes, autres couronnes
				local B = CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(yaw), 0)
				local mine, crownOK = {}, true
				for _, p in pals do
					local cw = B:PointToWorldSpace(Vector3.new(p[1] + p[4], p[3], p[2]))
					mine[#mine + 1] = cw
					if math.abs(cw.Z) - 6 < 21 or math.abs(cw.X - WIN_X) - 6 < CORRIDOR or cw.X < X_MIN - 4 or cw.X > X_MAX + 4 then crownOK = false end
					if crownOK and emprise(cw.X, cw.Z, 5.8, 5.8, p[3] - 3, p[3] + 3) ~= 0 then crownOK = false end
					if crownOK then
						for _, c in crowns do
							if math.sqrt((cw.X - c.x) ^ 2 + (cw.Z - c.z) ^ 2) < 9 then crownOK = false; break end
						end
					end
					if not crownOK then break end
				end
				if crownOK then
					if build(def, "Palmiers", fPalmiers, i, x, z, yaw) then
						register(x, z, def, yaw)
						for _, cw in mine do crowns[#crowns + 1] = { x = cw.X, z = cw.Z } end
						palmGroups += 1
						palmCount += #pals
						ok = true
					end
					break
				end
			end
		end
		if not ok then skipped[#skipped + 1] = ("Palmiers x%d (cote %s)"):format(#pals, sgn > 0 and "N" or "S") end
	end
end
note(("   palmiers : %d grappe(s) sur %d prevues, %d palmier(s) de %s ; %d pieces cumulees."):format(palmGroups, #PALMS, palmCount, "10 a 14 de haut", nParts))

-- ---------------------------------------------------------------- 4. elements bas (bande A entre la voie et le trajet z = +-30, bande B juste apres)
local LOW = {
	serviette = { w = 3.45, d = 5.25, top = 0.2, yaws = { 90, -90, 84, 96 }, w8 = 3, f = function(par, B) local c = TOWELS[rng:NextInteger(1, #TOWELS)]; serviette(par, B, c[1], c[2], 0.75) end },
	chateau = { w = 4.6, d = 4.6, top = 1.4, yaws = { 0, 90, 8, -8 }, w8 = 1.2, f = function(par, B) chateau(par, B) end },
	etoile = { w = 2.6, d = 2.6, top = 0.2, yaws = { 0, 30, 60 }, w8 = 2, f = function(par, B) etoile(par, B, ({ ORANGE, PINK, RED })[rng:NextInteger(1, 3)]) end },
	seau = { w = 2.2, d = 2.2, top = 1.4, yaws = { 0 }, w8 = 1.2, f = function(par, B) seau(par, B, rng:NextInteger(1, 2) == 1 and RED or BLUE) end },
	bouee = { w = 3.4, d = 3.4, top = 0.6, yaws = { 0, 20 }, w8 = 1, f = function(par, B) bouee_sable(par, B) end },
	coquillage = { w = 1.0, d = 1.0, top = 0.4, yaws = { 0, 40, 80 }, w8 = 2, f = function(par, B) coquillage(par, B, ({ CREAM, PINK, ORANGE })[rng:NextInteger(1, 3)]) end },
	traces = { w = 0, d = 2.0, top = 0.06, yaws = { 0, 180 }, w8 = 1.2, f = nil },
}
local LOWKEYS = { "serviette", "chateau", "etoile", "seau", "bouee", "coquillage", "traces" }
local function pickLow()
	local tot = 0
	for _, k in LOWKEYS do tot += LOW[k].w8 end
	local r = rng:NextNumber() * tot
	for _, k in LOWKEYS do
		r -= LOW[k].w8
		if r <= 0 then return k end
	end
	return LOWKEYS[1]
end
local function instLow(kind)
	local base = LOW[kind]
	if kind == "traces" then
		local n = rng:NextInteger(7, 12)
		return { w = n * 1.9 + 0.9, d = base.d, top = base.top, yaws = base.yaws, f = function(par, B) traces(par, B, n) end, gap = 1.5 }
	end
	return { w = base.w, d = base.d, top = base.top, yaws = base.yaws, f = base.f, gap = 1.5 }
end
local MAX_LOW = MAX_PARTS - RIPPLE_RESERVE
local lowIdx, lowA, lowB, lowSkip = 0, 0, 0, 0
-- bande A : on avance le long de la rue, des deux cotes
for _, sgn in { 1, -1 } do
	local xc = X_MIN + 5 + rng:NextNumber() * 4
	while xc < X_MAX - 4 and nParts < MAX_LOW do
		local kind = pickLow()
		local def = instLow(kind)
		local placedOne = false
		for _, dx in { 0, 2, 4, 6 } do
			local yaw = def.yaws[rng:NextInteger(1, #def.yaws)]
			local ex, ez = half(def.w, def.d, yaw)
			if A_HI - A_LO - 2 * ez >= -0.001 then
				local x = xc + ex + dx
				local z = sgn * (A_LO + ez + rng:NextNumber() * math.max(0, A_HI - A_LO - 2 * ez))
				if spotOK(def, x, z, yaw, A_LO, A_HI) then
					x = math.floor(x * 2 + 0.5) / 2
					lowIdx += 1
					if build(def, kind, fBasse, lowIdx, x, z, yaw) then
						register(x, z, def, yaw)
						lowA += 1
						xc = x + ex + 3.5 + rng:NextNumber() * 8
						placedOne = true
					end
					break
				end
			end
		end
		if not placedOne then xc += 3; lowSkip += 1 end
		if stopped then break end
	end
end
-- bande B : tirage au hasard
local tries = 0
while nParts < MAX_LOW and tries < 400 and not stopped do
	tries += 1
	local sgn = tries % 2 == 0 and 1 or -1
	local kind = pickLow()
	local def = instLow(kind)
	local yaw = def.yaws[rng:NextInteger(1, #def.yaws)]
	local x = X_MIN + 8 + rng:NextNumber() * (X_MAX - X_MIN - 16)
	local z = sgn * (B_LO + 2.5 + rng:NextNumber() * (B_HI - B_LO - 5))
	if spotOK(def, x, z, yaw, B_LO, B_HI) then
		x = math.floor(x * 2 + 0.5) / 2
		lowIdx += 1
		if build(def, kind, fBasse, lowIdx, x, z, yaw) then register(x, z, def, yaw); lowB += 1 end
	end
	if lowB >= 34 then break end
end
note(("   elements bas : %d en bande A (|z| %.1f a %.1f), %d en bande B (|z| %.0f a %.0f), %d pas sautes en bande A ; %d pieces cumulees."):format(lowA, A_LO, A_HI, lowB, B_LO, B_HI, lowSkip, nParts))

-- ---------------------------------------------------------------- 5. plaques de rides de sable
local rideDef = { w = 9.0, d = 5.6, top = 0.06, novis = true, gap = 1.2, f = nil }
local ridePatches, rideTries = 0, 0
while nParts < MAX_PARTS and rideTries < 500 and ridePatches < 24 do
	rideTries += 1
	local sgn = rideTries % 2 == 0 and 1 or -1
	local inA = rng:NextInteger(1, 4) == 1
	local zlo, zhi = inA and A_LO or 34.0, inA and A_HI or 64.0
	local x = X_MIN + 8 + rng:NextNumber() * (X_MAX - X_MIN - 16)
	local z = sgn * (zlo + 2.9 + rng:NextNumber() * math.max(0, zhi - zlo - 5.8))
	local def = { w = rideDef.w, d = rideDef.d, top = rideDef.top, novis = true, gap = rideDef.gap, f = function(par, B) rides(par, B, rng) end }
	if spotOK(def, x, z, 0, zlo, zhi) then
		x = math.floor(x * 2 + 0.5) / 2
		if build(def, "Rides", fRides, ridePatches + 1, x, z, 0) then register(x, z, def, 0); ridePatches += 1 end
	end
end
local ridesParts = 0
for _, d in fRides:GetDescendants() do if d:IsA("BasePart") then ridesParts += 1 end end
note(("   rides : %d plaque(s) de 6 cretes (%d pieces) ; %d pieces au total."):format(ridePatches, ridesParts, nParts))

-- ---------------------------------------------------------------- controles de fin
local nScript, nHl, nCollide, nShadow, nTall, nMid, nLane, nStrip, nFar, nFloat, nLow, nQuery = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
for _, d in root:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
	if d:IsA("BasePart") then
		if d.CanCollide then nCollide += 1 end
		if d.CastShadow then nShadow += 1 end
		local ground = d:IsDescendantOf(fMouille) or d:IsDescendantOf(fRides)
		if ground and d.CanQuery then nQuery += 1 end
		local cf, s = d.CFrame, d.Size
		local hy = (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
		local hz = (math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z) / 2
		local az = math.abs(cf.Position.Z)
		local top, bottom = cf.Position.Y + hy, cf.Position.Y - hy
		if bottom < -0.05 then nFloat += 1 end
		if not ground then
			if top > LOW_TOP and math.abs(cf.Position.X - WIN_X) <= CORRIDOR then nTall += 1 end
			if top > 1.5 and math.abs(cf.Position.X - WIN_X) <= MIDZONE then nMid += 1 end
			if az - hz < 19.9 then nLane += 1 end
			if az + hz > 90.5 then nFar += 1 end
			if bottom < 6 then
				for _, st in STRIPS do
					if az + hz > st[1] and az - hz < st[2] then nStrip += 1; break end
				end
			end
			if d:IsDescendantOf(fBasse) and top > 1.5 then nLow += 1 end
		else
			if az - hz < 19.9 then nLane += 1 end
		end
	end
end
-- z-fighting : dessus plats alignes, meme hauteur, couleurs differentes, recouvrement
local buckets = {}
for _, p in root:GetDescendants() do
	if p:IsA("Part") and p.Shape == Enum.PartType.Block then
		local cf = p.CFrame
		if math.abs(cf.UpVector.Y) > 0.999 and (math.abs(cf.RightVector.X) > 0.999 or math.abs(cf.RightVector.Z) > 0.999) then
			local hy = p.Size.Y / 2
			local k = math.floor((cf.Position.Y + hy) * 1000 + 0.5)
			local ex = math.abs(cf.RightVector.X) > 0.5 and p.Size.X / 2 or p.Size.Z / 2
			local ez = math.abs(cf.RightVector.X) > 0.5 and p.Size.Z / 2 or p.Size.X / 2
			buckets[k] = buckets[k] or {}
			table.insert(buckets[k], { p = p, xa = cf.Position.X - ex, xb = cf.Position.X + ex, za = cf.Position.Z - ez, zb = cf.Position.Z + ez, hex = p.Color:ToHex() })
		end
	end
end
local zf, zfex = 0, {}
for _, list in buckets do
	for i = 1, #list do
		for j = i + 1, #list do
			local a, b = list[i], list[j]
			if a.hex ~= b.hex and math.min(a.xb, b.xb) - math.max(a.xa, b.xa) > 0.05 and math.min(a.zb, b.zb) - math.max(a.za, b.za) > 0.05 then
				zf += 1
				if #zfex < 4 then zfex[#zfex + 1] = a.p.Parent.Name .. "/" .. a.p.Name .. " ~ " .. b.p.Name end
			end
		end
	end
end
-- rayons de la rue vers les vitres des navires : le V3 ne doit en arreter aucun
local incl = RaycastParams.new()
incl.FilterType = Enum.RaycastFilterType.Include
incl.FilterDescendantsInstances = { root }
local rays, blocked = 0, 0
for _, sg in { 1, -1 } do
	for ox = 2756, 2854, 14 do
		for _, oy in { 3.2, 5.4 } do
			local o = Vector3.new(ox, oy, sg * 12)
			for tx = 2770, 2840, 10 do
				for _, ty in { 3, 10, 20, 30 } do
					rays += 1
					if workspace:Raycast(o, Vector3.new(tx, ty, sg * 118.6) - o, incl) then blocked += 1 end
				end
			end
		end
	end
end
local kinds = {}
for k, n in counts do kinds[#kinds + 1] = k .. " x" .. n end
table.sort(kinds)
note(("[MAP009 12] fait : %d pieces ajoutees (budget annonce : environ 1 500, plafond %d) ; types : %s."):format(nParts, MAX_PARTS, table.concat(kinds, ", ")))
if #skipped > 0 then note(("   sautes : %s."):format(table.concat(skipped, " ; "))) end
note(("   controles : scripts %d, Highlight %d, CanCollide actif %d, CastShadow actif %d (0 attendu) ; plaques du sol avec CanQuery actif : %d (0)."):format(nScript, nHl, nCollide, nShadow, nQuery))
note(("   pieces a plus de %.1f de haut dans les %d studs du centre des vitres : %d (0) ; a plus de 1,5 dans les %d studs : %d (0) ; dans la voie libre |z| < 20 : %d (0) ; sur un trajet de passants : %d (0) ; au-dela de |z| 90,5 : %d (0) ; sous le sol : %d (0) ; element bas de plus de 1,5 : %d (0) ; z-fighting : %d paire(s) %s."):format(
	LOW_TOP, CORRIDOR, nTall, MIDZONE, nMid, nLane, nStrip, nFar, nFloat, nLow, zf, #zfex > 0 and ("(" .. table.concat(zfex, " ; ") .. ")") or ""))
note(("   rayons de la rue vers les vitres : %d lances, %d arrete(s) par le V3 (0 attendu, 300 minimum)."):format(rays, blocked))
if stopped then note("   ECART : plafond de pieces atteint, des elements n'ont pas ete poses.") end
if #skipped > 3 then note("   ECART : plus de 3 elements saute(s) : regarder ce qui occupe la plage.") end
if nTall > 0 or nMid > 0 or nLane > 0 or nStrip > 0 or nFar > 0 or nFloat > 0 or nLow > 0 or zf > 0 or blocked > 0 or nCollide > 0 or nShadow > 0 or nQuery > 0 or nScript > 0 or nHl > 0 then
	note("   ECART : un controle n'est pas a zero, voir ci-dessus.")
end
pilote:SetAttribute("MAP009_Z2_DECOR3", true)
CS:SetWaypoint("map009_12 fin")
return fin()

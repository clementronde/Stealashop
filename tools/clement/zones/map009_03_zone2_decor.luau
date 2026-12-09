--!nocheck
-- MAP-009, script 03 : zone 2 (pirate), sable moins vide (map-zones, 08/12). A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, APRES map009_01.
-- Demande de Clement (08/12) : « rendre la zone desert avec un peu plus d'elements de decor, parce que la elle fait vide. Peut-etre des bouees, des choses sur le
-- sable, des ballons de plage, etc. ».
-- Contenu (tout en Parts, DA de la zone 1 : Plastic + MaterialVariant « Studs » (tenons a ombrage en L) quand il existe, couleurs saturees, or du decor #C39443,
-- aucun texte, aucun arbre, aucun pack) : 12 grappes de plage sur les epaules du sable de la rue (A coin de plage : parasol, serviettes, seau, pelle, ballon ;
-- B chateau de sable avec seau, pelle, etoiles de mer, crabe ; C naufrage : coffre, tonneaux, cordage, ancre ; D filet de peche, bouee, cordage ; E transats et
-- parasol ; F tonneaux et caisses), 2 grappes basses au milieu (etoiles de mer, coquillages, crabe : moins de 1,3 de haut, elles ne bouchent jamais une vitre)
-- et jusqu'a 6 bouees dans la lagune (a la vue de la rue seulement).
-- Regles tenues : voie libre au milieu (|z| < 36), rien sur les trajets des passants (z = +-30 et +-69), rien dans les 62 studs de chaque cote du centre de la
-- vitre des navires (x 2805) sauf les grappes basses, 12 studs libres devant les vitres respectes d'office (decor a |z| <= 59, vitres a |z| = 118,6),
-- chaque grappe testee : sol de sable plat a y 0, aucune piece existante dans son emprise, visible depuis la rue par au moins un rayon ; sinon elle glisse
-- de +-6 ou +-12 studs, sinon elle est sautee et le compte rendu le dit.
-- Budget : un peu moins de 450 pieces, sans collision ni ombre. Aucun Script, aucun Highlight, aucun tag.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-08_MAP009_zone2_decor (le dossier Decor_Plage s'il existe, sinon rien a sauvegarder : le script n'ajoute qu'un dossier).
-- Un second lancement ne fait rien (attribut MAP009_Z2_DECOR) ; REJOUER = true le refait (supprime Decor_Plage puis le reconstruit).
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE2_PIRATE_V6"
local DATE = "2026-12-08"
local REJOUER = false
local SEED = 9
local WIN_X = 2805            -- centre des vitres des navires (apres MAP-008)
local TALL_BAN = 62           -- pas de decor haut a moins de 62 studs du centre des vitres
local MAX_PARTS = 600
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 03] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not (pilote and pilote:FindFirstChild("Sol_Z2") and pilote:FindFirstChild("Navires")) then
	note("[MAP009 03] ARRET : pilote de la zone 2 incomplet. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute("MAP009_Z2_DECOR") and not REJOUER then
	note("[MAP009 03] deja fait (attribut MAP009_Z2_DECOR) : rien a faire.")
	return fin()
end
if not pilote:GetAttribute("MAP009_Z2_COUPURE") then
	note("[MAP009 03] ATTENTION : map009_01 n'a pas ete lance (pas d'attribut MAP009_Z2_COUPURE) ; le decor est pose quand meme, mais la route de transition n'est pas encore du sable.")
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local MS = game:GetService("MaterialService")
CS:SetWaypoint("map009_03 debut")
local STUDS_OK = MS:FindFirstChild("Studs") ~= nil

local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local old = pilote:FindFirstChild("Decor_Plage")
if old then
	local bname = DATE .. "_MAP009_zone2_decor"
	local nm, kk = bname, 1
	while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
	local bk = old:Clone(); bk.Name = nm; bk.Parent = mb
	note(("[MAP009 03] sauvegarde de l'ancien Decor_Plage : MapBackups/%s (%d descendants), puis remplace."):format(nm, #bk:GetDescendants()))
	old:Destroy()
else
	note("[MAP009 03] pas d'ancien Decor_Plage : rien a sauvegarder (le script n'ajoute qu'un dossier).")
end
local root = Instance.new("Folder")
root.Name = "Decor_Plage"
root.Parent = pilote

-- ---------------------------------------------------------------- aides de construction
local function hex(h) return Color3.fromHex(h) end
local SAND = "E7C77E"
local RED, CREAM, BLUE, TEAL, YELLOW, GREEN, ORANGE, BROWN, WOOD, DARK, GOLD, PINK, NAVY, STEEL, ROPE =
	"C8362C", "FFF4D9", "2F6FB5", "2FA6A6", "F2B53B", "2FA36B", "E8782A", "6B3E1F", "B5793C", "3A2E2E", "C39443", "E05A7B", "1E3F8A", "4A4F5A", "C9A66B"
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
-- cylindre debout : diametre, hauteur, centre
local function cylV(parent, name, d, h, cf, color)
	return P(parent, name, Vector3.new(h, d, d), cf * CFrame.Angles(0, 0, math.pi / 2), color, CYL)
end
local function ball(parent, name, d, cf, color)
	return P(parent, name, Vector3.new(d, d, d), cf, color, BALL)
end
local function T(x, y, z, yawDeg) return CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(yawDeg or 0), 0) end

-- ---------------------------------------------------------------- objets (B = repere local, y 0 = dessus du sable)
local function parasol(par, B, c1, c2)
	cylV(par, "Parasol_Mat", 0.36, 7.2, B * T(0, 3.6, 0), WOOD)
	cylV(par, "Parasol_Toile1", 10.4, 0.5, B * T(0, 6.55, 0), c1)
	cylV(par, "Parasol_Toile2", 7.2, 0.5, B * T(0, 7.03, 0), c2)
	cylV(par, "Parasol_Toile3", 3.6, 0.5, B * T(0, 7.51, 0), c1)
	ball(par, "Parasol_Pommeau", 0.7, B * T(0, 8.0, 0), GOLD)
end
local function serviette(par, B, c1, c2)
	P(par, "Serviette", Vector3.new(4.6, 0.12, 7.0), B * T(0, 0.06, 0), c1)
	for i, x in { -1.4, 0, 1.4 } do P(par, "Serviette_Bande" .. i, Vector3.new(0.55, 0.04, 7.0), B * T(x, 0.14, 0), c2) end
end
local function ballon(par, B, c1, c2)
	ball(par, "Ballon", 2.2, B * T(0, 1.08, 0), c1)
	cylV(par, "Ballon_Bande1", 2.23, 0.5, B * T(0, 1.08, 0), c2)
	P(par, "Ballon_Bande2", Vector3.new(0.5, 2.23, 2.23), B * T(0, 1.08, 0), CREAM, CYL)
end
local function seau(par, B, c)
	cylV(par, "Seau", 1.9, 1.5, B * T(0, 0.75, 0), c)
	cylV(par, "Seau_Bord", 2.1, 0.2, B * T(0, 1.4, 0), c == RED and "8E1C22" or "1E3F8A")
	cylV(par, "Seau_Sable", 1.7, 0.1, B * T(0, 1.42, 0), "D9B66A")
end
local function pelle(par, B, c)
	P(par, "Pelle_Manche", Vector3.new(2.6, 0.16, 0.16), B * T(0, 0.08, 0), WOOD)
	P(par, "Pelle_Lame", Vector3.new(1.0, 0.1, 0.9), B * T(1.75, 0.05, 0), c)
end
local function chateau(par, B)
	P(par, "Chateau_Base", Vector3.new(5.0, 1.0, 5.0), B * T(0, 0.5, 0), "D9B66A")
	P(par, "Chateau_Haut", Vector3.new(3.4, 1.1, 3.4), B * T(0, 1.5, 0), "E3C27A")
	for i, c in { { 2.0, 2.0 }, { -2.0, 2.0 }, { 2.0, -2.0 }, { -2.0, -2.0 } } do
		cylV(par, "Chateau_Tour" .. i, 1.2, 2.4, B * T(c[1], 1.2, c[2]), "D2AE63")
		cylV(par, "Chateau_Toit" .. i, 1.45, 0.35, B * T(c[1], 2.56, c[2]), "B8914F")
	end
	for i, c in { { 1.4, 1.4 }, { -1.4, 1.4 }, { 1.4, -1.4 }, { -1.4, -1.4 } } do
		P(par, "Chateau_Creneau" .. i, Vector3.new(0.7, 0.5, 0.7), B * T(c[1], 2.3, c[2]), "E3C27A")
	end
	P(par, "Chateau_Porte", Vector3.new(0.9, 1.0, 0.1), B * T(0, 0.5, -2.54), "6B4A2A")
	P(par, "Chateau_Hampe", Vector3.new(0.1, 2.2, 0.1), B * T(0, 3.15, 0), WOOD)
	P(par, "Chateau_Fanion", Vector3.new(1.1, 0.7, 0.06), B * T(0.62, 3.9, 0), RED)
end
local function coquillage(par, B, c)
	cylV(par, "Coquillage", 0.9, 0.22, B * T(0, 0.11, 0), c)
	ball(par, "Coquillage_Charniere", 0.35, B * T(0, 0.18, -0.35), CREAM)
end
local function etoile(par, B, c)
	for k = 0, 4 do P(par, "Etoile_Bras" .. k, Vector3.new(0.34, 0.14, 1.3), B * T(0, 0.07, 0) * CFrame.Angles(0, math.rad(k * 72), 0) * CFrame.new(0, 0, -0.55), c) end
	cylV(par, "Etoile_Centre", 0.7, 0.18, B * T(0, 0.09, 0), c)
end
local function crabe(par, B)
	P(par, "Crabe_Corps", Vector3.new(1.6, 0.55, 1.1), B * T(0, 0.46, 0), "D9482B")
	P(par, "Crabe_Carapace", Vector3.new(1.3, 0.2, 0.9), B * T(0, 0.8, 0), "E85A3A")
	for i, s in { -1, 1 } do
		P(par, "Crabe_Oeil" .. i, Vector3.new(0.1, 0.3, 0.1), B * T(s * 0.35, 1.05, -0.4), "1B1B24")
		P(par, "Crabe_Bras" .. i, Vector3.new(0.2, 0.2, 0.7), B * T(s * 0.9, 0.55, -0.75), "D9482B")
		P(par, "Crabe_Pince" .. i, Vector3.new(0.55, 0.35, 0.5), B * T(s * 1.0, 0.55, -1.2), "E85A3A")
		for j, z in { -0.25, 0.1, 0.45 } do
			P(par, ("Crabe_Patte%d_%d"):format(i, j), Vector3.new(0.8, 0.12, 0.12), B * T(s * 1.15, 0.24, z) * CFrame.Angles(0, 0, s * math.rad(20)), "B8381F")
		end
	end
end
local function coffre(par, B)
	P(par, "Coffre_Corps", Vector3.new(3.0, 1.4, 1.9), B * T(0, 0.7, 0), BROWN)
	P(par, "Coffre_Couvercle", Vector3.new(3.04, 0.6, 1.94), B * T(0, 1.7, 0), "8A5A2B")
	for i, x in { -0.9, 0.9 } do
		P(par, "Coffre_Ferrure" .. i, Vector3.new(0.32, 1.45, 2.0), B * T(x, 0.72, 0), GOLD)
		P(par, "Coffre_FerrureH" .. i, Vector3.new(0.34, 0.64, 2.04), B * T(x, 1.7, 0), GOLD)
	end
	P(par, "Coffre_Serrure", Vector3.new(0.5, 0.6, 0.12), B * T(0, 1.35, -1.0), GOLD)
	for i, c in { { -0.6, -1.7 }, { 0.2, -1.9 }, { 0.9, -1.6 }, { 0.3, -1.3 } } do
		cylV(par, "Piece" .. i, 0.7, 0.08, B * T(c[1], 0.04, c[2]), GOLD)
	end
end
local function tonneau(par, B)
	cylV(par, "Tonneau", 2.2, 2.8, B * T(0, 1.4, 0), "7A4A24")
	cylV(par, "Tonneau_Cercle1", 2.34, 0.22, B * T(0, 0.75, 0), DARK)
	cylV(par, "Tonneau_Cercle2", 2.34, 0.22, B * T(0, 2.05, 0), DARK)
	cylV(par, "Tonneau_Fond", 1.9, 0.1, B * T(0, 2.82, 0), "8A5A2B")
end
local function caisse(par, B)
	P(par, "Caisse", Vector3.new(2.2, 2.0, 2.2), B * T(0, 1.0, 0), WOOD)
	P(par, "Caisse_Sangle1", Vector3.new(2.26, 0.22, 2.26), B * T(0, 0.4, 0), DARK)
	P(par, "Caisse_Sangle2", Vector3.new(2.26, 0.22, 2.26), B * T(0, 1.6, 0), DARK)
end
local function cordage(par, B)
	cylV(par, "Cordage", 2.6, 0.32, B * T(0, 0.16, 0), ROPE)
	cylV(par, "Cordage_Trou", 1.1, 0.36, B * T(0, 0.18, 0), "D9B66A")
	P(par, "Cordage_Bout", Vector3.new(1.4, 0.12, 0.14), B * T(2.0, 0.06, 0.5) * CFrame.Angles(0, math.rad(20), 0), ROPE)
end
local function ancre(par, B)
	P(par, "Ancre_Fut", Vector3.new(5.0, 0.5, 0.5), B * T(0, 0.25, 0), STEEL)
	P(par, "Ancre_Jas", Vector3.new(0.5, 0.5, 3.2), B * T(2.2, 0.77, 0), "5B606C")
	for i, s in { -1, 1 } do
		P(par, "Ancre_Bras" .. i, Vector3.new(2.4, 0.5, 0.5), B * T(-2.0, 0.25, s * 0.85) * CFrame.Angles(0, s * math.rad(-40), 0), STEEL)
		P(par, "Ancre_Patte" .. i, Vector3.new(0.9, 0.5, 1.0), B * T(-2.9, 0.25, s * 1.65), "5B606C")
	end
	cylV(par, "Ancre_Anneau", 1.2, 0.25, B * T(2.9, 0.13, 0), STEEL)
	cylV(par, "Ancre_Anneau_Trou", 0.6, 0.29, B * T(2.9, 0.15, 0), "D9B66A")
end
local function filet(par, B)
	for i, s in { -1, 1 } do cylV(par, "Filet_Poteau" .. i, 0.35, 4.2, B * T(s * 3.5, 2.1, 0), WOOD) end
	P(par, "Filet_CordeHaut", Vector3.new(7.0, 0.1, 0.1), B * T(0, 3.9, 0), ROPE)
	P(par, "Filet_CordeBas", Vector3.new(7.0, 0.1, 0.1), B * T(0, 1.1, 0), ROPE)
	for i, y in { 1.8, 2.5 } do P(par, "Filet_Maille" .. i, Vector3.new(7.0, 0.07, 0.07), B * T(0, y, 0), ROPE) end
	for i = 0, 8 do P(par, "Filet_Fil" .. i, Vector3.new(0.07, 2.8, 0.07), B * T(-3.2 + i * 0.8, 2.5, 0), ROPE) end
	for i, x in { -2.4, -0.8, 0.8, 2.4 } do ball(par, "Filet_Flotteur" .. i, 0.5, B * T(x, 4.08, 0), i % 2 == 0 and CREAM or RED) end
end
local function bouee_sable(par, B)
	for k = 0, 7 do
		local a = math.rad(k * 45)
		P(par, "Bouee_" .. k, Vector3.new(0.9, k % 2 == 0 and 0.55 or 0.5, 0.82), B * CFrame.new(math.cos(a) * 1.5, (k % 2 == 0 and 0.275 or 0.25), math.sin(a) * 1.5) * CFrame.Angles(0, -a, 0), k % 2 == 0 and RED or CREAM)
	end
end
local function bouee_eau(par, B)
	cylV(par, "Bouee_Base", 2.8, 0.7, B * T(0, -0.15, 0), RED)
	cylV(par, "Bouee_Milieu", 2.4, 0.7, B * T(0, 0.53, 0), CREAM)
	cylV(par, "Bouee_Haut", 2.0, 0.7, B * T(0, 1.21, 0), RED)
	cylV(par, "Bouee_Mat", 0.16, 2.0, B * T(0, 2.55, 0), DARK)
	ball(par, "Bouee_Feu", 0.6, B * T(0, 3.7, 0), GOLD)
end
local function transat(par, B, c1, c2)
	P(par, "Transat_Assise", Vector3.new(2.0, 0.12, 2.0), B * T(0, 0.66, 0.4), c1)
	P(par, "Transat_Dossier", Vector3.new(2.0, 0.12, 2.4), B * T(0, 1.69, 2.0) * CFrame.Angles(math.rad(-60), 0, 0), c2)
	for i, c in { { -0.9, -0.5 }, { 0.9, -0.5 }, { -0.9, 1.3 }, { 0.9, 1.3 } } do P(par, "Transat_Pied" .. i, Vector3.new(0.15, 0.6, 0.15), B * T(c[1], 0.3, c[2]), WOOD) end
end

-- ---------------------------------------------------------------- grappes
local rng = Random.new(SEED)
local function yaw() return rng:NextInteger(-35, 35) end
local CL = {}
CL.A = function(par, B)
	parasol(par, B * T(0, 0, 0), RED, CREAM)
	serviette(par, B * T(-2.6, 0, 3.0, 12), BLUE, CREAM)
	serviette(par, B * T(3.2, 0, 2.6, -14), YELLOW, RED)
	seau(par, B * T(-4.6, 0, -2.2), RED)
	pelle(par, B * T(-6.0, 0, -0.4, 30), BLUE)
	ballon(par, B * T(4.6, 0, -2.8), RED, BLUE)
	coquillage(par, B * T(-1.4, 0, -3.6), PINK)
	coquillage(par, B * T(1.8, 0, -4.4, 40), CREAM)
	coquillage(par, B * T(0.4, 0, 5.8, 70), ORANGE)
end
CL.B = function(par, B)
	chateau(par, B * T(0, 0, 0))
	seau(par, B * T(4.0, 0, -2.2), BLUE)
	pelle(par, B * T(3.6, 0, 1.6, -20), RED)
	etoile(par, B * T(-3.8, 0, -3.8, 20), ORANGE)
	etoile(par, B * T(5.2, 0, 3.2, 50), PINK)
	crabe(par, B * T(-4.2, 0, 2.8, 150))
	coquillage(par, B * T(-1.6, 0, 4.6), CREAM)
	coquillage(par, B * T(1.0, 0, -4.6, 30), PINK)
end
CL.C = function(par, B)
	coffre(par, B * T(0, 0, 0, 20))
	tonneau(par, B * T(-4.2, 0, -1.6))
	tonneau(par, B * T(-5.2, 0, 1.2))
	cordage(par, B * T(3.8, 0, -2.4))
	ancre(par, B * T(2.0, 0, 4.0, 70))
	coquillage(par, B * T(-2.2, 0, 3.6), CREAM)
	coquillage(par, B * T(2.6, 0, -4.6, 60), ORANGE)
end
CL.D = function(par, B)
	filet(par, B * T(0, 0, -3.4))
	bouee_sable(par, B * T(-1.4, 0, 2.0))
	cordage(par, B * T(3.4, 0, 2.6))
	etoile(par, B * T(-4.4, 0, 3.6, 10), PINK)
	coquillage(par, B * T(5.2, 0, -0.6), CREAM)
	coquillage(par, B * T(0.8, 0, 5.4, 35), ORANGE)
end
CL.E = function(par, B)
	transat(par, B * T(-2.6, 0, -1.6, 190), BLUE, CREAM)
	transat(par, B * T(2.6, 0, -1.6, 170), RED, CREAM)
	parasol(par, B * T(0, 0, 4.6), YELLOW, RED)
	ballon(par, B * T(5.6, 0, 2.0), TEAL, CREAM)
	serviette(par, B * T(-5.0, 0, 3.2, 20), GREEN, CREAM)
end
CL.F = function(par, B)
	tonneau(par, B * T(0, 0, 0))
	tonneau(par, B * T(2.5, 0, 0.4))
	tonneau(par, B * T(1.2, 0, 2.5))
	caisse(par, B * T(-2.8, 0, 0.8, 15))
	caisse(par, B * T(-2.2, 0, -2.4, -20))
	cordage(par, B * T(2.0, 0, -3.4))
	coquillage(par, B * T(4.8, 0, 3.0), PINK)
end
CL.G = function(par, B)
	etoile(par, B * T(-2.2, 0, 0.6, 15), ORANGE)
	etoile(par, B * T(2.6, 0, -0.8, 40), PINK)
	coquillage(par, B * T(-0.6, 0, 2.2), CREAM)
	coquillage(par, B * T(0.8, 0, -2.2, 60), PINK)
	coquillage(par, B * T(3.6, 0, 1.8, 20), ORANGE)
	coquillage(par, B * T(-3.4, 0, -1.6, 80), CREAM)
	crabe(par, B * T(0.4, 0, 0.2, 200))
end
local TALL = { A = true, B = true, C = true, D = true, E = true, F = true, G = false }
-- (x, signe de z, type) ; z = signe * 50 : entre la voie libre (|z| < 36) et la promenade (z = +-69)
local PLAN = {
	{ 2650, 1, "A" }, { 2650, -1, "C" }, { 2695, 1, "E" }, { 2695, -1, "B" }, { 2735, 1, "D" }, { 2735, -1, "F" },
	{ 2878, 1, "B" }, { 2878, -1, "E" }, { 2922, 1, "F" }, { 2922, -1, "A" }, { 2962, 1, "C" }, { 2962, -1, "D" },
	{ 2782, 1, "G" }, { 2830, -1, "G" },
}

-- ---------------------------------------------------------------- controles de place
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = { root }
local function groundOK(x, z)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { root }
	local r = workspace:Raycast(Vector3.new(x, 6, z), Vector3.new(0, -12, 0), params)
	return r ~= nil and math.abs(r.Position.Y) < 0.06 and r.Material == Enum.Material.Sand and r.Instance:IsDescendantOf(pilote)
end
local function emprise(x, z, rad)
	local hits = workspace:GetPartBoundsInBox(CFrame.new(x, 4.6, z), Vector3.new(rad * 2, 8.6, rad * 2), ovp)
	local n = 0
	for _, p in hits do if p.Transparency < 0.95 and not p:IsDescendantOf(root) then n += 1 end end
	return n
end
local function visible(x, z, top)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { root }
	local sgn = z >= 0 and 1 or -1
	local target = Vector3.new(x, top, z)
	for _, o in { Vector3.new(x, 5.4, 0), Vector3.new(x, 5.4, sgn * 20), Vector3.new(x - 14, 5.4, 0), Vector3.new(x + 14, 5.4, 0) } do
		local dir = target - o
		local res = workspace:Raycast(o, dir, params)
		if not res or (res.Position - target).Magnitude < 0.6 then return true end
		-- le rayon touche l'objet lui-meme (il est dans root, donc exclu) : si quelque chose d'autre le coupe on essaie l'origine suivante
	end
	return false
end
local function cornerOK(x, tall)
	if not tall then return true end
	return math.abs(x - WIN_X) > TALL_BAN
end

-- ---------------------------------------------------------------- pose des grappes
local placed, skipped = {}, {}
for i, plan in PLAN do
	local x0, sgn, kind = plan[1], plan[2], plan[3]
	local z = sgn * 50
	local ok = false
	for _, dx in { 0, 6, -6, 12, -12 } do
		local x = x0 + dx
		if cornerOK(x, TALL[kind]) and groundOK(x, z) and emprise(x, z, kind == "G" and 5 or 8.5) == 0 and visible(x, z, kind == "G" and 1.2 or 3) then
			local f = Instance.new("Folder")
			f.Name = ("Grappe_%02d_%s_%s"):format(i, kind, sgn > 0 and "N" or "S")
			f.Parent = root
			local B = CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(yaw()), 0)
			CL[kind](f, B)
			placed[#placed + 1] = ("%s a x %d, z %d"):format(f.Name, x, z)
			ok = true
			break
		end
	end
	if not ok then skipped[#skipped + 1] = ("%s (x %d, z %d)"):format(kind, x0, z) end
end

-- bouees dans la lagune : a la vue de la rue seulement
local buoys, buoyTry = 0, 0
local lagon = pilote.Sol_Z2:FindFirstChild("Eau")
for _, x in { 2652, 2700, 2930, 2972 } do
	for _, sgn in { 1, -1 } do
		if buoys < 6 then
			for _, zc in { 90, 104, 150, 200, 255 } do
				local z = sgn * zc
				buoyTry += 1
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { root }
				local r = workspace:Raycast(Vector3.new(x, 6, z), Vector3.new(0, -14, 0), params)
				local overLagoon = r ~= nil and r.Instance.Name:match("^Fond_Bassin") ~= nil
				if overLagoon and emprise(x, z, 3.2) == 0 and visible(x, z, 3.7) then
					local f = Instance.new("Folder")
					f.Name = ("Bouee_%d_%s"):format(buoys + 1, sgn > 0 and "N" or "S")
					f.Parent = root
					bouee_eau(f, CFrame.new(x, 0, z))
					buoys += 1
					placed[#placed + 1] = ("%s a x %d, z %d"):format(f.Name, x, z)
					break
				end
			end
		end
	end
end

-- ---------------------------------------------------------------- controles de fin
local nScript, nHl, nCollide, nShadow = 0, 0, 0, 0
for _, d in root:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
	if d:IsA("BasePart") then
		if d.CanCollide then nCollide += 1 end
		if d.CastShadow then nShadow += 1 end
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
				if #zfex < 3 then zfex[#zfex + 1] = a.p.Name .. " / " .. b.p.Name end
			end
		end
	end
end
note(("[MAP009 03] %d grappe(s)/bouee(s) posee(s), %d grappe(s) sautee(s) %s, %d bouee(s) dans la lagune (%d essais)."):format(#placed, #skipped, #skipped > 0 and ("(" .. table.concat(skipped, ", ") .. ")") or "", buoys, buoyTry))
for _, l in placed do note("   " .. l) end
note(("   pieces : %d (plafond %d) ; scripts %d, Highlight %d ; CanCollide actif sur %d piece(s), CastShadow actif sur %d (doivent etre 0) ; z-fighting : %d paire(s) %s."):format(nParts, MAX_PARTS, nScript, nHl, nCollide, nShadow, zf, #zfex > 0 and ("(" .. table.concat(zfex, " ; ") .. ")") or ""))
if nParts > MAX_PARTS then note("   ECART : plus de pieces que le plafond, alleger les grappes.") end
if #skipped > 4 then note("   ECART : plus de 4 grappes sautees : regarder ce qui occupe la rue (Decor existant, ou sol qui n'est pas du sable a y 0).") end
pilote:SetAttribute("MAP009_Z2_DECOR", true)
CS:SetWaypoint("map009_03 fin")
return fin()

--!nocheck
-- MAP-009, script 08 : zone 2 (pirate), la plage garnie en grand (deuxieme passe, map-zones, 09/12). A lancer en Edit dans le DEV, SANS Play,
-- par l'executant Studio, APRES les scripts 01 a 07. Les scripts 01 a 07 ne se relancent pas.
-- Retour du Chef (09/12) : les 14 grappes du script 03 sont minuscules contre une rue de 240 studs ; vue de la sortie, la plage reste vide.
-- Ce que fait le script : ajoute un dossier Decor_Plage_V2 dans le pilote de la zone 2, SANS toucher a Decor_Plage (choix : garder, parce que c'est le plus sur :
-- rien a detruire, les petits elements demandes (serviettes, seaux, coquillages, ballons) restent tels qu'ils sont, et le script 03 est deja sauvegarde ;
-- chaque nouvelle grappe se place autour des anciennes, qu'elle voit comme des pieces existantes). Une copie de Decor_Plage est quand meme rangee dans MapBackups.
--   - 30 grappes de tailles variees, pas en ligne : 20 dans la bande interieure (|z| 34 a 64, entre les deux trajets des passants z = 30 et 69),
--     10 dans la bande exterieure pres de l'eau (|z| 74 a 88) ; des deux cotes, sur toute la longueur du sable (x 2618 a 3002).
--   - Elements hauts : palmiers en briques (3,4 a 6,3 de haut), tour de maitre-nageur (12), cabines de plage rayees (6,4), barques echouees, filet de volley,
--     dunes basses avec herbes, rochers, bois flotte, grands parasols (10,5), gros ballon (4,6 de diametre), plus des serviettes, seaux, pelles, coquillages, etoiles, crabes.
--   - Une ligne de bouees (poteaux, flotteurs et corde, 1,4 de haut) le long du bord de l'eau, sur chaque cote.
-- Regles : voie de course libre |z| < 20 (rien dedans) ; les bandes des trajets des passants (|z| 26,5 a 33,5 et 65,5 a 72,5) restent vides ; rien de plus de 4,5 de haut
-- dans les 62 studs de chaque cote du centre des vitres des navires (x 2805) ; decor a |z| <= 90 alors que les vitres sont a 118,6 (12 studs libres : la zone commence a 106,6) ;
-- chaque grappe est testee : sol de sable plat a y 0 sous cinq points de son empreinte, aucune piece existante dans son emprise, pas de chevauchement avec une autre grappe,
-- visible depuis la rue ; sinon elle glisse (de +-8, +-14, +-22 en x, de +-5 en z) et si rien ne va elle est sautee et le compte rendu le dit.
-- DA de la zone 1 : Plastic + MaterialVariant "Studs", couleurs saturees, or du decor #C39443, aucun texte. Aucun pack. Tout en Parts, sans collision ni ombre. Aucun Script, aucun Highlight.
-- Budget : environ 1 500 pieces ajoutees (plafond du script 1 800 : au-dela il arrete de poser et le dit).
-- Les palmiers sont des arbres : ils sont demandes par le Chef (09/12), a confirmer aupres de Clement (gout : pas d'arbres sauf demandes).
-- Sauvegarde : ServerStorage/MapBackups/2026-12-09_MAP009_zone2_decor_v2 (copie de Decor_Plage). Un second lancement ne fait rien (attribut MAP009_Z2_DECOR2).
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE2_PIRATE_V6"
local DATE = "2026-12-09"
local SEED = 17
local WIN_X = 2805
local CORRIDOR = 62               -- decor haut interdit a moins de 62 studs du centre des vitres
local LOW_TOP = 4.5               -- hauteur maximale dans ce couloir
local MAX_PARTS = 1800
local X_MIN, X_MAX = 2618, 3002
local STRIPS = { { 26.5, 33.5 }, { 65.5, 72.5 } }   -- trajets des passants (MAP-002), z = +-30 et +-69
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 08] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not (pilote and pilote:FindFirstChild("Sol_Z2") and pilote:FindFirstChild("Navires")) then
	note("[MAP009 08] ARRET : pilote de la zone 2 incomplet. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute("MAP009_Z2_DECOR2") then
	note("[MAP009 08] deja fait (attribut MAP009_Z2_DECOR2) : rien a faire.")
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local MS = game:GetService("MaterialService")
CS:SetWaypoint("map009_08 debut")
local STUDS_OK = MS:FindFirstChild("Studs") ~= nil

local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local old = pilote:FindFirstChild("Decor_Plage")
if old then
	local bname = DATE .. "_MAP009_zone2_decor_v2"
	local nm, kk = bname, 1
	while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
	local bk = old:Clone(); bk.Name = nm; bk.Parent = mb
	note(("[MAP009 08] sauvegarde : MapBackups/%s (copie de Decor_Plage, %d descendants) ; Decor_Plage reste en place."):format(nm, #bk:GetDescendants()))
else
	note("[MAP009 08] ATTENTION : pas de Decor_Plage (script 03 non lance ?) ; le decor V2 est pose seul.")
end
local stray = pilote:FindFirstChild("Decor_Plage_V2")
if stray then stray:Destroy(); note("   un Decor_Plage_V2 isole (sans attribut) a ete remplace.") end
local root = Instance.new("Folder")
root.Name = "Decor_Plage_V2"
root.Parent = pilote

-- ---------------------------------------------------------------- aides de construction et objets du script 03 (copies telles quelles)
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

-- ---------------------------------------------------------------- nouveaux objets (B = repere local, y 0 = dessus du sable, face avant vers -Z)
local WOOD2, GREY1, GREY2, GREY3, DRIFT1, DRIFT2 = "8A5A2B", "6B6F78", "8A8F99", "5B606C", "A9906A", "8C7350"
local GREENS = { "3FA14A", "2E8A3E", "6FBF4A" }

local function parasolS(par, B, s, c1, c2)
	cylV(par, "Parasol_Mat", 0.4 * s, 7.2 * s, B * T(0, 3.6 * s, 0), WOOD)
	cylV(par, "Parasol_Toile1", 10.4 * s, 0.5 * s, B * T(0, 6.55 * s, 0), c1)
	cylV(par, "Parasol_Toile2", 7.2 * s, 0.5 * s, B * T(0, 7.03 * s, 0), c2)
	cylV(par, "Parasol_Toile3", 3.6 * s, 0.5 * s, B * T(0, 7.51 * s, 0), c1)
	ball(par, "Parasol_Pommeau", 0.7 * s, B * T(0, 8.0 * s, 0), GOLD)
end
local function ballonBig(par, B, d, c1, c2)
	ball(par, "Ballon", d, B * T(0, d / 2, 0), c1)
	cylV(par, "Ballon_Bande1", d * 1.012, d * 0.22, B * T(0, d / 2, 0), c2)
	P(par, "Ballon_Bande2", Vector3.new(d * 0.22, d * 1.012, d * 1.012), B * T(0, d / 2, 0), CREAM, CYL)
	cylV(par, "Ballon_Valve", d * 0.12, d * 0.05, B * T(0, d * 1.0 + 0.01, 0), DARK)
end
-- touffe d'herbes : n brins de hauteur h, penches vers l'exterieur
local function touffe(par, B, h, n)
	for k = 1, n do
		local a = (k / n) * math.pi * 2
		local dx, dz = math.cos(a), math.sin(a)
		local len = h * (0.65 + 0.35 * (((k * 7) % 3) / 2))
		local tilt = 14 + (k % 3) * 6
		P(par, "Herbe", Vector3.new(0.15, len, 0.15), B * CFrame.new(dx * 0.3, 0, dz * 0.3) * CFrame.Angles(math.rad(tilt * dz), 0, math.rad(-tilt * dx)) * CFrame.new(0, len / 2, 0), GREENS[k % 3 + 1])
	end
end
-- dune basse en trois etages de briques rondes, avec des herbes
local function dune(par, B, r)
	cylV(par, "Dune_1", r * 2, 0.6, B * T(0, 0.3, 0), "E0BE70")
	cylV(par, "Dune_2", r * 1.5, 0.6, B * T(r * 0.12, 0.9, r * 0.05), "E7C77E")
	cylV(par, "Dune_3", r * 0.95, 0.55, B * T(r * 0.2, 1.47, -r * 0.05), "EBCD86")
	touffe(par, B * T(r * 0.2, 1.74, 0), 1.6, 6)
	touffe(par, B * T(-r * 0.78, 0.6, r * 0.2), 1.3, 5)
	touffe(par, B * T(r * 0.78, 0.6, -r * 0.3), 1.2, 5)
end
-- palmier : tronc en tranches de briques rondes (deux bruns), couronne de feuilles, noix de coco ; H = hauteur du tronc, lean = inclinaison en x
local function palmier(par, B, H, lean)
	local n = math.max(4, math.floor(H / 0.9 + 0.5))
	local segH = H / n
	local function off(i) return lean * (i / n) ^ 1.6 end
	for i = 1, n do
		cylV(par, "Palmier_Tronc" .. i, 1.25 - 0.55 * (i / n), segH, B * T(off(i - 0.5), (i - 0.5) * segH, 0), i % 2 == 0 and "9A6A3A" or "84572B")
	end
	local cx = off(n)
	cylV(par, "Palmier_Cime", 0.9, 0.5, B * T(cx, H + 0.2, 0), "6B4A2A")
	local L = 2.2 + H * 0.28
	for k = 0, 6 do
		local yaw = k * 360 / 7
		P(par, "Palmier_Feuille" .. k, Vector3.new(0.95, 0.2, L), B * T(cx, H + 0.25, 0, yaw) * CFrame.Angles(math.rad(-28), 0, 0) * CFrame.new(0, 0, -L / 2), k % 2 == 0 and "2FA36B" or "1F8A4F")
		P(par, "Palmier_Foliole" .. k, Vector3.new(0.45, 0.14, L * 0.7), B * T(cx, H + 0.5, 0, yaw + 360 / 14) * CFrame.Angles(math.rad(-12), 0, 0) * CFrame.new(0, 0, -L * 0.35), "5BC46A")
	end
	for k = 0, 2 do
		local a = math.rad(k * 120 + 30)
		ball(par, "Palmier_Noix" .. k, 0.7, B * T(cx + math.cos(a) * 0.55, H - 0.25, math.sin(a) * 0.55), "6B3E1F")
	end
end
-- tour de maitre-nageur (12 de haut) : echelle et facade vers -Z
local function tour(par, B)
	for i, c in { { -2.2, -2.2 }, { 2.2, -2.2 }, { -2.2, 2.2 }, { 2.2, 2.2 } } do
		P(par, "Tour_Pied" .. i, Vector3.new(0.5, 5.2, 0.5), B * T(c[1], 2.6, c[2]), WOOD)
	end
	for i, y in { 1.4, 3.4 } do
		P(par, "Tour_TraverseAv" .. i, Vector3.new(4.4, 0.3, 0.3), B * T(0, y, -2.2), WOOD)
		P(par, "Tour_TraverseAr" .. i, Vector3.new(4.4, 0.3, 0.3), B * T(0, y, 2.2), WOOD)
		P(par, "Tour_TraverseG" .. i, Vector3.new(0.3, 0.3, 4.4), B * T(-2.2, y, 0), WOOD)
		P(par, "Tour_TraverseD" .. i, Vector3.new(0.3, 0.3, 4.4), B * T(2.2, y, 0), WOOD)
	end
	P(par, "Tour_Plateforme", Vector3.new(6.2, 0.35, 6.2), B * T(0, 5.375, 0), WOOD2)
	P(par, "Tour_MurArriere", Vector3.new(5.0, 3.0, 0.25), B * T(0, 7.05, 2.275), CREAM)
	for i, s in { -1, 1 } do P(par, "Tour_MurCote" .. i, Vector3.new(0.25, 3.0, 3.9), B * T(s * 2.375, 7.05, 0.35), CREAM) end
	P(par, "Tour_Rambarde", Vector3.new(5.0, 1.0, 0.25), B * T(0, 6.05, -1.7), RED)
	P(par, "Tour_Linteau", Vector3.new(5.0, 0.5, 0.25), B * T(0, 8.3, -1.7), CREAM)
	P(par, "Tour_Toit", Vector3.new(6.4, 0.4, 5.6), B * T(0, 8.75, 0.3), RED)
	P(par, "Tour_ToitBande", Vector3.new(6.5, 0.5, 1.0), B * T(0, 8.75, -1.9), CREAM)
	local bot, top = Vector3.new(0, 0, -4.4), Vector3.new(0, 5.55, -3.1)
	for i, s in { -0.6, 0.6 } do
		local a, b = bot + Vector3.new(s, 0, 0), top + Vector3.new(s, 0, 0)
		local len = (b - a).Magnitude
		P(par, "Tour_Echelle" .. i, Vector3.new(0.2, 0.2, len), CFrame.lookAt(B:PointToWorldSpace((a + b) / 2), B:PointToWorldSpace(b)), WOOD)
	end
	for k = 1, 6 do
		local p = bot:Lerp(top, k / 7)
		P(par, "Tour_Barreau" .. k, Vector3.new(1.4, 0.15, 0.15), B * T(p.X, p.Y, p.Z), WOOD)
	end
	P(par, "Tour_Mat", Vector3.new(0.12, 2.4, 0.12), B * T(2.6, 10.2, 2.3), WOOD)
	P(par, "Tour_Fanion", Vector3.new(1.5, 0.9, 0.08), B * T(3.4, 11.0, 2.3), RED)
end
-- cabine de plage rayee (6,4 de haut), facade vers -Z
local function cabine(par, B, c1, c2)
	P(par, "Cabine_Sol", Vector3.new(4.6, 0.3, 4.2), B * T(0, 0.15, 0), WOOD)
	for i = 1, 4 do
		P(par, "Cabine_Bande" .. i, Vector3.new(1.1, 4.6, 0.25), B * T(-1.65 + (i - 1) * 1.1, 2.6, -1.95), i % 2 == 1 and c1 or c2)
	end
	for i, s in { -1, 1 } do P(par, "Cabine_Mur" .. i, Vector3.new(0.25, 4.6, 3.9), B * T(s * 2.175, 2.6, 0.125), c1) end
	P(par, "Cabine_MurArriere", Vector3.new(4.4, 4.6, 0.25), B * T(0, 2.6, 2.075), c1)
	P(par, "Cabine_ToitG", Vector3.new(2.9, 0.3, 4.8), B * T(-1.2, 5.55, 0) * CFrame.Angles(0, 0, math.rad(28)), c2)
	P(par, "Cabine_ToitD", Vector3.new(2.9, 0.3, 4.8), B * T(1.2, 5.55, 0) * CFrame.Angles(0, 0, math.rad(-28)), c2)
	P(par, "Cabine_Faite", Vector3.new(0.55, 0.35, 4.9), B * T(0, 6.25, 0), c1)
	P(par, "Cabine_Porte", Vector3.new(1.5, 3.4, 0.1), B * T(0, 2.0, -2.12), "5A3A22")
	ball(par, "Cabine_Poignee", 0.2, B * T(0.5, 2.0, -2.23), GOLD)
	P(par, "Cabine_Marche", Vector3.new(2.0, 0.2, 0.9), B * T(0, 0.1, -2.6), WOOD2)
end
-- barque echouee : proue vers -X, monticule de sable sous la proue
local function barque(par, B, c1, c2)
	P(par, "Barque_Quille", Vector3.new(5.8, 0.3, 0.6), B * T(0, 0.15, 0), "5A3A22")
	P(par, "Barque_Fond", Vector3.new(6.0, 0.3, 2.0), B * T(0, 0.42, 0), WOOD)
	for i, s in { -1, 1 } do
		P(par, "Barque_Flanc" .. i, Vector3.new(6.4, 1.0, 0.28), B * T(0, 1.0, s * 1.02) * CFrame.Angles(math.rad(s * 14), 0, 0), c1)
		P(par, "Barque_Bord" .. i, Vector3.new(6.5, 0.22, 0.34), B * T(0, 1.52, s * 1.17), c2)
	end
	P(par, "Barque_Etrave", Vector3.new(0.6, 1.1, 1.7), B * T(-3.5, 1.0, 0), c1)
	P(par, "Barque_Tableau", Vector3.new(0.3, 1.0, 2.1), B * T(3.3, 1.0, 0), c1)
	P(par, "Barque_Banc1", Vector3.new(0.45, 0.18, 2.1), B * T(-0.9, 1.05, 0), WOOD2)
	P(par, "Barque_Banc2", Vector3.new(0.45, 0.18, 2.1), B * T(1.4, 1.05, 0), WOOD2)
	P(par, "Barque_Rame", Vector3.new(3.6, 0.15, 0.15), B * T(0.3, 1.3, 0.3) * CFrame.Angles(0, math.rad(10), 0), WOOD)
	P(par, "Barque_Pale", Vector3.new(0.8, 0.1, 0.5), B * T(-1.7, 1.3, 0.1), WOOD)
	cylV(par, "Barque_Monticule1", 3.0, 0.5, B * T(-4.1, 0.25, 0), "D9B66A")
	cylV(par, "Barque_Monticule2", 1.9, 0.5, B * T(-4.1, 0.75, 0), "E3C27A")
end
-- filet de volley avec terrain trace au sol (16 x 9)
local function volley(par, B)
	for i, s in { -1, 1 } do cylV(par, "Volley_Poteau" .. i, 0.4, 4.6, B * T(s * 4.3, 2.3, 0), WOOD) end
	P(par, "Volley_Bande", Vector3.new(8.6, 0.5, 0.14), B * T(0, 4.15, 0), CREAM)
	P(par, "Volley_BandeBas", Vector3.new(8.6, 0.18, 0.14), B * T(0, 2.2, 0), CREAM)
	for i = 0, 10 do P(par, "Volley_Fil" .. i, Vector3.new(0.07, 1.9, 0.07), B * T(-4.0 + i * 0.8, 3.15, 0), DARK) end
	for i, y in { 2.6, 3.1, 3.6 } do P(par, "Volley_Maille" .. i, Vector3.new(8.0, 0.07, 0.07), B * T(0, y, 0), DARK) end
	for i, z in { -4.4, 4.4 } do P(par, "Volley_LigneL" .. i, Vector3.new(16, 0.08, 0.18), B * T(0, 0.04, z), CREAM) end
	for i, x in { -8, 8 } do P(par, "Volley_LigneT" .. i, Vector3.new(0.18, 0.08, 9.0), B * T(x, 0.04, 0), CREAM) end
	ball(par, "Volley_Ballon", 1.2, B * T(-3.4, 0.6, 2.6), YELLOW)
	cylV(par, "Volley_BallonBande", 1.23, 0.3, B * T(-3.4, 0.6, 2.6), BLUE)
end
-- rochers : tas de blocs gris sur le sable, tourne seulement en lacet
local function rochers(par, B, s)
	P(par, "Rocher_1", Vector3.new(3.4 * s, 2.2 * s, 2.8 * s), B * T(0, 1.1 * s, 0, 20), GREY1)
	P(par, "Rocher_2", Vector3.new(2.4 * s, 1.8 * s, 2.2 * s), B * T(2.5 * s, 0.9 * s, 0.9 * s, -30), GREY2)
	P(par, "Rocher_3", Vector3.new(2.0 * s, 3.0 * s, 1.8 * s), B * T(-1.9 * s, 1.5 * s, -0.7 * s, 50), GREY3)
	P(par, "Rocher_4", Vector3.new(1.6 * s, 1.0 * s, 1.4 * s), B * T(0.2 * s, 2.7 * s, 0.2 * s, 10), GREY2)
	P(par, "Rocher_5", Vector3.new(1.2 * s, 0.9 * s, 1.1 * s), B * T(-3.2 * s, 0.45 * s, 1.6 * s, 35), GREY1)
end
local function boisFlotte(par, B)
	P(par, "Bois_Tronc", Vector3.new(4.2, 0.5, 0.55), B * T(0, 0.28, 0, 15), DRIFT1)
	P(par, "Bois_Branche1", Vector3.new(1.8, 0.28, 0.3), B * T(1.2, 0.7, 0.2, 55), DRIFT2)
	P(par, "Bois_Branche2", Vector3.new(1.4, 0.24, 0.26), B * T(-1.0, 0.62, -0.1, -40), DRIFT2)
	P(par, "Bois_Bout", Vector3.new(0.1, 0.5, 0.5), B * T(0, 0.28, 0, 15) * CFrame.new(-2.15, 0, 0), "C9B68A", CYL)
	P(par, "Bois_Racine", Vector3.new(1.2, 0.8, 0.9), B * T(2.2, 0.4, 0.6, 70), DRIFT2)
end

-- ---------------------------------------------------------------- grappes (r = rayon d'empreinte, tall = a exclure du couloir des vitres, top = hauteur pour le test de visibilite)
local K = {}
K.K1 = { r = 11, tall = true, top = 6.3, f = function(par, B)
	palmier(par, B * T(0, 0, 0), 5.8, 0.9)
	palmier(par, B * T(-5.0, 0, 2.8), 4.4, -0.8)
	palmier(par, B * T(4.6, 0, -2.4), 3.6, 0.7)
	dune(par, B * T(0.5, 0, 6.4), 3.8)
	touffe(par, B * T(-2.5, 0, -4.5), 1.8, 6)
	coquillage(par, B * T(2.8, 0, -5.8, 30), PINK)
	serviette(par, B * T(5.6, 0, 4.4, 25), YELLOW, RED)
end }
K.K2 = { r = 9, tall = true, top = 12, f = function(par, B)
	tour(par, B * T(0, 0, 1.0))
	bouee_sable(par, B * T(-5.4, 0, -3.2))
	bouee_sable(par, B * T(5.6, 0, -3.6))
	serviette(par, B * T(-5.2, 0, 3.6, 15), BLUE, CREAM)
	seau(par, B * T(4.4, 0, 4.4), RED)
	pelle(par, B * T(5.8, 0, 3.0, 40), BLUE)
end }
K.K3 = { r = 9, tall = true, top = 6.4, f = function(par, B)
	cabine(par, B * T(-5.4, 0, 0), RED, CREAM)
	cabine(par, B * T(0, 0, 0.4), BLUE, CREAM)
	cabine(par, B * T(5.4, 0, 0), YELLOW, RED)
	serviette(par, B * T(-2.6, 0, -4.6, 10), GREEN, CREAM)
	seau(par, B * T(2.8, 0, -4.4), BLUE)
	ballon(par, B * T(6.0, 0, -4.0), RED, BLUE)
end }
K.K4 = { r = 9, tall = false, top = 2.5, f = function(par, B)
	barque(par, B * T(-2.0, 0, -1.8, -8), BLUE, CREAM)
	barque(par, B * T(3.0, 0, 3.4, 168), RED, CREAM)
	cordage(par, B * T(-5.4, 0, 3.4))
	caisse(par, B * T(5.6, 0, -2.4, 15))
	caisse(par, B * T(6.6, 0, -0.2, -20))
	ancre(par, B * T(-3.6, 0, 5.8, 70))
end }
K.K5 = { r = 9.5, tall = false, top = 4.6, f = function(par, B)
	volley(par, B * T(0, 0, 0))
	serviette(par, B * T(-5.0, 0, -6.4, 90), BLUE, CREAM)
	serviette(par, B * T(5.0, 0, 6.2, 80), YELLOW, RED)
	ballon(par, B * T(7.0, 0, -5.6), TEAL, CREAM)
end }
K.K6 = { r = 7, tall = false, top = 3.4, f = function(par, B)
	dune(par, B * T(0, 0, 0), 5.8)
	boisFlotte(par, B * T(-1.6, 0, 6.0, 10))
	coquillage(par, B * T(4.6, 0, 3.6, 20), CREAM)
	coquillage(par, B * T(5.6, 0, 4.6, 70), PINK)
	etoile(par, B * T(-5.4, 0, 3.4, 20), ORANGE)
end }
K.K7 = { r = 7, tall = false, top = 4.5, f = function(par, B)
	rochers(par, B * T(0, 0, 0), 1.2)
	rochers(par, B * T(5.0, 0, 3.6, 50), 0.7)
	etoile(par, B * T(-3.6, 0, 4.2, 20), PINK)
	etoile(par, B * T(-1.4, 0, 5.6, 60), ORANGE)
	crabe(par, B * T(-4.2, 0, -3.6, 150))
	coquillage(par, B * T(3.4, 0, -4.4), CREAM)
	coquillage(par, B * T(1.8, 0, 5.4, 40), PINK)
end }
K.K8 = { r = 10, tall = true, top = 10.5, f = function(par, B)
	parasolS(par, B * T(0, 0, 0), 1.35, RED, CREAM)
	transat(par, B * T(-2.4, 0, -2.6, 190), BLUE, CREAM)
	transat(par, B * T(2.6, 0, -2.6, 170), YELLOW, RED)
	ballonBig(par, B * T(6.2, 0, 2.6), 4.6, RED, CREAM)
	serviette(par, B * T(-6.0, 0, 3.0, 20), GREEN, CREAM)
	seau(par, B * T(-2.6, 0, 5.8), BLUE)
	pelle(par, B * T(-4.2, 0, 6.6, 30), RED)
	coquillage(par, B * T(2.6, 0, 6.4, 50), ORANGE)
end }
K.K9 = { r = 6, tall = false, top = 2, f = function(par, B)
	boisFlotte(par, B * T(0, 0, 0, 20))
	boisFlotte(par, B * T(-1.0, 0, 3.8, -30))
	coquillage(par, B * T(3.2, 0, 1.0, 10), CREAM)
	coquillage(par, B * T(2.4, 0, -2.0, 50), PINK)
	coquillage(par, B * T(-3.4, 0, -2.4, 80), ORANGE)
	etoile(par, B * T(3.8, 0, 3.2, 30), ORANGE)
	touffe(par, B * T(-3.8, 0, 0.8), 1.5, 5)
end }
K.K10 = { r = 7.5, tall = false, top = 3.2, f = function(par, B)
	coffre(par, B * T(0, 0, 0, 20))
	tonneau(par, B * T(-4.2, 0, -1.6))
	tonneau(par, B * T(-5.4, 0, 1.4))
	cordage(par, B * T(3.8, 0, -2.6))
	ancre(par, B * T(2.0, 0, 4.4, 70))
	caisse(par, B * T(-2.4, 0, 4.6, 20))
	coquillage(par, B * T(2.8, 0, -5.0, 60), ORANGE)
end }
K.K11 = { r = 5, tall = false, top = 3.2, f = function(par, B)
	rochers(par, B * T(0, 0, 0), 0.9)
	touffe(par, B * T(3.2, 0, 1.6), 1.6, 6)
	touffe(par, B * T(-3.4, 0, -1.4), 1.4, 5)
	boisFlotte(par, B * T(0.6, 0, 3.4, -20))
end }
K.K12 = { r = 4.5, tall = true, top = 4.8, f = function(par, B)
	palmier(par, B * T(0, 0, 0), 3.6, 0.6)
	touffe(par, B * T(2.6, 0, 1.2), 1.6, 6)
	coquillage(par, B * T(-2.4, 0, 2.0, 30), CREAM)
	etoile(par, B * T(1.6, 0, -2.8, 40), PINK)
end }

-- (x, signe de z, type, z de depart, bande) : 20 grappes interieures, 10 exterieures ; z de depart varie pour ne pas faire une ligne
local PLAN = {
	{ 2635, 1, "K1", 48, "in" }, { 2672, 1, "K3", 52, "in" }, { 2709, 1, "K8", 47, "in" }, { 2746, 1, "K6", 55, "in" }, { 2783, 1, "K5", 50, "in" },
	{ 2820, 1, "K4", 46, "in" }, { 2857, 1, "K7", 56, "in" }, { 2894, 1, "K2", 49, "in" }, { 2931, 1, "K1", 53, "in" }, { 2968, 1, "K3", 47, "in" },
	{ 2635, -1, "K2", 52, "in" }, { 2672, -1, "K1", 47, "in" }, { 2709, -1, "K10", 55, "in" }, { 2746, -1, "K4", 49, "in" }, { 2783, -1, "K6", 53, "in" },
	{ 2820, -1, "K7", 47, "in" }, { 2857, -1, "K5", 51, "in" }, { 2894, -1, "K8", 48, "in" }, { 2931, -1, "K3", 54, "in" }, { 2968, -1, "K1", 50, "in" },
	{ 2650, 1, "K11", 80, "out" }, { 2730, 1, "K12", 80, "out" }, { 2850, 1, "K9", 79, "out" }, { 2905, 1, "K11", 80, "out" }, { 2960, 1, "K12", 80, "out" },
	{ 2690, -1, "K12", 80, "out" }, { 2770, -1, "K11", 79, "out" }, { 2830, -1, "K9", 80, "out" }, { 2920, -1, "K11", 80, "out" }, { 2985, -1, "K12", 80, "out" },
}
local OFFS = { { 0, 0 }, { 8, 0 }, { -8, 0 }, { 0, 5 }, { 0, -5 }, { 14, 0 }, { -14, 0 }, { 8, 5 }, { -8, -5 }, { 16, 6 }, { -16, -6 }, { 22, 0 }, { -22, 0 }, { 22, 5 }, { -22, -5 } }

-- ---------------------------------------------------------------- controles de place
local ovp = OverlapParams.new()
ovp.FilterType = Enum.RaycastFilterType.Exclude
ovp.FilterDescendantsInstances = { root }
local rparams = RaycastParams.new()
rparams.FilterType = Enum.RaycastFilterType.Exclude
rparams.FilterDescendantsInstances = { root }
local function groundOK(x, z)
	local r = workspace:Raycast(Vector3.new(x, 6, z), Vector3.new(0, -12, 0), rparams)
	return r ~= nil and math.abs(r.Position.Y) < 0.06 and r.Material == Enum.Material.Sand and r.Instance:IsDescendantOf(pilote)
end
local function emprise(x, z, rad)
	local hits = workspace:GetPartBoundsInBox(CFrame.new(x, 4.49, z), Vector3.new(rad * 2, 8.82, rad * 2), ovp)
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
local function stripsOK(zabs, r)
	if zabs - r < 20 then return false end
	for _, s in STRIPS do
		if zabs + r > s[1] and zabs - r < s[2] then return false end
	end
	return true
end
local circles = {}
local function circleFree(x, z, r, gap)
	for _, c in circles do
		local dx, dz = x - c.x, z - c.z
		if math.sqrt(dx * dx + dz * dz) < r + c.r + gap then return false end
	end
	return true
end
local function footprintOK(x, z, r)
	if x - r < X_MIN or x + r > X_MAX then return false end
	for _, p in { { 0, 0 }, { 0.8, 0 }, { -0.8, 0 }, { 0, 0.8 }, { 0, -0.8 } } do
		if not groundOK(x + p[1] * r, z + p[2] * r) then return false end
	end
	return true
end

-- ---------------------------------------------------------------- pose des grappes
local rng = Random.new(SEED)
local placed, skipped, perKind = {}, {}, {}
local stopped = false
for i, plan in PLAN do
	local x0, sgn, kind, zc0, band = plan[1], plan[2], plan[3], plan[4], plan[5]
	local def = K[kind]
	if nParts >= MAX_PARTS then
		stopped = true
		skipped[#skipped + 1] = ("%s (x %d, z %d) : plafond de pieces atteint"):format(kind, x0, sgn * zc0)
	else
		local lo, hi = 34, 64
		if band == "out" then lo, hi = 74, 87 end
		local ok = false
		for _, o in OFFS do
			local x = x0 + o[1]
			local zabs = math.clamp(zc0 + o[2], lo + def.r, math.max(lo + def.r, hi - def.r))
			local z = sgn * zabs
			local inCorridor = def.tall and math.abs(x - WIN_X) <= CORRIDOR
			if not inCorridor and stripsOK(zabs, def.r) and footprintOK(x, z, def.r) and circleFree(x, z, def.r, 1) and emprise(x, z, def.r) == 0 and visible(x, z, def.top) then
				local f = Instance.new("Folder")
				f.Name = ("%02d_%s_%s_x%d"):format(i, kind, sgn > 0 and "N" or "S", x)
				f.Parent = root
				local yaw = (sgn > 0 and 0 or 180) + rng:NextInteger(-18, 18)
				local before = nParts
				def.f(f, CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(yaw), 0))
				circles[#circles + 1] = { x = x, z = z, r = def.r }
				perKind[kind] = (perKind[kind] or 0) + 1
				placed[#placed + 1] = ("%s a x %d, z %.0f (%d pieces)"):format(f.Name, x, z, nParts - before)
				ok = true
				break
			end
		end
		if not ok then skipped[#skipped + 1] = ("%s (x %d, z %d)"):format(kind, x0, sgn * zc0) end
	end
end
local clusterParts = nParts

-- ---------------------------------------------------------------- ligne de bouees au bord de l'eau (poteaux, flotteurs, corde ; 1,4 de haut)
local function sandEdge(x, sgn)
	for zc = 112, 45, -1 do
		if groundOK(x, sgn * zc) then return zc end
	end
	return nil
end
local lineSegs, lineSkipped = 0, 0
local lineParts0 = nParts
for _, sgn in { 1, -1 } do
	local f = Instance.new("Folder")
	f.Name = "Ligne_Bouees_" .. (sgn > 0 and "N" or "S")
	f.Parent = root
	local pts = {}
	for x = 2634, 2990, 18 do
		local e = sandEdge(x, sgn)
		if e then
			local z = sgn * (e - 1.4)
			local clear = true
			for _, c in circles do
				local dx, dz = x - c.x, z - c.z
				if math.sqrt(dx * dx + dz * dz) < c.r + 1.2 then clear = false end
			end
			if clear and groundOK(x, z) and emprise(x, z, 1.0) == 0 then pts[#pts + 1] = Vector3.new(x, 0, z) else lineSkipped += 1 end
		else
			lineSkipped += 1
		end
	end
	for i, p in pts do
		local c = i % 2 == 1 and RED or CREAM
		P(f, "Poteau" .. i, Vector3.new(0.25, 1.3, 0.25), CFrame.new(p.X, 0.65, p.Z), WOOD)
		ball(f, "Flotteur" .. i, 0.95, CFrame.new(p.X, 1.45, p.Z), c)
		local q = pts[i + 1]
		if q and q.X - p.X < 18.5 then
			local a, b = Vector3.new(p.X, 1.0, p.Z), Vector3.new(q.X, 1.0, q.Z)
			P(f, "Corde" .. i, Vector3.new(0.12, 0.12, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), ROPE)
			ball(f, "FlotteurMilieu" .. i, 0.7, CFrame.new((a + b) / 2), c == RED and CREAM or RED)
		end
		lineSegs += 1
	end
end
local lineParts = nParts - lineParts0

-- ---------------------------------------------------------------- controles de fin
local nScript, nHl, nCollide, nShadow, nTall, nLane, nStrip, nFar, nFloat = 0, 0, 0, 0, 0, 0, 0, 0, 0
for _, d in root:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
	if d:IsA("BasePart") then
		if d.CanCollide then nCollide += 1 end
		if d.CastShadow then nShadow += 1 end
		local cf, s = d.CFrame, d.Size
		local hy = (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
		local hz = (math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z) / 2
		local az = math.abs(cf.Position.Z)
		if cf.Position.Y + hy > LOW_TOP and math.abs(cf.Position.X - WIN_X) <= CORRIDOR then nTall += 1 end
		if az - hz < 19.9 then nLane += 1 end
		if az + hz > 90.5 then nFar += 1 end
		if cf.Position.Y - hy < -0.05 then nFloat += 1 end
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
local kinds = {}
for k, n in perKind do kinds[#kinds + 1] = k .. " x" .. n end
table.sort(kinds)
note(("[MAP009 08] %d grappe(s) posee(s) sur %d prevues, %d sautee(s) %s ; types : %s."):format(#placed, #PLAN, #skipped, #skipped > 0 and ("(" .. table.concat(skipped, " ; ") .. ")") or "", table.concat(kinds, ", ")))
for _, l in placed do note("   " .. l) end
note(("   ligne de bouees : %d poteau(x) avec flotteur, %d point(s) saute(s) (pas de bord de sable, grappe ou piece sur le chemin) ; %d pieces."):format(lineSegs, lineSkipped, lineParts))
note(("   pieces : %d dont %d de grappes et %d de ligne de bouees (budget annonce : environ 1 500, plafond %d) ; scripts %d, Highlight %d ; CanCollide actif sur %d, CastShadow actif sur %d (doivent etre 0)."):format(nParts, clusterParts, lineParts, MAX_PARTS, nScript, nHl, nCollide, nShadow))
note(("   controles : pieces a plus de %.1f de haut dans les %d studs du centre des vitres : %d (0 attendu) ; pieces dans la voie libre |z| < 20 : %d (0) ; pieces au-dela de |z| 90,5 : %d (0) ; pieces sous le sol : %d (0) ; z-fighting : %d paire(s) %s."):format(LOW_TOP, CORRIDOR, nTall, nLane, nFar, nFloat, zf, #zfex > 0 and ("(" .. table.concat(zfex, " ; ") .. ")") or ""))
if stopped then note("   ECART : plafond de pieces atteint, des grappes n'ont pas ete posees.") end
if #skipped > 6 then note("   ECART : plus de 6 grappes sautees : regarder ce qui occupe la plage (Decor_Plage, figurants, sol qui n'est pas du sable a y 0).") end
if nTall > 0 or nLane > 0 or nFar > 0 or nFloat > 0 or zf > 0 or nCollide > 0 or nShadow > 0 then note("   ECART : un controle n'est pas a zero, voir ci-dessus.") end
pilote:SetAttribute("MAP009_Z2_DECOR2", true)
CS:SetWaypoint("map009_08 fin")
return fin()

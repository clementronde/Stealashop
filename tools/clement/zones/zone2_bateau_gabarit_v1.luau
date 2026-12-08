--!nocheck
-- zone2_bateau_gabarit_v1.luau — zone 2 « pirate » : GABARIT GRIS du magasin PNJ en navire (MAP-002, 05/12).
-- Concept 3 « coque en coupe » (vitre géante sur le flanc, charpente derrière les rayons) + château arrière en blocs droits
-- (concept 2 : fenêtres éclairées, porte, départ du vigile). Gris seulement : volumes justes, aucun détail ni couleur.
--
-- Dossier créé : Workspace/_PROTO_ZONE2_PIRATE (supprimé puis recréé à chaque lancement ; rien d'autre n'est touché,
-- donc pas de sauvegarde). Aucun tag, aucun attribut de jeu (ni NPCStore ni Zone), aucun script dans le modèle, aucun Highlight.
-- Lighting, Terrain et les 4 dossiers d'Ironix ne sont pas touchés.
--
-- Emplacement : x = OX .. OX+240, z = -300 .. +120 (OX = 6000 par défaut). Le script contrôle que la boîte est vide
-- (hors Terrain) ; sinon il essaie OX = 6600, 7200, 7800. Forcer : _G.Z2G = { OX = 9000 } avant de lancer.
--
-- Repère local (x de 0 à 240 le long de la rue, z = 0 au milieu de la rue, y = 0 sur la chaussée) :
--   chaussée z -64..64 ; trottoir/plage nord z -64..-117,3 (côté eau) ; trottoir sud z 64..117,3 (façade grise d'en face).
--   Navire amarré de profil côté nord : flanc côté rue sur le plan z = -117,3 (façade), coque jusqu'à z = -161,3.
--   Proue vers x = 0, poupe (château) vers x = 240.
--
-- Après le lancement (dans la barre de commande de l'exécutant) :
--   _G.Z2_GABARIT_CAMS(1..4)   -- 4 vues (caméra Scriptable : remettre CameraType = Fixed après la prise)
--   _G.Z2_GABARIT_RAYS()       -- relance le test par rayons rue -> vitre
--   _G.Z2_GABARIT_CHECK()      -- rien devant la vitre, décor hors du cône, z-fighting, nombre de pièces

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
local ZF = -117.3          -- plan de la façade (flanc côté rue)
local ZC = ZF - 22         -- axe de la coque (largeur 44)
local ZFAR = ZF - 44       -- flanc côté mer
local TOP = 0.4            -- dessus du sable et des trottoirs
local WATER = -5           -- dessus de l'eau
local GL = { x0 = 80, x1 = 150, y0 = 3, y1 = 33 }   -- vitre 70 x 30
local GLZ0, GLZ1 = -119.0, -118.6                  -- vitre en retrait de 1,3 du plan de façade
local XC = 115                                     -- centre de la zone et de la vitre

local G = { ROUTE = 70, TROT = 150, SABLE = 205, HUMIDE = 168, EAU = 112, FOND = 60, COQUE = 118, PONT = 165,
	CHAT = 135, MAT = 92, VOILE = 222, ETAG = 128, CHARP = 98, VITRE = 200, ENS = 228, DECOR = 186, PNJ = 240,
	MUR = 120, PORTE = 88, FEN = 238, DALLE = 135, FONDINT = 150, PLAFOND = 110 }
local function gray(v) return Color3.fromRGB(v, v, v) end

local DST = Instance.new("Folder")
DST.Name = NAME
DST:SetAttribute("Note", "Gabarit gris zone 2 pirate (MAP-002) ; tools/clement/zones/zone2_bateau_gabarit_v1.luau ; pilote, jamais lu par le jeu")
DST:SetAttribute("OX", OX)
DST.Parent = workspace

local function folder(parent, name, class)
	local f = Instance.new(class or "Folder")
	f.Name = name
	f.Parent = parent
	return f
end

-- boîte par bornes locales (x, y, z) ; o = { t = transparence, collide, query, shadow, rot }
local function box(parent, name, x0, x1, y0, y1, z0, z1, g, o)
	o = o or {}
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Material = Enum.Material.SmoothPlastic
	p.Color = gray(g)
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	p.CFrame = CFrame.new(OX + (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2) * (o.rot or CFrame.new())
	p.Transparency = o.t or 0
	p.CanCollide = o.collide ~= false
	p.CanQuery = o.query ~= false
	p.CanTouch = false
	p.CastShadow = o.shadow ~= false
	p.Parent = parent
	return p
end
-- boîte par centre et taille
local function boxC(parent, name, cx, cy, cz, sx, sy, sz, g, o)
	return box(parent, name, cx - sx / 2, cx + sx / 2, cy - sy / 2, cy + sy / 2, cz - sz / 2, cz + sz / 2, g, o)
end
local function mirX(x0, x1) return LEN - x1, LEN - x0 end
local SMALL = { collide = false, shadow = false }

-- ===== dossiers =====
local Sol = folder(DST, "Sol")
local Plage = folder(DST, "Plage")
local Eau = folder(DST, "Eau")
local Navire = folder(DST, "PROTO_Z2_Navire", "Model")   -- contrat : enfants directs Window, Shutter, Door, Bounds, ShelfSlot_xx, GuardSpawn, SignPart
local Coque = folder(Navire, "Coque")
local Interieur = folder(Navire, "Interieur")
local Greement = folder(Navire, "Greement")
local Chateau = folder(Navire, "Chateau")
local Decor = folder(DST, "Decor_Plage")
local Trajets = folder(DST, "Trajets_PNJ")
local Mannequins = folder(DST, "Mannequins")

-- ===== 1. rue, trottoirs, plage, quai =====
box(Sol, "Chaussee", 0, LEN, -1, 0, -64, 64, G.ROUTE)
box(Sol, "Trottoir_Sud", 0, LEN, -0.6, TOP, 64, 117.3, G.TROT)
box(Sol, "Facade_Sud_Gabarit", 0, LEN, -0.6, 44, 117.3, 120.3, G.MUR)   -- stand-in du magasin d'en face (hors périmètre)
box(Sol, "Promenade_Nord", 0, LEN, -0.6, TOP, -74, -64, G.TROT)         -- couloir de fuite : rien dessus
box(Plage, "Sable_Sec", 0, LEN, -6, TOP, ZF, -74, G.SABLE)              -- bande de sable large (43) entre la promenade et l'eau
box(Plage, "Quai_Seuil", 66, 180, TOP, 0.8, ZF, ZF + 12, G.DALLE)       -- seuil praticable : 12 studs de profondeur, plat
-- sable qui déborde sur la chaussée (transition douce depuis le marché), à plat, tops décalés
for i, s in ipairs({
	{ 0, 46, -64, -52, 0.10, G.SABLE }, { 0, 32, -52, -40, 0.14, G.HUMIDE }, { 12, 26, -40, -30, 0.10, G.SABLE },
	{ 34, 56, -58, -46, 0.13, G.HUMIDE }, { 0, 14, -30, -22, 0.16, G.SABLE },
}) do
	box(Plage, string.format("Sable_Deborde_%02d", i), s[1], s[2], 0, s[5], s[3], s[4], s[6], SMALL)
end
local function lobes(prefix, mir)
	local function X(a, b) if mir then return mirX(a, b) else return a, b end end
	local function blk(n, a, b, z0, z1, top, g)
		local x0, x1 = X(a, b)
		box(Plage, prefix .. n, x0, x1, -6, top, z0, z1, g)
	end
	-- sable sec (décrochements)
	blk("Langue_A", 0, 20, -130, ZF, TOP, G.SABLE)
	blk("Langue_B", 0, 14, -146, -130, TOP, G.SABLE)
	blk("Langue_C", 0, 8, -162, -146, TOP, G.SABLE)
	-- sable humide au bord de l'eau
	blk("Humide_A_Nord", 14, 20, -134, -130, 0.2, G.HUMIDE)
	blk("Humide_B_Est", 14, 18, -146, -134, 0.2, G.HUMIDE)
	blk("Humide_B_Marche", 18, 22, -146, -134, -1.4, G.HUMIDE)
	blk("Humide_B_Nord", 8, 14, -150, -146, 0.2, G.HUMIDE)
	blk("Humide_C_Est", 8, 12, -162, -150, 0.2, G.HUMIDE)
	blk("Humide_C_Nord", 0, 8, -166, -162, 0.2, G.HUMIDE)
	-- rampe de sortie de l'eau, 3 marches de 4 studs (descente de 1,6 puis 1,6)
	blk("Rampe_A1", 20, 24, -130, ZF, 0.2, G.HUMIDE)
	blk("Rampe_A2", 24, 28, -130, ZF, -1.4, G.HUMIDE)
	blk("Rampe_A3", 28, 32, -130, ZF, -3.0, G.HUMIDE)
end
lobes("O_", false)
lobes("E_", true)

-- ===== 2. eau : volume gris (la zone de l'eau soignée) =====
local ev = box(Eau, "Eau_Volume", -20, LEN + 20, -20, WATER, -300.3, ZF, G.EAU, { t = 0.35, collide = false })
ev:SetAttribute("Note", "Volume de l'eau soignee : x -20..260, z -300..-117, y -20..-5 (dessus a -5). A remplacer par Terrain Water ou Parts + texture (voir MAP-002).")
box(Eau, "Fond_Mer", -20, LEN + 20, -21, -20, -300.3, ZF, G.FOND)

-- ===== 3. navire : coque =====
-- proue en marches (blocs), forecastle à 50
for i, s in ipairs({ { 22, 30, 4 }, { 30, 38, 8 }, { 38, 48, 12 }, { 48, 58, 16 }, { 58, 70, 19.5 } }) do
	box(Coque, string.format("Proue_%d", i), s[1], s[2], -6, 50, ZC - s[3], ZC + s[3], G.COQUE)
end
-- poupe : deux marches
for i, s in ipairs({ { 196, 202, 20 }, { 202, 208, 17 } }) do
	box(Coque, string.format("Poupe_%d", i), s[1], s[2], -6, 50, ZC - s[3], ZC + s[3], G.COQUE)
end
-- flanc droit côté rue : jambages autour de la vitre
box(Coque, "Jambage_Proue", 70, GL.x0, -6, 50, -137, ZF, G.COQUE)
box(Coque, "Jambage_Poupe", GL.x1, 158, -6, 50, -137, ZF, G.COQUE)
box(Coque, "Allege", GL.x0, GL.x1, -6, GL.y0, ZF - 3, ZF, G.COQUE)
box(Coque, "Linteau", GL.x0, GL.x1, GL.y1, 50, ZF - 3, ZF, G.COQUE)
box(Coque, "Flanc_Mer", 70, 196, -6, 50, ZFAR, ZFAR + 3, G.COQUE)
-- pont (dessus à 47) : pièces jointives, jamais deux faces dans le même plan
box(Coque, "Pont_Proue", 70, GL.x0, 46, 47, ZFAR + 3, -137, G.PONT)
box(Coque, "Pont_Poupe", GL.x1, 158, 46, 47, ZFAR + 3, -137, G.PONT)
box(Coque, "Pont_Milieu", GL.x0, GL.x1, 46, 47, ZFAR + 3, ZF - 3, G.PONT)
box(Coque, "Pont_Chateau", 158, 196, 46, 47, ZFAR + 3, ZF - 34, G.PONT)
-- bompres
boxC(Coque, "Beaupre", 14, 53, ZC, 17, 1.6, 1.6, G.MAT, { rot = CFrame.Angles(0, 0, math.rad(-20.5)), collide = false })

-- ===== 4. château arrière : blocs droits, porte, fenêtres, départ du vigile =====
box(Chateau, "Chateau_Bas", 158, 196, -6, 64, ZF - 34, ZF, G.CHAT)
box(Chateau, "Chateau_Haut", 164, 196, 64, 74, ZF - 30, ZF - 4, G.CHAT)
box(Chateau, "Fenetre_01", 162.5, 169.5, 52, 60, ZF, ZF + 0.3, G.FEN, SMALL)
box(Chateau, "Fenetre_02", 184.5, 191.5, 52, 60, ZF, ZF + 0.3, G.FEN, SMALL)
box(Chateau, "Fenetre_03", 170.5, 177.5, 66, 72, ZF - 4, ZF - 3.7, G.FEN, SMALL)
box(Chateau, "Fenetre_04", 184.5, 191.5, 66, 72, ZF - 4, ZF - 3.7, G.FEN, SMALL)
-- contrat (enfants directs du modèle)
local door = box(Navire, "Door", 165.5, 174.5, 0.8, 15.2, ZF, ZF + 0.6, G.PORTE, { collide = false })
local guard = box(Navire, "GuardSpawn", 168.5, 171.5, 0.8, 1.2, ZF + 4.5, ZF + 7.5, G.PNJ, { t = 1, collide = false, query = false })

-- ===== 5. vitrine, enseigne, intérieur : étagère à 8 derrière le verre, fond à 16 =====
local win = box(Navire, "Window", GL.x0, GL.x1, GL.y0, GL.y1, GLZ0, GLZ1, G.VITRE, { t = 0.55, collide = true })
win.Material = Enum.Material.Glass
box(Navire, "SignPart", 77, 153, 34, 44, ZF, ZF + 1, G.ENS)      -- 76 x 10 au-dessus de la vitre
-- rideau : taille de la vitre, rangé ouvert au-dessus (invisible ; 30 studs ne tiennent pas dans le bandeau : voir MAP-002)
box(Navire, "Shutter", GL.x0, GL.x1, 33, 63, -121.7, -121.3, G.MUR, { t = 1, collide = false, query = false })
box(Navire, "Bounds", GL.x0, GL.x1, TOP, 34, -137, ZF, G.PNJ, { t = 1, collide = false, query = false })
-- pièces de la pièce intérieure
box(Interieur, "Sol_Interieur", GL.x0, GL.x1, -0.6, TOP, -137, ZF - 3, G.FONDINT)
box(Interieur, "Fond_Interieur", GL.x0, GL.x1, TOP, 33, -137, -135, G.FONDINT)
box(Interieur, "Plafond_Interieur", GL.x0, GL.x1, 33, 34, -137, ZF - 3, G.PLAFOND)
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

-- ===== 6. gréement : au-dessus de l'enseigne, jamais devant la vitre =====
local masts = {
	{ "Mat_Avant", 46, 50, 118, 32, 78, 112 },
	{ "Mat_Grand", 104, 47, 135, 44, 72, 116 },
	{ "Mat_Artimon", 150, 47, 105, 26, 70, 98 },
}
for _, m in ipairs(masts) do
	local n, x, base, top, w, y0, y1 = m[1], m[2], m[3], m[4], m[5], m[6], m[7]
	box(Greement, n, x - 1.2, x + 1.2, base, top, ZC - 1.2, ZC + 1.2, G.MAT, { collide = false })
	box(Greement, "Voile_" .. n:sub(5), x - w / 2, x + w / 2, y0, y1, ZC - 0.4, ZC + 0.4, G.VOILE, SMALL)
	box(Greement, "Vergue_Haute_" .. n:sub(5), x - w / 2 - 2, x + w / 2 + 2, y1, y1 + 1.6, ZC - 0.8, ZC + 0.8, G.MAT, SMALL)
	box(Greement, "Vergue_Basse_" .. n:sub(5), x - w / 2 - 2, x + w / 2 + 2, y0 - 1.6, y0, ZC - 0.8, ZC + 0.8, G.MAT, SMALL)
end

-- ===== 7. décor de plage : blocs gris nommés (emplacements), hors du cône de la vitre =====
-- (nom, x, z, taille x, y, z, hauteur du bas)
local decor = {
	{ "Palmier_01", 10, -84, 9, 14, 9, TOP }, { "Palmier_02", 50, -110, 9, 14, 9, TOP },
	{ "Palmier_03", 230, -84, 9, 14, 9, TOP }, { "Palmier_04", 190, -110, 9, 14, 9, TOP },
	{ "Transat_01", 21, -99, 3, 2, 7, TOP }, { "Transat_02", 27, -99, 3, 2, 7, TOP }, { "Transat_03", 40, -92, 3, 2, 7, TOP },
	{ "Transat_04", 219, -99, 3, 2, 7, TOP }, { "Transat_05", 213, -99, 3, 2, 7, TOP }, { "Transat_06", 200, -92, 3, 2, 7, TOP },
	{ "Parasol_01", 24, -99, 8, 1.5, 8, 8 }, { "Parasol_02", 40, -92, 8, 1.5, 8, 8 }, { "Parasol_03", 216, -99, 8, 1.5, 8, 8 },
	{ "Coffre_01", 6, -108, 3.4, 2.1, 2.2, TOP }, { "Coffre_02", 234, -108, 3.4, 2.1, 2.2, TOP },
	{ "Tonneau_01", 56, -80, 2.4, 3.4, 2.4, TOP }, { "Tonneau_02", 56, -84, 2.4, 3.4, 2.4, TOP },
	{ "Tonneau_03", 184, -80, 2.4, 3.4, 2.4, TOP }, { "Tonneau_04", 184, -84, 2.4, 3.4, 2.4, TOP },
	{ "Barque_01", 6, -138, 5, 2, 12, TOP },
	{ "Rocher_01", 4, -155, 6, 4, 5, TOP }, { "Rocher_02", 3, -124, 5, 3.5, 4, TOP },
	{ "Rocher_03", 237, -155, 6, 4, 5, TOP }, { "Rocher_04", 237, -124, 5, 3.5, 4, TOP }, { "Rocher_05", 58, -76, 4, 3, 4, TOP },
}
for _, d in ipairs(decor) do
	local n, x, z, sx, sy, sz, y0 = d[1], d[2], d[3], d[4], d[5], d[6], d[7]
	boxC(Decor, n, x, y0 + sy / 2, z, sx, sy, sz, G.DECOR, SMALL)
end

-- ===== 8. trajets de PNJ : marqueurs gris, sans script (le code et les animations sont à Ironix et Clément) =====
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
-- baigneurs au bord : plage -> marches -> eau, et retour (ouest, puis miroir est)
local bath = { { 14, 3.0 }, { 22, 2.8 }, { 26, 1.2 }, { 30, -0.4 }, { 36, -3.6 } }
for i, b in ipairs(bath) do mark(Pla, string.format("Baigneur1_Ouest_P%02d", i), b[1], b[2], -124) end
for i, b in ipairs(bath) do mark(Pla, string.format("Baigneur2_Est_P%02d", i), LEN - b[1], b[2], -124) end

-- ===== 9. mannequins R15 pour l'échelle (5 studs) =====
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
		m = Instance.new("Model")
		local torso = Instance.new("Part")
		torso.Name = "HumanoidRootPart"
		torso.Size = Vector3.new(2, 2, 1)
		torso.CFrame = CFrame.new(0, 3, 0)
		torso.Parent = m
		local legs = Instance.new("Part")
		legs.Name = "Jambes"
		legs.Size = Vector3.new(2, 2, 1)
		legs.CFrame = CFrame.new(0, 1, 0)
		legs.Parent = m
		local head = Instance.new("Part")
		head.Name = "Head"
		head.Size = Vector3.new(1.2, 1.2, 1.2)
		head.CFrame = CFrame.new(0, 4.6, 0)
		head.Parent = m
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
mannequin("Mannequin_Rue", XC, 0, 0)
mannequin("Mannequin_Vitre", 98, 0.8, ZF + 6)

-- ===== caméras =====
local function V(x, y, z) return Vector3.new(OX + x, y, z) end
_G.Z2_GABARIT_CAMS = function(i)
	local cam = workspace.CurrentCamera
	local views = {
		{ V(35, 9, 22), V(125, 22, -118), "1 milieu de la rue, trois-quarts" },
		{ V(XC, 6, 100), V(XC, 20, -118), "2 face a la vitre depuis le trottoir d'en face" },
		{ V(XC + 4, 6.5, ZF + 12), V(XC - 6, 19, -119), "3 au pied de la vitre (12 studs)" },
		{ V(XC, 270, -25), V(XC, 0, -110), "4 de haut" },
	}
	local v = views[i]
	assert(v, "Z2_GABARIT_CAMS(1..4)")
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 70
	cam.CFrame = CFrame.lookAt(v[1], v[2])
	cam.Focus = CFrame.new(v[2])
	return v[3]
end

-- ===== test par rayons : de la rue vers chaque point de la vitre =====
_G.Z2_GABARIT_RAYS = function()
	local window = Navire:FindFirstChild("Window")
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { Mannequins, Trajets }
	params.RespectCanCollide = false
	local total, blocked = 0, 0
	local culprits = {}
	local zMid = (GLZ0 + GLZ1) / 2
	for _, oz in ipairs({ -60, -30, 0 }) do
		for _, ox in ipairs({ 65, 90, 115, 140, 165 }) do
			local origin = Vector3.new(OX + ox, 5.5, oz)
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
	end
	print(string.format("[Z2] rayons rue -> vitre : %d lances, %d arretes", total, blocked))
	for nm, n in culprits do print("   arrete par " .. nm .. " : " .. n) end
	return total, blocked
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
	-- a) rien dans les 12 studs devant la vitre (hors sable, quai, mannequins)
	local ok = true
	local a0 = Vector3.new(OX + 76, 0.5, ZF)
	local a1 = Vector3.new(OX + 154, 40, ZF + 12)
	for _, p in DST:GetDescendants() do
		if p:IsA("BasePart") and not p:IsDescendantOf(Mannequins) and not p:IsDescendantOf(Trajets)
			and not p:IsDescendantOf(Navire) and not p:IsDescendantOf(Eau) and p.Name ~= "Quai_Seuil" and p.Name ~= "Sable_Sec" then
			local lo, hi = bounds(p)
			if hi[1] > a0.X and lo[1] < a1.X and hi[2] > a0.Y and lo[2] < a1.Y and hi[3] > a0.Z and lo[3] < a1.Z then
				print("[Z2] DANS les 12 studs devant la vitre : " .. p:GetFullName())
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
			and not p:IsDescendantOf(Eau) then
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
print(string.format("[Z2] gabarit pose : x %d..%d, z -300..120 (OX=%d). Vitre au centre x=%d, y 3..33.", OX, OX + LEN, OX, OX + XC))
_G.Z2_GABARIT_RAYS()
_G.Z2_GABARIT_CHECK()

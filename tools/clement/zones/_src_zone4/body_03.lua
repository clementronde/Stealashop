
-- MAP-017 (09/12) : relief refait d'apres planche_rue_v1.png. MAP-019 (09/12) : il utilise les maillages Blender du lot ENV_Z4_Decor2 quand ils sont charges
-- (pans de canyon continus Canyon_Mur_A/B + angles G/D, volcan massif) et garde les anciens (Falaise_A a D, Volcan) en REPLI quand ils ne le sont pas.
--   Mur du fond (les deux cotes) : 4 modules bout a bout de x 998 a 1448, face avant sur z +-286 (derriere les magasins), 8 studs de recouvrement jamais : ils se touchent (bords a la meme hauteur).
--   Mur de devant (plus bas, echelle 0,83) : dans les deux intervalles entre les magasins et les bords de la zone, avec une piece d'angle qui revient vers la rue
--   (NO et SO a l'entree, SE a la sortie) ; l'intervalle est nord appartient au volcan. La rue reste ouverte vers la zone 5 : rien ne coupe la chaussee ni les trottoirs.
--   Volcan massif : MAP-019 suites du 10/12 : TOILE DE FOND DERRIERE le mur nord (z 326 a 564, x 1233 a 1448), etire (x1,5 en x, x2 en hauteur, x1,15 en z) : sommet a y 201, il
--   depasse le mur (105) de la rue ; coulees vers la rue (-z), aucun lacet. Il quitte l'emprise des magasins (ils vont grandir) et cache la mer de ce cote.
--   Horizon ferme (10/12) : falaises lointaines continues derriere le mur (z +-600, echelle 1,875), sol de fond sous le volcan, et un bout de rue TEMPORAIRE (x 1448 a 1755) pour qu'aucun rayon
--   ne finisse dans l'eau ; le dossier Horizon_Bout_Temporaire est a retirer quand la zone 5 est posee.
-- A lancer APRES le chargement des FBX (charger_zone4_decor2.luau et charger_zone4_maillages.luau).
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("Sol") then
	note("[Z4 03] ARRET : pilote absent : lancer zone4_00_sol_et_rue.luau d'abord. Rien n'a ete touche.")
	return fin()
end
local cMurA, cMurB, cAngG, cAngD = findRoot("ENV_Z4_Canyon_Mur_A"), findRoot("ENV_Z4_Canyon_Mur_B"), findRoot("ENV_Z4_Canyon_Angle_G"), findRoot("ENV_Z4_Canyon_Angle_D")
local volcanNew = findRoot("ENV_Z4_Volcan_Massif")
local useWalls = (cMurA and cMurB and cAngG and cAngD) and true or false
local volcan, tplF
if not volcanNew then volcan = need("ENV_Z4_Volcan") end
if not useWalls then tplF = { A = need("ENV_Z4_Falaise_A"), B = need("ENV_Z4_Falaise_B"), C = need("ENV_Z4_Falaise_C"), D = need("ENV_Z4_Falaise_D") } end
if #missing > 0 then
	note(("[Z4 03] ARRET : maillages absents : %s. Charger ENV_Z4_Decor2 (charger_zone4_decor2.luau) ou les anciens FBX (charger_zone4_maillages.luau), puis relancer. Rien n'a ete touche."):format(table.concat(missing, ", ")))
	return fin()
end
note(("[Z4 03] maillages : murs %s ; volcan %s."):format(useWalls and "Decor2 (Canyon_Mur et Angle)" or "anciens (Falaise_A a D, REPLI)", volcanNew and "Decor2 (Volcan_Massif)" or "ancien (Volcan, REPLI)"))

local box = Instance.new("Folder")
box.Name = "Z4_Relief"
local F = fold(box, "Falaises")
-- 09/12 : la roche est reechauffee (8A5638 au lieu de 82523F) : sous le Lighting violet la capture v2 virait au mauve, la planche est brun-rouge chaud
local ROCHE = { Roche = "8A5638" }
local ZR, ZF = 286, 186

if useWalls then
	local FN, FS = Vector3.new(0, 0, -1), Vector3.new(0, 0, 1)     -- devant d'un mur nord (regarde la rue, z decroissant) et d'un mur sud
	-- 1. mur du fond : 4 modules par cote, x 998 a 1448, face avant a z +-286 ; A et B en alternance (leurs bords sont identiques : pas de trou)
	local LENB = (1448 - 998) / 4
	local kB
	for s = 1, -1, -2 do
		for i = 0, 3 do
			local tpl = ((i + (s > 0 and 0 or 1)) % 2 == 0) and cMurA or cMurB
			local m, k = placeWall(tpl, F, ("Canyon_Fond_%s%d_%s"):format(s > 0 and "N" or "S", i + 1, tpl == cMurA and "A" or "B"),
				{ front = s > 0 and FN or FS, len = LENB, zfront = s * ZR, x0 = 998 + i * LENB, colors = ROCHE })
			kB = k
		end
	end
	-- 2. mur de devant, echelle 0,83 (plus bas : les gradins se lisent). Pieces d'angle : on choisit G ou D selon le sens du bras (miroir l'un de l'autre).
	local KF = 0.83
	local function corner(tag, front, zfront, wantArmX, atEast)
		local tpl, nm = cAngG, "G"
		local a1 = armAfter(cAngG, front)
		if a1 and a1.X * wantArmX < 0 then tpl, nm = cAngD, "D" end
		local o = { front = front, k = KF, zfront = zfront, colors = ROCHE }
		if atEast then o.x1 = 1448 else o.x0 = 998 end
		local m = placeWall(tpl, F, ("Canyon_Angle_%s_%s"):format(tag, nm), o)
		local mn, mx = aabbOf(meshParts(m))
		return m, mn, mx
	end
	local function straight(tag, tpl, front, zfront, x0, x1)
		local o = { front = front, k = KF, zfront = zfront, colors = ROCHE }
		if x0 then o.x0 = x0 else o.x1 = x1 end
		return placeWall(tpl, F, ("Canyon_Devant_%s_%s"):format(tag, tpl == cMurA and "A" or "B"), o)
	end
	local _, nwMn, nwMx = corner("NO", FN, ZF, 1, false)         -- entree nord : bras vers +x
	straight("NO", cMurB, FN, ZF, nwMx.X, nil)
	local _, swMn, swMx = corner("SO", FS, -ZF, 1, false)        -- entree sud
	straight("SO", cMurA, FS, -ZF, swMx.X, nil)
	local _, seMn, seMx = corner("SE", FS, -ZF, -1, true)        -- sortie sud : bras vers -x
	straight("SE", cMurB, FS, -ZF, nil, seMn.X)
	note(("1. canyon : 8 modules du fond (echelle %.3f, x 998 a 1448 d'un seul tenant, 2 cotes) + 3 angles et 3 modules de devant (echelle %.2f), roche #8A5638, sans collision ni ombre."):format(kB or 0, KF))
else
	-- REPLI : les 20 blocs de MAP-017 (anciennes falaises A a D qui se recouvrent)
	local DEP = { A = 50.33 / 76.2, B = 46.58 / 77.47, C = 40.73 / 80.58, D = 50.25 / 76.8 }
	local MOD = {
		{ "A", 1035, 1, ZR, 74 }, { "B", 1095, 1, ZR, 78 }, { "C", 1162, 1, ZR, 92 }, { "D", 1228, 1, ZR, 72 }, { "A", 1290, 1, ZR, 74 }, { "C", 1356, 1, ZR, 92 }, { "B", 1409, 1, ZR, 78 },
		{ "C", 1044, -1, ZR, 92 }, { "D", 1104, -1, ZR, 72 }, { "A", 1166, -1, ZR, 74 }, { "B", 1232, -1, ZR, 78 }, { "C", 1296, -1, ZR, 92 }, { "A", 1360, -1, ZR, 74 }, { "D", 1412, -1, ZR, 72 },
		{ "A", 1035, 1, ZF, 74 }, { "D", 1104, 1, ZF, 76 },
		{ "D", 1035, -1, ZF, 74 }, { "B", 1104, -1, ZF, 76 }, { "B", 1342, -1, ZF, 78 }, { "A", 1411, -1, ZF, 74 },
	}
	for i, m in MOD do
		local key, x, s, zf, len = m[1], m[2], m[3], m[4], m[5]
		local zc = s * (zf + len * DEP[key] / 2)
		local yaw = ((i % 2 == 0) and 180 or 0) + ((s < 0) and 180 or 0)
		place(tplF[key], F, ("Falaise_%s%02d_%s"):format(zf == ZR and "Fond" or "Devant", i, key), x, 0, zc, math.rad(yaw), { len = len, drop = 1, colors = ROCHE })
	end
	note(("1. falaises (REPLI) : %d modules en 2 couches, roche #8A5638, sans collision ni ombre."):format(#MOD))
end

-- 2. volcan
local V
local SXv, SZv, SHv = 1.5, 1.15, 2.0      -- etirement : plus haut que large (la rue le voit au-dessus du mur : le haut seul compte)
if volcanNew then
	local st, bad = stretchModel(volcanNew, SXv, SHv, SZv)
	if not st then
		note(("[Z4 03] ARRET : la piece %s du volcan n'est pas alignee sur le pivot : etirement impossible. Rien n'a ete touche."):format(tostring(bad)))
		return fin()
	end
	local smn, smx = aabbOf(meshParts(st))
	local xcen = 1447.5 - (smx.X - smn.X) / 2         -- bord est a 1447,5
	local zcen = 326 + (smx.Z - smn.Z) / 2            -- pied avant a z 326 : enfoui dans le mur (dos a 327), rien devant le mur
	V = place(st, box, "Volcan", xcen, -2.9, zcen, 0, { k = 1 })
	st:Destroy()
else
	V = place(volcan, box, "Volcan", 1376, 0, 205, 0, { len = 144, drop = 1 })
end
V.Parent = box
local vmn, vmx = aabbOf(meshParts(V))
note(("2. volcan (toile de fond, etire x%.2f / x%.2f / x%.2f) : boite x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f (centre x %.0f, z %.0f) ; sommet a y %.0f."):format(SXv, SHv, SZv, vmn.X, vmx.X, vmn.Y, vmx.Y, vmn.Z, vmx.Z, (vmn.X + vmx.X) / 2, (vmn.Z + vmx.Z) / 2, vmx.Y))
V:SetAttribute("CratereY", vmx.Y)
V:SetAttribute("CratereX", (vmn.X + vmx.X) / 2)
V:SetAttribute("CratereZ", (vmn.Z + vmx.Z) / 2)

-- 3. horizon ferme : falaises lointaines, sol de fond, bout de rue temporaire (voir l'en-tete)
local Hz, Ht
if useWalls then
	local FN, FS = Vector3.new(0, 0, -1), Vector3.new(0, 0, 1)
	local FARC = { Roche = "9C6A4E" }          -- roche lointaine, un peu plus claire (brume de distance), meme famille que la roche du mur
	local KH, LH, ZH = 1.875, 225, 600           -- 120 x 1,875 = 225 de long, face avant a z +-600 (le volcan finit a z 564), hauteur 157 a 211
	Hz = fold(box, "Horizon_Fond")
	Ht = fold(box, "Horizon_Bout_Temporaire")
	Ht:SetAttribute("Temporaire", true)
	Ht:SetAttribute("Note", "Bout de rue provisoire du pilote : a retirer quand la zone 5 est posee a x 1448.")
	local nRidge = 0
	for s = 1, -1, -2 do
		for i = 0, 2 do
			local tpl = ((i + (s > 0 and 0 or 1)) % 2 == 0) and cMurA or cMurB
			placeWall(tpl, i < 2 and Hz or Ht, ("Horizon_%s%d"):format(s > 0 and "N" or "S", i + 1),
				{ front = s > 0 and FN or FS, k = KH, zfront = s * ZH, x0 = 998 + i * LH, colors = FARC })
			nRidge += 1
		end
	end
	for i = 0, 5 do          -- falaise du bout (devant vers -x), z -675 a 675 ; fermee avec les deux falaises de cote
		local tpl = (i % 2 == 0) and cMurA or cMurB
		placeWall(tpl, Ht, ("Horizon_Bout%d"):format(i + 1), { front = Vector3.new(-1, 0, 0), k = KH, xfront = 1673, z0 = -675 + i * LH, colors = FARC })
		nRidge += 1
	end
	-- sols de fond (dessus a y 0, comme Sol/) : sous le volcan et derriere le mur, pour que l'eau ne se voie pas ; le bout de la rue prolonge la chaussee
	local DALLE = { coll = false }
	mk(Hz, "Herbe_Loin_N", 1223, -2, 511, 450, 4, 358, "4A7E3E", "G", DALLE)      -- z 332 a 690 (le sol de la zone s'arrete a 332)
	mk(Hz, "Herbe_Loin_S", 1223, -2, -511, 450, 4, 358, "4A7E3E", "G", DALLE)
	mk(Ht, "Herbe_Bout_N", 1561.5, -2, 377, 227, 4, 626, "4A7E3E", "G", DALLE)     -- x 1448 a 1675, z 64 a 690
	mk(Ht, "Herbe_Bout_S", 1561.5, -2, -377, 227, 4, 626, "4A7E3E", "G", DALLE)
	mk(Ht, "Terre_Bout", 1561.5, -2, 0, 227, 4, 128, "B5693A", "D", DALLE)         -- la chaussee continue jusqu'a la falaise du bout
	note(("3. horizon : %d modules de falaise lointaine (echelle %.3f : N et S x 998 a 1448 en 2 modules + 1 module temporaire chacun, bout de rue 6 modules, hauteur de 157 a 211), 5 dalles de sol de fond (2 permanentes, 3 du bout de rue temporaire)."):format(nRidge, KH))
	for _, f in Hz:GetChildren() do
		if f:IsA("Model") then
			local mn, mx = aabbOf(meshParts(f))
			note(("   %s : x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f."):format(f.Name, mn.X, mx.X, mn.Y, mx.Y, mn.Z, mx.Z))
		end
	end
else
	note("3. horizon : NON pose (lot Decor2 absent, repli des falaises) : charger charger_zone4_decor2.luau.")
end

local parts, scripts, highlights, tags = stats(box)
local inside = 0
for _, d in box:GetDescendants() do
	if d:IsA("BasePart") and not (Ht and d:IsDescendantOf(Ht)) then
		local b = bounds(d)
		if b[1] < X0 - 0.5 or b[2] > X1 + 0.5 then inside += 1 end
	end
end
note(("4. relief : %d pieces (MeshPart), %d script, %d Highlight, %d tag ; %d piece(s) hors de x %d a %d (le bout de rue temporaire n'est pas compte)."):format(parts, scripts, highlights, tags, inside, X0, X1))
-- boites des modules du mur (z de la face avant, pour la repasse : mur du fond a +-286, devant a +-186)
for _, f in F:GetChildren() do
	local mn, mx = aabbOf(meshParts(f))
	note(("   %s : x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f."):format(f.Name, mn.X, mx.X, mn.Y, mx.Y, mn.Z, mx.Z))
end

if DRY_RUN then
	box:Destroy()
	note("[Z4 03] DRY_RUN termine : rien n'a ete ecrit.")
else
	CS:SetWaypoint("zone4_03 debut")
	local nm, n = backup(pilote)
	note(("   sauvegarde : MapBackups/%s (%d descendants)."):format(nm, n))
	local old = pilote:FindFirstChild("Z4_Relief")
	if old then old:Destroy() end
	box.Parent = pilote
	-- la dalle sous l'ancien volcan (x 1255 a 1448, z 332 a 440) ne sert plus : la retirer (elle porterait de l'herbe visible derriere le mur)
	local sol = pilote:FindFirstChild("Sol")
	local dalle = sol and sol:FindFirstChild("Herbe_Fond_Volcan")
	if dalle then dalle:Destroy(); note("   dalle Sol/Herbe_Fond_Volcan retiree (le volcan ne couvre plus z 332 a 440).") end
	local moved = storeImports()
	if moved > 0 then note(("   %d import(s) ENV_Z4_* ranges dans ServerStorage/Assets/Env/Zone4_Prehistoire."):format(moved)) end
	CS:SetWaypoint("zone4_03 fin")
	note("[Z4 03] relief pose. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()

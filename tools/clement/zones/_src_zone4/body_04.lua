
-- MAP-017 (09/12) : les 4 grappes refaites en GRANDS REPERES, comme sur planche_rue_v1.png (un grand repere + 2 ou 3 petits, du sol vide entre elles), et la piste d'empreintes de la rue.
--   A : trio de cycas serres (h 78 / 66 / 58, troncs epaissis) + 2 rochers              ouest, trottoir nord
--   B : squelette de T-Rex de 118 de long (crane vers +x, vers la rue qui continue) + 2 rochers    ouest, trottoir sud
--   C : mare de 84 de large + geyser + 2 rochers (le volcan se dresse derriere, script 03)   est, trottoir nord
--   D : nid de 80 de large, 5 oeufs de 22 a 30, 4 defenses de 38 qui se referment dessus + 2 rochers   est, trottoir sud
--   R : 8 empreintes de dinosaure de 2,3 fois l'ancienne taille, alternees G / D le long de la chaussee (a plat, 0,12 de haut)
-- MAP-019 suites du 10/12 (revue DA) : A = UN grand cycas + 2 petits (au lieu de 3 grands), B = squelette reduit a 88 de long + 2 rochers, os et defenses en creme (jamais blancs),
-- D = nid decale vers l'ouest (x 1368, hors de l'angle de la sortie), defenses sur la moitie du nid qui regarde la rue (vues de la chaussee), rochers hors des magasins.
-- Reserve plate (x 1148 a 1298, |z| 66 a 107,5) : rien dedans ; fougeres x <= 1146, pas de grappe entre x 1146 et 1304.
-- MAP-019 (09/12) : quand le lot ENV_Z4_Decor2 est charge, A utilise les trois Cycas (tronc lisse, couronne en eventail, crosse), B le Squelette_Gros (os de 4 a 7, 120 de long),
-- D le Nid_Panier (panier tresse de 80 de large) ; sinon les anciens maillages (Fougere_A a C, Squelette, Nid) restent en REPLI. Memes positions, meme reserve plate.
-- A lancer APRES l'import des FBX (Os, Fougeres, Falaises, Decor2). Sans eux, le script le dit et ne pose rien. N'ecrit que dans le pilote ; remplace l'ancien dossier Rue (3 petites empreintes de 00).
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("Sol") then
	note("[Z4 04] ARRET : pilote absent : lancer zone4_00_sol_et_rue.luau d'abord. Rien n'a ete touche.")
	return fin()
end
local cyc = { A = findRoot("ENV_Z4_Cycas_A"), B = findRoot("ENV_Z4_Cycas_B"), C = findRoot("ENV_Z4_Cycas_C") }
local useCyc = (cyc.A and cyc.B and cyc.C) and true or false
local squelNew, nestNew = findRoot("ENV_Z4_Squelette_Gros"), findRoot("ENV_Z4_Nid_Panier")
local fern = useCyc and {} or { A = need("ENV_Z4_Fougere_A"), B = need("ENV_Z4_Fougere_B"), C = need("ENV_Z4_Fougere_C") }
local rock = { A = need("ENV_Z4_Rocher_A"), B = need("ENV_Z4_Rocher_B"), C = need("ENV_Z4_Rocher_C") }
local squel = squelNew or need("ENV_Z4_Squelette")
local nest = nestNew or need("ENV_Z4_Nid")
local egg, tuskA = need("ENV_Z4_Oeuf"), need("ENV_Z4_Defense_A")
local mare, geyser = need("ENV_Z4_Mare"), need("ENV_Z4_Geyser")
if #missing > 0 then
	note(("[Z4 04] ARRET : maillages absents : %s. Importer les FBX (voir MAP-011), puis relancer. Rien n'a ete touche."):format(table.concat(missing, ", ")))
	return fin()
end

local box = Instance.new("Folder")
box.Name = "Z4_Grappes"
local TURQ = { Taches = "2BB5A6" }
local ROC = { Roche = "C98A5E" }
local BONE = "D2BE95"                         -- os creme (entre EBDCB4 et C9B48A), gris chaud qui tient sous le Lighting violet : jamais blanc
local BONEC = { Os = BONE, Crane = BONE, Defense = BONE, Base = BONE }
local EGGSHELL = "DDC99B"          -- petits rochers en roche claire (palette), pour qu'ils se detachent du mur brun et de l'herbe
note(("[Z4 04] maillages : cycas %s ; squelette %s ; nid %s."):format(useCyc and "Decor2 (Cycas A a C, tronc lisse)" or "anciens (Fougere A a C, REPLI)", squelNew and "Decor2 (Squelette_Gros)" or "ancien (REPLI)", nestNew and "Decor2 (Nid_Panier)" or "ancien (REPLI)"))

-- trone epaissi : la Trunk de chaque fougere est elargie de 1,5 (x, z) autour de son axe, la hauteur ne change pas ; le pied reste au sol
local function fatTrunk(m, f)
	for _, d in m:GetDescendants() do
		if d:IsA("MeshPart") and (d.Name:gsub("%.%d+$", "")) == "Trunk" then
			d.Size = Vector3.new(d.Size.X * f, d.Size.Y, d.Size.Z * f)
		end
	end
end

-- A : trio serre, couronnes qui se recouvrent comme sur la planche ; couronne a plus de 35 du sol, hors de la reserve plate (x <= 1146)
local GA = fold(box, "Grappe_A_Fougeres")
if useCyc then
	-- 10/12 : UN grand cycas (A, echelle 0,85 : 58 de haut pour 76 de couronne) + 2 petits (B 0,45 : 26 de haut pour 37 de couronne ; C 0,38 : 19 pour 29), a x <= 1146 (hors reserve plate) ;
	-- les petits restent a z >= 104 (couloir des passants z 72 a 79 degage)
	place(cyc.A, GA, "Cycas_A", 1056, 0, 120, math.rad(20), { k = 0.85, drop = 1 })
	place(cyc.B, GA, "Cycas_B", 1094, 0, 108, math.rad(140), { k = 0.45, drop = 0.6 })
	place(cyc.C, GA, "Cycas_C", 1100, 0, 142, math.rad(260), { k = 0.38, drop = 0.5 })
else
	fatTrunk(place(fern.A, GA, "Fougere_A", 1062, 0, 118, math.rad(20), { h = 78, drop = 1 }), 1.5)
	fatTrunk(place(fern.B, GA, "Fougere_B", 1088, 0, 112, math.rad(140), { h = 66, drop = 1 }), 1.5)
	fatTrunk(place(fern.C, GA, "Fougere_C", 1100, 0, 140, math.rad(260), { h = 58, drop = 1 }), 1.5)
end
place(rock.A, GA, "Rocher_A1", 1040, 0, 94, math.rad(30), { len = 18, drop = 0.8, colors = ROC })
place(rock.B, GA, "Rocher_A2", 1032, 0, 146, math.rad(100), { len = 13, drop = 0.8, colors = ROC })

-- B : squelette de 88 de long (10/12 : reduit de 120 a 88), crane vers +x ; queue a l'ouest
local GB = fold(box, "Grappe_B_Squelette")
local head = dirBase(squel, "Crane", "Os")
local yawS = head and (angleOf(Vector3.new(1, 0, 0)) - angleOf(head)) or 0
place(squel, GB, "Squelette_Rex", 1074, 0, -122, yawS, { len = squelNew and 88 or 86, drop = 0.5, colors = BONEC })
place(rock.C, GB, "Rocher_B1", 1128, 0, -98, math.rad(70), { len = 16, drop = 0.8, colors = ROC })
place(rock.A, GB, "Rocher_B2", 1024, 0, -100, math.rad(210), { len = 11, drop = 0.8, colors = ROC })

-- C : mare de 84 de large (profondeur 57, bord a 9 de haut), geyser au milieu (vapeur posee par le script 06), 2 rochers
local GC = fold(box, "Grappe_C_Mare")
place(mare, GC, "Mare", 1376, 0, 112, 0, { len = 84, drop = 0.2 })
place(geyser, GC, "Geyser", 1376, 2, 112, math.rad(40), { len = 26, colors = ROC })
place(rock.C, GC, "Rocher_C1", 1431, 0, 100, math.rad(200), { len = 18, drop = 0.8, colors = ROC })
place(rock.B, GC, "Rocher_C2", 1322, 0, 98, math.rad(310), { len = 13, drop = 0.8, colors = ROC })

-- D : nid de 80 de large, 5 oeufs, 4 defenses (2 de chaque cote, penchees vers le centre), 2 rochers
local GD = fold(box, "Grappe_D_Nid")
local NX, NZ = 1368, -130            -- 10/12 : decale de 8 vers l'ouest (le nid entrait dans l'angle SE du mur), sans lacet (boite de 80 de large)
place(nest, GD, "Nid_D", NX, 0, NZ, 0, { len = 80, drop = 0.4, colors = nestNew and { Fond = "5E3B1E" } or nil })
local EGGS = {
	{ "Oeuf_D1", -13, -8, 24, 20, nil }, { "Oeuf_D2", 11, -12, 26, 100, TURQ }, { "Oeuf_D3", 15, 8, 22, 200, nil },
	{ "Oeuf_D4", -9, 13, 25, 300, TURQ }, { "Oeuf_D5", 0, 0, 30, 60, nil },
}
for _, e in EGGS do
	place(egg, GD, e[1], NX + e[2], 4, NZ + e[3], math.rad(e[5]), { h = e[4], colors = { Coque = EGGSHELL, Taches = e[6] and e[6].Taches or nil } })
end
-- defenses : le sens de courbure est lu sur le maillage (centre de « Defense » par rapport a « Base »), puis le lacet les fait se refermer vers le centre du nid
local cA, cB = centerOf(tuskA, "Defense"), centerOf(tuskA, "Base")
local curveSign = (cA and cB and (cA.X - cB.X) < 0) and -1 or 1
local function tuskToward(name, x, z, tx, tz)
	local u = Vector3.new(tx - x, 0, tz - z).Unit
	place(tuskA, GD, name, x, 0, z, angleOf(u) - angleOf(Vector3.new(curveSign, 0, 0)), { anchor = "Base", h = 38, drop = 1.5, colors = BONEC })
end
-- 10/12 : les 4 defenses sont sur la moitie du nid qui regarde la rue (rayon 52, angles 25, 70, 110 et 155 degres depuis +x vers la rue) et se referment vers le centre : de la chaussee, a
-- hauteur d'yeux, on les voit au-dessus du bord du nid (avant : D1, D3 et D4 etaient derriere lui, 0 vue sur 36). Rien d'autre ne change (38 de haut, memes oeufs).
for i, a in { 25, 70, 110, 155 } do
	tuskToward(("Defense_D%d"):format(i), NX + 52 * math.cos(math.rad(a)), NZ + 52 * math.sin(math.rad(a)), NX, NZ)
end
place(rock.B, GD, "Rocher_D1", 1320, 0, -150, math.rad(40), { len = 14, drop = 0.8, colors = ROC })
place(rock.C, GD, "Rocher_D2", 1428, 0, -128, math.rad(160), { len = 15, drop = 0.8, colors = ROC })

-- R : piste d'empreintes (talon + 3 orteils, a plat) ; orteils vers +x : lacet -90 degres ; pas de 52, alternees z -24 / +22
local RU = fold(box, "Rue_Empreintes")
local SC = 2.3
local PISTE = {
	{ 1030, -24, -84 }, { 1082, 22, -96 }, { 1136, -26, -88 }, { 1188, 24, -94 }, { 1242, -22, -86 }, { 1296, 26, -92 }, { 1350, -24, -84 }, { 1404, 22, -96 },
}
for i, e in PISTE do
	local cf = CFrame.new(e[1], 0.1, e[2]) * CFrame.Angles(0, math.rad(e[3]), 0)
	local function loc(dx, dz, a) return cf * CFrame.new(dx * SC, 0, dz * SC) * CFrame.Angles(0, math.rad(a), 0) end
	mk(RU, ("Empreinte_%d_Talon"):format(i), 0, 0, 0, 7 * SC, 0.12, 6 * SC, "8F4F2B", "D", { cf = loc(0, 4.5, 0) })
	mk(RU, ("Empreinte_%d_Orteil_G"):format(i), 0, 0, 0, 2.8 * SC, 0.12, 8 * SC, "8F4F2B", "D", { cf = loc(-4.2, -3.5, 18) })
	mk(RU, ("Empreinte_%d_Orteil_C"):format(i), 0, 0, 0, 2.8 * SC, 0.12, 9.5 * SC, "8F4F2B", "D", { cf = loc(0, -4.5, 0) })
	mk(RU, ("Empreinte_%d_Orteil_D"):format(i), 0, 0, 0, 2.8 * SC, 0.12, 8 * SC, "8F4F2B", "D", { cf = loc(4.2, -3.5, -18) })
end

local parts, scripts, highlights, tags = stats(box)
local out_, plate = 0, 0
for _, d in box:GetDescendants() do
	if d:IsA("BasePart") then
		local b = bounds(d)
		if b[1] < X0 - 0.5 or b[2] > X1 + 0.5 or math.abs(((b[5] + b[6]) / 2)) > 150 then out_ += 1 end
		-- reserve plate : x 1148 a 1298, |z| 66 a 107,5, rien de plus de 2 de haut
		if d:IsA("MeshPart") and b[4] > 2 and b[2] > 1148 and b[1] < 1298 and ((b[5] < 107.5 and b[6] > 66) or (-b[6] < 107.5 and -b[5] > 66)) then plate += 1; note("   RESERVE : " .. d:GetFullName()) end
	end
end
note(("1. 4 grappes + piste : %d pieces (dont 32 d'empreintes), %d script, %d Highlight, %d tag ; %d piece(s) hors de la zone ou au-dela du trottoir (|z| 150) ; %d MeshPart dans la reserve plate (attendu 0)."):format(parts, scripts, highlights, tags, out_, plate))
-- boite de chaque grande piece : la couronne des fougeres doit rester a x <= 1146 et a plus de 35 du sol sur le couloir des passants (z 72 a 79)
for _, g in { GA, GB, GC, GD } do
	for _, f in g:GetChildren() do
		if f:IsA("Model") and not f.Name:match("^Rocher") and not f.Name:match("^Oeuf") then
			local mn, mx = aabbOf(meshParts(f))
			note(("   %s : x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f."):format(f.Name, mn.X, mx.X, mn.Y, mx.Y, mn.Z, mx.Z))
		end
	end
end

if DRY_RUN then
	box:Destroy()
	note("[Z4 04] DRY_RUN termine : rien n'a ete ecrit.")
else
	CS:SetWaypoint("zone4_04 debut")
	local nm, n = backup(pilote)
	note(("   sauvegarde : MapBackups/%s (%d descendants)."):format(nm, n))
	local old = pilote:FindFirstChild("Z4_Grappes")
	if old then old:Destroy() end
	local oldRue = pilote:FindFirstChild("Rue")           -- les 3 petites empreintes du script 00 : remplacees par la piste ci-dessus
	if oldRue then oldRue:Destroy(); note("   ancien dossier Rue (3 empreintes) retire.") end
	box.Parent = pilote
	local moved = storeImports()
	if moved > 0 then note(("   %d import(s) ENV_Z4_* ranges dans ServerStorage/Assets/Env/Zone4_Prehistoire."):format(moved)) end
	CS:SetWaypoint("zone4_04 fin")
	note("[Z4 04] grappes posees. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()

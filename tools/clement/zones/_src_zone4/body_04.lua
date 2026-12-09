
-- Les 4 grappes (un grand repere + 2 ou 3 petits, sol vide entre elles) : maillages Blender, aucune piece de decor en plus.
--   A : 3 fougeres geantes (cycas a crosse, h 55 a 70) + 1 rocher            ouest, trottoir nord
--   B : squelette de T-Rex (62 de long, crane vers l'ouest) + nid de 3 oeufs + 1 rocher   ouest, trottoir sud
--   C : mare turquoise + geyser + 2 rochers                                   est, trottoir nord
--   D : nid d'oeufs geants (5) + 3 cotes de mammouth + 1 crane de mammouth   est, trottoir sud
-- A lancer APRES l'import des FBX ENV_Z4_Os.fbx, ENV_Z4_Fougeres.fbx et ENV_Z4_Falaises.fbx (rochers, mare, geyser). Sans eux, le script le dit et ne pose rien.
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("Sol") then
	note("[Z4 04] ARRET : pilote absent : lancer zone4_00_sol_et_rue.luau d'abord. Rien n'a ete touche.")
	return fin()
end
local fern = { A = need("ENV_Z4_Fougere_A"), B = need("ENV_Z4_Fougere_B"), C = need("ENV_Z4_Fougere_C") }
local rock = { A = need("ENV_Z4_Rocher_A"), B = need("ENV_Z4_Rocher_B"), C = need("ENV_Z4_Rocher_C") }
local squel, nest, egg, rib, skull = need("ENV_Z4_Squelette"), need("ENV_Z4_Nid"), need("ENV_Z4_Oeuf"), need("ENV_Z4_Cote"), need("ENV_Z4_CraneMammouth")
local mare, geyser = need("ENV_Z4_Mare"), need("ENV_Z4_Geyser")
if #missing > 0 then
	note(("[Z4 04] ARRET : maillages absents : %s. Importer les FBX (voir MAP-011), puis relancer. Rien n'a ete touche."):format(table.concat(missing, ", ")))
	return fin()
end

local box = Instance.new("Folder")
box.Name = "Z4_Grappes"
local TURQ = { Taches = "2BB5A6" }

-- A : fougeres (taille voulue en hauteur ; couronne large de 1,2 fois la hauteur, a plus de 35 studs du sol : le couloir des passants z 72-79 reste libre en bas)
local GA = fold(box, "Grappe_A_Fougeres")
place(fern.A, GA, "Fougere_A", 1046, 0, 105, math.rad(20), { h = 70, drop = 1 })
place(fern.B, GA, "Fougere_B", 1100, 0, 98, math.rad(140), { h = 62, drop = 1 })
place(fern.C, GA, "Fougere_C", 1138, 0, 108, math.rad(260), { h = 55, drop = 1 })
place(rock.A, GA, "Rocher_A", 1072, 0, 114, math.rad(30), { len = 14, drop = 0.8 })

-- B : squelette (crane vers l'ouest : sens lu sur les pieces Crane et Os), nid de 3 oeufs, rocher
local GB = fold(box, "Grappe_B_Squelette")
local head = dirXZ(squel, "Crane", "Os")
local yawS = head and (angleOf(Vector3.new(-1, 0, 0)) - angleOf(head)) or 0
place(squel, GB, "Squelette_Rex", 1062, 0, -100, yawS, { len = 64, drop = 0.5 })
place(nest, GB, "Nid_B", 1120, 0, -104, 0, { len = 20, drop = 0.3 })
place(egg, GB, "Oeuf_B1", 1117, 0.6, -106, math.rad(10), { h = 9 })
place(egg, GB, "Oeuf_B2", 1123, 0.6, -107, math.rad(80), { h = 8.2, colors = TURQ })
place(egg, GB, "Oeuf_B3", 1120, 0.6, -100.5, math.rad(150), { h = 9.6 })
place(rock.B, GB, "Rocher_B", 1141, 0, -92, math.rad(70), { len = 12, drop = 0.8 })

-- C : mare (40 x 26), geyser au milieu (la vapeur est posee par le script 06), deux rochers
local GC = fold(box, "Grappe_C_Mare")
place(mare, GC, "Mare", 1345, 0, 100, 0, { len = 40, drop = 0.2 })
place(geyser, GC, "Geyser", 1345, 1.2, 100, math.rad(40), { len = 10 })
place(rock.C, GC, "Rocher_C1", 1395, 0, 96, math.rad(200), { len = 15, drop = 0.8 })
place(rock.A, GC, "Rocher_C2", 1413, 0, 111, math.rad(310), { len = 11, drop = 0.8 })

-- D : nid d'oeufs geants (5 oeufs de 12 a 18), 3 cotes de mammouth en rang, crane de mammouth face a la rue (+z)
local GD = fold(box, "Grappe_D_Nid")
place(nest, GD, "Nid_D", 1345, 0, -100, math.rad(15), { len = 38, drop = 0.4 })
place(egg, GD, "Oeuf_D1", 1339, 1.2, -104, math.rad(20), { h = 14 })
place(egg, GD, "Oeuf_D2", 1350, 1.2, -105, math.rad(100), { h = 16, colors = TURQ })
place(egg, GD, "Oeuf_D3", 1352, 1.2, -96, math.rad(200), { h = 12 })
place(egg, GD, "Oeuf_D4", 1340, 1.2, -95, math.rad(300), { h = 13, colors = TURQ })
place(egg, GD, "Oeuf_D5", 1345.5, 1.2, -100, math.rad(60), { h = 18 })
for i, x in { 1392, 1404, 1416 } do
	place(rib, GD, ("Cote_D%d"):format(i), x, 0, -96, 0, { h = 26, drop = 0.5 })
end
local face = dirXZ(skull, "Orbites", "Crane")
local yawK = face and (angleOf(Vector3.new(0, 0, 1)) - angleOf(face)) or 0
place(skull, GD, "Crane_Mammouth_D", 1378, 0, -128, yawK, { len = 26, drop = 0.4 })

local parts, scripts, highlights, tags = stats(box)
local out_ = 0
for _, d in box:GetDescendants() do
	if d:IsA("BasePart") then
		local b = bounds(d)
		if b[1] < X0 - 0.5 or b[2] > X1 + 0.5 or math.abs(((b[5] + b[6]) / 2)) > 150 then out_ += 1 end
	end
end
note(("1. 4 grappes : %d pieces (MeshPart), %d script, %d Highlight, %d tag ; %d piece(s) hors de la zone ou au-dela du trottoir (|z| 150)."):format(parts, scripts, highlights, tags, out_))
-- couronnes de fougeres : boite de chaque modele (le couloir des passants z 72-79 doit rester libre sous y 30)
for _, f in GA:GetChildren() do
	if f.Name:match("^Fougere") then
		local mn, mx = aabbOf(meshParts(f))
		note(("   %s : x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f."):format(f.Name, mn.X, mx.X, mn.Y, mx.Y, mn.Z, mx.Z))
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
	box.Parent = pilote
	local moved = storeImports()
	if moved > 0 then note(("   %d import(s) ENV_Z4_* ranges dans ServerStorage/Assets/Env/Zone4_Prehistoire."):format(moved)) end
	CS:SetWaypoint("zone4_04 fin")
	note("[Z4 04] grappes posees. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()

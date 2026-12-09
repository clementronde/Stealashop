
-- MAP-017 (09/12) : relief refait d'apres planche_rue_v1.png. Un MUR DE CANYON CONTINU des deux cotes (deux couches de falaises qui se recouvrent, la mer ne se voit plus entre elles)
-- et un volcan plus pres de l'axe, dans l'intervalle est nord (x 1304 a 1448), derriere la mare. La rue continue vers la zone 5 au-dela de 1448 : rien ne coupe la chaussee ni les trottoirs.
-- Maillages Blender a facettes (ENV_Z4_Volcan et ENV_Z4_Falaise_A a D deja publies), sans collision ni ombre. A lancer APRES l'import des FBX (ranges dans ServerStorage/Assets/Env/Zone4_Prehistoire).
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("Sol") then
	note("[Z4 03] ARRET : pilote absent : lancer zone4_00_sol_et_rue.luau d'abord. Rien n'a ete touche.")
	return fin()
end
local volcan = need("ENV_Z4_Volcan")
local tplF = { A = need("ENV_Z4_Falaise_A"), B = need("ENV_Z4_Falaise_B"), C = need("ENV_Z4_Falaise_C"), D = need("ENV_Z4_Falaise_D") }
if #missing > 0 then
	note(("[Z4 03] ARRET : maillages absents : %s. Importer ENV_Z4_Volcan.fbx et ENV_Z4_Falaises.fbx (Importateur 3D, reglages par defaut), puis relancer. Rien n'a ete touche."):format(table.concat(missing, ", ")))
	return fin()
end

local box = Instance.new("Folder")
box.Name = "Z4_Relief"
local F = fold(box, "Falaises")
-- rapport profondeur / largeur des 4 modules (mesure sur les boites Blender : 76,2 x 50,3 / 77,5 x 46,6 / 80,6 x 40,7 / 76,8 x 50,3)
local DEP = { A = 50.33 / 76.2, B = 46.58 / 77.47, C = 40.73 / 80.58, D = 50.25 / 76.8 }
-- 09/12 : la roche est reechauffee (8A5638 au lieu de 82523F) : sous le Lighting violet la capture v2 virait au mauve, la planche est brun-rouge chaud
local ROCHE = { Roche = "8A5638" }
-- { module, x du centre, cote (+1 nord / -1 sud), z du bord avant (cote rue), largeur en x }
-- couche du fond : bord avant a z 286, derriere les magasins (leur salle finit a z 279) ; 7 modules par cote qui se recouvrent de 10 a 22, de x 998 a 1448 d'un seul tenant
-- couche de devant : bord avant a z 186, seulement dans les deux intervalles entre les magasins et la coupure (x 998 a 1143 et 1303 a 1448) ; l'intervalle est nord appartient au volcan
local ZR, ZF = 286, 186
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
note(("1. falaises : %d modules en 2 couches (fond : 14 modules continus de x 998 a 1448 ; devant : 6 dans les intervalles), roche brune chaude #8A5638, sans collision ni ombre."):format(#MOD))

-- volcan : pres de l'axe sans toucher la rue. Centre (1376 ; 205), largeur 144 (x 1304 a 1448, collee a la fin de la zone), hauteur environ 157.
-- Son bord le plus bas arrive a z 133 (la pente haute commence vers z 150) : les trottoirs et la chaussee restent libres, la rue passe sous lui vers la zone 5 sans qu'il la ferme.
local VX, VZ = 1376, 205
local V = place(volcan, box, "Volcan", VX, 0, VZ, 0, { len = 144, drop = 1 })
V.Parent = box
local vmn, vmx = aabbOf(meshParts(V))
note(("2. volcan : boite x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f (centre x %d, z %d)."):format(vmn.X, vmx.X, vmn.Y, vmx.Y, vmn.Z, vmx.Z, VX, VZ))
V:SetAttribute("CratereY", vmx.Y)
V:SetAttribute("CratereX", (vmn.X + vmx.X) / 2)
V:SetAttribute("CratereZ", (vmn.Z + vmx.Z) / 2)

local parts, scripts, highlights, tags = stats(box)
local inside = 0
for _, d in box:GetDescendants() do
	if d:IsA("BasePart") then
		local b = bounds(d)
		if b[1] < X0 - 0.5 or b[2] > X1 + 0.5 then inside += 1 end
	end
end
note(("3. relief : %d pieces (MeshPart), %d script, %d Highlight, %d tag ; %d piece(s) hors de x %d a %d."):format(parts, scripts, highlights, tags, inside, X0, X1))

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

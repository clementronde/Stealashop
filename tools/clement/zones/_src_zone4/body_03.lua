
-- Volcan (centre x 1355, z +350, hauteur 190) et falaises de roche brune (14 modules) : maillages Blender a facettes, sans collision ni ombre.
-- A lancer APRES l'import des FBX ENV_Z4_Volcan.fbx et ENV_Z4_Falaises.fbx (Importateur 3D). Sans eux, le script le dit et ne pose rien.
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
-- modules : { cle, x, z, lacet (degres), largeur voulue (en x) }. Falaises derriere les trottoirs (z 150 a 235), a l'ecart des magasins (x 1143 a 1303), et au fond (z 285 a 332).
-- Roche brune, jamais rouge ; hauteurs naturelles des modules (70 a 113) ; les modules d'un meme intervalle ne se touchent que par la pointe.
local MOD = {
	{ "A", 1035, 190, 0, 68 }, { "C", 1103, 195, 180, 68 }, { "D", 1338, 190, 180, 68 }, { "B", 1406, 195, 0, 68 },
	{ "B", 1035, -190, 180, 68 }, { "D", 1103, -195, 0, 68 }, { "C", 1338, -190, 0, 68 }, { "A", 1406, -195, 180, 68 },
	{ "D", 1040, 300, 90, 76 }, { "B", 1118, 296, 270, 76 }, { "A", 1196, 302, 0, 76 },
	{ "C", 1040, -300, 270, 76 }, { "A", 1118, -296, 90, 76 }, { "D", 1196, -302, 180, 76 },
}
for i, m in MOD do
	-- la largeur voulue est celle du module tourne a 0 ou 180 ; pour 90 / 270 on regle sur la profondeur (z) : l'echelle est la meme dans les deux cas
	place(tplF[m[1]], F, ("Falaise_%02d_%s"):format(i, m[1]), m[2], 0, m[3], math.rad(m[4]), { len = m[5], drop = 1 })
end
note(("1. falaises : %d modules (roche brune #82523F, sans collision ni ombre)."):format(#MOD))

-- volcan : base r 86, hauteur 190, au fond, a droite de l'axe ; les coulees (Volcan_Lave) sont en Neon terne
local V = place(volcan, box, "Volcan", 1355, 0, 350, 0, { h = 190, drop = 1 })
V.Parent = box
local vmn, vmx = aabbOf(meshParts(V))
note(("2. volcan : boite x %.0f a %.0f, y %.0f a %.0f, z %.0f a %.0f (cratere en x 1355, z 350)."):format(vmn.X, vmx.X, vmn.Y, vmx.Y, vmn.Z, vmx.Z))
V:SetAttribute("CratereY", vmx.Y)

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
	local moved = storeImports()
	if moved > 0 then note(("   %d import(s) ENV_Z4_* ranges dans ServerStorage/Assets/Env/Zone4_Prehistoire."):format(moved)) end
	CS:SetWaypoint("zone4_03 fin")
	note("[Z4 03] relief pose. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()

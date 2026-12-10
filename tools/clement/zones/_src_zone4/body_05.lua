
-- Trajets/Passants (reperes de donnees, aucun PNJ) et Figurants (4 reperes : la cueilleuse, le porteur d'oeuf, un vigile par magasin). Noms UNIQUES (zone 3 : jusqu'a 5 pieces de meme nom).
-- Les modeles (cueilleuse, porteur d'oeuf, vigile prehistorique) viendront d'une tache OBJ ; le code et les deplacements sont a Cantin.
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("Trajets") then
	note("[Z4 05] ARRET : pilote ou dossier Trajets absent : lancer zone4_00_sol_et_rue.luau d'abord. Rien n'a ete touche.")
	return fin()
end
local box = Instance.new("Folder")
box.Name = "Passants"
-- 4 couloirs sur les trottoirs (z +-72 et +-79), points d'arret hors de x 1178 a 1268 (devant les vitres) et hors des grappes
local PATHS = {
	N1 = { "Loop", { { 1010, 72 }, { 1050, 72 }, { 1090, 72 }, { 1090, 79 }, { 1050, 79 }, { 1010, 79 } } },
	N2 = { "PingPong", { { 1330, 75.5 }, { 1370, 75.5 }, { 1420, 75.5 } } },
	S1 = { "Loop", { { 1010, -72 }, { 1050, -72 }, { 1090, -72 }, { 1090, -79 }, { 1050, -79 }, { 1010, -79 } } },
	S2 = { "PingPong", { { 1330, -75.5 }, { 1370, -75.5 }, { 1420, -75.5 } } },
}
local names = { "N1", "N2", "S1", "S2" }
local count = 0
for _, pname in names do
	local def = PATHS[pname]
	for i, pt in def[2] do
		local p = mk(box, ("Passant_%s_%02d"):format(pname, i), pt[1], 0.3, pt[2], 2, 0.4, 2, "2BB3B1", "S", { tr = 1, query = false })
		p:SetAttribute("Trajet", pname)
		p:SetAttribute("Ordre", i)
		p:SetAttribute("Mode", def[1])
		count += 1
	end
end
note(("1. 4 trajets de passants : %d reperes invisibles 2 x 0,4 x 2, noms uniques (Passant_<trajet>_<ordre>), attributs Trajet, Ordre, Mode."):format(count))

local fig = Instance.new("Folder")
fig.Name = "Figurants"
local FIG = {
	{ "Figurant_Cueilleuse_Repere", 1060, 0.5, 86, "Passant 1 : cueilleuse (tunique en peau tachetee, couronne de feuilles, botte de frondes dans le dos)" },
	{ "Figurant_PorteurOeuf_Repere", 1385, 0.5, -86, "Passant 2 : porteur d'oeuf (torse nu, os dans les cheveux, oeuf tachete sous le bras)" },
	{ "Vigile_Z4_Mammoth_Repere", XC + 49, 0.5, 135, "Vigile du magasin nord (brute en pagne de peau, casque en crane de tricératops, massue en femur)" },
	{ "Vigile_Z4_Rex_Repere", XC + 49, 0.5, -135, "Vigile du magasin sud (meme modele)" },
}
for _, f in FIG do
	local p = mk(fig, f[1], f[2], f[3], f[4], 1.2, 1.2, 1.2, "FF8A3D", "S", { tr = 1, query = false })
	p:SetAttribute("Role", f[5])
end
note("2. 4 reperes de figurants (aucun modele ni Humanoid : tache OBJ a part) : cueilleuse, porteur d'oeuf, un vigile par magasin.")

-- controles : noms uniques, hors de la zone des vitres, hors des grappes
local seen, dup, devant = {}, 0, 0
for _, d in { box, fig } do
	for _, c in d:GetChildren() do
		if seen[c.Name] then dup += 1 end
		seen[c.Name] = true
		if c.Name:match("^Passant_") and math.abs(c.Position.X - XC) < 45 then devant += 1 end
	end
end
note(("3. %d nom(s) en double, %d repere(s) de passant a moins de 45 studs de l'axe des vitres."):format(dup, devant))

if DRY_RUN then
	box:Destroy(); fig:Destroy()
	note("[Z4 05] DRY_RUN termine : rien n'a ete ecrit.")
else
	CS:SetWaypoint("zone4_05 debut")
	local nm, n = backup(pilote)
	note(("   sauvegarde : MapBackups/%s (%d descendants)."):format(nm, n))
	local tr = pilote.Trajets
	local old = tr:FindFirstChild("Passants")
	if old then old:Destroy() end
	box.Parent = tr
	local oldF = pilote:FindFirstChild("Figurants")
	if oldF then oldF:Destroy() end
	fig.Parent = pilote
	CS:SetWaypoint("zone4_05 fin")
	note("[Z4 05] trajets et figurants poses. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
end
return fin()

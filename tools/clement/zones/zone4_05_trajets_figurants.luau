--!nocheck
-- Zone 4 Prehistoire : trajets de passants et reperes de figurants
-- Zone 4 Prehistoire (MAP-011, etape 4), script 05. Genere par tools/clement/zones/_src_zone4/build.py : ne pas editer ici, changer les fragments *.lua de _src_zone4.
-- Coordonnees DE LA MAP (repere du placement MAP-012) : la zone 4 va de x 998 (fin de la neige de la zone 3) a x 1448 ; rue en z = 0 ; dessus du sol y = 0.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, dans l'ordre (voir MAP-011.md). DRY_RUN = true par defaut : tout est calcule et compte, rien n'est ecrit.
-- Garde DEV par PlaceId. Sauvegarde du pilote dans ServerStorage/MapBackups/<date>_zone4_05_trajets_figurants avant toute ecriture. ChangeHistoryService.
-- Ne touche que Workspace/_PROTO_ZONE4_PREHISTOIRE. Aucun Script, aucun Highlight, aucun tag, Lighting / Terrain / 4 dossiers d'Ironix intacts.
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local X0, X1, XC = 998, 1448, 1223          -- debut, fin, centre des magasins (vitres x 1184,5 a 1261,5)
local STEP_ID, STEP_NAME = "05", "trajets_figurants"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z4 %s] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(STEP_ID, game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
note(("[Z4 %s] %s : %s"):format(STEP_ID, STEP_NAME, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local function hex(h) return Color3.fromHex(h) end
local MATS = {
	S = Enum.Material.SmoothPlastic, F = Enum.Material.Fabric, W = Enum.Material.Wood, G = Enum.Material.Grass, D = Enum.Material.Ground,
	L = Enum.Material.Slate, B = Enum.Material.Basalt, N = Enum.Material.Neon, Gl = Enum.Material.Glass, SD = Enum.Material.Sandstone, P = Enum.Material.Plastic,
}
local nParts = 0
-- mk : une piece. o = { cf, rx, ry, rz (degres), tr, coll, shadow, query, wedge }
local function mk(parent, name, cx, cy, cz, sx, sy, sz, col, mat, o)
	o = o or {}
	local p = Instance.new(o.wedge and "WedgePart" or "Part")
	p.Name = name
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = Vector3.new(sx, sy, sz)
	p.CFrame = o.cf or (CFrame.new(cx, cy, cz) * CFrame.Angles(0, math.rad(o.ry or 0), 0) * CFrame.Angles(math.rad(o.rx or 0), 0, math.rad(o.rz or 0)))
	p.Color = hex(col)
	p.Material = MATS[mat] or mat
	p.Transparency = o.tr or 0
	p.CanCollide = o.coll == true
	p.CastShadow = o.shadow == true
	p.CanQuery = o.query ~= false
	p.CanTouch = false
	p.Parent = parent
	nParts += 1
	return p
end
local function fold(parent, name)
	local f = Instance.new("Folder"); f.Name = name; f.Parent = parent
	return f
end
local function bounds(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return { q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz }
end
local function backup(pilote)
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	local base = ("%s_zone4_%s_%s"):format(DATE, STEP_ID, STEP_NAME)
	local nm, k = base, 1
	while mb:FindFirstChild(nm) do k += 1; nm = base .. "_" .. k end
	local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
	return nm, #bk:GetDescendants()
end
local function stats(root)
	local parts, scripts, highlights, tags = 0, 0, 0, 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then parts += 1 end
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then highlights += 1 end
		if #CollectionService:GetTags(d) > 0 then tags += 1 end
	end
	return parts, scripts, highlights, tags
end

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
	{ "Vigile_Z4_Mammoth_Repere", XC + 49, 0.5, 135, "Vigile du magasin nord (brute en pagne de peau, casque en crane de triceratops, massue en femur)" },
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

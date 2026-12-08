--!nocheck
-- Zone 3 Noel, script 01 : GABARIT GRIS (map-zones, 07/12). Genere par Zone3_noel/_src/gen_z3_gabarit.py : ne pas editer ici, changer spec_z3.py.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, APRES zone3_00_ranger_long240.luau (accord de Clement).
-- Rejouable : un 2e lancement sauvegarde l'ancien pilote dans ServerStorage/MapBackups/<date>_zone3_gabarit_<n> puis le refait. Ne touche que Workspace/_PROTO_ZONE3_NOEL.
-- Contenu : sol de neige (Parts Material.Snow), transition depuis le sable de la zone 2, chaussee de neige tassee, arche ZoneGate (volumes gris),
--   2 magasins gris face a face (Nord = Atelier, Sud = Poste) avec les noms du contrat, volume reserve du sapin geant, patinoire, maisons de fond (volumes),
--   12 points NightPatrol et le repere TruckSpawn. Aucun tag, attribut de jeu, script ni Highlight. Lighting, Terrain et les 4 dossiers d'Ironix intacts.
-- Apres le lancement : _G.Z3_GABARIT_RAYS() relance les rayons de la rue vers les vitres, dans le vrai DEV (tout objet pose depuis sera pris en compte).
local L0, LONG, XC = 3010, 314, 3167
local DATE = "2026-12-07"
local PILOTE = "_PROTO_ZONE3_NOEL"
local DEV_PLACE_ID = 131580149465482
local FORCE = false            -- true : continuer meme si un autre objet du Workspace occupe la boite de la zone 3
local ATTENDU = 80
local TREE_X, TREE_Z = 3058.5, 104

-- {dossier, nom, cx, cy, cz, sx, sy, sz, couleur, matiere, transparence, collision, rotY, forme, vertical, CanQuery}
local PARTS = {
	{"Sol","Neige_Sol_Rue",3177,-1,0,294,2,238.5,"F2F7FC","Snow",0,true,0,"Block",false,true},
	{"Sol","Neige_Flanc_O_N",3058.5,-1,134.625,57,2,30.75,"F2F7FC","Snow",0,true,0,"Block",false,true},
	{"Sol","Neige_Flanc_E_N",3285.5,-1,134.625,77,2,30.75,"F2F7FC","Snow",0,true,0,"Block",false,true},
	{"Sol","Neige_Flanc_O_S",3058.5,-1,-134.625,57,2,30.75,"F2F7FC","Snow",0,true,0,"Block",false,true},
	{"Sol","Neige_Flanc_E_S",3285.5,-1,-134.625,77,2,30.75,"F2F7FC","Snow",0,true,0,"Block",false,true},
	{"Transition","Neige_Tassee_01",3064,-0.005,2,40,0.1,52,"B9C9DA","Snow",0,false,0,"Block",false,true},
	{"Transition","Neige_Tassee_02",3104,-0.005,2,40,0.1,84,"B9C9DA","Snow",0,false,0,"Block",false,true},
	{"Transition","Neige_Tassee_03",3144,-0.005,1,40,0.1,118,"B9C9DA","Snow",0,false,0,"Block",false,true},
	{"Transition","Neige_Tassee_04",3184,-0.005,2,40,0.1,128,"B9C9DA","Snow",0,false,0,"Block",false,true},
	{"Transition","Neige_Tassee_05",3224,-0.005,-1,40,0.1,126,"B9C9DA","Snow",0,false,0,"Block",false,true},
	{"Transition","Neige_Tassee_06",3264,-0.005,-1.5,40,0.1,129,"B9C9DA","Snow",0,false,0,"Block",false,true},
	{"Transition","Neige_Tassee_07",3304,-0.005,1,40,0.1,128,"B9C9DA","Snow",0,false,0,"Block",false,true},
	{"Transition","Neige_Tache_01",3011.281,-0.005,17.455,19.804,0.1,20.1,"F2F7FC","Snow",0,false,7.289,"Block",false,true},
	{"Transition","Neige_Tache_02",3016.563,-0.005,53.965,12.238,0.1,28.338,"F2F7FC","Snow",0,false,5.622,"Block",false,true},
	{"Transition","Neige_Tache_03",3019.014,0.01,61.538,16.339,0.1,23.796,"F2F7FC","Snow",0,false,21.291,"Block",false,true},
	{"Transition","Neige_Tache_04",3023.542,-0.005,-26.229,13.711,0.1,24.914,"F2F7FC","Snow",0,false,-21.475,"Block",false,true},
	{"Transition","Neige_Tache_05",3027.43,0.01,31.133,15.114,0.1,32.625,"F2F7FC","Snow",0,false,20.543,"Block",false,true},
	{"Transition","Neige_Tache_06",3031.222,-0.005,23.939,11.407,0.1,15.232,"F2F7FC","Snow",0,false,23.041,"Block",false,true},
	{"Transition","Neige_Tache_07",3034.138,0.01,-37.836,20.76,0.1,30.496,"F2F7FC","Snow",0,false,-18.087,"Block",false,true},
	{"Transition","Neige_Tache_08",3038.287,0.025,-33.966,13.272,0.1,14.14,"F2F7FC","Snow",0,false,1.185,"Block",false,true},
	{"Transition","Neige_Tache_09",3042.217,0.025,-13.964,12.225,0.1,16.422,"F2F7FC","Snow",0,false,-22.42,"Block",false,true},
	{"Transition","Langue_Sable_01",3046.237,-0.005,49.474,19.835,0.1,19.468,"E7C77E","Sand",0,false,-18.255,"Block",false,true},
	{"Transition","Langue_Sable_02",3048.718,0.04,-36.689,12.806,0.1,23.711,"F3D9A0","Sand",0,false,-15.449,"Block",false,true},
	{"Transition","Langue_Sable_03",3056.157,0.01,30.746,18.409,0.1,29.257,"E3C27A","Sand",0,false,-7.381,"Block",false,true},
	{"Transition","Langue_Sable_04",3065.234,-0.005,57.032,16.312,0.1,17.966,"E7C77E","Sand",0,false,-0.979,"Block",false,true},
	{"Transition","Langue_Sable_05",3071.275,0.01,56.101,13.554,0.1,40.436,"F3D9A0","Sand",0,false,-25.229,"Block",false,true},
	{"Transition","Langue_Sable_06",3079.253,0.01,-11.281,16.415,0.1,40.889,"E3C27A","Sand",0,false,10.509,"Block",false,true},
	{"Transition","Langue_Sable_07",3083.979,0.025,-1.012,20.572,0.1,16.938,"E7C77E","Sand",0,false,-21.452,"Block",false,true},
	{"Transition","Langue_Sable_08",3093.61,0.025,45.901,18.478,0.1,27.818,"F3D9A0","Sand",0,false,0.361,"Block",false,true},
	{"Transition","Langue_Sable_09",3098.564,-0.005,75.298,25.465,0.1,29.493,"E3C27A","Sand",0,false,-24.932,"Block",false,true},
	{"Arche","Arche_Pilier_N",3014,22,70,8,44,10,"8C8C8C","SmoothPlastic",0,true,0,"Block",false,true},
	{"Arche","Arche_Pilier_S",3014,22,-70,8,44,10,"8C8C8C","SmoothPlastic",0,true,0,"Block",false,true},
	{"Arche","Arche_Linteau",3014,40,0,8,8,150,"8C8C8C","SmoothPlastic",0,false,0,"Block",false,true},
	{"Monument_Reserve","Sapin_Geant_Volume",3058.5,56,104,112,42,42,"1E8A4C","SmoothPlastic",0.7,false,0,"Cylinder",true,true},
	{"Monument_Reserve","Patinoire_Reserve",3057.5,0.15,-104,52,0.1,44,"BFE9F2","Ice",0,false,0,"Block",false,true},
	{"Voisins","Voisin_O_N",3058.5,27.5,159,57,55,42,"A3A3A3","SmoothPlastic",0.5,false,0,"Block",false,true},
	{"Voisins","Voisin_E_N",3285.5,27.5,159,77,55,42,"A3A3A3","SmoothPlastic",0.5,false,0,"Block",false,true},
	{"Voisins","Voisin_O_S",3058.5,27.5,-159,57,55,42,"A3A3A3","SmoothPlastic",0.5,false,0,"Block",false,true},
	{"Voisins","Voisin_E_S",3285.5,27.5,-159,77,55,42,"A3A3A3","SmoothPlastic",0.5,false,0,"Block",false,true},
	{"Magasin_Nord","Facade_G",3107.757,25.2,120.75,41.515,50.4,1.5,"A3A3A3","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Nord","Facade_D",3226.243,25.2,120.75,41.515,50.4,1.5,"A3A3A3","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Nord","Facade_Haut",3167,42.718,120.75,76.97,15.363,1.5,"A3A3A3","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Nord","Facade_Allege",3167,0.518,120.75,76.97,1.037,1.5,"A3A3A3","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Nord","Window",3167,18.037,120.375,76.97,34,0.9,"BFE6FF","Glass",0.55,true,0,"Block",false,true},
	{"Magasin_Nord","SignPart",3167,43.037,119.55,82.97,12,0.9,"8C8C8C","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Nord","Door",3216,7.2,119.6,9,14.4,0.8,"8C8C8C","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Nord","Shutter",3167,18.037,119.6,76.97,34,0.5,"A3A3A3","SmoothPlastic",1,false,0,"Block",false,false},
	{"Magasin_Nord","Bounds",3167,12.15,200.25,112.5,23.4,157.5,"FFFFFF","SmoothPlastic",1,false,0,"Block",false,false},
	{"Magasin_Nord","Floor",3167,-0.225,200.25,117,1.35,162,"C9D1DA","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Nord","Salle_Volume",3167,25.2,200.25,112.5,50.4,157.5,"8899AA","SmoothPlastic",0.85,false,0,"Block",false,false},
	{"Magasin_Nord","Enveloppe_Silhouette",3167,55,200,160,110,160,"6FA8DC","SmoothPlastic",0.9,false,0,"Block",false,false},
	{"Magasin_Nord","Zone12_Libre",3167,0.15,114,76.97,0.2,12,"F59E0B","SmoothPlastic",0.55,false,0,"Block",false,false},
	{"Magasin_Nord","Decor_Interdit",3167,0.42,92,150,0.1,56,"E04B4B","SmoothPlastic",0.8,false,0,"Block",false,false},
	{"Magasin_Sud","Facade_G",3107.757,25.2,-120.75,41.515,50.4,1.5,"A3A3A3","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Sud","Facade_D",3226.243,25.2,-120.75,41.515,50.4,1.5,"A3A3A3","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Sud","Facade_Haut",3167,42.718,-120.75,76.97,15.363,1.5,"A3A3A3","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Sud","Facade_Allege",3167,0.518,-120.75,76.97,1.037,1.5,"A3A3A3","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Sud","Window",3167,18.037,-120.375,76.97,34,0.9,"BFE6FF","Glass",0.55,true,0,"Block",false,true},
	{"Magasin_Sud","SignPart",3167,43.037,-119.55,82.97,12,0.9,"8C8C8C","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Sud","Door",3216,7.2,-119.6,9,14.4,0.8,"8C8C8C","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Sud","Shutter",3167,18.037,-119.6,76.97,34,0.5,"A3A3A3","SmoothPlastic",1,false,0,"Block",false,false},
	{"Magasin_Sud","Bounds",3167,12.15,-200.25,112.5,23.4,157.5,"FFFFFF","SmoothPlastic",1,false,0,"Block",false,false},
	{"Magasin_Sud","Floor",3167,-0.225,-200.25,117,1.35,162,"C9D1DA","SmoothPlastic",0,true,0,"Block",false,true},
	{"Magasin_Sud","Salle_Volume",3167,25.2,-200.25,112.5,50.4,157.5,"8899AA","SmoothPlastic",0.85,false,0,"Block",false,false},
	{"Magasin_Sud","Enveloppe_Silhouette",3167,55,-200,160,110,160,"6FA8DC","SmoothPlastic",0.9,false,0,"Block",false,false},
	{"Magasin_Sud","Zone12_Libre",3167,0.15,-114,76.97,0.2,12,"F59E0B","SmoothPlastic",0.55,false,0,"Block",false,false},
	{"Magasin_Sud","Decor_Interdit",3167,0.42,-92,150,0.1,56,"E04B4B","SmoothPlastic",0.8,false,0,"Block",false,false},
	{"Trajets","NightPatrol_A_Sud_01",3030,1.5,-44,3,3,3,"9B6BD6","SmoothPlastic",0.2,false,0,"Block",false,false},
	{"Trajets","NightPatrol_A_Sud_02",3090,1.5,-44,3,3,3,"9B6BD6","SmoothPlastic",0.2,false,0,"Block",false,false},
	{"Trajets","NightPatrol_A_Sud_03",3150,1.5,-44,3,3,3,"9B6BD6","SmoothPlastic",0.2,false,0,"Block",false,false},
	{"Trajets","NightPatrol_A_Sud_04",3216,1.5,-98,3,3,3,"9B6BD6","SmoothPlastic",0.2,false,0,"Block",false,false},
	{"Trajets","NightPatrol_A_Sud_05",3276,1.5,-44,3,3,3,"9B6BD6","SmoothPlastic",0.2,false,0,"Block",false,false},
	{"Trajets","NightPatrol_A_Sud_06",3314,1.5,-44,3,3,3,"9B6BD6","SmoothPlastic",0.2,false,0,"Block",false,false},
	{"Trajets","NightPatrol_B_Nord_01",3030,1.5,44,3,3,3,"9B6BD6","SmoothPlastic",0.2,false,0,"Block",false,false},
	{"Trajets","NightPatrol_B_Nord_02",3090,1.5,44,3,3,3,"9B6BD6","SmoothPlastic",0.2,false,0,"Block",false,false},
	{"Trajets","NightPatrol_B_Nord_03",3150,1.5,44,3,3,3,"9B6BD6","SmoothPlastic",0.2,false,0,"Block",false,false},
	{"Trajets","NightPatrol_B_Nord_04",3216,1.5,98,3,3,3,"9B6BD6","SmoothPlastic",0.2,false,0,"Block",false,false},
	{"Trajets","NightPatrol_B_Nord_05",3276,1.5,44,3,3,3,"9B6BD6","SmoothPlastic",0.2,false,0,"Block",false,false},
	{"Trajets","NightPatrol_B_Nord_06",3314,1.5,44,3,3,3,"9B6BD6","SmoothPlastic",0.2,false,0,"Block",false,false},
	{"Trajets","TruckSpawn_Repere",3167,0.3,0,12.6,0.2,34,"F59E0B","SmoothPlastic",0.5,false,-60,"Block",false,false},
}
-- {modele, parent, nom, x, y, z} : Attachments poses sous la piece parent (Floor), position monde
local ATTS = {
	{"Magasin_Nord","Floor","ShelfSlot_01",3137,6,129},
	{"Magasin_Nord","Floor","ShelfSlot_02",3152,6,129},
	{"Magasin_Nord","Floor","ShelfSlot_03",3167,6,129},
	{"Magasin_Nord","Floor","ShelfSlot_04",3182,6,129},
	{"Magasin_Nord","Floor","ShelfSlot_05",3197,6,129},
	{"Magasin_Nord","Floor","ShelfSlot_06",3137,20,129},
	{"Magasin_Nord","Floor","ShelfSlot_07",3152,20,129},
	{"Magasin_Nord","Floor","ShelfSlot_08",3167,20,129},
	{"Magasin_Nord","Floor","ShelfSlot_09",3182,20,129},
	{"Magasin_Nord","Floor","ShelfSlot_10",3197,20,129},
	{"Magasin_Nord","Floor","GuardSpawn",3216,1.3,135},
	{"Magasin_Sud","Floor","ShelfSlot_01",3137,6,-129},
	{"Magasin_Sud","Floor","ShelfSlot_02",3152,6,-129},
	{"Magasin_Sud","Floor","ShelfSlot_03",3167,6,-129},
	{"Magasin_Sud","Floor","ShelfSlot_04",3182,6,-129},
	{"Magasin_Sud","Floor","ShelfSlot_05",3197,6,-129},
	{"Magasin_Sud","Floor","ShelfSlot_06",3137,20,-129},
	{"Magasin_Sud","Floor","ShelfSlot_07",3152,20,-129},
	{"Magasin_Sud","Floor","ShelfSlot_08",3167,20,-129},
	{"Magasin_Sud","Floor","ShelfSlot_09",3182,20,-129},
	{"Magasin_Sud","Floor","ShelfSlot_10",3197,20,-129},
	{"Magasin_Sud","Floor","GuardSpawn",3216,1.3,-135},
}

local out = {}
local function note(s) table.insert(out, s) end
local function fin() local r = table.concat(out, "\n"); print(r); return r end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z3 01] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end

-- ---------------------------------------------------------------- 1. la boite de la zone 3 est-elle libre ? (lecture seule)
local X0, X1, ZM = L0, L0 + LONG, 300
local occupants = {}
for _, d in workspace:GetDescendants() do
	if d:IsA("BasePart") and not d:IsA("Terrain") then
		local p, s = d.Position, d.Size
		local r = math.max(s.X, s.Y, s.Z) / 2          -- rayon englobant : prudent, une piece tournee ne sort pas de la boite
		if p.X + r > X0 + 20 and p.X - r < X1 and math.abs(p.Z) - r < ZM and p.Y - r < 200 and p.Y + r > -30 then
			local haut = d
			while haut.Parent and haut.Parent ~= workspace do haut = haut.Parent end
			if haut.Name ~= PILOTE and haut.Name ~= "_PROTO_ZONE2_PIRATE_V6" then
				occupants[haut.Name] = (occupants[haut.Name] or 0) + 1
			end
		end
	end
end
local nocc = 0
for nom, n in occupants do
	nocc += 1
	note(("1. OCCUPE : %s (%d pieces) touche la boite de la zone 3 (x %d a %d, |z| <= %d)."):format(nom, n, X0, X1, ZM))
end
if nocc > 0 and not FORCE then
	note("[Z3 01] ARRET : ranger d'abord ces objets (zone3_00_ranger_long240.luau pour _PROTO_ZONE1_LONG240), ou mettre FORCE = true. Rien n'a ete touche.")
	return fin()
end
note(nocc == 0 and "1. boite de la zone 3 libre (hors _PROTO_ZONE2_PIRATE_V6, dont le sable va jusqu'a x 3030)." or "1. FORCE : on continue malgre les occupants ci-dessus.")

-- ---------------------------------------------------------------- 2. sauvegarde de l'ancien pilote s'il existe, puis pilote neuf
local SS = game:GetService("ServerStorage")
local mb = SS:FindFirstChild("MapBackups")
if not mb then
	mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS
end
local ancien = workspace:FindFirstChild(PILOTE)
if ancien then
	local n = 1
	while mb:FindFirstChild(("%s_zone3_gabarit_%d"):format(DATE, n)) do n += 1 end
	ancien.Name = ("%s_zone3_gabarit_%d"):format(DATE, n)
	ancien.Parent = mb
	note(("2. ancien pilote range dans MapBackups/%s (%d descendants)."):format(ancien.Name, #ancien:GetDescendants()))
end
local pilote = Instance.new("Folder")
pilote.Name = PILOTE
pilote:SetAttribute("Note", "Zone 3 Noel, gabarit gris (MAP-003 phase 1). Pilote jamais lu par le jeu. Limite zone 2 / zone 3 : x = 3010, longueur 314.")
pilote.Parent = workspace

-- ---------------------------------------------------------------- 3. construction
local dossiers = {}
local function dossier(nom)
	local d = dossiers[nom]
	if d then return d end
	if nom:sub(1, 8) == "Magasin_" then
		d = Instance.new("Model"); d.Name = "GAB_" .. nom
	else
		d = Instance.new("Folder"); d.Name = nom
	end
	d.Parent = pilote
	dossiers[nom] = d
	return d
end
local n = 0
for _, r in PARTS do
	local f, nom, cx, cy, cz, sx, sy, sz, col, mat, tr, coll, rot, forme, vert, query = table.unpack(r)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = Vector3.new(sx, sy, sz)
	local cf = CFrame.new(cx, cy, cz) * CFrame.Angles(0, math.rad(rot), 0)
	if vert then cf = cf * CFrame.Angles(0, 0, math.rad(90)) end
	p.CFrame = cf
	p.Color = Color3.fromHex(col)
	p.Material = Enum.Material[mat]
	p.Transparency = tr
	p.CanCollide = coll
	p.CanQuery = query
	p.CanTouch = false
	p.CastShadow = coll
	if forme == "Cylinder" then p.Shape = Enum.PartType.Cylinder end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = dossier(f)
	n += 1
end
for _, a in ATTS do
	local mod, parentNom, nom, x, y, z = table.unpack(a)
	local parent = dossier(mod):FindFirstChild(parentNom)
	local at = Instance.new("Attachment")
	at.Name = nom
	at.Parent = parent
	at.WorldCFrame = CFrame.new(x, y, z)
end
note(("3. %d pieces et %d Attachments poses (attendu %d pieces)%s."):format(n, #ATTS, ATTENDU, n == ATTENDU and "" or " : ECART"))

-- ---------------------------------------------------------------- 4. controles
local descendants = pilote:GetDescendants()
local scripts, highlights, tags = 0, 0, 0
for _, d in descendants do
	if d:IsA("LuaSourceContainer") then scripts += 1 end
	if d:IsA("Highlight") then highlights += 1 end
	if #game:GetService("CollectionService"):GetTags(d) > 0 then tags += 1 end
end
note(("4. pilote : %d descendants, %d script, %d Highlight, %d tag."):format(#descendants, scripts, highlights, tags))

-- rayons de la rue vers chaque vitre (yeux a 5,4 ; 9 abscisses x 5 z x 20 points de verre x 2 vitres = 1 800)
_G.Z3_GABARIT_RAYS = function()
	local tot, arretes, details = 0, 0, {}
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {}
	for _, s in { 1, -1 } do
		for dx = -100, 100, 25 do
			for _, oz in { -60, -30, 0, 30, 60 } do
				local o = Vector3.new(XC + dx, 5.4, oz)
				for _, tx in { -38, -19, 0, 19, 38 } do
					for _, ty in { 2, 10, 20, 33 } do
						local t = Vector3.new(XC + tx, ty, s * 119.85)
						local d = t - o
						local res = workspace:Raycast(o, d.Unit * (d.Magnitude - 0.05), params)
						tot += 1
						if res then
							arretes += 1
							if #details < 12 then table.insert(details, res.Instance:GetFullName()) end
						end
					end
				end
			end
		end
	end
	local msg = ("[Z3 rayons] %d rayons, %d arretes %s"):format(tot, arretes, #details > 0 and ("(premiers : " .. table.concat(details, " ; ") .. ")") or "")
	print(msg)
	return tot, arretes
end
local tot, arretes = _G.Z3_GABARIT_RAYS()
note(("5. rayons de la rue vers les deux vitres : %d lances, %d arretes."):format(tot, arretes))
note("[Z3 01] fait. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio.")
return fin()

--!nocheck
-- MAP-023 : ZONE 6 « GRECE ANTIQUE » construite EN PARTS dans Workspace/Map/Zone_6 (map-zones, 10/12). Choix du Chef de projet : comme les zones 1 a 3, aucun maillage a publier.
-- Emprise x 1938 a 2468 (530), rue dans l'axe z 0 (chaussee de 128, trottoirs jusqu'a 120, facades a 120), a la suite de la zone 6 (ZoneGate_6 deja a 1938 dans Greybox). Derniere zone : le bout de la rue est ferme
-- par un fond de scene (escalier, Parthenon sur l'acropole, mont Olympe, mur de ciel en bandes, soleil) ; mur de collision invisible a x 2371.
-- Planche : StealAShop-Art/References/Map/Zones/Zone6/themes/theme_1_grece_antique_v2.png. Facettes : WedgePart et CornerWedgePart (frontons, toits, collines, rochers), colonnes a 8 pans (jamais de cylindre ni de boule).
-- Recette v3 adaptee : 7 couches de profondeur (sol dalle, trottoir et portiques, facades, maisons, collines a temples, acropole, Olympe et ciel), fond haut de 164, magasins de 70 (et plus), >= 8 teintes,
-- >= 6 matieres, enseignes en SYMBOLES (eclair de Zeus, casque de Spartiate : aucune lettre), or du decor terne (#C39443, #A8731E).
--
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton. DRY_RUN = true par defaut : tout est construit dans un dossier temporaire du Workspace
-- (_Z6_BUILD), controle, puis DETRUIT ; rien n'est ecrit dans Map. Lire la sortie, puis DRY_RUN = false.
-- ECRITURE : sauvegarde ServerStorage/MapBackups/<date>_zone6_01_construire (copie de l'ancien Map/Zone_6 s'il existe, tags notes dans TagsSauvegarde), puis Map/Zone_6 est
-- (re)construit. REJOUABLE : une relance remplace Map/Zone_6 (a condition qu'il porte l'attribut Map023Z6). MODE = "RESTAURER" retire Map/Zone_6 et remet l'ancien s'il y en avait un.
--
-- CE QUE FAIT LE SCRIPT (MODE = "POSER") :
--   Sol et chaussee dalles ; transition depuis la zone 6 (fondu de 28 studs, x 1924 a 1952, plaques minces posees sur le sol de la zone 6 SANS le toucher, colonnes brisees) ;
--   4 grappes (A cheval de Troie + 2 amphores + colonne ; B Pegase + 3 amphores ; C Cerbere + colonne + amphore ; D armure de Spartiate + sandales d'Hermes + amphore) ;
--   portiques, maisons blanches a toit de terre cuite, 10 collines a petits temples, acropole (escalier de 12 marches, Parthenon 8 x 5 colonnes), Propylees d'or dans l'axe, mont Olympe, ciel, soleil ;
--   2 magasins STORE_Z6_Olympus (Nord, z +) et STORE_Z6_Sparte (Sud, z -) : salle exacte 112,5 x 157,5 x 23,4, Collision_Coque, 10 presentoirs (socles de marbre, trepieds), contrat complet ;
--   WitnessPaths (6 points), TruckSpawn (Zone = 6), FortuneVaultSpawn au milieu de la chaussee, NightPatrol Zone = 6 (crees seulement s'il en manque : ceux de Greybox comptent).
-- NE TOUCHE A RIEN HORS DE Map/Zone_6 (et de MapBackups). Aucun Script, aucun Highlight, 4 lumieres au plus, jamais Lighting.
local MODE = "POSER"            -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DATE = "2026-12-10"
local STEP = "zone6_01"
local NOM_SAUVEGARDE = "zone6_01_construire"
local DEV_PLACE_ID = 131580149465482
local ZONE = 6
local X0, X1, XC = 1938, 2468, 2203
local XT = 1924                      -- debut du fondu sur la zone 4
local ZW = 120.375                   -- plan de la vitre
local PLAN = -0.375                  -- plan de facade (depuis la vitre)
local MAX_LUM = 4
local TMP = "_Z6_BUILD"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f(n) return n and ("%.2f"):format(n) or "-" end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z6 01] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
if MODE ~= "POSER" and MODE ~= "RESTAURER" then note("ARRET : MODE doit valoir POSER ou RESTAURER."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[Z6 01] ARRET : Play en cours, le script ne tourne qu'en Edit."); return fin() end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
local map = workspace:FindFirstChild("Map")
if not map then note("[Z6 01] ARRET : Workspace/Map est absent."); return fin() end
note(("[Z6 01] zone 6 Grece antique : %s, %s"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit dans Map)" or "ECRITURE"))

local function backupsFolder()
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
	return mb
end
local function sansTags(root)
	local n = 0
	for _, d in root:GetDescendants() do
		local t = Tags:GetTags(d)
		if #t > 0 then d:SetAttribute("TagsSauvegarde", table.concat(t, ",")); for _, x in t do Tags:RemoveTag(d, x) end; n += 1 end
	end
	return n
end
local function remetTags(root)
	for _, d in root:GetDescendants() do
		local t = d:GetAttribute("TagsSauvegarde")
		if t then for x in string.gmatch(t, "[^,]+") do Tags:AddTag(d, x) end; d:SetAttribute("TagsSauvegarde", nil) end
	end
end

-- RESTAURER --------------------------------------------------------------------------------------------------------------------------------------------------------
if MODE == "RESTAURER" then
	local mb = SS:FindFirstChild("MapBackups")
	local bk, bt = nil, -1
	if mb then
		for _, b in mb:GetChildren() do
			if b:GetAttribute("Etape") == STEP and not b:GetAttribute("Restaure") and (b:GetAttribute("Horodatage") or 0) > bt then bk, bt = b, b:GetAttribute("Horodatage") or 0 end
		end
	end
	if not bk then note("ARRET : aucune sauvegarde zone6_01 non restauree dans ServerStorage/MapBackups."); return fin() end
	local vivant = map:FindFirstChild("Zone_6")
	if vivant and not vivant:GetAttribute("Map023Z6") then note("ARRET : Map/Zone_6 existe sans l'attribut Map023Z6 : pas a nous, rien touche."); return fin() end
	local avant = bk:FindFirstChild("Zone_6_avant")
	note(("sauvegarde choisie : MapBackups/%s ; ancien Zone_6 a remettre : %s ; Zone_6 actuel : %s."):format(bk.Name, avant and "oui" or "non (la zone n'existait pas)", vivant and "present (sera retire)" or "absent"))
	if DRY_RUN then note("[Z6 01] DRY_RUN termine : la restauration retirerait Map/Zone_6" .. (avant and " et remettrait l'ancien." or ".")); return fin() end
	CS:SetWaypoint("zone6_01 restaurer debut")
	if vivant then vivant:Destroy() end
	if avant then local c = avant:Clone(); c.Name = "Zone_6"; remetTags(c); c.Parent = map end
	bk:SetAttribute("Restaure", true)
	CS:SetWaypoint("zone6_01 restaurer fin")
	note("[Z6 01] RESTAURATION terminee (la sauvegarde reste, marquee Restaure).")
	return fin()
end

local ancienZ5 = map:FindFirstChild("Zone_6")
if ancienZ5 and not ancienZ5:GetAttribute("Map023Z6") then
	note("ARRET : Map/Zone_6 existe deja et ne vient pas de ce script (pas d'attribut Map023Z6). Rien n'est touche.")
	return fin()
end
if workspace:FindFirstChild(TMP) then workspace[TMP]:Destroy() end

-- ===================================================================================================================================================================
-- OUTILS
-- ===================================================================================================================================================================
local rng = Random.new(5050)
local function R(a, b) return rng:NextNumber(a, b) end
local function rad(d) return math.rad(d) end
local C = {
	marbre = "#E8DCC6", marbre2 = "#D9CBB0", sable = "#CDBFA6", dalle = "#D4C6AB", dalle2 = "#C6B898", herbe = "#A39A6B", dore = "#C39443", dore2 = "#A8731E", pierre = "#B5A58A", pierre2 = "#9C8E6A",
	terre = "#C8663A", terre2 = "#9E4A2B", egee = "#2E86C1", egee2 = "#1F5F8B", noir = "#2A2320", olive = "#7A8B4A", olive2 = "#5C6B35", nuage = "#FFF1E0", neige = "#F0EBE0", rouge = "#A3262A",
	bronze = "#8A6A3A", lav = "#8E86A8",
}
local REG = {}                    -- toutes les pieces : { p, cat }
local CAT = "Divers"
local root = Instance.new("Folder")
root.Name = TMP
root:SetAttribute("Map023Z6", true)
root.Parent = workspace

local function fold(name, parent)
	local d = Instance.new("Folder"); d.Name = name; d.Parent = parent or root; return d
end
local function mk(parent, name, shape, cf, size, col, mat, o)
	o = o or {}
	local p
	if shape == "Wedge" then p = Instance.new("WedgePart") elseif shape == "CornerWedge" then p = Instance.new("CornerWedgePart") else p = Instance.new("Part"); p.Shape = Enum.PartType[shape or "Block"] end
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = Color3.fromHex(col)
	p.Material = Enum.Material[mat or "SmoothPlastic"]
	p.CanCollide = o.col == true
	p.CanTouch = false
	p.CanQuery = o.q ~= false
	p.CastShadow = o.sh == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if o.tr then p.Transparency = o.tr end
	p.Parent = parent
	REG[#REG + 1] = { p = p, cat = o.cat or CAT, ov = o.ov }
	return p
end
local function WB(parent, name, x0, x1, y0, y1, z0, z1, col, mat, o)
	return mk(parent, name, "Block", CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), Vector3.new(x1 - x0, y1 - y0, z1 - z0), col, mat, o)
end
local function WCylV(parent, name, x, y, z, dia, h, col, mat, o)      -- axe vertical, y = centre
	return mk(parent, name, "Cylinder", CFrame.new(x, y, z) * CFrame.Angles(0, 0, rad(90)), Vector3.new(h, dia, dia), col, mat, o)
end
local function WCylZ(parent, name, x, y, z, dia, len, col, mat, o)     -- axe le long de z
	return mk(parent, name, "Cylinder", CFrame.new(x, y, z) * CFrame.Angles(0, rad(90), 0), Vector3.new(len, dia, dia), col, mat, o)
end
local function WCylX(parent, name, x, y, z, dia, len, col, mat, o)     -- axe le long de x
	return mk(parent, name, "Cylinder", CFrame.new(x, y, z), Vector3.new(len, dia, dia), col, mat, o)
end
local function WBall(parent, name, x, y, z, sx, sy, sz, col, mat, o)
	return mk(parent, name, "Ball", CFrame.new(x, y, z), Vector3.new(sx, sy or sx, sz or sx), col, mat, o)
end
local function WR(parent, name, shape, x, y, z, sx, sy, sz, rx, ry, rz, col, mat, o)
	return mk(parent, name, shape, CFrame.new(x, y, z) * CFrame.Angles(rad(rx), rad(ry), rad(rz)), Vector3.new(sx, sy, sz), col, mat, o)
end
local function lerpC(a, b, t)
	local A, B = Color3.fromHex(a), Color3.fromHex(b)
	return A:Lerp(B, t)
end
local function hexOf(c3) return "#" .. c3:ToHex() end

-- repere d'un magasin : u = x - XC (la porte est a +49 des DEUX cotes, le Sud est le Nord miroite en z), d = profondeur depuis le plan de la vitre (z = sg * (ZW + d))
local function LP(st, u, y, d) return Vector3.new(XC + u, y, st.sg * (ZW + d)) end
local function SB(st, parent, name, u0, u1, y0, y1, d0, d1, col, mat, o)
	local sg = st.sg
	local za, zb = ZW + d0, ZW + d1
	if sg < 0 then za, zb = -zb, -za end
	return WB(parent, name, XC + u0, XC + u1, y0, y1, za, zb, col, mat, o)
end
local function SCylV(st, parent, name, u, y, d, dia, h, col, mat, o) local p = LP(st, u, y, d); return WCylV(parent, name, p.X, p.Y, p.Z, dia, h, col, mat, o) end
local function SCylD(st, parent, name, u, y, d, dia, len, col, mat, o) local p = LP(st, u, y, d); return WCylZ(parent, name, p.X, p.Y, p.Z, dia, len, col, mat, o) end
local function SBall(st, parent, name, u, y, d, sx, sy, sz, col, mat, o) local p = LP(st, u, y, d); return WBall(parent, name, p.X, p.Y, p.Z, sx, sy, sz, col, mat, o) end
local function SR(st, parent, name, shape, u, y, d, su, sy, sd, rx, ry, rz, col, mat, o)
	local sg = st.sg
	local cf = CFrame.new(LP(st, u, y, d)) * CFrame.Angles(rad(rx * sg), rad(ry * sg), rad(rz))
	if shape == "Wedge" and sg < 0 then cf = cf * CFrame.Angles(0, math.pi, 0) end
	return mk(parent, name, shape, cf, Vector3.new(su, sy, sd), col, mat, o)
end

-- ===================================================================================================================================================================
-- FORMES A FACETTES : calibrage des WedgePart et CornerWedgePart (par rayons sur de vraies pieces), colonnes a pans, troncs de pyramide, disques a facettes
-- ===================================================================================================================================================================
local TALL, APEX = 1, { 1, 1 }
do
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include
	local w = Instance.new("WedgePart"); w.Anchored = true; w.Size = Vector3.new(4, 4, 4); w.CFrame = CFrame.new(0, 3000, 0); w.Parent = root
	local c = Instance.new("CornerWedgePart"); c.Anchored = true; c.Size = Vector3.new(4, 4, 4); c.CFrame = CFrame.new(0, 3100, 0); c.Parent = root
	rp.FilterDescendantsInstances = { w, c }
	local r = workspace:Raycast(Vector3.new(0, 3010, 1.5), Vector3.new(0, -20, 0), rp)
	if r then TALL = (r.Position.Y > 3000) and 1 or -1 else note("  ! calibrage WedgePart : aucun rayon (convention +Z gardee)") end
	local best, bx, bz = -1, 1, 1
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local q = workspace:Raycast(Vector3.new(sx * 1.5, 3110, sz * 1.5), Vector3.new(0, -20, 0), rp)
			if q and q.Position.Y > best then best, bx, bz = q.Position.Y, sx, sz end
		end
	end
	if best < 0 then note("  ! calibrage CornerWedgePart : aucun rayon (coin +1,+1 garde)") end
	APEX = { bx, bz }
	w:Destroy(); c:Destroy()
	note(("calibrage des formes : face haute du Wedge vers %sZ ; sommet du CornerWedge au coin (%d, %d)."):format(TALL == 1 and "+" or "-", bx, bz))
end
-- face haute du coin vers yaw (0 = +Z, 90 = +X, 180 = -Z, 270 = -X) ; taille = (epaisseur, hauteur, course)
local function WG(parent, name, x, y, z, sx, sy, sz, yaw, col, mat, o)
	return mk(parent, name, "Wedge", CFrame.new(x, y, z) * CFrame.Angles(0, rad(yaw + (TALL == 1 and 0 or 180)), 0), Vector3.new(sx, sy, sz), col, mat, o)
end
-- coin : etendues monde ex (x) et ez (z), sommet au coin (cx, cz) = (+-1, +-1)
local function CWG(parent, name, x, y, z, ex, h, ez, cx, cz, col, mat, o)
	local k = 0
	for kk = 0, 3 do
		local ax, az = APEX[1], APEX[2]
		local rx, rz
		if kk == 0 then rx, rz = ax, az elseif kk == 1 then rx, rz = az, -ax elseif kk == 2 then rx, rz = -ax, -az else rx, rz = -az, ax end
		if rx == cx and rz == cz then k = kk; break end
	end
	local sz = (k % 2 == 1) and Vector3.new(ez, h, ex) or Vector3.new(ex, h, ez)
	return mk(parent, name, "CornerWedge", CFrame.new(x, y, z) * CFrame.Angles(0, rad(k * 90), 0), sz, col, mat, o)
end
local function LB(parent, nm, cf0, lx, ly, lz, sx, sy, sz, col, mat, o)
	return mk(parent, nm, "Block", cf0 * CFrame.new(lx, ly, lz), Vector3.new(sx, sy, sz), col, mat, o)
end
local function LW(parent, nm, cf0, lx, ly, lz, sx, sy, sz, yaw, col, mat, o)
	return mk(parent, nm, "Wedge", cf0 * CFrame.new(lx, ly, lz) * CFrame.Angles(0, rad(yaw + (TALL == 1 and 0 or 180)), 0), Vector3.new(sx, sy, sz), col, mat, o)
end
-- disque a facettes : 3 carres tournes de 0, 30 et 60 degres dans le plan x-y du repere cf (epaisseur le long de z local)
local function disc(parent, nm, cf, dia, th, col, mat, o)
	for i = 0, 2 do
		mk(parent, nm .. "_" .. i, "Block", cf * CFrame.new(0, 0, i * 0.04) * CFrame.Angles(0, 0, rad(i * 30)), Vector3.new(dia * 0.78, dia * 0.78, th), col, mat, o)
	end
end
-- barre entre deux points du plan x-y (a la cote z)
local function bar(parent, nm, x1, y1, x2, y2, z, th, dep, col, mat, o)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	return mk(parent, nm, "Block", CFrame.new((x1 + x2) / 2, (y1 + y2) / 2, z) * CFrame.Angles(0, 0, math.atan2(dy, dx)), Vector3.new(len, th, dep), col, mat, o)
end
-- eclair a facettes : 3 barres et 4 jonctions, centre (x, y), hauteur H
local function bolt(parent, nm, x, y, z, H, dep, col, mat, o)
	local P = { { 0.12, 0.5 }, { -0.17, 0.02 }, { 0.12, 0.02 }, { -0.13, -0.5 } }
	local th = H * 0.15
	for i = 1, 3 do
		bar(parent, nm .. "_B" .. i, x + P[i][1] * H, y + P[i][2] * H, x + P[i + 1][1] * H, y + P[i + 1][2] * H, z, th, dep, col, mat, o)
	end
	for i = 1, 4 do
		mk(parent, nm .. "_J" .. i, "Block", CFrame.new(x + P[i][1] * H, y + P[i][2] * H, z) * CFrame.Angles(0, 0, rad(45)), Vector3.new(th * 0.95, th * 0.95, dep * 0.99), col, mat, o)
	end
end
-- colonne a pans : base, fut = bloc + bloc tourne de 45 (8 pans), echine tournee, abaque
local function pillar(parent, nm, cf0, lx, y0, lz, h, d, col, col2, mat, o)
	local ya, yb = y0 + 0.9, y0 + h - 2.1
	mk(parent, nm .. "_B", "Block", cf0 * CFrame.new(lx, y0 + 0.45, lz), Vector3.new(d * 1.4, 0.9, d * 1.4), col2, mat, o)
	mk(parent, nm .. "_F1", "Block", cf0 * CFrame.new(lx, (ya + yb) / 2, lz), Vector3.new(d, yb - ya, d), col, mat, o)
	mk(parent, nm .. "_F2", "Block", cf0 * CFrame.new(lx, (ya + yb) / 2, lz) * CFrame.Angles(0, rad(45), 0), Vector3.new(d * 0.86, yb - ya - 0.3, d * 0.86), col, mat, o)
	mk(parent, nm .. "_E", "Block", cf0 * CFrame.new(lx, yb + 0.55, lz) * CFrame.Angles(0, rad(45), 0), Vector3.new(d * 1.1, 1.1, d * 1.1), col, mat, o)
	mk(parent, nm .. "_A", "Block", cf0 * CFrame.new(lx, yb + 1.6, lz), Vector3.new(d * 1.6, 1.0, d * 1.6), col2, mat, o)
end
-- amphore a facettes : pied, ventre (2 blocs, un tourne de 45), bande, col, levre, 2 anses
local function amphora(parent, nm, cf0, s, col, band)
	local function B(n, lx, ly, lz, sx, sy, sz, ry, c, m)
		return mk(parent, nm .. "_" .. n, "Block", cf0 * CFrame.new(lx * s, ly * s, lz * s) * CFrame.Angles(0, rad(ry), 0), Vector3.new(sx * s, sy * s, sz * s), c, m or "Slate", {})
	end
	B("Pied", 0, 0.4, 0, 1.6, 0.8, 1.6, 0, band)
	B("VentreA", 0, 2.6, 0, 3.0, 3.6, 3.0, 0, col)
	B("VentreB", 0, 2.6, 0, 2.6, 3.4, 2.6, 45, col)
	B("Bande", 0, 3.1, 0, 3.08, 0.5, 3.08, 0, band)
	B("Col", 0, 5.3, 0, 1.4, 1.8, 1.4, 0, col)
	B("Levre", 0, 6.4, 0, 2.2, 0.4, 2.2, 0, band)
	B("AnseG", -0.95, 5.2, 0, 0.35, 1.7, 0.5, 0, col)
	B("AnseD", 0.95, 5.2, 0, 0.35, 1.7, 0.5, 0, col)
end
-- tronc de pyramide a facettes : coeur + 4 versants (WedgePart) + 4 coins (CornerWedgePart)
local function frustum(parent, nm, cx, cz, w, d, w2, d2, y0, h, col, mat, o)
	local ex, ez = (w - w2) / 2, (d - d2) / 2
	local yc = y0 + h / 2
	local cs = hexOf(lerpC(col, "#000000", 0.14))
	WB(parent, nm .. "_Coeur", cx - w2 / 2, cx + w2 / 2, y0, y0 + h, cz - d2 / 2, cz + d2 / 2, col, mat, o)
	WG(parent, nm .. "_VN", cx, yc, cz + d2 / 2 + ez / 2, w2, h, ez, 180, col, mat, o)
	WG(parent, nm .. "_VS", cx, yc, cz - d2 / 2 - ez / 2, w2, h, ez, 0, col, mat, o)
	WG(parent, nm .. "_VE", cx + w2 / 2 + ex / 2, yc, cz, d2, h, ex, 270, cs, mat, o)
	WG(parent, nm .. "_VO", cx - w2 / 2 - ex / 2, yc, cz, d2, h, ex, 90, cs, mat, o)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			CWG(parent, nm .. ("_C%d%d"):format(sx, sz), cx + sx * (w2 / 2 + ex / 2), yc, cz + sz * (d2 / 2 + ez / 2), ex, h, ez, -sx, -sz, cs, mat, o)
		end
	end
end
-- rocher : bloc penche, coin, versant
local function rock(parent, nm, x, z, s, col, mat, o)
	o = o or {}; o.ov = true
	mk(parent, nm .. "_A", "Block", CFrame.new(x, s * 0.45, z) * CFrame.Angles(rad(R(-8, 8)), rad(R(0, 90)), rad(R(-8, 8))), Vector3.new(s * 1.3, s * 0.9, s * 1.1), col, mat, o)
	CWG(parent, nm .. "_B", x + s * 0.95, s * 0.35, z + s * 0.2, s * 0.8, s * 0.7, s * 0.7, -1, -1, hexOf(lerpC(col, "#000000", 0.12)), mat, o)
	WG(parent, nm .. "_C", x - s * 0.7, s * 0.3, z - s * 0.3, s * 0.8, s * 0.6, s * 0.7, 270, col, mat, o)
end
-- temple a colonnes (repere cf0 : face avant vers -Z local, base a y 0) : marches, colonnes a pans, cella, entablement, toit a deux pans
local function templeG(parent, nm, cf0, nF, esp, nS, colH, col, col2, colT)
	local W, D = (nF - 1) * esp, (nS - 1) * esp
	local d, pad = esp * 0.46, esp * 0.8
	for i = 0, 2 do
		LB(parent, nm .. "_Marche" .. i, cf0, 0, 0.4 + i * 0.8, 0, W + 2 * pad + (2 - i) * 2.4, 0.8, D + 2 * pad + (2 - i) * 2.4, i % 2 == 0 and col2 or col, "Marble", { ov = true })
	end
	local y0 = 2.4
	for i = 0, nF - 1 do
		local x = -W / 2 + i * esp
		pillar(parent, nm .. "_CF" .. i, cf0, x, y0, -D / 2, colH, d, col, col2, "Marble")
		pillar(parent, nm .. "_CB" .. i, cf0, x, y0, D / 2, colH, d, col, col2, "Marble")
	end
	for j = 1, nS - 2 do
		local z = -D / 2 + j * esp
		pillar(parent, nm .. "_CL" .. j, cf0, -W / 2, y0, z, colH, d, col, col2, "Marble")
		pillar(parent, nm .. "_CR" .. j, cf0, W / 2, y0, z, colH, d, col, col2, "Marble")
	end
	LB(parent, nm .. "_Cella", cf0, 0, y0 + colH / 2, 0, W - esp * 0.9, colH, D - esp * 0.9, col2, "Marble", { ov = true })
	local yt, e = y0 + colH, d * 1.8
	for _, sz in { -1, 1 } do
		LB(parent, nm .. "_ArchiZ" .. sz, cf0, 0, yt + 0.8, sz * D / 2, W + e, 1.6, e, col2, "Marble")
		LB(parent, nm .. "_FrisZ" .. sz, cf0, 0, yt + 2.2, sz * D / 2, W + e - 0.4, 1.2, e - 0.4, colT, "SmoothPlastic")
		LB(parent, nm .. "_CornZ" .. sz, cf0, 0, yt + 3.1, sz * D / 2, W + e + 1.2, 0.6, e + 1.2, col2, "Marble")
	end
	for _, sx in { -1, 1 } do
		LB(parent, nm .. "_ArchiX" .. sx, cf0, sx * W / 2, yt + 0.8, 0, e, 1.6, D - e, col2, "Marble")
		LB(parent, nm .. "_FrisX" .. sx, cf0, sx * W / 2, yt + 2.2, 0, e - 0.4, 1.2, D - e, colT, "SmoothPlastic")
		LB(parent, nm .. "_CornX" .. sx, cf0, sx * W / 2, yt + 3.1, 0, e + 1.2, 0.6, D - e - 1.2, col2, "Marble")
	end
	local top = yt + 3.4
	local run = W / 2 + pad * 0.9
	local rise = run * 0.3
	LW(parent, nm .. "_ToitG", cf0, -run / 2, top + rise / 2, 0, D + e + 3, rise, run, 90, colT, "Slate")
	LW(parent, nm .. "_ToitD", cf0, run / 2, top + rise / 2, 0, D + e + 3, rise, run, 270, colT, "Slate")
	return top + rise
end
-- maison blanche : mur, toit a deux pans en terre cuite (faite le long de x), porte, fenetres
local function maison(parent, nm, x, z, sg, w, dp, h, wall, roofCol)
	CAT = "Maisons"
	WB(parent, nm .. "_Mur", x - w / 2, x + w / 2, 0, h, z - dp / 2, z + dp / 2, wall, "Limestone", {})
	local rise = dp * 0.3
	WG(parent, nm .. "_ToitA", x, h + rise / 2, z - dp / 4 - 0.4, w + 1.6, rise, dp / 2 + 0.8, 0, roofCol, "Slate", {})
	WG(parent, nm .. "_ToitB", x, h + rise / 2, z + dp / 4 + 0.4, w + 1.6, rise, dp / 2 + 0.8, 180, roofCol, "Slate", {})
	local fz = z - sg * dp / 2
	local out = -sg
	WB(parent, nm .. "_Porte", x - 1.7, x + 1.7, 0, 6.4, fz + out * 0.05 - 0.2, fz + out * 0.05 + 0.2, C.egee2, "Wood", {})
	WB(parent, nm .. "_Linteau", x - 2.4, x + 2.4, 6.4, 7.2, fz + out * 0.05 - 0.3, fz + out * 0.05 + 0.3, C.pierre, "Limestone", {})
	for _, s in { -1, 1 } do
		WB(parent, nm .. "_Fen" .. s, x + s * (w * 0.32) - 1.3, x + s * (w * 0.32) + 1.3, h * 0.45, h * 0.45 + 3.2, fz + out * 0.05 - 0.15, fz + out * 0.05 + 0.15, C.noir, "SmoothPlastic", { q = false })
		WB(parent, nm .. "_Vol" .. s, x + s * (w * 0.32) - 2.2, x + s * (w * 0.32) - 1.3, h * 0.45 - 0.2, h * 0.45 + 3.4, fz + out * 0.05 - 0.3, fz + out * 0.05 + 0.3, C.egee, "Wood", {})
	end
end

-- ===================================================================================================================================================================
-- 1. SOL : dalle, chaussee dallee, bordure a liseré d'or terne, plaques de trottoir, herbe seche
-- ===================================================================================================================================================================
local solF = fold("Sol")
local function buildSol()
	CAT = "Sol"
	WB(solF, "Dalle_Sol", X0, X1, -4, 0, -430, 430, C.herbe, "Ground", { col = true, ov = true })
	WB(solF, "Chaussee", X0 + 0.05, X1 - 0.05, -0.5, 0.05, -64, 64, C.sable, "Limestone", { col = true, ov = true })
	for _, s in { -1, 1 } do
		WB(solF, "Bord_Or_" .. (s < 0 and "S" or "N"), X0 + 14, X1 - 0.5, 0.05, 0.12, s < 0 and -63.6 or 62.6, s < 0 and -62.6 or 63.6, C.dore, "Metal", { ov = true })
		WB(solF, "Trottoir_Bordure_" .. (s < 0 and "S" or "N"), X0 + 14, X1 - 0.5, 0, 0.45, s < 0 and -65.2 or 64, s < 0 and -64 or 65.2, C.marbre2, "Marble", { ov = true })
	end
	-- dalles de la chaussee : 16 x 4, deux teintes de marbre chaud (a partir de 1952, apres le fondu)
	local nx, xs = 16, X0 + 14
	local w = (X1 - xs) / nx
	for ix = 0, nx - 1 do
		for iz = 0, 3 do
			local t = (ix + iz) % 2 == 0 and C.dalle or C.dalle2
			local p = WB(solF, ("Dalle_%02d_%d"):format(ix, iz), xs + ix * w + 0.15, xs + (ix + 1) * w - 0.15, 0.06, 0.09, -64 + iz * 32 + 0.15, -64 + (iz + 1) * 32 - 0.15, t, "Limestone", { ov = true })
			local j = R(-0.025, 0.025)
			p.Color = Color3.new(math.clamp(p.Color.R + j, 0, 1), math.clamp(p.Color.G + j, 0, 1), math.clamp(p.Color.B + j, 0, 1))
		end
	end
	-- plaques de trottoir : 15 colonnes x 2 rangees x 2 trottoirs, hauteurs et teintes variees
	local n = 15
	local pw = (X1 - xs) / n
	local teintes = { C.marbre2, C.dalle, "#E1D3B8", "#CFC1A4" }
	for ix = 0, n - 1 do
		for _, s in { -1, 1 } do
			for iz = 0, 1 do
				local z0 = 65.4 + iz * 27.4
				local top = 0.18 + ({ 0, 0.03, 0.06 })[(ix + iz + (s > 0 and 1 or 0)) % 3 + 1]
				WB(solF, ("Plaque_%s_%02d_%d"):format(s < 0 and "S" or "N", ix, iz), xs + ix * pw + 0.3, xs + (ix + 1) * pw - 0.3, 0, top,
					s < 0 and -(z0 + 26.8) or z0, s < 0 and -z0 or (z0 + 26.8), teintes[(ix * 3 + iz * 2 + (s > 0 and 1 or 0)) % #teintes + 1], (iz == 0) and "Marble" or "Limestone", { col = true, ov = true })
			end
		end
	end
	-- taches d'herbe seche plus foncee (loin derriere, sol vide autour)
	for i = 1, 14 do
		local x, z = R(X0 + 30, X1 - 110), (i % 2 == 0 and 1 or -1) * R(215, 400)
		WB(solF, "Herbe_" .. i, x, x + R(30, 70), 0, 0.10 + i * 0.006, z, z + R(20, 45), (i % 3 == 0) and C.olive2 or C.olive, "Grass", { ov = true })
	end
end

-- ===================================================================================================================================================================
-- 2. TRANSITION depuis la zone 5 : fondu de 28 studs (x 1924 a 1952), plaques minces posees SUR le sol de la zone 5 (rien n'y est deplace), colonnes brisees au joint
-- ===================================================================================================================================================================
local transF = fold("Transition")
local function sol5(x, z)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ign = { root }
	for _ = 1, 4 do
		rp.FilterDescendantsInstances = ign
		local r = workspace:Raycast(Vector3.new(x, 80, z), Vector3.new(0, -160, 0), rp)
		if not r then return nil end
		local s = r.Instance.Size
		if r.Instance.Transparency < 0.9 and (math.max(s.X, s.Z) > 40) and s.Y < 30 then return r.Position.Y, r.Instance.Color end
		ign[#ign + 1] = r.Instance
	end
	return nil
end
local function buildTransition()
	CAT = "Transition"
	local nT, nSkip = 0, 0
	for ix = 0, 6 do
		for iz = 0, 14 do
			local x0 = XT + ix * 4
			local z0 = -120 + iz * 16
			local xm, zm = x0 + 2, z0 + 8
			local t = (xm - XT) / 28
			t = t * t * (3 - 2 * t)
			local target = (math.abs(zm) < 64) and C.dalle or C.marbre2
			local gy, gc
			if xm < X0 then gy, gc = sol5(xm, zm) else gy, gc = 0, Color3.fromHex(target) end
			if gy == nil then nSkip += 1; continue end
			local col = gc:Lerp(Color3.fromHex(target), t)
			local jit = R(-0.045, 0.045)
			col = Color3.new(math.clamp(col.R + jit, 0, 1), math.clamp(col.G + jit, 0, 1), math.clamp(col.B + jit, 0, 1))
			local top = gy + 0.10 + R(0, 0.06)
			local p = WB(transF, ("Fondu_%d_%02d"):format(ix, iz), x0 + 0.15, x0 + 3.85, gy + 0.02, top, z0 + 0.15, z0 + 15.85, "#808080", "Limestone", { cat = "Transition", ov = true })
			p.Color = col
			nT += 1
		end
	end
	note(("transition : %d plaques de fondu posees (%d cases sans sol de zone 5 : laissees vides), x %d a %d."):format(nT, nSkip, XT, XT + 28))
	-- eclats de marbre sur la zone 5 (x 1926 a 1937), au-dela du trottoir
	for i = 1, 8 do
		local x, z = R(XT + 2, 1936), (i % 2 == 0 and 1 or -1) * R(72, 112)
		local gy = sol5(x, z)
		if gy then
			WR(transF, "Eclat" .. i, "Block", x, gy + R(0.7, 1.4), z, R(2, 4.5), R(1.2, 2.6), R(2, 4.5), R(-20, 20), R(0, 90), R(-20, 20), (i % 3 == 0) and C.pierre or C.marbre, "Marble", { cat = "Transition" })
		end
	end
	-- colonnes brisees (3 groupes) du cote zone 6 : fut a pans coupe, troncons couches, amphore tombee
	CAT = "Sol"
	local groupes = { { 1950, 92 }, { 1964, -100 }, { 1980, 84 } }
	for gi, g in groupes do
		local h = R(7, 12)
		pillar(transF, "Brisee" .. gi, CFrame.new(), g[1], 0, g[2], h, 4.6, C.marbre, C.marbre2, "Marble")
		CWG(transF, "Brisee" .. gi .. "_Cassure", g[1], h + 0.8, g[2], 3.6, 1.8, 3.6, 1, 1, C.marbre, "Marble", { ov = true })
		for k = 1, 3 do
			WR(transF, ("Brisee%d_Tambour%d"):format(gi, k), "Block", g[1] + R(-9, 9), 1.6, g[2] + R(-7, 7), 4.6, 3.2, 4.6, R(-4, 4), R(0, 90), R(-4, 4), (k % 2 == 0) and C.marbre or C.marbre2, "Marble", { ov = true })
		end
		amphora(transF, "Brisee" .. gi .. "_Amph", CFrame.new(g[1] + 5, 1.6, g[2] - 4) * CFrame.Angles(0, rad(R(0, 90)), rad(86)), 0.9, C.terre, C.noir)
	end
end

-- ===================================================================================================================================================================
-- 3. FOND DE SCENE : mur de ciel en bandes, soleil, mont Olympe, nuages, mur de collision invisible au bout de la rue
-- ===================================================================================================================================================================
local fondF = fold("Fond")
local function cloud(parent, nm, x, y, z, s)
	for i = 1, 3 do
		WR(parent, nm .. i, "Block", x, y + (i % 2) * s * 0.18, z + (i - 2) * s * 0.7, s * 0.22, s * 0.32, s * (1.1 - i * 0.12), 0, R(-10, 10), 0, C.nuage, "SmoothPlastic", { q = false, ov = true })
	end
end
local function buildFond()
	CAT = "Fond"
	local bands = { "#F6D9B8", "#F3C7A4", "#EBB3A2", "#DDA2AE", "#C79BBE", "#A894C6", "#8890C8", "#6F8CC8" }
	for i, c in bands do
		WB(fondF, "Ciel_Bande" .. i, X1 - 1.2, X1, (i - 1) * 40, i * 40, -345, 345, c, "SmoothPlastic", { q = false, ov = true })
	end
	local sun = CFrame.new(X1 - 2.2, 188, -150) * CFrame.Angles(0, rad(90), 0)
	disc(fondF, "Soleil_Halo", sun * CFrame.new(0, 0, 0.5), 104, 0.4, "#FBE3BE", "SmoothPlastic", { q = false })
	disc(fondF, "Soleil", sun, 70, 0.4, "#FFF1C9", "SmoothPlastic", { q = false })
	for i = 0, 7 do
		local a = i * math.pi / 4 + math.pi / 8
		mk(fondF, "Soleil_Rayon" .. i, "Block", CFrame.new(X1 - 1.9, 188 + math.sin(a) * 66, -150 + math.cos(a) * 66) * CFrame.Angles(-a, 0, 0), Vector3.new(0.3, 5, 34), "#F6D9B8", "SmoothPlastic", { q = false })
	end
	-- mont Olympe : mur de montagne a facettes derriere le Parthenon, neige au sommet (les pieces restent a x <= 2467,4)
	frustum(fondF, "Olympe_Roche", 2452.4, 0, 30, 330, 10, 70, 0.3, 124, C.pierre2, "Slate", { ov = true, q = false })
	frustum(fondF, "Olympe_Neige", 2452.4, 0, 10, 70, 3, 16, 124.3, 40, C.neige, "Marble", { ov = true, q = false })
	frustum(fondF, "Olympe_Epaule_N", 2455.1, 120, 20, 110, 8, 40, 0.5, 66, "#A99B79", "Slate", { ov = true, q = false })
	frustum(fondF, "Olympe_Epaule_S", 2455.1, -120, 20, 110, 8, 40, 0.5, 58, "#A99B79", "Slate", { ov = true, q = false })
	for i, p in { { -70, 45, 30 }, { 75, 60, 34 }, { -150, 72, 30 }, { 150, 52, 26 }, { 0, 92, 36 } } do cloud(fondF, "Nuage" .. i, 2442.5, p[2], p[1], p[3]) end
	-- mur de collision invisible : on ne marche pas dans la colline
	local cw = Instance.new("Part"); cw.Name = "Collision_Fin"; cw.Anchored = true; cw.Size = Vector3.new(X1 - 2371.2, 120, 700); cw.CFrame = CFrame.new((2371.2 + X1) / 2, 60, 0)
	cw.Transparency = 1; cw.CanCollide = true; cw.CanQuery = false; cw.CanTouch = false; cw.CastShadow = false; cw.Parent = fondF
end

-- ===================================================================================================================================================================
-- 4. COLLINE DE L'ACROPOLE (escalier de 12 marches, Parthenon a 8 colonnes) ET PROPYLEES D'OR (grand repere dans l'axe de la rue)
-- ===================================================================================================================================================================
local colF = fold("Acropole")
local function buildColline()
	CAT = "Acropole"
	frustum(colF, "Colline", 2419.5, 0, 96, 260, 52, 80, 0, 38.1, C.pierre, "Limestone", { ov = true, q = false })
	frustum(colF, "Colline_Herbe", 2419.5, 0, 55.5, 84, 51.6, 79.6, 36.3, 1.85, C.herbe, "Grass", { ov = true, q = false })
	-- escalier : 12 marches de 2,15 de course et 3,17 de haut, 40 de large, du pied de la colline (x 2371,5) au plateau
	for i = 0, 11 do
		WB(colF, "Marche" .. i, 2371.5 + i * 22 / 12, 2371.5 + (i + 1) * 22 / 12 + 0.01, i * 3.175, (i + 1) * 3.175, -20, 20, (i % 2 == 0) and C.marbre or C.marbre2, "Marble", { ov = true })
	end
	-- Parthenon : 8 x 5 colonnes, face avant vers la rue (-x)
	local cf = CFrame.new(2415, 38.1, 0) * CFrame.Angles(0, rad(90), 0)
	local top = templeG(colF, "Parthenon", cf, 8, 7, 5, 26, C.marbre, C.marbre2, C.terre)
	-- fronton : tympan bleu egeen, soleil d'or terne
	disc(colF, "Parthenon_Soleil", CFrame.new(2395.9, top - 5.2, 0) * CFrame.Angles(0, rad(90), 0), 7, 0.5, C.dore, "Metal")
	-- Propylees : 4 colonnes colossales de 14, architrave d'or terne, fronton, soleil, ailes de marbre (a x 2350, dans l'axe)
	local px = 2350
	local cfp = CFrame.new(px, 0, 0) * CFrame.Angles(0, rad(90), 0)
	for _, z in { -26, 26 } do
		pillar(colF, "Propylee_C" .. z, CFrame.identity, px, 0, z, 56, 11, C.marbre, C.marbre2, "Marble", { col = true })
	end
	for _, z in { -52, -40, 40, 52 } do
		pillar(colF, "Propylee_A" .. z, CFrame.identity, px, 0, z, 34, 6, C.marbre, C.marbre2, "Marble")
	end
	WB(colF, "Propylee_Archi", px - 8, px + 8, 56, 59, -33, 33, C.dore, "Metal", {})
	WB(colF, "Propylee_Frise", px - 7, px + 7, 59, 62, -33, 33, C.egee2, "SmoothPlastic", {})
	WB(colF, "Propylee_Corniche", px - 9, px + 9, 62, 63.4, -35, 35, C.dore2, "Metal", {})
	WG(colF, "Propylee_FrontonN", px, 63.4 + 8, 17.5, 18, 16, 35, 180, C.marbre2, "Marble", {})
	WG(colF, "Propylee_FrontonS", px, 63.4 + 8, -17.5, 18, 16, 35, 0, C.marbre2, "Marble", {})
	disc(colF, "Propylee_Soleil", CFrame.new(px - 9.4, 63.4 + 7, 0) * CFrame.Angles(0, rad(90), 0), 11, 0.6, C.dore, "Metal")
	for _, z in { -1, 1 } do
		WB(colF, "Propylee_AileArchi" .. z, px - 7, px + 7, 34, 36.4, z < 0 and -66 or 33, z < 0 and -33 or 66, C.marbre2, "Marble", {})
		WB(colF, "Propylee_AileFrise" .. z, px - 6.4, px + 6.4, 36.4, 38.6, z < 0 and -66 or 33, z < 0 and -33 or 66, C.terre, "SmoothPlastic", {})
		WG(colF, "Propylee_AileToit" .. z, px, 38.6 + 3, z * 49.5, 15, 6, 33, z < 0 and 0 or 180, C.terre2, "Slate", {})
		WB(colF, "Propylee_AileMur" .. z, px + 4.9, px + 7, 0, 34, z < 0 and -66 or 33, z < 0 and -33 or 66, C.marbre2, "Marble", {})
	end
	-- 2 braseros d'or terne devant les marches (flamme en Neon, sans lumiere)
	for _, z in { -30, 30 } do
		local bx = 2366
		WB(colF, "Brasero_Pied" .. z, bx - 0.8, bx + 0.8, 0, 4, z - 0.8, z + 0.8, C.bronze, "Metal", {})
		WB(colF, "Brasero_Coupe" .. z, bx - 2.2, bx + 2.2, 4, 5.4, z - 2.2, z + 2.2, C.bronze, "Metal", {})
		WG(colF, "Brasero_Flamme" .. z, bx, 7, z, 2.4, 3.4, 2.4, 90, "#FF9A3A", "Neon", { q = false })
	end
end

-- ===================================================================================================================================================================
-- 5. SKYLINE : maisons blanches a toit de terre cuite, portiques, collines a temples (3 rangs : proche, collines de 60 a 100, Olympe de 160)
-- ===================================================================================================================================================================
local skyF = fold("Skyline")
local function WZ(parent, nm, x0, x1, y0, y1, za, zb, col, mat, o) return WB(parent, nm, x0, x1, y0, y1, math.min(za, zb), math.max(za, zb), col, mat, o) end
local function stoa(nm, x0, x1, sg)
	CAT = "Portiques"
	WZ(skyF, nm .. "_Sol", x0, x1, 0, 0.7, sg * 121.4, sg * 133.2, C.marbre2, "Marble", { ov = true })
	WZ(skyF, nm .. "_Mur", x0, x1, 0.7, 22.8, sg * 131.4, sg * 133.2, C.marbre, "Limestone", {})
	local n = math.floor((x1 - x0) / 14)
	for i = 0, n do
		pillar(skyF, nm .. "_P" .. i, CFrame.identity, x0 + 4 + i * ((x1 - x0 - 8) / n), 0.7, sg * 126, 15.5, 3.6, C.marbre, C.marbre2, "Marble")
	end
	WZ(skyF, nm .. "_Archi", x0, x1, 16.2, 18, sg * 123.6, sg * 128.4, C.marbre2, "Marble", {})
	WZ(skyF, nm .. "_Frise", x0 + 0.3, x1 - 0.3, 18, 19.4, sg * 123.9, sg * 128.1, C.egee2, "SmoothPlastic", {})
	WG(skyF, nm .. "_Toit", (x0 + x1) / 2, 19.4 + 1.6, sg * 127.7, x1 - x0 + 1.2, 3.2, 9.4, sg > 0 and 0 or 180, C.terre, "Slate", {})
end
local function buildSkyline()
	-- rang proche : portiques le long des facades libres, puis maisons en deux rangees
	stoa("PortiqueO_N", 1952, 2090, 1); stoa("PortiqueO_S", 1952, 2090, -1)
	stoa("PortiqueE_N", 2312, 2352, 1); stoa("PortiqueE_S", 2312, 2352, -1)
	local blancs = { C.marbre, "#EDE3D0", "#E3D6BC", "#F1E9D8" }
	local toits = { C.terre, C.terre2, "#B5582F" }
	local k = 0
	for _, sg in { -1, 1 } do
		for i, x in { 1966, 2002, 2038, 2074 } do
			k += 1
			maison(skyF, "Maison_A" .. k, x, sg * (145 + 12), sg, 28 + (i % 2) * 4, 24, 14 + (i * 3) % 7, blancs[i], toits[(i + k) % 3 + 1])
		end
		for i, x in { 2322, 2352 } do
			k += 1
			maison(skyF, "Maison_B" .. k, x, sg * (145 + 12), sg, 26, 24, 15 + i * 4, blancs[i + 1], toits[(i + k) % 3 + 1])
		end
		for i, x in { 1988, 2030, 2072, 2330, 2366 } do
			k += 1
			maison(skyF, "Maison_C" .. k, x, sg * (181 + 11), sg, 30, 22, 22 + (i * 5) % 9, blancs[(i % 4) + 1], toits[(i + k) % 3 + 1])
		end
	end
	-- rang des collines : 5 par cote, a z +-255, 2 ou 3 portent un petit temple tourne vers la rue
	CAT = "Collines"
	local hs = { { 2010, 62 }, { 2108, 90 }, { 2206, 70 }, { 2304, 100 }, { 2402, 80 } }
	for _, sg in { -1, 1 } do
		for i, hh in hs do
			local x, z = hh[1] + sg * 12, sg * 255
			local nmH = ("Colline%s%d"):format(sg > 0 and "N" or "S", i)
			frustum(skyF, nmH, x, z, 100, 110, 44, 46, 0, hh[2], (i % 2 == 0) and C.pierre or C.pierre2, "Slate", { ov = true, q = false })
			frustum(skyF, nmH .. "_Herbe", x, z, 44.4, 46.4, 34, 34, hh[2] - 0.2, 10.2, (i % 2 == 0) and C.herbe or C.olive, "Grass", { ov = true, q = false })
			if (sg > 0 and (i == 2 or i == 4)) or (sg < 0 and (i == 1 or i == 3 or i == 5)) then
				local cf0 = CFrame.new(x, hh[2] + 10, z) * CFrame.Angles(0, sg > 0 and 0 or math.pi, 0)
				templeG(skyF, nmH .. "_Temple", cf0, 4, 5.6, 3, 8.5, C.marbre, C.marbre2, C.egee2)
			end
		end
	end
	-- rochers a facettes au pied des collines, sol vide entre eux
	for i = 1, 8 do
		rock(skyF, "Roche" .. i, 1960 + i * 58 + R(-10, 10), (i % 2 == 0 and 1 or -1) * R(198, 212), R(5, 8), (i % 2 == 0) and C.pierre or C.pierre2, "Slate")
	end
end

-- ===================================================================================================================================================================
-- 6. GRAPPES : A cheval de Troie + 2 amphores + colonne ; B Pegase + 3 amphores ; C Cerbere + colonne + amphore ; D armure de Spartiate + sandales d'Hermes + amphore
-- ===================================================================================================================================================================
local function socle(g, nm, cf, w, d, h, col)
	LB(g, nm .. "_S1", cf, 0, 0.5, 0, w + 3, 1, d + 3, C.marbre2, "Marble", { ov = true })
	LB(g, nm .. "_S2", cf, 0, 1 + (h - 1) / 2, 0, w, h - 1, d, col or C.marbre, "Marble", { ov = true })
end
local function grappeA()
	CAT = "Grappes"
	local g = fold("Grappe_A_ChevalDeTroie")
	local cf = CFrame.new(1998, 0, -96) * CFrame.Angles(0, rad(-18), 0)
	local W1, W2 = "#A9743C", "#7A5230"
	LB(g, "Plinthe", cf, 0, 1.2, 0, 26, 2.4, 12, C.marbre2, "Marble", { ov = true })
	for _, sx in { -8, 8 } do
		for _, sz in { -1, 1 } do
			mk(g, ("Roue%d_%d"):format(sx, sz), "Block", cf * CFrame.new(sx, 3.0, sz * 6.7), Vector3.new(4.7, 4.7, 1.0), W2, "Wood", { ov = true })
			mk(g, ("Roue%d_%dB"):format(sx, sz), "Block", cf * CFrame.new(sx, 3.0, sz * 6.7) * CFrame.Angles(0, 0, rad(30)), Vector3.new(4.7, 4.7, 1.04), W2, "Wood", { ov = true })
			mk(g, ("Roue%d_%dC"):format(sx, sz), "Block", cf * CFrame.new(sx, 3.0, sz * 6.7) * CFrame.Angles(0, 0, rad(60)), Vector3.new(4.7, 4.7, 1.08), W2, "Wood", { ov = true })
		end
	end
	for _, sx in { -8, 8 } do
		for _, sz in { -2.4, 2.4 } do LB(g, ("Jambe%s_%s"):format(sx, sz), cf, sx, 8.4, sz, 2.6, 12, 2.2, W1, "Wood", {}) end
	end
	LB(g, "Corps", cf, 0, 18.9, 0, 21, 9, 8.4, W1, "Wood", {})
	for i = 1, 4 do LB(g, "Planche" .. i, cf, -8 + i * 4, 18.9, 4.25, 0.5, 8.6, 0.3, W2, "Wood", {}) end
	LB(g, "Trappe", cf, -2, 18.4, -4.3, 5, 5, 0.3, C.noir, "SmoothPlastic", {})
	mk(g, "Cou", "Block", cf * CFrame.new(11.2, 26.5, 0) * CFrame.Angles(0, 0, rad(-28)), Vector3.new(5, 13, 5), W1, "Wood", {})
	mk(g, "Tete", "Block", cf * CFrame.new(17.5, 32.4, 0) * CFrame.Angles(0, 0, rad(-15)), Vector3.new(9, 5, 4.6), W1, "Wood", {})
	LW(g, "Museau", cf, 22.6, 31.5, 0, 4.4, 3.6, 3.6, 270, W2, "Wood", {})
	for _, sz in { -1.3, 1.3 } do LW(g, "Oreille" .. sz, cf, 15.2, 35.6, sz, 0.8, 2.6, 1.6, 90, W2, "Wood", {}) end
	for i = 0, 4 do
		mk(g, "Crin" .. i, "Block", cf * CFrame.new(9.4 + i * 1.1, 22 + i * 2.9, 0) * CFrame.Angles(0, 0, rad(-28)), Vector3.new(1.0, 3, 0.9), C.terre2, "Wood", {})
	end
	LW(g, "Queue", cf, -11.8, 19.5, 0, 1.6, 6, 3, 90, C.terre2, "Wood", {})
	amphora(g, "Amph1", CFrame.new(2010, 0, -86) * CFrame.Angles(0, rad(20), 0), 1.4, C.terre, C.noir)
	amphora(g, "Amph2", CFrame.new(2012.5, 1.2, -104) * CFrame.Angles(0, rad(70), rad(88)), 1.3, C.noir, C.terre)
	pillar(g, "ColonneBrisee", CFrame.identity, 1982, 0, -106, 13, 4.4, C.marbre, C.marbre2, "Marble")
	CWG(g, "ColonneBrisee_Cassure", 1982, 13.8, -106, 3.4, 1.8, 3.4, 1, 1, C.marbre, "Marble", { ov = true })
end
local function grappeB()
	CAT = "Grappes"
	local g = fold("Grappe_B_Pegase")
	local cf = CFrame.new(2050, 0, 96) * CFrame.Angles(0, rad(165), 0)
	local M, M2 = "#EFE6D2", "#D9CBB0"
	socle(g, "Socle", cf, 22, 9, 4, C.marbre)
	for _, sx in { 5.5, -6 } do
		for _, sz in { -1.9, 1.9 } do LB(g, ("Patte%s_%s"):format(sx, sz), cf, sx, 8.5, sz, 1.8, 9, 1.8, M, "Marble", {}) end
	end
	LB(g, "Corps", cf, 0, 16.5, 0, 16, 7, 5.2, M, "Marble", {})
	LW(g, "Poitrail", cf, 9.6, 16.5, 0, 5.2, 7, 3.6, 270, M, "Marble", {})
	mk(g, "Cou", "Block", cf * CFrame.new(9.8, 23.2, 0) * CFrame.Angles(0, 0, rad(-34)), Vector3.new(3.6, 9, 3.8), M, "Marble", {})
	mk(g, "Tete", "Block", cf * CFrame.new(14.4, 29.2, 0) * CFrame.Angles(0, 0, rad(-22)), Vector3.new(6.2, 3.2, 3.2), M, "Marble", {})
	LW(g, "Museau", cf, 17.9, 28.2, 0, 3, 2.6, 2.6, 270, M2, "Marble", {})
	for _, sz in { -1, 1 } do LW(g, "Oreille" .. sz, cf, 12.6, 31.4, sz, 0.7, 2.2, 1.4, 90, M, "Marble", {}) end
	for i = 0, 3 do LB(g, "Crin" .. i, cf, 7.6 + i * 1.0, 23.6 + i * 2.4, 0, 0.9, 2.8, 0.7, C.dore, "Metal", {}) end
	LW(g, "Queue", cf, -9.2, 14, 0, 2, 8, 4, 90, M2, "Marble", {})
	for _, s in { -1, 1 } do
		local sx, sy, sz = -1.0, 19.6, s * 2.8
		local ch = { 9, 8, 6.5 }
		for i = 1, 3 do
			local ang = rad(30 + (i - 1) * 24)
			local span = 7
			local c = Vector3.new(sx - (i - 1) * 0.5, sy + math.sin(ang) * span / 2, sz + s * math.cos(ang) * span / 2)
			mk(g, ("Aile%d_%d"):format(s, i), "Block", cf * CFrame.new(c) * CFrame.Angles(-s * ang, 0, 0), Vector3.new(ch[i], 0.8, span), (i % 2 == 0) and M2 or M, "Marble", {})
			sy = sy + math.sin(ang) * span; sz = sz + s * math.cos(ang) * span
		end
	end
	amphora(g, "Amph1", CFrame.new(2034, 0, 88) * CFrame.Angles(0, rad(10), 0), 1.5, C.terre, C.noir)
	amphora(g, "Amph2", CFrame.new(2066, 0, 90) * CFrame.Angles(0, rad(50), 0), 1.2, C.noir, C.terre)
	amphora(g, "Amph3", CFrame.new(2069, 0, 102) * CFrame.Angles(0, rad(30), 0), 1.0, C.terre2, C.noir)
end
local function grappeC()
	CAT = "Grappes"
	local g = fold("Grappe_C_Cerbere")
	local cf = CFrame.new(2326, 0, -96) * CFrame.Angles(0, rad(-30), 0)
	local D1, D2 = "#3A3340", "#554A5E"
	socle(g, "Socle", cf, 20, 10, 2.6, "#4A4250")
	for _, sx in { -5.5, 5.5 } do
		for _, sz in { -2.4, 2.4 } do LB(g, ("Patte%s_%s"):format(sx, sz), cf, sx, 6.4, sz, 2.4, 7, 2.4, D1, "Slate", {}) end
	end
	LB(g, "Corps", cf, 0, 12.4, 0, 15, 7, 6.4, D1, "Slate", {})
	LW(g, "Poitrail", cf, 8.8, 12.4, 0, 6.4, 7, 3.4, 270, D1, "Slate", {})
	for i, a in { -22, 0, 22 } do
		local zz = (i - 2) * 2.7
		mk(g, "Cou" .. i, "Block", cf * CFrame.new(9.2, 18.4, zz) * CFrame.Angles(0, rad(a), rad(-32)), Vector3.new(2.6, 7.5, 2.6), D2, "Slate", {})
		local hx, hz = 12.4 + math.cos(rad(a)) * 1.2, zz + math.sin(rad(a)) * 4.2
		mk(g, "Tete" .. i, "Block", cf * CFrame.new(hx, 23.6, hz) * CFrame.Angles(0, rad(a), rad(-12)), Vector3.new(5.4, 3.6, 3.6), D1, "Slate", {})
		LW(g, "Museau" .. i, cf, hx + 3.3, 22.8, hz, 3.4, 2.8, 3, 270, D2, "Slate", {})
		LW(g, "Dent" .. i, cf, hx + 3.9, 21.2, hz, 2.2, 1.0, 1.2, 270, C.neige, "Marble", {})
		for _, e in { -1, 1 } do
			LB(g, ("Oeil%d_%d"):format(i, e), cf, hx + 1.6, 24.4, hz + e * 1.5, 0.5, 0.6, 0.4, C.rouge, "Neon", { q = false })
			LW(g, ("Oreille%d_%d"):format(i, e), cf, hx - 0.8, 26.1, hz + e * 1.2, 0.6, 2.2, 1.2, 90, D2, "Slate", {})
		end
	end
	for i = 0, 3 do
		mk(g, "Queue" .. i, "Block", cf * CFrame.new(-8.6 - i * 1.4, 13.5 + i * 2.1, 0) * CFrame.Angles(0, 0, rad(40)), Vector3.new(3, 1.4, 1.4), (i == 3) and C.rouge or D2, "Slate", {})
	end
	pillar(g, "Colonne", CFrame.identity, 2306, 0, -108, 20, 4.4, C.marbre, C.marbre2, "Marble")
	amphora(g, "Amph1", CFrame.new(2340, 0, -84) * CFrame.Angles(0, rad(40), 0), 1.4, C.noir, C.terre)
end
local function grappeD()
	CAT = "Grappes"
	local g = fold("Grappe_D_Spartiate")
	local cf = CFrame.new(2330, 0, 96) * CFrame.Angles(0, rad(150), 0)
	local BR, BR2, ROU = C.dore, C.dore2, "#9E4A2B"
	socle(g, "Socle", cf, 9, 9, 3, C.marbre)
	for _, sx in { -1.6, 1.6 } do
		LB(g, "Jambiere" .. sx, cf, sx, 8.6, 0, 2.2, 9.2, 2.4, BR2, "Metal", {})
		LB(g, "Genou" .. sx, cf, sx, 13.4, 0, 2.6, 1.4, 2.8, BR, "Metal", {})
	end
	for i = 1, 5 do LB(g, "Ptery" .. i, cf, -3.2 + (i - 1) * 1.6, 15.2, -2.7, 1.5, 4.4, 0.7, ROU, "Fabric", {}) end
	LB(g, "Jupe", cf, 0, 15.4, 0, 6.6, 3.8, 4.6, ROU, "Fabric", {})
	LB(g, "Torse", cf, 0, 21.8, 0, 7.2, 9, 4.6, BR, "Metal", {})
	LW(g, "Plastron", cf, 0, 22.6, -2.9, 6.4, 6.4, 1.4, 180, BR2, "Metal", {})
	for _, s in { -1, 1 } do
		LB(g, "Epaule" .. s, cf, s * 4.4, 25, 0, 2.6, 2, 3.6, BR2, "Metal", {})
		LB(g, "Bras" .. s, cf, s * 4.8, 21, 0, 1.6, 7, 1.8, BR, "Metal", {})
	end
	LB(g, "Tete", cf, 0, 28.6, 0, 3.8, 3.6, 3.8, "#D8B890", "Slate", {})
	LB(g, "Casque", cf, 0, 30.8, 0, 4.6, 3.2, 4.6, BR, "Metal", {})
	LB(g, "Cimier", cf, 0, 33.4, 0, 1.0, 2.4, 6.2, C.rouge, "Fabric", {})
	LW(g, "CimierQueue", cf, 0, 33, 3.8, 1.0, 2, 2, 180, C.rouge, "Fabric", {})
	disc(g, "Bouclier", cf * CFrame.new(-6.8, 20.4, -0.6) * CFrame.Angles(0, rad(90), 0), 8.4, 0.9, C.rouge, "Metal")
	disc(g, "BouclierBoss", cf * CFrame.new(-7.4, 20.4, -0.6) * CFrame.Angles(0, rad(90), 0), 3.4, 0.7, BR, "Metal")
	LB(g, "Lance", cf, 6.6, 18.5, 0, 0.5, 28, 0.5, "#6B4A2A", "Wood", {})
	LW(g, "LanceFer", cf, 6.6, 33.2, 0, 0.5, 3.4, 1.2, 90, BR2, "Metal", {})
	-- sandales ailees d'Hermes, sur un petit socle
	local cs = CFrame.new(2362 - 8, 0, 100) * CFrame.Angles(0, rad(160), 0)
	socle(g, "SocleSandales", cs, 8, 5, 1.8, C.marbre)
	for _, z in { -1.3, 1.3 } do
		LB(g, "Semelle" .. z, cs, 0, 2.2, z, 5.6, 0.7, 2, C.terre2, "Fabric", {})
		LB(g, "Bride" .. z, cs, 0.4, 3.0, z, 1.0, 1.0, 2.2, C.dore, "Metal", {})
		LW(g, "AileA" .. z, cs, -1.6, 4.4, z + (z < 0 and -1.4 or 1.4), 0.6, 3.4, 2.6, 270, C.marbre, "Marble", {})
		LW(g, "AileB" .. z, cs, -2.6, 3.7, z + (z < 0 and -1.8 or 1.8), 0.6, 2.4, 2.2, 270, C.marbre2, "Marble", {})
	end
	amphora(g, "Amph1", CFrame.new(2344, 0, 108) * CFrame.Angles(0, rad(-20), 0), 1.4, C.terre, C.noir)
end

-- ===================================================================================================================================================================
-- 6. MAGASINS : contrat commun (core), puis facade et toit propres a chaque theme
-- ===================================================================================================================================================================
local STORES = {
	{ key = "Olympus", name = "STORE_Z6_Olympus", sg = 1, W = 100, HC = 46, lum = "#FFE6B0", pal = { m1 = C.marbre, m2 = C.marbre2, dk = C.pierre, ac = C.dore, ac2 = C.dore2, mat1 = "Marble", door = "#245F8F",
		slat = C.terre, wall = "#D9CBB0", floor = "#CFC3AE", line = C.egee, top = C.marbre2 } },
	{ key = "Sparte", name = "STORE_Z6_Sparte", sg = -1, W = 94, HC = 56, lum = "#FFD9A0", pal = { m1 = "#D8C6A2", m2 = C.pierre, dk = "#8E7C62", ac = C.dore, ac2 = C.rouge, mat1 = "Sandstone", door = "#8E2A25",
		slat = C.terre2, wall = "#CDB48C", floor = "#B8A98C", line = C.rouge, top = C.pierre } },
}
local PEDESTALS = {}          -- empreintes (u0,u1,d0,d1) par magasin, pour le controle des allees

-- presentoir : le dessus est EXACTEMENT a la hauteur T du ShelfSlot ; rien au-dessus de T
local function pedestal(st, i, s, T)
	local pal, int = st.pal, st.int
	if st.key == "Olympus" then
		SB(st, int, "Presentoir_Base" .. i, s.u - 2.9, s.u + 2.9, 0.45, 1.25, s.d - 2.1, s.d + 2.1, pal.m2, "Marble", {})
		SB(st, int, "Presentoir_Fut" .. i, s.u - 2.1, s.u + 2.1, 1.25, T - 0.9, s.d - 1.5, s.d + 1.5, pal.m1, "Marble", {})
		SB(st, int, "Presentoir_Or" .. i, s.u - 2.7, s.u + 2.7, T - 0.9, T - 0.5, s.d - 1.9, s.d + 1.9, C.dore2, "Metal", {})
		SB(st, int, "Presentoir_Plateau" .. i, s.u - 3.5, s.u + 3.5, T - 0.5, T, s.d - 2.4, s.d + 2.4, pal.m1, "Marble", {})
	else
		local legs = { { -2.6, -1.6 }, { 2.6, -1.6 }, { 0, 1.9 } }
		for k, l in legs do
			local a = LP(st, s.u + l[1], 0.45, s.d + l[2])
			local b = LP(st, s.u + l[1] * 0.55, T - 0.4, s.d + l[2] * 0.55)
			mk(int, ("Presentoir_Pied%d_%d"):format(i, k), "Block", CFrame.lookAt((a + b) / 2, b), Vector3.new(0.55, 0.55, (b - a).Magnitude), C.bronze, "Metal", {})
		end
		SB(st, int, "Presentoir_Anneau" .. i, s.u - 1.7, s.u + 1.7, T - 1.4, T - 1.1, s.d - 1.2, s.d + 1.2, C.dore2, "Metal", {})
		SB(st, int, "Presentoir_Plateau" .. i, s.u - 3.5, s.u + 3.5, T - 0.4, T, s.d - 2.4, s.d + 2.4, C.bronze, "Metal", {})
	end
	table.insert(PEDESTALS[st.key], { s.u - 3.5, s.u + 3.5, s.d - 2.4, s.d + 2.4, T })
end
-- decor de salle : 6 amphores contre le mur du fond (loin des allees) et l'emblème du magasin sur le fond
local function decorInt(st)
	CAT = st.key .. " dedans"
	local int = st.int
	for i, u in { -46, -30, -14, 14, 30, 46 } do
		amphora(int, "Amphore" .. i, CFrame.new(LP(st, u, 0.45, 153)) * CFrame.Angles(0, rad(i * 37), 0), 1.6, (i % 2 == 0) and C.noir or C.terre, (i % 2 == 0) and C.terre or C.noir)
	end
	local zf = st.sg * (ZW + 158.3)
	if st.key == "Olympus" then
		bolt(int, "Fond_Eclair", XC, 15, zf, 15, 0.5, C.dore, "Metal", {})
	else
		disc(int, "Fond_Bouclier", CFrame.new(XC, 14, zf), 15, 0.5, C.rouge, "Metal")
		disc(int, "Fond_BouclierOr", CFrame.new(XC, 14, zf - st.sg * 0.12), 9, 0.5, C.dore2, "Metal")
		disc(int, "Fond_BouclierBoss", CFrame.new(XC, 14, zf - st.sg * 0.24), 3.4, 0.5, C.rouge, "Metal")
	end
end

local function core(st)
	local sg, pal = st.sg, st.pal
	local m = Instance.new("Model"); m.Name = st.name; m.Parent = root
	st.model = m
	local fac, roof, int, col = fold("Facade", m), fold("Roof", m), fold("Interieur", m), fold("Collision_Coque", m)
	st.fac, st.roof, st.int = fac, roof, int
	local W, HC = st.W, st.HC
	local d1, dEnd = 1.125, 158.625
	-- mur de facade autour de la vitre et de la porte (epaisseur 1,5 : d de -0,375 a 1,125)
	CAT = st.key .. " dehors"
	local function F(nm, u0, u1, y0, y1) return SB(st, fac, nm, u0, u1, y0, y1, PLAN, d1, pal.m1, pal.mat1, { sh = true }) end
	F("Mur_JambeG", -58.25, -38.485, 0, 35.037)
	F("Mur_JambeD_1", 38.485, 44.5, 0, 35.037)
	F("Mur_JambeD_2", 53.5, 58.25, 0, 35.037)
	F("Mur_Linteau_Porte", 44.5, 53.5, 14.4, 35.037)
	F("Mur_Appui", -38.485, 38.485, 0, 1.037)
	F("Mur_Haut", -58.25, 58.25, 35.037, HC)
	-- masses de flanc (hors salle) et masse de toit au-dessus du plafond
	for _, s in { -1, 1 } do
		SB(st, fac, "Masse_Flanc_" .. (s < 0 and "G" or "D") .. "_Bas", s < 0 and -W or 58.25, s < 0 and -58.25 or W, 0, 35.037, PLAN, 160.625, pal.m2, "Concrete", { sh = true, ov = true })
		SB(st, fac, "Masse_Flanc_" .. (s < 0 and "G" or "D") .. "_Haut", s < 0 and -W or 58.25, s < 0 and -58.25 or W, 35.037, HC, PLAN, 160.625, pal.m1, pal.mat1, { sh = true, ov = true })
	end
	SB(st, fac, "Masse_Toit", -58.25, 58.25, 25.85, HC, d1, 160.625, pal.top, "Concrete", { ov = true })
	-- corniche et soubassement (hors du volume devant la vitre : u > 39,9, y > 35,04)
	for _, s in { -1, 1 } do
		SB(st, fac, "Corniche_" .. (s < 0 and "G" or "D"), s < 0 and -W or 40.3, s < 0 and -40.3 or W, 35.2, 36.7, -1.7, PLAN, pal.dk, "Limestone", {})
		SB(st, fac, "Plinthe_" .. (s < 0 and "G" or "D"), s < 0 and -(W - 3.5) or 58.25, s < 0 and -58.25 or (W - 3.5), 0, 1.6, -1.3, PLAN, pal.dk, "Limestone", {})
	end
	-- cadre de vitre fin (0,3 devant le verre) : feuillure
	SB(st, fac, "Cadre_G", -40.1, -38.485, 0.9, 36.4, -0.675, PLAN, pal.ac, "Metal", {})
	SB(st, fac, "Cadre_D", 38.485, 40.1, 0.9, 36.4, -0.675, PLAN, pal.ac, "Metal", {})
	SB(st, fac, "Cadre_Haut", -38.485, 38.485, 35.037, 36.4, -0.675, PLAN, pal.ac, "Metal", {})
	SB(st, fac, "Cadre_Bas", -38.485, 38.485, 0.9, 1.03, -0.675, PLAN, pal.ac, "Metal", {})
	-- coque interieure (la salle exacte : 112,5 x 157,5 x 23,4)
	CAT = st.key .. " dedans"
	SB(st, int, "Plafond_Dalle", -56.25, 56.25, 23.85, 25.85, d1, dEnd, pal.wall, "Sandstone", {})
	for _, s in { -1, 1 } do
		SB(st, int, "Mur_Flanc_" .. (s < 0 and "G" or "D"), s < 0 and -58.25 or 56.25, s < 0 and -56.25 or 58.25, 0, 25.85, d1, 160.625, pal.wall, "Sandstone", { ov = true })
		SB(st, int, "Ligne_Flanc_" .. (s < 0 and "G" or "D"), s < 0 and -56.25 or 56.05, s < 0 and -56.05 or 56.25, 11.8, 12.3, 34, 152, pal.line, "SmoothPlastic", {})
	end
	SB(st, int, "Mur_Fond", -56.25, 56.25, 0, 25.85, dEnd, 160.625, pal.wall, "Sandstone", { ov = true })
	SB(st, int, "Ligne_Fond", -50, 50, 11.8, 12.3, dEnd - 0.2, dEnd, pal.line, "SmoothPlastic", {})
	for i = 1, 3 do SB(st, int, "Ligne_Sol" .. i, -36 + i * 18 - 0.25, -36 + i * 18 + 0.25, 0.45, 0.5, 30, 150, pal.line, "SmoothPlastic", {}) end
	-- contrat ------------------------------------------------------------------------------------------------------------------------------------------------------
	CAT = st.key .. " contrat"
	local function cp(nm, u, y, d, su, sy, sd, color, mat, o) local p = mk(m, nm, "Block", CFrame.new(LP(st, u, y, d)), Vector3.new(su, sy, sd), color, mat, o); return p end
	local win = cp("Window", 0, 18.037, 0, 76.97, 34, 0.9, "#BFE6FF", "Glass", { col = true, tr = 0.55 })
	cp("Bounds", 0, 12.15, 79.875, 112.5, 23.4, 157.5, "#808080", "SmoothPlastic", { tr = 1, q = false })
	local floor = cp("Floor", 0, -0.225, 79.875, 112.5, 1.35, 157.5, pal.floor, "Slate", { col = true })
	cp("SignPart", 0, 50, -0.825, 82.97, 12, 0.9, "#808080", "SmoothPlastic", { tr = 1, q = false })
	local door = cp("Door", 49, 7.2, -0.775, 9, 14.4, 0.8, pal.door, "Metal", { col = true })
	for _, e in { { "Porte_Cadre_G", 44.1, 44.5 }, { "Porte_Cadre_D", 53.5, 53.9 } } do
		SB(st, fac, e[1], e[2], e[3], 0, 14.4, -1.2, PLAN, pal.ac2, "Metal", {})
	end
	SB(st, fac, "Porte_Cadre_Haut", 44.1, 53.9, 14.4, 14.8, -1.2, PLAN, pal.ac2, "Metal", {})
	-- eclats de la vitre pre-fracturee : 8 x 5 = 40 pieces transparentes dans le plan du verre
	local wf = Instance.new("Model"); wf.Name = "WindowFractured"
	local k = 0
	for r = 0, 4 do
		for c = 0, 7 do
			k += 1
			local w, h = 76.97 / 8, 34 / 5
			local s = mk(wf, ("Shard_%02d"):format(k), "Block", CFrame.new(LP(st, -38.485 + (c + 0.5) * w, 1.037 + (r + 0.5) * h, 0)), Vector3.new(w - 0.05, h - 0.05, 0.9), "#BFE6FF", "Glass", { tr = 1, q = false })
		end
	end
	wf.Parent = m
	wf.WorldPivot = CFrame.new(LP(st, 0, 1.037, 0))
	-- rideau : Model visible, 10 lattes en position OUVERTE (au-dessus de la vitre : y 35,04 a 69,04), il descend de 34 pour fermer
	local sh = Instance.new("Model"); sh.Name = "Shutter"
	for i = 1, 10 do
		mk(sh, "Latte_" .. ("%02d"):format(i), "Block", CFrame.new(LP(st, 0, 35.037 + 1.7 + (i - 1) * 3.4, -0.875)), Vector3.new(76.97, 3.3, 0.3), (i % 2 == 0) and pal.slat or hexOf(lerpC(pal.slat, "#000000", 0.12)), "Metal", { q = false })
	end
	mk(sh, "Poignee", "Block", CFrame.new(LP(st, 0, 35.037 + 0.5, -1.1)), Vector3.new(8, 0.7, 0.5), pal.ac2, "Neon", { q = false })
	sh.Parent = m
	sh.WorldPivot = CFrame.new(LP(st, 0, 35.037, -0.875))
	-- reperes du code (Attachments) : emplacements, vigile, panneau
	local function att(parent, nm, u, y, d) local a = Instance.new("Attachment"); a.Name = nm; a.Parent = parent; a.WorldCFrame = CFrame.new(LP(st, u, y, d)); a.Visible = false; return a end
	local slots = {}
	local U1, U2 = { -30, -15, 0, 15, 30 }, { -22.5, -7.5, 7.5, 22.5, 37.5 }
	for i = 1, 5 do slots[i] = { u = U1[i], y = 0.45 + 2.2, d = 8.625 } end
	for i = 1, 5 do slots[5 + i] = { u = U2[i], y = 0.45 + 3.05, d = 21.625 } end
	for i, s in slots do att(floor, ("ShelfSlot_%02d"):format(i), s.u, s.y, s.d) end
	st.slots = slots
	att(floor, "GuardSpawn", 49, 1.3, 14.625)
	att(m.SignPart, "InfoPoint", 0, 61, -4.375)
	att(floor, "ReqSignPoint", -54, 3, -10.375)
	-- collisions invisibles (zone4_13) : flancs, fond, dalle de plafond, facade en pieces ; masses de flanc au-dela de la salle
	local function box(nm, u0, u1, y0, y1, d0, d1)
		local a, b = ZW + d0, ZW + d1
		if sg < 0 then a, b = -b, -a end
		local p = Instance.new("Part"); p.Name = nm; p.Anchored = true; p.Size = Vector3.new(u1 - u0, y1 - y0, b - a); p.CFrame = CFrame.new(XC + (u0 + u1) / 2, (y0 + y1) / 2, (a + b) / 2)
		p.Transparency = 1; p.CanCollide = true; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Parent = col
	end
	local E, HAUT = 2, 26
	box("Mur_Flanc_G", -58.25, -56.25, 0, HAUT, d1, dEnd + E); box("Mur_Flanc_D", 56.25, 58.25, 0, HAUT, d1, dEnd + E)
	box("Mur_Fond", -58.25, 58.25, 0, HAUT, dEnd, dEnd + E); box("Mur_Dalle_Plafond", -58.25, 58.25, 23.85, HAUT, d1, dEnd + E)
	box("Mur_Facade_G", -58.25, -38.485, 0, HAUT, PLAN, d1); box("Mur_Facade_D", 38.485, 58.25, 0, HAUT, PLAN, d1); box("Mur_Facade_Appui", -38.485, 38.485, 0, 1.037, PLAN, d1)
	box("Masse_G", -W, -58.25, 0, 30, PLAN, 160.625); box("Masse_D", 58.25, W, 0, 30, PLAN, 160.625)
	-- lumiere de salle (1 par magasin) : pas d'ombre, portee 60
	local lp = mk(int, "Lumiere_Salle", "Block", CFrame.new(LP(st, 0, 22.4, 78)), Vector3.new(1, 1, 1), "#808080", "SmoothPlastic", { tr = 1, q = false })
	local pl = Instance.new("PointLight"); pl.Color = Color3.fromHex(st.lum); pl.Range = 60; pl.Brightness = 0.9; pl.Shadows = false; pl.Parent = lp
	-- 10 presentoirs : dessus EXACTEMENT a la hauteur du ShelfSlot, allees de 5 studs
	CAT = st.key .. " dedans"
	PEDESTALS[st.key] = {}
	for i, s in slots do
		local T = s.y
		pedestal(st, i, s, T)
	end
	Tags:AddTag(m, "NPCStore")
	m:SetAttribute("Zone", ZONE)
	m:SetAttribute("Map023Z6", true)
	m.WorldPivot = CFrame.new(XC, 0, sg * (ZW + 79.875))
	return m
end

-- OLYMPUS : porche a 10 colonnes a pans, entablement, fronton a tympan bleu et eclair d'or terne, toit de terre cuite ; foudre de 46 sur le faite.
-- Colonnes a |u| >= 58 : les rayons rasants de la rue vers la vitre (origine 75 de cote, 30 devant) passent a |u| < 48 a d = -8.5 ; rien d'autre sous y 40 devant la vitre.
local function facadeOlympus(st)
	local fac, roof = st.fac, st.roof
	local W = st.W
	CAT = "Olympus dehors"
	for i, u in { -94, -85, -76, -67, -58, 58, 67, 76, 85, 94 } do
		local p = LP(st, u, 0, -5.5)
		pillar(fac, "Colonne" .. i, CFrame.identity, p.X, 0, p.Z, 40, 5, C.marbre, C.marbre2, "Marble", { sh = true })
	end
	SB(st, fac, "Architrave", -W - 1, W + 1, 40, 42.2, -9.6, -1.6, C.marbre2, "Marble", { sh = true })
	SB(st, fac, "Frise", -W - 0.6, W + 0.6, 42.2, 44.4, -9.2, -2.0, C.egee2, "SmoothPlastic", {})
	SB(st, fac, "Corniche_Porche", -W - 1.4, W + 1.4, 44.4, 45.6, -10.4, -1.0, C.marbre, "Marble", {})
	for k = 0, math.floor(2 * W / 6) - 1 do
		local u = -W + 3 + k * 6
		SB(st, fac, "Triglyphe" .. k, u - 0.9, u + 0.9, 42.6, 44.0, -9.8, -9.2, C.dore, "Metal", {})
	end
	-- toit : deux versants (WedgePart) le long de la profondeur, sommet a 70
	local rise = 24
	local zc = st.sg * (ZW + (PLAN + 160.625) / 2)
	for _, s in { -1, 1 } do
		WG(roof, "Toit_" .. (s < 0 and "G" or "D"), XC + s * W / 2, 46 + rise / 2, zc, 160.625 - PLAN, rise, W, s < 0 and 90 or 270, C.terre, "Slate", { sh = true })
		local ang = math.atan2(rise, W)
		local len = math.sqrt(W * W + rise * rise)
		mk(roof, "Rampant_" .. (s < 0 and "G" or "D"), "Block", CFrame.new(XC + s * W / 2, 46 + rise / 2 + 0.9, st.sg * (ZW - 1.6)) * CFrame.Angles(0, 0, s < 0 and ang or -ang), Vector3.new(len + 1.4, 1.4, 2.4), C.marbre, "Marble", {})
		local rt = rise * (W - 4) / W - 1.0
		WG(roof, "Tympan_" .. (s < 0 and "G" or "D"), XC + s * (W - 4) / 2, 46.6 + rt / 2, st.sg * (ZW + PLAN - 0.2), 0.4, rt, W - 4, s < 0 and 90 or 270, C.egee2, "SmoothPlastic", {})
	end
	bolt(roof, "Eclair_Enseigne", XC, 57, st.sg * (ZW - 1.1), 18, 0.6, C.dore, "Metal")
	-- foudre de Zeus de 46 sur le faite, face a la rue
	SB(st, roof, "Foudre_Socle", -6.5, 6.5, 69.0, 71.4, 77, 83, C.marbre2, "Marble", {})
	bolt(roof, "Foudre_Toit", XC, 94.4, st.sg * (ZW + 80), 46, 3.6, C.dore, "Metal")
	-- acroteres : deux pointes d'or terne aux bouts du faite avant
	for _, s in { -1, 1 } do
		WG(roof, "Acrotere_" .. (s < 0 and "G" or "D"), XC + s * (W - 2.5), 46 + 1.8, st.sg * (ZW - 1.4), 2.4, 3.6, 4.2, s < 0 and 90 or 270, C.dore, "Metal", {})
	end
end

-- SPARTE : fortin de grès, pilastres, frise rouge a triglyphes d'or terne, 4 boucliers ronds, casque de Spartiate de 48 sur le toit, bouclier d'Athena a tete de Meduse, lances.
local function facadeSparte(st)
	local fac, roof = st.fac, st.roof
	local W = st.W
	CAT = "Sparte dehors"
	for i, u in { -90, -50, 58, 90 } do
		SB(st, fac, "Pilastre_Base" .. i, u - 3.5, u + 3.5, 0, 1.4, -6, -0.2, C.pierre, "Sandstone", {})
		SB(st, fac, "Pilastre" .. i, u - 2.5, u + 2.5, 1.4, 40, -5, -0.2, st.pal.m1, "Sandstone", { sh = true })
		SB(st, fac, "Pilastre_Chapiteau" .. i, u - 3.6, u + 3.6, 40, 41.6, -6.2, -0.2, C.pierre, "Sandstone", {})
	end
	SB(st, fac, "Architrave", -W, W, 41.6, 44, -3.2, PLAN, C.pierre, "Sandstone", {})
	SB(st, fac, "Frise", -W, W, 44, 50, -2.6, PLAN, "#8E2A25", "SmoothPlastic", {})
	SB(st, fac, "Corniche", -W - 0.8, W + 0.8, 50, 51.4, -4, PLAN, C.pierre, "Sandstone", {})
	for k = 0, math.floor(2 * W / 6) - 1 do
		local u = -W + 3 + k * 6
		SB(st, fac, "Triglyphe" .. k, u - 0.9, u + 0.9, 44.6, 49.4, -3.2, -2.6, C.dore2, "Metal", {})
	end
	-- 4 boucliers ronds (grès, anneau d'or, ombilic rouge) sur les pans de mur entre les pilastres
	for i, u in { -66, -79, 67, 80 } do
		disc(fac, "Bouclier" .. i, CFrame.new(LP(st, u, 22, -0.6)), 12, 0.8, C.rouge, "Metal")
		disc(fac, "BouclierOr" .. i, CFrame.new(LP(st, u, 22, -1.05)), 8, 0.7, C.dore2, "Metal")
		disc(fac, "BouclierBoss" .. i, CFrame.new(LP(st, u, 22, -1.45)), 3.2, 0.7, C.rouge, "Metal")
	end
	-- creneaux sur l'attique
	for k = 0, math.floor((2 * W - 6) / 8) do
		local u = -W + 3 + k * 8
		SB(st, roof, "Creneau" .. k, u - 2.2, u + 2.2, 56, 58.2, PLAN, 1.4, C.pierre, "Sandstone", {})
	end
	-- casque de Spartiate (enseigne) : visiere, fentes, nasal, deux domes a facettes, cimier rouge
	local br, br2, dd = C.dore, C.dore2, 80
	SB(st, roof, "Casque_Cou", -17, 17, 56, 62, 64, 96, br2, "Metal", {})
	SB(st, roof, "Casque_Visiere", -15, 15, 62, 76, 62, 65, br, "Metal", {})
	SB(st, roof, "Casque_FenteG", -11, -3.5, 66.5, 70.5, 61.4, 62, C.noir, "SmoothPlastic", { q = false })
	SB(st, roof, "Casque_FenteD", 3.5, 11, 66.5, 70.5, 61.4, 62, C.noir, "SmoothPlastic", { q = false })
	SB(st, roof, "Casque_Nasal", -1.8, 1.8, 62, 74, 61.2, 62, br2, "Metal", {})
	local zc = st.sg * (ZW + dd)
	frustum(roof, "Casque_D1", XC, zc, 36, 36, 24, 24, 76, 12, br, "Metal", { sh = false })
	frustum(roof, "Casque_D2", XC, zc, 24, 24, 12, 16, 88, 8, br2, "Metal")
	SB(st, roof, "Casque_Cimier", -1.4, 1.4, 96, 104, 68, 92, C.rouge, "Fabric", {})
	WG(roof, "Casque_CimierAvant", XC, 100, st.sg * (ZW + 65), 2.8, 8, 6, st.sg > 0 and 0 or 180, C.rouge, "Fabric", {})
	WG(roof, "Casque_CimierArriere", XC, 100, st.sg * (ZW + 95), 2.8, 8, 6, st.sg > 0 and 180 or 0, C.rouge, "Fabric", {})
	-- bouclier d'Athena (aegide) a gauche du casque : disque de 30, anneaux, tete de Meduse a serpents de 8 barres
	local ax, ay = XC - 60, 72
	local az = st.sg * (ZW + 70)
	local sf = -st.sg
	SB(st, roof, "Athena_Appui", -62, -58, 56, 60, 69, 71, C.pierre, "Sandstone", {})
	disc(roof, "Athena_Bord", CFrame.new(ax, ay, az), 30, 0.8, C.dore2, "Metal")
	disc(roof, "Athena_Rouge", CFrame.new(ax, ay, az + sf * 0.5), 26, 0.7, C.rouge, "Metal")
	disc(roof, "Athena_Or", CFrame.new(ax, ay, az + sf * 0.9), 22, 0.6, C.dore, "Metal")
	disc(roof, "Medusa_Tete", CFrame.new(ax, ay, az + sf * 1.3), 11, 0.6, "#9BA67A", "Slate")
	for i = 0, 7 do
		local a = i * math.pi / 4 + math.pi / 8
		bar(roof, "Medusa_Serpent" .. i, ax + math.cos(a) * 5.4, ay + math.sin(a) * 5.4, ax + math.cos(a) * 9.4, ay + math.sin(a) * 9.4, az + sf * 1.3, 1.1, 0.6, C.olive2, "Slate")
	end
	for _, e in { -1, 1 } do
		mk(roof, "Medusa_Oeil" .. e, "Block", CFrame.new(ax + e * 2.1, ay + 1.2, az + sf * 1.75), Vector3.new(1.5, 1.2, 0.4), C.noir, "SmoothPlastic", { q = false })
	end
	mk(roof, "Medusa_Bouche", "Block", CFrame.new(ax, ay - 2.2, az + sf * 1.75), Vector3.new(3.6, 0.9, 0.4), C.rouge, "SmoothPlastic", { q = false })
	-- deux lances croisees a droite du casque
	for k, s in { -1, 1 } do
		bar(roof, "Lance" .. k, XC + 50 - s * 8, 60, XC + 50 + s * 8, 96, st.sg * (ZW + 74), 0.8, 0.8, "#6B4A2A", "Wood")
		bar(roof, "LanceFer" .. k, XC + 50 + s * 7, 93, XC + 50 + s * 8.4, 97.2, st.sg * (ZW + 74), 1.8, 0.9, br2, "Metal")
	end
end

-- ===================================================================================================================================================================
-- 7. CONTRAT DE ZONE : WitnessPaths, TruckSpawn, NightPatrol
-- ===================================================================================================================================================================
local function contratZone()
	CAT = "Contrat zone"
	local wp = fold("WitnessPaths")
	local anc = Instance.new("Part"); anc.Name = "Ancre"; anc.Anchored = true; anc.CanCollide = false; anc.CanQuery = false; anc.CanTouch = false; anc.CastShadow = false
	anc.Transparency = 1; anc.Size = Vector3.new(1, 1, 1); anc.CFrame = CFrame.new(XC, 3, 0); anc.Parent = wp
	local SPAN, SZ = 70, 92
	local pts = { Vector3.new(XC - SPAN, 3, SZ), Vector3.new(XC, 3, SZ), Vector3.new(XC + SPAN, 3, SZ), Vector3.new(XC + SPAN, 3, -SZ), Vector3.new(XC, 3, -SZ), Vector3.new(XC - SPAN, 3, -SZ) }
	for i, p in pts do local a = Instance.new("Attachment"); a.Name = ("WitnessPath_%02d"):format(i); a.Visible = false; a.Parent = anc; a.WorldPosition = p end
	local tr = Instance.new("Part"); tr.Name = "TruckSpawn_Repere"; tr.Anchored = true; tr.CanCollide = false; tr.CanQuery = false; tr.CanTouch = false; tr.CastShadow = false
	tr.Transparency = 1; tr.Size = Vector3.new(12.6, 0.2, 34); tr.CFrame = CFrame.new(XC, 0.3, 0) * CFrame.Angles(0, rad(-60), 0); tr.Color = Color3.fromHex("#F59E0B"); tr.Parent = root
	Tags:AddTag(tr, "TruckSpawn"); tr:SetAttribute("Zone", ZONE)
	local fv = Instance.new("Part"); fv.Name = "FortuneVaultSpawn_Repere"; fv.Anchored = true; fv.CanCollide = false; fv.CanQuery = false; fv.CanTouch = false; fv.CastShadow = false
	fv.Transparency = 1; fv.Size = Vector3.new(4, 0.2, 4); fv.CFrame = CFrame.new(XC, 0.3, 0); fv.Parent = root
	Tags:AddTag(fv, "FortuneVaultSpawn"); fv:SetAttribute("Zone", ZONE)
	-- NightPatrol : ceux de Greybox (Zone = 6) comptent ; on ne cree que ce qui manque, au quart et aux trois quarts de la zone
	local deja = 0
	for _, p in Tags:GetTagged("NightPatrol") do
		if p:IsDescendantOf(workspace) and p:GetAttribute("Zone") == ZONE and not p:IsDescendantOf(root) then deja += 1 end
	end
	local crees = 0
	if deja < 2 then
		local dossier = fold("Rondes_Nuit")
		for i, x in { X0 + 530 * 0.25, X0 + 530 * 0.75 } do
			if crees + deja >= 2 then break end
			local p = Instance.new("Part"); p.Name = i == 1 and "NightPatrol_Z6_A" or "NightPatrol_Z6_B"; p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CastShadow = false
			p.Transparency = 1; p.Size = Vector3.new(3, 0.13, 3); p.CFrame = CFrame.new(x, 0.015, 0); p.Color = Color3.fromHex("#2878A0")
			Tags:AddTag(p, "NightPatrol"); p:SetAttribute("Zone", ZONE); p.Parent = dossier
			crees += 1
		end
	end
	note(("NightPatrol Zone 6 : %d deja present(s) (Greybox) ; %d cree(s) ici ; total %d (2 attendus). TruckSpawn : 1 (Zone = 6). WitnessPaths : 6 points, trottoirs z = +-%d, x %d a %d."):format(deja, crees, deja + crees, SZ, XC - SPAN, XC + SPAN))
	return deja + crees
end

-- ===================================================================================================================================================================
-- CONSTRUCTION
-- ===================================================================================================================================================================
buildSol()
buildTransition()
buildFond()
buildColline()
buildSkyline()
CAT = "Grappes"
grappeA(); grappeB(); grappeC(); grappeD()
for _, st in STORES do core(st) end
facadeOlympus(STORES[1])
facadeSparte(STORES[2])
for _, st in STORES do decorInt(st) end
local nNight = contratZone()
note(("construit : %d pieces enregistrees dans %s."):format(#REG, TMP))

-- ===================================================================================================================================================================
-- CONTROLES (lecture seule sur ce qui vient d'etre construit)
-- ===================================================================================================================================================================
local function aabb(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz
end
local problemes = 0
local function bad(s) problemes += 1; note("  ! " .. s) end
note("-- controles --")

-- C1. comptes : pieces par categorie, scripts, Highlight, lumieres, triangles estimes
do
	local cats, total = {}, 0
	local scripts, highlights, lights = 0, 0, 0
	for _, d in root:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then highlights += 1 end
		if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then lights += 1 end
	end
	local wTri = { Block = 12, Wedge = 8, Corner = 6, Cylinder = 48, Ball = 160 }
	local tri = {}
	for _, r in REG do
		total += 1
		cats[r.cat] = (cats[r.cat] or 0) + 1
		local k = r.p:IsA("WedgePart") and "Wedge" or (r.p:IsA("CornerWedgePart") and "Corner" or r.p.Shape.Name)
		tri[r.cat] = (tri[r.cat] or 0) + (wTri[k] or 12)
	end
	local keys = {}
	for k in cats do keys[#keys + 1] = k end
	table.sort(keys)
	local t = {}
	for _, k in keys do t[#t + 1] = ("%s %d (~%d tri)"):format(k, cats[k], tri[k]) end
	note(("C1. %d pieces au total ; par categorie : %s"):format(total, table.concat(t, " ; ")))
	note(("    scripts %d (0 attendu), Highlight %d (0 attendu), lumieres %d (%d au plus)."):format(scripts, highlights, lights, MAX_LUM))
	if scripts > 0 or highlights > 0 then bad("script ou Highlight present") end
	if lights > MAX_LUM then bad("trop de lumieres") end
	for _, st in STORES do
		local dehors, dedans = (tri[st.key .. " dehors"] or 0) + (tri[st.key .. " contrat"] or 0), tri[st.key .. " dedans"] or 0
		note(("    %s : ~%d tri dehors (12 000 au plus), ~%d tri dedans (15 000 au plus)."):format(st.key, dehors, dedans))
		if dehors > 12000 or dedans > 15000 then bad(st.key .. " : budget de triangles depasse") end
	end
end

-- C2. emprise : rien au-dela de x 2468 ni avant 1938, sauf la transition (x >= 1434)
do
	local hors, trans = {}, 0
	for _, r in REG do
		local a, b = aabb(r.p)
		if r.cat == "Transition" then
			if a < XT - 0.05 or b > X1 + 0.05 then hors[#hors + 1] = r.p:GetFullName() end
			if a < X0 then trans += 1 end
		elseif a < X0 - 0.05 or b > X1 + 0.05 then
			if #hors < 8 then hors[#hors + 1] = r.p:GetFullName() .. (" [%s..%s]"):format(f(a), f(b)) end
			problemes += 1
		end
	end
	note(("C2. emprise x %d a %d : %d piece(s) hors emprise %s ; %d plaques/eclats de la transition sur la zone 4 (x %d a %d, prevu)."):format(X0, X1, #hors, table.concat(hors, " ; ", 1, math.min(#hors, 4)), trans, XT, X0))
end

-- C3. salle mesuree par rayons depuis l'interieur, sur la coque et le sol (inclusion), pour chaque magasin
local function filtreContrat(st)
	local ex = {}
	for _, nm in { "Window", "WindowFractured", "Shutter", "Bounds", "SignPart" } do
		local o = st.model:FindFirstChild(nm)
		if o then ex[#ex + 1] = o end
	end
	return ex
end
for _, st in STORES do
	local sg = st.sg
	local inc = RaycastParams.new(); inc.FilterType = Enum.RaycastFilterType.Include
	local list = { st.model.Floor }
	for _, d in st.int:GetChildren() do if d.Name:match("^Mur_") or d.Name == "Plafond_Dalle" then list[#list + 1] = d end end
	for _, d in st.fac:GetChildren() do if d.Name:match("^Mur_") then list[#list + 1] = d end end
	inc.FilterDescendantsInstances = list
	local function tir(u, y, d, du, dy, dd)
		local o = LP(st, u, y, d)
		local dir = Vector3.new(du, dy, dd * sg).Unit * 400
		local r = workspace:Raycast(o, dir, inc)
		return r and (r.Position - o).Magnitude or nil
	end
	local o = { 0, 12, 80 }
	local gx, dx = tir(o[1], o[2], o[3], -1, 0, 0), tir(o[1], o[2], o[3], 1, 0, 0)
	local fondD, avD = tir(o[1], o[2], o[3], 0, 0, 1), tir(-50, 10, o[3], 0, 0, -1)
	local haut, bas = tir(o[1], 12, o[3], 0, 1, 0), tir(o[1], 12, o[3], 0, -1, 0)
	if gx and dx and fondD and avD and haut and bas then
		local larg = gx + dx
		local prof = (o[3] + fondD) - (o[3] - avD)
		local h = haut + bas
		local ok = math.abs(larg - 112.5) < 0.5 and math.abs(prof - 157.5) < 0.5 and math.abs(h - 23.4) < 0.5
		note(("C3. salle de %s mesuree : %s x %s x %s (112,5 x 157,5 x 23,4 attendu) : %s."):format(st.key, f(larg), f(prof), f(h), ok and "ok" or "ECART"))
		if not ok then bad(st.key .. " : salle hors gabarit") end
	else
		bad(st.key .. " : mesure de la salle impossible (un rayon n'a rien touche)")
	end
end

-- C4. 12 studs libres devant chaque vitre (boites des pieces, puis requete du monde) + rayons de la rue vers la vitre
for _, st in STORES do
	local sg = st.sg
	local da, db = ZW - 12, ZW + PLAN
	local zlo, zhi = sg * da, sg * db
	if zlo > zhi then zlo, zhi = zhi, zlo end
	local vx0, vx1, vy0, vy1 = XC - 38.485, XC + 38.485, 1.037, 35.037
	local dedans = {}
	local skip = { Window = true, Floor = true, Bounds = true, SignPart = true }
	local shut, wfm = st.model:FindFirstChild("Shutter"), st.model:FindFirstChild("WindowFractured")
	for _, r in REG do
		local p = r.p
		if skip[p.Name] or p:IsDescendantOf(shut) or p:IsDescendantOf(wfm) or p.Transparency >= 1 then continue end
		local a, b, c, d2, e, g = aabb(p)
		if a < vx1 - 0.001 and b > vx0 + 0.001 and c < vy1 - 0.001 and d2 > vy0 + 0.001 and e < zhi - 0.001 and g > zlo + 0.001 then dedans[#dedans + 1] = p:GetFullName() end
	end
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude; op.FilterDescendantsInstances = { root }
	local autres = workspace:GetPartBoundsInBox(CFrame.new((vx0 + vx1) / 2, (vy0 + vy1) / 2, (zlo + zhi) / 2), Vector3.new(vx1 - vx0, vy1 - vy0, zhi - zlo), op)
	local nAut = 0
	for _, p in autres do if p.Transparency < 0.95 then nAut += 1 end end
	note(("C4. %s : %d piece(s) de la zone dans les 12 studs devant la vitre (0 attendu) %s ; %d autre(s) piece(s) du monde (0 attendu)."):format(st.key, #dedans, table.concat(dedans, " ; ", 1, math.min(#dedans, 3)), nAut))
	if #dedans > 0 or nAut > 0 then bad(st.key .. " : quelque chose devant la vitre") end
	-- rayons : origines dans la rue et sur les trottoirs (les deux cotes), cibles = 6 x 3 points de la vitre (a 1 stud du bord)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = filtreContrat(st)
	local total, stop, noms = 0, 0, {}
	local hx = 76.97 / 2 - 1
	for ox = -75, 75, 25 do
		for _, oz in { -90, -60, -30, 0, 30, 60, 90 } do
			local o = Vector3.new(XC + ox, math.abs(oz) < 66 and 5.4 or 5.8, oz)
			for i = 0, 5 do
				for j = 0, 2 do
					local t = Vector3.new(XC - hx + 2 * hx * i / 5, 4 + 14 * j, sg * ZW)
					local dv = t - o
					total += 1
					local r = workspace:Raycast(o, dv.Unit * (dv.Magnitude - 0.05), rp)
					if r then stop += 1; if #noms < 4 then noms[#noms + 1] = r.Instance:GetFullName() end end
				end
			end
		end
	end
	note(("C4b. %s : %d rayons de la rue vers la vitre, %d arretes %s (0 attendu)."):format(st.key, total, stop, #noms > 0 and ("(" .. table.concat(noms, " ; ") .. ")") or ""))
	if stop > 0 then bad(st.key .. " : des rayons vers la vitre sont arretes") end
	-- rayons de la rue vers chaque ShelfSlot, par la vitre (on ne compte que ceux qui traversent le verre a 1 stud du bord)
	local valid, blocked, sansVue = 0, 0, {}
	for i, s in st.slots do
		local tgt = LP(st, s.u, s.y + 1, s.d)
		local vues, bl = 0, 0
		for ox = -75, 75, 25 do
			for _, oz in { 10, 35, 60, 90 } do
				local o = Vector3.new(XC + ox, 5.4, sg * oz)
				local dv = tgt - o
				local tcross = (sg * ZW - o.Z) / dv.Z
				local cx, cy = o.X + dv.X * tcross, o.Y + dv.Y * tcross
				if tcross > 0 and tcross < 1 and math.abs(cx - XC) < 37.5 and cy > 2 and cy < 34 then
					valid += 1; vues += 1
					local r = workspace:Raycast(o, dv.Unit * (dv.Magnitude - 0.05), rp)
					if r then blocked += 1; bl += 1 end
				end
			end
		end
		if vues == 0 or bl == vues then sansVue[#sansVue + 1] = ("ShelfSlot_%02d"):format(i) end
	end
	note(("C4c. %s : %d rayons de la rue vers les 10 ShelfSlot (par la vitre), %d arretes ; emplacements sans aucune vue : %s (aucun attendu)."):format(st.key, valid, blocked, #sansVue > 0 and table.concat(sansVue, " ") or "aucun"))
	if blocked > 0 or #sansVue > 0 then bad(st.key .. " : rayons vers les ShelfSlot arretes") end
end

-- C5. contrat recursif, hauteurs des emplacements, allees de 5 studs, vigile
for _, st in STORES do
	local m = st.model
	local attendu = { { "Window", "BasePart" }, { "WindowFractured", "Model" }, { "Shutter", "Model" }, { "Door", "BasePart" }, { "Bounds", "BasePart" }, { "SignPart", "BasePart" },
		{ "GuardSpawn", "Attachment" }, { "InfoPoint", "Attachment" }, { "ReqSignPoint", "Attachment" }, { "Floor", "BasePart" } }
	for i = 1, 10 do attendu[#attendu + 1] = { ("ShelfSlot_%02d"):format(i), "Attachment" } end
	local mal = {}
	for _, a in attendu do
		local n, premier = 0, nil
		for _, d in m:GetDescendants() do if d.Name == a[1] then n += 1; premier = premier or d end end
		if n ~= 1 then mal[#mal + 1] = a[1] .. "=" .. n elseif not premier:IsA(a[2]) then mal[#mal + 1] = a[1] .. " (" .. premier.ClassName .. ")" end
	end
	local shards = 0
	for _, s in m.WindowFractured:GetChildren() do if s.Name:match("^Shard_%d%d$") then shards += 1 end end
	if shards ~= 40 then mal[#mal + 1] = "Shard=" .. shards end
	if not Tags:HasTag(m, "NPCStore") or m:GetAttribute("Zone") ~= ZONE then mal[#mal + 1] = "tag ou Zone" end
	local anc = m
	while anc and anc ~= game do if anc.Name:sub(1, 1) == "_" and anc ~= root then mal[#mal + 1] = "ancetre en _" end; anc = anc.Parent end
	local win = m.Window
	local okW = math.abs(win.Size.X - 76.97) < 0.05 and math.abs(win.Size.Y - 34) < 0.05
	local hmax = 0
	for _, s in st.slots do hmax = math.max(hmax, s.y - 0.45) end
	-- allees : ecart entre empreintes de presentoirs, et entre presentoirs et le couloir du vigile (x +49)
	local P, ecart = PEDESTALS[st.key], math.huge
	for i = 1, #P do
		for j = i + 1, #P do
			local a, b = P[i], P[j]
			local gx = math.max(a[1] - b[2], b[1] - a[2], 0)
			local gd = math.max(a[3] - b[4], b[3] - a[4], 0)
			ecart = math.min(ecart, math.sqrt(gx * gx + gd * gd))
		end
	end
	local gUmin = math.huge
	for _, a in P do gUmin = math.min(gUmin, 44.5 - a[2]) end
	note(("C5. %s : contrat %s ; vitre %s ; 40 eclats ; emplacements a %s au plus au-dessus du sol (8 au plus) ; ecart minimal entre presentoirs %s (5 au moins) ; degagement entre le dernier presentoir et la porte (u 44,5) : %s."):format(
		st.key, #mal == 0 and "complet (recursif)" or ("ANOMALIES " .. table.concat(mal, " ")), okW and "77 x 34" or "TAILLE HORS GABARIT", f(hmax), f(ecart), f(gUmin)))
	if #mal > 0 or not okW or hmax > 8 or ecart < 5 then bad(st.key .. " : contrat, vitre, hauteur ou allees") end
end

-- C6. z-fighting (faces coplanaires de meme sens qui se recouvrent) et chevauchements de masses, pieces en blocs alignes, par grille
do
	local cell = 40
	local grid, blocs = {}, {}
	local function aligned(cf)
		local r = cf.RightVector; local u = cf.UpVector; local l = cf.LookVector
		local function ax(v) return (math.abs(v.X) > 0.9999 or math.abs(v.Y) > 0.9999 or math.abs(v.Z) > 0.9999) end
		return ax(r) and ax(u) and ax(l)
	end
	for _, r in REG do
		local p = r.p
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and aligned(p.CFrame) and p.Transparency < 1 then
			local a, b, c, d, e, g = aabb(p)
			local B = { p = p, a, b, c, d, e, g, ov = r.ov }
			blocs[#blocs + 1] = B
			for gx = math.floor(a / cell), math.floor(b / cell) do
				for gz = math.floor(e / cell), math.floor(g / cell) do
					local k = gx * 100003 + gz
					grid[k] = grid[k] or {}
					table.insert(grid[k], B)
				end
			end
		end
	end
	local seen, zf, ch = {}, {}, {}
	for _, list in grid do
		for i = 1, #list do
			for j = i + 1, #list do
				local A, B = list[i], list[j]
				if seen[A] and seen[A][B] then continue end
				seen[A] = seen[A] or {}; seen[A][B] = true
				local ov = {}
				for k = 0, 2 do
					local lo, hi = math.max(A[k * 2 + 1], B[k * 2 + 1]), math.min(A[k * 2 + 2], B[k * 2 + 2])
					ov[k] = hi - lo
				end
				-- chevauchement volumique net (>0,3 sur les 3 axes) entre deux pieces ni ov ni de petite taille
				if ov[0] > 0.3 and ov[1] > 0.3 and ov[2] > 0.3 and not A.ov and not B.ov then
					local sa, sb = A.p.Size, B.p.Size
					if math.min(sa.X, sa.Y, sa.Z) >= 1.5 and math.min(sb.X, sb.Y, sb.Z) >= 1.5 then ch[#ch + 1] = A.p:GetFullName() .. " <> " .. B.p:GetFullName() end
				end
				-- z-fighting : sur un axe, deux faces de meme sens a la meme cote (+-0,004), et recouvrement de surface > 0,05 sur les deux autres
				for k = 0, 2 do
					local o1, o2 = ov[(k + 1) % 3], ov[(k + 2) % 3]
					if o1 > 0.05 and o2 > 0.05 then
						local mn = math.abs(A[k * 2 + 1] - B[k * 2 + 1]) < 0.004 and not (k == 1 and math.abs(A[3]) < 0.01)   -- dessous a y = 0 : poses sur le sol, invisibles
						local mx = math.abs(A[k * 2 + 2] - B[k * 2 + 2]) < 0.004
						if mn or mx then zf[#zf + 1] = A.p:GetFullName() .. " ~ " .. B.p:GetFullName() end
					end
				end
			end
		end
	end
	note(("C6. %d blocs alignes testes : %d paire(s) de faces coplanaires de meme sens qui se recouvrent (z-fighting, 0 attendu) %s ; %d chevauchement(s) net(s) de masses (pieces de 1,5 et plus, hors sol et masses marquees) %s."):format(
		#blocs, #zf, table.concat(zf, " | ", 1, math.min(#zf, 4)), #ch, table.concat(ch, " | ", 1, math.min(#ch, 4))))
	if #zf > 0 then bad("z-fighting possible : voir la liste ci-dessus (a corriger avant l'ecriture)") end
end

-- C7. repere de couloir : ZoneGate_6 (lecture seule), NightPatrol, TruckSpawn
do
	local gate = nil
	for _, g in Tags:GetTagged("ZoneGate") do if g:IsDescendantOf(workspace) and g:GetAttribute("Zone") == ZONE then gate = g end end
	local gx = gate and (gate:IsA("Model") and gate:GetPivot().Position.X or gate.Position.X)
	note(("C7. ZoneGate_6 : %s ; NightPatrol Zone 6 au total : %d ; TruckSpawn Zone 6 : 1."):format(gate and ("x " .. f(gx) .. (math.abs(gx - X0) <= 2 and " (ok, 1938)" or " (ECART)")) or "introuvable (tag ZoneGate + Zone = 5 ?)", nNight))
end

-- ===================================================================================================================================================================
-- FIN : DRY_RUN detruit tout ; ECRITURE sauvegarde l'ancien Zone_6 puis installe le nouveau
-- ===================================================================================================================================================================
note(("RESULTAT DES CONTROLES : %d probleme(s)."):format(problemes))
if DRY_RUN then
	root:Destroy()
	note("[Z6 01] DRY_RUN termine : tout a ete construit et mesure dans " .. TMP .. ", puis detruit ; rien n'est ecrit dans Map.")
	return fin()
end
if problemes > 0 then
	root:Destroy()
	note("[Z6 01] ARRET : des controles sont rouges, rien n'est ecrit (relire les lignes « ! » ci-dessus).")
	return fin()
end
CS:SetWaypoint("zone6_01 debut")
local mb = backupsFolder()
local base = ("%s_%s"):format(DATE, NOM_SAUVEGARDE)
local nmB, kB = base, 1
while mb:FindFirstChild(nmB) do kB += 1; nmB = base .. "_" .. kB end
local bk = Instance.new("Folder")
bk.Name = nmB
bk:SetAttribute("Etape", STEP)
bk:SetAttribute("Horodatage", os.time())
if ancienZ5 then
	local copie = ancienZ5:Clone(); copie.Name = "Zone_6_avant"
	local n = sansTags(copie)
	copie.Parent = bk
	note(("sauvegarde : MapBackups/%s (ancien Map/Zone_6 copie, %d objets avec tags notes)."):format(nmB, n))
	ancienZ5:Destroy()
else
	note(("sauvegarde : MapBackups/%s (la zone 6 n'existait pas : RESTAURER la retirera)."):format(nmB))
end
bk.Parent = mb
root.Name = "Zone_6"
root.Parent = map
CS:SetWaypoint("zone6_01 fin")
note(("[Z6 01] ECRITURE terminee : Map/Zone_6 en place (%d pieces). Prochaine etape : relancer tools/clement/map/bounds_invisible.luau (murs de couloir) et le ContractChecker. Retour en arriere : MODE = \"RESTAURER\"."):format(#REG))
return fin()

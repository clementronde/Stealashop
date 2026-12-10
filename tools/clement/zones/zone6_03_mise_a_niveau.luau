--!nocheck
-- MAP-023 (suite) : MISE A NIVEAU de la zone 6 « Grece antique » (map-zones, 10/12), a passer APRES zone6_01_construire.luau ET zone6_02_retouches.luau (posee).
-- Revue de DA du 10/12 : amener la zone 6 au niveau de finition des zones 2 (navire) et 4 (T-Rex).
-- 1. OLYMPUS : un temple devant la facade, en deux pavillons qui encadrent la vitre (rien dans les 12 studs devant la vitre, rayons de la rue libres) : 6 colonnes de 22 a fut a 12 pans,
--    chapiteau et base, 3 marches, architrave, frise bleue a triglyphes terracotta, corniche, fronton triangulaire de 6 en facettes, toit de tuiles, acroteres d'or terne, soleil.
--    SPARTE : relief (cannelures sur les 4 pilastres, assises sur les pans de mur), fronton epais au centre, petit fronton de porte. Rien de ce que zone6_02 a pose n'est repete.
-- 2. RUE : damier recolore en pierre #D9CDB8 (moins claire que le marbre) en gardant les anciennes couleurs (attribut Color02 ; OrigColor de zone6_02 intact), 2 bandes bleues #2E6FD0
--    de 4 de large (4 lattes de hauteurs decalees), trottoir de 10 en dalles et bordure en gradin de chaque cote.
-- 3. GRAPPES : E = statue de 30 sur socle (silhouette a facettes) + 3 amphores de 6 ; F = 2 colonnes cassees de 15 + 2 cypres. Les 4 grappes de zone6_01 sont gardees (grappes nettes) ;
--    les groupes de colonnes brisees « Brisee2 » et « Brisee3 » de la transition (semis a cote de la grappe A) sont RANGES dans la sauvegarde (attribut OrigParentZ6).
-- 4. COTES : les 22 maisons a toit rouge identiques sont rangees et remplacees par 8 temples de 3 gabarits (tetrastyle a fronton, tholos, tresor a antes) ; les 10 collines grises sont rangees
--    et remplacees par 8 collines ocre #C9B48A a facettes, en 2 etages. Aucune piece de ce script a x > 2371 dans l'axe de la rue (|z| < 130).
-- Regles : decor lisse a facettes (jamais de tenons), aucune Light, aucun Highlight, aucun Script, petit decor CanCollide false, or terne seulement. Ne touche pas NextZoneWall ni Collision_Fin.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton. DRY_RUN = true par defaut : tout est construit dans _Z6S_BUILD, controle (C1 a C8), DETRUIT ; rien n'est ecrit.
-- ECRITURE : sauvegarde ServerStorage/MapBackups/2026-12-10_zone6_03 (copie de Zone_6 + dossier Retire03), puis Map/Zone_6/Retouches_03 (notre dossier). REJOUABLE : une relance remplace Retouches_03.
-- MODE = "RESTAURER" : detruit Retouches_03, remet les couleurs (Color02) et les pieces rangees. NE TOUCHE QU'A Map/Zone_6 ; jamais le contrat des magasins.
local MODE = "POSER"            -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DATE = "2026-12-10"
local STEP = "zone6_03"
local NOM_SAUVEGARDE = "zone6_03"
local DEV_PLACE_ID = 131580149465482
local ZONE = 6
local X0, X1, XC = 1938, 2468, 2203
local ZW = 120.375
local PLAN = -0.375
local MAX_PIECES = 900
local ECART = 0.02
local TMP = "_Z6S_BUILD"
local DOSSIER = "Retouches_03"
local X_FIN_RUE = 2371.2        -- face ouest de Collision_Fin : bout jouable de la rue
local XR0, XR1 = 1953.0, 2368.4 -- longueur des bandes et trottoirs (avant NextZoneWall, x 2370,65)
local ZAXE = 130                -- au-dela de x 2371, rien de nous a |z| < 130

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f(n) return n and ("%.2f"):format(n) or "-" end
if game.PlaceId ~= DEV_PLACE_ID then note(("[Z6 03] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID)); return fin() end
if MODE ~= "POSER" and MODE ~= "RESTAURER" then note("ARRET : MODE doit valoir POSER ou RESTAURER."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[Z6 03] ARRET : Play en cours, le script ne tourne qu'en Edit."); return fin() end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
local map = workspace:FindFirstChild("Map")
local zone = map and map:FindFirstChild("Zone_6")
if not zone or not zone:GetAttribute("Map023Z6") then note("[Z6 03] ARRET : Map/Zone_6 absent ou sans l'attribut Map023Z6 (passer zone6_01 d'abord). Rien n'est touche."); return fin() end
note(("[Z6 03] mise a niveau zone 6 : %s, %s"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit dans Map)" or "ECRITURE"))

local PROT = { Window = true, WindowFractured = true, Shutter = true, Door = true, Bounds = true, SignPart = true, GuardSpawn = true, InfoPoint = true, ReqSignPoint = true, HealthBarPoint = true, Floor = true, Collision_Coque = true }
local function protege(inst)
	local a = inst
	while a and a ~= zone do
		if PROT[a.Name] or a.Name:match("^ShelfSlot_") or a.Name:match("^Shard_") then return true end
		a = a.Parent
	end
	return false
end
local function aTag(inst) -- vrai si inst ou un descendant porte un tag (contrat) : jamais range dans la sauvegarde
	if #Tags:GetTags(inst) > 0 then return true end
	for _, d in inst:GetDescendants() do if #Tags:GetTags(d) > 0 then return true end end
	return false
end
local function sansTags(r)
	local n = 0
	for _, d in r:GetDescendants() do
		local t = Tags:GetTags(d)
		if #t > 0 then d:SetAttribute("TagsSauvegarde", table.concat(t, ",")); for _, x in t do Tags:RemoveTag(d, x) end; n += 1 end
	end
	return n
end
local oldR = zone:FindFirstChild(DOSSIER)

-- RESTAURER ------------------------------------------------------------------------------------------------------------------------------------------------------
if MODE == "RESTAURER" then
	local mb = SS:FindFirstChild("MapBackups")
	local bks = {}   -- toutes les sauvegardes zone6_03 non restaurees (une relance en cree une nouvelle : les pieces rangees sont dans la premiere)
	if mb then
		for _, b in mb:GetChildren() do
			if b:GetAttribute("Etape") == STEP and not b:GetAttribute("Restaure") then bks[#bks + 1] = b end
		end
	end
	if #bks == 0 then note("ARRET : aucune sauvegarde zone6_03 non restauree dans ServerStorage/MapBackups."); return fin() end
	local nc, nf = 0, 0
	for _, d in zone:GetDescendants() do if d:GetAttribute("Retouche03") and d:GetAttribute("Color02") then nc += 1 end end
	for _, b in bks do local fr = b:FindFirstChild("Retire03"); nf += fr and #fr:GetChildren() or 0 end
	note(("%d sauvegarde(s) zone6_03 ; %s %s ; %d couleur(s) a remettre ; %d piece(s) rangee(s) a remettre."):format(#bks, DOSSIER, oldR and "present (sera detruit)" or "absent", nc, nf))
	if DRY_RUN then note("[Z6 03] DRY_RUN termine : rien n'est ecrit."); return fin() end
	CS:SetWaypoint("zone6_03 restaurer debut")
	if oldR then oldR:Destroy() end
	for _, d in zone:GetDescendants() do
		local c2 = d:GetAttribute("Color02")
		if c2 and d:GetAttribute("Retouche03") then d.Color = c2; d:SetAttribute("Color02", nil); d:SetAttribute("Retouche03", nil) end
	end
	for _, bk in bks do
		local fr = bk:FindFirstChild("Retire03")
		if fr then
			for _, c in fr:GetChildren() do
				local op = c:GetAttribute("OrigParentZ6")
				local dest = op and zone:FindFirstChild(op)
				if dest then c.Parent = dest; c:SetAttribute("OrigParentZ6", nil) else note("  ! pas de dossier " .. tostring(op) .. " pour " .. c.Name .. " : laisse dans la sauvegarde") end
			end
		end
		bk:SetAttribute("Restaure", true)
	end
	CS:SetWaypoint("zone6_03 restaurer fin")
	note("[Z6 03] RESTAURATION terminee (la sauvegarde reste, marquee Restaure).")
	return fin()
end

local r02 = zone:FindFirstChild("Retouches")
if not r02 or not r02:FindFirstChild("NextZoneWall") then note("[Z6 03] ARRET : Map/Zone_6/Retouches (zone6_02) absent ou sans NextZoneWall : poser zone6_02 d'abord. Rien n'est touche."); return fin() end
if workspace:FindFirstChild(TMP) then workspace[TMP]:Destroy() end

-- OUTILS ---------------------------------------------------------------------------------------------------------------------------------------------------------
local function rad(d) return math.rad(d) end
local C = {
	marbre = "#E8DCC6", marbre2 = "#D9CBB0", pierre = "#B5A58A", dore = "#B8923A", terre = "#C8643C", bleu = "#2E6FD0", bleu2 = "#2A62BA", ocre = "#C9B48A", ocre2 = "#D3C097",
	noir = "#2A2320", terre2 = "#9E4A2B",
}
local REG = {}
local root = Instance.new("Folder"); root.Name = TMP; root:SetAttribute("Map023Z6", true); root.Parent = workspace
local function fold(name, parent) local d = Instance.new("Folder"); d.Name = name; d.Parent = parent or root; return d end
local function mk(parent, name, shape, cf, size, col, mat, o)
	o = o or {}
	local p
	if shape == "Wedge" then p = Instance.new("WedgePart") elseif shape == "CornerWedge" then p = Instance.new("CornerWedgePart") else p = Instance.new("Part"); p.Shape = Enum.PartType[shape or "Block"] end
	p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf
	p.Color = Color3.fromHex(col); p.Material = Enum.Material[mat or "SmoothPlastic"]
	p.CanCollide = false; p.CanTouch = false; p.CanQuery = o.q ~= false; p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	REG[#REG + 1] = { p = p, ov = o.ov }
	return p
end
local function WB(parent, name, x0, x1, y0, y1, z0, z1, col, mat, o)
	return mk(parent, name, "Block", CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), Vector3.new(x1 - x0, y1 - y0, z1 - z0), col, mat, o)
end
local function lerpC(a, b, t) return Color3.fromHex(a):Lerp(Color3.fromHex(b), t) end
local function hexOf(c3) return "#" .. c3:ToHex() end

-- calibrage des WedgePart / CornerWedgePart (comme zone6_01)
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
local function LB(parent, nm, cf0, lx, ly, lz, sx, sy, sz, col, mat, o) return mk(parent, nm, "Block", cf0 * CFrame.new(lx, ly, lz), Vector3.new(sx, sy, sz), col, mat, o) end
local function LW(parent, nm, cf0, lx, ly, lz, sx, sy, sz, yaw, col, mat, o)
	return mk(parent, nm, "Wedge", cf0 * CFrame.new(lx, ly, lz) * CFrame.Angles(0, rad(yaw + (TALL == 1 and 0 or 180)), 0), Vector3.new(sx, sy, sz), col, mat, o)
end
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
-- prisme a n pans (dia = entre-plats) : n/2 blocs tournes de 360/n, hauteurs decalees de `step` (jamais deux faces coplanaires)
local function prism(parent, nm, cf0, lx, lz, y0, y1, dia, n, col, mat, step, o)
	step = step or 0.03
	local s = dia * math.tan(math.pi / n)
	for k = 0, n // 2 - 1 do
		mk(parent, nm .. "_" .. k, "Block", cf0 * CFrame.new(lx, (y0 + y1) / 2, lz) * CFrame.Angles(0, rad(360 / n * k), 0), Vector3.new(s, (y1 - y0) - 2 * step * k, dia), col, mat, o)
	end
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
-- rampant de fronton : barre posee SUR la pente (decalee de th/2 le long de la normale), de (xa, ya) a (xb, yb), xa < xb
local function rampant(parent, nm, xa, ya, xb, yb, z, th, dep, col, mat, o)
	local dx, dy = xb - xa, yb - ya
	local len = math.sqrt(dx * dx + dy * dy)
	local nx, ny = -dy / len, dx / len
	local ex, ey = dx / len * 0.35, dy / len * 0.35
	return bar(parent, nm, xa + nx * th / 2 - ex, ya + ny * th / 2 - ey, xb + nx * th / 2 + ex, yb + ny * th / 2 + ey, z, th, dep, col, mat, o)
end
-- colonne a 12 pans : plinthe, tore, fut cannele (prisme), echine, abaque ; `cut` = colonne cassee (fut jusqu'en haut + cassure en Wedge)
local function colonne(parent, nm, cf0, lx, lz, yb, d, h, col, col2, cut)
	local yt = yb + h
	local pl = d * 1.45
	LB(parent, nm .. "_Plinthe", cf0, lx, yb + 0.3, lz, pl, 0.6, pl, col2, "Marble")
	mk(parent, nm .. "_Tore", "Block", cf0 * CFrame.new(lx, yb + 0.75, lz) * CFrame.Angles(0, rad(45), 0), Vector3.new(d * 1.25, 0.5, d * 1.25), col2, "Marble")
	prism(parent, nm .. "_Fut", cf0, lx, lz, yb + 0.9, cut and yt or (yt - 1.9), d, 12, col, "Marble", 0.03)
	if cut then
		LW(parent, nm .. "_Cassure", cf0, lx, yt + 0.8, lz, d * 0.9, 1.8, d * 0.9, cut, col, "Marble")
	else
		mk(parent, nm .. "_Echine", "Block", cf0 * CFrame.new(lx, yt - 1.55, lz) * CFrame.Angles(0, rad(45), 0), Vector3.new(d * 1.2, 1.1, d * 1.2), col, "Marble")
		LB(parent, nm .. "_Abaque", cf0, lx, yt - 0.5, lz, d * 1.55, 1.0, d * 1.55, col2, "Marble")
	end
	return yt
end
-- colonne moyenne (4 pieces) pour les temples des cotes : plinthe, fut carre + fut tourne de 45, abaque
local function colonneM(parent, nm, cf0, lx, lz, yb, d, h, col, col2)
	local yt = yb + h
	LB(parent, nm .. "_P", cf0, lx, yb + 0.25, lz, d * 1.5, 0.5, d * 1.5, col2, "Marble")
	LB(parent, nm .. "_F1", cf0, lx, (yb + yt) / 2, lz, d, h - 1.4, d, col, "Marble")
	mk(parent, nm .. "_F2", "Block", cf0 * CFrame.new(lx, (yb + yt) / 2 - 0.05, lz) * CFrame.Angles(0, rad(45), 0), Vector3.new(d * 0.84, h - 1.7, d * 0.84), col, "Marble")
	LB(parent, nm .. "_A", cf0, lx, yt - 0.45, lz, d * 1.6, 0.9, d * 1.6, col2, "Marble")
	return yt
end
-- amphore a facettes : pied, ventre (2 blocs, un tourne de 45), bande, col, levre, 2 anses
local function amphora(parent, nm, cf0, s, col, band)
	local function B(n, lx, ly, lz, sx, sy, sz, ry, c)
		return mk(parent, nm .. "_" .. n, "Block", cf0 * CFrame.new(lx * s, ly * s, lz * s) * CFrame.Angles(0, rad(ry), 0), Vector3.new(sx * s, sy * s, sz * s), c, "Slate", {})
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
-- cypres a facettes : 3 etages de blocs (un droit, un tourne de 45), de plus en plus etroits
local function cypres(parent, nm, x, z, h, w)
	local y0 = 0.15
	local seg = h / 3
	for i = 0, 2 do
		local s = w * (1 - 0.3 * i)
		mk(parent, nm .. "_A" .. i, "Block", CFrame.new(x, y0 + seg * (i + 0.5), z), Vector3.new(s, seg, s), "#3F5A2E", "Grass", { ov = true })
		mk(parent, nm .. "_B" .. i, "Block", CFrame.new(x, y0 + seg * (i + 0.5), z) * CFrame.Angles(0, rad(45), 0), Vector3.new(s * 0.9, seg - 0.1, s * 0.9), "#4B6B34", "Grass", { ov = true })
	end
end
-- bloc dans le repere d'un magasin : u = x - XC, d = profondeur depuis le plan de la vitre (z = sg * (ZW + d)) ; sg = 1 Olympus (Nord), -1 Sparte (Sud)
local function SBp(parent, sg, name, u0, u1, y0, y1, d0, d1, col, mat, o)
	local za, zb = ZW + d0, ZW + d1
	if sg < 0 then za, zb = -zb, -za end
	return WB(parent, name, XC + u0, XC + u1, y0, y1, za, zb, col, mat, o)
end

-- ===================================================================================================================================================================
-- 1. OLYMPUS : deux pavillons de temple (3 colonnes chacun) de part et d'autre de la vitre
-- ===================================================================================================================================================================
local oly = fold("Temple_Olympus")
local OV = { ov = true }
local function pavillon(sgn)
	local nm = sgn > 0 and "D" or "G"
	local uc = sgn * 78
	local function BL(name, a, b, y0, y1, d0, d1, col, mat, o) return SBp(oly, 1, "Olympus_" .. name .. nm, uc + a, uc + b, y0, y1, d0, d1, col, mat, o) end
	-- 3 marches (dessus a 0,77 ; 1,42 ; 2,07)
	BL("Marche1_", -19.8, 19.8, 0.02, 0.77, -25.2, -10.4, C.marbre2, "Marble", OV)
	BL("Marche2_", -18.0, 18.0, 0.67, 1.42, -23.8, -11.8, C.marbre, "Marble", OV)
	BL("Marche3_", -16.2, 16.2, 1.32, 2.07, -22.4, -13.2, C.marbre2, "Marble", OV)
	-- 3 colonnes de 22 (plinthe a 1,97 ; sommet a 23,97), a d = -17,6
	local yb = 1.97
	for i, lu in { -12, 0, 12 } do
		colonne(oly, ("Olympus_Colonne%s%d"):format(nm, i), CFrame.new(XC + uc + lu, 0, ZW - 17.6), 0, 0, yb, 3.5, 22, C.marbre, C.marbre2, false)
	end
	local yt = yb + 22
	-- entablement : architrave, frise bleue a triglyphes terracotta, corniche
	BL("Architrave_", -17.2, 17.2, yt - 0.1, yt + 2.2, -19.7, -15.5, C.marbre2, "Marble", {})
	BL("Frise_", -16.9, 16.9, yt + 2.15, yt + 3.95, -19.45, -15.85, C.bleu, "SmoothPlastic", {})
	for k = -3, 3 do
		BL("Triglyphe" .. k .. "_", k * 4.8 - 0.5, k * 4.8 + 0.5, yt + 2.4, yt + 3.7, -19.72, -19.4, C.terre, "Slate", {})
	end
	BL("Corniche_", -18.6, 18.6, yt + 3.9, yt + 4.9, -21.0, -14.2, C.marbre2, "Marble", {})
	-- fronton de 6 de haut : tympan bleu en 2 Wedge, rampants, toit de tuiles derriere, acroteres d'or terne, soleil
	local yb2 = yt + 4.85
	local zt = ZW - 17.4
	WG(oly, "Olympus_TympanA" .. nm, XC + uc - 9, yb2 + 3, zt, 2.8, 6, 18, 90, C.bleu, "SmoothPlastic", {})
	WG(oly, "Olympus_TympanB" .. nm, XC + uc + 9, yb2 + 3, zt, 2.8, 6, 18, 270, C.bleu, "SmoothPlastic", {})
	rampant(oly, "Olympus_RampantA" .. nm, XC + uc - 18.3, yb2 + 0.05, XC + uc, yb2 + 6.05, zt, 1.0, 4.2, C.marbre, "Marble", {})
	rampant(oly, "Olympus_RampantB" .. nm, XC + uc, yb2 + 6.05, XC + uc + 18.3, yb2 + 0.05, zt, 1.0, 4.2, C.marbre, "Marble", {})
	WG(oly, "Olympus_ToitA" .. nm, XC + uc - 9, yb2 + 2.7, ZW - 13.6, 5.2, 5.4, 18.4, 90, C.terre, "Slate", {})
	WG(oly, "Olympus_ToitB" .. nm, XC + uc + 9, yb2 + 2.7, ZW - 13.6, 5.2, 5.4, 18.4, 270, C.terre, "Slate", {})
	for _, p in { { 0, yb2 + 6.9 }, { -17.6, yb2 + 0.9 }, { 17.6, yb2 + 0.9 } } do
		mk(oly, ("Olympus_Acrotere%s%d"):format(nm, math.floor(p[1] + 0.5)), "Block", CFrame.new(XC + uc + p[1], p[2], zt) * CFrame.Angles(0, 0, rad(45)), Vector3.new(1.8, 1.8, 1.3), C.dore, "Metal", {})
	end
	disc(oly, "Olympus_Soleil" .. nm, CFrame.new(XC + uc, yb2 + 3.0, ZW - 19.1), 3.8, 0.5, C.dore, "Metal")
end

-- ===================================================================================================================================================================
-- SPARTE : relief (le Sud est le Nord miroite en z ; sg = -1)
-- ===================================================================================================================================================================
local spa = fold("Facade_Sparte")
local function buildSparte()
	-- cannelures : 3 filets sur chaque pilastre (u -90, -50, 58, 90 ; fut de +-2,5 a d -5)
	for i, pu in { -90, -50, 58, 90 } do
		for k = -1, 1 do
			local u = pu + k * 1.45
			SBp(spa, -1, ("Sparte_Cannelure%d_%d"):format(i, k + 2), u - 0.35, u + 0.35, 3.0, 38.4, -5.3, -4.95, (k == 0) and "#E6D8B8" or "#DCCBA6", "Sandstone", {})
		end
	end
	-- assises : 4 bandes en saillie sous les boucliers, sur chaque pan de mur
	local ass = { "#A89572", "#BCA67E", "#A89572", "#BCA67E" }
	for pi, p in { { -87.0, -53.0 }, { 61.0, 87.0 } } do
		for k = 0, 3 do
			local y = 4.6 + k * 3.0
			SBp(spa, -1, ("Sparte_Assise%d_%d"):format(pi, k), p[1], p[2], y, y + 1.1, -1.0, -0.3, ass[k + 1], "Sandstone", {})
		end
	end
	-- petit fronton de porte (la porte est a u 44,5 a 53,5)
	SBp(spa, -1, "Sparte_PorteLinteau", 43.6, 55.8, 15.3, 16.4, -2.5, -0.35, "#8E7C62", "Sandstone", {})
	local zp = -(ZW - 1.3)
	WG(spa, "Sparte_PorteTympanA", XC + 46.65, 16.4 + 1.6, zp, 1.9, 3.2, 6.1, 90, "#8E2A25", "SmoothPlastic", {})
	WG(spa, "Sparte_PorteTympanB", XC + 52.75, 16.4 + 1.6, zp, 1.9, 3.2, 6.1, 270, "#8E2A25", "SmoothPlastic", {})
	-- grand fronton epais au centre (au-dessus de la corniche, en avant de l'attique) : base, tympan, rampants, soleil, acroteres
	local zc = -(ZW + (-3.9 - 0.5) / 2)
	SBp(spa, -1, "Sparte_FrontonBase", -44.5, 44.5, 51.43, 52.7, -3.9, -0.5, C.pierre, "Sandstone", {})
	local yb2, H = 52.65, 11
	WG(spa, "Sparte_TympanA", XC - 22.25, yb2 + H / 2, -(ZW - 2.05), 2.9, H, 44, 90, "#8E2A25", "SmoothPlastic", {})
	WG(spa, "Sparte_TympanB", XC + 22.25, yb2 + H / 2, -(ZW - 2.05), 2.9, H, 44, 270, "#8E2A25", "SmoothPlastic", {})
	rampant(spa, "Sparte_RampantA", XC - 44.8, yb2 + 0.05, XC, yb2 + H + 0.05, zc, 1.5, 3.8, C.pierre, "Sandstone", {})
	rampant(spa, "Sparte_RampantB", XC, yb2 + H + 0.05, XC + 44.8, yb2 + 0.05, zc, 1.5, 3.8, C.pierre, "Sandstone", {})
	disc(spa, "Sparte_Soleil", CFrame.new(XC, yb2 + 4.6, -(ZW - 3.75)), 9, 0.4, "#A8731E", "Metal")
	for i, p in { { 0, yb2 + H + 1.7 }, { -43.2, yb2 + 1.5 }, { 43.2, yb2 + 1.5 } } do
		mk(spa, "Sparte_Acrotere" .. i, "Block", CFrame.new(XC + p[1], p[2], zc) * CFrame.Angles(0, 0, rad(45)), Vector3.new(2.6, 2.6, 2.2), "#A8731E", "Metal", {})
	end
end

-- ===================================================================================================================================================================
-- 2. RUE : bandes bleues, trottoir de 10 en dalles, bordure en gradin
-- ===================================================================================================================================================================
local rueF = fold("Rue")
local function buildRue()
	-- 2 bandes bleues de 4 de large a |z| 25,5 a 29,5 (au bord de l'allee centrale) : 4 lattes minces chacune, hauteurs decalees de 0,035
	for _, sg in { -1, 1 } do
		for i = 0, 3 do
			local za, zb = 25.5 + i, 26.5 + i
			if sg < 0 then za, zb = -zb, -za end
			local top = (i % 2 == 0) and 0.20 or 0.235
			WB(rueF, ("Bande_%s_%d"):format(sg < 0 and "S" or "N", i), XR0, XR1, 0.0, top, za, zb, (i % 2 == 0) and C.bleu or C.bleu2, "SmoothPlastic", { q = false })
		end
	end
	-- gradin (2 marches basses) et dalles de 10 de large, de chaque cote
	for _, sg in { -1, 1 } do
		local function Z(a, b) if sg > 0 then return a, b else return -b, -a end end
		local nm = sg < 0 and "S" or "N"
		local za, zb = Z(65.5, 66.7)
		WB(rueF, "Gradin1_" .. nm, XR0, XR1, 0.07, 0.39, za, zb, "#C9BDA6", "Limestone", { q = false })
		za, zb = Z(66.7, 67.9)
		WB(rueF, "Gradin2_" .. nm, XR0, XR1, 0.07, 0.335, za, zb, "#D2C6AF", "Limestone", { q = false })
		local n = 20
		local p = (XR1 - XR0) / n
		za, zb = Z(68.1, 78.1)
		for i = 0, n - 1 do
			WB(rueF, ("Dalle_%s_%02d"):format(nm, i), XR0 + i * p + 0.15, XR0 + (i + 1) * p - 0.15, 0.07, (i % 2 == 0) and 0.285 or 0.315, za, zb, (i % 2 == 0) and "#D9CDB8" or "#CFC3AC", "Limestone", { q = false })
		end
	end
end

-- ===================================================================================================================================================================
-- 3. GRAPPES E (statue) et F (colonnes cassees)
-- ===================================================================================================================================================================
local grapE, grapF
local function buildGrappeE()
	local g = fold("Grappe_E_Statue")
	grapE = g
	local xs, zs = 2075, -48
	local cf0 = CFrame.new(xs, 0, zs) * CFrame.Angles(0, rad(8), 0)
	LB(g, "Socle1", cf0, 0, 0.62, 0, 11, 1.2, 11, C.marbre2, "Marble", OV)
	prism(g, "Socle2", cf0, 0, 0, 1.1, 5.0, 8.4, 8, C.marbre, "Marble", 0.03, OV)
	LB(g, "Socle3", cf0, 0, 5.35, 0, 9.4, 0.7, 9.4, C.marbre2, "Marble", OV)
	prism(g, "Robe1", cf0, 0, 0, 5.6, 14.8, 6.4, 8, C.marbre, "Marble", 0.03)
	mk(g, "Ceinture", "Block", cf0 * CFrame.new(0, 14.9, 0) * CFrame.Angles(0, rad(45), 0), Vector3.new(5.9, 1.0, 5.9), C.bleu, "SmoothPlastic")
	prism(g, "Robe2", cf0, 0, 0, 14.7, 22.2, 5.0, 8, C.marbre2, "Marble", 0.03)
	prism(g, "Torse", cf0, 0, 0, 22.1, 27.0, 4.6, 8, C.marbre, "Marble", 0.03)
	LB(g, "Epaules", cf0, 0, 27.5, 0, 7.6, 1.3, 3.6, C.marbre2, "Marble")
	LB(g, "BrasG", cf0, -3.7, 22.5, 0.2, 1.3, 7.4, 1.5, C.marbre, "Marble")
	LB(g, "BrasD", cf0, 3.7, 22.5, 0.2, 1.3, 7.4, 1.5, C.marbre, "Marble")
	LB(g, "AvantBras", cf0, 4.6, 22.0, 0.4, 2.2, 0.9, 1.0, C.marbre, "Marble")
	LB(g, "Cou", cf0, 0, 28.6, 0, 1.7, 1.2, 1.7, C.marbre, "Marble")
	prism(g, "Tete", cf0, 0, 0, 29.1, 32.4, 3.4, 8, C.marbre, "Marble", 0.03)
	LB(g, "Casque", cf0, 0, 32.85, 0, 3.9, 1.1, 3.9, C.dore, "Metal")
	LW(g, "Cimier", cf0, 0, 34.5, 0, 0.9, 2.2, 4.6, 180, C.terre, "Slate")
	LB(g, "Lance", cf0, 5.4, 21.85, 0.4, 0.5, 32.3, 0.5, "#6B4A2A", "Wood")
	LW(g, "LancePointe", cf0, 5.4, 39.1, 0.4, 0.5, 2.2, 1.1, 90, C.dore, "Metal")
	disc(g, "BouclierBord", cf0 * CFrame.new(-6.2, 15.0, 3.7), 8.2, 0.5, C.dore, "Metal")
	disc(g, "Bouclier", cf0 * CFrame.new(-6.2, 15.0, 4.1), 6.6, 0.5, C.bleu, "SmoothPlastic")
	-- 3 amphores de 6 : 2 debout, 1 couchee
	amphora(g, "Amph1", CFrame.new(xs + 10, 0, zs + 4) * CFrame.Angles(0, rad(20), 0), 0.9, C.terre, C.noir)
	amphora(g, "Amph2", CFrame.new(xs - 9, 0, zs + 6.5) * CFrame.Angles(0, rad(58), 0), 0.9, C.noir, C.terre)
	amphora(g, "Amph3", CFrame.new(xs + 4, 1.4, zs - 11) * CFrame.Angles(0, rad(33), rad(87)), 0.9, C.terre2, C.noir)
end
local function buildGrappeF()
	local g = fold("Grappe_F_Colonnes")
	grapF = g
	local xs, zs = 2306, 38
	local cf0 = CFrame.new(xs, 0, zs) * CFrame.Angles(0, rad(-12), 0)
	LB(g, "Stylobate1", cf0, 0, 0.47, 0, 16, 0.9, 10.4, C.marbre2, "Marble", OV)
	LB(g, "Stylobate2", cf0, 0, 1.12, 0, 13.2, 0.7, 8.0, C.marbre, "Marble", OV)
	colonne(g, "ColonneA", cf0, -3.2, 0.5, 1.4, 3.6, 15, C.marbre, C.marbre2, 90)
	colonne(g, "ColonneB", cf0, 3.4, -0.6, 1.4, 3.6, 13, C.marbre, C.marbre2, 270)
	-- tambours couches et chapiteau tombe, devant les marches
	local cd = cf0 * CFrame.new(-1.0, 1.9, -8.6) * CFrame.Angles(0, rad(25), rad(90))
	prism(g, "Tambour1", cd, 0, 0, -2.4, 2.4, 3.4, 8, C.marbre, "Marble", 0.03)
	local cd2 = cf0 * CFrame.new(5.2, 1.7, -9.8) * CFrame.Angles(0, rad(-18), rad(90))
	prism(g, "Tambour2", cd2, 0, 0, -1.8, 1.8, 3.4, 8, C.marbre2, "Marble", 0.03)
	LB(g, "ChapiteauTombe", cf0 * CFrame.Angles(0, rad(33), 0), -5.4, 0.85, -7.6, 5.4, 1.0, 5.4, C.marbre2, "Marble")
	mk(g, "ChapiteauTombeB", "Block", cf0 * CFrame.new(-5.4, 1.4, -7.6) * CFrame.Angles(0, rad(78), 0), Vector3.new(4.1, 1.1, 4.1), C.marbre, "Marble")
	for i, p in { { -8.4, -6.2, 15, 4.2 }, { 8.6, 5.6, 11, 3.6 } } do
		local w = (cf0 * CFrame.new(p[1], 0, p[2])).Position
		cypres(g, "Cypres" .. i, w.X, w.Z, p[3], p[4])
	end
end

-- ===================================================================================================================================================================
-- 4. COTES : 3 gabarits de temples (repere local : face avant vers -Z, base a y 0) et collines ocre en 2 etages
-- ===================================================================================================================================================================
local cotF = fold("Cotes")
-- T1 : temple tetrastyle a fronton
local function T1(nm, cf0, sc, pal)
	local esp, d, colH, D = 6.4 * sc, 2.5 * sc, 13 * sc, 15 * sc
	local W = 3 * esp
	for i = 0, 2 do
		LB(cotF, nm .. "_Marche" .. i, cf0, 0, 0.395 + 0.65 * i, 0, W + 8.6 - 2.4 * i, 0.75, D + 5.6 - 2.4 * i, (i % 2 == 0) and C.marbre2 or C.marbre, "Marble", OV)
	end
	local yb = 1.97
	local zf = -D / 2 + 1.2
	for i = 0, 3 do colonneM(cotF, nm .. "_C" .. i, cf0, -W / 2 + i * esp, zf, yb, d, colH, C.marbre, C.marbre2) end
	LB(cotF, nm .. "_Cella", cf0, 0, yb + colH / 2 - 0.1, 1.6, W - esp * 0.5, colH - 0.2, D - 3.8, C.marbre2, "Marble", OV)
	local yt = yb + colH
	LB(cotF, nm .. "_Archi", cf0, 0, yt + 0.8, zf, W + 3.0, 1.8, d * 1.6 + 0.4, C.marbre2, "Marble")
	LB(cotF, nm .. "_Frise", cf0, 0, yt + 2.5, zf, W + 2.6, 1.2, d * 1.4, pal[1], "SmoothPlastic")
	LB(cotF, nm .. "_Corniche", cf0, 0, yt + 3.55, zf, W + 4.4, 0.9, d * 2.0 + 0.8, C.marbre2, "Marble")
	local half = (W + 4.4) / 2
	local ph = half * 0.3
	LW(cotF, nm .. "_TympanA", cf0, -half / 2, yt + 4.0 + ph / 2, zf, d * 1.4, ph, half, 90, pal[1], "SmoothPlastic")
	LW(cotF, nm .. "_TympanB", cf0, half / 2, yt + 4.0 + ph / 2, zf, d * 1.4, ph, half, 270, pal[1], "SmoothPlastic")
	LW(cotF, nm .. "_ToitA", cf0, -half / 2, yt + 3.8 + ph * 0.45, zf + (D - 3) / 2 + d * 0.7, D - 3, ph * 0.9, half, 90, pal[2], "Slate")
	LW(cotF, nm .. "_ToitB", cf0, half / 2, yt + 3.8 + ph * 0.45, zf + (D - 3) / 2 + d * 0.7, D - 3, ph * 0.9, half, 270, pal[2], "Slate")
	mk(cotF, nm .. "_Acrotere", "Block", cf0 * CFrame.new(0, yt + 4.0 + ph + 0.8, zf) * CFrame.Angles(0, 0, rad(45)), Vector3.new(1.7, 1.7, 1.2), C.dore, "Metal")
end
-- T2 : tholos a 6 colonnes, entablement a 6 pans, toit a facettes
local function T2(nm, cf0, sc, pal)
	local R, d, colH = 8.4 * sc, 2.3 * sc, 12.5 * sc
	prism(cotF, nm .. "_Base0", cf0, 0, 0, 0.02, 0.8, 2 * R + 6.6, 8, C.marbre2, "Marble", 0.03, OV)
	prism(cotF, nm .. "_Base1", cf0, 0, 0, 0.75, 1.5, 2 * R + 4.2, 8, C.marbre, "Marble", 0.03, OV)
	local yb = 1.42
	for k = 0, 5 do
		local a = rad(60 * k)
		colonneM(cotF, nm .. "_C" .. k, cf0, R * math.cos(a), R * math.sin(a), yb, d, colH, C.marbre, C.marbre2)
	end
	prism(cotF, nm .. "_Cella", cf0, 0, 0, yb, yb + colH - 0.9, R * 1.05, 8, C.marbre2, "Marble", 0.03, OV)
	local yt = yb + colH
	local Rm = R * math.cos(rad(30))
	for k = 0, 5 do
		local am = rad(60 * k + 30)
		mk(cotF, nm .. "_Archi" .. k, "Block", cf0 * CFrame.new(Rm * math.cos(am), yt + 0.8, Rm * math.sin(am)) * CFrame.Angles(0, -(am + math.pi / 2), 0), Vector3.new(R + 2.0, 1.7, d * 1.5), (k % 2 == 0) and C.marbre2 or C.marbre, "Marble")
		mk(cotF, nm .. "_Frise" .. k, "Block", cf0 * CFrame.new((Rm + 0.05) * math.cos(am), yt + 2.3, (Rm + 0.05) * math.sin(am)) * CFrame.Angles(0, -(am + math.pi / 2), 0), Vector3.new(R + 1.6, 1.1, d * 1.3), pal[1], "SmoothPlastic")
	end
	local c = cf0.Position
	frustum(cotF, nm .. "_Toit", c.X, c.Z, 2 * R + 2.4, 2 * R + 2.4, 2.2, 2.2, yt + 2.8, 6.5 * sc, pal[2], "Slate", OV)
	mk(cotF, nm .. "_Fleuron", "Block", CFrame.new(c.X, yt + 2.8 + 6.5 * sc + 0.8, c.Z) * CFrame.Angles(0, rad(45), 0), Vector3.new(1.6, 1.6, 1.6), C.dore, "Metal")
end
-- T3 : tresor a antes (murs, 2 colonnes entre 2 antes, fronton bas, toit)
local function T3(nm, cf0, sc, pal)
	local W, D, H = 14 * sc, 13 * sc, 11 * sc
	for i = 0, 1 do
		LB(cotF, nm .. "_Marche" .. i, cf0, 0, 0.395 + 0.65 * i, 0, W + 6.2 - 2.4 * i, 0.75, D + 5.2 - 2.4 * i, (i % 2 == 0) and C.marbre2 or C.marbre, "Marble", OV)
	end
	local yb = 1.32
	local zf = -D / 2 + 1.0
	LB(cotF, nm .. "_MurFond", cf0, 0, yb + H / 2 + 0.025, D / 2 - 0.9, W - 0.4, H - 0.45, 1.8, C.marbre2, "Marble", OV)
	for _, s in { -1, 1 } do
		LB(cotF, nm .. "_Mur" .. s, cf0, s * (W / 2 - 0.9), yb + H / 2, -0.175, 1.8, H, D - 0.35, C.marbre2, "Marble", OV)
		LB(cotF, nm .. "_Ante" .. s, cf0, s * (W / 2 - 0.95), yb + H / 2 + 0.2, zf, 2.4, H - 0.1, 2.4, C.marbre, "Marble")
	end
	LB(cotF, nm .. "_Porte", cf0, 0, yb + H * 0.3 + 0.2, -D / 2 + 2.6, 2.8 * sc, H * 0.6 - 0.3, 0.5, C.noir, "SmoothPlastic")
	for i, lx in { -3.2 * sc, 3.2 * sc } do colonneM(cotF, nm .. "_C" .. i, cf0, lx, zf, yb, 2.2 * sc, H, C.marbre, C.marbre2) end
	local yt = yb + H
	LB(cotF, nm .. "_Archi", cf0, 0, yt + 0.8, zf, W + 0.6, 1.7, 2.8, C.marbre2, "Marble")
	LB(cotF, nm .. "_Frise", cf0, 0, yt + 2.3, zf, W + 0.2, 1.1, 2.4, pal[1], "SmoothPlastic")
	local half = (W + 1.4) / 2
	local ph = half * 0.28
	LW(cotF, nm .. "_TympanA", cf0, -half / 2, yt + 2.85 + ph / 2, zf, 2.2, ph, half, 90, pal[1], "SmoothPlastic")
	LW(cotF, nm .. "_TympanB", cf0, half / 2, yt + 2.85 + ph / 2, zf, 2.2, ph, half, 270, pal[1], "SmoothPlastic")
	LW(cotF, nm .. "_ToitA", cf0, -half / 2, yt + 2.7 + ph * 0.45, zf + (D - 2) / 2 + 1.1, D - 2, ph * 0.9, half, 90, pal[2], "Slate")
	LW(cotF, nm .. "_ToitB", cf0, half / 2, yt + 2.7 + ph * 0.45, zf + (D - 2) / 2 + 1.1, D - 2, ph * 0.9, half, 270, pal[2], "Slate")
	mk(cotF, nm .. "_Acrotere", "Block", cf0 * CFrame.new(0, yt + 2.85 + ph + 0.8, zf) * CFrame.Angles(0, 0, rad(45)), Vector3.new(1.5, 1.5, 1.1), C.dore, "Metal")
end
-- colline ocre a facettes en 2 etages
local function colline(nm, cx, cz, w, d, h, c1, c2)
	local OB = { ov = true, q = false }
	frustum(cotF, nm .. "_A", cx, cz, w, d, w * 0.58, d * 0.55, 0, h * 0.6, c1, "Slate", OB)
	frustum(cotF, nm .. "_B", cx, cz, w * 0.5, d * 0.46, w * 0.16, d * 0.14, h * 0.6 - 0.15, h * 0.4 + 0.15, c2, "Slate", OB)
end
local function buildCotes()
	local pals = {
		{ C.bleu, C.terre }, { "#1F5F8B", C.terre2 }, { C.terre, "#B5582F" }, { C.bleu, "#B5582F" },
	}
	local function gab(kind, nm, x, z, sc, yaw, pal) -- yaw 0 : face avant vers -Z (cote Nord) ; 180 : cote Sud
		local cf0 = CFrame.new(x, 0, z) * CFrame.Angles(0, rad(yaw), 0)
		if kind == 1 then T1(nm, cf0, sc, pal) elseif kind == 2 then T2(nm, cf0, sc, pal) else T3(nm, cf0, sc, pal) end
	end
	gab(1, "TempleN1", 1978, 160, 1.0, 0, pals[1])
	gab(2, "TempleN2", 2058, 166, 1.1, 0, pals[2])
	gab(3, "TempleN3", 2328, 160, 1.1, 0, pals[3])
	gab(1, "TempleN4", 2410, 170, 0.95, 0, pals[4])
	gab(2, "TempleS1", 1982, -162, 1.0, 180, pals[3])
	gab(3, "TempleS2", 2062, -158, 1.15, 180, pals[1])
	gab(1, "TempleS3", 2332, -166, 1.05, 180, pals[2])
	gab(2, "TempleS4", 2412, -160, 0.95, 180, pals[4])
	-- collines : celles qui sont derriere les magasins (x 2095 a 2310) sont reculees pour ne pas entrer dans leur masse (fond a z 281)
	colline("ColN1", 2000, 268, 112, 100, 48, C.ocre, C.ocre2)
	colline("ColN2", 2150, 352, 120, 100, 74, C.ocre2, C.ocre)
	colline("ColN3", 2262, 352, 116, 100, 60, C.ocre, C.ocre2)
	colline("ColN4", 2406, 268, 104, 98, 70, C.ocre2, C.ocre)
	colline("ColS1", 1998, -268, 108, 96, 56, C.ocre2, C.ocre)
	colline("ColS2", 2126, -352, 116, 100, 66, C.ocre, C.ocre2)
	colline("ColS3", 2258, -352, 124, 104, 78, C.ocre2, C.ocre)
	colline("ColS4", 2380, -268, 112, 100, 52, C.ocre, C.ocre2)
end

-- ===================================================================================================================================================================
-- CONSTRUCTION
-- ===================================================================================================================================================================
pavillon(-1); pavillon(1)
buildSparte()
buildRue()
buildGrappeE()
buildGrappeF()
buildCotes()

local function aabb(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz
end
-- volume d'une salle : la boite de `Bounds` du magasin, elargie de 2 sur les cotes, le fond et le haut (pas devant, pas dessous)
local function volumeSalle(model)
	local b = model and model:FindFirstChild("Bounds")
	if not b then return nil end
	local x0, x1, y0, y1, z0, z1 = aabb(b)
	if (z0 + z1) / 2 > 0 then z1 += 2 else z0 -= 2 end
	return { x0 - 2, x1 + 2, y0, y1 + 2, z0, z1 }
end
local function dansVolume(p, v)
	local a, b, c, d, e, g = aabb(p)
	return a < v[2] and b > v[1] and c < v[4] and d > v[3] and e < v[6] and g > v[5]
end
-- couleurs a changer et pieces a ranger (appliques seulement a l'ecriture)
local recol, retrait = {}, {}
local retSet = {}
local function orig2(p) local o = p:GetAttribute("Color02"); return o or p.Color end
local function planifier()
	local nc, ns = Color3.fromHex("#C9B48A"), Color3.fromHex("#A58F66")  -- bases de zone6_02
	local nb, nd = Color3.fromHex("#D9CDB8"), Color3.fromHex("#BFB299")  -- nouvelle pierre
	local sol = zone:FindFirstChild("Sol")
	local nSol = 0
	if sol then
		for _, p in sol:GetChildren() do
			if not p:IsA("BasePart") or protege(p) then continue end
			local ix, iz = p.Name:match("^Dalle_(%d%d)_(%d)$")
			if ix then
				local par = (tonumber(ix) + tonumber(iz)) % 2 == 0
				local o = orig2(p)
				local b0, b1 = par and nc or ns, par and nb or nd
				recol[#recol + 1] = { p, o, Color3.new(math.clamp(b1.R + (o.R - b0.R), 0, 1), math.clamp(b1.G + (o.G - b0.G), 0, 1), math.clamp(b1.B + (o.B - b0.B), 0, 1)) }
				nSol += 1
			end
		end
	end
	local tr = zone:FindFirstChild("Transition")
	if tr then
		local q = { nb.R / nc.R, nb.G / nc.G, nb.B / nc.B }
		for _, p in tr:GetChildren() do
			local ix, iz = p.Name:match("^Fondu_(%d+)_(%d+)$")
			if ix and p:IsA("BasePart") and not protege(p) then
				local zm = -120 + tonumber(iz) * 16 + 8
				if math.abs(zm) < 64 then
					local o = orig2(p)
					local t = (tonumber(ix) * 4 + 2) / 28
					t = t * t * (3 - 2 * t)
					recol[#recol + 1] = { p, o, Color3.new(math.clamp(o.R * (1 + t * (q[1] - 1)), 0, 1), math.clamp(o.G * (1 + t * (q[2] - 1)), 0, 1), math.clamp(o.B * (1 + t * (q[3] - 1)), 0, 1)) }
				end
			end
		end
		for _, p in tr:GetChildren() do
			if p.Name:match("^Brisee[23]_") and not protege(p) and not aTag(p) then retrait[#retrait + 1] = { p, "Transition" } end
		end
	end
	local sky = zone:FindFirstChild("Skyline")
	if sky then
		local vols = {}
		for _, nm in { "STORE_Z6_Olympus", "STORE_Z6_Sparte" } do
			local v = volumeSalle(zone:FindFirstChild(nm))
			if v then vols[#vols + 1] = v end
		end
		local nVol, deja = 0, {}
		for _, p in sky:GetChildren() do
			if (p.Name:match("^Maison_") or p.Name:match("^Colline[NS]%d")) and not protege(p) and not aTag(p) then retrait[#retrait + 1] = { p, "Skyline" }; deja[p] = true end
		end
		-- toute piece de la Skyline (CanQuery vrai ou faux) dont la boite entre dans une salle est rangee aussi (rochers Roche4, Roche5 ; collines qui mordent les angles)
		for _, p in sky:GetDescendants() do
			if p:IsA("BasePart") and not deja[p] and not protege(p) and not aTag(p) then
				for _, v in vols do
					if dansVolume(p, v) then retrait[#retrait + 1] = { p, "Skyline" }; deja[p] = true; nVol += 1; note("  rangee (dans une salle) : " .. p.Name); break end
				end
			end
		end
		note(("Skyline : %d piece(s) en plus rangee(s) parce que leur boite entre dans le volume d'une salle."):format(nVol))
	end
	for _, t in retrait do retSet[t[1]] = true end
	note(("planifie : %d dalle(s) de chaussee et fondu recolores, %d piece(s) rangee(s) (maisons, collines grises, 2 groupes de colonnes brisees)."):format(#recol, #retrait))
end
planifier()
note(("construit : %d pieces ajoutees dans %s."):format(#REG, TMP))

-- ===================================================================================================================================================================
-- CONTROLES
-- ===================================================================================================================================================================
local problemes = 0
local function bad(s) problemes += 1; note("  ! " .. s) end
note("-- controles --")
local STORES = {
	{ key = "Olympus", sg = 1, model = zone:FindFirstChild("STORE_Z6_Olympus"), mine = oly },
	{ key = "Sparte", sg = -1, model = zone:FindFirstChild("STORE_Z6_Sparte"), mine = spa },
}
local function exclus() -- ce qui sera range ou remplace ne compte pas dans les controles
	local ex = {}
	if oldR then ex[#ex + 1] = oldR end
	for p in retSet do ex[#ex + 1] = p end
	return ex
end

-- C1. budget, scripts, Highlight, lumieres, triangles par facade de magasin (existant compris)
do
	local scripts, hl, lights = 0, 0, 0
	for _, d in root:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then hl += 1 end
		if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then lights += 1 end
	end
	local function tri(p) if p:IsA("WedgePart") then return 8 elseif p:IsA("CornerWedgePart") then return 6 elseif p:IsA("Part") and p.Shape == Enum.PartType.Cylinder then return 48 elseif p:IsA("Part") and p.Shape == Enum.PartType.Ball then return 160 end return 12 end
	local parts = {}
	for _, d in root:GetDescendants() do if d:IsA("BasePart") then parts[#parts + 1] = d end end
	note(("C1. %d pieces ajoutees (%d au plus) ; Script %d, Highlight %d, lumiere %d (0 attendu) ; %d pieces rangees."):format(#REG, MAX_PIECES, scripts, hl, lights, #retrait))
	if #REG > MAX_PIECES or scripts > 0 or hl > 0 or lights > 0 then bad("budget de pieces, script, Highlight ou lumiere") end
	for _, st in STORES do
		if not st.model then continue end
		local t0 = 0
		for _, nm in { "Facade", "Roof" } do
			local fo = st.model:FindFirstChild(nm)
			if fo then for _, d in fo:GetDescendants() do if d:IsA("BasePart") then t0 += tri(d) end end end
		end
		local t1 = 0
		for _, d in st.mine:GetDescendants() do if d:IsA("BasePart") then t1 += tri(d) end end
		note(("    %s : ~%d tri existants (facade + toit) + ~%d tri ajoutes = ~%d (12 000 au plus)."):format(st.key, t0, t1, t0 + t1))
		if t0 + t1 > 12000 then bad(st.key .. " : budget de triangles de facade depasse") end
	end
end

-- C2. emprise : rien au-dela de x 2468 ni avant 1938
do
	local hors, xmax, xmin = 0, -1, 1e9
	for _, r in REG do
		local a, b = aabb(r.p)
		xmax = math.max(xmax, b); xmin = math.min(xmin, a)
		if b > X1 + 0.001 or a < X0 then hors += 1 end
	end
	note(("C2. x des pieces ajoutees : %s a %s (1938 a 2468) ; %d piece(s) hors emprise (0 attendu)."):format(f(xmin), f(xmax), hors))
	if hors > 0 then bad("pieces hors emprise") end
end

-- C3. contrat des magasins : signature avant (maintenant) et apres l'ecriture ; aucune piece protegee dans nos listes
local function signature()
	local sig = {}
	for _, st in { { "Olympus", zone:FindFirstChild("STORE_Z6_Olympus") }, { "Sparte", zone:FindFirstChild("STORE_Z6_Sparte") } } do
		local m = st[2]
		if not m then sig[#sig + 1] = st[1] .. ":ABSENT"; continue end
		local parts = { st[1], Tags:HasTag(m, "NPCStore") and "tag" or "SANS_TAG", tostring(m:GetAttribute("Zone")) }
		for _, nm in { "Window", "Shutter", "Door", "Bounds", "SignPart", "Floor" } do
			local o = m:FindFirstChild(nm, true)
			if not o then parts[#parts + 1] = nm .. "=ABSENT"
			elseif o:IsA("BasePart") then parts[#parts + 1] = ("%s=%.2f,%.2f,%.2f/%.2f,%.2f,%.2f"):format(nm, o.Position.X, o.Position.Y, o.Position.Z, o.Size.X, o.Size.Y, o.Size.Z)
			else parts[#parts + 1] = nm .. "=" .. o.ClassName end
		end
		local wf = m:FindFirstChild("WindowFractured", true)
		local ns = 0
		if wf then for _, d in wf:GetDescendants() do if d.Name:match("^Shard_%d%d$") then ns += 1 end end end
		parts[#parts + 1] = "Shard=" .. ns
		local fl = m:FindFirstChild("Floor", true)
		local nsl = 0
		if fl then for i = 1, 10 do if fl:FindFirstChild(("ShelfSlot_%02d"):format(i)) then nsl += 1 end end end
		parts[#parts + 1] = "ShelfSlot=" .. nsl
		parts[#parts + 1] = "GuardSpawn=" .. (m:FindFirstChild("GuardSpawn", true) and "ok" or "ABSENT")
		sig[#sig + 1] = table.concat(parts, " ")
	end
	local fo = zone:FindFirstChild("Fond")
	local nw, cf = r02:FindFirstChild("NextZoneWall"), fo and fo:FindFirstChild("Collision_Fin")
	sig[#sig + 1] = nw and ("NextZoneWall %.2f %.2f %.2f"):format(nw.Position.X, nw.Size.Y, nw.Size.Z) or "NextZoneWall ABSENT"
	sig[#sig + 1] = cf and ("Collision_Fin %.2f %.2f"):format(cf.Position.X, cf.Size.X) or "Collision_Fin absent"
	return table.concat(sig, "\n")
end
local sigAvant = signature()
do
	local touche = 0
	for _, t in recol do if protege(t[1]) then touche += 1 end end
	for _, t in retrait do if protege(t[1]) or t[1].Name == "NextZoneWall" or t[1].Name == "Collision_Fin" then touche += 1 end end
	local manque = sigAvant:find("ABSENT") or sigAvant:find("SANS_TAG")
	note(("C3. %d element(s) du contrat dans nos listes de changements (0 attendu) ; contrat avant : %s."):format(touche, manque and "MANQUE QUELQUE CHOSE" or "complet (Window, WindowFractured + 40 Shard, Shutter, Door, Bounds, 10 ShelfSlot, GuardSpawn, SignPart, Floor, tag NPCStore)"))
	if touche > 0 or manque then bad("contrat touche ou absent") end
end

-- C4. 12 studs libres devant chaque vitre + rayons de la rue vers la vitre et vers les ShelfSlot (meme protocole que zone6_02)
for _, st in STORES do
	local sg = st.sg
	if not st.model then continue end
	local da, db = ZW - 12, ZW + PLAN
	local zlo, zhi = sg * da, sg * db
	if zlo > zhi then zlo, zhi = zhi, zlo end
	local vx0, vx1, vy0, vy1 = XC - 38.485, XC + 38.485, 1.037, 35.037
	local dedans = 0
	for _, r in REG do
		local a, b, c, d2, e, g = aabb(r.p)
		if a < vx1 - 0.001 and b > vx0 + 0.001 and c < vy1 - 0.001 and d2 > vy0 + 0.001 and e < zhi - 0.001 and g > zlo + 0.001 then dedans += 1 end
	end
	note(("C4. %s : %d piece(s) ajoutee(s) dans les 12 studs devant la vitre (0 attendu)."):format(st.key, dedans))
	if dedans > 0 then bad(st.key .. " : quelque chose devant la vitre") end
	local ex = exclus()
	for _, nm in { "Window", "WindowFractured", "Shutter", "Bounds", "SignPart" } do
		local o = st.model:FindFirstChild(nm)
		if o then ex[#ex + 1] = o end
	end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = ex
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
	-- C4c : rayons de la rue vers les 10 ShelfSlot ; un arret DANS la salle (au-dela du plan de la vitre) vient du mobilier interieur (map029) : info, pas un defaut de la rue
	local valid, blocked, sansVue = 0, 0, {}
	local nInt, nomsRue, nomsInt, vusN = 0, {}, {}, {}
	local floor = st.model:FindFirstChild("Floor")
	for i = 1, 10 do
		local att = floor and floor:FindFirstChild(("ShelfSlot_%02d"):format(i))
		if not att then
			sansVue[#sansVue + 1] = ("ShelfSlot_%02d(absent)"):format(i)
			continue
		end
		local tgt = att.WorldPosition + Vector3.new(0, 1, 0)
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
					if r then
						local dans = math.abs(r.Position.Z) > ZW + 0.5
						local nm = r.Instance:GetFullName()
						if dans then nInt += 1; if not vusN[nm] and #nomsInt < 5 then vusN[nm] = true; nomsInt[#nomsInt + 1] = nm end
						else blocked += 1; bl += 1; if not vusN[nm] and #nomsRue < 5 then vusN[nm] = true; nomsRue[#nomsRue + 1] = nm end end
					end
				end
			end
		end
		if vues == 0 or bl == vues then sansVue[#sansVue + 1] = ("ShelfSlot_%02d"):format(i) end
	end
	if #nomsRue > 0 then note("   arretes dans la rue par : " .. table.concat(nomsRue, " ; ")) end
	if nInt > 0 then note(("   (info) %d rayon(s) arrete(s) dans la salle, par le mobilier interieur : %s"):format(nInt, table.concat(nomsInt, " ; "))) end
	note(("C4c. %s : %d rayons de la rue vers les 10 ShelfSlot, %d arretes dans la rue ; sans aucune vue : %s (aucun attendu)."):format(st.key, valid, blocked, #sansVue > 0 and table.concat(sansVue, " ") or "aucun"))
	if blocked > 0 or #sansVue > 0 then bad(st.key .. " : rayons vers les ShelfSlot arretes") end
end

-- C5. z-fighting (faces de meme sens a moins de 0,02 qui se recouvrent) et chevauchements : nos blocs entre eux, puis contre ceux de Zone_6 (sans ce qui sera range ni notre ancien dossier)
do
	local function aligned(cf)
		local function ax(v) return (math.abs(v.X) > 0.9999 or math.abs(v.Y) > 0.9999 or math.abs(v.Z) > 0.9999) end
		return ax(cf.RightVector) and ax(cf.UpVector) and ax(cf.LookVector)
	end
	local function bloc(p, ov)
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and aligned(p.CFrame) and p.Transparency < 1 then
			local a, b, c, d, e, g = aabb(p)
			return { p = p, a, b, c, d, e, g, ov = ov }
		end
		return nil
	end
	local mine = {}
	for _, r in REG do local B = bloc(r.p, r.ov); if B then mine[#mine + 1] = B end end
	local zf, ch = {}, {}
	local function pair(A, B, live)
		local ov = {}
		for k = 0, 2 do ov[k] = math.min(A[k * 2 + 2], B[k * 2 + 2]) - math.max(A[k * 2 + 1], B[k * 2 + 1]) end
		if ov[0] > 0.3 and ov[1] > 0.3 and ov[2] > 0.3 and not A.ov and not B.ov and not live then
			local sa, sb = A.p.Size, B.p.Size
			if math.min(sa.X, sa.Y, sa.Z) >= 1.5 and math.min(sb.X, sb.Y, sb.Z) >= 1.5 then ch[#ch + 1] = A.p:GetFullName() .. " <> " .. B.p:GetFullName() end
		end
		for k = 0, 2 do
			local o1, o2 = ov[(k + 1) % 3], ov[(k + 2) % 3]
			if o1 > 0.05 and o2 > 0.05 and ov[k] > -ECART then
				local mn = math.abs(A[k * 2 + 1] - B[k * 2 + 1]) < ECART and not (k == 1 and math.abs(A[3]) < 0.01 and math.abs(B[3]) < 0.01)
				local mx = math.abs(A[k * 2 + 2] - B[k * 2 + 2]) < ECART
				if mn or mx then zf[#zf + 1] = A.p:GetFullName() .. " ~ " .. B.p:GetFullName() end
			end
		end
	end
	for i = 1, #mine do for j = i + 1, #mine do pair(mine[i], mine[j], false) end end
	local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Include; op.FilterDescendantsInstances = { zone }
	local vus, nLive = {}, 0
	for _, A in mine do
		local hits = workspace:GetPartBoundsInBox(CFrame.new((A[1] + A[2]) / 2, (A[3] + A[4]) / 2, (A[5] + A[6]) / 2), Vector3.new(A[2] - A[1] + 0.2, A[4] - A[3] + 0.2, A[6] - A[5] + 0.2), op)
		for _, h in hits do
			if (oldR and h:IsDescendantOf(oldR)) or retSet[h] then continue end
			if vus[h] == nil then
				vus[h] = bloc(h, true) or false
				if vus[h] then nLive += 1 end
			end
			if vus[h] then pair(A, vus[h], true) end
		end
	end
	note(("C5. %d blocs alignes a nous + %d blocs de Zone_6 au contact : %d paire(s) a moins de %s de z-fighting (0 attendu) %s ; %d chevauchement(s) net(s) (0 attendu) %s."):format(
		#mine, nLive, #zf, tostring(ECART), table.concat(zf, " | ", 1, math.min(#zf, 4)), #ch, table.concat(ch, " | ", 1, math.min(#ch, 4))))
	if #zf > 0 or #ch > 0 then bad("z-fighting ou chevauchement : voir la liste ci-dessus") end
end

-- C6. rien en travers de l'axe de la rue : rayons le long de x dans l'allee (|z| <= 24) contre NOS pieces seules, rien de nous a x > 2371 pour |z| < 130 ; NextZoneWall et Collision_Fin non touches
do
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = { root }
	local arretes, total = 0, 0
	for _, z in { -24, -12, 0, 12, 24 } do
		for _, y in { 1, 4, 10, 25 } do
			total += 1
			local r = workspace:Raycast(Vector3.new(X0 + 1, y, z), Vector3.new(X_FIN_RUE - 1 - X0, 0, 0), rp)
			if r then arretes += 1; note("   arrete par " .. r.Instance:GetFullName()) end
		end
	end
	local trav = 0
	for _, r in REG do
		local a, b, c, d2, e, g = aabb(r.p)
		if b > X_FIN_RUE and e < ZAXE and g > -ZAXE then trav += 1; if trav <= 3 then note("   dans l'axe apres x 2371 : " .. r.p:GetFullName()) end end
	end
	note(("C6. %d rayons le long de l'axe (|z| <= 24), %d arretes par nos pieces ; %d piece(s) de nous a x > %s dans |z| < %d (0 attendu)."):format(total, arretes, trav, f(X_FIN_RUE), ZAXE))
	if arretes > 0 or trav > 0 then bad("quelque chose en travers de l'axe de la rue") end
end

-- C7. aucune piece de Zone_6 hors du magasin (Skyline, Retouches, notre dossier compris) ne doit entrer dans le volume des Bounds d'un magasin (calcul sur les boites, sans rayon : les collines sont CanQuery false)
do
	local vols = {}
	for _, st in STORES do
		local v = volumeSalle(st.model)
		if v then vols[#vols + 1] = { st.key, v, st.model } end
	end
	local function dehors(p)
		for _, V in vols do if p:IsDescendantOf(V[3]) then return false end end
		return true
	end
	local n, vus = 0, 0
	local function test(p)
		if not p:IsA("BasePart") or not dehors(p) then return end
		for _, V in vols do
			if dansVolume(p, V[2]) then
				vus += 1
				if vus <= 40 then bad(("C7. %s entre dans la salle de %s."):format(p:GetFullName(), V[1])) else problemes += 1 end
				return
			end
		end
	end
	for _, d in zone:GetDescendants() do
		if not ((oldR and d:IsDescendantOf(oldR)) or retSet[d]) then test(d); n += 1 end
	end
	for _, r in REG do test(r.p); n += 1 end
	note(("C7. %d pieces examinees (Zone_6 sans les magasins, sans ce qui est range, + nos %d) : %d entrent dans un volume de salle (0 attendu)."):format(n, #REG, vus))
end

-- C8. grappes : sol vide d'au moins 40 autour de E et de F (a vol d'oiseau, entre emprises), hors de l'allee (|z| < 25) et hors des 12 studs devant les vitres
do
	local function bb(inst, skip)
		local x0, x1, z0, z1 = 1e9, -1e9, 1e9, -1e9
		for _, d in inst:GetDescendants() do
			if d:IsA("BasePart") and not (skip and skip[d]) then
				local a, b, _, _, e, g = aabb(d)
				x0 = math.min(x0, a); x1 = math.max(x1, b); z0 = math.min(z0, e); z1 = math.max(z1, g)
			end
		end
		return x0, x1, z0, z1
	end
	local function gap(a, b)
		local dx = math.max(a[1] - b[2], b[1] - a[2], 0)
		local dz = math.max(a[3] - b[4], b[3] - a[4], 0)
		return math.sqrt(dx * dx + dz * dz)
	end
	local autres = {}
	for _, d in zone:GetChildren() do
		if d:IsA("Folder") and d.Name:match("^Grappe_") then local x0, x1, z0, z1 = bb(d); autres[#autres + 1] = { d.Name, { x0, x1, z0, z1 } } end
	end
	for _, nm in { "D", "G" } do
		local x0, x1, z0, z1 = 1e9, -1e9, 1e9, -1e9
		for _, d in oly:GetChildren() do
			if d.Name:match(nm .. "$") then
				local a, b, _, _, e, g = aabb(d)
				x0 = math.min(x0, a); x1 = math.max(x1, b); z0 = math.min(z0, e); z1 = math.max(z1, g)
			end
		end
		autres[#autres + 1] = { "Pavillon_" .. nm, { x0, x1, z0, z1 } }
	end
	for _, G in { { "E", grapE }, { "F", grapF } } do
		local x0, x1, z0, z1 = bb(G[2])
		local mine = { x0, x1, z0, z1 }
		local mn, qui = 1e9, ""
		for _, o in autres do
			local gp = gap(mine, o[2])
			if gp < mn then mn, qui = gp, o[1] end
		end
		local libre = (z0 > 25 or z1 < -25)
		note(("C8. grappe %s : x %s a %s, z %s a %s ; plus proche voisin %s a %s (40 au moins) ; hors allee centrale : %s."):format(G[1], f(x0), f(x1), f(z0), f(z1), qui, f(mn), libre and "oui" or "NON"))
		if mn < 40 or not libre then bad("grappe " .. G[1] .. " : sol vide ou allee centrale") end
	end
end
note(("RESULTAT DES CONTROLES : %d probleme(s)."):format(problemes))

if DRY_RUN then
	root:Destroy()
	note("[Z6 03] DRY_RUN termine : construit et mesure dans " .. TMP .. ", puis detruit ; rien n'est ecrit dans Map.")
	return fin()
end
if problemes > 0 then
	root:Destroy()
	note("[Z6 03] ARRET : des controles sont rouges, rien n'est ecrit.")
	return fin()
end

-- ECRITURE ---------------------------------------------------------------------------------------------------------------------------------------------------
CS:SetWaypoint("zone6_03 debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local base = ("%s_%s"):format(DATE, NOM_SAUVEGARDE)
local nmB, kB = base, 1
while mb:FindFirstChild(nmB) do kB += 1; nmB = base .. "_" .. kB end
local bk = Instance.new("Folder")
bk.Name = nmB
bk:SetAttribute("Etape", STEP)
bk:SetAttribute("Horodatage", os.time())
local copie = zone:Clone(); copie.Name = "Zone_6_avant"
local nt = sansTags(copie)
copie.Parent = bk
local fr = Instance.new("Folder"); fr.Name = "Retire03"; fr.Parent = bk
bk.Parent = mb
note(("sauvegarde : MapBackups/%s (copie de Zone_6, %d objets avec tags notes ; Retire03 recevra les pieces rangees)."):format(nmB, nt))
if oldR then oldR:Destroy() end
for _, t in retrait do t[1]:SetAttribute("OrigParentZ6", t[2]); t[1].Parent = fr end
for _, t in recol do
	local p = t[1]
	if p:GetAttribute("Color02") == nil then p:SetAttribute("Color02", t[2]) end
	p:SetAttribute("Retouche03", true)
	p.Color = t[3]
end
root.Name = DOSSIER
root.Parent = zone
local sigApres = signature()
if sigApres ~= sigAvant then
	note("  ! le contrat des magasins ou le mur de fin a change pendant l'ecriture : voir ci-dessous, puis MODE = \"RESTAURER\".\n" .. sigAvant .. "\n---\n" .. sigApres)
else
	note("C3 apres ecriture : contrat des magasins, NextZoneWall et Collision_Fin identiques a l'avant.")
end
CS:SetWaypoint("zone6_03 fin")
note(("[Z6 03] ECRITURE terminee : %d pieces dans Map/Zone_6/%s, %d couleurs changees (Color02 gardee), %d piece(s) rangee(s) dans la sauvegarde. Retour en arriere : MODE = \"RESTAURER\"."):format(#REG, DOSSIER, #recol, #retrait))
return fin()

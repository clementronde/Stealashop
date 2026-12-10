--!nocheck
-- REGLE DE CLEMENT (10/12) : AUCUN FOND qui ferme une zone (le couloir continue) ; au bout de la zone 6, seulement un mur gris a 30 % d'opacite avec le compte a rebours
-- de la prochaine zone. Donc : AVEC_FOND_RELIEF = false (aucun massif ni temple au bout), tout Fond (sauf Collision_Fin) et tout Acropole sont RANGES dans la sauvegarde,
-- et NextZoneWall (Part grise, Transparency 0,7, CanCollide) + SurfaceGui SG_NextZone (Title, Countdown ; aucun script, Ironix fait tourner le compte) est pose a x 2371,2.
-- MAP-023 (suite) : RETOUCHES de la zone 6 « Grece antique », a passer APRES zone6_01_construire.luau (map-zones, 10/12).
-- 1. Fond : le grand panneau plat a bandes bleu-rose et son soleil (Fond/Ciel_Bande1..8, Soleil*, venus de zone6_01 : aucun reste d'une autre zone) sont retires ;
--    ils sont DEPLACES (pas detruits) dans la sauvegarde. A la place : chaine de massifs a facettes en 2 etages sur toute la largeur (z +-430) contre le bout de la rue,
--    2 collines basses a temple, 2 petits temples sur les epaules de l'Olympe, cypres a facettes. Rien au-dela de x 2468.
-- 2. Sol : chaussee en dalles de marbre sable/ocre en damier plus sombre, joints plus marques (joints de demi-dalle ajoutes), trottoirs et bordures plus sombres, fondu de la zone 5 raccorde.
--    L'ancienne couleur est gardee dans l'attribut OrigColor (et Retouche02 = true).
-- 3. Facades : OLYMPUS (murs de flanc ocre pour detacher les colonnes, soubassement a orthostates, frise de meandre or terne sur lapis) et SPARTE (murs de flanc gres chaud,
--    panneaux encadres : plinthe, linteau, 5 consoles en WedgePart sous le linteau). Aucune lettre, or terne seulement, rien dans les 12 studs devant les vitres.
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton. DRY_RUN = true par defaut : tout est construit dans _Z6R_BUILD, controle, DETRUIT ; rien n'est ecrit.
-- ECRITURE : sauvegarde ServerStorage/MapBackups/<date>_zone6_02_retouches (copie de Zone_6 + dossier Fond_retire), puis Map/Zone_6/Retouches (notre dossier). REJOUABLE :
-- une relance remplace Retouches (couleurs relues depuis OrigColor). MODE = "RESTAURER" : detruit Retouches, remet les couleurs et le fond retire.
-- NE TOUCHE QU'A Map/Zone_6 ; jamais Window, WindowFractured, Shutter, Door, Bounds, SignPart, ShelfSlot, GuardSpawn, InfoPoint, ReqSignPoint, Floor, Collision_Coque. Aucun Script, aucun Highlight, jamais Lighting.
local MODE = "POSER"            -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DATE = "2026-12-10"
local STEP = "zone6_02"
local NOM_SAUVEGARDE = "zone6_02_retouches"
local DEV_PLACE_ID = 131580149465482
local ZONE = 6
local X0, X1, XC = 1938, 2468, 2203
local XT = 1924
local ZW = 120.375
local PLAN = -0.375
local MAX_PIECES = 600
local ECART = 0.02
local TMP = "_Z6R_BUILD"
local AVEC_FOND_RELIEF = false   -- regle de Clement du 10/12 : pas de fond au bout d'une zone
local X_FIN_RUE = 2371.2         -- face ouest de Collision_Fin (zone6_01) : bout jouable de la rue
local MUR_H, MUR_W = 120, 2 * (120.375 - 0.1) -- hauteur ; largeur = entre les plans des facades, 0,1 en retrait de chaque cote (aucune face commune)

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f(n) return n and ("%.2f"):format(n) or "-" end
if game.PlaceId ~= DEV_PLACE_ID then note(("[Z6 02] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID)); return fin() end
if MODE ~= "POSER" and MODE ~= "RESTAURER" then note("ARRET : MODE doit valoir POSER ou RESTAURER."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[Z6 02] ARRET : Play en cours, le script ne tourne qu'en Edit."); return fin() end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
local map = workspace:FindFirstChild("Map")
local zone = map and map:FindFirstChild("Zone_6")
if not zone or not zone:GetAttribute("Map023Z6") then note("[Z6 02] ARRET : Map/Zone_6 absent ou sans l'attribut Map023Z6 (passer zone6_01 d'abord). Rien n'est touche."); return fin() end
note(("[Z6 02] retouches zone 6 : %s, %s"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit dans Map)" or "ECRITURE"))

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
local oldR = zone:FindFirstChild("Retouches")

-- RESTAURER ------------------------------------------------------------------------------------------------------------------------------------------------------
if MODE == "RESTAURER" then
	local mb = SS:FindFirstChild("MapBackups")
	local bk, bt = nil, -1
	if mb then
		for _, b in mb:GetChildren() do
			if b:GetAttribute("Etape") == STEP and not b:GetAttribute("Restaure") and (b:GetAttribute("Horodatage") or 0) > bt then bk, bt = b, b:GetAttribute("Horodatage") or 0 end
		end
	end
	if not bk then note("ARRET : aucune sauvegarde zone6_02 non restauree dans ServerStorage/MapBackups."); return fin() end
	local nc, nf = 0, 0
	for _, d in zone:GetDescendants() do if d:GetAttribute("Retouche02") and d:GetAttribute("OrigColor") then nc += 1 end end
	local fr = bk:FindFirstChild("Fond_retire")
	nf = fr and #fr:GetChildren() or 0
	note(("sauvegarde : MapBackups/%s ; Retouches %s ; %d couleur(s) a remettre ; %d piece(s) de fond a remettre."):format(bk.Name, oldR and "present (sera detruit)" or "absent", nc, nf))
	if DRY_RUN then note("[Z6 02] DRY_RUN termine : rien n'est ecrit."); return fin() end
	CS:SetWaypoint("zone6_02 restaurer debut")
	if oldR then oldR:Destroy() end
	for _, d in zone:GetDescendants() do
		local oc = d:GetAttribute("OrigColor")
		if oc and d:GetAttribute("Retouche02") then d.Color = oc; d:SetAttribute("OrigColor", nil); d:SetAttribute("Retouche02", nil) end
	end
	local fond = zone:FindFirstChild("Fond")
	if fr then
		for _, c in fr:GetChildren() do
			local op = c:GetAttribute("OrigParentZ6")
			if op == "Zone_6" then c.Parent = zone elseif fond then c.Parent = fond end
			c:SetAttribute("OrigParentZ6", nil)
		end
	end
	bk:SetAttribute("Restaure", true)
	CS:SetWaypoint("zone6_02 restaurer fin")
	note("[Z6 02] RESTAURATION terminee (la sauvegarde reste, marquee Restaure).")
	return fin()
end

if workspace:FindFirstChild(TMP) then workspace[TMP]:Destroy() end

-- OUTILS ---------------------------------------------------------------------------------------------------------------------------------------------------------
local function rad(d) return math.rad(d) end
local C = {
	marbre = "#E8DCC6", marbre2 = "#D9CBB0", pierre = "#B5A58A", herbe = "#A39A6B", dore = "#C39443",
	terre = "#C8663A", egee2 = "#1F5F8B",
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
local function pillar(parent, nm, cf0, lx, y0, lz, h, d, col, col2, mat, o)
	local ya, yb = y0 + 0.9, y0 + h - 2.1
	mk(parent, nm .. "_B", "Block", cf0 * CFrame.new(lx, y0 + 0.45, lz), Vector3.new(d * 1.4, 0.9, d * 1.4), col2, mat, o)
	mk(parent, nm .. "_F1", "Block", cf0 * CFrame.new(lx, (ya + yb) / 2, lz), Vector3.new(d, yb - ya, d), col, mat, o)
	mk(parent, nm .. "_F2", "Block", cf0 * CFrame.new(lx, (ya + yb) / 2, lz) * CFrame.Angles(0, rad(45), 0), Vector3.new(d * 0.86, yb - ya - 0.3, d * 0.86), col, mat, o)
	mk(parent, nm .. "_E", "Block", cf0 * CFrame.new(lx, yb + 0.55, lz) * CFrame.Angles(0, rad(45), 0), Vector3.new(d * 1.1, 1.1, d * 1.1), col, mat, o)
	mk(parent, nm .. "_A", "Block", cf0 * CFrame.new(lx, yb + 1.6, lz), Vector3.new(d * 1.6, 1.0, d * 1.6), col2, mat, o)
end

-- ===================================================================================================================================================================
-- 1. SOL : joints de demi-dalle (20 lattes minces), les couleurs sont changees plus bas
-- ===================================================================================================================================================================
local solF = fold("Sol")
local function buildSol()
	local xs = X0 + 14
	local w = (X1 - xs) / 16
	for k = 1, 31, 2 do
		WB(solF, "Joint_X" .. k, xs + k * w / 2 - 0.125, xs + k * w / 2 + 0.125, 0.10, 0.13, -62, 62, "#6E5F45", "Slate", { q = false, ov = true })
	end
	for i, z in { -48, -16, 16, 48 } do
		WB(solF, "Joint_Z" .. i, xs + 0.3, X1 - 0.6, 0.125, 0.16, z - 0.125, z + 0.125, "#6E5F45", "Slate", { q = false, ov = true })
	end
end

-- ===================================================================================================================================================================
-- 2. FOND : chaine de massifs en 2 etages, collines basses a temple, temples d'epaule, cypres
-- ===================================================================================================================================================================
local fondF = fold("Fond")
local OB = { ov = true, q = false }
local function massif(nm, xe, cz, w, d, h, c1, c2)
	local cx = xe - w / 2
	frustum(fondF, nm .. "_A", cx, cz, w, d, w * 0.62, d * 0.5, 0, h * 0.58, c1, "Slate", OB)
	frustum(fondF, nm .. "_B", cx, cz, w * 0.62, d * 0.5, w * 0.2, d * 0.1, h * 0.58, h * 0.42, c2, "Slate", OB)
end
-- petit temple de facade (4 colonnes a pans, cella, entablement, toit a deux pans), face avant vers la rue (-x) : repere cf0 tourne de 90
local function miniTemple(nm, x, y, z, esp, h)
	local cf0 = CFrame.new(x, y, z) * CFrame.Angles(0, rad(90), 0)
	local n = 4
	local W = (n - 1) * esp
	local d = esp * 0.42
	LB(fondF, nm .. "_Soc", cf0, 0, 0.5, 0, W + esp * 1.6, 1, 6.4, C.marbre2, "Marble", OB)
	for i = 0, n - 1 do pillar(fondF, nm .. "_C" .. i, cf0, -W / 2 + i * esp, 1, -1.7, h, d, C.marbre, C.marbre2, "Marble", { q = false }) end
	LB(fondF, nm .. "_Cella", cf0, 0, 1 + h / 2, 1.4, W - esp * 0.2, h, 3.2, C.marbre2, "Marble", OB)
	LB(fondF, nm .. "_Archi", cf0, 0, 1 + h + 0.7, -0.1, W + esp * 0.9, 1.4, 6.2, C.marbre2, "Marble", { q = false })
	LB(fondF, nm .. "_Frise", cf0, 0, 1 + h + 1.9, -0.1, W + esp * 0.9 - 0.4, 1.0, 5.8, C.egee2, "SmoothPlastic", { q = false })
	local top = 1 + h + 2.4
	local run = W / 2 + esp * 0.7
	local rise = run * 0.3
	LW(fondF, nm .. "_ToitG", cf0, -run / 2, top + rise / 2, -0.1, 6.8, rise, run, 90, C.terre, "Slate", { q = false })
	LW(fondF, nm .. "_ToitD", cf0, run / 2, top + rise / 2, -0.1, 6.8, rise, run, 270, C.terre, "Slate", { q = false })
end
-- cypres a facettes : 3 etages de blocs (un droit, un tourne de 45), de plus en plus etroits
local function cypres(nm, x, z, h, w)
	local y0 = 0.15
	local seg = h / 3
	local c1, c2 = "#3F5A2E", "#4B6B34"
	for i = 0, 2 do
		local s = w * (1 - 0.3 * i)
		mk(fondF, nm .. "_A" .. i, "Block", CFrame.new(x, y0 + seg * (i + 0.5), z), Vector3.new(s, seg, s), c1, "Grass", OB)
		mk(fondF, nm .. "_B" .. i, "Block", CFrame.new(x, y0 + seg * (i + 0.5), z) * CFrame.Angles(0, rad(45), 0), Vector3.new(s * 0.9, seg - 0.1, s * 0.9), c2, "Grass", OB)
	end
end
local function buildFond()
	-- chaine de massifs contre le bout de la rue : 4 par cote, de plus en plus lointains et pales (z de 155 a 437), pieces a x <= 2467,6
	local zs, ds, hs = { 205, 262, 322, 385 }, { 100, 110, 120, 104 }, { 96, 128, 106, 84 }
	local k = 0
	for _, sg in { -1, 1 } do
		for i = 1, 4 do
			local j = (sg > 0) and i or (5 - i)
			k += 1
			local t = (i - 1) / 3
			massif(("Massif%s%d"):format(sg > 0 and "N" or "S", i), 2467.6 - 0.07 * k, sg * zs[i], 28, ds[j], hs[j], hexOf(lerpC("#9E9AAF", "#B2AEC2", t)), hexOf(lerpC("#B9B4C6", "#CCC8D8", t)))
		end
	end
	-- collines basses de 44, plateau d'herbe, un petit temple chacune (z +-372)
	for _, sg in { -1, 1 } do
		local z = sg * 372
		local nm = "ColBasse" .. (sg > 0 and "N" or "S")
		frustum(fondF, nm, 2410, z, 56, 80, 38, 48, 0, 44, C.pierre, "Slate", OB)
		frustum(fondF, nm .. "_Herbe", 2410, z, 38.4, 48.4, 34, 42, 43.8, 2.2, C.herbe, "Grass", OB)
		miniTemple(nm .. "_Temple", 2410, 46, z, 5, 9)
	end
	-- temples sur les epaules de l'Olympe (sommets plats a y 66,5 et 58,5, x 2451,1 a 2459,1)
	miniTemple("TempleEpauleN", 2455.1, 66.5, 120, 5, 9)
	miniTemple("TempleEpauleS", 2455.1, 58.5, -120, 5, 9)
	-- cypres : 3 par cote a chaque endroit (Propylees, pied des collines), sol vide entre les grappes
	local grappes = { { 2338, 84, 15, 4.2 }, { 2345, 92, 11, 3.6 }, { 2331, 93, 9, 3.2 }, { 2395, 160, 16, 4.4 }, { 2402, 168, 12, 3.8 }, { 2388, 168, 10, 3.3 } }
	local c = 0
	for _, sg in { -1, 1 } do
		for _, g in grappes do c += 1; cypres("Cypres" .. c, g[1], sg * g[2], g[3], g[4]) end
	end
end

-- ===================================================================================================================================================================
-- 3. FACADES : repere d'un magasin (u = x - XC, d = profondeur depuis le plan de la vitre ; le Sud est le Nord miroite en z)
-- ===================================================================================================================================================================
local facF = fold("Facades")
local function SB(sg, name, u0, u1, y0, y1, d0, d1, col, mat, o)
	local za, zb = ZW + d0, ZW + d1
	if sg < 0 then za, zb = -zb, -za end
	return WB(facF, name, XC + u0, XC + u1, y0, y1, za, zb, col, mat, o)
end
local function buildFacades()
	-- OLYMPUS (Nord) : soubassement a orthostates, frise de meandre or terne sur lapis, de chaque cote entre u 58,5 et 99,5
	for _, s in { -1, 1 } do
		local function U(a, b) if s > 0 then return a, b else return -b, -a end end
		local nm = s > 0 and "D" or "G"
		for i = 0, 3 do
			local a, b = U(58.5 + i * 10.25 + 0.1, 58.5 + (i + 1) * 10.25 - 0.1)
			SB(1, "Olympus_Orthostate_" .. nm .. i, a, b, 1.6, 7.0, -1.9, -0.275, "#8E7656", "Sandstone", {})
		end
		local a, b = U(58.5, 99.5)
		SB(1, "Olympus_SoubCap_" .. nm, a, b, 7.0, 7.7, -2.3, -0.275, "#6F5B40", "Sandstone", {})
		SB(1, "Olympus_MeandreBande_" .. nm, a, b, 27, 30.5, -1.2, -0.275, C.egee2, "SmoothPlastic", {})
		for k = 0, 11 do
			local u = 59.5 + k * 3.3
			local pa, pb = U(u, u + 0.7)
			local ha, hb = U(u + 0.04, u + 2.4) -- bord gauche decale de 0,04 : jamais dans le plan du bord de la cle P
			SB(1, ("Olympus_Cle_%s%d_P"):format(nm, k), pa, pb, 27.55, 29.65, -1.8, -1.2, C.dore, "Metal", { ov = true })
			SB(1, ("Olympus_Cle_%s%d_H"):format(nm, k), ha, hb, 29.2, 29.9, -1.9, -1.25, C.dore, "Metal", { ov = true })
		end
	end
	-- SPARTE (Sud) : panneaux de flanc entre les pilastres (u -87,35 a -52,65 et 60,65 a 87,35) : plinthe, linteau, 5 consoles en Wedge
	local sg = -1
	local zc = sg * (ZW + (-2.0 + -0.325) / 2)
	for pi, p in { { -87.35, -52.65 }, { 60.65, 87.35 } } do
		local a, b = p[1], p[2]
		SB(sg, "Sparte_Plinthe" .. pi, a, b, 1.4, 3.2, -1.6, -0.325, "#7A6A52", "Sandstone", {})
		SB(sg, "Sparte_Linteau" .. pi, a, b, 33, 34.4, -2.2, -0.325, "#7A6A52", "Sandstone", {})
		for k = 0, 4 do
			local u = a + (k + 0.5) * (b - a) / 5
			WG(facF, ("Sparte_Console%d_%d"):format(pi, k), XC + u, 31.7, zc, 2.4, 2.6, 1.675, 180, "#8E7C62", "Sandstone", {})
		end
	end
end

-- ===================================================================================================================================================================
-- COULEURS ET RETRAITS PREVUS (appliques seulement a l'ecriture)
-- ===================================================================================================================================================================
local recol, retrait = {}, {}
local function orig(p) local o = p:GetAttribute("OrigColor"); return o or p.Color end
local function planifier()
	local sol = zone:FindFirstChild("Sol")
	local oc, os_ = Color3.fromHex("#D4C6AB"), Color3.fromHex("#C6B898")
	local nc, ns = Color3.fromHex("#C9B48A"), Color3.fromHex("#A58F66")
	local oldT = { "#D9CBB0", "#D4C6AB", "#E1D3B8", "#CFC1A4" }
	local newT = { "#B5A07A", "#A99468", "#BDA97F", "#9F8B62" }
	if sol then
		for _, p in sol:GetChildren() do
			if not p:IsA("BasePart") or protege(p) then continue end
			local o = orig(p)
			if p.Name == "Chaussee" then
				recol[#recol + 1] = { p, o, Color3.fromHex("#6E5F45") }
			elseif p.Name:match("^Dalle_%d%d_%d$") then
				local ix, iz = p.Name:match("^Dalle_(%d%d)_(%d)$")
				local par = (tonumber(ix) + tonumber(iz)) % 2 == 0
				local ob, nb = par and oc or os_, par and nc or ns
				local nn = Color3.new(math.clamp(nb.R + (o.R - ob.R), 0, 1), math.clamp(nb.G + (o.G - ob.G), 0, 1), math.clamp(nb.B + (o.B - ob.B), 0, 1))
				recol[#recol + 1] = { p, o, nn }
			elseif p.Name:match("^Plaque_") then
				local best, bd = 1, 9
				for i, h in oldT do
					local c = Color3.fromHex(h)
					local dd = math.abs(c.R - o.R) + math.abs(c.G - o.G) + math.abs(c.B - o.B)
					if dd < bd then best, bd = i, dd end
				end
				recol[#recol + 1] = { p, o, Color3.fromHex(newT[best]) }
			elseif p.Name:match("^Trottoir_Bordure_") then
				recol[#recol + 1] = { p, o, Color3.fromHex("#8F7C5A") }
			end
		end
	end
	local tr = zone:FindFirstChild("Transition")
	if tr then
		local rc = { nc.R / oc.R, nc.G / oc.G, nc.B / oc.B }
		local t0, t1 = Color3.fromHex("#D9CBB0"), Color3.fromHex("#B5A07A")
		local rt = { t1.R / t0.R, t1.G / t0.G, t1.B / t0.B }
		for _, p in tr:GetChildren() do
			local ix, iz = p.Name:match("^Fondu_(%d+)_(%d+)$")
			if ix and p:IsA("BasePart") and not protege(p) then
				local o = orig(p)
				local t = (tonumber(ix) * 4 + 2) / 28
				t = t * t * (3 - 2 * t)
				local zm = -120 + tonumber(iz) * 16 + 8
				local r = (math.abs(zm) < 64) and rc or rt
				recol[#recol + 1] = { p, o, Color3.new(math.clamp(o.R * (1 + t * (r[1] - 1)), 0, 1), math.clamp(o.G * (1 + t * (r[2] - 1)), 0, 1), math.clamp(o.B * (1 + t * (r[3] - 1)), 0, 1)) }
			end
		end
	end
	for key, hex in { Olympus = "#B99A72", Sparte = "#BF9A6E" } do
		local m = zone:FindFirstChild("STORE_Z6_" .. key)
		local fac = m and m:FindFirstChild("Facade")
		for _, nm in { "Masse_Flanc_G_Bas", "Masse_Flanc_D_Bas" } do
			local p = fac and fac:FindFirstChild(nm)
			if p and not protege(p) then recol[#recol + 1] = { p, orig(p), Color3.fromHex(hex) } end
		end
	end
	local fond = zone:FindFirstChild("Fond")
	if fond then
		for _, p in fond:GetChildren() do
			if p.Name ~= "Collision_Fin" and not protege(p) and not aTag(p) then retrait[#retrait + 1] = p end
		end
	end
	local acro = zone:FindFirstChild("Acropole")
	if acro then
		if aTag(acro) then note("! Acropole contient une piece taguee : laissee en place, a voir a la main.") else retrait[#retrait + 1] = acro end
	end
end

-- ===================================================================================================================================================================
-- CONSTRUCTION
-- ===================================================================================================================================================================
buildSol()
if AVEC_FOND_RELIEF then buildFond() end
buildFacades()
-- MUR DE FIN DE ZONE (regle de Clement, 10/12) : mur gris a 30 % d'opacite, compte a rebours de la prochaine zone (texte par defaut ; le code d'Ironix le fait tourner)
do
	local w = Instance.new("Part")
	w.Name = "NextZoneWall"
	w.Anchored = true
	w.CanCollide = true
	w.CastShadow = false
	w.Material = Enum.Material.SmoothPlastic
	w.Color = Color3.fromHex("#8A8F99")
	w.Transparency = 0.7
	w.TopSurface = Enum.SurfaceType.Smooth
	w.BottomSurface = Enum.SurfaceType.Smooth
	w.Size = Vector3.new(1, MUR_H, MUR_W)
	w.CFrame = CFrame.new(X_FIN_RUE - 0.55, MUR_H / 2 - 2, 0) -- 0,05 devant Collision_Fin : aucune face commune
	w.Parent = root
	REG[#REG + 1] = { p = w }
	local sg = Instance.new("SurfaceGui")
	sg.Name = "SG_NextZone"
	sg.Face = Enum.NormalId.Left -- face -X : vers les joueurs qui arrivent de la zone 5
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 10
	sg.LightInfluence = 0
	sg.ResetOnSpawn = false
	sg.Parent = w
	local font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
	local function label(nom, texte, cy, h, ratio, col)
		local t = Instance.new("TextLabel")
		t.Name = nom
		t.BackgroundTransparency = 1
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Position = UDim2.fromScale(0.5, cy)
		t.Size = UDim2.fromScale(0.62, h)
		t.FontFace = font
		t.Text = texte
		t.TextColor3 = col
		t.TextScaled = true
		t.TextWrapped = true
		local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = ratio; ar.Parent = t
		local st = Instance.new("UIStroke"); st.Color = Color3.fromHex("#040435"); st.Thickness = 0.09; st.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize; st.LineJoinMode = Enum.LineJoinMode.Round; st.Parent = t
		t.Parent = sg
		return t
	end
	-- toile ~2405 x 1200 px : Title 1491 x 144 (ratio ~10,4, haut 0,56 a 0,68), Countdown 1491 x 240 (ratio ~6,2, 0,70 a 0,90) : sans recouvrement, y monde ~10 a 51
	label("Title", "NEW ZONE IN", 0.62, 0.12, 10.4, Color3.fromHex("#FFFFFF"))
	label("Countdown", "7d 00h 00m", 0.80, 0.20, 6.2, Color3.fromHex("#FFFFFF"))
	note(("NextZoneWall pose dans Retouches : x %.2f, %.1f x %.1f (largeur x hauteur), Transparency 0,7, CanCollide ; SG_NextZone (Title, Countdown) sur la face -X."):format(X_FIN_RUE - 0.55, MUR_W, MUR_H))
end
planifier()
note(("construit : %d pieces ajoutees dans %s ; %d couleur(s) a changer ; %d piece(s) du fond plat a retirer."):format(#REG, TMP, #recol, #retrait))

-- ===================================================================================================================================================================
-- CONTROLES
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
local STORES = {
	{ key = "Olympus", sg = 1, model = zone:FindFirstChild("STORE_Z6_Olympus") },
	{ key = "Sparte", sg = -1, model = zone:FindFirstChild("STORE_Z6_Sparte") },
}

-- C1. comptes, scripts, Highlight
do
	local scripts, hl = 0, 0
	for _, d in zone:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then hl += 1 end
	end
	for _, d in root:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then hl += 1 end
	end
	note(("C1. %d pieces ajoutees (%d au plus) ; Script %d, Highlight %d (0 attendu) ; aucune lumiere ajoutee."):format(#REG, MAX_PIECES, scripts, hl))
	if #REG > MAX_PIECES or scripts > 0 or hl > 0 then bad("budget de pieces, script ou Highlight") end
end

-- C2. emprise : rien au-dela de x 2468 ni avant 1938
do
	local hors, xmax = 0, -1
	for _, r in REG do
		local a, b = aabb(r.p)
		xmax = math.max(xmax, b)
		if b > X1 + 0.001 or a < X0 then hors += 1 end
	end
	note(("C2. x maximal des pieces ajoutees : %s (2468 au plus) ; %d piece(s) hors emprise (0 attendu)."):format(f(xmax), hors))
	if hors > 0 then bad("pieces hors emprise") end
end

-- C3. contrat intact : aucune piece protegee touchee, tous les elements du contrat encore la
do
	local touche = 0
	for _, t in recol do if protege(t[1]) then touche += 1 end end
	for _, p in retrait do if protege(p) then touche += 1 end end
	local manque = {}
	for _, st in STORES do
		if not st.model then
			manque[#manque + 1] = st.key
		else
			for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart", "Floor" } do
				local found = false
				for _, d in st.model:GetDescendants() do if d.Name == nm then found = true; break end end
				if not found then manque[#manque + 1] = st.key .. "." .. nm end
			end
		end
	end
	note(("C3. %d element(s) du contrat dans la liste des changements (0 attendu) ; contrat manquant : %s."):format(touche, #manque > 0 and table.concat(manque, " ") or "rien"))
	if touche > 0 or #manque > 0 then bad("contrat touche ou absent") end
end

-- C4. 12 studs libres devant chaque vitre + rayons de la rue vers la vitre et vers les ShelfSlot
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
	local ex = {}
	for _, nm in { "Window", "WindowFractured", "Shutter", "Bounds", "SignPart" } do
		local o = st.model:FindFirstChild(nm)
		if o then ex[#ex + 1] = o end
	end
	if oldR then ex[#ex + 1] = oldR end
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
						-- un arret DANS la salle (au-dela du plan de la vitre) vient du mobilier interieur (map029) : compte a part, pas un defaut de la rue
						local dedans = math.abs(r.Position.Z) > ZW + 0.5
						local nm = r.Instance:GetFullName()
						if dedans then nInt += 1; if not vusN[nm] and #nomsInt < 5 then vusN[nm] = true; nomsInt[#nomsInt + 1] = nm end
						else blocked += 1; bl += 1; if not vusN[nm] and #nomsRue < 5 then vusN[nm] = true; nomsRue[#nomsRue + 1] = nm end end
					end
				end
			end
		end
		if vues == 0 or bl == vues then sansVue[#sansVue + 1] = ("ShelfSlot_%02d"):format(i) end
	end
	if #nomsRue > 0 then note("   arretes dans la rue par : " .. table.concat(nomsRue, " ; ")) end
	if nInt > 0 then note(("   (info) %d rayon(s) arrete(s) dans la salle, par le mobilier interieur : %s"):format(nInt, table.concat(nomsInt, " ; "))) end
	note(("C4c. %s : %d rayons de la rue vers les 10 ShelfSlot, %d arretes ; sans aucune vue : %s (aucun attendu)."):format(st.key, valid, blocked, #sansVue > 0 and table.concat(sansVue, " ") or "aucun"))
	if blocked > 0 or #sansVue > 0 then bad(st.key .. " : rayons vers les ShelfSlot arretes") end
end

-- C5. z-fighting (faces de meme sens a moins de 0,02 qui se recouvrent) et chevauchements, nos blocs entre eux puis contre ceux de Zone_6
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
			if oldR and h:IsDescendantOf(oldR) then continue end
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
note(("RESULTAT DES CONTROLES : %d probleme(s)."):format(problemes))

if DRY_RUN then
	root:Destroy()
	note("[Z6 02] DRY_RUN termine : construit et mesure dans " .. TMP .. ", puis detruit ; rien n'est ecrit dans Map.")
	return fin()
end
if problemes > 0 then
	root:Destroy()
	note("[Z6 02] ARRET : des controles sont rouges, rien n'est ecrit.")
	return fin()
end

-- ECRITURE ---------------------------------------------------------------------------------------------------------------------------------------------------
CS:SetWaypoint("zone6_02 debut")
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
local fr = Instance.new("Folder"); fr.Name = "Fond_retire"; fr.Parent = bk
bk.Parent = mb
note(("sauvegarde : MapBackups/%s (copie de Zone_6, %d objets avec tags notes ; Fond_retire recevra le panneau)."):format(nmB, nt))
if oldR then oldR:Destroy() end
for _, p in retrait do p:SetAttribute("OrigParentZ6", (p.Parent == zone) and "Zone_6" or "Fond"); p.Parent = fr end
for _, t in recol do
	local p = t[1]
	if p:GetAttribute("OrigColor") == nil then p:SetAttribute("OrigColor", t[2]) end
	p:SetAttribute("Retouche02", true)
	p.Color = t[3]
end
root.Name = "Retouches"
root.Parent = zone
CS:SetWaypoint("zone6_02 fin")
note(("[Z6 02] ECRITURE terminee : %d pieces dans Map/Zone_6/Retouches, %d couleurs changees (OrigColor gardee), %d element(s) du fond (Fond sauf Collision_Fin, et Acropole) deplaces dans la sauvegarde. Retour en arriere : MODE = \"RESTAURER\"."):format(#REG, #recol, #retrait))
return fin()

--!nocheck
-- MAP-036 (13/12), demande de Clement sur la zone 2 : « Centre la vitre par rapport au bateau. Là, on dirait qu'il y a un gros cul, une petite tete. »
-- Contrainte du code : la vitre reste au milieu exact de sa zone. On ne touche donc PAS la vitre : on DEPLACE LA COQUE ET LE DECOR du navire, le long de la rue (x), seulement.
-- Pour STORE_Z2_NavireNord et STORE_Z2_NavireSud (Workspace/Map/Zone_2/Navires/ENV_Z2_Navire_Maillages), le script :
--   1. MESURE. Centre de la vitre `Window` (x). Centre de la coque de deux façons :
--        BOITE : boite en x des 11 maillages `Role = "coque"` (CoqueRougeA/B, Dessous, Goudron, Interieur_V2, Or, Pont, Preceintes...). Sans mats ni voiles (Greement*) ni details : ils centrent deja sur la vitre.
--                Attention : la boite est quasi centree sur la vitre depuis la compression (ecart ~0 a 2) ; elle ne dit pas ce que l'oeil voit.
--        VUE   : ce que voit un joueur debout dans la rue. Les maillages n'ont qu'une collision en boite (voir map036_porte_navire.luau) : on ne tire pas de rayon sur eux. On prend le plan REEL de la coque,
--                les 35 murs invisibles `Salle_Z2/Collision_Coque` (ils suivent le contour proue-poupe), et on cherche le decalage en x qui rend egales les deux tangentes d'angle des bords gauche et droit
--                de la coque vus depuis l'oeil (x de la vitre, z = EYE_Z, au milieu de la chaussee). La poupe est large et carree, donc plus pres du joueur : elle paraît plus grande que la proue (gros cul, petite tete).
--        METHODE (VUE par defaut) decide laquelle s'applique. ECART_FORCE = { Nord = x, Sud = x } impose un ecart (en x monde).
--   2. DEPLACE de cet ecart, en x seulement : les 31 maillages ENV_Z2_Navire_* (coque, mats, voiles, greement, canons, details), Bouchon_Porte, Bouchon_Porte_Latte, tout autre BasePart ou Model enfant direct
--      du navire qui n'est pas au contrat, et les 35 murs invisibles Salle_Z2/Collision_Coque (la collision doit suivre la coque).
--      NE BOUGENT PAS : Window, WindowFractured, Shutter, Door, Bounds (+ GuardSpawn, ReqSignPoint), SignPart (+ InfoPoint), ShelfSlot_*, la salle interieure Salle_Z2 (sauf Collision_Coque) et Enseigne_Pirate
--      (l'enseigne a tete de mort est centree sur la vitre, comme SignPart : c'est la vitrine). Le WorldPivot du magasin est conserve (la vitrine ne bouge pas) ; un sous-modele deplace serait recale par PivotTo.
--   3. VERIFIE, pour l'ecart voulu, avant d'ecrire (le DRY_RUN rejoue le meme calcul que l'ecriture) :
--        a. rayons rue -> vitre sur 21 x 15 points (obstacles fixes) ; 0 arrete attendu ;
--        b. degagement de DEGAGEMENT (7,2) devant la vitre : pas plus de vitre masquee qu'avant par les murs de coque et par les pieces non-maillage deplacees (bouchon de porte) ;
--        c. ouverture de la coque : largeur des murs au droit de la vitre (la coque est percee a la largeur de la vitre) : la vitre ne doit pas perdre de degagement dans l'ouverture ;
--        d. la coque ne traverse pas la salle : aucun mur de coque ne doit entrer dans `Bounds` (retrecie de 1) alors qu'il n'y entrait pas avant ;
--        e. la coque reste dans sa zone : boite en x de toutes les pieces deplacees entre les portes ZoneGate_<zone> et ZoneGate_<zone+1> (marge 1), et hors des Bounds des magasins des autres zones ;
--        f. information : nouveaux recouvrements des murs de coque avec le decor de plage (Decor_Plage*, Figurants).
--      Les maillages de la coque ne se testent pas par rayons : le DRY_RUN donne aussi l'ecart maximal qui ne gene pas la vitre (pas de 0,25), « APPLIQUER = "MAX" » l'applique a la place de l'ecart voulu.
--   4. AFFICHE l'ecart applique pour chaque navire, puis le releve apres ecriture (ecart residuel, vitre inchangee, objets du contrat inchanges).
-- ATOMIQUE : les deux navires sont deplaces ensemble ou pas du tout (ils doivent rester symetriques).
-- DRY_RUN = true par defaut (aucune ecriture). MODE = "RESTAURER" remet toutes les pieces depuis la sauvegarde. Garde : DEV (131580149465482), Edit seulement.
-- Sauvegarde (ecriture seulement) : ServerStorage/MapBackups/<DATE>_map036_navire_centrer/<navire> (copie de chaque piece deplacee, attribut Map036C_Chemin) ; attribut Map036C_dx sur le navire.
-- Avertissement a lire avant d'ecrire : la coque porte son ouverture (cadre or, panneau sombre) autour de la vitre ; si l'ouverture est de la largeur de la vitre, la deplacer d'autant la decentre de la vitre
-- (l'ouverture se deplace, la vitre non). Le controle c. le dit ; en cas de refus la bonne solution est de refaire le maillage dans Blender (decalage de l'ouverture sur la coque), pas de deplacer.
local DRY_RUN = true
local MODE = "CENTRER" -- ou "RESTAURER"
local METHODE = "VUE" -- ou "BOITE"
local APPLIQUER = "VOULU" -- ou "MAX" (plus grand ecart qui passe les controles a/b/c/d/e, au moins MAX_MIN)
local ECART_FORCE = nil -- exemple : { Nord = 6.5, Sud = 6.5 } (en x monde, positif vers +x)
local EYE_Z = 0 -- position de l'oeil sur z : 0 = milieu de la chaussee
local DEGAGEMENT = 7.2
local ECART_MAX = 14 -- au-dela, on refuse sans regarder
local MAX_MIN = 1.0 -- avec APPLIQUER = "MAX" : sous cet ecart, on n'ecrit pas
local ATOMIQUE = true
local DATE = "2026-12-13"
local ETAPE = "map036_navire_centrer"
local DEV_PLACE_ID = 131580149465482
local EPS = 0.05

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.2f", x) end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local COL = game:GetService("CollectionService")
if game.PlaceId ~= DEV_PLACE_ID then note("[CENTRER] ARRET : pas le DEV, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[CENTRER] ARRET : Play en cours, Edit seulement."); return fin() end
local WRITE = not DRY_RUN
local NOM_SAUV = DATE .. "_" .. ETAPE
local MB = SS:FindFirstChild("MapBackups")
local z2 = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Zone_2")
local mail = z2 and z2:FindFirstChild("Navires") and z2.Navires:FindFirstChild("ENV_Z2_Navire_Maillages")
if not mail then note("[CENTRER] ARRET : Map/Zone_2/Navires/ENV_Z2_Navire_Maillages absent."); return fin() end
note(("[CENTRER] %s, %s : %s"):format(MODE, METHODE, WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)"))
local STORES = { { nom = "STORE_Z2_NavireNord", cle = "Nord" }, { nom = "STORE_Z2_NavireSud", cle = "Sud" } }

-- ---------------------------------------------------------------- RESTAURER
if MODE == "RESTAURER" then
	local bk = MB and MB:FindFirstChild(NOM_SAUV)
	if not bk then note("ARRET : sauvegarde MapBackups/" .. NOM_SAUV .. " absente."); return fin() end
	local rec = WRITE and CS:TryBeginRecording("MAP036_navire_restaurer")
	for _, def in STORES do
		local store, dossier = mail:FindFirstChild(def.nom), bk:FindFirstChild(def.nom)
		if store and dossier then
			local n, manque = 0, 0
			for _, c in dossier:GetChildren() do
				local chemin = c:GetAttribute("Map036C_Chemin")
				local o = store
				if chemin then
					for seg in string.gmatch(chemin, "[^/]+") do o = o and o:FindFirstChild(seg) end
				else
					o = nil
				end
				if o then
					n += 1
					if WRITE then
						if o:IsA("BasePart") and c:IsA("BasePart") then o.CFrame = c.CFrame
						elseif o:IsA("Model") and c:IsA("Model") then o:PivotTo(c:GetPivot()) end
					end
				else
					manque += 1
				end
			end
			note(("%s : %d pieces remises, %d introuvables ; attribut Map036C_dx = %s"):format(def.nom, n, manque, tostring(store:GetAttribute("Map036C_dx"))))
			if WRITE then
				local pv = dossier:GetAttribute("Map036C_Pivot")
				if pv then store.WorldPivot = pv end
				store:SetAttribute("Map036C_dx", nil)
			end
		end
	end
	if WRITE then bk.Name = NOM_SAUV .. "_restaure" end
	if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(WRITE and "[CENTRER] RESTAURE (sauvegarde renommee _restaure)." or "[CENTRER] DRY_RUN : rien remis.")
	return fin()
end

-- ---------------------------------------------------------------- outils
local function ext(p) -- boite monde alignee sur les axes : x0, x1, y0, y1, z0, z1
	local cf, s = p.CFrame, p.Size
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local c = cf.Position
	return c.X - hx, c.X + hx, c.Y - hy, c.Y + hy, c.Z - hz, c.Z + hz
end
local function ovl(a0, a1, b0, b1) return math.max(0, math.min(a1, b1) - math.max(a0, b0)) end
local function obbMur(p, dx) -- rectangle du mur dans le plan (x, z), tourne autour de Y
	local cf = p.CFrame
	local r = cf.RightVector
	local n = math.sqrt(r.X * r.X + r.Z * r.Z)
	if n < 1e-6 then n = 1 end
	return { cx = cf.Position.X + dx, cz = cf.Position.Z, ax = r.X / n, az = r.Z / n, hx = p.Size.X / 2, hz = p.Size.Z / 2 }
end
local function obbAABB(x0, x1, z0, z1) return { cx = (x0 + x1) / 2, cz = (z0 + z1) / 2, ax = 1, az = 0, hx = (x1 - x0) / 2, hz = (z1 - z0) / 2 } end
local function proj(o, ax, az)
	local c = o.cx * ax + o.cz * az
	local r = o.hx * math.abs(o.ax * ax + o.az * az) + o.hz * math.abs(-o.az * ax + o.ax * az)
	return c - r, c + r
end
local function overlap2(a, b) -- separation sur les 4 axes, a EPS pres
	local axes = { { a.ax, a.az }, { -a.az, a.ax }, { b.ax, b.az }, { -b.az, b.ax } }
	for _, ax in axes do
		local a0, a1 = proj(a, ax[1], ax[2])
		local b0, b1 = proj(b, ax[1], ax[2])
		if a1 <= b0 + EPS or b1 <= a0 + EPS then return false end
	end
	return true
end
local function demiX(o) return o.hx * math.abs(o.ax) + o.hz * math.abs(o.az) end
local function chemin(store, inst)
	local t, o = {}, inst
	while o and o ~= store do table.insert(t, 1, o.Name); o = o.Parent end
	return table.concat(t, "/")
end

local FIXE = { Window = true, WindowFractured = true, Shutter = true, Door = true, Bounds = true, SignPart = true, Salle_Z2 = true, Enseigne_Pirate = true }
local function estFixe(n) return FIXE[n] or n:match("^ShelfSlot_") ~= nil or n == "GuardSpawn" or n == "InfoPoint" or n == "ReqSignPoint" or n == "HealthBarPoint" end

local function classer(store) -- { moved = { {inst, kind, parts} }, fixed = { inst } , inconnus = {} }
	local moved, fixed, inconnus = {}, {}, {}
	for _, c in store:GetChildren() do
		if estFixe(c.Name) or c:IsA("Attachment") then
			fixed[#fixed + 1] = c
		elseif c:IsA("MeshPart") then
			moved[#moved + 1] = { inst = c, kind = "maillage", parts = { c } }
		elseif c:IsA("BasePart") then
			moved[#moved + 1] = { inst = c, kind = "piece", parts = { c } }
		elseif c:IsA("Model") then
			local ps = {}
			for _, d in c:GetDescendants() do if d:IsA("BasePart") then ps[#ps + 1] = d end end
			moved[#moved + 1] = { inst = c, kind = "modele", parts = ps }
		else
			inconnus[#inconnus + 1] = c
		end
	end
	local salle = store:FindFirstChild("Salle_Z2")
	local cc = salle and salle:FindFirstChild("Collision_Coque")
	local nMurs = 0
	if cc then
		for _, m in cc:GetChildren() do
			if m:IsA("BasePart") then moved[#moved + 1] = { inst = m, kind = "mur", parts = { m } }; nMurs += 1 end
		end
	end
	return { moved = moved, fixed = fixed, inconnus = inconnus, nMurs = nMurs }
end

local function signature(fixed) -- somme des positions de tout ce qui ne doit pas bouger
	local n, sx, sy, sz = 0, 0, 0, 0
	for _, o in fixed do
		local list = o:IsA("BasePart") and { o } or {}
		for _, d in o:GetDescendants() do if d:IsA("BasePart") then list[#list + 1] = d end end
		for _, p in list do
			if not (p.Parent and p.Parent.Name == "Collision_Coque") then -- ces murs bougent avec la coque
				local pos = p.Position
				n += 1; sx += pos.X; sy += pos.Y; sz += pos.Z
			end
		end
	end
	return n, sx, sy, sz
end

local function gateX(k)
	local g = workspace:FindFirstChild("Greybox")
	local c = g and g:FindFirstChild("Corridor")
	local zk = c and c:FindFirstChild("Zone_" .. k)
	local m = zk and zk:FindFirstChild("ZoneGate_" .. k)
	return m and m:GetPivot().Position.X or nil
end

local function tire(from, to, rp)
	local ex = rp.FilterDescendantsInstances
	for _ = 1, 8 do
		local r = workspace:Raycast(from, to - from, rp)
		if r and r.Instance.Transparency >= 0.9 then ex[#ex + 1] = r.Instance; rp.FilterDescendantsInstances = ex else return r end
	end
	return nil
end
local function rayons(store, win)
	local s = win.Position.Z > 0 and 1 or -1
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = { win }
	for _, n in { "WindowFractured", "Shutter", "Bounds" } do local o = store:FindFirstChild(n); if o then ex[#ex + 1] = o end end
	for _, c in store:GetChildren() do if c:IsA("MeshPart") then ex[#ex + 1] = c end end -- collision en boite : pas un obstacle
	rp.FilterDescendantsInstances = ex
	rp.RespectCanCollide = false
	local ar, tot = 0, 0
	for i = 0, 20 do
		for j = 0, 14 do
			local px = win.Position.X + (i / 20 - 0.5) * (win.Size.X - 1)
			local py = win.Position.Y + (j / 14 - 0.5) * (win.Size.Y - 1)
			local from = Vector3.new(px, py, s * 20)
			local to = Vector3.new(px, py, win.Position.Z - s * 0.5)
			local r = tire(from, to, rp)
			tot += 1
			if r and (r.Position - to).Magnitude > 1.2 then ar += 1 end
		end
	end
	return ar, tot
end

-- ---------------------------------------------------------------- mesure d'un navire
local function mesure(store)
	local R = { nom = store.Name }
	local win = store:FindFirstChild("Window")
	local bounds = store:FindFirstChild("Bounds")
	if not (win and win:IsA("BasePart") and bounds and bounds:IsA("BasePart")) then R.err = "Window ou Bounds absent"; return R end
	R.win, R.bounds, R.store = win, bounds, store
	R.wx = win.Position.X
	R.hw = win.Size.X / 2
	R.s = win.Position.Z > 0 and 1 or -1
	local cl = classer(store)
	R.cl = cl
	-- BOITE : maillages Role = coque, en x
	local bx0, bx1, nCoque = math.huge, -math.huge, 0
	local ax0, ax1 = math.huge, -math.huge
	for _, e in cl.moved do
		if e.kind == "maillage" then
			local x0, x1 = ext(e.inst)
			ax0 = math.min(ax0, x0); ax1 = math.max(ax1, x1)
			if e.inst:GetAttribute("Role") == "coque" then bx0 = math.min(bx0, x0); bx1 = math.max(bx1, x1); nCoque += 1 end
		end
	end
	R.nCoque, R.bx0, R.bx1, R.ax0, R.ax1 = nCoque, bx0, bx1, ax0, ax1
	R.boiteC = nCoque > 0 and (bx0 + bx1) / 2 or R.wx
	R.dBoite = R.wx - R.boiteC
	-- VUE : coins des murs de coque (plan reel) vus de l'oeil
	local pts = {}
	for _, e in cl.moved do
		if e.kind == "mur" then
			local o = obbMur(e.inst, 0)
			for _, a in { -1, 1 } do
				for _, b in { -1, 1 } do
					pts[#pts + 1] = { x = o.cx + a * o.hx * o.ax + b * o.hz * -o.az, z = o.cz + a * o.hx * o.az + b * o.hz * o.ax }
				end
			end
		end
	end
	R.pts = pts
	local function vue(ez)
		local function f(d)
			local mx, mn = -math.huge, math.huge
			for _, p in pts do
				local dep = R.s * (p.z - ez)
				if dep > 1 then
					local t = (p.x + d - R.wx) / dep
					if t > mx then mx = t end
					if t < mn then mn = t end
				end
			end
			return mx, mn
		end
		local lo, hi = -80, 80
		for _ = 1, 60 do
			local m = (lo + hi) / 2
			local mx, mn = f(m)
			if mx + mn > 0 then hi = m else lo = m end
		end
		local mx0, mn0 = f(0)
		return (lo + hi) / 2, mx0, mn0
	end
	R.vue = vue
	if #pts > 0 then
		R.dVue, R.tR, R.tL = vue(EYE_Z)
	else
		R.dVue = nil
	end
	-- ouverture de la coque au droit de la vitre : murs dans le plan de la vitre, a cheval sur x de la vitre, au-dessus ou au-dessous du verre
	local wy0, wy1 = win.Position.Y - win.Size.Y / 2, win.Position.Y + win.Size.Y / 2
	local o0, o1 = math.huge, -math.huge
	for _, e in cl.moved do
		if e.kind == "mur" then
			local o = obbMur(e.inst, 0)
			local x0, x1 = o.cx - demiX(o), o.cx + demiX(o)
			local dep = R.s * (o.cz - win.Position.Z)
			local ey0, ey1 = e.inst.Position.Y - e.inst.Size.Y / 2, e.inst.Position.Y + e.inst.Size.Y / 2
			local chevauche = ovl(ey0, ey1, wy0 + 0.05, wy1 - 0.05) > 0
			if math.abs(dep) < 4 and x0 <= R.wx and x1 >= R.wx and not chevauche then o0 = math.min(o0, x0); o1 = math.max(o1, x1) end
		end
	end
	if o1 > o0 then R.o0, R.o1 = o0, o1 end
	-- volume a garder libre devant (et dans) la vitre
	local zf = win.Position.Z - R.s * win.Size.Z / 2 -- face rue
	local zb = win.Position.Z + R.s * win.Size.Z / 2
	R.gx0, R.gx1 = R.wx - R.hw, R.wx + R.hw
	R.gy0, R.gy1 = wy0 + 0.05, wy1 - 0.05
	R.gz0, R.gz1 = math.min(zb, zf - R.s * DEGAGEMENT), math.max(zb, zf - R.s * DEGAGEMENT)
	return R
end

-- vitre masquee par les pieces deplacees, pour un decalage dx (longueur de x masquee ; maillages non testables)
local function masque(R, dx)
	local total, noms = 0, {}
	local glass = obbAABB(R.gx0, R.gx1, R.gz0, R.gz1)
	for _, e in R.cl.moved do
		if e.kind == "mur" then
			local p = e.inst
			local ey0, ey1 = p.Position.Y - p.Size.Y / 2, p.Position.Y + p.Size.Y / 2
			if ovl(ey0, ey1, R.gy0, R.gy1) > 0 then
				local o = obbMur(p, dx)
				if overlap2(o, glass) then
					local c = ovl(o.cx - demiX(o), o.cx + demiX(o), R.gx0, R.gx1)
					if c > 0 then total += c; noms[#noms + 1] = p.Name end
				end
			end
		elseif e.kind == "piece" then
			for _, p in e.parts do
				local x0, x1, y0, y1, z0, z1 = ext(p)
				if ovl(y0, y1, R.gy0, R.gy1) > 0 and ovl(z0, z1, R.gz0, R.gz1) > 0 then
					local c = ovl(x0 + dx, x1 + dx, R.gx0, R.gx1)
					if c > 0 then total += c; noms[#noms + 1] = p.Name end
				end
			end
		end
	end
	return total, noms
end
local function ouvertureCouvre(R, dx)
	if not R.o0 then return nil end
	return ovl(R.o0 + dx, R.o1 + dx, R.gx0, R.gx1)
end
local function murEnSalle(R, dx) -- murs qui entrent dans Bounds retrecie de 1
	local b = R.bounds
	local x0, x1, _, _, z0, z1 = ext(b)
	local sal = obbAABB(x0 + 1, x1 - 1, z0 + 1, z1 - 1)
	local set = {}
	for _, e in R.cl.moved do
		if e.kind == "mur" and overlap2(obbMur(e.inst, dx), sal) then set[e.inst.Name] = true end
	end
	return set
end
local function zoneEtVoisins(R, dx)
	local x0, x1 = math.huge, -math.huge
	for _, e in R.cl.moved do
		for _, p in e.parts do
			local a, b = ext(p)
			x0 = math.min(x0, a); x1 = math.max(x1, b)
		end
	end
	x0 += dx; x1 += dx
	local zone = tonumber(R.store:GetAttribute("Zone")) or 2
	local g0, g1 = gateX(zone), gateX(zone + 1)
	local pb = {}
	if g0 and x0 < g0 + 1 then pb[#pb + 1] = ("coque a x %s, avant la porte de la zone %d (%s)"):format(f1(x0), zone, f1(g0)) end
	if g1 and x1 > g1 - 1 then pb[#pb + 1] = ("coque a x %s, apres la porte suivante (%s)"):format(f1(x1), f1(g1)) end
	for _, m in COL:GetTagged("NPCStore") do
		if m ~= R.store and m:IsA("Model") and tonumber(m:GetAttribute("Zone")) ~= zone then
			local b = m:FindFirstChild("Bounds")
			if b and b:IsA("BasePart") then
				local bx0, bx1, _, _, bz0, bz1 = ext(b)
				local sameSide = (bz0 + bz1) / 2 * R.s > 0
				if sameSide and ovl(x0, x1, bx0, bx1) > 0 then pb[#pb + 1] = ("recouvre les Bounds de %s (zone %s)"):format(m.Name, tostring(m:GetAttribute("Zone"))) end
			end
		end
	end
	return x0, x1, g0, g1, pb
end
local function plageNouveaux(R, dx) -- information : decor de plage touche par un mur de coque decale et pas avant
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include
	local liste = {}
	for _, n in { "Decor_Plage", "Decor_Plage_V2", "Decor_Plage_V3", "Figurants" } do local f = z2:FindFirstChild(n); if f then liste[#liste + 1] = f end end
	op.FilterDescendantsInstances = liste
	op.RespectCanCollide = false
	local nouveaux = {}
	for _, e in R.cl.moved do
		if e.kind == "mur" and #liste > 0 then
			local p = e.inst
			local avant = {}
			for _, q in workspace:GetPartBoundsInBox(p.CFrame, p.Size, op) do avant[q] = true end
			for _, q in workspace:GetPartBoundsInBox(p.CFrame + Vector3.new(dx, 0, 0), p.Size, op) do
				if not avant[q] then nouveaux[q.Name .. " (" .. p.Name .. ")"] = true end
			end
		end
	end
	local t = {}
	for k in nouveaux do t[#t + 1] = k end
	table.sort(t)
	return t
end

-- tous les controles pour un decalage dx ; renvoie ok, lignes
local function controle(R, dx, base)
	local ok, lines = true, {}
	local function ko(s) ok = false; lines[#lines + 1] = "   ECHEC " .. s end
	local function bon(s) lines[#lines + 1] = "   ok    " .. s end
	if math.abs(dx) > ECART_MAX then ko(("ecart %s au-dela de ECART_MAX %s"):format(f1(dx), f1(ECART_MAX))) end
	local m1 = masque(R, dx)
	if m1 <= base.masque + 0.25 then bon(("vitre masquee par la coque et les pieces deplacees : %s de large (avant %s), degagement %s"):format(f1(m1), f1(base.masque), f1(DEGAGEMENT)))
	else ko(("vitre davantage masquee : %s de large (avant %s)"):format(f1(m1), f1(base.masque))) end
	local oc = ouvertureCouvre(R, dx)
	if oc == nil then lines[#lines + 1] = "   ?     ouverture de la coque introuvable (pas de mur a cheval sur la vitre) : non verifie"
	elseif oc >= base.ouverture - 0.1 then bon(("ouverture de la coque : %s de la vitre (%s) couverts (avant %s)"):format(f1(oc), f1(2 * R.hw), f1(base.ouverture)))
	else ko(("l'ouverture de la coque ne couvre plus que %s de la vitre (%s), avant %s : la coque masque le verre"):format(f1(oc), f1(2 * R.hw), f1(base.ouverture))) end
	local en = murEnSalle(R, dx)
	local nouveaux = {}
	for n in en do if not base.salle[n] then nouveaux[#nouveaux + 1] = n end end
	table.sort(nouveaux)
	if #nouveaux == 0 then bon("aucun mur de coque ne traverse la salle (Bounds retrecie de 1)") else ko("murs de coque qui entrent dans la salle : " .. table.concat(nouveaux, ", ")) end
	local x0, x1, g0, g1, pb = zoneEtVoisins(R, dx)
	if #pb == 0 then bon(("dans la zone : pieces deplacees de x %s a %s (portes %s et %s)"):format(f1(x0), f1(x1), g0 and f1(g0) or "?", g1 and f1(g1) or "?"))
	else for _, s in pb do ko(s) end end
	return ok, lines
end

-- ---------------------------------------------------------------- DRY / ECRITURE
local R, resultats = {}, {}
for _, def in STORES do
	local store = mail:FindFirstChild(def.nom)
	if not store then note("! " .. def.nom .. " absent"); return fin() end
	if store:GetAttribute("Map036C_dx") ~= nil then note("! " .. def.nom .. " : deja decale (Map036C_dx = " .. tostring(store:GetAttribute("Map036C_dx")) .. "), RESTAURER d'abord."); return fin() end
	local r = mesure(store)
	if r.err then note("! " .. def.nom .. " : " .. r.err); return fin() end
	r.def = def
	R[#R + 1] = r
end

local tousOk = true
for _, r in R do
	local cl = r.cl
	local nm, nme, npi, nmo = 0, 0, 0, 0
	for _, e in cl.moved do
		if e.kind == "maillage" then nme += 1 elseif e.kind == "mur" then nm += 1 elseif e.kind == "piece" then npi += 1 else nmo += 1 end
	end
	note(("%s : vitre x %s (verre %s de large, face rue z %s), WorldPivot %s"):format(r.nom, f1(r.wx), f1(2 * r.hw), f1(r.win.Position.Z - r.s * r.win.Size.Z / 2), tostring(r.store:GetPivot().Position)))
	note(("   BOUGENT : %d maillages, %d murs Collision_Coque, %d pieces (bouchons...), %d sous-modeles ; NE BOUGENT PAS : %d objets (Window, WindowFractured, Shutter, Door, Bounds, SignPart, Enseigne_Pirate, Salle_Z2 hors Collision_Coque, rayons ShelfSlot...)"):format(nme, nm, npi, nmo, #cl.fixed))
	if #cl.inconnus > 0 then local t = {}; for _, o in cl.inconnus do t[#t + 1] = o.Name end; note("   ! enfants inconnus, non deplaces : " .. table.concat(t, ", ")) end
	note(("   BOITE (%d maillages Role=coque) : x %s a %s, centre %s, soit %s du centre de la vitre ; tous les maillages (mats, voiles compris) : x %s a %s, centre %s"):format(r.nCoque, f1(r.bx0), f1(r.bx1), f1(r.boiteC), f1(r.boiteC - r.wx), f1(r.ax0), f1(r.ax1), f1((r.ax0 + r.ax1) / 2)))
	if r.dVue then
		local function sens(d) return d > 0 and "vers +x" or "vers -x" end
		note(("   VUE (oeil au centre de la chaussee, z %s) : tangente du bord droit %s (%s deg), du bord gauche %s (%s deg) ; ecart qui les egalise : %s (%s)"):format(f1(EYE_Z), f1(r.tR), f1(math.deg(math.atan(r.tR))), f1(r.tL), f1(math.deg(math.atan(r.tL))), f1(r.dVue), sens(r.dVue)))
		local t = {}
		for _, ez in { -r.s * 50, 0, r.s * 40 } do local d = r.vue(ez); t[#t + 1] = ("oeil z %s : %s"):format(f1(ez), f1(d)) end
		note("   sensibilite a la place de l'oeil : " .. table.concat(t, " ; "))
	else
		note("   ! aucun mur Collision_Coque : VUE impossible")
	end
	local dx
	if ECART_FORCE and ECART_FORCE[r.def.cle] then dx = ECART_FORCE[r.def.cle]; note(("   ecart IMPOSE par ECART_FORCE : %s"):format(f1(dx)))
	elseif METHODE == "BOITE" then dx = r.dBoite
	else dx = r.dVue or 0 end
	r.dxVoulu = dx
	r.base = { masque = (masque(r, 0)), ouverture = ouvertureCouvre(r, 0) or 0, salle = murEnSalle(r, 0) }
	local a0, t0 = rayons(r.store, r.win)
	note(("   rayons rue -> vitre (obstacles fixes, maillages exclus) : %d / %d arretes"):format(a0, t0))
	if a0 > 0 then tousOk = false; note("   ECHEC : des obstacles sont deja devant la vitre") end
	if r.o0 then note(("   ouverture de la coque (murs a cheval sur la vitre) : x %s a %s, largeur %s pour un verre de %s"):format(f1(r.o0), f1(r.o1), f1(r.o1 - r.o0), f1(2 * r.hw))) end
	-- ecart maximal qui passe, par pas de 0,25, dans le sens de l'ecart voulu
	local sgn = dx >= 0 and 1 or -1
	local best = 0
	for k = 1, math.floor(ECART_MAX / 0.25) do
		local d = sgn * k * 0.25
		local ok1 = controle(r, d, r.base)
		if ok1 then best = d else break end
	end
	r.dxMax = best
	note(("   ecart voulu %s ; plus grand ecart qui passe les controles (sens identique) : %s"):format(f1(dx), f1(best)))
	local applique = dx
	if APPLIQUER == "MAX" then applique = best end
	r.dxApplique = applique
	local ok, lines = controle(r, applique, r.base)
	note(("   CONTROLES pour l'ecart %s :"):format(f1(applique)))
	for _, l in lines do note(l) end
	if APPLIQUER == "MAX" and math.abs(applique) < MAX_MIN then ok = false; note(("   ECHEC : ecart max %s sous le minimum utile %s"):format(f1(applique), f1(MAX_MIN))) end
	r.ok = ok
	if not ok then tousOk = false end
	local nv = plageNouveaux(r, applique)
	note(("   information : %d recouvrement(s) nouveau(x) mur de coque / decor de plage%s"):format(#nv, #nv > 0 and " : " .. table.concat(nv, ", ", 1, math.min(#nv, 12)) or ""))
	note(("   >>> ECART %s : %s %s"):format(r.nom, f1(applique), ok and "(controles passes)" or "(REFUSE)"))
end

if not WRITE then
	note(tousOk and "[CENTRER] DRY_RUN termine : tous les controles passent, ecriture possible (DRY_RUN = false)." or "[CENTRER] DRY_RUN termine : au moins un controle echoue, l'ecriture serait REFUSEE (ATOMIQUE : aucun navire ne bouge).")
	return fin()
end
if ATOMIQUE and not tousOk then note("[CENTRER] ARRET : controles non passes, rien ecrit."); return fin() end

if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SS end
if MB:FindFirstChild(NOM_SAUV) then note("ARRET : MapBackups/" .. NOM_SAUV .. " existe deja (RESTAURER d'abord)."); return fin() end
local bk = Instance.new("Folder"); bk.Name = NOM_SAUV; bk.Parent = MB
local rec = CS:TryBeginRecording("MAP036_navire_centrer")
for _, r in R do
	if r.ok then
		local dos = Instance.new("Folder"); dos.Name = r.nom; dos.Parent = bk
		local pv = r.store:GetPivot()
		dos:SetAttribute("Map036C_Pivot", pv)
		for _, e in r.cl.moved do
			local c = e.inst:Clone()
			c:SetAttribute("Map036C_Chemin", chemin(r.store, e.inst))
			c.Parent = dos
		end
		local n0, sx0, sy0, sz0 = signature(r.cl.fixed)
		local dx = r.dxApplique
		for _, e in r.cl.moved do
			if e.inst:IsA("Model") then e.inst:PivotTo(e.inst:GetPivot() + Vector3.new(dx, 0, 0))
			else e.inst.CFrame = e.inst.CFrame + Vector3.new(dx, 0, 0) end
		end
		r.store.WorldPivot = pv -- la vitrine ne bouge pas : pivot du magasin conserve
		r.store:SetAttribute("Map036C_dx", dx)
		local n1, sx1, sy1, sz1 = signature(r.cl.fixed)
		local derive = math.abs(sx1 - sx0) + math.abs(sy1 - sy0) + math.abs(sz1 - sz0)
		note(("%s : decale de %s (en x), %d pieces, %d murs ; sauvegarde MapBackups/%s/%s ; WorldPivot %s (avant %s) ; objets fixes : %d pieces, derive de position %s (attendue 0) ; vitre x %s (avant %s)"):format(
			r.nom, f1(dx), #r.cl.moved - r.cl.nMurs, r.cl.nMurs, NOM_SAUV, r.nom, tostring(r.store:GetPivot().Position), tostring(pv.Position), n1, f1(derive), f1(r.win.Position.X), f1(r.wx)))
		if derive > 0.001 or n1 ~= n0 then note("   ! un objet du contrat a bouge : RESTAURER") end
		if math.abs(r.win.Position.X - r.wx) > 0.001 then note("   ! LA VITRE A BOUGE : RESTAURER") end
		-- releve apres : ecart residuel de la VUE et boite
		local re = mesure(r.store)
		if re.dVue then note(("   apres : ecart VUE residuel %s (0 = equilibre), boite de la coque a %s du centre de la vitre"):format(f1(re.dVue), f1(re.boiteC - re.wx))) end
		local a1, t1 = rayons(r.store, r.win)
		note(("   apres : rayons rue -> vitre %d / %d arretes"):format(a1, t1))
	end
end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note("[CENTRER] FAIT. Prendre la capture de face de chaque navire (la vitre doit etre au milieu de la coque), lancer map036_99_controle.luau (vitre au milieu de la zone) et zfight_check.")
return fin()

--!nocheck
-- MAP-008, script 01 : zone 1 de 200 a 160 de long (map-zones, 08/12). A lancer en Edit dans le DEV, SANS Play, par l'executant Studio.
-- Ordre : map008_00_controles (mesure avant), 01, 02, 03, puis map008_00_controles (mesure apres).
-- Ce que fait ce script (pilote Workspace/_PROTO_ZONE1_LONG, rien d'autre) :
--   * retire 20 studs a chaque bout de la rue (x 2430-2450 et 2610-2630) ; les deux magasins (x 2471-2589) ne bougent pas : 21 de marge de chaque cote ;
--   * sols et pieces plates : etendue recalee par la fonction W (bandes retirees, le reste glisse de 20) ; une piece plate qui deborde est RACCOURCIE, pas coupee en deux ;
--   * le bloc ouest (repere du hub, voisin cote hub...) glisse de +20, le bloc est (porte d'Entree_Londres, voisin cote Londres...) de -20, comme la zone 2 (script 02) ;
--   * objets isoles dont le centre est dans une bande : supprimes (liste au compte rendu) ; depart, ligne de sortie, portique, panneaux, chateau d'eau : decales vers l'interieur ;
--   * apres le deplacement, tout petit decor (maison, square, etal...) qui chevauche un bloc decale est retire aussi (liste au compte rendu) ;
--   * jamais touches : PROTO_Z1_Superette, PROTO_Z1_Kiosque, Witnesses, tout modele avec un Humanoid.
-- Sauvegarde : ServerStorage/MapBackups/<date>_MAP008_zone1_160 (pilote entier). Deuxieme lancement : refuse (attribut MAP008_LEN) ; pour rejouer, restaurer la sauvegarde.
-- Ni Script, ni Highlight, ni tag, ni attribut de jeu (seul attribut : MAP008_LEN sur le dossier du pilote). Lighting et Workspace/Map intacts.
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE1_LONG"
local APPLIQUER = true               -- false : mesure et liste ce qui serait fait, ne change rien (la sauvegarde est tout de meme faite)
local OLD_MIN, OLD_MAX, CUT = 2430, 2630, 20
local NEW_MIN, NEW_MAX = OLD_MIN + CUT, OLD_MAX - CUT
local ATOMIC_MAX = 100               -- un Model plus etroit que ca est decide d'un bloc (par son centre)
local MAX_SUPPR = 0.25               -- arret si plus de 25 % des pieces du pilote seraient supprimees
local PROTEGES = { PROTO_Z1_Superette = true, PROTO_Z1_Kiosque = true, Witnesses = true }
local MOVIBLES = { StartLine = true, ExitLine = true, Gate = true, WelcomeSign = true, TownMap = true, ChateauDEau = true, TruckSpawn_Repere = true }
local DEL_PREF = { "Maison_", "Square_", "Etal_", "Banc", "Lamp_", "Caddie_", "Terrasse_", "AbriBus", "Cone", "Immeuble_", "Fanions", "Poubelle", "Velo" }
local DATE = os.date("!%Y-%m-%d")

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP008 01] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not pilote or not pilote:FindFirstChild("PROTO_Z1_Superette") or not pilote:FindFirstChild("PROTO_Z1_Kiosque") then
	note("[MAP008 01] ARRET : pilote de la zone 1 introuvable ou sans ses deux magasins. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute("MAP008_LEN") then
	note("[MAP008 01] ARRET : deja applique (MAP008_LEN = " .. tostring(pilote:GetAttribute("MAP008_LEN")) .. "). Pour rejouer, restaurer la sauvegarde ..._MAP008_zone1_160.")
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
CS:SetWaypoint("map008_01 debut")

-- ---------------------------------------------------------------- sauvegarde
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = ("%s_MAP008_zone1_160"):format(DATE)
local nm, kk = bname, 1
while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
note(("[MAP008 01] sauvegarde : MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))

-- ---------------------------------------------------------------- outils
local function aabb(p)
	local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = p.CFrame:GetComponents()
	local s = p.Size
	local hx = (math.abs(r00) * s.X + math.abs(r01) * s.Y + math.abs(r02) * s.Z) / 2
	local hy = (math.abs(r10) * s.X + math.abs(r11) * s.Y + math.abs(r12) * s.Z) / 2
	local hz = (math.abs(r20) * s.X + math.abs(r21) * s.Y + math.abs(r22) * s.Z) / 2
	return x - hx, x + hx, y - hy, y + hy, z - hz, z + hz
end
local function partsOf(inst)
	local t = {}
	if inst:IsA("BasePart") then t[1] = inst end
	for _, d in inst:GetDescendants() do if d:IsA("BasePart") then t[#t + 1] = d end end
	return t
end
local function extent(inst)
	local xa, xb, ya, yb, za, zb = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
	local n = 0
	for _, p in partsOf(inst) do
		local a, b, c, d, e, f = aabb(p)
		if a < xa then xa = a end
		if b > xb then xb = b end
		if c < ya then ya = c end
		if d > yb then yb = d end
		if e < za then za = e end
		if f > zb then zb = f end
		n += 1
	end
	if n == 0 then return nil end
	return { xa = xa, xb = xb, ya = ya, yb = yb, za = za, zb = zb, n = n }
end
local function shift(inst, dx)
	local v = Vector3.new(dx, 0, 0)
	for _, p in partsOf(inst) do p.CFrame = p.CFrame + v end
end
-- la fonction W : ou finit un point x apres le raccourcissement
local function W(x)
	if x <= OLD_MIN then return x + CUT
	elseif x <= NEW_MIN then return NEW_MIN
	elseif x <= NEW_MAX then return x
	elseif x < OLD_MAX then return NEW_MAX
	else return x - CUT end
end
-- axe de la piece plate : "X" (taille X le long de la rue), "Z" (tournee de 90), nil sinon
local function slabAxis(p, e)
	if not p:IsA("Part") or p.Shape ~= Enum.PartType.Block then return nil end
	local cf = p.CFrame
	if math.abs(cf.UpVector.Y) < 0.999 then return nil end
	local axis
	if math.abs(cf.RightVector.X) > 0.999 then axis = "X" elseif math.abs(cf.RightVector.Z) > 0.999 then axis = "Z" else return nil end
	local xlen = e.xb - e.xa
	local th, top = p.Size.Y, e.yb
	local thin = th <= 3 and top <= 3.5 and xlen >= 6
	local slab = xlen >= 20 and th <= 12 and top <= 12
	if not (thin or slab) then return nil end
	for _, c in p:GetChildren() do
		if c:IsA("SurfaceGui") or c:IsA("Decal") or c:IsA("Texture") or c:IsA("SurfaceAppearance") then return nil end
	end
	return axis
end
local function deletable(name)
	for _, pre in DEL_PREF do if name:sub(1, #pre) == pre then return true end end
	return false
end

-- ---------------------------------------------------------------- mesures avant
local function lengthOf(names)
	local xa, xb = math.huge, -math.huge
	for _, n in names do
		local f = pilote:FindFirstChild(n)
		if f then
			local e = extent(f)
			if e then xa = math.min(xa, e.xa); xb = math.max(xb, e.xb) end
		end
	end
	return xa, xb
end
local SOLS = { "Street_Zone1", "Sol_Greybox", "Decor_Allonge", "Neighborhood_Ground" }
local a0, b0 = lengthOf(SOLS)
local totalParts = #partsOf(pilote)
local shopsAvant = {}
for _, n in { "PROTO_Z1_Superette", "PROTO_Z1_Kiosque" } do
	local m = pilote[n]
	local e = extent(m)
	shopsAvant[n] = { desc = #m:GetDescendants(), xa = e.xa, xb = e.xb }
end
note(("[MAP008 01] avant : sols %.1f a %.1f (%.1f de long) ; %d pieces dans le pilote ; magasins %.1f a %.1f."):format(a0, b0, b0 - a0, totalParts,
	math.min(shopsAvant.PROTO_Z1_Superette.xa, shopsAvant.PROTO_Z1_Kiosque.xa), math.max(shopsAvant.PROTO_Z1_Superette.xb, shopsAvant.PROTO_Z1_Kiosque.xb)))

-- ---------------------------------------------------------------- plan (rien n'est change dans cette partie)
local ops = {}          -- { t = "shift"|"resize"|"del", ... }
local keepNear = {}     -- petit decor garde pres des bouts : a tester contre les blocs decales
local movedUnits = {}
local stats = { shiftW = 0, shiftE = 0, mov = 0, del = 0, delParts = 0, slab = 0, slabDel = 0, keepIn = 0, protege = 0 }
local plan = {}         -- lignes de compte rendu
local function classify(c, name)
	if c < OLD_MIN then return "west" end
	if c > OLD_MAX then return "east" end
	if c < NEW_MIN then return MOVIBLES[name] and "movw" or "del" end
	if c > NEW_MAX then return MOVIBLES[name] and "move" or "del" end
	return "keep"
end
local function handleUnit(inst, e)
	local c = (e.xa + e.xb) / 2
	local k = classify(c, inst.Name)
	if k == "west" then
		ops[#ops + 1] = { t = "shift", inst = inst, dx = CUT }; stats.shiftW += 1; movedUnits[#movedUnits + 1] = inst
	elseif k == "east" then
		ops[#ops + 1] = { t = "shift", inst = inst, dx = -CUT }; stats.shiftE += 1; movedUnits[#movedUnits + 1] = inst
	elseif k == "movw" then
		ops[#ops + 1] = { t = "shift", inst = inst, dx = math.max(0, NEW_MIN + 0.1 - e.xa) }; stats.mov += 1; movedUnits[#movedUnits + 1] = inst
		plan[#plan + 1] = "decale vers l'interieur : " .. inst:GetFullName()
	elseif k == "move" then
		ops[#ops + 1] = { t = "shift", inst = inst, dx = math.min(0, NEW_MAX - 0.1 - e.xb) }; stats.mov += 1; movedUnits[#movedUnits + 1] = inst
		plan[#plan + 1] = "decale vers l'interieur : " .. inst:GetFullName()
	elseif k == "del" then
		ops[#ops + 1] = { t = "del", inst = inst }; stats.del += 1; stats.delParts += e.n
		plan[#plan + 1] = ("supprime (centre x %.1f) : %s"):format(c, inst:GetFullName())
	else
		if deletable(inst.Name) and (e.xa < NEW_MIN + 60 or e.xb > NEW_MAX - 60) then keepNear[#keepNear + 1] = inst end
	end
end
local function handlePart(p)
	local e = extent(p)
	if not e then return end
	local axis = slabAxis(p, e)
	if axis then
		local na, nb = W(e.xa), W(e.xb)
		if math.abs(na - e.xa) < 0.001 and math.abs(nb - e.xb) < 0.001 then return end
		if nb - na < 0.05 then
			ops[#ops + 1] = { t = "del", inst = p }; stats.slabDel += 1; stats.delParts += 1
		else
			ops[#ops + 1] = { t = "resize", p = p, axis = axis, na = na, nb = nb, ca = (e.xa + e.xb) / 2 }; stats.slab += 1
		end
		return
	end
	if e.xa >= NEW_MIN + 0.05 and e.xb <= NEW_MAX - 0.05 then return end
	handleUnit(p, e)
end
local function visit(inst)
	if inst.Parent == pilote and PROTEGES[inst.Name] then stats.protege += 1; return end
	if inst:IsA("BasePart") then handlePart(inst); return end
	if not (inst:IsA("Model") or inst:IsA("Folder")) then return end
	if inst:IsA("Model") and inst:FindFirstChildWhichIsA("Humanoid", true) then return end
	local e = extent(inst)
	if not e then return end
	if e.xa >= NEW_MIN + 60 and e.xb <= NEW_MAX - 60 then return end -- loin des bouts : rien a faire
	if inst:IsA("Model") then
		if e.xa >= NEW_MIN - 0.05 and e.xb <= NEW_MAX + 0.05 then
			stats.keepIn += 1
			if deletable(inst.Name) then keepNear[#keepNear + 1] = inst end
			return
		end
		if e.xb - e.xa <= ATOMIC_MAX then handleUnit(inst, e); return end
	end
	for _, c in inst:GetChildren() do visit(c) end
end
for _, c in pilote:GetChildren() do visit(c) end

note(("[MAP008 01] plan : %d blocs ouest +%d, %d blocs est -%d, %d objets decales vers l'interieur, %d objets supprimes (%d pieces), %d pieces plates raccourcies, %d pieces plates retirees."):format(
	stats.shiftW, CUT, stats.shiftE, CUT, stats.mov, stats.del, stats.delParts, stats.slab, stats.slabDel))
for _, l in plan do note("   " .. l) end
if stats.delParts / math.max(1, totalParts) > MAX_SUPPR then
	note(("[MAP008 01] ARRET : %d pieces a supprimer sur %d (> %d %%). Rien n'a ete change (sauvegarde faite)."):format(stats.delParts, totalParts, MAX_SUPPR * 100))
	return fin()
end
if not APPLIQUER then
	note("[MAP008 01] APPLIQUER = false : rien n'a ete change.")
	return fin()
end

-- ---------------------------------------------------------------- application
for _, o in ops do
	if o.t == "shift" then
		if math.abs(o.dx) > 0.0001 then shift(o.inst, o.dx) end
	elseif o.t == "resize" then
		local p = o.p
		local s = p.Size
		if o.axis == "X" then p.Size = Vector3.new(o.nb - o.na, s.Y, s.Z) else p.Size = Vector3.new(s.X, s.Y, o.nb - o.na) end
		p.CFrame = p.CFrame + Vector3.new((o.na + o.nb) / 2 - o.ca, 0, 0)
	end
end
local supprimes = {}
for _, o in ops do
	if o.t == "del" and o.inst.Parent then o.inst:Destroy() end
end

-- chevauchements : petit decor garde contre blocs decales (3 axes, penetration > 0,3)
local function pen(a1, a2, b1, b2) return math.min(a2, b2) - math.max(a1, b1) end
local mEx = {}
for _, m in movedUnits do
	if m.Parent then local e = extent(m); if e then mEx[#mEx + 1] = { inst = m, e = e } end end
end
local chev = 0
for _, k in keepNear do
	if k.Parent then
		local ke = extent(k)
		if ke then
			for _, m in mEx do
				local me = m.e
				if pen(ke.xa, ke.xb, me.xa, me.xb) > 0.3 and pen(ke.ya, ke.yb, me.ya, me.yb) > 0.3 and pen(ke.za, ke.zb, me.za, me.zb) > 0.3 then
					supprimes[#supprimes + 1] = ("%s (chevauche %s)"):format(k:GetFullName(), m.inst.Name)
					k:Destroy()
					chev += 1
					break
				end
			end
		end
	end
end
note(("[MAP008 01] decor retire parce qu'il chevauchait un bloc decale : %d"):format(chev))
for _, l in supprimes do note("   " .. l) end

-- ---------------------------------------------------------------- mesures apres
pilote:SetAttribute("MAP008_LEN", 160)
local a1, b1 = lengthOf(SOLS)
note(("[MAP008 01] apres : sols %.1f a %.1f = %.1f de long (cible 160 +-1) ; %d pieces (avant %d)."):format(a1, b1, b1 - a1, #partsOf(pilote), totalParts))
local okShops = true
for _, n in { "PROTO_Z1_Superette", "PROTO_Z1_Kiosque" } do
	local m = pilote[n]
	local e = extent(m)
	local d = #m:GetDescendants()
	local same = d == shopsAvant[n].desc and math.abs(e.xa - shopsAvant[n].xa) < 0.01 and math.abs(e.xb - shopsAvant[n].xb) < 0.01
	if not same then okShops = false end
	note(("   %s : %d descendants (avant %d), x %.2f a %.2f (avant %.2f a %.2f) %s"):format(n, d, shopsAvant[n].desc, e.xa, e.xb, shopsAvant[n].xa, shopsAvant[n].xb, same and "OK" or "DIFFERENT"))
end
local nScript, nHl = 0, 0
for _, d in pilote:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
end
note(("   scripts : %d, Highlight : %d (doivent etre 0) ; magasins inchanges : %s."):format(nScript, nHl, tostring(okShops)))
CS:SetWaypoint("map008_01 fin")
return fin()

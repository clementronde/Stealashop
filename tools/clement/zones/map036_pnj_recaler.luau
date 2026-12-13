--!nocheck
-- MAP-036 suite plan v2 (13/12) : RECALER LES PNJ « PERDUS » SUR LA NOUVELLE RUE. Demande de Clement : « revoir les PNJ qui sont perdus vu que la map a ete retrecie ».
-- Ce que le jeu lit dans la MAP pour placer et faire marcher ses PNJ (verifie dans src/, origin/main, lecture seule) :
--   * circuit des temoins et des passants : Map/Zone_<n>/WitnessPaths, des Attachments WitnessPath_01..06 poses sous une piece « Ancre » (WitnessService, PasserbyService, WitnessCrowdController,
--     Npc/WitnessLanes). Les 6 points de chaque zone etaient a |z| 92 (milieu du trottoir de 56, qui n'existe plus) et x +-70 autour de l'ancre : apres la v2 ils restent a leur place relative, donc
--     DANS les facades et, en zone 1, jusque dans le mur du hub (x 20). C'est le principal « PNJ perdu » ;
--   * les deux temoins de chaque zone : Map/Zone_<n>/Witnesses/NPC_Witness_Z<n>_0k (attribut WatchedStore). Poses a |z| 60 par la v2 ;
--   * les vigiles de nuit : points tagues NightPatrol (attributs Zone, Route, Mode...) ; un point dans le volume Bounds d'un magasin est ignore par le code ;
--   * le camion d'evenement et le coffre : points tagues TruckSpawn / FortuneVaultSpawn (Zone) ; le fourgon blinde suit les ZoneGate (pivots, deja recales) ;
--   * les vigiles de jour et leurs rondes : GuardSpawn, GuardPatrol_* et ShelfSlot DANS le magasin : ils suivent le magasin (homothetie 0,6), rien a faire ici.
-- Ce que le script fait (z = distance a l'axe de la rue, ROAD_Z = 52, 12 studs devant la face des vitres, hors du degagement de 7,2) :
--   A. WitnessPaths : l'ancre va au x moyen des vitrines de sa zone ; les 6 points : x = x d'origine x K (borne a la demi-zone - 14), z = +-ROAD_Z ; les points d'une meme zone ne se croisent pas.
--      L'origine est gardee dans l'attribut Map036_Pnj_Orig (premiere passe) : le script est rejouable, il repart toujours de l'origine ;
--   B. temoins : chacun va devant la vitrine qu'il regarde (WatchedStore), a ROAD_Z, tourne vers elle ;
--   C. NightPatrol : un point dans la bande de la rue ou dans un Bounds est ramene a |z| = ROAD_Z ; x borne dans sa zone ; les points de la route centrale (|z| <= 40) ne bougent pas ;
--   D. TruckSpawn, FortuneVaultSpawn : x borne dans la zone, z = 0 si la boite du camion deborderait de la chaussee ;
--   E. LISTE seulement : les autres PNJ (Humanoid) qui sont derriere une facade, hors d'un magasin, ou dans une piece solide.
-- Rien d'autre n'est touche : ni nom, ni tag, ni attribut du contrat (sauf Map036_Pnj_*), ni Lighting, ni src/. Garde DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement.
-- DRY_RUN = true par defaut ; sauvegarde ServerStorage/MapBackups/<date>_map036_pnj (positions avant) ; MODE = "RESTAURER" les remet.
-- A lancer APRES map036_zone_compresser.luau (toutes les zones) et AVANT bounds_serres.luau.
local DRY_RUN = true
local MODE = "RECALER" -- ou "RESTAURER"
local ZB = 64
local ROAD_Z = 52
local K = 0.6
local EDGE = 14           -- le dernier point du circuit est a EDGE studs de la porte de zone au moins
local DATE = "2026-12-13"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local Tags = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[PNJ] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[PNJ] ARRET : Play en cours, Edit seulement."); return fin() end
local Map = workspace:FindFirstChild("Map")
if not Map then note("[PNJ] ARRET : Workspace/Map absent."); return fin() end
local WRITE = not DRY_RUN
local BK_NAME = DATE .. "_map036_pnj"
local MB = SS:FindFirstChild("MapBackups")
note(("[PNJ] %s : %s"):format(MODE, WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)"))

-- ---------------------------------------------------------------- restaurer
if MODE == "RESTAURER" then
	local bk = MB and MB:FindFirstChild(BK_NAME)
	if not bk then note("ARRET : sauvegarde " .. BK_NAME .. " absente."); return fin() end
	local n = 0
	for _, v in bk:GetChildren() do
		if v:IsA("ObjectValue") and v.Value and v:FindFirstChild("CF") then
			n += 1
			if WRITE then
				local t, cf = v.Value, v.CF.Value
				if t:IsA("Attachment") then t.CFrame = cf elseif t:IsA("Model") then t:PivotTo(cf) elseif t:IsA("BasePart") then t.CFrame = cf end
				t:SetAttribute("Map036_Pnj_Orig", nil)
			end
		end
	end
	note(("[PNJ] RESTAURER %s : %d objets remis."):format(WRITE and "fait" or "(simulation)", n))
	return fin()
end

-- ---------------------------------------------------------------- mesures : portes de zone, magasins
local gateX = {}
for _, inst in Tags:GetTagged("ZoneGate") do
	local z = inst:GetAttribute("Zone")
	if type(z) == "number" and inst:IsDescendantOf(workspace) then
		local cf
		if inst:IsA("Model") then cf = inst:GetBoundingBox() elseif inst:IsA("BasePart") then cf = inst.CFrame end
		if cf then gateX[z] = cf.Position.X end
	end
end
for k = 1, 6 do if not gateX[k] then note(("[PNJ] ARRET : ZoneGate de la zone %d absente."):format(k)); return fin() end end
local cf6 = Map:FindFirstChild("Zone_6") and Map.Zone_6:FindFirstChild("Collision_Fin", true)
gateX[7] = (cf6 and cf6:IsA("BasePart")) and (cf6.Position.X + cf6.Size.X / 2) or (gateX[6] + 250)
local function aabb(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	return c.Position.X - hx, c.Position.X + hx, c.Position.Z - hz, c.Position.Z + hz
end
local stores, byName, winX = {}, {}, {}
for _, m in Tags:GetTagged("NPCStore") do
	if m:IsDescendantOf(Map) then
		stores[#stores + 1] = m
		byName[m.Name] = m
		local w = m:FindFirstChild("Window")
		local k = tonumber(m:GetAttribute("Zone"))
		if w and w:IsA("BasePart") and k then winX[k] = winX[k] or {}; table.insert(winX[k], w.Position.X) end
	end
end
local function inAnyBounds(p, pad)
	for _, m in stores do
		local b = m:FindFirstChild("Bounds")
		if b and b:IsA("BasePart") then
			local x0, x1, z0, z1 = aabb(b)
			if p.X > x0 - pad and p.X < x1 + pad and p.Z > z0 - pad and p.Z < z1 + pad then return m end
		end
	end
	return nil
end
local function zoneRange(k) return gateX[k], gateX[k + 1] end
local function zoneOfName(inst)
	local p = inst
	while p and p ~= workspace do
		local k = tostring(p.Name):match("^Zone_(%d)$")
		if k then return tonumber(k) end
		p = p.Parent
	end
	return nil
end
local function meanWin(k)
	local t = winX[k]
	if not t or #t == 0 then local a, b = zoneRange(k); return (a + b) / 2 end
	local s = 0
	for _, x in t do s += x end
	return s / #t
end
local function sgn(z) return z >= 0 and 1 or -1 end

-- ---------------------------------------------------------------- journal des changements (pour RESTAURER et le rapport)
local changes = {}
local function plan(inst, newCF, why)
	local cur
	if inst:IsA("Attachment") then cur = inst.CFrame elseif inst:IsA("Model") then cur = inst:GetPivot() else cur = inst.CFrame end
	changes[#changes + 1] = { inst = inst, from = cur, to = newCF, why = why }
end
local function blockerAt(p, ignore)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = ignore or {}
	op.RespectCanCollide = true
	local hits = workspace:GetPartBoundsInRadius(p, 1.8, op)
	for _, h in hits do
		if h.CanCollide and h.Transparency < 0.9 and h.Size.Magnitude < 2000 and not h:IsDescendantOf(Map:FindFirstChild("Bounds_Invisible") or workspace.Terrain) then return h end
	end
	return nil
end

-- ---------------------------------------------------------------- A. circuits des temoins et des passants
note("A. WitnessPaths (circuit des temoins, des passants et de la foule) :")
local nA = 0
for k = 1, 6 do
	local zf = Map:FindFirstChild("Zone_" .. k)
	local wp = zf and zf:FindFirstChild("WitnessPaths")
	if not wp then note(("   ! zone %d : pas de WitnessPaths"):format(k))
	else
		local lo, hi = zoneRange(k)
		local half = (hi - lo) / 2
		local cx = meanWin(k)
		local maxX = math.max(10, math.min(half - EDGE, cx - lo - EDGE, hi - cx - EDGE))
		for _, anc in wp:GetChildren() do
			if anc:IsA("BasePart") then
				local atts = {}
				for _, a in anc:GetChildren() do if a:IsA("Attachment") and a.Name:match("^WitnessPath_%d+$") then atts[#atts + 1] = a end end
				table.sort(atts, function(a, b) return a.Name < b.Name end)
				if #atts >= 2 then
					plan(anc, CFrame.new(cx, anc.Position.Y, 0) * (anc.CFrame - anc.Position), "ancre au x des vitrines")
					local line = {}
					for _, a in atts do
						local o = a:GetAttribute("Map036_Pnj_Orig") or a.Position
						local nx = math.clamp(o.X * K, -maxX, maxX)
						local nz = (math.abs(o.Z) < 1) and 0 or sgn(o.Z) * ROAD_Z
						local np = Vector3.new(nx, o.Y, nz)
						plan(a, CFrame.new(np) * (a.CFrame - a.CFrame.Position), "point du circuit")
						local wpos = Vector3.new(cx + nx, anc.Position.Y + o.Y, nz)
						local blk = blockerAt(wpos, { a.Parent })
						line[#line + 1] = ("%s (%s ; %s) %s"):format((a.Name:gsub("WitnessPath_", "P")), f1(wpos.X), f1(wpos.Z), blk and ("BLOQUE par " .. blk:GetFullName():gsub("^Workspace%.Map%.", "")) or "libre")
						nA += 1
					end
					local rd = ("zone %d : ancre x %s -> %s, circuit %d points, x de -%s a +%s, |z| %d : "):format(k, f1(anc.Position.X), f1(cx), #atts, f1(maxX), f1(maxX), ROAD_Z)
					note("   " .. rd .. table.concat(line, " ; "))
				else note(("   ! zone %d : %s a moins de 2 points WitnessPath_NN"):format(k, anc.Name)) end
			end
		end
	end
end

-- ---------------------------------------------------------------- B. temoins
note("B. Temoins (Map/Zone_n/Witnesses) :")
local nB = 0
for k = 1, 6 do
	local zf = Map:FindFirstChild("Zone_" .. k)
	local wf = zf and zf:FindFirstChild("Witnesses")
	if wf then
		for _, m in wf:GetChildren() do
			if m:IsA("Model") and m.Name:match("^NPC_Witness_") then
				local pv = m:GetPivot()
				local ws = byName[tostring(m:GetAttribute("WatchedStore") or "")]
				local win = ws and ws:FindFirstChild("Window")
				local tz, tx, face
				if win and win:IsA("BasePart") then
					tx = win.Position.X; tz = sgn(win.Position.Z) * ROAD_Z; face = Vector3.new(tx, pv.Position.Y, sgn(win.Position.Z) * ZB)
				else
					tx = pv.Position.X; tz = sgn(pv.Position.Z) * ROAD_Z; face = Vector3.new(tx, pv.Position.Y, sgn(pv.Position.Z) * ZB)
				end
				local np = Vector3.new(tx, pv.Position.Y, tz)
				plan(m, CFrame.lookAt(np, face), "temoin")
				note(("   %s regarde %s : (%s ; %s) -> (%s ; %s)"):format(m.Name, ws and ws.Name or "(WatchedStore absent)", f1(pv.Position.X), f1(pv.Position.Z), f1(np.X), f1(np.Z)))
				nB += 1
			end
		end
	end
end

-- ---------------------------------------------------------------- C. vigiles de nuit
note("C. NightPatrol (points de ronde des vigiles de nuit) :")
local nC = 0
for _, p in Tags:GetTagged("NightPatrol") do
	if p:IsA("BasePart") and p:IsDescendantOf(workspace) then
		local k = tonumber(p:GetAttribute("Zone")) or zoneOfName(p)
		local pos = p.Position
		local np = pos
		local why = "inchange"
		if k and k >= 1 and k <= 6 then
			local lo, hi = zoneRange(k)
			local nx = math.clamp(pos.X, lo + 10, hi - 10)
			local nz = pos.Z
			local bnd = inAnyBounds(pos, 2)
			if math.abs(pos.Z) > 40 or bnd then nz = sgn(pos.Z) * ROAD_Z; why = bnd and ("dans le Bounds de " .. bnd.Name) or "bande de la rue" end
			if nx ~= pos.X then why = why .. (why == "inchange" and "" or " + ") .. "x borne dans la zone" end
			np = Vector3.new(nx, pos.Y, nz)
		else why = "zone inconnue : non touche" end
		if (np - pos).Magnitude > 0.01 then plan(p, CFrame.new(np) * (p.CFrame - pos), "ronde") end
		note(("   %s (zone %s, route %s) : (%s ; %s) -> (%s ; %s) : %s"):format(p.Name, tostring(k), tostring(p:GetAttribute("Route")), f1(pos.X), f1(pos.Z), f1(np.X), f1(np.Z), why))
		nC += 1
	end
end

-- ---------------------------------------------------------------- D. camion, coffre
note("D. TruckSpawn et FortuneVaultSpawn :")
for _, tg in { "TruckSpawn", "FortuneVaultSpawn" } do
	for _, p in Tags:GetTagged(tg) do
		if p:IsA("BasePart") and p:IsDescendantOf(Map) then
			local k = tonumber(p:GetAttribute("Zone")) or zoneOfName(p)
			local x0, x1, z0, z1 = aabb(p)
			local np = p.Position
			local why = "inchange"
			if k and k >= 1 and k <= 6 then
				local lo, hi = zoneRange(k)
				local hx = (x1 - x0) / 2
				local nx = math.clamp(p.Position.X, lo + hx + 4, hi - hx - 4)
				local nz = p.Position.Z
				if math.max(math.abs(z0), math.abs(z1)) > ZB - 4 then nz = 0; why = "boite hors de la chaussee : z = 0" end
				if nx ~= p.Position.X then why = why .. (why == "inchange" and "" or " + ") .. "x borne dans la zone" end
				np = Vector3.new(nx, p.Position.Y, nz)
			end
			if (np - p.Position).Magnitude > 0.01 then plan(p, CFrame.new(np) * (p.CFrame - p.Position), tg) end
			note(("   %s (zone %s) : boite x %s a %s, |z| max %s -> %s"):format((p:GetFullName():gsub("^Workspace%.Map%.", "")), tostring(k), f1(x0), f1(x1), f1(math.max(math.abs(z0), math.abs(z1))), why))
		end
	end
end

-- ---------------------------------------------------------------- E. les autres PNJ : liste seulement
note("E. Autres PNJ (Humanoid, hors temoins) a regarder, non deplaces :")
local nE = 0
for _, d in Map:GetDescendants() do
	if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") and not d.Parent.Name:match("^NPC_Witness_") then
		local m = d.Parent
		if not m:IsDescendantOf(Map:FindFirstChild("Bounds_Invisible") or workspace.Terrain) then
			local pos = m:GetPivot().Position
			local bnd = inAnyBounds(pos, 0)
			local blk = blockerAt(pos + Vector3.new(0, 1, 0), { m })
			if (math.abs(pos.Z) > ZB - 1 and not bnd) or blk then
				nE += 1
				if nE <= 25 then note(("   %s : (%s ; %s ; %s) %s %s"):format((m:GetFullName():gsub("^Workspace%.Map%.", "")), f1(pos.X), f1(pos.Y), f1(pos.Z), (math.abs(pos.Z) > ZB - 1 and not bnd) and "derriere la facade, hors magasin" or "", blk and ("dans " .. blk:GetFullName():gsub("^Workspace%.Map%.", "")) or "")) end
			end
		end
	end
end
note(("   %d PNJ a regarder."):format(nE))
local nGuard = 0
for _, m in stores do local gp = m:FindFirstChild("GuardPatrol"); if gp then nGuard += #gp:GetChildren() end end
note(("   Vigiles de jour : %d points de GuardPatrol dans les magasins, ils suivent le magasin (rien a faire)."):format(nGuard))

-- ---------------------------------------------------------------- ecriture
note(("[PNJ] BILAN : %d points de circuit, %d temoins, %d points de ronde, %d changements prevus."):format(nA, nB, nC, #changes))
if not WRITE then
	note("[PNJ] DRY_RUN termine : rien n'est ecrit. Pour ecrire : DRY_RUN = false.")
	return fin()
end
if MB and MB:FindFirstChild(BK_NAME) then note("ARRET : MapBackups/" .. BK_NAME .. " existe deja (RESTAURER d'abord)."); return fin() end
local rec = CHS:TryBeginRecording("MAP036 pnj recales")
MB = MB or Instance.new("Folder")
MB.Name = "MapBackups"; MB.Parent = SS
local bk = Instance.new("Folder"); bk.Name = BK_NAME; bk.Parent = MB
for i, c in changes do
	local v = Instance.new("ObjectValue"); v.Name = ("Avant_%04d"):format(i); v.Value = c.inst
	local cf = Instance.new("CFrameValue"); cf.Name = "CF"; cf.Value = c.from; cf.Parent = v
	v.Parent = bk
end
for _, c in changes do
	local t = c.inst
	if t:IsA("Attachment") then
		if not t:GetAttribute("Map036_Pnj_Orig") then t:SetAttribute("Map036_Pnj_Orig", c.from.Position) end
		t.CFrame = c.to
	elseif t:IsA("Model") then t:PivotTo(c.to)
	elseif t:IsA("BasePart") then t.CFrame = c.to end
end
if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("[PNJ] ECRIT : %d changements. Sauvegarde ServerStorage/MapBackups/%s. Suite : bounds_serres.luau, ContractChecker, save_place, journal. Cantin relit les valeurs de la liaison."):format(#changes, BK_NAME))
return fin()

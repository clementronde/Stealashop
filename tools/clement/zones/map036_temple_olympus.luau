--!nocheck
-- MAP-036 suite plan v2 (13/12) : REMETTRE LE TEMPLE D'OLYMPUS (zone 6), retire par map036_retrecir_v2 (104 pieces, ServerStorage/MapBackups/2026-12-13_map036_avant/Map__Zone_6/Retouches_03/Temple_Olympus).
-- Le temple = deux pavillons de 3 colonnes (22 de haut) de part et d'autre de la vitre de STORE_Z6_Olympus, poses a l'epoque sur le trottoir devant la facade (d de -25,2 a -10,4 devant la face). Le trottoir
-- n'existe plus et la chaussee est a 64 : un pavillon devant la facade bloquerait la rue. On le remet donc a la meme echelle que le magasin (K = 0,6), CALE DERRIERE LA FACADE : sa face avant (la marche la plus
-- proche de la rue) se pose a FRONT_Z = 64,3 de l'axe, le pavillon recule dans le terrain derriere les flancs de la facade, jamais devant la vitre.
-- Transformation (anciennes -> nouvelles coordonnees) : x : newXC + K (x - oldXC) ; y : 0,45 + K (y - 0,45) ; |z| : FRONT_Z + K (|z| - frontOld) ; chaque piece est reduite de K (taille), orientation gardee.
--   oldXC = x de la Window de STORE_Z6_Olympus dans la sauvegarde, newXC = x de sa Window maintenant. frontOld = |z| minimal de toutes les pieces du temple (sauvegarde), cote lu sur la Window (meme signe).
-- Controles du DRY_RUN : boite du temple apres, pieces en conflit (recouvrement > 0,3 studs avec une piece solide qui n'est pas du sol, par piece, comparees une a une), 300 rayons de la rue vers la vitre (le temple ne doit
-- en arreter aucun), tentons les pieces au-dessus de H_MAX (toit visible). Rien n'est ecrit en DRY_RUN. Les 4 grappes retirees (Grappe_A_ChevalDeTroie, _B_Pegase, _C_Cerbere, _D_Spartiate) sont LISTEES, pas remises :
-- elles sortaient de l'echelle ; a decider par Clement.
-- Ecriture : clone dans Map/Zone_6/Retouches_03/Temple_Olympus (tags ote, jamais de script), CastShadow false pour les pieces de moins de 3 studs, CanCollide false pour les ornements de moins de 1,5, CollisionFidelity Box.
-- MODE = "RESTAURER" retire le dossier. Garde DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement.
local DRY_RUN = true
local MODE = "REMETTRE" -- ou "RESTAURER"
local FRONT_Z = 64.3
local K = 0.6
local PY = 0.45
local H_MAX = 40
local DATE = "2026-12-13"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local BACKUP = DATE .. "_map036_avant"
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[TEMPLE] ARRET : ni le DEV ni le LAB."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[TEMPLE] ARRET : Play en cours, Edit seulement."); return fin() end
local map = workspace:FindFirstChild("Map")
local z6 = map and map:FindFirstChild("Zone_6")
if not z6 then note("[TEMPLE] ARRET : Map/Zone_6 absent."); return fin() end
local WRITE = not DRY_RUN
note(("[TEMPLE] %s : %s"):format(MODE, WRITE and "ECRITURE" or "DRY_RUN"))
local ret = z6:FindFirstChild("Retouches_03")
if MODE == "RESTAURER" then
	local t = ret and ret:FindFirstChild("Temple_Olympus")
	note(t and ("dossier Temple_Olympus : %d pieces %s"):format(#t:GetDescendants(), WRITE and "retire" or "(retirerait)") or "rien a retirer")
	if t and WRITE then t:Destroy() end
	return fin()
end
local MB = SS:FindFirstChild("MapBackups")
local bk = MB and MB:FindFirstChild(BACKUP)
local bz = bk and bk:FindFirstChild("Map__Zone_6")
local src = bz and bz:FindFirstChild("Retouches_03") and bz.Retouches_03:FindFirstChild("Temple_Olympus")
if not src then note("[TEMPLE] ARRET : sauvegarde " .. BACKUP .. "/Map__Zone_6/Retouches_03/Temple_Olympus introuvable."); return fin() end
if ret and ret:FindFirstChild("Temple_Olympus") then note("[TEMPLE] ARRET : Temple_Olympus existe deja (MODE RESTAURER d'abord)."); return fin() end
local oldStore = bz:FindFirstChild("STORE_Z6_Olympus")
local newStore = z6:FindFirstChild("STORE_Z6_Olympus")
local oldW, newW = oldStore and oldStore:FindFirstChild("Window"), newStore and newStore:FindFirstChild("Window")
if not (oldW and newW) then note("[TEMPLE] ARRET : Window de STORE_Z6_Olympus introuvable (sauvegarde ou live)."); return fin() end
local oldXC, newXC = oldW.Position.X, newW.Position.X
local side = newW.Position.Z >= 0 and 1 or -1
local parts = {}
for _, d in src:GetDescendants() do if d:IsA("BasePart") then parts[#parts + 1] = d end end
local frontOld, ymax = math.huge, 0
for _, p in parts do
	local sz = p.Size
	local c = p.CFrame
	local hz = (math.abs(c.RightVector.Z) * sz.X + math.abs(c.UpVector.Z) * sz.Y + math.abs(c.LookVector.Z) * sz.Z) / 2
	local az = math.abs(c.Position.Z)
	frontOld = math.min(frontOld, az - hz)
	ymax = math.max(ymax, c.Position.Y + sz.Y / 2)
end
note(("%d pieces ; vitre ancienne x %s, actuelle x %s ; face avant ancienne |z| %s -> FRONT_Z %s ; hauteur ancienne %s -> %s"):format(#parts, f1(oldXC), f1(newXC), f1(frontOld), f1(FRONT_Z), f1(ymax), f1(PY + K * (ymax - PY))))
local oldSign = (oldW.Position.Z >= 0) and 1 or -1
local function map3(pos)
	local az = math.abs(pos.Z)
	return Vector3.new(newXC + K * (pos.X - oldXC), PY + K * (pos.Y - PY), side * (FRONT_Z + K * (az - frontOld)))
end
-- les pieces apres transformation (calcul pur, pas de clone en DRY_RUN)
local plan = {}
local minx, maxx, minz, maxz, maxy = math.huge, -math.huge, math.huge, -math.huge, 0
for _, p in parts do
	local np = map3(p.Position)
	local rot = p.CFrame - p.CFrame.Position
	if side ~= oldSign then rot = CFrame.Angles(0, math.pi, 0) * rot; np = Vector3.new(np.X, np.Y, np.Z) end
	local ns = p.Size * K
	local cf = CFrame.new(np) * rot
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local hx = (math.abs(r.X) * ns.X + math.abs(u.X) * ns.Y + math.abs(l.X) * ns.Z) / 2
	local hz = (math.abs(r.Z) * ns.X + math.abs(u.Z) * ns.Y + math.abs(l.Z) * ns.Z) / 2
	local hy = (math.abs(r.Y) * ns.X + math.abs(u.Y) * ns.Y + math.abs(l.Y) * ns.Z) / 2
	plan[#plan + 1] = { p = p, cf = cf, size = ns, x0 = np.X - hx, x1 = np.X + hx, z0 = np.Z - hz, z1 = np.Z + hz, y1 = np.Y + hy, y0 = np.Y - hy }
	minx, maxx, minz, maxz, maxy = math.min(minx, np.X - hx), math.max(maxx, np.X + hx), math.min(minz, np.Z - hz), math.max(maxz, np.Z + hz), math.max(maxy, np.Y + hy)
end
note(("boite apres : x %s a %s, z %s a %s, hauteur %s (a comparer a la vitre x %s +- 23,1 et a la salle voisine)"):format(f1(minx), f1(maxx), f1(minz), f1(maxz), f1(maxy), f1(newXC)))
if maxy > H_MAX then note(("   ! hauteur %s > %d : verifier le toit"):format(f1(maxy), H_MAX)) end
-- conflits avec des pieces solides (comparaison piece a piece)
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
local exc = {}
for _, d in z6:GetDescendants() do if d:IsA("BasePart") and (d.Parent and (d.Parent.Name == "Sol" or d.Parent.Name == "Transition")) then exc[#exc + 1] = d end end
op.FilterDescendantsInstances = exc
op.RespectCanCollide = false
local conflits, nConf = {}, 0
for _, e in plan do
	if e.y1 - e.y0 > 0.4 and e.p.Size.Magnitude > 1 then
		local hits = workspace:GetPartBoundsInBox(CFrame.new((e.x0 + e.x1) / 2, (e.y0 + e.y1) / 2, (e.z0 + e.z1) / 2), Vector3.new(e.x1 - e.x0 - 0.6, e.y1 - e.y0 - 0.6, e.z1 - e.z0 - 0.6), op)
		for _, h in hits do
			if h.CanCollide and h.Transparency < 0.9 and not h:IsDescendantOf(src) and h.Size.Magnitude < 300 then
				nConf += 1
				if #conflits < 20 then conflits[#conflits + 1] = ("%s <-> %s"):format(e.p.Name, (h:GetFullName():gsub("^Workspace%.Map%.", ""))) end
				break
			end
		end
	end
end
note(("conflits (piece du temple dans une piece solide existante) : %d%s"):format(nConf, #conflits > 0 and ("\n   " .. table.concat(conflits, "\n   ")) or ""))
-- rayons de la rue vers la vitre
local win = newW
local wx0, wx1 = win.Position.X - win.Size.X / 2, win.Position.X + win.Size.X / 2
local y0, y1 = win.Position.Y - win.Size.Y / 2, win.Position.Y + win.Size.Y / 2
local nb, tot = 0, 0
for iy = 0, 14 do
	for ix = 0, 19 do
		local x = wx0 + (wx1 - wx0) * (ix + 0.5) / 20
		local y = y0 + 0.5 + (y1 - y0 - 1) * iy / 14
		for _, e in plan do
			if x >= e.x0 and x <= e.x1 and y >= e.y0 and y <= e.y1 and e.z0 < 64 and e.z1 > -64 and math.min(math.abs(e.z0), math.abs(e.z1)) < 64 then nb += 1; break end
		end
		tot += 1
	end
end
note(("rayons rue -> vitre (le temple ne doit rien arreter) : %d / %d arretes par le temple, 0 attendu."):format(nb, tot))
local ok = nb == 0 and nConf <= 3
-- les grappes retirees, listees
local gp = bz:FindFirstChild("Retouches_03")
note("grappes et dossiers de la sauvegarde absents du live (non remis) :")
for _, d in (gp and gp:GetChildren() or {}) do
	if not ret or not ret:FindFirstChild(d.Name) then note(("   %s (%s, %d pieces)"):format(d.Name, d.ClassName, #d:GetDescendants())) end
end
for _, d in bz:GetChildren() do
	if d.Name:find("^Grappe") then note(("   %s (%d pieces)"):format(d.Name, #d:GetDescendants())) end
end
if not WRITE then note(("[TEMPLE] DRY_RUN : %s. Rien d'ecrit."):format(ok and "le temple tient (0 rayon arrete, conflits <= 3)" or "A REVOIR (rayons arretes ou conflits : changer FRONT_Z ou le cote)")); return fin() end
if not ok then note("[TEMPLE] ARRET : controles non passes, rien ecrit."); return fin() end
local rec = CS:TryBeginRecording("MAP036 temple")
local dst = Instance.new("Folder"); dst.Name = "Temple_Olympus"
local byOld = {}
local function clone(parentOld, parentNew)
	for _, c in parentOld:GetChildren() do
		if c:IsA("BasePart") then
			local e
			for _, q in plan do if q.p == c then e = q; break end end
			if e then
				local n = c:Clone()
				for _, tg in Tags:GetTags(n) do Tags:RemoveTag(n, tg) end
				for _, d in n:GetChildren() do if d:IsA("BaseScript") then d:Destroy() end end
				n.Size = e.size; n.CFrame = e.cf
				if n.Size.Magnitude < 3 then n.CastShadow = false end
				if math.min(n.Size.X, n.Size.Y, n.Size.Z) < 1.5 and n.Size.Magnitude < 6 then n.CanCollide = false end
				if n:IsA("MeshPart") then n.CollisionFidelity = Enum.CollisionFidelity.Box end
				n.Parent = parentNew
			end
		elseif c:IsA("Folder") or c:IsA("Model") then
			local f = Instance.new("Folder"); f.Name = c.Name; f.Parent = parentNew
			clone(c, f)
		end
	end
end
clone(src, dst)
ret = ret or Instance.new("Folder")
if not ret.Parent then ret.Name = "Retouches_03"; ret.Parent = z6 end
dst.Parent = ret
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("[TEMPLE] ECRIT : %d pieces dans Map/Zone_6/Retouches_03/Temple_Olympus. A faire : zfight_check sur la zone 6, capture de face + vue de dessus, journal."):format(#dst:GetDescendants()))
return fin()

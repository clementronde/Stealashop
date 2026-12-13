--!nocheck
-- MAP-036 suite plan v2 (13/12) : PORTES QUE map036_portes_magasins.luau N'A PAS PU TRAITER.
--   a) Door qui est un MODELE (Superette, Kiosque, zone 1 : 10 pieces). Le contrat n'impose pas de classe a Door (src/shared/Contract/Models.luau : { Name = "Door" }) et GuardService.centerOf lit une Part
--      (Position) comme un Model (GetBoundingBox), ShutterPass cherche les noms { Shutter, Door } : un Model est donc VALIDE, rien n'est renomme, rien n'est deplace.
--      Le script rend ses pieces invisibles (attribut Map036S_Transp), garde CanCollide, puis cherche un trou par 48 rayons de la rue vers la boite de la porte et pose un Bouchon_Porte s'il y en a un.
--      Le Kiosque est en MIROIR : les cotes se lisent par la position x, jamais par le nom (Door_Gauche / Droite) ; le script n'utilise que des positions.
--   b) Trou de porte de la zone 4 (MammothMart, RexCo) : magasins faits de maillages (Maillages, 20 MeshParts) : le trou est DANS le maillage, on ne peut pas boucher par le clone d'une piece de mur. Le script pose
--      un Bouchon_Porte (Part, face avant reculee de 0,02, CanCollide false) dont la couleur et la matiere viennent du maillage le plus souvent touche juste a cote de la porte (rayons de part et d'autre).
--      Regle de Clement : facade credible. L'executant juge par capture de face ; si la couleur ne colle pas : COULEUR_FORCEE = Color3.fromHex("...") puis relancer (MODE RESTAURER d'abord).
-- Ne touche que les magasins listes (CIBLES) ou, si CIBLES = nil, les magasins dont Door est un Model et ceux de la zone 4 dont les rayons traversent. Aucune facade n'est deplacee. Pas de Lighting, pas de src/.
-- DRY_RUN = true par defaut ; sauvegarde = les attributs Map036S_* + la liste dans ServerStorage/MapBackups/<date>_map036_portes_suite (ObjectValue) ; MODE = "RESTAURER".
local DRY_RUN = true
local MODE = "POSER" -- ou "RESTAURER"
local CIBLES = nil   -- nil = detection ; ou { "STORE_Z1_Superette", "STORE_Z1_Kiosque", "STORE_Z4_MammothMart", "STORE_Z4_RexCo" } (noms exacts lus dans le DRY_RUN)
local COULEUR_FORCEE = nil
local MATIERE_FORCEE = nil
local DATE = "2026-12-13"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local TAGS = game:GetService("CollectionService")
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[PORTES2] ARRET : ni le DEV ni le LAB."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[PORTES2] ARRET : Play en cours, Edit seulement."); return fin() end
local map = workspace:FindFirstChild("Map")
if not map then note("[PORTES2] ARRET : Map absent."); return fin() end
local WRITE = not DRY_RUN
local BK = DATE .. "_map036_portes_suite"
local MB = SS:FindFirstChild("MapBackups")
note(("[PORTES2] %s : %s"):format(MODE, WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)"))

if MODE == "RESTAURER" then
	local nb, nt = 0, 0
	for _, d in map:GetDescendants() do
		if d.Name == "Bouchon_Porte" and d:GetAttribute("Map036S_Bouchon") then nb += 1; if WRITE then d:Destroy() end
		elseif d:IsA("BasePart") and d:GetAttribute("Map036S_Transp") ~= nil then nt += 1; if WRITE then d.Transparency = d:GetAttribute("Map036S_Transp"); d:SetAttribute("Map036S_Transp", nil) end end
	end
	note(("[PORTES2] RESTAURER %s : %d bouchons retires, %d pieces de porte redevenues visibles."):format(WRITE and "fait" or "(simulation)", nb, nt))
	return fin()
end

local function box(i)
	local cf, s
	if i:IsA("BasePart") then cf, s = i.CFrame, i.Size else cf, s = i:GetBoundingBox() end
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local h = Vector3.new((math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2, (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2, (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2)
	return cf.Position - h, cf.Position + h
end
local stores = {}
for _, m in TAGS:GetTagged("NPCStore") do if m:IsDescendantOf(map) then stores[#stores + 1] = m end end
table.sort(stores, function(a, b) return a:GetFullName() < b:GetFullName() end)
local want = {}
if CIBLES then for _, n in CIBLES do want[n] = true end end
local jobs = {}
for _, m in stores do
	local d, b, w = m:FindFirstChild("Door"), m:FindFirstChild("Bounds"), m:FindFirstChild("Window")
	if d and b and w then
		local isModel = d:IsA("Model")
		local zone = tonumber(m:GetAttribute("Zone")) or 0
		if (CIBLES and want[m.Name]) or (not CIBLES and (isModel or zone == 4)) then jobs[#jobs + 1] = { m = m, d = d, b = b, w = w, isModel = isModel, zone = zone } end
	end
end
note(("%d magasins a regarder."):format(#jobs))

local function rayHoles(j, ignore)
	local lo, hi = box(j.d)
	local sg = (j.d:IsA("BasePart") and j.d.Position.Z or (lo.Z + hi.Z) / 2) - j.b.Position.Z >= 0 and 1 or -1
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = { j.d, j.w, j.b }
	local sh, wf = j.m:FindFirstChild("Shutter"), j.m:FindFirstChild("WindowFractured")
	if sh then ex[#ex + 1] = sh end
	if wf then ex[#ex + 1] = wf end
	for _, e in ignore or {} do ex[#ex + 1] = e end
	rp.FilterDescendantsInstances = ex
	local n, tot = 0, 0
	local plane = sg > 0 and hi.Z or lo.Z
	for iy = 0, 5 do
		for ix = 0, 7 do
			local x = lo.X + (hi.X - lo.X) * (ix + 0.5) / 8
			local y = lo.Y + 0.4 + (hi.Y - lo.Y - 0.8) * iy / 5
			local from = Vector3.new(x, y, sg * 80)
			local dir = Vector3.new(0, 0, -sg * (80 - (plane - sg * 0.2) * sg))
			local hit
			for _ = 1, 8 do
				local r = workspace:Raycast(from, dir, rp)
				if r and (r.Instance.Transparency >= 0.9 or (not r.Instance.CanCollide and r.Instance.Transparency > 0.5)) then local e2 = rp.FilterDescendantsInstances; e2[#e2 + 1] = r.Instance; rp.FilterDescendantsInstances = e2
				else hit = r; break end
			end
			tot += 1
			-- trou : le rayon ne touche rien, ou touche une piece plus profonde que la face de la porte + 1,5
			if not hit or math.abs(hit.Position.Z - plane) > 1.5 then n += 1 end
		end
	end
	return n, tot, sg, lo, hi
end
-- voisin dominant : rayons juste a cote de la porte, de la rue vers le mur
local function voisin(j, sg, lo, hi)
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { j.d, j.w, j.b }
	local votes, byInst = {}, {}
	for _, dx in { -2.5, -1.5, 1.5 + (hi.X - lo.X), 2.5 + (hi.X - lo.X) } do
		for iy = 0, 4 do
			local x = (dx < 0) and (lo.X + dx) or (lo.X + dx)
			local y = lo.Y + 0.6 + (hi.Y - lo.Y - 1.2) * iy / 4
			local r = workspace:Raycast(Vector3.new(x, y, sg * 80), Vector3.new(0, 0, -sg * 40), rp)
			if r and r.Instance.Transparency < 0.5 then votes[r.Instance] = (votes[r.Instance] or 0) + 1; byInst[r.Instance] = r end
		end
	end
	local best, bn
	for i, n in votes do if not bn or n > bn then best, bn = i, n end end
	return best, bn, byInst[best]
end

local rec = WRITE and CS:TryBeginRecording("MAP036 portes suite")
local bkF
if WRITE then
	MB = MB or Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SS
	if MB:FindFirstChild(BK) then note("ARRET : " .. BK .. " existe deja (RESTAURER d'abord)."); return fin() end
	bkF = Instance.new("Folder"); bkF.Name = BK; bkF.Parent = MB
end
local nBang = 0
for _, j in jobs do
	local tete = ("%s (zone %d, Door = %s)"):format(j.m.Name, j.zone, j.isModel and ("Model de " .. #j.d:GetDescendants() .. " elements") or j.d.ClassName)
	local n, tot, sg, lo, hi = rayHoles(j)
	note(("%s : porte x %s a %s, y %s a %s, face rue z %s ; rayons rue -> porte : %d / %d trouent%s"):format(tete, f1(lo.X), f1(hi.X), f1(lo.Y), f1(hi.Y), f1(sg > 0 and hi.Z or lo.Z), n, tot, n == 0 and " (mur deja plein : pas de bouchon)" or ""))
	if j.isModel then note("   Door est un Model : valide au contrat (aucune classe imposee) ; ni renomme ni deplace ; ses pieces deviennent invisibles, CanCollide inchange.") end
	local patchColor, patchMat, patchSrc
	if n > 0 then
		local best, bn, r = voisin(j, sg, lo, hi)
		if COULEUR_FORCEE then patchColor, patchMat, patchSrc = COULEUR_FORCEE, MATIERE_FORCEE or Enum.Material.Concrete, "forcee"
		elseif best then
			patchColor, patchMat = best.Color, best.Material
			patchSrc = ("%s (%s, %d rayons voisins sur 20)"):format(best.Name, best.ClassName, bn)
		end
		note(("   voisin dominant : %s -> bouchon %s, matiere %s"):format(patchSrc or "AUCUN", patchColor and ("#" .. patchColor:ToHex()) or "?", patchMat and patchMat.Name or "?"))
		if not patchColor then nBang += 1 end
	end
	if WRITE then
		local sub = Instance.new("ObjectValue"); sub.Name = j.m.Name; sub.Value = j.d; sub.Parent = bkF
		if j.isModel then
			for _, p in j.d:GetDescendants() do
				if p:IsA("BasePart") and p.Transparency < 0.9 then p:SetAttribute("Map036S_Transp", p.Transparency); p.Transparency = 1 end
				if p:IsA("SurfaceGui") then p.Enabled = false elseif p:IsA("Decal") or p:IsA("Texture") then p.Transparency = 1 end
			end
		end
		if n > 0 and patchColor then
			local b = Instance.new("Part")
			b.Name = "Bouchon_Porte"; b:SetAttribute("Map036S_Bouchon", true)
			b.Anchored = true; b.CanCollide = false; b.CanTouch = false; b.CanQuery = false; b.CastShadow = false
			b.Color = patchColor; b.Material = patchMat or Enum.Material.Concrete
			local depth = 1.2
			b.Size = Vector3.new(hi.X - lo.X, hi.Y - lo.Y, depth)
			local planeZ = sg > 0 and hi.Z or lo.Z
			b.CFrame = CFrame.new((lo.X + hi.X) / 2, (lo.Y + hi.Y) / 2, planeZ - sg * (depth / 2 + 0.02))
			b.Parent = j.m
		end
		local n2, t2 = rayHoles(j)
		note(("   ECRIT ; rayons apres : %d / %d trouent%s"):format(n2, t2, n2 > 0 and " : A REVOIR a la main" or ""))
		if n2 > 0 then nBang += 1 end
	end
end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("[PORTES2] bilan : %d magasins, %d points a revoir. %s"):format(#jobs, nBang, WRITE and "FAIT. Captures de face (zone 1 : Kiosque, Superette ; zone 4 : MammothMart, RexCo), ContractChecker, save_place, journal." or "DRY_RUN termine."))
return fin()

--!nocheck
-- MAP-036 suite plan v2 (13/12) : LISTER CE QUI PARAIT TROP GROS dans les zones 1 a 6 (immeubles, navires, decor geant, statues, monuments) et PROPOSER une reduction d'echelle.
-- Demande de Clement : « scale les trucs qui te paraissent trop gros en plus petits ; tout est scalable ». Regle du Chef : ne rien appliquer qui change l'allure d'une zone avant que Clement ait vu la liste.
-- Donc : DRY_RUN = true, APPLIQUER = {} (vide) et ALLOW_WRITE = false par defaut. Le DRY_RUN ne fait que mesurer et lister ; la fiche MAP-036 reprend la liste, Clement coche, puis l'executant remplit APPLIQUER
-- avec les chemins et les facteurs valides et lance en ecriture.
-- Mesure : pour chaque UNITE (modele ou dossier d'au plus UNIT_MAX studs de large, ou piece seule), la boite alignee de ses pieces visibles (Transparency < 0,9), hors Skyline et hors magasins PNJ (taille fixee par
-- le contrat : salle 67,5 x 14 x 94,5, vitre 46,2 x 20,4). Une unite est « trop grosse » si sa hauteur depasse H_MAX, ou sa largeur en x depasse X_MAX, ou sa profondeur derriere la facade depasse Z_MAX, ou si
-- elle touche un seuil d'echelle personnage (un personnage fait 5 studs : une statue de plus de STATUE_MAX est un geant, sauf si Clement la veut ainsi). Facteur propose = le plus petit des facteurs qui ramenent
-- chaque cote sous son seuil, borne a F_MIN (pas plus de 40 % de reduction : au-dela, l'objet change de nature). Les pieces d'un magasin, les portes, les PNJ et le sol ne sont jamais proposes.
-- Application (si APPLIQUER n'est pas vide) : reduction UNIFORME d'echelle de l'unite autour de son point d'appui : centre en x, face la plus proche de la rue en z (la facade reste contre la rue), pied en y.
-- Positions, tailles, portee des lumieres, tailles des emetteurs, StudsPerTile des textures et PixelsPerStud des SurfaceGui suivent le facteur. Sauvegarde du conteneur dans
-- ServerStorage/MapBackups/<date>_map036_echelle. Rien d'autre : ni nom, ni tag, ni Lighting, ni src/. Garde DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement.
-- A lancer APRES la compression des zones (les dimensions dependent de ce qu'il reste) et AVANT bounds_serres.luau.
local DRY_RUN = true
local ALLOW_WRITE = false
local APPLIQUER = {} -- { ["Map/Zone_3/Z3_Decor/Sapin_Geant"] = 0.8, ... } : vide tant que Clement n'a pas vu la liste
local H_MAX = 60
local X_MAX = 90
local Z_MAX = 80
local STATUE_MAX = 30
local F_MIN = 0.6
local UNIT_MAX = 90
local MAX_LIST = 70
local DATE = "2026-12-13"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local function f2(x) return string.format("%.2f", x) end
local Tags = game:GetService("CollectionService")
local SSv = game:GetService("ServerStorage")
local CHS = game:GetService("ChangeHistoryService")
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[ECHELLE] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[ECHELLE] ARRET : Play en cours, Edit seulement."); return fin() end
local mapF = workspace:FindFirstChild("Map")
if not mapF then note("[ECHELLE] ARRET : Map absent."); return fin() end
local WRITE = (not DRY_RUN) and ALLOW_WRITE
note(("[ECHELLE] %s ; seuils : hauteur %d, largeur x %d, profondeur %d, statue %d, facteur mini %s."):format(WRITE and "ECRITURE" or "DRY_RUN (liste seulement)", H_MAX, X_MAX, Z_MAX, STATUE_MAX, f2(F_MIN)))

local function bx(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	return c.Position.X - hx, c.Position.X + hx, c.Position.Y - hy, c.Position.Y + hy, c.Position.Z - hz, c.Position.Z + hz
end
local function visibleParts(inst)
	local t = {}
	local function add(p) if p:IsA("BasePart") and p.Transparency < 0.9 then t[#t + 1] = p end end
	add(inst)
	for _, d in inst:GetDescendants() do add(d) end
	return t
end
local function box(list)
	local a, b, c0, c1, d0, d1 = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
	for _, p in list do
		local x0, x1, y0, y1, z0, z1 = bx(p)
		a, b, c0, c1, d0, d1 = math.min(a, x0), math.max(b, x1), math.min(c0, y0), math.max(c1, y1), math.min(d0, z0), math.max(d1, z1)
	end
	return a, b, c0, c1, d0, d1
end
local function hasStore(inst)
	if Tags:HasTag(inst, "NPCStore") then return true end
	for _, c in inst:GetChildren() do if (c:IsA("Model") or c:IsA("Folder")) and hasStore(c) then return true end end
	return false
end
local function hasNPC(inst)
	if inst:IsA("Model") and inst:FindFirstChildWhichIsA("Humanoid") then return true end
	for _, c in inst:GetChildren() do if (c:IsA("Model") or c:IsA("Folder")) and hasNPC(c) then return true end end
	return false
end
local STATUE = { "statue", "colosse", "geant", "titan", "cheval", "pegase", "cerbere", "sphinx", "dino", "mammouth", "rex", "totem", "ufo", "soucoupe", "robot", "fusee", "phare", "tour", "volcan", "monument", "temple" }
local function isStatueName(n) n = n:lower(); for _, w in STATUE do if n:find(w, 1, true) then return true end end return false end

local units = {}
local function visit(inst, zk)
	for _, c in inst:GetChildren() do
		if c.Name ~= "Skyline" and c.Name ~= "Fond" and not Tags:HasTag(c, "NPCStore") and not Tags:HasTag(c, "ZoneGate") then
			if c:IsA("BasePart") then
				if c.Transparency < 0.9 and math.min(c.Size.X, c.Size.Y, c.Size.Z) > 2 then units[#units + 1] = { inst = c, zone = zk } end
			elseif (c:IsA("Model") or c:IsA("Folder")) and not hasStore(c) and not hasNPC(c) then
				local list = visibleParts(c)
				if #list > 0 then
					local a, b = box(list)
					if b - a <= UNIT_MAX then units[#units + 1] = { inst = c, zone = zk } else visit(c, zk) end
				end
			end
		end
	end
end
for k = 1, 6 do local z = mapF:FindFirstChild("Zone_" .. k); if z then visit(z, k) end end

local rows = {}
for _, u in units do
	local list = visibleParts(u.inst)
	if #list > 0 then
		local x0, x1, y0, y1, z0, z1 = box(list)
		local w, h = x1 - x0, y1 - y0
		local depth = math.max(math.abs(z0), math.abs(z1)) - math.min(math.abs(z0), math.abs(z1))
		local fs = {}
		if h > H_MAX then fs[#fs + 1] = H_MAX / h end
		if w > X_MAX then fs[#fs + 1] = X_MAX / w end
		if depth > Z_MAX and math.min(math.abs(z0), math.abs(z1)) > 60 then fs[#fs + 1] = Z_MAX / depth end
		if isStatueName(u.inst.Name) and h > STATUE_MAX then fs[#fs + 1] = STATUE_MAX / h end
		if #fs > 0 and h > 8 then
			local f = math.max(F_MIN, math.min(table.unpack(fs)))
			rows[#rows + 1] = { u = u, w = w, h = h, d = depth, f = f, key = (u.inst:GetFullName():gsub("^Workspace%.", "")), score = h * w }
		end
	end
end
table.sort(rows, function(a, b) return a.score > b.score end)
note(("1. %d unites examinees, %d trop grosses (par ordre de volume apparent) :"):format(#units, #rows))
note("   chemin | zone | largeur x x hauteur x profondeur | facteur propose | taille proposee")
for i = 1, math.min(MAX_LIST, #rows) do
	local r = rows[i]
	note(("   %s | zone %d | %s x %s x %s | x %s | %s x %s x %s"):format(r.key, r.u.zone, f1(r.w), f1(r.h), f1(r.d), f2(r.f), f1(r.w * r.f), f1(r.h * r.f), f1(r.d * r.f)))
end
if #rows > MAX_LIST then note(("   ... %d autres non listees."):format(#rows - MAX_LIST)) end
-- repere : taille des magasins (fixe)
for _, m in Tags:GetTagged("NPCStore") do
	if m:IsDescendantOf(mapF) then
		local list = visibleParts(m)
		if #list > 0 then
			local x0, x1, y0, y1, z0, z1 = box(list)
			note(("   [repere, non propose] magasin %s : %s x %s x %s"):format(m.Name, f1(x1 - x0), f1(y1 - y0), f1(math.max(math.abs(z0), math.abs(z1)) - math.min(math.abs(z0), math.abs(z1)))))
		end
	end
end

-- ---------------------------------------------------------------- application (apres accord de Clement)
local n = 0
for _ in APPLIQUER do n += 1 end
if n == 0 then
	note("[ECHELLE] APPLIQUER est vide : rien a appliquer. Le Chef montre la liste a Clement ; l'executant remplit APPLIQUER avec les chemins valides, DRY_RUN = false, ALLOW_WRITE = true.")
	return fin()
end
local function pathOf(key) local cur = workspace; for seg in key:gmatch("[^/]+") do cur = cur and cur:FindFirstChild(seg) end return cur end
local jobs = {}
for key, f in APPLIQUER do
	local inst = pathOf(key)
	if not inst then note(("   ! %s : introuvable"):format(key))
	elseif f < F_MIN - 1e-6 or f >= 1 then note(("   ! %s : facteur %s refuse (entre %s et 1 exclu)"):format(key, tostring(f), f2(F_MIN)))
	elseif hasStore(inst) or hasNPC(inst) or Tags:HasTag(inst, "ZoneGate") then note(("   ! %s : contient un magasin, un PNJ ou une porte de zone : refuse"):format(key))
	else jobs[#jobs + 1] = { inst = inst, f = f, key = key } end
end
note(("2. A appliquer : %d unites."):format(#jobs))
if not WRITE then note("[ECHELLE] DRY_RUN : rien n'est ecrit."); return fin() end
local MB = SSv:FindFirstChild("MapBackups") or Instance.new("Folder")
MB.Name = "MapBackups"; MB.Parent = SSv
local bk = Instance.new("Folder"); bk.Name = DATE .. "_map036_echelle"; bk.Parent = MB
local rec = CHS:TryBeginRecording("MAP036 echelle")
for _, j in jobs do
	local c = j.inst:Clone()
	for _, tg in Tags:GetTags(c) do Tags:RemoveTag(c, tg) end
	c:SetAttribute("Map036_Src", j.key)
	c.Name = (j.key:gsub("/", "__"))
	c.Parent = bk
	local all = {}
	if j.inst:IsA("BasePart") then all[1] = j.inst end
	for _, d in j.inst:GetDescendants() do if d:IsA("BasePart") then all[#all + 1] = d end end
	local list = visibleParts(j.inst)
	local x0, x1, y0, _, z0, z1 = box(#list > 0 and list or all)
	local base = Vector3.new((x0 + x1) / 2, y0, (math.abs(z0) < math.abs(z1)) and z0 or z1)
	if math.abs(z0) > math.abs(z1) then base = Vector3.new(base.X, y0, z1) else base = Vector3.new(base.X, y0, z0) end
	local f = j.f
	for _, p in all do
		local cf = p.CFrame
		p.Size = p.Size * f
		p.CFrame = CFrame.new(base + (cf.Position - base) * f) * (cf - cf.Position)
	end
	for _, d in j.inst:GetDescendants() do
		if d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then d.Range = d.Range * f
		elseif d:IsA("Texture") then d.StudsPerTileU = d.StudsPerTileU * f; d.StudsPerTileV = d.StudsPerTileV * f
		elseif d:IsA("SurfaceGui") and d.SizingMode == Enum.SurfaceGuiSizingMode.PixelsPerStud then d.PixelsPerStud = d.PixelsPerStud / f
		elseif d:IsA("Attachment") then d.Position = d.Position * f
		elseif d:IsA("ParticleEmitter") then
			local kp = {}
			for _, k in d.Size.Keypoints do kp[#kp + 1] = NumberSequenceKeypoint.new(k.Time, k.Value * f, k.Envelope * f) end
			d.Size = NumberSequence.new(kp)
		end
	end
	for _, d in j.inst:GetDescendants() do if d:IsA("Model") and d.PrimaryPart == nil then d.WorldPivot = CFrame.new(base + (d.WorldPivot.Position - base) * f) * (d.WorldPivot - d.WorldPivot.Position) end end
	note(("   %s reduit a x %s autour de (%s ; %s ; %s)"):format(j.key, f2(f), f1(base.X), f1(base.Y), f1(base.Z)))
end
if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note("[ECHELLE] FAIT. Sauvegarde ServerStorage/MapBackups/" .. DATE .. "_map036_echelle. Refaire : zfight_check, rayons devant les vitres, captures, journal.")
return fin()

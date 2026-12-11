--!nocheck
-- NETTOYAGE DE LA MAP DEV (11/12, demande de Clement : ranger ce qui ne sert a rien, retirer batiments autour et pieces cachees).
-- DRY_RUN = true par defaut : releve de ce que chaque groupe ferait (nombres, pieces, triangles estimes), RIEN n'est ecrit.
-- Garde DEV, Edit seulement (jamais de Play). Un groupe par drapeau :
--   RETIRER_A : dossiers de prototypes, d'apercus et d'ecoute (Workspace et ServerStorage), liste explicite ci-dessous. Detruits
--               (archives sur disque : StealAShop-Art/Archives_DEV/2026-12-11_nettoyage/A_*.rbxm, a verifier avant).
--   RETIRER_B : « batiments autour » : Map/Skyline (Far, Mid, Near, CityGround, GiantBillboard, Blimp) ; en plus Zone_5/Ciel et
--               Zone_4/Z4_Relief si B_INCLURE_FONDS. Copie dans MapBackups/<date>_nettoyage/B, puis detruits.
--   RETIRER_C : pieces CACHEES de Map (aucun joueur ne les voit : derriere les boutiques, dans les murs, sous le sol), trouvees par rayons
--               depuis des points de vue de joueur (grille de sol a 5 studs d'oeil, camera haute a 60 et 120 au-dessus du sol, interieur des
--               magasins et des parcelles, et un anneau de 32 positions a pied autour de chaque piece : ruelles, recoins). Une piece vue d'UN SEUL point de vue est gardee. Copie dans MapBackups/.../C.
--   RANGER_D  : prototypes reutilisables (_PROTO_MAGASINS, _PROTO_ANTIVOL, _PROTO_VIDEO_MAP, _PROTO_TRAILS) : copie dans
--               MapBackups/.../D puis deplaces dans ServerStorage/_PROTOS_HORS_MAP (jamais envoyes aux joueurs).
-- JAMAIS retire : tout ce qui porte un tag (contrat, NightLight...), tout ce qui est dans un modele STORE_*, PLOT_*, ENV_Hub_*, Entry,
-- Hub/Shops, Hub/Stalls, Hub/Zones, Greybox (portes de zone, points de ronde), Bounds_Invisible, LimitesInvisibles, Witnesses, WitnessPaths,
-- Rondes_Nuit, Trajets, Figurants, ni ServerStorage/Assets, AnimRigs, RBX_ANIMSAVES, MapBackups, _INBOX_CLEMENT, ni les 4 dossiers d'Ironix.
-- Les packs _BENCH_* du Creator Store ne sont pas dans le DEV (cherche le 11/12) : rien a faire ici, ils ne sont jamais ouverts.
-- Pour ecrire : DRY_RUN = false ET ARCHIVES_DISQUE_FAITES = true (les .rbxm de Archives_DEV existent) ; baisser les drapeaux des groupes non voulus.
-- MODE = "RESTAURER" remet B et C depuis la copie (attribut OrigParentPath) et D depuis _PROTOS_HORS_MAP ; A n'a pas de retour (archive disque).
-- SEULEMENT_C : liste de chemins sous Map (ex. { "Hub/Garden", "Zone_2/Navires" }) pour limiter l'analyse C a quelques groupes (analyse lourde :
-- environ 30 a 60 s par tranche de 10 000 pieces ; le script rend la main toutes les YIELD pieces).
local DRY_RUN = true
local MODE = "NETTOYER" -- "NETTOYER" | "RESTAURER"
local RETIRER_A = true
local RETIRER_B = true
local RETIRER_C = true
local RANGER_D = true
local B_INCLURE_FONDS = false
local ARCHIVES_DISQUE_FAITES = false
local SEULEMENT_C = nil
local C_PLAFOND = 4000 -- au plus 4000 pieces retirees par lancement C (prudence)
local C_AUSSI_COLLISION = false -- false : seules les pieces cachees SANS collision partent (une piece cachee mais solide peut tenir un mur) ; true : toutes

local DEV_PLACE_ID = 131580149465482
local DATE = "2026-12-11"
local BACKUP_NAME = DATE .. "_nettoyage"
local YIELD = 150
local NEAR_VPS, FAR_VPS = 14, 40
local TRANSPARENT_PASS = 0.2 -- une piece plus transparente que cela ne cache rien (vitre)

local A_WORKSPACE = { "_PREVIEW_ALLEE_RATEE", "_PREVIEW_UpgradeSigns", "_PROTO_FX_OUVERTURE", "_PROTO_FX_VAPEUR", "_PROTO_AURAS_CLAUDE",
	"_PROTO_AURA_ECLAIR", "_PROTO_AURA_FEU", "_PROTO_AURAS_6", "_APERCU_AURAS_LIVREES", "_PROTO_FEUX_BENCH", "_PROTO_FX_Z1_Bulles",
	"_ECOUTE_Casse", "_ECOUTE_PaquetH", "_ECOUTE_ClicsCaisse", "_ECOUTE_Confettis", "_ECOUTE_Victoire2", "_ECOUTE_Ouverture",
	"_ECOUTE_Son002", "_ECOUTE_AlarmeBraquage", "_ECOUTE_BullesTapis", "_ECOUTE_Son003" }
local A_SERVERSTORAGE = { "_PREVIEW_FX_BIOMES", "_PROTO_VFX_2026-11-27", "_PROTO_FX_OUVERTURE", "_OLD_UI", "FX_Auras_Import", "FX_Eclair_Cloud" }
local B_LISTE = { "Skyline" } -- sous Workspace/Map
local B_FONDS = { "Zone_5/Ciel", "Zone_4/Z4_Relief" }
local D_WORKSPACE = { "_PROTO_MAGASINS", "_PROTO_ANTIVOL", "_PROTO_VIDEO_MAP", "_PROTO_TRAILS" }
local D_DEST = "_PROTOS_HORS_MAP" -- sous ServerStorage
-- groupes de Map jamais analyses en C (contrat, fonctionnel)
local C_SKIP_NAMES = { Entry = true, Bounds_Invisible = true, LimitesInvisibles = true, Skyline = true, Shops = true, Stalls = true, Zones = true,
	Witnesses = true, WitnessPaths = true, Rondes_Nuit = true, Trajets = true, Figurants = true, Greybox = true }
local C_SKIP_PREFIX = { "STORE_", "PLOT_", "ENV_Hub_", "TruckSpawn", "FortuneVaultSpawn" }
local C_SKIP_ATTR = { "ItemId", "Zone", "PlotIndex", "GlassSide" }
local FUNCTIONAL = { "Attachment", "ParticleEmitter", "Light", "Sound", "Beam", "Trail", "BillboardGui", "SurfaceGui", "ProximityPrompt",
	"ClickDetector", "BaseScript", "Fire", "Smoke", "Sparkles", "Highlight", "Humanoid", "Constraint" }

local Tags = game:GetService("CollectionService")
local SSvc = game:GetService("ServerStorage")
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end

if game.PlaceId ~= DEV_PLACE_ID then note("[NETTOYAGE] STOP : ce n'est pas le DEV (PlaceId " .. tostring(game.PlaceId) .. ")") return fin() end
if game:GetService("RunService"):IsRunning() then note("[NETTOYAGE] STOP : Play en cours (Edit seulement)") return fin() end
local Map = workspace:FindFirstChild("Map")
if not Map then note("[NETTOYAGE] STOP : Workspace/Map introuvable") return fin() end
if not DRY_RUN and not ARCHIVES_DISQUE_FAITES and MODE == "NETTOYER" then
	note("[NETTOYAGE] STOP : ARCHIVES_DISQUE_FAITES = false (verifier les .rbxm de Archives_DEV/2026-12-11_nettoyage avant d'ecrire)")
	return fin()
end

local function get(root, path)
	local cur = root
	for seg in path:gmatch("[^/]+") do cur = cur and cur:FindFirstChild(seg) end
	return cur
end
local function countOf(inst)
	local n, bp, mp, tri = 0, 0, 0, 0
	local list = inst:GetDescendants()
	table.insert(list, inst)
	for _, d in ipairs(list) do
		n += 1
		if d:IsA("MeshPart") then bp += 1; mp += 1; tri += 400
		elseif d:IsA("UnionOperation") then bp += 1; tri += 300
		elseif d:IsA("WedgePart") then bp += 1; tri += 8
		elseif d:IsA("CornerWedgePart") then bp += 1; tri += 6
		elseif d:IsA("Part") then
			bp += 1
			tri += (d.Shape == Enum.PartType.Cylinder and 96) or (d.Shape == Enum.PartType.Ball and 320) or 12
		elseif d:IsA("BasePart") then bp += 1; tri += 12 end
	end
	return n, bp, mp, tri
end
local totals = { A = { 0, 0, 0 }, B = { 0, 0, 0 }, C = { 0, 0, 0 }, D = { 0, 0, 0 } }
local function addTotal(g, n, bp, tri) local t = totals[g]; t[1] += n; t[2] += bp; t[3] += tri end

local function ensureFolder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then f = Instance.new("Folder"); f.Name = name; f.Parent = parent end
	return f
end
local function backupRoot()
	local mb = SSvc:FindFirstChild("MapBackups")
	if not mb then error("ServerStorage/MapBackups introuvable") end
	return ensureFolder(mb, BACKUP_NAME)
end
local function pathOf(inst) return (inst:GetFullName():gsub("^Workspace%.", "")) end

-- ===== RESTAURER =====
if MODE == "RESTAURER" then
	local root = SSvc:FindFirstChild("MapBackups") and SSvc.MapBackups:FindFirstChild(BACKUP_NAME)
	if not root then note("[NETTOYAGE] RESTAURER : aucune copie " .. BACKUP_NAME) return fin() end
	local n = 0
	for _, grp in ipairs({ "B", "C" }) do
		local g = root:FindFirstChild(grp)
		if g then
			for _, d in ipairs(g:GetDescendants()) do
				local op = d:GetAttribute("OrigParentPath")
				if op then
					n += 1
					if not DRY_RUN then
						local parent = workspace
						for seg in op:gsub("^Workspace%.?", ""):gmatch("[^%.]+") do parent = parent and parent:FindFirstChild(seg) end
						if parent then local c = d:Clone(); c:SetAttribute("OrigParentPath", nil); c.Name = d:GetAttribute("OrigName") or c.Name; c:SetAttribute("OrigName", nil); c.Parent = parent end
					end
				end
			end
		end
	end
	local dest = SSvc:FindFirstChild(D_DEST)
	if dest then
		for _, name in ipairs(D_WORKSPACE) do
			local d = dest:FindFirstChild(name)
			if d then n += 1; if not DRY_RUN then d.Parent = workspace end end
		end
	end
	note(("[NETTOYAGE] RESTAURER : %d elements %s (A : pas de retour, voir Archives_DEV)"):format(n, DRY_RUN and "a remettre (DRY_RUN)" or "remis"))
	return fin()
end

-- ===== A =====
if RETIRER_A then
	local lines, found = {}, 0
	local function scan(root, names, label)
		for _, name in ipairs(names) do
			local f = root:FindFirstChild(name)
			if f then
				local n, bp, mp, tri = countOf(f)
				found += 1
				addTotal("A", n, bp, tri)
				lines[#lines + 1] = ("[A] %s/%s : %d instances, %d pieces (%d MeshPart), ~%d triangles"):format(label, name, n, bp, mp, tri)
				if not DRY_RUN then f:Destroy() end
			else
				lines[#lines + 1] = ("[A] %s/%s : absent (deja retire)"):format(label, name)
			end
		end
	end
	scan(workspace, A_WORKSPACE, "Workspace")
	scan(SSvc, A_SERVERSTORAGE, "ServerStorage")
	for _, l in ipairs(lines) do note(l) end
	note(("[A] %d dossiers %s ; total %d instances, %d pieces, ~%d triangles"):format(found, DRY_RUN and "a detruire" or "detruits", totals.A[1], totals.A[2], totals.A[3]))
end

-- ===== D =====
if RANGER_D then
	local dest = SSvc:FindFirstChild(D_DEST)
	if not dest then note("[D] ! ServerStorage/" .. D_DEST .. " introuvable : D ignore")
	else
		local n0 = 0
		for _, name in ipairs(D_WORKSPACE) do
			local f = workspace:FindFirstChild(name)
			if f then
				local n, bp, mp, tri = countOf(f)
				n0 += 1; addTotal("D", n, bp, tri)
				note(("[D] Workspace/%s : %d instances, %d pieces, ~%d triangles -> ServerStorage/%s (copie dans MapBackups/%s/D)"):format(name, n, bp, tri, D_DEST, BACKUP_NAME))
				if not DRY_RUN then
					local bk = ensureFolder(backupRoot(), "D")
					local c = f:Clone(); c.Parent = bk
					f.Parent = dest
				end
			else
				note("[D] Workspace/" .. name .. " : absent (deja range)")
			end
		end
		note(("[D] %d dossiers %s ; total %d instances, %d pieces, ~%d triangles"):format(n0, DRY_RUN and "a ranger" or "ranges", totals.D[1], totals.D[2], totals.D[3]))
	end
end

-- ===== B =====
if RETIRER_B then
	local list = {}
	for _, p in ipairs(B_LISTE) do list[#list + 1] = p end
	if B_INCLURE_FONDS then for _, p in ipairs(B_FONDS) do list[#list + 1] = p end end
	for _, p in ipairs(list) do
		local f = get(Map, p)
		if f then
			local n, bp, mp, tri = countOf(f)
			addTotal("B", n, bp, tri)
			note(("[B] Map/%s : %d instances, %d pieces (%d MeshPart), ~%d triangles"):format(p, n, bp, mp, tri))
			if not DRY_RUN then
				local bk = ensureFolder(backupRoot(), "B")
				local c = f:Clone()
				c:SetAttribute("OrigParentPath", pathOf(f.Parent))
				c:SetAttribute("OrigName", f.Name)
				c.Name = (p:gsub("/", "__"))
				c.Parent = bk
				f:Destroy()
			end
		else
			note("[B] Map/" .. p .. " : absent (deja retire)")
		end
	end
	note(("[B] %s ; total %d instances, %d pieces, ~%d triangles"):format(DRY_RUN and "a retirer" or "retire", totals.B[1], totals.B[2], totals.B[3]))
	if not B_INCLURE_FONDS then note("[B] (Zone_5/Ciel et Zone_4/Z4_Relief : fonds de ciel et montagnes, non inclus ; B_INCLURE_FONDS = true pour les retirer)") end
end

-- ===== C : pieces cachees =====
if RETIRER_C then
	-- points de vue
	local vps = {}
	local function vp(x, y, z) vps[#vps + 1] = Vector3.new(x, y, z) end
	local excl = {}
	for _, c in ipairs(workspace:GetChildren()) do
		if c.Name:sub(1, 1) == "_" or c.Name == "Camera" then excl[#excl + 1] = c end
	end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.IgnoreWater = true
	local base = {}
	for _, e in ipairs(excl) do base[#base + 1] = e end
	for _, nm in ipairs({ "Bounds_Invisible", "LimitesInvisibles" }) do local f = Map:FindFirstChild(nm); if f then base[#base + 1] = f end end
	rp.FilterDescendantsInstances = base
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = base
	local function free(x, y, z) return #workspace:GetPartBoundsInRadius(Vector3.new(x, y, z), 2, op) == 0 end
	-- grille de sol : x tous les 50 de -250 a 2450, z tous les 40 de -400 a 400, a 5 studs au-dessus du sol trouve
	local function groundY(x, z)
		local r = workspace:Raycast(Vector3.new(x, 12, z), Vector3.new(0, -40, 0), rp)
		if r and r.Normal.Y > 0.7 and r.Position.Y > -6 and r.Position.Y < 8 then return r.Position.Y end
	end
	for x = -250, 2450, 50 do
		for z = -420, 420, 40 do
			local gy = groundY(x, z)
			if gy and free(x, gy + 5, z) then
				vp(x, gy + 5, z)
				-- camera haute (zoom de 128 studs au plus) au-dessus de ce point : 60 et 120
				if x % 100 == 0 and z % 80 == 0 then
					if free(x, gy + 60, z) then vp(x, gy + 60, z) end
					if free(x, gy + 120, z) then vp(x, gy + 120, z) end
				end
			end
		end
	end
	for x = -250, 10, 60 do for z = -240, 240, 60 do vp(x, 60, z) end end
	-- interieur des magasins et des parcelles : grille 3 x 3 dans la boite du modele
	for _, t in ipairs({ "NPCStore", "PlayerPlot" }) do
		for _, m in ipairs(Tags:GetTagged(t)) do
			if m:IsDescendantOf(workspace) and m:IsA("Model") then
				local cf, size = m:GetBoundingBox()
				for i = -1, 1 do for j = -1, 1 do
					local p = cf.Position + Vector3.new(i * size.X * 0.3, 0, j * size.Z * 0.3)
					local gy = groundY(p.X, p.Z) or 0
					if free(p.X, gy + 5, p.Z) then vp(p.X, gy + 5, p.Z) end
				end end
			end
		end
	end
	note(("[C] %d points de vue (sol a 5 studs, camera haute 60 et 120, interieurs des magasins et parcelles)"):format(#vps))
	-- index par x (seaux de 100)
	local bucket = {}
	for i, v in ipairs(vps) do
		local b = math.floor(v.X / 100)
		bucket[b] = bucket[b] or {}
		table.insert(bucket[b], i)
	end
	local function nearest(pos, k, radius)
		local b0 = math.floor(pos.X / 100)
		local cand = {}
		local rb = math.ceil(radius / 100)
		for b = b0 - rb, b0 + rb do
			for _, i in ipairs(bucket[b] or {}) do cand[#cand + 1] = { i, (vps[i] - pos).Magnitude } end
		end
		table.sort(cand, function(a, b) return a[2] < b[2] end)
		local res = {}
		for n = 1, math.min(k, #cand) do res[n] = vps[cand[n][1]] end
		return res
	end
	local function spread(pos, k, radius)
		local near = nearest(pos, 400, radius)
		if #near <= k then return near end
		local res = {}
		for n = 1, k do res[n] = near[math.max(1, math.floor(n * #near / k))] end
		return res
	end
	-- un segment origine -> cible atteint-il la piece ? (les pieces presque transparentes ne bloquent pas)
	local function reaches(origin, target, part)
		local extra = nil
		local dir = target - origin
		for _ = 1, 4 do
			local r = workspace:Raycast(origin, dir, rp)
			if not r then if extra then rp.FilterDescendantsInstances = base end return true end
			local h = r.Instance
			if h == part or h:IsDescendantOf(part) then if extra then rp.FilterDescendantsInstances = base end return true end
			if h:IsA("Terrain") or h.Transparency < TRANSPARENT_PASS then
				if extra then rp.FilterDescendantsInstances = base end
				return false
			end
			extra = extra or table.clone(base)
			extra[#extra + 1] = h
			rp.FilterDescendantsInstances = extra
		end
		rp.FilterDescendantsInstances = base
		return false
	end
	local function samples(p)
		local cf, s = p.CFrame, p.Size
		local pts = { cf.Position }
		for _, sx in ipairs({ -0.45, 0.45 }) do for _, sy in ipairs({ -0.45, 0.45 }) do for _, sz in ipairs({ -0.45, 0.45 }) do
			pts[#pts + 1] = (cf * CFrame.new(s.X * sx, s.Y * sy, s.Z * sz)).Position
		end end end
		for _, a in ipairs({ { 0.5, 0, 0 }, { -0.5, 0, 0 }, { 0, 0.5, 0 }, { 0, -0.5, 0 }, { 0, 0, 0.5 }, { 0, 0, -0.5 } }) do
			pts[#pts + 1] = (cf * CFrame.new(s.X * a[1] * 0.98, s.Y * a[2] * 0.98, s.Z * a[3] * 0.98)).Position
		end
		return pts
	end
	local function seen(p)
		local pts = samples(p)
		local c = p.Position
		-- phase 1 : 14 points de vue les plus proches ; phase 2 : 40 repartis dans 700 studs
		for phase = 1, 2 do
			local set = phase == 1 and nearest(c, NEAR_VPS, 250) or spread(c, FAR_VPS, 700)
			for _, v in ipairs(set) do
				for _, s in ipairs(pts) do
					if reaches(v, s, p) then return true end
				end
			end
		end
		-- phase 3 : un joueur a pied tout pres (ruelles, recoins) : 4 rayons x 8 directions autour de la piece, a 5 studs au-dessus du sol
		for _, rad in ipairs({ 5, 12, 25, 45 }) do
			for a = 0, 7 do
				local x, z = c.X + math.cos(a * math.pi / 4) * rad, c.Z + math.sin(a * math.pi / 4) * rad
				local gy = groundY(x, z)
				if gy and free(x, gy + 5, z) then
					local v = Vector3.new(x, gy + 5, z)
					for _, s in ipairs(pts) do
						if reaches(v, s, p) then return true end
					end
				end
			end
		end
		return false
	end
	local function hasTag(inst)
		local cur = inst
		while cur and cur ~= Map do
			if #Tags:GetTags(cur) > 0 then return true end
			for _, a in ipairs(C_SKIP_ATTR) do if cur:GetAttribute(a) ~= nil then return true end end
			for _, pre in ipairs(C_SKIP_PREFIX) do if cur.Name:sub(1, #pre) == pre then return true end end
			if C_SKIP_NAMES[cur.Name] and cur.Parent ~= nil and (cur.Parent == Map or cur.Parent.Parent == Map or cur.Parent.Parent == workspace) then return true end
			cur = cur.Parent
		end
		return false
	end
	local function functional(p)
		for _, c in ipairs(p:GetChildren()) do
			for _, cls in ipairs(FUNCTIONAL) do if c:IsA(cls) then return true end end
		end
		return false
	end
	local function protected(p)
		if p.Transparency >= 0.95 then return true end
		if hasTag(p) or functional(p) then return true end
		-- dalle de sol / collision au niveau du sol : jamais retiree
		local top = p.Position.Y + p.Size.Y / 2
		if p.CanCollide and p.Size.Y <= 10 and top > -8 and top < 3 and p.Size.X * p.Size.Z >= 20 then return true end
		return false
	end
	-- groupes analyses
	local roots = {}
	if SEULEMENT_C then
		for _, path in ipairs(SEULEMENT_C) do local f = get(Map, path); if f then roots[#roots + 1] = f else note("[C] ! " .. path .. " introuvable") end end
	else
		for _, top in ipairs(Map:GetChildren()) do
			if not C_SKIP_NAMES[top.Name] then
				for _, c in ipairs(top:GetChildren()) do
					if not C_SKIP_NAMES[c.Name] and not (RETIRER_B and top.Name == "Skyline") then roots[#roots + 1] = c end
				end
			end
		end
	end
	local analysed, kept, hiddenList, nProt = 0, 0, {}, 0
	local perGroup = {}
	for _, rootInst in ipairs(roots) do
		local gkey = rootInst:GetFullName():gsub("^Workspace%.Map%.", "")
		local g = { n = 0, hidden = 0, tri = 0, collide = 0 }
		perGroup[#perGroup + 1] = { key = gkey, g = g }
		local list = rootInst:IsA("BasePart") and { rootInst } or rootInst:GetDescendants()
		for i, p in ipairs(list) do
			if p:IsA("BasePart") then
				if protected(p) then
					nProt += 1
				else
					analysed += 1; g.n += 1
					if not seen(p) then
						g.hidden += 1
						if p.CanCollide then g.collide += 1 end
						local _, _, _, tri = countOf(p)
						g.tri += tri
						hiddenList[#hiddenList + 1] = p
					end
				end
			end
			if i % YIELD == 0 then task.wait() end
		end
	end
	table.sort(perGroup, function(a, b) return a.g.hidden > b.g.hidden end)
	if not C_AUSSI_COLLISION then
		local keep, held = {}, 0
		for _, p in ipairs(hiddenList) do if p.CanCollide then held += 1 else keep[#keep + 1] = p end end
		note(("[C] %d pieces cachees mais solides (CanCollide) gardees (C_AUSSI_COLLISION = false) ; %d retirables"):format(held, #keep))
		hiddenList = keep
	end
	local hn, hTri = #hiddenList, 0
	for _, p in ipairs(hiddenList) do hTri += (p:IsA("MeshPart") and 400) or (p:IsA("UnionOperation") and 300) or 12 end
	for i, e in ipairs(perGroup) do
		if e.g.n > 0 and i <= 40 then
			note(("[C] %-46s analysees %5d  cachees %5d (%2.0f%%)  dont collision %4d  ~%d triangles"):format(e.key, e.g.n, e.g.hidden, 100 * e.g.hidden / math.max(1, e.g.n), e.g.collide, e.g.tri))
		end
	end
	note(("[C] %d pieces analysees, %d protegees (tags, magasins, sols, effets...), %d cachees (%.1f%%), ~%d triangles"):format(analysed, nProt, hn, 100 * hn / math.max(1, analysed), hTri))
	for i = 1, math.min(12, hn) do note("[C]   ex. " .. pathOf(hiddenList[i]) .. " [" .. hiddenList[i].ClassName .. " " .. string.format("%.0fx%.0fx%.0f", hiddenList[i].Size.X, hiddenList[i].Size.Y, hiddenList[i].Size.Z) .. "]") end
	totals.C = { hn, hn, hTri }
	if not DRY_RUN then
		if hn > C_PLAFOND then note("[C] STOP : " .. hn .. " pieces cachees, au-dela du plafond " .. C_PLAFOND .. " : relancer avec SEULEMENT_C ou monter C_PLAFOND") else
			local bk = ensureFolder(backupRoot(), "C")
			local folders = {}
			for i, p in ipairs(hiddenList) do
				local gname = p:GetFullName():gsub("^Workspace%.Map%.", ""):match("^([^%.]+%.[^%.]+)") or "Map"
				gname = gname:gsub("%.", "__")
				local gf = folders[gname] or ensureFolder(bk, gname)
				folders[gname] = gf
				local c = p:Clone()
				c:SetAttribute("OrigParentPath", pathOf(p.Parent))
				c.Parent = gf
				p:Destroy()
				if i % 200 == 0 then task.wait() end
			end
			note(("[C] %d pieces retirees (copie dans MapBackups/%s/C)"):format(hn, BACKUP_NAME))
		end
	end
end

local function line(g, label)
	local t = totals[g]
	return ("%s : %d instances, %d pieces, ~%d triangles"):format(label, t[1], t[2], t[3])
end
note("[NETTOYAGE] " .. (DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRIT") .. " | " .. line("A", "A") .. " | " .. line("B", "B") .. " | " .. line("C", "C") .. " | " .. line("D", "D"))
return fin()

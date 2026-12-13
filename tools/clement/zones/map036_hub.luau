--!nocheck
-- MAP-036 (13/12), etape 5 du lot : LE HUB, pour qu'on voie les magasins tout de suite et qu'ils ne soient jamais caches par le mur de la zone sure.
-- HYPOTHESE du Chef de projet, a faire confirmer par Clement avant d'ecrire : le « mur de la zone sure » est le mur est du hub (Map/Hub/Walls/EarthWalls, x 28,75, epaisseur 2,5, |z| 66 a 270,
-- hauteur 10 a 41) et sa porte (GatePost_N/S, ouverture |z| < 64,5, soit 129, la chaussee) ; la rue fait 240 de facade a facade (144 apres K = 0,6, chaussee 77).
-- A lancer APRES map036_retrecir.luau et map036_progression.luau (la rue a deja ses 144 de large).
--   H1 : porte elargie a toute la rue neuve (ouverture |z| < OPEN = 72,2) : GatePost_N/S et leurs Cap decalees vers l'exterieur de 7,7 ; les pieces du mur est qui commencent a |z| 66 sont raccourcies
--        pour commencer sous le nouveau montant (|z| = OPEN + 4) ;
--   H2 : mur bas pres de la porte : les pieces du mur est entre |z| = OPEN + 4 et |z| = H2_FIN (150) sont abaissees a H2_HAUT = 4 studs au-dessus de leur pied (les pieces qui depassent la bande
--        sont coupees en deux, la partie basse et la partie haute) ; les pieces « Top » posees sur la partie abaissee sont RANGEES (pas detruites) dans la sauvegarde.
-- Le NightWall est elargi par map036_nightwall.luau (a lancer AVANT) ; ici NIGHTWALL_OK se regle seul a la mesure.
-- Ne change ni la zone sure, ni les parcelles, ni les murs ouest, nord et sud du hub, ni le Terrain, ni Lighting, ni NightWall (elargi par map036_nightwall.luau).
-- DRY_RUN = true par defaut : liste les pieces du mur est (nom, boite), le plan (raccourcies, abaissees, coupees, rangees), l'etendue du NightWall, et les rayons hub -> vitres de la zone 1 (etat actuel).
-- Ecriture : DRY_RUN = false ET ALLOW_WRITE = true. Sauvegarde : ServerStorage/MapBackups/<DATE>_map036_hub (clones des pieces modifiees, attribut Map036H_Src = chemin, sans tags).
-- Retour : MODE = "RESTAURER". Garde : DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement.
local DRY_RUN = true
local ALLOW_WRITE = false
local MODE = "OUVRIR" -- ou "RESTAURER"
local ABANDONNE = true -- PLAN V2 (13/12) : la chaussee garde ses 128 (porte du hub 129) et les vitrines viennent au bord de la route ; cette etape n est plus necessaire. Mettre false seulement si Clement choisit la variante B (route reduite).
if ABANDONNE then print("[MAP036] etape abandonnee (plan v2 : route 128 gardee). Rien fait."); return end
local DATE = "2026-12-13"
local ETAPE = "map036_hub"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local OPEN = 72.2 -- demi-largeur de la rue neuve
local POST_D = 4 -- profondeur (z) d'un montant
local H2_FIN = 150
local H2_HAUT = 4
local WALL_X0, WALL_X1 = 24, 33 -- x du mur est
local NIGHTWALL_OK = false -- se regle SEUL plus bas : vrai quand le NightWall mesure au moins l'ouverture (map036_nightwall.luau lance avant)

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[HUB] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[HUB] ARRET : Play en cours, Edit seulement."); return fin() end
local WRITE = (not DRY_RUN) and ALLOW_WRITE
local NOM_SAUV = DATE .. "_" .. ETAPE
local MB = SS:FindFirstChild("MapBackups")
local mapF = workspace:FindFirstChild("Map")
local hub = mapF and mapF:FindFirstChild("Hub")
local walls = hub and hub:FindFirstChild("Walls")
if not walls then note("[HUB] ARRET : Map/Hub/Walls absent."); return fin() end
note(("[HUB] %s : %s"):format(MODE, WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)"))

local function pathOf(p)
	local cur = workspace
	for seg in string.gmatch(p, "[^/]+") do cur = cur and cur:FindFirstChild(seg) end
	return cur
end
local function relPath(inst) return (inst:GetFullName():gsub("^Workspace%.", ""):gsub("%.", "/")) end

if MODE == "RESTAURER" then
	local bk = MB and MB:FindFirstChild(NOM_SAUV)
	if not bk then note("ARRET : sauvegarde absente."); return fin() end
	local rec = WRITE and CS:TryBeginRecording("MAP036_hub_restaurer")
	local n = 0
	-- 1) pieces ajoutees par une coupe en deux : retirees
	for _, d in walls:GetDescendants() do if d:GetAttribute("Map036H_Coupe") then n += 1; if WRITE then d:Destroy() end end end
	-- 2) pieces d'origine remises
	for _, c in bk:GetChildren() do
		local src = c:GetAttribute("Map036H_Src")
		local cur = src and pathOf(src)
		if cur and cur:IsA("BasePart") then
			n += 1
			if WRITE then cur.CFrame = c.CFrame; cur.Size = c.Size; cur.Parent = c:GetAttribute("Map036H_Parent") and pathOf(c:GetAttribute("Map036H_Parent")) or cur.Parent end
		elseif src then
			local par = pathOf(c:GetAttribute("Map036H_Parent") or "")
			if par then
				n += 1
				if WRITE then local back = c:Clone(); back:SetAttribute("Map036H_Src", nil); back:SetAttribute("Map036H_Parent", nil); back.Parent = par end
			end
		end
	end
	if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("[HUB] RESTAURER %s : %d pieces."):format(WRITE and "fait" or "(simulation)", n))
	return fin()
end

-- ---------------------------------------------------------------- lecture
local function box(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return { x0 = q.X - hx, x1 = q.X + hx, y0 = q.Y - hy, y1 = q.Y + hy, z0 = q.Z - hz, z1 = q.Z + hz, aligned = (math.abs(r.X) > 0.999 or math.abs(l.X) > 0.999) and math.abs(u.Y) > 0.999 }
end
local posts = {}
for _, n in { "GatePost_N", "GatePost_N_Cap", "GatePost_S", "GatePost_S_Cap" } do
	local p = walls:FindFirstChild(n)
	if p and p:IsA("BasePart") then posts[#posts + 1] = p end
end
if #posts < 2 then note("ARRET : GatePost_N/S absents."); return fin() end
local est = {}
local ew = walls:FindFirstChild("EarthWalls")
for _, p in (ew and ew:GetDescendants() or {}) do
	if p:IsA("BasePart") then
		local b = box(p)
		if b.x0 >= WALL_X0 and b.x1 <= WALL_X1 then est[#est + 1] = { p = p, b = b } end
	end
end
table.sort(est, function(a, c) return math.abs(a.b.z0 + a.b.z1) < math.abs(c.b.z0 + c.b.z1) end)
note(("   %d montants, %d pieces du mur est (x %d a %d) dans EarthWalls"):format(#posts, #est, WALL_X0, WALL_X1))
for i, e in est do
	if i <= 14 then note(("   mur est : %s x %s-%s y %s-%s z %s-%s%s"):format(e.p.Name, f1(e.b.x0), f1(e.b.x1), f1(e.b.y0), f1(e.b.y1), f1(e.b.z0), f1(e.b.z1), e.b.aligned and "" or " (NON ALIGNE : a la main)")) end
end
for _, p in posts do local b = box(p); note(("   montant %s : x %s-%s z %s-%s y %s-%s"):format(p.Name, f1(b.x0), f1(b.x1), f1(b.z0), f1(b.z1), f1(b.y0), f1(b.y1))) end
local nw = mapF:FindFirstChild("Entry") and mapF.Entry:FindFirstChild("NightWall")
if nw then
	local z0, z1 = math.huge, -math.huge
	for _, p in nw:GetDescendants() do if p:IsA("BasePart") then local b = box(p); if b.z0 < z0 then z0 = b.z0 end if b.z1 > z1 then z1 = b.z1 end end end
	NIGHTWALL_OK = (z1 - z0) >= 2 * OPEN
	note(("   NightWall : z %s a %s (largeur %s) ; ouverture neuve %s ; %s"):format(f1(z0), f1(z1), f1(z1 - z0), f1(2 * OPEN), NIGHTWALL_OK and "assez large (NIGHTWALL_OK = vrai)" or "TROP ETROIT pour la porte elargie : la nuit, 2 x " .. f1(OPEN - (z1 - z0) / 2) .. " studs resteraient ouverts ; lancer map036_nightwall.luau d'abord"))
end

-- plan
local plan = { raccourcir = {}, abaisser = {}, couper = {}, ranger = {}, nonAligne = {} }
local base = OPEN + POST_D
for _, e in est do
	local b = e.b
	if not b.aligned then plan.nonAligne[#plan.nonAligne + 1] = e.p.Name
	else
		local lo, hi = math.min(math.abs(b.z0), math.abs(b.z1)), math.max(math.abs(b.z0), math.abs(b.z1))
		local straddle0 = b.z0 < 0 and b.z1 > 0
		if not straddle0 then
			if lo < base and hi > base then plan.raccourcir[#plan.raccourcir + 1] = e end
			local lo2 = math.max(lo, base)
			if hi > base and lo2 < H2_FIN then
				if b.y0 > 0.5 and b.y1 - b.y0 <= 4 and b.y0 > H2_HAUT then plan.ranger[#plan.ranger + 1] = e
				elseif hi > H2_FIN and lo2 < H2_FIN then plan.couper[#plan.couper + 1] = e
				else plan.abaisser[#plan.abaisser + 1] = e end
			end
		end
	end
end
note(("   plan : %d a raccourcir (H1), %d a abaisser, %d a couper en deux (H2), %d a ranger, %d non alignees (a la main)"):format(#plan.raccourcir, #plan.abaisser, #plan.couper, #plan.ranger, #plan.nonAligne))

-- rayons hub -> vitres de la zone 1
local function tire(from, to, rp) -- rayon qui ignore ce qui est invisible (Transparency >= 0,9) : Bounds, calques, plaques
	local ex = rp.FilterDescendantsInstances
	for _ = 1, 8 do
		local r = workspace:Raycast(from, to - from, rp)
		if r and r.Instance.Transparency >= 0.9 then ex[#ex + 1] = r.Instance; rp.FilterDescendantsInstances = ex else return r end
	end
	return nil
end
local z1 = mapF:FindFirstChild("Zone_1")
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.RespectCanCollide = false
local function rayons(titre)
	local ex = {}
	local fenetres = {}
	if z1 then
		for _, n in { "STORE_Z1_Superette", "STORE_Z1_Kiosque" } do
			local s = z1:FindFirstChild(n)
			local w = s and s:FindFirstChild("Window")
			if w then fenetres[#fenetres + 1] = w; for _, c in { "Window", "WindowFractured", "Shutter", "Bounds" } do local o = s:FindFirstChild(c); if o then ex[#ex + 1] = o end end end
		end
	end
	rp.FilterDescendantsInstances = ex
	local pts = { Vector3.new(-7, 5, 0), Vector3.new(15, 5, -100), Vector3.new(15, 5, -60), Vector3.new(15, 5, 0), Vector3.new(15, 5, 60), Vector3.new(15, 5, 100) }
	local vus, tot = 0, 0
	local detail = {}
	for i, from in pts do
		local v = 0
		for _, w in fenetres do
			for _, dx in { -0.3, 0, 0.3 } do
				local to = w.Position + Vector3.new(0, 0, 0) + w.CFrame.RightVector * (dx * w.Size.X)
				tot += 1
				local r = tire(from, to, rp)
				if r == nil or (r.Position - to).Magnitude < 2 then vus += 1; v += 1 end
			end
		end
		detail[#detail + 1] = ("(%s ; %s) %d"):format(f1(from.X), f1(from.Z), v)
	end
	note(("   rayons hub -> vitres de la zone 1 (%s) : %d / %d libres ; par point : %s"):format(titre, vus, tot, table.concat(detail, " ")))
	return vus, tot
end
rayons("etat actuel")

if not WRITE then
	note("[HUB] DRY_RUN termine. Ecrire seulement apres : (1) l'accord de Clement sur l'hypothese, (2) map036_nightwall.luau ecrit (NIGHTWALL_OK vrai).")
	return fin()
end
if nw and not NIGHTWALL_OK then note("[HUB] ECRITURE REFUSEE : le NightWall est plus etroit que la porte elargie (lancer map036_nightwall.luau)."); return fin() end

-- ---------------------------------------------------------------- ECRITURE
if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SS end
if MB:FindFirstChild(NOM_SAUV) then note("ARRET : MapBackups/" .. NOM_SAUV .. " existe deja (RESTAURER d'abord)."); return fin() end
local bk = Instance.new("Folder"); bk.Name = NOM_SAUV; bk.Parent = MB
local rec = CS:TryBeginRecording("MAP036_hub")
local saved = {}
local function sauver(p)
	if saved[p] then return end
	saved[p] = true
	local c = p:Clone()
	for _, d in c:GetDescendants() do for _, tg in Tags:GetTags(d) do Tags:RemoveTag(d, tg) end end
	for _, tg in Tags:GetTags(c) do Tags:RemoveTag(c, tg) end
	c:SetAttribute("Map036H_Src", relPath(p))
	c:SetAttribute("Map036H_Parent", relPath(p.Parent))
	c.Parent = bk
end
local function setZ(p, zA, zB) -- fixe l'etendue z (monde) d'une piece alignee, x et y gardes
	local c = p.CFrame
	local zl = (math.abs(c.RightVector.Z) > 0.5) and "X" or "Z"
	local len = math.abs(zB - zA)
	local s = p.Size
	p.Size = zl == "X" and Vector3.new(len, s.Y, s.Z) or Vector3.new(s.X, s.Y, len)
	p.CFrame = CFrame.new(c.Position.X, c.Position.Y, (zA + zB) / 2) * (c - c.Position)
end
local function setY(p, yA, yB)
	local c = p.CFrame
	local s = p.Size
	p.Size = Vector3.new(s.X, yB - yA, s.Z)
	p.CFrame = CFrame.new(c.Position.X, (yA + yB) / 2, c.Position.Z) * (c - c.Position)
end
-- H1 : montants
local dz = OPEN - 64.5
for _, p in posts do
	sauver(p)
	local sg = p.Position.Z >= 0 and 1 or -1
	p.CFrame = p.CFrame + Vector3.new(0, 0, sg * dz)
end
-- H1 : pieces du mur est qui commencent sous l'ancien montant
for _, e in plan.raccourcir do
	local p, b = e.p, e.b
	sauver(p)
	if b.z0 >= 0 then setZ(p, base, b.z1) else setZ(p, b.z0, -base) end
	e.b = box(p)
end
-- H2
local nAb, nCoupe, nRange = 0, 0, 0
for _, e in plan.abaisser do
	local p = e.p
	local b = box(p)
	sauver(p)
	setY(p, b.y0, b.y0 + math.min(H2_HAUT, b.y1 - b.y0))
	nAb += 1
end
for _, e in plan.couper do
	local p = e.p
	local b = box(p)
	sauver(p)
	local pos = b.z0 >= 0
	local zLo, zHi = pos and b.z0 or b.z1, pos and b.z1 or b.z0
	local limite = pos and H2_FIN or -H2_FIN
	local haute = p:Clone()
	haute:SetAttribute("Map036H_Coupe", true)
	haute.Parent = p.Parent
	setZ(p, math.min(zLo, limite), math.max(zLo, limite))
	local pb = box(p)
	setY(p, pb.y0, pb.y0 + math.min(H2_HAUT, pb.y1 - pb.y0))
	setZ(haute, math.min(limite, zHi), math.max(limite, zHi))
	nCoupe += 1
end
for _, e in plan.ranger do
	sauver(e.p)
	local dossier = bk:FindFirstChild("Rangees") or Instance.new("Folder")
	dossier.Name = "Rangees"; dossier.Parent = bk
	e.p.Parent = dossier
	nRange += 1
end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("[HUB] ECRIT : %d montants decales de %s, %d pieces raccourcies, %d abaissees, %d coupees, %d rangees."):format(#posts, f1(dz), #plan.raccourcir, nAb, nCoupe, nRange))
rayons("apres")
return fin()

--!nocheck
-- MAP-012 : PLACER LES ZONES AU BON ENDROIT DANS LA MAP (map-zones, 09/12).
-- Les pilotes _PROTO_ZONE1_LONG, _PROTO_ZONE2_PIRATE_V6 et _PROTO_ZONE3_NOEL sont batis dans le repere OX = 2400 (zone 1 : x 2430 = x 30 de la map). Ce script :
--   1. decale chaque pilote de -2400 en x (PivotTo pour les Model, CFrame pour les pieces ; Folder : on descend ; rien n'est renomme, deplace de dossier ni supprime) ;
--   2. liste et regle les chevauchements avec Map/Hub et Map/Entry sans toucher au hub : les pieces du pilote entierement dans le hub sont rangees, celles qui le coupent sont rognees (blocs droits) ;
--   3. range dans ServerStorage/_ANCIENNES_ZONES/Skyline_retire les pieces de Map/Skyline qui genent la rue ou les facades (x 20 a la fin de la zone 6, |z| < 350), attribut OrigParent ;
--   4. deplace les 6 ZoneGate (tag ZoneGate, attribut Zone garde) au debut de chaque zone, et les 12 NightPatrol (2 par zone, au quart et aux trois quarts, z et y gardes).
-- Il ne touche NI aux magasins NI a leurs tags (MAP-013 s'en charge apres), NI au Lighting, NI aux 4 dossiers d'Ironix.
-- Limites des zones : MESUREES sur les dalles de sol des pilotes (dessus a y 0, plus de 80 de large en z), jamais supposees. Zones 5 et 6 : 490 et 530 apres la zone 4 (L-659).
-- DRY_RUN = true par defaut : tout est mesure et liste, rien n'est ecrit. Garde DEV. Sauvegarde : un clone de chaque pilote dans ServerStorage/MapBackups avant tout decalage.
-- Pas de double passage : l'attribut Placement_X sur le pilote (valeur -2400) empeche de decaler deux fois.
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local SHIFT = -2400
local PILOTES = { "_PROTO_ZONE1_LONG", "_PROTO_ZONE2_PIRATE_V6", "_PROTO_ZONE3_NOEL" }
local ATTR = "Placement_X"
local LEN = { 160, 370, 410, 450, 490, 530 }          -- longueurs L-659 : seules les zones 5 et 6 en dependent (les 4 premieres debuts sont mesures)
local SKY_X0, SKY_ZMAX = 20, 350

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP-012] ARRET : ce n'est pas le DEV (PlaceId %d), rien n'a ete touche."):format(game.PlaceId))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local Tags = game:GetService("CollectionService")
note(("[MAP-012] %s"):format(DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local function bounds(p)
	local c, s = p.CFrame, p.Size
	local r, u, l = c.RightVector, c.UpVector, c.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	local q = c.Position
	return { q.X - hx, q.X + hx, q.Y - hy, q.Y + hy, q.Z - hz, q.Z + hz }
end
local function parts(root)
	local t = {}
	for _, d in root:GetDescendants() do if d:IsA("BasePart") and not d:IsA("Terrain") then t[#t + 1] = d end end
	return t
end

-- ---------------------------------------------------------------- 1. mesure des pilotes
local piloteInst, shifted = {}, {}
local before = {}
for i, nom in PILOTES do
	local z = workspace:FindFirstChild(nom)
	if not z then note(("1. %s ABSENT du Workspace : arret."):format(nom)); return fin() end
	piloteInst[i] = z
	shifted[i] = z:GetAttribute(ATTR) == SHIFT
	local mn, mx, ng, gmn, gmx, n = math.huge, -math.huge, 0, math.huge, -math.huge, 0
	for _, p in parts(z) do
		local b = bounds(p)
		n += 1
		mn, mx = math.min(mn, b[1]), math.max(mx, b[2])
		if p.ClassName ~= "MeshPart" and b[4] > -0.4 and b[4] < 0.4 and (b[4] - b[3]) >= 0.5 and (b[4] - b[3]) <= 8 and (b[6] - b[5]) >= 80 then
			ng += 1
			gmn, gmx = math.min(gmn, b[1]), math.max(gmx, b[2])
		end
	end
	before[i] = { n = n, mn = mn, mx = mx, gmn = gmn, gmx = gmx, ng = ng, desc = #z:GetDescendants() }
	note(("1. %s : %d pieces, %d descendants, x %.1f a %.1f ; dalles de sol %d : x %.1f a %.1f ; %s."):format(nom, n, #z:GetDescendants(), mn, mx, ng, gmn, gmx, shifted[i] and "DEJA DECALE (attribut Placement_X)" or "a decaler"))
end
-- debuts des zones (apres decalage) : mesures sur les dalles
local function afterX(i, x) return shifted[i] and x or (x + SHIFT) end
local start = {
	afterX(1, before[1].gmn), afterX(2, before[2].gmn), afterX(3, before[3].gmn), afterX(3, before[3].gmx),
}
start[5] = start[4] + LEN[4]
start[6] = start[5] + LEN[5]
local zoneEnd = start[6] + LEN[6]
for k = 1, 6 do
	local l = (k < 6) and (start[k + 1] - start[k]) or LEN[6]
	note(("   zone %d : debut x %.1f, longueur %.1f (L-659 : %d)%s"):format(k, start[k], l, LEN[k], (k <= 4 and math.abs(l - LEN[k]) > 15) and " : ecart avec L-659, a signaler" or ""))
end
note(("   fin de la zone 6 : x %.1f."):format(zoneEnd))
for i = 1, 3 do if before[i].ng == 0 then note(("ATTENTION : aucune dalle de sol reconnue dans %s : debut de zone non mesure."):format(PILOTES[i])) end end

-- ---------------------------------------------------------------- 2. hub et entree
local hubParts = {}
for _, nom in { "Hub", "Entry" } do
	local f = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild(nom)
	if f then for _, p in parts(f) do hubParts[#hubParts + 1] = { p = p, b = bounds(p) } end end
end
local hubMax = -math.huge
for _, h in hubParts do hubMax = math.max(hubMax, h.b[2]) end
note(("2. hub + entree : %d pieces, x jusqu'a %.1f."):format(#hubParts, hubMax))
local function ov(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) end
local toRetire, toTrim, toHand = {}, {}, {}
for i = 1, 3 do
	local off = shifted[i] and 0 or SHIFT
	for _, p in parts(piloteInst[i]) do
		local b = bounds(p)
		local vb = { b[1] + off, b[2] + off, b[3], b[4], b[5], b[6] }
		if vb[1] < hubMax + 1 then
			local cut = nil
			for _, h in hubParts do
				if ov(vb[1], vb[2], h.b[1], h.b[2]) > 0.05 and ov(vb[3], vb[4], h.b[3], h.b[4]) > 0.05 and ov(vb[5], vb[6], h.b[5], h.b[6]) > 0.05 then
					cut = math.max(cut or -math.huge, h.b[2])
				end
			end
			local inShop = false
			local a = p.Parent
			while a and a ~= piloteInst[i] do
				if a.Name:match("^GAB_Magasin") or a.Name:match("^STORE_") or Tags:HasTag(a, "NPCStore") then inShop = true; break end
				a = a.Parent
			end
			if cut and inShop then
				toHand[#toHand + 1] = p                       -- jamais un magasin : a la main
			elseif cut then
				if vb[2] <= cut + 0.05 then
					toRetire[#toRetire + 1] = p
				elseif p.ClassName == "Part" and p.Shape == Enum.PartType.Block and math.abs(p.CFrame.RightVector.X) > 0.999 and math.abs(p.CFrame.UpVector.Y) > 0.999 then
					toTrim[#toTrim + 1] = { p = p, cut = cut, off = off, vb = vb }
				else
					toHand[#toHand + 1] = p
				end
			end
		end
	end
end
note(("   chevauchements du pilote avec le hub : %d piece(s) entierement dans le hub (rangees), %d bloc(s) droit(s) rogne(s) a x du hub, %d a traiter a la main."):format(#toRetire, #toTrim, #toHand))
for k, p in toRetire do if k <= 6 then note("     rangee : " .. p:GetFullName()) end end
for k, t in toTrim do if k <= 6 then note(("     rognee : %s (de x %.1f a %.1f, coupee a x %.1f)"):format(t.p:GetFullName(), t.vb[1], t.vb[2], t.cut)) end end
for k, p in toHand do if k <= 6 then note("     A LA MAIN : " .. p:GetFullName()) end end

-- ---------------------------------------------------------------- 3. Skyline
local sky = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Skyline")
local skyOut = {}
if sky then
	for _, p in parts(sky) do
		local b = bounds(p)
		if b[2] > SKY_X0 and b[1] < zoneEnd and b[5] < SKY_ZMAX and b[6] > -SKY_ZMAX then skyOut[#skyOut + 1] = p end
	end
	note(("3. Map/Skyline : %d pieces au total, %d dans la boite x %d a %.0f, |z| < %d (rangees dans _ANCIENNES_ZONES/Skyline_retire), le reste ne bouge pas."):format(#parts(sky), #skyOut, SKY_X0, zoneEnd, SKY_ZMAX))
	for k, p in skyOut do if k <= 8 then note(("     %s : x %.0f, z %.0f"):format(p:GetFullName(), p.Position.X, p.Position.Z)) end end
else
	note("3. Map/Skyline absente.")
end

-- ---------------------------------------------------------------- 4. ZoneGate et NightPatrol
local gates, patrols = {}, {}
for _, g in Tags:GetTagged("ZoneGate") do
	local z = g:GetAttribute("Zone")
	if z then gates[z] = g end
end
for _, g in workspace:GetDescendants() do
	if g:IsA("Model") and g.Name:match("^ZoneGate_%d$") then
		local z = tonumber(g.Name:match("%d$"))
		if z and not gates[z] then gates[z] = g end
	end
end
for _, p in Tags:GetTagged("NightPatrol") do
	local z, ab = p.Name:match("^NightPatrol_Z(%d)_([AB])$")
	if z and p:IsA("BasePart") then patrols[#patrols + 1] = { p = p, z = tonumber(z), ab = ab } end
end
local function centerX(g)
	if g:IsA("Model") then local cf = g:GetBoundingBox(); return cf.Position.X end
	return g.Position.X
end
local nG = 0
for k = 1, 6 do
	local g = gates[k]
	if g then
		nG += 1
		note(("4. ZoneGate %d (%s) : x %.1f -> %.1f."):format(k, g:GetFullName(), centerX(g), start[k]))
	else
		note(("4. ZoneGate %d ABSENTE (tag ZoneGate avec attribut Zone, ou modele ZoneGate_%d)."):format(k, k))
	end
end
local nP = 0
for _, pt in patrols do
	local l = (pt.z < 6) and (start[pt.z + 1] - start[pt.z]) or LEN[6]
	pt.nx = start[pt.z] + l * (pt.ab == "A" and 0.25 or 0.75)
	nP += 1
	note(("   NightPatrol %s : x %.1f -> %.1f (z %.1f, y %.1f gardes)."):format(pt.p.Name, pt.p.Position.X, pt.nx, pt.p.Position.Z, pt.p.Position.Y))
end
note(("   %d ZoneGate et %d NightPatrol trouves (attendu 6 et 12)."):format(nG, nP))

if DRY_RUN then
	note("[MAP-012] DRY_RUN termine : rien n'a ete ecrit. Mettre DRY_RUN = false pour placer.")
	return fin()
end

-- ---------------------------------------------------------------- ECRITURE
CS:SetWaypoint("MAP-012 debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local anc = SS:FindFirstChild("_ANCIENNES_ZONES")
if not anc then anc = Instance.new("Folder"); anc.Name = "_ANCIENNES_ZONES"; anc.Parent = SS end
local function retire(p, folderName, extra)
	local f = anc:FindFirstChild(folderName)
	if not f then f = Instance.new("Folder"); f.Name = folderName; f.Parent = anc end
	p:SetAttribute("OrigParent", p.Parent and p.Parent:GetFullName() or "")
	if extra then p:SetAttribute("OrigNote", extra) end
	p.Parent = f
end

local function shiftTree(inst, v)
	for _, c in inst:GetChildren() do
		if c:IsA("Model") then
			c:PivotTo(c:GetPivot() + v)
		elseif c:IsA("BasePart") then
			c.CFrame = c.CFrame + v
		elseif c:IsA("Folder") then
			shiftTree(c, v)
		end
	end
end
local v = Vector3.new(SHIFT, 0, 0)
for i, z in piloteInst do
	if shifted[i] then
		note(("[1] %s : deja decale, saute."):format(z.Name))
	else
		local base = ("%s_placer_%s"):format(DATE, z.Name)
		local nm, k = base, 1
		while mb:FindFirstChild(nm) do k += 1; nm = base .. "_" .. k end
		local bk = z:Clone(); bk.Name = nm; bk.Parent = mb
		bk:SetAttribute(ATTR, nil)
		shiftTree(z, v)
		z:SetAttribute(ATTR, SHIFT)
		local mn, mx, n = math.huge, -math.huge, 0
		for _, p in parts(z) do local b = bounds(p); n += 1; mn, mx = math.min(mn, b[1]), math.max(mx, b[2]) end
		local ok = n == before[i].n and math.abs(mn - (before[i].mn + SHIFT)) < 0.05 and math.abs(mx - (before[i].mx + SHIFT)) < 0.05
		note(("[1] %s decale de %d : %d pieces (avant %d), x %.1f a %.1f (attendu %.1f a %.1f) : %s. Sauvegarde MapBackups/%s."):format(z.Name, SHIFT, n, before[i].n, mn, mx, before[i].mn + SHIFT, before[i].mx + SHIFT, ok and "ok" or "ECART", nm))
	end
end

-- hub : apres le decalage les boites sont dans le repere final (la liste a ete faite avec le decalage virtuel : refaire le calcul en reel)
local nRet, nTrim = 0, 0
for _, p in toRetire do
	retire(p, "Pilote_dans_hub")
	nRet += 1
end
for _, t in toTrim do
	local p = t.p
	local b = bounds(p)
	local newMin = t.cut
	local newMax = b[2]
	if newMax - newMin > 0.1 then
		local s = p.Size
		local along = (math.abs(p.CFrame.RightVector.X) > 0.999) and "X" or "Z"
		p.Size = (along == "X") and Vector3.new(newMax - newMin, s.Y, s.Z) or Vector3.new(s.X, s.Y, newMax - newMin)
		p.CFrame = CFrame.new((newMin + newMax) / 2, p.Position.Y, p.Position.Z) * (p.CFrame - p.CFrame.Position)
		p:SetAttribute("OrigSizeX", s.X)
		nTrim += 1
	end
end
note(("[2] hub : %d piece(s) rangee(s) dans _ANCIENNES_ZONES/Pilote_dans_hub, %d bloc(s) rogne(s) ; %d a traiter a la main (voir la liste)."):format(nRet, nTrim, #toHand))

local nSky = 0
for _, p in skyOut do retire(p, "Skyline_retire"); nSky += 1 end
note(("[3] Skyline : %d piece(s) rangee(s) dans _ANCIENNES_ZONES/Skyline_retire (attribut OrigParent)."):format(nSky))

for k = 1, 6 do
	local g = gates[k]
	if g then
		local dx = start[k] - centerX(g)
		g:SetAttribute("OrigX", centerX(g))
		if g:IsA("Model") then g:PivotTo(g:GetPivot() + Vector3.new(dx, 0, 0)) else g.CFrame = g.CFrame + Vector3.new(dx, 0, 0) end
	end
end
for _, pt in patrols do
	pt.p:SetAttribute("OrigX", pt.p.Position.X)
	pt.p.CFrame = pt.p.CFrame + Vector3.new(pt.nx - pt.p.Position.X, 0, 0)
end
note(("[4] %d ZoneGate et %d NightPatrol deplaces (attribut OrigX = ancienne position)."):format(nG, nP))
CS:SetWaypoint("MAP-012 fin")
note("[MAP-012] fait. Sauvegarder le .rbxl, ajouter la ligne du journal de Studio. Les magasins des pilotes n'ont encore ni tags ni enfants du contrat : portage = MAP-013.")
return fin()

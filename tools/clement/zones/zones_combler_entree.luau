--!nocheck
-- MAP-012 (suite) : COMBLER LE TROU ENTRE LE HUB ET LA ZONE 1 (map-zones, 09/12).
-- Apres le placement (-2400), le hub finit a x 30,4 et le sol / les facades de la zone 1 commencent a x 50 : vide de 19,6 studs.
-- Ne decale plus rien. Ce script :
--   1. range dans ServerStorage/_ANCIENNES_ZONES/Pilote_dans_hub (attribut OrigParent) les pieces du pilote qui sont DANS le hub
--      (Voisin_Hub_Pierre_80_PanCoupe : Tableau_Arc, Angle_Socle, Angle_Corniche, attendu 11) ;
--   2. etire vers l'ouest, jusqu'a x 30,4, chaque piece du pilote dont la face ouest est a x 50 (+-0,3) et qui court le long de x (>= 40 de long) :
--      dalles, chaussee, trottoirs, pelouses, haies, sols, murs de fond. Blocs droits seulement : la taille change sur l'axe x, le bord est est inchange ;
--   3. DUPLIQUE (au lieu d'etirer) les pieces courtes dont la face ouest est a 50 (modules repetes, fenetres, panneaux), decalees de la largeur du trou
--      (suffixe _Entree, attribut Entree_Copie) ; jamais dans un magasin ; l'original reçoit Entree_Dup (pas de double passage) ;
--   4. remet le ZoneGate de la zone 1 a x 30,4.
-- Aucune piece du hub ni de Map/Entry ne bouge. Pas de Lighting, pas d'Ironix. Les pieces non droites ou non alignees : listees « A LA MAIN », jamais touchees.
-- DRY_RUN = true par defaut : tout est mesure et liste, rien n'est ecrit. Garde DEV. Sauvegarde : clone du pilote dans ServerStorage/MapBackups.
local DRY_RUN = true
local DATE = "2026-12-09"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE1_LONG"
local HUB_X = 30.4            -- fin du hub (mesuree par le Chef) ; le script la remesure et le dit
local OLD_X = 50              -- face ouest des pieces de la zone 1
local TOL = 0.3
local LONG = 40               -- au moins 40 de long en x : etire ; moins : duplique
local ZONE = 1

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[ENTREE] ARRET : ce n'est pas le DEV (PlaceId %d), rien n'a ete touche."):format(game.PlaceId))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local Tags = game:GetService("CollectionService")
note(("[ENTREE] %s"):format(DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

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
local function ov(a0, a1, b0, b1) return math.min(a1, b1) - math.max(a0, b0) end

local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then note("ARRET : pilote " .. PILOTE .. " absent."); return fin() end
local function inShop(p)
	local a = p.Parent
	while a and a ~= pilote do
		if a.Name:match("^GAB_Magasin") or a.Name:match("^STORE_") or Tags:HasTag(a, "NPCStore") then return true end
		a = a.Parent
	end
	return false
end

-- hub : mesure
local hubParts, hubMax = {}, -math.huge
for _, nom in { "Hub", "Entry" } do
	local f = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild(nom)
	if f then for _, p in parts(f) do local b = bounds(p); hubParts[#hubParts + 1] = b; if nom == "Hub" then hubMax = math.max(hubMax, b[2]) end end end
end
note(("1. hub : %d pieces (hub + entree) ; le hub finit a x %.2f (attendu %.1f)%s."):format(#hubParts, hubMax, HUB_X, math.abs(hubMax - HUB_X) > 0.2 and " : ECART, ARRET si > 0,2 : prevenir le Chef" or ""))
if hubMax == -math.huge or math.abs(hubMax - HUB_X) > 0.2 then return fin() end
local DELTA = OLD_X - HUB_X

-- ---------------------------------------------------------------- 2. pieces dans le hub (a ranger)
local toRetire = {}
for _, p in parts(pilote) do
	local b = bounds(p)
	if b[2] <= HUB_X + 0.5 and (p.Name:match("^Tableau_Arc") or p.Name:match("^Angle_Socle") or p.Name:match("^Angle_Corniche")) then toRetire[#toRetire + 1] = p end
end
note(("2. pieces du pilote dans le hub (Tableau_Arc, Angle_Socle, Angle_Corniche, x <= %.1f) : %d (attendu 11)."):format(HUB_X + 0.5, #toRetire))
for k, p in toRetire do if k <= 12 then note(("     %s (x %.1f)"):format(p:GetFullName(), p.Position.X)) end end

-- ---------------------------------------------------------------- 3. etirer / dupliquer
local retiring = {}
for _, p in toRetire do retiring[p] = true end
local stretch, dup, hand = {}, {}, {}
local minBefore = math.huge
for _, p in parts(pilote) do
	if not retiring[p] then
		local b = bounds(p)
		minBefore = math.min(minBefore, b[1])
		if math.abs(b[1] - OLD_X) <= TOL and not p:GetAttribute("Entree_Dup") and not p:GetAttribute("Entree_Copie") and p:GetAttribute("Entree_Etire") == nil then
			local len = b[2] - b[1]
			local c = p.CFrame
			local function ax(v) return math.abs(v) > 0.9995 or math.abs(v) < 0.0005 end
			local aligned = ax(c.RightVector.X) and ax(c.RightVector.Y) and ax(c.RightVector.Z) and ax(c.UpVector.X) and ax(c.UpVector.Y) and ax(c.UpVector.Z)
			local block = p.ClassName == "Part" and p.Shape == Enum.PartType.Block
			-- 09/12 (Chef de projet, apres le DRY_RUN) : la ligne de depart et les etals ne se recopient pas
			local exclu = p:FindFirstAncestor("StartLine") ~= nil or p.Name == "StartLine" or p.Name:match("^Etal_") ~= nil or (p.Parent ~= nil and p.Parent.Name:match("^Etal_") ~= nil)
			if exclu then
				-- laisse tel quel, ni etire ni copie
			elseif inShop(p) then
				hand[#hand + 1] = { p = p, why = "dans un magasin" }
			elseif len >= LONG then
				if block and aligned then stretch[#stretch + 1] = { p = p, b = b }
				else hand[#hand + 1] = { p = p, why = (block and "non aligne" or (p.ClassName .. " non bloc")) .. ", long de " .. string.format("%.0f", len) } end
			elseif aligned or p:IsA("MeshPart") or p:IsA("Model") then
				dup[#dup + 1] = { p = p, b = b }
			else
				hand[#hand + 1] = { p = p, why = "court et non aligne" }
			end
		end
	end
end
note(("3. face ouest a x %.0f (+-%.1f) : %d a etirer (blocs droits >= %d de long), %d a dupliquer (courts, decales de %.1f), %d A LA MAIN."):format(OLD_X, TOL, #stretch, LONG, #dup, DELTA, #hand))
local function sample(list, key, n)
	for k, it in list do
		if k <= n then
			note(("     %s %s : x %.1f a %.1f, y %.1f a %.1f, z %.1f a %.1f%s"):format(key, it.p:GetFullName(), it.b and it.b[1] or 0, it.b and it.b[2] or 0, it.b and it.b[3] or 0, it.b and it.b[4] or 0, it.b and it.b[5] or 0, it.b and it.b[6] or 0, it.why and (" -> " .. it.why) or ""))
		end
	end
end
for _, it in hand do it.b = bounds(it.p) end
sample(stretch, "etire", 12)
sample(dup, "duplique", 10)
sample(hand, "A LA MAIN", 10)
-- apercu : les pieces etirees ne doivent pas toucher le hub
local clash = {}
for _, it in stretch do
	for _, h in hubParts do
		if ov(HUB_X, it.b[2], h[1], h[2]) > 0.05 and ov(it.b[3], it.b[4], h[3], h[4]) > 0.05 and ov(it.b[5], it.b[6], h[5], h[6]) > 0.05 then clash[#clash + 1] = it.p.Name; break end
	end
end
note(("   etirements qui entreraient dans le hub : %d %s"):format(#clash, table.concat(clash, ", ", 1, math.min(#clash, 6))))

-- ---------------------------------------------------------------- 4. ZoneGate 1
local gate
for _, g in Tags:GetTagged("ZoneGate") do if g:GetAttribute("Zone") == ZONE then gate = g end end
if not gate then for _, g in workspace:GetDescendants() do if g.Name == "ZoneGate_" .. ZONE then gate = g; break end end end
local function centerX(g) if g:IsA("Model") then return (g:GetBoundingBox()).Position.X end return g.Position.X end
if gate then note(("4. ZoneGate %d (%s) : x %.2f -> %.1f."):format(ZONE, gate:GetFullName(), centerX(gate), HUB_X)) else note("4. ZoneGate 1 ABSENTE : a poser a la main.") end

if DRY_RUN then
	note("[ENTREE] DRY_RUN termine : rien n'a ete ecrit. Lire les listes, puis DRY_RUN = false. Arreter et prevenir le Chef si : retire != 16, des etirements entrent dans le hub, des pieces A LA MAIN sont des dalles de rue ou des facades.")
	return fin()
end

-- ---------------------------------------------------------------- ECRITURE
CS:SetWaypoint("ENTREE debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local nm, k = ("%s_entree_%s"):format(DATE, PILOTE), 1
local base = nm
while mb:FindFirstChild(nm) do k += 1; nm = base .. "_" .. k end
local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
local nBefore = #parts(pilote)
note(("[0] sauvegarde MapBackups/%s (%d pieces)."):format(nm, nBefore))

local anc = SS:FindFirstChild("_ANCIENNES_ZONES")
if not anc then anc = Instance.new("Folder"); anc.Name = "_ANCIENNES_ZONES"; anc.Parent = SS end
local dest = anc:FindFirstChild("Pilote_dans_hub")
if not dest then dest = Instance.new("Folder"); dest.Name = "Pilote_dans_hub"; dest.Parent = anc end
for _, p in toRetire do
	p:SetAttribute("OrigParent", p.Parent and p.Parent:GetFullName() or "")
	p.Parent = dest
end
note(("[2] %d piece(s) rangee(s) dans _ANCIENNES_ZONES/Pilote_dans_hub (OrigParent)."):format(#toRetire))

local nSt, bad = 0, 0
for _, it in stretch do
	local p = it.p
	local d = it.b[1] - HUB_X
	local r, u, l = p.CFrame.RightVector, p.CFrame.UpVector, p.CFrame.LookVector
	local s = p.Size
	if math.abs(r.X) > 0.999 then p.Size = Vector3.new(s.X + d, s.Y, s.Z)
	elseif math.abs(u.X) > 0.999 then p.Size = Vector3.new(s.X, s.Y + d, s.Z)
	else p.Size = Vector3.new(s.X, s.Y, s.Z + d) end
	p.CFrame = p.CFrame + Vector3.new(-d / 2, 0, 0)
	p:SetAttribute("Entree_Etire", d)
	local b = bounds(p)
	if math.abs(b[1] - HUB_X) > 0.02 or math.abs(b[2] - it.b[2]) > 0.02 then bad += 1 end
	nSt += 1
end
note(("[3] %d piece(s) etiree(s) jusqu'a x %.1f (bord est inchange) : %d ecart(s)."):format(nSt, HUB_X, bad))
local nDup = 0
for _, it in dup do
	local p = it.p
	local c = p:Clone()
	c.Name = p.Name .. "_Entree"
	c:SetAttribute("Entree_Copie", true)
	c:PivotTo(p:GetPivot() + Vector3.new(-(it.b[1] - HUB_X), 0, 0))
	c.Parent = p.Parent
	p:SetAttribute("Entree_Dup", true)
	nDup += 1
end
note(("[3] %d piece(s) dupliquee(s) vers l'ouest (suffixe _Entree, Entree_Copie)."):format(nDup))
if gate then
	gate:SetAttribute("OrigX", centerX(gate))
	local dx = HUB_X - centerX(gate)
	if gate:IsA("Model") then gate:PivotTo(gate:GetPivot() + Vector3.new(dx, 0, 0)) else gate.CFrame = gate.CFrame + Vector3.new(dx, 0, 0) end
	note(("[4] ZoneGate 1 a x %.2f."):format(centerX(gate)))
end

-- controles apres
local nAfter, mn = #parts(pilote), math.huge
for _, p in parts(pilote) do mn = math.min(mn, bounds(p)[1]) end
note(("[C] pieces du pilote : avant %d, apres %d (attendu %d) ; plus petit x : %.2f (>= %.1f attendu hors pieces A LA MAIN)."):format(nBefore, nAfter, nBefore - #toRetire + nDup, mn, HUB_X))
local hubClash = 0
for _, p in parts(pilote) do
	local b = bounds(p)
	if b[1] < HUB_X - 0.05 then
		for _, h in hubParts do
			if ov(b[1], b[2], h[1], h[2]) > 0.05 and ov(b[3], b[4], h[3], h[4]) > 0.05 and ov(b[5], b[6], h[5], h[6]) > 0.05 then hubClash += 1; break end
		end
	end
end
note(("[C] pieces du pilote qui chevauchent encore le hub : %d."):format(hubClash))
CS:SetWaypoint("ENTREE fin")
note("[ENTREE] fait. Sauvegarder le .rbxl, ligne du journal de Studio, captures de la sortie du hub.")
return fin()

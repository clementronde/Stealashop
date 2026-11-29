--!nocheck
-- decor_cache_map.luau — audit fps phase 1, demande de Clément (29/11) : « retirer les éléments derrière les boutiques
-- qu'on ne voit pas ». Le décor que personne ne peut voir est DÉPLACÉ (jamais supprimé) dans
-- ServerStorage/MapBackups/Map_decor_cache_2026-11-29, avec l'attribut _Parent (chemin d'origine) et _Tags.
-- Méthode : des points de vue sur les chemins du joueur, à 5 studs (les yeux) et à 18 studs (la caméra reculée) :
--   rue de chaque zone (grille de 12 sur |z| ≤ 50), sol du hub dans les murs (grille de 16, sol trouvé par un rayon),
--   toits des magasins PNJ et des boutiques des joueurs (on peut s'y retrouver), et le haut de l'entrée.
-- Candidats : seulement le décor « derrière » (zones : |z| > 165 ; hub : au-delà des murs de terre), hors contrat,
-- hors pièces taguées ou sous un Model tagué, hors nuit (NightWall, NightLight, NightPatrol), hors collision de bord
-- (pièce à collision de plus de 50 studs³), hors dossiers « _ ».
-- Pour chaque candidat : rayons vers son centre et ses 4 coins hauts, depuis les 40 points de vue les plus proches.
-- Un rayon qui touche la pièce elle-même = visible. Aucun rayon = invisible = candidat au déplacement.
-- Les pièces CanQuery faux sont rendues interrogeables le temps du test, puis remises.
-- _G.DECOR_APPLIQUER = true pour déplacer ; sinon comptage à blanc (rapport par zone et par dossier).
local CS = game:GetService("CollectionService")
local APPLY = _G.DECOR_APPLIQUER == true
local MAP = workspace.Map
local NIGHT = { NightWall = true, NightLight = true, NightPatrol = true }
local function zoneName(p) local a = p while a.Parent and a.Parent ~= MAP do a = a.Parent end return a.Name end
local function isBehind(p)
	local z, pos, s = zoneName(p), p.Position, p.Size
	if z == "Hub" then
		-- hub : au-delà des murs, et tout le décor du jardin et des murs (derrière les boutiques) : les rayons tranchent
		if math.abs(pos.Z) - s.Z / 2 > 286 or pos.X + s.X / 2 < -290 then return true end
		return p:IsDescendantOf(MAP.Hub.Garden) or p:IsDescendantOf(MAP.Hub.Walls)
	end
	if z:match("^Zone_") then return math.abs(pos.Z) - math.max(s.X, s.Z) / 2 > 165 end
	return false
end
local function protected(p)
	if #CS:GetTags(p) > 0 then return true end
	local a = p.Parent
	while a and a ~= MAP do
		if a.Name:sub(1, 1) == "_" then return true end
		if #CS:GetTags(a) > 0 then return true end
		a = a.Parent
	end
	if p.CanCollide and p.Size.X * p.Size.Y * p.Size.Z > 50 then return true end
	return false
end
-- 1. candidats
local cand = {}
for _, p in MAP:GetDescendants() do
	if p:IsA("BasePart") and p.Transparency < 1 and isBehind(p) and not protected(p) then table.insert(cand, p) end
end
-- 2. points de vue
local views = {}
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = { MAP }
local function addView(v) table.insert(views, v + Vector3.new(0, 5, 0)) table.insert(views, v + Vector3.new(0, 18, 0)) end
for _, z in MAP:GetChildren() do
	if z.Name:match("^Zone_") then
		local mn, mx = math.huge, -math.huge
		for _, d in z:GetDescendants() do if d:IsA("BasePart") and math.abs(d.Position.Z) < 60 and d.Position.Y < 3 then mn = math.min(mn, d.Position.X) mx = math.max(mx, d.Position.X) end end
		for x = mn, mx, 12 do for _, zz in { -50, -25, 0, 25, 50 } do addView(Vector3.new(x, 0.5, zz)) end end
	end
end
-- hub : seulement le vrai sol où l'on marche (y < 3), le décor du jardin est ignoré par le rayon vers le bas
local rg = RaycastParams.new() rg.FilterType = Enum.RaycastFilterType.Exclude rg.FilterDescendantsInstances = { MAP.Hub.Garden.Decor, MAP.Skyline }
for x = -285, 25, 16 do
	for zz = -280, 280, 16 do
		local r = workspace:Raycast(Vector3.new(x, 120, zz), Vector3.new(0, -200, 0), rg)
		if r and r.Instance:IsDescendantOf(MAP) and r.Position.Y < 3 then addView(r.Position) end
	end
end
for _, s in CS:GetTagged("NPCStore") do
	if s:IsDescendantOf(MAP) then
		local c, sz = s:GetBoundingBox()
		for _, dx in { -0.3, 0.3 } do for _, dz in { -0.3, 0.3 } do table.insert(views, (c * CFrame.new(sz.X * dx, sz.Y / 2 + 5, sz.Z * dz)).Position) end end
	end
end
for _, s in CS:GetTagged("PlayerPlot") do
	if s:IsDescendantOf(MAP) then local c, sz = s:GetBoundingBox() table.insert(views, c.Position + Vector3.new(0, sz.Y / 2 + 5, 0)) end
end
-- 3. rendre les candidats interrogeables le temps du test
local restoreQ = {}
for _, p in cand do if not p.CanQuery then p.CanQuery = true table.insert(restoreQ, p) end end
local rq = RaycastParams.new() rq.FilterType = Enum.RaycastFilterType.Exclude
local excl = {}
for _, d in MAP:GetDescendants() do if d:IsA("BasePart") and d.Transparency >= 0.95 then table.insert(excl, d) end end
rq.FilterDescendantsInstances = excl
local visible, rays = {}, 0
for i, p in cand do
	local pos = p.Position
	-- les 40 points de vue les plus proches
	local near = {}
	for _, v in views do table.insert(near, { v, (v - pos).Magnitude }) end
	table.sort(near, function(a, b) return a[2] < b[2] end)
	local cf, h = p.CFrame, p.Size * 0.45
	local targets = { cf.Position, (cf * CFrame.new(h.X, h.Y, h.Z)).Position, (cf * CFrame.new(-h.X, h.Y, h.Z)).Position, (cf * CFrame.new(h.X, h.Y, -h.Z)).Position, (cf * CFrame.new(-h.X, h.Y, -h.Z)).Position }
	local seen = false
	for k = 1, math.min(40, #near) do
		local v = near[k][1]
		for _, t in targets do
			local dir = t - v
			local r = workspace:Raycast(v, dir * 1.02, rq)
			rays += 1
			if r and r.Instance == p then seen = true break end
		end
		if seen then break end
	end
	if seen then visible[p] = true end
	if i % 150 == 0 then task.wait() end
end
for _, p in restoreQ do p.CanQuery = false end
-- 4. rapport et déplacement
local byFolder, byZone, moved = {}, {}, 0
local MB = game.ServerStorage:FindFirstChild("MapBackups")
local dest
if APPLY then
	dest = MB:FindFirstChild("Map_decor_cache_2026-11-29") or Instance.new("Folder")
	dest.Name = "Map_decor_cache_2026-11-29"
	dest:SetAttribute("Note", "Décor de la map qu'aucun point de vue du joueur ne voit (tools/clement/perf/decor_cache_map.luau) ; _Parent = chemin d'origine")
	dest.Parent = MB
end
for _, p in cand do
	if not visible[p] then
		local z = zoneName(p)
		byZone[z] = (byZone[z] or 0) + 1
		local f = p.Parent and p.Parent:GetFullName():gsub("^Workspace%.Map%.", "") or "?"
		byFolder[f] = (byFolder[f] or 0) + 1
		if APPLY then
			p:SetAttribute("_Parent", p.Parent:GetFullName())
			local t = CS:GetTags(p) if #t > 0 then p:SetAttribute("_Tags", table.concat(t, ",")) end
			p.Parent = dest
			moved += 1
			if moved % 500 == 0 then task.wait() end
		end
	end
end
local out = { string.format("%s : %d points de vue, %d candidats, %d vus, %d invisibles, %d rayons", APPLY and "APPLIQUÉ" or "à blanc", #views, #cand, (function() local c = 0 for _ in visible do c += 1 end return c end)(), #cand - (function() local c = 0 for _ in visible do c += 1 end return c end)(), rays) }
local zl = {} for k, v in byZone do table.insert(zl, k .. " " .. v) end table.sort(zl)
table.insert(out, "invisibles par zone : " .. table.concat(zl, ", "))
local fl = {} for k, v in byFolder do table.insert(fl, { k, v }) end table.sort(fl, function(a, b) return a[2] > b[2] end)
for i = 1, math.min(25, #fl) do table.insert(out, "  " .. fl[i][1] .. " : " .. fl[i][2]) end
if APPLY then table.insert(out, "déplacées : " .. moved .. " dans " .. dest:GetFullName()) end
_G.DECOR_RAPPORT = table.concat(out, "\n")
return _G.DECOR_RAPPORT

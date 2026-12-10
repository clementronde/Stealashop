--[[
	boutique_echelle_descente.luau (OBJ-012, 2026-12-10)
	Clément (09/12) : « Il faut revoir aussi dans la boutique l'échelle et le garde-corps en haut pour que les
	utilisateurs puissent descendre plus facilement, parce que c'est trop compliqué. »

	À lancer en Edit dans le DEV, avec le jeton DEV, par l'exécutant Studio. Sans Play. Aucun script laissé dans le modèle.
	Touche seulement `ReplicatedStorage/Assets/Plots/PLOT_Shop/Floor_2` (gabarit) : `HoleRail`, `Ladder` / `ClimbTruss`,
	et ajoute `ClimbTruss_2`... et `Descente_Marque_F` / `_B`. Aucun nom du contrat PLOT_* ne change (contrôle en fin de
	script : mêmes DisplaySlot_, CollectPad_, DisplayStand_, DisplayUpgradePoint, StageUpgradePoint, Look_ avant / après).
	Les 6 boutiques du hub n'ont pas de Floor_2 (le serveur copie celui du gabarit) : rien d'autre à traiter. Ce script ne
	relance pas grande_boutique_v1.luau : inutile de relancer hub/rarest_ecarte.luau.

	SOLUTION A (recommandée) : « échelle centrée dans la trémie, ouverte devant et derrière, assez large pour qu'on
	ne la rate pas ».
	  1. Garde-corps `HoleRail` : ouverture de OPEN_WIDTH studs (4 par défaut) au milieu des deux côtés parallèles à X
	     (côté façade z 1,4 et côté mur du fond z 4,6). Les bras latéraux et les poteaux d'angle restent. Les barres qui
	     traversent l'ouverture sont raccourcies ou coupées en deux ; les poteaux dans l'ouverture sont retirés.
	  2. `Ladder` : décalée en z pour que `ClimbTruss` soit au milieu de la profondeur de la trémie (z 3,0), de sorte qu'on
	     l'attrape en venant de la façade comme du fond (marge d'environ 0,6 stud de chaque côté).
	  3. `ClimbTruss` : montée jusqu'à 3,2 studs au-dessus du plancher (un R15 debout, bassin à environ 3 studs, la touche
	     en arrivant) et élargie à OPEN_WIDTH par des copies côte à côte (un TrussPart fait 2 studs de large : ClimbTruss,
	     ClimbTruss_2). Propriétés copiées de l'existant (invisible, collision, etc.).
	  4. Repère visuel : deux bandes Neon de la couleur du garde-corps au bord de l'ouverture, sur le plancher
	     (`Descente_Marque_F` et `_B`), sans collision.
	  5. Rapport des pièces de Floor_2 qui gêneraient l'approche (3 studs devant chaque ouverture, 6 studs de haut).

	Sécurité : DRY_RUN = true par défaut : relevé complet imprimé (c'est le relevé OBJ-012), rien d'écrit. Le script
	s'arrête (rien d'écrit) si le gabarit n'a pas la forme attendue (trémie de 4,4 x 3,2, Ladder/ClimbTruss, HoleRail).
	Écriture : DRY_RUN = false. Sauvegarde : ServerStorage/MapBackups/2026-12-10_PLOT_Shop_echelle/Floor_2_AVANT (une seule
	fois). Annuler : ROLLBACK = true (remet Floor_2_AVANT à la place de Floor_2). Rejouable : une seconde passe ne change rien.
	Après l'écriture : save_place, ligne dans docs/claude/journal-studio.md.
]]

local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local History = game:GetService("ChangeHistoryService")

local DRY_RUN = true
local ROLLBACK = false
local OPEN_WIDTH = 4.0 -- ouverture du garde-corps, studs
local TRUSS_ABOVE = 3.2 -- le TrussPart dépasse du plancher de tant
local CENTER_LADDER = true
local WIDEN_TRUSS = true
local MARK_EDGE = true
local BACKUP_NAME = "2026-12-10_PLOT_Shop_echelle"

-- trémie livrée par grande_boutique_v1 (liaison L-321), repère de la boutique : x -2,2 à 2,2, z 1,4 à 4,6
local HOLE = { x0 = -2.2, x1 = 2.2, z0 = 1.4, z1 = 4.6 }
local EDGE_TOL = 0.9 -- une pièce est « sur le bord » si son centre est à moins de 0,9 de la ligne du bord
local EPS = 0.02

local nOk, nEchec, nWarn = 0, 0, 0
local function note(s: string) print("[echelle] " .. s) end
local function check(c: boolean, msg: string): boolean
	if c then nOk += 1; note("[OK] " .. msg) else nEchec += 1; note("[ECHEC] " .. msg) end
	return c
end
local function warn2(msg: string) nWarn += 1; note("[A VOIR] " .. msg) end
local function f(x: number): string return string.format("%.2f", x) end
local function fin(): string
	local r = string.format("[echelle] termine : %d [OK], %d [ECHEC], %d [A VOIR]%s", nOk, nEchec, nWarn, if DRY_RUN then " (DRY_RUN : rien d'ecrit)" else "")
	print(r)
	return r
end

local function waypoint(name: string)
	pcall(function() History:SetWaypoint(name) end)
end

-- ======================================================================= retrouver le gabarit
local assets = RS:FindFirstChild("Assets")
local plots = assets and assets:FindFirstChild("Plots")
local T = plots and plots:FindFirstChild("PLOT_Shop")
if not (T and T:IsA("Model")) then
	check(false, "ReplicatedStorage/Assets/Plots/PLOT_Shop introuvable")
	return fin()
end
local PV = T:GetPivot()
note(("pivot du gabarit : (%s ; %s ; %s)"):format(f(PV.Position.X), f(PV.Position.Y), f(PV.Position.Z)))

local backups = SS:FindFirstChild("MapBackups")
local saveFolder = backups and backups:FindFirstChild(BACKUP_NAME)

if ROLLBACK then
	local avant = saveFolder and saveFolder:FindFirstChild("Floor_2_AVANT")
	if not check(avant ~= nil, "sauvegarde Floor_2_AVANT trouvee") then return fin() end
	if DRY_RUN then note("ROLLBACK a blanc : Floor_2 serait remplace par Floor_2_AVANT") return fin() end
	waypoint("echelle rollback avant")
	local cur = T:FindFirstChild("Floor_2")
	if cur then cur:Destroy() end
	local k = (avant :: Instance):Clone()
	k.Name = "Floor_2"
	k.Parent = T
	waypoint("echelle rollback apres")
	check(true, "Floor_2 remis depuis la sauvegarde")
	return fin()
end

local F = T:FindFirstChild("Floor_2")
if not check(F ~= nil and F:IsA("Model"), "Floor_2 dans le gabarit") then return fin() end
local ladder = (F :: Instance):FindFirstChild("Ladder")
local rail = (F :: Instance):FindFirstChild("HoleRail")
if not check(ladder ~= nil, "Floor_2/Ladder") or not check(rail ~= nil, "Floor_2/HoleRail") then return fin() end
local truss = (ladder :: Instance):FindFirstChild("ClimbTruss", true)
if not check(truss ~= nil and truss:IsA("BasePart"), "Ladder/ClimbTruss (BasePart)") then return fin() end
truss = truss :: BasePart

-- ======================================================================= outils
local function partsOf(root: Instance): { BasePart }
	local t: { BasePart } = {}
	if root:IsA("BasePart") then t[1] = root end
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then t[#t + 1] = d end
	end
	return t
end

-- boîte englobante dans le repère de la boutique
local function box(p: BasePart): (Vector3, Vector3, CFrame)
	local lc = PV:ToObjectSpace(p.CFrame)
	local hs = p.Size / 2
	local ex = (lc.RightVector * hs.X):Abs() + (lc.UpVector * hs.Y):Abs() + (lc.LookVector * hs.Z):Abs()
	local c = lc.Position
	return c - ex, c + ex, lc
end

local function union(list: { BasePart }): (Vector3, Vector3)
	local lo = Vector3.new(math.huge, math.huge, math.huge)
	local hi = Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, p in list do
		local a, b = box(p)
		lo = Vector3.new(math.min(lo.X, a.X), math.min(lo.Y, a.Y), math.min(lo.Z, a.Z))
		hi = Vector3.new(math.max(hi.X, b.X), math.max(hi.Y, b.Y), math.max(hi.Z, b.Z))
	end
	return lo, hi
end

local function axisIndex(lc: CFrame, world: Vector3): number?
	local axes = { lc.RightVector, lc.UpVector, lc.LookVector }
	for i, ax in axes do
		if math.abs(ax:Dot(world)) > 0.999 then return i end
	end
	return nil
end

local function describe(p: BasePart): string
	local lo, hi = box(p)
	return ("%s (%s) taille %sx%sx%s, x %s..%s, y %s..%s, z %s..%s, couleur %s, matiere %s, transp %s, collision %s"):format(
		p.Name, p.ClassName, f(p.Size.X), f(p.Size.Y), f(p.Size.Z), f(lo.X), f(hi.X), f(lo.Y), f(hi.Y), f(lo.Z), f(hi.Z),
		p.Color:ToHex(), p.Material.Name, f(p.Transparency), tostring(p.CanCollide))
end

-- contrat : noms comptés avant / après
local CONTRACT = { "^DisplaySlot_", "^CollectPad_", "^DisplayStand_", "^DisplayUpgradePoint$", "^StageUpgradePoint", "^Look_" }
local function contractCount(): { [string]: number }
	local out: { [string]: number } = {}
	for _, pat in CONTRACT do out[pat] = 0 end
	for _, d in T:GetDescendants() do
		for _, pat in CONTRACT do
			if d.Name:match(pat) then out[pat] += 1 end
		end
	end
	return out
end
local contractAvant = contractCount()

-- ======================================================================= relevé
note("=== RELEVE (repere de la boutique, studs) ===")
local slabs: { BasePart } = {}
for _, n in { "Floor2_A", "Floor2_B", "Floor2_C", "Floor2_D" } do
	local s = (F :: Instance):FindFirstChild(n)
	if s and s:IsA("BasePart") then
		slabs[#slabs + 1] = s
		note("plancher " .. describe(s))
	else
		warn2(n .. " absent ou pas une BasePart")
	end
end
local floorTop = 23.7
if slabs[1] then
	local _, hi = box(slabs[1])
	floorTop = hi.Y
end
check(math.abs(floorTop - 23.7) < 0.3, ("dessus du plancher de l'etage y = %s (attendu 23,7)"):format(f(floorTop)))

local railParts = partsOf(rail :: Instance)
local rlo, rhi = union(railParts)
note(("garde-corps HoleRail : %d pieces, boite x %s..%s, y %s..%s, z %s..%s (hauteur au-dessus du plancher : %s)"):format(
	#railParts, f(rlo.X), f(rhi.X), f(rlo.Y), f(rhi.Y), f(rlo.Z), f(rhi.Z), f(rhi.Y - floorTop)))
for _, p in railParts do note("  rail " .. describe(p)) end
local okForme = check(rlo.X > HOLE.x0 - 1.5 and rhi.X < HOLE.x1 + 1.5 and rlo.Z > HOLE.z0 - 1.5 and rhi.Z < HOLE.z1 + 1.5
	and (rhi.X - rlo.X) > 3.0, "le garde-corps entoure bien la tremie attendue (x -2,2 a 2,2, z 1,4 a 4,6, a 1,5 pres)")

local ladderParts = partsOf(ladder :: Instance)
local llo, lhi = union(ladderParts)
note(("echelle Ladder : %d pieces, boite x %s..%s, y %s..%s, z %s..%s"):format(#ladderParts, f(llo.X), f(lhi.X), f(llo.Y), f(lhi.Y), f(llo.Z), f(lhi.Z)))
for _, p in ladderParts do note("  echelle " .. describe(p)) end
local tlo, thi, tlc = box(truss :: BasePart)
note("TrussPart de grimpe : " .. describe(truss :: BasePart) .. (if (truss :: BasePart):IsA("TrussPart") then (", Style " .. (truss :: any).Style.Name) else " (PAS un TrussPart)"))
check((truss :: BasePart):IsA("TrussPart"), "ClimbTruss est un TrussPart")
local ixTX, ixTY = axisIndex(tlc, Vector3.xAxis), axisIndex(tlc, Vector3.yAxis)
check(ixTX ~= nil and ixTY ~= nil, "ClimbTruss est aligne sur les axes de la boutique")
local tcz = (tlo.Z + thi.Z) / 2
local holeCz = (HOLE.z0 + HOLE.z1) / 2
local holeCx = (HOLE.x0 + HOLE.x1) / 2
note(("milieu du truss en z %s (milieu de la tremie %s) ; haut du truss %s (plancher %s, soit %s au-dessus) ; bas %s"):format(
	f(tcz), f(holeCz), f(thi.Y), f(floorTop), f(thi.Y - floorTop), f(tlo.Y)))

-- ======================================================================= classer le garde-corps
type Op = { kind: string, part: BasePart, a: number?, b: number?, edge: string, why: string }
local ops: { Op } = {}
local O0, O1 = holeCx - OPEN_WIDTH / 2, holeCx + OPEN_WIDTH / 2
if okForme then
	for _, p in railParts do
		local lo, hi, lc = box(p)
		local cx, cz = (lo.X + hi.X) / 2, (lo.Z + hi.Z) / 2
		local edge: string? = nil
		if math.abs(cz - HOLE.z0) <= EDGE_TOL then edge = "facade (z 1,4)"
		elseif math.abs(cz - HOLE.z1) <= EDGE_TOL then edge = "fond (z 4,6)" end
		-- un bras latéral long (le long de Z) ne compte pas comme un bord, même s'il touche un angle
		if edge and (hi.Z - lo.Z) > 1.2 and (hi.Z - lo.Z) > (hi.X - lo.X) then edge = nil end
		if edge then
			local a, b = lo.X, hi.X
			local len = b - a
			if len <= 1.0 then
				if cx > O0 + EPS and cx < O1 - EPS then
					ops[#ops + 1] = { kind = "destroy", part = p, edge = edge, why = "poteau dans l'ouverture" }
				end
			elseif b <= O0 + EPS or a >= O1 - EPS then
				-- hors de l'ouverture : on garde
			elseif a >= O0 - EPS and b <= O1 + EPS then
				ops[#ops + 1] = { kind = "destroy", part = p, edge = edge, why = "barre entierement dans l'ouverture" }
			elseif a < O0 and b > O1 then
				ops[#ops + 1] = { kind = "split", part = p, a = a, b = b, edge = edge, why = "barre qui traverse l'ouverture" }
			elseif a < O0 then
				ops[#ops + 1] = { kind = "trim", part = p, a = a, b = O0, edge = edge, why = "barre raccourcie cote gauche" }
			else
				ops[#ops + 1] = { kind = "trim", part = p, a = O1, b = b, edge = edge, why = "barre raccourcie cote droit" }
			end
		end
	end
	note(("--- garde-corps : %d operations pour une ouverture de %s (x %s..%s) sur les deux bords paralleles a X"):format(#ops, f(OPEN_WIDTH), f(O0), f(O1)))
	for _, op in ops do
		local why = op.why
		if op.kind ~= "destroy" and op.part:IsA("MeshPart") then why ..= " : MeshPart, a couper a la main (non touchee par le script)" end
		note(("  %s %s [%s] : %s"):format(op.kind, op.part.Name, op.edge, why))
	end
	if #ops == 0 then note("aucune piece du garde-corps ne gene l'ouverture : deja ouvert, ou autre disposition (voir la liste ci-dessus)") end
end

-- ======================================================================= pièces qui gêneraient l'approche
local removed: { [Instance]: boolean } = {}
for _, op in ops do if op.kind == "destroy" then removed[op.part] = true end end
local function approach(zA: number, zB: number, label: string)
	local lo = Vector3.new(O0, floorTop, math.min(zA, zB))
	local hi = Vector3.new(O1, floorTop + 6, math.max(zA, zB))
	local seen: { string } = {}
	for _, p in partsOf(F :: Instance) do
		if removed[p] or p:IsDescendantOf(ladder :: Instance) or p.Name:match("^Descente_Marque") then continue end
		local a, b = box(p)
		if a.X < hi.X and b.X > lo.X and a.Y < hi.Y - EPS and b.Y > lo.Y + EPS and a.Z < hi.Z and b.Z > lo.Z then
			if p:IsDescendantOf(rail :: Instance) then
				local isEdge = math.abs(((a.Z + b.Z) / 2) - HOLE.z0) <= EDGE_TOL or math.abs(((a.Z + b.Z) / 2) - HOLE.z1) <= EDGE_TOL
				if not isEdge then continue end -- les bras latéraux sont hors de l'ouverture
			end
			seen[#seen + 1] = ("%s (collision %s)"):format(p:GetFullName():gsub("^.-Floor_2%.", ""), tostring(p.CanCollide))
		end
	end
	if #seen > 0 then warn2(("approche %s : %d piece(s) dans la zone : %s"):format(label, #seen, table.concat(seen, ", "))) else check(true, ("approche %s : rien dans les 3 studs devant l'ouverture"):format(label)) end
end
approach(HOLE.z0 - 3, HOLE.z0, "cote facade")
approach(HOLE.z1, math.min(HOLE.z1 + 3, 8), "cote fond")

-- plan de l'échelle
local newTop = floorTop + TRUSS_ABOVE
local dz = if CENTER_LADDER then holeCz - tcz else 0
if CENTER_LADDER and math.abs(dz) > 1.7 then
	warn2(("decalage de l'echelle de %s trop grand (> 1,7) : echelle non deplacee, a regarder dans Studio"):format(f(dz)))
	dz = 0
end
local nTruss = if WIDEN_TRUSS and ixTX then math.max(1, math.ceil(OPEN_WIDTH / math.max(0.5, (thi.X - tlo.X)) - 1e-6)) else 1
note(("plan echelle : decalage z %s, haut du truss -> y %s (%s au-dessus du plancher), %d truss(es) de %s de large"):format(f(dz), f(math.max(thi.Y, newTop)), f(TRUSS_ABOVE), nTruss, f(thi.X - tlo.X)))

if not (okForme and ixTX and ixTY) then
	note("forme inattendue : arret avant toute ecriture")
	return fin()
end
if DRY_RUN then
	note("DRY_RUN : relevé et plan imprimes, rien d'ecrit. Relancer avec DRY_RUN = false pour appliquer.")
	return fin()
end

-- ======================================================================= ÉCRITURE
waypoint("echelle avant")
if not backups then
	backups = Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = SS
end
saveFolder = (backups :: Instance):FindFirstChild(BACKUP_NAME)
if not saveFolder then
	saveFolder = Instance.new("Folder")
	saveFolder.Name = BACKUP_NAME
	saveFolder:SetAttribute("Note", "Floor_2 du gabarit PLOT_Shop avant OBJ-012 (echelle et garde-corps). Rollback : ROLLBACK = true dans boutique_echelle_descente.luau.")
	saveFolder.Parent = backups
end
if not (saveFolder :: Instance):FindFirstChild("Floor_2_AVANT") then
	local k = (F :: Instance):Clone()
	k.Name = "Floor_2_AVANT"
	k.Parent = saveFolder
	note("sauvegarde : MapBackups/" .. BACKUP_NAME .. "/Floor_2_AVANT")
else
	note("sauvegarde deja presente (non ecrasee)")
end

-- 1. garde-corps
local function setSpanX(p: BasePart, a: number, b: number): boolean
	local _, _, lc = box(p)
	local ix = axisIndex(lc, Vector3.xAxis)
	if not ix then return false end
	local comps = { p.Size.X, p.Size.Y, p.Size.Z }
	comps[ix] = b - a
	p.Size = Vector3.new(comps[1], comps[2], comps[3])
	local c = lc.Position
	p.CFrame = PV * (CFrame.new((a + b) / 2, c.Y, c.Z) * lc.Rotation)
	return true
end
local nDestroy, nTrim, nSplit = 0, 0, 0
for _, op in ops do
	local p = op.part
	if op.kind == "destroy" then
		p:Destroy(); nDestroy += 1
	elseif p:IsA("MeshPart") then
		warn2(p.Name .. " : MeshPart non touchee")
	elseif op.kind == "trim" then
		if setSpanX(p, op.a :: number, op.b :: number) then nTrim += 1 else warn2(p.Name .. " : pas aligne sur X, non coupe") end
	elseif op.kind == "split" then
		local k = p:Clone()
		k.Parent = p.Parent
		if setSpanX(p, op.a :: number, O0) and setSpanX(k, O1, op.b :: number) then
			nSplit += 1
		else
			k:Destroy()
			warn2(p.Name .. " : pas aligne sur X, non coupe")
		end
	end
end
check(true, ("garde-corps : %d retirees, %d raccourcies, %d coupees en deux"):format(nDestroy, nTrim, nSplit))

-- 2. échelle
local function shiftZ(d: number)
	local v = PV:VectorToWorldSpace(Vector3.new(0, 0, d))
	if (ladder :: Instance):IsA("Model") then
		(ladder :: Model):PivotTo((ladder :: Model):GetPivot() + v)
	else
		for _, p in partsOf(ladder :: Instance) do p.CFrame += v end
	end
end
if math.abs(dz) > 0.05 then
	shiftZ(dz)
	note("echelle decalee en z de " .. f(dz))
end

-- 3. TrussPart : montée et élargissement
local tr = truss :: BasePart
local lo2, hi2, lc2 = box(tr)
local iy = ixTY :: number
local bottom = lo2.Y
local top = math.max(hi2.Y, newTop)
do
	local comps = { tr.Size.X, tr.Size.Y, tr.Size.Z }
	comps[iy] = top - bottom
	tr.Size = Vector3.new(comps[1], comps[2], comps[3])
end
local width = hi2.X - lo2.X
local cz2 = (lo2.Z + hi2.Z) / 2
local rot = lc2.Rotation
for i = 1, nTruss do
	local x = holeCx + (i - (nTruss + 1) / 2) * width
	local p: BasePart = tr
	if i > 1 then
		local found = (ladder :: Instance):FindFirstChild("ClimbTruss_" .. i, true)
		if found and found:IsA("BasePart") then
			p = found
		else
			local copy = tr:Clone()
			copy.Name = "ClimbTruss_" .. i
			copy.Parent = tr.Parent
			p = copy
		end
	end
	local comps = { p.Size.X, p.Size.Y, p.Size.Z }
	comps[iy] = top - bottom
	p.Size = Vector3.new(comps[1], comps[2], comps[3])
	p.CFrame = PV * (CFrame.new(x, (bottom + top) / 2, cz2) * rot)
end
check(true, ("ClimbTruss : %d piece(s), y %s..%s (plancher %s), z %s"):format(nTruss, f(bottom), f(top), f(floorTop), f(cz2)))

-- 4. repères au sol
if MARK_EDGE then
	local colorRef = railParts[1] and railParts[1].Color or Color3.fromHex("F2C230")
	for _, e in { { "Descente_Marque_F", HOLE.z0 - 0.35 }, { "Descente_Marque_B", HOLE.z1 + 0.35 } } do
		local found = (F :: Instance):FindFirstChild(e[1] :: string)
		local p: BasePart
		if found and found:IsA("BasePart") then
			p = found
		else
			p = Instance.new("Part")
			p.Name = e[1] :: string
			p.Parent = F
		end
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = colorRef
		p.Size = Vector3.new(OPEN_WIDTH, 0.1, 0.5)
		p.CFrame = PV * CFrame.new(holeCx, floorTop + 0.05, e[2] :: number)
	end
	check(true, "reperes Descente_Marque_F et _B poses (Neon, sans collision)")
end

-- 5. contrôles de fin
local contractApres = contractCount()
local same = true
for _, pat in CONTRACT do
	if contractAvant[pat] ~= contractApres[pat] then
		same = false
		note(("  %s : %d -> %d"):format(pat, contractAvant[pat], contractApres[pat]))
	end
end
check(same, "noms du contrat inchanges (DisplaySlot_, CollectPad_, DisplayStand_, DisplayUpgradePoint, StageUpgradePoint, Look_)")
local scripts = 0
for _, d in T:GetDescendants() do if d:IsA("LuaSourceContainer") then scripts += 1 end end
check(scripts == 0, "aucun script dans le gabarit")
waypoint("echelle apres")
return fin()

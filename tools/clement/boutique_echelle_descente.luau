--[[
	boutique_echelle_descente.luau (OBJ-012, 2026-12-10, corrigé le 10/12 après le DRY_RUN du DEV)
	Clément (09/12) : « Il faut revoir aussi dans la boutique l'échelle et le garde-corps en haut pour que les
	utilisateurs puissent descendre plus facilement, parce que c'est trop compliqué. »

	À lancer en Edit dans le DEV, avec le jeton DEV, par l'exécutant Studio. Sans Play. Aucun script laissé dans le modèle.
	Touche seulement `ReplicatedStorage/Assets/Plots/PLOT_Shop/Floor_2` (gabarit) : `HoleRail`, `Ladder` / `ClimbTruss`,
	et ajoute `ClimbTruss_2` et `Descente_Marque_F`. Aucun nom du contrat PLOT_* ne change (contrôle en fin de script :
	mêmes DisplaySlot_, CollectPad_, DisplayStand_, DisplayUpgradePoint, StageUpgradePoint, Look_ avant / après).
	Les 6 boutiques du hub n'ont pas de Floor_2 (le serveur copie celui du gabarit) : rien d'autre à traiter. Ce script ne
	relance pas grande_boutique_v1.luau : inutile de relancer hub/rarest_ecarte.luau.

	CE QUE LE RELEVÉ DU DEV A MONTRÉ (10/12), et qui change le plan d'origine :
	  - Le gabarit est au repère monde (pivot 0,0,0, sans rotation). Plancher de l'étage : dessus y 23,7.
	  - `HoleRail` : 12 pièces, hauteur 3,0 au-dessus du plancher. Il est en U ouvert vers le fond : une lisse de façade
	    (Front_Top, x -2,2 à 2,2, z 1,4) avec 3 poteaux, deux lisses latérales (Left_Top, Right_Top, z 1,4 à 4,6), et
	    seulement deux poteaux d'angle (Left_Post2, Right_Post2) au bord du fond. PAS de lisse au fond : le seul bord à
	    ouvrir est la façade.
	  - Au fond de la trémie (z 4,6) le plancher continue (Floor2_D, z 4,6 à 8,0), puis la plinthe du mur du fond
	    (Plinth_B, z 6,5 à 7,6). `ClimbTruss` (2 x 24 x 2, invisible, collision) est posé SUR Floor2_D : x -1 à 1,
	    z 4,6 à 6,6, y 0,3 à 24,3 (0,6 au-dessus du plancher). Ses barreaux visibles (Ladder) sont collés devant lui, à
	    z 4,38. Le grimpeur se tient DANS la trémie, face au fond : il lui faut du vide devant le truss (3,2 studs
	    aujourd'hui). Recentrer le truss au milieu de la trémie (z 3,0, face avant z 2,0) ne laisserait que 0,6 stud
	    devant lui : le corps du grimpeur passerait dans le bord du plancher de façade. L'échelle reste donc collée au
	    fond (conception d'origine, qui marche à la montée) ; le décalage « -2,60 » du DRY_RUN n'est pas un défaut.
	  - Derrière le truss il n'y a pas de passage : 1,9 stud de plancher puis la plinthe. Les 3 pièces de Frame_Etage
	    signalées (Back_L1/Pane_B : vitre sans collision ; Back_L1/Plinth_B : plinthe de 1,1 de haut ; Belt_B : bande
	    dont le dessus est à 0,02 du plancher) ne sont sur aucun chemin. Elles ne sont plus comptées « à voir »
	    (les pièces sans collision ou au ras du plancher sont ignorées) ; la plinthe peut quand même être ouverte
	    avec OPEN_BACK_PLINTH = true (coupée en deux sur OPEN_WIDTH, même matière et même couleur).

	SOLUTION A (corrigée) :
	  1. Garde-corps `HoleRail` : ouverture de OPEN_WIDTH studs (4) au milieu de la lisse de façade. Les lisses latérales et
	     les poteaux d'angle restent. Une lisse qui traverse l'ouverture est coupée en deux ; un poteau dedans est retiré.
	     (Un éventuel bord du fond est traité de la même façon s'il existe.)
	  2. `Ladder` / `ClimbTruss` : restent collés au fond (aucun recentrage en z par défaut). LADDER_SHIFT_Z permet d'avancer
	     l'échelle vers la façade de quelques dixièmes ; le script refuse tout décalage qui laisserait moins de
	     MIN_FRONT_CLEAR (2,0) devant le truss.
	  3. `ClimbTruss` élargi à OPEN_WIDTH par des copies côte à côte (un TrussPart fait 2 studs de large : ClimbTruss,
	     ClimbTruss_2), centrées sur la trémie en x. Le haut n'est PAS monté (TRUSS_ABOVE = 0,6 = tel quel) : un truss
	     qui dépasse beaucoup le plancher fait poser le grimpeur sur un pilier invisible en arrivant. À remonter
	     seulement si le test en Play montre qu'on le rate.
	  4. Repère visuel : une bande Neon de la couleur du garde-corps sur le plancher devant l'ouverture
	     (`Descente_Marque_F`), sans collision. (Plus de repère `_B` : le fond est fermé par le plancher.)

	Sécurité : DRY_RUN = true par défaut : relevé complet imprimé, rien d'écrit. Le script s'arrête (rien d'écrit) si le
	gabarit n'a pas la forme attendue (trémie de 4,4 x 3,2, Ladder/ClimbTruss, HoleRail). Écriture : DRY_RUN = false.
	Sauvegarde : ServerStorage/MapBackups/2026-12-10_PLOT_Shop_echelle/Floor_2_AVANT (une seule fois). Annuler :
	ROLLBACK = true (remet Floor_2_AVANT à la place de Floor_2). Rejouable : une seconde passe ne change rien.
	Après l'écriture : save_place, ligne dans docs/claude/journal-studio.md.
]]

local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local History = game:GetService("ChangeHistoryService")

local DRY_RUN = true
local ROLLBACK = false
local OPEN_WIDTH = 4.0 -- ouverture du garde-corps, studs
local TRUSS_ABOVE = 0.6 -- le haut du TrussPart au-dessus du plancher (jamais abaissé ; 0,6 = comme aujourd'hui)
local LADDER_SHIFT_Z = 0.0 -- avance (négatif) ou recule (positif) l'échelle en z ; 0 = collée au fond, comme livrée
local MIN_FRONT_CLEAR = 2.0 -- vide minimal devant la face avant du truss, jusqu'au bord de façade de la trémie
local WIDEN_TRUSS = true
local MARK_EDGE = true
local OPEN_BACK_PLINTH = false -- ouvrir aussi la plinthe du mur du fond (inutile : aucun chemin derrière l'échelle)
local BACKUP_NAME = "2026-12-10_PLOT_Shop_echelle"

-- trémie livrée par grande_boutique_v1 (liaison L-321), repère de la boutique : x -2,2 à 2,2, z 1,4 à 4,6
local HOLE = { x0 = -2.2, x1 = 2.2, z0 = 1.4, z1 = 4.6 }
local EDGE_TOL = 0.9 -- une pièce est « sur le bord » si son centre est à moins de 0,9 de la ligne du bord
local FLUSH_TOL = 0.1 -- une pièce dont le dessus est à moins de 0,1 au-dessus du plancher ne gêne pas le passage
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
local holeCz = (HOLE.z0 + HOLE.z1) / 2
local holeCx = (HOLE.x0 + HOLE.x1) / 2
local tFront = tlo.Z
local tcx = (tlo.X + thi.X) / 2
note(("truss : face avant z %s, dos z %s (milieu de la tremie z %s, bord du fond z %s) ; haut y %s (plancher %s, soit %s au-dessus) ; bas y %s"):format(
	f(tFront), f(thi.Z), f(holeCz), f(HOLE.z1), f(thi.Y), f(floorTop), f(thi.Y - floorTop), f(tlo.Y)))
local flush = math.abs(tFront - HOLE.z1) <= 0.3
if flush then
	note("l'echelle est collee au bord du fond de la tremie (posee sur Floor2_D) : conception d'origine, le grimpeur se tient dans la tremie")
else
	warn2(("le truss n'est pas colle au bord du fond (face avant z %s, bord z %s) : forme differente de celle relevee le 10/12"):format(f(tFront), f(HOLE.z1)))
end
if math.abs(tcx - holeCx) > 0.3 then
	warn2(("truss decale en x : centre %s pour une tremie centree en %s"):format(f(tcx), f(holeCx)))
end

-- ======================================================================= classer le garde-corps
type Op = { kind: string, part: BasePart, a: number?, b: number?, edge: string, why: string }
local ops: { Op } = {}
local O0, O1 = holeCx - OPEN_WIDTH / 2, holeCx + OPEN_WIDTH / 2
local nBackLong, nBackPost = 0, 0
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
			if edge == "fond (z 4,6)" then
				if len > 1.0 then nBackLong += 1 else nBackPost += 1 end
			end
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
	note(("bord du fond du garde-corps : %d lisse(s), %d poteau(x) d'angle (attendu au relevé du 10/12 : 0 lisse, 2 poteaux : le fond est ferme par le plancher)"):format(nBackLong, nBackPost))

	-- plinthe du mur du fond : seulement si demandé (aucun chemin derrière l'échelle)
	if OPEN_BACK_PLINTH then
		local pl = (F :: Instance):FindFirstChild("Plinth_B", true)
		if pl and pl:IsA("BasePart") then
			local lo, hi = box(pl)
			if lo.X < O0 - EPS and hi.X > O1 + EPS then
				ops[#ops + 1] = { kind = "split", part = pl, a = lo.X, b = hi.X, edge = "mur du fond", why = "plinthe ouverte au droit du passage" }
			end
		else
			warn2("OPEN_BACK_PLINTH : Plinth_B introuvable")
		end
	end

	note(("--- garde-corps : %d operations pour une ouverture de %s (x %s..%s)"):format(#ops, f(OPEN_WIDTH), f(O0), f(O1)))
	for _, op in ops do
		local why = op.why
		if op.kind ~= "destroy" and op.part:IsA("MeshPart") then why ..= " : MeshPart, a couper a la main (non touchee par le script)" end
		note(("  %s %s [%s] : %s"):format(op.kind, op.part.Name, op.edge, why))
	end
	if #ops == 0 then note("aucune piece du garde-corps ne gene l'ouverture : deja ouvert, ou autre disposition (voir la liste ci-dessus)") end
end

-- ======================================================================= pièces qui gêneraient l'approche
local removed: { [Instance]: boolean } = {}
-- les pièces retirées, et celles que le script coupe en deux ou raccourcit hors de l'ouverture (O0..O1),
-- ne gêneront plus le passage ; une MeshPart n'est pas coupée par le script : elle reste comptée
for _, op in ops do
	if op.kind == "destroy" or ((op.kind == "split" or op.kind == "trim") and not op.part:IsA("MeshPart")) then
		removed[op.part] = true
	end
end
-- info = true : on liste sans compter « à voir » (zone qui n'est sur aucun chemin)
local function approach(zA: number, zB: number, label: string, info: boolean)
	local lo = Vector3.new(O0, floorTop, math.min(zA, zB))
	local hi = Vector3.new(O1, floorTop + 6, math.max(zA, zB))
	local seen: { string } = {}
	local ignored: { string } = {}
	for _, p in partsOf(F :: Instance) do
		if removed[p] or p:IsDescendantOf(ladder :: Instance) or p.Name:match("^Descente_Marque") then continue end
		local a, b = box(p)
		if a.X < hi.X and b.X > lo.X and a.Y < hi.Y - EPS and b.Y > lo.Y + EPS and a.Z < hi.Z and b.Z > lo.Z then
			if p:IsDescendantOf(rail :: Instance) then
				local isEdge = math.abs(((a.Z + b.Z) / 2) - HOLE.z0) <= EDGE_TOL or math.abs(((a.Z + b.Z) / 2) - HOLE.z1) <= EDGE_TOL
				if not isEdge then continue end -- les bras latéraux sont hors de l'ouverture
			end
			local nom = ("%s (collision %s, dessus a %s au-dessus du plancher)"):format(p:GetFullName():gsub("^.-Floor_2%.", ""), tostring(p.CanCollide), f(b.Y - floorTop))
			if (not p.CanCollide) or b.Y <= floorTop + FLUSH_TOL then
				ignored[#ignored + 1] = nom
			else
				seen[#seen + 1] = nom
			end
		end
	end
	if #ignored > 0 then note(("approche %s : %d piece(s) ignoree(s) (sans collision ou au ras du plancher) : %s"):format(label, #ignored, table.concat(ignored, ", "))) end
	if #seen > 0 then
		local msg = ("approche %s : %d piece(s) qui bloquent : %s"):format(label, #seen, table.concat(seen, ", "))
		if info then note("[info] " .. msg) else warn2(msg) end
	else
		check(true, ("approche %s : rien qui bloque dans la zone (3 studs, 6 de haut)"):format(label))
	end
end
approach(HOLE.z0 - 3, HOLE.z0, "cote facade", false)
if flush and not OPEN_BACK_PLINTH then
	-- derrière l'échelle : plancher de 1,9 puis plinthe, aucune ouverture au fond : zone sans objet
	approach(HOLE.z1, math.min(HOLE.z1 + 3, 8), "cote fond (sans objet : l'echelle ferme le fond)", true)
elseif not flush then
	approach(HOLE.z1, math.min(HOLE.z1 + 3, 8), "cote fond", false)
end

-- plan de l'échelle
local newTop = floorTop + TRUSS_ABOVE
local dz = LADDER_SHIFT_Z
if dz ~= 0 then
	local clearAfter = (tFront + dz) - HOLE.z0
	if clearAfter < MIN_FRONT_CLEAR then
		warn2(("decalage z %s refuse : il ne laisserait que %s studs devant le truss (minimum %s) ; echelle non deplacee"):format(f(dz), f(clearAfter), f(MIN_FRONT_CLEAR)))
		dz = 0
	end
end
local clearFront = (tFront + dz) - HOLE.z0
if clearFront >= MIN_FRONT_CLEAR then
	check(true, ("vide devant le truss : %s studs jusqu'au bord de facade (minimum %s)"):format(f(clearFront), f(MIN_FRONT_CLEAR)))
else
	warn2(("peu de vide devant le truss : %s studs (minimum %s) : le grimpeur risque de toucher le bord de facade"):format(f(clearFront), f(MIN_FRONT_CLEAR)))
end
local nTruss = if WIDEN_TRUSS and ixTX then math.max(1, math.ceil(OPEN_WIDTH / math.max(0.5, (thi.X - tlo.X)) - 1e-6)) else 1
note(("plan echelle : decalage z %s, haut du truss -> y %s (%s au-dessus du plancher), %d truss(es) de %s de large centres sur x %s"):format(
	f(dz), f(math.max(thi.Y, newTop)), f(math.max(thi.Y, newTop) - floorTop), nTruss, f(thi.X - tlo.X), f(holeCx)))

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
check(true, ("garde-corps et plinthe : %d retirees, %d raccourcies, %d coupees en deux"):format(nDestroy, nTrim, nSplit))

-- 2. échelle (décalage en z seulement si demandé)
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

-- 3. TrussPart : élargissement (et montée seulement si TRUSS_ABOVE le demande)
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
check(true, ("ClimbTruss : %d piece(s), y %s..%s (plancher %s), z %s..%s, largeur totale %s"):format(nTruss, f(bottom), f(top), f(floorTop), f(cz2 - (hi2.Z - lo2.Z) / 2), f(cz2 + (hi2.Z - lo2.Z) / 2), f(nTruss * width)))

-- 4. repère au sol devant l'ouverture de façade (plus de repère côté fond : le fond est fermé)
local oldB = (F :: Instance):FindFirstChild("Descente_Marque_B")
if oldB then oldB:Destroy() end
if MARK_EDGE then
	local colorRef = railParts[1] and railParts[1].Color or Color3.fromHex("F2C230")
	local found = (F :: Instance):FindFirstChild("Descente_Marque_F")
	local p: BasePart
	if found and found:IsA("BasePart") then
		p = found
	else
		p = Instance.new("Part")
		p.Name = "Descente_Marque_F"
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
	p.CFrame = PV * CFrame.new(holeCx, floorTop + 0.05, HOLE.z0 - 0.35)
	check(true, "repere Descente_Marque_F pose (Neon, sans collision)")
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

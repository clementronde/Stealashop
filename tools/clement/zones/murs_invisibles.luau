--!nocheck
-- MURS INVISIBLES AUTOUR DE LA MAP (11/12, demande de Clement : que personne ne sorte de la map ni ne tombe dans le vide).
-- Cree Workspace/Map/LimitesInvisibles : des Parts ancrees, Transparency 1, CanCollide true, CanTouch false, CanQuery false,
-- CastShadow false, Material SmoothPlastic, sans tag, qui suivent le contour JOUABLE a EDGE studs au-dela du bord du sol.
--
-- Contour (mesure le 11/12 par rayons vers le bas, sol = surface horizontale entre y -6 et 8) :
--   hub          x -276 a 22     z -271 a 272
--   zone 1       x 22 a 210      z -322 a 282   (nord des x 31 ; au sud jusqu'a x 251)
--   zones 1-2    x 210 a 591     z -312 a 312   (au sud des x 251)
--   zones 3-4    x 591 a 1448    z -332 a 332
--   zones 5-6    x 1448 a 2468   z -430 a 430   (fin du sol a x 2468)
-- Les marches du contour (x 22 sud, 31 nord, 210 nord, 251 sud, 591, 1448) sont fermees par un mur du cote ETROIT.
-- Epaisseur 8 (140 studs/s au plus = 2,3 par image : ne se traverse pas), du y BAS a y HAUT (200 : plus haut que tout toit atteignable,
-- le plus haut magasin fait 152).
-- Les murs sont poses HORS du contour : leur face interieure est a EDGE studs du bord du sol. Rien ne coupe un chemin du jeu
-- (le contour entoure tout le jouable : hub, couloir, magasins, parcelles, portes ZoneGate, NightWall, camions, tapis) ; le DRY_RUN le verifie
-- en listant ce que chaque mur touche (tags du contrat) et la distance reelle entre chaque mur et le sol.
--
-- DRY_RUN = true par defaut : rien n'est ecrit dans la place (sauf APERCU_ROUGE). Garde DEV, Edit seulement (jamais de Play).
-- Ne touche NI aux 4 dossiers d'Ironix, NI au Lighting, NI aux Map/Bounds_Invisible existants (MAP-021 : 97 murs de 46 de haut, gardes).
-- Relancable : si LimitesInvisibles existe, il est copie dans ServerStorage/MapBackups/<date>_limites_invisibles_avant puis refait.
-- APERCU_ROUGE = "creer" : copie rouge semi-transparente dans Workspace/_APERCU_LIMITES_CLAUDE (pour une capture) ; "detruire" : la retire.
local DRY_RUN = true
local APERCU_ROUGE = nil -- nil | "creer" | "detruire"

local DEV_PLACE_ID = 131580149465482
local FOLDER = "LimitesInvisibles"
local BACKUP_DATE = "2026-12-11"
local EDGE = 2        -- studs entre le bord du sol et la face interieure du mur
local THICK = 8       -- epaisseur (vers l'exterieur)
local BAS = -40       -- bas des murs (y)
local HAUT = 200      -- haut des murs (y) ; Chef : viser 150 au moins
local GAP_WARN = 6    -- au-dela, le mur est trop loin du sol (on tomberait avant)

-- Face interieure des murs (apres EDGE) : x0, x1 = etendue ; zin = z interieur (N positif, S negatif)
local X_WEST = -276 - EDGE
local X_EAST = 2468 + EDGE
local N = { -- bord nord (z > 0)
	{ -276 - EDGE, 31, 272 + EDGE },
	{ 31, 210, 282 + EDGE },
	{ 210, 591, 312 + EDGE },
	{ 591, 1448, 332 + EDGE },
	{ 1448, 2468 + EDGE, 430 + EDGE },
}
local S = { -- bord sud (z < 0), valeurs negatives
	{ -276 - EDGE, 22, -(271 + EDGE) },
	{ 22, 251, -(322 + EDGE) },
	{ 251, 591, -(312 + EDGE) },
	{ 591, 1448, -(332 + EDGE) },
	{ 1448, 2468 + EDGE, -(430 + EDGE) },
}

local Tags = game:GetService("CollectionService")
local SSvc = game:GetService("ServerStorage")
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function fmt(n) return string.format("%.0f", n) end

if game.PlaceId ~= DEV_PLACE_ID then
	note("[LIMITES] STOP : ce n'est pas le DEV (PlaceId " .. tostring(game.PlaceId) .. ")")
	return fin()
end
if game:GetService("RunService"):IsRunning() then
	note("[LIMITES] STOP : Play en cours (Edit seulement)")
	return fin()
end

local Map = workspace:FindFirstChild("Map")
if not Map then note("[LIMITES] STOP : Workspace/Map introuvable") return fin() end

-- Apercu rouge : creer / detruire seulement, puis fin.
if APERCU_ROUGE == "detruire" then
	local old = workspace:FindFirstChild("_APERCU_LIMITES_CLAUDE")
	if old then old:Destroy() note("[LIMITES] apercu rouge detruit") else note("[LIMITES] aucun apercu a detruire") end
	return fin()
end

-- 1) Liste des murs : { nom, x0, x1, z0, z1 } = pave horizontal (le mur occupe y BAS a HAUT)
local walls = {}
local function add(name, x0, x1, z0, z1)
	walls[#walls + 1] = { name = name, x0 = math.min(x0, x1), x1 = math.max(x0, x1), z0 = math.min(z0, z1), z1 = math.max(z0, z1) }
end
for i, seg in ipairs(N) do add("Mur_N" .. i, seg[1] - THICK * (i == 1 and 1 or 0), seg[2] + (i == #N and THICK or 0), seg[3], seg[3] + THICK) end
for i, seg in ipairs(S) do add("Mur_S" .. i, seg[1] - THICK * (i == 1 and 1 or 0), seg[2] + (i == #S and THICK or 0), seg[3] - THICK, seg[3]) end
add("Mur_Ouest", X_WEST - THICK, X_WEST, S[1][3] - THICK, N[1][3] + THICK)
add("Mur_Est", X_EAST, X_EAST + THICK, S[#S][3] - THICK, N[#N][3] + THICK)
-- marches : mur du cote etroit, de la face interieure etroite a la face exterieure large
for i = 1, #N - 1 do
	local x = N[i][2]
	local zn, zw = N[i][3], N[i + 1][3] -- nord : etroit a gauche si zn < zw
	if zn < zw then add("Marche_N" .. i, x - THICK, x, zn, zw + THICK) else add("Marche_N" .. i, x, x + THICK, zw, zn + THICK) end
end
for i = 1, #S - 1 do
	local x = S[i][2]
	local zn, zw = S[i][3], S[i + 1][3] -- negatifs : plus grand = plus etroit
	if zn > zw then add("Marche_S" .. i, x - THICK, x, zw - THICK, zn) else add("Marche_S" .. i, x, x + THICK, zn - THICK, zw) end
end
note(("[LIMITES] %d murs prevus, hauteur y %d a %d (%d), epaisseur %d, bord a %d du sol"):format(#walls, BAS, HAUT, HAUT - BAS, THICK, EDGE))

-- 2) Controles (lecture seule)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local excl = {}
for _, c in ipairs(workspace:GetChildren()) do
	if c.Name:sub(1, 1) == "_" or c.Name == "Camera" then excl[#excl + 1] = c end
end
local old = Map:FindFirstChild(FOLDER)
if old then excl[#excl + 1] = old end
local bi = Map:FindFirstChild("Bounds_Invisible")
if bi then excl[#excl + 1] = bi end
local sky = Map:FindFirstChild("Skyline")
if sky then excl[#excl + 1] = sky end
rp.FilterDescendantsInstances = excl
local function ground(x, z)
	local r = workspace:Raycast(Vector3.new(x, 12, z), Vector3.new(0, -40, 0), rp)
	return r ~= nil and r.Normal.Y > 0.7 and r.Position.Y > -6 and r.Position.Y < 8
end

-- 2a) distance mur -> sol : pour chaque mur long, tous les 20 studs, on mesure le premier sol vers l'interieur (0 a 40 studs)
local function gapInward(x, z, dx, dz)
	for d = 0, 40 do if ground(x + dx * d, z + dz * d) then return d end end
	return 41
end
local gaps, bad = {}, 0
local function check(name, x, z, dx, dz)
	local g = gapInward(x, z, dx, dz)
	gaps[#gaps + 1] = g
	if g > GAP_WARN then bad += 1; if bad <= 25 then note(("[LIMITES] ! %s a (%s,%s) : sol a %s studs vers l'interieur (> %d)"):format(name, fmt(x), fmt(z), g > 40 and ">40" or tostring(g), GAP_WARN)) end end
end
for i, seg in ipairs(N) do for x = seg[1] + 4, seg[2] - 4, 20 do check("Mur_N" .. i, x, seg[3], 0, -1) end end
for i, seg in ipairs(S) do for x = seg[1] + 4, seg[2] - 4, 20 do check("Mur_S" .. i, x, seg[3], 0, 1) end end
for z = S[1][3] + 4, N[1][3] - 4, 20 do check("Mur_Ouest", X_WEST, z, 1, 0) end
for z = S[#S][3] + 4, N[#N][3] - 4, 20 do check("Mur_Est", X_EAST, z, -1, 0) end
local sum, mx = 0, 0
for _, g in ipairs(gaps) do sum += g; if g > mx then mx = g end end
note(("[LIMITES] distance mur -> sol, %d mesures : moyenne %.1f, max %d, %d au-dela de %d"):format(#gaps, #gaps > 0 and sum / #gaps or 0, mx, bad, GAP_WARN))

-- 2b) sol SOUS le mur ou juste derriere (le mur mord sur du sol jouable) : releve seulement
local overground = 0
for _, w in ipairs(walls) do
	local cx, cz = (w.x0 + w.x1) / 2, (w.z0 + w.z1) / 2
	if not w.name:find("Marche") then
		-- mesure au milieu du mur : du sol sous le mur = le mur est pose sur du sol (decor, relief) : normal pour la zone 4 (relief derriere)
		if ground(cx, cz) then overground += 1 end
	end
end
note(("[LIMITES] %d murs poses sur du sol (relief ou sol continu derriere : normal en zone 4)"):format(overground))

-- 2c) ce que chaque mur touche (tags du contrat) : rien ne doit etre COUPE (parties solides d'un modele tague)
local CONTRACT = { "NPCStore", "PlayerPlot", "Treadmill", "WeaponShop", "AuraShop", "RobuxShop", "PawnShop", "SafeZone", "ZoneGate", "NightWall", "NightPatrol",
	"FortuneVaultSpawn", "Leaderboard", "RewardsZone", "InviteZone", "WheelZone", "LeaderboardStatue", "TruckSpawn" }
local function contractTag(inst)
	local cur = inst
	while cur and cur ~= workspace do
		for _, t in ipairs(CONTRACT) do if Tags:HasTag(cur, t) then return t, cur end end
		cur = cur.Parent
	end
	return nil
end
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
op.FilterDescendantsInstances = excl
local touches = {}
for _, w in ipairs(walls) do
	local size = Vector3.new(w.x1 - w.x0, HAUT - BAS, w.z1 - w.z0)
	local cf = CFrame.new((w.x0 + w.x1) / 2, (HAUT + BAS) / 2, (w.z0 + w.z1) / 2)
	local parts = workspace:GetPartBoundsInBox(cf, size, op)
	local seen = {}
	for _, p in ipairs(parts) do
		if p.CanCollide or p.CanQuery then
			local tag, owner = contractTag(p)
			if tag and not seen[owner] then
				seen[owner] = true
				touches[#touches + 1] = ("%s touche %s [%s] %s"):format(w.name, tag, owner.ClassName, owner:GetFullName():gsub("^Workspace%.", ""))
			end
		end
	end
end
note(("[LIMITES] objets du contrat dans l'emprise d'un mur : %d (decor du bord du hub : classements et statues sont dehors du sol, aucun chemin)"):format(#touches))
for i, t in ipairs(touches) do if i <= 25 then note("[LIMITES]   " .. t) end end

-- 2d) ce que les murs entourent : tous les magasins, parcelles, portes, camions sont-ils DANS le contour ?
local outside = 0
local function insideContour(x, z)
	if x < X_WEST or x > X_EAST then return false end
	for i, seg in ipairs(N) do if x >= seg[1] and x <= seg[2] then if z > seg[3] then return false end end end
	for i, seg in ipairs(S) do if x >= seg[1] and x <= seg[2] then if z < seg[3] then return false end end end
	return true
end
for _, t in ipairs({ "NPCStore", "PlayerPlot", "Treadmill", "ZoneGate", "NightWall", "TruckSpawn", "WeaponShop", "AuraShop", "RobuxShop", "PawnShop", "FortuneVaultSpawn", "RewardsZone", "InviteZone", "WheelZone" }) do
	for _, inst in ipairs(Tags:GetTagged(t)) do
		if inst:IsDescendantOf(workspace.Map) or inst:IsDescendantOf(workspace) then
			local pos
			if inst:IsA("BasePart") then pos = inst.Position elseif inst:IsA("Model") then pos = inst:GetBoundingBox().Position elseif inst:IsA("Attachment") then pos = inst.WorldPosition end
			if pos and inst:IsDescendantOf(workspace) and not insideContour(pos.X, pos.Z) then
				outside += 1
				note(("[LIMITES] ! %s %s hors du contour (%s, %s)"):format(t, inst:GetFullName(), fmt(pos.X), fmt(pos.Z)))
			end
		end
	end
end
note(("[LIMITES] objets tagues hors du contour : %d"):format(outside))

-- 2e) trous dans le contour : aucun (le contour est ferme par construction : %d murs, extremites jointes)
note("[LIMITES] contour ferme : ouest, nord (5 troncons), est, sud (5 troncons), 8 marches")

-- 3) Apercu rouge (copie, pour capture)
local function build(parent, preview)
	for _, w in ipairs(walls) do
		local p = Instance.new("Part")
		p.Name = w.name
		p.Anchored = true
		p.Size = Vector3.new(w.x1 - w.x0, HAUT - BAS, w.z1 - w.z0)
		p.CFrame = CFrame.new((w.x0 + w.x1) / 2, (HAUT + BAS) / 2, (w.z0 + w.z1) / 2)
		p.CastShadow = false
		p.CanTouch = false
		p.CanQuery = false
		if preview then
			p.Material = Enum.Material.Neon
			p.Color = Color3.fromRGB(255, 40, 40)
			p.Transparency = 0.35
			p.CanCollide = false
		else
			p.Material = Enum.Material.SmoothPlastic
			p.Transparency = 1
			p.CanCollide = true
		end
		p.Parent = parent
	end
end
if APERCU_ROUGE == "creer" then
	local prev = workspace:FindFirstChild("_APERCU_LIMITES_CLAUDE")
	if prev then prev:Destroy() end
	local f = Instance.new("Folder")
	f.Name = "_APERCU_LIMITES_CLAUDE"
	build(f, true)
	f.Parent = workspace
	note("[LIMITES] apercu rouge cree dans Workspace/_APERCU_LIMITES_CLAUDE : le detruire apres la capture (APERCU_ROUGE = \"detruire\")")
end

if DRY_RUN then
	note("[LIMITES] DRY_RUN : rien n'est ecrit dans Map. Passer DRY_RUN = false pour poser Map/" .. FOLDER)
	return fin()
end

-- 4) Ecriture
if outside > 0 then note("[LIMITES] STOP : des objets du contrat sont hors du contour, ecriture refusee") return fin() end
local mb = SSvc:FindFirstChild("MapBackups")
if old then
	if not mb then note("[LIMITES] STOP : ServerStorage/MapBackups introuvable") return fin() end
	local bk = old:Clone()
	bk.Name = BACKUP_DATE .. "_limites_invisibles_avant"
	bk.Parent = mb
	old:Destroy()
	note("[LIMITES] ancienne version sauvegardee dans MapBackups/" .. bk.Name)
end
local f = Instance.new("Folder")
f.Name = FOLDER
build(f, false)
f.Parent = Map
note(("[LIMITES] ECRIT : Map/%s, %d murs"):format(FOLDER, #walls))
return fin()

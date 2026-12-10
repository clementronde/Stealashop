
-- ---------------------------------------------------------------- MAP-019 (09/12) : aides pour le lot ENV_Z4_Decor2 (maillages Blender de decor_2)
-- FBX : StealAShop-Art/Env/Zone4_Prehistoire/ENV_Z4_Decor2.fbx, publie par publier_zone4_decor2.ps1 puis charge par charger_zone4_decor2.luau (Workspace/ENV_Z4_Import_Decor2).
-- Racines : ENV_Z4_Canyon_Mur_A/B, ENV_Z4_Canyon_Angle_G/D, ENV_Z4_Volcan_Massif, ENV_Z4_Squelette_Gros, ENV_Z4_Nid_Panier, ENV_Z4_Cycas_A/B/C.
-- Blender suffixe les pieces homonymes (Roche.001...) : tout est lu par nom SANS le suffixe numerique. Les modules de canyon portent deux petits reperes
-- caches dans la roche (Repere_Avant, Repere_Arriere) : leur difference donne le sens du devant ; le script les retire apres usage.
-- Ces fonctions ne sont ajoutees qu'aux scripts 03 et 04 (build.py) : mesh.lua reste identique, donc les scripts des magasins aussi.
local function baseName(n) return (n:gsub("%.%d+$", "")) end
local function partBase(m, base)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and baseName(d.Name) == base then return d end
	end
	return nil
end
local function centerBase(m, base)
	local p = partBase(m, base)
	if not p then return nil end
	local b = bounds(p)
	return Vector3.new((b[1] + b[2]) / 2, (b[3] + b[4]) / 2, (b[5] + b[6]) / 2)
end
local function dirBase(m, markBase, refBase)
	local a, b = centerBase(m, markBase), centerBase(m, refBase)
	if not (a and b) then return nil end
	local v = Vector3.new(a.X - b.X, 0, a.Z - b.Z)
	if v.Magnitude < 1e-3 then return nil end
	return v.Unit
end
local function rotXZ(v, yaw)         -- meme convention que CFrame.Angles(0, yaw, 0)
	local c, s = math.cos(yaw), math.sin(yaw)
	return Vector3.new(v.X * c + v.Z * s, 0, -v.X * s + v.Z * c)
end
-- sens d'un module : devant (unitaire, XZ) et direction du bras principal pour une piece d'angle (perpendiculaire au devant ; nulle pour un mur droit)
local function wallDirs(m)
	local f = dirBase(m, "Repere_Avant", "Repere_Arriere")
	local ca, cb, cr = centerBase(m, "Repere_Avant"), centerBase(m, "Repere_Arriere"), centerBase(m, "Roche")
	if not (f and ca and cb and cr) then return nil, nil end
	local mid = (ca + cb) / 2
	local arm = Vector3.new(mid.X - cr.X, 0, mid.Z - cr.Z)
	arm = arm - f * arm:Dot(f)
	return f, arm
end
-- direction du bras de l'angle `tpl` une fois son devant tourne vers `front` (sans rien poser)
local function armAfter(tpl, front)
	local f, arm = wallDirs(tpl)
	if not f then return nil end
	return rotXZ(arm, angleOf(front) - angleOf(f))
end
-- pose un module de canyon : devant tourne vers o.front (Vector3 XZ), echelle o.k (ou o.len = longueur voulue le long du mur), face avant du pied sur z = o.zfront,
-- bord ouest sur x = o.x0 ou bord est sur x = o.x1. Le sol de Blender (z = 0) est a y = -drop ; le pied enterre de 4 (Blender) descend dessous.
local function placeWall(tpl, parent, name, o)
	local m = tpl:Clone()
	m.Name = name
	local f0 = wallDirs(m)
	if not f0 then m:Destroy(); return nil end
	local mn0, mx0 = aabbOf(meshParts(m))
	local ext = (math.abs(f0.X) > 0.5) and (mx0.Z - mn0.Z) or (mx0.X - mn0.X)
	local k = o.k or (o.len / ext)
	m:ScaleTo(k * m:GetScale())
	local f = wallDirs(m)
	local yaw = angleOf(o.front) - angleOf(f)
	m:PivotTo(CFrame.Angles(0, yaw, 0) * m:GetPivot())
	local mn, mx = aabbOf(meshParts(m))
	local A = centerBase(m, "Repere_Avant")
	local dx, dz
	if math.abs(o.front.X) > 0.5 then
		-- 10/12 : mur dont le devant regarde +-x (fond de l'horizon, bout de la rue) : o.xfront = x de la face avant du pied, o.z0 = bord de z le plus petit
		local frontFace = A.X + o.front.X * 13 * k
		dx = o.xfront - frontFace
		dz = o.z0 and (o.z0 - mn.Z) or 0
	else
		local frontFace = A.Z + o.front.Z * 13 * k           -- le repere est a 13 (Blender) derriere la face avant du pied
		dx = o.x0 and (o.x0 - mn.X) or (o.x1 and (o.x1 - mx.X) or 0)
		dz = o.zfront - frontFace
	end
	local dy = (-(o.drop or 0.5)) - (mn.Y + 4 * k)
	m:PivotTo(m:GetPivot() + Vector3.new(dx, dy, dz))
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and baseName(d.Name):match("^Repere_") then d:Destroy() end
	end
	style(m, o.colors)
	m.Parent = parent
	return m, k
end

-- 10/12 (suites) : etire un modele NON uniformement autour de son pivot, dans son propre repere (sx le long de x, sy en hauteur, sz le long de z), en agissant sur la taille
-- de chaque MeshPart et sur sa position relative. Sert au volcan de toile de fond (plus haut que large). Renvoie le clone (sans parent), ou nil et le nom de la piece
-- dont la rotation n'est pas alignee sur le pivot (etirement impossible : le script s'arrete alors, rien n'est ecrit).
local function stretchModel(src, sx, sy, sz)
	local m = src:Clone()
	local piv = m:GetPivot()
	local S = Vector3.new(sx, sy, sz)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			local rel = piv:ToObjectSpace(p.CFrame)
			local rot = rel - rel.Position
			if math.abs(rot.RightVector.X) < 0.999 or math.abs(rot.UpVector.Y) < 0.999 then
				m:Destroy()
				return nil, p.Name
			end
			p.Size = p.Size * S
			p.CFrame = piv * (CFrame.new(rel.Position * S) * rot)
		end
	end
	return m
end

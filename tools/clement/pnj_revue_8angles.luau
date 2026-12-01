-- Steal a Shop, chef 3D (01/12) : banc de revue des PNJ de zone sous 8 angles, dans le LAB, en Edit, SANS Play.
-- Pour chaque PNJ de Workspace/_PROTO_PNJ (passant du marché avec son caddie, passant pirate, vigile pirate), six copies
-- ancrées tournées (face, dos, profil gauche, profil droit, 3/4 avant gauche, 3/4 avant droit) sur un sol et un fond neutres ;
-- la vue de dessus et la contre-plongée se font avec la caméra sur les mêmes copies. Plus le vigile à ×1,5 (échelle du jeu).
-- Tout va dans _PROTO_PNJ/Revue, refait à chaque lancement ; les modèles d'origine ne sont pas touchés.
-- Rangées : marché x 600, pirate x 700, vigile x 800, vigile ×1,5 x 900 ; z 700 ; sol à y 600,5.
local F = workspace:FindFirstChild("_PROTO_PNJ")
assert(F, "_PROTO_PNJ manquant : lancer d'abord pnj_zones_lab_build.luau")
local old = F:FindFirstChild("Revue")
if old then old:Destroy() end
local R = Instance.new("Folder")
R.Name = "Revue"
R.Parent = F
local Y, Z = 600.5, 700
local YAWS = { { "Face", 0 }, { "Dos", 180 }, { "ProfilG", -90 }, { "ProfilD", 90 }, { "TroisQuartsG", -45 }, { "TroisQuartsD", 45 } }
local STEP = 7

local function part(name: string, size: Vector3, pos: Vector3, color: string)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = pos
	p.Anchored = true
	p.CastShadow = false
	p.Color = Color3.fromHex(color)
	p.Material = Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Parent = R
end

local function anchorAll(m: Instance)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored = true end
	end
end

-- un sujet : le PNJ, plus le caddie pour le passant du marché, groupés dans un Model
local function subject(name: string, scale: number?): Model
	local src = F:FindFirstChild(name) :: Model
	assert(src, name .. " manquant")
	local g = Instance.new("Model")
	g.Name = name
	local rig = src:Clone()
	anchorAll(rig)
	rig.Parent = g
	if name == "PROTO_Passant_Marche" then
		local srcCart = F:FindFirstChild("ENV_Z1_Caddie")
		assert(srcCart, "ENV_Z1_Caddie manquant")
		local cart = srcCart:Clone()
		anchorAll(cart)
		local w = cart:FindFirstChild("PreviewWeldToHRP", true)
		if w then w:Destroy() end
		cart.Parent = g
	end
	g.WorldPivot = rig:GetPivot()
	g.Parent = R
	if scale then
		g:ScaleTo(scale)
	end
	return g
end

local out = {}
local rows = { { "PROTO_Passant_Marche", 600 }, { "PROTO_Passant_Pirate", 700 }, { "PROTO_Guard_Pirate", 800 }, { "PROTO_Guard_Pirate", 900, 1.5 } }
for _, row in rows do
	local name, x0, sc = row[1], row[2], row[3]
	-- le caddie dépasse de 4,6 studs devant le passant : plus d'écart, sinon les copies de 3/4 se rentrent dedans
	local step = (if name == "PROTO_Passant_Marche" then 10 else STEP) * (sc or 1)
	part("Sol", Vector3.new(6 * step + 10, 1, 24), Vector3.new(x0 + 2.5 * step, Y - 0.5, Z), "#F4F1F6")
	part("Fond", Vector3.new(6 * step + 10, 30, 0.4), Vector3.new(x0 + 2.5 * step, Y + 14, Z - 12), "#D9DCE6")
	for i, yaw in YAWS do
		local g = subject(name, sc)
		g.Name = ("%s%s_%s"):format(name, if sc then "_x1_5" else "", yaw[1])
		local pv = g:GetPivot()
		local rot = pv - pv.Position
		g:PivotTo(CFrame.new(x0 + (i - 1) * step, pv.Y, Z) * CFrame.Angles(0, math.rad(yaw[2]), 0) * rot)
		-- au sol par le pied droit (le gauche du vigile est un pilon)
		local rig = g:FindFirstChildWhichIsA("Model")
		assert(rig, g.Name .. " : rig manquant")
		local f = rig:FindFirstChild("RightFoot") :: BasePart
		assert(f, g.Name .. " : RightFoot manquant")
		-- fwjelaa-ignore: findfirstchild-chain (f vérifié par assert juste au-dessus)
		-- lihfolk-ignore: findfirstchild-chain (f vérifié par assert juste au-dessus)
		g:PivotTo(g:GetPivot() + Vector3.new(0, Y - (f.Position.Y - f.Size.Y / 2), 0))
	end
	table.insert(out, ("%s%s : 6 copies à x %d"):format(name, if sc then " ×1,5" else "", x0))
end
return table.concat(out, "\n")

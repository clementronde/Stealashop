-- Steal a Shop, chef 3D (01/12) : rangement dans le DEV des 14 armes x3 en Meshy publiées au nom du groupe par Clément
-- (Tools/Meshy_X3_Publier/ids_armes_x3.csv), en Edit, SANS Play. Données : StealAShop-Art/Tools/_scripts/gen_dev_ranger_meshy_x3.py.
-- Pour chaque arme : ReplicatedStorage/Assets/Tools/TOOL_<Nom>, un Tool au contrat Models.Tool, fait comme les outils actuels :
--   Handle (MeshPart, le point de prise), les autres pièces soudées par un WeldConstraint « WeldToHandle », HitPoint, Grip de la
--   famille de coups ; tronçonneuse : LeftHandle et l'Attachment LeftGrip (main gauche des coups Grinder) ; pièces ancrées,
--   CanCollide coupé, comme les outils actuels (le code les désancre). Et un Decal ICON_TOOL_<Id> dans Assets/Icons.
-- Piège de l'importeur glTF de Roblox : il lit le GLB tourné de 180° autour de Y (x et z changent de signe ; constaté sur
-- l'ancre). On remet chaque pièce dans notre repère (Ry(180°) autour de l'origine) et on compense dans la Grip :
-- Grip = Ry(180°) * Grip de la famille. En main, l'arme est alors exactement comme dans le LAB, où les coups ont été contrôlés.
-- Rejouable : une arme ou une icône déjà rangée est remplacée.
local DATA = {
	{ name = "TOOL_Ventouse", id = "Plunger", family = "Light", model = 128796652414001, icon = 75129831662305, hit = {-0.0000, 2.2514, -0.4520},
		parts = { { "Handle", {0.3367, 1.0320, 0.3332}, true }, { "Head", {1.2907, 1.5480, 1.2903}, true } } },
	{ name = "TOOL_PoeleAFrire", id = "FryingPan", family = "Light", model = 73478448152143, icon = 105651269866092, hit = {-0.0000, 2.1621, -0.2504},
		parts = { { "Handle", {0.3261, 0.9652, 0.3303}, true }, { "Head", {1.5498, 1.5748, 0.5074}, true } } },
	{ name = "TOOL_Machette", id = "Machete", family = "Light", model = 128934676853848, icon = 109845128632172, hit = {-0.0000, 1.9505, -0.3034},
		parts = { { "Handle", {0.2320, 0.7000, 0.3464}, true }, { "Head", {0.1955, 2.1000, 0.6067}, true } } },
	{ name = "TOOL_MassueTiki", id = "TikiClub", family = "Crowbar", model = 75100309152830, icon = 121811201303040, hit = {-0.0000, 1.9226, -0.6019},
		parts = { { "Handle", {0.5728, 0.7605, 0.5699}, true }, { "Head", {1.0623, 2.4895, 1.2039}, true } } },
	{ name = "TOOL_HacheDePierre", id = "StoneAxe", family = "Crowbar", model = 72525692373548, icon = 124893533681887, hit = {-0.0000, 2.2520, -0.7670},
		parts = { { "Handle", {0.4093, 0.7588, 0.5492}, true }, { "Head", {0.5581, 2.0419, 1.5339}, true } } },
	{ name = "TOOL_Pelle", id = "Shovel", family = "Crowbar", model = 107235654917256, icon = 115321717165207, hit = {-0.0000, 2.2593, -0.4224},
		parts = { { "Handle", {0.3181, 0.7599, 0.3258}, true }, { "Head", {0.3193, 2.7102, 0.8447}, true } } },
	{ name = "TOOL_MassueCactus", id = "CactusClub", family = "Crowbar", model = 96272704078681, icon = 121645342417718, hit = {-0.0000, 2.1225, -0.7266},
		parts = { { "Handle", {0.4620, 0.7613, 0.4796}, true }, { "Head", {1.1407, 2.3587, 1.4531}, true } } },
	{ name = "TOOL_Pioche", id = "Pickaxe", family = "Heavy", model = 109650196578521, icon = 124576940007111, hit = {-0.0000, 2.4404, -1.2811},
		parts = { { "Handle", {0.3612, 1.1060, 0.3737}, true }, { "Head", {0.5436, 2.0540, 2.6770}, true } } },
	{ name = "TOOL_Rame", id = "ShipOar", family = "Heavy", model = 122574104686658, icon = 76596324293184, hit = {-0.0000, 3.4331, -0.3616},
		parts = { { "Handle", {0.4168, 1.0892, 0.4278}, true }, { "Head", {0.1407, 2.8008, 0.7233}, true } } },
	{ name = "TOOL_Ancre", id = "Anchor", family = "Heavy", model = 129960339408938, icon = 76013669437045, hit = {-0.0000, 3.1457, -0.9131},
		parts = { { "Handle", {0.5198, 1.0332, 0.5206}, true }, { "Head", {0.5249, 2.6568, 1.8263}, true } } },
	{ name = "TOOL_Piolet", id = "IcePick", family = "Crowbar", model = 88760983820526, icon = 140053450175239, hit = {-0.0000, 1.4203, -0.8469},
		parts = { { "Handle", {0.3485, 0.7603, 0.6975}, true }, { "Head", {0.2919, 1.8002, 1.7000}, true } } },
	{ name = "TOOL_HacheObsidienne", id = "ObsidianAxe", family = "Heavy", model = 83137231028897, icon = 124913629555545, hit = {-0.0000, 2.9546, -0.9460},
		parts = { { "Handle", {0.3109, 0.9750, 0.3099}, true }, { "Head", {0.2617, 2.9250, 1.8921}, true } } },
	{ name = "TOOL_Tronconneuse", id = "Chainsaw", family = "Grinder", model = 97465291570676, icon = 88493154262222, hit = {-0.0000, 2.5213, -0.2659}, leftgrip = {-0.8378, 0.9550, 0.0200},
		parts = { { "Handle", {0.3248, 0.5100, 0.7754}, true }, { "Body", {0.8386, 1.1752, 1.2181}, true }, { "Bar", {0.5692, 1.7973, 0.8854}, true }, { "LeftHandle", {0.5445, 0.1300, 0.6500}, false } } },
	{ name = "TOOL_MarteauDeLave", id = "MagmaHammer", family = "Heavy", model = 79288756753123, icon = 93887185996587, hit = {-0.0000, 3.1930, -0.7066},
		parts = { { "Handle", {0.3394, 0.9864, 0.3297}, true }, { "Head", {1.4198, 3.1236, 1.4132}, true } } },
}

local IS = game:GetService("InsertService")
local RS = game:GetService("ReplicatedStorage")
local GRIP = {
	Heavy = CFrame.new(0, 0, 0, 1, 0, 0, 0, 0.642787635, -0.766044438, 0, 0.766044438, 0.642787635), -- marteau
	Light = CFrame.new(0, 0, 0, 1, 0, 0, 0, 0.642787635, -0.766044438, 0, 0.766044438, 0.642787635),
	Grinder = CFrame.new(0, 0, 0, 1, 0, 0, 0, 0.642787635, -0.766044438, 0, 0.766044438, 0.642787635), -- disqueuse
	Crowbar = CFrame.new(0, 0, 0, 1, 0, 0, 0, -4.37113883e-08, -1, 0, 1, -4.37113883e-08), -- pied-de-biche
}
local FLIP = CFrame.Angles(0, math.pi, 0)
local Assets = RS:FindFirstChild("Assets")
if not Assets then return "pas de ReplicatedStorage/Assets" end
local Tools = Assets:FindFirstChild("Tools")
local Icons = Assets:FindFirstChild("Icons")
if not (Tools and Icons) then return "pas d'Assets/Tools ou d'Assets/Icons" end

local out = {}
for k, t in DATA do
	local ok, model = pcall(function() return IS:LoadAsset(t.model) end)
	if not ok or not model then
		table.insert(out, t.name .. " : modèle " .. t.model .. " introuvable (" .. tostring(model) .. ")")
		continue
	end
	-- pièces du modèle importé, reconnues à leur taille (l'importeur les nomme geometry_0.00x)
	local meshes = {}
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") then table.insert(meshes, d) end
	end
	local base = CFrame.new(-110 + (k - 1) * 3, 0, 180)
	local tool = Instance.new("Tool")
	tool.Name = t.name
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool.Grip = FLIP * GRIP[t.family]
	local made, missing = {}, {}
	for _, p in t.parts do
		local want = Vector3.new(p[2][1], p[2][2], p[2][3])
		local best, bd = nil, math.huge
		for _, m in meshes do
			local d = (m.Size - want).Magnitude
			if d < bd then best, bd = m, d end
		end
		if best and bd < 0.02 then
			local c = best:Clone()
			for _, s in c:GetChildren() do s:Destroy() end
			c.Name = p[1]
			c.CFrame = base * FLIP * best.CFrame
			c.Anchored = true
			c.CanCollide = false
			c.CanTouch = true
			c.CanQuery = true
			c.Massless = true
			c.Material = Enum.Material.SmoothPlastic
			c.CollisionFidelity = Enum.CollisionFidelity.Box
			if not p[3] then
				c.TextureID = ""
				c.Color = Color3.fromHex("#1B1B24")
			end
			c.Parent = tool
			made[p[1]] = c
		else
			table.insert(missing, p[1])
		end
	end
	model:Destroy()
	local handle = made.Handle
	if not handle or #missing > 0 then
		tool:Destroy()
		table.insert(out, t.name .. " : pièces non reconnues " .. table.concat(missing, ", "))
		continue
	end
	for name, c in made do
		if c ~= handle then
			local w = Instance.new("WeldConstraint")
			w.Name = "WeldToHandle"
			w.Part0 = handle
			w.Part1 = c
			w.Parent = c
		end
	end
	local hp = Instance.new("Attachment")
	hp.Name = "HitPoint"
	hp.Parent = handle
	hp.WorldPosition = (base * CFrame.new(t.hit[1], t.hit[2], t.hit[3])).Position
	if t.leftgrip then
		local lg = Instance.new("Attachment")
		lg.Name = "LeftGrip"
		lg.Parent = handle
		lg.WorldPosition = (base * CFrame.new(t.leftgrip[1], t.leftgrip[2], t.leftgrip[3])).Position
	end
	local old = Tools:FindFirstChild(t.name)
	if old then old:Destroy() end
	tool.Parent = Tools
	-- icône : le Decal publié porte l'image ; on range un Decal ICON_TOOL_<Id> comme les icônes actuelles
	local okI, pack = pcall(function() return IS:LoadAsset(t.icon) end)
	local decal = okI and pack and pack:FindFirstChildWhichIsA("Decal", true)
	if decal then
		local oldI = Icons:FindFirstChild("ICON_TOOL_" .. t.id)
		if oldI then oldI:Destroy() end
		local ic = Instance.new("Decal")
		ic.Name = "ICON_TOOL_" .. t.id
		ic.Texture = decal.Texture
		ic.Parent = Icons
		table.insert(out, ("%s : %d pièces, icône %s"):format(t.name, #t.parts, decal.Texture))
	else
		table.insert(out, ("%s : %d pièces, ICÔNE %s INTROUVABLE"):format(t.name, #t.parts, tostring(t.icon)))
	end
	if pack then pack:Destroy() end
end
return table.concat(out, "\n")

-- Steal a Shop, chef 3D (01/12) : les 14 armes x3 en Meshy (choix de Clément), en prototype dans le LAB, en Edit, SANS Play.
-- Rien dans Assets avant le oui de Clément sur la planche ; ensuite, publication au nom du groupe (maillages et textures).
-- Chaîne : concept nano-banana -> image-to-3d meshy-t2 + texture meshy-n1 2K -> StealAShop-Art/Tools/_scripts/meshy_arme_prep.py
-- (orientation, échelle, origine en bas, Handle = la prise, Head = le reste ; tronçonneuse : meshy_tronconneuse_fix.py).
-- Données : _scripts/gen_lab_meshy_x3.py. Aperçu local : rbxasset://textures/StealAShopStuds/tx3m*_<Nom>_<Pièce>.mesh et
-- tx3m_<Nom>_tex.png (sur ce PC seulement).
-- Construit Workspace/_PROTO_ARMES_X3/Meshy (14 Tool au contrat Models.Tool : Handle, pièces soudées, HitPoint, Grip ; LeftGrip pour
-- la tronçonneuse) et le banc Comparaison_Meshy (z = 563) : marteau, masse, pied-de-biche, disqueuse actuels, puis les 14.
local DATA = {
	{ name = "TOOL_Ventouse", label = "Plunger", zone = 1, family = "Light", tex = "tx3m_Ventouse_tex.png", hit = {-0.0000, 2.2514, -0.4520}, parts = {
		{ "Handle", "tx3m1_Ventouse_Handle.mesh", {0.0027, 0.5160, 0.0006}, {0.3367, 1.0320, 0.3332}, true, "#FFFFFF" },
		{ "Head", "tx3m1_Ventouse_Head.mesh", {-0.0000, 1.8060, 0.0000}, {1.2907, 1.5480, 1.2903}, true, "#FFFFFF" },
	} }, -- 1437 triangles
	{ name = "TOOL_PoeleAFrire", label = "Frying Pan", zone = 1, family = "Light", tex = "tx3m_PoeleAFrire_tex.png", hit = {-0.0000, 2.1621, -0.2504}, parts = {
		{ "Handle", "tx3m1_PoeleAFrire_Handle.mesh", {-0.0017, 0.4826, 0.0790}, {0.3261, 0.9652, 0.3303}, true, "#FFFFFF" },
		{ "Head", "tx3m1_PoeleAFrire_Head.mesh", {0.0000, 1.7526, 0.0000}, {1.5498, 1.5748, 0.5074}, true, "#FFFFFF" },
	} }, -- 1438 triangles
	{ name = "TOOL_Machette", label = "Machete", zone = 2, family = "Light", tex = "tx3m_Machette_tex.png", hit = {-0.0000, 1.9505, -0.3034}, parts = {
		{ "Handle", "tx3m2_Machette_Handle.mesh", {0.0000, 0.3500, 0.0296}, {0.2320, 0.7000, 0.3464}, true, "#FFFFFF" },
		{ "Head", "tx3m2_Machette_Head.mesh", {0.0001, 1.7500, 0.0000}, {0.1955, 2.1000, 0.6067}, true, "#FFFFFF" },
	} }, -- 1441 triangles
	{ name = "TOOL_MassueTiki", label = "Tiki Club", zone = 2, family = "Crowbar", tex = "tx3m_MassueTiki_tex.png", hit = {-0.0000, 1.9226, -0.6019}, parts = {
		{ "Handle", "tx3m1_MassueTiki_Handle.mesh", {-0.0079, 0.3803, -0.0142}, {0.5728, 0.7605, 0.5699}, true, "#FFFFFF" },
		{ "Head", "tx3m1_MassueTiki_Head.mesh", {-0.0000, 2.0052, -0.0000}, {1.0623, 2.4895, 1.2039}, true, "#FFFFFF" },
	} }, -- 1438 triangles
	{ name = "TOOL_HacheDePierre", label = "Stone Axe", zone = 2, family = "Crowbar", tex = "tx3m_HacheDePierre_tex.png", hit = {-0.0000, 2.2520, -0.7670}, parts = {
		{ "Handle", "tx3m1_HacheDePierre_Handle.mesh", {-0.0008, 0.3794, 0.1099}, {0.4093, 0.7588, 0.5492}, true, "#FFFFFF" },
		{ "Head", "tx3m1_HacheDePierre_Head.mesh", {0.0000, 1.7790, 0.0000}, {0.5581, 2.0419, 1.5339}, true, "#FFFFFF" },
	} }, -- 1439 triangles
	{ name = "TOOL_Pelle", label = "Shovel", zone = 3, family = "Crowbar", tex = "tx3m_Pelle_tex.png", hit = {-0.0000, 2.2593, -0.4224}, parts = {
		{ "Handle", "tx3m1_Pelle_Handle.mesh", {0.0010, 0.3800, -0.0030}, {0.3181, 0.7599, 0.3258}, true, "#FFFFFF" },
		{ "Head", "tx3m1_Pelle_Head.mesh", {-0.0004, 2.1149, 0.0000}, {0.3193, 2.7102, 0.8447}, true, "#FFFFFF" },
	} }, -- 1439 triangles
	{ name = "TOOL_MassueCactus", label = "Cactus Club", zone = 3, family = "Crowbar", tex = "tx3m_MassueCactus_tex.png", hit = {-0.0000, 2.1225, -0.7266}, parts = {
		{ "Handle", "tx3m1_MassueCactus_Handle.mesh", {-0.0058, 0.3806, 0.1465}, {0.4620, 0.7613, 0.4796}, true, "#FFFFFF" },
		{ "Head", "tx3m1_MassueCactus_Head.mesh", {0.0000, 1.9406, 0.0000}, {1.1407, 2.3587, 1.4531}, true, "#FFFFFF" },
	} }, -- 1423 triangles
	{ name = "TOOL_Pioche", label = "Pickaxe", zone = 3, family = "Heavy", tex = "tx3m_Pioche_tex.png", hit = {-0.0000, 2.4404, -1.2811}, parts = {
		{ "Handle", "tx3m3_Pioche_Handle.mesh", {0.0011, 0.5530, 0.0522}, {0.3612, 1.1060, 0.3737}, true, "#FFFFFF" },
		{ "Head", "tx3m3_Pioche_Head.mesh", {-0.0000, 2.1330, 0.0574}, {0.5436, 2.0540, 2.6770}, true, "#FFFFFF" },
	} }, -- 1405 triangles
	{ name = "TOOL_Rame", label = "Ship Oar", zone = 4, family = "Heavy", tex = "tx3m_Rame_tex.png", hit = {-0.0000, 3.4331, -0.3616}, parts = {
		{ "Handle", "tx3m1_Rame_Handle.mesh", {0.0000, 0.5446, -0.0101}, {0.4168, 1.0892, 0.4278}, true, "#FFFFFF" },
		{ "Head", "tx3m1_Rame_Head.mesh", {-0.0010, 2.4896, 0.0000}, {0.1407, 2.8008, 0.7233}, true, "#FFFFFF" },
	} }, -- 1437 triangles
	{ name = "TOOL_Ancre", label = "Anchor", zone = 4, family = "Heavy", tex = "tx3m_Ancre_tex.png", hit = {-0.0000, 3.1457, -0.9131}, parts = {
		{ "Handle", "tx3m1_Ancre_Handle.mesh", {-0.0011, 0.5166, -0.0083}, {0.5198, 1.0332, 0.5206}, true, "#FFFFFF" },
		{ "Head", "tx3m1_Ancre_Head.mesh", {0.0000, 2.3616, -0.0000}, {0.5249, 2.6568, 1.8263}, true, "#FFFFFF" },
	} }, -- 1417 triangles
	{ name = "TOOL_Piolet", label = "Ice Pick", zone = 5, family = "Crowbar", tex = "tx3m_Piolet_tex.png", hit = {-0.0000, 1.4203, -0.8469}, parts = {
		{ "Handle", "tx3m1_Piolet_Handle.mesh", {0.0000, 0.3802, 0.1049}, {0.3485, 0.7603, 0.6975}, true, "#FFFFFF" },
		{ "Head", "tx3m1_Piolet_Head.mesh", {-0.0012, 1.6604, -0.0002}, {0.2919, 1.8002, 1.7000}, true, "#FFFFFF" },
	} }, -- 1440 triangles
	{ name = "TOOL_HacheObsidienne", label = "Obsidian Axe", zone = 6, family = "Heavy", tex = "tx3m_HacheObsidienne_tex.png", hit = {-0.0000, 2.9546, -0.9460}, parts = {
		{ "Handle", "tx3m3_HacheObsidienne_Handle.mesh", {0.0000, 0.4875, -0.0019}, {0.3109, 0.9750, 0.3099}, true, "#FFFFFF" },
		{ "Head", "tx3m3_HacheObsidienne_Head.mesh", {-0.0006, 2.4375, -0.0000}, {0.2617, 2.9250, 1.8921}, true, "#FFFFFF" },
	} }, -- 1439 triangles
	{ name = "TOOL_Tronconneuse", label = "Chainsaw", zone = 6, family = "Grinder", tex = "tx3m_Tronconneuse_tex.png", hit = {-0.0000, 2.5213, -0.2659}, leftgrip = {-0.8378, 0.9550, 0.0200}, parts = {
		{ "Handle", "tx3m4_Tronconneuse_Handle.mesh", {-0.1227, 0.2550, 0.0110}, {0.3248, 0.5100, 0.7754}, true, "#FFFFFF" },
		{ "Body", "tx3m4_Tronconneuse_Body.mesh", {0.0274, 1.0976, -0.0529}, {0.8386, 1.1752, 1.2181}, true, "#FFFFFF" },
		{ "Bar", "tx3m4_Tronconneuse_Bar.mesh", {-0.1024, 2.5013, 0.0281}, {0.5692, 1.7973, 0.8854}, true, "#FFFFFF" },
		{ "LeftHandle", "tx3m4_Tronconneuse_LeftHandle.mesh", {-0.6300, 0.9550, 0.0200}, {0.5445, 0.1300, 0.6500}, false, "#1B1B24" },
	} }, -- 1158 triangles
	{ name = "TOOL_MarteauDeLave", label = "Magma Hammer", zone = 6, family = "Heavy", tex = "tx3m_MarteauDeLave_tex.png", hit = {-0.0000, 3.1930, -0.7066}, parts = {
		{ "Handle", "tx3m3_MarteauDeLave_Handle.mesh", {0.0064, 0.4932, 0.0022}, {0.3394, 0.9864, 0.3297}, true, "#FFFFFF" },
		{ "Head", "tx3m3_MarteauDeLave_Head.mesh", {0.0000, 2.5482, 0.0000}, {1.4198, 3.1236, 1.4132}, true, "#FFFFFF" },
	} }, -- 1437 triangles
}

local AS = game:GetService("AssetService")
local RS = game:GetService("ReplicatedStorage")
local MESH = "rbxasset://textures/StealAShopStuds/"
local GRIP_HEAVY = CFrame.new(0, 0, 0, 1, 0, 0, 0, 0.642787635, -0.766044438, 0, 0.766044438, 0.642787635)
local GRIP_CROWBAR = CFrame.new(0, 0, 0, 1, 0, 0, 0, -4.37113883e-08, -1, 0, 1, -4.37113883e-08) -- pied-de-biche
local Y = 600.5
local ROOT = workspace:FindFirstChild("_PROTO_ARMES_X3")
if not ROOT then return "pas de _PROTO_ARMES_X3 : lancer d'abord armes_x3_lab_build.luau" end
for _, n in { "Meshy", "Comparaison_Meshy" } do
	local o = ROOT:FindFirstChild(n)
	if o then o:Destroy() end
end
local F = Instance.new("Folder")
F.Name = "Meshy"
F.Parent = ROOT
local CMP = Instance.new("Folder")
CMP.Name = "Comparaison_Meshy"
CMP.Parent = ROOT
local function part(name, size, pos, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Position = pos
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.Parent = CMP
end
part("Cmp_Sol", Vector3.new(52, 1, 6), Vector3.new(674, Y - 0.6, 563), Color3.fromRGB(205, 208, 214))
part("Cmp_Fond", Vector3.new(56, 10, 0.4), Vector3.new(674, Y + 2.5, 560), Color3.fromRGB(236, 232, 222))

-- copie d'exposition ancrée, de profil (la frappe regarde +X, caméra en +Z)
local function showcase(src: Instance, name: string, x: number)
	local m = Instance.new("Model")
	m.Name = name
	for _, d in src:GetChildren() do
		if d:IsA("BasePart") then
			local c = d:Clone()
			for _, s in c:GetDescendants() do
				if s:IsA("LuaSourceContainer") or s:IsA("JointInstance") or s:IsA("WeldConstraint") then s:Destroy() end
			end
			c.Anchored = true
			c.Parent = m
		end
	end
	local h = m:FindFirstChild("Handle")
	if not (h and h:IsA("BasePart")) then
		m:Destroy()
		return
	end
	m.PrimaryPart = h
	m:PivotTo(CFrame.new(x, Y + 2, 563) * CFrame.Angles(0, -math.pi / 2, 0))
	local cf, size = m:GetBoundingBox()
	m:PivotTo(m:GetPivot() + Vector3.new(0, Y - (cf.Position.Y - size.Y / 2), 0))
	m.Parent = CMP
end

local Tools = RS.Assets:FindFirstChild("Tools")
local x = 650
for _, n in { "TOOL_Marteau", "TOOL_Masse", "TOOL_PiedDeBiche", "TOOL_Disqueuse" } do
	local t = Tools and Tools:FindFirstChild(n)
	if t then showcase(t, "CMP_" .. n, x) end
	x += 2.8
end
x += 1.6
local out = {}
for k, t in DATA do
	local base = CFrame.new(700 + k * 4, Y, 511.5) * CFrame.Angles(0, math.pi, 0)
	local tool = Instance.new("Tool")
	tool.Name = t.name
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool.Grip = if t.family == "Crowbar" then GRIP_CROWBAR else GRIP_HEAVY
	tool:SetAttribute("Zone", t.zone)
	tool:SetAttribute("HitFamily", t.family)
	tool:SetAttribute("DisplayName", t.label)
	tool:SetAttribute("Source", "Meshy")
	local made, handle = {}, nil
	for _, p in t.parts do
		local ok, mp = pcall(function()
			return AS:CreateMeshPartAsync(MESH .. p[2], { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise })
		end)
		if ok and mp then
			mp.Name = p[1]
			mp.Size = Vector3.new(p[4][1], p[4][2], p[4][3])
			mp.CFrame = base * CFrame.new(p[3][1], p[3][2], p[3][3])
			if p[5] then
				mp.TextureID = MESH .. t.tex
				mp.Color = Color3.new(1, 1, 1)
			else
				mp.Color = Color3.fromHex(p[6])
			end
			mp.Material = Enum.Material.SmoothPlastic
			mp.Anchored = true
			mp.CanCollide = false
			mp.CanTouch = false
			mp.Massless = true
			mp.Parent = tool
			made[p[1]] = mp
			if p[1] == "Handle" then handle = mp end
		else
			table.insert(out, t.name .. " : " .. p[2] .. " introuvable")
		end
	end
	if handle then
		for name, mp in made do
			if mp ~= handle then
				local w = Instance.new("WeldConstraint")
				w.Name = "Weld_" .. name
				w.Part0 = handle
				w.Part1 = mp
				w.Parent = handle
			end
		end
		local hp = Instance.new("Attachment")
		hp.Name = "HitPoint"
		hp.Parent = handle
		hp.WorldPosition = (base * CFrame.new(t.hit[1], t.hit[2], t.hit[3])).Position
		if t.leftgrip then
			-- poignée de la main gauche (chef anim) : centre de la barre du flanc gauche
			local lg = Instance.new("Attachment")
			lg.Name = "LeftGrip"
			lg.Parent = handle
			lg.WorldPosition = (base * CFrame.new(t.leftgrip[1], t.leftgrip[2], t.leftgrip[3])).Position
		end
	end
	tool.Parent = F
	showcase(tool, "CMP_" .. t.name .. "_Meshy", x)
	x += 2.6
end
table.insert(out, "14 armes Meshy posées ; banc jusqu'à x = " .. x)
return table.concat(out, "\n")

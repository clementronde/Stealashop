-- Steal a Shop, chef 3D (01/12) : les 14 nouvelles armes (« armes x3 », liste validée par Clément : « Oui, lance la 3D »),
-- en prototype dans le LAB, en Edit, SANS Play. Rien dans Assets avant que Clément ait vu la planche des 14.
-- Modèles : StealAShop-Art/Tools/TOOL_*.blend (mod027_x3_lib.py, build_tools_x3.py) ; maillages d'aperçu local :
-- export_rbxmesh_x3.py (TX3_SUFFIX=v1) -> rbxasset://textures/StealAShopStuds/tx3v1_<Nom>_<Pièce>.mesh (sur ce PC seulement,
-- rien de publié ; copie dans StealAShop-Art/Tools/Concepts_2026-12-01_x3/_mesh_apercu_v1).
-- Construit Workspace/_PROTO_ARMES_X3 : un Tool par arme, comme les outils actuels (contrat Models.Tool) :
--   - Handle (MeshPart) : la poignée, son centre = le point de prise ;
--   - les autres pièces, des MeshParts soudées à la Handle (WeldConstraint) ;
--   - HitPoint (Attachment dans Handle) ;
--   - Grip : celle du pied-de-biche pour les coups Crowbar, celle du marteau pour les autres.
-- Les pièces sont ancrées pour l'exposition ; le code d'Ironix les désancre comme pour les outils actuels. Aucun script.
-- Données générées depuis les .json de l'export (centre et taille de chaque pièce, en studs).
local DATA = {
	{ name = "TOOL_Ventouse", label = "Plunger", zone = 1, family = "Light", hit = {-0.0000, 2.3000, -0.4600}, parts = {
		{ "Handle", "tx3v1_Ventouse_Handle.mesh", {0.0000, 0.5500, 0.0000}, {0.2853, 1.0600, 0.3000}, "SmoothPlastic", "#4A5160" },
		{ "Stick", "tx3v1_Ventouse_Stick.mesh", {0.0000, 1.4750, 0.0000}, {0.1997, 0.8500, 0.2100}, "SmoothPlastic", "#D9A86C" },
		{ "Cup", "tx3v1_Ventouse_Cup.mesh", {0.0000, 2.1200, 0.0000}, {0.8969, 0.5600, 0.9200}, "SmoothPlastic", "#E8413C" },
	} },
	{ name = "TOOL_PoeleAFrire", label = "Frying Pan", zone = 1, family = "Light", hit = {-0.0000, 1.6600, -0.2000}, parts = {
		{ "Handle", "tx3v1_PoeleAFrire_Handle.mesh", {0.0000, 0.5300, 0.0000}, {0.2140, 1.0200, 0.3000}, "SmoothPlastic", "#1B1B24" },
		{ "Neck", "tx3v1_PoeleAFrire_Neck.mesh", {0.0000, 1.1278, -0.1573}, {0.1500, 0.3075, 0.4065}, "Metal", "#C9CFD8" },
		{ "Pan", "tx3v1_PoeleAFrire_Pan.mesh", {0.0000, 1.6870, -0.1524}, {1.2999, 1.1256, 0.8816}, "SmoothPlastic", "#2C2F36" },
		{ "Inside", "tx3v1_PoeleAFrire_Inside.mesh", {0.0000, 1.6260, -0.0942}, {1.0242, 0.8519, 0.5965}, "SmoothPlastic", "#4A4E57" },
		{ "Lip", "tx3v1_PoeleAFrire_Lip.mesh", {0.0000, 1.7255, -0.2349}, {1.3196, 1.1108, 0.7903}, "Metal", "#E3E8EF" },
	} },
	{ name = "TOOL_Machette", label = "Machete", zone = 2, family = "Light", hit = {-0.0000, 2.2500, -0.4400}, parts = {
		{ "Handle", "tx3v1_Machette_Handle.mesh", {0.0000, 0.5600, 0.0000}, {0.2140, 1.0400, 0.3000}, "SmoothPlastic", "#2E7D32" },
		{ "Guard", "tx3v1_Machette_Guard.mesh", {0.0000, 1.1200, -0.0300}, {0.1600, 0.0800, 0.4600}, "SmoothPlastic", "#7A4A24" },
		{ "Blade", "tx3v1_Machette_Blade.mesh", {0.0000, 1.8950, -0.1450}, {0.0700, 1.4700, 0.5900}, "Metal", "#C9CFD8" },
	} },
	{ name = "TOOL_MassueTiki", label = "Tiki Club", zone = 2, family = "Crowbar", hit = {-0.0000, 2.4000, -0.3100}, parts = {
		{ "Handle", "tx3v1_MassueTiki_Handle.mesh", {0.0000, 0.3800, 0.0000}, {0.2853, 0.7600, 0.3000}, "SmoothPlastic", "#C8A26B" },
		{ "Body", "tx3v1_MassueTiki_Body.mesh", {0.0000, 1.7850, 0.0000}, {0.5728, 2.0500, 0.5728}, "SmoothPlastic", "#A0522D" },
		{ "Face", "tx3v1_MassueTiki_Face.mesh", {0.0000, 2.2900, -0.3100}, {0.5000, 0.6200, 0.1400}, "SmoothPlastic", "#5C2E14" },
		{ "Band", "tx3v1_MassueTiki_Band.mesh", {0.0000, 0.8150, 0.0000}, {0.3326, 0.1300, 0.3326}, "SmoothPlastic", "#1FA39A" },
	} },
	{ name = "TOOL_HacheDePierre", label = "Stone Axe", zone = 2, family = "Crowbar", hit = {-0.0000, 2.3000, -0.7400}, parts = {
		{ "Handle", "tx3v1_HacheDePierre_Handle.mesh", {0.0000, 0.3800, 0.0000}, {0.2853, 0.7600, 0.3000}, "SmoothPlastic", "#4A5160" },
		{ "Shaft", "tx3v1_HacheDePierre_Shaft.mesh", {0.0000, 1.7100, 0.0000}, {0.2310, 1.9000, 0.2310}, "SmoothPlastic", "#B5793C" },
		{ "Stone", "tx3v1_HacheDePierre_Stone.mesh", {0.0000, 2.3000, -0.3200}, {0.3000, 0.6800, 0.8400}, "SmoothPlastic", "#8E8E93" },
		{ "Lashing", "tx3v1_HacheDePierre_Lashing.mesh", {0.0000, 2.3250, 0.0000}, {0.2864, 0.2900, 0.2864}, "SmoothPlastic", "#C8A26B" },
	} },
	{ name = "TOOL_Pelle", label = "Shovel", zone = 3, family = "Crowbar", hit = {-0.0000, 2.9000, -0.3300}, parts = {
		{ "Handle", "tx3v1_Pelle_Handle.mesh", {0.0000, 0.3800, 0.0000}, {0.2264, 0.7600, 0.2800}, "SmoothPlastic", "#1C6B47" },
		{ "Shaft", "tx3v1_Pelle_Shaft.mesh", {0.0000, 1.5300, 0.0000}, {0.2092, 1.5400, 0.2200}, "SmoothPlastic", "#B5793C" },
		{ "Blade", "tx3v1_Pelle_Blade.mesh", {0.0000, 2.8400, 0.0000}, {0.3043, 1.1200, 0.6600}, "Metal", "#C9CFD8" },
	} },
	{ name = "TOOL_MassueCactus", label = "Cactus Club", zone = 3, family = "Crowbar", hit = {-0.0000, 2.4000, -0.4800}, parts = {
		{ "Handle", "tx3v1_MassueCactus_Handle.mesh", {0.0000, 0.3800, 0.0000}, {0.2948, 0.7600, 0.3100}, "SmoothPlastic", "#E8D3A8" },
		{ "Bands", "tx3v1_MassueCactus_Bands.mesh", {0.0000, 0.3900, 0.0000}, {0.3329, 0.3800, 0.3500}, "SmoothPlastic", "#D7263D" },
		{ "Cactus", "tx3v1_MassueCactus_Cactus.mesh", {0.0000, 1.8800, -0.1404}, {0.5543, 2.2400, 0.8351}, "SmoothPlastic", "#3DAA4A" },
		{ "Spikes", "tx3v1_MassueCactus_Spikes.mesh", {0.0000, 2.1543, 0.0000}, {0.8128, 1.4497, 0.8128}, "SmoothPlastic", "#F3E9C6" },
	} },
	{ name = "TOOL_Pioche", label = "Pickaxe", zone = 3, family = "Heavy", hit = {-0.0000, 2.7000, -0.9500}, parts = {
		{ "Handle", "tx3v1_Pioche_Handle.mesh", {0.0000, 0.5800, 0.0000}, {0.3138, 1.0800, 0.3300}, "SmoothPlastic", "#1C6B47" },
		{ "Shaft", "tx3v1_Pioche_Shaft.mesh", {0.0000, 2.0800, 0.0000}, {0.2663, 1.9600, 0.2800}, "SmoothPlastic", "#B5793C" },
		{ "Head", "tx3v1_Pioche_Head.mesh", {0.0000, 2.9181, 0.0000}, {0.3000, 0.4837, 1.9303}, "Metal", "#3A404B" },
	} },
	{ name = "TOOL_Rame", label = "Ship Oar", zone = 4, family = "Heavy", hit = {-0.0000, 3.5000, -0.2700}, parts = {
		{ "Handle", "tx3v1_Rame_Handle.mesh", {0.0000, 0.6800, 0.0000}, {0.2853, 1.0800, 0.3000}, "SmoothPlastic", "#1E3F8A" },
		{ "Shaft", "tx3v1_Rame_Shaft.mesh", {0.0000, 2.4100, 0.0000}, {0.2187, 2.4200, 0.5400}, "SmoothPlastic", "#C9894E" },
		{ "Tip", "tx3v1_Rame_Tip.mesh", {0.0000, 3.8000, 0.0000}, {0.0750, 0.4000, 0.5400}, "SmoothPlastic", "#2F9BFF" },
	} },
	{ name = "TOOL_Ancre", label = "Anchor", zone = 4, family = "Heavy", hit = {-0.0000, 2.6200, -1.0800}, parts = {
		{ "Handle", "tx3v1_Ancre_Handle.mesh", {0.0000, 0.5300, 0.0000}, {0.2853, 1.0200, 0.3000}, "SmoothPlastic", "#C8A26B" },
		{ "Ring", "tx3v1_Ancre_Ring.mesh", {0.0000, 1.1000, 0.0000}, {0.3326, 0.1200, 0.3326}, "Foil", "#C9A23A" },
		{ "Shank", "tx3v1_Ancre_Shank.mesh", {0.0000, 2.2800, 0.0000}, {0.3696, 2.5600, 0.3696}, "Metal", "#2A2E36" },
		{ "Iron", "tx3v1_Ancre_Iron.mesh", {0.0000, 2.9776, 0.0000}, {0.2200, 1.3553, 2.1600}, "Metal", "#2A2E36" },
	} },
	{ name = "TOOL_Piolet", label = "Ice Pick", zone = 5, family = "Crowbar", hit = {-0.0000, 2.2000, -0.7200}, parts = {
		{ "Handle", "tx3v1_Piolet_Handle.mesh", {0.0000, 0.3800, 0.0000}, {0.1978, 0.7600, 0.2600}, "SmoothPlastic", "#2B7FD9" },
		{ "Shaft", "tx3v1_Piolet_Shaft.mesh", {0.0000, 1.5600, 0.0000}, {0.1750, 1.6000, 0.2300}, "SmoothPlastic", "#5FC8F0" },
		{ "Head", "tx3v1_Piolet_Head.mesh", {0.0000, 2.3275, -0.1450}, {0.3600, 0.4050, 1.1700}, "Metal", "#E3E8EF" },
		{ "Strap", "tx3v1_Piolet_Strap.mesh", {0.0000, 0.5666, 0.0140}, {0.0500, 0.7830, 0.1500}, "SmoothPlastic", "#4C1D95" },
	} },
	{ name = "TOOL_HacheObsidienne", label = "Obsidian Axe", zone = 6, family = "Heavy", hit = {-0.0000, 3.2800, -1.0000}, parts = {
		{ "Handle", "tx3v1_HacheObsidienne_Handle.mesh", {0.0000, 0.6400, 0.0000}, {0.3234, 1.1600, 0.3400}, "SmoothPlastic", "#8A1E33" },
		{ "Shaft", "tx3v1_HacheObsidienne_Shaft.mesh", {0.0000, 2.5000, 0.0000}, {0.2853, 2.6000, 0.3000}, "SmoothPlastic", "#3A2E2E" },
		{ "Blades", "tx3v1_HacheObsidienne_Blades.mesh", {0.0000, 3.2800, 0.0000}, {0.3400, 0.8800, 1.9000}, "SmoothPlastic", "#1E1B2E" },
		{ "Edge", "tx3v1_HacheObsidienne_Edge.mesh", {0.0000, 3.2800, 0.0000}, {0.0800, 0.7200, 2.0000}, "Neon", "#FF5A1F" },
	} },
	{ name = "TOOL_Tronconneuse", label = "Chainsaw", zone = 6, family = "Grinder", hit = {-0.0000, 3.0000, -0.2200}, parts = {
		{ "Handle", "tx3v1_Tronconneuse_Handle.mesh", {0.0000, 0.5700, 0.0000}, {0.1978, 1.0600, 0.2600}, "SmoothPlastic", "#1B1B24" },
		{ "Body", "tx3v1_Tronconneuse_Body.mesh", {0.0000, 1.5800, 0.1800}, {0.4000, 0.9200, 0.6200}, "SmoothPlastic", "#FF7A1A" },
		{ "Loop", "tx3v1_Tronconneuse_Loop.mesh", {0.0000, 2.1493, 0.0000}, {0.1200, 0.3254, 0.7515}, "SmoothPlastic", "#2C2F36" },
		{ "Bar", "tx3v1_Tronconneuse_Bar.mesh", {0.0000, 2.6250, 0.0000}, {0.0500, 1.5500, 0.3200}, "Metal", "#C9CFD8" },
		{ "Chain", "tx3v1_Tronconneuse_Chain.mesh", {0.0000, 2.6200, 0.0000}, {0.0700, 1.4400, 0.4300}, "Metal", "#3A404B" },
	} },
	{ name = "TOOL_MarteauDeLave", label = "Magma Hammer", zone = 6, family = "Heavy", hit = {-0.0000, 3.5200, -0.8800}, parts = {
		{ "Handle", "tx3v1_MarteauDeLave_Handle.mesh", {0.0000, 0.6800, 0.0000}, {0.3424, 1.2400, 0.3600}, "SmoothPlastic", "#8A1E33" },
		{ "Shaft", "tx3v1_MarteauDeLave_Shaft.mesh", {0.0000, 2.2000, 0.0000}, {0.3234, 1.8000, 0.3400}, "SmoothPlastic", "#2B2525" },
		{ "Head", "tx3v1_MarteauDeLave_Head.mesh", {0.0000, 3.6050, 0.0000}, {0.8000, 1.0300, 1.7400}, "SmoothPlastic", "#3B2F2F" },
		{ "Lava", "tx3v1_MarteauDeLave_Lava.mesh", {0.0000, 3.4625, -0.1250}, {0.8500, 0.5750, 1.5400}, "Neon", "#FF6A1A" },
	} },
}

local AS = game:GetService("AssetService")
local MESH = "rbxasset://textures/StealAShopStuds/"
local GRIP_HEAVY = CFrame.new(0, 0, 0, 1, 0, 0, 0, 0.642787635, -0.766044438, 0, 0.766044438, 0.642787635) -- marteau, masse, hache, disqueuse
local GRIP_CROWBAR = CFrame.new(0, 0, 0, 1, 0, 0, 0, -4.37113883e-08, -1, 0, 1, -4.37113883e-08) -- pied-de-biche
local Y = 600.5
local old = workspace:FindFirstChild("_PROTO_ARMES_X3")
if old then old:Destroy() end
local busy = {}
for _, p in workspace:GetPartBoundsInBox(CFrame.new(675, 604, 520), Vector3.new(70, 8, 12), OverlapParams.new()) do table.insert(busy, p:GetFullName()) end
if #busy > 0 then return "emplacement occupé : " .. table.concat(busy, ", ", 1, math.min(#busy, 5)) end
local F = Instance.new("Folder")
F.Name = "_PROTO_ARMES_X3"
F.Parent = workspace
local sol = Instance.new("Part")
sol.Name = "Sol_Armes_X3"
sol.Anchored = true
sol.Size = Vector3.new(70, 0.5, 12)
sol.CFrame = CFrame.new(675, Y - 0.25, 520)
sol.Color = Color3.fromHex("E3CB93")
sol.Material = Enum.Material.SmoothPlastic
sol.TopSurface = Enum.SurfaceType.Smooth
sol.Parent = F

local out = {}
for i, t in DATA do
	local tool = Instance.new("Tool")
	tool.Name = t.name
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool.Grip = if t.family == "Crowbar" then GRIP_CROWBAR else GRIP_HEAVY
	tool:SetAttribute("Zone", t.zone)
	tool:SetAttribute("HitFamily", t.family)
	tool:SetAttribute("DisplayName", t.label)
	local base = CFrame.new(644 + (i - 1) * 4, Y, 520) * CFrame.Angles(0, math.pi, 0) -- la frappe (-Z) regarde +Z
	local handle
	local made = {}
	local tris = 0
	for _, p in t.parts do
		local ok, mp = pcall(function()
			return AS:CreateMeshPartAsync(MESH .. p[2], { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise })
		end)
		if not ok or not mp then
			table.insert(out, t.name .. " : maillage " .. p[2] .. " introuvable")
		else
			mp.Name = p[1]
			mp.Size = Vector3.new(p[4][1], p[4][2], p[4][3])
			mp.CFrame = base * CFrame.new(p[3][1], p[3][2], p[3][3])
			mp.Color = Color3.fromHex(p[6])
			mp.Material = Enum.Material[p[5]]
			mp.Anchored = true
			mp.CanCollide = false
			mp.CanTouch = false
			mp.Massless = true
			mp.Parent = tool
			made[p[1]] = mp
			if p[1] == "Handle" then handle = mp end
		end
	end
	if handle then
		for n, mp in made do
			if mp ~= handle then
				local w = Instance.new("WeldConstraint")
				w.Name = "Weld_" .. n
				w.Part0 = handle
				w.Part1 = mp
				w.Parent = handle
			end
		end
		local hp = Instance.new("Attachment")
		hp.Name = "HitPoint"
		hp.Parent = handle
		hp.WorldPosition = (base * CFrame.new(t.hit[1], t.hit[2], t.hit[3])).Position
	end
	tool.Parent = F
	table.insert(out, ("%s : %d pièces, HitPoint %s"):format(t.name, #t.parts, tostring(handle ~= nil)))
end
return table.concat(out, "\n")

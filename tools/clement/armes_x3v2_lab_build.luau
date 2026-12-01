-- Steal a Shop, chef 3D (01/12) : armes ×3, version 2, après le retour de Clément sur la v1 (« ça fait cheap, tout fait
-- plastique »). En prototype dans le LAB, en Edit, SANS Play. Rien dans Assets.
-- Recette v2 (StealAShop-Art/Tools/_scripts/mod027_x3v2_lib.py) : grosse tête épaisse, poignée à pommeau comme le marteau et
-- la masse, couleurs saturées, et des matières Roblox au lieu du plastique (Wood, Leather, Rubber, Fabric, Metal, Foil).
-- Maillages d'aperçu local : export_rbxmesh_x3.py (TX3_LIB=mod027_x3v2_lib, TX3_SUFFIX=v2b à v2f : un suffixe neuf à chaque reprise, Studio garde un maillage en cache par son nom)
--   -> rbxasset://textures/StealAShopStuds/tx3v2b_<Nom>_<Pièce>.mesh (ce PC seulement ; copie dans
--   StealAShop-Art/Tools/Concepts_2026-12-01_x3/_mesh_apercu_v2). Données : _scripts/gen_lab_data_x3.py.
-- Construit, sans toucher au reste de Workspace/_PROTO_ARMES_X3 :
--   - V2 : un Tool par arme refaite, comme les outils actuels (contrat Models.Tool : Handle, pièces soudées, HitPoint, Grip),
--     rangés en z = 511,5 (pour le contrôle des coups, armes_x3_marge_coups.luau avec DOSSIER = "V2") ;
--   - Comparaison_V2 : un banc en z = 540, de profil, avec un sol et un fond : les armes actuelles du jeu (copies de
--     ReplicatedStorage/Assets/Tools, ancrées) à gauche, les armes v2 à droite.
local DATA = {
	{ name = "TOOL_Ventouse", label = "Plunger", zone = 1, family = "Light", hit = {-0.0000, 2.4000, -0.5800}, parts = {
		{ "Handle", "tx3v2b_Ventouse_Handle.mesh", {0.0000, 0.5600, 0.0000}, {0.2568, 1.0000, 0.2700}, "Wood", "#A86B35" },
		{ "Stick", "tx3v2b_Ventouse_Stick.mesh", {0.0000, 1.4950, 0.0000}, {0.2378, 0.9100, 0.2500}, "Wood", "#C68A4E" },
		{ "Cap", "tx3v2b_Ventouse_Cap.mesh", {0.0000, 0.0650, 0.0000}, {0.3043, 0.1300, 0.3200}, "Rubber", "#D7263D" },
		{ "Collar", "tx3v2b_Ventouse_Collar.mesh", {0.0000, 1.9250, 0.0000}, {0.2948, 0.1300, 0.3100}, "Metal", "#C9CFD8" },
		{ "Cup", "tx3v2b_Ventouse_Cup.mesh", {0.0000, 2.2497, 0.0000}, {1.1475, 0.6606, 1.1475}, "Rubber", "#E0283F" },
		{ "Hollow", "tx3v2b_Ventouse_Hollow.mesh", {0.0000, 2.4650, 0.0000}, {0.5100, 0.0260, 0.5100}, "Rubber", "#7A1020" },
	} },
	{ name = "TOOL_PoeleAFrire", label = "Frying Pan", zone = 1, family = "Light", hit = {-0.0000, 1.9600, -0.1000}, parts = {
		{ "Handle", "tx3v2c_PoeleAFrire_Handle.mesh", {0.0000, 0.5300, 0.0000}, {0.2684, 1.0200, 0.3528}, "Wood", "#6B3E1F" },
		{ "Neck", "tx3v2c_PoeleAFrire_Neck.mesh", {0.0000, 1.2529, 0.0597}, {0.1800, 0.5453, 0.2642}, "Metal", "#C9CFD8" },
		{ "Pan", "tx3v2c_PoeleAFrire_Pan.mesh", {0.0000, 1.9994, -0.0230}, {1.1358, 1.0715, 0.6248}, "Foil", "#D9733B" },
		{ "Inside", "tx3v2c_PoeleAFrire_Inside.mesh", {0.0000, 1.9935, -0.0096}, {1.0766, 1.0207, 0.5590}, "SmoothPlastic", "#1E1F24" },
		{ "Lip", "tx3v2c_PoeleAFrire_Lip.mesh", {0.0000, 2.0055, 0.1007}, {1.1655, 1.1008, 0.4251}, "Metal", "#E3E8EF" },
		{ "Base", "tx3v2c_PoeleAFrire_Base.mesh", {0.0000, 1.8989, -0.1927}, {0.6321, 0.5940, 0.2282}, "Metal", "#9AA3AE" },
	} },
	{ name = "TOOL_Machette", label = "Machete", zone = 2, family = "Light", hit = {-0.0000, 2.2000, -0.4800}, parts = {
		{ "Handle", "tx3v2b_Machette_Handle.mesh", {0.0000, 0.5350, 0.0000}, {0.2898, 1.0300, 0.3906}, "Wood", "#5A3A22" },
		{ "Wrap", "tx3v2b_Machette_Wrap.mesh", {0.0000, 0.9300, 0.0000}, {0.2730, 0.1400, 0.3500}, "Fabric", "#2E9E4F" },
		{ "Rivets", "tx3v2b_Machette_Rivets.mesh", {0.0000, 0.5600, 0.0000}, {0.3200, 0.4206, 0.0700}, "Foil", "#D9A93A" },
		{ "Guard", "tx3v2b_Machette_Guard.mesh", {0.0000, 1.1000, -0.0500}, {0.2200, 0.1100, 0.6600}, "Foil", "#D9A93A" },
		{ "Blade", "tx3v2b_Machette_Blade.mesh", {0.0000, 1.9800, -0.1800}, {0.1287, 1.6800, 0.6000}, "Metal", "#A39A8E" },
		{ "Edge", "tx3v2b_Machette_Edge.mesh", {0.0000, 1.9850, -0.2857}, {0.0850, 1.6700, 0.4126}, "Metal", "#FFF8EE" },
	} },
	{ name = "TOOL_MassueTiki", label = "Tiki Club", zone = 2, family = "Crowbar", hit = {-0.0000, 2.4000, -0.3600}, parts = {
		{ "Handle", "tx3v2b_MassueTiki_Handle.mesh", {0.0000, 0.3800, 0.0000}, {0.3835, 0.7600, 0.4032}, "Fabric", "#C8A26B" },
		{ "Body", "tx3v2b_MassueTiki_Body.mesh", {0.0000, 1.8100, 0.0000}, {0.6657, 2.1000, 0.7000}, "Wood", "#B5652D" },
		{ "Face", "tx3v2b_MassueTiki_Face.mesh", {0.0000, 2.3425, 0.0000}, {0.5800, 0.6850, 0.8900}, "Wood", "#5C2E14" },
		{ "Teeth", "tx3v2b_MassueTiki_Teeth.mesh", {0.0000, 2.1300, 0.0000}, {0.3600, 0.0600, 0.7700}, "Wood", "#F3E2C0" },
		{ "Bands", "tx3v2b_MassueTiki_Bands.mesh", {0.0000, 2.2900, 0.0000}, {0.7038, 1.1400, 0.7400}, "Fabric", "#1FA39A" },
		{ "Crown", "tx3v2b_MassueTiki_Crown.mesh", {0.0000, 3.0253, 0.0242}, {0.6124, 0.4505, 0.5824}, "Grass", "#3DAA4A" },
	} },
	{ name = "TOOL_HacheDePierre", label = "Stone Axe", zone = 2, family = "Crowbar", hit = {-0.0000, 2.4200, -0.9200}, parts = {
		{ "Handle", "tx3v2c_HacheDePierre_Handle.mesh", {0.0000, 0.3800, 0.0000}, {0.3835, 0.7600, 0.4032}, "Leather", "#6B3E1F" },
		{ "Shaft", "tx3v2c_HacheDePierre_Shaft.mesh", {0.0000, 1.7800, 0.0000}, {0.2758, 2.0400, 0.2900}, "Wood", "#B5793C" },
		{ "Stone", "tx3v2c_HacheDePierre_Stone.mesh", {0.0000, 2.3500, -0.3600}, {0.3800, 0.9000, 1.1200}, "Slate", "#8A7560" },
		{ "Edge", "tx3v2c_HacheDePierre_Edge.mesh", {0.0000, 2.4100, -0.8300}, {0.2000, 0.5400, 0.1800}, "Slate", "#C2B49E" },
		{ "Lashing", "tx3v2c_HacheDePierre_Lashing.mesh", {0.0000, 2.3800, 0.0000}, {0.3424, 0.6800, 0.3600}, "Fabric", "#C8A26B" },
	} },
	{ name = "TOOL_Pelle", label = "Shovel", zone = 3, family = "Crowbar", hit = {-0.0000, 2.9500, -0.4000}, parts = {
		{ "Handle", "tx3v2b_Pelle_Handle.mesh", {0.0000, 0.3800, 0.0000}, {0.3269, 0.7600, 0.3906}, "Rubber", "#1C6B47" },
		{ "Shaft", "tx3v2b_Pelle_Shaft.mesh", {0.0000, 1.5300, 0.0000}, {0.2473, 1.5400, 0.2600}, "Wood", "#B5793C" },
		{ "Blade", "tx3v2b_Pelle_Blade.mesh", {0.0000, 2.8600, 0.0000}, {0.3424, 1.2000, 0.8000}, "Metal", "#1FA36B" },
		{ "Edge", "tx3v2b_Pelle_Edge.mesh", {0.0000, 3.1723, 0.0000}, {0.1000, 0.5954, 0.8000}, "Metal", "#E3E8EF" },
	} },
	{ name = "TOOL_MassueCactus", label = "Cactus Club", zone = 3, family = "Crowbar", hit = {-0.0000, 2.4000, -0.5600}, parts = {
		{ "Handle", "tx3v2b_MassueCactus_Handle.mesh", {0.0000, 0.3800, 0.0000}, {0.3835, 0.7600, 0.4032}, "Leather", "#8A5A2E" },
		{ "Bands", "tx3v2b_MassueCactus_Bands.mesh", {0.0000, 0.4150, 0.0000}, {0.3519, 0.3900, 0.3700}, "Fabric", "#D7263D" },
		{ "Cactus", "tx3v2b_MassueCactus_Cactus.mesh", {0.0000, 1.9100, -0.1813}, {0.6110, 2.3000, 0.9735}, "Grass", "#3DAA4A" },
		{ "Spikes", "tx3v2b_MassueCactus_Spikes.mesh", {0.0000, 2.1583, 0.0000}, {0.9482, 1.4639, 0.9482}, "Wood", "#F3E9C6" },
		{ "Flower", "tx3v2b_MassueCactus_Flower.mesh", {0.0000, 3.0239, 0.0135}, {0.3668, 0.1504, 0.3488}, "Fabric", "#FF5FA2" },
		{ "Heart", "tx3v2b_MassueCactus_Heart.mesh", {0.0000, 3.0700, 0.0000}, {0.1293, 0.1000, 0.1293}, "Fabric", "#FFC21A" },
	} },
	{ name = "TOOL_Pioche", label = "Pickaxe", zone = 3, family = "Heavy", hit = {-0.0000, 2.5500, -1.0200}, parts = {
		{ "Handle", "tx3v2b_Pioche_Handle.mesh", {0.0000, 0.5800, 0.0000}, {0.4194, 1.0800, 0.4410}, "Rubber", "#1C6B47" },
		{ "Shaft", "tx3v2b_Pioche_Shaft.mesh", {0.0000, 2.0800, 0.0000}, {0.3043, 1.9600, 0.3200}, "Wood", "#B5793C" },
		{ "Head", "tx3v2b_Pioche_Head.mesh", {0.0000, 2.9473, 0.0000}, {0.3600, 0.5053, 1.6396}, "Metal", "#3A404B" },
		{ "Tips", "tx3v2b_Pioche_Tips.mesh", {0.0000, 2.6937, 0.0000}, {0.1600, 0.3044, 2.0570}, "Metal", "#E3E8EF" },
		{ "Collar", "tx3v2b_Pioche_Collar.mesh", {0.0000, 2.7900, 0.0000}, {0.3614, 0.1000, 0.3800}, "Foil", "#D9A93A" },
	} },
	{ name = "TOOL_Rame", label = "Ship Oar", zone = 4, family = "Heavy", hit = {-0.0000, 3.5000, -0.3400}, parts = {
		{ "Handle", "tx3v2b_Rame_Handle.mesh", {0.0000, 0.6800, 0.0000}, {0.3835, 1.0800, 0.4032}, "Fabric", "#C8A26B" },
		{ "Ferrule", "tx3v2b_Rame_Ferrule.mesh", {0.0000, 1.2700, 0.0000}, {0.3043, 0.1400, 0.3200}, "Foil", "#D9A93A" },
		{ "Shaft", "tx3v2b_Rame_Shaft.mesh", {0.0000, 2.3900, 0.0000}, {0.2568, 2.3800, 0.6800}, "Wood", "#C9894E" },
		{ "Tip", "tx3v2b_Rame_Tip.mesh", {0.0000, 3.7950, 0.0000}, {0.1050, 0.4700, 0.6800}, "Wood", "#2F7FE0" },
		{ "Stripe", "tx3v2b_Rame_Stripe.mesh", {0.0000, 3.5400, 0.0000}, {0.1100, 0.0800, 0.6900}, "Wood", "#F6EBD0" },
	} },
	{ name = "TOOL_Ancre", label = "Anchor", zone = 4, family = "Heavy", hit = {-0.0000, 2.6200, -1.1600}, parts = {
		{ "Handle", "tx3v2c_Ancre_Handle.mesh", {0.0000, 0.5300, 0.0000}, {0.3835, 1.0200, 0.4032}, "Fabric", "#C8A26B" },
		{ "Ring", "tx3v2c_Ancre_Ring.mesh", {0.0000, 1.1050, 0.0000}, {0.3519, 0.1300, 0.3700}, "Foil", "#D9A93A" },
		{ "Rope", "tx3v2c_Ancre_Rope.mesh", {0.0000, 1.6450, 0.0000}, {0.3614, 0.4900, 0.3800}, "Fabric", "#E8D3A8" },
		{ "Shank", "tx3v2c_Ancre_Shank.mesh", {0.0000, 2.3100, 0.0000}, {0.4185, 2.5400, 0.4400}, "Metal", "#3A404B" },
		{ "Iron", "tx3v2c_Ancre_Iron.mesh", {0.0000, 2.9850, 0.0000}, {0.2600, 1.4500, 2.3200}, "Metal", "#3A404B" },
	} },
	{ name = "TOOL_Piolet", label = "Ice Pick", zone = 5, family = "Crowbar", hit = {-0.0000, 2.2000, -0.7600}, parts = {
		{ "Handle", "tx3v2b_Piolet_Handle.mesh", {0.0000, 0.3800, 0.0000}, {0.2954, 0.7600, 0.3654}, "Rubber", "#1E3F8A" },
		{ "Shaft", "tx3v2b_Piolet_Shaft.mesh", {0.0000, 1.5600, 0.0000}, {0.2021, 1.6000, 0.2500}, "Metal", "#2F9BFF" },
		{ "Head", "tx3v2b_Piolet_Head.mesh", {0.0000, 2.3475, -0.1400}, {0.4000, 0.4250, 1.2400}, "Metal", "#E3E8EF" },
		{ "Frost", "tx3v2b_Piolet_Frost.mesh", {0.0000, 2.3350, -0.6100}, {0.1500, 0.2700, 0.3000}, "Glacier", "#9FE7FF" },
		{ "Strap", "tx3v2b_Piolet_Strap.mesh", {0.0000, 0.5649, 0.0140}, {0.0600, 0.7897, 0.1600}, "Fabric", "#A855F7" },
	} },
	{ name = "TOOL_HacheObsidienne", label = "Obsidian Axe", zone = 6, family = "Heavy", hit = {-0.0000, 3.2800, -1.0600}, parts = {
		{ "Handle", "tx3v2b_HacheObsidienne_Handle.mesh", {0.0000, 0.6400, 0.0000}, {0.4314, 1.1600, 0.4536}, "Leather", "#8A1E33" },
		{ "Shaft", "tx3v2b_HacheObsidienne_Shaft.mesh", {0.0000, 2.5200, 0.0000}, {0.3043, 2.6000, 0.3200}, "Wood", "#3A2E2E" },
		{ "Bands", "tx3v2b_HacheObsidienne_Bands.mesh", {0.0000, 3.3300, 0.0000}, {0.3614, 1.2600, 0.3800}, "Foil", "#D9A93A" },
		{ "Blades", "tx3v2b_HacheObsidienne_Blades.mesh", {0.0000, 3.2800, 0.0000}, {0.2400, 1.0000, 2.0000}, "Basalt", "#2A2438" },
		{ "Core", "tx3v2b_HacheObsidienne_Core.mesh", {0.0000, 3.2800, 0.0000}, {0.3800, 0.9200, 0.4000}, "Metal", "#3A404B" },
		{ "Edge", "tx3v2b_HacheObsidienne_Edge.mesh", {0.0000, 3.2800, 0.0000}, {0.0900, 0.8000, 2.1200}, "Neon", "#FF5A1F" },
	} },
	{ name = "TOOL_Tronconneuse", label = "Chainsaw", zone = 6, family = "Grinder", hit = {-0.0000, 3.0000, -0.3000}, parts = {
		{ "Handle", "tx3v2f_Tronconneuse_Handle.mesh", {0.0000, 0.4800, 0.0325}, {0.2183, 1.0000, 0.3350}, "SmoothPlastic", "#1B1B24" },
		{ "Trigger", "tx3v2f_Tronconneuse_Trigger.mesh", {0.0000, 0.7400, -0.1250}, {0.0700, 0.2200, 0.0900}, "SmoothPlastic", "#E8413C" },
		{ "Engine", "tx3v2f_Tronconneuse_Engine.mesh", {0.0550, 1.3313, 0.0800}, {0.5900, 0.6425, 0.8000}, "Metal", "#3A404B" },
		{ "Body", "tx3v2f_Tronconneuse_Body.mesh", {0.0000, 1.6900, 0.1000}, {0.5200, 0.5600, 0.8400}, "SmoothPlastic", "#FF6A1A" },
		{ "Hoop", "tx3v2f_Tronconneuse_Hoop.mesh", {-0.3455, 1.1800, 0.0450}, {0.2980, 0.1200, 0.7298}, "SmoothPlastic", "#1B1B24" },
		{ "Bar", "tx3v2f_Tronconneuse_Bar.mesh", {0.0000, 2.7300, -0.0400}, {0.0700, 1.7400, 0.4000}, "Metal", "#E3E8EF" },
		{ "Bolts", "tx3v2f_Tronconneuse_Bolts.mesh", {0.0000, 2.7699, -0.0400}, {0.0900, 1.4265, 0.1663}, "Metal", "#3A404B" },
		{ "Chain", "tx3v2f_Tronconneuse_Chain.mesh", {0.0000, 2.8291, -0.0400}, {0.0850, 1.6682, 0.5632}, "Metal", "#2C2F36" },
	} },
	{ name = "TOOL_MarteauDeLave", label = "Magma Hammer", zone = 6, family = "Heavy", hit = {-0.0000, 3.5200, -0.9200}, parts = {
		{ "Handle", "tx3v2c_MarteauDeLave_Handle.mesh", {0.0000, 0.6800, 0.0000}, {0.4074, 1.2400, 0.4284}, "Leather", "#8A1E33" },
		{ "Shaft", "tx3v2c_MarteauDeLave_Shaft.mesh", {0.0000, 2.2000, 0.0000}, {0.3424, 1.8000, 0.3600}, "Basalt", "#2B2525" },
		{ "Head", "tx3v2c_MarteauDeLave_Head.mesh", {0.0000, 3.6200, 0.0000}, {0.8600, 1.1000, 1.8200}, "CrackedLava", "#4A3530" },
		{ "Bands", "tx3v2c_MarteauDeLave_Bands.mesh", {0.0000, 3.5200, 0.0000}, {0.9200, 0.9600, 1.1200}, "Foil", "#D9A93A" },
		{ "Lava", "tx3v2c_MarteauDeLave_Lava.mesh", {0.0000, 3.4625, -0.2925}, {0.9100, 0.5750, 1.2850}, "Neon", "#FF6A1A" },
	} },
}

local RS = game:GetService("ReplicatedStorage")
local AS = game:GetService("AssetService")
local MESH = "rbxasset://textures/StealAShopStuds/"
local GRIP_HEAVY = CFrame.new(0, 0, 0, 1, 0, 0, 0, 0.642787635, -0.766044438, 0, 0.766044438, 0.642787635)
local GRIP_CROWBAR = CFrame.new(0, 0, 0, 1, 0, 0, 0, -4.37113883e-08, -1, 0, 1, -4.37113883e-08)
local CURRENT = { "TOOL_Marteau", "TOOL_Masse", "TOOL_PiedDeBiche", "TOOL_Disqueuse" }
local Y = 600.5
local ROOT = workspace:FindFirstChild("_PROTO_ARMES_X3")
if not ROOT then return "pas de _PROTO_ARMES_X3 : lancer d'abord armes_x3_lab_build.luau" end
-- place fixe de chaque arme (l'ordre de la liste validée), pour pouvoir n'en refaire qu'une partie
local ORDER = { "TOOL_Ventouse", "TOOL_PoeleAFrire", "TOOL_Machette", "TOOL_MassueTiki", "TOOL_HacheDePierre", "TOOL_Pelle",
	"TOOL_MassueCactus", "TOOL_Pioche", "TOOL_Rame", "TOOL_Ancre", "TOOL_Piolet", "TOOL_HacheObsidienne", "TOOL_Tronconneuse",
	"TOOL_MarteauDeLave" }
local POS = {}
for i, n in ORDER do POS[n] = i end

local function build(t, base: CFrame): (Tool, number)
	local tool = Instance.new("Tool")
	tool.Name = t.name
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	tool.Grip = if t.family == "Crowbar" then GRIP_CROWBAR else GRIP_HEAVY
	tool:SetAttribute("Zone", t.zone)
	tool:SetAttribute("HitFamily", t.family)
	tool:SetAttribute("DisplayName", t.label)
	local made, handle, n = {}, nil, 0
	for _, p in t.parts do
		local ok, mp = pcall(function()
			return AS:CreateMeshPartAsync(MESH .. p[2], { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise })
		end)
		if ok and mp then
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
			n += 1
			if p[1] == "Handle" then handle = mp end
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
		if t.name == "TOOL_Tronconneuse" then
			-- poignée de la main gauche (chef anim, 01/12) : centre de la barre du flanc gauche, pour caler les coups Grinder
			local lg = Instance.new("Attachment")
			lg.Name = "LeftGrip"
			lg.Parent = handle
			lg.WorldPosition = (base * CFrame.new(-0.44, 1.18, 0.045)).Position
		end
	end
	return tool, n
end

-- copie d'exposition : un Model ancré, posé debout, la frappe vers -X (de profil pour une caméra en +Z)
local function showcase(src: Instance, name: string, x: number, parent: Instance)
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
	local h = m:FindFirstChild("Handle") :: BasePart?
	if not h then m:Destroy() return end
	m.PrimaryPart = h
	-- la Handle des outils (actuels et nouveaux) a le manche sur son axe Y et la frappe vers son -Z : tournée de -90° autour
	-- de Y, la frappe regarde +X et la caméra en +Z voit l'arme de profil
	m:PivotTo(CFrame.new(x, Y + 2, 540) * CFrame.Angles(0, -math.pi / 2, 0))
	local cf, size = m:GetBoundingBox()
	m:PivotTo(m:GetPivot() + Vector3.new(0, Y - (cf.Position.Y - size.Y / 2), 0))
	m.Parent = parent
end

-- les dossiers et le banc sont créés une fois ; seules les armes de DATA sont remplacées
local V2 = ROOT:FindFirstChild("V2")
if not V2 then
	V2 = Instance.new("Folder")
	V2.Name = "V2"
	V2.Parent = ROOT
end
local CMP = ROOT:FindFirstChild("Comparaison_V2")
if not CMP then
	CMP = Instance.new("Folder")
	CMP.Name = "Comparaison_V2"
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
	-- banc : 4 armes actuelles à gauche (x 650 à 658,4), puis les 14 nouvelles tous les 2,6 studs (x 663 à 696,8)
	part("Cmp_Sol", Vector3.new(52, 1, 6), Vector3.new(673, Y - 0.6, 540), Color3.fromRGB(205, 208, 214))
	part("Cmp_Fond", Vector3.new(56, 10, 0.4), Vector3.new(673, Y + 2.5, 537), Color3.fromRGB(236, 232, 222))
	local Tools = RS.Assets:FindFirstChild("Tools")
	for i, n in CURRENT do
		local t = Tools and Tools:FindFirstChild(n)
		if t then showcase(t, "CMP_" .. n, 650 + (i - 1) * 2.8, CMP) end
	end
end
local out = {}
for _, t in DATA do
	local i = POS[t.name]
	for _, o in { V2:FindFirstChild(t.name), CMP:FindFirstChild("CMP_" .. t.name .. "_V2") } do o:Destroy() end
	local tool, n = build(t, CFrame.new(644 + (i - 1) * 4, Y, 511.5) * CFrame.Angles(0, math.pi, 0))
	tool.Parent = V2
	showcase(tool, "CMP_" .. t.name .. "_V2", 663 + (i - 1) * 2.6, CMP)
	table.insert(out, ("%s : %d/%d pièces"):format(t.name, n, #t.parts))
end
return table.concat(out, "\n")

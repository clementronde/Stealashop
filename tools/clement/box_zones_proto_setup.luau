--!nonstrict
-- box_zones_proto_setup.luau (BOX-001, 08/12). Genere par make_box_zones_setup.py : ne pas editer a la main.
-- A lancer en Edit dans la place LAB, juste apres l'import de StealAShop-Art/Boxes/Zones/3D/BOX_Zones_Proto.fbx
-- (Importateur 3D, reglages par defaut ; le modele arrive dans Workspace sous le nom BOX_Zones_Proto).
-- Range les 10 caisses PROTO_Z<n>_<Rarete> dans Workspace/_PROTO_BOX_ZONES, au contrat des colis (10.4) :
--   Body (PrimaryPart, CarryAttachment, LabelPoint), Model Lid (pieces Lid* sans leur prefixe), Tint, OutlineHighlight
--   eteint ; Plastic + MaterialVariant Studs sur les grandes pieces, Neon pour les lignes, cristaux translucides ;
--   tout ancre, sans collision ; pivot en bas au centre, face avant vers -Z ; redresse l'import s'il est couche.
-- Passe 4 : 10 caisses. Zone 3 sans neige : dessus de couvercle plat, ruban continu (Tint + Lid/Ribbon dans le meme plan).
-- Rejouable (remplace les caisses du meme nom). Annulable (ChangeHistoryService). Aucun script dans les modeles,
-- rien dans ReplicatedStorage/Assets.
local CHS = game:GetService("ChangeHistoryService")
local MS = game:GetService("MaterialService")

local IMPORT_NAME = "BOX_Zones_Proto"
local FOLDER_NAME = "_PROTO_BOX_ZONES"
local ORIGIN = Vector3.new(0, 0, 0) -- coin de la rangee de la zone 1 (a deplacer si la place LAB est occupee ici)
local SPACING_X, SPACING_Z = 4, 5

local BOXES = {
	{name="PROTO_Z1_Common", short="Z1_Common", zone=1, col=0, n=2, front="Slots", tris=190, parts={{name="Body", color="E9AA68", material="Plastic", studs=true, transparency=0.0}, {name="LidShell", color="EDB06E", material="Plastic", studs=true, transparency=0.0}, {name="LidRim", color="C98F50", material="SmoothPlastic", studs=false, transparency=0.0}, {name="Tint", color="B0B7C3", material="SmoothPlastic", studs=false, transparency=0.0}, {name="Slots", color="5A3519", material="SmoothPlastic", studs=false, transparency=0.0}}},
	{name="PROTO_Z1_Uncommon", short="Z1_Uncommon", zone=1, col=1, n=2, front="Slots", tris=206, parts={{name="Body", color="BC7642", material="Plastic", studs=true, transparency=0.0}, {name="LidShell", color="C27B46", material="Plastic", studs=true, transparency=0.0}, {name="LidRim", color="A06232", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidCorners", color="995933", material="Plastic", studs=false, transparency=0.0}, {name="Corners", color="995933", material="Plastic", studs=false, transparency=0.0}, {name="Tint", color="2FE08F", material="SmoothPlastic", studs=false, transparency=0.0}, {name="Slots", color="472613", material="SmoothPlastic", studs=false, transparency=0.0}}},
	{name="PROTO_Z2_Common", short="Z2_Common", zone=2, col=0, n=4, front="Ropes", tris=212, parts={{name="Body", color="E1A15D", material="Plastic", studs=true, transparency=0.0}, {name="Grooves", color="B9803F", material="SmoothPlastic", studs=false, transparency=0.0}, {name="Tint", color="B0B7C3", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidSlab", color="E8A865", material="Plastic", studs=true, transparency=0.0}, {name="Ropes", color="FACC94", material="SmoothPlastic", studs=false, transparency=0.0}, {name="Posts", color="EDB372", material="Plastic", studs=false, transparency=0.0}, {name="LidBattens", color="D99650", material="Plastic", studs=false, transparency=0.0}}},
	{name="PROTO_Z2_Uncommon", short="Z2_Uncommon", zone=2, col=1, n=4, front="Ropes", tris=216, parts={{name="Body", color="6C442D", material="Plastic", studs=true, transparency=0.0}, {name="Grooves", color="4A2C1B", material="SmoothPlastic", studs=false, transparency=0.0}, {name="Tint", color="2FE08F", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidSlab", color="6F4630", material="Plastic", studs=true, transparency=0.0}, {name="Ropes", color="D8AE82", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidCorners", color="94502C", material="Plastic", studs=false, transparency=0.0}, {name="Corners", color="94502C", material="Plastic", studs=false, transparency=0.0}}},
	{name="PROTO_Z2_Rare", short="Z2_Rare", zone=2, col=2, n=4, front="Rivets", tris=248, parts={{name="Body", color="A9683A", material="Plastic", studs=true, transparency=0.0}, {name="Grooves", color="7B4A27", material="SmoothPlastic", studs=false, transparency=0.0}, {name="Tint", color="2F9BFF", material="SmoothPlastic", studs=false, transparency=0.0}, {name="Rivets", color="C9CEDB", material="Metal", studs=false, transparency=0.0}, {name="LidShell", color="B8794A", material="Plastic", studs=true, transparency=0.0}, {name="LidPanel", color="9A6538", material="Plastic", studs=false, transparency=0.0}, {name="Ropes", color="F8CD9A", material="SmoothPlastic", studs=false, transparency=0.0}}},
	{name="PROTO_Z2_Epic", short="Z2_Epic", zone=2, col=3, n=4, front="Rivets", tris=280, parts={{name="Body", color="2A2943", material="Plastic", studs=true, transparency=0.0}, {name="Grooves", color="1B1A30", material="SmoothPlastic", studs=false, transparency=0.0}, {name="Tint", color="A855F7", material="Neon", studs=false, transparency=0.0}, {name="Corners", color="C0C4CF", material="Metal", studs=false, transparency=0.0}, {name="Rivets", color="F5B02A", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidShell", color="31304C", material="Plastic", studs=true, transparency=0.0}, {name="LidFrame", color="F9B128", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidPlate", color="F9B128", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidCrystal", color="B66BFC", material="SmoothPlastic", studs=false, transparency=0.15}, {name="Ropes", color="F8CD9A", material="SmoothPlastic", studs=false, transparency=0.0}}},
	{name="PROTO_Z3_Uncommon", short="Z3_Uncommon", zone=3, col=0, n=4, front="Bow", tris=176, parts={{name="Body", color="F4E8DA", material="Plastic", studs=true, transparency=0.0}, {name="LidShell", color="EFE0CC", material="Plastic", studs=true, transparency=0.0}, {name="Tint", color="2FE08F", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidRibbon", color="2FE08F", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidBow", color="2FE08F", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidFir", color="4F8A3F", material="SmoothPlastic", studs=false, transparency=0.0}}},
	{name="PROTO_Z3_Rare", short="Z3_Rare", zone=3, col=1, n=4, front="Rivets", tris=272, parts={{name="Body", color="C87A3E", material="Plastic", studs=true, transparency=0.0}, {name="Rivets", color="C9CEDB", material="Metal", studs=false, transparency=0.0}, {name="LidShell", color="B8794A", material="Plastic", studs=true, transparency=0.0}, {name="Tint", color="2F9BFF", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidRibbon", color="2F9BFF", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidBow", color="2F9BFF", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidFir", color="4F8A3F", material="SmoothPlastic", studs=false, transparency=0.0}}},
	{name="PROTO_Z3_Epic", short="Z3_Epic", zone=3, col=2, n=4, front="Rivets", tris=290, parts={{name="Body", color="2B2A4C", material="Plastic", studs=true, transparency=0.0}, {name="LidShell", color="31304C", material="Plastic", studs=true, transparency=0.0}, {name="Glow", color="A855F7", material="Neon", studs=false, transparency=0.0}, {name="Corners", color="C0C4CF", material="Metal", studs=false, transparency=0.0}, {name="Rivets", color="F5B02A", material="SmoothPlastic", studs=false, transparency=0.0}, {name="Tint", color="A855F7", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidRibbon", color="A855F7", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidBow", color="A855F7", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidCrystal", color="B66BFC", material="SmoothPlastic", studs=false, transparency=0.15}, {name="LidFir", color="4F8A3F", material="SmoothPlastic", studs=false, transparency=0.0}}},
	{name="PROTO_Z3_Legendary", short="Z3_Legendary", zone=3, col=3, n=4, front="Bow", tris=298, parts={{name="Body", color="2B2A4C", material="Plastic", studs=true, transparency=0.0}, {name="Frame", color="F9B128", material="SmoothPlastic", studs=false, transparency=0.0}, {name="Glow", color="FFC21A", material="Neon", studs=false, transparency=0.0}, {name="LidShell", color="31304C", material="Plastic", studs=true, transparency=0.0}, {name="LidFrame", color="F9B128", material="SmoothPlastic", studs=false, transparency=0.0}, {name="Tint", color="FFC21A", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidRibbon", color="FFC21A", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidBow", color="FFC21A", material="SmoothPlastic", studs=false, transparency=0.0}, {name="LidCrystals", color="FFD95A", material="SmoothPlastic", studs=false, transparency=0.1}, {name="LidFir", color="4F8A3F", material="SmoothPlastic", studs=false, transparency=0.0}}},
}

local function allParts(root)
	local list = {}
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then table.insert(list, d) end
	end
	return list
end

local function transformAll(list, cf) -- cf = transformation monde appliquee a toutes les pieces
	for _, p in list do p.CFrame = cf * p.CFrame end
end

local function aabb(list)
	local mn, mx = Vector3.one * 1e9, Vector3.one * -1e9
	for _, p in list do
		local h = p.Size / 2
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local w = p.CFrame:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
					mn = mn:Min(w)
					mx = mx:Max(w)
				end
			end
		end
	end
	return mn, mx
end

local report = {}
local rec = CHS:TryBeginRecording("Modele : 10 caisses de zone (PROTO_Z1 a Z3) rangees")
local ok, err = pcall(function()
	local imported = workspace:FindFirstChild(IMPORT_NAME)
	assert(imported, "Workspace." .. IMPORT_NAME .. " introuvable : importer BOX_Zones_Proto.fbx d'abord")
	local found = {}
	for _, d in imported:GetDescendants() do
		if d:IsA("MeshPart") then found[d.Name] = d end
	end
	if not MS:FindFirstChild("Studs") then
		table.insert(report, "ATTENTION : MaterialVariant Studs absent de MaterialService (la variante est posee par son nom)")
	end
	local folder = workspace:FindFirstChild(FOLDER_NAME)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = FOLDER_NAME
		folder.Parent = workspace
	end
	local missingAny = false
	for _, b in BOXES do
		local old = folder:FindFirstChild(b.name)
		if old then old:Destroy() end
		local model = Instance.new("Model")
		model.Name = b.name
		local lid = Instance.new("Model")
		lid.Name = "Lid"
		local missing = {}
		for _, p in b.parts do
			local mp = found[b.short .. "_" .. p.name]
			if not mp then
				table.insert(missing, p.name)
				continue
			end
			local isLid = p.name:sub(1, 3) == "Lid"
			mp.Name = if isLid then p.name:sub(4) else p.name
			mp.Color = Color3.fromHex(p.color)
			if p.studs then
				mp.Material = Enum.Material.Plastic
				mp.MaterialVariant = "Studs"
			else
				mp.Material = Enum.Material[p.material]
				mp.MaterialVariant = ""
			end
			mp.Transparency = p.transparency
			mp.Reflectance = if p.transparency > 0 then 0.15 else 0
			mp.Anchored = true
			mp.CanCollide = false
			mp.CanQuery = false
			mp.CanTouch = false
			mp.CastShadow = false
			pcall(function() mp.CollisionFidelity = Enum.CollisionFidelity.Box end)
			for _, c in mp:GetChildren() do
				if c:IsA("SurfaceAppearance") or c:IsA("LuaSourceContainer") then c:Destroy() end
			end
			mp.Parent = if isLid then lid else model
		end
		local body = model:FindFirstChild("Body")
		if not body then
			model:Destroy()
			lid:Destroy()
			table.insert(report, b.name .. " : Body introuvable")
			missingAny = true
			continue
		end
		if #missing > 0 then missingAny = true end
		lid.Parent = model
		local list = allParts(model)
		-- Import couche : toutes les pieces tournees ensemble, on redresse autour du centre du corps
		local rot = body.CFrame.Rotation
		if not rot:FuzzyEq(CFrame.identity, 1e-3) then
			local c = body.Position
			transformAll(list, CFrame.new(c) * rot:Inverse() * CFrame.new(-c))
			table.insert(report, b.name .. " : redresse")
		end
		-- Face avant vers -Z : la piece repere (cote -Y dans Blender) doit etre du cote Z negatif du corps
		local marker = model:FindFirstChild(b.front, true)
		if marker then
			local dz = marker.Position.Z - body.Position.Z
			if dz > 0.003 then
				local c = body.Position
				transformAll(list, CFrame.new(c) * CFrame.Angles(0, math.pi, 0) * CFrame.new(-c))
				table.insert(report, b.name .. " : tourne de 180 degres")
			elseif math.abs(dz) <= 0.003 then
				table.insert(report, b.name .. " : ATTENTION repere de face " .. b.front .. " au centre, sens non verifie")
			end
		else
			table.insert(report, b.name .. " : ATTENTION repere de face " .. b.front .. " introuvable")
		end
		-- Pivot en bas au centre : centre du corps en (0, ., 0), point le plus bas en y = 0
		local mn, mx = aabb(list)
		transformAll(list, CFrame.new(-body.Position.X, -mn.Y, -body.Position.Z))
		mn, mx = aabb(list)
		local h = body.Size.Y
		model.PrimaryPart = body
		body.PivotOffset = body.CFrame:Inverse()
		local carry = Instance.new("Attachment")
		carry.Name = "CarryAttachment"
		carry.Position = Vector3.new(0, -h / 2, 0)
		carry.Parent = body
		local label = Instance.new("Attachment")
		label.Name = "LabelPoint"
		label.Position = Vector3.new(0, math.max(h / 2 + 0.43, mx.Y - body.Position.Y + 0.25), -(body.Size.Z / 2 + 0.5))
		label.Parent = body
		local hl = Instance.new("Highlight")
		hl.Name = "OutlineHighlight"
		hl.Enabled = false
		hl.FillTransparency = 1
		hl.OutlineColor = Color3.new(0, 0, 0)
		hl.Parent = model
		model.Parent = folder
		model:PivotTo(CFrame.new(ORIGIN + Vector3.new((b.col - (b.n - 1) / 2) * SPACING_X, 0, (b.zone - 1) * SPACING_Z)))
		-- Le couvercle pivote autour du haut du corps (le code le deplace par son pivot)
		lid.WorldPivot = CFrame.new(body.Position + Vector3.new(0, h / 2, 0))
		table.insert(report, string.format("%s : %d pieces%s, %d triangles, %.2f x %.2f x %.2f", b.name, #b.parts - #missing,
			#missing > 0 and (" (MANQUE " .. table.concat(missing, ", ") .. ")") or "", b.tris, mx.X - mn.X, mx.Z - mn.Z, mx.Y - mn.Y))
	end
	if not missingAny then imported:Destroy() end
end)
if rec then
	CHS:FinishRecording(rec, if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel)
end
if not ok then error(err) end
return table.concat(report, "\n")

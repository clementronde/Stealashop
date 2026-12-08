--!nonstrict
-- box_z3_retouche_setup.luau (BOX-001, 08/12). A lancer en Edit dans la place LAB, juste apres l'arrivee du modele
-- PROTO_Z3_Retouche dans Workspace (Importateur 3D sur StealAShop-Art/Boxes/Zones/3D/Meshy_retouche/PROTO_Z3_Retouche.glb,
-- reglages par defaut, ou insert_asset de l'asset envoye par Open Cloud).
-- Range les 4 caisses creuses de la zone 3 (PROTO_Z3_Uncommon, _Rare, _Epic, _Legendary) dans Workspace/_PROTO_BOX_ZONES,
-- au contrat des colis (10.4) : Body (PrimaryPart, CarryAttachment, LabelPoint), Model Lid (pieces Lid* sans leur
-- prefixe ; la piece Lid devient Lid/Shell), Tint, Inside, OutlineHighlight eteint ; couleurs et matieres de
-- retouche.json (Body et Lid du Rare, de l'Epic et du Legendary gardent leur texture) ; tout ancre, sans collision ;
-- pivot en bas au centre, face avant vers -Z (sapins a l'arriere) ; redresse un import couche ou tourne, remet a l'echelle.
-- Rejouable (remplace les caisses du meme nom). Annulable (ChangeHistoryService). Aucun script dans les modeles,
-- rien dans ReplicatedStorage/Assets.
-- Fond de l'Epic (4E4285) et de la Legendary (575286) eclairci le 08/12 (Clement) : le bleu nuit x 0,6 se perdait dans le noir du magasin.
local CHS = game:GetService("ChangeHistoryService")

local IMPORT_NAMES = { "PROTO_Z3_Retouche" }
local FOLDER_NAME = "_PROTO_BOX_ZONES"
local ORIGIN = Vector3.new(0, 0, 0) -- bas de la premiere caisse ; a regler avant de lancer si la place LAB est occupee ici
local SPACING_X = 3

local BOXES = {
	{ rarity = "Uncommon", size = { 1.354, 1.234, 1.491 }, parts = {
		Body = { "F4E8DA", "Plastic" }, Inside = { "928B82", "Plastic" }, Lid = { "F0E2CF", "Plastic" },
		Tint = { "2FE08F", "SmoothPlastic" }, LidRibbon = { "2FE08F", "SmoothPlastic" }, LidBow = { "2FE08F", "SmoothPlastic" },
		LidFir = { "4F8A3F", "SmoothPlastic" } } },
	{ rarity = "Rare", size = { 1.37, 1.27, 1.491 }, parts = {
		Body = { nil, "Plastic" }, Inside = { "784925", "Plastic" }, Lid = { nil, "Plastic" },
		Tint = { "2F9BFF", "SmoothPlastic" }, LidRibbon = { "2F9BFF", "SmoothPlastic" }, LidBow = { "2F9BFF", "SmoothPlastic" },
		LidFir = { "4F8A3F", "SmoothPlastic" }, Bands = { "2386F0", "SmoothPlastic" }, Rivets = { "C9CEDB", "Metal" } } },
	{ rarity = "Epic", size = { 1.4, 1.29, 1.58 }, parts = {
		Body = { nil, "Plastic" }, Inside = { "4E4285", "Plastic" }, Lid = { nil, "Plastic" },
		Tint = { "A855F7", "SmoothPlastic" }, LidRibbon = { "A855F7", "SmoothPlastic" }, LidBow = { "A855F7", "SmoothPlastic" },
		LidFir = { "4F8A3F", "SmoothPlastic" }, Corners = { "C0C4CF", "Metal" }, Rivets = { "F5B02A", "SmoothPlastic" },
		Glow = { "A855F7", "Neon" }, LidCrystal = { "B66BFC", "Neon" } } },
	{ rarity = "Legendary", size = { 1.42, 1.38, 1.59 }, parts = {
		Body = { nil, "Plastic" }, Inside = { "575286", "Plastic" }, Lid = { nil, "Plastic" },
		Tint = { "FFC21A", "SmoothPlastic" }, LidRibbon = { "FFC21A", "SmoothPlastic" }, LidBow = { "FFC21A", "SmoothPlastic" },
		LidFir = { "4F8A3F", "SmoothPlastic" }, Frame = { "F9B128", "SmoothPlastic" }, Glow = { "FFC21A", "Neon" },
		LidCrystals = { "FFD95A", "Neon" } } },
}

local function meshParts(root)
	local list = {}
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then table.insert(list, d) end
	end
	return list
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

local function transformAll(list, cf)
	for _, p in list do p.CFrame = cf * p.CFrame end
end

-- Le noeud du GLB d'une caisse : le Model (ou Folder) qui porte son nom, sinon le parent commun de son Body.
local function findCrateRoot(imported, rarity)
	local wanted = "PROTO_Z3_" .. rarity
	for _, d in imported:GetDescendants() do
		if d.Name == wanted and (d:IsA("Model") or d:IsA("Folder")) then return d end
	end
	return nil
end

local report = {}
local rec = CHS:TryBeginRecording("Modele : 4 caisses creuses de la zone 3 (retouche Meshy) rangees")
local ok, err = pcall(function()
	local imported
	for _, n in IMPORT_NAMES do
		imported = imported or workspace:FindFirstChild(n)
	end
	assert(imported, "Workspace.PROTO_Z3_Retouche introuvable : importer PROTO_Z3_Retouche.glb d'abord")

	local folder = workspace:FindFirstChild(FOLDER_NAME)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = FOLDER_NAME
		folder.Parent = workspace
	end

	for i, spec in BOXES do
		local name = "PROTO_Z3_" .. spec.rarity
		local src = findCrateRoot(imported, spec.rarity)
		assert(src, name .. " absent de l'import")
		local found = {}
		for _, d in src:GetDescendants() do
			if d:IsA("BasePart") then
				local key = d.Name:gsub("_mesh$", ""):gsub("^" .. spec.rarity .. "_", "")
				found[key] = d
			end
		end
		for key in spec.parts do
			assert(found[key], name .. " : piece " .. key .. " absente")
		end
		local old = folder:FindFirstChild(name)
		if old then old:Destroy() end

		local model = Instance.new("Model")
		model.Name = name
		local lid = Instance.new("Model")
		lid.Name = "Lid"
		lid.Parent = model
		local list = {}
		for key, d in found do
			local look = spec.parts[key]
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CastShadow = true
			pcall(function() d.CollisionFidelity = Enum.CollisionFidelity.Box end)
			if look then
				if look[1] then
					d.Color = Color3.fromHex(look[1])
					if d:IsA("MeshPart") then d.TextureID = "" end
					local sa = d:FindFirstChildWhichIsA("SurfaceAppearance")
					if sa then sa:Destroy() end
				end
				d.Material = Enum.Material[look[2]]
			end
			if key == "Lid" then
				d.Name = "Shell"
				d.Parent = lid
			elseif key:sub(1, 3) == "Lid" then
				d.Name = key:sub(4)
				d.Parent = lid
			else
				d.Name = key
				d.Parent = model
			end
			table.insert(list, d)
		end

		-- Redresser : le Body doit avoir son haut vers +Y (un import couche arrive a 90 degres).
		local body = model:FindFirstChild("Body")
		local mn, mx = aabb(list)
		local dims = mx - mn
		local want = Vector3.new(spec.size[1], spec.size[3], spec.size[2])
		if math.abs(dims.Y - want.Y) > 0.05 and (math.abs(dims.Z - want.Y) < 0.05 or math.abs(dims.X - want.Y) < 0.05) then
			local axis = math.abs(dims.Z - want.Y) < 0.05 and Vector3.xAxis or Vector3.zAxis
			local c = (mn + mx) / 2
			transformAll(list, CFrame.new(c) * CFrame.fromAxisAngle(axis, math.rad(-90)) * CFrame.new(-c))
			mn, mx = aabb(list)
			local shell = lid:FindFirstChild("Shell")
			if shell and shell.Position.Y < body.Position.Y then
				transformAll(list, CFrame.new((mn + mx) / 2) * CFrame.fromAxisAngle(axis, math.pi) * CFrame.new(-(mn + mx) / 2))
				mn, mx = aabb(list)
			end
		end
		-- Echelle : hauteur mesuree contre retouche.json.
		local factor = want.Y / (mx.Y - mn.Y)
		if math.abs(factor - 1) > 0.01 then
			local c = Vector3.new((mn.X + mx.X) / 2, mn.Y, (mn.Z + mx.Z) / 2)
			for _, p in list do
				p.Size = p.Size * factor
				p.CFrame = CFrame.new(c + (p.Position - c) * factor) * p.CFrame.Rotation
			end
			mn, mx = aabb(list)
		end
		-- Face avant vers -Z : les sapins (Lid/Fir) sont a l'arriere, donc vers +Z.
		local fir = model.Lid:FindFirstChild("Fir")
		local centre = (mn + mx) / 2
		local back = fir.Position - centre
		back = Vector3.new(back.X, 0, back.Z)
		if back.Magnitude > 0.01 then
			local yaw = math.atan2(back.X, back.Z) -- angle de la direction arriere depuis +Z
			transformAll(list, CFrame.new(centre) * CFrame.Angles(0, -yaw, 0) * CFrame.new(-centre))
			mn, mx = aabb(list)
		end
		-- Pose : rangee le long de +X, bas sur ORIGIN.Y.
		local bottomCentre = Vector3.new((mn.X + mx.X) / 2, mn.Y, (mn.Z + mx.Z) / 2)
		local target = ORIGIN + Vector3.new((i - 1) * SPACING_X, 0, 0)
		transformAll(list, CFrame.new(target - bottomCentre))
		mn, mx = aabb(list)

		model.PrimaryPart = body
		-- Avec un PrimaryPart, le pivot du modele est celui du Body : WorldPivot ne sert pas, il faut PivotOffset.
		body.PivotOffset = body.CFrame:ToObjectSpace(CFrame.new(target))
		local carry = Instance.new("Attachment")
		carry.Name = "CarryAttachment"
		carry.Parent = body
		carry.WorldCFrame = CFrame.new(target + Vector3.new(0, (mx.Y - mn.Y) / 2, 0))
		local label = Instance.new("Attachment")
		label.Name = "LabelPoint"
		label.Parent = body
		label.WorldCFrame = CFrame.new(target + Vector3.new(0, (mx.Y - mn.Y) + 0.6, 0))
		lid.WorldPivot = CFrame.new(Vector3.new(target.X, model.Lid.Shell.Position.Y - model.Lid.Shell.Size.Y / 2, target.Z + (mx.Z - mn.Z) / 2))
		local hl = Instance.new("Highlight")
		hl.Name = "OutlineHighlight"
		hl.Enabled = false
		hl.Parent = model
		model:SetAttribute("Zone", 3)
		model:SetAttribute("Rarity", spec.rarity)
		model.Parent = folder

		local d = mx - mn
		table.insert(report, string.format("%s : %.3f x %.3f x %.3f (attendu %.3f x %.3f x %.3f), UpVector Body %s, %d pieces",
			name, d.X, d.Z, d.Y, spec.size[1], spec.size[2], spec.size[3], tostring(body.CFrame.UpVector), #list))
	end
	imported:Destroy()
end)
if rec then
	CHS:FinishRecording(rec, ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel)
end
if not ok then
	warn("[box_z3_retouche_setup] " .. tostring(err))
	return "ERREUR : " .. tostring(err)
end
for _, line in report do print("[box_z3_retouche_setup] " .. line) end
return report

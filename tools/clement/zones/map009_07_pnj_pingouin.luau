--!nocheck
-- MAP-009, script 07 : le pingouin de Noel (NPC_Penguin) pose en figurant dans la zone 3 du DEV (map-zones, 08/12).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, APRES le script 06 (il utilise le meme dossier Figurants).
-- Methode LAB -> DEV sans serialisation : le pingouin du LAB (OBJ-011) est reconstruit dans le DEV avec les 13 MeshId deja publies de ses pieces
-- (AssetService:CreateMeshPartAsync), puis le meme montage que tools/clement/pnj/pingouin_rig_build.luau (etape 3) : HumanoidRootPart, Humanoid R15 + Animator,
-- 6 Motor6D aux pivots du JSON, WeldConstraint pour les 7 autres pieces, attachments WitnessHead et FlashPoint, dossier Animations (Idle, Walk, AnimationId vide :
-- rien n'est publie, comme pour les lutins). Les donnees PIECES et GROUPS sont copiees telles quelles de ce script. Aucun script, aucun Highlight, aucun tag.
-- Construit dans un dossier temporaire loin de la map (_MAP009_PNJ_TMP_PINGOUIN), pose sur un point de trajet de _PROTO_ZONE3_NOEL/Trajets/Passants
-- (marqueurs N3 et S3, puis tous les autres), hors de la voie libre et du couloir des vitres (centre x 3195), ancre, puis le dossier temporaire est supprime.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-08_MAP009_pnj_pingouin (Figurants s'il existe). Un second lancement ne fait rien (attribut MAP009_Z3_PINGOUIN).
-- Si CreateMeshPartAsync refuse un MeshId (droits du groupe), le script s'arrete avant de poser quoi que ce soit et le dit.

local DEV_PLACE_ID = 131580149465482
local DATE = "2026-12-08"
local FOLDER_NAME = "_MAP009_PNJ_TMP_PINGOUIN"
local ORIGIN = Vector3.new(-4000, 500, 1900)
local HRP_SIZE = Vector3.new(1.6, 1.4, 1.4)
local HRP_CENTER = Vector3.new(0, 0.9, 0)
local HIP_HEIGHT = 0.2
local WITNESS_HEAD_WORLD = Vector3.new(0, 2.75, 0)
local FLASH_POINT_WORLD = Vector3.new(0.7851, 0.55139, -0.38569)
local EXPECTED_BOX = Vector3.new(2.12148, 2.4, 1.80548)

local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local AssetService = game:GetService("AssetService")

local out = {}
local function note(s) table.insert(out, s) end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function V(t) return Vector3.new(t[1], t[2], t[3]) end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 07] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild("_PROTO_ZONE3_NOEL")
if not (pilote and pilote:FindFirstChild("Trajets")) then
	note("[MAP009 07] ARRET : pilote de la zone 3 (ou son dossier Trajets) introuvable. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute("MAP009_Z3_PINGOUIN") then
	note("[MAP009 07] deja fait (attribut MAP009_Z3_PINGOUIN) : rien a faire.")
	return fin()
end

-- ------------------------------------------------------------------ donnees (copiees de pingouin_rig_build.luau)
local PIECES = {
	{ name = "Body", group = "Body", master = true, hex = "333040", center = {0,0.745,0.05154}, size = {1.58,1.35,1.45692}, tris = 78 },
	{ name = "Body_White", group = "Body", master = false, hex = "F0E7E5", center = {0,0.775,-0.6075}, size = {1.2,1.29,0.345}, tris = 26 },
	{ name = "Scarf_Red", group = "Body", master = false, hex = "D4352F", center = {0,1.01321,-0.04605}, size = {1.7,1.12643,1.80306}, tris = 172 },
	{ name = "Scarf_Cream", group = "Body", master = false, hex = "FEE5BB", center = {-0.38404,0.865,-0.85985}, size = {0.52343,0.35,0.15121}, tris = 32 },
	{ name = "Head", group = "Head", master = true, hex = "333040", center = {0,1.76,0}, size = {1.44,1.28,1.44}, tris = 101 },
	{ name = "Head_White", group = "Head", master = false, hex = "F0E7E5", center = {0,1.575,-0.5825}, size = {1.2,0.91,0.275}, tris = 77 },
	{ name = "Head_Eyes", group = "Head", master = false, hex = "1E1C26", center = {0,1.775,-0.7425}, size = {0.66,0.25,0.045}, tris = 50 },
	{ name = "Head_EyeShine", group = "Head", master = false, hex = "FFFFFF", center = {0,1.835,-0.775}, size = {0.58,0.09,0.02}, tris = 20 },
	{ name = "Head_Beak", group = "Head", master = false, hex = "FE8F1C", center = {0,1.635,-0.835}, size = {0.34,0.23,0.23}, tris = 38 },
	{ name = "FlipperLeft", group = "FlipperLeft", master = true, hex = "333040", center = {-0.7851,0.92139,0}, size = {0.55127,0.91415,0.53138}, tris = 70 },
	{ name = "FlipperRight", group = "FlipperRight", master = true, hex = "333040", center = {0.7851,0.92139,0}, size = {0.55127,0.91415,0.53138}, tris = 70 },
	{ name = "FootLeft", group = "FootLeft", master = true, hex = "FE8F1C", center = {-0.36,0.11,-0.3}, size = {0.6,0.22,0.92}, tris = 60 },
	{ name = "FootRight", group = "FootRight", master = true, hex = "FE8F1C", center = {0.36,0.11,-0.3}, size = {0.6,0.22,0.92}, tris = 60 },
}
local GROUP_ORDER = { "Body", "Head", "FlipperLeft", "FlipperRight", "FootLeft", "FootRight" }
local GROUPS = {
	Body = { parent = "HumanoidRootPart", joint = "RootJoint", pivot = {0,0.07,0} },
	Head = { parent = "Body", joint = "Neck", pivot = {0,1.33,0} },
	FlipperLeft = { parent = "Body", joint = "ShoulderLeft", pivot = {-0.68,1.2,0} },
	FlipperRight = { parent = "Body", joint = "ShoulderRight", pivot = {0.68,1.2,0} },
	FootLeft = { parent = "HumanoidRootPart", joint = "HipLeft", pivot = {-0.36,0.22,0.16} },
	FootRight = { parent = "HumanoidRootPart", joint = "HipRight", pivot = {0.36,0.22,0.16} },
}
-- Transform du Motor6D de chaque groupe a chaque cle : decalage du noeud par rapport a son repos (translation, quaternion x y z w).
local MESH_IDS = {
	Body = "rbxassetid://92428066720682",
	Body_White = "rbxassetid://82985810666319",
	Scarf_Red = "rbxassetid://128334896707454",
	Scarf_Cream = "rbxassetid://128065391934379",
	Head = "rbxassetid://133408385418145",
	Head_White = "rbxassetid://97787703816006",
	Head_Eyes = "rbxassetid://126192259421304",
	Head_EyeShine = "rbxassetid://103833679678570",
	Head_Beak = "rbxassetid://121214609089919",
	FlipperLeft = "rbxassetid://139927132881036",
	FlipperRight = "rbxassetid://87493143959094",
	FootLeft = "rbxassetid://87166466805744",
	FootRight = "rbxassetid://89717371535046",
}

-- ------------------------------------------------------------------ 1. les 13 MeshParts, avant toute modification de la map
local meshParts = {}
local function makeMesh(uri)
	local ok, res = pcall(function() return AssetService:CreateMeshPartAsync(Content.fromUri(uri)) end)
	if ok and res then return res end
	local ok2, res2 = pcall(function() return AssetService:CreateMeshPartAsync(uri) end)
	if ok2 and res2 then return res2 end
	return nil, tostring(res)
end
local ratioSum, jsonSum = 0, 0
for _, pc in PIECES do
	local mp, why = makeMesh(MESH_IDS[pc.name])
	if not mp then
		for _, m in meshParts do m:Destroy() end
		note(("[MAP009 07] ARRET : CreateMeshPartAsync a refuse %s (%s) : %s. Rien n'a ete touche."):format(pc.name, MESH_IDS[pc.name], tostring(why)))
		return fin()
	end
	meshParts[pc.name] = mp
	ratioSum += mp.Size.X + mp.Size.Y + mp.Size.Z
	jsonSum += pc.size[1] + pc.size[2] + pc.size[3]
end
note(("[MAP009 07] 13 MeshParts crees ; rapport de taille natif / JSON : %.4f (1 attendu ; la taille du JSON est de toute facon imposee)."):format(ratioSum / jsonSum))

CS:SetWaypoint("map009_07 debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local figFolder = pilote:FindFirstChild("Figurants")
if figFolder then
	local bname = DATE .. "_MAP009_pnj_pingouin"
	local nm, k = bname, 1
	while mb:FindFirstChild(nm) do k += 1; nm = bname .. "_" .. k end
	local bk = figFolder:Clone()
	bk.Name = nm
	bk.Parent = mb
	note(("sauvegarde de Figurants : ServerStorage/MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))
else
	figFolder = Instance.new("Folder")
	figFolder.Name = "Figurants"
	figFolder.Parent = pilote
	note("dossier Figurants cree (rien a sauvegarder).")
end
local old = workspace:FindFirstChild(FOLDER_NAME)
if old then old:Destroy() end
local tmp = Instance.new("Folder")
tmp.Name = FOLDER_NAME
tmp.Parent = workspace

-- ------------------------------------------------------------------ 2. montage (etape 3 de pingouin_rig_build.luau, PLACE = ORIGIN)
local PLACE = ORIGIN
local model = Instance.new("Model")
model.Name = "NPC_Penguin"
local parts = {}
for _, pc in PIECES do
	local p = meshParts[pc.name]
	p.Name = pc.name
	p.Size = V(pc.size)
	p.CFrame = CFrame.new(PLACE + V(pc.center))
	p.Anchored = false
	p.Massless = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = true
	p.Color = Color3.fromHex(pc.hex)
	p.Material = Enum.Material.SmoothPlastic
	p.TextureID = ""
	p.CollisionFidelity = Enum.CollisionFidelity.Box
	p.Parent = model
	parts[pc.name] = p
end
local hrp = Instance.new("Part")
hrp.Name = "HumanoidRootPart"
hrp.Size = HRP_SIZE
hrp.CFrame = CFrame.new(PLACE + HRP_CENTER)
hrp.Transparency = 1
hrp.Anchored = false
hrp.CanCollide = true
hrp.Massless = false
hrp.Parent = model
parts.HumanoidRootPart = hrp
model.PrimaryPart = hrp

local hum = Instance.new("Humanoid")
hum.RigType = Enum.HumanoidRigType.R15
hum.AutomaticScalingEnabled = false
hum.RequiresNeck = false
hum.BreakJointsOnDeath = false
hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
hum.HipHeight = HIP_HEIGHT
hum.Parent = model
local animator = Instance.new("Animator")
animator.Parent = hum
model.Parent = tmp

for _, g in GROUP_ORDER do
	local info = GROUPS[g]
	local part0, part1 = parts[info.parent], parts[g]
	local pivot = CFrame.new(PLACE + V(info.pivot))
	local m = Instance.new("Motor6D")
	m.Name = info.joint
	m.Part0, m.Part1 = part0, part1
	m.C0 = part0.CFrame:ToObjectSpace(pivot)
	m.C1 = part1.CFrame:ToObjectSpace(pivot)
	m.Parent = part1
end
local welds = 0
for _, pc in PIECES do
	if not pc.master then
		local w = Instance.new("WeldConstraint")
		w.Name = "Soudure_" .. pc.group
		w.Part0 = parts[pc.group]
		w.Part1 = parts[pc.name]
		w.Parent = parts[pc.name]
		welds += 1
	end
end
local wh = Instance.new("Attachment")
wh.Name = "WitnessHead"
wh.CFrame = CFrame.new(parts.Head.CFrame:PointToObjectSpace(PLACE + WITNESS_HEAD_WORLD))
wh.Parent = parts.Head
local fp = Instance.new("Attachment")
fp.Name = "FlashPoint"
fp.CFrame = CFrame.new(parts.FlipperRight.CFrame:PointToObjectSpace(PLACE + FLASH_POINT_WORLD))
fp.Parent = parts.FlipperRight
local af = Instance.new("Folder")
af.Name = "Animations"
for _, an in { "Idle", "Walk" } do
	local a = Instance.new("Animation")
	a.Name = an
	a.AnimationId = ""
	a.Parent = af
end
af.Parent = model
local feetLo = math.huge
for _, n in { "FootLeft", "FootRight" } do
	local p = parts[n]
	feetLo = math.min(feetLo, p.Position.Y - p.Size.Y / 2)
end
local hipReal = (hrp.Position.Y - hrp.Size.Y / 2) - feetLo
if math.abs(hipReal - hum.HipHeight) > 0.005 then hum.HipHeight = hipReal end

local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
for _, pc in PIECES do
	local p = parts[pc.name]
	lo = Vector3.new(math.min(lo.X, p.Position.X - p.Size.X / 2), math.min(lo.Y, p.Position.Y - p.Size.Y / 2), math.min(lo.Z, p.Position.Z - p.Size.Z / 2))
	hi = Vector3.new(math.max(hi.X, p.Position.X + p.Size.X / 2), math.max(hi.Y, p.Position.Y + p.Size.Y / 2), math.max(hi.Z, p.Position.Z + p.Size.Z / 2))
end
local size = hi - lo
note(("pingouin monte : %.3f x %.3f x %.3f studs (attendu %.3f x %.3f x %.3f), %d soudures, HipHeight %.3f."):format(
	size.X, size.Y, size.Z, EXPECTED_BOX.X, EXPECTED_BOX.Y, EXPECTED_BOX.Z, welds, hum.HipHeight))
if math.abs(size.X - EXPECTED_BOX.X) > 0.05 or math.abs(size.Y - EXPECTED_BOX.Y) > 0.05 or math.abs(size.Z - EXPECTED_BOX.Z) > 0.05 then
	note("ECART : la taille sort de 0,05 stud autour de l'attendu (maillage natif different du JSON ?).")
end

-- ------------------------------------------------------------------ 3. pose dans la zone 3

-- ---------------------------------------------------------------- pose des figurants (bloc commun aux scripts PNJ de MAP-009)
-- Un figurant : ancre, sans script, sans collision, pieds sur le sol du pilote, hors de la voie libre (|z| < 12 : l'axe de la chaussee),
-- hors du couloir des vitres (12 studs libres + demi-largeur de la vitre = 53,5 studs de chaque cote de leur centre, pour |z| > 20),
-- jamais dans une piece existante (emprise de 4,4 x 4,4 sur 5,4 de haut), jamais sur l'eau.
local WINDOWS_X = { 3195 }
local CORRIDOR = 53.5
local function yRange(p)
	local _, y, _, r00, r01, r02, r10, r11, r12 = p.CFrame:GetComponents()
	local s = p.Size
	local hy = (math.abs(r10) * s.X + math.abs(r11) * s.Y + math.abs(r12) * s.Z) / 2
	return y - hy, y + hy
end
local function lowestY(model)
	local low = math.huge
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Transparency < 0.95 then
			local h = p.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local y = p.CFrame:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz)).Y
						if y < low then low = y end
					end
				end
			end
		end
	end
	return low
end
local function finalizeFig(model)
	for _, d in model:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Highlight") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
		end
	end
	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	end
end
local function tryPlace(model, x, z, facing)
	if math.abs(z) < 12 then return false, "axe de la chaussee" end
	for _, wx in WINDOWS_X do
		if math.abs(x - wx) <= CORRIDOR and math.abs(z) > 20 then return false, "couloir d'une vitre" end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { tmp }
	local r = workspace:Raycast(Vector3.new(x, 8, z), Vector3.new(0, -16, 0), params)
	if not r or not r.Instance:IsDescendantOf(pilote) or r.Instance:IsDescendantOf(figFolder) then return false, "pas de sol du pilote" end
	if r.Normal.Y < 0.95 or r.Material == Enum.Material.Water or r.Instance.Name:match("^Eau") or r.Instance.Name:match("^Fond_Bassin") then return false, "sol non plat ou eau" end
	local gy = r.Position.Y
	local ovp = OverlapParams.new()
	ovp.FilterType = Enum.RaycastFilterType.Exclude
	ovp.FilterDescendantsInstances = { tmp }
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(x, gy + 2.7, z), Vector3.new(4.4, 5.4, 4.4), ovp) do
		if p.Transparency < 0.95 then
			local lo, hi = yRange(p)
			if hi > gy + 0.4 and lo < gy + 5.4 then return false, "occupe par " .. p:GetFullName() end
		end
	end
	model:PivotTo(CFrame.lookAt(Vector3.new(x, gy, z), Vector3.new(x, gy, z) + facing))
	local low = lowestY(model)
	model:PivotTo(model:GetPivot() + Vector3.new(0, gy - low, 0))
	finalizeFig(model)
	model.Parent = figFolder
	return true, gy
end
local function placeFirst(model, cands, label)
	local why = {}
	for _, c in cands do
		local ok, info = tryPlace(model, c[1], c[2], c[3] or Vector3.xAxis)
		if ok then
			local hrp = model:FindFirstChild("HumanoidRootPart")
			note(("   %s pose a x %.1f, z %.1f (sol y %.2f, pieds a %+.3f du sol), face vers %s, ancre."):format(label, c[1], c[2], info, lowestY(model) - info, tostring(c[3] or Vector3.xAxis)))
			return true
		end
		why[#why + 1] = ("(%.0f, %.0f) %s"):format(c[1], c[2], tostring(info))
	end
	note(("   %s : NON POSE, %d candidat(s) refuse(s) : %s"):format(label, #cands, table.concat(why, " ; ", 1, math.min(5, #why))))
	model:Destroy()
	return false
end
-- candidats pris sur les trajets deja marques (Trajets/Passants), tries du plus proche au plus loin du centre des vitres
local function markerCands(prefixes, centerX)
	local list, seen = {}, {}
	local tr = pilote:FindFirstChild("Trajets")
	local folder = tr and tr:FindFirstChild("Passants")
	if folder then
		for _, m in folder:GetChildren() do
			local pre = m.Name:match("^(Passant_[NS]%d)_%d+$")
			if pre and table.find(prefixes, pre) and m:IsA("BasePart") then
				local x, z = m.Position.X, m.Position.Z
				local key = math.floor(x / 2) .. "_" .. math.floor(z / 2)
				if not seen[key] then
					seen[key] = true
					list[#list + 1] = { x, z, Vector3.new(x < centerX and 1 or -1, 0, 0) }
				end
			end
		end
	end
	table.sort(list, function(a, b) return math.abs(a[1] - centerX) < math.abs(b[1] - centerX) end)
	return list
end

note("[MAP009 07] figurant de la zone 3 (pingouin) :")
local ALL = { "Passant_N1", "Passant_S1", "Passant_N2", "Passant_S2", "Passant_N3", "Passant_S3" }
local cands = markerCands({ "Passant_N3", "Passant_S3" }, 3195)
for _, c in markerCands(ALL, 3195) do cands[#cands + 1] = c end
placeFirst(model, cands, "NPC_Penguin")
tmp:Destroy()
local nFig, nScript, nHl, nUnanch = 0, 0, 0, 0
for _, m in figFolder:GetChildren() do
	nFig += 1
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") then nScript += 1 end
		if d:IsA("Highlight") then nHl += 1 end
		if d:IsA("BasePart") and not d.Anchored then nUnanch += 1 end
	end
end
note(("[MAP009 07] fait : %d figurant(s) dans _PROTO_ZONE3_NOEL/Figurants ; scripts %d, Highlight %d, pieces non ancrees %d (doivent etre 0)."):format(nFig, nScript, nHl, nUnanch))
pilote:SetAttribute("MAP009_Z3_PINGOUIN", true)
CS:SetWaypoint("map009_07 fin")
return fin()

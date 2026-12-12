--!nonstrict
-- assembler_caisses_zones.luau (BOX-001, 11/12). Range les colis par zone BOX_Z<n>_<Rareté> (20 colis, zones 1 à 6) dans
-- ReplicatedStorage/Assets/Boxes. A lancer en Edit, par l'exécutant Studio, APRES le oui de Clément et la réponse de Cantin
-- (liaison : le jeu prend BOX_Z<n>_<Rareté> s'il existe, sinon BOX_<Rareté>). DRY_RUN = true : ne fait que lister ce qui serait posé.
--
-- Entrée : les ID des GLB publiés par tools/clement/publier_caisses_zones.ps1 (bloc IDS_ZONES ci-dessous, rempli par ce script
-- de publication ; un colis sans ID est ignoré). Chaque GLB (StealAShop-Art/Boxes/Zones/3D/Meshy_lot1/GLB) arrive avec :
-- Body, Inside, Tint (+ Lid, LidTint, LidBow, LidFir, Bands, Rivets, Gem, Posts, Rope, Stone, LidStone, Straps, Handles, LidGem... pour les pièces du couvercle et du décor) et un
-- triangle FrontMarker (face avant, retiré ici).
-- Au contrat des colis (10.4) : Body (PrimaryPart, CarryAttachment, LabelPoint), Model Lid (pièces Lid* sans leur préfixe ;
-- la pièce Lid devient Lid/Shell ; LidTint devient Lid/Ribbon, jamais Lid/Tint), Tint (couleur plate, recolorée par le code selon la rareté), Inside, OutlineHighlight éteint.
-- Tout ancré, sans collision, CollisionFidelity Box, DoubleSided (corps creux : pas de transparence par l'arrière des parois).
-- Pivot en bas au centre, face avant vers -Z, taille remise à celle de mesures_lot1.json. Aucun script dans les modèles.
-- Si un colis du même nom existe déjà dans Assets/Boxes, il est déplacé dans ServerStorage/MapBackups/BOX_ZONES_<date> (jamais
-- supprimé) ; les BOX_<Rareté> sans zone ne sont jamais touchés. Rejouable, annulable (ChangeHistoryService).
local CHS = game:GetService("ChangeHistoryService")
local InsertService = game:GetService("InsertService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")

local DRY_RUN = true -- passer à false SEULEMENT après le oui de Clément
local ONLY = {} -- ex. { "BOX_Z3_Common" } pour un colis seul ; vide = tous ceux qui ont un ID
-- true : ne repose rien ; renomme seulement Lid/Tint en Lid/Ribbon sur les BOX_Z<n>_* déjà dans Assets/Boxes (le seul Tint d'un
-- colis est celui du corps, que le code recolore ; le ContractChecker rougit deux Tint). Sans effet si DRY_RUN = true (liste seulement).
local RENOMMER_SEULEMENT = false

-- MAP-032 (12/12, retours de Clement : « revoir la taille des caisses »). Taille des colis de zone, a une echelle de R15 (5 studs).
-- SCALE : facteur applique a chaque colis BOX_Z<n>_<Rarete> (Model:ScaleTo autour du pivot, bas au centre : le colis reste pose sur son ShelfSlot ;
-- le pivot du couvercle est recalcule). 1 = comme avant (rien ne change tant qu'on n'y touche pas). Un nombre pour toutes les zones, ou une table par zone.
-- PROPOSE (mesures dans docs/claude/taches/MAP-032.md) : SCALE = { [1] = 2.6, [2] = 2.4, [3] = 1.9, [4] = 2.2, [5] = 1.9, [6] = 1.7 }
-- (colis de 2,1 a 3,5 studs de haut, 2,2 a 4,4 de large, 2,3 a 3,4 de profondeur ; unique : 2.2). Attribut BoxScale pose sur le modele.
local SCALE = 1
-- true : ne repose rien (pas de LoadAsset) ; remet seulement a l'echelle SCALE les BOX_Z<n>_* deja dans Assets/Boxes. Idempotent : ScaleTo prend une
-- echelle absolue (relancer ne cumule pas). DRY_RUN = true liste : echelle actuelle -> cible, taille actuelle -> taille prevue.
local ECHELLE_SEULEMENT = false
-- Meme chose pour les BOX_<Rarete> de repli (1,6 x 1,1, prises quand un BOX_Z<n>_<Rarete> manque) ; 1 = on n'y touche pas. Un nombre, ou une table
-- { defaut = 2.0, BOX_Divine = 1.6 } (cle = nom du colis ; BOX_Divine a des ailes de 3,15 de large a l'echelle 1 : a 2.0 il faisait 6,3, a 1.6 il fait 5,0
-- pour un corps de 3,3 x 2,2, l'echelle des autres colis).
-- LOT DU 12/12 APRES RETOURS : SCALE = { [1]=2.2, [2]=2.4, [3]=1.9, [4]=2.2, [5]=1.9, [6]=1.7 } (zone 1 baissee de 2.6 a 2.2 : etagere de 3 studs de profondeur),
-- SCALE_REPLI = { defaut = 2.0, BOX_Divine = 1.6 }.
local SCALE_REPLI = 1

-- IDS_ZONES_DEBUT
local IDS = {
	BOX_Z1_Common = 88196858449462,
	BOX_Z1_Rare = 101350289228139,
	BOX_Z2_Common = 135169279835230,
	BOX_Z2_Rare = 122092530416230,
	BOX_Z2_Uncommon = 98247942681528,
	BOX_Z3_Common = 89210856182745,
	BOX_Z3_Rare = 83576964690559,
	BOX_Z3_Uncommon = 79898243174819,
	BOX_Z4_Common = 86279618733213,
	BOX_Z4_Epic = 89675127594863,
	BOX_Z4_Rare = 86039506217649,
	BOX_Z4_Uncommon = 122234093123020,
	BOX_Z5_Epic = 98994085139549,
	BOX_Z5_Legendary = 92613862764806,
	BOX_Z5_Rare = 133254886619148,
	BOX_Z5_Uncommon = 88847426716857,
	BOX_Z6_Epic = 87796677130704,
	BOX_Z6_Legendary = 136666140383169,
	BOX_Z6_Mythic = 130303454981053,
	BOX_Z6_Rare = 130188752780904,
}
-- IDS_ZONES_FIN

-- size = largeur X, profondeur, hauteur (studs, mesurés dans Blender) ; flat = pièces en couleur plate (sinon la texture du GLB reste).
local SPECS = {
	Z1_Common = { zone = 1, rarity = "Common", size = { 1.647, 1.165, 0.957 }, flat = { Tint = "B0B7C3", Inside = "5C3D21" } },
	Z1_Rare = { zone = 1, rarity = "Rare", size = { 1.46, 1.316, 1.04 }, flat = { Tint = "2F9BFF", LidTint = "2F9BFF", Rivets = "C9CEDB", LidRivets = "C9CEDB", Gem = "2386F0", Inside = "784925" } },
	Z2_Common = { zone = 2, rarity = "Common", size = { 1.594, 1.165, 0.972 }, flat = { Tint = "B0B7C3", Inside = "675137" } },
	Z2_Rare = { zone = 2, rarity = "Rare", size = { 1.829, 1.255, 1.124 }, flat = { Tint = "2F9BFF", Inside = "705639" } },
	Z2_Uncommon = { zone = 2, rarity = "Uncommon", size = { 1.846, 1.24, 1.184 }, flat = { Tint = "2FE08F", Inside = "6C533F" } },
	Z3_Common = { zone = 3, rarity = "Common", size = { 1.354, 1.246, 1.392 }, flat = { Body = "F2E8DA", Lid = "F6EEDF", Tint = "A9B3CC", LidTint = "A9B3CC", LidBow = "A9B3CC", Inside = "928B82" } },
	Z3_Rare = { zone = 3, rarity = "Rare", size = { 1.37, 1.282, 1.35 }, flat = { Bands = "2386F0", Rivets = "C9CEDB", Tint = "2F9BFF", LidTint = "2F9BFF", LidBow = "2F9BFF", LidFir = "4F8A3F", Inside = "784925" } },
	Z3_Uncommon = { zone = 3, rarity = "Uncommon", size = { 1.354, 1.246, 1.376 }, flat = { Body = "F4E8DA", Lid = "F0E2CF", Tint = "2FE08F", LidTint = "2FE08F", LidBow = "2FE08F", LidFir = "4F8A3F", Inside = "928B82" } },
	Z4_Common = { zone = 4, rarity = "Common", size = { 1.73, 1.336, 1.02 }, flat = { Posts = "7A4A26", Rope = "D8B67A", Tint = "B0B7C3", Handles = "F1E3C8", Inside = "6B4424" } },
	Z4_Epic = { zone = 4, rarity = "Epic", size = { 1.657, 1.28, 1.597 }, flat = { Tint = "A855F7", Inside = "584231" } },
	Z4_Rare = { zone = 4, rarity = "Rare", size = { 1.78, 1.375, 1.08 }, flat = { Tint = "2F9BFF", Gem = "F5A623", Stone = "A9AAB0", Handles = "F1E3C8", Inside = "4A2E18" } },
	Z4_Uncommon = { zone = 4, rarity = "Uncommon", size = { 1.83, 1.3, 1.15 }, flat = { Stone = "A9AAB0", LidStone = "A9AAB0", Straps = "8E2F26", Tint = "2FE08F", Handles = "F1E3C8", Inside = "3A2414" } },
	Z5_Epic = { zone = 5, rarity = "Epic", size = { 1.55, 1.3, 1.575 }, flat = { Tint = "A855F7", Inside = "473F3D" } },
	Z5_Legendary = { zone = 5, rarity = "Legendary", size = { 1.515, 1.3, 1.648 }, flat = { Tint = "FFC21A", Inside = "573E1D" } },
	Z5_Rare = { zone = 5, rarity = "Rare", size = { 1.83, 1.332, 1.12 }, flat = { Lid = "C9CEDA", Tint = "2F9BFF", LidTint = "2F9BFF", Rivets = "F5F7FA", LidGem = "2F9BFF", Handles = "F1E3C8", Inside = "6B7080" } },
	Z5_Uncommon = { zone = 5, rarity = "Uncommon", size = { 1.628, 1.28, 1.507 }, flat = { Tint = "2FE08F", Inside = "413C38" } },
	Z6_Epic = { zone = 6, rarity = "Epic", size = { 1.406, 1.32, 1.526 }, flat = { Tint = "A855F7", Inside = "604F36" } },
	Z6_Legendary = { zone = 6, rarity = "Legendary", size = { 1.373, 1.32, 1.688 }, flat = { Tint = "FFC21A", Inside = "674910" } },
	Z6_Mythic = { zone = 6, rarity = "Mythic", size = { 1.483, 1.34, 1.847 }, flat = { Tint = "FF4D5A", Inside = "593D16" } },
	Z6_Rare = { zone = 6, rarity = "Rare", size = { 1.292, 1.3, 1.402 }, flat = { Tint = "2F9BFF", Inside = "5C4728" } },
}
local MATERIAL = { Rivets = "Metal", LidRivets = "Metal", Gem = "SmoothPlastic" }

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

local function cleanName(n)
	return (n:gsub("_mesh$", ""):gsub("%.%d%d%d$", ""))
end

local function scaleFor(zone)
	if type(SCALE) == "table" then return SCALE[zone] or 1 end
	return SCALE
end

local function modelParts(m)
	local l = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then table.insert(l, d) end
	end
	return l
end

-- Charniere du couvercle (bas du couvercle, bord arriere +Z), comme a la creation ; refaite apres un ScaleTo.
local function fixLidPivot(model)
	local lid = model:FindFirstChild("Lid")
	if not (lid and lid:IsA("Model") and model.PrimaryPart) then return end
	local _, mx = aabb(modelParts(model))
	local lidMn = (aabb(modelParts(lid)))
	lid.WorldPivot = CFrame.new(Vector3.new(model:GetPivot().Position.X, lidMn.Y, mx.Z))
end

local function findRoot(imported, name)
	for _, d in imported:GetDescendants() do
		if d.Name == name and (d:IsA("Model") or d:IsA("Folder")) then return d end
	end
	return imported
end

-- renommage seul ------------------------------------------------------------------------------------------------------
if RENOMMER_SEULEMENT then
	local folder = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Boxes")
	assert(folder, "ReplicatedStorage/Assets/Boxes introuvable")
	local rec0 = if DRY_RUN then nil else CHS:TryBeginRecording("Modele : Lid/Tint renomme en Lid/Ribbon (colis de zone)")
	local count = 0
	for _, m in folder:GetChildren() do
		if m:IsA("Model") and m.Name:match("^BOX_Z%d_") then
			local lid0 = m:FindFirstChild("Lid")
			if lid0 then
				for _, c in lid0:GetChildren() do
					if c.Name == "Tint" then
						count += 1
						print(string.format("  %s : Lid/Tint -> Lid/Ribbon%s", m.Name, if DRY_RUN then " (DRY_RUN, rien changé)" else ""))
						if not DRY_RUN then c.Name = "Ribbon" end
					end
				end
			end
		end
	end
	if rec0 then CHS:FinishRecording(rec0, Enum.FinishRecordingOperation.Commit) end
	print(string.format("[assembler_caisses_zones] renommage seul : %d pièce(s) %s. Rien n'a été reposé.", count, if DRY_RUN then "à renommer" else "renommée(s)"))
	return
end

-- remise à l'échelle seule (MAP-032) -------------------------------------------------------------------------------------
if ECHELLE_SEULEMENT then
	local folder = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Boxes")
	assert(folder, "ReplicatedStorage/Assets/Boxes introuvable")
	local REPLI = { BOX_Common = true, BOX_Uncommon = true, BOX_Rare = true, BOX_Epic = true, BOX_Legendary = true, BOX_Mythic = true, BOX_Secret = true, BOX_Divine = true }
	local rec2 = if DRY_RUN then nil else CHS:TryBeginRecording("Modele : echelle des colis (SCALE, MAP-032)")
	local count, skipped = 0, 0
	local lines = {}
	for _, m in folder:GetChildren() do
		if m:IsA("Model") then
			local zone = tonumber(m.Name:match("^BOX_Z(%d)_"))
			local target = nil
			if zone then target = scaleFor(zone)
			elseif REPLI[m.Name] then
				if type(SCALE_REPLI) == "table" then target = SCALE_REPLI[m.Name] or SCALE_REPLI.defaut or 1 else target = SCALE_REPLI end
			end
			if target then
				local cur = m:GetScale()
				local mn, mx = aabb(modelParts(m))
				local d = mx - mn
				local k = target / cur
				if math.abs(k - 1) < 0.001 then
					skipped += 1
					table.insert(lines, string.format("  %s : déjà à l'échelle %.2f (%.2f x %.2f x %.2f), rien à faire", m.Name, cur, d.X, d.Z, d.Y))
				else
					count += 1
					table.insert(lines, string.format("  %s : échelle %.2f -> %.2f ; %.2f x %.2f x %.2f -> %.2f x %.2f x %.2f (large x profond x haut)", m.Name, cur, target, d.X, d.Z, d.Y, d.X * k, d.Z * k, d.Y * k))
					if not DRY_RUN then
						m:ScaleTo(target)
						if zone then fixLidPivot(m) end
						m:SetAttribute("BoxScale", target)
					end
				end
			end
		end
	end
	if rec2 then CHS:FinishRecording(rec2, Enum.FinishRecordingOperation.Commit) end
	for _, l in lines do print(l) end
	print(string.format("[assembler_caisses_zones] échelle seule : %d colis %s, %d déjà à la cible. Rien n'a été reposé. DRY_RUN = %s", count, if DRY_RUN then "à mettre à l'échelle" else "mis à l'échelle", skipped, tostring(DRY_RUN)))
	return
end

-- liste ---------------------------------------------------------------------------------------------------------------
local todo = {}
for name, id in IDS do
	if #ONLY == 0 or table.find(ONLY, name) then table.insert(todo, name) end
end
table.sort(todo)

local boxes = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Boxes")
print(string.format("[assembler_caisses_zones] %d colis avec ID (sur %d), DRY_RUN = %s", #todo, 20, tostring(DRY_RUN)))
for _, name in todo do
	local key = name:gsub("^BOX_", "")
	local spec = SPECS[key]
	local exists = boxes and boxes:FindFirstChild(name) ~= nil
	print(string.format("  %s : asset %d, taille %s%s", name, IDS[name], spec and table.concat(spec.size, " x ") or "SPEC MANQUANTE", exists and " (existe déjà : sera sauvegardé puis remplacé)" or ""))
end
if DRY_RUN then
	print("[assembler_caisses_zones] DRY_RUN : rien n'a été posé. Passer DRY_RUN = false après le oui de Clément.")
	return
end
assert(boxes, "ReplicatedStorage/Assets/Boxes introuvable")

local report = {}
local rec = CHS:TryBeginRecording("Modele : colis par zone BOX_Z<n>_<Rareté> (BOX-001)")
local ok, err = pcall(function()
	local stage = workspace:FindFirstChild("_STAGE_BOX_ZONES")
	if stage then stage:Destroy() end
	stage = Instance.new("Folder")
	stage.Name = "_STAGE_BOX_ZONES"
	stage.Parent = workspace
	local backup
	for i, name in todo do
		local key = name:gsub("^BOX_", "")
		local spec = assert(SPECS[key], name .. " : spec manquante")
		local loaded = InsertService:LoadAsset(IDS[name])
		loaded.Parent = stage
		local src = findRoot(loaded, name)
		local model = Instance.new("Model")
		model.Name = name
		local lid = Instance.new("Model")
		lid.Name = "Lid"
		lid.Parent = model
		local list, marker = {}, nil
		for _, d in src:GetDescendants() do
			if d:IsA("BasePart") then
				local k = cleanName(d.Name)
				d.Anchored = true
				d.CanCollide = false
				d.CanTouch = false
				d.CanQuery = false
				d.CastShadow = true
				pcall(function() d.CollisionFidelity = Enum.CollisionFidelity.Box end)
				pcall(function() d.DoubleSided = true end)
				local colour = spec.flat[k]
				if colour then
					local sa = d:FindFirstChildWhichIsA("SurfaceAppearance")
					if sa then sa:Destroy() end
					if d:IsA("MeshPart") then d.TextureID = "" end
					d.Color = Color3.fromHex(colour)
					d.Material = Enum.Material[MATERIAL[k] or "SmoothPlastic"]
					if k == "Gem" then d.Transparency = 0 end
				else
					d.Material = Enum.Material[(k == "Rivets" or k == "LidRivets") and "Metal" or "Plastic"]
				end
				if k == "FrontMarker" then
					marker = d
					table.insert(list, d)
				else
					if k == "Lid" then
						d.Name = "Shell"
						d.Parent = lid
					elseif k:sub(1, 3) == "Lid" and #k > 3 then
						-- jamais « Tint » dans le couvercle : le seul Tint est celui du corps (le code le recolore)
						local sub = k:sub(4)
						d.Name = if sub == "Tint" then "Ribbon" else sub
						d.Parent = lid
					else
						d.Name = k
						d.Parent = model
					end
					table.insert(list, d)
				end
			end
		end
		local body = assert(model:FindFirstChild("Body"), name .. " : Body absent")
		assert(model:FindFirstChild("Tint"), name .. " : Tint absent")
		assert(model:FindFirstChild("Inside"), name .. " : Inside absent")
		local shell = assert(lid:FindFirstChild("Shell"), name .. " : Lid/Shell absent")

		-- Redresser un import couché : le dessus doit être vers +Y.
		local mn, mx = aabb(list)
		local dims = mx - mn
		local wantH = spec.size[3]
		if math.abs(dims.Y - wantH) > 0.15 * wantH and (math.abs(dims.Z - wantH) < 0.15 * wantH or math.abs(dims.X - wantH) < 0.15 * wantH) then
			local axis = math.abs(dims.Z - wantH) < 0.15 * wantH and Vector3.xAxis or Vector3.zAxis
			local c = (mn + mx) / 2
			transformAll(list, CFrame.new(c) * CFrame.fromAxisAngle(axis, math.rad(-90)) * CFrame.new(-c))
			mn, mx = aabb(list)
			if shell.Position.Y < body.Position.Y then
				transformAll(list, CFrame.new((mn + mx) / 2) * CFrame.fromAxisAngle(axis, math.pi) * CFrame.new(-(mn + mx) / 2))
				mn, mx = aabb(list)
			end
		end
		-- Echelle : hauteur mesurée contre celle de Blender.
		local factor = wantH / (mx.Y - mn.Y)
		if math.abs(factor - 1) > 0.01 then
			local c = Vector3.new((mn.X + mx.X) / 2, mn.Y, (mn.Z + mx.Z) / 2)
			for _, p in list do
				p.Size = p.Size * factor
				p.CFrame = CFrame.new(c + (p.Position - c) * factor) * p.CFrame.Rotation
			end
			mn, mx = aabb(list)
		end
		-- Face avant vers -Z : le FrontMarker est collé à la face avant du GLB.
		if marker then
			local centre = (mn + mx) / 2
			local d = marker.Position - centre
			d = Vector3.new(d.X, 0, d.Z)
			if d.Magnitude > 0.01 then
				local yaw = math.atan2(d.X, d.Z)
				transformAll(list, CFrame.new(centre) * CFrame.Angles(0, -yaw + math.pi, 0) * CFrame.new(-centre))
			end
			table.remove(list, table.find(list, marker))
			marker:Destroy()
			mn, mx = aabb(list)
		end
		-- Pose : bas au centre sur ORIGIN, rangée le long de +X.
		local target = Vector3.new((i - 1) * 3, 0, 0)
		local bottomCentre = Vector3.new((mn.X + mx.X) / 2, mn.Y, (mn.Z + mx.Z) / 2)
		transformAll(list, CFrame.new(target - bottomCentre))
		mn, mx = aabb(list)

		model.PrimaryPart = body
		body.PivotOffset = body.CFrame:ToObjectSpace(CFrame.new(target))
		local carry = Instance.new("Attachment")
		carry.Name = "CarryAttachment"
		carry.Parent = body
		carry.WorldCFrame = CFrame.new(target + Vector3.new(0, (mx.Y - mn.Y) / 2, 0))
		local label = Instance.new("Attachment")
		label.Name = "LabelPoint"
		label.Parent = body
		label.WorldCFrame = CFrame.new(target + Vector3.new(0, (mx.Y - mn.Y) + 0.6, 0))
		-- Charnière du couvercle : bas du couvercle, bord arrière (+Z).
		local lidMn = Vector3.one * 1e9
		local lidList = {}
		for _, p in lid:GetDescendants() do
			if p:IsA("BasePart") then table.insert(lidList, p) end
		end
		lidMn = (aabb(lidList))
		lid.WorldPivot = CFrame.new(Vector3.new(target.X, lidMn.Y, mx.Z))
		-- MAP-032 : taille de zone (SCALE) ; ScaleTo autour du pivot (bas au centre), charnière du couvercle refaite.
		local scale = scaleFor(spec.zone)
		if scale ~= 1 then
			model:ScaleTo(scale)
			fixLidPivot(model)
			model:SetAttribute("BoxScale", scale)
		end
		local hl = Instance.new("Highlight")
		hl.Name = "OutlineHighlight"
		hl.Enabled = false
		hl.Parent = model
		model:SetAttribute("Zone", spec.zone)
		model:SetAttribute("Rarity", spec.rarity)

		-- Rangement : l'ancien colis du même nom part en sauvegarde.
		local old = boxes:FindFirstChild(name)
		if old then
			if not backup then
				local mb = SS:FindFirstChild("MapBackups")
				if not mb then
					mb = Instance.new("Folder")
					mb.Name = "MapBackups"
					mb.Parent = SS
				end
				backup = Instance.new("Folder")
				backup.Name = "BOX_ZONES_" .. os.date("%Y%m%d_%H%M")
				backup.Parent = mb
			end
			old.Parent = backup
		end
		model.Parent = boxes
		loaded:Destroy()
		local d = mx - mn
		table.insert(report, string.format("%s : %.3f x %.3f x %.3f (attendu %.3f x %.3f x %.3f), UpVector Body %s, %d pièces", name, d.X, d.Z, d.Y, spec.size[1], spec.size[2], spec.size[3], tostring(body.CFrame.UpVector), #list))
	end
	stage:Destroy()
end)
if rec then CHS:FinishRecording(rec, if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel) end
if not ok then
	warn("[assembler_caisses_zones] ERREUR : " .. tostring(err))
else
	for _, l in report do print(l) end
end

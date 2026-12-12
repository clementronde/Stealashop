-- OBJ-017 (12/12, agent modèles et objets) : pose la boîte aux lettres de feedback ENV_Hub_Mailbox devant la porte de chacune
-- des 6 parcelles Workspace/Map/Hub/Shops/PLOT_Shop_0n et dans le modèle ReplicatedStorage/Assets/Plots/PLOT_Shop.
-- À lancer dans la place DEV (placeId 131580149465482), en Edit, SANS Play, par l'exécutant Studio. Rejouable.
--
--   DRY_RUN = true (par défaut) : mesure la porte de chaque parcelle, cherche un emplacement libre, contrôle le z-fighting et
--   dit ce qui serait fait ; n'écrit rien (aucune sauvegarde, aucune pose).
--   MODE = "POSER"      : sauvegarde (ServerStorage/MapBackups/<BACKUP_NAME>), pose une boîte par parcelle (+ le modèle de parcelle).
--   MODE = "RESTAURER"  : retire les boîtes posées par ce script (attribut PoseePar = "OBJ-017") et remet celles que la
--                         sauvegarde avait gardées (copie d'une ancienne ENV_Hub_Mailbox remplacée).
--
-- Le modèle (GLB publié par tools/clement/publier_boite_aux_lettres.ps1, qui écrit MODEL_ID ci-dessous) : 5 MeshParts Post, Body,
-- Door, Accent, Flag (couleurs posées ici, SmoothPlastic, sans texture), pivot au pied du poteau, face avant = -Z. Le script y
-- ajoute PromptAnchor (pièce invisible de 0,3 à 3,45 de haut, PrimaryPart : c'est là que FeedbackController pose son invite),
-- pose le tag FeedbackBox sur le Model, l'attribut PlotIndex (parcelles du Workspace seulement) et le nom ENV_Hub_Mailbox (à
-- confirmer par Cantin, L-805). Aucun script, aucune lumière, aucun effet dans le modèle. CanCollide coupé (petit décor).
--
-- Emplacement : dans le repère de PlotDoor/Threshold (X vers la droite en regardant la porte depuis la rue, -Z vers la rue),
-- à GAPS studs du bord extérieur des poteaux de porte, dos à 1,1 stud au moins devant la façade. Le script essaie
-- GAPS x ZS d'abord du côté SIDE, puis de l'autre, et garde le premier emplacement où rien ne chevauche la boîte (pièces visibles
-- ou murs invisibles solides du Workspace) et où rien ne se trouve devant l'ouverture de la porte ni la vitre.

local MODE = "POSER" -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local MODEL_ID = 100974757433434 -- ID du GLB publié (écrit par publier_boite_aux_lettres.ps1)
local MODEL_NAME = "ENV_Hub_Mailbox" -- à confirmer par Cantin (L-805) : « ou PLOT_Mailbox si tu préfères »
local TAG = "FeedbackBox"
local PLOT_ATTRIBUTE = "PlotIndex"
local BACKUP_NAME = "2026-12-12_OBJ017_boites_aux_lettres"
local MARK_ATTRIBUTE, MARK_VALUE = "PoseePar", "OBJ-017"

local SIDE = 1 -- 1 = à droite de la porte vue de la rue (X local +), -1 = à gauche
local GAPS = { 3.5, 4.5, 5.5 } -- distance entre le bord extérieur des poteaux et le poteau de la boîte
local ZS = { -3.4, -4.4, -5.4 } -- position du poteau de la boîte dans le repère de la porte (négatif = vers la rue)
local CLEAR_BEHIND_FRONT = 0.4 -- marge entre le dos de la boîte et la face avant des poteaux
local CLEAR_BESIDE_DOOR = 1.0 -- marge entre la boîte (drapeau compris) et l'ouverture de la porte

-- Pièces (repère Roblox, origine = pied du poteau, avant = -Z) : taille pour reconnaître la pièce importée, centre, couleur.
local DATA = {
	{ name = "Post", size = Vector3.new(1.12, 3.25, 2.61), center = Vector3.new(0, 1.625, -0.005), color = "#3A404B" },
	{ name = "Body", size = Vector3.new(1.6, 1.48, 2.4), center = Vector3.new(0, 3.51, 0.05), color = "#2EA6F2" },
	{ name = "Door", size = Vector3.new(1.46, 1.34, 0.14), center = Vector3.new(0, 3.51, -1.2), color = "#F7F3E8" },
	{ name = "Accent", size = Vector3.new(1.0601, 0.9649, 1.4848), center = Vector3.new(-0.4099, 3.4177, -0.6576), color = "#FFD228" },
	{ name = "Flag", size = Vector3.new(0.95, 1.56, 0.14), center = Vector3.new(-1.365, 3.9, -0.1), color = "#E8403A" },
}
local HAND_HEIGHT = 3.45 -- hauteur de PromptAnchor (milieu de la boîte, à hauteur de main)
local EXT_MIN = Vector3.new(-1.84, 0, -1.4) -- boîte englobante attendue dans le repère du modèle (relevée dans Blender)
local EXT_MAX = Vector3.new(0.8, 4.68, 1.3)
local FLIP = CFrame.Angles(0, math.pi, 0) -- l'importeur glTF lit le fichier tourné de 180° autour de Y (même piège que la lampe du vigile)
local TOLERANCE = 0.05

local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local CS = game:GetService("CollectionService")
local IS = game:GetService("InsertService")

local lines = {}
local function say(text: string)
	table.insert(lines, text)
end
local function v3(v: Vector3): string
	return string.format("(%.2f ; %.2f ; %.2f)", v.X, v.Y, v.Z)
end

-- ============================================================ parcelles
local function plotsList()
	local list = {}
	local map = workspace:FindFirstChild("Map")
	local hub = map and map:FindFirstChild("Hub")
	local shops = hub and hub:FindFirstChild("Shops")
	if shops then
		for _, child in shops:GetChildren() do
			local n = tonumber(string.match(child.Name, "^PLOT_Shop_(%d+)$"))
			if n and child:IsA("Model") then
				table.insert(list, { model = child, index = n, template = false })
			end
		end
		table.sort(list, function(a, b)
			return a.index < b.index
		end)
	end
	local assets = RS:FindFirstChild("Assets")
	local plots = assets and assets:FindFirstChild("Plots")
	local template = plots and plots:FindFirstChild("PLOT_Shop")
	if template and template:IsA("Model") then
		table.insert(list, { model = template, index = 0, template = true })
	end
	return list
end

local function allMarked(): { Instance }
	local out = {}
	for _, root in { workspace, RS } do
		for _, d in root:GetDescendants() do
			if d:IsA("Model") and d:GetAttribute(MARK_ATTRIBUTE) == MARK_VALUE then
				table.insert(out, d)
			end
		end
	end
	return out
end

-- ============================================================ RESTAURER
if MODE == "RESTAURER" then
	local backups = SS:FindFirstChild("MapBackups")
	local folder = backups and backups:FindFirstChild(BACKUP_NAME)
	local removed, restored = 0, 0
	local marked = allMarked()
	say("RESTAURER (DRY_RUN = " .. tostring(DRY_RUN) .. ") : " .. #marked .. " boîte(s) posée(s) par OBJ-017.")
	if not DRY_RUN then
		for _, m in marked do
			m:Destroy()
			removed += 1
		end
	end
	if folder then
		for _, old in folder:GetChildren() do
			local ref = old:FindFirstChild("OrigParent")
			local parent = ref and (ref :: ObjectValue).Value
			if parent then
				say("  à remettre : " .. old.Name .. " dans " .. parent:GetFullName())
				if not DRY_RUN then
					local copy = old:Clone()
					local r = copy:FindFirstChild("OrigParent")
					if r then
						r:Destroy()
					end
					for _, d in copy:GetDescendants() do
						local tags = d:GetAttribute("Tags_Orig")
						if tags then
							for t in string.gmatch(tags, "[^,]+") do
								CS:AddTag(d, t)
							end
							d:SetAttribute("Tags_Orig", nil)
						end
					end
					local tags = copy:GetAttribute("Tags_Orig")
					if tags then
						for t in string.gmatch(tags, "[^,]+") do
							CS:AddTag(copy, t)
						end
						copy:SetAttribute("Tags_Orig", nil)
					end
					copy.Parent = parent
					restored += 1
				end
			end
		end
	else
		say("  pas de dossier de sauvegarde " .. BACKUP_NAME .. " : rien à remettre")
	end
	say(string.format("RESTAURER terminé : %d retirée(s), %d remise(s) (DRY_RUN = %s).", removed, restored, tostring(DRY_RUN)))
	return table.concat(lines, "\n")
end

-- ============================================================ le modèle
-- Assemble le modèle depuis le GLB publié. Retourne (model, remarques). Sans MODEL_ID : nil (le DRY_RUN planifie avec EXT_MIN / EXT_MAX).
local function buildMaster(): (Model?, string)
	if MODEL_ID == 0 then
		return nil, "MODEL_ID = 0 : modèle pas encore publié (publier_boite_aux_lettres.ps1). Planification avec la boîte attendue " .. v3(EXT_MAX - EXT_MIN) .. "."
	end
	local ok, pack = pcall(function()
		return IS:LoadAsset(MODEL_ID)
	end)
	if not ok or not pack then
		return nil, "modèle " .. MODEL_ID .. " introuvable (" .. tostring(pack) .. ")"
	end
	local meshes = {}
	for _, d in pack:GetDescendants() do
		if d:IsA("MeshPart") then
			table.insert(meshes, d)
		end
	end
	-- pièce importée de chaque entrée : par le nom, sinon par la taille
	local pick = {}
	local used = {}
	for _, p in DATA do
		local best, bd = nil, math.huge
		for _, m in meshes do
			if not used[m] then
				local d = (m.Size - p.size).Magnitude + (m.Name == p.name and 0 or 0.2)
				if d < bd then
					best, bd = m, d
				end
			end
		end
		if best and (best.Size - p.size).Magnitude < TOLERANCE then
			pick[p.name] = best
			used[best] = true
		end
	end
	local missing = {}
	for _, p in DATA do
		if not pick[p.name] then
			table.insert(missing, p.name)
		end
	end
	if #missing > 0 then
		pack:Destroy()
		return nil, "pièces non reconnues : " .. table.concat(missing, ", ") .. " (MeshParts trouvées : " .. #meshes .. ")"
	end
	-- orientation : FLIP d'abord, sinon rien, sinon l'autre sens ; on garde celle dont les centres collent le mieux à DATA
	local function score(rot: CFrame): number
		local s = 0
		for _, p in DATA do
			s += ((rot * pick[p.name].CFrame).Position - p.center).Magnitude
		end
		return s
	end
	local rot, label = FLIP, "FLIP (180° autour de Y)"
	if score(CFrame.new()) < score(FLIP) then
		rot, label = CFrame.new(), "sans rotation"
	end
	-- décalage éventuel de l'ensemble (moyenne des écarts de centre)
	local shift = Vector3.zero
	for _, p in DATA do
		shift += p.center - (rot * pick[p.name].CFrame).Position
	end
	shift /= #DATA
	if shift.Magnitude < 0.02 then
		shift = Vector3.zero
	end
	local model = Instance.new("Model")
	model.Name = MODEL_NAME
	local worst = 0
	for _, p in DATA do
		local c = pick[p.name]:Clone()
		for _, child in c:GetChildren() do
			child:Destroy() -- SurfaceAppearance, scripts éventuels de l'import
		end
		c.Name = p.name
		c.CFrame = CFrame.new(shift) * rot * pick[p.name].CFrame
		worst = math.max(worst, (c.Position - p.center).Magnitude)
		c.Anchored = true
		c.CanCollide = false
		c.CanTouch = false
		c.CanQuery = false
		c.Massless = true
		c.CastShadow = true
		c.TextureID = ""
		c.Color = Color3.fromHex(p.color)
		c.Material = Enum.Material.SmoothPlastic
		c.MaterialVariant = ""
		c.CollisionFidelity = Enum.CollisionFidelity.Box
		c.Parent = model
	end
	pack:Destroy()
	local anchor = Instance.new("Part")
	anchor.Name = "PromptAnchor"
	anchor.Size = Vector3.new(0.3, 0.3, 0.3)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanTouch = false
	anchor.CanQuery = false
	anchor.CastShadow = false
	anchor.Massless = true
	anchor.CFrame = CFrame.new(0, HAND_HEIGHT, 0)
	anchor.PivotOffset = CFrame.new(0, -HAND_HEIGHT, 0) -- le pivot du modèle reste au pied du poteau
	anchor.Parent = model
	model.PrimaryPart = anchor
	local ext = model:GetExtentsSize()
	return model,
		string.format(
			"modèle assemblé (%s, décalage %s, écart de centre max %.3f) : boîte %s, attendu %s, 5 pièces + PromptAnchor",
			label, v3(shift), worst, v3(ext), v3(EXT_MAX - EXT_MIN)
		)
end

-- ============================================================ mesures et contrôles
local function aabbInFrame(part: BasePart, frame: CFrame): (Vector3, Vector3)
	local rel = frame:ToObjectSpace(part.CFrame)
	local h = part.Size / 2
	local mn, mx = Vector3.one * math.huge, -Vector3.one * math.huge
	for sx = -1, 1, 2 do
		for sy = -1, 1, 2 do
			for sz = -1, 1, 2 do
				local p = rel:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
				mn = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z))
				mx = Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
			end
		end
	end
	return mn, mx
end

local function isAxisAligned(part: BasePart, frame: CFrame): boolean
	local rel = frame:ToObjectSpace(part.CFrame)
	local function axisish(v: Vector3): boolean
		local a = { math.abs(v.X), math.abs(v.Y), math.abs(v.Z) }
		return math.max(a[1], a[2], a[3]) > 0.999
	end
	return axisish(rel.RightVector) and axisish(rel.UpVector) and axisish(rel.LookVector)
end

-- Faces de a et de b dans le même plan (à 3 mm) avec recouvrement dans les deux autres axes : z-fighting possible.
local function coplanar(amn: Vector3, amx: Vector3, bmn: Vector3, bmx: Vector3): boolean
	local ax = { "X", "Y", "Z" }
	for i = 1, 3 do
		local k = ax[i]
		local o1, o2 = ax[i % 3 + 1], ax[(i + 1) % 3 + 1]
		local overlap = (math.min(amx[o1], bmx[o1]) - math.max(amn[o1], bmn[o1]) > 0.01)
			and (math.min(amx[o2], bmx[o2]) - math.max(amn[o2], bmn[o2]) > 0.01)
		if overlap then
			for _, fa in { amn[k], amx[k] } do
				for _, fb in { bmn[k], bmx[k] } do
					if math.abs(fa - fb) < 0.003 then
						return true
					end
				end
			end
		end
	end
	return false
end

local function solidAt(parts: { Instance }): { string }
	-- pièces qui compteraient : visibles ou solides ; on laisse de côté le sol (dessus à 0,65 ou moins) et les volumes invisibles non solides
	local hits = {}
	for _, d in parts do
		if d:IsA("BasePart") then
			local top = d.Position.Y + d.Size.Y / 2
			local floorLike = top <= 0.65
			local ghost = d.Transparency >= 1 and not d.CanCollide
			if not floorLike and not ghost then
				table.insert(hits, d:GetFullName())
			end
		end
	end
	return hits
end

-- ============================================================ la pose
local master, masterNote = buildMaster()
say("OBJ-017 boîtes aux lettres : MODE " .. MODE .. ", DRY_RUN = " .. tostring(DRY_RUN) .. ", MODEL_ID = " .. MODEL_ID)
say(masterNote)
local ext = (master and master:GetExtentsSize()) or (EXT_MAX - EXT_MIN)
local extMin, extMax = EXT_MIN, EXT_MAX
local extCenter = (extMin + extMax) / 2
local extSize = extMax - extMin

local plots = plotsList()
if #plots == 0 then
	return "aucune parcelle trouvée (Workspace/Map/Hub/Shops/PLOT_Shop_0n)."
end

local folder: Folder? = nil
if not DRY_RUN then
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then
		mb = Instance.new("Folder")
		mb.Name = "MapBackups"
		mb.Parent = SS
	end
	folder = mb:FindFirstChild(BACKUP_NAME) :: Folder?
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = BACKUP_NAME
		folder.Parent = mb
		local note = Instance.new("StringValue")
		note.Name = "Note"
		note.Value = "OBJ-017 : les boîtes posées portent l'attribut PoseePar = OBJ-017 ; MODE = RESTAURER du script les retire. Les copies ci-dessous sont d'anciennes ENV_Hub_Mailbox remplacées (OrigParent = leur parcelle)."
		note.Parent = folder
	end
end

local firstChoice: { x: number, z: number }? = nil
local placed, problems, zfight = 0, 0, 0

for _, plot in plots do
	local pm = plot.model
	local door = pm:FindFirstChild("PlotDoor")
	local threshold = door and door:FindFirstChild("Threshold")
	local postL = door and door:FindFirstChild("Post_L")
	local postR = door and door:FindFirstChild("Post_R")
	say("")
	say("== " .. pm:GetFullName() .. (plot.template and " (modèle de parcelle)" or ""))
	if not (threshold and threshold:IsA("BasePart") and postL and postR) then
		say("[ECART] PlotDoor.Threshold / Post_L / Post_R absents : parcelle sautée")
		problems += 1
		continue
	end
	local frame = (threshold :: BasePart).CFrame.Rotation + (threshold :: BasePart).Position
	local function localOf(p: BasePart): Vector3
		return frame:PointToObjectSpace(p.Position)
	end
	local pl, pr = postL :: BasePart, postR :: BasePart
	local outerHalf = math.max(math.abs(localOf(pl).X) + pl.Size.X / 2, math.abs(localOf(pr).X) + pr.Size.X / 2)
	local frontZ = math.min(localOf(pl).Z - pl.Size.Z / 2, localOf(pr).Z - pr.Size.Z / 2, localOf(threshold :: BasePart).Z - (threshold :: BasePart).Size.Z / 2)
	local groundFallback = (threshold :: BasePart).Position.Y - 0.45
	say(string.format("porte : bord extérieur des poteaux à %.2f du centre, face avant à z %.2f, seuil à y %.2f", outerHalf, frontZ, (threshold :: BasePart).Position.Y))

	local existing = pm:FindFirstChild(MODEL_NAME)
	local chosen: { x: number, z: number, ground: number }? = nil
	local rejected = {}
	local candidates = {}
	if plot.template and firstChoice then
		table.insert(candidates, { x = firstChoice.x, z = firstChoice.z })
	else
		for _, side in { SIDE, -SIDE } do
			for _, gap in GAPS do
				for _, z in ZS do
					table.insert(candidates, { x = side * (outerHalf + gap), z = z })
				end
			end
		end
	end
	for _, c in candidates do
		local why: string? = nil
		local lo, hi = c.x + extMin.X, c.x + extMax.X
		if lo < outerHalf + CLEAR_BESIDE_DOOR and hi > -(outerHalf + CLEAR_BESIDE_DOOR) then
			why = string.format("devant ou trop près de l'ouverture (x %.2f à %.2f, porte ±%.2f)", lo, hi, outerHalf)
		elseif c.z + extMax.Z > frontZ - CLEAR_BEHIND_FRONT then
			why = string.format("dos de la boîte à z %.2f, trop près de la façade (avant à %.2f)", c.z + extMax.Z, frontZ)
		end
		local ground = groundFallback
		if not why and not plot.template then
			local origin = frame:PointToWorldSpace(Vector3.new(c.x, 40, c.z))
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.RespectCanCollide = true
			local skipped = existing and { existing } or {}
			params.FilterDescendantsInstances = skipped
			local hit = workspace:Raycast(origin, Vector3.new(0, -80, 0), params)
			for _ = 1, 6 do -- on traverse les volumes invisibles (zone, limites) pour trouver le vrai sol
				if hit and hit.Instance.Transparency >= 1 then
					table.insert(skipped, hit.Instance)
					params.FilterDescendantsInstances = skipped
					hit = workspace:Raycast(origin, Vector3.new(0, -80, 0), params)
				else
					break
				end
			end
			if hit then
				ground = hit.Position.Y
				if math.abs(ground - groundFallback) > 1.5 then
					why = string.format("sol à y %.2f au lieu de %.2f (pas le sol de la rue)", ground, groundFallback)
				end
			else
				why = "aucun sol sous l'emplacement"
			end
		end
		if not why and not plot.template then
			local cf = CFrame.fromMatrix(frame:PointToWorldSpace(Vector3.new(c.x, 0, c.z)), frame.XVector, frame.YVector, frame.ZVector)
			cf = CFrame.fromMatrix(Vector3.new(cf.X, ground, cf.Z), frame.XVector, frame.YVector, frame.ZVector)
			local params = OverlapParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = existing and { existing } or {}
			local box = cf * CFrame.new(extCenter)
			local hits = solidAt(workspace:GetPartBoundsInBox(box, extSize - Vector3.one * 0.1, params))
			if #hits > 0 then
				why = "chevauche " .. hits[1] .. (#hits > 1 and (" et " .. (#hits - 1) .. " autre(s)") or "")
			end
		end
		if why then
			table.insert(rejected, string.format("x %.2f z %.2f : %s", c.x, c.z, why))
		else
			chosen = { x = c.x, z = c.z, ground = ground }
			break
		end
	end
	if #rejected > 0 then
		say("emplacements refusés (" .. #rejected .. ") :")
		for i = 1, math.min(#rejected, 4) do
			say("  - " .. rejected[i])
		end
	end
	if not chosen then
		say("[ECART] aucun emplacement libre pour cette parcelle : rien posé")
		problems += 1
		continue
	end
	if not firstChoice and not plot.template then
		firstChoice = { x = chosen.x, z = chosen.z }
	end
	say(string.format("emplacement : x %.2f, z %.2f dans le repère de la porte (%s du centre), sol à y %.2f", chosen.x, chosen.z, chosen.x > 0 and "à droite" or "à gauche", chosen.ground))

	local pivotCF = CFrame.fromMatrix(frame:PointToWorldSpace(Vector3.new(chosen.x, 0, chosen.z)), frame.XVector, frame.YVector, frame.ZVector)
	pivotCF = CFrame.fromMatrix(Vector3.new(pivotCF.X, chosen.ground, pivotCF.Z), frame.XVector, frame.YVector, frame.ZVector)

	if DRY_RUN or not master then
		say(existing and "[DRY_RUN] une ENV_Hub_Mailbox existe déjà : elle serait sauvegardée puis remplacée" or "[DRY_RUN] une boîte serait posée ici")
		if not master and not DRY_RUN then
			say("[ECART] pas de modèle (MODEL_ID) : rien posé")
			problems += 1
		end
		continue
	end

	if existing then
		local copy = existing:Clone()
		for _, d in copy:GetDescendants() do
			local tags = CS:GetTags(d)
			if #tags > 0 then
				d:SetAttribute("Tags_Orig", table.concat(tags, ","))
				for _, t in tags do
					CS:RemoveTag(d, t)
				end
			end
		end
		local tags = CS:GetTags(copy)
		if #tags > 0 then
			copy:SetAttribute("Tags_Orig", table.concat(tags, ","))
			for _, t in tags do
				CS:RemoveTag(copy, t)
			end
		end
		local ref = Instance.new("ObjectValue")
		ref.Name = "OrigParent"
		ref.Value = pm
		ref.Parent = copy
		copy.Name = "Old_" .. pm.Name .. "_" .. MODEL_NAME
		local backupFolder = folder :: Folder
		local already = backupFolder:FindFirstChild(copy.Name)
		if not already then
			copy.Parent = backupFolder
		else
			copy:Destroy()
		end
		existing:Destroy()
	end
	local box = (master :: Model):Clone()
	box.Name = MODEL_NAME
	box:SetAttribute(MARK_ATTRIBUTE, MARK_VALUE)
	if not plot.template then
		box:SetAttribute(PLOT_ATTRIBUTE, plot.index)
	end
	CS:AddTag(box, TAG)
	box:PivotTo(pivotCF)
	box.Parent = pm
	placed += 1

	-- contrôles sur la boîte posée
	local bad = {}
	for _, d in box:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Light") or d:IsA("Beam") or d:IsA("ParticleEmitter") or d:IsA("Trail") then
			table.insert(bad, d:GetFullName())
		end
	end
	local size = box:GetExtentsSize()
	local mnAll, mxAll = Vector3.one * math.huge, -Vector3.one * math.huge
	local mine: { { part: BasePart, mn: Vector3, mx: Vector3 } } = {}
	for _, d in box:GetChildren() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local mn, mx = aabbInFrame(d, frame)
			table.insert(mine, { part = d, mn = mn, mx = mx })
			mnAll = Vector3.new(math.min(mnAll.X, mn.X), math.min(mnAll.Y, mn.Y), math.min(mnAll.Z, mn.Z))
			mxAll = Vector3.new(math.max(mxAll.X, mx.X), math.max(mxAll.Y, mx.Y), math.max(mxAll.Z, mx.Z))
		end
	end
	local zf = 0
	if not plot.template then
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { box }
		local center = frame:PointToWorldSpace((mnAll + mxAll) / 2)
		local near = workspace:GetPartBoundsInBox(CFrame.fromMatrix(center, frame.XVector, frame.YVector, frame.ZVector), (mxAll - mnAll) + Vector3.one * 0.4, params)
		local seen = {}
		for _, other in near do
			if other:IsA("BasePart") and other.Transparency < 1 and isAxisAligned(other, frame) then
				local omn, omx = aabbInFrame(other, frame)
				for _, m in mine do
					if coplanar(m.mn, m.mx, omn, omx) and not seen[other] then
						seen[other] = true
						zf += 1
						say("  [z-fighting ?] " .. m.part.Name .. " et " .. other:GetFullName() .. " ont une face dans le même plan")
					end
				end
			end
		end
	end
	zfight += zf
	say(string.format(
		"posée : %s, tag %s %s, %s = %s, PrimaryPart %s, boîte %s, pièces %d, indésirables : %s, z-fighting : %d",
		box:GetFullName(), TAG, CS:HasTag(box, TAG) and "OK" or "MANQUANT", PLOT_ATTRIBUTE,
		tostring(box:GetAttribute(PLOT_ATTRIBUTE)), box.PrimaryPart and box.PrimaryPart.Name or "AUCUN", v3(size), #box:GetChildren(),
		#bad == 0 and "aucun" or table.concat(bad, ", "), zf
	))
	if #bad > 0 or not box.PrimaryPart or zf > 0 then
		problems += 1
	end
end

say("")
if master then
	master:Destroy()
end
say(string.format("OBJ-017 terminé : %d boîte(s) posée(s), %d problème(s), %d z-fighting possible(s) (DRY_RUN = %s). Retour : MODE = \"RESTAURER\".", placed, problems, zfight, tostring(DRY_RUN)))
return table.concat(lines, "\n")

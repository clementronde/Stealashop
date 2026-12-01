-- Steal a Shop, chef 3D (01/12) : contrôle « l'outil ne traverse ni le corps ni la tête » pendant les coups, 0,2 stud de
-- marge (règle de Clément, mémoire anim-tool-body-clearance). En Edit, SANS Play, dans le LAB.
-- Pour chaque arme du dossier Workspace/_PROTO_ARMES_X3/<DOSSIER> (et quelques armes actuelles d'Assets/Tools, pour étalonner) :
--   - un R15 bloc neutre NEUF par coup (un R15 réutilisé garde la pose du coup d'avant : chiffres faux), loin du décor ;
--   - chaque animation de la famille (Hit_<Famille>_*) est jouée image par image (Animator:StepAnimations, 30 i/s) ;
--   - à chaque image, l'arme est tenue comme en jeu : Handle = RightHand * RightGripAttachment * Grip:Inverse() ;
--   - points répartis dans la boîte de chaque pièce (réduite de 15 %), distance aux boîtes des pièces du corps :
--       · tête et lame (toutes les pièces sauf la Handle) contre la tête, le buste, le bassin, les jambes et les bras (sauf
--         la main gauche, qui se pose sur l'arme dans les coups à deux mains) ;
--       · poignée (Handle, et les pièces dont le centre est dans sa boîte) contre la tête, le buste, le bassin et les jambes.
-- Étalonnage (01/12) : marteau, masse, hache d'incendie −0,43 à −0,46 (le manche dans l'avant-bras gauche, coups à deux
-- mains) ; pied-de-biche −0,21 ; disqueuse −0,24. Résultat : la marge la plus petite par coup ; négatif = l'arme traverse.
local DOSSIER = "Meshy" -- "V2" pour la version refaite, "" pour les armes posées directement dans _PROTO_ARMES_X3 (v1)
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local ANIM = RS.Assets.Animations.Player
local HEAD_VS = { "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "RightUpperArm", "LeftUpperLeg",
	"LeftLowerLeg", "RightUpperLeg", "RightLowerLeg" }
local GRIP_VS = { "Head", "UpperTorso", "LowerTorso", "LeftUpperLeg", "LeftLowerLeg", "RightUpperLeg", "RightLowerLeg" }
local MARGIN = 0.2

local function newRig()
	local rig = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	rig.Name = "_RIG_MARGE_CHEF3D"
	rig.Parent = workspace
	rig:PivotTo(CFrame.new(760, 604, 560))
	for _, p in rig:GetDescendants() do
		if p:IsA("BasePart") then p.Anchored = (p.Name == "HumanoidRootPart") end
		if p:IsA("LuaSourceContainer") then p:Destroy() end
	end
	local hum = rig:FindFirstChildOfClass("Humanoid")
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = hum
	return rig, animator
end

-- points réels du maillage (EditableMesh, jusqu'à 160 sommets) dans le repère de la pièce ; à défaut, 27 points de la boîte
-- réduite de 15 %. La boîte d'une pièce Meshy (manche + tête d'un seul tenant) est bien plus grande que sa forme : elle donnait
-- de faux contacts (pioche à -0,18 par la boîte, +0,26 par les sommets, 01/12).
local AS = game:GetService("AssetService")
local function samples(part: BasePart)
	local pts = {}
	if part:IsA("MeshPart") then
		local ok, em = pcall(function()
			return AS:CreateEditableMeshAsync(Content.fromUri(part.MeshId))
		end)
		if ok and em then
			local vs = em:GetVertices()
			local step = math.max(1, math.floor(#vs / 160))
			for i = 1, #vs, step do
				table.insert(pts, em:GetPosition(vs[i]))
			end
			em:Destroy()
			if #pts > 0 then return pts end
		end
	end
	local h = part.Size * 0.85 / 2
	for i = -1, 1 do
		for j = -1, 1 do
			for k = -1, 1 do
				table.insert(pts, Vector3.new(h.X * i, h.Y * j, h.Z * k))
			end
		end
	end
	return pts
end
local function dist(p: Vector3, b: BasePart): number
	local q = b.CFrame:PointToObjectSpace(p)
	local h = b.Size / 2
	local d = Vector3.new(math.max(math.abs(q.X) - h.X, 0), math.max(math.abs(q.Y) - h.Y, 0), math.max(math.abs(q.Z) - h.Z, 0))
	if d.Magnitude > 0 then return d.Magnitude end
	return -math.min(h.X - math.abs(q.X), h.Y - math.abs(q.Y), h.Z - math.abs(q.Z))
end

local function check(tool: Tool, family: string)
	local handle = tool:FindFirstChild("Handle")
	if not (handle and handle:IsA("BasePart")) then return "pas de Handle" end
	-- une pièce dont le centre est dans la boîte de la Handle (rivets du manche, embout, comme le pommeau du marteau) compte
	-- avec la poignée : la main la tient
	local function inHandle(p: BasePart): boolean
		local q = handle.CFrame:PointToObjectSpace(p.Position)
		local h = handle.Size / 2
		return math.abs(q.X) <= h.X and math.abs(q.Y) <= h.Y and math.abs(q.Z) <= h.Z
	end
	local parts = {}
	for _, p in tool:GetDescendants() do
		if p:IsA("BasePart") then
			table.insert(parts, { p = p, grip = (p == handle or inHandle(p)), rel = handle.CFrame:ToObjectSpace(p.CFrame), pts = samples(p) })
		end
	end
	local res = {}
	for _, a in ANIM:GetChildren() do
		if a:IsA("Animation") and a.Name:match("^Hit_" .. family .. "_") then
			local rig, animator = newRig()
			local hand = rig.RightHand
			local gripAtt = hand:FindFirstChild("RightGripAttachment")
			local track = animator:LoadAnimation(a)
			local t0 = os.clock()
			while track.Length == 0 and os.clock() - t0 < 8 do task.wait(0.1) end
			track:Play(0, 1, 1)
			animator:StepAnimations(0)
			local bestH, atH, whoH = math.huge, 0, "?"
			local bestG, atG, whoG = math.huge, 0, "?"
			local n = math.max(1, math.floor(track.Length * 30))
			for f = 0, n do
				track.TimePosition = math.min(track.Length, f / 30)
				animator:StepAnimations(0.0001)
				local hcf = hand.CFrame * gripAtt.CFrame * tool.Grip:Inverse()
				for _, e in parts do
					local cf = hcf * e.rel
					for _, s in e.pts do
						local wp = cf:PointToWorldSpace(s)
						for _, bn in (if e.grip then GRIP_VS else HEAD_VS) do
							local d = dist(wp, rig[bn])
							if e.grip then
								if d < bestG then bestG, atG, whoG = d, f / 30, bn end
							elseif d < bestH then
								bestH, atH, whoH = d, f / 30, bn .. "/" .. e.p.Name
							end
						end
					end
				end
			end
			track:Stop(0)
			rig:Destroy()
			table.insert(res, ("%s tête %.2f (%.2f s, %s)%s, poignée %.2f (%s)%s"):format(a.Name:gsub("^Hit_", ""), bestH, atH, whoH,
				if bestH < MARGIN then " ← À REVOIR" else "", bestG, whoG, if bestG < MARGIN then " ← À REVOIR" else ""))
		end
	end
	return table.concat(res, " | ")
end

local out = {}
local root = workspace:FindFirstChild("_PROTO_ARMES_X3")
local F = if DOSSIER ~= "" then root and root:FindFirstChild(DOSSIER) else root
if not F then return "dossier introuvable" end
local list = {}
for _, t in F:GetChildren() do if t:IsA("Tool") then table.insert(list, t) end end
table.sort(list, function(a, b) return a.Name < b.Name end)
for _, t in list do
	table.insert(out, t.Name .. " [" .. tostring(t:GetAttribute("HitFamily")) .. "] : " .. check(t, t:GetAttribute("HitFamily")))
end
return table.concat(out, "\n")

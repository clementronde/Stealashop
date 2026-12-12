--!nocheck
-- map032_08 (MAP-032, retours de Clement du 12/12, suite du lot DEV v2225) : derniers restes de caisses de la zone 2.
--   1. Les cubes de bois Decor_Sol/PileSol<n>_C<m> des 2 navires (2,0 a 2,4, bois, ils ressemblent a des colis) : retires, comme les autres caisses.
--      Protection : jamais une piece qui a un enfant, un tag de code ou un nom du contrat ; jamais un cube qui porte un ShelfSlot
--      (un ShelfSlot a moins de 1,2 stud en plan et dont la hauteur est dans le cube ou au ras de son dessus) : listé « A VOIR », non retire.
--   2. Les sangles noires du mat de la plage (Decor_Plage_V3/Reperes/*/Mat_Sangle<n>, plaques plates 2,26 x 0,24 x 2,26 qui entouraient les deux caisses
--      retirees) : une sangle est retiree si elle est a plus de 1,0 stud du mat (piece Mat_Troncon* la plus proche, distance au volume). Collee au mat : gardee.
-- Les pieces retirees vont dans ServerStorage/MapBackups/2026-12-12_map032_08_zone2_restes (Retires + Parents), MODE = "RESTAURER" les remet.
-- DRY_RUN = true : liste seulement. Garde DEV (131580149465482), Edit sans Play. Aucun Script, aucun Highlight, aucun nom du contrat touche.

local DRY_RUN = true
local MODE = "RETIRER" -- ou "RESTAURER"
local DEV_PLACE_ID = 131580149465482
local NOM = "2026-12-12_map032_08_zone2_restes"
local DISTANCE_MAT = 1.0

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement (131580149465482)"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end

local CH = game:GetService("ChangeHistoryService")
local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local map = workspace:FindFirstChild("Map")
local z2 = map and map:FindFirstChild("Zone_2")
if not z2 then note("! Workspace/Map/Zone_2 absent"); return fin() end

local mb = SS:FindFirstChild("MapBackups")
local backup = mb and mb:FindFirstChild(NOM)

-- ---------------------------------------------------------------------------------------------------- restauration
if MODE == "RESTAURER" then
	if not backup then note("! sauvegarde " .. NOM .. " introuvable : rien a restaurer"); return fin() end
	local retires, parents = backup:FindFirstChild("Retires"), backup:FindFirstChild("Parents")
	local rec = (not DRY_RUN) and CH:TryBeginRecording("map032_08 restaurer") or nil
	local nb, nbad = 0, 0
	if retires and parents then
		local byIdx = {}
		for _, p in retires:GetChildren() do byIdx[p:GetAttribute("Map032_Idx")] = p end
		for _, ov in parents:GetChildren() do
			local p = byIdx[tonumber(ov.Name)]
			if p and ov.Value then
				nb += 1
				note(("  remet %s dans %s"):format(p.Name, ov.Value:GetFullName()))
				if not DRY_RUN then p:SetAttribute("Map032_Idx", nil); p.Parent = ov.Value end
			else
				nbad += 1; note("! parent ou piece introuvable pour l'index " .. ov.Name)
			end
		end
	end
	if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("[map032_08] RESTAURER %s : %d piece(s), %d probleme(s)"):format(DRY_RUN and "(DRY_RUN)" or "ecrit", nb, nbad))
	return fin()
end

-- ---------------------------------------------------------------------------------------------------- outils
local CONTRACT_TAGS = { "ShelfBox", "ShelfItem", "CarriedItem", "FloorItem", "DisplayItem", "NPCStore", "ShopGlass" }
local CONTRACT_NAME = { "^ShelfSlot_", "^BOX_", "^Plot_%d", "^Window", "^Door", "^Bounds$", "^GuardSpawn", "^SignPart", "^Shutter", "^Shard_", "^InfoPoint", "^ReqSignPoint", "^HealthBarPoint" }
local function protege(p)
	if #p:GetChildren() > 0 then return "a des enfants" end
	for _, t in CONTRACT_TAGS do if CS:HasTag(p, t) then return "tag " .. t end end
	for _, pat in CONTRACT_NAME do if p.Name:match(pat) then return "nom du contrat" end end
	return nil
end
local function chemin(p) return (p:GetFullName():gsub("^Workspace%.Map%.Zone_2%.", "")) end
local function halfY(p)
	local s, c = p.Size, p.CFrame
	return (math.abs(c.UpVector.Y) * s.Y + math.abs(c.RightVector.Y) * s.X + math.abs(c.LookVector.Y) * s.Z) / 2
end
-- distance d'un point au volume (boite orientee) d'une piece : 0 s'il est dedans
local function distBoite(p, pt)
	local l = p.CFrame:PointToObjectSpace(pt)
	local h = p.Size / 2
	local d = Vector3.new(math.max(math.abs(l.X) - h.X, 0), math.max(math.abs(l.Y) - h.Y, 0), math.max(math.abs(l.Z) - h.Z, 0))
	return d.Magnitude
end

-- tous les ShelfSlot de la zone 2 (pour ne pas retirer un cube qui porte un colis)
local slots = {}
for _, d in z2:GetDescendants() do
	if d:IsA("Attachment") and d.Name:match("^ShelfSlot_%d%d$") then slots[#slots + 1] = d.WorldPosition end
end

local liste, avoir = {}, {}
note(("== MAP-032 point 3 (suite) : %d ShelfSlot lus dans la zone 2"):format(#slots))

-- 1. cubes de bois PileSol
local nPile = 0
for _, d in z2:GetDescendants() do
	if d:IsA("BasePart") and d.Name:match("^PileSol%d+_C%d+$") and d.Parent and d.Parent.Name == "Decor_Sol" then
		nPile += 1
		local raison = protege(d)
		if not raison then
			local top = d.Position.Y + halfY(d)
			for _, sp in slots do
				if math.abs(sp.X - d.Position.X) < 1.2 + d.Size.X / 2 and math.abs(sp.Z - d.Position.Z) < 1.2 + d.Size.Z / 2 and sp.Y > d.Position.Y - halfY(d) - 0.1 and sp.Y < top + 0.3 then
					raison = "porte ou touche un ShelfSlot"; break
				end
			end
		end
		if raison then
			avoir[#avoir + 1] = ("%s : gardee (%s)"):format(chemin(d), raison)
		else
			liste[#liste + 1] = { Part = d, Genre = "cube de bois PileSol" }
		end
	end
end
note(("   PileSol : %d trouves, %d a retirer"):format(nPile, #liste))

-- 2. sangles du mat de la plage
local nSan, nSanRetire = 0, 0
for _, d in z2:GetDescendants() do
	if d:IsA("BasePart") and d.Name:match("^Mat_Sangle%d+$") then
		nSan += 1
		local raison = protege(d)
		local dmin, proche = math.huge, nil
		if d.Parent then
			for _, s in d.Parent:GetChildren() do
				if s:IsA("BasePart") and s.Name:match("^Mat_Troncon%d+$") then
					local dd = distBoite(s, d.Position)
					if dd < dmin then dmin, proche = dd, s end
				end
			end
		end
		if raison then
			avoir[#avoir + 1] = ("%s : gardee (%s)"):format(chemin(d), raison)
		elseif proche and dmin <= DISTANCE_MAT then
			avoir[#avoir + 1] = ("%s : gardee (collee au mat, %.2f stud de %s)"):format(chemin(d), dmin, proche.Name)
		else
			nSanRetire += 1
			liste[#liste + 1] = { Part = d, Genre = proche and ("sangle flottante, %.1f studs du mat"):format(dmin) or "sangle sans mat" }
		end
	end
end
note(("   Mat_Sangle : %d trouvees, %d a retirer (flottantes)"):format(nSan, nSanRetire))

for _, s in avoir do note("  A VOIR : " .. s) end
for _, e in liste do note(("   - %s [%s] %.1f x %.1f x %.1f"):format(chemin(e.Part), e.Genre, e.Part.Size.X, e.Part.Size.Y, e.Part.Size.Z)) end

if DRY_RUN then note("[map032_08] DRY_RUN : rien n'est ecrit. Attendu : 14 a 15 PileSol et 2 Mat_Sangle."); return fin() end
if backup then note("! la sauvegarde " .. NOM .. " existe deja : RESTAURER d'abord ou la renommer"); return fin() end

-- ---------------------------------------------------------------------------------------------------- ecriture
local rec = CH:TryBeginRecording("map032_08 restes zone 2")
local ok, err = pcall(function()
	mb = mb or Instance.new("Folder")
	if not mb.Parent then mb.Name = "MapBackups"; mb.Parent = SS end
	backup = Instance.new("Folder"); backup.Name = NOM; backup.Parent = mb
	local retires = Instance.new("Folder"); retires.Name = "Retires"; retires.Parent = backup
	local parents = Instance.new("Folder"); parents.Name = "Parents"; parents.Parent = backup
	for i, e in liste do
		local ov = Instance.new("ObjectValue"); ov.Name = tostring(i); ov.Value = e.Part.Parent; ov.Parent = parents
		e.Part:SetAttribute("Map032_Idx", i)
		e.Part.Parent = retires
	end
end)
if rec then CH:FinishRecording(rec, ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel) end
if not ok then note("! ERREUR : " .. tostring(err)) else
	note(("[map032_08] ecrit : %d piece(s) retiree(s) (%d cubes PileSol, %d sangles), sauvegarde %s. Contrat intact."):format(#liste, #liste - nSanRetire, nSanRetire, NOM))
end
return fin()

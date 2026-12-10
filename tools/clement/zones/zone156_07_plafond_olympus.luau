--!nocheck
-- zone156_07 : deux CORRECTIFS apres le lot map030b + zone56_05 (DEV v2143), d'apres les captures z1_interieur_nord_v3 et z6_olympus_v3.
--   A. ZONE 1 : une moitie du plafond (et du mur de ce cote) reste lavande dans la Superette et le Kiosque : aucune PointLight n'y arrive (lumiere ambiante seule).
--      On ajoute 6 PointLight (#FFE2B8, Brightness 0,6, Range 60) sur des Attachments enfants de la piece Interior.Ceiling de chaque magasin, en grille 2 x 3
--      (x = +-28, z = -52 / 0 / +52 dans le repere de Bounds, 2 studs sous le plafond). Aucune piece creee ; rien dans Lighting.
--   B. OLYMPUS : apres zone56_05, les murs Mur_* sont ocre, mais les gros pans encore clairs derriere les colonnes (pieces lissees par zone56_05, attribut Z605_OrigColor)
--      paraissent lilas. Les pans verticaux (hauteur > 8 et largeur > 8) parmi ces pieces passent en pierre ocre #CDB48A ; les colonnes restent blanches.
-- MODE "POSER" / "RESTAURER" ; DRY_RUN = true d'abord. A : Attachments nommes Map030c_Lumiere_*, B : attribut Z607_OrigColor. Edit seulement, place DEV.

local MODE = "POSER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end
local CS = game:GetService("CollectionService")
local CH = game:GetService("ChangeHistoryService")
local map = workspace:FindFirstChild("Map")
local z1 = map and map:FindFirstChild("Zone_1")
local z6 = map and map:FindFirstChild("Zone_6")
if not (z1 and z6) then note("! Map/Zone_1 ou Map/Zone_6 absent"); return fin() end
local rec = (not DRY_RUN) and CH:TryBeginRecording("zone156_07 " .. MODE) or nil
local function finRec() if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end end

if MODE == "RESTAURER" then
	local nA, nB = 0, 0
	for _, d in z1:GetDescendants() do
		if d:IsA("Attachment") and d.Name:match("^Map030c_Lumiere_") then nA += 1; if not DRY_RUN then d:Destroy() end end
	end
	for _, p in z6:GetDescendants() do
		if p:IsA("BasePart") and p:GetAttribute("Z607_OrigColor") then
			nB += 1
			if not DRY_RUN then p.Color = p:GetAttribute("Z607_OrigColor"); p:SetAttribute("Z607_OrigColor", nil) end
		end
	end
	finRec()
	note(("RESTAURER%s : %d lumiere(s) retiree(s), %d piece(s) d'Olympus remises."):format(DRY_RUN and " (a sec)" or "", nA, nB))
	return fin()
end

-- A. lumieres de la zone 1
local nA = 0
for _, st in CS:GetTagged("NPCStore") do
	if st:IsDescendantOf(z1) then
		local ceil = st:FindFirstChild("Interior") and st.Interior:FindFirstChild("Ceiling")
		local b = st:FindFirstChild("Bounds", true)
		if not ceil or not b then note("! " .. st.Name .. " : Interior.Ceiling ou Bounds absent")
		elseif ceil:FindFirstChild("Map030c_Lumiere_1") then note("[DEJA] " .. st.Name .. " : lumieres deja posees")
		else
			local yb = ceil.Position.Y - ceil.Size.Y / 2 - 2
			local k = 0
			for _, lx in { -28, 28 } do
				for _, lz in { -52, 0, 52 } do
					k += 1
					local wp = b.CFrame:PointToWorldSpace(Vector3.new(lx, 0, lz))
					wp = Vector3.new(wp.X, yb, wp.Z)
					local lp = b.CFrame:PointToObjectSpace(wp)
					if math.abs(lp.X) > b.Size.X / 2 or math.abs(lp.Z) > b.Size.Z / 2 then note(("! %s : lumiere %d hors de Bounds"):format(st.Name, k)) end
					if not DRY_RUN then
						local a = Instance.new("Attachment"); a.Name = "Map030c_Lumiere_" .. k; a.Parent = ceil; a.WorldPosition = wp
						local l = Instance.new("PointLight"); l.Color = Color3.fromHex("#FFE2B8"); l.Brightness = 0.6; l.Range = 60; l.Shadows = false; l.Parent = a
					end
					nA += 1
				end
			end
			note(("A. %s : 6 lumieres a y %.2f (bas du plafond %.2f)."):format(st.Name, yb, yb + 2))
		end
	end
end

-- B. Olympus : pans verticaux clairs encore lilas
local todo = {}
for _, p in z6:GetDescendants() do
	if p:IsA("BasePart") and p:GetAttribute("Z605_OrigColor") and not p.Name:match("Colonne") and #CS:GetTags(p) == 0 then
		local s = p.Size
		local hor = math.max(s.X, s.Z)
		if s.Y > 8 and hor > 8 and p.Color ~= Color3.fromHex("#CDB48A") then todo[#todo + 1] = p end
	end
end
local noms = {}
for i = 1, math.min(8, #todo) do noms[i] = todo[i].Name end
note(("B. Olympus : %d pan(s) vertical(aux) en ocre (%s)."):format(#todo, table.concat(noms, ", ")))
if #todo == 0 then note("! aucun pan trouve : zone56_05 est-il pose ?") end

if not DRY_RUN then
	for _, p in todo do
		if p:GetAttribute("Z607_OrigColor") == nil then p:SetAttribute("Z607_OrigColor", p.Color) end
		p.Color = Color3.fromHex("#CDB48A")
		if p:IsA("UnionOperation") then p.UsePartColor = true end
	end
end
finRec()
note(("%s : %d lumiere(s), %d pan(s)."):format(DRY_RUN and "A SEC (rien n'a change)" or "ECRIT", nA, #todo))
return fin()

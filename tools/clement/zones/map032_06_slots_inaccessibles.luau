--!nocheck
-- map032_06 (MAP-032 points 2 et 6, retours de Clement du 12/12 : « un endroit de la map sans option pour prendre les coffres » + « revoir la taille des caisses »).
-- LECTURE SEULE : aucun changement, aucune sauvegarde. Pour chaque magasin PNJ (tag NPCStore, sinon nom STORE_*) sous Workspace/Map, pour chaque ShelfSlot_NN :
--   1. emplacements manquants (il en faut 10, ShelfSlot_01 a _10, Attachment) ;
--   2. dans Bounds ? (le serveur refuse une prise hors du volume Bounds, plus la tolerance) ;
--   3. espace libre au-dessus : un volume de colis actuel (1,8 x 1,2 x 1,4) puis agrandi (COLIS_GRAND, 4,4 x 3,0 x 3,4 = le plus grand colis propose x 2,4), tourne
--      comme le slot, pose sur le slot : liste des pieces qui y entrent (mur, meuble, tonneau, plafond bas) -> slot dans un mur, colis cache, colis agrandi qui deborde ;
--   4. acces : au moins un point de sol libre (capsule 2 x 4,2 x 2, sol qui porte, dans Bounds) a 2,5 a 5,5 studs du slot (invite de prise : 8 - 0,5 = 7,5 studs,
--      RequiresLineOfSight faux : seule la distance compte) ; sinon « INACCESSIBLE : invite jamais affichee » ;
--   5. support : la piece sous le slot (le presentoir) et sa taille, pour caler le facteur de taille des colis ; hauteur du slot au-dessus du sol (> 7 = hors de portee de saut) ;
--   6. invite masquee : une piece opaque, collisionnee, qui touche le slot lui-meme (le point de l'invite est DANS un volume).
-- Sortie : une ligne `!` par probleme (slot, magasin, raison) et un tableau des supports. Garde DEV (place 131580149465482), Edit sans Play.

local DEV_PLACE_ID = 131580149465482
local COLIS_PETIT = Vector3.new(1.8, 1.2, 1.4)
local COLIS_GRAND = Vector3.new(4.4, 3.0, 3.4)
local RAYONS = { 2.5, 4, 5.5 }
local ANGLES = 16

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement (131580149465482)"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end

local CS = game:GetService("CollectionService")
local map = workspace:FindFirstChild("Map")
if not map then note("! Workspace/Map absent"); return fin() end

local stores = {}
for _, d in map:GetDescendants() do
	if d:IsA("Model") and (CS:HasTag(d, "NPCStore") or d.Name:match("^STORE_")) and (d:FindFirstChild("Bounds") or d:FindFirstChild("Window")) then
		if not (d.Parent and d.Parent:IsA("Model") and d.Parent.Name:match("^STORE_")) then table.insert(stores, d) end
	end
end
table.sort(stores, function(a, b) return a:GetFullName() < b:GetFullName() end)
note(("== MAP-032 points 2 et 6 : %d magasin(s) PNJ lus (lecture seule)"):format(#stores))

local function halfY(p)
	local s, c = p.Size, p.CFrame
	return (math.abs(c.UpVector.Y) * s.Y + math.abs(c.RightVector.Y) * s.X + math.abs(c.LookVector.Y) * s.Z) / 2
end
local function opaque(p) return p.CanCollide or p.Transparency < 0.9 end
local function chemin(p, st) return (p:GetFullName():sub(#st:GetFullName() + 2)) end

local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local nProb, nSlots = 0, 0
local supports = {}
for _, st in stores do
	local bounds = st:FindFirstChild("Bounds")
	local slots = {}
	for _, d in st:GetDescendants() do
		local n = d:IsA("Attachment") and d.Name:match("^ShelfSlot_(%d%d)$")
		if n then slots[tonumber(n)] = d end
	end
	local manque = {}
	for i = 1, 10 do if not slots[i] then manque[#manque + 1] = string.format("%02d", i) end end
	note(("-- %s : %d/10 ShelfSlot%s"):format(chemin(st, map), 10 - #manque, #manque > 0 and (", manquants " .. table.concat(manque, ", ")) or ""))
	if #manque > 0 then nProb += 1; note(("! %s : ShelfSlot manquant(s) %s"):format(st.Name, table.concat(manque, ", "))) end
	local exclus = {}
	for _, n in { "Window", "WindowFractured", "Shutter" } do
		local x = st:FindFirstChild(n)
		if x then exclus[#exclus + 1] = x end
	end
	local function filtre(extra)
		local t = table.clone(exclus)
		if extra then t[#t + 1] = extra end
		return t
	end
	for i = 1, 10 do
		local att = slots[i]
		if not att then continue end
		nSlots += 1
		local pos, cf = att.WorldPosition, att.WorldCFrame
		local probs = {}
		-- 2. Bounds
		if bounds and bounds:IsA("BasePart") then
			local l = bounds.CFrame:PointToObjectSpace(pos)
			if math.abs(l.X) > bounds.Size.X / 2 + 0.5 or math.abs(l.Y) > bounds.Size.Y / 2 + 0.5 or math.abs(l.Z) > bounds.Size.Z / 2 + 0.5 then
				probs[#probs + 1] = ("HORS Bounds (local %.1f ; %.1f ; %.1f)"):format(l.X, l.Y, l.Z)
			end
		end
		-- 6. invite masquee / 3. espace libre
		params.FilterDescendantsInstances = filtre(att.Parent:IsA("BasePart") and att.Parent or nil)
		local function bloquants(taille)
			local rot = cf.Rotation
			local centre = CFrame.new(pos + Vector3.new(0, taille.Y / 2 + 0.05, 0)) * rot
			local res = {}
			for _, p in workspace:GetPartBoundsInBox(centre, taille, params) do
				if opaque(p) and p.Name ~= "Bounds" and not CS:HasTag(p, "SafeZone") and not p.Name:match("^Plot_") and not p.Name:match("^Colis_Temoin") then
					local bas = p.Position.Y - halfY(p)
					local haut = p.Position.Y + halfY(p)
					if haut > pos.Y + 0.15 and bas < pos.Y + taille.Y then res[#res + 1] = p end
				end
			end
			return res
		end
		local bp, bg = bloquants(COLIS_PETIT), bloquants(COLIS_GRAND)
		local function noms(l) local t = {}; for k, p in l do if k <= 3 then t[#t + 1] = chemin(p, st) end end; return table.concat(t, ", ") .. (#l > 3 and (" (+" .. (#l - 3) .. ")") or "") end
		if #bp > 0 then probs[#probs + 1] = "SLOT DANS UNE PIECE / colis cache : " .. noms(bp) end
		if #bp == 0 and #bg > 0 then probs[#probs + 1] = "colis agrandi (" .. tostring(COLIS_GRAND) .. ") deborde sur : " .. noms(bg) end
		-- 5. support
		rayParams.FilterDescendantsInstances = filtre(att.Parent:IsA("BasePart") and att.Parent or nil)
		local hit = workspace:Raycast(pos + Vector3.new(0, 0.25, 0), Vector3.new(0, -4, 0), rayParams)
		local support = hit and hit.Instance
		if support and support.Name:match("^Plot_") then
			rayParams.FilterDescendantsInstances = filtre(support)
			hit = workspace:Raycast(pos + Vector3.new(0, 0.25, 0), Vector3.new(0, -4, 0), rayParams)
			support = hit and hit.Instance
		end
		local sol = workspace:Raycast(pos + Vector3.new(0, 0.25, 0), Vector3.new(0, -40, 0), rayParams)
		local haut = sol and (pos.Y - sol.Position.Y) or nil
		if haut and haut > 7 then probs[#probs + 1] = ("slot a %.1f studs du sol (> 7, hors de portee de saut)"):format(haut) end
		supports[#supports + 1] = ("%s ShelfSlot_%02d : support %s (%s) dessus %.1f x %.1f, slot a %s du sol"):format(st.Name, i, support and chemin(support, st) or "AUCUN", support and support.ClassName or "-", support and support.Size.X or 0, support and support.Size.Z or 0, haut and ("%.1f"):format(haut) or "?")
		-- 4. acces
		local ok = false
		local dedans = function(pt)
			if not (bounds and bounds:IsA("BasePart")) then return true end
			local l = bounds.CFrame:PointToObjectSpace(pt)
			return math.abs(l.X) <= bounds.Size.X / 2 and math.abs(l.Z) <= bounds.Size.Z / 2
		end
		-- 12/12 (apres le lot DEV) : le rayon de sol ignore les pieces non collisionnees (RespectCanCollide), sinon un decor decoratif sans collision comptait
		-- comme sol refuse. map032_07 reprend ce test et diagnostique/corrige un acces barre.
		local accParams = RaycastParams.new()
		accParams.FilterType = Enum.RaycastFilterType.Exclude
		accParams.FilterDescendantsInstances = filtre(att.Parent:IsA("BasePart") and att.Parent or nil)
		accParams.RespectCanCollide = true
		for _, r in RAYONS do
			for a = 0, ANGLES - 1 do
				local ang = a / ANGLES * math.pi * 2
				local p0 = pos + Vector3.new(math.cos(ang) * r, 1.5, math.sin(ang) * r)
				local fl = workspace:Raycast(p0, Vector3.new(0, -14, 0), accParams)
				if fl and fl.Instance.CanCollide and dedans(fl.Position) and math.abs(fl.Position.Y - pos.Y) <= 8 then
					local cap = CFrame.new(fl.Position + Vector3.new(0, 2.3, 0))
					local libre = true
					for _, p in workspace:GetPartBoundsInBox(cap, Vector3.new(2, 4.2, 2), params) do
						if p.CanCollide and p ~= fl.Instance and p.Name ~= "Bounds" and not CS:HasTag(p, "SafeZone") and not p.Name:match("^Plot_") then libre = false; break end
					end
					if libre then ok = true; break end
				end
			end
			if ok then break end
		end
		if not ok then probs[#probs + 1] = "INACCESSIBLE : aucun point de sol libre a 2,5-5,5 studs, l'invite de prise n'apparait jamais" end
		for _, pr in probs do nProb += 1; note(("! %s ShelfSlot_%02d : %s"):format(st.Name, i, pr)) end
	end
end

note("")
note("== Supports (presentoirs) : piece sous chaque slot, pour caler la taille des colis")
for _, s in supports do note("   " .. s) end
note(("[map032_06] %d magasin(s), %d slot(s) lus, %d probleme(s) (lignes « ! »). Lecture seule : rien n'a ete ecrit."):format(#stores, nSlots, nProb))
return fin()

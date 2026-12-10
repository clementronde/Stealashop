--!nocheck
-- MAP-032 : DIAGNOSTIC en lecture seule (rien n'est modifie), apres la revue DA du 10/12 sur MAP029_couloir :
--   A. zone 6 (Olympus, Sparte) : « bloc gris trapezoidal au fond de l'allee » -> liste des pieces grises (saturation < 0,12) de plus de 10 studs
--      dans la salle de chaque magasin de la zone 6, avec chemin, position locale (u, y, d) et taille ;
--   B. zone 2 (navires) : « porte collee a un rayon mural » -> liste des pieces a moins de 1,5 stud de la boite de Door (hors Door et DoorFrame).
-- A lancer en Edit dans le DEV, sans Play. La sortie sert a ecrire la retouche.

local CS = game:GetService("CollectionService")
local out = {}
local function note(s) out[#out + 1] = s; print(s) end
local map = workspace:FindFirstChild("Map")
if not map then return "Map absent" end

local function zoneDe(st)
	local a = st
	while a and a.Parent ~= map do a = a.Parent end
	return a and a.Name or "?"
end
local function aabb(p)
	local cf, sz = p.CFrame, p.Size
	local r = cf.RightVector:Abs() * sz.X + cf.UpVector:Abs() * sz.Y + cf.LookVector:Abs() * sz.Z
	return cf.Position - r / 2, cf.Position + r / 2
end

for _, st in CS:GetTagged("NPCStore") do
	if not st:IsDescendantOf(map) then continue end
	local z = zoneDe(st)
	local b = st:FindFirstChild("Bounds")
	local bcf = b and b.CFrame or st:GetPivot()
	if z == "Zone_6" then
		note("== A. " .. st:GetFullName())
		local n = 0
		for _, p in st:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 0.95 and p.Name ~= "Bounds" then
				local h, s, v = p.Color:ToHSV()
				local big = math.max(p.Size.X, p.Size.Y, p.Size.Z) > 10
				local lp = bcf:PointToObjectSpace(p.Position)
				local dedans = b == nil or (math.abs(lp.X) < b.Size.X / 2 and math.abs(lp.Z) < b.Size.Z / 2)
				if s < 0.12 and v > 0.25 and v < 0.75 and big and dedans then
					n += 1
					note(("   %s [%s %s] local (%.1f, %.1f, %.1f) taille %.1f x %.1f x %.1f couleur #%s"):format(p:GetFullName(), p.ClassName, p.Material.Name, lp.X, lp.Y, lp.Z, p.Size.X, p.Size.Y, p.Size.Z, p.Color:ToHex()))
					if n >= 15 then note("   ... (15 premiers)"); break end
				end
			end
		end
		if n == 0 then note("   aucune piece grise > 10 studs dans la salle.") end
	elseif z == "Zone_2" then
		local door = st:FindFirstChild("Door", true)
		note("== B. " .. st:GetFullName() .. (door and "" or " : Door introuvable"))
		if door then
			local dmin, dmax
			local parts = door:IsA("BasePart") and { door } or {}
			for _, d in door:GetDescendants() do if d:IsA("BasePart") then parts[#parts + 1] = d end end
			for _, p in parts do
				local a, c = aabb(p)
				dmin = dmin and dmin:Min(a) or a; dmax = dmax and dmax:Max(c) or c
			end
			if dmin then
				dmin -= Vector3.one * 1.5; dmax += Vector3.one * 1.5
				local n = 0
				for _, p in st:GetDescendants() do
					if p:IsA("BasePart") and p.Transparency < 0.95 and p ~= door and not p:IsDescendantOf(door) and not p.Name:match("^DoorFrame") and not p:FindFirstAncestor("DoorFrame") and p.Name ~= "Bounds" and p.Name ~= "Floor" then
						local a, c = aabb(p)
						if a.X < dmax.X and c.X > dmin.X and a.Y < dmax.Y and c.Y > dmin.Y and a.Z < dmax.Z and c.Z > dmin.Z then
							n += 1
							local lp = bcf:PointToObjectSpace(p.Position)
							note(("   %s [%s] local (%.1f, %.1f, %.1f) taille %.1f x %.1f x %.1f"):format(p:GetFullName(), p.ClassName, lp.X, lp.Y, lp.Z, p.Size.X, p.Size.Y, p.Size.Z))
							if n >= 20 then note("   ... (20 premiers)"); break end
						end
					end
				end
				local ld = bcf:PointToObjectSpace((dmin + dmax) / 2)
				note(("   (Door : centre local (%.1f, %.1f, %.1f)) ; %d piece(s) a moins de 1,5 stud."):format(ld.X, ld.Y, ld.Z, n))
			end
		end
	end
end
return table.concat(out, "\n")

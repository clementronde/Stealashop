-- zfight_check.luau — repère (et corrige sur demande) le z-fighting dans un dossier de Studio.
-- Coller dans la barre de commande, puis :
--   _G.ZFight(workspace._PROTO_VIDEO_MAP)        -> compte seulement (rien ne change)
--   _G.ZFight(workspace._PROTO_VIDEO_MAP, true)  -> corrige, puis recompte
-- Une paire « à risque » = deux faces de deux pièces visibles, sur le même plan (écart < 0,005 stud),
-- tournées du même côté, qui se chevauchent sur plus de 0,01 stud². Ce sont elles qui scintillent.
-- La correction pousse la face de la plus petite des deux pièces de 0,03 stud vers l'extérieur
-- (taille +0,03 sur cet axe, position +0,015), et recommence tant qu'il reste des paires (10 tours au plus).
-- Pièces lues : Parts en bloc alignées sur les axes (les cylindres, boules et coins sont ignorés),
-- Transparency < 1. Les MeshParts et Unions sont ignorés.
local EPS, MIN_AREA, PUSH = 0.005, 0.01, 0.03

local function aligned(cf)
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	for _, v in { r, u, l } do
		local ax = math.max(math.abs(v.X), math.abs(v.Y), math.abs(v.Z))
		if ax < 0.9999 then return false end
	end
	return true
end
local function collect(root)
	local list = {}
	for _, p in root:GetDescendants() do
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Transparency < 1 and aligned(p.CFrame) then
			local cf, sz = p.CFrame, p.Size
			local half = (cf.RightVector * sz.X):Abs() / 2 + (cf.UpVector * sz.Y):Abs() / 2 + (cf.LookVector * sz.Z):Abs() / 2
			table.insert(list, { p = p, lo = cf.Position - half, hi = cf.Position + half })
		end
	end
	return list
end
local AX = { "X", "Y", "Z" }
local OTHER = { X = { "Y", "Z" }, Y = { "X", "Z" }, Z = { "X", "Y" } }
local function pairsOf(list)
	local buckets = {}
	for i, e in list do
		for _, a in AX do
			for _, s in { -1, 1 } do
				local c = s < 0 and e.lo[a] or e.hi[a]
				local k = a .. s .. ":" .. math.floor(c / EPS + 0.5)
				buckets[k] = buckets[k] or {}
				table.insert(buckets[k], { i = i, a = a, s = s, c = c })
			end
		end
	end
	local found, seen = {}, {}
	for _, b in buckets do
		if #b > 1 then
			for x = 1, #b - 1 do
				for y = x + 1, #b do
					local f, g = b[x], b[y]
					if f.i ~= g.i and math.abs(f.c - g.c) < EPS then
						local A, B = list[f.i], list[g.i]
						local o = OTHER[f.a]
						local w = math.min(A.hi[o[1]], B.hi[o[1]]) - math.max(A.lo[o[1]], B.lo[o[1]])
						local h = math.min(A.hi[o[2]], B.hi[o[2]]) - math.max(A.lo[o[2]], B.lo[o[2]])
						local key = math.min(f.i, g.i) .. "/" .. math.max(f.i, g.i) .. f.a .. f.s
						if w > 0 and h > 0 and w * h > MIN_AREA and not seen[key] then
							seen[key] = true
							table.insert(found, { A = A, B = B, a = f.a, s = f.s, area = w * h })
						end
					end
				end
			end
		end
	end
	return found
end
local function vol(e) local d = e.hi - e.lo return d.X * d.Y * d.Z end
local function push(e, a, s)
	local p = e.p
	local cf = p.CFrame
	-- axe local de la pièce qui correspond à l'axe du monde a
	local wv = Vector3.new(a == "X" and 1 or 0, a == "Y" and 1 or 0, a == "Z" and 1 or 0)
	local locals = { { "X", cf.RightVector }, { "Y", cf.UpVector }, { "Z", cf.LookVector } }
	for _, lv in locals do
		if math.abs(lv[2]:Dot(wv)) > 0.99 then
			local sz = p.Size
			p.Size = Vector3.new(sz.X + (lv[1] == "X" and PUSH or 0), sz.Y + (lv[1] == "Y" and PUSH or 0), sz.Z + (lv[1] == "Z" and PUSH or 0))
			p.CFrame = cf + wv * (s * PUSH / 2)
			break
		end
	end
end
_G.ZFight = function(root, fix)
	local before = #pairsOf(collect(root))
	if not fix then return before end
	local moved = 0
	for _ = 1, 10 do
		local list = collect(root)
		local found = pairsOf(list)
		if #found == 0 then break end
		local done = {}
		for _, f in found do
			local e = vol(f.A) <= vol(f.B) and f.A or f.B
			done[e.p] = done[e.p] or {}
			local k = f.a .. f.s
			if not done[e.p][k] then done[e.p][k] = true push(e, f.a, f.s) moved += 1 end
		end
	end
	local after = #pairsOf(collect(root))
	return before, after, moved
end
return "ZFight prêt"

--!nocheck
-- liste_surfacegui_sans_distance.luau — pour le chef UI (audit fps, 29/11) : les SurfaceGui de la Map sans MaxDistance
-- (0 = dessinés à toute distance). Mesure du chef Map en Edit : avec une MaxDistance de 120, −10 à −30 % de draw calls de
-- la scène en zones 3 à 6. Lecture seule : rend la liste (chemin, pièce, PixelsPerStud) et un résumé par sorte.
local out, sortes = {}, {}
for _, z in workspace.Map:GetChildren() do
	if z.Name:match("^Zone_") then
		for _, d in z:GetDescendants() do
			if d:IsA("SurfaceGui") and d.MaxDistance == 0 then
				table.insert(out, d:GetFullName():gsub("^Workspace%.", "") .. "\t" .. (d.Parent and d.Parent.Name or "?") .. "\t" .. tostring(d.PixelsPerStud))
				local k = d.Name .. " sur " .. (d.Parent and d.Parent.Name:gsub("_%d+$", "") or "?")
				sortes[k] = (sortes[k] or 0) + 1
			end
		end
	end
end
table.sort(out)
local s = {} for k, v in sortes do table.insert(s, { k, v }) end table.sort(s, function(a, b) return a[2] > b[2] end)
local r = {} for i = 1, math.min(30, #s) do table.insert(r, s[i][2] .. " × " .. s[i][1]) end
return #out .. " SurfaceGui sans distance\n" .. table.concat(r, "\n") .. "\n\n" .. table.concat(out, "\n")

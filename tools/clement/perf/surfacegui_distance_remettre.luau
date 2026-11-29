--!nocheck
-- surfacegui_distance_remettre.luau — retour en arrière de surfacegui_distance.luau (couloir) et de
-- surfacegui_distance_hub.luau (hub, parcelles et leurs gabarits, arches, mur de nuit) : chaque SurfaceGui du Workspace
-- ou de ReplicatedStorage/Assets/Plots qui porte l'attribut `MaxDistanceAvant` reprend cette valeur (0 = à toute
-- distance), et l'attribut est retiré. Barre de commande, en Edit.
local n = 0
local roots = { workspace }
local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
local plots = assets and assets:FindFirstChild("Plots")
if plots then
	table.insert(roots, plots)
end
for _, root in roots do
	for _, g in root:GetDescendants() do
		if g:IsA("SurfaceGui") then
			local v = g:GetAttribute("MaxDistanceAvant")
			if typeof(v) == "number" then
				g.MaxDistance = v
				g:SetAttribute("MaxDistanceAvant", nil)
				n += 1
			end
		end
	end
end
return n .. " SurfaceGui remis à leur distance d'avant"

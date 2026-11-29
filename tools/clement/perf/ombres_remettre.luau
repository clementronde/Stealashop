--!nocheck
-- ombres_remettre.luau — remet CastShadow = true sur les pièces coupées par ombres_map.luau,
-- d'après les chemins rangés dans ServerStorage/MapBackups/Map_ombres_coupees_2026-11-29 (StringValues Liste_NNN).
-- Un chemin peut désigner plusieurs pièces de même nom sous le même parent : toutes reprennent leur ombre.
-- _G.OMBRES_LISTE = "Map_ombres_hub_passe2_2026-11-29" pour remettre une autre liste (par défaut, la 1re passe)
local f = game.ServerStorage.MapBackups:FindFirstChild(_G.OMBRES_LISTE or "Map_ombres_coupees_2026-11-29")
if not f then return "pas de liste" end
local done, missing = 0, 0
for _, sv in f:GetChildren() do
	if sv:IsA("StringValue") then
		for path in string.gmatch(sv.Value, "[^\n]+") do
			local parts = string.split(path, ".")
			local cur = { game }
			for i = 1, #parts do
				local nxt = {}
				for _, c in cur do
					if i == 1 and parts[1] == "Workspace" then table.insert(nxt, workspace)
					else for _, ch in c:GetChildren() do if ch.Name == parts[i] then table.insert(nxt, ch) end end end
				end
				cur = nxt
				if #cur == 0 then break end
			end
			if #cur == 0 then missing += 1 end
			for _, p in cur do if p:IsA("BasePart") and not p.CastShadow then p.CastShadow = true done += 1 end end
		end
		task.wait()
	end
end
return "ombres remises : " .. done .. " ; chemins introuvables : " .. missing

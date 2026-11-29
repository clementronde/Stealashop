--!nocheck
-- decor_cache_remettre.luau — remet à sa place le décor rangé par decor_cache_map.luau dans
-- ServerStorage/MapBackups/Map_decor_cache_2026-11-29 : chaque pièce retourne sous son _Parent (chemin d'origine),
-- ses tags notés dans _Tags sont reposés, les deux attributs sont retirés.
-- _G.DECOR_REMETTRE_FILTRE = "Zone_3" (facultatif) pour ne remettre qu'une partie (chemin d'origine qui contient ce texte).
local CS = game:GetService("CollectionService")
local f = game.ServerStorage.MapBackups:FindFirstChild("Map_decor_cache_2026-11-29")
if not f then return "rien à remettre" end
local filtre = _G.DECOR_REMETTRE_FILTRE
local function resolve(path)
	local cur = nil
	for i, nm in string.split(path, ".") do
		if i == 1 then cur = (nm == "Workspace") and workspace or game:FindFirstChild(nm)
		else cur = cur and cur:FindFirstChild(nm) end
		if not cur then return nil end
	end
	return cur
end
local back, lost = 0, 0
for i, p in f:GetChildren() do
	local path = p:GetAttribute("_Parent")
	if path and (not filtre or path:find(filtre, 1, true)) then
		local parent = resolve(path)
		if parent then
			local t = p:GetAttribute("_Tags")
			if t then for x in string.gmatch(t, "[^,]+") do CS:AddTag(p, x) end p:SetAttribute("_Tags", nil) end
			p:SetAttribute("_Parent", nil)
			p.Parent = parent
			back += 1
		else lost += 1 end
	end
	if i % 500 == 0 then task.wait() end
end
return "remises : " .. back .. " ; parent introuvable : " .. lost

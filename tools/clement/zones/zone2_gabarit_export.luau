--!nocheck
-- zone2_gabarit_export.luau — LECTURE SEULE : exporte les pièces de Workspace/_PROTO_ZONE2_PIRATE en JSON pour le rendu Blender
-- (MAP-002). Rien n'est créé ni modifié. Imprime le JSON en morceaux de moins de 15 000 caractères, chacun précédé de « [EXPORT n/N] » ;
-- l'exécutant copie toute la sortie dans un fichier texte, puis lance (hors Studio) :
--   python StealAShop-Art\References\Map\Zones\Zone2_pirate\gabarit_v2\_src\assemble_export.py <sortie.txt> <pieces.json>
-- Format d'une pièce : name, parent (nom du dossier direct), shape (Block, Ball, Cylinder, Wedge...), size [x,y,z], cframe (12 nombres :
-- x, y, z puis la matrice de rotation ligne par ligne), color [r,g,b] (0..255), transparency, material.

local ROOT = workspace:FindFirstChild("_PROTO_ZONE2_PIRATE")
assert(ROOT, "[EXPORT] Workspace/_PROTO_ZONE2_PIRATE introuvable")
local LIMIT = 14000

local function num(v)
	local s = string.format("%.3f", v)
	s = s:gsub("0+$", ""):gsub("%.$", "")
	if s == "-0" or s == "" then s = "0" end
	return s
end
local function esc(s) return (s:gsub('[\\"]', "\%0")) end
local function enumName(e)
	local s = tostring(e)
	return s:match("%.(%w+)$") or s
end

local pieces = {}
for _, p in ROOT:GetDescendants() do
	if p:IsA("BasePart") and not p:IsA("Terrain") then
		local c = { p.CFrame:GetComponents() }
		local cf = {}
		for i = 1, 12 do cf[i] = num(c[i]) end
		local shape = "Block"
		if p:IsA("Part") then shape = enumName(p.Shape) end
		table.insert(pieces, string.format('{"name":"%s","parent":"%s","shape":"%s","size":[%s,%s,%s],"cframe":[%s],"color":[%d,%d,%d],"transparency":%s,"material":"%s"}',
			esc(p.Name), esc(p.Parent and p.Parent.Name or ""), shape, num(p.Size.X), num(p.Size.Y), num(p.Size.Z), table.concat(cf, ","),
			math.floor(p.Color.R * 255 + 0.5), math.floor(p.Color.G * 255 + 0.5), math.floor(p.Color.B * 255 + 0.5), num(p.Transparency), enumName(p.Material)))
	end
end

local chunks, cur, len = {}, {}, 0
for _, s in ipairs(pieces) do
	if len + #s + 1 > LIMIT and #cur > 0 then
		table.insert(chunks, cur)
		cur, len = {}, 0
	end
	table.insert(cur, s)
	len += #s + 1
end
if #cur > 0 then table.insert(chunks, cur) end
for i, ch in ipairs(chunks) do
	print(string.format("[EXPORT %d/%d]\n[%s]", i, #chunks, table.concat(ch, ",")))
end
print(string.format("[EXPORT FIN] %d pieces en %d morceaux", #pieces, #chunks))

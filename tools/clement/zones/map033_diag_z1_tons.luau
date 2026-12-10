--!nocheck
-- MAP-033 : DIAGNOSTIC en lecture seule (rien n est modifie), apres map030 v4 (captures MAP030_tons_v2) ; partie B (lumieres) sur les 12 magasins :
-- en zone 1, une moitie du plafond et un mur restent lavande, et le creme parait rose. Ce script liste, pour la Superette et le Kiosque :
--   A. les grandes pieces visibles de la salle (> 20 studs) : chemin, classe, couleur, matiere, Texture/Decal et leur Color3, attribut Map030_OrigColor ;
--   B. toutes les lumieres (PointLight, SurfaceLight, SpotLight) du magasin : parent, couleur, Brightness, Range ;
--   C. les Atmosphere / ColorCorrection / Sky hors de Lighting (il ne doit pas y en avoir).
-- A lancer en Edit dans le DEV, sans Play.

local CS = game:GetService("CollectionService")
local out = {}
local function note(s) out[#out + 1] = s; print(s) end
local map = workspace:FindFirstChild("Map")
if not map then return "Map absent" end
local ZONES_A = { Zone_1 = true } -- partie A (grandes pieces) : zone 1 seulement ; partie B (lumieres) : les 12 magasins
local function zoneDe(st) local a = st; while a and a.Parent ~= map do a = a.Parent end; return a and a.Name or "?" end

for _, st in CS:GetTagged("NPCStore") do
	if not st:IsDescendantOf(map) then continue end
	local zA = ZONES_A[zoneDe(st)] == true
	local b = st:FindFirstChild("Bounds")
	local bcf = b and b.CFrame or st:GetPivot()
	note("== " .. st:GetFullName())
	if zA then note("  A. grandes pieces de la salle :") end
	local n = 0
	for _, p in (zA and st:GetDescendants() or {}) do
		if p:IsA("BasePart") and p.Transparency < 0.95 and p.Name ~= "Bounds" then
			local lp = bcf:PointToObjectSpace(p.Position)
			local dedans = b == nil or (math.abs(lp.X) < b.Size.X / 2 + 3 and math.abs(lp.Z) < b.Size.Z / 2 + 3)
			if dedans and math.max(p.Size.X, p.Size.Y, p.Size.Z) > 20 then
				n += 1
				local tex = {}
				for _, t in p:GetChildren() do
					if t:IsA("Decal") then tex[#tex + 1] = ("%s #%s tr %.2f"):format(t.ClassName, t.Color3:ToHex(), t.Transparency) end
				end
				local upc = p:IsA("UnionOperation") and (" UsePartColor=" .. tostring(p.UsePartColor)) or ""
				note(("   %s [%s %s%s] #%s local (%.1f, %.1f, %.1f) taille %.1f x %.1f x %.1f%s%s"):format(
					p:GetFullName(), p.ClassName, p.Material.Name, upc, p.Color:ToHex(), lp.X, lp.Y, lp.Z, p.Size.X, p.Size.Y, p.Size.Z,
					#tex > 0 and (" ; " .. table.concat(tex, ", ")) or "", p:GetAttribute("Map030_OrigColor") and " (recolore par map030)" or ""))
				if n >= 40 then note("   ... (40 premieres)"); break end
			end
		end
	end
	note("  B. lumieres :")
	local nl = 0
	for _, l in st:GetDescendants() do
		if l:IsA("Light") then
			nl += 1
			if nl <= 12 then
				note(("   %s [%s] #%s Brightness %.2f Range %.1f Enabled %s"):format(l:GetFullName(), l.ClassName, l.Color:ToHex(), l.Brightness, l.Range or 0, tostring(l.Enabled)))
			end
		end
	end
	note(("   %d lumiere(s) en tout."):format(nl))
end
local nfx = 0
for _, d in workspace:GetDescendants() do
	if d:IsA("Atmosphere") or d:IsA("ColorCorrectionEffect") or d:IsA("Sky") then nfx += 1; note("  C. " .. d:GetFullName() .. " [" .. d.ClassName .. "]") end
end
note(("  C. %d effet(s) d'ambiance hors Lighting."):format(nfx))
return table.concat(out, "\n")

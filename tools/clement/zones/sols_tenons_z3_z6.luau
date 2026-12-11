--!nocheck
-- SOLS EN TENONS (STUDS) DES ZONES 3 A 6 (11/12, demande de Clement : « a partir de la zone 3, les sols ne sont plus en tenons »).
-- Recette des sols en tenons du hub et de la zone 1 (relevee le 11/12 dans le DEV) :
--   Material = Plastic  +  MaterialVariant = "Studs"   (MaterialService/Studs : base Plastic, ColorMap rbxassetid://95120777733359,
--   StudsPerTile 1). Aucune Texture ni Decal ; TopSurface Smooth ; la Color de la piece est gardee (la variante la multiplie).
--   Hub : 52 grandes dalles, zone 1 : 39, zone 3 : 69 (Z3_Repasse/Sol_Dalles, Z3_Retouches/Route : deja en tenons).
-- Ce script applique la meme recette aux sols de zone 3 a 6 qui ne l'ont pas (neige, herbe, terre, dalles, beton, ardoise, calcaire, marbre...) :
-- seulement Material et MaterialVariant. JAMAIS la Color. Les pieces Neon, Glass, ForceField, Water, SmoothPlastic (marquages) et celles a SurfaceAppearance sont laissees.
-- Sont des « sols » : les Parts (pas MeshPart ni Union) des dossiers de SOLS ci-dessous, a plat (|Orientation.X| et |Z| < 1), de
-- 10 studs d'epaisseur au plus, dont le dessus est entre y -8 et 3, hors magasins (STORE_*), hors fond/ciel/skyline.
-- Chaque piece change garde son ancien etat dans les attributs AvantMaterial et AvantMaterialVariant (retour : MODE = "RESTAURER").
-- DRY_RUN = true par defaut : releve par zone et par dossier (avant -> apres, nombre et surface), rien n'est ecrit.
-- Garde DEV, Edit seulement. Ne touche NI aux 4 dossiers d'Ironix, NI au Lighting, NI a un tag, une couleur ou un script.
local DRY_RUN = true
local MODE = "APPLIQUER" -- "APPLIQUER" | "RESTAURER"

local DEV_PLACE_ID = 131580149465482
local VARIANT = "Studs"
local THICK_MAX = 10
local TOP_MIN, TOP_MAX = -8, 3
-- dossiers de sols (chemin sous Workspace/Map) ; un dossier absent est signale, jamais une erreur
local SOLS = {
	{ zone = "Zone_3", paths = { "Sol", "Z3_Rue/Rue", "Z3_Facades/Sol_Fond" } },
	{ zone = "Zone_4", paths = { "Sol" } },
	{ zone = "Zone_5", paths = { "Sol", "Retouches_02/Chaussee_Plaques", "Retouches_04/Rue", "Retouches_04/Cotes" } },
	{ zone = "Zone_6", paths = { "Sol", "Retouches/Sol", "Retouches_03/Rue", "Retouches_03/Cotes" } },
}
-- SmoothPlastic = peinture au sol (traits, passages, marquages) : comme en zone 1 (StartLine_Cell), elle reste lisse
local SKIP_MATERIAL = { [Enum.Material.Neon] = true, [Enum.Material.Glass] = true, [Enum.Material.ForceField] = true, [Enum.Material.Water] = true, [Enum.Material.SmoothPlastic] = true }
local YIELD_EVERY = 400

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end

if game.PlaceId ~= DEV_PLACE_ID then note("[SOLS] STOP : ce n'est pas le DEV (PlaceId " .. tostring(game.PlaceId) .. ")") return fin() end
if game:GetService("RunService"):IsRunning() then note("[SOLS] STOP : Play en cours (Edit seulement)") return fin() end
local Map = workspace:FindFirstChild("Map")
if not Map then note("[SOLS] STOP : Workspace/Map introuvable") return fin() end
local MS = game:GetService("MaterialService")
local variant = MS:FindFirstChild(VARIANT)
if not (variant and variant:IsA("MaterialVariant") and variant.BaseMaterial == Enum.Material.Plastic) then
	note("[SOLS] STOP : MaterialService/" .. VARIANT .. " (MaterialVariant de base Plastic) introuvable")
	return fin()
end

local function find(root, path)
	local cur = root
	for seg in path:gmatch("[^/]+") do
		cur = cur and cur:FindFirstChild(seg)
	end
	return cur
end
local function inStore(p)
	local cur = p.Parent
	while cur and cur ~= Map do
		if cur.Name:sub(1, 6) == "STORE_" or cur.Name == "Interior" or cur.Name == "Interieur" then return true end
		cur = cur.Parent
	end
	return false
end
local function isFloor(p)
	if not p:IsA("Part") or p:IsA("WedgePart") or p:IsA("CornerWedgePart") or p:IsA("TrussPart") then return false end
	if p.Shape ~= Enum.PartType.Block then return false end
	if p.Transparency >= 0.95 then return false end
	if SKIP_MATERIAL[p.Material] then return false end
	if p:FindFirstChildWhichIsA("SurfaceAppearance") then return false end
	local o = p.Orientation
	if math.abs(o.X) >= 1 or math.abs(o.Z) >= 1 then return false end
	if p.Size.Y > THICK_MAX then return false end
	local top = p.Position.Y + p.Size.Y / 2
	if top < TOP_MIN or top > TOP_MAX then return false end
	return not inStore(p)
end

if MODE == "RESTAURER" then
	local n = 0
	for _, d in ipairs(Map:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("AvantMaterial") ~= nil then
			n += 1
			if not DRY_RUN then
				d.Material = Enum.Material[d:GetAttribute("AvantMaterial")]
				d.MaterialVariant = d:GetAttribute("AvantMaterialVariant") or ""
				d:SetAttribute("AvantMaterial", nil)
				d:SetAttribute("AvantMaterialVariant", nil)
			end
		end
	end
	note(("[SOLS] RESTAURER : %d pieces %s"):format(n, DRY_RUN and "(DRY_RUN, rien ecrit)" or "remises"))
	return fin()
end

local total, already, skipped, area = 0, 0, 0, 0
local byGroup, jobs = {}, {}
local colorBefore = {}
for _, z in ipairs(SOLS) do
	local zf = Map:FindFirstChild(z.zone)
	if not zf then note("[SOLS] ! " .. z.zone .. " introuvable") else
		for _, path in ipairs(z.paths) do
			local f = find(zf, path)
			if not f then note(("[SOLS] ! %s/%s introuvable"):format(z.zone, path)) else
				local list = f:IsA("BasePart") and { f } or f:GetDescendants()
				local key = z.zone .. "/" .. path
				local g = { n = 0, done = 0, area = 0, before = {} }
				byGroup[#byGroup + 1] = { key = key, g = g }
				for _, p in ipairs(list) do
					if p:IsA("BasePart") then
						if isFloor(p) then
							if p.Material == Enum.Material.Plastic and p.MaterialVariant == VARIANT then
								g.done += 1; already += 1
							else
								g.n += 1; total += 1
								local a = p.Size.X * p.Size.Z
								g.area += a; area += a
								local k = p.Material.Name .. (p.MaterialVariant ~= "" and ("+" .. p.MaterialVariant) or "")
								g.before[k] = (g.before[k] or 0) + 1
								jobs[#jobs + 1] = p
								colorBefore[p] = p.Color
							end
						else
							skipped += 1
						end
					end
				end
			end
		end
	end
end
for _, e in ipairs(byGroup) do
	local parts = {}
	for k, n in pairs(e.g.before) do parts[#parts + 1] = k .. " x" .. n end
	table.sort(parts)
	note(("[SOLS] %-34s a changer %4d (%6.0f studs2), deja en tenons %3d  | avant : %s"):format(e.key, e.g.n, e.g.area, e.g.done, #parts > 0 and table.concat(parts, ", ") or "-"))
end
note(("[SOLS] TOTAL : %d sols a passer en Plastic + %s (%.0f studs2), %d deja en tenons, %d pieces ignorees (pas des sols : murs, Neon, MeshPart, magasins...)"):format(total, VARIANT, area, already, skipped))
note("[SOLS] apres : Material Plastic, MaterialVariant " .. VARIANT .. " ; Color inchangee (le script n'ecrit jamais Color)")

if DRY_RUN then
	note("[SOLS] DRY_RUN : rien n'est ecrit.")
	return fin()
end

-- Ecriture
local changedColors = 0
for i, p in ipairs(jobs) do
	if p:GetAttribute("AvantMaterial") == nil then
		p:SetAttribute("AvantMaterial", p.Material.Name)
		p:SetAttribute("AvantMaterialVariant", p.MaterialVariant)
	end
	p.Material = Enum.Material.Plastic
	p.MaterialVariant = VARIANT
	if p.Color ~= colorBefore[p] then changedColors += 1 end
	if i % YIELD_EVERY == 0 then task.wait() end
end
note(("[SOLS] ECRIT : %d pieces, %d couleurs changees (doit etre 0)"):format(#jobs, changedColors))
return fin()

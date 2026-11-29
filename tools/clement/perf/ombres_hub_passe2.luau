--!nocheck
-- ombres_hub_passe2.luau — 2e passe d'ombres dans le hub (audit fps phase 3, 29/11 : au centre du hub, 361 draw calls
-- d'ombres contre 207 pour la scène ; la 1re passe n'y avait coupé que les minuscules).
-- CastShadow = false seulement là où l'ombre ne se voit pas ou presque :
--   E1. Plats au sol : épaisseur < 0,6 stud (hauteur < 0,6), posés à moins de 1,5 stud du sol (tapis, dalles, bordures,
--       étiquettes au sol des boutiques) : leur ombre tombe sous eux.
--   E2. Petit décor : tout l'ensemble (la pièce, ou son Model parent de 40 enfants au plus) tient dans moins de 4 studs
--       (fleurs, touffes, coulures d'herbe des murs, petits objets des étals et des boutiques).
-- Gardés : les personnages (Humanoid, vendeurs Vendor_*, statue du classement, Noob), les arbres et les rochers (ensembles
-- de 4 studs et plus), la falaise et les murs (grandes pièces), la structure des boutiques.
-- Les pièces taguées WindSway (plantes, tag pas encore lu par le code) et celles des boutiques (PlayerPlot) sont
-- concernées : on ne change que CastShadow, ni tag, ni nom, ni position.
-- _G.OMBRES_HUB_APPLIQUER = true pour appliquer ; liste rangée dans ServerStorage/MapBackups/Map_ombres_hub_passe2_2026-11-29
-- (retour : ombres_remettre.luau avec _G.OMBRES_LISTE = "Map_ombres_hub_passe2_2026-11-29").
local APPLY = _G.OMBRES_HUB_APPLIQUER == true
local HUB = workspace.Map.Hub
local function isChar(p)
	local a = p.Parent
	while a and a ~= HUB do
		if a:FindFirstChildOfClass("Humanoid") or a.Name:match("^Vendor_") or a.Name == "Rig" or a.Name == "Noob" or a.Name:match("Statue") then return true end
		a = a.Parent
	end
	return false
end
local function assembly(p)
	local par = p.Parent
	if par and par:IsA("Model") and #par:GetChildren() <= 40 then local _, s = par:GetBoundingBox() return math.max(s.X, s.Y, s.Z) end
	return math.max(p.Size.X, p.Size.Y, p.Size.Z)
end
-- Règle finale après l'avant/après pixel à pixel (29/11) :
--   E1 sauf la façade, la porte et le socle des boutiques (Stage_1, PlotDoor, RarestDisplay) et les Zones du hub :
--      leurs bords plats dessinaient des lignes d'ombre visibles ;
--   E2 partout dans le jardin, les étals et les coulures d'herbe des murs ; ailleurs seulement près du sol (base < 3 studs) :
--      les bandes du store de façade (Stage_1.Luxe.Awning_*), petites mais à 20 studs, dessinaient une ligne au pied des boutiques.
local KEEP_E1 = { Stage_1 = true, PlotDoor = true, RarestDisplay = true }
local function e1Kept(p)
	local path = p:GetFullName():gsub("^Workspace%.Map%.Hub%.", "")
	if path:match("^Zones%.") then return true end
	local sub = path:match("^Shops%.[^%.]+%.([^%.]+)")
	return sub and KEEP_E1[sub] or false
end
local function anyHeight(p)
	return p:IsDescendantOf(HUB.Garden) or p:IsDescendantOf(HUB.Stalls) or p.Name:match("GrassDrip") or p.Name:match("GrassLip")
		or (p.Parent and (p.Parent.Name:match("GrassDrip") or p.Parent.Name:match("GrassLip")))
end
local list, e1, e2 = {}, 0, 0
for _, p in HUB:GetDescendants() do
	if p:IsA("BasePart") and p.CastShadow and p.Transparency < 1 and not isChar(p) then
		local s = p.Size
		local bottom = p.Position.Y - s.Y / 2
		local r
		if math.min(s.X, s.Y, s.Z) < 0.6 and s.Y < 0.6 and bottom < 1.5 then
			if not e1Kept(p) then r = "E1" e1 += 1 end
		elseif assembly(p) < 4 and math.max(s.X, s.Y, s.Z) < 4 and (anyHeight(p) or bottom < 3) then r = "E2" e2 += 1 end
		if r then
			table.insert(list, p:GetFullName())
			if APPLY then p.CastShadow = false end
		end
	end
end
local out = string.format("%s : E1 plats au sol %d, E2 petit décor %d, total %d", APPLY and "APPLIQUÉ" or "à blanc", e1, e2, #list)
if APPLY then
	local MB = game.ServerStorage.MapBackups
	local f = MB:FindFirstChild("Map_ombres_hub_passe2_2026-11-29") or Instance.new("Folder")
	f.Name = "Map_ombres_hub_passe2_2026-11-29"
	f:SetAttribute("Note", "2e passe d'ombres du hub (tools/clement/perf/ombres_hub_passe2.luau) ; retour : ombres_remettre.luau")
	local chunk, i, len = {}, 0, 0
	local function flush() if #chunk == 0 then return end i += 1 local sv = Instance.new("StringValue") sv.Name = string.format("Liste_%03d", i) sv.Value = table.concat(chunk, "\n") sv.Parent = f chunk = {} end
	for _, path in list do table.insert(chunk, path) len += #path + 1 if len > 150000 then flush() len = 0 end end
	flush()
	f.Parent = MB
	out ..= " ; liste dans " .. f:GetFullName()
end
return out

--!nocheck
-- surfacegui_distance_hub.luau — chef UI, audit fps du 29/11, suite de surfacegui_distance.luau (le couloir) : la même
-- règle hors de Workspace/Map/Zone_*. Barre de commande, en Edit. Retour : surfacegui_distance_remettre.luau.
--
--   - parcelles du hub (tag PlayerPlot dans le Workspace) ET leurs gabarits ReplicatedStorage/Assets/Plots/PLOT_Shop et
--     PLOT_Shop_Rayons (ShopStageService et RayonService en posent des copies en jeu : sans cela, les copies
--     arriveraient sans distance) : PARCELLE studs. Le coin le plus loin d'une parcelle est à 276 studs de la place du
--     hub (-110, 5, 0) ou du point d'apparition (-7, 5, 0) : 276 + 20, arrondi. Depuis tout le hub, rien ne change
--     (nom de la boutique OwnerName, montants AmountGui, numéro, tapis, panneaux compris) ; ils s'éteignent dans le
--     couloir, à partir de la zone 2 ;
--   - arches de zone (tag ZoneGate) et mur de nuit (tag NightWall) : GRAND, vus du bout de la rue comme les enseignes ;
--   - texte au sol de la zone safe (SafeZoneText) : PETIT ;
--   - les dossiers de travail `_*` (prototypes des autres sessions) ne sont jamais touchés.
-- Seule MaxDistance change, plus l'attribut `MaxDistanceAvant` (la valeur d'avant) pour le retour.
local PARCELLE = 300
local GRAND = 350
local PETIT = 150

local CS = game:GetService("CollectionService")

local function inWorkFolder(o: Instance): boolean
	local a = o.Parent
	while a and a ~= game do
		if string.sub(a.Name, 1, 1) == "_" then
			return true
		end
		a = a.Parent
	end
	return false
end

local counts = { parcelles = 0, gabarits = 0, grands = 0, petits = 0 }
local function set(g: SurfaceGui, value: number, kind: string)
	if g.MaxDistance ~= 0 or inWorkFolder(g) then
		return
	end
	g:SetAttribute("MaxDistanceAvant", g.MaxDistance)
	g.MaxDistance = value
	counts[kind] += 1
end

local function each(root: Instance, value: number, kind: string)
	for _, g in root:GetDescendants() do
		if g:IsA("SurfaceGui") then
			set(g, value, kind)
		end
	end
end

for _, p in CS:GetTagged("PlayerPlot") do
	if p:IsDescendantOf(workspace) then
		each(p, PARCELLE, "parcelles")
	end
end
local plots = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
plots = plots and plots:FindFirstChild("Plots")
for _, name in { "PLOT_Shop", "PLOT_Shop_Rayons" } do
	local m = plots and plots:FindFirstChild(name)
	if m then
		each(m, PARCELLE, "gabarits")
	end
end
for _, tag in { "ZoneGate", "NightWall" } do
	for _, o in CS:GetTagged(tag) do
		if o:IsDescendantOf(workspace) then
			each(o, GRAND, "grands")
		end
	end
end
local text = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("SafeZoneText", true)
if text then
	each(text, PETIT, "petits")
end
-- Panneaux du couloir (réglés par surfacegui_distance.luau à 150) qui se lisent depuis la place du hub et le point
-- d'apparition, à 151-152 studs : vu à l'avant/après du 29/11 (le « WELCOME » disparaissait de la place). GRAND.
local signs = workspace:FindFirstChild("Map")
signs = signs and signs:FindFirstChild("Zone_1")
signs = signs and signs:FindFirstChild("Street_Zone1")
signs = signs and signs:FindFirstChild("Signs")
for _, name in { "WelcomeSign", "TownMap" } do
	local m = signs and signs:FindFirstChild(name)
	if m then
		for _, g in m:GetDescendants() do
			if g:IsA("SurfaceGui") and not inWorkFolder(g) then
				if g:GetAttribute("MaxDistanceAvant") == nil then
					g:SetAttribute("MaxDistanceAvant", g.MaxDistance)
				end
				g.MaxDistance = GRAND
				counts.grands += 1
			end
		end
	end
end
return string.format("%d parcelles, %d gabarits, %d arches et mur de nuit, %d texte de la zone safe",
	counts.parcelles, counts.gabarits, counts.grands, counts.petits)

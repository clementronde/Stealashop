--!nocheck
-- UI-009 (L-680, Cantin 2026-12-09, Features.DoorBreaker / DoorBreakerDev) : pose la tuile Tile_DoorBreaker dans l'arbre
-- UI_SkillTree. À lancer en Edit, dans le LAB d'abord (ensuite le DEV, par l'exécutant Studio). Rien d'autre n'est touché.
-- Ce que fait le script :
--   - copie Tile_Glass (Reinforced Door) avec tous ses enfants (Shadow, Bought, Available, Locked, Info avec Icon,
--     TileName, Gain, PriceRow, LevelClip/Level) : même forme, mêmes tailles, même mise en page validée de
--     tools/clement/ui_v7_icones_arbre.luau (icône à 0,40 de la tuile sur PC, niveau dans LevelClip) ;
--   - retire RebirthLocked si la copie en a un (la tuile est ouverte dès le début, sans renaissance) et l'attribut
--     RequiresRebirth ; Q et R posés pour l'ordre d'apparition (SkillTreeController.ringOf) ;
--   - nomme la copie Tile_DoorBreaker, TileName = « Door Breaker » (le code récrit les textes au branchement) ;
--   - TileName passe à 0,88 de la tuile (NAME_WIDTH) au lieu de 0,86 : « Door Breaker » fait 7,29 em en Montserrat Black ;
--     à 100 px de large (zoom d'ouverture, StartTilePx) le nom fait alors 12,1 px, contre 11,8 px à 0,86 ;
--   - pose l'icône par ICON_ID (vide tant que l'image n'est pas publiée : la tuile garde alors l'icône de Reinforced Door,
--     ou celle d'un lancement précédent) ;
--   - place la tuile (PLACE).
-- Place : la symétrique de Tile_Glass par rapport à RootTile (PLACE = "SYMMETRIC", défaut ; décision de Clément du 10/12).
-- Dans l'arbre révisé du DEV (SkillTreeV2Dev), Walls et Cameras sont retirés (Config/SkillTree.Removed : tuiles cachées par
-- SkillTreeController) et leurs places restent vides : celle de Tile_ShopLevel (Walls) est libre. Le contrôle de
-- recouvrement ignore donc les tuiles que SkillTreeV2 retire (V2_REMOVED), même si elles sont encore visibles en Edit.
-- PLACE = "RIGHT_OF_GLASS" : colonne 5, rangée 6 de la grille de ui_v7_arbre_espace.luau (autre place libre, à droite de Reinforced
-- Door). Dans les deux cas, le script refuse (sans rien écrire) si une autre tuile visible recouvre la place.
-- Rejouable : si Tile_DoorBreaker existe, elle est refaite (l'icône déjà posée est gardée quand ICON_ID est vide).
-- Aucun script laissé dans l'UI. Sauvegarde avant : ServerStorage/MapBackups/2026-12-09_UI_doorbreaker_avant/UI_SkillTree
-- (une seule fois).

local ICON_ID = "rbxassetid://101243063713937" -- "rbxassetid://..." : l'image donnée par tools/clement/publier_icone_doorbreaker.ps1 (Clément la publie)
local PLACE = "SYMMETRIC" -- ou "RIGHT_OF_GLASS"
local NAME_WIDTH = 0.88
-- tuiles retirées par SkillTreeV2 (Config/SkillTree.Removed) : cachées par le code, leur place est libre
local V2_REMOVED = { Tile_Walls = true, Tile_ShopLevel = true, Tile_Cameras = true, Tile_Guards = true, Tile_DoorGuard = true, Tile_OfflineTime2 = true }

local StarterGui = game:GetService("StarterGui")
local ServerStorage = game:GetService("ServerStorage")

local report = {}
local function note(s: string)
	table.insert(report, s)
end

local gui = StarterGui:FindFirstChild("UI_SkillTree")
assert(gui, "UI_SkillTree introuvable dans StarterGui")
local tree = gui:FindFirstChild("Tree", true)
assert(tree, "Tree introuvable dans UI_SkillTree")
local glass = tree:FindFirstChild("Tile_Glass")
local root = tree:FindFirstChild("RootTile")
assert(glass and root, "Tile_Glass ou RootTile introuvable")

-- Place ---------------------------------------------------------------------------------------------------------------
local aspect = tree:FindFirstChildOfClass("UIAspectRatioConstraint")
local position: UDim2
local q, r
if PLACE == "SYMMETRIC" then
	position = UDim2.fromScale(
		2 * root.Position.X.Scale - glass.Position.X.Scale,
		2 * root.Position.Y.Scale - glass.Position.Y.Scale
	)
	q, r = -(glass:GetAttribute("Q") or 0), -(glass:GetAttribute("R") or 0)
	note("place : symétrique de Tile_Glass par rapport à RootTile")
else
	assert(aspect and math.abs(aspect.AspectRatio - 1068 / 924) < 0.01, "l'arbre n'a pas la grille de ui_v7_arbre_espace.luau : PLACE = \"SYMMETRIC\" à la place")
	-- colonne 5, rangée 6 de la grille 1068 × 924 (centres x 950, y 702), à droite de Tile_Glass
	position = UDim2.fromScale(950 / 1068, 702 / 924)
	q, r = 1, 1 -- anneau 2, en bas à droite
	note("place : colonne 5, rangée 6 (à droite de Tile_Glass)")
end

-- refus si une tuile visible recouvre la place (rien n'est écrit)
local halfW, halfH = glass.Size.X.Scale / 2, glass.Size.Y.Scale / 2
for _, other in tree:GetChildren() do
	if other:IsA("GuiButton") and other.Name ~= "Tile_DoorBreaker" and other.Visible and not V2_REMOVED[other.Name] then
		if math.abs(other.Position.X.Scale - position.X.Scale) < halfW and math.abs(other.Position.Y.Scale - position.Y.Scale) < halfH then
			error("refus : " .. other.Name .. " recouvre la place de Tile_DoorBreaker")
		end
	end
end

-- Sauvegarde (une seule fois) ----------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups")
if backups == nil then
	backups = Instance.new("Folder")
	backups.Name = "MapBackups"
	backups.Parent = ServerStorage
end
if backups:FindFirstChild("2026-12-09_UI_doorbreaker_avant") == nil then
	local f = Instance.new("Folder")
	f.Name = "2026-12-09_UI_doorbreaker_avant"
	f.Parent = backups
	gui:Clone().Parent = f
	note("sauvegarde créée")
end

-- Copie de Tile_Glass --------------------------------------------------------------------------------------------------
local keptIcon: string? = nil
local old = tree:FindFirstChild("Tile_DoorBreaker")
if old then
	local oldIcon = old:FindFirstChild("Icon", true)
	local glassIcon = glass:FindFirstChild("Icon", true)
	if oldIcon and oldIcon:IsA("ImageLabel") and glassIcon and oldIcon.Image ~= glassIcon.Image then
		keptIcon = oldIcon.Image
	end
	old:Destroy()
	note("ancienne Tile_DoorBreaker refaite")
end

local tile = glass:Clone()
tile.Name = "Tile_DoorBreaker"
tile.Position = position
tile:SetAttribute("Q", q)
tile:SetAttribute("R", r)
tile:SetAttribute("RequiresRebirth", nil)
local removed = 0
while true do
	local locked = tile:FindFirstChild("RebirthLocked", true)
	if locked == nil then
		break
	end
	locked:Destroy()
	removed += 1
end

local info = tile:FindFirstChild("Info")
local name = info and info:FindFirstChild("TileName")
if name then
	name.Text = "Door Breaker"
	name.Size = UDim2.new(NAME_WIDTH, name.Size.X.Offset, name.Size.Y.Scale, name.Size.Y.Offset)
end
local icon = info and info:FindFirstChild("Icon")
if icon and icon:IsA("ImageLabel") then
	if ICON_ID ~= "" then
		icon.Image = ICON_ID
	elseif keptIcon then
		icon.Image = keptIcon
	end
end
tile.Parent = tree

note(string.format("Tile_DoorBreaker : %s, RebirthLocked retiré %d fois, icône %s, Q=%d R=%d",
	tostring(tile.Position), removed, if icon and icon.Image ~= "" then icon.Image else "aucune", q, r))
return table.concat(report, "\n")

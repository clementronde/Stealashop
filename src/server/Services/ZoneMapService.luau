--!strict
-- ZoneMapService (serveur ; L-1011, L-1015, L-1019, 23/12) : pose dans la map les zones 7 à 12 de Clément qui sont allumées.
-- Clément les range dans ServerStorage/_ZonesAVenir/Zone_<n>, à leur place définitive, sans aucun tag : le tag voulu est
-- écrit dans l'attribut texte TagsAPoser de chaque objet (plusieurs : séparés par des virgules).
--
-- Au démarrage, avant l'Init de tout autre service (Priority), pour chaque zone n de 7 à 12 dont Config/Rarities.ZoneOdds[n]
-- existe (Features.Zone<n> ou Zone<n>Dev), dans l'ordre et sans trou :
--   1. Zone_<n> passe dans Workspace/Map, à côté des zones 1 à 6, et ses tags sont posés (seulement des tags du contrat) ;
--   2. son aperçu Workspace/_PREVIEW_ZONES/Zone_<n>, au même endroit, est rangé : sinon deux rues l'une dans l'autre ;
--   3. la fin de la zone 6 s'ouvre. Elle n'a pas de tag MapEnd : ses pièces sont retrouvées par leur nom (OLD_END). La vitre
--      bleue NextZoneWall est rangée ; les deux blocs invisibles laissent un passage de la largeur de l'arche et gardent
--      leurs côtés (sans eux, on sortirait de la map à côté de la rue de la zone 7).
-- Les fins des zones du milieu (tag MapEnd : MapEnd_Z7 quand la zone 8 est ouverte…) sont rangées par
-- NextZoneService.ApplyMapEnds, à qui l'attribut MapLastZone du Workspace dit la dernière zone vraiment posée. Dernière zone sans
-- MapEnd (9 et 12 au 23/12, L-1028) : un mur invisible provisoire au bout de son sol, qui n'est plus posé dès que Clément livre le
-- sien.
--
-- Rien n'est écrit dans la place : tout se refait à chaque serveur. Zone éteinte : ce service ne touche à rien. Zone allumée
-- mais absente de la place : une ligne dans la sortie, la fin d'avant reste fermée.
--
-- Le tag FortuneVaultSpawn des zones 7 à 12 n'est pas posé (V0, 23/12) : FortuneTowerService tire sa place parmi tous les
-- points tagués, la tour irait une fois sur deux en zone 8, hors de portée de presque tout le monde. Elle reste en zone 6.
--
-- Décors animés (note 2026-12-23_valide_matin/petit_dragon.md) : tout Model ENV_* de la map avec un AnimationController et
-- Animations/Boucle reçoit le tag DecorLoop, que DecorLoopController (client) lit. Features.DecorLoops / DecorLoopsDev.
--
-- API :
--   ZoneMapService.TagsOf(instance) -> { string }     les tags écrits dans TagsAPoser
--   ZoneMapService.Waiting(n) -> Instance?            la zone n encore rangée (contrôle du ContractChecker en Edit)
--   ZoneMapService.Load() -> number                   pose les zones allumées ; rend la dernière posée (0 : aucune)

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rarities = require(Shared:WaitForChild("Config"):WaitForChild("Rarities")) :: any
local newZoneModule = Shared:WaitForChild("Config"):FindFirstChild("NewZoneItems")
local NewZoneItems: any = if newZoneModule then (require :: any)(newZoneModule) else nil -- L-1028 : objets pas encore livrés
local Tags = require(Shared:WaitForChild("Contract"):WaitForChild("Tags")) :: any
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) :: any

local FIRST, LAST = 7, 12
local HOLD = "_ZonesAVenir"
local PREVIEW = "_PREVIEW_ZONES"
local STASH = "ZonesOff" -- dossier de ServerStorage, recréé à chaque serveur : aperçus et fin de la zone 6 rangés
local TAGS_ATTRIBUTE = "TagsAPoser"
local LAST_ATTRIBUTE = "MapLastZone" -- lu par NextZoneService
local OLD_END_ATTRIBUTE = "OldMapEnd" -- lu par ArmoredVanService : place du mur de fin de la zone 6
local OLD_END_WALL = "NextZoneWall"
local MAP_END_TAG = "MapEnd"
local GATE_TAG = "ZoneGate"
local TOWER_TAG = "FortuneVaultSpawn" -- jamais posé ici (voir l'en-tête)
local DECOR_TAG = "DecorLoop" -- lu par DecorLoopController (Contract/Tags.CodeTags)
local DECOR_PREFIX = "ENV_"

-- Fin de la zone 6 : { enfant de Map, nom de la pièce, Sides = garde ses côtés, Fit = côtés reculés jusqu'aux maisons }.
local OLD_END: { { Root: string, Name: string, Sides: boolean, Fit: boolean? } } = {
	{ Root = "Zone_6", Name = "NextZoneWall", Sides = false },
	{ Root = "Zone_6", Name = "Collision_Fin", Sides = true, Fit = true },
	{ Root = "Bounds_Invisible", Name = "Bnd_Fin", Sides = true },
}
-- Mur provisoire au bout de la rue : épaisseur et hauteur (studs) des fins de Clément (Collision_Fin, NextZoneWall).
local TEMP_END, TEMP_END_THICK, TEMP_END_HEIGHT = "TempMapEnd", 2, 106
local GROUND_LOW, GROUND_HIGH = -1, 1.5 -- studs : dessus d'une pièce de sol (chaussée 0,1 ; bordures 0,8)
local GROUND_LENGTH = 20 -- studs : une pièce de sol est longue le long de la rue
-- Fins de rue de Clément rangées hors d'un MapEnd (relevé du 23/12) : zone 9, mur invisible `Fond` et décor du fjord `Au_Dela`, en
-- travers de la zone 10. Rangées quand la zone suivante est ouverte. Mises dans un MapEnd_Z9, cette ligne ne sert plus.
local LOOSE_ENDS: { [number]: { string } } = { [9] = { "Fond", "Au_Dela" } }
-- L-1031 (zone 6 v3) : ses maisons, en retrait, ont leurs propres boîtes pleines. Un côté ne recule que jusqu'à elles, et seulement si
-- elles ferment toute sa longueur : hautes de FIT_TOP studs au moins, à FIT_FAR studs au plus du milieu, sans trou de FIT_GAP.
local FIT_TOP, FIT_FAR, FIT_GAP = 20, 80, 1
local DEFAULT_HALF = 64.5 -- studs : demi-largeur des arches (SignPart de 129), si celle de la zone 7 est illisible

local known: { [string]: boolean } = {}
for _, spec in Tags.List do
	known[spec.Tag] = true
end

local ZoneMapService = {}
ZoneMapService.Priority = -100 -- avant tous les autres : leurs Init lisent les tags

local function log(message: string)
	warn(`[ZoneMapService] {message}`)
end

local function stash(instance: Instance)
	local folder = ServerStorage:FindFirstChild(STASH)
	if folder == nil then
		local created = Instance.new("Folder")
		created.Name = STASH
		created.Parent = ServerStorage
		folder = created
	end
	instance.Parent = folder
end

function ZoneMapService.TagsOf(instance: Instance): { string }
	local list: { string } = {}
	local text = instance:GetAttribute(TAGS_ATTRIBUTE)
	if type(text) == "string" then
		for tag in string.gmatch(text, "[^,%s]+") do
			table.insert(list, tag)
		end
	end
	return list
end

function ZoneMapService.Waiting(zone: number): Instance?
	local hold = ServerStorage:FindFirstChild(HOLD)
	return if hold then hold:FindFirstChild(`Zone_{zone}`) else nil
end

local function tagZone(root: Instance)
	for _, instance in root:GetDescendants() do
		for _, tag in ZoneMapService.TagsOf(instance) do
			if tag == TOWER_TAG then
				continue
			elseif known[tag] then
				CollectionService:AddTag(instance, tag)
			else
				log(`{instance:GetFullName()} : tag « {tag} » de {TAGS_ATTRIBUTE} absent du contrat, pas posé`)
			end
		end
	end
end

-- Demi-largeur et milieu (Z du monde) du passage : la pièce SignPart de l'arche de la zone, en travers de la rue.
local function passage(root: Instance): (number, number)
	for _, gate in root:GetDescendants() do
		if CollectionService:HasTag(gate, GATE_TAG) then
			local sign = gate:FindFirstChild("SignPart", true)
			if sign and sign:IsA("BasePart") then
				return sign.Size.Z / 2, sign.Position.Z
			end
		end
	end
	return DEFAULT_HALF, 0
end

-- Demi-largeur libre du côté `sign` de `part` : jusqu'aux pièces pleines de `root` qui le ferment déjà, sinon `half` (aucun trou).
type Closing = { From: number, To: number, Inner: number }
local function fitHalf(root: Instance, part: BasePart, half: number, center: number, sign: number): number
	local from, to = part.Position.X - part.Size.X / 2, part.Position.X + part.Size.X / 2
	local closing: { Closing } = {}
	for _, other in root:GetDescendants() do
		if other ~= part and other:IsA("BasePart") and other.CanCollide then
			local size, at = other.ExtentsSize, other.Position
			local inner = (at.Z - center) * sign - size.Z / 2
			local tall = at.Y + size.Y / 2 >= FIT_TOP and at.Y - size.Y / 2 <= GROUND_HIGH
			if tall and inner >= half and inner <= FIT_FAR and at.X + size.X / 2 > from and at.X - size.X / 2 < to then
				table.insert(closing, { From = at.X - size.X / 2, To = at.X + size.X / 2, Inner = inner })
			end
		end
	end
	table.sort(closing, function(a: Closing, b: Closing): boolean
		return a.From < b.From
	end)
	local reached: number, fit: number = from, half
	for _, box in closing do
		if box.From > reached + FIT_GAP then
			return half
		end
		reached = math.max(reached, box.To)
		fit = math.max(fit, box.Inner)
	end
	return if reached >= to - FIT_GAP then fit else half
end

-- Les deux côtés de `part`, de part et d'autre du passage (la rue est droite, le long de X : pièce non tournée). `fit` : la zone dont
-- les maisons peuvent faire reculer ces côtés.
local function keepSides(part: BasePart, half: number, center: number, fit: Instance?)
	for _, sign in { -1, 1 } do
		local inner = center + sign * (if fit then fitHalf(fit, part, half, center, sign) else half)
		local outer = part.Position.Z + sign * part.Size.Z / 2
		local width = (outer - inner) * sign
		if width > 0 then
			local side = part:Clone()
			side.Name = `{part.Name}_{if sign < 0 then "S" else "N"}`
			side.Size = Vector3.new(part.Size.X, part.Size.Y, width)
			side.CFrame = part.CFrame + Vector3.new(0, 0, (inner + outer) / 2 - part.Position.Z)
			side.Parent = part.Parent
		end
	end
end

local function openOldEnd(map: Instance, half: number, center: number)
	local opened = 0
	for _, entry in OLD_END do
		local root = map:FindFirstChild(entry.Root)
		local part = if root then root:FindFirstChild(entry.Name, true) else nil
		if part == nil or not part:IsA("BasePart") then
			continue
		end
		if entry.Sides then
			keepSides(part, half, center, if entry.Fit then root else nil)
		end
		if entry.Name == OLD_END_WALL then
			Workspace:SetAttribute(OLD_END_ATTRIBUTE, part:GetPivot().Position)
		end
		stash(part)
		opened += 1
	end
	if opened == 0 then
		-- Rien par ces noms : Clément a peut-être regroupé la fin de la zone 6 sous le tag MapEnd (NextZoneService la range).
		for _, instance in CollectionService:GetTagged(MAP_END_TAG) do
			if instance:GetAttribute("Zone") == FIRST - 1 then
				return
			end
		end
		log("fin de la zone 6 introuvable (NextZoneWall, Collision_Fin, Bnd_Fin) : la rue est peut-être fermée avant la zone 7")
	end
end

-- Mur invisible au bout du sol de `root` (dernière zone sans MapEnd), sur toute la largeur du sol. false : aucun sol trouvé.
local function closeStreet(root: Instance): boolean
	local far: number, low: number, high: number = -math.huge, math.huge, -math.huge
	for _, part in root:GetDescendants() do
		if part:IsA("BasePart") and part.CanCollide then
			local size, at = part.ExtentsSize, part.Position
			local top = at.Y + size.Y / 2
			if top >= GROUND_LOW and top <= GROUND_HIGH and size.X >= GROUND_LENGTH then
				far = math.max(far, at.X + size.X / 2)
				low = math.min(low, at.Z - size.Z / 2)
				high = math.max(high, at.Z + size.Z / 2)
			end
		end
	end
	if far == -math.huge then
		return false
	end
	local wall = Instance.new("Part")
	wall.Name = TEMP_END
	wall.Anchored = true
	wall.CanCollide = true
	wall.CanQuery = false -- comme les fins de Clément : ne gêne ni tirs ni caméra
	wall.CanTouch = false
	wall.Transparency = 1
	wall.Size = Vector3.new(TEMP_END_THICK, TEMP_END_HEIGHT, high - low)
	wall.Position = Vector3.new(far - TEMP_END_THICK / 2, TEMP_END_HEIGHT / 2, (low + high) / 2)
	wall.Parent = root
	return true
end

-- Une ligne par zone ouverte à qui il manque des objets.
local function reportMissing(zone: number)
	local category = if NewZoneItems then NewZoneItems.Zones[zone] else nil
	local missing: { string } = {}
	for _, entry in if category then category.Items else {} do
		if NewZoneItems.Missing[entry.Id] then
			table.insert(missing, entry.Id)
		end
	end
	if #missing > 0 then
		print(`[ZoneMapService] zone {zone} : {#category.Items - #missing} objets sur {#category.Items} livrés, manquent {table.concat(missing, ", ")}`)
	end
end

function ZoneMapService.Load(): number
	local map = Workspace:FindFirstChild("Map")
	local last = 0
	for zone = FIRST, LAST do
		if Rarities.ZoneOdds[zone] == nil then
			break
		end
		-- Déjà dans la map si Clément l'y a posée lui-même.
		local root = ZoneMapService.Waiting(zone) or (if map then map:FindFirstChild(`Zone_{zone}`) else nil)
		if map == nil or root == nil then
			log(`zone {zone} allumée, mais Zone_{zone} n'est ni dans ServerStorage/{HOLD} ni dans la map : la rue s'arrête avant`)
			if last == 0 then
				last = zone - 1
			end
			break
		end
		root.Parent = map
		tagZone(root)
		local previews = Workspace:FindFirstChild(PREVIEW)
		local preview = if previews then previews:FindFirstChild(`Zone_{zone}`) else nil
		if preview then
			stash(preview)
		end
		if zone == FIRST then
			openOldEnd(map, passage(root))
		end
		reportMissing(zone)
		local looseEnds: { string } = LOOSE_ENDS[zone - 1] or {}
		for _, name in looseEnds do
			local before = map:FindFirstChild(`Zone_{zone - 1}`)
			local part = if before then before:FindFirstChild(name) else nil
			if part then
				stash(part)
			end
		end
		last = zone
	end
	if last > 0 then
		Workspace:SetAttribute(LAST_ATTRIBUTE, last)
	end
	if last >= FIRST then
		local closed = false
		for _, instance in CollectionService:GetTagged(MAP_END_TAG) do
			closed = closed or (instance:GetAttribute("Zone") == last and instance:IsDescendantOf(Workspace))
		end
		if not closed then
			local root = if map then map:FindFirstChild(`Zone_{last}`) else nil
			if root and closeStreet(root) then
				log(`zone {last}, la dernière posée, n'a pas de fin de rue (tag {MAP_END_TAG}, Zone = {last}) : mur invisible provisoire`)
			else
				log(`zone {last}, la dernière posée, n'a pas de fin de rue (tag {MAP_END_TAG}, Zone = {last}) : on peut tomber au bout`)
			end
		end
	end
	return if last >= FIRST then last else 0
end

-- Marque les décors animés de la map ; entiers à leur arrivée chez le client (streaming).
local function tagDecors()
	local map = Workspace:FindFirstChild("Map")
	if map == nil then
		return
	end
	for _, instance in map:GetDescendants() do
		local model = if instance:IsA("AnimationController") then instance.Parent else nil
		if model and model:IsA("Model") and string.sub(model.Name, 1, #DECOR_PREFIX) == DECOR_PREFIX then
			local folder = model:FindFirstChild("Animations")
			if folder and folder:FindFirstChild("Boucle") then
				model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
				CollectionService:AddTag(model, DECOR_TAG)
			end
		end
	end
end

function ZoneMapService.Init()
	local ok, last = pcall(ZoneMapService.Load)
	if not ok then
		log(`zones pas posées : {last}`)
	elseif last > 0 then
		print(`[ZoneMapService] rue ouverte jusqu'à la zone {last}`)
	end
end

function ZoneMapService.Start()
	if LiveFeatures.On("DecorLoops") then
		tagDecors()
	end
end

return ZoneMapService

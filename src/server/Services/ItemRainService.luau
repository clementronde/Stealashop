--!strict
-- ItemRainService (vague 58, a188 ; liaison L-170 Q7, décision de Clément du 2026-11-15 : « une pluie d'objets à la
-- place de la pluie de colis » ; docs/claude/notes/feuille-de-route-maj.md, section 3) : la pluie d'objets,
-- événement live du samedi. Valeurs : Config/ItemRain (toutes V0) ; format (titre, bannière, 15 min) :
-- Config/LiveEvents, Id « ItemRain ».
--
-- Lancement : comme tout événement live, par EventService (StartEvent du panel admin, permis hors Studio pour un
-- admin ; pas de ligne au planning : aucune date). Ce service ne lance rien : toutes les ItemRain.TickInterval s, il
-- lit l'attribut LiveEvent du Workspace (posé par EventService seul). Tant qu'il vaut ItemRain.EventId, il pleut.
--
-- Pendant la pluie :
--   - un objet toutes les ItemRain.DropEvery s, un seul par tour et jamais de rattrapage : aucune rafale de
--     créations dans une image (un modèle d'objet copié toutes les 5 s) ;
--   - où : sur une rue du couloir (BasePart nommée ItemRain.StreetName, choisie selon sa surface, comme les potions
--     de PotionService), à EdgeMargin studs de ses bords ; le point est gardé si un rayon vers le bas touche d'abord
--     la rue (personnages, vigiles et pièces invisibles traversés), de même à Clearance studs autour (pas sous un
--     lampadaire, une arche, un camion), s'il est côté couloir (NightCycleService.IsInCorridor), hors de toute zone
--     safe (Shared/SafeZone : le hub n'en reçoit jamais), dans une zone de ItemRain.Zones et à MinSpacing studs des
--     autres objets de la pluie encore au sol. SpawnTries tirages, sinon rien à ce tour ;
--   - zone du point : celle du magasin PNJ (tag NPCStore, attribut Zone) le plus proche, à plat ;
--   - objet : tiré comme sur un rayon d'un magasin de cette zone (StoreHeistService.DrawForZone : type de caisse,
--     rareté de la caisse selon la zone, chance, puis rareté, objet et mutation de la sortie) ;
--   - au sol : CarryService.PlaceItemDrop, le même objet au sol qu'après un coup de batte (Workspace/CarryDrops, halo,
--     étiquette, invite « Grab » de BatController, ramassage GrabDropped de BatService : mains vides, vivant, pas
--     étourdi, hors zone safe, à 8 studs, maintien de 0,5 s). Il tombe de FallHeight studs en FallTime s (chute
--     jouée ici, à chaque image, pour un objet à la fois) ;
--   - plafond : ItemRain.MaxOnGround objets de la pluie encore au sol (jamais ramassés) ; au plafond, rien ne tombe ;
--   - pas ramassé : il disparaît au bout de ItemRain.Lifetime s (CarryService) ;
--   - la nuit (ItemRain.PauseAtNight) : rien ne tombe, le couloir est fermé ; l'événement continue de tourner.
--
-- Ramassé, c'est un objet porté comme les autres (NPCItem, origine ItemRain.StoreId) : malus de portage, rangé dans
-- l'inventaire à l'entrée de la zone safe (UnboxService), il tombe au sol sur un coup de batte ou une
-- capture, où n'importe qui le reprend ; resté au sol Bat.DroppedLifetime s, il disparaît (il n'a pas de rayon où
-- revenir) ; perdu aussi si le porteur meurt ou part. Sans vigile de jour : son origine a le préfixe « Truck_ » des
-- événements (GuardService : pas de magasin, pas de vigile), ce sont des cadeaux d'événement. Les vigiles de nuit et
-- la police gardent leurs règles.
--
-- Début et fin : Notify à tout le serveur (ItemRain.Messages). À la fin, plus rien ne tombe ; les objets déjà au sol
-- y restent jusqu'au bout de leur temps (aucun retrait en rafale), un objet en train de tomber finit sa chute.
--
-- Télémétrie : le début et la fin partent déjà d'EventService (LiveEventStart, LiveEventEnd). Ici : ItemRainPickup
-- (1re prise d'un objet de la pluie) et ItemRainBanked (rangé en base), champs Zone et Rarity ; un coup de batte sur
-- un porteur part en BatBoxKnock, Source « Rain » (TelemetryService). Bilan de la pluie dans la sortie, à la fin.
--
-- L-186 (Cantin 22/12 ; Features.ItemRainGround / …Dev, lu à chaque objet et à chaque lancement) : les pièces « Street »
-- ne restent qu'en zone 1 (relevé de la place DEV du 22/12), la pluie ne tombait plus ailleurs. Une zone sans « Street »
-- prend l'espace libre entre ses magasins qui se font face (leurs Bounds, contrat 10.4), à EdgeMargin studs des vitrines.
-- Le point est gardé si le premier sol plein est au niveau de la rue (GroundTolerance), à plat, sans rien de visible à
-- plus de DecorHeight studs au-dessus (auvent, toit, arbre), de même à Clearance studs autour, et sans mur entre les
-- deux (rayons à l'horizontale). Aucun point trouvé dans tout le couloir : EventService.Launch refuse « ItemRain » avec
-- ItemRain.Messages.NoGround, rien n'est annoncé. Coupé : comme avant, exactement.
--
-- Tester dans Studio (barre de commande serveur) :
--   require(game.ServerScriptService.Server.Services.EventService).Launch("ItemRain", "test")
--   require(game.ServerScriptService.Server.Services.EventService).Stop("test")
--
-- API (serveur) :
--   ItemRainService.IsRaining() -> boolean    l'événement tourne sur ce serveur
--   ItemRainService.CanStart() -> (boolean, string)   L-186 : un point de chute existe ; sinon la raison (anglais)
--   ItemRainService.FindSpotIn(wanted) -> Vector3?   23/12 (EventActionsService) : un sol libre de la rue d'une zone, mêmes
--                                             règles que la pluie sur le sol (L-186), sans rien faire tomber (voir Wanted)
--   ItemRainService.GetStats() -> Stats       copie : Dropped, PickedUp, Banked depuis le début de la pluie en cours
--                                             (ou de la dernière), OnGround = objets de la pluie encore au sol

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local ItemRain = require(Shared.Config.ItemRain)
local LiveEvents = require(Shared.Config.LiveEvents)
local Zones = require(Shared.Config.Zones)
local Net = require(Shared.Net.Net)
local ClientMotion = require(Shared.ClientMotion) -- Cantin 18/12 (Features.ItemRainClientFall) : chute jouée par les clients
local LiveFeatures = require(Shared.LiveFeatures)
local SafeZone = require(Shared.SafeZone)
local StoreZone: any = (function(): any -- 23/12 (FindSpotIn) ; absent (faux arbres des bancs plus anciens) : aucun magasin
	local module = Shared:FindFirstChild("StoreZone")
	return if module ~= nil then (require :: any)(module) else { Contains = function() return nil end }
end)()
local EventReach: any = (function(): any -- 23/12 : zones à portée des joueurs présents ; absent (bancs plus anciens) : pas de limite
	local module = Shared:FindFirstChild("EventReach")
	return if module ~= nil then (require :: any)(module) else { Last = function() return nil end, Keep = function(zones) return zones end }
end)()
local CarryTypes = require(Shared.Types.Carry)

local CarryService = require(script.Parent.CarryService)
local NightCycleService = require(script.Parent.NightCycleService)
local StoreHeistService = require(script.Parent.StoreHeistService)
local TelemetryService = require(script.Parent.TelemetryService)

export type Stats = {
	Dropped: number,
	PickedUp: number,
	Banked: number,
	OnGround: number,
}

-- Noms du contrat (2.1) et dossiers hors carte.
local STORE_TAG = "NPCStore"
local ZONE_ATTRIBUTE = "Zone"
local BOUNDS_NAME = "Bounds" -- volume d'un magasin PNJ (10.4)
local INBOX_NAME = "_INBOX_CLEMENT"
local SANDBOX_NAME = "_SANDBOX_IRONIX"
local ACTIVE_GUARDS = "ActiveGuards" -- vigiles en jeu (GuardService), traversés par les rayons
-- V0 proposés, absents du doc (mêmes valeurs que PotionService).
local RAY_HEIGHT = 40 -- studs au-dessus de la rue d'où partent les rayons
local RAY_LENGTH = 80 -- studs vers le bas
local INVISIBLE_SKIPS = 4 -- pièces invisibles (Transparency 1) traversées au plus par un rayon
local STREET_RESCAN = 10 -- s au moins entre deux recherches des rues
-- a284 (audit a271 point 13) : recherches vaines d affilée avant d arrêter (Config/ItemRain.StreetScanTries ; absent : sans fin).
local STREET_SCAN_TRIES: number = if type(ItemRain.StreetScanTries) == "number" then ItemRain.StreetScanTries else math.huge
local GROUND_STEPS = 16 -- L-186 : pièces traversées au plus par un rayon vers le sol (volumes invisibles, neige, marquages)
local GROUND_NORMAL = 0.9 -- L-186 : sol à plat (composante verticale de la normale)
local START_TRIES = 5 -- L-186 : recherches de point (SpawnTries tirages chacune) avant de refuser le lancement
local STANDING_HEIGHT = 3 -- studs : centre d'un joueur debout sur le point (contrôle de la zone safe)
local NOTIFY_KIND = "Info"

local IS_STUDIO = RunService:IsStudio()

local ItemRainService = {}

local random = Random.new()
local raining = false
local nextDropAt = 0 -- os.clock()
local dropped, pickedUp, banked = 0, 0, 0
-- Objets de la pluie encore au sol, jamais ramassés : [dropId] = point du sol.
local onGround: { [string]: Vector3 } = {}
-- Objets de la pluie : [payload] = true tant qu'il n'a jamais été ramassé, false ensuite (clés faibles).
local rainPayloads: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local streets: { BasePart } = {}
local streetsScannedAt = -math.huge
local streetScanFails = 0 -- a284 : recherches vaines d affilée
local warned: { [string]: boolean } = {}
local loopStarted = false

local function log(message: string)
	if IS_STUDIO then
		print(`[ItemRainService] {message}`)
	end
end

local function warnOnce(key: string, message: string)
	if not warned[key] then
		warned[key] = true
		warn(`[ItemRainService] {message}`)
	end
end

local function inMap(instance: Instance): boolean
	if not instance:IsDescendantOf(Workspace) then
		return false
	end
	for _, name in { INBOX_NAME, SANDBOX_NAME } do
		local folder = Workspace:FindFirstChild(name)
		if folder and instance:IsDescendantOf(folder) then
			return false
		end
	end
	return true
end

-- L-186 : pluie sur le sol de toutes les zones (voir l'en-tête).
local function groundOn(): boolean
	return LiveFeatures.On("ItemRainGround")
end

-- Place ------------------------------------------------------------------------------------------------

-- Rues du couloir (voir l'en-tête) : une seule recherche dans le Workspace (lecture seule), refaite au plus toutes
-- les STREET_RESCAN s tant que la liste est vide.
local function currentStreets(): { BasePart }
	local alive: { BasePart } = {}
	for _, part in streets do
		if part.Parent ~= nil and inMap(part) then
			table.insert(alive, part)
		end
	end
	streets = alive
	local t = os.clock()
	if #streets == 0 and streetScanFails < STREET_SCAN_TRIES and t - streetsScannedAt >= STREET_RESCAN then
		streetsScannedAt = t
		for _, descendant in Workspace:GetDescendants() do
			if descendant.Name == ItemRain.StreetName and descendant:IsA("BasePart") and inMap(descendant) then
				table.insert(streets, descendant)
			end
		end
		if #streets == 0 then
			streetScanFails += 1 -- a284 : au bout de STREET_SCAN_TRIES, plus de parcours du Workspace
			if not groundOn() then
				warnOnce("streets", `aucune BasePart « {ItemRain.StreetName} » dans le Workspace : rien ne tombe`)
			end
		else
			streetScanFails = 0
			log(`{#streets} rue(s) « {ItemRain.StreetName} » trouvée(s)`)
		end
	end
	return streets
end

-- Rayons d'une recherche : personnages et vigiles exclus, puis chaque pièce invisible touchée (volumes de zone,
-- déclencheurs), ajoutée au filtre au fil des tirs. Les objets au sol ne répondent pas aux rayons (CarryService).
type Rays = { Params: RaycastParams, Exclude: { Instance } }

local function newRays(): Rays
	local exclude: { Instance } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			table.insert(exclude, character)
		end
	end
	local guards = Workspace:FindFirstChild(ACTIVE_GUARDS)
	if guards then
		table.insert(exclude, guards)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	return { Params = params, Exclude = exclude }
end

-- Première pièce visible sous le point (x, z), depuis la hauteur `top` + RAY_HEIGHT.
local function groundAt(x: number, z: number, top: number, rays: Rays): RaycastResult?
	local origin = Vector3.new(x, top + RAY_HEIGHT, z)
	local direction = Vector3.new(0, -RAY_LENGTH, 0)
	for _ = 1, INVISIBLE_SKIPS + 1 do
		local result = Workspace:Raycast(origin, direction, rays.Params)
		if result == nil or result.Instance.Transparency < 1 then
			return result
		end
		table.insert(rays.Exclude, result.Instance)
		rays.Params.FilterDescendantsInstances = rays.Exclude
	end
	return nil
end

local function isStreet(result: RaycastResult?): boolean
	return result ~= nil and result.Instance.Name == ItemRain.StreetName
end

-- Zone du magasin PNJ le plus proche de `position`, à plat ; nil sans magasin dans la carte.
local function zoneAt(position: Vector3): number?
	local best: number? = nil
	local bestDistance = math.huge
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		local zone = store:GetAttribute(ZONE_ATTRIBUTE)
		if type(zone) == "number" and Zones[zone] ~= nil and store:IsA("PVInstance") and inMap(store) then
			local pivot = (store :: PVInstance):GetPivot().Position
			local distance = Vector3.new(pivot.X - position.X, 0, pivot.Z - position.Z).Magnitude
			if distance < bestDistance then
				best, bestDistance = zone, distance
			end
		end
	end
	return best
end

-- L-186 : premier sol plein sous (x, z), s'il est au niveau `top` de la rue, à plat, et sans rien de visible à plus de
-- DecorHeight studs au-dessus de lui (auvent, toit, lampadaire). Le rayon passe les volumes invisibles et reprend juste
-- sous le décor sans collision posé au sol (neige, marquages).
local function openGround(x: number, z: number, top: number, rays: Rays): Vector3?
	local height = top + RAY_HEIGHT
	local bottom = height - RAY_LENGTH
	local highest: number? = nil -- dessus de la première pièce visible
	for _ = 1, GROUND_STEPS do
		if height <= bottom then
			return nil
		end
		local result = Workspace:Raycast(Vector3.new(x, height, z), Vector3.new(0, bottom - height, 0), rays.Params)
		if result == nil then
			return nil
		end
		local y = result.Position.Y
		if result.Instance.Transparency < 1 then
			highest = highest or y
			if result.Instance.CanCollide then
				if math.abs(y - top) > ItemRain.GroundTolerance or result.Normal.Y < GROUND_NORMAL or (highest :: number) - y > ItemRain.DecorHeight then
					return nil
				end
				return result.Position
			end
			height = math.min(height, y) - 0.01
		else
			-- Volume invisible : ignoré pour toute la recherche, le rayon repart du même point.
			table.insert(rays.Exclude, result.Instance)
			rays.Params.FilterDescendantsInstances = rays.Exclude
		end
	end
	return nil
end

-- L-186 : aucune pièce pleine entre le point et ses voisins à Clearance studs (muret, poteau mince entre deux rayons).
local function noWallAround(ground: Vector3, offsets: { Vector3 }, exclude: { Instance }): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.RespectCanCollide = true
	local from = ground + Vector3.new(0, ItemRain.SideHeight, 0)
	for _, offset in offsets do
		if Workspace:Raycast(from, offset, params) ~= nil then
			return false
		end
	end
	return true
end

-- Rectangle à plat où tirer un point : HalfX et HalfZ, marges déjà retirées (≤ 0 : trop étroit), dans le repère de
-- Frame, posé au niveau du sol. Weight : part des tirages.
type Area = { Frame: CFrame, HalfX: number, HalfZ: number, Weight: number }

type Box = { MinX: number, MaxX: number, MinZ: number, MaxZ: number, Bottom: number }

-- L-186 : volumes Bounds des magasins de `zone`, à plat dans le monde.
local function storeBoxes(zone: number): { Box }
	local boxes: { Box } = {}
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		if store:GetAttribute(ZONE_ATTRIBUTE) ~= zone or not inMap(store) then
			continue
		end
		local bounds = store:FindFirstChild(BOUNDS_NAME, true)
		if bounds == nil or not bounds:IsA("BasePart") then
			continue
		end
		local cframe, half = (bounds :: BasePart).CFrame, (bounds :: BasePart).Size / 2
		local right, up, look = cframe.RightVector, cframe.UpVector, cframe.LookVector
		local hx = math.abs(right.X) * half.X + math.abs(up.X) * half.Y + math.abs(look.X) * half.Z
		local hy = math.abs(right.Y) * half.X + math.abs(up.Y) * half.Y + math.abs(look.Y) * half.Z
		local hz = math.abs(right.Z) * half.X + math.abs(up.Z) * half.Y + math.abs(look.Z) * half.Z
		local at = cframe.Position
		table.insert(boxes, { MinX = at.X - hx, MaxX = at.X + hx, MinZ = at.Z - hz, MaxZ = at.Z + hz, Bottom = at.Y - hy })
	end
	return boxes
end

-- L-186 : la rue d'une zone = l'espace entre deux de ses magasins qui se font face, le plus large ; nil sans deux
-- magasins séparés.
local function streetBetweenStores(zone: number): Area?
	local boxes = storeBoxes(zone)
	local best: Area? = nil
	local bestGap = 0
	for i, a in boxes do
		for j = i + 1, #boxes do
			local b = boxes[j]
			local gapX = math.max(a.MinX, b.MinX) - math.min(a.MaxX, b.MaxX)
			local gapZ = math.max(a.MinZ, b.MinZ) - math.min(a.MaxZ, b.MaxZ)
			local gap = math.max(gapX, gapZ)
			if gap <= bestGap then
				continue
			end
			bestGap = gap
			local alongX = gapZ >= gapX -- façades le long de X : la rue s'étend entre elles en Z
			local minX = if alongX then math.min(a.MinX, b.MinX) else math.min(a.MaxX, b.MaxX)
			local maxX = if alongX then math.max(a.MaxX, b.MaxX) else math.max(a.MinX, b.MinX)
			local minZ = if alongX then math.min(a.MaxZ, b.MaxZ) else math.min(a.MinZ, b.MinZ)
			local maxZ = if alongX then math.max(a.MinZ, b.MinZ) else math.max(a.MaxZ, b.MaxZ)
			local halfX, halfZ = (maxX - minX) / 2, (maxZ - minZ) / 2
			best = {
				Frame = CFrame.new((minX + maxX) / 2, math.min(a.Bottom, b.Bottom), (minZ + maxZ) / 2),
				HalfX = if alongX then halfX else halfX - ItemRain.EdgeMargin,
				HalfZ = if alongX then halfZ - ItemRain.EdgeMargin else halfZ,
				Weight = 4 * halfX * halfZ,
			}
		end
	end
	return best
end

-- Où tirer : les rues « Street » ; L-186 : et, pour chaque zone de `zones` qui n'en a pas, l'espace entre ses magasins.
local function currentAreas(byGround: boolean, zones: { number }): { Area }
	local areas: { Area } = {}
	local hasStreet: { [number]: boolean } = {}
	for _, street in currentStreets() do
		local size = street.Size
		table.insert(areas, {
			Frame = street.CFrame * CFrame.new(0, size.Y / 2, 0),
			HalfX = size.X / 2 - ItemRain.EdgeMargin,
			HalfZ = size.Z / 2 - ItemRain.EdgeMargin,
			Weight = size.X * size.Z,
		})
		local zone = if byGround then zoneAt(street.Position) else nil
		if zone ~= nil then
			hasStreet[zone] = true
		end
	end
	if byGround then
		for _, zone in zones do
			local area = if hasStreet[zone] then nil else streetBetweenStores(zone)
			if area ~= nil then
				table.insert(areas, area)
			end
		end
	end
	return areas
end

-- 23/12 (FindSpotIn) : point demandé par un autre service. Zone : la rue entre les magasins de cette zone (jamais ItemRain.Zones) ;
-- Taken, Spacing : à cette distance au moins de ces points ; Clearance : place libre autour ; Near, Radius : dans le carré de
-- demi-côté Radius autour de Near (facultatif).
export type Wanted = { Zone: number, Taken: { Vector3 }, Spacing: number, Clearance: number, Near: Vector3?, Radius: number? }

-- La rue de la zone voulue, réduite au carré autour de Near ; vide si rien ne reste.
local function wantedAreas(wanted: Wanted): { Area }
	local area = streetBetweenStores(wanted.Zone)
	if area == nil then
		return {}
	end
	local near, radius = wanted.Near, wanted.Radius
	if near ~= nil and radius ~= nil then
		local center = area.Frame.Position -- streetBetweenStores : aligné sur le monde
		local minX, maxX = math.max(center.X - area.HalfX, near.X - radius), math.min(center.X + area.HalfX, near.X + radius)
		local minZ, maxZ = math.max(center.Z - area.HalfZ, near.Z - radius), math.min(center.Z + area.HalfZ, near.Z + radius)
		area.Frame = CFrame.new((minX + maxX) / 2, center.Y, (minZ + maxZ) / 2)
		area.HalfX, area.HalfZ = (maxX - minX) / 2, (maxZ - minZ) / 2
	end
	return { area }
end

-- Un point au sol du couloir pour un nouvel objet, et sa zone ; nil sans point à ce tour.
local function findSpot(wanted: Wanted?): (Vector3?, number)
	local byGround = wanted ~= nil or groundOn()
	local rainZones: { number } = if wanted then ItemRain.Zones else EventReach.Keep(ItemRain.Zones) -- 23/12 : à portée des présents
	local list: { Area } = if wanted then wantedAreas(wanted) else currentAreas(byGround, rainZones)
	local total = 0
	for _, area in list do
		total += area.Weight
	end
	if total <= 0 then
		return nil, 0
	end
	local rays = newRays()
	local bodies = table.clone(rays.Exclude) -- sans les volumes invisibles : un mur invisible mais plein compte
	local clearance = if wanted then wanted.Clearance else ItemRain.Clearance
	local offsets = {
		Vector3.new(clearance, 0, 0),
		Vector3.new(-clearance, 0, 0),
		Vector3.new(0, 0, clearance),
		Vector3.new(0, 0, -clearance),
	}
	for _ = 1, ItemRain.SpawnTries do
		local roll = random:NextNumber() * total
		local area = list[#list]
		for _, candidate in list do
			roll -= candidate.Weight
			if roll < 0 then
				area = candidate
				break
			end
		end
		local hx, hz = area.HalfX, area.HalfZ
		if hx <= 0 or hz <= 0 then
			continue
		end
		local inArea = Vector3.new(random:NextNumber(-hx, hx), 0, random:NextNumber(-hz, hz))
		local point: Vector3 = (area.Frame:PointToWorldSpace(inArea)) -- parenthèses : une seule valeur
		local found: Vector3? = nil
		if byGround then
			found = openGround(point.X, point.Z, point.Y, rays)
		else
			local hit = groundAt(point.X, point.Z, point.Y, rays)
			found = if hit ~= nil and isStreet(hit) then hit.Position else nil
		end
		if found == nil then
			continue
		end
		local ground: Vector3 = found
		local clear = true
		for _, offset in offsets do
			local x, z = point.X + offset.X, point.Z + offset.Z
			local free = if byGround then openGround(x, z, point.Y, rays) ~= nil else isStreet(groundAt(x, z, point.Y, rays))
			if not free then
				clear = false
				break
			end
		end
		if clear and byGround then
			clear = noWallAround(ground, offsets, bodies)
		end
		-- Jamais en zone safe (hub compris) : ni le point du sol, ni la hauteur d'un joueur debout dessus (un volume
		-- de zone safe peut commencer au-dessus du sol).
		local standing = ground + Vector3.new(0, STANDING_HEIGHT, 0)
		if not clear or not NightCycleService.IsInCorridor(ground) or SafeZone.Contains(ground) or SafeZone.Contains(standing) then
			continue
		end
		local zone = zoneAt(ground)
		if zone == nil then
			warnOnce("stores", `aucun magasin PNJ (tag {STORE_TAG}, attribut {ZONE_ATTRIBUTE}) dans la carte : rien ne tombe`)
			return nil, 0
		end
		if wanted then
			if zone ~= wanted.Zone or StoreZone.Contains(ground) ~= nil or StoreZone.Contains(standing) ~= nil then
				continue
			end
		elseif table.find(rainZones, zone) == nil then
			continue
		end
		local free = true
		local spacing = if wanted then wanted.Spacing else ItemRain.MinSpacing
		for _, other in if wanted then wanted.Taken else onGround :: any do
			if (other - ground).Magnitude < spacing then
				free = false
				break
			end
		end
		if free then
			return ground, zone
		end
	end
	return nil, 0
end

-- Chute et pose --------------------------------------------------------------------------------------

-- L'objet, déjà posé à son point par CarryService, part de FallHeight studs au-dessus et y retombe en FallTime s
-- (chute accélérée). Appelé dans sa propre tâche, juste après la pose : le premier PivotTo passe avant la
-- réplication, les clients le voient arriver d'en haut. S'arrête si l'objet est ramassé ou retiré.
local function fall(model: Model)
	local height, duration = ItemRain.FallHeight, ItemRain.FallTime
	if height <= 0 or duration <= 0 then
		return
	end
	local landed = model:GetPivot()
	-- Cantin 18/12 (Features.ItemRainClientFall / …Dev, perf phase 3) : même chute (QuadIn = height × (1 − alpha²) plus
	-- bas), jouée par chaque client (ClientMotionController) comme le fourgon ; le serveur pose l'objet tout de suite au
	-- sol (une seule réplication de ses pièces). Tirage, récompense et ramassage restent au serveur. Coupé : comme avant.
	if LiveFeatures.On("ItemRainClientFall") then
		ClientMotion.Start(model, landed + Vector3.new(0, height, 0), landed, duration, "QuadIn")
		return
	end
	local started = os.clock()
	while model.Parent ~= nil do
		local alpha = math.min((os.clock() - started) / duration, 1)
		model:PivotTo(landed + Vector3.new(0, height * (1 - alpha * alpha), 0))
		if alpha >= 1 then
			break
		end
		task.wait()
	end
end

-- Fait tomber un objet. false si rien n'est tombé à ce tour (pas de point, tirage vide, refus de CarryService).
local function dropOne(): boolean
	local ground, zone = findSpot()
	if ground == nil then
		return false
	end
	local content, luck = StoreHeistService.DrawForZone(zone)
	if content == nil then
		warnOnce(`draw.{zone}`, `aucun objet ne peut sortir en zone {zone} (Config : ShelfBoxes, ShelfOpen, Items) : rien ne tombe là`)
		return false
	end
	local payload: CarryTypes.NPCItemPayload = {
		Kind = "NPCItem",
		ItemId = content.ItemId,
		Rarity = content.Rarity,
		Mutation = content.Mutation,
		Zone = zone,
		StoreId = ItemRain.StoreId,
		SlotId = ItemRain.SlotId,
		Luck = luck,
		Weight = content.Weight, -- Cantin 06/12 (Features.WeightAllBoxes) : poids tiré par DrawForZone ; coupé : nil, comme avant
	}
	local dropId, model = CarryService.PlaceItemDrop(payload, ground, ItemRain.Lifetime)
	if dropId == nil then
		return false
	end
	onGround[dropId] = ground
	rainPayloads[payload] = true
	dropped += 1
	if model then
		task.spawn(fall, model)
	end
	log(`{dropId} : {content.Rarity} ({content.ItemId}) tombe en zone {zone}, chance ×{luck}`)
	return true
end

-- Oublie les objets de la pluie qui ne sont plus au sol (ramassés ou disparus). Renvoie ceux qui restent.
local function countOnGround(): number
	local count = 0
	for dropId in onGround do
		if CarryService.GetDrop(dropId) == nil then
			onGround[dropId] = nil
		else
			count += 1
		end
	end
	return count
end

-- Début, fin, tour --------------------------------------------------------------------------------------

local function notifyAll(message: string)
	Net.Server.Notify:FireAll(message, NOTIFY_KIND)
end

local function begin()
	dropped, pickedUp, banked = 0, 0, 0
	nextDropAt = os.clock() -- le premier objet tombe tout de suite
	local endsAt = Workspace:GetAttribute(LiveEvents.EndsAtAttribute)
	local format = LiveEvents.ById[ItemRain.EventId]
	local remaining = if type(endsAt) == "number" then endsAt - Workspace:GetServerTimeNow() elseif format then format.Duration else 0
	notifyAll(string.format(ItemRain.Messages.Started, LiveEvents.FormatTimer(remaining)))
	log(`la pluie commence pour {math.round(remaining)} s : un objet toutes les {ItemRain.DropEvery} s, {ItemRain.MaxOnGround} au sol au plus`)
end

local function finish()
	notifyAll(ItemRain.Messages.Ended)
	print(`[ItemRainService] fin de la pluie : {dropped} objet(s) tombé(s), {pickedUp} ramassé(s), {banked} rangé(s) en base, {countOnGround()} encore au sol`)
end

local function step()
	local running = Workspace:GetAttribute(LiveEvents.IdAttribute) == ItemRain.EventId
	if running ~= raining then
		raining = running
		if running then
			begin()
		else
			finish()
		end
	end
	if not raining then
		return
	end
	local t = os.clock()
	if t < nextDropAt then
		return
	end
	nextDropAt = t + ItemRain.DropEvery -- un seul objet par tour, jamais de rattrapage
	if ItemRain.PauseAtNight and NightCycleService.IsNight() and Workspace:GetAttribute("NightStreetOpen") ~= true then
		return -- couloir fermé (Cantin 23/12, NightStreetOpen : ouvert, il pleut aussi la nuit)
	end
	if countOnGround() >= ItemRain.MaxOnGround then
		return -- plafond
	end
	dropOne()
end

-- Télémétrie ------------------------------------------------------------------------------------------

local function logItem(player: Player, key: string, payload: any)
	local ok, err = pcall(TelemetryService.LogEvent :: any, player, key, { `Zone - {payload.Zone}`, `Rarity - {payload.Rarity}` })
	if not ok then
		warn(`[ItemRainService] télémétrie {key} : {err}`)
	end
end

local function onCarryStarted(player: Player, payload: any)
	if rainPayloads[payload] == true then
		rainPayloads[payload] = false
		pickedUp += 1
		logItem(player, "ItemRainPickup", payload)
	end
end

local function onCarryEnded(player: Player, payload: any, result: string, _reason: string)
	if result == "Consumed" and rainPayloads[payload] ~= nil then
		rainPayloads[payload] = nil
		banked += 1
		logItem(player, "ItemRainBanked", payload)
	end
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

function ItemRainService.IsRaining(): boolean
	return raining
end

-- L-186 : la pluie peut-elle tomber quelque part ? Interrupteur coupé : toujours oui, comme avant.
function ItemRainService.CanStart(): (boolean, string)
	if groundOn() then
		for _ = 1, START_TRIES do
			if findSpot() ~= nil then
				return true, ""
			end
		end
		warn("[ItemRainService] pluie refusée : aucun sol libre trouvé dans le couloir (rues « Street », espaces entre les magasins)")
		return false, ItemRain.Messages.NoGround
	end
	return true, ""
end

function ItemRainService.FindSpotIn(wanted: Wanted): Vector3?
	return (findSpot(wanted))
end

function ItemRainService.GetStats(): Stats
	return { Dropped = dropped, PickedUp = pickedUp, Banked = banked, OnGround = countOnGround() }
end

------------------------------------------------------------------------------
-- Démarrage
------------------------------------------------------------------------------

function ItemRainService.Init()
	CarryService.OnCarryStarted(onCarryStarted)
	CarryService.OnCarryEnded(onCarryEnded)
	-- L-186 : un lancement sans aucun point de chute est refusé avec sa raison, au lieu d'annoncer 15 min pour rien
	-- (même accroche que HillService). Service absent (bancs) : rien.
	local module = script.Parent:FindFirstChild("EventService")
	if module ~= nil and module:IsA("ModuleScript") then
		local events: any = require(module) :: any
		local launch = events.Launch
		events.Launch = function(eventId: string, who: string): (boolean, string)
			if eventId == ItemRain.EventId then
				local ok, why = ItemRainService.CanStart()
				if not ok then
					return false, why
				end
			end
			return launch(eventId, who)
		end
	end
end

function ItemRainService.Start()
	if loopStarted then
		return
	end
	loopStarted = true
	while true do
		local ok, err = pcall(step :: any) -- :: any : l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok then
			warn(`[ItemRainService] tour : {err}`)
		end
		task.wait(ItemRain.TickInterval)
	end
end

return ItemRainService

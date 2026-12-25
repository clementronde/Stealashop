--!strict
-- EventActionsService (L-1023, 23/12 ; Features.EventActions, lu en continu) : une action pendant deux admin abuse à thème.
-- Valeurs et textes : Config/EventActions. Le thème se lit dans les attributs du Workspace d'AdminAbuseService ; ce service ne
-- change ni le décor, ni les boosts, ni EventMutations.
--
--   DISCO          la boule va au-dessus d'une rue et lâche une caisse par joueur présent au début de la vague.
--   METEOR SHOWER  des météores tombent dans une rue. PV en coups partagés (cible de WindowService ; un coup = 1, quelle que soit
--                  l'arme, comptés ici) ; cassé, il laisse une caisse à chaque joueur qui l'a frappé MinHits fois.
--
-- Règles :
--   - une caisse par joueur et par vague au plus (EventGate, demandé par StoreHeistService à chaque ouverture) ; chaque caisse est
--     de la zone d'un des ayants droit et ne s'ouvre qu'à un joueur de cette zone : autant de caisses que d'ayants droit par zone,
--     personne ne prend celle d'un autre. Zone d'un joueur : BestHeistZone, relevée au début de la vague ;
--   - pas là au début de la vague (arrivé d'un autre serveur, revenu) : rien pour cette vague ;
--   - caisse = rayon d'événement de StoreHeistService (AddEventShelf), comme le camion : maintien, portage, batte, ni vigile ni témoin ;
--   - place : ItemRainService.FindSpotIn (rue entre les magasins d'une zone ouverte, sol libre, jamais en zone safe ni dans un
--     magasin) ; zone au hasard, chacune son tour ; sans place dans une zone, la suivante ; zones 7 et plus ouvertes : jamais
--     au-delà de la plus haute zone qu'un joueur présent peut braquer (Shared/EventReach) ;
--   - fin du thème, interrupteur coupé, tombée de la nuit : tout est retiré (une ouverture commencée va au bout, _EndEventStore).
--     Joueur parti : son droit et sa caisse encore fermée aussi.
--
-- Décor sur la map (Clément 24/12, Shared/EventDecor ; Features.EventDiscoReflections, EventDiscoReflectionsPhone, EventVolcano,
-- EventMeteorDrops ; réglages Config.Decor). Seulement quand ses modèles sont dans Assets/FX/Evenements ; sinon, et interrupteurs
-- coupés, tout ce qui précède, exactement. Le serveur publie ReplicatedStorage/EventScene (début, graine, milieu des rues,
-- ouverture de la boule, roches en vol) ; chaque client dessine le reste (EventDecorController). Ce qui change ici :
--   DISCO          plus de boule dans le Workspace : chaque joueur la voit au milieu de la rue où il est. La caisse de chacun
--                  tombe de cette boule, dans la rue où il se trouvait au début de la vague (rue pleine ou fermée : la rue tirée).
--   METEOR SHOWER  le volcan est posé derrière le lobby (attribut Place, Persistent, sans collision). Avec EventMeteorDrops, les
--                  météores partent du cratère en arc (3 à 5 s) et tombent dans les rues où il y a des joueurs : jamais dans un
--                  magasin ni en zone safe (FindSpotIn), ni sur un joueur, ni derrière un obstacle sur la fin du vol ; cassé, le
--                  météore reste ouvert (attribut MeteorOpen) jusqu'à la fin de la vague. Aucun dégât.
-- Nombre de caisses, droits, raretés, vagues : inchangés.
--
-- L-1050 points 11 et 12 (Clément 25/12 ; Features.EventZones, lu au début de chaque événement ; réglages Config.Zones), avec ou sans décor :
--   DISCO          la boule repart toutes les StopInterval s vers une autre rue, tirée ici (BallWeights : plus loin, plus rare). À une
--                  vague, la caisse de chacun est tirée dans l'une des DropStops rues qui viennent, jamais plus loin que ce qu'il peut
--                  atteindre ; son joueur est prévenu quand elle tombe. Où se tient le joueur ne compte plus.
--   METEOR SHOWER  Zones.Meteors météores, chacun dans sa rue ; PV = coups × force conseillée de la zone ; un coup retire la force du
--                  frappeur (attributs MeteorHP, MeteorMaxHP, MeteorZone, MeteorLanded pour la barre de Clément).
-- Nombre de caisses, zone de l'objet, droits et vagues : toujours les mêmes. Coupé : tout ce qui précède, exactement.
--
-- Tester en Studio : panneau admin, DISCO ou METEOR SHOWER, « THIS SERVER ».
--
-- API (serveur) : EventActionsService.GetState() -> { Wave: number, Zone: number?, Crates: number, Meteors: number, Decor: string? }

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local AdminAbuse = require(Shared.Config.AdminAbuse)
local Config = require(Shared.Config.EventActions)
local ProductIds = require(Shared.Config.ProductIds)
local Rewards = require(Shared.Config.Rewards)
local Zones = require(Shared.Config.Zones)
local BoxZoneTag = require(Shared.BoxZoneTag)
local ClientMotion = require(Shared.ClientMotion)
local EventDecor = require(Shared.EventDecor)
local EventReach = require(Shared.EventReach)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)
local ShelfOpenState = require(Shared.ShelfOpenState)
local ZoneBoxEverywhere = require(Shared.ZoneBoxEverywhere)

local AdminAbuseService = require(script.Parent.AdminAbuseService)
local DataService = require(script.Parent.DataService)
local ItemRainService = require(script.Parent.ItemRainService)
local NightCycleService = require(script.Parent.NightCycleService)
local StoreHeistService = require(script.Parent.StoreHeistService)
local WindowService = require(script.Parent.WindowService)

local TICK = 0.5
local NIGHT_FALLS_ATTRIBUTE = "NightFallsAt" -- NightCycleService
local SHELF_BOX_TAG = "ShelfBox" -- StoreHeistService
local SPOT_TRIES = 3 -- recherches de FindSpotIn par point
-- PV de la cible : assez pour qu'aucune arme ne la casse, les coups sont comptés ici (comme DisplayGlassService).
local TARGET_HP = 1e300
local ROUNDING = 1e-6 -- coups restants d'un météore : reste d'arrondi des nombres à virgule

type Crate = { Id: string, Zone: number, Box: Instance? }
-- Left : coups restants (Config.Zones : en coups d'un joueur à la force conseillée, Strength ; Strength nil : un coup = 1).
type Meteor = { Model: Model, Ground: Vector3, Zone: number, Target: string?, Hits: { [number]: number }, Left: number, Rock: Instance?, Strength: number? }
-- Décor publié (Shared/EventDecor) : milieu de la rue de chaque zone, au sol ; volcan posé et son cratère.
type Scene = { Kind: string, Folder: Folder, Middles: { [number]: Vector3 }, Volcano: Model?, Crater: Vector3? }
type Wave = {
	Number: number,
	Zone: number,
	Center: Vector3,
	Present: { [number]: number }, -- UserId -> zone, relevés au début de la vague
	Stand: { [number]: number }, -- UserId -> rue où il se trouvait au début de la vague (décor seulement)
	Opened: { Model }, -- météores cassés restés ouverts (décor seulement)
	Rights: { [number]: number }, -- UserId -> zone de sa caisse, une fois la caisse posée
	Crates: { Crate },
	Meteors: { Meteor },
	Taken: { Vector3 },
	-- Config.Zones : UserId -> rue de la boule (1 à DropStops) où sa caisse tombera ; rues des météores, dans l'ordre.
	Plan: { [number]: number },
	Streets: { number }?,
}
-- Promenade de la boule (Config.Zones) : numéro et zone de sa rue, milieu des rues au sol, prochaines rues déjà tirées.
type Stroll = { Stop: number, Zone: number, Middles: { [number]: Vector3 }, Route: { number } }
type Run = { Key: string, Theme: string, StartsAt: number, Last: number, Zones: { number }, Ball: Model?, Scene: Scene?, Spread: boolean, Stroll: Stroll? }

local EventActionsService = {}

local random = Random.new()
local run: Run? = nil
local wave: Wave? = nil
local crateCount = 0
local noticedAt: { [Player]: number } = {}
local warned: { [string]: boolean } = {}
local started = false

local function warnOnce(key: string, message: string)
	if not warned[key] then
		warned[key] = true
		warn(`[EventActionsService] {message}`)
	end
end

local function notify(player: Player, message: string, kind: string)
	Net.Server.Notify:Fire(player, message, kind)
end

-- Modèles ----------------------------------------------------------------------------------------------------------

-- Copie du modèle de Clément sans script, sans collision ; absent : boule du code (jeu DEV et Studio), nil ailleurs.
local function newModel(asset: string, size: number, color: Color3, bottomPivot: boolean): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local template = if assets then assets:FindFirstChild(asset, true) else nil
	local decor = EventDecor.Assets()
	if template ~= nil and decor ~= nil and template:IsDescendantOf(decor) then
		template = nil -- modèles du décor (Assets/FX/Evenements) : lus par le décor seulement, jamais par la boule ni le météore d'avant
	end
	local model: Model
	if template ~= nil and template:IsA("Model") then
		model = template:Clone()
	elseif ProductIds.IsDev or RunService:IsStudio() then
		model = Instance.new("Model")
		local part = Instance.new("Part")
		part.Name = "Root"
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.one * size
		part.Color = color
		part.Material = if bottomPivot then Enum.Material.Slate else Enum.Material.Metal
		if bottomPivot then
			part.PivotOffset = CFrame.new(0, -size / 2, 0)
		end
		part.Parent = model
		model.PrimaryPart = part
	else
		warnOnce(asset, `modèle {asset} absent de ReplicatedStorage/Assets`)
		return nil
	end
	model.Name = string.gsub(asset, "^ENV_Event_", "Event")
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("LuaSourceContainer") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
		end
	end
	return model
end

-- Caisses ----------------------------------------------------------------------------------------------------------

-- Point libre près de `center` (dans la rue de `street`), sinon, avec `ring`, sur le cercle libre autour de lui.
local function crateSpot(current: Wave, street: number, center: Vector3, radius: number, index: number, ring: boolean): Vector3?
	for _ = 1, SPOT_TRIES do
		local spot = ItemRainService.FindSpotIn({ Zone = street, Taken = current.Taken, Spacing = Config.CrateSpacing, Clearance = 3, Near = center, Radius = radius })
		if spot ~= nil then
			table.insert(current.Taken, spot)
			return spot
		end
	end
	if not ring then
		return nil
	end
	local angle = index / Config.MaxCrates * 2 * math.pi
	return center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * Config.RingRadius
end

-- Une caisse de la zone de `userId`, partie de `from`, près de `center` dans la rue de `street`, et le droit de l'ouvrir.
-- `other` (décor) : sans place dans cette rue, la caisse tombe au centre de la vague, partie de `other`.
local function dropCrate(current: Wave, userId: number, street: number, center: Vector3, radius: number, from: Vector3, lifetime: number, other: Vector3?): boolean
	local zone = current.Present[userId]
	if zone == nil or current.Rights[userId] ~= nil or #current.Crates >= Config.MaxCrates then
		return false
	end
	local rarity = ZoneBoxEverywhere.DrawRarity(Rewards.ZoneBox.Zone, zone, random)
	if rarity == nil then
		warnOnce(`rarity.{zone}`, `aucune rareté de caisse en zone {zone} (Config/Rarities.ZoneOdds)`)
		return false
	end
	crateCount += 1
	local id = Config.StoreIdPrefix .. crateCount
	local wanted: any = crateSpot(current, street, center, radius, #current.Crates + 1, other == nil)
	if wanted == nil then
		from = other or from
		wanted = crateSpot(current, current.Zone, current.Center, radius, #current.Crates + 1, true)
	end
	local spot: Vector3 = wanted
	-- Rayon de zone 1 et caisse de zone N : l'étiquette « ZONE N » se montre (Shared/BoxZoneTag) et l'objet sort de la zone N.
	local tagged = BoxZoneTag.Enabled()
	local shelf = StoreHeistService.AddEventShelf({
		Id = id,
		Zone = if tagged then 1 else zone,
		ExactRarity = Config.ExactRarity,
		Spots = { { CFrame = CFrame.new(spot), Rarity = rarity, From = from, Zone = if tagged then zone else nil } },
		Lifetime = lifetime,
	})
	if shelf == nil then
		return false
	end
	local box: Instance? = nil
	for _, descendant in shelf:GetDescendants() do
		if CollectionService:HasTag(descendant, SHELF_BOX_TAG) then
			box = descendant
		end
	end
	table.insert(current.Crates, { Id = id, Zone = zone, Box = box })
	current.Rights[userId] = zone
	return true
end

-- `userId` a-t-il déjà ouvert (ou commencé à ouvrir) une caisse de la vague ? L'attribut reste lisible sur la caisse retirée.
local function hasOpened(current: Wave, userId: number): boolean
	for _, crate in current.Crates do
		if crate.Box ~= nil and crate.Box:GetAttribute(ShelfOpenState.ByAttribute) == userId then
			return true
		end
	end
	return false
end

-- StoreHeistService.EventGate : true = cette caisse n'est pas pour lui (il est prévenu). Rayon d'un autre événement : false.
local function eventGate(player: Player, storeId: string): boolean
	if string.sub(storeId, 1, #Config.StoreIdPrefix) ~= Config.StoreIdPrefix then
		return false
	end
	local text = Config.Messages.NotEntitled
	local current = wave
	if current ~= nil then
		local right = current.Rights[player.UserId]
		for _, crate in current.Crates do
			if crate.Id == storeId and right ~= nil then
				if hasOpened(current, player.UserId) then
					text = Config.Messages.AlreadyOpened
				elseif crate.Zone == right then
					return false
				else
					text = string.format(Config.Messages.OtherZone, crate.Zone, right)
				end
			end
		end
		if right == nil and current.Plan[player.UserId] ~= nil then
			text = Config.Zones.Messages.InBall
		end
	end
	local now = os.clock()
	if now - (noticedAt[player] or -math.huge) >= Config.NoticeInterval then
		noticedAt[player] = now
		notify(player, text, "Warning")
	end
	return true
end

-- Vagues -------------------------------------------------------------------------------------------------------------

local function removeMeteor(current: Wave, meteor: Meteor)
	local index = table.find(current.Meteors, meteor)
	if index ~= nil then
		table.remove(current.Meteors, index)
	end
	if meteor.Target ~= nil then
		WindowService.RemoveTarget(meteor.Target)
	end
	if meteor.Rock ~= nil then
		meteor.Rock:Destroy()
	end
	meteor.Model:Destroy()
end

local function clearWave()
	local current = wave
	wave = nil
	if current == nil then
		return
	end
	for _, meteor in table.clone(current.Meteors) do
		removeMeteor(current, meteor)
	end
	for _, crate in current.Crates do
		StoreHeistService.RemoveEventShelf(crate.Id)
	end
	for _, model in current.Opened do
		model:Destroy()
	end
end

local function zoneOf(player: Player): number
	local data = DataService.Get(player) :: any
	local best = if type(data) == "table" then data.BestHeistZone else nil
	return if type(best) == "number" and best == best then math.clamp(math.floor(best), 1, #Zones) else 1
end

-- Zone et centre de la vague : la prochaine zone de la liste où il y a de la place (chaque zone son tour, ordre au hasard).
local function pickPlace(current: Run): (number?, Vector3?)
	local last = EventReach.Last() or #Zones
	for index = #current.Zones, 1, -1 do -- tirées avant le départ d'un joueur plus avancé
		if current.Zones[index] > last then
			table.remove(current.Zones, index)
		end
	end
	for _ = 1, #Zones do
		if #current.Zones == 0 then
			for zone = 1, last do
				table.insert(current.Zones, random:NextInteger(1, #current.Zones + 1), zone)
			end
		end
		local zone = table.remove(current.Zones) :: number
		for _ = 1, SPOT_TRIES do
			local spot = ItemRainService.FindSpotIn({ Zone = zone, Taken = {}, Spacing = 0, Clearance = Config.CenterClearance })
			if spot ~= nil then
				return zone, spot
			end
		end
	end
	warnOnce("place", "aucun sol libre dans le couloir : vague annulée")
	return nil, nil
end

local function discoWave(active: Run, current: Wave)
	local above = current.Center + Vector3.new(0, Config.BallHeight, 0)
	local ball = active.Ball
	if ball == nil then
		ball = newModel(Config.BallAsset, Config.FallbackBallSize, Color3.fromRGB(214, 220, 235), false)
		if ball ~= nil then
			ball.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- se voit de toute la rue
			ball:PivotTo(CFrame.new(above))
			ball.Parent = Workspace
			active.Ball = ball
		end
	else
		ClientMotion.Start(ball, ball:GetPivot(), CFrame.new(above) * ball:GetPivot().Rotation, Config.BallMoveTime, "QuadOut")
	end
	task.delay(Config.BallMoveTime, function()
		if wave ~= current then
			return
		end
		for userId in current.Present do
			dropCrate(current, userId, current.Zone, current.Center, Config.CrateRadius, above, Config.CrateLifetime, nil)
		end
	end)
end

-- Décor ------------------------------------------------------------------------------------------------------------

-- Premier obstacle visible sur le segment (les volumes invisibles ne comptent pas, comme dans les scripts de Clément).
local function visibleHit(origin: Vector3, direction: Vector3, ignored: { Instance }?): RaycastResult?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = ignored or {}
	for _ = 1, 16 do
		params.FilterDescendantsInstances = ignore
		local hit = Workspace:Raycast(origin, direction, params)
		if hit == nil or hit.Instance.Transparency < 0.9 then
			return hit
		end
		table.insert(ignore, hit.Instance)
	end
	return nil
end

-- Décor voulu pour ce thème : interrupteurs allumés et modèles de Clément dans la place ; nil : comme avant.
local function decorKind(theme: string): string?
	if theme == Config.DiscoTheme then
		local on = LiveFeatures.On(EventDecor.Switches.Disco) or LiveFeatures.On(EventDecor.Switches.DiscoPhone)
		return if on and EventDecor.Ready(EventDecor.Kinds.Disco) then EventDecor.Kinds.Disco else nil
	end
	return if LiveFeatures.On(EventDecor.Switches.Volcano) and EventDecor.Ready(EventDecor.Kinds.Volcano) then EventDecor.Kinds.Volcano else nil
end

local function closeScene(active: Run)
	local scene = active.Scene
	active.Scene = nil
	if scene ~= nil then
		scene.Folder:Destroy()
		if scene.Volcano ~= nil then
			scene.Volcano:Destroy()
		end
	end
end

-- Milieu de la rue de chaque zone, posé sur le sol (jamais sur la tête d'un joueur qui s'y tient).
local function streetGrounds(): { [number]: Vector3 }
	local characters: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character ~= nil then
			table.insert(characters, player.Character)
		end
	end
	local grounds: { [number]: Vector3 } = {}
	for zone, middle in EventDecor.StreetMiddles() do
		local hit = visibleHit(middle + Vector3.new(0, 60, 0), Vector3.new(0, -120, 0), characters)
		grounds[zone] = if hit then Vector3.new(middle.X, hit.Position.Y, middle.Z) else middle
	end
	return grounds
end

local function openScene(active: Run, kind: string)
	local folder = Instance.new("Folder")
	folder.Name = EventDecor.SceneName
	folder:SetAttribute("Kind", kind)
	folder:SetAttribute("At", active.StartsAt)
	folder:SetAttribute("Seed", random:NextInteger(1, 2 ^ 30))
	local scene: Scene = { Kind = kind, Folder = folder, Middles = streetGrounds(), Volcano = nil, Crater = nil }
	for zone, ground in scene.Middles do
		folder:SetAttribute(`Ball_{zone}`, ground)
	end
	if kind == EventDecor.Kinds.Volcano then
		local assets = EventDecor.Assets() :: Instance
		local volcano = (assets:FindFirstChild(EventDecor.Models.Volcano) :: Model):Clone()
		local place = volcano:GetAttribute("Place") :: CFrame
		for _, descendant in volcano:GetDescendants() do
			if descendant:IsA("LuaSourceContainer") then
				descendant:Destroy()
			elseif descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanTouch = false
				descendant.CanQuery = false
			end
		end
		volcano.Name = "EventVolcano"
		volcano.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		volcano:PivotTo(place)
		volcano.Parent = Workspace
		scene.Volcano = volcano
		scene.Crater = EventDecor.Volcano.Crater(place)
		folder:SetAttribute("Crater", scene.Crater)
	end
	folder.Parent = ReplicatedStorage
	if active.Ball ~= nil then -- la boule d'avant laisse la place à celle de chaque client
		active.Ball:Destroy()
		active.Ball = nil
	end
	active.Scene = scene
end

-- La boule de chaque rue s'ouvre, puis la caisse de chacun tombe dans la rue où il se trouvait.
local function discoDecorWave(scene: Scene, current: Wave)
	scene.Folder:SetAttribute("OpenAt", Workspace:GetServerTimeNow() + Config.BallMoveTime - EventDecor.Disco.OpenTime)
	local up = Vector3.new(0, EventDecor.Disco.BaseHeight + EventDecor.Disco.CenterHeight, 0)
	task.delay(Config.BallMoveTime, function()
		if wave ~= current then
			return
		end
		for userId in current.Present do
			local street = current.Stand[userId] or current.Zone
			local middle = scene.Middles[street] or current.Center
			dropCrate(current, userId, street, middle, Config.CrateRadius, middle + up, Config.CrateLifetime, (scene.Middles[current.Zone] or current.Center) + up)
		end
	end)
end

-- Zones tirées (Config.Zones) -----------------------------------------------------------------------------------------

-- Dernière zone où une caisse ou un météore peut tomber maintenant : jamais une zone fermée (#Zones).
local function lastZone(): number
	return math.min(math.max(EventReach.Last() or #Zones, Config.Zones.MinReach), #Zones)
end

-- La prochaine rue de la boule, au poids de sa zone ; jamais deux fois la même de suite s'il y en a une autre.
local function drawStreet(middles: { [number]: any }, last: number, except: number): number
	local total = 0
	local parts: { [number]: number } = {}
	for zone = 1, last do
		if middles[zone] ~= nil and zone ~= except then
			parts[zone] = Config.Zones.BallWeights[zone] or 0
			total += parts[zone]
		end
	end
	local roll = random:NextNumber() * total
	for zone = 1, last do
		local part = parts[zone] or 0
		if part > 0 and roll < part then
			return zone
		end
		roll -= part
	end
	return except
end

-- La boule part vers la rue de `zone` et y est après la durée rendue. Décor : publié, chaque client la dessine ; sinon : la boule du code.
local function moveBall(active: Run, stroll: Stroll, zone: number): number
	local settings = Config.Zones
	local from, to = stroll.Middles[stroll.Zone], stroll.Middles[zone]
	local travel = math.clamp((to - from).Magnitude / settings.TravelSpeed, settings.TravelMin, settings.TravelMax)
	stroll.Zone = zone
	local scene = active.Scene
	if scene ~= nil then
		scene.Folder:SetAttribute("BallFrom", from)
		scene.Folder:SetAttribute("BallTo", to)
		scene.Folder:SetAttribute("BallTime", travel)
		scene.Folder:SetAttribute("BallAt", Workspace:GetServerTimeNow())
		return travel
	end
	local above = CFrame.new(to + Vector3.new(0, Config.BallHeight, 0))
	local ball = active.Ball
	if ball == nil then
		ball = newModel(Config.BallAsset, Config.FallbackBallSize, Color3.fromRGB(214, 220, 235), false)
		if ball ~= nil then
			ball.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- se voit de toute la rue
			ball:PivotTo(above)
			ball.Parent = Workspace
			active.Ball = ball
		end
	else
		ClientMotion.Start(ball, ball:GetPivot(), above * ball:GetPivot().Rotation, travel, "QuadOut")
	end
	return travel
end

-- Les rues de la vague, dont une au moins à la portée de tous, et celle où tombera la caisse de chacun : au hasard parmi celles qu'il
-- peut atteindre.
local function planWave(stroll: Stroll, current: Wave)
	local reach: { [number]: number } = {}
	local weakest = #Zones
	for userId in current.Present do
		local player = Players:GetPlayerByUserId(userId)
		reach[userId] = math.max(if player then EventReach.Of(player) else 1, Config.Zones.MinReach)
		weakest = math.min(weakest, reach[userId])
	end
	local last, previous, shared = lastZone(), stroll.Zone, false
	table.clear(stroll.Route)
	for stop = 1, Config.Zones.DropStops do
		previous = drawStreet(stroll.Middles, if stop == Config.Zones.DropStops and not shared then weakest else last, previous)
		shared = shared or previous <= weakest
		table.insert(stroll.Route, previous)
	end
	for userId, limit in reach do
		local open: { number } = {}
		for stop, zone in stroll.Route do
			if zone <= limit then
				table.insert(open, stop)
			end
		end
		current.Plan[userId] = if #open > 0 then open[random:NextInteger(1, #open)] else 1
	end
end

-- Les caisses prévues dans cette rue : la boule s'ouvre en arrivant, elles en tombent, chacun est prévenu de la sienne.
local function dropStop(active: Run, current: Wave, stop: number, zone: number, middle: Vector3, travel: number)
	local wanted = false
	for _, planned in current.Plan do
		wanted = wanted or planned == stop
	end
	if not wanted then
		return
	end
	local scene = active.Scene
	local height = if scene ~= nil then EventDecor.Disco.BaseHeight + EventDecor.Disco.CenterHeight else Config.BallHeight
	if scene ~= nil then
		scene.Folder:SetAttribute("OpenAt", Workspace:GetServerTimeNow() + travel)
	end
	task.delay(travel + EventDecor.Disco.OpenTime, function()
		if wave ~= current then
			return
		end
		current.Zone = zone
		current.Center = ItemRainService.FindSpotIn({ Zone = zone, Taken = {}, Spacing = 0, Clearance = Config.CenterClearance, Near = middle, Radius = Config.CrateRadius }) or middle
		for userId, planned in current.Plan do
			if planned == stop and dropCrate(current, userId, zone, current.Center, Config.CrateRadius, middle + Vector3.new(0, height, 0), Config.CrateLifetime, nil) then
				local player = Players:GetPlayerByUserId(userId)
				if player ~= nil then
					notify(player, string.format(Config.Zones.Messages.Crate, zone), "Success")
				end
			end
		end
	end)
end

-- DISCO : la promenade de la boule, dès le début de l'événement ; elle attend au-dessus de sa première rue.
local function openStroll(active: Run)
	if active.Stroll == nil then
		local middles: { [number]: any } = streetGrounds()
		local zone = drawStreet(middles, #Zones, 0)
		if middles[zone] == nil then
			warnOnce("rues", "aucun magasin PNJ : pas de rue pour la boule")
			return
		end
		active.Stroll = { Stop = -1, Zone = zone, Middles = middles, Route = {} }
	end
	local stroll = active.Stroll :: Stroll
	local scene = active.Scene
	if (if scene ~= nil then scene.Folder:GetAttribute("BallTo") == nil else active.Ball == nil) then
		moveBall(active, stroll, stroll.Zone) -- elle apparaît (ou le décor vient d'arriver) : sur place
	end
end

-- La boule repart toutes les StopInterval s ; les premières rues d'une vague sont celles de planWave.
local function strollStep(active: Run, elapsed: number)
	local stroll = active.Stroll
	local stop = math.floor(elapsed / Config.Zones.StopInterval)
	if stroll == nil or elapsed < 0 or stop <= stroll.Stop then
		return
	end
	stroll.Stop = stop
	local zone = table.remove(stroll.Route, 1) or drawStreet(stroll.Middles, #Zones, stroll.Zone)
	local travel = moveBall(active, stroll, zone)
	local current = wave
	local perWave = Config.WaveInterval // Config.Zones.StopInterval
	local inWave = stop % perWave + 1
	-- `wave` reste celle d'avant après la dernière, ou quand une vague est sautée (nuit proche) : ses caisses sont déjà tombées.
	if current ~= nil and current.Number == stop // perWave + 1 and inWave <= Config.Zones.DropStops then
		dropStop(active, current, inWave, zone, stroll.Middles[zone], travel)
	end
end

-- Rues des météores : la première à la portée du plus faible des présents, puis toutes les autres au hasard.
local function spreadStreets(current: Wave): { number }
	local weakest = #Zones
	for userId in current.Present do
		local player = Players:GetPlayerByUserId(userId)
		weakest = math.min(weakest, if player then EventReach.Of(player) else 1)
	end
	local first = random:NextInteger(1, weakest)
	local list: { number } = {}
	for zone = 1, lastZone() do
		if zone ~= first then
			table.insert(list, random:NextInteger(1, #list + 1), zone)
		end
	end
	table.insert(list, 1, first)
	return list
end

-- Météores de la vague et coups de chacun, à la force conseillée.
local function meteorCount(current: Wave, players: number): (number, number)
	if current.Streets ~= nil then
		local count = math.clamp(Config.Zones.Meteors, 1, Config.MaxMeteors)
		return count, math.ceil(Config.HitsPerPlayer * math.max(1, players / count))
	end
	local count = math.clamp(math.ceil(players / Config.PlayersPerMeteor), 1, Config.MaxMeteors)
	return count, math.ceil(Config.HitsPerPlayer * players / count)
end

-- PV restants, en coups et (Config.Zones) en dégâts ; jamais 0 tant qu'il n'est pas cassé.
local function showHits(meteor: Meteor)
	local left = if meteor.Left > ROUNDING then meteor.Left else 0
	meteor.Model:SetAttribute(Config.HitsAttribute, math.ceil(left - ROUNDING))
	if meteor.Strength ~= nil then
		meteor.Model:SetAttribute(Config.Zones.HPAttribute, if left > 0 then math.max(math.round(left * meteor.Strength), 1) else 0)
	end
end

-- Un météore neuf : ses PV de départ, et la force de sa zone.
local function newMeteor(current: Wave, model: Model, ground: Vector3, zone: number, hits: number, rock: Instance?): Meteor
	local strength: number? = if current.Streets ~= nil then Zones[zone].AdvisedDamage else nil
	local meteor: Meteor = { Model = model, Ground = ground, Zone = zone, Target = nil, Hits = {}, Left = hits, Rock = rock, Strength = strength }
	model:SetAttribute(Config.MaxHitsAttribute, hits)
	if strength ~= nil then
		model:SetAttribute(Config.Zones.MaxHPAttribute, math.round(hits * strength))
		model:SetAttribute(Config.Zones.ZoneAttribute, zone)
	end
	showHits(meteor)
	return meteor
end

local function land(meteor: Meteor)
	meteor.Target = WindowService.AddTarget(meteor.Model, TARGET_HP)
	if meteor.Strength ~= nil then
		meteor.Model:SetAttribute(Config.Zones.LandedAttribute, true)
	end
end

-- La prochaine rue de la liste où `find` trouve une place ; liste finie : rien.
local function nextStreet(streets: { number }, find: (zone: number) -> any): (any, number)
	while #streets > 0 do
		local zone = table.remove(streets, 1) :: number
		local spot = find(zone)
		if spot ~= nil then
			return spot, zone
		end
	end
	return nil, 0
end

-- Fin du vol sans obstacle visible : les RockPathClear derniers studs de l'arc, du plus haut vers le sol.
local function pathClear(crater: Vector3, ground: Vector3, side: number): boolean
	local points: { Vector3 } = { ground + Vector3.new(0, 3, 0) }
	for step = 1, 40 do
		local point = EventDecor.Volcano.Traj(crater, ground, 1 - step / 100, side)
		table.insert(points, point)
		if (point - ground).Magnitude >= Config.Decor.RockPathClear then
			break
		end
	end
	for index = #points, 2, -1 do
		if visibleHit(points[index], points[index - 1] - points[index]) ~= nil then
			return false
		end
	end
	return true
end

local function playerNear(ground: Vector3, radius: number): boolean
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if root ~= nil and root:IsA("BasePart") and Vector3.new(root.Position.X - ground.X, 0, root.Position.Z - ground.Z).Magnitude < radius then
			return true
		end
	end
	return false
end

-- Point de chute d'une roche dans la rue de `street`, et l'écart de son arc (du côté opposé à la chute) ; nil : pas de place.
local function rockSpot(scene: Scene, current: Wave, street: number): (Vector3?, number)
	local crater = scene.Crater :: Vector3
	local middle: any = scene.Middles[street]
	for _ = 1, SPOT_TRIES * 2 do
		local ground: any = ItemRainService.FindSpotIn({ Zone = street, Taken = current.Taken, Spacing = Config.Decor.RockSpacing, Clearance = Config.CenterClearance })
		if ground ~= nil and not playerNear(ground, Config.Decor.RockPlayerClear) then
			local away = if middle ~= nil and ground.Z > middle.Z then -1 else 1
			local side = away * random:NextNumber(Config.Decor.RockSideMin, Config.Decor.RockSideMax)
			if pathClear(crater, ground, side) then
				return ground, side
			end
		end
	end
	return nil, 0
end

local function breakMeteor(current: Wave, meteor: Meteor)
	if meteor.Rock == nil then
		removeMeteor(current, meteor)
	else -- décor : la roche reste ouverte autour des caisses, sans cible, jusqu'à la fin de la vague
		table.remove(current.Meteors, table.find(current.Meteors, meteor) :: number)
		if meteor.Target ~= nil then
			WindowService.RemoveTarget(meteor.Target)
		end
		meteor.Rock:Destroy()
		meteor.Model:SetAttribute("MeteorOpen", true)
		-- Clément 25/12 : sans son contour, sinon les éclats le gardent. Éteint, il serait rallumé (ShelfBoxController allume les plus proches).
		local outline = meteor.Model:FindFirstChild("OutlineHighlight", true)
		if outline ~= nil then
			outline:Destroy()
		end
		table.insert(current.Opened, meteor.Model)
		task.delay(Config.MeteorCrateLifetime, function() -- elle part avec ses caisses (clearWave la retire aussi)
			meteor.Model:Destroy()
		end)
	end
	for userId, hits in meteor.Hits do
		if hits >= Config.MinHits and dropCrate(current, userId, meteor.Zone, meteor.Ground, Config.MeteorCrateRadius, meteor.Ground + Vector3.new(0, 4, 0), Config.MeteorCrateLifetime, nil) then
			local player = Players:GetPlayerByUserId(userId)
			if player ~= nil then
				notify(player, Config.Messages.MeteorBroken, "Success")
			end
		end
	end
end

local function meteorWave(current: Wave, players: number)
	local count, hits = meteorCount(current, players)
	local function find(zone: number): Vector3?
		local ground: Vector3? = nil
		for _ = 1, SPOT_TRIES do
			ground = ground or ItemRainService.FindSpotIn({ Zone = zone, Taken = current.Taken, Spacing = Config.MeteorSpacing, Clearance = Config.CenterClearance })
		end
		return ground
	end
	for index = 1, count do
		local zone = current.Zone
		local ground: Vector3? = nil
		if current.Streets ~= nil then
			ground, zone = nextStreet(current.Streets, find)
		else
			ground = if index == 1 then current.Center else find(zone)
		end
		local model = if ground ~= nil then newModel(Config.MeteorAsset, Config.FallbackMeteorSize, Color3.fromRGB(74, 48, 40), true) else nil
		if ground == nil or model == nil then
			continue
		end
		table.insert(current.Taken, ground)
		local meteor = newMeteor(current, model, ground, zone, hits, nil)
		local landed = CFrame.new(ground)
		model:PivotTo(landed)
		model.Parent = Workspace
		ClientMotion.Start(model, landed + Config.FallFrom, landed, Config.FallTime, "QuadIn")
		table.insert(current.Meteors, meteor)
		task.delay(Config.FallTime, function()
			if table.find(current.Meteors, meteor) ~= nil then
				land(meteor)
			end
		end)
		task.delay(Config.FallTime + Config.MeteorLifetime, function()
			if table.find(current.Meteors, meteor) ~= nil then
				removeMeteor(current, meteor)
			end
		end)
	end
end

-- Décor (EventMeteorDrops) : mêmes météores et mêmes coups, mais ils partent du cratère et tombent dans les rues occupées
-- (Config.Zones : dans les rues tirées, comme sans décor).
local function rockWave(scene: Scene, current: Wave, players: number)
	local count, hits = meteorCount(current, players)
	local streets: { number } = {}
	for _, street in current.Stand do
		if table.find(streets, street) == nil then
			table.insert(streets, street)
		end
	end
	table.sort(streets)
	local assets = EventDecor.Assets() :: Instance
	for index = 1, count do
		local street = streets[(index - 1) % math.max(#streets, 1) + 1] or current.Zone
		local ground: any, side = nil, 0
		if current.Streets ~= nil then
			ground, street = nextStreet(current.Streets, function(zone: number): Vector3?
				local spot: Vector3?
				spot, side = rockSpot(scene, current, zone)
				return spot
			end)
		else
			ground, side = rockSpot(scene, current, street)
		end
		if ground == nil and street ~= current.Zone and current.Streets == nil then
			street = current.Zone
			ground, side = rockSpot(scene, current, street)
		end
		if ground == nil then
			continue
		end
		local model = (assets:FindFirstChild(EventDecor.Models.Meteor) :: Model):Clone()
		model.Name = "EventMeteor"
		for _, descendant in model:GetDescendants() do
			if descendant:IsA("LuaSourceContainer") then
				descendant:Destroy()
			elseif descendant:IsA("BasePart") then
				descendant.Anchored = true
				descendant.CanCollide = false
				descendant.CanTouch = false
				descendant.CanQuery = false
			end
		end
		table.insert(current.Taken, ground)
		model:PivotTo(CFrame.new(ground))
		local crater = scene.Crater :: Vector3
		local flight = math.clamp((ground - crater).Magnitude / Config.Decor.RockSpeed, Config.Decor.RockFlightMin, Config.Decor.RockFlightMax)
		local rock = Instance.new("Configuration")
		rock.Name = "Rock"
		rock:SetAttribute("To", ground)
		rock:SetAttribute("At", Workspace:GetServerTimeNow())
		rock:SetAttribute("Flight", flight)
		rock:SetAttribute("Side", side)
		rock:SetAttribute("Spin", random:NextNumber(0, 2 * math.pi))
		rock.Parent = scene.Folder
		local meteor = newMeteor(current, model, ground, street, hits, rock)
		table.insert(current.Meteors, meteor)
		task.delay(flight, function()
			if table.find(current.Meteors, meteor) ~= nil then
				rock:SetAttribute("Landed", true)
				model.Parent = Workspace
				land(meteor)
			end
		end)
		task.delay(flight + Config.MeteorLifetime, function()
			if table.find(current.Meteors, meteor) ~= nil then
				removeMeteor(current, meteor)
			end
		end)
	end
end

local function onHit(player: Player, windowId: string, kind: string, _model: Model, damage: number)
	local current = wave
	if kind ~= "Event" or current == nil or current.Present[player.UserId] == nil then
		return -- arrivé en cours de vague : ses coups ne comptent pas
	end
	for _, meteor in current.Meteors do
		if meteor.Target == windowId then
			meteor.Hits[player.UserId] = (meteor.Hits[player.UserId] or 0) + 1
			meteor.Left -= if meteor.Strength ~= nil then math.min(damage / meteor.Strength, Config.Zones.MaxStrength) else 1
			showHits(meteor)
			if meteor.Left <= ROUNDING then
				breakMeteor(current, meteor)
			end
			return
		end
	end
end

local function beginWave(active: Run, number: number)
	clearWave()
	local present: { [number]: number } = {}
	local players = 0
	for _, player in Players:GetPlayers() do
		present[player.UserId] = zoneOf(player)
		players += 1
	end
	if players == 0 then
		return
	end
	local stroll = active.Stroll
	local zone: any, center: any = nil, nil
	if stroll ~= nil then
		zone, center = stroll.Zone, stroll.Middles[stroll.Zone]
	else
		zone, center = pickPlace(active)
	end
	if zone == nil or center == nil then
		return
	end
	local current: Wave = { Number = number, Zone = zone, Center = center, Present = present, Stand = {}, Opened = {}, Rights = {}, Crates = {}, Meteors = {}, Taken = {}, Plan = {}, Streets = nil }
	wave = current
	if stroll ~= nil then
		planWave(stroll, current) -- strollStep la joue dans le même tour
		Net.Server.Notify:FireAll(Config.Zones.Messages.DiscoWave, "Info")
		print(`[EventActionsService] {active.Theme}, vague {number} sur {Config.Waves} : rues {table.concat(stroll.Route, ", ")}, {players} joueur(s)`)
		return
	elseif active.Spread then
		current.Streets = spreadStreets(current)
	end
	local scene = active.Scene
	if scene ~= nil then
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
			local street = if root ~= nil and root:IsA("BasePart") then EventDecor.NearestZone(scene.Middles, root.Position) else nil
			if street ~= nil and present[player.UserId] ~= nil then
				current.Stand[player.UserId] = street
			end
		end
	end
	if active.Theme == Config.DiscoTheme then
		if scene ~= nil then
			discoDecorWave(scene, current)
			Net.Server.Notify:FireAll(Config.Decor.Messages.DiscoWave, "Info")
		else
			discoWave(active, current)
			Net.Server.Notify:FireAll(string.format(Config.Messages.DiscoWave, zone), "Info")
		end
	elseif scene ~= nil and LiveFeatures.On(EventDecor.Switches.Drops) then
		rockWave(scene, current, players)
		if #current.Meteors > 0 then
			Net.Server.Notify:FireAll(if active.Spread then Config.Zones.Messages.MeteorWave else Config.Decor.Messages.MeteorWave, "Info")
		end
	else
		meteorWave(current, players)
		if #current.Meteors > 0 then
			Net.Server.Notify:FireAll(if active.Spread then Config.Zones.Messages.MeteorWave else string.format(Config.Messages.MeteorWave, zone), "Info")
		end
	end
	if active.Spread and #current.Meteors > 0 then
		zone = current.Meteors[1].Zone
		current.Zone = current.Meteors[1].Zone
	end
	print(`[EventActionsService] {active.Theme}, vague {number} sur {Config.Waves} : zone {zone}, {players} joueur(s), {#current.Meteors} météore(s)`)
end

-- Secondes avant la tombée de la nuit (cycle coupé : jamais ; la nuit : 0).
local function dayLeft(): number
	if Workspace:GetAttribute("NightStreetOpen") == true then
		return math.huge -- Cantin 23/12 : la rue reste ouverte la nuit
	end
	if NightCycleService.IsNight() then
		return 0
	end
	local fallsAt = Workspace:GetAttribute(NIGHT_FALLS_ATTRIBUTE)
	return if type(fallsAt) == "number" then fallsAt - Workspace:GetServerTimeNow() else math.huge
end

local function endRun()
	clearWave()
	if run ~= nil and run.Ball ~= nil then
		run.Ball:Destroy()
	end
	if run ~= nil then
		closeScene(run)
	end
	run = nil
end

-- Thème en cours qui a une action, et son début (heure du serveur) ; un relancement change le début.
local function wantedRun(): (string?, number)
	local shown = AdminAbuse.ReadTheme(Workspace, Workspace:GetServerTimeNow())
	local id = if shown then shown.Theme.Id else nil
	if (id ~= Config.DiscoTheme and id ~= Config.MeteorTheme) or not LiveFeatures.On("EventActions") then
		return nil, 0
	end
	local theme = AdminAbuseService.GetState().Theme
	return if theme ~= nil and theme.Theme == id then id else nil, if theme then theme.StartsAt else 0
end

-- La vague due à ce tour, s'il y en a une.
local function waveStep(active: Run, elapsed: number)
	local number = math.floor(elapsed / Config.WaveInterval) + 1
	if elapsed < 0 or number > Config.Waves or number <= active.Last then
		return
	end
	active.Last = number
	if elapsed - (number - 1) * Config.WaveInterval <= Config.LateStart and dayLeft() >= Config.MinDayLeft then
		beginWave(active, number)
	end
end

local function step()
	local theme, startsAt = wantedRun()
	local key = `{theme}@{startsAt}`
	if run ~= nil and (theme == nil or run.Key ~= key) then
		endRun()
	end
	if theme == nil then
		return
	end
	local active: Run = run or { Key = key, Theme = theme, StartsAt = startsAt, Last = 0, Zones = {}, Ball = nil, Scene = nil, Spread = LiveFeatures.On("EventZones"), Stroll = nil }
	run = active
	local kind = decorKind(theme) -- lu à chaque tour : interrupteur coupé ou modèles arrivés en cours d'événement
	if active.Scene ~= nil and active.Scene.Kind ~= kind then
		closeScene(active)
	end
	if active.Scene == nil and kind ~= nil then
		openScene(active, kind)
	end
	local elapsed = Workspace:GetServerTimeNow() - startsAt - Config.FirstDelay
	if active.Spread and theme == Config.DiscoTheme then
		openStroll(active)
	end
	waveStep(active, elapsed)
	strollStep(active, elapsed)
end

local function onLeave(player: Player)
	noticedAt[player] = nil
	local current = wave
	if current == nil then
		return
	end
	local userId = player.UserId
	local right = current.Rights[userId]
	if right ~= nil and not hasOpened(current, userId) then
		for index, crate in current.Crates do
			if crate.Zone == right and crate.Box ~= nil and crate.Box:GetAttribute(ShelfOpenState.ByAttribute) == nil then
				table.remove(current.Crates, index)
				StoreHeistService.RemoveEventShelf(crate.Id)
				break
			end
		end
	end
	current.Rights[userId] = nil
	current.Present[userId] = nil
	current.Stand[userId] = nil
	current.Plan[userId] = nil
	for _, meteor in current.Meteors do
		meteor.Hits[userId] = nil
	end
end

function EventActionsService.GetState(): { Wave: number, Zone: number?, Crates: number, Meteors: number, Decor: string? }
	local current = wave
	return {
		Wave = if current then current.Number else 0,
		Zone = if current then current.Zone else nil,
		Crates = if current then #current.Crates else 0,
		Meteors = if current then #current.Meteors else 0,
		Decor = if run ~= nil and run.Scene ~= nil then run.Scene.Kind else nil,
	}
end

function EventActionsService.Init()
	(StoreHeistService :: any).EventGate = eventGate
	WindowService.OnHit(onHit :: any)
	Players.PlayerRemoving:Connect(onLeave)
	NightCycleService.OnPhaseChanged(function(phase: string)
		if phase == "Night" and Workspace:GetAttribute("NightStreetOpen") ~= true then
			clearWave()
		end
	end)
end

function EventActionsService.Start()
	if started then
		return
	end
	started = true
	while true do
		local ok, err = pcall(step :: any) -- :: any : l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok then
			warn(`[EventActionsService] tour : {err}`)
		end
		task.wait(TICK)
	end
end

return EventActionsService

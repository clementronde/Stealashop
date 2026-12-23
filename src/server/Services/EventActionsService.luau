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
-- Tester en Studio : panneau admin, DISCO ou METEOR SHOWER, « THIS SERVER ».
--
-- API (serveur) : EventActionsService.GetState() -> { Wave: number, Zone: number?, Crates: number, Meteors: number }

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

type Crate = { Id: string, Zone: number, Box: Instance? }
type Meteor = { Model: Model, Ground: Vector3, Target: string?, Hits: { [number]: number }, Left: number }
type Wave = {
	Number: number,
	Zone: number,
	Center: Vector3,
	Present: { [number]: number }, -- UserId -> zone, relevés au début de la vague
	Rights: { [number]: number }, -- UserId -> zone de sa caisse, une fois la caisse posée
	Crates: { Crate },
	Meteors: { Meteor },
	Taken: { Vector3 },
}
type Run = { Key: string, Theme: string, StartsAt: number, Last: number, Zones: { number }, Ball: Model? }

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

-- Point libre près de `center` (dans la même rue), sinon sur le cercle libre autour de lui.
local function crateSpot(current: Wave, center: Vector3, radius: number, index: number): Vector3
	for _ = 1, SPOT_TRIES do
		local spot = ItemRainService.FindSpotIn({ Zone = current.Zone, Taken = current.Taken, Spacing = Config.CrateSpacing, Clearance = 3, Near = center, Radius = radius })
		if spot ~= nil then
			table.insert(current.Taken, spot)
			return spot
		end
	end
	local angle = index / Config.MaxCrates * 2 * math.pi
	return center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * Config.RingRadius
end

-- Une caisse de la zone de `userId`, partie de `from`, et le droit de l'ouvrir.
local function dropCrate(current: Wave, userId: number, center: Vector3, radius: number, from: Vector3, lifetime: number): boolean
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
	local spot = crateSpot(current, center, radius, #current.Crates + 1)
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
			dropCrate(current, userId, current.Center, Config.CrateRadius, above, Config.CrateLifetime)
		end
	end)
end

local function breakMeteor(current: Wave, meteor: Meteor)
	removeMeteor(current, meteor)
	for userId, hits in meteor.Hits do
		if hits >= Config.MinHits and dropCrate(current, userId, meteor.Ground, Config.MeteorCrateRadius, meteor.Ground + Vector3.new(0, 4, 0), Config.MeteorCrateLifetime) then
			local player = Players:GetPlayerByUserId(userId)
			if player ~= nil then
				notify(player, Config.Messages.MeteorBroken, "Success")
			end
		end
	end
end

local function meteorWave(current: Wave, players: number)
	local count = math.clamp(math.ceil(players / Config.PlayersPerMeteor), 1, Config.MaxMeteors)
	local hits = math.ceil(Config.HitsPerPlayer * players / count)
	for index = 1, count do
		local ground: Vector3? = if index == 1 then current.Center else nil
		for _ = 1, SPOT_TRIES do
			ground = ground or ItemRainService.FindSpotIn({ Zone = current.Zone, Taken = current.Taken, Spacing = Config.MeteorSpacing, Clearance = Config.CenterClearance })
		end
		local model = if ground ~= nil then newModel(Config.MeteorAsset, Config.FallbackMeteorSize, Color3.fromRGB(74, 48, 40), true) else nil
		if ground == nil or model == nil then
			continue
		end
		table.insert(current.Taken, ground)
		model:SetAttribute(Config.HitsAttribute, hits)
		model:SetAttribute(Config.MaxHitsAttribute, hits)
		local landed = CFrame.new(ground)
		model:PivotTo(landed)
		model.Parent = Workspace
		ClientMotion.Start(model, landed + Config.FallFrom, landed, Config.FallTime, "QuadIn")
		local meteor: Meteor = { Model = model, Ground = ground, Target = nil, Hits = {}, Left = hits }
		table.insert(current.Meteors, meteor)
		task.delay(Config.FallTime, function()
			if table.find(current.Meteors, meteor) ~= nil then
				meteor.Target = WindowService.AddTarget(model, TARGET_HP)
			end
		end)
		task.delay(Config.FallTime + Config.MeteorLifetime, function()
			if table.find(current.Meteors, meteor) ~= nil then
				removeMeteor(current, meteor)
			end
		end)
	end
end

local function onHit(player: Player, windowId: string, kind: string)
	local current = wave
	if kind ~= "Event" or current == nil or current.Present[player.UserId] == nil then
		return -- arrivé en cours de vague : ses coups ne comptent pas
	end
	for _, meteor in current.Meteors do
		if meteor.Target == windowId then
			meteor.Hits[player.UserId] = (meteor.Hits[player.UserId] or 0) + 1
			meteor.Left -= 1
			meteor.Model:SetAttribute(Config.HitsAttribute, meteor.Left)
			if meteor.Left <= 0 then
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
	local zone, center = pickPlace(active)
	if zone == nil or center == nil then
		return
	end
	local current: Wave = { Number = number, Zone = zone, Center = center, Present = present, Rights = {}, Crates = {}, Meteors = {}, Taken = {} }
	wave = current
	if active.Theme == Config.DiscoTheme then
		discoWave(active, current)
		Net.Server.Notify:FireAll(string.format(Config.Messages.DiscoWave, zone), "Info")
	else
		meteorWave(current, players)
		if #current.Meteors > 0 then
			Net.Server.Notify:FireAll(string.format(Config.Messages.MeteorWave, zone), "Info")
		end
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

local function step()
	local theme, startsAt = wantedRun()
	local key = `{theme}@{startsAt}`
	if run ~= nil and (theme == nil or run.Key ~= key) then
		endRun()
	end
	if theme == nil then
		return
	end
	local active: Run = run or { Key = key, Theme = theme, StartsAt = startsAt, Last = 0, Zones = {}, Ball = nil }
	run = active
	local elapsed = Workspace:GetServerTimeNow() - startsAt - Config.FirstDelay
	local number = math.floor(elapsed / Config.WaveInterval) + 1
	if elapsed < 0 or number > Config.Waves or number <= active.Last then
		return
	end
	active.Last = number
	if elapsed - (number - 1) * Config.WaveInterval <= Config.LateStart and dayLeft() >= Config.MinDayLeft then
		beginWave(active, number)
	end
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
	for _, meteor in current.Meteors do
		meteor.Hits[userId] = nil
	end
end

function EventActionsService.GetState(): { Wave: number, Zone: number?, Crates: number, Meteors: number }
	local current = wave
	return {
		Wave = if current then current.Number else 0,
		Zone = if current then current.Zone else nil,
		Crates = if current then #current.Crates else 0,
		Meteors = if current then #current.Meteors else 0,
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

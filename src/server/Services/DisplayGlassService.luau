--!strict
-- DisplayGlassService (Cantin, 21/12, réserve ; serveur) : vitre à casser avant de voler un objet exposé. Réglages et modèle
-- attendu : Config/DisplayGlass. Sous Features.DisplayGlass / DisplayGlassDev, lu au démarrage : coupé, rien n'est branché.
--
-- Hors vol, les vitres suivent les objets : les N plus gros revenus exposés du propriétaire (N, coups : niveau de la
-- compétence DisplayGlass). À l'ouverture au vol (attribut StealOpen de la parcelle, PvPService), leurs places sont figées :
--   - chaque vitre devient une cible d'événement de WindowService (remote HitWindow d'avant : outil en main, portée, débit,
--     5 coups par seconde), que seul un joueur qui a le droit de voler là peut frapper (PvPService.CanRobInside) ;
--   - un coup compte 1, quelle que soit l'arme ; au dernier, la vitre casse pour tout le monde ;
--   - objet retiré : vitre rangée ; objet remis ou échangé à cette place : la même vitre, avec ses coups restants ;
--   - cassée, elle le reste (objet rendu compris) jusqu'à la fermeture de la boutique, ou à une nouvelle casse de la porte ;
--   - amélioration achetée pendant un vol, la première comprise : elle ne compte qu'au vol suivant.
-- La prise est refusée tant que la vitre tient (accroche PvPService.StealBlocked). Rien ne touche le propriétaire : pièces
-- sans collision, sans rayon et sans contact, aucune cible hors vol. Boutique du bot, niveau 0 : aucune vitre.
-- Sans les accroches de PvPService (StealBlocked, CanRobInside), le service ne démarre pas : une vitre jamais décorative.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local DisplayGlass = require(Shared.Config.DisplayGlass)
local FallbackSignal = require(Shared.FallbackSignal)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)
local RarityHalo = require(Shared.RarityHalo)

local PlotService = require(script.Parent.PlotService)
local PvPService = require(script.Parent.PvPService)
local SkillTreeService = require(script.Parent.SkillTreeService)
local WindowService = require(script.Parent.WindowService)

local TICK = 0.25
local OPEN_ATTRIBUTE = "StealOpen" -- PvPService
local ITEMS_FOLDER = "DisplayItems" -- DisplayService, objets exposés de la parcelle
local SLOT_ATTRIBUTE = "DisplaySlot"
local INCOME_ATTRIBUTE = "Income"
local PLOT_INDEX_ATTRIBUTE = "PlotIndex"
local OWNER_ATTRIBUTE = "OwnerUserId"
-- PV de la cible : assez pour qu'aucune arme ne la casse, les coups sont comptés ici.
local TARGET_HP = 1e300

-- Pièce de la vitre posée, et celle du gabarit dont elle est la copie. Crack : rang de la fissure.
type Piece = { Part: BasePart, Source: BasePart, Intact: boolean, Crack: number? }
type Glass = {
	Slot: number,
	Hits: number, -- coups restants, 0 = cassée
	Max: number,
	Model: Model,
	Pieces: { Piece },
	Item: Model?, -- objet que la vitre entoure
	Id: string?, -- cible de WindowService, boutique ouverte seulement
}
type Ranked = { Slot: number, Income: number }
type Shop = {
	Plot: Model,
	Armed: boolean, -- ouverte au vol : places figées
	Glasses: { [number]: Glass },
	Hinted: { [Player]: boolean },
}
type Rules = {
	StealBlocked: (player: Player, plot: Model, slot: number) -> (string?, string?, string?),
	CanRobInside: (player: Player, plot: Model, quiet: boolean?) -> boolean,
}

local DisplayGlassService = {}
DisplayGlassService.Priority = 125 -- après PvPService (120)

local shops: { [Model]: Shop } = {}
local byTarget: { [string]: { Shop: Shop, Glass: Glass } } = {}
local rules: Rules? = nil
local running = false
local folder: Folder? = nil

-- Modèle --------------------------------------------------------------------------------------------------------

local function fallbackTemplate(): Model
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = DisplayGlass.RootName
	root.Size = Vector3.new(10, 10, 10)
	root.Transparency = 1
	root.Parent = model
	model.PrimaryPart = root
	local intact = Instance.new("Model")
	intact.Name = DisplayGlass.IntactName
	intact.Parent = model
	-- Boule dont le bas passe sous l'objet : le haut touche celui de Root.
	local bubble = Instance.new("Part")
	bubble.Name = "Bubble"
	bubble.Size = Vector3.new(12, 13, 12)
	bubble.CFrame = CFrame.new(0, -1.5, 0)
	bubble.Material = Enum.Material.SmoothPlastic
	bubble.Reflectance = 0.1
	bubble.Color = DisplayGlass.FallbackColor
	bubble.Transparency = DisplayGlass.FallbackTransparency
	bubble.CastShadow = false
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = bubble
	bubble.Parent = intact
	return model
end

-- Gabarit des vitres posées par le serveur : celui de Clément sans ses éclats (le client les prend dans l'original), ou la
-- bulle du code. Préparé une fois.
local prepared: Model? = nil
local function template(): Model
	local ready = prepared
	if ready then
		return ready
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local found = if assets then assets:FindFirstChild(DisplayGlass.AssetName, true) else nil
	local root = if found then found:FindFirstChild(DisplayGlass.RootName) else nil
	local made: Model
	if found and found:IsA("Model") and root and root:IsA("BasePart") and found:FindFirstChild(DisplayGlass.IntactName) then
		made = (found :: Model):Clone()
		local shards = made:FindFirstChild(DisplayGlass.ShardsName)
		if shards then
			shards:Destroy()
		end
	else
		FallbackSignal.Report(
			"DisplayGlass",
			"modèle absent, ou sans Root ni Intact : bulle du code",
			`ReplicatedStorage.Assets.{DisplayGlass.AssetName}`
		)
		made = fallbackTemplate()
	end
	prepared = made
	return made
end

local function partsOf(model: Instance): { BasePart }
	local parts: { BasePart } = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			table.insert(parts, item :: BasePart)
		end
	end
	return parts
end

-- Demi-tailles, dans un repère, d'une boîte tournée de `rotation` (repère -> boîte).
local function halfIn(rotation: CFrame, size: Vector3): Vector3
	local x, y, z = rotation.XVector * size.X, rotation.YVector * size.Y, rotation.ZVector * size.Z
	return Vector3.new(math.abs(x.X) + math.abs(y.X) + math.abs(z.X), math.abs(x.Y) + math.abs(y.Y) + math.abs(z.Y), math.abs(x.Z) + math.abs(y.Z) + math.abs(z.Z))
		/ 2
end

-- Boîte de la vitre autour de `item`, droite, dans le sens de son présentoir ; nil sans pièce. Le volume invisible du halo de
-- rareté, plus grand que l'objet, ne compte pas.
local function boxAround(item: Model): (CFrame?, Vector3?)
	local frame = item:GetPivot()
	local low = Vector3.new(math.huge, math.huge, math.huge)
	local high = -low
	local found = false
	for _, part in partsOf(item) do
		if part.Name == RarityHalo.DisplayPart then
			continue
		end
		local relative = frame:ToObjectSpace(part.CFrame)
		local half = halfIn(relative.Rotation, part.Size)
		local a, b = relative.Position - half, relative.Position + half
		low = Vector3.new(math.min(low.X, a.X), math.min(low.Y, a.Y), math.min(low.Z, a.Z))
		high = Vector3.new(math.max(high.X, b.X), math.max(high.Y, b.Y), math.max(high.Z, b.Z))
		found = true
	end
	if not found then
		return nil, nil
	end
	local size, min = high - low, DisplayGlass.MinSize
	local target = Vector3.new(
		math.max(size.X * DisplayGlass.Fill + 2 * DisplayGlass.Margin, min),
		math.max(size.Y + DisplayGlass.Headroom + DisplayGlass.Margin, min),
		math.max(size.Z * DisplayGlass.Fill + 2 * DisplayGlass.Margin, min)
	)
	local center = Vector3.new((low.X + high.X) / 2, low.Y + target.Y / 2, (low.Z + high.Z) / 2)
	return frame * CFrame.new(center), target
end

-- Étire les pièces du gabarit, de la boîte de son Root à la boîte (cf, size).
local function fit(pieces: { Piece }, cf: CFrame, size: Vector3)
	local root = template():FindFirstChild(DisplayGlass.RootName) :: BasePart
	local ratio = size / root.Size
	for _, piece in pieces do
		local relative = root.CFrame:ToObjectSpace(piece.Source.CFrame)
		local rotation = relative.Rotation
		piece.Part.Size = piece.Source.Size
			* Vector3.new((rotation.XVector * ratio).Magnitude, (rotation.YVector * ratio).Magnitude, (rotation.ZVector * ratio).Magnitude)
		piece.Part.CFrame = cf * CFrame.new(relative.Position * ratio) * rotation
	end
end

-- Montre l'état de `glass` à tous : fissures selon les coups reçus, verre et fissures cachés une fois cassé.
local function show(glass: Glass)
	glass.Model:SetAttribute(DisplayGlass.HitsAttribute, glass.Hits)
	glass.Model:SetAttribute(DisplayGlass.BrokenAttribute, glass.Hits <= 0)
	local cracks = 0
	for _, piece in glass.Pieces do
		cracks = math.max(cracks, piece.Crack or 0)
	end
	local shown = math.ceil(cracks * (glass.Max - glass.Hits) / math.max(glass.Max - 1, 1)) -- toutes au dernier coup restant
	for _, piece in glass.Pieces do
		if piece.Intact or piece.Crack then
			local visible = glass.Hits > 0 and (piece.Crack == nil or piece.Crack <= shown)
			piece.Part.Transparency = if visible then piece.Source.Transparency else 1
		end
	end
end

local function glassFolder(): Folder
	local current = folder
	if current and current.Parent == Workspace then
		return current
	end
	local made = Instance.new("Folder")
	made.Name = DisplayGlass.FolderName
	made.Parent = Workspace
	folder = made
	return made
end

local function build(plot: Model, slot: number, hits: number): Glass
	local source = template()
	local model = source:Clone()
	model.Name = `PlotGlass_{plot:GetAttribute(PLOT_INDEX_ATTRIBUTE) or 0}_{slot}`
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local intact, cracks = model:FindFirstChild(DisplayGlass.IntactName), model:FindFirstChild(DisplayGlass.CracksName)
	local sources = partsOf(source) -- même ordre que la copie
	local pieces: { Piece } = {}
	for index, part in partsOf(model) do
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		local digits = if cracks and part:IsDescendantOf(cracks) then string.match(part.Name, "(%d+)$") else nil
		table.insert(pieces, {
			Part = part,
			Source = sources[index],
			Intact = intact ~= nil and part:IsDescendantOf(intact),
			Crack = if digits then tonumber(digits) else nil,
		})
	end
	local owner = PlotService.GetOwner(plot)
	model:SetAttribute(OWNER_ATTRIBUTE, if owner then owner.UserId else 0)
	model:SetAttribute(SLOT_ATTRIBUTE, slot)
	model:SetAttribute(DisplayGlass.MaxHitsAttribute, hits)
	local glass: Glass = { Slot = slot, Hits = hits, Max = hits, Model = model, Pieces = pieces, Item = nil, Id = nil }
	show(glass)
	return glass
end

-- Vitres d'une boutique ------------------------------------------------------------------------------------------

-- Retire la cible de frappe de `glass`.
local function disarm(glass: Glass)
	local id = glass.Id
	if id then
		glass.Id = nil
		byTarget[id] = nil
		WindowService.RemoveTarget(id)
	end
end

local function mark(item: Model?, under: boolean)
	if item and item.Parent ~= nil then
		item:SetAttribute(DisplayGlass.ItemAttribute, if under then true else nil)
	end
end

local function drop(shop: Shop, glass: Glass)
	disarm(glass)
	mark(glass.Item, false)
	glass.Model:Destroy()
	shop.Glasses[glass.Slot] = nil
end

local function clear(shop: Shop)
	for _, glass in table.clone(shop.Glasses) do
		drop(shop, glass)
	end
	shop.Armed = false
	table.clear(shop.Hinted)
end

-- Objets exposés de la parcelle, par présentoir (vide : boutique cachée ou rien d'exposé).
local function itemsOf(plot: Model): { [number]: Model }
	local items: { [number]: Model } = {}
	local container = plot:FindFirstChild(ITEMS_FOLDER)
	if container then
		for _, child in container:GetChildren() do
			local slot = child:GetAttribute(SLOT_ATTRIBUTE)
			if child:IsA("Model") and type(slot) == "number" then
				items[slot] = child :: Model
			end
		end
	end
	return items
end

-- Présentoirs protégés : les `count` plus gros revenus (à égalité, le plus petit numéro).
local function bestSlots(items: { [number]: Model }, count: number): { [number]: boolean }
	local order: { Ranked } = {}
	for slot, item in items do
		local income = item:GetAttribute(INCOME_ATTRIBUTE)
		table.insert(order, { Slot = slot, Income = if type(income) == "number" and income == income then income else 0 })
	end
	table.sort(order, function(a: Ranked, b: Ranked): boolean
		if a.Income ~= b.Income then
			return a.Income > b.Income
		end
		return a.Slot < b.Slot
	end)
	local kept: { [number]: boolean } = {}
	for index = 1, math.min(count, #order) do
		kept[order[index].Slot] = true
	end
	return kept
end

-- Met `glass` autour de l'objet montré à sa place, ou la range s'il n'y en a pas ; cible posée si la boutique est ouverte.
local function place(shop: Shop, glass: Glass, item: Model?)
	if glass.Item ~= item then
		mark(glass.Item, false)
		glass.Item = item
		local cf, size
		if item then
			cf, size = boxAround(item)
		end
		if cf and size then
			fit(glass.Pieces, cf, size)
			glass.Model.Parent = glassFolder()
		else
			disarm(glass)
			glass.Model.Parent = nil
		end
	end
	local standing = shop.Armed and glass.Hits > 0 and glass.Model.Parent ~= nil
	if standing and glass.Id == nil then
		local root = glass.Model:FindFirstChild(DisplayGlass.RootName) :: BasePart
		local id = WindowService.AddTarget(glass.Model, TARGET_HP, function(): (CFrame, Vector3)
			return root.CFrame, root.Size
		end)
		if id then
			glass.Id = id
			byTarget[id] = { Shop = shop, Glass = glass }
		end
	end
	mark(item, glass.Id ~= nil)
end

-- Remet les vitres de `plot` d'accord avec ses objets, son propriétaire et son ouverture au vol. `newRobbery` : la porte vient
-- de casser. Sans lui, une boutique déjà ouverte et sans vitre (niveau 0) n'en reçoit pas avant sa fermeture.
local function sync(plot: Model, newRobbery: boolean?): Shop?
	local shop = shops[plot]
	local owner = PlotService.GetOwner(plot)
	local level = if owner then DisplayGlass.Levels[SkillTreeService.GetLevel(owner, DisplayGlass.SkillId)] else nil
	if level == nil or not LiveFeatures.On("DisplayGlass") then
		if shop then
			clear(shop)
			shops[plot] = nil
		end
		return nil
	end
	local open = plot:GetAttribute(OPEN_ATTRIBUTE) == true
	if shop == nil and open and not newRobbery then
		return nil
	end
	local current: Shop = shop or { Plot = plot, Armed = false, Glasses = {}, Hinted = {} }
	shops[plot] = current
	if current.Armed and not open then
		clear(current) -- vol fini : vitres neuves
	end
	local items = itemsOf(plot)
	if not current.Armed then
		local wanted = bestSlots(items, level.Items)
		for slot, glass in table.clone(current.Glasses) do
			if not wanted[slot] or glass.Max ~= level.Hits then
				drop(current, glass)
			end
		end
		for slot in wanted do
			if current.Glasses[slot] == nil then
				current.Glasses[slot] = build(plot, slot, level.Hits)
			end
		end
		current.Armed = open
	end
	for slot, glass in current.Glasses do
		place(current, glass, items[slot])
	end
	return current
end

-- Coups ------------------------------------------------------------------------------------------------------------

local function onHit(_player: Player, windowId: string, _kind: string, _model: Model, _damage: number)
	local entry = byTarget[windowId]
	if entry == nil then
		return
	end
	local glass = entry.Glass
	glass.Hits = math.max(glass.Hits - 1, 0)
	if glass.Hits <= 0 then
		disarm(glass)
		mark(glass.Item, false)
	end
	show(glass)
end

-- Seul un joueur qui a le droit de voler dans cette boutique frappe ses vitres.
local function hitGate(player: Player, windowId: string, _kind: string, _model: Model): boolean
	local entry = byTarget[windowId]
	local api = rules
	return entry == nil or api == nil or api.CanRobInside(player, entry.Shop.Plot)
end

-- La vitre du présentoir `slot` tient encore : raison du refus de la prise. Sans cible à frapper, elle n'arrête personne.
local function blocked(plot: Model, slot: number): (string?, string?, string?)
	local shop = sync(plot)
	local glass = if shop and shop.Armed then shop.Glasses[slot] else nil
	if glass and glass.Id ~= nil then
		return `sous sa vitre ({glass.Hits} coup(s) restant(s))`, "DisplayGlass", DisplayGlass.BlockedText
	end
	return nil, nil, nil
end

-- Une fois par vol : le voleur près d'une vitre intacte sait qu'il faut la frapper.
local function hint(shop: Shop, api: Rules)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if shop.Hinted[player] or root == nil or not root:IsA("BasePart") then
			continue
		end
		for _, glass in shop.Glasses do
			local box = if glass.Id then glass.Model:FindFirstChild(DisplayGlass.RootName) else nil
			if box and box:IsA("BasePart") then
				local reach = DisplayGlass.HintDistance + math.max(box.Size.X, box.Size.Z) / 2
				if ((root :: BasePart).Position - box.Position).Magnitude <= reach and api.CanRobInside(player, shop.Plot, true) then
					shop.Hinted[player] = true
					Net.Server.Notify:Fire(player, DisplayGlass.HintText, "Info")
					break
				end
			end
		end
	end
end

-- API --------------------------------------------------------------------------------------------------------------

-- Coups restants de la vitre du présentoir `slot` (0 : cassée), nil sans vitre.
function DisplayGlassService.GetHits(plot: Model, slot: number): number?
	local shop = shops[plot]
	local glass = if shop then shop.Glasses[slot] else nil
	return if glass then glass.Hits else nil
end

function DisplayGlassService.Init()
	if not LiveFeatures.On("DisplayGlass") then
		return
	end
	local pvp: any = PvPService
	if type(pvp.StealBlocked) ~= "function" or type(pvp.CanRobInside) ~= "function" then
		warn("[DisplayGlassService] PvPService sans StealBlocked ni CanRobInside : aucune vitre posée")
		return
	end
	local hooks: Rules = PvPService :: any
	local previous = hooks.StealBlocked
	hooks.StealBlocked = function(player: Player, plot: Model, slot: number): (string?, string?, string?)
		local reason, key, message = previous(player, plot, slot)
		if reason then
			return reason, key, message
		end
		-- Une erreur ici ne doit jamais empêcher tous les vols : la prise passe, l'erreur est dite.
		local ok, why, whyKey, text = pcall(blocked, plot, slot)
		if not ok then
			warn(`[DisplayGlassService] {plot.Name}, présentoir {slot} : {why}`)
			return nil, nil, nil
		end
		return why, whyKey, text
	end
	rules = hooks
	WindowService.AddHitGate(hitGate)
	WindowService.OnHit(onHit)
	-- Nouveau vol, même si la boutique ne s'était pas refermée (porte refaite avec un voleur dedans) : vitres neuves.
	WindowService.OnBroken(function(info: WindowService.BreakInfo)
		if info.Kind == "Plot" then
			local shop = shops[info.Model]
			if shop then
				clear(shop)
			end
			sync(info.Model, true)
		end
	end)
	running = true
end

function DisplayGlassService.Start()
	while running do
		for _, plot in PlotService.GetPlots() do
			xpcall(function()
				local shop = sync(plot)
				local api = rules
				if shop and shop.Armed and api then
					hint(shop, api)
				end
			end, function(err: any)
				warn(`[DisplayGlassService] {plot.Name} : {err}`)
			end)
		end
		task.wait(TICK)
	end
end

return DisplayGlassService

--!strict
-- EventTopController (client ; L-1030, Clément et Cantin 23/12 ; Features.EventTop / EventTopDev) : événements, boosts, camion et
-- coffre dans UI_EventTop de Clément, une rangée en haut au centre, à la place des pastilles (EventPillsController) et de leur ruban.
-- Règles : docs/claude/notes/2026-12-23_poses_soir/evenements_en_haut.md ; valeurs : Config/EventTop. Affichage seul : tout est lu
-- dans des attributs que le jeu applique déjà (EventTop/Model) ; aucun remote envoyé, rien dans le profil.
--
--   - Allumé et écran complet : l'attribut EventTopOn du joueur local coupe EventPillsController. Coupé, écran absent ou incomplet :
--     rien n'est touché, l'affichage d'avant. Jamais les deux à la fois.
--   - Un lancement (admin, planning) : BatchTime s d'attente pour réunir les boosts partis ensemble, UNE annonce de AnnounceTime s par
--     la file du haut (UI/TopSlot), puis les cartes. Déjà en cours à l'arrivée du joueur, relancé (autre fin, autre facteur) : aucune
--     annonce. Un boost acheté : sa carte seulement (Cantin 17/12, PurchaseRibbonOff).
--   - Pendant un vol (le sien, ou dans sa boutique), une poursuite ou une ouverture : ni annonce, ni dernières secondes, ni bilan ;
--     une annonce commencée sort. La rangée reste ; UI_Chase (RUN!) la cache comme avant les pastilles : même place.
--   - L-1045 (Clément 24/12, Features.TopBannerOrder, UI/TopSpace) : l'écran se cache tant que RUN!, l'annonce d'un admin ou l'entrée
--     de zone est à l'écran, à la même place, puis revient ; sous RUN!, l'alerte de vol descend (EventTop/Under). Coupé : comme avant.
--   - L-1050 point 14 (Clément 25/12, Features.EventDisplay) : pendant l'entrée de zone, l'écran ne se cache plus, il se met dessous,
--     8 px plus bas, puis remonte : jamais l'un sur l'autre, le temps et l'effet restent lisibles. RUN! et l'annonce d'un admin : cachés.
--   - Fenêtre ouverte : UI/HudMask cache l'écran, le temps continue.
--   - Bilan d'un thème : argent gagné (hausses de l'attribut Cash) et objets sortis avec sa mutation (remote RevealStarted, déjà
--     envoyé à tous), depuis son début ou l'arrivée du joueur. Remplacé par un autre thème : pas de bilan.
--   - Coût : rien par image ; une reprise à chaque changement d'attribut, puis une par seconde tant qu'il y a quelque chose à montrer.
--
-- L-1053 (Clément 25/12, Features.TopAnnounceV4), avec son écran neuf seulement (View.IsV4, lu à l'arrivée de l'écran) : plus de rangée,
-- de liste, de dernières secondes ni de bilan : le haut est vide hors des annonces.
--   - Une annonce de 6 s (EventTop/Announce), puis l'événement est une pastille en bas à droite, avec son temps
--     (EventPillsController.Follow) : une seule par événement, jamais avant la fin de son annonce ; déjà en cours à l'arrivée du joueur,
--     ou annonce empêchée (vol, poursuite) : la pastille tout de suite.
--   - Camion, fourgon et coffre s'annoncent aussi : après la scène du camion (Truck/Scene) ; à l'annonce du coffre (attribut VaultZone),
--     ou après sa chute si elle est jouée (Features.VaultCutscene).
--   - L'annonce et l'entrée de zone se remplacent (UI/TopSlot) : la dernière gagne. Attribut EventTopV4 du joueur local : le fourgon
--     n'est plus dans UI_EventBanner (EventBannerController).
--
-- L-1057 (Clément 25/12, Features.MomentSounds) : le son « un événement commence » part avec l'annonce (EventTop/StartSound) ; pas pour un
-- camion, un fourgon ni le coffre, qui ont déjà les leurs, ni pour le bilan.
--
-- Features.TutoGiftShown (Clément 26/12, docs/claude/notes/2026-12-26_hoverboard_fin_tuto.md), écran neuf avec Looks.Gift_<ItemId> : le
-- cadeau de la fin du tuto (EventTop/Gift) a une case à lui, à gauche des événements, tant qu'il est bloqué ; elle vient quand
-- UI_TutoReward se ferme, son image y vole. Au déblocage la case part, et une annonce le dit, au calme (ni vol, ni poursuite, ni objet
-- porté, ni fenêtre), si l'objet n'est toujours ni exposé, ni vendu. Interrompue par une poursuite, elle ne revient pas.
--
-- API (client) : EventTopController.FlyGift(icon)   UI/TutoReward vient de se fermer : `icon` vole jusqu'à la case du cadeau
-- API (client ; banc) : EventTopController.GetState() -> { On, Panel, Cards, Entries }

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local AdminAbuse = require(Config:WaitForChild("AdminAbuse")) :: any
local FortuneTower = require(Config:WaitForChild("FortuneTower")) :: any
local LiveEvents = require(Config:WaitForChild("LiveEvents")) :: any
local Mutations = require(Config:WaitForChild("Mutations")) :: any
local Settings = require(Config:WaitForChild("EventTop")) :: any
local FallbackSignal = require(Shared:WaitForChild("FallbackSignal")) :: any
local Format = require(Shared:WaitForChild("Format")) :: any
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) :: any
local Folder = script.Parent:WaitForChild("EventTop")
local Model = require(Folder:WaitForChild("Model"))
local Under = require(Folder:WaitForChild("Under"))
local View = require(Folder:WaitForChild("View")) :: any
-- L-1057 : absent (bancs à liste de modules fixe), aucun son.
local StartSound: any = (function(): any
	local module = Folder:FindFirstChild("StartSound")
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else { Play = function() end }
end)()
local Gift: any = (function(): any -- absent (mêmes bancs), ou coupé : pas de cadeau
	local module = Folder:FindFirstChild("Gift")
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" and result.On then result else nil
end)()
local UI = script.Parent:WaitForChild("UI")
local HudDevice = require(UI:WaitForChild("HudDevice")) :: any
local HudMask = require(UI:WaitForChild("HudMask")) :: any
local Motion = require(UI:WaitForChild("Motion")) :: any
local TopSlot = require(UI:WaitForChild("TopSlot")) :: any
local TopSpace = require(UI:WaitForChild("TopSpace"))

type Launch = Model.Launch
type Ledger = { Theme: string, Title: string, EndsAt: number, Cash: number, Items: number }

local ON = "EventTopOn"
local ON_V4 = "EventTopV4"

local EventTopController = {}

local localPlayer = Players.LocalPlayer
local view: any = nil
local slots: { Model.Slot } = {}
local entries: { Model.Entry } = {}
local signature = ""
local known: { [string]: boolean } = {} -- lancements déjà vus
local batch: { Launch }? = nil -- lancements reçus, pas encore annoncés
local batchStart, batchEnd = 0, 0 -- os.clock()
local announcing = false -- une de nos annonces est à l'écran : la rangée attend
local readyAt: number? = nil -- os.clock() : à partir de là, un lancement neuf s'annonce
local ledger: Ledger? = nil
local lastCash: number? = nil
local dirty = false
local loop: thread? = nil
local listToken = 0
local reported = false
local onScreen = false -- quelque chose à montrer, même si un bandeau plus fort (L-1045) cache l'écran
local waiting: { [string]: string } = {} -- L-1053 : pastilles pas encore à leur place : "Wait" (annonce en cours), "Fly" (son emblème vole)
local waitingFrom: { [string]: number } = {} -- os.clock()

local function now(): number
	return Workspace:GetServerTimeNow()
end

-- Réponse vraie de `api.method()` d'un contrôleur voisin ; absent ou en erreur : non.
local function asks(name: string, method: string): boolean
	local module = script.Parent:FindFirstChild(name)
	local ok, answer = pcall(function(): any
		return (require(module :: any) :: any)[method]()
	end)
	return ok and answer == true
end

-- Vol, poursuite ou ouverture en cours : ni annonce ni bilan.
local function stealing(): boolean
	return localPlayer:GetAttribute("Carrying") ~= nil
		or localPlayer:GetAttribute("StealthStore") ~= nil
		or localPlayer:GetAttribute("RevealProtected") == true
		or asks("HudController", "IsHeistTimerShown")
		or asks("HeistController", "InHeist")
		or asks("ChaseController", "IsChased")
		or asks("TheftAlertController", "IsShown")
end

local function isV4(gui: Instance): boolean
	return LiveFeatures.On("TopAnnounceV4") and View.IsV4(gui)
end

-- Écran de Clément de ce joueur, complet ; sinon la raison.
local function screenOf(parent: Instance?): (any, string?)
	local gui = if parent then parent:FindFirstChild(Settings.Screen) else nil
	if gui == nil or not gui:IsA("ScreenGui") then
		return nil, "écran absent"
	end
	local missing = View.Missing(gui, isV4(gui))
	return if missing == nil then gui else nil, if missing then `écran incomplet : {missing}` else nil
end

local function pillsController(): any
	local module = script.Parent:FindFirstChild("EventPillsController")
	local ok, api = pcall(function(): any
		return require(module :: any) :: any
	end)
	return if ok and type(api) == "table" then api else nil
end

local pillSource: any -- plus bas

-- L-1053 : les événements passent en bas à droite (`on` : écran neuf), ou plus.
local cornerOn = false
local function setCorner(on: boolean)
	if cornerOn == on then
		return -- écran d'avant : rien n'est touché
	end
	cornerOn = on
	localPlayer:SetAttribute(ON_V4, if on then true else nil)
	HudDevice.EventCorner(on)
	local pills = pillsController()
	if pills then
		pills.Follow(if on then pillSource else nil)
	end
end

-- Image de l'ancienne pastille d'un événement live.
local function iconOf(id: string): string?
	local module = script.Parent:FindFirstChild("EventPillsController")
	local ok, image = pcall(function(): any
		return (require(module :: any) :: any).ImageOf("Live_" .. id)
	end)
	return if ok and type(image) == "string" then image else nil
end

local function placeUnder()
	-- L-1045 : sous RUN! aussi (l'alerte de vol, jamais cachée).
	local top = TopSpace.Banner()
	local run = if top == "Run" then TopSpace.RunBottom() else nil
	if run == nil and view and view.v4 then
		Under.Glide(view:Bottom(top ~= nil)) -- L-1053
		return
	end
	Under.Set(run or (if view then view:Bottom(top ~= nil) else nil))
end

local underZone: number? = nil -- L-1050 : px de l'écran entier sous l'entrée de zone à l'écran ; nil : la place de Clément

-- L'écran allumé ou éteint, sauf derrière un bandeau plus fort (L-1045) ; sous l'entrée de zone, il reste (L-1050).
local function show(on: boolean)
	onScreen = on
	if view.v4 and TopSpace.Banner() == "Zone" then
		HudMask.Write(view.gui, on) -- L-1053 : l'une monte pendant que l'autre descend
		return
	end
	HudMask.Write(view.gui, on and (TopSpace.Banner() == nil or underZone ~= nil))
end

-- Places de la rangée et des annonces. L-980 (Features.PadFixes2412) : à la télé, sous la marge du haut quelle que soit la taille
-- de l'écran (TopTv, l'attribut de Clément, vaut 54 px : la marge à 1080 px de haut).
local function layout(target: any)
	local kind = HudDevice.Kind()
	target:Layout(kind, if kind == "Console" and LiveFeatures.On("PadFixes2412") then HudDevice.TvMargin().Y else nil, underZone)
end

local function sharing(): boolean
	return TopSpace.Banner() == "Zone" and LiveFeatures.On("EventDisplay") and not (view and view.v4)
end

-- L'écran passe sous l'entrée de zone, ou reprend sa place.
local function shareTop()
	local bottom = if sharing() then TopSpace.ZoneBottom() else nil
	if bottom ~= underZone then
		underZone = bottom
		if view then
			layout(view)
		end
	end
end

local over: string? = nil
local function onTopChange()
	local name = TopSpace.Banner()
	if name == over then
		return
	end
	over = name
	shareTop()
	if view then
		show(onScreen)
	end
	-- RUN! part de l'échelle 0 : sa taille se lit une image plus tard.
	while TopSpace.Banner() == "Run" and TopSpace.RunBottom() == nil do
		task.wait()
	end
	local tries = 0
	while sharing() and underZone == nil and tries < 30 do -- L-1050 : pareil ; écran d'avant (sans Icon_Zone<n>) : la rangée reste cachée
		tries += 1
		task.wait()
		shareTop()
		if view and underZone ~= nil then
			show(onScreen)
		end
	end
	placeUnder()
end

local function stop()
	localPlayer:SetAttribute(ON, nil)
	setCorner(false)
	waiting = {}
	if view then
		local gui = view.gui
		view = nil
		if gui.Parent then
			HudMask.Write(gui, false)
		end
		placeUnder()
	end
	slots, entries, signature, batch, ledger = {}, {}, "", nil, nil
	known, readyAt = {}, nil
end

-- Branche l'écran du joueur ; vrai s'il est là, complet, et l'interrupteur allumé.
local function ready(): boolean
	if not LiveFeatures.On("EventTop") then
		if view or localPlayer:GetAttribute(ON) ~= nil then
			stop()
		end
		return false
	end
	if view and view.gui.Parent ~= nil then
		return true
	end
	local gui, reason = screenOf(localPlayer:FindFirstChildOfClass("PlayerGui"))
	if gui == nil then
		-- L'écran arrive avec le personnage : celui de StarterGui suffit pour ne pas montrer les anciennes pastilles entre-temps.
		local source, why = screenOf(StarterGui)
		if source == nil then
			stop()
			if not reported then
				reported = true
				FallbackSignal.Report("EventTop", why or reason or "écran absent", `StarterGui.{Settings.Screen}`)
			end
		else
			view = nil
			localPlayer:SetAttribute(ON, true)
			setCorner(isV4(source))
		end
		return false
	end
	readyAt = readyAt or os.clock() + Settings.JoinGrace
	local built = View.new(gui, iconOf, isV4(gui))
	view, signature = built, ""
	layout(built)
	localPlayer:SetAttribute(ON, true)
	setCorner(built.v4)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if view == built then
			layout(built)
			signature = ""
			EventTopController.Refresh()
		end
	end)
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if view == built then
			placeUnder() -- caché ou rendu par HudMask
		end
	end)
	Motion.Activated(gui.RowHit):Connect(function()
		if view == built and not built.v4 then
			listToken += 1
			local mine = listToken
			built:List(if built.listOpen then nil else entries, now())
			task.delay(Settings.ListTime, function()
				if view == built and listToken == mine then
					built:List(nil, now())
				end
			end)
		end
	end)
	return true
end

---------------------------------------------------------------- annonces

-- L-1053 : ces lancements n'attendent plus d'annonce : leur pastille se montre.
local function release(keys: { string })
	for _, key in keys do
		waiting[key] = nil
	end
	local pills = pillsController()
	if pills then
		pills.Refresh()
	end
end

-- L-1053 : l'annonce de l'écran neuf. spec.Keys : lancements qu'elle annonce ; spec.Fly : celui dont l'emblème file en bas.
local function announceV4(current: any, panel: string, spec: any)
	local pills = pillsController()
	current.lifted = false
	announcing = true
	show(true)
	StartSound.Play(spec.Sound)
	local ok, err = pcall(function()
		-- Chargé ici : l'écran d'avant n'en a pas besoin.
		local Announce = require(Folder:WaitForChild("Announce") :: any) :: any
		TopSlot.Yield(function()
			current.leave()
		end)
		Announce.Play(current, panel, spec, {
			Leaving = function(): boolean
				local frame = current.gui[panel]
				return frame.AbsoluteSize.X <= 0 or TopSpace.Leaving(frame) -- 0 : pas encore dessinée, sa place ne se lit pas
			end,
			Alive = function(): boolean
				placeUnder()
				return current == view and not stealing()
			end,
			Leaves = function()
				current.lifted = true
				placeUnder()
			end,
			Target = function(): GuiObject?
				if spec.Fly == nil or pills == nil or TopSpace.Banner() ~= nil then
					return nil
				end
				waiting[spec.Fly] = "Fly"
				pills.Refresh() -- sa case se fait, vide : l'emblème sait où aller
				return pills.Cell(spec.Fly)
			end,
			Landed = function()
				local flew = spec.Fly ~= nil and waiting[spec.Fly] == "Fly"
				release(spec.Keys)
				if flew and pills then
					pills.Land(spec.Fly)
				end
				EventTopController.Refresh()
			end,
		})
	end)
	announcing = false
	if not ok then
		warn(`[EventTopController] annonce {panel} : {err}`)
		release(spec.Keys)
	end
	EventTopController.Refresh()
end

-- Passe par la file du haut (UI/TopSlot) si elle est allumée ; `still` faux au moment de passer : rien.
local function enqueue(panel: string, spec: any, still: () -> boolean)
	local function run()
		local current = view
		if current == nil or not still() or stealing() then
			if current and current.v4 then
				release(spec.Keys)
			end
			return
		end
		if current.v4 then
			announceV4(current, panel, spec)
			return
		end
		current:List(nil, now())
		current:Last("", nil)
		announcing = true
		show(true)
		StartSound.Play(spec.Sound)
		local ok, err = pcall(function()
			current:Announce(panel, spec, function(): boolean
				placeUnder()
				return view == current and not stealing()
			end)
		end)
		announcing = false
		if not ok then
			warn(`[EventTopController] annonce {panel} : {err}`)
		end
		EventTopController.Refresh()
	end
	if TopSlot.On() then
		TopSlot.Enqueue("EventTop", run, nil, view ~= nil and view.v4)
	else
		task.spawn(run)
	end
end

local function durationText(endsAt: number): string
	local seconds = math.max(endsAt - now(), 0)
	-- « 6 min », « 45 s », « 1 h 30 » (Clément 25/12, L-1053 : en minuscules), à une seconde près.
	if seconds < 59.5 then
		return string.format("%d s", math.max(1, math.round(seconds)))
	end
	local minutes = math.round((seconds + 1) / 60)
	if minutes < 60 then
		return `{minutes} min`
	end
	local hours, rest = minutes // 60, minutes % 60
	return if rest == 0 then `{hours} h` else `{hours} h {rest}`
end

local function launches(): { Launch }
	local list = Model.Launches(Workspace, now())
	if view and view.v4 then
		for _, target in Model.Targets(Workspace, now()) do
			table.insert(list, target)
		end
	end
	return list
end

local function running(key: string): boolean
	for _, launch in launches() do
		if launch.Key == key and launch.Kind ~= "Given" then
			return true
		end
	end
	return false
end

-- Une seule annonce pour tous ces lancements : le thème, sinon l'événement, sinon les boosts.
local function announce(list: { Launch })
	local main: Launch? = nil
	local keys: { string } = {}
	for _, launch in list do
		table.insert(keys, launch.Key)
	end
	for _, kind in { "Target", "Theme", "Event" } do
		for _, launch in list do
			if main == nil and launch.Kind == kind then
				main = launch
			end
		end
	end
	if main then
		local launch = main
		local spec: any = { Time = durationText(launch.EndsAt), Lines = {}, Keys = keys, Fly = launch.Key }
		spec.Sound = if launch.Kind == "Target" then nil else { Born = batchStart, Played = false }
		if launch.Kind == "Target" then
			spec.Look, spec.Zone = launch.Id, launch.Zone
		elseif launch.Kind == "Theme" then
			spec.Look = "Theme_" .. launch.Id
			for _, entry in Model.Collect(Workspace, localPlayer, now()) do
				if entry.Theme == launch.Id then
					spec.Mutation = entry.Mutation
					local parts: { Model.Part } = entry.Parts or {}
					for _, part in parts do
						table.insert(spec.Lines, { Look = part.Look, Factor = part.Text, Time = "" })
					end
				end
			end
		else
			spec.Look, spec.Event = "Event_" .. launch.Id, launch.Id
		end
		spec.Title = view:TitleOf(spec.Look, spec.Event)
		enqueue("StartEvent", spec, function(): boolean
			return running(launch.Key)
		end)
		return
	end
	local lines: { any } = {}
	local seen: { [string]: boolean } = {}
	local last = -math.huge
	for _, launch in list do
		for _, effect in launch.Effects do
			if not seen[effect.Effect] and #lines < 5 then
				seen[effect.Effect] = true
				last = math.max(last, launch.EndsAt)
				table.insert(lines, { Look = "Boost_" .. effect.Effect, Factor = Model.FactorText(effect.Factor), Time = durationText(launch.EndsAt) })
			end
		end
	end
	local spec: any = { Lines = lines, Time = durationText(last), Keys = keys, Sound = { Born = batchStart, Played = false } }
	if #lines == 1 then
		spec.Look, spec.Fly = lines[1].Look, keys[1]
		spec.Title = view:TitleOf(spec.Look, nil)
	end
	enqueue(if #lines == 1 then "StartEvent" else `StartBoosts{#lines}`, spec, function(): boolean
		for _, launch in list do
			if running(launch.Key) then
				return true
			end
		end
		return false
	end)
end

local function endBatch()
	local wait = batchEnd - os.clock()
	if batch ~= nil and wait > 0 then
		task.delay(wait, endBatch)
		return
	end
	local list = batch
	batch = nil
	if list == nil or view == nil then
		return
	end
	local still: { Launch } = {}
	for _, launch in list do
		if running(launch.Key) then
			table.insert(still, launch)
		end
	end
	if #still > 0 and not stealing() then
		announce(still)
	else
		still = {}
	end
	if view.v4 then -- L-1053 : sans annonce, leur pastille tout de suite
		local quiet: { string } = {}
		for _, launch in list do
			if table.find(still, launch) == nil then
				table.insert(quiet, launch.Key)
			end
		end
		release(quiet)
	end
	EventTopController.Refresh()
end

-- L-1053 : une scène montre ce camion ou ce coffre en ce moment, ou va le faire : l'annonce vient après.
local function inScene(launch: Launch): boolean
	local ok, playing = pcall(function(): boolean
		return ((require :: any)((script.Parent :: any).Truck.Scene) :: any).IsPlaying()
	end)
	if ok and playing == true then
		return true
	elseif launch.Key ~= "Vault" or not LiveFeatures.On("VaultCutscene") then
		return false
	end
	-- Heure de son arrivée (FortuneTowerService) ; absente : il est annoncé, il n'est pas encore là. VaultEndsAt ne le dit pas : celui du
	-- coffre d'avant peut rester une demi-seconde (EventTopService).
	local spawnedAt = Workspace:GetAttribute("VaultSpawnedAt")
	return type(spawnedAt) ~= "number" or now() < spawnedAt + FortuneTower.Cutscene.Length
end

local function announceTarget(launch: Launch)
	local from = os.clock()
	-- running : annonce retirée avant l'arrivée (un camion, la nuit) : la suivante aura son tour, pas deux à la fois.
	while running(launch.Key) and inScene(launch) and os.clock() - from < Settings.V4.SceneMax do
		task.wait(0.1)
	end
	if view and running(launch.Key) and not stealing() then
		announce({ launch })
	else
		release({ launch.Key })
	end
end

-- Vrai si un lancement est arrivé ou parti.
local function noteLaunches(): boolean
	local changed = false
	local present: { [string]: boolean } = {}
	local from: number = readyAt or math.huge
	for _, launch in launches() do
		present[launch.Key] = true
		changed = changed or not known[launch.Key]
		if launch.Kind ~= "Given" and not known[launch.Key] and os.clock() >= from and launch.EndsAt - now() > Settings.MinLeft then
			if view.v4 then
				waiting[launch.Key], waitingFrom[launch.Key] = "Wait", os.clock()
			end
			if launch.Kind == "Target" then
				task.defer(announceTarget, launch) -- la scène du camion commence au même changement d'attribut
				continue
			end
			if batch == nil then
				batch, batchStart = {}, os.clock()
				task.delay(Settings.BatchTime, endBatch)
			end
			batchEnd = math.min(os.clock() + Settings.BatchTime, batchStart + Settings.BatchMax) - 0.01
			table.insert(batch :: { Launch }, launch)
		end
	end
	for key in known do
		if not present[key] then
			changed = true
			waiting[key] = nil -- L-1053 : fini avant son annonce
		end
	end
	known = present
	return changed
end

---------------------------------------------------------------- L-1053 : les événements en bas à droite

local function targetLine(launch: Launch): string
	local words: { string } = {}
	if launch.Zone then
		table.insert(words, string.format(Settings.Texts.Zone, launch.Zone))
	end
	if launch.HP and launch.MaxHP then
		table.insert(words, `{Format.hp(launch.HP)} / {Format.hp(launch.MaxHP)}`)
	end
	return table.concat(words, Settings.Texts.Separator)
end

-- Ce que lit EventPillsController ; écran neuf seulement (setCorner).
pillSource = {
	-- Les pastilles qu'il n'a pas : le thème en cours, le camion, le fourgon, le coffre ; et ce que le thème donne déjà (dans la sienne).
	Collect = function(): ({ any }, { [string]: boolean })
		local list: { any }, given: { [string]: boolean } = {}, {}
		local t = now()
		local gift = if Gift then Gift.Read() else nil
		if gift and gift.UnlockAt > t and pillSource.Look(Gift.Key) then
			table.insert(list, { Key = Gift.Key, Name = Gift.Label, Line = Gift.ItemName(), EndsAt = gift.UnlockAt, Gift = true })
		end
		for _, entry in Model.Collect(Workspace, localPlayer, t) do
			if entry.Theme then
				local words: { string } = {}
				local parts: { Model.Part } = entry.Parts or {}
				for _, part in parts do
					table.insert(words, `{part.Text} {part.Name}`)
				end
				table.insert(list, { Key = entry.Key, Name = AdminAbuse.ThemeById[entry.Theme].DisplayName, Line = table.concat(words, Settings.Texts.Separator), EndsAt = entry.EndsAt })
			end
		end
		for _, launch in Model.Launches(Workspace, t) do
			given[launch.Key] = launch.Kind == "Given"
		end
		for _, launch in Model.Targets(Workspace, t) do
			if launch.Here then
				local look = pillSource.Look(launch.Key)
				local title = if look then look.Parent:GetAttribute("Title") else nil
				table.insert(list, { Key = launch.Key, Name = if type(title) == "string" then title else string.upper(launch.Id), Line = targetLine(launch), EndsAt = launch.EndsAt })
			end
		end
		return list, given
	end,
	-- "Wait" : pas encore ; "Fly" : sa case, vide ; nil : à l'écran. Un lancement pas encore vu ici va peut-être s'annoncer.
	State = function(key: string): string?
		if Gift and key == Gift.Key then
			return waiting[key] or (if Gift.Held() then "Wait" else nil)
		end
		if waiting[key] == "Wait" and os.clock() - waitingFrom[key] > Settings.V4.WaitMax then
			return nil
		end
		local coming = view ~= nil and known[key] == nil and readyAt ~= nil and os.clock() >= readyAt
		return waiting[key] or (if coming then "Wait" else nil)
	end,
	-- Son emblème dans Looks, celui de l'annonce.
	Look = function(key: string): any
		local gui: Instance? = if view then view.gui else StarterGui:FindFirstChild(Settings.Screen)
		local looks = if gui then gui:FindFirstChild("Looks") else nil
		local look = if looks then looks:FindFirstChild((string.gsub((string.gsub(key, "^Abuse_", "Boost_")), "^Live_", "Event_"))) else nil
		return if look then look:FindFirstChild("Icon") else nil
	end,
}

---------------------------------------------------------------- Features.TutoGiftShown : le cadeau de la fin du tuto

function EventTopController.FlyGift(icon: any)
	local current, pills = view, pillsController()
	if Gift == nil or current == nil or not current.v4 or pills == nil or Motion.IsReduced() or TopSpace.Banner() ~= nil then
		return -- sans vol, la case se montre (watchGift)
	end
	waiting[Gift.Key] = "Fly"
	pills.Refresh() -- sa case se fait, vide
	local target = pills.Cell(Gift.Key)
	if target == nil then
		release({ Gift.Key })
		return
	end
	show(true)
	;(require(Folder:WaitForChild("Announce") :: any) :: any).Fly(current, icon, target, function()
		release({ Gift.Key })
		pills.Land(Gift.Key)
		EventTopController.Refresh()
	end)
end

local function calm(): boolean
	local offers = UI:FindFirstChild("OfferGate")
	local ok, busy = pcall(function(): any
		return (require(offers :: any) :: any).Busy()
	end)
	return not stealing() and not (ok and busy == true)
end

local function announceGift(uid: string)
	while Gift.Is(uid) and cornerOn do
		if view and view.v4 and view:LookOf(Gift.Key) and calm() then
			local spec: any = Gift.Announce()
			spec.Look, spec.Title, spec.Time, spec.Keys = Gift.Key, "", "", {} -- son titre : AnnounceTitle
			local shown: boolean? = nil
			enqueue("StartEvent", spec, function(): boolean
				shown = Gift.Is(uid) and calm()
				return shown == true
			end)
			while shown == nil and Gift.Is(uid) do
				task.wait(0.2) -- elle attend son tour dans la file du haut
			end
			if shown then
				return
			end
		end
		task.wait(0.5)
	end
end

-- Un cadeau à la fois, du don (ou du retour en jeu) au déblocage ; sans lui, rien ne tourne.
local watched: string? = nil
local function watchGift()
	local first = Gift.Read()
	if first == nil or first.Uid == watched then
		return
	end
	local uid: string = first.Uid
	watched = uid
	local function refreshCell()
		local pills = pillsController()
		if pills then
			pills.Refresh()
		end
	end
	local held: boolean?, locked = nil, false
	while Gift.Is(uid) do
		local left = Gift.Read().UnlockAt - now()
		if left <= 0 then
			break
		end
		locked = true
		if held ~= Gift.Held() then
			held = Gift.Held()
			refreshCell()
		end
		task.wait(math.clamp(left, 0.05, 0.25))
	end
	refreshCell()
	if locked then
		announceGift(uid)
	end
end

---------------------------------------------------------------- bilan

local function countCash()
	local cash = localPlayer:GetAttribute("Cash")
	if type(cash) ~= "number" then
		return
	end
	local before, current = lastCash, ledger
	lastCash = cash
	if current and before and cash > before then
		current.Cash += cash - before
	end
end

local function onReveal(opener: Player, _shop: any, _slot: any, _item: any, _rarity: any, mutation: any)
	local current = ledger
	if current == nil or opener ~= localPlayer then
		return
	end
	for _, effect in Mutations.EventEffects do
		if effect.Theme == current.Theme and effect.Id == mutation then
			current.Items += 1
		end
	end
end

local function noteTheme()
	local theme: Model.Entry? = nil
	for _, entry in entries do
		if entry.Theme then
			theme = entry
		end
	end
	local current = ledger
	if current and theme and theme.Theme == current.Theme then
		current.EndsAt = theme.EndsAt
		return
	end
	ledger = nil
	if theme then
		ledger = { Theme = theme.Theme :: string, Title = view:TitleOf(theme.Look, nil), EndsAt = theme.EndsAt, Cash = 0, Items = 0 }
	elseif current and (current.Cash >= 1 or current.Items > 0) and not stealing() then
		local name = ""
		for _, effect in Mutations.EventEffects do
			name = if effect.Theme == current.Theme then effect.DisplayNameUpper else name
		end
		enqueue("Recap", {
			Look = "Theme_" .. current.Theme,
			Title = current.Title,
			Cash = if current.Cash >= 1 then `+{Format.money(current.Cash)}` else nil,
			Items = if current.Items > 0 then `{current.Items} {name}` else nil,
		}, function(): boolean
			return ledger == nil -- un autre thème est parti entre-temps : sa carte suffit
		end)
	end
end

---------------------------------------------------------------- écran

-- Ce qui change la forme ou les textes d'une carte (le temps et les PV sont écrits à part).
local function signatureOf(list: { Model.Slot }): string
	local words: { string } = {}
	for _, slot in list do
		local entry = slot.Entry
		if entry then
			table.insert(words, `{entry.Key}|{slot.Template}|{slot.Width}|{entry.Factor}|{entry.Zone}|{if entry.Mutation then entry.Mutation.Factor else ""}`)
			local parts: { Model.Part } = entry.Parts or {}
			for _, part in parts do
				table.insert(words, part.Look .. part.Text)
			end
		else
			table.insert(words, `+{slot.More}`)
		end
	end
	return table.concat(words, ";")
end

-- Dernières secondes en grand : un événement seul dans la rangée, hors d'un vol.
local function showLast(t: number)
	local entry = if #entries == 1 then entries[1] else nil
	local left = if entry then entry.EndsAt - t else 0
	local on = entry ~= nil and entry.Rank == 2 and left > 0 and left <= Settings.LastSeconds and not announcing and batch == nil and not stealing()
	view:Last(if entry then view:TitleOf(entry.Look, entry.Event) else "", if on then math.ceil(left) else nil)
end

-- Tout l'écran, à l'instant ; vrai tant qu'il y a quelque chose à montrer.
local function refresh(beat: boolean): boolean
	if not ready() then
		return false
	end
	local t = now()
	entries = Model.Collect(Workspace, localPlayer, t)
	local changed = noteLaunches()
	if view.v4 then -- L-1053
		show(announcing or view.flying > 0)
		placeUnder()
		if changed then
			release({})
		end
		return next(known) ~= nil or onScreen
	end
	-- Pendant la demi-seconde d'attente et l'annonce, la rangée garde ce qu'elle montrait : les cartes neuves entrent après.
	if not announcing and (batch == nil or stealing()) then
		local widths, maxWidth = view:Widths()
		slots = Model.Row(entries, maxWidth, widths)
		local wanted = signatureOf(slots)
		if wanted ~= signature then
			signature = wanted
			view:Row(slots, t)
		else
			view:Tick(slots, t, beat)
			view:ShowRow(#slots > 0)
		end
		showLast(t)
	end
	if view.listOpen then
		view:List(if stealing() then nil else entries, t)
	end
	noteTheme() -- après la rangée : le bilan prend sa place
	local shown = #entries > 0 or announcing or os.clock() < view.leavingUntil
	show(shown)
	placeUnder()
	return shown
end

local function onChanged()
	dirty = false
	if not refresh(false) or loop ~= nil then
		return
	end
	loop = task.spawn(function()
		while true do
			-- Une fois par seconde, ou pile à la fin de la première source.
			local wait = 1
			for _, entry in entries do
				wait = math.min(wait, entry.EndsAt - now() + 0.02)
			end
			local whole = wait == 1
			task.wait(math.max(wait, 0.05))
			if not refresh(whole) then
				break
			end
		end
		loop = nil
	end)
end

-- Plusieurs attributs changent d'un coup (un lancement en écrit une dizaine) : une seule reprise.
function EventTopController.Refresh()
	if not dirty then
		dirty = true
		task.defer(onChanged)
	end
end

function EventTopController.GetState(): { On: boolean, Panel: string?, Cards: { string }, Entries: { Model.Entry } }
	local cards: { string } = {}
	for _, slot in slots do
		table.insert(cards, `{if slot.Entry then slot.Entry.Key else "More"}:{slot.Template}`)
	end
	return { On = view ~= nil, Panel = if view then view.panel else nil, Cards = cards, Entries = entries }
end

-- Avant tous les Start : les anciennes pastilles ne se montrent pas du tout.
function EventTopController.Init()
	local source = if LiveFeatures.On("EventTop") then screenOf(StarterGui) else nil
	if source then
		localPlayer:SetAttribute(ON, true)
		setCorner(isV4(source)) -- L-1053
	end
end

-- Attributs suivis, par leur début : AdminAbuse*, LiveEvent*, ServerLuck*, ServerCash*, ServerSpeed*, Truck*, Vault*, ArmoredVan*…
local WORKSPACE = { "AdminAbuse", "LiveEvent", "Server", "GuardsSleep", "TruckEndsAt", "TruckHP", "TruckMaxHP", "TruckZone", "Vault", "ArmoredVan" }
local PLAYER = { "PersonalLuck", "CashX2Until", "SpeedX2Until", "CashBoostEndsAt", "AdSpeedX2EndsAt", "PaidRandomItems", "Carrying", "StealthStore", "RevealProtected" }
local function follow(holder: Instance, prefixes: { string })
	holder.AttributeChanged:Connect(function(name: string)
		for _, prefix in prefixes do
			if string.sub(name, 1, #prefix) == prefix then
				EventTopController.Refresh()
				return
			end
		end
	end)
end

function EventTopController.Start()
	follow(Workspace, WORKSPACE)
	follow(localPlayer, PLAYER)
	localPlayer:GetAttributeChangedSignal("Cash"):Connect(countCash)
	countCash()
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == Settings.Screen then
			task.delay(0.1, EventTopController.Refresh) -- ses enfants arrivent avec lui
		elseif child.Name == "UI_HUD" then
			EventTopController.Refresh()
		end
	end)
	LiveFeatures.OnChanged(function(name: string)
		if string.sub(name, 1, 8) == "EventTop" then
			EventTopController.Refresh()
		end
	end)
	EventTopController.Refresh()
	TopSpace.OnChange(onTopChange) -- L-1045
	if Gift then
		localPlayer:GetAttributeChangedSignal(Gift.Attribute):Connect(watchGift)
		task.spawn(watchGift)
	end
	-- HeistTimer apparaît ou disparaît : ce qui se tient sous la rangée change tout de suite.
	local hud = playerGui:WaitForChild("UI_HUD", 30)
	local timer: any = if hud then hud:FindFirstChild("HeistTimer") else nil
	if timer then
		timer:GetPropertyChangedSignal("Visible"):Connect(placeUnder)
	end
	local net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	net.Client.RevealStarted:Connect(onReveal)
end

return EventTopController

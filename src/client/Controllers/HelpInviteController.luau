--!strict
-- HelpInviteController (client, vague 73, a256 ; liaison L-242 point 6 ; valeurs : Config/HelpInvite) : le conseil
-- après une capture, dans l'écran UI_HelpInvite de Clément (facultatif : sans lui, rien).
--
-- Remote CatchScene (GuardService, au seul joueur attrapé) : on attend la fin de la scène de capture
-- (CatchSceneController.GetState().Active, HelpInvite.MaxWait s au plus), puis Delay s. Le magasin PNJ (tag NPCStore,
-- attribut Zone) le plus proche du joueur au moment de la capture donne la zone ; Shared/AdvicePanel.levels compare
-- la force (Damage) et la vitesse (ShownSpeed) du joueur à celles conseillées : force pas « vert » → StrengthText,
-- sinon vitesse pas « vert » → SpeedText, sinon rien. Pas de carte de nuit (HelpInvite.Night), ni deux en moins de
-- Cooldown s. Card.Message reçoit le texte ; InviteButton ouvre l'invitation de Roblox (InviteController.Prompt) et
-- éteint l'écran ; CloseButton l'éteint ; seul, il s'éteint après Duration s. Fermeture par Controllers/UI/Motion.Close
-- (Card a Appear = Pop : UiMotionController joue l'entrée). Seuls Enabled de l'écran et Text de Message sont touchés.
--
-- Cantin 22/12 :
--   - Features.OneOfferAtATime (Controllers/UI/OfferGate) : la carte prend son tour dans la file commune, Shared/AutoOffer.
--     ContextWait s au plus après la capture (sinon abandonnée), et s'éteint si le joueur ouvre une fenêtre ;
--   - Features.SpeedOfferOnCatch (HelpInvite.SpeedOffer) : attrapé de jour en zone 2 avec une Speed affichée sous celle du
--     panneau (Config/Zones, la même source) : l'offre du gamepass ×2 Speed à la place du conseil, une fois par séance, s'il est en
--     vente et utile (ni lui ni un palier plus haut possédé, essai compris). Fenêtre d'achat seulement au clic du joueur ;
--   - Features.SpeedOfferNextTier (Clément 24/12, L-977 point 7) : l'offre est le palier suivant de l'échelle Speed (×2 à ×64,
--     Monetization.TrainingCardKey), attendu tant que Roblox n'a pas répondu pour tous ; ×64 possédé : rien. Dans Card.SpeedOffer
--     (OfferIcon, OfferLine) à la place d'Icon et Message, sinon dans Message. Le bouton achète le palier affiché. Prix lu chez
--     Roblox, demandé dès la capture ; « Buy » tant qu'il n'est pas arrivé (priceText) ;
--   - Features.SpeedOfferAllZones (Cantin 24/12) : dans toutes les zones, toujours une fois par séance, zones confondues ; elle
--     attend que le joueur soit libre (CashShortController.PlayerBusy) et se ferme dès qu'il ne l'est plus : un chrono démarre.
--   - Features.SpeedPackOffer (L-977 point 7, Clément et Cantin 25/12) : à la place du gamepass, la petite boutique UI_SpeedShop de
--     Clément (Controllers/UI/PackShop) : « You need 46M more Speed to outrun Zone 4 guards » et seulement les packs de Speed qui
--     suffisent, donnés tout de suite ; aucun ne suffit : le conseil. Même moment, même fréquence. Sans son écran : le gamepass.
--   Coupés : comme avant.
-- Features.ScreenFixes2212 : la carte fermée pendant qu'un masque du HUD la cache (fenêtre, poursuite) ne revient pas.
--
-- API (client, bancs et barre de commande) :
--   HelpInviteController.Show(kind)  kind = "Strength" ou "Speed" : montre la carte tout de suite (sans Cooldown)
--   HelpInviteController.Close()     comme CloseButton (ButtonB, Config/Gamepad.Cards)
--   HelpInviteController.KindFor(zone) -> "Strength" | "Speed" | nil   le conseil pour cette zone, chez ce joueur
--   HelpInviteController.GetState() -> { Shown: boolean, Kind: string?, Count: number }

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local HelpInvite = require(Config:WaitForChild("HelpInvite"))
local Zones = require(Config:WaitForChild("Zones"))
local AdvicePanel = require(Shared:WaitForChild("AdvicePanel"))
local Format = require(Shared:WaitForChild("Format"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))

type InviteApi = { Prompt: () -> () }
type SceneApi = { GetState: () -> { Active: boolean } }

local STORE_TAG = "NPCStore"
local ZONE_ATTRIBUTE = "Zone"

local HelpInviteController = {}

-- a290 (L-270) : signal de clic de Controllers/UI/Motion.Activated (relâché dans le bord du bouton écrasé par
-- Press = Squash compris, un seul clic par appui) ; sans Motion (banc), l'Activated de Roblox.
local function clicked(button: GuiButton): RBXScriptSignal
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("Motion") else nil
	if module and module:IsA("ModuleScript") then
		local ok, motion = pcall(require, module)
		if ok and type(motion) == "table" and type((motion :: any).Activated) == "function" then
			return (motion :: any).Activated(button)
		end
	end
	return button.Activated
end


local localPlayer = Players.LocalPlayer
local shownKind: string? = nil
local count = 0
local lastShown = -math.huge
local token = 0
local bound: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function sibling(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	return if ok and type(result) == "table" then result else nil
end

local function screen(): ScreenGui?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if playerGui then playerGui:FindFirstChild(HelpInvite.Screen) else nil
	return if gui and gui:IsA("ScreenGui") then gui :: ScreenGui else nil
end

-- Cantin 22/12 : file commune, nil sans elle (bancs à liste de modules fixe).
local ADVICE_KEY = "HelpInvite" -- Shared/AutoOffer.Order
local SPEED_KEY = "SpeedOffer"
local SPEED = HelpInvite.SpeedOffer
local speedOffered = false -- une fois par séance
local shownPass: any = nil -- gamepass de la dernière offre affichée : le seul que SpeedButton achète
local function offerGate(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("OfferGate") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	return if ok and type(result) == "table" then result else nil
end

-- Features.ScreenFixes2212 : Controllers/UI/HudMask, par qui l'écran se lit et s'écrit ; nil coupé ou sans lui (Enabled, comme avant).
local function maskApi(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("HudMask") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, api = pcall(require, module :: any)
	return if ok and type(api) == "table" and (api :: any).FixesOn ~= nil and (api :: any).FixesOn() then api else nil
end

-- L-977 point 7 : l'offre suit l'échelle Speed (Features.SpeedOfferNextTier) ; coupé : toujours SPEED.PassKey.
local function nextTierOn(): boolean
	local gate = offerGate()
	return gate ~= nil and gate.Switch("SpeedOfferNextTier")
end

local function owns(key: string): boolean
	return localPlayer:GetAttribute("Pass" .. key) == true
end

local function known(key: string): boolean
	return localPlayer:GetAttribute("PassKnown" .. key) == true
end

-- Ce gamepass est-il en vente et utile à ce joueur maintenant ?
local function sellable(pass: any): boolean
	local features = require(Config:WaitForChild("Features")) :: any
	local Monetization = require(Config:WaitForChild("Monetization")) :: any
	if features.RobuxShop ~= true or pass == nil or not pass.Ready or pass.Id <= 0 then
		return false
	elseif not known(pass.Key) or owns(pass.Key) then
		return false -- Roblox n'a pas encore répondu, ou déjà à lui
	end
	return Monetization.TrainingMultiplier(owns) < pass.Multiplier and not Monetization.PurchasesBlocked()
end

local function hide()
	token += 1
	shownKind = nil
	local gate = offerGate()
	if gate then
		gate.Hide(ADVICE_KEY)
		gate.Hide(SPEED_KEY)
	end
	local gui = screen()
	local api = maskApi()
	if gui == nil or not (if api then api.IsShown(gui) else gui.Enabled) then
		return
	end
	-- Controllers/UI/Motion s'il est là (fermeture courte), sinon d'un coup.
	local motion: any = nil
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("Motion") else nil
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		motion = if ok and type(result) == "table" then result else nil
	end
	if motion then
		motion.Close(gui)
	elseif api then
		api.SetShown(gui, false)
	else
		gui.Enabled = false
	end
end

local function bind(gui: ScreenGui)
	if bound[gui] then
		return
	end
	bound[gui] = true
	local invite = Find.path(gui, HelpInvite.InviteButton)
	if invite and invite:IsA("GuiButton") then
		clicked(invite :: GuiButton):Connect(function()
			local api: InviteApi? = sibling("InviteController")
			if api then
				api.Prompt()
			end
			hide()
		end)
	end
	local close = Find.path(gui, HelpInvite.CloseButton)
	if close and close:IsA("GuiButton") then
		clicked(close :: GuiButton):Connect(hide)
	end
	local speed = Find.path(gui, SPEED.Button)
	if speed and speed:IsA("GuiButton") then
		clicked(speed :: GuiButton):Connect(function()
			local pass = shownPass
			hide()
			if sellable(pass) then
				local ok, err = pcall(function()
					game:GetService("MarketplaceService"):PromptGamePassPurchase(localPlayer, pass.Id)
				end)
				if not ok then
					warn(`[HelpInvite] fenêtre d'achat de {pass.Key} : {err}`)
				end
			end
		end)
	end
end

-- Cantin 22/12 : le gamepass de l'offre s'il est en vente et utile à ce joueur maintenant, sinon nil.
function HelpInviteController.SpeedPass(): any
	local Monetization = require(Config:WaitForChild("Monetization")) :: any
	local key = SPEED.PassKey
	if nextTierOn() and Monetization.TrainingTiers.Enabled then
		for _, step in Monetization.TrainingTiers.Ladder do
			if Monetization.PassByKey[step.Key].Id > 0 and not known(step.Key) then
				return nil -- un palier plus haut est peut-être déjà à lui
			end
		end
		key = Monetization.TrainingCardKey(owns) or key
	end
	local pass = Monetization.PassByKey[key]
	return if sellable(pass) then pass else nil
end

-- Texte écrit par le code, et dans son ombre F2R_Shadow_<Nom> (sœur, faite par le convertisseur de Clément).
local function write(gui: ScreenGui, path: string, text: string)
	local label = Find.path(gui, path)
	if label == nil or not label:IsA("TextLabel") then
		return
	end
	(label :: TextLabel).Text = text
	local shadow = if label.Parent then label.Parent:FindFirstChild("F2R_Shadow_" .. label.Name) else nil
	if shadow and shadow:IsA("TextLabel") then
		(shadow :: TextLabel).Text = text
	end
end

-- Image d'un Decal de Clément (ReplicatedStorage/Assets), comme sur la carte de la boutique ; vide s'il manque : jamais l'icône
-- d'un autre palier.
local function decalTexture(name: string): string
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	if assets then
		for _, found in Find.all(assets, name) do
			if found:IsA("Decal") and (found :: Decal).Texture ~= "" then
				return (found :: Decal).Texture
			end
		end
	end
	return ""
end

-- Prix montré, comme sur le bouton du tapis (TreadmillTierButtonController) : celui de Roblox (RobuxShopController.TiersApi, demandé
-- au premier appel) ; pas (encore) lu : « Buy », ou celui de la Config sans RobuxPriceStrict. 2e valeur : lu chez Roblox.
local function priceText(pass: any): (string, boolean)
	local Monetization = require(Config:WaitForChild("Monetization")) :: any
	local shop = sibling("RobuxShopController")
	local api = if shop and type(shop.TiersApi) == "function" then (shop :: any).TiersApi() else nil
	local price = if api then api.price(pass.Id) else nil
	if price then
		return tostring(math.floor(price)), true
	end
	return if Monetization.PriceStrict then SPEED.Buy else tostring(pass.Price), false
end

-- Prix de l'offre, son ombre et sa place (attribut Place<prix> ; absent : celle de Clément). true : lu chez Roblox.
local function writePrice(gui: ScreenGui, pass: any): boolean
	local text, read = priceText(pass)
	write(gui, SPEED.Price, text)
	local box = Find.path(gui, SPEED.PriceBox)
	local place = if box then box:GetAttribute(SPEED.PlaceAttribute .. text) else nil
	if box and box:IsA("GuiObject") and typeof(place) == "UDim2" then
		(box :: GuiObject).Position = place
	end
	return read
end

function HelpInviteController.Show(kind: string): boolean -- true : carte affichée
	local gui = screen()
	if gui == nil then
		return false
	end
	local nextTier = nextTierOn()
	local tier = kind == "SpeedOffer" and nextTier
	local priceRead = true
	if kind == "SpeedOffer" then
		shownPass = HelpInviteController.SpeedPass()
		if tier then
			if shownPass == nil then
				return false -- acheté pendant l'attente de son tour
			end
			priceRead = writePrice(gui, shownPass)
			write(gui, SPEED.OfferLine, string.format(SPEED.Line, shownPass.Multiplier))
			local icon = Find.path(gui, SPEED.OfferIcon)
			if icon and icon:IsA("ImageLabel") then
				(icon :: ImageLabel).Image = decalTexture(shownPass.Icon)
			end
		else
			local amount = Find.path(gui, SPEED.Price)
			if shownPass and amount and amount:IsA("TextLabel") then
				(amount :: TextLabel).Text = tostring(shownPass.Price)
			end
		end
	end
	bind(gui)
	local message = Find.path(gui, HelpInvite.Message)
	if message and (message:IsA("TextLabel") or message:IsA("TextButton")) then
		(message :: any).Text = if tier then string.format(SPEED.TierText, shownPass.Multiplier) elseif kind == "SpeedOffer" then SPEED.Text elseif kind == "Speed" then HelpInvite.SpeedText else HelpInvite.StrengthText
	end
	-- L-977 point 7 : cadre facultatif de l'offre, à la place de l'icône et du conseil.
	local offer = if nextTier then Find.path(gui, SPEED.Offer) else nil
	if offer and offer:IsA("GuiObject") then
		(offer :: GuiObject).Visible = tier
		for _, path in { SPEED.AdviceIcon, HelpInvite.Message } do
			local advice = Find.path(gui, path)
			if advice and advice:IsA("GuiObject") then
				(advice :: GuiObject).Visible = not tier
			end
		end
	end
	-- Cantin 22/12 : bouton facultatif de l'offre ; sans lui, rien n'est touché (InviteButton reste comme Clément l'a posé).
	local speed = Find.path(gui, SPEED.Button)
	if speed and speed:IsA("GuiObject") then
		(speed :: GuiObject).Visible = kind == "SpeedOffer"
		local invite = Find.path(gui, HelpInvite.InviteButton)
		if invite and invite:IsA("GuiObject") then
			(invite :: GuiObject).Visible = kind ~= "SpeedOffer"
		end
	end
	shownKind = kind
	count += 1
	lastShown = os.clock()
	token += 1
	local mine = token
	local api = maskApi()
	if api then
		api.SetShown(gui, true)
	else
		gui.Enabled = true
	end
	if not priceRead then
		local pass = shownPass
		task.spawn(function()
			repeat
				task.wait(0.25)
			until token ~= mine or writePrice(gui, pass)
		end)
	end
	if HelpInvite.Duration > 0 then
		task.delay(HelpInvite.Duration, function()
			if token == mine then
				hide()
			end
		end)
	end
	return true
end

function HelpInviteController.KindFor(zone: number): string?
	local def = Zones[zone]
	if def == nil then
		return nil
	end
	local damage, speed = AdvicePanel.levels(localPlayer, def)
	if damage ~= "Green" then
		return "Strength"
	elseif speed ~= "Green" then
		return "Speed"
	end
	return nil
end

-- Zone du magasin PNJ le plus proche du joueur, ou nil.
local function nearestZone(): number?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if root == nil or not root:IsA("BasePart") then
		return nil
	end
	local position = (root :: BasePart).Position
	local best: number? = nil
	local bestDistance = math.huge
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		local zone = store:GetAttribute(ZONE_ATTRIBUTE)
		if type(zone) == "number" and store:IsA("PVInstance") then
			local distance = ((store :: PVInstance):GetPivot().Position - position).Magnitude
			if distance < bestDistance then
				best, bestDistance = zone, distance
			end
		end
	end
	return best
end

-- Features.SpeedOfferAllZones : le joueur n'est pas libre pour l'offre de Speed ; coupé, ou sans CashShortController (bancs) : jamais.
local function playerBusy(): boolean
	local gate = offerGate()
	local api = if gate ~= nil and gate.Switch("SpeedOfferAllZones") then sibling("CashShortController") else nil
	return api ~= nil and api.PlayerBusy() == true
end

-- La carte s'éteint si le joueur ouvre une fenêtre, repart braquer ou est poursuivi.
local function yieldToPlayer(gate: any)
	local mine = token
	task.spawn(function()
		while token == mine and shownKind ~= nil do
			if gate.Busy(screen()) or (shownKind == "SpeedOffer" and playerBusy()) then
				hide()
				return
			end
			task.wait(0.5)
		end
	end)
end

-- `show(argument)` avec sa place déjà prise dans la file : rien d'affiché ou une erreur, la place est rendue. true : affiché.
local function present(gate: any, key: string, show: (any) -> boolean, argument: any): boolean
	local ok, shown = pcall(show :: any, argument)
	if not ok then
		warn(`[HelpInvite] {key} : {shown}`)
	end
	if not ok or shown ~= true then
		gate.Hide(key)
		return false
	end
	return true
end

-- Features.SpeedPackOffer : Controllers/UI/PackShop si UI_SpeedShop est dans la place ; nil : l'offre du gamepass, comme avant.
local function packShop(): any
	local gate = offerGate()
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("PackShop") else nil
	if gate == nil or not gate.Switch("SpeedPackOffer") or module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, api = pcall(require, module :: any)
	return if ok and type(api) == "table" and (api :: any).Has("Speed") then api else nil
end

-- Speed affichée qui manque pour celle du panneau de `zone`, et les packs qui la couvrent ; nil : rien ne manque, ou aucun ne suffit.
local function speedPacks(api: any, zone: number): (number?, { any })
	local shop = sibling("RobuxShopController")
	local packs = if shop and type(shop.SpeedPacks) == "function" then (shop :: any).SpeedPacks() else nil
	local shown = localPlayer:GetAttribute(AdvicePanel.SpeedAttribute)
	local missing = Zones[zone].SpeedRequired - (if type(shown) == "number" then shown else 0)
	if packs == nil or missing <= 0 then
		return nil, {}
	end
	local enough = (require(Shared:WaitForChild("CashShort")) :: any).Enough(missing, packs)
	if not api.Fits("Speed", enough) then
		return nil, {}
	end
	return missing, enough
end

local function showSpeedPacks(api: any, gate: any, zone: number): boolean
	local missing, packs = speedPacks(api, zone)
	if missing == nil then
		return false
	end
	local opened = api.Open("Speed", {
		Need = string.format(SPEED.PackNeed, Format.short(missing)),
		Target = string.format(SPEED.PackTarget, zone),
		Image = decalTexture(string.format(SPEED.ZoneIcon, zone)),
		Missing = missing,
		Packs = packs,
		Busy = function(): boolean -- plus libre, ou une fenêtre ouverte par le joueur : la nôtre s'efface
			local cash = sibling("CashShortController")
			local windows = require(Shared:WaitForChild("FreeGiftAutoOpen")) :: any
			return (cash ~= nil and cash.PlayerBusy() == true)
				or windows.OtherWindow(localPlayer:FindFirstChildOfClass("PlayerGui"), api.Screen("Speed")) == true
		end,
	})
	if opened then
		gate.HideWhenClosed(SPEED_KEY, api.Screen("Speed"))
	end
	return opened
end

-- L'offre de Speed à l'écran : ses packs (Features.SpeedPackOffer), sinon la carte de Clément si elle a son bouton, sinon sa boutique
-- Robux. true : montrée.
local function showSpeedOffer(gate: any, zone: number): boolean
	local api = packShop()
	if api ~= nil then
		return showSpeedPacks(api, gate, zone)
	end
	local gui = screen()
	local button = if gui then Find.path(gui, SPEED.Button) else nil
	if button and button:IsA("GuiButton") then
		if not HelpInviteController.Show("SpeedOffer") then
			return false
		end
		if gate and gate.On() then
			yieldToPlayer(gate)
		end
		return true
	end
	if nextTierOn() and HelpInviteController.SpeedPass() == nil then
		return false -- acheté pendant l'attente de son tour
	end
	local shop = sibling("RobuxShopController")
	if shop == nil or type(shop.OpenOn) ~= "function" or (shop :: any).OpenOn(SPEED.ShopTab) ~= true then
		return false
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local shopGui = if playerGui then playerGui:FindFirstChild(SPEED.ShopScreen) else nil
	if gate and shopGui and shopGui:IsA("ScreenGui") then
		gate.HideWhenClosed(SPEED_KEY, shopGui)
		task.spawn(function() -- ouverte pour l'offre : elle se referme aussi quand il n'est plus libre
			while gate.Mine(SPEED_KEY) do
				if playerBusy() then
					(shop :: any).Leave()
					return
				end
				task.wait(0.5)
			end
		end)
	elseif gate then
		gate.Hide(SPEED_KEY)
	end
	return true
end

-- Faut-il proposer l'offre pour cette capture ? (zone : celle du magasin le plus proche à la capture)
function HelpInviteController.SpeedOfferDue(zone: number?, night: boolean): boolean
	local gate = offerGate()
	if gate == nil or not gate.Switch("SpeedOfferOnCatch") or speedOffered or night then
		return false
	elseif zone ~= SPEED.Zone and not gate.Switch("SpeedOfferAllZones") then
		return false
	end
	local def = if zone then Zones[zone] else nil
	if def == nil then
		return false -- aucun magasin près du joueur
	end
	local _, speed = AdvicePanel.levels(localPlayer, def)
	local api = packShop()
	if api ~= nil then
		return speed ~= "Green" and speedPacks(api, zone :: number) ~= nil
	end
	return speed ~= "Green" and HelpInviteController.SpeedPass() ~= nil
end

local function afterScene()
	local scene: SceneApi? = sibling("CatchSceneController")
	local started = os.clock()
	task.wait() -- la scène démarre sur le même remote
	while scene and scene.GetState().Active and os.clock() - started < HelpInvite.MaxWait do
		task.wait(0.1)
	end
	task.wait(HelpInvite.Delay)
end

local function onCatch(night: boolean)
	local offerZone = nearestZone()
	if HelpInviteController.SpeedOfferDue(offerZone, night) then
		task.spawn(function()
			if nextTierOn() and packShop() == nil then
				priceText(HelpInviteController.SpeedPass()) -- demandé à Roblox pendant la scène, prêt pour la carte
			end
			afterScene()
			local gate = offerGate()
			local function free(): boolean
				return not playerBusy()
			end
			if speedOffered or not HelpInviteController.SpeedOfferDue(offerZone, night) or not gate.WaitTurn(SPEED_KEY, screen, free) then
				return -- pas son tour à temps : la prochaine capture la proposera
			end
			local function show(zone: number): boolean
				return showSpeedOffer(gate, zone)
			end
			if present(gate, SPEED_KEY, show, offerZone) then
				speedOffered = true
			end
		end)
		return
	end
	if not HelpInvite.Enabled or (night and not HelpInvite.Night) then
		return
	end
	if os.clock() - lastShown < HelpInvite.Cooldown or screen() == nil then
		return
	end
	local zone = nearestZone()
	if zone == nil then
		return
	end
	local kind = HelpInviteController.KindFor(zone)
	if kind == nil then
		return
	end
	task.spawn(function()
		afterScene()
		local gate = offerGate()
		local gated = gate ~= nil and gate.On()
		if gated and not gate.WaitTurn(ADVICE_KEY, screen) then
			return
		end
		if gated then
			if present(gate, ADVICE_KEY, HelpInviteController.Show, kind) then
				yieldToPlayer(gate)
			end
		else
			HelpInviteController.Show(kind)
		end
	end)
end

function HelpInviteController.Close()
	hide()
end

function HelpInviteController.GetState(): { Shown: boolean, Kind: string?, Count: number }
	local gui = screen()
	local api = maskApi()
	return { Shown = gui ~= nil and (if api then api.IsShown(gui) else gui.Enabled), Kind = shownKind, Count = count }
end

function HelpInviteController.Start()
	if not HelpInvite.Enabled then
		return
	end
	local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	Net.Client.CatchScene:Connect(function(night: any)
		onCatch(night == true)
	end)
end

return HelpInviteController

--!strict
-- OfflineController (DEV-102, client ; liaison L-092 3f) : l'écran UI_Offline de Clément, qui fait réclamer
-- les gains hors ligne (relevé de Studio du 2026-11-11, agents/wave22-studio.md ; contrat : Contract/UI).
--
-- Rôle :
--   - le serveur (OfflineService) pose sur le Player l'attribut Offline.PendingAttribute (« OfflinePending ») :
--     dollars entiers gagnés hors ligne, en attente du Claim. Tant qu'il vaut au moins 1 $, l'écran s'ouvre
--     (Motion.Open), Offline.OpenDelay s après l'arrivée du personnage (le temps que le HUD apparaisse) et
--     seulement quand aucun autre écran de son groupe (attribut ScreenGroup de Clément, « Menu ») n'est
--     allumé : il attend, par exemple, que l'écran des récompenses se ferme. Un nouveau joueur n'a rien en
--     attente (attribut à 0) : l'écran ne s'ouvre jamais pour lui, tutoriel compris ;
--   - Amount = la somme en attente (Format.money : « $30K »), remise à jour si elle change ;
--   - ClaimButton : envoie le remote ClaimOffline (sans argument : le serveur verse ce qui attend dans le
--     profil), joue Offline.ClaimSound (Offline_Claim, L-097 point 8), puis ferme l'écran. L'argent vole ensuite vers le total (GainController : la case part du
--     centre de l'écran, L-091 point 3), grâce à GetState().Open, vrai jusqu'au versement ;
--   - DoubleButton (×2 contre des Robux) : sans offre (Config/Monetization.OfflineDoubleOffer : Features.OfflineX2 /
--     OfflineX2Dev, boutique Robux, achats permis, produit créé), un clic montre seulement le Notify SOON_TEXT (« Soon »),
--     comme la vitrine de la boutique Robux (L-071), et PriceLabel et TwoXTag gardent le texte de Clément. Avec l'offre
--     (Cantin 17/12, 49 R$) : à l'ouverture, PriceLabel = prix du produit et TwoXTag = « ×2 » (Offline.PaidMultiplier),
--     textes seulement ; un clic, tant que des gains attendent, ouvre la fenêtre d'achat de Roblox (le serveur ne décide
--     qu'au reçu : MonetizationService, OfflineService.ClaimPaid). Pendant l'achat (fenêtre ouverte, puis reçu attendu après
--     un achat : BUY_OPEN_TIMEOUT, BUY_RECEIPT_WAIT s au plus), ni Claim ni 2e fenêtre : le reçu doit trouver les gains en
--     attente. Versé (attribut à 0) : Offline.ClaimSound et l'écran se ferme, comme après Claim ;
--   - pas de CloseButton (choix de Clément) : l'écran ne se ferme que par Claim, ou quand un autre écran
--     du groupe s'ouvre (Motion.SetCloser). Rien n'est perdu : la somme reste en attente (dans le profil,
--     côté serveur) et l'écran se rouvre dès que le groupe est libre ;
--   - secours : si UI_HUD est là mais pas UI_Offline (écran retiré ou renommé), l'argent ne doit pas rester
--     bloqué : il est réclamé tout seul, avec le Notify Offline.Message (« Your shop earned $X while you
--     were away! ») et une ligne orange en Studio.
-- Sans réponse du serveur au bout de CLAIM_TIMEOUT s (Claim refusé, remote perdu), l'écran peut se rouvrir.
-- Le Flyer caché de UI_Offline n'est pas utilisé (la case qui vole est UI_HUD.CashFly.Template, sinon
-- CashFly.Bill, a524 ; avec Features.GainFlyToCounter / GainFlyToCounterDev, les billets de CashFly.Bill comme pour
-- les récompenses : GainController.billFly). Seuls sont touchés : Enabled de l'écran et le texte d'Amount (2.2, « Libre pour
-- Ironix ») ; jamais un style. Un écran recréé (ResetOnSpawn) est rebranché, fermé.
--
-- API (client) :
--   OfflineController.GetState() -> { Open: boolean, Pending: number }
--       Open : l'écran est ouvert, ou un Claim vient de partir et l'argent n'est pas encore arrivé (lu par
--       GainController) ; Pending : dollars en attente (attribut du serveur).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Offline = require(Shared:WaitForChild("Config"):WaitForChild("Offline"))
local UiMotion = require(Shared:WaitForChild("Config"):WaitForChild("UiMotion")) -- audit copie conforme 15/12
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Format = require(Shared:WaitForChild("Format"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()
-- a532 : Shared/LoadingGate (absent, anciens arbres : rien n'attend).
local loadingGateModule = Shared:FindFirstChild("LoadingGate")
local LoadingGate: any = nil
if loadingGateModule then
	local ok, gate = pcall(require, loadingGateModule :: any)
	LoadingGate = if ok then gate else nil
end
local function loadingDone(): boolean
	return LoadingGate == nil or LoadingGate.IsDone(Players.LocalPlayer)
end
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))

-- L-881 point 6 (Features.RewardsUnboxTidy / RewardsUnboxTidyDev, lu à chaque vérification) : pendant une scène (masque
-- de HudMask qui cache l'écran : ouverture d'un colis, poursuite, capture ; ou caméra tenue par une scène, retour de la
-- caméra compris), l'écran n'est ni ouvert ni compté fermé : il attend la fin. Avant : rouvert sous le masque (Enabled
-- gardé « allumé » par HudMask), il revenait à l'écran au Pop, sur la fin de l'ouverture. Modules absents (bancs) : coupé.
local tidyOn: () -> boolean = (function(): () -> boolean
	local config = Shared:FindFirstChild("Config")
	local function load(name: string): any
		local module = if config ~= nil then config:FindFirstChild(name) else nil
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		local ok, result = pcall(require, module)
		return if ok and type(result) == "table" then result else nil
	end
	local features, ids = load("Features"), load("ProductIds")
	local isDev = ids ~= nil and ids.IsDev == true
	return function(): boolean
		return features ~= nil and (features.RewardsUnboxTidy == true or (features.RewardsUnboxTidyDev == true and isDev))
	end
end)()
local hudMask: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("HudMask") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	return if ok and type(result) == "table" then result else nil
end)()

-- L-900 point 2 (Features.UiMatchMockups, lu à chaque vérification) : Controllers/UI/UiMatch et UI/PanelFocus s'ils sont
-- là ; absents (bancs à liste de modules fixe) : coupé.
local function uiModule(name: string): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	return if ok and type(result) == "table" then result else nil
end
local uiMatch: any = uiModule("UiMatch")
local panelFocus: any = uiModule("PanelFocus")

local function inScene(gui: ScreenGui): boolean
	local mask: any = hudMask
	if mask ~= nil then
		local okMask, masked = pcall(function(): boolean
			return mask.IsMasked(gui) == true
		end)
		if okMask and masked == true then
			return true
		end
	end
	local ok, scripted = pcall(function(): boolean
		local camera = workspace.CurrentCamera
		return camera ~= nil and camera.CameraType == Enum.CameraType.Scriptable
	end)
	return ok and scripted == true
end

-- Cantin 17/12 (Features.OfflineX2) : Config/Monetization cherché au premier besoin (absent, faux arbre de banc : « Soon »).
local monetizationModule: any = nil
local function doubleOffer(): any
	if monetizationModule == nil then
		local ok, result = pcall(function(): any
			local config = Shared:FindFirstChild("Config")
			local module = if config then config:FindFirstChild("Monetization") else nil
			return if module then (require :: any)(module) else nil
		end)
		monetizationModule = if ok and type(result) == "table" and type(result.OfflineDoubleOffer) == "function" then result else false
	end
	local m = monetizationModule
	if m == false then
		return nil
	end
	local ok, offer = pcall(m.OfflineDoubleOffer)
	return if ok and type(offer) == "table" then offer else nil
end

-- Ce que ce contrôleur utilise de NotifyController.
type NotifyApi = { Show: (message: string, kind: string?) -> () }

-- Écran branché.
type Screen = {
	gui: ScreenGui,
	amount: TextLabel?,
	price: TextLabel?, -- Cantin 17/12 : DoubleButton.Content.PriceLabel
	tag: TextLabel?, -- Cantin 17/12 : DoubleButton.TwoXTag
	priceText: string, -- textes de Clément, remis sans l'offre
	tagText: string,
	connections: { RBXScriptConnection },
}

local SCREEN = "UI_Offline"
local HUD = "UI_HUD"
local GROUP_ATTRIBUTE = "ScreenGroup" -- même nom que Controllers/UI/Motion
-- V0 proposés, absents du doc :
local SOON_TEXT = "Soon" -- même mot que la vitrine de la boutique Robux (RobuxShopController)
local CHECK_INTERVAL = 0.5 -- s entre deux vérifications « faut-il ouvrir l'écran ? »
local CLAIM_TIMEOUT = 5 -- s sans versement après un Claim : l'écran peut se rouvrir
-- Cantin 17/12 (×2, V0) : s au plus avec la fenêtre d'achat ouverte (sans signal de fin), puis s d'attente du reçu après un
-- achat ; pendant ce temps, ni Claim ni 2e fenêtre.
local BUY_OPEN_TIMEOUT = 60
local BUY_RECEIPT_WAIT = 15
-- Audit argent A5 (22/12, Features.OfflineDoubleFix / …Dev, lu à chaque clic) : fenêtre d'achat ouverte plus de
-- BUY_OPEN_TIMEOUT s (recharge de Robux au milieu) : Claim repartait avant le reçu, le ×2 payé passait à une absence
-- suivante. Claim attend la fin signalée de l'achat, BUY_OPEN_MAX s au plus (V0 : jamais bloqué pour de bon). Coupé : comme avant.
local BUY_OPEN_MAX = 180
local doubleFix: () -> boolean = function(): boolean
	return false
end
pcall(function()
	doubleFix = (require((Shared :: any):FindFirstChild("PerfLite")) :: any).Watch("OfflineDoubleFix")
end)

local IS_STUDIO = RunService:IsStudio()

local OfflineController = {}

local localPlayer = Players.LocalPlayer
local net: any = nil
local notifier: NotifyApi? = nil
local screen: Screen? = nil
local isOpen = false
local claiming = false
local claimSentAt = 0
local readyAt: number? = nil -- os.clock() à partir duquel l'écran peut s'ouvrir (personnage là + OpenDelay)
local buyingUntil = 0 -- Cantin 17/12 : os.clock() jusqu'où un achat ×2 est en cours (fenêtre ouverte, ou reçu attendu)
local buyingId = 0 -- produit de cet achat
local reported: { [string]: boolean } = {}

local function reportOnce(key: string, message: string)
	if IS_STUDIO and not reported[key] then
		reported[key] = true
		warn(message)
	end
end

local function sibling(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	return if ok and type(result) == "table" then result else nil
end

local function notify(message: string, kind: string?)
	local api = notifier
	if api then
		pcall(api.Show, message, kind)
	end
end

-- Dollars entiers en attente (attribut du serveur) ; 0 s'il manque ou est illisible.
local function pending(): number
	local value = localPlayer:GetAttribute(Offline.PendingAttribute)
	if type(value) ~= "number" or value ~= value or value < 1 or value == math.huge then
		return 0
	end
	return math.floor(value)
end

-- L-900 point 2 : une autre fenêtre de PanelFocus (boutique Robux, améliorations…) est allumée, avec ou sans ScreenGroup.
-- Avant : seul le groupe comptait, et UI_Offline se rouvrait par-dessus une fenêtre sans ScreenGroup (il la refermait).
local function panelBusy(gui: ScreenGui): boolean
	local match, focus = uiMatch, panelFocus
	if match == nil or focus == nil or not match.On() then
		return false
	end
	local ok, busy = pcall(match.OtherPanelOpen, gui, focus.IsPanel)
	return ok and busy == true
end

-- Un autre écran allumé du même groupe ScreenGroup que `gui` (rangé à côté de lui).
local function groupBusy(gui: ScreenGui): boolean
	if panelBusy(gui) then
		return true
	end
	local group = gui:GetAttribute(GROUP_ATTRIBUTE)
	local parent = gui.Parent
	if type(group) ~= "string" or group == "" or parent == nil then
		return false
	end
	for _, other in parent:GetChildren() do
		if other ~= gui and other:IsA("ScreenGui") and (other :: ScreenGui).Enabled and other:GetAttribute(GROUP_ATTRIBUTE) == group then
			return true
		end
	end
	return false
end

-- Écran ------------------------------------------------------------------------------------------

local function writeAmount(current: Screen)
	local label = current.amount
	local text = Format.money(pending())
	if label and label.Text ~= text then
		label.Text = text
	end
end

-- Audit copie conforme 15/12 (Motion.ProtoFidelity ; UiMotion.ProtoFidelity.Offline, feel2_proto.luau l. 692-702) : à
-- l'ouverture, les 5 éléments entrent un par un ; CashIcon se balance à chaque image tant que l'écran est ouvert (une
-- connexion RenderStepped, coupée à la fin de la fermeture). Coupé : rien de tout cela, comme avant.
local OFFLINE_FX = UiMotion.ProtoFidelity.Offline
local sway: RBXScriptConnection? = nil
local swayIcon: GuiObject? = nil
local swayRest = 0 -- rotation de Clément, remise à la fin

local function stopSway()
	local connection = sway
	if connection then
		sway = nil
		connection:Disconnect()
	end
	local icon = swayIcon
	if icon then
		swayIcon = nil
		icon.Rotation = swayRest
	end
end

local function protoOpen(current: Screen)
	stopSway()
	for index, name in OFFLINE_FX.Items do
		local item = Find.path(current.gui, name)
		if item and item:IsA("GuiObject") then
			local info = TweenInfo.new(OFFLINE_FX.Time, OFFLINE_FX.Style, OFFLINE_FX.Direction, 0, false, OFFLINE_FX.Start + index * OFFLINE_FX.Gap)
			Motion.Pop(item :: GuiObject, 0, info)
		end
	end
	local found = Find.path(current.gui, OFFLINE_FX.Sway)
	if found and found:IsA("GuiObject") then
		local icon = found :: GuiObject
		swayIcon = icon
		swayRest = icon.Rotation
		sway = RunService.RenderStepped:Connect(function()
			icon.Rotation = OFFLINE_FX.SwayCenter + math.sin(os.clock() * OFFLINE_FX.SwaySpeed) * OFFLINE_FX.SwayAngle
		end)
	end
end

local function close()
	isOpen = false
	local current = screen
	if current then
		if sway then
			Motion.Close(current.gui, stopSway) -- le balancement suit la fenêtre jusqu'au bout de sa fermeture
		else
			Motion.Close(current.gui)
		end
	end
end

-- Cantin 17/12 : prix et « ×2 » de l'offre sur DoubleButton, ou les textes de Clément sans elle (textes seulement).
local function writeOffer(current: Screen)
	local offer = doubleOffer()
	local price, tag = current.price, current.tag
	local priceText = if offer then tostring(offer.Price) else current.priceText
	local tagText = if offer then `×{string.format("%g", Offline.PaidMultiplier)}` else current.tagText
	if price and price.Text ~= priceText then
		price.Text = priceText
	end
	if tag and tag.Text ~= tagText then
		tag.Text = tagText
	end
end

local function open(current: Screen)
	isOpen = true
	writeAmount(current)
	writeOffer(current)
	Motion.Open(current.gui)
	if Motion.ProtoFidelity() then
		protoOpen(current)
	end
end

-- Envoie le Claim (une fois : la suite attend le versement ou CLAIM_TIMEOUT).
local function sendClaim(): boolean
	if claiming or pending() < 1 or net == nil then
		return false
	end
	claiming = true
	claimSentAt = os.clock()
	net.Client.ClaimOffline:Fire()
	return true
end

local function buying(): boolean
	return os.clock() < buyingUntil
end

local function onClaim()
	if buying() then
		return -- Cantin 17/12 : achat ×2 en cours, le reçu doit trouver les gains en attente
	end
	if sendClaim() then
		Motion.PlaySound(Offline.ClaimSound) -- L-097 point 8 ; Cash_Collect suit à l'arrivée (GainController)
		close()
	end
end

local function onDouble()
	local offer = doubleOffer()
	if offer == nil then
		-- Sans offre (interrupteur coupé, boutique ou achats coupés, produit pas créé) : rien d'autre que « Soon ».
		notify(SOON_TEXT, "Info")
		return
	end
	-- Cantin 17/12 : seule la fenêtre d'achat de Roblox ; le serveur ne décide qu'au reçu (voir l'en-tête).
	if claiming or buying() or pending() < 1 then
		return
	end
	buyingUntil = os.clock() + (if doubleFix() then BUY_OPEN_MAX else BUY_OPEN_TIMEOUT)
	buyingId = offer.Id
	local ok, err = pcall(function()
		game:GetService("MarketplaceService"):PromptProductPurchase(localPlayer, offer.Id)
	end)
	if not ok then
		buyingUntil = 0
		warn(`[Offline] fenêtre d'achat du ×{Offline.PaidMultiplier} : {err}`)
	end
end

-- Cantin 17/12 : fin de la fenêtre d'achat du ×2. Sans achat : Claim et ×2 libres ; acheté : le reçu a BUY_RECEIPT_WAIT s.
local function onPurchaseFinished(userId: number, productId: number, purchased: boolean)
	if userId ~= localPlayer.UserId or productId ~= buyingId then
		return
	end
	-- A5 : acheté après le plafond, le reçu arrive : Claim attend quand même (gains encore là, aucun Claim parti).
	local late = purchased and doubleFix() and pending() >= 1 and not claiming
	if not buying() and not late then
		return
	end
	buyingUntil = if purchased then os.clock() + BUY_RECEIPT_WAIT else 0
end

local function button(root: Instance, name: string): GuiButton?
	local found = Find.path(root, name)
	if found and found:IsA("GuiButton") then
		return found :: GuiButton
	end
	reportOnce(`button:{name}`, `[Offline] {SCREEN}.{name} introuvable ou pas un bouton`)
	return nil
end

-- Vague 75 (a260, bug : UI_Offline restait ouvert sur « $0 » sans gain).
-- Allumé par ailleurs (copie de StarterGui allumée, masque de HudMask qui rend une valeur gardée) alors qu'il n'est pas
-- ouvert ici ni en train de se fermer, sans rien en attente : éteint aussitôt, sans son. Avec un gain en attente, check()
-- le reprend comme avant.
local function shutStray(current: Screen)
	local gui = current.gui
	if gui.Enabled and not isOpen and pending() < 1 and Motion.GetState(gui) ~= "Closing" then
		gui.Enabled = false
	end
end

local function bind(gui: ScreenGui)
	local old = screen
	if old then
		for _, connection in old.connections do
			connection:Disconnect()
		end
	end
	isOpen = false
	stopSway() -- audit copie conforme 15/12 : écran recréé, l'ancien balancement s'arrête
	gui.Enabled = false -- fermé tant que rien n'attend
	Motion.SetCloser(gui, close) -- un autre écran du groupe s'ouvre : on se ferme, la somme reste en attente

	local found = Find.path(gui, "Amount")
	local price = Find.path(gui, "DoubleButton.PriceLabel")
	local tag = Find.path(gui, "DoubleButton.TwoXTag")
	local priceLabel = if price and price:IsA("TextLabel") then price :: TextLabel else nil
	local tagLabel = if tag and tag:IsA("TextLabel") then tag :: TextLabel else nil
	local current: Screen = {
		gui = gui,
		amount = if found and found:IsA("TextLabel") then found :: TextLabel else nil,
		price = priceLabel,
		tag = tagLabel,
		priceText = if priceLabel then priceLabel.Text else "",
		tagText = if tagLabel then tagLabel.Text else "",
		connections = {},
	}
	screen = current
	table.insert(current.connections, gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		shutStray(current) -- vague 75
	end))
	local claimButton = button(gui, "ClaimButton")
	if claimButton then
		table.insert(current.connections, Motion.Activated(claimButton):Connect(onClaim))
	end
	local doubleButton = button(gui, "DoubleButton")
	if doubleButton then
		table.insert(current.connections, Motion.Activated(doubleButton):Connect(onDouble))
	end
end

-- Écran branché encore présent, ou celui de PlayerGui (branché au passage), ou nil.
local function currentScreen(): Screen?
	local current = screen
	if current and current.gui.Parent ~= nil then
		return current
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if playerGui then playerGui:FindFirstChild(SCREEN) else nil
	if gui and gui:IsA("ScreenGui") then
		bind(gui :: ScreenGui)
		return screen
	end
	return nil
end

-- Écran absent mais HUD là : l'argent est réclamé tout seul (secours, voir l'en-tête).
local function fallback()
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil or playerGui:FindFirstChild(HUD) == nil then
		return -- les écrans ne sont pas encore arrivés
	end
	local amount = pending()
	reportOnce("screen", `[Offline] écran {SCREEN} absent de PlayerGui : gains hors ligne réclamés sans écran`)
	FallbackSignal.Report("Offline", "écran absent (ou incomplet) : gains hors ligne réclamés sans écran, par une notification", `PlayerGui.{SCREEN}`)
	if sendClaim() then
		notify(string.format(Offline.Message, Format.money(amount)), "Info")
	end
end

-- Toutes les CHECK_INTERVAL s : ouvrir, garder ou fermer l'écran.
local function check()
	local now = os.clock()
	if claiming and now - claimSentAt > CLAIM_TIMEOUT then
		claiming = false -- pas de versement : le Claim pourra repartir
	end
	-- a532 : OpenDelay compte depuis la fermeture de l'écran de chargement (LoadingGate ; éteint : comme avant).
	if readyAt == nil and localPlayer.Character ~= nil and loadingDone() then
		readyAt = now + math.max(0, Offline.OpenDelay)
	end
	local ready = readyAt
	local wanted = pending() >= 1 and not claiming and ready ~= nil and now >= ready
	local current = currentScreen()
	if current == nil then
		if wanted then
			fallback()
		end
		return
	end
	if tidyOn() and inScene(current.gui) then
		return -- L-881 point 6 : la scène finit d'abord
	end
	if isOpen and not current.gui.Enabled then
		isOpen = false -- éteint par ailleurs
		stopSway() -- audit copie conforme 15/12 : plus de balancement écran éteint
	end
	shutStray(current) -- vague 75 : jamais allumé sans que ce contrôleur l'ait ouvert (« $0 » sans gain)
	if wanted and not isOpen and not groupBusy(current.gui) then
		open(current)
	elseif isOpen and pending() < 1 and not claiming then
		close() -- plus rien en attente
	end
end

local function onPendingChanged()
	local current = screen
	if isOpen and current then
		writeAmount(current)
	end
	if buying() and pending() < 1 then
		-- Cantin 17/12 : reçu du ×2 versé : comme après Claim (son, écran fermé ; GainController voit l'écran « ouvert »
		-- jusqu'au tour suivant, comme un Claim qui part).
		buyingUntil = 0
		claiming = true
		claimSentAt = os.clock()
		Motion.PlaySound(Offline.ClaimSound)
		close()
	end
	if claiming and pending() < 1 then
		-- Versé. Au tour suivant : GainController classe d'abord la hausse de Cash (écran « ouvert »).
		task.defer(function()
			if pending() < 1 then
				claiming = false
			end
		end)
	end
end

function OfflineController.GetState(): { Open: boolean, Pending: number }
	return { Open = isOpen or claiming, Pending = pending() }
end

function OfflineController.Start()
	-- Peut attendre que le serveur ait créé les remotes.
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any
	notifier = sibling("NotifyController")

	localPlayer:GetAttributeChangedSignal(Offline.PendingAttribute):Connect(onPendingChanged)
	-- Cantin 17/12 : ×2. Service cherché ici (pas au require) : un faux Roblox sans MarketplaceService garde l'écran.
	pcall(function()
		game:GetService("MarketplaceService").PromptProductPurchaseFinished:Connect(onPurchaseFinished)
	end)
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == SCREEN and child:IsA("ScreenGui") then
			bind(child :: ScreenGui)
		end
	end)
	local existing = playerGui:FindFirstChild(SCREEN)
	if existing and existing:IsA("ScreenGui") then
		bind(existing :: ScreenGui)
	end

	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < CHECK_INTERVAL then
			return
		end
		elapsed = 0
		check()
	end)
end

return OfflineController

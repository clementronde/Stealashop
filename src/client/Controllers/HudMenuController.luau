--!strict
-- HudMenuController (vague 59, a190, client) : les boutons du nouveau HUD de Clément qui ne sont à aucun autre
-- contrôleur (liaison L-183 `UI_HUD`, L-182 point 7 ; noms de la page Figma « 30 HUD, tapis, poursuite »). Tout est
-- facultatif : sans le nouveau HUD, rien de ce qui suit n'existe et l'ancien HUD marche comme avant (ses boutons sont
-- cherchés partout dans l'écran par leurs contrôleurs).
--
--   - Vague 63 (a205, L-202 point 1, L-192 Q1, décision de Clément) : plus de bouton « More ». MenuButton, MenuAlert,
--     MenuArea et MenuPanel ne sont plus lus (encore là dans un ancien HUD : ignorés, aucune erreur). Les gros
--     boutons de LeftRail et LeftRailTouch (RobuxShopButton, IndexButton, SkillTreeButton, deux exemplaires) et les
--     petites icônes de TopLeftRow (RewardsButton, InviteButton, SettingsButton, RebirthButton, un exemplaire) sont
--     branchés par leurs propres contrôleurs, qui les cherchent par leur nom dans tout UI_HUD.
--   - TopLeftRow avec l'attribut FollowTopbarInset = true (Config/Hud.TopLeftRow) : calé sur la place libre de la
--     barre de Roblox, bord gauche à GuiService.TopbarInset.Min.X + Gap px, centré en hauteur dans la barre ;
--     recalculé quand TopbarInset, sa taille ou la place de son parent changent. Seul Position est écrit (en px).
--     Sur console, jamais dans les marges télé (L-980).
--     Barre de hauteur nulle (barre de Roblox coupée) ou attribut absent : la place de Clément est gardée.
--   - RebirthButton : caché par Clément tant que la renaissance est coupée ; montré quand elle est ouverte
--     (attribut Rebirths du Player, posé par RebirthService) ; recaché quand l'attribut disparaît, s'il a été montré
--     ici (a273). Un bouton laissé visible par Clément n'est jamais caché (l'aperçu L-071 de l'ancien HUD tient).
--   - DisplayedButton ouvre « Mes objets exposés » (UI_Displayed) : DisplayedController (agent a191) fait tout,
--     Toggle() s'il existe, sinon Open() ; sans lui, rien (une ligne en Studio).
--   - Boutons en situation de Config/Boosts (SleepButton « zZz ») : cachés au départ,
--     montrés seulement quand leur règle (ShowWhen) est vraie ; Price.Amount = le prix Robux de la Config ;
--     Cooldown = la recharge restante (« 4:12 », attribut serveur CooldownAttribute), caché sans recharge. Aucun
--     achat : l'effet n'est pas codé (Ready = false) et Features.RobuxShop = false ; un clic montre « Soon ».
--     L-770 g (12/12, Features.BoostButtonReadyOnly) : allumé, un bouton dont l'effet n'est pas prêt (Ready faux ou Id ≤ 0)
--     reste caché même quand sa règle est vraie (plus de « GUARDS SLEEP » sous « x2 SPEED ») ; coupé : comme avant.
--     Visible n'est écrit que quand la règle change : un masquage par un autre contrôleur (poursuite) tient.
--   - a319 (23/11, L-303, décision de Cantin) : SpeedBoostButton « x2 SPEED » vend le gamepass permanent DoubleSpeed
--     (Config/Monetization, champ HudButton ; plus le boost de 10 min). Price.Amount = son prix ; montré partout (plus
--     seulement sur le tapis) quand la boutique est ouverte (Features.RobuxShop), le pass codé (Ready), créé (Id ≠ 0)
--     et que le serveur a eu la réponse de Roblox (PassKnown<Clé>) sans possession (Pass<Clé>) ; caché sinon. Un clic
--     ouvre la fenêtre d'achat du gamepass (PromptGamePassPurchase) ; à la fin d'un achat, le serveur revérifie
--     (a274) et pose Pass<Clé> : le bouton se cache. Id à 0 : jamais montré, aucun appel à MarketplaceService.
--     L-644 (Features.TrainingTiers) : caché aussi quand un palier plus haut de l'échelle Speed est possédé (×4 à ×64).
--   - L-835 (Clément, 12/12 ; Features.OffersUnderDisplay / ...Dev) : allumé, SpeedBoostButton est l'offre « ×N SPEED » du
--     tapis, sous DisplayedButton, et nulle part ailleurs : montré seulement pendant une séance au tapis, avec le palier
--     suivant du joueur (TreadmillTierButtonController.HudOffer : textes ×N et prix, achat BuyOffer) ; le billboard sous le
--     panneau du tapis n'existe plus. Hors du tapis : aucun bouton de gamepass. Échelle Speed ou bouton du palier coupés :
--     le gamepass seul (passOnSale), mais sur le tapis seulement. Aucune offre pendant le tuto (comme avant). Coupé :
--     comme avant. « Invisible » (Config/Boosts, InCorridor) se montre à côté de zZz par la règle des boutons en situation.
--   - Vague 70 (a230, L-189 point 6) : les 4 bonus de BottomRow (FriendBoost, VipBoost, CashBoost, TrainingBoost),
--     règles et textes dans Config/Hud.BottomRow, lus dans les attributs que le serveur publie déjà (FriendBonus,
--     Pass<Clé>, CashBoostEndsAt). Visible et textes écrits seulement quand ils changent.
-- Seuls Visible, Position de TopLeftRow, Text de Price.Amount et de Cooldown sont touchés (2.2, « Libre pour
-- Ironix » ; la place de TopLeftRow est demandée par Clément, L-202), jamais un style ; les animations d'ouverture
-- (attribut Appear de Clément) sont jouées par le module d'UI commun quand Visible change.
-- HUD recréé (ResetOnSpawn) : rebranché, les connexions de l'ancien écran sont coupées.
--
-- API (client ; bancs, barre de commande en Studio) :
--   HudMenuController.GetShown() -> { [string]: boolean }   bouton en situation (Config/Boosts.Key, ou clé du gamepass
--                                                            d'un Pass.HudButton, a319) → montré
--   HudMenuController.Refresh()                              recalcule les règles tout de suite
--   HudMenuController.PlaceTopLeftRow()                      recale TopLeftRow tout de suite
--   HudMenuController.GetBonuses() -> { [nom]: { Shown, Amount, Timer } }   vague 70 : pastilles de BottomRow

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Boosts = require(Config:WaitForChild("Boosts"))
local Features = require(Config:WaitForChild("Features"))
local HudConfig = require(Config:WaitForChild("Hud"))
local Hub = require(Config:WaitForChild("Hub"))
local Monetization = require(Config:WaitForChild("Monetization"))
local ProductIds = require(Config:WaitForChild("ProductIds"))
local SkillTree = require(Config:WaitForChild("SkillTree"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Format = require(Shared:WaitForChild("Format"))
local AlertBadge = require(Shared:WaitForChild("AlertBadge"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))

type Boost = Boosts.Boost
type Pass = Monetization.Pass
type ZoneApi = { GetZone: () -> number }
type NotifyApi = { Show: (message: string, kind: string?) -> () }

local SCREEN = "UI_HUD"
local ROW = HudConfig.TopLeftRow
local REBIRTH_BUTTON = "RebirthButton"
local REBIRTHS_ATTRIBUTE: string = SkillTree.RebirthsAttribute -- RebirthService : absent = renaissance coupée
local MACHINE_ATTRIBUTE = "TrainingMachine" -- TrainingService
local TREADMILL = "Treadmill"
local PRICE_PATH = "Price.Amount"
local SPEED_BUTTON = "SpeedBoostButton" -- L-467 partie 4 : l'offre de vitesse, seule à battre
local PULSE = "Pulse" -- UIScale passager, nom lu par Shared/AlertBadge
local COOLDOWN = "Cooldown"
local IS_STUDIO = RunService:IsStudio()

local HudMenuController = {}

-- Controllers/UI/Motion, ou nil (banc, module absent).
local function motionApi(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("Motion") else nil
	if module and module:IsA("ModuleScript") then
		local ok, motion = pcall(require, module)
		if ok and type(motion) == "table" then
			return motion
		end
	end
	return nil
end

-- a290 (L-270) : signal de clic de Controllers/UI/Motion.Activated (relâché dans le bord du bouton écrasé par
-- Press = Squash compris, un seul clic par appui) ; sans Motion (banc), l'Activated de Roblox.
local function clicked(button: GuiButton): RBXScriptSignal
	local motion = motionApi()
	if motion ~= nil and type(motion.Activated) == "function" then
		return (motion :: any).Activated(button)
	end
	return button.Activated
end


local localPlayer = Players.LocalPlayer
local zones: ZoneApi? = nil
local notify: NotifyApi? = nil
local connections: { RBXScriptConnection } = {}
local boostButtons: { [string]: { GuiButton } } = {}
local passButtons: { [string]: { GuiButton } } = {} -- a319 : boutons qui vendent un gamepass (Pass.HudButton)
local cooldownLabels: { [string]: { TextLabel } } = {}
local shown: { [string]: boolean } = {}
local pulsing: { [string]: boolean } = {} -- L-467 partie 4 : bouton en train de battre
-- F-067 (Features.SpeedBoostPulseOwner) : horloge de battement posée dans le bouton (pastille AlertBadge invisible, son UIScale
-- Pulse porte les valeurs de Clément) et écoute de sa valeur ; Motion écrit l'échelle du bouton, seul propriétaire.
local pulseClocks: { [GuiObject]: { clock: GuiObject, listener: RBXScriptConnection } } = {}
local cooldownTexts: { [string]: string } = {}
local rows: { GuiObject } = {}
local rebirthButtons: { GuiObject } = {}
local rebirthShownHere: { [GuiObject]: boolean } = {} -- a273 : boutons que refreshRebirth a montrés (cachés par Clément)
local warned: { [string]: boolean } = {}

-- Vague 70 (a230) : pastilles de BottomRow, par nom (Config/Hud.BottomRow), et ce qui y est écrit.
local BONUS = HudConfig.BottomRow
local BONUS_KEYS = { BONUS.Friend, BONUS.Vip, BONUS.Cash, BONUS.Training }
local PASS_PREFIX = "Pass" -- MonetizationService : attribut Pass<Clé> du Player
local PASS_KNOWN_PREFIX = "PassKnown" -- a319, MonetizationService : réponse de Roblox reçue pour ce gamepass
local CASH_BOOST_ATTRIBUTE = "CashBoostEndsAt" -- MonetizationService : fin du boost ×2 argent (heure serveur)
type Pill = { frame: GuiObject, amount: TextLabel?, timer: TextLabel? }
local pills: { [string]: { Pill } } = {}
local pillWritten: { [string]: { shown: boolean, amount: string, timer: string } } = {}

local function warnOnce(key: string, message: string)
	if IS_STUDIO and not warned[key] then
		warned[key] = true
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

local function buttonsNamed(root: Instance, name: string): { GuiButton }
	local list: { GuiButton } = {}
	for _, inst in Find.all(root, name) do
		if inst:IsA("GuiButton") then
			table.insert(list, inst :: GuiButton)
		end
	end
	return list
end

-- TopLeftRow (vague 63, L-202) ------------------------------------------------------------------

-- Console (L-980) : marges télé de Controllers/UI/HudDevice ; (0, 0) ailleurs ou sans lui (banc).
local function tvMargin(): Vector2
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("HudDevice") else nil
	if module and module:IsA("ModuleScript") then
		local ok, api = pcall(require, module)
		if ok and type(api) == "table" and type((api :: any).TvMargin) == "function" then
			return (api :: any).TvMargin()
		end
	end
	return Vector2.new(0, 0)
end

-- Cale `row` sur la place libre de la barre de Roblox (GuiService.TopbarInset, en px de l'écran entier) :
-- bord gauche à Min.X + Gap, centre vertical au milieu de la barre. Position est écrite en px dans le
-- repère du parent (sa place à l'écran est retirée), en tenant compte de l'AnchorPoint de Clément.
local function placeRow(row: GuiObject, guiService: GuiService)
	local inset = guiService.TopbarInset
	if inset.Max.Y - inset.Min.Y <= 0 then
		return -- pas de barre de Roblox : la place de Clément tient
	end
	local parent = row.Parent
	local origin = if parent and parent:IsA("GuiBase2d") then (parent :: GuiBase2d).AbsolutePosition else Vector2.new(0, 0)
	-- fusion57 (vu en Play) : sous un ScreenGui qui garde la place de la barre (IgnoreGuiInset = false, cas d'UI_HUD),
	-- AbsolutePosition part du bas de la barre ; TopbarInset est en px de l'écran entier : on ajoute ce décalage.
	local screenGui: Instance? = parent
	while screenGui and not screenGui:IsA("ScreenGui") do
		screenGui = screenGui.Parent
	end
	if screenGui and not (screenGui :: ScreenGui).IgnoreGuiInset then
		origin += guiService:GetGuiInset()
	end
	local size = row.AbsoluteSize
	local anchor = row.AnchorPoint
	local tv = tvMargin()
	local left = math.max(inset.Min.X + ROW.Gap, tv.X)
	local top = (inset.Min.Y + inset.Max.Y) / 2 - size.Y / 2
	if tv.Y > 0 then
		top = math.max(top, tv.Y) -- hors console, une rangée plus haute que la barre reste centrée (elle peut dépasser en haut)
	end
	local position = UDim2.fromOffset(
		math.round(left + anchor.X * size.X - origin.X),
		math.round(top + anchor.Y * size.Y - origin.Y)
	)
	if row.Position ~= position then
		row.Position = position
	end
end

function HudMenuController.PlaceTopLeftRow()
	if #rows == 0 then
		return
	end
	local guiService = game:GetService("GuiService")
	for _, row in rows do
		if row.Parent ~= nil then
			placeRow(row, guiService)
		end
	end
end

-- RebirthButton : montré quand la renaissance est ouverte (attribut Rebirths). a273 : recaché quand elle se referme,
-- seulement s'il a été montré ici (un bouton laissé visible par Clément, aperçu L-071, n'est jamais caché).
local function refreshRebirth()
	local open = type(localPlayer:GetAttribute(REBIRTHS_ATTRIBUTE)) == "number"
	for _, button in rebirthButtons do
		if open and not button.Visible then
			button.Visible = true
			rebirthShownHere[button] = true
		elseif not open and rebirthShownHere[button] then
			button.Visible = false
			rebirthShownHere[button] = nil
		end
	end
end

-- Boutons en situation ----------------------------------------------------------------------------

-- Heure serveur de fin de recharge de `boost`, ou nil.
local function cooldownEndsAt(boost: Boost): number?
	local name = boost.CooldownAttribute
	if name == nil then
		return nil
	end
	local holder: Instance = if boost.CooldownHolder == "Player" then localPlayer else Workspace
	local value = holder:GetAttribute(name)
	return if type(value) == "number" and value == value then value else nil
end

-- « 4:12 » ; vague 70 : « 1:04:12 » à partir d'une heure (boost ×2 argent du pack de départ).
local function clockText(seconds: number): string
	local s = math.max(0, math.ceil(seconds - 1e-6))
	if s >= 3600 then
		return string.format("%d:%02d:%02d", s // 3600, (s // 60) % 60, s % 60)
	end
	return string.format("%d:%02d", s // 60, s % 60)
end

-- Bonus de BottomRow (vague 70, a230, L-189 point 6) --------------------------------------------------

local function hasPass(key: string): boolean
	return localPlayer:GetAttribute(PASS_PREFIX .. key) == true
end

-- Bonus `key` (nom de sa pastille) : montré, texte d'Amount, texte de Timer (« » sans temps restant).
local function bonusState(key: string, now: number): (boolean, string, string)
	if key == BONUS.Friend then
		local raw = localPlayer:GetAttribute(Hub.FriendBonus.BonusAttribute)
		local bonus = if type(raw) == "number" and raw == raw then math.max(raw, 0) else 0
		return bonus > 0 or BONUS.FriendAtZero, string.format(BONUS.FriendText, math.round(bonus * 100)), ""
	elseif key == BONUS.Vip then
		return hasPass("VIP"), BONUS.VipText, ""
	elseif key == BONUS.Cash then
		local endsAt = localPlayer:GetAttribute(CASH_BOOST_ATTRIBUTE)
		local left = if type(endsAt) == "number" and endsAt == endsAt then endsAt - now else 0
		-- L-807 (Features.CashTiers) : le plus haut palier possédé de l'échelle ×2 → ×16 Cash, comme le serveur
		-- (Monetization.CashMultiplier) ; coupé : ×2 Cash seul, comme avant.
		local multiplier = Monetization.CashMultiplier(hasPass)
		if left > 0 then
			multiplier *= Monetization.CashBoost.Multiplier
		end
		return multiplier > 1, string.format(BONUS.MultiplierText, multiplier), if left > 0 then clockText(left) else ""
	end
	-- a319 : mêmes gains du tapis (× 4 avec les deux). a485 (L-351 question 2) : avec Monetization.TrainingLadder
	-- (Features.TrainingX4), « x4 » avec ×4 Training, « x2 » avec ×2 Speed seul, « x4 » avec les deux (le plus fort) :
	-- le calcul du serveur (Monetization.TrainingMultiplier). L-547, L-644 (Features.TrainingTiers) : le plus haut palier
	-- de l'échelle Speed possédé, seul (« x64 » avec ×64 et ×2 Speed).
	local multiplier = Monetization.TrainingMultiplier(hasPass)
	return multiplier > 1, string.format(BONUS.MultiplierText, multiplier), ""
end

-- Chef code (07/12) : achats Robux fermés MAINTENANT (Monetization.PurchasesBlocked : jeu TEST, séance V1 candidate du
-- jeu DEV publié, ou client du jeu DEV publié qui n'a pas encore reçu l'état du serveur). Lu à chaque appel, jamais
-- gardé : un bouton de gamepass reste caché et un boost dit « Soon », comme avec un Id à 0, puis ils reviennent seuls.
local function purchasesOff(): boolean
	local blockedNow: (() -> (boolean, string?))? = (Monetization :: any).PurchasesBlocked
	return blockedNow ~= nil and blockedNow() == true
end

-- L-644 (Clément, 07/12 ; Features.TrainingTiers, Monetization.IsTrainingTier) : seul le plus haut palier de l'échelle
-- Speed compte. Un palier sous le plus haut possédé n'apporterait rien (« Included » de la vue des paliers, L-617) : son
-- bouton du HUD (x2 SPEED, DoubleSpeed) reste caché, par exemple avec ×4 ou ×8 possédé. Coupé : jamais, comme avant.
local function includedTier(pass: Pass): boolean
	if not Monetization.IsTrainingTier(pass.Key) then
		return false
	end
	local value = pass.Multiplier
	return type(value) == "number" and Monetization.TrainingMultiplier(hasPass) > value
end

-- a319 (L-303) : le bouton du HUD de `pass` peut le proposer : boutique ouverte, pass codé et créé dans ce jeu,
-- réponse de Roblox reçue par le serveur, pas possédé. 07/12 : et achats pas fermés (purchasesOff). L-644 : et pas sous
-- le plus haut palier possédé de l'échelle Speed (includedTier).
local function passOnSale(pass: Pass): boolean
	-- L-821 : pas d'offre payante pendant le tuto (Features.TutorialNoPaidOffers) ; elle revient à la fin du tuto.
	if Monetization.TutorialNoPaidOffers(localPlayer) then
		return false
	end
	return Features.RobuxShop == true
		and pass.Ready
		and pass.Id > 0
		and localPlayer:GetAttribute(PASS_KNOWN_PREFIX .. pass.Key) == true
		and not hasPass(pass.Key)
		and not purchasesOff()
		and not includedTier(pass)
end

-- L-835 : Features.OffersUnderDisplay (PROD) ou ...Dev (DEV, TEST, LAB seulement).
local function underDisplay(): boolean
	return Features.OffersUnderDisplay == true or (Features.OffersUnderDisplayDev == true and ProductIds.IsDev == true)
end

-- L-467 partie 4 : Features.TreadmillSpeedOffer (PROD) ou ...Dev (DEV, TEST, LAB seulement).
local function speedPulse(): boolean
	return Features.TreadmillSpeedOffer == true or (Features.TreadmillSpeedOfferDev == true and ProductIds.IsDev == true)
end

-- F-067 : Features.SpeedBoostPulseOwner (PROD) ou ...Dev (DEV, TEST, LAB seulement).
local function pulseOwner(): boolean
	return Features.SpeedBoostPulseOwner == true or (Features.SpeedBoostPulseOwnerDev == true and ProductIds.IsDev == true)
end

-- F-067 : le bouton bat par Motion (Motion.Pulse), et non par un second UIScale posé dans le bouton.
local function pulseThroughMotion(button: GuiObject, on: boolean)
	local motion = motionApi()
	local existing = pulseClocks[button]
	if on then
		if existing ~= nil or motion == nil or type(motion.Pulse) ~= "function" then
			return
		end
		local clock = Instance.new("Frame")
		clock.Name = "PulseClock"
		clock.BackgroundTransparency = 1
		clock.Size = UDim2.fromOffset(0, 0)
		clock.Active = false
		local scale = Instance.new("UIScale")
		scale.Name = PULSE
		scale.Parent = clock
		clock.Parent = button
		pulseClocks[button] = {
			clock = clock,
			listener = scale:GetPropertyChangedSignal("Scale"):Connect(function()
				(motion :: any).Pulse(button, scale.Scale)
			end),
		}
		AlertBadge.Set(clock, true)
	elseif existing ~= nil then
		pulseClocks[button] = nil
		existing.listener:Disconnect()
		AlertBadge.Set(existing.clock, false)
		existing.clock:Destroy()
		if motion ~= nil and type(motion.PulseEnd) == "function" then
			(motion :: any).PulseEnd(button)
		end
	end
end

-- L-835 : offre du palier suivant montrée sous Display (clé du gamepass), écrite dans le bouton.
local hudOfferKey: string? = nil
local hudTexts: { [string]: string } = {}

local function tierApi(): any
	return sibling("TreadmillTierButtonController")
end

local function onPass(pass: Pass)
	if underDisplay() then
		local tier = tierApi()
		local key = hudOfferKey
		if tier and tier.TierEnabled() then
			if key then
				tier.BuyOffer(key)
			end
			return
		end
	end
	if passOnSale(pass) then
		game:GetService("MarketplaceService"):PromptGamePassPurchase(localPlayer, pass.Id)
	end
end

-- Lot G du 16/12 (L-929 point 2, Features.HudFixes1612) : les bonus sont montrés par EventPillsController (HudMenuController.
-- BonusList) ; les pastilles de Clément dans UI_HUD restent cachées. Coupé : comme avant.
local function pillsMoved(): boolean
	local ok, on = pcall(LiveFeatures.On, "HudFixes1612")
	return ok and on == true
end

local function refreshBonuses(now: number)
	local moved = pillsMoved()
	for key, list in pills do
		local shownNow, amount, timer = bonusState(key, now)
		if moved then
			shownNow = false
		end
		local written = pillWritten[key]
		if written == nil then
			written = { shown = not shownNow, amount = "", timer = "" }
			pillWritten[key] = written
		end
		for _, pill in list do
			if written.shown ~= shownNow then
				pill.frame.Visible = shownNow
			end
			local amountLabel = pill.amount
			if amountLabel and written.amount ~= amount then
				amountLabel.Text = amount
			end
			local timerLabel = pill.timer
			if timerLabel and written.timer ~= timer then
				timerLabel.Text = timer
				timerLabel.Visible = timer ~= ""
			end
		end
		written.shown = shownNow
		written.amount = amount
		written.timer = timer
	end
end

local function ruleHolds(boost: Boost): boolean
	if boost.ShowWhen == "OnTreadmill" then
		return localPlayer:GetAttribute(MACHINE_ATTRIBUTE) == TREADMILL
	elseif boost.ShowWhen == "InCorridor" then
		local api = zones
		if api == nil then
			return false
		end
		local ok, zone = pcall(api.GetZone)
		return ok and type(zone) == "number" and zone >= (boost.MinZone or 1)
	end
	return false
end

-- L-770 g (12/12) : Features.BoostButtonReadyOnly (PROD) ou ...Dev (DEV, TEST, LAB seulement).
local function boostReadyOnly(): boolean
	return Features.BoostButtonReadyOnly == true or (Features.BoostButtonReadyOnlyDev == true and ProductIds.IsDev == true)
end

local function refresh()
	local now = Workspace:GetServerTimeNow()
	for _, boost in Boosts.List do
		local key = boost.Key
		-- L-770 g : un bouton dont l'effet n'est pas prêt (Ready faux ou Id ≤ 0) reste caché même quand sa règle est vraie.
		local on = ruleHolds(boost)
		if on and boostReadyOnly() and not (boost.Ready and boost.Id > 0) then
			on = false
		end
		-- L-821 : pas d'offre payante pendant le tuto (Features.TutorialNoPaidOffers).
		if on and Monetization.TutorialNoPaidOffers(localPlayer) then
			on = false
		end
		local buttons: { GuiButton } = boostButtons[key] or {}
		local labels: { TextLabel } = cooldownLabels[key] or {}
		if shown[key] ~= on then
			shown[key] = on
			for _, button in buttons do
				button.Visible = on
			end
		end
		local endsAt = cooldownEndsAt(boost)
		local text = if endsAt and endsAt > now then clockText(endsAt - now) else ""
		if cooldownTexts[key] ~= text then
			cooldownTexts[key] = text
			for _, label in labels do
				label.Text = text
				label.Visible = text ~= ""
			end
		end
	end
	for key, buttons in passButtons do
		local pass = Monetization.PassByKey[key]
		local on = pass ~= nil and passOnSale(pass)
		if underDisplay() then
			-- L-835 : seulement sur le tapis ; avec l'échelle Speed, le palier suivant (même un autre pass que celui du
			-- bouton : ×4 une fois ×2 possédé) et ses textes.
			local onTreadmill = localPlayer:GetAttribute(MACHINE_ATTRIBUTE) == TREADMILL
			local tier = if onTreadmill then tierApi() else nil
			if tier and tier.TierEnabled() then
				local offer: { Key: string, Label: string, Price: string }? = tier.HudOffer()
				on = offer ~= nil
				hudOfferKey = if offer then offer.Key :: string else nil
				if offer then
					local texts: { [string]: string } = { Label = offer.Label, LabelShadow = offer.Label, ["Price.Amount"] = offer.Price }
					for path, text in texts do
						local id = key .. path
						if hudTexts[id] ~= text then
							hudTexts[id] = text
							for _, button in buttons do
								local label = Find.path(button, path)
								if label and label:IsA("TextLabel") then
									label.Text = text
								end
							end
						end
					end
				end
			else
				on = on and onTreadmill
			end
		end
		if not on then
			hudOfferKey = nil
		end
		-- L-467 partie 4 : SpeedBoostButton bat (1 → 1,15 → 1 en 0,8 s, comme une pastille « ! ») tant qu'il est montré sur
		-- le tapis ; AlertBadge pose Visible, remis à `on` quand le battement s'arrête alors que le bouton reste montré.
		local wantPulse = on
			and speedPulse()
			and Monetization.PassByKey[key] ~= nil
			and Monetization.PassByKey[key].HudButton == SPEED_BUTTON
			and localPlayer:GetAttribute(MACHINE_ATTRIBUTE) == TREADMILL
		if (pulsing[key] == true) ~= wantPulse then
			pulsing[key] = wantPulse
			for _, button in buttons do
				if wantPulse then
					if pulseOwner() then
						pulseThroughMotion(button, true) -- F-067 : le battement passe par Motion, le bouton n'a pas de Pulse à lui
					elseif button:FindFirstChild(PULSE) == nil then
						local scale = Instance.new("UIScale")
						scale.Name = PULSE
						scale.Parent = button
					end
					AlertBadge.Set(button, true)
				else
					if pulseOwner() then
						pulseThroughMotion(button, false)
					end
					AlertBadge.Set(button, false)
					button.Visible = on
				end
			end
		end
		if shown[key] ~= on then
			shown[key] = on
			for _, button in buttons do
				button.Visible = on
			end
		end
	end
	refreshBonuses(now)
end

local function onBoost(boost: Boost)
	local endsAt = cooldownEndsAt(boost)
	local now = Workspace:GetServerTimeNow()
	local api = notify
	if endsAt and endsAt > now then
		if api then
			api.Show(`Ready in {clockText(endsAt - now)}`, "Alert")
		end
		return
	end
	-- Aucun achat tant que l'effet n'est pas codé côté serveur (Ready) et que la boutique Robux est coupée ; 07/12 : ni
	-- tant que les achats sont fermés (purchasesOff).
	if not purchasesOff() and Features.RobuxShop and boost.Ready and boost.Id > 0 then
		game:GetService("MarketplaceService"):PromptProductPurchase(localPlayer, boost.Id)
		return
	end
	if api then
		api.Show(Boosts.SoonText)
	end
end

local function openDisplayed()
	local api = sibling("DisplayedController")
	local open = if api then (api.Toggle or api.Open) else nil
	if type(open) ~= "function" then
		warnOnce("displayed", "[HUD] DisplayedController.Toggle (ou Open) absent : DisplayedButton n'ouvre rien")
		return
	end
	local ok, err = pcall(open)
	if not ok then
		warnOnce("displayedError", `[HUD] DisplayedController : {err}`)
	end
end

-- Écran -------------------------------------------------------------------------------------------

local function connect(signal: RBXScriptSignal, callback: (...any) -> ())
	table.insert(connections, signal:Connect(callback))
end

local function bind(gui: ScreenGui)
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)

	-- Vague 63 : TopLeftRow calé sur la barre de Roblox (attribut de Clément), petites icônes cherchées par leurs
	-- contrôleurs ; RebirthButton montré si la renaissance est ouverte.
	rows = {}
	for _, inst in Find.all(gui, ROW.Frame) do
		if inst:IsA("GuiObject") and inst:GetAttribute(ROW.Attribute) == true then
			table.insert(rows, inst :: GuiObject)
		end
	end
	if #rows > 0 then
		local guiService = game:GetService("GuiService")
		connect(guiService:GetPropertyChangedSignal("TopbarInset"), HudMenuController.PlaceTopLeftRow)
		for _, row in rows do
			connect(row:GetPropertyChangedSignal("AbsoluteSize"), HudMenuController.PlaceTopLeftRow)
			local parent = row.Parent
			if parent and parent:IsA("GuiBase2d") then
				connect(parent:GetPropertyChangedSignal("AbsolutePosition"), HudMenuController.PlaceTopLeftRow)
			end
		end
		HudMenuController.PlaceTopLeftRow()
	end
	rebirthButtons = {}
	rebirthShownHere = {}
	for _, inst in Find.all(gui, REBIRTH_BUTTON) do
		if inst:IsA("GuiObject") then
			table.insert(rebirthButtons, inst :: GuiObject)
		end
	end
	refreshRebirth()

	for _, button in buttonsNamed(gui, "DisplayedButton") do
		connect(clicked(button), openDisplayed)
	end

	boostButtons = {}
	cooldownLabels = {}
	shown = {}
	cooldownTexts = {}
	for _, boost in Boosts.List do
		local buttons = buttonsNamed(gui, boost.Button)
		local labels: { TextLabel } = {}
		boostButtons[boost.Key] = buttons
		cooldownLabels[boost.Key] = labels
		for _, button in buttons do
			button.Visible = false -- montré par sa règle (refresh)
			local price = Find.path(button, PRICE_PATH)
			if price and price:IsA("TextLabel") then
				price.Text = Format.short(boost.Price)
			end
			local cooldown = Find.path(button, COOLDOWN)
			if cooldown and cooldown:IsA("TextLabel") then
				cooldown.Visible = false
				table.insert(labels, cooldown :: TextLabel)
			end
			connect(clicked(button), function()
				onBoost(boost)
			end)
		end
	end
	-- a319 : boutons qui vendent un gamepass (SpeedBoostButton → DoubleSpeed), cachés jusqu'à refresh.
	passButtons = {}
	pulsing = {}
	for button in pulseClocks do
		pulseThroughMotion(button, false)
	end
	for _, pass in Monetization.Passes do
		local name = pass.HudButton
		if name then
			local buttons = buttonsNamed(gui, name)
			passButtons[pass.Key] = buttons
			for _, button in buttons do
				button.Visible = false
				local price = Find.path(button, PRICE_PATH)
				if price and price:IsA("TextLabel") then
					price.Text = Format.short(pass.Price)
				end
				connect(clicked(button), function()
					onPass(pass)
				end)
			end
		end
	end

	-- Vague 70 (L-189 point 6) : pastilles de BottomRow (absentes : rien).
	pills = {}
	pillWritten = {}
	for _, key in BONUS_KEYS do
		local list: { Pill } = {}
		for _, inst in Find.all(gui, key) do
			if inst:IsA("GuiObject") then
				local amount = Find.path(inst, BONUS.Amount)
				local timer = Find.path(inst, BONUS.Timer)
				local amountLabel: TextLabel? = if amount and amount:IsA("TextLabel") then amount :: TextLabel else nil
				local timerLabel: TextLabel? = if timer and timer:IsA("TextLabel") then timer :: TextLabel else nil
				if timerLabel then
					timerLabel.Visible = false
				end
				table.insert(list, { frame = inst :: GuiObject, amount = amountLabel, timer = timerLabel })
			end
		end
		if #list > 0 then
			pills[key] = list
		end
	end
	refresh()
end

-- Lot G (L-929 point 2) : les bonus de BottomRow à montrer (Friend, Vip, Cash, Training), dans cet ordre.
-- Amount : « ×2 », « +0% » ; Seconds : temps restant du boost ×2 argent (nil sans durée) ; Image : l'icône de la
-- pastille de Clément dans UI_HUD si elle en a une. Vide tant que HudFixes1612 est coupé.
function HudMenuController.BonusList(now: number): { { Key: string, Amount: string, Seconds: number?, Image: string? } }
	local list = {}
	if not pillsMoved() then
		return list
	end
	local names: { [string]: string } = { Friend = BONUS.Friend, Vip = BONUS.Vip, Cash = BONUS.Cash, Training = BONUS.Training }
	for _, id in { "Friend", "Vip", "Cash", "Training" } do
		local shownNow, amount, timer = bonusState(names[id], now)
		if shownNow then
			local image: string? = nil
			local own = pills[names[id]]
			if own and own[1] then
				for _, descendant in own[1].frame:GetDescendants() do
					if image == nil and descendant:IsA("ImageLabel") and descendant.Image ~= "" then
						image = descendant.Image
					end
				end
			end
			local seconds: number? = nil
			if timer ~= "" and id == "Cash" then
				local endsAt = localPlayer:GetAttribute(CASH_BOOST_ATTRIBUTE)
				seconds = if type(endsAt) == "number" then endsAt - now else nil
			end
			table.insert(list, { Key = id, Amount = amount, Seconds = seconds, Image = image })
		end
	end
	return list
end

function HudMenuController.GetShown(): { [string]: boolean }
	return table.clone(shown)
end

-- Vague 70 : ce qui est écrit dans chaque pastille de BottomRow présente (nom → Shown, Amount, Timer).
function HudMenuController.GetBonuses(): { [string]: { Shown: boolean, Amount: string, Timer: string } }
	local result = {}
	for key, written in pillWritten do
		result[key] = { Shown = written.shown, Amount = written.amount, Timer = written.timer }
	end
	return result
end

function HudMenuController.Refresh()
	refresh()
end

function HudMenuController.Start()
	zones = sibling("ZoneGateController")
	notify = sibling("NotifyController")
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed >= HudConfig.Refresh then
			elapsed = 0
			refresh()
		end
	end)
	localPlayer:GetAttributeChangedSignal(REBIRTHS_ATTRIBUTE):Connect(refreshRebirth)
	-- a319 : bouton d'un gamepass recalculé dès que le serveur publie la réponse de Roblox ou un achat.
	for _, pass in Monetization.Passes do
		if pass.HudButton then
			localPlayer:GetAttributeChangedSignal(PASS_PREFIX .. pass.Key):Connect(refresh)
			localPlayer:GetAttributeChangedSignal(PASS_KNOWN_PREFIX .. pass.Key):Connect(refresh)
		end
	end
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
end

return HudMenuController

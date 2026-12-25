--!strict
-- RewardsController (DEV-101, client) : écran des récompenses UI_Rewards de Clément (L-057 ; Partie 2,
-- section 3.3 ; règles : Config/Rewards ; serveur : RewardService). Onglets Daily (calendrier de 7 jours)
-- et Playtime (paliers de temps de jeu du jour) ; coffre hebdomadaire (a166, MAJ 1) dans des éléments
-- facultatifs, sans onglet.
--
-- Rôle :
--   - UI_HUD.RewardsButton ouvre l'écran (un 2e appui le ferme) ; CloseButton le ferme. Ouverture et
--     fermeture par UI/Motion ; l'écran est du groupe « Menu » (attribut ScreenGroup de Clément) : en
--     ouvrir un autre le ferme (Motion.SetCloser), et inversement ;
--   - RewardsAlert (pastille rouge dans RewardsButton) visible quand une récompense attend : le jour
--     d'aujourd'hui pas encore réclamé, ou un palier de temps de jeu atteint et pas réclamé ; vague 34
--     (L-127 point 3) : pastilles « ! » de UI/AlertBadge, qui fait battre leur UIScale Pulse tant qu'elles
--     sont visibles : RewardsAlert, Tabs.DailyTab.TabAlert (le jour pas réclamé) et Tabs.PlaytimeTab.TabAlert
--     (un palier atteint et pas réclamé). Elles s'éteignent quand la récompense est réclamée ;
--   - onglets Tabs.DailyTab et Tabs.PlaytimeTab : la page DailyPage ou PlaytimePage visible, l'image
--     Selected visible sur l'onglet choisi seulement. À la première ouverture, Daily ; ensuite, le dernier
--     onglet choisi ;
--   - Daily : Streak.Day1 à Day7, Today visible sur le jour d'aujourd'hui seulement, Claimed visible sur
--     les jours déjà réclamés de ce cycle (avant aujourd'hui, et aujourd'hui une fois réclamé). Les textes
--     de Clément (DayLabel, RewardName) ne sont pas touchés. DailyClaimButton : envoie ClaimDaily quand le
--     jour n'est pas réclamé ; ClaimLabel « CLAIM » (le texte de Clément), puis « CLAIMED » (un clic ne
--     fait alors rien) ;
--     L-549 (Features.RewardsRealGain / RewardsRealGainDev) : RewardName de chaque jour dit le vrai gain : jour d'argent,
--     la somme posée par RewardService (attribut RewardDayCash<N>, son calcul du versement), « $12.4K », suivie écran
--     ouvert ; boost « ×2 Cash 15m » (Rewards.Texts.DayBoost) ; une boîte garde le texte de Clément. DailyPage.StreakLine
--     (facultatif) : « Day 7 in N days! », N = 7 − jours déjà pris, cachée le jour 7. Coupé : textes et visibilité de
--     Clément, comme avant ;
--     L-577 (Features.RewardsV2 / RewardsV2Dev : Config/Rewards.Daily = DailyV2) : un jour d'arme (Kind « Tool », J5) écrit
--     toujours le nom de l'arme (Config/Tools DisplayName, Rewards.Texts.DayTool) dans son RewardName, RewardsRealGain
--     allumé ou non ; coupé, aucun jour d'arme : rien ne change ;
--     L-738 (Features.DailyJ2J7 / DailyJ2J7Dev) : de même, J2 et J7 (colis de zone Zone3 et LegendaryAnyZone) écrivent
--     leur texte court Rewards.Texts.DayZoneBox (« Zone 3 Box », « Legendary Box ») dans leur RewardName ; l'image du jour
--     reste celle de Clément ;
--   - Playtime : une ligne par palier de Config/Rewards.Playtime, clonée depuis List.Template et nommée
--     Tier_<minutes> (LayoutOrder = rang). RewardName « Gift at 5 min » (le format du Template de
--     Clément), Icon gardée telle quelle ; si la ligne d'exemple Preview_<rang> de Clément existe, son
--     texte RewardName et l'image de son Icon sont repris pour ce palier, puis les Preview_* sont retirées
--     de la copie du joueur (comme NotifyController). Par ligne : pas atteint → Timer = temps restant
--     (« 12:34 », « 1:02:03 »), ClaimButton et Claimed cachés ; atteint → Timer « Ready! », ClaimButton
--     visible (envoie ClaimPlaytime(minutes)) ; réclamé → Timer « CLAIMED », Claimed visible, ClaimButton
--     caché.
--     a303 (21/11, demande de Cantin) : chaque ligne dit son gain, d'après Config/Rewards.Playtime et les textes de
--     Rewards.Texts : RewardDesc (TextLabel facultatif du Template) « $1.2K cash » (argent : revenu répliqué, attribut
--     Income du Player, × minutes, au moins MinCashPerMinute, comme RewardService ; sans Income : « 2 min of cash »),
--     « ×2 Cash for 10 min », a309 : « Box from your best zone », « Rare box from the next zone » (Texts.ZoneBox) ;
--     sans RewardDesc, le gain va dans RewardName : « 5 min: $1.2K cash »
--     (le texte d'une Preview n'est alors pas repris). RewardIcon (ImageLabel facultatif) : image du Decal
--     Rewards.Texts.Icons[Kind] (UI_Icon_Reward_Cash, _Box, _Boost) sous ReplicatedStorage/Assets, montrée seulement si
--     les deux existent (sinon RewardIcon caché). Le montant se met à jour écran ouvert ; le serveur reste maître.
--   - coffre hebdomadaire (a166, noms proposés à Clément, tous facultatifs) : cadre WeeklyChest, caché tant
--     que le serveur n'envoie pas l'état du coffre (Features.WeeklyChest coupé), sinon laissé comme Clément
--     l'a posé ; WeeklyChest.Progress « 3/5 » ; WeeklyChest.WeekDays.Day1 à Day5, leur Done visible pour
--     chaque jour compté ; WeeklyChest.WeeklyClaimButton (et son ClaimLabel) : envoie ClaimWeekly quand
--     le coffre est prêt, texte de Clément (« CLAIM »), « LOCKED » avant 5 jours, « CLAIMED » après.
--     RewardsAlert s'allume aussi quand le coffre est prêt, seulement si l'écran a un WeeklyClaimButton (vague 80,
--     a267 : coffre allumé avant la livraison de Clément, pas de pastille qu'aucun bouton n'éteint).
--   - Clément 14/12 (Features.FreeGiftAutoOpen / …Dev) : la page Free Gift s'ouvre seule après Rewards.GroupGift.
--     AutoOpenSeconds s de jeu dans la séance, une fois (règle : Shared/FreeGiftAutoOpen ; voir autoOpenGift).
--   - L-904 (Daily v22, Temps de jeu v23 de Clément), éléments facultatifs :
--     Features.RewardCashSpeed : case d'argent (Kind « Cash ») : RewardName (Daily) ou RewardDesc (Playtime) « N min cash »,
--     RewardSpeed « +N min speed » (mêmes minutes, Rewards.Texts) et SpeedIcon visibles ; autre case : RewardSpeed et SpeedIcon
--     cachés. La Vitesse elle-même est décidée par RewardService ;
--     Features.DailyDragonEgg : jour d'objet (Kind « Item », J7) : RewardName = nom de l'objet, RewardValue = « $X/s »
--     (Formulas.ItemIncome), Icon = son image (OBJ3D_ ou ICON_ de l'objet) ;
--     Features.RewardsCardsV23 : contour du jour courant Streak.Today_DayN (frère de DayN) s'il existe, sinon DayN.Today ; cases
--     du temps de jeu : Today_Preview_<rang> (frère de la case) visible sur la case prête, RewardName « READY! » sur la case prête
--     (RewardDesc présent), un toucher sur la case la réclame (comme ClaimButton), objet fixe : nom dans RewardDesc et « $X/s »
--     dans RewardValue (si la case a RewardValue).
--   - Cantin 16/12 (Features.RewardsTextShadow / …Dev) : un texte écrit par le code l'est aussi dans son ombre F2R_Shadow_<Nom>
--     (écran v16), qui suit aussi sa visibilité ; un jour (RewardName) ou une case du temps de jeu (RewardDesc) aux mêmes mots que
--     Clément garde son texte (setTextKeep) ; Free Gift neutre (ni
--     CLAIM ni ClaimedPill) tant que GroupGiftClaimed n'est pas posé par le serveur.
-- État lu sur les attributs du Player posés par RewardService (Config/Rewards.Attributes) : jour du
-- calendrier, réclamé aujourd'hui, heure serveur du temps de jeu à 0 (le client compte
-- GetServerTimeNow() − RewardPlayStart), paliers réclamés. Le client ne décide rien : il demande.
-- Seuls sont touchés (2.2, « Libre pour Ironix ») : Enabled de l'écran, les textes, la visibilité, les
-- lignes clonées (nom, ordre) et l'image de leur Icon reprise d'une Preview (a303 : et celle de RewardIcon) ; jamais une couleur, une
-- taille ni une position de Clément. Écran recréé (ResetOnSpawn) : rebranché, fermé.
--
-- API (client) :
--   RewardsController.Open()  ouvre l'écran s'il est fermé (zone du cadeau du hub, HubController)
--   RewardsController.GetState() -> { Open, Tab, Day, DailyClaimed, PlaySeconds, Pending, WeeklyDays?, WeeklyReady, GiftClaimed, GiftReady, GiftLuckLeft }
--       Pour un test (banc, barre de commande en Studio).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Rewards = require(Config:WaitForChild("Rewards"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Icons = require(Shared:WaitForChild("Contract"):WaitForChild("Icons")) -- L-862 : ICON_<ItemId> de l'objet fixe
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))
local AlertBadge = require(Shared:WaitForChild("AlertBadge"))
local Gamepad = require(Shared:WaitForChild("Gamepad")) -- Cantin 18/12 (GamepadSupport) : onglets cadres à la manette
local Format = require(Shared:WaitForChild("Format"))
local Rarities = require(Config:WaitForChild("Rarities"))
local Items = require(Config:WaitForChild("Items")) -- L-788 : nom et revenu de l'objet fixe (Kind « Item »)
local Formulas = require(Config:WaitForChild("Formulas"))
local ZoneBoxOdds = require(Shared:WaitForChild("ZoneBoxOdds")) -- Cantin 12/12 : zone du tirage des cases Rare et Épique
local Tools = require(Config:WaitForChild("Tools")) -- L-577 : nom de l'arme d'un jour d'arme (Kind « Tool »)
local Hub = require(Config:WaitForChild("Hub")) -- L-843 point 2 : tag RewardsZone, ExitMargin
local HubZone = require(Shared:WaitForChild("HubZone")) -- L-843 point 2 : même boîte que HubController
-- Clément 14/12 : Free Gift ouverte seule (voir autoOpenGift). Module absent ou en erreur (bancs à liste de modules fixe) :
-- jamais ouverte seule.
local FreeGiftAutoOpen: any = (function(): any
	local module = Shared:FindFirstChild("FreeGiftAutoOpen")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- L-467 (8) : file des offres ouvertes seules (voir autoOpenGift) ; absent ou en erreur : comme avant.
local AutoOffer: any = (function(): any
	local module = Shared:FindFirstChild("AutoOffer")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
local AUTO_OFFER_KEY = "FreeGift" -- Shared/AutoOffer.Priority
local CollectionService = game:GetService("CollectionService")

-- L-1057 (Features.MomentSounds, UI/MomentCues) : Reward_Claim quand le serveur a donné la récompense. Absent (bancs à liste de modules fixe) : comme avant.
local cues: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("MomentCues") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

type Tab = "Daily" | "Playtime" | "Gift" -- Gift : Free Gift (Cantin, 12/12, Features.GroupGiftClaim)

-- 12/12 : page Free Gift de Clément (GiftPage) et son onglet ; tout est facultatif. fallback : bouton gris du code quand
-- GiftPage est absente.
type Gift = {
	tab: GuiObject?,
	selected: GuiObject?,
	alert: GuiObject?,
	page: GuiObject?,
	rewardLabel: Instance?,
	giftIcon: Instance?, -- L-862 : GiftPage.GiftIcon
	groupName: Instance?,
	claimHint: Instance?,
	likeButton: GuiObject?,
	likedLabel: GuiObject?,
	likeCheck: GuiObject?,
	joinButton: GuiObject?,
	joinedLabel: GuiObject?,
	groupCheck: GuiObject?,
	claimButton: GuiObject?,
	disabledShade: GuiObject?,
	claimedPill: GuiObject?,
	claimFx: GuiObject?,
	fallback: TextButton?,
	-- L-884 (Features.FreeGiftSteps) : carte FAVORITE et fenêtres LikePopup / FavoritePopup de Clément (facultatives).
	favoriteButton: GuiObject?,
	favoritedLabel: GuiObject?,
	favoriteCheck: GuiObject?,
	likePopup: Popup?,
	favoritePopup: Popup?,
}

-- L-884 : une fenêtre d'étape (LikePopup, FavoritePopup) : ConfirmButton (« I LIKED IT »), puis Checking (Spinner qui
-- tourne, CheckingLabel écrit par le code) ; CancelButton (facultatif) la ferme.
type Popup = {
	frame: GuiObject,
	confirm: GuiObject,
	checking: GuiObject?,
	spinner: GuiObject?,
	label: Instance?,
	cancel: GuiObject?,
}

-- Une ligne de palier clonée.
type Row = {
	minutes: number,
	frame: GuiObject,
	timer: Instance?,
	claimButton: GuiObject?,
	claimed: GuiObject?,
	name: Instance?, -- RewardName
	desc: Instance?, -- RewardDesc (a303, facultatif)
	reward: Rewards.Reward, -- a303 : ce que donne le palier
	label: string, -- a303 : texte de RewardName quand RewardDesc existe (Preview ou « Gift at 5 min »)
	speed: Instance?, -- L-904 : RewardSpeed (facultatif)
	speedIcon: GuiObject?, -- L-904 : SpeedIcon (facultatif)
	value: Instance?, -- L-904 : RewardValue (facultatif)
	today: GuiObject?, -- L-904 : Today_Preview_<rang>, contour de la case prête (facultatif)
	nameShadow: Instance?, -- Cantin 16/12 (RewardsReadyLabel) : ombre F2R_Shadow_RewardName de la case (facultative)
}

-- Un jour du calendrier.
type DayFrame = {
	today: GuiObject?,
	claimed: GuiObject?,
	name: Instance?, -- L-549 : RewardName (facultatif)
	nameText: string, -- L-549 : son texte posé par Clément, remis tel quel interrupteur coupé
	speed: Instance?, -- L-904 : RewardSpeed (facultatif)
	speedIcon: GuiObject?, -- L-904 : SpeedIcon (facultatif)
	value: Instance?, -- L-904 : RewardValue (facultatif)
}

-- a508 (L-474) : dégradé gris d'un bouton réclamé, et l'Enabled d'origine des dégradés qu'il remplace.
type Grey = { gradient: UIGradient, enabled: boolean, others: { [UIGradient]: boolean } }

-- Écran branché.
type Screen = {
	dailyGrey: Grey?, -- a508 : DailyClaimButton…ClaimedGradient
	weeklyGrey: Grey?, -- a508 : WeeklyClaimButton…ClaimedGradient
	gui: ScreenGui,
	dailyPage: GuiObject?,
	playtimePage: GuiObject?,
	dailySelected: GuiObject?,
	playtimeSelected: GuiObject?,
	days: { DayFrame },
	claimLabel: Instance?,
	claimText: string, -- texte de ClaimLabel posé par Clément (« CLAIM »)
	rows: { Row },
	connections: { RBXScriptConnection },
	dailyAlert: GuiObject?, -- Tabs.DailyTab.TabAlert (L-127)
	playtimeAlert: GuiObject?, -- Tabs.PlaytimeTab.TabAlert (L-127)
	weekly: GuiObject?, -- WeeklyChest (a166, facultatif)
	weeklyVisible: boolean, -- Visible posé par Clément sur WeeklyChest
	weeklyProgress: Instance?,
	weeklyDays: { GuiObject? }, -- Done de WeekDays.Day1 à Day5
	weeklyLabel: Instance?,
	weeklyClaimText: string,
	weeklyButton: Instance?, -- WeeklyChest.WeeklyClaimButton (vague 80 : sans lui, pas de pastille du coffre)
	streakLine: GuiObject?, -- L-549 : DailyPage.StreakLine (facultatif)
	streakVisible: boolean, -- L-549 : Visible et texte posés par Clément, remis tels quels interrupteur coupé
	streakText: string,
	gift: Gift, -- 12/12 : Free Gift
}

local SCREEN = "UI_Rewards"
local HUD = "UI_HUD"
local HUD_BUTTON = "RewardsButton"
local HUD_ALERT = "RewardsAlert"
local TAB_ALERT = "TabAlert" -- pastille « ! » de chaque onglet (L-127)
local ROW_FORMAT = "Tier_%d" -- nom des lignes clonées (jamais « Template »)
local PREVIEW_PREFIX = "Preview_"
local SHADOW_PREFIX = "F2R_Shadow_" -- Cantin 16/12 (RewardsReadyLabel) : ombre d'un texte, faite par le convertisseur de Clément
local ATTRIBUTES = Rewards.Attributes

-- Textes, en anglais (L-036). V0 proposés, absents du doc, sauf « Ready! », « CLAIMED » et le format
-- « Gift at 5 min », repris de la maquette de Clément.
local GIFT_TEXT = "Gift at %d min"
local READY_TEXT = "Ready!"
local CLAIMED_TEXT = "CLAIMED"
local CLAIM_TEXT = "CLAIM" -- si ClaimLabel n'a pas de texte
local LOCKED_TEXT = "LOCKED" -- a166 : coffre hebdomadaire pas encore prêt ; a286 : jour bloqué avant la fin du tuto
local PROGRESS_FORMAT = "%d/%d" -- a166 : jours de connexion de la semaine
local WEEKLY = Rewards.Weekly
local TEXTS = Rewards.Texts -- a303 : gain de chaque palier
local INCOME_ATTRIBUTE = "Income" -- a303 : revenu par seconde bonus compris, posé par DisplayService (comme le HUD)
-- Décision n° 4 (13/12) : revenu des gains en minutes, sans les temporaires, posé par MonetizationService (absent coupé).
local REWARD_INCOME_ATTRIBUTE = (require(Config:WaitForChild("Monetization")) :: any).RewardIncomeAttribute
local ASSETS_FOLDER = "Assets" -- a303 : Decals des icônes de récompense, dans ReplicatedStorage
-- V0 proposé, absent du doc : cadence (s) des minuteurs et de la pastille.
local REFRESH = 0.25

local IS_STUDIO = RunService:IsStudio()

local RewardsController = {}

local localPlayer = Players.LocalPlayer
local screen: Screen? = nil
local isOpen = false
local tab: Tab = "Daily"
local net: any = nil
local reported: { [string]: boolean } = {}
local hudBound: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local alerts: { GuiObject } = {}

local function reportOnce(key: string, message: string)
	if IS_STUDIO and not reported[key] then
		reported[key] = true
		print(`[Rewards] {message}`)
	end
end

------------------------------------------------------------------------------
-- Outils
------------------------------------------------------------------------------

local function guiObject(root: Instance?, path: string): GuiObject?
	if root == nil then
		return nil
	end
	local found = Find.path(root, path)
	return if found and found:IsA("GuiObject") then found :: GuiObject else nil
end

local function textHolder(element: Instance?): Instance?
	if element == nil then
		return nil
	end
	if element:IsA("TextLabel") or element:IsA("TextButton") or element:IsA("TextBox") then
		return element
	end
	return element:FindFirstChildWhichIsA("TextLabel", true)
end

-- Cantin 16/12 (Features.RewardsTextShadow / RewardsTextShadowDev, posé plus bas au chargement) : l'ombre d'un texte suit son
-- texte et sa visibilité.
local textShadowOn = false

-- Ombre F2R_Shadow_<Nom> d'un texte (sœur, faite par le convertisseur de Clément), ou nil.
local function shadowOf(holder: Instance): Instance?
	local parent = holder.Parent
	local shadow = if parent then parent:FindFirstChild(SHADOW_PREFIX .. holder.Name) else nil
	return if shadow and shadow ~= holder and (shadow:IsA("TextLabel") or shadow:IsA("TextButton")) then shadow else nil
end

local function setText(element: Instance?, text: string)
	local holder = textHolder(element)
	if holder then
		local label = holder :: any
		if label.Text ~= text then
			label.Text = text
		end
		local shadow: any = if textShadowOn then shadowOf(holder) else nil
		if shadow and shadow.Text ~= text then
			shadow.Text = text
		end
	end
end

-- RewardsTextShadow : mêmes mots, casse et retours à la ligne mis à part (« Sledgehammer » et « Sledge\nhammer »).
local function sameWords(a: string, b: string): boolean
	return (string.gsub(string.lower(a), "%s+", "")) == (string.gsub(string.lower(b), "%s+", ""))
end

-- RewardsTextShadow : un texte qui dit déjà les mêmes mots (mise en page de Clément) n'est pas réécrit ; sinon setText.
local function setTextKeep(element: Instance?, text: string)
	local holder = textHolder(element)
	if textShadowOn and holder and sameWords((holder :: any).Text, text) then
		return
	end
	setText(element, text)
end

local function textOf(element: Instance?): string?
	local holder = textHolder(element)
	local text = if holder then (holder :: any).Text else nil
	return if type(text) == "string" and text ~= "" then text else nil
end

-- a508 (L-474 point 1, Features.RewardsClaimedGrey / RewardsClaimedGreyDev) : bouton réclamé en gris. Le UIGradient
-- ClaimedGradient de Clément (n'importe où dans le bouton, par exemple Face.ClaimedGradient) s'allume, ses UIGradient
-- voisins (même parent) s'éteignent ; pas réclamé : chacun reprend l'Enabled relevé au branchement. Rien d'autre.
local CLAIMED_GRADIENT = "ClaimedGradient"

local features = require(Config:WaitForChild("Features")) :: any

-- Jeu DEV (Config/ProductIds.IsDev) : variantes …Dev des interrupteurs. Module absent ou en erreur : non.
local isDevGame = (function(): boolean
	local module = Config:FindFirstChild("ProductIds")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, result = pcall(require, module :: any)
	return ok and type(result) == "table" and (result :: any).IsDev == true
end)()

local claimedGreyOn = features.RewardsClaimedGrey == true or (features.RewardsClaimedGreyDev == true and isDevGame)
textShadowOn = features.RewardsTextShadow == true or (features.RewardsTextShadowDev == true and isDevGame) -- Cantin 16/12

-- L-792 (Features.PlaytimePolish / PlaytimePolishDev) : page du temps de jeu polie (Timer sans « CLAIMED », barre Progress) ;
-- lu à chaque peinture.
local function polishOn(): boolean
	return features.PlaytimePolish == true or (features.PlaytimePolishDev == true and isDevGame)
end

-- L-881 point 1 (Features.RewardsUnboxTidy / RewardsUnboxTidyDev) : lu à chaque construction des cases du temps de jeu.
local function tidyOn(): boolean
	return features.RewardsUnboxTidy == true or (features.RewardsUnboxTidyDev == true and isDevGame)
end

-- L-862 (Features.RewardsIcons / RewardsIconsDev) : coches des repères pris, images des objets fixes ; lu à chaque peinture.
local function iconsOn(): boolean
	return features.RewardsIcons == true or (features.RewardsIconsDev == true and isDevGame)
end

-- Cantin 17/12 (Features.RewardsFillF2R / RewardsFillF2RDev) : écran F2R de Clément (UI_Rewards renommé), barre du temps de
-- jeu sous Progress.Fill et Progress.FillGloss (plus Progress.Track.Fill) : la barre restait à la longueur de la maquette
-- (repère 3) quel que soit le temps joué. Allumé : Fill et FillGloss vont jusqu'au centre du repère Marker_i du dernier palier
-- atteint (interpolés entre deux repères, jusqu'au bout de Track quand tout est atteint) ; hauteurs de Clément gardées.
local function fillF2ROn(): boolean
	return features.RewardsFillF2R == true or (features.RewardsFillF2RDev == true and isDevGame)
end

-- L-862 : image d'un objet du catalogue : le Decal OBJ3D_<ItemId> d'Assets/Icons s'il existe (Texture non vide), sinon
-- ICON_<ItemId> (Shared/Contract/Icons) ; nil si aucun des deux (l'image de Clément reste).
local function itemImage(itemId: string): string?
	local assets = ReplicatedStorage:FindFirstChild(ASSETS_FOLDER)
	local folder = if assets then assets:FindFirstChild(Icons.Folder[2]) else nil
	local decal = if folder then folder:FindFirstChild("OBJ3D_" .. itemId, true) else nil
	if decal ~= nil and decal:IsA("Decal") and (decal :: Decal).Texture ~= "" then
		return (decal :: Decal).Texture
	end
	return Icons.get(itemId)
end

-- L-549 (Features.RewardsRealGain / RewardsRealGainDev) : vrai gain dans DayN.RewardName et DailyPage.StreakLine ; lu à
-- chaque peinture.
local function realGainOn(): boolean
	return features.RewardsRealGain == true or (features.RewardsRealGainDev == true and isDevGame)
end

-- L-904 (Features.RewardCashSpeed / RewardCashSpeedDev) : textes « N min cash » / « +N min speed » ; lu à chaque peinture.
local function cashSpeedOn(): boolean
	return features.RewardCashSpeed == true or (features.RewardCashSpeedDev == true and isDevGame)
end

-- L-904 (Features.RewardsCardsV23 / RewardsCardsV23Dev) : contours, « READY! », toucher de la case ; lu au branchement et à
-- chaque peinture.
-- L-900 points 4 et 5 (Features.UiMatchMockups / UiMatchMockupsDev) : Timer visible sur la case prête seulement (lu à chaque
-- peinture) ; images de la page Free Gift préchargées à la liaison de l'écran. Coupé : comme avant.
local function matchOn(): boolean
	return features.UiMatchMockups == true or (features.UiMatchMockupsDev == true and isDevGame)
end

local function cardsOn(): boolean
	return features.RewardsCardsV23 == true or (features.RewardsCardsV23Dev == true and isDevGame)
end

-- Cantin 16/12 (Features.RewardsReadyLabel / RewardsReadyLabelDev ; « parfois c'est marqué READY alors qu'on ne peut pas
-- récupérer ») : le titre d'une case (row.label, écrit dans RewardName à chaque peinture) n'est jamais un texte « prête »
-- (Texts.ReadyCard, « Ready! ») relevé sur l'écran : ni celui de l'exemple de Clément (Preview_3 de l'écran v16 :
-- « READY! »), ni celui que ce contrôleur a lui-même écrit avant un 2e branchement du même écran (titre d'origine gardé par
-- case, rowLabels). Sans titre d'origine : Texts.CardLabel (« 15 MIN »). L'ombre F2R_Shadow_RewardName de la case reçoit
-- le même texte que RewardName. Lu au branchement et à chaque peinture. Coupé : comme avant.
local function readyLabelOn(): boolean
	return features.RewardsReadyLabel == true or (features.RewardsReadyLabelDev == true and isDevGame)
end

-- Titre d'origine de chaque case déjà branchée (clé faible : la case détruite s'en va).
local rowLabels: { [Instance]: string } = setmetatable({}, { __mode = "k" }) :: any

-- Texte relevé sur l'écran, ou nil s'il dit seulement que la case est prête (READY!, Ready!).
local function titleOrNil(text: string?): string?
	if text == nil then
		return nil
	end
	local plain = string.upper((string.gsub(text, "%s", "")))
	if plain == string.upper(TEXTS.ReadyCard) or plain == string.upper(READY_TEXT) then
		return nil
	end
	return text
end

-- Le dégradé gris d'un bouton et l'état d'origine de chaque dégradé qu'il remplace, ou nil.
local function greyOf(button: Instance?): Grey?
	local found = if button and claimedGreyOn then Find.path(button, CLAIMED_GRADIENT) else nil
	if found == nil or not found:IsA("UIGradient") then
		return nil
	end
	local gradient = found :: UIGradient
	local grey: Grey = { gradient = gradient, enabled = gradient.Enabled, others = {} }
	local parent = gradient.Parent
	if parent then
		for _, child in parent:GetChildren() do
			if child ~= gradient and child:IsA("UIGradient") then
				grey.others[child :: UIGradient] = (child :: UIGradient).Enabled
			end
		end
	end
	return grey
end

local function paintGrey(grey: Grey?, claimed: boolean)
	if grey == nil then
		return
	end
	local on = if claimed then true else grey.enabled
	if grey.gradient.Enabled ~= on then
		grey.gradient.Enabled = on
	end
	for other, enabled in grey.others do
		local wanted = if claimed then false else enabled
		if other.Enabled ~= wanted then
			other.Enabled = wanted
		end
	end
end

local function setVisible(element: GuiObject?, visible: boolean)
	if element and element.Visible ~= visible then
		element.Visible = visible
	end
	-- Cantin 16/12 (RewardsTextShadow) : l'ombre d'un texte suit sa visibilité (StreakLine cachée le jour 7).
	local shadow: any = if textShadowOn and element and (element:IsA("TextLabel") or element:IsA("TextButton")) then shadowOf(element) else nil
	if shadow and shadow.Visible ~= visible then
		shadow.Visible = visible
	end
end

local function isImage(inst: Instance?): boolean
	return inst ~= nil and (inst:IsA("ImageLabel") or inst:IsA("ImageButton"))
end

-- Clic sur un élément : Activated pour un bouton, sinon toucher ou clic gauche sur le cadre.
local function onClick(element: Instance?, handler: () -> ()): RBXScriptConnection?
	if element == nil then
		return nil
	end
	if element:IsA("GuiButton") then
		return Motion.Activated(element :: GuiButton):Connect(function()
			handler()
		end)
	end
	if element:IsA("GuiObject") then
		-- L-935 point 28 (Features.AlertBadgeOpens) : sa pastille « ! » (TabAlert d'un onglet cadre) clique comme lui ; coupé : rien.
		Motion.AlertClicks(element :: GuiObject, function()
			handler()
		end)
		-- Cantin 18/12 (Features.GamepadSupport) : à la manette, le cadre (onglets DailyTab, PlaytimeTab, GiftTab de Clément)
		-- se choisit et ButtonA le clique (GamepadController) ; coupé : rien.
		Gamepad.Clickable(element :: GuiObject, handler)
		return (element :: GuiObject).InputBegan:Connect(function(input: InputObject)
			local inputType = input.UserInputType
			if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch then
				handler()
			end
		end)
	end
	return nil
end

-- L-884 (Features.LikePopupButtons / …Dev, lu au branchement) : bouton d'une fenêtre d'étape (ConfirmButton, CancelButton) ET
-- tout GuiButton descendant (Pill, CrossArt : un bouton actif posé dessus reçoit le clic à la place de son parent) ; une seule
-- action par clic (deux boutons touchés en moins de 0,1 s : le second est ignoré). Coupé : le bouton seul, comme avant.
local function onClickNested(element: Instance?, keep: (RBXScriptConnection?) -> (), handler: () -> ())
	if element == nil then
		return
	end
	if not (features.LikePopupButtons == true or (features.LikePopupButtonsDev == true and isDevGame)) then
		keep(onClick(element, handler))
		return
	end
	local last = -math.huge
	local function once()
		local now = os.clock()
		if now - last < 0.1 then
			return
		end
		last = now
		handler()
	end
	keep(onClick(element, once))
	for _, descendant in element:GetDescendants() do
		if descendant:IsA("GuiButton") then
			keep(onClick(descendant, once))
		end
	end
end

-- « 12:34 », « 1:02:03 » : temps restant avant un palier.
local function clock(seconds: number): string
	local whole = math.max(0, math.ceil(seconds))
	local hours = whole // 3600
	if hours > 0 then
		return string.format("%d:%02d:%02d", hours, (whole % 3600) // 60, whole % 60)
	end
	return string.format("%d:%02d", whole // 60, whole % 60)
end

-- a303 : revenu par seconde répliqué (attribut Income du Player), ou nil s'il n'est pas encore posé ou illisible.
-- Décision n° 4 (13/12, Features.RewardIncomeNoTemp) : d'abord le revenu sans les multiplicateurs temporaires posé par le
-- serveur (Config/Monetization.RewardIncomeAttribute), celui que RewardService verse ; absent (coupé) : Income, comme avant.
local function incomeNow(): number?
	local permanent = localPlayer:GetAttribute(REWARD_INCOME_ATTRIBUTE)
	local value = if permanent ~= nil then permanent else localPlayer:GetAttribute(INCOME_ATTRIBUTE)
	if type(value) == "number" and value == value and value < math.huge then
		return value
	end
	return nil
end

-- a303 : gain d'une récompense, en anglais (Rewards.Texts). Argent : le même calcul que RewardService (cashAmount) au
-- revenu d'aujourd'hui ; le serveur recalcule au moment de la réclamation.
local function describe(reward: Rewards.Reward): string
	local kind = reward.Kind
	if kind == "Cash" then
		local minutes = reward.Minutes or 0
		if cashSpeedOn() then
			return string.format(TEXTS.CashCard, minutes) -- L-904 : « 2 min cash » (maquette v23)
		end
		local income = incomeNow()
		if income == nil then
			return string.format(TEXTS.CashMinutes, minutes)
		end
		local amount = math.floor(math.max(math.max(income, 0) * 60 * minutes, Rewards.MinCashPerMinute * minutes))
		return string.format(TEXTS.Cash, Format.money(amount))
	elseif kind == "Boost" then
		return string.format(TEXTS.Boost, reward.Minutes or 0)
	elseif kind == "Box" then
		local floorId = reward.BoxRarity or reward.MinRarity
		local floor = if floorId then Rarities.ById[floorId] else nil
		if floor then
			return string.format(TEXTS.BoxFloor, floor.DisplayName)
		end
		return TEXTS.Box[reward.Tier or "Standard"] or TEXTS.BoxDefault
	elseif kind == "ZoneBox" then
		local text = TEXTS.ZoneBox[reward.Rule or ""] or TEXTS.BoxDefault -- a309 : colis de zone
		-- Cantin 12/12 : règle à rareté fixe sans AnyZone (RareBestZone, EpicBestZone) : on ajoute la zone réelle du tirage pour ce
		-- joueur, par la fonction du serveur, d'après sa zone de référence répliquée (RefZone) ; attribut absent : le texte seul.
		local rule = Rewards.ZoneBox[reward.Rule or ""]
		local reference = localPlayer:GetAttribute(ATTRIBUTES.RefZone)
		if rule and rule.Rarity ~= nil and rule.AnyZone ~= true and type(reference) == "number" then
			local zone = ZoneBoxOdds.RarityZone(rule.Rarity, reference)
			if zone ~= nil then
				return string.format(TEXTS.ZoneBoxIn, text, zone)
			end
		end
		return text
	elseif kind == "Item" then
		-- L-788 : « <nom>\n<revenu>/s » de l'objet fixe, revenu du catalogue actif (Formulas.ItemIncome).
		local def = Items.ById[reward.ItemId or ""]
		if def == nil then
			return ""
		end
		return string.format(TEXTS.Item, def.DisplayName, Format.short(Formulas.ItemIncome(def.Id)))
	elseif kind == "Tool" then
		local tool = Tools.ById[reward.ToolId or ""]
		return if tool then string.format(TEXTS.Tool, tool.DisplayName) else "" -- L-577
	end
	return ""
end

-- L-577 : texte de DayN.RewardName d'un jour d'arme (Kind « Tool ») : le nom de l'arme ; nil pour un autre jour.
-- L-738 (Features.DailyJ2J7) : de même, un jour de colis de zone dont la règle a un texte court (Rewards.Texts.DayZoneBox :
-- J2 « Zone 3 Box », J7 « Legendary Box ») ; règle sans texte (ou interrupteur coupé : aucun jour de ces règles) : nil.
local function toolDayText(index: number): string?
	local reward = Rewards.Daily[index]
	if reward and reward.Kind == "ZoneBox" then
		return TEXTS.DayZoneBox[reward.Rule or ""]
	end
	if reward and reward.Kind == "Item" then
		local def = Items.ById[reward.ItemId or ""] -- L-904 (Features.DailyDragonEgg) : le nom de l'objet
		return if def then def.DisplayName else nil
	end
	local tool = if reward and reward.Kind == "Tool" then Tools.ById[reward.ToolId or ""] else nil
	return if tool then string.format(TEXTS.DayTool, tool.DisplayName) else nil
end

-- L-549 : texte de DayN.RewardName pour le jour `index`, ou nil pour garder celui de Clément (boîte, somme pas encore
-- posée). Argent : la somme du serveur (attribut RewardDayCash<N>, RewardService.cashAmount), jamais recalculée ici.
local function dayGain(index: number): string?
	local reward = Rewards.Daily[index]
	if reward == nil then
		return nil
	end
	if reward.Kind == "Cash" then
		local amount = localPlayer:GetAttribute(ATTRIBUTES.DayCash .. index)
		return if type(amount) == "number" and amount == amount and amount < math.huge then Format.money(amount) else nil
	elseif reward.Kind == "Boost" then
		return string.format(TEXTS.DayBoost, reward.Minutes or 0)
	elseif reward.Kind == "Tool" or reward.Kind == "ZoneBox" or reward.Kind == "Item" then
		return toolDayText(index) -- L-738 : colis de zone à texte court (DayZoneBox) ; L-904 : nom de l'objet
	end
	return nil
end

-- L-904 : « $4.3B/s » d'un objet du catalogue (Formulas.ItemIncome, table active de l'économie), ou nil.
local function itemValueText(itemId: string?): string?
	local def = Items.ById[itemId or ""]
	return if def then string.format(TEXTS.ItemValue, Format.money(Formulas.ItemIncome(def.Id))) else nil
end

-- L-904 (Features.RewardCashSpeed) : RewardSpeed et SpeedIcon d'une case qui donne `reward` ; coupé : rien n'est touché.
local function paintSpeed(reward: Rewards.Reward?, speed: Instance?, speedIcon: GuiObject?)
	if not cashSpeedOn() then
		return
	end
	local cash = reward ~= nil and reward.Kind == "Cash"
	if cash and speed then
		setText(speed, string.format(TEXTS.SpeedCard, (reward :: Rewards.Reward).Minutes or 0))
	end
	if speed and speed:IsA("GuiObject") then
		setVisible(speed :: GuiObject, cash)
	end
	setVisible(speedIcon, cash)
end

------------------------------------------------------------------------------
-- État lu sur les attributs de RewardService
------------------------------------------------------------------------------

type Status = {
	known: boolean, -- attributs posés (profil chargé)
	day: number,
	dailyClaimed: boolean,
	dailyLocked: boolean, -- a286 (L-224 point 3) : tuto pas fini, le jour ne se réclame pas encore
	playSeconds: number,
	playClaimed: { [number]: boolean },
	weeklyDays: number?, -- nil : coffre hebdomadaire coupé (aucun attribut)
	weeklyClaimed: boolean,
}

local function readStatus(): Status
	local day = localPlayer:GetAttribute(ATTRIBUTES.Day)
	local start = localPlayer:GetAttribute(ATTRIBUTES.PlayStart)
	local claimedText = localPlayer:GetAttribute(ATTRIBUTES.PlayClaimed)
	local claimed: { [number]: boolean } = {}
	if type(claimedText) == "string" then
		for word in string.gmatch(claimedText, "[^,]+") do
			local minutes = tonumber(word)
			if minutes then
				claimed[minutes] = true
			end
		end
	end
	local known = type(day) == "number" and type(start) == "number"
	local weeklyDays = localPlayer:GetAttribute(ATTRIBUTES.WeeklyDays)
	return {
		known = known,
		day = if type(day) == "number" then day else 1,
		dailyClaimed = localPlayer:GetAttribute(ATTRIBUTES.DailyClaimed) == true,
		dailyLocked = localPlayer:GetAttribute(ATTRIBUTES.DailyLocked) == true,
		playSeconds = if type(start) == "number" then math.max(0, Workspace:GetServerTimeNow() - start) else 0,
		playClaimed = claimed,
		weeklyDays = if type(weeklyDays) == "number" then weeklyDays else nil,
		weeklyClaimed = localPlayer:GetAttribute(ATTRIBUTES.WeeklyClaimed) == true,
	}
end

-- Le jour d'aujourd'hui attend d'être réclamé.
local function dailyPending(status: Status): boolean
	return status.known and not status.dailyClaimed and not status.dailyLocked -- a286 : pas de pastille avant la fin du tuto
end

-- Un palier de temps de jeu est atteint et pas réclamé.
local function playtimePending(status: Status): boolean
	if not status.known then
		return false
	end
	for _, tier in Rewards.Playtime do
		if not status.playClaimed[tier.Minutes] and status.playSeconds >= tier.Minutes * 60 then
			return true
		end
	end
	return false
end

-- Le coffre hebdomadaire est allumé, prêt et pas réclamé (a166).
local function weeklyPending(status: Status): boolean
	local days = status.weeklyDays
	return days ~= nil and days >= WEEKLY.DaysNeeded and not status.weeklyClaimed
end

------------------------------------------------------------------------------
-- Free Gift (Cantin, 12/12 ; Features.GroupGiftClaim / GroupGiftClaimDev avec GroupJoinGift ; serveur : GroupGiftService ;
-- valeurs et textes : Config/Rewards.GroupGift.Claim). Onglet Tabs.GiftTab (+ Selected, TabAlert) et page GiftPage de
-- Clément (UI-013), tous facultatifs. Le cadeau ne dépend que du groupe : CLAIM actif (DisabledShade caché) dès que le
-- joueur est membre (attribut GroupGiftMember posé par le serveur, ou réponse Joined / AlreadyMember de l'invitation) ;
-- le serveur relit le groupe à chaque CLAIM et décide. LikeButton coche seulement LikeCard (LikedLabel, Check), côté
-- client, sans effet sur le cadeau. JoinButton ouvre l'invitation de Roblox (GroupService:PromptJoinAsync). GroupName :
-- nom lu chez Roblox (GetGroupInfoAsync), sinon Claim.GroupName. RewardLabel : Claim.RewardText. ClaimHint : Claim.Hints
-- (temps restant de la chance pendant qu'elle court). ClaimedPill visible une fois pris (ClaimButton caché). Au moment
-- où le cadeau est pris : GiftPage.ClaimFx (facultatif) visible Claim.ClaimFxSeconds s, et l'animation ClaimGift du
-- joueur (Contract/Animations, facultative) si l'objet Animation existe. GiftPage absente, interrupteur allumé : un seul
-- warn en Studio et un bouton gris du code dans UI_Rewards (GiftFallback) pour que le cadeau reste réclamable. Coupé :
-- GiftTab et GiftPage cachés, rien d'envoyé.
------------------------------------------------------------------------------

local GIFT_CLAIM = Rewards.GroupGift.Claim
local GIFT_ANIMATION = "ClaimGift" -- Contract/Animations.Player (facultative)
local GIFT_FALLBACK = "GiftFallback"
local giftLiked = false -- LikeButton touché dans cette session (côté client seulement)
local giftJoined = false -- invitation : Joined ou AlreadyMember dans cette session
local giftPrompting = false
local giftGroupName: string = GIFT_CLAIM.GroupName

-- L-884 (Clément 13/12 ; Features.FreeGiftSteps / FreeGiftStepsDev, lu à chaque toucher) : chaque étape de la page ouvre une
-- fenêtre. LIKE : LikePopup de Clément (« I LIKED IT », puis « CHECKING... » Steps.CheckSeconds s : Roblox n'a aucune API de
-- like) ; FAVORITE : la fenêtre de favori de Roblox (AvatarEditorService:PromptSetFavorite sur la place) ; erreur ou réponse
-- Failed : même traitement que LIKE (FavoritePopup de Clément, sinon fait tout de suite) ; refus du joueur : rien. JOIN :
-- comme avant. Côté client seulement, pour la session : LIKE et FAVORITE ne débloquent rien (seul le groupe, vérifié par le
-- serveur). Coupé : LIKE coché au toucher et FAVORITE sans effet, comme avant ; les fenêtres restent cachées.
local STEPS = Rewards.GroupGift.Steps
local giftFavorited = false -- FAVORITE fait dans cette session
local favoriteWaitUntil = 0 -- os.clock() jusqu'auquel la fenêtre de favori de Roblox attend sa réponse ; 0 : aucune
local favoriteConnected = false -- PromptSetFavoriteCompleted écouté (au 1er FAVORITE)
local checkToken = 0 -- change à chaque « CHECKING... » lancé ou annulé
local checkingPopup: Popup? = nil -- fenêtre en « CHECKING... »

local function stepsOn(): boolean
	return features.FreeGiftSteps == true or (features.FreeGiftStepsDev == true and isDevGame)
end

local function hidePopup(popup: Popup?)
	if popup then
		setVisible(popup.frame, false)
		setVisible(popup.confirm, true)
		setVisible(popup.checking, false)
	end
end

-- Fenêtres fermées (page quittée, écran fermé) ; un « CHECKING... » en cours est annulé (l'étape n'est pas faite).
local function closePopups(gift: Gift)
	if checkingPopup ~= nil then
		checkToken += 1
		checkingPopup = nil
	end
	hidePopup(gift.likePopup)
	hidePopup(gift.favoritePopup)
end

-- Fenêtre `name` de l'écran, cachée ; nil sans elle ou sans son ConfirmButton.
local function bindPopup(gui: ScreenGui, name: string): Popup?
	local frame = guiObject(gui, name)
	local confirm = guiObject(frame, "ConfirmButton")
	if frame == nil or confirm == nil then
		return nil
	end
	local checking = guiObject(frame, "Checking")
	local popup: Popup = {
		frame = frame,
		confirm = confirm,
		checking = checking,
		spinner = guiObject(checking, "Spinner"),
		label = if checking then Find.path(checking, "CheckingLabel") else nil,
		cancel = guiObject(frame, "CancelButton"),
	}
	hidePopup(popup)
	return popup
end

-- L-884, décision de Clément 13/12 (Features.FavoriteNativeOnly / …Dev, lu au branchement) : FavoritePopup est abandonnée,
-- FAVORITE n'a que la fenêtre native de Roblox ; erreur ou réponse Failed : étape faite tout de suite (sans fenêtre à nous).
-- La fenêtre posée par Clément, s'il en reste une, est cachée et jamais ouverte. Coupé : comme avant.
local function favoritePopupFor(gui: ScreenGui): Popup?
	local popup = bindPopup(gui, "FavoritePopup")
	if features.FavoriteNativeOnly == true or (features.FavoriteNativeOnlyDev == true and isDevGame) then
		return nil
	end
	return popup
end

local function giftOn(): boolean
	local base = features.GroupJoinGift == true or (features.GroupJoinGiftDev == true and isDevGame)
	local claim = features.GroupGiftClaim == true or (features.GroupGiftClaimDev == true and isDevGame)
	return base and claim
end

-- Groupe du studio, même règle que le serveur (Config/Admin.GroupId, sinon le groupe propriétaire du jeu) ; 0 : aucun.
local function giftGroupId(): number
	local ok, id = pcall(function(): number
		local Admin = require(Config:WaitForChild("Admin")) :: any
		if type(Admin.GroupId) == "number" and Admin.GroupId ~= 0 then
			return Admin.GroupId
		end
		if game.CreatorType == Enum.CreatorType.Group then
			return game.CreatorId
		end
		return 0
	end)
	return if ok and type(id) == "number" then id else 0
end

local function giftClaimed(): boolean
	return localPlayer:GetAttribute(GIFT_CLAIM.ClaimedAttribute) == true
end

local function giftMember(): boolean
	return giftJoined or localPlayer:GetAttribute(GIFT_CLAIM.MemberAttribute) == true
end

-- Secondes restantes de la chance du cadeau (0 : aucune).
local function giftLuckLeft(): number
	local endsAt = localPlayer:GetAttribute("GiftLuckEndsAt") -- OpenLuck.GiftEndsAtAttribute
	if type(endsAt) ~= "number" or endsAt ~= endsAt then
		return 0
	end
	return math.max(0, endsAt - Workspace:GetServerTimeNow())
end

-- Le cadeau attend : pas pris (état connu) ; ready : et le joueur est membre.
local function giftWaiting(): boolean
	return giftOn() and localPlayer:GetAttribute(GIFT_CLAIM.ClaimedAttribute) == false
end

local function giftReady(): boolean
	return giftWaiting() and giftMember()
end

-- L-1057 : à appeler juste avant la demande.
local function soundOnAnswer(attribute: string, tag: string?, accepted: ((value: any) -> boolean)?)
	if cues then
		cues.Confirm(attribute, "Reward_Claim", tag, accepted)
	end
end

local function claimGift()
	if not giftOn() or giftClaimed() or net == nil then
		return
	end
	soundOnAnswer(GIFT_CLAIM.ClaimedAttribute)
	net.Client.ClaimGroupGift:Fire()
end

-- Invitation de Roblox à rejoindre le groupe ; `andClaim` (repli) : réclame ensuite si le joueur est membre.
local function joinGroup(andClaim: boolean)
	if giftPrompting then
		return
	end
	local groupId = giftGroupId()
	if groupId == 0 then
		reportOnce("giftGroup", "aucun groupe (Config/Admin.GroupId = 0 et jeu pas à un groupe) : JoinButton n'ouvre rien")
		if andClaim then
			claimGift()
		end
		return
	end
	giftPrompting = true
	task.spawn(function()
		local ok, result = pcall(function(): any
			return game:GetService("GroupService"):PromptJoinAsync(groupId)
		end)
		giftPrompting = false
		if ok and (result == Enum.GroupMembershipStatus.Joined or result == Enum.GroupMembershipStatus.AlreadyMember) then
			giftJoined = true
			if andClaim then
				claimGift()
			end
		elseif not ok then
			reportOnce("giftPrompt", `invitation au groupe {groupId} : {result}`)
		end
	end)
end

-- Repli gris du code (GiftPage absente) : un bouton dans UI_Rewards, au-dessus de tout.
local function giftFallback(gui: ScreenGui): TextButton
	local button = Instance.new("TextButton")
	button.Name = GIFT_FALLBACK
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Position = UDim2.fromScale(0.5, 0.97)
	button.Size = UDim2.fromScale(0.34, 0.07)
	button.BackgroundColor3 = Color3.fromRGB(110, 110, 110)
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextScaled = true
	button.Font = Enum.Font.GothamBold
	button.ZIndex = 50
	button.Visible = false
	button.Text = GIFT_CLAIM.FallbackText
	local limit = Instance.new("UISizeConstraint")
	limit.MinSize = Vector2.new(0, 44)
	limit.Parent = button
	button.Parent = gui
	return button
end

local function bindGift(gui: ScreenGui, tabs: Instance?): Gift
	local giftTab = if tabs then guiObject(tabs, "GiftTab") else nil
	local page = guiObject(gui, "GiftPage")
	local likeCard = guiObject(page, "LikeCard")
	local groupCard = guiObject(page, "GroupCard")
	local favoriteCard = guiObject(page, "FavoriteCard") -- L-884
	local claimButton = guiObject(page, "ClaimButton")
	local gift: Gift = {
		tab = giftTab,
		selected = guiObject(giftTab, "Selected"),
		alert = guiObject(giftTab, TAB_ALERT),
		page = page,
		rewardLabel = if page then Find.path(page, "RewardLabel") else nil,
		giftIcon = if page then Find.path(page, "GiftIcon") else nil,
		groupName = if groupCard then Find.path(groupCard, "GroupName") else nil,
		claimHint = if page then Find.path(page, "ClaimHint") else nil,
		likeButton = guiObject(likeCard, "LikeButton"),
		likedLabel = guiObject(likeCard, "LikedLabel"),
		likeCheck = guiObject(likeCard, "Check"),
		joinButton = guiObject(groupCard, "JoinButton"),
		joinedLabel = guiObject(groupCard, "JoinedLabel"),
		groupCheck = guiObject(groupCard, "Check"),
		claimButton = claimButton,
		disabledShade = guiObject(claimButton, "DisabledShade"),
		claimedPill = guiObject(page, "ClaimedPill"),
		claimFx = guiObject(page, "ClaimFx"),
		fallback = nil,
		favoriteButton = guiObject(favoriteCard, "FavoriteButton"), -- L-884
		favoritedLabel = guiObject(favoriteCard, "FavoritedLabel"),
		favoriteCheck = guiObject(favoriteCard, "Check"),
		likePopup = bindPopup(gui, "LikePopup"),
		favoritePopup = favoritePopupFor(gui),
	}
	if page == nil and giftOn() then
		if IS_STUDIO and not reported.giftPage then
			reported.giftPage = true
			warn(`[Rewards] {SCREEN}.GiftPage introuvable : bouton gris de repli du code pour le cadeau du groupe`)
		end
		local old = gui:FindFirstChild(GIFT_FALLBACK)
		if old then
			old:Destroy()
		end
		local ok, button = pcall(giftFallback, gui)
		if ok then
			gift.fallback = button
		else
			reportOnce("giftFallback", `repli du cadeau du groupe : {button}`)
		end
	end
	return gift
end

-- L-900 point 5 (UiMatchMockups) : les images de la page Free Gift (GiftIcon, HowToShot des fenêtres…) et l'image de
-- l'objet offert, préchargées dès la liaison de l'écran : plus de cases vides pendant ~1 s à la première ouverture.
local function preloadGift(gui: ScreenGui, gift: Gift)
	if not matchOn() or not giftOn() or gift.page == nil then
		return
	end
	local list: { any } = { gift.page }
	for _, name in { "LikePopup", "FavoritePopup", "HowToShot" } do
		local found = Find.path(gui, name)
		if found and not found:IsDescendantOf(gift.page :: Instance) then
			table.insert(list, found)
		end
	end
	if iconsOn() and Rewards.GroupGiftItemOn == true then
		local image = itemImage(Rewards.GroupGiftItem.ItemId)
		if image then
			table.insert(list, image)
		end
	end
	task.spawn(function()
		local ok, message = pcall(function()
			game:GetService("ContentProvider"):PreloadAsync(list)
		end)
		if not ok then
			reportOnce("giftPreload", `préchargement de la page Free Gift : {message}`)
		end
	end)
end

local function paintGift(current: Screen)
	local gift = current.gift
	local on = giftOn()
	local claimed = giftClaimed()
	local member = giftMember()
	setVisible(gift.tab, on and gift.page ~= nil)
	AlertBadge.Set(gift.alert, giftWaiting())
	local fallback = gift.fallback
	if fallback then
		fallback.Visible = on and giftWaiting()
		local text = if member then GIFT_CLAIM.FallbackText else GIFT_CLAIM.FallbackJoinText
		if fallback.Text ~= text then
			fallback.Text = text
		end
	end
	if gift.page == nil or not on or not (isOpen and tab == "Gift") then
		closePopups(gift) -- L-884
		return
	end
	setText(gift.rewardLabel, GIFT_CLAIM.RewardText)
	if iconsOn() and Rewards.GroupGiftItemOn == true and isImage(gift.giftIcon) then -- L-862 : image de l'objet offert
		local image = itemImage(Rewards.GroupGiftItem.ItemId)
		if image and (gift.giftIcon :: any).Image ~= image then
			(gift.giftIcon :: any).Image = image
		end
	end
	setText(gift.groupName, giftGroupName)
	setVisible(gift.likeButton, not giftLiked)
	setVisible(gift.likedLabel, giftLiked)
	setVisible(gift.likeCheck, giftLiked)
	setVisible(gift.joinButton, not member)
	setVisible(gift.joinedLabel, member)
	setVisible(gift.groupCheck, member)
	if stepsOn() then -- L-884 : coupé, la carte FAVORITE reste telle que Clément l'a posée
		setVisible(gift.favoriteButton, not giftFavorited)
		setVisible(gift.favoritedLabel, giftFavorited)
		setVisible(gift.favoriteCheck, giftFavorited)
	end
	-- Cantin 16/12 (RewardsTextShadow) : état pas encore connu (profil en chargement) : ni CLAIM ni ClaimedPill.
	local known = not textShadowOn or localPlayer:GetAttribute(GIFT_CLAIM.ClaimedAttribute) ~= nil
	setVisible(gift.claimButton, known and not claimed)
	setVisible(gift.disabledShade, not member)
	setVisible(gift.claimedPill, known and claimed)
	local left = giftLuckLeft()
	local hints = GIFT_CLAIM.Hints
	local ready = if Gamepad.SupportOn() and Gamepad.IsActive() then Gamepad.Config().Texts.GiftReady else hints.Ready -- 23/12 : jamais « Tap » à la manette
	setText(gift.claimHint, if left > 0 then string.format(hints.Active, clock(left)) elseif claimed then hints.Done elseif member then ready else hints.Join)
end

-- Le cadeau vient d'être pris : ClaimFx de la page et animation ClaimGift du joueur, s'ils existent.
local function giftCelebrate()
	local current = screen
	local fx = if current then current.gift.claimFx else nil
	if fx then
		fx.Visible = true
		task.delay(GIFT_CLAIM.ClaimFxSeconds, function()
			if fx.Parent ~= nil then
				fx.Visible = false
			end
		end)
	end
	local ok, err = pcall(function()
		local AnimPlayer = require(Shared:WaitForChild("Anim"):WaitForChild("AnimPlayer")) :: any
		local animation = AnimPlayer.findAnimation(AnimPlayer.playerFolder(), GIFT_ANIMATION)
		local character = localPlayer.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
		if animation and animator then
			-- Perf phase 2 (18/12) : chargée une fois par Animator du perso puis rejouée (Features.AnimTrackCache).
			local TrackCache = require(Shared:WaitForChild("Anim"):WaitForChild("TrackCache")) :: any
			local track = TrackCache.Load(animator, animation)
			if track then
				track:Play()
			end
		end
	end)
	if not ok then
		reportOnce("giftAnim", `animation {GIFT_ANIMATION} : {err}`)
	end
end

-- Une récompense attend : le jour pas réclamé, un palier atteint et pas réclamé, ou le coffre prêt (vague 80 :
-- seulement si l'écran a de quoi le réclamer). 12/12 : ou le cadeau du groupe prêt (membre, pas pris).
local function hasPending(status: Status): boolean
	local current = screen
	local weeklyClaimable = current ~= nil and current.weeklyButton ~= nil
	local giftClaimable = current ~= nil and (current.gift.page ~= nil or current.gift.fallback ~= nil)
	return dailyPending(status) or playtimePending(status) or (weeklyClaimable and weeklyPending(status)) or (giftClaimable and giftReady())
end

------------------------------------------------------------------------------
-- Peinture
------------------------------------------------------------------------------

local function paintTabs(current: Screen)
	setVisible(current.dailyPage, tab == "Daily")
	setVisible(current.playtimePage, tab == "Playtime")
	setVisible(current.dailySelected, tab == "Daily")
	setVisible(current.playtimeSelected, tab == "Playtime")
	setVisible(current.gift.page, tab == "Gift") -- 12/12 : Free Gift
	setVisible(current.gift.selected, tab == "Gift")
end

local function paintDaily(current: Screen, status: Status)
	for index, dayFrame in current.days do
		setVisible(dayFrame.today, index == status.day)
		setVisible(dayFrame.claimed, index < status.day or (index == status.day and status.dailyClaimed))
	end
	-- a286 : « LOCKED » tant que le tuto n'est pas fini (le clic part quand même : le serveur répond par un Notify).
	setText(current.claimLabel, if status.dailyClaimed then CLAIMED_TEXT elseif status.dailyLocked then LOCKED_TEXT else current.claimText)
	paintGrey(current.dailyGrey, status.dailyClaimed) -- a508
	-- L-549 : vrai gain de chaque jour et « Day 7 in N days! » (N = 7 − jours déjà pris), cachée le jour 7 ; coupé (ou
	-- état pas encore connu) : textes et visibilité de Clément.
	local realGain = realGainOn()
	local cashSpeed = cashSpeedOn() -- L-904
	for index, dayFrame in current.days do
		local reward = Rewards.Daily[index]
		if dayFrame.name then
			local text = if cashSpeed and reward and reward.Kind == "Cash" then string.format(TEXTS.CashCard, reward.Minutes or 0) -- L-904 : « 5 min cash »
				elseif realGain then dayGain(index)
				else toolDayText(index)
			-- L-577 : jour d'arme ; Cantin 16/12 : mêmes mots que Clément, sa mise en page (« Sledge\nhammer »).
			setTextKeep(dayFrame.name, text or dayFrame.nameText)
		end
		if reward and reward.Kind == "Item" and dayFrame.value then
			setText(dayFrame.value, itemValueText(reward.ItemId) or "") -- L-904 : « $4.3B/s » du Dragon Egg
		end
		paintSpeed(reward, dayFrame.speed, dayFrame.speedIcon) -- L-904
	end
	local line = current.streakLine
	if line then
		local last = #Rewards.Daily
		if realGain and status.known then
			local left = last - (if status.dailyClaimed then status.day else status.day - 1)
			setVisible(line, status.day < last)
			setText(line, if left == 1 then TEXTS.StreakOne else string.format(TEXTS.Streak, left))
		else
			setVisible(line, current.streakVisible)
			setText(line, current.streakText)
		end
	end
end

-- RewardName d'une case ; Cantin 16/12 (RewardsReadyLabel) : et son ombre F2R_Shadow_RewardName, même texte.
local function setRowName(row: Row, text: string)
	setText(row.name, text)
	if row.nameShadow and readyLabelOn() then
		setText(row.nameShadow, text)
	end
end

-- a303 : gain du palier dans RewardDesc, sinon dans RewardName (« 5 min: $1.2K cash ») ; setText n'écrit que s'il change.
local function paintGain(row: Row)
	local gain = describe(row.reward)
	-- L-904 (Features.RewardsCardsV23) : case à RewardValue : objet fixe = nom dans RewardDesc, « $X/s » dans RewardValue.
	if row.value and row.reward.Kind == "Item" and cardsOn() then
		local def = Items.ById[row.reward.ItemId or ""]
		gain = if def then def.DisplayName else gain
		setText(row.value, itemValueText(row.reward.ItemId) or "")
	end
	paintSpeed(row.reward, row.speed, row.speedIcon) -- L-904
	if row.desc then
		setTextKeep(row.desc, gain) -- Cantin 16/12 : « Zone\nbox » de Clément gardé
		setRowName(row, row.label)
	else
		setRowName(row, string.format(TEXTS.Row, row.minutes, gain))
	end
end

-- L-792 point 5 (Features.PlaytimePolish) : barre PlaytimePage.Progress, cachée si l'élément manque. Progress.NextLabel :
-- « GIFT READY! » (une case est prête, prioritaire), « ALL GIFTS UNLOCKED! » (toutes atteintes), sinon « NEXT GIFT IN m:ss ».
-- Progress.Track.Fill.Size = fromScale(ratio, 1) : c(i) = (i - 0,5) / N (repère de la case i) ; avant la case 1 :
-- c(1) × minutes / minutes de la case 1 ; entre les cases n et n+1 : c(n) + (1/N) × (minutes - minutes de n) / (écart) ; 1 une
-- fois toutes les cases atteintes. N = nombre de cases (7 en jeu).
local function progressRatio(played: number): number
	local tiers = Rewards.Playtime
	local count = #tiers
	if count == 0 then
		return 0
	end
	local function center(index: number): number
		return (index - 0.5) / count
	end
	if played >= tiers[count].Minutes then
		return 1
	end
	if played < tiers[1].Minutes then
		return center(1) * math.max(played, 0) / tiers[1].Minutes
	end
	for index = 1, count - 1 do
		local from, to = tiers[index].Minutes, tiers[index + 1].Minutes
		if played >= from and played < to then
			return center(index) + (1 / count) * (played - from) / (to - from)
		end
	end
	return 1
end

local function paintProgress(current: Screen, status: Status)
	local progress = guiObject(current.playtimePage, "Progress")
	if progress == nil then
		return
	end
	setVisible(progress, true)
	local tiers = Rewards.Playtime
	local anyReady, allReached = false, #tiers > 0
	local nextLeft: number? = nil
	for _, tier in tiers do
		local left = tier.Minutes * 60 - status.playSeconds
		if left > 0 then
			allReached = false
			if nextLeft == nil or left < nextLeft then
				nextLeft = left
			end
		elseif status.playClaimed[tier.Minutes] ~= true then
			anyReady = true
		end
	end
	local text = if anyReady then TEXTS.GiftReady elseif allReached or nextLeft == nil then TEXTS.AllUnlocked else string.format(TEXTS.NextGift, clock(nextLeft))
	setText(Find.path(progress, "NextLabel"), text)
	local fill = guiObject(progress, "Track.Fill")
	if fill then
		local ratio = math.clamp(progressRatio(status.playSeconds / 60), 0, 1)
		fill.Size = UDim2.fromScale(ratio, 1)
	elseif fillF2ROn() then
		-- Cantin 17/12 : Progress.Fill de l'écran F2R, calé sur les repères de Clément (centre de Marker_i = palier i).
		local flat = guiObject(progress, "Fill")
		local track = guiObject(progress, "Track")
		if flat and track then
			local played = status.playSeconds / 60
			local width = track.Size.X.Scale
			local x: number? = nil
			local previousX, previousMinutes = 0, 0
			for rank, tier in tiers do
				local marker = guiObject(progress, `Marker_{rank}`)
				if marker == nil then
					x = nil
					break
				end
				local center = marker.Position.X.Scale + marker.Size.X.Scale / 2
				if played < tier.Minutes then
					local span = tier.Minutes - previousMinutes
					x = previousX + (center - previousX) * (if span > 0 then (played - previousMinutes) / span else 1)
					break
				end
				previousX, previousMinutes = center, tier.Minutes
				x = width -- tous les paliers atteints : jusqu'au bout de Track
			end
			if x ~= nil then
				local value = math.clamp(x :: number, 0, width)
				flat.Size = UDim2.new(value, 0, flat.Size.Y.Scale, flat.Size.Y.Offset)
				local gloss = guiObject(progress, "FillGloss")
				if gloss then
					gloss.Size = UDim2.new(value, 0, gloss.Size.Y.Scale, gloss.Size.Y.Offset)
				end
			end
		end
	end
	if iconsOn() then -- L-862 : coche du repère i visible seulement quand la case i est prise
		for rank, tier in tiers do
			setVisible(guiObject(progress, `Track.Marker_{rank}.ClaimedBadge`) or guiObject(progress, `Marker_{rank}.ClaimedBadge`), status.playClaimed[tier.Minutes] == true)
		end
	end
end

local function paintRows(current: Screen, status: Status)
	local polish = polishOn()
	for _, row in current.rows do
		paintGain(row)
		local claimed = status.playClaimed[row.minutes] == true
		local left = row.minutes * 60 - status.playSeconds
		local ready = not claimed and left <= 0
		setVisible(row.claimButton, ready)
		setVisible(row.claimed, claimed)
		if cardsOn() then -- L-904 : contour et « READY! » de la case prête
			setVisible(row.today, ready)
			if row.desc and ready then
				setRowName(row, TEXTS.ReadyCard)
			end
		end
		-- L-792 point 1 : une case prise n'écrit plus « CLAIMED » dans Timer (la coche de Claimed suffit).
		setText(row.timer, if claimed then (if polish then "" else CLAIMED_TEXT) elseif ready then READY_TEXT else clock(left))
		local timer = row.timer
		if matchOn() and timer ~= nil and timer:IsA("GuiObject") then
			setVisible(timer :: GuiObject, ready) -- L-900 point 4 : « READY! » (Timer caché dans l'écran de Clément)
		end
	end
	if polish then
		paintProgress(current, status)
	end
end

-- Coffre hebdomadaire (a166) : caché s'il est coupé, sinon jauge des jours et bouton.
local function paintWeekly(current: Screen, status: Status)
	local days = status.weeklyDays
	setVisible(current.weekly, days ~= nil and current.weeklyVisible)
	if days == nil then
		return
	end
	setText(current.weeklyProgress, string.format(PROGRESS_FORMAT, math.min(days, WEEKLY.DaysNeeded), WEEKLY.DaysNeeded))
	for index, done in current.weeklyDays do
		setVisible(done, index <= days)
	end
	local text = if status.weeklyClaimed then CLAIMED_TEXT elseif weeklyPending(status) then current.weeklyClaimText else LOCKED_TEXT
	setText(current.weeklyLabel, text)
	paintGrey(current.weeklyGrey, status.weeklyClaimed) -- a508
end

local function refresh()
	local status = readStatus()
	local pending = hasPending(status)
	for index = #alerts, 1, -1 do
		local alert = alerts[index]
		if alert.Parent == nil then
			table.remove(alerts, index)
		else
			AlertBadge.Set(alert, pending)
		end
	end
	local current = screen
	if current and current.gui.Parent ~= nil then
		-- Pastilles des onglets, écran ouvert ou pas (L-127 : éteintes quand la récompense est réclamée).
		AlertBadge.Set(current.dailyAlert, dailyPending(status))
		AlertBadge.Set(current.playtimeAlert, playtimePending(status))
		paintWeekly(current, status)
		paintGift(current) -- 12/12 : pastille de GiftTab et repli, toujours ; la page, ouverte sur son onglet
	end
	if current and isOpen then
		paintDaily(current, status)
		paintRows(current, status)
	end
end

------------------------------------------------------------------------------
-- Réclamations
------------------------------------------------------------------------------

local function claimDaily()
	local status = readStatus()
	if not status.known or status.dailyClaimed or net == nil then
		return
	end
	soundOnAnswer(ATTRIBUTES.DailyClaimed)
	net.Client.ClaimDaily:Fire()
end

local function claimPlaytime(minutes: number)
	local status = readStatus()
	if not status.known or status.playClaimed[minutes] or status.playSeconds < minutes * 60 or net == nil then
		return
	end
	soundOnAnswer(ATTRIBUTES.PlayClaimed, tostring(minutes), function(): boolean
		return readStatus().playClaimed[minutes] == true -- ce palier-là, pas un autre réclamé en même temps
	end)
	net.Client.ClaimPlaytime:Fire(minutes)
end

local function claimWeekly()
	if not weeklyPending(readStatus()) or net == nil then
		return
	end
	soundOnAnswer(ATTRIBUTES.WeeklyClaimed)
	net.Client.ClaimWeekly:Fire()
end

------------------------------------------------------------------------------
-- L-884 : étapes LIKE et FAVORITE de la page Free Gift (Features.FreeGiftSteps), client seulement
------------------------------------------------------------------------------

local function openPopup(popup: Popup)
	if checkingPopup ~= nil then
		return
	end
	setVisible(popup.confirm, true)
	setVisible(popup.checking, false)
	setVisible(popup.frame, true)
end

-- ConfirmButton touché : « CHECKING... » Steps.CheckSeconds s (Spinner tourne), puis fenêtre fermée et étape faite.
local function startCheck(popup: Popup, onDone: () -> ())
	if checkingPopup ~= nil or not popup.frame.Visible then
		return
	end
	checkToken += 1
	local token = checkToken
	checkingPopup = popup
	setVisible(popup.confirm, false)
	setVisible(popup.checking, true)
	setText(popup.label, STEPS.CheckingText)
	task.spawn(function()
		local elapsed = 0
		while token == checkToken and elapsed < STEPS.CheckSeconds do
			local spinner = popup.spinner
			if spinner then
				spinner.Rotation = (elapsed * STEPS.SpinDegreesPerSecond) % 360
			end
			elapsed += task.wait()
		end
		if token ~= checkToken then
			return -- fenêtre fermée ou page quittée : étape pas faite
		end
		checkingPopup = nil
		hidePopup(popup)
		onDone()
		refresh()
	end)
end

local function cancelPopup(popup: Popup)
	if checkingPopup == popup then
		checkToken += 1
		checkingPopup = nil
	end
	hidePopup(popup)
end

local function likeStep(current: Screen)
	if giftLiked then
		return
	end
	local popup = current.gift.likePopup
	if popup == nil then
		reportOnce("likePopup", `{SCREEN}.LikePopup (avec ConfirmButton) introuvable : LIKE coché au toucher, comme avant`)
		giftLiked = true
		refresh()
		return
	end
	openPopup(popup)
end

-- Fenêtre de favori de Roblox impossible (erreur, place non publiée, réponse Failed) : même traitement que LIKE.
local function favoriteFallback(current: Screen?)
	local popup = if current then current.gift.favoritePopup else nil
	if popup then
		openPopup(popup)
	else
		giftFavorited = true
		refresh()
	end
end

local function onFavoriteResult(result: any)
	if favoriteWaitUntil == 0 then
		return -- pas notre fenêtre, ou réponse arrivée après FavoriteWaitSeconds
	end
	favoriteWaitUntil = 0
	if result == Enum.AvatarPromptResult.Success then
		giftFavorited = true
		refresh()
	elseif result == Enum.AvatarPromptResult.Failed then
		reportOnce("favoriteFailed", "fenêtre de favori de Roblox : Failed ; repli comme LIKE")
		favoriteFallback(screen)
	end
	-- PermissionDenied : le joueur a refusé ; rien de fait, FAVORITE reste à toucher.
end

local function favoriteStep(current: Screen)
	if giftFavorited or checkingPopup ~= nil or os.clock() < favoriteWaitUntil then
		return
	end
	local ok, err = pcall(function()
		local service = game:GetService("AvatarEditorService")
		if not favoriteConnected then
			service.PromptSetFavoriteCompleted:Connect(onFavoriteResult)
			favoriteConnected = true
		end
		local placeId = game.PlaceId
		if type(placeId) ~= "number" or placeId <= 0 then
			error("place non publiée (PlaceId = 0)")
		end
		service:PromptSetFavorite(placeId, Enum.AvatarItemType.Asset, true)
	end)
	if ok then
		favoriteWaitUntil = os.clock() + STEPS.FavoriteWaitSeconds
	else
		reportOnce("favoritePrompt", `fenêtre de favori de Roblox : {err} ; repli comme LIKE`)
		favoriteFallback(current)
	end
end

------------------------------------------------------------------------------
-- Écran
------------------------------------------------------------------------------

-- L-843 point 2 (Clément, Cantin 14/12 ; Features.WheelRewardsCloseOnLeave / …Dev, lu à l'ouverture) : ouvert pendant que
-- le joueur est dans une zone RewardsZone du hub (par la zone ou par RewardsButton), l'écran se ferme quand il en sort
-- (HubZone.contains avec Hub.ExitMargin, la sortie de HubController), comme le pawn shop et la boutique de trails. Ouvert
-- ailleurs : rien. Pas de personnage vivant (réapparition) : on attend le suivant. Coupé : comme avant.
local openZone: BasePart? = nil

local function rootPosition(): Vector3?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then (root :: BasePart).Position else nil
end

local function zoneAround(): BasePart?
	if not (features.WheelRewardsCloseOnLeave == true or (features.WheelRewardsCloseOnLeaveDev == true and isDevGame)) then
		return nil
	end
	local position = rootPosition()
	if position == nil then
		return nil
	end
	for _, tagged in CollectionService:GetTagged(Hub.RewardsZoneTag) do
		if tagged:IsA("BasePart") and HubZone.contains((tagged :: BasePart).CFrame, (tagged :: BasePart).Size, position, Hub.ExitMargin) then
			return tagged :: BasePart
		end
	end
	return nil
end

local function close()
	isOpen = false
	openZone = nil
	local current = screen
	if current then
		Motion.Close(current.gui)
	end
end

local function checkLeave()
	local zone = openZone
	if zone == nil or not isOpen then
		return
	end
	local position = rootPosition()
	if zone.Parent == nil or (position ~= nil and not HubZone.contains(zone.CFrame, zone.Size, position, Hub.ExitMargin)) then
		close()
	end
end

local function selectTab(current: Screen, wanted: Tab)
	tab = wanted
	if screen == current then
		paintTabs(current)
		refresh()
	end
end

-- Audit copie conforme 15/12 (Motion.ProtoFidelity) : un onglet cliqué fait sortir les cartes, change de page, puis
-- les fait entrer (Motion.Swap, ui_feel_proto) ; coupé, ou onglet déjà montré : selectTab tout de suite, comme avant.
local function clickTab(current: Screen, wanted: Tab)
	if tab == wanted or not Motion.ProtoFidelity() then
		selectTab(current, wanted)
		return
	end
	Motion.Swap(current.gui, function()
		selectTab(current, wanted)
	end)
end

-- a303 : images des icônes de récompense (Rewards.Texts.Icons) : [nom du Decal] = Texture, le premier Decal de ce nom à
-- Texture non vide sous ReplicatedStorage/Assets (comme les icônes de la boutique Robux). Une passe par branchement.
local function rewardIcons(): { [string]: string }
	local wanted: { [string]: boolean } = {}
	for _, name in TEXTS.Icons do
		wanted[name] = true
	end
	local found: { [string]: string } = {}
	local assets = ReplicatedStorage:FindFirstChild(ASSETS_FOLDER)
	if assets == nil then
		return found
	end
	for _, descendant in assets:GetDescendants() do
		if wanted[descendant.Name] and found[descendant.Name] == nil and descendant:IsA("Decal") and (descendant :: Decal).Texture ~= "" then
			found[descendant.Name] = (descendant :: Decal).Texture
		end
	end
	return found
end

-- Lignes des paliers, clonées une fois par écran depuis List.Template.
-- L-732 (7 paliers, Features.Playtime7 allumé) : les cases d'exemple de Clément (Preview_<rang>) ne servent que si chaque
-- palier a la sienne ; sinon (4 cases posées pour 7 paliers) aucune n'est reprise, pour ne jamais mettre le texte ou l'icône d'un
-- autre palier sur une ligne. Quand toutes y sont et que la page n'a aucune grille ni liste (cases posées à leur place),
-- chaque ligne est la copie de sa case : même place, même taille, même style (la grande case dorée du dernier palier).
local function buildRows(current: Screen, template: GuiObject, allPreviews: { [number]: Instance })
	local parent = template.Parent
	local icons = rewardIcons()
	local complete = true
	for rank = 1, #Rewards.Playtime do
		local found: Instance? = allPreviews[rank]
		if found == nil then
			complete = false
		end
	end
	-- Coupé (4 paliers) : comme avant, case par case (une case manquante laisse le texte et l'icône du Template).
	local previews: { [number]: Instance } = if complete or Rewards.Playtime7 ~= true then allPreviews else {}
	local placed = complete and Rewards.Playtime7 == true and parent ~= nil
	if placed and parent ~= nil then
		for _, class in { "UIListLayout", "UIGridLayout", "UITableLayout", "UIPageLayout" } do
			if parent:FindFirstChildOfClass(class) ~= nil then
				placed = false
			end
		end
	end
	-- L-881 point 1 (Features.RewardsUnboxTidy) : écran déjà branché une fois (ses Preview_* retirées, ses Tier_* là) :
	-- chaque case reprend sa ligne Tier_<minutes> au lieu d'une nouvelle copie du Template posée en (0, 0) sur la case 1.
	local reuse = parent ~= nil and tidyOn()
	local cards = cardsOn() -- L-904
	local readyTitles = readyLabelOn() -- Cantin 16/12
	for rank, tier in Rewards.Playtime do
		local own: Instance? = previews[rank]
		local source: Instance = if placed and own ~= nil then own else template
		local existing: Instance? = if reuse and parent then parent:FindFirstChild(string.format(ROW_FORMAT, tier.Minutes)) else nil
		local clone: Instance? = if existing and existing:IsA("GuiObject") then existing else source:Clone()
		if clone == nil then
			return -- Archivable = false : rien à cloner
		end
		local frame = clone :: GuiObject
		frame.Name = string.format(ROW_FORMAT, tier.Minutes)
		frame.LayoutOrder = rank
		local preview = previews[rank]
		local icon = Find.path(frame, "Icon")
		local previewIcon = if preview then Find.path(preview, "Icon") else nil
		if isImage(icon) and isImage(previewIcon) then
			(icon :: any).Image = (previewIcon :: any).Image
		end
		-- L-862 : objet fixe (case de 1 h) : son image 3D (OBJ3D_) ou son icône (ICON_), sinon celle de Clément.
		if iconsOn() and tier.Reward.Kind == "Item" and tier.Reward.ItemId ~= nil and isImage(icon) then
			local image = itemImage(tier.Reward.ItemId)
			if image then
				(icon :: any).Image = image
			end
		end
		-- a303 : icône du type de récompense, seulement si RewardIcon et le Decal existent tous les deux.
		local rewardIcon = Find.path(frame, "RewardIcon")
		if isImage(rewardIcon) then
			local iconName = TEXTS.Icons[tier.Reward.Kind]
			local image = if iconName then icons[iconName] else nil
			if image then
				(rewardIcon :: any).Image = image
			end
			setVisible(rewardIcon :: any, image ~= nil)
		end
		local row: Row = {
			minutes = tier.Minutes,
			frame = frame,
			timer = Find.path(frame, "Timer"),
			claimButton = guiObject(frame, "ClaimButton"),
			claimed = guiObject(frame, "Claimed"),
			name = Find.path(frame, "RewardName"),
			desc = Find.path(frame, "RewardDesc"),
			reward = tier.Reward,
			-- L-881 point 1 : ligne reprise, son texte (repris d'une Preview au 1er branchement) est gardé.
			label = (if preview then textOf(Find.path(preview, "RewardName")) else nil)
				or (if existing and Find.path(frame, "RewardDesc") ~= nil then textOf(Find.path(frame, "RewardName")) else nil)
				or string.format(GIFT_TEXT, tier.Minutes),
			speed = Find.path(frame, "RewardSpeed"), -- L-904
			speedIcon = guiObject(frame, "SpeedIcon"),
			value = Find.path(frame, "RewardValue"),
			today = if cards and parent then guiObject(parent, `Today_Preview_{rank}`) else nil,
		}
		if readyTitles then
			-- Cantin 16/12 : titre d'origine de la case (2e branchement), sinon le texte relevé s'il n'est pas « prêt », sinon
			-- « 15 MIN » (Texts.CardLabel).
			row.label = rowLabels[frame] or titleOrNil(row.label) or string.format(TEXTS.CardLabel, tier.Minutes)
			rowLabels[frame] = row.label
			local holder = textHolder(row.name)
			local holderParent = if holder then holder.Parent else nil
			row.nameShadow = if holder and holderParent then holderParent:FindFirstChild(SHADOW_PREFIX .. holder.Name) else nil
		end
		paintGain(row)
		local minutes = tier.Minutes
		local connection = onClick(row.claimButton, function()
			claimPlaytime(minutes)
		end)
		if connection then
			table.insert(current.connections, connection)
		end
		-- L-904 : la case elle-même se touche pour la réclamer (claimPlaytime ne demande rien si elle n'est pas prête).
		local tap = if cards and row.claimButton ~= frame then onClick(frame, function()
			claimPlaytime(minutes)
		end) else nil
		if tap then
			table.insert(current.connections, tap)
		end
		frame.Visible = true
		frame.Parent = parent
		table.insert(current.rows, row)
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
	gui.Enabled = false -- fermé jusqu'au bouton du HUD
	Motion.SetCloser(gui, close) -- un autre écran du groupe ScreenGroup s'ouvre (L-089)

	local tabs = Find.path(gui, "Tabs")
	local dailyTab = if tabs then Find.path(tabs, "DailyTab") else nil
	local playtimeTab = if tabs then Find.path(tabs, "PlaytimeTab") else nil
	local dailyPage = guiObject(gui, "DailyPage")
	local claimButton = if dailyPage then Find.path(dailyPage, "DailyClaimButton") else nil
	local claimLabel = if claimButton then Find.path(claimButton, "ClaimLabel") else nil
	local weekly = guiObject(gui, "WeeklyChest")
	local weeklyButton = if weekly then Find.path(weekly, "WeeklyClaimButton") else nil
	local weeklyLabel = if weeklyButton then Find.path(weeklyButton, "ClaimLabel") else nil
	local streakLine = guiObject(dailyPage, "StreakLine") -- L-549 (facultatif)
	local streakHolder = textHolder(streakLine)
	local current: Screen = {
		gui = gui,
		dailyPage = dailyPage,
		playtimePage = guiObject(gui, "PlaytimePage"),
		dailySelected = guiObject(dailyTab, "Selected"),
		playtimeSelected = guiObject(playtimeTab, "Selected"),
		days = {},
		claimLabel = claimLabel or claimButton,
		claimText = textOf(claimLabel or claimButton) or CLAIM_TEXT,
		rows = {},
		connections = {},
		dailyAlert = guiObject(dailyTab, TAB_ALERT),
		playtimeAlert = guiObject(playtimeTab, TAB_ALERT),
		weekly = weekly,
		weeklyVisible = if weekly then weekly.Visible else false,
		weeklyProgress = if weekly then Find.path(weekly, "Progress") else nil,
		weeklyDays = {},
		weeklyLabel = weeklyLabel or weeklyButton,
		weeklyClaimText = textOf(weeklyLabel or weeklyButton) or CLAIM_TEXT,
		weeklyButton = weeklyButton,
		dailyGrey = greyOf(claimButton), -- a508
		weeklyGrey = greyOf(weeklyButton), -- a508
		streakLine = streakLine, -- L-549
		streakVisible = if streakLine then streakLine.Visible else false,
		streakText = if streakHolder then (streakHolder :: any).Text else "",
		gift = bindGift(gui, tabs), -- 12/12 : Free Gift
	}
	for index = 1, WEEKLY.DaysNeeded do
		current.weeklyDays[index] = if weekly then guiObject(weekly, `WeekDays.Day{index}.Done`) else nil
	end
	screen = current
	preloadGift(gui, current.gift) -- L-900 point 5 ; coupé : rien
	local function keep(connection: RBXScriptConnection?)
		if connection then
			table.insert(current.connections, connection)
		end
	end
	for index = 1, #Rewards.Daily do
		local dayFrame = if dailyPage then Find.path(dailyPage, `Streak.Day{index}`) else nil
		if dayFrame == nil then
			reportOnce(`day:{index}`, `{SCREEN}.DailyPage.Streak.Day{index} introuvable`)
		end
		local name = if dayFrame then Find.path(dayFrame, "RewardName") else nil -- L-549
		local holder = textHolder(name)
		-- L-904 (Features.RewardsCardsV23) : contour du jour courant sorti de sa carte (Streak.Today_DayN), sinon DayN.Today.
		local outline = if cardsOn() and dailyPage then guiObject(dailyPage, `Streak.Today_Day{index}`) else nil
		current.days[index] = {
			today = outline or guiObject(dayFrame, "Today"),
			claimed = guiObject(dayFrame, "Claimed"),
			name = if holder then name else nil,
			nameText = if holder then (holder :: any).Text else "",
			speed = if dayFrame then Find.path(dayFrame, "RewardSpeed") else nil, -- L-904
			speedIcon = guiObject(dayFrame, "SpeedIcon"),
			value = if dayFrame then Find.path(dayFrame, "RewardValue") else nil,
		}
		-- L-904 (Features.DailyDragonEgg) : jour d'objet : son image (OBJ3D_ ou ICON_), sinon celle de Clément.
		local reward = Rewards.Daily[index]
		local icon = if dayFrame then Find.path(dayFrame, "Icon") else nil
		if reward and reward.Kind == "Item" and reward.ItemId ~= nil and isImage(icon) then
			local image = itemImage(reward.ItemId)
			if image then
				(icon :: any).Image = image
			end
		end
	end
	if claimButton == nil then
		reportOnce("dailyClaim", `{SCREEN}.DailyPage.DailyClaimButton introuvable : le jour ne se réclame pas`)
	end
	keep(onClick(claimButton, claimDaily))
	keep(onClick(weeklyButton, claimWeekly))
	keep(onClick(Find.path(gui, "CloseButton"), close))
	keep(onClick(dailyTab, function()
		clickTab(current, "Daily")
	end))
	keep(onClick(playtimeTab, function()
		clickTab(current, "Playtime")
	end))
	-- 12/12 : Free Gift (GiftTab, LikeButton, JoinButton, ClaimButton ; repli GiftFallback)
	keep(onClick(current.gift.tab, function()
		if current.gift.page ~= nil and giftOn() then
			clickTab(current, "Gift")
		end
	end))
	keep(onClick(current.gift.likeButton, function()
		if stepsOn() then -- L-884 : la fenêtre LikePopup
			likeStep(current)
			return
		end
		giftLiked = true
		refresh()
	end))
	-- L-884 : FAVORITE (coupé : sans effet, comme avant) et boutons des fenêtres d'étape.
	keep(onClick(current.gift.favoriteButton, function()
		if stepsOn() then
			favoriteStep(current)
		end
	end))
	local likePopup, favoritePopup = current.gift.likePopup, current.gift.favoritePopup
	if likePopup then
		onClickNested(likePopup.confirm, keep, function()
			startCheck(likePopup, function()
				giftLiked = true
			end)
		end)
		onClickNested(likePopup.cancel, keep, function()
			cancelPopup(likePopup)
		end)
	end
	if favoritePopup then
		onClickNested(favoritePopup.confirm, keep, function()
			startCheck(favoritePopup, function()
				giftFavorited = true
			end)
		end)
		onClickNested(favoritePopup.cancel, keep, function()
			cancelPopup(favoritePopup)
		end)
	end
	keep(onClick(current.gift.joinButton, function()
		joinGroup(false)
	end))
	keep(onClick(current.gift.claimButton, claimGift))
	keep(onClick(current.gift.fallback, function()
		if giftMember() then
			claimGift()
		else
			joinGroup(true)
		end
	end))

	local template = guiObject(current.playtimePage or gui, "List.Template")
	if template == nil then
		reportOnce("template", `{SCREEN}.PlaytimePage.List.Template introuvable : aucun palier de temps de jeu`)
	else
		template.Visible = false
		-- Lignes d'exemple de Clément (Preview_<n>, à côté du Template) : texte et icône repris pour le
		-- palier de même rang, puis retirées de la copie du joueur.
		local previews: { [number]: Instance } = {}
		local siblings = (template.Parent :: Instance):GetChildren()
		for _, sibling in siblings do
			if string.sub(sibling.Name, 1, #PREVIEW_PREFIX) == PREVIEW_PREFIX then
				local rank = tonumber(string.sub(sibling.Name, #PREVIEW_PREFIX + 1))
				if rank then
					previews[rank] = sibling
				end
			end
		end
		buildRows(current, template, previews)
		for _, sibling in siblings do
			if string.sub(sibling.Name, 1, #PREVIEW_PREFIX) == PREVIEW_PREFIX then
				sibling:Destroy()
			end
		end
	end
	paintTabs(current)
	paintWeekly(current, readStatus())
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

local function open()
	local current = currentScreen()
	if current == nil then
		reportOnce("screen", `écran {SCREEN} absent de PlayerGui : les récompenses ne s'ouvrent pas`)
		return
	end
	isOpen = true
	openZone = zoneAround() -- L-843 point 2
	paintTabs(current)
	refresh()
	Motion.Open(current.gui)
end

-- L-935 point 28 (Features.AlertBadgeOpens, Motion.AlertTab) : par le bouton du HUD, l'onglet dont la pastille est allumée
-- (l'actuel s'il en a une, sinon Daily, Playtime puis Gift) ; coupé : le dernier onglet, comme avant. Pas par la zone du hub
-- ni par l'ouverture seule du Free Gift.
local function alertTab(): Tab
	local current = currentScreen()
	if current == nil then
		return tab
	end
	local status = readStatus()
	local picked = Motion.AlertTab(tab, { "Daily", "Playtime", "Gift" }, function(name: string): boolean
		if name == "Daily" then
			return dailyPending(status)
		elseif name == "Playtime" then
			return playtimePending(status)
		end
		return name == "Gift" and current.gift.page ~= nil and giftWaiting() -- même règle que la pastille de GiftTab
	end)
	return picked :: Tab
end

local function toggle()
	if isOpen then
		close()
	else
		tab = alertTab()
		open()
	end
end

-- Clément 14/12 (« Apres 10 min de jeu montrer la fentre free gift » ; Features.FreeGiftAutoOpen / FreeGiftAutoOpenDev, lu
-- à chaque vérification ; règle : Shared/FreeGiftAutoOpen) : après Rewards.GroupGift.AutoOpenSeconds s de jeu dans la
-- séance, la page Free Gift s'ouvre seule, une fois par séance : jamais pendant le tuto, ni par-dessus une autre fenêtre
-- ou un masque du HUD (ouverture de colis, poursuite, cinématique : elle attend), ni si le cadeau est pris. Coupé : rien.
local sessionStart = os.clock()
local giftAutoDone = false
local hudMask: any = nil -- Controllers/UI/HudMask, false s'il manque

local function maskActive(): boolean
	if hudMask == nil then
		local module = script.Parent:FindFirstChild("UI")
		module = if module then module:FindFirstChild("HudMask") else nil
		local ok, result = false, nil
		if module and module:IsA("ModuleScript") then
			ok, result = pcall(require, module :: any)
		end
		hudMask = if ok and type(result) == "table" and type((result :: any).IsActive) == "function" then result else false
	end
	return hudMask ~= false and hudMask.IsActive() == true
end

-- Cantin 22/12 (Features.OneOfferAtATime) : file commune, Controllers/UI/OfferGate ; nil s'il manque.
local offerGate: any = (function(): any
	local folder = script.Parent:FindFirstChild("UI")
	local module = if folder then folder:FindFirstChild("OfferGate") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local function autoOpenGift()
	if offerGate ~= nil and not isOpen then
		offerGate.Hide(AUTO_OFFER_KEY) -- page ouverte seule puis fermée ; sans effet sinon
	end
	if giftAutoDone or FreeGiftAutoOpen == nil or not (features.FreeGiftAutoOpen == true or (features.FreeGiftAutoOpenDev == true and isDevGame)) then
		return
	end
	local current = screen
	local due = FreeGiftAutoOpen.Due({
		On = true,
		Done = giftAutoDone,
		GiftOn = giftOn(),
		Claimed = localPlayer:GetAttribute(GIFT_CLAIM.ClaimedAttribute),
		PlayedSeconds = os.clock() - sessionStart,
		AfterSeconds = Rewards.GroupGift.AutoOpenSeconds,
		TutorialStep = localPlayer:GetAttribute("TutorialStep"),
		RewardsOpen = isOpen,
		OtherWindow = FreeGiftAutoOpen.OtherWindow(localPlayer:FindFirstChildOfClass("PlayerGui"), if current then current.gui else nil),
		Masked = maskActive(),
	})
	-- L-467 (8 ; Features.AutoOfferQueue / AutoOfferQueueDev, lu à chaque vérification) : une offre ouverte seule à la fois
	-- (Shared/AutoOffer : 3 min après la précédente, après le Starter Pack s'il attend). Coupé : comme avant.
	-- Cantin 22/12 : file commune allumée, elle décide seule (20 s après la précédente, 3 min entre deux offres, ordre fixe).
	local shared = offerGate ~= nil and offerGate.On()
	if shared then
		due = due and not offerGate.Busy(if current then current.gui else nil)
		offerGate.Want(AUTO_OFFER_KEY, due)
		if not due or not offerGate.Turn(AUTO_OFFER_KEY) then
			return
		end
	end
	local queue = not shared and due and AutoOffer ~= nil and (features.AutoOfferQueue == true or (features.AutoOfferQueueDev == true and isDevGame))
	if queue and not AutoOffer.CanOpen(AUTO_OFFER_KEY, os.clock()) then
		return
	end
	if due then
		tab = "Gift"
		open()
		giftAutoDone = isOpen -- écran absent : on réessaie au tour suivant
		if queue and isOpen then
			AutoOffer.Opened(AUTO_OFFER_KEY, os.clock())
		elseif shared and isOpen then
			offerGate.Show(AUTO_OFFER_KEY)
		end
	end
end

------------------------------------------------------------------------------
-- Bouton du HUD
------------------------------------------------------------------------------

local function bindHud(gui: Instance)
	if hudBound[gui] then
		return
	end
	local found = Find.path(gui, HUD_BUTTON)
	if found == nil or not found:IsA("GuiButton") then
		reportOnce("hud", `{HUD}.{HUD_BUTTON} introuvable ou pas un bouton : les récompenses ne s'ouvrent pas`)
		return
	end
	hudBound[gui] = true
	local alert = guiObject(found, HUD_ALERT)
	if alert then
		table.insert(alerts, alert)
	else
		reportOnce("alert", `{HUD}.{HUD_BUTTON}.{HUD_ALERT} introuvable : pas de pastille`)
	end
	Motion.Activated(found :: GuiButton):Connect(toggle)
	refresh()
end

-- Vague 50 (L-165 point 1, a160) : la zone du cadeau gratuit du hub (HubController) ouvre l'écran comme
-- RewardsButton, sans le refermer s'il est déjà ouvert.
function RewardsController.Open()
	if not isOpen then
		open()
	end
end

function RewardsController.GetState(): { Open: boolean, Tab: string, Day: number, DailyClaimed: boolean, PlaySeconds: number, Pending: boolean, WeeklyDays: number?, WeeklyReady: boolean, GiftClaimed: boolean, GiftReady: boolean, GiftLuckLeft: number }
	local status = readStatus()
	return {
		Open = isOpen,
		Tab = tab,
		Day = status.day,
		DailyClaimed = status.dailyClaimed,
		PlaySeconds = status.playSeconds,
		Pending = hasPending(status),
		WeeklyDays = status.weeklyDays,
		WeeklyReady = weeklyPending(status),
		GiftClaimed = giftClaimed(), -- 12/12 : Free Gift
		GiftReady = giftReady(),
		GiftLuckLeft = giftLuckLeft(),
	}
end

function RewardsController.Start()
	-- Peut attendre que le serveur ait créé les remotes.
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any

	for _, name in { ATTRIBUTES.Day, ATTRIBUTES.DailyClaimed, ATTRIBUTES.DailyLocked, ATTRIBUTES.PlayStart, ATTRIBUTES.PlayClaimed, ATTRIBUTES.WeeklyDays, ATTRIBUTES.WeeklyClaimed, ATTRIBUTES.RefZone } do
		localPlayer:GetAttributeChangedSignal(name):Connect(refresh)
	end
	-- 12/12 (Free Gift) : état du cadeau, chance en cours ; pris pendant la session (false → true) : ClaimFx et ClaimGift.
	local claimedBefore = localPlayer:GetAttribute(GIFT_CLAIM.ClaimedAttribute)
	localPlayer:GetAttributeChangedSignal(GIFT_CLAIM.ClaimedAttribute):Connect(function()
		local claimedNow = localPlayer:GetAttribute(GIFT_CLAIM.ClaimedAttribute)
		if claimedBefore == false and claimedNow == true then
			giftCelebrate()
		end
		claimedBefore = claimedNow
		refresh()
	end)
	for _, name in { GIFT_CLAIM.MemberAttribute, "GiftLuckEndsAt" } do
		localPlayer:GetAttributeChangedSignal(name):Connect(refresh)
	end
	if giftOn() then
		task.spawn(function()
			local groupId = giftGroupId()
			if groupId == 0 then
				return
			end
			local ok, info = pcall(function(): any
				return game:GetService("GroupService"):GetGroupInfoAsync(groupId)
			end)
			if ok and type(info) == "table" and type(info.Name) == "string" and info.Name ~= "" then
				giftGroupName = info.Name
			end
		end)
	end
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == SCREEN and child:IsA("ScreenGui") then
			bind(child :: ScreenGui)
		elseif child.Name == HUD and child:IsA("ScreenGui") then
			bindHud(child)
		end
	end)
	local existing = playerGui:FindFirstChild(SCREEN)
	if existing and existing:IsA("ScreenGui") then
		bind(existing :: ScreenGui)
	end
	local hud = playerGui:FindFirstChild(HUD)
	if hud and hud:IsA("ScreenGui") then
		bindHud(hud)
	end

	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < REFRESH then
			return
		end
		elapsed = 0
		checkLeave() -- L-843 point 2
		refresh()
		autoOpenGift() -- Clément 14/12 : Free Gift ouverte seule
	end)
	refresh()
end

return RewardsController

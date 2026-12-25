--!strict
-- HudController (DEV-021, client) : branche l'écran UI_HUD de Clément (contrat 2.2 ; liaison L-026
-- et L-027 ; Partie 1, sections 5.3, 5.5 et 7.1).
--
-- Rôle :
--   - Cash (« $11.1B »), Income (« +$1.2K/s »), Speed, Strength et Damage (« 1.4K ») : écrits au
--     format court (Shared/Format) depuis les attributs du Player posés par le serveur : Cash
--     (DataService), Income (DisplayService), WalkSpeed et Strength (StatsService), Damage
--     (ToolService). Le client n'envoie rien. Attribut pas encore posé (profil en cours de
--     chargement) : « … ».
--     Speed affiche la vitesse de marche (attribut WalkSpeed : 16 au départ, formule 5.1 avec le
--     trail), pas les points d'entraînement (attribut Speed) : c'est le nombre que comparent les
--     panneaux des vitrines, les arches et le message du vigile (décision d'Ironix, 2026-11-07).
--   - HeistTimer : chrono du braquage (« HEIST: 6s »), visible pendant un vol, masqué le reste du
--     temps. Vague 40 (Cantin, 2026-11-14) : pendant les coups sur la vitrine, le même élément montre le
--     chrono de police (« POLICE IN 8s », remote HeistTimer avec police = true), puis « HEIST » à la casse. Piloté par le remote HeistTimer(storeId, endsAt) que HeistController relaie (endsAt
--     en heure serveur, workspace:GetServerTimeNow() ; 0 = masquer). Plusieurs chronos à la fois
--     (deux magasins proches) : celui qui finit le plus tard, donc le plus récent. Masqué tant que le
--     joueur est poursuivi (ChaseController.IsChased) : « RUN! » prend sa place ; un chrono vu pendant la
--     poursuite ne revient plus pour ce vol, même quand elle finit avant lui (Cantin, 2026-11-13).
--   - GuardMeter et son enfant Fill : CACHÉS depuis le 2026-11-13 (Cantin, SHOW_GUARD_METER). Avant :
--     visibles pendant une poursuite (ChaseController, remote
--     ChaseState). Largeur de Fill = proximité du vigile : pleine à la distance de capture
--     (Balance.Guard.CatchDistance), vide à GiveUpLead studs d'avance (échelle de la jauge seulement :
--     le vigile n'abandonne plus, vague 23), linéaire entre les deux. Seule la largeur en Scale change.
--   - Battements de cœur sous Balance.Guard.HeartbeatDistance (ChaseController.IsClose) : le son
--     HEARTBEAT_SOUND de ReplicatedStorage/Assets/Sounds, en boucle ; silence s'il manque.
--   - NightCountdown (DEV-047) : depuis les attributs du Workspace posés par NightCycleService
--     (NightPhase, NightPhaseEndsAt, NightFallsAt, heures serveur) : le jour « Night in 7:42 »
--     (Night.DayCountdownText), pendant l'alerte « NIGHT FALLS IN 29s » (Night.WarningCountdownText),
--     la nuit « Dawn in 1:42 » (Night.NightCountdownText) ; « 45s » sous une minute. Phase pas
--     encore posée : « … ». Vague 70 (a230, L-189 point 2) : sur téléphone (tactile sans clavier), sa Position et son
--     AnchorPoint deviennent ses attributs PhonePosition et PhoneAnchorPoint (Clément, Config/Hud.NightPhone).
--   - L-1005 (Features.HudPerDevice) : une fois la pose de Clément faite, les places par appareil viennent de UI/HudDevice
--     (celle de NightCountdown comprise). Features.HidePlayerList : la liste des joueurs de Roblox est cachée.
--   - Plus de bouton BASE (vague 38, L-135 point 3, Clément le 2026-11-14 : « le bouton BASE n'existe plus ») :
--     ReturnBaseButton est sorti du contrat et n'est plus lu ici (s'il reste dans l'écran, caché par Clément, le
--     code n'y touche pas). Avant : un clic envoyait ReturnToBase et la recharge s'affichait (DEV-045).
--   - Cache les éléments des fonctions pas encore livrées (Config/Features) : RobuxShopButton,
--     IndexButton, RebirthButton, NightCountdown. Shop reste visible
--     pendant son aperçu (RobuxShopPreview : L-071, les trois boutons de gauche sont
--     visibles dès maintenant) ; leur clic est branché par RobuxShopController, IndexController et
--     RebirthController, pas ici.
--   - Vague 52 (a170) : la retenue du revenu pendant l'ouverture d'un colis en base (HoldIncome) est
--     retirée avec l'ouverture en base.
--   - Animations (DEV-052, module UI/Motion, valeurs dans Config/UiMotion) : Cash et Income
--     défilent de l'ancienne valeur à la nouvelle (Motion.Roll), au même format ; au premier
--     remplissage, la valeur s'écrit d'un coup. HeistTimer et GuardMeter apparaissent et
--     disparaissent par Motion.Show et Motion.Hide (un UIScale passager, créé et retiré par Motion).
--     HeistTimer (ou son enfant Box) sursaute à chaque seconde, avec un tic (TimerTick, L-091).
--   - Argent retenu (L-091 point 3) : GainController retient Cash (HoldCash) pendant qu'un gain vole
--     vers le compteur ; l'argent défile à l'arrivée de la case.
--   - Vague 59 (a190, L-182 point 4) : après un achat (toute baisse de l'attribut Cash hors retenue), Cash décompte
--     en Config/Hud.CashSpent.Time (Quint Out) au lieu du défilement court, et CashSpent (TextLabel rouge de
--     Clément, facultatif, caché) montre « -$X » le temps du décompte (achats rapprochés additionnés). Seul
--     point d'entrée du compteur d'argent : ce contrôleur (writeStat) ; les gains qui volent passent par HoldCash.
--     Menu, RightRail et boutons en situation : HudMenuController.
--   - Vague 64 (a213) : GainController retient aussi le nombre Speed (HoldSpeed) pendant que le « +X » du tapis vole
--     vers lui ; il monte à l'arrivée (Config/Hud.TrainGainFly).
-- Les éléments sont cherchés par leur nom parmi les descendants de l'écran (Contract/Find) : les
-- cadres autour (LeftRail, StatsPanel…) sont décoratifs et peuvent changer. Seuls les textes, la
-- visibilité et la largeur de Fill sont touchés (2.2, « Libre pour Ironix »), jamais un style ;
-- les effets de Motion sont passagers.
-- Roblox copie UI_HUD de StarterGui dans PlayerGui ; un écran recréé (ResetOnSpawn) est rebranché.
--
-- API (client) :
--   HudController.HoldCash(base) -> relâcher
--       Cash montre `base` jusqu'à l'appel de `relâcher` (voir plus bas, L-091 point 3).
--   HudController.SetNextCashRoll(info)
--       a317 (L-299) : à la prochaine écriture de Cash (dans la seconde qui suit, au relâchement), la hausse défile en `info`
--       (plaque vidée : ~0,3 s, Config/CashFlash.RollTime) au lieu d'UiMotion.Roll. Une seule fois.
--   HudController.HoldSpeed(base) -> relâcher
--       Vague 64 (a213) : pareil pour le nombre Speed (le « +X » du tapis qui vole jusqu'à lui, GainController).
--   HudController.IsPoliceTimerShown() -> boolean
--       L-898 : le bloc POLICE (chrono de police de HeistTimer) est à l'écran (TheftAlertController pose le bandeau en dessous).
--   HudController.IsHeistTimerShown() -> boolean
--       Le chrono « HEIST » est à l'écran (pour ZoneBannerController, qui attend sa fin ; Cantin, 2026-11-13).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Balance = require(Config:WaitForChild("Balance"))
local Features = require(Config:WaitForChild("Features"))
local Night = require(Config:WaitForChild("Night"))
local Potions = require(Config:WaitForChild("Potions"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Format = require(Shared:WaitForChild("Format"))
local MarkerSounds = require(Shared:WaitForChild("Anim"):WaitForChild("MarkerSounds"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))
-- L-1057 (Shared/MomentSounds, Features.MomentSounds) : Night_Warning. Absent : rien.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
local UiMotion = require(Config:WaitForChild("UiMotion"))
-- L-1005 : places du HUD par appareil (UI/HudDevice ; facultatif : faux arbres des bancs).
local HudDevice: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("HudDevice") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	if not ok then
		warn(`[HUD] UI/HudDevice en erreur : {result}`)
	end
	return if ok and type(result) == "table" then result else nil
end)()
-- Vague 59 (a190) : facultatif (bancs plus anciens sans Config/Hud) : sans lui, pas de décompte après un achat.
local hudConfigModule = Config:FindFirstChild("Hud")
local HudConfig: any = if hudConfigModule and hudConfigModule:IsA("ModuleScript") then require(hudConfigModule) :: any else nil
-- a486 : la renaissance est-elle allumée ? Config/Rebirths.Enabled (Features.Rebirth ; coupée avec la table 2 de
-- l'économie sans Features.RebirthBT). Module facultatif (bancs plus anciens) : sans lui, Features.Rebirth seul.
local REBIRTH_ENABLED: boolean = (function(): boolean
	local module = Config:FindFirstChild("Rebirths")
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and type((result :: any).Enabled) == "boolean" then
			return (result :: any).Enabled
		end
	end
	return Features.Rebirth == true
end)()

-- Ce que ce contrôleur utilise de HeistController (a10) et de ChaseController (a12).
type HeistApi = {
	OnTimer: (listener: (storeId: string, endsAt: number, police: boolean) -> ()) -> () -> (),
	GetTimers: () -> { [string]: number },
	IsPoliceTimer: ((storeId: string) -> boolean)?, -- vague 40 (facultatif : bancs plus anciens)
}
type ChaseApi = {
	IsChased: () -> boolean,
	GetDistance: () -> number?,
	IsClose: () -> boolean,
}

type Stat = {
	Attribute: string, -- attribut du Player, posé par le serveur
	Element: string, -- TextLabel du contrat 2.2
	Write: (value: number) -> string,
	Roll: boolean, -- le nombre défile d'une valeur à l'autre (DEV-052)
}

-- Écran branché.
type Hud = {
	gui: ScreenGui,
	stats: { [Stat]: TextLabel },
	written: { [Stat]: number }, -- dernier nombre écrit (départ du défilement) ; absent = premier remplissage
	heistTimer: TextLabel?,
	guardMeter: GuiObject?,
	fill: GuiObject?,
	fillSize: UDim2, -- taille de Fill posée par Clément : seule la largeur en Scale change
	nightCountdown: TextLabel?,
	cashSpent: TextLabel?, -- vague 59 : « -$X » après un achat (facultatif)
}

local SCREEN = "UI_HUD"

local STATS: { Stat } = {
	{ Attribute = "Cash", Element = "Cash", Write = Format.money, Roll = true },
	{ Attribute = "Income", Element = "Income", Write = Format.income, Roll = true },
	-- Rééquilibrage v2 (note equilibrage-v2-proposition.md, section 3) : « Speed » = Vitesse × trail (attribut
	-- ShownSpeed de StatsService), « Strength » = arme × aura (attribut Damage de ToolService ; sans la potion).
	-- Vague 42 (L-157 point 1, Clément) : « Damage » = la vraie force d'un coup, arme × aura × potion de force
	-- (DAMAGE_STAT, multiplié ici par potionFactor, comme WindowService × PotionService côté serveur).
	{ Attribute = "ShownSpeed", Element = "Speed", Write = Format.short, Roll = false },
	{ Attribute = "Damage", Element = "Strength", Write = Format.short, Roll = false },
	{ Attribute = "Damage", Element = "Damage", Write = Format.short, Roll = false },
}
local DAMAGE_STAT: Stat = STATS[5]

-- Vague 42 : potion de force active = attribut Potion_Strength du Player (PotionService : heure serveur de fin).
local STRENGTH_POTION = Potions.ById.Strength
local STRENGTH_POTION_ATTRIBUTE = Potions.AttributePrefix .. STRENGTH_POTION.Id
local strengthPotionOn = false -- dernier état écrit dans Damage

-- N3 (Cantin 21/12, Features.HudIdleLite / …Dev) : fin de la potion gardée au changement d'attribut (update).
local strengthPotionEndsAt: number? = nil
local function readStrengthPotion()
	local endsAt = Players.LocalPlayer:GetAttribute(STRENGTH_POTION_ATTRIBUTE)
	strengthPotionEndsAt = if type(endsAt) == "number" then endsAt else nil
end

local function strengthPotionActive(): boolean
	local endsAt = Players.LocalPlayer:GetAttribute(STRENGTH_POTION_ATTRIBUTE)
	return type(endsAt) == "number" and endsAt > Workspace:GetServerTimeNow()
end

-- Multiplicateur de la potion de force sur un coup (1 sans elle).
local function potionFactor(): number
	return if strengthPotionActive() then STRENGTH_POTION.Multiplier or 1 else 1
end

local INCOME_ATTRIBUTE = "Income" -- posé par DisplayService
local INCOME_STAT: Stat = STATS[2]
local CASH_STAT: Stat = STATS[1] -- retenu par HoldCash (GainController, L-091 point 3)
local SPEED_STAT: Stat = STATS[3] -- vague 64 (a213) : retenu par HoldSpeed (gain du tapis qui vole)
for _, stat in STATS do
	if stat.Attribute == INCOME_ATTRIBUTE then
		INCOME_STAT = stat
	elseif stat.Attribute == "Cash" then
		CASH_STAT = stat
	elseif stat.Element == "Speed" then
		SPEED_STAT = stat
	end
end

-- V0 proposé, absent du doc : durée max (s) d'une retenue de l'argent (une case vole en moins d'une
-- seconde, Config/UiMotion.CashFly) : filet de sécurité si elle n'était jamais relâchée.
local MAX_CASH_HOLD = 10
-- Chrono du vol : enfant facultatif de HeistTimer qui sursaute à chaque seconde (tableau de Clément,
-- « HeistTimer.Box », L-091 point 7) ; sans lui, HeistTimer lui-même.
local TIMER_BOX = "Box"
local TICK_INFO = TweenInfo.new(UiMotion.TimerTick.Time, UiMotion.TimerTick.Style, UiMotion.TimerTick.Direction)
-- Chrono rouge à TimerTick.RedBelow s ou moins (L-092 3c ; seuil « n <= 3 » du prototype feel2_proto.luau).
local TIMER_RED: Color3 = UiMotion.TimerTick.RedColor
-- Vague 42 (L-153, L-157 point 4) : couleur du chrono de police « POLICE IN 8s » (V0 dans Config/UiMotion).
local TIMER_POLICE: Color3 = UiMotion.TimerTick.PoliceColor
-- L-157 (posés par Clément le 2026-11-14) : UIGradient éteint de HeistTimer.Box, allumé pendant « POLICE IN » à la
-- place de Box.UIGradient, et attribut Color3 de HeistTimer pour le texte du chrono de police.
local POLICE_GRADIENT = "PoliceGradient"
local BOX_GRADIENT = "UIGradient"
local POLICE_TEXT_COLOR = "PoliceTextColor"

-- Éléments cachés tant que leur fonction n'existe pas (Config/Features, liaison L-026). Les boutons
-- Shop reste visible pendant son aperçu (L-071).
local GATED: { { Element: string, Enabled: boolean } } = {
	{ Element = "RobuxShopButton", Enabled = Features.RobuxShop or Features.RobuxShopPreview },
	{ Element = "IndexButton", Enabled = Features.Index },
	-- Visible dans Studio depuis le 2026-11-14 (L-159) : sans les réglages, l'engrenage ne doit rien montrer.
	{ Element = "SettingsButton", Enabled = Features.Settings },
	{ Element = "RebirthButton", Enabled = REBIRTH_ENABLED },
	{ Element = "NightCountdown", Enabled = Features.NightCycle },
	-- Vague 80 (a266) : boutons des quêtes et de la roue (facultatifs ; QuestController, WheelController).
	{ Element = "QuestsButton", Enabled = Features.Quests },
	{ Element = "WheelButton", Enabled = Features.Wheel },
}

-- V0 proposé, absent du doc : nom du son des battements de cœur (DEV-051), cherché comme les sons
-- des marqueurs (MarkerSounds.find : ReplicatedStorage/Assets/Sounds, sous-dossiers compris).
local HEARTBEAT_SOUND = "Chase_Heartbeat"
-- V0 proposé, absent du doc : texte d'une valeur pas encore posée par le serveur.
local UNKNOWN_TEXT = "…"

-- V0 proposé, absent du doc : texte du chrono « HEIST: 7s », en anglais (L-036). Chrono de police (vague 40,
-- Cantin 2026-11-14, lancé au premier coup sur une vitrine) : « POLICE IN 8s », V0 proposé en attendant le
-- choix de Clément (L-153 ; même élément HeistTimer, aucun UI_HUD.PoliceTimer dans le contrat).
-- L-898 (Features.TheftAlertV4 / …Dev, lu à chaque seconde) : « POLICE » sur une ligne puis « 9s » dessous.
local function policeTwoLines(): boolean
	local module = ReplicatedStorage:FindFirstChild("Shared")
	module = if module then module:FindFirstChild("LiveFeatures") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, on = pcall(function(): any
		return (require(module :: any) :: any).On("TheftAlertV4")
	end)
	return ok and on == true
end

local function timerText(seconds: number, police: boolean): string
	if police then
		if policeTwoLines() then
			return `POLICE\n{seconds}s`
		end
		return `POLICE IN {seconds}s`
	end
	return `HEIST: {seconds}s`
end

-- Attributs posés par le serveur (mêmes noms dans NightCycleService).
local PHASE_ATTRIBUTE = "NightPhase"
local ENDS_AT_ATTRIBUTE = "NightPhaseEndsAt"
local FALLS_AT_ATTRIBUTE = "NightFallsAt"

-- Durée restante : « 7:42 » à partir d'une minute, « 45s » en dessous (secondes arrondies vers le haut).
local function clockText(seconds: number): string
	local s = math.max(0, math.ceil(seconds - 1e-6))
	if s >= 60 then
		return string.format("%d:%02d", s // 60, s % 60)
	end
	return `{s}s`
end

local IS_STUDIO = RunService:IsStudio()
local CATCH_DISTANCE: number = Balance.Guard.CatchDistance
local GIVE_UP_LEAD: number = Balance.Guard.GiveUpLead

local HudController = {}

local localPlayer = Players.LocalPlayer
local heist: HeistApi? = nil
local chase: ChaseApi? = nil
local hud: Hud? = nil
local shownCountdown: string? = nil -- texte affiché par NightCountdown
local timers: { [string]: number } = {} -- storeId → endsAt (heure serveur)
-- Chronos vus pendant une poursuite (storeId → leur endsAt) : plus jamais montrés pour ce vol (Cantin,
-- 2026-11-13). Un nouveau chrono du même magasin (autre endsAt, nouvelle casse) se montre de nouveau.
local muted: { [string]: number } = {}
local shownSeconds: number? = nil -- secondes affichées par HeistTimer ; nil = masqué
local policeTimers: { [string]: boolean } = {} -- storeId → chrono de police (vague 40)
local shownPolice = false -- HeistTimer montre le chrono de police
-- Couleur d'origine du texte de HeistTimer, gardée pendant qu'il est rouge (clés faibles : écran remplacé).
local timerColors: { [TextLabel]: Color3 } = setmetatable({}, { __mode = "k" }) :: any
local chased = false -- GuardMeter affiché
local SHOW_GUARD_METER = false -- Cantin, 2026-11-13 : jauge de distance au vigile retirée (voir updateGuardMeter)
local heartbeatOn = false
local heartbeatSound: Sound? = nil
local warned: { [string]: boolean } = {}

type IncomeHold = { base: any, expiresAt: number }
local incomeSeen: any = nil -- dernière valeur d'Income traitée par ce contrôleur
local incomeTracked = false -- incomeSeen suit l'attribut (Start est passé)
-- Retenues de l'argent (HoldCash) : chacune garde l'argent d'avant un gain qui vole vers le compteur.
local cashHolds: { IncomeHold } = {}
-- a317 (L-299) : défilement du prochain relâchement de l'argent (SetNextCashRoll), valable jusqu'à expiresAt.
local nextCashRoll: { info: TweenInfo, expiresAt: number }? = nil
-- Vague 64 (a213) : retenues du nombre Speed (HoldSpeed), comme celles de l'argent.
local speedHolds: { IncomeHold } = {}

local function warnOnce(key: string, message: string)
	if IS_STUDIO and not warned[key] then
		warned[key] = true
		warn(message)
	end
end

-- Contrôleur voisin (même dossier), ou nil s'il manque.
local function sibling(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		warnOnce(name, `[HUD] {name} absent : la partie du HUD qui en dépend reste cachée`)
		return nil
	end
	local ok, result = pcall(require, module)
	if ok and type(result) == "table" then
		return result
	end
	warnOnce(name, `[HUD] {name} : require impossible ({result}) ; la partie du HUD qui en dépend reste cachée`)
	return nil
end

-- Élément `name` de `root`, de la classe `class`, ou nil (un avertissement par élément, en Studio ;
-- le ContractChecker le signale aussi).
local function element(root: Instance, name: string, class: string): Instance?
	local found = Find.path(root, name)
	if found ~= nil and found:IsA(class) then
		return found
	end
	local where = `{root.Name}.{name}`
	warnOnce(where, if found then `[HUD] {where} n'est pas un {class} : ignoré` else `[HUD] {where} introuvable : ignoré`)
	return nil
end

-- Argent dépensé (vague 59, L-182 point 4) ---------------------------------------------------

local SPENT: any = if HudConfig then HudConfig.CashSpent else nil
local SPENT_INFO: TweenInfo? = if SPENT then TweenInfo.new(SPENT.Time, SPENT.Style, SPENT.Direction) else nil
local spentAmount = 0 -- dépensé depuis le début du décompte en cours
local spentToken = 0

-- « -$X » dans CashSpent pendant le décompte ; un achat de plus s'ajoute et repart pour une durée complète.
local function showSpent(current: Hud, amount: number)
	local label = current.cashSpent
	if label == nil or SPENT == nil or amount <= 0 then
		return
	end
	spentAmount += amount
	spentToken += 1
	local token = spentToken
	label.Text = `{SPENT.Prefix}{Format.money(spentAmount)}`
	label.Visible = true
	task.delay(SPENT.Time + SPENT.Hold, function()
		if spentToken ~= token then
			return -- un autre achat a relancé le décompte
		end
		spentAmount = 0
		label.Visible = false
	end)
end

-- Valeurs -------------------------------------------------------------------------------------

-- Dernière valeur d'Income connue de ce contrôleur (avant Start : celle du Player).
local function latestIncome(): any
	return if incomeTracked then incomeSeen else localPlayer:GetAttribute(INCOME_ATTRIBUTE)
end

local function writeStat(stat: Stat)
	local current = hud
	local label = if current then current.stats[stat] else nil
	if current == nil or label == nil then
		return
	end
	local value = if stat == INCOME_STAT
		then latestIncome()
		elseif stat == CASH_STAT and cashHolds[1] ~= nil then cashHolds[1].base
		elseif stat == SPEED_STAT and speedHolds[1] ~= nil then speedHolds[1].base
		else localPlayer:GetAttribute(stat.Attribute)
	if stat == DAMAGE_STAT then
		local factor = potionFactor()
		strengthPotionOn = factor ~= 1
		if type(value) == "number" then
			value *= factor
		end
		-- Vague 56 (a181, L-166 Q4, Clément) : Damage et DamageIcon (facultatif) montrés seulement pendant la potion.
		label.Visible = strengthPotionOn
		local icon = Find.path(current.gui, "DamageIcon")
		if icon and icon:IsA("GuiObject") then
			icon.Visible = strengthPotionOn
		end
	end
	if type(value) ~= "number" then
		Motion.StopRoll(label)
		current.written[stat] = nil
		label.Text = UNKNOWN_TEXT
	elseif stat.Roll then
		local previous = current.written[stat]
		-- Vague 59 : une baisse de l'argent (achat), hors retenue, décompte lentement et montre CashSpent.
		local info: TweenInfo? = nil
		if stat == CASH_STAT and SPENT_INFO ~= nil and cashHolds[1] == nil and previous ~= nil and value < previous then
			info = SPENT_INFO
			showSpent(current, previous - value)
		end
		-- a317 (L-299) : hausse de l'argent au relâchement d'une plaque vidée : défilement de SetNextCashRoll.
		local roll = nextCashRoll
		if stat == CASH_STAT and roll ~= nil then
			nextCashRoll = nil
			if os.clock() <= roll.expiresAt and previous ~= nil and value > previous then
				info = roll.info
			end
		end
		Motion.Roll(label, previous, value, stat.Write, info)
		current.written[stat] = value
	else
		label.Text = stat.Write(value)
	end
end

-- Filet de sécurité : relâche les retenues trop vieilles.
local function expireHolds()
	if #cashHolds > 0 then
		local now = os.clock()
		local expired = false
		for index = #cashHolds, 1, -1 do
			if cashHolds[index].expiresAt <= now then
				table.remove(cashHolds, index)
				expired = true
			end
		end
		if expired then
			warnOnce("cashHold", `[HUD] argent retenu plus de {MAX_CASH_HOLD} s : relâché (GainController ne l'a pas fait)`)
			writeStat(CASH_STAT)
		end
	end
	-- Vague 64 (a213) : même filet pour le nombre Speed.
	if #speedHolds > 0 then
		local now = os.clock()
		local expired = false
		for index = #speedHolds, 1, -1 do
			if speedHolds[index].expiresAt <= now then
				table.remove(speedHolds, index)
				expired = true
			end
		end
		if expired then
			warnOnce("speedHold", `[HUD] Speed retenu plus de {MAX_CASH_HOLD} s : relâché (GainController ne l'a pas fait)`)
			writeStat(SPEED_STAT)
		end
	end
end

-- L-091 point 3 : Cash garde `base` (l'argent d'avant un gain) jusqu'à l'appel de `relâcher`, quand
-- la case qui vole arrive au compteur ; puis il défile jusqu'à l'argent réel. Plusieurs retenues :
-- Cash montre la base de la plus ancienne encore active. Une retenue oubliée se relâche toute seule
-- au bout de MAX_CASH_HOLD s. `relâcher` est sans effet la deuxième fois.
function HudController.IsHeistTimerShown(): boolean
	return shownSeconds ~= nil
end

function HudController.IsPoliceTimerShown(): boolean
	return shownSeconds ~= nil and shownPolice
end

function HudController.HoldCash(base: number): () -> ()
	local hold: IncomeHold = { base = base, expiresAt = os.clock() + MAX_CASH_HOLD }
	table.insert(cashHolds, hold)
	writeStat(CASH_STAT)
	return function()
		local index = table.find(cashHolds, hold)
		if index then
			table.remove(cashHolds, index)
			writeStat(CASH_STAT)
		end
	end
end

function HudController.SetNextCashRoll(info: TweenInfo)
	nextCashRoll = { info = info, expiresAt = os.clock() + 1 }
end

-- Vague 64 (a213) : comme HoldCash, pour le nombre Speed : il montre `base` (la Speed affichée d'avant un gain du tapis)
-- jusqu'à l'arrivée du « +X » qui vole vers lui (GainController) ; plusieurs retenues : la base de la plus ancienne.
function HudController.HoldSpeed(base: number): () -> ()
	local hold: IncomeHold = { base = base, expiresAt = os.clock() + MAX_CASH_HOLD }
	table.insert(speedHolds, hold)
	writeStat(SPEED_STAT)
	return function()
		local index = table.find(speedHolds, hold)
		if index then
			table.remove(speedHolds, index)
			writeStat(SPEED_STAT)
		end
	end
end

-- Chrono du braquage --------------------------------------------------------------------------

local function onTimer(storeId: string, endsAt: number, police: boolean?)
	if endsAt > 0 then
		timers[storeId] = endsAt
		if police == true then
			policeTimers[storeId] = true
		else
			policeTimers[storeId] = nil
		end
	else
		timers[storeId] = nil
		policeTimers[storeId] = nil
		muted[storeId] = nil
	end
end

local function updateHeistTimer(current: Hud)
	local label = current.heistTimer
	if label == nil then
		return
	end
	local now = Workspace:GetServerTimeNow()
	-- Cantin, 2026-11-13 : jamais « HEIST » pendant « RUN! » (UI_Chase.RunBanner est au même endroit, en haut
	-- au centre), et plus jamais pour ce vol une fois RUN! apparu : un chrono vu pendant une poursuite reste
	-- masqué jusqu'à sa fin, même après la poursuite (capture, objet tombé).
	local api = chase
	local hidden = api ~= nil and api.IsChased()
	local endsAt: number? = nil
	local police = false
	for storeId, at in timers do
		if at <= now then
			timers[storeId] = nil -- fini : le rideau est tombé
			policeTimers[storeId] = nil
			muted[storeId] = nil
		else
			if hidden then
				muted[storeId] = at
			end
			if muted[storeId] ~= at and (endsAt == nil or at > endsAt) then
				endsAt = at
				police = policeTimers[storeId] == true
			end
		end
	end
	local seconds = if endsAt and not hidden then math.ceil(endsAt - now) else nil
	if seconds == nil then
		police = false
	end
	if seconds == shownSeconds and police == shownPolice then
		return
	end
	local ticking = seconds ~= nil and shownSeconds ~= nil -- déjà affiché : une seconde de moins
	shownSeconds = seconds
	shownPolice = police
	-- L-092 3c : rouge sous le seuil, couleur d'origine sinon (fin du vol, chrono remonté). Vague 42 (L-153 et
	-- L-157 point 4, Clément) : « POLICE IN 8s » en rouge (UiMotion.TimerTick.PoliceColor) tout le temps du chrono
	-- de police ; la couleur de Clément, lue sur l'élément au branchement (bind), revient pour « HEIST ».
	-- Vague 51 (a165) : couleurs touchées seulement s'il reste des secondes ; à la fin, le dernier texte garde
	-- les siennes pendant le fondu (plus de retour au jaune pendant Motion.Hide).
	local original: Color3 = timerColors[label] or label.TextColor3
	timerColors[label] = original
	if seconds ~= nil then
		-- L-157 (Clément) : pendant « POLICE IN », Box.PoliceGradient allumé à la place de Box.UIGradient et
		-- texte en HeistTimer@PoliceTextColor (UiMotion.TimerTick.PoliceColor sans l'attribut) ; tout revient
		-- pour « HEIST ». Gradients facultatifs : sans eux, seule la couleur du texte change.
		local box = label:FindFirstChild(TIMER_BOX, true)
		local policeGradient = if box then box:FindFirstChild(POLICE_GRADIENT) else nil
		if box and policeGradient and policeGradient:IsA("UIGradient") then
			policeGradient.Enabled = police
			local normal = box:FindFirstChild(BOX_GRADIENT)
			if normal and normal:IsA("UIGradient") then
				normal.Enabled = not police
			end
		end
		if police then
			local custom = label:GetAttribute(POLICE_TEXT_COLOR)
			label.TextColor3 = if typeof(custom) == "Color3" then custom else TIMER_POLICE
		elseif seconds <= UiMotion.TimerTick.RedBelow then
			label.TextColor3 = TIMER_RED
		else
			label.TextColor3 = original
		end
	end
	if seconds then
		label.Text = timerText(seconds, police)
		Motion.Show(label)
		if ticking then
			-- TimerTick (L-091 point 7) : sursaut et tic à chaque seconde.
			local box = label:FindFirstChild(TIMER_BOX, true)
			local target: GuiObject = if box and box:IsA("GuiObject") then box :: GuiObject else label
			Motion.Pop(target, UiMotion.TimerTick.From, TICK_INFO)
			Motion.PlaySound(UiMotion.TimerTick.Sound)
		end
	else
		Motion.Hide(label)
	end
end

-- Poursuite -----------------------------------------------------------------------------------

-- 1 = le vigile vous attrape, 0 = il est à GiveUpLead studs ou plus.
local function proximity(distance: number): number
	return math.clamp((GIVE_UP_LEAD - distance) / (GIVE_UP_LEAD - CATCH_DISTANCE), 0, 1)
end

local function setFill(current: Hud, fraction: number)
	local fill = current.fill
	if fill then
		local size = current.fillSize
		fill.Size = UDim2.new(fraction, size.X.Offset, size.Y.Scale, size.Y.Offset)
	end
end

local function updateGuardMeter(current: Hud)
	-- Cantin, 2026-11-13 : la jauge de distance au vigile n'est plus montrée (elle n'a plus de sens avec la
	-- règle du braquage de L-118). GuardMeter reste dans l'UI de Clément, caché ; le reste de la
	-- poursuite (RUN!, battements de cœur, musique) ne change pas.
	if not SHOW_GUARD_METER then
		return
	end
	local api = chase
	local active = api ~= nil and api.IsChased()
	if active ~= chased then
		chased = active
		local meter = current.guardMeter
		if meter then
			if active then
				Motion.Show(meter)
			else
				Motion.Hide(meter)
			end
		end
		if active then
			setFill(current, 0) -- jusqu'à la première mesure
		end
	end
	if api == nil or not active then
		return
	end
	local distance = api.GetDistance()
	if distance then
		setFill(current, proximity(distance))
	end
end

-- Battements de cœur, en boucle tant que le vigile est tout près.
local function setHeartbeat(on: boolean)
	if on == heartbeatOn then
		return
	end
	heartbeatOn = on
	if on and heartbeatSound == nil then
		local template = MarkerSounds.find(HEARTBEAT_SOUND)
		if template then
			local sound = template:Clone() :: Sound
			sound.Looped = true
			sound.Parent = SoundService -- son 2D, pour le joueur local seulement
			heartbeatSound = sound
		else
			warnOnce(
				HEARTBEAT_SOUND,
				`[HUD] son « {HEARTBEAT_SOUND} » absent de ReplicatedStorage/Assets/Sounds (DEV-051) : battements de cœur muets`
			)
		end
	end
	local sound = heartbeatSound
	if sound == nil then
		return
	end
	if on then
		sound:Play()
	else
		sound:Stop()
	end
end

-- Cycle jour / nuit ---------------------------------------------------------------------------

-- Instant (heure serveur) où le nombre de secondes affiché pour `at` baisse d'un cran : les secondes
-- affichées valent ceil(at − now − 1e-6), elles passent de s à s − 1 quand now atteint at − 1e-6 − (s − 1).
-- math.huge à 0 s : plus rien ne change avant le prochain attribut.
local function nextSecondAt(at: number, now: number): number
	local s = math.ceil(at - now - 1e-6)
	if s <= 0 then
		return math.huge
	end
	return at - 1e-6 - (s - 1)
end

-- Texte du compte à rebours, et l'instant où il changera (sans nouvel attribut).
local function countdownText(now: number): (string, number)
	local phase = Workspace:GetAttribute(PHASE_ATTRIBUTE)
	local endsAt = Workspace:GetAttribute(ENDS_AT_ATTRIBUTE)
	if type(endsAt) ~= "number" then
		return UNKNOWN_TEXT, math.huge
	end
	if phase == "Day" then
		local fallsAt = Workspace:GetAttribute(FALLS_AT_ATTRIBUTE)
		local at = if type(fallsAt) == "number" then fallsAt else endsAt + Night.WarningDuration
		return string.format(Night.DayCountdownText, clockText(at - now)), nextSecondAt(at, now)
	elseif phase == "Warning" then
		return string.format(Night.WarningCountdownText, math.max(0, math.ceil(endsAt - now - 1e-6))), nextSecondAt(endsAt, now)
	elseif phase == "Night" then
		return string.format(Night.NightCountdownText, clockText(endsAt - now)), nextSecondAt(endsAt, now)
	end
	return UNKNOWN_TEXT, math.huge
end

-- Vague 39 (optimisation téléphone, audit perf-telephone.md, correction 4) : le texte n'est recalculé
-- (3 attributs lus, string.format) que quand la seconde affichée change, qu'un attribut de phase
-- change, qu'un nouvel écran est branché ou que l'heure serveur recule ; avant, à chaque image.
local countdownDirty = true -- attribut de phase changé ou écran rebranché : à recalculer
local countdownChangesAt = math.huge -- heure serveur où le texte affiché change de seconde
local countdownComputedAt = -math.huge -- heure serveur du dernier calcul

local function updateNightCountdown(current: Hud, now: number)
	local label = current.nightCountdown
	if label == nil then
		return
	end
	if not countdownDirty and now < countdownChangesAt and now >= countdownComputedAt then
		return
	end
	countdownDirty = false
	countdownComputedAt = now
	local text, changesAt = countdownText(now)
	countdownChangesAt = changesAt
	if text ~= shownCountdown then
		shownCountdown = text
		label.Text = text
	end
end

-- L-1057 : « NIGHT FALLS IN 30s » sonne au passage du jour à l'alerte, une fois par nuit ; pas à l'arrivée d'un joueur pendant
-- l'alerte, ni pendant le tuto (comme l'annonce du serveur, NightCycleService).
local phaseSeen: any = nil
local function nightWarning()
	local before = phaseSeen
	phaseSeen = Workspace:GetAttribute(PHASE_ATTRIBUTE)
	local step = localPlayer:GetAttribute("TutorialStep")
	if moments and before == "Day" and phaseSeen == "Warning" and not (type(step) == "number" and step > 0) then
		moments.Play("Night_Warning")
	end
end

-- Écran ---------------------------------------------------------------------------------------

-- Vague 70 : écran tactile sans clavier (règle d'HotbarController). Service lu à l'appel et protégé : false sans lui.
local function isPhone(): boolean
	local ok, phone = pcall(function(): boolean
		local inputs = game:GetService("UserInputService")
		return inputs.TouchEnabled and not inputs.KeyboardEnabled
	end)
	return ok and phone == true
end

-- Cantin (05/12, retour testeur n°16) : sur téléphone, les colonnes tactiles de Clément (LeftRailTouch, RightRailTouch,
-- boutons d'au moins 44 px) à la place de celles du PC ; ailleurs, l'inverse. Features.HudTouchRails / …Dev.
local RAIL_PAIRS = { { "LeftRail", "LeftRailTouch" }, { "RightRail", "RightRailTouch" } }
local function touchRailsOn(): boolean
	local ok, ids = pcall(function(): any
		if Config:FindFirstChild("ProductIds") == nil then
			return nil -- faux arbre d'un banc : pas de jeu DEV
		end
		return require(Config:WaitForChild("ProductIds")) :: any
	end)
	return Features.HudTouchRails == true
		or (Features.HudTouchRailsDev == true and ok and type(ids) == "table" and ids.IsDev == true)
end
local function applyRails(gui: ScreenGui)
	if not touchRailsOn() then
		return
	end
	local phone = isPhone()
	for _, pair in RAIL_PAIRS do
		local pc, touch = gui:FindFirstChild(pair[1]), gui:FindFirstChild(pair[2])
		if pc and touch and pc:IsA("GuiObject") and touch:IsA("GuiObject") then
			pc.Visible = not phone
			touch.Visible = phone
		end
	end
end

local function bind(gui: ScreenGui)
	applyRails(gui)
	if HudDevice then
		HudDevice.Bind(gui)
	end
	pcall(function() -- clavier branché ou retiré (tablette) : on refait le choix ; protégé pour les faux arbres des bancs
		local inputs = game:GetService("UserInputService")
		inputs:GetPropertyChangedSignal("KeyboardEnabled"):Connect(function()
			applyRails(gui)
		end)
		inputs:GetPropertyChangedSignal("TouchEnabled"):Connect(function()
			applyRails(gui)
		end)
	end)
	local stats: { [Stat]: TextLabel } = {}
	for _, stat in STATS do
		local label = element(gui, stat.Element, "TextLabel")
		if label then
			stats[stat] = label :: TextLabel
		end
	end
	local heistTimer = element(gui, "HeistTimer", "TextLabel") :: TextLabel?
	local meter = element(gui, "GuardMeter", "GuiObject") :: GuiObject?
	local fill = if meter then element(meter, "Fill", "GuiObject") :: GuiObject? else nil
	if meter and not SHOW_GUARD_METER then
		meter.Visible = false -- jauge retirée (Cantin, 2026-11-13) : cachée même si Clément la laisse visible
	end

	for _, gate in GATED do
		-- Tous les exemplaires (L-099 point 1 : boutons de LeftRail et de LeftRailTouch).
		local targets: { Instance } = if gate.Enabled then {} else Find.all(gui, gate.Element)
		for _, target in targets do
			if target:IsA("GuiObject") then
				target.Visible = false
			end
		end
	end

	-- Effet « pop » au survol de chaque bouton fixe du HUD (Shop, Index, Rebirth, Invite, Rewards).
	for _, inst in gui:GetDescendants() do
		if inst:IsA("GuiButton") then
			Motion.Hover(inst)
		end
	end

	local nightCountdown = if Features.NightCycle then element(gui, "NightCountdown", "TextLabel") :: TextLabel? else nil
	-- Vague 70 (a230, L-189 point 2) : sur téléphone (tactile sans clavier), la place de téléphone de Clément
	-- (attributs PhonePosition et PhoneAnchorPoint de NightCountdown) ; sinon, ou sans eux, sa place à lui.
	local phone: any = if HudConfig then HudConfig.NightPhone else nil
	if nightCountdown and phone and isPhone() and not (HudDevice and HudDevice.Ready()) then
		local position = nightCountdown:GetAttribute(phone.PositionAttribute)
		local anchor = nightCountdown:GetAttribute(phone.AnchorAttribute)
		if typeof(position) == "UDim2" then
			nightCountdown.Position = position
		end
		if typeof(anchor) == "Vector2" then
			nightCountdown.AnchorPoint = anchor
		end
	end
	shownCountdown = nil
	countdownDirty = true

	-- Chrono et jauge masqués jusqu'à la prochaine image (update les affiche s'il le faut).
	if heistTimer then
		heistTimer.Visible = false
		-- Vague 42 : couleur de Clément gardée avant tout rouge (jamais écrite en dur).
		local kept: Color3? = timerColors[heistTimer]
		if not kept then
			timerColors[heistTimer] = heistTimer.TextColor3
		end
	end
	if meter then
		meter.Visible = false
	end
	shownSeconds = nil
	chased = false
	-- Vague 59 : CashSpent (facultatif, sans avertissement : le nouveau HUD n'est pas encore construit) caché.
	local spentFound = if SPENT then Find.path(gui, SPENT.Element) else nil
	local cashSpent: TextLabel? = if spentFound and spentFound:IsA("TextLabel") then spentFound :: TextLabel else nil
	if cashSpent then
		cashSpent.Visible = false
	end
	spentAmount = 0
	spentToken += 1

	hud = {
		gui = gui,
		stats = stats,
		written = {},
		heistTimer = heistTimer,
		guardMeter = meter,
		fill = fill,
		fillSize = if fill then fill.Size else UDim2.new(),
		nightCountdown = nightCountdown,
		cashSpent = cashSpent,
	}
	for _, stat in STATS do
		writeStat(stat)
	end
end

-- N3 (Features.HudIdleLite / …Dev) : sans chrono, sans retenue et sans jauge montrée, update ne fait plus que comparer
-- l'heure serveur (lue une fois) aux deux échéances connues (fin de la potion, seconde suivante du compte à rebours).
-- Mêmes textes à la même image. Coupé : comme avant.
local idleLite: () -> boolean = function(): boolean
	return false
end

local function updateLite(current: Hud)
	local now = Workspace:GetServerTimeNow()
	local potion = strengthPotionEndsAt
	if (potion ~= nil and potion > now) ~= strengthPotionOn then
		writeStat(DAMAGE_STAT)
	end
	if shownSeconds ~= nil or shownPolice or next(timers) ~= nil then
		updateHeistTimer(current)
	end
	if SHOW_GUARD_METER then
		updateGuardMeter(current)
	end
	updateNightCountdown(current, now)
end

local function update()
	expireHolds()
	local api = chase
	setHeartbeat(api ~= nil and api.IsClose())
	local current = hud
	if current == nil or current.gui.Parent == nil then
		return
	end
	if idleLite() then
		updateLite(current)
		return
	end
	-- Vague 42 : fin (ou début) de la potion de force sans nouvel attribut : Damage réécrit.
	if strengthPotionActive() ~= strengthPotionOn then
		writeStat(DAMAGE_STAT)
	end
	updateHeistTimer(current)
	updateGuardMeter(current)
	local now = Workspace:GetServerTimeNow()
	updateNightCountdown(current, now)
end

function HudController.Start()
	heist = sibling("HeistController")
	chase = sibling("ChaseController")
	if HudDevice then
		HudDevice.HidePlayerList()
	end

	incomeSeen = localPlayer:GetAttribute(INCOME_ATTRIBUTE)
	incomeTracked = true
	for _, stat in STATS do
		localPlayer:GetAttributeChangedSignal(stat.Attribute):Connect(function()
			if stat == INCOME_STAT then
				incomeSeen = localPlayer:GetAttribute(INCOME_ATTRIBUTE)
			end
			writeStat(stat)
		end)
	end
	pcall(function() -- facultatif (faux arbres des bancs) : absent, comme avant
		idleLite = (require((Shared :: any):FindFirstChild("PerfLite")) :: any).Watch("HudIdleLite")
	end)
	readStrengthPotion()
	localPlayer:GetAttributeChangedSignal(STRENGTH_POTION_ATTRIBUTE):Connect(function()
		readStrengthPotion()
		writeStat(DAMAGE_STAT)
	end)

	local heistApi = heist
	if heistApi then
		heistApi.OnTimer(onTimer)
		local isPolice = heistApi.IsPoliceTimer
		for storeId, endsAt in heistApi.GetTimers() do
			onTimer(storeId, endsAt, isPolice ~= nil and isPolice(storeId))
		end
	end

	-- Vague 39 : le compte à rebours est recalculé quand une de ses trois valeurs change.
	phaseSeen = Workspace:GetAttribute(PHASE_ATTRIBUTE)
	for _, attribute in { PHASE_ATTRIBUTE, ENDS_AT_ATTRIBUTE, FALLS_AT_ATTRIBUTE } do
		Workspace:GetAttributeChangedSignal(attribute):Connect(function()
			countdownDirty = true
			nightWarning()
		end)
	end
	RunService.Heartbeat:Connect(update)

	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == SCREEN and child:IsA("ScreenGui") then
			bind(child)
		end
	end)
	local existing = playerGui:FindFirstChild(SCREEN)
	if existing and existing:IsA("ScreenGui") then
		bind(existing)
	end
end

return HudController

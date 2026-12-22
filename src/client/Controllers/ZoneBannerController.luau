--!strict
-- ZoneBannerController (client) : le bandeau d'entrée de zone de Clément, UI_ZoneBanner (liaison L-110,
-- contrat UI 2.2). Quand le joueur local passe une arche ZoneGate vers une autre zone (dans un sens
-- comme dans l'autre : ZoneGateController.OnZoneChanged), l'écran s'allume quelques secondes avec un
-- fondu, puis s'éteint. Rien pour le hub (zone 0), rien à l'arrivée dans le jeu. Rien n'est envoyé au
-- serveur.
--
-- Textes, en anglais, valeurs de Config/Zones (section 4) :
--   Banner.ZoneName  la ville de la zone (Zones[n].City : « LONDON », « TOKYO »…) ; zone sans ville
--                    (la zone 1, en attendant le nom de Clément) : son Theme en capitales (« MINI MART ») ;
--   Advice.Speed     « Speed 22 »   } le mot et le chiffre, au format du jeu (Format.short : « 40K ») ;
--   Advice.Damage    « Damage 40K » } choix de Cantin (L-132, revient sur L-127 point 1) ; mêmes valeurs,
--                                     même règle et mêmes couleurs que les panneaux des magasins (Shared/AdvicePanel) ;
--   Advice.SpeedBonus  Cantin 22/12, facultatif (Contract/UI) : bonus de Speed de la zone, écrit pour une zone qui en donne un
--                    (Formulas.ZoneSpeedBonus), zone 7 allumée ; caché sinon ;
--   Difficulty       « Easy », « Medium » ou « Hard » : la moins bonne des deux couleurs du joueur
--                    (vert, orange, rouge), et le texte prend cette couleur.
-- Les couleurs sont refaites si les attributs Damage ou WalkSpeed du joueur changent pendant que le
-- bandeau est allumé.
--
-- Fondu (Config/UiMotion.ZoneBanner : FadeIn, Hold, FadeOut) : l'écran n'a pas de CanvasGroup, donc
-- chaque transparence de l'écran (fond, texte, contour du texte, image, UIStroke) va de 1 à la valeur
-- de Clément, y reste, puis repart à 1 ; à la fin l'écran est éteint (Enabled = false) et toutes les
-- transparences sont remises comme Clément les a faites. Un nouveau passage pendant que le bandeau est
-- allumé change les textes et repart pour une durée complète depuis l'opacité en cours.
-- Seuls Enabled, ces transparences pendant le fondu, les 4 textes et la couleur du texte de Speed,
-- Damage et Difficulty sont touchés : ni taille, ni position, ni style de Clément.
--
-- Jamais par-dessus les autres bandeaux du haut (Cantin, 2026-11-13 ; note chevauchements-ui, 1.1, 1.2, 2.1) :
--   - pendant RUN! (ChaseController.IsChased) ou l'alerte « on vole ta boutique »
--     (TheftAlertController.IsShown) : un passage d'arche ne montre rien, ni pendant ni après ;
--   - pendant le chrono « HEIST » (HudController.IsHeistTimerShown) : le bandeau attend la fin du chrono,
--     puis s'affiche si le joueur est toujours dans cette zone (ZoneGateController.GetZone) et que ni
--     RUN! ni l'alerte ne sont à l'écran à ce moment-là ; un nouveau passage pendant l'attente remplace
--     la zone attendue (un passage pendant RUN! ou l'alerte l'annule) ;
--   - un bandeau déjà allumé quand l'un des trois apparaît s'efface tout de suite, par son fondu de
--     sortie (FadeOut, depuis l'opacité en cours), sans revenir après.
-- Ces trois contrôleurs sont lus au démarrage (require en pcall) : s'il en manque un, sa règle ne joue pas.
-- Cantin 17/12 (Features.TopAnnounceQueue / …Dev ; Controllers/UI/TopSlot, file du haut des annonces) : V0, l'entrée de zone
-- est une information du moment : si une annonce (UI_Announce, ruban d'un boost, annonce d'admin) est montrée ou attend, le
-- passage d'arche ne montre rien, ni pendant ni après ; montrée, elle réserve l'emplacement le temps de son fondu
-- (FadeIn + Hold + FadeOut) et une annonce arrivée entre-temps attend sa fin, jamais plus. Coupé : comme avant.
--
-- API (client) :
--   ZoneBannerController.Show(zone)   allume le bandeau de la zone (Config/Zones), comme un passage d'arche, avec
--                                     les mêmes règles (essai dans Studio, barre de commande côté client ;
--                                     pendant le chrono, il n'apparaîtra que si le joueur est dans cette zone).
--   ZoneBannerController.GetState() -> { Zone: number?, Shown: boolean, Alpha: number, Difficulty: Level?,
--                                        Pending: number? }  (Pending : zone qui attend la fin du chrono)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Zones = require(Config:WaitForChild("Zones"))
local UiMotion = require(Config:WaitForChild("UiMotion"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local AdvicePanel = require(Shared:WaitForChild("AdvicePanel"))
local Format = require(Shared:WaitForChild("Format"))
local ZoneGateController = require(script.Parent:WaitForChild("ZoneGateController"))

export type Level = AdvicePanel.Level

export type BannerState = {
	Zone: number?,
	Shown: boolean,
	Alpha: number,
	Difficulty: Level?,
	Pending: number?,
}

type Fade = {
	Object: Instance,
	Property: string,
	Shown: number, -- transparence de Clément
}

type Screen = {
	Gui: ScreenGui,
	Fades: { Fade },
	ZoneName: TextLabel?,
	Speed: TextLabel?,
	Damage: TextLabel?,
	Difficulty: TextLabel?,
	SpeedBonus: Instance?,
}

local SETTINGS = UiMotion.ZoneBanner
local SCREEN_NAME: string = SETTINGS.Screen
local FADE_IN: number = SETTINGS.FadeIn
local HOLD: number = SETTINGS.Hold
local FADE_OUT: number = SETTINGS.FadeOut

-- Textes de L-110.
local DIFFICULTY_TEXT: { [Level]: string } = { Green = "Easy", Orange = "Medium", Red = "Hard" }
local RANK: { [Level]: number } = { Green = 1, Orange = 2, Red = 3 }

local IS_STUDIO = RunService:IsStudio()

local localPlayer = Players.LocalPlayer

local ZoneBannerController = {}

local playerGui: Instance? = nil
local screen: Screen? = nil
local shownZone: number? = nil
local difficulty: Level? = nil
local alpha = 0 -- 0 : transparent, 1 : comme Clément l'a fait
local fadeFrom = 0 -- opacité au départ du fondu d'entrée en cours
local elapsed = 0 -- s depuis le dernier Show
local connection: RBXScriptConnection? = nil -- tant que le bandeau est allumé ou qu'une zone attend
local pending: number? = nil -- zone qui attend la fin du chrono « HEIST »
local said: { [string]: boolean } = {}

-- Contrôleurs voisins (Start) : nil s'ils manquent.
local chase: any = nil
local hud: any = nil
local theftAlert: any = nil

-- Contrôleur voisin (même dossier), ou nil s'il manque.
local function sibling(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module)
	local value: any = result
	return if ok and type(value) == "table" then value else nil
end

-- F-074 (Features.HudMaskIntent / …Dev) : Controllers/UI/HudMask, lu au premier besoin s'il est là (banc sans lui :
-- Enabled écrit comme avant).
type HudMaskApi = { Write: (ScreenGui, boolean) -> (), IntentOn: () -> boolean }
local hudMaskApi: HudMaskApi | false | nil = nil

local function hudMask(): HudMaskApi?
	if hudMaskApi == nil then
		hudMaskApi = false
		local ui = script.Parent:FindFirstChild("UI")
		local module = if ui then ui:FindFirstChild("HudMask") else nil
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module :: any)
			if ok and type(result) == "table" and type((result :: any).Write) == "function" and type((result :: any).IntentOn) == "function" then
				hudMaskApi = result :: any
			end
		end
	end
	return if hudMaskApi then hudMaskApi else nil
end

-- F-074 : allume ou éteint l'écran par HudMask.Write (interrupteur allumé : pendant un masque, seule l'intention est
-- gardée et rendue à la fin ; coupé : Enabled écrit, comme avant).
local function setEnabled(gui: ScreenGui, on: boolean)
	local mask = hudMask()
	if mask then
		mask.Write(gui, on)
	else
		gui.Enabled = on
	end
end

local function intentOn(): boolean
	local mask = hudMask()
	return mask ~= nil and mask.IntentOn()
end

-- Vrai si `api.method()` existe et répond vrai.
local function asks(api: any, method: string): boolean
	if api == nil then
		return false
	end
	local fn = api[method]
	return type(fn) == "function" and fn() == true
end

-- Cantin 17/12 : la file du haut (Controllers/UI/TopSlot) si Features.TopAnnounceQueue (ou …Dev en DEV) ; nil sinon.
local function topSlot(): any
	local parent = script.Parent -- absent d'un faux arbre de banc : coupé
	local ui = if parent then parent:FindFirstChild("UI") else nil
	local module = if ui then ui:FindFirstChild("TopSlot") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	local value: any = result
	return if ok and type(value) == "table" and value.On() == true then value else nil
end

-- Une annonce du haut est montrée ou attend (file allumée seulement).
local function slotTaken(): boolean
	local slot = topSlot()
	return slot ~= nil and slot.Busy() == true
end

-- RUN! ou l'alerte de vol : pas de bandeau du tout.
local function blocked(): boolean
	return asks(chase, "IsChased") or asks(theftAlert, "IsShown")
end

-- Le chrono « HEIST » : le bandeau attend.
local function heistShown(): boolean
	return asks(hud, "IsHeistTimerShown")
end

local function sayOnce(key: string, message: string)
	if not IS_STUDIO or said[key] then
		return
	end
	said[key] = true
	warn(`[ZoneBannerController] {message}`)
end

-- Vague 71 (a237, L-219 point 5) : chaque passage d'arche et ce qu'il donne, dans la sortie de Studio seulement (essai
-- en Play : voir pourquoi un bandeau ne vient pas).
local function trace(message: string)
	if IS_STUDIO then
		print(`[ZoneBanner] {message}`)
	end
end

local function label(gui: Instance, path: string): TextLabel?
	local found = Find.path(gui, path)
	if found and found:IsA("TextLabel") then
		return found
	end
	sayOnce(`element:{path}`, `{SCREEN_NAME}.{path} introuvable ou pas un TextLabel : ignoré`)
	return nil
end

-- Note une transparence à fondre (rien pour une valeur déjà à 1 : elle ne bouge pas).
local function addFade(fades: { Fade }, object: Instance, property: string)
	local value = (object :: any)[property]
	if type(value) == "number" and value < 1 then
		table.insert(fades, { Object = object, Property = property, Shown = value })
	end
end

local function collectFades(gui: ScreenGui): { Fade }
	local fades: { Fade } = {}
	for _, descendant in gui:GetDescendants() do
		if descendant:IsA("GuiObject") then
			addFade(fades, descendant, "BackgroundTransparency")
			if descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
				addFade(fades, descendant, "TextTransparency")
				addFade(fades, descendant, "TextStrokeTransparency")
			elseif descendant:IsA("ImageLabel") or descendant:IsA("ImageButton") then
				addFade(fades, descendant, "ImageTransparency")
			end
		elseif descendant:IsA("UIStroke") then
			addFade(fades, descendant, "Transparency")
		end
	end
	return fades
end

local function applyAlpha(target: Screen, value: number)
	for _, fade in target.Fades do
		(fade.Object :: any)[fade.Property] = if value >= 1 then fade.Shown else 1 - (1 - fade.Shown) * value
	end
end

-- L'écran du PlayerGui (refait par Roblox à la réapparition s'il a ResetOnSpawn), lu au repos : ses
-- transparences sont alors celles de Clément.
local function currentScreen(): Screen?
	local existing = screen
	if existing and existing.Gui.Parent ~= nil then
		return existing
	end
	screen = nil
	local parent = playerGui
	local gui = if parent then parent:FindFirstChild(SCREEN_NAME) else nil
	if gui == nil or not gui:IsA("ScreenGui") then
		sayOnce("screen", `{SCREEN_NAME} absent du PlayerGui : pas de bandeau d'entrée de zone (L-110)`)
		return nil
	end
	local built: Screen = {
		Gui = gui,
		Fades = collectFades(gui),
		ZoneName = label(gui, "Banner.ZoneName"),
		Speed = label(gui, "Advice.Speed"),
		Damage = label(gui, "Advice.Damage"),
		Difficulty = label(gui, "Difficulty"),
		SpeedBonus = Find.path(gui, "Advice.SpeedBonus"), -- facultatif : absent, rien à dire
	}
	-- Vague 71 (a237, L-219 point 5) : un autre code qui rallume l'écran au repos (HudMask remet à la fin d'un masque
	-- la valeur qu'il avait gardée, « allumé » si le bandeau était à l'écran quand le masque est arrivé) ne le laisse
	-- pas figé à l'écran : sans zone montrée, il est rééteint. F-074 : retiré avec Features.HudMaskIntent allumé (le masque
	-- rend alors l'extinction faite par hide pendant le masque).
	local screenGui = built.Gui
	screenGui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if screenGui.Enabled and shownZone == nil and not intentOn() then
			screenGui.Enabled = false
		end
	end)
	screen = built
	return built
end

local function recolor()
	local target = screen
	local zoneIndex = shownZone
	if target == nil or zoneIndex == nil then
		return
	end
	local damageLevel: Level, speedLevel: Level = AdvicePanel.levels(localPlayer, Zones[zoneIndex])
	local worst: Level = if RANK[damageLevel] >= RANK[speedLevel] then damageLevel else speedLevel
	difficulty = worst
	local damage, speed, difficultyLabel = target.Damage, target.Speed, target.Difficulty
	if damage then
		damage.TextColor3 = AdvicePanel.Colors[damageLevel]
	end
	if speed then
		speed.TextColor3 = AdvicePanel.Colors[speedLevel]
	end
	if difficultyLabel then
		difficultyLabel.Text = DIFFICULTY_TEXT[worst]
		difficultyLabel.TextColor3 = AdvicePanel.Colors[worst]
	end
end

-- Cantin 22/12 : « x3 Speed forever! » pour une zone pas encore braquée qui donne un bonus, « x3 Speed » une fois gagné.
-- V0 : le total, comme le message du serveur, la pastille du HUD et le panneau du tapis (zone 7 : x9, pas le x3 de l'étape).
local function writeSpeedBonus(target: Screen, zoneIndex: number)
	local bonusLabel = target.SpeedBonus
	if bonusLabel == nil or not bonusLabel:IsA("TextLabel") then
		return
	end
	local Formulas = require(Config:WaitForChild("Formulas"))
	local total = Formulas.ZoneSpeedBonus(zoneIndex)
	local gives = total > Formulas.ZoneSpeedBonus(zoneIndex - 1)
	bonusLabel.Visible = gives
	if gives then
		local owned = localPlayer:GetAttribute("ZoneSpeedBonus")
		if type(owned) == "number" and owned >= total then
			bonusLabel.Text = string.format("x%d Speed", owned)
		else
			bonusLabel.Text = string.format("First heist: x%d Speed forever!", total)
		end
	end
end

-- Éteint le bandeau (la boucle continue tant qu'une zone attend).
local function hide()
	local target = screen
	if target then
		if target.Gui.Parent ~= nil then
			setEnabled(target.Gui, false) -- F-074
		end
		applyAlpha(target, 1) -- au repos : comme Clément l'a fait
	end
	alpha, elapsed, fadeFrom = 0, 0, 0
	shownZone, difficulty = nil, nil
	local slot = topSlot()
	if slot then
		slot.Release("Zone") -- Cantin 17/12 : l'emplacement du haut est libre
	end
end

-- Une image du fondu du bandeau allumé.
local function stepBanner(dt: number)
	local target = screen
	if target == nil or target.Gui.Parent == nil then
		screen = nil -- écran refait par Roblox (réapparition) : la copie neuve est au repos
		hide()
		return
	end
	local fadeIn = FADE_IN * (1 - fadeFrom)
	if elapsed < fadeIn + HOLD and (blocked() or heistShown()) then
		-- RUN!, l'alerte ou le chrono arrive : saut au fondu de sortie, depuis l'opacité en cours.
		elapsed = fadeIn + HOLD + (1 - alpha) * FADE_OUT
	end
	elapsed += dt
	if elapsed < fadeIn then
		alpha = fadeFrom + (1 - fadeFrom) * (elapsed / fadeIn)
	elseif elapsed < fadeIn + HOLD then
		alpha = 1
	elseif elapsed < fadeIn + HOLD + FADE_OUT then
		alpha = 1 - (elapsed - fadeIn - HOLD) / FADE_OUT
	else
		hide()
		return
	end
	applyAlpha(target, alpha)
end

local display: (zoneIndex: number) -> ()

local function step(dt: number)
	if shownZone ~= nil then
		stepBanner(dt)
	end
	local waiting = pending
	if waiting ~= nil and not heistShown() then
		pending = nil
		if not blocked() and not slotTaken() and ZoneGateController.GetZone() == waiting then
			display(waiting)
		end
	end
	if shownZone == nil and pending == nil then
		local running = connection
		connection = nil
		if running then
			running:Disconnect()
		end
	end
end

local function ensureLoop()
	if connection == nil then
		connection = RunService.Heartbeat:Connect(step)
	end
end

-- Allume le bandeau de la zone, sans règle (Show et la fin de l'attente décident avant).
function display(zoneIndex: number)
	local zone = Zones[zoneIndex]
	if zone == nil then
		return
	end
	local target = currentScreen()
	if target == nil then
		return
	end
	shownZone = zoneIndex
	local zoneName, speed, damage = target.ZoneName, target.Speed, target.Damage
	if zoneName then
		local city: string? = zone.City
		zoneName.Text = if city then city else string.upper(zone.Theme)
	end
	if speed then
		speed.Text = `Speed {Format.short(zone.SpeedRequired)}`
	end
	if damage then
		damage.Text = AdvicePanel.strengthText(zone) -- vague 68 : « Strength 2M ×2 players » en dernière zone (a412 : Strength, L-108, L-110)
	end
	writeSpeedBonus(target, zoneIndex)
	recolor()
	-- Repart pour une durée complète, depuis l'opacité en cours (0 si le bandeau était éteint).
	fadeFrom, elapsed = alpha, 0
	applyAlpha(target, alpha)
	setEnabled(target.Gui, true) -- F-074
	local slot = topSlot()
	if slot then
		slot.Hold("Zone", FADE_IN + HOLD + FADE_OUT) -- Cantin 17/12 : emplacement du haut réservé, au plus la durée du bandeau
	end
	ensureLoop()
end

-- API -----------------------------------------------------------------------------------------------

function ZoneBannerController.Show(zoneIndex: number)
	if Zones[zoneIndex] == nil then
		return
	end
	if blocked() then
		pending = nil -- RUN! ou l'alerte : rien, ni pendant ni après
		trace(`zone {zoneIndex} : rien (RUN! ou alerte de vol à l'écran)`)
		return
	end
	if heistShown() then
		pending = zoneIndex -- attend la fin du chrono (remplace une zone déjà en attente)
		trace(`zone {zoneIndex} : attend la fin du chrono HEIST`)
		ensureLoop()
		return
	end
	if slotTaken() then
		pending = nil -- Cantin 17/12 : une annonce du haut est montrée ou attend : rien, ni pendant ni après
		trace(`zone {zoneIndex} : rien (annonce du haut à l'écran ou en attente)`)
		return
	end
	trace(`zone {zoneIndex} : bandeau`)
	pending = nil
	display(zoneIndex)
end

function ZoneBannerController.GetState(): BannerState
	return {
		Zone = shownZone,
		Shown = shownZone ~= nil,
		Alpha = alpha,
		Difficulty = difficulty,
		Pending = pending,
	}
end

function ZoneBannerController.Start()
	chase = sibling("ChaseController")
	hud = sibling("HudController")
	theftAlert = sibling("TheftAlertController")
	playerGui = localPlayer:WaitForChild("PlayerGui")
	for _, attribute in { AdvicePanel.DamageAttribute, AdvicePanel.SpeedAttribute } do
		localPlayer:GetAttributeChangedSignal(attribute):Connect(recolor)
	end
	ZoneGateController.OnZoneChanged(function(zone: number, _previous: number)
		if zone >= 1 then
			ZoneBannerController.Show(zone)
		end
	end)
end

return ZoneBannerController

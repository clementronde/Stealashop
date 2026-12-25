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
-- L-1045 (Clément 24/12, docs/claude/notes/2026-12-24_run_zone_fourgon_code.md ; Features.TopBannerOrder / …Dev, Controllers/UI/
-- TopSpace) : l'écran du 24/12, tout en haut, sans être redescendu.
--   - Emblème (Banner.ZoneIcon) et couleur (Banner.Band.Body.UIGradient) de la zone, lus dans les attributs Icon_Zone<n> et
--     Back_Zone<n> de Banner ; attributs absents (écran d'avant) : rien n'est écrit, et l'entrée reste le fondu d'avant.
--   - Entrée : UIScale passager 0 → ENTER_PEAK → 1 depuis le milieu, à la place du fondu ; tenue et sortie inchangées.
--   - Jamais sur une autre carte du haut : s'il y en a une (WANTED, sondage…), l'entrée est perdue ; la proposition d'achat et le
--     chrono qui s'en vont ont LEAVE_WAIT s ; une carte ou RUN! qui arrive éteint le bandeau tout de suite, sans fondu.
-- Coupé : comme avant.
--
-- L-1053 (Clément 25/12, docs/claude/notes/2026-12-25_annonces_haut_ecran_v4.md ; Features.TopAnnounceV4) : son écran du 25/12, juste des
-- lettres et l'emblème (reconnu à ZoneName.Look et à l'attribut Name_Zone<n> de Banner ; sinon tout ce qui précède, exactement).
--   - ZoneName.Look prend la couleur Name_Zone<n>, ZoneShadow le même texte ; Speed et Damage verts ou rouges, plus d'orange :
--     « Medium » a au moins un chiffre rouge, « Easy » jamais.
--   - Montrée après ZoneSettle s dans la zone, et pas deux fois la même en ZoneAgain s ; pas de file, la dernière gagne.
--   - Elle descend de derrière le bord, reste HOLD s, remonte (UI/TopMotion). Zone suivante : une copie de l'ancienne monte pendant
--     que la nouvelle descend. L'annonce d'un événement et elle se remplacent pareil (UI/TopSlot). Retour au hub : elle remonte.
--   - RUN!, l'alerte, le chrono, une autre carte du haut : comme avant, elle s'éteint tout de suite, ou ne vient pas.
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
local TweenService = game:GetService("TweenService")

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
	-- L-1045 ; IconImage, IconVisible, BackColor : l'état posé par Clément
	Banner: GuiObject?, -- écran du 24/12 (il a Icon_Zone<n>) ; nil : écran d'avant, son entrée d'avant
	Icon: ImageLabel?,
	IconImage: string,
	IconVisible: boolean,
	Back: UIGradient?,
	BackColor: ColorSequence?,
	-- L-1053 ; Rest et LookColor : l'état posé par Clément
	New: { Banner: GuiObject, Rest: UDim2, Look: UIGradient, LookColor: ColorSequence, Shadow: TextLabel? }?,
}

-- L-1053 : entrée de zone de l'écran neuf, à l'écran.
type Entrance = {
	Zone: number,
	Banner: GuiObject,
	Rest: UDim2,
	Motion: any, -- UI/TopMotion
	Space: any, -- UI/TopSpace
	Delay: number, -- s avant de descendre
	Waited: number, -- s à attendre qu'une offre lui laisse la place
	Started: boolean,
	Elapsed: number, -- s depuis qu'elle descend
	Leaving: boolean,
}

-- L-1057 (Features.MomentSounds, UI/MomentCues) : Zone_Enter quand le nom d'une zone apparaît. Absent (bancs à liste de modules fixe) : comme avant.
local cues: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("MomentCues") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local SETTINGS = UiMotion.ZoneBanner
local SCREEN_NAME: string = SETTINGS.Screen
local FADE_IN: number = SETTINGS.FadeIn
local HOLD: number = SETTINGS.Hold
local FADE_OUT: number = SETTINGS.FadeOut

-- L-1045 : entrée de Clément (note du 24/12, V0), s.
local ENTER_PEAK = 1.06
local ENTER_RISE = 0.22 -- Back, Out
local ENTER_SETTLE = 0.12 -- Quad, Out
local ENTER_TIME = ENTER_RISE + ENTER_SETTLE
local LEAVE_WAIT = 0.6 -- V0 : au plus, le temps que la proposition d'achat (UnlockBannerController : 0,2 + 0,25) laisse la place
local SCALE_NAME = "ZoneEnterScale"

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
local rising: { Space: any, Waited: number, Started: boolean }? = nil -- L-1045 : ce passage entre par son échelle, pas en fondu
local grow: UIScale? = nil -- L-1045 : son UIScale passager
local entrance: Entrance? = nil -- L-1053
local asked = 0 -- L-1053 : change à chaque passage d'arche : le dernier gagne
local seenAt: { [number]: number } = {} -- L-1053 : os.clock() de la dernière fois, par zone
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

-- Un module de Controllers/UI ; absent : nil.
local function uiModule(name: string): any
	local ui = script.Parent and script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	local value: any = result
	return if ok and type(value) == "table" then value else nil
end

-- Cantin 24/12 : règle du haut de l'écran allumée (Features.TopNoOverlap, Controllers/UI/TopSpace) ; module absent : non.
local function noOverlap(): boolean
	local space = uiModule("TopSpace")
	return space ~= nil and space.On() == true
end

-- L-1045 : Controllers/UI/TopSpace si l'ordre des bandeaux est allumé (Features.TopBannerOrder) ; nil : comme avant.
local function ordered(): any
	local space = uiModule("TopSpace")
	return if space ~= nil and space.OrderOn() == true then space else nil
end

-- Une annonce du haut est montrée ou attend (file allumée seulement).
local function slotTaken(): boolean
	local slot = topSlot()
	if slot == nil then
		return false
	end
	if slot.Busy() == true then
		return true
	end
	-- Cantin 24/12 (Features.TopNoOverlap) : place réservée par une carte du joueur (ITEM SECURED, REVENGE!).
	local held = if noOverlap() then slot.GetState().Held else nil
	return held ~= nil and held ~= "Zone"
end

-- Cantin 24/12 (Features.TopNoOverlap) : ITEM SECURED (UI_Escape) est à l'écran, à la même place.
local function escapeShown(): boolean
	if not noOverlap() then
		return false
	end
	local feel = sibling("UiFeelController")
	if feel == nil or type(feel.GetEscapeState) ~= "function" then
		return false
	end
	local ok, state = pcall(feel.GetEscapeState)
	return ok and type(state) == "table" and state.Active == true
end

-- L-1045 : RUN! (sa sortie comprise), une annonce d'admin ou une autre carte du haut est à l'écran.
local function outranked(): boolean
	local space = ordered()
	if space == nil then
		return false
	end
	local top = space.Banner()
	return (top ~= nil and top ~= "Zone") or space.Crowded() ~= nil
end

-- RUN!, l'alerte de vol ou ITEM SECURED : pas de bandeau du tout.
local function blocked(): boolean
	return asks(chase, "IsChased") or asks(theftAlert, "IsShown") or escapeShown() or outranked()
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
	local banner, icon, back = Find.path(gui, "Banner"), Find.path(gui, "Banner.ZoneIcon"), Find.path(gui, "Banner.Band.Body.UIGradient")
	local image = if icon and icon:IsA("ImageLabel") then icon else nil
	local gradient = if back and back:IsA("UIGradient") then back else nil
	local neat: any = nil -- L-1053
	local look, shadow = Find.path(gui, "Banner.ZoneName.Look"), Find.path(gui, "Banner.ZoneShadow")
	if banner and banner:IsA("GuiObject") and look and look:IsA("UIGradient") and banner:GetAttribute("Name_Zone1") ~= nil then
		neat = { Banner = banner, Rest = banner.Position, Look = look, LookColor = look.Color, Shadow = if shadow and shadow:IsA("TextLabel") then shadow else nil }
	end
	local built: Screen = {
		Gui = gui,
		Fades = collectFades(gui),
		ZoneName = label(gui, "Banner.ZoneName"),
		Speed = label(gui, "Advice.Speed"),
		Damage = label(gui, "Advice.Damage"),
		Difficulty = label(gui, "Difficulty"),
		Banner = if banner and banner:IsA("GuiObject") and banner:GetAttribute("Icon_Zone1") ~= nil then banner else nil,
		Icon = image,
		IconImage = if image then image.Image else "",
		IconVisible = image ~= nil and image.Visible,
		Back = gradient,
		BackColor = if gradient then gradient.Color else nil,
		New = neat,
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
	if entrance then -- L-1053 : rouge ou vert, comme devant les vitrines (StoreInfoNear)
		damageLevel = if damageLevel == "Orange" then "Red" else damageLevel
		speedLevel = if speedLevel == "Orange" then "Red" else speedLevel
	end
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

-- L-1045 : emblème et couleur de la zone ; attribut absent : ce que Clément a posé.
local function dress(target: Screen, zoneIndex: number)
	local banner, icon, back = target.Banner, target.Icon, target.Back
	if banner == nil then
		return
	end
	local image, color = banner:GetAttribute(`Icon_Zone{zoneIndex}`), banner:GetAttribute(`Back_Zone{zoneIndex}`)
	local named = type(image) == "string" and image ~= ""
	if icon then
		icon.Image = if named then image :: string else target.IconImage
		icon.Visible = named or target.IconVisible
	end
	if back and target.BackColor then
		back.Color = if typeof(color) == "ColorSequence" then color else target.BackColor
	end
end

-- Nom de la zone, vitesse et force demandées.
local function writeTexts(target: Screen, zone: any)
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
end

-- L-1045 : le bandeau grossit depuis son milieu (UI/Motion : jamais d'un coin), puis son UIScale s'en va.
local function stopGrow()
	local scale = grow
	grow = nil
	local banner = if scale then scale.Parent else nil
	if scale then
		scale:Destroy()
		if banner and banner:IsA("GuiObject") then
			uiModule("Motion").Uncenter(banner, scale)
		end
	end
end

local function startGrow(banner: GuiObject)
	local motion = uiModule("Motion")
	if motion == nil or motion.IsReduced() or banner:FindFirstChildOfClass("UIScale") ~= nil then
		return -- animations réduites, ou UIScale de Clément : il est là d'un coup
	end
	local scale = Instance.new("UIScale")
	scale.Name = SCALE_NAME
	scale.Scale = 0
	scale.Parent = banner
	motion.Center(banner, scale)
	grow = scale
	local rise = TweenService:Create(scale, TweenInfo.new(ENTER_RISE, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = ENTER_PEAK })
	rise.Completed:Connect(function()
		if grow ~= scale then
			return
		end
		local settle = TweenService:Create(scale, TweenInfo.new(ENTER_SETTLE, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 })
		settle.Completed:Connect(function()
			if grow == scale then
				stopGrow()
			end
		end)
		settle:Play()
	end)
	rise:Play()
end

-- L-1057 : le nom d'une zone apparaît vraiment (pas une attente derrière un masque, ni un second passage dans la même zone).
local function enterSound()
	if cues then
		cues.Play("Zone_Enter")
	end
end

-- Éteint le bandeau (la boucle continue tant qu'une zone attend).
local function hide()
	local target = screen
	stopGrow()
	rising = nil
	local current = entrance
	entrance = nil
	if current then
		current.Motion.Stop(current.Banner, current.Rest)
	end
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
	local entrance = rising
	local fadeIn = if entrance then ENTER_TIME else FADE_IN * (1 - fadeFrom)
	local ranked = ordered() ~= nil
	if (ranked or elapsed < fadeIn + HOLD) and (blocked() or heistShown()) then
		if ranked then
			hide() -- L-1045 : jamais deux cartes l'une sur l'autre, même le temps d'un fondu
			return
		end
		-- RUN!, l'alerte ou le chrono arrive : saut au fondu de sortie, depuis l'opacité en cours.
		elapsed = fadeIn + HOLD + (1 - alpha) * FADE_OUT
	end
	if entrance and not entrance.Started then
		-- L-1045 : l'écran est allumé mais transparent ; la proposition d'achat le voit (UI/TopSpace) et lui laisse la place.
		entrance.Waited += dt
		if target.Banner and entrance.Waited < LEAVE_WAIT and entrance.Space.Leaving(target.Banner) then
			return
		end
		entrance.Started = true
		enterSound()
		if target.Banner then
			startGrow(target.Banner)
		end
	end
	elapsed += dt
	if elapsed < fadeIn then
		alpha = if entrance then 1 else fadeFrom + (1 - fadeFrom) * (elapsed / fadeIn)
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

---------------------------------------------------------------- L-1053 : l'entrée de zone neuve

-- UI/TopMotion si l'interrupteur est allumé et l'écran neuf ; nil : l'entrée d'avant.
local function neatMotion(): any
	local space = ordered()
	if not asks(space, "V4On") then
		return nil
	end
	local target = currentScreen()
	return if target and target.New then uiModule("TopMotion") else nil
end

local function v4Settings(): any
	return (require(Config:WaitForChild("EventTop")) :: any).V4
end

-- Elle remonte, puis s'éteint.
local function leave()
	local current = entrance
	if current == nil or current.Leaving then
		return
	elseif not current.Started then
		hide()
		return
	end
	current.Leaving = true
	current.Motion.Rise(current.Banner, current.Rest, nil, function()
		if entrance == current then
			hide()
		end
	end)
end

local function stepEntrance(current: Entrance, dt: number)
	if screen == nil or screen.Gui.Parent == nil then
		screen = nil -- écran refait par Roblox : la copie neuve est au repos
		hide()
		return
	elseif blocked() or heistShown() then
		hide() -- L-1045 : jamais deux cartes l'une sur l'autre
		return
	end
	if not current.Started then
		current.Waited += dt
		local unknown = current.Banner.AbsoluteSize.X <= 0 -- pas encore dessiné : sa place ne se lit pas
		if current.Waited < LEAVE_WAIT and (unknown or current.Space.Leaving(current.Banner)) then
			return
		end
		current.Started = true
		current.Motion.Drop(current.Banner, current.Rest, current.Delay)
		if current.Delay > 0 then
			task.delay(current.Delay, function()
				if entrance == current and not current.Leaving then
					enterSound()
				end
			end)
		else
			enterSound()
		end
	end
	current.Elapsed += dt
	if current.Elapsed >= current.Delay + v4Settings().DropTime + HOLD then
		leave()
	end
end

local ensureLoop: () -> () -- plus bas

-- swapped : l'annonce d'un événement s'en va pour elle.
local function enter(zoneIndex: number, motion: any, swapped: boolean)
	local target = currentScreen() :: Screen
	local neat = target.New :: any
	local v4 = v4Settings()
	local before = entrance
	local banner: GuiObject = neat.Banner
	if before and before.Started then
		local copy = banner:Clone()
		copy.Name = "BannerOut"
		copy.Parent = banner.Parent
		motion.Copy(banner, copy, neat.Rest, nil, function()
			copy:Destroy()
		end)
	end
	local current: Entrance = {
		Zone = zoneIndex, Banner = banner, Rest = neat.Rest, Motion = motion, Space = ordered(),
		Delay = if swapped or before then v4.NextDelay else 0, Waited = 0, Started = false, Elapsed = 0, Leaving = false,
	}
	entrance, shownZone, alpha = current, zoneIndex, 1
	seenAt[zoneIndex] = os.clock()
	local color = banner:GetAttribute(`Name_Zone{zoneIndex}`)
	neat.Look.Color = if typeof(color) == "ColorSequence" then color else neat.LookColor
	dress(target, zoneIndex)
	writeTexts(target, Zones[zoneIndex])
	if neat.Shadow and target.ZoneName then
		neat.Shadow.Text = target.ZoneName.Text
		neat.Shadow.Visible = true
	end
	recolor()
	motion.Drop(banner, neat.Rest, LEAVE_WAIT) -- au-dessus du bord, le temps qu'une offre s'en aille (stepEntrance)
	setEnabled(target.Gui, true) -- F-074
	local slot = topSlot()
	if slot then
		slot.Hold("Zone", LEAVE_WAIT + current.Delay + v4.DropTime + HOLD + v4.RiseTime, leave)
	end
	ensureLoop()
end

-- Le joueur est dans cette zone depuis ZoneSettle s.
local function tryEnter(zoneIndex: number, motion: any)
	pending = nil
	if blocked() then
		trace(`zone {zoneIndex} : rien (RUN!, alerte de vol ou autre carte à l'écran)`)
		return
	elseif heistShown() then
		pending = zoneIndex
		trace(`zone {zoneIndex} : attend la fin du chrono HEIST`)
		ensureLoop()
		return
	end
	local current = entrance
	local seen = seenAt[zoneIndex]
	if seen and os.clock() - seen < v4Settings().ZoneAgain then
		trace(`zone {zoneIndex} : déjà montrée il y a moins de {v4Settings().ZoneAgain} s`)
		if current and current.Zone ~= zoneIndex then
			leave() -- il n'est plus dans la zone écrite
		end
		return
	end
	local swapped = false
	if slotTaken() then
		local slot = topSlot()
		swapped = slot ~= nil and slot.Swap()
		if not swapped then
			trace(`zone {zoneIndex} : rien (annonce du haut à l'écran ou en attente)`)
			leave()
			return
		end
	end
	trace(`zone {zoneIndex} : bandeau`)
	enter(zoneIndex, motion, swapped)
end

---------------------------------------------------------------- boucle

local display: (zoneIndex: number) -> ()

local function step(dt: number)
	local current = entrance
	if current then
		stepEntrance(current, dt)
	elseif shownZone ~= nil then
		stepBanner(dt)
	end
	local waiting = pending
	local neat = if waiting ~= nil and not heistShown() then neatMotion() else nil
	if waiting ~= nil and neat then
		pending = nil
		if ZoneGateController.GetZone() == waiting then
			tryEnter(waiting, neat)
		end
	elseif waiting ~= nil and not heistShown() then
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

function ensureLoop()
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
	local space = ordered()
	if space then -- L-1045
		dress(target, zoneIndex)
		if shownZone == nil and target.Banner then
			rising = { Space = space, Waited = 0, Started = false }
		elseif rising and rising.Started then
			rising = nil -- déjà à l'écran : les textes et l'emblème changent, il ne grossit pas une seconde fois
		end
	end
	if shownZone ~= zoneIndex and rising == nil then
		enterSound() -- celui qui grossit sonne à son départ (stepBanner)
	end
	shownZone = zoneIndex
	writeTexts(target, zone)
	recolor()
	-- Repart pour une durée complète, depuis l'opacité en cours (0 si le bandeau était éteint).
	fadeFrom, elapsed = alpha, 0
	applyAlpha(target, alpha)
	setEnabled(target.Gui, true) -- F-074
	local slot = topSlot()
	if slot then
		-- Cantin 17/12 : emplacement du haut réservé, au plus la durée du bandeau
		slot.Hold("Zone", (if rising then LEAVE_WAIT + ENTER_TIME else FADE_IN) + HOLD + FADE_OUT)
	end
	ensureLoop()
end

-- API -----------------------------------------------------------------------------------------------

function ZoneBannerController.Show(zoneIndex: number)
	if Zones[zoneIndex] == nil then
		return
	end
	local motion = neatMotion()
	if motion then -- L-1053
		asked += 1
		local mine = asked
		task.delay(v4Settings().ZoneSettle, function()
			if asked == mine then
				tryEnter(zoneIndex, motion)
			end
		end)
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

-- L-1045 : les emblèmes, chargés d'avance : sinon le premier passage dans une zone montrerait le bandeau sans le sien.
local function preloadIcons()
	local gui = (playerGui :: Instance):WaitForChild(SCREEN_NAME, 30)
	local banner = if gui then Find.path(gui, "Banner") else nil
	local attributes: { [string]: any } = if banner then banner:GetAttributes() else {}
	local images: { any } = {}
	for name, value in attributes do
		if string.sub(name, 1, 9) == "Icon_Zone" then
			table.insert(images, value)
		end
	end
	game:GetService("ContentProvider"):PreloadAsync(images)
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
		elseif neatMotion() then -- L-1053 : de retour au hub (à pied, mort, téléporté)
			asked += 1
			pending = nil
			leave()
		end
	end)
	if ordered() then
		task.spawn(pcall, preloadIcons) -- L-1045
	end
end

return ZoneBannerController

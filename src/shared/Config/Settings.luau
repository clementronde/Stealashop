--!strict
-- Réglages du joueur (liaison L-095 point 2 ; écran UI_Settings de Clément, docs/claude/notes/ui-settings.md).
-- Lu par SettingsService (serveur : sauvegarde dans le profil, champ facultatif Settings) et par
-- SettingsController (client : écran, attributs du Player, groupe de sons SFX, son de clic) ; MusicController
-- lit déjà l'attribut de la musique (Config/Music.VolumeAttribute), ShatterController, CosmeticController,
-- DamageNumberController et DisplayController lisent celui des effets visuels (Settings.VfxReduced).
--
-- Origine des valeurs :
--   « Clément »  noms et valeurs de Clément (ui-settings.md, prototype tools/clement/settings_proto.luau) ;
--   « tableau »  docs/claude/notes/ui-motion-skilltree.md (T.47 KnobGrab, T.48 ToggleSlide) ;
--   « V0 »       V0 proposé, absent du doc.
--
-- API :
--   Settings.Default -> Values                    réglages d'un joueur qui n'a rien sauvegardé
--   Settings.Sanitize(value) -> Values            copie propre d'une valeur lue (profil) : un champ
--                                                 absent ou invalide prend sa valeur par défaut
--   Settings.IsClick(id) -> boolean               id est l'un des sons de clic (Settings.Clicks)
--   Settings.ClickIndex(id) -> number             rang du son de clic (1 si inconnu)
--   Settings.ClickSound(id) -> string             nom de l'objet Sound de Clément (UI_Click_<Id>)
--   Settings.ReadVolume(value) -> number?         volume lu sur un attribut (0 à 1), nil si invalide
--   Settings.VfxReduced(player) -> boolean        effets visuels coupés (VfxEnabled = false), ou ULTRA PERFORMANCE
--   Settings.UltraPerf(player) -> boolean         ULTRA PERFORMANCE allumé (Features.UltraPerf ; UltraPerfController)
--   Settings.Flag(player, key) -> boolean         réglage en vigueur d'une rangée de Toggles (ULTRA PERFORMANCE compris)
--   Settings.Own(player, key) -> boolean          le choix du joueur pour cette rangée (écran, sauvegarde)
--   Settings.Rival(key) -> Toggle?                la rangée que celle-ci éteint en s'allumant (PERFORMANCE / ULTRA)
--   Settings.OnVfxChanged(player, fn)             fn à chaque changement de ce que VfxReduced lit

local DeepFreeze = require(script.Parent.DeepFreeze)
local Music = require(script.Parent.Music)

-- Réglages d'un joueur, tels qu'ils sont sauvegardés (Types/Profile, champ Settings).
export type Values = {
	Music: number, -- 0 à 1
	Sfx: number, -- 0 à 1
	Vfx: boolean,
	Click: string, -- Id d'un son de Settings.Clicks
	-- SettingsFix (Cantin 06/12) : rangées de confort et de performance (L-432). nil = jamais réglé (valeur par défaut).
	Perf: boolean?, -- PERFORMANCE MODE
	Ultra: boolean?, -- ULTRA PERFORMANCE (Cantin 25/12, Features.UltraPerf) ; jamais vrai en même temps que Perf
	Others: boolean?, -- OTHERS' AURAS
	Shake: boolean?, -- CAMERA SHAKE
	Fov: boolean?, -- FOV EFFECTS
	Flash: boolean?, -- FLASHING LIGHTS
	Hud: string?, -- HUD SIZE : Id de Settings.HudSizes
}

export type Click = { Id: string, DisplayName: string }
-- CloneOf : sans rangée Row dans l'écran de Clément, le code copie celle-ci, juste après elle, avec Label et Hint.
export type Toggle = {
	Row: string,
	Key: string,
	Attribute: string,
	Default: boolean,
	CloneOf: string?,
	Label: string?,
	Hint: string?,
}
export type HudSize = { Id: string, DisplayName: string, Scale: number }

local ULTRA_ATTRIBUTE = "UltraPerfMode" -- ULTRA PERFORMANCE (Cantin 25/12)

local Settings = {
	-- Attributs du Player, posés par SettingsService (chargement, sauvegarde acceptée) et par
	-- SettingsController (aussitôt, côté client).
	MusicAttribute = Music.VolumeAttribute, -- « MusicVolume », de 0 à 1, déjà lu par MusicController
	SfxAttribute = "SfxVolume", -- Clément (ui-settings.md) : de 0 à 1
	VfxAttribute = "VfxEnabled", -- Clément (ui-settings.md) : booléen
	ClickAttribute = "ClickSound", -- Clément (ui-settings.md) : Id du son de clic
	UltraAttribute = ULTRA_ATTRIBUTE,

	Default = {
		Music = 0.8, -- Clément : prototype settings_proto.luau (state.Music = 0.8), ValueLabel « 80% »
		Sfx = 1, -- Clément : ValueLabel « 100% »
		Vfx = true, -- Clément : ToggleLabel « ON »
		Click = "Classic", -- Clément : ChoiceLabel « CLASSIC »
	} :: Values,

	-- Sons de clic, dans l'ordre de la rangée ClickRow (Clément, 2026-11-10) : objets Sound
	-- ReplicatedStorage/Assets/Sounds/UI/Clicks/UI_Click_<Id>.
	Clicks = {
		{ Id = "Classic", DisplayName = "CLASSIC" },
		{ Id = "Sharp", DisplayName = "SHARP" },
		{ Id = "Tick", DisplayName = "TICK" },
		{ Id = "Bubble", DisplayName = "BUBBLE" },
		{ Id = "Soft", DisplayName = "SOFT" },
	} :: { Click },
	ClickSoundFormat = "UI_Click_%s",
	MaxClickLength = 16, -- V0 : longueur maximale de l'Id envoyé par le client (Net/Definitions)

	-- Groupe de sons des effets (Clément : « SoundGroup des effets, à créer côté code ») : créé par le
	-- client dans SoundService ; son Volume suit SfxVolume. Tous les sons du jeu y vont, sauf la musique
	-- (préfixe MUS_, Config/Music) et un son que Clément a déjà rangé dans un autre groupe.
	SfxGroup = "SFX", -- V0 : nom proposé
	MusicPrefix = "MUS_", -- L-056 : préfixe des musiques (10.3)

	-- Sauvegarde : le client attend SaveDelay s sans nouveau changement avant d'envoyer ses réglages
	-- (un seul envoi pour un glisser ou plusieurs clics de suite).
	SaveDelay = 0.5, -- V0
	SaveRate = 4, -- V0 : envois acceptés par seconde glissante (Net/Definitions, SaveSettings)

	-- SettingsFix (Cantin 06/12 : « dans réglages, des boutons ne fonctionnent pas ») : les rangées de la maquette du
	-- 22/11 (L-432), montrées dans UI_Settings depuis le 26/11 mais jamais branchées. Row = rangée de Clément (son
	-- Toggle a les mêmes enfants que VfxRow.Toggle), Key = champ sauvegardé (Values), Attribute = attribut du Player,
	-- Default = état montré par Clément (L-432 : PERFORMANCE MODE OFF, les autres ON). Un attribut absent vaut
	-- Default : interrupteur SettingsFix coupé, rien ne change nulle part.
	Toggles = {
		{ Row = "PerfRow", Key = "Perf", Attribute = "PerfMode", Default = false }, -- moins de particules, ni flou ni ombres
		{ Row = "OthersFxRow", Key = "Others", Attribute = "OthersFx", Default = true }, -- auras et trails des autres joueurs
		{ Row = "ShakeRow", Key = "Shake", Attribute = "CamShake", Default = true }, -- tremblement de caméra à la casse
		{ Row = "FovRow", Key = "Fov", Attribute = "FovFx", Default = true }, -- zoom de caméra en poursuite
		{ Row = "FlashRow", Key = "Flash", Attribute = "FlashFx", Default = true }, -- éclair d'écran à la casse
		-- Cantin 25/12 : le jeu réduit au minimum pour les téléphones très faibles (Settings.Ultra). Textes V0.
		{
			Row = "UltraPerfRow",
			Key = "Ultra",
			Attribute = ULTRA_ATTRIBUTE,
			Default = false,
			CloneOf = "PerfRow",
			Label = "ULTRA PERFORMANCE",
			Hint = "For weak phones, almost no effects",
		},
	} :: { Toggle },
	-- HUD SIZE (HudSizeRow : PrevButton, NextButton, ChoiceLabel, comme ClickRow) : un UIScale HudScaleName posé par
	-- le code dans chaque bloc HudParts de UI_HUD (mis à l'échelle autour de son AnchorPoint ; un bloc qui a déjà un
	-- UIScale est laissé). Noms de la maquette (L-432 : SMALL / NORMAL / LARGE) ; échelles V0, absentes du doc.
	HudRow = "HudSizeRow",
	HudAttribute = "HudSize",
	HudDefault = "Normal",
	HudSizes = {
		{ Id = "Small", DisplayName = "SMALL", Scale = 0.85 }, -- V0
		{ Id = "Normal", DisplayName = "NORMAL", Scale = 1 },
		{ Id = "Large", DisplayName = "LARGE", Scale = 1.15 }, -- V0
	} :: { HudSize },
	HudParts = { "TopLeftRow", "LeftRail", "RightRail", "BottomLeft", "LeftRailTouch", "RightRailTouch" }, -- V0
	HudScaleName = "HudSizeScale", -- V0
	-- PERFORMANCE MODE sur ON (« Fewer particles, no blur or shadows ») : débit des auras × AuraFactor, ombres
	-- coupées (Lighting.GlobalShadows, chez ce joueur seulement), flous éteints (classes Effects, dans Lighting et
	-- dans la caméra).
	Perf = {
		AuraFactor = 0.25, -- V0 : comme une aura lointaine (Config/Cosmetics, CutFactor)
		Effects = { "BlurEffect", "DepthOfFieldEffect" }, -- V0
	},

	-- Cantin 25/12 : « soit l'un, soit l'autre, tu peux pas activer les 2 en même temps ». Allumer l'un éteint l'autre
	-- (SettingsController, et SettingsService qui valide).
	Rivals = { Perf = "Ultra", Ultra = "Perf" } :: { [string]: string },
	-- ULTRA PERFORMANCE sur ON (Features.UltraPerf), chez ce joueur seulement. Il vaut d'abord PERFORMANCE MODE et VISUAL
	-- EFFECTS sur OFF (Flag, VfxReduced), sans secousse, zoom ni éclair d'écran (Forced) ; UltraPerfController coupe en plus
	-- ce qui suit. Aucune valeur de jeu n'en dépend. Toutes les valeurs : V0.
	Ultra = {
		Forced = { Perf = true, Shake = false, Fov = false, Flash = false } :: { [string]: boolean },
		-- Jamais coupé : ce qui est sous un objet de ce nom ou de ce tag (flèche du tuto ; cône et lampe des vigiles, qui
		-- montrent leur portée ; pièges armés), pour les lumières et les Beam ; et ces contours, qui désignent quelqu'un.
		KeepUnder = { TutorialArrow = true, ActiveGuards = true } :: { [string]: boolean },
		KeepTag = "PlotTrap", -- Config/Traps.Tag
		KeepOutlines = {
			TutorialHighlight = true,
			TheftAlertHighlight = true,
			CameraHighlight = true,
			ShopMarkHighlight = true,
		} :: { [string]: boolean },
		-- Buissons, fleurs et herbes du jardin du hub (tag de Clément) : cachés, sauf les modèles dont le nom contient un mot
		-- de DecorKeep (les arbres) et toute pièce solide.
		DecorTag = "WindSway",
		DecorKeep = { "Tree" },
		Passers = "ActivePassersby", -- Workspace : passants du marché (Config/Passerby.ActiveFolder), décor sans rôle de jeu
		Shards = 4, -- éclats d'une vitre cassée (10 sur appareil faible)
		-- Étalement : éléments traités par image au plus, et secondes de calcul au plus.
		PerFrame = 150,
		FrameBudget = 0.002,
		-- Proposé une fois par session, jamais allumé seul : images par seconde (Stats.FrameTime, comme FrictionController)
		-- sous Fps en moyenne pendant Time s, relevées toutes les Every s.
		Offer = { Fps = 20, Time = 30, Every = 2, Text = "Game running slow? Try ULTRA PERFORMANCE in Settings!" },
	},

	-- Effets visuels coupés (VfxEnabled = false) : ce que les contrôleurs allègent.
	VfxOff = {
		AuraFactor = 0, -- V0 (vague 24, retour de Cantin : 0,5 changeait trop peu) : auras coupées (débit de particules × 0)
		BurstFactor = 0, -- V0 (vague 24) : part des particules de la gerbe d'une plaque d'argent (DisplayController) ; 0 = pas de gerbe
	},

	-- Animations de l'écran (tableau, lignes T.47 et T.48 ; prototype settings_proto.luau).
	Motion = {
		KnobGrab = {
			To = 1.18, -- tableau : « × 1,18 en 0,08 pendant le glisser, retour à 1 au relâché »
			Time = 0.08,
			ReleaseTime = 0.2, -- prototype : retour en M.ReleaseTime (0,2), Back Out
			Style = Enum.EasingStyle.Back,
			Direction = Enum.EasingDirection.Out,
			ScaleName = "KnobScale", -- V0 : UIScale du bouton rond (posé à la liaison de l'écran, à 1 au repos)
		},
		ToggleSlide = {
			Time = 0.16, -- tableau : « glisse d'un bout à l'autre en 0,16 », Back Out
			Style = Enum.EasingStyle.Back,
			Direction = Enum.EasingDirection.Out,
		},
	},
}

function Settings.IsClick(id: any): boolean
	if type(id) ~= "string" then
		return false
	end
	for _, click in Settings.Clicks do
		if click.Id == id then
			return true
		end
	end
	return false
end

function Settings.ClickIndex(id: any): number
	for index, click in Settings.Clicks do
		if click.Id == id then
			return index
		end
	end
	return 1
end

function Settings.ClickSound(id: string): string
	return string.format(Settings.ClickSoundFormat, id)
end

function Settings.ReadVolume(value: any): number?
	if type(value) == "number" and value == value and value >= 0 and value <= 1 then
		return value
	end
	return nil
end

-- ULTRA PERFORMANCE : l'attribut n'est posé que si Features.UltraPerf est allumé (SettingsService, SettingsController).
function Settings.UltraPerf(player: Instance?): boolean
	return player ~= nil and player:GetAttribute(ULTRA_ATTRIBUTE) == true
end

function Settings.Rival(key: string): Toggle?
	for _, toggle in Settings.Toggles do
		if toggle.Key == Settings.Rivals[key] then
			return toggle
		end
	end
	return nil
end

-- SettingsFix : réglage ON / OFF d'une rangée de Settings.Toggles (Key), lu sur l'attribut du Player ; attribut
-- absent ou invalide (interrupteur coupé, jamais réglé) : la valeur par défaut.
function Settings.Flag(player: Instance?, key: string): boolean
	local forced = Settings.Ultra.Forced[key]
	if forced ~= nil and Settings.UltraPerf(player) then
		return forced
	end
	return Settings.Own(player, key)
end

function Settings.Own(player: Instance?, key: string): boolean
	for _, toggle in Settings.Toggles do
		if toggle.Key == key then
			local value = if player then player:GetAttribute(toggle.Attribute) else nil
			return if type(value) == "boolean" then value else toggle.Default
		end
	end
	return false
end

-- Rang de la taille du HUD (rang de HudDefault si inconnue).
function Settings.HudIndex(id: any): number
	local default = 1
	for index, size in Settings.HudSizes do
		if size.Id == id then
			return index
		end
		if size.Id == Settings.HudDefault then
			default = index
		end
	end
	return default
end

function Settings.IsHudSize(id: any): boolean
	return type(id) == "string" and Settings.HudSizes[Settings.HudIndex(id)].Id == id
end

function Settings.Sanitize(value: any): Values
	local default = Settings.Default
	local source = if type(value) == "table" then value else {}
	local vfx = source.Vfx
	local function flag(v: any): boolean?
		return if type(v) == "boolean" then v else nil
	end
	local ultra = flag(source.Ultra)
	return {
		Perf = if ultra == true and source.Perf == true then false else flag(source.Perf), -- jamais les deux
		Ultra = ultra,
		Others = flag(source.Others),
		Shake = flag(source.Shake),
		Fov = flag(source.Fov),
		Flash = flag(source.Flash),
		Hud = if Settings.IsHudSize(source.Hud) then source.Hud else nil,
		Music = Settings.ReadVolume(source.Music) or default.Music,
		Sfx = Settings.ReadVolume(source.Sfx) or default.Sfx,
		Vfx = if type(vfx) == "boolean" then vfx else default.Vfx,
		Click = if Settings.IsClick(source.Click) then source.Click else default.Click,
	}
end

function Settings.VfxReduced(player: Instance?): boolean
	return player ~= nil and (player:GetAttribute(Settings.VfxAttribute) == false or Settings.UltraPerf(player))
end

function Settings.OnVfxChanged(player: Instance, fn: () -> ())
	player:GetAttributeChangedSignal(Settings.VfxAttribute):Connect(fn)
	player:GetAttributeChangedSignal(ULTRA_ATTRIBUTE):Connect(fn)
end

export type Settings = typeof(Settings)

return DeepFreeze(Settings)

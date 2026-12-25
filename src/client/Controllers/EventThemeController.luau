--!strict
-- EventThemeController (L-791, Clément 12/12 ; EVT-001, EVT-002 ; Features.AdminAbuseThemes / AdminAbuseThemesDev) : le
-- décor d'un admin abuse à thème, joué chez ce client seulement (rien ne passe par le serveur, qui ne pose que les attributs
-- du Workspace AdminAbuseTheme et AdminAbuseThemeEndsAt ; Config/AdminAbuse.ReadTheme). Un événement live peut aussi porter
-- un thème (Config/AdminAbuse.LiveEventThemes, point 7 de L-791 : ITEM RAIN) ; un thème d'admin abuse passe devant.
--
-- Le modèle ReplicatedStorage/Assets/FX/<Theme.Fx> de Clément (« FX_Event_<Id> », sans script) est la source de TOUTES les
-- valeurs (ses attributs ; absents : la valeur du jeu reste) :
--   - lumière : fondu de FadeTime s (2) de l'Atmosphere, du ColorCorrectionEffect de Lighting et de Lighting.ColorShift_Top
--     vers le thème, mélangés aux valeurs d'avant (relues au démarrage) par Strength (× NightFactor la nuit, attribut
--     NightPhase = « Night » du Workspace) : AtmColor, AtmDecay, AtmDensity, AtmHaze, AtmGlare, AtmOffset, CcTint,
--     CcSaturationDelta, CcContrastDelta, CcBrightnessDelta (écarts), ColorShiftTop ; Disco : Color1, Color2, Color3 et
--     CycleTime (CcTint qui glisse en continu de l'une à l'autre, ColorShiftTop au quart de cette teinte). JAMAIS ClockTime,
--     Brightness, Ambient, OutdoorAmbient (SkyController), ni le mur de nuit, ni les vigiles. À la fin ou au STOP : fondu
--     de retour, puis retour exact aux valeurs relues au démarrage ;
--   - pluie : la RainCell (PrimaryPart) clonée sur une grille de RainCellSize studs alignée sur le monde, à RainTopY studs
--     au-dessus du sol (Y 0), roulée de RainTilt degrés autour de Z ; les RainMaxCells cases les plus proches de la caméra
--     à moins de RainActiveRadius ; une case au-delà de RainOffRadius s'éteint (détruite 10 s plus tard). Clément (V2) veut
--     la pluie PARTOUT dans la vue, toits compris : pas de test de case couverte ; à la place, émetteurs éteints tant que
--     la caméra est sous un toit (rayon vers le haut, murs invisibles traversés) et pendant l'ouverture d'un colis du joueur
--     local (RevealController). Téléphone (PreferredInput tactile) : RainMaxCellsMobile, émetteurs sans attribut Mobile
--     retirés, Rate × RainRateScaleMobile. Appareil faible (ShatterController.IsLowEnd) ou LowEnd = « TintOnly » sur un
--     appareil faible : lumière seule, aucune pluie ;
--   - musique : MusicName (Sound de Assets/Music, facultatif : absent, rien), en boucle à MusicVolume, avec le fondu.
--     L-1050 point 15 (Features.EventDisplay) : jouée par MusicController à la place du fond, plus ici par-dessus lui.
-- Un seul thème à la fois : un nouveau fait d'abord sortir l'ancien (fondu), puis entre.
-- Lot D du 16/12 (L-929 point 1, Clément : « Luck et Speed ensemble : les deux ciels doivent se voir » ; Features.AdminFixes1612
-- / …Dev) : tous les thèmes voulus jouent ensemble (WantedAll : admin abuse, chaque boost qui a son décor, événement live) ;
-- chacun entre et sort par son fondu et garde sa pluie ; lumière mélangée (Mix), remise exactement à la sortie du dernier ; une
-- seule musique (celle du premier thème entré qui en a une). Coupé : un seul thème, exactement comme avant.
--
-- L-1023 (Clément 24/12, Shared/EventDecor) : quand le serveur publie le décor de DISCO ou de METEOR SHOWER (ses modèles sont dans
-- la place et l'interrupteur est allumé), la lumière du thème prend les valeurs de ses scripts (EventDecor.ThemeLight, pleine force).
-- La teinte qui défile de FX_Event_Disco (Color1 à Color3) est coupée partout, décor publié ou non (Clément 24/12, oui de
-- Cantin) : elle recolorait tout l'écran, objets et caisses compris ; CcTint du modèle reste. Le reste, sans décor : comme avant.
-- Clément 25/12 : le décor est suivi dès qu'il arrive (plus au relevé suivant, un saut de couleur vers 1 s) ; un thème qui s'en va
-- garde sa lumière pendant son fondu, le serveur retirant le décor juste après lui.
--
-- L-1038 (Clément 24/12, ZoneLifeController) : voile de la petite pluie, un thème léger de la plus basse priorité. Il s'écrit sur la
-- lumière du jeu et sous les thèmes : il s'efface à mesure qu'un thème entre, et les valeurs « d'avant » d'un thème sont toujours
-- celles du jeu, jamais celles du voile. SetVeil(0) : retour exact. La part de Lighting (Brightness, OutdoorAmbient) passe par
-- SkyController.SetVeil, seul à l'écrire ; la nuit y passe devant. Sans pluie : rien ici ne change.
--
-- L-1057 (Clément 25/12, Features.MomentSounds) : la pluie ou l'orage d'un thème commence (START_SOUNDS), et la fin de DISCO : un son
-- chacun, pour ce joueur, une fois. Thème déjà là à l'arrivée du joueur : pas de son de début. Son absent : rien.
--
-- API (client, bancs) :
--   EventThemeController.HasStartSound(born) -> boolean   L-1057 : un thème parti avec ce lancement (os.clock) a son propre son de début
--   EventThemeController.Blend(orig, attrs, k, tint?) -> valeurs   pure : valeurs de lumière à la force k (0 = orig exact)
--   EventThemeController.Wanted(adminTheme?, liveEventId?, liveEndsAt?, now, map) -> Id?   pure : thème voulu
--   EventThemeController.WantedAll(adminTheme?, running, boostMap, liveEventId?, liveEndsAt?, now, map) -> { Id }   pure (Lot D)
--   EventThemeController.Mix(orig, { { values, weight } }) -> valeurs   pure (Lot D) : lumière de plusieurs thèmes
--   EventThemeController.GetState() -> { Theme: string?, Weight: number, Cells: number, RainOn: boolean, Themes: { string } }
--   EventThemeController.SetVeil(force, recette)   L-1038 : voile de pluie, 0 à 1 ; recette = ZoneLife.RainLight

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")

local function optional(name: string): any
	local ok, value = pcall(function(): any
		local module = Config:FindFirstChild(name)
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" then value else nil
end

local AdminAbuse: any = optional("AdminAbuse")
local LiveEvents: any = optional("LiveEvents")
local Features: any = optional("Features")
local ProductIds: any = optional("ProductIds")
local Music: any = optional("Music")
local EventDecor: any = (function(): any
	local ok, value = pcall(function(): any
		local module = Shared:FindFirstChild("EventDecor")
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" then value else nil
end)()

-- L-1057 : absent (bancs), comme avant.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

local EventThemeController = {}

-- L-1057 : sons de Clément (Assets/Sounds). METEOR SHOWER : le réveil du volcan (EventDecor/VolcanoScene).
local START_SOUNDS: { [string]: string } = { Cloverfall = "Event_CloverStart", MoneyRain = "Event_MoneyStart", SpeedStorm = "Event_Storm" }
local VOLCANO_THEME, VOLCANO_SOUND = "MeteorShower", "Volcano_Rumble"
local DISCO_THEME, DISCO_END_SOUND = "Disco", "Event_DiscoEnd"
local JOIN_GRACE = 2 -- s : comme Config/EventTop.JoinGrace, ce qui tourne déjà à l'arrivée n'a pas de son de début
local SAME_LAUNCH = 2 -- s : comme Config/EventTop.BatchMax, un thème et ses boosts arrivent un message à la fois

local RAIN_STEP = 0.25 -- s entre deux relevés de la grille et du toit
local CELL_LINGER = 10 -- s : une case éteinte laisse finir ses gouttes
local NIGHT_PHASE = "Night"

export type Values = {
	AtmColor: Color3?,
	AtmDecay: Color3?,
	AtmDensity: number?,
	AtmHaze: number?,
	AtmGlare: number?,
	AtmOffset: number?,
	CcTint: Color3?,
	CcSaturation: number?,
	CcContrast: number?,
	CcBrightness: number?,
	ShiftTop: Color3,
}

local function num(value: any, fallback: number): number
	return if type(value) == "number" and value == value and value > -math.huge and value < math.huge then value else fallback
end

local function color(value: any): Color3?
	return if typeof(value) == "Color3" then value else nil
end

local function lerpN(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- Valeurs de lumière à la force `k` (0 à 1) : orig mélangé aux attributs du thème ; `tint` (Disco) remplace CcTint et
-- ColorShiftTop (au quart). Un attribut absent : la valeur d'origine. Pure (bancs).
function EventThemeController.Blend(orig: Values, attrs: { [string]: any }, k: number, tint: Color3?): Values
	local t = math.clamp(k, 0, 1)
	local function mixColor(from: Color3?, to: Color3?): Color3?
		if from == nil then
			return nil
		end
		return if to ~= nil then from:Lerp(to, t) else from
	end
	local function mixNum(from: number?, to: any): number?
		if from == nil then
			return nil
		end
		return if type(to) == "number" then lerpN(from, to, t) else from
	end
	local function addNum(from: number?, delta: any): number?
		if from == nil then
			return nil
		end
		return from + num(delta, 0) * t
	end
	local shiftTarget = color(attrs.ColorShiftTop)
	if tint ~= nil then
		shiftTarget = Color3.new(tint.R * 0.25, tint.G * 0.25, tint.B * 0.25)
	end
	return {
		AtmColor = mixColor(orig.AtmColor, color(attrs.AtmColor)),
		AtmDecay = mixColor(orig.AtmDecay, color(attrs.AtmDecay)),
		AtmDensity = mixNum(orig.AtmDensity, attrs.AtmDensity),
		AtmHaze = mixNum(orig.AtmHaze, attrs.AtmHaze),
		AtmGlare = mixNum(orig.AtmGlare, attrs.AtmGlare),
		AtmOffset = mixNum(orig.AtmOffset, attrs.AtmOffset),
		CcTint = mixColor(orig.CcTint, tint or color(attrs.CcTint)),
		CcSaturation = addNum(orig.CcSaturation, attrs.CcSaturationDelta),
		CcContrast = addNum(orig.CcContrast, attrs.CcContrastDelta),
		CcBrightness = addNum(orig.CcBrightness, attrs.CcBrightnessDelta),
		ShiftTop = (mixColor(orig.ShiftTop, shiftTarget) :: Color3),
	}
end

-- Thème voulu : celui de l'admin abuse s'il y en a un, sinon celui de l'événement live en cours (`map` : Id d'événement →
-- Id de thème), s'il n'est pas fini. Pure (bancs).
function EventThemeController.Wanted(adminTheme: string?, liveEventId: any, liveEndsAt: any, now: number, map: { [string]: string }): string?
	if adminTheme ~= nil then
		return adminTheme
	end
	if type(liveEventId) ~= "string" then
		return nil
	end
	local id = map[liveEventId]
	if id == nil or (type(liveEndsAt) == "number" and liveEndsAt <= now) then
		return nil
	end
	return id
end

-- L-880 point 3 : Id du thème d'un admin abuse lancé à la main (`running` = AdminAbuse.ReadActive, `map` = BoostThemes : Id du
-- boost → { Theme, MinFactor }) ; le premier boost en cours dont le facteur atteint MinFactor. Pure (bancs).
function EventThemeController.BoostTheme(running: any, map: any): string?
	if type(running) ~= "table" or type(map) ~= "table" then
		return nil
	end
	for _, boost in running do
		local rule = map[boost.Boost.Id]
		if type(rule) == "table" and boost.Factor >= rule.MinFactor then
			return rule.Theme
		end
	end
	return nil
end

-- Teinte Disco au temps `t` : Color1 → Color2 → Color3 → Color1, un tour en `cycle` s, adoucie (jamais un flash).
local function cycleTint(attrs: { [string]: any }, t: number): Color3?
	local c1, c2, c3 = color(attrs.Color1), color(attrs.Color2), color(attrs.Color3)
	if c1 == nil or c2 == nil or c3 == nil then
		return nil
	end
	local cycle = math.max(num(attrs.CycleTime, 15), 1)
	local p = (t % cycle) / cycle * 3
	local i = math.floor(p)
	local f = p - i
	f = f * f * (3 - 2 * f)
	local list = { c1, c2, c3, c1 }
	return list[i + 1]:Lerp(list[i + 2], f)
end

------------------------------------------------------------------------------
-- État
------------------------------------------------------------------------------

type Cell = { part: BasePart, cx: number, cz: number }

type Active = {
	id: string,
	model: Instance,
	attrs: { [string]: any },
	orig: Values,
	atm: Atmosphere?,
	cc: ColorCorrectionEffect?,
	weight: number, -- 0 à 1, fondu
	k: number, -- force appliquée (Strength × nuit), suivie en douceur
	folder: Instance?,
	template: BasePart?,
	cells: { [string]: Cell },
	rainOn: boolean,
	lastRain: number,
	sound: Sound?,
	musicVolume: number,
	decor: boolean, -- L-1023 : attrs pris dans le décor de Clément
}

local active: Active? = nil
local wanted: string? = nil
-- Lot D du 16/12 (L-929 point 1, Features.AdminFixes1612) : plusieurs thèmes à la fois (Luck et Speed ensemble), dans l'ordre
-- d'entrée ; vides coupé.
local actives: { Active } = {}
local wantedSet: { [string]: boolean } = {}
local wantedOrder: { string } = {}
local failed: { [string]: boolean } = {} -- décor introuvable : pas réessayé à chaque image tant qu'il est voulu
local base: { orig: Values, atm: Atmosphere?, cc: ColorCorrectionEffect? }? = nil -- lumière relue à l'entrée du premier
local loop: RBXScriptConnection? = nil
local missing: { [string]: boolean } = {} -- décors introuvables déjà signalés (une ligne chacun)

-- Lot D : Features.AdminFixes1612 (partout) ou AdminFixes1612Dev (jeu DEV, TEST, LAB), lus à chaque appel.
local function fixesOn(): boolean
	if Features == nil then
		return false
	end
	return Features.AdminFixes1612 == true or (Features.AdminFixes1612Dev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end

local function isWanted(id: string): boolean
	return wanted == id or wantedSet[id] == true
end

local function on(): boolean
	if AdminAbuse == nil or type(AdminAbuse.ThemeById) ~= "table" or Features == nil then
		return false
	end
	if Features.AdminAbuseThemes == true then
		return true
	end
	return Features.AdminAbuseThemesDev == true and ProductIds ~= nil and ProductIds.IsDev == true
end

-- L-880 : Features.AdminL880 (partout) ou AdminL880Dev (jeu DEV, TEST, LAB), lus à chaque appel.
local function l880On(): boolean
	if Features == nil or type(AdminAbuse.BoostThemes) ~= "table" or type(AdminAbuse.ReadActive) ~= "function" then
		return false
	end
	return Features.AdminL880 == true or (Features.AdminL880Dev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end

local function controller(name: string): any
	local ok, value = pcall(function(): any
		local module = script.Parent:FindFirstChild(name)
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" then value else nil
end

local function lowEnd(): boolean
	local shatter = controller("ShatterController")
	if shatter == nil or type(shatter.IsLowEnd) ~= "function" then
		return false
	end
	local ok, result = pcall(shatter.IsLowEnd)
	return ok and result == true
end

local function isPhone(): boolean
	local ok, phone = pcall(function(): boolean
		local input = game:GetService("UserInputService")
		local preferred = (input :: any).PreferredInput
		if preferred ~= nil then
			return preferred == (Enum :: any).PreferredInput.Touch
		end
		return input.TouchEnabled and not input.KeyboardEnabled
	end)
	return ok and phone == true
end

-- Ouverture d'un colis du joueur local en cours (cinématique) : pluie éteinte.
local function revealing(): boolean
	local reveal = controller("RevealController")
	if reveal == nil or type(reveal.GetState) ~= "function" then
		return false
	end
	local ok, list = pcall(reveal.GetState)
	if not ok or type(list) ~= "table" then
		return false
	end
	for _, scene in list do
		if type(scene) == "table" and scene.Opener == true then
			return true
		end
	end
	return false
end

local function fxModel(id: string): Instance?
	local def = AdminAbuse.ThemeById[id]
	if def == nil then
		return nil
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local fx = if assets then assets:FindFirstChild("FX") else nil
	return if fx then fx:FindFirstChild(def.Fx) else nil
end

-- L-1023 : le décor de ce thème est-il publié par le serveur (ReplicatedStorage/EventScene) ?
local function decorOn(id: string): boolean
	if EventDecor == nil or EventDecor.ThemeKind[id] == nil then
		return false
	end
	local scene = EventDecor.Scene()
	return scene ~= nil and scene:GetAttribute("Kind") == EventDecor.ThemeKind[id]
end

-- Attributs du thème : ceux de son modèle FX ; décor publié : la lumière des scripts de Clément, sans la teinte qui défile.
local function themeAttrs(id: string, model: Instance, decor: boolean): { [string]: any }
	local attrs = model:GetAttributes()
	if EventDecor ~= nil then
		for _, name in EventDecor.TintDrop do
			attrs[name] = nil
		end
	end
	if decor then
		for _, name in EventDecor.ThemeDrop do
			attrs[name] = nil
		end
		for name, value in EventDecor.ThemeLight[id] do
			attrs[name] = value
		end
		attrs.Strength = 1
	end
	return attrs
end

EventThemeController.ThemeAttrs = themeAttrs -- bancs

local function readOrig(atm: Atmosphere?, cc: ColorCorrectionEffect?): Values
	return {
		AtmColor = if atm then atm.Color else nil,
		AtmDecay = if atm then atm.Decay else nil,
		AtmDensity = if atm then atm.Density else nil,
		AtmHaze = if atm then atm.Haze else nil,
		AtmGlare = if atm then atm.Glare else nil,
		AtmOffset = if atm then atm.Offset else nil,
		CcTint = if cc then cc.TintColor else nil,
		CcSaturation = if cc then cc.Saturation else nil,
		CcContrast = if cc then cc.Contrast else nil,
		CcBrightness = if cc then cc.Brightness else nil,
		ShiftTop = Lighting.ColorShift_Top,
	}
end

local function write(state: Active, values: Values)
	local atm, cc = state.atm, state.cc
	if atm and atm.Parent then
		atm.Color = values.AtmColor or atm.Color
		atm.Decay = values.AtmDecay or atm.Decay
		atm.Density = values.AtmDensity or atm.Density
		atm.Haze = values.AtmHaze or atm.Haze
		atm.Glare = values.AtmGlare or atm.Glare
		atm.Offset = values.AtmOffset or atm.Offset
	end
	if cc and cc.Parent then
		cc.TintColor = values.CcTint or cc.TintColor
		cc.Saturation = values.CcSaturation or cc.Saturation
		cc.Contrast = values.CcContrast or cc.Contrast
		cc.Brightness = values.CcBrightness or cc.Brightness
	end
	Lighting.ColorShift_Top = values.ShiftTop
end

------------------------------------------------------------------------------
-- Voile de la petite pluie (L-1038)
------------------------------------------------------------------------------

type VeilRecipe = {
	AtmosphereColor: Color3,
	AtmosphereDecay: Color3,
	AtmosphereBlend: number,
	DensityAdd: number,
	HazeAdd: number,
	BrightnessCut: number,
	OutdoorAmbient: Color3,
	OutdoorBlend: number,
	Tint: Color3,
	Saturation: number,
	Contrast: number,
}
type Veil = { force: number, recipe: VeilRecipe, orig: Values, atm: Atmosphere?, cc: ColorCorrectionEffect? }

local veil: Veil? = nil -- nil : aucune pluie, rien n'est touché

local function skyVeil(force: number, recipe: VeilRecipe)
	local sky = controller("SkyController")
	if sky ~= nil and type(sky.SetVeil) == "function" then
		(sky.SetVeil :: any)(force, recipe)
	end
end

-- `orig` sous le voile, à la part `share` (0 : un thème le couvre en entier) de sa force, la même part donnée à SkyController ;
-- sans voile : `orig` lui-même.
local function veiled(orig: Values, share: number): Values
	local current = veil
	if current == nil then
		return orig
	end
	local recipe = current.recipe
	local q = current.force * share
	skyVeil(q, recipe)
	if q <= 0 then
		return orig
	end
	local values = table.clone(orig)
	values.AtmColor = if orig.AtmColor then orig.AtmColor:Lerp(recipe.AtmosphereColor, recipe.AtmosphereBlend * q) else nil
	values.AtmDecay = if orig.AtmDecay then orig.AtmDecay:Lerp(recipe.AtmosphereDecay, recipe.AtmosphereBlend * q) else nil
	values.AtmDensity = if orig.AtmDensity then orig.AtmDensity + recipe.DensityAdd * q else nil
	values.AtmHaze = if orig.AtmHaze then orig.AtmHaze + recipe.HazeAdd * q else nil
	values.CcTint = if orig.CcTint then orig.CcTint:Lerp(recipe.Tint, q) else nil
	values.CcSaturation = if orig.CcSaturation then orig.CcSaturation + recipe.Saturation * q else nil
	values.CcContrast = if orig.CcContrast then orig.CcContrast + recipe.Contrast * q else nil
	return values
end

-- Écrit le voile seul (aucun thème ne joue) ; à force 0, les valeurs du jeu exactement.
local function showVeil()
	local current = veil
	if current ~= nil then
		write({ atm = current.atm, cc = current.cc } :: any, veiled(current.orig, 1))
	end
end

function EventThemeController.SetVeil(force: number, recipe: VeilRecipe)
	local wantedForce = math.clamp(force, 0, 1)
	local current = veil
	if current == nil then
		if wantedForce == 0 then
			return
		end
		local atm = Lighting:FindFirstChildOfClass("Atmosphere")
		local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
		local orig = if base then base.orig elseif active then active.orig else readOrig(atm, cc)
		current = { force = 0, recipe = recipe, orig = orig, atm = atm, cc = cc }
		veil = current
	end
	(current :: Veil).force = wantedForce
	if active == nil and #actives == 0 then
		showVeil() -- un thème qui joue s'écrit lui-même à chaque pas, le voile dessous
	end
	if wantedForce == 0 then
		veil = nil
		skyVeil(0, recipe)
	end
end

------------------------------------------------------------------------------
-- Pluie
------------------------------------------------------------------------------

local function setEmitters(part: Instance, enabled: boolean)
	for _, child in part:GetDescendants() do
		if child:IsA("ParticleEmitter") then
			child.Enabled = enabled
		end
	end
end

-- Caméra sous un toit : un rayon vers le haut touche une pièce visible avant RainTopY (murs invisibles traversés).
local function underRoof(state: Active, origin: Vector3, height: number): boolean
	local ignore: { Instance } = {}
	if state.folder then
		table.insert(ignore, state.folder)
	end
	local character = Players.LocalPlayer.Character
	if character then
		table.insert(ignore, character)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	for _ = 1, 4 do
		params.FilterDescendantsInstances = ignore
		local hit = Workspace:Raycast(origin, Vector3.new(0, math.max(height, 1), 0), params)
		if hit == nil then
			return false
		end
		local part = hit.Instance
		if part:IsA("BasePart") and part.Transparency >= 1 then
			table.insert(ignore, part)
		else
			return true
		end
	end
	return false
end

local function stepRain(state: Active)
	local template = state.template
	local folder = state.folder
	local camera = Workspace.CurrentCamera
	if template == nil or folder == nil or camera == nil then
		return
	end
	local attrs = state.attrs
	local phone = isPhone()
	local size = math.max(num(attrs.RainCellSize, 60), 10)
	local topY = num(attrs.RainTopY, 62)
	local activeR = num(attrs.RainActiveRadius, 150)
	local offR = math.max(num(attrs.RainOffRadius, 190), activeR)
	local maxCells = math.floor(if phone then num(attrs.RainMaxCellsMobile, 9) else num(attrs.RainMaxCells, 16))
	local scale = num(attrs.RainRateScaleMobile, 0.8)
	local tilt = math.rad(num(attrs.RainTilt, 0))
	local p = camera.CFrame.Position
	local x0, z0 = math.floor(p.X / size), math.floor(p.Z / size)
	local reach = math.ceil(activeR / size)
	local candidates: { { key: string, cx: number, cz: number, d: number } } = {}
	for ix = x0 - reach, x0 + reach do
		for iz = z0 - reach, z0 + reach do
			local cx, cz = (ix + 0.5) * size, (iz + 0.5) * size
			local d = math.sqrt((cx - p.X) ^ 2 + (cz - p.Z) ^ 2)
			if d <= activeR then
				table.insert(candidates, { key = `{ix},{iz}`, cx = cx, cz = cz, d = d })
			end
		end
	end
	table.sort(candidates, function(a: { d: number }, b: { d: number }): boolean
		return a.d < b.d
	end)
	local keep: { [string]: boolean } = {}
	local count = 0
	for _, c in candidates do
		if count >= maxCells then
			break
		end
		keep[c.key] = true
		count += 1
		if state.cells[c.key] == nil then
			local part = template:Clone()
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Transparency = 1
			part.CFrame = CFrame.new(c.cx, topY, c.cz) * CFrame.Angles(0, 0, tilt)
			for _, child in part:GetDescendants() do
				if child:IsA("ParticleEmitter") then
					if phone and child:GetAttribute("Mobile") ~= true then
						child:Destroy()
					elseif phone then
						child.Rate *= scale
					end
				end
			end
			setEmitters(part, state.rainOn)
			part.Parent = folder
			state.cells[c.key] = { part = part, cx = c.cx, cz = c.cz }
		end
	end
	for key, cell in state.cells do
		local d = math.sqrt((cell.cx - p.X) ^ 2 + (cell.cz - p.Z) ^ 2)
		if not keep[key] and d > offR then
			setEmitters(cell.part, false)
			task.delay(CELL_LINGER, function()
				cell.part:Destroy()
			end)
			state.cells[key] = nil
		end
	end
	-- Émetteurs : seulement thème bien entré, caméra à ciel ouvert, pas d'ouverture de colis du joueur.
	local want = state.weight > 0.5 and isWanted(state.id) and not revealing() and not underRoof(state, p, topY - p.Y)
	if want ~= state.rainOn then
		state.rainOn = want
		for _, cell in state.cells do
			setEmitters(cell.part, want)
		end
	end
end

------------------------------------------------------------------------------
-- Sons (L-1057)
------------------------------------------------------------------------------

local listenFrom = math.huge -- os.clock()
local startedAt: { [string]: number } = {} -- thèmes voulus : début (os.clock) ; -math.huge : là avant le joueur
local toPlay: { [string]: boolean } = {} -- son de début à jouer quand sa pluie peut tomber
local startSounds: { [string]: Sound } = {} -- coupés si le thème s'en va avant leur fin

-- Après chaque relevé : thèmes arrivés et partis.
local function noteThemes()
	if moments == nil then
		return
	end
	for id in table.clone(startedAt) do
		if not isWanted(id) then
			local sound: Sound? = startSounds[id]
			if sound then
				sound:Destroy()
			end
			startedAt[id], toPlay[id], startSounds[id] = nil, nil, nil
			if id == DISCO_THEME then
				moments.Play(DISCO_END_SOUND)
			end
		end
	end
	local now = os.clock()
	local ids: { string } = if wanted ~= nil then { wanted } else wantedOrder
	for _, id in ids do
		if startedAt[id] == nil then
			local fresh = now >= listenFrom
			startedAt[id] = if fresh then now else -math.huge
			if fresh and START_SOUNDS[id] ~= nil then
				toPlay[id] = true
			end
		end
	end
end

-- À chaque image d'un thème : la pluie tombe à partir de la moitié du fondu (stepRain), son son part là.
local function soundStart(state: Active)
	if toPlay[state.id] and state.weight > 0.5 then
		toPlay[state.id] = nil
		startSounds[state.id] = moments.Play(START_SOUNDS[state.id])
	end
end

local function volcanoWakes(): boolean
	local ok, on = pcall(function(): boolean
		local live: any = (require :: any)(Shared:FindFirstChild("LiveFeatures"))
		return EventDecor.Ready(EventDecor.Kinds.Volcano) and live.On(EventDecor.Switches.Volcano) and live.On("EventActions")
	end)
	return ok and on == true
end

------------------------------------------------------------------------------
-- Entrée, sortie, tour
------------------------------------------------------------------------------

local function musicVolumeScale(): number
	local attribute = if Music and type(Music.VolumeAttribute) == "string" then Music.VolumeAttribute else nil
	local value = if attribute then Players.LocalPlayer:GetAttribute(attribute) else nil
	return if type(value) == "number" then math.clamp(value, 0, 1) else 1
end

local function findMusic(name: any): Sound?
	if type(name) ~= "string" or name == "" then
		return nil
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("Music") else nil
	local found = if folder then folder:FindFirstChild(name, true) else nil
	return if found and found:IsA("Sound") then found else nil
end

local function featureOn(name: string): boolean
	return Features ~= nil and (Features[name] == true or (Features[name .. "Dev"] == true and ProductIds ~= nil and ProductIds.IsDev == true))
end

local function enter(id: string): Active?
	local model = fxModel(id)
	if model == nil then
		if not missing[id] then
			missing[id] = true
			warn(`[EventThemeController] décor du thème {id} introuvable (Assets/FX) : rien n'est joué`)
		end
		return nil
	end
	local decor = decorOn(id)
	local attrs = themeAttrs(id, model, decor)
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	local state: Active = {
		id = id,
		model = model,
		attrs = attrs,
		orig = if veil then veil.orig else readOrig(atm, cc), -- L-1038 : jamais les valeurs du voile de pluie
		atm = atm,
		cc = cc,
		weight = 0,
		k = 0,
		folder = nil,
		template = nil,
		cells = {},
		rainOn = false,
		lastRain = 0,
		sound = nil,
		musicVolume = num(attrs.MusicVolume, 0.15),
		decor = decor,
	}
	local tintOnly = lowEnd()
	if not tintOnly then
		local cell = (if model:IsA("Model") then model.PrimaryPart else nil) or model:FindFirstChild("RainCell")
		if cell and cell:IsA("BasePart") then
			local folder = Instance.new("Folder")
			folder.Name = "EventThemeRain"
			folder.Parent = Workspace.CurrentCamera or Workspace
			state.folder = folder
			state.template = cell
		end
	end
	local music = if featureOn("EventDisplay") then nil else findMusic(attrs.MusicName) -- L-1050 : MusicController
	if music then
		local sound = music:Clone()
		sound.Looped = true
		sound.Volume = 0
		sound.Parent = game:GetService("SoundService")
		sound:Play()
		state.sound = sound
	end
	return state
end

-- Pluie et musique d'un thème retirées (la lumière n'est pas touchée).
local function release(state: Active)
	local folder = state.folder
	if folder then
		for _, cell in state.cells do
			setEmitters(cell.part, false)
		end
		task.delay(CELL_LINGER, function()
			folder:Destroy()
		end)
	end
	local sound = state.sound
	if sound then
		sound:Stop()
		sound:Destroy()
	end
end

local function leave(state: Active)
	write(state, state.orig) -- retour exact aux valeurs relues au démarrage
	showVeil() -- L-1038 : une pluie encore là reprend sa part
	release(state)
end

-- Lot D : lumière de plusieurs thèmes ensemble. `parts` = valeurs de chaque thème à sa pleine force (Blend) et son poids de
-- fondu ; résultat = orig + Σ poids × (valeurs − orig) / max(1, Σ poids) : un thème seul donne exactement Blend à sa force
-- (Blend est linéaire), deux thèmes entrés se partagent la teinte (moyenne), sans jamais dépasser l'écart d'un thème. Pure.
function EventThemeController.Mix(orig: Values, parts: { { values: Values, weight: number } }): Values
	local total = 0
	for _, part in parts do
		total += part.weight
	end
	local scale = 1 / math.max(1, total)
	local function mixNumber(field: string): number?
		local from = (orig :: any)[field]
		if type(from) ~= "number" then
			return nil
		end
		local value = from
		for _, part in parts do
			local to = (part.values :: any)[field]
			if type(to) == "number" then
				value += (to - from) * part.weight * scale
			end
		end
		return value
	end
	local function mixColor(field: string): Color3?
		local from = (orig :: any)[field]
		if typeof(from) ~= "Color3" then
			return nil
		end
		local r, g, b = from.R, from.G, from.B
		for _, part in parts do
			local to = (part.values :: any)[field]
			if typeof(to) == "Color3" then
				r += (to.R - from.R) * part.weight * scale
				g += (to.G - from.G) * part.weight * scale
				b += (to.B - from.B) * part.weight * scale
			end
		end
		return Color3.new(math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
	end
	return {
		AtmColor = mixColor("AtmColor"),
		AtmDecay = mixColor("AtmDecay"),
		AtmDensity = mixNumber("AtmDensity"),
		AtmHaze = mixNumber("AtmHaze"),
		AtmGlare = mixNumber("AtmGlare"),
		AtmOffset = mixNumber("AtmOffset"),
		CcTint = mixColor("CcTint"),
		CcSaturation = mixNumber("CcSaturation"),
		CcContrast = mixNumber("CcContrast"),
		CcBrightness = mixNumber("CcBrightness"),
		ShiftTop = (mixColor("ShiftTop") or orig.ShiftTop) :: Color3,
	}
end

-- Lot D : un tour de plusieurs thèmes (voulus : wantedSet, dans l'ordre wantedOrder). Chaque thème entre et sort par son propre
-- fondu, garde sa pluie ; la lumière est leur mélange (Mix) sur les valeurs relues à l'entrée du premier, remises exactement
-- quand le dernier est sorti ; la musique est celle du premier thème entré qui en a une (une seule à la fois).
local function stepMulti(dt: number)
	for _, id in wantedOrder do
		local present = false
		for _, state in actives do
			if state.id == id then
				present = true
			end
		end
		if not present and not failed[id] then
			local state = enter(id)
			if state == nil then
				failed[id] = true
			else
				local shared = base
				if shared == nil then
					base = { orig = state.orig, atm = state.atm, cc = state.cc }
				else
					state.orig, state.atm, state.cc = shared.orig, shared.atm, shared.cc
				end
				table.insert(actives, state)
			end
		end
	end
	if #actives == 0 then
		return
	end
	local night = Workspace:GetAttribute("NightPhase") == NIGHT_PHASE
	local parts: { { values: Values, weight: number } } = {}
	local musicTaken = false
	for index = #actives, 1, -1 do
		local current = actives[index]
		local fade = math.max(num(current.attrs.FadeTime, 2), 0.1)
		local entering = wantedSet[current.id] == true
		current.weight = math.clamp(current.weight + (if entering then dt else -dt) / fade, 0, 1)
		if not entering and current.weight <= 0 then
			release(current)
			table.remove(actives, index)
		end
	end
	local shared = base
	if #actives == 0 then
		if shared ~= nil then
			write({ atm = shared.atm, cc = shared.cc } :: any, shared.orig) -- retour exact aux valeurs relues au début
			showVeil() -- L-1038
		end
		base = nil
		return
	end
	local cover = 0 -- L-1038 : le thème le plus entré couvre d'autant le voile de pluie
	for _, current in actives do
		cover = math.max(cover, current.weight)
	end
	local under = if shared ~= nil then veiled(shared.orig, 1 - cover * cover * (3 - 2 * cover)) else nil
	for _, current in actives do
		local fade = math.max(num(current.attrs.FadeTime, 2), 0.1)
		local targetK = math.clamp(num(current.attrs.Strength, 1), 0, 1) * (if night then num(current.attrs.NightFactor, 0.5) else 1)
		current.k += (targetK - current.k) * math.clamp(dt / fade, 0, 1)
		if current.k == 0 then
			current.k = targetK
		end
		soundStart(current)
		local w = current.weight
		local smooth = w * w * (3 - 2 * w)
		local tint = cycleTint(current.attrs, os.clock())
		table.insert(parts, { values = EventThemeController.Blend(under or current.orig, current.attrs, current.k, tint), weight = smooth })
		local sound = current.sound
		if sound then
			sound.Volume = if musicTaken then 0 else current.musicVolume * smooth * musicVolumeScale()
			musicTaken = true
		end
		current.lastRain += dt
		if current.lastRain >= RAIN_STEP then
			current.lastRain = 0
			local ok, err = pcall(stepRain :: any, current) -- :: any : ancien solveur (pcall à une valeur)
			if not ok then
				warn(`[EventThemeController] pluie : {err}`)
			end
		end
	end
	if under ~= nil then
		write(actives[1], EventThemeController.Mix(under, parts))
	end
end

local function step(dt: number)
	local state = active
	if state == nil then
		local id = wanted
		if id == nil then
			local multiIdle = #actives == 0 -- Lot D : aussi plus aucun thème du mode à plusieurs à faire entrer
			for themeId in wantedSet do
				multiIdle = multiIdle and failed[themeId] == true
			end
			if loop and multiIdle then
				loop:Disconnect()
				loop = nil
			end
			return
		end
		state = enter(id)
		active = state
		if state == nil then
			wanted = nil
			return
		end
	end
	local current = state :: Active
	local fade = math.max(num(current.attrs.FadeTime, 2), 0.1)
	local entering = wanted == current.id
	current.weight = math.clamp(current.weight + (if entering then dt else -dt) / fade, 0, 1)
	if not entering and current.weight <= 0 then
		leave(current)
		active = nil
		return
	end
	local night = Workspace:GetAttribute("NightPhase") == NIGHT_PHASE
	local targetK = math.clamp(num(current.attrs.Strength, 1), 0, 1) * (if night then num(current.attrs.NightFactor, 0.5) else 1)
	current.k += (targetK - current.k) * math.clamp(dt / fade, 0, 1) -- la nuit change en douceur
	if current.k == 0 then
		current.k = targetK
	end
	soundStart(current)
	local w = current.weight
	local smooth = w * w * (3 - 2 * w)
	local tint = cycleTint(current.attrs, os.clock())
	write(current, EventThemeController.Blend(veiled(current.orig, 1 - smooth), current.attrs, smooth * current.k, tint))
	local sound = current.sound
	if sound then
		sound.Volume = current.musicVolume * smooth * musicVolumeScale()
	end
	current.lastRain += dt
	if current.lastRain >= RAIN_STEP then
		current.lastRain = 0
		local ok, err = pcall(stepRain :: any, current) -- :: any : ancien solveur (pcall à une valeur)
		if not ok then
			warn(`[EventThemeController] pluie : {err}`)
		end
	end
end

-- Lot D : tous les thèmes voulus, dans l'ordre : celui de l'admin abuse, puis celui de chaque boost en cours qui atteint son
-- MinFactor (`running` = AdminAbuse.ReadActive, `boostMap` = BoostThemes ; nil : aucun), puis celui de l'événement live pas fini.
-- Sans doublon. Pure (bancs).
function EventThemeController.WantedAll(adminTheme: string?, running: any, boostMap: any, liveEventId: any, liveEndsAt: any, now: number, liveMap: { [string]: string }): { string }
	local list: { string } = {}
	local function add(id: string?)
		if id ~= nil and table.find(list, id) == nil then
			table.insert(list, id)
		end
	end
	add(adminTheme)
	if type(running) == "table" and type(boostMap) == "table" then
		for _, boost in running do
			local rule = boostMap[boost.Boost.Id]
			if type(rule) == "table" and boost.Factor >= rule.MinFactor then
				add(rule.Theme)
			end
		end
	end
	add(EventThemeController.Wanted(nil, liveEventId, liveEndsAt, now, liveMap))
	return list
end

-- L-1023 : décor publié ou retiré pendant que le thème joue (le serveur le publie un demi-tour après l'attribut du thème).
local function followDecor()
	local playing: { Active } = table.clone(actives)
	if active ~= nil then
		table.insert(playing, active)
	end
	for _, state in playing do
		local decor = decorOn(state.id)
		if decor ~= state.decor and isWanted(state.id) then
			state.decor = decor
			state.attrs = themeAttrs(state.id, state.model, decor)
		end
	end
end

-- Lot D : les thèmes voulus à cet instant, d'après les attributs.
local function readWanted(): { string }
	local now = Workspace:GetServerTimeNow()
	local ok, running = pcall(AdminAbuse.ReadTheme, Workspace, now)
	local adminId = if ok and type(running) == "table" then running.Theme.Id else nil
	local boosts = if l880On() then AdminAbuse.ReadActive(Workspace, now) else nil
	local liveId = if LiveEvents then Workspace:GetAttribute(LiveEvents.IdAttribute) else nil
	local liveEnds = if LiveEvents then Workspace:GetAttribute(LiveEvents.EndsAtAttribute) else nil
	return EventThemeController.WantedAll(adminId, boosts, AdminAbuse.BoostThemes, liveId, liveEnds, now, AdminAbuse.LiveEventThemes or {})
end

-- L-1057 : lu à l'annonce d'un lancement (EventTop/StartSound), parfois avant le relevé de ce contrôleur dans la même image.
function EventThemeController.HasStartSound(born: number): boolean
	if moments == nil or not on() then
		return false
	end
	local ids: { string } = if fixesOn() then readWanted() elseif wanted ~= nil then { wanted } else {}
	for _, id in ids do
		local since = startedAt[id]
		if since == nil or math.abs(since - born) <= SAME_LAUNCH then
			local name = START_SOUNDS[id]
			if name ~= nil and fxModel(id) ~= nil and moments.Has(name) then
				return true
			elseif id == VOLCANO_THEME and moments.Has(VOLCANO_SOUND) and volcanoWakes() then
				return true
			end
		end
	end
	return false
end

local function refresh()
	local id: string? = nil
	if on() and fixesOn() then
		-- Lot D : plusieurs thèmes à la fois (le mode d'un seul thème sort en fondu s'il jouait).
		local list = readWanted()
		table.clear(wantedOrder)
		table.clear(wantedSet)
		for _, themeId in list do
			if AdminAbuse.ThemeById[themeId] ~= nil then
				table.insert(wantedOrder, themeId)
				wantedSet[themeId] = true
			end
		end
		for themeId in failed do
			if not wantedSet[themeId] then
				failed[themeId] = nil
			end
		end
		wanted = nil
		noteThemes()
		followDecor()
		if (#wantedOrder > 0 or #actives > 0 or active ~= nil) and loop == nil then
			loop = RunService.Heartbeat:Connect(function(dt: number)
				local okStep, err = pcall(step :: any, dt) -- :: any : ancien solveur (pcall à une valeur)
				if not okStep then
					warn(`[EventThemeController] {err}`)
				end
				local okMulti, errMulti = pcall(stepMulti :: any, dt)
				if not okMulti then
					warn(`[EventThemeController] {errMulti}`)
				end
			end)
		end
		return
	end
	table.clear(wantedOrder) -- coupé : un mode à plusieurs qui jouait sort en fondu (vide sans lui : rien ne change)
	table.clear(wantedSet)
	if on() then
		local now = Workspace:GetServerTimeNow()
		local ok, running = pcall(AdminAbuse.ReadTheme, Workspace, now)
		local adminId = if ok and type(running) == "table" then running.Theme.Id else nil
		if adminId == nil and l880On() then
			adminId = EventThemeController.BoostTheme(AdminAbuse.ReadActive(Workspace, now), AdminAbuse.BoostThemes)
		end
		local liveId = if LiveEvents then Workspace:GetAttribute(LiveEvents.IdAttribute) else nil
		local liveEnds = if LiveEvents then Workspace:GetAttribute(LiveEvents.EndsAtAttribute) else nil
		id = EventThemeController.Wanted(adminId, liveId, liveEnds, now, AdminAbuse.LiveEventThemes or {})
		if id ~= nil and AdminAbuse.ThemeById[id] == nil then
			id = nil
		end
	end
	wanted = id
	noteThemes()
	followDecor()
	if (id ~= nil or active ~= nil) and loop == nil then
		loop = RunService.Heartbeat:Connect(function(dt: number)
			local ok, err = pcall(step :: any, dt) -- :: any : ancien solveur (pcall à une valeur)
			if not ok then
				warn(`[EventThemeController] {err}`)
			end
			if #actives > 0 then -- Lot D : un mode à plusieurs coupé à chaud finit son fondu (jamais sans lui)
				pcall(stepMulti :: any, dt)
			end
		end)
	end
end

-- L-1050 : le premier thème voulu à cet instant (sa sortie en fondu n'y compte pas) ; nil : aucun.
function EventThemeController.Playing(): string?
	return wantedOrder[1] or wanted
end

function EventThemeController.GetState(): { Theme: string?, Weight: number, Cells: number, RainOn: boolean, Themes: { string } }
	local state = active or actives[1] -- Lot D : le premier thème du mode à plusieurs
	local cells = 0
	if state then
		for _ in state.cells do
			cells += 1
		end
	end
	local themes: { string } = {}
	for _, entry in actives do
		table.insert(themes, entry.id)
	end
	return { Theme = if state then state.id else nil, Weight = if state then state.weight else 0, Cells = cells, RainOn = state ~= nil and state.rainOn, Themes = themes }
end

function EventThemeController.Start()
	if AdminAbuse == nil or type(AdminAbuse.ReadTheme) ~= "function" then
		return
	end
	listenFrom = os.clock() + JOIN_GRACE
	local names: { [string]: boolean } = {
		[AdminAbuse.ThemeAttribute] = true,
		[AdminAbuse.ThemeEndsAtAttribute] = true,
	}
	if type(AdminAbuse.ListAttribute) == "string" then
		names[AdminAbuse.ListAttribute] = true -- L-880 : boost lancé ou arrêté
	end
	if LiveEvents then
		names[LiveEvents.IdAttribute] = true
		names[LiveEvents.EndsAtAttribute] = true
	end
	Workspace.AttributeChanged:Connect(function(name: string)
		if names[name] then
			refresh()
		end
	end)
	if EventDecor ~= nil then
		local function onScene(child: Instance)
			if child.Name == EventDecor.SceneName then
				refresh()
			end
		end
		ReplicatedStorage.ChildAdded:Connect(onScene)
		ReplicatedStorage.ChildRemoved:Connect(onScene)
	end
	-- Fin à l'heure sans changement d'attribut (serveur en retard d'un tour), interrupteur à chaud : relu chaque seconde.
	task.spawn(function()
		while true do
			task.wait(1)
			refresh()
		end
	end)
	refresh()
end

return EventThemeController

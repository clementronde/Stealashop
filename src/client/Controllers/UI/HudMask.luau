--!strict
-- HudMask (client, vague 59, a192 ; L-182 point 9, L-184 point 1) : masque le HUD pendant la poursuite et la
-- capture, puis le rend tel qu'il était. Module d'aide des contrôleurs (sous-dossier UI : le Loader ne le démarre pas).
--
-- Un masque (clé au choix de l'appelant) dit ce qui RESTE à l'écran ; tout le reste est masqué :
--   KeepScreens : écrans UI_* gardés entiers ;
--   Partial     : { [écran] = { noms } } écrans gardés, mais seulement ces éléments (cherchés parmi les
--                 descendants, Contract/Find), leurs ancêtres et leurs descendants ; le reste de l'écran est caché.
--   HideScreens : (vague 73, a256, L-230) masque inverse : seuls ces écrans sont masqués, tout le reste est gardé
--                 (KeepScreens et Partial de ce masque sont alors ignorés).
-- Plusieurs masques à la fois (poursuite, puis capture) : une chose reste à l'écran seulement si TOUS la gardent.
-- Jamais touchés : les écrans de Config/HeistFeel.NeverMask (messages du serveur, alertes, tutoriel, admin) et tout
-- ce qui n'est pas un ScreenGui « UI_* » du PlayerGui (billboards, écrans V0 du code).
-- Ce qui est touché, et rien d'autre : ScreenGui.Enabled d'un écran masqué, GuiObject.Visible d'un élément masqué.
-- Chaque valeur d'origine est gardée et remise quand plus aucun masque ne la masque. Un autre code qui rallume une
-- chose masquée pendant ce temps : elle est recachée tout de suite (et toutes les HeistFeel.MaskRefresh s), et
-- c'est sa valeur à lui (allumée) qui sera remise à la fin. Copie neuve d'un écran (ResetOnSpawn) : masquée à son
-- tour ; l'ancienne, partie, est oubliée.
--
-- API (client) :
--   HudMask.Push(key, spec)    spec = { KeepScreens = { string }?, Partial = { [string]: { string } }? }
--   HudMask.Pop(key)           retire ce masque (rien s'il n'y est pas) ; plus aucun masque : tout est rendu
--   HudMask.IsMasked(screen) -> boolean   (correctif f70) cet écran est masqué en ce moment : son code ne le rallume pas
--   HudMask.IsActive(key?) -> boolean
--   HudMask.Refresh()          revoit les écrans tout de suite (fait aussi à chaque Push et Pop)
--   HudMask.GetHidden() -> (écrans masqués, éléments masqués)   pour un banc
--   HudMask.SetAway(away, instant?)   (vague 64, a212 ; L-188 B, Config/UiMotion.HudAway) la barre du bas s'écarte
--                              (away = true) : chaque élément de HudAway.Targets descend sous le bord du bas par sa
--                              Position (OutTime, OutStyle), puis revient (BackTime, BackStyle) exactement à la
--                              Position de Clément. instant : d'un coup (animations réduites). Rappelé souvent
--                              (UiMotionController) : sans effet si rien ne change ; une copie neuve de l'écran
--                              (ResetOnSpawn) s'écarte à son tour. Seule la Position est touchée, le temps de l'écart.
--   HudMask.GetAway() -> (away, éléments écartés ou en mouvement)   pour un banc
--   HudMask.SetSpare(key, spare?)   (a465, L-340) spare = { [écran] = { noms } } : ces éléments restent à l'écran sous
--                              tout masque à liste (KeepScreens, Partial) qui les cacherait : un écran masqué devient
--                              partiel (seulement eux, leurs ancêtres et descendants), un écran partiel les garde en
--                              plus. nil retire. Sans masque, rien ne change ; les masques inverses (HideScreens) ne
--                              sont pas touchés. Exemple : UI_HUD.HeistTimer pendant la phase discrète d'un braquage
--                              (TensionController).
--   a492 (L-430) : spec.YieldTo = { clés } : ce masque est ignoré tant qu'un masque de ces clés est posé (le masque des
--                              fenêtres, PanelFocus, laisse la poursuite décider seule) ; il revient au Pop de ce masque,
--                              dans le même Refresh (aucune image entre les deux).
--   HudMask.IsShown(screen) -> boolean   (a492) allumé pour son code : Enabled, ou la valeur gardée s'il est masqué
--   HudMask.NoteClosed(screen)   (a492) son code l'a fermé pendant le masque (UI/Motion.Close) : rendu éteint
--   a508 (L-461) : spec.Also = { écrans } : écrans de HeistFeel.NeverMask que CE masque gère comme les autres (masqués
--                              sauf s'il les garde) ; les autres masques ne les touchent toujours pas (PanelFocus :
--                              UI_Tutorial, caché sous une fenêtre ouverte mais jamais par la poursuite).
--   HudMask.SetShown(screen, on)   (a508, L-461) son code veut l'écran allumé ou éteint : masqué, la valeur est
--                              seulement gardée (rendue à la fin du masque, aucune image allumée entre-temps) ;
--                              sinon Enabled est écrit (UI_Disguise de DisguiseController).
--   L-905 (correctif du tuto v5, Features.TutorialV5Fix) : spec.HideParts = { [écran] = { noms } } avec un masque inverse
--                              (HideScreens) : en plus, dans ces écrans (s'ils sont à l'écran), tous les éléments de ces
--                              noms sont cachés ; le reste est gardé (TutorialV4Controller : ADMIN et colonnes du HUD).
--   F-074 (chantier de fidélité 16/12, Features.HudMaskIntent / …Dev) : un écran masqué a déjà Enabled = false ; quand son
--                              code l'éteint pendant le masque, rien ne change et aucun signal ne part : le masque rendait
--                              à la fin la valeur d'avant (allumée). Le code propriétaire écrit donc son écran par :
--   HudMask.Write(screen, on)  allumé : comme SetShown (masqué : seule l'intention est gardée, rendue telle quelle à la
--                              fin) ; coupé : Enabled écrit, exactement comme avant.
--   HudMask.IntentOn() -> boolean   l'interrupteur, relu à chaque appel (les contrôleurs y coupent leurs anciens
--                              correctifs locaux : ZoneBannerController a237, EventBannerController EventBannerResync).
--   HudMask.FixesOn() -> boolean   (22/12, Features.ScreenFixes2212 / …Dev, relu à chaque appel) les contrôleurs qui ouvrent
--                              et ferment eux-mêmes leur écran lisent IsShown et écrivent par SetShown au lieu d'Enabled :
--                              fermé pendant un masque, l'écran ne revient pas à la fin (UI_HelpInvite, UI_Feedback,
--                              UI_StarterPack, UI_Poll, UI_TutorialFocus ; place dans la file : OfferGate.HideWhenClosed).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local HeistFeel = require(Shared:WaitForChild("Config"):WaitForChild("HeistFeel"))
local UiMotion = require(Shared:WaitForChild("Config"):WaitForChild("UiMotion"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))

export type Spec = {
	KeepScreens: { string }?,
	Partial: { [string]: { string } }?,
	HideScreens: { string }?,
	YieldTo: { string }?, -- a492 (L-430) : ce masque ne compte pas tant qu'un de ces masques est là (PanelFocus : "Chase")
	Also: { string }?, -- a508 (L-461) : écrans de NeverMask gérés par ce masque seul (PanelFocus : "UI_Tutorial")
	HideParts: { [string]: { string } }?, -- L-905 (tuto, voir l'en-tête) : avec HideScreens, ces éléments cachés en plus
}

type Saved = { value: boolean, connection: RBXScriptConnection? }

local SCREEN_PREFIX = "UI_"

local NEVER: { [string]: boolean } = {}
for _, name in HeistFeel.NeverMask do
	NEVER[name] = true
end

local HudMask = {}

local localPlayer = Players.LocalPlayer
local masks: { [string]: Spec } = {}
local spares: { [string]: { [string]: { string } } } = {} -- a465 : SetSpare
local order: { string } = {}
local screens: { [ScreenGui]: Saved } = {}
local objects: { [GuiObject]: Saved } = {}
local writing = false
local sinceRefresh = 0
local heartbeat: RBXScriptConnection? = nil

local function anyMask(): boolean
	return #order > 0
end

-- Écoute une propriété d'une chose masquée : rallumée par un autre code, elle est recachée et sa valeur gardée.
local function watch(instance: Instance, property: string, saved: Saved)
	local ok, signal = pcall(function()
		return instance:GetPropertyChangedSignal(property)
	end)
	if not ok or signal == nil then
		return
	end
	saved.connection = signal:Connect(function()
		if writing then
			return
		end
		local value = (instance :: any)[property]
		if value == true then
			saved.value = true
			writing = true
			;(instance :: any)[property] = false
			writing = false
		end
	end)
end

local function hideScreen(screen: ScreenGui)
	if screens[screen] == nil then
		local saved: Saved = { value = screen.Enabled, connection = nil }
		screens[screen] = saved
		watch(screen, "Enabled", saved)
	elseif screen.Enabled then
		-- a492 : déjà masqué et pourtant allumé : un autre code l'a rallumé et sa connexion n'a pas encore tourné (un
		-- Refresh lancé avant elle, signaux différés) : sa valeur à lui est gardée, comme le fait watch.
		(screens[screen] :: Saved).value = true
	end
	if screen.Enabled then
		writing = true
		screen.Enabled = false
		writing = false
	end
end

local function hideObject(object: GuiObject)
	if objects[object] == nil then
		local saved: Saved = { value = object.Visible, connection = nil }
		objects[object] = saved
		watch(object, "Visible", saved)
	elseif object.Visible then
		(objects[object] :: Saved).value = true -- a492 : comme pour un écran (voir hideScreen)
	end
	if object.Visible then
		writing = true
		object.Visible = false
		writing = false
	end
end

local function restoreScreen(screen: ScreenGui)
	local saved = screens[screen]
	if saved == nil then
		return
	end
	screens[screen] = nil
	if saved.connection then
		saved.connection:Disconnect()
	end
	if screen.Parent ~= nil then
		writing = true
		screen.Enabled = saved.value
		writing = false
	end
end

local function restoreObject(object: GuiObject)
	local saved = objects[object]
	if saved == nil then
		return
	end
	objects[object] = nil
	if saved.connection then
		saved.connection:Disconnect()
	end
	if object.Parent ~= nil then
		writing = true
		object.Visible = saved.value
		writing = false
	end
end

local function restoreAll()
	for screen in screens do
		restoreScreen(screen)
	end
	for object in objects do
		restoreObject(object)
	end
end

-- a465 : `extra` ajouté à `list` (sans doublon), dans une copie.
local function union(list: { string }, extra: { string }): { string }
	local merged = table.clone(list)
	for _, element in extra do
		if table.find(merged, element) == nil then
			table.insert(merged, element)
		end
	end
	return merged
end

-- a465 : les éléments de cet écran que SetSpare garde (réunion de toutes les clés), ou nil.
local function spareOf(name: string): { string }?
	local out: { string } = {}
	local found = false
	for _, spec in spares do
		local list = spec[name]
		if list then
			found = true
			out = union(out, list)
		end
	end
	if found then
		return out
	end
	return nil
end

-- a492 (L-430) : ce masque cède-t-il à un autre en ce moment ?
local function yields(spec: Spec): boolean
	local list = spec.YieldTo
	if list == nil then
		return false
	end
	for _, other in list do
		if masks[other] ~= nil then
			return true
		end
	end
	return false
end

-- a508 (L-461) : ce masque gère-t-il cet écran de NeverMask (spec.Also) ?
local function claims(spec: Spec, name: string): boolean
	local also = spec.Also
	return also ~= nil and table.find(also, name) ~= nil
end

-- a508 : un masque posé (et qui ne cède pas) gère cet écran de NeverMask.
local function claimed(name: string): boolean
	for _, key in order do
		local spec = masks[key]
		if not yields(spec) and claims(spec, name) then
			return true
		end
	end
	return false
end

-- Ce que les masques veulent pour cet écran : "Hide", "Keep" ou une liste de noms gardés (intersection).
-- a508 : un écran de NeverMask n'est jugé que par les masques qui le gèrent (spec.Also).
local function wanted(name: string): ("Hide" | "Keep" | "Partial", { string }?)
	local lists: { { string } } = {}
	local spare = spareOf(name) -- a465
	local never = NEVER[name] == true
	for _, key in order do
		local spec = masks[key]
		if yields(spec) then
			continue -- a492 : un masque de YieldTo est posé
		end
		if never and not claims(spec, name) then
			continue -- a508
		end
		local hideList = spec.HideScreens
		if hideList then
			if table.find(hideList, name) ~= nil then
				return "Hide", nil
			end
			continue
		end
		local keepList: { string } = spec.KeepScreens or {}
		local kept = table.find(keepList, name) ~= nil
		local partial = if spec.Partial then spec.Partial[name] else nil
		if partial then
			-- a465 : la liste du masque, plus les éléments gardés par SetSpare
			local merged: { string } = partial
			if spare then
				merged = union(partial, spare)
			end
			table.insert(lists, merged)
		elseif not kept then
			if spare == nil then
				return "Hide", nil
			end
			table.insert(lists, spare) -- a465 : écran masqué, sauf ces éléments
		end
	end
	if #lists == 0 then
		return "Keep", nil
	end
	local result: { string } = {}
	for _, candidate in lists[1] do
		local inAll = true
		for i = 2, #lists do
			if table.find(lists[i], candidate) == nil then
				inAll = false
			end
		end
		if inAll then
			table.insert(result, candidate)
		end
	end
	return "Partial", result
end

-- Les éléments à cacher dans `screen` : tout ce qui n'est ni gardé, ni ancêtre, ni descendant d'un élément gardé.
local function toHide(screen: ScreenGui, keepNames: { string }): { [GuiObject]: boolean }
	local kept: { [Instance]: boolean } = {}
	local ancestors: { [Instance]: boolean } = {}
	for _, name in keepNames do
		local found = Find.path(screen, name)
		if found then
			kept[found] = true
			local parent = found.Parent
			while parent and parent ~= screen do
				ancestors[parent] = true
				parent = parent.Parent
			end
		end
	end
	local out: { [GuiObject]: boolean } = {}
	local function walk(container: Instance)
		for _, child in container:GetChildren() do
			if kept[child] then
				continue
			end
			if ancestors[child] or not child:IsA("GuiObject") then
				walk(child)
			else
				out[child :: GuiObject] = true
			end
		end
	end
	walk(screen)
	return out
end

-- L-905 (spec.HideParts) : les éléments de ces noms dans cet écran, pour chaque masque posé (qui ne cède pas), ajoutés à `out`.
local function hideParts(screen: ScreenGui, out: { [GuiObject]: boolean })
	local names: { [string]: boolean }? = nil
	for _, key in order do
		local spec = masks[key]
		local list = if spec.HideParts then spec.HideParts[screen.Name] else nil
		if list and not yields(spec) then
			names = names or {}
			for _, name in list do
				(names :: { [string]: boolean })[name] = true
			end
		end
	end
	if names == nil then
		return
	end
	for _, object in screen:GetDescendants() do
		if object:IsA("GuiObject") and (names :: { [string]: boolean })[object.Name] then
			out[object :: GuiObject] = true
		end
	end
end

local function apply()
	if not anyMask() then
		restoreAll()
		return
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local hideSet: { [GuiObject]: boolean } = {}
	if playerGui then
		for _, child in playerGui:GetChildren() do
			if not child:IsA("ScreenGui") or string.sub(child.Name, 1, #SCREEN_PREFIX) ~= SCREEN_PREFIX then
				continue
			end
			local screen = child :: ScreenGui
			if NEVER[screen.Name] and not claimed(screen.Name) then
				restoreScreen(screen) -- a508 : plus géré (masque retiré, ou qui cède) : rendu ; rien s'il n'était pas masqué
				continue
			end
			local mode, names = wanted(screen.Name)
			if mode == "Hide" then
				hideScreen(screen)
			else
				restoreScreen(screen)
				if mode == "Partial" and names then
					for object in toHide(screen, names) do
						hideSet[object] = true
					end
				end
				hideParts(screen, hideSet) -- L-905
			end
		end
	end
	for object in objects do
		if not hideSet[object] or object.Parent == nil then
			restoreObject(object)
		end
	end
	for object in hideSet do
		hideObject(object)
	end
	for screen in screens do
		if screen.Parent == nil then
			restoreScreen(screen)
		end
	end
end

local function step(dt: number)
	if not anyMask() then
		return
	end
	sinceRefresh += dt
	if sinceRefresh >= HeistFeel.MaskRefresh then
		sinceRefresh = 0
		apply()
	end
end

function HudMask.Refresh()
	sinceRefresh = 0
	apply()
end

function HudMask.Push(key: string, spec: Spec)
	if masks[key] == nil then
		table.insert(order, key)
	end
	masks[key] = spec
	if heartbeat == nil then
		heartbeat = RunService.Heartbeat:Connect(step)
	end
	HudMask.Refresh()
end

function HudMask.Pop(key: string)
	if masks[key] == nil then
		return
	end
	masks[key] = nil
	local index = table.find(order, key)
	if index then
		table.remove(order, index)
	end
	HudMask.Refresh()
end

-- a465 (L-340) : voir l'en-tête. Revoit les écrans tout de suite s'il y a un masque.
function HudMask.SetSpare(key: string, spare: { [string]: { string } }?)
	if spare == nil and spares[key] == nil then
		return
	end
	if spare then
		spares[key] = spare
	else
		spares[key] = nil
	end
	if anyMask() then
		HudMask.Refresh()
	end
end

function HudMask.IsActive(key: string?): boolean
	if key then
		return masks[key] ~= nil
	end
	return anyMask()
end

-- Correctif f70 (B2) : HotbarController le lit pour ne plus rallumer UI_Hotbar sous une grande fenêtre (il se battait
-- avec le masque toutes les 0,25 s : clignotement possible).
function HudMask.IsMasked(screen: ScreenGui): boolean
	return screens[screen] ~= nil
end

-- a492 (L-430) : UiMotionController le lit pour qu'une fenêtre cachée par la poursuite compte encore comme ouverte (son
-- masque reste posé, il cède seulement : à la fin de la poursuite, rien ne réapparaît entre deux images).
-- a492 (L-430) : UI/Motion.Close d'un écran masqué (son Enabled est déjà faux, la fermeture ne se voit pas) : il sera
-- rendu éteint. Rien s'il n'est pas masqué.
function HudMask.NoteClosed(screen: ScreenGui)
	local saved = screens[screen]
	if saved then
		saved.value = false
	end
end

-- a508 (L-461) : voir l'en-tête.
function HudMask.SetShown(screen: ScreenGui, on: boolean)
	local saved = screens[screen]
	if saved then
		saved.value = on
		return
	end
	if screen.Enabled ~= on then
		screen.Enabled = on
	end
end

function HudMask.IsShown(screen: ScreenGui): boolean
	local saved = screens[screen]
	if saved then
		return saved.value
	end
	return screen.Enabled
end

-- F-074 : voir l'en-tête. Config/Features et Config/ProductIds lus au premier appel, protégés (faux arbre d'un banc sans
-- eux : coupé, comme avant) ; la valeur est relue à chaque appel (LiveFeatures : sans republier).
local intentConfig: { features: any, ids: any }? = nil

local function switchOn(name: string): boolean
	if intentConfig == nil then
		local loaded = { features = nil :: any, ids = nil :: any }
		local config = Shared:FindFirstChild("Config")
		local features = if config then config:FindFirstChild("Features") else nil
		local ids = if config then config:FindFirstChild("ProductIds") else nil
		if features and features:IsA("ModuleScript") and ids and ids:IsA("ModuleScript") then
			local okF, f = pcall(require, features :: any)
			local okI, i = pcall(require, ids :: any)
			loaded.features = if okF and type(f) == "table" then f else nil
			loaded.ids = if okI and type(i) == "table" then i else nil
		end
		intentConfig = loaded
	end
	local config = intentConfig :: { features: any, ids: any }
	local features, ids = config.features, config.ids
	return features ~= nil and (features[name] == true or (features[name .. "Dev"] == true and ids ~= nil and ids.IsDev == true))
end

function HudMask.IntentOn(): boolean
	return switchOn("HudMaskIntent")
end

function HudMask.FixesOn(): boolean
	return switchOn("ScreenFixes2212")
end

function HudMask.Write(screen: ScreenGui, on: boolean)
	if HudMask.IntentOn() then
		HudMask.SetShown(screen, on)
	else
		screen.Enabled = on
	end
end

------------------------------------------------------------------------------
-- La barre du bas qui s'écarte (vague 64)
------------------------------------------------------------------------------

local AWAY = UiMotion.HudAway

-- Un élément écarté : sa Position de Clément, la distance (px vers le bas, ou part de l'écran si inconnue) et le
-- mouvement en cours (de `from` à `to`, 0 = à sa place, 1 = sorti).
type Away = {
	base: UDim2,
	pixels: number,
	scale: number,
	alpha: number,
	from: number,
	to: number,
	elapsed: number,
	duration: number,
	style: Enum.EasingStyle,
	direction: Enum.EasingDirection,
}

local awayWanted = false
local aways: { [GuiObject]: Away } = {}
local awayStep: RBXScriptConnection? = nil

local function placeAway(object: GuiObject, item: Away)
	local base = item.base
	if item.alpha == 0 then
		object.Position = base -- à sa place : la Position de Clément exactement (au retour, le Back Out passe un peu
		-- au-dessus avant de s'y poser)
	elseif item.pixels > 0 then
		object.Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset + item.pixels * item.alpha)
	else
		object.Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale + item.scale * item.alpha, base.Y.Offset)
	end
end

local function moveAway(item: Away, to: number, instant: boolean)
	item.from = item.alpha
	item.to = to
	item.elapsed = 0
	local out = to > item.alpha
	item.duration = if instant then 0 else (if out then AWAY.OutTime else AWAY.BackTime)
	item.style = if out then AWAY.OutStyle else AWAY.BackStyle
	item.direction = if out then AWAY.OutDirection else AWAY.BackDirection
end

-- Les éléments de HudAway.Targets dans le PlayerGui (écrans UI_* allumés ou non).
local function awayTargets(): { GuiObject }
	local list: { GuiObject } = {}
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return list
	end
	for _, target in AWAY.Targets do
		local screen = playerGui:FindFirstChild(target.Screen)
		if screen and screen:IsA("ScreenGui") then
			local found = Find.path(screen, target.Path)
			if found and found:IsA("GuiObject") then
				table.insert(list, found :: GuiObject)
			end
		end
	end
	return list
end

-- px entre le haut de l'élément (à sa place) et le bord du bas de son écran ; 0 si inconnu.
local function distanceToBottom(object: GuiObject): number
	local screen = object:FindFirstAncestorWhichIsA("LayerCollector")
	local height = if screen and screen:IsA("ScreenGui") then (screen :: ScreenGui).AbsoluteSize.Y else 0
	local distance = height - object.AbsolutePosition.Y
	return if height > 0 and distance > 0 then distance else 0
end

local function stepAway(dt: number)
	for object, item in table.clone(aways) do
		if object.Parent == nil then
			aways[object] = nil -- écran parti (ResetOnSpawn) : oublié
			continue
		end
		if item.alpha == item.to then
			continue
		end
		item.elapsed += dt
		local u = if item.duration <= 0 then 1 else math.min(item.elapsed / item.duration, 1)
		if u >= 1 then
			item.alpha = item.to
		else
			item.alpha = item.from + (item.to - item.from) * TweenService:GetValue(u, item.style, item.direction)
		end
		placeAway(object, item)
		if item.alpha == 0 and item.to == 0 then
			aways[object] = nil -- revenu : Position de Clément exactement, rien n'est gardé
		end
	end
	local moving = false
	for _, item in aways do
		if item.alpha ~= item.to then
			moving = true
			break
		end
	end
	if not moving and awayStep ~= nil then
		local connection = awayStep
		awayStep = nil
		connection:Disconnect()
	end
end

function HudMask.SetAway(away: boolean, instant: boolean?)
	local now = instant == true
	awayWanted = away
	if away then
		for _, object in awayTargets() do
			local item = aways[object]
			if item == nil then
				local created: Away = {
					base = object.Position,
					pixels = distanceToBottom(object),
					scale = AWAY.Distance,
					alpha = 0,
					from = 0,
					to = 0,
					elapsed = 0,
					duration = 0,
					style = AWAY.OutStyle,
					direction = AWAY.OutDirection,
				}
				aways[object] = created
				moveAway(created, 1, now)
			elseif item.to ~= 1 then
				moveAway(item, 1, now)
			end
		end
	else
		for _, item in aways do
			if item.to ~= 0 then
				moveAway(item, 0, now)
			end
		end
	end
	if now then
		stepAway(0)
	elseif awayStep == nil then
		for _, item in aways do
			if item.alpha ~= item.to then
				awayStep = RunService.Heartbeat:Connect(stepAway)
				break
			end
		end
	end
end

function HudMask.GetAway(): (boolean, { GuiObject })
	local list: { GuiObject } = {}
	for object in aways do
		table.insert(list, object)
	end
	return awayWanted, list
end

function HudMask.GetHidden(): ({ ScreenGui }, { GuiObject })
	local s: { ScreenGui } = {}
	for screen in screens do
		table.insert(s, screen)
	end
	local o: { GuiObject } = {}
	for object in objects do
		table.insert(o, object)
	end
	return s, o
end

return HudMask

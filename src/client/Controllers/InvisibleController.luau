--!strict
-- InvisibleController (client ; L-832, décision de Cantin du 13/12 ; Features.InvisibleBoost / InvisibleBoostDev, lus au
-- chargement de Config/Boosts : entrée Invisible, Live). Rendu du boost Robux « Invisible ». Le serveur décide tout
-- (InvisibleService) : il pose sur l'acheteur l'attribut EndsAtAttribute (InvisibleEndsAt, heure serveur de fin). Ce
-- contrôleur n'envoie rien. Coupé (Live faux) : rien n'est branché.
--
-- Règle (Hidden) : un joueur est caché tant que sa fin n'est pas passée ET qu'il ne tient pas d'objet : ni objet en main
-- (attribut HeldItem du Player, HeldItemService), ni objet porté (attribut Carrying, CarryService). Le lâcher le recache.
--   1. Chez ce client, chaque AUTRE joueur caché : pièces (accessoires, outils compris) LocalTransparencyModifier = 1 et
--      sans ombre (CastShadow), décalques LocalTransparencyModifier = 1, nom de Roblox caché (DisplayDistanceType = None),
--      billboards (BB_PlayerTag : nom et titre, titre de renaissance ; et ceux du PlayerGui posés sur lui, Adornee dans son
--      personnage) et SurfaceGuis éteints, particules, rayons et traînées transparents, lumières à 0, feu, fumée et
--      étincelles éteints, sons du personnage muets (Volume 0). Les contours (Highlight) ne sont PAS touchés : le
--      contour rouge d'attaquant (ShopMarkHighlight, ShopMarkController) le montre quand il frappe une boutique ; avec un
--      contour de jeu sur lui (OUTLINES), ses pièces passent à OUTLINED au lieu de 1 (V0 : un Highlight ne se dessine pas
--      sur une pièce entièrement transparente ; à vérifier en Play). Chaque valeur d'avant est notée et remise à la fin
--      (fin, objet pris, départ, nouveau personnage), si personne ne l'a changée entre-temps ; un autre code qui la change
--      pendant (fin d'une ouverture de colis, HideOthersController) : sa valeur devient celle à remettre, et c'est recaché.
--      Ce qui apparaît pendant (outil sorti, accessoire, streaming) est caché aussi. Pendant la cinématique d'ouverture du
--      joueur local (HideOthersController, qui cache aussi les autres), un joueur redevenu visible n'est rendu qu'à sa fin.
--      Limites (pas cachées ici) : bulle de chat de Roblox, effets de coups et chiffres de dégâts posés hors du personnage.
--      Les vigiles ne le voient pas non plus (serveur : Guard/Invisible), avec la même règle.
--   2. Le joueur local caché : son personnage à SELF de transparence (au moins : la caméra à la 1re personne garde le sien),
--      après la caméra à chaque image.
--   3. Textes (Clément, L-832) : « You're invisible! » et le compte à rebours (m:ss) tant que la fin n'est pas passée, puis
--      « You're visible again! » END_HOLD s. Écran de Clément s'il existe (PlayerGui/UI_Invisible, TextLabel Label, proposé),
--      sinon un texte de repli fait par le code (ScreenGui InvisibleV0, au centre, sous le haut de l'écran).
--
-- API (client ; banc, barre de commande) :
--   InvisibleController.Hidden(player, now?) -> boolean     la règle ci-dessus (now : heure serveur)
--   InvisibleController.Step()                              un passage (textes, autres joueurs, soi)
--   InvisibleController.GetState() -> { Enabled, Cloaked, Self, Text }

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = ReplicatedStorage:WaitForChild("Shared"):FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()
local Boosts = require(Config:WaitForChild("Boosts")) :: any
local HeldItem = require(Config:WaitForChild("HeldItem")) :: any

local CFG: any = (function(): any
	for _, boost in Boosts.List do
		if boost.Key == "Invisible" then
			return boost
		end
	end
	return nil
end)()

local ENDS_ATTRIBUTE: string = if CFG and type(CFG.EndsAtAttribute) == "string" then CFG.EndsAtAttribute else "InvisibleEndsAt"
local HELD_ATTRIBUTE: string = if type(HeldItem.PlayerAttribute) == "string" then HeldItem.PlayerAttribute else "HeldItem"
local CARRYING_ATTRIBUTE = "Carrying" -- CarryService : portage en cours (colis, objet volé)
local START_TEXT: string = if CFG and type(CFG.StartText) == "string" then CFG.StartText else "You're invisible!"
local END_TEXT: string = if CFG and type(CFG.EndText) == "string" then CFG.EndText else "You're visible again!"
-- Contours de jeu posés sur un personnage (mêmes noms dans ShopMarkController, TheftAlertController, CameraAlertController).
local OUTLINES = { "ShopMarkHighlight", "TheftAlertHighlight", "CameraHighlight" }

-- V0 proposés, absents du doc :
local HIDDEN = 1 -- transparence d'un autre joueur caché
local OUTLINED = 0.99 -- la même avec un contour de jeu sur lui (le Highlight reste dessiné)
local SELF = 0.5 -- transparence de son propre personnage quand on est caché
local REFRESH_INTERVAL = 0.25 -- s
local END_HOLD = 3 -- s de « You're visible again! »
local SCREEN_NAME = "UI_Invisible" -- proposé à Clément : ScreenGui, TextLabel Label
local LABEL_NAME = "Label"
local FALLBACK_SCREEN = "InvisibleV0"
local SELF_STEP = "InvisibleSelf"

local HIDDEN_SEQUENCE = NumberSequence.new(1)
local SWITCH_CLASSES = { "LayerCollector", "Fire", "Smoke", "Sparkles" } -- Enabled = false
local SEQUENCE_CLASSES = { "ParticleEmitter", "Beam", "Trail" } -- Transparency = 1

type Rule = { prop: string, value: any }
type Entry = { inst: Instance, prop: string, original: any, written: any }
type Cloak = { character: Model, entries: { Entry }, byKey: { [Instance]: { [string]: Entry } }, level: number, added: RBXScriptConnection? }

local InvisibleController = {}

local localPlayer = Players.LocalPlayer
local enabled = false
local cloaks: { [Player]: Cloak } = {}
local selfHidden = false
local selfBound = false
local shownText: string? = nil
local endShownUntil = 0 -- heure serveur de fin de « You're visible again! »
local lastEndsAt: number? = nil -- fin d'invisibilité du joueur local vue au passage d'avant
local sinceRefresh = 0

local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

function InvisibleController.Hidden(player: Player, now: number?): boolean
	local endsAt = player:GetAttribute(ENDS_ATTRIBUTE)
	if type(endsAt) ~= "number" or endsAt <= (now or serverNow()) then
		return false
	end
	return player:GetAttribute(HELD_ATTRIBUTE) == nil and player:GetAttribute(CARRYING_ATTRIBUTE) == nil
end

------------------------------------------------------------------------------
-- 1. Autres joueurs
------------------------------------------------------------------------------

local function setProp(inst: Instance, prop: string, value: any)
	pcall(function()
		(inst :: any)[prop] = value
	end)
end

local function getProp(inst: Instance, prop: string): any
	local ok, value = pcall(function(): any
		return (inst :: any)[prop]
	end)
	return if ok then value else nil
end

local function isAny(inst: Instance, classes: { string }): boolean
	for _, class in classes do
		if inst:IsA(class) then
			return true
		end
	end
	return false
end

-- Propriétés à cacher de `inst` et leur valeur cachée, pour ce niveau de transparence.
local function rulesOf(inst: Instance, level: number): { Rule }?
	if inst:IsA("BasePart") then
		local rules: { Rule } = { { prop = "LocalTransparencyModifier", value = level :: any }, { prop = "CastShadow", value = false :: any } }
		return rules
	elseif inst:IsA("Decal") then -- Texture compris
		return { { prop = "LocalTransparencyModifier", value = HIDDEN } }
	elseif inst:IsA("Humanoid") then
		return { { prop = "DisplayDistanceType", value = Enum.HumanoidDisplayDistanceType.None } }
	elseif inst:IsA("Light") then
		return { { prop = "Brightness", value = 0 } }
	elseif isAny(inst, SEQUENCE_CLASSES) then
		return { { prop = "Transparency", value = HIDDEN_SEQUENCE } }
	elseif isAny(inst, SWITCH_CLASSES) then
		return { { prop = "Enabled", value = false } }
	elseif inst:IsA("Sound") then
		return { { prop = "Volume", value = 0 } } -- sons de Roblox du personnage (saut, chute…), outils
	end
	return nil -- Highlight compris : les contours restent
end

-- Cache `inst` (ou le recache si un autre code l'a montré : sa valeur devient celle à remettre).
local function hideOne(cloak: Cloak, inst: Instance)
	local rules = rulesOf(inst, cloak.level)
	if rules == nil then
		return
	end
	local props: { [string]: Entry } = cloak.byKey[inst] or {}
	cloak.byKey[inst] = props
	for _, rule in rules do
		local prop: string, hidden: any = rule.prop, rule.value
		local current = getProp(inst, prop)
		local entry: Entry? = props[prop]
		if entry == nil then
			local made: Entry = { inst = inst, prop = prop, original = current, written = hidden }
			props[prop] = made
			table.insert(cloak.entries, made)
		else
			if current ~= entry.written then
				entry.original = current
			end
			entry.written = hidden
		end
		if current ~= hidden then
			setProp(inst, prop, hidden)
		end
	end
end

local function outlined(character: Model): boolean
	for _, name in OUTLINES do
		local found = character:FindFirstChild(name)
		if found and found:IsA("Highlight") and found.Enabled then
			return true
		end
	end
	return false
end

-- Billboards du PlayerGui posés sur ce personnage (Adornee dedans : marques de poursuite, bulles…), cachés avec lui.
local function hideAdorned(cloak: Cloak)
	local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return
	end
	for _, gui in playerGui:GetChildren() do
		if gui:IsA("BillboardGui") then
			local adornee = gui.Adornee
			if adornee and (adornee == cloak.character or adornee:IsDescendantOf(cloak.character)) then
				hideOne(cloak, gui)
			end
		end
	end
end

-- HideOthersController (cinématique d'ouverture du joueur local) cache aussi les autres joueurs : tant qu'elle dure, un
-- joueur caché ici n'est pas rendu (il le sera à sa fin), pour ne rien défaire de ce qu'elle a caché.
local hideOthers: any = false
local function cinematicHides(): boolean
	if hideOthers == false then
		hideOthers = nil
		local module = script.Parent:FindFirstChild("HideOthersController")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module)
			if ok and type(result) == "table" and type(result.GetState) == "function" then
				hideOthers = result
			end
		end
	end
	if hideOthers == nil then
		return false
	end
	local ok, state = pcall(hideOthers.GetState)
	return ok and type(state) == "table" and state.Active == true
end

local function cloakOf(character: Model): Cloak
	local record: Cloak = { character = character, entries = {}, byKey = {}, level = if outlined(character) then OUTLINED else HIDDEN, added = nil }
	for _, descendant in character:GetDescendants() do
		hideOne(record, descendant)
	end
	hideAdorned(record)
	record.added = character.DescendantAdded:Connect(function(descendant: Instance)
		hideOne(record, descendant)
	end)
	return record
end

-- Remet chaque valeur notée, seulement là où elle est encore celle écrite ici.
local function uncloak(cloak: Cloak)
	local added = cloak.added
	if added then
		added:Disconnect()
	end
	for _, entry in cloak.entries do
		if entry.inst.Parent ~= nil and getProp(entry.inst, entry.prop) == entry.written then
			setProp(entry.inst, entry.prop, entry.original)
		end
	end
end

-- Recache ce qu'un autre code a montré, au niveau de contour du moment.
local function reassert(cloak: Cloak)
	cloak.level = if outlined(cloak.character) then OUTLINED else HIDDEN
	for inst in cloak.byKey do
		if inst.Parent ~= nil then
			hideOne(cloak, inst)
		end
	end
	hideAdorned(cloak) -- billboards posés depuis
end

local function refreshOthers(now: number): number
	local wanted: { [Player]: Model } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if player ~= localPlayer and character and InvisibleController.Hidden(player, now) then
			wanted[player] = character
		end
	end
	local cinematic: boolean? = nil
	for player, record in cloaks do
		if wanted[player] ~= record.character then
			if record.character.Parent ~= nil and player.Parent == Players then
				if cinematic == nil then
					cinematic = cinematicHides()
				end
				if cinematic then
					continue -- rendu à la fin de la cinématique d'ouverture (HideOthersController)
				end
			end
			uncloak(record)
			cloaks[player] = nil
		end
	end
	local count = 0
	for player, character in wanted do
		local record = cloaks[player]
		if record == nil then
			cloaks[player] = cloakOf(character)
		else
			reassert(record)
		end
		count += 1
	end
	return count
end

------------------------------------------------------------------------------
-- 2. Soi-même
------------------------------------------------------------------------------

local function selfPieces(): { Instance }
	local character = localPlayer and localPlayer.Character
	local list: { Instance } = {}
	if character then
		for _, descendant in character:GetDescendants() do
			if descendant:IsA("BasePart") or descendant:IsA("Decal") then
				table.insert(list, descendant)
			end
		end
	end
	return list
end

local selfList: { Instance } = {} -- pièces et décalques de son personnage, relus à chaque passage (pas à chaque image)

local function applySelf()
	if not selfHidden then
		return
	end
	for _, inst in selfList do
		local current = getProp(inst, "LocalTransparencyModifier")
		if type(current) == "number" and current < SELF then
			setProp(inst, "LocalTransparencyModifier", SELF)
		end
	end
end

local function refreshSelf(now: number)
	local hidden = localPlayer ~= nil and InvisibleController.Hidden(localPlayer, now)
	selfList = if hidden or selfHidden then selfPieces() else {}
	if hidden == selfHidden then
		applySelf()
		return
	end
	selfHidden = hidden
	if hidden then
		applySelf()
		if not selfBound then
			selfBound = pcall(function()
				RunService:BindToRenderStep(SELF_STEP, Enum.RenderPriority.Camera.Value + 1, applySelf)
			end)
		end
	else
		if selfBound then
			pcall(function()
				RunService:UnbindFromRenderStep(SELF_STEP)
			end)
			selfBound = false
		end
		for _, inst in selfList do
			if getProp(inst, "LocalTransparencyModifier") == SELF then
				setProp(inst, "LocalTransparencyModifier", 0)
			end
		end
	end
end

------------------------------------------------------------------------------
-- 3. Textes
------------------------------------------------------------------------------

local function clockText(seconds: number): string
	local whole = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", whole // 60, whole % 60)
end

local fallbackLabel: TextLabel? = nil

-- Le texte de l'écran de Clément (PlayerGui/UI_Invisible.Label), sinon celui du repli ; nil : rien à montrer.
local function writeText(text: string?)
	if text == shownText then
		return
	end
	shownText = text
	local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return
	end
	local screen = playerGui:FindFirstChild(SCREEN_NAME)
	local label = if screen then screen:FindFirstChild(LABEL_NAME, true) else nil
	if screen and screen:IsA("ScreenGui") and label and label:IsA("TextLabel") then
		label.Text = text or ""
		screen.Enabled = text ~= nil
		return
	end
	if text == nil then
		if fallbackLabel then
			local gui = fallbackLabel.Parent
			fallbackLabel = nil
			if gui then
				gui:Destroy()
			end
		end
		return
	end
	if fallbackLabel == nil or fallbackLabel.Parent == nil or (fallbackLabel.Parent :: Instance).Parent ~= playerGui then
		-- Repli V0 (Clément livrera UI_Invisible) : texte au centre, un peu au-dessus du personnage, rien en haut de l'écran.
		FallbackSignal.Report(
			"Invisible",
			if screen then `écran incomplet : {LABEL_NAME} (TextLabel) manquant (ou pas un ScreenGui)` else "écran absent",
			`PlayerGui.{SCREEN_NAME}`
		)
		local gui = Instance.new("ScreenGui")
		gui.Name = FALLBACK_SCREEN
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		local made = Instance.new("TextLabel")
		made.Name = LABEL_NAME
		made.AnchorPoint = Vector2.new(0.5, 0.5)
		made.Position = UDim2.fromScale(0.5, 0.35)
		made.Size = UDim2.fromScale(0.6, 0.07)
		made.BackgroundTransparency = 1
		made.TextScaled = true
		made.Font = Enum.Font.GothamBlack
		made.TextColor3 = Color3.new(1, 1, 1)
		made.TextStrokeTransparency = 0.3
		local ratio = Instance.new("UIAspectRatioConstraint")
		ratio.AspectRatio = 10
		ratio.Parent = made
		made.Parent = gui
		gui.Parent = playerGui
		fallbackLabel = made
	end
	(fallbackLabel :: TextLabel).Text = text
end

local function refreshText(now: number)
	local endsAt = if localPlayer then localPlayer:GetAttribute(ENDS_ATTRIBUTE) else nil
	local active = type(endsAt) == "number" and endsAt > now
	if active then
		lastEndsAt = endsAt :: number
		endShownUntil = 0
		writeText(`{START_TEXT} {clockText((endsAt :: number) - now)}`)
		return
	end
	if lastEndsAt ~= nil then
		lastEndsAt = nil
		endShownUntil = now + END_HOLD
	end
	writeText(if now < endShownUntil then END_TEXT else nil)
end

------------------------------------------------------------------------------
-- API, démarrage
------------------------------------------------------------------------------

function InvisibleController.Step()
	if not enabled then
		return
	end
	local now = serverNow()
	refreshText(now)
	refreshOthers(now)
	refreshSelf(now)
end

function InvisibleController.GetState(): { Enabled: boolean, Cloaked: number, Self: boolean, Text: string? }
	local count = 0
	for _ in cloaks do
		count += 1
	end
	return { Enabled = enabled, Cloaked = count, Self = selfHidden, Text = shownText }
end

function InvisibleController.Start()
	-- Cantin 21/12 : ou l'équipement « Invisible » (Config/Gear ; module absent d'un banc, ou coupé : comme avant).
	local okGear, gearOn = pcall(function(): any
		return ((require :: any)(Config:FindFirstChild("Gear"))).On()
	end)
	if CFG == nil or (CFG.Live ~= true and not (okGear and gearOn == true)) or localPlayer == nil then
		return -- coupé : rien n'est branché
	end
	enabled = true
	RunService.Heartbeat:Connect(function(dt: number)
		sinceRefresh += dt
		if sinceRefresh >= REFRESH_INTERVAL then
			sinceRefresh = 0
			InvisibleController.Step()
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		local record = cloaks[player]
		if record then
			uncloak(record)
			cloaks[player] = nil
		end
	end)
end

return InvisibleController

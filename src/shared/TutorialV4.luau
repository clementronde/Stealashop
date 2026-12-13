--!strict
-- TutorialV4 (Cantin 14/12, Features.TutorialV4 / TutorialV4Dev ; document docs/claude/notes/2026-12-14_tuto-retour-autre-ia.md,
-- sections 06 à 12) : la consigne unique du tuto, calculée depuis l'état réel. Fonctions pures, sans service Roblox : le
-- client (TutorialV4Controller) remplit un contexte (étape, indice et cible envoyés par TutorialService, ce qu'il voit
-- lui-même : distance, outil en main, invite native montrée, barre du bas, inventaire, plaque…) et en tire UNE consigne :
-- texte, ligne secondaire, geste de l'entrée utilisée, élément d'écran à encadrer, coins sur la cible du monde, jauge.
-- Priorité (section 12) : la sécurité et la validité de l'action, puis la cible, puis le rappel. Textes : Config/Tutorial.V4.
--
-- API :
--   TutorialV4.On(features, isDev, name?) -> boolean     interrupteur (name : TutorialV4 par défaut), X ou XDev dans le jeu DEV
--   TutorialV4.Fill(template, vars) -> string             remplace {clé} par vars[clé]
--   TutorialV4.Clock(seconds) -> string                   « 1:05 », « 45s »
--   TutorialV4.Gesture(kind, input, key?, action?) -> string?
--   TutorialV4.Resolve(ctx) -> Guide

local Tutorial = require(script.Parent.Config.Tutorial)

local V4 = Tutorial.V4
local TEXTS = V4.Texts
local SUBS = V4.Subs

export type Input = "Keyboard" | "Touch" | "Gamepad"

export type Context = {
	step: number,
	hint: string?,
	input: Input,
	-- Étapes 1 et 2 : la vitrine visée (cible du serveur).
	targetDistance: number?, -- studs entre le joueur et la vitre visée (point le plus proche)
	reach: number?, -- portée d'un coup (Balance.Hit.Range)
	storeName: string?, -- enseigne du magasin visé (« MINI MART »)
	holdingTool: boolean?,
	toolKey: string?, -- touche de la case de l'outil de casse (« 1 »)
	hitAccepted: boolean?, -- un coup accepté par le serveur sur cette vitrine (attribut TutorialHitAt)
	sinceHit: number?, -- s depuis le dernier coup accepté
	-- Étape 3
	entryLeft: number?, -- s avant la fermeture de l'entrée (HeistEndsAt du magasin)
	promptShown: string?, -- invite native montrée : "OpenBox", "TakeShelf", "TakeFloor", "Display", "Shop"
	promptKey: string?, -- sa touche réelle (clavier ou manette selon l'entrée)
	promptAction: string?, -- son texte (« Open », « Steal », « Take », « Display », « Shop »)
	holdReleased: boolean?, -- maintien du colis relâché trop tôt, il y a moins de V4.ReleasedTime s
	itemRarity: string?, -- objet sorti : rareté affichée (« UNCOMMON ») et nom court
	itemName: string?,
	-- Étape 4
	carrying: boolean?, -- un objet sur la tête (attribut Carrying)
	secured: boolean?, -- rangé à la ligne SAFE il y a moins de V4.SecuredTime s
	insideShop: boolean?, -- dans sa boutique (volume Bounds de sa parcelle)
	inventoryOpen: boolean?,
	placing: boolean?, -- mode pose de l'inventaire
	aimValid: boolean?, -- mode pose : la pose visée est-elle acceptée ?
	slotKey: string?, -- touche de la case de la barre du bas qui tient l'objet du tuto (nil : pas dans la barre)
	-- Étape 5
	heldIncome: number?, -- $/s de l'objet en main (attribut HeldIncome du Tool)
	padReady: number?, -- $ prêts sur la plaque visée
	-- Étapes 5 à 7
	have: number?, -- progression envoyée par le serveur (secondes de tapis, argent, secondes d'antivol)
	need: number?,
	onTreadmill: boolean?,
	speed: number?, -- Speed affichée (attribut ShownSpeed)
	cash: number?, -- argent du joueur (attribut Cash)
	toolPrice: number?, -- prix de l'arme de l'étape 7
	toolName: string?, -- « PLUNGER »
	shopOpen: boolean?, -- boutique d'armes ouverte
	-- Nuit (consignes seulement : la règle est à NightCycleService)
	nightLeft: number?, -- s avant l'aube (NightPhaseEndsAt), phase Night
	-- Aide graduée : s sans progrès sur la même consigne
	idle: number?,
}

export type Guide = {
	Key: string, -- clé de V4.Texts (bancs, mesures)
	Text: string,
	Sub: string?,
	Gesture: string?,
	Demo: ("Hand" | "Cursor" | "HoldRing" | "Steps")?, -- démonstration animée (UI_TutorialGesture)
	Gui: ("Tool" | "Item" | "Bag" | "Buy")?, -- élément d'écran à encadrer (UI_TutorialFocus)
	Corners: boolean, -- coins dorés sur la cible du monde (BB_TutorialTarget)
	Progress: number?, -- 0 à 1 (tapis, antivol, argent)
	Lock: number?, -- secondes d'antivol restantes (BB_TutorialLock sur l'objet au sol)
	Goal: boolean, -- jauge « $X / $prix » et « NEXT • outil »
	GoalProgress: number?, -- 0 à 1 : argent en poche / prix de l'arme
	Pulse: boolean, -- la cible pulse (plaque : argent en poche + prêt sur la plaque ≥ prix)
	Gestures: boolean, -- faux : aucun geste ni démonstration (ouverture engagée, attente imposée)
}

local TutorialV4 = {}

function TutorialV4.On(features: any, isDev: boolean, name: string?): boolean
	local key = name or "TutorialV4"
	return type(features) == "table" and (features[key] == true or (features[key .. "Dev"] == true and isDev == true))
end

function TutorialV4.Fill(template: string, vars: { [string]: any }): string
	return (string.gsub(template, "{(%w+)}", function(key: string): string
		local value = vars[key]
		if value == nil then
			return "{" .. key .. "}" -- clé inconnue : laissée telle quelle
		end
		return tostring(value)
	end))
end

function TutorialV4.Clock(seconds: number): string
	local whole = math.max(0, math.ceil(seconds))
	if whole < 60 then
		return `{whole}s`
	end
	return string.format("%d:%02d", whole // 60, whole % 60)
end

-- Geste écrit pour `kind` (V4.Gestures) et l'entrée ; nil si ce geste n'existe pas sur cette entrée, ou si sa touche
-- réelle manque (jamais un bouton supposé).
function TutorialV4.Gesture(kind: string, input: Input, key: string?, action: string?): string?
	local row = V4.Gestures[kind]
	local template = if row then row[input] else nil
	if template == nil then
		return nil
	end
	if string.find(template, "{key}", 1, true) and (key == nil or key == "") then
		return nil
	end
	if string.find(template, "{action}", 1, true) and (action == nil or action == "") then
		return nil
	end
	return TutorialV4.Fill(template, { key = key or "", action = string.upper(action or "") })
end

-- Entrée utilisée, d'après le nom de UserInputService.PreferredInput (Enum.PreferredInput : KeyboardAndMouse, Gamepad,
-- Touch) ; autre ou inconnu : clavier et souris.
function TutorialV4.InputOf(preferred: string?): Input
	if preferred == "Touch" then
		return "Touch"
	elseif preferred == "Gamepad" then
		return "Gamepad"
	end
	return "Keyboard"
end

-- Section 12 (téléphone) : un point de l'écran (parts 0 à 1) hors des zones du joystick et du saut (V4.Reserved*) : remonté
-- juste au-dessus si besoin, x inchangé.
function TutorialV4.SafePosition(x: number, y: number): (number, number)
	if y > V4.ReservedBottom and (x < V4.ReservedLeft or x > V4.ReservedRight) then
		return x, V4.ReservedBottom
	end
	return x, y
end

-- Indicateur de bord (section 12) : point de l'écran (parts) et angle (degrés, 0 = vers la droite, sens horaire) qui montrent
-- une cible hors du champ. (vx, vy) : sa projection en pixels, z : sa profondeur (≤ 0 : derrière la caméra), (w, h) : la
-- taille de l'écran. nil : la cible est à l'écran.
function TutorialV4.EdgePoint(vx: number, vy: number, z: number, w: number, h: number): (number?, number?, number?)
	if w <= 0 or h <= 0 then
		return nil, nil, nil
	end
	local behind = z <= 0
	if not behind and vx >= 0 and vx <= w and vy >= 0 and vy <= h then
		return nil, nil, nil
	end
	local dx, dy = vx - w / 2, vy - h / 2
	if behind then
		dx, dy = -dx, -dy -- derrière : la projection est retournée
		if math.abs(dx) < 1e-6 and math.abs(dy) < 1e-6 then
			dy = h -- droit derrière : vers le bas
		end
	end
	local margin = V4.EdgeMargin
	local halfW, halfH = w / 2 * (1 - 2 * margin), h / 2 * (1 - 2 * margin)
	local scale = math.huge
	if math.abs(dx) > 1e-6 then
		scale = math.min(scale, halfW / math.abs(dx))
	end
	if math.abs(dy) > 1e-6 then
		scale = math.min(scale, halfH / math.abs(dy))
	end
	local x = (w / 2 + dx * scale) / w
	local y = (h / 2 + dy * scale) / h
	x, y = TutorialV4.SafePosition(x, y)
	return x, y, math.deg(math.atan2(dy, dx))
end

local function money(n: number?): string
	return tostring(math.floor(math.max(0, n or 0)))
end

local function guide(key: string, vars: { [string]: any }?): Guide
	return {
		Key = key,
		Text = TutorialV4.Fill(TEXTS[key] or key, vars or {}),
		Sub = nil,
		Gesture = nil,
		Demo = nil,
		Gui = nil,
		Corners = false,
		Progress = nil,
		Lock = nil,
		Goal = false,
		GoalProgress = nil,
		Pulse = false,
		Gestures = true,
	}
end

local function demoFor(input: Input, hold: boolean): ("Hand" | "Cursor" | "HoldRing")?
	if hold then
		return "HoldRing"
	end
	return if input == "Touch" then "Hand" elseif input == "Keyboard" then "Cursor" else nil
end

-- Invite native de prise (colis, objet sorti, objet au sol, présentoir, comptoir) : le geste lu sur l'invite.
local function promptGesture(ctx: Context, hold: boolean): string?
	return TutorialV4.Gesture(if hold then "Hold" else "Press", ctx.input, ctx.promptKey, ctx.promptAction)
end

local function idleAid(ctx: Context): boolean
	return (ctx.idle or 0) >= V4.IdleAid
end

-- Étapes 1 et 2 (section 06).
local function windowGuide(ctx: Context): Guide
	if ctx.hint == "WindowRebuilding" or ctx.hint == "WaitWindow" then
		local g = guide("WaitWindow")
		g.Gestures = false
		return g
	end
	local distance = ctx.targetDistance
	local store = ctx.storeName or "STORE"
	if distance ~= nil and distance > V4.FarDistance then
		local g = guide("GoToStore", { store = store })
		g.Sub = TutorialV4.Fill(SUBS.Distance, { store = store, meters = math.floor(distance) })
		g.Demo = "Steps"
		return g
	end
	if not ctx.holdingTool then
		local g = guide("SelectFists")
		g.Gui = "Tool"
		g.Gesture = TutorialV4.Gesture("SelectFists", ctx.input, ctx.toolKey)
		g.Demo = demoFor(ctx.input, false)
		return g
	end
	if distance ~= nil and distance > (ctx.reach or 8) then
		local g = guide("GetCloser")
		g.Corners = true
		g.Demo = "Steps"
		return g
	end
	if not ctx.hitAccepted then
		local g = guide("Smash")
		g.Corners = true
		g.Gesture = TutorialV4.Gesture("HitRepeat", ctx.input)
		g.Demo = demoFor(ctx.input, false)
		return g
	end
	local g = guide("KeepHitting")
	g.Corners = true
	local since = ctx.sinceHit or 0
	g.Gesture = TutorialV4.Gesture(if since >= V4.AidSecond then "HitAgain" else "HitRepeat", ctx.input)
	-- 1,5 s sans deuxième coup : la démonstration (deux gestes espacés) ; avant, le texte seul suffit.
	g.Demo = if since >= V4.AidFirst then demoFor(ctx.input, false) else nil
	return g
end

-- Étape 3 (section 07).
local function heistGuide(ctx: Context): Guide
	local hint = ctx.hint
	if hint == "FindOpenStore" then
		local g = guide("FindOpenStore")
		g.Demo = "Steps"
		return g
	elseif hint == "WaitWindow" then
		local g = guide("WaitWindow")
		g.Gestures = false
		return g
	elseif hint == "SneakIn" then
		local g = guide("GoInside")
		if ctx.entryLeft ~= nil and ctx.entryLeft > 0 then
			g.Sub = TutorialV4.Fill(SUBS.Entry, { seconds = math.ceil(ctx.entryLeft) })
		end
		g.Demo = "Steps"
		return g
	elseif hint == "GuardLight" then
		-- Sous la lampe : le guidage du colis s'arrête (pas de flèche, aucun geste d'ouverture).
		local g = guide("OutOfLight")
		g.Gestures = false
		return g
	elseif hint == "WaitReveal" then
		-- Ouverture engagée : aucun geste jusqu'à la restitution du contrôle.
		local g = guide("Opening")
		g.Corners = true
		g.Gestures = false
		return g
	elseif hint == "GrabItem" then
		local g = guide("TakeItem")
		g.Corners = true
		if ctx.itemRarity and ctx.itemName then
			g.Sub = TutorialV4.Fill(SUBS.Item, { rarity = ctx.itemRarity, name = ctx.itemName })
		end
		if ctx.promptShown == "TakeShelf" then
			g.Gesture = promptGesture(ctx, true)
			g.Demo = "HoldRing"
		end
		return g
	end
	if ctx.promptShown == "OpenBox" then
		local g = guide(if ctx.holdReleased then "KeepHolding" else "OpenBox")
		g.Corners = true
		g.Gesture = promptGesture(ctx, true)
		g.Demo = "HoldRing"
		return g
	end
	local g = guide("GoToBox")
	g.Corners = true
	g.Demo = if idleAid(ctx) then "Steps" else nil
	return g
end

-- Étape 4 (section 08), et l'objet sous antivol encore dans l'inventaire à l'étape 5.
local function bringGuide(ctx: Context): Guide
	if ctx.carrying then
		local g = guide("RunToSafety")
		g.Demo = "Steps"
		return g
	end
	if ctx.secured then
		local g = guide("ItemSecured")
		g.Gui = "Item"
		g.Gestures = false
		return g
	end
	if not ctx.insideShop then
		local g = guide("GoToShop")
		g.Demo = "Steps"
		return g
	end
	if ctx.placing then
		local g = guide(if ctx.aimValid == false then "TryRing" else "PlaceFloor")
		g.Gesture = TutorialV4.Gesture("PlaceFloor", ctx.input)
		g.Demo = if idleAid(ctx) then demoFor(ctx.input, false) else nil
		return g
	end
	if ctx.inventoryOpen then
		local g = guide("SelectItem")
		g.Sub = SUBS.ThenPlace
		return g
	end
	if ctx.slotKey ~= nil then
		local g = guide("SelectItem")
		g.Gui = "Item"
		g.Gesture = TutorialV4.Gesture("SelectSlot", ctx.input, ctx.slotKey)
		g.Demo = if idleAid(ctx) then demoFor(ctx.input, false) else nil
		return g
	end
	local g = guide("OpenInventory")
	g.Gui = "Bag"
	g.Gesture = TutorialV4.Gesture("OpenBag", ctx.input)
	g.Demo = if idleAid(ctx) then demoFor(ctx.input, false) else nil
	return g
end

-- Jauge vers l'arme : « $X / $prix », remplie par l'argent en poche.
local function withGoal(g: Guide, ctx: Context): Guide
	local price = ctx.toolPrice
	if price ~= nil and price > 0 then
		g.Goal = true
		g.GoalProgress = math.clamp((ctx.cash or 0) / price, 0, 1)
	end
	return g
end

-- Étape 5 et guidage de l'étape 5 repris à l'étape 7 (section 09).
local function displayGuide(ctx: Context): Guide?
	local hint = ctx.hint
	if hint == "PlaceFloorItem" then
		return bringGuide(ctx)
	elseif hint == "WaitUnlock" then
		local g = guide("Unlocking")
		g.Corners = true
		g.Gestures = false
		local left = ctx.have
		if left ~= nil then
			g.Lock = math.max(0, left)
			g.Sub = TutorialV4.Fill(SUBS.Unlock, { seconds = math.ceil(math.max(0, left)) })
			local total = ctx.need
			if total ~= nil and total > 0 then
				g.Progress = math.clamp(1 - left / total, 0, 1)
			end
		end
		return g
	elseif hint == "TakeUnlocked" then
		local g = guide("TakeItem")
		g.Corners = true
		if ctx.promptShown == "TakeFloor" then
			g.Gesture = promptGesture(ctx, false)
			g.Demo = demoFor(ctx.input, false)
		end
		return g
	elseif hint == "PlaceItem" then
		-- Objet libre dans l'inventaire : la commande qui le remet en main (sa case), jamais la pose au sol.
		local g = guide("SelectItem")
		if ctx.slotKey ~= nil then
			g.Gui = "Item"
			g.Gesture = TutorialV4.Gesture("SelectSlot", ctx.input, ctx.slotKey)
		else
			g.Gui = "Bag"
			g.Gesture = TutorialV4.Gesture("OpenBag", ctx.input)
		end
		return g
	elseif hint == "DisplayUnlocked" then
		local g = guide("DisplayItem")
		g.Corners = true
		if ctx.heldIncome ~= nil and ctx.heldIncome > 0 then
			g.Sub = TutorialV4.Fill(SUBS.DisplayToEarn, { income = money(ctx.heldIncome) })
		end
		if ctx.promptShown == "Display" then
			g.Gesture = promptGesture(ctx, false)
			g.Demo = demoFor(ctx.input, false)
		end
		return g
	elseif hint == "StealAgain" then
		local g = guide("StealAnother")
		g.Demo = "Steps"
		return g
	end
	return nil
end

local function padGuide(ctx: Context, key: string): Guide
	local g = guide(key)
	g.Corners = true
	g.Demo = "Steps"
	local ready = ctx.padReady
	if ready ~= nil and ready >= 1 then
		g.Sub = TutorialV4.Fill(SUBS.Ready, { amount = money(ready) })
	else
		g.Sub = SUBS.Earning
	end
	return g
end

-- Étape 6 (section 09) : have / need = secondes cumulées sur le tapis.
local function trainGuide(ctx: Context): Guide
	local have, need = ctx.have or 0, ctx.need or 0
	local left = math.max(0, math.ceil(need - have))
	local g: Guide
	if ctx.onTreadmill then
		g = guide("StayOnTreadmill")
		g.Gestures = false
		if ctx.speed ~= nil then
			g.Sub = TutorialV4.Fill(SUBS.Speed, { speed = math.floor(ctx.speed) })
		end
	elseif have > 0 then
		g = guide("BackOnTreadmill")
		g.Sub = TutorialV4.Fill(SUBS.SecondsLeft, { seconds = left })
		g.Corners = true
		g.Demo = "Steps"
	else
		g = guide("StepOnTreadmill")
		g.Sub = SUBS.SpeedHelps
		g.Corners = true
		g.Demo = "Steps"
	end
	if need > 0 then
		g.Progress = math.clamp(have / need, 0, 1)
	end
	return g
end

-- Étape 7 (sections 02 et 09).
local function buyGuide(ctx: Context): Guide
	local tool = ctx.toolName or "TOOL"
	local price = ctx.toolPrice or ctx.need or 0
	local cash = ctx.cash or ctx.have or 0
	local fallback = displayGuide(ctx) -- rien d'exposé : le guidage de l'étape 5 (TutorialStep7Guide)
	if fallback then
		return withGoal(fallback, ctx)
	end
	if ctx.hint == "CollectCash" then
		local ready = ctx.padReady or 0
		-- Assez en poche et sur la plaque : marcher sur la plaque ; sinon, encaisser ce qui est prêt et attendre.
		local g = guide(if ready >= 1 then "StepOnPad" else "CollectMore")
		g.Corners = true
		g.Demo = if ready >= 1 then "Steps" else nil
		g.Gestures = ready >= 1
		g.Pulse = ready >= 1 and cash + ready >= price
		if ready >= 1 then
			g.Sub = TutorialV4.Fill(SUBS.MoneyReady, { have = money(cash), need = money(price), ready = money(ready) })
		else
			g.Sub = TutorialV4.Fill(SUBS.Money, { have = money(cash), need = money(price) })
		end
		return withGoal(g, ctx)
	end
	if ctx.shopOpen then
		local g = guide("BuyTool", { tool = tool })
		g.Gui = "Buy"
		g.Gesture = nil
		return withGoal(g, ctx)
	end
	if ctx.promptShown == "Shop" then
		local g = guide("OpenShop")
		g.Gesture = promptGesture(ctx, false)
		g.Demo = demoFor(ctx.input, false)
		return withGoal(g, ctx)
	end
	local g = guide("GoToToolShop", { shop = V4.ShopName })
	g.Demo = "Steps"
	return withGoal(g, ctx)
end

-- La consigne unique (sections 06 à 12).
function TutorialV4.Resolve(ctx: Context): Guide
	local step, hint = ctx.step, ctx.hint
	-- Sécurité d'abord : nuit (consignes ; la règle est à NightCycleService).
	if hint == "Night" then
		local g = guide("RunToSafety")
		g.Demo = "Steps"
		return g
	elseif hint == "NightClosed" then
		local g = guide("StreetOpens", { time = if ctx.nightLeft then TutorialV4.Clock(ctx.nightLeft) else "..." })
		g.Gestures = false
		return g
	end
	-- Fin du tuto (décision 11.3).
	if hint == "BreakFaster" then
		local g = guide("BreakFaster")
		g.Gui = "Tool"
		g.Gestures = false
		return g
	elseif hint == "StealAnother" then
		local g = guide("StealAnother")
		g.Gestures = false
		return g
	end
	-- Un objet sur la tête après l'étape 4 (nouveau vol, StealAgain) : le rapporter d'abord.
	if ctx.carrying and step >= 5 and step <= 7 then
		local g = guide("RunToSafety")
		g.Demo = "Steps"
		return g
	end
	if step == 1 or step == 2 then
		return windowGuide(ctx)
	elseif step == 3 then
		return heistGuide(ctx)
	elseif step == 4 then
		return bringGuide(ctx)
	elseif step == 5 then
		local g = displayGuide(ctx)
		if g then
			return g
		end
		if hint == "CollectCash" then
			return withGoal(padGuide(ctx, "StepOnPad"), ctx)
		end
		local idle = guide("DisplayItem")
		idle.Corners = true
		return idle
	elseif step == 6 then
		return withGoal(trainGuide(ctx), ctx)
	elseif step == 7 then
		return buyGuide(ctx)
	end
	-- Étapes sautées (8 à 14) ou message de fin d'avant : rien de neuf, la ligne reste vide.
	local none = guide("")
	none.Text = ""
	none.Gestures = false
	return none
end

return TutorialV4

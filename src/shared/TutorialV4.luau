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
--   TutorialV4.AidNew(now) -> AidState                   aide graduée (section 14 V2), une par joueur (client)
--   TutorialV4.AidStep(state, now, mark, suspended, near, miss?) -> (level, revalidate)
--       level 0 : rien ; 1 : démontrer le geste (MissRepeat erreurs identiques, ou IdleAid s d'inaction près de la cible) ;
--       revalidate : vrai une fois toutes les IdleRevalidate s sans progrès (cible et invite revalidées)
--   TutorialV4.Shelter(x, z, lit, allowed) -> (number?, number?)   section 09 V2 : point au sol hors lumière le plus proche
-- L-883 (guidage v4 validé par Clément, posé dans le DEV v2368), mouvements en fonctions pures (temps en s) :
--   TutorialV4.Tap(t, input) -> (depthPx, scale, contact)   main qui tape, boucle TapRest + TapDown + TapContact + TapBack
--   TutorialV4.HoldHand(since) -> number                    transparence de la main depuis l'appui sur la caisse (0 → 1)
--   TutorialV4.RingShown(progress, releasedSince?, fromProgress?) -> number   anneau : maintien, ou retour à zéro après relâche
--   TutorialV4.RingRotations(progress) -> (right, left)     rotations des UIGradient des deux moitiés (départ à midi, horaire)
--   TutorialV4.TargetArrow(cx, top, bottom, w, h) -> (x?, y?, angle?)   L-893 (v5.1) : la flèche rouge sur la cible à l'écran
--   TutorialV4.PathMarks(x0, y0, x1, y1, h) -> { { x, y, size, angle } }   L-893 (v5.1) : la ligne au sol, en px de l'écran
--   TutorialV4.Moves(key) -> boolean                                     consigne de déplacement (ligne et flèche rouge)
--   TutorialV4.TextPhase(since) -> ("old" | "new", transparency)   changement de consigne, jamais les deux ensemble
--   TutorialV4.LockOpen(since) -> (closedT, openT, shown)   cadenas qui s'ouvre : fondu vers LockOpen, puis le vert tient
-- L-934 (tuto v7, ctx.v7 ; textes Config/Tutorial.V7) : Resolve donne les 16 consignes de la planche v7 (une action, aucune
-- sous-ligne sauf « $X / $110 » et le cadeau, rien pendant l'ouverture sauf le crochetage, BreakFaster devenu STEAL ANOTHER ITEM,
-- la nuit d'un vol : le tapis) ; et :
--   TutorialV4.V7Rank(step, hint, key) -> number?     rang de la consigne (V7.Order) : plus haut = consigne réussie (coche)
--   TutorialV4.PickHoldItem(items, antiTheft) -> string?   l'objet à mettre en main (objet du tuto d'abord, jamais le cadeau)
--   TutorialV4.EdgePoint(…, side)                     side : cible derrière la caméra sur le côté, jamais sous les contrôles
-- L-941 (a, Features.TutorialGiftMessage ; ctx.giftMessage) : indice TutorialGift après TUTORIAL COMPLETE! (alors sans sous-ligne) :
--   TutorialV4.GiftMessage(name, income?, minutes, color?) -> (text, sub)   « YOU GOT A GALAXY PROJECTOR! », « +$91,506/s »…
--   TutorialV4.Grouped(value) -> string                                     « 91,506 »
-- L-1032 (Cantin 23/12, Features.TutoWhy, ctx.why avec ctx.v7) : à quoi ça sert, en petite ligne : SPEED HELPS YOU ESCAPE au
-- tapis de l'étape 6, BREAKS WINDOWS FASTER en allant à la boutique d'armes ; en attendant les visuels de Clément.
-- L-995 point 5 (tuto à 8 consignes, ctx.short avec ctx.v7 ; Config/Tutorial.Short) : Resolve garde les clés, gestes et cibles du
-- v7 et n'en change que le texte (et la sous-ligne)  ; V7Rank(…, short) : une coche par consigne.

local Tutorial = require(script.Parent.Config.Tutorial)

local V4 = Tutorial.V4
local V5 = Tutorial.V5 -- L-905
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
	toolKey: string?, -- touche de la case de l'outil de casse (« 1 » ; manette : le bouton de la case suivante, « R1 »)
	hitKey: string?, -- manette : bouton qui active l'outil (« R2 », lu sur la manette)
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
	slotKey: string?, -- touche de la case de la barre du bas qui tient l'objet du tuto (nil : pas dans la barre ; manette : « R1 »)
	placeKey: string?, -- manette : bouton de la pose (« R2 »)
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
	-- Sous la lampe : un point hors lumière atteignable a été trouvé (la flèche y va), sinon la limite seulement.
	shelter: boolean?,
	-- L-883 : studs entre le joueur et le seuil de sa porte (la cible du serveur hors de sa boutique, étapes 4 à 7).
	doorDistance: number?,
	-- L-893 (Features.TutorialV4Marks) : les marques en plus de la flèche de bord (coins, Steps) ; faux : aucune.
	marks: boolean?,
	-- Aide graduée (section 14 V2, AidStep) : 1 = démontrer le geste ; revalidate : la cible pulse (revalidée).
	aid: number?,
	revalidate: boolean?,
	-- L-905 (Features.TutorialV5) : tuto v5 ; nom affiché de l'objet offert à la fin et minutes de son antivol.
	v5: boolean?,
	giftName: string?,
	giftMinutes: number?,
	-- L-941 (a, Features.TutorialGiftMessage) : message du cadeau après TUTORIAL COMPLETE! (indice TutorialGift ; TUTORIAL
	-- COMPLETE! sans sous-ligne) ; revenu de base de l'objet offert ($/s) ; couleur du « +$X » (ObjectiveBonus, « RRGGBB »).
	giftMessage: boolean?,
	giftIncome: number?,
	giftColor: string?,
	-- L-934 (Features.TutorialV7, par-dessus le v5) : tuto v7 ; un test de crochetage de l'ouverture à l'écran (UI_Lockpick) et le
	-- bouton de la manette qui y répond (ButtonX, lu sur la manette).
	v7: boolean?,
	lockpick: boolean?,
	lockpickKey: string?,
	-- Cantin (18/12, Features.TutoHotbarOnSafe) : la barre du bas est montrée ; dans sa boutique, toucher l'objet dans la barre
	-- (CLICK / TAP YOUR ITEM BELOW, flèche sur sa case) avant PLACE IT ON THE FLOOR, plus de mise en main automatique.
	tapItem: boolean?,
	-- Cantin (18/12, Features.TutoJumpHint) : « THEN JUMP TO GET OFF » sous la consigne du tapis, et JUMP TO GET OFF THE TREADMILL
	-- (étape du tapis finie, encore dessus).
	jumpHint: boolean?,
	-- L-995 point 5 (Features.TutorialShort, par-dessus le v7) : tuto à 8 consignes ; étape du tapis finie depuis Short.JumpDelay s.
	short: boolean?,
	why: boolean?, -- L-1032 (Features.TutoWhy)
	jumpLate: boolean?,
	-- L-1040 (Features.TutoWaitBar, tuto v7) : antivol lu sur l'objet au sol (UnlockAt) : s restantes, sans arrondi, et durée de
	-- l'attente ; done : fini, « UNLOCKED! ». rich : SubLabel lit le RichText. Absents (coupé, objet pas trouvé) : comme avant.
	waitLeft: number?,
	waitTotal: number?,
	waitDone: boolean?,
	rich: boolean?,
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
	Padlock: ("Closed" | "Open")?, -- L-1040 : cadenas au bout de la barre (antivol seulement)
	Lock: number?, -- secondes d'antivol restantes (BB_TutorialLock sur l'objet au sol)
	Goal: boolean, -- jauge « $X / $prix » et « NEXT • outil »
	GoalProgress: number?, -- 0 à 1 : argent en poche / prix de l'arme
	Pulse: boolean, -- la cible pulse (plaque : argent en poche + prêt sur la plaque ≥ prix)
	Gestures: boolean, -- faux : aucun geste ni démonstration (ouverture engagée, attente imposée)
	Revalidate: boolean, -- aide graduée : 8 s sans progrès, cible et invite revalidées (le client les relit, la cible pulse)
	Quiet: boolean, -- L-883 (E « près ») : la consigne s'efface, le reste (enseigne, chevrons) reste
	Perimeter: boolean, -- L-883 (D1, D2) : coins sur le périmètre de la plaque (sa boîte vue à l'écran)
}

-- Aide graduée (section 14 V2) : état par joueur, tenu par le client.
export type AidState = {
	mark: string, -- signature du dernier progrès réel
	since: number, -- heure du dernier progrès (ou de la fin de la suspension)
	missKey: string?, -- dernière erreur
	misses: number, -- erreurs identiques de suite depuis le dernier progrès
	checks: number, -- revalidations faites depuis le dernier progrès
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
function TutorialV4.EdgePoint(vx: number, vy: number, z: number, w: number, h: number, side: boolean?): (number?, number?, number?)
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
	-- L-934, L-932 (c) (tuto v7) : plus de flèche en bas de l'écran. Cible derrière la caméra : sur le côté où tourner, à mi-hauteur,
	-- pointe horizontale ; devant mais sous le bas de l'écran : remontée au-dessus des contrôles (V4.ReservedBottom).
	if side then
		if behind then
			local right = dx >= 0
			return if right then 1 - margin else margin, 0.5, if right then 0 else 180
		end
		local halfW, halfH = w / 2 * (1 - 2 * margin), h / 2 * (1 - 2 * margin)
		local scale = math.huge
		if math.abs(dx) > 1e-6 then
			scale = math.min(scale, halfW / math.abs(dx))
		end
		if math.abs(dy) > 1e-6 then
			scale = math.min(scale, halfH / math.abs(dy))
		end
		local x = (w / 2 + dx * scale) / w
		local y = math.min((h / 2 + dy * scale) / h, V4.ReservedBottom)
		return x, y, math.deg(math.atan2(dy, dx))
	end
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
		Revalidate = false,
		Quiet = false,
		Perimeter = false,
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
	return (ctx.aid or 0) >= 1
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
		g.Gesture = TutorialV4.Gesture("HitRepeat", ctx.input, ctx.hitKey)
		g.Demo = demoFor(ctx.input, false)
		return g
	end
	local g = guide("KeepHitting")
	g.Corners = true
	local since = ctx.sinceHit or 0
	g.Gesture = TutorialV4.Gesture(if since >= V4.AidSecond then "HitAgain" else "HitRepeat", ctx.input, ctx.hitKey)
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
		-- Sous la lampe : le guidage du colis s'arrête (aucun geste d'ouverture). Un point hors lumière atteignable trouvé
		-- (Shelter) : la flèche y va et les pas le montrent ; sinon la limite à franchir (la tache au sol), sans flèche.
		local g = guide("OutOfLight")
		if ctx.shelter then
			g.Demo = "Steps"
		else
			g.Sub = SUBS.LightEdge
			g.Gestures = false
		end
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

-- Objet sur la tête : courir. L-905 (2, tuto v5) : « RUN TO YOUR SHOP! » (où courir ; la flèche vise sa boutique), même clé.
local function runGuide(ctx: Context): Guide
	local g = guide("RunToSafety")
	g.Demo = "Steps"
	if ctx.v5 then
		g.Text = V5.Texts.RunToShop
	end
	return g
end

-- Étape 4 (section 08), et l'objet sous antivol encore dans l'inventaire à l'étape 5.
local function bringGuide(ctx: Context): Guide
	if ctx.carrying then
		return runGuide(ctx)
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
		-- L-883 (4) : « loin » = consigne + chevrons ; « près » du seuil = la consigne s'efface, l'enseigne reste.
		g.Quiet = ctx.doorDistance ~= nil and ctx.doorDistance <= V4.ShopNear
		return g
	end
	if ctx.placing then
		local g = guide(if ctx.aimValid == false then "TryRing" else "PlaceFloor")
		g.Gesture = TutorialV4.Gesture("PlaceFloor", ctx.input, ctx.placeKey)
		-- L-893 (v5.1, image 17) : sans marques, la main tout de suite sur le point de pose.
		g.Demo = if idleAid(ctx) or not ctx.marks then demoFor(ctx.input, false) else nil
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
		-- L-883 (2) : phase passive, « WAIT FOR IT TO UNLOCK », ni main ni coins. Avec les marques : le cadenas et ses secondes
		-- au-dessus de l'objet (BB_TutorialLock). L-893 (v5.1, image 18), sans marques : le badge d'antivol du jeu suffit, les
		-- secondes en sous-ligne (« 3s ») et la barre.
		local g = guide("Unlocking")
		g.Gestures = false
		local left = ctx.have
		if left ~= nil then
			if ctx.marks then
				g.Lock = math.max(0, left)
			else
				g.Sub = TutorialV4.Fill(SUBS.Unlock, { seconds = math.ceil(math.max(0, left)) })
				local total = ctx.need
				if total ~= nil and total > 0 then
					g.Progress = math.clamp(1 - left / total, 0, 1)
				end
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

-- L-883 (3) D1 : « STEP ON THE GREEN PAD », coins sur le périmètre de la plaque et chevrons jusqu'à son bord, sans la carte.
local function padGuide(ctx: Context, key: string): Guide
	local g = guide(key)
	g.Corners = true
	g.Perimeter = true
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
	-- L-893 (v5.1, image 22) : pas de barre vide avant de monter sur le tapis, sans marques.
	if need > 0 and (have > 0 or ctx.onTreadmill or ctx.marks) then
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
		return fallback -- L-893 : la carte de l'arme seulement avec COLLECT MORE CASH (D2)
	end
	if ctx.hint == "CollectCash" then
		local ready = ctx.padReady or 0
		-- Assez en poche et sur la plaque : marcher sur la plaque ; sinon, encaisser ce qui est prêt et attendre.
		local g = guide(if ready >= 1 then "StepOnPad" else "CollectMore")
		g.Corners = true
		g.Perimeter = true
		g.Demo = if ready >= 1 then "Steps" else nil
		g.Gestures = ready >= 1
		g.Pulse = ready >= 1 and cash + ready >= price
		if ready >= 1 then
			-- L-883 (3) : D1 (plaque à encaisser), sans la carte.
			g.Sub = TutorialV4.Fill(SUBS.MoneyReady, { have = money(cash), need = money(price), ready = money(ready) })
			return g
		end
		-- L-883 (3) : D2 après l'encaissement, « COLLECT MORE CASH » avec BB_TutorialGoal, coins gardés. L-893 (v5.1, image
		-- 24), sans marques : « $X / $prix » en sous-ligne et la barre (unmarked retire la carte).
		g.Sub = TutorialV4.Fill(SUBS.Money, { have = money(cash), need = money(price) })
		if not ctx.marks and price > 0 then
			g.Progress = math.clamp(cash / price, 0, 1)
		end
		return withGoal(g, ctx)
	end
	-- L-893 : la carte de l'arme (BB_TutorialGoal) seulement avec COLLECT MORE CASH (D2), jamais ailleurs.
	if ctx.shopOpen then
		local g = guide("BuyTool", { tool = tool })
		g.Gui = "Buy"
		g.Gesture = nil
		return g
	end
	if ctx.promptShown == "Shop" then
		local g = guide("OpenShop")
		g.Gesture = promptGesture(ctx, false)
		g.Demo = demoFor(ctx.input, false)
		return g
	end
	local g = guide("GoToToolShop", { shop = V4.ShopName })
	g.Demo = "Steps"
	return g
end

------------------------------------------------------------------------------
-- L-934 : tuto v7 (planche validée par Clément le 16/12, TUT-002 section v7)
------------------------------------------------------------------------------

local V7 = Tutorial.V7
local T7 = V7.Texts

-- Consigne de clé `key` (règles du rectangle, flèches, rang) au texte v7 `text`, sans sous-ligne ni geste écrit.
local function v7Guide(key: string, text: string): Guide
	local g = guide(key)
	g.Text = text
	return g
end

-- Étapes 1 et 2, et le second vol (STEAL ANOTHER ITEM) : loin, marcher (farKey, farText) ; à portée, BREAK THE WINDOW (la main
-- sur la vitre ; sans l'outil en main, la case des poings éclairée, la barre d'objets montrée pour l'occasion).
local function v7Window(ctx: Context, farKey: string, farText: string): Guide
	if ctx.hint == "WindowRebuilding" or ctx.hint == "WaitWindow" then
		local g = guide("WaitWindow")
		g.Gestures = false
		return g
	end
	local distance = ctx.targetDistance
	if distance ~= nil and distance > (ctx.reach or 8) then
		local g = v7Guide(farKey, farText)
		g.Corners = true
		g.Demo = "Steps"
		return g
	end
	local g = v7Guide("Smash", T7.BreakWindow)
	g.Corners = true
	if not ctx.holdingTool then
		g.Gui = "Tool"
	end
	g.Demo = demoFor(ctx.input, false)
	return g
end

-- Étape 3 : OPEN THE BOX (marcher, puis maintenir), rien pendant l'ouverture sauf le crochetage, TAKE THE ITEM.
local function v7Heist(ctx: Context): Guide
	local hint = ctx.hint
	if hint == "FindOpenStore" then
		local g = guide("FindOpenStore")
		g.Demo = "Steps"
		return g
	elseif hint == "WaitWindow" then
		local g = guide("WaitWindow")
		g.Gestures = false
		return g
	elseif hint == "GuardLight" then
		local g = guide("OutOfLight")
		if ctx.shelter then
			g.Demo = "Steps"
		else
			g.Gestures = false
		end
		return g
	elseif hint == "WaitReveal" then
		-- L-934 (2) : aucun texte pendant l'ouverture (l'animation parle) ; (8) sauf pendant un test de crochetage.
		if ctx.lockpick then
			local template = V7.Lockpick[ctx.input] or V7.Lockpick.Touch
			local g = v7Guide("Lockpick", TutorialV4.Fill(template, { key = ctx.lockpickKey or "X" }))
			g.Gestures = false
			return g
		end
		local g = v7Guide("Opening", "")
		g.Gestures = false
		return g
	elseif hint == "GrabItem" then
		local g = v7Guide("TakeItem", T7.TakeShelf)
		g.Corners = true
		if ctx.promptShown == "TakeShelf" then
			g.Demo = "HoldRing"
		end
		return g
	end
	if ctx.promptShown == "OpenBox" then
		local g = v7Guide("OpenBox", T7.OpenBox)
		g.Corners = true
		g.Demo = "HoldRing"
		return g
	end
	local g = v7Guide("GoToBox", T7.OpenBox)
	g.Corners = true
	g.Demo = if idleAid(ctx) then "Steps" else nil
	return g
end

-- Étape 4 : RUN TO YOUR SHOP! (objet sur la tête : sans voile ; dehors : la boutique éclairée), puis PLACE IT ON THE FLOOR
-- (l'objet mis en main par le client, plus d'inventaire ni de case à choisir).
local function v7Bring(ctx: Context): Guide
	if ctx.carrying then
		local g = v7Guide("RunToSafety", T7.RunToShop)
		g.Demo = "Steps"
		return g
	end
	if not ctx.insideShop then
		local g = v7Guide("GoToShop", T7.RunToShop)
		g.Demo = "Steps"
		return g
	end
	-- Cantin (18/12, Features.TutoHotbarOnSafe) : l'objet n'est plus mis en main tout seul : d'abord sa case dans la barre du bas.
	if ctx.tapItem and not ctx.placing and ctx.slotKey ~= nil then
		local template = V7.TapItem[ctx.input] or V7.TapItem.Touch
		local g = v7Guide("SelectItem", TutorialV4.Fill(template, { key = ctx.slotKey }))
		g.Gui = "Item"
		g.Demo = if idleAid(ctx) then demoFor(ctx.input, false) else nil
		return g
	end
	local g = v7Guide("PlaceFloor", T7.PlaceFloor)
	if ctx.placing then
		g.Demo = if idleAid(ctx) or not ctx.marks then demoFor(ctx.input, false) else nil
	end
	return g
end

-- L-1040 : part de l'attente passée (0 à 1), barre de l'antivol ; left : s restantes, total : durée.
function TutorialV4.WaitShare(left: number, total: number): number
	return if total > 0 then math.clamp(1 - left / total, 0, 1) else 0
end

-- L-1032, L-1040 : à quoi ça sert, sous la consigne ; un mot en couleur si l'écran sait le lire.
local function whySub(ctx: Context, key: string): string?
	return if not ctx.why then nil elseif ctx.rich then V4.RichSubs[key] else SUBS[key]
end

-- Étape 5 : l'antivol (WAIT {n} SECONDS), TAKE YOUR ITEM, DISPLAY YOUR ITEM ; nil : pas un indice de cette famille.
local function v7Display(ctx: Context): Guide?
	local hint = ctx.hint
	if hint == "PlaceFloorItem" then
		return v7Bring(ctx)
	elseif ctx.waitDone and (hint == "WaitUnlock" or hint == "TakeUnlocked") then
		local g = v7Guide("Unlocking", Tutorial.WaitBar.Unlocked) -- L-1040
		g.Gestures = false
		g.Progress = 1
		g.Padlock = "Open"
		return g
	elseif hint == "WaitUnlock" then
		-- L-934 (4) : le décompte dans la consigne, plus de « 3s » ; L-1040 : la barre et son cadenas dessous.
		local left = ctx.waitLeft or ctx.have
		local text = V4.Texts.Unlocking
		if left ~= nil then
			local n = math.max(1, math.ceil(left))
			text = if n == 1 then T7.WaitOne else TutorialV4.Fill(T7.WaitSeconds, { n = n })
		end
		local g = v7Guide("Unlocking", text)
		g.Gestures = false
		if ctx.waitLeft and ctx.waitTotal then
			g.Progress = TutorialV4.WaitShare(ctx.waitLeft, ctx.waitTotal)
			g.Padlock = "Closed"
		end
		return g
	elseif hint == "TakeUnlocked" then
		local g = v7Guide("TakeUnlocked", V4.Texts.TakeItem)
		g.Corners = true
		if ctx.promptShown == "TakeFloor" then
			g.Demo = demoFor(ctx.input, false)
		end
		return g
	elseif hint == "PlaceItem" or hint == "DisplayUnlocked" then
		-- PlaceItem (objet libre dans l'inventaire) : le client le met en main, la consigne est déjà celle d'après.
		local g = guide("DisplayItem")
		g.Corners = true
		if hint == "DisplayUnlocked" and ctx.promptShown == "Display" then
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

-- Étape 6, et la nuit pendant un vol (NightTrain) : RUN ON THE TREADMILL ; la barre des secondes seulement à l'étape 6.
local function v7Train(ctx: Context, bar: boolean): Guide
	local g: Guide
	if ctx.onTreadmill then
		g = v7Guide("StayOnTreadmill", T7.Treadmill)
		g.Gestures = false
		if ctx.jumpHint then
			g.Sub = V7.JumpSub
		elseif bar then
			g.Sub = whySub(ctx, "SpeedHelps")
		end
	else
		g = v7Guide("StepOnTreadmill", T7.Treadmill)
		g.Corners = true
		g.Demo = "Steps"
		if bar then
			g.Sub = whySub(ctx, "SpeedHelps")
		end
	end
	local have, need = ctx.have or 0, ctx.need or 0
	if bar and need > 0 and (have > 0 or ctx.onTreadmill) then
		g.Progress = math.clamp(have / need, 0, 1)
	end
	return g
end

-- Étape 7 : GET $110 (« $X / $110 » et sa barre ; de l'argent prêt sur la plaque : la flèche y mène), GO TO THE TOOL SHOP
-- (marcher, puis l'invite « Shop »), BUY THE PLUNGER.
local function v7Buy(ctx: Context): Guide
	local fallback = v7Display(ctx)
	if fallback then
		return fallback
	end
	local price = ctx.toolPrice or ctx.need or 0
	local cash = ctx.cash or ctx.have or 0
	if ctx.hint == "CollectCash" then
		local ready = ctx.padReady or 0
		local g = v7Guide(if ready >= 1 then "StepOnPad" else "CollectMore", TutorialV4.Fill(T7.GetCash, { price = money(price) }))
		g.Corners = true
		g.Perimeter = true
		g.Demo = if ready >= 1 then "Steps" else nil
		g.Gestures = ready >= 1
		g.Pulse = ready >= 1
		g.Sub = TutorialV4.Fill(SUBS.Money, { have = money(cash), need = money(price) })
		if price > 0 then
			g.Progress = math.clamp(cash / price, 0, 1)
		end
		return g
	end
	if ctx.shopOpen then
		local g = guide("BuyTool", { tool = ctx.toolName or "TOOL" })
		g.Gui = "Buy"
		return g
	end
	local text = TutorialV4.Fill(TEXTS.GoToToolShop, { shop = V4.ShopName })
	if ctx.promptShown == "Shop" then
		local g = v7Guide("OpenShop", text)
		g.Demo = demoFor(ctx.input, false)
		g.Sub = whySub(ctx, "ToolHelps")
		return g
	end
	local g = v7Guide("GoToToolShop", text)
	g.Demo = "Steps"
	g.Sub = whySub(ctx, "ToolHelps")
	return g
end

-- La consigne v7 ; nil : le chemin d'avant (étape 0, étapes sautées).
local function resolveV7(ctx: Context): Guide?
	local step, hint = ctx.step, ctx.hint
	if hint == "Night" then
		local g = v7Guide("RunToSafety", T7.RunToShop)
		g.Demo = "Steps"
		return g
	elseif hint == "NightTrain" then
		return v7Train(ctx, false)
	elseif hint == "BreakFaster" or hint == "StealAnother" then
		-- L-934 (7) : plus de BREAK WINDOWS FASTER ; le second vol reprend les consignes 1 à 5.
		return v7Window(ctx, "StealAnother", TEXTS.StealAnother)
	end
	if ctx.carrying and step >= 5 and step <= 7 then
		return v7Bring(ctx)
	end
	if step > 7 then
		if hint == "CarryHome" then
			return v7Bring(ctx)
		elseif hint == "SecondBox" then
			local box = table.clone(ctx)
			box.hint = nil
			return v7Heist(box)
		elseif hint == "WaitReveal" or hint == "GrabItem" or hint == "WaitWindow" then
			return v7Heist(ctx)
		end
		return nil -- TutorialComplete et le reste : comme le v5
	end
	if step == 1 or step == 2 then
		return v7Window(ctx, "GoToStore", TutorialV4.Fill(TEXTS.GoToStore, { store = ctx.storeName or "STORE" }))
	elseif step == 3 then
		return v7Heist(ctx)
	elseif step == 4 then
		return v7Bring(ctx)
	elseif step == 5 then
		local g = v7Display(ctx)
		if g then
			return g
		end
		if hint == "CollectCash" then
			local pad = guide("StepOnPad")
			pad.Corners = true
			pad.Perimeter = true
			pad.Demo = "Steps"
			return pad
		end
		local idle = guide("DisplayItem")
		idle.Corners = true
		return idle
	elseif step == 6 then
		return v7Train(ctx, true)
	elseif step == 7 then
		if ctx.jumpHint and ctx.onTreadmill then
			-- Cantin (18/12) : l'étape du tapis est finie, le joueur est encore dessus : il saute pour en sortir.
			local g = v7Guide("JumpOff", T7.JumpOff)
			g.Gestures = false
			return g
		end
		return v7Buy(ctx)
	end
	return nil
end

-- L-995 point 5 (Features.TutorialShort) : les 8 consignes. Clé du v7 → texte de Tutorial.Short.Texts ; les clés absentes
-- (circonstances, ouverture) gardent le leur.
local SHORT = Tutorial.Short
local SHORT_TEXT: { [string]: string } = {
	GoToStore = "BreakWindow", StealAnother = "BreakWindow", Smash = "BreakWindow",
	GoToBox = "StealItem", OpenBox = "StealItem", TakeItem = "StealItem",
	RunToSafety = "RunToShop", GoToShop = "RunToShop",
	SelectItem = "PlaceFloor", PlaceFloor = "PlaceFloor",
	Unlocking = "DisplayItem", TakeUnlocked = "DisplayItem", DisplayItem = "DisplayItem",
	StepOnPad = "CollectCash", CollectMore = "CollectCash",
	StepOnTreadmill = "Treadmill", StayOnTreadmill = "Treadmill", JumpOff = "Treadmill",
	GoToToolShop = "BuyTool", OpenShop = "BuyTool", BuyTool = "BuyTool",
}

local function shorten(g: Guide, ctx: Context): Guide
	local key = g.Key
	local name = SHORT_TEXT[key]
	if name == nil or ctx.hint == "StealAgain" then
		return g -- StealAgain (étapes 5 et 7, plus rien à exposer) : STEAL ANOTHER ITEM couvre tout un vol
	end
	if key == "SelectItem" then
		g.Demo = demoFor(ctx.input, false) -- la main tout de suite sur la case : le texte parle du sol
		if ctx.input == "Gamepad" then
			return g -- « PRESS R1 FOR YOUR ITEM » : le nom du bouton ne se devine pas
		end
	elseif key == "Unlocking" then
		local left = ctx.waitLeft or ctx.have
		if g.Padlock == "Open" then
			g.Sub = g.Text -- L-1040 : « UNLOCKED! » à la place du décompte, la consigne reste DISPLAY YOUR ITEM
		elseif left ~= nil then
			g.Sub = TutorialV4.Fill(SHORT.UnlockSub, { n = math.max(1, math.ceil(left)) })
		end
	elseif key == "JumpOff" and ctx.jumpLate then
		name = "JumpOff"
	elseif key == "JumpOff" or (key == "StayOnTreadmill" and ctx.jumpHint) then
		g.Sub = SHORT.JumpSub
	end
	g.Text = TutorialV4.Fill(SHORT.Texts[name], { tool = ctx.toolName or "TOOL" })
	return g
end

-- Cantin (18/12, Features.TutoHotbarOnSafe) : la barre du bas montrée pendant le tuto v7 : dès que l'objet du premier braquage est
-- rangé en zone safe (étape 4, plus porté, indice PlaceFloorItem), puis jusqu'à la fin (seen : déjà montrée depuis le début du
-- tuto ; à partir de l'étape 5, l'objet a forcément été ramené). Jamais avant, jamais hors tuto (étape 0).
function TutorialV4.V7SafeBar(step: number, hint: string?, carrying: boolean, seen: boolean): boolean
	if step <= 0 then
		return false
	end
	return seen or step >= 5 or (step == 4 and not carrying and hint == "PlaceFloorItem")
end

-- L-934 (5) : rang de la consigne dans l'ordre du tuto v7 ; nil : pas de coche (indices de nuit, clé inconnue).
-- short (L-995 point 5) : l'ordre des 8 consignes (Tutorial.Short.Order).
function TutorialV4.V7Rank(step: number, hint: string?, key: string, short: boolean?): number?
	if hint == "Night" or hint == "NightClosed" or hint == "NightTrain" then
		return nil
	end
	local rank = if short then SHORT.Order[key] else V7.Order[key]
	if rank == nil then
		return nil
	end
	if step > 7 or key == "TutorialComplete" then
		return 800 + rank -- second vol et fin : après l'étape 7
	end
	return step * 100 + rank
end

-- L-934 (3) : l'objet à mettre en main parmi les objets de l'inventaire (InventoryState : Uid, ItemId, AntiTheft) : sous
-- antivol (antiTheft vrai) ou libre ; l'objet du tuto (Tutorial.GuaranteedItemId) d'abord, sinon le premier ; jamais l'objet
-- offert à la fin (V5.Gift), qui a son long antivol.
function TutorialV4.PickHoldItem(items: { any }?, antiTheft: boolean): string?
	if type(items) ~= "table" then
		return nil
	end
	local first: string? = nil
	for _, entry in items do
		if type(entry) == "table" and type(entry.Uid) == "string" and (entry.AntiTheft == true) == antiTheft and entry.ItemId ~= V5.Gift.ItemId then
			if entry.ItemId == Tutorial.GuaranteedItemId then
				return entry.Uid
			end
			first = first or entry.Uid
		end
	end
	return first
end

-- L-941 (a) : entier positif, chiffres groupés par trois avec une virgule (91506 → « 91,506 »).
function TutorialV4.Grouped(value: number): string
	local text = string.format("%.0f", math.max(0, math.floor(value)))
	local grouped = string.reverse((string.gsub(string.reverse(text), "(%d%d%d)", "%1,")))
	return (string.gsub(grouped, "^,", ""))
end

-- L-941 (a) : message du cadeau de fin (texte, sous-ligne) : « YOU GOT A GALAXY PROJECTOR! » ; dessous le revenu
-- (V5.GiftIncome, dans <font color="#color"> si color, la sous-ligne est alors en RichText), puis l'antivol en minutes.
function TutorialV4.GiftMessage(name: string, income: number?, minutes: number, color: string?): (string, string)
	local upper = string.upper(name)
	local article = if string.find(upper, "^[AEIOU]") then "AN" else "A"
	local text = TutorialV4.Fill(V5.Texts.Gift, { article = article, name = upper })
	if income == nil or income ~= income or income <= 0 then
		return text, TutorialV4.Fill(V5.Subs.GiftUnlock, { minutes = minutes })
	end
	local amount = TutorialV4.Fill(V5.GiftIncome, { n = TutorialV4.Grouped(income) })
	if color ~= nil and string.find(color, "^%x%x%x%x%x%x$") then
		amount = `<font color="#{color}">{amount}</font>`
	end
	return text, TutorialV4.Fill(V5.Subs.GiftEnd, { income = amount, minutes = minutes })
end

-- La consigne unique (sections 06 à 12), avant l'aide graduée.
local function resolve(ctx: Context): Guide
	if ctx.v7 then
		local g = resolveV7(ctx) -- L-934
		if g then
			return if ctx.short then shorten(g, ctx) else g
		end
	end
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
		return runGuide(ctx)
	end
	-- L-905 (7 et 8, tuto v5) : le second vol guidé après l'achat (indices du serveur à l'étape de la fin), puis la fin.
	if ctx.v5 and step > 7 then
		if hint == "CarryHome" then
			return runGuide(ctx)
		elseif hint == "SecondBox" then
			local box = table.clone(ctx)
			box.hint = nil -- GO TO THE BOX, puis OPEN THE BOX à l'invite (comme à l'étape 3, sans GO INSIDE)
			return heistGuide(box)
		elseif hint == "WaitReveal" or hint == "GrabItem" then
			return heistGuide(ctx)
		elseif hint == "WaitWindow" then
			local g = guide("WaitWindow")
			g.Gestures = false
			return g
		elseif hint == "TutorialGift" then
			local g = guide("TutorialGift") -- L-941 (a)
			g.Text, g.Sub = TutorialV4.GiftMessage(ctx.giftName or "", ctx.giftIncome, ctx.giftMinutes or 0, ctx.giftColor)
			g.Gestures = false
			return g
		elseif hint == "TutorialComplete" then
			local g = guide("TutorialComplete")
			g.Text = V5.Texts.Complete
			if ctx.giftMessage ~= true and ctx.giftName ~= nil and ctx.giftName ~= "" then -- L-941 (a) : le cadeau vient après
				g.Sub = TutorialV4.Fill(V5.Subs.Gift, { name = string.upper(ctx.giftName), minutes = ctx.giftMinutes or 0 })
			end
			g.Gestures = false
			return g
		end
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
			return padGuide(ctx, "StepOnPad") -- L-883 (3) : D1, la carte vient seulement avec COLLECT MORE CASH (D2)
		end
		local idle = guide("DisplayItem")
		idle.Corners = true
		return idle
	elseif step == 6 then
		return trainGuide(ctx) -- L-893 : jamais la ventouse au-dessus du tapis (la carte : COLLECT MORE CASH seulement)
	elseif step == 7 then
		return buyGuide(ctx)
	end
	-- Étapes sautées (8 à 14) ou message de fin d'avant : rien de neuf, la ligne reste vide.
	local none = guide("")
	none.Text = ""
	none.Gestures = false
	return none
end

-- L-893 (Features.TutorialV4Marks éteint) : une seule flèche (celle du bord, tant que la cible n'est pas à l'écran) : ni coins
-- sur la cible, ni Steps (le repli à l'écran des chevrons au sol, éteints eux aussi).
local function unmarked(g: Guide, ctx: Context): Guide
	if ctx.marks then
		return g
	end
	g.Corners = false
	g.Pulse = false
	g.Goal = false -- L-893 : la somme reste en sous-ligne de la consigne (« $60 / $110 »), sans carte
	if g.Demo == "Steps" then
		g.Demo = nil
	end
	return g
end

-- Consignes où le geste est de marcher (l'aide montre des pas) ; les autres : appui, clic (main, curseur).
local WALK: { [string]: boolean } = {
	GoToStore = true, GetCloser = true, GoInside = true, FindOpenStore = true, GoToBox = true, OutOfLight = true,
	TakeItem = true, RunToSafety = true, GoToShop = true, DisplayItem = true, StepOnPad = true, StepOnTreadmill = true,
	BackOnTreadmill = true, GoToToolShop = true, StealAnother = true,
}

-- La consigne unique, avec l'aide graduée (section 14 V2) : niveau 1, le geste est démontré s'il ne l'était pas encore (des
-- pas pour une consigne de marche, sinon la main ou le curseur ; jamais la carte d'une boutique, que Focus montre déjà) ;
-- revalidation : la cible pulse. Rien pendant une attente imposée (Gestures faux).
function TutorialV4.Resolve(ctx: Context): Guide
	local g = resolve(ctx)
	if not g.Gestures or g.Text == "" then
		return unmarked(g, ctx)
	end
	if (ctx.aid or 0) >= 1 and g.Demo == nil and g.Gui ~= "Buy" then
		g.Demo = if WALK[g.Key] then "Steps" else demoFor(ctx.input, false)
	end
	if ctx.revalidate then
		g.Revalidate = true
		g.Pulse = g.Pulse or g.Corners
	end
	return unmarked(g, ctx)
end

------------------------------------------------------------------------------
-- L-883 : mouvements (temps en s, valeurs de Config/Tutorial.V4)
------------------------------------------------------------------------------

-- Main qui tape (Hand, Cursor) : (enfoncement en px, échelle, contact) à l'instant t de la boucle. Contact : HandClick à la
-- place de la main, s'il est livré. Souris (Keyboard) : TapDepthMouse px, sinon TapDepthTouch.
function TutorialV4.Tap(t: number, input: Input): (number, number, boolean)
	local depth = if input == "Keyboard" then V4.TapDepthMouse else V4.TapDepthTouch
	local loop = V4.TapRest + V4.TapDown + V4.TapContact + V4.TapBack
	local phase = t % loop
	local function at(share: number): (number, number)
		return depth * share, 1 + (V4.TapScale - 1) * share
	end
	if phase < V4.TapRest then
		return 0, 1, false
	end
	phase -= V4.TapRest
	if phase < V4.TapDown then
		local d, s = at(phase / V4.TapDown)
		return d, s, false
	end
	phase -= V4.TapDown
	if phase < V4.TapContact then
		local d, s = at(1)
		return d, s, true
	end
	phase -= V4.TapContact
	local d, s = at(1 - math.min(1, phase / V4.TapBack))
	return d, s, false
end

-- Transparence de la main depuis l'appui sur la caisse : elle s'efface en HoldHandFade s.
function TutorialV4.HoldHand(since: number): number
	return math.clamp(since / V4.HoldHandFade, 0, 1)
end

-- Remplissage montré de l'anneau (0 à 1) : la progression du maintien ; relâché (releasedSince s, depuis fromProgress) : le
-- retour à zéro en RingReset s. Jamais rempli sans appui.
function TutorialV4.RingShown(progress: number?, releasedSince: number?, fromProgress: number?): number
	if progress ~= nil then
		return math.clamp(progress, 0, 1)
	end
	if releasedSince ~= nil and fromProgress ~= nil and releasedSince < V4.RingReset then
		return math.clamp(fromProgress, 0, 1) * (1 - releasedSince / V4.RingReset)
	end
	return 0
end

-- Anneau rempli de midi dans le sens horaire jusqu'à progress (0 à 1), en deux moitiés (droite : 0 à 50 %, gauche : 50 à
-- 100 %), chacune une copie de l'image découpée par sa moitié, masquée par un UIGradient en marche nette (transparent sur la
-- première moitié de son axe) : rotation du dégradé de chaque moitié, en degrés (axe tourné dans le sens horaire de l'écran).
function TutorialV4.RingRotations(progress: number): (number, number)
	local angle = math.clamp(progress, 0, 1) * 360
	local right = math.clamp(angle, 0, 180)
	local left = math.clamp(angle, 180, 360)
	return right + 180, left + 180
end

-- L-893 (v5.1) : consignes de déplacement (images 01, 03, 06, 07, 11, 13, 20, 21, 22, 29 du déroulé), les seules avec la
-- ligne au sol et la flèche rouge ; arrivé (frapper, ouvrir, prendre, attendre…) : aucune flèche.
local MOVES: { [string]: boolean } = {
	GoToStore = true, GetCloser = true, GoInside = true, FindOpenStore = true, GoToBox = true, OutOfLight = true,
	RunToSafety = true, GoToShop = true, DisplayItem = true, StepOnPad = true, StepOnTreadmill = true, BackOnTreadmill = true,
	GoToToolShop = true, StealAnother = true,
}
function TutorialV4.Moves(key: string): boolean
	return MOVES[key] == true
end

-- L-1037 (Features.TutoNoJump) : la consigne `key` envoie-t-elle ailleurs que sur le tapis (avancer en fait alors descendre) ?
-- Non : le tapis lui-même, et les messages qui ne demandent pas de bouger.
local STAYS: { [string]: boolean } = {
	StepOnTreadmill = true, StayOnTreadmill = true, BackOnTreadmill = true, AfterTrain = true, AfterNightTrain = true,
	AfterTell1 = true, AfterTell2 = true, BatTip = true, [""] = true,
}
function TutorialV4.LeavesTreadmill(key: string): boolean
	return STAYS[key] ~= true
end

-- L-893 (v5.1, a) : la flèche rouge sur la cible à l'écran : cx (centre en x), top et bottom (bords haut et bas) en px de
-- l'écran (w, h). Centre du bord haut, pointe vers le bas, au-dessus du bord ; bord trop haut (sous la consigne) : dans le
-- rectangle, sous le bord. Rend (parts de l'écran, direction 90° = vers le bas, 0 = vers la droite, sens horaire) ; nil si
-- la cible n'est pas à l'écran (EdgePoint s'en charge).
function TutorialV4.TargetArrow(cx: number, top: number, bottom: number, w: number, h: number): (number?, number?, number?)
	if w <= 0 or h <= 0 or cx < 0 or cx > w or bottom < 0 or top > h then
		return nil, nil, nil
	end
	local edge = math.max(0, top) / h
	local y = edge - V4.ArrowLift
	if y < V4.ArrowTop then
		y = edge + V4.ArrowInside
	end
	local x, safeY = TutorialV4.SafePosition(cx / w, y)
	return x, safeY, 90
end

export type PathMark = { x: number, y: number, size: number, angle: number }

-- L-893 (v5.1, c) : la ligne au sol, du pied du joueur (x0, y0) à la cible (x1, y1), en px de l'écran de hauteur h : une marque
-- toutes les PathStep × h en partant de PathEndGap × h avant la cible, PathCount au plus, jamais derrière le pied ; largeur
-- (size, px) de PathFar × h près de la cible à PathNear × h près du joueur ; angle : direction joueur → cible (degrés,
-- 0 = vers la droite, sens horaire). Liste vide : trop court.
function TutorialV4.PathMarks(x0: number, y0: number, x1: number, y1: number, h: number): { PathMark }
	local marks: { PathMark } = {}
	local dx, dy = x1 - x0, y1 - y0
	local length = math.sqrt(dx * dx + dy * dy)
	local step, gap = V4.PathStep * h, V4.PathEndGap * h
	if h <= 0 or length < gap + step * 0.5 then
		return marks
	end
	local ux, uy = dx / length, dy / length
	local angle = math.deg(math.atan2(dy, dx))
	for index = 1, V4.PathCount do
		local back = gap + step * (index - 1) -- px avant la cible
		if back > length then
			break
		end
		local share = back / length -- 0 près de la cible, 1 au pied
		local size = (V4.PathFar + (V4.PathNear - V4.PathFar) * share) * h
		table.insert(marks, { x = x1 - ux * back, y = y1 - uy * back, size = size, angle = angle })
	end
	return marks
end

-- Changement de consigne, `since` s après : l'ancienne s'efface (TextOut), puis la nouvelle apparaît (TextIn) ; transparence
-- du texte montré.
function TutorialV4.TextPhase(since: number): ("old" | "new", number)
	if since < V4.TextOut then
		return "old", math.clamp(since / V4.TextOut, 0, 1)
	end
	local inside = since - V4.TextOut
	if inside < V4.TextIn then
		return "new", 1 - inside / V4.TextIn
	end
	return "new", 0
end

-- Cadenas qui s'ouvre, `since` s après la fin de l'antivol : (transparence du cadenas fermé, de LockOpen, montré). Fondu
-- en LockOpenTurn s, puis le vert tient LockOpenHold s.
function TutorialV4.LockOpen(since: number): (number, number, boolean)
	if since < 0 then
		return 0, 1, true
	end
	if since < V4.LockOpenTurn then
		local share = since / V4.LockOpenTurn
		return share, 1 - share, true
	end
	if since < V4.LockOpenTurn + V4.LockOpenHold then
		return 1, 0, true
	end
	return 1, 0, false
end

function TutorialV4.AidNew(now: number): AidState
	return { mark = "", since = now, missKey = nil, misses = 0, checks = 0 }
end

-- Aide graduée (section 14 V2). mark : signature du progrès réel (elle change : tout est réarmé) ; suspended : chargement,
-- animation, nuit ou attente imposée (le temps ne compte pas, rien n'est montré) ; near : près de la cible (ou un élément
-- d'écran visé) ; miss : une erreur constatée à cette passe (motif court), sinon nil.
function TutorialV4.AidStep(state: AidState, now: number, mark: string, suspended: boolean, near: boolean, miss: string?): (number, boolean)
	if mark ~= state.mark then
		state.mark = mark
		state.since = now
		state.missKey = nil
		state.misses = 0
		state.checks = 0
	end
	if suspended then
		state.since = now
		return 0, false
	end
	if miss ~= nil then
		if miss == state.missKey then
			state.misses += 1
		else
			state.missKey = miss
			state.misses = 1
		end
	end
	local idle = now - state.since
	local revalidate = false
	if idle >= V4.IdleRevalidate * (state.checks + 1) then
		state.checks += 1
		revalidate = true
	end
	local level = if state.misses >= V4.MissRepeat or (near and idle >= V4.IdleAid) or state.checks > 0 then 1 else 0
	return level, revalidate
end

-- Section 09 V2 (GET OUT OF THE LIGHT) : le point au sol hors lumière le plus proche de (x, z), sur les cercles
-- V4.ShelterRadii (V4.ShelterDirections directions chacun, en partant de +X) : lit(x, z) dit s'il est éclairé, allowed(x, z)
-- s'il est atteignable (dans le magasin, place pour se tenir, chemin libre). nil : aucun point fiable.
function TutorialV4.Shelter(x: number, z: number, lit: (number, number) -> boolean, allowed: (number, number) -> boolean): (number?, number?)
	local count = math.max(1, V4.ShelterDirections)
	for _, radius in V4.ShelterRadii do
		for index = 0, count - 1 do
			local angle = index * 2 * math.pi / count
			local px, pz = x + math.cos(angle) * radius, z + math.sin(angle) * radius
			if not lit(px, pz) and allowed(px, pz) then
				return px, pz
			end
		end
	end
	return nil, nil
end

return TutorialV4

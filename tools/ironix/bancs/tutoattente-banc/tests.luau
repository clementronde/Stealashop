-- Banc tutoattente : scénarios (voir run.sh ; faux Roblox : début de tutoreward2212-banc/tests.luau). SOURCES, PASS, VERBOSE et
-- TRACE posés par run.sh. Attendus écrits à la main, d'après docs/claude/notes/2026-12-24_tuto_attente_code.md et L-1040.
local OFF, COURT = PASS == "off", PASS == "court"
local HOME, STREET, TREAD = vec(500, 0, 0), vec(0, 0, 0), vec(520, 0, 0)
local C = "client/Controllers/"

-- Les écrans de la place DEV v2960 (relevés en Edit le 24/12). opts.avant : ceux de la PROD d'avant (ni cadenas, ni UI_Explain,
-- SubLabel sans RichText).
local function objectiveScreen(opts)
	local screen = el("ScreenGui", "UI_TutorialObjective", { Enabled = false })
	local base = screen:Add(el("Frame", "Root"))
	base:Add(el("TextLabel", "ObjectiveLabel", { Position = dim(0.5, 0, 0.13, 0), TextBounds = Vector2.new(300, 34) }))
	base:Add(el("TextLabel", "SubLabel", { RichText = not opts.avant, Visible = false }))
	base:Add(el("ImageLabel", "CheckIcon", { Image = "rbxassetid://109112540374717", Visible = false }))
	base:Add(el("TextLabel", "ObjectiveBonus", { Visible = false, TextColor3 = { ToHex = function() return "8DFF2A" end } }))
	local bar = base:Add(el("Frame", "ProgressBar", { Visible = false, AnchorPoint = Vector2.new(0.5, 0), Position = dim(0.5, 0, 0.1395, 20), Size = dim(0.36, 0, 0.045, 0) }))
	bar:Add(el("Frame", "Fill", { Size = dim(0, 0, 1, 0) }))
	if not opts.avant then
		bar:Add(el("ImageLabel", "LockOpenIcon", { Visible = false }))
		bar:Add(el("ImageLabel", "LockIcon", { Visible = opts.cadenasOublie == true }))
	end
	return screen
end

local function game1(opts)
	opts = opts or {}
	local player = new("Player", "Local", { UserId = 1 })
	local gui = player:Add(new("PlayerGui", "PlayerGui"))
	local function perso()
		local character = new("Model", "Character")
		character:Add(new("Part", "HumanoidRootPart", { Position = HOME }))
		character:Add(new("Humanoid", "Humanoid", { Health = 100, MoveDirection = vec() }))
		player.Character = character
		return character
	end
	perso()
	if not opts.repli then gui:Add(objectiveScreen(opts)) end
	local gesture = gui:Add(el("ScreenGui", "UI_TutorialGesture", { Enabled = false }))
	local groot = gesture:Add(el("Frame", "Root"))
	for _, name in { "Hand", "Cursor", "HoldRing", "Steps" } do groot:Add(el("ImageLabel", name, { Visible = false })) end
	gui:Add(el("ScreenGui", "UI_HUD"))
	gui:Add(el("ScreenGui", "UI_Hotbar"))
	local menu = gui:Add(el("ScreenGui", "UI_Upgrades", { Enabled = false, Attributes = { ScreenGroup = "Menu" } }))
	local toast = gui:Add(el("ScreenGui", "UI_Toast", { Enabled = false }))
	local stack = toast:Add(el("Frame", "Stack"))
	stack:Add(el("TextLabel", "Template", { Visible = false }))
	local explain = nil
	if not opts.avant then
		explain = gui:Add(el("ScreenGui", "UI_Explain", { Enabled = false }))
		explain:Add(el("Frame", "Card", { Position = dim(0.5, 0, 0.74, 0) })):Add(el("TextLabel", "Message", { RichText = opts.messageNu ~= true }))
	end
	local plot = new("Model", "Plot_1", { Attributes = { OwnerUserId = 1 } })
	plot:Add(new("Part", "Bounds", { CFrame = CFrame.new(HOME), Size = vec(40, 20, 40), Position = HOME }))

	local workspaceObj = new("Workspace", "Workspace")
	workspaceObj.GetServerTimeNow = function() return clock + 7000 end -- l'heure du serveur n'est pas os.clock
	workspaceObj:Add(plot)
	local beat = signal()
	local tweens = {}
	local s = { tuto = { Step = 0 }, floor = {}, sounds = {}, pops = {}, net = signal(), ready = true }
	local prompts = { PromptShown = signal(), PromptHidden = signal(), PromptButtonHoldBegan = signal(), PromptButtonHoldEnded = signal(), PromptTriggered = signal() }
	local w = world(DEV_GAME, player, {
		[C .. "TutorialController"] = { GetState = function() return s.tuto end, SetGuiTarget = function() end, SetGuideKey = function() end },
		[C .. "InventoryController"] = { GetState = function() return {} end, GetInventory = function() return { Items = {} } end },
		["shared/Net/Net"] = { Client = { Notify = s.net, TrainLeave = { Fire = function() end } } },
		["shared/LoadingGate"] = { IsDone = function() return s.ready end },
	}, {
		Workspace = workspaceObj,
		CollectionService = { GetTagged = function(_, tag) return if tag == "PlayerPlot" then { plot } elseif tag == "FloorItem" then s.floor else {} end },
		GuiService = { ReducedMotionEnabled = opts.reduced == true, GetGuiInset = function() return vec() end },
		UserInputService = { PreferredInput = Enum.PreferredInput.Touch, InputBegan = signal(), InputEnded = signal(), InputChanged = signal(), TouchTap = signal(), WindowFocusReleased = signal() },
		ProximityPromptService = prompts,
		RunService = { Heartbeat = beat, RenderStepped = beat, IsStudio = function() return false end, IsClient = function() return true end, IsServer = function() return false end },
		TweenService = {
			GetValue = function(_, u, style, direction) return ease(u, style, direction) end,
			Create = function(_, object, info, goals)
				local tween = { Completed = signal() }
				function tween:Play()
					local from = {}
					for k in goals do from[k] = object[k] end
					tweens[tween] = { at = clock, info = info, goals = goals, from = from, object = object }
				end
				function tween:Cancel()
					if tweens[tween] then tweens[tween] = nil tween.Completed:Fire(Enum.PlaybackState.Cancelled) end
				end
				return tween
			end,
		},
	})
	local hudMask = w.req(C .. "UI/HudMask")
	local motion = w.req(C .. "UI/Motion")
	motion.SetSoundPlayer(function(name)
		if name == "UI_Tuto_Unlock" or name == "UI_Tuto_Check" then return false end -- absents de la place (24/12)
		table.insert(s.sounds, name)
		return true
	end)
	local pop = motion.Pop
	motion.Pop = function(object, from, info)
		table.insert(s.pops, { name = object.Name, from = from, time = info.Time, visible = object.Visible })
		pop(object, from, info)
	end
	local notify = w.req(C .. "NotifyController")
	local controller = w.req(C .. "TutorialV4Controller")
	controller.Start()
	notify.Start()
	local t = { w = w, s = s, gui = gui, player = player, menu = menu, hudMask = hudMask, notify = notify, controller = controller, panel = w.req(C .. "UI/PanelFocus"), perso = perso, texts = {}, subs = {}, cards = {}, toasts = {}, both = false, checks = {}, trace = {} }
	local last = { text = "", sub = "", card = "", check = false }
	local function objective() return gui:FindFirstChild(if opts.repli then "TutorialObjectiveV0" else "UI_TutorialObjective") end
	function t.el(name)
		local screen = objective()
		return if screen then screen:FindFirstChild(name, true) else nil
	end
	function t.seen(name) -- montré à l'écran, lui et ses parents
		local object, screen = t.el(name), objective()
		while object and object ~= screen do
			if not object.Visible then return false end
			object = object.Parent
		end
		return object ~= nil and screen.Enabled
	end
	function t.text() return if t.seen("ObjectiveLabel") then t.el("ObjectiveLabel").Text else "" end
	function t.sub() return if t.seen("SubLabel") then t.el("SubLabel").Text else "" end
	function t.fill() return t.el("Fill").Size.X.Scale end
	function t.card() return if explain and explain.Enabled and explain:FindFirstChild("Card").Visible then explain:FindFirstChild("Message", true).Text else "" end
	function t.lit() -- messages du bas à l'écran
		local list = {}
		for _, copy in stack:GetChildren() do
			if copy.Name ~= "Template" and copy.Visible and toast.Enabled and copy.TextTransparency < 1 then table.insert(list, copy.Text) end
		end
		return list
	end
	function t.image()
		clock += 0.05
		for tween, run in table.clone(tweens) do
			if tweens[tween] ~= run then continue end
			local u = math.min((clock - run.at) / run.info.Time, 1)
			for k, goal in run.goals do run.object[k] = run.from[k] + (goal - run.from[k]) * u end
			if u >= 1 then
				tweens[tween] = nil
				tween.Completed:Fire(Enum.PlaybackState.Completed)
			end
		end
		for i = #w.delayed, 1, -1 do
			local d = w.delayed[i]
			if clock >= d.at then
				table.remove(w.delayed, i)
				d.fn(table.unpack(d.args))
			end
		end
		if t.serveur then t.serveur() end
		beat:Fire(0.05)
		local text, sub, card, tick = t.text(), t.sub(), t.card(), t.seen("CheckIcon")
		if text ~= last.text and text ~= "" then table.insert(t.texts, text) end
		if sub ~= last.sub and sub ~= "" then table.insert(t.subs, sub) end
		if card ~= last.card and card ~= "" then table.insert(t.cards, card) end
		if tick and not last.check then table.insert(t.checks, text) end
		last.text, last.sub, last.card, last.check = text, sub, card, tick
		for _, message in t.lit() do
			if t.toasts[#t.toasts] ~= message then table.insert(t.toasts, message) end
			if card ~= "" then t.both = true end
		end
		if TRACE then
			local bar = t.el("ProgressBar")
			local line = `{text}|{sub}|{tick}|{if bar and t.seen("ProgressBar") then string.format("%.4f", t.fill()) else "-"}|{t.seen("LockIcon")}|{t.seen("LockOpenIcon")}|{card}|{table.concat(t.lit(), "+")}|{#s.sounds}|{#s.pops}|{#hudMask.GetHidden()}`
			if t.trace[#t.trace] ~= line then
				table.insert(t.trace, line)
				print(`TRACE {string.format("%.2f", clock - 1000)} {line}`)
			end
		end
	end
	function t.play(seconds)
		for _ = 1, math.floor(seconds / 0.05 + 0.5) do t.image() end
		return t
	end
	function t.go(step, hint, target, have, need)
		player.Attributes.TutorialStep = step
		s.tuto = { Step = step, Hint = hint, Target = target, Have = have, Need = need }
	end
	-- L'objet posé au sol, antivol fini dans `left` s ; et le serveur : ses contrôles toutes les 0,5 s (Tutorial.Tick), reste arrondi
	-- à la seconde du dessus, Need = 5 (Tutorial.AntiTheftDelay), « TakeUnlocked » au premier contrôle après la fin (`retard` s de plus).
	function t.pose(left, retard)
		local item = new("Model", "ITM_Test", { Attributes = { OwnerUserId = 1, UnlockAt = clock + 7000 + left } })
		item.GetPivot = function() return { Position = HOME } end
		s.floor = { item }
		t.item, t.fin = item, clock + left
		local tick = 0
		t.serveur = function()
			if clock < tick then return end
			tick = clock + 0.5
			local reste = item.Attributes.UnlockAt - clock - 7000
			if reste + (retard or 0) > 0 then
				t.go(5, "WaitUnlock", HOME, math.max(0, math.ceil(reste)), 5)
			else
				t.go(5, "TakeUnlocked", HOME)
			end
		end
		return t
	end
	function t.libre(step, hint, target, have, need) t.serveur = nil t.go(step, hint, target, have, need) return t end
	function t.sans(what)
		local erreur = nil
		for _, line in w.warns do
			if string.find(line, "[NewZoneItems]", 1, true) == nil and not (opts.repli and string.find(line, "[Contrat] Replis", 1, true)) then erreur = erreur or line end -- dits par le faux arbre (attributs) et par le repli
		end
		check(erreur == nil, `{what} : aucune erreur ({erreur})`)
		for _, list in { t.texts, t.subs, t.cards, t.toasts } do
			for _, text in list do
				if string.find(text, "<", 1, true) and (opts.avant or OFF or opts.repli or opts.messageNu) then check(false, `{what} : balise visible ({text})`) end
			end
		end
	end
	return t
end
local function liste(got, want, what) eq(table.concat(got, " | "), table.concat(want, " | "), what) end
-- Le début : PLACE IT ON THE FLOOR à l'écran, puis l'objet posé.
local function debut(opts, left, retard)
	local t = game1(opts)
	t.go(4, "PlaceFloorItem", HOME)
	t.play(1)
	t.texts, t.subs, t.checks = {}, {}, {}
	t.s.sounds, t.s.pops = {}, {}
	return t.pose(left, retard)
end
local PLACE, ANTIVOL, TAKE = "PLACE IT ON THE FLOOR", "UNLOCKED!", if COURT then "DISPLAY YOUR ITEM" else "TAKE YOUR ITEM"
-- Ce que le joueur lit pendant l'attente : la consigne, ou la petite ligne dans le tuto à 8 consignes.
local function lu(t) return if COURT then t.sub() else t.text() end
local function compte(n) return if COURT then `UNLOCKS IN {n}s` elseif n == 1 then "WAIT 1 SECOND" else `WAIT {n} SECONDS` end

-- L'attente entière : à chaque image, la barre dit le temps passé (`depart` : part déjà faite à la 1re image, `duree` : s de 0 à 1).
-- Plus de 5 s : la durée est le plus long reste vu, à la première passe (0,1 s au plus après la pose).
local function attente(t, left, depart, duree, what)
	local ecart, bond, avant, cadenas, ouvert, coche = 0, 0, nil, true, false, false
	local n = math.floor(left / 0.05 + 0.5)
	for i = 1, n - 1 do
		t.image()
		local voulu = depart + i * 0.05 / duree
		if i > 2 then -- deux images : le temps d'une passe (0,1 s)
			ecart = math.max(ecart, math.abs(t.fill() - voulu))
			if avant then bond = math.max(bond, t.fill() - avant, if t.fill() < avant then 1 else 0) end
			avant = t.fill()
			cadenas = cadenas and t.seen("ProgressBar") and t.seen("LockIcon")
			ouvert = ouvert or t.seen("LockOpenIcon")
		end
	end
	near(ecart, 0, if duree == 5 then 0.0005 else 0.1 / duree, `{what} : la barre suit le temps, à chaque image`)
	near(bond, 0.05 / duree, 0.0005, `{what} : jamais de bond ni de recul (plus grand pas par image)`)
	check(cadenas, `{what} : barre et cadenas fermé du début à la fin`)
	check(not ouvert, `{what} : cadenas ouvert jamais avant la fin`)
end
-- La fin : « UNLOCKED! », barre pleine, cadenas ouvert, pendant `duree` s, sans coche ; puis TAKE YOUR ITEM sans barre.
local function fin(t, duree, what)
	local temps, vide, coches = 0, 0, #t.checks
	while lu(t) ~= ANTIVOL and temps < 0.3 do t.image() temps += 0.05 end
	check(temps <= 0.16, `{what} : « UNLOCKED! » dès la fin de l'antivol ({temps} s)`)
	temps = 0
	while lu(t) == ANTIVOL and temps < 5 do
		if not (t.fill() == 1 and t.seen("ProgressBar") and t.seen("LockOpenIcon") and not t.seen("LockIcon")) then vide += 1 end
		t.image()
		temps += 0.05
	end
	near(temps, duree, 0.16, `{what} : « UNLOCKED! » à l'écran (s)`)
	check(vide <= 2, `{what} : barre pleine et cadenas ouvert jusqu'à ce que le texte s'efface (0,06 s ; {vide} images sans)`)
	t.play(0.1)
	eq(t.text(), TAKE, `{what} : puis la consigne suivante`)
	check(not t.seen("ProgressBar") and not t.seen("LockOpenIcon") and not t.seen("LockIcon"), `{what} : barre et cadenas partis`)
	t.play(1)
	eq(#t.checks, coches, `{what} : pas de coche au passage`)
end

------------------------------------------------------------------------------ interrupteur coupé : comme avant
if OFF then
	for _, avant in { false, true } do
		local nom = if avant then "coupé, écrans d'avant" else "coupé"
		local t = debut({ avant = avant }, 5)
		local barre, cadenas = false, false
		for _ = 1, 130 do
			t.image()
			barre = barre or t.seen("ProgressBar")
			cadenas = cadenas or t.seen("LockIcon") or t.seen("LockOpenIcon")
		end
		liste(t.texts, { compte(5), compte(4), compte(3), compte(2), compte(1), TAKE }, `{nom} : textes de l'attente`)
		check(not barre and not cadenas, `{nom} : ni barre ni cadenas`)
		liste(t.checks, { PLACE, compte(1) }, `{nom} : la coche passe comme avant`)
		liste(t.s.sounds, { "UI_Click" }, `{nom} : le tic à la fin de l'antivol (celui de la pose : TutorialController)`)
		t.libre(6, nil, TREAD, 0, 5).play(1)
		eq(t.sub(), "SPEED HELPS YOU ESCAPE", `{nom} : petite ligne du tapis`)
		t.player.Attributes.TrainingMachine = "Treadmill"
		t.libre(6, nil, TREAD, 2, 5).play(1)
		near(t.fill(), 0.4, 1e-6, `{nom} : barre du tapis`)
		t.player.Attributes.TrainingMachine = nil
		t.libre(7, nil, vec(400, 0, 0)).play(1)
		eq(t.sub(), "BREAKS WINDOWS FASTER", `{nom} : petite ligne de la boutique d'armes`)
		t.libre(10, "TutorialGift").play(2)
		eq(t.sub(), "<font color=\"#8DFF2A\">+$6,250/s</font>\nUNLOCKS IN 3 MIN", `{nom} : message du cadeau sur deux lignes`)
		t.subs = {}
		t.libre(0)
		t.player.Attributes.TutorialBatTip = true
		t.player.Character:Add(new("Tool", "TOOL_Bat", { Attributes = { BatTool = true } }))
		t.play(3)
		eq(t.text(), "BAT: FOR HITTING PLAYERS", `{nom} : la batte, consigne`)
		eq(t.sub(), "SAFE ZONE: ONLY TO DEFEND YOUR SHOP", `{nom} : la batte, sous-ligne`)
		t.play(4)
		eq(t.text(), "", `{nom} : partie après 6 s`)
		t.s.net:Fire("Use your tool to break windows!", "Warning")
		t.play(0.3)
		liste(t.lit(), { "Use your tool to break windows!" }, `{nom} : la vitrine, petit message du bas`)
		liste(t.cards, {}, `{nom} : UI_Explain jamais allumé`)
		t.sans(nom)
	end
	print(`{checks} vérification(s), {fails} échec(s)`)
	return
end

------------------------------------------------------------------------------ 1. l'attente entière
do
	local t = debut(nil, 5)
	attente(t, 5, 0, 5, "5 s")
	fin(t, 0.5, "5 s")
	if COURT then
		liste(t.texts, { "DISPLAY YOUR ITEM" }, "5 s : la consigne ne change jamais")
		liste(t.subs, { compte(5), compte(4), compte(3), compte(2), compte(1), ANTIVOL }, "5 s : la petite ligne")
	else
		liste(t.texts, { compte(5), compte(4), compte(3), compte(2), compte(1), ANTIVOL, TAKE }, "5 s : les consignes")
	end
	liste(t.checks, { PLACE }, "5 s : une seule coche, celle de la pose")
	liste(t.s.sounds, {}, "5 s : aucun son du tuto à « UNLOCKED! », UI_Success du jeu suffit (Clément 25/12 ; UnboxController)")
	eq(#t.s.pops, 1, "5 s : la barre apparaît une fois")
	local pop = t.s.pops[1] or {}
	check(pop.name == "ProgressBar" and pop.from == 0.6 and pop.visible, `5 s : Motion.Pop de la barre depuis 0,6 ({pop.name}, {pop.from})`)
	local bar = t.el("ProgressBar")
	check(bar.AnchorPoint.Y == 0 and bar.Position.Y.Scale == 0.1395 and bar.Position.Y.Offset == 20 and bar:FindFirstChildOfClass("UIScale") == nil, "5 s : la barre revient exactement où Clément l'a posée")
	t.libre(5, "DisplayUnlocked", HOME).play(1)
	eq(t.text(), "DISPLAY YOUR ITEM", "5 s : objet repris, la suite")
	liste(t.checks, if COURT then { PLACE } else { PLACE, TAKE }, "5 s : TAKE YOUR ITEM a toujours sa coche")
	t.sans("5 s")
end
do -- chaque texte dit la même chose que la barre
	local t = debut(nil, 5)
	t.play(1.2)
	eq(lu(t), compte(4), "à 1,2 s : 3,8 s restantes")
	near(t.fill(), 0.24, 0.001, "à 1,2 s : barre")
	t.play(2.9)
	eq(lu(t), compte(1), "à 4,1 s : 0,9 s restante")
	near(t.fill(), 0.82, 0.001, "à 4,1 s : barre")
end
do -- 16 s : le serveur dit toujours 5
	local t = debut(nil, 16)
	attente(t, 16, 0, 16, "16 s")
	fin(t, 0.5, "16 s")
	eq(#t.s.pops, 1, "16 s : la barre apparaît une fois")
end
do -- arrivé en retard (revenu dans la partie) : 2 s sur 5 ; 12 s d'une attente plus longue que 5
	local t = game1().pose(2)
	attente(t, 2, 0.6, 5, "retour à 2 s de la fin")
	fin(t, 0.5, "retour à 2 s de la fin")
	eq(#t.checks, 0, "retour : aucune coche")
	t = game1().pose(12)
	attente(t, 12, 0, 12, "retour à 12 s de la fin")
	t = game1()
	t.libre(5, "TakeUnlocked", HOME)
	t.pose(-1).play(1)
	eq(t.text(), TAKE, "retour, antivol déjà fini : la consigne")
	check(not t.seen("ProgressBar") and #t.s.pops == 0 and #t.s.sounds == 0, "retour, antivol déjà fini : ni barre, ni son")
end
do -- réapparition au milieu ; l'écran gardé (ResetOnSpawn = false, la place) ou refait
	for _, refait in { false, true } do
		local nom = if refait then "réapparition, écran refait" else "réapparition"
		local t = debut(nil, 5)
		t.play(2)
		t.player.Character = nil
		if refait then
			t.gui:FindFirstChild("UI_TutorialObjective"):Destroy()
			t.gui:Add(objectiveScreen({}))
		end
		t.play(0.5)
		t.perso()
		t.play(0.05)
		attente(t, 2.45, 0.51, 5, nom)
		fin(t, 0.5, nom)
		eq(#t.s.pops, 1, `{nom} : pas de second pop`)
		t.sans(nom)
	end
end
do -- le serveur reste maître : en retard, « UNLOCKED! » attend son indice ; en avance, il l'emporte
	local t = debut(nil, 5, 1.4)
	attente(t, 5, 0, 5, "serveur en retard")
	fin(t, 1.5, "serveur en retard")
	t = debut(nil, 5)
	t.play(3)
	t.libre(5, "TakeUnlocked", HOME)
	fin(t, 0.5, "serveur en avance")
	t = debut(nil, 5) -- ouvert plus tôt (Open now) : UnlockAt avancé
	t.play(2)
	t.item.Attributes.UnlockAt = clock + 7000 + 1
	t.play(0.15)
	near(t.fill(), 0.83, 0.011, "attente raccourcie : la barre saute au bon endroit")
	t.play(0.8)
	fin(t, 0.5, "attente raccourcie")
end
do -- il prend l'objet pendant « UNLOCKED! » : la suite tout de suite, sans coche
	local t = debut(nil, 5)
	t.play(5.15)
	eq(lu(t), ANTIVOL, "pris tout de suite : « UNLOCKED! »")
	t.libre(5, "DisplayUnlocked", HOME).play(0.25)
	eq(t.text(), "DISPLAY YOUR ITEM", "pris tout de suite : la consigne d'après")
	check(not t.seen("ProgressBar") and not t.seen("LockOpenIcon"), "pris tout de suite : barre partie")
	t.play(1)
	liste(t.checks, { PLACE }, "pris tout de suite : aucune coche de plus")
end
do -- objet volé pendant l'attente : tout part, puis un autre objet recommence de zéro
	local t = debut(nil, 5)
	t.play(3)
	t.libre(5, "StealAgain", STREET)
	t.s.floor = {}
	t.play(0.9)
	eq(t.text(), "STEAL ANOTHER ITEM", "volé : la consigne")
	check(not t.seen("ProgressBar") and not t.seen("LockIcon") and not t.seen("LockOpenIcon"), "volé : ni barre ni cadenas")
	check(table.find(if COURT then t.subs else t.texts, ANTIVOL) == nil, "volé : jamais « UNLOCKED! »")
	t.pose(5)
	attente(t, 5, 0, 5, "second objet")
	eq(#t.s.pops, 2, "second objet : la barre réapparaît")
end
do -- l'objet d'un autre joueur au même endroit ne compte pas ; ni un autre objet à soi plus loin
	local t = debut(nil, 5)
	local function pose(owner, left, x)
		local item = new("Model", "ITM_Autre", { Attributes = { OwnerUserId = owner, UnlockAt = clock + 7000 + left } })
		item.GetPivot = function() return { Position = vec(x, 0, 0) } end
		table.insert(t.s.floor, 1, item)
	end
	pose(2, 90, 500)
	pose(1, 180, 510)
	attente(t, 5, 0, 5, "plusieurs objets au sol")
end
do -- objet pas encore arrivé chez ce client : le décompte du serveur, sans barre ; mouvements réduits : pas de pop
	local t = debut(nil, 5)
	local floor = t.s.floor
	t.s.floor = {}
	t.play(1.2)
	check(not t.seen("ProgressBar") and lu(t) == compte(4), `objet pas encore là : le décompte seul ({lu(t)})`)
	t.s.floor = floor
	t.play(0.15)
	near(t.fill(), 0.27, 0.011, "objet arrivé : la barre au bon endroit")
	t.sans("objet en retard")
	t = debut({ reduced = true }, 5)
	attente(t, 5, 0, 5, "mouvements réduits")
	eq(#t.s.pops, 0, "mouvements réduits : pas de pop")
end

------------------------------------------------------------------------------ 2. le tapis et l'argent : la même barre, sans cadenas
for _, opts in { {}, { avant = true }, { cadenasOublie = true } } do
	local nom = if opts.avant then "écrans d'avant" elseif opts.cadenasOublie then "cadenas laissé visible dans la place" else "tapis et argent"
	local t = debut(opts, 5)
	t.play(7)
	t.s.pops = {}
	t.player.Attributes.TrainingMachine = "Treadmill"
	local cadenas = false
	for i, share in { 0.2, 0.4, 0.6, 0.8 } do
		t.libre(6, nil, TREAD, i, 5).play(1)
		near(t.fill(), share, 1e-6, `{nom} : tapis, {i} s sur 5`)
		check(t.seen("ProgressBar"), `{nom} : barre du tapis`)
		cadenas = cadenas or t.seen("LockIcon") or t.seen("LockOpenIcon")
	end
	eq(t.text(), "RUN ON THE TREADMILL", `{nom} : consigne du tapis`)
	-- Cantin 24/12 (« le treadmill, tu le remets comme avant ») : TutoNoJump éteint, le saut se redit une fois sur le tapis.
	eq(t.sub(), "THEN JUMP TO GET OFF", `{nom} : petite ligne du tapis`)
	t.player.Attributes.TrainingMachine = nil
	t.player.Attributes.Cash = 55
	t.libre(7, "CollectCash", HOME, 55, 110).play(2)
	eq(t.text(), if COURT then "COLLECT YOUR CASH" else "GET $110", `{nom} : consigne de l'argent`)
	eq(t.sub(), "$55 / $110", `{nom} : petite ligne de l'argent`)
	near(t.fill(), 0.5, 1e-6, `{nom} : barre de l'argent`)
	cadenas = cadenas or t.seen("LockIcon") or t.seen("LockOpenIcon")
	check(not cadenas, `{nom} : cadenas caché au tapis et à l'argent`)
	eq(#t.s.pops, 0, `{nom} : aucun pop de la barre`)
	t.libre(7, nil, vec(400, 0, 0)).play(2)
	eq(t.sub(), if opts.avant then "BREAKS WINDOWS FASTER" else "BREAKS <font color=\"#FFB82E\">WINDOWS</font> FASTER", `{nom} : petite ligne de la boutique d'armes`)
	check(not t.seen("ProgressBar"), `{nom} : plus de barre`)
	-- Le message du cadeau : une ligne dans SubLabel, puis le RichText de l'écran rendu.
	t.libre(10, "TutorialGift").play(2)
	eq(t.sub(), "<font color=\"#8DFF2A\">+$6,250/s</font> · UNLOCKS IN 3 MIN", `{nom} : message du cadeau sur une ligne`)
	t.subs = {}
	t.libre(6, nil, TREAD, 0, 5).play(1)
	eq(t.sub(), if opts.avant then "SPEED HELPS YOU ESCAPE" else "<font color=\"#E996FF\">SPEED</font> HELPS YOU ESCAPE", `{nom} : la petite ligne après le cadeau`)
	eq(t.el("SubLabel").RichText, not opts.avant, `{nom} : RichText de l'écran rendu`)
	t.sans(nom)
end
do -- écrans d'avant : l'attente marche avec leur barre, sans cadenas
	local t = debut({ avant = true }, 5)
	t.play(2.5)
	near(t.fill(), 0.5, 0.001, "écrans d'avant : la barre se remplit")
	check(t.seen("ProgressBar"), "écrans d'avant : la barre se voit")
	t.play(4)
	eq(t.text(), TAKE, "écrans d'avant : la suite")
	liste(t.checks, { PLACE }, "écrans d'avant : pas de coche au passage")
	t.sans("écrans d'avant")
	t = debut({ repli = true }, 5) -- pas d'écran du tout : le repli gris du code
	t.play(2.5)
	near(t.fill(), 0.5, 0.001, "repli gris : la barre se remplit")
	t.libre(6, nil, TREAD, 0, 5).play(1)
	eq(t.sub(), "SPEED HELPS YOU ESCAPE", "repli gris : petite ligne sans balise")
	t.sans("repli gris")
end

------------------------------------------------------------------------------ 3. UI_Explain
local BATTE = "BAT: ONLY FOR HITTING <font color=\"#FF786E\">PLAYERS!</font>"
local VITRINE = "BREAK <font color=\"#FFB82E\">WINDOWS</font> WITH YOUR TOOL!"
local MESSAGE = "Use your tool to break windows!"
local REGLE = "SAFE ZONE: ONLY TO DEFEND YOUR SHOP"
local function batte(t)
	t.player.Attributes.TutorialBatTip = true
	t.player.Character:Add(new("Tool", "TOOL_Bat", { Attributes = { BatTool = true } }))
end
do -- la batte prise en main
	local t = game1()
	t.libre(0)
	batte(t)
	t.play(0.15)
	eq(t.card(), BATTE, "batte : la phrase en grand")
	local pop = t.s.pops[1] or {}
	check(#t.s.pops == 1 and pop.name == "Card" and pop.from == 0.6, "batte : Motion.Pop de la carte")
	eq(t.sub(), REGLE, "batte : la règle de la zone safe reste dans la petite ligne")
	t.play(2.7)
	eq(t.card(), BATTE, "batte : encore là à 2,85 s")
	t.play(0.3)
	eq(t.card(), "", "batte : partie après 3 s")
	eq(t.sub(), REGLE, "batte : la règle reste 6 s")
	t.play(3)
	eq(t.sub(), "", "batte : puis plus rien")
	liste(t.texts, {}, "batte : la phrase n'est jamais écrite deux fois")
	liste(t.toasts, {}, "batte : aucun petit message du bas")
	t.play(10)
	liste(t.cards, { BATTE }, "batte : une seule fois")
	t.sans("batte")
	-- Écrans d'avant : l'explication d'avant, en entier.
	t = game1({ avant = true })
	t.libre(0)
	batte(t)
	t.play(1)
	eq(t.text(), "BAT: FOR HITTING PLAYERS", "batte, écrans d'avant : consigne")
	eq(t.sub(), REGLE, "batte, écrans d'avant : sous-ligne")
	t.sans("batte, écrans d'avant")
	-- Écran de chargement pas fini : rien dessous.
	t = game1()
	t.libre(0)
	t.s.ready = false
	batte(t)
	t.play(1)
	liste(t.cards, {}, "batte sous l'écran de chargement : rien")
end
do -- la batte sur une vitrine (message du serveur, BatService)
	local t = game1()
	t.libre(0)
	t.s.net:Fire(MESSAGE, "Warning")
	t.play(0.2)
	eq(t.card(), VITRINE, "vitrine : la phrase en grand")
	liste(t.lit(), {}, "vitrine : pas de petit message du bas")
	liste(t.s.sounds, { "UI_Deny" }, "vitrine : le son du refus reste")
	t.play(2.9)
	eq(t.card(), "", "vitrine : partie après 3 s")
	t.play(2)
	t.s.net:Fire(MESSAGE, "Warning") -- 5 s après (Bat.GlassHintInterval)
	t.play(1)
	eq(t.card(), VITRINE, "vitrine : revient au coup suivant")
	eq(#t.s.pops, 2, "vitrine : un pop chaque fois")
	t.s.net:Fire(MESSAGE, "Warning")
	t.play(2.5)
	eq(t.card(), VITRINE, "vitrine : redite pendant qu'elle est là, prolongée")
	eq(#t.s.pops, 2, "vitrine : prolongée sans nouveau pop")
	t.play(2)
	liste(t.toasts, {}, "vitrine : jamais de petit message du bas")
	local card = t.gui:FindFirstChild("UI_Explain"):FindFirstChild("Card")
	check(card.Position.Y.Scale == 0.74 and card.Visible and card:FindFirstChildOfClass("UIScale") == nil, "vitrine : la carte reste comme Clément l'a posée")
	t.sans("vitrine")
	-- Un autre message : celui qui est là repart en attente, celui qui arrive attend ; les deux reviennent, jamais avec la carte.
	t = game1()
	t.libre(0)
	t.notify.Show("Saved!", "Success")
	t.play(0.5)
	t.s.net:Fire(MESSAGE, "Warning")
	t.play(0.5)
	t.notify.Show("Quest complete!", "Success")
	t.play(2)
	eq(t.card(), VITRINE, "avec d'autres messages : la carte seule")
	liste(t.lit(), {}, "avec d'autres messages : ils attendent")
	t.play(1)
	liste(t.lit(), { "Saved!", "Quest complete!" }, "avec d'autres messages : rien de perdu")
	check(not t.both, "jamais la carte et un message du bas ensemble")
	t.sans("avec d'autres messages")
	t = game1() -- trois messages à l'écran quand la carte arrive : les trois reviennent
	t.libre(0)
	for _, text in { "One", "Two", "Three" } do t.notify.Show(text, "Success") end
	t.play(0.5)
	liste(t.lit(), { "One", "Two", "Three" }, "trois messages à l'écran")
	t.s.net:Fire(MESSAGE, "Warning")
	t.play(2.9)
	liste(t.lit(), {}, "trois messages : ils attendent la fin de la carte")
	t.play(0.3)
	liste(t.lit(), { "One", "Two", "Three" }, "trois messages : aucun perdu")
	-- Écrans d'avant, ou écran du cadeau ouvert (SetHold) : le message du bas, comme avant.
	t = game1({ avant = true })
	t.libre(0)
	t.s.net:Fire(MESSAGE, "Warning")
	t.play(0.2)
	liste(t.lit(), { MESSAGE }, "vitrine, écrans d'avant : petit message du bas")
	t.sans("vitrine, écrans d'avant")
	t = game1()
	t.libre(0)
	t.notify.SetHold(true)
	t.s.net:Fire(MESSAGE, "Warning")
	t.play(1)
	eq(t.card(), "", "messages retenus : la carte attend aussi")
	t.notify.SetHold(false)
	t.play(0.2)
	eq(t.card(), VITRINE, "messages rendus : la carte")
	t = game1({ messageNu = true })
	t.libre(0)
	t.s.net:Fire(MESSAGE, "Warning")
	t.play(0.2)
	eq(t.card(), "BREAK WINDOWS WITH YOUR TOOL!", "Message sans RichText : aucune balise")
end
do -- pendant le tuto (second vol) et sous une fenêtre : visible ; pendant une poursuite : le message du bas, que rien ne masque
	local t = game1()
	t.libre(10, "StealAnother", STREET).play(1)
	check(t.hudMask.IsActive("Tutorial"), "masque du tuto posé")
	t.s.net:Fire(MESSAGE, "Warning")
	t.play(0.5)
	eq(t.card(), VITRINE, "masque du tuto : la carte se voit")
	eq(t.text(), if COURT then "BREAK THE WINDOW" else "STEAL ANOTHER ITEM", "masque du tuto : la consigne aussi")
	t = game1()
	t.libre(0)
	t.menu.Enabled = true
	t.hudMask.Push("PanelFocus", t.panel.Spec({ t.menu }, { "UI_Upgrades" }))
	check(not t.gui:FindFirstChild("UI_HUD").Enabled, "fenêtre ouverte : le reste est caché")
	t.s.net:Fire(MESSAGE, "Warning")
	t.play(0.5)
	eq(t.card(), VITRINE, "fenêtre ouverte : la carte se voit")
	t = game1()
	t.libre(0)
	t.hudMask.Push("Chase", { KeepScreens = { "UI_Chase" } })
	t.s.net:Fire(MESSAGE, "Warning")
	t.play(0.5)
	eq(t.card(), "", "poursuite : pas de carte")
	liste(t.lit(), { MESSAGE }, "poursuite : le petit message du bas, rien de perdu")
	t = game1()
	t.libre(0)
	t.s.net:Fire(MESSAGE, "Warning")
	t.play(1)
	t.hudMask.Push("Chase", { KeepScreens = { "UI_Chase" } })
	t.play(4)
	t.hudMask.Pop("Chase")
	t.play(0.5)
	eq(t.card(), "", "poursuite pendant la carte : elle ne revient pas après")
end
print(`{checks} vérification(s), {fails} échec(s)`)

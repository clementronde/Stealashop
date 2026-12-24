-- Banc barrezone8 : scénarios (voir run.sh). Suite de l'en-tête de hud2212-banc/tests.luau (faux Roblox, check, new, dim, world, clock).
-- Modèle, attributs et largeurs de texte relevés dans la place DEV le 23/12 (Edit, lecture seule). Attendus écrits à la main :
-- docs/claude/notes/2026-12-23_valide_matin/barre_de_zone_v8.md.
local G = "client/Controllers/TreadmillGoalController"
local function near(a, b) return type(a) == "number" and math.abs(a - b) < 1e-3 end

-- Mesures simulées : `_live` calcule une propriété à la lecture (gardé par Clone).
local index = Inst.__index
Inst.__index = function(t, k)
	local live = rawget(t, "_live")
	if live and live[k] then return live[k](t) end
	return index(t, k)
end
-- Largeur en px à la taille du modèle (TextService, Montserrat Heavy, 16 et 20 px).
local WIDTH = { ["0 /"] = 20, ["1.2K /"] = 40, ["899Qa /"] = 59, ["59.9Qa /"] = 62, ["3K SPEED"] = 90, ["900Qa SPEED"] = 127, ["60Qa SPEED"] = 115 }
local function hudK(object) -- échelle du cadre au-dessus de `object`
	local node = object
	while node do
		local scale = node:FindFirstChild("NextZoneScale")
		if scale then return scale.Scale end
		node = node.Parent
	end
	return 1
end

local function modelV8()
	local bb = new("BillboardGui", "BB_TreadmillGoal", { Enabled = false, Size = dim(0, 352, 0, 107) })
	local panel = bb:Add(new("Frame", "Panel", { Visible = true, _live = { AbsoluteSize = function(t) return Vector2.new(352 * hudK(t), 107 * hudK(t)) end } }))
	local progress = panel:Add(new("Frame", "Progress", { Visible = true }))
	progress:Add(new("Frame", "Fill", { Size = dim(0.6, 0, 1, 0), Visible = true }))
	progress:Add(new("TextLabel", "Label", { Text = "", Visible = false }))
	local head = progress:Add(new("ImageLabel", "PlayerHead", { Image = "", Visible = false, Position = dim(0.5, 0, 0.0303, 0) }))
	head._heads = { MinX = 0.1886, MaxX = 0.9174 }
	head._live = { GetAttribute = function() return function(t, n) return rawget(t, "_heads")[n] end end }
	local row = panel:Add(new("Frame", "GoalRow", { Visible = true, Size = dim(0.5097, 0, 0.3084, 0) }))
	row:Add(new("UIListLayout", "UIListLayout", { _live = { AbsoluteContentSize = function(t)
		local width, n = 0, 0
		for _, kid in t.Parent.Children do
			if kid.ClassName == "TextLabel" and kid.Visible then
				width += WIDTH[kid.Text] or 60
				n += 1
			end
		end
		return Vector2.new((width + 13 * math.max(n - 1, 0)) * hudK(t) * t.Parent:FindFirstChild("RowScale").Scale, 33)
	end } }))
	row:Add(new("UIScale", "RowScale", { Scale = 1 }))
	row:Add(new("TextLabel", "Current", { Text = "", Visible = false }))
	row:Add(new("TextLabel", "Goal", { Text = "3K SPEED", Visible = true }))
	panel:Add(new("TextLabel", "Hint", { Text = "", Visible = true }))
	bb:Add(new("Frame", "BandOpen", { Visible = false }))
	local monuments = bb:Add(new("Frame", "Monuments", { Visible = true }))
	for n = 2, 12 do monuments:Add(new("ImageLabel", `Zone{n}`, { Visible = false })) end
	bb:Add(new("TextLabel", "Title", { Text = "ZONE 2" }))
	return bb
end
local function modelOld()
	local bb = new("BillboardGui", "BB_TreadmillGoal", { Enabled = false, Size = dim(0, 390, 0, 100) })
	bb:Add(new("TextLabel", "Title", { Text = "ZONE 2" }))
	bb:Add(new("Frame", "BandNext", { Visible = true }))
	bb:Add(new("Frame", "BandOpen", { Visible = false }))
	local panel = bb:Add(new("Frame", "Panel"))
	panel:Add(new("TextLabel", "Goal", { Text = "3K SPEED", Visible = false }))
	panel:Add(new("TextLabel", "Hint", { Text = "SPEED REQUIRED", Visible = true }))
	local progress = panel:Add(new("Frame", "Progress", { Visible = true }))
	progress:Add(new("Frame", "Fill", { Size = dim(0.6, 0, 1, 0) }))
	progress:Add(new("TextLabel", "Label", { Text = "9.4K / 15K" }))
	return bb
end

-- Les 12 zones, seuils de la table 2 (note 2026-12-22_calage_zones_7_a_12.md pour 7 à 12).
local SPEEDS = { 0, 3e3, 300e3, 60e6, 7e9, 900e9, 120e12, 800e12, 6e15, 60e15, 900e15, 3e18 }
local pending = {} -- demandes de portrait en cours
TASK_SPAWN = function(fn) local co = coroutine.create(fn) assert(coroutine.resume(co)) end

-- opts : flags, zones (vraies zones du dépôt si « config »), model, kind (appareil, pose L-1005 faite), banner, avant (contrôleur d'avant)
local function monde(opts)
	opts = opts or {}
	table.clear(pending)
	local player = new("Player", "Local", { UserId = 42 })
	local playerGui = player:Add(new("PlayerGui", "PlayerGui"))
	local hud = playerGui:Add(new("ScreenGui", "UI_HUD", { Enabled = true }))
	local purchase = playerGui:Add(new("ScreenGui", "UI_NextPurchase", { Enabled = true }))
	purchase:Add(new("Frame", "Banner", { Visible = false, AbsoluteSize = Vector2.new(opts.banner or 352, 84) }))
	local m = { player = player, gui = playerGui, hud = hud, calls = 0, thumbs = 0, flags = opts.flags or { NextZoneBarV8 = true, NextZoneOffMatHidden = true, TutoAfterGuide = true }, busy = false }
	local C = "client/Controllers/"
	local stubs = {
		["shared/LiveFeatures"] = { On = function(name) return m.flags[name] == true end },
		[C .. "UI/HudMask"] = { IsActive = function() m.calls += 1 return m.busy end },
		[C .. "UI/HudDevice"] = { Ready = function() return opts.kind ~= nil end, Kind = function() return opts.kind end },
	}
	if opts.zones ~= "config" then
		local zones = {}
		for i = 1, opts.count or 12 do zones[i] = { Index = i, SpeedRequired = SPEEDS[i] } end
		stubs["shared/Config/Zones"] = zones
	end
	if opts.avant then SOURCES[G .. ".luau"], opts.now = AVANT, SOURCES[G .. ".luau"] end
	local w = world(DEV_GAME, player, stubs)
	w.services.Players.GetUserThumbnailAsync = function(_, id, kind, size)
		m.thumbs += 1
		assert(id == 42 and kind == "ThumbnailType.HeadShot" and size == "ThumbnailSize.Size150x150", "portrait : mauvais appel")
		table.insert(pending, coroutine.running())
		local answer = coroutine.yield()
		if answer == "erreur" then error("réseau") end
		return answer.image, answer.ready
	end
	w.services.GuiService = { GetInsetArea = function() return { Min = Vector2.new(0, -58) } end }
	w.assetsUI:Add((opts.model or modelV8)())
	local controller = w.req(G)
	if opts.avant then SOURCES[G .. ".luau"] = opts.now end
	m.w = w
	function m.frame() return hud:FindFirstChild("NextZoneGoal") end
	function m.seen() local f = m.frame() return f ~= nil and f.Visible == true end
	function m.at(name) return m.frame():FindFirstChild(name, true) end
	function m.pass(speed, mat, seconds)
		clock += seconds or 0.25
		player.Attributes.ShownSpeed = speed
		player.Attributes.TrainingMachine = if mat then "Treadmill" else nil
		controller.Refresh()
	end
	function m.monuments()
		local on = {}
		for _, z in m.at("Monuments").Children do if z.Visible then table.insert(on, z.Name) end end
		return table.concat(on, ",")
	end
	return m
end
-- Le portrait répond (pcall sous Luau laisse attendre une coroutine).
local function reply(answer)
	local co = table.remove(pending, 1)
	assert(co, "aucun portrait demandé")
	assert(coroutine.resume(co, answer))
end
local FACE = { image = "rbxthumb://tete", ready = true }

------------------------------------------------------------------------------ 0. interrupteurs du dépôt et contrat
do
	local F = world(DEV_GAME, new("Player", "P"), {}).req("shared/Config/Features")
	for _, name in { "NextZoneBarV8", "NextZoneBarV8Dev", "NextZoneOffMatHidden", "NextZoneOffMatHiddenDev" } do check(F[name] == true, `Features.{name} allumé`) end
	local ui, seen = SOURCES["shared/Contract/UI.luau"], 0
	for _, path in { "Panel.Current", "Panel.GoalRow.RowScale", "Panel.Progress.PlayerHead", "Monuments" } do
		if string.find(ui, `Path = "{path}", Class = "%a+", Optional = true`) then seen += 1 end
	end
	check(seen == 4, `contrat : les 4 éléments neufs, facultatifs (reçu {seen})`)
end

------------------------------------------------------------------------------ 1. vitesse, tête, monument
do
	local m = monde()
	m.pass(1234, true)
	check(m.seen(), "sur le tapis : montrée tout de suite, sans attendre le portrait")
	check(m.at("Title").Text == "ZONE 2", `Title « ZONE 2 » (reçu {m.at("Title").Text})`)
	check(m.at("Current").Text == "1.2K /" and m.at("Current").Visible, `vitesse actuelle « 1.2K / » visible (reçu « {m.at("Current").Text} »)`)
	check(m.at("Goal").Text == "3K SPEED" and m.at("Goal").Visible, "« 3K SPEED » visible")
	check(m.at("Label").Visible == false, "Progress.Label reste caché")
	check(near(m.at("Fill").Size.X.Scale, 0.4113) and near(m.at("PlayerHead").Position.X.Scale, 0.4113), "1 234 sur 3 000 : barre et tête à 0,411")
	check(m.at("PlayerHead").Position.Y.Scale == 0.0303, "la tête garde sa hauteur")
	check(m.monuments() == "Zone2", `un seul monument, Zone2 (reçu {m.monuments()})`)
	check(m.at("PlayerHead").Visible == false and m.at("PlayerHead").Image == "", "portrait en route : pas de tête, pas d'image vide")
	check(near(m.at("RowScale").Scale, 1), "« 1.2K / 3K SPEED » : pas réduite")
	reply(FACE)
	m.pass(1500, true)
	check(m.at("PlayerHead").Visible and m.at("PlayerHead").Image == "rbxthumb://tete", "portrait arrivé : la tête se montre")
	check(near(m.at("PlayerHead").Position.X.Scale, 0.5), "la tête suit : 1 500 sur 3 000 = 0,5")
	local t = m.w.tweens
	local head, fill = t[#t], t[#t - 1]
	check(head.object.Name == "PlayerHead" and fill.object.Name == "Fill" and head.time == 0.25 and fill.time == 0.25, "tête et barre glissent ensemble, 0,25 s")
	m.pass(0, true)
	check(near(m.at("PlayerHead").Position.X.Scale, 0.1886) and m.at("Fill").Size.X.Scale == 0 and m.at("Current").Text == "0 /", "à 0 : tête à MinX (0,1886), « 0 / »")
	m.pass(2999, true)
	check(near(m.at("PlayerHead").Position.X.Scale, 0.9174) and near(m.at("Fill").Size.X.Scale, 0.9997), "à 2 999 : tête à MaxX (0,9174), barre presque pleine")
	local n = #m.w.tweens
	m.pass(2999, true)
	-- faux UDim2 sans égalité : seule la tête et la barre peuvent se réécrire, jamais autre chose
	for i = n + 1, #m.w.tweens do check(m.w.tweens[i].object.Name == "Fill" or m.w.tweens[i].object.Name == "PlayerHead", "vitesse inchangée : rien d'autre ne bouge") end
end
do -- première apparition : posée d'un coup, avant de descendre
	local m = monde()
	m.pass(1500, true)
	local glides = 0
	for _, tween in m.w.tweens do if tween.object.Name == "Fill" or tween.object.Name == "PlayerHead" then glides += 1 end end
	check(glides == 0, "première apparition : barre et tête déjà en place, aucun glissement")
end
for n = 2, 12 do -- chaque zone a son monument
	local m = monde()
	m.pass(SPEEDS[n - 1], true)
	check(m.monuments() == `Zone{n}` and m.at("Title").Text == `ZONE {n}`, `zone {n} visée : monument Zone{n} seul (reçu {m.monuments()})`)
end

------------------------------------------------------------------------------ 2. portrait : raté, pas prêt, lent
do
	local m = monde()
	m.pass(10, true)
	for _ = 1, 40 do m.pass(10, true) end
	check(m.thumbs == 1 and m.seen(), `10 s sans réponse : une seule demande, barre là (reçu {m.thumbs})`)
	reply("erreur")
	m.pass(10, true, 4.5)
	check(m.thumbs == 1 and m.at("PlayerHead").Visible == false and m.seen(), "raté : barre sans tête, pas de nouvelle demande avant 5 s")
	m.pass(10, true, 1)
	check(m.thumbs == 2, `5 s après : nouvel essai (reçu {m.thumbs})`)
	reply({ image = "rbxasset://attente", ready = false })
	m.pass(10, true, 6)
	check(m.thumbs == 2 and m.at("PlayerHead").Visible == false, "image d'attente (pas prête) : rien de montré, essai suivant après 10 s")
	m.pass(10, true, 5)
	check(m.thumbs == 3, "10 s après : troisième essai")
	for _ = 1, 8 do reply("erreur") m.pass(10, true, 61) end
	check(m.thumbs == 11, `ratés en série : un essai par minute au moins, jamais d'arrêt (reçu {m.thumbs})`)
	reply(FACE)
	m.pass(10, true)
	for _ = 1, 20 do m.pass(10, true, 30) end
	check(m.at("PlayerHead").Visible and m.thumbs == 11, "réussi : montrée, plus aucune demande")
	m.frame():Destroy() -- UI_HUD recopié (réapparition)
	m.pass(10, true)
	check(m.at("PlayerHead").Visible and m.thumbs == 11, "HUD recopié : la tête revient sans nouvelle demande")
end

------------------------------------------------------------------------------ 3. grands nombres
for _, k in { { "téléphone", "Phone", 1 }, { "PC", "Pc", 1.57 } } do
	local m = monde({ kind = k[2] })
	for _ = 1, 3 do
		m.pass(899e15, true)
		check(m.at("Current").Text == "899Qa /" and m.at("Goal").Text == "900Qa SPEED", "« 899Qa / 900Qa SPEED »")
		check(near(m.at("RowScale").Scale, 0.9016), `{k[1]}, « 899Qa / 900Qa SPEED » : 199 px dans 179,4 = 0,902 (reçu {m.at("RowScale").Scale})`)
	end
	m.pass(59.9e15, true)
	check(near(m.at("RowScale").Scale, 0.9443), `{k[1]}, « 59.9Qa / 60Qa SPEED » : 190 px = 0,944 (reçu {m.at("RowScale").Scale})`)
	m.pass(1234, true)
	check(m.at("RowScale").Scale == 1, `{k[1]}, retour à « 1.2K / 3K SPEED » : taille pleine`)
end

------------------------------------------------------------------------------ 4. arrivée
do
	local m = monde()
	m.pass(2900, true)
	reply(FACE)
	m.pass(3000, true)
	local function open(what)
		check(m.at("Title").Text == "ZONE 2" and m.at("BandOpen").Visible, `{what} : « ZONE 2 » et « OPEN! »`)
		check(not m.at("Current").Visible and not m.at("Goal").Visible, `{what} : aucune vitesse sous « OPEN! »`)
		check(m.at("PlayerHead").Visible and near(m.at("PlayerHead").Position.X.Scale, 0.9174), `{what} : tête au bout`)
		check(m.monuments() == "Zone2", `{what} : monument de la zone ouverte (reçu {m.monuments()})`)
	end
	open("arrivée")
	m.pass(3100, true, 3.5)
	open("3,5 s après")
	m.pass(3100, true, 0.75)
	check(m.at("Title").Text == "ZONE 3" and not m.at("BandOpen").Visible and m.monuments() == "Zone3", "puis la zone 3 et son monument")
	check(m.at("Current").Visible and m.at("Goal").Visible and m.at("Goal").Text == "300K SPEED" and near(m.at("PlayerHead").Position.X.Scale, 0.1886), "zone 3 : vitesses revenues, tête repartie du début")
end

------------------------------------------------------------------------------ 5. tout ouvert
do
	local m = monde({ count = 7 })
	m.pass(120e12, true)
	check(m.seen() and m.at("Title").Text == "ALL ZONES OPEN" and m.at("BandOpen").Visible, "tout ouvert, sur le tapis : montrée")
	check(m.monuments() == "" and not m.at("Current").Visible and not m.at("Progress").Visible, "tout ouvert : aucun monument, ni vitesse, ni tête")
	check(m.at("Hint").Visible and m.at("Hint").Text == "SOON", "tout ouvert : compte à rebours (« SOON » sans date)")
	m.pass(120e12, false)
	check(not m.seen(), "tout ouvert, hors du tapis : cachée")
end

------------------------------------------------------------------------------ 6. seulement sur le tapis
do
	local m = monde()
	for _ = 1, 200 do m.pass(1234, false) end
	check(not m.seen() and m.frame() == nil, "hors du tapis : rien")
	check(m.calls == 0 and m.thumbs == 0 and #m.w.tweens == 0, `hors du tapis, 50 s : ni lecture des autres écrans, ni portrait, ni glissement (reçu {m.calls}, {m.thumbs}, {#m.w.tweens})`)
	m.pass(1234, true)
	check(m.seen(), "monté sur le tapis : elle descend")
	m.pass(1234, false)
	check(not m.seen(), "descendu : elle disparaît")
	local tweens = #m.w.tweens
	for _ = 1, 40 do m.pass(1234, false) end
	check(#m.w.tweens == tweens, "cachée : plus rien ne s'anime")
	-- zone atteinte hors du tapis (bonus, trail) : annoncée, puis plus rien
	m.pass(3000, false)
	check(m.seen() and m.at("BandOpen").Visible and m.at("Title").Text == "ZONE 2", "zone atteinte hors du tapis : « OPEN! »")
	m.pass(3000, false, 3.5)
	check(m.seen(), "encore là 3,5 s après")
	m.pass(3000, false, 0.75)
	check(not m.seen(), "puis cachée, jamais la zone 3 hors du tapis")
	-- atteinte sur le tapis, puis descendu pendant l'annonce
	m.pass(299e3, true)
	m.pass(300e3, true)
	m.pass(300e3, false, 1)
	check(m.seen() and m.at("Title").Text == "ZONE 3" and m.at("BandOpen").Visible, "descendu pendant l'annonce : elle finit")
	m.pass(300e3, false, 3.5)
	check(not m.seen(), "annonce finie : cachée")
	-- atteinte pendant que le haut de l'écran sert à autre chose
	m.busy = true
	m.pass(60e6, false)
	m.pass(60e6, false, 20)
	check(not m.seen(), "écran occupé : l'arrivée attend")
	m.busy = false
	m.pass(60e6, false)
	check(m.seen() and m.at("Title").Text == "ZONE 4", "écran libre : l'arrivée est dite")
end
do -- tuto : rien, sur le tapis ou ailleurs
	for step = 1, 12 do
		local m = monde()
		m.player.Attributes.TutorialStep = step
		m.pass(10, true)
		check(not m.seen(), `tuto, étape {step}, sur le tapis : pas de barre`)
	end
end
do -- la règle « hors du tapis » seule coupée : la barre v8 reste partout, comme le 22/12
	local m = monde({ flags = { NextZoneBarV8 = true } })
	m.pass(1234, false)
	check(m.seen() and m.at("Current").Text == "1.2K /" and near(m.at("NextZoneScale").Scale, 0.7), "NextZoneOffMatHidden coupé : barre v8 en petit hors du tapis")
end
do -- 24/12 (Cantin : plus de conseil de zone 2 hors du tapis ; Clément : barre sur le tapis seulement) : même sans TutoAfterGuide
	local m = monde({ flags = { NextZoneBarV8 = true, NextZoneOffMatHidden = true } })
	m.pass(1234, false)
	check(not m.seen(), "TutoAfterGuide coupé : rien hors du tapis")
	m.pass(1234, true)
	check(m.seen() and m.at("Current").Text == "1.2K /", "TutoAfterGuide coupé : la barre sur le tapis")
end

------------------------------------------------------------------------------ 7. tailles
for _, c in { { "Phone", 1 }, { "Tablet", 1.2 }, { "Pc", 1.57 }, { "Console", 1.27 } } do
	local m = monde({ kind = c[1], banner = 608 })
	m.pass(1234, true)
	check(near(m.at("NextZoneScale").Scale, c[2]), `pose faite, {c[1]} : échelle {c[2]} (reçu {m.at("NextZoneScale").Scale})`)
	check(m.frame().Position.Y.Offset == (if c[1] == "Console" then 4 else -50), `pose faite, {c[1]} : à sa place en haut`)
	local old = monde({ kind = c[1], flags = {} })
	old.pass(1234, true)
	check(near(old.at("NextZoneScale").Scale, if c[1] == "Pc" then 1.27 else c[2]), `coupé, {c[1]} : l'échelle d'avant`)
end
for _, c in { { 608, 1.57, "PC 1920" }, { 476, 476 / 352, "PC 1366" }, { 309, 309 / 352, "téléphone 667" } } do
	local m = monde({ banner = c[1] })
	m.pass(1234, true)
	check(near(m.at("NextZoneScale").Scale, c[2]), `pose pas faite, {c[3]} : largeur du bandeau, 1,57 au plus (reçu {m.at("NextZoneScale").Scale})`)
end

------------------------------------------------------------------------------ 8. coupé, ou ancien modèle = le contrôleur d'avant
local function photo(m)
	local lines = {}
	local function walk(node, path)
		for _, k in { "Visible", "Enabled", "Text", "Image", "Scale" } do
			if type(rawget(node, k)) ~= "nil" then table.insert(lines, `{path}.{k}={tostring(rawget(node, k))}`) end
		end
		for _, k in { "Size", "Position" } do
			local v = rawget(node, k)
			if v and v.X.Scale then table.insert(lines, `{path}.{k}={v.X.Scale},{v.X.Offset},{v.Y.Scale},{v.Y.Offset}`) end
		end
		for _, c in node.Children do walk(c, `{path}/{c.Name}`) end
	end
	walk(m.gui, "")
	return table.concat(lines, "\n")
end
local PARCOURS = { { 0, false }, { 0, true }, { 1234, true }, { 2999, true }, { 3000, true }, { 3100, true, 3 }, { 3100, false, 2 }, { 300e3, false }, { 300e3, false, 5 }, { 59.9e15, true }, { 0, true }, { 4e18, true }, { 4e18, true, 5 }, { 4e18, false } }
for _, case in {
	{ "coupés, modèle v8", {}, modelV8 },
	{ "coupés, ancien modèle", {}, modelOld },
	{ "barre v8 allumée, ancien modèle", { NextZoneBarV8 = true }, modelOld },
} do
	for _, kind in { "aucune", "Phone", "Pc" } do
		local spec = { model = case[3], kind = if kind == "aucune" then nil else kind, banner = 546 }
		local a, b = monde({ model = spec.model, kind = spec.kind, banner = spec.banner, flags = case[2] }), monde({ model = spec.model, kind = spec.kind, banner = spec.banner, flags = case[2], avant = true })
		local same = 0
		for _, step in PARCOURS do
			local at = clock
			a.pass(step[1], step[2], step[3])
			clock = at
			b.pass(step[1], step[2], step[3])
			if photo(a) == photo(b) and #a.w.tweens == #b.w.tweens then same += 1 end
		end
		check(same == #PARCOURS and #photo(a) > 200, `{case[1]} (pose {kind}) : identique au contrôleur d'avant à chaque pas ({same} sur {#PARCOURS})`)
		check(a.thumbs == 0, `{case[1]} : aucun portrait demandé`)
	end
end
do -- coupé en route (LiveFeatures, sans republier) : le cadre est refait, rien de v8 ne reste
	local m = monde()
	m.pass(1234, true)
	reply(FACE)
	m.pass(1234, true)
	m.flags.NextZoneBarV8 = false
	m.pass(1234, true)
	check(m.seen() and not m.at("Current").Visible and not m.at("PlayerHead").Visible and m.monuments() == "", "coupé en route : ni vitesse, ni tête, ni monument")
	local count = 0
	for _, c in m.hud.Children do if c.Name == "NextZoneGoal" then count += 1 end end
	check(count == 1, `coupé en route : un seul cadre (reçu {count})`)
end
do -- modèle v8 à moitié : jamais d'erreur
	for _, missing in { "Monuments", "PlayerHead", "RowScale", "GoalRow", "BandOpen", "Progress", "UIListLayout" } do
		local m = monde({ model = function() local bb = modelV8() bb:FindFirstChild(missing, true):Destroy() return bb end })
		local ok, err = pcall(function() m.pass(1234, true) m.pass(3000, true) m.pass(3000, true, 5) m.pass(4e18, true) end)
		check(ok and m.seen(), `modèle sans {missing} : aucune erreur ({tostring(err)})`)
	end
end

print(`banc barrezone8 : {checks} vérification(s), {fails} échec(s)`)


-- Banc unlockv5 : scénarios (voir run.sh). Attentes en littéraux : positions et textes de la carte relevés dans le DEV v2864
-- le 23/12, note 2026-12-23_cartes_unlocked_v5.md, puissances et gains comptés à la main depuis Config (dits à chaque cas).
local ON = PASS ~= "coupe"
checks, fails = 0, 0

typeof = function(v)
	return if type(v) == "table" and rawget(v, "seq") then "ColorSequence" elseif getmetatable(v) == Inst then "Instance" else type(v)
end
local function seq(name) return { seq = name } end

-- opts.attributes (joueur), opts.old (écran d'avant), opts.without (élément retiré), opts.noGap, opts.plot (dans sa boutique)
local function cardWorld(opts)
	local player = new("Player", "Local", { UserId = 1 })
	local playerGui = player:Add(new("PlayerGui", "PlayerGui"))
	for k, v in opts.attributes do player.Attributes[k] = v end
	local gui = new("ScreenGui", "UI_NextPurchase", { AncestryChanged = signal() })
	local banner = gui:Add(new("Frame", "Banner", { Visible = false, Position = udim2(0.5, 0, -0.008, 29), AbsoluteSize = Vector2.new(352, 97) }))
	local signals = {}
	local function watched(object)
		object.GetPropertyChangedSignal = function(self, name)
			signals[self] = signals[self] or {}
			signals[self][name] = signals[self][name] or signal()
			return signals[self][name]
		end
		return object
	end
	watched(banner)
	local function label(parent, name, x, text, color)
		local l = parent:Add(new("TextLabel", name, { Text = text, Visible = true, Position = udim2(x, 0, 0.6, 0), TextBounds = Vector2.new(17.6, 20) }))
		l:Add(new("UIGradient", "UIGradient", { Color = seq(color) }))
		return watched(l)
	end
	local trail = banner:Add(new("Frame", "StyleTrail"))
	trail:Add(new("UIGradient", "UIGradient", { Color = seq("bleu") }))
	for _, k in { "StyleWeapon", "StyleUpgrade", "StyleZone" } do banner:Add(new("ImageLabel", k)) end
	banner:Add(new("ImageLabel", "Icon", { Image = "posée" }))
	label(banner, "Title", 0.28, "NEW TRAIL!", "blanc")
	label(banner, "ItemName", 0.28, "COINS", "blanc")
	local row
	if not opts.old then
		for _, id in { "Dust", "Foam" } do
			trail:SetAttribute("Back_" .. id, seq("fond " .. id))
			trail:SetAttribute("Text_" .. id, seq("texte " .. id))
		end
		row = banner:Add(new("Frame", "ValueRow", { Visible = false }))
		if not opts.noGap then row:SetAttribute("Gap", 0.01847) end
		row:SetAttribute("IconSpeed", "vitesse")
		row:SetAttribute("IconStrength", "force")
		row:Add(new("ImageLabel", "ValueIcon", { Image = "posée", Visible = true }))
		label(row, "ValueBefore", 0.366477, "×1", "blanc")
		row:Add(new("ImageLabel", "Arrow", { Visible = true, Position = udim2(0.419751, 0, 0.703125, 0), Size = udim2(0.025568, 0, 0.09375, 0) }))
		label(row, "ValueAfter", 0.463786, "×2.6", "doré")
		label(row, "ValueOnly", 0.366477, "+192/s", "doré")
		row:FindFirstChild("ValueOnly").Visible = false
		banner:Add(new("Frame", "Owned", { Visible = false }))
	end
	local buy = banner:Add(new("TextButton", "BuyButton", { Visible = true }))
	buy:Add(new("Frame", "Content")):Add(new("TextLabel", "Price", { Text = "$5.2K", Visible = true, Position = udim2(0.34, 0, 0.26, 0) }))
	banner:Add(new("TextButton", "CloseButton"))
	banner:Add(new("TextButton", "GoButton"))
	banner:Add(new("Frame", "TimerBar")):Add(new("Frame", "Fill", { Size = udim2(1, 0, 1, 0) }))
	if opts.without then banner:FindFirstChild(opts.without, true).Parent = nil end
	gui.Parent = playerGui
	local tagged = {}
	if opts.plot then
		local character = new("Model", "Moi")
		character:Add(new("Part", "HumanoidRootPart", { Position = Vector3.new(0, 0, 0) }))
		player.Character = character
		local plot = new("Model", "PLOT")
		plot:SetAttribute("OwnerUserId", 1)
		plot:Add(new("Part", "Bounds", { CFrame = { PointToObjectSpace = function(_, p) return p end }, Size = setmetatable({}, { __div = function() return { X = 10, Y = 10, Z = 10 } end }) }))
		tagged.PlayerPlot = { plot }
	end
	local clicks, fired, successes = {}, {}, 0
	local w = world({ gameId = if PASS == "prod" then 0 else DEV_GAME, player = player, tagged = tagged, edit = opts.edit, stubs = {
		["client/Controllers/UI/Motion"] = {
			Activated = function(button) clicks[button] = clicks[button] or signal() return clicks[button] end,
			Pop = function() end,
			Success = function(button) successes += 1 assert(button.Visible, "succès joué sur un bouton déjà caché") end,
		},
		["shared/Net/Net"] = { Client = { BuyItem = { Fire = function(_, id) table.insert(fired, id) end }, EquipCosmetic = { Fire = function() end } } },
		["client/Controllers/WeaponShopController"] = { OpenOn = function() return true end },
		["client/Controllers/AuraShopController"] = { OpenOn = function() return true end },
		["client/Controllers/NotifyController"] = { Show = function() end },
		["client/Controllers/ChaseController"] = { IsChased = function() return false end },
	} })
	if opts.assets then opts.assets(w.assetsUI.Parent) end
	w.req("client/Controllers/UnlockBannerController").Start()
	local function find(path) return banner:FindFirstChild(path, true) end
	return {
		w = w, player = player, banner = banner, row = row, fired = fired, find = find,
		id = function() return if banner.Visible then banner.Attributes.ItemId else nil end,
		color = function(name) return find(name):FindFirstChildOfClass("UIGradient").Color.seq end,
		-- « avant > après », la valeur seule, ou « - » (ligne cachée)
		values = function()
			if row == nil or not row.Visible then return "-" end
			local only = find("ValueOnly")
			if only.Visible then return if find("ValueBefore").Visible or find("Arrow").Visible or find("ValueAfter").Visible then "?" else only.Text end
			return if find("ValueBefore").Visible and find("Arrow").Visible and find("ValueAfter").Visible then `{find("ValueBefore").Text} > {find("ValueAfter").Text}` else "?"
		end,
		buy = function() clicks[buy]:Fire() end,
		close = function() clicks[find("CloseButton")]:Fire() end,
		fire = function(object, name) if signals[object] and signals[object][name] then signals[object][name]:Fire() end end,
		buyShown = function() return buy.Visible end,
		successes = function() return successes end,
	}
end
local function near(a, b) return math.abs(a - b) < 1e-6 end
local all
do
	local w = world({ gameId = DEV_GAME, player = new("Player", "x") })
	local ids = {}
	for _, t in w.req("shared/Config/Tools").List do table.insert(ids, t.Id) end
	all = table.concat(ids, ",")
end
local function player(over)
	local a = { Cash = 1_000, OwnedTools = "Fists", OwnedCosmetics = "", TreadmillLevel = 0, EquippedTool = "Fists" }
	for k, v in over or {} do a[k] = v end
	return a
end
local function shown(value) return if ON then value else "-" end
-- L-1042 (Clément 24/12) : titre et nom des cartes validées, dans toutes les passes.
local function texts(a, title, name, what)
	local t, n = a.find("Title").Text, a.find("ItemName").Text
	check(t == title and n == name, `{what} : « {title} » et « {name} » (reçu « {t} », « {n} »)`)
end

-- 1. Arme : 1 000 $ et les poings, la Wrench. Puissance des cartes de la boutique d'armes (AuraMerge.ToolPower) :
-- poings 1, Plunger 2 (zone 1, sans aura), Wrench 5 × 2 (aura Shine de la zone 2) = 10.
do
	local a = cardWorld({ attributes = player() })
	tick()
	check(a.id() == "Wrench", `arme : Wrench proposée (reçu {tostring(a.id())})`)
	texts(a, "NEW WEAPON!", "WRENCH", "textes de l'arme")
	check(a.values() == shown("1 > 10"), `arme : « 1 > 10 » (reçu « {a.values()} »)`)
	check(a.find("ValueIcon").Image == (if ON then "force" else "posée"), "arme : icône de la force")
	check(a.color("ItemName") == "blanc" and a.color("ValueAfter") == "doré" and a.color("StyleTrail") == "bleu", "arme : dégradés posés")
	a = cardWorld({ attributes = player({ OwnedTools = "Fists,Plunger", EquippedTool = "Plunger" }) })
	tick()
	check(a.values() == shown("2 > 10"), `arme : la Plunger portée, « 2 > 10 » (reçu « {a.values()} »)`)
end

-- 2. Trail (×2.3 pour Foam, ×2 pour Dust, Config/Cosmetics) : valeurs, couleurs, écart, puis couleurs rendues.
do
	local a = cardWorld({ attributes = player({ OwnedTools = all, EquippedTool = "MagmaHammer" }) })
	tick()
	check(a.id() == "Foam", `trail : Foam proposé (reçu {tostring(a.id())})`)
	check(a.values() == shown("×1 > ×2.3"), `trail : sans trail porté, « ×1 > ×2.3 » (reçu « {a.values()} »)`)
	check(a.find("ValueIcon").Image == (if ON then "vitesse" else "posée"), "trail : icône de la vitesse")
	check(a.color("StyleTrail") == (if ON then "fond Foam" else "bleu"), "trail : fond à sa couleur")
	check(a.color("ItemName") == (if ON then "texte Foam" else "blanc"), "trail : nom à sa couleur")
	check(a.color("ValueAfter") == (if ON then "texte Foam" else "doré") and a.color("ValueOnly") == (if ON then "texte Foam" else "doré"), "trail : nouvelle valeur à sa couleur")
	check(a.color("ValueBefore") == "blanc" and a.color("Title") == "blanc", "trail : valeur d'avant et titre gardés")
	-- Écart : 0,366477 + 17,6 / 352 + 0,01847 = 0,434947 ; + 0,025568 + 0,01847 = 0,478985.
	local arrow, after = a.find("Arrow"), a.find("ValueAfter")
	check(near(arrow.Position.X.Scale, if ON then 0.434947 else 0.419751) and near(after.Position.X.Scale, if ON then 0.478985 else 0.463786), `écart : flèche et valeur (reçu {arrow.Position.X.Scale}, {after.Position.X.Scale})`)
	check(arrow.Position.Y.Scale == 0.703125 and after.Position.Y.Scale == 0.6, "écart : hauteurs gardées")
	a.banner.AbsoluteSize = Vector2.new(704, 194)
	a.fire(a.banner, "AbsoluteSize")
	check(near(arrow.Position.X.Scale, if ON then 0.409947 else 0.419751), "écart : refait quand la carte change de taille")
	a.find("ValueBefore").TextBounds = Vector2.new(35.2, 20)
	a.fire(a.find("ValueBefore"), "TextBounds")
	check(near(arrow.Position.X.Scale, if ON then 0.434947 else 0.419751), "écart : refait quand le texte change de largeur")
	-- La carte suivante (150 $ : Dust ; Foam n'est plus payable), puis un trail sans couleur, puis une arme.
	a.player:SetAttribute("Cash", 150)
	advance(8) advance(31) tick()
	texts(a, "NEW TRAIL!", "DUST", "textes du trail")
	check(a.id() == "Dust" and a.color("StyleTrail") == (if ON then "fond Dust" else "bleu"), `trail suivant : Dust à sa couleur (reçu {tostring(a.id())})`)
	a.player:SetAttribute("Cash", 50)
	advance(8) advance(31) tick()
	check(a.id() == "Sweat" and a.color("StyleTrail") == "bleu" and a.color("ItemName") == "blanc" and a.color("ValueAfter") == "doré", `trail sans attribut : fond et texte posés rendus (reçu {tostring(a.id())})`)
	check(a.values() == shown("×1 > ×1.5"), `trail sans attribut : valeurs quand même (reçu « {a.values()} »)`)
	a = cardWorld({ attributes = player({ OwnedTools = all, EquippedTool = "MagmaHammer", OwnedCosmetics = "Dust", EquippedTrail = "Dust" }) })
	tick()
	check(a.values() == shown("×2 > ×2.3"), `trail : Dust porté, « ×2 > ×2.3 » (reçu « {a.values()} »)`)
end

-- 3. Tapis (6 par seconde au niveau 1, le double à chaque niveau : 6, 12, 24, 48, 96, 192), dans sa boutique ; une valeur de plus de 5 caractères : seule.
do
	-- Toutes les armes et tous les trails possédés : seul le tapis est proposé. zones : zones 7 à 12 ouvertes dans la copie.
	local function openZones(path, src)
		return if path == "shared/Config/Features" then (string.gsub(src, "\n\t(Zone%d+) = false,", "\n\t%1 = true,")) else src
	end
	local function owned(zones)
		local w = world({ gameId = DEV_GAME, player = new("Player", "x"), edit = if zones then openZones else nil })
		local tools, trails = {}, {}
		for _, t in w.req("shared/Config/Tools").List do table.insert(tools, t.Id) end
		for _, t in w.req("shared/Config/Cosmetics").Trails do table.insert(trails, t.Id) end
		return { tools = table.concat(tools, ","), trails = table.concat(trails, ","), max = w.req("shared/Config/Upgrades").ById.Treadmill.MaxLevel + 1 }
	end
	local today, open = owned(false), owned(true)
	local function treadmill(over, assets, zones)
		local have = if zones then open else today
		local attributes = player({ Cash = 1e40, OwnedTools = have.tools, OwnedCosmetics = have.trails })
		for k, v in over do attributes[k] = v end
		local a = cardWorld({ attributes = attributes, plot = true, assets = assets, edit = if zones then openZones else nil })
		tick()
		return a
	end
	local a = treadmill({ TreadmillLevel = 0 })
	check(a.id() == "Treadmill", `tapis proposé (reçu {tostring(a.id())})`)
	texts(a, "NEW TREADMILL!", "LEVEL 2", "textes du tapis")
	check(a.values() == shown("+6/s > +12/s"), `tapis niveau 1 : « +6/s > +12/s » (reçu « {a.values()} »)`)
	check(a.find("ValueIcon").Image == (if ON then "vitesse" else "posée") and a.color("ItemName") == "blanc", "tapis : icône de la vitesse, texte posé")
	a = treadmill({ TreadmillLevel = 3 })
	check(a.values() == shown("+48/s > +96/s"), `tapis niveau 4 : 5 caractères, les deux (reçu « {a.values()} »)`)
	a = treadmill({ TreadmillLevel = 4 })
	check(a.values() == shown("+192/s"), `tapis niveau 5 : 6 caractères, la nouvelle seule (reçu « {a.values()} »)`)
	a = treadmill({ TreadmillLevel = 0, TrailMultiplier = 5 })
	check(a.values() == shown("+30/s > +60/s"), `tapis : × 5 du trail, comme le panneau du tapis (reçu « {a.values()} »)`)

	-- Image du tapis proposé : { niveau affiché proposé, variante } (Silver aux niveaux 2 et 3… Void 20 et 21, Casino 22 à 25,
	-- Japan 26, puis un modèle par niveau). Le niveau enregistré du joueur est deux de moins.
	local ALL = { "Base", "Silver", "Gold", "CashRegister", "Police", "LaserVault", "Ice", "Toxic", "Candy", "Fire", "Void", "Casino", "Japan", "Hamster", "Forge", "Egypt", "Castle", "Turtle" }
	local function assets(without, model)
		return function(root)
			local icons = root:Add(new("Folder", "Icons"))
			local plots = root:Add(new("Folder", "Plots"))
			for _, v in ALL do
				if v ~= without then icons:Add(new("Decal", "UI_Icon_Treadmill_" .. v, { Texture = "tex:" .. v })) end
				icons:Add(new("Decal", "ICON_Treadmill_" .. v, { Texture = "mauvais nom" }))
				if v ~= model then plots:Add(new("Model", "PLOT_Treadmill_" .. v)) end
			end
		end
	end
	-- L-1019, L-1026, L-1028 : un tapis de plus par zone ouverte au DEV après la 6 (25 sans elles), comptées dans le texte de Config/Features.
	local lit = 6
	while lit < 12 and string.find(SOURCES["shared/Config/Features.luau"], `\n\tZone{lit + 1}Dev = true,`, 1, true) do lit += 1 end
	check(lit == 12 and today.max == 31 and open.max == 31, `tapis : dernier niveau vendu 31 au DEV, zones 7 à 12 ouvertes (L-1028, 24/12 ; dernière zone {lit}, reçu {today.max}, {open.max})`)
	for _, c in {
		{ 2, "Silver" }, { 3, "Silver" }, { 4, "Gold" }, { 6, "CashRegister" }, { 8, "Police" }, { 10, "LaserVault" }, { 12, "Ice" }, { 14, "Toxic" },
		{ 16, "Candy" }, { 18, "Fire" }, { 19, "Fire" }, { 20, "Void" }, { 21, "Void" }, { 22, "Casino" }, { 25, "Casino" }, { 26, "Japan" },
		{ 27, "Hamster" }, { 28, "Forge" }, { 29, "Egypt" }, { 30, "Castle" }, { 31, "Turtle" },
	} do
		a = treadmill({ TreadmillLevel = c[1] - 2 }, assets(), c[1] > 25)
		check(a.id() == "Treadmill" and a.find("Icon").Image == (if ON then "tex:" .. c[2] else "posée"), `image du tapis niveau {c[1]} : {c[2]} (reçu {tostring(a.id())}, {a.find("Icon").Image})`)
	end
	a = treadmill({ TreadmillLevel = 24 }, assets(nil, "Japan"), true)
	check(a.find("Icon").Image == (if ON then "tex:Casino" else "posée"), `niveau 26 sans le modèle Japan : le Casino, comme dans la boutique (reçu {a.find("Icon").Image})`)
	-- L-1016 (Features.TreadmillNewModels, allumé dans le dépôt) : le tapis neuf du niveau proposé, quand son modèle est livré. L-1050
	-- point 17 (25/12) : les neufs commencent après Casino, au niveau 23 ; plus aucun entre les anciens.
	local function fresh(name, image)
		return function(root)
			assets()(root)
			root:FindFirstChild("Plots"):Add(new("Model", "PLOT_Treadmill_" .. name))
			if image then root:FindFirstChild("Icons"):Add(new("Decal", "UI_Icon_Treadmill_" .. name, { Texture = "tex:" .. name })) end
		end
	end
	a = treadmill({ TreadmillLevel = 21 }, fresh("MoneyPress", true))
	check(a.find("Icon").Image == (if ON then "tex:MoneyPress" else "posée"), `niveau 23, MoneyPress livré : son image (reçu {a.find("Icon").Image})`)
	a = treadmill({ TreadmillLevel = 21 }, fresh("MoneyPress", false))
	check(a.find("Icon").Image == "posée" and #a.w.warns == 0, "niveau 23, MoneyPress sans image livrée : celle de l'écran, pas celle d'un autre tapis")
	a = treadmill({ TreadmillLevel = 1 }, fresh("Supermarket", true))
	check(a.find("Icon").Image == (if ON then "tex:Silver" else "posée"), `niveau 3, Supermarket livré : Silver, comme en PROD (reçu {a.find("Icon").Image})`)
	a = treadmill({ TreadmillLevel = 2 }, assets("Gold"))
	check(a.id() == "Treadmill" and a.find("Icon").Image == "posée" and #a.w.warns == 0, "image Gold absente : celle de l'écran, sans message")
	a = treadmill({ TreadmillLevel = 2 })
	check(a.id() == "Treadmill" and a.find("Icon").Image == "posée" and #a.w.warns == 0, "aucune image livrée (DEV du 23/12) : celle de l'écran, sans message")
end

-- 4. Achat : « OWNED! » à la place du bouton, rangé au bandeau suivant ; refus : rien.
do
	local a = cardWorld({ attributes = player() })
	tick()
	advance(1)
	a.buy()
	check(#a.fired == 1 and a.buyShown() and not a.find("Owned").Visible, "achat envoyé : pas encore « OWNED! »")
	a.player:SetAttribute("OwnedTools", "Fists,Wrench")
	check(a.successes() == 1, "achat confirmé : le succès joue")
	check(a.find("Owned").Visible == ON and a.buyShown() == not ON, "achat confirmé : « OWNED! » à la place du bouton")
	advance(2) advance(31) tick()
	check(a.id() ~= nil and a.buyShown() and not a.find("Owned").Visible, `bandeau suivant ({tostring(a.id())}) : le bouton revient`)
	advance(1)
	a.buy()
	advance(6)
	check(a.id() == nil and not a.find("Owned").Visible, "achat sans réponse : jamais « OWNED! »")
end

-- 5. Élément ou attribut absent : comme avant, le reste marche.
do
	for _, gone in { "ValueIcon", "ValueBefore", "Arrow", "ValueAfter", "ValueOnly" } do
		local a = cardWorld({ attributes = player({ OwnedTools = all }), without = gone })
		tick()
		check(a.id() == "Foam" and not a.row.Visible and a.color("ItemName") == (if ON then "texte Foam" else "blanc"), gone .. " absent : ligne cachée, couleurs du trail quand même")
	end
	local a = cardWorld({ attributes = player(), noGap = true })
	tick()
	check(a.id() == "Wrench" and a.values() == "-", "attribut Gap absent : ligne cachée")
	a = cardWorld({ attributes = player(), without = "Owned" })
	tick() advance(1) a.buy()
	a.player:SetAttribute("OwnedTools", "Fists,Wrench")
	check(a.successes() == 1 and a.buyShown(), "Owned absent : le bouton reste, comme avant")
	a = cardWorld({ attributes = player({ OwnedTools = all }), old = true })
	tick()
	check(a.id() == "Foam" and a.color("StyleTrail") == "bleu" and a.color("ItemName") == "blanc", "écran d'avant : inchangé")
	check(#a.w.warns == 0, `aucune erreur ({table.concat(a.w.warns, " | ")})`)
end

print(`banc unlockv5 {PASS} : {checks} vérification(s), {fails} échec(s)`)

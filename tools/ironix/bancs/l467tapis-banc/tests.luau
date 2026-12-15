--!nocheck
-- Banc l467tapis : scénarios (voir run.sh). SOURCES est posé par run.sh.
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end

local function anything()
	local t = {}
	return setmetatable(t, { __index = function(_, k) return anything() end })
end
Color3, Vector2, Vector3, UDim2, UDim, Enum = anything(), anything(), anything(), anything(), anything(), anything()
Color3 = setmetatable({}, { __index = function() return function() return {} end end })
Vector2, Vector3, UDim2, UDim = Color3, Color3, Color3, Color3

local function signal()
	local handlers = {}
	return {
		Connect = function(_, f) table.insert(handlers, f) return { Disconnect = function() end } end,
		Fire = function(self, ...) for _, f in handlers do f(...) end end,
	}
end

-- Faux élément d'UI : enfants par nom, FindFirstChild récursif.
local function fake(name, classes, kids)
	local e = { Name = name, Visible = true, Text = "", Activated = signal(), __kids = kids or {} }
	function e:IsA(c) return classes[c] == true or c == "Instance" end
	function e:GetAttribute() return nil end
	function e:GetDescendants()
		local list = {}
		local function walk(x) for _, k in x.__kids do table.insert(list, k) walk(k) end end
		walk(self)
		return list
	end
	function e:FindFirstChild(child, recursive)
		for _, k in self.__kids do
			if k.Name == child then return k end
		end
		if recursive then
			for _, k in self.__kids do
				local f = k:FindFirstChild(child, true)
				if f then return f end
			end
		end
		return nil
	end
	function e:GetPropertyChangedSignal() return signal() end
	return e
end

local function world(gameId, edit, noMore)
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	SOURCES["client/Controllers/RobuxShopController.luau"] = "local S = ... return S"
	SOURCES["client/Controllers/UI/Motion.luau"] = "local M = {} function M.Activated(b) return b.Activated end function M.SetCloser() end return M"
	SOURCES["shared/Net/Net.luau"] = "return { Client = setmetatable({}, { __index = function(_, name) return { Fire = function(_, ...) FIRED(name, ...) end, Connect = function() end } end }) }"
	local nodes = {}
	local function node(path)
		if nodes[path] then return nodes[path] end
		local n = { __path = path, __kids = {} }
		n.Name = string.match(path, "([^/]+)$") or path
		nodes[path] = n
		local parentPath = string.match(path, "^(.*)/[^/]+$")
		if parentPath then
			local p = node(parentPath)
			n.Parent = p
			p.__kids[n.Name] = n
		end
		function n:FindFirstChild(child) return self.__kids[child] end
		function n:WaitForChild(child) return assert(self.__kids[child], "WaitForChild " .. child) end
		function n:GetChildren() local l = {} for _, k in self.__kids do table.insert(l, k) end return l end
		function n:IsA(class) return class == "ModuleScript" or class == "Instance" end
		function n:GetAttribute() return nil end
		function n:GetFullName() return self.__path end
		setmetatable(n, { __index = function(self, k) return rawget(self, "__kids")[k] end })
		return n
	end
	for path in SOURCES do node((string.gsub(path, "%.luau$", ""))) end
	node("client/Controllers/ZoneGateController")
	local shared = node("shared")
	local changed = {}
	local state = { zone = 0, attrs = {}, bought = nil, created = {}, unavailable = nil, fired = {}, changed = changed }
	-- Faux HUD : SpeedBoostButton (Label, LabelShadow, Price.Amount), SleepButton, InvisibleButton.
	local label = fake("Label", { TextLabel = true })
	local shadow = fake("LabelShadow", { TextLabel = true })
	local amount = fake("Amount", { TextLabel = true })
	local speed = fake("SpeedBoostButton", { GuiButton = true, GuiObject = true }, { label, shadow, fake("Price", { Frame = true }, { amount }) })
	local sleep = fake("SleepButton", { GuiButton = true, GuiObject = true })
	local invisible = fake("InvisibleButton", { GuiButton = true, GuiObject = true })
	local gui = fake("UI_HUD", { ScreenGui = true }, { speed, sleep, invisible })
	-- Faux UI_Displayed : Dock.Panel.(DisplayCount.CountLabel, MoreSlots.(Title, CashButton.Price.Amount)) ; moreSlots absent si displayedNoMore.
	local moreAmount = fake("Amount", { TextLabel = true })
	local moreTitle = fake("Title", { TextLabel = true })
	local moreButton = fake("CashButton", { GuiButton = true, GuiObject = true }, { fake("Price", { Frame = true }, { moreAmount }) })
	local more = fake("MoreSlots", { Frame = true, GuiObject = true }, { moreTitle, moreButton })
	local panelKids = { fake("DisplayCount", { Frame = true }, { fake("CountLabel", { TextLabel = true }) }) }
	if not noMore then table.insert(panelKids, more) end
	local displayedGui = fake("UI_Displayed", { ScreenGui = true }, { fake("Dock", { Frame = true }, { fake("Panel", { Frame = true }, panelKids) }) })
	function displayedGui:SetAttribute() end
	local playerGui = { ChildAdded = signal() }
	function playerGui:FindFirstChild(name) return if name == "UI_HUD" then gui elseif name == "UI_Displayed" then displayedGui else nil end
	local player = { UserId = 1 }
	function player:GetAttribute(n) return state.attrs[n] end
	function player:GetAttributeChangedSignal(n) changed[n] = changed[n] or signal() return changed[n] end
	function player:WaitForChild() return playerGui end
	function player:FindFirstChildOfClass() return playerGui end
	-- Plot et tapis du joueur (ancre du billboard quand il existe).
	local plot = { GetAttribute = function(_, n) return if n == "OwnerUserId" then 1 else nil end }
	local usePoint = { IsA = function(_, c) return c == "Attachment" end }
	local machine = { IsDescendantOf = function() return true end, FindFirstChild = function(_, n) return if n == "UsePoint" then usePoint else nil end }
	local services = {
		ReplicatedStorage = { WaitForChild = function(_, name) assert(name == "Shared", name) return shared end },
		Players = { LocalPlayer = player },
		RunService = { Heartbeat = signal(), IsStudio = function() return false end },
		Workspace = { GetServerTimeNow = function() return 1000 end, GetAttribute = function() return nil end },
		CollectionService = { GetTagged = function(_, tag) return if tag == "PlayerPlot" then { plot } elseif tag == "Treadmill" then { machine } else {} end },
	}
	function fakeGame:GetService(name)
		return services[name] or setmetatable({}, { __index = function() return function() return false end end })
	end
	local fakeInstance = { new = function(class)
		table.insert(state.created, class)
		local t = { ClassName = class, Activated = signal(), __kids = {} }
		function t:FindFirstChild() return nil end
		function t:IsA() return false end
		function t:SetAttribute() end
		function t:Destroy() end
		return t
	end }
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src
		if path == "client/Controllers/ZoneGateController" then
			src = "return { GetZone = function() return ZONE() end }"
		elseif path == "client/Controllers/RobuxShopController" then
			src = "return { TiersApi = function() return { price = function() return 19 end, buy = function(k) BOUGHT(k) end, unavailable = function() return UNAVAILABLE() end } end }"
		else
			src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		end
		if edit then src = edit(path, src) end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({
			script = n, game = fakeGame, Instance = fakeInstance,
			ZONE = function() return state.zone end,
			BOUGHT = function(k) state.bought = k end,
			FIRED = function(name, ...) table.insert(state.fired, { name = name, args = { ... } }) end,
			UNAVAILABLE = function() return state.unavailable end,
			task = { spawn = function(f) pcall(f) end, wait = function() error("fin") end },
		}, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	local hud = req(node("client/Controllers/HudMenuController"))
	local tier = req(node("client/Controllers/TreadmillTierButtonController"))
	hud.Start()
	local displayed = req(node("client/Controllers/DisplayedController"))
	displayed.Start()
	return { displayed = displayed, more = more, moreTitle = moreTitle, moreAmount = moreAmount, moreButton = moreButton, alert = req(shared.AlertBadge), items = req(shared.Config.Items), upgrades = req(shared.Config.Upgrades), format = req(shared.Format), invstate = req(shared.InventoryState), hud = hud, tier = tier, speed = speed, sleep = sleep, invisible = invisible, label = label, shadow = shadow, amount = amount, state = state, mon = req(shared.Config.Monetization), balance = req(shared.Config.Balance), tiers = req(shared.Config.Monetization).TrainingTiers }
end


local function edits(opts)
	return function(path, src)
		if path == "shared/Config/Features" then
			local function sub(p, r)
				local out, n = string.gsub(src, p, r)
				assert(n == 1, p .. " introuvable")
				src = out
			end
			sub("\n\tDevPublishedPurchases = %a+,", "\n\tDevPublishedPurchases = true,")
			sub("\n\tTreadmillSpeedOffer = %a+,", "\n\tTreadmillSpeedOffer = " .. tostring(opts.pulse) .. ",")
			sub("\n\tTreadmillSpeedOfferDev = %a+,", "\n\tTreadmillSpeedOfferDev = " .. tostring(opts.pulseDev == nil and opts.pulse or opts.pulseDev) .. ",")
			sub("\n\tDisplaySlotOffer = %a+,", "\n\tDisplaySlotOffer = " .. tostring(opts.slot) .. ",")
			sub("\n\tDisplaySlotOfferDev = %a+,", "\n\tDisplaySlotOfferDev = " .. tostring(opts.slotDev == nil and opts.slot or opts.slotDev) .. ",")
			if opts.under ~= nil then
				sub("\n\tOffersUnderDisplay = %a+,", "\n\tOffersUnderDisplay = " .. tostring(opts.under) .. ",")
				sub("\n\tOffersUnderDisplayDev = %a+,", "\n\tOffersUnderDisplayDev = " .. tostring(opts.under) .. ",")
			end
		end
		return src
	end
end

-- Monde du jeu DEV (opts.prod : la PROD, gameId 0) ; joueur connu de Roblox pour tous les paliers, sans pass.
local function newWorld(opts)
	local probe = world(0)
	local w = world(if opts.prod then 0 else probe.balance.Profiles.DevGameId, edits(opts), opts.noMore)
	for _, step in w.tiers.Ladder do w.state.attrs["PassKnown" .. step.Key] = true end
	return w
end

local function fire(w, name) if w.state.changed[name] then w.state.changed[name]:Fire() end end

-- Partie 4 : pulsation --------------------------------------------------------------------------------------------
do
	local w = newWorld({ pulse = true })
	check(w.alert.IsOn(w.speed) == false, "DEV allumé, hors du tapis : pas de battement")
	w.state.attrs.TrainingMachine = "Treadmill"; w.hud.Refresh()
	check(w.speed.Visible == true and w.alert.IsOn(w.speed) == true, "DEV allumé, sur son tapis : SpeedBoostButton montré et bat")
	check(w.alert.IsOn(w.sleep) == false and w.alert.IsOn(w.invisible) == false, "les autres boutons du HUD ne battent pas")
	w.state.attrs.TrainingMachine = nil; w.hud.Refresh()
	check(w.speed.Visible == false and w.alert.IsOn(w.speed) == false, "quitte le tapis : caché et ne bat plus")
	w.state.attrs.TrainingMachine = "Treadmill"; w.state.attrs.TutorialStep = 3; w.hud.Refresh()
	check(w.speed.Visible == false and w.alert.IsOn(w.speed) == false, "tuto en cours : ni offre ni battement")
	w.state.attrs.TutorialStep = 0; w.hud.Refresh()
	check(w.alert.IsOn(w.speed) == true, "tuto fini : l'offre revient et bat")
end
do -- offres sous Display coupées : le bouton reste partout, mais ne bat que sur le tapis, et s'arrête sans rester caché
	local w = newWorld({ pulse = true, under = false })
	w.state.zone = 0; w.hud.Refresh()
	check(w.speed.Visible == true and w.alert.IsOn(w.speed) == false, "sous Display coupé, hors tapis : bouton montré comme avant, sans battre")
	w.state.attrs.TrainingMachine = "Treadmill"; w.hud.Refresh()
	check(w.speed.Visible == true and w.alert.IsOn(w.speed) == true, "sous Display coupé, sur le tapis : bat")
	w.state.attrs.TrainingMachine = nil; w.hud.Refresh()
	check(w.speed.Visible == true and w.alert.IsOn(w.speed) == false, "sous Display coupé, quitte le tapis : toujours montré, ne bat plus")
end
do -- coupé : comme avant
	local w = newWorld({ pulse = false })
	w.state.attrs.TrainingMachine = "Treadmill"; w.hud.Refresh()
	check(w.speed.Visible == true and w.alert.IsOn(w.speed) == false, "DEV coupé, sur le tapis : bouton montré, aucun battement")
	local created = false
	for _, c in w.state.created do if c == "UIScale" then created = true end end
	check(created == false, "DEV coupé : aucun UIScale créé")
	local p = newWorld({ prod = true, pulse = false, pulseDev = true })
	p.state.attrs.TrainingMachine = "Treadmill"; p.hud.Refresh()
	check(p.alert.IsOn(p.speed) == false, "PROD, variante Dev seule allumée : aucun battement")
	local p2 = newWorld({ prod = true, pulse = true })
	p2.state.attrs.TrainingMachine = "Treadmill"; p2.hud.Refresh()
	check(p2.alert.IsOn(p2.speed) == true, "PROD, interrupteur de PROD allumé : bat (l'interrupteur de PROD suffit)")
end

-- Partie 3 : +1 DISPLAY -------------------------------------------------------------------------------------------
local function expose(w, count, slots, level, stands)
	local list = {}
	local itemId
	for id in w.items.ById do itemId = id break end
	for i = 1, count do table.insert(list, { Uid = "u" .. i, ItemId = itemId, Income = 10 + i, Slot = i }) end
	w.state.attrs.InventoryState = w.invstate.Encode({ Items = list })
	w.state.attrs.DisplaySlotsUnlocked = slots
	w.state.attrs.DisplaySlotsLevel = level
	w.state.attrs.FloorStands = stands
	fire(w, "InventoryState")
end

do
	local w = newWorld({ slot = true })
	check(w.more.Visible == false, "écran lié : MoreSlots caché au départ")
	expose(w, 3, 4, 0)
	check(w.more.Visible == false, "3 exposés sur 4 présentoirs : pas de « +1 DISPLAY »")
	expose(w, 4, 4, 0)
	check(w.more.Visible == true, "4 exposés sur 4 présentoirs : « +1 DISPLAY » montré")
	check(w.moreTitle.Text == "+1 DISPLAY", "Title : « +1 DISPLAY »")
	local costs = w.upgrades.ById.DisplaySlots.Costs
	check(w.moreAmount.Text == w.format.money(costs[1]), "prix du premier niveau (" .. tostring(costs[1]) .. " $) écrit dans CashButton.Price.Amount : " .. tostring(w.moreAmount.Text))
	-- niveau acheté : le prix suivant, MoreSlots caché le temps que le serveur donne le présentoir
	w.state.attrs.DisplaySlotsLevel = 1; w.state.attrs.DisplaySlotsUnlocked = 5; fire(w, "DisplaySlotsLevel")
	check(w.more.Visible == false, "un présentoir de plus, pas encore pris : « +1 DISPLAY » caché")
	expose(w, 5, 5, 1)
	check(w.more.Visible == true and w.moreAmount.Text == w.format.money(costs[2]), "niveau 1, 5 sur 5 : prix du niveau suivant")
	-- clic
	w.state.fired = {}
	w.displayed.BuySlot()
	check(#w.state.fired == 1 and w.state.fired[1].name == "BuyItem" and w.state.fired[1].args[1] == "DisplaySlots", "clic : BuyItem(\"DisplaySlots\") envoyé, rien d'autre")
	w.displayed.BuySlot()
	check(#w.state.fired == 1, "deuxième clic au même niveau : pas de deuxième demande")
	expose(w, 5, 6, 2); expose(w, 6, 6, 2)
	w.displayed.BuySlot()
	check(#w.state.fired == 2, "niveau suivant : une nouvelle demande part")
	-- clic quand MoreSlots est caché : rien
	expose(w, 3, 6, 2)
	w.state.fired = {}
	w.displayed.BuySlot()
	check(#w.state.fired == 0, "présentoir libre : le clic n'envoie rien")
	-- tout acheté
	local max = w.upgrades.ById.DisplaySlots.MaxLevel
	expose(w, 20, 20, max)
	check(w.more.Visible == false, "dernier niveau acheté : pas de « +1 DISPLAY »")
end
do -- 2e étage : l'achat suivant est celui de l'étage ; le prix vient de ShopFloor (même règle que le serveur)
	local w = newWorld({ slot = true })
	expose(w, 8, 8, 4, 2)
	check(w.more.Visible == true and w.moreAmount.Text ~= "", "avec l'étage, bas plein : « +1 DISPLAY » montré avec un prix")
end
do -- sans MoreSlots dans l'écran : rien, aucun élément créé
	local w = newWorld({ slot = true, noMore = true })
	expose(w, 4, 4, 0)
	local made = false
	for _, c in w.state.created do if c ~= "UIScale" then made = true end end
	check(made == false, "MoreSlots absent : le code ne crée aucun élément")
	w.state.fired = {}
	w.displayed.BuySlot()
	check(#w.state.fired == 0, "MoreSlots absent : aucune demande")
end
do -- coupé : exactement comme avant
	local w = newWorld({ slot = false })
	expose(w, 4, 4, 0)
	check(w.more.Visible == false and w.moreAmount.Text == "", "DEV coupé : MoreSlots reste caché et vide")
	w.state.fired = {}
	w.displayed.BuySlot()
	check(#w.state.fired == 0, "DEV coupé : aucune demande")
	local p = newWorld({ prod = true, slot = false, slotDev = true })
	expose(p, 4, 4, 0)
	check(p.more.Visible == false, "PROD, variante Dev seule allumée : caché")
	local p2 = newWorld({ prod = true, slot = true })
	expose(p2, 4, 4, 0)
	check(p2.more.Visible == true, "PROD, interrupteur de PROD allumé : montré")
end

print(string.format("banc l467tapis : %d vérification(s), %d échec(s)", checks, fails))

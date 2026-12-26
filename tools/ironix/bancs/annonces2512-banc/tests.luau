---------------------------------------------------------------- annonces2512 : scénarios (voir run.sh) ; attentes en littéraux
P2 = new("Player", { Name = "Bob", UserId = 55, DisplayName = "Bob" })
P2.Parent = Players
local IMAGE = 1 / 30
local V4_ZONE, V4_EVENT = NEUF == "zone" or NEUF == "deux", NEUF == "evenement" or NEUF == "deux"
P1:SetAttribute("ShownSpeed", 500)
P1:SetAttribute("Cash", 0)
P1:SetAttribute("PaidRandomItems", "allowed")
if START then START() end
local ORDER = { "HudController", "UiFeelController", "ChaseController", "ChaseFeelController", "UnlockBannerController", "AnnounceController", "AdminAnnouncementController", "ZoneBannerController", "EventPillsController", "EventTopController", "TreadmillGoalController", "WantedController", "TheftAlertController", "EventBannerController" }
for _, name in ORDER do C[name] = requireModule(CONTROLLERS:FindFirstChild(name), "client") end
C.EventTopController.Init() -- comme le Loader : tous les Init, puis tous les Start
for _, name in ORDER do taskLib.spawn(C[name].Start) end
local Heist = requireModule(HEIST_MODULE, "client")
local Gate = requireModule(CONTROLLERS.ZoneGateController, "client")
local HudMask = requireModule(UI_FOLDER.HudMask, "client")
requireModule(UI_FOLDER.HudDevice, "client").Bind(PLAYER_GUI.UI_Hotbar) -- HotbarController
step(3)

---------------------------------------------------------------- ce qu'on voit, en px de l'écran entier
local W, H = SCREEN_SIZE.X, SCREEN_SIZE.Y
local function drawn(object, min)
	local node = object
	while node and node.ClassName ~= "ScreenGui" do
		if node.Visible == false then return nil end
		node = node.Parent
	end
	if node == nil or not node.Enabled then return nil end
	local at, size = object.AbsolutePosition, object.AbsoluteSize
	if size.X < 1 or size.Y < 1 then return nil end
	local r = { at.X + NOTCH.L, at.Y + BAR, at.X + size.X + NOTCH.L, at.Y + size.Y + BAR }
	return if r[4] > 1 and r[2] < H then r else nil
end
local function union(object)
	local all = nil
	for _, child in object:GetChildren() do
		local r = if child:IsA("GuiObject") then drawn(child) else nil
		if r then all = if all then { math.min(all[1], r[1]), math.min(all[2], r[2]), math.max(all[3], r[3]), math.max(all[4], r[4]) } else r end
	end
	return all
end
local PANELS = { "StartEvent", "StartBoosts2", "StartBoosts3", "StartBoosts4", "StartBoosts5", "Recap", "LastSeconds", "ListPanel" }
local function seen(name)
	if name == "Bar" then
		local bar = PLAYER_GUI.UI_HUD:FindFirstChild("NextZoneGoal")
		return if bar then drawn(bar) else nil
	elseif name == "Zone" then
		return if C.ZoneBannerController.GetState().Shown then drawn(OBJ.Zone) else nil
	elseif name == "Event" then
		for _, panel in PANELS do
			local r = drawn(EVENT_TOP[panel].Pop)
			if r then return r end
		end
		return nil
	elseif name == "Row" or name == "Admin" or name == "Wanted" then
		return union(OBJ[name])
	end
	return drawn(OBJ[name])
end
local ALL = { "Run", "Admin", "Zone", "Event", "Van", "Bar", "Row", "Announce", "Theft", "Secured", "Offer", "Wanted", "Timer" }
local function touch(a, b, margin)
	margin = margin or 4
	return a[1] < b[3] - 1 and b[1] < a[3] - 1 and a[2] < b[4] - margin and b[2] < a[4] - margin
end
local function watch(seconds, each)
	local out = { over = {}, time = {} }
	for i = 1, math.floor(seconds / IMAGE + 0.5) do
		step(IMAGE)
		local rects = {}
		for _, name in ALL do
			local r = seen(name)
			rects[name] = r or false
			if r then out.time[name] = (out.time[name] or 0) + IMAGE end
		end
		for i1, a in ALL do
			for i2 = i1 + 1, #ALL do
				local b = ALL[i2]
				if rects[a] and rects[b] and touch(rects[a], rects[b]) then
					local key = a .. "+" .. b
					out.over[key] = (out.over[key] or 0) + IMAGE
				end
			end
		end
		if each then each(i * IMAGE, rects) end
	end
	return out
end
local function at(r, name) return math.floor((r.time[name] or 0) * 100 + 0.5) / 100 end

---------------------------------------------------------------- ce qui arrive en jeu
local boosts, theme = {}, nil
local function publish()
	local ids = {}
	for _, id in { "Luck", "Cash", "Speed", "Glass", "Trucks" } do
		local b = boosts[id]
		Workspace:SetAttribute("AdminAbuseFactor_" .. id, if b then b[1] else nil)
		Workspace:SetAttribute("AdminAbuseEndsAt_" .. id, if b then b[2] else nil)
		if b then table.insert(ids, id) end
	end
	Workspace:SetAttribute("AdminAbuseList", if #ids > 0 then table.concat(ids, ",") else nil)
	Workspace:SetAttribute("AdminAbuseTheme", if theme then theme[1] else nil)
	Workspace:SetAttribute("AdminAbuseThemeEndsAt", if theme then theme[2] else nil)
end
local function boost(id, factor, seconds)
	boosts[id] = if factor then { factor, EPOCH + now() + seconds } else nil
	publish()
end
local GIVEN = { Disco = { { "Speed", 1.5 }, { "Cash", 1.5 } }, MeteorShower = { { "Luck", 1.5 } } }
local function party(id, seconds)
	if id then
		for _, b in GIVEN[id] do boosts[b[1]] = { b[2], EPOCH + now() + seconds } end
		theme = { id, EPOCH + now() + seconds }
	else
		boosts, theme = {}, nil
	end
	publish()
end
local function truck(zone, seconds)
	Workspace:SetAttribute("TruckZone", zone)
	Workspace:SetAttribute("TruckMaxHP", if zone then 30000 else nil)
	Workspace:SetAttribute("TruckHP", if zone then 18300 else nil)
	Workspace:SetAttribute("TruckEndsAt", if zone then EPOCH + now() + seconds else nil)
end
local function van(seconds)
	Workspace:SetAttribute("ArmoredVanEndsAt", if seconds then EPOCH + now() + seconds else nil)
	Workspace:SetAttribute("ArmoredVanState", if seconds then "Road" else nil)
end
local function vault(name, value) Workspace:SetAttribute("Vault" .. name, value) end
-- Features.VaultCutscene, dit dans chaque cas du coffre : sa valeur dans le fichier n'y change rien.
local Live = requireModule(ReplicatedStorage.Shared.LiveFeatures, "client")
local plainOn = Live.On
local vaultScene = false
Live.On = function(name) if name == "VaultCutscene" then return vaultScene end return plainOn(name) end
local ACT = {
	Run = { on = function() NetServer.Server.ChaseState:Fire(P1, true, nil) end, off = function() NetServer.Server.ChaseState:Fire(P1, false) end },
	Admin = { on = function() C.AdminAnnouncementController.Show("Hello everyone", 5, 7, "Alex") end, off = function() C.AdminAnnouncementController.Clear(7) end },
	Zone = { on = function() C.ZoneBannerController.Show(2) end },
	Event = { on = function() party("Disco", 60) end, off = function() party(nil) end },
	Bar = { on = function() P1:SetAttribute("TrainingMachine", "Treadmill") end, off = function() P1:SetAttribute("TrainingMachine", nil) end },
	Announce = { on = function() C.AnnounceController.Push("Bob GOT Crown", "MYTHIC", nil, "x", 3) end },
	Theft = { on = function() NetServer.Server.TheftAlert:Fire(P1, true, P2, ITEM.Id) end, off = function() NetServer.Server.TheftAlert:Fire(P1, false) end },
	Secured = { on = function() NetServer.Server.ItemSecured:Fire(P1, ITEM.Id, 5, 3, nil, "Store") end },
	Offer = { on = function() P1:SetAttribute("Cash", 1e9) end, off = function() P1:SetAttribute("Cash", 0) C.UnlockBannerController.Close() end },
	Wanted = { on = function() NetServer.Server.Wanted:Fire(P1, 55, "Bob", true, false) end, off = function() NetServer.Server.Wanted:Fire(P1, 55, "Bob", false, false) end },
	Timer = { on = function() Heist.Emit("store", EPOCH + now() + 6) end, off = function() Heist.Emit("store", EPOCH + now() - 1) end },
}
local function quiet(seconds)
	for _, act in ACT do if act.off then act.off() end end
	truck(nil) van(nil)
	for _, name in { "Zone", "Position", "SpawnedAt", "EndsAt", "HP", "MaxHP" } do vault(name, nil) end
	for _ = 1, math.floor((seconds or 11) / IMAGE) do step(IMAGE) end -- 11 s : une zone peut se remontrer
end
local function enterZone(zone) -- comme ZoneGateController : le joueur y est
	local before = Gate.zone
	Gate.zone = zone
	for _, fn in Gate.list do taskLib.spawn(fn, zone, before) end
end
local function noErrors()
	for _, l in LOG do
		if l.kind == "WARN" and not string.find(l.text, "NightCountdown", 1, true) and not string.find(l.text, "vigile introuvable", 1, true) and not string.find(l.text, "liste des joueurs", 1, true) then check(false, `avertissement : {l.text}`) end
	end
	check(true, "aucun avertissement des contrôleurs")
end
local pills = function() return PLAYER_GUI:FindFirstChild("UI_EventPills") end
local function pill(key)
	local gui = pills()
	local list = if gui then gui:FindFirstChild("Pills") else nil
	return if list then list:FindFirstChild("Pill_" .. key) else nil
end
local function icons() return table.concat(C.EventPillsController.GetState().Pills, " ") end
local function pillRect(key) -- l'icône et son temps
	local p = pill(key)
	local icon = if p then drawn(p.Icon) else nil
	return icon, if icon and p:FindFirstChild("TimeLabel") then drawn(p.TimeLabel) else nil
end
local function say(r) return if r then string.format("%.1f %.1f %.1f %.1f", r[1], r[2], r[3], r[4]) else "rien" end
local function flying() return EVENT_TOP:FindFirstChild("FlyingIcon") end

---------------------------------------------------------------- trace : toutes les propriétés de tous les écrans, image par image
if MODE == "trace" then
	local WATCHED = { "UI_Chase", "UI_ZoneBanner", "UI_AnnounceChat", "UI_Announce", "UI_TheftAlert", "UI_Escape", "UI_NextPurchase", "UI_HUD", "UI_Wanted", "UI_EventBanner", "UI_EventTop", "UI_EventPills" }
	local KEYS = { "Enabled", "Visible", "Position", "Size", "AnchorPoint", "Rotation", "BackgroundTransparency", "ImageTransparency", "TextTransparency", "Transparency", "Text", "Image", "Scale", "TextColor3", "Color", "LayoutOrder", "PaddingRight", "PaddingBottom" }
	local function put(value)
		if type(value) ~= "table" then return tostring(value) end
		local mt = getmetatable(value)
		if mt and mt.__type == "Color3" then return tostring(value) end
		if type(rawget(value, "X")) == "table" then return `{value.X.Scale},{value.X.Offset},{value.Y.Scale},{value.Y.Offset}` end
		if rawget(value, "Keypoints") then return "dégradé " .. (if type(value.Keypoints[1]) == "string" then value.Keypoints[1] else "") end
		return if mt and mt.__tostring then tostring(value) else "table"
	end
	local function hash(gui)
		local h = 0
		for _, object in if gui then { gui, table.unpack(gui:GetDescendants()) } else {} do
			local props = rawget(object, "_props")
			local words = { object.Name }
			for _, key in KEYS do if props[key] ~= nil then table.insert(words, put(props[key])) end end
			local text = table.concat(words, "|")
			for i = 1, #text do h = (h * 31 + string.byte(text, i)) % 2147483647 end
		end
		return h
	end
	local frame = 0
	local function play(seconds)
		for _ = 1, seconds / IMAGE do
			step(IMAGE)
			frame += 1
			local words = {}
			for _, name in WATCHED do table.insert(words, `{string.sub(name, 4)}={hash(PLAYER_GUI:FindFirstChild(name))}`) end
			for _, name in { "EventTopBottom", "EventTopTheftY", "EventTopHudY" } do table.insert(words, `{name}={P1:GetAttribute(name)}`) end
			print(`T {frame} {table.concat(words, " ")}`)
		end
	end
	play(1)
	party("Disco", 40) play(3) enterZone(2) play(1.5) enterZone(3) play(2) enterZone(2) play(5)
	truck(3, 60) play(2) van(60) play(2) enterZone(4) play(1) ACT.Run.on() play(2) ACT.Run.off() play(3)
	ACT.Theft.on() play(2) ACT.Theft.off() play(1) vault("Zone", 6) vault("EndsAt", EPOCH + now() + 30) vault("HP", 5) vault("MaxHP", 9) play(3)
	ACT.Announce.on() play(2) enterZone(5) play(5) ACT.Admin.on() play(6) boost("Luck", 2, 60) boost("Glass", 2, 60) play(5) enterZone(0) play(2)
	ACT.Timer.on() enterZone(2) play(8) ACT.Secured.on() play(3) ACT.Offer.on() play(6) enterZone(6) play(5) play(6)
	truck(nil) van(nil) party(nil) play(4)
	return
end

local TIME = { Rise = 0.28, Next = 0.12, Drop = 0.36 }
local ZONE_REST = if WIDE then 8.24 else if SIZE == "petit" then 6.125 else 6.17 -- haut de la place de Clément

---------------------------------------------------------------- zone : l'entrée de zone neuve
if MODE == "zone" then
	local banner = OBJ.Zone
	local CITIES = { "MINI MART", "PIRATE PORT", "CHRISTMAS VILLAGE", "PREHISTORIC VALLEY", "SPACE STATION", "ANCIENT GREECE", "JAPAN", "PET SHOP", "VIKING", "ANCIENT EGYPT", "KNIGHTS", "ATLANTIS" }
	quiet(1)
	for zone = 1, 12 do
		local first, last, high, tops = nil, nil, 0, {}
		enterZone(zone)
		local r = watch(5, function(t, rects)
			if rects.Zone then
				first, last = first or t, t
				tops[math.floor(t * 30 + 0.5)] = rects.Zone[2]
				high = math.max(high, rects.Zone[2])
			end
		end)
		check(banner.ZoneName.Text == CITIES[zone] and banner.ZoneShadow.Text == CITIES[zone] and banner.ZoneShadow.Visible, `zone {zone} : {banner.ZoneName.Text}, et son ombre`)
		check(banner.ZoneName.Look.Color.Keypoints[1] == `nom{zone}` and banner.ZoneIcon.Image == `rbxassetid://emblem{zone}`, `zone {zone} : sa couleur et son emblème`)
		check(first and near(first, 0.25, 0.08), `zone {zone} : pas avant 0,25 s dans la zone ({first})`)
		check(last and near(last, 0.25 + 0.36 + 3 + 0.28, 0.1), `zone {zone} : partie à 3,89 s ({last})`)
		check(near(tops[45] or 0, ZONE_REST, 0.3), `zone {zone} : à la place de Clément ({tops[45]})`)
		check(high > ZONE_REST + 3 and high < ZONE_REST + 14, `zone {zone} : léger dépassement en descendant ({high})`)
		check(PLAYER_GUI.UI_ZoneBanner.Enabled == false and sameUDim2(banner.Position, UDim2.new(0.5, 0, 0.003, 5)), `zone {zone} : écran éteint, à sa place`)
		watch(1)
	end
	-- Entrée : descend de derrière le bord, jamais posée d'un coup ; sortie : monte, de plus en plus vite.
	quiet()
	enterZone(4)
	local path = {}
	watch(5, function() table.insert(path, banner.AbsolutePosition.Y + BAR) end)
	local inside, up = {}, {}
	for i, y in path do
		if i > 8 and i <= 20 then table.insert(inside, y) end
		if i >= 109 and i <= 116 then table.insert(up, y) end
	end
	local big = 0
	for i = 2, #inside do big = math.max(big, inside[i] - inside[i - 1]) end
	check(path[8] < -60 and big < 75, `elle descend image par image (départ {path[8]}, plus grand pas {big})`)
	local speeds = true
	for i = 3, #up do speeds = speeds and up[i] - up[i - 1] < up[i - 1] - up[i - 2] end
	check(speeds, `elle remonte de plus en plus vite ({table.concat(up, " ")})`)
	-- D'une zone à l'autre : l'ancienne monte, la nouvelle descend 0,12 s après ; jamais une image sans rien ni un texte changé sur place.
	quiet()
	enterZone(2)
	watch(2)
	enterZone(3)
	local copyFrom, copyTo, newFrom, empty, swapped = nil, nil, nil, 0, false
	watch(1.2, function(t)
		local copy = PLAYER_GUI.UI_ZoneBanner:FindFirstChild("BannerOut")
		local old, new_ = if copy then drawn(copy) else nil, drawn(banner)
		if copy then
			copyFrom, copyTo = copyFrom or t, t
			swapped = swapped or copy.ZoneName.Text ~= "PIRATE PORT"
		end
		if new_ and banner.ZoneName.Text == "CHRISTMAS VILLAGE" then newFrom = newFrom or t end
		if old == nil and new_ == nil then empty += 1 end
	end)
	check(copyFrom and near(copyFrom, 0.25, 0.07) and near(copyTo - copyFrom, 0.28, 0.07) and not swapped, `l'ancienne garde son nom et monte en 0,28 s ({copyFrom} à {copyTo})`)
	check(newFrom and near(newFrom - copyFrom, 0.15, 0.06), `la nouvelle descend 0,12 s après ({newFrom})`)
	check(empty == 0, `jamais le haut vide entre les deux ({empty} image)`)
	check(C.ZoneBannerController.GetState().Zone == 3, "la zone 3 est à l'écran")
	-- Deux entrées dans la même zone en moins de 10 s : une seule annonce, et l'ancienne ne reste pas.
	watch(0.3)
	enterZone(2)
	local again = watch(4)
	check(C.ZoneBannerController.GetState().Shown == false and at(again, "Zone") < 0.65, `de retour en zone 2 en moins de 10 s : la 3 remonte, rien d'autre ({at(again, "Zone")} s)`)
	watch(8)
	enterZone(3) watch(0.1) enterZone(2)
	check(at(watch(4), "Zone") > 3, "plus de 10 s après, la zone 2 se remontre")
	-- Zones traversées en courant : seule la dernière.
	quiet()
	enterZone(5) watch(0.1) enterZone(6) watch(0.2) enterZone(7)
	local names = {}
	watch(3, function(_, rects) if rects.Zone then names[banner.ZoneName.Text] = true end end)
	local list = {}
	for name in names do table.insert(list, name) end
	check(#list == 1 and list[1] == "JAPAN", `courir : la dernière gagne ({table.concat(list, ", ")})`)
	enterZone(0)
	local home = watch(1)
	check(at(home, "Zone") < 0.32 and at(home, "Zone") > 0.2, `retour au hub : elle remonte ({at(home, "Zone")} s)`)
	quiet()
	enterZone(8) watch(0.1) enterZone(0)
	check(at(watch(2), "Zone") == 0, "sortie avant 0,25 s : rien")
	-- Couleurs : zone 5, vitesse et force demandées ; vert ou rouge, et le mot à côté.
	local Zones = requireModule(ReplicatedStorage.Shared.Config.Zones, "client")
	local GREEN_, RED_, ORANGE_ = Color3.fromHex("#91F630"), Color3.fromHex("#FF7A75"), Color3.fromHex("#FF8C1A")
	local need = Zones[5]
	for _, case in {
		{ 1, 1, GREEN_, GREEN_, "Easy", GREEN_ }, { 0.7, 1, RED_, GREEN_, "Medium", ORANGE_ }, { 1, 0.7, GREEN_, RED_, "Medium", ORANGE_ },
		{ 0.7, 0.7, RED_, RED_, "Medium", ORANGE_ }, { 0.3, 1, RED_, GREEN_, "Hard", RED_ }, { 1, 0.3, GREEN_, RED_, "Hard", RED_ },
	} do
		quiet()
		P1:SetAttribute("Damage", need.AdvisedDamage * case[1])
		P1:SetAttribute("ShownSpeed", need.SpeedRequired * case[2])
		enterZone(5)
		watch(1)
		local label = `force {case[1]}, vitesse {case[2]}`
		check(sameColor(banner.Advice.Damage.TextColor3, case[3]) and sameColor(banner.Advice.Speed.TextColor3, case[4]), `{label} : chiffres verts ou rouges`)
		check(banner.Difficulty.Text == case[5] and sameColor(banner.Difficulty.TextColor3, case[6]), `{label} : « {banner.Difficulty.Text} »`)
	end
	P1:SetAttribute("ShownSpeed", need.SpeedRequired)
	P1:SetAttribute("Damage", need.AdvisedDamage)
	check(sameColor(banner.Advice.Speed.TextColor3, GREEN_) and banner.Difficulty.Text == "Easy", "les chiffres suivent le joueur pendant qu'elle est là")
	-- Alerte de vol, RUN!, annonce d'admin : pas d'entrée, ni gardée ; déjà là : éteinte dans l'image.
	for _, name in { "Theft", "Run", "Admin", "Secured", "Wanted" } do
		quiet()
		ACT[name].on()
		watch(1)
		enterZone(6)
		check(at(watch(1.5), "Zone") == 0, `{name} à l'écran : pas d'entrée de zone`)
		if ACT[name].off then ACT[name].off() end
		check(at(watch(4), "Zone") == 0, `{name} parti : elle n'est pas gardée pour après`)
		enterZone(0) watch(0.3) enterZone(6)
		check(at(watch(2), "Zone") > 1.6, `{name} : pas montrée, donc elle peut venir à l'entrée suivante`)
		quiet()
		enterZone(7)
		watch(1.5)
		ACT[name].on()
		local r = watch(2)
		local waits = name == "Admin" -- l'annonce attend la fin de l'entrée ; WANTED aussi se cache pendant elle
		check(if waits then at(r, "Zone") > 1.9 else (r.over["Zone+" .. name] or 0) + (r.over[name .. "+Zone"] or 0) <= 0.07, `{name} arrive : jamais l'un sur l'autre ({at(r, "Zone")} s)`)
	end
	quiet()
	ACT.Timer.on() watch(0.5) enterZone(8) watch(2)
	check(C.ZoneBannerController.GetState().Pending == 8, "pendant le chrono HEIST : elle attend, comme avant")
	ACT.Timer.off()
	check(at(watch(5), "Zone") > 3, "… et vient après")
	-- La carte d'achat s'en va avant qu'elle descende.
	quiet()
	ACT.Offer.on()
	for _ = 1, 45 / IMAGE do step(IMAGE) if seen("Offer") then break end end
	watch(1)
	enterZone(9)
	local offer = watch(4)
	check((offer.over["Zone+Offer"] or 0) <= 0.07 and at(offer, "Zone") > 3, `offre d'achat : elle laisse la place ({offer.over["Zone+Offer"] or 0} s l'une sur l'autre)`)
	-- Mouvements réduits : fondu de 0,15 s, rien ne bouge.
	quiet()
	GUI_SERVICE.ReducedMotionEnabled = true
	enterZone(10)
	local moved, half, full = 0, false, nil
	watch(5, function(t, rects)
		if rects.Zone then moved = math.max(moved, math.abs(rects.Zone[2] - ZONE_REST)) end
		local alpha = banner.ZoneName.TextTransparency
		half = half or (alpha > 0.1 and alpha < 0.9)
		if alpha == 0 and rects.Zone then full = full or t end
	end)
	check(moved < 0.3 and half and full and near(full, 0.4, 0.1), `mouvements réduits : fondu sur place ({moved} px, plein à {full} s)`)
	check(banner.ZoneName.TextTransparency == 0 and PLAYER_GUI.UI_ZoneBanner.Enabled == false, "… transparences de Clément rendues")
	quiet() enterZone(11) watch(2) enterZone(12) watch(5)
	check(PLAYER_GUI.UI_ZoneBanner:FindFirstChild("BannerOut") == nil, "… et pas de copie oubliée")
	noErrors()
	summary()
	return
end

---------------------------------------------------------------- evenement : annonces neuves et pastilles
-- Coins et tailles attendus (note de Clément), en px de l'écran entier : icône, temps, « Night in ».
local ICON = ({
	pc = { 1805.1, 903.15, 1862.6, 961.2 }, tel = { 704.5, 313.75, 741, 350.25 }, petit = { 527.5, 298.75, 564, 335.25 }, encoche = { 657.5, 292.75, 694, 329.25 },
	tele = { 1764.9, 874.2, 1822.6, 931.9 }, tablette = { 951, 663, 1002, 716 },
})[SIZE]
if MODE == "evenement" then
	local pop, looks = EVENT_TOP.StartEvent.Pop, EVENT_TOP.Looks
	local topEdge = ({ pc = 14, tel = 8, petit = 6, encoche = 6, tele = 54, tablette = 14 })[SIZE]
	check(P1:GetAttribute("EventTopV4") == true and P1:GetAttribute("EventTopOn") == true and icons() == "", "écran neuf reconnu, rien à l'écran")
	-- DISCO : une annonce de 6 s, puis une seule pastille avec son temps.
	party("Disco", 300)
	local up, gone, flyFrom, flyTo, pillAt, timeAt, rowSeen, rest, far, arc = nil, nil, nil, nil, nil, nil, false, nil, 0, 0
	local points = {}
	local before, lastRect = nil, nil
	local r = watch(9, function(t, rects)
		if rects.Event then up, gone = up or t, t end
		if t > 1.5 and t < 6 then rest = rects.Event end
		rowSeen = rowSeen or rects.Row or EVENT_TOP.Recap.Visible or EVENT_TOP.LastSeconds.Visible
		local fly = flying()
		if fly then
			flyFrom, flyTo = flyFrom or t, t
			local q = drawn(fly)
			local x, y = (q[1] + q[3]) / 2, (q[2] + q[4]) / 2
			if before then far = math.max(far, math.sqrt((x - before[1]) ^ 2 + (y - before[2]) ^ 2)) end
			before = { x, y }
			lastRect = q
			table.insert(points, before)
			check(pillRect("Theme_Disco") == nil, "la pastille n'est pas là avant l'arrivée de l'emblème")
		end
		local icon, time = pillRect("Theme_Disco")
		if icon then pillAt = pillAt or t end
		if time then timeAt = timeAt or t end
	end)
	local scale = ({ pc = 1.6, tel = 1, petit = 0.86, encoche = 0.9256, tele = 1.6, tablette = 1.2456 })[SIZE]
	check(pop.EventTitle.Text == "DISCO PARTY!" and pop.TitleShadow.Text == "DISCO PARTY!" and pop.TitleShadow.Visible, "titre et ombre : AnnounceTitle")
	check(pop.EventTitle.Look.Color == "annonce:Theme_Disco" and pop.EventTitle.Size.X.Offset == 124 and pop.TitleShadow.Size.X.Offset == 124, "couleur Announce, largeur TitleWidth pour les deux")
	check(pop.EventTitle.Position.X.Offset == 174 and pop.TitleShadow.Position.X.Offset == 112, "même place (112 à 236)")
	check(pop.ActionText.Text == "STEAL TO THE BEAT!" and pop.ActionText.Visible, "Action")
	local list = pop.BoostList
	check(list.Boost_Speed.Pop.FactorLabel.Text == "×1.5" and list.Boost_Cash.Pop.FactorLabel.Text == "×1.5" and list.Boost_Speed.Size.X.Offset == 54, "boosts : « ×1.5 » seul, 54 px")
	check(near(list.Position.X.Offset - list.AnchorPoint.X * list.Size.X.Offset, 250) and list.Size.X.Offset == 120, `BoostList part de BoostLeft ({list.Position.X.Offset}, {list.Size.X.Offset})`)
	check(EVENT_TOP.StartEvent.Size.X.Offset == 470, "largeur AnnounceWidth")
	local drop = if pop.MutationRow.Visible then 0 else 8
	check(rest and near(rest[2], topEdge + drop * scale, 0.6) and near(rest[4] - rest[2], 112 * scale, 0.6), `à {topEdge} px du haut, échelle {scale}, {drop} px plus bas ({say(rest)})`)
	check(up and near(up, 0.55, 0.12) and near(gone - up, 6.13, 0.12), `à l'écran 6 s, puis ses lettres s'effacent en 0,16 s ({up} à {gone})`)
	check(not rowSeen and at(r, "Event") < 6.4, "ni rangée, ni bilan, ni dernières secondes")
	check(flyFrom and near(flyTo - flyFrom, 0.53, 0.07) and far < 0.12 * W + 40, `l'emblème file en 0,55 s ({flyFrom} à {flyTo}, plus grand pas {far} px)`)
	local a, z = points[1], points[#points]
	for _, p in points do -- px au-dessus de la ligne droite
		arc = math.max(arc, ((z[2] - a[2]) * (p[1] - a[1]) - (z[1] - a[1]) * (p[2] - a[2])) / math.sqrt((z[1] - a[1]) ^ 2 + (z[2] - a[2]) ^ 2))
	end
	check(arc > 0.03 * W and arc < 0.25 * W, `… en arc ({arc} px au-dessus de la ligne droite)`)
	check(lastRect and near((lastRect[1] + lastRect[3]) / 2, (ICON[1] + ICON[3]) / 2, 0.06 * W) and lastRect[3] - lastRect[1] < 84 * scale * 0.75, `… en rapetissant, jusqu'à sa pastille ({say(lastRect)})`)
	check(pillAt and near(pillAt, flyTo + IMAGE, 0.05) and timeAt and near(timeAt - pillAt, 0.2, 0.06), `pastille à l'arrivée ({pillAt}), temps après le rebond ({timeAt})`)
	local icon, time = pillRect("Theme_Disco")
	check(icons() == "Theme_Disco", `une seule pastille, pas celles de ses boosts ({icons()})`)
	check(pill("Theme_Disco").Icon.Image == "icone:Theme_Disco" and (pill("Theme_Disco").TimeLabel.Text == "4:51" or pill("Theme_Disco").TimeLabel.Text == "4:52"), `son emblème et son temps ({pill("Theme_Disco").TimeLabel.Text})`)
	check(pill("Theme_Disco").Bubble.BubbleName.Text == "DISCO" and pill("Theme_Disco").Bubble.BubbleLine.Text == "×1.5 SPEED · ×1.5 CASH" and pill("Theme_Disco").Bubble.BubbleTimer.Text == pill("Theme_Disco").TimeLabel.Text .. " LEFT", `sa bulle ({pill("Theme_Disco").Bubble.BubbleLine.Text})`)
	-- Places.
	local night, jump, bar = drawn(OBJ.Night), if OBJ.Jump then drawn(OBJ.Jump) else nil, drawn(OBJ.Hotbar)
	if SIZE ~= "tablette" then
		local off = 0
		for i = 1, 4 do off = math.max(off, math.abs((icon or { 0, 0, 0, 0 })[i] - ICON[i])) end
		check(off < 0.8, `icône à sa place ({say(icon)}, attendu {say(ICON)})`)
	end
	check(time and time[2] >= icon[4] and near((time[1] + time[3]) / 2, (icon[1] + icon[3]) / 2, 0.6), `le temps dessous, au milieu ({say(time)})`)
	if SIZE == "tel" then check(near(time[2], 352, 0.6) and near(time[4], 364, 0.6), `temps de y 352 à 364 ({say(time)})`) end
	if SIZE == "pc" then check(near(time[2], 965, 0.6) and near(time[4], 987, 0.6) and near(night[2], 1016, 0.6), `temps de y 965 à 987, « Night in » pas bougé ({say(time)} ; {say(night)})`) end
	local function clear(label, a, b, gap) check(a == nil or b == nil or a[1] >= b[3] + gap - 0.6 or b[1] >= a[3] + gap - 0.6 or a[2] >= b[4] + gap - 0.6 or b[2] >= a[4] + gap - 0.6, `{label} : {gap} px au moins ({say(a)} ; {say(b)})`) end
	clear("icône et bouton de saut", icon, jump, 8)
	clear("temps et bouton de saut", time, jump, 8)
	clear("temps et « Night in »", time, night, if TOUCH then 0 else 8)
	clear("icône et « Night in »", icon, night, 2)
	clear("« Night in » et bouton de saut", night, jump, 8)
	if SIZE == "tel" then check(near(night[3], 741, 0.6) and near(night[4], 311, 0.6), `« Night in » au-dessus ({say(night)})`) end
	-- Boosts du joueur à gauche ; trois cases au téléphone, puis « +N ».
	P1:SetAttribute("CashX2Until", EPOCH + now() + 500)
	watch(1.2)
	check(icons() == "Theme_Disco Boost_CashX2" or icons() == "Theme_Disco Boost_Cash", `un boost du joueur : à gauche de l'événement ({icons()})`)
	local second = string.split(icons(), " ")[2]
	local left = pillRect(second)
	check(left and near(left[3], icon[1] - 6, 0.7) and pill(second):FindFirstChild("TimeLabel") == nil, `6 px à gauche, sans temps dessous ({say(left)})`)
	P1:SetAttribute("SpeedX2Until", EPOCH + now() + 500)
	Workspace:SetAttribute("GuardsSleepEndsAt", EPOCH + now() + 500)
	P1:SetAttribute("PersonalLuck", 3) P1:SetAttribute("PersonalLuckEndsAt", EPOCH + now() + 500)
	watch(1.2)
	local shown = string.split(icons(), " ")
	local want = ({ tel = 3, petit = 2, encoche = 3, tablette = 3 })[SIZE] -- barre d'outils : 2 à 667 px, 3 sur la tablette
	if want then
		check(#shown == want and shown[1] == "Theme_Disco" and shown[want] == "More", `{want} cases, la dernière « +N » ({icons()})`)
		local more = pill("More")
		check(more.FactorLabel.Text == `+{5 - (want - 1)}` and more.Icon.Visible == false and string.find(more.Bubble.BubbleLine.Text, " · ", 1, true) ~= nil, `« {more.FactorLabel.Text} », et sa bulle dit lesquelles ({more.Bubble.BubbleLine.Text})`)
		clear("dernière case et barre d'outils", drawn(more), bar, 8)
	else
		check(#shown == 5, `ailleurs, toutes ({icons()})`)
		clear("dernière case et barre d'outils", drawn(pill(shown[#shown])), bar, 8)
	end
	for _, key in shown do clear(`pastille {key} et bouton de saut`, drawn(pill(key)), jump, 8) end
	if want and SIZE ~= "tablette" then
		OBJ.Hotbar.Visible = false
		watch(1.2)
		check(#string.split(icons(), " ") == 3, `sans barre d'outils : trois cases au plus ({icons()})`)
		OBJ.Hotbar.Visible = true
		watch(1.2)
	end
	-- Bulle : au survol, ou au toucher.
	local hit = pill("Theme_Disco").Hit
	if TOUCH and SIZE ~= "tele" then hit.Activated:Fire() else hit.MouseEnter:Fire() end
	check(C.EventPillsController.GetState().Open == "Theme_Disco" and pill("Theme_Disco").Bubble.Visible, "la bulle s'ouvre")
	if TOUCH and SIZE ~= "tele" then hit.Activated:Fire() else hit.MouseLeave:Fire() end
	for _, name in { "CashX2Until", "SpeedX2Until", "PersonalLuck", "PersonalLuckEndsAt" } do P1:SetAttribute(name, nil) end
	Workspace:SetAttribute("GuardsSleepEndsAt", nil)
	-- Fin : la pastille part, rien ne revient en haut.
	party(nil)
	local fin = watch(5)
	check(icons() == "" and at(fin, "Event") == 0 and at(fin, "Row") == 0, `fin de l'événement : plus rien ({icons()})`)
	-- Une heure et plus : « 1h ».
	party("MeteorShower", 5400)
	watch(8)
	check(pill("Theme_MeteorShower").TimeLabel.Text == "1h", `1 h 30 : « {pill("Theme_MeteorShower").TimeLabel.Text} »`)
	-- Camion pendant l'événement : son annonce après sa scène, sa zone, sa pastille ; deux événements, deux pastilles.
	SCENE.on = true
	truck(3, 120)
	check(at(watch(4), "Event") == 0 and icons() == "Theme_MeteorShower", `scène du camion : ni annonce ni pastille ({icons()})`)
	SCENE.on = false
	local t = watch(8)
	check(at(t, "Event") > 5.9 and pop.EventTitle.Text == "TRUCK CRASH!" and pop.ActionText.Text == "GO TO ZONE 3!", `après la scène : « {pop.EventTitle.Text} » « {pop.ActionText.Text} »`)
	check(pop.BoostList.Visible == false, "camion : pas de boosts")
	check(icons() == "Theme_MeteorShower Truck" and (pill("Truck").TimeLabel.Text == "1:48" or pill("Truck").TimeLabel.Text == "1:49") and pill("Truck").Bubble.BubbleLine.Text == "ZONE 3 · 18.3K / 30K", `une pastille chacun ({icons()}, {pill("Truck").TimeLabel.Text}, {pill("Truck").Bubble.BubbleLine.Text})`)
	truck(nil)
	watch(1.2)
	check(icons() == "Theme_MeteorShower", "camion cassé : sa pastille part")
	-- Fourgon : annoncé ici, plus dans UI_EventBanner.
	van(150)
	local v = watch(8)
	check(at(v, "Event") > 5.9 and at(v, "Van") == 0 and pop.EventTitle.Text == "ARMORED VAN!" and pop.ActionText.Text == "HIT IT TOGETHER!", `fourgon ({pop.EventTitle.Text}, bannière {at(v, "Van")} s)`)
	check(icons() == "Theme_MeteorShower Van", `sa pastille ({icons()})`)
	van(nil)
	party(nil)
	watch(2)
	-- Coffre, scène coupée : dès VaultZone, une seconde avant lui ; sa pastille quand il est là.
	vaultScene = false
	vault("Position", Vector3.new(1, 2, 3)) vault("Zone", 9)
	local early = watch(1)
	check(at(early, "Event") > 0.8 and pop.ActionText.Text == "BREAK IT IN ZONE 9!" and pop.EventTimer.Text == "3 min", `coffre annoncé dès VaultZone ({at(early, "Event")} s, {pop.ActionText.Text}, {pop.EventTimer.Text})`)
	vault("EndsAt", EPOCH + now() + 180) vault("HP", 2.7e9) vault("MaxHP", 2.7e9)
	watch(7)
	check(icons() == "Vault" and pill("Vault").Bubble.BubbleLine.Text == "ZONE 9 · 2.7B / 2.7B", `sa pastille ({icons()})`)
	vault("EndsAt", nil) vault("HP", nil) vault("MaxHP", nil)
	watch(1.2)
	check(icons() == "", "coffre ouvert : sa pastille part, même si VaultZone reste")
	vault("Position", nil) vault("Zone", nil)
	watch(2)
	-- Sans ces attributs : la zone de Config/FortuneTower.
	vault("EndsAt", EPOCH + now() + 180) vault("HP", 9) vault("MaxHP", 9)
	watch(1)
	check(pop.ActionText.Text == "BREAK IT IN ZONE 6!", `sans VaultZone : {pop.ActionText.Text}`)
	-- Avec la chute du coffre (Features.VaultCutscene, autre équipe) : annoncé 2,95 s après son arrivée.
	quiet()
	vaultScene = true
	vault("Position", Vector3.new(1, 2, 3)) vault("Zone", 9)
	local before1 = watch(1)
	vault("SpawnedAt", EPOCH + now()) vault("EndsAt", EPOCH + now() + 180) vault("HP", 9) vault("MaxHP", 9)
	local fallAt = nil
	local fall = watch(5, function(t3, rects) if rects.Event then fallAt = fallAt or t3 end end)
	check(at(before1, "Event") == 0 and fallAt and near(fallAt, 3.1, 0.2) and icons() == "", `chute jouée : l'annonce après elle ({fallAt} s, {icons()})`)
	vaultScene = false
	quiet()
	-- Un vol en cours : pas d'annonce, la pastille tout de suite ; un vol qui commence : l'annonce s'en va.
	P1:SetAttribute("Carrying", "x")
	party("Disco", 300)
	local carry = watch(2)
	check(at(carry, "Event") == 0 and icons() == "Theme_Disco" and select(2, pillRect("Theme_Disco")) ~= nil, `pendant un vol : la pastille seule ({icons()})`)
	P1:SetAttribute("Carrying", nil)
	quiet()
	party("Disco", 300)
	watch(2)
	P1:SetAttribute("Carrying", "x")
	local cut = watch(2)
	check(at(cut, "Event") < 0.45 and at(cut, "Event") > 0.2 and flying() == nil and icons() == "Theme_Disco", `un vol commence : elle remonte ({at(cut, "Event")} s), la pastille est là`)
	P1:SetAttribute("Carrying", nil)
	quiet()
	-- Un vol qui commence pendant que l'annonce attend la fin d'un message : pas d'annonce du tout.
	ACT.Announce.on()
	party("Disco", 300)
	watch(1.5)
	P1:SetAttribute("Carrying", "x")
	local queued = watch(8)
	check(at(queued, "Event") == 0 and icons() == "Theme_Disco", `vol pendant l'attente : la pastille seule ({at(queued, "Event")} s, {icons()})`)
	P1:SetAttribute("Carrying", nil)
	quiet()
	-- Boosts de l'admin : un seul, puis plusieurs ensemble.
	boost("Luck", 2, 300)
	local one = watch(8)
	check(at(one, "Event") > 5.9 and pop.EventTitle.Text == "LUCK TIME!" and pop.BoostList.Boost_Luck.Pop.FactorLabel.Text == "×2" and icons() == "Abuse_Luck" and pill("Abuse_Luck").TimeLabel.Visible, `un boost d'admin ({pop.EventTitle.Text}, {icons()})`)
	quiet()
	boost("Luck", 2, 300) boost("Cash", 2, 300) boost("Speed", 2, 300)
	local many = watch(5)
	check(at(many, "Event") > 4 and EVENT_TOP.StartBoosts3.Visible and icons() == "", `trois ensemble : une annonce ({icons()})`)
	many = watch(4)
	check(at(many, "Event") < 2.6 and #string.split(icons(), " ") == (if SIZE == "petit" then 2 else 3), `… puis trois pastilles ({icons()})`)
	-- L'annonce suivante descend pendant que la première file.
	quiet()
	party("Disco", 300) watch(0.1) truck(4, 120)
	local titles, free = {}, 0
	local both = watch(15, function(t2, rects)
		if rects.Event then titles[pop.EventTitle.Text] = (titles[pop.EventTitle.Text] or 0) + IMAGE end
		if t2 > 1 and t2 < 12 and not rects.Event then free += IMAGE end
	end)
	check((titles["DISCO PARTY!"] or 0) > 5.9 and (titles["TRUCK CRASH!"] or 0) > 5.9 and free < 0.7, `deux événements : 6 s chacun, à la suite ({free} s sans annonce)`)
	-- Relancé avec une autre fin : pas de seconde annonce, le temps change.
	theme[2] = EPOCH + now() + 1000 publish()
	check(at(watch(3), "Event") == 0, "relancé : pas de seconde annonce")
	-- Une fenêtre ouverte à la fin de l'annonce : la pastille est là quand elle se ferme.
	quiet()
	party("Disco", 300)
	watch(3)
	HudMask.Push("Fenetre", { KeepScreens = {} })
	watch(5)
	HudMask.Pop("Fenetre")
	watch(1.1)
	check(select(2, pillRect("Theme_Disco")) ~= nil and seen("Event") == nil, "fenêtre ouverte pendant l'annonce : pastille et temps ensuite")
	-- Mouvements réduits : fondu, aucun vol.
	quiet()
	GUI_SERVICE.ReducedMotionEnabled = true
	party("Disco", 300)
	local moved, flew, faded = 0, false, false
	local start = nil
	watch(9, function(_, rects)
		if rects.Event then start = start or rects.Event[2] moved = math.max(moved, math.abs(rects.Event[2] - start)) end
		flew = flew or flying() ~= nil
		faded = faded or (pop.EventTitle.TextTransparency > 0.1 and pop.EventTitle.TextTransparency < 0.9)
	end)
	check(moved < 0.1 and not flew and faded and icons() == "Theme_Disco", `mouvements réduits : fondu sur place, pastille ({moved} px)`)
	check(pop.EventTitle.TextTransparency == 0, "… transparences rendues")
	noErrors()
	summary()
	return
end

---------------------------------------------------------------- coffre : ce que posent les vrais FortuneTowerService et EventTopService
-- RELEVE[« allume » | « coupe »] = { { s, nom, valeur } } : banc vault2512, partie « releve » ; annoncé à 0, cassé à 20 s.
if MODE == "coffre" then
	local pop = EVENT_TOP.StartEvent.Pop
	local function replay(state, untilAt) -- rejoue le relevé à partir de maintenant ; rend l'heure d'arrivée, en s
		local from, spawned = now(), nil
		for _, line in RELEVE[state] do
			local at_, name, text = line[1], line[2], line[3]
			if untilAt and at_ > untilAt then continue end
			local value = if text == "-" then nil elseif text == "V" then Vector3.new(640, 0, 0) elseif string.sub(text, 1, 1) == "@" then EPOCH + from + tonumber(string.sub(text, 2)) else tonumber(text)
			if name == "VaultSpawnedAt" and value then spawned = at_ end
			taskLib.delay(at_, function() Workspace:SetAttribute(name, value) end)
		end
		return spawned
	end
	local function first(seconds)
		local at_, last, ins, was = nil, nil, 0, false
		watch(seconds, function(t, rects)
			local on = rects.Event ~= false
			if on and not was then ins += 1 at_ = at_ or t end
			if on then last = t end
			was = on
		end)
		return at_, last, ins
	end
	check(#RELEVE.allume >= 12 and #RELEVE.coupe >= 10, "relevés présents")
	-- Scène allumée, caméra prise ou non : jamais avant la fin de la chute, 2,95 s après l'arrivée.
	for _, camera in { true, false } do
		quiet()
		vaultScene = true
		local spawned = replay("allume")
		check(spawned ~= nil and near(spawned, 1, 0.12), `il arrive une seconde après son annonce ({spawned})`)
		if camera then
			taskLib.delay(spawned, function() SCENE.on = true end)
			taskLib.delay(spawned + 2.95, function() SCENE.on = false end)
		end
		local start, last, times = first(19)
		local label = if camera then "caméra prise" else "sans caméra"
		check(start and start >= spawned + 2.95 and start <= spawned + 3.3, `{label} : l'annonce à la fin de la chute ({start}, arrivé à {spawned})`)
		check(times == 1 and last - start > 5.9 and pop.ActionText.Text == "BREAK IT IN ZONE 5!" and pop.EventTimer.Text == "3 min", `{label} : une seule, 6 s, sa zone ({pop.ActionText.Text}, {pop.EventTimer.Text})`)
		check(icons() == "Vault" and pill("Vault").Bubble.BubbleLine.Text == "ZONE 5 · 2.7B / 2.7B", `{label} : puis sa pastille ({icons()})`)
		watch(3.5)
		check(icons() == "" and seen("Event") == nil, `{label} : cassé, plus rien`)
	end
	-- Scène coupée : tout de suite.
	quiet()
	vaultScene = false
	replay("coupe")
	local start, _, times = first(19)
	check(start and start < 0.35 and times == 1, `scène coupée : dès VaultZone ({start})`)
	-- Le même coffre relancé aussitôt : le VaultEndsAt d'avant traîne encore, l'annonce attend quand même la nouvelle chute.
	quiet()
	vaultScene = true
	vault("EndsAt", EPOCH + now() + 100)
	local spawned = replay("allume", 15)
	taskLib.delay(0.4, function() if Workspace:GetAttribute("VaultSpawnedAt") == nil then vault("EndsAt", nil) end end)
	start = first(6)
	check(start and start >= spawned + 2.95, `ancien VaultEndsAt encore là : pas pendant la chute ({start})`)
	-- Annonce retirée avant l'arrivée (un camion, la nuit), refaite 3 s après : une seule annonce, après la chute.
	quiet()
	vaultScene = true
	vault("Zone", 5) vault("Position", Vector3.new(640, 0, 0))
	watch(0.9)
	vault("Zone", nil) vault("Position", nil)
	watch(3)
	spawned = replay("allume", 15)
	start, _, times = first(14)
	check(start and start >= spawned + 2.95 and start <= spawned + 3.3 and times == 1, `annoncé deux fois, venu une : une seule annonce ({start}, {times})`)
	noErrors()
	summary()
	return
end

---------------------------------------------------------------- arrivee : joueur arrivé pendant l'événement (START lance tout avant)
if MODE == "arrivee" then
	local r = watch(9)
	check(at(r, "Event") == 0 and flying() == nil, "aucune annonce")
	check(icons() == "Theme_Disco Truck Vault" or icons() == "Theme_Disco Vault Truck", `les pastilles seules ({icons()})`)
	local icon, time = pillRect("Theme_Disco")
	check(icon ~= nil and time ~= nil, "avec leur temps")
	if TOUCH and OBJ.Jump == nil then -- le bouton de saut de Roblox arrive plus tard, plus à gauche que prévu
		addJump()
		OBJ.Jump.Position = UDim2.new(1, -130, 1, -90)
		PLAYER_GUI.DescendantAdded:Fire(OBJ.Jump)
		watch(1.2)
		local jump, night = drawn(OBJ.Jump), drawn(OBJ.Night)
		icon = pillRect("Theme_Disco")
		check(near(jump[1] - icon[3], 8, 0.6) and near(jump[1] - night[3], 8, 0.6), `bouton de saut arrivé après : 8 px gardés, pastille et « Night in » ({say(jump)} ; {say(icon)} ; {say(night)})`)
	end
	noErrors()
	summary()
	return
end

---------------------------------------------------------------- ensemble : zones, événements et toutes les autres cartes
if MODE == "ensemble" then
	quiet()
	do -- REVENGE : sa bande des autres voleurs, dessous, compte dans la carte quand elle est montrée (L-1052)
		local TopSpace = requireModule(UI_FOLDER.TopSpace, "client")
		local gui = screenOf("UI_Revenge", true)
		local panel = top("Panel", gui, UDim2.new(0.5, 0, 0, 60), UDim2.fromOffset(300, 80))
		local others = new("Frame", { Name = "Others", Visible = false, Position = UDim2.new(0, 0, 1, 6), Size = UDim2.new(1, 0, 0, 40) }, panel)
		local gui2 = screenOf("UI_Sonde", true)
		local probe = top("Sonde", gui2, UDim2.new(0.5, 0, 0, 100), UDim2.fromOffset(200, 20))
		local alone = TopSpace.Below(probe, probe.Position).Y.Offset
		others.Visible = true
		local both = TopSpace.Below(probe, probe.Position).Y.Offset
		check(alone == 148 and both == 194, `sous REVENGE : 8 px sous le panneau, puis sous la bande ({alone}, {both})`)
		gui:Destroy() gui2:Destroy()
	end
	if V4_ZONE and V4_EVENT then
		-- D'une zone à l'autre pendant une disco : jamais de coupure sèche. « Coupure » : une carte entière qui arrive ou part d'une image à l'autre.
		local function jumps(seconds)
			local worst, previous, off = 0, {}, 0
			local r = watch(seconds, function(_, rects)
				for _, name in { "Zone", "Event" } do
					local now_ = rects[name] and rects[name][4] or 0
					local copy = if name == "Zone" then PLAYER_GUI.UI_ZoneBanner:FindFirstChild("BannerOut") else nil
					local old = if copy then drawn(copy) else nil
					now_ = math.max(now_, if old then old[4] else 0) -- l'ancienne, tant qu'elle monte
					if previous[name] then worst = math.max(worst, math.abs(now_ - previous[name])) end
					previous[name] = now_
				end
			end)
			return worst, r, off
		end
		party("Disco", 300)
		watch(2)
		enterZone(2)
		local worst, r = jumps(3)
		local limit = if WIDE then 150 else 75 -- px en une image, à pleine vitesse d'entrée
		check(at(r, "Event") > 0.3 and at(r, "Event") < 0.62 and at(r, "Zone") > 2.4, `une zone pendant l'annonce : elle la remplace ({at(r, "Event")} s, {at(r, "Zone")} s)`)
		check((r.over["Zone+Event"] or 0) <= 0.24, `elles se croisent, sans rester l'une sur l'autre ({r.over["Zone+Event"] or 0} s)`)
		check(worst < limit, `sans coupure sèche (au plus {worst} px en une image)`)
		check(icons() == "Theme_Disco", `l'événement est en bas à droite ({icons()})`)
		enterZone(3)
		worst, r = jumps(3)
		check(worst < limit and at(r, "Zone") > 2.6, `zone suivante pendant la disco ({worst} px, {at(r, "Zone")} s)`)
		watch(3)
		check(seen("Event") == nil and seen("Zone") == nil and seen("Row") == nil, "puis le haut est vide")
		-- Un événement pendant une entrée de zone.
		quiet()
		enterZone(4)
		watch(1.5)
		truck(4, 100)
		worst, r = jumps(3)
		check(at(r, "Zone") < 0.45 and at(r, "Event") > 2.6 and worst < limit * 1.4 and (r.over["Zone+Event"] or 0) <= 0.24, `un événement pendant une zone : il la remplace ({at(r, "Zone")} s, {at(r, "Event")} s, {worst} px)`)
		watch(5)
		-- Un message du serveur attend toujours, dans les deux sens.
		quiet()
		ACT.Announce.on()
		watch(1)
		enterZone(5)
		check(at(watch(2), "Zone") == 0, "message du serveur à l'écran : pas d'entrée de zone, comme avant")
	end
	local LIMIT = { ["Run+Theft"] = 0.11, ["Run+Timer"] = 0.07, ["Admin+Timer"] = 0.11, ["Admin+Theft"] = 0.17, ["Admin+Secured"] = 0.11, ["Admin+Offer"] = 0.21,
		["Zone+Event"] = 0.24, -- elles se croisent : demandé (l'une monte, l'autre descend)
		["Event+Secured"] = 0.21 } -- mesuré pareil avec l'écran d'aujourd'hui
	-- Défauts d'aujourd'hui, gardés avec l'écran d'aujourd'hui (« exactement comme avant ») ; l'écran neuf n'en a pas.
	LIMIT["Event+Offer"] = if V4_EVENT then 0.04 else 4
	if not V4_ZONE then LIMIT["Zone+Offer"] = 0.27 end
	local NAMES = { "Run", "Admin", "Zone", "Event", "Bar", "Announce", "Theft", "Secured", "Offer", "Wanted", "Timer" }
	local played = 0
	for _, a in NAMES do
		for _, b in NAMES do
			if a == b or (a ~= "Zone" and a ~= "Event" and b ~= "Zone" and b ~= "Event") then continue end
			quiet(12)
			ACT[a].on()
			local first = nil
			if a == "Offer" then
				for _ = 1, 45 / IMAGE do step(IMAGE) if seen("Offer") then break end end
				first = watch(1)
			else
				first = watch(1.6)
			end
			ACT[b].on()
			local second = watch(4)
			if ACT[a].off then ACT[a].off() end
			local third = watch(5)
			played += 1
			for _, r in { first, second, third } do
				for key, t in r.over do
					local x, y = string.match(key, "^(%a+)%+(%a+)$")
					if x == "Row" or y == "Row" or x == "Bar" or y == "Bar" then continue end -- hautecran
					check(t <= (LIMIT[key] or 0.1), `{a} puis {b} : {key} l'un sur l'autre {math.floor(t * 100) / 100} s`)
				end
			end
		end
	end
	check(played == 38, `38 suites jouées ({played})`)
	noErrors()
	summary()
	return
end
error("mode inconnu " .. tostring(MODE))

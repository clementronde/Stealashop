---------------------------------------------------------------- hautecran : scénarios (voir run.sh)
P2 = new("Player", { Name = "Bob", UserId = 55, DisplayName = "Bob" })
P2.Parent = Players
local IMAGE = 1 / 30
local function boost(seconds) -- la rangée des événements : un boost d'admin déjà en cours à l'arrivée, donc sans annonce
	Workspace:SetAttribute("AdminAbuseFactor_Speed", if seconds then 2 else nil)
	Workspace:SetAttribute("AdminAbuseEndsAt_Speed", if seconds then EPOCH + now() + seconds else nil)
	Workspace:SetAttribute("AdminAbuseList", if seconds then "Speed" else nil)
end
boost(1e6)
P1:SetAttribute("ShownSpeed", 500)
P1:SetAttribute("Cash", 0)
for _, name in { "HudController", "UiFeelController", "ChaseController", "ChaseFeelController", "UnlockBannerController", "AnnounceController", "AdminAnnouncementController", "ZoneBannerController", "EventTopController", "TreadmillGoalController", "WantedController", "TheftAlertController", "EventBannerController" } do
	C[name] = requireModule(CONTROLLERS:FindFirstChild(name), "client")
	taskLib.spawn(C[name].Start)
end
local Heist = requireModule(HEIST_MODULE, "client")
step(3)

-- Ce qu'on voit : écran allumé, élément et parents visibles, taille non nulle, pas transparent. Rend gauche, haut, droite, bas.
local function drawn(object)
	local node = object
	while node and node.ClassName ~= "ScreenGui" do
		if node.Visible == false then return nil end
		node = node.Parent
	end
	if node == nil or not node.Enabled then return nil end
	local at, size = object.AbsolutePosition, object.AbsoluteSize
	if size.X < 1 or size.Y < 1 then return nil end
	return { at.X, at.Y + BAR, at.X + size.X, at.Y + size.Y + BAR } -- px de l'écran entier
end
local function union(object)
	local all = nil
	for _, child in object:GetChildren() do
		local r = if child:IsA("GuiObject") then drawn(child) else nil
		if r then all = if all then { math.min(all[1], r[1]), math.min(all[2], r[2]), math.max(all[3], r[3]), math.max(all[4], r[4]) } else r end
	end
	return all
end
local function seen(name)
	if name == "Bar" then
		local bar = PLAYER_GUI.UI_HUD:FindFirstChild("NextZoneGoal")
		return if bar then drawn(bar) else nil
	elseif name == "Zone" then
		return if C.ZoneBannerController.GetState().Alpha > 0 then drawn(OBJ.Zone) else nil
	elseif name == "Row" or name == "Admin" or name == "Wanted" then
		return union(OBJ[name])
	end
	return drawn(OBJ[name])
end
local ALL = { "Run", "Admin", "Zone", "Van", "Bar", "Row", "Announce", "Theft", "Secured", "Offer", "Wanted", "Timer" }
local function touch(a, b) -- 4 px de marge en hauteur : bords vides des cadres
	return a[1] < b[3] - 1 and b[1] < a[3] - 1 and a[2] < b[4] - 4 and b[2] < a[4] - 4
end
-- Joue `seconds` ; rend le temps de recouvrement de chaque paire et le temps à l'écran de chacun.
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

local ACT = {
	Run = { on = function() NetServer.Server.ChaseState:Fire(P1, true, nil) end, off = function() NetServer.Server.ChaseState:Fire(P1, false) end },
	Admin = { on = function() C.AdminAnnouncementController.Show("Hello everyone", 5, 7, "Alex") end, off = function() C.AdminAnnouncementController.Clear(7) end },
	Zone = { on = function() C.ZoneBannerController.Show(2) end },
	Van = { on = function() Workspace:SetAttribute("ArmoredVanEndsAt", EPOCH + now() + 60) Workspace:SetAttribute("ArmoredVanState", "Road") end, off = function() Workspace:SetAttribute("ArmoredVanState", nil) end },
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
	for _ = 1, math.floor((seconds or 8) / IMAGE) do step(IMAGE) end
end

requireModule(CONTROLLERS.ZoneGateController, "client").zone = 2
local function at(r, name) return math.floor((r.time[name] or 0) * 100 + 0.5) / 100 end
local function noErrors()
	for _, l in LOG do
		if l.kind == "WARN" and not string.find(l.text, "NightCountdown", 1, true) and not string.find(l.text, "vigile introuvable", 1, true) then check(false, `avertissement : {l.text}`) end
	end
	check(true, "aucun avertissement des contrôleurs")
end
local zoneState = C.ZoneBannerController.GetState

---------------------------------------------------------------- paires : A arrive, B arrive 1,2 s après, puis A s'en va
if MODE == "paires" then
	-- Du plus fort au plus faible (note de Clément) ; puis les autres cartes du haut.
	local NAMES = { "Run", "Admin", "Zone", "Van", "Bar", "Announce", "Theft", "Secured", "Offer", "Wanted", "Timer" }
	-- { temps de A avec B (s), temps de B avec A, temps de B une fois A parti } : « 0 » au plus 2 images, « + » au moins 2,3 s sur 3 ;
	-- « ~ » : rien de demandé ici (la carte a sa propre durée, ou ses propres règles d'avant).
	local WANT = {
		["Run>Admin"] = "+ 0 +", ["Admin>Run"] = "0 + ~", -- l'annonce attend la fin de RUN! ; RUN! la coupe
		["Run>Zone"] = "+ 0 0", ["Zone>Run"] = "0 + ~", -- entrée perdue
		["Run>Van"] = "+ 0 +", ["Van>Run"] = "0 + ~",
		["Run>Bar"] = "+ 0 +", ["Bar>Run"] = "0 + ~",
		["Admin>Zone"] = "+ 0 0", ["Zone>Admin"] = "+ ~ +", -- l'annonce attend la fin de l'entrée
		["Admin>Van"] = "+ 0 +", ["Van>Admin"] = "0 + ~",
		["Admin>Bar"] = "+ 0 ~", ["Bar>Admin"] = "0 + ~",
		["Zone>Van"] = "+ ~ +", ["Van>Zone"] = "0 + ~",
		["Zone>Bar"] = "+ ~ +", ["Bar>Zone"] = "0 + ~",
		["Van>Bar"] = "+ 0 +", ["Bar>Van"] = "0 + ~",
		-- les autres cartes : leurs règles d'avant
		["Run>Theft"] = "+ + +", ["Theft>Run"] = "+ + ~", -- l'alerte de vol n'est jamais cachée : sous RUN!
		["Zone>Theft"] = "0 + +", ["Theft>Zone"] = "+ 0 0",
		["Zone>Secured"] = "0 ~ ~", ["Secured>Zone"] = "~ 0 0",
		["Zone>Timer"] = "0 + +", ["Timer>Zone"] = "+ 0 +", -- l'entrée attend la fin du chrono
		["Zone>Wanted"] = "+ ~ +", ["Wanted>Zone"] = "+ 0 0",
		["Zone>Announce"] = "+ ~ +", ["Announce>Zone"] = "~ 0 0",
		["Zone>Offer"] = "+ 0 +", ["Offer>Zone"] = "0 + ~",
		["Run>Wanted"] = "+ 0 +", ["Wanted>Run"] = "0 + ~",
		["Run>Offer"] = "+ 0 ~", ["Offer>Run"] = "0 + ~",
	}
	local ORDER = { Run = true, Admin = true, Zone = true }
	-- Secondes permises, au plus (2 images sinon) : RUN! qui grossit pendant que l'alerte de vol descend ; sur PC, la ligne de l'admin
	-- est juste sous ces cartes, qui la frôlent en arrivant ou en partant (places d'avant).
	local LIMIT = { ["Run+Theft"] = 0.11, ["Run+Timer"] = 0.07, ["Admin+Timer"] = 0.11, ["Admin+Theft"] = 0.17, ["Admin+Secured"] = 0.11, ["Admin+Offer"] = 0.21 }
	local seenPairs = 0
	for pass = 1, 2 do
		local label = if pass == 1 then "avec la rangée" else "sans la rangée"
		if pass == 2 then boost(nil) quiet(4) end
		for _, a in NAMES do
			for _, b in NAMES do
				if a == b then continue end
				quiet(8)
				ACT[a].on()
				local first
				if a == "Offer" then -- une proposition au plus toutes les 30 s : on l'attend
					for _ = 1, 45 / IMAGE do
						step(IMAGE)
						if seen("Offer") then break end
					end
					first = watch(1)
				else
					first = watch(1.2)
				end
				check(at(first, a) > 0.9 or (a == "Offer" and at(first, a) > 0.5), `{label}, {a} seul : à l'écran ({at(first, a)} s)`)
				ACT[b].on()
				local rowUnder, rowTime = 0, 0
				local second = watch(3, function(_, rects)
					if rects.Row then rowTime += IMAGE end
					if rects.Row and (rects.Run or rects.Admin or rects.Zone) then rowUnder += IMAGE end
				end)
				if ACT[a].off then ACT[a].off() end
				local third = watch(3, function(_, rects)
					if rects.Row and (rects.Run or rects.Admin or rects.Zone) then rowUnder += IMAGE end
				end)
				seenPairs += 1
				-- 1. Jamais l'un sur l'autre : RUN!, annonce d'admin et entrée de zone contre tout ; la barre contre tout sauf la rangée,
				-- qu'elle croise en descendant (comme avant). RUN! qui grossit sur l'alerte de vol : le temps qu'elle descende.
				for _, r in { first, second, third } do
					for key, t in r.over do
						local x, y = string.match(key, "^(%a+)%+(%a+)$")
						local limit = LIMIT[key] or 0.07
						if ORDER[x] or ORDER[y] or ((x == "Bar" or y == "Bar") and x ~= "Row" and y ~= "Row") or key == "Row+Wanted" then
							check(t <= limit, `{label}, {a} puis {b} : {key} l'un sur l'autre {math.floor(t * 100) / 100} s`)
						end
					end
				end
				check(rowUnder <= 0.07, `{label}, {a} puis {b} : la rangée se cache pour RUN!, l'admin et la zone ({rowUnder} s)`)
				-- 2. Qui passe devant.
				local want = WANT[`{a}>{b}`]
				if want then
					local got = { at(second, a), at(second, b), at(third, b) }
					for i, sign in string.split(want, " ") do
						local what = `{label}, {a} puis {b} : {({ a .. " avec " .. b, b .. " avec " .. a, b .. " après " .. a })[i]}`
						if sign == "0" then check(got[i] <= 0.07 or (a == "Offer" and i == 1 and got[i] <= 0.5), `{what} : caché ({got[i]} s)`) end
						if sign == "+" then check(got[i] >= 2.3, `{what} : à l'écran ({got[i]} s)`) end
					end
				end
				if pass == 1 and not (b == "Zone" and at(third, "Zone") > 2) then check(at(third, "Row") > 0 or at(third, "Run") + at(third, "Admin") > 2.5, `{label}, {a} puis {b} : la rangée est revenue`) end
			end
		end
	end
	check(seenPairs == 220, `220 suites jouées ({seenPairs})`)
	-- 3. L'objet ramené à l'instant où la poursuite s'arrête : il prend la place de RUN!.
	for _, gap in { 0, 0.1, 0.25 } do
		quiet(8)
		ACT.Run.on()
		watch(1.5)
		ACT.Run.off()
		if gap > 0 then watch(gap) end
		ACT.Secured.on()
		local r = watch(3)
		check((r.over["Run+Secured"] or 0) == 0 and at(r, "Run") <= 0.07, `objet ramené {gap} s après la poursuite : RUN! lui laisse la place ({at(r, "Run")} s)`)
		check(at(r, "Secured") > 1.7, `… et il se voit en entier ({at(r, "Secured")} s)`)
	end
	noErrors()
	summary()
	return
end

---------------------------------------------------------------- partage (L-1050 point 14) : la rangée reste, sous l'entrée de zone
if MODE == "partage" then
	-- Bas de l'entrée de zone, relevé dans « seul » : 167,28 (PC), 120,5 (téléphone) ; la rangée 8 px plus bas, puis à sa place.
	local under, home, tall = if PC then 175.28 else 128.5, if PC then 14 else 8, if PC then 70.4 else 44
	local wrong, over, hidden = {}, 0, 0
	for zone = 1, 12 do
		quiet(5)
		C.ZoneBannerController.Show(zone)
		local during, after, bottom = nil, nil, nil
		local r = watch(4.6, function(t, rects)
			if rects.Zone and not rects.Row then hidden += IMAGE end
			if t > 1 and t < 3 then during, bottom = rects.Row, P1:GetAttribute("EventTopBottom") end
			after = rects.Row
		end)
		over = math.max(over, r.over["Zone+Row"] or 0)
		if not (during and near(during[2], under, 0.6) and near(during[4], under + tall, 0.6)) then table.insert(wrong, `zone {zone} : {during and during[2]} à {during and during[4]}`) end
		if not (bottom and near(bottom, if PC then 97.2 else 60, 0.1)) then table.insert(wrong, `zone {zone} : ce qui se tient sous la rangée ne bouge pas ({bottom})`) end
		if not (after and near(after[2], home, 0.6)) then table.insert(wrong, `zone {zone}, après : {after and after[2]}`) end
		if at(r, "Zone") < 3.85 then table.insert(wrong, `zone {zone} : l'entrée dure {at(r, "Zone")} s`) end
	end
	check(#wrong == 0, `douze zones : la rangée à {under} px, 8 sous l'entrée, puis de retour à {home} ({table.concat(wrong, " ; ")})`)
	check(over <= 0.07, `jamais l'une sur l'autre, au plus deux images quand l'entrée grossit ({over} s)`)
	check(hidden <= 12 * 0.07, `visible pendant toute l'entrée de zone ({hidden} s sans elle en douze passages)`)
	-- Avec chaque autre carte du haut, avant et après l'entrée de zone.
	for _, b in { "Run", "Admin", "Van", "Bar", "Announce", "Theft", "Secured", "Offer", "Wanted", "Timer" } do
		for _, zoneFirst in { true, false } do
			quiet(8)
			local label = if zoneFirst then `Zone puis {b}` else `{b} puis Zone`
			if zoneFirst then ACT.Zone.on() else ACT[b].on() end
			local first = watch(1.2)
			if zoneFirst then ACT[b].on() else ACT.Zone.on() end
			local alone = 0
			local touching: { [string]: number } = {}
			local second = watch(3, function(_, rects)
				if rects.Zone and rects.Row then
					for _, name in { "Zone", "Bar", "Announce", "Theft", "Secured", "Offer", "Wanted", "Timer", "Run", "Admin" } do
						if rects[name] and touch(rects.Row, rects[name]) then touching[name] = (touching[name] or 0) + IMAGE end
					end
				end
				if rects.Row and (rects.Run or rects.Admin) then alone += IMAGE end
			end)
			for name, t in touching do check(t <= 0.07, `{label} : la rangée touche {name} {math.floor(t * 100) / 100} s`) end
			check(alone <= 0.07, `{label} : la rangée se cache toujours pour RUN! et l'admin ({alone} s)`)
			check((first.over["Zone+Row"] or 0) + (second.over["Zone+Row"] or 0) <= 0.07, `{label} : jamais sur l'entrée de zone`)
			if ACT[b].off then ACT[b].off() end
			watch(5)
			local row = seen("Row")
			check(row ~= nil and near(row[2], home, 0.6), `{label} : la rangée est revenue à sa place ({row and row[2]})`)
		end
	end
	noErrors()
	summary()
	return
end

---------------------------------------------------------------- outils des parties suivantes
local run, zoneBanner = OBJ.Run, OBJ.Zone
local function scaleOf(object)
	local scale = object:FindFirstChildOfClass("UIScale")
	return if scale then scale.Scale else nil
end
local function inside(inside_) NetServer.Server.Wanted:Fire(P1, inside_[1], inside_[2], inside_[3], inside_[4] == true, if inside_[4] then ITEM.Id else nil) end
local function enter(id, name, holding) inside({ id, name, true, holding }) end
local function leave(id, name, holding) inside({ id, name, false, holding }) end
local function card(id) return OBJ.Wanted:FindFirstChild(`Wanted_{id}`) end
local function left(object) return object.AbsolutePosition.X end

---------------------------------------------------------------- trace : toutes les propriétés des écrans, image par image
if MODE == "trace" then
	local WATCHED = { "UI_Chase", "UI_ZoneBanner", "UI_AnnounceChat", "UI_Announce", "UI_TheftAlert", "UI_Escape", "UI_NextPurchase", "UI_HUD", "UI_Wanted", "UI_EventBanner", "UI_EventTop" }
	local KEYS = { "Enabled", "Visible", "Position", "Size", "AnchorPoint", "Rotation", "BackgroundTransparency", "ImageTransparency", "TextTransparency", "Transparency", "Text", "Image", "Scale", "TextColor3", "Color", "LayoutOrder" }
	local function put(value)
		if type(value) ~= "table" then return tostring(value) end
		local mt = getmetatable(value)
		if mt and mt.__type == "Color3" then return tostring(value) end
		if type(rawget(value, "X")) == "table" then return `{value.X.Scale},{value.X.Offset},{value.Y.Scale},{value.Y.Offset}` end
		return if mt and mt.__tostring then tostring(value) else "table"
	end
	local function hash(gui)
		local h = 0
		for _, object in { gui, table.unpack(gui:GetDescendants()) } do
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
			for _, name in WATCHED do table.insert(words, `{string.sub(name, 4)}={hash(PLAYER_GUI[name])}`) end
			print(`T {frame} {table.concat(words, " ")}`)
		end
	end
	for _, name in { "Zone", "Run", "Admin", "Theft", "Bar", "Announce", "Secured", "Timer", "Wanted" } do
		ACT[name].on() play(1)
	end
	for _, act in { "Run", "Theft", "Wanted", "Timer" } do ACT[act].off() play(1) end
	play(8)
	ACT.Zone.on() play(2) ACT.Admin.on() play(6)
	ACT.Offer.on() play(8) ACT.Zone.on() play(2) ACT.Run.on() play(2) ACT.Offer.off() ACT.Run.off() play(3)
	enter(55, "Bob", true) enter(56, "Cy") play(1) leave(55, "Bob") play(0.4) leave(56, "Cy") play(4)
	return
end

---------------------------------------------------------------- coupe : comme avant, attentes écrites à la main
if MODE == "coupe" then
	-- RUN! : 1,18 ; à la fin, les transparences reviennent d'un coup et l'écran sort par UI/Motion.
	ACT.Run.on()
	local peak = 0
	watch(0.5, function() peak = math.max(peak, scaleOf(run) or 0) end)
	check(near(peak, 1.297, 0.02), `RUN! grossit jusqu'à 1,18 (avec le rebond : {peak})`)
	ACT.Admin.on()
	step(0.5)
	check(PLAYER_GUI.UI_AnnounceChat.Root:FindFirstChild("Line_1") ~= nil, "l'annonce d'un admin n'attend pas la fin de RUN!")
	step(1)
	ACT.Run.off()
	step(0.1)
	check(run.Band.BackgroundTransparency == 0 and scaleOf(run) == nil and run.Rotation == 0, "fin de RUN! : le bandeau ne s'efface pas en fondu")
	step(0.3)
	check(PLAYER_GUI.UI_Chase.Enabled == false, "… l'écran est éteint")
	quiet(10)
	-- Entrée de zone : sous la rangée, en fondu, l'emblème jamais lu ; la rangée reste.
	ACT.Zone.on()
	local alphaAt = {}
	local r = watch(5, function(t) alphaAt[math.floor(t * 30 + 0.5)] = zoneState().Alpha end)
	check(near(alphaAt[5], 0.476, 0.05) and near(alphaAt[30], 1), `entrée de zone en fondu de 0,35 s ({alphaAt[5]})`)
	check(scaleOf(zoneBanner) == nil and zoneBanner.ZoneIcon.Visible == false and zoneBanner.Band.Body.UIGradient.Color.Keypoints[1] == "PIRATE", "emblème et couleur jamais lus")
	check(near(zoneBanner.AbsolutePosition.Y + BAR, if PC then 97.2 else 60, 0.1), `sous la rangée des événements ({zoneBanner.AbsolutePosition.Y + BAR})`)
	check(at(r, "Row") > 4.9 and near(at(r, "Zone"), 3.93, 0.07), `la rangée reste ({at(r, "Row")} s), l'entrée dure 3,95 s ({at(r, "Zone")} s)`)
	ACT.Admin.on()
	step(0.5)
	local line = PLAYER_GUI.UI_AnnounceChat.Root:FindFirstChild("Line_2")
	check(line ~= nil and line.AuthorLabel.Text == "Alex", "annonce d'un admin : « Alex », sans deux-points")
	quiet(10)
	-- WANTED : la carte disparaît d'un coup, 2,5 s après la croix ; le UIListLayout de Clément range.
	enter(55, "Bob") enter(56, "Cy")
	step(0.5)
	check(OBJ.Wanted:FindFirstChildOfClass("UIListLayout") ~= nil and near(left(card(55)), if PC then 847.5 else 345.84, 0.1), `WANTED : rangées par le UIListLayout ({left(card(55))})`)
	leave(55, "Bob")
	step(2.4)
	check(card(55) ~= nil and card(55).Cross.Visible and card(55):FindFirstChildOfClass("CanvasGroup") == nil, "carte barrée encore là, entière, 2,4 s après")
	step(0.2)
	check(card(55) == nil and near(left(card(56)), if PC then 905.25 else 385.42, 0.1), "partie d'un coup à 2,5 s, l'autre est au milieu")
	leave(56, "Cy")
	quiet(5)
	noErrors()
	summary()
	return
end

---------------------------------------------------------------- l'entrée de zone, douze zones
local CITIES = { "MINI MART", "PIRATE PORT", "CHRISTMAS VILLAGE", "PREHISTORIC VALLEY", "SPACE STATION", "ANCIENT GREECE", "JAPAN", "PET SHOP", "VIKING", "ANCIENT EGYPT", "KNIGHTS", "ATLANTIS" }
if MODE == "ancien" then
	-- Écran d'avant (ni emblème, ni attribut), interrupteurs allumés : son entrée d'avant, sans erreur ; l'ordre joue quand même.
	for zone = 1, 12 do
		quiet(5)
		C.ZoneBannerController.Show(zone)
		local alphaAt = {}
		local r = watch(4.5, function(t) alphaAt[math.floor(t * 30 + 0.5)] = zoneState().Alpha end)
		check(zoneBanner.ZoneName.Text == CITIES[zone], `zone {zone} : {zoneBanner.ZoneName.Text}`)
		check(near(alphaAt[5], 0.476, 0.05) and near(alphaAt[30], 1) and near(at(r, "Zone"), 3.93, 0.07) and scaleOf(zoneBanner) == nil, `zone {zone} : le fondu d'avant, {at(r, "Zone")} s`)
		check(at(r, "Row") < 0.7 and (r.over["Zone+Row"] or 0) <= 0.07, `zone {zone} : la rangée se cache ({at(r, "Row")} s)`)
	end
	quiet(5)
	ACT.Run.on()
	watch(1)
	ACT.Zone.on()
	check(at(watch(2), "Zone") == 0, "perdue pendant RUN!")
	noErrors()
	summary()
	return
end

local rect = if PC then { 590, 8.24, 1330, 167.28 } else { 156, 6.17, 688, 120.5 }
for zone = 1, 12 do
	quiet(5)
	C.ZoneBannerController.Show(zone)
	local scales, centers, r0 = {}, 0, nil
	local half = 0
	local r = watch(4.5, function(t, rects)
		local i = math.floor(t * 30 + 0.5)
		scales[i] = scaleOf(zoneBanner)
		if rects.Zone and i > 1 and i < 90 then
			local q = rects.Zone
			centers = math.max(centers, math.abs((q[1] + q[3]) / 2 - (rect[1] + rect[3]) / 2), math.abs((q[2] + q[4]) / 2 - (rect[2] + rect[4]) / 2))
		end
		if i == 45 then r0 = rects.Zone end
		if i == 111 then half = zoneState().Alpha end
	end)
	local city = zoneBanner.ZoneName.Text
	check(city == CITIES[zone], `zone {zone} : {city}`)
	check(zoneBanner.ZoneIcon.Visible and zoneBanner.ZoneIcon.Image == `rbxassetid://emblem{zone}` and zoneBanner.Band.Body.UIGradient.Color.Keypoints[1] == `couleur{zone}`, `zone {zone} : son emblème et sa couleur`)
	check(r0 ~= nil and near(r0[1], rect[1], 0.5) and near(r0[2], rect[2], 0.5) and near(r0[3], rect[3], 0.5) and near(r0[4], rect[4], 0.5), `zone {zone} : tout en haut, à la place de Clément ({r0 and table.concat(r0, " ")})`)
	local top = 0
	for i = 1, 12 do top = math.max(top, scales[i] or 0) end
	check(near(top, 1.165, 0.03) and near(scales[8] or 0, 1.06, 0.03) and scales[13] == nil, `zone {zone} : 0 → 1,06 en 0,22 s, puis 1 en 0,12 s ({top}, {scales[8]}, {scales[13]})`)
	check(centers < 1.2, `zone {zone} : grossit depuis son milieu (écart {centers} px)`)
	check(near(at(r, "Zone"), 3.93, 0.08) and near(half, 0.45, 0.1), `zone {zone} : tenue 3 s puis fondu 0,6 s ({at(r, "Zone")} s, {half} à 3,7 s)`)
end
local loaded = 0
for zone = 1, 12 do loaded += if PRELOADED[`rbxassetid://emblem{zone}`] then 1 else 0 end
check(loaded == 12, `les douze emblèmes sont chargés d'avance ({loaded})`)
-- Rien sous les boutons de Roblox (209 px à gauche au téléphone, 156 px gardés de chaque côté par Clément) ni hors de l'écran.
check(rect[1] >= 156 and rect[2] >= 0, "l'entrée de zone laisse 156 px de chaque côté")
-- Un second passage pendant qu'elle est là : nouveaux textes, elle ne grossit pas une seconde fois, durée complète.
quiet(5)
C.ZoneBannerController.Show(2)
watch(2)
C.ZoneBannerController.Show(3)
local regrown = false
local again = watch(4.5, function() regrown = regrown or scaleOf(zoneBanner) ~= nil end)
check(not regrown and zoneBanner.ZoneName.Text == "CHRISTMAS VILLAGE" and zoneBanner.ZoneIcon.Image == "rbxassetid://emblem3" and at(again, "Zone") > 3.5, `second passage : l'emblème change, sans nouvelle entrée ({at(again, "Zone")} s)`)

---------------------------------------------------------------- RUN! : 1,10, fondu de fin, HUD rendu après
quiet(5)
local rest = {}
for _, object in PLAYER_GUI.UI_Chase:GetDescendants() do
	for _, key in { "BackgroundTransparency", "ImageTransparency", "TextTransparency", "Transparency", "Visible" } do
		local value = rawget(object, "_props")[key]
		if value ~= nil then rest[object] = rest[object] or {} rest[object][key] = value end
	end
end
local function restored()
	for object, keys in rest do for key, value in keys do if object[key] ~= value then return false, `{object.Name}.{key} = {object[key]}` end end end
	return scaleOf(run) == nil and run.Rotation == 0, `échelle {scaleOf(run)}, inclinaison {run.Rotation}`
end
local HudMask = requireModule(UI_FOLDER.HudMask, "client")
ACT.Run.on()
local peak = 0
watch(1.5, function() peak = math.max(peak, scaleOf(run) or 0) end)
check(near(peak, 1.209, 0.02), `RUN! grossit jusqu'à 1,10 (avec le rebond : {peak})`)
check(HudMask.IsActive("Chase"), "le HUD est masqué")
ACT.Run.off()
local fades = {}
watch(1, function(t)
	fades[math.floor(t * 30 + 0.5)] = { run.Band.BackgroundTransparency, PLAYER_GUI.UI_Chase.ScreenEdges.Left.BackgroundTransparency, PLAYER_GUI.UI_Chase.Enabled }
end)
check(near(fades[5][1], 0.5, 0.12) and fades[5][2] > 0.45 and fades[5][3], `fin de la poursuite : bandeau et bords à moitié transparents à 0,17 s ({fades[5][1]}, {fades[5][2]})`)
check(fades[8][1] > 0.75 and fades[12][3] == false, `… puis éteints à 0,3 s ({fades[8][1]})`)
check(not HudMask.IsActive("Chase"), "le HUD est rendu")
local ok, why = restored()
check(ok, `tout reprend la valeur de Clément ({why})`)
-- Repéré de nouveau pendant le fondu.
ACT.Run.on() watch(1) ACT.Run.off() watch(0.15) ACT.Run.on()
local r = watch(1)
check(at(r, "Run") > 0.9 and run.Band.BackgroundTransparency == 0 and PLAYER_GUI.UI_Chase.Enabled, "repéré de nouveau pendant le fondu : RUN! revient, entier")
-- Un film masque l'écran pendant le fondu (capture) : RUN! ne revient pas avec le HUD.
ACT.Run.off() watch(0.1)
HudMask.Push("Catch", { KeepScreens = {} })
watch(1)
HudMask.Pop("Catch")
r = watch(1)
check(at(r, "Run") == 0, `capture pendant le fondu : RUN! ne revient pas ({at(r, "Run")} s)`)
ok, why = restored()
check(ok, `… et il est rendu entier ({why})`)
---------------------------------------------------------------- annonces : admin et grande annonce
ACT.Admin.on()
step(1)
local chat = PLAYER_GUI.UI_AnnounceChat.Root
local function lines()
	local n, last = 0, nil
	for _, child in chat:GetChildren() do if string.sub(child.Name, 1, 5) == "Line_" then n += 1 last = child end end
	return n, last
end
local n, last = lines()
check(n == 1 and last.AuthorLabel.Text == "Alex:" and last.MessageLabel.Text == "Hello everyone", `annonce d'un admin : « {last and last.AuthorLabel.Text} », {n} ligne`)
quiet(4)
-- Une longue poursuite : l'annonce attend sa fin, puis se voit en entier.
ACT.Run.on() watch(1) ACT.Admin.on()
check(at(watch(9), "Admin") == 0, "annonce d'un admin pendant RUN! : pas montrée")
ACT.Run.off()
r = watch(9)
check(at(r, "Admin") > 6.8 and (r.over["Run+Admin"] or 0) == 0, `… puis montrée en entier après ({at(r, "Admin")} s)`)
-- Retirée pendant qu'elle attend RUN! : la file repart, l'annonce suivante passe.
ACT.Run.on() watch(1) ACT.Admin.on() watch(1)
ACT.Admin.off()
ACT.Run.off() watch(2)
check((lines()) == 0, "annonce retirée pendant RUN! : jamais montrée")
ACT.Admin.on() step(1)
check((lines()) == 1, "… et la suivante passe")
quiet(4)
C.AnnounceController.PushBig("x", "d", nil, "x", ITEM.Id, "Alex got a", "Golden Bull", 5, 3)
step(0.5)
check(OBJ.Big.Message.Text == "ALEX GOT" and OBJ.Big.ItemName.Text == "GOLDEN BULL", `grande annonce en capitales : {OBJ.Big.Message.Text}, {OBJ.Big.ItemName.Text}`)
quiet(12)

---------------------------------------------------------------- WANTED : deux cartes barrées à la suite
-- Places du UIListLayout de Clément, calculées à la main : cartes de 73,16 px (PC 109,5), 6 px entre elles, au milieu de l'écran.
local P3 = if PC then { 789.75, 905.25, 1020.75 } else { 306.26, 385.42, 464.58 }
local MIDDLE, QUARTER, WIDE = P3[2], if PC then 32.25 else 21.55, if PC then 109.5 else 73.16
enter(55, "Bob") enter(56, "Cy") enter(57, "Dan")
step(0.5)
check(near(left(card(55)), P3[1], 0.1) and near(left(card(56)), P3[2], 0.1) and near(left(card(57)), P3[3], 0.1) and near(card(55).AbsoluteSize.X, WIDE, 0.1), `trois cartes, aux places de Clément ({left(card(55))}, {left(card(56))}, {left(card(57))})`)
leave(55, "Bob")
local film = {}
local function shoot(seconds, from)
	watch(seconds, function(t)
		local shot = {}
		for id = 55, 57 do
			local object = card(id)
			if object then
				local group = object:FindFirstChildOfClass("CanvasGroup")
				local face = if group then group:FindFirstChild(`Wanted_{id}`) else object
				shot[id] = { x = left(face), y = face.AbsolutePosition.Y, alpha = if group then group.GroupTransparency else 0, cross = face.Cross.Visible, w = face.AbsoluteSize.X, slot = left(object) }
			end
		end
		film[math.floor((from + t) * 30 + 0.5)] = shot
	end)
end
shoot(0.2, 0)
leave(56, "Cy") -- barrée 0,2 s après
shoot(3, 0.2)
local y0 = film[1][55].y
check(film[34][55] and film[34][55].cross and film[34][55].alpha == 0 and near(film[34][55].y, y0, 0.01), "la croix posée, la carte reste entière et lisible 1,13 s après")
check(film[36] and near(film[44][55].alpha, 0.55, 0.25) and film[46][55].alpha > 0.85, `puis elle s'efface en 0,35 s ({film[44][55].alpha}, {film[46][55].alpha})`)
check(near(film[46][55].y - y0, QUARTER, QUARTER * 0.2) and near(film[46][55].x, P3[1], 0.1) and near(film[46][55].w, WIDE, 0.1), `en descendant d'un quart de sa hauteur ({film[46][55].y - y0} px), sans changer de taille ni de côté`)
check(near(film[46][57].x, P3[3], 0.1) and near(film[42][56].x, P3[2], 0.1), "les autres ne bougent pas avant qu'elle soit partie")
check(film[48][55] == nil, "1,6 s : elle est partie")
check(film[46][56].alpha > 0 and film[51] and film[51][56] ~= nil and film[54][56] == nil, "la deuxième barrée part à son tour, pendant que la place de la première se referme")
local biggest, x = 0, film[1][57].x
for i = 2, 96 do
	if film[i] and film[i][57] then biggest = math.max(biggest, math.abs(film[i][57].x - x)) x = film[i][57].x end
end
check(near(film[66][57].x, MIDDLE, 0.1), `la dernière glisse jusqu'au milieu ({film[66][57].x})`)
check(biggest < (if PC then 30 else 20), `… sans saut (au plus {biggest} px par image)`)
-- Revenu pendant la sortie : une affiche normale, à la même place, qui reste.
enter(55, "Bob")
step(0.5)
leave(55, "Bob")
step(1.4)
check(card(55):FindFirstChildOfClass("CanvasGroup") ~= nil, "Bob s'efface")
local before = left(card(55))
enter(55, "Bob", true)
step(IMAGE)
local bob = card(55)
check(bob ~= nil and bob:FindFirstChildOfClass("CanvasGroup") == nil and bob.Cross.Visible == false and bob.Holding.Visible and bob.Visible, "il revient : une affiche normale, avec son objet")
step(3)
check(card(55) == bob and #C.WantedController.GetState() == 2, "… qui reste")
leave(55, "Bob") leave(57, "Dan")
step(3)
check(PLAYER_GUI.UI_Wanted.Enabled == false and #C.WantedController.GetState() == 0, "plus personne : écran éteint")
-- « +N » : petit téléphone, cinq porteurs, quatre tiennent ; la cachée arrive depuis son milieu quand une place se libère.
SCREEN_SIZE = Vector2.new(667, 375)
for id = 61, 65 do enter(id, "V" .. id, true) end
step(0.5)
local more = OBJ.Wanted.More
check(more.Visible and more.Label.Text == "+1" and card(65).Visible == false and card(64).Visible, `cinq porteurs à 667 px : quatre affiches et {more.Label.Text}`)
leave(61, "V61", true)
step(1.5)
check(card(65).Visible == false and more.Visible, "« +1 » reste pendant la sortie")
local grown, center, moved = {}, nil, 0
for i = 1, 12 do
	step(IMAGE)
	local object = card(65)
	if object.Visible then
		table.insert(grown, scaleOf(object) or 1)
		local c = left(object) + object.AbsoluteSize.X / 2
		center = center or c
		moved = math.max(moved, math.abs(c - center))
	end
end
check(more.Visible == false and #grown >= 8 and grown[1] < 0.5 and grown[#grown] == 1, `la cachée arrive en 0,25 s ({#grown} images, de {grown[1]} à {grown[#grown]})`)
check(moved < 0.5, `… depuis son milieu (écart {moved} px)`)
for id = 61, 65 do leave(id, "V" .. id) end
step(4)
check(#C.WantedController.GetState() == 0, "tous partis")
noErrors()
summary()

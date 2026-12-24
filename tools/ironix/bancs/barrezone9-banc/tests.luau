---------------------------------------------------------------- barrezone9 : scénarios (voir run.sh). Attendus en littéraux : la note de Clément.
CHECKS, FAILS = 0, 0
local Live = requireModule(ReplicatedStorage.Shared.LiveFeatures, "client")
FLAGS = {} -- interrupteurs changés en route
local plainOn = Live.On
Live.On = function(name) if FLAGS[name] ~= nil then return FLAGS[name] end return plainOn(name) end
Workspace:SetAttribute("AdminAbuseList", nil)
for _, name in { "HudController", "UiFeelController", "GainController", "ChaseController", "ChaseFeelController", "UnlockBannerController", "AnnounceController", "AdminAnnouncementController", "ZoneBannerController", "EventTopController", "TreadmillGoalController", "TreadmillRhythmController", "WantedController", "TheftAlertController", "EventBannerController" } do
	C[name] = requireModule(CONTROLLERS:FindFirstChild(name), "client")
	taskLib.spawn(C[name].Start)
end
local Goal = C.TreadmillGoalController
local IDLE = #Heartbeat.handlers -- boucles branchées au repos
local function loops() -- boucles de ZoneGoalFx branchées sur chaque image
	local n = 0
	for _, conn in Heartbeat.handlers do if string.find(debug.info(conn.fn, "s"), "ZoneGoalFx", 1, true) then n += 1 end end
	return n
end
local FPS = 1 / 60
local K = if SIZE == "pc" then 1.75 else 1 -- échelle du bandeau
local NEED = { 0, 3e3, 300e3, 60e6, 19e9, 30e12, 120e12, 800e12, 6e15, 60e15, 900e15, 8e18 } -- Config/Zones, douze zones
local SHORT = { "0", "3K", "300K", "60M", "19B", "30T", "120T", "800T", "6Qa", "60Qa", "900Qa", "8Qi" }
do
	local zones = requireModule(ReplicatedStorage.Shared.Config.Zones, "client")
	for n = 1, 12 do assert(zones[n].SpeedRequired == NEED[n], `Config/Zones : zone {n} a changé ({zones[n].SpeedRequired}), corriger NEED et SHORT`) end
end

local function hud() return PLAYER_GUI:FindFirstChild("UI_HUD") end
local function bar() return hud():FindFirstChild("NextZoneGoal") end
local function part(name) return bar():FindFirstChild(name, true) end
local function seen() local b = bar() return b ~= nil and b.Visible end
local function scaleOf(object) return object:FindFirstChildOfClass("UIScale").Scale end
local function named(name, all) -- copies visibles posées par la barre dans le HUD
	local out = {}
	for _, object in hud():GetChildren() do
		if object.Name == name and (all or (object.Visible and (name ~= "ZoneGain" or scaleOf(object) > 0))) then table.insert(out, object) end
	end
	return out
end
local function pops() -- « + » d'avant, dans le monde 3D
	local n = 0
	for _, object in PLAYER_GUI:GetChildren() do if object.Name == "BB_Gain" then n += 1 end end
	return n
end
local function barSays() return string.gsub(part("Current").Text, " /", "") .. "" end
local function counter() return OBJ.Counter.Text end
local function ride(on) P1:SetAttribute("TrainingMachine", if on then "Treadmill" else nil) end
local function speed(value) SERVER.speed = value publish() end
local function clean(what) -- rien ne reste : ni « + », ni étoile, ni éclat, ni retenue du compteur
	check(#named("ZoneGain") == 0 and #named("ZoneStar", true) == 0 and #named("ZoneGlint") == 0, `{what} : rien ne reste à l'écran`)
	local real = P1:GetAttribute("ShownSpeed")
	P1:SetAttribute("ShownSpeed", real * 2 + 7e3)
	check(counter() == FormatC.short(real * 2 + 7e3), `{what} : le compteur suit le serveur tout de suite, plus retenu ({counter()})`)
	P1:SetAttribute("ShownSpeed", real)
end
local function errors(what)
	local bad = {}
	for _, line in FULL_LOG do if line.kind == "WARN" and not string.find(line.text, "introuvable : ignoré", 1, true) then table.insert(bad, line.text) end end
	table.clear(FULL_LOG)
	check(#bad == 0, `{what} : aucune erreur{if bad[1] then " (" .. bad[1] .. ")" else ""}`)
end
-- `seconds` à 60 images par seconde ; gain par seconde `rate` (crédit du serveur au début de chaque seconde), multiplicateur.
local function play(seconds, rate, each, multiplier, frame)
	local dt = frame or FPS
	local count = math.floor(seconds / dt + 0.5)
	local nextCredit = 0
	for i = 1, count do
		if rate and (i - 1) * dt >= nextCredit - 1e-9 then
			credit(rate, multiplier)
			nextCredit += 1
		end
		step(dt)
		if each then each(i, i * dt) end
	end
end
local function mount(value) ride(false) speed(value) step(6) ride(true) step(1) end
-- Suit les départs : { object, text, x, y, at } à chaque « + » qui part.
local function follow()
	local known, list = {}, {}
	return function(_, t)
		for _, object in named("ZoneGain", true) do
			local on = object.Visible
			if on and not known[object] then
				table.insert(list, { object = object, text = object.Amount.Text, x = object.Position.X.Offset, y = object.Position.Y.Offset, at = now(), t = t })
			end
			known[object] = on
		end
	end, list
end
local function numbers(list) local sum = 0 for _, item in list do sum += tonumber(string.sub(item.text, 2)) end return sum end
local HEAD = { X = if SIZE == "pc" then 960 else 422, Y = if SIZE == "pc" then 482 else 137 } -- le joueur, px de UI_HUD (écran sous la barre de Roblox)

---------------------------------------------------------------- vol
if MODE == "vol" then
	mount(1500)
	check(seen() and part("Current").Text == "1.5K /" and part("Goal").Text == "3K", `sur le tapis : « 1.5K / 3K », sans le mot SPEED (« {part("Current").Text} {part("Goal").Text} »)`)
	check(near(part("Fill").Size.X.Scale, 0.5), "1 500 sur 3 000 : la carte à moitié pleine")
	check(near(scaleOf(bar()), K) and near(bar().AbsoluteSize.X, 320 * K, 0.01), `taille {320 * K} px`)
	check(near(bar().AbsolutePosition.Y + BAR, 8, 0.01), `8 px sous le haut de l'écran ({bar().AbsolutePosition.Y + BAR})`)

	-- 1. un « + » seul, image par image
	credit(1)
	step(FPS)
	local one = named("ZoneGain", true)[1]
	check(one ~= nil and one.Visible and one.Amount.Text == "+1" and near(scaleOf(one), 0), "le « +1 » part, taille 0")
	local x0, y0, side0 = one.Position.X.Offset, one.Position.Y.Offset, 0
	side0 = x0 - HEAD.X
	check(math.abs(side0) >= 38 * K and math.abs(side0) <= 104 * K and math.abs(y0 - HEAD.Y) <= 24 * K, `départ autour du joueur : {x0 - HEAD.X}, {y0 - HEAD.Y} px`)
	check(near(one.Size.X.Offset, 80) and near(one.Size.Y.Offset, 29) and one.Size.X.Scale == 0, "la copie garde la taille du modèle dans le HUD (80 × 29 px)")
	local lows = 1e9
	for _, object in { one, table.unpack(one:GetDescendants()) } do if object:IsA("GuiObject") then lows = math.min(lows, object.ZIndex) end end
	check(lows == 10, `il passe devant tout le bandeau (ZIndex {lows}, le bandeau va jusqu'à 9)`)
	local at = {}
	local arrived = nil
	for i = 1, 70 do
		step(FPS)
		at[i] = { s = scaleOf(one), x = one.Position.X.Offset, y = one.Position.Y.Offset, on = one.Visible, k = scaleOf(bar()), fill = part("Fill").Size.X.Scale, glint = named("ZoneGlint")[1] and named("ZoneGlint")[1].ImageTransparency or nil }
		if not one.Visible and arrived == nil then arrived = i end
	end
	for _, want in { { 3, 1.3923, "0,05 s, en train de surgir" }, { 6, 1.28, "0,10 s : 128 %" }, { 8, 1.1244, "0,13 s, il revient" }, { 10, 1, "0,17 s : 100 %" }, { 24, 1, "0,40 s, fin de la pause" }, { 35, 0.8392, "0,58 s, au milieu du vol" }, { 45, 0.4140, "0,75 s, juste avant l'arrivée" } } do
		check(near(at[want[1]].s, want[2] * K, 2e-3), `« + » à {want[3]} : taille {want[2]} (reçu {at[want[1]].s / K})`)
	end
	check(near(at[12].y, y0 - 5 * K, 0.01) and near(at[24].y, y0 - 10 * K, 0.01) and near(at[24].x, x0, 0.01), "il monte de 10 px pendant l'apparition et la pause")
	check(arrived == 46, `arrivé 0,76 s après son départ (image {arrived})`)
	local edgeX, edgeY = (if SIZE == "pc" then 960 else 422) - 160 * K + 320 * K * 1500 / 3000, -50 + 29 * K
	check(near(at[45].y, y0 - 10 * K + (edgeY - y0 + 10 * K) * 0.9452, 0.5) and math.abs(at[45].x - (x0 + (edgeX - x0) * 0.9452)) <= 3.6 * K, `il vise le bout du remplissage, milieu de la hauteur ({at[45].x}, {at[45].y})`)
	local bow = at[33].x - (x0 + (edgeX - x0) * 0.2147) -- u = 0,417 : sin = 0,966
	check(math.abs(bow) <= 40 * K and bow * side0 >= 0, `trajet courbé de 40 px au plus, vers l'extérieur ({bow})`)
	check(near(at[45].k, K) and near(at[46].k, K) and near(at[51].k, K * 1.0447, 2e-3) and near(at[57].k, K), `à l'arrivée, une poussée : 104,5 % à 0,09 s, finie à 0,18 s ({at[51].k / K})`)
	check(near(at[46].fill, 0.5) and near(at[50].fill, 0.5 + (1 / 3000) * 0.5556, 1e-6) and near(at[54].fill, 1501 / 3000), "le remplissage avance en 0,12 s, régulièrement")
	check(at[45].glint == nil and at[46].glint == 0 and near(at[51].glint, 0.463, 0.01) and at[57].glint == nil, "un petit éclat blanc au bout du remplissage, 0,18 s")
	step(1)
	clean("un « + » seul")
	check(loops() == 0, "plus rien ne vole : plus aucun travail à chaque image")
	errors("un « + » seul")

	-- 2. sommes, cadence, compteur : ×1, puis bulle ×20, puis images irrégulières
	local sides, last = 0, nil
	for _, case in { { 300, 1, FPS, "×1" }, { 960, 20, FPS, "bulle ×20" }, { 7, 1, FPS, "petit gain" }, { 480, 4, 1 / 30, "30 images par seconde" }, { 300, 2, 1 / 23, "images irrégulières" } } do
		mount(3100)
		check(part("Title").Text == "ZONE 3", "zone 3 visée")
		local each, list = follow()
		local low, same, before, extra, over = true, true, 0, 0, 0
		local start = SERVER.speed
		local counted, calm, wrong = 0, 0, 0 -- « + » arrivés, images depuis la dernière arrivée, images où la barre n'est pas à leur somme
		play(10, case[1], function(i, t)
			each(i, t)
			local sum = start
			for index, item in list do
				if index <= counted then sum += tonumber(string.sub(item.text, 2)) end
			end
			local gone = 0
			for _, item in list do if now() - item.at >= 0.76 - 1e-6 then gone += 1 end end
			calm = if gone > counted then 0 else calm + (case[3] or FPS)
			counted = gone
			if calm > 0.14 and not near(part("Fill").Size.X.Scale * 300e3, sum, 1e-6) then wrong += 1 end
			same = same and counter() == barSays()
			local fill = part("Fill").Size.X.Scale
			low = low and fill >= before - 1e-12
			before = fill
			extra = math.max(extra, pops())
		end, case[2], case[3])
		play(2.5, nil, function(i, t) each(i, t) same = same and counter() == barSays() end, nil, case[3])
		check(numbers(list) == case[1] * 10, `{case[4]} : les « + » affichés font {numbers(list)}, le serveur a donné {case[1] * 10}`)
		for i, item in list do
			local n = 1
			for j = i + 1, #list do if list[j].at < item.at + 1 - 1e-6 then n += 1 end end
			over = math.max(over, n)
			local side = item.x - HEAD.X
			if math.abs(side) < 38 * K - 0.01 or math.abs(side) > 104 * K + 0.01 or math.abs(item.y - HEAD.Y) > 24 * K + 0.01 then sides += 1 end
			if last and last * side > 0 then sides += 1 end
			last = side
		end
		check(over <= 5, `{case[4]} : 5 vols par seconde au plus ({over})`)
		check(#list >= (if case[1] == 7 then 40 else 45), `{case[4]} : la barre reste vivante, {#list} vols en 10 s`)
		check(same, `{case[4]} : la barre et le compteur Speed disent le même nombre à chaque image`)
		check(low, `{case[4]} : la barre ne recule jamais`)
		check(wrong == 0, `{case[4]} : elle dit toujours la vitesse de départ plus les « + » arrivés ({wrong} images fausses)`)
		check(extra == 0, `{case[4]} : plus de « + » autour du joueur en même temps`)
		check(near(part("Fill").Size.X.Scale, (start + case[1] * 10) / 300e3, 1e-12), `{case[4]} : la barre finit exactement à la vitesse du serveur`)
		clean(case[4])
	end
	check(sides == 0, `départs : une fois à gauche, une fois à droite, entre 38 et 104 px, ± 24 px ({sides} hors de là)`)
	check(#named("ZoneGain", true) <= 5, `les copies resservent : {#named("ZoneGain", true)} en tout`)
	for _, object in named("ZoneGain", true) do check(scaleOf(object) == 0, "copie au repos : taille 0, même si un masque la rallume") end
	-- 3. le joueur hors de l'image
	LOOK.away = true
	mount(2e6)
	local each, list = follow()
	play(2, 300, each)
	play(2, nil, each)
	check(numbers(list) == 600 and near(part("Fill").Size.X.Scale, 2000600 / 60e6, 1e-12), "caméra tournée ailleurs : les « + » partent quand même, même somme")
	LOOK.away = false
	errors("vols")
	-- 4. courbes, au nombre près
	local Fx = requireModule(UI_FOLDER.ZoneGoalFx, "client")
	local d, fall, size, clear = Fx.StarPose(0.5, 100, 1)
	check(near(d, 58.677, 0.001) and fall == 15 and near(size, 1.8) and clear == 0, `étoile à la moitié de sa vie : {d} px, chute {fall}, taille {size}, opaque`)
	d, fall, size, clear = Fx.StarPose(0.9, 300, 1.15)
	check(near(d, 257.117, 0.01) and near(fall, 48.6) and near(size, 1.16) and near(clear, 0.8), `étoile à 90 % : {d} px, chute {fall}, taille {size}, transparence {clear}`)
	summary()
	return
end

---------------------------------------------------------------- zones
if MODE == "zones" then
	local function monuments()
		local on = {}
		for _, z in part("Monuments"):GetChildren() do if z.Visible then table.insert(on, z.Name) end end
		return table.concat(on, ",")
	end
	local function colored(n) return part("Art").UIGradient.Color == ZONE_COLOR[n] and part("OpenArt").UIGradient.Color == ZONE_COLOR[n] end
	-- Une fête, du dernier « + » arrivé à la zone d'après. Rend ce qui a été vu.
	local function party(n)
		local need = NEED[n]
		mount(need * 0.98)
		SHATTER_WEAK = n == 5
		requireModule(SHATTER, "client").weak = SHATTER_WEAK
		check(seen() and part("Title").Text == `ZONE {n}` and part("Title").Visible and part("Goal").Text == SHORT[n] and part("Goal").Visible, `zone {n} visée : « ZONE {n} », « {SHORT[n]} » (reçu « {part("Title").Text} », « {part("Goal").Text} »)`)
		check(monuments() == `Zone{n}` and colored(n), `zone {n} : son monument et ses couleurs, dans la barre et dans la fête`)
		check(not part("BandOpen").Visible and not part("OpenFull").Visible and part("OpenLabel").Visible, `zone {n} : pas de fête avant l'heure`)
		local out = { flashes = 0, landed = 0, peak = 0, late = 0, starsMax = 0, stars = nil, breathHigh = 0, breathLow = 9 }
		local lastPlus, flashed, nextAt, wasFlash, open = nil, nil, nil, false, true
		play(8, need * 0.03 / 3, function(_, t)
			local flying = #named("ZoneGain")
			if flying > 0 then lastPlus = t end
			local flash = part("Flash")
			local on = flash.Visible
			if on and not wasFlash then
				out.flashes += 1
				flashed = flashed or t
				out.lastPlus = lastPlus or 0
				out.white = flash.BackgroundTransparency
				out.flying = flying
				out.first = named("ZoneStar")
				out.center = { x = bar().AbsolutePosition.X + bar().AbsoluteSize.X / 2, y = bar().AbsolutePosition.Y + bar().AbsoluteSize.Y / 2 }
				out.spots = {}
				for _, star in out.first do table.insert(out.spots, { x = star.Position.X.Offset, y = star.Position.Y.Offset, s = star.Size.X.Offset, c = star.ImageColor3, z = star.ZIndex }) end
			end
			wasFlash = on
			if flashed and nextAt == nil then
				local since, k = t - flashed, scaleOf(bar()) / K
				if not part("BandOpen").Visible or string.sub(part("OpenFull").Text, 1, 8) == "NEW ZONE" then
					nextAt = t
				else
					open = open and part("OpenFull").Text == `ZONE {n} UNLOCKED!` and part("OpenFull").Visible and not part("Title").Visible and not part("OpenLabel").Visible and not part("Hint").Visible and not part("Current").Visible and not part("Goal").Visible and monuments() == `Zone{n}` and colored(n) and near(part("Fill").Size.X.Scale, 1)
					if near(since, 0.1, 1e-3) then out.fade = flash.BackgroundTransparency end
					if near(since, 0.2, 1e-3) then out.flashGone = not flash.Visible end
					if near(since, 0.15, 1e-3) then out.top = k end
					if near(since, 0.3, 1e-3) then out.back = k end
					if since > 0.3 then out.breathHigh, out.breathLow = math.max(out.breathHigh, k), math.min(out.breathLow, k) end
					if near(since, 0.4833, 1e-3) then out.half = #named("ZoneStar") end
					if since > 1.17 then out.late = math.max(out.late, #named("ZoneStar", true)) end
					if flying > 0 then out.crossed = true end
				end
			elseif nextAt then
				if near(t - nextAt, 0.0, 1e-6) then out.enter0 = scaleOf(bar()) / K end
			end
			if nextAt and out.enter0 == nil then out.enter0 = scaleOf(bar()) / K end
			if nextAt and near(t - nextAt, 0.35 / 2, 9e-3) and out.enterMid == nil then out.enterMid, out.midAt = scaleOf(bar()) / K, t - nextAt end
			if nextAt and out.enterEnd == nil and t - nextAt > 0.36 then out.enterEnd = scaleOf(bar()) / K end
		end)
		out.open, out.flashAt, out.nextAt = open, flashed, nextAt
		return out
	end
	for n = 2, 12 do
		local p = party(n)
		check(p.flashes == 1, `zone {n} : une seule fête ({p.flashes})`)
		if p.flashAt == nil then continue end
		check(near(p.flashAt - p.lastPlus - 1 / 60, 0.108, 0.01), `zone {n} : la fête part 0,10 s après la dernière arrivée ({p.flashAt - p.lastPlus - 1 / 60})`)
		check(p.open, `zone {n} : « ZONE {n} UNLOCKED! » seul, avec son monument, tout du long`)
		check(p.flying == 0 and not p.crossed, `zone {n} : tous les « + » sont arrivés avant la fête, aucun ne la traverse`)
		check(p.white == 0 and near(p.fade or 9, 0.625, 0.01) and p.flashGone, `zone {n} : flash blanc, 0 à 1 en 0,16 s ({p.fade})`)
		check(near(p.top or 9, 1.2, 1e-3) and near(p.back or 9, 1, 1e-3), `zone {n} : 120 % à 0,15 s, 100 % à 0,30 s ({p.top}, {p.back})`)
		check(near(p.breathHigh, 1.012, 2e-4) and near(p.breathLow, 0.988, 2e-4), `zone {n} : puis elle respire de ± 1,2 % ({p.breathLow} à {p.breathHigh})`)
		check(#p.first == (if n == 5 then 20 else 46), `zone {n} : {if n == 5 then "20 étoiles sur un appareil modeste" else "46 étoiles"} ({#p.first})`)
		local bad, colors, behind = 0, {}, true
		for _, s in p.spots do
			local x, y = (s.x - p.center.x) / (130 * K), (s.y - p.center.y) / (20 * K)
			if not near(math.sqrt(x * x + y * y), 1, 0.02) or s.s < 21.8 * K or s.s > 40.1 * K then bad += 1 end
			colors[string.format("%d,%d,%d", math.round(s.c.R * 255), math.round(s.c.G * 255), math.round(s.c.B * 255))] = true
			behind = behind and s.z == 0
		end
		check(bad == 0, `zone {n} : étoiles sur l'ellipse de 130 × 20 px, 21,8 à 40 px ({bad} hors de là)`)
		check(colors["255,214,60"] and colors["255,255,255"] and colors["255,150,40"], `zone {n} : jaune, blanc et orange`)
		check(behind, `zone {n} : étoiles derrière le bandeau`)
		check(p.half == #p.first and p.late == 0, `zone {n} : aucune avant 0,5 s, toutes parties à 1,15 s ({p.half}, {p.late})`)
		check(p.nextAt and p.nextAt - p.flashAt >= 3.95 and p.nextAt - p.flashAt <= 4.3, `zone {n} : 4 s à l'écran ({p.nextAt and p.nextAt - p.flashAt})`)
		check(p.enter0 and p.enter0 <= 0.22 and p.enterMid > 1.09 and near(p.enterEnd or 0, 1, 1e-3), `zone {n} : la suite revient en grossissant depuis son centre, avec son dépassement ({p.enter0}, {p.enterMid}, {p.enterEnd})`)
		step(2)
		if n < 12 then
			check(part("Title").Text == `ZONE {n + 1}` and part("Title").Visible and monuments() == `Zone{n + 1}` and colored(n + 1) and part("Goal").Text == SHORT[n + 1], `zone {n} faite : la zone {n + 1}, ses couleurs et son but`)
			check(part("Current").Visible and counter() == barSays(), `zone {n} faite : le nombre revient, égal au compteur`)
		end
		check(near(bar().AbsolutePosition.Y + BAR, 8, 0.3 * K), `zone {n} : le haut n'a pas bougé`)
	end
	check(#named("ZoneGain", true) <= 5, "douze zones : les mêmes copies ont resservi")
	-- tout ouvert, sur le tapis
	local function allOpen(text, what)
		check(seen() and part("BandOpen").Visible and part("OpenFull").Visible and part("OpenFull").Text == text, `{what} : « {text} » (reçu « {part("OpenFull").Text} »)`)
		check(not part("Title").Visible and not part("OpenLabel").Visible and not part("Hint").Visible and not part("Current").Visible and not part("Goal").Visible and monuments() == "" and not part("Progress").Visible, `{what} : ni titre, ni monument, ni nombre`)
	end
	allOpen("NEW ZONE SOON", "toutes les zones ouvertes")
	local each, list = follow()
	local extra, live = 0, true
	play(3, 1e15, function(i, t) each(i, t) extra = math.max(extra, pops()) live = live and counter() == FormatC.short(SERVER.speed) end)
	check(#list == 0 and extra > 0 and live, `toutes ouvertes : aucun « + » vers le bandeau ({#list}), les gains comme avant, compteur à jour`)
	Workspace:SetAttribute("NextZoneUnix", EPOCH + now() + 2 * 86400 + 4 * 3600 + 12 * 60 + 30)
	step(0.5)
	allOpen("NEW ZONE: 2d 04h 12m", "date de la zone suivante")
	mount(9e18) -- il arrive avec tout
	allOpen("NEW ZONE: 2d 04h 12m", "remonté sur le tapis")
	speed(NEED[12] * 0.5)
	step(2)
	check(part("Title").Visible and part("Title").Text == "ZONE 12" and part("OpenLabel").Visible and not part("OpenFull").Visible and part("Current").Visible, "redescendu sous la zone 12 (renaissance) : la barre revient entière")
	step(2)
	clean("après les douze zones")
	errors("douze zones")
	summary()
	return
end

---------------------------------------------------------------- limites
local ACT_RUN = { on = function() NetServer.Server.ChaseState:Fire(P1, true, nil) end, off = function() NetServer.Server.ChaseState:Fire(P1, false) end }
if MODE == "limites" then
	-- 0. il arrive dans le jeu avec la vitesse de la zone 4 : la bonne zone, aucune fête
	do
		local party = false
		step(1)
		SERVER.speed = 70e6
		publish()
		ride(true)
		play(6, nil, function() party = party or (bar() ~= nil and (part("BandOpen").Visible or part("Flash").Visible)) end)
		check(not party and seen() and part("Title").Text == "ZONE 5" and near(part("Fill").Size.X.Scale, 70e6 / 19e9, 1e-12), "déjà la vitesse à l'arrivée : la bonne zone, aucune fête")
		ride(false)
	end
	-- 1. descente, à onze moments d'une seconde ; saut, TreadmillMoveExit (à côté du tapis, un gain en retard), consignes d'après le tuto
	for _, case in { { "saut", {} }, { "TreadmillMoveExit", { TreadmillMoveExit = true } }, { "barre partout", { NextZoneOffMatHidden = false } }, { "TreadmillMoveExit et barre partout", { TreadmillMoveExit = true, NextZoneOffMatHidden = false } } } do
		FLAGS = case[2]
		local hides = case[2].NextZoneOffMatHidden ~= false -- 24/12 : la barre seulement sur le tapis
		local texts, dropped, stuck, gone, shown, short = 0, 0, 0, 0, 0, 0
		for i = 0, 10 do
			mount(2e6)
			local each, list = follow()
			local before, given = #list, 300
			play(1, 300, each)
			given += 300
			credit(300)
			for _ = 1, i * 6 do step(FPS) each(0, 0) end
			ride(false)
			if case[2].TreadmillMoveExit then
				P1.Character.HumanoidRootPart.CFrame = CFrame.new(9, 3, 0)
				step(0.3)
				speed(SERVER.speed + 300) -- la seconde déjà courue, payée pendant la descente : sans « + », comme avant
			end
			local cut, last = 0, {}
			for f = 1, 90 do
				step(FPS)
				each(0, 0)
				local flown = {}
				for _, object in named("ZoneGain") do flown[object] = true last[object] = object.Position.Y.Offset end
				for object, y in last do
					if not flown[object] then
						last[object] = nil
						if y > 60 * K then short += 1 end -- disparu en route
					end
				end
				local flying = #named("ZoneGain")
				if flying > 0 then cut = f end
				if flying > 0 and not seen() then dropped += 1 end
			end
			if cut > 60 then stuck += 1 end
			step(2)
			if counter() ~= FormatC.short(SERVER.speed) then texts += 1 end
			if #named("ZoneGain") > 0 then stuck += 1 end
			if not seen() then gone += 1 else shown += 1 end
			P1.Character.HumanoidRootPart.CFrame = CFrame.new(0, 3, 0)
		end
		check(stuck == 0 and dropped == 0 and short == 0, `{case[1]} : descendu, les « + » en vol arrivent à la barre, puis plus rien ({stuck}, {dropped}, {short})`)
		check(texts == 0, `{case[1]} : compteur à la vitesse du serveur`)
		check(if hides then gone == 11 else shown == 11, `{case[1]} : hors du tapis, la barre {if hides then "s'en va" else "reste"} ({gone} fois partie sur 11)`)
		if not hides then check(near(part("Fill").Size.X.Scale, SERVER.speed / 60e6, 1e-12), `{case[1]} : la barre est à la vitesse du serveur`) end
		clean(case[1])
	end
	FLAGS = {}
	errors("descentes")
	-- 2. la zone se débloque au moment où il descend
	for _, flags in { {}, { NextZoneOffMatHidden = false, TreadmillMoveExit = true } } do
		FLAGS = flags
		mount(2900)
		credit(300)
		step(0.5)
		ride(false)
		local flashes, was = 0, false
		play(8, nil, function() local f = part("Flash").Visible if f and not was then flashes += 1 end was = f end)
		check(flashes == 1, `débloquée en descendant du tapis : fêtée une fois ({flashes})`)
		check(if flags.NextZoneOffMatHidden ~= false then not seen() else part("Title").Text == "ZONE 3", "… puis la suite, ou plus rien hors du tapis")
		clean("débloquée en descendant")
	end
	FLAGS = {}
	-- 3. RUN! à douze moments, pendant les vols et pendant la fête
	local bad, late = 0, 0
	for i = 0, 11 do
		mount(if i % 2 == 0 then 2e6 else 2800)
		play(1 + i * 0.1, 300)
		ACT_RUN.on()
		step(FPS) step(FPS)
		if seen() then bad += 1 end
		play(0.2)
		if #named("ZoneGain") > 0 or #named("ZoneStar") > 0 or (seen() and part("Flash").Visible) then late += 1 end
		play(0.2) -- le masque de la fuite cache tout le HUD ; la barre s'arrête au passage suivant
		if #named("ZoneStar", true) > 0 or part("Flash").Visible or loops() > 0 then late += 1 end
		if counter() ~= FormatC.short(SERVER.speed) then bad += 1 end
		local each, list = follow()
		play(2, 300, each)
		if #list > 0 or seen() then bad += 1 end
		ACT_RUN.off()
		step(4)
		if not seen() then bad += 1 end
		step(5)
	end
	check(bad == 0, `RUN! : la barre laisse la place tout de suite, le compteur reste juste, aucun « + » pendant la fuite, puis elle revient ({bad})`)
	check(late == 0, `RUN! : ce qui volait s'efface en 0,12 s ({late})`)
	clean("après RUN!")
	-- 4. fête coupée par RUN!, puis de retour avant la fin : pas de deuxième fête
	mount(2900)
	local flashes, was = 0, false
	local function count() local f = part("Flash").Visible if f and not was then flashes += 1 end was = f end
	play(3, 100, count)
	check(flashes == 1 and part("BandOpen").Visible, "fête en cours")
	ACT_RUN.on() play(0.5, nil, count) ACT_RUN.off() play(8, nil, count)
	check(flashes == 1 and seen() and part("Title").Text == "ZONE 3", `fête coupée par RUN! : pas rejouée ({flashes})`)
	-- atteinte pendant RUN! : dite après
	mount(2900)
	flashes, was = 0, false
	ACT_RUN.on() step(0.5) speed(3100) play(1, nil, count) ACT_RUN.off() play(3, nil, count)
	check(flashes == 1 and part("BandOpen").Visible and part("OpenFull").Text == "ZONE 2 UNLOCKED!", `zone atteinte pendant RUN! : fêtée au retour ({flashes})`)
	step(5)
	clean("fêtes et RUN!")
	errors("RUN!")
	-- 5. deux zones d'un coup, par un gain ; puis par une récompense, « + » en vol
	mount(2900)
	flashes, was = 0, false
	local texts = {}
	play(9, nil, function(i) if i == 1 then credit(400e3) end count() if part("BandOpen").Visible then texts[part("OpenFull").Text] = true end end)
	check(flashes == 1 and texts["ZONE 3 UNLOCKED!"] and texts["ZONE 2 UNLOCKED!"] == nil, `deux zones d'un coup : une seule fête, la plus haute ({flashes})`)
	check(part("Title").Text == "ZONE 4" and counter() == "402K", `… puis la zone 4 (« {part("Title").Text} », {counter()})`)
	mount(2000)
	flashes, was, texts = 0, false, {}
	play(0.6, 300, count)
	speed(400e3)
	play(9, nil, function() count() if part("BandOpen").Visible then texts[part("OpenFull").Text] = true end end)
	check(flashes == 1 and texts["ZONE 3 UNLOCKED!"] and texts["ZONE 2 UNLOCKED!"] == nil, `vitesse venue d'ailleurs pendant les vols : une seule fête ({flashes})`)
	clean("deux zones d'un coup")
	-- une carte juste à côté (BigAnnounce, à gauche de la barre au téléphone) : les 120 % de la fête ne la font pas partir
	mount(2900)
	PLAYER_GUI.UI_Announce.Enabled = true
	local banner = OBJ.Announce.Visible
	OBJ.Big.Visible, OBJ.Announce.Visible = true, false
	step(0.5)
	local missing = 0
	play(3, 200, function() if not seen() then missing += 1 end end)
	check(missing == 0 and part("BandOpen").Visible, `fête à côté d'une grande annonce : la barre reste ({missing})`)
	PLAYER_GUI.UI_Announce.Enabled = false
	OBJ.Big.Visible, OBJ.Announce.Visible = false, banner
	step(6)
	-- 6. deux zones à la suite : la deuxième pendant la fête de la première
	mount(2900)
	flashes, was = 0, false
	play(2, 200, count) credit(400e3) play(10, nil, count)
	check(flashes == 2 and part("Title").Text == "ZONE 4", `la zone 3 pendant la fête de la zone 2 : chacune la sienne ({flashes})`)
	-- 7. renaissance et trail, « + » en vol
	mount(2000)
	play(0.7, 300)
	check(loops() == 1, "pendant les vols : une seule boucle")
	speed(0)
	play(1.5)
	check(counter() == "0" and barSays() == "0" and part("Fill").Size.X.Scale == 0 and part("Title").Text == "ZONE 2", `renaissance pendant les vols : tout à 0 ({counter()}, {barSays()})`)
	play(3, 300)
	play(2)
	check(counter() == "900" and barSays() == "900", "… puis les gains repartent")
	mount(1000)
	play(0.7, 60)
	SERVER.trail = 2
	publish()
	play(3, 60)
	play(2)
	check(counter() == "2.4K" and barSays() == "2.4K", `trail ×2 mis pendant les vols : {counter()} et {barSays()}, 2.4K attendu`)
	SERVER.trail = 1
	publish()
	step(1)
	clean("renaissance et trail")
	errors("vitesse qui change")
	-- 8. HUD recopié (réapparition) pendant les vols, puis pendant la fête
	for _, value in { 2e6, 2900 } do
		mount(value)
		play(1.3, 300)
		local old = hud()
		local new_ = old:Clone()
		for _, child in new_:GetChildren() do if child.Name == "NextZoneGoal" or string.sub(child.Name, 1, 4) == "Zone" then child:Destroy() end end
		old:Destroy()
		new_.Parent = PLAYER_GUI
		OBJ.Counter = el(new_, "Speed")
		play(2, 300)
		check(seen() and #new_:GetChildren() > 0, "HUD recopié : la barre revient")
		play(8)
		local bars = 0
		for _, child in new_:GetChildren() do if child.Name == "NextZoneGoal" then bars += 1 end end
		check(bars == 1 and not part("BandOpen").Visible and barSays() == counter(), `HUD recopié : une seule barre, juste ({bars})`)
		clean("HUD recopié")
	end
	errors("HUD recopié")
	-- 9. tuto : pas de barre
	P1:SetAttribute("TutorialStep", 6)
	mount(100)
	local each, list = follow()
	local extra = 0
	play(3, 6, function(i, t) each(i, t) extra = math.max(extra, pops()) end)
	check(not seen() and #list == 0 and extra > 0, "tuto : pas de barre, les gains comme avant")
	P1:SetAttribute("TutorialStep", nil)
	-- 10. effets réduits
	P1:SetAttribute("VfxEnabled", false)
	mount(2900)
	flashes, was, extra = 0, false, 0
	each, list = follow()
	local scales, starred, live = {}, 0, true
	play(3, 100, function(i, t)
		each(i, t) count()
		extra = math.max(extra, pops())
		scales[scaleOf(bar())] = true
		starred += #named("ZoneStar", true)
		live = live and counter() == FormatC.short(SERVER.speed)
	end)
	local n = 0
	for _ in scales do n += 1 end
	check(#list == 0 and extra > 0 and flashes == 0 and starred == 0 and n == 1 and scales[K], `effets réduits : ni vol, ni poussée, ni étoile, ni flash ; les gains comme avant ({#list}, {flashes}, {starred}, {n})`)
	check(live and part("BandOpen").Visible and part("OpenFull").Text == "ZONE 2 UNLOCKED!", "effets réduits : la zone atteinte est dite, compteur à jour")
	check(loops() == 0, "effets réduits : aucun travail à chaque image")
	step(5)
	speed(150e3)
	step(0.5)
	check(near(part("Fill").Size.X.Scale, 0.5) and barSays() == "150K", "effets réduits : la barre suit la vitesse")
	P1:SetAttribute("VfxEnabled", nil)
	-- coupés pendant un vol : ce qui vole finit, puis comme avant
	mount(2e6)
	play(0.5, 300)
	P1:SetAttribute("VfxEnabled", false)
	play(2.5)
	check(counter() == "2M" and barSays() == counter(), "effets coupés pendant un vol : tout arrive")
	P1:SetAttribute("VfxEnabled", nil)
	clean("effets réduits")
	-- 11. interrupteur coupé en route, puis rallumé
	mount(2e6)
	play(0.8, 300)
	FLAGS = { ZoneGoalV9 = false }
	each, list = follow()
	extra = 0
	play(1, 300) -- le temps d'un passage
	play(3, 300, function(i, t) each(i, t) extra = math.max(extra, pops()) end)
	check(#list == 0 and extra > 0 and part("Goal").Text == "60M SPEED" and bar().AnchorPoint.Y == 0 and counter() == FormatC.short(SERVER.speed), "coupé en route : la barre et les gains d'avant")
	check(#named("ZoneGain", true) == 0 and loops() == 0, "coupé en route : rien ne reste, aucun travail à chaque image")
	FLAGS = {}
	step(1)
	each, list = follow()
	play(2, 300, each)
	check(#list > 5 and part("Goal").Text == "60M", "rallumé : les « + » volent de nouveau")
	-- rythme du tapis coupé en route : rien de bloqué
	mount(3100)
	play(0.3, 300)
	FLAGS = { TreadmillRhythm = false }
	play(5)
	check(counter() == "3.4K", `rythme coupé en route : 3 400 ({counter()})`)
	check(counter() == FormatC.short(SERVER.speed) and barSays() == counter() and #named("ZoneGain") == 0, `rythme coupé en route : le compteur ne reste pas retenu ({counter()}, {barSays()})`)
	FLAGS = {}
	errors("interrupteurs")
	-- 12. rien ne vole : aucun travail à chaque image, 10 s sur le tapis sans gain
	mount(2e6)
	step(2)
	check(loops() == 0, "sur le tapis sans gain : aucun travail à chaque image")
	summary()
	return
end

---------------------------------------------------------------- nu : modèle v9 sans ses éléments neufs
if MODE == "nu" then
	mount(2900)
	local each, list = follow()
	local extra = 0
	play(2, 200, function(i, t) each(i, t) extra = math.max(extra, pops()) end)
	check(#list == 0 and extra > 0, "sans GainFly : les gains comme avant")
	check(part("BandOpen").Visible and part("Title").Visible and part("Title").Text == "ZONE 2" and part("OpenLabel").Visible, "sans OpenFull : « ZONE 2 » et « UNLOCKED! », comme avant")
	step(5)
	check(part("Title").Text == "ZONE 3" and seen(), "… puis la zone 3")
	mount(9e18)
	check(seen() and part("Title").Visible, "tout ouvert : le titre reste")
	step(2)
	errors("modèle sans les éléments neufs")
	summary()
	return
end

---------------------------------------------------------------- rythme : l'horloge du tapis, à chaque image
if MODE == "rythme" then
	mount(2000)
	local frame = 0
	local function line()
		frame += 1
		local s = C.TreadmillRhythmController.GetState()
		print(`T {frame} {s.Rate} {s.Multiplier} {s.Stride} {s.Emitted} {s.Shown} {s.Queued} {s.Pieces} {s.Label} {s.Flash} {#SOUNDS_PLAYED}`)
	end
	play(6, 200, line) play(5, 400, line, 2) play(4, 4000, line, 20) play(3, 200, line)
	ride(false)
	play(3, nil, line)
	return
end

---------------------------------------------------------------- trace : toutes les propriétés des écrans, à chaque image
if MODE == "trace" then
	local KEYS = { "Enabled", "Visible", "Position", "Size", "AnchorPoint", "Rotation", "BackgroundTransparency", "ImageTransparency", "TextTransparency", "Transparency", "Text", "Image", "Scale", "TextColor3", "Color", "LayoutOrder", "StudsOffset", "StudsOffsetWorldSpace", "ZIndex" }
	local function put(value)
		if type(value) ~= "table" then return tostring(value) end
		if type(rawget(value, "X")) == "table" then return `{value.X.Scale},{value.X.Offset},{value.Y.Scale},{value.Y.Offset}` end
		if rawget(value, "X") then return `{value.X},{value.Y},{rawget(value, "Z")}` end
		local mt = getmetatable(value)
		return if mt and mt.__tostring then tostring(value) elseif rawget(value, "Keypoints") then tostring(value.Keypoints[1]) else "table"
	end
	local frame = 0
	local function line()
		frame += 1
		local words = {}
		for _, name in { "UI_HUD", "UI_Chase", "UI_NextPurchase", "UI_ZoneBanner" } do
			local h = 0
			for _, object in { PLAYER_GUI[name], table.unpack(PLAYER_GUI[name]:GetDescendants()) } do
				local props, list = rawget(object, "_props"), { object.Name }
				for _, key in KEYS do if props[key] ~= nil then table.insert(list, put(props[key])) end end
				local text = table.concat(list, "|")
				for i = 1, #text do h = (h * 31 + string.byte(text, i)) % 2147483647 end
			end
			table.insert(words, `{name}={h}`)
		end
		print(`T {frame} {table.concat(words, " ")} pops={pops()} n={#Heartbeat.handlers - IDLE}`)
	end
	mount(2700)
	play(3, 200, line, nil, 1 / 30)
	play(5, nil, line, nil, 1 / 30)
	credit(400e3) play(6, 300, line, nil, 1 / 30)
	ride(false) play(2, nil, line, nil, 1 / 30) ride(true)
	ACT_RUN.on() play(2, 300, line, nil, 1 / 30) ACT_RUN.off() play(4, 300, line, 5, 1 / 30)
	speed(0) play(2, nil, line, nil, 1 / 30)
	speed(9e18) play(5, 1e15, line, nil, 1 / 30)
	C.ZoneBannerController.Show(2) play(5, nil, line, nil, 1 / 30)
	ride(false) play(3, nil, line, nil, 1 / 30)
	return
end

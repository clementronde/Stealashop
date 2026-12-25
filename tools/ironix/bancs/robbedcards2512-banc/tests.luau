---------------------------------------------------------------- robbedcards2512 : le nouvel écran, image par image (voir run.sh)
-- Le serveur est simulé d'après PvPService (10 relevés par seconde : qui est dedans, ou à la porte s'il l'a cassée ; TheftAlert),
-- TheftAlertService (réannonce) et WantedService (5 par seconde). Les vrais services sont joués par le scénario « serveur ».
local NetServer = requireModule(ReplicatedStorage.Shared.Net.Net, "server")
P1:SetAttribute("ShownSpeed", 500)
P1:SetAttribute("Cash", 0)
local ALL = { "HudController", "UiFeelController", "ChaseController", "ChaseFeelController", "UnlockBannerController", "AnnounceController", "AdminAnnouncementController", "ZoneBannerController", "EventTopController", "TreadmillGoalController", "WantedController", "TheftAlertController", "EventBannerController", "LockTrapController" }
lance(if MODE == "voisins" or MODE == "verrou" then ALL else { "WantedController", "TheftAlertController", "LockTrapController" })
local HudMask = requireModule(UI_FOLDER.HudMask, "client")
local Heist = if HEIST_MODULE then requireModule(HEIST_MODULE, "client") else nil

local thieves = {}
local function thief(index)
	if thieves[index] == nil then
		local name = ({ "Bob", "Cy", "Dan", "Eve", "Christopher_The_Second" })[index]
		local player = if index == 1 then P2 else new("Player", { Name = name, UserId = 54 + index, DisplayName = name })
		player.Parent = Players
		thieves[index] = { Player = player, At = "street", Item = false, Banned = false, Breaker = false, Struck = false, Since = 0, Id = player.UserId }
	end
	return thieves[index]
end
local clock, frames = 0, 0
local announced, inWanted = {}, {}
local function reannounce()
	NetServer.Server.TheftAlert:Fire(P1, false)
	for _, t in announced do NetServer.Server.TheftAlert:Fire(P1, true, t.Player, nil) end
	for _, t in thieves do
		if t.Item then NetServer.Server.TheftAlert:Fire(P1, true, t.Player, ITEM.Id) end
	end
end
local function pvp()
	local now, kept, removed = {}, {}, false
	for _, t in thieves do
		if not t.Banned and not t.Item and (t.At == "inside" or (t.At == "door" and t.Breaker)) then table.insert(now, t) end
	end
	for _, t in announced do
		if table.find(now, t) then table.insert(kept, t) elseif not t.Item then removed = true end
	end
	local added = {}
	for _, t in now do
		if not table.find(kept, t) then table.insert(kept, t) table.insert(added, t) end
	end
	announced = kept
	if removed then reannounce() else for _, t in added do NetServer.Server.TheftAlert:Fire(P1, true, t.Player, nil) end end
end
local function wanted()
	for _, t in thieves do
		local inside, was = t.At == "inside" and (not t.Banned or inWanted[t] ~= nil), inWanted[t]
		if inside and was ~= t.Item then
			inWanted[t] = t.Item
			NetServer.Server.Wanted:Fire(P1, t.Id, t.Player.DisplayName, true, t.Item, if t.Item then ITEM.Id else nil)
		elseif not inside and was ~= nil then
			inWanted[t] = nil
			NetServer.Server.Wanted:Fire(P1, t.Id, t.Player.DisplayName, false, was, nil)
		end
	end
end
local function go(t, at)
	t.At, t.Since = at, clock
end
local function take(t)
	t.Item, t.Since = true, clock
	NetServer.Server.TheftAlert:Fire(P1, true, t.Player, ITEM.Id)
end
local function drop(t) -- déposé chez lui, ou rendu
	t.Item = false
	reannounce()
end
local stuns = 0
local function strike(t) -- interdit tout de suite, encore dedans le temps de sa chute
	stuns += 1
	t.Player:SetAttribute("BatStun", stuns)
	t.Banned, t.Struck, t.StruckAt = true, true, clock
	if t.Item then drop(t) end
	t.OutAt = clock + 0.4
end

-- Ce qu'on voit : { gauche, haut, droite, bas } en px de l'écran entier ; nil : pas à l'écran.
local function drawn(object)
	local node = object
	while node and node.ClassName ~= "ScreenGui" do
		if node.Visible == false then return nil end
		node = node.Parent
	end
	if node == nil or not node.Enabled then return nil end
	local at, size = object.AbsolutePosition, object.AbsoluteSize
	if size.X < 1 or size.Y < 1 then return nil end
	return { at.X, at.Y + BAR, at.X + size.X, at.Y + size.Y + BAR }
end
local function lap(a, b, slack) -- de combien ils se recouvrent (px), au-delà de `slack`
	local x, y = math.min(a[3], b[3]) - math.max(a[1], b[1]), math.min(a[4], b[4]) - math.max(a[2], b[2])
	return x > (slack or 1) and y > (slack or 1)
end
local function cards()
	local list = {}
	local wantedGui = PLAYER_GUI:FindFirstChild("UI_Wanted")
	local rows = if wantedGui then wantedGui.List:GetChildren() else {}
	for _, row in rows do
		local id = string.match(row.Name, "^Wanted_(%d+)$")
		local r = if id then drawn(row) else nil
		if r then table.insert(list, { Id = tonumber(id), Rect = r, Row = row, Leaving = row:FindFirstChildOfClass("CanvasGroup") ~= nil }) end
	end
	return list
end
local function banner() return drawn(PLAYER_GUI.UI_TheftAlert.Banner) end
local function plate() return drawn(PLAYER_GUI.UI_TheftAlert.Banner.TimerPlate) end
local function crossOf(card)
	local cross = card.Row:FindFirstChild("Cross", true)
	return cross ~= nil and cross.Visible
end
-- Dernier px permis pour le bloc (note de Clément : 40 % au téléphone, 25 % sur ordinateur).
-- Avec une autre carte en haut (voisins) : jamais passé le milieu de l'écran.
local FLOOR = if MODE == "voisins" then SCREEN_SIZE.Y / 2 elseif PC then 270 else 156

local bad = {} -- faute : nombre d'images
local function fault(what) bad[what] = (bad[what] or 0) + 1 end
local record -- posé par une partie : appelé à chaque image avec les cartes et le bandeau
local LATE = 0.45 -- s : relevé du serveur (0,2), arrivée, tour d'affichage
local bannerY = 0
local function image()
	frames += 1
	clock += IMAGE
	for _, t in thieves do
		if t.OutAt and clock >= t.OutAt then t.OutAt = nil go(t, "street") end
	end
	if frames % 3 == 0 then pvp() end
	if frames % 6 == 0 then wanted() end
	step(IMAGE)
	local object = PLAYER_GUI.UI_TheftAlert.Banner -- Roblox dit AbsolutePosition à la mise en page ; ce faux Roblox ne le dit pas
	if object.AbsolutePosition.Y ~= bannerY then
		bannerY = object.AbsolutePosition.Y
		object:GetPropertyChangedSignal("AbsolutePosition"):Fire()
	end
	local list, top = cards(), banner()
	local byId = {}
	for i, card in list do
		if byId[card.Id] then fault("deux cartes pour un voleur") end
		byId[card.Id] = card
		for j = i + 1, #list do if lap(card.Rect, list[j].Rect, if card.Leaving or list[j].Leaving then 3 else 1) then fault("deux cartes l'une sur l'autre") end end
		if top and lap(card.Rect, top) then fault("une carte sur le bandeau") end
		if top and motionScale(PLAYER_GUI.UI_TheftAlert.Banner) == nil and not near(card.Rect[2] - top[4], 6, 1.01) and not (MODE == "voisins" and card.Rect[2] > top[4]) then fault(`pas 6 px dessous ({card.Rect[2] - top[4]})`) end
		if MODE == "ordres" and OLDSIZE == nil and not near(card.Rect[2], CARTES.y, 1.01) then fault("les cartes bougent en hauteur") end
		if card.Rect[4] > FLOOR then fault(`trop bas ({card.Rect[4]})`) end
		if card.Rect[1] < 0 or card.Rect[3] > SCREEN_SIZE.X then fault("hors de l'écran") end
	end
	for _, t in thieves do
		local card, here = byId[t.Id], not t.Banned and (t.At == "inside" or (t.At == "door" and t.Breaker and not t.Item))
		local since = clock - t.Since
		if card and crossOf(card) and not t.Struck then fault("croix sans coup de batte") end
		if here and since > LATE and record ~= "masque" then
			if card == nil then fault("un voleur sans carte") elseif card.Leaving or crossOf(card) then fault("sa carte part alors qu'il est là") end
		elseif not here and not t.Struck and t.At == "street" and since > LATE + 0.35 and card then
			fault("la carte d'un voleur parti")
		end
		if t.Struck then
			local late = clock - t.StruckAt
			if card and crossOf(card) then t.CrossSeen = (t.CrossSeen or 0) + IMAGE end
			if late > 3 and card and not here then fault("une carte barrée reste") end
		end
	end
	if #list > 0 and top == nil then
		local struck = false
		for _, t in thieves do struck = struck or t.Struck end
		if not struck then fault("des cartes sans le bandeau") end
	end
	return list, top
end
local function play(seconds, each)
	for _ = 1, math.floor(seconds / IMAGE + 0.5) do
		local list, top = image()
		if each then each(list, top) end
	end
end
local function reset()
	for _, t in thieves do
		if t.Item then drop(t) end
		go(t, "street")
		t.Breaker, t.OutAt = false, nil
	end
	play(3.2)
	for _, t in thieves do t.Banned, t.Struck, t.CrossSeen = false, false, nil end
	if #cards() > 0 or banner() then fault("quelque chose reste à l'écran après") end
end
local function faults()
	local out = {}
	for what, n in bad do table.insert(out, `{what} × {n}`) end
	table.sort(out)
	bad = {}
	return if #out == 0 then nil else table.concat(out, " ; ")
end
local function clean(label)
	local f = faults()
	check(f == nil, if f then `{label} : {f}` else label)
end
local function noErrors()
	for _, l in LOG do
		if l.kind == "WARN" and not string.find(l.text, "NightCountdown", 1, true) and not string.find(l.text, "vigile introuvable", 1, true) then check(false, `avertissement : {l.text}`) end
	end
	check(true, "aucun avertissement des contrôleurs")
end
local function out(t, how)
	if how == "objet" then
		take(t)
		play(0.3)
		go(t, "street")
	elseif how == "frappe" then
		strike(t)
	else
		go(t, "street")
	end
end
local ORDERS = { { 1, 2, 3 }, { 1, 3, 2 }, { 2, 1, 3 }, { 2, 3, 1 }, { 3, 1, 2 }, { 3, 2, 1 } }
local HOW = { "vide", "objet", "frappe" }
play(2)

if MODE == "ordres" then
	section("un voleur")
	for _, how in HOW do
		local t = thief(1)
		t.Breaker = true
		go(t, "door")
		local first
		play(0.6, function(list, top) if first == nil and #list > 0 then first = top ~= nil end end)
		check(#cards() == 1 and first == true, `{how} : à la porte cassée, pas encore entré : sa carte, sous le bandeau`)
		go(t, "inside")
		play(1)
		local list, top = cards(), banner()
		if #list == 0 then check(false, `{how} : aucune carte`) reset() continue end
		check(#list == 1 and top ~= nil and near(list[1].Rect[2], CARTES.y, 0.01) and near((list[1].Rect[1] + list[1].Rect[3]) / 2, SCREEN_SIZE.X / 2, 0.6), `{how} : une carte, au milieu, à {CARTES.y} px`)
		check(list[1].Row:FindFirstChild("PlayerName", true).Text == "Bob", `{how} : son nom`)
		check(PLAYER_GUI.UI_TheftAlert.Banner:FindFirstChild("ThiefName") == nil, "aucun élément ajouté au bandeau")
		out(t, how)
		local seen, crossed, above = 0, 0, 0
		play(1.9, function(l)
			for _, card in l do
				seen += IMAGE
				if crossOf(card) then crossed += IMAGE end
				if not near(card.Rect[2], CARTES.y, 0.01) then above += 1 end
			end
		end)
		if how == "frappe" then
			check(crossed > 1.4 and banner() == nil and above == 0, `frappé : l'alerte est finie, sa carte barrée se lit à la même place ({math.floor(crossed * 100) / 100} s)`)
		else
			check(crossed == 0 and seen < 0.8, `{how} : sa carte part sans croix ({math.floor(seen * 100) / 100} s)`)
			check((banner() ~= nil) == (how == "objet"), if how == "objet" then "il court avec l'objet : le bandeau reste, sans carte" else "plus rien")
		end
		reset()
		clean(`un voleur, {how} : aucune faute à aucune image`)
	end
	section("trois voleurs : six ordres d'entrée, six de sortie, chacun sa fin")
	for _, enter in ORDERS do
		for _, leave in ORDERS do
			for _, fate in ORDERS do
				if fate[1] ~= 1 and (enter[1] + leave[1] + fate[2]) % 2 == 1 then continue end -- 108 à 216 suites
				for _, i in enter do go(thief(i), "inside") play(0.25) end
				play(0.35)
				local list = cards()
				if #list ~= 3 then fault("pas trois cartes") end
				for _, i in leave do out(thief(i), HOW[fate[i]]) play(0.3) end
				for i = 1, 3 do if HOW[fate[i]] == "frappe" then play(1.8) if (thief(i).CrossSeen or 0) < 1.3 then fault("croix pas vue") end end end
				reset()
				clean(`entrés {table.concat(enter)}, sortis {table.concat(leave)}, {HOW[fate[1]]} {HOW[fate[2]]} {HOW[fate[3]]}`)
			end
		end
	end
	section("cinq voleurs")
	for round = 1, 10 do
		local order = {}
		for i = 1, 5 do order[i] = (i * (round % 4 + 1) + round) % 5 + 1 end
		for _, i in order do go(thief(i), "inside") play(0.1 * (round % 3)) end
		play(0.7)
		if round % 2 == 0 then for i = 1, 5 do take(thief(i)) end play(0.5) end -- tous chargés : cinq cartes larges
		local list = cards()
		table.sort(list, function(a, b) return a.Rect[1] < b.Rect[1] end)
		check(#list == 5 and PLAYER_GUI.UI_Wanted.List.More.Visible == false, `manche {round} : cinq cartes, pas de « +N » ({#list})`)
		check(near((list[1].Rect[1] + list[5].Rect[3]) / 2, SCREEN_SIZE.X / 2, 1), `manche {round} : au milieu`)
		for k, i in order do
			local t = thief(i)
			local how = HOW[(k + round) % 3 + 1]
			if t.Item and how == "vide" then how = "frappe" end
			if t.Item and how == "objet" then go(t, "street") else out(t, how) end
			play(if round % 2 == 0 then 0.2 else 0.5)
		end
		reset()
		clean(`manche {round} : aucune faute`)
	end
	section("nom trop long")
	go(thief(5), "inside") go(thief(2), "inside")
	play(1)
	for _, card in cards() do
		local label = card.Row:FindFirstChild("PlayerName", true)
		local limit = label:FindFirstChildOfClass("UITextSizeConstraint")
		label:GetPropertyChangedSignal("AbsoluteSize"):Fire() -- Roblox le dit quand la carte est mesurée
		check(label.TextTruncate == "Enum.TextTruncate.AtEnd" and limit.MinTextSize == (if PC then 16 else 11) and limit.MaxTextSize == 40, `{label.Text} : coupé « … » sous {limit.MinTextSize} px, jamais plus petit`)
	end
	section("une fois entrés, ils bougent : revenu tout de suite, repris, entré puis ressorti à la porte")
	for _, gap in { 0.05, 0.15, 0.25, 0.4, 0.6 } do
		go(thief(5), "street") play(gap) go(thief(5), "inside") play(0.8)
		if #cards() ~= 2 then fault("pas deux cartes") end
		clean(`sorti {gap} s, revenu`)
	end
	thief(2).Breaker = true
	go(thief(2), "door") play(1)
	check(#cards() == 2, "le casseur ressorti sur le pas de la porte : sa carte reste, l'alerte l'annonce encore")
	go(thief(2), "street") play(1)
	check(#cards() == 1, "… et part quand il s'éloigne")
	take(thief(5)) play(0.4)
	local wide = cards()[1] or { Rect = { 0, 0, 1, 1 }, Row = { Holding = {} } }
	check(near((wide.Rect[3] - wide.Rect[1]) / (wide.Rect[4] - wide.Rect[2]), 3.1, 0.01) and wide.Row.Holding.Visible, "chargé : la carte large, avec l'objet")
	go(thief(5), "street") play(1)
	check(#cards() == 0 and banner() ~= nil, "parti avec : plus de carte, le bandeau reste")
	go(thief(5), "inside") play(0.6)
	check(#cards() == 1, "revenu avec l'objet : sa carte revient")
	reset()
	clean("aucune faute")
	section("écrans recopiés à la réapparition")
	go(thief(1), "inside") go(thief(2), "inside")
	play(1)
	record = "masque"
	for _, make_ in { nouvelleAlerte, nouvellesCartes } do
		local gui = remplace(make_())
		if gui.Name == "UI_Wanted" then PLAYER_GUI.ChildAdded:Fire(gui) end
	end
	play(0.5)
	record = nil
	play(0.5)
	check(#cards() == 2 and banner() ~= nil and near(cards()[1].Rect[2], CARTES.y, 0.01), "deux cartes sous le nouveau bandeau")
	reset()
	clean("aucune faute")
	section("nouvel écran où ThiefName serait resté")
	local kept = nouvelleAlerte()
	local label = new("TextLabel", { Name = "ThiefName", Text = "PLAYER", Visible = true }, kept.Banner)
	remplace(kept)
	go(thief(1), "inside")
	play(1)
	check(label.Visible == false and #cards() == 1, "caché : la carte porte le nom")
	reset()
	section("posé en deux temps : le bandeau neuf, les cartes d'aujourd'hui (86 px de haut au téléphone, 129 sur ordinateur)")
	OLDSIZE = true
	local gui = nouvellesCartes()
	gui.List.Position, gui.List.Size = UDim2.new(0.5, 0, 0, 62), UDim2.new(1, 0, 0, if PC then 129 else 86)
	gui.List.Template:SetAttribute("NormalSize", UDim2.fromScale(0.849, 1))
	gui.List.Template:SetAttribute("WideSize", UDim2.fromScale(1.721, 1))
	PLAYER_GUI.ChildAdded:Fire(remplace(gui))
	for i = 1, 3 do go(thief(i), "inside") end
	play(1)
	check(#cards() == 3 and near(cards()[1].Rect[2], CARTES.y, 0.01), `trois cartes, 6 px sous le bandeau ({#cards()})`)
	reset()
	clean("aucune faute")
	section("l'inverse : les cartes neuves, le bandeau d'aujourd'hui")
	PLAYER_GUI.ChildAdded:Fire(remplace(nouvellesCartes()))
	local old = nouvelleAlerte()
	old.Banner.TimerPlate:Destroy()
	new("TextLabel", { Name = "ThiefName", Text = "PLAYER" }, old.Banner)
	remplace(old)
	go(thief(1), "inside") go(thief(2), "inside")
	record = "masque"
	local shown = 0
	play(2, function(list) shown += #list end)
	check(shown == 0 and (old.Banner.ThiefName.Text == "CY, BOB" or old.Banner.ThiefName.Text == "BOB, CY") and old.Banner.ThiefName.Visible, `comme cette nuit : les noms dans le bandeau ({old.Banner.ThiefName.Text}), pas de carte ({shown})`)
	noErrors()
	summary()
	return
end

---------------------------------------------------------------- le décompte du verrou, et la ligne de l'enfermé
local function lock(state, seconds)
	P1:SetAttribute("LockTrapEndsAt", if seconds then EPOCH + now() + seconds else nil)
	P1:SetAttribute("LockTrapState", state)
end
local function lineGui() return PLAYER_GUI:FindFirstChild(if VERROU == "V0" then "LockTrapV0" else "UI_LockTrap") end
local function line()
	local gui = lineGui()
	return if gui then drawn(if VERROU == "V0" then gui.Message else gui.Banner) else nil
end
local function bigTimer()
	local gui = if VERROU == "V0" then lineGui() else nil
	local label = if gui then gui:FindFirstChild("Timer") else nil
	return if label then drawn(label) else nil
end
if MODE == "verrou" then
	section("propriétaire : le décompte est dans le bandeau")
	go(thief(1), "inside") go(thief(2), "inside")
	play(1)
	check(plate() == nil, "pas de verrou : la plaque est éteinte")
	lock("Hunt", 15)
	local wrong, shownLine, texts = {}, 0, {}
	local start = clock
	play(15, function()
		local left = 15 - (clock - start)
		local text = PLAYER_GUI.UI_TheftAlert.Banner.TimerPlate.Timer.Text
		if clock - start > 0.25 then
			-- arrondi au-dessus, écrit au plus 0,2 s (et une image) après
			local a, b = `{math.ceil(left - 1e-6) + 0}s`, `{math.ceil(left + 0.2 + IMAGE - 1e-6)}s`
			if plate() == nil or (text ~= a and text ~= b) then table.insert(wrong, `{text} au lieu de {a}`) end
			if texts[#texts] ~= text then table.insert(texts, text) end
		end
		if line() then shownLine += 1 end
	end)
	check(#wrong == 0, `quinze secondes, juste à chaque image ({table.concat(wrong, ", ", 1, math.min(#wrong, 3))})`)
	check(texts[1] == "15s" and texts[2] == "14s" and table.find(texts, "1s") ~= nil and #texts >= 15, `15s, 14s … 1s ({#texts} textes)`)
	check(shownLine == 0, `UI_LockTrap n'est jamais montré ({shownLine})`)
	check(#cards() == 2, "les deux cartes restent")
	lock("Escaping")
	play(0.4)
	check(plate() == nil and line() == nil, "ils s'échappent : plaque éteinte, pas de ligne par-dessus l'alerte")
	lock("Chase")
	go(thief(1), "street") strike(thief(2)) 
	local over = 0
	play(2.5, function(list)
		local r = line()
		for _, card in list do if r and lap(card.Rect, r) then over += 1 end end
	end)
	check(over == 0 and line() ~= nil, `alerte finie : « Jump through a window… » revient, jamais sur la carte barrée ({over})`)
	lock(nil)
	reset()
	clean("propriétaire : aucune faute")

	section("écran de duel : le bandeau est masqué, les cartes aussi")
	go(thief(1), "inside") go(thief(2), "inside")
	play(1)
	record = "masque"
	local seen = 0
	for k = 1, 6 do -- à plusieurs moments du relevé des affiches
		HudMask.Push("LockDuel", { HideScreens = { "UI_TheftAlert" }, Also = { "UI_TheftAlert" } })
		play(1.3 + IMAGE, function(list, top) seen += #list + (if top then 1 else 0) end)
		HudMask.Pop("LockDuel")
		play(0.5 + k * IMAGE)
	end
	check(seen == 0, `ni bandeau, ni carte, dès la première image ({seen})`)
	record = nil
	check(#cards() == 2 and banner() ~= nil, "puis le bloc entier")
	reset()
	clean("duel : aucune faute")

	section("des gens enfermés, sans alerte de vol : la ligne ne revient pas non plus")
	lock("Hunt", 10)
	play(1)
	check(line() == nil and plate() == nil, "rien à l'écran (limite connue : pas de bandeau, pas de décompte)")
	lock(nil)
	play(0.5)

	section("enfermé chez un autre")
	lock("Trapped", 15)
	play(0.7)
	local r = line()
	check(r ~= nil and (VERROU == "V0" or near(r[2], BANDEAU.y, 0.1)), `ma boutique est calme : la ligne se voit{if VERROU == "V0" then "" else ", tout en haut"} ({r and r[2]})`)
	check(plate() == nil, "la plaque de l'alerte reste éteinte")
	go(thief(1), "inside") go(thief(3), "inside")
	local both, over2 = 0, 0
	play(2, function(list, top)
		local l, t = line(), bigTimer()
		if l == nil then fault("la ligne de l'enfermé disparaît") return end
		for _, card in list do
			if lap(card.Rect, l) then over2 += 1 end
			if t and lap(card.Rect, t) then over2 += 1 end
		end
		if top and lap(top, l) then over2 += 1 end
		if t and lap(t, l, 2) then fault("la ligne sur ses secondes") end
		both += if #list > 0 then 1 else 0
	end)
	check(both > 40 and over2 <= 4, `ma boutique est braquée en même temps : bandeau, deux cartes, puis la ligne ; elle a fini de descendre au relevé d'après ({over2} images)`)
	r = line()
	check(r ~= nil and r[2] >= CARTES.y + CARTES.h - 0.1, `sous les cartes ({r and r[2]} px)`)
	local late = 0
	play(1, function(list) for _, card in list do if lap(card.Rect, line()) then late += 1 end end end)
	check(late == 0, "et y reste")
	lock("Escape")
	play(0.5)
	check(line() ~= nil and string.find((if VERROU == "V0" then lineGui().Message else lineGui().Banner.Message).Text, "window") ~= nil, "« Escape through the window! » : sa ligne à lui, toujours")
	reset()
	play(0.5)
	r = line()
	check(r ~= nil and (if VERROU == "V0" then near((r[2] + r[4]) / 2, SCREEN_SIZE.Y * 0.22, 1) else near(r[2], BANDEAU.y, 0.1)), `boutique calme : elle remonte ({r and r[2]})`)
	lock(nil)
	play(0.5)
	check(line() == nil, "sorti : plus de ligne")
	clean("enfermé : aucune faute")
	noErrors()
	summary()
	return
end

---------------------------------------------------------------- les autres cartes du haut, avec le bloc à l'écran
local function boost(seconds)
	Workspace:SetAttribute("AdminAbuseFactor_Speed", if seconds then 2 else nil)
	Workspace:SetAttribute("AdminAbuseEndsAt_Speed", if seconds then EPOCH + now() + seconds else nil)
	Workspace:SetAttribute("AdminAbuseList", if seconds then "Speed" else nil)
end
requireModule(CONTROLLERS.ZoneGateController, "client").zone = 2
local ACT = {
	Row = { on = function() boost(1e6) end, off = function() boost(nil) end },
	Run = { on = function() NetServer.Server.ChaseState:Fire(P1, true, nil) end, off = function() NetServer.Server.ChaseState:Fire(P1, false) end },
	Admin = { on = function() C.AdminAnnouncementController.Show("Hello everyone", 5, 7, "Alex") end, off = function() C.AdminAnnouncementController.Clear(7) end },
	Zone = { on = function() C.ZoneBannerController.Show(2) end, off = function() end },
	Announce = { on = function() C.AnnounceController.Push("Bob GOT Crown", "MYTHIC", nil, "x", 3) end, off = function() end },
	Secured = { on = function() NetServer.Server.ItemSecured:Fire(P1, ITEM.Id, 5, 3, nil, "Store") end, off = function() end },
	Offer = { on = function() P1:SetAttribute("Cash", 1e9) end, off = function() P1:SetAttribute("Cash", 0) C.UnlockBannerController.Close() end },
	Timer = { on = function() Heist.Emit("store", EPOCH + now() + 6) end, off = function() Heist.Emit("store", EPOCH + now() - 1) end },
	Bar = { on = function() P1:SetAttribute("TrainingMachine", "Treadmill") end, off = function() P1:SetAttribute("TrainingMachine", nil) end },
}
local function other(name)
	if name == "Bar" then
		local bar = PLAYER_GUI.UI_HUD:FindFirstChild("NextZoneGoal")
		return if bar then drawn(bar) else nil
	elseif name == "Zone" then
		return if C.ZoneBannerController.GetState().Alpha > 0 then drawn(OBJ.Zone) else nil
	elseif name == "Row" or name == "Admin" then
		local all = nil
		for _, child in OBJ[name]:GetChildren() do
			local r = if child:IsA("GuiObject") then drawn(child) else nil
			if r then all = if all then { math.min(all[1], r[1]), math.min(all[2], r[2]), math.max(all[3], r[3]), math.max(all[4], r[4]) } else r end
		end
		return all
	end
	return drawn(OBJ[name])
end
for _, name in { "Row", "Run", "Admin", "Zone", "Announce", "Secured", "Offer", "Timer", "Bar" } do
	for _, blockFirst in { true, false } do
		local label = if blockFirst then `braquage puis {name}` else `{name} puis braquage`
		local on, off = 0, 0
		record = "masque"
		local function look(list)
			local r = other(name)
			if r then on += IMAGE end
			for _, card in list do if r and lap(card.Rect, r, 4) then off += IMAGE break end end
		end
		local function rob() go(thief(1), "inside") go(thief(2), "inside") go(thief(3), "inside") end
		if blockFirst then rob() else ACT[name].on() end
		play(1.2, look)
		if blockFirst then ACT[name].on() else rob() end
		play(3, look)
		local count = #cards()
		for i = 1, 3 do out(thief(i), HOW[i]) play(0.4, look) end
		play(1, look)
		ACT[name].off()
		play(1.5, look)
		-- ITEM SECURED et la proposition d'achat croisent le bloc en entrant ou en partant, comme cette nuit le bandeau (0,2 à 0,4 s).
		check(off <= (if name == "Secured" or name == "Offer" then 0.4 elseif name == "Announce" or name == "Timer" then 0.14 else 0.07), `{label} : jamais une carte dessus ({math.floor(off * 100) / 100} s, {name} vu {math.floor(on * 10) / 10} s)`)
		check(if name == "Run" then count == 0 else count == 3, `{label} : {count} cartes`)
		record = nil
		bad["un voleur sans carte"] = nil
		reset()
		play(5)
		local f = faults()
		check(f == nil, `{label} : {f or "aucune autre faute"}`)
	end
end
section("un événement et le chrono du braquage : au téléphone le bandeau se range (EventTop/Under), les cartes avec lui")
ACT.Row.on()
play(4)
ACT.Timer.on()
play(0.5)
go(thief(1), "inside") go(thief(2), "inside")
play(1.5)
check(if PC then #cards() == 2 and banner() ~= nil else #cards() == 0 and banner()[4] < 0, `{#cards()} cartes, bandeau à {banner() and banner()[2]}`)
ACT.Timer.off()
play(1)
check(#cards() == 2 and banner()[2] > 0, "chrono fini : le bloc revient")
ACT.Row.off()
noErrors()
summary()

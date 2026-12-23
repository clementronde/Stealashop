
-- Banc boxcard : scénarios (voir run.sh). Attentes en littéraux : textes de L-1013, durées de Config/Announce (4 s, l'aube
-- 5 s), écran relevé dans le DEV v2864 le 23/12.
local ON = PASS ~= "coupe"
checks, fails = 0, 0

-- Horloge : task.wait rend la main après `d` s de l'horloge du banc.
fakeTask.wait = function(d)
	local co = coroutine.running()
	table.insert(delays, { at = clock + (d or 0), fn = function()
		local ok, err = coroutine.resume(co)
		if not ok then error(err, 0) end
	end })
	return coroutine.yield()
end
fakeTask.spawn = function(fn, ...)
	local ok, err = coroutine.resume(coroutine.create(fn), ...)
	if not ok then error(err, 0) end
end
local function run(seconds)
	for _ = 1, math.floor(seconds / 0.05 + 0.5) do advance(0.05) end
end
Color3 = {
	new = function(r, g, b) return { R = r or 0, G = g or 0, B = b or 0 } end,
	fromRGB = function(r, g, b) return { R = r / 255, G = g / 255, B = b / 255 } end,
	fromHex = function(h)
		h = string.gsub(h, "#", "")
		return { R = tonumber(h:sub(1, 2), 16) / 255, G = tonumber(h:sub(3, 4), 16) / 255, B = tonumber(h:sub(5, 6), 16) / 255 }
	end,
}
-- UDim2 additionnable (la sortie qui défile).
local U = {}
U.__add = function(a, b)
	return setmetatable({ X = { Scale = a.X.Scale + b.X.Scale, Offset = a.X.Offset + b.X.Offset }, Y = { Scale = a.Y.Scale + b.Y.Scale, Offset = a.Y.Offset + b.Y.Offset } }, U)
end
local function u2(xs, xo, ys, yo) return setmetatable({ X = { Scale = xs, Offset = xo }, Y = { Scale = ys, Offset = yo } }, U) end
UDim2 = { new = u2, fromScale = function(x, y) return u2(x, 0, y, 0) end, fromOffset = function(x, y) return u2(0, x, 0, y) end }

local DECALS = {
	"ANNONCEFOND_Legendary", "ANNONCEFOND_Mythic", "ANNONCEFOND_Secret", "ANNONCE_Legendary", "ANNONCE_Mythic", "ANNONCE_Secret",
	"ANNONCEFOND_Divine", "ANNONCE_Divine", "ANNONCE_Z5_Legendary", "ANNONCE_Z6_Legendary", "ANNONCE_Z6_Mythic", "ANNONCE_Z7_Legendary", "ANNONCE_Z7_Mythic",
}

-- opts.without : élément de BoxCard ou Decal retiré ; opts.noCard : écran d'avant.
local function announceWorld(opts)
	opts = opts or {}
	local player = new("Player", "Local", { UserId = 1 })
	local playerGui = player:Add(new("PlayerGui", "PlayerGui"))
	local gui = playerGui:Add(new("ScreenGui", "UI_Announce", { Enabled = false }))
	local banner = gui:Add(new("Frame", "Banner", { Visible = true }))
	banner:SetAttribute("Appear", "Pop")
	local bannerMessage = banner:Add(new("TextLabel", "Message", { Text = "", RichText = true, Position = u2(0.5, 0, 0.5, 0), Size = u2(1, 0, 1, 0), TextTransparency = 0, TextStrokeTransparency = 1 }))
	banner:Add(new("TextLabel", "Detail", { Text = "" }))
	banner:Add(new("ImageLabel", "Icon", { Image = "posée" }))
	local card = new("Frame", "BoxCard", { Visible = false })
	card:Add(new("ImageLabel", "Fond", { Image = "posé" }))
	card:Add(new("ImageLabel", "Icon", { Image = "posée" }))
	local message = card:Add(new("TextLabel", "Message", { Text = "LEGENDARY BOX", Position = u2(0.392857134, 0, 0.170731708, 0), Size = u2(0.578571439, 0, 0.268292695, 0), TextTransparency = 0, TextStrokeTransparency = 1 }))
	local stroke = message:Add(new("UIStroke", "Stroke", { Transparency = 0 }))
	local detail = card:Add(new("TextLabel", "Detail", { Text = "ZONE 6", Position = u2(0.392857134, 0, 0.48780489, 0), Size = u2(0.578571439, 0, 0.378048778, 0), TextTransparency = 0, TextStrokeTransparency = 1 }))
	detail:Add(new("UIStroke", "Stroke", { Transparency = 0 }))
	detail:Add(new("UIGradient", "Gold", { Enabled = false }))
	if not opts.noCard then gui:Add(card) end

	local motions = {}
	local function note(what)
		table.insert(motions, { what = what, at = clock, card = card.Visible, appear = card:GetAttribute("Appear") })
	end
	local sent = {}
	local w = world({
		gameId = if PASS == "prod" then 0 else DEV_GAME,
		player = player,
		services = { Players = { LocalPlayer = player, GetPlayers = function() return { player } end } },
		stubs = {
			["shared/Net/Net"] = {
				Server = { Announce = { Fire = function(_, _p, ...) table.insert(sent, table.pack(...)) end }, Notify = { Fire = function() end } },
				Client = {},
			},
			["client/Controllers/UI/Motion"] = {
				Open = function(g) g.Enabled = true note("open") end,
				Close = function(g, after)
					note("close")
					fakeTask.delay(0.2, function() g.Enabled = false if after then after() end end) -- Pop : sortie de 0,2 s
				end,
			},
		},
	})
	-- Le parent des nœuds de module est un nœud : ReplicatedStorage.Assets est l'arbre d'instances du banc.
	local icons = w.assetsUI.Parent:Add(new("Folder", "Icons"))
	local folder = icons:Add(new("Folder", "Annonce"))
	for _, name in DECALS do
		if name ~= opts.without then folder:Add(new("Decal", name, { Texture = "tex:" .. name })) end
	end
	for _, rarity in { "Legendary", "Mythic", "Secret", "Divine" } do
		icons:Add(new("Decal", "ICON_BOX_" .. rarity, { Texture = "tex:ICON_BOX_" .. rarity }))
	end
	if opts.without then
		local gone = card:FindFirstChild(opts.without, true)
		if gone then gone.Parent = nil end
	end
	local Announce = w.req("shared/Announce")
	local Rarities = w.req("shared/Config/Rarities")
	local api = w.req("client/Controllers/AnnounceController")
	local function deliver()
		for _, args in sent do api.Push(table.unpack(args, 1, args.n)) end
		table.clear(sent)
	end
	return {
		w = w, api = api, gui = gui, banner = banner, bannerMessage = bannerMessage, card = card, message = message, detail = detail, stroke = stroke, motions = motions,
		dawn = function(rarity, zone) Announce.dawnBox(assert(Rarities.ById[rarity], rarity), zone) deliver() end,
		boxes = function(rarity, zone, count, night) Announce.boxes(assert(Rarities.ById[rarity], rarity), "Pirate Cove", zone, count, night) deliver() end,
		text = function(...) Announce.send(...) deliver() end,
		gold = function() return detail:FindFirstChild("Gold").Enabled end,
		back = function() return card:FindFirstChild("Fond").Image end,
		icon = function() return card:FindFirstChild("Icon").Image end,
	}
end
local function inCard(a) return a.gui.Enabled and a.card.Visible and not a.banner.Visible end
local function inBanner(a) return a.gui.Enabled and a.banner.Visible and not a.card.Visible end

-- 1. Une carte par rareté et par zone : textes, doré, fond, icône.
for _, c in {
	{ "Legendary", 6, "LEGENDARY BOX", "ZONE 6", false, "ANNONCEFOND_Legendary", "ANNONCE_Z6_Legendary" },
	{ "Legendary", 5, "LEGENDARY BOX", "ZONE 5", false, "ANNONCEFOND_Legendary", "ANNONCE_Z5_Legendary" },
	{ "Legendary", 3, "LEGENDARY BOX", "ZONE 3", false, "ANNONCEFOND_Legendary", "ANNONCE_Legendary" },
	{ "Mythic", 7, "MYTHIC BOX", "ZONE 7", true, "ANNONCEFOND_Mythic", "ANNONCE_Z7_Mythic" },
	{ "Mythic", 5, "MYTHIC BOX", "ZONE 5", true, "ANNONCEFOND_Mythic", "ANNONCE_Mythic" },
	{ "Mythic", 12, "MYTHIC BOX", "ZONE 12", true, "ANNONCEFOND_Mythic", "ANNONCE_Mythic" },
	{ "Secret", 6, "SECRET BOX", "ZONE 6", true, "ANNONCEFOND_Secret", "ANNONCE_Secret" },
} do
	local label = `{c[1]} zone {c[2]}`
	local a = announceWorld()
	a.dawn(c[1], c[2])
	if ON then
		check(inCard(a), label .. " : la carte, pas le bandeau")
		check(a.message.Text == c[3] and a.detail.Text == c[4], `{label} : « {c[3]} », « {c[4]} » (reçu « {a.message.Text} », « {a.detail.Text} »)`)
		check(a.gold() == c[5], `{label} : doré {c[5]}`)
		check(a.back() == "tex:" .. c[6] and a.icon() == "tex:" .. c[7], `{label} : fond et icône (reçu {a.back()}, {a.icon()})`)
	else
		check(inBanner(a) and a.back() == "posé", label .. " : coupé, le bandeau, carte intouchée")
	end
	check(a.api.GetState().Fallbacks == 0, label .. " : aucun repli")
end

-- 2. Même durée, même entrée et même sortie que le bandeau (aube : 5 s puis le texte défile 0,6 s ; jour : 4 s), tout remis.
do
	local a = announceWorld()
	a.dawn("Mythic", 6)
	local open = a.motions[1]
	check(open.what == "open" and (not ON or open.card and open.appear == "Pop"), "aube : entrée par l'Appear du bandeau (Pop)")
	run(4.9)
	check(a.motions[2] == nil and (not ON or a.message.TextTransparency == 0), "aube : encore là à 4,9 s, texte entier")
	run(0.2)
	if ON then
		check(a.message.TextTransparency == 1 and a.detail.TextTransparency == 1 and a.stroke.Transparency == 1, "aube : à 5 s, tout le texte de la carte s'efface, contour compris")
		check(math.abs(a.message.Position.Y.Scale - (0.170731708 - 0.268292695)) < 1e-9, "aube : Message monte d'une hauteur")
	end
	check(a.motions[2] == nil, "aube : l'écran attend la fin du défilement (0,6 s)")
	run(0.6)
	check(a.motions[2] ~= nil and math.abs(a.motions[2].at - open.at - 5.6) < 0.101, "aube : sortie à 5,6 s")
	check(a.api.GetLastExit() == "Scroll" and a.api.GetLastHold() == 5, "aube : 5 s, sortie qui défile")
	run(2)
	check(not a.gui.Enabled and not a.card.Visible and a.banner.Visible, "aube : carte rangée, bandeau rendu")
	check(a.card:GetAttribute("Appear") == nil, "aube : attribut Appear de la carte rendu")
	check(a.message.TextTransparency == 0 and a.detail.TextTransparency == 0 and a.stroke.Transparency == 0 and a.message.Position.Y.Scale == 0.170731708 and a.detail.Position.Y.Scale == 0.48780489, "aube : texte remis à sa place")

	a = announceWorld()
	a.boxes("Mythic", 6, 3, false)
	check(if ON then inCard(a) and a.detail.Text == "ZONE 6" else inBanner(a), "jour : la même carte")
	run(4.3)
	check(a.api.GetLastExit() == "Close" and a.api.GetLastHold() == 4 and a.motions[2] ~= nil and math.abs(a.motions[2].at - a.motions[1].at - 4) < 0.101, "jour : 4 s, sortie simple")
end

-- 3. Colis de nuit annoncés tout de suite (DawnBoxAnnounce coupé) : la zone vient de la petite ligne.
do
	local a = announceWorld()
	local args = { '<font color="#FFC21A">LEGENDARY</font> box just appeared at Pirate Cove!', "Zone 5 · until dawn", "ICON_BOX_Legendary", "A LEGENDARY box just appeared at Pirate Cove!" }
	a.api.Push(table.unpack(args))
	check(if ON then inCard(a) and a.detail.Text == "ZONE 5" and a.icon() == "tex:ANNONCE_Z5_Legendary" else inBanner(a), "nuit : zone 5 lue dans « Zone 5 · until dawn »")
end

-- 4. Le bandeau comme avant : Divin, autres annonces, carte ou image absente.
do
	local a = announceWorld()
	a.dawn("Divine", 7)
	check(inBanner(a) and a.back() == "posé" and string.find(a.bannerMessage.Text, "box is in Zone 7!", 1, true) ~= nil, "Divin : le bandeau, même si ses images existent")
	a = announceWorld()
	a.text("Bob gave the whole server LUCK!", "Zone 5 · until dawn", "ICON_Banana")
	check(inBanner(a) and a.bannerMessage.Text == "Bob gave the whole server LUCK!", "autre annonce : le bandeau")
	a = announceWorld()
	a.text("A box", "somewhere", "ICON_BOX_Mythic")
	check(inBanner(a), "colis sans zone connue : le bandeau")
	for _, gone in { "Fond", "Icon", "Message", "Detail", "Gold", "ANNONCEFOND_Mythic", "ANNONCE_Mythic" } do
		a = announceWorld({ without = gone })
		a.dawn("Mythic", 5)
		check(inBanner(a) and string.find(a.bannerMessage.Text, "MYTHIC", 1, true) ~= nil, gone .. " absent : le bandeau")
	end
	a = announceWorld({ noCard = true })
	a.dawn("Mythic", 6)
	check(inBanner(a), "écran d'avant (sans BoxCard) : le bandeau")
	run(8)
	check(not a.gui.Enabled and a.banner.Visible, "écran d'avant : refermé")
end

-- 5. Même file : la suivante (un bandeau) attend la fin de la carte, et retrouve son bandeau.
do
	local a = announceWorld()
	a.dawn("Secret", 6)
	a.text("Hello", "", "")
	check(a.api.GetState().Queue == 1, "file : la seconde annonce attend")
	run(5.5)
	check(a.bannerMessage.Text ~= "Hello", "file : rien ne se superpose")
	run(1.5)
	check(inBanner(a) and a.bannerMessage.Text == "Hello" and a.bannerMessage.TextTransparency == 0, "file : puis le bandeau, texte entier")
	run(6)
	check(not a.gui.Enabled and a.banner.Visible and not a.card.Visible, "file : tout refermé")
end

print(`banc boxcard {PASS} : {checks} vérification(s), {fails} échec(s)`)

-- Banc grandeannonce (L-1008 point 4 (b) ; Features.BigAnnounceRarity / BigAnnounceRarityDev). SOURCES, VERBOSE et MODE
-- posés par run.sh. MODE = "on" (jeu DEV), "prod" (IsDev faux, Features du dépôt) ou "coupe" (les deux à false, jeu DEV).
-- Vrais modules : AnnounceController, Config/Features, DeepFreeze, Announce, Rarities, SecuredCard, Contract/Find.
-- Faux : Items, Icons, Format, ProductIds, l'écran UI_Announce, le moteur (arbre, task, Heartbeat). Attentes en dur.
local checks, fails = 0, 0
local function check(label, cond, detail)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. MODE .. " " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	end
end

local Color = {}
Color.__index = Color
local function rgb(r, g, b)
	return setmetatable({ R = r, G = g, B = b }, Color)
end
function Color:Lerp(o, a)
	return rgb(self.R + (o.R - self.R) * a, self.G + (o.G - self.G) * a, self.B + (o.B - self.B) * a)
end
local Color3 = {
	new = function(r, g, b)
		return rgb(r or 0, g or 0, b or 0)
	end,
	fromRGB = function(r, g, b)
		return rgb(r / 255, g / 255, b / 255)
	end,
	fromHex = function(h)
		h = string.gsub(h, "#", "")
		return rgb(tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255)
	end,
}
local function hex(c)
	return string.format("#%02X%02X%02X", math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
end

local CLOCK, queue = 0, {}
local task = {
	spawn = function(fn, ...)
		local co = coroutine.create(fn)
		local ok, err = coroutine.resume(co, ...)
		if not ok then
			error(err, 0)
		end
	end,
	wait = function(delay)
		local co = coroutine.running()
		table.insert(queue, { at = CLOCK + (delay or 0), co = co })
		coroutine.yield()
	end,
}
local beats = {}
local heartbeat = {
	Connect = function(_, fn)
		beats[fn] = true
		return {
			Disconnect = function()
				beats[fn] = nil
			end,
		}
	end,
}
local function advance(seconds)
	local target = CLOCK + seconds
	while CLOCK < target - 1e-9 do
		CLOCK += 0.1
		local due, rest = {}, {}
		for _, item in queue do
			table.insert(if item.at <= CLOCK + 1e-9 then due else rest, item)
		end
		queue = rest
		for _, item in due do
			local ok, err = coroutine.resume(item.co)
			if not ok then
				error(err, 0)
			end
		end
		for fn in beats do
			fn(0.1)
		end
	end
end

local GUI = { Frame = true, TextLabel = true, ImageLabel = true }
local Node = {}
local function node(class, name, parent)
	local n = setmetatable({ ClassName = class, Name = name, kids = {} }, Node)
	if parent then
		table.insert(parent.kids, n)
		rawset(n, "Parent", parent)
	end
	return n
end
Node.__index = function(t, k)
	if Node[k] ~= nil then
		return Node[k]
	end
	for _, c in rawget(t, "kids") do
		if c.Name == k then
			return c
		end
	end
	return nil
end
function Node:IsA(class)
	return self.ClassName == class or (class == "GuiObject" and GUI[self.ClassName] == true)
end
function Node:FindFirstChild(name, recursive)
	for _, c in self.kids do
		if c.Name == name then
			return c
		end
	end
	if recursive then
		for _, c in self.kids do
			local found = c:FindFirstChild(name, true)
			if found then
				return found
			end
		end
	end
	return nil
end
function Node:WaitForChild(name)
	return assert(self:FindFirstChild(name), "WaitForChild " .. name)
end
function Node:FindFirstChildOfClass(class)
	for _, c in self.kids do
		if c.ClassName == class then
			return c
		end
	end
	return nil
end
function Node:GetDescendants()
	local list = {}
	for _, c in self.kids do
		table.insert(list, c)
		for _, d in c:GetDescendants() do
			table.insert(list, d)
		end
	end
	return list
end

local GOLD = "#FFC21A" -- doré posé par Clément sur RarityBack
local RARITIES = {
	{ "Common", "#B0B7C3" },
	{ "Uncommon", "#2FE08F" },
	{ "Rare", "#2F9BFF" },
	{ "Epic", "#A855F7" },
	{ "Legendary", "#FFC21A" },
	{ "Mythic", "#FF3B5C" },
}

-- old = true : la carte d'avant le 22/12, sans RarityBack.
local function world(isDev, old)
	queue, beats = {}, {}
	local rs = node("Folder", "ReplicatedStorage")
	local shared = node("Folder", "Shared", rs)
	local config = node("Folder", "Config", shared)
	local contract = node("Folder", "Contract", shared)
	for _, n in { "Features", "DeepFreeze", "Announce", "Rarities", "SecuredCard", "Items", "ProductIds" } do
		node("ModuleScript", n, config)
	end
	node("ModuleScript", "Find", contract)
	node("ModuleScript", "Icons", contract)
	node("ModuleScript", "Format", shared)
	local controllers = node("Folder", "Controllers")
	local this = node("ModuleScript", "AnnounceController", controllers)

	local players = node("Players", "Players")
	local me = node("Player", "Me")
	players.LocalPlayer = me
	local playerGui = node("PlayerGui", "PlayerGui", me)
	local gui = node("ScreenGui", "UI_Announce", playerGui)
	gui.Enabled = false
	local banner = node("Frame", "Banner", gui)
	banner.Visible = true
	local bannerMessage = node("TextLabel", "Message", banner)
	bannerMessage.Text, bannerMessage.RichText = "", true
	local big = node("Frame", "BigAnnounce", gui)
	big.Visible = false
	local back = nil
	if not old then
		back = node("ImageLabel", "RarityBack", big)
		back.ImageColor3 = Color3.fromHex(GOLD)
	end
	local message = node("TextLabel", "Message", big)
	message.Text = ""

	local byId = {}
	for _, r in RARITIES do
		byId["It" .. r[1]] = { Rarity = r[1], DisplayName = r[1] .. " thing" }
	end
	byId.ItSecret = { Rarity = "Secret", DisplayName = "Secret thing" }
	byId.ItOdd = { Rarity = "Nope", DisplayName = "Odd thing" }

	local fakes = {
		Items = { ById = byId },
		ProductIds = { IsDev = isDev },
		Icons = { Prefix = "ICON_", get = function() return nil end },
		Format = { money = function(v) return "$" .. v end },
	}
	local paths = {
		AnnounceController = "src/client/Controllers/AnnounceController.luau",
		Features = "src/shared/Config/Features.luau",
		DeepFreeze = "src/shared/Config/DeepFreeze.luau",
		Announce = "src/shared/Config/Announce.luau",
		Rarities = "src/shared/Config/Rarities.luau",
		SecuredCard = "src/shared/Config/SecuredCard.luau",
		Find = "src/shared/Contract/Find.luau",
	}
	local cache = {}
	local game = {
		GetService = function(_, name)
			return ({ Players = players, ReplicatedStorage = rs, RunService = { Heartbeat = heartbeat }, TweenService = {} })[name]
		end,
	}
	local function req(m)
		if cache[m] == nil then
			local value = fakes[m.Name]
			if value == nil then
				local fn = assert(loadstring(assert(SOURCES[paths[m.Name]], m.Name), "=" .. m.Name))
				setfenv(fn, setmetatable({ script = m, require = req, game = game, task = task, Color3 = Color3 }, { __index = getfenv(1) }))
				value = fn()
			end
			cache[m] = value
		end
		return cache[m]
	end
	return {
		api = req(this),
		cross = req(config:FindFirstChild("SecuredCard")).Cross,
		gui = gui,
		big = big,
		back = back,
		message = message,
		banner = banner,
		bannerMessage = bannerMessage,
	}
end

local function push(w, itemId, who)
	w.api.PushBig("<b>x</b>", "On another server", "", "x", itemId, who, "Thing", 10, 0)
end
local function color(w)
	return hex(w.back.ImageColor3)
end
local function beating()
	local n = 0
	for _ in beats do
		n += 1
	end
	return n
end

local dev = MODE ~= "prod"
local on = MODE ~= "coupe"
-- L-1042 (9) (Clément 24/12) : nom et objet en capitales, au DEV (TopBannerOrder) ; la PROD garde la casse d'avant.
local dev = MODE == "on"

-- Le texte du serveur dont le client part.
local w = world(dev)
check("Config/SecuredCard : le serveur écrit « {player} got {a} »", w.cross.BigMessage == "{player} got {a}", w.cross.BigMessage)

for _, r in RARITIES do
	w = world(dev)
	push(w, "It" .. r[1], "Bob got a")
	check(r[1] .. " : la carte est montrée", w.big.Visible == true and w.gui.Enabled == true)
	check(r[1] .. " : texte", w.message.Text == (if dev then "BOB GOT" elseif on then "Bob GOT" else "Bob got a"), w.message.Text)
	check(r[1] .. " : fond", color(w) == (if on then r[2] else GOLD), color(w))
	advance(20)
	check(r[1] .. " : fond rendu après l'annonce", color(w) == GOLD, color(w))
	check(r[1] .. " : carte refermée", w.big.Visible == false and w.gui.Enabled == false)
end

w = world(dev)
push(w, "ItEpic", "Ana got an")
check("article « an » retiré aussi", w.message.Text == (if dev then "ANA GOT" elseif on then "Ana GOT" else "Ana got an"), w.message.Text)
advance(20)

w = world(dev)
push(w, "ItEpic", "got a fan got a")
check("nom qui contient « got a » : gardé entier", w.message.Text == (if dev then "GOT A FAN GOT" elseif on then "got a fan GOT" else "got a fan got a"), w.message.Text)
advance(20)

w = world(dev)
push(w, "ItEpic", "Bob found a")
check("autre forme de message : telle quelle", w.message.Text == (if dev then "BOB FOUND A" else "Bob found a"), w.message.Text)
advance(20)

-- Sans rareté connue (objet inconnu, ou rareté inconnue) : le doré reste.
for _, id in { "ItMissing", "ItOdd" } do
	w = world(dev)
	push(w, id, "Bob got a")
	check(id .. " : doré de l'écran", color(w) == GOLD and w.big.Visible == true, color(w))
	advance(20)
	check(id .. " : doré après", color(w) == GOLD, color(w))
end

-- Secret : l'arc-en-ciel défile (RainbowPeriod = 2 s pour 5 couleurs, soit une toutes les 0,4 s), puis s'arrête.
w = world(dev)
push(w, "ItSecret", "Bob got a")
check("Secret : première couleur", color(w) == (if on then "#FF3B3B" else GOLD), color(w))
advance(0.4)
check("Secret : 0,4 s plus tard", color(w) == (if on then "#FFC21A" else GOLD), color(w))
advance(0.4)
check("Secret : 0,8 s plus tard", color(w) == (if on then "#3BE15A" else GOLD), color(w))
check("Secret : une seule connexion", beating() == (if on then 1 else 0), beating())
advance(20)
check("Secret : fond rendu", color(w) == GOLD, color(w))
check("Secret : connexion coupée", beating() == 0, beating())

-- Deux annonces à la suite : chacune sa couleur, et le doré à la fin.
w = world(dev)
push(w, "ItRare", "Bob got a")
push(w, "ItMissing", "Cid got a")
for _ = 1, 200 do
	if w.message.Text == (if dev then "CID GOT" elseif on then "Cid GOT" else "Cid got a") then
		break
	end
	advance(0.1)
end
check("à la suite : la 2e, sans rareté, repart du doré", color(w) == GOLD, color(w))
advance(20)

-- Les autres annonces (bandeau) ne changent pas.
w = world(dev)
w.api.Push("Bob got a box", "", "", "Bob got a box")
check("bandeau : texte inchangé", w.bannerMessage.Text == "Bob got a box", w.bannerMessage.Text)
check("bandeau : carte et fond intouchés", w.big.Visible == false and color(w) == GOLD)
advance(20)

-- Ancienne carte (sans RarityBack) : comme avant.
w = world(dev, true)
push(w, "ItEpic", "Bob got a")
check("ancienne carte : montrée", w.big.Visible == true)
check("ancienne carte : texte d'avant", w.message.Text == "Bob got a", w.message.Text)
advance(20)
check("ancienne carte : refermée, bandeau rendu", w.big.Visible == false and w.banner.Visible == true)

print(`banc grandeannonce {MODE} : {checks} vérification(s), {fails} échec(s)`)

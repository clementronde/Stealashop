-- sonsevents2512, partie « écrans » (collé après monde.luau et ecran.luau d'eventtop-banc, complétés par run.sh) : vrais EventTopController,
-- StartSound, EventPillsController, EventThemeController, MomentSounds, MarkerSounds. Attentes en littéraux.
-- VARIANTE : pose (sons posés), absent (aucun son posé), coupe (sons posés, Features.MomentSounds coupé).
local EVENTS = { "Event_Start", "Event_CloverStart", "Event_MoneyStart", "Event_Storm", "Event_DiscoEnd", "Volcano_Rumble" }
local FEATURES, VIEW, ANNOUNCE = "shared/Config/Features.luau", "client/Controllers/EventTop/View.luau", "client/Controllers/EventTop/Announce.luau"
if VARIANTE == "coupe" then
	local n
	SOURCES[FEATURES], n = string.gsub(SOURCES[FEATURES], "(\n%s+MomentSoundsD?e?v? = )true,", "%1false,")
	assert(n == 2, "interrupteur introuvable")
end
local viewSource, announceSource = SOURCES[VIEW], SOURCES[ANNOUNCE]

-- mode : "haut" (UI_EventTop), "v4" (son écran neuf, annonce de façade), "ruban" (EventTop coupé, comme en PROD)
local function monde(mode, opts)
	opts = opts or {}
	SOURCES[VIEW], SOURCES[ANNOUNCE] = viewSource, announceSource
	if mode == "v4" then
		SOURCES[VIEW] = string.gsub(viewSource, "\nreturn View%s*$", "\nView.IsV4 = function() return true end\nView.Missing = function() return nil end\nreturn View\n")
		SOURCES[ANNOUNCE] = "return { Play = function(_, _, _, plan) task.wait(6) plan.Leaves() plan.Landed() end }"
	end
	SONS = {}
	local before = opts.start
	local W = newWorld({
		w = 1920, h = 1080, off = mode == "ruban",
		start = function(W)
			local assets = Instance.new("Folder")
			assets.Name = "Assets"
			local fx, sounds = Instance.new("Folder"), Instance.new("Folder")
			fx.Name, sounds.Name = "FX", "Sounds"
			for _, id in { "Cloverfall", "MoneyRain", "SpeedStorm", "Disco", "MeteorShower" } do
				local m = Instance.new("Model")
				m.Name, m.Parent = "FX_Event_" .. id, fx
				m:SetAttribute("FadeTime", 2)
			end
			if VARIANTE ~= "absent" then
				for _, name in EVENTS do
					if opts.without == nil or not table.find(opts.without, name) then
						local s = Instance.new("Sound")
						s.Name, s.Parent = name, sounds
					end
				end
			end
			fx.Parent, sounds.Parent = assets, assets
			assets.Parent = W.rs
			W.themes = W.require(W.controllers.EventThemeController)
			if before then before(W) end
			W.themes.Start()
		end,
	})
	return W
end
local function entendu() -- « nom×fois », dans l'ordre alphabétique
	local count, names = {}, {}
	for _, s in SONS do
		if count[s.name] == nil then table.insert(names, s.name) end
		count[s.name] = (count[s.name] or 0) + 1
	end
	table.sort(names)
	for i, name in names do names[i] = `{name}×{count[name]}` end
	return table.concat(names, " ")
end
local function attendu(label, want)
	same(label, entendu(), if VARIANTE == "pose" then want else "")
end
local function scenario(name, fn)
	local ok, err = pcall(fn)
	check(`{name} : jusqu'au bout`, ok, err)
end

for _, mode in { "haut", "v4", "ruban" } do
	scenario(mode, function()
		local W = monde(mode)
		W.live("SaleNight", 300)
		advance(12)
		attendu(`{mode} : un événement commence, un son`, "Event_Start×1")
		if VARIANTE == "pose" then
			same(`{mode} : pour ce joueur seul`, SONS[1].parent, "SoundService")
		end
		W.live("SaleNight", 600)
		advance(12)
		attendu(`{mode} : prolongé pendant qu'il tourne, pas un de plus`, "Event_Start×1")
		W.live(nil)
		advance(3)
		W.live("SaleNight", 300)
		advance(12)
		attendu(`{mode} : arrêté puis relancé, un autre`, "Event_Start×2")

		W = monde(mode)
		W.live("HillKing", 180)
		advance(12)
		attendu(`{mode} : Roi de la colline`, "Event_Start×1")

		W = monde(mode, { start = function(X) X.live("SaleNight", 300) end })
		advance(15)
		attendu(`{mode} : déjà en cours à l'arrivée, rien`, "")

		W = monde(mode)
		W.theme("Disco", 60) -- deux boosts, deux rubans l'un après l'autre
		advance(30)
		attendu(`{mode} : DISCO, un seul son pour ses deux boosts`, "Event_Start×1")
		W.theme(nil)
		advance(1)
		attendu(`{mode} : DISCO finie`, "Event_DiscoEnd×1 Event_Start×1")

		W = monde(mode)
		W.theme("Cloverfall", 60)
		advance(20)
		attendu(`{mode} : CLOVERFALL, son propre son l'emporte`, "Event_CloverStart×1")
		W.live("SaleNight", 300)
		advance(20)
		attendu(`{mode} : un autre événement par-dessus a le sien`, "Event_CloverStart×1 Event_Start×1")

		W = monde(mode, { without = { "Event_CloverStart" } })
		W.theme("Cloverfall", 60)
		advance(20)
		attendu(`{mode} : CLOVERFALL sans son propre son, le son commun`, "Event_Start×1")

		W = monde(mode)
		W.boost("Cash", 2, 60)
		advance(15)
		attendu(`{mode} : Cash ×2, l'argent tombe`, "Event_MoneyStart×1")
		W = monde(mode)
		W.boost("Speed", 2, 60)
		advance(15)
		attendu(`{mode} : Speed ×2, l'orage`, "Event_Storm×1")

		W = monde(mode, { start = function(X) X.theme("Cloverfall", 60) end })
		advance(15)
		attendu(`{mode} : CLOVERFALL déjà là à l'arrivée, rien`, "")
		W = monde(mode, { start = function(X) X.theme("Disco", 60) end })
		advance(15)
		attendu(`{mode} : DISCO déjà là, rien au début`, "")
		W.theme(nil)
		advance(1)
		attendu(`{mode} : DISCO déjà là, sa fin s'entend`, "Event_DiscoEnd×1")
	end)
end

scenario("vol", function()
	local W = monde("haut")
	W.me:SetAttribute("Carrying", "x")
	W.live("SaleNight", 300)
	advance(12)
	attendu("pendant un vol : ni annonce, ni son", "")
end)
scenario("coupé net", function()
	local W = monde("ruban")
	W.theme("Cloverfall", 60)
	advance(2)
	local first = SONS[1]
	if VARIANTE == "pose" then
		check("la pluie a commencé", first ~= nil and first.name == "Event_CloverStart" and first.sound.Parent ~= nil)
	end
	W.theme(nil)
	W.boost("Luck", nil)
	advance(1)
	check("événement arrêté : le son de sa pluie s'arrête avec lui", first == nil or first.sound.Parent == nil)
end)
print(`PARTIE {select(1, compte())} {select(2, compte())}`)

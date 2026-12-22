--!nocheck
-- Open Now prix synchronisé : scénarios (voir run.sh). SOURCES est posé par run.sh.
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
-- Faux Color3 (Rarities) : valeurs factices.
Color3 = setmetatable({}, { __index = function() return function() return {} end end })
local DEV_GAME = 10774974820 -- GameId du jeu DEV (ProductIds.IsDev)
-- Faux arbre script/require sur les sources de shared ; `edit(path, src)` retouche une source avant chargement.
local function world(gameId, edit)
	local fakeGame = { GameId = gameId, PlaceId = 0, PrivateServerOwnerId = 0 }
	function fakeGame:GetService(_name)
		return setmetatable({}, { __index = function() return function() return false end end })
	end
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
	local cache = {}
	local function req(n)
		local path = n.__path
		if cache[path] ~= nil then return cache[path] end
		local src = assert(SOURCES[path .. ".luau"], "source absente : " .. path)
		if edit then src = edit(path, src) end
		local fn = assert(loadstring(src, "=" .. path))
		local env = setmetatable({ script = n, game = fakeGame }, { __index = getfenv(0) })
		env.require = req
		setfenv(fn, env)
		cache[path] = fn()
		return cache[path]
	end
	return req(node("shared").Config.Monetization), req(node("shared").Config.Features)
end
local function features(subs)
	return function(path, src)
		if path == "shared/Config/Features" then
			for _, p in subs do
				local out, n = string.gsub(src, p[1], p[2])
				assert(n == 1, p[1] .. " introuvable")
				src = out
			end
		end
		return src
	end
end
local ROBUX_ON = {}
local M_DEV, F_DEV = world(DEV_GAME, features({ { "\tDevPublishedPurchases = false,", "\tDevPublishedPurchases = true," } })) -- achats ouverts dans ce faux DEV

-- Attendu indépendant (Config/Monetization, paliers en vente : 19 R$ jusqu'à 60 s, 39 R$ au-delà, rien à 10 s ou moins),
-- écrit ici en dur, sans OpenNowTier ni LockedSkipTier.
local function expectedPrice(remaining)
	if remaining <= 10 then return nil end
	if remaining <= 60 then return 19 end
	if remaining <= 180 then return 39 end
	if remaining <= 480 then return 59 end -- Cantin 21/12 : paliers 3 et 4 de nouveau vendus
	return 99
end
local function priceOf(tier) return if tier then tier.Price else nil end

-- Mondes : DEV (achats ouverts), allumé ; coupé (les deux interrupteurs à false) ; mutant (SyncMargin = 0, sur une copie).
local OPEN = { "\tDevPublishedPurchases = false,", "\tDevPublishedPurchases = true," }
local M_ON = world(DEV_GAME, features({ OPEN }))
local M_OFF = world(DEV_GAME, features({ OPEN, { "\tOpenNowPriceSync = true,", "\tOpenNowPriceSync = false," }, { "\tOpenNowPriceSyncDev = true,", "\tOpenNowPriceSyncDev = false," } }))
local function mutant(path, src)
	src = features({ OPEN })(path, src)
	if path == "shared/Config/Monetization" then
		local out, n = string.gsub(src, "SyncMargin = 1,", "SyncMargin = 0,")
		assert(n == 1, "SyncMargin introuvable")
		src = out
	end
	return src
end
local M_MUT = world(DEV_GAME, mutant)
local M_PRODW = world(0, features({}))

local featSrc = SOURCES["shared/Config/Features.luau"]
check(featSrc:find("\tOpenNowPriceSync = true,", 1, true) ~= nil and featSrc:find("\tOpenNowPriceSyncDev = true,", 1, true) ~= nil, "Features : OpenNowPriceSync et OpenNowPriceSyncDev = true")
check(type(M_ON.LockedSkipTierOffered) == "function", "Monetization.LockedSkipTierOffered existe")
check(M_ON.OpenNowPriceSyncOn() == true and M_OFF.OpenNowPriceSyncOn() == false, "interrupteur lu : allumé / coupé")

-- Scénario : objet posé à t0 = 1000 (heure serveur), antivol `delay` × facteur FastOpen ; UnlockAt unique, lu par le client
-- (attribut du modèle) et par le serveur (profil). Client : heure serveur estimée en avance de `skew` s, étiquette
-- rafraîchie toutes les 0,1 s (FLOOR_TICK) ; E arrive au serveur `lat` s plus tard. Retour : (prix affiché, prix ouvert).
local function scenario(M, unlockAt, tTrue, skew, lat)
	local shownRemaining = unlockAt - (math.floor((tTrue + skew) * 10) / 10) -- dernier rafraîchissement de l'étiquette
	local shown = M.LockedSkipTier(shownRemaining)
	local serverRemaining = unlockAt - (tTrue + lat)
	local offer = if M.LockedSkipTierOffered then M.LockedSkipTierOffered(serverRemaining) else M.LockedSkipTier(serverRemaining)
	return priceOf(shown), priceOf(offer)
end

local SKEWS = { 0, 0.05, 0.3, 0.8 }
local LATS = { 0, 0.05, 0.2 }
local function sweep(M)
	local worse, same, total, cheaper = 0, 0, 0, 0
	for _, delay in { 90, 180, 240 } do
		for _, factor in { 1, 0.5 } do -- avec et sans FastOpen (ancien Quick Lock : antivol ×0,5)
			local unlockAt = 1000 + delay * factor
			for _, target in { 60, 180 } do
				for step = -30, 30 do -- de 3 s avant à 3 s après le passage du palier
					local tTrue = unlockAt - target + step / 10
					if tTrue >= 1000 then
						for _, skew in SKEWS do
							for _, lat in LATS do
								local shown, opened = scenario(M, unlockAt, tTrue, skew, lat)
								total += 1
								if shown and opened and opened > shown then worse += 1
								elseif shown == opened then same += 1
								elseif shown and opened and opened < shown then cheaper += 1 end
							end
						end
					end
				end
			end
		end
	end
	return worse, same, total, cheaper
end

local w, s, t, c = sweep(M_ON)
check(t > 1000, `balayage : {t} cas (autour de 60 s et 180 s, avec et sans FastOpen)`)
check(w == 0, `allumé : jamais une fenêtre plus chère que l'étiquette ({w} cas sur {t})`)
print(`  allumé : {s} égaux, {c} moins chers que l'étiquette (fenêtre d'1 s après le passage), {w} plus chers`)

-- Sans décalage d'horloge ni latence, et hors de la marge d'1 s qui suit un passage : palier affiché = palier ouvert
-- = attendu indépendant, pour chaque dixième de seconde de 11 s à 200 s, avec et sans FastOpen.
local exact, bad = 0, 0
for _, factor in { 1, 0.5 } do
	local unlockAt = 1000 + 400 * factor
	for r10 = 110, 2000 do
		local r = r10 / 10
		local nearSwitch = (r > 60 and r <= 61) or (r > 180 and r <= 181) or (r > 10 and r <= 11)
		if not nearSwitch then
			local shown, opened = scenario(M_ON, unlockAt, unlockAt - r, 0, 0)
			exact += 1
			if shown ~= opened or shown ~= expectedPrice(r) then
				bad += 1
				if bad <= 3 then print(`  écart à {r} s : affiché {shown}, ouvert {opened}, attendu {expectedPrice(r)}`) end
			end
		end
	end
end
check(exact > 3000 and bad == 0, `affiché = ouvert = attendu hors marge ({exact} cas, {bad} écarts)`)
-- Dans la marge (60 s < r ≤ 61 s) : le palier ouvert est le moins cher (19), jamais 39 ; l'étiquette (39) passe à 19 à 60 s.
-- Cantin 21/12 : aucun antivol ne dépasse ce que retire le dernier palier (sinon 99 R$ payés sans déverrouiller).
check(priceOf(M_ON.LockedSkipTierOffered(60.5)) == 19 and priceOf(M_ON.LockedSkipTierOffered(61.5)) == 39, "marge : 60,5 s → 19 R$, 61,5 s → 39 R$")
-- Sous le minimum : rien de proposé, ni affiché ni ouvert (la marge ne fait pas tomber sous MinRemaining une offre existante).
for _, e in { { 181.5, 59 }, { 480, 59 }, { 481.5, 99 }, { 960, 99 }, { 1440, 99 } } do -- Légendaire, Mythique, Secret, Divin
	local tier = M_ON.LockedSkipTierOffered(e[1])
	check(priceOf(tier) == e[2] and tier.Skip >= e[1], `antivol long : {e[1]} s → {e[2]} R$, et tout est déverrouillé (retire {tier and tier.Skip} s)`)
end
check(M_ON.LockedSkipTierOffered(10) == nil and priceOf(M_ON.LockedSkipTierOffered(10.5)) == 19, "minimum : 10 s rien, 10,5 s → 19 R$")

-- Coupé = comme avant : LockedSkipTierOffered = LockedSkipTier partout.
local diff = 0
for r10 = 0, 2500 do
	local r = r10 / 10
	if M_OFF.LockedSkipTierOffered(r) ~= M_OFF.LockedSkipTier(r) then diff += 1 end
end
check(diff == 0, "coupé : palier ouvert = LockedSkipTier, comme avant")
local wo = sweep(M_OFF)
check(wo > 0, `coupé : le défaut d'avant se reproduit (fenêtre plus chère que l'étiquette dans {wo} cas)`)

-- Mutant (SyncMargin = 0, copie chargée à part) : le banc le voit rouge.
local wm = sweep(M_MUT)
check(wm > 0, `mutant SyncMargin = 0 : détecté ({wm} cas plus chers)`)

-- PROD (GameId 0) : la règle s'applique aussi (interrupteur PROD allumé).
check(M_PRODW.OpenNowPriceSyncOn() == true, "PROD : OpenNowPriceSync allumé")

-- Étiquette mise à jour quand le palier change : rafraîchissement toutes les 0,1 s (Apply du vrai module), de 62 s à 58 s.
local modSrc = SOURCES["client/Controllers/Unbox/OpenNowPrice.luau"]
local OP = loadstring(modSrc, "=OpenNowPrice")()
local label = { Text = "\u{23E3} 19", Visible = true } -- texte posé par Clément
local seen = {}
for r10 = 620, 580, -1 do
	local tier = M_ON.LockedSkipTier(r10 / 10)
	OP.Apply(label, tier ~= nil, tier)
	if seen[#seen] ~= label.Text then table.insert(seen, label.Text) end
	if r10 / 10 > 60 and label.Text ~= "\u{23E3} 39" then check(false, `étiquette à {r10 / 10} s : {label.Text}`) end
	if r10 / 10 <= 60 and label.Text ~= "\u{23E3} 19" then check(false, `étiquette à {r10 / 10} s : {label.Text}`) end
end
check(#seen == 2 and seen[1] == "\u{23E3} 39" and seen[2] == "\u{23E3} 19", "étiquette : ⏣ 39 puis ⏣ 19 au passage de 60 s")

-- Branchement (lu en source).
local unbox = SOURCES["client/Controllers/UnboxController.luau"]
check(unbox:find('"OpenNowPriceSync"', 1, true) ~= nil, "UnboxController : lit OpenNowPriceSync")
check(unbox:find("elseif OpenNowPrice and view.openNowPrice and openNowPriceSyncOn() then\n\t\t-- Cantin 18/12 : sans palier calculé, jamais le prix posé par Clément (il ne serait pas celui de la fenêtre).\n\t\tOpenNowPrice.Apply(view.openNowPrice, false, nil)", 1, true) ~= nil, "UnboxController : étiquette sans palier calculé cachée")
check(unbox:find("if OpenNowPrice and openNowPriceSyncOn() then\n\t\tOpenNowPrice.Apply(floorLabel(gui, OPEN_NOW_PRICE), false, nil)", 1, true) ~= nil, "UnboxController : objet porté, prix caché")
check(unbox:find("RunService.Heartbeat:Connect(stepFloorViews)", 1, true) ~= nil and unbox:find("local FLOOR_TICK = 0.1", 1, true) ~= nil, "UnboxController : étiquette rafraîchie toutes les 0,1 s")
local mon = SOURCES["server/Services/MonetizationService.luau"]
local offerFn = string.match(mon, "local function offerLockedSkip%(.-\nend\n")
check(offerFn ~= nil and offerFn:find("Monetization.LockedSkipTierOffered(remaining, player)", 1, true) ~= nil and offerFn:find("Monetization.LockedSkipTier(remaining", 1, true) == nil, "MonetizationService.offerLockedSkip : palier de LockedSkipTierOffered")
-- Aucun prix ni palier changé.
local monCfg = SOURCES["shared/Config/Monetization.luau"]
check(monCfg:find("{ Id = 3735789930, Price = 19, Skip = 60 }", 1, true) ~= nil and monCfg:find("{ Id = 3735790062, Price = 39, Skip = 180 }", 1, true) ~= nil, "paliers et prix inchangés")

print(`banc opennowsync : {checks} vérification(s), {fails} échec(s)`)

-- Banc l797 (12/12, L-797 : boosts d'un admin pour un joueur ciblé ; Features.AdminTargetBoosts / …Dev). SOURCES et VERBOSE
-- posés par run.sh. Vrais Config/AdminTarget, Config/AdminAbuse, Config/Titles, DeepFreeze, AdminTargetService et
-- PlayerTitleService ; faux Roblox minimal, faux WindowService, StoreHeistService, PlotService, ToolService, DataService, Net.
-- Les attendus sont écrits en dur.
local checks, fails = 0, 0
local function check(label, cond, detail)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	end
end

local Node = {}
Node.__index = function(t, k)
	local m = rawget(Node, k)
	if m ~= nil then
		return m
	end
	local kids = rawget(t, "kids")
	if kids then
		for _, c in kids do
			if c.Name == k then
				return c
			end
		end
	end
	return nil
end
local function node(class, name, parent)
	local n = setmetatable({ ClassName = class, Name = name, Parent = parent, kids = {}, attrs = {} }, Node)
	if parent then
		table.insert(parent.kids, n)
	end
	return n
end
function Node:FindFirstChild(name)
	for _, k in self.kids do
		if k.Name == name then
			return k
		end
	end
	return nil
end
function Node:GetAttribute(a)
	return self.attrs[a]
end
function Node:SetAttribute(a, v)
	self.attrs[a] = v
end
local function signal()
	local s = { fns = {} }
	function s:Connect(fn)
		table.insert(self.fns, fn)
		return { Disconnect = function() end }
	end
	function s:Fire(...)
		for _, fn in self.fns do
			fn(...)
		end
	end
	return s
end

local CLOCK = { t = 5000 }
local IRONIX, STRANGER = 296770611, 4242

local function newWorld(opts)
	opts = opts or {}
	local world = { logs = {}, notifies = {}, gates = {} }
	local Workspace = node("Workspace", "Workspace")
	function Workspace:GetServerTimeNow()
		return CLOCK.t
	end
	local Players = node("Players", "Players")
	Players.PlayerRemoving = signal()
	Players.PlayerAdded = signal()
	function Players:GetPlayers()
		local list = {}
		for _, k in self.kids do
			table.insert(list, k)
		end
		return list
	end
	local RS = node("Folder", "ReplicatedStorage")
	local SharedF = node("Folder", "Shared", RS)
	local ConfigF = node("Folder", "Config", SharedF)
	for _, n in { "Admin", "AdminAbuse", "AdminTarget", "Features", "DeepFreeze", "ProductIds", "SkillTree", "Titles" } do
		node("ModuleScript", n, ConfigF)
	end
	local NetF = node("Folder", "Net", SharedF)
	node("ModuleScript", "Net", NetF)
	node("ModuleScript", "LiveFeatures", SharedF)
	local ServicesF = node("Folder", "Services")
	for _, n in { "AdminTargetService", "StoreHeistService", "WindowService", "PlotService", "ToolService", "PlayerTitleService", "DataService" } do
		node("ModuleScript", n, ServicesF)
	end
	world.features = { AdminTargetBoosts = opts.prod == true, AdminTargetBoostsDev = opts.dev ~= false }
	world.lockOn = opts.lockOn == true
	world.plots = {}
	world.data = {}
	world.heist = {}
	world.window = {
		AddHitGate = function(gate)
			table.insert(world.gates, gate)
		end,
		GetHitDamageMultiplier = function(_player)
			return 1.5 -- potion de force (accroche d'avant, gardée)
		end,
	}
	local fakes = {
		Admin = { UserIds = { IRONIX }, StudioEveryone = true, GroupId = 0 },
		Features = world.features,
		ProductIds = { IsDev = true },
		SkillTree = { Lock = { UntilAttribute = "LockedUntil" }, LockOn = function()
			return world.lockOn
		end },
		Net = { Server = {
			Notify = { Fire = function(_, player, message, kind)
				table.insert(world.notifies, { player = player, message = message, kind = kind })
			end },
			EquipTitle = signal(),
		} },
		LiveFeatures = { On = function(name)
			return name == "PlayerTitles"
		end },
		StoreHeistService = world.heist,
		WindowService = world.window,
		PlotService = { GetPlot = function(player)
			return world.plots[player]
		end },
		ToolService = { GetHitDamage = function(_player)
			return 10
		end },
		DataService = {
			Get = function(player)
				return world.data[player]
			end,
			OnProfileLoaded = function() end,
		},
	}
	local services = {
		Workspace = Workspace,
		Players = Players,
		ReplicatedStorage = RS,
		RunService = { IsStudio = function()
			return opts.studio == true
		end },
	}
	local game = { CreatorType = "User", CreatorId = 1 }
	function game:GetService(n)
		local s = services[n]
		if s == nil then
			error("service inconnu " .. tostring(n))
		end
		return s
	end
	local PATHS = {
		AdminTarget = "src/shared/Config/AdminTarget.luau",
		AdminAbuse = "src/shared/Config/AdminAbuse.luau",
		Titles = "src/shared/Config/Titles.luau",
		DeepFreeze = "src/shared/Config/DeepFreeze.luau",
		AdminTargetService = "src/server/Services/AdminTargetService.luau",
		PlayerTitleService = "src/server/Services/PlayerTitleService.luau",
	}
	local cache = {}
	local function req(m)
		if cache[m] ~= nil then
			return cache[m]
		end
		local value
		if fakes[m.Name] ~= nil then
			value = fakes[m.Name]
		elseif PATHS[m.Name] then
			local env = setmetatable({
				game = game,
				script = m,
				Enum = { CreatorType = { Group = "Group" } },
				require = req,
				print = function(...)
					table.insert(world.logs, table.concat({ ... }, " "))
					if VERBOSE then
						print("  | " .. table.concat({ ... }, " "))
					end
				end,
				warn = function(...)
					table.insert(world.logs, "warn " .. tostring((...)))
				end,
			}, { __index = _G })
			local fn = assert(loadstring(assert(SOURCES[PATHS[m.Name]], PATHS[m.Name]), "=" .. m.Name))
			setfenv(fn, env)
			value = fn()
		else
			error("module inconnu " .. tostring(m.Name))
		end
		cache[m] = value
		return value
	end
	world.Workspace, world.Players = Workspace, Players
	world.cfg = req(ConfigF.AdminTarget)
	world.service = req(ServicesF.AdminTargetService)
	world.titles = req(ServicesF.PlayerTitleService)
	world.titles.Init()
	world.service.Init()
	function world.player(userId, name)
		local p = node("Player", name, Players)
		p.UserId = userId
		world.data[p] = { Title = "" }
		return p
	end
	function world.plot(player, name)
		local plot = node("Model", name)
		plot.Parent = Workspace
		world.plots[player] = plot
		return plot
	end
	-- Coup de `player` sur la cible `kind` (`model`) : passe par les points d'accroche ; renvoie (laissé passer, multiplicateur).
	function world.hit(player, kind, model)
		for _, gate in world.gates do
			if gate(player, "W", kind, model) == false then
				return false, nil
			end
		end
		return true, world.window.GetHitDamageMultiplier(player)
	end
	return world
end

------------------------------------------------------------------------------
-- 1. Interrupteur coupé : comme avant
------------------------------------------------------------------------------
do
	local w = newWorld({ prod = false, dev = false })
	local admin, target = w.player(IRONIX, "IRONIX01"), w.player(77, "Bob")
	local ok, msg = w.service.Command(admin, "MegaLuck", target, 1000, nil)
	check("O1 coupé : MegaLuck refusé (Off)", ok == false and msg == w.cfg.Messages.Off, msg)
	check("O2 coupé : aucun méga tirage pris", w.service.TakeLuck(target) == 1 and target:GetAttribute("AdminMegaLuck") == nil)
	check("O3 coupé : accroche de StoreHeistService posée, sans effet", w.heist.AdminLuckBoost ~= nil and w.heist.AdminLuckBoost(target) == 1)
	local plot = w.plot(target, "Plot_1")
	local store = node("Model", "STORE_Z1")
	node("Part", "Window", store):SetAttribute("MaxHP", 4000)
	local passed, mult = w.hit(admin, "NPC", store)
	check("O4 coupé : coup sur vitrine PNJ, multiplicateur d'avant (1,5)", passed and mult == 1.5, mult)
	passed = w.hit(admin, "Plot", plot)
	check("O5 coupé : coup sur porte laissé passer", passed == true)
	w.service.Step()
	check("O6 coupé : aucun attribut AdminTargetOn", admin:GetAttribute("AdminTargetOn") == nil)
end

------------------------------------------------------------------------------
-- 2. Allumé (DEV) : méga tirage
------------------------------------------------------------------------------
local W = newWorld({ prod = false, dev = true })
local admin, bob, eve = W.player(IRONIX, "IRONIX01"), W.player(77, "Bob"), W.player(88, "Eve")
W.service.Step()
check("A1 admin de la liste : AdminTargetOn = true", admin:GetAttribute("AdminTargetOn") == true)
check("A2 joueur ordinaire : pas d'AdminTargetOn", bob:GetAttribute("AdminTargetOn") == nil)
do
	local ok, msg = W.service.Command(bob, "MegaLuck", eve, 10, nil)
	check("A3 pas admin de la liste (hors Studio) : refusé", ok == false and msg == W.cfg.Messages.NotListed, msg)
	for _, bad in { 1, 0.5, 1000.01, 5000 } do
		ok = W.service.Command(admin, "MegaLuck", bob, bad, nil)
		check("L1 facteur hors bornes refusé : " .. bad, ok == false)
	end
	ok = W.service.Command(admin, "MegaLuck", bob, nil, nil)
	check("L2 facteur absent refusé", ok == false)
	ok, msg = W.service.Command(admin, "MegaLuck", bob, 250, nil)
	check("L3 ×250 accepté", ok == true and string.find(msg, "×250", 1, true) ~= nil and string.find(msg, "Bob", 1, true) ~= nil, msg)
	ok = W.service.Command(admin, "MegaLuck", bob, 1000, nil)
	check("L4 ×1000 (borne haute) remplace ×250", ok == true and bob:GetAttribute("AdminMegaLuck") == 1000)
	check("L5 autre joueur sans méga tirage", W.heist.AdminLuckBoost(eve) == 1)
	check("L6 prochaine ouverture : ×1000", W.heist.AdminLuckBoost(bob) == 1000)
	check("L7 une seule fois : la suivante ×1, attribut retiré", W.heist.AdminLuckBoost(bob) == 1 and bob:GetAttribute("AdminMegaLuck") == nil)
	W.service.Command(admin, "MegaLuck", bob, 50, nil)
	ok = W.service.Command(admin, "MegaLuck", bob, nil, "Clear")
	check("L8 Clear retire le méga tirage", ok == true and W.service.TakeLuck(bob) == 1 and bob:GetAttribute("AdminMegaLuck") == nil)
end

------------------------------------------------------------------------------
-- 3. Méga lock
------------------------------------------------------------------------------
do
	local plotBob = W.plot(bob, "Plot_1")
	local plotEve = W.plot(eve, "Plot_2")
	local ok = W.service.Command(admin, "MegaLock", bob, nil, "5s")
	check("K1 5 s refusé (moins de 10 s)", ok == false)
	ok = W.service.Command(admin, "MegaLock", bob, nil, "25h")
	check("K2 25 h refusé (plus de 24 h)", ok == false)
	ok = W.service.Command(admin, "MegaLock", bob, nil, "abc")
	check("K3 durée illisible refusée", ok == false)
	ok = W.service.Command(admin, "MegaLock", bob, nil, nil)
	check("K4 vide : 600 s par défaut", ok == true and plotBob:GetAttribute("LockedUntil") == CLOCK.t + 600 and bob:GetAttribute("AdminMegaLockEndsAt") == CLOCK.t + 600)
	ok = W.service.Command(admin, "MegaLock", bob, nil, "2h")
	check("K5 2h : 7200 s, LockedUntil de la parcelle", ok == true and plotBob:GetAttribute("LockedUntil") == CLOCK.t + 7200)
	local passed = W.hit(eve, "Plot", plotBob)
	check("K6 porte de Bob frappée par Eve : refusé", passed == false)
	check("K7 verrou du jeu éteint : Eve prévenue (Alert)", #W.notifies == 1 and W.notifies[1].player == eve and W.notifies[1].kind == "Alert")
	passed = W.hit(eve, "Plot", plotBob)
	check("K8 au plus un message toutes les 2 s", passed == false and #W.notifies == 1)
	passed = W.hit(bob, "Plot", plotEve)
	check("K9 autre boutique : laissé passer", passed == true)
	-- Le verrou normal de Bob finit et efface LockedUntil : remis au tour suivant.
	plotBob:SetAttribute("LockedUntil", nil)
	W.service.Step()
	check("K10 LockedUntil effacé en route : remis", plotBob:GetAttribute("LockedUntil") == CLOCK.t + 7200)
	CLOCK.t += 7201
	W.service.Step()
	check("K11 fin à l'heure : LockedUntil et attribut retirés", plotBob:GetAttribute("LockedUntil") == nil and bob:GetAttribute("AdminMegaLockEndsAt") == nil)
	passed = W.hit(eve, "Plot", plotBob)
	check("K12 après la fin : laissé passer", passed == true)
	W.lockOn = true
	W.service.Command(admin, "MegaLock", bob, nil, "1h")
	local before = #W.notifies
	passed = W.hit(eve, "Plot", plotBob)
	check("K13 verrou du jeu allumé : refusé, sans 2e message (le sien suffit)", passed == false and #W.notifies == before)
	W.lockOn = false
	ok = W.service.Command(admin, "MegaLock", bob, nil, "Clear")
	check("K14 Clear : verrou retiré", ok == true and plotBob:GetAttribute("LockedUntil") == nil and W.hit(eve, "Plot", plotBob) == true)
	ok = W.service.Command(admin, "MegaLock", admin, nil, "10")
	check("K15 sans boutique : refusé", ok == false)
end

------------------------------------------------------------------------------
-- 4. Méga force
------------------------------------------------------------------------------
do
	local store = node("Model", "STORE_Z3")
	node("Part", "Window", store):SetAttribute("MaxHP", 4000)
	local passed, mult = W.hit(bob, "NPC", store)
	check("F1 sans méga force : multiplicateur d'avant (1,5)", passed and mult == 1.5, mult)
	local ok = W.service.Command(admin, "MegaForce", bob, nil, nil)
	check("F2 vide : 5 min par défaut", ok == true and bob:GetAttribute("AdminMegaForceEndsAt") == CLOCK.t + 300)
	passed, mult = W.hit(bob, "NPC", store)
	check("F3 vitrine PNJ : dégâts 10 × N ≥ 4000 (cassée d'un coup)", passed and mult ~= nil and 10 * mult >= 4000 and 10 * mult <= 4100, mult)
	passed, mult = W.hit(bob, "Event", store)
	check("F4 camion (Event) : multiplicateur d'avant", passed and mult == 1.5, mult)
	passed, mult = W.hit(eve, "NPC", store)
	check("F5 autre joueur : multiplicateur d'avant", passed and mult == 1.5, mult)
	local small = node("Model", "STORE_Z1")
	node("Part", "Window", small):SetAttribute("MaxHP", 5)
	passed, mult = W.hit(bob, "NPC", small)
	check("F6 vitrine plus faible que le coup : jamais moins que l'accroche d'avant", passed and mult == 1.5, mult)
	ok = W.service.Command(admin, "MegaForce", bob, nil, "3s")
	check("F7 3 s refusé", ok == false)
	CLOCK.t += 301
	W.service.Step()
	passed, mult = W.hit(bob, "NPC", store)
	check("F8 fin à l'heure : multiplicateur d'avant, attribut retiré", mult == 1.5 and bob:GetAttribute("AdminMegaForceEndsAt") == nil, mult)
	W.service.Command(admin, "MegaForce", bob, nil, "10m")
	ok = W.service.Command(admin, "MegaForce", bob, nil, "Clear")
	passed, mult = W.hit(bob, "NPC", store)
	check("F9 Clear : multiplicateur d'avant", ok == true and mult == 1.5, mult)
end

------------------------------------------------------------------------------
-- 5. Titre (vrai PlayerTitleService)
------------------------------------------------------------------------------
do
	W.titles.Refresh(bob)
	check("T0 Bob sans titre montré", bob:GetAttribute("PlayerTitle") == nil)
	local ok, msg = W.service.Command(admin, "GiveTitle", bob, nil, "Owner")
	check("T1 titre Owner donné et montré", ok == true and bob:GetAttribute("PlayerTitle") == "Owner" and string.find(bob:GetAttribute("TitlesOwned") or "", "Owner", 1, true) ~= nil, msg)
	check("T2 attribut AdminGivenTitle", bob:GetAttribute("AdminGivenTitle") == "Owner")
	check("T3 Bob peut le choisir (EquipTitle)", W.titles.Equip(bob, "Owner") == true)
	ok = W.service.Command(admin, "GiveTitle", bob, nil, "Godmode")
	check("T4 titre inconnu refusé", ok == false and bob:GetAttribute("PlayerTitle") == "Owner")
	ok = W.service.Command(admin, "GiveTitle", bob, nil, "Clear")
	check("T5 Clear : plus de titre montré ni possédé", ok == true and bob:GetAttribute("PlayerTitle") == nil and bob:GetAttribute("TitlesOwned") == nil and bob:GetAttribute("AdminGivenTitle") == nil)
	ok = W.service.Command(admin, "GiveTitle", eve, nil, "Tester")
	check("T6 titres pas encore lus : refusé", ok == false)
end

------------------------------------------------------------------------------
-- 6. Interrupteur coupé en route, départ
------------------------------------------------------------------------------
do
	W.service.Command(admin, "MegaLuck", bob, 9, nil)
	W.service.Command(admin, "MegaForce", bob, nil, "1h")
	W.service.Command(admin, "MegaLock", bob, nil, "1h")
	W.features.AdminTargetBoostsDev = false
	W.service.Step()
	local state = W.service.GetState(bob)
	check("S1 coupé en route : tout retiré au tour suivant", state.Luck == nil and state.ForceEndsAt == nil and state.LockEndsAt == nil and W.plots[bob]:GetAttribute("LockedUntil") == nil)
	check("S2 coupé : AdminTargetOn retiré", admin:GetAttribute("AdminTargetOn") == nil)
	W.features.AdminTargetBoosts = true -- PROD allumée
	W.service.Command(admin, "MegaLock", bob, nil, "1h")
	W.service.Command(admin, "MegaLuck", bob, 9, nil)
	W.Players.PlayerRemoving:Fire(bob)
	state = W.service.GetState(bob)
	check("S3 départ : tout oublié, verrou de sa parcelle retiré", state.Luck == nil and state.LockEndsAt == nil and W.plots[bob]:GetAttribute("LockedUntil") == nil)
	local ok = W.service.Command(admin, "Teleport", eve, 1, nil)
	check("S4 commande inconnue du service : refusée", ok == false)
end

-- 7. Les gros fichiers touchés se compilent encore (pas de « Out of local registers »).
for _, path in COMPILE do
	local fn, err = loadstring(SOURCES[path], "=" .. path)
	check("C compile : " .. path, fn ~= nil, err)
end

print(`banc l797 : {checks} vérification(s), {fails} échec(s)`)

-- Banc perf2 (18/12, perf phase 2) : TrackCache + ItemLoopController exécutés sur de faux objets, interrupteurs, remote.
-- SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh.

local checks, fails = 0, 0
local function check(cond: any, label: string)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end

local function src(name: string): string
	local s = SOURCES[name]
	assert(type(s) == "string" and #s > 10, "source absente : " .. name)
	return s
end
local function has(name: string, needle: string): boolean
	return string.find(SOURCES[name] or "", needle, 1, true) ~= nil
end

-- Faux objets ---------------------------------------------------------------------------------------------------

local function signal(): any
	local list = {}
	return {
		list = list,
		Connect = function(_, fn)
			table.insert(list, fn)
			return {
				Disconnect = function()
					local i = table.find(list, fn)
					if i then
						table.remove(list, i)
					end
				end,
			}
		end,
		Fire = function(self, ...)
			for _, fn in table.clone(self.list) do
				fn(...)
			end
		end,
	}
end

local allTracks = {}
local function newTrack(animation: any): any
	local t = {
		animation = animation,
		Length = 2,
		Looped = false,
		TimePosition = 0,
		playing = false,
		destroyed = false,
		plays = 0,
	}
	function t:Play()
		assert(not self.destroyed, "piste détruite rejouée")
		self.playing = true
		self.plays += 1
	end
	function t:Stop()
		self.playing = false
	end
	function t:Destroy()
		self.destroyed = true
		self.playing = false
	end
	function t:GetPropertyChangedSignal()
		return signal()
	end
	table.insert(allTracks, t)
	return t
end

local function newAnimator(): any
	local a = { loads = 0, inGame = true, Destroying = signal(), AncestryChanged = signal() }
	function a:LoadAnimation(animation)
		self.loads += 1
		return newTrack(animation)
	end
	function a:IsDescendantOf()
		return self.inGame
	end
	return a
end

local function newAnimation(id: string): any
	return {
		AnimationId = id,
		IsA = function(_, c)
			return c == "Animation"
		end,
	}
end

local VM = {}
local function v(x: number, y: number, z: number): any
	return setmetatable({ X = x, Y = y, Z = z }, VM)
end
VM.__index = function(a, k)
	if k == "Magnitude" then
		return math.sqrt(a.X * a.X + a.Y * a.Y + a.Z * a.Z)
	end
	return nil
end
VM.__sub = function(a, b)
	return v(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end

-- Nœud d'arbre générique : WaitForChild rend un nœud du même nom ; require(nœud) = modules[nom].
local function node(name: string, findable: { [string]: boolean }?): any
	return {
		Name = name,
		WaitForChild = function(_, child)
			return node(child, findable)
		end,
		FindFirstChild = function(_, child)
			return if findable and findable[child] then node(child, findable) else nil
		end,
	}
end

local function run(source: string, label: string, modules: { [string]: any }, extra: { [string]: any }?): any
	local fn = assert(loadstring(source, label)) :: any
	local services = (extra and extra.services) or {}
	services.ReplicatedStorage = node("ReplicatedStorage", (extra and extra.findable) or {})
	local env = setmetatable({
		game = {
			GetService = function(_, name)
				return services[name]
			end,
		},
		require = function(x: any): any
			local key = if type(x) == "table" then x.Name else x
			local m = modules[key]
			assert(m ~= nil, "require inconnu : " .. tostring(key))
			return m
		end,
		task = (extra and extra.task) or task,
		script = { Parent = { AntiCheatService = "AntiCheatService", CarryService = "CarryService" } },
	}, { __index = _G })
	setfenv(fn, env)
	return fn()
end

local function loadCache(features: any, isDev: boolean, source: string?): any
	return run(source or src("shared/Anim/TrackCache.luau"), "TrackCache", {
		Features = features,
		ProductIds = { IsDev = isDev },
	}, { findable = { ProductIds = true } })
end

local ON = { AnimTrackCache = true, AnimTrackCacheDev = true, ItemLoopPhase = true }
local OFF = { AnimTrackCache = false, AnimTrackCacheDev = false, ItemLoopPhase = true }
local DEV_ONLY = { AnimTrackCache = false, AnimTrackCacheDev = true, ItemLoopPhase = true }

------------------------------------------------------------------------------
-- 1. Interrupteurs, remote, branchements
------------------------------------------------------------------------------
local F = "shared/Config/Features.luau"
check(has(F, "\tAnimTrackCache = true,") and has(F, "\tAnimTrackCacheDev = true,"), "Features : AnimTrackCache = true, AnimTrackCacheDev = true")
check(has(F, "\tPerfDiag = false,") and has(F, "\tPerfDiagDev = true,"), "Features : PerfDiag = false (PROD), PerfDiagDev = true")
local D = src("shared/Net/Definitions.luau")
local def = string.match(D, 'Name = "PerfDiagReport",(.-)\n\t},')
check(def ~= nil and string.find(def, '"ClientToServer"', 1, true) ~= nil and string.find(def, "Max = 900", 1, true) ~= nil and string.find(def, "RatePerSecond = 1,", 1, true) ~= nil, "remote PerfDiagReport : client → serveur, texte ≤ 900, 1/s")
local CH = "client/Controllers/Reveal/Chest.luau"
check(has(CH, "return TrackCache.Load(animator, animation)"), "Chest.Begin : Unbox_Open par TrackCache")
local RW = "client/Controllers/RewardsController.luau"
check(has(RW, "TrackCache.Load(animator, animation)") and not has(RW, "animator:LoadAnimation(animation):Play()"), "RewardsController : animation du cadeau par TrackCache")
check(has("client/Controllers/PerfDiagController.luau", "local SEND_EVERY = 10"), "PerfDiagController : au plus un résumé toutes les 10 s")

------------------------------------------------------------------------------
-- 2. TrackCache allumé : une piste par Animator et par animation
------------------------------------------------------------------------------
local function scenario(cache: any): (any, any, { any })
	local animator = newAnimator()
	local anim = newAnimation("rbxassetid://1")
	local got = {}
	for i = 1, 10 do
		got[i] = cache.Load(animator, anim)
	end
	return animator, anim, got
end

local cache = loadCache(ON, false)
check(cache.Enabled() == true, "allumé (AnimTrackCache = true) même hors DEV")
local animator, anim, got = scenario(cache)
local same = true
for i = 2, 10 do
	same = same and got[i] == got[1]
end
check(animator.loads == 1 and same and cache.Count(animator) == 1, `10 lectures = 1 LoadAnimation, même piste ({animator.loads})`)
anim.AnimationId = "rbxassetid://2"
local reloaded = cache.Load(animator, anim)
check(animator.loads == 2 and reloaded ~= got[1] and got[1].destroyed and cache.Count(animator) == 1, "AnimationId remplacé : piste rechargée, l'ancienne détruite")
local other = cache.Load(animator, newAnimation("rbxassetid://3"))
check(cache.Count(animator) == 2 and other ~= reloaded, "deux animations : deux pistes")
animator.inGame = false
animator.AncestryChanged:Fire()
check(cache.Count(animator) == 0 and reloaded.destroyed and other.destroyed, "Animator sorti du jeu (réapparition, objet détruit) : pistes libérées")
check(#animator.Destroying.list == 0 and #animator.AncestryChanged.list == 0, "connexions de l'Animator débranchées")
animator.inGame = true
local fresh = cache.Load(animator, anim)
check(fresh ~= reloaded and animator.loads == 4, "après libération : nouvelle piste, jamais l'ancienne")
animator.Destroying:Fire()
check(cache.Count(animator) == 0 and fresh.destroyed, "Animator détruit : pistes libérées")
local a2 = newAnimator()
cache.Load(a2, anim)
cache.Release(a2)
check(cache.Count(a2) == 0, "Release : pistes libérées tout de suite")

------------------------------------------------------------------------------
-- 3. Coupé = avant ; variante Dev
------------------------------------------------------------------------------
local off = loadCache(OFF, true)
local offAnimator = scenario(off)
check(off.Enabled() == false and offAnimator.loads == 10 and off.Count(offAnimator) == 0, `coupé : un LoadAnimation par lecture, rien gardé ({offAnimator.loads})`)
local devProd = loadCache(DEV_ONLY, false)
check(devProd.Enabled() == false, "AnimTrackCacheDev seul : coupé en PROD")
local devDev = loadCache(DEV_ONLY, true)
check(devDev.Enabled() == true and scenario(devDev).loads == 1, "AnimTrackCacheDev seul : allumé dans le jeu DEV")

------------------------------------------------------------------------------
-- 4. Mutant : cache ignoré → le banc doit le voir
------------------------------------------------------------------------------
local mutantSource = string.gsub(src("shared/Anim/TrackCache.luau"), "if cached and cached.id == animation.AnimationId then", "if false then")
check(mutantSource ~= src("shared/Anim/TrackCache.luau"), "mutant appliqué")
local mutantAnimator = scenario(loadCache(ON, false, mutantSource))
check(mutantAnimator.loads ~= 1, `mutant (cache ignoré) détecté : {mutantAnimator.loads} chargements au lieu de 1`)

------------------------------------------------------------------------------
-- 5. ItemLoopController (vrai code) : N retours près de la caméra
------------------------------------------------------------------------------
local function loopRun(features: any): (any, any, any, () -> ())
	local tc = loadCache(features, false)
	local added = signal()
	local removed = signal()
	local animatorL = newAnimator()
	local animation = newAnimation("rbxassetid://9")
	local folder = {
		FindFirstChild = function(_, n)
			return if n == "Boucle" then animation else nil
		end,
	}
	local Workspace = { CurrentCamera = { CFrame = { Position = v(0, 0, 0) } } }
	local model: any = { pos = v(50, 0, 0), inWorld = true, Parent = Workspace }
	function model:IsA(c)
		return c == "Model"
	end
	function model:FindFirstChild(n)
		return if n == "Animations" then folder else nil
	end
	function model:FindFirstChildOfClass(c)
		if c == "AnimationController" then
			return {
				FindFirstChildOfClass = function(_, k)
					return if k == "Animator" then animatorL else nil
				end,
			}
		end
		return nil
	end
	function model:FindFirstChildWhichIsA() -- L-1018 : le contrôleur y cherche un Motor6D, ces modèles n'en ont pas
		return nil
	end
	function model:GetPivot()
		return { Position = self.pos }
	end
	function model:IsDescendantOf()
		return self.inWorld
	end
	local co: thread? = nil
	local fakeTask = {
		spawn = function(fn)
			co = coroutine.create(fn)
			coroutine.resume(co :: thread)
		end,
		wait = function()
			coroutine.yield()
		end,
	}
	local CollectionService = {
		GetInstanceAddedSignal = function(_, tag)
			return if tag == "DisplayItem" then added else signal()
		end,
		GetInstanceRemovedSignal = function(_, tag)
			return if tag == "DisplayItem" then removed else signal()
		end,
		GetTagged = function(_, tag)
			return if tag == "DisplayItem" then { model } else {}
		end,
	}
	local controller = run(src("client/Controllers/ItemLoopController.luau"), "ItemLoopController", {
		ItemIdle = { LoopEnabled = true, LoopMaxDistance = 100, LoopCheckInterval = 0.5 },
		Animations = { FolderName = "Animations", ItemLoop = { Name = "Boucle" } },
		Features = features,
		Settings = { UltraPerf = function() return false end }, -- ULTRA PERFORMANCE (Cantin 25/12), éteint : banc ultraperf2512
		TrackCache = tc,
	}, { services = { CollectionService = CollectionService, Workspace = Workspace, Players = { LocalPlayer = {} } }, task = fakeTask })
	controller.Start()
	local function tick()
		coroutine.resume(co :: thread)
	end
	return controller, model, animatorL, tick, tc
end

local N = 10
local ctl, model, animatorL, tick, tcL = loopRun(ON)
local first = nil
check(animatorL.loads == 1 and ctl.GetStats().Playing == 1, "allumé : boucle jouée de près")
for _ = 1, N do
	model.pos = v(500, 0, 0)
	tick()
	model.pos = v(50, 0, 0)
	tick()
end
first = allTracks[#allTracks]
check(animatorL.loads == 1, `allumé : {N} retours près de la caméra = 1 seule piste chargée ({animatorL.loads})`)
check(first.playing and not first.destroyed and first.Looped == true and first.plays == N + 1, "allumé : la même piste rejouée en boucle, jamais détruite à l'arrêt")
check(first.TimePosition >= 0 and first.TimePosition < first.Length, "allumé : phase de départ gardée (F-030)")
model.Parent = nil
model.inWorld = false
tick()
check(ctl.GetStats().Tracked == 0 and first.destroyed and tcL.Count(animatorL) == 0, "objet détruit : plus suivi, piste libérée")

local ctlOff, modelOff, animatorOff, tickOff = loopRun(OFF)
local before = #allTracks
for _ = 1, N do
	modelOff.pos = v(500, 0, 0)
	tickOff()
	modelOff.pos = v(50, 0, 0)
	tickOff()
end
local destroyedOff = 0
for i = before - 0, #allTracks - 1 do
	if allTracks[i] and allTracks[i].destroyed then
		destroyedOff += 1
	end
end
check(animatorOff.loads == N + 1 and destroyedOff >= N - 1 and ctlOff.GetStats().Playing == 1, `coupé = avant : {N + 1} chargements, pistes détruites à l'arrêt ({animatorOff.loads})`)

------------------------------------------------------------------------------
-- 6. Diagnostic : inerte en PROD
------------------------------------------------------------------------------
local function service(features: any, ids: any, studio: boolean): any
	return run(src("server/Services/PerfDiagService.luau"), "PerfDiagService", {
		Features = features,
		ProductIds = ids,
		Net = {},
		AntiCheatService = {},
		CarryService = {},
	}, {
		services = {
			Players = {},
			RunService = {
				IsStudio = function()
					return studio
				end,
			},
		},
	})
end
local diagFlags = { PerfDiag = false, PerfDiagDev = true }
check(service(diagFlags, { IsDev = false, InStudio = false }, false).Enabled() == false, "PerfDiag : inerte en PROD")
check(service(diagFlags, { IsDev = true, InStudio = false }, false).Enabled() == true, "PerfDiag : actif dans le jeu DEV")
check(service(diagFlags, { IsDev = false, InStudio = true }, true).Enabled() == true, "PerfDiag : actif dans Studio")
check(service({ PerfDiag = false, PerfDiagDev = false }, { IsDev = true, InStudio = true }, true).Enabled() == false, "PerfDiagDev = false : coupé partout")

print(`banc perf2 : {checks} vérification(s), {fails} échec(s)`)

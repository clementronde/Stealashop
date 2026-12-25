---------------------------------------------------------------- banc coups2212 : avant l'arbre des modules
-- Interrupteurs du scénario, mutants, faux GuardService.
do
	local function patch(key, from, to)
		local src = SOURCES[key]
		assert(src, "source absente : " .. key)
		local a, b = string.find(src, from, 1, true)
		assert(a, "texte absent de " .. key .. " : " .. from)
		SOURCES[key] = string.sub(src, 1, a - 1) .. to .. string.sub(src, b + 1)
	end
	local ON = SCENARIO ~= "off"
	for _, name in { "FullBodyHits", "SafeHitInPlace" } do
		patch("shared/Config/Features.luau", "\t" .. name .. " = true,\n", "\t" .. name .. " = " .. tostring(ON) .. ",\n")
		patch("shared/Config/Features.luau", "\t" .. name .. "Dev = true,\n", "\t" .. name .. "Dev = false,\n")
	end
	if SCENARIO == "souffle" or SCENARIO == "mut-muet" then -- 25/12 : BatSeenHit, avec BatServerRewind
		for _, name in { "BatSeenHit", "BatServerRewind" } do
			patch("shared/Config/Features.luau", "\t" .. name .. " = false,\n", "\t" .. name .. " = true,\n")
		end
	end
	local HC, BH = "client/Controllers/HitController.luau", "shared/Anim/BodyHits.luau"
	local MUTANTS = {
		confirme = { BH, 'if active.phase == "Hit" and active.mine then', 'if active.phase == "Hit" then' },
		qui = { HC, "breaker == player", "true" },
		clics = { HC, "if body and body:Blocks() then", "if false then" },
		serveur = { "server/Services/WindowService.luau", "impactPoint, breaker)", "impactPoint)" },
		prevu = { "client/Controllers/WindowController.luau", "return hp <= damage", "return hp <= damage * 5" },
		muet = { "client/Controllers/BatController.luau", "RefusedHit.setMuted(swing.Track, true)", "local _ = 0" },
		pousse = { "client/Controllers/BatController.luau", "pushPredicted[other] = os.clock()", "" },
	}
	local mutant = string.match(SCENARIO, "^mut%-(.+)$")
	if mutant == "relais" then
		local src = REAL_ANIMATION_CONTROLLER
		local a, b = string.find(src, "if shadows[entry.Anim] then", 1, true)
		REAL_ANIMATION_CONTROLLER = string.sub(src, 1, a - 1) .. "if false then" .. string.sub(src, b + 1)
	elseif mutant then
		patch(table.unpack((assert(MUTANTS[mutant], "mutant inconnu : " .. mutant))))
	end
end
SOURCES["server/Services/GuardService.luau"] = [==[
local GuardService = {}
function GuardService.IsStunned() return false end
function GuardService.OnCatch() return function() end end
return GuardService
]==]
EVENTS.Running = true

-- Pistes simulées : temps, vitesse, poids, fondu de sortie (les marqueurs partent encore pendant ce fondu), fin.
-- Durées et marqueurs : note de Clément du 22/12 ; les autres coups, 0,4 s et Impact à 0,133 s.
CLIPS = {
	Hit_Fists_Finish = { 1.07, { Impact = 0.2, CheerStart = 0.5, Cheer = 0.633 }, { CheerStart = 0.5 } },
	Hit_Plunger_Finish = { 1.07, { Impact = 0.2, CheerStart = 0.5, Cheer = 0.633 }, { CheerStart = 0.5 } },
	Pushed = { 0.4, { Hit = 0.033 } },
	Pushed_Mirror = { 0.4, { Hit = 0.033 } },
	Pushed_Hands = { 0.4, { Hit = 0.033 } },
	Pushed_Hands_Mirror = { 0.4, { Hit = 0.033 } },
	CarryRun = { 4.8, {}, {}, true },
	CarryIdle = { 1, {}, {}, true },
}
PLAYS = {} -- { name, t, from, track } à chaque lancement
VISIBLE = {} -- [name] = temps le plus avancé montré (poids entier, pas en fondu de sortie) depuis le dernier lancement
TRACKS = {} -- [name] = piste
local running = {}
function Methods.LoadAnimation(self, animation)
	local name = animation.Name
	local clip = CLIPS[name] or { 0.4, { Impact = 0.133 } }
	local signals = {}
	local state = { TimePosition = 0, Speed = 1, IsPlaying = false, Length = clip[1], Looped = clip[4] == true, Name = name, Weight = 1, FadeLeft = 0 }
	state.Stopped = newSignal()
	local track = state
	function state.GetMarkerReachedSignal(_, marker)
		signals[marker] = signals[marker] or newSignal()
		return signals[marker]
	end
	function state.GetTimeOfKeyframe(_, keyframe)
		return (clip[3] and clip[3][keyframe]) or error("image clé absente : " .. keyframe)
	end
	function state.Play(_, fade, weight, speed)
		state.TimePosition, state.IsPlaying, state.FadeLeft = 0, true, 0
		state.Weight, state.Speed, state.FadeIn = weight or 1, speed or 1, fade
		VISIBLE[name] = 0
		table.insert(PLAYS, { name = name, t = now(), track = track })
	end
	function state.Stop(_, fade)
		if state.IsPlaying then
			state.IsPlaying, state.FadeLeft, state.StopFade = false, fade or 0.1, fade
			state.Stopped:Fire()
		end
	end
	function state.AdjustWeight(_, weight)
		state.Weight = weight
	end
	function state.AdjustSpeed(_, speed)
		state.Speed = speed
	end
	function state.Tick(dt)
		if not state.IsPlaying and state.FadeLeft <= 0 then
			return
		end
		if not state.IsPlaying then
			state.FadeLeft -= dt
		end
		local from = state.TimePosition
		local to = from + dt * state.Speed
		state.TimePosition = to
		if state.IsPlaying and state.Weight >= 0.5 then
			VISIBLE[name] = math.max(VISIBLE[name] or 0, to)
		end
		if state.Weight > 0 then
			for marker, at in clip[2] do
				if at > from and at <= to and signals[marker] then
					signals[marker]:Fire("")
				end
			end
		end
		if state.TimePosition >= state.Length then
			if state.Looped then
				state.TimePosition -= state.Length
			elseif state.IsPlaying then
				state.IsPlaying = false
				state.Stopped:Fire()
			end
		end
	end
	TRACKS[name] = track
	table.insert(running, track)
	local list = rawget(self, "_tracks") or {}
	rawset(self, "_tracks", list)
	table.insert(list, track)
	return track
end
HEARTBEAT:Connect(function(dt)
	for _, track in running do
		track.Tick(dt)
	end
end)
do
	local client = games.client
	local real = client.GetService
	client.GetService = function(self, name)
		if name == "ContentProvider" then
			return { PreloadAsync = function() end }
		end
		return real(self, name)
	end
end
PROPS.Animation = function()
	return { AnimationId = "" }
end

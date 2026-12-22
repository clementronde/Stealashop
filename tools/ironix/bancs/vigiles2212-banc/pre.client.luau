-- Banc vigiles2212, partie client : avant setup.luau d'a42. LIFE_ON, SON_ON, ACCESSOIRES posés par run.sh.
CLIENT_LIST = { "ChaseController", "ChaseFeelController", "WitnessController", "GuardLifeController" }
CHASE_UI = true
local F = "shared/Config/Features.luau"
local function switch(name, on)
	local n
	SOURCES[F], n = string.gsub(SOURCES[F], "\n\t" .. name .. " = %a+,", "\n\t" .. name .. " = " .. tostring(on) .. ",")
	assert(n == 1, name)
end
switch("GuardLife", LIFE_ON)
switch("GuardWhistleSound", SON_ON)
SOURCES["shared/Anim/MarkerSounds.luau"] = string.gsub(SOURCES["shared/Anim/MarkerSounds.luau"], 'game:GetService%("Debris"%)', '{ AddItem = function() end }')

-- Pistes factices qui avancent et passent leurs marqueurs (durées et marqueurs : note de Clément du 22/12).
local beats = {}
for i = 0, 15 do
	table.insert(beats, i * 0.6)
end
TRACKS = {
	GuardStrollIdle = { Length = 9.6, Looped = true, Beat = beats },
	GuardHuh = { Length = 1.8, Freeze = { 0.067 }, Question = { 0.533 }, Resume = { 1.8 } },
	GuardHush = { Length = 1, Looped = true },
	WhistleRun = { Length = 1, Whistle = { 0.267 } },
	WhistleGiant = { Length = 1, Whistle = { 0.267 } },
	GuardDoze = { Length = 12, Looped = true, Snore = { 0.7, 2.7, 10.7 }, Startle = { 5 }, Asleep = { 10.167 } },
	GuardWake = { Length = 0.867, Wake = { 0.1 }, Stand = { 0.4 } },
}
PLAYED = {} -- { t, name, model }
local tracks = {}
function Methods.LoadAnimation(self, animation)
	local spec = TRACKS[animation.Name]
	local track = { Name = animation.Name, IsPlaying = false, Looped = spec.Looped == true, Length = spec.Length, TimePosition = 0, Speed = 1,
		Priority = if spec.Looped then "Idle" else "Action", markers = {}, spec = spec, model = self.Parent.Parent }
	function track.Play(t)
		t.IsPlaying = true
		t.TimePosition = 0
		t.fresh = true
		table.insert(PLAYED, { t = now(), name = t.Name, model = t.model })
	end
	function track.Stop(t)
		t.IsPlaying = false
	end
	function track.AdjustSpeed() end
	function track.AdjustWeight() end
	function track.GetMarkerReachedSignal(t, name)
		t.markers[name] = t.markers[name] or newSignal()
		return t.markers[name]
	end
	table.insert(tracks, track)
	return track
end
function stepTracks(dt)
	for _, t in tracks do
		if t.IsPlaying then
			local from = if t.fresh then -1 else t.TimePosition
			t.fresh = false
			local to = t.TimePosition + dt
			for name, times in t.spec do
				if type(times) == "table" and t.markers[name] and not (NO_MARKER == name) then
					for _, at in times do
						if (at > from and at <= to) or (t.Looped and to >= t.Length and at <= to - t.Length) then
							t.markers[name]:Fire("")
						end
					end
				end
			end
			if to >= t.Length then
				if t.Looped then
					to -= t.Length
				else
					to = t.Length
					t.IsPlaying = false
				end
			end
			t.TimePosition = to
		end
	end
end
function playing(model, name)
	for _, t in tracks do
		if t.model == model and t.Name == name and t.IsPlaying then
			return t
		end
	end
	return nil
end
function Methods.GetScale(self)
	return rawget(self, "_scale") or 1
end
function Methods.ScaleTo(self, k)
	rawset(self, "_scale", k)
end
-- Audio API factice.
AUDIO_PLAYS = {}
function Methods.SetDistanceAttenuation(self, curve)
	self.Curve = curve
end
local play, stop = Methods.Play, Methods.Stop
function Methods.Play(self, ...)
	if self.ClassName == "AudioPlayer" then
		self.IsPlaying = true
		table.insert(AUDIO_PLAYS, { t = now(), asset = self.Asset, player = self })
		return
	end
	return play(self, ...)
end
function Methods.Stop(self, ...)
	if self.ClassName == "AudioPlayer" then
		self.IsPlaying = false
		return
	end
	return stop(self, ...)
end

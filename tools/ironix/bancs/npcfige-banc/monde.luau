-- Banc npcfige, ajouts communs aux deux harnais (a590, a100) : LiveFeatures, FarPace, FarFreeze, pistes d'animation lisibles
-- par l'Animator, et un Humanoid qui ne bouge plus quand sa racine est ancrée ou sa machine à états arrêtée.
LIVE_CUT = false
local NpcDir = Services:FindFirstChild("Npc") or node("Folder", "Npc", Services)
module("FarPace", NpcDir, "server/Services/Npc/FarPace.luau")
module("FarFreeze", NpcDir, "server/Services/Npc/FarFreeze.luau")
module("LiveFeatures", Shared, nil, {
	On = function(name)
		local features = requireModule(Config:FindFirstChild("Features"))
		return not LIVE_CUT and (features[name] == true or features[name .. "Dev"] == true)
	end,
})
people = {}
function person(x, z)
	local character = node("Model", "Joueur")
	local root = node("Part", "HumanoidRootPart", character)
	root.CFrame = CFrame.new(Vector3.new(x, 3, z))
	root.Position = Vector3.new(x, 3, z) -- a100 : Position ne suit pas CFrame
	return { Character = character, UserId = 1, Name = "Joueur", Parent = Players }
end
function Players.GetPlayers() return people end
local TRACKS = {}
FADING = {} -- [modèle] = nom d'une animation en fondu de sortie
function methods.GetPlayingAnimationTracks(self)
	local model = self.Parent.Parent
	local p = ANIM_PLAYERS[model]
	TRACKS[model] = TRACKS[model] or {}
	local list = {}
	local function add(name, on)
		local track = TRACKS[model][name] or { WeightTarget = 1 }
		TRACKS[model][name] = track
		track.IsPlaying = on
		track.TimePosition = 0.37
		track.Speed = p.speeds[name] or 1
		function track:Stop() p.playing[name] = nil end
		function track:Play(_fade, _weight, speed) p.playing[name] = true; p.speeds[name] = speed; self.TimePosition = 0 end
		table.insert(list, track)
	end
	for name in p.playing do add(name, true) end
	if FADING[model] then add(FADING[model], false) end
	return list
end
function timeOf(model, name) return TRACKS[model] and TRACKS[model][name] and TRACKS[model][name].TimePosition end
function fixed(model)
	return rootOf(model).Anchored == true and model:FindFirstChildOfClass("Humanoid").EvaluateStateMachine == false
		and next(ANIM_PLAYERS[model].playing) == nil
end
function free(model)
	return rootOf(model).Anchored ~= true and model:FindFirstChildOfClass("Humanoid").EvaluateStateMachine ~= false
end
function moves(model) return rawget(model:FindFirstChildOfClass("Humanoid"), "_moves") or 0 end
function apart(a, b) return math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2) end
BLOCKED = {} -- [HumanoidRootPart] = true : gêné, il ne bouge pas
EACH = nil -- appelé après chaque pas
function advance(seconds, dt)
	dt = dt or 0.05
	for _ = 1, math.floor(seconds / dt + 0.5) do
		NOW += dt
		for _, h in HUMANOIDS do
			local goal = rawget(h.humanoid, "_goal")
			if goal and not BLOCKED[h.root] and h.root:IsDescendantOf(Workspace) and h.root.Anchored ~= true and h.humanoid.EvaluateStateMachine ~= false then
				local at = h.root.Position
				local offset = Vector3.new(goal.X - at.X, 0, goal.Z - at.Z)
				if offset.Magnitude > 0.05 then
					local target = at + offset.Unit * math.min(h.humanoid.WalkSpeed * dt, offset.Magnitude)
					h.root.CFrame = CFrame.lookAt(target, target + offset.Unit)
					h.root.Position = target
				end
			end
		end
		RunService.Heartbeat:Fire(dt)
		if EACH then EACH() end
	end
end

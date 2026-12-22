-- perfserveur : posé juste avant startBanc() dans le fichier assemblé. Relève chaque décision des vigiles (tout MoveTo,
-- saut, animation lancée ou arrêtée) et, à chaque image, place, direction, WalkSpeed et attributs : l'EMPREINTE. Compte à
-- part les requêtes au moteur (rayons, boîtes, chemins, vitesses d'animation), qui, elles, doivent baisser.
PS_HASH, PS_FRAMES, PS_DECISIONS = 5381, 0, 0
PS_TRACKS = {}
PS_PATHS, PS_SPEEDS, PS_SAME, PS_KEPT, PS_SET = 0, 0, 0, 0, 0
function psMark(text)
	for i = 1, #text do
		PS_HASH = (PS_HASH * 33 + string.byte(text, i)) % 4294967296
	end
	if PS_TRACE then
		print("TRACE " .. string.format("%.3f ", simTime) .. text)
	end
end
if PhysicsService.GetRegisteredCollisionGroups == nil then
	PhysicsService.GetRegisteredCollisionGroups = function()
		local out = { { name = "Default" } }
		for name in COLLISION_GROUPS do
			if name ~= "Default" then
				table.insert(out, { name = name })
			end
		end
		return out
	end
end
if PhysicsService.CollisionGroupsAreCollidable == nil then
	PhysicsService.CollisionGroupsAreCollidable = function(_, a, b)
		return COLLIDABLE[a .. "|" .. b] ~= false
	end
end
do -- le vigile de remplacement du banc reçoit des animations (boucles et gestes du contrat)
	local make = RIG_FACTORY
	RIG_FACTORY = function(...)
		local rig = make(...)
		if rig:FindFirstChild("Animations") == nil then
			local folder = InstanceAPI.new("Folder")
			folder.Name = "Animations"
			folder.Parent = rig
			for _, name in { "Idle", "Walk", "Run", "Catch", "Tired" } do
				local animation = InstanceAPI.new("Animation")
				animation.Name = name
				animation.AnimationId = "rbxassetid://9"
				animation.Parent = folder
			end
		end
		return rig
	end
end
do
	local load = Methods.LoadAnimation
	function Methods.LoadAnimation(self, animation)
		local track = load(self, animation)
		table.insert(PS_TRACKS, track)
		local play, halt = track.Play, track.Stop
		track.Speed = 1
		function track.Play(t, fade, weight, speed)
			t.Speed = speed or 1
			PS_DECISIONS += 1
			psMark("Play " .. t.Name)
			return play(t, fade, weight, speed)
		end
		function track.Stop(t, fade)
			if t.IsPlaying then
				psMark("Stop " .. t.Name)
			end
			return halt(t, fade)
		end
		function track.AdjustSpeed(t, speed)
			PS_SPEEDS += 1
			if t.Speed == speed then
				PS_SAME += 1
			end
			t.Speed = speed
		end
		return track
	end
	local move = Methods.MoveTo
	function Methods.MoveTo(self, position)
		PS_DECISIONS += 1
		psMark(string.format("MoveTo %.5f %.5f %.5f", position.X, position.Y, position.Z))
		return move(self, position)
	end
	local create = PathfindingService.CreatePath
	function PathfindingService.CreatePath(self, params)
		local path = create(self, params)
		local compute = path.ComputeAsync
		function path.ComputeAsync(p, a, b)
			PS_PATHS += 1
			psMark(string.format("Chemin %.4f %.4f %.4f %.4f", a.X, a.Z, b.X, b.Z))
			return compute(p, a, b)
		end
		return path
	end
	local before = BEFORE_FRAME
	BEFORE_FRAME = function(dt)
		before(dt)
		PS_FRAMES += 1
		for _, track in PS_TRACKS do -- la vitesse de lecture que le joueur voit, à chaque image
			if track.IsPlaying then
				psMark(string.format("%s %.4f", track.Name, track.Speed))
			end
		end
		local active = Workspace:FindFirstChild("ActiveGuards")
		for _, m in (if active then active:GetChildren() else {}) do
			local root, humanoid = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChildOfClass("Humanoid")
			if root and humanoid then
				local p, l = root.Position, root.CFrame.LookVector
				local names = {}
				for name, value in m:GetAttributes() do
					table.insert(names, name .. "=" .. tostring(value))
				end
				table.sort(names)
				psMark(string.format("%s %.4f %.4f %.4f %.4f %.4f %.4f %s ", m.Name, p.X, p.Y, p.Z, l.X, l.Z, humanoid.WalkSpeed or 0, tostring(humanoid.Jump)) .. table.concat(names, ";"))
			end
		end
	end
end

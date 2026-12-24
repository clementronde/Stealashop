-- Banc discovolcan, côté client : le strict nécessaire ajouté au faux Roblox d'a202 pour jouer les vrais EventDecorController,
-- DiscoScene, VolcanoScene, SkyController du démarrage à la fin (Lighting, Beam et lampes passent par les instances génériques).
Methods.BulkMoveTo = function(_, parts, frames)
	for i, part in parts do
		part.CFrame = frames[i]
	end
end
Methods.SetTextureOffset = function() end
Methods.ScaleTo = function(self, scale)
	rawget(self, "_props").BancScale = scale
end
CFrame.fromMatrix = function(p, vx, vy, vz)
	vz = vz or vx:Cross(vy).Unit
	return cf(p, { vx.X, vy.X, vz.X, vx.Y, vy.Y, vz.Y, vx.Z, vy.Z, vz.Z })
end
NumberSequenceKeypoint = { new = function(t, v) return { Time = t, Value = v } end }
do
	local new = RaycastParamsAPI.new
	RaycastParamsAPI.new = function()
		local params = new()
		params.AddToFilter = function(self, inst)
			local list = table.clone(self.FilterDescendantsInstances)
			table.insert(list, inst)
			self.FilterDescendantsInstances = list
		end
		return params
	end
end
local decorClients = 0
-- Un client neuf pour `localPlayer` : ses propres modules (état neuf), son Lighting, ses connexions Heartbeat comptées.
function decorClient(localPlayer)
	decorClients += 1
	local side = "decor" .. decorClients
	local real = games.client
	local C = { beats = {}, input = { PreferredInput = Enum.PreferredInput.KeyboardAndMouse } }
	local L = make("Folder", { Name = "Lighting" }, nil)
	L.ClockTime, L.Brightness, L.Ambient, L.OutdoorAmbient, L.ExposureCompensation, L.EnvironmentDiffuseScale = 14, 3, Color3.fromRGB(100, 100, 100), Color3.fromRGB(110, 110, 110), 0.1, 1
	L.ColorShift_Top = Color3.new(0, 0, 0)
	C.Lighting = L
	C.RealSky = make("Sky", { Name = "Sky" }, L)
	local function proxy(target, extra)
		return setmetatable(extra, { __index = function(_, key)
			local value = target[key]
			if type(value) == "function" then
				return function(_, ...)
					return value(target, ...)
				end
			end
			return value
		end })
	end
	local run = proxy(real:GetService("RunService"), { Heartbeat = { Connect = function(_, fn)
		local connection = { Connected = true }
		function connection:Disconnect()
			self.Connected = false
			C.beats[connection] = nil
		end
		C.beats[connection] = fn
		return connection
	end } })
	local players = proxy(real:GetService("Players"), { LocalPlayer = localPlayer })
	games[side] = { GetService = function(_, name)
		if name == "Lighting" then
			return L
		elseif name == "RunService" then
			return run
		elseif name == "UserInputService" then
			return C.input
		elseif name == "Players" then
			return players
		end
		return real:GetService(name)
	end }
	caches[side] = {}
	local root = folder(ServerStorage, "BancDecor" .. decorClients)
	local sub = folder(root, "EventDecor")
	moduleScript(root, "SkyController", "client/Controllers/SkyController.luau")
	moduleScript(root, "EventDecorController", "client/Controllers/EventDecorController.luau")
	moduleScript(sub, "DiscoScene", "client/Controllers/EventDecor/DiscoScene.luau")
	moduleScript(sub, "VolcanoScene", "client/Controllers/EventDecor/VolcanoScene.luau")
	C.Sky = requireModule(root:FindFirstChild("SkyController"), side)
	C.Decor = requireModule(root:FindFirstChild("EventDecorController"), side)
	C.Sky.Start()
	C.Decor.Start()
	function C.live()
		local n = 0
		for _ in C.beats do
			n += 1
		end
		return n
	end
	C.idle = C.live()
	function C.beat(seconds)
		for _ = 1, math.max(1, math.round(seconds * 10)) do
			advance(0.1)
			for _, fn in table.clone(C.beats) do
				fn(0.1)
			end
		end
	end
	function C.look()
		return { L.ClockTime, L.Brightness, L.Ambient, L.OutdoorAmbient, L.ExposureCompensation, L.EnvironmentDiffuseScale }
	end
	function C.sameLook(old)
		for i, value in C.look() do
			if value ~= old[i] then
				return false
			end
		end
		return true
	end
	return C
end
do -- Attachment.WorldCFrame en écriture (le faux Roblox ne le lisait que)
	local set = InstanceMT.__newindex
	InstanceMT.__newindex = function(self, key, value)
		if key == "WorldCFrame" and rawget(self, "_class") == "Attachment" then
			local parent = rawget(self, "_parent")
			local base = if parent and parent:IsA("BasePart") then parent.CFrame else CFrame.identity
			set(self, "CFrame", base:Inverse() * value)
			return
		end
		set(self, key, value)
	end
end

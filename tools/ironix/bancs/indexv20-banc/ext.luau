--!nocheck
-- Compléments du faux Roblox pour le banc indexv20 (après ext67) : glissement de la liste qui dure (il faut avancer le temps),
-- images préchargées notées, SelectionGained, et la géométrie de List (une section = SECTION_H, la fenêtre = WINDOW_H).
CLASS_EVENTS.SelectionGained = true
SECTION_H, WINDOW_H, TRACK_Y = 300, 300, 0
SLIDES, PRELOADED = {}, {}
do
	local function wrap(base)
		local tweens = base:GetService("TweenService")
		local slow = setmetatable({
			Create = function(_, inst, info, props)
				local goal = props.CanvasPosition
				if goal == nil then
					return tweens:Create(inst, info, props)
				end
				local tween = { Completed = newSignal(), cancelled = false }
				function tween.Play()
					table.insert(SLIDES, goal.Y)
					taskLib.delay(info.Time, function()
						if not tween.cancelled then
							inst.CanvasPosition = goal
							tween.Completed:Fire("Enum.PlaybackState.Completed")
						end
					end)
				end
				function tween.Cancel()
					tween.cancelled = true
				end
				return tween
			end,
		}, { __index = tweens })
		local content = {
			PreloadAsync = function(_, list)
				for _, image in list do
					PRELOADED[image] = (PRELOADED[image] or 0) + 1
				end
				taskLib.wait(5) -- lent exprès : l'écran ne doit pas l'attendre
			end,
		}
		return setmetatable({
			GetService = function(_, name)
				if name == "TweenService" then
					return slow
				elseif name == "ContentProvider" then
					return content
				end
				return base:GetService(name)
			end,
		}, { __index = base })
	end
	games.client = wrap(games.client)

	-- Géométrie : seulement pour l'arbre de l'écran v20 (List, Zone_<n>, Cards, ScrollTrack).
	local before = InstanceMT.__index
	InstanceMT.__index = function(self, key)
		if key == "AbsoluteSize" or key == "AbsolutePosition" or key == "AbsoluteWindowSize" or key == "AbsoluteCanvasSize" then
			local name = rawget(self, "_props").Name
			if name == "List" then
				if key == "AbsolutePosition" then
					return Vector2.new(100, 50)
				elseif key == "AbsoluteCanvasSize" then
					return Vector2.new(600, math.max(WINDOW_H, (self.CanvasSize or UDim2.new(0, 0, 0, 0)).Y.Scale * WINDOW_H))
				end
				return Vector2.new(600, WINDOW_H)
			elseif name == "ScrollTrack" then
				return if key == "AbsolutePosition" then Vector2.new(710, 50) else Vector2.new(8, 240)
			end
			local frame = if name == "Cards" then rawget(self, "_parent") else self
			local rank = if frame then tonumber(string.match(rawget(frame, "_props").Name, "^Zone_(%d+)$")) else nil
			if rank then
				local list = rawget(frame, "_parent")
				local y = if list then (list.CanvasPosition or Vector2.new(0, 0)).Y else 0
				return if key == "AbsoluteSize" then Vector2.new(600, SECTION_H) else Vector2.new(100, 50 + (rank - 1) * SECTION_H - y)
			end
		end
		if key == "AbsoluteContentSize" then
			return Vector2.new(600, 0) -- pas mesuré (Index d'avant)
		end
		return before(self, key)
	end
end

function pointer(kind, x, y, z)
	return { UserInputType = `Enum.UserInputType.{kind}`, UserInputState = "Enum.UserInputState.Change", Position = Vector3.new(x, y, z or 0) }
end

--!strict
-- BatImpact (client ; L-580, film validé par Clément le 26/12, docs/claude/notes/2026-12-26_coup_de_batte.md) : l'image d'un coup de
-- batte, sous Features.BatImpactFeel (…Dev), lu à chaque coup ; valeurs : Config/Bat.ImpactFeel. Rien de ce qui compte ici : BatService
-- décide du coup, de l'étourdissement et de l'envol. Appelé par BatController.
--
--   BatImpact.new(env) -> impact
--   impact.Prepare()               charge BatLaunchShort ; chargée : env.Ready (le serveur peut envoler ce joueur au lieu du ragdoll)
--   impact.Swing(track, tool)      un geste commence : départ plus franc (StartRate, puis SwingRate à SwingStart, 1 après l'Impact) et
--                                  traînée SwingTrail de la batte, de SwingStart à SwingEnd (chez le frappeur seul). track nil : rien
--   impact.Follow(track)           la piste qui prend la suite du geste (SwingBat_Full vers SwingBat) garde son allure
--   impact.Touch(track)            arrêt sur image du geste qui a touché
--   impact.Strike(other, answer)   le frappeur a touché `other` : secousse, et `other` plié tout de suite sur son écran, en attendant
--                                  l'animation qui vient de `other` ; coupé `answer` s plus tard si le serveur n'a pas confirmé
--   impact.Stunned(other, kind)    BatStun de `other` a changé : « Launch » confirme, le reste coupe la pose d'avance
--   impact.Await(live, done)       joueur local touché : attend le contact, joue l'envol, puis done() ; live() faux : abandonné
--   impact.Launch()                BatLaunch du joueur local a changé : c'est le contact

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = script.Parent.Parent
local Feel = require(Shared:WaitForChild("Config"):WaitForChild("Bat")).ImpactFeel
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local AnimPlayer = require(script.Parent:WaitForChild("AnimPlayer"))
local StrikeFeel = require(script.Parent:WaitForChild("StrikeFeel"))

local LAUNCH_ANIMATION = "BatLaunchShort"
local TRAIL_NAME = "SwingTrail" -- Trail de Clément dans TOOL_Batte, livré éteint

export type Env = {
	Play: (name: string, fadeTime: number) -> AnimationTrack?,
	Shake: (source: string, spec: any) -> (),
	Ready: () -> (),
}

type Swing = { Tracks: { AnimationTrack }, Rate: number, Trail: Trail?, Off: { RBXScriptConnection } }
type Preview = { Track: AnimationTrack, Confirmed: boolean, Off: RBXScriptConnection? }
type Wait = { Live: () -> boolean, Done: () -> () }

local BatImpact = {}

function BatImpact.On(): boolean
	return LiveFeatures.On("BatImpactFeel") == true
end

local function onMarker(track: AnimationTrack, marker: string, callback: () -> ()): RBXScriptConnection?
	local ok, signal = pcall(function(): any
		return track:GetMarkerReachedSignal(marker)
	end)
	return if ok and signal then signal:Connect(callback) else nil
end

local function reducedMotion(): boolean
	local ok, value = pcall(function(): any
		return (GuiService :: any).ReducedMotionEnabled
	end)
	return ok and value == true
end

-- Le personnage est-il plus haut que le sol sous ses pieds ?
local function airborne(character: Model): boolean
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or root == nil or not root:IsA("BasePart") then
		return false
	end
	local characters: { Instance } = {}
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(characters, other.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = characters
	params.RespectCanCollide = true
	local feet = humanoid.HipHeight + root.Size.Y / 2
	return Workspace:Raycast(root.Position, Vector3.new(0, -(feet + Feel.GroundMargin), 0), params) == nil
end

function BatImpact.new(env: Env)
	local impact = {}
	local ready = false
	local swing: Swing? = nil
	local previews: { [Player]: Preview } = {}
	local waiting: Wait? = nil

	function impact.Prepare()
		if ready or not BatImpact.On() then
			return
		end
		if AnimPlayer.preload(AnimPlayer.playerFolder(), { LAUNCH_ANIMATION }) == 1 and not ready then
			ready = true
			env.Ready()
		end
	end

	-- Le geste ---------------------------------------------------------------------------------------

	local function setRate(current: Swing, rate: number)
		current.Rate = rate
		for _, track in current.Tracks do
			StrikeFeel.setSpeed(track, rate) -- pendant un arrêt sur image : rendue à sa fin
		end
	end

	local function finish(current: Swing)
		for _, connection in current.Off do
			connection:Disconnect()
		end
		table.clear(current.Off)
		if current.Trail then
			current.Trail.Enabled = false
		end
		if swing == current then
			swing = nil
		end
	end

	function impact.Swing(track: AnimationTrack?, tool: Tool)
		if swing then
			finish(swing)
		end
		if track == nil or not BatImpact.On() then
			return
		end
		local found = tool:FindFirstChild(TRAIL_NAME, true)
		local trail = if found and found:IsA("Trail") then found else nil
		local current: Swing = { Tracks = { track }, Rate = 1, Trail = trail, Off = {} }
		swing = current
		setRate(current, Feel.StartRate)
		local reactions: { [string]: () -> () } = {
			SwingStart = function()
				setRate(current, Feel.SwingRate)
				if trail then
					trail.Enabled = true
				end
			end,
			Impact = function()
				setRate(current, 1)
			end,
			SwingEnd = function()
				if trail then
					trail.Enabled = false
				end
			end,
		}
		for marker, reached in reactions do
			local connection = onMarker(track, marker, reached)
			if connection then
				table.insert(current.Off, connection)
			end
		end
		table.insert(
			current.Off,
			track.Stopped:Connect(function()
				finish(current)
			end)
		)
	end

	function impact.Follow(track: AnimationTrack?)
		local current = swing
		if current and track then
			table.insert(current.Tracks, track)
			StrikeFeel.setSpeed(track, current.Rate)
		end
	end

	function impact.Touch(track: AnimationTrack)
		StrikeFeel.hold(track, Feel.Stop)
	end

	-- Le frappeur -----------------------------------------------------------------------------------------

	local function cut(other: Player, preview: Preview?)
		if preview == nil or previews[other] ~= preview then
			return
		end
		previews[other] = nil
		if preview.Off then
			preview.Off:Disconnect()
		end
		pcall(function()
			preview.Track:Stop(0)
			preview.Track:Destroy()
		end)
	end

	local function fold(other: Player, answer: number)
		local character = other.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
		local animation = AnimPlayer.findAnimation(AnimPlayer.playerFolder(), LAUNCH_ANIMATION)
		local kind = other:GetAttribute("BatStun")
		if not ready or animator == nil or animation == nil or (kind ~= nil and kind ~= "Launch") then
			return -- pas chargée, ou déjà en ragdoll
		end
		local function isLaunch(track: AnimationTrack): boolean
			local source = track.Animation :: Animation?
			return source ~= nil and source.AnimationId == animation.AnimationId
		end
		for _, track in animator:GetPlayingAnimationTracks() do
			if isLaunch(track) then
				return -- celle de la cible est déjà là
			end
		end
		cut(other, previews[other])
		local track = animator:LoadAnimation(animation)
		local preview: Preview = { Track = track, Confirmed = kind == "Launch", Off = nil }
		previews[other] = preview
		track:Play(0, 1, Feel.FoldRate)
		preview.Off = animator.AnimationPlayed:Connect(function(played: AnimationTrack)
			if played ~= track and isLaunch(played) then
				cut(other, preview)
			end
		end)
		task.delay(Feel.Stop, function()
			if previews[other] == preview then
				track:AdjustSpeed(0) -- pliée, tenue
			end
		end)
		task.delay(answer, function()
			if not preview.Confirmed then
				cut(other, preview)
			end
		end)
		task.delay(Feel.PreviewMax, cut, other, preview)
	end

	function impact.Strike(other: Player, answer: number)
		if not reducedMotion() then
			local shake = Feel.Shake
			env.Shake("BatHit", {
				Duration = shake.Duration,
				Amplitude = shake.Amplitude,
				Angle = math.rad(shake.AngleDegrees),
				Frequency = shake.Frequency,
				Roll = true,
				Depth = false,
			})
		end
		local ok, err = (pcall :: any)(fold, other, answer)
		if not ok then
			warn(`[BatImpact] pose d'avance : {err}`)
		end
	end

	function impact.Stunned(other: Player, kind: any)
		local preview = previews[other]
		if preview and kind == "Launch" then
			preview.Confirmed = true
		else
			cut(other, preview)
		end
	end

	-- La cible ---------------------------------------------------------------------------------------------

	function impact.Await(live: () -> boolean, done: () -> ())
		local wait: Wait = { Live = live, Done = done }
		waiting = wait
		task.delay(Feel.LaunchWait, function()
			if waiting == wait then
				waiting = nil
				done() -- coup interrompu avant le contact
			end
		end)
	end

	function impact.Launch()
		local wait = waiting
		waiting = nil
		if wait == nil or not wait.Live() then
			return
		end
		local character = Players.LocalPlayer.Character
		local track = env.Play(LAUNCH_ANIMATION, 0)
		if track == nil or character == nil then
			wait.Done()
			return
		end
		StrikeFeel.setSpeed(track, Feel.FoldRate)
		local held = false
		local function playing(): boolean
			return track.IsPlaying and wait.Live()
		end
		task.delay(Feel.Stop, function()
			if playing() and not held then
				StrikeFeel.setSpeed(track, 1)
			end
		end)
		-- Encore en l'air à Land (trou, marche) : la pose attend le sol, comme holdDown de ChaseController.
		local landed = onMarker(track, "Land", function()
			if held or not playing() or not airborne(character) then
				return
			end
			held = true
			StrikeFeel.setSpeed(track, 0)
			repeat
				task.wait()
			until not playing() or not airborne(character)
			if track.IsPlaying then
				StrikeFeel.setSpeed(track, 1)
			end
		end)
		track.Stopped:Once(function()
			if landed then
				landed:Disconnect()
			end
			wait.Done()
		end)
	end

	function impact.Forget(other: Player)
		cut(other, previews[other])
	end

	return impact
end

return BatImpact

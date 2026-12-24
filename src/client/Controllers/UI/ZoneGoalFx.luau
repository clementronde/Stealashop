--!strict
-- ZoneGoalFx (client ; L-1005, Clément 24/12, Features.ZoneGoalV9 ; note docs/claude/notes/2026-12-24_barre_zone_code.md) : tout ce
-- qui bouge dans la barre vers la zone suivante, version 2 : les « + » de Speed qui volent vers elle, sa poussée à l'arrivée, son
-- entrée, la fête d'une zone atteinte. Module d'aide de TreadmillGoalController (sous-dossier UI : le Loader ne le démarre pas).
-- Durées, courbes et tailles : Config/TreadmillFX.ZoneGoal, celles de la note, en px du modèle (× l'échelle du bandeau).
--
-- Compte : la Speed vient du serveur et n'est jamais calculée ici. Ce qui n'est pas encore arrivé (annoncé, groupé, en vol) est
-- retranché de l'affichage : le bandeau et le compteur Speed (HudController.HoldSpeed) montent ensemble, « + » par « + », et
-- finissent exactement sur la valeur du serveur. Chaque « + » porte la somme des gains du rythme sortis depuis le précédent
-- (Flight.PerSecond par seconde au plus) : la somme affichée est la même.
-- Zone atteinte : le « + » qui remplit la barre est le dernier à partir ; la fête attend qu'il soit arrivé (Party.Delay).
-- Une seule boucle, branchée seulement quand quelque chose bouge. Les copies des « + » resservent.
--
-- API : ZoneGoalFx.new(host) -> fx (un par cadre du HUD)
--   fx.Credit(amount)            gain accordé par le serveur, pas encore montré
--   fx.Take(amount) -> boolean   un gain du rythme part vers la barre ; false : à montrer comme avant
--   fx.Skip(amount)              ce gain est montré ailleurs : il compte tout de suite
--   fx.View() -> number          Speed que la barre dit maintenant ; fx.Look(shown) -> number : son nombre, en train de monter ou non
--   fx.SetBase(k), fx.Factor()   échelle du bandeau au repos ; grossissement du moment
--   fx.Enter(), fx.Party()       entrée du bandeau ; fête d'une zone atteinte
--   fx.Busy() -> boolean         des « + » sont en route : le bandeau les attend
--   fx.Cancel()                  bandeau caché : les « + » en vol s'effacent, tout le gain compte
--   fx.Destroy()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Format = require(Shared:WaitForChild("Format"))
local SPEC = (require(Shared:WaitForChild("Config"):WaitForChild("TreadmillFX")) :: any).ZoneGoal
local FLIGHT, PUSH, ENTRY, PARTY, STAR = SPEC.Flight, SPEC.Push, SPEC.Entry, SPEC.Party, SPEC.Party.Star

local SCALE_NAME = "NextZoneScale" -- le même que TreadmillGoalController
local COPY, STAR_COPY, GLINT_COPY = "ZoneGain", "ZoneStar", "ZoneGlint" -- noms des copies dans UI_HUD
local LEAST = 0.01 -- plus petite taille du bandeau : à 0, sa place ne se mesure plus (UI/TopSpace)

export type Host = {
	Frame: Frame,
	Screen: ScreenGui, -- UI_HUD : les copies y sont posées
	Speed: () -> number, -- vitesse affichée, au serveur
	Need: () -> number?, -- vitesse de la zone visée
	Edge: () -> Vector2?, -- bout de la partie remplie, px de l'écran
	Start: () -> Vector2?, -- le joueur, px de UI_HUD
	Write: (value: number) -> (), -- nombre et remplissage
	Hold: (base: number) -> () -> (), -- HudController.HoldSpeed
	Full: () -> (), -- la barre est pleine et le dernier « + » arrivé
	Rest: (amount: number) -> (), -- groupe pas encore parti, à montrer comme avant
	Calm: () -> boolean, -- effets réduits
	Weak: () -> boolean, -- appareil modeste
}

type Flight = { object: GuiObject, scale: UIScale, label: TextLabel?, amount: number, at: number, from: Vector2, bend: number, fadeAt: number? }
type Star = { object: ImageLabel, at: number, life: number, speed: number, angle: number, size: number }

local ZoneGoalFx = { Spec = SPEC }

-- Back, Out avec ce dépassement (1,70158 : celui de Roblox).
local function backOut(u: number, over: number): number
	local v = u - 1
	return 1 + (over + 1) * v * v * v + over * v * v
end

-- Un « + » à `age` s : taille, hauteur gagnée (px), part du vol (0 à 1, lissée), écart sur le côté (0 à 1).
function ZoneGoalFx.FlightPose(age: number): (number, number, number, number)
	local still = FLIGHT.PopTime + FLIGHT.SettleTime + FLIGHT.Hold
	local rise = FLIGHT.Rise * math.min(1, age / still)
	if age < FLIGHT.PopTime then
		return FLIGHT.PopPeak * backOut(age / FLIGHT.PopTime, FLIGHT.PopOver), rise, 0, 0
	elseif age < FLIGHT.PopTime + FLIGHT.SettleTime then
		return FLIGHT.PopPeak + (1 - FLIGHT.PopPeak) * (age - FLIGHT.PopTime) / FLIGHT.SettleTime, rise, 0, 0
	elseif age < still then
		return 1, rise, 0, 0
	end
	local u = math.min(1, (age - still) / FLIGHT.FlyTime)
	return 1 + (FLIGHT.EndScale - 1) * u * u, rise, u * u, math.sin(math.pi * u)
end

-- Une étoile à la part `u` de sa vie : distance parcourue (px), chute (px), taille (fois Star.Size), transparence.
function ZoneGoalFx.StarPose(u: number, speed: number, life: number): (number, number, number, number)
	local distance = speed * life * STAR.Reach * (1 - (1 - u) ^ STAR.Slow)
	return distance, STAR.Fall * u * u, STAR.From + (STAR.To - STAR.From) * u, 1 - math.min(1, 2 * (1 - u))
end

local function zRange(root: Instance, skip: { [Instance]: boolean }): (number, number)
	local low, high = math.huge, -math.huge
	local function walk(node: Instance)
		if skip[node] then
			return
		end
		if node:IsA("GuiObject") then
			low, high = math.min(low, node.ZIndex), math.max(high, node.ZIndex)
		end
		for _, child in node:GetChildren() do
			walk(child)
		end
	end
	walk(root)
	return low, high
end

function ZoneGoalFx.new(host: Host)
	local fx = { Spec = SPEC }
	local frame, screen = host.Frame, host.Screen
	local random = Random.new()

	local function part(name: string, class: string): any
		local found = frame:FindFirstChild(name, true)
		return if found and found:IsA(class) then found else nil
	end
	local plus: GuiObject? = part("GainFly", "GuiObject")
	local starModel: ImageLabel? = part("Star", "ImageLabel")
	local flash: GuiObject? = part("Flash", "GuiObject")
	local skip: { [Instance]: boolean } = {}
	for _, model in { plus, starModel, flash } :: { any } do
		if model then
			model.Visible = false
			skip[model] = true
		end
	end
	local lowest, highest = zRange(frame, skip) -- UI_HUD classe les ZIndex de tout l'écran

	local scale = Instance.new("UIScale")
	scale.Name = SCALE_NAME
	scale.Parent = frame

	local base = 1
	local connection: RBXScriptConnection? = nil
	local step: () -> ()
	local function wake()
		if connection == nil then
			connection = RunService.Heartbeat:Connect(function()
				step()
			end)
		end
	end

	---------------------------------------------------------------- le compte
	local owed, group, air = 0, 0, 0 -- accordé et pas encore sorti ; sorti et pas encore parti ; en vol
	local owedAt, leftAt = -math.huge, -math.huge
	local closing = false -- le « + » qui remplit la barre est parti
	local fullAt: number? = nil
	local value = host.Speed() -- nombre montré ; il va de rollFrom à rollTo
	local rollFrom, rollTo, rollAt = value, value, -math.huge
	local held: number?, release: (() -> ())? = nil, nil

	local function hold(number: number?)
		if number == held then
			return
		end
		local before = release
		held = number
		release = if number then host.Hold(number) else nil
		if before then
			before()
		end
	end

	function fx.View(): number
		local speed = host.Speed()
		local waiting = owed + group + air
		local shown = if waiting <= speed * 1e-9 then speed else math.max(0, speed - waiting)
		local need = if closing then host.Need() else nil
		return if need then math.min(shown, need * (1 - 1e-6)) else shown -- pleine à l'œil, pas encore atteinte
	end

	local function settle()
		value = host.Speed()
		rollFrom, rollTo, rollAt = value, value, -math.huge
		hold(nil)
	end

	---------------------------------------------------------------- les « + » en vol
	local flights: { Flight } = {}
	local free: { Flight } = {}
	local side = 1 -- une fois à droite, une fois à gauche
	local pushAt: number?, glintAt: number?, entryAt: number? = nil, nil, nil
	local partyAt: number?, flashAt: number? = nil, nil
	local stars: { Star } = {}
	local glint: ImageLabel? = nil

	local function copyPlus(model: GuiObject): Flight
		local object = model:Clone()
		object.Name = COPY
		object.AnchorPoint = Vector2.new(0.5, 0.5)
		object.Size = UDim2.fromOffset(
			model.Size.X.Scale * frame.Size.X.Offset + model.Size.X.Offset,
			model.Size.Y.Scale * frame.Size.Y.Offset + model.Size.Y.Offset
		)
		local low = zRange(object, {})
		local lift = math.max(0, highest + 1 - low) -- il passe devant le bandeau
		object.ZIndex += lift
		for _, descendant in object:GetDescendants() do
			if descendant:IsA("GuiObject") then
				descendant.ZIndex += lift
			end
		end
		local own = Instance.new("UIScale")
		own.Parent = object
		local label = object:FindFirstChild("Amount", true)
		object.Parent = screen
		return { object = object, scale = own, label = if label and label:IsA("TextLabel") then label else nil, amount = 0, at = 0, from = Vector2.zero, bend = 0 }
	end

	local function launch(now: number)
		local model = plus :: GuiObject
		local flight = table.remove(free) or copyPlus(model)
		side = -side
		local away = random:NextNumber(FLIGHT.NearX, FLIGHT.FarX) * side
		local start = host.Start() or Vector2.new(screen.AbsoluteSize.X / 2, screen.AbsoluteSize.Y / 2)
		flight.from = start + Vector2.new(away, random:NextNumber(-FLIGHT.SpreadY, FLIGHT.SpreadY)) * base
		flight.bend = random:NextNumber(0, FLIGHT.Bend) * side
		flight.amount, flight.at, flight.fadeAt = group, now, nil
		if flight.label then
			flight.label.Text = `+{Format.short(group)}`
		end
		flight.scale.Scale = 0
		flight.object.Visible = true
		air += group
		group = 0
		leftAt = now
		table.insert(flights, flight)
		local need = host.Need()
		if need and host.Speed() - owed >= need * (1 - 1e-9) then
			closing = true
		end
	end

	local function recycle(index: number)
		local flight = table.remove(flights, index) :: Flight
		flight.object.Visible = false
		flight.scale.Scale = 0 -- UI/HudMask peut rallumer Visible en rendant l'écran
		table.insert(free, flight)
	end

	-- Rend vrai si un « + » est arrivé.
	local function fly(now: number): boolean
		local landed = false
		local edge = host.Edge()
		for index = #flights, 1, -1 do
			local flight = flights[index]
			local age = (flight.fadeAt or now) - flight.at
			local size, rise, along, aside = ZoneGoalFx.FlightPose(math.max(0, age))
			if flight.fadeAt then
				local left = 1 - (now - flight.fadeAt) / FLIGHT.FadeTime
				if left <= 0 then
					recycle(index)
				else
					flight.scale.Scale = size * base * left
				end
			elseif along >= 1 then
				air -= flight.amount
				landed = true
				recycle(index)
			else
				local from = flight.from - Vector2.new(0, rise * base)
				local at = (if edge then from + (edge - from) * along else from) + Vector2.new(flight.bend * aside * base, 0)
				flight.object.Position = UDim2.fromOffset(at.X, at.Y)
				flight.scale.Scale = size * base
			end
		end
		return landed
	end

	local function flying(): number
		local count = 0
		for _, flight in flights do
			if flight.fadeAt == nil then
				count += 1
			end
		end
		return count
	end

	---------------------------------------------------------------- éclat, flash, étoiles
	local function dropStars()
		for _, star in stars do
			star.object:Destroy()
		end
		table.clear(stars)
	end

	local function hideFlash()
		flashAt = nil
		if flash then
			flash.Visible = false
			flash.BackgroundTransparency = 1
		end
	end

	local function hideGlint()
		glintAt = nil
		if glint then
			glint.Visible = false
			glint.ImageTransparency = 1
		end
	end

	local function middle(): Vector2
		return frame.AbsolutePosition + frame.AbsoluteSize / 2 - screen.AbsolutePosition
	end

	local function copyStar(model: ImageLabel, name: string, z: number): ImageLabel
		local copy = model:Clone()
		copy.Name = name
		copy.AnchorPoint = Vector2.new(0.5, 0.5)
		copy.ZIndex = z
		copy.Visible = true
		return copy
	end

	local function burst(now: number)
		dropStars()
		local model = starModel
		if model == nil then
			return
		end
		for _ = 1, if host.Weak() then STAR.CountWeak else STAR.Count do
			local object = copyStar(model, STAR_COPY, lowest - 1) -- derrière le bandeau
			object.ImageColor3 = STAR.Colors[random:NextInteger(1, #STAR.Colors)]
			table.insert(stars, {
				object = object,
				at = now,
				life = random:NextNumber(STAR.LifeMin, STAR.LifeMax),
				speed = random:NextNumber(STAR.SpeedMin, STAR.SpeedMax),
				angle = random:NextNumber(0, 2 * math.pi),
				size = STAR.Size * random:NextNumber(STAR.SizeMin, STAR.SizeMax),
			})
			object.Size = UDim2.fromOffset(0, 0)
			object.Parent = screen
		end
	end

	local function moveStars(now: number)
		local center = middle()
		for index = #stars, 1, -1 do
			local star = stars[index]
			local u = (now - star.at) / star.life
			if u >= 1 then
				star.object:Destroy()
				table.remove(stars, index)
				continue
			end
			local distance, fall, size, clear = ZoneGoalFx.StarPose(math.max(0, u), star.speed, star.life)
			local x = math.cos(star.angle) * (STAR.StartX + distance)
			local y = math.sin(star.angle) * (STAR.StartY + distance * STAR.Flat) + fall
			star.object.Position = UDim2.fromOffset(center.X + x * base, center.Y + y * base)
			star.object.Size = UDim2.fromOffset(star.size * size * base, star.size * size * base)
			star.object.ImageTransparency = clear
		end
	end

	local function moveGlint(now: number)
		local since = glintAt
		if since == nil then
			return
		end
		local u = (now - since) / SPEC.Glint.Time
		local edge, model = host.Edge(), starModel
		if u >= 1 or edge == nil or model == nil then
			hideGlint()
			return
		end
		if glint == nil then
			local made = copyStar(model, GLINT_COPY, highest + 1)
			made.ImageColor3 = SPEC.Glint.Color
			made.Parent = screen
			glint = made
		end
		local object = glint :: ImageLabel
		object.Visible = true
		object.Position = UDim2.fromOffset(edge.X, edge.Y)
		object.Size = UDim2.fromOffset(SPEC.Glint.Size * base, SPEC.Glint.Size * base)
		object.ImageTransparency = u
	end

	---------------------------------------------------------------- la boucle
	local function factor(now: number): number
		local result = 1
		if entryAt then
			local u = (now - entryAt) / ENTRY.Time
			if u >= 1 then
				entryAt = nil
			else
				result *= math.max(LEAST, backOut(math.max(0, u), ENTRY.Over))
			end
		end
		if partyAt then
			local t = math.max(0, now - partyAt)
			result *= if t < PARTY.PeakTime
				then 1 + (PARTY.Peak - 1) * math.sin(math.pi * t / PARTY.PeakTime)
				else 1 + PARTY.Breath * math.sin(2 * math.pi * (t - PARTY.PeakTime) / PARTY.BreathTime)
		end
		if pushAt then
			local u = (now - pushAt) / PUSH.Time
			if u >= 1 then
				pushAt = nil
			else
				result *= 1 + (PUSH.Peak - 1) * math.sin(math.pi * u)
			end
		end
		return result
	end

	step = function()
		local now = os.clock()
		local speed = host.Speed()
		if owed > 0 and now - owedAt > SPEC.Stale then
			owed = 0 -- rythme coupé en route
		end
		if group > 0 and now - leftAt >= 1 / FLIGHT.PerSecond - 1e-3 then
			launch(now)
		end
		if fly(now) then
			pushAt = pushAt or now -- plusieurs arrivées : une seule poussée
			glintAt = now
			if flying() == 0 then
				air = 0
				if closing then
					fullAt = now + PARTY.Delay
				end
			end
		end
		if fullAt and now >= fullAt then
			fullAt, closing = nil, false
			owed, group, air = 0, 0, 0
			host.Full()
		end
		-- Nombre, remplissage et compteur Speed ensemble.
		local goal = fx.View()
		if goal ~= rollTo then
			rollFrom, rollTo, rollAt = value, goal, now
		end
		local u = math.min(1, (now - rollAt) / SPEC.FillTime)
		local shown = if u >= 1 then rollTo else rollFrom + (rollTo - rollFrom) * u
		if shown ~= value then
			value = shown
			host.Write(value)
		end
		if held or owed + group + air > 0 then -- sinon le compteur est déjà à la vitesse du serveur
			hold(if value == speed then nil else value)
		end

		scale.Scale = base * factor(now)
		if flashAt and flash then
			local left = (now - flashAt) / PARTY.FlashTime
			if left >= 1 then
				hideFlash()
			else
				flash.BackgroundTransparency = math.max(0, left)
			end
		end
		moveStars(now)
		moveGlint(now)
		if #flights == 0 and #stars == 0 and owed + group + air == 0 and value == rollTo and not (pushAt or glintAt or entryAt or partyAt or flashAt or fullAt) then
			local current = connection
			connection = nil
			if current then
				current:Disconnect()
			end
		end
	end

	---------------------------------------------------------------- pour TreadmillGoalController
	function fx.Credit(amount: number)
		if plus == nil or not (amount > 0 and amount < math.huge) then
			return
		end
		owed += amount
		owedAt = os.clock()
		hold(value)
		wake()
	end

	function fx.Take(amount: number): boolean
		if plus == nil or closing or not (amount > 0) or amount > owed + amount * 1e-6 then
			return false
		end
		owed = math.max(0, owed - amount)
		group += amount
		owedAt = os.clock()
		wake()
		return true
	end

	function fx.Skip(amount: number)
		if owed > 0 and not closing then
			owed = math.max(0, owed - amount)
			wake()
		end
	end

	function fx.Look(shown: boolean): number
		if not shown or host.Calm() then
			if owed + group + air == 0 then
				settle()
			end
		elseif connection == nil and fx.View() ~= value then
			wake() -- trail, récompense : la barre avance sans « + »
		end
		return value
	end

	function fx.SetBase(k: number)
		if k ~= base then
			base = k
			if connection == nil then
				scale.Scale = k
			else
				scale.Scale = k * factor(os.clock())
			end
		end
	end

	function fx.Factor(): number
		return scale.Scale / base
	end

	function fx.Enter()
		partyAt = nil
		if host.Calm() then
			entryAt = nil
			scale.Scale = base
			return
		end
		entryAt = os.clock()
		scale.Scale = base * LEAST
		wake()
	end

	function fx.Party()
		entryAt, pushAt = nil, nil
		hideGlint()
		if host.Calm() then
			scale.Scale = base
			return
		end
		local now = os.clock()
		partyAt, flashAt = now, now
		if flash then
			flash.BackgroundTransparency = 0
			flash.Visible = true
		end
		burst(now)
		moveStars(now)
		wake()
	end

	function fx.Busy(): boolean
		return closing or group > 0 or flying() > 0
	end

	function fx.Cancel()
		local now = os.clock()
		for _, flight in flights do
			flight.fadeAt = flight.fadeAt or now
			flight.amount = 0
		end
		local rest = group
		owed, group, air = 0, 0, 0
		closing, fullAt = false, nil
		pushAt, entryAt, partyAt = nil, nil, nil
		hideFlash()
		hideGlint()
		dropStars()
		scale.Scale = base
		settle()
		if rest > 0 then
			host.Rest(rest)
		end
	end

	function fx.Destroy()
		if connection then
			connection:Disconnect()
			connection = nil
		end
		owed, group, air = 0, 0, 0
		closing, fullAt = false, nil
		for _, list in { flights, free } do
			for _, flight in list do
				flight.object:Destroy()
			end
			table.clear(list)
		end
		dropStars()
		if glint then
			glint:Destroy()
			glint = nil
		end
		hold(nil)
	end

	return fx
end

return ZoneGoalFx

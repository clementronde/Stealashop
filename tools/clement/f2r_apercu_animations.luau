--!nonstrict
-- f2r_apercu_animations.luau : aperçu des animations d'un écran fait par l'outil Figma -> Roblox (tools/clement/figma2roblox),
-- le temps d'une capture ou d'une vidéo, EN EDIT SEULEMENT. Il joue ce que décrivent les attributs posés par le convertisseur
-- (jamais de script dans l'UI : ce script-ci vit dans la barre de commande, rien n'est laissé dans l'écran) :
--   FigmaSpin + SpinSpeed   rotation continue, degrés par seconde (Rays)
--   Gleam = "Loop"          reflet : une bande blanche penchée passe sur l'élément, 3 s de passage, 2 s de pause
--   Idle = "Wiggle"         toutes les 4 s, balancement amorti de ± 12 degrés en 0,8 s (décalé de 0,7 s par élément)
--   UIAnim = "Twinkle"      scintillement : taille et opacité qui respirent, UIAnimPeriod secondes (demande nouvelle à Cantin)
-- Mêmes valeurs que Config/UiMotion.AttrFx (UiAttrFx, FramewispFx) : l'aperçu montre ce que le jeu fera.
-- À la fin (DURATION s) ou si le script échoue : tout est remis (Rotation, opacités), les calques temporaires _AP_* détruits.
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST ; l'écran doit être affiché (Enabled = true,
-- par exemple la copie _PHONE_CLAUDE faite pour la capture). Ne modifie rien d'autre, ne sauvegarde pas la place.
local SCREEN = "UI_Rewards_F2R" -- nom de l'écran (ou de sa copie _PHONE_CLAUDE) dans StarterGui
local DURATION = 8 -- secondes d'animation avant l'arrêt automatique (une capture toutes les 0,5 s se règle autour)
local FREEZE_AT = nil -- nombre (secondes) : fige l'animation à cet instant au lieu de la jouer (une capture nette) ; nil = joue

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
assert(RunService:IsEdit(), "f2r_apercu_animations : à lancer en Edit, pas en Play.")
assert(game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID, `place {game.PlaceId} refusée (DEV ou LAB seulement).`)

local gui = StarterGui:FindFirstChild(SCREEN)
assert(gui, `{SCREEN} introuvable dans StarterGui.`)

-- Valeurs de Config/UiMotion.AttrFx
local GLEAM = { Pass = 3, Pause = 2, Width = 0.22, Peak = 0.45, Rotation = 15 }
local WIGGLE = { Angle = 12, Time = 0.8, Every = 4, Stagger = 0.7, Shakes = 3 }

local restore = {} -- fonctions qui remettent l'état de départ
local made = {} -- calques temporaires
local steps = {} -- fonctions(t)

local function remember(inst, prop)
	local value = inst[prop]
	table.insert(restore, function()
		if inst.Parent then
			inst[prop] = value
		end
	end)
	return value
end

local index = 0
for _, obj in gui:GetDescendants() do
	if obj:IsA("GuiObject") then
		local spin = obj:GetAttribute("FigmaSpin")
		if spin ~= nil and spin ~= false and spin ~= 0 then
			local speed = obj:GetAttribute("SpinSpeed")
			speed = if type(speed) == "number" then speed else 120
			local base = remember(obj, "Rotation")
			table.insert(steps, function(t)
				obj.Rotation = base + speed * t
			end)
		end
		local gleam = obj:GetAttribute("Gleam")
		if gleam == "Loop" and not obj:IsA("TextLabel") and not obj:IsA("TextButton") then
			index += 1
			local offsetT = (index * 0.9) % (GLEAM.Pass + GLEAM.Pause) -- chaque élément à son moment
			local layer = Instance.new("Frame")
			layer.Name = "_AP_Gleam"
			layer.Size = UDim2.fromScale(1, 1)
			layer.BackgroundColor3 = Color3.new(1, 1, 1)
			layer.BorderSizePixel = 0
			layer.ZIndex = obj.ZIndex + 50
			layer.Active = false
			local corner = obj:FindFirstChildWhichIsA("UICorner")
			if corner then
				corner:Clone().Parent = layer
			end
			local grad = Instance.new("UIGradient")
			grad.Rotation = GLEAM.Rotation
			local c, w = 0.5, GLEAM.Width / 2
			grad.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(c - w, 1),
				NumberSequenceKeypoint.new(c, 1 - GLEAM.Peak),
				NumberSequenceKeypoint.new(c + w, 1),
				NumberSequenceKeypoint.new(1, 1),
			})
			grad.Offset = Vector2.new(-1.2, 0)
			grad.Parent = layer
			layer.Parent = obj
			table.insert(made, layer)
			table.insert(steps, function(t)
				local phase = (t + offsetT) % (GLEAM.Pass + GLEAM.Pause)
				local k = math.clamp(phase / GLEAM.Pass, 0, 1)
				grad.Offset = Vector2.new(-1.2 + 2.4 * k, 0) -- bande qui traverse (Sine)
			end)
		end
		if obj:GetAttribute("Idle") == "Wiggle" then
			index += 1
			local first = WIGGLE.Every + (index % 4) * WIGGLE.Stagger
			local base = remember(obj, "Rotation")
			table.insert(steps, function(t)
				local phase = (t - first) % WIGGLE.Every
				if t >= first and phase < WIGGLE.Time then
					local k = phase / WIGGLE.Time
					obj.Rotation = base + WIGGLE.Angle * (1 - k) * math.sin(k * math.pi * 2 * WIGGLE.Shakes)
				else
					obj.Rotation = base
				end
			end)
		end
		if obj:GetAttribute("UIAnim") == "Twinkle" then
			index += 1
			local period = obj:GetAttribute("UIAnimPeriod")
			period = if type(period) == "number" and period > 0 then period else 1.6
			local scale = Instance.new("UIScale")
			scale.Name = "_AP_Scale"
			scale.Parent = obj
			table.insert(made, scale)
			local prop = if obj:IsA("ImageLabel") then "ImageTransparency" else "BackgroundTransparency"
			local base = remember(obj, prop)
			local shift = index * 0.37
			table.insert(steps, function(t)
				local s = 0.5 + 0.5 * math.sin((t / period + shift) * math.pi * 2)
				scale.Scale = 0.55 + 0.6 * s
				obj[prop] = base + (1 - s) * 0.6 * (1 - base)
			end)
		end
	end
end

local conn
local finished = false
local function stop()
	if finished then
		return
	end
	finished = true
	if conn then
		conn:Disconnect()
	end
	for _, undo in restore do
		pcall(undo)
	end
	for _, inst in made do
		pcall(function()
			inst:Destroy()
		end)
	end
	print(`[F2R aperçu] arrêté : état de départ remis, {#made} calques temporaires détruits.`)
end

local function apply(t)
	for _, step in steps do
		step(t)
	end
end

print(`[F2R aperçu] {#steps} animations sur {SCREEN}, {DURATION} s.`)
if FREEZE_AT then
	apply(FREEZE_AT) -- une image figée à FREEZE_AT s ; DURATION s pour la capture, puis tout est remis
	task.delay(DURATION, stop)
else
	local t0 = os.clock()
	conn = RunService.Heartbeat:Connect(function()
		local ok, err = pcall(apply, os.clock() - t0)
		if not ok then
			warn(`[F2R aperçu] erreur : {err}`)
			stop()
		end
	end)
	task.delay(DURATION, stop)
end

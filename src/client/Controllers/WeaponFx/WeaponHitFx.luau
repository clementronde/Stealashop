--!strict
-- WeaponHitFx (client, 23/12, L-993, L-1016 ; Features.WeaponHitFx / WeaponHitFxDev) : au moment où une arme touche une
-- vitre, la matière de l'arme jaillit de son bout (lave, étincelles, glace, piquants…), à la place des paillettes et du petit
-- nuage communs (Clément, 23/12, L-1016) ; creux, bouts de verre, éclair, son et secousse restent.
-- Référence de rendu, reprise telle quelle : docs/claude/notes/2026-12-23_valide_matin/effets_armes.md (Clément).
--
-- Un modèle par arme, ReplicatedStorage/Assets/FX/FX_Hit_<ToolId>, sans script, tout éteint ; une arme sans modèle ne joue
-- rien de plus, une arme ajoutée plus tard marche sans toucher au code. Lus sur le modèle :
--   Contact (attribut Vector3)  l'endroit de l'arme qui touche, dans le repère de sa Handle ;
--   Duration (attribut)         s, temps laissé aux particules quand l'arme quitte la main ;
--   ParticleEmitter             EmitCount, EmitCountLow, Delay ; OnGlass = collé à la vitre, effacé quand elle casse ;
--   PointLight                  Peak, Time, Flicker ;
--   Swing (Attachment)          accroché à la Handle, allumé pendant le geste de son propre joueur ;
--   Ground (pièce)              zone où les étincelles rebondissent, descendue sur le sol.
-- Une copie locale par joueur, retirée quand l'arme quitte sa main, à sa mort et à son départ ; VISUAL EFFECTS sur OFF :
-- rien, et tout s'arrête. Aucun travail par image.
--
-- Appelé par ShatterController seulement (le coup, son moment et ses refus sont les siens) :
--   WeaponHitFx.Start()                          une fois : précharge les images, branche les nettoyages
--   WeaponHitFx.Held(who) -> Tool?               l'arme de casse en main d'un joueur vivant
--   WeaponHitFx.Swing(on)                        geste du joueur local : gouttes allumées ou coupées
--   WeaponHitFx.Hit(hitter, held, windowId, origin, outward, groundY, low) -> boolean   à l'impact ; `held` : l'arme de ce
--                                                coup, pour le joueur local (elle a quitté sa main depuis : rien) ; true :
--                                                des particules partent, l'appelant ne joue ni paillettes ni nuage
--   WeaponHitFx.Break(windowId)                  la vitre casse

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local Settings = require(Shared:WaitForChild("Config"):WaitForChild("Settings"))

local FULL_EVERY = 0.35 -- Clément : clics plus rapprochés, version légère sans lumière (jamais plus de 3 éclairs par seconde)
local CONTACT_REACH = 6 -- Clément : bout de l'arme plus loin que ça du coup (pose en retard), l'effet part du point du coup
local GROUND_GAP = 0.02 -- Clément : hauteur de Ground au-dessus du sol
local FALLBACK_DURATION = 1.5 -- V0 : modèle sans attribut Duration
local MODEL_PREFIX = "FX_Hit_"
local IMAGE_PREFIX = "FX_Hit" -- Decals des images (FX_HitSpark, FX_HitMolten…)
local FOLDER_NAME = "_WeaponHitFX" -- dossier local du Workspace

local player = Players.LocalPlayer

type Entry = {
	Tool: Tool,
	Fx: any, -- copie du modèle ; nil : arme sans modèle
	Swing: any, -- Attachment accroché à la Handle ; nil : pas de gouttes
	Connections: { RBXScriptConnection },
}

local WeaponHitFx = {}

local entries: { [Player]: Entry } = {}
local copies: { [Instance]: string } = {} -- copie encore là → vitre de son dernier coup
local lastFull = -math.huge -- dernier effet complet du joueur local (gardé d'une arme à l'autre)
local folder: Folder? = nil

local function on(): boolean
	return LiveFeatures.On("WeaponHitFx")
end

local function fxAssets(): Instance?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	return if assets then assets:FindFirstChild("FX") else nil
end

local function fxFolder(): Folder
	local current = folder
	if current and current.Parent then
		return current
	end
	local created = Instance.new("Folder")
	created.Name = FOLDER_NAME
	created.Parent = Workspace
	folder = created
	return created
end

local function destroyCopy(fx: Instance)
	copies[fx] = nil
	fx:Destroy()
end

-- L'arme n'est plus en main : les gouttes partent avec elle, les particules déjà en l'air finissent (sauf `now`).
local function drop(who: Player, now: boolean?)
	local entry = entries[who]
	if entry == nil then
		return
	end
	entries[who] = nil
	for _, connection in entry.Connections do
		connection:Disconnect()
	end
	if entry.Swing then
		entry.Swing:Destroy()
	end
	local fx = entry.Fx
	if fx == nil then
		return
	end
	local duration = fx:GetAttribute("Duration")
	if now then
		destroyCopy(fx)
	else
		task.delay(if type(duration) == "number" then duration else FALLBACK_DURATION, destroyCopy, fx)
	end
end

function WeaponHitFx.Held(who: Player?): Tool?
	local character = if who then who.Character else nil
	local tool = if character then character:FindFirstChildWhichIsA("Tool") else nil
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if tool == nil or humanoid == nil or humanoid.Health <= 0 or type(tool:GetAttribute("ToolId")) ~= "string" then
		return nil
	end
	return tool
end

local function entryOf(who: Player, tool: Tool, handle: BasePart): Entry
	local current = entries[who]
	if current and current.Tool == tool then
		return current
	end
	drop(who)
	local character = tool.Parent :: Instance
	local assets = fxAssets()
	local source = if assets then assets:FindFirstChild(MODEL_PREFIX .. tostring(tool:GetAttribute("ToolId"))) else nil
	local fx: any = if source and source:IsA("Model") then source:Clone() else nil
	local swing: any = if fx then fx:FindFirstChild("Swing", true) else nil
	local entry: Entry = { Tool = tool, Fx = fx, Swing = swing, Connections = {} }
	entries[who] = entry
	if fx then
		copies[fx] = ""
		fx.Parent = fxFolder()
	end
	if swing then
		swing.Parent = handle
		swing.Position = fx:GetAttribute("Contact") or Vector3.zero
	end
	table.insert(entry.Connections, tool.AncestryChanged:Connect(function()
		if entries[who] == entry and tool.Parent ~= character then
			drop(who)
		end
	end))
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		table.insert(entry.Connections, humanoid.Died:Connect(function()
			if entries[who] == entry then
				drop(who)
			end
		end))
	end
	return entry
end

-- L'effet d'un joueur, prêt à jouer ; nil : coupé, rien en main ou arme sans modèle.
local function ready(who: Player?): (Entry?, BasePart?)
	local tool = WeaponHitFx.Held(who)
	local handle = if tool then tool:FindFirstChild("Handle") else nil
	if who == nil or tool == nil or handle == nil or not handle:IsA("BasePart") or not on() or Settings.VfxReduced(player) then
		return nil, nil
	end
	local entry = entryOf(who, tool, handle)
	if entry.Fx == nil then
		return nil, nil
	end
	return entry, handle
end

function WeaponHitFx.Swing(lit: boolean)
	-- Couper : la copie d'avant, même si l'arme a changé entre-temps.
	local entry = if lit then (ready(player)) else entries[player]
	if entry == nil or entry.Swing == nil then
		return
	end
	for _, emitter in entry.Swing:GetChildren() do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = lit
		end
	end
end

function WeaponHitFx.Hit(hitter: Player?, held: Tool?, windowId: string, origin: Vector3, outward: Vector3, groundY: number, low: boolean): boolean
	if hitter == player and (held == nil or held ~= WeaponHitFx.Held(player)) then
		return false -- arme rangée ou changée pendant le geste, ou mort : ce coup n'est pas parti (HitController)
	end
	local entry, handle = ready(hitter)
	if entry == nil or handle == nil then
		return false
	end
	local fx = entry.Fx
	local offset = fx:GetAttribute("Contact")
	local contact = if typeof(offset) == "Vector3" then handle.CFrame * offset else origin
	if (contact - origin).Magnitude > CONTACT_REACH then
		contact = origin
	end
	local point = contact - outward * (contact - origin):Dot(outward) -- ramené devant la vitre
	fx:PivotTo(CFrame.lookAt(point, point - outward)) -- X à droite du joueur, Y en haut, Z vers lui
	local ground = fx:FindFirstChild("Ground")
	if ground then
		ground.CFrame += Vector3.new(0, groundY + GROUND_GAP - ground.Position.Y, 0)
	end
	local now = os.clock()
	local few = low or hitter ~= player or now - lastFull < FULL_EVERY
	if not few then
		lastFull = now
	end
	copies[fx] = windowId
	local played = false
	for _, item: any in fx:GetDescendants() do
		if item:IsA("ParticleEmitter") then
			local count = item:GetAttribute(if few then "EmitCountLow" else "EmitCount")
			local delay = item:GetAttribute("Delay")
			played = played or (type(count) == "number" and count > 0)
			if count and delay then
				task.delay(delay, function()
					if copies[fx] then
						item:Emit(count)
					end
				end)
			elseif count then
				item:Emit(count)
			end
		elseif item:IsA("PointLight") and not few and item:GetAttribute("Peak") then
			item.Brightness, item.Enabled = item:GetAttribute("Peak"), true
			local style = if item:GetAttribute("Flicker") then Enum.EasingStyle.Bounce else Enum.EasingStyle.Quad
			TweenService:Create(item, TweenInfo.new(item:GetAttribute("Time"), style), { Brightness = 0 }):Play()
		end
	end
	return played
end

function WeaponHitFx.Break(windowId: string)
	for fx, struck in copies do
		if struck == windowId then
			for _, item: any in fx:GetDescendants() do
				if item:GetAttribute("OnGlass") then
					item:Clear()
				end
			end
		end
	end
end

-- Les images une fois en mémoire : sinon le premier coup de chaque arme peut être vide (note de Clément).
local function preload()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	local assets = fxAssets()
	local images: { Instance } = {}
	local children: { Instance } = if assets then assets:GetChildren() else {}
	for _, child in children do
		if child:IsA("Decal") and string.sub(child.Name, 1, #IMAGE_PREFIX) == IMAGE_PREFIX then
			table.insert(images, child)
		end
	end
	if #images > 0 then
		game:GetService("ContentProvider"):PreloadAsync(images)
	end
end

function WeaponHitFx.Start()
	Players.PlayerRemoving:Connect(function(who: Player)
		drop(who)
	end)
	player:GetAttributeChangedSignal(Settings.VfxAttribute):Connect(function()
		if Settings.VfxReduced(player) then
			for who in table.clone(entries) do
				drop(who, true)
			end
			for fx in table.clone(copies) do
				destroyCopy(fx)
			end
		end
	end)
	if on() then
		task.spawn(pcall, preload)
	end
end

return WeaponHitFx

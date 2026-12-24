--!strict
-- TreadmillFxController (client, visuel seulement ; liaison L-093 question 3, L-097 point 2) : anime
-- les tapis de course PLOT_Treadmill_<Variante> que MachineVariantService pose dans les boutiques,
-- pendant qu'un joueur y court. Ce que bouge chaque variante : notes/boutique-joueur-MOD-015-016.md
-- (valeurs « en course »), réglages dans Config/TreadmillFX.
--
-- Qui court, sur quel tapis : un joueur dont l'attribut TrainingMachine vaut "Treadmill" (posé par
-- TrainingService) court sur le tapis (tag Treadmill) de sa parcelle (tag PlayerPlot dont
-- OwnerUserId = son UserId) : seul le propriétaire s'entraîne sur le tapis de sa parcelle. Tous les
-- coureurs visibles sont animés chez chaque client, pas seulement le joueur local.
--
-- Pendant la course (sinon tout est immobile, aux valeurs de Clément) :
--   - tous les tapis : Belt/BeltTexture défile (OffsetStudsV, Config BeltSpeed ; Candy en sens inverse) ;
--   - Gold : RunBurst allumé, GoldFX.Halo1 à 4 tournent, WingFX.WingLight et GoldGlow pulsent ;
--   - CashRegister : RunBurst et RunBurstCoins allumés, Bills.Rate et Stream.TextureSpeed de course,
--     RegisterLight et GlowMint pulsent ;
--   - Police : gyrophares (cycle rouge-rouge puis bleu-bleu : SirenRed/SirenBlue, Light_red/blue,
--     Emit des FlareR/FlareB), Sweep_red et Sweep_blue tournent, RunStreak allumé, RunTrail copié sur le
--     HumanoidRootPart du coureur ;
--   - LaserVault : alarme (AlarmGlow, Alarm*.Light, Emit des Alarm*.Flash), lasers qui scintillent,
--     ScanGate qui monte et descend, CamScan1-2 qui balaient, RunCoins allumé ;
--   - Ice : RunBurst, BeltArrows, CrystalGlow et CrownLight pulsent, FrostRing tourne ;
--   - Toxic : ToxicGoo, GooLight, BeltArrows et lanternes, RunSplash allumé, RunTrail copié ;
--   - Candy : Peppermint et PeppermintSwirl tournent, CandyGlow, SprinkleArch.Light, BeltArrows pulsent,
--     un Popper au hasard éclate, RunPops et RunPuff allumés, RunTrail copié ;
--   - Fire : RunBurst, braseros qui vacillent, EmberGlow ;
--   - Void : RunBurst allumé (sous Belt/RunBurstPoint, VoidFX ou ailleurs ; VoidFX tourne seul) ;
--   - Casino (L-539) : RunBurst allumé, CasinoReelLeft, CasinoReelCenter et CasinoReelRight tournent d'un bloc autour
--     de l'axe X de leur pivot, CasinoLever s'abaisse puis remonte avec un rebond à chaque hausse de l'attribut Speed
--     du coureur, Casino_glow_gold pulse (Config/TreadmillFX.Casino) ;
--   - tapis du 23/12 et suivants (L-1016, Features.TreadmillNewModels) : rien par tapis ici, tout est lu sur le modèle, dans un
--     dossier qui contient RunBurst, et dans les attributs Run… de ses pièces (fromAttributes, code de Clément tel quel) ;
--   - Base, Silver (et toute variante inconnue) : la bande seule.
-- Au repos (L-106 point 7) : la bande des tapis sans coureur, à moins de ActiveDistance, défile à
-- IdleBeltSpeed (3 studs/s) ; seuls les rouleaux du Casino tournent aussi, à Casino.IdleReelSpeed (pas à
-- VISUAL EFFECTS OFF ; laissés où ils s'arrêtent). IsIdling(model) pour les bancs.
-- La variante se reconnaît à son dossier d'effets (GoldFX, PoliceFX…), le Casino à l'un de ses groupes (Casino,
-- rouleaux, levier) : le modèle posé s'appelle toujours « Treadmill ». Une pièce absente est sautée, sans erreur.
--
-- VISUAL EFFECTS sur OFF (VfxEnabled = false, Config/Settings) : la bande défile seule, tout le reste
-- est coupé (gyrophares, gerbes, trails, lumières).
--
-- Propreté : chaque propriété touchée est notée avec sa valeur d'origine et rendue à l'arrêt (fin de
-- la course, tapis remplacé par MachineVariantService ou sorti de Workspace, coureur parti, tapis trop
-- loin, bascule VISUAL EFFECTS) ; les copies de trail sont détruites. Aucun script dans les modèles.
--
-- Performance : un seul Heartbeat. Seuls les tapis avec coureur et à moins de ActiveDistance de la
-- caméra sont animés ; un tapis immobile ne coûte rien à chaque image. Le contrôle « qui court où »
-- se fait toutes les CheckInterval s et à chaque changement (attribut, tag, joueur). Avec le streaming,
-- une pièce qui arrive pendant la course fait repartir le tapis au contrôle suivant.
--
-- Audit copie conforme 15/12 (Features.ProtoFidelityWorld / …Dev, lu à chaque départ de course ; L-460 point 2 ;
-- tools/clement/tapis_gold_proto.luau) : sur le Gold, les attributs de course posés par Clément sont lus sur tout le
-- tapis : RunOnly = true (émetteur, lumière, Beam, Trail allumés en course), RunRate (Rate d'un émetteur en course),
-- StepEmit (Emit(StepEmit) à chaque apparition du gain : à chaque hausse de l'attribut Speed du coureur, autant
-- d'apparitions que les pops du tapis, TreadmillRhythm.Rate ou GainPops.PerSecond, réparties sur leur Period).
-- Coupé : comme avant.
--
-- API (pour les bancs) : TreadmillFxController.IsAnimating(model) -> boolean,
-- TreadmillFxController.ActiveCount() -> number.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local FX = require(Config:WaitForChild("TreadmillFX")) :: any
local Settings = require(Config:WaitForChild("Settings")) :: any
local PerfLite = require(Shared:WaitForChild("PerfLite")) -- Cantin 18/12 (MobilePerfLite)
local IDLE_VIEW_RADIUS = 20 -- V0 : studs autour du pivot d'un tapis (bande et rouleaux)
local RUN_VIEW_RADIUS = IDLE_VIEW_RADIUS -- même marge en course (L-1016)
local NEW_MODELS = "TreadmillNewModels" -- Features (L-1016)

-- Audit copie conforme 15/12 : modules chargés s'ils sont là (bancs à liste de modules fixe) ; absents : coupé, comme avant.
local function optionalModule(parent: Instance, name: string): any
	local module = parent:FindFirstChild(name)
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return nil
end
local FeaturesCfg: any = optionalModule(Config, "Features") or {}
local ProductIdsCfg: any = optionalModule(Config, "ProductIds") or {}
local LiveFeatures: any = optionalModule(Shared, "LiveFeatures")
local TreadmillRhythm: any = optionalModule(Shared, "TreadmillRhythm")

-- Contrat (10.4) et attributs posés par le serveur.
local TREADMILL_TAG = "Treadmill"
local PLOT_TAG = "PlayerPlot"
local OWNER_ATTRIBUTE = "OwnerUserId"
local MACHINE_ATTRIBUTE = "TrainingMachine"
local MACHINE_TREADMILL = "Treadmill"

type Step = (dt: number, t: number) -> ()
type Anim = {
	model: Instance,
	runner: Player,
	t: number,
	steps: { Step },
	saved: { { inst: Instance, prop: string, value: any } },
	savedKeys: { [Instance]: { [string]: boolean } },
	created: { Instance },
	conns: { RBXScriptConnection },
	dirty: boolean,
	center: Vector3?, -- L-1016 : tapis animé par ses attributs ; rien n'est écrit tant qu'il est hors du champ (PerfLite)
}

local TreadmillFxController = {}

-- L-539 : groupe qui tourne d'un bloc (rouleau, levier du Casino) : son pivot et la place de chaque pièce dans son repère.
type Group = { pivot: CFrame, parts: { { part: BasePart, rel: CFrame } } }
type IdleReel = { group: Group, angle: number }

local localPlayer = Players.LocalPlayer
local anims: { [Instance]: Anim } = {}
-- Tapis au repos (L-106 point 7) ; L-539 : texture absente possible quand seuls des rouleaux tournent.
local idles: { [Instance]: { texture: Texture?, direction: number, reels: { IdleReel } } } = {}
local activeCount = 0
local random = Random.new()
local refreshQueued = false

-- Outils --------------------------------------------------------------------------------------------

local function find(root: Instance, path: string): Instance?
	local current: Instance? = root
	for name in string.gmatch(path, "[^/]+") do
		if current == nil then
			return nil
		end
		current = (current :: Instance):FindFirstChild(name)
	end
	return current
end

local function save(anim: Anim, inst: Instance, prop: string)
	local keys = anim.savedKeys[inst]
	if keys == nil then
		keys = {}
		anim.savedKeys[inst] = keys
	end
	if not (keys :: { [string]: boolean })[prop] then
		(keys :: { [string]: boolean })[prop] = true
		table.insert(anim.saved, { inst = inst, prop = prop, value = (inst :: any)[prop] })
	end
end

local function set(anim: Anim, inst: Instance, prop: string, value: any)
	save(anim, inst, prop);
	(inst :: any)[prop] = value
end

local function pulse(omega: number, t: number): number
	return 0.5 + 0.5 * math.sin(omega * t)
end

local function addStep(anim: Anim, step: Step)
	table.insert(anim.steps, step)
end

-- Allume un émetteur éteint (Enabled = false) pendant la course.
local function emitterOn(anim: Anim, inst: Instance?)
	if inst ~= nil and inst:IsA("ParticleEmitter") then
		set(anim, inst, "Enabled", true)
	end
end

local function emit(inst: Instance?, count: number)
	if inst ~= nil and inst:IsA("ParticleEmitter") then
		inst:Emit(count)
	end
end

-- Lumière (PointLight, SpotLight, SurfaceLight) : luminosité calculée à chaque image.
local function lightStep(anim: Anim, inst: Instance?, value: (t: number) -> number)
	if inst ~= nil and inst:IsA("Light") then
		local light = inst :: Light
		save(anim, light, "Brightness")
		addStep(anim, function(_dt: number, t: number)
			light.Brightness = value(t)
		end)
	end
end

local function lightPulse(anim: Anim, inst: Instance?, spec: any)
	lightStep(anim, inst, function(t: number): number
		return spec.Min + (spec.Max - spec.Min) * pulse(spec.Omega, t)
	end)
end

-- Pièce dont la couleur va de sa couleur d'origine vers `to`, de amount(t) (0 à 1).
local function colorStep(anim: Anim, inst: Instance?, to: Color3, amount: (t: number) -> number)
	if inst ~= nil and inst:IsA("BasePart") then
		local part = inst :: BasePart
		save(anim, part, "Color")
		local from = part.Color
		addStep(anim, function(_dt: number, t: number)
			part.Color = from:Lerp(to, math.clamp(amount(t), 0, 1))
		end)
	end
end

-- Pièce qui tourne autour de l'axe Y du monde, sur place.
local function spinY(anim: Anim, inst: Instance?, speed: number)
	if inst ~= nil and inst:IsA("BasePart") then
		local part = inst :: BasePart
		save(anim, part, "CFrame")
		local base = part.CFrame
		addStep(anim, function(_dt: number, t: number)
			part.CFrame = CFrame.new(base.Position) * CFrame.Angles(0, speed * t, 0) * base.Rotation
		end)
	end
end

-- L-539 : `inst` (Model ou pièce) et ses pièces, à faire tourner d'un bloc autour de son pivot ; nil sans pièce.
-- Avec `anim`, chaque CFrame est notée pour être rendue à l'arrêt.
local function groupOf(anim: Anim?, inst: Instance?): Group?
	if inst == nil or not (inst:IsA("Model") or inst:IsA("BasePart")) then
		return nil
	end
	local pivot = (inst :: any):GetPivot() :: CFrame
	local parts = {}
	local list = inst:GetDescendants()
	table.insert(list, 1, inst)
	for _, item in list do
		if item:IsA("BasePart") then
			local part = item :: BasePart
			if anim ~= nil then
				save(anim, part, "CFrame")
			end
			table.insert(parts, { part = part, rel = pivot:ToObjectSpace(part.CFrame) })
		end
	end
	if #parts == 0 then
		return nil
	end
	return { pivot = pivot, parts = parts }
end

-- Le groupe tourné de `angle` (radians) autour de l'axe X de son pivot.
local function turnX(group: Group, angle: number)
	local turned = group.pivot * CFrame.Angles(angle, 0, 0)
	for _, entry in group.parts do
		entry.part.CFrame = turned * entry.rel
	end
end

-- Copie le Trail d'un modèle de Clément (ex. PoliceFX.RunTrail) sur le HumanoidRootPart du coureur,
-- attaches en (−X, Y, Z) et (+X, Y, Z). La copie est détruite à l'arrêt ; l'original n'est pas touché.
local function copyTrail(anim: Anim, holder: Instance?, offset: Vector3)
	if holder == nil then
		return
	end
	local source = holder:FindFirstChildWhichIsA("Trail")
	local character = anim.runner.Character
	local root = if character ~= nil then character:FindFirstChild("HumanoidRootPart") else nil
	if source == nil or root == nil then
		return
	end
	local a0 = Instance.new("Attachment")
	a0.Name = "TreadmillTrail0"
	a0.Position = Vector3.new(-offset.X, offset.Y, offset.Z)
	local a1 = Instance.new("Attachment")
	a1.Name = "TreadmillTrail1"
	a1.Position = offset
	local trail = source:Clone()
	trail.Name = "TreadmillTrail"
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Enabled = true
	a0.Parent = root
	a1.Parent = root
	trail.Parent = root
	table.insert(anim.created, trail)
	table.insert(anim.created, a0)
	table.insert(anim.created, a1)
end

-- Variantes -----------------------------------------------------------------------------------------

local function belt(anim: Anim, model: Instance, direction: number)
	local texture = find(model, "Belt/BeltTexture")
	if texture == nil or not texture:IsA("Texture") then
		return
	end
	local tex = texture :: Texture
	save(anim, tex, "OffsetStudsV")
	local start = tex.OffsetStudsV
	local tile = if tex.StudsPerTileV > 0 then tex.StudsPerTileV else 1
	addStep(anim, function(_dt: number, t: number)
		tex.OffsetStudsV = (start + direction * FX.BeltSpeed * t) % tile
	end)
end

-- Audit copie conforme 15/12 (Features.ProtoFidelityWorld, ou …Dev dans le jeu DEV).
local function protoWorldOn(): boolean
	return FeaturesCfg.ProtoFidelityWorld == true
		or (FeaturesCfg.ProtoFidelityWorldDev == true and ProductIdsCfg.IsDev == true)
end

-- Apparitions du gain d'un crédit du tapis (une hausse de Speed) et la durée sur laquelle elles se répartissent, comme
-- les pops : rythme du tapis allumé, TreadmillRhythm.Rate au multiplicateur de ce crédit (attribut TreadmillMultiplier,
-- publié par le serveur juste avant la hausse) et au plafond du téléphone (même test que TreadmillRhythmController) ;
-- sinon GainPops.PerSecond s'il est allumé ; sinon un seul gain.
local function appearances(runner: Player): (number, number)
	local rhythm = FX.Rhythm
	if TreadmillRhythm ~= nil and LiveFeatures ~= nil and type(rhythm) == "table" then
		local ok, on = pcall(LiveFeatures.On, "TreadmillRhythm")
		if ok and on == true then
			local multiplier = runner:GetAttribute("TreadmillMultiplier")
			local input = game:GetService("UserInputService") -- ici seulement : jamais lu coupé (bancs à faux Roblox réduit)
			local phone = input.TouchEnabled and not input.KeyboardEnabled
			local rate = TreadmillRhythm.Rate(rhythm, if type(multiplier) == "number" then multiplier else 1, phone)
			return rate, rhythm.Period
		end
	end
	local pops = FX.GainPops
	if type(pops) == "table" and pops.Enabled == true then
		return pops.PerSecond, pops.Period
	end
	return 1, 1
end

-- Audit copie conforme 15/12 (L-460 point 2) : RunOnly, RunRate et StepEmit de Clément, lus sur tout le tapis.
local function runAttributes(anim: Anim, model: Instance)
	local steps: { { emitter: ParticleEmitter, count: number } } = {}
	for _, item in model:GetDescendants() do
		if
			item:GetAttribute("RunOnly") == true
			and (item:IsA("ParticleEmitter") or item:IsA("Light") or item:IsA("Beam") or item:IsA("Trail"))
		then
			set(anim, item, "Enabled", true)
		end
		if item:IsA("ParticleEmitter") then
			local emitter = item :: ParticleEmitter
			local rate = emitter:GetAttribute("RunRate")
			if type(rate) == "number" and rate >= 0 then
				set(anim, emitter, "Rate", rate)
			end
			local count = emitter:GetAttribute("StepEmit")
			if type(count) == "number" and count >= 1 then
				table.insert(steps, { emitter = emitter, count = math.floor(count) })
			end
		end
	end
	if #steps == 0 then
		return
	end
	local runner = anim.runner
	local last = runner:GetAttribute("Speed")
	local left, gap, untilNext = 0, 0, 0
	table.insert(
		anim.conns,
		runner:GetAttributeChangedSignal("Speed"):Connect(function()
			local speed = runner:GetAttribute("Speed")
			if type(speed) == "number" and type(last) == "number" and speed > last then
				local count, period = appearances(runner)
				left, gap, untilNext = count, period / math.max(1, count), 0
			end
			last = speed
		end)
	)
	addStep(anim, function(dt: number)
		if left <= 0 then
			return
		end
		untilNext -= dt
		while left > 0 and untilNext <= 0 do
			for _, step in steps do
				step.emitter:Emit(step.count)
			end
			left -= 1
			untilNext += gap
		end
	end)
end

local function gold(anim: Anim, model: Instance, fx: Instance)
	local c = FX.Gold
	emitterOn(anim, find(model, "Belt/RunBurstPoint/RunBurst"))
	for i = 1, 4 do
		spinY(anim, fx:FindFirstChild(`Halo{i}`), if i % 2 == 1 then -c.HaloSpeed else c.HaloSpeed)
	end
	lightPulse(anim, find(fx, "WingFX/WingLight"), c.WingLight)
	colorStep(anim, model:FindFirstChild("GoldGlow"), Color3.new(1, 1, 1), function(t: number): number
		return c.GlowTint * pulse(c.GlowOmega, t)
	end)
	if protoWorldOn() then
		runAttributes(anim, model)
	end
end

local function cashRegister(anim: Anim, model: Instance, fx: Instance)
	local c = FX.CashRegister
	emitterOn(anim, find(model, "Belt/RunBurstPoint/RunBurst"))
	emitterOn(anim, find(model, "Belt/RunBurstPoint/RunBurstCoins"))
	local bills = find(fx, "DrawerFX/Bills")
	if bills ~= nil and bills:IsA("ParticleEmitter") then
		set(anim, bills, "Rate", c.BillsRate)
	end
	for i = 1, 2 do
		local stream = find(fx, `PillarFX{i}/Stream`)
		if stream ~= nil and stream:IsA("Beam") then
			set(anim, stream, "TextureSpeed", c.StreamSpeed)
		end
	end
	lightPulse(anim, find(fx, "RegisterLight/Light"), c.RegisterLight)
	colorStep(anim, model:FindFirstChild("GlowMint"), Color3.new(1, 1, 1), function(t: number): number
		return c.GlowTint * pulse(c.GlowOmega, t)
	end)
end

-- Indice du flash en cours (1, 2…) dans le cycle des gyrophares, 0 hors flash.
local function policeFlash(phase: number): number
	local c = FX.Police
	for i, start in c.FlashStarts do
		if phase >= start and phase < start + c.FlashTime then
			return i
		end
	end
	return 0
end

local function police(anim: Anim, model: Instance, fx: Instance)
	local c = FX.Police
	emitterOn(anim, find(model, "Belt/RunBurstPoint/RunStreak"))
	copyTrail(anim, fx:FindFirstChild("RunTrail"), c.TrailOffset)
	spinY(anim, fx:FindFirstChild("Sweep_red"), c.SweepSpeed)
	spinY(anim, fx:FindFirstChild("Sweep_blue"), -c.SweepSpeed)

	local function side(sirenName: string, lightName: string, flares: { string }, offset: number)
		local siren = model:FindFirstChild(sirenName)
		local full: Color3? = nil
		if siren ~= nil and siren:IsA("BasePart") then
			save(anim, siren, "Color")
			full = siren.Color
		end
		local light = find(fx, `{lightName}/Light`)
		if light ~= nil and light:IsA("Light") then
			save(anim, light, "Brightness")
		else
			light = nil
		end
		local last = -1 -- premier pas : sirène pleine ou assombrie tout de suite
		addStep(anim, function(_dt: number, t: number)
			local index = policeFlash((t - offset) % c.Cycle)
			if index ~= last then
				last = index
				local on = index ~= 0
				if full ~= nil then
					local color = full :: Color3;
					(siren :: BasePart).Color = if on
						then color
						else Color3.new(color.R * c.DimFactor, color.G * c.DimFactor, color.B * c.DimFactor)
				end
				if light ~= nil then
					(light :: Light).Brightness = if on then c.LightOn else 0
				end
				if on then
					for _, name in flares do
						emit(find(fx, `{name}/Flare`), 1)
					end
				end
			end
		end)
	end
	side("SirenRed", "Light_red", { "FlareR1", "FlareR2" }, 0)
	side("SirenBlue", "Light_blue", { "FlareB1", "FlareB2" }, c.BlueOffset)
end

local function laserVault(anim: Anim, model: Instance, fx: Instance)
	local c = FX.LaserVault
	emitterOn(anim, find(model, "Belt/RunBurstPoint/RunCoins"))
	local function alarm(t: number): number
		return math.max(0, math.sin(c.AlarmRate * t)) ^ 2
	end
	local glow = model:FindFirstChild("AlarmGlow")
	if glow ~= nil and glow:IsA("BasePart") then
		local part = glow :: BasePart
		save(anim, part, "Color")
		addStep(anim, function(_dt: number, t: number)
			part.Color = c.AlarmLow:Lerp(c.AlarmHigh, alarm(t))
		end)
	end
	for i = 1, 3 do
		local holder = fx:FindFirstChild(`Alarm{i}`)
		if holder == nil then
			continue
		end
		lightStep(anim, holder:FindFirstChild("Light"), function(t: number): number
			return c.AlarmLight * alarm(t)
		end)
		local flash = holder:FindFirstChild("Flash")
		local lastFlash = -math.huge
		addStep(anim, function(_dt: number, t: number)
			if alarm(t) > c.FlashAbove and t - lastFlash >= c.FlashGap then
				lastFlash = t
				emit(flash, 1)
			end
		end)
	end
	for i = 1, 9 do
		local beam = find(fx, `Laser{i}/Beam`)
		if beam ~= nil and beam:IsA("Beam") then
			local b = beam :: Beam
			save(anim, b, "Transparency")
			addStep(anim, function()
				b.Transparency = NumberSequence.new(random:NextNumber(c.BeamFlicker.Min, c.BeamFlicker.Max))
			end)
		end
	end
	local laserBeams = model:FindFirstChild("LaserBeams")
	if laserBeams ~= nil and laserBeams:IsA("BasePart") then
		local part = laserBeams :: BasePart
		save(anim, part, "Transparency")
		addStep(anim, function()
			part.Transparency = random:NextNumber(c.LaserBeamsFlicker.Min, c.LaserBeamsFlicker.Max)
		end)
	end
	local gate = fx:FindFirstChild("ScanGate")
	if gate ~= nil and gate:IsA("BasePart") then
		local part = gate :: BasePart
		save(anim, part, "CFrame")
		local pivot = (model :: Model):GetPivot()
		local rel = pivot:ToObjectSpace(part.CFrame)
		local g = c.ScanGate
		addStep(anim, function(_dt: number, t: number)
			local y = g.Center + g.Amplitude * math.cos(g.Omega * t)
			part.CFrame = pivot * CFrame.new(rel.Position.X, y, rel.Position.Z) * rel.Rotation
		end)
	end
	for i = 1, 2 do
		local cam = fx:FindFirstChild(`CamScan{i}`)
		if cam ~= nil and cam:IsA("BasePart") then
			local part = cam :: BasePart
			save(anim, part, "CFrame")
			local base = part.CFrame
			local s = c.CamScan
			addStep(anim, function(_dt: number, t: number)
				part.CFrame = base * CFrame.Angles(0, s.Amplitude * math.sin(s.Omega * t + s.Phase * i), 0)
			end)
		end
	end
end

local function ice(anim: Anim, model: Instance, fx: Instance)
	local c = FX.Ice
	emitterOn(anim, find(model, "Belt/RunBurstPoint/RunBurst"))
	local arrows = model:FindFirstChild("BeltArrows")
	if arrows ~= nil and arrows:IsA("BasePart") then
		local part = arrows :: BasePart
		save(anim, part, "Transparency")
		local a = c.ArrowsTransparency
		addStep(anim, function(_dt: number, t: number)
			part.Transparency = a.Min + (a.Max - a.Min) * pulse(c.GlowOmega, t)
		end)
	end
	colorStep(anim, model:FindFirstChild("CrystalGlow"), Color3.new(1, 1, 1), function(t: number): number
		return c.GlowTint * pulse(c.GlowOmega, t)
	end)
	lightPulse(anim, find(fx, "CrownLight/CrownLight"), c.CrownLight)
	spinY(anim, fx:FindFirstChild("FrostRing"), c.FrostRingSpeed)
end

local function toxic(anim: Anim, model: Instance, fx: Instance)
	local c = FX.Toxic
	emitterOn(anim, find(model, "Belt/RunBurstPoint/RunSplash"))
	copyTrail(anim, fx:FindFirstChild("RunTrail"), c.TrailOffset)
	colorStep(anim, model:FindFirstChild("ToxicGoo"), c.Goo.To, function(t: number): number
		return c.Goo.Amount * pulse(c.Goo.Omega, t)
	end)
	lightPulse(anim, find(fx, "GooLight/Light"), c.GooLight)
	colorStep(anim, model:FindFirstChild("BeltArrows"), c.Arrows.To, function(t: number): number
		return pulse(c.Arrows.Omega, t)
	end)
	for i = 1, 2 do
		local phase = (i - 1) * 1.3 -- V0 : les deux lanternes ne vacillent pas ensemble
		lightStep(anim, find(fx, `Lantern{i}/Light`), function(t: number): number
			local l = c.Lantern
			return l.Base + l.Amplitude * math.sin(l.Omega * t + phase) + random:NextNumber(-l.Noise, l.Noise)
		end)
	end
end

local function candy(anim: Anim, model: Instance, fx: Instance)
	local c = FX.Candy
	emitterOn(anim, find(model, "Belt/RunBurstPoint/RunPops"))
	emitterOn(anim, find(model, "Belt/RunBurstPoint/RunPuff"))
	copyTrail(anim, fx:FindFirstChild("RunTrail"), c.TrailOffset)
	-- Menthe : axe avant-arrière (Z du tapis) passant par PeppermintCenter ; angle positif autour de +Z =
	-- sens horaire vu de l'avant (l'avant du tapis regarde vers −Z).
	local center = (model :: Model):GetPivot() * CFrame.new(c.PeppermintCenter)
	for _, name in { "Peppermint", "PeppermintSwirl" } do
		local inst = model:FindFirstChild(name)
		if inst ~= nil and inst:IsA("BasePart") then
			local part = inst :: BasePart
			save(anim, part, "CFrame")
			local rel = center:ToObjectSpace(part.CFrame)
			addStep(anim, function(_dt: number, t: number)
				part.CFrame = center * CFrame.Angles(0, 0, c.PeppermintSpeed * t) * rel
			end)
		end
	end
	colorStep(anim, model:FindFirstChild("CandyGlow"), c.Glow.To, function(t: number): number
		return c.Glow.Amount * pulse(c.Glow.Omega, t)
	end)
	lightPulse(anim, find(fx, "SprinkleArch/Light"), c.SprinkleLight)
	colorStep(anim, model:FindFirstChild("BeltArrows"), c.Arrows.To, function(t: number): number
		return pulse(c.Arrows.Omega, t)
	end)
	local poppers: { Instance } = {}
	for i = 1, 6 do
		local pop = find(fx, `Popper{i}/Pop`)
		if pop ~= nil then
			table.insert(poppers, pop)
		end
	end
	if #poppers > 0 then
		local nextPop = random:NextNumber(c.PopGap.Min, c.PopGap.Max)
		addStep(anim, function(_dt: number, t: number)
			if t >= nextPop then
				nextPop = t + random:NextNumber(c.PopGap.Min, c.PopGap.Max)
				emit(poppers[random:NextInteger(1, #poppers)], c.PopCount)
			end
		end)
	end
end

local function fire(anim: Anim, model: Instance, fx: Instance)
	local c = FX.Fire
	emitterOn(anim, find(model, "Belt/RunBurstPoint/RunBurst"))
	local function flicker(t: number): number
		return 0.5 * math.sin(11 * t) + 0.3 * math.sin(23 * t) + 0.2 * math.sin(5 * t)
	end
	lightStep(anim, find(fx, "Brazier1/Light"), function(t: number): number
		return c.Brazier.Base + c.Brazier.Amplitude * flicker(t)
	end)
	lightStep(anim, find(fx, "Brazier2/Light"), function(t: number): number
		return c.Brazier.Base - c.Brazier.Amplitude * flicker(t)
	end)
	local ember = model:FindFirstChild("EmberGlow")
	if ember ~= nil and ember:IsA("BasePart") then
		local part = ember :: BasePart
		save(anim, part, "Color")
		addStep(anim, function(_dt: number, t: number)
			part.Color = c.EmberFrom:Lerp(c.EmberTo, math.clamp(c.EmberBase + c.EmberAmount * flicker(t), 0, 1))
		end)
	end
end

-- L-539 : angle du levier du Casino `since` secondes après un gain, parti de `from` (radians) : descente jusqu'à
-- spec.Angle en spec.Down s (sinus sortant), puis remontée à 0 en spec.Up s avec un rebond « back out » (spec.Back).
local function leverAngle(since: number, from: number, spec: any): number
	if since < spec.Down then
		return from + (spec.Angle - from) * math.sin(since / spec.Down * math.pi / 2)
	end
	local v = math.clamp((since - spec.Down) / spec.Up, 0, 1) - 1
	return spec.Angle * (1 - (1 + (spec.Back + 1) * v ^ 3 + spec.Back * v ^ 2))
end

local function casino(anim: Anim, model: Instance, _fx: Instance)
	local c = FX.Casino
	emitterOn(anim, find(model, "Belt/RunBurstPoint/RunBurst"))
	for _, reel in c.Reels do
		local group = groupOf(anim, model:FindFirstChild(reel.Name, true))
		if group ~= nil then
			local g = group :: Group
			addStep(anim, function(_dt: number, t: number)
				turnX(g, reel.Speed * t)
			end)
		end
	end
	local lever = groupOf(anim, model:FindFirstChild(c.Lever.Name, true))
	if lever ~= nil then
		local g = lever :: Group
		local runner = anim.runner
		local last = runner:GetAttribute("Speed")
		local angle, from, since = 0, 0, math.huge -- math.huge : levier au repos
		table.insert(
			anim.conns,
			runner:GetAttributeChangedSignal("Speed"):Connect(function()
				local speed = runner:GetAttribute("Speed")
				if type(speed) == "number" and type(last) == "number" and speed > last then
					from, since = angle, 0
				end
				last = speed
			end)
		)
		addStep(anim, function(dt: number)
			if since == math.huge then
				return
			end
			since += dt
			if since >= c.Lever.Down + c.Lever.Up then
				angle, since = 0, math.huge
			else
				angle = leverAngle(since, from, c.Lever)
			end
			turnX(g, angle)
		end)
	end
	for _, item in model:GetDescendants() do
		if item.Name == c.Glow then
			colorStep(anim, item, Color3.new(1, 1, 1), function(t: number): number
				return c.GlowTint * pulse(c.GlowOmega, t)
			end)
		end
	end
end

-- Allume pendant la course `inst` et ce qu'il contient, s'il est éteint : émetteurs, lumières, Beam,
-- Trail (RunBurst de Void : émetteur seul ou dossier d'effets, selon ce que Clément a posé).
local function switchOn(anim: Anim, inst: Instance?)
	if inst == nil then
		return
	end
	local list = inst:GetDescendants()
	table.insert(list, 1, inst)
	for _, item in list do
		if item:IsA("ParticleEmitter") or item:IsA("Light") or item:IsA("Beam") or item:IsA("Trail") then
			if (item :: any).Enabled == false then
				set(anim, item, "Enabled", true)
			end
		end
	end
end

-- Void (L-106 point 11) : VoidFX (portail, anneau de runes, lumière) tourne seul ; RunBurst, éteint
-- par Clément, s'allume pendant la course. Il est cherché sous Belt/RunBurstPoint (comme les autres
-- variantes), puis sous VoidFX, puis n'importe où dans le tapis ; absent : rien, sans erreur.
local function void(anim: Anim, model: Instance, fx: Instance)
	local burst = find(model, "Belt/RunBurstPoint/RunBurst")
		or fx:FindFirstChild("RunBurst", true)
		or model:FindFirstChild("RunBurst", true)
	switchOn(anim, burst)
end

-- Code de Clément (notes/2026-12-23_valide_matin/effets_tapis.md), repris tel quel, plus deux lignes : anim.center et l'essai motion(a, 0).
-- Nouveaux tapis (22/12) : un seul effet pour tous, lu sur le modèle. Son dossier <Nom>FX contient RunBurst, posé éteint ; ses
-- pièces mobiles portent des attributs, dans le repère de leur pivot. Chaque mouvement vaut 0 au départ : rien ne saute.
--   RunAxis "X", "Y" ou "Z" ; RunSpin : tours/s ; RunSwing : va-et-vient en degrés (RunOneWay : d'un seul côté) ;
--   RunStep : pas en studs (hauteur, Z) ; RunTempo : allers-retours/s ; RunPhase : décalage de 0 à 1 ;
--   RunPeriod : secondes entre deux coups ; RunDecay : le mouvement repart à chaque coup et s'amortit ;
--   RunHit : marteau, monte de RunHit degrés puis retombe au moment du coup ;
--   RunFall, RunRoll : au coup, la pièce tombe de RunFall degrés ou avance de RunRoll studs, y reste, puis revient avant le coup suivant.
-- À chaque coup, un émetteur de RunBurst lâche HitEmit particules (son Rate est à 0).
local AXES = { X = Vector3.xAxis, Y = Vector3.yAxis, Z = Vector3.zAxis }
local function motion(a: { [string]: any }, t: number): CFrame
	local u, g = t, math.min(1, t / 0.3)
	if a.RunDecay then
		u = t % a.RunPeriod
		g = math.exp(-a.RunDecay * u)
	end
	local phi, angle = 2 * math.pi * ((a.RunTempo or 0) * u + (a.RunPhase or 0)), 0
	if a.RunSpin then
		angle = 360 * a.RunSpin * t
	elseif a.RunHit then
		local v = t / a.RunPeriod % 1
		local k, q = v / 0.72, (v - 0.72) / 0.28
		angle = a.RunHit * (if v < 0.72 then k * k * (3 - 2 * k) else 1 - q * q)
	elseif a.RunFall or a.RunRoll then
		u = t % a.RunPeriod
		g = math.clamp(math.min(u / 0.15, (a.RunPeriod - u) / 0.3), 0, 1)
		angle = g * (a.RunFall or 0)
	elseif a.RunSwing then
		angle = g * a.RunSwing * (if a.RunOneWay then (1 - math.cos(phi)) / 2 else math.sin(phi))
	end
	local step = a.RunStep or Vector2.zero
	return CFrame.new(0, g * step.X * (1 - math.cos(phi)) / 2, -g * (step.Y * math.sin(phi) + (a.RunRoll or 0)))
		* CFrame.fromAxisAngle(AXES[a.RunAxis] or Vector3.xAxis, math.rad(angle))
end

-- L-1016 (Clément 24/12, notes/2026-12-24_tapis_tri_colis.md), repris tel quel : colis du tapis Sorting.
-- RunPath (tours/s) : la pièce suit en boucle les attaches Path01, Path02… de la pièce Frame, depuis sa place RunPhase (0 à 1).
-- Elle rapetisse au bout de la ligne et regrandit au début, sans saut visible. À t = 0, elle est exactement à sa place.
local function follow(anim: Anim, model: Instance, group: Group, a: { [string]: any }): boolean
	local line: { CFrame } = {}
	local frame = model:FindFirstChild("Frame")
	while frame ~= nil do
		local point = frame:FindFirstChild(string.format("Path%02d", #line + 1))
		if point == nil or not point:IsA("Attachment") then
			break
		end
		table.insert(line, (point :: Attachment).WorldCFrame)
	end
	if #line < 2 then
		return false
	end
	local function at(v: number): CFrame
		local x = v * (#line - 1)
		local i = math.min(math.floor(x), #line - 2)
		return line[i + 1]:Lerp(line[i + 2], x - i)
	end
	local phase: number, speed: number = a.RunPhase or 0, a.RunPath
	local home = at(phase):ToObjectSpace(group.pivot)
	local sizes: { Vector3 } = {}
	for i, entry in group.parts do
		save(anim, entry.part, "Size")
		sizes[i] = entry.part.Size
	end
	local last = 1
	addStep(anim, function(_dt: number, t: number)
		local v = (phase + speed * t) % 1
		local s = math.clamp(math.min(v, 1 - v) / 0.05, 0.05, 1)
		local moved = at(v) * (home.Rotation + home.Position * s)
		for i, entry in group.parts do
			if s ~= last then
				entry.part.Size = sizes[i] * s
			end
			entry.part.CFrame = moved * (entry.rel.Rotation + entry.rel.Position * s)
		end
		last = s
	end)
	return true
end

local function fromAttributes(anim: Anim, model: Instance, fx: Instance)
	local burst = fx:FindFirstChild("RunBurst") :: Instance
	switchOn(anim, burst)
	anim.center = (model :: Model):GetPivot().Position -- hors du champ : saute l'image (Heartbeat)
	local period, last = fx:GetAttribute("RunPeriod") :: number?, -1
	for _, piece in model:GetChildren() do
		local a = piece:GetAttributes() :: { [string]: any }
		local group = if a.RunAxis ~= nil or a.RunStep ~= nil then groupOf(anim, piece) else nil
		if group ~= nil then
			if a.RunHit then
				period, last = a.RunPeriod, 0 -- le premier coup tombe quand le marteau redescend, pas au départ
			end
			if a.RunPath and follow(anim, model, group, a) then
				continue
			end
			motion(a, 0) -- attribut mal posé : l'erreur sort ici (pcall de start), pas à chaque image
			addStep(anim, function(_dt: number, t: number)
				local moved = group.pivot * motion(a, t)
				for _, entry in group.parts do
					entry.part.CFrame = moved * entry.rel
				end
			end)
		end
	end
	local hits: { [Instance]: number } = {}
	for _, item in burst:GetDescendants() do
		local count = item:GetAttribute("HitEmit")
		if type(count) == "number" then
			hits[item] = count
		end
	end
	if period == nil or next(hits) == nil then
		return
	end
	addStep(anim, function(_dt: number, t: number)
		local hit = math.floor(t / period)
		if hit ~= last then
			last = hit
			for item, count in hits do
				emit(item, count)
			end
		end
	end)
end

-- Dossier d'effets → animation de la variante. Sans dossier connu : fromAttributes, sinon la bande seule.
-- L-539 : le Casino n'a pas de dossier d'effets ; il se reconnaît à l'un de ses groupes, cherchés d'abord.
local VARIANTS: { { folder: string, build: (Anim, Instance, Instance) -> () } } = {
	{ folder = "Casino", build = casino },
	{ folder = "CasinoReelLeft", build = casino },
	{ folder = "CasinoReelCenter", build = casino },
	{ folder = "CasinoReelRight", build = casino },
	{ folder = "CasinoLever", build = casino },
	{ folder = "GoldFX", build = gold },
	{ folder = "CashFX", build = cashRegister },
	{ folder = "PoliceFX", build = police },
	{ folder = "LaserVaultFX", build = laserVault },
	{ folder = "IceFX", build = ice },
	{ folder = "ToxicFX", build = toxic },
	{ folder = "CandyFX", build = candy },
	{ folder = "FireFX", build = fire },
	{ folder = "VoidFX", build = void },
}

-- Marche et arrêt ------------------------------------------------------------------------------------

local function stop(model: Instance)
	local anim = anims[model]
	if anim == nil then
		return
	end
	anims[model] = nil
	activeCount -= 1
	for _, conn in anim.conns do
		conn:Disconnect()
	end
	for i = #anim.saved, 1, -1 do
		local entry = anim.saved[i]
		pcall(function()
			(entry.inst :: any)[entry.prop] = entry.value
		end)
	end
	for _, inst in anim.created do
		inst:Destroy()
	end
end

local function start(model: Instance, runner: Player)
	local anim: Anim = {
		model = model,
		runner = runner,
		t = 0,
		steps = {},
		saved = {},
		savedKeys = {},
		created = {},
		conns = {},
		dirty = false,
	}
	anims[model] = anim
	activeCount += 1
	local reversed = model:FindFirstChild("CandyFX") ~= nil -- Candy : OffsetStudsV diminue
	belt(anim, model, if reversed then -1 else 1)
	if not Settings.VfxReduced(localPlayer) then
		local fx: Instance?, build = nil, fromAttributes
		for _, variant in VARIANTS do
			fx = model:FindFirstChild(variant.folder)
			if fx ~= nil then
				build = variant.build
				break
			end
		end
		if fx == nil and LiveFeatures ~= nil and LiveFeatures.On(NEW_MODELS) then
			-- nouveau tapis : le dossier qui contient RunBurst, quel que soit son nom
			for _, child in model:GetChildren() do
				if child:IsA("Folder") and child:FindFirstChild("RunBurst") ~= nil then
					fx = child
					break
				end
			end
		end
		if fx ~= nil then
			local folder = fx :: Instance
			local ok, err = pcall(function(): any
				build(anim, model, folder)
				return nil
			end)
			if not ok then
				warn(`[TreadmillFx] {folder.Name} : {err}`)
			end
		end
	end
	-- Streaming : une pièce qui arrive pendant la course fait repartir le tapis au contrôle suivant.
	table.insert(
		anim.conns,
		model.DescendantAdded:Connect(function(inst: Instance)
			if inst.Name ~= "TreadmillTrail" then
				anim.dirty = true
			end
		end)
	)
	-- Premier état tout de suite (t = 0) : couleurs et lumières de course dès la montée.
	for _, step in anim.steps do
		step(0, 0)
	end
end

-- Tapis (tag Treadmill, dans Workspace) de la parcelle dont `player` est propriétaire.
local function treadmillOf(player: Player): Instance?
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		if plot:GetAttribute(OWNER_ATTRIBUTE) == player.UserId and plot:IsDescendantOf(Workspace) then
			for _, treadmill in CollectionService:GetTagged(TREADMILL_TAG) do
				if treadmill:IsA("Model") and treadmill:IsDescendantOf(plot) then
					return treadmill
				end
			end
		end
	end
	return nil
end

local function isNear(model: Instance): boolean
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return true
	end
	local pivot = (model :: Model):GetPivot() -- treadmillOf ne renvoie que des Model
	return (pivot.Position - camera.CFrame.Position).Magnitude <= FX.ActiveDistance
end

-- Tapis au repos (L-106 point 7) : la bande des tapis sans coureur, près de la caméra, défile à
-- IdleBeltSpeed. Seul OffsetStudsV est écrit ; la course reprend la bande là où elle en est.
local function refreshIdle(wanted: { [Instance]: Player })
	local speed = FX.IdleBeltSpeed or 0
	local keep: { [Instance]: boolean } = {}
	if speed > 0 then
		for _, model in CollectionService:GetTagged(TREADMILL_TAG) do
			local runner: Player? = wanted[model]
			if model:IsA("Model") and runner == nil and model:IsDescendantOf(Workspace) and isNear(model) then
				local found = find(model, "Belt/BeltTexture")
				local texture: Texture? = if found ~= nil and found:IsA("Texture") then found :: Texture else nil
				local entry = idles[model]
				if entry ~= nil and entry.texture == texture then
					keep[model] = true
				else
					-- L-539 : rouleaux du Casino au repos (pas à VISUAL EFFECTS OFF), pris où ils sont.
					local reels: { IdleReel } = {}
					if (FX.Casino.IdleReelSpeed or 0) ~= 0 and not Settings.VfxReduced(localPlayer) then
						for _, reel in FX.Casino.Reels do
							local group = groupOf(nil, model:FindFirstChild(reel.Name, true))
							if group ~= nil then
								table.insert(reels, { group = group :: Group, angle = 0 })
							end
						end
					end
					if texture ~= nil or #reels > 0 then
						keep[model] = true
						local reversed = model:FindFirstChild("CandyFX") ~= nil -- Candy : comme en course
						idles[model] = { texture = texture, direction = if reversed then -1 else 1, reels = reels }
					end
				end
			end
		end
	end
	for model in idles do
		if not keep[model] then
			idles[model] = nil
		end
	end
end

local function stepIdle(dt: number)
	local speed = FX.IdleBeltSpeed or 0
	local reelSpeed = FX.Casino.IdleReelSpeed or 0
	for model, entry in idles do
		-- MobilePerfLite (Cantin 18/12) : tapis au repos hors du champ, bande et rouleaux laissés où ils sont.
		if model:IsA("Model") and PerfLite.OffScreen((model :: Model):GetPivot().Position, IDLE_VIEW_RADIUS) then
			continue
		end
		local tex = entry.texture
		if tex ~= nil then
			local tile = if tex.StudsPerTileV > 0 then tex.StudsPerTileV else 1
			tex.OffsetStudsV = (tex.OffsetStudsV + entry.direction * speed * dt) % tile
		end
		for _, reel in entry.reels do
			reel.angle += reelSpeed * dt
			turnX(reel.group, reel.angle)
		end
	end
end

local function refresh()
	local wanted: { [Instance]: Player } = {}
	for _, player in Players:GetPlayers() do
		if player:GetAttribute(MACHINE_ATTRIBUTE) == MACHINE_TREADMILL then
			local treadmill = treadmillOf(player)
			if treadmill ~= nil and isNear(treadmill) then
				wanted[treadmill] = player
			end
		end
	end
	for model, anim in anims do
		if wanted[model] ~= anim.runner or anim.dirty or not model:IsDescendantOf(Workspace) then
			stop(model)
		end
	end
	for model, runner in wanted do
		if anims[model] == nil then
			start(model, runner)
		end
	end
	refreshIdle(wanted)
end

local function requestRefresh()
	if refreshQueued then
		return
	end
	refreshQueued = true
	task.defer(function()
		refreshQueued = false
		refresh()
	end)
end

local function stopAll()
	for model in anims do
		stop(model)
	end
end

function TreadmillFxController.IsAnimating(model: Instance): boolean
	return anims[model] ~= nil
end

function TreadmillFxController.ActiveCount(): number
	return activeCount
end

-- Tapis au repos dont la bande défile lentement (L-106 point 7).
function TreadmillFxController.IsIdling(model: Instance): boolean
	return idles[model] ~= nil
end

function TreadmillFxController.Start()
	local function watchPlayer(player: Player)
		player:GetAttributeChangedSignal(MACHINE_ATTRIBUTE):Connect(requestRefresh)
	end
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerAdded:Connect(watchPlayer)
	Players.PlayerRemoving:Connect(requestRefresh)
	CollectionService:GetInstanceAddedSignal(TREADMILL_TAG):Connect(requestRefresh)
	CollectionService:GetInstanceRemovedSignal(TREADMILL_TAG):Connect(requestRefresh)
	-- VISUAL EFFECTS : tout repart avec le nouveau réglage.
	localPlayer:GetAttributeChangedSignal(Settings.VfxAttribute):Connect(function()
		stopAll()
		table.clear(idles) -- L-539 : rouleaux du Casino au repos repris avec le nouveau réglage
		refresh()
	end)

	local sinceCheck = 0
	RunService.Heartbeat:Connect(function(dt: number)
		sinceCheck += dt
		if sinceCheck >= FX.CheckInterval then
			sinceCheck = 0
			refresh()
		end
		stepIdle(dt)
		if activeCount == 0 then
			return
		end
		for _, anim in anims do
			anim.t += dt
			if anim.center ~= nil and PerfLite.OffScreen(anim.center, RUN_VIEW_RADIUS) then
				continue -- tout dépend de anim.t : à l'image du retour, chaque pièce est à sa place
			end
			for _, step in anim.steps do
				step(dt, anim.t)
			end
		end
	end)
	refresh()
end

return TreadmillFxController

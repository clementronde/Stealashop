--!strict
-- CameraShake (client ; chantier de fidélité du 16/12, cause F-026 : anomalies CAM-06, CAM-08, CAM-09, SUP-03, SUP-04 ;
-- Features.CameraShakeOwner, ou CameraShakeOwnerDev dans le jeu DEV, lu à chaque secousse : se rallume sans republier).
-- Le seul calque de secousse de caméra du jeu. Module d'aide (sous-dossier UI : le Loader ne le démarre pas), appelé par
-- ShatterController (coups et casse de vitrine), GlassThrowController (verre lancé), ShopBuildController (fin de
-- construction) et UI/LockpickSkin (raté du crochetage) à la place de leurs quatre copies.
--   - Calque additif retiré : la secousse est ajoutée après toutes les caméras de l'image (RenderPriority.Last : caméra de
--     Roblox, CameraWall, retour de l'ouverture, cinématiques), puis retirée à l'image suivante juste avant la caméra de
--     Roblox (Camera − 1), si personne n'a réécrit la caméra entre-temps. La caméra de Roblox repart de sa propre
--     direction : plus de dérive de l'orientation après une secousse.
--   - Muet quand une cinématique a la caméra (CameraType Scriptable : film v22b, ouvertures, capture…), sauf une secousse
--     voulue par la cinématique (Cinematic = true : le raté du crochetage pendant l'ouverture, qui jouait déjà à Last).
--   - Réglage CAMERA SHAKE (Config/Settings, clé Shake) lu ici pour les sources de CameraShake.Scope. Portée d'aujourd'hui
--     gardée en attendant la décision de Cantin (chantier de fidélité, décision 5) : casse et crochetage le lisent, verre
--     lancé et construction non. Sa décision = changer les deux lignes de Scope.
--   - Aucune courbe ne change : chaque appelant passe ses propres valeurs (durée, amplitude, angle, fréquence) et ses axes ;
--     le calcul est celui des quatre copies (bruit de Perlin, amortissement (1 − t)², ± 2 × valeur).
-- Coupé : CameraShake.Add rend false et chaque appelant joue sa copie, exactement comme avant.
--
-- API
--   CameraShake.On() -> boolean
--   CameraShake.Add(source, spec) -> boolean
--       false : coupé (l'appelant fait comme avant). true : la secousse est prise (ou tue par CAMERA SHAKE).
--       spec : Duration (s), Amplitude (studs), Angle (radians), Frequency (oscillations/s), Roll (rotation autour du
--       regard), Depth (décalage le long du regard), Cinematic? (joue aussi en Scriptable), Replace? (remplace la
--       secousse en cours de la même source, comme le tremblement unique de ShopBuildController).
--   CameraShake.Scope                sources qui lisent CAMERA SHAKE

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")

-- Module facultatif (faux arbres des bancs) : nil s'il manque ou ne se charge pas.
local function optional(parent: Instance?, name: string): any
	local module = if parent then parent:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local Settings: any = optional(Config, "Settings")
local LiveFeatures: any = optional(Shared, "LiveFeatures")

export type Spec = {
	Duration: number,
	Amplitude: number,
	Angle: number,
	Frequency: number,
	Roll: boolean,
	Depth: boolean,
	Cinematic: boolean?,
	Replace: boolean?,
}

type Shake = { source: string, start: number, spec: Spec, seed: number }

local FEATURE = "CameraShakeOwner"
local REMOVE_STEP = "CameraShakeRemove"
local APPLY_STEP = "CameraShakeApply"
-- Tolérances de « personne n'a réécrit la caméra » (relecture en flottants 32 bits).
local SAME_POSITION = 1e-3
local SAME_AXIS = 1e-6

local CameraShake = {}

CameraShake.Scope = {
	Shatter = true, -- SettingsFix (Cantin 06/12) : « tremblement de caméra à la casse »
	Lockpick = true, -- L-749 : réglage respecté
	BatHit = true, -- L-580 : coup de batte qui touche, chez le frappeur
	GlassThrow = false, -- portée d'aujourd'hui (décision 5 de Cantin attendue)
	ShopBuild = false, -- portée d'aujourd'hui (décision 5 de Cantin attendue)
} :: { [string]: boolean }

local shakes: { Shake } = {}
local rng = Random.new()
local bound = false
-- Dernière écriture : CFrame d'avant la secousse et CFrame écrit (retiré à l'image suivante s'il est encore là).
local before: CFrame? = nil
local written: CFrame? = nil
local warned = false

function CameraShake.On(): boolean
	local live = LiveFeatures
	if live == nil then
		return false
	end
	local ok, on = pcall(function(): any
		return live.On(FEATURE)
	end)
	return ok and on == true
end

local function same(a: CFrame, b: CFrame): boolean
	return (a.Position - b.Position).Magnitude < SAME_POSITION
		and a.LookVector:Dot(b.LookVector) > 1 - SAME_AXIS
		and a.UpVector:Dot(b.UpVector) > 1 - SAME_AXIS
end

local function unbind()
	if bound then
		bound = false
		RunService:UnbindFromRenderStep(REMOVE_STEP)
		RunService:UnbindFromRenderStep(APPLY_STEP)
	end
end

-- Juste avant la caméra de Roblox : la secousse de l'image d'avant est retirée si la caméra n'a pas bougé depuis.
local function removeShake()
	local camera = Workspace.CurrentCamera
	local base, shaken = before, written
	before, written = nil, nil
	if camera and base and shaken and same(camera.CFrame, shaken) then
		camera.CFrame = base
	end
	if #shakes == 0 then
		unbind()
	end
end

-- Après toutes les caméras de l'image : somme des secousses en cours, ajoutée au CFrame de l'image.
local function applyShake()
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return
	end
	local now = os.clock()
	local scripted = camera.CameraType == Enum.CameraType.Scriptable
	local offset = Vector3.zero
	local rx, ry, rz = 0, 0, 0
	local any = false
	for index = #shakes, 1, -1 do
		local shake = shakes[index]
		local spec = shake.spec
		local t = (now - shake.start) / math.max(spec.Duration, 1e-6)
		if t >= 1 then
			table.remove(shakes, index)
			continue
		end
		if scripted and spec.Cinematic ~= true then
			continue -- une cinématique a la caméra : muet
		end
		any = true
		local decay = (1 - t) * (1 - t)
		local wave = now * spec.Frequency
		local seed = shake.seed
		local move = spec.Amplitude * decay * 2 -- math.noise reste à peu près dans ± 0,5
		local turn = spec.Angle * decay * 2
		local depth = if spec.Depth then math.noise(0.3, seed, wave) else 0
		offset += Vector3.new(math.noise(wave, seed, 0.1), math.noise(seed, wave, 0.2), depth) * move
		rx += math.noise(wave, seed, 1.1) * turn
		ry += math.noise(wave, seed, 2.3) * turn
		if spec.Roll then
			rz += math.noise(wave, seed, 3.7) * turn
		end
	end
	if not any then
		return
	end
	local base = camera.CFrame
	local shaken = base * CFrame.new(offset) * CFrame.Angles(rx, ry, rz)
	camera.CFrame = shaken
	before, written = base, shaken
end

local function guarded(fn: () -> ()): (number) -> ()
	return function(_dt: number)
		local ok, err = pcall(fn :: any)
		if not ok and not warned then
			warned = true
			warn(`[CameraShake] {err}`)
		end
	end
end

local function bind()
	if bound then
		return
	end
	bound = true
	RunService:BindToRenderStep(REMOVE_STEP, Enum.RenderPriority.Camera.Value - 1, guarded(removeShake))
	RunService:BindToRenderStep(APPLY_STEP, Enum.RenderPriority.Last.Value, guarded(applyShake))
end

function CameraShake.Add(source: string, spec: Spec): boolean
	if not CameraShake.On() then
		return false
	end
	if spec.Duration <= 0 then
		return true
	end
	if Settings and (Settings.UltraPerf(Players.LocalPlayer) or (CameraShake.Scope[source] == true and not Settings.Flag(Players.LocalPlayer, "Shake"))) then
		return true -- CAMERA SHAKE sur OFF ; ULTRA PERFORMANCE (Cantin 25/12) : toutes les sources
	end
	if spec.Replace then
		for index = #shakes, 1, -1 do
			if shakes[index].source == source then
				table.remove(shakes, index)
			end
		end
	end
	table.insert(shakes, { source = source, start = os.clock(), spec = spec, seed = rng:NextNumber(1, 1000) })
	bind()
	return true
end

return CameraShake

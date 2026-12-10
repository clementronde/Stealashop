--!strict
-- RagdollCap (Cantin, 09/12 : « le ragdoll est hyper puissant dans certains cas […] mettre une limite max ») : plafond
-- commun des projections en ragdoll simulées par le serveur (Guard/CatchRagdoll, capture de jour V1 et V2 ; BatService,
-- ragdoll du coup libre). Interrupteur Features.RagdollCap (partout) / RagdollCapDev (jeu DEV et TEST,
-- Config/ProductIds.IsDev), lu au moment de la projection (Config/LiveFeatures.Hot). Valeurs : Config/GlassThrow.RagdollCap.
-- Serveur seulement : rien ici ne lit ni n'écrit d'argent, de stats ou de remote.
--
-- Cause (relevé du serveur DEV, 09/12) : la projection de la capture V2 part au plus haut point (225 studs/s, vigile
-- à 36 studs/s en zone 1, rapport 1,34) et rien ne freine la glissade après l'atterrissage (relevé seulement sous
-- 3 studs/s, jusqu'à 8 s) : sol touché à 70,6 studs, distance finale 336,8 studs. Le plafond garde le vol et coupe la
-- glissade à MaxDistance studs du départ.
--
-- Plafond, à chaque image tant que le ragdoll dure : vitesse horizontale ramenée à MaxHorizontalSpeed, vitesse vers le
-- haut à MaxVerticalSpeed (la chute n'est pas touchée) ; une fois la racine à MaxDistance studs (à plat) du départ,
-- vitesse horizontale nulle (le corps s'arrête, puis se relève). Interrupteur coupé : rien, comme avant.
--
-- Courbe dégressive (Cantin 10/12 : « il faudrait pas que ça s'arrête net […] une courbe dégressive » ; réglage
-- Config/GlassThrow.RagdollCap.Falloff, V0 "Curve", "Stop" = l'arrêt net ci-dessus) : v0 = vitesse horizontale de la
-- racine à l'appel de Watch (le lancer, déjà posé par l'appelant), bornée par MaxHorizontalSpeed ; à chaque image, si la
-- racine va plus vite que v0 × (1 − d ÷ MaxDistance)^CurvePower (d : distance à plat depuis le départ), toutes les
-- pièces du corps voient leur vitesse horizontale multipliée par le même facteur (la bascule et les membres gardent
-- leur mouvement relatif) ; nulle à MaxDistance. Sans élan au départ (v0 nul : mur collé), pas de courbe : l'arrêt net.
-- Le serveur possède le corps pendant le ragdoll (Ragdoll.SetOwner nil) : le freinage se fait là où se fait la
-- simulation, les clients reçoivent un mouvement continu.
--
-- API :
--   RagdollCap.On() -> boolean
--   RagdollCap.Clamp(velocity) -> Vector3                     plafond de vitesse (interrupteur coupé : inchangée)
--   RagdollCap.Allowed(v0, d) -> number                      courbe : vitesse horizontale permise à d studs du départ
--   RagdollCap.Watch(character, root, active, label?) -> boolean   surveille jusqu'à ce que active() soit faux

local Config = script.Parent:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features")) :: any
local GlassThrow = require(Config:WaitForChild("GlassThrow")) :: any

-- Config/ProductIds chargé s'il est là ; sans lui, IsDev faux (PROD), comme Shared/BoxZoneTag.
local isDev = (function(): boolean
	local module = Config:FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return (result :: any).IsDev == true
		end
	end
	return false
end)()

local EPSILON = 1e-3

local RagdollCap = {}

function RagdollCap.On(): boolean
	return Features.RagdollCap == true or (Features.RagdollCapDev == true and isDev)
end

local function capped(v: Vector3, stop: boolean): Vector3
	local c = GlassThrow.RagdollCap
	local h = Vector3.new(v.X, 0, v.Z)
	local m = h.Magnitude
	if stop then
		h = Vector3.zero
	elseif m > c.MaxHorizontalSpeed then
		h = h * (c.MaxHorizontalSpeed / m)
	end
	return h + Vector3.new(0, math.min(v.Y, c.MaxVerticalSpeed), 0)
end

function RagdollCap.Clamp(velocity: Vector3): Vector3
	return if RagdollCap.On() then capped(velocity, false) else velocity
end

-- Courbe dégressive : vitesse horizontale permise à `d` studs (à plat) du départ, pour un lancer à `v0` studs/s.
function RagdollCap.Allowed(v0: number, d: number): number
	local c = GlassThrow.RagdollCap
	if d >= c.MaxDistance then
		return 0
	end
	return math.min(v0, c.MaxHorizontalSpeed) * (1 - math.max(d, 0) / c.MaxDistance) ^ c.CurvePower
end

local function watchCurve(character: Model, root: BasePart, active: () -> boolean, label: string, start: Vector3, v0: number)
	local c = GlassThrow.RagdollCap
	print(string.format("[RagdollCap] %s : courbe dégressive, %.1f studs/s au départ, nulle à %d studs", label, v0, c.MaxDistance))
	task.spawn(function()
		local d = 0
		while active() and character.Parent ~= nil and root.Parent ~= nil do
			local offset = root.Position - start
			d = Vector3.new(offset.X, 0, offset.Z).Magnitude
			local v = root.AssemblyLinearVelocity
			local h = Vector3.new(v.X, 0, v.Z).Magnitude
			local allowed = RagdollCap.Allowed(v0, d)
			-- Même facteur pour tout le corps, réglé sur la racine.
			local factor = if allowed <= 0 then 0 elseif h > allowed then allowed / h else 1
			for _, part in character:GetDescendants() do
				if part:IsA("BasePart") and not (part :: BasePart).Anchored then
					local p = part :: BasePart
					local pv = p.AssemblyLinearVelocity
					local flat = Vector3.new(pv.X, 0, pv.Z) * factor
					local m = flat.Magnitude
					if m > c.MaxHorizontalSpeed then
						flat *= c.MaxHorizontalSpeed / m
					end
					local w = flat + Vector3.new(0, math.min(pv.Y, c.MaxVerticalSpeed), 0)
					if (w - pv).Magnitude > EPSILON then
						p.AssemblyLinearVelocity = w
					end
				end
			end
			task.wait()
		end
		print(string.format("[RagdollCap] %s : fin du ragdoll à %.1f studs du départ (courbe)", label, d))
	end)
end

-- Surveille le ragdoll de `character` (racine `root`, départ = sa place à l'appel) tant que active() est vrai.
-- false : interrupteur coupé, rien n'est fait.
function RagdollCap.Watch(character: Model, root: BasePart, active: () -> boolean, label: string?): boolean
	if not RagdollCap.On() then
		return false
	end
	local start = root.Position
	local c = GlassThrow.RagdollCap
	local v0 = math.min(Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude, c.MaxHorizontalSpeed)
	if c.Falloff == "Curve" and v0 > EPSILON then
		watchCurve(character, root, active, label or character.Name, start, v0)
		return true
	end
	task.spawn(function()
		local braked, slowed = false, false
		while active() and character.Parent ~= nil and root.Parent ~= nil do
			local offset = root.Position - start
			local stop = Vector3.new(offset.X, 0, offset.Z).Magnitude >= GlassThrow.RagdollCap.MaxDistance
			if stop and not braked then
				braked = true
				print(string.format("[RagdollCap] %s : arrêté à %.1f studs du départ (plafond)", label or character.Name,
					Vector3.new(offset.X, 0, offset.Z).Magnitude))
			end
			for _, part in character:GetDescendants() do
				if part:IsA("BasePart") and not (part :: BasePart).Anchored then
					local p = part :: BasePart
					local v = p.AssemblyLinearVelocity
					local w = capped(v, stop)
					if (w - v).Magnitude > EPSILON then
						if not stop and not slowed then
							slowed = true
							print(string.format("[RagdollCap] %s : vitesse ramenée de %.1f à %.1f studs/s", label or character.Name,
								v.Magnitude, w.Magnitude))
						end
						p.AssemblyLinearVelocity = w
					end
				end
			end
			task.wait()
		end
	end)
	return true
end

return RagdollCap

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
-- API :
--   RagdollCap.On() -> boolean
--   RagdollCap.Clamp(velocity) -> Vector3                     plafond de vitesse (interrupteur coupé : inchangée)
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

-- Surveille le ragdoll de `character` (racine `root`, départ = sa place à l'appel) tant que active() est vrai.
-- false : interrupteur coupé, rien n'est fait.
function RagdollCap.Watch(character: Model, root: BasePart, active: () -> boolean, label: string?): boolean
	if not RagdollCap.On() then
		return false
	end
	local start = root.Position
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

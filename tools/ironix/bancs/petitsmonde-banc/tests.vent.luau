-- L-322 (b) : vrai WindSwayController sur la vraie déco du hub (decor.luau : 389 modèles, 793 parties, 6 067 pièces).
local LOW = false
local get = mountAll({
	["shared/Config/ProductIds"] = { IsDev = MODE ~= "prod", Environment = if MODE == "prod" then "Prod" else "Dev" },
	["client/Controllers/ShatterController"] = { IsLowEnd = function() return LOW end },
})
local Decor = newInstance("Folder", { Name = "Decor", Parent = Workspace })
local MODELS, REST = {}, {}
local totalParts, totalPieces = 0, 0
for x, y, z, pieces, parts in string.gmatch(DECOR, "(%-?%d+) (%-?%d+) (%-?%d+) (%d+) (%d+);") do
	x, y, z, pieces, parts = tonumber(x), tonumber(y), tonumber(z), tonumber(pieces), tonumber(parts)
	local m = newInstance("Model", { Name = "ENV_Nature_Test", PivotFrame = CFrame.new(x, y, z) })
	m:SetAttribute("SwayAngle", 4)
	m.PrimaryPart = box("Base", m, x, y + 0.25, z, 2, 0.5, 2)
	local swaying = {}
	for k = 1, pieces do
		local s = newInstance("Model", { Name = "Sway_" .. k, PivotFrame = CFrame.new(x + k * 0.7, y + 0.5, z) * CFrame.Angles(0, k, 0), Parent = m })
		for j = 1, parts // pieces + (if k <= parts % pieces then 1 else 0) do
			local p = box("P" .. j, s, x + k * 0.7 + 0.1 * j, y + 0.5 + j * 0.6, z, 0.5, 0.6, 0.5, { CanCollide = false, CanQuery = false })
			table.insert(swaying, p)
			REST[p] = p.CFrame
			totalParts += 1
		end
		totalPieces += 1
	end
	m.Parent = Decor
	addTag(m, "WindSway")
	table.insert(MODELS, { model = m, parts = swaying, at = Vector3.new(x, y, z) })
end
check(#MODELS == 389 and totalPieces == 793 and totalParts == 6067, `la déco relevée : {#MODELS} modèles, {totalPieces} parties, {totalParts} pièces`)
-- Un modèle dont une partie a une collision : jamais bougée.
local solid = MODELS[1].parts[1]

local MOVES, MOVED = 0, 0
getmetatable(game).__index = (function(old)
	return function(inst, key)
		if key == "BulkMoveTo" then
			return function(_, parts, frames, mode)
				check(#parts == #frames and mode == Enum.BulkMoveMode.FireCFrameChanged or false, "BulkMoveTo : autant de poses que de pièces")
				CHECKS -= 1 -- compté seulement s'il rate
				MOVES += 1
				MOVED += #parts
				for i, part in parts do
					part.CFrame = frames[i]
				end
			end
		end
		return old(inst, key)
	end
end)(getmetatable(game).__index)
local Controller = get("client/Controllers/WindSwayController")
Camera.CFrame = CFrame.lookAt(Vector3.new(-7, 12, 0), Vector3.new(-100, 5, 0)) -- au Spawn, vers les boutiques
local cost, frames = 0, 0
local function play(seconds)
	MOVES, MOVED, cost, frames = 0, 0, 0, 0
	for _ = 1, math.floor(seconds * 60) do
		local t = os.clock()
		stepFrame(1 / 60)
		cost += os.clock() - t
		frames += 1
	end
end
local function displaced()
	local parts, tilt = 0, 0
	local far = 0
	for _, entry in MODELS do
		for _, part in entry.parts do
			local rest, now = REST[part], part.CFrame
			local angle = math.acos(math.clamp(now.UpVector:Dot(rest.UpVector), -1, 1))
			if angle > 1e-6 or (now.Position - rest.Position).Magnitude > 1e-6 then
				parts += 1
				tilt = math.max(tilt, angle)
				far = math.max(far, (entry.at - Camera.CFrame.Position).Magnitude)
			end
		end
	end
	return parts, math.deg(tilt), far
end
Controller.Start()
play(4)
if not ON then
	check(MOVES == 0 and displaced() == 0 and Controller.GetStats().Tracked == 0, "coupé : rien ne bouge, rien n'est suivi")
	finish("vent")
	return
end
local parts, tilt, far = displaced()
check(parts > 0, `au Spawn : {parts} pièces balancent`)
check(tilt > 1 and tilt <= 6.001, `penchées de 6 degrés au plus ({string.format("%.2f", tilt)})`)
check(far <= 60, `à 60 studs de la caméra au plus ({string.format("%.1f", far)})`)
check(parts <= 400, `400 pièces au plus ({parts})`)
check(MOVES / 4 <= 31, `30 poses par seconde au plus ({MOVES / 4})`)
check(Controller.GetStats().Tracked == 389, "389 modèles suivis")
print(string.format("  mesure : au Spawn, %d pièces par pose, %d poses par seconde, %.3f ms par image (faux CFrame en Luau, plus lent que le vrai)", MOVED / MOVES, MOVES / 4, cost / frames * 1000))
-- Le pire point du hub relevé dans la place (938 pièces à 60 studs) : le plafond tient.
Camera.CFrame = CFrame.lookAt(Vector3.new(-219, 12, 135), Vector3.new(-219, 5, 235))
play(4)
parts, tilt, far = displaced()
check(parts <= 400 and parts > 200, `au pire point du hub : {parts} pièces, 400 au plus`)
check(MOVED / 4 <= 400 * 31, `{math.floor(MOVED / 4)} pièces par seconde, 12 400 au plus`)
print(string.format("  mesure : au pire point, %d pièces par pose, %.3f ms par image (faux CFrame)", MOVED / MOVES, cost / frames * 1000))
check(solid.Parent ~= nil and MODELS[1].model.PrimaryPart.CFrame.Position.X == -282, "la base ne bouge pas")
-- Loin du hub : repos exact, et plus aucune pose.
Camera.CFrame = CFrame.new(500, 10, 0)
play(1)
check(displaced() == 0, "caméra au loin : toutes les pièces à leur pose de repos")
play(1)
check(MOVES == 0, "caméra au loin : plus rien à poser")
-- Appareil faible, puis retour.
Camera.CFrame = CFrame.lookAt(Vector3.new(-7, 12, 0), Vector3.new(-100, 5, 0))
play(1)
check(displaced() > 0, "de retour : ça balance")
LOW = true
play(1)
check(displaced() == 0 and Controller.GetStats().Running == false, "qualité basse : tout au repos")
LOW = false
play(5)
check(displaced() == 0, "5 s après : toujours au repos (pas de clignotement)")
play(17)
check(displaced() > 0, "22 s après : ça reprend")
INPUT.PreferredInput = Enum.PreferredInput.Touch
play(1)
check(displaced() == 0, "écran tactile : tout au repos")
INPUT.PreferredInput = Enum.PreferredInput.KeyboardAndMouse
-- Partie avec une collision : jamais déplacée.
local extra = newInstance("Model", { Name = "ENV_Nature_Solide", PivotFrame = CFrame.new(-20, 0, 5) })
local swayer = newInstance("Model", { Name = "Sway_1", PivotFrame = CFrame.new(-20, 0, 5), Parent = extra })
local hard = box("P", swayer, -20, 2, 5, 1, 1, 1)
extra.Parent = Decor
addTag(extra, "WindSway")
play(2)
check(hard.CFrame.Position.Y == 2 and hard.CanCollide == true and Controller.GetStats().Tracked == 389, "une partie avec collision reste fixe et solide")
check(warnCount() == 0, "aucune erreur")
finish("vent")

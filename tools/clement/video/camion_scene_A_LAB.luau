-- camion_scene_A_LAB.luau : scène A du camion, « la caméra court jusqu'au camion » (choix de Clément, 23/12). LAB, Edit, sans Play.
-- Images fixes seulement. Tout est local, dans Workspace/_PROTO_CAMION ; rien d'existant n'est changé. Aucun son. Ne rien enregistrer.
-- Remplace camion_cutscene_LAB.luau (essais A, B, C). Zone : _G.CAMION_ZONE = n avant de lancer (3 sans rien).
--   return _G.CAMION.image(2.80)   -- fige l'instant 2,80 s et vise la caméra
--   return _G.CAMION.apres(1)      -- après la scène : 1 vers le camion, 2 dos au camion, 3 sur place
--   return _G.CAMION.nettoyer()    -- retire tout et remet la caméra

local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

assert(game.PlaceId == 97573431489081, "LAB seulement")
assert(not RunService:IsRunning(), "Edit seulement")

local ZONE = _G.CAMION_ZONE or 3 -- zone du camion dans l'essai
local NAME = "_PROTO_CAMION"
local UP = Vector3.new(0, 1, 0)

if _G.CAMION then _G.CAMION.nettoyer() end
assert(not workspace:FindFirstChild("_PROTO_CAMION"), "un ancien Workspace/_PROTO_CAMION traîne : voir la fiche, point 0")
local before = #workspace:GetDescendants()
local cam = workspace.CurrentCamera
local saved = { type = cam.CameraType, cf = cam.CFrame, fov = cam.FieldOfView, focus = cam.Focus }

local folder = Instance.new("Folder")
folder.Name = NAME
folder.Parent = workspace

-- Repères de la rue -------------------------------------------------------------------------------------------
local function live(instance)
	if not instance:IsDescendantOf(workspace) then return false end
	local p = instance
	while p and p ~= workspace do
		if p.Name:sub(1, 1) == "_" then return false end
		p = p.Parent
	end
	return true
end
local function zoneOf(i)
	while i and i ~= workspace do
		local z = i:GetAttribute("Zone")
		if z then return z end
		i = i.Parent
	end
	return nil
end
local function frameOf(i)
	if i:IsA("Attachment") then return i.WorldCFrame end
	if i:IsA("BasePart") then return i.CFrame end
	if i:IsA("Model") then return i:GetPivot() end
	return nil
end
local function tagged(tag, zone)
	local list = {}
	for _, i in CS:GetTagged(tag) do
		if live(i) and (zone == nil or zoneOf(i) == zone) then table.insert(list, i) end
	end
	return list
end

local gates = {}
for _, g in tagged("ZoneGate") do
	local z = zoneOf(g)
	if z then gates[z] = frameOf(g).Position end
end
assert(gates[1] and gates[ZONE], "ZoneGate 1 ou " .. ZONE .. " introuvable")
local last = 1
for z in gates do last = math.max(last, z) end
local corridor = (gates[last] - gates[1]) * Vector3.new(1, 0, 1)
corridor = corridor.Unit

local function ground(position, fallback)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { folder }
	local hit = workspace:Raycast(position + Vector3.new(0, 12, 0), Vector3.new(0, -80, 0), params)
	return hit and hit.Position.Y or fallback
end

local spawnPos, spawnLook
local spawns = tagged("TruckSpawn", ZONE)
if spawns[1] then
	local f = frameOf(spawns[1])
	spawnPos, spawnLook = f.Position, f.LookVector * Vector3.new(1, 0, 1)
else
	local stores = tagged("NPCStore", ZONE)
	assert(#stores > 0, "ni TruckSpawn ni NPCStore en zone " .. ZONE)
	local sum = Vector3.zero
	for _, s in stores do sum += frameOf(s).Position end
	spawnPos, spawnLook = sum / #stores, corridor
end
spawnPos = Vector3.new(spawnPos.X, ground(spawnPos, spawnPos.Y), spawnPos.Z)
spawnLook = spawnLook.Magnitude > 0.1 and spawnLook.Unit or corridor
local spawnCF = CFrame.lookAt(spawnPos, spawnPos + spawnLook)
local fwd, right = spawnCF.LookVector, spawnCF.RightVector

local function P(f, s, h) return spawnPos + fwd * f + right * s + UP * h end

local playerPos = gates[1] + corridor * 25 + corridor:Cross(UP) * 8
if _G.CAMION_JOUEUR then playerPos = spawnPos + corridor * _G.CAMION_JOUEUR end -- joueur n studs après le camion
playerPos = Vector3.new(playerPos.X, ground(playerPos, spawnPos.Y), playerPos.Z)

-- Camion ------------------------------------------------------------------------------------------------------
local function asset(name)
	for _, root in { game:GetService("ReplicatedStorage"), game:GetService("ServerStorage") } do
		local a = root:FindFirstChild("Assets")
		local m = a and a:FindFirstChild(name, true)
		if m then return m end
	end
	return nil
end

local function strip(model)
	local all = model:GetDescendants()
	table.insert(all, model)
	for _, i in all do
		for _, t in CS:GetTags(i) do CS:RemoveTag(i, t) end
		if i:IsA("LuaSourceContainer") or i:IsA("BillboardGui") or i:IsA("ProximityPrompt") or i:IsA("Sound") then
			i:Destroy()
		elseif i:IsA("BasePart") then
			i.Anchored, i.CanCollide, i.CanQuery, i.CanTouch = true, false, false, false
		elseif i:IsA("Humanoid") then
			i.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end
end

local template, templateName
for _, n in { "ENV_Event_Truck_Legendary", "ENV_Event_Truck_Epic", "ENV_Event_Truck" } do
	template = asset(n)
	if template then templateName = n break end
end
assert(template, "camion introuvable")
local truck = template:Clone()
truck.Name = "Camion"
strip(truck)
truck.Parent = folder

local pivot = truck:GetPivot()
local rel, driverParts = {}, {}
for _, d in truck:GetDescendants() do
	if d:IsA("BasePart") then rel[d] = pivot:ToObjectSpace(d.CFrame) end
	if d:IsA("Model") and d:FindFirstChildOfClass("Humanoid") then
		for _, p in d:GetDescendants() do
			if p:IsA("BasePart") or p:IsA("Decal") then driverParts[p] = p.Transparency end
		end
	end
end

local pieces = truck:FindFirstChild("Pieces", true) or truck
local function points()
	local list = {}
	for _, p in pieces:GetDescendants() do
		if p:IsA("BasePart") and driverParts[p] == nil and rel[p] then
			local h = p.Size / 2
			for _, x in { -1, 1 } do for _, y in { -1, 1 } do for _, z in { -1, 1 } do
				table.insert(list, rel[p] * Vector3.new(x * h.X, y * h.Y, z * h.Z))
			end end end
		end
	end
	return list
end
local function bounds(list)
	local lo, hi = Vector3.one * 1e9, -Vector3.one * 1e9
	for _, v in list do lo, hi = lo:Min(v), hi:Max(v) end
	return lo, hi
end

local side = Vector3.new(1, 0, 0) -- le toit tombe vers la droite du camion (ArriveTipSide = 1)
local lo, hi = bounds(points())
if hi.X - lo.X > hi.Y - lo.Y then -- modèle livré couché : on le redresse d'abord (côté du toit lu sur les conducteurs)
	local sum = 0
	for _, d in truck:GetDescendants() do
		if d.Name == "HumanoidRootPart" and rel[d] then sum += rel[d].UpVector.X end
	end
	local roof = sum < -0.5 and -side or side
	local far, low = -1e9, 1e9
	for _, v in points() do far, low = math.max(far, v:Dot(-roof)), math.min(low, v.Y) end
	local corner = -roof * far + UP * low
	local stand = CFrame.new(corner) * CFrame.fromAxisAngle(roof:Cross(UP).Unit, math.rad(90)) * CFrame.new(-corner)
	for p, r in rel do rel[p] = stand * r end
	lo, hi = bounds(points())
end
local shift = CFrame.new(-(lo.X + hi.X) / 2, -lo.Y, 0) -- pivot en bas, au centre
for p, r in rel do rel[p] = shift * r end
local upright = points()
lo, hi = bounds(upright)
local center = (lo + hi) / 2
local edge = Vector3.new(hi.X, lo.Y, 0)
local function turn(k)
	return CFrame.new(edge) * CFrame.fromAxisAngle(UP:Cross(side).Unit, math.rad(90) * k) * CFrame.new(-edge)
end
local fallen = {}
for _, v in upright do table.insert(fallen, turn(1) * v) end
local flo, fhi = bounds(fallen)
local recentre = -side * ((flo.X + fhi.X) / 2 - center.X)
local function fall(k) return CFrame.new(recentre * k) * turn(k) end

local doorPieces = {}
for _, n in { "RearDoor_L", "RearDoor_R" } do
	local door = truck:FindFirstChild(n, true)
	if door then
		local parts = {}
		for _, p in door.Parent:GetDescendants() do
			if p:IsA("BasePart") then table.insert(parts, p) end
		end
		table.insert(doorPieces, { door = door, parts = parts })
	end
end

-- Pose du camion : d = studs avant sa place, yaw = dérapage, k = bascule (0 debout, 1 couché), open = portes (deg)
local truckWorld = spawnCF
local function setTruck(d, yaw, k, open)
	truckWorld = spawnCF * CFrame.new(0, 0, d) * CFrame.new(center) * CFrame.Angles(0, yaw, 0) * CFrame.new(-center) * fall(k)
	for p, r in rel do p.CFrame = truckWorld * r end
	for p, t in driverParts do p.Transparency = k > 0.12 and 1 or t end
	if open > 0 then
		local boxCenter = truckWorld * center
		for _, item in doorPieces do
			local door = item.door
			local v = door.CFrame:VectorToObjectSpace(door.Position - boxCenter)
			local s, back = math.sign(v.X), math.sign(v.Z)
			local hinge = door.CFrame * Vector3.new(s * door.Size.X / 2, 0, 0)
			local rot = CFrame.new(hinge) * CFrame.fromAxisAngle(door.CFrame.UpVector, math.rad(open) * s * back) * CFrame.new(-hinge)
			for _, p in item.parts do p.CFrame = rot * p.CFrame end
		end
	end
end

-- Colis qui cognent au seuil des portes, sans sortir (les vrais modèles BOX_) ----------------------------------
local crates, crateNames = {}, {}
for _, n in { "BOX_Rare", "BOX_Rare", "BOX_Epic", "BOX_Legendary" } do
	local m = asset(n)
	if m and m:IsA("Model") then
		local c = m:Clone()
		strip(c)
		local size = c:GetExtentsSize()
		c:ScaleTo(c:GetScale() * 4 / math.max(size.X, size.Y, size.Z))
		c.Parent = folder
		table.insert(crates, c)
		table.insert(crateNames, n)
	end
end
local function setCrates(u) -- u : 0 cachées, 0 à 1 le choc
	local back = -truckWorld.LookVector
	local mouth = truckWorld * Vector3.new(center.X, 10.15, hi.Z) -- milieu de la caisse
	local lateral = truckWorld.LookVector:Cross(UP).Unit
	for i, c in crates do
		if u <= 0 then
			c:PivotTo(CFrame.new(spawnPos - UP * 60))
		else
			local row = i <= 2 and 0 or 1
			local hop = math.abs(math.sin(math.pi * u * (1.5 + i * 0.35))) * (1.2 - u * 0.8)
			local p = mouth - back * (3.8 - u * 1.4) + lateral * ((i % 2 == 0) and 2.4 or -2.4)
			c:PivotTo(CFrame.new(p.X, spawnPos.Y + 3.3 + row * 4.3 + hop, p.Z) * CFrame.Angles(0.1 * hop, 0.5 * i, 0.08 * hop * (i - 2)))
		end
	end
end

-- Fumée de l'accident (vraie particule, posée en local : visible même quand le camion n'est pas streamé) ----------
local smokePart = Instance.new("Part")
smokePart.Name, smokePart.Transparency, smokePart.Size = "Fumee", 1, Vector3.new(4, 1, 4)
smokePart.Anchored, smokePart.CanCollide, smokePart.CanQuery = true, false, false
smokePart.CFrame = CFrame.new(P(4, 0, 10))
smokePart.Parent = folder
local smoke = Instance.new("ParticleEmitter")
smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
smoke.Color = ColorSequence.new(Color3.fromRGB(255, 122, 20), Color3.fromRGB(255, 176, 92)) -- orange : jamais confondue avec le volcan
smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 5), NumberSequenceKeypoint.new(1, 26) })
smoke.Lifetime, smoke.Rate, smoke.Speed = NumberRange.new(7, 8), 5, NumberRange.new(12, 15)
smoke.SpreadAngle = Vector2.new(7, 7)
smoke.Rotation, smoke.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-15, 15)
smoke.LightInfluence = 0.5
smoke.EmissionDirection = Enum.NormalId.Top
smoke.Parent = smokePart
local smokeShown = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.45), NumberSequenceKeypoint.new(1, 1) })
local function setSmoke(on) smoke.Transparency = on and smokeShown or NumberSequence.new(1) end
setSmoke(false)

local beacon = truck:FindFirstChild("Beacon", true)
local beaconLight
if beacon and beacon:IsA("BasePart") then
	beaconLight = Instance.new("PointLight")
	beaconLight.Color, beaconLight.Range, beaconLight.Brightness = Color3.fromRGB(255, 140, 26), 26, 0
	beaconLight.Parent = beacon
end
local function setBeacon(t)
	if beaconLight then beaconLight.Brightness = (t % 0.4 < 0.2) and 5 or 0.3 end
end

-- Joueur témoin -------------------------------------------------------------------------------------------------
local avatarOk, avatar = pcall(function()
	return Players:CreateHumanoidModelFromUserId(game:GetService("StudioService"):GetUserId())
end)
if avatarOk and avatar then
	strip(avatar)
	avatar.Name = "Joueur"
	avatar.Parent = folder
end
local function setPlayer(pos, look)
	if avatarOk and avatar then
		avatar:PivotTo(CFrame.lookAt(pos + UP * 3, pos + UP * 3 + look))
	end
end

-- Arrivée : les mêmes formules et valeurs que le jeu (Config/TruckEvent, map courte) ------------------------------
local DIST, DRIVE, SKID, TIP, SETTLE = 49, 1.274, 0.381, 0.55, 0.3
local function arrival(age) -- renvoie d, yaw, k
	local speed = DIST / (DRIVE + SKID / 2)
	local skidDist = speed * SKID / 2
	local t = math.max(age, 0)
	if t < DRIVE then return skidDist + speed * (DRIVE - t), 0, 0 end
	t -= DRIVE
	if t < SKID then
		local k = t / SKID
		return skidDist - speed * SKID * (k - k * k / 2), math.rad(20) * math.sin(math.pi * k), 0
	end
	t -= SKID
	if t < TIP then local k = t / TIP return 0, 0, k * k end
	t -= TIP
	if t < SETTLE then return 0, 0, 1 - (5 / 90) * math.sin(math.pi * t / SETTLE) end
	return 0, 0, 1
end
local IMPACT = DRIVE + SKID + TIP

-- Caméras de la scène A (mêmes instants et mêmes places que P/camion/film_A.mp4) ----------------------------------
local droite = corridor:Cross(UP)
local signe = spawnLook:Dot(droite) >= 0 and 1 or -1 -- la caméra reste du côté d'où vient le camion
local function C(x, h, z) return spawnPos + corridor * x + UP * h + droite * (z * signe) end
local gatePoint = Vector3.new(gates[ZONE].X, spawnPos.Y, gates[ZONE].Z)
local PLAYER = { eye = playerPos - corridor * 29 + UP * 13.5, at = playerPos + corridor * 50 + UP * 18.5, fov = 65 }
local RECUL = { eye = playerPos - corridor * 31.5 + UP * 14.2, at = playerPos + corridor * 50 + UP * 19.5, fov = 65 }
local RETARD = IMPACT - 2.15 -- le film touche le sol à 2,15 s, le jeu à IMPACT
local PLANS = {
	{ t = 1.25, eye = C(-46, 8.5, -10), at = C(10, 13.5, 0), fov = 64 },
	{ t = 2.05 + RETARD, eye = C(-42, 9.5, -13), at = C(-2, 11, -2), fov = 60 },
	{ t = 2.45 + RETARD, eye = C(-39, 12, -14), at = C(-6, 9.2, -3.5), fov = 56 },
	{ t = 3.95 + RETARD, eye = C(-36, 11.5, -14), at = C(-6, 9, -3.5), fov = 53 },
}
local FIN = 4.5 + RETARD
local COURSE = 400 -- studs parcourus au plus ; au-delà, saut au milieu de la course, quand la caméra va le plus vite

local function doux(u) u = math.clamp(u, 0, 1) return u * u * (3 - 2 * u) end
local function tresDoux(u) u = math.clamp(u, 0, 1) return u * u * u * (u * (6 * u - 15) + 10) end
local function entre(a, b, u) return a.eye:Lerp(b.eye, u), a.at:Lerp(b.at, u), a.fov + (b.fov - a.fov) * u end

local function tourne(v, a) -- rotation à plat
	local c, n = math.cos(a), math.sin(a)
	return Vector3.new(v.X * c + v.Z * n, v.Y, v.Z * c - v.X * n)
end

local function cameraAt(t)
	local b = PLANS[1]
	local loin = (b.eye - RECUL.eye):Dot(corridor)
	if t <= 1.25 then
		if loin > 0 and loin <= COURSE then
			if t <= 0.28 then return entre(PLAYER, RECUL, doux(t / 0.28)) end
			return entre(RECUL, b, tresDoux((t - 0.28) / 0.97))
		end
		-- Joueur plus loin que le camion : demi-tour lisse autour de lui, un peu plus haut, puis la course.
		local tour = loin > 0 and 0 or math.pi
		local fin = loin > 0 and 0.28 or 0.5
		local k = doux(t / fin)
		local e, c, f = entre(PLAYER, RECUL, k)
		local eye = playerPos + tourne(e - playerPos, tour * k) + UP * (tour > 0 and 6 * math.sin(math.pi * k) or 0)
		local look = tourne((c - e).Unit, tour * k)
		if t <= fin then return eye, eye + look * 60, f end
		-- Course : 200 studs devant le joueur, saut, 200 studs dans la rue du camion. Le regard est le même à l'écran
		-- des deux côtés du saut (droit devant), donc rien ne se retourne.
		local u = tresDoux((t - fin) / (1.25 - fin))
		local but = (b.at - b.eye).Unit
		if u < 0.5 then
			look = look:Lerp(tourne(but, tour), doux(u * 2)).Unit
			return eye + tourne(corridor, tour) * COURSE * u, eye + tourne(corridor, tour) * COURSE * u + look * 60, f + (b.fov - f) * u
		end
		local o = b.eye - corridor * COURSE * (1 - u)
		return o, o + but * (b.at - b.eye).Magnitude, b.fov
	end
	for i = 1, #PLANS - 1 do
		if t <= PLANS[i + 1].t then return entre(PLANS[i], PLANS[i + 1], doux((t - PLANS[i].t) / (PLANS[i + 1].t - PLANS[i].t))) end
	end
	-- retour : la caméra recule jusqu'au joueur ; loin, elle saute au milieu et arrive par la rue devant lui, déjà dans le sens de son regard
	local u, a = tresDoux((t - PLANS[4].t) / 0.55), PLANS[4]
	if loin > 0 and loin <= COURSE then return entre(a, PLAYER, u) end
	if u < 0.5 then
		local eye = a.eye - corridor * COURSE * u + UP * 6 * u
		local look = (a.at - a.eye).Unit:Lerp((PLAYER.at - PLAYER.eye).Unit, doux(u * 2)).Unit
		return eye, eye + look * 60, a.fov + (PLAYER.fov - a.fov) * u * 2
	end
	return PLAYER.eye + corridor * COURSE * (1 - u), PLAYER.at + corridor * COURSE * (1 - u), PLAYER.fov
end

local function aim(eye, at, fov)
	cam.CameraType = Enum.CameraType.Scriptable
	cam.CFrame = CFrame.lookAt(eye, at)
	cam.FieldOfView = fov
	cam.Focus = CFrame.new(at)
end

local function report(label)
	local vp = cam.ViewportSize
	local function screen(world)
		local v = cam:WorldToViewportPoint(world)
		return string.format("%.3f,%.3f,%s", v.X / vp.X, v.Y / vp.Y, v.Z > 0 and "devant" or "derriere")
	end
	return string.format("%s | camion %s | fumee %s | joueur %s | arche %s | distance %d | vue %dx%d",
		label, screen(truckWorld * center), screen(P(4, 0, 48)), screen(playerPos + UP * 6), screen(gatePoint + UP * 30),
		math.floor((spawnPos - playerPos).Magnitude), vp.X, vp.Y)
end

local function state(t)
	local d, yaw, k = arrival(t)
	local ouvre, claque = 2.4 + RETARD, 3.15 + RETARD
	local open = math.clamp((t - ouvre) / 0.2, 0, 1) - math.clamp((t - claque) / 0.1, 0, 1)
	setTruck(d, yaw, k, open * 100)
	setCrates(open > 0 and math.clamp((t - ouvre - 0.08) / 0.45, 0, 1) or 0)
	setSmoke(t >= IMPACT - 0.1)
	setBeacon(t)
end

local api = {}

function api.image(t)
	setPlayer(playerPos, corridor)
	state(t)
	aim(cameraAt(t))
	return report("A " .. t)
end

function api.apres(n)
	setCrates(0)
	setSmoke(true)
	setBeacon(0)
	setTruck(0, 0, 1, 0)
	if n == 1 then -- le joueur regarde la rue : fumée au-dessus des toits
		setPlayer(playerPos, corridor)
		aim(PLAYER.eye, PLAYER.at, 65)
	elseif n == 2 then -- il regarde ailleurs : la flèche au bord de l'écran
		setPlayer(playerPos, -corridor)
		aim(playerPos + corridor * 16 + UP * 9, playerPos - corridor * 30 + UP * 3, 70)
	else -- arrivé sur place
		local near = P(-30, -7, 0)
		setPlayer(near, fwd)
		aim(P(-48, -9, 11), P(0, 5, 5), 70)
	end
	return report("apres " .. n)
end

function api.nettoyer()
	folder:Destroy()
	cam.CameraType, cam.FieldOfView = saved.type, saved.fov
	cam.CFrame, cam.Focus = saved.cf, saved.focus
	_G.CAMION = nil
	return "retiré ; identique : " .. tostring(#workspace:GetDescendants() == before)
end

_G.CAMION = api
setPlayer(playerPos, corridor)
setTruck(0, 0, 0, 0)
setCrates(0)
return string.format("pret : modele %s, zone %d, TruckSpawn %d, portes %d/2, colis %s, avatar %s, distance %d",
	templateName, ZONE, #spawns, #doorPieces, table.concat(crateNames, "+"), tostring(avatarOk),
	math.floor((spawnPos - playerPos).Magnitude))

-- Banc cachettejour : voir run.sh. Vrais GuardService, StoreHeistService, WindowService (harnais du banc zonelight). Vigile de ronde du
-- 1er magasin posé au centre, tourné vers la vitrine (−Z), passé en zone 3 (portée 13,33) comme dans le banc zonelight.
local S = A193_SCENARIO
local F = sharedModule("Config/Features")
local Heist = serverModule("StoreHeistService")
local MESSAGE = "The guard's light is on you! Hide before opening."

local live = F.StoreStealth and F.GuardAlert and F.GuardZoneLight and F.GuardSightRadiusV2 and F.NpcWindowRegen and F.StoreReentryFree
	and F.GuardStoreCatch and F.GuardLostSearch and F.GuardSignsV2 and F.GuardInspect and F.ShortCorridor
check(live == true, "0 les interrupteurs du fichier, allumés comme dans le jeu")
advance(3)
local box = STORE_A:FindFirstChild("Bounds")
local center = box.Position
local model = nil
for _, m in Workspace:FindFirstChild("ActiveGuards"):GetChildren() do
	local r = m:FindFirstChild("HumanoidRootPart")
	if r and m:GetAttribute("GuardPatrol") == true and math.abs(r.Position.X - center.X) <= box.Size.X / 2 and math.abs(r.Position.Z - center.Z) <= box.Size.Z / 2 then
		model = m
	end
end
assert(model, "aucun vigile de ronde dans le 1er magasin")
local root = model:FindFirstChild("HumanoidRootPart")
local gy = root.Position.Y
local frozen = CFrame.lookAt(Vector3.new(center.X, gy, center.Z), Vector3.new(center.X, gy, center.Z - 10))
local freeze = true
local before = BEFORE_FRAME
BEFORE_FRAME = function(dt)
	before(dt)
	if freeze and model.Parent then
		root.CFrame = frozen
	end
end
for guard in Guard._AlertGauges do
	if guard.model == model then
		guard.zone = 3
	end
end
advance(0.5)
local range = model:GetAttribute("GuardLightRange")
check(type(range) == "number" and math.abs(range - 13.3333) < 0.001, "0b lampe de la zone 3 : 13,33 studs (" .. tostring(range) .. ")")

local P = thief(speedFor(30))
ensureOpen(P, STORE_A)
local brokeAt = now()
local y = rootOf(P).Position.Y
local window = STORE_A:FindFirstChild("Window")
local behind = Vector3.new(center.X, y, center.Z + 7)
local front = Vector3.new(center.X, y, center.Z - 7)
local SIGN = sharedModule("WitnessGauge").SignAttributes(P.UserId)
local function sign()
	return model:GetAttribute(SIGN)
end
local function chased()
	return chaserOf(P) ~= nil or Guard.IsChased(P) == true
end
local function inside()
	local p = box.CFrame:Inverse() * rootOf(P).Position
	return math.abs(p.X) <= box.Size.X / 2 and math.abs(p.Z) <= box.Size.Z / 2
end
local function caught() -- éjecté par une capture : hors du magasin sans avoir bougé
	return not inside()
end
local function count(name, to, first)
	local n = 0
	for _, e in REMOTE_LOG do
		if e.name == name and (to == nil or e.to == to) and (first == nil or e.args[1] == first) then
			n += 1
		end
	end
	return n
end
local function wall(height, size)
	local floorY = y - (humanoidOf(P).HipHeight + rootOf(P).Size.Y / 2)
	return make("Part", { Name = "Obstacle", Anchored = true, CanCollide = true, CanQuery = true, Size = Vector3.new(10, height, 1),
		CFrame = CFrame.new(center.X, floorY + height / 2, center.Z - 3.5) }, STORE_A)
end
local function until_(seconds, fn)
	local t0 = now()
	while now() - t0 < seconds do
		advance(FRAME)
		if fn() then
			return now() - t0
		end
	end
	return nil
end

if S == "mur" then
	local w = wall(20)
	place(P, front, Vector3.new(0, 0, 1))
	local seen = until_(3, function()
		return sign() == "Spotted" or chased() or Guard.IsInGuardLight(P, STORE_A) == true
	end)
	check(seen == nil and inside(), "M1 corps entier derrière un mur à 7 studs devant lui, 3 s : ni vu, ni éclairé, ni poursuivi (" .. fmt(seen) .. ")")
	w:Destroy()
	seen = until_(1, function()
		return sign() == "Spotted"
	end)
	check(seen ~= nil, "M2 mur retiré : repéré (« ! ») en moins d'une seconde (" .. fmt(seen) .. " s)")
	-- Comptoir bas, un autre joueur jamais vu : torse au-dessus.
	place(P, OUT)
	advance(0.5)
	local Q = thief(speedFor(30))
	place(Q, behind, Vector3.new(0, 0, -1))
	advance(0.5)
	wall(2.2)
	place(Q, front, Vector3.new(0, 0, 1))
	local lit = until_(1, function()
		return Guard.IsInGuardLight(Q, STORE_A) == true
	end)
	check(lit ~= nil, "M3 comptoir de 2,2 studs : le torse dépasse, il est éclairé (" .. fmt(lit) .. " s)")
elseif S == "ouvrir" or S == "ouvrirloin" then
	local slotName = string.format("ShelfSlot_%02d", fullSlot(STORE_A) or 1)
	local at = STORE_A:FindFirstChild(slotName, true).WorldPosition
	local slotId = nil
	for _, b in shelfBoxes(STORE_A) do
		if b:GetAttribute("Slot") == slotName then
			slotId = b:GetAttribute("SlotId")
		end
	end
	local spot = Vector3.new(at.X, y, at.Z + (if at.Z > 0 then -3 else 3))
	local away = (Vector3.new(center.X, y, center.Z) - spot) * Vector3.new(1, 0, 1)
	local distance = if S == "ouvrir" then 7 else 17
	local eye = spot + away.Unit * distance
	frozen = CFrame.lookAt(Vector3.new(eye.X, gy, eye.Z), Vector3.new(spot.X, gy, spot.Z))
	place(P, spot, away.Unit * -1)
	advance(0.3)
	fireAs(P, "OpenShelfBox", slotId, "Begin")
	flush()
	advance(1.2) -- maintien fini (il expire au-delà)
	fireAs(P, "OpenShelfBox", slotId, "End")
	flush()
	advance(0.3)
	local told, opened = count("Notify", P, MESSAGE), count("RevealStarted", nil, nil)
	print(string.format("  mesure %s : vigile à %d studs, message %d, ouvertures %d", S, distance, told, opened))
	if S == "ouvrir" then
		check(slotId ~= nil and told == 1 and opened == 0, "O1 sous sa lampe, à 7 studs : ouverture refusée, un message")
	else
		check(slotId ~= nil and told == 0 and Guard.IsInGuardLight(P, STORE_A) ~= true, "O2 à 17 studs, au-delà des 13,33 de la zone 3 : pas éclairé, aucun message")
		check(opened >= 1, "O3 l'ouverture part")
	end
elseif S == "cachette" then
	place(P, behind, Vector3.new(0, 0, -1))
	local rebuilt, seen, thrown = nil, nil, nil
	local left = (STORE_A:GetAttribute("WindowRegenAt") or math.huge) - Workspace:GetServerTimeNow() + now() - brokeAt -- décompte publié
	while now() - brokeAt < 40 do
		advance(FRAME)
		rebuilt = rebuilt or (if window:GetAttribute("Broken") ~= true then now() - brokeAt else nil)
		seen = seen or (if chased() or sign() == "Spotted" then now() - brokeAt else nil)
		thrown = thrown or (if not inside() then now() - brokeAt else nil)
	end
	print(string.format("  mesure cachette : vitrine refaite à %s s, vu à %s, sorti de force à %s", fmt(rebuilt), fmt(seen), fmt(thrown)))
	check(rebuilt ~= nil and math.abs(rebuilt - left) <= 0.3, "C1 vitrine refaite à la fin du décompte, lui dedans (" .. fmt(rebuilt) .. " s, publié " .. fmt(left) .. ")")
	check(seen == nil, "C2 caché derrière le vigile 40 s, chrono fini : ni vu, ni poursuivi")
	check(thrown == nil, "C3 jamais sorti de force")
	check(P:GetAttribute("StealthStore") == Heist.GetStoreId(STORE_A), "C4 StealthStore = le magasin")
	place(P, OUT)
	check(until_(5, chased) == nil, "C5 sorti les mains vides sans avoir été vu : aucune poursuite")
	check(P:GetAttribute("StealthStore") == nil, "C6 StealthStore retiré à la sortie")
elseif S == "recherche" then
	local shelf = make("Part", { Name = "Rayon", Anchored = true, CanCollide = true, CanQuery = true, Size = Vector3.new(2, 6.7, 13),
		CFrame = CFrame.new(center.X + 8, 3.35, center.Z - 5.5) }, STORE_A)
	place(P, behind, Vector3.new(0, 0, -1))
	advance(0.5)
	place(P, front, Vector3.new(0, 0, 1))
	local spotted = until_(1, function()
		return sign() == "Spotted"
	end)
	check(spotted ~= nil, "R1 à découvert à 7 studs : « ! » (" .. fmt(spotted) .. " s)")
	freeze = false
	place(P, Vector3.new(center.X + 11.5, y, center.Z - 7), Vector3.new(0, 0, 1)) -- derrière le rayon
	local lost = until_(2, function()
		return sign() == "Lost"
	end)
	check(lost ~= nil, "R2 caché derrière un rayon : perdu, « ? » (" .. fmt(lost) .. " s)")
	local came, touched, calm = math.huge, false, nil
	local t0 = now()
	while now() - t0 < 14 do
		advance(FRAME)
		came = math.min(came, ((root.Position - front) * Vector3.new(1, 0, 1)).Magnitude)
		touched = touched or chased() or caught()
		if calm == nil and sign() ~= "Lost" and sign() ~= "Spotted" then
			calm = now() - t0
		end
	end
	print(string.format("  mesure recherche : venu à %.1f studs du dernier endroit vu ; calme après %s s ; signe %s", came, fmt(calm), tostring(sign())))
	check(came <= 4, "R3 il va voir le dernier endroit où il l'a vu")
	check(calm ~= nil, "R4 rien trouvé : le « ? » se vide, il abandonne")
	check(not touched and inside(), "R5 resté caché : ni poursuivi, ni attrapé")
	check(model:GetAttribute("GuardPatrol") == true, "R6 il reprend sa ronde")
	shelf:Destroy()
end
freeze = false

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

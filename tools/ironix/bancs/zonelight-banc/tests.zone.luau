-- Banc zonelight (L-941, lot G du 16/12 ; Cantin : la lampe des vigiles de jour selon la zone). Harnais du banc vol-simple
-- (vrai GuardService, ronde, alerte, braquage sous surveillance, cône du serveur = cône vu ; lampe en main coupée :
-- lentille au centre du HumanoidRootPart). Collé après les aides de tests.a249.luau et tests.luau d'a193. Portée commune :
-- 25 (GuardSightRadiusV2 allumé par prezone.luau dans toutes les passes). Attentes en littéraux (jamais recalculées).
--   calcul / calculcoupe   Guard/DayAlert.ZoneRange, Sync (attribut GuardLightRange), InCone, Shared/GuardLightCone
--                          (RangeOf, Beam, Touch, Fan) : 0, 5, 10, 15, 20, 25 ; coupé : portée commune partout
--   zone1 / zone1coupe     1er magasin en zone 1, vigile de ronde figé face au joueur à 7 studs : allumé, sans lampe
--                          (jauge jamais remplie, pas de poursuite, IsInGuardLight faux, lumières éteintes, pas de cône
--                          chez le client) ; coupé : repéré, IsInGuardLight vrai, cône dessiné (comme avant)
--   prise / prisecoupe     objet pris sur le rayon en zone 1 sous ses yeux : allumé, pas vu, le vigile part à la sortie du
--                          porteur (ChaseOnStoreExit, la règle d'un objet pris sans être vu) ; coupé : vu, il part tout de suite
--   prisedirect            allumé, ChaseOnStoreExit coupé : il part dès la prise (ChaseOnTake), zone 1 comprise
--   zone3                  2e magasin construit en zone 3 : son vigile porte la portée 10 (zone lue à son apparition) ;
--                          le vigile du 1er magasin (zone 1, la vitrine du harnais se casse d'un coup) passé en zone 3
--                          dans son enregistrement : à 13 studs pas vu, à 7 studs vu ; faisceau et tache dans les 10 studs
local ST = A193_SCENARIO
local ON = ZL_ON == true
local BASE = if string.sub(ST, -5) == "coupe" then string.sub(ST, 1, -6) else ST
local FeaturesCfg = sharedModule("Config/Features")
local GuardsCfg = sharedModule("Config/Guards")
local Alert = Guard._DayAlert
local Cone = sharedModule("GuardLightCone")
local ATTR = "GuardLightRange"

-- Le vrai CFrame.fromMatrix n'est pas dans le faux Roblox (comme le banc cône) : la place seule suffit aux contrôles d'ici.
if CFrame.fromMatrix == nil then
	CFrame.fromMatrix = function(pos)
		return CFrame.new(pos)
	end
end

local function near(a, b, eps)
	return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= (eps or 1e-6)
end
local function fmtn(v)
	return if type(v) == "number" then string.format("%.3f", v) else tostring(v)
end

check(FeaturesCfg.GuardZoneLightDev == true and (FeaturesCfg.GuardZoneLight == true) == ON,
	"U0 GuardZoneLightDev à true dans le fichier ; GuardZoneLight " .. (if ON then "allumé par le banc" else "à false (fichier)"))
check(FeaturesCfg.ChaseOnStoreExit == (BASE == "prise"), "U3 ChaseOnStoreExit " .. (if BASE == "prise" then "allumé (comme dans le jeu)" else "coupé (copie du banc)"))
check(GuardsCfg.Alert.Range == 25 and GuardsCfg.ZoneLight ~= nil and GuardsCfg.ZoneLight.LastZone == 6,
	"U1 portée commune 25 (GuardSightRadiusV2), Guards.ZoneLight.LastZone = 6")
check(Alert ~= nil and type(Alert.ZoneRange) == "function" and type(Cone.RangeOf) == "function", "U2 Guard/DayAlert.ZoneRange et Shared/GuardLightCone.RangeOf présents")

---------------------------------------------------------------- calculs
if BASE == "calcul" and Alert then
	local want = { 0, 5, 40 / 3, 15, 20, 25 } -- Cantin 16/12 : zone 3 un tiers plus loin
	for z = 1, 6 do
		local r = Alert.ZoneRange(z)
		if ON then
			check(near(r, want[z]), string.format("Z1 zone %d : portée %d (%s)", z, want[z], fmtn(r)))
		else
			check(r == nil, string.format("Z1 coupé, zone %d : portée commune (nil ; %s)", z, fmtn(r)))
		end
	end
	check(Alert.ZoneRange(0) == nil and Alert.ZoneRange(7) == nil and Alert.ZoneRange(nil) == nil and Alert.ZoneRange(2.5) == nil,
		"Z2 zone inconnue (0, 7, nil, 2,5) : portée commune")

	-- Jauge d'un vigile posé ici (lampe du code, sans lampe en main).
	local m = make("Model", { Name = "ZoneLightGuard" }, Workspace)
	make("Part", { Name = "HumanoidRootPart", Anchored = true, Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(0, 3, 300) }, m)
	make("Part", { Name = "Head", Anchored = true, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(0, 4.5, 300) }, m)
	local g = Alert.New(m)
	Alert.Sync(g, true, 1)
	if ON then
		check(m:GetAttribute(ATTR) == 0 and Alert.Dark(g) == true and Alert.Range(g) == 0, "Z3 zone 1 : attribut GuardLightRange 0, sans lampe")
		Alert.Set(g, "Call", Alert.ServerNow())
		check(g.lampOn == false, "Z4 zone 1 : lampe éteinte même en poursuite (« ! »)")
		Alert.Set(g, "Stroll", Alert.ServerNow())
		Alert.Sync(g, true, 4)
		check(m:GetAttribute(ATTR) == 15 and Alert.Dark(g) == false and Alert.Range(g) == 15, "Z5 zone 4 : attribut 15 (" .. fmtn(m:GetAttribute(ATTR)) .. ")")
		Alert.Set(g, "Call", Alert.ServerNow())
		local light = m:FindFirstChild("AlertLamp_Code", true)
		check(g.lampOn == true and light ~= nil and light.Range == 15 and light.Enabled == true, "Z6 zone 4, « ! » : lampe du code allumée, Range 15")
		Alert.Set(g, "Stroll", Alert.ServerNow())
		Alert.Sync(g, true, nil)
		check(m:GetAttribute(ATTR) == nil and Alert.Range(g) == 25, "Z7 zone inconnue : attribut retiré, portée 25")
	else
		check(m:GetAttribute(ATTR) == nil and Alert.Dark(g) == false and Alert.Range(g) == 25, "Z3 coupé : pas d'attribut, portée 25 (comme avant)")
		Alert.Set(g, "Call", Alert.ServerNow())
		local light = m:FindFirstChild("AlertLamp_Code", true)
		check(g.lampOn == true and light ~= nil and light.Range == 25, "Z4 coupé, zone 1 : lampe allumée en poursuite, Range 25 (comme avant)")
		Alert.Set(g, "Stroll", Alert.ServerNow())
	end
	Alert.Sync(g, true, 4)
	Alert.Clear(g)
	check(m:GetAttribute(ATTR) == nil, "Z8 Clear : attribut retiré")
	m:Destroy()

	-- Cône du serveur et du client, portée donnée.
	local look = Vector3.new(0, 0, -1)
	check(Alert.InCone(look, Vector3.new(0, 0, -9), 10) == true and Alert.InCone(look, Vector3.new(0, 0, -11), 10) == false,
		"Z9 DayAlert.InCone portée 10 : à 9 studs dedans, à 11 dehors")
	check(Alert.InCone(look, Vector3.new(0, 0, -24)) == true and Alert.InCone(look, Vector3.new(0, 0, -26)) == false,
		"Z10 DayAlert.InCone sans portée : 25 (comme avant)")
	check(near(Cone.Beam(nil, false, 10), 10) and near(Cone.Beam(nil, false), 25), "Z11 GuardLightCone.Beam : 10 avec la portée 10, 25 sans")
	check(Cone.Touch(look, Vector3.new(0, 0, -11.5), true, 1, 1, 10) == true and Cone.Touch(look, Vector3.new(0, 0, -12.5), true, 1, 1, 10) == false
		and Cone.Touch(look, Vector3.new(0, 0, -12.5), true, 1, 1) == true, "Z12 GuardLightCone.Touch (marges 1 + 1) : portée 10 → 12 studs ; sans portée : 25")
	local fan = Cone.Fan(Vector3.new(0, 3, 0), look, 0, { 2.5 }, true, 15, function()
		return nil
	end, nil, 10)
	local maxOf = 0
	for _, ray in fan do
		maxOf = math.max(maxOf, ray.max)
	end
	check(#fan > 0 and maxOf <= 10 + 1e-6 and maxOf > 9.9, "Z13 GuardLightCone.Fan portée 10 : tache jusqu'à " .. fmtn(maxOf) .. " studs")
	local tagged = make("Model", { Name = "RangeOfProbe" }, Workspace)
	local r0 = Cone.RangeOf(tagged)
	tagged:SetAttribute(ATTR, 15)
	local r1 = Cone.RangeOf(tagged)
	tagged:SetAttribute(ATTR, 0)
	local r2 = Cone.RangeOf(tagged)
	check(r0 == 25 and r1 == 15 and r2 == 0, "Z14 GuardLightCone.RangeOf : sans attribut 25, puis 15, puis 0")
	tagged:Destroy()
end

---------------------------------------------------------------- vrai GuardService : le vigile de ronde du 1er magasin
local function patrollerOf(store)
	local active = Workspace:FindFirstChild("ActiveGuards")
	local box = store:FindFirstChild("Bounds")
	for _, m in (if active then active:GetChildren() else {}) do
		local r = m:FindFirstChild("HumanoidRootPart")
		if r and m:GetAttribute("GuardPatrol") == true then
			local p = box.CFrame:Inverse() * r.Position
			if math.abs(p.X) <= box.Size.X / 2 + 0.5 and math.abs(p.Z) <= box.Size.Z / 2 + 0.5 then
				return m
			end
		end
	end
	return nil
end
local function own(model, player)
	local id = player.UserId
	local fill, rate, at = model:GetAttribute("WitnessFill_" .. id), model:GetAttribute("WitnessRate_" .. id), model:GetAttribute("WitnessAt_" .. id)
	if type(fill) ~= "number" or type(rate) ~= "number" or type(at) ~= "number" then
		return 0, 0
	end
	return math.clamp(fill + rate * math.max(Workspace:GetServerTimeNow() - at, 0), 0, 1), rate
end
local function gaugeOf(model)
	for guard, gauge in Guard._AlertGauges do
		if guard.model == model then
			return gauge
		end
	end
	return nil
end
local function litLights(model)
	local n = 0
	for _, d in model:GetDescendants() do
		if d:IsA("Light") and d.Enabled == true then
			n += 1
		end
	end
	return n
end

if BASE ~= "calcul" then
	check(STORE_A:GetAttribute("Zone") == 1 and STORE_B:GetAttribute("Zone") == (if BASE == "zone3" then 3 else 1),
		"A0 1er magasin en zone 1, 2e en zone " .. tostring(STORE_B:GetAttribute("Zone")))
	advance(3)
	local model = patrollerOf(STORE_A)
	check(model ~= nil, "A1 un vigile de ronde dans le 1er magasin")
	if model then
		local root = model:FindFirstChild("HumanoidRootPart")
		local box = STORE_A:FindFirstChild("Bounds")
		local center = box.Position
		local gy = root.Position.Y
		local G = Vector3.new(center.X, gy, center.Z + 8)
		local frozen = CFrame.lookAt(G, G + Vector3.new(0, 0, -1))
		local freeze = true
		local base0 = BEFORE_FRAME
		BEFORE_FRAME = function(dt)
			base0(dt)
			if freeze and model.Parent then
				root.CFrame = frozen
			end
		end
		advance(0.5)
		local P = thief(speedFor(40))
		ensureOpen(P, STORE_A)
		check(STORE_A:GetAttribute("HeistOpen") == true, "A2 magasin ouvert au braquage")
		local y = rootOf(P).Position.Y
		local at7 = Vector3.new(center.X, y, center.Z + 1) -- 7 studs droit devant la lentille
		local at13 = Vector3.new(center.X, y, center.Z - 8) -- 16 studs (Cantin 16/12 : zone 3 à 13,33, marges 1 + 1)
		local gauge = gaugeOf(model)
		local attr = model:GetAttribute(ATTR)

		-- Le client (même processus que le serveur dans ce faux Roblox) : joueur local, caméra, GuardLightConeController.
		Players.LocalPlayer = P
		local cam = make("Camera", { Name = "ZoneCamera", CFrame = CFrame.new(root.Position + Vector3.new(0, 25, 30)) }, Workspace)
		Workspace.CurrentCamera = cam
		local clientFolder = folder(ReplicatedStorage, "ZoneClient")
		local Ctrl = requireModule(moduleScript(clientFolder, "GuardLightConeController", "client/Controllers/GuardLightConeController.luau"), "client")
		Ctrl.Start()

		-- Place le joueur, regarde `seconds` s : jauge la plus haute, poursuite, IsInGuardLight vrai une fois.
		local function watch(spot, seconds)
			place(P, spot, Vector3.new(0, 0, 1))
			local maxFill, lit, chased = 0, false, false
			local t0 = now()
			while now() - t0 < seconds do
				advance(FRAME)
				maxFill = math.max(maxFill, (own(model, P)))
				lit = lit or Guard.IsInGuardLight(P, STORE_A) == true
				chased = chased or chaserOf(P) ~= nil
			end
			return maxFill, lit, chased
		end
		local function drawn()
			local records = Ctrl._State()
			local rec = records[model]
			return rec ~= nil and rec.shown == true, rec
		end

		if BASE == "zone1" then
			local shownEarly = false
			place(P, at7, Vector3.new(0, 0, 1))
			advance(0.4)
			shownEarly = (drawn())
			local maxFill, lit, chased = watch(at7, 2.6)
			print(string.format("  mesure %s : attribut %s, jauge max %.2f, IsInGuardLight %s, poursuite %s, lumières allumées %d, cône %s",
				ST, tostring(attr), maxFill, tostring(lit), tostring(chased), litLights(model), tostring(shownEarly)))
			if ON then
				check(attr == 0 and gauge ~= nil and Alert.Dark(gauge) == true, "B1 zone 1 : attribut GuardLightRange 0 sur le vigile (sans lampe)")
				check(maxFill == 0 and not chased, "B2 joueur à 7 studs droit devant pendant 3 s : jauge jamais remplie, pas de poursuite")
				check(not lit, "B3 IsInGuardLight toujours faux (ouverture d'un colis jamais refusée sous sa lampe)")
				check(gauge ~= nil and gauge.lampOn == false and litLights(model) == 0 and model:GetAttribute("WitnessState") == "Stroll",
					"B4 lampe éteinte, aucune lumière allumée sur lui, pas de bulle « ? » (Stroll)")
				check(not shownEarly and not (drawn()), "B5 client : aucun cône dessiné pour lui")
				check(model:GetAttribute("GuardPatrol") == true, "B6 il reste en ronde")
			else
				check(attr == nil, "B1 coupé : pas d'attribut GuardLightRange (comme avant)")
				check(maxFill > 0 and lit, "B2 coupé : repéré à 7 studs (jauge " .. string.format("%.2f", maxFill) .. "), IsInGuardLight vrai")
				check(shownEarly, "B3 coupé : cône dessiné chez le client (comme avant)")
			end
		end

		if BASE == "zone3" then
			local other = patrollerOf(STORE_B)
			local otherAttr = if other then other:GetAttribute(ATTR) else nil
			check(attr == 0 and type(otherAttr) == "number" and math.abs(otherAttr - 40 / 3) < 1e-6, "C0 vigile de zone 1 : 0 ; vigile du magasin de zone 3 : 13,33 (" .. tostring(otherAttr) .. ")")
			for guard in Guard._AlertGauges do
				if guard.model == model then
					guard.zone = 3 -- le vigile du 1er magasin (ouvert) passe en zone 3
				end
			end
			advance(0.2)
			attr = model:GetAttribute(ATTR)
			check(type(attr) == "number" and math.abs(attr - 40 / 3) < 1e-6 and gauge ~= nil and math.abs(Alert.Range(gauge) - 40 / 3) < 1e-6, "C1 passé en zone 3 : attribut GuardLightRange 13,33 (" .. tostring(attr) .. ")")
			local far, litFar = watch(at13, 1.5)
			check(far == 0 and not litFar, "C2 à 16 studs (portée 13,33, marges 1 + 1) : pas vu, IsInGuardLight faux")
			local ok, rec = drawn()
			if ok and rec then
				local reach = (rec.finish.WorldPosition - rec.start.WorldPosition).Magnitude
				local farthest = 0
				local eye = Cone.Origin(root)
				for _, w in rec.wedges do
					if w.Transparency < 1 then
						farthest = math.max(farthest, Vector3.new(w.Position.X - eye.X, 0, w.Position.Z - eye.Z).Magnitude)
					end
				end
				print(string.format("  mesure %s : faisceau %.2f studs, tache jusqu'à %.2f studs", ST, reach, farthest))
				check(reach > 1 and reach <= 40 / 3 + 1e-3 and farthest > 1 and farthest <= 40 / 3 + 0.5, "C3 client : faisceau et tache dans les 13,33 studs")
			else
				check(false, "C3 client : cône dessiné pour le vigile de zone 3")
			end
			local nearFill, litNear = watch(at7, 0.8)
			check(nearFill > 0 and litNear, "C4 à 7 studs : vu (jauge " .. string.format("%.2f", nearFill) .. "), IsInGuardLight vrai")
		end

		if BASE == "prise" or BASE == "prisedirect" then
			place(P, at7, Vector3.new(0, 0, 1))
			advance(0.5)
			local item = sharedModule("Config/Items").ByZone[1].Common[1]
			local Heist = serverModule("StoreHeistService")
			local storeId = Heist.GetStoreId(STORE_A) or STORE_A.Name
			local payload = { Kind = "NPCItem", ItemId = item.Id, Rarity = "Common", Zone = 1, StoreId = storeId, SlotId = `{storeId}/01`, Luck = 1 }
			Guard.SetCarryGrace(P)
			local took = Carry.StartCarry(P, payload) == true
			flush()
			local wokenAt = nil
			local t0 = now()
			while now() - t0 < 1 do
				advance(FRAME)
				if chaserOf(P) == model then
					wokenAt = now() - t0
					break
				end
			end
			print(string.format("  mesure %s : prise %s, poursuite après %s s", ST, tostring(took), fmtn(wokenAt)))
			if BASE == "prisedirect" or not ON then
				check(took and wokenAt ~= nil and wokenAt <= 0.2, "D1 objet pris sous ses yeux en zone 1 : il part tout de suite ("
					.. (if ON then "ChaseOnTake, ChaseOnStoreExit coupé" else "coupé : vu dans sa lampe, comme avant") .. ")")
			else
				check(took and wokenAt == nil and logHas("sans être vu : le vigile partira à sa sortie du magasin (ChaseOnStoreExit)"),
					"D1 objet pris en zone 1 : sans lampe, pas vu ; le vigile partira à sa sortie (ChaseOnStoreExit)")
				freeze = false
				place(P, Vector3.new(center.X + 30, y, center.Z - box.Size.Z / 2 - 12), Vector3.new(0, 0, -1))
				local outAt = nil
				local t1 = now()
				while now() - t1 < 2 do
					advance(FRAME)
					if chaserOf(P) == model then
						outAt = now() - t1
						break
					end
				end
				check(outAt ~= nil, "D2 porteur sorti du magasin : le vigile part (" .. fmtn(outAt) .. " s)")
			end
		end
		freeze = false
	end
end

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

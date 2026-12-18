-- Banc gracefilm (Cantin 18/12 : « après qu'on est sorti de l'animation du colis, environ 1,5 seconde d'invincibilité [...]
-- si la personne arrive à sortir dans les 1,5 s, elle se fait quand même poursuivre » ; Features.GuardGraceAfterFilm / …Dev,
-- Config/Guards.Stealth.FilmGrace ; GuardService.SetCarryGrace, _GraceDelay, _FilmGraceOn). Harnais du banc vol-simple
-- (vrai GuardService, vrai CarryService, ronde, alerte, braquage sous surveillance ; lampe en main coupée : lentille au
-- centre du HumanoidRootPart). Collé après les aides de tests.a249.luau et tests.luau d'a193. Attentes en littéraux.
-- Fin du film rejouée comme StoreHeistService.finishReveal, dans la même image : RevealProtected levé (nil), SetCarryGrace,
-- objet porté d'office (CarryService.StartCarry). Scénarios : voir run.sh.
local ST = A193_SCENARIO
local ON = GF_ON == true
local BASE = if string.sub(ST, -5) == "coupe" then string.sub(ST, 1, -6) else ST
local FeaturesCfg = sharedModule("Config/Features")
local GuardsCfg = sharedModule("Config/Guards")

local function fmtn(v)
	return if type(v) == "number" then string.format("%.3f", v) else tostring(v)
end

check(FeaturesCfg.GuardGraceAfterFilm == ON and FeaturesCfg.GuardGraceAfterFilmDev == ON,
	"U0 GuardGraceAfterFilm et …Dev " .. (if ON then "à true (fichier)" else "à false (copie du banc)"))
check(GuardsCfg.Stealth.FilmGrace == 1.5 and GuardsCfg.Stealth.CarryGrace == 0, "U1 Guards.Stealth.FilmGrace 1,5 s, CarryGrace 0 (inchangée)")
check(FeaturesCfg.ChaseOnTake == true and FeaturesCfg.ChaseOnStoreExit == true and FeaturesCfg.GuardZoneLight == false and GuardsCfg.Alert.Range == 25,
	"U2 harnais : ChaseOnTake et ChaseOnStoreExit allumés (comme dans le jeu), zone 1 avec lampe, portée 25")
check(type(Guard._FilmGraceOn) == "function" and type(Guard._GraceDelay) == "function", "U3 GuardService._FilmGraceOn et _GraceDelay présents")

---------------------------------------------------------------- vigile de ronde du 1er magasin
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

if BASE == "vu" or BASE == "dehors" or BASE == "autre" then
	advance(3)
	local model = patrollerOf(STORE_A)
	check(model ~= nil, "A1 un vigile de ronde dans le 1er magasin")
	if model then
		local root = model:FindFirstChild("HumanoidRootPart")
		local box = STORE_A:FindFirstChild("Bounds")
		local center = box.Position
		local G = Vector3.new(center.X, root.Position.Y, center.Z + 8)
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

		-- Le film : l'ouvreur protégé, sous les yeux du vigile.
		P:SetAttribute("RevealProtected", true)
		place(P, at7, Vector3.new(0, 0, 1))
		local filmChased = false
		local t00 = now()
		while now() - t00 < 1 do
			advance(FRAME)
			filmChased = filmChased or chaserOf(P) ~= nil
		end
		check(not filmChased and own(model, P) == 0, "A3 pendant le film : ni jauge ni poursuite (protection d'avant)")

		local B = nil
		if BASE == "autre" then
			B = thief(speedFor(40))
			ensureOpen(B, STORE_A)
		end

		-- Fin du film, dans la même image (StoreHeistService.finishReveal).
		local item = sharedModule("Config/Items").ByZone[1].Common[1]
		local Heist = serverModule("StoreHeistService")
		local storeId = Heist.GetStoreId(STORE_A) or STORE_A.Name
		local payload = { Kind = "NPCItem", ItemId = item.Id, Rarity = "Common", Zone = 1, StoreId = storeId, SlotId = `{storeId}/01`, Luck = 1 }
		P:SetAttribute("RevealProtected", nil)
		Guard.SetCarryGrace(P)
		local took = Carry.StartCarry(P, payload) == true
		if B then
			place(B, Vector3.new(center.X + 2, y, center.Z + 1), Vector3.new(0, 0, 1)) -- 7 studs, 2 de côté : dans le cône
		end
		flush()
		check(took, "A4 objet porté d'office à la fin du film")
		local t0 = now()

		if BASE == "vu" then
			local chasedAt, maxFill, carrying14 = nil, 0, nil
			while now() - t0 < 3 do
				advance(FRAME)
				local dt = now() - t0
				if dt < 1.45 then
					maxFill = math.max(maxFill, (own(model, P)))
				elseif carrying14 == nil then
					carrying14 = Carry.IsCarrying(P) == true
				end
				if chaserOf(P) ~= nil then
					chasedAt = dt
					break
				end
			end
			print(string.format("  mesure %s : poursuite après %s s, jauge max pendant 1,45 s %.2f", ST, fmtn(chasedAt), maxFill))
			if ON then
				check(chasedAt ~= nil and chasedAt >= 1.45, "B1 vu par le vigile à la fin du film : pas de poursuite pendant 1,5 s (" .. fmtn(chasedAt) .. " s)")
				check(maxFill == 0, "B2 pas repéré pendant la grâce : jauge « ? » à 0 (" .. string.format("%.2f", maxFill) .. ")")
				check(carrying14 == true, "B3 pas attrapé pendant la grâce : il porte encore l'objet à 1,45 s")
				check(chasedAt ~= nil and chasedAt <= 1.5 + 0.1 + 0.3, "B4 encore vu après 1,5 s : poursuite, règle du porteur vu (" .. fmtn(chasedAt) .. " s)")
			else
				check(chasedAt ~= nil and chasedAt <= 0.2, "B1 coupé : vu à la fin du film, poursuite tout de suite, comme avant (" .. fmtn(chasedAt) .. " s)")
			end
		elseif BASE == "dehors" then
			local early = false
			while now() - t0 < 0.5 do
				advance(FRAME)
				early = early or chaserOf(P) ~= nil
			end
			check(not early, "C1 0,5 s après le film, toujours dans le magasin : pas de poursuite")
			freeze = false
			place(P, Vector3.new(center.X + 30, y, center.Z - box.Size.Z / 2 - 12), Vector3.new(0, 0, -1))
			local outAt = nil
			local t1 = now()
			while now() - t1 < 2 do
				advance(FRAME)
				if chaserOf(P) ~= nil then
					outAt = now() - t1
					break
				end
			end
			print(string.format("  mesure %s : sorti à 0,5 s, poursuite %s s après la sortie", ST, fmtn(outAt)))
			check(outAt ~= nil and outAt <= 0.4, "C2 sorti du magasin avec l'objet pendant la grâce : le vigile part tout de suite (" .. fmtn(outAt) .. " s, pas à la fin des 1,5 s)")
			check(logHas("un vigile part dans 0 s (ChaseOnStoreExit)"), "C3 journal : départ sans délai à la sortie")
		elseif BASE == "autre" and B then
			local maxP = 0
			while now() - t0 < 1.4 do
				advance(FRAME)
				maxP = math.max(maxP, (own(model, P)))
			end
			local fillB = own(model, B)
			print(string.format("  mesure %s : à 1,4 s, jauge de l'autre joueur %.2f, de l'ouvreur %.2f", ST, fillB, maxP))
			check(fillB >= 0.3, "D1 un autre joueur dans le cône pendant la grâce de l'ouvreur : repéré normalement (jauge " .. string.format("%.2f", fillB) .. ")")
			check(maxP == 0 and chaserOf(P) == nil, "D2 l'ouvreur, lui, pas repéré (jauge 0, pas de poursuite)")
		end
		freeze = false
	end
end

---------------------------------------------------------------- vigile de nuit
if BASE == "nuit" then
	local N = thief(speedFor(40))
	Guard.SetCarryGrace(N)
	check(Guard._FilmGraceOn() == ON, "N0 _FilmGraceOn " .. tostring(ON))
	check(Guard._InGrace(N) == ON, "N1 grâce posée par SetCarryGrace : " .. (if ON then "oui" else "non (CarryGrace 0, comme avant)"))
	check(Guard._GraceDelay(N) == 0, "N2 aucun départ retardé (_GraceDelay 0)")
	Guard.StartNightPatrol({
		InCorridor = function(position)
			return position.X > 25
		end,
		Ignores = function()
			return false
		end,
		SendHome = function()
			return true
		end,
	})
	local t0 = now()
	local spottedAt = nil
	local seenGuard = false
	while now() - t0 < 2.5 do
		local folder = Workspace:FindFirstChild("ActiveGuards")
		local night = nil
		for _, m in (if folder then folder:GetChildren() else {}) do
			if string.find(m.Name, "NightGuard", 1, true) and m:FindFirstChild("HumanoidRootPart") then
				night = m
				break
			end
		end
		if night then
			seenGuard = true
			local r = night.HumanoidRootPart
			local look = Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
			local at = Vector3.new(r.Position.X, 3, r.Position.Z) + (if look.Magnitude > 0.1 then look.Unit else Vector3.new(1, 0, 0)) * 12
			place(N, at)
		end
		advance(0.1)
		if Guard.IsNightChased(N) then
			spottedAt = now() - t0
			break
		end
	end
	print(string.format("  mesure %s : vigile de nuit %s, repéré après %s s", ST, tostring(seenGuard), fmtn(spottedAt)))
	check(seenGuard, "N3 un vigile de nuit en ronde")
	if ON then
		check(spottedAt ~= nil and spottedAt >= 1.4 and spottedAt <= 1.5 + 0.6,
			"N4 vigile de nuit : pas repéré pendant la grâce, repéré après (" .. fmtn(spottedAt) .. " s)")
	else
		check(spottedAt ~= nil and spottedAt <= 0.6, "N4 coupé : repéré tout de suite, comme avant (" .. fmtn(spottedAt) .. " s)")
	end
	Guard.StopNightPatrol()
end

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

-- Banc ragdollstate (audit 13/12 n° 8, Features.RagdollStateFix) : deux ragdolls l'un sur l'autre, la batte et la capture.
-- Collé après les aides de tests.a249.luau (start249, follow249) par assemble.sh. Vrais GuardService, Guard/CatchRagdoll,
-- BatService, Shared/Ragdoll ; interrupteurs du scénario allumés par pre.luau (le jeu du banc n'est pas DEV).
--   batcatch / batcatchoff   batte (BatService.Fling, le même knockDown que le coup libre) puis capture pendant ce ragdoll
--   catchbat / catchbatoff   capture (ragdoll V2), glissade tenue au-delà de l'étourdissement, puis vrai coup de batte
--                            d'un 2e joueur (SwingBat : candidateFor, busyReason)
-- Allumé : jamais deux ragdolls à la fois ; 12 s après, PlatformStand false et CanCollide de la tête rendu (false).
-- « …off » : RagdollStateFix coupé, le comportement d'avant (le défaut de l'audit : PlatformStand resté true).
-- Attentes en littéraux : PlatformStand false au départ (comme Roblox ; le faux Humanoid n'en a pas), tête CanCollide false
-- (spawnCharacter), raison du refus « au sol après une capture (ragdoll du vigile) ».
local S = A193_SCENARIO
local FIX = string.find(S, "off", 1, true) == nil
local BatSvc = serverModule("BatService")
local Feat = sharedModule("Config/Features")
local GuardsCfg = sharedModule("Config/Guards")
local BalanceCfg = sharedModule("Config/Balance")
local BatCfg = sharedModule("Config/Bat")
local CR = Guard._CatchRagdoll
local REASON = "au sol après une capture (ragdoll du vigile)"

section("ragdollstate : " .. S)
check(Feat.RagdollStateFix == FIX, "R0 Features.RagdollStateFix = " .. tostring(FIX) .. " (scénario " .. S .. ")")
check(Feat.RagdollStateFixDev == true, "R0 Features.RagdollStateFixDev = true")
check(Feat.GuardCatchRagdoll == true and Feat.CatchThrowV2 == true and Feat.BatFreePvP == true,
	"R0 GuardCatchRagdoll, CatchThrowV2 et BatFreePvP allumés (pre.luau)")
check(CR ~= nil, "R0 Guard/CatchRagdoll chargé")
print(string.format("  mesure : Bat.RagdollTime %s s, Bat.StunDuration %s s, CatchStunDuration %s s, CatchRagdoll.Time %s s, V2.MaxTime %s s",
	tostring(BatCfg.RagdollTime), tostring(BatCfg.StunDuration), tostring(BalanceCfg.Guard.CatchStunDuration),
	tostring(GuardsCfg.CatchRagdoll.Time), tostring(GuardsCfg.CatchRagdoll.V2.MaxTime)))

-- 12 s de jeu ; les changements de PlatformStand relevés (t depuis l'appel).
local function watchPS(hum, seconds, onFrame)
	local log = {}
	local last = hum.PlatformStand
	local t0 = now()
	while now() - t0 < seconds do
		if onFrame then
			onFrame(now() - t0)
		end
		advance(FRAME)
		if hum.PlatformStand ~= last then
			last = hum.PlatformStand
			table.insert(log, string.format("t+%.2f %s", now() - t0, tostring(last)))
		end
	end
	return table.concat(log, " ; ")
end

-- Voleur en poursuite (start249), PlatformStand posé à false comme sur un vrai Humanoid.
local function chased()
	local P, model = start249(speedFor(30))
	check(model ~= nil, "R1 braquage, vigile en poursuite")
	if model == nil then
		return nil, nil, nil, nil
	end
	local hum = humanoidOf(P)
	hum.PlatformStand = false
	local head = P.Character:FindFirstChild("Head")
	check(head ~= nil and head.CanCollide == false, "R1 tête CanCollide false au départ")
	return P, model, hum, head
end

if S == "batcatch" or S == "batcatchoff" then
	local P, model, hum, head = chased()
	if P then
		local flung = nil
		local rec = follow249(P, model, 14, function(t)
			if flung == nil and t >= 3 then
				stop(P)
				local groot = model:FindFirstChild("HumanoidRootPart")
				local away = rootOf(P).Position - groot.Position
				-- petit vol vers le vigile : il reste à portée et l'attrape pendant le ragdoll de la batte
				flung = BatSvc.Fling(P, Vector3.new(-away.X, 0, -away.Z), 2, 0.3)
			end
		end)
		check(flung == true, "R2 batte (Fling) : ragdoll de la batte")
		check(rec.caught ~= nil, "R2 attrapé pendant le ragdoll de la batte")
		if rec.caught then
			local batDown = BatSvc.IsRagdolled(P)
			check(batDown == true and hum.PlatformStand == true, "R3 à la capture : encore au sol (batte), PlatformStand true")
			advance(0.5) -- la capture : Throw au moment du coup (Impact ou tout de suite)
			if FIX then
				check(CR.IsDown(P) == false, "R4 allumé : pas de ragdoll de capture par-dessus celui de la batte")
				check(Guard.IsStunned(P) == true, "R4 allumé : la capture étourdit quand même")
			else
				check(CR.IsDown(P) == true, "R4 coupé : ragdoll de capture par-dessus celui de la batte (comme avant)")
			end
			local changes = watchPS(hum, 12)
			print("  mesure : PlatformStand après la capture : " .. changes)
			print(string.format("  mesure : 12 s après, PlatformStand=%s, tête CanCollide=%s, au sol batte=%s capture=%s, étourdi=%s",
				tostring(hum.PlatformStand), tostring(head.CanCollide), tostring(BatSvc.IsRagdolled(P)), tostring(CR.IsDown(P)), tostring(Guard.IsStunned(P))))
			check(BatSvc.IsRagdolled(P) == false and CR.IsDown(P) == false and Guard.IsStunned(P) == false, "R5 12 s après : plus de ragdoll ni d'étourdissement")
			if FIX then
				check(hum.PlatformStand == false, "R5 allumé : relevé, PlatformStand false 12 s après")
				check(head.CanCollide == false, "R5 allumé : tête CanCollide rendue (false)")
			else
				check(hum.PlatformStand == true, "R5 coupé : figé, PlatformStand true 12 s après (défaut d'avant)")
				check(head.CanCollide == true, "R5 coupé : tête CanCollide restée true (défaut d'avant)")
			end
		end
	end
elseif S == "catchbat" or S == "catchbatoff" then
	local P, model, hum, head = chased()
	if P then
		local stopped = false
		local rec = follow249(P, model, 14, function(t)
			if not stopped and t >= 3 then
				stopped = true
				stop(P) -- il s'arrête : le vigile l'attrape
			end
		end)
		check(rec.caught ~= nil, "R2 attrapé")
		if rec.caught then
			advance(0.5)
			check(CR.IsDown(P) == true and hum.PlatformStand == true, "R3 ragdoll de capture, PlatformStand true")
			-- Glissade tenue (pente, élan) : la racine garde 20 studs/s à plat jusqu'au coup de batte, au-delà de
			-- l'étourdissement (CatchStunDuration) ; le relevé V2 attend la fin de la glissade (V2.StillSpeed, V2.MaxTime).
			-- Chaque image, après le client simulé (BEFORE_FRAME), tant que `slideRoot` est posé.
			local root = rootOf(P)
			local slideRoot = root
			local baseFrameRS = BEFORE_FRAME
			BEFORE_FRAME = function(dt)
				if baseFrameRS then
					baseFrameRS(dt)
				end
				if slideRoot and slideRoot.Parent ~= nil then
					slideRoot.AssemblyLinearVelocity = Vector3.new(20, 0, 0)
				end
			end
			local slideStart = now()
			while now() - slideStart < 3 and CR.IsDown(P) do
				advance(FRAME)
			end
			check(CR.IsDown(P) == true and Guard.IsStunned(P) == false, "R4 encore au sol (glissade) après la fin de l'étourdissement")
			-- 2e joueur, batte en main, à 4 studs devant le voleur, dans le couloir.
			local H = join("Frappeur", newProfile())
			advance(1)
			local p = rootOf(P).Position
			place(H, Vector3.new(p.X - 4, p.Y, p.Z), Vector3.new(1, 0, 0))
			local bat = equipBat(H)
			check(bat ~= nil, "R5 le frappeur a sa batte en main")
			face(H, rootOf(P).Position)
			check(CR.IsDown(P) == true and BatSvc.IsRagdolled(P) == false, "R5 au coup : encore au sol après la capture, pas dans le ragdoll de la batte")
			local stunBefore = P:GetAttribute("BatStun")
			fireAs(H, "SwingBat")
			advance(FRAME)
			local batDown = BatSvc.IsRagdolled(P)
			print(string.format("  mesure : coup de batte au sol après la capture : ragdoll batte=%s, BatStun=%s (avant %s)",
				tostring(batDown), tostring(P:GetAttribute("BatStun")), tostring(stunBefore)))
			if FIX then
				check(batDown == false and P:GetAttribute("BatStun") == nil, "R6 allumé : coup refusé, ni ragdoll de batte ni BatStun")
				local okBot, why = BatSvc.BotSwing(STORE_A, rootOf(H), P, nil)
				check(okBot == false and why == REASON, `R6 allumé : raison du refus « {REASON} » (lu : {tostring(why)})`)
			else
				check(batDown == true, "R6 coupé : ragdoll de batte par-dessus celui de la capture (comme avant)")
			end
			slideRoot = nil -- fin de la glissade : relevés laissés au jeu
			local changes = watchPS(hum, 12)
			print("  mesure : PlatformStand après le coup : " .. changes)
			print(string.format("  mesure : 12 s après, PlatformStand=%s, tête CanCollide=%s, au sol batte=%s capture=%s",
				tostring(hum.PlatformStand), tostring(head.CanCollide), tostring(BatSvc.IsRagdolled(P)), tostring(CR.IsDown(P))))
			check(BatSvc.IsRagdolled(P) == false and CR.IsDown(P) == false, "R7 12 s après : plus de ragdoll")
			if FIX then
				check(hum.PlatformStand == false, "R7 allumé : relevé, PlatformStand false 12 s après")
				check(head.CanCollide == false, "R7 allumé : tête CanCollide rendue (false)")
			else
				check(hum.PlatformStand == true, "R7 coupé : figé, PlatformStand true 12 s après (défaut d'avant)")
				check(head.CanCollide == true, "R7 coupé : tête CanCollide restée true (défaut d'avant)")
			end
		end
	end
else
	check(false, "scénario inconnu : " .. S)
end
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

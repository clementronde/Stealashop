---------------------------------------------------------------- banc fideliteb1, partie « eclats » (chantier de fidélité, F-028)
-- Après le monde du banc a16 : vrais WindowService, WindowController et ShatterController. La même casse de la vitre A (même
-- suite aléatoire : seedState du faux Random remis avant le coup) est jouée deux fois : 0,2 s à 60 images/s (explosion
-- partie), puis 0,15 s à 60 images/s ou à 20 images/s. Le déplacement de chaque éclat encore en l'air pendant ces 0,15 s
-- doit être le même aux deux cadences (temps réel), à l'erreur du pas près.
-- ECLATS_MODE = "on" : Features.ShatterSubstep = true ; "off" : coupé (ShatterSubstepDev = false aussi), comme avant :
-- à 20 images/s, le pas est tronqué à 1/30 s et les éclats n'ont fait que les 2/3 du chemin.
local ON = ECLATS_MODE == "on"
local A = "STORE_Z1_Superette"

local function main()
	print(`== Banc fideliteb1 éclats (ShatterSubstep {if ON then "allumé" else "coupé"})`)
	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local WC = requireModule(MODULES["client/Controllers/WindowController.luau"], "client")
	local SC = requireModule(MODULES["client/Controllers/ShatterController.luau"], "client")
	WC.Init()
	taskLib.spawn(WC.Start)
	taskLib.spawn(SC.Start)
	step(0.5)
	local OTHER = Players:FindFirstChild("Clement")
	local hitHandlers = FAKE_REMOTES.HitWindow.serverHandlers
	local SEED = seedState

	local function shards()
		local out = {}
		local f = Workspace:FindFirstChild("_ShatterFX")
		for _, d in if f then f:GetChildren() else {} do
			if string.match(d.Name, "^Shard_%d+$") then
				out[d.Name] = d.CFrame.Position
			end
		end
		return out
	end

	-- Une casse : positions au départ des 0,15 s et à la fin, à `fps` images/s pendant ces 0,15 s.
	local function flight(fps)
		WS.Rebuild(A)
		step(3) -- éclats d'avant effacés, moyenne des images revenue à 60 images/s
		seedState = SEED
		DAMAGE[OTHER] = 100000
		for _, handler in hitHandlers do
			taskLib.spawn(handler, OTHER, A)
		end
		step(0.2)
		local from = shards()
		step(0.15, fps)
		return from, shards()
	end

	local from60, to60 = flight(60)
	local from20, to20 = flight(20)
	local compared, sumRel, worstRel, same = 0, 0, 0, 0
	for name, start in from60 do
		local start20, end60, end20 = from20[name], to60[name], to20[name]
		if start20 and end60 and end20 then
			if (start20 - start).Magnitude < 1e-6 then
				same += 1
			end
			-- en l'air pendant les 0,15 s aux deux cadences (pas de rebond au sol, qui dépend du pas)
			if end60.Y > 1.5 and end20.Y > 1.5 then
				local d60, d20 = end60 - start, end20 - start20
				if d60.Magnitude > 0.5 then
					local rel = (d20 - d60).Magnitude / d60.Magnitude
					compared += 1
					sumRel += rel
					worstRel = math.max(worstRel, rel)
				end
			end
		end
	end
	local meanRel = if compared > 0 then sumRel / compared else 1
	print(`  {compared} éclat(s) comparé(s) ; écart moyen {string.format("%.1f", meanRel * 100)} %, pire {string.format("%.1f", worstRel * 100)} %`)
	check(same >= 10, `même casse aux deux passages : {same} éclats au même point de départ`)
	check(compared >= 5, `au moins 5 éclats en l'air comparés ({compared})`)
	if ON then
		check(meanRel < 0.08, `20 images/s : même chemin qu'à 60 (écart moyen {string.format("%.1f", meanRel * 100)} % < 8 %)`)
		check(worstRel < 0.15, `20 images/s : aucun éclat à plus de 15 % (pire {string.format("%.1f", worstRel * 100)} %)`)
	else
		check(meanRel > 0.25, `coupé : à 20 images/s les éclats ralentissent, comme avant (écart moyen {string.format("%.1f", meanRel * 100)} %)`)
	end
	summary()
end

local ok, err = pcall(main)
if not ok then
	FAILS += 1
	print("  ÉCHEC erreur : " .. tostring(err))
	summary()
end

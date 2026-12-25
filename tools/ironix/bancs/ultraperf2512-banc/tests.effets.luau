--!nocheck
-- UltraPerfController et Config/Settings (vrais fichiers). Attentes écrites à la main.
local ON = { UltraPerf = true, SettingsFix = true }
local LONG = range(3, 4)
local function dead(emitter)
	return emitter.Lifetime.Min == 0 and emitter.Lifetime.Max == 0
end

-- Une petite rue : un de chaque effet, les exceptions, le jardin, les passants, un témoin.
local function street()
	local s = {}
	local map = new("Folder", "Map", world)
	s.map = map
	local item = new("Model", "ITM_Test", map)
	s.item = item
	s.body = new("MeshPart", "Body", item)
	s.halo = new("Part", "RarityHalo", item)
	s.dust = new("ParticleEmitter", "Dust", s.halo)
	s.ray = new("Beam", "Ray", s.halo)
	s.glow = new("PointLight", "Glow", s.halo)
	s.label = new("BillboardGui", "BB_Item", item)
	s.prompt = new("ProximityPrompt", "Take", s.body)
	s.trail = new("Trail", "Trail", new("Part", "Tail", map))
	s.sign = new("SurfaceLight", "SignLight", new("Part", "Sign", map))
	s.night = new("PointLight", "NightLight", new("Part", "Lamp", map), { Enabled = false })
	s.outline = new("Highlight", "OutlineHighlight", item)
	s.chase = new("Highlight", "ChaseHighlight", new("Model", "Prop", map))
	s.smoke = new("Smoke", "Smoke", s.body)
	s.clouds = new("Clouds", "Clouds", world.Terrain or world:FindFirstChild("Terrain"))
	-- Exceptions : tuto, vigile, piège, contours qui désignent quelqu'un.
	local arrow = new("Folder", "TutorialArrow", world.CurrentCamera)
	s.arrow = new("Beam", "Beam", new("Part", "Anchor", arrow))
	local guard = new("Model", "NPC_Guard", new("Folder", "ActiveGuards", world))
	s.guardBody = new("Part", "HumanoidRootPart", guard)
	s.cone = new("Beam", "ConeGlow", s.guardBody)
	s.lamp = new("SpotLight", "Lamp", s.guardBody)
	local trap = new("Model", "Trap_01", map)
	tag(trap, "PlotTrap")
	s.trapLight = new("PointLight", "Armed", new("Part", "Base", trap))
	s.marks = {}
	for _, name in { "TutorialHighlight", "TheftAlertHighlight", "CameraHighlight", "ShopMarkHighlight" } do
		table.insert(s.marks, new("Highlight", name, item))
	end
	-- Jardin.
	s.bush = new("Model", "ENV_Nature_Bush_Round", map)
	s.leaves = new("Part", "Sway_Leaves", s.bush)
	s.pot = new("Part", "Pot", s.bush, { CanCollide = true })
	tag(s.bush, "WindSway")
	local tree = new("Model", "ENV_Nature_Tree_Oak", map)
	s.crown = new("Part", "Sway_Crown", tree)
	tag(tree, "WindSway")
	-- Passant et témoin.
	s.walkers = new("Folder", "ActivePassersby", world)
	local walker = new("Model", "NPC_Passerby_Z1_01", s.walkers)
	s.walkerHead = new("Part", "Head", walker, { CanCollide = true })
	s.walkerFace = new("Decal", "face", s.walkerHead)
	s.witness = new("Part", "Head", new("Model", "NPC_Witness_Z1_01", map))
	s.bloom = new("BloomEffect", "Bloom", game_.lighting)
	s.rays = new("SunRaysEffect", "SunRays", game_.lighting)
	s.tint = new("ColorCorrectionEffect", "Tint", game_.lighting)
	return s
end

do -- 1. interrupteur coupé
	boot({ SettingsFix = true })
	local s = street()
	local before = picture({ world, game_.lighting })
	start()
	ultra(true)
	game_.stats.FrameTime = 0.2
	frames(80, 1)
	local ok, gap = same(before, picture({ world, game_.lighting }))
	check(ok, "coupé : rien ne change, même attribut posé (" .. gap .. ")")
	check(connections == 0 and #game_.notes == 0, "coupé : aucune écoute, aucune proposition")
	check(s.dust.cleared == 0, "coupé : aucune particule effacée")
end

local s
do -- 2. allumé : ce qui est coupé, ce qui reste
	boot(ON)
	s = street()
	start()
	frames(3)
	local quiet = connections
	local before = picture({ world, game_.lighting })
	ultra(true)
	frames(30)
	check(dead(s.dust) and s.dust.cleared == 1, "particules : durée de vie 0, celles en vie effacées")
	check(s.dust.Enabled == true and s.dust.Rate == 20, "particules : Enabled et Rate laissés aux autres contrôleurs")
	check(s.ray.LocalTransparencyModifier == 1 and s.trail.LocalTransparencyModifier == 1, "faisceaux et traînées pas dessinés")
	check(s.glow.Range == 0 and s.sign.Range == 0 and s.night.Range == 0, "lumières : portée 0")
	check(s.glow.Enabled == true and s.night.Enabled == false, "lumières : Enabled laissé (nuit, halos)")
	check(not s.outline.Enabled and not s.chase.Enabled and not s.smoke.Enabled and not s.clouds.Enabled, "contours, fumée, nuages éteints")
	check(not s.bloom.Enabled and not s.rays.Enabled, "halo et rayons du ciel éteints")
	check(s.leaves.LocalTransparencyModifier == 1, "buisson caché")
	check(s.walkerHead.LocalTransparencyModifier == 1 and s.walkerFace.LocalTransparencyModifier == 1, "passant caché, visage compris")
	check(world.ClientAnimatorThrottling == "Enabled", "animations au loin allégées par le moteur")
	-- Le jeu.
	check(s.arrow.LocalTransparencyModifier == 0, "flèche du tuto visible")
	check(s.cone.LocalTransparencyModifier == 0 and s.lamp.Range == 25 and s.guardBody.LocalTransparencyModifier == 0, "vigile, cône et lampe intacts")
	check(s.trapLight.Range == 12, "piège armé : sa lumière reste")
	for _, mark in s.marks do
		check(mark.Enabled == true, `contour {mark.Name} gardé`)
	end
	check(s.pot.LocalTransparencyModifier == 0 and s.pot.CanCollide == true, "pièce solide du décor visible")
	check(s.crown.LocalTransparencyModifier == 0, "arbres visibles")
	check(s.witness.LocalTransparencyModifier == 0, "témoin visible")
	check(s.body.LocalTransparencyModifier == 0 and s.label.Enabled and s.prompt.Enabled, "objet, étiquette et invite intacts")
	check(s.tint.Enabled == true, "couleurs de l'événement gardées")

	-- 3. ce qui arrive ensuite
	local lateItem = new("Model", "ITM_Late", nil)
	local lateDust = new("ParticleEmitter", "Late", new("Part", "Halo", lateItem), { Lifetime = LONG })
	local lateLight = new("PointLight", "LateLight", lateItem, { Range = 30 })
	lateItem.Parent = s.map
	local lateLeaf = new("Part", "Sway_Late", s.bush)
	local lateBush = new("Model", "ENV_Nature_Flower_Red", s.map)
	local petal = new("Part", "Sway_Petal", lateBush)
	tag(lateBush, "WindSway")
	local lateWalker = new("Part", "Torso", new("Model", "NPC_Passerby_Z2_01", s.walkers))
	local lateBloom = new("BloomEffect", "Late", game_.lighting)
	local lateGuard = new("SpotLight", "Lamp2", s.guardBody)
	frames(3)
	check(dead(lateDust) and lateLight.Range == 0, "objet arrivé après : allégé aussi")
	check(lateLeaf.LocalTransparencyModifier == 1 and petal.LocalTransparencyModifier == 1 and lateWalker.LocalTransparencyModifier == 1, "décor et passant arrivés après : cachés")
	check(lateBloom.Enabled == false, "effet de Lighting arrivé après : éteint")
	check(lateGuard.Range == 25, "lampe d'un vigile arrivée après : gardée")

	-- 4. les autres contrôleurs continuent d'écrire
	s.night.Enabled = true -- la nuit tombe
	s.outline.Enabled = true -- un contour rallumé
	s.dust.Rate = 5
	s.sign.Range = 16 -- le serveur agrandit une lumière
	frames(2)
	check(s.outline.Enabled == false, "contour rallumé pendant le mode : éteint de nouveau")
	local copy = s.item:Clone() -- copie d'un objet déjà allégé (socle du plus rare)
	copy.Parent = s.map
	frames(3)
	local copyDust = copy:FindFirstChild("RarityHalo"):FindFirstChild("Dust")
	check(dead(copyDust), "copie d'un objet allégé : allégée")

	-- 5. sorties de la place (streaming, réserve)
	lateItem.Parent = nil
	check(lateDust.Lifetime == LONG and lateLight.Range == 30 and lateDust:GetAttribute("UltraPerfWas") == nil, "parti de la place : rendu tout de suite")
	lateLeaf.Parent = nil
	check(lateLeaf.LocalTransparencyModifier == 0, "pièce de décor partie : rendue")
	lateItem.Parent = s.map
	frames(3)
	check(dead(lateDust), "revenu : allégé de nouveau")

	-- 6. éteint : tout revient
	lateBloom.Parent = nil -- parti de Lighting
	ultra(false)
	frames(30)
	before[s.night].Enabled = true
	before[s.dust].Rate = 5
	before[s.sign].Range = 16
	local ok, gap = same(before, picture({ world, game_.lighting }))
	check(ok, "éteint : chaque propriété et chaque attribut comme avant (" .. gap .. ")")
	check(lateDust.Lifetime == LONG and lateLight.Range == 30 and petal.LocalTransparencyModifier == 0 and lateWalker.LocalTransparencyModifier == 0 and lateBloom.Enabled, "éteint : ce qui est arrivé pendant le mode est rendu aussi")
	check(copyDust.Lifetime == LIFE and copy:FindFirstChild("OutlineHighlight").Enabled == true, "éteint : la copie faite pendant le mode retrouve les vraies valeurs")
	check(connections == quiet, `éteint : plus aucune écoute du mode ({connections}, {quiet} avant)`)
	check(game_.controller.GetState().Hidden == 0 and game_.controller.GetState().Waiting == 0, "éteint : rien en mémoire")
	local after = new("ParticleEmitter", "After", s.map)
	frames(3)
	check(after.Lifetime == LIFE, "éteint : un effet qui arrive n'est pas touché")
end

do -- 7. bascules rapides, à tout moment de la mise en route
	for wait = 0, 12 do
		boot(ON)
		local st = street()
		for index = 1, 700 do
			new("ParticleEmitter", "P" .. index, st.map)
		end
		start()
		local before = picture({ world, game_.lighting })
		ultra(true)
		frames(wait)
		ultra(false)
		frames(wait % 3)
		ultra(true)
		frames(wait)
		ultra(false)
		frames(40)
		local ok, gap = same(before, picture({ world, game_.lighting }))
		check(ok, `bascules rapides ({wait} images) : tout comme avant ({gap})`)
		ultra(true)
		frames(40)
		check(dead(st.dust) and st.leaves.LocalTransparencyModifier == 1 and not st.outline.Enabled, `bascules rapides ({wait} images) : le dernier choix tient`)
	end
end

do -- 7 bis. éteint, rendu étalé : ce qui quitte la map avant son tour est rendu quand même
	boot(ON)
	local st = street()
	for index = 1, 1500 do
		new("ParticleEmitter", "P" .. index, st.map)
	end
	start()
	local tool = new("Model", "Tool", st.map)
	local lamp = new("PointLight", "Lamp", tool)
	lamp.Range = 12
	ultra(true)
	frames(60)
	check(lamp.Range == 0, "lumière d'un outil en main : coupée")
	ultra(false)
	frames(2)
	check(lamp.Range == 0, "remise en route : la lumière attend son tour")
	tool.Parent = nil -- rangé dans le sac
	check(lamp.Range == 12, "outil rangé pendant la remise : sa lumière est rendue")
	frames(40)
	tool.Parent = st.map
	frames(3)
	check(lamp.Range == 12, "outil ressorti : allumé")
end

do -- 8. étalement
	boot(ON)
	local st = street()
	for index = 1, 3000 do
		new("ParticleEmitter", "P" .. index, st.map)
	end
	for index = 1, 60 do
		local bush = new("Model", "ENV_Nature_Bush_" .. index, st.map)
		for piece = 1, 15 do
			new("Part", "Sway_" .. piece, bush)
		end
		tag(bush, "WindSway")
	end
	start()
	frames(2)
	worstFrame, worstQueries = 0, 0
	ultra(true)
	local needed = 0
	while not dead(st.map:FindFirstChild("P3000")) and needed < 500 do
		frame()
		needed += 1
	end
	check(needed >= 19 and needed <= 40, `3 000 émetteurs en {needed} images (20 au moins, à 150 par image)`)
	frames(60)
	check(worstFrame <= 170, `au plus {worstFrame} écritures dans une image (150, plus un dernier buisson)`)
	check(worstQueries <= 1, "une seule recherche dans la map par image")
	-- Téléphone très lent : 0,1 ms par écriture, 2 ms par image.
	ultra(false)
	frames(200)
	COST = 0.0001
	worstFrame = 0
	ultra(true)
	frames(400)
	COST = 0
	check(worstFrame <= 37, `écritures lentes : {worstFrame} dans une image, 2 ms au plus`)
	check(dead(st.map:FindFirstChild("P3000")), "écritures lentes : tout finit par être fait")
end

do -- 9. proposition
	local function offers(frameTime, prepare, seconds)
		boot(ON)
		street()
		if prepare then
			prepare()
		end
		game_.stats.FrameTime = frameTime
		start()
		frames(seconds or 120, 1)
		return game_.notes
	end
	local notes = offers(1 / 15, nil, 400)
	check(#notes == 1 and notes[1] == "Game running slow? Try ULTRA PERFORMANCE in Settings!", `15 images par seconde : proposé une seule fois ({#notes})`)
	check(game_.player:GetAttribute("UltraPerfMode") == nil, "jamais allumé tout seul")
	check(#offers(1 / 15, nil, 25) == 0, "pas avant 30 s")
	check(#offers(1 / 22) == 0, "22 images par seconde : rien")
	check(#offers(1 / 60) == 0, "60 images par seconde : rien")
	check(#offers(1 / 15, function()
		game_.player:SetAttribute("TutorialStep", 3)
	end) == 0, "pendant le tuto : rien")
	check(#offers(1 / 15, function()
		new("ScreenGui", "UI_Loading", game_.gui)
	end) == 0, "pendant le chargement : rien")
	check(#offers(1 / 15, function()
		ultra(true)
	end) == 0, "déjà allumé : rien")
	boot(ON)
	start()
	game_.stats.FrameTime = 1 / 15
	game_.input.WindowFocusReleased:Fire()
	frames(120, 1)
	check(#game_.notes == 0, "fenêtre en arrière-plan : rien")
	game_.input.WindowFocused:Fire()
	frames(20, 1)
	ultra(true)
	frames(5, 1)
	ultra(false)
	frames(120, 1)
	check(#game_.notes == 0, "essayé puis éteint : plus proposé")
end

do -- 10. Config/Settings
	boot(ON)
	local S, player = game_.settings, game_.player
	check(S.UltraPerf(nil) == false and S.UltraPerf(player) == false, "éteint par défaut")
	check(S.Flag(player, "Perf") == false and S.Flag(player, "Shake") and S.Flag(player, "Fov") and S.Flag(player, "Flash") and S.Flag(player, "Others") and not S.VfxReduced(player), "sans le mode : valeurs d'avant")
	ultra(true)
	check(S.Flag(player, "Perf") == true and not S.Flag(player, "Shake") and not S.Flag(player, "Fov") and not S.Flag(player, "Flash") and S.VfxReduced(player), "ULTRA : vaut PERFORMANCE MODE et VISUAL EFFECTS OFF, ni secousse, ni zoom, ni éclair")
	check(S.Own(player, "Perf") == false and S.Own(player, "Shake") == true and S.Own(player, "Ultra") == true, "ULTRA : les choix du joueur restent les siens")
	player:SetAttribute("OthersFx", false)
	check(S.Flag(player, "Others") == false, "ULTRA : OTHERS' TRAILS suit le joueur")
	check(S.Rival("Perf").Key == "Ultra" and S.Rival("Ultra").Key == "Perf" and S.Rival("Shake") == nil, "rivales : PERFORMANCE et ULTRA seulement")
	local both = S.Sanitize({ Perf = true, Ultra = true })
	check(both.Ultra == true and both.Perf == false, "profil avec les deux : ULTRA seul")
	local old = S.Sanitize({ Perf = true, Music = 0.4 })
	check(old.Perf == true and old.Ultra == nil and old.Music == 0.4, "ancien profil : PERFORMANCE MODE gardé, pas d'ULTRA")
	check(S.Sanitize({ Ultra = "yes" }).Ultra == nil and S.Sanitize(nil).Ultra == nil, "champ abîmé ou absent : éteint")
end

print(`{checks} vérification(s), {fails} échec(s)`)

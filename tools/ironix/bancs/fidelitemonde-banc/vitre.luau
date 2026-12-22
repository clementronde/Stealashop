---------------------------------------------------------------- banc fidelitemonde, point 2 : paillettes de chaque coup sur une vitrine
-- Après le monde du banc a16 (copie a44, dans le dépôt) : vrais WindowService (serveur), WindowController et ShatterController
-- (client). Un autre joueur frappe la vitre A ; on lit l'émetteur des paillettes FX_GlassSparkle de ce coup.
-- VITRE_MODE = "on" : Features.ProtoFidelityWorld = true ; "off" : false (hors DEV : coupé).
-- Attendus en littéraux : les 10 valeurs du prototype validé par Clément (tools/clement/vitre_creuse_prototype.luau, burst,
-- lignes 118 à 127) allumé ; les valeurs d'avant (Config/Shatter.Particles.Sparkle, V0) coupé. 24 paillettes dans les deux cas.
local ON = VITRE_MODE == "on"

-- Faux Roblox complété : propriétés lues par WindowController depuis la barre de PV posée sur la vitre (L-889, 13/12).
do
	local function known(inst, key, value)
		rawget(inst, "_known")[key] = true
		if rawget(inst, "_props")[key] == nil then
			rawget(inst, "_props")[key] = value
		end
	end
	for _, gui in ReplicatedStorage.Assets.UI:GetDescendants() do
		if gui:IsA("BillboardGui") then
			known(gui, "SizeOffset", Vector2.new(0, 0))
		end
	end
	known(Workspace.CurrentCamera, "ViewportSize", Vector2.new(1280, 720))
end

local function main()
	print(`== Paillettes d'un coup sur la vitre (interrupteur {if ON then "allumé" else "coupé"})`)
	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local WC = requireModule(MODULES["client/Controllers/WindowController.luau"], "client")
	local SC = requireModule(MODULES["client/Controllers/ShatterController.luau"], "client")
	WC.Init()
	taskLib.spawn(WC.Start)
	taskLib.spawn(SC.Start)
	step(0.5)

	local t0 = now()
	for _, handler in FAKE_REMOTES.HitWindow.serverHandlers do
		taskLib.spawn(handler, OTHER, "STORE_Z1_Superette")
	end
	step(0.1)
	local sparkle = nil
	local count = 0
	for _, e in EMIT_LOG do
		if e.t >= t0 and e.texture == "rbxassetid://9" then
			sparkle = e
			count += 1
		end
	end
	check(count == 1 and sparkle ~= nil and sparkle.count == 24, `un seul envoi de 24 paillettes FX_GlassSparkle (envois : {count})`)
	if sparkle == nil then
		return summary()
	end
	local p = sparkle.emitter
	local function seq(s)
		local k = s.Keypoints
		return k[1].Value, k[#k].Value, #k
	end
	local function rgb(c)
		return math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)
	end
	local s0, s1 = seq(p.Size)
	local c0, c1 = p.Color.Keypoints[1].Value, p.Color.Keypoints[#p.Color.Keypoints].Value
	local r0, g0, b0 = rgb(c0)
	local r1, g1, b1 = rgb(c1)
	local t0v, t1v, tn = seq(p.Transparency)
	check(sparkle.up.Z < -0.99, "paillettes vers la rue (côté du frappeur), comme avant")
	if ON then
		check(near(s0, 0.38) and near(s1, 0), `taille 0,38 → 0 (lu : {s0} → {s1})`)
		check(near(p.Speed.Min, 8) and near(p.Speed.Max, 18), `vitesse 8 à 18 (lu : {p.Speed.Min} à {p.Speed.Max})`)
		check(near(p.Lifetime.Min, 0.35) and near(p.Lifetime.Max, 0.75), `durée 0,35 à 0,75 (lu : {p.Lifetime.Min} à {p.Lifetime.Max})`)
		check(near(p.SpreadAngle.X, 75) and near(p.SpreadAngle.Y, 75), `ouverture 75° (lu : {p.SpreadAngle.X})`)
		check(r0 == 255 and g0 == 255 and b0 == 255 and r1 == 170 and g1 == 225 and b1 == 255, `dégradé blanc → (170, 225, 255) (lu : ({r0}, {g0}, {b0}) → ({r1}, {g1}, {b1}))`)
		check(near(p.LightEmission, 0.7), `LightEmission 0,7 (lu : {p.LightEmission})`)
		check(near(p.Acceleration.X, 0) and near(p.Acceleration.Y, -45) and near(p.Acceleration.Z, 0), `gravité −45 (lu : {p.Acceleration.Y})`)
		check(near(p.Drag, 2), `Drag 2 (lu : {p.Drag})`)
		check(near(p.RotSpeed.Min, -360) and near(p.RotSpeed.Max, 360), `RotSpeed ±360 (lu : {p.RotSpeed.Min} à {p.RotSpeed.Max})`)
		check(near(t0v, 0) and near(t1v, 0), `opaque toute la vie, sans fondu (lu : {t0v} → {t1v}, {tn} points)`)
	else
		check(near(s0, 0.35) and near(s1, 0), `coupé : taille 0,35 → 0 comme avant (lu : {s0})`)
		check(near(p.Speed.Min, 6) and near(p.Speed.Max, 16), `coupé : vitesse 6 à 16 (lu : {p.Speed.Min})`)
		check(near(p.Lifetime.Min, 0.35) and near(p.Lifetime.Max, 0.8), `coupé : durée 0,35 à 0,8 (lu : {p.Lifetime.Max})`)
		check(near(p.SpreadAngle.X, 70), `coupé : ouverture 70° (lu : {p.SpreadAngle.X})`)
		check(r0 == 235 and g0 == 248 and b0 == 255 and r1 == 235 and g1 == 248 and b1 == 255, `coupé : couleur unie (235, 248, 255) (lu : ({r0}, {g0}, {b0}))`)
		check(near(p.LightEmission, 1), `coupé : LightEmission 1 (lu : {p.LightEmission})`)
		check(near(p.Acceleration.Y, -58.86), `coupé : gravité −196,2 × 0,3 = −58,86 (lu : {p.Acceleration.Y})`)
		check(near(p.Drag, 0), `coupé : sans Drag (lu : {p.Drag})`)
		check(near(p.RotSpeed.Min, -180) and near(p.RotSpeed.Max, 180), `coupé : RotSpeed ±180 (lu : {p.RotSpeed.Min})`)
		check(tn == 3 and near(t0v, 0) and near(t1v, 1), `coupé : fondu de 0,6 à 1 comme avant (lu : {tn} points)`)
	end
	-- Le nuage du coup et les paillettes de la casse ne changent pas.
	local puff = 0
	for _, e in EMIT_LOG do
		if e.t >= t0 and e.texture ~= "rbxassetid://9" then
			puff += 1
		end
	end
	check(puff == 1, `un petit nuage, inchangé (envois : {puff})`)
	summary()
end
main()

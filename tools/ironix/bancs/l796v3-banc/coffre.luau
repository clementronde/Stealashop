---------------------------------------------------------------- banc l796v3 (L-796 v3, Fortune Vault qui se casse en entier, 13/12)
-- Après le monde du banc a16 : un coffre ENV_Event_FortuneVault de Clément (sol, porte Window, dossier BreaksAway avec murs,
-- toit, enseigne à image et écran, néon à lumière ; WindowFractured à UseDir avec 9 éclats Shard_NN portant Dir, Lift, Wave,
-- BrokenTransparency), posé tourné de 90° sur un point FortuneVaultSpawn ; vrais FortuneTowerService et WindowService (serveur),
-- WindowController et ShatterController (client). COFFRE_MODE = "on" : Features.FortuneVaultBreak = true ; "off" : tels quels.
-- Attentes en littéraux (ligne L-796, Config/Shatter.Vault : temps 0 / 0,3 / 0,55 / 0,8 s, fondu 1,5 s + 0,8 s).
local ON = COFFRE_MODE == "on"
local CENTER = Vector3.new(80, 0, -60) -- pivot du coffre posé (bas au centre)
local ROT = CFrame.Angles(0, math.rad(90), 0) -- local (x, y, z) → monde (z, y, −x)

local function v(x, y, z)
	return Vector3.new(x, y, z)
end
local function flat(p)
	return Vector3.new(p.X, 0, p.Z)
end

-- Le modèle de Clément (repère local : pivot en bas au centre, face avant vers −Z).
local assets = ReplicatedStorage.Assets
new("Sound", { Name = "Vault_Break", PlaybackSpeed = 1 }, assets.Sounds)
local template = new("Model", { Name = "ENV_Event_FortuneVault" })
new("Part", { Name = "Floor", Size = v(36, 0.45, 22), CFrame = CFrame.new(0, 0.225, 0) }, template)
new("Part", { Name = "Window", Size = v(16, 13, 1.4), CFrame = CFrame.new(0, 7, -11) }, template)
local away = new("Folder", { Name = "BreaksAway" }, template)
new("Part", { Name = "Wall_L", Size = v(1.2, 18.55, 22), CFrame = CFrame.new(-17.4, 9.7, 0) }, away)
new("Part", { Name = "Wall_R", Size = v(1.2, 18.55, 22), CFrame = CFrame.new(17.4, 9.7, 0) }, away)
new("Part", { Name = "Wall_Back", Size = v(33.6, 18.55, 1.2), CFrame = CFrame.new(0, 9.7, 10.4) }, away)
new("Part", { Name = "Roof", Size = v(36.8, 1.2, 22.8), CFrame = CFrame.new(0, 19.6, 0) }, away)
local sign = new("Part", { Name = "VaultSign", Size = v(22, 3.2, 0.5), CFrame = CFrame.new(0, 15.5, -11.5) }, away)
new("Decal", { Name = "Logo", Transparency = 0 }, sign)
new("SurfaceGui", { Name = "Label" }, sign)
local neon = new("Part", { Name = "CeilingLight_1", Size = v(4, 0.4, 1), CFrame = CFrame.new(0, 18.8, 0) }, away)
new("PointLight", { Name = "Glow" }, neon)
local fractured = new("Model", { Name = "WindowFractured" }, template)
fractured:SetAttribute("UseDir", true)
-- { nom, taille, position locale, Dir locale (nil = absent), Lift, Wave (nil = absent), BrokenTransparency }
local SHARDS = {
	{ "Shard_01", v(8, 13, 1.4), v(-4, 7, -11), v(0, 0, -1), 0.2, 1, 0.3 },
	{ "Shard_02", v(8, 13, 1.4), v(4, 7, -11), v(0.6, 0, -0.8), 0.2, 1, 0 },
	{ "Shard_03", v(2, 2, 0.5), v(0, 7, -11.8), nil, nil, nil, 0 }, -- moyeu de la roue : ni Dir, ni Lift, ni Wave
	{ "Shard_04", v(6, 18, 1.2), v(-12, 9, -11), v(-0.6, 0, -0.8), 0.1, 2, 0 },
	{ "Shard_05", v(6, 18, 1.2), v(12, 9, -11), v(0.6, 0, -0.8), 0.1, 2, 0 },
	{ "Shard_06", v(1.2, 18.55, 7), v(-17.4, 9.7, 0), v(-1, 0, 0), 0, 3, 0 },
	{ "Shard_07", v(1.2, 18.55, 7), v(17.4, 9.7, 0), v(-1, 0, 0), 0, 3, 0 }, -- Dir fausse : vers le centre
	{ "Shard_08", v(11, 18.55, 1.2), v(0, 9.7, 10.4), v(0, 0, 1), 0, 3, 0 },
	{ "Shard_09", v(18, 1.2, 11), v(9, 19.6, 5.5), v(0.7071, 0, 0.7071), 0.9, 4, 0 },
}
for _, s in SHARDS do
	local part = new("Part", { Name = s[1], Size = s[2], CFrame = CFrame.new(s[3]), Transparency = 1, CanCollide = false, CanQuery = false }, fractured)
	if s[4] then
		part:SetAttribute("Dir", s[4])
	end
	if s[5] then
		part:SetAttribute("Lift", s[5])
	end
	if s[6] then
		part:SetAttribute("Wave", s[6])
	end
	part:SetAttribute("BrokenTransparency", s[7])
end
template.Parent = assets
local spawnPoint = new("Part", { Name = "VaultSpot", Size = v(1, 1, 1), CFrame = CFrame.new(CENTER) * ROT, CanCollide = false, CanQuery = false, Transparency = 1 }, Workspace.Map)
addTag(spawnPoint, "FortuneVaultSpawn")

-- Attendu, en littéraux : temps de départ et direction à plat dans le monde (Dir locale tournée de 90°, retournée si elle
-- pointe vers le centre ; sans Dir : l'écart depuis le centre).
local EXPECT = {
	Shard_01 = { wave = 1, dir = v(-1, 0, 0), lift = 0.2 },
	Shard_02 = { wave = 1, dir = v(-0.8, 0, -0.6), lift = 0.2 },
	Shard_03 = { wave = 1, dir = v(-1, 0, 0), lift = 0 },
	Shard_04 = { wave = 2, dir = v(-0.8, 0, 0.6), lift = 0.1 },
	Shard_05 = { wave = 2, dir = v(-0.8, 0, -0.6), lift = 0.1 },
	Shard_06 = { wave = 3, dir = v(0, 0, 1), lift = 0 },
	Shard_07 = { wave = 3, dir = v(0, 0, -1), lift = 0 },
	Shard_08 = { wave = 3, dir = v(1, 0, 0), lift = 0 },
	Shard_09 = { wave = 4, dir = v(0.7071, 0, -0.7071), lift = 0.9 },
}
local WAVE_AT = { 0, 0.3, 0.55, 0.8 }

local function fxShards()
	local out = {}
	local f = Workspace:FindFirstChild("_ShatterFX")
	for _, d in if f then f:GetChildren() else {} do
		if string.match(d.Name, "^Shard_%d+$") then
			out[d.Name] = d
		end
	end
	return out
end
local function count(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end
local function soundsSince(name, t)
	local n = 0
	for _, e in SOUND_LOG do
		if e.name == name and e.t >= t then
			n += 1
		end
	end
	return n
end
local function dustSince(t)
	local n = 0
	for _, e in EMIT_LOG do
		if e.t >= t and e.texture == "rbxasset://textures/particles/smoke_main.dds" then
			n += 1
		end
	end
	return n
end

local function main()
	print(`== Banc l796v3, Fortune Vault qui se casse en entier (interrupteur {if ON then "allumé" else "coupé"})`)
	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local FT = requireModule(MODULES["server/Services/FortuneTowerService.luau"], "server")
	FT.Init()
	local WC = requireModule(MODULES["client/Controllers/WindowController.luau"], "client")
	local SC = requireModule(MODULES["client/Controllers/ShatterController.luau"], "client")
	WC.Init()
	taskLib.spawn(WC.Start)
	taskLib.spawn(SC.Start)
	step(0.3)

	print("\n== 1. Apparition : coffre posé, murs et toit debout, éclats invisibles")
	local ok, msg = FT.Force("Spawn")
	check(ok, `Force Spawn : {msg}`)
	step(0.1)
	local vault = Workspace:FindFirstChild("FortuneVault")
	check(vault ~= nil, "coffre FortuneVault dans le Workspace")
	if vault == nil then
		return summary()
	end
	check((vault:GetPivot().Position - CENTER).Magnitude < 1e-3, "pivot sur le point FortuneVaultSpawn")
	local start = {}
	for _, s in SHARDS do
		local part = vault.WindowFractured:FindFirstChild(s[1])
		start[s[1]] = part.Position
	end
	check((start.Shard_07 - v(80, 9.7, -77.4)).Magnitude < 1e-3, "Shard_07 (mur droit) posé à (80 ; 9,7 ; −77,4)")
	local wallL = vault.BreaksAway.Wall_L
	check(wallL.Transparency == 0 and wallL.CanCollide == true, "mur gauche visible et bloquant avant la casse")
	check(count(fxShards()) == 0, "aucun éclat local avant la casse")

	print("\n== 2. Ouverture (coup final) : serveur")
	local t0 = now()
	ok, msg = FT.Force("Open")
	check(ok, `Force Open : {msg}`)
	check(vault.Window.Transparency == 1 and vault.Window.CanCollide == false, "porte Window cachée (comme avant)")
	check(vault.Floor.Transparency == 0 and vault.Floor.CanCollide == true, "sol du coffre jamais touché")
	local hiddenAll = true
	for _, d in vault.BreaksAway:GetDescendants() do
		if d:IsA("BasePart") and not (d.Transparency == 1 and d.CanCollide == false and d.CanQuery == false and d.CanTouch == false) then
			hiddenAll = false
		end
	end
	local decal = vault.BreaksAway.VaultSign.Logo
	local gui = vault.BreaksAway.VaultSign.Label
	local light = vault.BreaksAway.CeilingLight_1.Glow
	if ON then
		check(hiddenAll, "BreaksAway : chaque pièce Transparency 1, sans collision, ni requête ni toucher")
		check(decal.Transparency == 1 and gui.Enabled == false and light.Enabled == false, "BreaksAway : image, écran et lumière éteints")
	else
		check(wallL.Transparency == 0 and wallL.CanCollide == true and vault.BreaksAway.Roof.Transparency == 0, "coupé : murs et toit debout, comme avant")
		check(decal.Transparency == 0 and gui.Enabled == true and light.Enabled == true, "coupé : image, écran et lumière intacts")
	end

	print("\n== 3. Éclats posés à la place des pièces, puis lancés par temps")
	step(1 / 60)
	local fx = fxShards()
	if not ON then
		check(count(fx) == 0, "coupé : aucun éclat (la porte seule disparaît, comme avant)")
		step(3.5)
		check(count(fxShards()) == 0, "coupé : toujours aucun éclat")
		check(soundsSince("Vault_Break", t0) == 0 and dustSince(t0) == 0, "coupé : ni son Vault_Break ni poussière")
		return summary()
	end
	check(count(fx) == 9, `9 éclats locaux (lu : {count(fx)})`)
	check(fx.Shard_01 and near(fx.Shard_01.Transparency, 0.3), "Shard_01 : BrokenTransparency 0,3 lue (pas le repli 0,5)")
	check(fx.Shard_02 and fx.Shard_02.Transparency == 0, "Shard_02 : BrokenTransparency 0 lue")
	check(fx.Shard_02 and fx.Shard_02.CanCollide == false and fx.Shard_02.Anchored == true, "éclat local ancré, sans collision")
	local function moved(name)
		local part = fx[name]
		return part ~= nil and (part.Position - start[name]).Magnitude > 0.05
	end
	local function still(name)
		local part = fx[name]
		return part ~= nil and (part.Position - start[name]).Magnitude < 1e-6
	end
	local CHECKPOINTS = { 0.2, 0.45, 0.7, 0.95 } -- juste après le départ des temps 1 à 4
	for index, at in CHECKPOINTS do
		step(at - (now() - t0))
		local movedOk, stillOk = true, true
		for name, e in EXPECT do
			if e.wave <= index and not moved(name) then
				movedOk = false
			elseif e.wave > index and not still(name) then
				stillOk = false
			end
		end
		check(movedOk, `t = {at} s : les éclats des temps 1 à {index} sont partis`)
		if index < 4 then
			check(stillOk, `t = {at} s : ceux des temps {index + 1} et après tiennent encore à leur place`)
		end
		if index == 4 then
			check(fx.Shard_09.Position.Y > start.Shard_09.Y + 0.5, `toit (Lift 0,9) lancé vers le haut (y {start.Shard_09.Y} → {math.floor(fx.Shard_09.Position.Y * 100) / 100})`)
		end
		if index == 3 then
			check(fx.Shard_06.Position.Y <= start.Shard_06.Y + 1e-3, "mur gauche (Lift 0) : pas de saut vers le haut")
		end
	end

	print("\n== 4. Directions : Dir tournée par le coffre, jamais vers le centre")
	step(1.35 - (now() - t0))
	for name, e in EXPECT do
		local part = fx[name]
		local d = flat(part.Position - start[name])
		local along = if d.Magnitude > 1e-3 then d.Unit:Dot(e.dir) else -1
		check(along > 0.95, `{name} : parti selon {e.dir} (produit {math.floor(along * 1000) / 1000})`)
		local before = flat(start[name] - CENTER).Magnitude
		local after = flat(part.Position - CENTER).Magnitude
		check(after > before + 1, `{name} : plus loin du centre ({math.floor(before * 10) / 10} → {math.floor(after * 10) / 10} studs)`)
	end

	print("\n== 5. Tombés et couchés, puis fondu et retrait")
	check(fx.Shard_01.Position.Y < 2 and fx.Shard_02.Position.Y < 2 and fx.Shard_04.Position.Y < 2.5, "porte et façade au sol (couchées)")
	step(1.9 - (now() - t0))
	local alpha = fx.Shard_02.Transparency
	check(alpha > 0.3 and alpha < 0.7, `temps 1 à mi-fondu à 1,9 s (Transparency {math.floor(alpha * 100) / 100})`)
	check(fx.Shard_09.Transparency == 0, "toit (temps 4) pas encore effacé à 1,9 s")
	step(2.4 - (now() - t0))
	local left = fxShards()
	check(left.Shard_01 == nil and left.Shard_02 == nil and left.Shard_03 == nil, "temps 1 détruit à 2,4 s (fini à 2,3 s)")
	check(left.Shard_09 ~= nil, "toit encore là à 2,4 s (fini à 3,1 s)")
	step(3.3 - (now() - t0))
	check(count(fxShards()) == 0, "plus aucun éclat à 3,3 s : rien ne reste au sol")
	check(soundsSince("Vault_Break", t0) == 1, `un seul son Vault_Break (lu : {soundsSince("Vault_Break", t0)})`)
	check(soundsSince("Glass_BreakThud", t0) + soundsSince("Glass_BreakShatter", t0) + soundsSince("Glass_BreakDebris", t0) == 0, "aucun son de verre de la vitrine")
	check(dustSince(t0) == 4, `poussière à chacun des 4 temps (lu : {dustSince(t0)})`)

	print("\n== 6. Version légère (effets réduits) : un éclat sur deux par temps")
	LOCAL:SetAttribute("VfxEnabled", false)
	ok = FT.Force("Spawn")
	step(0.1)
	vault = Workspace:FindFirstChild("FortuneVault")
	ok = ok and FT.Force("Open")
	step(1 / 60)
	local light = fxShards()
	local names = {}
	for name in light do
		table.insert(names, name)
	end
	table.sort(names)
	check(table.concat(names, " ") == "Shard_01 Shard_03 Shard_04 Shard_06 Shard_08 Shard_09", `6 éclats : {table.concat(names, " ")}`)
	step(3.5)
	check(count(fxShards()) == 0, "version légère : tout retiré")
	LOCAL:SetAttribute("VfxEnabled", nil)

	print("\n== 7. Ouverture apprise trop tard (streaming) : pas de casse")
	FT.Force("Spawn")
	step(0.1)
	vault = Workspace:FindFirstChild("FortuneVault")
	vault:SetAttribute("OpenedAt", now() - 5)
	step(0.5)
	check(count(fxShards()) == 0, "OpenedAt vieux de 5 s : aucun éclat")
	FT.Force("Seal")
	step(0.1)

	print("\n== 8. Repli : ni BreaksAway ni UseDir, la porte seule disparaît (comme aujourd'hui)")
	template.BreaksAway:Destroy()
	template.WindowFractured:SetAttribute("UseDir", nil)
	FT.Force("Spawn")
	step(0.1)
	vault = Workspace:FindFirstChild("FortuneVault")
	local t1 = now()
	FT.Force("Open")
	step(0.5)
	check(vault.Window.Transparency == 1, "porte cachée")
	check(count(fxShards()) == 0, "sans UseDir : aucun éclat")
	check(soundsSince("Vault_Break", t1) == 0, "sans UseDir : aucun son")
	summary()
end

local ok, err = pcall(main)
if not ok then
	FAILS += 1
	print("  ÉCHEC erreur : " .. tostring(err))
	summary()
end

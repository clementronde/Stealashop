-- Banc equipements, passes « defauts » et « repos » (22/12) : défauts trouvés en relecture. Attentes en littéraux.
--   defauts  GearDev allumé : immobilisations à la suite, joueur retenu qui frappe ou ramasse, Id inconnus du profil,
--            invisibilité, recharges, télémétrie, mort et départ avec chaque effet
--   repos    interrupteurs du fichier (coupés) : la batte garde ses règles, rien n'est lu ni posé par les équipements
do
	local ON = GEAR_PASS == "defauts"
	BENCH_PRODUCT_IDS.Pick = function() return 0 end
	function Methods.GetNetworkPing() return 0.05 end
	OverlapParams = { new = function() return {} end }
	function Methods.GetPartsInPart() return {} end
	function Methods.UnequipTools() end
	local USE, BUY = {}, {}
	FAKE_NET.Server.UseGear = { Connect = function(_, fn) table.insert(USE, fn) end }
	FAKE_NET.Server.BuyGear = { Connect = function(_, fn) table.insert(BUY, fn) end }
	local IDS = { "Speed", "Springs", "Invisible", "Slap", "Trap", "Taser", "Handcuffs", "Lasso" }
	local HAND = { "Slap", "Trap", "Taser", "Handcuffs", "Lasso" }
	local function arm(p, owned)
		PROFILES[p] = { Cash = 0, Gear = owned }
		SPEED[p] = SPEED[p] or {}
		if p:FindFirstChild("Backpack") == nil then
			new("Backpack", { Name = "Backpack" }, p)
		end
	end
	for _, p in { A, B, C, D } do
		arm(p, table.clone(IDS))
	end
	local Gear = requireModule(MODULES["shared/Config/Gear.luau"], "server")
	local Invisible = requireModule(MODULES["server/Services/InvisibleService.luau"], "server")
	local Carry = requireModule(MODULES["server/Services/CarryService.luau"], "server")
	local G = requireModule(MODULES["server/Services/GearService.luau"], "server")
	-- Objet au sol près d'un joueur, ramassé par le vrai GrabDropped.
	local DROP_AT, PICKED = nil, {}
	Carry.IsFallenDrop = function() return DROP_AT ~= nil end
	Carry.GetDrop = function()
		if DROP_AT == nil then return nil, nil end
		return { Kind = "NPCItem", ItemId = "V", Rarity = "Rare" }, DROP_AT
	end
	Carry.PickUpDrop = function(p) table.insert(PICKED, p); return true end
	G.Init()
	taskLib.spawn(G.Start)
	step(0.2)

	local function take(p) -- tous ses outils en main
		for _, tool in p.Backpack:GetChildren() do
			tool.Parent = p.Character
		end
	end
	local function clean()
		step(62, 4)
		reset()
		DROP_AT = nil
	end
	local function held(p) -- immobilisé, assommé ou au sol
		return SPEED[p].GearHold ~= nil or Service.IsStunned(p) or Service.IsRagdolled(p)
	end
	local function free(p)
		return not held(p) and p:GetAttribute("GearEffect") == nil
	end
	local function grab(p) -- maintien entier de 0,5 s
		local n = #PICKED
		DROP_AT = rootOf(p).Position
		GRAB(p, "sol", "Begin")
		step(0.5)
		GRAB(p, "sol", "End")
		DROP_AT = nil
		return #PICKED == n + 1
	end

	if not ON then
		print("-- Coupé : la batte d'avant")
		for _, id in HAND do
			B:SetAttribute("GearEffect", id) -- même posé par erreur : jamais lu
			clean(); duel(B); place(B, v(14, 3, 0), v(-1, 0, 0))
			check(swing(B) ~= nil and HITS[#HITS].target == A, `Z1 {id} : B frappe comme avant`)
			clean(); place(B, v(30, 3, 0))
			check(grab(B), `Z2 {id} : B ramasse comme avant`)
		end
		B:SetAttribute("GearEffect", nil)
		clean(); duel(B)
		check(Service.Fling(B, v(1, 0, 0), 2, 0.3) and Service.IsRagdolled(B) and not Service.IsStunned(B), "Z3 au sol sans être assommé (projection du code)")
		place(B, v(14, 3, 0), v(-1, 0, 0))
		check(swing(B) ~= nil, "Z4 il frappe comme avant")
		check(#ECO == 0 and #USE == 0 and #BUY == 0 and #PROFILE_LOADED == 0 and B:GetAttribute("GearOwned") == nil, "Z5 aucun écouteur, envoi ni attribut")
		summary()
		return
	end

	for _, p in { A, B, C, D } do
		take(p)
	end
	-- `user` se sert de `id` sur B (piège : déjà posé, B marche dessus). Vrai : B est touché.
	local function set(user, id, x)
		if id == "Trap" then
			place(user, v(x, 3, 0), v(1, 0, 0))
			assert((G.Use(user, "Trap")) == true, "piège pas posé")
			step(1.1)
			place(user, v(x, 3, 200))
		end
	end
	local function apply(user, id, x)
		if id == "Trap" then
			place(B, v(x, 3, 0), v(-1, 0, 0))
			local laid = #Workspace.GearTraps:GetChildren()
			step(0.25)
			return SPEED[B].GearHold == 0 and #Workspace.GearTraps:GetChildren() == laid - 1
		end
		local d = if id == "Lasso" then 15 else 4
		place(B, v(x, 3, 0), v(-1, 0, 0))
		place(user, v(x - d, 3, 0), v(1, 0, 0))
		return (G.Use(user, id)) == true
	end

	print("-- Deux immobilisations à la suite : les 25 paires, par deux joueurs")
	for _, first in HAND do
		for _, second in HAND do
			clean()
			set(D, second, 60)
			set(A, first, 20)
			local hit = apply(A, first, 20)
			local t0 = now()
			place(A, v(20, 3, 200))
			step(0.5)
			local during = apply(D, second, 60)
			place(D, v(60, 3, 200))
			step(3.3 - (now() - t0))
			place(B, v(100, 3, 0))
			local loose = free(B)
			local after = apply(D, second, 60)
			local still = free(B)
			place(D, v(60, 3, 200)); place(B, v(100, 3, 0))
			step(8.3 - (now() - t0))
			local late = apply(D, second, 60)
			check(hit and not during and loose and not after and still and late,
				`N1 {first} puis {second} : pas pendant, pas à 3,3 s, de nouveau à 8,3 s (lu {hit}, {during}, {loose}, {after}, {still}, {late})`)
		end
	end

	print("-- La batte simple ne change pas")
	for _, id in { "Handcuffs", "Slap", "Taser" } do
		clean()
		apply(A, id, 20)
		step(3.2)
		duel(B)
		check(free(B) and swing(A) ~= nil and Service.IsStunned(B), `N2 {id} puis batte : touché, comme avant`)
	end
	clean(); duel(B); swing(A); step(2.3)
	check(free(B) and apply(D, "Handcuffs", 20), "N3 batte puis menottes : possible, comme avant (la batte ne donne pas d'immunité)")
	clean(); apply(A, "Handcuffs", 20); place(A, v(20, 3, 200)); place(C, v(18, 3, 3), v(0, 0, -1)); place(D, v(18, 3, 0), v(0, 0, 1))
	check((G.Use(D, "Slap")) == true and HITS[#HITS].target == C, "N4 cible immunisée à côté : la gifle prend l'autre joueur")

	print("-- Retenu : ni coup de batte, ni ramassage")
	local LAST = { Trap = 2.2, Handcuffs = 3.2, Lasso = 2.2 }
	for _, id in { "Trap", "Handcuffs", "Lasso" } do
		clean(); set(A, id, 20)
		check(apply(A, id, 20) and not free(B), `H1 {id} : pris`)
		place(C, rootOf(B).Position + v(-4, 0, 0))
		place(B, rootOf(B).Position, v(-1, 0, 0))
		check(swing(B) == nil, `H2 {id} : ne frappe pas`)
		check(not grab(B), `H3 {id} : ne ramasse pas`)
		step(LAST[id])
		place(C, v(20, 3, 0)); place(B, v(24, 3, 0), v(-1, 0, 0))
		check(free(B) and swing(B) ~= nil, `H4 {id} : libre, il frappe`)
		check(grab(B), `H5 {id} : libre, il ramasse`)
		clean(); set(A, id, 20)
		place(B, v(20, 3, 60)); step(0.1)
		DROP_AT = v(20, 3, 0)
		place(B, v(20, 3, 6)); GRAB(B, "sol", "Begin"); step(0.05)
		local n = #PICKED
		apply(A, id, 20); step(0.5); GRAB(B, "sol", "End")
		check(#PICKED == n and not free(B), `H6 {id} : pris pendant le maintien, l'objet reste au sol`)
	end

	print("-- Id d'une version plus récente")
	clean()
	PROFILES[C] = { Cash = 5e7, Gear = { "Jetpack", "Trap", "Jetpack2" } }
	PROFILE_LOADED[1](C)
	check(C:GetAttribute("GearOwned") == "Trap", "U1 inconnu : pas montré")
	check(G.Buy(C, "Slap") and table.concat(PROFILES[C].Gear, ",") == "Jetpack,Trap,Jetpack2,Slap", `U2 achat : les inconnus restent au profil (lu {table.concat(PROFILES[C].Gear, ",")})`)
	check(PROFILES[C].Cash == 0 and C:GetAttribute("GearOwned") == "Trap,Slap", "U3 débité une fois, possédé")
	check(not G.Buy(C, "Jetpack") and not G.Owns(C, "Jetpack") and (G.Use(C, "Jetpack")) == false, "U4 inconnu : ni achat ni usage")
	PROFILES[C] = { Cash = 5e4 }
	check(G.Buy(C, "Springs") and table.concat(PROFILES[C].Gear, ",") == "Springs", "U5 premier achat, champ absent")
	PROFILES[C] = { Cash = 5e4, Gear = "abîmé" }
	check(G.Buy(C, "Springs") and table.concat(PROFILES[C].Gear, ",") == "Springs", "U6 champ abîmé : l'achat passe quand même")

	print("-- Télémétrie des achats")
	table.clear(ECO)
	PROFILES[C] = { Cash = 5e7 + 7 }
	G.Buy(C, "Slap")
	local e = ECO[1]
	check(#ECO == 1 and e.player == C and e.flow == "Sink" and e.amount == 5e7 and e.sku == "Slap" and e.balance == 7, "E1 une dépense, son prix, son Id, le solde après")
	G.Buy(C, "Slap"); G.Buy(C, "Taser"); G.Buy(C, "Jetpack")
	check(#ECO == 1, "E2 déjà possédé, trop cher ou inconnu : rien d'envoyé")
	ECO_BROKEN = true
	PROFILES[C] = { Cash = 5e4 }
	local okBuy, bought = pcall(G.Buy, C, "Springs")
	check(okBuy and bought == true and G.Owns(C, "Springs"), "E3 télémétrie en panne : l'achat est donné")
	ECO_BROKEN = false
	PROFILES[C] = { Cash = 0, Gear = table.clone(IDS) }

	print("-- Mort : corps neuf")
	local function newBody(p) -- meurt, puis réapparaît 1 s plus tard
		p.Character.Humanoid.Health = 0
		step(1)
		local spare = addPlayer("Corps", 90)
		local body = spare.Character
		spare.Character = nil
		spare:Destroy()
		p.Character:Destroy()
		p.Character = body
		body.Name = p.Name
		p.CharacterAdded:Fire(body)
		for _, id in HAND do -- outils redonnés à la main (Backpack refait par Roblox)
			local tool = new("Tool", { Name = "TOOL_" .. id }, body)
			tool:SetAttribute("GearId", id)
		end
		step(0.1)
	end
	clean(); G.Use(B, "Speed"); newBody(B)
	check(SPEED[B].GearSpeed == nil, "K1 Speed : marche rendue")
	clean(); G.Use(B, "Springs"); newBody(B)
	check(B.Character.Humanoid.JumpHeight == 7.2, "K2 Springs : saut du corps neuf intact"); step(8); check(B.Character.Humanoid.JumpHeight == 7.2, "K2b et il le reste")
	clean(); G.Use(B, "Invisible"); check(Invisible.Hidden(B), "K3 Invisible : caché"); newBody(B)
	check(not Invisible.Hidden(B) and B:GetAttribute("InvisibleEndsAt") == nil, "K3b après la mort : visible")
	for _, id in HAND do
		clean(); set(A, id, 20); apply(A, id, 20); newBody(B)
		check(SPEED[B].GearHold == nil and B:GetAttribute("GearEffect") == nil and not Service.IsRagdolled(B), `K4 {id} : la victime renaît libre`)
		step(3); check(free(B), `K5 {id} : rien ne revient ensuite`)
		clean(); set(A, id, 20); apply(A, id, 20); newBody(A); step(3)
		check(free(B), `K6 {id} : le lanceur meurt, la victime est relâchée à l'heure`)
	end

	print("-- Invisibilité : boost Robux et objet en main")
	clean(); G.Use(B, "Invisible"); B:SetAttribute("InvisibleEndsAt", now() + 120); newBody(B)
	check(Invisible.Hidden(B), "I1 boost Robux acheté après : gardé à la mort")
	B:SetAttribute("InvisibleEndsAt", nil)
	clean(); local robux = now() + 6; B:SetAttribute("InvisibleEndsAt", robux); G.Use(B, "Invisible")
	check(B:GetAttribute("InvisibleEndsAt") > robux, "I2 boost Robux presque fini : prolongé"); newBody(B)
	check(B:GetAttribute("InvisibleEndsAt") == robux, "I3 à la mort, la fin du boost Robux revient")
	B:SetAttribute("InvisibleEndsAt", nil)
	clean(); B:SetAttribute("HeldItem", "uid1")
	check((G.Use(B, "Invisible")) == false and B:GetAttribute("InvisibleEndsAt") == nil, "I4 objet en main : refusé")
	B:SetAttribute("HeldItem", nil)
	check((G.Use(B, "Invisible")) == true and Invisible.Hidden(B), "I5 le refus n'a pas coûté la recharge")

	print("-- Départ et retour")
	local function leave(p)
		Players.PlayerRemoving:Fire(p)
		p.Character:Destroy()
		p:Destroy()
	end
	local function back(name, id)
		local p = addPlayer(name, id)
		PARK[p] = v(500, 3, 200 + id)
		arm(p, table.clone(IDS))
		Players.PlayerAdded:Fire(p)
		PROFILE_LOADED[1](p)
		take(p)
		return p
	end
	for _, id in HAND do -- la victime part, avec chaque effet
		local E = back("Partant", 50)
		clean()
		local keep = B; B = E
		set(A, id, 20); local hit = apply(A, id, 20)
		PARK[E] = nil; leave(E); step(4)
		B = back("Partant", 50)
		check(hit and free(B) and SPEED[B].GearHold == nil, `Q1 {id} : la victime part et revient libre`)
		PARK[B] = nil; leave(B); B = keep
	end
	for _, id in HAND do -- le lanceur part
		local E = back("Lanceur", 51)
		clean(); set(E, id, 20)
		if id == "Trap" then
			PARK[E] = nil; leave(E); step(0.2)
			check(not apply(A, "Trap", 20) and #Workspace.GearTraps:GetChildren() == 0, "Q2 Trap : le piège part avec son poseur")
		else
			local hit = apply(E, id, 20)
			PARK[E] = nil; leave(E); step(3.3)
			check(hit and free(B), `Q2 {id} : le lanceur part, la victime est relâchée`)
		end
	end
	for _, id in { "Speed", "Springs", "Invisible" } do
		local E = back("Soi", 52)
		G.Use(E, id); PARK[E] = nil; leave(E); step(12)
		E = back("Soi", 52)
		check(SPEED[E].GearSpeed == nil and E.Character.Humanoid.JumpHeight == 7.2 and not Invisible.Hidden(E), `Q3 {id} : rien ne reste au retour`)
		PARK[E] = nil; leave(E); step(61, 4)
	end

	print("-- Recharges : quitter et revenir n'y change rien")
	local COOLDOWNS = { Speed = 30, Springs = 30, Invisible = 60, Slap = 8, Trap = 20, Taser = 25, Handcuffs = 25, Lasso = 20 }
	for _, id in IDS do
		clean()
		local E = back("Presse", 53)
		if COOLDOWNS[id] and (id == "Speed" or id == "Springs" or id == "Invisible" or id == "Trap") then
			place(E, v(300, 3, 0)); check((G.Use(E, id)) == true, `R1 {id} : servi`)
		else
			check(apply(E, id, 20), `R1 {id} : servi`)
		end
		local t0 = now()
		step(1); PARK[E] = nil; leave(E); step(2)
		E = back("Presse", 53)
		place(E, v(300, 3, 0))
		local ready = E:GetAttribute("GearReady_" .. id)
		check(near(ready, t0 + COOLDOWNS[id], 0.05), `R2 {id} : la recharge reste affichée au retour (lu {ready}, attendu {t0 + COOLDOWNS[id]})`)
		check(select(2, G.Use(E, id)) == "recharge", `R3 {id} : toujours en recharge`)
		step(COOLDOWNS[id] - (now() - t0) + 0.1, 10)
		check(select(2, G.Use(E, id)) ~= "recharge", `R4 {id} : prêt à l'heure prévue`)
		PARK[E] = nil; leave(E)
	end
	summary()
end

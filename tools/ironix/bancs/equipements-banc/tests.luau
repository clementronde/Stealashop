-- Banc equipements (Cantin 21/12). Attentes en littéraux : jamais relues dans Config/Gear.
do
	local ON = GEAR_PASS == "on"
	BENCH_PRODUCT_IDS.Pick = function() return 0 end
	function Methods.GetNetworkPing() return 0.05 end
	OverlapParams = { new = function() return {} end } -- CatchReach : personne n'est dans un mur ici
	function Methods.GetPartsInPart() return {} end
	function Methods.UnequipTools() end
	local USE, BUY = {}, {}
	FAKE_NET.Server.UseGear = { Connect = function(_, fn) table.insert(USE, fn) end }
	FAKE_NET.Server.BuyGear = { Connect = function(_, fn) table.insert(BUY, fn) end }
	local PRICES = { Speed = 5e9, Springs = 5e4, Invisible = 5e16, Slap = 5e7, Trap = 1e6, Taser = 2e15, Handcuffs = 5e13, Lasso = 5e11 }
	local HAND = { Slap = true, Trap = true, Taser = true, Handcuffs = true, Lasso = true }
	local packs = {}
	for _, p in { A, B, C, D } do
		PROFILES[p] = { Cash = 0 }
		SPEED[p] = {}
		packs[p] = new("Backpack", { Name = "Backpack" }, p)
	end
	local Gear = requireModule(MODULES["shared/Config/Gear.luau"], "server")
	local Invisible = requireModule(MODULES["server/Services/InvisibleService.luau"], "server")
	local G = requireModule(MODULES["server/Services/GearService.luau"], "server")
	G.Init()
	taskLib.spawn(G.Start)
	step(0.2)

	if not ON then
		check(Features.Gear == false and Features.GearDev == false, "O1 les deux interrupteurs sont coupés dans le fichier")
		check(#USE == 0 and #BUY == 0 and #PROFILE_LOADED == 0, "O2 coupé : aucun écouteur")
		PROFILES[A].Cash = 1e12
		PROFILES[A].Gear = { "Slap" }
		check(G.Buy(A, "Speed") == false and PROFILES[A].Cash == 1e12, "O3 coupé : aucun achat")
		check((G.Use(A, "Slap")) == false, "O4 coupé : aucun usage")
		check(#packs[A]:GetChildren() == 0 and A:GetAttribute("GearOwned") == nil, "O5 coupé : ni outil ni attribut")
		check((Invisible.Grant(A, 10)) == false and A:GetAttribute("InvisibleEndsAt") == nil, "O6 coupé : invisibilité refusée, comme avant")
		A:SetAttribute("InvisibleEndsAt", now() + 50)
		check(Invisible.Hidden(A) == false, "O7 coupé : personne n'est caché")
		summary()
		return
	end

	local function pay(p, id)
		PROFILES[p].Cash = PRICES[id]
		BUY[1](p, id)
	end
	local function take(p, id) -- l'outil passe du Backpack à la main
		for _, t in packs[p]:GetChildren() do
			if t:GetAttribute("GearId") == id then
				t.Parent = p.Character
			end
		end
	end
	local function use(p, id)
		return G.Use(p, id)
	end
	local function clean() -- 65 s : recharges, immunités, effets et pièges finis
		step(62, 4) -- pas large : personne ne bouge
		reset()
	end

	print("-- Liste et achats")
	local ids = {}
	for _, gear in Gear.List do
		table.insert(ids, gear.Id)
		check(PRICES[gear.Id] == gear.Price and gear.Hand == (HAND[gear.Id] == true), `L1 {gear.Id} : prix et usage attendus`)
	end
	check(#ids == 8 and Gear.ById.Grapple == nil and Gear.ById.Grappin == nil, "L2 huit équipements, pas de grappin")
	local Format = requireModule(MODULES["shared/Format.luau"], "server")
	for id, text in { Springs = "$50K", Trap = "$1M", Slap = "$50M", Speed = "$5B", Lasso = "$500B", Handcuffs = "$50T", Taser = "$2Qa", Invisible = "$50Qa" } do
		check(Format.money(Gear.ById[id].Price) == text, `L2b {id} affiché {text} (lu {Format.money(Gear.ById[id].Price)})`)
	end
	PROFILES[A].Cash = 4_999_999_999
	check(G.Buy(A, "Speed") == false and PROFILES[A].Cash == 4_999_999_999 and not G.Owns(A, "Speed"), "L3 1 $ de moins : refusé, rien débité")
	TUTO[A] = true
	PROFILES[A].Cash = 5e9
	check(G.Buy(A, "Speed") == false and PROFILES[A].Cash == 5e9, "L4 en tuto : pas d'achat")
	TUTO[A] = nil
	BUY[1](A, "Speed")
	check(PROFILES[A].Cash == 0 and PROFILES[A].Gear[1] == "Speed" and A:GetAttribute("GearOwned") == "Speed", "L5 acheté, débité, dans le profil")
	PROFILES[A].Cash = 5e9
	check(G.Buy(A, "Speed") == false and PROFILES[A].Cash == 5e9, "L6 déjà possédé : pas payé deux fois")
	check(G.Buy(A, "Inconnu") == false, "L7 Id inconnu")
	for _, id in ids do
		if id ~= "Speed" then
			pay(A, id)
		end
	end
	pay(D, "Handcuffs"); pay(D, "Lasso"); pay(D, "Trap")
	check(#packs[A]:GetChildren() == 5, "L8 cinq outils en main donnés, pas de doublon")
	check(packs[A]:FindFirstChild("TOOL_Slap") ~= nil and packs[A].TOOL_Slap:FindFirstChild("Handle") ~= nil, "L9 bloc gris TOOL_Slap avec sa poignée")
	PROFILES[C].Gear = { "Slap", "Slap", 12, "Grapple" }
	PROFILE_LOADED[1](C)
	check(C:GetAttribute("GearOwned") == "Slap" and #packs[C]:GetChildren() == 1, "L10 profil abîmé : seuls les Id connus, une fois")

	print("-- Refus communs")
	clean(); duel(B)
	check((use(B, "Slap")) == false and (use(B, "Speed")) == false and SPEED[B].GearSpeed == nil, "R1 pas possédé")
	check((use(A, "Slap")) == false, "R2 outil pas en main")
	for _, id in ids do take(A, id) end
	take(D, "Handcuffs"); take(D, "Lasso"); take(D, "Trap")
	TUTO[A] = true
	check((use(A, "Slap")) == false, "R3 utilisateur en tuto"); TUTO[A] = nil
	GUARD_STUN[A] = true
	check((use(A, "Speed")) == false, "R4 attrapé par un vigile"); GUARD_STUN[A] = nil
	A:SetAttribute("RevealProtected", true)
	check((use(A, "Speed")) == false, "R5 pendant l'ouverture d'un colis"); A:SetAttribute("RevealProtected", nil)
	PAYLOAD[A] = { Kind = "NPCItem", ItemId = "V", Rarity = "Rare" }
	check((use(A, "Slap")) == false and (use(A, "Invisible")) == false, "R6 porte un objet : ni gifle ni invisibilité"); PAYLOAD[A] = nil
	check(#HITS == 0, "R7 aucun coup parti")

	-- Pour les cinq équipements sur un autre : jamais un débutant protégé, jamais un joueur en tuto, jamais à travers un mur.
	for _, id in { "Slap", "Taser", "Handcuffs", "Lasso" } do
		local d = if id == "Lasso" then 15 else 4
		local function setup()
			clean(); place(A, v(10, 3, 0), v(1, 0, 0)); place(B, v(10 + d, 3, 0), v(-1, 0, 0))
		end
		setup(); SHIELDED[B] = true
		check((use(A, id)) == false and SPEED[B].GearHold == nil and not Service.IsRagdolled(B), `P1 {id} : débutant protégé, rien`)
		setup(); SHIELDED[B] = true; PAYLOAD[B] = { Kind = "PlayerItem", ItemId = "V", Rarity = "Rare", VictimUserId = 1 }
		check((use(A, id)) == false and PAYLOAD[B] ~= nil, `P1b {id} : débutant protégé qui a volé A (la batte le frapperait), rien`)
		setup(); TUTO[B] = true
		check((use(A, id)) == false, `P2 {id} : cible en tuto, rien`)
		setup(); TUTO[B] = true; PAYLOAD[B] = { Kind = "PlayerItem", ItemId = "V", Rarity = "Rare", VictimUserId = 1 }
		check((use(A, id)) == false, `P3 {id} : même voleur de A, en tuto, rien`)
		setup(); local wall = new("Part", { Name = "Wall", Size = v(0.5, 40, 40), CFrame = CFrame.new(12, 10, 0), Anchored = true, CanCollide = true }, Workspace)
		check((use(A, id)) == false, `P4 {id} : un mur entre eux`); wall:Destroy()
		setup(); place(A, v(10, 3, 0), v(-1, 0, 0))
		check((use(A, id)) == false, `P5 {id} : dos à la cible`)
		setup(); place(A, v(-100, 3, 0), v(1, 0, 0)); place(B, v(-100 + d, 3, 0))
		check((use(A, id)) == false, `P6 {id} : zone safe`)
		if id == "Handcuffs" or id == "Lasso" then
			setup(); place(A, v(-52 + d, 3, 0), v(-1, 0, 0)); place(B, v(-52, 3, 0)); PAYLOAD[B] = { Kind = "PlayerItem", ItemId = "V", Rarity = "Rare", VictimUserId = 1 }
			check((use(A, id)) == false, `P6b {id} : son voleur déjà en zone safe, lui dehors : pas de prise`)
		end
		setup(); place(B, v(10 + ({ Slap = 7.5, Handcuffs = 7.5, Taser = 20.5, Lasso = 25.5 })[id], 3, 0))
		check((use(A, id)) == false, `P7 {id} : hors de portée`)
		setup()
		check((use(A, id)) == true, `P8 {id} : témoin, à portée et devant : touché`)
		check((use(A, id)) == false, `P9 {id} : recharge`)
	end

	print("-- Vitesse × 1,5")
	clean()
	check((use(A, "Speed")) == true and SPEED[A].GearSpeed == 1.5, "V1 marche × 1,5")
	step(4.8); check(SPEED[A].GearSpeed == 1.5, "V2 encore à 4,8 s")
	step(0.4); check(SPEED[A].GearSpeed == nil, "V3 rendue à 5 s")
	step(24.5, 10); check((use(A, "Speed")) == false, "V4 recharge : pas à 29,7 s")
	step(0.5); check((use(A, "Speed")) == true, "V5 prête à 30 s")
	clean(); PAYLOAD[A] = { Kind = "PlayerItem", ItemId = "V", Rarity = "Rare", VictimUserId = 4 }
	check((use(A, "Speed")) == false and SPEED[A].GearSpeed == nil, "V6 objet volé à un joueur : refusé"); PAYLOAD[A] = nil
	check((use(A, "Speed")) == true, "V7 le refus n'a pas coûté la recharge")
	clean(); PAYLOAD[A] = { Kind = "NPCItem", ItemId = "V", Rarity = "Rare" }
	check((use(A, "Speed")) == false and SPEED[A].GearSpeed == nil, "V8 objet d'un magasin : refusé aussi (Cantin 22/12)"); PAYLOAD[A] = nil
	check((use(A, "Speed")) == true and SPEED[A].GearSpeed == 1.5, "V9 les mains vides : permis")
	PAYLOAD[A] = { Kind = "NPCItem", ItemId = "V", Rarity = "Rare" }; CARRY_STARTED[1](A, PAYLOAD[A])
	check(SPEED[A].GearSpeed == nil, "V10 soda bu juste avant de prendre l'objet : il s'arrête à la prise"); PAYLOAD[A] = nil

	print("-- Ressorts × 1,5")
	clean()
	local hum = A.Character.Humanoid
	use(A, "Springs")
	check(near(hum.JumpHeight, 10.8, 1e-6) and near(hum.JumpPower ^ 2 / 2500, 1.5, 1e-6), "S1 hauteur 7,2 → 10,8 (sous les 12 du contrôle de vol)")
	step(8.1); check(hum.JumpHeight == 7.2 and hum.JumpPower == 50, "S2 saut d'avant rendu à 8 s")

	print("-- Invisibilité")
	clean()
	check((use(A, "Invisible")) == true and Invisible.Hidden(A), "I1 caché (boost Robux coupé)")
	PAYLOAD[A] = nil; A:SetAttribute("Carrying", "x")
	check(not Invisible.Hidden(A), "I2 visible dès qu'il porte un objet"); A:SetAttribute("Carrying", nil)
	step(9.8); check(Invisible.Hidden(A), "I3 encore à 9,8 s")
	step(0.4); check(not Invisible.Hidden(A) and A:GetAttribute("InvisibleEndsAt") == nil, "I4 fini à 10 s")
	check((Invisible.Grant(A)) == false, "I5 le boost Robux reste refusé (interrupteur InvisibleBoost coupé)")
	clean(); A:SetAttribute("InvisibleEndsAt", now() + 100); local before = A:GetAttribute("InvisibleEndsAt")
	use(A, "Invisible"); check(A:GetAttribute("InvisibleEndsAt") == before, "I6 ne raccourcit pas une invisibilité plus longue")
	A:SetAttribute("InvisibleEndsAt", nil)

	print("-- Main qui gifle, taser : l'effet de la batte")
	for _, id in { "Slap", "Taser" } do
		clean(); duel(B); PAYLOAD[B] = { Kind = "NPCItem", ItemId = "V", Rarity = "Rare" }
		local drops, hits = #DROPS, #HITS
		use(A, id)
		check(#DROPS == drops + 1 and DROPS[#DROPS].player == B, `B1 {id} : l'objet du magasin tombe, une fois`)
		check(#HITS == hits + 1 and HITS[#HITS].usage == "Box", `B2 {id} : écouteurs de la batte prévenus (Box)`)
		check(Service.IsStunned(B) and Service.IsRagdolled(B) and SPEED[B].BatStun == 0, `B3 {id} : assommé et au sol`)
		step(2.2); check(not Service.IsStunned(B) and not Service.IsRagdolled(B), `B4 {id} : relevé après 2 s`)
	end
	local function flown(id)
		clean(); duel(B)
		local x = rootOf(B).Position.X
		if id then use(A, id) else swing(A) end
		LIFT[B], LAND[B] = nil, nil
		local far = x
		for _ = 1, 60 do
			step(1 / 60)
			if LAND[B] == nil then far = rootOf(B).Position.X end
		end
		return far - x
	end
	local bat, slap = flown(nil), flown("Slap")
	print(string.format("  mesure : batte %.1f studs en l'air, gifle %.1f studs", bat, slap))
	check(slap > 20 and slap > 2 * bat, "B5 la gifle envoie plus de deux fois plus loin que la batte")
	clean(); place(A, v(-100, 3, 0), v(1, 0, 0)); place(B, v(-96, 3, 0)); INTRUDER[B] = A
	local before = #HITS
	check((use(A, "Slap")) == false and (use(A, "Taser")) == false and #HITS == before and not Service.IsRagdolled(B) and not Service.IsStunned(B),
		"B6 intrus de sa boutique, en zone safe : ni gifle ni taser (Cantin 22/12)")
	INTRUDER[B] = nil
	for _, id in { "Slap", "Taser", "Handcuffs", "Lasso" } do
		for _, cas in { { "cible dedans", -48, -52 }, { "frappeur dedans", -52, -48 }, { "les deux dedans", -100, -96 } } do
			clean(); place(A, v(cas[2], 3, 0), v(math.sign(cas[3] - cas[2]), 0, 0)); place(B, v(cas[3], 3, 0)); PAYLOAD[B] = { Kind = "PlayerItem", ItemId = "V", Rarity = "Rare", VictimUserId = A.UserId }
			local n = #HITS
			check((use(A, id)) == false and #HITS == n and SPEED[B].GearHold == nil and not Service.IsRagdolled(B), `B7 {id}, {cas[1]} de la zone safe : rien`)
			PAYLOAD[B] = nil
		end
	end

	print("-- Menottes")
	clean(); duel(B); PAYLOAD[B] = { Kind = "NPCItem", ItemId = "V", Rarity = "Rare" }
	local drops = #DROPS
	use(A, "Handcuffs")
	check(SPEED[B].GearHold == 0 and B:GetAttribute("GearEffect") == "Handcuffs", "M1 immobile")
	check(#DROPS == drops and PAYLOAD[B] ~= nil and not Service.IsRagdolled(B), "M2 rien ne tombe, il reste debout")
	step(2.8); check(SPEED[B].GearHold == 0, "M3 encore à 2,8 s")
	step(0.4); check(SPEED[B].GearHold == nil and B:GetAttribute("GearEffect") == nil, "M4 libre à 3 s")
	place(A, v(300, 3, 0)); place(D, v(18, 3, 0), v(-1, 0, 0))
	check((use(D, "Handcuffs")) == false and (use(D, "Lasso")) == false, "M5 pas de prise en chaîne par un autre joueur")
	step(5.5); check((use(D, "Handcuffs")) == true, "M6 de nouveau possible après 8 s")

	print("-- Lasso")
	clean(); place(A, v(10, 3, 0), v(1, 0, 0)); place(B, v(30, 3, 0)); PAYLOAD[B] = { Kind = "NPCItem", ItemId = "V", Rarity = "Rare" }
	drops = #DROPS
	check((use(A, "Lasso")) == true and Service.IsRagdolled(B), "G1 attrapé à 20 studs")
	step(1); local gap = rootOf(B).Position.X - 10
	print(string.format("  mesure : lasso, 20 studs → %.1f studs", gap))
	check(gap > 0 and gap < 9, "G2 ramené près de lui, sans le dépasser")
	check(#DROPS == drops and PAYLOAD[B] ~= nil, "G3 rien ne tombe")

	print("-- Piège")
	local function trapParts() local f = Workspace:FindFirstChild("GearTraps"); return if f then #f:GetChildren() else 0 end
	clean(); place(A, v(-100, 3, 0))
	check((use(A, "Trap")) == false and trapParts() == 0, "T1 pas de piège en zone safe")
	place(A, v(10, 3, 0)); check((use(A, "Trap")) == true and trapParts() == 1, "T2 posé")
	place(B, v(10, 3, 0)); step(0.5); check(SPEED[B].GearHold == nil, "T3 pas encore armé")
	place(B, v(40, 3, 0)); step(1); check(trapParts() == 1, "T4 son poseur ne le déclenche pas")
	SHIELDED[B] = true; place(B, v(10, 3, 0)); step(0.3)
	check(SPEED[B].GearHold == nil and trapParts() == 1, "T5 débutant protégé : passe dessus sans rien"); SHIELDED[B] = nil
	place(B, v(20, 3, 0)); step(0.3); place(B, v(0, 3, 0)); step(0.12)
	check(SPEED[B].GearHold == 0 and B:GetAttribute("GearEffect") == "Trap" and trapParts() == 0, "T6 traversé d'un trait entre deux contrôles : pris, piège retiré")
	step(2.1); check(SPEED[B].GearHold == nil, "T7 libre à 2 s")
	clean(); place(A, v(10, 3, 0)); use(A, "Trap"); place(A, v(200, 3, 0)); step(58, 4); check(trapParts() == 1, "T8 encore là à 58 s")
	step(3, 10); check(trapParts() == 0, "T9 retiré après 60 s")

	print("-- Vitesse × 1,5 face au vigile de jour (vraie loi Guard/ChaseLaw, Config/Chase.V3, Config/Zones)")
	local Law = requireModule(MODULES["server/Services/Guard/ChaseLaw.luau"], "server")
	local Chase = requireModule(MODULES["shared/Config/Chase.luau"], "server")
	local Zones = requireModule(MODULES["shared/Config/Zones.luau"], "server")
	local cap = requireModule(MODULES["shared/Config/Formulas.luau"], "server").MaxWalkSpeed() -- plafond de StatsService
	-- Le voleur court droit ; `share` : sa marche ÷ celle du panneau ; 5 s d'effet après 10 s de poursuite. Écart au vigile.
	local function chase(base, share, boosted)
		local dt, walk0 = 1 / 60, base * share
		local gap = Law.Distance(Chase.V3, walk0)
		local atStart, best, caughtAt = gap, 0, nil
		for i = 0, 60 * 40 do
			local t = i * dt
			local walk = if boosted and t >= 2 and t < 7 then math.min(walk0 * 1.5, cap) else walk0
			gap += (walk - (Law.Speed(Chase.V3, base, walk, gap, walk))) * dt
			best = math.max(best, gap)
			if gap <= 3 and caughtAt == nil then caughtAt = t end
		end
		return atStart, best, gap, caughtAt
	end
	for z = 1, 6 do
		local base = Zones[z].PanelCarrySpeed
		local s, best, last = chase(base, 1, true)
		local _, _, _, c0 = chase(base, 0.85, false)
		local _, _, _, c1 = chase(base, 0.85, true)
		print(string.format("  mesure zone %d (panneau %.0f studs/s) : écart %.1f → %.1f au plus, %.1f ensuite ; à 85 %% du panneau : rattrapé en %.1f s sans, %.1f s avec", z, base, s, best, last, c0 or -1, c1 or -1))
		check(math.abs(last - s) < 0.5, `C1 zone {z}, au panneau : l'écart d'avant revient, rien n'est gagné pour toujours`)
		check(c0 ~= nil and c1 ~= nil and c1 > c0, `C2 zone {z}, sous le panneau : rattrapé quand même, plus tard`)
		check(best - s < 40, `C3 zone {z} : jamais 40 studs d'avance gagnés`)
	end
	summary()
end

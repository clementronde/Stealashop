-- Banc dixminutes, partie serveur (voir run.sh) : vrai TutorialService sur la mise en place d'a28. Un joueur automatique ne connaît
-- QUE la consigne (étape, indice, point, attributs TutoAfter…) : il marche vers le point et fait le geste demandé. S'il arrive en
-- zone 2, c'est que la consigne suffit. Chaque demi-seconde est notée (TRAME) et rejouée à l'écran par ecran.luau.
-- PASSE (run.sh) : "on" (TutoAfterGuide, TutoFixes2212, TutoGiftMeasures allumés), "off" (les trois coupés), et "guide", "fixes".
local GUIDE = PASSE == "on" or PASSE == "guide"
local FIXES = PASSE == "on" or PASSE == "fixes"
local MESURES = PASSE ~= "off"
local PAS = 0.5
local MARCHE = 16 -- studs par seconde
local TAPIS = 24 -- Speed par seconde (tapis niveau 3)
local GIFT = "Z3_Hoverboard"
local SUP, KIO = "STORE_Z1_Superette", "STORE_Z1_Kiosque"
local FIN_ALERTE = nil -- heure du serveur de la fin de la phase
FakeNight.GetPhaseEndsAt = function() return FIN_ALERTE or 0 end
local function heure() return Workspace:GetServerTimeNow() end

-- La pose du cadeau verrouillé au sol (UnboxService.PlaceLocked) : acceptée, sauf SAC (il reste dans l'inventaire).
local SAC, SOL = false, nil
FakeUnbox.PlaceLocked = function(player, uid)
	local entry = PROFILES[player] and PROFILES[player].Items[uid]
	if SAC or entry == nil or entry.Spot ~= nil then return false end
	entry.Spot = { X = 9, Y = 0, Z = 0 }
	BOX_POS[uid] = SOL
	return true
end

-- Entonnoirs : faux FunnelService qui note chaque étape.
local ETAPES = {}
CACHES.server[moduleScript(ServicesFolder, "FunnelService", "fake/FunnelService")] = {
	StepOnce = function(player, funnel, key) table.insert(ETAPES, { id = player.UserId, key = `{funnel}/{key}` }) return true end,
}
local function etape(id, key)
	local n = 0
	for _, e in ETAPES do if e.id == id and e.key == key then n += 1 end end
	return n
end
local function mesure(id, action)
	local n = 0
	for _, e in TELEMETRY do if e.player.UserId == id and e.action == action then n += 1 end end
	return n
end

-- Colis des rayons.
local COLIS = {}
local function rayon(storeName, n)
	for _, box in COLIS[storeName] or {} do box:Destroy() end
	COLIS[storeName] = {}
	local side = if storeName == SUP then 1 else -1
	for i = 1, n do
		local model = new("Model", { Name = `ShelfBox_{i}` })
		local at = Vector3.new(50 + 6 * i, 3, side * 45)
		part("Body", at, Vector3.new(2, 2, 2), model)
		model.WorldPivot = CFrame.new(at)
		model:SetAttribute("Landed", true)
		addTag(model, "ShelfBox")
		model.Parent = STORES[storeName]
		COLIS[storeName][i] = model
	end
end
local function retire(storeName, box)
	table.remove(COLIS[storeName], table.find(COLIS[storeName], box))
	box:Destroy()
end
-- Magasins : ouverts 10 s, fermés quand plus personne n'y est, vitrine refaite 10 s plus tard.
local FERME, REFAIT = {}, {}
local function casse(storeName, player)
	STORES[storeName]:SetAttribute("HeistEndsAt", heure() + 10)
	FERME[storeName] = heure() + 10
	breakWindow(storeName, player)
end
local function neuf()
	for _, name in { SUP, KIO } do
		closeStore(name) rebuildWindow(name)
		STORES[name]:SetAttribute("HeistEndsAt", nil)
		FERME[name], REFAIT[name] = nil, nil
		rayon(name, 4)
	end
	FIN_ALERTE = nil
	setPhase("Day")
end

local N = 0
local TRAMES = {}
local function expose(data)
	for _, uid in data.Display do if data.Items[uid] and data.Items[uid].Id == GIFT then return true end end
	return false
end
-- opts : duree, alerte (s du début de l'alerte ; nil : pas de nuit), nuit (durée), faits = { { t, fn(j) } }, profil(data), boite (bool)
local function partie(nom, opts)
	neuf()
	SAC = opts.sac == true
	N += 1
	local plot, P = makePlot(200 + N, -120, 0)
	SOL = P.slot1 + Vector3.new(0, 0, 8)
	local j = { t = 0, pos = P.spawn, plot = plot, P = P, id = 5000 + N, trames = {}, argent = 0, vitesse = 0, depuis = 0, cle = nil }
	local data = newProfile()
	if opts.profil then opts.profil(data) end
	j.data = data
	local lu = #REMOTE_LOG
	local vu = { step = 0 }
	local function arrive()
		local p = makePlayer("J" .. N, j.id, j.pos)
		j.p = p
		PROFILES[p] = data
		SHIELD[p] = true
		p:SetAttribute("ShownSpeed", j.vitesse)
		assignPlot(p, plot)
	end
	function j.mort()
		if CARRY[j.p] then carryEnd(j.p, "Failed", "Death") j.p:SetAttribute("Carrying", nil) end
		j.p:SetAttribute("StealthStore", nil) j.p:SetAttribute("TrainingMachine", nil) j.p:SetAttribute("HeldItem", nil)
		if j.boite then j.boite:SetAttribute(SHELF.StateAttribute, nil) j.boite = nil end
		if j.objet then j.objet:Destroy() j.objet = nil end
		j.p.Character:Destroy() j.p.Character = nil
		j.pos = P.spawn
		j.absent = 3
	end
	function j.part()
		if j.boite then j.boite:SetAttribute(SHELF.StateAttribute, nil) j.boite = nil end
		if j.objet then j.objet:Destroy() j.objet = nil end
		local garde = data
		leave(j.p)
		vu = { step = 0 }
		j.pos = P.spawn
		j.parti, j.absent = true, 5
		data = garde
	end
	if opts.debut then opts.debut(j) end
	arrive()
	local function range()
		local payload = CARRY[j.p]
		j.p:SetAttribute("Carrying", nil)
		stowBox(j.p)
		return payload
	end
	local function agit(dt)
		local p = j.p
		local cle, but
		local after = p:GetAttribute("TutoAfter")
		if after then
			cle, but = "After" .. after, p:GetAttribute("TutoAfterTarget")
		elseif vu.step > 0 then
			cle, but = vu.hint or ("Step" .. vu.step), vu.target
		end
		if (opts.sourd and after) or (opts.lent and vu.step == 10) then cle, but = nil, nil end
		if cle ~= j.cle then j.cle, j.depuis = cle, 0 else j.depuis += dt end
		if j.objetAt and heure() >= j.objetAt and j.boite then -- l'objet sort du colis
			retire(j.magasin, j.boite) j.boite, j.objetAt = nil, nil
			local model = new("Model", { Name = "ShelfItem" })
			model.WorldPivot = CFrame.new(j.colisPos)
			model:SetAttribute(SHELF.ReservedByAttribute, j.id)
			model:SetAttribute(SHELF.ReservedUntilAttribute, heure() + 15)
			addTag(model, SHELF.ItemTag)
			model.Parent = STORES[j.magasin]
			j.objet = model
		end
		if cle == nil or j.depuis < 1 then return end -- une seconde pour lire
		local surTapis = p:GetAttribute("TrainingMachine") ~= nil
		local tapis = cle == "Step6" or cle == "StandOnTreadmill" or cle == "NightTrain" or cle == "AfterTrain" or cle == "AfterNightTrain"
		if surTapis then
			if VRAI_TAPIS then return VRAI_TAPIS(j, if tapis then nil else but) end -- tutosaut-banc : le vrai tapis, jamais de saut
			if tapis then return end
			p:SetAttribute("TrainingMachine", nil) -- il saute
			return
		end
		if but == nil then return end
		local plat = Vector3.new(but.X - j.pos.X, 0, but.Z - j.pos.Z)
		local portee = if cle == "Step1" or cle == "Step2" or cle == "StealAnother" or cle == "StealAgain" then 6 elseif cle == "AfterGoZone" or cle == "AfterGoZoneJump" then 0 else 3
		if plat.Magnitude > portee + 0.1 then
			local pas = math.min(MARCHE * dt, plat.Magnitude - portee)
			j.pos = j.pos + plat.Unit * pas
			if portee == 0 and plat.Magnitude < 9 then j.pos = j.pos + Vector3.new(6, 0, 0) end
			moveTo(p, j.pos)
			local dedans = j.pos.X > 36.5 and j.pos.X < 93.5 and math.abs(j.pos.Z) > 31.5
			local magasin = if dedans then (if j.pos.Z > 0 then SUP else KIO) else nil
			p:SetAttribute("StealthStore", magasin)
			if CARRY[p] and j.pos.X < 25 then range() end
			return
		end
		j.geste = (j.geste or 0) + dt
		local function fait(duree) if j.geste >= duree then j.geste = 0 return true end return false end
		if cle == "Step1" or cle == "Step2" or cle == "StealAnother" or cle == "StealAgain" then
			holdTool(p, true)
			local magasin = if but.Z > 0 then SUP else KIO
			fireAsClient(p, "HitWindow", magasin)
			if fait(5) then casse(magasin, p) end
		elseif (cle == "Step3" or cle == "SecondBox") and j.boite == nil then
			j.magasin = if but.Z > 0 then SUP else KIO
			for _, box in COLIS[j.magasin] do
				if (box:GetPivot().Position - but).Magnitude < 1 and fait(1.5) then
					box:SetAttribute(SHELF.StateAttribute, "Opening") box:SetAttribute(SHELF.ByAttribute, j.id)
					j.boite, j.objetAt, j.colisPos = box, heure() + 6, but
					break
				end
			end
		elseif cle == "GrabItem" and j.objet and fait(1) then
			j.objet:Destroy() j.objet = nil
			j.p:SetAttribute("Carrying", "Common")
			grab(p, j.magasin, nil, Tutorial.GuaranteedItemId)
		elseif cle == "PlaceFloorItem" and fait(2) then
			placeBox(p, 1)
		elseif cle == "AfterPlaceGift" and fait(2) then
			for uid, e in data.Items do if e.Id == GIFT and e.AntiTheft then e.Spot = { X = 1, Y = 0, Z = 0 } BOX_POS[uid] = P.slot1 end end
		elseif (cle == "TakeUnlocked" or cle == "AfterTakeGift") and fait(1) then
			for uid, e in data.Items do
				if e.Spot and e.UnlockAt and e.UnlockAt <= heure() and (e.Id == GIFT) == (cle == "AfterTakeGift") then
					e.AntiTheft, e.UnlockAt, e.Spot = nil, nil, nil
					BOX_POS[uid] = nil
					p:SetAttribute("HeldItem", uid)
					break
				end
			end
		elseif (cle == "DisplayUnlocked" or cle == "PlaceItem" or cle == "AfterDisplayGift") and fait(1) then
			for uid, e in data.Items do
				local pose = false
				for _, d in data.Display do pose = pose or d == uid end
				if not pose and not e.AntiTheft and (e.Id == GIFT) == (cle == "AfterDisplayGift") then
					for i = 1, 4 do if data.Display[tostring(i)] == nil then data.Display[tostring(i)] = uid break end end
					p:SetAttribute("HeldItem", nil)
					break
				end
			end
		elseif cle == "CollectCash" and j.argent >= 3 then
			local gain = math.floor(j.argent) j.argent = 0
			cashOut(p, gain, "Pad")
		elseif cle == "Step7" and data.Cash >= 110 and fait(2) then
			data.Cash -= 110
			table.insert(data.Tools.Owned, "Plunger")
		elseif tapis and VRAI_TAPIS == nil then
			p:SetAttribute("TrainingMachine", "Treadmill")
		end
	end
	local faits = opts.faits or {}
	local rang = 1
	while j.t < opts.duree do
		-- la nuit
		if opts.alerte then
			local a, nuit = opts.alerte, opts.nuit or 120
			if NIGHT_PHASE == "Day" and j.t >= a and j.t < a + 30 then FIN_ALERTE = heure() + a + 30 - j.t setPhase("Warning")
			elseif NIGHT_PHASE == "Warning" and j.t >= a + 30 then
				FIN_ALERTE = heure() + nuit
				if j.absent == nil then
					if CARRY[j.p] then range() end
					if j.pos.X > 27 then
						j.pos = P.spawn moveTo(j.p, j.pos) j.p:SetAttribute("StealthStore", nil)
						if j.boite then j.boite, j.objetAt = nil, nil end
						if j.objet then j.objet:Destroy() j.objet = nil end
					end
				end
				for _, name in { SUP, KIO } do closeStore(name) rebuildWindow(name) FERME[name], REFAIT[name] = nil, nil rayon(name, 4) end
				setPhase("Night")
			elseif NIGHT_PHASE == "Night" and j.t >= a + 30 + nuit then FIN_ALERTE = heure() + 450 setPhase("Day") end
		end
		for _, name in { SUP, KIO } do
			local dedans = j.absent == nil and j.p:GetAttribute("StealthStore") == name
			if FERME[name] and heure() >= FERME[name] and not dedans then closeStore(name) FERME[name] = nil REFAIT[name] = heure() + 10 end
			if REFAIT[name] and heure() >= REFAIT[name] then rebuildWindow(name) REFAIT[name] = nil end
		end
		while faits[rang] and (if type(faits[rang][1]) == "function" then faits[rang][1](j) else j.t >= faits[rang][1]) do faits[rang][2](j) rang += 1 end
		if j.absent then
			j.absent -= PAS
			if j.absent <= 0 then
				j.absent = nil
				if j.parti then
					j.parti = nil
					arrive()
				else
					local character = new("Model", { Name = "J" .. N })
					part("HumanoidRootPart", j.pos, Vector3.new(2, 2, 1), character)
					new("Humanoid", {}, character)
					character.Parent = Workspace
					j.p.Character = character
				end
			end
		else
			agit(PAS)
			if next(data.Display) ~= nil then j.argent += 30 * PAS end
			if j.p:GetAttribute("TrainingMachine") then j.vitesse += TAPIS * PAS j.p:SetAttribute("ShownSpeed", math.floor(j.vitesse)) end
			if j.exposeA == nil and expose(data) then j.exposeA = j.t end
			if j.pos.X > 101 and data.ZonesReached == nil then data.ZonesReached = { ["2"] = 1 } end
		end
		step(PAS, 4)
		for i = lu + 1, #REMOTE_LOG do
			local e = REMOTE_LOG[i]
			if e.name == "TutorialStep" and e.to == j.p then vu = { step = e.args[1], hint = e.args[2], target = e.args[3], have = e.args[4], need = e.args[5] } end
		end
		lu = #REMOTE_LOG
		j.t += PAS
		local p = j.p
		table.insert(j.trames, {
			t = j.t, step = vu.step, hint = vu.hint, target = vu.target, have = vu.have, need = vu.need,
			key = p:GetAttribute("TutoAfter"), ktarget = p:GetAttribute("TutoAfterTarget"), tell = p:GetAttribute("TutoAfterTell"),
			pos = j.pos, carry = CARRY[p] ~= nil, machine = p:GetAttribute("TrainingMachine") ~= nil, speed = p:GetAttribute("ShownSpeed") or 0,
			phase = NIGHT_PHASE, ends = if FIN_ALERTE then FIN_ALERTE - heure() else 0, store = p:GetAttribute("StealthStore"), cash = data.Cash,
			mort = p.Character == nil, held = p:GetAttribute("HeldItem"), attach = j.absent ~= nil and j.parti == true,
		})
		if IMAGE then IMAGE(j, j.trames[#j.trames]) end -- tutosaut-banc
	end
	if j.absent == nil then leave(j.p) end
	TRAMES[nom] = j.trames
	return j
end

-- Consigne d'une trame, pour le serveur : la clé d'après, sinon étape et indice.
local function cleDe(f) return if f.key then "After" .. f.key elseif f.step > 0 then `{f.hint or "-"}@{f.step}` else "" end
-- Allers-retours : A, B, A où B a duré moins de 10 s et le second A aussi peu de temps après.
local function allersRetours(trames)
	local suite = {}
	for _, f in trames do
		local cle = cleDe(f)
		if #suite == 0 or suite[#suite].cle ~= cle then table.insert(suite, { cle = cle, t = f.t, n = 0 }) end
		suite[#suite].n += PAS
	end
	local liste = {}
	for i = 1, #suite - 3 do
		if suite[i].cle == suite[i + 2].cle and suite[i + 1].cle == suite[i + 3].cle and suite[i].cle ~= "" and suite[i + 1].cle ~= "" and suite[i + 1].n < 10 and suite[i + 2].n < 10 then
			table.insert(liste, `{suite[i].t} s : {suite[i].cle} / {suite[i + 1].cle}`)
		end
	end
	return liste
end
local function quand(trames, test) for _, f in trames do if test(f) then return f.t end end return nil end
local function dure(trames, test) local n = 0 for _, f in trames do if test(f) then n += PAS end end return n end
SHELF = requireModule(SharedFolder.ShelfOpenState, "server")

print(`== A. compte neuf, 12 minutes, sans nuit puis nuit à 7 min 30 (passe {PASSE})`)
do
	local j = partie("trajet", { duree = 720, alerte = 450 })
	local T = j.trames
	local cadeau = quand(T, function(f) return f.hint == "TutorialGift" end)
	local fini = quand(T, function(f) return f.t > 60 and f.step == 0 end)
	check(cadeau ~= nil and fini ~= nil, `A1 le tuto se joue en entier en suivant la consigne (cadeau à {tostring(cadeau)} s, fin à {tostring(fini)} s)`)
	check(#allersRetours(T) == 0, `A2 aucun aller-retour ({table.concat(allersRetours(T), " ; ")})`)
	if GUIDE then
		check(expose(j.data), "A3 Hoverboard repris et exposé en suivant la consigne")
		check(j.data.ZonesReached ~= nil, "A4 zone 2 atteinte en suivant la consigne")
		local cles = {}
		for _, f in T do if f.key then cles[f.key] = true end end
		check(cles.Train or j.vitesse >= 3000, "A5 le tapis demandé tant que la Speed manque")
		check(cles.GoZone or cles.GoZoneJump, "A6 l'arche de la zone 2 montrée")
		check(j.data.Tutorial.Gifts.AfterGuide == nil and j.data.Tutorial.Gifts.AfterTold == true, "A7 guide fini et noté : rien ne reste en attente")
		check(T[#T].key == nil and T[#T].tell == nil, "A8 plus aucun attribut à la fin")
	else
		check(quand(T, function(f) return f.key ~= nil or f.tell ~= nil end) == nil, "A3 coupé : aucun attribut du guide")
		check(not expose(j.data) and j.data.ZonesReached == nil, "A4 coupé : la consigne ne mène ni au Hoverboard ni à la zone 2 (le défaut)")
		check(j.data.Tutorial.Gifts.AfterGuide == nil, "A5 coupé : rien de noté dans le profil")
	end
	if MESURES and GUIDE then
		check(etape(j.id, "TutoGift/Taken") == 1 and etape(j.id, "TutoGift/Displayed") == 1, "A9 entonnoir : Taken et Displayed, une fois chacun")
		check(mesure(j.id, "GiftTaken") == 1 and mesure(j.id, "GiftDisplayed") == 1, "A10 événements GiftTaken et GiftDisplayed, une fois chacun")
	elseif not MESURES then
		check(etape(j.id, "TutoGift/Taken") == 0 and mesure(j.id, "GiftTaken") == 0 and j.data.Tutorial.Gifts.GiftWatch == nil, "A9 coupé : aucune mesure nouvelle")
	end
end

do
	local j = partie("sac", { duree = 420, sac = true })
	if GUIDE then
		check(quand(j.trames, function(f) return f.key == "PlaceGift" end) ~= nil and expose(j.data), "A11 cadeau resté dans l'inventaire : le poser d'abord, puis repris et exposé")
	end
end

print("== B. la nuit au pire moment : l'alerte commence à chaque quart de minute")
do
	local mauvais, pire, sansZone, tot, tard = {}, 0, {}, math.huge, 0
	for a = 5, 485, 15 do
		local j = partie("nuit" .. a, { duree = 900, alerte = a })
		local liste = allersRetours(j.trames)
		if #liste > 0 then table.insert(mauvais, `alerte à {a} s : {liste[1]}`) end
		pire = math.max(pire, #liste)
		if GUIDE and not (expose(j.data) and j.data.ZonesReached) then table.insert(sansZone, a) end
		if j.exposeA then tot, tard = math.min(tot, j.exposeA), math.max(tard, j.exposeA) end
	end
	if FIXES then
		check(#mauvais == 0, `B1 33 départs d'alerte : aucun aller-retour ({table.concat(mauvais, " | ")})`)
	else
		check(#mauvais > 0, `B1 sans les corrections : des allers-retours (le défaut n° 3 ; {#mauvais} départs sur 33)`)
	end
	if GUIDE and FIXES then check(#sansZone == 0, `B2 Hoverboard exposé et zone 2 atteinte dans les 33 cas ({table.concat(sansZone, ", ")})`) end
	if GUIDE then -- l'offre du Starter Pack dure 3600 s de jeu (Config/Monetization.StarterPack.Window)
		check(tard > 0 and tard <= 900, `B3 Hoverboard exposé entre {tot} et {tard} s : il reste au moins {3600 - tard} s d'offre du Starter Pack`)
	end
end

if FIXES then
	print("== C. alerte : rien ne change avant 8 s, et rien par-dessus une ouverture")
	local j = partie("alerte", { duree = 75, alerte = 12, nuit = 15 })
	check(quand(j.trames, function(f) return f.phase == "Warning" and f.ends > 8.6 and (f.hint == "Night" or f.hint == "NightTrain" or f.hint == "NightClosed") end) == nil, "C1 plus de 8 s avant la nuit : la consigne normale")
	check(quand(j.trames, function(f) return f.phase == "Night" and f.step > 0 and f.step <= 3 and f.pos.X < 27 and f.hint ~= "NightTrain" end) == nil, "C2 la nuit, en zone safe : le tapis")
	local vus = 0
	for a = 4, 20, 2 do
		local k = partie("ouvre" .. a, { duree = 60, alerte = a })
		for _, f in k.trames do
			if f.phase == "Warning" and f.ends <= 7.5 and f.hint == "WaitReveal" then vus += 1 end
		end
	end
	check(vus > 0, `C3 son colis s'ouvre dans les 8 dernières secondes : WaitReveal reste (vu {vus} fois)`)
end

print("== D. un magasin vidé n'est pas visé")
do
	-- La Supérette vidée par d'autres, vitrine intacte ; l'autre magasin a des colis.
	local j = partie("vide1", { duree = 90, debut = function() rayon(SUP, 0) end })
	local versVide = dure(j.trames, function(f) return f.step > 0 and f.step <= 3 and f.target ~= nil and f.target.Z > 0 and f.target.X > 27 end)
	if FIXES then
		check(versVide == 0, `D1 jamais une flèche vers le magasin vide ({versVide} s)`)
		check(quand(j.trames, function(f) return f.step >= 4 end) ~= nil, "D2 il vole dans l'autre magasin")
	else
		check(versVide > 30, `D1 coupé : la flèche vise le magasin vide {versVide} s (le défaut n° 9)`)
	end
	-- Vidé pendant qu'il y court, vitrine cassée.
	local k = partie("vide2", { duree = 120, faits = { { function(x) return x.trames[#x.trames] ~= nil and x.trames[#x.trames].step == 3 end, function() rayon(SUP, 0) end } } })
	if FIXES then
		check(quand(k.trames, function(f) return f.step >= 4 end) ~= nil, "D3 vidé sous son nez : un autre magasin, puis l'objet")
		check(#allersRetours(k.trames) == 0, `D4 sans aller-retour ({table.concat(allersRetours(k.trames), " ; ")})`)
	end
	-- Tout est vide : le tapis, et une demande de colis si StoreHeistService sait faire.
	local demandes = 0
	local m = partie("vide3", { duree = 40, debut = function() rayon(SUP, 0) rayon(KIO, 0) end })
	if FIXES then
		check(m.trames[#m.trames].hint == "NightTrain" and m.trames[#m.trames].machine, "D5 tous vides : le tapis, pas une vitrine")
		FakeHeist.RefillStore = function(id) demandes += 1 rayon(id, 4) end
		local r = partie("vide4", { duree = 90, debut = function() rayon(SUP, 0) rayon(KIO, 0) end })
		check(demandes == 1 and quand(r.trames, function(f) return f.step >= 4 end) ~= nil, `D6 avec RefillStore : une demande ({demandes}), puis le vol`)
		FakeHeist.RefillStore = nil
	end
end

print("== E. départ et retour, ou mort, à chaque étape")
do
	local rates, tours = {}, {}
	local moments = {}
	for _, s in { 1, 2, 3, 4, 5, 6, 7, 10 } do table.insert(moments, { `étape {s}`, function(f) return f.step == s end }) end
	for _, c in { "TakeGift", "TakeGiftJump", "DisplayGift", "Train", "GoZone", "GoZoneJump" } do table.insert(moments, { c, function(f) return f.key == c end }) end
	table.insert(moments, { "messages", function(f) return f.tell == true end })
	table.insert(moments, { "tapis d'après", function(f) return f.step == 0 and f.machine and f.t > 200 end })
	local joues = 0
	for _, m in moments do
		for _, quoi in { "part", "mort" } do
			local fait = false
			local j = partie(`{quoi} {m[1]}`, { duree = 800, faits = { { function(x) local f = x.trames[#x.trames] return f ~= nil and m[2](f) end, function(x) fait = true x[quoi]() end } } })
			if fait then
				joues += 1
				if GUIDE and not (expose(j.data) and j.data.ZonesReached) then table.insert(rates, `{quoi} {m[1]}`) end
				if #allersRetours(j.trames) > 0 then table.insert(tours, `{quoi} {m[1]} : {allersRetours(j.trames)[1]}`) end
				local n = 0
				for _, e in j.data.Items do if e.Id == GIFT then n += 1 end end
				if n ~= 1 then table.insert(rates, `{quoi} {m[1]} : {n} cadeaux`) end
				if MESURES and GUIDE and (etape(j.id, "TutoGift/Taken") ~= 1 or etape(j.id, "TutoGift/Displayed") ~= 1) then table.insert(rates, `{quoi} {m[1]} : mesures`) end
			end
		end
	end
	check(joues >= (if GUIDE then 28 else 16), `E1 {joues} interruptions jouées`)
	check(#rates == 0, `E2 {if GUIDE then "toutes finissent : cadeau unique, exposé, mesuré une fois, zone 2 atteinte" else "un seul cadeau"} ({table.concat(rates, " | ")})`)
	if FIXES then check(#tours == 0, `E3 aucun aller-retour ({table.concat(tours, " | ")})`) end
end

print("== F. anciens joueurs et cas à part")
do
	local function ancien(prepare)
		return partie("ancien" .. N, { duree = 60, profil = function(d)
			d.Tutorial = { Step = 10, Done = true, Gifts = { EndGift = true } }
			d.Lifetime.Heists = 9
			prepare(d)
		end })
	end
	local function muet(j) return quand(j.trames, function(f) return f.key ~= nil or f.tell ~= nil or f.step > 0 end) == nil end
	local a = ancien(function(d) d.Items.g = { Id = GIFT, Source = "NPC", At = 0, Zone = 2, AntiTheft = true, UnlockAt = 1, Spot = { X = 1, Y = 0, Z = 0 } } end)
	check(muet(a), "F1 ancien joueur, Hoverboard déverrouillé jamais repris : rien ne s'affiche")
	check(etape(a.id, "TutoGift/Taken") == 0, "F2 ancien joueur : pas de mesure sur un cadeau d'avant")
	check(muet(ancien(function(d) d.Tutorial.Gifts = nil end)), "F3 ancien joueur sans cadeau : rien")
	if GUIDE then
		local b = partie("vendu", { duree = 400, faits = { { function(x) local f = x.trames[#x.trames] return f and f.key == "TakeGift" end, function(x)
			for uid, e in x.data.Items do if e.Id == GIFT then x.data.Items[uid] = nil end end
		end } } })
		check(quand(b.trames, function(f) return f.t > 5 and f.key == "DisplayGift" end) == nil, "F4 cadeau disparu (volé au sol) : jamais « display », la suite continue")
		local c = partie("ignore", { duree = 1100, sourd = true })
		local total = dure(c.trames, function(f) return f.key ~= nil end)
		check(total >= 598 and total <= 602 and c.trames[#c.trames].key == nil and c.data.Tutorial.Gifts.AfterGuide == nil, `F5 il fait autre chose : 600 s de consigne en tout, puis plus rien (vu {total})`)
		local d = ancien(function(p) p.Tutorial.Gifts.AfterGuide = true p.ZonesReached = { ["2"] = 1 } p.Items.g = { Id = GIFT, Source = "NPC", At = 0, Zone = 2 } p.Display["1"] = "g" end)
		check(quand(d.trames, function(f) return f.key ~= nil end) == nil and d.data.Tutorial.Gifts.AfterGuide == nil, "F6 revenu avec tout déjà fait : aucune consigne, guide clos après les messages")
	end
	-- Le second vol : limite et rien de coupé en plein vol.
	local s = partie("lent", { duree = 520, faits = {}, lent = true })
	local debut2 = quand(s.trames, function(f) return f.step == 10 end)
	local fin2 = quand(s.trames, function(f) return f.hint == "TutorialComplete" end)
	if debut2 and fin2 then
		local long = fin2 - debut2
		if FIXES then check(long >= 118 and long <= 122, `F7 second vol ignoré : fin après 120 s (vu {long})`)
		else check(long >= 298 and long <= 303, `F7 coupé : fin après 300 s, comme avant (vu {long})`) end
	else
		check(false, `F7 second vol pas joué ({tostring(debut2)}, {tostring(fin2)})`)
	end
end
check(not logHas("contrôle :", "WARN", "server"), "aucune erreur dans le contrôle régulier")

-- Trames pour l'écran (ecran.luau) : les parties nommées par run.sh.
if ECRIRE then
	local function v(x) return if x then string.format("V(%.2f,%.2f,%.2f)", x.X, x.Y, x.Z) else "nil" end
	for _, nom in ECRIRE do
		if TRAMES[nom] then
			print(`TRAME|SCENES["{nom}"] = \{`)
			for _, f in TRAMES[nom] do
				print(string.format("TRAME|{t=%.1f,step=%d,hint=%s,target=%s,have=%s,need=%s,key=%s,ktarget=%s,tell=%s,pos=%s,carry=%s,machine=%s,speed=%d,phase=%q,ends=%.1f,store=%s,cash=%d,mort=%s,held=%s,attach=%s},",
					f.t, f.step, if f.hint then string.format("%q", f.hint) else "nil", v(f.target), tostring(f.have), tostring(f.need), if f.key then string.format("%q", f.key) else "nil", v(f.ktarget), tostring(f.tell), v(f.pos), tostring(f.carry), tostring(f.machine), f.speed, f.phase, f.ends, if f.store then string.format("%q", f.store) else "nil", f.cash, tostring(f.mort), if f.held then string.format("%q", f.held) else "nil", tostring(f.attach)))
			end
			print("TRAME|}")
		end
	end
end
summary()

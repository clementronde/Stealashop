--!nocheck
-- Banc mesures2412, partie heure : une heure de jeu à 6 joueurs, puis la pire minute, contre les limites de Roblox. Monde :
-- monde.luau. Limites (doc « Event types », 18/12/2026) : 120 + 20 par joueur requêtes par minute et par serveur ; 100 noms
-- d'événements ; 10 entonnoirs ; 3 champs ; 8 000 combinaisons de champs pour toute l'expérience.
local LIMITE = 240 -- 120 + 20 × 6
local NEUF = ALLUME
section("une heure de jeu à 6 joueurs")
local joueurs = {}
for i = 1, 6 do joueurs[i] = arrive(i <= 3) end
flush()
check(#envois("SessionPulse") == 0 and ReplicatedStorage.Remotes:FindFirstChild("Friction") ~= nil, "six joueurs arrivés")
for seconde = 1, 3600 do
	PHASE = if seconde % 600 >= 480 then "Night" else "Day"
	for i, player in joueurs do
		if i == 6 and seconde % 900 >= 600 and seconde % 900 < 700 then continue end -- il ne fait plus rien pendant 100 s
		local t = seconde + i * 11
		local data = PROFILS[player]
		local tuto = not data.Tutorial.Done
		player:SetAttribute("TutorialStep", if tuto then math.min(10, 1 + seconde // 30) else 0)
		if tuto then -- les mesures du tuto d'aujourd'hui, au rythme d'un nouveau
			if t % 5 == 0 then Tuto.Action(player, ({ "HitTried", "HitAccepted", "OwnBreak", "SafeReached", "Placed", "Displayed" })[1 + (t // 5) % 6]) end
			if seconde % 30 == 0 then -- une étape de plus : l'entonnoir d'arrivée et TutorialStepTime, comme TutorialService
				local etape = math.min(10, seconde // 30)
				ANALYTICS:LogOnboardingFunnelStepEvent(player, etape, "Étape " .. etape)
				FAUX.TutorialService.OnStepChanged(player, etape, "Forward")
			end
			if seconde >= 300 then
				data.Tutorial.Done = true
				FAUX.TutorialService.OnStepChanged(player, 0, "End")
			end
		end
		if t % 75 == 0 then braquage(player, 1 + (t // 75) % 6, t // 75) end
		if t % 10 == 0 then lance("caisse", player, 50, "Pad") end -- encaissement
		if t % 90 == 0 then lance("achat", player, "Upgrade", "Treadmill", 100, t // 90) end
		if t % 400 == 0 then lance("achat", player, "Tool", "Machete", 550, nil) end
		if t % 120 == 0 then
			remote(player, "FunnelStep", "WeaponOpen")
			remote(player, "FunnelStep", "WeaponBuy")
			Bus.Blocked(player, "Cash")
		end
		if t % 130 == 0 then
			T.LogEconomy(player, "Fence", 80, "Rare")
			envoi(player, "ItemSold", { "Rarity - Rare", "Items - 1" })
		end
		if t % 300 == 0 then
			T.LogEconomy(player, "PlaytimeReward", 300, "Playtime10")
			envoi(player, "RewardClaim", { "Source - Playtime", "Sku - Playtime10", "Gift - Cash" })
			lance("volDebut", player, joueurs[1 + i % 6], "Z1_ChocolatDeDubai")
			lance("volFin", player, joueurs[1 + i % 6], "Z1_ChocolatDeDubai", if t % 600 == 0 then "Stolen" else "Returned", "Bat")
		end
		if t % 170 == 0 then player:SetAttribute("TrainingMachine", "Treadmill") end
		if t % 170 == 7 then player:SetAttribute("TrainingMachine", nil) end -- redescendu après 7 s
		if t % 200 == 0 then Bus.Blocked(player, "BagFull") end
		if t % 240 == 0 then Bus.Blocked(player, "Displays") end
		if t % 260 == 0 then Bus.Blocked(player, "Lock") end
		if t % 110 == 0 then remote(player, "Friction", "Open") end
		if t % 220 == 0 then remote(player, "Friction", "Screen_Weapons", 1) end
		if t % 500 == 0 then remote(player, "Friction", "Menu") end
	end
	if seconde % 900 == 0 then -- deux départs et deux arrivées par quart d'heure
		for i = 1, 2 do
			part(joueurs[i])
			joueurs[i] = arrive(i == 1)
		end
	end
	advance(1, 0.5)
end
local function compte(liste)
	local parMinute, total, neufs, max, maxNeufs, minuteMax = {}, 0, 0, 0, 0, 0
	local neufsMinute = {}
	for _, e in liste do
		local minute = math.floor((e.t - 1000) / 60)
		parMinute[minute] = (parMinute[minute] or 0) + 1
		total += 1
		if NEUFS[e.nom] then
			neufs += 1
			neufsMinute[minute] = (neufsMinute[minute] or 0) + 1
		end
	end
	for minute, n in parMinute do if n > max then max, minuteMax = n, minute end end
	for _, n in neufsMinute do maxNeufs = math.max(maxNeufs, n) end
	return { total = total, neufs = neufs, max = max, minute = minuteMax, maxNeufs = maxNeufs }
end
local heure = compte(ENVOIS)
print(string.format("BUDGET heure : %d envois dont %d neufs (%.1f par minute dont %.1f) ; pire minute %d sur %d ; neufs %d par minute au plus", heure.total, heure.neufs, heure.total / 60, heure.neufs / 60, heure.max, LIMITE, heure.maxNeufs))
local parNom = {}
for _, e in ENVOIS do if NEUFS[e.nom] then parNom[e.nom] = (parNom[e.nom] or 0) + 1 end end
local resume = {}
for nom, n in parNom do table.insert(resume, `{nom} {n}`) end
table.sort(resume)
print("BUDGET neufs : " .. table.concat(resume, ", "))
check(heure.total > 2000, `une vraie heure ({heure.total} envois)`)
check(heure.max < LIMITE, `pire minute {heure.max} : sous les 240 requêtes de Roblox`)
check(if NEUF then heure.neufs > 100 and heure.maxNeufs <= 54 else heure.neufs == 0, `neufs : {heure.neufs}, {heure.maxNeufs} par minute au plus (6 joueurs × 6, plus 3 par départ)`)
if NEUF then
	for nom in NEUFS do check((parNom[nom] or 0) > 0, `{nom} est parti au moins une fois`) end
end

section("la pire minute : tout refuse, tout le temps, et tout le monde part")
advance(120, 1)
local depuis = #ENVOIS
for _ = 1, 55 do
	for _, player in joueurs do
		for _, raison in { "Cash", "Weapon", "Displays", "BagFull", "Lock", "Speed", "Inconnue" } do Bus.Blocked(player, raison, 6) end
		remote(player, "Friction", "Screen_Robux", 1)
		remote(player, "Friction", "Menu")
		lance("coup", player, "W1", "NPC", magasin, 5)
	end
	advance(1, 0.5)
end
local pire = {}
for i = depuis + 1, #ENVOIS do table.insert(pire, ENVOIS[i]) end
local neufs = 0
for _, e in pire do if NEUFS[e.nom] then neufs += 1 end end
check(neufs == (if NEUF then 36 else 0), `55 s de refus continus : {neufs} envois neufs, 6 par joueur`)
for _, player in joueurs do part(player) end
flush()
local apres = 0
for i = depuis + 1, #ENVOIS do if NEUFS[ENVOIS[i].nom] then apres += 1 end end
check(apres == (if NEUF then 54 else 0), `les six partent dans la même minute : {apres}, 3 de plus par joueur`)
print(`BUDGET pire minute : {apres} envois neufs sur 240`)

section("noms, champs et combinaisons")
local telemetry = partage("Config/Telemetry")
local noms, entonnoirs = 0, 1 -- 1 : l'entonnoir d'arrivée de Roblox (tuto)
for _ in telemetry.Events do noms += 1 end
for _ in partage("Config/Funnels").Funnels do entonnoirs += 1 end
check(noms == 46 and noms <= 100, `{noms} noms d'événements sur 100 (39 avant)`)
check(entonnoirs == 9, `{entonnoirs} entonnoirs sur 10, inchangé`)
local vus, neuves, toutes = {}, 0, 0
for _, e in ENVOIS do
	local cle = `{tostring(e.a)}|{tostring(e.b)}|{tostring(e.c)}`
	if e.nom ~= "Economy" and e.nom ~= "Funnel" and not vus[cle] then
		vus[cle] = true
		toutes += 1
		if NEUFS[e.nom] then neuves += 1 end
	end
	if NEUFS[e.nom] then
		for _, champ in { e.a, e.b, e.c } do
			if string.find(champ, "^%a+ %- [%w_+%-]+$") == nil or string.find(champ, "Joueur", 1, true) then
				check(false, `champ refusé ou personnel : {champ}`)
			end
		end
		if type(e.valeur) ~= "number" or e.valeur < 0 then check(false, `valeur : {texte(e)}`) end
	end
end
print(`BUDGET combinaisons vues dans l'heure : {toutes} dont {neuves} neuves`)
-- Au pire : raisons 6, zones 0 à 12, phases (14 étapes du tuto et 3), actions 20, 2 cohortes.
local function taille(t) local n = 0 for _ in t do n += 1 end return n end
local F = telemetry.Friction
local fenetres = {}
for _, nom in F.Screens do fenetres[nom] = true end
local pireCas = taille(F.Reasons) * 13 * 2 + (taille(fenetres) + 5) * 13 * 2 + 13 * 17 * 2 + 2 * taille(telemetry.Quit.Actions) * 2 + 13 * (taille(F.Reasons) + 1) * 2 + (#F.Fps + 1) * (#F.Ping + 1) * 2 + 12
print(`BUDGET combinaisons neuves au plus : {pireCas} sur 8000`)
check(pireCas == 1400, `au plus 1 400 combinaisons neuves ({pireCas})`)
check(not logHas("Friction :", "WARN") and not logHas("Friction pas démarré", "WARN"), "aucune erreur dans le relevé")
summary("heure")

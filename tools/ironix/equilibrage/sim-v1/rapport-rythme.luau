--!nocheck
-- Rapport « rythme » (MODE=rythme ; étude v2 du 12/12) : les 30 premières minutes, les zones 2 à 6 et les braquages par zone.
-- Assemblé par sim.sh après etudes/variantes-2026-12-12.luau (V = VARIANTE, ARMES = ACHATS=armes). PROFIL = moyen | debutant.
if OPTIONS.SeuilZ2 > 0 then -- étude du 22/12 : autre Speed au panneau de la zone 2
	local n
	SOURCES["Config/Zones"], n = string.gsub(SOURCES["Config/Zones"], "local ZONE2_SIGN_SPEED = [%d_]+", `local ZONE2_SIGN_SPEED = {OPTIONS.SeuilZ2}`)
	assert(n == 1, "Config/Zones : ZONE2_SIGN_SPEED introuvable")
end
-- Étude du 22/12 (L-995) : panneaux des zones 3 et 4, prix du kit de la zone 3 (arme 60 %, aura 40 %, comme les prix 6b).
do
	local ajout = ""
	for z, seuil in { [3] = OPTIONS.SeuilZ3, [4] = OPTIONS.SeuilZ4 } do
		if seuil > 0 then
			ajout ..= `List[{z}].SpeedRequired = {seuil}\n`
		end
	end
	local n
	SOURCES["Config/Zones"], n = string.gsub(SOURCES["Config/Zones"], "\nif ZONE2_SIGN then\n", `\n{ajout}if ZONE2_SIGN then\n`)
	assert(n == 1, "Config/Zones : if ZONE2_SIGN introuvable")
	if OPTIONS.KitZ3 > 0 then
		local arme, aura = OPTIONS.KitZ3 * 0.6, OPTIONS.KitZ3 * 0.4
		SOURCES["Config/Economy"], n = string.gsub(SOURCES["Config/Economy"], "ToolPrices = { Crowbar = 600_000 }", `ToolPrices = \{ Crowbar = {arme} \}`)
		assert(n == 1, "Config/Economy : Crowbar des prix du début introuvable")
		SOURCES["Config/Economy"], n = string.gsub(SOURCES["Config/Economy"], "Fire = 400_000, Flame = 400_000", `Fire = {aura}, Flame = {aura}`)
		assert(n == 1, "Config/Economy : Fire des prix du début introuvable")
	end
end
local Jeu = charge("Outil/jeu")
local Joueur = charge("Outil/joueur")
local J = Jeu.Monde({ Env = "prod" })
local ST = charge("Config/SkillTree")
local profils = Joueur.Profils(J)
local P = if OPTIONS.Profil == "debutant" then profils.Debutant elseif OPTIONS.Profil == "chanceux" then profils.Chanceux else profils.Moyen
local F = J.Format
if OPTIONS.PartVol > 0 then
	P.HeistShare, P.BoundShare = OPTIONS.PartVol, math.max(OPTIONS.PartVol, P.BoundShare)
end

-- Tuiles achetables sans renaissance sur ce serveur.
local arbreList = {}
for _, sk in ST.List do
	if (sk.Coded or 0) > 0 and sk.HiddenHere ~= true and sk.RequiresRebirth == nil and #sk.Prices > 0 then
		table.insert(arbreList, { Id = sk.Id, Prices = sk.Prices, OpensWhen = sk.OpensWhen })
	end
end

local function pct(list, f)
	if #list == 0 then
		return nil
	end
	local t = table.clone(list)
	table.sort(t)
	return t[math.clamp(math.floor(f * (#t - 1) + 0.5) + 1, 1, #t)]
end
local function mn(sec)
	if sec == nil then
		return "—"
	end
	if sec >= 3600 then
		local m = math.floor(sec / 60 + 0.5)
		return string.format("%dh%02d", m // 60, m % 60)
	end
	return string.format("%.1f", sec / 60)
end
local function quart(list, n)
	if #list == 0 then
		return "—"
	end
	local miss = if n and #list < n then string.format(" (%d/%d)", #list, n) else ""
	return `{mn(pct(list, 0.5))} [{mn(pct(list, 0.25))} ; {mn(pct(list, 0.75))} ; P90 {mn(pct(list, 0.9))}]{miss}`
end

local G = OPTIONS.Graines
local marks, runs = {}, {}
for seed = 1, G do
	local o = { Heure = if OPTIONS.Heure then (seed * 0.6180339887 % 1) * (J.Night.DayDuration + J.Night.NightDuration) else 0, Vitesse = "panneau", Force = "panneau", Timeline = {}, TimelineMax = 3600, Decouverte = if #OPTIONS.Decouverte > 0 then OPTIONS.Decouverte else nil, Arbre = arbreList, ArbreSecondes = 300, Tuto = true, TutoSpec = { Mode = OPTIONS.TutoMode, Id = OPTIONS.TutoId, Kg = OPTIONS.TutoKg }, Guide = OPTIONS.Guide, CadeauFin = if OPTIONS.CadeauFin ~= "" then { Id = OPTIONS.CadeauFin, T = OPTIONS.CadeauFinS } else nil, ArmesSecondes = if ARMES then 300 else nil }
	local out = Joueur.Jouer(Jeu, J, P, seed, o)
	runs[seed] = out
	for _, snap in o.Timeline do
		marks[snap.T] = marks[snap.T] or {}
		table.insert(marks[snap.T], snap)
	end
end

print(`### {V}{if ARMES then "+armes" else ""} — {P.Id} ({G} parties, graines 1 à {G})`)
print(`Tuiles : {#arbreList} ; kit z3 = {F.short((function()
	local c = 0
	for _, t in J.Tools.List do
		if t.Id == "Crowbar" then
			c += t.Price
		end
	end
	for _, a in J.Cosmetics.Auras do
		if a.Id == "Fire" then
			c += a.Price
		end
	end
	return c
end)())} ; Speed z2/z3 = {F.short(J.Zones[2].SpeedRequired)} / {F.short(J.Zones[3].SpeedRequired)}`)
local inc = {}
for _, m in { 5, 10, 15, 20, 30, 45, 60 } do
	local l = {}
	for _, s in marks[m * 60] or {} do
		table.insert(l, s.Income)
	end
	table.insert(inc, `{m} min : {F.short(pct(l, 0.5))} [{F.short(pct(l, 0.25))} ; {F.short(pct(l, 0.75))}]`)
end
print("REVENUS | " .. table.concat(inc, " | "))

local first, firstBuy, firstRise, tree, gap = {}, {}, {}, {}, {}
local zones = {}
for z = 2, #J.Zones do
	zones[z] = {}
end
local SIGN = { Tapis = true, Presentoir = true, Arme = true, Trail = true, Arbre = true, Revenu = true, PremierObjet = true }
local BUY = { Tapis = true, Presentoir = true, Arme = true, Trail = true, Arbre = true }
for _, out in runs do
	local tFirst, tBuy, tRise = nil, nil, nil
	local times = { 0 }
	for _, e in out.Events do
		if e.Kind == "PremierObjet" and tFirst == nil then
			tFirst = e.T
		end
		if BUY[e.Kind] and tBuy == nil then
			tBuy = e.T
		end
		if e.Kind == "Revenu" and tRise == nil then
			tRise = e.T
		end
		if SIGN[e.Kind] and e.T <= 1800 then
			table.insert(times, e.T)
		end
	end
	table.insert(times, 1800)
	table.sort(times)
	local g = 0
	for i = 2, #times do
		g = math.max(g, times[i] - times[i - 1])
	end
	table.insert(gap, g)
	tFirst = if out.Heists[1] then out.Heists[1].T else nil
	if tFirst then
		table.insert(first, tFirst)
	end
	if tBuy then
		table.insert(firstBuy, tBuy)
	end
	if tRise then
		table.insert(firstRise, tRise)
	end
	if out.PremiereCompetence then
		table.insert(tree, out.PremiereCompetence)
	end
	for z = 2, #J.Zones do
		local pb = out.Z[z].PremierBraquage
		if pb then
			table.insert(zones[z], pb.T)
		end
	end
end
print("PREMIER OBJET | " .. quart(first, G))
print("PREMIER ACHAT SIGNIFICATIF | " .. quart(firstBuy, G))
print("PREMIERE HAUSSE +25% | " .. quart(firstRise, G))
print("PREMIERE COMPETENCE | " .. quart(tree, G))
print("PLUS LONG TROU 30 MIN | " .. quart(gap, G))
for z = 2, #J.Zones do
	print(`ZONE {z} | {quart(zones[z], G)}`)
end
do
	local l = {}
	for z = 2, #J.Zones do
		local niv = {}
		for _, out in runs do
			if out.Z[z].PremierBraquage then
				table.insert(niv, out.Z[z].PremierBraquage.Tapis)
			end
		end
		local n = pct(niv, 0.5)
		if n then
			table.insert(l, `z{z} niveau {n}, {F.short(J.Gain(n - 1))}/s`)
		end
	end
	print("TAPIS AU 1er BRAQUAGE | " .. table.concat(l, " | "))
end
-- Étude v4 : zone « ouverte » (Speed du panneau et kit acheté), sans l'attente de la fin de la nuit avant le braquage.
for z = 2, 3 do
	local l = {}
	for _, out in runs do
		if out.Z[z].Ouverte then
			table.insert(l, out.Z[z].Ouverte)
		end
	end
	print(`ZONE {z} OUVERTE | {quart(l, G)}`)
	local vite = {}
	for _, out in runs do
		if out.Z[z].Panneau then
			table.insert(vite, out.Z[z].Panneau)
		end
	end
	print(`ZONE {z} SPEED DU PANNEAU | {quart(vite, G)}`)
end

-- Intérêt de changer de zone : premiers braquages réussis dans la zone z.
for z = 2, #J.Zones do
	local n, a1, a1b, a1c, a2, a2b, a2c, freeN = 0, 0, 0, 0, 0, 0, 0, 0
	for _, out in runs do
		local k = 0
		local h1, h2 = nil, nil
		for _, h in out.Heists do
			if h.HeistZone == z then
				k += 1
				if k == 1 then
					h1 = h
				elseif k == 2 then
					h2 = h
					break
				end
			end
		end
		if h1 then
			n += 1
			if h1.Free then
				freeN += 1
			end
			local function up(h, f)
				return h ~= nil and h.After > h.Before * f
			end
			if up(h1, 1) then
				a1 += 1
			end
			if up(h1, 1.1) then
				a1b += 1
			end
			if up(h1, 1.25) then
				a1c += 1
			end
			if up(h1, 1) or up(h2, 1) then
				a2 += 1
			end
			if up(h1, 1.1) or up(h2, 1.1) then
				a2b += 1
			end
			if up(h1, 1.25) or up(h2, 1.25) then
				a2c += 1
			end
		end
	end
	local function p(x)
		return string.format("%d %%", math.floor(100 * x / math.max(n, 1) + 0.5))
	end
	print(`BRAQUAGES Z{z} | n={n} | présentoir libre au 1er : {p(freeN)} | 1er : >0 {p(a1)}, ≥+10 % {p(a1b)}, ≥+25 % {p(a1c)} | 1er ou 2e : >0 {p(a2)}, ≥+10 % {p(a2b)}, ≥+25 % {p(a2c)}`)
end
local tuto = {}
for _, out in runs do
	table.insert(tuto, out.TutoRevenu or 0)
end
print(`OBJET DU TUTO ($/s) | méd. {pct(tuto, 0.5)} [{pct(tuto, 0.25)} ; {pct(tuto, 0.75)}]`)
-- Où tombe le plus long trou, part des joueurs avec un trou de plus de 5 min, zone 3 dans la 1re séance (45 min).
local starts, over5, z3s, z3h = {}, 0, 0, 0
for _, out in runs do
	local times = { 0 }
	for _, e in out.Events do
		if SIGN[e.Kind] and e.T <= 1800 then
			table.insert(times, e.T)
		end
	end
	table.insert(times, 1800)
	table.sort(times)
	local g, at = 0, 0
	for i = 2, #times do
		if times[i] - times[i - 1] > g then
			g, at = times[i] - times[i - 1], times[i - 1]
		end
	end
	table.insert(starts, at)
	if g > 300 then
		over5 += 1
	end
	local pb = out.Z[3].PremierBraquage
	if pb and pb.T <= 2700 then
		z3s += 1
	end
	if pb and pb.T <= 3600 then
		z3h += 1
	end
end
print(`TROU : début méd. {mn(pct(starts, 0.5))} [{mn(pct(starts, 0.25))} ; {mn(pct(starts, 0.75))}] ; trou > 5 min : {math.floor(100 * over5 / G + 0.5)} % ; zone 3 avant 45 min : {math.floor(100 * z3s / G + 0.5)} %, avant 60 min : {math.floor(100 * z3h / G + 0.5)} %`)
local d = { {}, {}, {} }
for _, out in runs do
	for k, z in { 4, 5, 6 } do
		local a, b = out.Z[z - 1].PremierBraquage, out.Z[z].PremierBraquage
		if a and b then
			table.insert(d[k], b.T - a.T)
		end
	end
end
-- Étude du 22/12 (L-995) : plus long creux des 60 premières minutes et où il commence ; vols des 60 premières minutes qui
-- rapportent au moins 10 % de plus ; Speed donnée par les découvertes.
do
	local g60, a60, plus10, utiles, vols, dons, k60 = {}, {}, 0, 0, 0, {}, {}
	for _, out in runs do
		local times = { 0 }
		for _, e in out.Events do
			if SIGN[e.Kind] and e.T <= 3600 then
				table.insert(times, e.T)
			end
		end
		table.insert(times, 3600)
		table.sort(times)
		local g, at = 0, 0
		for i = 2, #times do
			if times[i] - times[i - 1] > g then
				g, at = times[i] - times[i - 1], times[i - 1]
			end
		end
		table.insert(g60, g)
		table.insert(a60, at)
		if g > 600 then
			plus10 += 1
		end
		for _, h in out.Heists do
			if h.T <= 3600 then
				vols += 1
				if h.After >= 1.1 * h.Before then
					utiles += 1
				end
			end
		end
		local somme, k = 0, 0
		for _, b in out.Bonus do
			if b.T <= 3600 then
				somme += b.Speed
				k += 1
			end
		end
		table.insert(dons, somme)
		table.insert(k60, k)
	end
	print(`TROU 60 MIN | {quart(g60, G)} | début méd. {mn(pct(a60, 0.5))} | > 10 min : {math.floor(100 * plus10 / G + 0.5)} %`)
	print(`VOLS 60 MIN | {string.format("%.1f", vols / G)} par partie | ≥+10 % : {math.floor(100 * utiles / math.max(vols, 1) + 0.5)} % | découvertes {pct(k60, 0.5)}, Speed donnée {F.short(pct(dons, 0.5))}`)
end
print(`DUREES | z3→z4 {mn(pct(d[1], 0.5))} | z4→z5 {mn(pct(d[2], 0.5))} | z5→z6 {mn(pct(d[3], 0.5))}`)

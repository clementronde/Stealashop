--!nocheck
-- Rapport « creux » (MODE=creux, ou MODE=catalogue pour les prix) ; étude v3 du 12/12 : ce qui ouvre et ferme les périodes creuses
-- des 60 premières minutes. Assemblé par sim.sh après etudes/variantes-2026-12-12.luau. PROFIL = debutant (conseillé) | moyen.
local Jeu = charge("Outil/jeu")
local Joueur = charge("Outil/joueur")
local J = Jeu.Monde({ Env = "prod" })
local ST = charge("Config/SkillTree")
local profils = Joueur.Profils(J)
local P = if OPTIONS.Profil == "debutant" then profils.Debutant elseif OPTIONS.Profil == "chanceux" then profils.Chanceux else profils.Moyen
local F = J.Format
local arbreList = {}
for _, sk in ST.List do
	if (sk.Coded or 0) > 0 and sk.HiddenHere ~= true and sk.RequiresRebirth == nil and #sk.Prices > 0 then
		table.insert(arbreList, { Id = sk.Id, Prices = sk.Prices, OpensWhen = sk.OpensWhen })
	end
end
local function pct(list, f)
	if #list == 0 then return nil end
	local t = table.clone(list); table.sort(t)
	return t[math.clamp(math.floor(f * (#t - 1) + 0.5) + 1, 1, #t)]
end
local function mn(s) if s == nil then return "—" end return string.format("%.1f", s / 60) end

if OPTIONS.Mode == "catalogue" then
	print("## Catalogue (" .. V .. ")")
	local tc = J.TapisCouts
	local l = {}
	for i = 1, 12 do table.insert(l, `niv.{i + 1} {F.short(tc[i])} (gain ×{string.format("%.2f", J.Gain(i) / J.Gain(i - 1))})`) end
	print("TAPIS | " .. table.concat(l, " ; "))
	l = {}
	for i = 1, 7 do table.insert(l, F.short(J.Presentoirs[i])) end
	print("PRESENTOIRS | " .. table.concat(l, " ; "))
	l = {}
	for _, t in J.Trails do if t.Price < 1e8 then table.insert(l, `{t.Id} {F.short(t.Price)} ×{t.Multiplier}`) end end
	print("TRAILS | " .. table.concat(l, " ; "))
	l = {}
	for _, t in J.Armes do if t.Price < 1e8 then
		local zt = (t.TargetZones or {1})[1]
		local M = ({1, 2, 3, 5, 8, 20})[zt] or 1
		local z2c, z2t = J.Casse(2, J.Formulas.HitDamage(t.Power * M, 1), 1)
		local z3c, z3t = J.Casse(3, J.Formulas.HitDamage(t.Power * M, 1), 1)
		local walk = J.Marche(J.Zones[2].SpeedRequired * 4)
		local Z = J.Zones[2]
		local brk = z2t or J.Balance.Window.BreakTimer
		local trip = ((Z.ReturnDistance + 60) / walk + brk + 3 + 5.2 + Z.ReturnDistance / (J.Balance.Carry.NPCBoxSpeedMultiplier * walk) + 60 / walk + 6) * 2.27
		table.insert(l, `{t.Id} {F.short(t.Price)} P{F.short(t.Power)} z{table.concat(t.TargetZones or {}, ",")} ×{M} casse z2 {z2t and string.format("%.1fs", z2t) or "non"} (trajet z2 {string.format("%.0fs", trip)}) z3 {z3t and string.format("%.1fs", z3t) or "non"}`)
	end end
	print("ARMES | " .. table.concat(l, "\n  "))
	l = {}
	for _, a in J.Auras do if a.Price < 1e8 then table.insert(l, `{a.Id} {F.short(a.Price)} ×{a.Multiplier}`) end end
	print("AURAS | " .. table.concat(l, " ; "))
	l = {}
	for _, sk in arbreList do local p = {} for _, x in sk.Prices do table.insert(p, F.short(x)) end table.insert(l, `{sk.Id} [{table.concat(p, ", ")}]`) end
	print("ARBRE (simulé) | " .. table.concat(l, " ; "))
	l = {}
	for _, sk in ST.List do if (sk.Coded or 0) > 0 and sk.HiddenHere ~= true then local p = {} for _, x in sk.Prices do table.insert(p, F.short(x)) end table.insert(l, `{sk.Id}{sk.RequiresRebirth and " (renaiss. " .. sk.RequiresRebirth .. ")" or ""} [{table.concat(p, ", ")}]`) end end
	print("ARBRE (toutes tuiles codées) | " .. table.concat(l, " ; "))
	print(`ZONES | Speed z2 {F.short(J.Zones[2].SpeedRequired)} z3 {F.short(J.Zones[3].SpeedRequired)} ; AdvisedDamage z2 {F.short(J.Zones[2].AdvisedDamage)} z3 {F.short(J.Zones[3].AdvisedDamage)} ; BreakTimer {J.Balance.Window.BreakTimer}`)
	return
end

local G = OPTIONS.Graines
local runs, tls = {}, {}
for seed = 1, G do
	local o = { Vitesse = "panneau", Force = "panneau", Timeline = {}, TimelineMax = 3600, Arbre = arbreList, ArbreSecondes = 300, Tuto = true, TutoSpec = { Mode = OPTIONS.TutoMode, Id = OPTIONS.TutoId, Kg = OPTIONS.TutoKg }, Guide = OPTIONS.Guide, ArmesSecondes = if ARMES then 300 else nil }
	runs[seed] = Joueur.Jouer(Jeu, J, P, seed, o)
	tls[seed] = o.Timeline
end
local SIGN = { Tapis = true, Presentoir = true, Arme = true, Trail = true, Arbre = true, Revenu = true, PremierObjet = true }
print(`### {V}{if ARMES then "+armes" else ""}`)
-- 1. Achats avant 30 min : part des parties, médiane du moment.
local buys, order = {}, {}
for _, out in runs do
	local seen = {}
	for _, a in out.Achats do
		if a.T <= 1800 and not seen[a.Name] then
			seen[a.Name] = true
			if buys[a.Name] == nil then buys[a.Name] = {}; table.insert(order, a.Name) end
			table.insert(buys[a.Name], a.T)
		end
	end
end
table.sort(order, function(a, b) return pct(buys[a], 0.5) < pct(buys[b], 0.5) end)
local l = {}
for _, n in order do table.insert(l, `{n} {math.floor(100 * #buys[n] / G + 0.5)}% @{mn(pct(buys[n], 0.5))}`) end
print("ACHATS <30 MIN | " .. table.concat(l, " ; "))
-- 2. Progrès par tranche de 5 min (moyenne par partie) et par type.
local bins = {}
for b = 1, 6 do bins[b] = {} end
for _, out in runs do
	for _, e in out.Events do
		if SIGN[e.Kind] and e.T <= 1800 then
			local b = math.min(6, e.T // 300 + 1)
			bins[b][e.Kind] = (bins[b][e.Kind] or 0) + 1
		end
	end
end
l = {}
for b = 1, 6 do
	local parts, tot = {}, 0
	for k, n in bins[b] do tot += n; table.insert(parts, `{k} {string.format("%.1f", n / G)}`) end
	table.sort(parts)
	table.insert(l, `{(b - 1) * 5}-{b * 5} : {string.format("%.1f", tot / G)} ({table.concat(parts, ", ")})`)
end
print("PROGRES PAR TRANCHE | " .. table.concat(l, " | "))
-- 3. Le plus long trou : ce qui l'ouvre, ce qui le ferme, l'état pendant.
local closers, openers, zonesAt, over5, heistsIn, waitKind = {}, {}, {}, 0, {}, {}
local gapA, gapB = {}, {}
for seed, out in runs do
	local ev = { { T = 0, Kind = "Début" } }
	for _, e in out.Events do if SIGN[e.Kind] and e.T <= 1800 then table.insert(ev, e) end end
	table.insert(ev, { T = 1800, Kind = "Fin30" })
	table.sort(ev, function(a, b) return a.T < b.T end)
	local g, i0 = 0, 1
	for i = 2, #ev do if ev[i].T - ev[i - 1].T > g then g, i0 = ev[i].T - ev[i - 1].T, i - 1 end end
	-- variante de définition : entrée de zone comptée aussi
	local ev2 = table.clone(ev)
	for z = 2, 3 do local o = out.Z[z].Ouverte if o and o <= 1800 then table.insert(ev2, { T = o, Kind = "Zone" }) end end
	table.sort(ev2, function(a, b) return a.T < b.T end)
	local g2 = 0
	for i = 2, #ev2 do g2 = math.max(g2, ev2[i].T - ev2[i - 1].T) end
	table.insert(gapB, g2)
	table.insert(gapA, g)
	if g > 300 then
		over5 += 1
		local a, b = ev[i0], ev[i0 + 1]
		closers[b.Kind] = (closers[b.Kind] or 0) + 1
		openers[a.Kind] = (openers[a.Kind] or 0) + 1
		-- zone et état au milieu du trou
		local mid = (a.T + b.T) / 2
		local snap
		for _, s in tls[seed] do if s.T <= mid then snap = s end end
		local key = if snap then `zone {snap.Zone}` else "?"
		zonesAt[key] = (zonesAt[key] or 0) + 1
		local h = 0
		for _, x in out.Heists do if x.T > a.T and x.T < b.T then h += 1 end end
		table.insert(heistsIn, h)
		-- prochain achat après le trou (même non significatif)
		local nxt = "rien"
		for _, x in out.Achats do if x.T >= b.T - 1 then nxt = x.Kind .. " " .. x.Name break end end
		if b.Kind == "Revenu" then nxt = "hausse de revenu (braquage)" end
		local w = string.gsub(nxt, " %d+$", "")
		waitKind[w] = (waitKind[w] or 0) + 1
	end
end
local function dump(t) local l2 = {} for k, n in t do table.insert(l2, `{k} {n}`) end table.sort(l2) return table.concat(l2, ", ") end
print(`TROU > 5 MIN | {over5}/{G} | ouvert par : {dump(openers)} | fermé par : {dump(closers)} | zone : {dump(zonesAt)} | braquages pendant (méd.) : {pct(heistsIn, 0.5) or "—"}`)
print(`TROU ATTENTE | {dump(waitKind)}`)
local o5b = 0 for _, g in gapB do if g > 300 then o5b += 1 end end
print(`DEFINITION AVEC ENTREE DE ZONE | trou méd. {mn(pct(gapB, 0.5))} ; > 5 min : {math.floor(100 * o5b / G + 0.5)} % (sans : {math.floor(100 * over5 / G + 0.5)} %)`)
-- 4. Part du temps passé au tapis pendant les 30 premières minutes (relevés par minute).

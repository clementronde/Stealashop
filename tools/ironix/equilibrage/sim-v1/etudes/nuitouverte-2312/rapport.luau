--!nocheck
-- Rapport de l'étude (voir lance.sh). Chaque partie commence à une heure tirée du cycle. Part = part des caisses de sa zone qu'un
-- joueur peut avoir : 1 seul sur le serveur, 1/6 quand six joueurs braquent la même zone (le pire cas).
local Jeu, Joueur = charge("Outil/jeu"), charge("Outil/joueur")
local J = Jeu.Monde({ Env = "prod" })
local G = OPTIONS.Graines
local REGLES = {
	{ Nom = "aujourd'hui (nuit écourtée à 15 s)", Jour = 480, Nuit = 15 },
	{ Nom = "aujourd'hui, nuit entière de 2 min", Jour = 480, Nuit = 120 },
	{ Nom = "rue ouverte, UNE remise à neuf", Jour = 480, Nuit = 120, Ouverte = true, Une = true },
	{ Nom = "rue ouverte, DEUX remises à neuf", Jour = 480, Nuit = 120, Ouverte = true },
}
local function med(list)
	table.sort(list)
	return if #list == 0 then 0 / 0 else list[(#list + 1) // 2]
end
local function mean(list)
	local s = 0
	for _, v in list do s += v end
	return s / math.max(1, #list)
end
local profils = Joueur.Profils(J)
local function profil(base, part)
	local p = table.clone(base)
	p.Part, p.Session = part, nil -- jeu d'affilée : heures de jeu
	return p
end
local function ligne(...) print("| " .. table.concat({ ... }, " | ") .. " |") end
local f = string.format

print(`# Étude nuitouverte ({G} parties, PROD, 20 caisses par zone)`)
print("\nCaisses mises en rayon par heure et par zone :")
for _, r in REGLES do
	local n = if r.Ouverte and not r.Une then 2 else 1
	print(f("- %s : %.0f ; temps où l'on peut braquer : %.0f %%", r.Nom, 20 * n * 3600 / (r.Jour + r.Nuit), if r.Ouverte then 100 else 100 * r.Jour / (r.Jour + r.Nuit)))
end

local function serie(base, part, regle, opts)
	local out = { h30 = {}, h60 = {}, i30 = {}, i60 = {}, g60 = {}, z2 = {}, z3 = {}, z6n = {}, z6i = {}, z6g = {} }
	for seed = 1, opts.G do
		local cycle = regle.Jour + regle.Nuit
		local timeline = {}
		local r = table.clone(regle)
		local o = { Vitesse = "panneau", Force = "panneau", Regle = r, Heure = (seed * 0.6180339 % 1) * cycle, Tuto = opts.Debut, MaxHeures = opts.Heures, Apres = opts.Apres,
			Timeline = if opts.Debut then timeline else nil, TimelineMax = 3600 }
		local partie = Joueur.Jouer(Jeu, J, profil(base, part), seed, o)
		if opts.Debut then
			local a, b = timeline[30], timeline[60]
			table.insert(out.h30, a.Heists) table.insert(out.h60, b.Heists)
			table.insert(out.i30, a.Income) table.insert(out.i60, b.Income)
			table.insert(out.g60, b.Cash + b.Spent)
			table.insert(out.z2, partie.Z[2].Ouverte or 3600) table.insert(out.z3, partie.Z[3].Ouverte or 7200)
		else
			local last = #J.Zones
			local first = partie.Z[last].PremierBraquage
			if first then
				local n = 0
				for _, h in partie.Heists do if h.T > first.T then n += 1 end end
				table.insert(out.z6n, n / (opts.Apres / 3600))
				table.insert(out.z6i, partie.RevenuFinal)
				table.insert(out.z6g, partie.Z[last].Gagne)
			end
		end
	end
	return out
end
local PARTS = { { "1 joueur", 1 }, { "6 joueurs, même zone", 1 / 6 } }
print("\n## Débutant (profil Débutant, première heure, objet du tuto exposé au départ)")
for _, part in PARTS do
	print(`\n**{part[1]}**`)
	ligne("Règle", "Vols à 30 min", "Vols à 1 h", "Revenu à 30 min ($/s)", "Revenu à 1 h ($/s)", "Argent gagné en 1 h", "Zone 2 (min)", "Zone 3 (min)")
	ligne("---", "---", "---", "---", "---", "---", "---", "---")
	local ref
	for _, regle in REGLES do
		local s = serie(profils.Debutant, part[2], regle, { G = G, Debut = true, Heures = 2 })
		local gain, i60 = med(s.g60), med(s.i60) -- médianes : une seule partie chanceuse fausse la moyenne
		ref = ref or { gain, i60 }
		ligne(regle.Nom, f("%.1f", mean(s.h30)), f("%.1f", mean(s.h60)), f("%.0f", med(s.i30)), f("%.0f (×%.2f)", i60, i60 / ref[2]), f("%.0f (×%.2f)", gain, gain / ref[1]), f("%.0f", med(s.z2) / 60), f("%.0f", med(s.z3) / 60))
	end
end
print("\n## Zone 6 (profil moyen, 5 h de jeu après son premier vol en zone 6)")
for _, part in PARTS do
	print(`\n**{part[1]}**`)
	ligne("Règle", "Vols par heure", "Revenu au bout de 5 h ($/s)", "Argent gagné en 5 h")
	ligne("---", "---", "---", "---")
	local ref
	for _, regle in REGLES do
		local s = serie(profils.Moyen, part[2], regle, { G = math.min(G, 401), Heures = 3000, Apres = 5 * 3600 })
		local i, g = med(s.z6i), med(s.z6g)
		ref = ref or { i, g }
		ligne(regle.Nom, f("%.1f", mean(s.z6n)), f("%.3g (×%.2f)", i, i / ref[1]), f("%.3g (×%.2f)", g, g / ref[2]))
	end
end

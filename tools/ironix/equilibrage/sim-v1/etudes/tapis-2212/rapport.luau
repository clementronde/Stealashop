--!nocheck
-- Étude tapis-2212 (voir lance.sh) : 1er braquage réussi de chaque zone, médiane, P10 et P90.
local Monde = charge("Outil/monde")
for zone = 7, 12 do
	Monde.Remplace("Config/Features", `\n\tZone{zone} = false,`, `\n\tZone{zone} = true,`)
end
-- Armes des zones 8 à 12 : puissance et prix de la note, un kit par zone.
local ARMES = { [8] = { 800e3, 6e18 }, [9] = { 3.2e6, 200e18 }, [10] = { 12.8e6, 2e21 }, [11] = { 51.2e6, 20e21 }, [12] = { 204.8e6, 225e21 } }
local lignes, prix = {}, {}
for zone = 8, 12 do
	table.insert(lignes, `	\{ Id = "Z{zone}Weapon" :: any, Order = {14 + zone}, DisplayName = "Z{zone}", Power = {ARMES[zone][1]}, Price = 1, TargetZones = \{ {zone}, {zone} }, HitAnimation = "HitWindowHeavy", HitAnimations = \{}, Asset = nil },\n`)
	table.insert(prix, `Z{zone}Weapon = {ARMES[zone][2]}`)
end
SOURCES["Config/Tools"] = string.gsub(SOURCES["Config/Tools"], "(\t{ Id = \"MagmaHammer\"[^\n]*\n)", function(l) return l .. table.concat(lignes) end, 1)
SOURCES["Config/Economy"] = string.gsub(SOURCES["Config/Economy"], "ToolPrices = { Fists = 0,", function(l) return `{l} {table.concat(prix, ", ")},` end)
Monde.Remplace("Config/Zones", "for _, zone in LATER_ZONES do\n", "for _, zone in LATER_ZONES do\n\tzone.Kit = { `Z{zone.Index}Weapon`, \"Royal\" }\n")
if OPTIONS.Gains ~= "src" then
	local gains = OPTIONS.Gains
	if gains == "double" then
		local list = {}
		for niveau = 26, 31 do table.insert(list, tostring(6 * 2 ^ (niveau - 1))) end
		gains = table.concat(list, ", ")
	end
	local U = SOURCES["Config/Upgrades"]
	local _, i = string.find(U, "local ZONE_TREADMILL_GAINS: { number } = {", 1, true)
	SOURCES["Config/Upgrades"] = string.sub(U, 1, i) .. gains .. string.sub(U, string.find(U, "}", i, true), -1)
end
Monde.Joueur("solo", OPTIONS.Bonus)
-- Le joueur juge un tapis sur son vrai gain (les niveaux 26 et suivants ne doublent plus).
Monde.Remplace("Outil/joueur", "r * J.Training.Treadmill.GainGrowth, m)", "r * J.Gain(s.level + 1) / J.Gain(s.level), m)")
local Jeu, Joueur = charge("Outil/jeu"), charge("Outil/joueur")
local J = Jeu.Monde({ Env = "prod" })
assert(#J.Zones == 12, "12 zones attendues")
Monde.LuckP3(J, 3)
local profils = Joueur.Profils(J)
local P = if OPTIONS.Profil == "debutant" then profils.Debutant else profils.Moyen
local F, trajets = J.Format, {}
for zone = 7, 12 do trajets[zone] = Monde.Distances[zone] end
local arrivees, tapis, revenus = {}, {}, {}
for zone = 1, 12 do arrivees[zone], tapis[zone], revenus[zone] = {}, {}, {} end
for seed = 1, OPTIONS.Graines do
	local out = Joueur.Jouer(Jeu, J, P, seed, { Vitesse = "panneau", Force = "panneau", Trajets = trajets, MaxHeures = 400 })
	for zone = 1, 12 do
		local b = out.Z[zone].PremierBraquage
		table.insert(arrivees[zone], if b then b.T / 3600 else math.huge)
		table.insert(revenus[zone], out.Z[zone].RevenuAvant)
	end
	for _, achat in out.Achats do
		local niveau = if achat.Kind == "Tapis" then tonumber(string.match(achat.Name, "%d+")) else nil
		if niveau ~= nil and niveau >= 26 then table.insert(tapis[niveau - 19], achat.T / 3600) end
	end
end
local function pct(list, f)
	if #list == 0 then return math.huge end
	table.sort(list)
	return list[math.floor(f * (#list - 1) + 0.5) + 1]
end
local function heures(h)
	if h == math.huge then return "jamais" end
	local m = math.floor(h * 60 + 0.5)
	return string.format("%d h %02d", m // 60, m % 60)
end
print(`## {P.Id}, {OPTIONS.Graines} parties, bonus × {OPTIONS.Bonus}, gains {OPTIONS.Gains}`)
print("| Zone | Gain du tapis /s | Prix du tapis | Tapis acheté (médiane) | 1er braquage (médiane) | P10 | P90 | Revenu $/s à l'ouverture |")
print("|---|---|---|---|---|---|---|---|")
for zone = 6, 12 do
	local niveau = zone + 19
	print(`| {zone} | niv. {niveau} : {F.short(J.Gain(niveau - 1))} | {F.short(J.TapisCouts[niveau - 1])} | {if zone >= 7 then heures(pct(tapis[zone], 0.5)) else "—"} | {heures(pct(arrivees[zone], 0.5))} | {heures(pct(arrivees[zone], 0.1))} | {heures(pct(arrivees[zone], 0.9))} | {F.short(pct(revenus[zone], 0.5))} |`)
end

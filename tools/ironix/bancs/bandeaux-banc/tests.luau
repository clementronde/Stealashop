-- Banc bandeaux (L-905, Next Zone et Unlock) : règles de Shared/UnlockBannerRules et de Controllers/UI/ScrollTo, chargées
-- par run.sh devant ce fichier (Rules, ScrollTo). Toutes les attentes sont des littéraux.
local total, failed = 0, 0
local function check(name: string, ok: boolean)
	total += 1
	if not ok then
		failed += 1
		print("ÉCHEC : " .. name)
	end
end

------------------------------------------------------------------ Next Zone
local M = Rules.NextZoneMode
-- Allumé : seulement sur le tapis, accroché au HUD ; entrée puis sortie.
check("NZ allumé, sur le tapis : HUD", M(true, true, "Treadmill", false) == "Hud")
check("NZ allumé, sur le tapis, panneau trouvé : HUD quand même", M(true, true, "Treadmill", true) == "Hud")
check("NZ allumé, hors tapis : caché", M(true, true, nil, true) == "Hidden")
check("NZ allumé, sur une autre machine : caché", M(true, true, "Bench", true) == "Hidden")
local path = {}
for _, machine in { "", "Treadmill", "Treadmill", "" } do
	table.insert(path, M(true, true, machine, true))
end
check("NZ séquence entrée / reste / sortie", table.concat(path, ",") == "Hidden,Hud,Hud,Hidden")
-- Coupé : comme avant (billboard au-dessus du panneau, sans regarder le tapis).
check("NZ coupé, panneau : billboard", M(true, false, nil, true) == "Billboard")
check("NZ coupé, sur le tapis, panneau : billboard", M(true, false, "Treadmill", true) == "Billboard")
check("NZ coupé, sans panneau : caché", M(true, false, "Treadmill", false) == "Hidden")
check("NZ objectif éteint : caché", M(false, true, "Treadmill", true) == "Hidden")
check("NZ objectif éteint, coupé : caché", M(false, false, "Treadmill", true) == "Hidden")

------------------------------------------------------------------ Prochain article
local weapons = {
	{ Id = "Fists", Order = 1, Price = 0 },
	{ Id = "Wrench", Order = 2, Price = 150 },
	{ Id = "Hammer", Order = 3, Price = 900 },
	{ Id = "Machete", Order = 4, Price = 2700 },
}
local n = Rules.NextUnowned(weapons, { Fists = true })
check("arme suivante = Wrench", n ~= nil and n.Id == "Wrench")
n = Rules.NextUnowned(weapons, { Fists = true, Wrench = true })
check("arme suivante = Hammer", n ~= nil and n.Id == "Hammer")
n = Rules.NextUnowned(weapons, { Fists = true, Wrench = true, Hammer = true, Machete = true })
check("toutes possédées : rien", n == nil)
n = Rules.NextUnowned({ { Id = "B", Order = 5, Price = 10 }, { Id = "A", Order = 2, Price = 10, Retired = true }, { Id = "C", Order = 3, Price = 10 } }, {})
check("ordre Order, retiré sauté", n ~= nil and n.Id == "C")

-- Cantin 17/12 (BannerBestPick) : la meilleure que l'argent paie, pas la suivante.
local function best(owned, cash)
	local e = Rules.BestAffordable(weapons, owned, cash)
	return if e then e.Id else nil
end
check("meilleure : 1 000 $ et les poings → Hammer (pas Wrench)", best({ Fists = true }, 1000) == "Hammer")
check("meilleure : 900 $ pile → Hammer (prix égal payé)", best({ Fists = true }, 900) == "Hammer")
check("meilleure : 899 $ → Wrench", best({ Fists = true }, 899) == "Wrench")
check("meilleure : 1 M$ → Machete, la dernière", best({ Fists = true }, 1000000) == "Machete")
check("meilleure : 149 $ → rien (Fists gratuite et possédée)", best({ Fists = true }, 149) == nil)
check("meilleure : Fists non possédée mais gratuite → jamais elle", best({}, 100) == nil)
-- Cantin 17/12 : jamais moins bonne que la meilleure possédée (avant : Wrench ; copie tests.luau.avant-meilleurpossede).
check("meilleure : Hammer possédée, 1 000 $ → rien (Wrench est moins bonne)", best({ Fists = true, Hammer = true }, 1000) == nil)
check("meilleure : Hammer possédée, 1 M$ → Machete (meilleure qu'elle)", best({ Fists = true, Hammer = true }, 1000000) == "Machete")
check("meilleure : Machete possédée, Wrench et Hammer non, 1 M$ → rien", best({ Fists = true, Machete = true }, 1000000) == nil)
check("meilleure : tout possédé → rien", best({ Fists = true, Wrench = true, Hammer = true, Machete = true }, 1e9) == nil)
local e = Rules.BestAffordable({ { Id = "B", Order = 5, Price = 10, Retired = true }, { Id = "A", Order = 2, Price = 10 }, { Id = "C", Order = 3, Price = 10 } }, {}, 100)
check("meilleure : Order le plus grand, retiré sauté, ordre de la liste ignoré", e ~= nil and e.Id == "C")

local function pick(cash: number, seen: { [string]: boolean }?, allowed: boolean?)
	return Rules.Pick({
		cash = cash,
		weapon = { Id = "Hammer", Order = 3, Price = 900 },
		trail = { Id = "Snow", Order = 9, Price = 180000 },
		upgradeId = "Treadmill",
		upgradeCost = 380,
		upgradeLevel = 4,
		upgradeAllowed = if allowed == nil then true else allowed,
		seen = seen or {},
	})
end
local c = pick(100)
check("pas assez d'argent : rien", c == nil)
c = pick(400)
check("400 $ : le tapis (Lv suivant 380 $)", c ~= nil and c.kind == "Upgrade" and c.id == "Treadmill" and c.price == 380 and c.key == "Upgrade:Treadmill:4")
c = pick(400, nil, false)
check("400 $ hors de sa boutique : rien", c == nil)
c = pick(1000)
check("1 000 $ : l'arme d'abord", c ~= nil and c.kind == "Weapon" and c.id == "Hammer" and c.price == 900 and c.key == "Weapon:Hammer")
c = pick(1000, { ["Weapon:Hammer"] = true })
check("arme déjà montrée : le tapis", c ~= nil and c.kind == "Upgrade")
c = pick(200000, { ["Weapon:Hammer"] = true, ["Upgrade:Treadmill:4"] = true })
check("200 K$ : le trail", c ~= nil and c.kind == "Trail" and c.id == "Snow" and c.price == 180000)
c = pick(200000, { ["Weapon:Hammer"] = true, ["Upgrade:Treadmill:4"] = true, ["Trail:Snow"] = true })
check("tout déjà montré : rien", c == nil)
c = Rules.Pick({ cash = 1e9, upgradeId = "Treadmill", upgradeCost = nil, upgradeLevel = 19, upgradeAllowed = true, seen = {} })
check("tapis au niveau max, rien d'autre : rien", c == nil)

-- Cantin 17/12 tard (BannerTakeTurns) : chacun son tour. Ordre attendu écrit en clair : arme, trail, tapis, arme…
local function turn(cash: number, after: string?, allowed: boolean?, seen: { [string]: boolean }?)
	local t = Rules.PickTurn({
		cash = cash,
		weapon = { Id = "Hammer", Order = 3, Price = 900 },
		trail = { Id = "Snow", Order = 9, Price = 1000 },
		upgradeId = "Treadmill",
		upgradeCost = 380,
		upgradeLevel = 4,
		upgradeAllowed = if allowed == nil then false else allowed,
		seen = seen or {},
	}, after)
	return if t then t.kind else nil
end
-- arme et trail payables (hors de sa boutique) : arme, trail, arme, trail
local seq, last = {}, nil
for _ = 1, 4 do
	last = turn(2000, last)
	table.insert(seq, tostring(last))
end
check("tour : arme et trail payables → Weapon,Trail,Weapon,Trail", table.concat(seq, ",") == "Weapon,Trail,Weapon,Trail")
-- les trois payables (dans sa boutique) : arme, trail, tapis, arme
seq, last = {}, nil
for _ = 1, 4 do
	last = turn(2000, last, true)
	table.insert(seq, tostring(last))
end
check("tour : trois payables dans sa boutique → Weapon,Trail,Upgrade,Weapon", table.concat(seq, ",") == "Weapon,Trail,Upgrade,Weapon")
-- seulement un payable : lui, quel que soit le dernier montré
check("tour : seule l'arme payable (950 $), après une arme → l'arme", turn(950, "Weapon") == "Weapon")
check("tour : seule l'arme payable (950 $), après un trail → l'arme", turn(950, "Trail") == "Weapon")
check("tour : seul le tapis payable (400 $, boutique), après le tapis → le tapis", turn(400, "Upgrade", true) == "Upgrade")
check("tour : 400 $ hors de sa boutique → rien", turn(400, nil) == nil)
check("tour : rien de payable → rien", turn(100, "Weapon", true) == nil)
-- après le tapis, hors de la boutique : l'arme (on reprend au début)
check("tour : après le tapis, hors boutique → l'arme", turn(2000, "Upgrade") == "Weapon")
-- trail déjà vu (UnlockBannerAlways coupé) : l'arme revient seule
check("tour : trail vu, après l'arme → l'arme", turn(2000, "Weapon", false, { ["Trail:Snow"] = true }) == "Weapon")
-- genre inconnu : comme au départ
check("tour : genre inconnu → l'arme", turn(2000, "Zone") == "Weapon")
local full = Rules.PickTurn({ cash = 2000, weapon = { Id = "Hammer", Order = 3, Price = 900 }, trail = { Id = "Snow", Order = 9, Price = 1000 }, upgradeAllowed = false, seen = {} }, "Weapon")
check("tour : le trail complet (id, prix, clé)", full ~= nil and full.kind == "Trail" and full.id == "Snow" and full.price == 1000 and full.key == "Trail:Snow")
-- coupé (Rules.Pick) : l'arme d'abord, toujours (comme avant)
check("coupé : arme et trail payables → l'arme, encore", (Rules.Pick({ cash = 2000, weapon = { Id = "Hammer", Order = 3, Price = 900 }, trail = { Id = "Snow", Order = 9, Price = 1000 }, upgradeAllowed = false, seen = {} }) :: any).kind == "Weapon")

------------------------------------------------------------------ Quand montrer
local function state(over: { [string]: any }?)
	local s = { on = true, shown = false, onTreadmill = false, chased = false, carrying = false, tutorial = false, sinceLast = 31, gap = 30 }
	for k, v in over or {} do
		s[k] = v
	end
	return s
end
check("montrable", Rules.CanShow(state()) == true)
check("coupé : jamais", Rules.CanShow(state({ on = false })) == false)
check("déjà un bandeau", Rules.CanShow(state({ shown = true })) == false)
check("sur le tapis : jamais", Rules.CanShow(state({ onTreadmill = true })) == false)
check("poursuite", Rules.CanShow(state({ chased = true })) == false)
check("portage", Rules.CanShow(state({ carrying = true })) == false)
check("tuto", Rules.CanShow(state({ tutorial = true })) == false)
check("29 s après le dernier", Rules.CanShow(state({ sinceLast = 29 })) == false)

------------------------------------------------------------------ BUY
check("BUY tapis : achat par le remote", Rules.BuyAction("Upgrade") == "Buy")
check("BUY arme : boutique ouverte sur l'objet", Rules.BuyAction("Weapon") == "Open")
check("BUY trail : boutique ouverte sur l'objet", Rules.BuyAction("Trail") == "Open")

------------------------------------------------------------------ Boutique ouverte sur la carte (défilement)
local T = ScrollTo.Target
-- carte de 200 px à 900 px de l'écran, liste à 100, canvas en 0, fenêtre 600, canvas 3000 : centre = 600
check("carte au milieu de la fenêtre", T(900, 200, 100, 0, 600, 3000) == 600)
-- déjà défilée de 300 : la même carte (à 600 à l'écran) garde sa place dans le canvas
check("défilement déjà fait compté", T(600, 200, 100, 300, 600, 3000) == 600)
check("première carte : 0", T(120, 200, 100, 0, 600, 3000) == 0)
check("dernière carte : fin du canvas", T(3000, 200, 100, 0, 600, 3000) == 2400)
check("canvas plus petit que la fenêtre : 0", T(300, 200, 100, 0, 600, 500) == 0)

print(`{total} vérification(s), {failed} échec(s)`)

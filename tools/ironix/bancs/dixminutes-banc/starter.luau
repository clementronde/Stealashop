------------------------------------------------------------------------------ Starter Pack après le Hoverboard exposé (Cantin 22/12)
-- Vrai MonetizationService sur la mise en place de retour2212 (voir run.sh). SCENARIO : "on" (StarterPackAfterGift), "off" (coupé),
-- "tard" (allumé, TutorialGiftEarly éteint). Attendus écrits à la main : 45 s après l'arrivée d'un joueur qui a fini le tuto.
local WAIT = SCENARIO == "on"
advance(1000)
startServer()
local HOVER = "Z3_Hoverboard"
local n = 0
local function arrive(prepare)
	n += 1
	local data = newProfile8()
	data.Lifetime = { Heists = 1, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	data.BestHeistZone = 1
	data.Monetization = { Passes = {}, StarterPack = false, OpenNowCredit = 0 }
	data.Tutorial = { Step = 10, Done = true, Gifts = { EndGift = true } }
	data.Items = { h = { Id = HOVER, Source = "NPC", At = 1, Zone = 2 } }
	data.Display = {}
	if prepare then prepare(data) end
	local p = join("S" .. n, data, 7000 + n)
	advance(1)
	return p, dataOf(p)
end
local function du(p) return p:GetAttribute("StarterPackAutoOpen") == true end
local function offre(p) return p:GetAttribute("StarterPackEndsAt") ~= nil end

section("jamais exposé, puis exposé")
local a, da = arrive()
advance(40)
check(not du(a), "41 s : pas encore, dans tous les cas")
advance(8)
check(du(a) == not WAIT, `49 s, Hoverboard pas exposé : {if WAIT then "l'offre attend" else "ouverte, comme avant"}`)
if WAIT then
	advance(600)
	check(not du(a) and offre(a), "10 min plus tard : toujours pas ouverte seule ; la carte de la boutique Robux reste proposée")
	da.Items.x = { Id = "Z1_HotDog", Source = "NPC", At = 1, Zone = 1 }
	da.Display["1"] = "x"
	advance(3)
	check(not du(a), "un autre objet exposé ne compte pas")
	da.Display["2"] = "h"
	advance(2)
	check(du(a) and da.Tutorial.Gifts.EndGiftShown == true, "exposé : ouverte en 2 s au plus, et noté")
	check(da.Monetization.StarterAutoShown == true, "une fois pour ce profil")

	section("exposé puis retiré, vendu ou volé avant l'heure : acquis")
	local b, db = arrive()
	db.Display["1"] = "h"
	advance(3)
	db.Display["1"] = nil
	advance(35)
	check(not du(b), "39 s : les 45 s d'avant comptent toujours")
	advance(9)
	check(du(b), "retiré du présentoir : l'offre s'ouvre quand même")
	local c, dc = arrive()
	dc.Display["1"] = "h"
	advance(3)
	leave(c)
	advance(1)
	dc.Display["1"] = nil
	local c2 = join(c.Name, nil, c.UserId)
	advance(50)
	check(du(c2), "exposé à la partie d'avant, retiré depuis : l'offre s'ouvre")

	section("qui ne peut pas l'exposer : la règle d'avant")
	local d = arrive(function(p) p.Items = {} end)
	advance(48)
	check(du(d), "vendu ou volé avant d'être exposé : 45 s")
	local e, de = arrive()
	advance(200)
	check(not du(e), "il l'a encore : attend")
	de.Items.h = nil
	advance(2)
	check(du(e), "il le vend sans l'avoir exposé : plus d'attente")
	local f = arrive(function(p) p.Tutorial.Gifts = {} end)
	advance(48)
	check(du(f), "profil d'avant ce cadeau, même avec un Hoverboard volé : 45 s")
	local g = arrive(function(p) p.Tutorial.Gifts = nil p.Items = {} end)
	advance(48)
	check(du(g), "profil sans Gifts : 45 s")
	local h = arrive(function(p) p.Tutorial.Gifts = { EndGiftPending = true } p.Items = {} end)
	advance(48)
	check(du(h), "cadeau pas encore donné (inventaire plein) : 45 s")
	local i = arrive(function(p) p.Tutorial.Gifts = { EndGift = true } p.Items = { g = { Id = "Z6_GalaxyProjector", Source = "NPC", At = 1, Zone = 6 } } end)
	advance(48)
	check(du(i), "ancien cadeau (un autre objet) : 45 s")
	local j = arrive(function(p) p.Display = { ["3"] = "h" } end)
	advance(48)
	check(du(j), "déjà exposé en arrivant : 45 s")

	section("les conditions d'avant restent")
	local k, dk = arrive(function(p) p.Tutorial.Done = false p.Tutorial.Step = 10 p.Display = { ["1"] = "h" } end)
	k:SetAttribute("TutorialStep", 10)
	k:SetAttribute("CashCollected", 60)
	advance(100)
	check(not du(k), "tuto en cours, déjà exposé : jamais")
	dk.Tutorial.Done = true
	k:SetAttribute("TutorialStep", 0)
	advance(2)
	check(du(k), "tuto fini, encaissé depuis plus de 45 s : ouverte")
	local l, dl = arrive(function(p) p.Lifetime.PlaySeconds = 3500 end)
	advance(110)
	check(not offre(l), "1 h de jeu passée sans l'exposer : l'offre est finie")
	dl.Display["1"] = "h"
	advance(5)
	check(not du(l), "exposé après : rien ne s'ouvre")
	local m = arrive(function(p) p.Monetization.StarterPack = true p.Display = { ["1"] = "h" } end)
	advance(60)
	check(not du(m), "déjà acheté : rien ne s'ouvre")
else
	check(da.Tutorial.Gifts.EndGiftShown == nil, "rien de noté dans le profil")
	local b, db = arrive(function(p) p.Display = { ["1"] = "h" } end)
	advance(48)
	check(du(b) and db.Tutorial.Gifts.EndGiftShown == nil, "exposé : ouverte à 45 s, rien de noté")
end
summary(`starter {SCENARIO}`)

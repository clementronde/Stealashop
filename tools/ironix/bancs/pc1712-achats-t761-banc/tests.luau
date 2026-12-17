--!nocheck
-- Banc pc1712-achats-t761 (17/12 tard, parcours T-761 vérifié par Claude, exception de Cantin) : ce que les bancs
-- l804, boutique1412, boutique1612, l807, correctifs1412, achats1312 et l440 ne montraient pas :
--   A  Auto Collect (Features.AutoCollectEvery, interrupteur tel qu'au commit) : encaissement toutes les 10 s, loin de
--      la boutique, jamais deux fois dans la même fenêtre, l'argent versé = la somme des encaissements « Auto » ; rien sans
--      le gamepass ; après un départ et un retour : gamepass relu, argent gardé, encaissements repris ;
--   B  échelle Cash et VIP : ×2 Cash + ×4 + ×16 possédés = ×16 (jamais le produit), VIP +15 % en plus : 18,4 ; pareil au
--      retour (gamepasses relus chez Roblox) ;
--   C  produits payés puis retour : Starter Pack (2 600 $, Hammer, ×2 argent 1 h, offre retirée), 10 Minutes of Speed
--      (+28 800 avec un tapis à 48 Speed/s), Crowbar (1re arme vendue en Robux, 8e rang) et trail Wind (1er trail vendu) sans débit
--      d'argent du jeu ; au retour : tout est encore là, l'offre ne revient pas, les mêmes reçus rejoués ne donnent rien.
-- Vrais MonetizationService, DataService, DisplayService, StatsService, ToolService, CosmeticService sur le faux Roblox
-- d'a53 (comme boutique1412 et achats1312). Le jeu du banc n'est pas DEV : Ids PROD de Config/Monetization, interrupteurs
-- PROD (tous allumés au commit testé). Attendus en littéraux (10 s, 2 600 $, 3 600 s, 28 800 Speed, ×16, ×18,4).
-- Passe PC_PASS (run.sh) : « on » (src tel quel), « m1 » « m2 » « m3 » (mutants : doivent échouer).
local PASS = PC_PASS
local EVERY = PASS ~= "off" -- off : AutoCollectEvery et AutoCollectEveryDev coupés (encaissement à chaque mise à jour, 1 s)
SOURCES["fake/PlayerTitleService"] = [[
local PlayerTitleService = {}
function PlayerTitleService.Republish(_player) end
function PlayerTitleService.Equip(player, id)
	player:SetAttribute("PlayerTitle", id)
	return true
end
return PlayerTitleService
]]
moduleScript(SERVICES, "PlayerTitleService", "fake/PlayerTitleService")
moduleScript(SERVICES, "CosmeticService", "server/Services/CosmeticService.luau") -- vrai, comme en jeu (comme l440)
advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local CS = serverModule("CosmeticService")
local Mon = sharedModule("Config/Monetization")
local GRANTED = Enum.ProductPurchaseDecision.PurchaseGranted

local function near(a, b, tol)
	return type(a) == "number" and math.abs(a - b) <= (tol or 1e-9)
end
local function decisionName(d)
	return if d == GRANTED then "PurchaseGranted" else tostring(d)
end
local function withItems(data)
	addItem(data, "it-1", "Z1_Donut", 1)
	addItem(data, "it-2", "Z1_Banane", 2)
	addItem(data, "it-3", "Z1_CanetteDeSoda", 3)
	return data
end
local outs = {}
DisplayService.OnCashOut(function(player, amount, source)
	table.insert(outs, { player = player, name = player.Name, amount = amount, source = source, t = now() })
end)
local function autoOuts(name, from)
	local list = {}
	for _, e in outs do
		if e.name == name and e.source == "Auto" and e.t >= from then
			table.insert(list, e)
		end
	end
	return list
end
local function count(list, value)
	local n = 0
	for _, v in list do
		if v == value then
			n += 1
		end
	end
	return n
end
local FAR = Vector3.new(-200, 3, -200) -- loin de toute boutique et de toute plaque

---------------------------------------------------------------- 0. réglages
-- Régressions attrapées : interrupteur coupé au commit (le banc ne vérifierait plus le jeu de la PROD) ; Ids à 0.
section(`0 réglages (passe {PASS})`)
local P = Mon.PassByKey
local AUTO_ID, VIP_ID = P.AutoCollect.Id, P.VIP.Id
check(AUTO_ID > 0 and VIP_ID > 0 and P.DoubleCash.Id > 0 and P.CashTier4.Id > 0 and P.CashTier16.Id > 0, "Ids PROD des gamepasses Auto Collect, VIP, ×2, ×4, ×16 Cash posés")
check(P.CashTier4.Ready == true and P.CashTier16.Ready == true and P.VIP.Ready == true, "×4, ×16 Cash et VIP en vente (CashTiers, VIPPass)")

---------------------------------------------------------------- A. Auto Collect
-- Régressions attrapées : encaissement chaque seconde (AutoCollectEvery ignoré) ou à un autre rythme ; deux encaissements
-- dans la même fenêtre (double) ; argent versé différent de la somme encaissée ; encaissement sans gamepass ; gamepass pas
-- relu au retour, argent perdu au départ, encaissements pas repris.
section("A Auto Collect : toutes les 10 s, sans double, gardé au retour")
MARKET.owns[301] = { [AUTO_ID] = true }
local bob = join("Bob", withItems(newProfile8()), 301)
local cid = join("Cid", withItems(newProfile8()), 302)
advance(2)
moveTo(bob, FAR)
moveTo(cid, FAR + Vector3.new(20, 0, 0))
check(MS.HasPass(bob, "AutoCollect") and not MS.HasPass(cid, "AutoCollect"), "gamepass Auto Collect lu chez Roblox (Bob oui, Cid non)")
local income = bob:GetAttribute("Income")
check(type(income) == "number" and income > 0 and cid:GetAttribute("Income") == income, `revenu des 3 objets exposés : {tostring(income)} $/s chez les deux`)
local t0 = now()
local bobCash0, cidCash0 = dataOf(bob).Cash, dataOf(cid).Cash
advance(35, 0.25)
local list = autoOuts("Bob", t0)
if EVERY then
	check(#list == 3, `35 s loin de la boutique : 3 encaissements automatiques (trouvé {#list})`)
else
	check(#list >= 33 and #list <= 36, `coupé : un encaissement par seconde, comme avant ({#list} en 35 s)`)
end
local sum, minGap = 0, math.huge
for i, e in list do
	sum += e.amount
	if i > 1 then
		minGap = math.min(minGap, e.t - list[i - 1].t)
	end
end
if EVERY then
	check(#list >= 2 and minGap >= 9.9 and minGap <= 11.1, `écart entre deux encaissements : {minGap} s (10 s attendu, jamais moins)`)
else
	check(minGap >= 0.9 and minGap <= 1.6, `coupé : écart {minGap} s (1 s)`)
end
check(dataOf(bob).Cash - bobCash0 == sum, `argent versé = somme des encaissements (+{dataOf(bob).Cash - bobCash0} $, encaissé {sum} $)`)
for i = 2, if EVERY then #list else 0 do
	-- 10 s de revenu par encaissement (arrondi à l'entier par plaque : au plus 3 $ de moins sur 3 plaques).
	check(list[i].amount <= 10 * income + 1e-6 and list[i].amount >= 10 * income - 3 - income, `encaissement {i} : {list[i].amount} $ pour 10 s à {income} $/s`)
end
check(#autoOuts("Cid", t0) == 0 and dataOf(cid).Cash == cidCash0, "Cid sans gamepass : aucun encaissement, argent inchangé")
check(DisplayService.GetRegister(cid) >= 30 * income - 3, `Cid : l'argent attend sur ses plaques ({DisplayService.GetRegister(cid)} $)`)
-- Retour : gamepass relu, argent gardé, encaissements repris.
local cashAtLeave = dataOf(bob).Cash
leave(bob)
advance(3)
local back = join("Bob", nil, 301)
advance(2)
moveTo(back, FAR)
check(MS.HasPass(back, "AutoCollect"), "retour : gamepass Auto Collect relu")
check(dataOf(back).Cash >= cashAtLeave, `retour : argent gardé ({dataOf(back).Cash} $, {cashAtLeave} $ au départ)`)
local t1 = now()
local cashBack = dataOf(back).Cash
advance(25, 0.25)
local again = autoOuts("Bob", t1)
check(if EVERY then #again == 2 else #again >= 23, `retour : encaissements repris ({#again} en 25 s ; {if EVERY then "2" else "un par seconde"} attendu)`)
local sum2 = 0
for _, e in again do
	sum2 += e.amount
end
check(dataOf(back).Cash - cashBack == sum2, "retour : argent versé = somme des encaissements")
leave(back)
leave(cid)
advance(2)

if not EVERY then
	summary(`scénario pc1712-achats-t761 {PASS}`)
	return
end
---------------------------------------------------------------- B. échelle Cash et VIP
-- Régressions attrapées : paliers multipliés entre eux (×2 × ×4 × ×16) ; VIP ignoré ou multiplié au lieu d'additionné ;
-- possession pas relue au retour.
section("B ×2 + ×4 + ×16 Cash et VIP : ×16 seul, VIP +15 %, gardés au retour")
MARKET.owns[311] = { [VIP_ID] = true, [P.DoubleCash.Id] = true, [P.CashTier4.Id] = true, [P.CashTier16.Id] = true }
MARKET.owns[312] = { [P.CashTier4.Id] = true, [P.CashTier16.Id] = true }
local eve = join("Eve", newProfile8(), 311)
local fil = join("Fil", newProfile8(), 312)
advance(3)
check(near(MS.GetIncomeMultiplier(fil), 16), `×4 et ×16 possédés : revenus ×{MS.GetIncomeMultiplier(fil)} (16 attendu, pas 64)`)
check(near(MS.GetIncomeMultiplier(eve), 18.4, 1e-6), `VIP, ×2, ×4, ×16 : revenus ×{MS.GetIncomeMultiplier(eve)} (1,15 × 16 = 18,4)`)
leave(eve)
advance(3)
local eve2 = join("Eve", nil, 311)
advance(3)
check(MS.HasPass(eve2, "VIP") and near(MS.GetIncomeMultiplier(eve2), 18.4, 1e-6), `retour : VIP relu, revenus ×{MS.GetIncomeMultiplier(eve2)}`)
leave(eve2)
leave(fil)
advance(2)

---------------------------------------------------------------- C. produits payés, puis retour
-- Régressions attrapées : un effet seulement en mémoire (perdu au retour) ; offre du Starter Pack remontrée après l'achat ;
-- arme ou trail Robux qui débite l'argent du jeu ; reçu rejoué après le retour qui redonne (argent, Speed, objets).
section("C Starter Pack, Speed10, Crowbar et Wind : effets une fois, tous là au retour")
local young = newProfile8()
young.Lifetime.PlaySeconds = 0 -- 1re heure de jeu : l'offre du Starter Pack est montrée
young.Upgrades.Treadmill = 3 -- tapis au 4e niveau affiché : 48 Speed/s (6, 12, 24, 48, Config/Training) ; Speed10 = 48 × 600 = 28 800
local fay = join("Fay", young, 321)
advance(2)
check(type(fay:GetAttribute("StarterPackEndsAt")) == "number", "offre du Starter Pack montrée (1re heure de jeu)")
local cash0 = dataOf(fay).Cash
local speed0 = dataOf(fay).Stats.Speed
local ID = Mon.ProductByKey
local idCrowbar = Mon.ItemRobux and Mon.ItemRobux.ByItem and Mon.ItemRobux.ByItem.Crowbar and Mon.ItemRobux.ByItem.Crowbar.Id or 3743226914
local idWind = Mon.ItemRobux and Mon.ItemRobux.ByItem and Mon.ItemRobux.ByItem.Wind and Mon.ItemRobux.ByItem.Wind.Id or 3743227674
local d1 = settle(receipt(fay, ID.StarterPack.Id, "T761-SP"))
check(d1 == GRANTED, `Starter Pack : {decisionName(d1)}`)
check(dataOf(fay).Cash == cash0 + 2600, `Starter Pack : +2 600 $ (+{dataOf(fay).Cash - cash0})`)
check(table.find(dataOf(fay).Tools.Owned, "Hammer") ~= nil, "Starter Pack : Hammer possédé")
local endsAt = fay:GetAttribute("CashBoostEndsAt")
check(type(endsAt) == "number" and near(endsAt - serverTime(), 3600, 3), `Starter Pack : ×2 argent pour 3 600 s ({tostring(endsAt and endsAt - serverTime())})`)
check(fay:GetAttribute("StarterPackEndsAt") == nil, "Starter Pack : offre retirée")
local d2 = settle(receipt(fay, ID.Speed10.Id, "T761-S10"))
check(d2 == GRANTED and dataOf(fay).Stats.Speed == speed0 + 28800, `10 Minutes of Speed : +28 800 (+{dataOf(fay).Stats.Speed - speed0}, {decisionName(d2)})`)
local cashMid = dataOf(fay).Cash
local d3 = settle(receipt(fay, idCrowbar, "T761-W"))
local d4 = settle(receipt(fay, idWind, "T761-T"))
check(d3 == GRANTED and table.find(dataOf(fay).Tools.Owned, "Crowbar") ~= nil, `Crowbar en Robux : possédée ({decisionName(d3)})`)
check(d4 == GRANTED and CS.Owns(fay, "Wind"), `Wind en Robux : possédé ({decisionName(d4)})`)
check(dataOf(fay).Cash == cashMid, `arme et trail Robux : argent du jeu inchangé ({dataOf(fay).Cash - cashMid})`)
local speed1 = dataOf(fay).Stats.Speed
local cash1 = dataOf(fay).Cash
leave(fay)
advance(5)
local fay2 = join("Fay", nil, 321)
advance(6) -- PendingFirstDelay (5 s) passé : un don à refaire serait redonné ici
local d = dataOf(fay2)
check(d.Cash == cash1, `retour : argent gardé ({d.Cash}, {cash1} au départ)`)
check(d.Stats.Speed == speed1, `retour : Speed gardée ({d.Stats.Speed})`)
check(count(d.Tools.Owned, "Hammer") == 1 and count(d.Tools.Owned, "Crowbar") == 1, "retour : Hammer et Crowbar possédés, une fois chacun")
check(CS.Owns(fay2, "Wind"), "retour : Wind possédé")
local left = fay2:GetAttribute("CashBoostEndsAt")
check(type(left) == "number" and near(left - serverTime(), 3600, 15), `retour : ×2 argent repris (reste {tostring(left and left - serverTime())} s, compté en jeu)`)
check(fay2:GetAttribute("StarterPackEndsAt") == nil and d.Monetization.StarterPack == true, "retour : offre du Starter Pack pas remontrée")
for _, pid in { "T761-SP", "T761-S10", "T761-W", "T761-T" } do
	local key = if pid == "T761-SP" then ID.StarterPack.Id elseif pid == "T761-S10" then ID.Speed10.Id elseif pid == "T761-W" then idCrowbar else idWind
	local dr = settle(receipt(fay2, key, pid))
	check(dr == GRANTED, `reçu {pid} rejoué après le retour : {decisionName(dr)} (déjà livré)`)
end
check(dataOf(fay2).Cash == cash1 and dataOf(fay2).Stats.Speed == speed1, "reçus rejoués : ni argent ni Speed de plus")
check(count(dataOf(fay2).Tools.Owned, "Hammer") == 1 and count(dataOf(fay2).Tools.Owned, "Crowbar") == 1, "reçus rejoués : aucun outil en double")
leave(fay2)
advance(2)

summary(`scénario pc1712-achats-t761 {PASS}`)

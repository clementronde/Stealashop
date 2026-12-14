--!nocheck
-- Banc boutique1412, partie serveur (14/12 ; L-886, L-888, L-901). Vrais MonetizationService, DataService, DisplayService,
-- TrainingService, UnboxService, PlotService et Config/Monetization sur le faux Roblox d'a53 ; faux SkillTreeService
-- (GetLockBonus ; LockFor posé ou retiré pendant le banc) et PlayerTitleService. Passe B1412_PASS (run.sh) : « on » (les
-- 4 interrupteurs du lot et LongLockFactor allumés) ou « off » (tous coupés). Ids de banc : VIP 9100, FastOpen 9105,
-- CashX2 9201, SpeedX2 9202, Lock10 9203. Attentes en littéraux. Chaque section dit quelle régression elle attrape.
local PASS = B1412_PASS
-- on : tout allumé ; off : tout coupé ; mixa : tout allumé sauf LongLockFactor ; mixb : tout allumé sauf LockOffersL901.
local ON = PASS ~= "off" -- VipAndX2Boosts, ServerLuckLowPrices (et RobuxTierCardsV86)
local LOCK_OFFERS = PASS == "on" or PASS == "mixa"
local LONG_LOCK = PASS == "on" -- les deux interrupteurs de Long Lock allumés
B1412_LOCKS = {}
SOURCES["fake/SkillTreeService"] = [[
local SkillTreeService = {}
function SkillTreeService.GetLockBonus(_player)
	return 0
end
return SkillTreeService
]]
SOURCES["fake/PlayerTitleService"] = [[
local PlayerTitleService = {}
function PlayerTitleService.Republish(_player) end
function PlayerTitleService.Equip(player, id)
	player:SetAttribute("PlayerTitle", id)
	return true
end
return PlayerTitleService
]]
moduleScript(SERVICES, "SkillTreeService", "fake/SkillTreeService")
moduleScript(SERVICES, "PlayerTitleService", "fake/PlayerTitleService")
advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local ST = serverModule("SkillTreeService")
local TS = serverModule("TrainingService")
local US = serverModule("UnboxService")
local PS = serverModule("PlotService")
local Mon = sharedModule("Config/Monetization")
local GRANTED = Enum.ProductPurchaseDecision.PurchaseGranted
local LATER = Enum.ProductPurchaseDecision.NotProcessedYet

local function near(a, b)
	return type(a) == "number" and math.abs(a - b) < 1e-9
end
local function nowSec()
	return math.floor(now())
end
local function decisionName(d)
	return if d == GRANTED then "PurchaseGranted" elseif d == LATER then "NotProcessedYet" else tostring(d)
end

---------------------------------------------------------------- 0. config
-- Régressions attrapées : texte VIP pas changé (ou changé coupé) ; +10 s gardé allumé ; bonus de vitesse présent coupé ; prix
-- Server Luck pas suivis ; produits ×2 ou Lock 10 min vendus coupés ou mal réglés ; carte Long Lock montrée coupée.
section(`0 config (passe {PASS})`)
do
	local vip = Mon.PassByKey.VIP
	local want = if ON then "+15% income, +15% speed, VIP title, chat tag" else "+10% income, VIP title, chat tag, +10s lock"
	check(vip.Effect == want, `VIP : « {vip.Effect} » (attendu « {want} »)`)
	check(near(Mon.VIP.IncomeBonus, if ON then 0.15 else 0.1), `VIP.IncomeBonus {Mon.VIP.IncomeBonus}`)
	check(if ON then near(Mon.VIP.SpeedBonus, 0.15) else Mon.VIP.SpeedBonus == nil, `VIP.SpeedBonus {tostring(Mon.VIP.SpeedBonus)}`)
	check(vip.CurtainBonus == (if ON then nil else 10), `VIP.CurtainBonus {tostring(vip.CurtainBonus)}`)
	local p = Mon.ProductByKey
	local prices = `{p.ServerLuck2.Price}/{p.ServerLuck4.Price}/{p.ServerLuck8.Price}`
	check(prices == (if ON then "19/49/99" else "149/399/999"), `Server Luck ×2/×4/×8 : {prices}`)
	check(p.CashX2.Ready == ON and p.CashX2.Price == 19 and p.CashX2.Id == 9201 and p.CashX2.X2 == "Cash" and p.CashX2.Tab == "Boosts", "×2 Cash : 19 R$, onglet Boosts, Ready suit l'interrupteur")
	check(p.SpeedX2.Ready == ON and p.SpeedX2.Price == 19 and p.SpeedX2.Id == 9202 and p.SpeedX2.X2 == "Speed" and p.SpeedX2.Tab == "Boosts", "×2 Speed : 19 R$, onglet Boosts, Ready suit l'interrupteur")
	check(p.Lock10.Ready == LOCK_OFFERS and p.Lock10.Price == 30 and p.Lock10.LockMinutes == 10 and p.Lock10.Id == 9203, "Lock 10 min : 30 R$, 10 min, Ready suit l'interrupteur")
	check(Mon.X2Boosts.Minutes == 30 and Mon.X2Boosts.Cash.Attribute == "CashX2Until" and Mon.X2Boosts.Speed.Attribute == "SpeedX2Until", "X2Boosts : 30 min, CashX2Until, SpeedX2Until")
	local fast = Mon.PassByKey.FastOpen
	check(fast.DisplayName == (if LONG_LOCK then "Long Lock" else "Quick Lock") and fast.Effect == (if LONG_LOCK then "Shop lock lasts 2× longer" else "Anti-theft 2× shorter"), `FastOpen : « {fast.DisplayName} », « {fast.Effect} » (Long Lock seulement avec ses deux interrupteurs)`)
	-- Relecture du 14/12 : pastille VIP du HUD (Config/Hud).
	local hud = sharedModule("Config/Hud")
	check(hud.BottomRow.VipText == (if ON then "+15%" else "+10%"), `Config/Hud VipText « {hud.BottomRow.VipText} »`)
	check(fast.Id == 9105 and fast.Price == 99 and fast.DelayFactor == 0.5, "FastOpen : clé, Id, prix et DelayFactor inchangés")
end

---------------------------------------------------------------- 1. VIP
-- Régressions attrapées : +15 % pas appliqué (ou appliqué coupé) ; bonus de vitesse oublié ou donné sans VIP ; +10 s de
-- verrou encore donnés allumé.
section("1 VIP : revenus, tapis, verrou")
MARKET.owns[81] = { [9100] = true }
local vic = join("Vic", newProfile8(), 81)
local nov = join("Nov", newProfile8(), 82)
advance(3)
check(MS.HasPass(vic, "VIP") and not MS.HasPass(nov, "VIP"), "gamepass VIP lu chez Roblox")
check(near(MS.GetIncomeMultiplier(vic), if ON then 1.15 else 1.1), `Vic (VIP) : revenus ×{MS.GetIncomeMultiplier(vic)}`)
check(near(MS.GetIncomeMultiplier(nov), 1), "Nov : revenus ×1")
check(near(TS.GetGainMultiplier(vic, "Treadmill"), if ON then 1.15 else 1), `Vic (VIP) : tapis ×{TS.GetGainMultiplier(vic, "Treadmill")}`)
check(near(TS.GetGainMultiplier(nov, "Treadmill"), 1), "Nov : tapis ×1")
check(ST.GetLockBonus(vic) == (if ON then 0 else 10) and ST.GetLockBonus(nov) == 0, `verrou : Vic +{ST.GetLockBonus(vic)} s`)
-- Les boutiques du faux monde sont comptées : chaque section rend les siennes.
leave(vic)
leave(nov)
advance(2)

---------------------------------------------------------------- 2. ×2 Cash
-- Régressions attrapées : reçu vendu coupé ; fin mal posée (attribut ou profil) ; reçu rejoué qui redonne 30 min ; rachat
-- qui repart de zéro au lieu d'ajouter ; ×2 pas compté (ou compté comme permanent) ; boost qui ne finit pas ; boost payé
-- perdu au retour ou interrupteur coupé.
section("2 ×2 Cash")
do
	local cash = join("Cas", newProfile8(), 91)
	advance(2)
	local t0 = nowSec()
	local d1 = settle(receipt(cash, 9201, "B1412-C1"))
	if ON then
		check(d1 == GRANTED, `reçu : {decisionName(d1)}`)
		check(cash:GetAttribute("CashX2Until") == t0 + 1800, `CashX2Until = maintenant + 1800 ({tostring(cash:GetAttribute("CashX2Until"))} - {t0})`)
		check(dataOf(cash).Boosts.CashX2Until == t0 + 1800, "fin gardée dans le profil (Boosts.CashX2Until)")
		check(near(MS.GetIncomeMultiplier(cash), 2) and near(MS.GetTemporaryIncomeMultiplier(cash), 2), `revenus ×{MS.GetIncomeMultiplier(cash)}, part temporaire ×{MS.GetTemporaryIncomeMultiplier(cash)}`)
		check(near(TS.GetGainMultiplier(cash, "Treadmill"), 1), "×2 Cash : tapis inchangé")
		local d2 = settle(receipt(cash, 9201, "B1412-C1"))
		check(d2 == GRANTED and cash:GetAttribute("CashX2Until") == t0 + 1800, `même reçu rejoué : rien de plus ({tostring(cash:GetAttribute("CashX2Until"))})`)
		local d3 = settle(receipt(cash, 9201, "B1412-C2"))
		check(d3 == GRANTED and cash:GetAttribute("CashX2Until") == t0 + 3600, `rachat : + 1800 s ({tostring(cash:GetAttribute("CashX2Until"))})`)
		check(near(MS.GetIncomeMultiplier(cash), 2), "rachat : toujours ×2 (pas ×4)")
		advance(3700)
		check(near(MS.GetIncomeMultiplier(cash), 1) and near(MS.GetTemporaryIncomeMultiplier(cash), 1), "après la fin : ×1")
	else
		check(d1 == LATER, `coupé : reçu NotProcessedYet ({decisionName(d1)})`)
		check(cash:GetAttribute("CashX2Until") == nil and dataOf(cash).Boosts.CashX2Until == nil, "coupé : ni attribut ni fin dans le profil")
		check(near(MS.GetIncomeMultiplier(cash), 1), "coupé : revenus ×1")
	end
	-- Un boost payé (fin dans le profil) : remis au retour, effet gardé même coupé.
	local data = newProfile8()
	data.Boosts.CashX2Until = nowSec() + 600
	local back = join("Bak", data, 92)
	advance(2)
	check(back:GetAttribute("CashX2Until") == data.Boosts.CashX2Until, "retour avec un boost en cours : CashX2Until remis")
	check(near(MS.GetIncomeMultiplier(back), 2), `retour : revenus ×{MS.GetIncomeMultiplier(back)} (boost payé gardé)`)
	local old = newProfile8()
	old.Boosts.CashX2Until = nowSec() - 5
	local late = join("Lat", old, 93)
	advance(2)
	check(late:GetAttribute("CashX2Until") == nil and dataOf(late).Boosts.CashX2Until == nil and near(MS.GetIncomeMultiplier(late), 1), "retour après la fin : ni attribut, fin effacée, ×1")
	leave(cash)
	leave(back)
	leave(late)
	advance(2)
end

---------------------------------------------------------------- 3. ×2 Speed
-- Régressions attrapées : ×2 Speed appliqué aux revenus au lieu du tapis ; pas cumulé avec le VIP ; vendu coupé.
section("3 ×2 Speed")
do
	MARKET.owns[95] = { [9100] = true }
	-- Niveau du tapis posé à 0 (base des packs de Speed, plus bas).
	local function level0()
		local d = newProfile8()
		d.Upgrades = d.Upgrades or {}
		d.Upgrades.Treadmill = 0
		return d
	end
	local sp = join("Spe", level0(), 94)
	local vs = join("Vsp", level0(), 95)
	advance(3)
	local t0 = nowSec()
	local d1 = settle(receipt(sp, 9202, "B1412-S1"))
	local d2 = settle(receipt(vs, 9202, "B1412-S2"))
	if ON then
		check(d1 == GRANTED and d2 == GRANTED, `reçus : {decisionName(d1)}, {decisionName(d2)}`)
		check(sp:GetAttribute("SpeedX2Until") == t0 + 1800 and sp:GetAttribute("CashX2Until") == nil, `SpeedX2Until = maintenant + 1800 ({tostring(sp:GetAttribute("SpeedX2Until"))} - {t0})`)
		check(near(TS.GetGainMultiplier(sp, "Treadmill"), 2), `tapis ×{TS.GetGainMultiplier(sp, "Treadmill")}`)
		check(near(MS.GetIncomeMultiplier(sp), 1), "×2 Speed : revenus inchangés")
		check(near(TS.GetGainMultiplier(vs, "Treadmill"), 2.3), `VIP + ×2 Speed : tapis ×{TS.GetGainMultiplier(vs, "Treadmill")} (1,15 × 2)`)
		-- Relecture du 14/12 : la base des packs de Speed (gamepasses Speed seuls, ECO-001) ne prend ni le VIP ni ×2 Speed.
		-- Niveau du tapis 0 des deux profils : 6 Speed par seconde (table 2, Config/Economy), pack de 10 min = 3 600.
		local g1, g2 = MS.SpeedPacks.gain(vs), MS.SpeedPacks.gain(sp)
		check(g1 == 6 and g2 == 6, `gain des packs : VIP + ×2 Speed {tostring(g1)}, ×2 Speed seul {tostring(g2)} (attendu 6)`)
		check(Mon.SpeedPackAmount(g1, 10) == 3600, `pack de 10 min avec VIP + ×2 Speed : {Mon.SpeedPackAmount(g1, 10)} (attendu 3600)`)
		advance(1801)
		check(near(TS.GetGainMultiplier(sp, "Treadmill"), 1), "après la fin : tapis ×1")
	else
		check(d1 == LATER and d2 == LATER, `coupé : reçus NotProcessedYet ({decisionName(d1)}, {decisionName(d2)})`)
		check(sp:GetAttribute("SpeedX2Until") == nil and near(TS.GetGainMultiplier(sp, "Treadmill"), 1), "coupé : ni attribut ni effet")
	end
	leave(sp)
	leave(vs)
	advance(2)
end

---------------------------------------------------------------- 4. Lock 10 min
-- Régressions attrapées : argent accepté sans verrou possible (LockFor absent) ; verrou d'une autre durée ; reçu rejoué qui
-- reverrouille ; refus du verrou qui perd l'achat (au lieu d'un don à refaire) ; vendu coupé.
section("4 Lock 10 min")
do
	local lok = join("Lok", newProfile8(), 96)
	local ON = LOCK_OFFERS -- cette section suit LockOffersL901
	advance(2)
	check(PS.GetPlot(lok) ~= nil, "le joueur a une boutique")
	ST.LockFor = nil
	local d0 = settle(receipt(lok, 9203, "B1412-L0"))
	check(d0 == LATER and #B1412_LOCKS == 0, `sans SkillTreeService.LockFor : NotProcessedYet, rien noté ({decisionName(d0)})`)
	check(dataOf(lok).Purchases["B1412-L0"] == nil, "sans LockFor : reçu pas noté")
	ST.LockFor = function(player, seconds)
		table.insert(B1412_LOCKS, { player = player, seconds = seconds })
		return true, `verrou {seconds} s`
	end
	local d1 = settle(receipt(lok, 9203, "B1412-L1"))
	if ON then
		check(d1 == GRANTED, `reçu : {decisionName(d1)}`)
		check(#B1412_LOCKS == 1 and B1412_LOCKS[1].player == lok and B1412_LOCKS[1].seconds == 600, `LockFor(joueur, 600) appelé une fois ({#B1412_LOCKS})`)
		local d2 = settle(receipt(lok, 9203, "B1412-L1"))
		check(d2 == GRANTED and #B1412_LOCKS == 1, "même reçu rejoué : pas de 2e verrou")
		ST.LockFor = function(_player, _seconds)
			return false, "porte introuvable"
		end
		local d3 = settle(receipt(lok, 9203, "B1412-L3"))
		local pending = dataOf(lok).PendingGrants
		check(d3 == GRANTED and pending ~= nil and pending["B1412-L3"] ~= nil and pending["B1412-L3"].Key == "Lock10", `LockFor refuse : reçu noté, don à refaire dans PendingGrants ({decisionName(d3)})`)
	else
		check(d1 == LATER and #B1412_LOCKS == 0, `coupé : NotProcessedYet, aucun verrou ({decisionName(d1)})`)
	end
end

---------------------------------------------------------------- 5. Long Lock (LongLockFactor)
-- Régressions attrapées : Quick Lock (antivol × 0,5) cumulé avec Long Lock ; antivol raccourci perdu coupé.
section("5 FastOpen et l'antivol")
do
	MARKET.owns[97] = { [9105] = true }
	local fast = join("Fas", newProfile8(), 97)
	local plain = join("Pla", newProfile8(), 98)
	advance(3)
	check(MS.HasPass(fast, "FastOpen"), "gamepass FastOpen lu chez Roblox")
	local itemId = Items.List[1].Id
	local a, b = US.GetAntiTheftDelay(fast, itemId), US.GetAntiTheftDelay(plain, itemId)
	check(type(b) == "number" and b > 0, `antivol de {itemId} sans pass : {tostring(b)} s`)
	check(near(a / b, if LONG_LOCK then 1 else 0.5), `avec FastOpen : × {a / b} (attendu {if LONG_LOCK then 1 else 0.5} ; Quick Lock remplacé seulement avec les deux interrupteurs)`)
end

summary(`scénario boutique1412 serveur {PASS}`)

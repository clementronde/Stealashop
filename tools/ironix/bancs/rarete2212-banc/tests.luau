--!nocheck
-- Banc rarete2212 (Cantin 22/12, L-995 point 4 ; Features.RarityDiscoverySpeed) : harnais de stowsave, passe RD_PASS (run.sh).
-- StoreHeistService bouchonné : OriginOf lit ORIGINS[StoreId] ; tout le reste (rangement, Index, Speed, profil, sauvegarde) est le
-- vrai code. Attentes en littéraux : montants de Cantin, objets du catalogue v3.
local ON = RD_PASS ~= "off"
ORIGINS = {
	Z1 = { 1 }, Z2 = { 2 }, Z3 = { 3 }, Z4 = { 4 }, Z5 = { 5 }, Z6 = { 6 },
	Tour = { 3, true }, -- rayon d'événement (Fortune Tower)
	Truck_7 = { 2 }, -- colis du camion, même si le magasin existait encore
}
SOURCES["stub/StoreHeistService"] = [==[
local S = { Priority = 1 }
function S.OriginOf(storeId)
	local o = ORIGINS[storeId]
	if o == nil then
		return nil, true
	end
	return o[1], o[2] == true
end
return S
]==]
moduleScript(SERVICES, "StoreHeistService", "stub/StoreHeistService")
advance(1000)
moduleScript(SERVICES, "KeepPurchases", "stub/KeepPurchases") -- extrait du vrai AdminService (run.sh)
startServer()
local Stats = serverModule("StatsService")
local Unbox = serverModule("UnboxService")
local Index = serverModule("IndexService")
local Live = sharedModule("LiveFeatures")

section(`0 config (passe {RD_PASS})`)
check(Live.On("RarityDiscoverySpeed") == ON, "interrupteur dans l'état de la passe")

local function fresh()
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	return data
end
local function speed(p) return dataOf(p).Stats.Speed end
local function finds(p) return dataOf(p).RarityFinds end
local function bonuses(p) return notifies(p, "NEW RARITY!") end
-- Du couloir à sa boutique (zone safe) avec un objet du magasin `store` : Speed gagnée. `by` : UserId de celui qui
-- l'a pris sur le rayon (p par défaut ; false : champ absent).
local function bring(p, store, itemId, rarity, by)
	moveTo(p, CORRIDOR)
	advance(0.05)
	local before = speed(p)
	CarryService.Give(p, { Kind = "NPCItem", ItemId = itemId, Rarity = rarity, Zone = 1, StoreId = store, SlotId = store .. "/01", Weight = 10, TakenBy = if by == nil then p.UserId elseif by == false then nil else by })
	advance(0.3)
	moveTo(p, refsOfShop(shopOf(p)).center)
	advance(0.6)
	flush()
	return speed(p) - before
end
local function gain(p, store, itemId, rarity, voulu, quoi, by)
	local items = countKeys(dataOf(p).Items)
	local vu = bring(p, store, itemId, rarity, by)
	check(countKeys(dataOf(p).Items) == items + 1, `{quoi} : objet rangé`)
	voulu = if ON then voulu else 0
	check(vu == voulu, `{quoi} : +{voulu} de Speed (vu +{vu})`)
end
-- Six boutiques : la partie d'avant laisse sa place ; coupé, aucun champ ni message pour personne.
local function goodbye(...)
	for _, p in { ... } do
		check(ON or (finds(p) == nil and #bonuses(p) == 0), `{p.Name}, coupé : aucun champ, aucun message`)
		leave(p)
	end
	advance(1)
end
local function newcomer(name, id, data)
	local p = join(name, data or fresh(), id)
	advance(1.5)
	return p
end

section("1 une fois par couple (zone, rareté)")
local ana = newcomer("Ana", 801)
gain(ana, "Z1", "Z1_ChocolatDeDubai", "Common", 150, "premier Commun de la zone 1")
local first = bonuses(ana)
if ON then
	check(#first == 1 and first[1].args[1] == "NEW RARITY! +150 Speed" and first[1].args[2] == "Success", "message « NEW RARITY! +150 Speed », vert")
end
gain(ana, "Z1", "Z1_BoissonSigma", "Common", 0, "autre Commun de la zone 1")
gain(ana, "Z1", "Z1_ChocolatDeDubai", "Common", 0, "le même objet encore")
gain(ana, "Z1", "Z2_OursGelifieGeant", "Uncommon", 150, "premier Peu commun de la zone 1")
gain(ana, "Z2", "Z2_ChapeauDePirate", "Common", 15000, "premier Commun de la zone 2")
gain(ana, "Z2", "Z2_Boussole", "Common", 0, "deuxième Commun de la zone 2")
gain(ana, "Z2", "Z2_CoffreAuTresor", "Rare", 15000, "premier Rare de la zone 2")
gain(ana, "Z3", "Z3_ChatQuiTourne", "Common", 300000, "premier Commun de la zone 3")
gain(ana, "Z4", "Z4_LunettesDeStar", "Common", 3000000, "zone 4")
gain(ana, "Z5", "Z5_TableauPixelArt", "Uncommon", 250000000, "zone 5")
gain(ana, "Z6", "Z6_LingotGeant", "Rare", 6000000000, "zone 6")
check(speed(ana) == (if ON then 6253330300 else 0), `Speed totale 6 253 330 300 (vu {speed(ana)})`)
check(#bonuses(ana) == (if ON then 8 else 0), `un message par prime (vu {#bonuses(ana)})`)

section("2 colis « zone suivante » et Secret : la zone du magasin")
local bea = newcomer("Bea", 802)
gain(bea, "Z1", "Z2_CoffreAuTresor", "Rare", 150, "Rare de la zone 2 sorti d'un magasin de zone 1")
gain(bea, "Z2", "Z2_CoeurMaudit", "Rare", 15000, "le Rare de la zone 2 reste à gagner dans la zone 2")
gain(bea, "Z6", "Secret_ToilettesEnOr", "Secret", 6000000000, "Secret d'un magasin de zone 6")

section("3 toute autre provenance : ni prime, ni couple pris")
local cleo = newcomer("Cleo", 803)
gain(cleo, "Truck_7", "Z2_ChapeauDePirate", "Common", 0, "camion")
gain(cleo, "Tour", "Z3_ChatQuiTourne", "Common", 0, "rayon d'événement")
gain(cleo, "ItemRain", "Z1_ChocolatDeDubai", "Common", 0, "pluie, magasin inconnu")
local before = speed(cleo)
check(Unbox.GiveItem(cleo, "Standard", 1) ~= nil, "cadeau GiveItem reçu")
check(Unbox.GiveBoxRarityItem(cleo, "Common", 1) ~= nil, "cadeau GiveBoxRarityItem reçu (admin, récompenses, caisse Robux)")
Index.Discover(cleo, "Z3_Hoverboard") -- don du tuto ; même appel pour un objet volé à un joueur
Index.Discover(cleo, "Z1_ChipsMystere")
check(speed(cleo) == before and #bonuses(cleo) == 0, "aucune Speed ni message")
check(if ON then type(finds(cleo)) == "table" and next(finds(cleo)) == nil else finds(cleo) == nil, "aucun couple pris")
gain(cleo, "Z1", "Z1_BoissonSigma", "Common", 150, "Commun de la zone 1 volé ensuite")
gain(cleo, "Z2", "Z2_CoffreAuTresor", "Rare", 15000, "Rare de la zone 2 volé après le Hoverboard")
gain(cleo, "Z3", "Z3_CasqueOreillesDeChat", "Common", 300000, "Commun de la zone 3 volé ensuite")

goodbye(ana, bea, cleo)

section("4 profil d'avant la règle : rien de rétroactif")
local old = fresh()
old.Index = { Z1_ChocolatDeDubai = 5, Z2_CoffreAuTresor = 6, Secret_ToilettesEnOr = 7 }
local dan = newcomer("Dan", 804, old)
check(speed(dan) == 0 and #bonuses(dan) == 0, "rien au chargement")
gain(dan, "Z1", "Z1_BoissonSigma", "Common", 0, "Commun de la zone 1 déjà dans l'Index")
gain(dan, "Z2", "Z2_CoeurMaudit", "Rare", 0, "Rare de la zone 2 déjà dans l'Index")
gain(dan, "Z6", "Secret_ToilettesEnOr", "Secret", 0, "Secret déjà dans l'Index")
gain(dan, "Z2", "Z2_ChapeauDePirate", "Common", 15000, "Commun de la zone 2, jamais eu")
gain(dan, "Z1", "Z2_OursGelifieGeant", "Uncommon", 150, "Peu commun de la zone 1, jamais eu")

section("5 inventaire plein : rien, et la prime reste à gagner")
local full = fresh()
for i = 1, 30 do
	addItem(full, `plein-{i}`, "Z2_Boussole", nil, 2, 500)
end
full.Index = { Z2_Boussole = 5 }
local eve = newcomer("Eve", 805, full)
check(bring(eve, "Z1", "Z1_ChocolatDeDubai", "Common") == 0 and countKeys(dataOf(eve).Items) == 30, "objet pas rangé, 0 Speed")
check(#bonuses(eve) == 0 and (finds(eve) or {})["1:Common"] == nil, "ni message ni couple")
dataOf(eve).Items["plein-1"] = nil
gain(eve, "Z1", "Z1_ChocolatDeDubai", "Common", 150, "place faite, premier Commun")

section("6 déconnexion juste après, puis retour")
local fay = newcomer("Fay", 806)
gain(fay, "Z1", "Z1_ChocolatDeDubai", "Common", 150, "premier Commun")
advance(0.3)
local saved = SAVED.Player_806
check(saved ~= nil and countKeys(saved.Items) == 1 and saved.Stats.Speed == (if ON then 150 else 0), "sauvegarde immédiate : l'objet et la Speed ensemble")
check(saved ~= nil and (saved.RarityFinds or {})["1:Common"] == (if ON then true else nil), "et le couple avec eux")
leave(fay)
advance(1)
saved = SAVED.Player_806
check(saved.Stats.Speed == (if ON then 150 else 0), "Speed gardée au départ")
local fay2 = newcomer("Fay", 806, saved)
gain(fay2, "Z1", "Z1_BoissonSigma", "Common", 0, "au retour, deuxième Commun")
gain(fay2, "Z1", "Z2_OursGelifieGeant", "Uncommon", 150, "au retour, premier Peu commun")

goodbye(dan, eve, fay2)

section("7 trail : base versée, message du HUD")
local gus = newcomer("Gus", 807)
local trail = Stats.GetTrailMultiplier
Stats.GetTrailMultiplier = function() return 4 end
gain(gus, "Z2", "Z2_ChapeauDePirate", "Common", 15000, "trail ×4 : Speed de base")
Stats.GetTrailMultiplier = trail
if ON then
	check(#notifies(gus, "NEW RARITY! +60K Speed") == 1, "message « +60K Speed »")
end

section("8 profil illisible, Speed refusée")
local bad = fresh()
bad.RarityFinds = "abîmé"
local hal = newcomer("Hal", 808, bad)
gain(hal, "Z1", "Z1_ChocolatDeDubai", "Common", 0, "RarityFinds illisible")
check(finds(hal) == "abîmé", "champ laissé tel quel")
local ian = newcomer("Ian", 809)
local add = Stats.AddSpeed
Stats.AddSpeed = function() return nil end
gain(ian, "Z1", "Z1_ChocolatDeDubai", "Common", 0, "StatsService refuse")
Stats.AddSpeed = add
gain(ian, "Z1", "Z1_BoissonSigma", "Common", 150, "la prime refusée reste due")

goodbye(gus, ian)

section("9 éteindre puis rallumer")
if ON then
	local jo = newcomer("Jo", 810)
	gain(jo, "Z1", "Z1_ChocolatDeDubai", "Common", 150, "allumé")
	local on = Live.On
	Live.On = function(name) return name ~= "RarityDiscoverySpeed" and on(name) end
	gain(jo, "Z1", "Z1_BoissonSigma", "Common", 0, "éteint, Commun déjà payé")
	gain(jo, "Z2", "Z2_ChapeauDePirate", "Common", 0, "éteint, premier Commun de la zone 2")
	check(finds(jo)["2:Common"] == nil and countKeys(finds(jo)) == 1, "éteint : rien d'écrit")
	Live.On = on
	gain(jo, "Z1", "Z1_Canette67", "Common", 0, "rallumé : jamais payé deux fois")
	-- Profil chargé éteint, puis allumé en cours de séance : l'Index sert de départ, sans la prime de ce qu'il contient.
	Live.On = function(name) return name ~= "RarityDiscoverySpeed" and on(name) end
	local kim = newcomer("Kim", 811)
	gain(kim, "Z1", "Z1_ChocolatDeDubai", "Common", 0, "éteint, premier Commun")
	check(finds(kim) == nil, "éteint : le champ n'existe pas")
	Live.On = on
	gain(kim, "Z1", "Z1_BoissonSigma", "Common", 0, "allumé en cours de séance : le Commun de l'Index n'est pas payé")
	gain(kim, "Z1", "Z2_OursGelifieGeant", "Uncommon", 150, "allumé en cours de séance : une nouvelle rareté, oui")
end

section("10 seulement pour celui qui a pris l'objet sur le rayon")
local lea = newcomer("Lea", 812)
gain(lea, "Z6", "Z6_LingotGeant", "Rare", 0, "objet de zone 6 pris par un ami, ramassé et rangé par Lea", 899)
gain(lea, "Z2", "Z2_ChapeauDePirate", "Common", 0, "payload sans preneur", false)
check(#bonuses(lea) == 0 and next(finds(lea) or {}) == nil, "ni message ni couple pris")
check(dataOf(lea).BestHeistZone == 6, `record de zone : le porteur, comme avant (lu {dataOf(lea).BestHeistZone})`)
gain(lea, "Z6", "Z6_LingotGeant", "Rare", 6000000000, "son propre vol en zone 6, ensuite")
gain(lea, "Z2", "Z2_Boussole", "Common", 15000, "son propre Commun de la zone 2, ensuite")

goodbye(lea)
if ON then
	leave(hal) -- des sections 8 et 9 : la place pour la suite
	for _, p in Players:GetPlayers() do
		leave(p)
	end
	advance(1)
end

section("11 objet exclusif de la caisse Robux : aucun couple pris")
local DISCO = "Exclusive_DiscoBall"
local function owner()
	local data = fresh()
	addItem(data, "disco", DISCO, nil, 5, 500)
	addItem(data, "juke", "Exclusive_NeonJukebox", nil, 5, 500)
	return data
end
local moe = newcomer("Moe", 813, owner())
check(dataOf(moe).Index[DISCO] ~= nil, "le Disco Ball possédé entre dans l'Index au chargement")
gain(moe, "Z4", "Z4_GuitareNeon", "Epic", 3000000, "profil sans RarityFinds avec un Disco Ball : premier Épique de la zone 4")
gain(moe, "Z6", "Secret_ToilettesEnOr", "Secret", 6000000000, "et premier Secret de la zone 6, malgré le Neon Jukebox")
-- RESET : profil neuf, achats gardés par le vrai AdminService.keepPurchases (run.sh en extrait le texte).
local reset = serverModule("DataService").NewData()
reset.Tutorial = { Step = 13, Done = true }
serverModule("KeepPurchases")(dataOf(moe), reset)
leave(moe)
advance(1)
SAVED.Player_813 = nil -- le faux ProfileStore garde le dernier profil : remplacé par le neuf
local moe2 = newcomer("Moe", 813, reset)
check(countKeys(dataOf(moe2).Items) == 2 and dataOf(moe2).Items.disco ~= nil, `après RESET : ses deux objets exclusifs, rien d'autre (lu {countKeys(dataOf(moe2).Items)})`)
gain(moe2, "Z4", "Z4_GuitareNeon", "Epic", 3000000, "après RESET : premier Épique de la zone 4")
goodbye(moe2)

section("12 vrai achat de l'Exclusive Crate")
local nia = newcomer("Nia", 814)
local function crate()
	local pack = sharedModule("Config/Monetization").Crate.Packs[1]
	local entry = receipt(nia, pack.Id, "RD-1")
	for _ = 1, 100 do
		if entry.done then
			break
		end
		advance(0.1)
	end
	return tostring(if type(entry.decision) == "string" then entry.decision else entry.decision and entry.decision.Name)
end
local decision = crate()
local bought = nil
for _, entry in dataOf(nia).Items do
	bought = entry.Id
end
check(decision == "PurchaseGranted" and bought ~= nil and string.sub(bought, 1, 10) == "Exclusive_", `reçu accordé, objet exclusif reçu (lu {decision}, {bought})`)
check(speed(nia) == 0 and #bonuses(nia) == 0 and next(finds(nia) or {}) == nil, "ni Speed, ni message, ni couple")
leave(nia)
advance(1)
local bill = SAVED.Player_814
bill.RarityFinds = nil -- acheté avant la règle : couples refaits depuis l'Index au retour
nia = newcomer("Nia", 814, bill)
check(dataOf(nia).Index[bought] ~= nil and next(finds(nia) or {}) == nil, "au retour : dans l'Index, aucun couple pris")
gain(nia, "Z4", "Z4_MontreDiamant", "Epic", 3000000, "premier Épique de la zone 4")
goodbye(nia)

section("13 objets hors tirage reçus en cadeau (Hoverboard, Galaxy Projector)")
local gifted = fresh()
gifted.Index = { Z3_Hoverboard = 5, Z3_ProjecteurGalaxie = 6 }
local oz = newcomer("Oz", 815, gifted)
gain(oz, "Z2", "Z2_CoffreAuTresor", "Rare", 15000, "Rare de la zone 2, encore à gagner")
gain(oz, "Z3", "Z3_SushiNinja", "Rare", 300000, "Rare de la zone 3, encore à gagner")
goodbye(oz)

section("14 serveur neuf, ancien, puis neuf")
local quin = newcomer("Quin", 817)
gain(quin, "Z1", "Z1_ChocolatDeDubai", "Common", 150, "neuf : premier Commun")
leave(quin)
advance(1)
local realOn = Live.On
Live.On = function(name) return name ~= "RarityDiscoverySpeed" and realOn(name) end -- l'ancien code ne lit ni n'écrit RarityFinds
quin = newcomer("Quin", 817, SAVED.Player_817)
gain(quin, "Z1", "Z1_BoissonSigma", "Common", 0, "ancien : Commun de la zone 1")
gain(quin, "Z2", "Z2_ChapeauDePirate", "Common", 0, "ancien : premier Commun de la zone 2")
leave(quin)
advance(1)
Live.On = realOn
quin = newcomer("Quin", 817, SAVED.Player_817)
gain(quin, "Z1", "Z1_Canette67", "Common", 0, "neuf : jamais payé deux fois")
gain(quin, "Z2", "Z2_Boussole", "Common", 15000, "neuf : la prime de la zone 2, une fois")
gain(quin, "Z2", "Z2_ChapeauDePirate", "Common", 0, "neuf : et pas deux")

section("15 coupé à chaud par un admin (Config/LiveFeatures.Hot)")
local NAME = "RarityDiscoverySpeed"
local env = {
	side = "server", settings = sharedModule("Config/LiveFeatures"), isDev = function() return true end, clock = now,
	wait = function() end, spawn = function() end, delay = function() end, print = function() end, warn = function() end,
}
local live = Live.new({ [NAME] = ON, [NAME .. "Dev"] = ON }, env)
live.SetAdminRule(function() return true end)
Live.On = function(name) return if name == NAME then live.On(name) else realOn(name) end
local okX, whyX = live.SetAdmin(quin, NAME, false)
local okDev, whyDev = live.SetAdmin(quin, NAME .. "Dev", false)
check(okX and okDev, `« /feature {NAME} off » accepté sur ce serveur ({whyX} {whyDev})`)
gain(quin, "Z3", "Z3_ChatQuiTourne", "Common", 0, "coupé en cours de séance : premier Commun de la zone 3")
if ON then
	live.SetAdmin(quin, NAME, nil)
	gain(quin, "Z3", "Z3_CasqueOreillesDeChat", "Common", 300000, "rendu : payé au suivant")
end
Live.On = realOn

summary(`banc rarete2212 ({RD_PASS})`)

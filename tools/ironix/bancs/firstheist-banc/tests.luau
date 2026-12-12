--!nocheck
-- Banc firstheist (Cantin, 12/12), partie RewardService / UnboxService. SCENARIO (posé par rewards.sh) : on, off.
--   FirstHeistZone : premier objet de magasin PNJ rangé par zone, une fois par profil ; exclusions ; reconnexion ;
--   renaissance (simulée comme RebirthService.commit : objets, outils et compteur ; FirstHeists et Lifetime gardés) ;
--   anciens profils (Old, zones prouvées à -1) ; braquages faits pendant une coupure ; coupé : rien.

-- StoreHeistService bouchonné : OriginOf lit ORIGINS[StoreId] = { zone, event }.
ORIGINS = {}
SOURCES["stub/StoreHeistService"] = [==[
local S = { Priority = 1 }
function S.OriginOf(storeId)
	local o = ORIGINS[storeId]
	if o == nil then
		return nil, true
	end
	return o.zone, o.event == true
end
return S
]==]
moduleScript(SERVICES, "StoreHeistService", "stub/StoreHeistService")

-- TelemetryService du banc (celui de setup53) + GetPlaySeconds : PLAY[UserId] (temps de jeu cumulé que le test impose).
PLAY = {}
SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = { Priority = 210 }
function TelemetryService.LogEconomy(player, kind, amount, sku, fields)
	table.insert(TELEMETRY, { player = player, kind = kind, amount = amount, sku = sku, t = os.clock(), cash = player:GetAttribute("Cash") })
	return true
end
function TelemetryService.LogEvent(player, key, fields, value)
	table.insert(EVENTS, { player = player, key = key, fields = fields or {}, value = value, t = os.clock() })
	return true
end
function TelemetryService.GetPlaySeconds(player)
	return PLAY[player.UserId] or 0
end
return TelemetryService
]==]

advance(1000)
startServer()
days(10)
local Features = sharedModule("Config/Features")
local TelemetryConfig = sharedModule("Config/Telemetry")
local UnboxService = serverModule("UnboxService")
local ON = SCENARIO == "on"

for z = 1, 6 do
	ORIGINS[`STORE_Z{z}`] = { zone = z }
end
ORIGINS.EVT_6 = { zone = 6, event = true }

local function itemOfZone(z)
	for _, item in Items.List do
		if item.Zone == z and not item.TutorialOnly and not item.OutOfDraw then
			return item
		end
	end
	error(`aucun objet en zone {z}`)
end

-- Profil neuf, tuto fini, aucun braquage ni temps de jeu.
local function freshProfile()
	local data = newProfile8()
	data.Tutorial = { Step = 13, Done = true }
	data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	return data
end

-- Un objet sorti d'un colis (NPCItem, StoreId, zone du payload), porté du couloir à la zone safe ; renvoie l'entrée rangée.
local function bringItem(p, storeId, zone, itemZone)
	local def = itemOfZone(itemZone or zone)
	moveTo(p, CORRIDOR)
	advance(0.05)
	local before = itemKeys(p)
	CarryService.Give(p, { Kind = "NPCItem", ItemId = def.Id, Rarity = def.Rarity, Zone = zone, StoreId = storeId, SlotId = storeId .. "/01", Weight = 10 })
	advance(0.3)
	moveTo(p, refsOfShop(shopOf(p)).center)
	advance(0.6)
	flush()
	advance(0.1)
	local new = giftsSince(p, before)
	return new[1] and new[1].entry
end

-- Par UserId : un joueur qui revient est un autre objet Player.
local function firsts(p)
	local out = {}
	for _, e in EVENTS do
		if e.key == "FirstHeistZone" and e.player.UserId == p.UserId then
			table.insert(out, e)
		end
	end
	return out
end
local function lastFirst(p)
	local list = firsts(p)
	return list[#list]
end
local function text(e)
	if e == nil then
		return "aucun"
	end
	return `{table.concat(e.fields, " | ")} = {tostring(e.value)}`
end
local function track(p)
	return dataOf(p).FirstHeists
end

section("config")
check(TelemetryConfig.Events.FirstHeistZone == "FirstHeistZone" and TelemetryConfig.Events.ToolBought == "ToolBought", "Config/Telemetry : FirstHeistZone et ToolBought")
check(Features.FirstHeistEventDev == true and Features.ToolBoughtEventDev == true, "variantes Dev allumées")
check((Features.FirstHeistEvent == true) == ON, `interrupteur FirstHeistEvent ({SCENARIO})`)

if ON then
	section("profil neuf : premier braquage d'une zone, une seule fois")
	local ana = join("Ana", freshProfile(), 601)
	advance(1.5)
	local t = track(ana)
	check(type(t) == "table" and t.Old == false and t.Since == 0 and t.Heists == 0 and next(t.Zones) == nil, "suivi ouvert au chargement : New, rien")
	PLAY[601] = 120
	local entry = bringItem(ana, "STORE_Z3", 3)
	check(entry and entry.AntiTheft == true, "objet rangé sous antivol")
	local e = lastFirst(ana)
	check(#firsts(ana) == 1 and e.value == 120 and e.fields[1] == "Zone - 3" and e.fields[2] == "Rebirths - 0" and e.fields[3] == "Origin - New", `zone 3, 120 s, New ({text(e)})`)
	check(track(ana).Zones["3"] == 120 and track(ana).Heists == 1, "noté dans le profil (120 s), compteur suivi à 1")
	PLAY[601] = 300
	bringItem(ana, "STORE_Z3", 3)
	check(#firsts(ana) == 1 and track(ana).Zones["3"] == 120, "2e braquage de la zone 3 : rien de plus")
	check(#eventsOf(ana, "HeistSecured") == 2, "HeistSecured envoyé à chaque braquage, comme avant")

	section("exclusions : camion, fourgon, Fortune Tower, pluie, rayon d'événement, magasin inconnu, cadeau")
	bringItem(ana, "Truck_7", 6)
	bringItem(ana, "Truck_ArmoredVan_1_601", 5)
	bringItem(ana, "Truck_Fortune_1", 4)
	bringItem(ana, "Truck_ItemRain", 2)
	bringItem(ana, "EVT_6", 6)
	bringItem(ana, "STORE_UNKNOWN", 1)
	check(#firsts(ana) == 1, `aucun FirstHeistZone ({#firsts(ana)})`)
	check(track(ana).Zones["6"] == nil and track(ana).Zones["1"] == nil and track(ana).Heists == dataOf(ana).Lifetime.Heists, "rien de noté, compteur suivi tenu à jour (pas d'écart)")
	local okGift = pcall(UnboxService.GiveItem, ana, "Standard", 5)
	check(okGift and #firsts(ana) == 1 and track(ana).Zones["5"] == nil, "objet offert (UnboxService.GiveItem, comme un cadeau) : rien")
	PLAY[601] = 400
	bringItem(ana, "STORE_Z2", 4, 2) -- étiquette 4 sur un magasin de zone 2 : la zone du magasin
	e = lastFirst(ana)
	check(#firsts(ana) == 2 and e.fields[1] == "Zone - 2" and e.value == 400, `zone du magasin d'origine ({text(e)})`)

	section("reconnexion")
	leave(ana)
	advance(2)
	ana = join("Ana", nil, 601)
	advance(1.5)
	PLAY[601] = 500
	bringItem(ana, "STORE_Z3", 3)
	bringItem(ana, "STORE_Z2", 2)
	check(#firsts(ana) == 2 and track(ana).Old == false, "zones 3 et 2 déjà notées : rien après reconnexion, toujours New")
	bringItem(ana, "STORE_Z5", 5)
	e = lastFirst(ana)
	check(#firsts(ana) == 3 and e.fields[1] == "Zone - 5" and e.value == 500 and e.fields[3] == "Origin - New", `nouvelle zone après reconnexion ({text(e)})`)

	section("renaissance (comme RebirthService.commit : objets, outils, compteur ; Lifetime et FirstHeists gardés)")
	local d = dataOf(ana)
	table.clear(d.Items)
	table.clear(d.Display)
	d.Rebirths = 1
	PLAY[601] = 900
	bringItem(ana, "STORE_Z3", 3)
	bringItem(ana, "STORE_Z5", 5)
	check(#firsts(ana) == 3, "zones déjà braquées avant la renaissance : rien")
	bringItem(ana, "STORE_Z1", 1)
	e = lastFirst(ana)
	check(#firsts(ana) == 4 and e.fields[1] == "Zone - 1" and e.fields[2] == "Rebirths - 1" and e.fields[3] == "Origin - New" and e.value == 900, `nouvelle zone après la renaissance ({text(e)})`)
	leave(ana)

	section("ancien profil : déjà des braquages")
	local old = freshProfile()
	old.Lifetime = { Heists = 12, Steals = 0, Defenses = 0, PlaySeconds = 7200 }
	old.BestHeistZone = 2
	old.Items.at4 = { Id = itemOfZone(4).Id, Source = "NPC", At = 0, Zone = 4, AntiTheft = true }
	old.Items.gift6 = { Id = itemOfZone(6).Id, Source = "NPC", At = 0, Zone = 6 } -- cadeau sans antivol : pas une preuve
	PLAY[602] = 7200
	local bob = join("Bob", old, 602)
	advance(1.5)
	t = track(bob)
	check(t and t.Old == true and t.Since == 7200 and t.Heists == 12, `Old, depuis 7200 s, 12 braquages ({t and tostring(t.Old)}, {t and t.Since})`)
	check(t and t.Zones["2"] == -1 and t.Zones["4"] == -1 and t.Zones["6"] == nil, "zones prouvées (record 2, objet sous antivol 4) à -1, cadeau ignoré")
	PLAY[602] = 7300
	bringItem(bob, "STORE_Z2", 2)
	bringItem(bob, "STORE_Z4", 4)
	check(#firsts(bob) == 0, "zones prouvées : rien envoyé")
	bringItem(bob, "STORE_Z5", 5)
	e = lastFirst(bob)
	check(#firsts(bob) == 1 and e.fields[1] == "Zone - 5" and e.fields[3] == "Origin - Old" and e.value == 7300, `autre zone : Origin - Old ({text(e)})`)
	leave(bob)

	section("du temps de jeu mais aucun braquage : New")
	local played = freshProfile()
	played.Lifetime.PlaySeconds = 5000
	PLAY[603] = 5000
	local cy = join("Cy", played, 603)
	advance(1.5)
	check(track(cy).Old == false and track(cy).Since == 5000, "New, depuis 5000 s")
	PLAY[603] = 5100
	bringItem(cy, "STORE_Z1", 1)
	e = lastFirst(cy)
	check(e and e.fields[3] == "Origin - New" and e.value == 5100, `Origin - New ({text(e)})`)
	leave(cy)

	section("braquages faits pendant une coupure du suivi")
	local gap = freshProfile()
	gap.Lifetime = { Heists = 5, Steals = 0, Defenses = 0, PlaySeconds = 3000 }
	gap.FirstHeists = { Old = false, Since = 0, Heists = 2, Zones = { ["1"] = 50 } }
	gap.Items.at2 = { Id = itemOfZone(2).Id, Source = "NPC", At = 0, Zone = 2, AntiTheft = true }
	PLAY[604] = 3000
	local dee = join("Dee", gap, 604)
	advance(1.5)
	t = track(dee)
	check(t.Old == true and t.Since == 3000 and t.Heists == 5 and t.Zones["1"] == 50 and t.Zones["2"] == -1, "écart 2 → 5 : Old, zone 1 gardée, zone 2 prouvée à -1")
	bringItem(dee, "STORE_Z2", 2)
	bringItem(dee, "STORE_Z1", 1)
	check(#firsts(dee) == 0, "zones 1 et 2 : rien")
	bringItem(dee, "STORE_Z3", 3)
	check(#firsts(dee) == 1 and lastFirst(dee).fields[3] == "Origin - Old", `zone 3 : Old ({text(lastFirst(dee))})`)
	leave(dee)
else -- off
	section("coupé : rien d'écrit ni d'envoyé")
	local ana = join("Ana", freshProfile(), 611)
	advance(1.5)
	PLAY[611] = 120
	bringItem(ana, "STORE_Z3", 3)
	bringItem(ana, "STORE_Z4", 4)
	advance(5)
	check(dataOf(ana).FirstHeists == nil, "aucun champ FirstHeists")
	check(#firsts(ana) == 0, "aucun FirstHeistZone")
	check(#eventsOf(ana, "HeistSecured") == 2, "HeistSecured comme avant")
	local old = freshProfile()
	old.Lifetime.Heists = 4
	local bob = join("Bob", old, 612)
	advance(3)
	check(dataOf(bob).FirstHeists == nil, "ancien profil : rien non plus")
end

summary(`scénario firstheist-rewards-{SCENARIO}`)

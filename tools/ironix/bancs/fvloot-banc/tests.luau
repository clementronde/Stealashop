--!nocheck
-- Banc fvloot (Cantin, 14/12 ; Features.FortuneVaultLootMix) : voir run.sh. Vrais FortuneTowerService et StoreHeistService sur
-- le faux Roblox du banc a202. FV_PASS = "on" : interrupteur allumé ; "off" : coupé, comme avant. Attentes en littéraux.
local ON = FV_PASS == "on"
local CASSES = FV_CASSES or 40

moduleScript(SERVICES, "FortuneTowerService", "server/Services/FortuneTowerService.luau")
local spot = make("Part", { Name = "FVSpot", Anchored = true, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(300, 0, 0), CanCollide = false, CanQuery = false, Transparency = 1 }, MAP)
addTag(spot, "FortuneVaultSpawn")
startAll(true)
local Features = sharedModule("Config/Features")
local FT = sharedModule("Config/FortuneTower")
local Fortune = serverModule("FortuneTowerService")
local P = {}
for i = 1, 6 do
	P[i] = player("P" .. i, Vector3.new(288 + 4 * i, 3, -25))
end
flush()

local ORDER = { Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5, Mythic = 6, Secret = 7, Divine = 8 }

section("0. Réglages (" .. FV_PASS .. ")")
check(Features.FortuneVaultLootMix == ON and Features.FortuneVaultLootMixDev == ON, "0a FortuneVaultLootMix et …Dev = " .. tostring(ON))
local mix = FT.LootMix or {}
check(#mix == 6 and mix[1] == "Secret" and mix[2] == "Secret" and mix[3] == "Legendary" and mix[4] == "Legendary" and mix[5] == "Epic" and mix[6] == "Epic", "0b LootMix = 2 Secrets, 2 Légendaires, 2 Épiques")
check(FT.LootCount == 6, "0c 6 caisses par casse (inchangé)")
check(FT.SizeOdds.Huge == 80 and FT.SizeOdds.Colossal == 20, "0d tailles Huge 80 / Colossal 20 (inchangées)")
check(FT.MaxHP == 2700000000 and FT.Lifetime == 180, "0e PV 2,7 milliards, vie 180 s (inchangés)")
for _, r in Rarities.List do
	check(ORDER[r.Id] == r.Order, "0f ordre des raretés : " .. r.Id .. " = " .. tostring(ORDER[r.Id]))
end

-- Colis (ShelfBox) et objets sortis (ShelfItem) dont le SlotId commence par `prefix`, rangés par SlotId.
local function tagged(tag, prefix)
	local list = {}
	for _, m in CollectionService:GetTagged(tag) do
		local id = m:GetAttribute("SlotId")
		if type(id) == "string" and string.sub(id, 1, #prefix) == prefix and not isDestroyed(m) and m.Parent ~= nil then
			table.insert(list, m)
		end
	end
	table.sort(list, function(a, b)
		return a:GetAttribute("SlotId") < b:GetAttribute("SlotId")
	end)
	return list
end
-- Ouvre les colis `boxes` (un joueur chacun), attend les objets ; renvoie { [SlotId] = rareté de l'objet }, et la chance
-- montrée sur chaque colis (attribut ShelfLuck).
local function openAll(boxes, prefix)
	for i, b in boxes do
		local pos = b:GetPivot().Position
		moveTo(P[i], Vector3.new(pos.X, 3, pos.Z - 3), Vector3.new(0, 0, 1))
	end
	flush()
	local shown = {}
	for i, b in boxes do
		fireOpen(P[i], b:GetAttribute("SlotId"))
		shown[i] = b:GetAttribute("ShelfLuck")
	end
	waitFor(function()
		return #tagged("ShelfItem", prefix) >= #boxes
	end, 60)
	local items = {}
	for _, it in tagged("ShelfItem", prefix) do
		items[it:GetAttribute("SlotId")] = it:GetAttribute("Rarity")
	end
	return items, shown
end

-- Chance d'un événement live de ×n, comme la pose EventService : LiveEventShelfLuck, et depuis Luck P3 (Cantin 18/12 : les
-- sources s'additionnent, chacune à part) LiveEventOwnShelfLuck, le seul lu par OpenLuck.P3Event. nil : aucun événement.
local function eventLuck(n)
	Workspace:SetAttribute("LiveEventShelfLuck", n)
	Workspace:SetAttribute("LiveEventOwnShelfLuck", n)
end

local function casse(luck)
	eventLuck(if luck > 1 then luck else nil)
	local okS = Fortune.Force("Spawn")
	flush()
	local okO, msg = Fortune.Force("Open")
	flush()
	local number = okS and okO and tonumber(string.match(msg, "%d+")) or nil
	if number == nil then
		return nil
	end
	local prefix = "Truck_Fortune_" .. number .. "/"
	local boxes = tagged("ShelfBox", prefix)
	local boxRarity = {}
	for _, b in boxes do
		boxRarity[b:GetAttribute("SlotId")] = b:GetAttribute("BoxRarity")
	end
	local items, shown = openAll(boxes, prefix)
	return { Boxes = boxes, BoxRarity = boxRarity, Items = items, Shown = shown }
end

local function count(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end
local function line(label, tally, total)
	local parts = {}
	for _, id in { "Epic", "Legendary", "Mythic", "Secret", "Divine" } do
		if (tally[id] or 0) > 0 then
			table.insert(parts, `{id} {tally[id]}`)
		end
	end
	print(`  {label} ({total}) : {table.concat(parts, ", ")}`)
end

for _, luck in { 1, 30 } do
	section(`1. {CASSES} casses à chance ×{luck}`)
	local done, good, boxTally, itemTally, nBoxes, nItems = 0, 0, {}, {}, 0, 0
	local shownOk, firstSecret = true, {}
	local floorOk, setOk = true, true
	for _ = 1, CASSES do
		local c = casse(luck)
		if c then
			done += 1
			local perBox = { Epic = 0, Legendary = 0, Secret = 0 }
			local perItem = { Epic = 0, Legendary = 0, Secret = 0 }
			local same = #c.Boxes == 6 and count(c.Items) == 6
			for i, b in c.Boxes do
				local id = b:GetAttribute("SlotId")
				local br, ir = c.BoxRarity[id], c.Items[id]
				nBoxes += 1
				boxTally[br] = (boxTally[br] or 0) + 1
				if ir then
					nItems += 1
					itemTally[ir] = (itemTally[ir] or 0) + 1
				end
				if ON then
					perBox[br] = (perBox[br] or 0) + 1
					if ir then
						perItem[ir] = (perItem[ir] or 0) + 1
					end
					same = same and ir == br
					shownOk = shownOk and c.Shown[i] == 1
					if br == "Secret" and firstSecret[done] == nil then
						firstSecret[done] = i
					end
				else
					setOk = setOk and (br == "Mythic" or br == "Secret")
					floorOk = floorOk and ir ~= nil and ORDER[ir] >= ORDER[br]
					shownOk = shownOk and type(c.Shown[i]) == "number" and c.Shown[i] >= luck
				end
			end
			if ON then
				local exact = perBox.Secret == 2 and perBox.Legendary == 2 and perBox.Epic == 2 and perItem.Secret == 2 and perItem.Legendary == 2 and perItem.Epic == 2
				if same and exact then
					good += 1
				end
			elseif #c.Boxes == 6 and count(c.Items) == 6 then
				good += 1
			end
		end
	end
	line(`×{luck} caisses`, boxTally, nBoxes)
	line(`×{luck} objets`, itemTally, nItems)
	check(done == CASSES, `1a ×{luck} : {CASSES} casses ouvertes (lu {done})`)
	if ON then
		check(good == CASSES, `1b ×{luck} allumé : chaque casse = 6 caisses, 2 Secrets, 2 Légendaires, 2 Épiques, objet de la rareté de sa caisse ({good} / {CASSES})`)
		check(nBoxes == 6 * CASSES and boxTally.Secret == 2 * CASSES and boxTally.Legendary == 2 * CASSES and boxTally.Epic == 2 * CASSES, `1c ×{luck} allumé : total des caisses`)
		check(nItems == 6 * CASSES and itemTally.Secret == 2 * CASSES and itemTally.Legendary == 2 * CASSES and itemTally.Epic == 2 * CASSES and itemTally.Mythic == nil and itemTally.Divine == nil, `1d ×{luck} allumé : total des objets, ni Mythique ni Divine`)
		check(shownOk, `1e ×{luck} allumé : chance montrée ×1 sur chaque caisse (pas de « ×N LUCK »)`)
		local spots = {}
		for _, i in firstSecret do
			spots[i] = true
		end
		check(count(spots) >= 2, `1f ×{luck} allumé : caisses mélangées (premier Secret à {count(spots)} places différentes)`)
	else
		check(good == CASSES, `1b ×{luck} coupé : 6 caisses et 6 objets par casse ({good} / {CASSES})`)
		check(setOk and (boxTally.Epic or 0) == 0 and (boxTally.Legendary or 0) == 0, `1c ×{luck} coupé : caisses Mythique ou Secret seulement, comme avant`)
		check((boxTally.Mythic or 0) >= 0.8 * nBoxes, `1d ×{luck} coupé : au moins 80 % de caisses Mythiques (90 / 10 ; lu {boxTally.Mythic or 0} / {nBoxes})`)
		check(floorOk, `1e ×{luck} coupé : objet jamais sous sa caisse (la chance ne fait que monter)`)
		check(shownOk, `1f ×{luck} coupé : chance montrée sur chaque caisse, au moins ×{luck}`)
		if luck == 30 then
			check((itemTally.Secret or 0) >= 0.6 * nItems, `1g ×30 coupé : la chance monte presque tout en Secret, comme avant (lu {itemTally.Secret or 0} / {nItems})`)
		end
	end
end

section("2. Rayon de camion (sans ExactRarity) à ×30 : la rareté monte toujours")
eventLuck(30)
local above, total, shown30 = 0, 0, true
for round = 1, 4 do
	local id = "Truck_FVCheck_" .. round
	local spots = {}
	for i = 1, 6 do
		table.insert(spots, { CFrame = CFrame.new(400 + 4 * i, 0.5, -20), Rarity = "Common" })
	end
	local shelf = Heist.AddEventShelf({ Id = id, Zone = 1, Spots = spots, Lifetime = 600 })
	flush()
	if shelf then
		local boxes = tagged("ShelfBox", id .. "/")
		local items, shown = openAll(boxes, id .. "/")
		for i = 1, #boxes do
			shown30 = shown30 and type(shown[i]) == "number" and shown[i] >= 30
		end
		for _, r in items do
			total += 1
			if ORDER[r] > ORDER.Common then
				above += 1
			end
		end
		Heist.RemoveEventShelf(id)
		flush()
	end
end
print(`  camion ×30 : {above} objets au-dessus de Commun sur {total}`)
check(total == 24, "2a 24 caisses Communes de camion ouvertes (lu " .. total .. ")")
check(above >= 12, "2b au moins la moitié des objets au-dessus de Commun : la montée reste (lu " .. above .. ")")
check(shown30, "2c chance montrée au moins ×30 sur les caisses du camion (« ×N LUCK » gardé)")
eventLuck(nil)
summary("banc fvloot " .. FV_PASS)

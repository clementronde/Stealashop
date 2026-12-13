--!nocheck
-- Banc tutonight, passe « real » (relecture du chef, 14/12) : le vrai chemin, SANS espion sur IsTutorialPayload,
-- HasTutorialReveal ni FinishReveal. Accroche du tuto posée comme TutorialService (StoreHeistService.SetContentOverride :
-- Config/Tutorial.GuaranteedItemId pour les joueurs du tuto, zone du tuto), vitrine cassée, OpenShelfBox (Begin / End)
-- sur un magasin non-événement, puis la nuit. Interrupteur allumé (pre.on.luau).
--   A  Gus : nuit pendant sa cinématique (pas de RevealDone) : vrai HasTutorialReveal vrai, l'ouverture finit une fois
--      (journal « nuit, premier objet du tuto »), objet rangé : profil + 1, ItemSecured 1, message de rapatriement ;
--   B  Hal : RevealDone, objet sur la tête (vrai IsTutorialPayload vrai), puis la nuit : rangé une fois ;
--   N  Ned (hors accroche : objet tiré normalement) : IsTutorialPayload faux, perdu comme avant.
-- Ces cas rougissent sur un arbre où la marque se perd entre contentFor et la cinématique (c5df8fcf).

makeShop(3, CFrame.new(-300, 0, 100))
makeShop(4, CFrame.new(-100, 0, -100))
makeShop(5, CFrame.new(-200, 0, -100))
moduleScript(SERVICES, "UnboxService", "server/Services/UnboxService.luau")

startServer()
setStrict(true)
local Features = sharedModule("Config/Features")
local Tutorial = sharedModule("Config/Tutorial")
local ShelfBoxes = sharedModule("Config/ShelfBoxes")
local TUTO_ITEM = Tutorial.GuaranteedItemId
local TUTO_ZONE = Tutorial.TutorialZone

section("R0 Réglages (vrai chemin)")
check(Features.TutorialNightRescue == true, "R0a Features.TutorialNightRescue = true")
check(type(TUTO_ITEM) == "string" and TUTO_ZONE == 1, `R0b objet du tuto {TUTO_ITEM}, zone du tuto {TUTO_ZONE}`)
check(type(Heist.HasTutorialReveal) == "function" and type(Heist.IsTutorialPayload) == "function", "R0c HasTutorialReveal et IsTutorialPayload existent")

local function count(t)
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end
local gusData, halData, nedData = newProfile(), newProfile(), newProfile()
-- Levier de Force du faux arbre (a134, comme le banc a453) : la vitrine casse en un coup.
gusData.Stats.Strength = 1e9
halData.Stats.Strength = 1e9
local gus = join("Gus", gusData)
local hal = join("Hal", halData)
local ned = join("Ned", nedData)
advance(1)
gus:SetAttribute("TutorialStep", 2)
hal:SetAttribute("TutorialStep", 2)
ned:SetAttribute("TutorialStep", 2)

-- Accroche du tuto, comme TutorialService : objet imposé une fois par braquage, joueurs du tuto, zone du tuto.
local given = {}
Heist.SetContentOverride(function(p, drawn)
	if (p == gus or p == hal) and drawn.Zone == TUTO_ZONE and not given[p] then
		given[p] = true
		return { ItemId = TUTO_ITEM }
	end
	return nil
end)

local function boxIn(store)
	for _, m in shelfBoxes(store) do
		if hasTag(m, "ShelfBox") and m:GetAttribute("Landed") ~= false then
			return m
		end
	end
	return nil
end
local function open(p, store)
	local box = boxIn(store)
	if box == nil then
		return nil
	end
	local slotName = box:GetAttribute("Slot")
	local attachment = store:FindFirstChild(slotName, true)
	local pos = attachment.WorldPosition
	local side = if pos.Z > 0 then -1 else 1
	place(p, Vector3.new(pos.X, 3, pos.Z + side * 3), Vector3.new(0, 0, -side))
	settle()
	local slotId = box:GetAttribute("SlotId")
	local rarity = box:GetAttribute("BoxRarity")
	local hold = (if rarity then ShelfBoxes.GrabTime(rarity) else 0) + 0.05
	local before = #remotes("RevealStarted", function(e)
		return e.args[1] == p
	end)
	fireAs(p, "OpenShelfBox", slotId, "Begin")
	advance(hold)
	fireAs(p, "OpenShelfBox", slotId, "End")
	flush()
	local list = remotes("RevealStarted", function(e)
		return e.args[1] == p
	end)
	return if #list > before then list[#list] else nil
end

section("R1 Ouvertures réelles")
check(boxIn(STORE_A) ~= nil and boxIn(STORE_B) ~= nil, "R1a colis sur les rayons des deux magasins")
breakStore(gus, STORE_A)
advance(1.2)
local evGus = open(gus, STORE_A)
check(evGus ~= nil, "R1b Gus : cinématique lancée (RevealStarted)")
check(evGus ~= nil and evGus.args[4] == TUTO_ITEM, `R1c Gus : objet du tuto tiré ({evGus and evGus.args[4]})`)
check(Heist.HasTutorialReveal(gus) == true, "R1d vrai HasTutorialReveal(Gus) vrai pendant la cinématique")
check(not Carry.IsCarrying(gus), "R1e Gus ne porte rien (cinématique en cours)")

breakStore(hal, STORE_B)
advance(1.2)
local evHal = open(hal, STORE_B)
check(evHal ~= nil and evHal.args[4] == TUTO_ITEM, `R1f Hal : objet du tuto tiré ({evHal and evHal.args[4]})`)
if evHal then
	advance(0.3)
	fireAs(hal, "RevealDone", evHal.args[10])
	flush()
end
-- Loin dans la rue tout de suite (placement déclaré) : son vigile de jour ne l'attrape pas avant la nuit.
place(hal, Vector3.new(420, 3, 0))
local halPayload = Carry.GetPayload(hal)
check(halPayload ~= nil and halPayload.ItemId == TUTO_ITEM, "R1g Hal porte l'objet du tuto (RevealDone)")
check(halPayload ~= nil and Heist.IsTutorialPayload(halPayload) == true, "R1h vrai IsTutorialPayload(objet de Hal) vrai")
check(Heist.HasTutorialReveal(hal) == false, "R1i HasTutorialReveal(Hal) faux après la fin de son ouverture")

-- Ned : un objet porté fait à la main du même ItemId (tiré normalement) : jamais marqué.
local Items = sharedModule("Config/Items")
local nedPayload = { Kind = "NPCItem", ItemId = TUTO_ITEM, Rarity = Items.ById[TUTO_ITEM].Rarity, Zone = 1, StoreId = "BancTutoNuit_Ned", SlotId = "BancTutoNuit_Ned", Luck = 1 }
place(ned, Vector3.new(160, 3, 0))
check(Carry.StartCarry(ned, nedPayload) == true and Heist.IsTutorialPayload(nedPayload) == false, "R1j Ned porte le même ItemId, non marqué")

local ended = {}
Carry.OnCarryEnded(function(player, p, result, reason)
	table.insert(ended, { player = player, payload = p, result = result, reason = reason })
end)
local function endsOf(player)
	local out = {}
	for _, e in ended do
		if e.player == player then
			table.insert(out, e)
		end
	end
	return out
end
local function secured(player)
	return #remotes("ItemSecured", function(e)
		return e.to == player
	end)
end
local function notified(player, text)
	return #remotes("Notify", function(e)
		return e.to == player and e.args[1] == text
	end) > 0
end
local function tutoItems(data)
	local n = 0
	for _, entry in data.Items do
		if entry.Id == TUTO_ITEM then
			n += 1
		end
	end
	return n
end
local RESCUED = "Night has fallen: your item is safe at your shop!"
local gusBefore, halBefore, nedBefore = count(gusData.Items), count(halData.Items), count(nedData.Items)
local finishedBefore = logCount("nuit, premier objet du tuto")

Night.SkipTo("Night", 60)
advance(4)

section("R2 A : nuit pendant la cinématique de Gus")
check(logCount("nuit, premier objet du tuto") - finishedBefore == 1, `R2a l'ouverture finit une seule fois (journal : {logCount("nuit, premier objet du tuto") - finishedBefore})`)
local eg = endsOf(gus)
check(#eg == 1 and eg[1].result == "Consumed", `R2b fin du portage de Gus : Consumed (lu {#eg}, {eg[1] and eg[1].result}, {eg[1] and eg[1].reason})`)
check(count(gusData.Items) == gusBefore + 1 and tutoItems(gusData) == 1, `R2c profil de Gus : + 1, un seul objet du tuto ({gusBefore} → {count(gusData.Items)})`)
check(secured(gus) == 1 and notified(gus, RESCUED), `R2d ItemSecured une fois (lu {secured(gus)}), message de rapatriement`)

section("R3 B : objet porté après RevealDone, puis la nuit (Hal)")
local eh = endsOf(hal)
check(#eh == 1 and eh[1].result == "Consumed" and eh[1].payload == halPayload, `R3a fin du portage de Hal : Consumed, même objet (lu {#eh}, {eh[1] and eh[1].reason})`)
check(count(halData.Items) == halBefore + 1 and tutoItems(halData) == 1, "R3b profil de Hal : + 1, un seul objet du tuto")
check(secured(hal) == 1 and notified(hal, RESCUED), `R3c ItemSecured une fois (lu {secured(hal)}), message de rapatriement`)

section("R4 Ned : même ItemId tiré normalement : comme avant")
local en = endsOf(ned)
check(#en == 1 and en[1].result == "Failed" and en[1].reason == "NightClosed", `R4a Ned : Failed, NightClosed (lu {en[1] and en[1].reason})`)
check(count(nedData.Items) == nedBefore and not notified(ned, RESCUED), "R4b Ned : rien de rangé, pas de message de rapatriement")
check(strikes(gus) + strikes(hal) + strikes(ned) == 0 and detections() == 0, `R4c aucune détection de l'anti-triche (journal {detections()})`)

summary("scénario tutonight real")

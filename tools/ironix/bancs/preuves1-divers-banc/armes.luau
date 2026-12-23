--!nocheck
-- PREUVES-1, T-539 (P0) : « 21 lignes dans l'ordre, achat, équipement ; vitrine de zone 1 cassée en moins de coups qu'aux
-- poings » (Features.WeaponsV2, true en PROD). Vrais ShopService, ToolService, DataService (faux Roblox d'a53), vue PROD
-- (passe P1_PASS : « coupee » = main, « candidate » = branche candidate/1712 ; WeaponsV2 est true dans les deux).
-- Attendus en littéraux, lus à la main dans Config (17/12) :
--   ordre de Clément (L-579, Config/Tools) ; prix PROD de la Ventouse 110 $ (Config/Economy, table active en PROD :
--   EconomyBT et WeightIncomeV2) ; puissance Poings 1, Ventouse 2 ; zone 1 sans aura (Kit { "Fists" }) donc ×1 avec
--   AurasRemoved ; vitrine de zone 1 : 5 PV (Zone1WindowHP5, Clément 14/12, partout le 17/12) → 5 coups aux poings, 3 à la ventouse.
local ORDER = { "Fists", "Plunger", "FryingPan", "Wrench", "Machete", "TikiClub", "StoneAxe", "Crowbar", "Shovel", "CactusClub", "Pickaxe",
	"ShipOar", "Hammer", "Anchor", "IcePick", "Sledgehammer", "FireAxe", "ObsidianAxe", "AngleGrinder", "Chainsaw", "MagmaHammer" }

advance(1000)
startServer()
local ToolService = serverModule("ToolService")
local Tools = sharedModule("Config/Tools")
local Zones = sharedModule("Config/Zones")

section(`T-539 liste des armes (passe {P1_PASS})`)
check(#Tools.List == 21, `T-539 21 lignes dans la boutique d'armes ({#Tools.List})`)
local okOrder, got = true, {}
for i, id in ORDER do
	local tool = Tools.List[i]
	table.insert(got, if tool then tool.Id else "?")
	if tool == nil or tool.Id ~= id or tool.Order ~= i then
		okOrder = false
	end
end
check(okOrder, `T-539 21 lignes dans l'ordre de Clément, Order 1 à 21 ({table.concat(got, ",")})`)

section(`T-539 achat et équipement (passe {P1_PASS})`)
local ada = join("Ada", newProfile8(), 61)
advance(1.5)
local shop = make("Part", { Name = "WeaponCounter", Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(200, 2, 0), Anchored = true }, MAP)
addTag(shop, "WeaponShop")
check(ToolService.GetEquippedId(ada) == "Fists" and ToolService.GetHitDamage(ada) == 1, `T-539 profil neuf : poings équipés, 1 dégât par coup ({ToolService.GetEquippedId(ada)}, {ToolService.GetHitDamage(ada)})`)
DataService.AddCash(ada, 1000)
flush()
local cash0 = dataOf(ada).Cash
-- Refus : loin du comptoir.
moveTo(ada, Vector3.new(0, 3, 0))
advance(0.6)
fireAs(ada, "BuyItem", "Plunger")
flush()
check(not ToolService.Owns(ada, "Plunger") and dataOf(ada).Cash == cash0, "T-539 refus : loin de la boutique d'armes, rien acheté ni débité")
-- Achat au comptoir.
moveTo(ada, Vector3.new(203, 3, 0))
advance(0.6)
fireAs(ada, "BuyItem", "Plunger")
flush()
advance(0.3)
check(ToolService.Owns(ada, "Plunger"), "T-539 achat : Ventouse possédée")
check(dataOf(ada).Cash == cash0 - 110, `T-539 achat : 110 $ débités ({cash0 - dataOf(ada).Cash})`)
check(ToolService.GetEquippedId(ada) == "Plunger" and ada:GetAttribute("EquippedTool") == "Plunger", `T-539 achat : la Ventouse, plus forte, est équipée ({ToolService.GetEquippedId(ada)}, attribut {tostring(ada:GetAttribute("EquippedTool"))})`)
check(#notifies(ada, "Plunger bought and equipped!") == 1, "T-539 achat : message « Plunger bought and equipped! »")
fireAs(ada, "BuyItem", "Plunger")
flush()
check(dataOf(ada).Cash == cash0 - 110, "T-539 refus : racheter une arme possédée ne débite rien")
-- Pas assez d'argent.
dataOf(ada).Cash = 50
fireAs(ada, "BuyItem", "FryingPan")
flush()
check(not ToolService.Owns(ada, "FryingPan") and dataOf(ada).Cash == 50, "T-539 refus : pas assez d'argent pour la Poêle, rien acheté ni débité")
-- Équipement par le bouton EquipButton (remote EquipTool).
fireAs(ada, "EquipTool", "Fists")
flush()
check(ToolService.GetEquippedId(ada) == "Fists" and ToolService.GetHitDamage(ada) == 1, "T-539 EquipTool Fists : poings rééquipés")
fireAs(ada, "EquipTool", "FryingPan")
flush()
check(ToolService.GetEquippedId(ada) == "Fists", "T-539 refus : EquipTool d'une arme pas possédée")
fireAs(ada, "EquipTool", "Plunger")
flush()
check(ToolService.GetEquippedId(ada) == "Plunger" and dataOf(ada).Tools.Equipped == "Plunger", `T-539 EquipTool Plunger : équipée et sauvegardée dans le profil ({tostring(dataOf(ada).Tools.Equipped)})`)

section(`T-539 vitrine de zone 1 (passe {P1_PASS})`)
check(Zones[1].WindowHP == 5, `T-539 vitrine de zone 1 : 5 PV en PROD ({Zones[1].WindowHP})`)
local plungerDamage = ToolService.GetHitDamage(ada)
check(plungerDamage == 2, `T-539 Ventouse : 2 dégâts par coup en zone 1 ({plungerDamage})`)
fireAs(ada, "EquipTool", "Fists")
flush()
local fistsDamage = ToolService.GetHitDamage(ada)
local function hits(damage)
	local n, hp = 0, Zones[1].WindowHP
	while hp > 0 and n < 1000 do
		hp -= damage
		n += 1
	end
	return n
end
check(hits(fistsDamage) == 5 and hits(plungerDamage) == 3, `T-539 vitrine de zone 1 : 5 coups aux poings, 3 à la ventouse ({hits(fistsDamage)}, {hits(plungerDamage)})`)

summary(`preuves1 armes {P1_PASS}`)

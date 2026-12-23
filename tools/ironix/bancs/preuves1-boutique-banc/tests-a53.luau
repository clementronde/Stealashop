--!nocheck
-- Banc preuves1-boutique, monde a53 (voir run.sh). Vrais DataService, ShopService, DisplayService, InventoryService,
-- HeldItemService, PlotService, UnboxService (serveur) et UpgradeController, ShopBuildController (client) sur le faux
-- Roblox d'a53. Passe P1B_PASS : « coupee » (vue PROD de l'arbre testé) ou « candidate » (+ 84 interrupteurs du 17/12).
-- Chaque assertion nomme son critère (T-NNN) ; attendus en littéraux, jamais recalculés avec la formule testée.
local PASS = P1B_PASS
-- Revenu de base ($/s, sans mutation ni poids) du Rare de la zone 2 choisi (Z2_CoffreAuTresor, « Treasure Chest »), relevé à
-- la main le 17/12 (économie table 2) : un changement d économie doit rougir ici et se décider.
P1B_RARE_INCOME = 6250
-- L-607 : passe supplémentaire P1B_L607 = "off" (run.sh) : Features.UpgradeSignFloorStep et …Dev coupés dans la copie lue.
local L607_OFF = P1B_L607 == "off"
if L607_OFF then
	local text, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\n(%s+)(UpgradeSignFloorStep%a*) = true,", "\n%1%2 = false,")
	assert(n == 2, `Features.UpgradeSignFloorStep / …Dev introuvables ({n})`)
	SOURCES["shared/Config/Features.luau"] = text
end

moduleScript(SERVICES, "HeldItemService", "server/Services/HeldItemService.luau")
moduleScript(CONTROLLERS, "UpgradeController", "client/Controllers/UpgradeController.luau")
moduleScript(CONTROLLERS, "ShopBuildController", "client/Controllers/ShopBuildController.luau")
UserInputServiceStub.InputChanged = UserInputServiceStub.InputChanged or newSignal()
UserInputServiceStub.MouseIcon = UserInputServiceStub.MouseIcon or ""
-- Model:ScaleTo, absent du faux d'a53 (pop du panneau qui revient, UpgradeController.popSign) : la dernière échelle est notée.
Methods.ScaleTo = Methods.ScaleTo or function(self, scale)
	rawset(self, "_p1bScale", scale)
end
-- Panneau UpgradeSign de Clément (noms de la place DEV, comme l467level).
do
	local uiFolder = ASSETS:FindFirstChild("UI") or folder(ASSETS, "UI")
	local sign = make("Model", { Name = "UpgradeSign" }, nil)
	local board = make("Part", { Name = "Board", Anchored = true, Size = Vector3.new(6, 4, 0.4), CFrame = CFrame.new(0, 2, 0) }, sign)
	sign.PrimaryPart = board
	local gui = make("SurfaceGui", { Name = "SignGui", Enabled = true }, board) -- Enabled : valeur par défaut de Roblox, absente du faux
	make("TextLabel", { Name = "Title", Text = "" }, gui)
	make("TextLabel", { Name = "Level", Text = "" }, gui)
	local buy = make("TextButton", { Name = "BuyButton", Text = "" }, gui)
	make("TextLabel", { Name = "Price", Text = "$60K" }, buy)
	local robux = make("TextButton", { Name = "RobuxButton", Text = "", Visible = false }, gui)
	make("TextLabel", { Name = "Price", Text = "25" }, robux)
	sign.Parent = uiFolder
end

advance(1000)
startServer()
local DS = serverModule("DisplayService")
local Data = serverModule("DataService")
local Mut = sharedModule("Config/Mutations")
local FeaturesMod = sharedModule("Config/Features")

-- Objets du catalogue, un par rareté, dans la zone 2 (sélection, pas un attendu).
local function itemOf(rarity, zone)
	for _, item in Items.List do
		if item.Rarity == rarity and item.Zone == zone and not item.TutorialOnly and not item.Exclusive then
			return item.Id
		end
	end
	return nil
end
local ORDER = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic" }
local ITEM = {}
for _, r in ORDER do
	for zone = 2, 6 do
		ITEM[r] = ITEM[r] or itemOf(r, zone)
	end
end
print(`objets choisis : {ITEM.Common} {ITEM.Uncommon} {ITEM.Rare} {ITEM.Epic} {ITEM.Legendary} {ITEM.Mythic}`)
check(ITEM.Rare == "Z2_CoffreAuTresor" and ITEM.Common and ITEM.Uncommon and ITEM.Rare and ITEM.Epic and ITEM.Legendary and ITEM.Mythic, "mise en place : un objet par rareté de Commun à Mythique, Rare = Z2_CoffreAuTresor")

-- Inventaire complet du joueur : chaque uid du profil apparaît une fois et une seule dans exposés ∪ réserve ∪ main ∪ reste.
local function audit(player, expected)
	local data = Data.Get(player)
	local seen, dup, missing, extra = {}, {}, {}, {}
	for _, uid in data.Display do
		if seen[uid] then
			table.insert(dup, uid)
		end
		seen[uid] = true
	end
	for uid in data.Items do
		if table.find(expected, uid) == nil then
			table.insert(extra, uid)
		end
	end
	for _, uid in expected do
		if data.Items[uid] == nil then
			table.insert(missing, uid)
		end
	end
	local reserve = DS.GetReserve(player)
	for _, uid in reserve do
		if seen[uid] then
			table.insert(dup, uid)
		end
		seen[uid] = true
	end
	local hand = player:GetAttribute("HeldItem") -- objet en main (HeldItemService) : ni exposé ni en réserve en même temps
	if type(hand) == "string" and seen[hand] then
		table.insert(dup, hand)
	end
	return #dup == 0 and #missing == 0 and #extra == 0, `doublons [{table.concat(dup, ",")}] perdus [{table.concat(missing, ",")}] en trop [{table.concat(extra, ",")}]`
end
local function exposedSet(player)
	local out = {}
	for _, uid in Data.Get(player).Display do
		out[uid] = true
	end
	return out
end
local function inReserve(player, uid)
	return table.find(DS.GetReserve(player), uid) ~= nil
end

---------------------------------------------------------------- T-136 réserve
-- Régressions attrapées : un objet perdu ou dupliqué par un retrait, Display Best, une pose depuis la réserve ou un
-- échange ; un retrait qui ne va ni en main ni en réserve ; Display Best qui n'expose pas les meilleurs ; un refus
-- « No free display » qui déplace quand même quelque chose.
section(`T-136 réserve (passe {PASS})`)
local profile = newProfile8()
profile.Cash = 10_000_000
local UIDS = { "u_common", "u_uncommon", "u_rare", "u_epic", "u_legendary", "u_mythic" }
-- 4 présentoirs débloqués (DisplaySlots 0) : Commun, Peu commun, Rare, Épique exposés ; Légendaire et Mythique hors présentoir.
addItem(profile, "u_common", ITEM.Common, 1, 2)
addItem(profile, "u_uncommon", ITEM.Uncommon, 2, 2)
addItem(profile, "u_rare", ITEM.Rare, 3, 2)
addItem(profile, "u_epic", ITEM.Epic, 4, 2)
addItem(profile, "u_legendary", ITEM.Legendary, nil, 2)
addItem(profile, "u_mythic", ITEM.Mythic, nil, 2)
local ana = join("Ana", profile, 1361)
advance(1)
local plot = shopOf(ana)
check(plot ~= nil, "T-136 mise en place : boutique attribuée")
local S = refsOfShop(plot)
moveTo(ana, S.center)
advance(0.5)
do
	local ok, why = audit(ana, UIDS)
	check(ok, `T-136 départ : 6 objets, aucun perdu ni doublé ({why})`)
end

-- Display Best : les 4 meilleurs (Mythique, Légendaire, Épique, Rare) exposés, Commun et Peu commun en réserve.
fireAs(ana, "EquipBest")
flush()
advance(0.2)
do
	local ex = exposedSet(ana)
	check(ex.u_mythic and ex.u_legendary and ex.u_epic and ex.u_rare and not ex.u_common and not ex.u_uncommon, "T-136 « Display Best » : Mythique, Légendaire, Épique et Rare exposés")
	check(inReserve(ana, "u_common") and inReserve(ana, "u_uncommon"), "T-136 « Display Best » : Commun et Peu commun passés en réserve")
	local ok, why = audit(ana, UIDS)
	check(ok, `T-136 « Display Best » : aucun objet perdu ni doublé ({why})`)
	check(#notifies(ana, "best items are now on display") >= 1, "T-136 « Display Best » : message « Your best items are now on display! »")
end
advance(1.2)
fireAs(ana, "EquipBest")
flush()
check(#notifies(ana, "already on display") >= 1, "T-136 « Display Best » rejoué : « already on display », rien ne bouge")

-- Retrait d'un présentoir, mains libres (TakeDisplayItem, près du présentoir) : l'objet arrive en main.
local function slotOfUid(player, uid)
	for key, v in Data.Get(player).Display do
		if v == uid then
			return tonumber(key)
		end
	end
	return nil
end
do
	local slot = slotOfUid(ana, "u_rare")
	standNear(ana, S.slots[slot])
	advance(0.3)
	advance(1.1)
	fireAs(ana, "TakeDisplayItem", "u_rare")
	flush()
	advance(0.3)
	local hand = ana:GetAttribute("HeldItem")
	check(slotOfUid(ana, "u_rare") == nil, "T-136 retrait (mains libres) : le présentoir est libéré")
	check(hand == "u_rare" and not inReserve(ana, "u_rare"), `T-136 retrait (mains libres) : l'objet arrive en main, pas en réserve (HeldItem {tostring(hand)})`)
	local ok, why = audit(ana, UIDS)
	check(ok, `T-136 retrait en main : aucun objet perdu ni doublé ({why})`)
end
-- Pose depuis la réserve sur le présentoir libre : u_common.
do
	advance(1.1)
	fireAs(ana, "PlaceFromReserve", "u_common")
	flush()
	advance(0.2)
	check(slotOfUid(ana, "u_common") ~= nil and not inReserve(ana, "u_common"), "T-136 pose depuis la réserve : l'objet est exposé et quitte la réserve")
	local ok, why = audit(ana, UIDS)
	check(ok, `T-136 pose depuis la réserve : aucun objet perdu ni doublé ({why})`)
end
-- Retrait par l'écran (UnplaceItem), objet déjà en main : il va en réserve.
do
	advance(1.1)
	fireAs(ana, "UnplaceItem", "u_common")
	flush()
	advance(0.2)
	check(slotOfUid(ana, "u_common") == nil and inReserve(ana, "u_common"), `T-136 retrait, une main déjà prise : l'objet va dans la réserve (HeldItem {tostring(ana:GetAttribute("HeldItem"))})`)
	local ok, why = audit(ana, UIDS)
	check(ok, `T-136 retrait en réserve : aucun objet perdu ni doublé ({why})`)
end
-- Retrait trop loin du présentoir (TakeDisplayItem exige d'être à portée) : refusé, rien ne bouge.
do
	local slot = slotOfUid(ana, "u_epic")
	moveTo(ana, S.origin * Vector3.new(0, 3, 300))
	advance(0.3)
	advance(1.1)
	fireAs(ana, "TakeDisplayItem", "u_epic")
	flush()
	check(slotOfUid(ana, "u_epic") == slot, "T-136 retrait hors de portée du présentoir : refusé, l'objet reste exposé")
	moveTo(ana, S.center)
	advance(0.3)
end
-- Tous les présentoirs pris : la pose depuis la réserve échange avec l'exposé qui rapporte le moins (Config/Displayed
-- SwapWhenFull, a219) : u_uncommon prend la place du moins bon, qui passe en réserve ; rien de perdu.
do
	-- 3 présentoirs pris (mythique, légendaire, épique) + 1 libre : on le remplit d'abord avec u_common.
	advance(1.1)
	fireAs(ana, "PlaceFromReserve", "u_common")
	flush()
	advance(0.3)
	local before = exposedSet(ana)
	check(before.u_common and countKeys(Data.Get(ana).Display) == 4, "T-136 mise en place : les 4 présentoirs sont pris")
	advance(1.1)
	fireAs(ana, "PlaceFromReserve", "u_uncommon")
	flush()
	advance(0.3)
	local after = exposedSet(ana)
	check(after.u_uncommon and not after.u_common and inReserve(ana, "u_common"), "T-136 présentoirs pleins : échange avec le moins bon (Commun), qui passe en réserve")
	local ok, why = audit(ana, UIDS)
	check(ok, `T-136 échange : aucun objet perdu ni doublé ({why})`)
end
-- « No free display » : présentoirs pleins et chaque exposé tenu par un voleur (aucun échange possible) : refus, message,
-- rien ne bouge.
do
	local exposed = {}
	for _, uid in Data.Get(ana).Display do
		table.insert(exposed, uid)
	end
	for _, uid in exposed do
		DS.Hold(ana, uid)
	end
	local snapshot = table.clone(Data.Get(ana).Display)
	local before = #notifies(ana, "No free display")
	advance(1.1)
	fireAs(ana, "PlaceFromReserve", "u_common")
	flush()
	advance(0.3)
	local same = true
	for k, v in snapshot do
		if Data.Get(ana).Display[k] ~= v then
			same = false
		end
	end
	check(#notifies(ana) > 0 and #notifies(ana, "No free display") == before + 1, `T-136 « No free display » : message au joueur ({#notifies(ana, "No free display") - before})`)
	check(same and inReserve(ana, "u_common"), "T-136 « No free display » : rien ne bouge, l'objet reste en réserve")
	for _, uid in exposed do
		DS.Release(ana, uid)
	end
	local ok, why = audit(ana, UIDS)
	check(ok, `T-136 après refus : aucun objet perdu ni doublé ({why})`)
end
-- Un uid qui n'est pas dans sa réserve (exposé, inconnu) : refusé, rien ne bouge.
do
	local snapshot = table.clone(Data.Get(ana).Display)
	advance(1.1)
	fireAs(ana, "PlaceFromReserve", "u_mythic")
	advance(1.1)
	fireAs(ana, "PlaceFromReserve", "inconnu")
	flush()
	local same = true
	for k, v in snapshot do
		if Data.Get(ana).Display[k] ~= v then
			same = false
		end
	end
	check(same, "T-136 pose d'un objet hors réserve (exposé, inconnu) : refusée, rien ne bouge")
end

---------------------------------------------------------------- T-384 mutation
-- Régressions attrapées : une mutation tirée qui ne change pas le $/s de l'objet exposé (multiplicateur perdu entre le
-- profil et DisplayService), un mauvais facteur, un $/s à décimales, le nom ou les attributs de mutation absents de
-- l'objet exposé. Facteurs littéraux de L-084 (Gold ×2, Diamond ×3, Rainbow ×10) ; revenu de base relevé à la main.
section(`T-384 mutation (passe {PASS})`)
local function modelOf(player, slot)
	local name = string.format("DisplayItem_%02d", slot)
	for _, inst in shopOf(player):GetDescendants() do
		if inst.Name == name and inst:GetAttribute("ItemUid") ~= nil then
			return inst
		end
	end
	return nil
end
local function textOf(model, field)
	for _, inst in model:GetDescendants() do
		if inst.Name == field and inst:IsA("TextLabel") then
			return inst.Text
		end
	end
	return nil
end
local pb = newProfile8()
addItem(pb, "m_plain", ITEM.Rare, 1, 2)
addItem(pb, "m_gold", ITEM.Rare, 2, 2)
pb.Items.m_gold.Mutation = { Effect = "Gold" }
addItem(pb, "m_diamond", ITEM.Rare, 3, 2)
pb.Items.m_diamond.Mutation = { Effect = "Diamond" }
addItem(pb, "m_rainbow", ITEM.Rare, 4, 2)
pb.Items.m_rainbow.Mutation = { Effect = "Rainbow" }
local bea = join("Bea", pb, 3841)
advance(1)
do
	local plain, gold, diamond, rainbow = modelOf(bea, 1), modelOf(bea, 2), modelOf(bea, 3), modelOf(bea, 4)
	check(plain and gold and diamond and rainbow, "T-384 mise en place : 4 objets exposés")
	if plain and gold and diamond and rainbow then
		local a, g, d, r = plain:GetAttribute("Income"), gold:GetAttribute("Income"), diamond:GetAttribute("Income"), rainbow:GetAttribute("Income")
		print(`  revenus exposés : {a} / {g} / {d} / {r} $/s ({ITEM.Rare})`)
		check(a == P1B_RARE_INCOME, `T-384 objet sans mutation : {P1B_RARE_INCOME} $/s, relevé à la main ({tostring(a)})`)
		check(g == 2 * P1B_RARE_INCOME, `T-384 mutation Gold : le $/s double (L-084 ×2) ({tostring(g)})`)
		check(d == 3 * P1B_RARE_INCOME, `T-384 mutation Diamond : le $/s triple (L-084 ×3) ({tostring(d)})`)
		check(r == 10 * P1B_RARE_INCOME, `T-384 mutation Rainbow : le $/s est ×10 (L-084) ({tostring(r)})`)
		check(DS.GetIncome(bea) == 16 * P1B_RARE_INCOME, `T-384 total de la boutique : 1 + 2 + 3 + 10 = 16 × le revenu de base ({DS.GetIncome(bea)})`)
		local whole = true
		for _, v in { a, g, d, r, DS.GetIncome(bea) } do
			if type(v) ~= "number" or v % 1 ~= 0 then
				whole = false
			end
		end
		check(whole, "T-384 $/s sans décimales (objets et total de la boutique)")
		check(gold:GetAttribute("MutationEffect") == "Gold" and gold:GetAttribute("MutationSize") == nil, "T-384 objet exposé : attribut MutationEffect = Gold (lu par les effets de Clément)")
		check(plain:GetAttribute("MutationEffect") == nil, "T-384 objet sans mutation : aucun attribut MutationEffect")
		local name = Items.ById[ITEM.Rare].Name or Items.ById[ITEM.Rare].DisplayName
		local shown = textOf(gold, "ItemName")
		check(shown ~= nil and string.sub(shown, 1, 5) == "Gold " and string.find(shown, name, 1, true) ~= nil, `T-384 nom affiché sur l'objet : « Gold {name} » ({tostring(shown)})`)
	end
end

---------------------------------------------------------------- T-283 et T-561 (client du propriétaire)
-- Mise en place : boutique de Cid, présentoirs DisplayStand_05 à _09 (une pièce chacun), un Look_1 (niveau de résistance 1),
-- un DisplayUpgradePoint devant chaque présentoir 5 à 9 (ForSlot = son numéro, L-607) et un hors de la parcelle (ForSlot 99,
-- 10 studs derrière le bord avant) pour la portée du serveur.
section(`T-283 / T-561 (passe {PASS})`)
local SS = serverModule("ShopService")
local pc = newProfile8()
pc.Cash = 100_000_000
local cid = join("Cid", pc, 2831)
advance(1)
local cplot = shopOf(cid)
local CS = refsOfShop(cplot)
local floorPart = cplot:FindFirstChild("PlotFloor")
local STAND, POINT = {}, {}
for n = 5, 9 do
	local model = make("Model", { Name = string.format("DisplayStand_%02d", n) }, cplot)
	STAND[n] = make("Part", { Name = "Top", Anchored = true, CFrame = CFrame.new(CS.slots[n] - Vector3.new(0, 1, 0)), Size = Vector3.new(4, 2, 4) }, model)
	local a = make("Attachment", { Name = "DisplayUpgradePoint" }, floorPart)
	a.CFrame = CFrame.new(-24 + 12 * ((n - 1) % 5), 0.15, -30 + 8 * ((n - 1) // 5) + 4)
	a:SetAttribute("ForSlot", n)
	POINT[n] = a
end
local outside = make("Attachment", { Name = "DisplayUpgradePoint" }, floorPart)
outside.CFrame = CFrame.new(0, 0.15, 50)
outside:SetAttribute("ForSlot", 99)
local lookModel = make("Model", { Name = "Look_1" }, cplot)
local LOOK = make("Part", { Name = "Brick", Anchored = true, CFrame = CS.origin * CFrame.new(0, 4, -38), Size = Vector3.new(10, 8, 1) }, lookModel)
CAMERA.CFrame = CFrame.new(CS.origin * Vector3.new(0, 25, 60), CS.origin * Vector3.new(0, 0, 0))
moveTo(cid, CS.center)
cid:SetAttribute("Skill_GlassThickness", 0) -- publié au chargement par SkillTreeService (absent du faux) : niveau 0
startClient(cid)
advance(1)

-- Panneau des présentoirs : le modèle UpgradeSign posé dans Workspace.UpgradeSigns ; son SignGui est rangé dans le
-- PlayerGui du propriétaire (Adornee = Board), titre « Display Stands ».
local function displaySign()
	local folderOf = Workspace:FindFirstChild("UpgradeSigns")
	if folderOf == nil then
		return nil, nil, nil
	end
	for _, sign in folderOf:GetChildren() do
		local board = sign:FindFirstChild("Board")
		for _, gui in cid.PlayerGui:GetDescendants() do
			if gui:IsA("SurfaceGui") and gui.Adornee == board then
				local title = gui:FindFirstChild("Title")
				if title and string.find(string.lower(title.Text), "display", 1, true) then
					return sign, board, gui
				end
			end
		end
	end
	return nil, nil, nil
end
local function flatDistance(a, b)
	return math.sqrt((a.X - b.X) ^ 2 + (a.Z - b.Z) ^ 2)
end
local function signAt(n)
	local _, board = displaySign()
	if board == nil then
		return false, "aucun panneau des présentoirs"
	end
	local d = flatDistance(board.Position, POINT[n].WorldPosition)
	return d <= 1, string.format("%.1f stud(s) du point du présentoir %d", d, n)
end
local function buyStand(player)
	advance(1.1)
	fireAs(player, "BuyItem", "DisplaySlots")
	flush()
end

do
	local ok, why = signAt(5)
	check(ok, `T-561 niveau 0 : panneau devant le prochain présentoir (5) ({why})`)
end

-- T-283 : achat d'un présentoir (vrai ShopService), puis d'un niveau de résistance (attribut Skill_GlassThickness, posé
-- en vrai par SkillTreeService) : la construction se lance, le panneau des présentoirs se cache puis revient.
do
	local cash0 = Data.Get(cid).Cash
	buyStand(cid)
	check(Data.Get(cid).Upgrades.DisplaySlots == 1 and cid:GetAttribute("DisplaySlotsLevel") == 1, "T-283 achat d'un présentoir : niveau 1 enregistré et publié")
	check(cash0 - Data.Get(cid).Cash == 600, `T-283 achat d'un présentoir : 600 $ débités (Economy, 1er présentoir) ({cash0 - Data.Get(cid).Cash})`)
	advance(0.1)
	check(cplot:GetAttribute("ShopBuildBusy") == true, "T-283 construction lancée : la parcelle est « en construction » (ShopBuildBusy)")
	check(STAND[5].LocalTransparencyModifier == 1, "T-283 construction lancée : DisplayStand_05 caché pour être monté pièce par pièce")
	local _, board, gui = displaySign()
	check(gui ~= nil and gui.Enabled == false and board.LocalTransparencyModifier == 1, "T-283 pendant la construction : panneau des présentoirs caché")
	advance(0.3)
	cid:SetAttribute("Skill_GlassThickness", 1)
	flush()
	advance(0.1)
	check(LOOK.LocalTransparencyModifier == 1, "T-283 niveau de résistance acheté : Look_1 caché pour être monté")
	check(cplot:GetAttribute("ShopBuildBusy") == true, "T-283 deux constructions en même temps : toujours « en construction »")
	advance(6)
	check(cplot:GetAttribute("ShopBuildBusy") == nil, "T-283 après les deux constructions : la parcelle n'est plus « en construction »")
	check(STAND[5].LocalTransparencyModifier == 0 and LOOK.LocalTransparencyModifier == 0, "T-283 constructions finies : DisplayStand_05 et Look_1 montrés")
	local _, board2, gui2 = displaySign()
	check(gui2 ~= nil and gui2.Enabled == true and board2.LocalTransparencyModifier == 0, `T-283 le panneau des présentoirs revient (SignGui {gui2 and tostring(gui2.Enabled)}, Board {board2 and board2.LocalTransparencyModifier})`)
	local ok, why = signAt(6)
	check(ok, `T-561 niveau 1 : panneau devant le prochain présentoir (6) ({why})`)
end
-- T-561 (P1) : à chaque achat, le panneau passe devant le présentoir suivant.
for level = 2, 4 do
	buyStand(cid)
	advance(6)
	local ok, why = signAt(level + 5)
	check(Data.Get(cid).Upgrades.DisplaySlots == level and ok, `T-561 niveau {level} : panneau devant le prochain présentoir ({level + 5}) ({why})`)
end

-- L-607 (Clément 18/12, Features.UpgradeSignFloorStep) : au niveau 4 avec l'étage (FloorStands 8, posé ici côté client
-- seulement : le faux monde n'a pas de Floor_2), le prochain achat est l'étage ; le panneau et l'invite de repli vont sur
-- StageUpgradePoint (x 20, z 30, PlotFloor), jamais sur le point du 8e présentoir déjà occupé (ForSlot 8). Passe L607 off
-- (interrupteurs coupés) : au 8e, comme avant. Sans StageUpgradePoint : au 8e. Le faux ne relance pas le client sur le
-- retrait du gabarit ni d'un point : StageLevel est rebasculé pour forcer un passage (poke). Tout est remis ensuite.
do
	check(Data.Get(cid).Upgrades.DisplaySlots == 4, `L-607 mise en place : niveau 4 (trouvé {Data.Get(cid).Upgrades.DisplaySlots})`)
	local stageBefore = cplot:GetAttribute("StageLevel")
	local function poke()
		cplot:SetAttribute("StageLevel", if cplot:GetAttribute("StageLevel") == 1 then 2 else 1)
		flush()
		advance(0.5)
	end
	local function signNear(position)
		local _, board = displaySign()
		if board == nil then
			return false, "aucun panneau des présentoirs"
		end
		local d = flatDistance(board.Position, position)
		return d <= 1, string.format("%.1f stud(s)", d)
	end
	local function upgradePrompt()
		for _, inst in cplot:GetDescendants() do
			if inst.Name == "UpgradePrompt" and inst:IsA("ProximityPrompt") then
				return inst
			end
		end
		return nil
	end
	local stage = make("Attachment", { Name = "StageUpgradePoint" }, floorPart)
	stage.CFrame = CFrame.new(20, 0.15, 30)
	local floorBefore = cid:GetAttribute("FloorStands")
	cid:SetAttribute("FloorStands", 8)
	flush()
	poke()
	local okStage, whyStage = signNear(stage.WorldPosition)
	local okSlot, whySlot = signNear(POINT[8].WorldPosition)
	local template = ASSETS.UI:FindFirstChild("UpgradeSign")
	template.Parent = nil
	poke()
	local prompt = upgradePrompt()
	check(prompt ~= nil and string.sub(prompt.ActionText, 1, 16) == "Build 2nd floor ", `L-607 invite de repli : « Build 2nd floor (…) » ({prompt and prompt.ActionText})`)
	if L607_OFF then
		check(okSlot, `L-607 coupé : panneau au point du 8e présentoir, comme avant ({whySlot})`)
		check(prompt ~= nil and prompt.Parent.Name == "DisplaySlot_08", `L-607 coupé : invite de repli sur DisplaySlot_08, comme avant ({prompt and prompt.Parent.Name})`)
	else
		check(okStage, `L-607 achat de l'étage : panneau sur StageUpgradePoint ({whyStage})`)
		check(not okSlot, `L-607 achat de l'étage : panneau pas sur le point du 8e présentoir occupé ({whySlot})`)
		check(prompt ~= nil and prompt.Parent == stage, `L-607 invite de repli : sur StageUpgradePoint ({prompt and prompt.Parent.Name})`)
	end
	template.Parent = ASSETS.UI
	stage.Parent = nil
	poke()
	local okNo, whyNo = signNear(POINT[8].WorldPosition)
	check(okNo, `L-607 sans StageUpgradePoint : panneau au 8e présentoir, comme avant ({whyNo})`)
	cid:SetAttribute("FloorStands", floorBefore)
	cplot:SetAttribute("StageLevel", stageBefore)
	flush()
	advance(0.5)
	local okBack, whyBack = signAt(9)
	check(okBack, `L-607 sans étage : panneau devant le présentoir 9, comme avant ({whyBack})`)
end

-- T-561 (P0) : portée d'achat du serveur inchangée (ShopService : dans sa parcelle, ou à 30 studs au plus d'un point de
-- panneau de SA parcelle). Point hors parcelle à z local 50 (bord avant à 40).
do
	local level = Data.Get(cid).Upgrades.DisplaySlots
	local cash = Data.Get(cid).Cash
	moveTo(cid, CS.origin * Vector3.new(0, 3, 81))
	advance(0.2)
	local before = #notifies(cid)
	buyStand(cid)
	check(Data.Get(cid).Upgrades.DisplaySlots == level and Data.Get(cid).Cash == cash, "T-561 serveur : à 31 studs du point le plus proche et hors parcelle : achat refusé, rien de débité")
	check(#notifies(cid) == before + 1, "T-561 serveur : refus annoncé au joueur (Notify)")
	moveTo(cid, CS.origin * Vector3.new(0, 3, 79))
	advance(0.2)
	buyStand(cid)
	check(Data.Get(cid).Upgrades.DisplaySlots == level + 1, "T-561 serveur : à 29 studs d'un point de panneau de sa parcelle : achat accepté")
	moveTo(cid, CS.center)
	advance(6)
end
-- T-561 (P0) : invite de repli (UpgradeSign absent) : toujours au prochain présentoir lui-même (DisplaySlot_xx), portée 8,
-- texte « Unlock display ($…) » ; jamais au point du panneau.
do
	local template = ASSETS.UI:FindFirstChild("UpgradeSign")
	template.Parent = nil
	cplot:SetAttribute("StageLevel", 1)
	advance(0.5)
	local level = Data.Get(cid).Upgrades.DisplaySlots
	local want = string.format("DisplaySlot_%02d", 5 + level)
	local prompt
	for _, inst in cplot:GetDescendants() do
		if inst.Name == "UpgradePrompt" and inst.Parent and string.match(inst.Parent.Name, "^Display") then
			prompt = inst
		end
	end
	check(prompt ~= nil and prompt.Parent.Name == want, `T-561 invite de repli : sur {want} (le prochain présentoir), pas sur un point de panneau ({prompt and prompt.Parent.Name})`)
	check(prompt ~= nil and prompt.MaxActivationDistance == 8, `T-561 invite de repli : portée 8 studs ({prompt and prompt.MaxActivationDistance})`)
	check(prompt ~= nil and string.sub(prompt.ActionText, 1, 16) == "Unlock display (", `T-561 invite de repli : « Unlock display (…) » ({prompt and prompt.ActionText})`)
	template.Parent = ASSETS.UI
	advance(0.5)
end

---------------------------------------------------------------- T-318 achat du niveau 5 → 6 (serveur)
-- Le vrai chemin d'achat jusqu'au serveur : à l'étage acheté (niveau 5, FloorStands 8), un achat lève le niveau à 6 au
-- prix littéral de la 1re place d'étage (Economy table 2 et prix du début, L-977 point 3, Cantin 22/12 : 1 600 000 $, avant 6 200 000).
section(`T-318 achat 5 → 6 (passe {PASS})`)
do
	local pe = newProfile8()
	pe.Cash = 100_000_000
	pe.Upgrades.DisplaySlots = 5
	local eve = join("Eve", pe, 3181)
	advance(1)
	moveTo(eve, refsOfShop(shopOf(eve)).center)
	advance(1.1)
	local cash = Data.Get(eve).Cash
	eve:SetAttribute("FloorStands", 8)
	fireAs(eve, "BuyItem", "DisplaySlots")
	flush()
	check(Data.Get(eve).Upgrades.DisplaySlots == 6 and eve:GetAttribute("DisplaySlotsLevel") == 6, "T-318 achat au niveau 5 (étage) : niveau 6 enregistré et publié (DisplaySlotsLevel)")
	check(cash - Data.Get(eve).Cash == 1_600_000, `T-318 achat de la place 31 : 1 600 000 $ débités ({cash - Data.Get(eve).Cash})`)
end

summary(`scénario preuves1-boutique a53 {PASS}`)

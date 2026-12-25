--!nocheck
-- Banc vitrepresentoir (Cantin 21/12). SCENARIO : voir run.sh. Attendus écrits à la main d'après Config/DisplayGlass (V0 du
-- 22/12) : niveau 1 = 1 objet, 3 coups ; niveau 3 = 3 objets, 4 coups ; niveau 2 = 2 objets, 3 coups ; niveau 4 = 5 objets, 5 coups. Prise : 1 s de maintien. Porte : 30 coups.

CLASS_EVENTS.TriggerEnded = true -- L-1051 : absent du faux Roblox d'a32 (PvPController, StealFirstCome)
local MUTANT = string.match(SCENARIO, "^mut%-(.+)$")
local ON = SCENARIO ~= "off"
local WORKS = ON and SCENARIO ~= "sanslignes"
local function patch(key, from, to)
	local source = string.gsub(SOURCES[key], "\r", "")
	local at, stop = string.find(source, from, 1, true)
	assert(at, `patch introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(source, 1, at - 1) .. to .. string.sub(source, stop + 1)
end
local function setFeature(name, value)
	local key = "shared/Config/Features.luau"
	local text, n = string.gsub(SOURCES[key], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[key] = text
end
setFeature("DisplayGlass", ON)
setFeature("DisplayGlassDev", false)
for _, name in if SCENARIO == "prix" then {} else { "SkillTreeV2", "UpgradesList", "DoorBreaker", "ShopLock", "BatFreePvP", "ThiefHitByAnyone", "TutorialSafe", "BeginnerRobShield", "BaseShield", "ShopGlassExitThrough", "ShopGlassRebuildWithInside" } do
	setFeature(name, true)
end
local GLASS, SKILLS = "server/Services/DisplayGlassService.luau", "server/Services/SkillTreeService.luau"
local PVP = "server/Services/PvPService.luau"
if SCENARIO == "sanslignes" then
	patch(PVP, "function PvPService.StealBlocked(", "local function removed(")
	patch(PVP, "return PvPService.StealBlocked(player, plot, slot)", "return nil, nil, nil")
	patch(PVP, "function PvPService.CanRobInside(", "local function removedToo(")
end
local MUTANTS = {
	coup = { GLASS, "glass.Hits - 1, 0)", "glass.Hits - _damage, 0)" }, -- la puissance de l'arme compterait
	prise = { GLASS, "if glass and glass.Id ~= nil then\n\t\treturn `sous", "if false and glass then\n\t\treturn `sous" },
	droit = { GLASS, "api.CanRobInside(player, entry.Shop.Plot)\nend", "true\nend" },
	echange = { GLASS, "\tif glass.Item ~= item then\n", "\tif glass.Item ~= item then\n\t\tglass.Hits = glass.Max\n" }, -- vitre neuve à chaque objet
	fermeture = { GLASS, "clear(current) -- vol fini", "current.Armed = false -- vol fini" },
	tri = { GLASS, "return a.Income > b.Income", "return a.Income < b.Income" },
	profil = { SKILLS, "(key == DORMANT_DOOR_BREAKER or key == DORMANT_DISPLAY_GLASS)", "(key == DORMANT_DOOR_BREAKER)" },
	-- La vitre parlerait avant le bouclier, le verrou, le tuto…
	ordre = { PVP, "lenient: boolean?): (string?, string?, string?)\n", "lenient: boolean?): (string?, string?, string?)\n\tif PvPService.StealBlocked(player, plot, slot) then\n\t\treturn PvPService.StealBlocked(player, plot, slot)\n\tend\n" },
	recasse = { GLASS, "if info.Kind == \"Plot\" then", "if false then" },
	achat = { GLASS, "if shop == nil and open and not newRobbery then", "if false then" }, -- vitre qui tombe devant le voleur
	cible = { GLASS, "if glass and glass.Id ~= nil then\n\t\treturn `sous", "if glass and glass.Hits > 0 then\n\t\treturn `sous" }, -- objet sans vitre invisible à voler
	halo = { GLASS, "if part.Name == RarityHalo.DisplayPart then", "if false then" },
	pv = { GLASS, "TARGET_HP = 1e300", "TARGET_HP = 1e15" },
}
if MUTANT then
	patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu"))))
end
if SCENARIO == "ancien" then -- le chargement d'un serveur d'avant ce lot
	patch(SKILLS, "(key == DORMANT_DOOR_BREAKER or key == DORMANT_DISPLAY_GLASS)", "(key == DORMANT_DOOR_BREAKER)")
	setFeature("DisplayGlass", false)
	ON, WORKS = false, false
elseif SCENARIO == "prix" then
	-- Vrai Config livré (run.sh : source sans coupe), PROD ; seul DisplayGlass est allumé.
	local SkillTree = sharedModule("Config/SkillTree")
	local expected = { 1000, 3800, 3900000, 6100000000, 9000000000000 }
	for level, price in expected do
		check(SkillTree.ById.DisplayGlass.Prices[level] == price, `prix du niveau {level} : {price} (vu : {SkillTree.ById.DisplayGlass.Prices[level]})`)
	end
	check(#SkillTree.ById.DisplayGlass.Prices == 5, "cinq prix")
	summary(`scénario {SCENARIO}`)
	return
end
if MUTANT == "profil" then
	setFeature("DisplayGlass", false) -- la perte ne se voit que coupé
	ON, WORKS = false, false
end

SOURCES["stub/TelemetryService"] = "local T = {} function T.LogEconomy() end function T.LogEvent() end return T"
SOURCES["stub/TutorialService"] = "local T = {} function T.IsActive(p) return IN_TUTO[p] == true end return T"
SOURCES["stub/TrainingService"] = "local T = {} function T.IsTraining(p) return false end return T"
SOURCES["stub/NightCycleService"] = [==[
local N = { Priority = 115 }
function N.IsShielded(player) return SHIELDED[player] == true end
function N.GetShieldPlayed(player) return PLAYED[player] or 3600 end
return N
]==]
IN_TUTO, PLAYED = {}, {}
for _, name in { "TelemetryService", "TutorialService", "TrainingService" } do
	moduleScript(SERVICES, name, "stub/" .. name)
end
moduleScript(SERVICES, "SkillTreeService", SKILLS)
moduleScript(SERVICES, "DisplayGlassService", GLASS)
moduleScript(folder(SERVICES, "PvP"), "ShopAttack", "server/Services/PvP/ShopAttack.luau")
moduleScript(SERVICES:FindFirstChild("PvP"), "RobRules", "server/Services/PvP/RobRules.luau")

-- Modèle de Clément : Root 10 × 10 × 10, verre, 4 fissures, 2 éclats, socle resté après la casse.
local ASSET
if SCENARIO == "modele" or MUTANT == "halo" then
	ASSET = make("Model", { Name = "WIN_Plot_DisplayGlass" })
	local AT = CFrame.new(500, 40, 500)
	local function piece(name, parent, offset, size, transparency)
		return make("Part", { Name = name, CFrame = AT * offset, Size = size, Transparency = transparency }, parent)
	end
	ASSET.PrimaryPart = piece("Root", ASSET, CFrame.new(), Vector3.new(10, 10, 10), 1)
	piece("Stand", ASSET, CFrame.new(0, -4.5, 0), Vector3.new(10, 1, 10), 0)
	piece("Dome", make("Model", { Name = "Intact" }, ASSET), CFrame.new(0, 0.5, 0), Vector3.new(10, 9, 10), 0.6)
	local cracks = make("Model", { Name = "Cracks" }, ASSET)
	for _, n in { 3, 1, 4, 2 } do
		-- Un quart de tour : la largeur de la pièce (X) suit alors la profondeur (Z) de l'objet.
		piece(`Crack_0{n}`, cracks, CFrame.new(5, n, 0) * CFrame.Angles(0, math.rad(90), 0), Vector3.new(4, 1, 0.1), 0.2)
	end
	local shards = make("Model", { Name = "Shards" }, ASSET)
	piece("Shard_01", shards, CFrame.new(4, 0, 0), Vector3.new(2, 2, 0.2), 0.3)
	piece("Shard_02", shards, CFrame.new(-4, 0, 0), Vector3.new(2, 2, 0.2), 0.3)
	ASSET.Parent = folder(ASSETS, "Plots")
end
local sounds = folder(folder(ASSETS, "Sounds"), "Glass")
for _, name in { "Glass_Hit", "Glass_BreakShatter", "Glass_BreakDebris" } do
	make("Sound", { Name = name, PlaybackSpeed = 1 }, sounds)
end

startServer()
local PvP = sharedModule("Config/PvP")
if WORKS then
	print(`prix : {table.concat(sharedModule("Config/SkillTree").ById.DisplayGlass.Prices, " / ")}`) -- pour le compte rendu
end
local GRAB = PvP.StealGrabTime
check(GRAB == 1, "prise : 1 s de maintien")

local function clientOf(player)
	local controllers = folder(folder(CONTROLLERS.Parent, "Of" .. player.Name), "Controllers")
	CLIENT_PLAYER = player
	Players.LocalPlayer = player
	local panel = requireModule(moduleScript(controllers, "PvPController", "client/Controllers/PvPController.luau"), "client")
	local glass = requireModule(moduleScript(controllers, "DisplayGlassController", "client/Controllers/DisplayGlassController.luau"), "client")
	taskLib.spawn(panel.Start)
	taskLib.spawn(glass.Start)
	advance(0.5)
	return panel
end

-- Ada : le Pot de nouilles (présentoir 3) rapporte 60, la Banane (5) 2, les trois autres 1.
local function adaProfile(level)
	local data = victimProfile()
	data.SkillTree = { DisplayGlass = level, GlassThickness = 1 }
	addItem(data, "v-spare", "Z1_Banane")
	return data
end
local ada = join("Ada", adaProfile(2))
local bob = join("Bob")
local cy = join("Cy", victimProfile()) -- niveau 0
advance(1)
local shop, shopC = shopOf(ada), shopOf(cy)
local S = refsOfShop(shop)
local index = shop:GetAttribute("PlotIndex")
local panel = clientOf(bob)
local Glass = SERVICES:FindFirstChild("DisplayGlassService") and serverModule("DisplayGlassService")

local function glasses(plot)
	local out, dir = {}, Workspace:FindFirstChild("DisplayGlass")
	for _, model in if dir then dir:GetChildren() else {} do
		local n, slot = string.match(model.Name, "^PlotGlass_(%d+)_(%d+)$")
		if tonumber(n) == plot:GetAttribute("PlotIndex") then
			out[tonumber(slot)] = model
		end
	end
	return out
end
local function slotsOf(plot)
	local list = {}
	for slot in glasses(plot) do
		table.insert(list, slot)
	end
	table.sort(list)
	return table.concat(list, ",")
end
local function itemAt(slot)
	return shop.DisplayItems:FindFirstChild(string.format("DisplayItem_%02d", slot))
end
local function grab(player, slot, plot)
	plot = plot or shop
	standBy(player, plot, slot)
	advance(0.3) -- l'invite et la vitre à jour
	local n = plot:GetAttribute("PlotIndex")
	fireAs(player, "StealItem", n, slot, "Begin")
	advance(GRAB + 0.1)
	fireAs(player, "StealItem", n, slot, "End")
	flush()
	return CarryService.IsCarrying(player)
end
-- Un coup sur la vitre `slot`, à la cadence du jeu (5 par seconde au plus).
local function hit(player, slot)
	local model = glasses(shop)[slot]
	local id = model and model:GetAttribute("WindowId")
	local tool = player.Character:FindFirstChildOfClass("Tool")
	if tool == nil or tool:GetAttribute("ToolId") == nil then
		giveTool(player)
	end
	advance(0.25)
	if id then
		fireAs(player, "HitWindow", id)
		flush()
	end
end
local function tagged(model)
	return model ~= nil and model:HasTag("HitTarget")
end
local function prompt(slot)
	local found = panel.GetPrompt(itemAt(slot))
	return found ~= nil and found.Enabled
end
local function bubble(slot)
	return glasses(shop)[slot].Intact:GetChildren()[1]
end
local BLOCKED, HINT = "Break the glass first!", "This item is under glass: hit it to break it!"

if SCENARIO == "ancien" then
	section("serveur d'avant ce lot : le niveau acheté est effacé (consigne d'allumage de la Réserve)")
	check(STORE[ada.UserId].SkillTree == nil or STORE[ada.UserId].SkillTree.DisplayGlass == nil, "niveau de la vitre perdu")
	check(STORE[ada.UserId].SkillTree.GlassThickness == 1, "les autres améliorations restent")
	summary(`scénario {SCENARIO}`)
	return
end

if not WORKS then
	section("coupé, ou lignes absentes : le vol d'avant, exactement")
	check(Workspace:FindFirstChild("DisplayGlass") == nil and #notifies(ada) == #notifies(cy), "aucune vitre posée")
	check(STORE[ada.UserId].SkillTree ~= nil and STORE[ada.UserId].SkillTree.DisplayGlass == 2, "amélioration achetée gardée dans le profil")
	local SkillTree = sharedModule("Config/SkillTree")
	check(string.find(SOURCES[GLASS], "DataService", 1, true) == nil, "la vitre n'écrit jamais dans un profil")
	check(SCENARIO == "sanslignes" or SkillTree.ById.DisplayGlass == nil and ada:GetAttribute("Skill_DisplayGlass") == nil, "coupé : rien en vente, aucun attribut")
	check(breakDoor(bob, shop), "Bob casse la porte d'Ada")
	check(select(1, grab(bob, 3)), "Bob prend le meilleur objet tout de suite")
	check(Workspace:FindFirstChild("DisplayGlass") == nil and #notifies(bob, BLOCKED) == 0 and #notifies(bob, HINT) == 0, "ni vitre ni message")
	check(logHas("sans StealBlocked ni CanRobInside", "WARN") == (SCENARIO == "sanslignes"), "accroches absentes : dit une fois, coupé : rien")
	summary(`scénario {SCENARIO}`)
	return
end

section("1. avant le vol : les 2 objets qui rapportent le plus")
local incomes = {}
for slot = 1, 5 do
	incomes[slot] = itemAt(slot):GetAttribute("Income")
end
check(table.concat(incomes, "/") == "1/1/60/1/2", `revenus {table.concat(incomes, " / ")}`)
check(slotsOf(shop) == "3,5", `vitres sur les présentoirs 3 et 5 (vu : {slotsOf(shop)})`)
check(slotsOf(shopC) == "", "niveau 0 : aucune vitre")
check(not tagged(glasses(shop)[3]) and glasses(shop)[3]:GetAttribute("WindowId") == nil, "hors vol : aucune cible à frapper")
local solid = 0
for _, model in glasses(shop) do
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and (part.CanCollide or part.CanQuery or part.CanTouch or not part.Anchored) then
			solid += 1
		end
	end
end
check(solid == 0, "aucune pièce solide, visée ou touchée")
check(glasses(shop)[3]:GetAttribute("GlassHits") == 3 and Glass.GetHits(shop, 3) == 3, "3 coups")

if SCENARIO == "modele" or MUTANT == "halo" then
	section("modèle de Clément étiré à l'objet")
	-- Un objet posé à la main (4 × 6 × 2 studs) à la place de la banane : vitre 5 × 1,12 + 0,8 = 5,28 ; 6 + 1,8 + 0,4 = 8,2 ; 2 × 1,12 + 0,8 = 3,04.
	local item = itemAt(5)
	local dir = item.Parent
	local fake = make("Model", { Name = item.Name })
	fake.PrimaryPart = make("Part", { Name = "Body", CFrame = item:GetPivot() * CFrame.new(0, 3, 0), Size = Vector3.new(4, 6, 2), PivotOffset = CFrame.new(0, -3, 0) }, fake)
	-- Le halo de rareté, plus grand que l'objet, ne change rien aux tailles attendues.
	make("Part", { Name = "RarityHalo", Transparency = 1, CFrame = item:GetPivot() * CFrame.new(0, 3, 0), Size = Vector3.new(5.5, 7.5, 3.5) }, fake)
	fake:SetAttribute("DisplaySlot", 5)
	fake:SetAttribute("Income", item:GetAttribute("Income"))
	local base = item:GetPivot()
	item.Parent = nil
	fake.Parent = dir
	advance(0.5)
	local model = glasses(shop)[5]
	local function size(name)
		return model:FindFirstChild(name, true).Size
	end
	local function same(v, x, y, z)
		return near(v.X, x, 1e-4) and near(v.Y, y, 1e-4) and near(v.Z, z, 1e-4)
	end
	check(same(size("Root"), 5.28, 8.2, 3.04), `Root {size("Root")}`)
	check(same(size("Dome"), 5.28, 7.38, 3.04), "verre : 10 × 9 × 10 du gabarit, étiré axe par axe")
	check(same(size("Crack_01"), 1.216, 0.82, 0.0528), "fissure tournée d'un quart de tour : sa largeur suit la profondeur de l'objet")
	check(near(model.Root.Position.Y - base.Position.Y, 4.1, 1e-4) and near(model.Stand.Position.Y - base.Position.Y, 0.41, 1e-4), "bas de la vitre au pied de l'objet")
	check(model:FindFirstChild("Shards") == nil, "éclats gardés dans le gabarit, pas dans les copies")
	check(not logHas("bulle du code"), "aucun repli signalé")
	fake:Destroy()
	item.Parent = dir
	advance(0.5)
	check(breakDoor(bob, shop), "Bob casse la porte")
	giveTool(bob)
	standBy(bob, shop, 3)
	local function cracks()
		local n = 0
		for _, part in glasses(shop)[3].Cracks:GetChildren() do
			if part.Transparency < 1 then
				n += 1
				check(near(part.Transparency, 0.2, 1e-6), `{part.Name} à sa transparence d'origine`)
			end
		end
		return n
	end
	advance(0.3)
	check(cracks() == 0 and near(bubble(3).Transparency, 0.6), "vitre neuve : aucune fissure")
	hit(bob, 3)
	check(cracks() == 2 and glasses(shop)[3].Cracks.Crack_01.Transparency < 1, "1 coup sur 3 : 2 fissures sur 4, les premières")
	hit(bob, 3)
	check(cracks() == 4, "2 coups : toutes")
	hit(bob, 3)
	check(cracks() == 0 and bubble(3).Transparency == 1, "cassée : verre et fissures cachés")
	check(glasses(shop)[3].Stand.Transparency == 0, "le socle reste")
	local fx = Workspace:FindFirstChild("_DisplayGlassFX")
	check(fx ~= nil and #fx:GetChildren() == 2, "les 2 éclats de Clément partent chez le client")
	advance(2)
	check(#fx:GetChildren() == 0, "éclats retirés")
	summary(`scénario {SCENARIO}`)
	return
end

if SCENARIO == "revue" or MUTANT == "achat" or MUTANT == "cible" or MUTANT == "pv" then
	local function begin(player, plot, slot)
		standBy(player, plot, slot)
		advance(0.5)
		fireAs(player, "StealItem", plot:GetAttribute("PlotIndex"), slot, "Begin")
	end
	section("première vitre achetée pendant que Bob vole chez Cy")
	check(breakDoor(bob, shopC), "porte de Cy cassée (niveau 0)")
	begin(bob, shopC, 3)
	advance(0.4)
	STORE[cy.UserId].SkillTree = { DisplayGlass = 1 }
	advance(0.7)
	fireAs(bob, "StealItem", shopC:GetAttribute("PlotIndex"), 3, "End")
	flush()
	check(CarryService.IsCarrying(bob) and slotsOf(shopC) == "", `la prise commencée aboutit, aucune vitre (vu : {slotsOf(shopC)})`)
	STORE[cy.UserId].SkillTree = { DisplayGlass = 3 }
	advance(0.6)
	check(slotsOf(shopC) == "", "niveau de plus pendant le vol : toujours rien")
	CarryService.Fail(bob, "Bat")
	moveTo(bob, S.outside + S.front * 20)
	WindowService.Rebuild(windowIdOf(shopC))
	advance(1)
	check(shopC:GetAttribute("StealOpen") == nil and slotsOf(shopC) == "1,3,5", `vol fini : 3 vitres, niveau 3 (vu : {slotsOf(shopC)})`)
	check(Glass.GetHits(shopC, 3) == 4, "niveau 3 : 4 coups")

	section("profil passé par un ancien serveur : niveau effacé, rachat possible")
	local eve = join("Eve", (function()
		local data = victimProfile()
		data.SkillTree = { GlassThickness = 1 }
		data.Cash = 5000
		return data
	end)())
	advance(1)
	check(slotsOf(shopOf(eve)) == "", "aucune vitre, aucune erreur")
	fireAs(eve, "BuySkill", "DisplayGlass")
	advance(1)
	check(STORE[eve.UserId].SkillTree.DisplayGlass == 1 and slotsOf(shopOf(eve)) == "3", `niveau 1 racheté, 1 vitre (vu : {slotsOf(shopOf(eve))})`)
	check(STORE[eve.UserId].SkillTree.GlassThickness == 1, "ses autres améliorations sont là")

	section("deux voleurs, distance, dégâts énormes")
	check(breakDoor(bob, shop), "porte d'Ada cassée")
	advance(1.2)
	moveTo(bob, refsOfShop(shop).center)
	local away = (rootOf(bob).Position - glasses(shop)[3].Root.Position).Magnitude - glasses(shop)[3].Root.Size.Magnitude / 2
	hit(bob, 3)
	advance(0.5) -- WindowHitSmooth garde un coup trop loin 0,25 s au cas où il arrive
	check(away > 10 and PvPService.CanRobInside(bob, shop, true), `Bob dans la boutique, à {math.floor(away)} studs du bord de la vitre`)
	check(Glass.GetHits(shop, 3) == 3, "à plus de 10 studs : rien")
	DAMAGE[bob] = 1e15
	standBy(bob, shop, 3)
	hit(bob, 3)
	check(Glass.GetHits(shop, 3) == 2, "dégâts de 1e15 : 1 coup")
	standBy(cy, shop, 3)
	hit(cy, 3)
	check(Glass.GetHits(shop, 3) == 1, "coup de Cy sur la même vitre : compté avec celui de Bob")
	hit(bob, 3)
	check(Glass.GetHits(shop, 3) == 0 and glasses(shop)[3]:GetAttribute("GlassBroken") == true, "3e coup, à deux : cassée")
	check(grab(cy, 3), "cassée pour les deux : Cy prend l'objet")
	CarryService.Fail(cy, "Bat")
	advance(0.5)

	section("objet sans pièce, donc sans vitre à frapper : il reste volable")
	local item = itemAt(5)
	local dir = item.Parent
	local fake = make("Model", { Name = item.Name })
	fake:SetAttribute("DisplaySlot", 5)
	fake:SetAttribute("Income", 2)
	item.Parent = nil
	fake.Parent = dir
	advance(0.5)
	check(glasses(shop)[5] == nil and fake:GetAttribute("UnderGlass") == nil, "ni vitre, ni invite retirée")
	check(grab(bob, 5) and #notifies(bob, BLOCKED) == 0, "Bob le prend, sans refus de la vitre")
	summary(`scénario {SCENARIO}`)
	return
end

if SCENARIO == "dedans" or MUTANT == "recasse" then
	section("porte refaite avec Bob dedans, puis recassée par Cy")
	local function breakGlass(player, slot)
		standBy(player, shop, slot)
		advance(1.2) -- le débit de HitWindow, vidé par la porte, revient
		for _ = 1, 3 do
			hit(player, slot)
		end
	end
	check(breakDoor(bob, shop), "Bob casse la porte")
	breakGlass(bob, 3)
	check(Glass.GetHits(shop, 3) == 0, "vitre 3 cassée")
	advance(31, 0.1)
	check(not WindowService.IsBroken(windowIdOf(shop)) and shop:GetAttribute("StealOpen") == true, "porte refaite après 30 s, Bob dedans peut encore voler")
	check(Glass.GetHits(shop, 3) == 0 and Glass.GetHits(shop, 5) == 3, "son braquage dure : la vitre 3 reste cassée")
	standBy(bob, shop, 5)
	hit(bob, 5)
	check(Glass.GetHits(shop, 5) == 2, "vitre 5 entamée")
	check(breakDoor(cy, shop), "Cy recasse la porte")
	advance(0.5)
	check(Glass.GetHits(shop, 3) == 3 and Glass.GetHits(shop, 5) == 3 and tagged(glasses(shop)[3]), "nouveau braquage : vitres neuves, à casser")
	section("verrou du propriétaire, Bob dedans")
	breakGlass(bob, 3)
	moveTo(cy, refsOfShop(shopC).center)
	advance(31, 0.1)
	shop:SetAttribute("LockedUntil", Workspace:GetServerTimeNow() + 60)
	advance(1)
	check(shop:GetAttribute("StealOpen") == nil, "porte refaite et verrouillée : vol fini")
	check(Glass.GetHits(shop, 3) == 3 and not tagged(glasses(shop)[3]), "vitres neuves, plus rien à frapper")
	local said = #notifies(bob, BLOCKED)
	check(not grab(bob, 3) and #notifies(bob, BLOCKED) == said, "prise refusée par le verrou, pas par la vitre")
	summary(`scénario {SCENARIO}`)
	return
end

section("2. porte cassée : l'objet sous vitre ne se prend pas, les autres oui")
check(breakDoor(bob, shop), "Bob casse la porte d'Ada")
advance(0.5)
check(tagged(glasses(shop)[3]) and tagged(glasses(shop)[5]), "les 2 vitres deviennent des cibles")
check(not grab(bob, 3), "prise refusée au présentoir 3")
check(#notifies(bob, BLOCKED) >= 1, "message : casser la vitre d'abord")
check(#notifies(bob, HINT) == 1 and #notifies(ada, HINT) == 0, "conseil donné une fois au voleur, jamais à Ada")
standBy(bob, shop, 3)
advance(0.6)
check(not prompt(3) and not prompt(5) and prompt(1), "invite de vol : absente sous vitre, là ailleurs")
check(grab(bob, 1), "présentoir 1 sans vitre : pris")

section("3. qui a le droit de frapper")
giveTool(bob)
standBy(bob, shop, 3)
hit(bob, 3)
check(Glass.GetHits(shop, 3) == 3, "Bob porte un objet : son coup ne compte pas")
CarryService.Fail(bob, "Bat")
advance(0.5)
giveTool(ada)
standBy(ada, shop, 3)
hit(ada, 3)
check(Glass.GetHits(shop, 3) == 3, "Ada, propriétaire : sa vitre n'a rien")
moveTo(bob, S.outside)
hit(bob, 3)
check(Glass.GetHits(shop, 3) == 3, "de dehors : rien")

section("3 bis. bouclier, tuto et débutant protégé : leurs refus d'abord")
local SHIELD = "This shop has a shield! It ends in"
local said = #notifies(bob, BLOCKED)
shop:SetAttribute("BaseShieldUntil", Workspace:GetServerTimeNow() + 600)
advance(3)
hit(bob, 3)
standBy(bob, shop, 3)
hit(bob, 3)
check(Glass.GetHits(shop, 3) == 3 and #notifies(bob, SHIELD) >= 1, "bouclier de base : la vitre ne se frappe pas, message du bouclier")
advance(3)
local shielded = #notifies(bob, SHIELD)
check(not grab(bob, 3) and #notifies(bob, BLOCKED) == said and #notifies(bob, SHIELD) > shielded, "prise sous vitre : refus du bouclier, pas de la vitre")
check(not grab(bob, 1), "prise sans vitre : refusée aussi par le bouclier")
shop:SetAttribute("BaseShieldUntil", nil)
PLAYED[ada] = 10
standBy(bob, shop, 3)
advance(3)
hit(bob, 3)
check(Glass.GetHits(shop, 3) == 3 and #notifies(bob, "This player is new") >= 1, "débutant protégé : pareil")
check(not grab(bob, 3) and #notifies(bob, BLOCKED) == said, "débutant protégé : son refus, pas celui de la vitre")
PLAYED[ada] = nil
advance(0.5)

section("4. trois coups, quelle que soit l'arme ; cassée pour tous")
DAMAGE[bob] = 1
standBy(bob, shop, 3)
hit(bob, 3)
check(Glass.GetHits(shop, 3) == 2 and glasses(shop)[3]:GetAttribute("GlassHits") == 2, "poings (1 de puissance) : 1 coup")
DAMAGE[bob] = 200000
hit(bob, 3)
check(Glass.GetHits(shop, 3) == 1, "meilleure arme (200 000) : 1 coup aussi")
check(near(bubble(3).Transparency, 0.72), "vitre encore là")
check(not grab(bob, 3), "1 coup restant : prise toujours refusée")
hit(bob, 3)
check(Glass.GetHits(shop, 3) == 0 and glasses(shop)[3]:GetAttribute("GlassBroken") == true, "3e coup : cassée (attribut lu par tous)")
check(bubble(3).Transparency == 1 and not tagged(glasses(shop)[3]), "verre caché, plus rien à frapper")
check(Glass.GetHits(shop, 5) == 3, "l'autre vitre n'a rien")
local fx = Workspace:FindFirstChild("_DisplayGlassFX")
check(fx ~= nil and #fx:GetChildren() == 14, "14 éclats de repli chez le client")
advance(0.5)
check(prompt(3), "l'invite de vol revient")
check(grab(bob, 3), "prise permise après la casse")
advance(0.3)
check(glasses(shop)[3] == nil, "objet parti : la vitre est rangée")
CarryService.Fail(bob, "Bat")
advance(0.5)
check(itemAt(3) ~= nil and Glass.GetHits(shop, 3) == 0 and not tagged(glasses(shop)[3]), "objet rendu pendant le vol : la vitre reste cassée")

section("5. objet échangé ou retiré sous la vitre entamée")
standBy(bob, shop, 5)
hit(bob, 5)
local before = Glass.GetHits(shop, 5)
check(before == 2, `vitre 5 entamée ({before} coups restants)`)
STORE[ada.UserId].Display["5"] = nil -- la banane retirée, l'autre posée aussitôt
local ok, why = DisplayService.PlaceItem(ada, "v-spare", 5)
check(ok, `Ada, chez elle pendant le vol, pose un autre objet au présentoir 5 ({why})`)
advance(0.5)
check(itemAt(5):GetAttribute("ItemUid") == "v-spare", "objet échangé")
check(Glass.GetHits(shop, 5) == 2 and tagged(glasses(shop)[5]), "même vitre, 2 coups restants")
check(not grab(bob, 5), "le nouvel objet est protégé aussi")
DisplayService.Hold(ada, "v-spare") -- retiré du présentoir
advance(0.5)
check(glasses(shop)[5] == nil, "objet retiré : ni vitre ni cible")
DisplayService.Release(ada, "v-spare")
advance(0.5)
check(Glass.GetHits(shop, 5) == 2 and tagged(glasses(shop)[5]), "objet remis : la vitre revient avec ses 2 coups")

section("6. boutique refermée : vitres neuves")
moveTo(bob, S.outside + S.front * 20)
WindowService.Rebuild(windowIdOf(shop))
advance(1)
check(shop:GetAttribute("StealOpen") == nil, "porte refaite, vol fini")
check(slotsOf(shop) == "3,5", `2 vitres de nouveau (vu : {slotsOf(shop)})`)
local fresh, targets = true, 0
for slot, model in glasses(shop) do
	fresh = fresh and Glass.GetHits(shop, slot) == 3 and model:GetAttribute("GlassBroken") == false
	targets += if tagged(model) then 1 else 0
end
check(fresh and targets == 0, "3 coups chacune, plus aucune cible")
check(bubble(3).Transparency < 1 and itemAt(3):GetAttribute("UnderGlass") == nil, "verre remis, objet libre pour Ada")
STORE[ada.UserId].Display["2"] = nil
ok = DisplayService.PlaceItem(ada, "v-banana", 2)
advance(0.5)
check(ok and slotsOf(shop) == "2,3", `Ada pose l'autre banane (2 aussi) au 2 : le plus petit numéro à égalité, la vitre suit (vu : {slotsOf(shop)})`)

section("7. durée d'un vol, porte + vitre + prise (coups à la cadence du jeu)")
check(breakDoor(bob, shop), "porte recassée")
advance(0.5)
standBy(bob, shop, 3)
giveTool(bob)
local from = now()
local id = glasses(shop)[3]:GetAttribute("WindowId")
local shots = 0
while Glass.GetHits(shop, 3) > 0 and shots < 20 do
	fireAs(bob, "HitWindow", id)
	shots += 1
	flush()
	if Glass.GetHits(shop, 3) > 0 then
		advance(0.2)
	end
end
check(shots == 3 and near(now() - from, 0.4, 0.05), `vitre du niveau 2 : 3 coups, {string.format("%.2f", now() - from)} s`)

section("8. boutique protégée, niveau 0 et départ")
IN_TUTO[ada] = true
standBy(bob, shop, 2)
hit(bob, 2)
check(Glass.GetHits(shop, 2) == 3, "victime dans son tuto : la vitre ne se frappe pas")
IN_TUTO[ada] = nil
moveTo(ada, refsOfShop(shop).center)
check(breakDoor(bob, shopC), "Bob casse la porte de Cy (niveau 0)")
check(grab(bob, 3, shopC), "aucune vitre : pris tout de suite")
CarryService.Fail(bob, "Bat")
advance(0.3)
leave(ada)
advance(1)
check(slotsOf(shop) == "" and Glass.GetHits(shop, 3) == nil, "départ d'Ada : plus aucune vitre")
check(#Workspace.DisplayGlass:GetChildren() == 0, "plus aucun modèle, donc plus aucune cible")
local dan = join("Dan", adaProfile(4))
advance(1)
check(slotsOf(shopOf(dan)) == "1,2,3,4,5" and Glass.GetHits(shopOf(dan), 1) == 5, "niveau 4 : 5 objets, 5 coups")

section("9. amélioration en vente")
local skill = sharedModule("Config/SkillTree").ById.DisplayGlass
check(skill.Category == "Defense" and skill.MaxLevel == 5 and #skill.Prices == 5 and skill.Coded == 5, "onglet Defense, 5 niveaux")
check(skill.Labels[1] == "1 item, 3 hits" and skill.Labels[5] == "8 items, 6 hits" and skill.Bonus[2] == "2 items, 3 hits", "textes")
local door = sharedModule("Config/SkillTree").ById.GlassThickness
check(table.concat(skill.Prices, "/") == table.concat(door.Prices, "/"), "mêmes prix que Reinforced Door")

section("sortie")
check(not logHas("[DisplayGlassService]", "WARN") and not logHas("DisplayGlassController", "WARN") and not logHas("tick", "WARN"), "aucune erreur")
summary(`scénario {SCENARIO}`)

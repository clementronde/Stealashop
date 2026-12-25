-- Scénarios du banc armes812 (voir run.sh). Attendus écrits à la main : ligne L-993, notes du 22/12 et du 23/12.
Random = { new = function() return { NextInteger = function(_, a) return a end } end }

-- Les 21 armes d'avant : Id, puissance, prix de Config/Tools (table active), prix en jeu (auras retirées : + l'aura du kit).
local OLD = {
	{ "Fists", 1, 0, 0 }, { "Plunger", 2, 110, 110 }, { "FryingPan", 3, 190, 190 }, { "Wrench", 5, 400, 530 }, { "Machete", 11, 2700, 2700 },
	{ "TikiClub", 22, 28000, 28000 }, { "StoneAxe", 47, 210000, 210000 }, { "Crowbar", 100, 600000, 1000000 }, { "Shovel", 180, 4700000, 4700000 },
	{ "CactusClub", 330, 7600000, 7600000 }, { "Pickaxe", 600, 18000000, 18000000 }, { "ShipOar", 1100, 62000000, 62000000 },
	{ "Hammer", 2000, 40000000, 250000000 }, { "Anchor", 5400, 7.1e9, 7.1e9 }, { "IcePick", 15000, 84e9, 84e9 }, { "Sledgehammer", 40000, 1.1e12, 2.2e12 },
	{ "FireAxe", 60000, 800e12, 800e12 }, { "ObsidianAxe", 77000, 2.2e15, 2.2e15 }, { "AngleGrinder", 100000, 6e15, 12e15 },
	{ "Chainsaw", 140000, 23e15, 23e15 }, { "MagmaHammer", 200000, 90e15, 90e15 },
}
-- Force : puissance × 20 (aura Royal du kit) ; PV : 6,5 s à 5 coups/s contre 3 %/s de régénération, soit 32,5 / 1,195 par dégât.
local NEW = {
	[8] = { Id = "FishBone", Name = "Fish Bone", Power = 800000, Price = 6000000000000000000, Shown = "$6Qi", Force = 16000000, HP = 435146444,
		Idle = "ToolIdle_FishBone", Hits = { "Hit_FishBone_Lash", "Hit_FishBone_Slap", "Hit_FishBone_Flick" }, Asset = "TOOL_AreteDePoisson" },
	[9] = { Id = "SailAxe", Name = "Sail Axe", Power = 3200000, Price = 200000000000000000000, Shown = "$200Qi", Force = 64000000, HP = 1740585774,
		Idle = "ToolIdle_ObsidianAxe", Hits = { "Hit_Obsidian_Cleave", "Hit_Obsidian_Reap", "Hit_Obsidian_Rise" }, Asset = "TOOL_HacheVoile" },
	[10] = { Id = "GoldKhopesh", Name = "Gold Khopesh", Power = 12800000, Price = 2000000000000000000000, Shown = "$2Sx", Force = 256000000, HP = 6962343096,
		Idle = "ToolIdle_Machete", Hits = { "Hit_Machete_DiagDown", "Hit_Khopesh_Slice", "Hit_Machete_DiagUp" }, Asset = "TOOL_KhopeshDOr" },
	[11] = { Id = "MorningStar", Name = "Morning Star", Power = 51200000, Price = 20000000000000000000000, Shown = "$20Sx", Force = 1024000000, HP = 27849372385,
		Idle = "ToolIdle_MagmaHammer", Hits = { "Hit_Magma_Meteor", "Hit_Magma_Sweep", "Hit_MorningStar_Erupt" }, Asset = "TOOL_MasseDArmes" },
	[12] = { Id = "GoldTrident", Name = "Gold Trident", Power = 204800000, Price = 225000000000000000000000, Shown = "$225Sx", Force = 4096000000, HP = 111397489540,
		Idle = "ToolIdle_GoldTrident", Hits = { "Hit_Trident_Thrust", "Hit_Trident_Stab", "Hit_Trident_Sweep" }, Asset = "TOOL_TridentDOr" },
}
local function yes() return true end
local function no() return false end
local function series(list) return if list then table.concat(list, " ") else "nil" end
local function held(id) -- le Tool en main, réduit à son attribut
	return { GetAttribute = function(_, name) return if name == "ToolId" then id else nil end }
end

-- Profil qui possède et porte `id`, vu par les vraies fonctions de ToolService et de ShopService.
local function owner(W, id)
	local Tools = W.config("Tools")
	local data = { Tools = { Owned = { "Fists", "MagmaHammer", id }, Equipped = id }, Upgrades = {} }
	local attributes = {}
	local player = { SetAttribute = function(_, name, value) attributes[name] = value end }
	local DataService = { Get = function() return data end }
	local api = W.extract("server/Services/ToolService.luau", "local function owns(", "\nlocal function auraMultiplier(", { Tools = Tools }, "player: Player): number return 0 end\nreturn { owns = owns, equipped = equippedDef }")
	local gave = 0
	local ToolService = { RefreshDamage = function() end, GetEquippedId = function() return api.equipped(data).Id end, Owns = function(_, what) return api.owns(data, what) end }
	W.extract("server/Services/ToolService.luau", "function ToolService.Equip(", "\nend\n", {
		ToolService = ToolService, Tools = Tools, DataService = DataService, owns = api.owns,
		giveTool = function() gave += 1 end, ensureBat = function() end, ensureTool = function() end,
	})
	local publish = W.extract("server/Services/ShopService.luau", "local function publish(", "\nend\n", {
		DataService = DataService, Tools = Tools, ToolService = ToolService, Upgrades = { List = {} },
		OWNED_TOOLS_ATTRIBUTE = "OwnedTools", EQUIPPED_TOOL_ATTRIBUTE = "EquippedTool",
	}, "\nreturn publish")
	return { data = data, player = player, attributes = attributes, equipped = function() return api.equipped(data) end, equip = function(what) return ToolService.Equip(player, what) end, publish = function() publish(player) end }
end

-- `last` : dernière zone ouverte (7 ou moins : aucune des cinq armes).
local function state(tag, W, last)
	local Tools, Zones, AuraMerge, Animations = W.config("Tools"), W.config("Zones"), W.config("AuraMerge"), W.shared("Contract/Animations")
	local ToolIdle, HitVariants, BodyHits = W.shared("Anim/ToolIdle"), W.shared("Anim/HitVariants"), W.shared("Anim/BodyHits")
	local Format, Rules, Monetization, ProductIds = W.shared("Format"), W.shared("UnlockBannerRules"), W.config("Monetization"), W.config("ProductIds")
	local added = math.max(last - 7, 0)
	same(#Tools.List, 21 + added, tag .. " : nombre d'armes")
	for index, want in OLD do
		local tool = Tools.List[index]
		check(tool.Id == want[1] and tool.Order == index and tool.Power == want[2] and tool.Price == want[3], `{tag} : {want[1]} au rang {index}, {want[2]} à {want[3]} $ (obtenu {tool.Id}, {tool.Power} à {tool.Price} $)`)
		-- 23/12 : l'aura Royal est payée une seule fois, avec l'arme de la zone 6 : Magma Hammer à 90 Qa, zone 7 ouverte ou non.
		local shown = want[4]
		same(AuraMerge.ToolPrice(tool), shown, `{tag} : prix en jeu de {want[1]}`)
	end
	local spec = {}
	for _, anim in Animations.Player do
		check(spec[anim.Name] == nil, `{tag} : {anim.Name} une seule fois au contrat`)
		spec[anim.Name] = anim
	end
	local ladder, all = {}, {}
	for _, tool in Tools.List do
		table.insert(ladder, { Id = tool.Id, Order = tool.Order, Price = AuraMerge.ToolPrice(tool) })
		all[tool.Id] = true
	end
	for zone = 8, 12 do
		local want = NEW[zone]
		local here, tool = `{tag}, {want.Id}`, Tools.ById[want.Id]
		same(Monetization.ItemRobux.ByItem[want.Id], nil, here .. " : pas de produit Robux")
		same(ProductIds["Weapon" .. want.Id], nil, here .. " : pas d'Id de produit")
		if zone > last then
			same(tool, nil, here .. " : absente, zone éteinte")
			same(Zones[zone], nil, `{tag} : pas de zone {zone}`)
			same(ToolIdle.nameFor(held(want.Id), false), nil, here .. " : tenue de Roblox, sans erreur")
			local p = owner(W, want.Id)
			same(p.equipped().Id, "Fists", here .. " possédée, zone éteinte : poings en main")
			same(p.equip(want.Id), false, here .. " : équipement refusé")
			p.publish()
			same(p.attributes.OwnedTools, "Fists,MagmaHammer", here .. " : pas montrée au client")
			same(p.equip("MagmaHammer"), true, here .. " : une autre arme s'équipe")
			same(series(p.data.Tools.Owned), "Fists MagmaHammer " .. want.Id, here .. " : gardée dans le profil")
			continue
		end
		if tool == nil then check(false, here .. " : absente, zone ouverte") continue end
		check(tool.DisplayName == want.Name and tool.Asset == want.Asset and tool.Order == zone + 14 and Tools.List[zone + 14] == tool, `{here} : nom, modèle, rang {tool.Order}`)
		check(tool.TargetZones[1] == zone and tool.TargetZones[2] == zone, here .. " : zone visée")
		same(tool.Power, want.Power, here .. " : puissance")
		same(tool.Price, want.Price, here .. " : prix")
		same(Format.money(AuraMerge.ToolPrice(tool)), want.Shown, here .. " : prix montré")
		same(AuraMerge.ToolPrice(tool), want.Price, here .. " : prix en jeu, sans repayer l'aura Royal")
		same(AuraMerge.ToolPower(tool), want.Force, here .. " : dégâts d'un coup en jeu")
		local Z = Zones[zone]
		check(#Z.Kit == 2 and Z.Kit[1] == want.Id and Z.Kit[2] == "Royal", `{here} : arme du kit de la zone {zone} ({series(Z.Kit)})`)
		same(Z.AdvisedDamage, want.Force, here .. " : force du panneau")
		same(Z.WindowHP, want.HP, here .. " : PV de la vitrine")
		-- Coups et attente : au contrat, et choisis par le vrai code.
		same(series(tool.HitAnimations), series(want.Hits), here .. " : coups")
		check(spec[tool.HitAnimation] ~= nil, here .. " : coup de repli au contrat")
		for _, name in want.Hits do
			local upper, full = spec[name], spec[name .. "_Full"]
			check(upper ~= nil and upper.UpperBodyOnly == true and upper.Marker == "Impact" and not upper.Loop, `{here} : {name} au contrat, haut du corps`)
			check(full ~= nil and full.UpperBodyOnly == nil and full.Marker == "Impact" and not full.Loop, `{here} : {name}_Full au contrat, corps entier`)
		end
		for _, name in { want.Idle, want.Idle .. "_Full" } do
			local idle = spec[name]
			check(idle ~= nil and idle.Loop == true and idle.Marker == nil and (idle.UpperBodyOnly == true) == (name == want.Idle), `{here} : attente {name} au contrat`)
		end
		same(ToolIdle.nameFor(held(want.Id), false), want.Idle, here .. " : attente en marche")
		same(ToolIdle.fullFor(held(want.Id)), want.Idle .. "_Full", here .. " : attente à l'arrêt")
		local def = HitVariants.forWeapon(tool, yes)
		same(series(BodyHits.names(def, true, yes)), series(want.Hits), here .. " : coups en marche")
		same(series(BodyHits.names(def, false, yes)), table.concat(want.Hits, "_Full ") .. "_Full", here .. " : coups à l'arrêt")
		same(series(BodyHits.names(HitVariants.forWeapon(tool, no), false, no)), series(want.Hits), here .. " : rien de posé, pas d'erreur")
		-- Le profil qui l'avait avant la fermeture la retrouve ; le bandeau « Unlock » la propose à qui peut la payer.
		local p = owner(W, want.Id)
		p.publish()
		check(p.equipped().Id == want.Id and p.attributes.OwnedTools == "Fists,MagmaHammer," .. want.Id and p.attributes.EquippedTool == want.Id, here .. " : possédée et en main")
		local owned = table.clone(all)
		owned[want.Id] = nil
		for later = zone + 1, 12 do owned[NEW[later].Id] = nil end
		local offered = Rules.BestAffordable(ladder, owned, want.Price * 1.01)
		same(offered and offered.Id, want.Id, here .. " : proposée par le bandeau")
		same(Rules.BestAffordable(ladder, owned, want.Price * 0.99), nil, here .. " : pas proposée sans l'argent")
	end
	same(Rules.BestAffordable(ladder, all, 1e30), nil, tag .. " : tout possédé, rien à proposer")
	local ids = {}
	for id in W.config("Cosmetics").ById do ids[id] = true end
	for _, upgrade in W.config("Upgrades").List do ids[upgrade.Id] = true end
	for _, tool in Tools.List do check(ids[tool.Id] == nil, `{tag} : {tool.Id}, Id d'achat unique`) end
end

local DEV = DEV_GAME
state("éteint, PROD", world({}, 0), 6)
if not MUTANT then state("éteint, DEV", world({}, DEV), 6) end
-- Chaque zone allumée seule : rien ne s'ouvre sans les précédentes (Config/Rarities), donc aucune arme.
for zone = if MUTANT then 13 else 8, 12 do state(`Zone{zone} seule`, world({ `Zone{zone}` }, 0), 6) end
-- Chaque zone, la dernière ouverte, puis toutes.
local flags = {}
for zone = 7, 12 do
	table.insert(flags, `Zone{zone}`)
	if zone == 12 or not MUTANT then state(`zones 7 à {zone}`, world(flags, 0), zone) end
end
local dev = {}
for _, flag in flags do table.insert(dev, flag .. "Dev") end
if not MUTANT then
	state("zones 7 à 12 par …Dev, DEV", world(dev, DEV), 12)
	state("zones 7 à 12 par …Dev, PROD", world(dev, 0), 6)
	state("zone 10 sautée", world({ "Zone7", "Zone8", "Zone9", "Zone11", "Zone12" }, 0), 9)
end

-- Sans les armes intermédiaires (Features.WeaponsV2 coupé) : l'arme de la zone ouverte suit la dernière, rangs sans trou.
do
	local path = "shared/Config/Features.luau"
	local kept = SOURCES[path]
	local cut, n = string.gsub(kept, "\n\tWeaponsV2(D?e?v?) = true,", "\n\tWeaponsV2%1 = false,")
	check(n == 2, `WeaponsV2 et WeaponsV2Dev coupés dans la copie ({n})`)
	SOURCES[path] = cut
	local W = world({ "Zone7", "Zone8" }, 0)
	local List = W.config("Tools").List
	for index, tool in List do same(tool.Order, index, `WeaponsV2 coupé : rang de {tool.Id}`) end
	same(List[#List].Id, "FishBone", "WeaponsV2 coupé, zone 8 ouverte : Fish Bone en dernier")
	same(W.config("Zones")[8].Kit[1], "FishBone", "WeaponsV2 coupé : kit de la zone 8")
	SOURCES[path] = kept
end

-- Contrat : les 20 lignes de Clément, telles quelles ; ContractChecker (vraie fonction), zones éteintes.
do
	local W = world({}, DEV)
	local Animations = W.shared("Contract/Animations")
	local spec, count = {}, 0
	for _, anim in Animations.Player do spec[anim.Name] = anim end
	local fresh = {}
	for line in string.gmatch(CONTRAT, "[^\n]+") do
		count += 1
		local name = string.match(line, 'Name = "([%w_]+)"')
		fresh[name] = true
		local s = spec[name]
		check(s ~= nil and tostring(s.Loop) == string.match(line, "Loop = (%w+)") and s.Priority == string.match(line, 'Priority = "(%w+)"') and s.Marker == string.match(line, 'Marker = "(%w+)"') and (s.UpperBodyOnly == true) == (string.find(line, "UpperBodyOnly = true", 1, true) ~= nil), `contrat : {name} comme dans la note`)
	end
	same(count, 20, "contrat : lignes de la note")
	for _, posed in { false, true } do
		local tag = if posed then "les 20 posées" else "les 20 absentes"
		local kids = {}
		for name in spec do
			if posed or not fresh[name] then
				table.insert(kids, { Name = name, ClassName = "Animation", AnimationId = "rbxassetid://1", IsA = function(_, class) return class == "Animation" end })
			end
		end
		local folder = {
			GetFullName = function() return "Player" end,
			GetChildren = function() return kids end,
			FindFirstChild = function(_, name) for _, kid in kids do if kid.Name == name then return kid end end return nil end,
		}
		local red, orange = {}, {}
		local run = W.extract("server/Services/ContractChecker.luau", "local function checkAnimFolder(", "\nend\n", {
			Animations = Animations, nearName = function() return nil end, note = function() end,
			problem = function(_, text) table.insert(red, text) end, pending = function(_, text) table.insert(orange, text) end,
		}, "\nreturn checkAnimFolder")
		run(folder, Animations.Player, {})
		check(#red == 0, `ContractChecker, {tag} : aucune ligne rouge {red[1] or ""}`)
		same(#orange, if posed then 0 else 1, `ContractChecker, {tag} : lignes orange`)
	end
end
print(`banc armes812 : {checks} vérification(s), {fails} échec(s)`)

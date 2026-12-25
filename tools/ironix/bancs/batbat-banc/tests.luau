-- Banc batbat (L-1043 ; voir run.sh) : Bat Bat, l'arme de la 3e nuit gagnée. run.sh pose devant : SOURCES.actuel (src), monde.luau du
-- banc ancienprofil, PASSE (« dev », « prod » ou « coupe » : au DEV, NightBatBatDev à false) et PARTIE (nil : tout). Attendus écrits à la
-- main : demande de Clément (L-1043) et règles de Cantin (25/12).
local total, echecs = 0, 0
local function verifie(ok, label)
	total += 1
	if not ok then
		echecs += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("  ok " .. label)
	end
end
local function egal(got, want, label)
	verifie(got == want, `{label} : attendu {tostring(want)}, obtenu {tostring(got)}`)
end
local function partie(name, f)
	if (PARTIE == nil or PARTIE == name) and (PASSE == "dev" or name == "comme-avant") then
		f()
	end
end

local GAME = if PASSE == "prod" then 10774998269 else 10774974820
local MUET = setmetatable({}, { __index = function(_, name)
	return if name == "Priority" or name == "Init" or name == "Start" then nil else function() end
end })
local VRAIS = { "DataService", "ToolService", "ShopService" }

-- `modele` : « pose » (TOOL_BatBat de Clément), « vide » (sans Handle) ou nil (absent). Les autres armes : poignée grise.
local function serveur(modele, vrais, plus)
	local bouchons = plus or {}
	bouchons.VendorService = function(server) -- posé avant le premier module, comme une place publiée
		local tools = node(server, "Folder", "Tools", node(server, "Folder", "Assets", server.game:FindFirstChild("ReplicatedStorage")))
		if modele then
			local tool = node(server, "Tool", "TOOL_BatBat", tools)
			if modele == "pose" then
				node(server, "MeshPart", "Handle", tool)
				local oeil = node(server, "MeshPart", "OeilOuvert", tool)
				oeil.Transparency = 1
			end
		end
		return MUET
	end
	return Serveur({ gameId = GAME, vrais = vrais or VRAIS, bouchons = bouchons, passKo = true })
end
local function module(s, path)
	local at = s.game:FindFirstChild("ReplicatedStorage"):FindFirstChild("Shared")
	for part in string.gmatch(path, "%w+") do
		at = at:FindFirstChild(part)
	end
	return at
end

local STORE
local UID = 7000
local function profil(nuits, armes, equipee, cash)
	return {
		Version = 8, Cash = cash or 5e18, Economy = 2, EconomyWeightV2 = true, ItemCatalog = 3, ShopLayout = 1, DefensesRetired = true,
		Stats = { Speed = 6e15, Strength = 0 }, Upgrades = { Treadmill = 24, Bench = 0, DisplaySlots = 4, UnboxBenches = 0 },
		Tools = { Owned = armes, Equipped = equipee }, NightsSurvived = nuits,
		Items = { ["O-1"] = { Id = "Z1_ChocolatDeDubai", Source = "NPC", At = 1797000001, Zone = 1, Weight = 7 } }, Display = { ["1"] = "O-1" },
		Purchases = { ["RECU-1"] = 1797100001 }, Tutorial = { Step = 13, Done = true }, BestHeistZone = 9,
	}
end
local function range(s, data)
	STORE = s.Data.GetStoreName()
	UID += 1
	Base[STORE] = Base[STORE] or {}
	Base[STORE]["Player_" .. UID] = { Data = Copie(data), MetaData = { ProfileCreateTime = 1794000000, SessionLoadCount = 3, LastUpdate = Monde.START, MetaTags = {} }, RobloxMetaData = {}, UserIds = { UID }, GlobalUpdates = { 0, {} } }
	return UID
end
local function sauve(id)
	return Copie(Base[STORE]["Player_" .. id].Data)
end
local function outils(data)
	return `{table.concat(data.Tools.Owned, " ")} | {data.Tools.Equipped}`
end
local function arrive(s, id)
	local p = s.arrive("J" .. id, id)
	Attendre(0.5)
	return p
end
local function part(s, p, id)
	s.part(p)
	Attendre(3)
	return sauve(id)
end
local function demande(s, remote, p, id)
	s.demande(remote, p, id)
	Attendre(0.3)
end
local function enMain(p) -- l'arme donnée (sac ou main), par son Id
	local ids = {}
	for _, lieu in { p:FindFirstChildOfClass("Backpack"), p.Character } do
		for _, child in lieu:GetChildren() do
			if child:IsA("Tool") and child:GetAttribute("ToolId") then
				table.insert(ids, child:GetAttribute("ToolId"))
			end
		end
	end
	return table.concat(ids, " ")
end

-- 1. Qui l'a ------------------------------------------------------------------------------------------------------------------------
partie("possession", function()
	local s = serveur("pose")
	for _, cas in {
		{ nil, false }, { 0, false }, { 1, false }, { 2, false }, { 3, true }, { 4, true }, { 40, true }, { -3, false }, { 2.9, false }, { "3", false },
	} do
		local nuits, a = cas[1], cas[2]
		local nom = `{tostring(nuits)} nuit(s) ({type(nuits)})`
		local id = range(s, profil(nuits, { "Fists", "Crowbar" }, "Crowbar"))
		local p = arrive(s, id)
		egal(p:GetAttribute("OwnedTools"), if a then "Fists,Crowbar,BatBat" else "Fists,Crowbar", nom .. " : armes montrées")
		egal(p:GetAttribute("EquippedTool"), "Crowbar", nom .. " : l'arme en main ne change pas toute seule")
		demande(s, "EquipTool", p, "BatBat")
		egal(p:GetAttribute("EquippedTool"), if a then "BatBat" else "Crowbar", nom .. " : EQUIP")
		egal(enMain(p), if a then "BatBat" else "Crowbar", nom .. " : l'arme donnée")
		egal(p:GetAttribute("Damage"), 300, nom .. " : 300 par coup, comme le pied-de-biche")
		egal(outils(part(s, p, id)), if a then "Fists Crowbar | BatBat" else "Fists Crowbar | Crowbar", nom .. " : jamais dans la liste sauvegardée")
	end
	-- Le vrai modèle, pièce de l'œil comprise.
	local id = range(s, profil(3, { "Fists" }, "BatBat"))
	local p = arrive(s, id)
	local tool = p:FindFirstChildOfClass("Backpack"):FindFirstChild("Bat Bat")
	verifie(tool ~= nil and tool:FindFirstChild("OeilOuvert") ~= nil and tool.CanBeDropped == false, "le modèle de Clément, avec son œil")
	egal(p:GetAttribute("Damage"), 1, "seulement les poings à côté : 1 par coup")
	s.part(p)
end)

-- 2. Puissance -----------------------------------------------------------------------------------------------------------------------
local function donsDe(fichier) -- le vrai giveTool d'un service, sur le ToolService du serveur `s`
	local source = SOURCES.actuel[fichier]
	local at = assert(string.find(source, "\nlocal function giveTool(", 1, true))
	local fin = assert(string.find(source, "\nend\n", at, true))
	return assert(loadstring(string.sub(source, at, fin + 4) .. "\nreturn giveTool"))
end
partie("puissance", function()
	local s = serveur("pose")
	local ToolService = s.module("Services/ToolService")
	local id = range(s, profil(3, { "Fists", "Crowbar" }, "BatBat"))
	local p = arrive(s, id)
	egal(p:GetAttribute("Damage"), 300, "avant achat : la force du pied-de-biche")
	demande(s, "BuyItem", p, "Hammer")
	egal(p:GetAttribute("OwnedTools"), "Fists,Crowbar,Hammer,BatBat", "marteau acheté")
	egal(p:GetAttribute("Damage"), 10000, "après l'achat du marteau : sa force, tout de suite")
	egal(ToolService.GetHitDamage(p), 10000, "un coup vaut 10 000")
	egal(p:GetAttribute("EquippedTool"), "BatBat", "Bat Bat reste en main après l'achat")
	demande(s, "BuyItem", p, "Plunger")
	egal(`{p:GetAttribute("EquippedTool")} {p:GetAttribute("Damage")}`, "BatBat 10000", "une arme plus faible achetée ne la remplace pas")
	demande(s, "EquipTool", p, "Crowbar")
	egal(`{p:GetAttribute("EquippedTool")} {p:GetAttribute("Damage")}`, "Crowbar 300", "pied-de-biche repris : sa force à lui")
	demande(s, "EquipTool", p, "BatBat")
	egal(ToolService.GetHitDamage(p), 10000, "Bat Bat reprise : la meilleure, pas la dernière en main")
	-- Arme reçue en récompense, ou achetée en Robux : les vrais giveTool.
	local T, Merge = s.shared("Config/Tools"), s.shared("Config/AuraMerge")
	local env = { Tools = T, ToolService = ToolService, ShopService = s.module("Services/ShopService"), require = s.require,
		Shared = s.game:FindFirstChild("ReplicatedStorage"):FindFirstChild("Shared"), script = { Parent = {} }, MESSAGES = { Tool = "%s" },
		finite = function(n) return n end, lazy = function(_, name)
			return if name == "Tools" then T elseif name == "AuraMerge" then Merge elseif name == "ToolService" then ToolService else s.module("Services/ShopService")
		end }
	for _, don in { { "Services/RewardService.luau", "Wrench" }, { "Services/MonetizationService.luau", "FryingPan" } } do
		local fichier, arme = don[1], don[2]
		local f = donsDe(fichier)
		setfenv(f, setmetatable(table.clone(env), { __index = getfenv(0) }))
		local donne = f()
		donne(p, arme)
		verifie(ToolService.Owns(p, arme), `{fichier} : {arme} donnée`)
		egal(`{p:GetAttribute("EquippedTool")} {ToolService.GetHitDamage(p)}`, "BatBat 10000", `{fichier} : une arme plus faible donnée ne remplace pas Bat Bat`)
	end
	egal(outils(part(s, p, id)), "Fists Crowbar Hammer Plunger Wrench FryingPan | BatBat", "sauvegarde : les armes reçues, Bat Bat seulement équipée")
	-- Relecture du 25/12 : une arme ordinaire en main, les mêmes dons qu'avant Bat Bat ; et une plus forte reçue avec elle en main.
	for _, fichier in { "Services/RewardService.luau", "Services/MonetizationService.luau" } do
		for _, cas in {
			{ "Fists Hammer", "Hammer", "Wrench", "Hammer 10000", "plus faible : l'arme en main reste" },
			{ "Fists Crowbar", "Crowbar", "Hammer", "Hammer 10000", "plus forte : prise en main" },
			{ "Fists Crowbar", "BatBat", "Hammer", "10000", "plus forte que la meilleure, Bat Bat en main : la force suit" },
		} do
			local qui = arrive(s, range(s, profil(3, string.split(cas[1], " "), cas[2])))
			local f = donsDe(fichier)
			setfenv(f, setmetatable(table.clone(env), { __index = getfenv(0) }))
			f()(qui, cas[3])
			verifie(ToolService.Owns(qui, cas[3]), `{fichier} : {cas[3]} possédée, {cas[2]} en main`)
			local lu = if cas[2] == "BatBat" then tostring(ToolService.GetHitDamage(qui)) else `{qui:GetAttribute("EquippedTool")} {ToolService.GetHitDamage(qui)}`
			egal(lu, cas[4], `{fichier} : {cas[5]}`)
		end
	end
	-- List va de la plus faible à la plus forte, en jeu : la dernière possédée est la meilleure.
	local avant = 0
	for _, tool in T.List do
		verifie(Merge.ToolPower(tool) > avant, `{tool.Id} : plus forte que la précédente de la liste`)
		avant = Merge.ToolPower(tool)
	end
end)

-- 3. Ni vendue, ni donnée ------------------------------------------------------------------------------------------------------------
partie("achat", function()
	local s = serveur("pose")
	local ToolService, T = s.module("Services/ToolService"), s.shared("Config/Tools")
	for _, nuits in { 2, 3 } do
		local id = range(s, profil(nuits, { "Fists", "Crowbar" }, "Crowbar"))
		local p = arrive(s, id)
		demande(s, "BuyItem", p, "BatBat")
		egal(p:GetAttribute("Cash"), 5e18, `{nuits} nuits : achat refusé, rien débité`)
		egal(ToolService.Grant(p, "BatBat"), false, `{nuits} nuits : ne se donne pas`)
		egal(outils(part(s, p, id)), "Fists Crowbar | Crowbar", `{nuits} nuits : rien d'ajouté`)
	end
	for _, tool in T.List do
		verifie(tool.Id ~= "BatBat", "hors de la liste vendue")
	end
	egal(s.shared("Config/Monetization").ItemRobux.ByItem.BatBat, nil, "pas de vente en Robux")
	egal(s.shared("Config/Tools").ById.BatBat.DisplayName, "Bat Bat", "son nom")
end)

-- 4. Sauvegarde et repli --------------------------------------------------------------------------------------------------------------
partie("sauvegarde", function()
	local avec, sans, casse = serveur("pose"), serveur(nil), serveur("vide")
	local id = range(avec, profil(3, { "Fists", "Hammer", "Crowbar" }, "Hammer"))
	local p = arrive(avec, id)
	demande(avec, "EquipTool", p, "BatBat")
	local data = part(avec, p, id)
	egal(outils(data), "Fists Hammer Crowbar | BatBat", "équipée, puis départ")
	egal(`{data.Version} {data.NightsSurvived}`, "8 3", "même version de sauvegarde, trois nuits")
	local autre = serveur("pose")
	p = arrive(autre, id)
	egal(`{p:GetAttribute("EquippedTool")} {enMain(p)} {p:GetAttribute("Damage")}`, "BatBat BatBat 10000", "relue sur un autre serveur")
	part(autre, p, id)
	for nom, s in { ["modèle absent"] = sans, ["modèle sans Handle"] = casse } do
		p = arrive(s, id)
		egal(p:GetAttribute("OwnedTools"), "Fists,Crowbar,Hammer", nom .. " : pas montrée")
		egal(`{p:GetAttribute("EquippedTool")} {enMain(p)} {p:GetAttribute("Damage")}`, "Hammer Hammer 10000", nom .. " : sa meilleure arme en main")
		demande(s, "EquipTool", p, "BatBat")
		egal(enMain(p), "Hammer", nom .. " : pas équipable")
		egal(outils(part(s, p, id)), "Fists Hammer Crowbar | BatBat", nom .. " : rien d'écrit, rien de perdu")
	end
	-- Elle n'est pas en jeu, et il achète mieux : l'arme achetée est en main, et vaut ce que montre le HUD.
	p = arrive(sans, id)
	demande(sans, "BuyItem", p, "Anchor")
	egal(`{p:GetAttribute("EquippedTool")} {enMain(p)} {p:GetAttribute("Damage")}`, "Anchor Anchor 27000", "modèle absent, puis un achat : l'ancre en main")
	part(sans, p, id)
	p = arrive(avec, id)
	egal(`{p:GetAttribute("EquippedTool")} {p:GetAttribute("Damage")}`, "BatBat 27000", "modèle reposé : elle revient seule en main")
	part(avec, p, id)
	-- Pas mérité.
	id = range(avec, profil(2, { "Fists", "Hammer", "Crowbar" }, "BatBat"))
	p = arrive(avec, id)
	egal(`{p:GetAttribute("OwnedTools")} {enMain(p)} {p:GetAttribute("Damage")}`, "Fists,Crowbar,Hammer Hammer 10000", "2 nuits, équipée dans la sauvegarde : sa meilleure arme")
	part(avec, p, id)
	id = range(avec, profil(nil, { "Fists", "BatBat", "Crowbar" }, "BatBat"))
	p = arrive(avec, id)
	egal(`{p:GetAttribute("OwnedTools")} {enMain(p)}`, "Fists,Crowbar Crowbar", "écrite à tort dans la liste d'armes : ne compte pas")
	part(avec, p, id)
end)

-- 5. Trois nuits jouées ---------------------------------------------------------------------------------------------------------------
partie("nuits", function()
	local function voisins()
		return {
			BaseShieldService = function()
				return { TestAllowed = function() return true end, IsShielded = function() return false end }
			end,
			DisplayService = function()
				return { GetExposed = function() return {} end, IsHeld = function() return false end, IsHidden = function() return false end }
			end,
			RevengeService = function() return { OnDelivered = function() end } end,
			StoreHeistService = function() return { ResetAll = function() return 0 end } end,
		}
	end
	local vrais = { "DataService", "ToolService", "ShopService", "PlayerTitleService", "NightCycleService", "NightQuestService", "PlotService" }
	for _, modele in { "pose", "absent" } do
		local s = serveur(if modele == "pose" then modele else nil, vrais, voisins())
		s.shared("Announce")
		local Quests = s.shared("Config/NightQuests")
		egal(Quests.TierAt(3) ~= nil, modele == "pose", `modèle {modele} : promise à l'écran de la 3e nuit`)
		for _, palier in { 2, 4, 5 } do
			egal(Quests.TierAt(palier), nil, `modèle {modele} : palier {palier} pas livré`)
		end
		local id = range(s, profil(nil, { "Fists", "Crowbar" }, "Crowbar"))
		local p = arrive(s, id)
		Attendre(5)
		local quest = s.module("Services/NightQuestService")
		for nuit = 1, 3 do
			local ok, message = quest.Test(p, "break")
			verifie(ok == true, `nuit {nuit} : /alarm ({message})`)
			Attendre(3)
			quest.Test(p, "dawn")
			Attendre(10)
			egal(p:GetAttribute("NightsSurvived"), nuit, `nuit {nuit} gagnée`)
			egal(p:GetAttribute("OwnedTools"), if nuit == 3 and modele == "pose" then "Fists,Crowbar,BatBat" else "Fists,Crowbar", `modèle {modele}, {nuit} nuit(s) : armes montrées, sans se reconnecter`)
		end
		if modele == "pose" then
			demande(s, "EquipTool", p, "BatBat")
			egal(enMain(p), "BatBat", "3e nuit : équipée tout de suite")
		end
		s.part(p)
		Attendre(3)
		if modele ~= "pose" then
			local plus = serveur("pose")
			p = arrive(plus, id)
			egal(p:GetAttribute("OwnedTools"), "Fists,Crowbar,BatBat", "modèle posé après coup : elle arrive seule à qui a trois nuits")
			plus.part(p)
		end
	end
end)

-- 6. ContractChecker, client, Edit ----------------------------------------------------------------------------------------------------
partie("contrat", function()
	local s = serveur("pose")
	local T, Animations = s.shared("Config/Tools"), s.shared("Contract/Animations")
	local bat, noms = T.NightWeapon, {}
	for _, anim in Animations.Player do
		noms[anim.Name] = anim
	end
	egal(`{bat.Asset} {table.concat(bat.HitAnimations, " ")}`, "TOOL_BatBat Hit_Crowbar_Overhead Hit_Crowbar_Side Hit_Crowbar_Thrust", "modèle et coups de la note de Clément")
	for _, nom in { "Hit_Crowbar_Overhead", "Hit_Crowbar_Side", "Hit_Crowbar_Thrust" } do
		verifie(noms[nom] and noms[nom].Marker == "Impact", nom .. " au contrat, marqueur Impact")
	end
	local tool = { GetAttribute = function(_, k) return if k == "ToolId" then "BatBat" else nil end }
	egal(s.shared("Anim/ToolIdle").nameFor(tool, false), "ToolIdle_Shoulder", "tenue de la batte")
	verifie(noms.ToolIdle_Shoulder ~= nil, "ToolIdle_Shoulder au contrat")
	-- Les icônes d'outils acceptées : les vraies lignes du ContractChecker.
	local cc = SOURCES.actuel["Services/ContractChecker.luau"]
	local lignes = string.sub(cc, assert(string.find(cc, "\n\tfor _, tool in Tools.List do", 1, true)), assert(string.find(cc, "\n\tfor _, id in OTHER_ICON_IDS do", 1, true)))
	for _, modele in { "pose", "absent" } do
		local f = assert(loadstring(`local names = \{\}\n{lignes}\nreturn names`))
		setfenv(f, { Icons = s.shared("Contract/Icons"), Tools = if modele == "pose" then T else serveur(nil).shared("Config/Tools") })
		egal(f().ICON_TOOL_BatBat, true, `modèle {modele} : ICON_TOOL_BatBat acceptée`)
	end
	local spec = s.shared("Contract/Models").NightWeapon
	verifie(table.find(s.shared("Contract/Models").List, spec) ~= nil and spec.Names[1] == "TOOL_BatBat" and spec.Parts[1].Name == "OeilOuvert" and spec.Parts[1].Optional == true, "contrat du modèle : l'œil, facultatif")
	-- Config/Tools relu chez un client ou en Edit.
	local function ailleurs(side, attribut, assets)
		local ecrit = 0
		local faux = { Parent = module(s, "Config/Tools").Parent, GetAttribute = function(_, k) return if k == "NightWeaponPlaced" then attribut else nil end, SetAttribute = function(_, k)
			ecrit += if k == "NightWeaponPlaced" then 1 else 0
		end }
		local RunService = {}
		for name, value in { IsServer = side ~= "client", IsClient = side == "client", IsStudio = side == "edit", IsRunning = side == "client" } do
			RunService[name] = function() return value end
		end
		local chunk = assert(loadstring(SOURCES.actuel["shared/Config/Tools.luau"], "=Tools " .. side))
		setfenv(chunk, setmetatable({ script = faux, require = s.require, game = { GetService = function(_, name)
			return if name == "RunService" then RunService else { FindFirstChild = function() return assets end }
		end } }, { __index = getfenv(0) }))
		return chunk().ById.BatBat ~= nil, ecrit
	end
	local assets = s.game:FindFirstChild("ReplicatedStorage"):FindFirstChild("Assets")
	egal(module(s, "Config/Tools"):GetAttribute("NightWeaponPlaced"), true, "le serveur le dit au client")
	egal(ailleurs("client", true, nil), true, "client, Assets pas encore arrivés : comme le serveur")
	egal(ailleurs("client", false, assets), false, "client : le serveur dit non")
	egal(ailleurs("client", nil, assets), true, "client sans attribut : sa propre place")
	local la, ecrit = ailleurs("edit", nil, assets)
	verifie(la and ecrit == 0, "Edit : rien n'est écrit dans la place")
end)

-- 7. Inventaire, barre du bas, bandeau : les vraies fonctions, avec l'attribut du serveur -------------------------------------------------
local function extrait(fichier, debut, fin, rendu, env)
	local source = SOURCES.actuel[fichier]
	local at = assert(string.find(source, debut, 1, true), debut)
	local stop = assert(string.find(source, fin, at, true), fin)
	local f = assert(loadstring(string.sub(source, at, stop - 1) .. "\nreturn " .. rendu))
	setfenv(f, setmetatable(env, { __index = getfenv(0) }))
	return f()
end
partie("ecrans", function()
	local s = serveur("pose")
	local T = s.shared("Config/Tools")
	local Config = module(s, "Config")
	local attributs = {}
	local joueur = { GetAttribute = function(_, k) return attributs[k] end }
	local commun = { localPlayer = joueur, Tools = T, Config = Config, require = s.require, Format = s.shared("Format") }
	local env = table.clone(commun)
	env.OWNED_ATTRIBUTE, env.BAT_HIDDEN_ATTRIBUTE, env.TOOL_STAT, env.TOOL_ICON_PREFIX, env.BAT_KEY, env.BAT_STAT, env.Bat = "OwnedTools", "BatHidden", "%s", "TOOL_", "Bat", "%s", s.shared("Config/Bat")
	local cartes = extrait("client/Controllers/InventoryController.luau", "local function ownedSet()", "\nlocal function timerText", "toolCards", env)
	local function lignes()
		local out = {}
		for _, card in cartes() do
			table.insert(out, `{card.key}:{card.name}:{card.stat}:{card.icon}`)
		end
		return table.concat(out, " / ")
	end
	attributs.OwnedTools = "Fists,Crowbar"
	verifie(not string.find(lignes(), "BatBat", 1, true), "2 nuits : pas de carte Bat Bat")
	attributs.OwnedTools = "Fists,Crowbar,BatBat"
	verifie(string.find(lignes(), "Crowbar:CROWBAR:300:TOOL_Crowbar / BatBat:BAT BAT:300:TOOL_BatBat / Bat:", 1, true) ~= nil, `3 nuits : sa carte, force du pied-de-biche ({lignes()})`)
	attributs.OwnedTools = "Fists,Crowbar,Hammer,BatBat"
	verifie(string.find(lignes(), "BatBat:BAT BAT:10K:", 1, true) ~= nil, `marteau acheté : 10K sur sa carte ({lignes()})`)
	local nomDe = extrait("client/Controllers/HotbarController.luau", "local function toolName(", "\nlocal function emptySlot", "toolName", { Tools = T, TOOL_ID_ATTRIBUTE = "ToolId" })
	local function tenu(id)
		return `{table.concat({ nomDe(if id then { GetAttribute = function() return id end } else nil) }, "/")}`
	end
	egal(tenu("BatBat"), "Bat Bat/BatBat", "barre du bas : son nom et son icône")
	egal(`{tenu("Crowbar")} {tenu(nil)} {tenu("Inconnue")}`, "Crowbar/Crowbar Fists/Fists Fists/Fists", "barre du bas : les autres comme avant")
	-- Bandeau : la force d'avant, et l'arme à proposer après un échec.
	local env2 = table.clone(commun)
	env2.EQUIPPED_TOOL, env2.OWNED_TOOLS = "EquippedTool", "OwnedTools"
	local force = extrait("client/Controllers/UnlockBannerController.luau", "local function ownedSet(", "\nlocal function number(", "equippedPower", env2)
	attributs.EquippedTool = "BatBat"
	egal(force().Id, "Hammer", "bandeau : Bat Bat en main compte comme le marteau")
	attributs.EquippedTool = "Crowbar"
	egal(force().Id, "Crowbar", "bandeau : une autre arme compte pour elle-même")
	attributs.EquippedTool, attributs.OwnedTools = nil, nil
	egal(force().Id, "Fists", "bandeau : avant le profil, les poings")
	local Rules, liste = s.shared("UnlockBannerRules"), {}
	for _, tool in T.List do
		table.insert(liste, { Id = tool.Id, Order = tool.Order, Price = tool.Price })
	end
	attributs.EquippedTool, attributs.OwnedTools = "BatBat", "Fists,Hammer,BatBat"
	local offre = Rules.WeaponToOffer(liste, { Fists = true, Hammer = true, BatBat = true }, force().Id, 0)
	egal(offre and offre.Id, "Anchor", "arme suivante proposée : après le marteau, jamais Bat Bat")
end)

-- 8. L'œil ----------------------------------------------------------------------------------------------------------------------------
partie("oeil", function()
	local s = serveur("pose")
	local function lance(s)
		local shared = s.game:FindFirstChild("ReplicatedStorage"):FindFirstChild("Shared")
		local ada, bob = node(s, "Player", "Ada"), node(s, "Player", "Bob")
		local joueurs = { PlayerAdded = newSignal(s), GetPlayers = function() return { ada, bob } end }
		local rs = { WaitForChild = function() return shared end }
		local f = assert(loadstring(SOURCES.actuel["client/Controllers/NightWeaponEyeController.luau"], "=oeil"))
		setfenv(f, setmetatable({ require = s.require, task = s.task, game = { GetService = function(_, name) return if name == "Players" then joueurs else rs end } }, { __index = getfenv(0) }))
		return f(), ada, bob, joueurs
	end
	local controleur, ada, bob, joueurs = lance(s)
	local function perso(player)
		local c = node(s, "Model", "Perso")
		local animator = node(s, "Animator", "Animator", node(s, "Humanoid", "Humanoid", c))
		animator._p.AnimationPlayed = newSignal(s)
		animator._p.GetPlayingAnimationTracks = function() return {} end
		player._p.Character = c
		return c, animator
	end
	local function arme(id)
		local tool = node(s, "Tool", id)
		tool:SetAttribute("ToolId", id)
		local oeil = node(s, "MeshPart", "OeilOuvert", tool)
		oeil.Transparency = 1
		return tool, oeil
	end
	local function piste()
		local impact = newSignal(s)
		return { GetMarkerReachedSignal = function(_, nom) return if nom == "Impact" then impact else newSignal(s) end }, impact
	end
	local adaC, adaA = perso(ada)
	perso(bob)
	controleur.Start()
	local tool, oeil = arme("BatBat")
	tool.Parent = adaC
	Pas()
	local coup, impact = piste()
	adaA.AnimationPlayed:Fire(coup)
	egal(oeil.Transparency, 1, "geste parti : œil encore fermé")
	impact:Fire()
	egal(oeil.Transparency, 0, "à l'Impact : ouvert d'un coup")
	Attendre(0.3)
	egal(oeil.Transparency, 0, "0,3 s après : encore ouvert")
	Attendre(0.2)
	egal(oeil.Transparency, 1, "0,5 s après : fermé")
	-- La même piste rejoue, puis un coup avant la fin relance.
	adaA.AnimationPlayed:Fire(coup)
	egal(#impact.list, 1, "une piste rejouée n'est branchée qu'une fois")
	impact:Fire()
	Attendre(0.3)
	local autre, impact2 = piste()
	adaA.AnimationPlayed:Fire(autre)
	impact2:Fire()
	Attendre(0.3)
	egal(oeil.Transparency, 0, "nouveau coup : 0,6 s après le premier, encore ouvert")
	Attendre(0.2)
	egal(oeil.Transparency, 1, "0,5 s après le second : fermé")
	-- Rangée pendant que l'œil est ouvert.
	impact:Fire()
	tool.Parent = nil
	egal(oeil.Transparency, 1, "arme rangée : œil caché tout de suite")
	impact:Fire()
	egal(oeil.Transparency, 1, "arme rangée : un marqueur en retard ne l'ouvre plus")
	-- Reprise en main, chez un autre joueur, et une autre arme.
	tool.Parent = adaC
	Pas()
	impact:Fire()
	egal(oeil.Transparency, 0, "reprise en main : il s'ouvre encore")
	tool.Parent = nil
	local bobC, bobA = perso(bob)
	bob.CharacterAdded:Fire(bobC) -- réapparu
	local sien, sonOeil = arme("BatBat")
	sien.Parent = bobC
	Pas()
	local c3, impact3 = piste()
	bobA.AnimationPlayed:Fire(c3)
	impact3:Fire()
	egal(`{sonOeil.Transparency} {oeil.Transparency}`, "0 1", "un autre joueur frappe : son œil à lui, chez moi")
	sien.Parent = nil
	local marteau, faux = arme("Hammer")
	marteau.Parent = bobC
	Pas()
	impact3:Fire()
	egal(faux.Transparency, 1, "une autre arme : rien")
	egal(#Erreurs, 0, "aucune erreur")
	-- Pas en jeu : rien n'est branché.
	local eteint, eve, _, autres = lance(serveur(nil))
	eteint.Start()
	verifie(#autres.PlayerAdded.list == 0 and eve._events.CharacterAdded == nil and #joueurs.PlayerAdded.list == 1, "modèle absent : rien de branché")
end)

-- 9. PROD, ou interrupteur coupé, modèle posé -------------------------------------------------------------------------------------------
partie("comme-avant", function()
	if PASSE == "dev" then
		return
	end
	local s = serveur("pose")
	egal(s.shared("Config/Tools").ById.BatBat, nil, PASSE .. " : inconnue du jeu")
	egal(s.shared("Config/NightQuests").TierAt(3), nil, PASSE .. " : ni promise ni donnée")
	egal(module(s, "Config/Tools"):GetAttribute("NightWeaponPlaced"), nil, PASSE .. " : aucun attribut écrit")
	for _, equipee in { "BatBat", "Hammer" } do
		local id = range(s, profil(5, { "Fists", "Hammer", "Crowbar" }, equipee))
		local p = arrive(s, id)
		egal(`{p:GetAttribute("OwnedTools")} {p:GetAttribute("EquippedTool")} {enMain(p)}`, "Fists,Crowbar,Hammer Hammer Hammer", `{PASSE}, {equipee} dans la sauvegarde : sa meilleure arme`)
		demande(s, "EquipTool", p, "BatBat")
		demande(s, "BuyItem", p, "BatBat")
		egal(`{enMain(p)} {p:GetAttribute("Cash")}`, `Hammer {5e18}`, `{PASSE} : ni équipée ni vendue`)
		egal(outils(part(s, p, id)), "Fists Hammer Crowbar | " .. equipee, `{PASSE} : la sauvegarde ne bouge pas`)
	end
	local id = range(s, profil(nil, { "Fists", "Crowbar" }, "Inconnue"))
	local p = arrive(s, id)
	egal(enMain(p), "Fists", PASSE .. " : une autre arme inconnue reste les poings, comme avant")
	s.part(p)
end)

if #Erreurs > 0 then
	verifie(false, `erreur non rattrapée : {Erreurs[1]}`)
end
print(`{total} vérification(s), {echecs} échec(s)`)

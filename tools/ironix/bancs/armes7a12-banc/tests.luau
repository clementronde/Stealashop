-- Banc armes7a12 (L-1034 ; voir run.sh) : trois armes par zone de 7 à 12, et Sail Axe remplacée par Bearded Axe. run.sh pose devant :
-- SOURCES (src d'aujourd'hui, et d'avant : fc1cd8b5), monde.luau du banc ancienprofil, PASSE (« dev », « prod » ou « coupe » : au DEV,
-- ZoneWeapons3Dev à false) et PARTIE (nil : tout). Attendus écrits à la main : demande de Clément (L-1034), méthode du 01/12.
local total, echecs = 0, 0
local function verifie(ok, label)
	total += 1
	if not ok then
		echecs += 1
		print("ÉCHEC " .. label)
	elseif VERBOSE then
		print("  ok " .. label)
	end
	return ok
end
local function egal(got, want, label)
	return verifie(got == want, `{label} : attendu {if type(want) == "number" then string.format("%.17g", want) else tostring(want)}, obtenu {if type(got) == "number" then string.format("%.17g", got) else tostring(got)}`)
end
local function partie(name, f)
	if PARTIE == nil or PARTIE == name then
		f()
	end
end

-- Attendus -------------------------------------------------------------------------------------------------------------------------
-- { Id, nom, zone, puissance, prix, ×puissance et ×prix sur la précédente, HitAnimation, son, arrêt sur image, modèle, début de ses
--   coups et leurs fins (note de Clément 2026-12-24_animations_14_armes.md, coups redonnés le 25/12, L-1034) }
local L, H = "HitWindow_Impact", "HitWindowHeavy_Impact"
local COURT, LONG = "HitWindow", "HitWindowHeavy"
local NEUVES = {
	{ "MochiMallet", "Mochi Mallet", 7, 280000, 250000000000000000, 1.40, 2.78, LONG, H, 0.1, "TOOL_MailletMochi", "Hit_Mochi_", "Pound Side Stick" },
	{ "GiantNigiri", "Giant Nigiri", 7, 400000, 730000000000000000, 1.43, 2.92, LONG, H, 0.1, "TOOL_NigiriGeant", "Hit_GiantNigiri_", "Slam Side Heave" },
	{ "GiantChopsticks", "Giant Chopsticks", 7, 570000, 2100000000000000000, 1.43, 2.88, COURT, L, nil, "TOOL_BaguettesGeantes", "Hit_Chopsticks_", "Right Left Both" },
	{ "CatPaw", "Cat Paw", 8, 1300000, 20000000000000000000, 1.63, 3.33, COURT, L, nil, "TOOL_PatteDeChat", "Hit_CatPaw_", "Slap Scratch Backhand" },
	{ "RopeToy", "Rope Toy", 8, 2000000, 61000000000000000000, 1.54, 3.05, LONG, H, 0.1, "TOOL_CordeANoeuds", "Hit_RopeToy_", "Whirl Lash Tug" },
	{ "BeardedAxe", "Bearded Axe", 9, 3200000, 200000000000000000000, 1.60, 3.28, LONG, H, 0.07, "TOOL_HacheBarbue", "Hit_BeardedAxe_", "Cleave Hook Reap" },
	{ "BeerTankard", "Viking Mug", 9, 5100000, 430000000000000000000, 1.59, 2.15, LONG, H, 0.1, "TOOL_ChopeViking", "Hit_Tankard_", "Backhand Cheers Pound" },
	{ "VikingShield", "Viking Shield", 9, 8100000, 940000000000000000000, 1.59, 2.19, LONG, H, 0.1, "TOOL_BouclierViking", "Hit_Shield_", "Bash Charge Swipe" },
	{ "MummyFist", "Mummy Fist", 10, 20000000, 4200000000000000000000, 1.56, 2.10, LONG, H, 0.1, "TOOL_PoingMomie", "Hit_Mummy_", "Punch Hammerfist Backfist" },
	{ "JackalSceptre", "Jackal Sceptre", 10, 32000000, 9200000000000000000000, 1.60, 2.19, LONG, H, 0.1, "TOOL_SceptreChacal", "Hit_Jackal_", "Smash Bite Sweep" },
	{ "SwordAndShield", "Sword & Shield", 11, 81000000, 45000000000000000000000, 1.58, 2.25, COURT, L, nil, "TOOL_EpeeEtBouclier", "Hit_Knight_", "Slash Thrust Rise" },
	{ "BatteringRam", "Battering Ram", 11, 130000000, 100000000000000000000000, 1.60, 2.22, LONG, H, 0.1, "TOOL_BelierDeSiege", "Hit_Ram_", "Ram Swing Heave" },
	{ "LobsterClaw", "Lobster Claw", 12, 330000000, 520000000000000000000000, 1.61, 2.31, LONG, H, 0.1, "TOOL_PinceDeHomard", "Hit_Lobster_", "Smash Pinch Side" },
	{ "Hammerhead", "Hammerhead", 12, 520000000, 1100000000000000000000000, 1.58, 2.12, LONG, H, 0.1, "TOOL_RequinMarteau", "Hit_Shark_", "Swing Dive Ram" },
}
local function coupsDe(arme, fin)
	local out = {}
	for mot in string.gmatch(arme[13], "%a+") do
		table.insert(out, arme[12] .. mot .. (fin or ""))
	end
	return out
end
local VINGT_ET_UNE = "Fists Plunger FryingPan Wrench Machete TikiClub StoneAxe Crowbar Shovel CactusClub Pickaxe ShipOar Hammer Anchor IcePick Sledgehammer FireAxe ObsidianAxe AngleGrinder Chainsaw MagmaHammer"
local AVANT = VINGT_ET_UNE .. " FishBone SailAxe GoldKhopesh MorningStar GoldTrident"
local TOUTES = VINGT_ET_UNE
	.. " MochiMallet GiantNigiri GiantChopsticks FishBone CatPaw RopeToy BeardedAxe BeerTankard VikingShield GoldKhopesh MummyFist JackalSceptre MorningStar SwordAndShield BatteringRam GoldTrident LobsterClaw Hammerhead"
-- Kits : puissance et prix qui ne bougent pas ; force du panneau et PV de la vitrine (32,5 / 1,195 par dégât, kit × 20).
local KITS = {
	[7] = { "MagmaHammer", 200000, 90000000000000000, 8000000, 217573222 }, -- panneau à 8M, plus le kit × 20 (Cantin, 25/12)
	[8] = { "FishBone", 800000, 6000000000000000000, 16000000, 435146444 },
	[9] = { nil, 3200000, 200000000000000000000, 64000000, 1740585774 },
	[10] = { "GoldKhopesh", 12800000, 2000000000000000000000, 256000000, 6962343096 },
	[11] = { "MorningStar", 51200000, 20000000000000000000000, 1024000000, 27849372385 },
	[12] = { "GoldTrident", 204800000, 225000000000000000000000, 4096000000, 111397489540 },
}
local ORDRE = {} -- place attendue de chaque Id dans la liste complète
for id in string.gmatch(TOUTES, "%w+") do
	table.insert(ORDRE, id)
end

-- Serveurs -------------------------------------------------------------------------------------------------------------------------
local GAME = if PASSE == "prod" then 10774998269 else 10774974820
local MUET = setmetatable({}, { __index = function(_, name)
	return if name == "Priority" or name == "Init" or name == "Start" then nil else function() end
end })
-- `poses` : Id des armes livrées, modèle et animations ; true : les 14 ; `abimes` : Id -> ce qui remplace la pièce Handle (false : rien) ;
-- `anims(id, nom)` : l'AnimationId à poser (nil : l'animation manque), absent : toutes posées.
local function serveur(poses, abimes, vrais, anims)
	return Serveur({
		gameId = GAME,
		vrais = vrais or { "DataService" },
		bouchons = { VendorService = function(server) -- posés avant le premier module, comme une place publiée
			local ReplicatedStorage = server.game:FindFirstChild("ReplicatedStorage")
			local assets = node(server, "Folder", "Assets", ReplicatedStorage)
			local tools = node(server, "Folder", "Tools", assets)
			for _, id in { "AreteDePoisson", "HacheVoile", "KhopeshDOr", "MasseDArmes", "TridentDOr" } do
				node(server, "MeshPart", "Handle", node(server, "Tool", "TOOL_" .. id, tools))
			end
			local joueur = node(server, "Folder", "Player", node(server, "Folder", "Animations", assets))
			for _, arme in NEUVES do
				if poses == true or (poses and table.find(poses, arme[1])) then
					local noms = coupsDe(arme)
					table.insert(noms, "ToolIdle_" .. arme[1])
					for _, nom in noms do
						local id = if anims then anims(arme[1], nom) else "rbxassetid://123"
						if id then
							node(server, "Animation", nom, joueur)._p.AnimationId = id
						end
					end
					local class = if abimes then abimes[arme[1]] else nil
					local tool = node(server, "Tool", arme[11], tools)
					if class ~= false then
						node(server, class or "MeshPart", "Handle", tool)
					end
				end
			end
			node(server, "Folder", "Icons", assets)
			return MUET
		end },
	})
end
local function liste(Tools)
	local ids = {}
	for _, tool in Tools.List do
		table.insert(ids, tool.Id)
	end
	return table.concat(ids, " ")
end
-- La liste attendue pour ces modèles, tirée de TOUTES (l'ordre) : jamais du code.
local function attendue(poses)
	local out = {}
	for _, id in ORDRE do
		local neuve = false
		for _, arme in NEUVES do
			neuve = neuve or arme[1] == id
		end
		if not neuve or table.find(poses, id) then
			table.insert(out, id)
		elseif id == "BeardedAxe" then
			table.insert(out, "SailAxe")
		end
	end
	return table.concat(out, " ")
end
local function module(s, path)
	local at = s.game:FindFirstChild("ReplicatedStorage"):FindFirstChild("Shared")
	for part in string.gmatch(path, "%w+") do
		at = at:FindFirstChild(part)
	end
	return at
end
-- Config/Tools relu ailleurs que sur le serveur `s` (qui l'a déjà chargé) : « client » ou « edit », avec ses propres Assets.
local function ailleurs(s, side, assets, script)
	local chunk = assert(loadstring(SOURCES.actuel["shared/Config/Tools.luau"], "=Tools " .. side))
	local RunService = {}
	for name, value in { IsServer = side ~= "client", IsClient = side == "client", IsStudio = side == "edit", IsRunning = side == "client" } do
		RunService[name] = function() return value end
	end
	local faux = { GetService = function(_, name)
		return if name == "RunService" then RunService else { FindFirstChild = function() return assets end }
	end }
	setfenv(chunk, setmetatable({ script = script or module(s, "Config/Tools"), game = faux, require = s.require }, { __index = getfenv(0) }))
	return chunk()
end
local function table_egale(a, b, path, out)
	if type(a) ~= "table" or type(b) ~= "table" then
		if a ~= b then
			table.insert(out, `{path} : {tostring(a)} / {tostring(b)}`)
		end
		return out
	end
	for k, v in a do table_egale(v, b[k], path .. "." .. tostring(k), out) end
	for k in b do
		if a[k] == nil then table.insert(out, `{path}.{tostring(k)} en trop`) end
	end
	return out
end
local function copie_sans(t, key)
	local out = {}
	for k, v in t do
		if k ~= key then out[k] = v end
	end
	return out
end

-- 1. Coupé, ou PROD : la révision d'avant, exactement -------------------------------------------------------------------------------
partie("avant", function()
	if PASSE == "dev" then
		return
	end
	local s = serveur(true)
	local vieux = Serveur({ gameId = GAME, version = "avant", vrais = { "DataService" } })
	local T, V = s.shared("Config/Tools"), vieux.shared("Config/Tools")
	local out = table_egale(copie_sans(copie_sans(copie_sans(copie_sans(copie_sans(T, "Replaced"), "Waiting"), "NewWeapons"), "NightWeapon"), "PowerSource"), V, "Tools", {})
	verifie(#out == 0, `{PASSE} : Config/Tools comme avant, les 14 modèles posés ({#out} écart(s) {out[1] or ""})`)
	verifie(#V.List == (if PASSE == "prod" then 21 else 26), `{PASSE} : {#V.List} armes avant`)
	egal(next(T.Replaced), nil, `{PASSE} : aucune arme remplacée`)
	egal(next(T.Waiting), nil, `{PASSE} : aucune arme en attente au ContractChecker`)
	egal(module(s, "Config/Tools"):GetAttribute("ZoneWeaponsPlaced"), nil, `{PASSE} : aucun attribut écrit`)
	for _, name in { "Zones", "AuraMerge", "Monetization", "Index" } do
		local ecarts = table_egale(s.shared("Config/" .. name), vieux.shared("Config/" .. name), name, {})
		local nets = {}
		for _, e in ecarts do -- fonctions : autre objet, même code
			-- L-1035 (24/12) : les passes de Luck, et elles seules, ont changé Config/Monetization depuis.
			local luck = name == "Monetization" and (string.find(e, "^Monetization%.Passes%.1[89]") ~= nil or string.find(e, "^Monetization%.Passes%.2[0-3]") ~= nil or string.find(e, "Luck", 1, true) ~= nil)
			-- 25/12 (Cantin) : la zone 7 demande 8M de force, et sa vitrine a les PV qui vont avec ; ces deux nombres exacts, et eux seuls.
			local zone7 = e == "Zones.7.AdvisedDamage : 8000000 / 4000000" or e == "Zones.7.WindowHP : 217573222 / 108786611"
			-- 25/12 (953e3415) : le magasin viking porte le nom de son modèle dans la place.
			local viking = e == "Zones.9.StoreIds.1 : Longhouse / LonghouseTraders"
			-- 26/12 : les six produits de la vengeance et du bouclier créés en PROD, hors vente.
			local vengeance = string.find(e, "^Monetization%.[%w%.]+%.Id : 37524498[5-9]%d / 0$") ~= nil
			if not string.find(e, "function: ", 1, true) and not luck and not zone7 and not viking and not vengeance then table.insert(nets, e) end
		end
		verifie(#nets == 0, `{PASSE} : Config/{name} comme avant ({table.concat(nets, " ; ", 1, math.min(#nets, 6))})`)
	end
	-- Le contrat d'animations garde ses lignes ; seuls s'ajoutent, à la fin, les 112 noms neufs, puis les 7 de L-982 (24/12).
	-- SwingBat_Full (Clément 26/12), une fois, après SwingBat : retirée avant de comparer.
	local P, Q = table.clone(s.shared("Contract/Animations").Player), vieux.shared("Contract/Animations").Player
	local pleine = 0
	for i = #P, 1, -1 do
		if P[i].Name == "SwingBat_Full" then
			pleine += if P[i - 1].Name == "SwingBat" then 1 else 100
			table.remove(P, i)
		end
	end
	egal(pleine, 1, `{PASSE} : SwingBat_Full, une fois, après SwingBat`)
	egal(#P - #Q, 112 + 7, `{PASSE} : noms ajoutés au contrat (112 des armes, 7 des scènes de L-982)`)
	local scenes = {}
	for i = #P - 6, #P do table.insert(scenes, P[i].Name) end
	egal(table.concat(scenes, " "), "HomeRunHitter HomeRunThiefSeen HomeRunVictim HomeRunSpace HomeRunCrash PoliceCaught PoliceHome", `{PASSE} : les 7 noms de L-982, à la fin`)
	local meme = true
	for i, anim in Q do meme = meme and #table_egale(P[i], anim, "", {}) == 0 end
	verifie(meme, `{PASSE} : lignes d'avant du contrat inchangées`)
end)

-- 2. La liste vendue, au DEV -------------------------------------------------------------------------------------------------------
partie("liste", function()
	if PASSE ~= "dev" then
		return
	end
	local s = serveur(nil)
	local T = s.shared("Config/Tools")
	egal(liste(T), AVANT, "aucun modèle : la liste d'avant")
	egal(s.shared("Config/Zones")[9].Kit[1], "SailAxe", "aucun modèle : kit de la zone 9")
	egal(module(s, "Config/Tools"):GetAttribute("ZoneWeaponsPlaced"), "", "aucun modèle : attribut vide pour le client")
	local vieux = Serveur({ gameId = GAME, version = "avant", vrais = { "DataService" } })
	local out = table_egale(copie_sans(copie_sans(copie_sans(copie_sans(copie_sans(T, "Replaced"), "Waiting"), "NewWeapons"), "NightWeapon"), "PowerSource"), vieux.shared("Config/Tools"), "Tools", {})
	verifie(#out == 0, `aucun modèle : chaque arme comme avant ({out[1] or ""})`)
	local n = 0
	for _ in T.Waiting do n += 1 end
	egal(n, 14, "aucun modèle : 14 armes en attente au ContractChecker")
	egal(table.concat(T.Waiting.MummyFist or {}, " "), "TOOL_PoingMomie Hit_Mummy_Punch Hit_Mummy_Hammerfist Hit_Mummy_Backfist ToolIdle_MummyFist", "aucun modèle : ce qui manque au poing de momie")
	-- Règle de Clément (24/12) : le modèle et les animations. Le DEV v2967 : nigiri et hache posés, sans une animation.
	local dev = serveur({ "GiantNigiri", "BeardedAxe" }, nil, nil, function() return nil end).shared("Config/Tools")
	egal(liste(dev), AVANT, "nigiri et hache sans animations : la liste d'avant")
	egal(next(dev.Replaced), nil, "hache sans animations : Sail Axe reste")
	egal(table.concat(dev.Waiting.BeardedAxe, " "), "Hit_BeardedAxe_Cleave Hit_BeardedAxe_Hook Hit_BeardedAxe_Reap ToolIdle_BeardedAxe", "hache : il lui manque ses animations")
	for cas, retire in { ["un coup manque"] = "Hit_BeardedAxe_Hook", ["l'attente manque"] = "ToolIdle_BeardedAxe" } do
		local presque = serveur({ "BeardedAxe" }, nil, nil, function(_, nom) return if nom == retire then nil else "rbxassetid://123" end).shared("Config/Tools")
		egal(liste(presque), AVANT, "hache, " .. cas .. " : pas vendue")
		egal(table.concat(presque.Waiting.BeardedAxe, " "), retire, "hache, " .. cas .. " : dit au ContractChecker")
		local vide = serveur({ "BeardedAxe" }, nil, nil, function(_, nom) return if nom == retire then "rbxassetid://" else "rbxassetid://123" end).shared("Config/Tools")
		egal(liste(vide), AVANT, "hache, " .. cas .. " (AnimationId vide) : pas vendue")
	end
	-- Chaque modèle seul, puis posés un à un, dans le désordre.
	for _, arme in NEUVES do
		local un = serveur({ arme[1] }).shared("Config/Tools")
		egal(liste(un), attendue({ arme[1] }), arme[1] .. " seule")
	end
	local poses = {}
	for _, i in { 6, 14, 1, 9, 3, 12, 7, 2, 13, 5, 10, 4, 8, 11 } do
		table.insert(poses, NEUVES[i][1])
		local plus = serveur(poses)
		local Tools, prix = plus.shared("Config/Tools"), plus.shared("Config/AuraMerge").ToolPrice
		egal(liste(Tools), attendue(poses), `{#poses} modèles posés`)
		for rang, tool in Tools.List do
			local d = Tools.List[rang - 1]
			verifie(tool.Order == rang and (d == nil or (tool.Power > d.Power and prix(tool) > prix(d))), `{#poses} modèles : {tool.Id} au rang {rang}, plus forte et plus chère que {d and d.Id}`)
		end
	end
	egal(liste(serveur(true).shared("Config/Tools")), TOUTES, "tous les modèles : les 39 armes dans l'ordre")
	-- Un modèle inutilisable (sans pièce Handle) ne se vend pas : ToolService donnerait une poignée grise.
	local casse = serveur(true, { MochiMallet = false, CatPaw = "Folder" }).shared("Config/Tools")
	verifie(casse.ById.MochiMallet == nil and casse.ById.CatPaw == nil and #casse.List == 37, "modèle sans pièce Handle : pas vendu")
end)

-- 3. Valeurs, écarts, vitrines, animations, tous les modèles posés ------------------------------------------------------------------
partie("valeurs", function()
	if PASSE ~= "dev" then
		return
	end
	local s = serveur(true)
	local T, Zones, Merge, Animations = s.shared("Config/Tools"), s.shared("Config/Zones"), s.shared("Config/AuraMerge"), s.shared("Contract/Animations")
	local ItemRobux = s.shared("Config/Monetization").ItemRobux
	local spec, sons = {}, {}
	for _, anim in Animations.Player do
		verifie(spec[anim.Name] == nil, `{anim.Name} une seule fois au contrat`)
		spec[anim.Name] = anim
	end
	for _, entry in s.shared("Anim/MarkerSounds").Player do
		sons[entry.Anim] = entry.Sound
	end
	local arret = s.shared("Config/AnimFeel").Hitstop
	local ToolIdle, HitVariants, BodyHits = s.shared("Anim/ToolIdle"), s.shared("Anim/HitVariants"), s.shared("Anim/BodyHits")
	-- Icônes acceptées par le ContractChecker : le vrai début du fichier.
	local cc = SOURCES.actuel["Services/ContractChecker.luau"]
	local ecrite = string.match(cc, "\nlocal OTHER_ICON_IDS[^\n]+") -- la liste, puis ses deux premières boucles
	local boucles = string.sub(cc, string.find(cc, "\nfor _, rarity in Rarities.List do", 1, true), string.find(cc, "\n-- Vague 56 (a181", 1, true))
	local icones = assert(loadstring(`{ecrite}\n{boucles}\nreturn OTHER_ICON_IDS`))
	egal(next(T.Waiting), nil, "tout livré : plus rien en attente")
	setfenv(icones, { Animations = Animations, Rarities = s.shared("Config/Rarities"), table = table })
	icones = icones()
	egal(#NEUVES, 14, "14 armes neuves")
	for _, arme in NEUVES do
		local id, nom, zone, puissance, prix, xp, xc, repli, son, stop = table.unpack(arme, 1, 10)
		local trois = coupsDe(arme)
		local tool = T.ById[id]
		verifie(tool.DisplayName == nom and tool.Asset == arme[11] and tool.TargetZones[1] == zone and tool.TargetZones[2] == zone, `{id} : nom, modèle et zone`)
		egal(tool.Power, puissance, id .. " : puissance")
		egal(tool.Price, prix, id .. " : prix")
		egal(Merge.ToolPower(tool), puissance * 20, id .. " : dégâts d'un coup, comme les autres armes de ces zones (× 20)")
		egal(Merge.ToolPrice(tool), prix, id .. " : prix en jeu, aura comprise")
		egal(ItemRobux.ByItem[id], nil, id .. " : pas de vente en Robux, comme les armes 8 à 12")
		local d = T.List[tool.Order - 1]
		verifie(math.abs(tool.Power / d.Power - xp) <= 0.0051, `{id} : ×{xp} de puissance sur {d.Id} (obtenu {tool.Power / d.Power})`)
		verifie(math.abs(tool.Price / d.Price - xc) <= 0.0051, `{id} : ×{xc} de prix sur {d.Id} (obtenu {tool.Price / d.Price})`)
		verifie(table.find(icones, "TOOL_" .. id) ~= nil, `{id} : icône ICON_TOOL_{id} acceptée`)
		-- Animations : huit noms au contrat ; aucune ancienne version (Before vide, comme Fish Bone).
		local siens = table.concat(trois, " ")
		egal(table.concat(tool.HitAnimations, " "), siens, id .. " : coups attendus de Clément")
		for name in string.gmatch(siens, "%S+") do
			local haut, plein = spec[name], spec[name .. "_Full"]
			verifie(haut and haut.UpperBodyOnly == true and haut.Marker == "Impact" and haut.Loop == false and haut.Priority == "Action", name .. " au contrat, haut du corps")
			verifie(plein and plein.UpperBodyOnly == nil and plein.Marker == "Impact" and plein.Loop == false and plein.Priority == "Action", name .. "_Full au contrat, corps entier")
			verifie(sons[name] == son and sons[name .. "_Full"] == son, `{name} : son {son}`)
			verifie(arret[name] == (stop or 0.04) and arret[name .. "_Full"] == (stop or 0.04), `{name} : arrêt sur image {stop or 0.04}`)
		end
		local t1, t2 = spec["ToolIdle_" .. id], spec[`ToolIdle_{id}_Full`]
		verifie(t1 and t2 and t1.Loop and t2.Loop and t1.UpperBodyOnly == true and t2.UpperBodyOnly == nil and t1.Marker == nil, id .. " : attentes au contrat")
		local enMain = { GetAttribute = function(_, k) return if k == "ToolId" then id else nil end }
		egal(ToolIdle.nameFor(enMain, false), "ToolIdle_" .. id, id .. " : attente à elle")
		egal(ToolIdle.fallbackFor("ToolIdle_" .. id), nil, id .. " : pas d'attente d'avant")
		verifie(type(tool.Before) == "table" and next(tool.Before) == nil and tool.FullHits == true, id .. " : Before vide, FullHits")
		egal(tool.HitAnimation, repli, id .. " : repli HitAnimation")
		local function tout() return true end
		egal(table.concat(HitVariants.forWeapon(tool, function() return false end).HitAnimations, " "), siens, id .. " : ses coups, jamais ceux d'une autre arme")
		egal(table.concat(BodyHits.names(HitVariants.forWeapon(tool, tout), false, tout), " "), table.concat(coupsDe(arme, "_Full"), " "), id .. " : tout posé, coups corps entier")
	end
	for zone, kit in KITS do
		local id = kit[1] or "BeardedAxe"
		local tool, Z = T.ById[id], Zones[zone]
		verifie(Z.Kit[1] == id and tool.Power == kit[2] and tool.Price == kit[3], `zone {zone} : kit {id}, puissance et prix d'avant`)
		egal(Z.AdvisedDamage, kit[4], `zone {zone} : force du panneau`)
		egal(Z.WindowHP, kit[5], `zone {zone} : PV de la vitrine`)
		if zone > 7 then
			verifie(T.List[tool.Order - 1].TargetZones[1] == zone - 1, `zone {zone} : l'arme du kit est la première de sa zone`)
		end
	end
	-- Bandeau « Unlock » : la vraie règle, sur la liste vendue.
	local Rules = s.shared("UnlockBannerRules")
	local function offre(Tools, argent)
		local rows, owned = {}, {}
		for _, tool in Tools.List do
			table.insert(rows, { Id = tool.Id, Order = tool.Order, Price = Merge.ToolPrice(tool) })
			owned[tool.Id] = tool.Power <= 200000 or nil
		end
		local e = Rules.BestAffordable(rows, owned, argent)
		return e and e.Id
	end
	egal(offre(T, 260e15), "MochiMallet", "bandeau : l'arme posée se propose")
	egal(offre(serveur({ "GiantNigiri" }).shared("Config/Tools"), 260e15), nil, "bandeau : une arme sans modèle ne se propose pas")
end)

-- 4. Chez le client, en Edit, zone 9 fermée -------------------------------------------------------------------------------------------
partie("client", function()
	if PASSE ~= "dev" then
		return
	end
	local s = serveur({ "BeardedAxe", "CatPaw" })
	s.shared("Config/Tools")
	local assets = s.game:FindFirstChild("ReplicatedStorage"):FindFirstChild("Assets")
	local attendu = attendue({ "BeardedAxe", "CatPaw" })
	egal(liste(ailleurs(s, "client", nil)), attendu, "client, Assets pas encore arrivés : la liste du serveur")
	local nu = { Parent = module(s, "Config/Tools").Parent, ecrit = 0 } -- module sans attribut
	function nu.GetAttribute() return nil end
	function nu.SetAttribute() nu.ecrit += 1 end
	egal(liste(ailleurs(s, "client", assets, nu)), attendu, "client sans l'attribut : sa propre place")
	egal(liste(ailleurs(s, "client", nil, nu)), AVANT, "client sans rien : la liste d'avant, sans erreur")
	egal(nu.ecrit, 0, "client : n'écrit jamais l'attribut")
	egal(liste(ailleurs(s, "edit", assets, nu)), attendu, "Edit : la liste")
	egal(nu.ecrit, 0, "Edit : rien n'est écrit dans la place")
	-- Zone 9 fermée (donc 10 à 12 aussi) : aucune de ses armes, aucun remplacement.
	local gardee = SOURCES.actuel["shared/Config/Features.luau"]
	local coupe, n = string.gsub(gardee, "\n\tZone9Dev = true,", "\n\tZone9Dev = false,")
	verifie(n == 1, "Zone9Dev coupée dans la copie")
	SOURCES.actuel["shared/Config/Features.luau"] = coupe
	local ferme = serveur(true).shared("Config/Tools")
	SOURCES.actuel["shared/Config/Features.luau"] = gardee
	egal(liste(ferme), VINGT_ET_UNE .. " MochiMallet GiantNigiri GiantChopsticks FishBone CatPaw RopeToy", "zone 9 fermée : ses armes ne se vendent pas")
	egal(next(ferme.Replaced), nil, "zone 9 fermée : rien n'est remplacé")
end)

-- 5. Achat au comptoir et sauvegarde (vrais ProfileStore, DataService, ToolService, ShopService) ---------------------------------------
local VRAIS = { "DataService", "ToolService", "ShopService" }
local STORE
local UID = 5000
local function profil(tools, cash)
	return {
		Version = 8, Cash = cash or 5e18, Economy = 2, EconomyWeightV2 = true, ItemCatalog = 3, ShopLayout = 1, DefensesRetired = true,
		Stats = { Speed = 6e15, Strength = 0 }, Upgrades = { Treadmill = 24, Bench = 0, DisplaySlots = 4, UnboxBenches = 0 }, Tools = tools,
		Items = { ["O-1"] = { Id = "Z1_ChocolatDeDubai", Source = "NPC", At = 1797000001, Zone = 1, Weight = 7 } }, Display = { ["1"] = "O-1" },
		Purchases = { ["RECU-1"] = 1797100001 }, Tutorial = { Step = 13, Done = true }, BestHeistZone = 9,
	}
end
local function range(data)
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
local function changements(s, id)
	local n = 0
	for _, line in s.lines do
		if string.find(line, "Player_" .. id, 1, true) and string.find(line, "remplacée par", 1, true) then n += 1 end
	end
	for _, line in s.warns do
		if string.find(line, "remplacement d'arme impossible", 1, true) then n += 100 end
	end
	return n
end
-- Arrive, part, et rend ce qui est écrit ; `vu` : ce que le jeu montre pendant la visite.
local function visite(s, id, pendant)
	local p = s.arrive("J" .. id, id)
	Attendre(0.5)
	local vu = { possede = p:GetAttribute("OwnedTools"), main = p:GetAttribute("EquippedTool"), degats = p:GetAttribute("Damage"), argent = p:GetAttribute("Cash") }
	if pendant then
		pendant(p)
		Attendre(0.5)
	end
	s.part(p)
	Attendre(3)
	return sauve(id), vu
end
-- Tout le profil, sauf les armes, comme sur un serveur qui ne convertit pas ; l'horloge à part.
local function reste(a, b)
	local out = table_egale(copie_sans(a, "Tools"), copie_sans(b, "Tools"), "profil", {})
	local nets = {}
	for _, e in out do
		if not (string.find(e, "At", 1, true) or string.find(e, "PlaySeconds", 1, true)) then table.insert(nets, e) end
	end
	return nets[1]
end

partie("achat", function()
	if PASSE ~= "dev" then
		return
	end
	local s = serveur({ "CatPaw", "BeardedAxe" }, nil, VRAIS)
	STORE = s.Data.GetStoreName()
	local id = range(profil({ Owned = { "Fists", "MagmaHammer" }, Equipped = "MagmaHammer" }, 300e18))
	local data = visite(s, id, function(p)
		s.demande("BuyItem", p, "RopeToy")
		s.demande("BuyItem", p, "SailAxe")
		Attendre(0.3)
		verifie(p:GetAttribute("Cash") == 300e18 and p:GetAttribute("OwnedTools") == "Fists,MagmaHammer", "arme sans modèle, et arme remplacée : achat refusé, rien débité")
		s.demande("EquipTool", p, "RopeToy")
		s.demande("BuyItem", p, "CatPaw")
		Attendre(0.3)
		egal(p:GetAttribute("Cash"), 280e18, "Cat Paw posée : achetée 20 Qi")
		egal(p:GetAttribute("OwnedTools"), "Fists,MagmaHammer,CatPaw", "Cat Paw : possédée")
		egal(p:GetAttribute("EquippedTool"), "CatPaw", "Cat Paw : équipée, plus forte")
		egal(p:GetAttribute("Damage"), 26000000, "Cat Paw : dégâts d'un coup")
		s.demande("BuyItem", p, "BeardedAxe")
		Attendre(0.3)
		egal(p:GetAttribute("Cash"), 80e18, "Bearded Axe : achetée 200 Qi, le prix de Sail Axe")
	end)
	egal(outils(data), "Fists MagmaHammer CatPaw BeardedAxe | BeardedAxe", "achats dans la sauvegarde")
end)

partie("conversion", function()
	local sans, avec = serveur(nil, nil, VRAIS), serveur({ "BeardedAxe" }, nil, VRAIS)
	STORE = sans.Data.GetStoreName()
	local actif = PASSE == "dev"
	-- { cas, Owned et Equipped, attendu converti, montré au client, dégâts, lignes de journal }
	local CAS = {
		{ "équipée", { "Fists", "MagmaHammer", "SailAxe" }, "SailAxe", "Fists MagmaHammer SailAxe BeardedAxe | BeardedAxe", "Fists,MagmaHammer,BeardedAxe", 64000000, 1 },
		{ "possédée, pas équipée", { "Fists", "SailAxe", "GoldKhopesh" }, "GoldKhopesh", "Fists SailAxe GoldKhopesh BeardedAxe | GoldKhopesh", "Fists,BeardedAxe,GoldKhopesh", 256000000, 1 },
		{ "Bearded Axe déjà possédée, Sail Axe équipée", { "Fists", "BeardedAxe", "SailAxe" }, "SailAxe", "Fists BeardedAxe SailAxe | BeardedAxe", "Fists,BeardedAxe", 64000000, 1 },
		{ "déjà convertie", { "Fists", "SailAxe", "BeardedAxe" }, "BeardedAxe", "Fists SailAxe BeardedAxe | BeardedAxe", "Fists,BeardedAxe", 64000000, 0 },
		{ "jamais eue", { "Fists", "MagmaHammer" }, "MagmaHammer", "Fists MagmaHammer | MagmaHammer", "Fists,MagmaHammer", 4000000, 0 },
		{ "Bearded Axe achetée", { "Fists", "BeardedAxe" }, "Fists", "Fists BeardedAxe | Fists", "Fists,BeardedAxe", 1, 0 },
		{ "équipée sans être possédée", { "Fists" }, "SailAxe", "Fists | SailAxe", "Fists", 1, 0 },
		{ "après une remise à zéro des armes", { "Fists" }, "Fists", "Fists | Fists", "Fists", 1, 0 },
	}
	for _, cas in CAS do
		local nom = `{PASSE}, {cas[1]}`
		local depart = profil({ Owned = cas[2], Equipped = cas[3] })
		local intact = `{table.concat(cas[2], " ")} | {cas[3]}`
		local temoin = visite(sans, range(depart))
		egal(outils(temoin), intact, nom .. " : modèle absent, profil intact")
		local id = range(depart)
		local data, vu = visite(avec, id)
		egal(outils(data), if actif then cas[4] else intact, nom .. " : armes dans la sauvegarde")
		egal(changements(avec, id), if actif then cas[7] else 0, nom .. " : une ligne au journal par changement")
		egal(reste(data, temoin), nil, nom .. " : rien d'autre ne change dans le profil")
		egal(vu.argent, 5e18, nom .. " : rien de payé")
		if actif then
			egal(vu.possede, cas[5], nom .. " : montrée au client, sans Sail Axe")
			egal(vu.degats, cas[6], nom .. " : dégâts d'un coup")
			-- Deux connexions : la seconde, sur un autre serveur, ne change rien.
			local autre = serveur({ "BeardedAxe" }, nil, VRAIS)
			local encore = visite(autre, id)
			egal(outils(encore), cas[4], nom .. " : deuxième connexion, armes pareilles")
			egal(changements(autre, id), 0, nom .. " : deuxième connexion, rien à faire")
			egal(reste(encore, data), nil, nom .. " : deuxième connexion, profil pareil")
		end
	end
	if not actif then
		return
	end
	-- Retour arrière : le modèle n'est plus là (ou l'interrupteur est coupé). Sail Axe est toujours au joueur, sans la racheter.
	local id = range(profil({ Owned = { "Fists", "SailAxe" }, Equipped = "SailAxe" }))
	visite(avec, id)
	local retour, vu = visite(sans, id, function(p)
		sans.demande("EquipTool", p, "SailAxe")
	end)
	verifie(vu.possede == "Fists,SailAxe" and vu.argent == 5e18, "retour arrière : Sail Axe encore possédée, rien de payé")
	egal(outils(retour), "Fists SailAxe BeardedAxe | SailAxe", "retour arrière : reprise en main")
	egal(outils((visite(avec, id))), "Fists SailAxe BeardedAxe | BeardedAxe", "puis de nouveau en avant : Bearded Axe, une seule fois")
	-- Le jour où la PROD ouvre la zone 9 avec Sail Axe, puis allume ZoneWeapons3 : la même règle vaut (aucun test du jeu DEV).
	local ligne = string.match(SOURCES.actuel["Services/DataService.luau"], "local function replaceWeapons%(.-\nend\n")
	verifie(ligne ~= nil and not string.find(ligne, "STORE_NAME", 1, true), "conversion : pas d'exception par jeu")
end)

if #Erreurs > 0 then
	verifie(false, `erreur non rattrapée : {Erreurs[1]}`)
end
print(`{total} vérification(s), {echecs} échec(s)`)

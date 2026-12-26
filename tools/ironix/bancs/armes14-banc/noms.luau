-- Banc armes14, partie « noms » (voir run.sh). Attendus : la note de Clément (NOTE), lue par ses tableaux, jamais le code. Il refait les
-- attaques (L-1034, 24/12, 22 h 37) : tant que COUPS_DE_CLEMENT est faux, les coups attendus sont ceux de la révision d'avant (9d712363),
-- la note ne donne que les modèles et les attentes. Sa nouvelle note livrée : sa révision dans run.sh, et vrai ici.
local COUPS_DE_CLEMENT = true -- 25/12, 19 h 21 : mêmes noms que sa note du 24/12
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
	verifie(got == want, `{label} : attendu {want}, obtenu {got}`)
end

local MUTANTS = {
	modele = { "shared/Config/Tools.luau", 'Asset = "TOOL_ChopeViking"', 'Asset = "TOOL_BeerTankard"' },
	coup = { "shared/Config/Tools.luau", '"Hit_Knight_Slash"', '"Hit_Knight_Slice"' },
	repli = { "shared/Config/Tools.luau", 'TargetZones = { 8, 8 }, HitAnimation = "HitWindow", HitAnimations = { "Hit_CatPaw', 'TargetZones = { 8, 8 }, HitAnimation = "HitWindowHeavy", HitAnimations = { "Hit_CatPaw' },
	avant = { "shared/Config/Tools.luau", 'Idle = "MummyFist", Before = {}', 'Idle = "MummyFist", Before = { Idle = "Wrench" }' },
	contrat = { "shared/Contract/Animations.luau", "{ Name = `ToolIdle_{weapon.Id}`, Loop = true", "{ Name = `ToolIdle_{weapon.Id}`, Loop = false" },
	son = { "shared/Anim/MarkerSounds.luau", "`{weapon.HitAnimation}_Impact`", '"HitWindowHeavy_Impact"' },
	arret = { "shared/Config/AnimFeel.luau", "weapon.HitStop or ", "" },
	copie = { "shared/Contract/Animations.luau", "Animations.ZoneWeapons3 = (function()", '-- "Hit_RopeToy_Lash"\nAnimations.ZoneWeapons3 = (function()' },
	id = { "shared/Config/Tools.luau", 'Id = "CatPaw", Order', 'Id = "PatteDeChat", Order' },
	prix = { "shared/Config/Tools.luau", "Power = 81_000_000, Price = 45e21", "Power = 81_000_000, Price = 46e21" },
	vente = { "shared/Config/Tools.luau", "if #missing == 0 then", "if true then" },
}
if MUTANT ~= "" then
	local m = assert(MUTANTS[MUTANT], "mutant inconnu : " .. MUTANT)
	local a, b = string.find(SOURCES.actuel[m[1]], m[2], 1, true)
	assert(a, "texte absent : " .. m[2])
	SOURCES.actuel[m[1]] = string.sub(SOURCES.actuel[m[1]], 1, a - 1) .. m[3] .. string.sub(SOURCES.actuel[m[1]], b + 1)
end

-- La note ---------------------------------------------------------------------------------------------------------------------------
local ARMES, PAR_ID, LIGNES = {}, {}, {}
for ligne in string.gmatch(NOTE, "[^\n]+") do
	local id, idle, coups, impact, duree, repli = string.match(ligne, "^| `(%w+)` | `(%w+)` | (.-) | (%d+,%d+) s | (%d+,%d+) s | `(%w+)` |$")
	if id then
		local trois = {}
		for nom in string.gmatch(coups, "`([%w_]+)`") do table.insert(trois, nom) end
		local arme = { Id = id, Idle = idle, Coups = trois, Impact = tonumber((string.gsub(impact, ",", "."))), Duree = tonumber((string.gsub(duree, ",", "."))), Repli = repli }
		table.insert(ARMES, arme)
		PAR_ID[id] = arme
	end
	local qui, modele = string.match(ligne, "^| `(%w+)` | `(TOOL_%w+)` |$")
	if qui then PAR_ID[qui].Modele = modele end
	local corps = string.match(ligne, "^%s*(%b{}),$")
	if corps and string.find(corps, "Name = ", 1, true) then
		table.insert(LIGNES, assert(loadstring("return " .. corps))())
	end
end
local modeles = 0
for _, arme in ARMES do modeles += if arme.Modele then 1 else 0 end
verifie(#ARMES == 14 and modeles == 14 and #LIGNES == 112, `note : {#ARMES} armes, {modeles} modèles, {#LIGNES} animations (14, 14 et 112)`)

-- Serveurs --------------------------------------------------------------------------------------------------------------------------
local DEV, EN_PROD = 10774974820, 10774998269
local MUET = setmetatable({}, { __index = function(_, name)
	return if name == "Priority" or name == "Init" or name == "Start" then nil else function() end
end })
-- `poses` : { modele, noms } par arme posée dans la place.
local function serveur(version, poses, vrais, gameId)
	return Serveur({
		gameId = gameId or DEV,
		version = version,
		vrais = vrais or { "DataService" },
		bouchons = { VendorService = function(server)
			local assets = node(server, "Folder", "Assets", server.game:FindFirstChild("ReplicatedStorage"))
			local tools = node(server, "Folder", "Tools", assets)
			local joueur = node(server, "Folder", "Player", node(server, "Folder", "Animations", assets))
			for _, pose in poses or {} do
				node(server, "MeshPart", "Handle", node(server, "Tool", pose[1], tools))
				for _, nom in pose[2] do node(server, "Animation", nom, joueur)._p.AnimationId = "rbxassetid://123" end
			end
			node(server, "Folder", "Icons", assets)
			return MUET
		end },
	})
end
local function posee(arme) -- l'arme posée comme le dit la note, sans ses _Full
	local noms = table.clone(arme.Coups)
	table.insert(noms, "ToolIdle_" .. arme.Idle)
	return { arme.Modele, noms }
end
if not COUPS_DE_CLEMENT then
	local v = serveur("base")
	LIGNES = {}
	for _, w in v.shared("Contract/Animations").ZoneWeapons3 do
		PAR_ID[w.Id].Coups = w.Hits
		for _, nom in w.Hits do
			table.insert(LIGNES, { Name = nom, Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true })
			table.insert(LIGNES, { Name = nom .. "_Full", Loop = false, Priority = "Action", Marker = "Impact" })
		end
		table.insert(LIGNES, { Name = "ToolIdle_" .. w.Id, Loop = true, Priority = "Action", UpperBodyOnly = true })
		table.insert(LIGNES, { Name = `ToolIdle_{w.Id}_Full`, Loop = true, Priority = "Action" })
	end
	for _, w in v.shared("Config/Tools").Waiting do assert(#w == 5) end
	-- Les deux armes à HitWindow d'avant : baguettes et épée.
	for _, arme in ARMES do arme.Repli = if arme.Id == "GiantChopsticks" or arme.Id == "SwordAndShield" then "HitWindow" else "HitWindowHeavy" end
	verifie(#LIGNES == 112, `{#LIGNES} lignes au contrat d'avant (112)`)
end
local TOUT = {}
for _, arme in ARMES do table.insert(TOUT, posee(arme)) end
local function ecarts(a, b, path, out)
	if type(a) ~= "table" or type(b) ~= "table" then
		if a ~= b then table.insert(out, `{path} : {tostring(a)} / {tostring(b)}`) end
		return out
	end
	for k, v in a do ecarts(v, b[k], `{path}.{tostring(k)}`, out) end
	for k in b do
		if a[k] == nil then table.insert(out, `{path}.{tostring(k)} en trop`) end
	end
	return out
end
local function pareil(a, b, label)
	local out = ecarts(a, b, "", {})
	verifie(#out == 0, `{label} ({#out} écart(s) {table.concat(out, " ; ", 1, math.min(#out, 3))})`)
end

local s
local T
-- La révision d'avant, ses 14 armes posées sous ses noms à elle.
local PROVISOIRE = {}
do
	local v = serveur("base")
	for _, arme in ARMES do
		local w = v.shared("Config/Tools").Waiting[arme.Id]
		verifie(w ~= nil and #w == 5, `{arme.Id} : le même Id avant ({if w then #w else 0} choses attendues)`)
		if w then table.insert(PROVISOIRE, { w[1], { w[2], w[3], w[4], w[5] } }) end
	end
end
s = serveur("actuel", TOUT)
T = s.shared("Config/Tools")
local vieux = serveur("base", PROVISOIRE)
local V = vieux.shared("Config/Tools")

-- 1. Config/Tools, nom par nom ---------------------------------------------------------------------------------------------------------
local attenteMax = s.shared("Config/Shatter").Hit.ImpactMaxWait
for _, arme in ARMES do
	local id, tool = arme.Id, T.ById[arme.Id]
	verifie(tool ~= nil, id .. " : en vente")
	if tool == nil then continue end
	egal(tool.Asset, arme.Modele, id .. " : modèle")
	egal(tool.Idle, arme.Idle, id .. " : attente")
	egal(table.concat(tool.HitAnimations, " "), table.concat(arme.Coups, " "), id .. " : coups")
	egal(tool.HitAnimation, arme.Repli, id .. " : repli")
	verifie(tool.FullHits == true and type(tool.Before) == "table" and next(tool.Before) == nil, id .. " : FullHits, Before vide")
	verifie(arme.Impact < attenteMax and arme.Impact < arme.Duree, `{id} : l'Impact ({arme.Impact} s) vient avant l'attente maximale du code ({attenteMax} s)`)
	local w = V.ById[id]
	verifie(w ~= nil and tool.Power == w.Power and tool.Price == w.Price and tool.Order == w.Order and tool.DisplayName == (if id == "BeerTankard" then "Viking Mug" else w.DisplayName), id .. " : puissance, prix et ordre comme avant, nom affiché (Viking Mug : 25/12)")
	pareil(tool.TargetZones, w and w.TargetZones, id .. " : zone comme avant")
end
local tenues = {}
for _, tool in T.List do
	if tool.HoldIdle then table.insert(tenues, tool.Id) end
end
egal(table.concat(tenues, " "), "GiantChopsticks RopeToy SwordAndShield BatteringRam", "armes dont l'attente est tenue (section 3 de la note)")
-- Les armes d'avant : pas une valeur, pas une place.
local ici, avant = {}, {}
for _, liste in { { T, ici }, { V, avant } } do
	for _, tool in liste[1].List do
		if not PAR_ID[tool.Id] then table.insert(liste[2], tool) end
	end
end
egal(#ici, 25, "armes d'avant, Sail Axe remplacée")
pareil(ici, avant, "armes d'avant comme avant")
local sansA, sansB = serveur("actuel"), serveur("base")
pareil(sansA.shared("Config/Tools").List, sansB.shared("Config/Tools").List, "rien de posé : les 26 armes d'avant, comme avant")
do
	local tools = table.clone(serveur("actuel", TOUT, nil, EN_PROD).shared("Config/Tools"))
	tools.NewWeapons = nil -- clé neuve
	tools.NightWeapon, tools.PowerSource = nil, nil -- 25/12 (L-1043) : Bat Bat, absente de List et de ById en PROD (banc batbat)
	pareil(tools, serveur("base", PROVISOIRE, nil, EN_PROD).shared("Config/Tools"), "PROD : Config/Tools comme avant")
end

-- 2. Contrat, sons, arrêts sur image ----------------------------------------------------------------------------------------------------
local P, Q = s.shared("Contract/Animations").Player, vieux.shared("Contract/Animations").Player
local neufs, anciens, auContrat = {}, {}, {}
for _, ligne in LIGNES do neufs[ligne.Name] = ligne end
for _, w in vieux.shared("Contract/Animations").ZoneWeapons3 do
	for _, nom in w.Hits do anciens[nom], anciens[nom .. "_Full"] = true, true end
	anciens["ToolIdle_" .. w.Id], anciens[`ToolIdle_{w.Id}_Full`] = true, true
end
-- Animations ajoutées au contrat depuis (rien à voir avec les armes) : SwingBat_Full (Clément, 26/12).
local AJOUTS = { SwingBat_Full = true }
local ajoutees = 0
local restent, restaient = {}, {}
for _, anim in P do
	verifie(auContrat[anim.Name] == nil, anim.Name .. " : une seule fois au contrat")
	auContrat[anim.Name] = anim
	if AJOUTS[anim.Name] then ajoutees += 1 elseif not neufs[anim.Name] then table.insert(restent, anim) end
end
for _, anim in Q do
	if not anciens[anim.Name] then table.insert(restaient, anim) end
end
for nom, ligne in neufs do pareil(auContrat[nom], ligne, `contrat : {nom}, comme la ligne de Clément`) end
egal(#P - ajoutees, #Q, "contrat : autant de noms qu'avant")
pareil(restent, restaient, "contrat : les autres lignes, même ordre")
local function sonsDe(serv)
	local sons, autres = {}, {}
	for _, entry in serv.shared("Anim/MarkerSounds").Player do
		if neufs[entry.Anim] or anciens[entry.Anim] then sons[entry.Anim] = sons[entry.Anim] and "deux" or `{entry.Marker} {entry.Sound}` elseif not AJOUTS[entry.Anim] then table.insert(autres, entry) end
	end
	return sons, autres
end
local sons, autresSons = sonsDe(s)
local _, sonsAvant = sonsDe(vieux)
pareil(autresSons, sonsAvant, "sons des autres animations comme avant")
local arret, arretAvant = s.shared("Config/AnimFeel").Hitstop, vieux.shared("Config/AnimFeel").Hitstop
for _, arme in ARMES do
	local son = if arme.Repli == "HitWindow" then "Impact HitWindow_Impact" else "Impact HitWindowHeavy_Impact"
	local stop = if arme.Id == "BeardedAxe" then 0.07 elseif arme.Repli == "HitWindow" then 0.04 else 0.1
	for _, coup in arme.Coups do
		for _, nom in { coup, coup .. "_Full" } do
			egal(sons[nom], son, nom .. " : son à l'Impact")
			egal(arret[nom], stop, nom .. " : arrêt sur image")
			if not COUPS_DE_CLEMENT then egal(arretAvant[nom] or arretAvant.Default, stop, nom .. " : arrêt sur image d'avant") end
		end
	end
end
for _, table_ in { sons, arret } do
	for nom in table_ do
		verifie(string.sub(nom, 1, 4) ~= "Hit_" or auContrat[nom] ~= nil, nom .. " : réglage d'un nom du contrat")
	end
end
local ailleurs = true
for nom, secondes in arretAvant do
	if not anciens[nom] then ailleurs = ailleurs and arret[nom] == secondes end
end
verifie(ailleurs, "arrêts sur image des autres coups comme avant")

-- Un seul endroit : les coups d'une arme changés sur sa ligne de Config/Tools, le contrat, les sons, les arrêts, la vente et le coup joué
-- suivent ; et aucun de ces noms n'est écrit ailleurs dans src/.
do
	local chemin, garde = "shared/Config/Tools.luau", SOURCES.actuel["shared/Config/Tools.luau"]
	local ligne = string.match(garde, '\n(\t{ Id = "RopeToy", Order[^\n]+)')
	local neuve = string.gsub(string.gsub(string.gsub(ligne, "Hit_RopeToy_Whirl", "Hit_Neuf_Un"), "Hit_RopeToy_Lash", "Hit_Neuf_Deux"), "Hit_RopeToy_Tug", "Hit_Neuf_Trois")
	neuve = string.gsub(neuve, 'HitAnimation = "HitWindowHeavy"', 'HitAnimation = "HitWindow"')
	local a, b = string.find(garde, ligne, 1, true)
	SOURCES.actuel[chemin] = string.sub(garde, 1, a - 1) .. neuve .. string.sub(garde, b + 1)
	local pose = { "TOOL_CordeANoeuds", { "Hit_Neuf_Un", "Hit_Neuf_Deux", "Hit_Neuf_Trois", "ToolIdle_RopeToy" } }
	local autre = serveur("actuel", { pose })
	local noms, sonNeuf = {}, {}
	for _, anim in autre.shared("Contract/Animations").Player do noms[anim.Name] = anim end
	for _, entry in autre.shared("Anim/MarkerSounds").Player do sonNeuf[entry.Anim] = entry.Sound end
	local stop = autre.shared("Config/AnimFeel").Hitstop
	local suit = autre.shared("Config/Tools").ById.RopeToy ~= nil and noms.Hit_RopeToy_Lash == nil and sonNeuf.Hit_RopeToy_Lash == nil and stop.Hit_RopeToy_Lash == nil
	for _, nom in { "Hit_Neuf_Un", "Hit_Neuf_Deux_Full", "Hit_Neuf_Trois" } do
		suit = suit and noms[nom] ~= nil and sonNeuf[nom] == "HitWindow_Impact" and stop[nom] == 0.04
	end
	verifie(suit, "un coup changé sur la seule ligne de l'arme : contrat, sons, arrêts et vente suivent")
	SOURCES.actuel[chemin] = garde
	local ailleurs_ = {}
	for fichier, source in SOURCES.actuel do
		if fichier ~= chemin then
			for _, arme in ARMES do
				for _, coup in arme.Coups do
					if string.find(source, coup, 1, true) then table.insert(ailleurs_, `{coup} dans {fichier}`) end
				end
			end
		end
	end
	verifie(#ailleurs_ == 0 and AILLEURS == 0, `aucun de ces coups écrit ailleurs que dans Config/Tools ({ailleurs_[1] or ""}, {AILLEURS} ligne(s) dans src/)`)
end

-- 3. Vente selon ce qui est posé ----------------------------------------------------------------------------------------------------------
local function vendues(Tools)
	local out = {}
	for _, arme in ARMES do
		if Tools.ById[arme.Id] then table.insert(out, arme.Id) end
	end
	return table.concat(out, " ")
end
egal(vendues(serveur("actuel", PROVISOIRE).shared("Config/Tools")), "GiantChopsticks MummyFist JackalSceptre BatteringRam LobsterClaw Hammerhead", "modèles posés sous nos noms d'avant : les six dont il garde les coups")
for _, arme in ARMES do
	local seule = serveur("actuel", { posee(arme) }).shared("Config/Tools")
	egal(vendues(seule), arme.Id, arme.Id .. " posée seule : en vente, elle seule")
	local complet = posee(arme)
	for i, nom in complet[2] do
		local reste = table.clone(complet[2])
		table.remove(reste, i)
		local presque = serveur("actuel", { { complet[1], reste } }).shared("Config/Tools")
		verifie(vendues(presque) == "" and table.concat(presque.Waiting[arme.Id] or {}, " ") == nom, `{arme.Id} sans {nom} : pas en vente, et c'est dit`)
	end
	local nu = serveur("actuel", { { "TOOL_Autre", complet[2] } }).shared("Config/Tools")
	verifie(vendues(nu) == "" and table.concat(nu.Waiting[arme.Id] or {}, " ") == arme.Modele, arme.Id .. " sans son modèle : pas en vente, et c'est dit")
end

-- 4. Arme achetée sous l'ancien Id (DEV), par les vrais services ----------------------------------------------------------------------------
local VRAIS = { "DataService", "ToolService", "ShopService" }
local comptoir = serveur("base", PROVISOIRE, VRAIS)
local STORE = comptoir.Data.GetStoreName()
local UID = 7000
local function profil(cash)
	UID += 1
	Base[STORE] = Base[STORE] or {}
	Base[STORE]["Player_" .. UID] = { Data = {
		Version = 8, Cash = cash, Economy = 2, EconomyWeightV2 = true, ItemCatalog = 3, ShopLayout = 1, DefensesRetired = true,
		Stats = { Speed = 6e15, Strength = 0 }, Upgrades = { Treadmill = 24, Bench = 0, DisplaySlots = 4, UnboxBenches = 0 }, Tools = { Owned = { "Fists" }, Equipped = "Fists" },
		Items = {}, Display = {}, Purchases = {}, Tutorial = { Step = 13, Done = true }, BestHeistZone = 12,
	}, MetaData = { ProfileCreateTime = 1794000000, SessionLoadCount = 3, LastUpdate = Monde.START, MetaTags = {} }, RobloxMetaData = {}, UserIds = { UID }, GlobalUpdates = { 0, {} } }
	return UID
end
local function visite(serv, id, pendant)
	local p = serv.arrive("J" .. id, id)
	Attendre(0.5)
	if pendant then
		pendant(p)
		Attendre(0.3)
	end
	local vu = { possede = p:GetAttribute("OwnedTools"), main = p:GetAttribute("EquippedTool"), degats = p:GetAttribute("Damage"), argent = p:GetAttribute("Cash") }
	serv.part(p)
	Attendre(3)
	local tools = Base[STORE]["Player_" .. id].Data.Tools
	return vu, `{table.concat(tools.Owned, " ")} | {tools.Equipped}`
end
local jeu, vide = serveur("actuel", TOUT, VRAIS), serveur("actuel", nil, VRAIS)
for _, arme in ARMES do
	local prix = V.ById[arme.Id].Price
	local id = profil(prix * 3)
	local vuAvant, sauve = visite(comptoir, id, function(p) comptoir.demande("BuyItem", p, arme.Id) end)
	egal(sauve, `Fists {arme.Id} | {arme.Id}`, arme.Id .. " : achetée avec le code d'avant")
	local vu, apres = visite(jeu, id)
	egal(apres, `Fists {arme.Id} | {arme.Id}`, arme.Id .. " : gardée dans la sauvegarde")
	verifie(vu.possede == "Fists," .. arme.Id and vu.main == arme.Id, `{arme.Id} : possédée et en main avec le code d'aujourd'hui ({vu.possede}, {vu.main})`)
	verifie(vu.degats == vuAvant.degats and vu.degats == T.ById[arme.Id].Power * 20 and vu.argent == vuAvant.argent and math.abs(vu.argent / prix - 2) < 1e-9, `{arme.Id} : mêmes dégâts, payée une seule fois`)
	-- Son modèle pas encore posé sous le nouveau nom : rien n'est perdu, elle revient quand il l'est.
	local _, entre = visite(vide, id)
	egal(entre, `Fists {arme.Id} | {arme.Id}`, arme.Id .. " : pas encore posée, la sauvegarde ne bouge pas")
	egal((visite(jeu, id)).main, arme.Id, arme.Id .. " : posée, de nouveau en main")
end

-- 5. PROD (47120c77) ----------------------------------------------------------------------------------------------------------------------
egal(VUS_EN_PROD, 0, "PROD 47120c77 : lignes de src/ qui nomment une des 14 armes")
egal(#string.split(IDS, "|"), 14, "PROD : 14 Ids cherchés")
do
	local prod = Serveur({ gameId = EN_PROD, version = "prod", vrais = { "DataService" } })
	local ids = {}
	for _, tool in prod.shared("Config/Tools").List do table.insert(ids, tool.Id) end
	egal(table.concat(ids, " "), "Fists Plunger FryingPan Wrench Machete TikiClub StoneAxe Crowbar Shovel CactusClub Pickaxe ShipOar Hammer Anchor IcePick Sledgehammer FireAxe ObsidianAxe AngleGrinder Chainsaw MagmaHammer", "PROD : les armes qu'on peut y recevoir")
	local grant = string.match(SOURCES.prod["Services/ToolService.luau"], "function ToolService%.Grant%(.-\nend\n")
	local n = select(2, string.gsub(SOURCES.prod["Services/ToolService.luau"], "table%.insert%(data%.Tools%.Owned", ""))
	verifie(grant ~= nil and string.find(grant, "Tools.ById[toolId] == nil then\n\t\treturn false", 1, true) ~= nil and n == 1, "PROD : seul Grant ajoute une arme, et refuse un Id hors de cette liste")
end

for _, e in Erreurs do verifie(false, "erreur non rattrapée : " .. e) end
print(`{total} vérification(s), {echecs} échec(s)`)

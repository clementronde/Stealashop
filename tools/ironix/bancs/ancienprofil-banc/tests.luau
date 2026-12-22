-- Banc ancienprofil (Cantin, 29/11 ; lot sauvegarde du 22/12) : un joueur de la PROD perd-il quelque chose en arrivant avec un vieux
-- profil ? run.sh pose devant : SOURCES (src d'aujourd'hui, et src de la PROD du 20/12), monde.luau, profils.luau, puis PASSE
-- ("prod" ou "dev") et PARTIE (nil : tout ; sinon une seule partie, pour les mutants).
-- Tous les nombres attendus sont écrits à la main ; d'où ils viennent : commentaire de la ligne, ou lab/sauvegarde/attendu.md.
local total, echecs = 0, 0
local function verifie(ok, label, detail)
	total += 1
	if ok then
		if VERBOSE then
			print("  ok " .. label)
		end
	else
		echecs += 1
		print("ÉCHEC " .. label .. (if detail then " : " .. detail else ""))
	end
	return ok
end
local function partie(name, f)
	if PARTIE == nil or PARTIE == name then
		f()
	end
end

local GAME = if PASSE == "dev" then 10774974820 else 10774998269
local STORE = if PASSE == "dev" then nil else "PlayerData"
local VRAIS = {}
for name in string.gmatch("Data Cosmetic Display Funnel Gear Gift GroupGift Hotbar Index Inventory Leaderboard Monetization Offline PlayerTitle Potion Quest Rebirth Reward Settings ShopLike Shop SkillTree Stats Tool WeeklyLeaderboard Wheel PawnShop Code Telemetry Unbox HeldItem Notification Training Trap Badge AdminTitles Admin Carry Plot Tutorial ShopStage Rayon Hub", "%w+") do
	table.insert(VRAIS, name .. "Service")
end

local function serveur(opts)
	opts = opts or {}
	opts.gameId, opts.vrais = opts.gameId or GAME, opts.vrais or VRAIS
	if opts.passKo == nil and opts.passes == nil then
		opts.passKo = true -- Roblox ne répond pas pour les gamepasses : le profil fait foi
	end
	local s = Serveur(opts)
	STORE = STORE or s.Data.GetStoreName()
	return s
end
local UID = 1000
local function neuf()
	UID += 1
	return UID
end
local function range(id, data, meta)
	Base[STORE] = Base[STORE] or {}
	local at = Monde.START + math.floor(Monde.NOW)
	local m = { ProfileCreateTime = 1794000000, SessionLoadCount = 3, LastUpdate = at - 90000, MetaTags = {} }
	for k, v in meta or {} do
		m[k] = v
	end
	Base[STORE]["Player_" .. id] = { Data = Copie(data), MetaData = m, RobloxMetaData = {}, UserIds = { id }, GlobalUpdates = { 0, {} } }
end
local function enveloppe(id)
	return Base[STORE] and Base[STORE]["Player_" .. id]
end
local function sauve(id) -- ce qui est écrit dans le magasin
	local e = enveloppe(id)
	return e and e.Data
end
-- Premier serveur : apprend le nom du magasin (DEV : dépend de Config/Balance), puis sert aux profils d'une seule visite.
local commun = serveur()

-- Comparaison champ par champ. `want` : valeurs exactes, ou fonctions (valeur) -> boolean pour ce que l'horloge ou le hasard décide.
local function ecarts(got, want, path, out)
	out = out or {}
	path = path or ""
	if type(want) == "function" then
		if not want(got) then
			table.insert(out, `{path} = {if type(got) == "table" then "table" else tostring(got)} (refusé)`)
		end
	elseif type(want) == "table" then
		if type(got) ~= "table" then
			table.insert(out, `{path} = {tostring(got)}, attendu une table`)
			return out
		end
		for k, v in want do
			ecarts(got[k], v, if path == "" then tostring(k) else path .. "." .. tostring(k), out)
		end
		for k, v in got do
			if want[k] == nil then
				table.insert(out, `{path}.{tostring(k)} en trop ({if type(v) == "table" then "table" else tostring(v)})`)
			end
		end
	elseif got ~= want then
		table.insert(out, `{path} = {if type(got) == "number" then string.format("%.17g", got) else tostring(got)}, attendu {if type(want) == "number" then string.format("%.17g", want) else tostring(want)}`)
	end
	return out
end
-- Une vérification par champ de tête du profil.
local function compare(label, got, want)
	if type(got) ~= "table" then
		verifie(false, label, "pas de profil")
		return
	end
	local names = {}
	for k in want do
		names[k] = true
	end
	for k in got do
		names[k] = true
	end
	for k in names do
		local list = if want[k] == nil then { `en trop : {if type(got[k]) == "table" then "table" else tostring(got[k])}` } else ecarts(got[k], want[k], tostring(k))
		verifie(#list == 0, `{label} : {k}`, table.concat(list, " ; "))
	end
end
local function libre()
	return true
end
local function entre(a, b)
	return function(v)
		return type(v) == "number" and v >= a and v <= b
	end
end
local function avec(base, plus)
	local out = Copie(base)
	for k, v in plus do
		out[k] = v
	end
	return out
end
local function lignes(s, from, text)
	local n = 0
	for i = from + 1, #s.lines do
		if string.find(s.lines[i], text, 1, true) then
			n += 1
		end
	end
	return n
end
local function compte(t)
	local n = 0
	for _ in t or {} do
		n += 1
	end
	return n
end
-- Objets : { [uid] = ItemId } ; les uid tirés au sort (anciens colis) deviennent « neuf:<ItemId> ».
local function nommer(data, connus)
	local out, names = Copie(data), {}
	out.Items = {}
	for uid, entry in data.Items do
		local name = if connus[uid] then uid else "neuf:" .. tostring(entry.Id)
		names[uid] = name
		out.Items[name] = entry
	end
	out.Reserve = {}
	for i, uid in data.Reserve or {} do
		out.Reserve[i] = names[uid] or uid
	end
	return out
end

------------------------------------------------------------------------------------------------------------------------------------------
-- 1. Chaque ancien format : chargement, 5 minutes de jeu, sauvegarde, second serveur ; tout le profil, champ par champ
------------------------------------------------------------------------------------------------------------------------------------------

-- Ce que tout profil reçoit au passage et que l'horloge, le hasard ou la mesure décide : rien que le joueur possède.
local MESURES = { Quests = libre, TomorrowTold = libre, FirstHeists = libre, Funnels = libre, RarityFinds = libre, GiftPreview = libre }
local DEV = PASSE == "dev"

local ATTENDU = {}
ATTENDU.v1 = avec(MESURES, {
	Version = 8,
	Economy = 2, -- table 2 …
	EconomyWeightV2 = true, -- … des poids : dite « table 3 » dans EconomyBackup (A9, 09/12)
	EconomyBackup = { From = 1, To = 3, Before = { Cash = 9900000, Speed = 100000000 }, After = { Cash = 800000000000000, Speed = 19000000000 } },
	ItemCatalog = 3,
	ShopLayout = 1,
	Cash = 800000000000000, -- la FireAxe : 9 900 000 $ en table 1, 800 000 000 000 000 $ en table 2
	Stats = { Speed = 19000000000, Strength = 500 }, -- panneau de la zone 5 : 100 M en table 1, 19 G en table 2
	Upgrades = { Treadmill = 12, Bench = 3, DisplaySlots = 3, UnboxBenches = 1 },
	Tools = { Owned = { "Fists", "Wrench", "Crowbar" }, Equipped = "Crowbar" },
	Cosmetics = { Auras = { "Shine", "Fire" }, Trails = {}, EquippedAura = "Fire" }, -- Spark et Flame, remplacées (L-205)
	Items = {
		["V1-1"] = { Id = "Z1_ChocolatDeDubai", Source = "NPC", At = 1794000001, Weight = 10 }, -- Hot-dog en or → Canette (v2) → Chocolat (v3)
		["V1-2"] = { Id = "Z4_BraceletDAmitie", Source = "PvP", At = 1794000002, Weight = 10 }, -- Montre → Montre en or, 2e Commun de la zone 4
		["V1-3"] = { Id = "Z6_LingotGeant", Source = "NPC", At = 1794000003, Weight = 10 }, -- Liasse → Lingot d'or, 1er Rare de la zone 6
		["V1-4"] = { Id = "Z1_ChocolatDeDubai", Source = "NPC", At = 1794000004, Weight = 10 },
		["V1-5"] = { Id = "Z9_ObjetInconnu", Source = "NPC", At = 1794000005, Weight = 10 }, -- inconnu : gardé
		["neuf:Z5_TableauPixelArt"] = { Id = "Z5_TableauPixelArt", Source = "NPC", At = entre(1798000000, 1798100000), Weight = 10, Zone = 5 }, -- colis de l'établi 1 : Vase, 3e Peu commun de la zone 5
		["neuf:Z1_ChocolatDeDubai"] = { Id = "Z1_ChocolatDeDubai", Source = "NPC", At = entre(1798000000, 1798100000), Weight = 10, Zone = 1 }, -- colis de l'établi 2
	},
	Display = { ["1"] = "V1-2", ["3"] = "V1-4" },
	Vault = { ["1"] = "V1-3" },
	Reserve = function(list)
		return type(list) == "table" and #list == 3
	end,
	Boxes = {},
	Tutorial = { Step = 9, Done = true, Gifts = {} },
	Lifetime = { Heists = 12, Steals = 2, Defenses = 1, PlaySeconds = 3600, BestIncome = 3303 }, -- Commun zone 4, 2e rang : 3 × 10³ × 1,1 ; Commun zone 1 : 3
	Purchases = { ["RECU-V1"] = 0 },
	PendingGrants = {},
	Monetization = { Passes = {}, StarterPack = false, OpenNowCredit = 0 },
	Boosts = { Cash = 0 },
	Index = { Z1_ChocolatDeDubai = 1794000001, Z4_BraceletDAmitie = 1794000002, Z6_LingotGeant = 1794000003, Z5_TableauPixelArt = entre(1798000000, 1798100000) },
	IndexMutations = {},
	Offline = { Income = 3303, LastSeenAt = entre(1798000000, 1798100000) },
	Rewards = {
		Daily = { Streak = 0, LastDay = 0 },
		Playtime = { Day = entre(20810, 20811), Seconds = entre(4, 6), Claimed = {} }, -- 20 810 : 23/12/2026, jour du banc
		Weekly = { Week = 2973, Days = 1, LastDay = entre(20810, 20811), ClaimedWeek = 0 },
	},
	Rebirths = 0,
	Diamonds = 0,
	WeeklyBoard = { Week = 2973, BestIncome = 3303, StealsAt = 2, Rewarded = {}, Pending = {} },
	Wheel = { Extra = 0, FreeDay = 0 },
	DefensesRetired = DEV,
	Title = "",
	TitleOG = libre,
	GroupGift = false,
	GroupGiftLuckLeft = 0,
	LoadingBreakSeen = false,
	FirstSeenAt = 1794000001,
	FirstUnboxAt = -1,
	BestHeistZone = 0,
})
ATTENDU.nov24 = avec(MESURES, {
	Version = 8,
	Economy = 2,
	EconomyWeightV2 = true,
	EconomyBackup = {
		From = 1,
		To = 3,
		Before = { Cash = 9900000, Speed = 100000000, OfflinePending = 3100, BestIncome = 12000 },
		After = { Cash = 800000000000000, Speed = 19000000000, OfflinePending = 1900000, BestIncome = entre(12001, 1e13) },
	},
	ItemCatalog = 3,
	ShopLayout = 1,
	Cash = 800000000061700, -- + 1 700 + 60 000 : les 2 niveaux de Walls, compétence retirée, remboursés (Config/Economy)
	Stats = { Speed = 19000000000, Strength = 0 },
	Upgrades = { Treadmill = 12, Bench = 0, DisplaySlots = 4, UnboxBenches = 0 },
	Tools = { Owned = { "Fists", "Wrench", "Crowbar", "Hammer", "Sledgehammer", "FireAxe" }, Equipped = "FireAxe" },
	Cosmetics = { Auras = { "Shine", "Fire", "Storm", "Poison" }, Trails = {}, EquippedAura = "Poison" },
	Items = { -- renommage v2 → v3 : table d'attendu.md
		["N-1"] = { Id = "Z1_ChocolatDeDubai", Source = "NPC", At = 1795300001, Zone = 1, Weight = 3 },
		["N-2"] = { Id = "Z4_LunettesDeStar", Source = "NPC", At = 1795400002, Zone = 4, Weight = 8 },
		["N-3"] = { Id = "Z4_MicroDePopStar", Source = "NPC", At = 1795400003, Zone = 4, Weight = 15 },
		["N-4"] = { Id = "Z3_ProjecteurGalaxie", Source = "PvP", At = 1795450004, Zone = 3, Weight = 22 },
		["N-5"] = { Id = "Z6_BilletQuiCourt", Source = "NPC", At = 1795500005, Zone = 6, Weight = 40 },
		["N-6"] = { Id = "Z6_BilletQuiCourt", Source = "PvP", At = 1795550006, Zone = 6, Weight = 12 },
		["N-7"] = { Id = "Z6_CerveauDore", Source = "NPC", At = 1795600007, Zone = 6, Weight = 60 },
		["N-8"] = { Id = "Secret_ToilettesEnOr", Source = "NPC", At = 1795650008, Zone = 6, Weight = 5 },
	},
	Display = { ["1"] = "N-7" },
	Vault = { ["1"] = "N-8" },
	Reserve = function(list)
		return type(list) == "table" and #list == 6
	end,
	Boxes = {},
	Tutorial = { Step = 13, Done = true, Gifts = { Tool = true, Aura = true } },
	-- Mythique 9 765 625 × 10⁵ (zone 6) × 1,21 (3e rang) × 6 (60 kg) × 2 (gamepass ×2 Cash)
	Lifetime = { Heists = 85, Steals = 6, Defenses = 2, PlaySeconds = 72000, BestIncome = 14179687500000 },
	Purchases = { ["RECU-A1"] = 1795200101, ["RECU-A2"] = 1795300102, ["RECU-A3"] = 1795400103 },
	PendingGrants = {},
	Monetization = { Passes = { DoubleCash = true, DoubleSpeed = true }, StarterPack = true, OpenNowCredit = 30 },
	Boosts = { Cash = 0 },
	Index = {
		Z2_BusEnGelatine = 1795200000,
		Z1_ChocolatDeDubai = 1795300001,
		Z4_LunettesDeStar = 1795400002,
		Z4_MicroDePopStar = 1795400003,
		Z3_ProjecteurGalaxie = 1795450004,
		Z6_BilletQuiCourt = 1795500005,
		Z6_CerveauDore = 1795600007,
		Secret_ToilettesEnOr = 1795650008,
	},
	IndexMutations = {},
	Offline = { Income = 14179687500000, LastSeenAt = entre(1798000000, 1798100000), Pending = 1900000 }, -- 3 100 = Crowbar en table 1, 1 900 000 en table 2
	Rewards = {
		Daily = { Streak = 3, LastDay = 20784 },
		Playtime = { Day = entre(20810, 20811), Seconds = entre(4, 6), Claimed = {} },
		Weekly = { Week = 2973, Days = 1, LastDay = entre(20810, 20811), ClaimedWeek = 0 },
	},
	Rebirths = 0,
	Diamonds = 25,
	WeeklyBoard = { Week = 2973, BestIncome = 14179687500000, StealsAt = 6, Rewarded = {}, Pending = {} },
	Wheel = { Extra = 0, FreeDay = 0 },
	SkillTree = { BoxLuck = 1 },
	DefensesRetired = DEV,
	Title = "",
	TitleOG = libre,
	GroupGift = false,
	GroupGiftLuckLeft = 0,
	LoadingBreakSeen = false,
	FirstSeenAt = 1795200000,
	FirstUnboxAt = -1,
	BestHeistZone = 0,
})
do -- la PROD du 20/12 : rien ne bouge, sauf ce qui se compte en jouant
	local p = Anciens.prod2012()
	p.Boosts.Cash = entre(1790, 1799) -- secondes de jeu restantes (1 800)
	p.GroupGiftLuckLeft = 0 -- ancien ×2 Luck du cadeau de groupe retiré exprès (Cantin, 18/12)
	p.LoadingBreakSeen = false -- L-1004 (22/12) : champ ajouté
	p.Hotbar = { "P-6", "P-5", "", "", "", "" } -- complétée à 6 cases
	p.Offline = { Income = libre, LastSeenAt = entre(1798000000, 1798100000), Pending = 777000 }
	p.Rewards.Playtime = { Day = entre(20810, 20811), Seconds = entre(4, 6), Claimed = {} } -- un autre jour
	p.Rewards.Weekly = { Week = 2973, Days = 2, LastDay = entre(20810, 20811), ClaimedWeek = 2972 }
	p.DefensesRetired = DEV
	ATTENDU.prod2012 = avec(p, MESURES)
end

-- Cinq minutes de jeu par les vrais services ; rend les attentes de fin, écrites à la main.
local JEU = {}
function JEU.v1(s, p)
	s.demande("BuyItem", p, "Shovel") -- pelle : 4 700 000 $
	Attendre(1)
	verifie(s.Data.Get(p).Cash == 799999995300000, "v1, jeu : la pelle achetée 4 700 000 $", string.format("%.17g", s.Data.Get(p).Cash))
	s.demande("ClaimDaily", p) -- jour 1 : 5 min de revenu (3 303 × 300 = 990 900 $) et 30 min de tapis (4 096/s × 1 800 = 7 372 800)
	Attendre(1)
	s.demande("PlaceItemAuto", p, "V1-1")
	Attendre(1)
	s.demande("UnplaceItem", p, "V1-4")
	s.demande("SaveSettings", p, 0.25, 0.5, false)
	s.demande("EquipCosmetic", p, "Shine")
	Attendre(1)
	verifie(s.Data.Get(p).Cash == 799999996290900, "v1, jeu : cadeau du jour 990 900 $", string.format("%.17g", s.Data.Get(p).Cash))
end
JEU.apres = {}
JEU.apres.v1 = function(want)
	want.Tools = { Owned = { "Fists", "Wrench", "Crowbar", "Shovel" }, Equipped = "Shovel" }
	-- Cosmetics : EquipCosmetic(Shine) refusé, les auras sont retirées du jeu (L-645) ; elles restent dans le profil
	want.Stats.Speed = 19007372800
	want.Display = { ["1"] = "V1-2", ["2"] = "V1-1" }
	want.Rewards.Daily = { Streak = 1, LastDay = entre(20810, 20811) }
	want.Lifetime.BestIncome = 3306 -- 3 300 + 3 + 3
	want.WeeklyBoard.BestIncome = 3306
	want.Offline.Income = 3303
	want.Settings = libre
	want.Cash = entre(799999996290900 + 3300 * 300, 799999996290900 + 3306 * 312) -- les plaques, encaissées au départ
end
function JEU.nov24(s, p)
	s.demande("ClaimOffline", p) -- 1 900 000 $
	Attendre(1)
	verifie(s.Data.Get(p).Cash == 800000001961700, "nov24, jeu : gains hors ligne 1 900 000 $", string.format("%.17g", s.Data.Get(p).Cash))
	s.demande("EquipTool", p, "Wrench")
	s.demande("PlaceItemAuto", p, "N-5")
	Attendre(1)
	s.demande("UnplaceItem", p, "N-5")
	Attendre(2)
end
JEU.apres.nov24 = function(want)
	want.Tools.Equipped = "Wrench"
	want.Offline.Pending = function(v)
		return v == nil or v == 0
	end
	want.Lifetime.BestIncome = 14557812500000 -- + Légendaire 390 625 × 10⁵ × 1,21 × 4 (40 kg) × 2 = 378 125 000 000
	want.WeeklyBoard.BestIncome = 14557812500000
	want.Cash = entre(800000001961700 + 14179687500000 * 300, 800000001961700 + 14557812500000 * 312)
end
function JEU.prod2012(s, p)
	s.demande("ClaimOffline", p)
	Attendre(1)
	verifie(s.Data.Get(p).Cash == 123457566012, "prod2012, jeu : gains hors ligne 777 000 $", string.format("%.17g", s.Data.Get(p).Cash))
	s.demande("BuyItem", p, "Crowbar") -- 600 000 $ + l'aura fusionnée 400 000 $ (Config/Economy)
	Attendre(1)
	verifie(s.Data.Get(p).Cash == 123456566012, "prod2012, jeu : le pied-de-biche acheté 1 000 000 $", string.format("%.17g", s.Data.Get(p).Cash))
end
JEU.apres.prod2012 = function(want)
	want.Tools.Owned = { "Fists", "Plunger", "FryingPan", "Wrench", "Hammer", "Crowbar" }
	want.Offline.Pending = function(v)
		return v == nil or v == 0
	end
	want.Boosts.Cash = entre(1480, 1505)
	-- Mythique 9 765 625 × 10⁵ × 1,21 × 120 (1 200 kg) × 4 (×4 Cash) × 1,15 (VIP offert) = 652 265 625 000 000 $/s, × 4 (deux boosts ×2)
	want.Cash = entre(2.609e15 * 300, 2.6095e15 * 312)
end

partie("formats", function()
	for _, format in { "v1", "nov24", "prod2012" } do
		local id = neuf()
		local depart = Anciens[format]()
		range(id, depart)
		local s = serveur()
		local p = s.arrive("Ada", id)
		Attendre(5)
		local data = s.Data.Get(p)
		if verifie(data ~= nil, format .. " : chargé") then
			compare(format .. ", 1er chargement", nommer(data, depart.Items), ATTENDU[format])
			local refus = #Refus
			JEU[format](s, p)
			Attendre(300)
			s.part(p)
			Attendre(5)
			verifie(#Refus == refus, format .. " : tout s'enregistre", Refus[#Refus])
			local ecrit = sauve(id)
			local want = Copie(ATTENDU[format])
			JEU.apres[format](want)
			want.Lifetime.PlaySeconds = entre(depart.Lifetime.PlaySeconds + 300, depart.Lifetime.PlaySeconds + 315)
			want.Rewards.Playtime.Seconds = entre(300, 315)
			want.LastLeaveAt, want.LastMoment, want.LastPhase = entre(1798000000, 1798100000), "None", "PostTuto"
			compare(format .. ", après 5 min de jeu", nommer(ecrit, depart.Items), want)
			verifie(enveloppe(id).MetaData.ActiveSession == nil, format .. " : verrou rendu au départ")

			-- Second serveur : aucune conversion refaite, tout pareil.
			local from = 0
			local s2 = serveur()
			local avant = Copie(sauve(id))
			local p2 = s2.arrive("Ada", id)
			verifie(lignes(s2, from, "économie table") + lignes(s2, from, "catalogue d'objets") + lignes(s2, from, "migration v") + lignes(s2, from, "remboursé") == 0, format .. " : 2e chargement, rien n'est converti deux fois")
			Attendre(5)
			local suite = avec(avant, MESURES)
			suite.Offline = { Income = libre, LastSeenAt = libre, IncomeEconomy = avant.Offline.IncomeEconomy, Pending = libre }
			suite.Rewards.Playtime = libre
			suite.Boosts.Cash = entre(avant.Boosts.Cash - 10, avant.Boosts.Cash)
			compare(format .. ", 2e chargement", s2.Data.Get(p2), suite)
			s.arret()
			s2.arret()
		end
	end
	verifie(#Erreurs == 0, "formats : aucune erreur dans les services", Erreurs[1])
end)

------------------------------------------------------------------------------------------------------------------------------------------
-- 2. Le vrai code de la PROD du 20/12 écrit le profil, celui d'aujourd'hui le reprend, puis retour sur un vieux serveur (la mise à
--    jour se déploie serveur par serveur), puis aujourd'hui de nouveau
------------------------------------------------------------------------------------------------------------------------------------------
partie("deploiement", function()
	for _, format in { "v1", "nov24", "prod2012" } do
		local id = neuf()
		range(id, Anciens[format]())
		local avant = nil
		for etape, version in { "20-12", "actuel", "20-12", "actuel" } do
			local s = serveur({ version = version })
			local p = s.arrive("Ada", id)
			Attendre(5)
			local data = s.Data.Get(p)
			local label = `{format}, étape {etape} ({version})`
			if not verifie(data ~= nil, label .. " : chargé") then
				break
			end
			if avant ~= nil then
				-- tout ce qui était écrit est là, à l'identique, sauf ce qui se compte (heure, temps de jeu, revenu montré)
				local want = avec(avant, MESURES)
				want.Offline = { Income = libre, LastSeenAt = libre, Pending = libre, IncomeEconomy = libre }
				if avant.LoadingBreakSeen == nil then
					want.LoadingBreakSeen = false -- L-1004 : ajouté par le code d'aujourd'hui à un profil de la PROD du 20/12
				end
				want.Rewards.Playtime, want.Rewards.Weekly = libre, libre
				want.Boosts.Cash = entre(avant.Boosts.Cash - 10, avant.Boosts.Cash)
				-- records de revenu : ne font que monter (un Commun rapporte 3 $ avec EarlyPrices, 1 $ dans la PROD du 20/12)
				want.Lifetime.BestIncome = entre(avant.Lifetime.BestIncome, math.huge)
				want.WeeklyBoard.BestIncome = entre(avant.WeeklyBoard.BestIncome, math.huge)
				compare(label, data, want)
				local g = data.Offline.Pending or 0
				verifie(g >= (avant.Offline.Pending or 0), label .. " : gains hors ligne en attente gardés")
			else
				verifie(compte(data.Items) >= compte(Anciens[format]().Items), label .. " : objets")
			end
			Attendre(60)
			s.part(p)
			Attendre(5)
			avant = Copie(sauve(id))
			s.arret()
		end
	end
	verifie(#Erreurs == 0, "déploiement : aucune erreur dans les services", Erreurs[1])
end)

------------------------------------------------------------------------------------------------------------------------------------------
-- 3. Contenus : objet retiré, aura retirée, gamepass, inventaire plein, valeurs énormes, champs absents
------------------------------------------------------------------------------------------------------------------------------------------
-- Une visite sur le serveur commun ; rend le profil en jeu (copie à 5 s) et le profil écrit au départ.
local function visite(id, data, seconds, s)
	range(id, data)
	s = s or commun
	local p = s.arrive("J" .. id, id)
	Attendre(5)
	local vu = Copie(s.Data.Get(p))
	Attendre(seconds or 10)
	s.part(p)
	Attendre(5)
	return vu, sauve(id), p
end

partie("contenus", function()
	-- Objet et compétences que ce serveur ne connaît pas (retirés, ou d'une version suivante)
	local data = Anciens.prod2012()
	data.Items["P-9"] = { Id = "Z8_PasEncoreLa", Source = "NPC", At = 1797000009, Zone = 8, Weight = 5, Odds = 12345, Champ = "neuf" }
	data.Display["2"] = "P-9"
	table.insert(data.Tools.Owned, "ArmeDisparue")
	table.insert(data.Cosmetics.Auras, "AuraDisparue")
	table.insert(data.Cosmetics.Trails, "TrainéeDisparue")
	data.ChampFutur = { A = 1 }
	data.Monetization.ChampFutur = { B = 2 }
	local _, ecrit = visite(neuf(), data)
	local item = ecrit.Items["P-9"]
	verifie(item ~= nil and #ecarts(item, data.Items["P-9"]) == 0, "objet hors catalogue : gardé tel quel, champs inconnus compris")
	verifie(ecrit.Display["2"] == nil, "objet hors catalogue : quitte son présentoir, reste possédé")
	verifie(ecrit.Items["P-5"] ~= nil and ecrit.Items["P-5"].Id == "Exclusive_GoldenRocket", "Golden Rocket sorti de la caisse : gardé")
	verifie(ecrit.Tools.Owned[6] == "ArmeDisparue", "arme inconnue : gardée")
	verifie(#ecarts(ecrit.Cosmetics.Auras, { "Shine", "Tornado", "AuraDisparue" }) == 0, "auras retirées du jeu : gardées dans le profil")
	verifie(#ecarts(ecrit.Cosmetics.Trails, { "Dust", "Comet", "TrainéeDisparue" }) == 0, "traînées : gardées")
	verifie(#ecarts(ecrit.ChampFutur, { A = 1 }) == 0 and #ecarts(ecrit.Monetization.ChampFutur, { B = 2 }) == 0, "champs d'une version suivante : gardés")
	verifie(#ecarts(ecrit.PotionStock, { Speed = 2, Money = 1 }) == 0, "potions coupées : stock gardé")

	-- Gamepasses : Roblox répond, ne répond pas, répond non
	local PASS = { DoubleCash = 2098559046, ExtraStands = 2099033063 }
	local id = neuf()
	local vu = visite(id, Anciens.prod2012())
	verifie(vu.Monetization.Passes.ExtraStands == true and vu.Monetization.Passes.CashTier4 == true, "gamepass, Roblox en panne : la dernière réponse connue reste")
	verifie(vu.Display["21"] == "P-4", "gamepass, Roblox en panne : l'objet du présentoir bonus reste exposé")
	if not DEV then -- en DEV les Ids sont ceux du DEV
		id = neuf()
		local s = serveur({ passes = { [id] = { [PASS.DoubleCash] = true, [PASS.ExtraStands] = true } } })
		local d = Anciens.v1()
		local _, ecritPass = visite(id, d, 10, s)
		verifie(ecritPass.Monetization.Passes.DoubleCash == true and ecritPass.Monetization.Passes.ExtraStands == true, "gamepass acheté, vieux profil sans Monetization : retrouvé auprès de Roblox")
		verifie(ecritPass.Offline.Income == 6606, "gamepass retrouvé : le ×2 Cash joue (3 303 × 2)", tostring(ecritPass.Offline.Income))
		id = neuf()
		s.opts.passes[id] = {}
		local _, sans = visite(id, Anciens.prod2012(), 10, s)
		verifie(sans.Monetization.GiftedPasses.VIP == true, "gamepass offert par un joueur (Roblox dit non) : gardé")
		s.arret()
	end

	-- Inventaire plein : 400 objets, bien au-delà de la réserve
	data = Anciens.prod2012()
	data.Reserve = {}
	for i = 1, 400 do
		data.Items["PLEIN-" .. i] = { Id = "Z1_ChocolatDeDubai", Source = "NPC", At = 1797000000 + i, Zone = 1, Weight = 5 }
	end
	vu, ecrit = visite(neuf(), data)
	verifie(compte(vu.Items) == 407 and compte(ecrit.Items) == 407, "inventaire plein : 407 objets avant, 407 après", `{compte(vu.Items)} puis {compte(ecrit.Items)}`)

	-- Valeurs énormes
	for name, cash in { ["1e300 $"] = 1e300, ["9e15 $"] = 9007199254740991, ["un centime de trop"] = 100.5 } do
		data = Anciens.prod2012()
		data.Cash, data.Stats.Speed, data.Display = cash, 1e250, {}
		vu, ecrit = visite(neuf(), data)
		verifie(ecrit.Cash == cash and ecrit.Stats.Speed == 1e250, name .. ", table 2 : inchangé", tostring(ecrit.Cash))
		data = Anciens.nov24()
		data.Cash, data.Stats.Speed, data.Display, data.SkillTree = cash, 1e250, {}, nil
		local refus = #Refus
		vu, ecrit = visite(neuf(), data)
		verifie(ecrit.Cash >= cash and ecrit.Cash < math.huge and ecrit.Stats.Speed >= 1e250 and ecrit.Stats.Speed < math.huge, name .. ", table 1 → 2 : converti sans infini", `{ecrit.Cash} $, {ecrit.Stats.Speed} de vitesse`)
		verifie(#Refus == refus, name .. " : enregistré", Refus[#Refus])
	end

	-- Chaque champ absent, un par un : il revient à sa valeur de départ et les autres ne bougent pas
	local depart = Anciens.prod2012()
	depart.Lifetime.PlaySeconds = entre(40000, 40010)
	for champ in depart do
		if champ ~= "Version" and champ ~= "ItemCatalog" and champ ~= "ShopLayout" and champ ~= "Economy" and champ ~= "EconomyWeightV2" then
			data = Anciens.prod2012()
			data[champ] = nil
			local erreurs = #Erreurs
			vu, ecrit = visite(neuf(), data, 1)
			local pertes = {}
			for autre, valeur in depart do
				if autre ~= champ and type(valeur) == "table" and autre ~= "Rewards" and autre ~= "Hotbar" and autre ~= "FirstHeists" and autre ~= "Boosts" and autre ~= "Offline" then
					if champ == "Items" and (autre == "Display" or autre == "Reserve" or autre == "Vault") then
						continue -- renvoient à des objets qui n'existent plus
					end
					if (champ == "Display" or champ == "Vault") and autre == "Reserve" then
						continue -- l'objet descendu passe en réserve
					end
					if (champ == "Monetization" or champ == "Upgrades") and (autre == "Display" or autre == "Reserve") then
						continue -- présentoirs refermés (gamepass ou niveau inconnus) : l'objet passe en réserve, il reste possédé
					end
					if champ == "Lifetime" and autre == "WeeklyBoard" then
						continue -- vols de la semaine recomptés depuis 0
					end
					for _, e in ecarts(ecrit[autre], valeur, autre) do
						table.insert(pertes, e)
					end
				elseif autre ~= champ and (autre == "Diamonds" or autre == "TitleOG" or autre == "Title" or autre == "GroupGift") and ecrit[autre] ~= valeur then
					table.insert(pertes, autre)
				end
			end
			if champ ~= "Cash" and ecrit.Cash < depart.Cash then
				table.insert(pertes, "Cash")
			end
			verifie(#pertes == 0 and #Erreurs == erreurs, `champ absent {champ} : le reste est intact`, table.concat(pertes, " ; ") .. " " .. tostring(Erreurs[erreurs + 1]))
		end
	end
end)

------------------------------------------------------------------------------------------------------------------------------------------
-- 4. Champ de mauvais type : rien n'est effacé autour, le profil s'enregistre, le verrou est rendu
------------------------------------------------------------------------------------------------------------------------------------------
-- Défauts connus, prouvés ici et décrits dans agents-rapport/sauvegarde-2212.md : le banc les vérifie tels qu'ils sont. Corrigés, la
-- ligne DEFAUT rougit : passer alors sa valeur à false.
DEFAUTS = { LifetimeVerrou = true, EnveloppeAbimee = true }
partie("types", function()
	local depart = Anciens.prod2012()
	local FAUX = { texte = "abc", nombre = 7, vide = {} }
	for champ, valeur in depart do
		for nom, faux in FAUX do
			if type(faux) == type(valeur) and not (type(faux) == "table" and next(valeur) == nil) then
				continue -- même type : c'est la partie 3
			elseif champ == "Version" or champ == "ItemCatalog" or champ == "Economy" or champ == "ShopLayout" then
				continue -- jamais écrits autrement que par DataService ; voir le rapport
			end
			local data = Anciens.prod2012()
			data[champ] = Copie(faux)
			local id = neuf()
			local refus = #Refus
			local p = nil
			range(id, data)
			p = commun.arrive("J" .. id, id)
			local charge = commun.Data.IsLoaded(p)
			Attendre(4)
			commun.part(p)
			Attendre(4)
			local ecrit = sauve(id)
			local pertes = {}
			if not charge then
				table.insert(pertes, "pas chargé : " .. tostring(p.kicked))
			end
			if #Refus > refus then
				table.insert(pertes, "refusé par le magasin : " .. Refus[#Refus])
			end
			for uid, entry in depart.Items do
				if champ ~= "Items" and #ecarts(ecrit.Items[uid], entry) > 0 then
					table.insert(pertes, "objet " .. uid)
				end
			end
			for _, autre in { "Purchases", "PendingGrants", "HeldReceipts", "Monetization", "Tools", "Cosmetics", "Index", "SkillTree", "PotionStock", "Codes", "Vault", "Upgrades", "LikedShops" } do
				if autre ~= champ then
					for _, e in ecarts(ecrit[autre], depart[autre], autre) do
						table.insert(pertes, e)
					end
				end
			end
			for _, autre in { "Diamonds", "TitleOG", "GroupGift", "BestHeistZone" } do
				if autre ~= champ and ecrit[autre] ~= depart[autre] then
					table.insert(pertes, autre)
				end
			end
			if champ ~= "Cash" and ecrit.Cash < depart.Cash then
				table.insert(pertes, "Cash")
			end
			local rendu = enveloppe(id).MetaData.ActiveSession == nil
			if champ == "Lifetime" and nom ~= "vide" then
				verifie(rendu ~= DEFAUTS.LifetimeVerrou, `DEFAUT 1, Lifetime = {nom} : verrou gardé au départ`)
				local s2 = serveur()
				local from = Monde.NOW
				local p2 = s2.arrive("J" .. id, id)
				verifie(s2.Data.IsLoaded(p2) and #ecarts(sauve(id).Items, depart.Items) == 0, `DEFAUT 1, Lifetime = {nom} : le joueur recharge quand même ailleurs, objets intacts`, `{Monde.NOW - from} s`)
				s2.arret()
			elseif not rendu then
				table.insert(pertes, "verrou gardé")
			end
			verifie(#pertes == 0, `mauvais type, {champ} = {nom} : le reste est intact`, table.concat(pertes, " ; "))
		end
	end
	table.clear(Erreurs) -- erreurs de services sur un champ abîmé : attendues ici, listées dans le rapport
end)

------------------------------------------------------------------------------------------------------------------------------------------
-- 5. Pannes : le profil vide n'écrase jamais le vrai, deux serveurs, arrêts, plantages
------------------------------------------------------------------------------------------------------------------------------------------
-- Toutes les écritures de cette clé depuis `from` portent le vrai profil (ses objets, au moins cet argent).
local function jamaisVide(label, id, from, objets, cash)
	local n, bad = 0, nil
	for i = from + 1, #Ecrits do
		local e = Ecrits[i]
		if e.store == STORE and e.key == "Player_" .. id then
			n += 1
			local d = type(e.value) == "table" and e.value.Data
			if type(d) ~= "table" or compte(d.Items) < objets or d.Cash < cash then
				bad = bad or `écriture {n} à {string.format("%.1f", e.at)} s : {if type(d) == "table" then `{compte(d.Items)} objet(s), {d.Cash} $` else "pas de profil"}`
			end
		end
	end
	verifie(bad == nil, label .. " : aucune écriture vide", bad)
	return n
end
local function panne(id, sorte, combien)
	local left = combien or math.huge
	Panne = function(name, key)
		if name == STORE and key == "Player_" .. id and left > 0 then
			left -= 1
			return sorte
		end
		return nil
	end
end

partie("pannes", function()
	-- Magasin en panne au chargement, 90 s, puis il revient
	for _, sorte in { "avant", "apres" } do
		local id, from = neuf(), #Ecrits
		range(id, Anciens.prod2012())
		panne(id, sorte)
		local s = serveur()
		local p = s.arrive("Ada", id, true)
		Attendre(90)
		verifie(s.Data.Get(p) == nil, `panne au chargement ({sorte}) : aucun profil donné au jeu`)
		Panne = nil
		verifie(Jusqua(function()
			return s.Data.IsLoaded(p)
		end, 200), `panne au chargement ({sorte}) : chargé quand le magasin revient`, tostring(p.kicked))
		local d = s.Data.Get(p)
		verifie(d ~= nil and d.Cash == 123456789012 and compte(d.Items) == 7, `panne au chargement ({sorte}) : le vrai profil`)
		s.part(p)
		Attendre(5)
		jamaisVide(`panne au chargement ({sorte})`, id, from, 7, 123456789012)
		s.arret()
	end
	-- … et le joueur part pendant la panne, puis le serveur s'arrête pendant la panne
	for _, fin in { "départ", "arrêt" } do
		local id, from = neuf(), #Ecrits
		range(id, Anciens.prod2012())
		panne(id, "avant")
		local s = serveur()
		local p = s.arrive("Ada", id, true)
		Attendre(30)
		if fin == "départ" then
			s.part(p)
		else
			s.arret()
		end
		Attendre(20)
		Panne = nil
		Attendre(60)
		jamaisVide(`{fin} pendant la panne`, id, from, 7, 123456789012)
		verifie(#ecarts(sauve(id), Anciens.prod2012()) == 0, `{fin} pendant la panne : la sauvegarde n'a pas bougé`)
		s.arret()
	end
	-- Panne pendant la partie : la sauvegarde rate, réessaie, passe
	do
		local id, from = neuf(), #Ecrits
		range(id, Anciens.prod2012())
		local s = serveur()
		local p = s.arrive("Ada", id)
		Attendre(5)
		s.demande("BuyItem", p, "Crowbar") -- 1 000 000 $
		Attendre(1)
		panne(id, "avant", 3)
		s.part(p)
		Attendre(60)
		Panne = nil
		local d = sauve(id)
		verifie(table.find(d.Tools.Owned, "Crowbar") ~= nil and enveloppe(id).MetaData.ActiveSession == nil, "départ, 3 écritures ratées : la 4e passe, l'achat est là")
		jamaisVide("départ, 3 écritures ratées", id, from, 7, 123455789012)
		s.arret()
	end

	-- Deux serveurs en même temps : avec la messagerie, sans la messagerie, et un premier serveur planté
	for _, cas in { "messagerie", "sans messagerie", "serveur planté" } do
		local id, from = neuf(), #Ecrits
		range(id, Anciens.prod2012())
		local a, b = serveur(), serveur()
		local pa = a.arrive("Ada", id)
		Attendre(5)
		a.demande("BuyItem", pa, "Crowbar") -- 1 000 000 $ : l'argent du premier serveur
		Attendre(1)
		local solde = a.Data.Get(pa).Cash
		verifie(solde == 123455789012, cas .. " : achat sur le premier serveur", tostring(solde))
		if cas == "serveur planté" then
			a.Data.SaveAsync(pa, libre)
			a.plante()
		end
		MessagesPerdus = cas ~= "messagerie"
		local debut = Monde.NOW
		local pb = b.arrive("Ada", id, true)
		local ensemble = false
		verifie(Jusqua(function()
			if not a.dead and a.Data.Get(pa) ~= nil and b.Data.Get(pb) ~= nil then
				ensemble = true
			end
			return b.Data.IsLoaded(pb)
		end, 400), cas .. " : le second serveur charge", tostring(pb.kicked))
		local attente = Monde.NOW - debut
		verifie(attente <= (if cas == "messagerie" then 10 else 60), cas .. " : attente bornée", string.format("%.1f s", attente))
		local d = b.Data.Get(pb)
		if cas ~= "messagerie" then
			-- volé sans prévenir : le premier serveur apprend la perte à sa prochaine écriture, qui n'écrase rien
			if not a.dead then
				a.demande("BuyItem", pa, "FryingPan")
			end
			b.demande("BuyItem", pb, "Machete") -- 2 700 $
			Attendre(330)
		else
			verifie(d ~= nil and table.find(d.Tools.Owned, "Crowbar") ~= nil, cas .. " : le second serveur a l'achat du premier")
			verifie(not ensemble, cas .. " : jamais le même profil ouvert aux deux endroits")
			b.demande("BuyItem", pb, "Machete")
			Attendre(2)
		end
		verifie(a.dead or (a.Data.Get(pa) == nil and pa.kicked ~= nil), cas .. " : le premier serveur a lâché le joueur", tostring(pa.kicked))
		b.part(pb)
		Attendre(5)
		d = sauve(id)
		verifie(table.find(d.Tools.Owned, "Machete") ~= nil and compte(d.Items) == 7, cas .. " : la fin est celle du second serveur, objets une seule fois")
		verifie(enveloppe(id).MetaData.ActiveSession == nil, cas .. " : verrou rendu")
		if cas == "sans messagerie" then
			-- le second serveur repart de la dernière sauvegarde (5 min au plus) : l'arme et ses 1 000 000 $ reviennent ensemble
			verifie(table.find(d.Tools.Owned, "Crowbar") == nil and d.Cash >= 123456786312, cas .. " : achat pas encore écrit, l'argent est rendu avec", tostring(d.Cash)) -- 123 456 789 012 - 2 700
		end
		jamaisVide(cas, id, from, 7, 100000000000)
		MessagesPerdus = false
		a.arret()
		b.arret()
	end

	-- Arrêt du serveur plein pendant la sauvegarde : magasin lent, deux écritures ratées par joueur
	do
		local s = serveur()
		local ids, players = {}, {}
		for i = 1, 6 do
			ids[i] = neuf()
			range(ids[i], Anciens.v1())
			players[i] = s.arrive("A" .. i, ids[i])
		end
		Attendre(5)
		for i = 1, 6 do
			s.demande("BuyItem", players[i], "Shovel")
		end
		Attendre(60)
		local rate = {}
		Lent = 1.5
		Panne = function(name, key)
			if name == STORE and (rate[key] or 0) < 2 then
				rate[key] = (rate[key] or 0) + 1
				return "avant"
			end
			return nil
		end
		local seconds, fini = s.arret()
		Panne, Lent = nil, 0.1
		verifie(fini, "arrêt, magasin lent et 2 ratés par joueur : fini avant la coupure de 30 s", string.format("%.1f s", seconds))
		local bons = 0
		for i = 1, 6 do
			local d = sauve(ids[i])
			-- 8 × 10¹⁴ − 4,7 M + au moins 60 s à 3 303 $/s, plaques encaissées
			if d.Version == 8 and table.find(d.Tools.Owned, "Shovel") and d.Cash >= 799999995300000 + 3303 * 60 and compte(d.Items) == 7 and enveloppe(ids[i]).MetaData.ActiveSession == nil then
				bons += 1
			end
		end
		verifie(bons == 6, "arrêt : les 6 joueurs enregistrés, argent des plaques compris", bons .. " sur 6")
	end
	-- Serveur qui plante en pleine partie : on ne perd que ce qui suit la dernière sauvegarde automatique (300 s)
	do
		local id = neuf()
		range(id, Anciens.v1())
		local s = serveur()
		local p = s.arrive("Ada", id)
		Attendre(700)
		local jeu = s.Data.Get(p)
		verifie(jeu ~= nil, "plantage en pleine partie : en jeu")
		s.plante()
		local age = Monde.START + Monde.NOW - enveloppe(id).MetaData.LastUpdate
		verifie(age <= 310 and compte(sauve(id).Items) == 7, "plantage en pleine partie : sauvegarde de moins de 5 min", string.format("%.0f s", age))
	end
	-- Coupure nette au milieu de l'écriture : avant qu'elle parte, puis juste après
	for _, moment in { "avant", "après" } do
		local id, from = neuf(), #Ecrits
		range(id, Anciens.v1())
		local s = serveur()
		local p = s.arrive("Ada", id)
		Attendre(5)
		s.demande("BuyItem", p, "Shovel")
		Attendre(1)
		Lent = 1
		s.part(p)
		Attendre(if moment == "avant" then 0.5 else 1.5)
		s.plante()
		Lent = 0.1
		Attendre(5)
		local avait = table.find(sauve(id).Tools.Owned, "Shovel") ~= nil
		verifie(avait == (moment == "après"), `coupure {moment} l'écriture : le magasin a {if moment == "avant" then "l'ancienne" else "la nouvelle"} sauvegarde entière`)
		local s2 = serveur()
		local p2 = s2.arrive("Ada", id)
		local d = s2.Data.Get(p2)
		verifie(d ~= nil and compte(d.Items) == 7 and d.Economy == 2 and d.Cash >= 799999995300000 and d.Cash <= 800000000000000 + 3303 * 20, `coupure {moment} l'écriture : le joueur revient, converti une seule fois`, d and tostring(d.Cash) or tostring(p2.kicked))
		verifie(compte(d and d.Boxes) == 0, `coupure {moment} l'écriture : ses 2 colis donnés une seule fois`)
		jamaisVide(`coupure {moment} l'écriture`, id, from, 5, 9900000)
		s2.arret()
	end

	-- Profil écrit par une version suivante du jeu : refusé, jamais touché
	do
		local id = neuf()
		local data = Anciens.prod2012()
		data.Version = 9
		range(id, data)
		local p = commun.arrive("Ada", id)
		Attendre(5)
		verifie(p.kicked ~= nil and #ecarts(sauve(id), data) == 0, "profil d'une version suivante : joueur renvoyé, profil intact", tostring(p.kicked))
	end
	-- Enveloppe abîmée (MetaData absent) : ProfileStore pose un profil neuf par-dessus
	do
		local id = neuf()
		range(id, Anciens.prod2012())
		enveloppe(id).MetaData = nil
		local p = commun.arrive("Ada", id)
		Attendre(5)
		commun.part(p)
		Attendre(5)
		local efface = compte(sauve(id).Items) == 0
		verifie(efface == DEFAUTS.EnveloppeAbimee, "DEFAUT 2, enveloppe sans MetaData : remplacée par un profil neuf")
	end
	verifie(#Erreurs == 0, "pannes : aucune erreur dans les services", Erreurs[1])
end)

------------------------------------------------------------------------------------------------------------------------------------------
-- 6. Achats Robux : reçu déjà traité, don à refaire (PendingGrants), plantage au milieu : payé = donné, une fois
------------------------------------------------------------------------------------------------------------------------------------------
local CASH10, HAMMER = 3735788763, 3743227210 -- PROD : 10 min de revenu ; arme Hammer
local GAIN = 1981800 -- vieux profil v1 : 3 303 $/s × 600 s
-- Roblox livre un reçu ; rend une boîte dont .decision arrive plus tard.
local function recu(s, id, product, purchase)
	local box = {}
	s.task.spawn(function()
		box.decision = s.Marketplace.ProcessReceipt({ PlayerId = id, ProductId = product, PurchaseId = purchase, CurrencySpent = 29, PlaceIdWherePurchased = 1, CurrencyType = EnumFauxRobux }).Name
	end)
	return box
end
local function decide(box, seconds)
	Jusqua(function()
		return box.decision ~= nil
	end, seconds or 60)
	return box.decision
end
partie("recus", function()
	if DEV then
		return -- les Ids du DEV sont autres, et le code est le même
	end
	-- Reçus déjà traités, notés par les anciens formats
	for format, purchase in { v1 = "RECU-V1", nov24 = "RECU-A1", prod2012 = "RECU-P2" } do
		local id = neuf()
		local data = Anciens[format]()
		data.Display = {}
		range(id, data)
		local p = commun.arrive("J" .. id, id)
		Attendre(5)
		local avant = commun.Data.Get(p).Cash
		verifie(decide(recu(commun, id, CASH10, purchase)) == "PurchaseGranted" and commun.Data.Get(p).Cash == avant, `reçu déjà traité ({format}) : accepté, rien donné deux fois`)
		commun.part(p)
		Attendre(3)
	end
	-- Reçu neuf : une fois, même rappelé, même deux appels ensemble, même sur un autre serveur
	do
		local id = neuf()
		range(id, Anciens.v1())
		local s = serveur()
		local p = s.arrive("Ada", id)
		Attendre(5)
		local a, b = recu(s, id, CASH10, "NEUF-1"), recu(s, id, CASH10, "NEUF-1")
		verifie(decide(a) == "PurchaseGranted" and decide(b) == "PurchaseGranted", "reçu neuf, deux appels ensemble : acceptés")
		verifie(s.Data.Get(p).Cash == 800000000000000 + GAIN, "reçu neuf : 10 min de revenu, une seule fois", string.format("%.17g", s.Data.Get(p).Cash))
		verifie(sauve(id).Purchases["NEUF-1"] ~= nil and sauve(id).Cash == 800000000000000 + GAIN, "reçu neuf : don et reçu écrits ensemble avant la réponse")
		s.plante()
		local s2 = serveur()
		local p2 = s2.arrive("Ada", id)
		Attendre(2)
		local avant = s2.Data.Get(p2).Cash
		verifie(decide(recu(s2, id, CASH10, "NEUF-1")) == "PurchaseGranted" and s2.Data.Get(p2).Cash == avant and avant == 800000000000000 + GAIN, "serveur planté après l'écriture, reçu rappelé ailleurs : rien donné deux fois", tostring(avant))
		s2.arret()
	end
	-- Planté avant l'écriture : rien de noté, Roblox rappelle, le don arrive
	do
		local id = neuf()
		range(id, Anciens.v1())
		local s = serveur()
		s.arrive("Ada", id)
		Attendre(5)
		Lent = 2
		local box = recu(s, id, HAMMER, "NEUF-2")
		Attendre(1)
		s.plante()
		Lent = 0.1
		Attendre(5)
		verifie(box.decision == nil and sauve(id).Purchases["NEUF-2"] == nil, "serveur planté avant l'écriture : reçu ni noté ni accepté")
		local s2 = serveur()
		local p2 = s2.arrive("Ada", id)
		Attendre(5)
		verifie(decide(recu(s2, id, HAMMER, "NEUF-2")) == "PurchaseGranted" and table.find(sauve(id).Tools.Owned, "Hammer") ~= nil, "reçu rappelé sur un autre serveur : l'arme payée est là, enregistrée")
		s2.part(p2)
		s2.arret()
	end
	-- Magasin en panne au moment de l'achat
	do
		local id = neuf()
		range(id, Anciens.v1())
		local s = serveur()
		local p = s.arrive("Ada", id)
		Attendre(5)
		panne(id, "avant")
		local box = recu(s, id, CASH10, "NEUF-3")
		Attendre(40)
		verifie(box.decision ~= "PurchaseGranted", "magasin en panne : reçu jamais accepté sans être écrit", tostring(box.decision))
		Panne = nil
		decide(box, 200)
		if box.decision ~= "PurchaseGranted" then
			box = recu(s, id, CASH10, "NEUF-3")
			decide(box, 200)
		end
		verifie(box.decision == "PurchaseGranted" and sauve(id).Purchases["NEUF-3"] ~= nil and s.Data.Get(p).Cash == 800000000000000 + GAIN, "magasin revenu : accepté, donné une fois", `{tostring(box.decision)}, {s.Data.Get(p).Cash}`)
		s.arret()
	end
	-- Dons à refaire : donnés une fois au retour, gardés s'ils ne peuvent pas l'être
	do
		local id = neuf()
		local data = Anciens.v1()
		data.PendingGrants = {
			["DETTE-1"] = { ProductId = CASH10, Key = "Cash10", At = 1797000000, Tries = 1 },
			["DETTE-2"] = { ProductId = HAMMER, Key = "WeaponHammer", At = 1797000001, Tries = 4 },
			["DETTE-3"] = { ProductId = CASH10, Key = "Cash10", At = 1797000002, Tries = 5 }, -- plafond d'essais : à la main
			["DETTE-4"] = { ProductId = 999, Key = "ProduitDisparu", At = 1797000003, Tries = 1 },
			["DETTE-5"] = "illisible",
		}
		for i = 1, 5 do
			data.Purchases["DETTE-" .. i] = 1797000000 + i
		end
		range(id, data)
		-- premier serveur : il donne, puis plante avant toute écriture
		local s = serveur()
		local p = s.arrive("Ada", id)
		Jusqua(function()
			local d = s.Data.Get(p)
			return d ~= nil and d.PendingGrants["DETTE-1"] == nil
		end, 30)
		verifie(s.Data.Get(p).Cash == 800000000000000 + GAIN, "don à refaire : donné au retour du joueur", string.format("%.17g", s.Data.Get(p).Cash))
		s.plante()
		verifie(sauve(id).PendingGrants["DETTE-1"] ~= nil, "don à refaire, serveur planté avant l'écriture : la dette est toujours là")
		local s2 = serveur()
		local p2 = s2.arrive("Ada", id)
		Attendre(30)
		local d = s2.Data.Get(p2)
		verifie(d.Cash == 800000000000000 + GAIN, "don à refaire : une seule fois après le plantage", string.format("%.17g", d.Cash))
		verifie(table.find(d.Tools.Owned, "Hammer") ~= nil and d.PendingGrants["DETTE-2"] == nil, "don à refaire : l'arme payée")
		verifie(compte(d.PendingGrants) == 3 and d.PendingGrants["DETTE-3"].Tries == 5 and d.PendingGrants["DETTE-4"].Tries == 1 and d.PendingGrants["DETTE-5"] == "illisible", "don impossible, au plafond ou illisible : la dette reste écrite")
		Attendre(130) -- deux passages de plus
		verifie(s2.Data.Get(p2).Cash == 800000000000000 + GAIN, "don à refaire : pas redonné aux passages suivants")
		verifie(decide(recu(s2, id, CASH10, "DETTE-1")) == "PurchaseGranted" and s2.Data.Get(p2).Cash == 800000000000000 + GAIN, "reçu d'une dette réglée, rappelé : rien donné deux fois")
		s2.display = nil
		s2.part(p2)
		Attendre(5)
		local ecrit = sauve(id)
		verifie(ecrit.PendingGrants["DETTE-1"] == nil and compte(ecrit.PendingGrants) == 3 and compte(ecrit.Purchases) == 6, "dettes : état écrit au départ")
		s2.arret()
	end
	-- 500 reçus gardés : le 501e chasse le plus ancien, jamais lui-même
	do
		local id = neuf()
		local data = Anciens.v1()
		data.Version, data.Purchases, data.Boxes = 8, {}, {}
		for i = 1, 500 do
			data.Purchases["H-" .. i] = 1790000000 + i
		end
		range(id, data)
		local p = commun.arrive("J" .. id, id)
		Attendre(5)
		verifie(decide(recu(commun, id, HAMMER, "NEUF-501")) == "PurchaseGranted", "501e reçu : accepté")
		local list = sauve(id).Purchases
		verifie(compte(list) == 500 and list["NEUF-501"] ~= nil and list["H-1"] == nil and list["H-2"] ~= nil, "501e reçu : seul le plus ancien part")
		commun.part(p)
	end
	verifie(#Erreurs == 0, "reçus : aucune erreur dans les services", Erreurs[1])
end)

print(string.format("%d vérification(s), %d échec(s)", total, echecs))

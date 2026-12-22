-- Banc crochetarbre, partie « règle » (L-941, Cantin 16/12, lot L ; Features.LockpickSkill / LockpickSkillDev) : le
-- crochetage de l'ouverture se débloque et s'améliore dans l'arbre, à la place de la tuile Box Luck. Faux arbre du banc
-- crochetage (prelude.luau) + Config/SkillTree, PvP, Balance, Offline, Shared/OpenLuck, SkillTreeReadable ; vrai
-- server/Services/Reveal/OpenPick avec un faux Net, une horloge du banc et de faux joueurs (attribut Skill_BoxLuck).
-- ARBRE_MODE (posé par run.sh) : « on » (jeu DEV, fichier tel quel : allumé), « prodon » (jeu hors DEV, fichier :
-- allumé), « prod » (jeu hors DEV, LockpickSkill = false : éteint), « off » (jeu DEV, les deux à false : éteint), « sanspick » (relecture du chef : copie où
-- LockpickOnOpenDev = false, jeu DEV : tuile « Lock Pick » mais crochetage de l'ouverture coupé, donc Box Luck s'applique
-- comme avant, ×1,1 à ×1,5, et aucune série). Éteint = Box Luck et crochetage exactement comme avant.
-- Attentes en littéraux (zones de Cantin du 16/12 ; prix de la table 1 avec l'adoucissement de L-801, calculés à la main :
-- 50 000 / 4 = 12 500 → 13 000 ; 450 000 / 2 = 225 000 → 230 000 ; facteurs de Box Luck ×1,1 à ×1,5).
--   F interrupteurs ; T tuile (nom, description, prix, icône, textes) ; R textes lisibles ; L bonus de chance (SkillFactor) ;
--   W largeurs par niveau ; Z demi-zones jouées par la règle ; S serveur (OpenPick : niveau lu côté serveur, Allowed,
--   demi-zones envoyées, profil jamais écrit).

local MODE = ARBRE_MODE
local ON = MODE == "on" or MODE == "prodon" or MODE == "sanspick" -- tuile Lock Pick (LockpickSkill en vigueur)
local PICK = MODE ~= "sanspick" -- crochetage de l'ouverture en vigueur (LockpickOnOpen / …Dev)
LOADED["Config/ProductIds"].IsDev = MODE ~= "prod" and MODE ~= "prodon"
for _, name in { "SkillTree", "PvP", "Balance", "Offline" } do
	node(name, ConfigFolder, "Config/" .. name)
end
for _, name in { "OpenLuck", "SkillTreeReadable" } do
	node(name, Shared, name)
end

local Features = load("Config/Features")
local Config = load("Config/Lockpick")
local Rule = load("Lockpick")
local SkillTree = load("Config/SkillTree")
local OpenLuck = load("OpenLuck")
local Readable = load("SkillTreeReadable")
local OPEN = Config.OnOpen

local function list(t: any): string
	if type(t) ~= "table" then
		return tostring(t)
	end
	local out = {}
	for _, v in t do
		table.insert(out, tostring(v))
	end
	return table.concat(out, ",")
end

-- F. Interrupteurs ------------------------------------------------------------------------------------------------------
-- 22/12 : LockpickSkill et LockpickOnOpen valent true partout depuis l'alignement PROD = DEV (Cantin 17/12, f0cd3ef2) ;
-- passes prod et off : LockpickSkill remis à false sur la copie ; sanspick : LockpickOnOpen et …Dev remis à false.
check(Features.LockpickSkill == ON, `F1 LockpickSkill = {ON} (fichier : allumé partout, Cantin 17/12)`)
if MODE == "off" then
	check(Features.LockpickSkillDev == false, "F2 copie coupée : LockpickSkillDev = false")
else
	check(Features.LockpickSkillDev == true, "F2 LockpickSkillDev : allumé dans le jeu DEV")
end
check(Features.LockpickOnOpen == PICK and Features.LockpickOnOpenDev == PICK and Features.SkillBoxLuck == true and Features.SkillBoxLuckDev == true,
	`F3 LockpickOnOpen ({PICK} / Dev {PICK}) et SkillBoxLuck (true / Dev true)`)
check((SkillTree.LockpickSkill == true) == ON, `F4 SkillTree.LockpickSkill = {tostring(SkillTree.LockpickSkill)} ({MODE})`)
if not ON then
	check(SkillTree.LockpickSkill == nil, "F5 coupé : SkillTree.LockpickSkill absent (module d'avant)")
end

-- T. Tuile -----------------------------------------------------------------------------------------------------------
local tile = SkillTree.ById.BoxLuck
check(tile ~= nil and tile.Id == "BoxLuck" and tile.Tile == "Tile_BoxLuck" and tile.MaxLevel == 5 and tile.Coded == 5,
	"T1 même nœud : Id BoxLuck, tuile Tile_BoxLuck (contrat inchangé), 5 niveaux achetables")
check(list(tile.Prices) == "6000,13000,230000,4000000,35000000", `T2 mêmes prix que Box Luck (lu {list(tile.Prices)})`)
check(tile.Icon == "rbxassetid://136054647571033", "T3 icône : celle de Box Luck (ICON_SKILL_Lockpick pas encore posée)")
check(tile.Category == "Money", "T4 liste UI_Upgrades : onglet Money, comme Box Luck")
if ON then
	check(tile.DisplayName == "Luck Pick" and tile.Stat == "Luck pick", `T5 nom « Luck Pick » (Cantin 17/12) (lu « {tile.DisplayName} »)`)
	check(tile.Description == "Unlocks lock picking when you open a box: hit the green zones for more luck. Wider zones each level.",
		`T6 description (lu « {tile.Description} »)`)
	check(list(tile.Effects) == "1.1,1.2,1.3,1.4,1.5", `T7 Effects de Box Luck gardés (×1,1 à ×1,5, pour LockpickOnOpen coupé ; lu {list(tile.Effects)})`)
	-- Cantin 17/12 : textes sans chiffres (avant : off, zone 25° … zone 46°).
	check(tile.Labels[0] == "Locked" and tile.Labels[1] == "Unlocked" and tile.Labels[2] == "Bigger zone" and tile.Labels[3] == "Even bigger zone"
		and tile.Labels[4] == "Huge zone" and tile.Labels[5] == "Max zone", `T8 textes : Locked, Unlocked, Bigger zone … Max zone (lu {tile.Labels[1]} … {tile.Labels[5]})`)
	check(tile.BonusKind == "Label" and tile.Bonus ~= nil and tile.Bonus[0] == "off" and tile.Bonus[1] == "Unlocked" and tile.Bonus[5] == "Max zone",
		"T9 bonus de la tuile : « off » (niveau 0, texte commun), « Unlocked » … « Max zone »")
else
	check(tile.DisplayName == "Box Luck" and tile.Stat == "Box luck", `T5 coupé : nom « Box Luck » (lu « {tile.DisplayName} »)`)
	check(tile.Description == "Boxes you open give rarer items more often.", "T6 coupé : description de Box Luck")
	check(list(tile.Effects) == "1.1,1.2,1.3,1.4,1.5", `T7 coupé : facteurs ×1,1 à ×1,5 (lu {list(tile.Effects)})`)
	check(tile.Labels[0] == "×1" and tile.Labels[5] == "×1.5", "T8 coupé : textes ×1 … ×1.5")
	check(tile.BonusKind == "Factor" and tile.Bonus ~= nil and tile.Bonus[0] == "×1 luck" and tile.Bonus[3] == "×1.3 luck", "T9 coupé : bonus « ×1.3 luck »")
end

-- R. Textes lisibles (ancien arbre, SkillTreeReadable) -----------------------------------------------------------------
if ON then
	local panel = Readable.Panel(tile, 1)
	check(Readable.Kind(tile) == "Label" and Readable.Tile(tile, 0) == "Off" and Readable.Tile(tile, 1) == "Unlocked" and Readable.Tile(tile, 5) == "Max zone",
		`R1 tuile lisible : Off, Unlocked, Max zone (lu {Readable.Tile(tile, 1)})`)
	check(panel.Total == "Unlocked" and panel.Next == "Bigger zone", `R2 panneau : Unlocked → Bigger zone (lu {panel.Total} → {tostring(panel.Next)})`)
else
	check(Readable.Kind(tile) == "Factor" and Readable.Tile(tile, 2) == "×1.2", `R1 coupé : « ×1.2 » (lu {Readable.Tile(tile, 2)})`)
end

-- L. Bonus de chance de Box Luck ---------------------------------------------------------------------------------------
local function fakePlayer(level: any): any
	local attrs: { [string]: any } = { Skill_BoxLuck = level }
	local writes = 0
	return {
		Name = "P" .. tostring(level),
		GetAttribute = function(_self: any, name: string): any
			return attrs[name]
		end,
		SetAttribute = function(_self: any, name: string, value: any)
			writes += 1
			attrs[name] = value
		end,
		Writes = function(): number
			return writes
		end,
	}
end
if ON and PICK then
	check(OpenLuck.SkillFactor(0) == 1 and OpenLuck.SkillFactor(1) == 1 and OpenLuck.SkillFactor(3) == 1 and OpenLuck.SkillFactor(5) == 1,
		"L1 SkillFactor vaut ×1 à tous les niveaux (plus de bonus de chance)")
	check(OpenLuck.SkillFactorOf(fakePlayer(5)) == 1, "L2 joueur niveau 5 : ×1")
	check(OpenLuck.Combine({ Table = 4, Event = 1, Server = 2, Skill = OpenLuck.SkillFactorOf(fakePlayer(5)) }) == 8,
		"L3 Combine (×4 tiré, ×2 serveur, niveau 5) = ×8 : serveur inchangé, aucun bonus de l'arbre")
else
	check(OpenLuck.SkillFactor(0) == 1 and OpenLuck.SkillFactor(1) == 1.1 and OpenLuck.SkillFactor(3) == 1.3 and OpenLuck.SkillFactor(5) == 1.5,
		`L1 {MODE} : ×1, ×1,1, ×1,3, ×1,5 comme avant (Box Luck s'applique)`)
	check(OpenLuck.SkillFactorOf(fakePlayer(5)) == 1.5, `L2 {MODE} : joueur niveau 5 : ×1,5`)
end

-- W. Largeurs par niveau (Config/Lockpick.OnOpen.SkillWindows, Shared/Lockpick.SkillWindows) ----------------------------
check(list(OPEN.WindowDegrees) == "46,42,38,34", "W0 largeurs d'avant (sans l'arbre) inchangées : 46, 42, 38, 34")
local EXPECT = { "46,39,32,25", "46,41,35,30", "46,42,39,35", "46,44,42,40", "46,46,46,46" }
for level = 1, 5 do
	check(list(Rule.SkillWindows(level)) == EXPECT[level], `W{level} niveau {level} : {EXPECT[level]} (lu {list(Rule.SkillWindows(level))})`)
end
check(Rule.SkillWindows(0) == nil and Rule.SkillWindows(-2) == nil and Rule.SkillWindows(0 / 0) == nil and Rule.SkillWindows("3" :: any) == nil
	and Rule.SkillWindows(nil) == nil, "W6 niveau 0, négatif, NaN, texte ou absent : pas de crochetage")
check(list(Rule.SkillWindows(9)) == "46,46,46,46" and list(Rule.SkillWindows(2.7)) == "46,41,35,30", "W7 niveau 9 borné au 5 ; 2,7 → 2")
check(Rule.OpenSteps() == 4 and OPEN.LuckStep == 1.5 and OPEN.LuckMax == 6, "W8 4 tests, +1,5 par réussite, +6 au plus (inchangés)")
check(list(OPEN.TurnSeconds) == "2.43,1.98,1.6,1.3" and OPEN.GraceDegrees == 3, "W9 vitesses 2,43 / 1,98 / 1,6 / 1,3 s (accélération, Cantin 17/12) et grâce 3°")

-- Z. Demi-zones jouées par la règle avec les largeurs d'un niveau (tous les tests réussis, au centre) -------------------
local T0 = 1000
local function halves(settings: any): string
	local rng = function(): number
		return 0.5
	end
	local s = Rule.New(T0, rng, settings)
	local out = { s.Half }
	for step = 1, 3 do
		local t = s.Origin + 0.25 * s.Turn
		-- Aiguille au centre de la zone : heure du prochain passage, dans le sens du test.
		local a = s.Center % 360
		if s.Dir == -1 then
			a = (360 - a) % 360
		end
		t = s.Origin + a / 360 * s.Turn
		while t <= math.max(s.StepStart, s.Origin) do
			t += s.Turn
		end
		local verdict = Rule.Press(s, step, t, t, rng, settings)
		if verdict ~= "Hit" then
			return `arrêt au test {step} ({verdict})`
		end
		table.insert(out, s.Half)
	end
	return list(out)
end
check(halves(Rule.OpenSettings(nil, nil, Rule.SkillWindows(1))) == "23,19.5,16,12.5", `Z1 niveau 1 : demi-zones 23, 19,5, 16, 12,5 (lu {halves(Rule.OpenSettings(nil, nil, Rule.SkillWindows(1)))})`)
check(halves(Rule.OpenSettings(nil, nil, Rule.SkillWindows(5))) == "23,23,23,23", "Z2 niveau 5 : 23° à chaque test")
check(halves(Rule.OpenSettings()) == "23,21,19,17", "Z3 sans largeurs du niveau : 23, 21, 19, 17 (comme avant)")
check(list(Rule.OpenSettings().WindowDegrees) == "46,42,38,34", "Z4 réglages communs (en cache) jamais touchés par une série de niveau")

-- S. Serveur : vrai Reveal/OpenPick (faux Net, horloge du banc) ---------------------------------------------------------
do
	local NOW = T0
	local sent: { { any } } = {}
	local pressHandler: any = nil
	LOADED["Net/Net"] = {
		Server = {
			LockpickRound = { Fire = function(_self: any, player: any, ...: any)
				table.insert(sent, { player, ... })
			end },
			LockpickPress = { Connect = function(_self: any, fn: any)
				pressHandler = fn
			end },
		},
	}
	-- LiveFeatures.On : le fichier (X, ou XDev dans le jeu DEV), comme Shared/LiveFeatures hors surcharge.
	LOADED["LiveFeaturesStub"] = { On = function(name: string): boolean
		return (Features :: any)[name] == true or ((Features :: any)[name .. "Dev"] == true and LOADED["Config/ProductIds"].IsDev == true)
	end }
	node("Net", NetFolder, "Net/Net")
	node("LiveFeatures", Shared, "LiveFeaturesStub")
	node("OpenPick", Shared, "OpenPick")
	game = { GetService = function(_self: any, name: string): any
		if name == "ReplicatedStorage" then
			return { Shared = Shared }
		elseif name == "Workspace" then
			return { GetServerTimeNow = function(): number
				return NOW
			end }
		end
		error("service " .. name)
	end }
	Random = { new = function(): any
		return { NextNumber = function(): number
			return 0.5
		end }
	end }
	local OpenPick = load("OpenPick")
	OpenPick.Init()
	-- Appui au centre de la zone du test en cours de `p`, par le vrai LockpickPress du serveur (réglages de SA série).
	local function pressCenter(p: any)
		local s = OpenPick.GetSession(p)
		local a = s.Center % 360
		if s.Dir == -1 then
			a = (360 - a) % 360
		end
		local t = s.Origin + a / 360 * s.Turn
		while t <= math.max(s.StepStart, s.Origin) do
			t += s.Turn
		end
		NOW = t
		pressHandler(p, s.Step, t)
	end
	local function firstHalf(level: any): (boolean, number?)
		local p = fakePlayer(level)
		local allowed = OpenPick.Allowed(p)
		local half: number? = nil
		if OpenPick.Start(p, { Done = function() end }) then
			half = sent[#sent][8]
			OpenPick.Stop(p)
		end
		check(p.Writes() == 0, `S0 niveau {tostring(level)} : aucun attribut écrit sur le joueur`)
		return allowed, half
	end
	if MODE == "sanspick" then
		check(OpenPick.On() == false, "S1 LockpickOnOpenDev coupé : crochetage de l'ouverture éteint (OpenPick.On faux), aucune série")
		check(OpenLuck.SkillFactorOf(fakePlayer(5)) == 1.5, "S2 OpenLuck relu après le branchement de LiveFeatures : ×1,5 au niveau 5")
	elseif ON then
		check(OpenPick.On() == true and OpenLuck.SkillFactorOf(fakePlayer(5)) == 1, "S0b crochetage en vigueur (LiveFeatures) : OpenPick.On vrai, ×1 au niveau 5")
		for _, level in { 0, -1, "2", 0 / 0 } do
			check(OpenPick.Allowed(fakePlayer(level)) == false, `S1 niveau {tostring(level)} : pas de crochetage (Allowed faux)`)
		end
		check(OpenPick.Allowed(fakePlayer(nil)) == false, "S2 attribut absent (profil pas chargé) : pas de crochetage")
		local a1, h1 = firstHalf(1)
		check(a1 == true and h1 == 23, `S3 niveau 1 : crochetage, 1er test de 46° envoyé (demi-zone {tostring(h1)})`)
		-- Série du niveau 1 : tests réussis au centre, demi-zones envoyées au client.
		local p = fakePlayer(1)
		local hits = 0
		OpenPick.Start(p, { Done = function(n: number)
			hits = n
		end })
		local got = { sent[#sent][8] }
		for _ = 1, 3 do
			pressCenter(p)
			local last = sent[#sent]
			check(last[1] == p and last[2] == "Step", `S4a réussite : test suivant envoyé (lu {tostring(last[2])})`)
			table.insert(got, last[8])
		end
		check(OpenPick.Hits(p) == 3 and list(got) == "23,19.5,16,12.5", `S4 niveau 1 : demi-zones envoyées 23, 19,5, 16, 12,5 (lu {list(got)})`)
		check(sent[#sent][10] == "+4.5 LUCK", `S4b gain inchangé : « +4.5 LUCK » après 3 réussites (lu « {tostring(sent[#sent][10])} »)`)
		-- Expiration : OpenPick.Step juge avec les réglages de la série (pas ceux d'avant).
		local s4 = OpenPick.GetSession(p)
		NOW = s4.Deadline + 1
		OpenPick.Step()
		check(OpenPick.GetSession(p) == nil and sent[#sent][2] == "Fail", "S5 test 4 sans appui : série finie par OpenPick.Step")
		local a5, h5 = firstHalf(5)
		check(a5 == true and h5 == 23, "S6 niveau 5 : crochetage, 1er test de 46°")
		local p3 = fakePlayer(3)
		OpenPick.Start(p3, { Done = function() end })
		local s3 = OpenPick.GetSession(p3)
		check(s3 ~= nil and s3.Half == 23 and s3.Steps == 4, "S7 niveau 3 : 4 tests, 1er à 46°")
		OpenPick.Stop(p3)
		local a9, h9 = firstHalf(9)
		check(a9 == true and h9 == 23, "S8 niveau 9 (au-delà) : borné au niveau 5")
	else
		for _, level in { 0, 3, nil } do
			local allowed, half = firstHalf(level)
			check(allowed == true and half == 23, `S1 coupé, niveau {tostring(level)} : crochetage pour tous, 1er test de 46° (comme avant)`)
		end
		local p = fakePlayer(1)
		OpenPick.Start(p, { Done = function() end })
		local got = { sent[#sent][8] }
		for _ = 1, 3 do
			pressCenter(p)
			table.insert(got, sent[#sent][8])
		end
		check(list(got) == "23,21,19,17", `S2 coupé, niveau 1 : demi-zones 23, 21, 19, 17 comme avant (lu {list(got)})`)
		OpenPick.Stop(p)
	end
	check(not string.find(OPENPICK_SOURCE, "SetAttribute", 1, true) and not string.find(OPENPICK_SOURCE, "DataService", 1, true),
		"S9 OpenPick n'écrit ni attribut ni profil (aucun SetAttribute, aucun DataService)")
	check(string.find(OPENPICK_SOURCE, "player:GetAttribute(SkillTree.AttributePrefix .. skill.Id)", 1, true) ~= nil,
		"S10 niveau lu côté serveur dans l'attribut Skill_BoxLuck du Player (jamais un argument du client)")
	check(string.find(HEIST_SOURCE, "if not imposed and not luckForced and StoreHeistService.Pick.On() and StoreHeistService.Pick.Allowed(player) then", 1, true) ~= nil,
		"S11 StoreHeistService : série seulement si Pick.Allowed(ouvreur), jamais sur un contenu ou une chance imposés (tuto)")
end

print(`banc crochetarbre {MODE} : {checks} vérification(s), {fails} échec(s)`)

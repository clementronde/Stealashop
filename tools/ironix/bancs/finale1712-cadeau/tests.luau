--!nocheck
-- Banc finale1712-cadeau (17/12, validation finale de la candidate ; Cantin : « cadeau de fin pour les anciens joueurs encore
-- au milieu du tutoriel, à condition qu'il soit attribué une seule fois, y compris après reconnexion ou migration. Aucun
-- redémarrage forcé du tutoriel pour les joueurs l'ayant déjà terminé »).
-- Jeu démarré tel qu'en PROD sur le faux Roblox du banc prodmode (vrais services : DataService, ProfileStore sur une
-- DataStore en mémoire, TutorialService, PlotService…), Config/Features de l'arbre testé, toute variante …Dev éteinte.
-- Profils d'avant la sortie (anciens schémas : migrations v1 → 8 et v8 rejouées au chargement), trois sessions chacun :
-- S1 (premier chargement), départ et sauvegarde, S2 (reconnexion), départ et sauvegarde, S3 (seconde reconnexion).
-- Attentes écrites en littéraux (jamais recalculées avec le code testé) :
--   GIFT = « Z3_ProjecteurGalaxie » (Config/Tutorial.V5.Gift, relu en 0 contre le littéral), antivol 900 s, version de
--   profil 8 (CURRENT_VERSION de DataService, relue contre le littéral) ; un cadeau au plus par profil, sur les trois sessions.
-- Profils :
--   MiTutoV8  v8, tuto arrêté à l'étape 9 (retirée), don de l'outil déjà versé : part pendant le second vol guidé (25 s) ;
--             cadeau donné à la reconnexion S2, jamais en S3.
--   MiTutoV1  v1 du 07/11, tuto arrêté à l'étape 9 : reste jusqu'au bout du second vol (300 s) : cadeau donné en S1,
--             jamais en S2 ni S3.
--   Reprise   v8, tuto rouvert (Done = false, étape 9) alors que le cadeau a déjà été reçu (Gifts.EndGift, objet présent) :
--             la garde de giveEndGift seule empêche un second cadeau (S2, S3).
--   FiniV8    v8, tuto fini (étape 14, Gifts vide) ; FiniV1 : v1, tuto fini (étape 9) : jamais remis dans le tuto (aucun
--             TutorialStep ≥ 1 envoyé), jamais de cadeau, Tutorial inchangé.
--   AncienV8  v8, tuto jamais commencé (étape 0) mais joueur ancien (objets, braquages) : marqué fini sans être lancé,
--             jamais de cadeau.
-- Six profils : six parcelles (un 7e joueur attendrait une parcelle libre, sans tuto).

local SERVER = "server"
local STORE = "PlayerData/global"
local DAY = 86400
local GIFT = "Z3_ProjecteurGalaxie"
local LOCK = 900
local VERSION = 8

---------------------------------------------------------------- profils
local function base(version)
	if version == 1 then
		return {
			Version = 1,
			Cash = 0,
			Stats = { Speed = 0, Strength = 0 },
			Upgrades = { Treadmill = 0, Bench = 0, DisplaySlots = 0, UnboxBenches = 0 },
			Tools = { Owned = { "Fists" }, Equipped = "Fists" },
			Cosmetics = { Auras = {}, Trails = {} },
			Items = {},
			Display = {},
			Vault = {},
			Boxes = {},
			Tutorial = { Step = 0, Done = false },
			Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 95 },
			Purchases = {},
		}
	end
	return {
		Version = 8,
		Cash = 120,
		Stats = { Speed = 140, Strength = 35 },
		Upgrades = { Treadmill = 1, Bench = 1, DisplaySlots = 0, UnboxBenches = 0 },
		Tools = { Owned = { "Fists", "Wrench" }, Equipped = "Wrench" },
		Cosmetics = { Auras = {}, Trails = {} },
		Items = {},
		Display = {},
		Vault = {},
		Boxes = {},
		Tutorial = { Step = 0, Done = false },
		Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 260 },
		Purchases = {},
		Monetization = { Passes = {}, StarterPack = false, OpenNowCredit = 0 },
		Boosts = { Cash = 0 },
		Index = {},
		Offline = { LastSeenAt = EPOCH - 20 * DAY, Income = 2 },
		Rewards = { Daily = { Streak = 1, LastDay = math.floor((EPOCH - 20 * DAY) / DAY) }, Playtime = { Day = math.floor((EPOCH - 20 * DAY) / DAY), Seconds = 260, Claimed = {} } },
		Rebirths = 0,
		Diamonds = 0,
	}
end

local MiTutoV8 = base(8)
MiTutoV8.Items = { t1 = { Id = "Z1_PotDeNouilles", Source = "NPC", At = EPOCH - 22 * DAY, Zone = 1, Weight = 3.1 } }
MiTutoV8.Display = { ["1"] = "t1" }
MiTutoV8.Index = { Z1_PotDeNouilles = EPOCH - 22 * DAY }
MiTutoV8.Tutorial = { Step = 9, Done = false, Gifts = { Tool = true } }
MiTutoV8.Lifetime.Heists = 1

local MiTutoV1 = base(1)
MiTutoV1.Cash = 40
MiTutoV1.Stats = { Speed = 120, Strength = 20 }
MiTutoV1.Upgrades.Treadmill = 1
MiTutoV1.Tools = { Owned = { "Fists", "Wrench" }, Equipped = "Wrench" }
MiTutoV1.Items = { v1 = { Id = "Z1_Donut", Source = "NPC", At = EPOCH - 33 * DAY, Zone = 1 } }
MiTutoV1.Display = { ["1"] = "v1" }
MiTutoV1.Tutorial = { Step = 9, Done = false }
MiTutoV1.Lifetime.Heists = 1

local Reprise = base(8)
Reprise.Items = {
	r1 = { Id = "Z1_PotDeNouilles", Source = "NPC", At = EPOCH - 12 * DAY, Zone = 1, Weight = 3.1 },
	r2 = { Id = GIFT, Source = "NPC", At = EPOCH - 11 * DAY, Zone = 3, Weight = 10, AntiTheft = true, UnlockAt = EPOCH - 11 * DAY + LOCK },
}
Reprise.Display = { ["1"] = "r1" }
Reprise.Index = { Z1_PotDeNouilles = EPOCH - 12 * DAY }
Reprise.Tutorial = { Step = 9, Done = false, Gifts = { Tool = true, EndGift = true } }
Reprise.Lifetime.Heists = 2

local FiniV8 = base(8)
FiniV8.Cash = 5200
FiniV8.Items = { f1 = { Id = "Z1_HotDog", Source = "NPC", At = EPOCH - 9 * DAY, Zone = 1, Weight = 18 } }
FiniV8.Display = { ["1"] = "f1" }
FiniV8.Index = { Z1_HotDog = EPOCH - 9 * DAY }
FiniV8.Tutorial = { Step = 14, Done = true, Gifts = {} }
FiniV8.Lifetime.Heists = 31

local FiniV1 = base(1)
FiniV1.Cash = 184500
FiniV1.Stats = { Speed = 3850, Strength = 2400 }
FiniV1.Upgrades = { Treadmill = 5, Bench = 6, DisplaySlots = 3, UnboxBenches = 1 }
FiniV1.Tools = { Owned = { "Fists", "Wrench", "Crowbar" }, Equipped = "Crowbar" }
FiniV1.Items = { m1 = { Id = "Z1_Donut", Source = "NPC", At = EPOCH - 33 * DAY, Zone = 1 } }
FiniV1.Display = { ["1"] = "m1" }
FiniV1.Tutorial = { Step = 9, Done = true }
FiniV1.Lifetime = { Heists = 22, Steals = 4, Defenses = 2, PlaySeconds = 14400 }

local AncienV8 = base(8)
AncienV8.Cash = 900
AncienV8.Items = { a1 = { Id = "Z1_HotDog", Source = "NPC", At = EPOCH - 15 * DAY, Zone = 1, Weight = 18 } }
AncienV8.Index = { Z1_HotDog = EPOCH - 15 * DAY }
AncienV8.Tutorial = { Step = 0, Done = false }
AncienV8.Lifetime.Heists = 12

-- kind : « pending » (cadeau à la reconnexion), « fin » (cadeau dans la 1re session), « garde » (déjà reçu), « fini »
-- (jamais de tuto ni de cadeau), « ferme » (tuto fermé à la 1re session sans cadeau). leaveAt : départ de la 1re session.
local PROFILES = {
	{ name = "MiTutoV8", userId = 401, data = MiTutoV8, kind = "pending", leaveAt = 25 },
	{ name = "MiTutoV1", userId = 402, data = MiTutoV1, kind = "fin", leaveAt = 340 },
	{ name = "Reprise", userId = 403, data = Reprise, kind = "garde", leaveAt = 25 },
	{ name = "FiniV8", userId = 404, data = FiniV8, kind = "fini", leaveAt = 340 },
	{ name = "FiniV1", userId = 405, data = FiniV1, kind = "fini", leaveAt = 340 },
	{ name = "AncienV8", userId = 406, data = AncienV8, kind = "ferme", leaveAt = 340 },
}
for _, p in PROFILES do
	p.key = "Player_" .. p.userId
	DATASTORES[STORE] = DATASTORES[STORE] or {}
	DATASTORES[STORE][p.key] = {
		version = 12,
		userIds = { p.userId },
		value = {
			Data = DEEP_COPY(p.data),
			MetaData = { ProfileCreateTime = EPOCH - 33 * DAY, SessionLoadCount = 12, MetaTags = {}, LastUpdate = EPOCH - DAY },
			GlobalUpdates = { 0, {} },
		},
	}
end

---------------------------------------------------------------- outils
local function mod(side, path)
	return requireModule(TREE[path], side)
end
local function giftsIn(data)
	local n, entry = 0, nil
	if data and type(data.Items) == "table" then
		for _, e in data.Items do
			if type(e) == "table" and e.Id == GIFT then
				n += 1
				entry = e
			end
		end
	end
	return n, entry
end
local function itemCount(data)
	local n = 0
	if data and type(data.Items) == "table" then
		for _ in data.Items do
			n += 1
		end
	end
	return n
end
local function giftsFlags(data)
	local g = data and data.Tutorial and data.Tutorial.Gifts
	if type(g) ~= "table" then
		return nil, nil
	end
	return g.EndGift, g.EndGiftPending
end
local function savedOf(p)
	local entry = DATASTORES[STORE][p.key]
	return entry and entry.value and entry.value.Data, entry
end
-- TutorialStep envoyés à un joueur (FireClient) depuis l'instant `since` : plus grande étape ≥ 1 et indices reçus.
local function tutoSent(player, since)
	local maxStep, hints = 0, {}
	for _, e in REMOTE_LOG do
		if e.name == "TutorialStep" and e.to == player and e.t >= since then
			local s = tonumber(e.args[1]) or 0
			if s > maxStep then
				maxStep = s
			end
			if e.args[2] ~= nil then
				hints[tostring(e.args[2])] = true
			end
		end
	end
	return maxStep, hints
end
local function show(v)
	if v == nil then
		return "nil"
	end
	return tostring(v)
end

---------------------------------------------------------------- déroulé
CONFIG_MODE = "vide"
buildTree()
buildMap()
buildUI()
startServer()
advance(8)

local Tutorial = mod(SERVER, "shared/Config/Tutorial.luau")
local Live = mod(SERVER, "shared/LiveFeatures.luau")
section("0. configuration lue par le serveur (arbre testé, vue PROD)")
check(Tutorial.V5.Gift.ItemId == GIFT and Tutorial.V5.Gift.LockSeconds == LOCK, `cadeau de fin : {GIFT}, antivol {LOCK} s (Config/Tutorial.V5.Gift : {show(Tutorial.V5.Gift.ItemId)}, {show(Tutorial.V5.Gift.LockSeconds)})`)
check(Live.Get("TutorialV5") == true and Live.Get("TutorialV7") == true, `tuto v5 et v7 allumés en PROD (TutorialV5 {show(Live.Get("TutorialV5"))}, TutorialV7 {show(Live.Get("TutorialV7"))})`)
check(Live.Get("TutorialV5Dev") == false and Live.Get("TutorialV7Dev") == false, "variantes …Dev éteintes (vue PROD)")

-- S1 : premier chargement (migrations des anciens schémas).
local s1From = simTime
for _, p in PROFILES do
	p.player = join(p.name, p.userId)
	advance(1)
end
local DataService = mod(SERVER, "server/Services/DataService.luau")
advance(15)

section("S1. premier chargement, 20 s")
for _, p in PROFILES do
	local L = DataService.Get(p.player)
	p.items0 = itemCount(p.data)
	check(L ~= nil and L.Version == VERSION, `{p.name} : chargé et migré au schéma {VERSION} (v{p.data.Version} → {show(L and L.Version)})`)
	local n = giftsIn(L)
	local endGift, pending = giftsFlags(L)
	if p.kind == "pending" or p.kind == "fin" then
		check(L and L.Tutorial.Done == true and pending == true and endGift == nil and n == 0,
			`{p.name} : ancien tuto à une étape retirée : fini par le jeu, cadeau attendu (EndGiftPending), pas encore donné (Done {show(L and L.Tutorial.Done)}, Pending {show(pending)}, EndGift {show(endGift)}, {n} cadeau)`)
	elseif p.kind == "garde" then
		check(L and L.Tutorial.Done == true and endGift == true and n == 1, `{p.name} : tuto rouvert fini par le jeu, le cadeau déjà reçu reste unique ({n})`)
	elseif p.kind == "fini" then
		local maxStep = tutoSent(p.player, s1From)
		check(L and L.Tutorial.Done == true and L.Tutorial.Step == p.data.Tutorial.Step and maxStep == 0 and endGift == nil and pending == nil and n == 0,
			`{p.name} : tuto fini : jamais relancé (étape max envoyée {maxStep}), Tutorial inchangé (étape {show(L and L.Tutorial.Step)}), aucun cadeau ({n}, EndGift {show(endGift)}, Pending {show(pending)})`)
	elseif p.kind == "ferme" then
		check(L and L.Tutorial.Done == true and endGift == nil and pending == nil and n == 0,
			`{p.name} : tuto fermé (Done {show(L and L.Tutorial.Done)}), aucun cadeau ni cadeau attendu ({n}, EndGift {show(endGift)}, Pending {show(pending)})`)
	end
end

-- MiTutoV8 et Reprise partent pendant le second vol guidé ; les autres restent jusqu'au bout des 300 s.
local function leaveAndCheckSave(p, label)
	local inGame = DEEP_COPY(DataService.Get(p.player))
	LEAVE(p.player)
	advance(2)
	local S, entry = savedOf(p)
	check(S ~= nil and entry.value.MetaData.ActiveSession == nil, `{p.name} : {label} : profil écrit et session libérée`)
	local nIn, nS = giftsIn(inGame), giftsIn(S)
	check(nS == nIn and itemCount(S) == itemCount(inGame), `{p.name} : {label} : sauvegarde = profil en jeu pour les objets ({nIn} cadeau en jeu, {nS} sauvegardé ; {itemCount(inGame)} → {itemCount(S)} objets)`)
	return S
end
for _, p in PROFILES do
	if p.leaveAt == 25 then
		p.saved1 = leaveAndCheckSave(p, "départ S1 pendant le second vol")
	end
end
section("S1. second vol guidé jusqu'au bout (300 s) pour les autres")
advance(318)
for _, p in PROFILES do
	if p.leaveAt == 340 then
		local L = DataService.Get(p.player)
		local n, entry = giftsIn(L)
		local endGift, pending = giftsFlags(L)
		if p.kind == "fin" then
			local _, hints = tutoSent(p.player, s1From)
			check(n == 1 and endGift == true and pending == nil, `{p.name} : au bout du second vol, le cadeau donné une fois (EndGift posé, EndGiftPending retiré) ({n}, EndGift {show(endGift)}, Pending {show(pending)})`)
			check(hints.TutorialComplete == true, `{p.name} : TUTORIAL COMPLETE! envoyé`)
			local left = if entry and type(entry.UnlockAt) == "number" then entry.UnlockAt - (simTime + SERVER_TIME_OFFSET) else nil
			check(entry and entry.AntiTheft == true and left ~= nil and left > 0 and left <= LOCK, `{p.name} : cadeau sous antivol, au plus {LOCK} s restants (reste {show(left)} s)`)
			check(itemCount(L) == p.items0 + 1, `{p.name} : un seul objet ajouté ({p.items0} → {itemCount(L)})`)
		else
			local maxStep = tutoSent(p.player, s1From)
			check(n == 0 and endGift == nil and pending == nil, `{p.name} : 340 s plus tard, toujours aucun cadeau ({n})`)
			if p.kind == "fini" then
				check(maxStep == 0, `{p.name} : jamais remis dans le tuto en S1 (étape max envoyée {maxStep})`)
			end
		end
		p.saved1 = leaveAndCheckSave(p, "départ S1")
	end
end
advance(10)

-- S2 et S3 : reconnexions. Attendu après chacune : exactement un cadeau pour MiTutoV8, MiTutoV1 et Reprise, zéro pour les
-- autres ; aucun TutorialStep ≥ 1 envoyé (tuto fini pour tous) ; aucun objet ajouté hors du cadeau attendu de MiTutoV8 en S2.
for session = 2, 3 do
	local from = simTime
	for _, p in PROFILES do
		p.player = join(p.name, p.userId)
		advance(1)
	end
	advance(15)
	section(`S{session}. reconnexion (profil sauvegardé puis rechargé)`)
	for _, p in PROFILES do
		local L = DataService.Get(p.player)
		local before = if session == 2 then p.saved1 else p.saved2
		local n, entry = giftsIn(L)
		local endGift, pending = giftsFlags(L)
		local maxStep = tutoSent(p.player, from)
		check(L ~= nil and L.Tutorial.Done == true and maxStep == 0, `{p.name} : tuto fini, jamais relancé (étape max envoyée {maxStep})`)
		if p.kind == "fini" then
			check(L and L.Tutorial.Step == p.data.Tutorial.Step, `{p.name} : étape du tuto inchangée ({p.data.Tutorial.Step} → {show(L and L.Tutorial.Step)})`)
		end
		if p.kind == "pending" or p.kind == "fin" or p.kind == "garde" then
			local wantPending = if p.kind == "garde" then true else nil
			check(n == 1 and endGift == true, `{p.name} : exactement un cadeau ({n}, EndGift {show(endGift)})`)
			if p.kind ~= "garde" then
				check(pending == nil, `{p.name} : plus de cadeau attendu (EndGiftPending {show(pending)})`)
			end
			if p.kind == "pending" and session == 2 then
				check(itemCount(L) == itemCount(before) + 1, `{p.name} : le cadeau attendu donné à la reconnexion, un seul objet ajouté ({itemCount(before)} → {itemCount(L)})`)
				local left = if entry and type(entry.UnlockAt) == "number" then entry.UnlockAt - (simTime + SERVER_TIME_OFFSET) else nil
				check(entry and entry.AntiTheft == true and left ~= nil and left > LOCK - 30 and left <= LOCK, `{p.name} : cadeau sous antivol, environ {LOCK} s restants (reste {show(left)} s)`)
			else
				check(itemCount(L) == itemCount(before), `{p.name} : aucun objet ajouté à la reconnexion ({itemCount(before)} → {itemCount(L)})`)
			end
			if wantPending then
				check(pending == true, `{p.name} : garde de giveEndGift : cadeau déjà reçu, rien redonné (EndGiftPending laissé : {show(pending)})`)
			end
		else
			check(n == 0 and endGift == nil and pending == nil, `{p.name} : toujours aucun cadeau ({n}, EndGift {show(endGift)}, Pending {show(pending)})`)
			check(itemCount(L) == itemCount(before), `{p.name} : aucun objet ajouté ({itemCount(before)} → {itemCount(L)})`)
		end
	end
	for _, p in PROFILES do
		local S = leaveAndCheckSave(p, `départ S{session}`)
		if session == 2 then
			p.saved2 = S
		else
			p.saved3 = S
		end
	end
	advance(10)
end

section("Sauvegarde finale (DataStore)")
for _, p in PROFILES do
	local S = p.saved3
	local n = giftsIn(S)
	local want = if p.kind == "pending" or p.kind == "fin" or p.kind == "garde" then 1 else 0
	check(n == want, `{p.name} : {want} cadeau dans la sauvegarde après trois sessions ({n})`)
	check(S and S.Tutorial.Done == true, `{p.name} : Tutorial.Done = true sauvegardé`)
end

section("A. sortie")
local errors = {}
for _, line in LOG do
	if line.kind == "ERROR" and line.side == SERVER then
		table.insert(errors, string.sub(line.text, 1, 200))
	end
end
for _, e in errors do
	print("    erreur serveur : " .. e)
end
check(#errors == 0, `aucune erreur serveur ({#errors})`)
check(#KICKED == 0, `aucun joueur expulsé ({#KICKED})`)
if VERBOSE then
	for _, line in LOG do
		if line.side == SERVER and (string.find(line.text, "[TutorialService]", 1, true) or string.find(line.text, "[DataService]", 1, true)) then
			print(`    journal : {line.text}`)
		end
	end
end
summary("banc finale1712-cadeau")

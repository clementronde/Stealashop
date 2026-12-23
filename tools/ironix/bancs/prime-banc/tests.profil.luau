--!nocheck
-- Banc prime, partie « profil » (voir run.sh) : vrais BountyService, StealStreakService, DataService, UnboxService,
-- MonetizationService, DisplayService, Prize/Grant et Config sur le faux Roblox d'a53 (montage du banc streakdef). Coups, vigiles,
-- vols entre joueurs et zone safe : tirés par le banc (la partie « vol » joue les vrais). Attentes en littéraux.
local PASS = PRIME_PASS
local ON = PASS == "on" or PASS == "sanstemp" -- sanstemp : allumé, Features.RewardIncomeNoTemp coupé
SOURCES["stub/BatService"] = [==[
local S = { _Gear = { InSafeZone = function(position) return position.X < 300 end } }
function S.OnHit(fn) table.insert(BAT_HIT, fn) return function() end end
function S.OnBotHit(fn) table.insert(BAT_BOT, fn) return function() end end
return S
]==]
SOURCES["stub/PvPService"] = string.gsub(SOURCES["stub/PvPService"], "return S%s*$", "function S.IsBeginnerProtected() return false end\nreturn S\n")
SOURCES["stub/NightCycleService"] = "return { IsShielded = function() return false end }"
moduleScript(SERVICES, "NightCycleService", "stub/NightCycleService")
moduleScript(SERVICES, "BountyService", "server/Services/BountyService.luau")

advance(300000, 100000) -- 4e jour UTC du faux Roblox (259200 à 345599), loin de minuit
startServer()
local DS = serverModule("DataService")
local Unboxer = serverModule("UnboxService")
local Carry = serverModule("CarryService")
local Bounty = serverModule("BountyService")
local Display = serverModule("DisplayService")
local STREET = Vector3.new(450, 3, 0)

local INCOME = 189_062_500 -- $/s d'un Épique de la zone 5 (table 2 : 15 625 × 10^4), poids nominal de l'espèce (× 1,21) ; seul objet exposé
local function rich()
	local data = newProfile8()
	addItem(data, "epic", "Z5_StatueDeChatGeant", 1, 5)
	return data
end
local function stow(player, n) -- vrai rangement d'un objet de magasin
	for _ = 1, n do
		local payload = npcBox("Common", "Z1_ChocolatDeDubai", "Standard", 1)
		payload.Kind = "NPCItem"
		payload.StoreId = "STORE_Z1_Superette"
		Carry.Give(player, payload)
		local ok = Unboxer.StowRescued(player)
		flush()
		assert(ok, "objet pas rangé")
	end
	local data = DS.Get(player) -- inventaire vidé : le banc n'éprouve pas sa taille
	for uid in table.clone(data.Items) do
		if uid ~= "epic" then
			data.Items[uid] = nil
		end
	end
end
local function hit(hunter, thief, usage)
	moveTo(hunter, STREET)
	moveTo(thief, STREET)
	fireList(BAT_HIT, hunter, thief, usage or "Box", {})
	flush()
end
local function gain(hunter, thief, usage)
	local before = DS.Get(hunter).Cash
	hit(hunter, thief, usage)
	return DS.Get(hunter).Cash - before
end
local function pairsOf(player)
	local memory = DS.Get(player).BountyDay
	return if type(memory) == "table" and type(memory.Pairs) == "table" then countKeys(memory.Pairs) else nil
end
local function newDay()
	advance(86400, 86400)
end

local ann = join("Ann", rich(), 7301)
local bob = join("Bob", newProfile8(), 7302)
advance(2)

section(`1 profil et montant (passe {PASS})`)
check(Display.GetIncome(ann) == INCOME, `revenu d'Ann ({Display.GetIncome(ann)})`)
-- Quêtes élargies fusionnées (Features.QuestsPlus) : QuestService écoute aussi les coups, avant BountyService (Priority), allumé ou non.
local QUESTS = if string.find(SOURCES["server/Services/QuestService.luau"] or "", 'ask("BatService", "OnHit"', 1, true) then 1 else 0
check(#BAT_HIT == (if ON then 3 else 2) + QUESTS, `écouteurs de coups ({#BAT_HIT})`) -- série, défenses de la semaine, prime, quêtes
check(DS.Get(ann).BountyDay == nil and DS.Get(bob).BountyDay == nil, "ancien profil chargé : pas de champ")
stow(bob, 5)
check(bob:GetAttribute("StealStreak") == 5 and DS.Get(bob).BountyDay == nil, "5 vols : rien d'écrit avant un versement")
if not ON then
	DS.Get(ann).BountyDay = { Day = 1, Pairs = { ["9"] = true } }
	check(gain(ann, bob) == 0 and Bounty.Get(bob) == nil, "coupé : aucune prime")
	check(DS.Get(bob).BountyDay == nil and DS.Get(ann).BountyDay.Day == 1 and pairsOf(ann) == 1, "coupé : champ ni créé, ni touché")
	check(#remotes("Announce", function(e) return string.find(e.args[1], "BOUNTY", 1, true) ~= nil end) == 0, "coupé : aucune annonce")
	summary(`banc prime, profil ({PASS})`)
	return
end
-- Bonus temporaire : boost ×2 argent en cours chez la chasseuse.
serverModule("MonetizationService").AddCashBoost(ann, 600)
advance(1)
check(Display.GetGlobalMultiplier(ann) == 2, "boost ×2 argent allumé")
check(gain(ann, bob) == 120 * INCOME, "5 vols : 120 s de revenu, sans le ×2 temporaire")
local function noted(data, id) -- jour UTC n° 3 du faux Roblox
	local memory = data.BountyDay
	return memory ~= nil and memory.Day == 3 and memory.Pairs[id] == true
end
check(noted(DS.Get(ann), "7302") and noted(DS.Get(bob), "7301"), "couple noté dans les deux profils")

section("2 changement de serveur")
stow(bob, 5)
check(Bounty.Get(bob) == 120, "nouvelle prime sur Bob")
DS.Save(ann)
DS.Save(bob)
advance(3)
leave(ann)
leave(bob)
advance(2)
check(noted(SAVED["Player_7301"], "7302") and noted(SAVED["Player_7302"], "7301"), "champ sauvegardé avec les profils")
ann = join("Ann", nil, 7301)
bob = join("Bob", nil, 7302)
advance(2)
check(Bounty.Get(bob) == nil and bob:GetAttribute("StealStreak") == nil, "autre serveur : série et prime à zéro")
stow(bob, 5)
check(gain(ann, bob) == 0, "autre serveur, même jour, même couple : rien")
-- Un seul des deux profils a gardé la note (serveur planté avant la sauvegarde de l'autre) : encore refusé.
local memory = DS.Get(ann).BountyDay
DS.Get(ann).BountyDay = nil
stow(bob, 5)
check(gain(ann, bob) == 0, "note du voleur seule : refusé")
DS.Get(ann).BountyDay = memory
DS.Get(bob).BountyDay = nil
stow(bob, 5)
check(gain(ann, bob) == 0, "note de la chasseuse seule : refusé")

section("3 montants, jour suivant")
for vols, seconds in { [5] = 120, [6] = 150, [7] = 180, [10] = 270, [11] = 300, [12] = 300, [30] = 300 } do
	newDay()
	stow(bob, vols)
	local won = gain(ann, bob)
	check(near(won, seconds * INCOME, 1), `{vols} vols : {seconds} s ({won / INCOME})`)
	check(pairsOf(ann) == 1 and pairsOf(bob) == 1, "la mémoire d'hier est remplacée")
end

section("3 bis horloge en retard autour de minuit UTC")
-- Prime touchée sur un serveur déjà au jour N+1 ; le joueur passe sur un serveur encore au jour N.
local function today() return math.floor(now()) // 86400 end
local function setDay(day)
	for _, p in { ann, bob } do
		local memory = DS.Get(p).BountyDay
		if memory then
			memory.Day = day
		end
	end
end
newDay()
stow(bob, 5)
check(gain(ann, bob) == 120 * INCOME, "serveur au jour N+1 : payée")
setDay(today() + 1)
stow(bob, 5)
check(gain(ann, bob) == 0, "serveur au jour N, même couple : rien")
check(pairsOf(ann) == 1 and DS.Get(ann).BountyDay.Day == today() + 1, "la note garde son jour")
newDay()
stow(bob, 5)
check(gain(ann, bob) == 0, "ce serveur passe au jour N+1 : toujours rien")
newDay()
stow(bob, 5)
check(gain(ann, bob) == 120 * INCOME, "jour N+2 : payée")
setDay(today() + 2)
stow(bob, 5)
check(gain(ann, bob) == 120 * INCOME, "note plus loin que demain : abîmée, remplacée")

section("3 ter versement refusé")
newDay()
local realAdd = DS.AddCash
local before3 = #notifies(ann, "BOUNTY! You stopped Bob")
DS.AddCash = function() return nil end
stow(bob, 5)
check(gain(ann, bob) == 0 and pairsOf(ann) == 0 and pairsOf(bob) == 0, "refusé : rien reçu, les deux notes retirées")
check(logHas("[BountyService] prime de Ann sur Bob refusée", "WARN"), "refus dit dans la sortie")
check(#notifies(ann, "BOUNTY! You stopped Bob") == before3, "aucun message de prime")
DS.AddCash = function(...)
	realAdd(...)
	error("écouteur cassé")
end
stow(bob, 5)
check(gain(ann, bob) == 120 * INCOME, "erreur après l'argent : reçu quand même")
DS.AddCash = realAdd
stow(bob, 5)
check(gain(ann, bob) == 0, "et les notes restent : pas payée une 2e fois")

section("3 quater RESET puis RESTORE d'un profil")
-- Comme AdminService (onProfileReleasing) : le contenu du profil est remplacé juste avant la sauvegarde de départ.
local swapTo = nil
DS.OnProfileReleasing(function(player)
	if swapTo ~= nil and player == ann then
		local live = DS.Get(player)
		for key in table.clone(live) do
			live[key] = nil
		end
		for key, value in swapTo do
			live[key] = value
		end
	end
end)
local function deep(v)
	if type(v) ~= "table" then return v end
	local out = {}
	for k, x in v do out[k] = deep(x) end
	return out
end
local backup = deep(DS.Get(ann))
check(backup.BountyDay ~= nil and backup.BountyDay.Pairs["7302"] == true, "la copie contient la note du jour")
swapTo = DS.NewData()
leave(ann)
ann = join("Ann", nil, 7301)
advance(2)
check(DS.Get(ann).BountyDay == nil and DS.Get(ann).Items.epic == nil, "RESET : profil neuf, sans note")
stow(bob, 5)
check(gain(ann, bob) == 0, "RESET : la note de Bob refuse encore")
swapTo = backup
leave(ann)
ann = join("Ann", nil, 7301)
advance(2)
swapTo = nil
check(pairsOf(ann) == 1 and DS.Get(ann).BountyDay.Pairs["7302"] == true and Display.GetIncome(ann) == INCOME, "RESTORE : note et revenu revenus")
stow(bob, 5)
check(gain(ann, bob) == 0, "RESTORE : toujours rien le même jour")
newDay()
stow(bob, 5)
check(gain(ann, bob) == 120 * INCOME, "RESTORE, jour suivant : payée")

section("4 bornes") -- 3 primes par jour (Cantin 23/12 ; avant : 10)
local function filled(n)
	local list = {}
	for i = 1, n do
		list[tostring(9000 + i)] = true
	end
	return { Day = math.floor(now()) // 86400, Pairs = list }
end
DS.Get(ann).BountyDay = filled(3)
DS.Get(bob).BountyDay = nil
stow(bob, 5)
check(gain(ann, bob) == 0 and pairsOf(ann) == 3 and DS.Get(bob).BountyDay == nil, "3 primes déjà touchées : refusé, rien d'ajouté")
DS.Get(ann).BountyDay = nil
DS.Get(bob).BountyDay = filled(3)
stow(bob, 5)
check(gain(ann, bob) == 0, "3 primes déjà subies : refusé")
DS.Get(ann).BountyDay = filled(2)
DS.Get(bob).BountyDay = filled(2)
stow(bob, 5)
check(gain(ann, bob) == 120 * INCOME and pairsOf(ann) == 3 and pairsOf(bob) == 3, "la 3e est touchée")
for index, broken in { "x", { Day = "x" }, { Day = math.floor(now()) // 86400, Pairs = 3 }, {} } do
	DS.Get(ann).BountyDay = broken
	DS.Get(bob).BountyDay = broken
	stow(bob, 5)
	local ok, won = pcall(gain, ann, bob)
	check(ok and won == 120 * INCOME and pairsOf(ann) == 1, `champ abîmé n° {index} : réparé ({tostring(won)})`)
end

section("5 jamais deux fois, coups qui ne comptent pas")
local cid = join("Cid", rich(), 7303)
newDay()
stow(bob, 5)
moveTo(ann, STREET)
moveTo(cid, STREET)
moveTo(bob, STREET)
local before = DS.Get(ann).Cash + DS.Get(cid).Cash
local listener = BAT_HIT[2 + QUESTS] -- celui de BountyService, juste avant celui de la série, qui n'est donc pas encore tombée
listener(ann, bob, "Box")
listener(cid, bob, "Box")
flush()
local both = DS.Get(ann).Cash + DS.Get(cid).Cash - before
check(both == 120 * INCOME, `deux coups avant la chute de la série : un seul versement ({both / INCOME})`)
hit(cid, bob)
for _, usage in { "Free", "Intruder", "Unmask" } do
	stow(bob, 5)
	check(gain(cid, bob, usage) == 0, `coup « {usage} » : rien`)
end
stow(bob, 5)
leave(ann)
hit(ann, bob)
check(true, "chasseuse partie : pas d'erreur")
ann = join("Ann", nil, 7301)
advance(2)

section("6 deux complices, une heure")
-- Au mieux pour eux : une série de 11 vols finie chaque minute, chacun à son tour voleur puis chasseur, tous deux au même revenu.
newDay()
local start = DS.Get(ann).Cash + DS.Get(cid).Cash
local paid = 0
for turn = 1, 60 do
	local thief, hunter = ann, cid
	if turn % 2 == 0 then
		thief, hunter = cid, ann
	end
	stow(thief, 11)
	if gain(hunter, thief) > 0 then
		paid += 1
	end
	advance(60, 1)
end
local total = DS.Get(ann).Cash + DS.Get(cid).Cash - start
local normal = 680_625_000_000 -- 3 600 s × 189 062 500 $/s, par joueur
print(string.format("  MESURE deux complices : %d prime(s) en une heure, %.0f $ en tout, soit %.1f %% du revenu d'une heure d'un joueur (%.1f %% des deux)", paid, total, 100 * total / normal, 50 * total / normal))
check(paid == 1 and total == 56_718_750_000, "une seule prime de 300 s pour les deux : 8,3 % d'une heure de revenu d'un joueur")
section("7 cercle de six")
newDay()
local ring = { ann, cid, bob }
for i = 4, 6 do
	table.insert(ring, join("R" .. i, rich(), 7300 + i))
end
for i, p in ring do
	if p == bob then
		DS.Get(bob).Display = {}
	end
end
local best, count = 0, 0
for round = 1, 3 do
	for i, hunter in ring do
		for j, thief in ring do
			if i ~= j then
				stow(thief, 11)
				local won = gain(hunter, thief)
				if hunter == ann then
					best += won
				end
				count += if won > 0 then 1 else 0
			end
		end
	end
end
print(string.format("  MESURE cercle de six : %d primes en tout, %.0f $ pour le chasseur le mieux servi, soit %.1f %% de son revenu d'une heure", count, best, 100 * best / normal))
-- 3 par joueur : les 4 premiers se paient entre eux (6), il reste le couple des 2 derniers (1).
check(count == 7 and best == 170_156_250_000, "cercle de six : 7 primes ; au plus 3 × 300 s pour un seul chasseur : 25 % d'une heure")
for _, line in LOG do
	if line.kind == "WARN" and string.find(line.text, "Bounty", 1, true) and not string.find(line.text, "refusée", 1, true) then
		check(false, `sortie : {line.text}`)
		break
	end
end
summary(`banc prime, profil ({PASS})`)

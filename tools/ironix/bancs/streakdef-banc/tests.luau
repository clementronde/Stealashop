--!nocheck
-- Banc streakdef (lot N7, Cantin 21/12 ; voir run.sh). Attentes en littéraux : paliers 3, 5, 10 ; un point par voleur toutes
-- les 300 s. Chaque section dit quelle régression elle attrape.
local PASS = STREAKDEF_PASS
local ON = PASS ~= "off" -- série et classement
local AURA = PASS == "on"

advance(1000)
startServer()
local DS = serverModule("DataService")
local WS = serverModule("WeeklyLeaderboardService")
local Unboxer = serverModule("UnboxService")
local Carry = serverModule("CarryService")
local Streaks = serverModule("StealStreakService")
local RobRules = requireModule(SERVICES:FindFirstChild("PvP"):FindFirstChild("RobRules"), "server")
local WeeklyCfg = sharedModule("Config/WeeklyLeaderboard")

local ann = join("Ann", newProfile8(), 7201) -- propriétaire, aussi voleuse
local bob = join("Bob", newProfile8(), 7202)
local cid = join("Cid", newProfile8(), 7203)
advance(2)

local function streak(player) return player:GetAttribute("StealStreak") end
local function tier(player) return player:GetAttribute("StealStreakTier") end
local function if_on(value) return if ON then value else nil end
local function stow(player, storeId)
	local payload = npcBox("Common", "Z1_ChocolatDeDubai", "Standard", 1)
	payload.Kind = "NPCItem"
	payload.StoreId = storeId
	Carry.Give(player, payload)
	local ok = Unboxer.StowRescued(player)
	flush()
	return ok
end
local function hit(hitter, target, usage)
	fireList(BAT_HIT, hitter, target, usage, nil)
	flush()
end
local function theft(thief, victim, result, reason)
	fireList(PVP_ENDED, thief, victim, "Z1_ChocolatDeDubai", result, reason)
	flush()
end
local function defense(player)
	local data = DS.Get(player)
	return data.WeeklyBoard and data.WeeklyBoard.Defense
end

---------------------------------------------------------------- 1. série : compte et paliers
-- Régressions : vol PNJ ou PvP pas compté ; vol raté compté ; Fortune Tower ou pluie comptée ; mauvais palier.
section(`1 série (passe {PASS})`)
check(streak(ann) == nil and tier(ann) == nil, "départ : aucun attribut")
check(stow(ann, "STORE_Z1_Superette") == true, "objet de magasin rangé par le vrai UnboxService")
check(streak(ann) == if_on(1) and tier(ann) == nil, `1 vol, pas de palier ({tostring(streak(ann))})`)
theft(ann, bob, "Stolen", "Deposited")
check(streak(ann) == if_on(2) and tier(ann) == nil, `2 vols, pas de palier ({tostring(streak(ann))})`)
theft(ann, bob, "Returned", "NoRoom")
check(streak(ann) == if_on(2), `vol raté sans coup : toujours 2 ({tostring(streak(ann))})`)
stow(ann, "Truck_Fortune_1")
stow(ann, "Truck_ItemRain")
check(streak(ann) == if_on(2), `Fortune Tower et pluie : toujours 2 ({tostring(streak(ann))})`)
stow(ann, "Truck_ArmoredVan_1_7201")
check(streak(ann) == if_on(3) and tier(ann) == if_on(1), `fourgon : 3 vols, palier 1 ({tostring(streak(ann))}, {tostring(tier(ann))})`)
theft(ann, bob, "Stolen", "Deposited")
check(streak(ann) == if_on(4) and tier(ann) == if_on(1), "4 vols : palier 1")
theft(ann, bob, "Stolen", "Deposited")
check(streak(ann) == if_on(5) and tier(ann) == if_on(2), "5 vols : palier 2")
for _ = 1, 4 do
	theft(ann, bob, "Stolen", "Deposited")
end
check(streak(ann) == if_on(9) and tier(ann) == if_on(2), "9 vols : palier 2")
theft(ann, bob, "Stolen", "Deposited")
check(streak(ann) == if_on(10) and tier(ann) == if_on(3), "10 vols : palier 3")
theft(ann, bob, "Stolen", "Deposited")
check(streak(ann) == if_on(11) and tier(ann) == if_on(3), "11 vols : palier 3")
check(streak(bob) == nil, "la victime n'a pas de série")
check(Streaks.Get(ann) == (if ON then 11 else 0), "Get : 11")

---------------------------------------------------------------- 2. remises à zéro
-- Régressions : un coup, une capture, un piège ou la mort qui laisse la série ; la série du frappeur cassée.
section("2 remises à zéro")
local function three(player)
	for _ = 1, 3 do
		theft(player, cid, "Stolen", "Deposited")
	end
	check(streak(player) == if_on(3), "série de 3 refaite")
end
theft(bob, cid, "Stolen", "Deposited")
hit(bob, ann, "Box")
check(streak(ann) == nil and tier(ann) == nil, `coup reçu : attributs retirés ({tostring(streak(ann))})`)
check(streak(bob) == if_on(1), "le frappeur garde la sienne")
three(ann)
fireList(BAT_BOT, {}, ann, "Intruder", nil)
flush()
check(streak(ann) == nil, "coup du bot : 0")
three(ann)
fireList(CATCH, ann, 2, false, true)
flush()
check(streak(ann) == nil, "attrapée par un vigile : 0")
for _, reason in { "Bodyguard", "Trap" } do
	three(ann)
	Carry.Give(ann, { Kind = "PlayerItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", VictimUserId = 7203 })
	Carry.FailNoDrop(ann, reason)
	flush()
	check(streak(ann) == nil, `{reason} : 0`)
end
three(ann)
Carry.Give(ann, { Kind = "PlayerItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", VictimUserId = 7203 })
Carry.FailNoDrop(ann, "NightClosed")
flush()
check(streak(ann) == if_on(3), "objet perdu à la nuit, ni coup ni capture : toujours 3")
ann.Character:FindFirstChildOfClass("Humanoid").Died:Fire()
flush()
check(streak(ann) == nil, "mort : 0")
spawnCharacter(ann, Vector3.new(0, 3, 0))
advance(0.3)
three(ann)
ann.Character:FindFirstChildOfClass("Humanoid").Died:Fire()
flush()
check(streak(ann) == nil, "mort du personnage suivant : 0")

---------------------------------------------------------------- 3. points de défense
-- Régressions : coup de couloir compté ; point donné au voleur ; limite de 5 min absente ou commune à tous les voleurs.
section("3 défenses")
check((BOARDS.WeeklyDefense ~= nil) == ON, "panneau WeeklyDefense branché")
check(defense(ann) == nil and defense(bob) == nil, "départ : aucun champ Defense")
hit(ann, bob, "Box")
hit(ann, bob, "Thief")
hit(ann, bob, "Unmask")
check(defense(ann) == nil, `coups de couloir : rien ({tostring(defense(ann))})`)
hit(ann, bob, "Intruder")
check(defense(ann) == if_on(1), `frappé dans la boutique : 1 ({tostring(defense(ann))})`)
check(defense(bob) == nil, "rien pour le voleur")
hit(ann, bob, "Defend")
advance(299)
hit(ann, bob, "Defend")
check(defense(ann) == if_on(1), `même voleur avant 5 min : toujours 1 ({tostring(defense(ann))})`)
hit(ann, cid, "Defend")
check(defense(ann) == if_on(2), `autre voleur, en fuite : 2 ({tostring(defense(ann))})`)
advance(2)
hit(ann, bob, "Defend")
check(defense(ann) == if_on(3), `même voleur après 5 min : 3 ({tostring(defense(ann))})`)
leave(bob)
bob = join("Bob", nil, 7202)
advance(2)
hit(ann, bob, "Intruder")
check(defense(ann) == if_on(3), `parti et revenu : toujours 3 ({tostring(defense(ann))})`)

---------------------------------------------------------------- 4. objet repris au sol
-- Régressions : reprise pas comptée ; reprise d'un autre comptée ; deux points pour un même voleur ; reprise cassée.
section("4 objet repris")
advance(301)
local function drop(thief, id)
	Carry.Give(thief, { Kind = "PlayerItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", VictimUserId = ann.UserId })
	Carry.DropStolen(thief, id)
	flush()
end
drop(bob, "D1")
check(RobRules.Recover(cid, "D1") == false, "un autre joueur ne reprend pas")
check(defense(cid) == nil and defense(ann) == if_on(3), "aucun point pour un refus")
check(RobRules.Recover(ann, "D1") == true, "la propriétaire reprend son objet")
check(defense(ann) == if_on(4), `objet repris : 4 ({tostring(defense(ann))})`)
hit(ann, bob, "Defend")
check(defense(ann) == if_on(4), "même voleur frappé juste après : toujours 4")
check(RobRules.Recover(ann, "D1") == false and defense(ann) == if_on(4), "deuxième reprise refusée : toujours 4")

---------------------------------------------------------------- 5. serveur privé
-- Régression : deux amis dans un serveur privé qui montent au classement.
section("5 serveur privé")
advance(301)
Workspace:SetAttribute("WeeklyBoardTest", "Private")
flush()
hit(ann, bob, "Defend")
check(defense(ann) == if_on(4), `serveur privé : toujours 4 ({tostring(defense(ann))})`)
Workspace:SetAttribute("WeeklyBoardTest", "Public")
flush()

---------------------------------------------------------------- 6. écriture, rang, nouvelle semaine
-- Régressions : stat jamais écrite ; rang absent ; compteur pas remis à zéro le lundi ; récompense de rang donnée.
section("6 classement")
advance(WeeklyCfg.WriteInterval + WeeklyCfg.ReadInterval + 5)
local function stores()
	local list = {}
	for name, store in STORE do
		if string.sub(name, 1, 23) == "LeaderboardWeek_Defense" then
			table.insert(list, store)
		end
	end
	return list
end
local list = stores()
if ON then
	check(#list == 1 and list[1].data["7201"] == 4, "écrit dans le store de la semaine : 4")
	check(ann:GetAttribute("WeeklyDefenseRank") == 1 and cid:GetAttribute("WeeklyDefenseRank") == 0, "rang : Ann 1, Cid 0")
	check(STATUES.WeeklyDefense == 7201, "statue du n° 1 : Ann")
	check(BOARDS.WeeklyDefense.Title == "TOP DEFENDER WEEK" and BOARDS.WeeklyDefense.Text(4) == "4", "panneau : titre et « 4 »")
else
	check(#list == 0, "aucun store")
	check(ann:GetAttribute("WeeklyDefenseRank") == nil, "aucun attribut de rang")
end
Workspace:SetAttribute("WeeklyBoardTest", "Rollover")
flush()
advance(WeeklyCfg.WriteInterval + WeeklyCfg.ReadInterval + 5)
check(defense(ann) == if_on(0) and WS.ValueOf(ann, "WeeklyDefense") == 0, `nouvelle semaine : 0 ({tostring(defense(ann))})`)
check(DS.Get(ann).WeeklyBoard.Rewarded.WeeklyDefense == nil, "aucune récompense de rang")
hit(ann, bob, "Defend")
check(defense(ann) == if_on(1), `défense de la nouvelle semaine : 1 ({tostring(defense(ann))})`)
DS.Save(ann)
advance(3)
check(SAVED["Player_7201"].WeeklyBoard.Defense == if_on(1), "sauvegardé avec le profil")

---------------------------------------------------------------- 7. aura (client)
-- Régressions : aura montrée interrupteur éteint ; pas retirée à la fin de la série ; visible sur un joueur déguisé.
section("7 aura")
Players.LocalPlayer = ann
local Aura = clientModule("StealStreakAuraController")
Aura.Start()
flush()
local function fx(player)
	local n = 0
	for _, child in player.Character:GetDescendants() do
		if child.Name == "StealStreakFx" or child.Name == "FlameAtt" then
			n += 1
		end
	end
	return n
end
check(fx(cid) == 0, "sans palier : rien")
cid:SetAttribute("StealStreakTier", 1)
flush()
check(fx(cid) == (if AURA then 1 else 0), `palier 1 : repli ({fx(cid)})`)
cid:SetAttribute("StealStreakTier", 2)
flush()
check(fx(cid) == (if AURA then 1 else 0), "palier 2 : remplacé, pas cumulé")
cid:SetAttribute("Disguised", 1)
flush()
check(fx(cid) == 0, "déguisé : cachée")
cid:SetAttribute("Disguised", nil)
flush()
check(fx(cid) == (if AURA then 1 else 0), "déguisement fini : revenue")
local model = make("Model", { Name = "FX_StealStreak_3" }, ASSETS)
local head = make("Part", { Name = "Head" }, model)
make("Attachment", { Name = "FlameAtt" }, head)
cid:SetAttribute("StealStreakTier", 3)
flush()
check(cid.Character.Head:FindFirstChild("FlameAtt") ~= nil == AURA and fx(cid) == (if AURA then 1 else 0), "palier 3 : modèle livré, sur la tête")
cid:SetAttribute("StealStreakTier", nil)
flush()
check(fx(cid) == 0, "série finie : retirée")

summary(`banc streakdef (passe {PASS})`)

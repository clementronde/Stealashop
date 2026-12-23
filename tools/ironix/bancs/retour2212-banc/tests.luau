--!nocheck
-- Banc retour2212 (voir run.sh). Attentes en littéraux : 20 s entre deux sollicitations, 45 s après le premier encaissement,
-- 180 s entre deux offres (Cantin 15/12), 86 400 s par jour, textes vus par le joueur, gamepass ×2 Speed 19 R$ (id 2101984255).
local ON = SCENARIO ~= "off" and SCENARIO ~= "revenucoupe"
UserInputServiceStub.WindowFocusReleased, UserInputServiceStub.WindowFocused = newSignal(), newSignal()

WEEKLY = {}
SOURCES["stub/WeeklyLeaderboardService"] = [==[
local S = {}
function S.AddRobux(_player, price) table.insert(WEEKLY, price) end
return S
]==]
SOURCES["stub/PlayerTitleService"] = [==[
local S = {}
function S.Republish() end
return S
]==]
SOURCES["stub/WindowService"] = [==[
local S = {}
function S.OnBroken() return function() end end
return S
]==]
moduleScript(SERVICES, "PlayerTitleService", "stub/PlayerTitleService")
moduleScript(SERVICES, "WeeklyLeaderboardService", "stub/WeeklyLeaderboardService")
moduleScript(SERVICES, "WindowService", "stub/WindowService")
moduleScript(SERVICES, "GroupGiftService", "server/Services/GroupGiftService.luau")
moduleScript(SERVICES, "NotificationService", "server/Services/NotificationService.luau")
moduleScript(SERVICES, "FunnelService", "server/Services/FunnelService.luau")

SHOP = { opens = 0, tabs = {} }
SOURCES["stub/RobuxShopController"] = [==[
local Players = game:GetService("Players")
local S = {}
local function show()
	Players.LocalPlayer:FindFirstChild("PlayerGui"):FindFirstChild("UI_RobuxShop_v2").Enabled = true
end
function S.Open() SHOP.opens += 1 show() end
function S.OpenOn(tab) table.insert(SHOP.tabs, tab) show() return true end
return S
]==]
CHASED = false
SOURCES["stub/ChaseController"] = "return { IsChased = function() return CHASED end }"
for _, name in { "RobuxShopController", "ChaseController" } do
	moduleScript(CONTROLLERS, name, "stub/" .. name)
end
for _, name in { "StarterPackOfferController", "NotificationController", "HelpInviteController", "TreadmillAdController", "UnlockBannerController" } do
	moduleScript(CONTROLLERS, name, `client/Controllers/{name}.luau`)
end
local uiFolder = CONTROLLERS:FindFirstChild("UI") or folder(CONTROLLERS, "UI")
for _, name in { "HudMask", "OfferGate" } do
	if uiFolder:FindFirstChild(name) == nil then
		moduleScript(uiFolder, name, `client/Controllers/UI/{name}.luau`)
	end
end

-- AdService du client : une pub toujours disponible.
do
	local base = games.client
	games.client = {
		GetService = function(_self, name)
			if name == "AdService" then
				return {
					GetAdAvailabilityNowAsync = function()
						return { AdAvailabilityResult = "Enum.AdAvailabilityResult.IsAvailable" }
					end,
				}
			end
			return base:GetService(name)
		end,
		IsLoaded = base.IsLoaded,
		Loaded = base.Loaded,
	}
end

-- Essais gratuits : Roblox. TRIAL[UserId][passId] : essai en cours ; OWNERSHIP_FAILS : pannes restantes.
TRIAL = {}
OWNERSHIP_FAILS = 0
OWNERSHIP_CALLS = 0
OWNERSHIP_EMPTY = false -- réponse vide : ni acheté ni actif
local ownsBefore = MarketplaceStub.UserOwnsGamePassAsync
function MarketplaceStub.UserOwnsGamePassAsync(self, userId, passId)
	return ownsBefore(self, userId, passId) or (TRIAL[userId] ~= nil and TRIAL[userId][passId] == true)
end
function MarketplaceStub.GetPassOwnershipAsync(_self, player, passId)
	taskLib.wait(MARKET.ownsDelay) -- 0,1 s ; Roblox lent : comme UserOwnsGamePassAsync
	OWNERSHIP_CALLS += 1
	if OWNERSHIP_FAILS > 0 then
		OWNERSHIP_FAILS -= 1
		error("HTTP 500", 0)
	end
	if OWNERSHIP_EMPTY then
		return { Owned = false, Active = false }
	end
	local list = MARKET.owns[player.UserId]
	local owned = list ~= nil and list[passId] == true
	return { Owned = owned, Active = owned or (TRIAL[player.UserId] ~= nil and TRIAL[player.UserId][passId] == true) }
end

if SCENARIO == "vides" then
	PROD_SERVER = true -- serveur hors Studio : un moment sans MessageId n'est pas joué
elseif SCENARIO ~= "file" then
	days(10)
end
if SCENARIO == "file" then
	section("file commune (Shared/AutoOffer)")
	local Q = sharedModule("AutoOffer")
	check(Q.Turn("FreeGift", 0) and Q.Turn("UnlockBanner", 0), "rien à l'écran : chacun peut")
	Q.Want("StarterPack", true)
	check(not Q.Turn("FreeGift", 0) and not Q.Turn("UnlockBanner", 0) and Q.Turn("StarterPack", 0) and Q.Turn("Notifications", 0), "Starter Pack dû : passe avant Free Gift et bandeau, après les notifications")
	Q.Show("StarterPack", 100)
	check(Q.Current() == "StarterPack" and not Q.Turn("Notifications", 180) and Q.Turn("StarterPack", 101), "à l'écran : personne d'autre")
	Q.Hide("FreeGift", 105)
	check(Q.Current() == "StarterPack", "Hide d'une autre : sans effet")
	Q.Hide("StarterPack", 110)
	check(not Q.Turn("UnlockBanner", 129) and Q.Turn("UnlockBanner", 130), "20 s après la fermeture, pas avant")
	check(not Q.Turn("FreeGift", 279) and Q.Turn("FreeGift", 280), "deux offres : 180 s après l'ouverture de la première")
	Q.Want("FreeGift", true)
	check(Q.Turn("UnlockBanner", 200) and not Q.Turn("UnlockBanner", 280), "une offre pas encore permise ne bloque pas le bandeau ; permise, elle passe avant")
	Q.Reset()
	Q.Show("TreadmillAd", 0)
	check(not Q.Turn("UnlockBanner", 19) and Q.Turn("UnlockBanner", 20) and Q.Turn("FreeGift", 20), "carte du tapis : cède sa place après 20 s")
	Q.Show("FreeGift", 20)
	Q.Hide("TreadmillAd", 21)
	check(Q.Current() == "FreeGift", "la carte se retire sans rendre la place de l'autre")
	check(not Q.Turn("TreadmillAd", 100), "la carte ne prend la place de personne")
	Q.Reset()
	Q.Show("FreeGift", 1000)
	check(not Q.Turn("UnlockBanner", 1089) and not Q.Turn("UnlockBanner", 1090) and not Q.Turn("UnlockBanner", 1109) and Q.Turn("UnlockBanner", 1110), "jamais refermée : sa place est rendue après 90 s, l'offre suivante 20 s plus tard")
	section("heure du Starter Pack")
	check(Q.StarterDueAt(10, nil, false) == nil, "tuto en cours : jamais")
	check(Q.StarterDueAt(10, 300, false) == 300, "encaissé pendant le tuto : dès sa fin")
	check(Q.StarterDueAt(290, 300, false) == 335, "encaissé 10 s avant la fin : 45 s après l'encaissement")
	check(Q.StarterDueAt(320, 300, false) == 365, "encaissé après : 45 s après")
	check(Q.StarterDueAt(nil, 300, false) == 480, "jamais encaissé : 180 s après le tuto, comme avant")
	check(Q.StarterDueAt(nil, 300, true) == 345, "revenu : 45 s après l'arrivée")
	summary("scénario retour2212-file")
	return
end

local Features = sharedModule("Config/Features")
advance(1000)
startServer()
local Monetization = sharedModule("Config/Monetization")
local NOTIF = sharedModule("Config/Notifications")
local SPEED = Monetization.PassByKey.DoubleSpeed
local CASH = Monetization.PassByKey.DoubleCash
section("interrupteurs (" .. SCENARIO .. ")")
for _, name in { "OneOfferAtATime", "TomorrowGift", "NotificationAskAtGift", "ReturnNotifications", "StarterPackAfterCash", "SpeedOfferOnCatch", "PassTrials" } do
	check((Features[name] == true) == ON and Features[name .. "Dev"] ~= true, `{name} = {tostring(ON)}`)
end

local function profile(done)
	local data = newProfile8()
	data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
	data.BestHeistZone = 1
	data.Monetization = { Passes = {}, StarterPack = false, OpenNowCredit = 0 }
	data.Tutorial = { Step = if done then 13 else 4, Done = done }
	return data
end
local function toasts(player, pattern)
	return #notifies(player, pattern)
end

if SCENARIO == "essai" or SCENARIO == "off" then
	section("essai gratuit de ×2 Cash")
	local p = join("Essayeur", profile(true), 5001)
	advance(5)
	local before = MonetizationService.GetIncomeMultiplier(p)
	check(before == 1 and p:GetAttribute("PassDoubleCash") == nil, "sans rien : ×1")
	TRIAL[5001] = { [CASH.Id] = true }
	fireAs(p, "FunnelStep", "RobuxOpen", 0)
	finishPassPurchase(p, CASH.Id, true)
	advance(2)
	check(logCount("Essayeur : RobuxShop étape 4", nil, "server") == (if ON then 0 else 1), "entonnoir RobuxShop : un essai n'est pas « Bought »")
	check(p:GetAttribute("PassTrialDoubleCash") == (if ON then true else nil), "PassTrialDoubleCash : la boutique sait que c'est un essai")
	check(MonetizationService.GetIncomeMultiplier(p) == 2 and p:GetAttribute("PassDoubleCash") == true, "essai commencé : ×2 tout de suite")
	if ON then
		check(dataOf(p).Monetization.Passes.DoubleCash == nil, "rien dans le profil")
		check(#WEEKLY == 0, "rien au classement TOP ROBUX WEEK (0 R$ payé)")
		check(MonetizationService.GetTemporaryIncomeMultiplier(p) == 2, "×2 temporaire : retiré des gains hors ligne")
		check(MonetizationService.Gift.coveredBy(p, "DoubleCash") == nil, "en essai : un cadeau reste possible")
		OWNERSHIP_EMPTY = true
		advance(61)
		OWNERSHIP_EMPTY = false
		check(MonetizationService.GetIncomeMultiplier(p) == 2, "une seule réponse vide : l'essai reste")
		advance(75)
		check(MonetizationService.GetIncomeMultiplier(p) == 2, "Roblox le redit en essai : toujours là")
		TRIAL[5001] = nil
		advance(75)
		check(MonetizationService.GetIncomeMultiplier(p) == 1 and p:GetAttribute("PassDoubleCash") == nil and p:GetAttribute("PassTrialDoubleCash") == nil, "essai fini : ×1 en 75 s au plus, sans signal de Roblox")
		check(MonetizationService.GetTemporaryIncomeMultiplier(p) == 1, "plus rien de temporaire")
		section("acheté pendant un essai")
		TRIAL[5001] = { [CASH.Id] = true }
		finishPassPurchase(p, CASH.Id, true)
		advance(2)
		TRIAL[5001] = nil
		MARKET.owns[5001] = { [CASH.Id] = true }
		finishPassPurchase(p, CASH.Id, true)
		advance(130)
		check(MonetizationService.GetIncomeMultiplier(p) == 2, "acheté : ×2, pas ×4")
		check(#WEEKLY == 1 and WEEKLY[1] == CASH.Price, `compté une seule fois ({#WEEKLY})`)
		check(p:GetAttribute("PassTrialDoubleCash") == nil, "acheté : plus un essai pour la boutique")
		check(dataOf(p).Monetization.Passes.DoubleCash == true and MonetizationService.GetTemporaryIncomeMultiplier(p) == 1, "gardé dans le profil, plus temporaire")
		section("acheté sans signal vu par le serveur (réponse en retard)")
		local q = join("Retard", profile(true), 5002)
		TRIAL[5002] = { [CASH.Id] = true }
		finishPassPurchase(q, CASH.Id, true)
		advance(2)
		finishPassPurchase(q, CASH.Id, true) -- acheté, Roblox répond encore « essai »
		advance(1)
		MARKET.owns[5002] = { [CASH.Id] = true }
		advance(62)
		check(#WEEKLY == 2 and dataOf(q).Monetization.Passes.DoubleCash == true, `relecture : achat reconnu, compté une fois ({#WEEKLY})`)
		section("arrivée pendant un essai (retour après une panne)")
		TRIAL[5003] = { [SPEED.Id] = true }
		local r = join("Panne", profile(true), 5003)
		advance(5)
		check(r:GetAttribute("PassDoubleSpeed") == true and dataOf(r).Monetization.Passes.DoubleSpeed == nil, "essai repris : effet, rien de sauvegardé")
		leave(r)
		TRIAL[5003] = nil
		advance(2)
		local r2 = join("Panne", nil, 5003)
		advance(5)
		check(r2:GetAttribute("PassDoubleSpeed") == nil, "revenu après l'essai : plus d'effet")
		section("gamepass offert par un joueur, essai chez Roblox en plus")
		TRIAL[5005] = { [CASH.Id] = true }
		local gifted = profile(true)
		gifted.Monetization.GiftedPasses = { DoubleCash = true }
		local g = join("Cadeau", gifted, 5005)
		advance(5)
		check(MonetizationService.Gift.coveredBy(g, "DoubleCash") == "DoubleCash" and MonetizationService.GetTemporaryIncomeMultiplier(g) == 1, "il reste à lui : pas de 2e cadeau, rien de temporaire")
		TRIAL[5005] = nil
		advance(62)
		check(MonetizationService.GetIncomeMultiplier(g) == 2, "essai fini : son cadeau reste")
		section("VIP et ×2 Speed en essai : rien de durable")
		TRIAL[5006] = { [Monetization.PassByKey.VIP.Id] = true, [SPEED.Id] = true }
		local plain = join("Sans", profile(true), 5007)
		local v = join("Vip", profile(true), 5006)
		advance(5)
		check(v:GetAttribute("PassVIP") == true and math.abs(MonetizationService.GetIncomeMultiplier(v) - 1.15) < 1e-9, "VIP en essai : +15 % pendant la séance")
		check(math.abs(MonetizationService.GetTemporaryIncomeMultiplier(v) - 1.15) < 1e-9, `ses 15 % sont temporaires : retirés des gains hors ligne ({MonetizationService.GetTemporaryIncomeMultiplier(v)})`)
		local base = MonetizationService.SpeedPacks.gain(plain)
		check(v:GetAttribute("PassDoubleSpeed") == true and base ~= nil and MonetizationService.SpeedPacks.gain(v) == base, "pack de Speed (gardé à vie) : pas doublé par l'essai")
	else
		check(dataOf(p).Monetization.Passes.DoubleCash == true and #WEEKLY == 1, "coupé : compté comme un achat, comme avant")
		check(MonetizationService.GetTemporaryIncomeMultiplier(p) == 1 and OWNERSHIP_CALLS == 0, "coupé : aucun appel nouveau")
		TRIAL[5001] = nil
	end
	leave(p)
	advance(1)
end

if SCENARIO == "panne" then
	section("essai commencé pendant une panne, puis réponse vide")
	local p = join("Panne", profile(true), 5101)
	advance(5)
	TRIAL[5101] = { [CASH.Id] = true }
	OWNERSHIP_FAILS = 1e9
	finishPassPurchase(p, CASH.Id, true)
	advance(1)
	check(MonetizationService.GetIncomeMultiplier(p) == 2, "l'effet tout de suite, sans attendre les 3 essais de lecture")
	advance(14)
	-- C43 (23/12) : le doute est maintenant noté dans le profil, comme un doute (« Unsure », jamais true), pour que l'acheteur revenu
	-- pendant une autre panne garde son gamepass ; avant, ces contrôles exigeaient un profil vide pendant tout le doute.
	local function clean(when, note)
		check(MonetizationService.GetIncomeMultiplier(p) == 2 and p:GetAttribute("PassDoubleCash") == true, when .. " : effet donné")
		check(dataOf(p).Monetization.Passes.DoubleCash == note and #WEEKLY == 0, `{when} : noté {tostring(note)}, rien au classement`)
	end
	clean("panne", "Unsure")
	check(MonetizationService.GetTemporaryIncomeMultiplier(p) == 1 and MonetizationService.Gift.coveredBy(p, "DoubleCash") == "DoubleCash", "doute : compté en entier, comme un acheteur (packs, cadeaux)")
	advance(300)
	clean("panne de 5 min", "Unsure")
	OWNERSHIP_FAILS, OWNERSHIP_EMPTY = 0, true
	advance(200)
	clean("réponse vide, Roblox le dit pourtant possédé", "Unsure")
	OWNERSHIP_EMPTY = false
	advance(65)
	clean("Roblox répond « essai »", nil)
	check(p:GetAttribute("PassTrialDoubleCash") == true, "essai reconnu : achetable dans la boutique")
	TRIAL[5101] = nil
	advance(75)
	check(MonetizationService.GetIncomeMultiplier(p) == 1 and dataOf(p).Monetization.Passes.DoubleCash == nil, "essai fini : retiré")
	section("acheté pendant une panne")
	local q = join("Acheteur", profile(true), 5102)
	advance(5)
	OWNERSHIP_FAILS = 1e9
	MARKET.owns[5102] = { [CASH.Id] = true }
	finishPassPurchase(q, CASH.Id, true)
	advance(200)
	check(MonetizationService.GetIncomeMultiplier(q) == 2 and #WEEKLY == 0, "effet tout de suite, pas encore compté")
	OWNERSHIP_FAILS = 0
	advance(75)
	check(dataOf(q).Monetization.Passes.DoubleCash == true and #WEEKLY == 1, `Roblox répond « acheté » : gardé, compté une fois ({#WEEKLY})`)
	finishPassPurchase(q, CASH.Id, true)
	advance(130)
	check(#WEEKLY == 1, `jamais recompté ({#WEEKLY})`)
	section("vrai acheteur qui arrive pendant une panne")
	local old = profile(true)
	old.Monetization.Passes.DoubleSpeed = true
	MARKET.owns[5103] = { [SPEED.Id] = true }
	OWNERSHIP_FAILS = 1e9
	MARKET.owns[5103][CASH.Id] = true -- jamais vu possédé avant (autre jeu de sauvegarde, achat hors du jeu)
	local r = join("Ancien", old, 5103)
	advance(3)
	check(MonetizationService.GetIncomeMultiplier(r) == 2 and dataOf(r).Monetization.Passes.DoubleCash == "Unsure", "gamepass jamais vu : effet dès l'arrivée, gardé comme un doute (C43)")
	advance(197)
	check(r:GetAttribute("PassDoubleSpeed") == true and dataOf(r).Monetization.Passes.DoubleSpeed == true, "effet et cache d'avant gardés")
	check(MonetizationService.Gift.coveredBy(r, "DoubleSpeed") == "DoubleSpeed" and r:GetAttribute("PassTrialDoubleSpeed") == nil, "toujours à lui : pas de cadeau, « Owned » dans la boutique")
	finishPassPurchase(r, SPEED.Id, true) -- signal de fin d'achat envoyé sans achat : Roblox le disait déjà à lui à l'arrivée
	advance(5)
	OWNERSHIP_FAILS, OWNERSHIP_EMPTY = 0, true
	advance(300)
	check(r:GetAttribute("PassDoubleSpeed") == true and dataOf(r).Monetization.Passes.DoubleSpeed == true, "réponses vides : effet et cache gardés")
	OWNERSHIP_EMPTY = false
	advance(75)
	check(dataOf(r).Monetization.Passes.DoubleSpeed == true and #WEEKLY == 1, "confirmé : rien au classement (acheté avant cette séance, faux signal de fin d'achat compris)")
	summary("scénario retour2212-panne")
	return
end

if SCENARIO == "revenu" or SCENARIO == "revenucoupe" then
	-- C43 (23/12) : gamepass acheté ou essayé pendant que Roblox ne sait pas dire « acheté ou essai », puis retours pendant d'autres
	-- pannes. revenucoupe : PassTrials coupé, un essai compte comme un achat, comme avant le 22/12.
	local DisplayService = serverModule("DisplayService")
	local STANDS = Monetization.PassByKey.ExtraStands
	local BOTH = { CASH.Id, STANDS.Id }
	local doubt = if ON then "Unsure" else true
	local function pass(id, value) -- Roblox : possession par achat des deux gamepasses
		MARKET.owns[id] = if value then { [CASH.Id] = true, [STANDS.Id] = true } else {}
	end
	-- « lecture » : seul « acheté ou essai ? » est en panne ; « tout » : possession aussi ; nil : Roblox répond.
	local function outage(what)
		OWNERSHIP_FAILS = if what then 1e9 else 0
		for _, other in Monetization.Passes do
			MARKET.ownsFails[other.Id] = if what == "tout" then 1e9 else nil
		end
	end
	local function notes(p)
		local passes = dataOf(p).Monetization.Passes
		return passes.DoubleCash, passes.ExtraStands
	end
	local function noted(p, value)
		local a, b = notes(p)
		return a == value and b == value
	end
	local function bonus(p)
		local n = 0
		for key in dataOf(p).Display do
			if tonumber(key) >= 21 then
				n += 1
			end
		end
		return n
	end
	local function owned8(p) -- ses 8 canettes sont dans le profil : rien de perdu
		local n = 0
		for uid in dataOf(p).Items do
			if string.sub(uid, 1, 2) == "c-" then
				n += 1
			end
		end
		return n == 8
	end
	local base = 0 -- revenu de 4 canettes sans gamepass
	local function full(p, when) -- 8 objets au lieu de 4, ×2 : 4 fois le revenu sans gamepass
		check(p:GetAttribute("DisplaySlotsUnlocked") == 8 and bonus(p) == 4, `{when} : 8 présentoirs, 4 objets bonus exposés ({p:GetAttribute("DisplaySlotsUnlocked")}, {bonus(p)})`)
		check(base > 0 and p:GetAttribute("Income") == 4 * base, `{when} : 8 objets à ×2 ({p:GetAttribute("Income")} $/s, sans gamepass {base})`)
	end
	local function none(p, when)
		check(p:GetAttribute("DisplaySlotsUnlocked") == 4 and bonus(p) == 0 and owned8(p), `{when} : 4 présentoirs, les objets sont dans l'inventaire`)
		check(p:GetAttribute("Income") == base and noted(p, nil), `{when} : ×1, plus rien dans le profil`)
	end
	-- Première séance : boutique 1 (présentoirs bonus posés), 4 canettes ; les deux gamepasses pris, 4 canettes de plus exposées.
	local function first(name, id)
		local data = profile(true)
		data.Items, data.Display = {}, {}
		for index = 1, 4 do
			addItem(data, `c-{index}`, "Z1_CanetteDeSoda", index, 1)
		end
		local p = join(name, data, id)
		advance(5)
		base = p:GetAttribute("Income")
		check(p:GetAttribute("DisplaySlotsUnlocked") == 4 and base > 0, `{name} : 4 présentoirs au départ`)
		return p
	end
	local function take(p)
		for _, passId in BOTH do
			finishPassPurchase(p, passId, true)
		end
		advance(10)
		for index = 5, 8 do
			addItem(dataOf(p), `c-{index}`, "Z1_ChocolatDeDubai", nil, 1)
			DisplayService.PlaceItem(p, `c-{index}`, 16 + index)
		end
		advance(2)
	end
	local function again(p, name, id)
		leave(p)
		advance(5)
		return join(name, nil, id)
	end

	section("acheté, jamais confirmé ; retour avec Roblox lent")
	local p = first("Lent", 5201)
	pass(5201, true)
	outage("lecture")
	take(p)
	full(p, "achat")
	check(noted(p, doubt), `profil : {tostring(doubt)}`)
	local counted = if ON then 0 else 2
	check(#WEEKLY == counted, `classement : {counted}, comme avant ({#WEEKLY})`)
	MARKET.ownsDelay = 5
	outage(nil)
	p = again(p, "Lent", 5201)
	full(p, "Roblox lent, à l'arrivée")
	check(MonetizationService.GetTemporaryIncomeMultiplier(p) == 1, "gains hors ligne : compté en entier, comme tout doute")
	advance(3)
	full(p, "Roblox lent, avant la réponse")
	advance(120)
	full(p, "Roblox a répondu « acheté »")
	check(noted(p, true) and #WEEKLY == counted, `confirmé : gardé pour de bon, classement inchangé ({#WEEKLY})`)
	MARKET.ownsDelay = 0.1
	leave(p)

	section("acheté, jamais confirmé ; deux retours avec Roblox en panne, puis Roblox revenu")
	WEEKLY = {}
	SAVED["Player_5202"] = nil
	p = first("EnPanne", 5202)
	pass(5202, true)
	outage("lecture")
	take(p)
	outage("tout")
	p = again(p, "EnPanne", 5202)
	full(p, "panne, à l'arrivée")
	advance(300)
	full(p, "panne, 5 min après")
	p = again(p, "EnPanne", 5202)
	full(p, "panne, 2e retour")
	check(noted(p, doubt), `toujours {tostring(doubt)} dans le profil`)
	outage("lecture")
	advance(65)
	full(p, "Roblox le dit possédé, sans dire s'il est acheté")
	check(noted(p, doubt), `toujours {tostring(doubt)}`)
	outage(nil)
	advance(65)
	full(p, "Roblox revenu")
	check(noted(p, true) and #WEEKLY == counted, `confirmé : gardé pour de bon ({#WEEKLY})`)
	outage("tout")
	p = again(p, "EnPanne", 5202)
	full(p, "confirmé, puis une autre panne")
	check(noted(p, true), "un achat confirmé ne redevient jamais un doute")
	outage(nil)
	pass(5202, false) -- remboursé
	advance(65)
	none(p, "Roblox répond « pas possédé »")
	leave(p)

	local function trial(id, value)
		TRIAL[id] = if value then { [CASH.Id] = true, [STANDS.Id] = true } else nil
	end
	section("essai commencé pendant une panne : quatre départs et retours, jamais définitif")
	WEEKLY = {}
	p = first("Essai", 5203)
	trial(5203, true)
	outage("lecture")
	take(p)
	full(p, "essai pris pendant la panne")
	trial(5203, false) -- un essai dure une séance (doc Roblox)
	outage("tout")
	for trip = 1, 4 do
		p = again(p, "Essai", 5203)
		advance(130)
		full(p, `panne, retour {trip} : Roblox muet, effet gardé`)
		check(noted(p, doubt) and #WEEKLY == counted, `retour {trip} : profil {tostring(doubt)}, classement inchangé`)
	end
	outage("lecture")
	p = again(p, "Essai", 5203)
	advance(3)
	none(p, "Roblox dit « pas possédé » à l'arrivée : fini en 3 s, « acheté ou essai ? » encore en panne")
	outage("tout")
	p = again(p, "Essai", 5203)
	advance(130)
	none(p, "revenu dans une nouvelle panne : rien ne revient")
	leave(p)
	outage(nil)

	section("essai commencé pendant une panne, Roblox revient pendant la séance suivante")
	p = first("Seance", 5204)
	trial(5204, true)
	outage("lecture")
	take(p)
	trial(5204, false)
	outage("tout")
	p = again(p, "Seance", 5204)
	advance(30)
	full(p, "Roblox muet")
	outage(nil)
	advance(62)
	none(p, "Roblox revenu : fini en 62 s au plus, sans repartir")
	leave(p)

	if ON then
		section("Roblox répond « essai » : la note part tout de suite")
		p = first("Certain", 5205)
		trial(5205, true)
		outage("lecture")
		take(p)
		check(noted(p, "Unsure"), "doute noté")
		outage(nil)
		advance(62)
		full(p, "essai reconnu : effet gardé")
		check(noted(p, nil) and p:GetAttribute("PassTrialExtraStands") == true, "essai certain : plus rien dans le profil")
		outage("lecture")
		advance(130)
		check(noted(p, nil), "essai certain, puis panne : toujours rien de noté")
		trial(5205, false)
		outage("tout")
		p = again(p, "Certain", 5205)
		advance(5)
		none(p, "essai certain, retour en panne : pas d'effet")
		leave(p)
		outage(nil)
		section("revenu avec la note, Roblox le dit encore en essai à la fin d'un achat")
		p = first("Encore", 5206)
		trial(5206, true)
		outage("lecture")
		take(p)
		outage("tout")
		p = again(p, "Encore", 5206)
		advance(20)
		outage(nil)
		finishPassPurchase(p, CASH.Id, true)
		advance(1)
		check(dataOf(p).Monetization.Passes.DoubleCash == nil and p:GetAttribute("PassTrialDoubleCash") == true, "« essai » : la note part sans attendre la relecture de l'arrivée")
		leave(p)
		trial(5206, false)
	end

	if ON then
		local function certain(name, id) -- essai certain, puis « acheté ou essai ? » en panne
			WEEKLY = {}
			local player = first(name, id)
			trial(id, true)
			take(player)
			full(player, "essai certain")
			check(noted(player, nil) and player:GetAttribute("PassTrialDoubleCash") == true, "essai certain : rien de noté")
			outage("lecture")
			return player
		end
		section("essai certain, puis vrai achat pendant une panne, retour en panne")
		p = certain("EssaiAchat", 5211)
		pass(5211, true)
		trial(5211, false)
		for _, passId in BOTH do
			finishPassPurchase(p, passId, true)
		end
		advance(1) -- parti avant la fin des 3 lectures (4,3 s)
		check(noted(p, "Unsure") and p:GetAttribute("PassTrialDoubleCash") == nil, "achat pendant l'essai, Roblox muet : un doute, noté tout de suite")
		outage("tout")
		p = again(p, "EssaiAchat", 5211)
		full(p, "retour en panne")
		check(noted(p, "Unsure") and MonetizationService.Gift.coveredBy(p, "DoubleCash") == "DoubleCash", "toujours un doute, cadeau refusé")
		outage(nil)
		advance(65)
		full(p, "Roblox revenu")
		check(noted(p, true) and #WEEKLY == 0, `achat vu : gardé pour de bon ; confirmé dans une autre séance, pas au classement, comme avant ({#WEEKLY})`)
		leave(p)
		section("essai certain, puis vrai achat pendant une panne, confirmé dans la même séance")
		p = certain("EssaiSeance", 5212)
		pass(5212, true)
		trial(5212, false)
		for _, passId in BOTH do
			finishPassPurchase(p, passId, true)
		end
		advance(130)
		check(noted(p, "Unsure") and #WEEKLY == 0, "panne : un doute, pas encore compté")
		outage(nil)
		advance(65)
		check(noted(p, true) and #WEEKLY == 2, `Roblox revenu : gardé, les deux achats comptés une fois ({#WEEKLY})`)
		leave(p)
		section("essai certain, panne, aucun achat")
		p = certain("SansAchat", 5213)
		advance(300)
		check(noted(p, nil) and p:GetAttribute("PassTrialDoubleCash") == true, "essai prolongé dans la panne : jamais noté")
		outage("tout")
		p = again(p, "SansAchat", 5213)
		advance(5)
		none(p, "retour en panne : pas d'effet")
		leave(p)
		outage(nil)
		section("essai certain, signal de fin d'achat relancé pendant une panne, aucun achat")
		p = certain("Relance", 5214)
		finishPassPurchase(p, CASH.Id, true)
		finishPassPurchase(p, STANDS.Id, true)
		advance(130)
		check(noted(p, "Unsure"), "peut-être un achat : un doute")
		outage(nil)
		advance(62)
		check(noted(p, nil) and p:GetAttribute("PassTrialDoubleCash") == true and #WEEKLY == 0, "Roblox répond « essai » : la note part en 62 s au plus, rien de compté")
		outage("lecture")
		finishPassPurchase(p, CASH.Id, true)
		finishPassPurchase(p, STANDS.Id, true)
		advance(1)
		trial(5214, false)
		outage("tout")
		for trip = 1, 3 do
			p = again(p, "Relance", 5214)
			advance(130)
			check(noted(p, "Unsure"), `retour {trip} en panne : un doute, jamais true`)
		end
		outage("lecture")
		p = again(p, "Relance", 5214)
		advance(3)
		none(p, "Roblox dit « pas possédé » à l'arrivée : fini en 3 s")
		outage("tout")
		p = again(p, "Relance", 5214)
		advance(5)
		none(p, "nouvelle panne : rien ne revient")
		leave(p)
		outage(nil)

		section("gamepass offert pendant un doute, puis Roblox répond « rien »")
		p = first("OffertDoute", 5215)
		trial(5215, true)
		outage("lecture")
		take(p)
		check(noted(p, "Unsure"), "doute noté")
		local offer = nil
		for _, gift in Monetization.Gifts.Offers do
			if gift.Kind == "Pass" and gift.Key == "DoubleCash" then
				offer = gift
			end
		end
		MonetizationService.Gift.grant(p, dataOf(p), offer)
		trial(5215, false)
		outage(nil)
		advance(75)
		check(noted(p, nil), "« rien » deux fois : la note part, en 75 s au plus")
		check(dataOf(p).Monetization.GiftedPasses.DoubleCash == true and MonetizationService.GetIncomeMultiplier(p) == 2 and p:GetAttribute("PassDoubleCash") == true, "son cadeau reste")
		check(p:GetAttribute("PassExtraStands") == nil, "le gamepass pas offert est retiré")
		leave(p)
	end

	section("essai pendant une panne, retour en panne, puis vrai achat")
	WEEKLY = {}
	p = first("Achete", 5207)
	trial(5207, true)
	outage("lecture")
	take(p)
	trial(5207, false)
	outage("tout")
	p = again(p, "Achete", 5207)
	advance(20)
	outage(nil)
	pass(5207, true)
	finishPassPurchase(p, CASH.Id, true)
	finishPassPurchase(p, CASH.Id, true)
	advance(130)
	check(dataOf(p).Monetization.Passes.DoubleCash == true and MonetizationService.GetIncomeMultiplier(p) == 2, "acheté : ×2, gardé pour de bon")
	local cash = 0
	for _, price in WEEKLY do
		cash += if price == CASH.Price then 1 else 0
	end
	check(cash == 1, `×2 Cash compté une fois au classement ({cash})`)
	leave(p)

	section("gamepass offert par un joueur : inchangé")
	WEEKLY = {}
	local data = profile(true)
	data.Monetization.GiftedPasses = { DoubleCash = true }
	data.Monetization.Passes = { DoubleCash = doubt }
	outage("tout")
	p = join("Offert", data, 5208)
	advance(20)
	check(MonetizationService.GetIncomeMultiplier(p) == 2 and MonetizationService.Gift.coveredBy(p, "DoubleCash") == "DoubleCash", "panne : à lui, pas de 2e cadeau")
	outage(nil)
	trial(5208, true)
	finishPassPurchase(p, CASH.Id, true)
	advance(5)
	check(p:GetAttribute("PassTrialDoubleCash") == nil and #WEEKLY == 0, `son cadeau n'est ni un essai ni un achat ({#WEEKLY})`)
	trial(5208, false)
	advance(200)
	check(MonetizationService.GetIncomeMultiplier(p) == 2 and dataOf(p).Monetization.GiftedPasses.DoubleCash == true, "Roblox répond « pas possédé » : son cadeau reste")
	leave(p)
	outage("tout")
	data = profile(true)
	data.Monetization.GiftedPasses = { DoubleCash = true }
	data.Monetization.Passes = { DoubleCash = doubt }
	p = join("OffertAchete", data, 5209)
	advance(20)
	outage(nil)
	pass(5209, true)
	finishPassPurchase(p, CASH.Id, true)
	advance(130)
	check(#WEEKLY == 0, `déjà à lui par un cadeau : un achat n'est pas compté, comme avant ({#WEEKLY})`)
	leave(p)

	section("doute noté, PassTrials changé depuis, puis achat")
	outage("tout")
	data = profile(true)
	data.Monetization.Passes = { DoubleCash = "Unsure" }
	p = join("Bascule", data, 5210)
	advance(20)
	check(MonetizationService.GetIncomeMultiplier(p) == 2, "panne : effet gardé, interrupteur allumé ou coupé")
	outage(nil)
	pass(5210, true)
	finishPassPurchase(p, CASH.Id, true)
	advance(5)
	check(#WEEKLY == 1 and dataOf(p).Monetization.Passes.DoubleCash == true, `achat compté une fois, gardé pour de bon ({#WEEKLY})`)
	leave(p)
	summary("scénario retour2212-" .. SCENARIO)
	return
end

if SCENARIO == "notifs" or SCENARIO == "vides" or SCENARIO == "off" then
	section("départ avec l'objet offert encore verrouillé")
	local gift = Tutorial.V5.Gift.ItemId
	local giftName = Items.ById[gift].DisplayName
	local data = profile(true)
	data.Tutorial.Gifts = { EndGift = true }
	data.Offline = { LastSeenAt = 0, Income = 100 }
	local p = join("Partant", data, 6001)
	advance(3)
	local d = dataOf(p)
	local unlockAt = math.floor(now()) + 600
	d.Items.cadeau = { Id = gift, AntiTheft = true, UnlockAt = unlockAt }
	d.Offline.Income = 100
	leave(p)
	advance(1)
	local unlocked, daily, full = ROWS["GiftUnlocked:6001"], ROWS["DailyReady:6001"], ROWS["OfflineFull:6001"]
	if SCENARIO == "notifs" then
		check(unlocked ~= nil and unlocked.at == unlockAt and unlocked.value.p.item == giftName, `GiftUnlocked à l'heure du déverrouillage, nom « {giftName} »`)
		check(daily ~= nil and daily.value.p.gift ~= nil, `DailyReady planifié ({tostring(daily and daily.value.p.gift)})`)
		check(daily ~= nil and daily.at - unlockAt > 86400, "un jour plein entre les deux (Roblox : une par jour)")
		check(full == nil, "gains hors ligne : cèdent leur place ce jour-là")
		local back = join("Partant", nil, 6001)
		advance(1)
		check(ROWS["GiftUnlocked:6001"] == nil and ROWS["DailyReady:6001"] == nil, "revenu : tout est retiré")
		dataOf(back).Items.cadeau.UnlockAt = math.floor(now()) - 5
		local left = math.floor(now())
		leave(back)
		advance(1)
		daily = ROWS["DailyReady:6001"]
		check(ROWS["GiftUnlocked:6001"] == nil, "objet déjà déverrouillé : pas de GiftUnlocked")
		check(daily ~= nil and daily.at // 86400 == left // 86400 + 1, "DailyReady le jour UTC suivant")
		local q = join("Tuto", profile(false), 6002)
		advance(2)
		leave(q)
		advance(1)
		check(ROWS["DailyReady:6002"] == nil, "tuto pas fini : pas de cadeau du jour, pas de notification")
		section("NotificationService.Plan")
		local plan = serverModule("NotificationService").Plan
		local day = 100 * 86400
		local a, o = plan(day + 3600, nil, nil)
		check(a == day + 86400 + 3600 and o == nil, "rien d'autre : 24 h après le départ")
		a, o = plan(day + 3600, nil, day + 7200)
		check(a == day + 7200 + 86400 + 300 and o == day + 7200, "gains hors ligne d'abord, cadeau un jour après")
		a, o = plan(day + 86000, nil, day + 86000 + 8 * 3600)
		check(o ~= nil and a > o + 86400 and a < day + 2 * 86400 or o == nil and a < day + 2 * 86400, "jamais au-delà du jour UTC suivant")
		a, o = plan(day + 86000, day + 86000 + 900, nil)
		check(a < day + 2 * 86400 and o == nil, "tard le soir : cadeau avant la fin du jour suivant")
	else
		check(unlocked == nil and daily == nil, "aucune des deux notifications")
		check(full ~= nil and full.value.p.amount ~= nil or NOTIF.Moments.OfflineFull.MessageId == "", "gains hors ligne planifiés comme avant")
	end
	check(NOTIF.Moments.GiftUnlocked.MessageId == "" and NOTIF.Moments.DailyReady.MessageId == "", "MessageId vides : à créer par Cantin")
	check(#NOTIF.Moments.GiftUnlocked.Text <= 99 and #NOTIF.Moments.DailyReady.Text <= 99, "textes de 99 caractères au plus (Roblox)")
	if SCENARIO ~= "off" then
		summary("scénario retour2212-" .. SCENARIO)
		return
	end
end
if SCENARIO == "essai" then
	summary("scénario retour2212-essai")
	return
end

------------------------------------------------------------------------------ client
local isNew = SCENARIO == "nouveau" or SCENARIO == "off" or SCENARIO == "accord"
local data = profile(not isNew)
if not isNew then
	data.Monetization.StarterAutoShown = SCENARIO ~= "ecran"
	data.TomorrowTold = 1
	data.NotificationAsked = 1
end
local p = join("Visiteur", data, 4001)
if isNew then
	p:SetAttribute("TutorialStep", 4)
end
advance(1.5)
buildUi(p)
local pgui = p:FindFirstChild("PlayerGui")
local shopGui = make("ScreenGui", { Name = "UI_RobuxShop_v2", Enabled = false }, nil)
shopGui:SetAttribute("ScreenGroup", "Menu")
shopGui.Parent = pgui
local help = make("ScreenGui", { Name = "UI_HelpInvite", Enabled = false }, nil)
local card = make("Frame", { Name = "Card" }, help)
local message = make("TextLabel", { Name = "Message", Text = "" }, card)
local invite = make("TextButton", { Name = "InviteButton", Text = "", Visible = true }, card)
local close = make("TextButton", { Name = "CloseButton", Text = "" }, card)
local speedButton, speedAmount = nil, nil
if SCENARIO == "bouton" then
	speedButton = make("TextButton", { Name = "SpeedButton", Text = "", Visible = false }, card)
	speedAmount = make("TextLabel", { Name = "Amount", Text = "" }, make("Frame", { Name = "Price" }, speedButton))
end
help.Parent = pgui
local ad = nil
if SCENARIO == "tapis" or SCENARIO == "off" then
	ad = make("ScreenGui", { Name = "UI_TreadmillAd", Enabled = false }, nil)
	make("Frame", { Name = "AdCard" }, ad)
	ad.Parent = pgui
end
local banner = nil
if SCENARIO == "ecran" then
	local gui = make("ScreenGui", { Name = "UI_NextPurchase", Enabled = true }, nil)
	banner = make("Frame", { Name = "Banner", Visible = false, Position = UDim2.fromScale(0.5, 0.1) }, gui)
	for _, name in { "Title", "ItemName", "Price" } do
		make("TextLabel", { Name = name, Text = "", TextBounds = Vector2.new(40, 10), Position = UDim2.fromScale(0, 0) }, banner)
	end
	make("TextButton", { Name = "BuyButton", Text = "" }, banner)
	make("TextButton", { Name = "CloseButton", Text = "" }, banner)
	gui.Parent = pgui
end
OPTIN.can = SCENARIO ~= "accord"
games.client.PlaceId = 4242
local t0 = now()
startClient(p)
advance(1)
local HudMask = requireModule(uiFolder:FindFirstChild("HudMask"), "client")
local Rewards = clientModule("RewardsController")
local function at(seconds)
	local left = t0 + seconds - now()
	if left > 0 then
		advance(left)
	end
end
local function giftOpen()
	return UI.screen.Enabled == true and Rewards.GetState().Open == true
end

if SCENARIO == "accord" then
	section("accord refusé d'avance par Roblox, puis redemandé")
	dataOf(p).Tutorial.Done = true
	p:SetAttribute("TutorialStep", 0)
	at(30)
	check(p:GetAttribute("NotificationAsk") == "Now" and OPTIN.prompts == 0, "due, mais Roblox ne montre pas la fenêtre")
	check(dataOf(p).NotificationAsked == nil, "pas notée : jamais montrée")
	leave(p)
	advance(1)
	local again = join("Visiteur", nil, 4001)
	advance(70)
	check(again:GetAttribute("NotificationAsk") == "Now", "séance suivante : redemandée")
	fireAs(again, "NotificationPrompted")
	advance(1)
	check(type(dataOf(again).NotificationAsked) == "number", "montrée : notée")
	leave(again)
	advance(1)
	again = join("Visiteur", nil, 4001)
	advance(70)
	check(again:GetAttribute("NotificationAsk") == nil, "déjà montrée : plus jamais")
	local early = join("Pressé", profile(false), 4002)
	fireAs(early, "NotificationPrompted")
	advance(1)
	check(dataOf(early).NotificationAsked == nil, "remote envoyé sans demande due : rien de noté")
elseif SCENARIO == "ecran" then
	section("écran détruit, bandeau affiché")
	local Q = sharedModule("AutoOffer", "client")
	p:SetAttribute("Cash", 1e6)
	at(5)
	check(banner.Visible and Q.Current() == "UnlockBanner", `bandeau « Unlock » affiché ({tostring(Q.Current())})`)
	banner.Parent:Destroy()
	advance(1)
	check(Q.Current() == nil, "écran détruit : sa place est rendue")
	at(75)
	check(p:GetAttribute("StarterPackAutoOpen") == true and SHOP.opens == 1, `le Starter Pack s'ouvre à son heure ({SHOP.opens})`)
	shopGui.Enabled = false
	section("conseil après une capture, carte absente ou en erreur")
	local store = make("Part", { Name = "Store1", CFrame = CFrame.new(Vector3.new(0, 0, 0)) }, Workspace)
	store:SetAttribute("Zone", 1)
	addTag(store, "NPCStore")
	p:SetAttribute("Damage", 0)
	local Help = clientModule("HelpInviteController")
	local shows, show = 0, Help.Show
	local function catch(broken) -- cassée, sinon l'écran part pendant l'attente du tour
		advance(200)
		Help.Show = function(kind)
			shows += 1
			if broken then
				error("carte cassée", 0)
			end
			return show(kind)
		end
		sharedModule("Net/Net").Server.CatchScene:Fire(p, false)
		flush()
		if not broken then
			help:Destroy()
		end
		advance(30)
	end
	catch(true)
	check(shows == 1 and Q.Current() == nil, `erreur dans la carte : place rendue ({shows}, {tostring(Q.Current())})`)
	catch(false)
	check(shows == 2 and Q.Current() == nil, `écran absent : place rendue ({shows}, {tostring(Q.Current())})`)
elseif isNew then
	section("tuto en cours")
	p:SetAttribute("CashCollected", 60) -- premier encaissement, pendant le tuto (attribut de DisplayService)
	at(100)
	check(SHOP.opens == 0 and OPTIN.prompts == 0 and toasts(p, "Tomorrow") == 0, "tuto : ni offre, ni demande, ni message")
	check(p:GetAttribute("NotificationAsk") == (if ON then "Soon" else nil), "demande d'accord pas encore due")
	check(p:GetAttribute("StarterPackAutoOpen") == nil, "Starter Pack pas dû")
	section("fin du tuto")
	dataOf(p).Tutorial.Done = true
	p:SetAttribute("TutorialStep", 0)
	at(104)
	if ON then
		check(toasts(p, "Claim your daily gift! Tomorrow: Zone 3 item!") == 1, "« Tomorrow: Zone 3 item! » dès que le J1 est réclamable")
		check(type(dataOf(p).TomorrowTold) == "number" and dataOf(p).NotificationAsked == nil, "message noté ; l'accord, pas avant sa fenêtre")
		at(110)
		check(type(dataOf(p).NotificationAsked) == "number", "accord noté avec sa fenêtre : une fois")
		check(OPTIN.prompts == 1 and SHOP.opens == 0, "demande d'accord au moment du cadeau, avant toute offre")
		check(p:GetAttribute("StarterPackAutoOpen") == true, "Starter Pack dû (encaissé plus de 45 s avant)")
		at(120)
		check(SHOP.opens == 0, "il attend que la fenêtre de Roblox soit fermée")
		closeOptIn()
		at(138)
		check(SHOP.opens == 0, "18 s après : pas encore")
		p:SetAttribute("Carrying", "ITM_Test")
		at(150)
		check(SHOP.opens == 0, "objet porté : rien")
		p:SetAttribute("Carrying", nil)
		CHASED = true
		at(155)
		check(SHOP.opens == 0, "poursuivi : rien")
		CHASED = false
		HudMask.Push("Film", {})
		at(160)
		check(SHOP.opens == 0, "film (masque du HUD) : rien")
		HudMask.Pop("Film")
		at(162)
		check(SHOP.opens == 1 and shopGui.Enabled, "libre : Starter Pack")
		check(#MARKET.prompts == 0, "aucune fenêtre d'achat sans clic")
	else
		check(toasts(p, "Tomorrow") == 0 and dataOf(p).TomorrowTold == nil and dataOf(p).NotificationAsked == nil, "coupé : ni message ni note")
		at(200)
		check(OPTIN.prompts == 0 and SHOP.opens == 0, "coupé : rien à 3 min 20")
		at(245)
		check(OPTIN.prompts == 1, "coupé : accord demandé à 4 min, comme avant")
		at(290)
		check(SHOP.opens == 1, "coupé : Starter Pack 3 min après le tuto, comme avant")
	end
	shopGui.Enabled = false
	if ad then
		p:SetAttribute("TrainingMachine", "Treadmill")
		advance(1)
		check(ad.Enabled, "coupé : carte du tapis tout de suite, sans file")
		p:SetAttribute("TrainingMachine", nil)
	end
	at(1200)
	check(OPTIN.prompts == 1 and SHOP.opens == 1, "20 min : jamais une 2e fois")
	check(giftOpen(), "Free Gift à son tour")
	section("entonnoir ZoneTwo")
	local function funnel(name)
		return logCount("Visiteur : " .. name, nil, "server")
	end
	check(funnel("ZoneTwo étape 1") == 1 and funnel("ZoneTwo étape 2") == 0, "tuto fini noté, Speed pas encore")
	p:SetAttribute("ShownSpeed", sharedModule("Config/Zones")[2].SpeedRequired)
	advance(1)
	check(funnel("ZoneTwo étape 2") == 1 and funnel("ZoneTwo étape 3") == 0, "Speed du panneau de la zone 2 : étape 2")
	advance(5)
	check(funnel("ZoneTwo étape 2") == 1, "une seule fois")
elseif SCENARIO == "tapis" then
	section("carte de la pub du tapis")
	p:SetAttribute("TrainingMachine", "Treadmill")
	at(5)
	check(ad.Enabled, "seule : montrée")
	p:SetAttribute("NotificationAsk", "Now")
	at(18)
	check(ad.Enabled and OPTIN.prompts == 0, "20 s à l'écran avant de céder")
	at(26)
	check(not ad.Enabled and OPTIN.prompts == 1, "la demande d'accord prend sa place, jamais les deux")
	p:SetAttribute("AdSpeedX2EndsAt", Workspace:GetServerTimeNow() + 5)
	advance(1)
	check(ad.Enabled, "boost en cours : le Timer se montre toujours")
	advance(7)
	check(not ad.Enabled, "boost fini : elle attend de nouveau")
	closeOptIn()
	local closedAt = now()
	advance(18)
	check(not ad.Enabled, "18 s après la fermeture : pas encore")
	advance(closedAt + 23 - now())
	check(ad.Enabled, "20 s après : elle revient")
	p:SetAttribute("TrainingMachine", nil)
	advance(1)
	check(not ad.Enabled, "descendu du tapis : cachée")
else
	section("attrapé en zone 2, Speed sous le panneau")
	local Zones = sharedModule("Config/Zones")
	for zone = 1, 2 do
		local store = make("Part", { Name = "Store" .. zone, CFrame = CFrame.new(Vector3.new(if zone == 2 then 10 else 500, 0, 0)) }, Workspace)
		store:SetAttribute("Zone", zone)
		addTag(store, "NPCStore")
	end
	p:SetAttribute("Damage", 1e9)
	p:SetAttribute("ShownSpeed", Zones[2].SpeedRequired)
	at(20)
	local function catch()
		sharedModule("Net/Net").Server.CatchScene:Fire(p, false)
		flush()
	end
	catch()
	at(40)
	check(#SHOP.tabs == 0 and not help.Enabled, "Speed du panneau atteinte : pas d'offre")
	p:SetAttribute("ShownSpeed", Zones[2].SpeedRequired - 1)
	catch()
	advance(6)
	if SCENARIO == "capture" then
		check(#SHOP.tabs == 1 and SHOP.tabs[1] == "Gamepasses" and shopGui.Enabled, "sans bouton de Clément : sa boutique, onglet Gamepasses")
		check(not help.Enabled, "à la place du conseil, pas en plus")
		check(#MARKET.prompts == 0, "aucune fenêtre d'achat sans clic")
		shopGui.Enabled = false
	else
		check(help.Enabled and speedButton.Visible and not invite.Visible, "carte de Clément avec SpeedButton")
		check(speedAmount.Text == "19", `prix « 19 » (lu « {speedAmount.Text} »)`)
		check(#MARKET.prompts == 0, "aucune fenêtre d'achat sans clic")
		click(speedButton)
		check(#MARKET.prompts == 1 and MARKET.prompts[1].kind == "GamePass" and MARKET.prompts[1].id == SPEED.Id and SPEED.Price == 19, "clic : le gamepass ×2 Speed à vie, 19 R$")
		advance(1)
		check(not help.Enabled, "carte fermée")
	end
	advance(120)
	catch()
	advance(6)
	check(#SHOP.tabs <= 1 and help.Enabled and invite.Visible and string.find(message.Text, "Invite a friend", 1, true) ~= nil, "2e capture : le conseil d'avant, plus l'offre (une fois par séance)")
	check(speedButton == nil or not speedButton.Visible, "bouton d'offre caché sur le conseil")
	section("fenêtre ouverte par le joueur")
	shopGui.Enabled = true
	advance(1)
	check(shopGui.Enabled and not help.Enabled, "elle passe toujours : la carte s'efface")
	shopGui.Enabled = false
end
summary(`scénario retour2212-{SCENARIO}`)

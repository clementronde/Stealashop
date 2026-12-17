-- Banc bulle1 (lot BULLE-1) : « /bubble <N> » force la ×N de la prochaine bulle du tapis ; le reste est le vrai code.
-- Attentes en littéraux : tapis niveau 3 = 8 par seconde (Formulas.TreadmillGain du harnais : 2^3), rythme du tapis coupé
-- (aucun LiveFeatures dans ce banc) : une bulle ×N prise donne tout de suite 8 × N (×10 : 80 ; ×2 : 16) ; durée de vie d'une
-- bulle 6 s (Config/Bubbles.Lifetime), premier intervalle 4 s (Random simulé : SpawnMin). Joueurs : alice (UserId 1, dans
-- Config/Admin.UserIds), bob (2, pas admin), carol (3, admin par rang de groupe seulement : pas dans UserIds).
local FRAME = 1 / 20

Enum.EasingStyle = { Back = { Name = "Back" }, Quad = { Name = "Quad" }, Linear = { Name = "Linear" } }
Enum.EasingDirection = { In = { Name = "In" }, Out = { Name = "Out" } }
Color3 = {
	fromHex = function(hex)
		return { hex = hex }
	end,
	new = function(r, g, b)
		return { r = r, g = g, b = b }
	end,
}
Random = {
	new = function()
		return {
			NextNumber = function(_, a, _b)
				return a
			end,
		}
	end,
}

-- Environnement simulé (relu à chaque appel par le vrai code) ----------------------------------------------------------
STUDIO, ISDEV, ISDEVLIKE, GAMEID = true, false, false, 0
local FEATURES = { BubbleSevenPaid = true, BubbleTrigger = false, BubbleTriggerDev = true }
local ADMIN_CFG = { UserIds = { 1 } }
local GAMEENV = {}
setmetatable(GAMEENV, {
	__index = function(_, k)
		if k == "IsDev" then
			return ISDEV
		elseif k == "IsDevLike" or k == "IsTest" then
			return ISDEVLIKE
		elseif k == "GameId" then
			return GAMEID
		elseif k == "DevGameId" then
			return 10774974820
		end
		return nil
	end,
})
GAMEID = 0
local ADMINS = {}
local MARKET = {}
local MONETIZATION = {
	BubblesPaid = { Live = false, ByKey = { Bubble7 = { Id = 777, Price = 77 } } },
	PurchasesBlocked = function()
		return false
	end,
}
RunService.IsStudio = function()
	return STUDIO
end

local config = ReplicatedStorage.Shared.Config
local function stubModule(name, parent, value)
	local m = newInst("ModuleScript", name, parent)
	m._value = value
	return m
end
stubModule("Features", config, FEATURES)
stubModule("Admin", config, ADMIN_CFG)
stubModule("GameEnv", config, GAMEENV)
stubModule("Monetization", config, MONETIZATION)
local services = game:FindFirstChild("Services")
stubModule("AdminService", services, {
	IsAdmin = function(p)
		return ADMINS[p] == true
	end,
})
ReplicatedStorage.WaitForChild = function(self, name)
	return self[name]
end

local textChat = newInst("TextChatService", "TextChatService", game)
local realNew = Instance.new
Instance.new = function(class)
	local o = realNew(class)
	if class == "TextChatCommand" then
		o.Triggered = newSignal()
	end
	return o
end
local services_get = rawget(game, "GetService")
rawset(game, "GetService", function(self, n)
	if n == "TextChatService" then
		return textChat
	elseif n == "MarketplaceService" then
		return {
			PromptProductPurchase = function(_, p, id)
				table.insert(MARKET, { p, id })
			end,
		}
	end
	return services_get(self, n)
end)
Players.GetPlayerByUserId = function(_, id)
	for _, p in PLAYERS do
		if p.UserId == id then
			return p
		end
	end
	return nil
end

local NetStub = requireModule(ReplicatedStorage.Shared.Net.Net)
SPAWNS, GONE = {}, {}
NetStub.Server.BubbleSpawn = {
	Fire = function(_, p, id, mult, life, price)
		table.insert(SPAWNS, { p = p, id = id, mult = mult, life = life, price = price, t = NOW })
	end,
}
NetStub.Server.BubbleGone = {
	Fire = function(_, p, id, reason, gain)
		table.insert(GONE, { p = p, id = id, reason = reason, gain = gain })
	end,
}
NetStub.Server.ClaimBubble = newSignal()
RELEASING = {}
local DataStub = requireModule(game:FindFirstChild("Services"):FindFirstChild("DataService"))
DataStub.OnProfileReleasing = function(fn)
	table.insert(RELEASING, fn)
	return function() end
end

local bubblesModule = newInst("ModuleScript", "Bubbles", config)
bubblesModule._key = "shared/Config/Bubbles.luau"
local serviceModule = newInst("ModuleScript", "BubbleService", services)
serviceModule._key = "server/Services/BubbleService.luau"
local triggerModule = newInst("ModuleScript", "BubbleTriggerService", services)
triggerModule._key = "server/Services/BubbleTriggerService.luau"
local BubbleService = requireModule(serviceModule)
local Trigger = requireModule(triggerModule)

BubbleService.Draw = function()
	return 2 -- tirage ordinaire simulé : toujours ×2
end

local alice, _, _ = newPlayer("Alice")
local bob = newPlayer("Bob")
local carol = newPlayer("Carol")
ADMINS[alice] = true
ADMINS[carol] = true
newPlot("PLOT_Shop_01", alice, Vector3.new(0, 0, 0))
TrainingService.Init()
BubbleService.Init()
DATA[alice].Upgrades.Treadmill = 3 -- 8 par seconde
local P = alice

local function frame(dt)
	NOW += dt
	HEARTBEAT:Fire(dt)
end
local function run(seconds)
	for _ = 1, math.floor(seconds / FRAME + 0.5) do
		frame(FRAME)
	end
end
local function walk(p, from, to)
	local d = to - from
	for i = 0, 12 do
		if machineOf(p) ~= nil then
			break
		end
		moveTo(p, from + d * (i / 12))
		frame(FRAME)
	end
end
local function mount()
	walk(P, Vector3.new(5, 3, 0.5), Vector3.new(0.5, 3, 0.5))
	return machineOf(P) == "Treadmill"
end
-- Séance neuve : le joueur quitte le tapis (état des bulles effacé), puis remonte (première bulle ordinaire dans 4 s).
local function freshSession()
	moveTo(P, Vector3.new(10, 3, -400))
	run(1)
	return mount()
end
local function lastSpawn()
	return SPAWNS[#SPAWNS]
end
local function claimOf(spawn)
	return BubbleService.Claim(P, spawn.id)
end
local function command(player, text)
	return Trigger.Handle(player, text)
end
local function setEnv(studio, isDev, isDevLike)
	STUDIO, ISDEV, ISDEVLIKE = studio, isDev, isDevLike
end
local function destroyCommands()
	for _, c in textChat:GetChildren() do
		c:Destroy()
	end
end

check("K0 niveau 3 : le joueur monte sur le tapis", mount())
check("K1 interrupteur neuf : BubbleTrigger faux, BubbleTriggerDev vrai (fichier du banc)", FEATURES.BubbleTrigger == false and FEATURES.BubbleTriggerDev == true)

-- A. Studio, admin : ×10 forcé, vrai chemin de prise ------------------------------------------------------------------
freshSession()
local before = #SPAWNS
local okA, msgA = command(alice, "/bubble 10")
check("A1 /bubble 10 accepté, réponse", okA == true and msgA == "Your next treadmill bubble will be x10.", msgA)
check("A2 rien n'est sorti avant la prochaine passe", #SPAWNS == before)
run(0.2)
local a = lastSpawn()
check("A3 la bulle sort tout de suite (avant l'intervalle de 4 s) et vaut ×10", #SPAWNS == before + 1 and a.mult == 10, a and a.mult)
check("A4 durée de vie ordinaire 6 s, bulle gratuite (aucun prix)", a.life == 6 and a.price == nil, a.price)
local bubbleA = BubbleService.GetBubbles(P)[1]
check("A5 la bulle du service est ×10, sans produit", bubbleA ~= nil and bubbleA.multiplier == 10 and bubbleA.product == nil)
local tooSoon, why = BubbleService.Claim(P, a.id)
check("A6 trop tôt : refusé par le vrai code (TooSoon), la bulle reste", tooSoon == false and why == "TooSoon" and #BubbleService.GetBubbles(P) == 1, why)
run(0.5)
local speedBefore = SPEED[P] or 0
local gotA, gainA = claimOf(a)
check("A7 prise par le vrai chemin : gain 80 (8 × 10)", gotA == true and gainA == 80, gainA)
check("A8 la vitesse monte de 80", (SPEED[P] or 0) - speedBefore == 80, (SPEED[P] or 0) - speedBefore)
check("A9 BubbleGone « Claimed » avec 80", GONE[#GONE].reason == "Claimed" and GONE[#GONE].gain == 80)
local countA = #SPAWNS
run(3)
check("A10 un usage : pas de seconde bulle ×10 avant l'intervalle (4 s)", #SPAWNS == countA)
run(1.2)
check("A11 la bulle suivante est ordinaire (×2) au rythme normal", #SPAWNS == countA + 1 and lastSpawn().mult == 2, lastSpawn().mult)

-- B. Expiration ordinaire ----------------------------------------------------------------------------------------------
freshSession()
check("B1 /bubble 20 accepté", (command(alice, "/bubble 20")))
run(0.2)
local b = lastSpawn()
check("B2 ×20", b.mult == 20, b.mult)
run(6.2)
local last = GONE[#GONE]
check("B3 sans toucher, expire après 6 s (BubbleGone « Expired »), rien donné", last.id == b.id and last.reason == "Expired" and last.gain == nil, last.reason)
check("B4 plus de bulle en cours", #BubbleService.GetBubbles(P) == 0 or BubbleService.GetBubbles(P)[1].id ~= b.id)

-- C. ×N absent de la table, texte invalide ----------------------------------------------------------------------------
freshSession()
local c1, c1msg = command(alice, "/bubble 11")
check("C1 ×11 absent de la table : refusé", c1 == false and c1msg == "x11 is not in the current bubble table (or not for sale): nothing set.", c1msg)
local c2 = command(alice, "/bubble abc")
check("C2 texte non numérique : refusé", c2 == false)
local c3 = command(alice, "/bubble 1e999")
check("C3 valeur absurde : refusé", c3 == false)
local countC = #SPAWNS
run(1.5)
check("C4 rien n'a été imposé (aucune bulle avant l'intervalle de 4 s)", #SPAWNS == countC)

-- D. Effacement : /bubble seul, départ du joueur ------------------------------------------------------------------------
freshSession()
check("D1 /bubble 10 puis /bubble", (command(alice, "/bubble 10")))
local d, dmsg = command(alice, "/bubble")
check("D2 /bubble seul efface", d == true and dmsg == "Forced bubble cleared.", dmsg)
local countD = #SPAWNS
run(1.5)
check("D3 plus de bulle imposée", #SPAWNS == countD)
check("D4 /bubble 10 posé de nouveau", (command(alice, "/bubble 10")))
Players.PlayerRemoving:Fire(alice)
local countD2 = #SPAWNS
run(1.5)
check("D5 effacé au départ du joueur (PlayerRemoving) : rien ne sort", #SPAWNS == countD2)

-- E. Bulle payante ×7 : produit et prix gardés, rien donné au toucher --------------------------------------------------
MONETIZATION.BubblesPaid.Live = true
freshSession()
local e10, _ = command(alice, "/bubble 10")
check("E1 ×10 pas en vente (produit absent de ByKey) : refusé", e10 == false)
local e1, e1msg = command(alice, "/bubble 7")
check("E2 ×7 payante en vente : accepté", e1 == true and e1msg == "Your next treadmill bubble will be x7.", e1msg)
run(0.2)
local e = lastSpawn()
check("E3 la bulle ×7 garde son prix (77 R$) dans l'annonce", e.mult == 7 and e.price == 77, e.price)
local eb = BubbleService.GetBubbles(P)[1]
check("E4 elle garde son produit Bubble7 et son prix", eb ~= nil and eb.product == "Bubble7" and eb.price == 77)
run(0.5)
local speedE = SPEED[P] or 0
local gotE, whyE = claimOf(e)
check("E5 le toucher ouvre seulement la fenêtre d'achat du produit 777 (Prompted)", gotE == false and whyE == "Prompted" and #MARKET == 1 and MARKET[1][2] == 777, whyE)
check("E6 rien n'est donné : vitesse inchangée, aucune entrée de profil, la bulle reste", (SPEED[P] or 0) == speedE and DATA[P].PaidBubbleBoosts == nil and #BubbleService.GetBubbles(P) == 1)
MONETIZATION.BubblesPaid.Live = false
freshSession()

-- F. Refus : environnement, admin, interrupteur ----------------------------------------------------------------------
local function refused(label, player, text)
	freshSession()
	local ok, msg = command(player, text or "/bubble 10")
	local count = #SPAWNS
	run(1.5)
	check(label, ok == false and msg == "Not allowed." and #SPAWNS == count, msg)
end
setEnv(false, false, false)
refused("F1 PROD (hors Studio, pas le jeu DEV) : refusé, rien imposé", alice)
setEnv(false, false, true)
refused("F2 TEST ou LAB (IsDevLike vrai, IsDev faux) : refusé", alice)
FEATURES.BubbleTrigger = true
FEATURES.BubbleTriggerDev = false
setEnv(false, true, true)
refused("F3 jeu DEV, BubbleTrigger vrai mais BubbleTriggerDev faux : ignoré, refusé", alice)
setEnv(true, false, false)
refused("F4 Studio, BubbleTriggerDev faux : refusé", alice)
FEATURES.BubbleTrigger = false
setEnv(false, true, true)
refused("F5 jeu DEV, interrupteur coupé : refusé", alice)
FEATURES.BubbleTriggerDev = true
refused("F6 jeu DEV, joueur pas admin : refusé", bob)
refused("F7 jeu DEV, admin par rang de groupe seulement (pas dans UserIds) : refusé", carol)
setEnv(true, false, false)
refused("F8 Studio, joueur pas admin : refusé", bob)
setEnv(false, true, true)
freshSession()
local g, gmsg = command(alice, "/bubble 10")
check("F9 contrôle : jeu DEV, admin de UserIds, interrupteur allumé : accepté", g == true, gmsg)
run(0.2)
check("F10 et la bulle ×10 sort", lastSpawn().mult == 10, lastSpawn().mult)

-- F'. Studio ouvert sur la place PROD, TEST ou LAB : refusé (accès aux API = vraies sauvegardes) ---------------------
setEnv(true, false, false)
GAMEID = 10774998269
refused("F11 Studio sur la place PROD : refusé", alice)
GAMEID = 10778712931
refused("F12 Studio sur la place TEST : refusé", alice)
GAMEID = 10779757060
refused("F13 Studio sur la place LAB : refusé", alice)
destroyCommands()
Trigger.Init()
check("F14 Studio sur la place LAB : aucune commande créée", textChat:FindFirstChild("BubbleTriggerCommand") == nil)
GAMEID = 10774974820
freshSession()
check("F15 contrôle : Studio sur la place DEV : accepté", (command(alice, "/bubble 10")))
GAMEID = 0
freshSession()
check("F16 contrôle : Studio, place pas publiée (GameId 0) : accepté", (command(alice, "/bubble 10")))

-- G. Commande de chat : création, chemin Triggered, réponse Notify -------------------------------------------------------
setEnv(true, false, false)
destroyCommands()
Trigger.Init()
local cmd = textChat:FindFirstChild("BubbleTriggerCommand")
check("G1 allumé : la commande /bubble est créée", cmd ~= nil and cmd.PrimaryAlias == "/bubble")
freshSession()
local notified = #NOTIFIES
cmd.Triggered:Fire({ UserId = alice.UserId }, "/bubble 10")
check("G2 la commande répond par Notify, le texte vient du serveur", #NOTIFIES == notified + 1 and NOTIFIES[#NOTIFIES][2] == "Your next treadmill bubble will be x10.", NOTIFIES[#NOTIFIES][2])
run(0.2)
check("G3 et la bulle ×10 sort", lastSpawn().mult == 10)
freshSession()
cmd.Triggered:Fire({ UserId = bob.UserId }, "/bubble 10")
check("G4 non-admin par la commande : Notify « Not allowed. »", NOTIFIES[#NOTIFIES][2] == "Not allowed.", NOTIFIES[#NOTIFIES][2])
destroyCommands()
FEATURES.BubbleTriggerDev = false
Trigger.Init()
check("G5 interrupteur coupé : aucune commande créée", textChat:FindFirstChild("BubbleTriggerCommand") == nil)
FEATURES.BubbleTriggerDev = true
setEnv(false, false, true)
Trigger.Init()
check("G6 TEST, LAB ou PROD : aucune commande créée", textChat:FindFirstChild("BubbleTriggerCommand") == nil)

-- H. Passe coupée : comme avant ----------------------------------------------------------------------------------------
FEATURES.BubbleTriggerDev = false
setEnv(true, false, false)
freshSession()
local countH = #SPAWNS
run(3.5)
check("H1 coupé : rien avant l'intervalle ordinaire de 4 s", #SPAWNS == countH)
run(1)
check("H2 coupé : la bulle sort à 4 s, tirage ordinaire (×2), gratuite", #SPAWNS == countH + 1 and lastSpawn().mult == 2 and lastSpawn().price == nil, lastSpawn().mult)
FEATURES.BubbleTriggerDev = true

print(`banc bulle1 : {CHECKS} vérification(s), {FAILS} échec(s)`)

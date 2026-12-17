--!nocheck
-- Banc l911 (15/12, L-911) : pub récompensée du tapis (Features.TreadmillAd) et attente de la pub de chargement
-- (Features.PreRollWait). Vrais MonetizationService, DataService, TrainingService (accroche), AdRewardService et
-- TreadmillAdController sur le faux Roblox d'a53 ; faux AdService et UserInputService ici.
-- Passe L911_PASS (run.sh) :
--   on       les deux interrupteurs allumés, produit 9911, boutique Robux allumée ;
--   shopoff  la même chose, boutique Robux coupée (le produit de la pub reste livré) ;
--   noid     les deux allumés, produit à 0 (carte cachée, rien demandé à AdService, reçu refusé) ;
--   off      les deux coupés, produit 9911 : comme avant (aucune pub, reçu refusé, profil chargé à l'arrivée).
-- Attentes en littéraux (30 s, ×2, 9911), jamais recalculées depuis Config. Revue pr-test-analyzer : chaque section dit
-- quelle régression elle attrape.
local PASS = L911_PASS
local SWITCH = PASS ~= "off"
local LIVE = PASS == "on" or PASS == "shopoff"
local AD_ID = 9911

---------------------------------------------------------------- faux AdService et UserInputService
ADS = { shows = {}, rewards = {}, checks = 0, available = true, result = "Enum.ShowAdResult.ShowCompleted", delay = 2 }
local fakeAds = {
	CreateAdRewardFromDevProductId = function(_, id)
		table.insert(ADS.rewards, id)
		return { DevProductId = id }
	end,
	ShowRewardedVideoAdAsync = function(_, player, reward)
		table.insert(ADS.shows, { player = player, reward = reward, t = now() })
		taskLib.wait(ADS.delay)
		return ADS.result
	end,
	GetAdAvailabilityNowAsync = function(_, format)
		ADS.checks += 1
		ADS.format = format
		return { AdAvailabilityResult = if ADS.available then "Enum.AdAvailabilityResult.IsAvailable" else "Enum.AdAvailabilityResult.PlayerIneligible" }
	end,
}
FAKE_UIS = { PreferredInput = "Enum.PreferredInput.KeyboardAndMouse", TouchEnabled = false, KeyboardEnabled = true }
for _, side in { "server", "client" } do
	local base = games[side]
	games[side] = {
		GetService = function(_self, name)
			if name == "AdService" then
				return fakeAds
			end
			if name == "UserInputService" then
				return FAKE_UIS
			end
			return base:GetService(name)
		end,
		IsLoaded = base.IsLoaded,
		Loaded = base.Loaded,
	}
end

moduleScript(SERVICES, "AdRewardService", "server/Services/AdRewardService.luau")
advance(1000)
startServer()
local MS = serverModule("MonetizationService")
local ARS = serverModule("AdRewardService")
local TS = serverModule("TrainingService")
local DS = serverModule("DataService")
local Mon = sharedModule("Config/Monetization")
local PreRoll = sharedModule("PreRoll")
TRAINING = {}
TS.IsTraining = function(player)
	return TRAINING[player] == true
end

local function decision(entry)
	settle(entry, 10)
	local d = entry.decision
	return if type(d) == "table" or type(d) == "userdata" then d.Name else tostring(d)
end
local function savedWith(purchaseId)
	for _, data in SAVED do
		if type(data.Purchases) == "table" and data.Purchases[purchaseId] ~= nil then
			return data
		end
	end
	return nil
end
-- Reçu d'une pub récompensée (ProductPurchaseChannel.AdReward), comme receipt() d'ext38.
local function adReceipt(player, productId, purchaseId)
	local info = {
		PlayerId = player.UserId,
		ProductId = productId,
		PurchaseId = purchaseId,
		CurrencySpent = 0,
		CurrencyType = "Enum.CurrencyType.Robux",
		PlaceIdWherePurchased = 1,
		ProductPurchaseChannel = "Enum.ProductPurchaseChannel.AdReward",
	}
	local entry = { t = now(), receipt = info, decision = nil, done = false }
	local handler = MarketplaceStub.ProcessReceipt
	if handler == nil then
		entry.decision = "pas de ProcessReceipt"
		entry.done = true
		return entry
	end
	taskLib.spawn(function()
		entry.decision = handler(info)
		entry.done = true
	end)
	return entry
end
local function results(player)
	local list = {}
	for _, e in remotes("TreadmillAdResult", function(e)
		return e.to == player
	end) do
		table.insert(list, e.args[1])
	end
	return list
end
local function lastResult(player)
	local list = results(player)
	return list[#list]
end
local function gainRatio(player)
	return TS.GetGainMultiplier(player, "Treadmill")
end

---------------------------------------------------------------- 0. réglages
-- Régressions attrapées : une durée ou un facteur faux (pas 30 s, pas ×2) ; interrupteur pas suivi ; produit à 0 vendu ;
-- jeu TEST (achats coupés) qui proposerait la pub.
section(`0 réglages (passe {PASS})`)
do
	local A = Mon.TreadmillAd
	check(A.Seconds == 30 and A.Multiplier == 2 and A.Key == "AdSpeedX2", "30 s, ×2, clé AdSpeedX2")
	check(A.Live == SWITCH, `Live = {tostring(SWITCH)}`)
	check(A.Id == (if PASS == "noid" then 0 else AD_ID), `Id = {A.Id}`)
	check(ARS.Live() == LIVE, `AdRewardService.Live() = {tostring(LIVE)}`)
end

---------------------------------------------------------------- 1. demande hors tapis
-- Régressions attrapées : pub montrée à un joueur qui n'est pas sur son tapis ; remote écouté interrupteur coupé ou produit à 0.
section("1 demande hors tapis")
local ann = join("Ann", newProfile8(), 91)
advance(3)
local baseRatio = gainRatio(ann)
check(baseRatio > 0, `multiplicateur du tapis de base lisible ({baseRatio})`)
fireAs(ann, "TreadmillAdRequest")
advance(0.5)
check(#ADS.shows == 0, "aucune pub montrée hors tapis")
if LIVE then
	check(lastResult(ann) == "NotOnTreadmill", `réponse NotOnTreadmill ({tostring(lastResult(ann))})`)
else
	check(#results(ann) == 0, "coupé ou produit à 0 : demande ignorée, aucune réponse")
end

---------------------------------------------------------------- 2. pub vue, reçu, 30 s exactes
-- Régressions attrapées : récompense donnée deux fois pour un même reçu ; donnée sans reçu (à la seule fin de la pub) ;
-- boost qui dure plus ou moins de 30 s ; ×2 qui ne passe pas par les gains du tapis ; reçu pas noté dans la sauvegarde ;
-- coupé, un reçu de ce produit livré.
section("2 pub vue et reçu")
TRAINING[ann] = true
advance(1.2)
fireAs(ann, "TreadmillAdRequest")
advance(0.2)
if LIVE then
	check(#ADS.shows == 1 and ADS.shows[1].player == ann, "pub montrée à Ann")
	check(ADS.rewards[1] == AD_ID, `récompense du produit {AD_ID} ({tostring(ADS.rewards[1])})`)
	advance(2.2)
	check(lastResult(ann) == "ShowCompleted", `réponse ShowCompleted ({tostring(lastResult(ann))})`)
	check(ARS.Factor(ann) == 1 and ann:GetAttribute("AdSpeedX2EndsAt") == nil, "pub finie sans reçu : rien donné")
else
	check(#ADS.shows == 0, "coupé ou produit à 0 : aucune pub")
end
-- Le don se fait au traitement du reçu, avant l'attente de la sauvegarde : son heure est celle de l'envoi.
local grantedAt = now()
local r1 = adReceipt(ann, AD_ID, "AD-1")
local d1 = decision(r1)
if LIVE then
	check(d1 == "PurchaseGranted", `reçu AdReward : PurchaseGranted ({d1})`)
	check(ARS.Factor(ann) == 2, "boost ×2 en cours")
	check(near(gainRatio(ann), baseRatio * 2, 1e-9), `gains du tapis ×2 ({gainRatio(ann)} contre {baseRatio})`)
	local endsAt = ann:GetAttribute("AdSpeedX2EndsAt")
	check(type(endsAt) == "number" and near(endsAt - serverTime(), 30 - (now() - grantedAt), 0.05), `attribut AdSpeedX2EndsAt à +30 s ({tostring(endsAt)})`)
	check(savedWith("AD-1") ~= nil, "PurchaseId AD-1 sauvegardé")
	-- Relecture du 15/12 : une pub n'est pas une vente (pas de RobuxDelivered à 0 R$ dans la surveillance des achats).
	check(#eventsOf(ann, "RobuxDelivered") == 0, `récompense de pub : aucun RobuxDelivered ({#eventsOf(ann, "RobuxDelivered")})`)
	if PASS == "on" then
		-- Témoin : un vrai achat (pack d'argent Cash10) envoie bien RobuxDelivered, une fois.
		local cashId = Mon.ProductByKey.Cash10.Id
		local dc = decision(receipt(ann, cashId, "L911-CASH"))
		check(dc == "PurchaseGranted" and #eventsOf(ann, "RobuxDelivered") == 1, `témoin Cash10 : un RobuxDelivered ({dc}, {#eventsOf(ann, "RobuxDelivered")})`)
	end
	local d1b = decision(adReceipt(ann, AD_ID, "AD-1"))
	check(d1b == "PurchaseGranted" and ann:GetAttribute("AdSpeedX2EndsAt") == endsAt, `même reçu rappelé : rien de plus ({d1b})`)
	-- 30 s exactes depuis le don (le rappel du reçu n'a rien prolongé).
	advance(30 - (now() - grantedAt) - 0.3)
	check(ARS.Factor(ann) == 2, "à 29,7 s : encore ×2")
	advance(0.6)
	check(ARS.Factor(ann) == 1 and near(gainRatio(ann), baseRatio, 1e-9), "à 30,3 s : fini, gains comme avant")
	check(ann:GetAttribute("AdSpeedX2EndsAt") == nil, "attribut retiré à la fin")
else
	check(d1 == "NotProcessedYet", `reçu refusé : NotProcessedYet ({d1})`)
	check(ARS.Factor(ann) == 1 and near(gainRatio(ann), baseRatio, 1e-9) and ann:GetAttribute("AdSpeedX2EndsAt") == nil, "aucun boost")
	check(savedWith("AD-1") == nil, "rien noté dans le profil")
end

---------------------------------------------------------------- 3. refus pendant un boost, pub en cours, attente
-- Régressions attrapées : une 2e pub proposée pendant le boost ; deux pubs en même temps ; demandes en rafale.
section("3 refus")
if LIVE then
	decision(adReceipt(ann, AD_ID, "AD-2"))
	advance(1.2)
	fireAs(ann, "TreadmillAdRequest")
	advance(0.2)
	check(lastResult(ann) == "Active" and #ADS.shows == 1, `pendant le boost : Active ({tostring(lastResult(ann))})`)
	-- un reçu pendant le boost ajoute 30 s (achat du même produit en Robux, ou 2e reçu)
	local before = ann:GetAttribute("AdSpeedX2EndsAt")
	decision(adReceipt(ann, AD_ID, "AD-3"))
	local after = ann:GetAttribute("AdSpeedX2EndsAt")
	check(type(before) == "number" and type(after) == "number" and near(after - before, 30, 0.01), `2e reçu pendant le boost : +30 s ({tostring(after and before and after - before)})`)
	advance(61)
	check(ARS.Factor(ann) == 1, "boost fini")
	ADS.delay = 4
	ADS.result = "Enum.ShowAdResult.AdNotReady"
	fireAs(ann, "TreadmillAdRequest")
	advance(1.2)
	fireAs(ann, "TreadmillAdRequest")
	advance(0.2)
	check(lastResult(ann) == "Busy" and #ADS.shows == 2, `pub en cours : Busy ({tostring(lastResult(ann))})`)
	advance(3)
	check(lastResult(ann) == "AdNotReady", `réponse AdNotReady ({tostring(lastResult(ann))})`)
	fireAs(ann, "TreadmillAdRequest")
	advance(0.2)
	check(lastResult(ann) == "Cooldown" and #ADS.shows == 2, `moins de 5 s après la demande : Cooldown ({tostring(lastResult(ann))})`)
	check(ARS.Factor(ann) == 1, "pub pas finie (AdNotReady) : rien donné")
	ADS.delay = 2
	ADS.result = "Enum.ShowAdResult.ShowCompleted"
	advance(5)
end

---------------------------------------------------------------- 3b. tapis quitté pendant la pub (Cantin, 15/12)
-- « il y a un compteur de 30 secondes, ça lui fait x2 sur le tapis. S'il rentre ou il sort, il y a encore 30 secondes, le
-- compteur il continue ». Régressions attrapées : récompense refusée parce que le joueur a quitté le tapis pendant la pub ;
-- compteur mis en pause hors du tapis, ou reparti de zéro au retour sur le tapis.
section("3b tapis quitté pendant la pub")
if LIVE then
	local shows0 = #ADS.shows
	fireAs(ann, "TreadmillAdRequest")
	advance(0.5)
	check(#ADS.shows == shows0 + 1, "pub montrée (sur le tapis)")
	TRAINING[ann] = false -- descendu pendant la pub
	advance(2)
	check(lastResult(ann) == "ShowCompleted", `pub vue jusqu'au bout ({tostring(lastResult(ann))})`)
	local at = now()
	local d = decision(adReceipt(ann, AD_ID, "AD-OFF"))
	check(d == "PurchaseGranted" and ARS.Factor(ann) == 2, `hors du tapis à la remise : récompense donnée quand même ({d})`)
	local endsAt = ann:GetAttribute("AdSpeedX2EndsAt")
	advance(10 - (now() - at))
	check(ARS.Factor(ann) == 2, "10 s hors du tapis : le compteur continue")
	TRAINING[ann] = true -- remonte sur le tapis
	advance(0.5)
	check(ARS.Factor(ann) == 2 and ann:GetAttribute("AdSpeedX2EndsAt") == endsAt, "remonté sur le tapis : même fin, compteur pas reparti de zéro")
	check(near(gainRatio(ann), baseRatio * 2, 1e-9), "sur le tapis : gains ×2")
	advance(30 - (now() - at) - 0.3)
	check(ARS.Factor(ann) == 2, "29,7 s après la remise : encore ×2")
	advance(0.6)
	check(ARS.Factor(ann) == 1 and ann:GetAttribute("AdSpeedX2EndsAt") == nil, "30,3 s après la remise : fini (30 s en tout, dedans et dehors)")
	advance(5)
end

---------------------------------------------------------------- 4. pub de chargement (Presence)
-- Régressions attrapées : profil (donc parcelle, revenus, tapis, tuto, minuteurs) donné au jeu pendant la pub de chargement ;
-- attente sans fin ; session restée ouverte pour un joueur parti ; temps de jeu compté pendant la pub ; coupé, une attente.
section("4 pub de chargement")
local function joinWaiting(name, userId)
	PRESET_PROFILES[`Player_{userId}`] = newProfile8()
	local player = make("Player", { Name = name, DisplayName = name, UserId = userId, Presence = "Enum.PlayerPresence.Loading" }, nil)
	make("Backpack", { Name = "Backpack" }, player)
	make("PlayerGui", { Name = "PlayerGui" }, player)
	player.Parent = Players
	Players.PlayerAdded:Fire(player)
	advance(0.3)
	return player
end
-- PREROLL-1712 (Cantin 17/12, copie .avant-preroll1712) : secours 30 s (était 120) ; le profil se charge pendant la pub
-- (session ouverte) mais n'est donné au jeu qu'à Connected ; un joueur parti pendant la pub voit sa session refermée.
check(PreRoll.MaxWait == 30, `attente au plus 30 s ({PreRoll.MaxWait})`)
local pia = joinWaiting("Pia", 92)
advance(20)
if SWITCH then
	check(DS.Get(pia) == nil and SESSIONS["Player_92"] ~= nil and SESSIONS["Player_92"].active == true, "pendant la pub : profil chargé (session ouverte) mais pas donné au jeu")
	check(pia:GetAttribute("PlotIndex") == nil, "pendant la pub : aucune parcelle (rien à voler)")
	pia.Presence = "Enum.PlayerPresence.Connected"
	advance(1)
	check(DS.Get(pia) ~= nil, "Connected : profil chargé")
	check(pia:GetAttribute("PlotIndex") ~= nil, "Connected : parcelle donnée")
else
	check(DS.Get(pia) ~= nil, "coupé : profil chargé à l'arrivée, comme avant")
	pia.Presence = "Enum.PlayerPresence.Connected"
end
local played0 = DS.Get(pia).Lifetime.PlaySeconds
advance(10)
leave(pia)
local played = SAVED["Player_92"] and SAVED["Player_92"].Lifetime.PlaySeconds or -1
local delta = played - played0
if SWITCH then
	check(delta >= 10 and delta <= 12, `temps de jeu : la pub (20 s) pas comptée ({delta} s)`)
else
	check(delta >= 30 and delta <= 32, `coupé : temps de jeu depuis l'arrivée, comme avant ({delta} s)`)
end
local tom = joinWaiting("Tom", 93)
if SWITCH then
	advance(28)
	check(DS.Get(tom) == nil, "toujours devant la pub à 28 s : pas de profil")
	advance(3)
	check(DS.Get(tom) ~= nil and logHas("toujours pas Connected", "WARN", "server"), "au bout de 30 s : profil chargé quand même, avertissement")
else
	advance(1)
	check(DS.Get(tom) ~= nil, "coupé : profil chargé tout de suite")
end
leave(tom)
local gus = joinWaiting("Gus", 94)
advance(2)
leave(gus)
advance(2)
if SWITCH then
	check(SESSIONS["Player_94"] ~= nil and SESSIONS["Player_94"].active == false and DS.Get(gus) == nil, "parti pendant la pub : session refermée, jamais donné au jeu")
end
check(DS.Get(ann) ~= nil, "Ann (Presence illisible : nil) chargée tout de suite")
-- Relecture du 15/12 : une erreur dans l'attente (module cassé) ne bloque jamais le chargement.
do
	local realWait = PreRoll.WaitConnected
	PreRoll.WaitConnected = function()
		error("PreRoll cassé (banc)")
	end
	local eve = joinWaiting("Eve", 95)
	advance(1)
	check(DS.Get(eve) ~= nil, "attente en erreur : profil chargé quand même")
	check(logHas("attente de la pub de chargement en erreur", "WARN", "server"), "attente en erreur : avertissement")
	PreRoll.WaitConnected = realWait
	leave(eve)
end

---------------------------------------------------------------- 5. carte du client
-- Régressions attrapées : carte montrée hors tapis, sans pub disponible ou sans produit ; AdButton qui n'envoie rien ;
-- Timer absent pendant le boost ; AdCard pas déplacé dans F2R_RailPC hors tactile ; CloseButton sans effet.
section("5 carte du client")
local gui = make("ScreenGui", { Name = "UI_TreadmillAd_F2R", Enabled = false }, ann:FindFirstChild("PlayerGui"))
local railAnchor = make("Frame", { Name = "F2R_RailAnchor" }, gui)
local card = make("Frame", { Name = "AdCard", Position = UDim2.new(1, 0, 0.3, 0), Size = UDim2.new(1.7, 0, 0.6, 0) }, railAnchor)
card:SetAttribute("PcPosition", UDim2.new(1, 0, 0.32, 0))
card:SetAttribute("PcSize", UDim2.new(0.7, 0, 0.81, 0))
local adButton = make("TextButton", { Name = "AdButton" }, card)
make("TextLabel", { Name = "Label", Text = "Watch ad" }, adButton)
local timer = make("TextLabel", { Name = "Timer", Visible = false, Text = "0:24" }, card)
local closeButton = make("TextButton", { Name = "CloseButton" }, card)
local railPc = make("Frame", { Name = "F2R_RailPC" }, gui)
CLIENT_PLAYER = ann
Players.LocalPlayer = ann
-- 17/12 : le vrai HudMask à côté du contrôleur (Controllers/UI/HudMask), pour la section 5b.
local clientFolder = folder(StarterPlayer, "L911Client")
local HudMask = requireModule(moduleScript(folder(clientFolder, "UI"), "HudMask", "client/Controllers/UI/HudMask.luau"), "client")
local ctl = requireModule(moduleScript(clientFolder, "TreadmillAdController", "client/Controllers/TreadmillAdController.luau"), "client")
ctl.Start()
flush()
TRAINING[ann] = false
ann:SetAttribute("TrainingMachine", nil)
advance(0.5)
check(gui.Enabled == false, "hors tapis : carte cachée")
local checks0 = ADS.checks
TRAINING[ann] = true
ann:SetAttribute("TrainingMachine", "Treadmill")
advance(0.5)
if LIVE then
	check(ADS.checks > checks0 and ADS.format == "Enum.AdFormat.RewardedVideo", "disponibilité demandée à la montée (RewardedVideo)")
	check(gui.Enabled == true and adButton.Visible ~= false and timer.Visible == false, "sur le tapis, pub disponible : carte montrée, AdButton, pas de Timer")
	check(card.Parent == railPc and card.Position == UDim2.new(1, 0, 0.32, 0) and card.Size == UDim2.new(0.7, 0, 0.81, 0), "clavier : AdCard dans F2R_RailPC, à PcPosition et PcSize")
	local shows0 = #ADS.shows
	adButton.Activated:Fire()
	advance(0.3)
	check(#ADS.shows == shows0 + 1, "AdButton : pub demandée au serveur, montrée")
	check(gui.Enabled == false, "pendant la pub : carte cachée")
	advance(2.2)
	decision(adReceipt(ann, AD_ID, "AD-4"))
	advance(0.3)
	check(gui.Enabled == true and timer.Visible == true and adButton.Visible == false, "pendant le boost : Timer montré, AdButton caché")
	check(timer.Text == "0:30" or timer.Text == "0:29", `Timer « {timer.Text} »`)
	advance(10)
	check(timer.Text == "0:20" or timer.Text == "0:19", `Timer 10 s plus tard « {timer.Text} »`)
	advance(21)
	check(gui.Enabled == true and adButton.Visible == true and timer.Visible == false, "boost fini, pub disponible : AdButton de retour")
	closeButton.Activated:Fire()
	advance(0.2)
	check(gui.Enabled == false, "CloseButton : carte fermée")
	ADS.available = false
	TRAINING[ann] = false
	ann:SetAttribute("TrainingMachine", nil)
	advance(0.5)
	TRAINING[ann] = true
	ann:SetAttribute("TrainingMachine", "Treadmill")
	advance(0.5)
	check(gui.Enabled == false, "remonté sur le tapis sans pub disponible : carte cachée")
	ADS.available = true
	TRAINING[ann] = false
	ann:SetAttribute("TrainingMachine", nil)
	advance(0.5)
	TRAINING[ann] = true
	ann:SetAttribute("TrainingMachine", "Treadmill")
	advance(0.5)
	check(gui.Enabled == true, "remonté, pub disponible : carte de nouveau montrée (CloseButton oublié)")
else
	check(ADS.checks == checks0, "coupé ou produit à 0 : AdService jamais interrogé")
	check(gui.Enabled == false and card.Parent == railAnchor, "coupé ou produit à 0 : carte cachée, rien déplacé")
end

---------------------------------------------------------------- 5b. carte sous le masque du HUD (Cantin, 17/12)
-- « le ×2 de speed pour 30 secondes apparaît parfois alors qu'on n'est pas sur le tapis, juste après le tuto ». Le masque du
-- tuto (HideScreens, Tutorial.V5.Mask) cache UI_TreadmillAd_F2R et rend à son retrait la valeur gardée. Régressions
-- attrapées : carte rendue allumée hors du tapis au retrait du masque (joueur descendu pendant le masque) ; carte pas
-- rendue alors que le joueur est monté pendant le masque ; Timer figé pendant le masque, faux à son retrait.
section("5b carte sous le masque du HUD")
if LIVE then
	local MASK = "L911Tuto"
	local spec = { HideScreens = { "UI_TreadmillAd", "UI_TreadmillAd_F2R" } }
	check(gui.Enabled == true, "départ : sur le tapis, carte montrée")
	HudMask.Push(MASK, spec)
	advance(0.3)
	check(gui.Enabled == false, "masque posé : carte cachée")
	TRAINING[ann] = false
	ann:SetAttribute("TrainingMachine", nil)
	advance(0.5)
	HudMask.Pop(MASK)
	advance(0.3)
	check(gui.Enabled == false, "descendu du tapis pendant le masque : carte PAS rendue au retrait du masque")
	HudMask.Push(MASK, spec)
	advance(0.3)
	TRAINING[ann] = true
	ann:SetAttribute("TrainingMachine", "Treadmill")
	advance(0.5)
	check(gui.Enabled == false, "monté sur le tapis pendant le masque : carte toujours cachée")
	HudMask.Pop(MASK)
	advance(0.3)
	check(gui.Enabled == true and adButton.Visible == true, "masque retiré, sur le tapis : carte rendue")
	-- Boost en cours sous le masque : le Timer reste à jour.
	decision(adReceipt(ann, AD_ID, "AD-5"))
	advance(0.3)
	check(gui.Enabled == true and timer.Visible == true, "boost : Timer montré")
	HudMask.Push(MASK, spec)
	advance(10)
	check(gui.Enabled == false, "boost, masque posé : carte cachée")
	HudMask.Pop(MASK)
	advance(0.3)
	check(gui.Enabled == true and timer.Visible == true and adButton.Visible == false, "masque retiré pendant le boost : Timer montré, AdButton caché")
	check(timer.Text == "0:20" or timer.Text == "0:19", `masque retiré 10 s plus tard : Timer à jour « {timer.Text} »`)
	-- Boost fini sous le masque, joueur descendu : rien rendu.
	HudMask.Push(MASK, spec)
	advance(25)
	TRAINING[ann] = false
	ann:SetAttribute("TrainingMachine", nil)
	advance(0.5)
	HudMask.Pop(MASK)
	advance(0.3)
	check(gui.Enabled == false, "boost fini et descendu pendant le masque : carte cachée au retrait")
	check(not HudMask.IsActive(), "aucun masque restant")
end

summary(`banc l911 (passe {PASS})`)

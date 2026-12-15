--!nocheck
-- Banc l467offres (voir run.sh) : vrais MonetizationService, StarterPackOfferController et RewardsController sur le harnais
-- du banc l884 (a53, a166 des notes). Attentes en littéraux : 180 s (« 3 minutes après la fin du tuto », « 3 min entre
-- deux »), 600 s (Free Gift, Clément 14/12), 99 R$, ids du produit StarterPack (PROD 3735788614, DEV 3735786424).

-- Interrupteurs attendus par scénario (posés par run.sh) : spseul = Starter Pack sans file ; fileseule = file sans Starter Pack.
local SP_ON = SCENARIO ~= "off" and SCENARIO ~= "fileseule"
local QUEUE_ON = SCENARIO ~= "off" and SCENARIO ~= "spseul"
local STARTER_IDS = { [3735788614] = true, [3735786424] = true }
-- Profil au départ : tuto en cours (nouveau joueur) ou fini avant ; temps de jeu déjà compté.
local IN_TUTO = { tuto = true, off = true, giftdabord = true, spseul = true, fileseule = true, nonpret = true }
local PLAYED = { ancien = 1000, retour = 1000, expire = 3700, expireattente = 3500 }

SOURCES["stub/PlayerTitleService"] = [==[
local PlayerTitleService = {}
function PlayerTitleService.Republish() end
return PlayerTitleService
]==]
moduleScript(SERVICES, "PlayerTitleService", "stub/PlayerTitleService")
moduleScript(SERVICES, "GroupGiftService", "server/Services/GroupGiftService.luau")
-- Boutique Robux : faux RobuxShopController (Open allume UI_RobuxShop_v2, compte les appels ; SHOP.broken : boutique pas
-- prête, rien ne s'allume).
SHOP = { opens = 0, broken = SCENARIO == "nonpret" }
SOURCES["stub/RobuxShopController"] = [==[
local Players = game:GetService("Players")
local RobuxShopController = {}
function RobuxShopController.Open()
	SHOP.opens += 1
	local gui = Players.LocalPlayer:FindFirstChild("PlayerGui"):FindFirstChild("UI_RobuxShop_v2")
	if gui and not SHOP.broken then
		gui.Enabled = true
	end
end
return RobuxShopController
]==]
moduleScript(CONTROLLERS, "RobuxShopController", "stub/RobuxShopController")
if SOURCES["client/Controllers/StarterPackOfferController.luau"] then
	moduleScript(CONTROLLERS, "StarterPackOfferController", "client/Controllers/StarterPackOfferController.luau")
end

advance(1000)
startServer()
days(10)
local Features = sharedModule("Config/Features")

section("interrupteurs (" .. SCENARIO .. ")")
check((Features.StarterPackAuto == true) == SP_ON and Features.StarterPackAutoDev ~= true, `StarterPackAuto = {tostring(SP_ON)}, Dev coupé dans ce banc`)
check((Features.AutoOfferQueue == true) == QUEUE_ON and Features.AutoOfferQueueDev ~= true, `AutoOfferQueue = {tostring(QUEUE_ON)}, Dev coupé dans ce banc`)
check(Features.FreeGiftAutoOpen == true and Features.RobuxShop == true, "FreeGiftAutoOpen et RobuxShop allumés dans ce banc")

local data = newProfile8()
data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = PLAYED[SCENARIO] or 0 }
data.BestHeistZone = 1
data.Monetization = { Passes = {}, StarterPack = false, OpenNowCredit = 0 } -- profil ancien : pas de StarterAutoShown
if IN_TUTO[SCENARIO] then
	data.Tutorial = { Step = 4, Done = false }
else
	data.Tutorial = { Step = 13, Done = true }
end
if SCENARIO == "montre" then
	data.Monetization.StarterAutoShown = true
elseif SCENARIO == "achete" then
	data.Monetization.StarterPack = true
end
local p = join("Visiteur", data, 4001)
if data.Tutorial.Done ~= true then
	p:SetAttribute("TutorialStep", 4) -- tuto en cours (le TutorialService du harnais est un faux)
end
advance(1.5)
buildUi(p)
-- Onglet et page Free Gift (comme clement1412).
local window = UI.screen.Root.Window
local giftTab = make("TextButton", { Name = "GiftTab", Text = "" }, UI.screen.Root.Tabs)
make("ImageLabel", { Name = "Selected", Visible = false }, giftTab)
make("Frame", { Name = "TabAlert", Visible = false }, giftTab)
local page = make("Frame", { Name = "GiftPage", Visible = false }, window)
make("TextLabel", { Name = "RewardLabel", Text = "" }, page)
make("TextLabel", { Name = "ClaimHint", Text = "" }, page)
local claimButton = make("TextButton", { Name = "ClaimButton", Text = "CLAIM" }, page)
make("Frame", { Name = "DisabledShade", Visible = true }, claimButton)
local pgui = p:FindFirstChild("PlayerGui")
-- Boutique Robux (groupe « Menu », comme les fenêtres de Clément).
local shopGui = make("ScreenGui", { Name = "UI_RobuxShop_v2", Enabled = false }, nil)
shopGui:SetAttribute("ScreenGroup", "Menu")
shopGui.Parent = pgui
-- UI_StarterPack de Clément (noms proposés, L-467) : scénario « ancien » seulement.
local sp = nil
if SCENARIO == "ancien" then
	local screen = make("ScreenGui", { Name = "UI_StarterPack", Enabled = false }, nil)
	screen:SetAttribute("ScreenGroup", "Menu")
	local root = make("Frame", { Name = "Root" }, screen)
	local card = make("Frame", { Name = "Card" }, root)
	local timer = make("TextLabel", { Name = "Timer", Text = "" }, card)
	local buy = make("TextButton", { Name = "BuyButton", Text = "" }, card)
	local price = make("Frame", { Name = "Price" }, buy)
	local amount = make("TextLabel", { Name = "Amount", Text = "" }, price)
	local noThanks = make("TextButton", { Name = "NoThanksButton", Text = "NO THANKS" }, root)
	screen.Parent = pgui
	sp = { screen = screen, timer = timer, buy = buy, amount = amount, noThanks = noThanks }
end

games.client.PlaceId = 4242
if CONTROLLERS:FindFirstChild("UI"):FindFirstChild("HudMask") == nil then
	moduleScript(CONTROLLERS:FindFirstChild("UI"), "HudMask", "client/Controllers/UI/HudMask.luau")
end
local t0 = now()
startClient(p)
advance(1)
local Rewards = clientModule("RewardsController")
local uiFolder = CONTROLLERS:FindFirstChild("UI")
local HudMask = requireModule(uiFolder:FindFirstChild("HudMask"), "client")
local function at(seconds)
	local left = t0 + seconds - now()
	if left > 0 then
		advance(left)
	end
end
local function giftOpen()
	return UI.screen.Enabled == true and Rewards.GetState().Open == true
end
local function shown()
	return dataOf(p).Monetization.StarterAutoShown
end
local function due()
	return p:GetAttribute("StarterPackAutoOpen")
end
local function prompts()
	local list = {}
	for _, entry in MARKET.prompts do
		if entry.kind == "Product" then
			table.insert(list, entry)
		end
	end
	return list
end
local function endTuto()
	dataOf(p).Tutorial.Done = true
	p:SetAttribute("TutorialStep", 0)
end
local function opensLogged()
	return logCount("pack de départ ouvert seul (L-467)", nil, "server")
end

local offered = SCENARIO ~= "expire" and SCENARIO ~= "achete"
check(type(p:GetAttribute("StarterPackEndsAt")) == "number" == offered, `offre proposée (StarterPackEndsAt) : {tostring(p:GetAttribute("StarterPackEndsAt"))}`)

if SCENARIO == "tuto" or SCENARIO == "off" then
	local ON = SCENARIO == "tuto"
	section("tuto en cours : rien")
	at(290)
	check(due() == nil and shown() ~= true and SHOP.opens == 0, "4 min 50 de tuto : rien de prévu ni d'écrit")
	section("fin du tuto à 5 min (TutorialStep 0)")
	endTuto()
	at(470)
	check(due() == nil and shown() ~= true, "2 min 50 après la fin : pas encore")
	HudMask.Push("Chase", {})
	at(485)
	if ON then
		check(due() == true and shown() == true, `3 min après la fin : offre due (attribut {tostring(due())}), profil StarterAutoShown = {tostring(shown())}`)
	else
		check(due() == nil and shown() == nil, `coupé : rien de prévu, profil intact (StarterAutoShown {tostring(shown())})`)
	end
	check(SHOP.opens == 0 and not shopGui.Enabled, "poursuite en cours (masque du HUD) : rien d'ouvert")
	at(605)
	if ON then
		check(not giftOpen(), "10 min, poursuite : Free Gift pas ouvert non plus")
	end
	at(700)
	HudMask.Pop("Chase")
	advance(2)
	if ON then
		check(SHOP.opens == 1 and shopGui.Enabled, `poursuite finie : la boutique Robux s'ouvre sur le pack (ouvertures {SHOP.opens})`)
		check(#prompts() == 0, "ouverture seule : aucune fenêtre d'achat sans clic")
		check(not giftOpen(), "Starter Pack avant le Free Gift : Free Gift pas ouvert en même temps")
		shopGui.Enabled = false -- fermée par sa croix
		at(860)
		check(not giftOpen(), "2 min 40 après le Starter Pack : Free Gift attend (3 min entre deux)")
		at(890)
		check(giftOpen(), "3 min après : Free Gift ouvert seul")
		check(SHOP.opens == 1, "Starter Pack ouvert une seule fois")
	else
		check(SHOP.opens == 0 and not shopGui.Enabled, "coupé : la boutique ne s'ouvre jamais seule")
		check(giftOpen(), "coupé : Free Gift ouvert seul comme avant (à 10 min, rien ne le retient)")
	end
	UI.screen.Enabled = false
	at(2000)
	check(SHOP.opens == (if ON then 1 else 0), `33 min : pas d'autre ouverture (ouvertures {SHOP.opens})`)
	check(opensLogged() == (if ON then 1 else 0), "une ligne « ouvert seul » au plus dans la sortie du serveur")
elseif SCENARIO == "ancien" then
	section("ancien joueur, heure qui court : 3 min après l'arrivée")
	check(shown() == nil, "profil ancien sans StarterAutoShown")
	at(170)
	check(due() == nil and not sp.screen.Enabled, "2 min 50 : rien")
	at(186)
	check(due() == true and shown() == true, `3 min : offre due, profil StarterAutoShown = {tostring(shown())}`)
	check(sp.screen.Enabled and SHOP.opens == 0, "UI_StarterPack ouvert (pas la boutique)")
	check(#prompts() == 0, "ouverture seule : aucune fenêtre d'achat sans clic")
	check(sp.amount.Text == "99", `prix « 99 » (lu « {sp.amount.Text} »)`)
	check(string.match(sp.timer.Text, "^Ends in %d+:%d%d$") ~= nil, `compte à rebours (lu « {sp.timer.Text} »)`)
	local m = tonumber(string.match(sp.timer.Text, "^Ends in (%d+):"))
	check(m ~= nil and m >= 39 and m <= 40, `environ 40 min restantes (3600 - 1000 - 186 s = 2414 s ; lu {tostring(m)} min)`)
	click(sp.buy)
	local list = prompts()
	check(#list == 1 and STARTER_IDS[list[1].id] == true, `BuyButton : une fenêtre d'achat du produit StarterPack (id {tostring(list[1] and list[1].id)})`)
	click(sp.noThanks)
	advance(1)
	check(not sp.screen.Enabled, "NoThanksButton : fermé")
	at(605)
	check(giftOpen(), "Free Gift à 10 min (plus de 3 min après le Starter Pack)")
	UI.screen.Enabled = false
	at(1500)
	check(not sp.screen.Enabled and opensLogged() == 1, "une seule fois")
elseif SCENARIO == "retour" then
	section("parti à 2 min, avant l'ouverture")
	at(120)
	leave(p)
	advance(1)
	local saved = SAVED["Player_4001"]
	check(saved ~= nil and saved.Monetization.StarterAutoShown == nil, `profil sauvegardé sans StarterAutoShown (lu {tostring(saved and saved.Monetization.StarterAutoShown)})`)
	section("retour : 3 min après la nouvelle arrivée")
	local back = join("Visiteur", nil, 4001)
	local t1 = now()
	advance(170)
	check(back:GetAttribute("StarterPackAutoOpen") == nil, "2 min 50 après le retour : pas encore")
	advance(t1 + 186 - now())
	check(back:GetAttribute("StarterPackAutoOpen") == true and dataOf(back).Monetization.StarterAutoShown == true, "3 min après le retour : offre due, StarterAutoShown écrit")
	check(opensLogged() == 1, "une seule ouverture prévue jusqu'au bout")
elseif SCENARIO == "achatattente" then
	section("pack acheté pendant l'attente")
	at(60)
	local Monetization = sharedModule("Config/Monetization")
	receipt(p, Monetization.ProductByKey.StarterPack.Id, "achat-l467-1")
	advance(2)
	check(dataOf(p).Monetization.StarterPack == true and p:GetAttribute("StarterPackEndsAt") == nil, "pack donné, offre retirée")
	at(400)
	check(due() == nil and SHOP.opens == 0 and not shopGui.Enabled and shown() == nil, "6 min 40 : jamais ouvert, rien d'écrit")
elseif SCENARIO == "expireattente" then
	section("offre qui expire pendant l'attente (100 s restantes à l'arrivée)")
	at(150)
	check(p:GetAttribute("StarterPackEndsAt") == nil, "offre finie à 2 min 30")
	at(400)
	check(due() == nil and SHOP.opens == 0 and not shopGui.Enabled and shown() == nil, "6 min 40 : jamais ouvert, rien d'écrit")
elseif SCENARIO == "giftdabord" or SCENARIO == "spseul" then
	section("Free Gift ouvert d'abord (10 min), fin du tuto à 8 min 20")
	at(500)
	endTuto()
	at(603)
	check(giftOpen() and SHOP.opens == 0, "10 min : Free Gift ouvert seul, Starter Pack pas encore dû")
	at(610)
	UI.screen.Enabled = false -- Free Gift fermé
	at(685)
	check(due() == true, "3 min après la fin du tuto : offre due")
	if SCENARIO == "giftdabord" then
		check(SHOP.opens == 0 and not shopGui.Enabled, "file : le Starter Pack attend 3 min après le Free Gift")
		at(770)
		check(SHOP.opens == 0, "2 min 47 après le Free Gift : attend encore")
		at(790)
		check(SHOP.opens == 1 and shopGui.Enabled, "3 min après le Free Gift : boutique ouverte sur le pack")
	else
		check(SHOP.opens == 1 and shopGui.Enabled, "sans file : le Starter Pack s'ouvre dès qu'il est dû, sans écart")
	end
	check(#prompts() == 0, "ouverture seule : aucune fenêtre d'achat sans clic")
elseif SCENARIO == "fileseule" then
	section("file sans Starter Pack : Free Gift comme avant")
	at(300)
	endTuto()
	at(603)
	check(giftOpen(), "10 min : Free Gift ouvert seul")
	at(900)
	check(due() == nil and SHOP.opens == 0 and shown() == nil, "Starter Pack jamais prévu ni ouvert, rien d'écrit")
elseif SCENARIO == "nonpret" then
	section("boutique pas prête : le pack ne retient pas le Free Gift")
	at(300)
	endTuto()
	at(485)
	check(due() == true and SHOP.opens >= 1 and not shopGui.Enabled, "offre due, essai d'ouverture sans écran")
	at(603)
	check(giftOpen(), "10 min : Free Gift ouvert quand même")
else
	section("jamais (" .. SCENARIO .. ")")
	at(400)
	check(due() == nil and SHOP.opens == 0 and not shopGui.Enabled, "6 min 40 : rien ne s'ouvre")
	if SCENARIO == "montre" then
		check(shown() == true, "déjà montré : reste vrai")
	else
		check(shown() == nil, "rien d'écrit dans le profil")
	end
end
summary(`scénario l467offres-{SCENARIO}`)

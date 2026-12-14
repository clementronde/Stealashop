--!nocheck
-- Banc clement1412, partie « cadeau » (Clément 14/12 : « Apres 10 min de jeu montrer la fentre free gift » ;
-- Features.FreeGiftAutoOpen / FreeGiftAutoOpenDev) : vrais RewardsController (client) et GroupGiftService (serveur) sur le
-- harnais du banc l884 (a53, a166 des notes partagées ; faux GroupService de ../l884-banc/stub.luau). Scénarios (run.sh) :
--   on       allumé : rien à 9 min 50 ; tuto en cours à 10 min : attend ; tuto fini mais une autre fenêtre « Menu »
--            allumée : attend ; masque du HUD (ouverture de colis) : attend ; tout libre : UI_Rewards s'ouvre seul sur
--            l'onglet Free Gift ; fermé, il ne revient plus de la séance (une fois) ;
--   claimed  allumé, cadeau du groupe déjà pris (profil) : jamais ouvert, même après 20 min ;
--   off      coupé : jamais ouvert seul après 20 min, comme avant.
-- Attentes en littéraux (600 s : la demande de Clément).

local ON = SCENARIO ~= "off"

SOURCES["stub/PlayerTitleService"] = [==[
local PlayerTitleService = {}
function PlayerTitleService.Republish() end
return PlayerTitleService
]==]
moduleScript(SERVICES, "PlayerTitleService", "stub/PlayerTitleService")
moduleScript(SERVICES, "GroupGiftService", "server/Services/GroupGiftService.luau")

advance(1000)
startServer()
days(10)
local Features = sharedModule("Config/Features")
local Rewards = sharedModule("Config/Rewards")
local CLAIM = Rewards.GroupGift.Claim

section("interrupteur et valeurs (" .. SCENARIO .. ")")
check((Features.FreeGiftAutoOpen == true) == ON and Features.FreeGiftAutoOpenDev ~= true, `FreeGiftAutoOpen = {tostring(ON)}, Dev coupé dans ce banc`)
check(Rewards.GroupGift.AutoOpenSeconds == 600, `Rewards.GroupGift.AutoOpenSeconds = 600 (lu {tostring(Rewards.GroupGift.AutoOpenSeconds)})`)

local data = newProfile8()
data.Tutorial = { Step = 13, Done = true }
data.Lifetime = { Heists = 0, Steals = 0, Defenses = 0, PlaySeconds = 0 }
data.BestHeistZone = 1
if SCENARIO == "claimed" then
	data.GroupGift = true
end
local p = join("Visiteur", data, 4001)
advance(1.5)
buildUi(p)
-- Onglet et page Free Gift (comme le banc l884).
local window = UI.screen.Root.Window
local giftTab = make("TextButton", { Name = "GiftTab", Text = "" }, UI.screen.Root.Tabs)
local giftSelected = make("ImageLabel", { Name = "Selected", Visible = false }, giftTab)
make("Frame", { Name = "TabAlert", Visible = false }, giftTab)
local page = make("Frame", { Name = "GiftPage", Visible = false }, window)
make("TextLabel", { Name = "RewardLabel", Text = "" }, page)
make("TextLabel", { Name = "ClaimHint", Text = "" }, page)
local claimButton = make("TextButton", { Name = "ClaimButton", Text = "CLAIM" }, page)
make("Frame", { Name = "DisabledShade", Visible = true }, claimButton)
-- Une autre fenêtre du groupe « Menu » (éteinte au départ).
local other = make("ScreenGui", { Name = "UI_Other", Enabled = false }, nil)
other:SetAttribute("ScreenGroup", "Menu")
other.Parent = p:FindFirstChild("PlayerGui")

games.client.PlaceId = 4242
-- Le harnais a53 ne pose que UI/Motion : HudMask (masques du HUD) ajouté ici, lu par RewardsController et Motion.
if CONTROLLERS:FindFirstChild("UI"):FindFirstChild("HudMask") == nil then
	moduleScript(CONTROLLERS:FindFirstChild("UI"), "HudMask", "client/Controllers/UI/HudMask.luau")
end
local t0 = now()
startClient(p)
advance(1)
local Controller = clientModule("RewardsController")
local uiFolder = CONTROLLERS:FindFirstChild("UI")
local HudMask = uiFolder and uiFolder:FindFirstChild("HudMask") and requireModule(uiFolder:FindFirstChild("HudMask"), "client")
local function at(seconds) -- avance jusqu'à t0 + seconds
	local left = t0 + seconds - now()
	if left > 0 then
		advance(left)
	end
end
local function isOpen()
	return UI.screen.Enabled == true and Controller.GetState().Open == true
end

local claimedAttr = p:GetAttribute(CLAIM.ClaimedAttribute)
if SCENARIO == "claimed" then
	check(claimedAttr == true, `cadeau déjà pris : attribut {CLAIM.ClaimedAttribute} = true (lu {tostring(claimedAttr)})`)
else
	check(claimedAttr == false, `cadeau pas pris : attribut {CLAIM.ClaimedAttribute} = false (lu {tostring(claimedAttr)})`)
end
check(not isOpen(), "au début : récompenses fermées")

section("avant 10 min")
at(590)
check(not isOpen(), "9 min 50 : rien d'ouvert")

if SCENARIO == "on" then
	section("10 min : tuto en cours, puis autre fenêtre, puis masque du HUD")
	p:SetAttribute("TutorialStep", 4)
	at(605)
	check(not isOpen(), "10 min 05, tuto en cours (TutorialStep 4) : attend")
	other.Enabled = true
	p:SetAttribute("TutorialStep", 0)
	advance(2)
	check(not isOpen(), "tuto fini, autre fenêtre « Menu » allumée : attend")
	check(other.Enabled == true, "l'autre fenêtre n'est pas fermée par le code")
	other.Enabled = false
	check(HudMask ~= nil and type(HudMask.Push) == "function", "(banc) HudMask chargé")
	if HudMask then
		HudMask.Push("Reveal", {})
		advance(2)
		-- Sous le masque, UI_Rewards serait éteint de toute façon (HudMask) : on lit l'état du contrôleur, pas Enabled.
		check(Controller.GetState().Open ~= true, "masque du HUD posé (ouverture de colis) : attend (état du contrôleur fermé)")
		HudMask.Pop("Reveal")
	end
	advance(1)
	check(isOpen(), "tout libre : UI_Rewards ouvert seul")
	check(Controller.GetState().Tab == "Gift" and page.Visible == true and giftSelected.Visible == true, `sur l'onglet Free Gift (lu {Controller.GetState().Tab}, page {tostring(page.Visible)})`)
	section("une fois par séance")
	click(UI.close)
	advance(1)
	check(not isOpen(), "fermé par le joueur")
	at(1900)
	check(not isOpen(), "20 min plus tard : pas rouvert")
else
	section("après 10 min")
	at(1200)
	check(not isOpen(), (if SCENARIO == "claimed" then "cadeau pris" else "coupé") .. " : jamais ouvert seul (20 min)")
end
summary(`scénario clement1412-{SCENARIO}`)

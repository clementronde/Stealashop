--!nocheck
-- Banc l898, partie « alerte » (L-898, UI-021 v4 ; Features.TheftAlertV4 / …Dev). SCENARIO (posé par run.sh) : « on » / « off ».
-- Faux UI_TheftAlert v4 de Clément (DEV v2406) : Banner (Position Y 0,385 et attribut Banner@PoliceStackY = 0,285), Title,
-- ThiefName, ItemName, Arrow, ItemChip > ItemIcon + ItemRate, Hint > HintLabel (texte d'origine « ... »). Ce que la victime voit :
--   - « HIT THEM! » dans HintLabel, l'icône ICON_<ItemId> dans ItemIcon, le revenu « $X/s » dans ItemRate, pas de chrono ;
--   - bloc POLICE visible (bouchon HudController) : Banner à Y 0,285 ; bloc parti : retour à 0,385 ;
--   - alerte d'intrusion (sans objet) : ItemChip caché ; objet sans icône livrée : ItemIcon caché, revenu écrit ;
--   - coupé : aucun des éléments ajoutés n'est touché, Banner ne bouge pas, rien d'autre ne change (Arrow tourne comme avant).
-- Attentes en littéraux : « Z1_CanetteDeSoda » rapporte 1 $/s (Config/Items, zone 1, rang 1) ; « Z1_PaquetDeChips » : 1,3 arrondi à 1 (RoundIncome, a493).
local FEATURES = "shared/Config/Features.luau"
local function setFeature(name, value)
	local text, n = string.gsub(SOURCES[FEATURES], "\n(%s+)" .. name .. " = %a+,", "\n%1" .. name .. " = " .. tostring(value) .. ",")
	assert(n == 1, `Features.{name} introuvable ({n})`)
	SOURCES[FEATURES] = text
end
local ON = SCENARIO == "on"
setFeature("TheftAlertV4", ON)
setFeature("TheftAlertV4Dev", false)

TUTO = {}
SOURCES["stub/TutorialService"] = [==[
local TutorialService = {}
function TutorialService.IsActive(player)
	return TUTO[player] == true
end
return TutorialService
]==]
moduleScript(SERVICES, "TutorialService", "stub/TutorialService")
SOURCES["stub/TelemetryService"] = [==[
local TelemetryService = {}
function TelemetryService.LogEconomy() end
function TelemetryService.LogEvent() end
return TelemetryService
]==]
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")

POLICE_SHOWN = false
SOURCES["stub/HudController"] = [==[
local H = {}
function H.IsPoliceTimerShown() return POLICE_SHOWN end
return H
]==]
moduleScript(CONTROLLERS, "HudController", "stub/HudController")

-- Icônes livrées par Clément : ReplicatedStorage/Assets/Icons/ICON_<ItemId> (Decal). Aucune pour les chips.
local icons = folder(ASSETS, "Icons")
make("Decal", { Name = "ICON_Z1_CanetteDeSoda", Texture = "rbxassetid://111" }, icons)

startServer()
local Features = sharedModule("Config/Features")

local ada = join("Ada", victimProfile())
local bob = join("Bob", newProfile())
local cy = join("Cy", newProfile())
for _, p in { ada, bob, cy } do
	giveBat(p)
end
local function steal(player, plot, slot)
	standBy(player, plot, slot)
	local index = plot:GetAttribute("PlotIndex")
	fireAs(player, "StealItem", index, slot, "Begin")
	advance(1.0)
	fireAs(player, "StealItem", index, slot, "End")
	flush()
	return CarryService.IsCarrying(player)
end

local function v4Screen(parent)
	local screen = make("ScreenGui", { Name = "UI_TheftAlert", Enabled = true, ResetOnSpawn = true })
	local banner = make("Frame", { Name = "Banner", Visible = true, Position = UDim2.new(0.5, 0, 0.385, 0) }, screen)
	banner:SetAttribute("Banner@PoliceStackY", 0.285)
	make("TextLabel", { Name = "Title", Text = "YOUR SHOP IS BEING ROBBED!" }, banner)
	make("TextLabel", { Name = "ThiefName", Text = "PLAYER" }, banner)
	make("TextLabel", { Name = "ItemName", Text = "ITEM" }, banner)
	make("ImageLabel", { Name = "Arrow", Rotation = 0, Visible = true }, banner)
	local chip = make("Frame", { Name = "ItemChip", Visible = false }, banner)
	make("ImageLabel", { Name = "ItemIcon", Image = "", Visible = false }, chip)
	make("TextLabel", { Name = "ItemRate", Text = "RATE", Visible = false }, chip)
	local hint = make("Frame", { Name = "Hint", Visible = true }, banner)
	make("TextLabel", { Name = "HintLabel", Text = "..." }, hint)
	screen.Parent = parent
	return screen
end
local screen = v4Screen(ada.PlayerGui)
local banner = screen.Banner
startClient(ada)
advance(1.2)
local adaShop = shopOf(ada)
local BASE_Y, STACK_Y = 0.385, 0.285
local function hasTimerText()
	for _, d in screen:GetDescendants() do
		if d:IsA("TextLabel") and (string.find(d.Text, "%d+s") ~= nil or string.find(d.Text, "POLICE", 1, true) ~= nil or string.find(d.Text, ":%d%d") ~= nil) then
			return d.Name
		end
	end
	return nil
end

section(`vol d'un objet avec icône ({SCENARIO})`)
check(Features.TheftAlertV4 == ON and Features.TheftAlertV4Dev == false, "interrupteur posé comme voulu")
check(breakDoor(bob, adaShop), "porte d'Ada cassée par Bob")
advance(0.15) -- 22/12 : l'alerte part au contrôle suivant, plus à l'image même
local intr = state()
check(intr.Active and intr.ItemName == "SHOP" and intr.ItemId == "", "porte cassée : alerte d'intrusion, sans objet")
if ON then
	check(screen.Banner.ItemChip.Visible == false, "intrusion : ItemChip caché (rien à montrer)")
	check(screen.Banner.Hint.HintLabel.Text == "HIT THEM!", "intrusion : « HIT THEM! » quand même")
end
check(steal(bob, adaShop, 1), "Bob prend la Canette de soda")
frame()
local s = state()
check(s.Active and not s.Fallback and screen.Enabled == true, "alerte sur l'écran de Clément")
check(s.ThiefName == "BOB" and s.ItemName == "SODA CAN", "pseudo et nom de l'objet écrits comme avant")
local chip = screen.Banner.ItemChip
if ON then
	check(screen.Banner.Hint.HintLabel.Text == "HIT THEM!", "HintLabel = « HIT THEM! »")
	check(chip.Visible == true and chip.ItemIcon.Visible == true and chip.ItemIcon.Image == "rbxassetid://111", "ItemIcon = ICON_Z1_CanetteDeSoda")
	check(chip.ItemRate.Visible == true and chip.ItemRate.Text == "$1/s", `ItemRate = « $1/s » (lu : « {chip.ItemRate.Text} »)`)
	check(hasTimerText() == nil, `aucun chrono ni « POLICE » sur le bandeau (trouvé : {tostring(hasTimerText())})`)
	check(near(banner.Position.Y.Scale, BASE_Y) and banner.Position.X.Scale == 0.5, "sans bloc POLICE : Banner à 0,385")
	POLICE_SHOWN = true
	advance(0.3)
	check(near(banner.Position.Y.Scale, STACK_Y) and banner.Position.X.Scale == 0.5, `bloc POLICE visible : Banner à 0,285 (lu {banner.Position.Y.Scale})`)
	POLICE_SHOWN = false
	advance(0.3)
	check(near(banner.Position.Y.Scale, BASE_Y), "bloc POLICE parti : Banner revient à 0,385")
	banner:SetAttribute("Banner@PoliceStackY", nil)
	POLICE_SHOWN = true
	advance(0.3)
	check(near(banner.Position.Y.Scale, BASE_Y), "sans l'attribut Banner@PoliceStackY : Banner ne bouge pas")
	banner:SetAttribute("Banner@PoliceStackY", "bas")
	advance(0.3)
	check(near(banner.Position.Y.Scale, BASE_Y), "attribut qui n'est pas un nombre : Banner ne bouge pas")
	banner:SetAttribute("Banner@PoliceStackY", STACK_Y)
	POLICE_SHOWN = false
else
	check(screen.Banner.Hint.HintLabel.Text == "...", "coupé : HintLabel pas touché")
	check(chip.Visible == false and chip.ItemIcon.Visible == false and chip.ItemIcon.Image == "", "coupé : ItemChip et ItemIcon pas touchés")
	check(chip.ItemRate.Visible == false and chip.ItemRate.Text == "RATE", "coupé : ItemRate pas touché")
	POLICE_SHOWN = true
	advance(0.3)
	check(near(banner.Position.Y.Scale, BASE_Y), "coupé : Banner ne bouge pas, même avec le bloc POLICE")
	POLICE_SHOWN = false
end
check(banner.Visible == true, "bandeau visible")
runHome(bob, adaShop)
check(not state().Active and screen.Enabled == false, "dépôt de Bob : alerte finie")
POLICE_SHOWN = false
advance(0.3)

section(`objet sans icône livrée ({SCENARIO})`)
advance(0.25)
check(steal(cy, adaShop, 2), "Cy prend le Paquet de chips (aucune icône livrée)")
frame()
s = state()
check(s.Active and s.ItemName == "BAG OF CHIPS", `alerte active, nom de l'objet écrit (lu « {tostring(s.ItemName)} »)`)
if ON then
	check(chip.ItemIcon.Visible == false, "pas d'icône livrée : ItemIcon caché")
	check(chip.ItemRate.Visible == true and chip.ItemRate.Text == "$1/s", `revenu écrit quand même (lu « {chip.ItemRate.Text} »)`)
	check(chip.Visible == true, "ItemChip visible")
end
runHome(cy, adaShop)
check(not state().Active, "dépôt de Cy : alerte finie")

check(not logHas("[TheftAlertController]", "WARN"), "aucune erreur du contrôleur")
summary(`scénario alerte ({SCENARIO})`)

--!nocheck
-- Banc l843ferme (L-843 point 2). Passe L843_PASS (run.sh) : « on » (WheelRewardsCloseOnLeave et …Dev allumés) ou « off »
-- (coupés). Attentes en littéraux : zones de 10 × 10 studs centrées en x = 60 (roue) et x = -60 (récompenses), marge de
-- sortie de 2 studs (Config/Hub.ExitMargin) : à x = 66,5 on est encore dedans (6,5 ≤ 7), à x = 68 dehors (8 > 7).
-- Régressions attrapées : écran pas fermé à la sortie ; fermé avant la marge (au bord) ; fermé alors qu'il a été ouvert loin
-- de la zone (bouton du HUD) ; interrupteur coupé qui ferme quand même ; une zone qui ferme l'écran de l'autre.
local ON = L843_PASS == "on"

advance(1000)
startServer()
days(10)
local ada = join("Ada", newProfile8(), 50)
advance(1.5)
local ui = buildUi(ada)
local qui = buildQuestUi(ada)
startClient(ada)
advance(0.5)

local WC = clientModule("WheelController")
local RC = clientModule("RewardsController")

local function zone(tag, x)
	local part = make("Part", { Name = "Zone", Size = Vector3.new(10, 1, 10), CFrame = CFrame.new(x, 0.5, 0), Anchored = true, CanCollide = false }, Workspace)
	addTag(part, tag)
	return part
end
zone("WheelZone", 60)
zone("RewardsZone", -60)

local function at(x)
	moveTo(ada, Vector3.new(x, 3, 0))
	advance(0.6)
end
local function wheelOpen()
	return WC.GetState().Open == true
end
local function rewardsOpen()
	return RC.GetState().Open == true
end

---------------------------------------------------------------- 1. roue
section(`1 roue (passe {L843_PASS})`)
at(60)
WC.Open() -- comme HubController à l'entrée de la zone WheelZone
advance(0.6)
check(wheelOpen() and qui.wheelGui.Enabled, "ouverte dans sa zone")
at(63)
check(wheelOpen(), "x = 63 (dans la zone) : ouverte")
at(66.5)
check(wheelOpen(), "x = 66,5 (dans la marge de sortie) : ouverte")
at(68)
if ON then
	check(not wheelOpen(), "x = 68 (sortie, au-delà de la marge) : fermée")
	advance(1)
	check(not qui.wheelGui.Enabled, "UI_Wheel éteint après l'animation de fermeture")
else
	check(wheelOpen(), "coupé : x = 68, toujours ouverte (comme avant)")
	click(qui.wheelClose)
	advance(0.6)
end
check(not wheelOpen(), "fermée avant la suite")

-- Ouverte loin de la zone (WheelButton du HUD) : la marche ne la ferme pas.
at(0)
click(qui.wheelButtons[1])
advance(0.6)
check(wheelOpen(), "WheelButton loin de la zone : ouverte")
at(30)
at(-30)
check(wheelOpen(), "ouverte loin de la zone : toujours ouverte après la marche")
click(qui.wheelClose)
advance(0.6)

-- Ouverte par WheelButton en étant dans la zone : la sortie la ferme aussi (allumé).
at(60)
click(qui.wheelButtons[1])
advance(0.6)
check(wheelOpen(), "WheelButton dans la zone : ouverte")
at(80)
check(wheelOpen() == not ON, if ON then "WheelButton dans la zone puis sortie : fermée" else "coupé : toujours ouverte")
if wheelOpen() then
	click(qui.wheelClose)
	advance(0.6)
end

---------------------------------------------------------------- 2. récompenses
section(`2 récompenses (passe {L843_PASS})`)
at(-60)
RC.Open() -- comme HubController à l'entrée de la zone RewardsZone
advance(0.6)
check(rewardsOpen(), "ouvertes dans leur zone")
at(-66.5)
check(rewardsOpen(), "x = -66,5 (dans la marge de sortie) : ouvertes")
at(-68)
if ON then
	check(not rewardsOpen(), "x = -68 (sortie) : fermées")
else
	check(rewardsOpen(), "coupé : x = -68, toujours ouvertes (comme avant)")
	click(ui.button)
	advance(0.6)
end
check(not rewardsOpen(), "fermées avant la suite")

-- Ouvertes loin de la zone (RewardsButton) : la marche ne les ferme pas.
at(0)
click(ui.button)
advance(0.6)
check(rewardsOpen(), "RewardsButton loin de la zone : ouvertes")
at(30)
at(-30)
check(rewardsOpen(), "ouvertes loin de la zone : toujours ouvertes après la marche")
click(ui.button)
advance(0.6)
check(not rewardsOpen(), "RewardsButton : refermées")

---------------------------------------------------------------- 3. chaque écran suit sa zone
section(`3 deux écrans, deux zones (passe {L843_PASS})`)
-- Les deux écrans sont du groupe « Menu » (un seul ouvert à la fois) : la roue, ouverte loin de sa zone, traverse la zone
-- des récompenses, et les récompenses, ouvertes loin de la leur, traversent celle de la roue.
at(0)
click(qui.wheelButtons[1])
advance(0.6)
check(wheelOpen(), "roue ouverte (loin de sa zone)")
at(-60)
at(-80)
check(wheelOpen(), "entrer puis sortir de la zone des récompenses ne ferme pas la roue")
click(qui.wheelClose)
advance(0.6)
at(0)
click(ui.button)
advance(0.6)
check(rewardsOpen(), "récompenses ouvertes (loin de leur zone)")
at(60)
at(80)
check(rewardsOpen(), "entrer puis sortir de la zone de la roue ne ferme pas les récompenses")

summary(`scénario l843ferme-{L843_PASS}`)

--!nocheck
-- Banc l898, partie « HUD » (L-898, UI-021 v4 ; Features.TheftAlertV4 / …Dev). Collé après la mise en place d'a21-hud (copie a126) et le
-- bouchon HeistController pilotable d'a149 (HEIST._fire). SCENARIO (posé par run.sh) : « on » / « off ».
--   on  : chrono de police « POLICE » + saut de ligne + « 9s » ; secondes décomptées ; même couleur de texte et mêmes dégradés qu'avant,
--         HUD.IsPoliceTimerShown vrai pendant la police seulement ; « HEIST: 6s » inchangé ;
--   off : « POLICE IN 9s » comme avant, couleurs identiques ; IsPoliceTimerShown reste vrai (il ne dépend pas de l'interrupteur).
local UiMotion = requireModule(ReplicatedStorage.Shared.Config.UiMotion, "server")
local HUDM = requireModule(controllers:FindFirstChild("HudController"), "client")
local ON = SCENARIO == "on"
local function sameColor(a, b)
	return a ~= nil and b ~= nil and a.R == b.R and a.G == b.G and a.B == b.B
end
local function text(n)
	return if ON then `POLICE\n{n}s` else `POLICE IN {n}s`
end

local timer = el(hud, "HeistTimer")
local HEIST = requireModule(controllers:FindFirstChild("HeistController"), "client")
ISA.UIGradient = ISA.UIGradient or { "UIComponent" }
PROPS.UIGradient = PROPS.UIGradient or {}
if PROPS.UIGradient.Enabled == nil then
	PROPS.UIGradient.Enabled = true
end
local box = new("Frame", { Name = "Box" }, timer)
local normal = new("UIGradient", { Name = "UIGradient", Enabled = true }, box)
local policeGradient = new("UIGradient", { Name = "PoliceGradient", Enabled = false }, box)

print(`\n== H1. Chrono de police ({SCENARIO})`)
check(HUDM.IsPoliceTimerShown() == false, "avant le chrono : bloc POLICE pas visible")
HEIST._fire("S1", serverNow() + 9, true)
step(0.1)
check(timer.Visible and timer.Text == text(9), `police à 9 s : « {timer.Text} »`)
check(HUDM.IsPoliceTimerShown() == true, "police : IsPoliceTimerShown vrai")
check(policeGradient.Enabled == true and normal.Enabled == false, "police : PoliceGradient allumé, Box.UIGradient éteint")
check(sameColor(timer.TextColor3, UiMotion.TimerTick.PoliceColor), "police : texte en PoliceColor")
step(2.1)
check(timer.Text == text(7), `police à 7 s : « {timer.Text} »`)
step(4.0)
check(timer.Text == text(3), `police à 3 s : « {timer.Text} »`)
check(sameColor(timer.TextColor3, UiMotion.TimerTick.PoliceColor) and policeGradient.Enabled == true, "police à 3 s : rouge et dégradé de police gardés")
check(string.find(timer.Text, "IN", 1, true) == (if ON then nil else 8), "« IN » absent seulement allumé")
HEIST._fire("S1", serverNow() + 6, false)
step(0.1)
check(timer.Text == "HEIST: 6s", `casse : « {timer.Text} » (inchangé)`)
check(HUDM.IsPoliceTimerShown() == false, "HEIST : IsPoliceTimerShown faux")
check(policeGradient.Enabled == false and normal.Enabled == true, "HEIST : Box.UIGradient revient")
HEIST._fire("S1", 0, false)
step(0.1)
check(not timer.Visible, "chrono fini : caché")
check(HUDM.IsPoliceTimerShown() == false, "chrono fini : IsPoliceTimerShown faux")
summary(`scénario HUD ({SCENARIO})`)

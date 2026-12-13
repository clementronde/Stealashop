-- Banc invisible, partie vigiles (L-832, règle de Cantin du 14/12 : invisible aux vigiles tant qu'il ne tient ni ne porte
-- d'objet ; visible de nouveau dès qu'il en tient un : repérage et poursuite normaux). Collé après les aides de
-- tests.a249.luau et tests.luau d'a193 (harnais d'a518 et L-602, comme sleepguards). Vrais GuardService, Guard/Invisible,
-- InvisibleService et CarryService. L'invisibilité est posée par InvisibleService.Grant (le reçu Robux est testé par la
-- partie monétisation, tests.luau).
--   gardeinv     interrupteur allumé : intrus poursuivi qui devient invisible : perdu, jamais attrapé, ni vigile ni policier
--                pour lui ; un objet en main : repéré de nouveau ; voleur qui porte un objet : poursuite qui continue ; invisible
--                qui braque : vigile dès la prise
--   gardeinvoff  coupé : Grant refusé, l'intrus reste poursuivi (mesure « avant »)
-- Attendus en littéraux, jamais recalculés par Guard/Invisible. Revue pr-test-analyzer : chaque contrôle dit la régression
-- qu'il attrape.
local GI = A193_SCENARIO
local ON_GI = GI == "gardeinv"
local Inv = Guard._Invisible
local InvS = requireModule(SERVICES:FindFirstChild("InvisibleService"), "server")
section(`invisible {GI}`)
check(Inv ~= nil and type(Inv.Hold) == "function" and type(Inv.Hidden) == "function",
	"GI0 Guard/Invisible chargé par GuardService (régression : module absent, les vigiles voient tout)")
check(InvS ~= nil and InvS.Config ~= nil and InvS.Config.Live == ON_GI, `GI0b Config/Boosts.Invisible : Live = {tostring(ON_GI)}`)

-- Intrus sans objet, sorti du magasin, poursuivi par le vigile d'intrus (visible).
local P = thief(speedFor(30))
advance(8)
place(P, OUT)
walk(P, FAR2)
check(Guard.ChaseIntruder(P, STORE_A), "GI1 intrus visible : vigile d'intrus lancé (mesure de départ)")
advance(2)
check(Guard.IsChased(P), "GI1b poursuite en cours")
check(not Inv.Hidden(P), "GI1c pas encore invisible")
local ok, detail = InvS.Grant(P)
advance(2 * FRAME)
if ON_GI then
	check(ok == true and Inv.Hidden(P), "GI2 invisible sans objet (" .. tostring(detail) .. ")")
	check(not Guard.IsChased(P), "GI3 le vigile le perd dès l'image suivante (régression : poursuite qui continue)")
	stop(P)
	local catches0 = #CATCHES
	advance(10)
	check(#CATCHES == catches0 and not Guard.IsChased(P), "GI4 arrêté 10 s : jamais attrapé ni repris (régression : capture d'un invisible)")
	check(not Guard.ChaseIntruder(P, STORE_A) and not Guard.IsChased(P), "GI5 nouvel intrus invisible : aucun vigile ne sort (spawnGuard)")
	-- Policier appelé par un témoin (WitnessService) : refusé avant sa création (la sonde note chaque champ lu après Target).
	local probeRead = {}
	local function probe()
		return setmetatable({ Target = P, Police = true }, {
			__index = function(_, k)
				probeRead[k] = true
				return nil
			end,
		})
	end
	check(Guard.StartDriverChase(probe()) == nil and next(probeRead) == nil, "GI6 policier pour un invisible : refusé avant sa création")
	-- Il prend un objet en main : visible de nouveau, pour les vigiles aussi.
	P:SetAttribute("HeldItem", "uid-gi")
	check(not Inv.Hidden(P), "GI7 objet en main : plus caché")
	table.clear(probeRead)
	Guard.StartDriverChase(probe())
	check(next(probeRead) ~= nil, "GI7b objet en main : la demande de policier va jusqu'à sa création")
	check(Guard.ChaseIntruder(P, STORE_A), "GI8 objet en main : repéré, vigile lancé (régression : invisible pour de bon)")
	advance(2)
	check(Guard.IsChased(P), "GI8b poursuivi normalement")
	P:SetAttribute("HeldItem", nil)
	advance(2 * FRAME)
	check(not Guard.IsChased(P), "GI8c objet rangé : perdu de nouveau")
	-- Voleur qui porte un objet volé, poursuivi, puis invisible : il reste visible, la poursuite continue.
	local P2, model2 = start249(speedFor(30))
	check(model2 ~= nil and Carry.IsCarrying(P2), "GI9 braquage : un vigile poursuit le voleur qui porte l'objet")
	advance(2)
	local ok2 = InvS.Grant(P2)
	advance(10 * FRAME)
	check(ok2 == true and not Inv.Hidden(P2) and Guard.IsChased(P2), "GI10 invisible mais porte un objet : visible, poursuite continue")
	-- Invisible AVANT de braquer : la prise de l'objet le rend visible, le vigile sort.
	advance(25)
	local P3 = thief(speedFor(30))
	advance(8)
	check(InvS.Grant(P3) == true and Inv.Hidden(P3), "GI11 invisible avant le braquage")
	local taken = heist(P3, STORE_A, OUT)
	walk(P3, FAR2)
	local model3 = nil
	for _ = 1, 150 do
		model3 = chaserOf(P3)
		if model3 then
			break
		end
		advance(FRAME)
	end
	check(taken ~= nil and Carry.IsCarrying(P3) and not Inv.Hidden(P3), "GI12 il prend l'objet : visible (Carrying)")
	check(model3 ~= nil, "GI13 dès la prise : un vigile sort et le poursuit (régression : vol invisible sans vigile)")
else
	check(ok == false and not Inv.Hidden(P), "GI2 coupé : Grant refusé, jamais caché")
	check(Guard.IsChased(P), "GI3 coupé : poursuite qui continue (mesure « avant »)")
	P:SetAttribute("InvisibleEndsAt", Workspace:GetServerTimeNow() + 60) -- même attribut posé à la main
	advance(10 * FRAME)
	check(not Inv.Hidden(P) and Guard.IsChased(P), "GI4 coupé : attribut posé à la main sans effet")
end
summary(`banc invisible {GI}`)

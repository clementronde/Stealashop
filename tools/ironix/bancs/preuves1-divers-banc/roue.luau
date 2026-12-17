--!nocheck
-- PREUVES-1, T-797 (P0) : « Tour de roue en cours à la sortie : lot donné en notification » (Features.WheelRewardsCloseOnLeave,
-- dans la candidate). Vrais WheelService (serveur) et WheelController (client) sur le faux Roblox d'a53 (harnais de l843ferme,
-- écran gris d'a266). Le faux TweenService d'a53 finit tout de suite : ici le tour de la roue (le tween de « Wheel ») dure
-- 4,5 s (Config/Wheel.SpinSeconds), pour qu'un tour soit vraiment en cours quand le joueur sort de la zone.
-- Passe P1_PASS : « candidate » (allumé : écran fermé à la sortie, lot en notification) ou « coupee » (main, éteint : écran
-- ouvert, lot dans Result, comme avant). Dans les deux : le lot est donné une fois par le serveur (rien de perdu).
-- Attendus en littéraux : secteur 5 imposé (« 15 MIN CASH »), revenu nul donc 15 × 50 $ (Rewards.MinCashPerMinute) = 750 $.
local CAND = P1_PASS == "candidate"

-- Notifications du client : un faux NotifyController noté (WheelController le cherche à côté de lui).
SOURCES["stub/NotifyController"] = [==[
local M = {}
function M.Show(message, kind)
	table.insert(NOTIFY_SHOWN, { message = message, kind = kind })
end
return M
]==]
NOTIFY_SHOWN = {}
moduleScript(CONTROLLERS, "NotifyController", "stub/NotifyController")

-- Le tween de la roue prend 4,5 s ; les autres (fondus de Motion) restent immédiats.
local TS = TweenService -- local du faux Roblox d'a53 (même bloc)
local create = TS.Create
TS.Create = function(self, inst, info, props)
	if inst.Name == "Wheel" and props.Rotation ~= nil then
		local tween = create(self, inst, info, {})
		function tween.Play(t)
			taskLib.delay(4.5, function() -- task du faux Roblox d'a53 (local du même bloc)
				for k, v in props do
					inst[k] = v
				end
				t.Completed:Fire("Enum.PlaybackState.Completed")
			end)
		end
		return tween
	end
	return create(self, inst, info, props)
end

advance(1000)
startServer()
days(10)
wheelTest("days 10") -- horloge de la roue : un tour gratuit du jour prêt (comme a266)
local ada = join("Ada", newProfile8(), 50)
advance(1.5)
buildUi(ada)
local qui = buildQuestUi(ada)
startClient(ada)
advance(0.5)
local WC = clientModule("WheelController")
local zonePart = make("Part", { Name = "Zone", Size = Vector3.new(10, 1, 10), CFrame = CFrame.new(60, 0.5, 0), Anchored = true, CanCollide = false }, Workspace)
addTag(zonePart, "WheelZone")
local function at(x)
	moveTo(ada, Vector3.new(x, 3, 0))
	advance(0.6)
end

section(`T-797 tour en cours à la sortie de la zone (passe {P1_PASS})`)
check(sharedModule("Config/Features").WheelRewardsCloseOnLeave == CAND, `T-797 interrupteur : WheelRewardsCloseOnLeave = {tostring(CAND)} (vue PROD de la passe)`)
at(60)
WC.Open() -- comme HubController à l'entrée de WheelZone
advance(1.2)
check(WC.GetState().Open == true, "T-797 roue ouverte dans sa zone")
check(WC.GetState().FreeReady == true, "T-797 un tour gratuit attend (SPIN possible)")
wheelTest("force 5")
local cash0 = dataOf(ada).Cash
local wr0 = #wheelResults(ada)
click(qui.spinButton)
advance(0.5)
check(WC.GetState().Spinning == true, "T-797 0,5 s après SPIN : le tour est en cours (Spinning)")
check(#wheelResults(ada) == wr0 + 1 and wheelResults(ada)[#wheelResults(ada)].args[1] == 5, "T-797 le serveur a tiré le secteur 5 (WheelResult)")
check(dataOf(ada).Cash == cash0 + 750, `T-797 lot donné par le serveur dès le tirage : +750 $ ({dataOf(ada).Cash - cash0})`)
at(68) -- 8 studs du centre : au-delà de la demi-taille 5 + Hub.ExitMargin 2
if CAND then
	check(WC.GetState().Open == false, "T-797 sortie pendant le tour : écran fermé")
else
	check(WC.GetState().Open == true, "T-797 coupé : sortie pendant le tour, écran toujours ouvert (comme avant)")
end
check(#NOTIFY_SHOWN == 0, "T-797 rien n'est annoncé avant la fin du tour")
advance(4.5)
check(WC.GetState().Spinning == false, "T-797 tour fini")
if CAND then
	local n = NOTIFY_SHOWN[1]
	check(#NOTIFY_SHOWN == 1 and n ~= nil and n.kind == "Info" and string.find(string.lower(n.message), "cash", 1, true) ~= nil and string.find(n.message, "750", 1, true) ~= nil,
		`T-797 lot annoncé une fois en notification Info : « {n and n.message or "rien"} »`)
	check(qui.result.Visible == false or qui.wheelGui.Enabled == false, "T-797 pas de Result sur un écran fermé")
else
	check(#NOTIFY_SHOWN == 0 and qui.result.Visible == true and string.find(qui.result.Text, "750", 1, true) ~= nil, `T-797 coupé : lot dans Result (« {qui.result.Text} »), pas de notification`)
end
check(dataOf(ada).Cash == cash0 + 750, `T-797 rien perdu ni doublé : +750 $ une seule fois ({dataOf(ada).Cash - cash0})`)
local wheelData = dataOf(ada).Wheel
check(wheelData ~= nil and wheelData.FreeDay ~= nil and wheelData.FreeDay > 0, "T-797 le tour gratuit du jour est bien pris (un seul tour, un seul lot)")
advance(5)
check(#NOTIFY_SHOWN == (if CAND then 1 else 0), `T-797 aucune 2e annonce plus tard ({#NOTIFY_SHOWN})`)

summary(`preuves1 roue {P1_PASS}`)

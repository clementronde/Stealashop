--!nocheck
-- Banc lot I, partie F-037 (Walk du robot de la boutique copiée depuis Guard_Z1). Mise en place du banc a96 (vrai BotService),
-- BOT_PASS posé par run.sh : "off" (BotWalkFromGuard et Dev coupés), "on" (BotWalkFromGuard = true, Guard_Z1 livré avec sa
-- Walk), "onmissing" (allumé, Guard_Z1 absent : repli sur l'ID d'avant), "onnowalk" (allumé, Guard_Z1 sans Walk),
-- "walkoff" (allumé, mais BotWalk et BotWalkDev coupés : aucune Walk, comme avant).
local OLD_ID = "rbxassetid://131553467994764"
local GUARD_ID = "rbxassetid://424242424242"
local assets = ReplicatedStorage:FindFirstChild("Assets") or folder(ReplicatedStorage, "Assets")
if BOT_PASS == "on" or BOT_PASS == "onnowalk" then
	local guards = assets:FindFirstChild("Guards") or folder(assets, "Guards")
	local guard = make("Model", { Name = "Guard_Z1" }, guards)
	local anims = folder(guard, "Animations")
	make("Animation", { Name = "Run", AnimationId = "rbxassetid://7" }, anims)
	if BOT_PASS == "on" then
		make("Animation", { Name = "Walk", AnimationId = GUARD_ID }, anims)
	end
end

makeExtraShops()
startBotServer()
local Features = sharedModule("Config/Features")
section(`Walk du robot (passe {BOT_PASS})`)
check(Features.BotWalkFromGuard == (BOT_PASS ~= "off" and BOT_PASS ~= "walkoff" or BOT_PASS == "walkoff"), "interrupteur BotWalkFromGuard posé pour la passe")
advance(BotConfig.ArriveDelay + 3)
local plot = BotService.GetBotPlot()
check(plot ~= nil, "le bot est arrivé")
local avatar = plot and plot:FindFirstChild("BotAvatar")
check(avatar ~= nil, "avatar BotAvatar présent")
local anims = avatar and avatar:FindFirstChild("Animations")
local walk = anims and anims:FindFirstChild("Walk")
if BOT_PASS == "walkoff" then
	check(walk == nil, "Walk du robot coupée (BotWalk) : aucune Walk, comme avant")
else
	check(walk ~= nil and walk.ClassName == "Animation", "Walk présente dans BotAvatar/Animations")
	if BOT_PASS == "on" then
		check(walk and walk.AnimationId == GUARD_ID, `Walk copiée de Guard_Z1 (trouvé {walk and walk.AnimationId})`)
		local source = assets.Guards.Guard_Z1.Animations.Walk
		check(walk ~= source and source.AnimationId == GUARD_ID, "copie, pas l'objet du vigile lui-même")
	else
		check(walk and walk.AnimationId == OLD_ID, `{BOT_PASS} : Walk à l'ID d'avant (trouvé {walk and walk.AnimationId})`)
	end
end
check(not logHas("[BotService]", "WARN"), "aucun avertissement de BotService")
print(`passe {BOT_PASS}`)
summary("scénario presence")

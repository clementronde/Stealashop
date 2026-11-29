--!nocheck
-- LAB, Play (capture-jambes, 29/11 ; règle de Cantin : une fois la capture confirmée par le serveur, les coups suivants ne
-- font plus de dégâts, Features.NoHitWhenCaught / NoHitWhenCaughtDev, refus dans WindowService).
-- Côté serveur, avec les vrais services : à coller dans la Source d'un Script créé pendant le Play, rangé dans
-- ServerScriptService (execute_luau a sa propre copie des modules, il ne voit pas l'état du jeu). Un seul joueur dans le
-- Play, dans le couloir. Rien n'est sauvegardé ; les surcharges d'interrupteurs et l'attribut ChaseV3Test sont remis à la
-- fin. Lecture : les lignes « [LAB capture-frappe] » de la sortie (environ 1 min 30 en tout).
--
-- Pour chaque configuration (valeurs posées par la commande d'admin LiveFeatures.SetAdmin, X et XDev ensemble, et par
-- workspace.ChaseV3Test, lu à chaque appel en Studio) :
--   PROD   ChaseV3 faux, GuardCatchRagdoll faux, GuardCatchRagdollOnly faux, NoHitWhenCaught vrai
--   DEV    ChaseV3 vrai, GuardCatchRagdoll vrai, GuardCatchRagdollOnly vrai, NoHitWhenCaught vrai
--   OFF    comme PROD, NoHitWhenCaught faux (la règle d'avant)
-- un vigile du magasin de zone 1 le plus proche poursuit le joueur immobile (GuardService.ChaseIntruder, comme un intrus
-- resté dedans à la fin du chrono) ; à la capture, trois coups sur une cible d'événement LAB_CaptureFrappe (même remote
-- et même chaîne de contrôles qu'une vitrine : WindowService._Hit), le joueur reposé à 3 studs d'elle, outil de casse en
-- main : C1 dans l'image de la capture (l'impact d'un coup lancé avant elle), C2 1 s après, C3 à la fin de
-- l'étourdissement. Pour chacun : PV de la cible avant et après (attribut HP, écrit au tick). Attendu : PROD et DEV, C1
-- et C2 sans dégât, C3 compté ; OFF, les trois comptés.
-- Cible d'événement et non la vitrine du magasin : une vitrine de zone 1 a 4 PV, un coup compté l'aurait cassée et ouvert
-- un braquage au milieu de l'essai.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local TAG = "[LAB capture-frappe]"
local function say(text: string)
	print(`{TAG} {text}`)
end

local Shared = ReplicatedStorage.Shared
local Services = ServerScriptService.Server.Services
local GameEnv = require(Shared.Config.GameEnv)
if GameEnv.IsLab ~= true then
	warn(`{TAG} pas le jeu LAB (GameId {game.GameId}) : rien fait`)
	return
end
local GuardService = require(Services.GuardService)
local WindowService = require(Services.WindowService)
local AntiCheatService = require(Services.AntiCheatService)
local CatchRagdoll = require(Services.Guard.CatchRagdoll)
local LiveFeatures = require(Shared.LiveFeatures)
local ChaseV3 = require(Shared.ChaseV3)
if type(WindowService._Hit) ~= "function" then
	warn(`{TAG} WindowService._Hit absent : scripts du LAB pas à la révision de la branche capture-jambes`)
	return
end

local player = Players:GetPlayers()[1]
if player == nil or player.Character == nil then
	warn(`{TAG} aucun joueur avec un personnage dans le Play`)
	return
end

local CONFIGS = {
	{ Name = "PROD", V3 = false, Ragdoll = false, Rule = true },
	{ Name = "DEV", V3 = true, Ragdoll = true, Rule = true },
	{ Name = "OFF", V3 = false, Ragdoll = false, Rule = false },
}
local SWITCHES = { "GuardCatchRagdoll", "GuardCatchRagdollOnly", "NoHitWhenCaught" }

local function setSwitch(name: string, value: boolean?)
	for _, key in { name, name .. "Dev" } do
		local ok, message = LiveFeatures.SetAdmin(player, key, value)
		if not ok then
			warn(`{TAG} SetAdmin({key}, {tostring(value)}) refusé : {message}`)
		end
	end
end

-- Le magasin PNJ de zone 1 le plus proche du joueur.
local function nearestStore(): Model?
	local root = player.Character:FindFirstChild("HumanoidRootPart")
	local best, bestDistance = nil, math.huge
	for _, store in CollectionService:GetTagged("NPCStore") do
		if store:IsA("Model") and store:GetAttribute("Zone") == 1 and store:IsDescendantOf(Workspace) then
			local d = (store:GetPivot().Position - root.Position).Magnitude
			if d < bestDistance then
				best, bestDistance = store, d
			end
		end
	end
	return best
end

local function equipTool(): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid == nil then
		return false
	end
	for _, container in { character, player:FindFirstChild("Backpack") } do
		for _, child in (if container then container:GetChildren() else {}) do
			if child:IsA("Tool") and child:GetAttribute("ToolId") ~= nil then
				if child.Parent ~= character then
					humanoid:EquipTool(child)
				end
				return true
			end
		end
	end
	return false
end

local function placeAt(position: Vector3, look: Vector3)
	local character = player.Character
	AntiCheatService.Allow(player, 1, "LAB capture-frappe")
	character:PivotTo(CFrame.lookAt(position, position + look))
end

local store = nearestStore()
if store == nil then
	warn(`{TAG} aucun magasin PNJ de zone 1 dans la map`)
	return
end
-- Point d'essai : 18 studs devant le magasin, côté rue (z = 0), hors du volume Bounds.
local storeAt = store:GetPivot().Position
local side = if storeAt.Z > 0 then -1 else 1
local spot = Vector3.new(storeAt.X, storeAt.Y + 3, storeAt.Z + side * 18)
local target = Instance.new("Model")
target.Name = "LAB_CaptureFrappe"
local box = Instance.new("Part")
box.Name = "Box"
box.Anchored = true
box.CanCollide = false
box.Size = Vector3.new(4, 4, 4)
box.CFrame = CFrame.new(spot + Vector3.new(6, 0, 0))
box.Parent = target
target.Parent = Workspace
local targetId = WindowService.AddTarget(target, 1e6)
if targetId == nil then
	warn(`{TAG} AddTarget refusé`)
	target:Destroy()
	return
end
local hitPoint = box.Position + Vector3.new(0, 0, side * 3)

local function hpNow(): number
	task.wait(0.15) -- PV écrits au tick (10 par seconde)
	return target:GetAttribute("HP")
end

-- Un coup : joueur reposé à 3 studs de la cible, outil en main, puis HitWindow par la chaîne de WindowService.
local function strike(label: string, caughtAt: number)
	local before = target:GetAttribute("HP")
	placeAt(hitPoint, -side * Vector3.zAxis)
	local equipped = equipTool()
	local at = os.clock() - caughtAt
	WindowService._Hit(player, targetId)
	local after = hpNow()
	say(string.format("    %s, %.3f s après la capture (étourdi : %s, outil en main : %s) : PV %s → %s (%s)",
		label, at, tostring(GuardService.IsStunned(player)), tostring(equipped), tostring(before), tostring(after),
		if after < before then `{before - after} de dégâts` else "aucun dégât"))
end

local previousV3 = Workspace:GetAttribute("ChaseV3Test")
for _, config in CONFIGS do
	-- Plus attrapé ni poursuivi (essai précédent fini).
	local waited = 0
	while (GuardService.IsStunned(player) or GuardService.IsChased(player)) and waited < 20 do
		task.wait(0.5)
		waited += 0.5
	end
	Workspace:SetAttribute("ChaseV3Test", config.V3)
	setSwitch("GuardCatchRagdoll", config.Ragdoll)
	setSwitch("GuardCatchRagdollOnly", config.Ragdoll)
	setSwitch("NoHitWhenCaught", config.Rule)
	say(string.format("%s : ChaseV3 %s, GuardCatchRagdoll %s, GuardCatchRagdollOnly %s, NoHitWhenCaught %s (lus : ChaseV3.Enabled %s, CatchRagdoll.On %s, LiveFeatures.On NoHitWhenCaught %s)",
		config.Name, tostring(config.V3), tostring(config.Ragdoll), tostring(config.Ragdoll), tostring(config.Rule),
		tostring(ChaseV3.Enabled()), tostring(CatchRagdoll.On()), tostring(LiveFeatures.On("NoHitWhenCaught"))))
	placeAt(spot, -side * Vector3.zAxis)
	task.wait(0.5)
	local caughtAt: number? = nil
	local c1Done = false
	local stop = GuardService.OnCatch(function(caught)
		if caught == player and caughtAt == nil then
			local at = os.clock()
			caughtAt = at
			-- C1 : juste après la capture, dans la même image (task.defer : une fois la capture du vigile finie).
			task.defer(function()
				strike("C1 coup dans l'image de la capture", at)
				c1Done = true
			end)
		end
	end)
	if not GuardService.ChaseIntruder(player, store) then
		say(`{config.Name} : ChaseIntruder refusé (zone safe, déjà poursuivi, cinématique ?) : essai sauté`)
		stop()
		continue
	end
	local t0 = os.clock()
	while caughtAt == nil and os.clock() - t0 < 25 do
		task.wait()
	end
	stop()
	if caughtAt == nil then
		say(`{config.Name} : pas de capture en 25 s : essai sauté`)
		continue
	end
	say(`{config.Name} : capturé (ragdoll : {tostring(CatchRagdoll.IsDown(player))})`)
	while not c1Done and os.clock() - caughtAt < 3 do
		task.wait()
	end
	task.wait(math.max(1 - (os.clock() - caughtAt), 0))
	strike("C2 coup 1 s après", caughtAt)
	local t1 = os.clock()
	while GuardService.IsStunned(player) and os.clock() - t1 < 10 do
		task.wait()
	end
	say(string.format("%s : étourdi jusqu'à %.2f s après la capture", config.Name, os.clock() - caughtAt))
	task.wait(0.3)
	strike("C3 coup après l'étourdissement", caughtAt)
end

Workspace:SetAttribute("ChaseV3Test", previousV3)
for _, name in SWITCHES do
	setSwitch(name, nil)
end
WindowService.RemoveTarget(targetId)
target:Destroy()
say("fini : surcharges d'interrupteurs et ChaseV3Test remis, cible retirée")

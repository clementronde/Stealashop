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
-- resté dedans à la fin du chrono ; sans objet, il tient son outil, un porteur non). Le joueur, outil de casse en main, à
-- 3 studs d'une cible d'événement LAB_CaptureFrappe (même remote et même chaîne de contrôles qu'une vitrine :
-- WindowService._Hit), frappe à chaque image pendant que le vigile vient. Décision de Cantin (29/11) : l'ordre des
-- événements côté serveur tranche.
--   C0 le dernier coup dont le serveur a validé l'impact avant la capture : compté ;
--   C1 le premier coup reçu après la capture (task.defer depuis GuardService.OnCatch, même image) : aucun dégât ;
--   C2 1 s après : aucun dégât ; C3 à la fin de l'étourdissement : compté.
-- Ordre réel tel que le serveur l'a vu : chaque coup validé (WindowService.OnHit) et la capture (GuardService.OnCatch)
-- sont numérotés et horodatés (os.clock du serveur), avec les PV de la cible avant et après (1e6 moins les dégâts reçus).
-- Attendu : PROD et DEV, C0 compté, C1 et C2 sans dégât, C3 compté ; OFF, C1 à C3 comptés.
-- Cible d'événement et non la vitrine du magasin : une vitrine de zone 1 a 4 PV, un coup compté l'aurait cassée et ouvert
-- un braquage au milieu de l'essai.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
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

-- Journal du serveur : coups validés sur la cible (OnHit) et capture du joueur (OnCatch), numérotés dans l'ordre vu.
local seq = 0
local log = {}
local hp = 1e6 -- PV de la cible : 1e6 moins les dégâts reçus (cible d'événement : ni régénération ni reconstruction)
local function record(kind: string, damage: number?)
	seq += 1
	local before = hp
	if damage then
		hp -= damage
	end
	local event = { kind = kind, seq = seq, t = os.clock(), damage = damage, before = before, after = hp }
	table.insert(log, event)
	return event
end
WindowService.OnHit(function(_p, id, _kind, _model, damage)
	if id == targetId then
		record("coup", damage)
	end
end)

local function describe(event, origin: number): string
	if event.kind == "capture" then
		return string.format("n° %d capture, t = %+.3f s", event.seq, event.t - origin)
	end
	return string.format("n° %d coup validé, t = %+.3f s, PV %d → %d (%d de dégâts)", event.seq, event.t - origin,
		event.before, event.after, event.damage)
end

-- Un coup : joueur reposé à 3 studs de la cible, outil en main, puis HitWindow par la chaîne de WindowService.
local function strike(label: string, caughtAt: number)
	placeAt(hitPoint, -side * Vector3.zAxis)
	local equipped = equipTool()
	local before, count = hp, #log
	local at = os.clock() - caughtAt
	WindowService._Hit(player, targetId)
	local event = if #log > count then log[#log] else nil
	say(string.format("    %s, %+.3f s après la capture (étourdi : %s, outil en main : %s) : %s",
		label, at, tostring(GuardService.IsStunned(player)), tostring(equipped),
		if event then describe(event, caughtAt) else `refusé, aucun dégât (PV {before} → {hp})`))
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
	placeAt(hitPoint, -side * Vector3.zAxis)
	equipTool()
	task.wait(0.5)
	local first = #log + 1
	local catchEvent = nil
	local c1Done = false
	local hitting: RBXScriptConnection? = nil
	local stop = GuardService.OnCatch(function(caught)
		if caught == player and catchEvent == nil then
			catchEvent = record("capture")
			if hitting then
				hitting:Disconnect()
			end
			-- C1 : capture d'abord, le coup reçu juste après, dans la même image (une fois la capture du vigile finie).
			local at = catchEvent.t
			task.defer(function()
				strike("C1 capture d'abord, coup reçu juste après", at)
				c1Done = true
			end)
		end
	end)
	if not GuardService.ChaseIntruder(player, store) then
		say(`{config.Name} : ChaseIntruder refusé (zone safe, déjà poursuivi, cinématique ?) : essai sauté`)
		stop()
		continue
	end
	-- C0 : un coup à chaque image tant que la capture n'est pas venue (le dernier validé avant elle est C0).
	hitting = RunService.Heartbeat:Connect(function()
		if catchEvent == nil then
			WindowService._Hit(player, targetId)
		end
	end)
	local t0 = os.clock()
	while catchEvent == nil and os.clock() - t0 < 25 do
		task.wait()
	end
	if hitting then
		hitting:Disconnect()
	end
	stop()
	if catchEvent == nil then
		say(`{config.Name} : pas de capture en 25 s : essai sauté`)
		continue
	end
	say(`{config.Name} : capturé (ragdoll : {tostring(CatchRagdoll.IsDown(player))})`)
	while not c1Done and os.clock() - catchEvent.t < 3 do
		task.wait()
	end
	local c0 = nil
	for i = first, #log do
		if log[i].kind == "coup" and log[i].seq < catchEvent.seq then
			c0 = log[i]
		end
	end
	say(`    ordre vu par le serveur (t compté depuis la capture) :`)
	say(`      C0 impact validé avant la capture : {if c0 then describe(c0, catchEvent.t) else "aucun (le joueur n'a rien validé avant)"}`)
	say(`      {describe(catchEvent, catchEvent.t)}`)
	for i = first, #log do
		if log[i].seq > catchEvent.seq then
			say(`      après : {describe(log[i], catchEvent.t)}`)
		end
	end
	task.wait(math.max(1 - (os.clock() - catchEvent.t), 0))
	strike("C2 coup 1 s après", catchEvent.t)
	local t1 = os.clock()
	while GuardService.IsStunned(player) and os.clock() - t1 < 10 do
		task.wait()
	end
	say(string.format("%s : étourdi jusqu'à %.2f s après la capture", config.Name, os.clock() - catchEvent.t))
	task.wait(0.3)
	strike("C3 coup après l'étourdissement", catchEvent.t)
end

Workspace:SetAttribute("ChaseV3Test", previousV3)
for _, name in SWITCHES do
	setSwitch(name, nil)
end
WindowService.RemoveTarget(targetId)
target:Destroy()
say("fini : surcharges d'interrupteurs et ChaseV3Test remis, cible retirée")

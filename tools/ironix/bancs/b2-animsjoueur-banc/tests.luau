-- Banc b2-animsjoueur : FLAG (interrupteur PlayerAnimsL526 vu par LiveFeatures.On), SOURCES, AFK_SOURCE posés par run.sh.
local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	elseif VERBOSE then
		print("ok : " .. what)
	end
end

-- Bouchons ------------------------------------------------------------------------------------------------------
local function obj(name, props)
	local o = { Name = name, _children = {}, _attrs = {} }
	for k, v in props or {} do o[k] = v end
	function o:FindFirstChild(n) return self._children[n] end
	function o:WaitForChild(n) return self._children[n] end
	function o:IsA(c) return self.ClassName == c end
	function o:GetAttribute(n) return self._attrs[n] end
	function o:FindFirstChildOfClass(c) for _, ch in self._children do if ch.ClassName == c then return ch end end return nil end
	return o
end
local function add(parent, child) parent._children[child.Name] = child child.Parent = parent return child end

local function signal()
	local s = { fns = {} }
	function s:Connect(fn) table.insert(self.fns, fn) return { Disconnect = function() end } end
	function s:Fire(...) for _, f in self.fns do f(...) end end
	return s
end

local liveModule = obj("LiveFeatures", { ClassName = "ModuleScript", exports = { On = function(name) return name == "PlayerAnimsL526" and FLAG == true end } })
local shared = add(obj("ReplicatedStorage"), obj("Shared"))
add(shared, liveModule)
local heartbeat, inputBegan = signal(), signal()
local player = obj("Player", { ClassName = "Player" })
local character = obj("Character", { ClassName = "Model" })
local humanoid = add(character, obj("Humanoid", { ClassName = "Humanoid", Health = 100, MoveDirection = { Magnitude = 0 } }))
local root = add(character, obj("HumanoidRootPart", { ClassName = "BasePart", AssemblyLinearVelocity = { Magnitude = 0 } }))
player.Character = character
local services = {
	Players = { LocalPlayer = player },
	ReplicatedStorage = shared.Parent,
	RunService = { Heartbeat = heartbeat, IsStudio = function() return false end },
	UserInputService = { InputBegan = inputBegan },
}
game = { GetService = function(_, n) return services[n] end }

local played, stopped = {}, {}
local animModule = obj("AnimationController", { ClassName = "ModuleScript", exports = {
	PlayPlayer = function(name) table.insert(played, name) return { Name = name } end,
	StopPlayer = function(name) table.insert(stopped, name) end,
} })
local controllers = obj("Controllers")
add(controllers, animModule)
script = { Parent = controllers }
function require(m) return m.exports end

local function count(list, name) local n = 0 for _, v in list do if v == name then n += 1 end end return n end

-- Contrat et interrupteurs (texte) --------------------------------------------------------------------------------
local contract = SOURCES["shared/Contract/Animations.luau"]
check(contract:find('{ Name = "Sleep", Loop = true, Priority = "Idle", Marker = "Snore" }', 1, true) ~= nil, "contrat : Sleep (boucle, Idle, Snore)")
check(contract:find('{ Name = "Collect", Loop = false, Priority = "Action", Marker = "Collect", UpperBodyOnly = true }', 1, true) ~= nil, "contrat : Collect (Action, Collect, haut du corps)")
local features = SOURCES["shared/Config/Features.luau"]
check(features:find("\tPlayerAnimsL526 = true,", 1, true) ~= nil and features:find("\tPlayerAnimsL526Dev = true,", 1, true) ~= nil, "interrupteurs : PROD et DEV allumés (alignement du 17/12 tard)")

-- Collect : le vrai PlayCollectAnimation, extrait de DisplayController ------------------------------------------------
local display = SOURCES["client/Controllers/DisplayController.luau"]
local fnText = display:match("(function DisplayController%.PlayCollectAnimation%(%)[^\n]*\n.-\nend)\n")
check(fnText ~= nil, "DisplayController.PlayCollectAnimation présente")
local DisplayController = {}
local pcollect = loadstring("local DisplayController, ReplicatedStorage, script, COLLECT_ANIMATION = ...\n" .. (fnText or "function DisplayController.PlayCollectAnimation() return false end"):gsub("^function DisplayController%.PlayCollectAnimation", "DisplayController.PlayCollectAnimation = function"))
check(pcollect ~= nil, "extrait de PlayCollectAnimation compile")
if pcollect then
	pcollect(DisplayController, shared.Parent, script, "Collect")
	local res = DisplayController.PlayCollectAnimation()
	if FLAG then
		check(res == true and count(played, "Collect") == 1, "allumé : Collect jouée une fois à l'encaissement")
	else
		check(res == false and #played == 0, "coupé : Collect pas jouée, comme avant")
	end
end
-- Câblage : seulement dans la branche du propriétaire de la plaque
check(display:find("OWNER_ATTRIBUTE) == localPlayer.UserId then\n\t\tDisplayController.PlayCollectAnimation()", 1, true) ~= nil, "câblage : appelée dans la branche du propriétaire de onCashCollect")

-- Sleep : AfkController chargé entier, scénario en tics de Heartbeat ------------------------------------------------------
played, stopped = {}, {}
local Afk = loadstring(AFK_SOURCE:gsub("^%-%-!strict", ""))()
check(Afk ~= nil, "AfkController charge")
Afk.Start()
local function run(seconds) for _ = 1, math.floor(seconds / 0.25 + 0.5) do heartbeat:Fire(0.25) end end
run(119)
check(count(played, "Sleep") == 0, "119 s immobile : pas de Sleep")
run(2)
if FLAG then
	check(count(played, "Sleep") == 1, "allumé : Sleep à 120 s")
	run(60)
	check(count(played, "Sleep") == 1, "allumé : Sleep jouée une seule fois (boucle de l'animation)")
	inputBegan:Fire({}, false)
	run(0.5)
	check(count(stopped, "Sleep") == 1, "allumé : une touche arrête Sleep")
	run(119)
	check(count(played, "Sleep") == 1, "allumé : le compteur repart de zéro après la touche")
	run(2)
	check(count(played, "Sleep") == 2, "allumé : Sleep de nouveau 120 s après")
	root.AssemblyLinearVelocity = { Magnitude = 8 }
	run(0.5)
	check(count(stopped, "Sleep") == 2, "allumé : un déplacement arrête Sleep")
	root.AssemblyLinearVelocity = { Magnitude = 0 }
	player._attrs.TrainingMachine = "Treadmill"
	run(300)
	check(count(played, "Sleep") == 2, "allumé : jamais sur un tapis")
	player._attrs.TrainingMachine = nil
	humanoid.Health = 0
	run(300)
	check(count(played, "Sleep") == 2, "allumé : jamais mort")
else
	check(#played == 0 and #stopped == 0, "coupé : Sleep jamais jouée, rien arrêté, comme avant")
	run(400)
	check(#played == 0 and #stopped == 0, "coupé : toujours rien après 400 s")
end

print(string.format("%d vérification(s), %d échec(s)", checks, fails))

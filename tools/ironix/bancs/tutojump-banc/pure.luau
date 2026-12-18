-- Banc tutojump (Cantin 18/12, Features.TutoJumpHint) : tuto v7, « THEN JUMP TO GET OFF » sous RUN ON THE TREADMILL, puis JUMP TO
-- GET OFF THE TREADMILL l etape du tapis finie et le joueur encore dessus. SOURCES, VERBOSE, PASS : poses par run.sh. Attentes a la main.
local checks, fails = 0, 0
local function check(cond: any, label: string)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label)
	end
end
local function has(name: string, needle: string): boolean
	local text = SOURCES[name]
	return text ~= nil and string.find(text, needle, 1, true) ~= nil
end
local function near(a: number?, b: number): boolean
	return a ~= nil and math.abs(a - b) < 1e-6
end

---------------------------------------------------------------- faux Roblox minimal (Config/Tutorial et ses voisins)
local function anyCtor(kind: string)
	return setmetatable({}, {
		__index = function(_, key)
			if key == "zero" or key == "one" then
				return { kind = kind }
			end
			return function(...)
				return { kind = kind, args = { ... } }
			end
		end,
	})
end
local function vector(x, y, z)
	return { X = x or 0, Y = y or 0, Z = z or 0 }
end
Vector3 = { new = vector, zero = vector(0, 0, 0) }
Vector2 = { new = function(x, y)
	return { X = x, Y = y }
end, zero = { X = 0, Y = 0 } }
Color3 = anyCtor("Color3")
UDim2 = anyCtor("UDim2")
UDim = anyCtor("UDim")
CFrame = anyCtor("CFrame")
ColorSequence = anyCtor("ColorSequence")
NumberSequence = anyCtor("NumberSequence")
NumberRange = anyCtor("NumberRange")
ColorSequenceKeypoint = anyCtor("ColorSequenceKeypoint")
NumberSequenceKeypoint = anyCtor("NumberSequenceKeypoint")
TweenInfo = anyCtor("TweenInfo")
BrickColor = anyCtor("BrickColor")
local function enumProxy(path: string): any
	return setmetatable({}, {
		__index = function(_, key)
			return enumProxy(path .. "." .. tostring(key))
		end,
		__tostring = function()
			return path
		end,
	})
end
Enum = enumProxy("Enum")

local NodeMethods = {}
local NodeMT = {}
NodeMT.__index = function(self, key)
	local method = NodeMethods[key]
	if method then
		return method
	end
	return rawget(self, "_children")[key]
end
local function node(name: string, parent: any, className: string, source: string?): any
	local self = setmetatable({ Name = name, Parent = parent, ClassName = className, Source = source, _children = {}, _order = {} }, NodeMT)
	if parent then
		parent._children[name] = self
		table.insert(parent._order, self)
	end
	return self
end
function NodeMethods.GetChildren(self)
	return table.clone(self._order)
end
function NodeMethods.FindFirstChild(self, name: string)
	return self._children[name]
end
function NodeMethods.WaitForChild(self, name: string)
	return self._children[name] or error(`WaitForChild : {name} absent sous {self.Name}`)
end
function NodeMethods.IsA(self, className: string)
	return self.ClassName == className or className == "Instance"
end
function NodeMethods.GetAttribute()
	return nil
end

local tree = node("game", nil, "DataModel")
local replicated = node("ReplicatedStorage", tree, "ReplicatedStorage")
local sharedRoot = node("Shared", replicated, "Folder")
for path, source in SOURCES do
	if string.sub(path, 1, 7) == "shared/" then
		local parts = string.split(path, "/")
		local current = sharedRoot
		for i = 2, #parts - 1 do
			current = current:FindFirstChild(parts[i]) or node(parts[i], current, "Folder")
		end
		node(string.gsub(parts[#parts], "%.luau$", ""), current, "ModuleScript", source)
	end
end
local fakeGame = { GetService = function(_, name)
	return node(name, tree, name)
end }
local cache = {}
local function fakeRequire(m: any): any
	if type(m) ~= "table" or rawget(m, "Source") == nil then
		error("require : pas un module du faux arbre")
	end
	if cache[m] ~= nil then
		return cache[m]
	end
	local chunk = assert(loadstring("local script, require, game = ...\n" .. m.Source, m.Name))
	local result = chunk(m, fakeRequire, fakeGame)
	cache[m] = result
	return result
end

local Config = sharedRoot:FindFirstChild("Config")
local Tutorial = fakeRequire(Config:FindFirstChild("Tutorial"))
local Features = fakeRequire(Config:FindFirstChild("Features"))
local ok, V4 = pcall(fakeRequire, sharedRoot:FindFirstChild("TutorialV4"))
check(ok and type(V4) == "table", `Shared/TutorialV4 se charge ({if ok then "ok" else tostring(V4)})`)
if not ok then
	print(`banc tutojump ({PASS}) : {checks} vérification(s), {fails} échec(s)`)
	return
end
local F = "shared/Config/Features.luau"
local VC = "client/Controllers/TutorialV4Controller.luau"

---------------------------------------------------------------- interrupteur
local gateDev = V4.On(Features, true, "TutoJumpHint")
local gateProd = V4.On(Features, false, "TutoJumpHint")
if PASS == "off" then
	check(gateDev == false and gateProd == false, "coupé : TutoJumpHint éteint en PROD et au DEV")
else
	check(Features.TutoJumpHint == true and Features.TutoJumpHintDev == true, "Features : TutoJumpHint = true, TutoJumpHintDev = true")
	check(gateDev == true and gateProd == true, "TutoJumpHint : PROD et DEV allumés")
end
check(has(VC, 'ctx.jumpHint = jumpHint') and has(VC, 'local jumpHint = v7 and TutorialV4.On(Features, isDev, "TutoJumpHint")'), "contrôleur : ctx.jumpHint = v7 et interrupteur TutoJumpHint")

---------------------------------------------------------------- textes (littéraux)
local C7 = Tutorial.V7
check(C7.Texts.JumpOff == "JUMP TO GET OFF THE TREADMILL", "texte : JUMP TO GET OFF THE TREADMILL")
check(C7.JumpSub == "THEN JUMP TO GET OFF", "ligne secondaire : THEN JUMP TO GET OFF")
check(C7.Texts.Treadmill == "RUN ON THE TREADMILL", "le titre du tapis ne change pas")
check(C7.Order.JumpOff == 12 and C7.Order.StayOnTreadmill == 12 and C7.Order.CollectMore == 13, "ordre : JumpOff au rang du tapis (12), avant CollectMore (13)")

---------------------------------------------------------------- consignes (Resolve ; ctx.jumpHint = ce que le contrôleur calcule)
local function R(t: { [string]: any }): any
	t.input = t.input or "Keyboard"
	t.reach = t.reach or 8
	t.v5 = true
	t.v7 = true
	t.jumpHint = gateDev
	return V4.Resolve(t)
end
local jumpOn = PASS == "on"

-- Étape 6, sur le tapis : le titre d'avant, la ligne saut en plus (allumé).
local s6 = R({ step = 6, onTreadmill = true, have = 5, need = 20 })
check(s6.Text == "RUN ON THE TREADMILL" and s6.Key == "StayOnTreadmill", "étape 6 sur le tapis : titre RUN ON THE TREADMILL inchangé")
check(s6.Sub == (if jumpOn then "THEN JUMP TO GET OFF" else nil), if jumpOn then "étape 6 sur le tapis : ligne THEN JUMP TO GET OFF" else "coupé : étape 6 sur le tapis : aucune ligne secondaire")
check(s6.Gestures == false and near(s6.Progress, 0.25), "étape 6 sur le tapis : pas de geste, barre à 25 %")

-- Étape 6, pas encore sur le tapis : rien de saut.
local s6off = R({ step = 6, onTreadmill = false })
check(s6off.Text == "RUN ON THE TREADMILL" and s6off.Key == "StepOnTreadmill" and s6off.Sub == nil, "étape 6 hors du tapis : STEP ON, aucune ligne saut")

-- Étape 7 (étape du tapis finie), toujours sur le tapis : titre saut (allumé), sinon la consigne d'avant.
local s7on = R({ step = 7, hint = "CollectCash", onTreadmill = true, cash = 10, toolPrice = 110, padReady = 0 })
local s7free = R({ step = 7, hint = "CollectCash", onTreadmill = false, cash = 10, toolPrice = 110, padReady = 0 })
check(s7free.Key == "CollectMore", "étape 7 descendu : la consigne d'avant (COLLECT MORE)")
check(s7free.Text ~= "JUMP TO GET OFF THE TREADMILL", "étape 7 descendu : jamais le titre saut")
if jumpOn then
	check(s7on.Key == "JumpOff" and s7on.Text == "JUMP TO GET OFF THE TREADMILL", "étape 7 encore sur le tapis : JUMP TO GET OFF THE TREADMILL")
	check(s7on.Gestures == false and s7on.Sub == nil and s7on.Progress == nil, "étape 7 titre saut : aucun geste, ni sous-ligne, ni barre")
	check(V4.Moves("JumpOff") == false, "JumpOff : pas de flèche de déplacement")
	local padOn = R({ step = 7, hint = "CollectCash", onTreadmill = true, cash = 120, toolPrice = 110, padReady = 1 })
	check(padOn.Key == "JumpOff", "étape 7, plaque prête mais encore sur le tapis : on saute d'abord")
	local shopOn = R({ step = 7, hint = "OpenShop", onTreadmill = true, toolPrice = 110 })
	check(shopOn.Key == "JumpOff", "étape 7, indice de boutique mais encore sur le tapis : on saute d'abord")
else
	check(s7on.Key == s7free.Key and s7on.Text == s7free.Text, "coupé : étape 7 sur le tapis = comme descendu (exactement avant)")
end
-- Rang : la coche de l'étape (6 -> 7) tombe une fois, à l'apparition du titre saut.
if jumpOn then
	check(V4.V7Rank(7, "CollectCash", "JumpOff") == 712 and V4.V7Rank(6, nil, "StayOnTreadmill") == 612 and V4.V7Rank(7, "CollectCash", "CollectMore") == 713, "rangs : 612 (tapis) < 712 (saut) < 713 (COLLECT MORE)")
end

-- Hors étape du tapis : aucun titre saut, même sur le tapis (premier braquage, second vol).
for _, step in { 1, 2, 3, 4, 5 } do
	local g = R({ step = step, onTreadmill = true })
	check(g.Key ~= "JumpOff", `étape {step} sur le tapis : pas de titre saut`)
end
local second = R({ step = 8, hint = "StealAnother", onTreadmill = true })
check(second.Key ~= "JumpOff", "second vol (étape 8) : pas de titre saut")
-- Nuit pendant un vol : le tapis comme avant, la ligne saut (allumé) seulement.
local night = R({ step = 9, hint = "NightTrain", onTreadmill = true, have = 1, need = 10 })
check(night.Key == "StayOnTreadmill" and night.Text == "RUN ON THE TREADMILL", "nuit pendant un vol : RUN ON THE TREADMILL")
check(night.Sub == (if jumpOn then "THEN JUMP TO GET OFF" else nil), "nuit pendant un vol : ligne saut seulement allumé")

print(`banc tutojump ({PASS}) : {checks} vérification(s), {fails} échec(s)`)

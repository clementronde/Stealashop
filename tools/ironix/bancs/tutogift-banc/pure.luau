-- Banc tutogift, partie pure (L-941 a) : message du cadeau de fin du tuto (Shared/TutorialV4.GiftMessage et Resolve),
-- Config/Tutorial.V5 (textes, 4 s, pop), revenu de base de l'objet offert (Config/Formulas, catalogue actif), interrupteur et
-- branchements lus dans les sources. SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh. Attentes en littéraux.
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
	print(`banc tutogift (pur) : {checks} vérification(s), {fails} échec(s)`)
	return
end
local F = "shared/Config/Features.luau"
local S = "server/Services/TutorialService.luau"
local VC = "client/Controllers/TutorialV4Controller.luau"

---------------------------------------------------------------- interrupteur (partout depuis le 17/12, f0cd3ef2 : plus aucune différence entre DEV et PROD)
check(has(F, "\tTutorialGiftMessage = true,") and has(F, "\tTutorialGiftMessageDev = true,"), "Features : TutorialGiftMessage = true, TutorialGiftMessageDev = true")
check(Features.TutorialGiftMessage == true and Features.TutorialGiftMessageDev == true, "Config/Features chargé : allumé en PROD et au DEV")
check(V4.On(Features, false, "TutorialGiftMessage") == true and V4.On(Features, true, "TutorialGiftMessage") == true, "TutorialGiftMessage : PROD et DEV allumés")
check(V4.On({ TutorialGiftMessage = false, TutorialGiftMessageDev = true }, false, "TutorialGiftMessage") == false, "TutorialGiftMessage coupé en PROD (retour arrière) : éteint")
do
	local text = SOURCES[F] or ""
	local a = string.find(text, "\tTutorialV7Dev = true,", 1, true)
	local b = string.find(text, "\tTutorialGiftMessage = true,", 1, true)
	local c = string.find(text, "\tTutorialGiftMessageDev = true,", 1, true)
	local close = string.find(text, "\n}", c or 1, true)
	check(a ~= nil and b ~= nil and c ~= nil and a < b and b < c and close ~= nil, "Features : bloc TutorialGiftMessage après le sien")
end

---------------------------------------------------------------- Config/Tutorial.V5
local C5 = Tutorial.V5
check(C5.Texts.Complete == "TUTORIAL COMPLETE!" and C5.CompleteTime == 4, "TUTORIAL COMPLETE! 4 s (inchangé)")
check(C5.Texts.Gift == "YOU GOT {article} {name}!", "texte : YOU GOT {article} {name}!")
check(C5.Subs.GiftEnd == "{income}\nUNLOCKS IN {minutes} MIN" and C5.Subs.GiftUnlock == "UNLOCKS IN {minutes} MIN", "sous-ligne : le revenu, puis UNLOCKS IN {minutes} MIN")
check(C5.Subs.Gift == "GIFT: {name} · UNLOCKS IN {minutes} MIN", "ancienne sous-ligne gardée (coupé)")
check(C5.GiftIncome == "+${n}/s" and C5.GiftTime == 4, "revenu « +${n}/s », message 4 s")
check(C5.GiftPop.From == 0.6 and C5.GiftPop.Time == 0.35, "pop : de 0,6 à 1 en 0,35 s (comme la carte du tapis)")
check(C5.Gift.ItemId == "Z3_ProjecteurGalaxie" and C5.Gift.LockSeconds == 900, "objet offert : Galaxy Projector, 15 min (inchangé)")

---------------------------------------------------------------- revenu de base de l'objet offert (catalogue et économie actifs)
do
	local okF, Formulas = pcall(fakeRequire, Config:FindFirstChild("Formulas"))
	local okI, income = false, nil
	if okF then
		okI, income = pcall(function()
			return Formulas.RoundIncome(Formulas.ItemIncome("Z3_ProjecteurGalaxie"))
		end)
	end
	check(okI and income == 91506, `Galaxy Projector : 91 506 $/s de base ({tostring(income)})`)
	local okItems, Items = pcall(fakeRequire, Config:FindFirstChild("Items"))
	local def = okItems and Items.ById and Items.ById.Z3_ProjecteurGalaxie
	check(def and def.DisplayName == "Galaxy Projector", `nom affiché : Galaxy Projector ({tostring(def and def.DisplayName)})`)
end

---------------------------------------------------------------- Shared/TutorialV4 : chiffres et message
check(V4.Grouped(91506) == "91,506" and V4.Grouped(1234567) == "1,234,567", "Grouped : 91,506 ; 1,234,567")
check(V4.Grouped(999) == "999" and V4.Grouped(1000) == "1,000" and V4.Grouped(0) == "0", "Grouped : 999 ; 1,000 ; 0")
do
	local text, sub = V4.GiftMessage("Galaxy Projector", 91506, 15, "7dff00")
	check(text == "YOU GOT A GALAXY PROJECTOR!", `message : YOU GOT A GALAXY PROJECTOR! ({text})`)
	check(sub == '<font color="#7dff00">+$91,506/s</font>\nUNLOCKS IN 15 MIN', `sous-ligne en vert, puis UNLOCKS IN 15 MIN ({sub})`)
	text, sub = V4.GiftMessage("Galaxy Projector", 91506, 15, nil)
	check(sub == "+$91,506/s\nUNLOCKS IN 15 MIN", `sans ObjectiveBonus : sans couleur ({sub})`)
	text, sub = V4.GiftMessage("Orange Capybara", 250, 20, "8DFF2A")
	check(text == "YOU GOT AN ORANGE CAPYBARA!" and sub == '<font color="#8DFF2A">+$250/s</font>\nUNLOCKS IN 20 MIN', `voyelle : AN ({text})`)
	text, sub = V4.GiftMessage("Galaxy Projector", nil, 15, "7dff00")
	check(text == "YOU GOT A GALAXY PROJECTOR!" and sub == "UNLOCKS IN 15 MIN", `revenu inconnu : UNLOCKS IN 15 MIN seul ({sub})`)
	text, sub = V4.GiftMessage("Galaxy Projector", 91506, 15, "zz<b>")
	check(sub == "+$91,506/s\nUNLOCKS IN 15 MIN", "couleur mal formée : ignorée (pas de balise)")
end

---------------------------------------------------------------- Resolve : TUTORIAL COMPLETE!, puis le message
local function R(ctx)
	ctx.input = ctx.input or "Keyboard"
	return V4.Resolve(ctx)
end
for _, v7 in { false, true } do
	local tag = if v7 then "v7" else "v5"
	local g = R({ step = 10, hint = "TutorialComplete", v5 = true, v7 = v7, giftMessage = true, giftName = "Galaxy Projector", giftMinutes = 15 })
	check(g.Text == "TUTORIAL COMPLETE!" and g.Sub == nil and g.Gestures == false, `{tag} allumé : TUTORIAL COMPLETE! sans sous-ligne ({tostring(g.Sub)})`)
	g = R({ step = 10, hint = "TutorialGift", v5 = true, v7 = v7, giftMessage = true, giftName = "Galaxy Projector", giftMinutes = 15, giftIncome = 91506, giftColor = "7dff00" })
	check(g.Key == "TutorialGift" and g.Text == "YOU GOT A GALAXY PROJECTOR!" and g.Sub == '<font color="#7dff00">+$91,506/s</font>\nUNLOCKS IN 15 MIN', `{tag} : TutorialGift → le message ({g.Text} / {tostring(g.Sub)})`)
	check(g.Gestures == false and g.Corners == false and g.Gui == nil and not V4.Moves(g.Key), `{tag} : message sans geste, sans cible`)
	check(V4.V7Rank(10, "TutorialGift", g.Key) == nil, `{tag} : pas de coche entre TUTORIAL COMPLETE! et le message`)
	g = R({ step = 10, hint = "TutorialComplete", v5 = true, v7 = v7, giftName = "Galaxy Projector", giftMinutes = 15 })
	check(g.Text == "TUTORIAL COMPLETE!" and g.Sub == "GIFT: GALAXY PROJECTOR · UNLOCKS IN 15 MIN", `{tag} coupé : l'ancienne sous-ligne ({tostring(g.Sub)})`)
end
do
	local g = R({ step = 10, hint = "TutorialGift", giftName = "Galaxy Projector" })
	check(g.Text == "", "sans le tuto v5 : TutorialGift ne montre rien")
end
check(#"TutorialGift" <= 32, "indice TutorialGift : 32 caractères au plus (remote TutorialStep)")

---------------------------------------------------------------- branchements (sources)
-- Serveur : après TUTORIAL COMPLETE!, le message seulement si le cadeau est dans le profil, puis la fin.
check(has(S, 'if not session.giftShown and auditOn("TutorialGiftMessage") and gifted(data, GIFT_END) then'), "serveur : message gardé par l'interrupteur et Gifts.EndGift")
check(has(S, "session.completeUntil = os.clock() + Tutorial.V5.GiftTime\n\t\t\t\tsend(session, session.step, \"TutorialGift\", nil)"), "serveur : TutorialGift envoyé, fin repoussée de GiftTime s")
check(has(S, "\t\tcompleteUntil = 0,\n\t\tgiftShown = false,"), "serveur : giftShown faux à chaque session")
-- Client.
check(has(VC, 'ctx.giftMessage = v5 and TutorialV4.On(Features, isDev, "TutorialGiftMessage")'), "client : interrupteur relu à chaque passe, avec le v5")
check(has(VC, 'if v5 and (hint == "TutorialComplete" or hint == "TutorialGift") then'), "client : nom et minutes aussi pour TutorialGift")
check(has(VC, "return formulas.RoundIncome(formulas.ItemIncome(Tutorial.V5.Gift.ItemId))"), "client : revenu de base par Formulas (arrondi du jeu)")
check(has(VC, 'shown.gui:FindFirstChild("ObjectiveBonus", true)') and has(VC, "bonus.TextColor3:ToHex()"), "client : vert d'ObjectiveBonus de Clément")
check(has(VC, 'if result.Key == "TutorialGift" and shownText == result.Text then\n\t\tinstant = true'), "client : le message remplace TUTORIAL COMPLETE! d'un coup")
check(has(VC, "objective.sub.RichText = true") and has(VC, "objective.sub.RichText = V7S.SubRich :: boolean"), "client : SubLabel en RichText le temps du message, puis rendu")
-- Cantin 17/12 : l'écran du tuto v7 n'a pas de SubLabel : le revenu (1re ligne de la sous-ligne) passe sous le nom.
check(has(VC, "local giftInLabel = giftKeyShown and objective.sub == nil and type(shownSub) == \"string\"")
	and has(VC, "shownText = shownText .. \"\\n\" .. (string.match(shownSub :: string, \"^[^\\n]+\")")
	and has(VC, "objective.label.RichText = true") and has(VC, "objective.label.RichText = V7S.LabelRich :: boolean"),
	"client : sans SubLabel, le revenu en vert sous le nom dans ObjectiveLabel (RichText le temps du message, puis rendu)")
check(has(VC, "local giftShown = giftKeyShown"), "client : le pop suit toujours le message (nom changé par le revenu)")
do
	local _, sub = V4.GiftMessage("Galaxy Projector", 91506, 15, "9AFF09")
	check(string.match(sub, "^[^\n]+") == '<font color="#9AFF09">+$91,506/s</font>', `1re ligne de la sous-ligne = le revenu en vert (lu {string.match(sub, "^[^\n]+")})`)
end
check(has(VC, "pcall(api.Pop, root, pop.From, TweenInfo.new(pop.Time, Enum.EasingStyle.Back, Enum.EasingDirection.Out))"), "client : pop (Motion.Pop) sur Root")
check(has(VC, "if giftShown and not V7S.GiftShown and not reducedMotion() then"), "client : un pop par message, aucun avec mouvements réduits")
check(has(VC, "local api = V7S.Motion()\n\tif api and type(api.TryPlaySound)"), "client : sons du tuto par le même chargeur de Motion")

print(`banc tutogift (pur) : {checks} vérification(s), {fails} échec(s)`)

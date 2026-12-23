-- Banc tutoguide : voir run.sh. SOURCES[chemin] = texte (sans \r), VERBOSE : posés par run.sh.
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
	return string.find(SOURCES[name], needle, 1, true) ~= nil
end

---------------------------------------------------------------- faux Roblox (juste de quoi charger les modules)
local function vector(x, y, z)
	return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, {
		__add = function(a, b)
			return vector(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
		end,
		__sub = function(a, b)
			return vector(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
		end,
	})
end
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
Vector3 = { new = vector, zero = vector(0, 0, 0) }
Vector2 = { new = function(x, y)
	return { X = x, Y = y }
end, zero = { X = 0, Y = 0 } }
Color3 = anyCtor("Color3")
UDim2 = anyCtor("UDim2")
UDim = anyCtor("UDim")
ColorSequence = anyCtor("ColorSequence")
NumberSequence = anyCtor("NumberSequence")
NumberRange = anyCtor("NumberRange")
CFrame = anyCtor("CFrame")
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
function NodeMethods.GetDescendants(self)
	local list = {}
	for _, child in self._order do
		table.insert(list, child)
		for _, d in child:GetDescendants() do
			table.insert(list, d)
		end
	end
	return list
end
function NodeMethods.FindFirstChild(self, name: string, recursive: boolean?)
	local direct = self._children[name]
	if direct or not recursive then
		return direct
	end
	for _, child in self._order do
		local found = child:FindFirstChild(name, true)
		if found then
			return found
		end
	end
	return nil
end
function NodeMethods.WaitForChild(self, name: string)
	return self:FindFirstChild(name) or error(`WaitForChild : {name} absent sous {self.Name}`)
end
function NodeMethods.IsA(self, className: string)
	return self.ClassName == className or className == "Instance"
end
function NodeMethods.GetAttribute()
	return nil
end
function NodeMethods.IsDescendantOf(self, other)
	local p = self.Parent
	while p do
		if p == other then
			return true
		end
		p = p.Parent
	end
	return false
end

local signal = { Connect = function()
	return { Disconnect = function() end }
end }
local fakeGame: any
local tree = node("game", nil, "DataModel")
local replicated = node("ReplicatedStorage", tree, "ReplicatedStorage")
local sharedRoot = node("Shared", replicated, "Folder")
local client = node("Client", tree, "Folder")
local controllers = node("Controllers", client, "Folder")
local function place(path: string, source: string)
	local parts = string.split(path, "/")
	local current = if parts[1] == "shared" then sharedRoot else controllers
	local first = if parts[1] == "shared" then 2 else 3
	for i = first, #parts - 1 do
		current = current:FindFirstChild(parts[i]) or node(parts[i], current, "Folder")
	end
	local leaf = string.gsub(parts[#parts], "%.luau$", "")
	node(leaf, current, "ModuleScript", source)
end
for path, source in SOURCES do
	place(path, source)
end
local services = {
	ReplicatedStorage = replicated,
	Players = { LocalPlayer = node("LocalPlayer", nil, "Player") },
	CollectionService = { GetTagged = function()
		return {}
	end },
	RunService = { Heartbeat = signal, RenderStepped = signal, IsStudio = function()
		return false
	end },
	UserInputService = { TouchEnabled = false, KeyboardEnabled = true },
	Workspace = node("Workspace", tree, "Workspace"),
}
fakeGame = { GetService = function(_, name)
	return services[name] or node(name, tree, name)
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
local ok, Guide = pcall(fakeRequire, controllers:FindFirstChild("TutorialGuideController"))
check(ok and type(Guide) == "table", `TutorialGuideController se charge ({if ok then "ok" else tostring(Guide)})`)
if not ok then
	print(`banc tutoguide : {checks} vérification(s), {fails} échec(s)`)
	return
end
local L = Guide.Logic
local G = "client/Controllers/TutorialGuideController.luau"
local F = "shared/Config/Features.luau"

---------------------------------------------------------------- L-827 : interrupteurs
-- Régressions attrapées : repère éteint en PROD ; variante DEV qui ne s'allume pas ; interrupteur pas lu ; pas de retour arrière.
-- 23/12 : allumés aussi en PROD depuis le 17/12 (f0cd3ef2, Cantin : « je ne veux plus aucune différence entre dev et prod »).
check(has(F, "\tTutorialSmashHint = true,"), "Features : TutorialSmashHint true (PROD)")
check(has(F, "\tTutorialSmashHintDev = true,"), "Features : TutorialSmashHintDev true (DEV)")
check(Features.TutorialSmashHint == true and Features.TutorialSmashHintDev == true, "Config/Features chargé : PROD et DEV allumés")
check(L.On(Features, false, "TutorialSmashHint") == true, "jeu PROD : repère allumé")
check(L.On({ TutorialSmashHint = false, TutorialSmashHintDev = true }, false, "TutorialSmashHint") == false, "coupé en PROD (retour arrière) : éteint")
check(L.On(Features, true, "TutorialSmashHint") == true, "jeu DEV : repère allumé")
check(L.On({ TutorialSmashHint = true }, false, "TutorialSmashHint") == true, "TutorialSmashHint partout : allumé en PROD")
check(L.On({ TutorialSmashHint = false, TutorialSmashHintDev = false }, true, "TutorialSmashHint") == false, "DEV, Dev coupé : éteint")
check(has(G, 'Logic.On(Features, isDev, "TutorialSmashHint")'), "le contrôleur lit l'interrupteur (relu à chaque passe)")

---------------------------------------------------------------- L-827 : quand le repère est voulu
-- Régressions attrapées : repère montré après la casse (étape 3), la nuit, vitrine en reconstruction, tuto fini ; coupé et
-- montré quand même.
check(L.SmashWanted(true, 1, nil) == true, "étape 1, sans indice : repère")
check(L.SmashWanted(true, 2, nil) == true, "étape 2, sans indice : repère")
check(L.SmashWanted(true, 3, nil) == false, "étape 3 (vitrine cassée) : plus de repère")
check(L.SmashWanted(true, 0, nil) == false, "tuto fini (étape 0) : rien")
check(L.SmashWanted(true, 2, "WindowRebuilding") == false, "étape 2, vitrine en reconstruction : rien")
check(L.SmashWanted(true, 1, "NightClosed") == false and L.SmashWanted(true, 1, "Night") == false, "nuit : rien")
check(L.SmashWanted(true, 2, "ShieldEnd") == false, "message de fin du bouclier : rien")
check(L.SmashWanted(false, 1, nil) == false and L.SmashWanted(false, 2, nil) == false, "coupé : jamais")

---------------------------------------------------------------- L-827 : rebond, magasin du tuto, réglages
-- Régressions attrapées : repère qui s'enfonce dans la vitre (rebond négatif) ; rebond figé ; magasin du tuto mal reconnu
-- (Kiosque pris pour la Supérette) ; nom d'asset différent du contrat.
local S = Tutorial.SmashHint
check(S.Asset == "BB_SmashHint" and S.Text == "SMASH!", "Config : BB_SmashHint, texte du repli SMASH!")
check(math.abs(L.Bob(0, 0.6, 0.7)) < 1e-9, "rebond : 0 au départ")
check(math.abs(L.Bob(0.35, 0.6, 0.7) - 0.6) < 1e-9, "rebond : 0,6 stud au milieu de la période (0,35 s)")
check(math.abs(L.Bob(0.7, 0.6, 0.7)) < 1e-9, "rebond : revenu à 0 après 0,7 s")
local never = true
for i = 0, 100 do
	if L.Bob(i * 0.037, 0.6, 0.7) < 0 then
		never = false
	end
end
check(never, "rebond : jamais sous la place de Clément")
check(L.IsTutorialStore("STORE_Z1_Superette") == true, "STORE_Z1_Superette : magasin du tuto")
check(L.IsTutorialStore("STORE_Z1_Superette_Neon") == true, "variante STORE_Z1_Superette_Neon : magasin du tuto")
check(L.IsTutorialStore("STORE_Z1_Kiosk") == false and L.IsTutorialStore("STORE_Z1_SuperetteX") == false, "Kiosque, SuperetteX : non")
check(has("shared/Contract/UI.luau", 'Name = "BB_SmashHint",'), "Contract/UI : BB_SmashHint facultatif au contrat")

---------------------------------------------------------------- interdits (CLAUDE.md, L-557)
-- Régressions attrapées : un contour Highlight (règle des contours) ; un script laissé dans l'UI ou un modèle ; un remote
-- envoyé ; une recherche dans tout l'arbre à chaque image.
check(not has(G, 'Instance.new("Highlight")'), "aucun Highlight créé")
check(not has(G, 'Instance.new("Script")') and not has(G, 'Instance.new("LocalScript")') and not has(G, 'Instance.new("ModuleScript")'), "aucun script créé")
check(not has(G, ":Fire") and not has(G, "FireServer"), "rien d'envoyé au serveur")
local _, descendants = string.gsub(SOURCES[G], "GetDescendants", "")
check(descendants <= 1 and (descendants == 0 or has(G, "local parts: { Instance } = root:GetDescendants()")), "GetDescendants seulement sur la copie de l'anneau (makeInert, une fois)")
check(has(G, "if key ~= smashKey or window == nil or window.Parent == nil then"), "vitrine cherchée seulement quand le point visé change")
-- La flèche du tuto vise le centre de la vitre (pas le magasin) : TutorialController et le serveur, même règle.
check(has("client/Controllers/TutorialController.luau", "local WINDOW_NAME = \"Window\""), "TutorialController : la cible est la pièce Window du magasin")

---------------------------------------------------------------- L-826 : interrupteurs et quand c'est voulu
-- Régressions attrapées : repères éteints en PROD ; montrés hors de l'indice PlaceFloorItem (objet déjà posé, antivol en
-- cours, présentoir) ; coupé et montrés quand même.
if Tutorial.PlaceGuide ~= nil then
	local P = Tutorial.PlaceGuide
	check(has(F, "\tTutorialPlaceGuide = true,"), "Features : TutorialPlaceGuide true (PROD)")
	check(has(F, "\tTutorialPlaceGuideDev = true,"), "Features : TutorialPlaceGuideDev true (DEV)")
	check(L.On(Features, false, "TutorialPlaceGuide") == true and L.On(Features, true, "TutorialPlaceGuide") == true, "PROD et DEV allumés")
	check(L.On({ TutorialPlaceGuide = false, TutorialPlaceGuideDev = true }, false, "TutorialPlaceGuide") == false, "coupé en PROD (retour arrière) : éteint")
	check(has(G, 'Logic.On(Features, isDev, "TutorialPlaceGuide")'), "le contrôleur lit l'interrupteur (relu à chaque passe)")
	check(L.PlaceWanted(true, "PlaceFloorItem") == true, "indice PlaceFloorItem : anneau et invite")
	check(L.PlaceWanted(true, nil) == false, "étape 4, objet encore sur la tête (pas d'indice) : rien")
	for _, hint in { "WaitUnlock", "TakeUnlocked", "DisplayUnlocked", "PlaceItem", "CollectCash" } do
		check(L.PlaceWanted(true, hint) == false, `indice {hint} : rien`)
	end
	check(L.PlaceWanted(false, "PlaceFloorItem") == false, "coupé : jamais")
	check(Tutorial.Hints.PlaceFloorItem ~= nil, "l'indice PlaceFloorItem existe (Config/Tutorial.Hints)")

	---------------------------------------------------------------- L-826 : le geste montré
	-- Régressions attrapées : touche du clavier montrée sur téléphone ; mauvais numéro de case ; case cachée (au-delà de
	-- Count) prise pour une case montrée ; barre éteinte (poursuite) comptée ; mode pose ignoré.
	check(P.Title == "Put it down to unlock it!", "titre : les mots de Clément")
	check(L.Gesture(false, true, 3) == "Click the floor to put it down", "PC, mode pose : cliquer le sol")
	check(L.Gesture(true, true, 3) == "Tap the floor to put it down", "téléphone, mode pose : toucher le sol")
	check(L.Gesture(false, false, 3) == "Press 3, then click the floor", "PC, case 3 : touche 3 puis le sol")
	check(L.Gesture(true, false, 3) == "Tap your item in the bar, then tap the floor", "téléphone, case : la case puis le sol (pas de touche)")
	check(L.Gesture(false, false, nil) == "Open your inventory, press Place, then click the floor", "PC, sans case : l'inventaire")
	check(L.Gesture(true, false, nil) == "Open your inventory, tap Place, then tap the floor", "téléphone, sans case : l'inventaire")
	local function bar(count, slots, bound, enabled)
		return { Bound = bound ~= false, Enabled = enabled ~= false, Count = count, Slots = slots }
	end
	local tool, bat, item, locked = { Kind = "Tool" }, { Kind = "Bat" }, { Kind = "Item", AntiTheft = false }, { Kind = "Item", AntiTheft = true }
	check(L.SlotIndex(bar(6, { tool, bat, locked })) == 3, "objet sous antivol en case 3 : 3")
	check(L.SlotIndex(bar(6, { tool, bat, item, {}, locked })) == 5, "après un objet libre et une case vide : 5")
	check(L.SlotIndex(bar(4, { tool, bat, item, {}, locked })) == nil, "case 5 avec 4 cases montrées (téléphone) : pas de case")
	check(L.SlotIndex(bar(6, { tool, bat, locked }, true, false)) == nil, "barre éteinte (poursuite) : pas de case")
	check(L.SlotIndex(bar(6, { tool, bat, locked }, false)) == nil, "barre pas branchée : pas de case")
	check(L.SlotIndex(nil) == nil and L.SlotIndex({}) == nil, "pas de barre : pas de case")

	---------------------------------------------------------------- L-826 : pulsation, réglages, branchements
	-- Régressions attrapées : anneau qui rapetisse sous sa taille ou ne revient pas ; nom d'asset ou d'écran différent du
	-- contrat ; anneau ailleurs que là où vise la flèche ; la pose automatique (refusée par Clément) ; un remote envoyé.
	check(math.abs(L.Pulse(0, 0.15, 1) - 1) < 1e-9, "pulsation : 1 au départ")
	check(math.abs(L.Pulse(0.5, 0.15, 1) - 1.15) < 1e-9, "pulsation : 1,15 à mi-période")
	check(math.abs(L.Pulse(1, 0.15, 1) - 1) < 1e-9, "pulsation : revenue à 1 après 1 s")
	local low = math.huge
	for i = 0, 100 do
		low = math.min(low, L.Pulse(i * 0.013, 0.15, 1))
	end
	check(low >= 1 - 1e-9, "pulsation : jamais sous la taille de Clément")
	check(P.Hint == "PlaceFloorItem" and P.Point == "SpawnPoint", "anneau au SpawnPoint de sa boutique (cible de la flèche à cet indice)")
	check(has("server/Services/TutorialService.luau", 'return "PlaceFloorItem", shopTarget(player)'), "serveur : la flèche de PlaceFloorItem vise shopTarget (SpawnPoint)")
	check(P.RingAsset == "FX_Tutorial_PlaceRing" and P.Screen == "UI_PlaceHint", "noms : FX_Tutorial_PlaceRing, UI_PlaceHint")
	check(has("shared/Contract/UI.luau", 'Name = "UI_PlaceHint",') and has("shared/Contract/UI.luau", '{ Path = "Gesture", Class = "TextLabel" },'), "Contract/UI : UI_PlaceHint facultatif (Title, Gesture)")
	check(not has(G, "PlaceBox") and not has(G, "PlaceItemAuto"), "pas de pose automatique (décision de Clément)")
	check(has(G, "and insideShop(plot :: Instance)"), "invite seulement dans sa boutique")
	check(has(G, "and not inventoryOpen()"), "invite cachée inventaire ouvert")
	check(has(G, "\t\tbobSmash()\n\t\tpulseRing()\n"), "à chaque image : seulement le rebond et la pulsation")
end

print(`banc tutoguide : {checks} vérification(s), {fails} échec(s)`)

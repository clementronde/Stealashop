-- L-785, L-483, L-519, L-796 point 7 : vrai ContractChecker, vrai contrat, vrai catalogue (zone 7 éteinte), sur une petite place.
STUDIO = true
local get = mountAll({ ["shared/Config/ProductIds"] = { IsDev = false, Environment = "Prod" } })
local Assets = newInstance("Folder", { Name = "Assets", Parent = ReplicatedStorage })
local Items = newInstance("Folder", { Name = "Items", Parent = Assets })
local IconsFolder = newInstance("Folder", { Name = "Icons", Parent = Assets })
local function item(id)
	local m = newInstance("Model", { Name = "ITM_" .. id, Parent = Items })
	m:SetAttribute("ItemId", id)
	m.PrimaryPart = box("Root", m, 0, 0, 0, 1, 1, 1)
	newInstance("Part", { Name = "ITM_" .. id, Size = Vector3.one, Parent = m }) -- le maillage porte le même nom, comme dans la place
	newInstance("Decal", { Name = "ICON_" .. id, Texture = "rbxassetid://1", Parent = IconsFolder })
end
-- Zone 7 : liste au code (Config/Items). Zone 9 : posée dans le DEV, pas encore au code. Inconnus : une faute en zone 7, un
-- objet de zone 1 qui n'existe pas, une zone qui n'est pas prévue.
for _, id in { "Z7_Eventail", "Z7_Katana", "Z9_Drakkar", "Z9_Hache", "Z9_Valkyrie", "Z7_Evantail", "Z1_NImporteQuoi", "Z13_Rien" } do
	item(id)
end
local StarterGui = game:GetService("StarterGui")
local function gui(class, name, parent)
	return newInstance(class, { Name = name, Visible = false, Parent = parent })
end
local index = gui("ScreenGui", "UI_Index_v3", StarterGui)
local window = gui("Frame", "Window", gui("Frame", "Root", index))
local list = gui("ScrollingFrame", "List", gui("Frame", "ListPanel", window))
local card = gui("TextButton", "Template", list)
gui("Frame", "Template", gui("Frame", "MutationRow", card))
local vault = newInstance("Model", { Name = "ENV_Event_FortuneVault", Parent = Assets })
box("Window", vault, 0, 0, 0, 1, 1, 1)
local fractured = newInstance("Model", { Name = "WindowFractured", Parent = vault })
for i = 1, 40 do
	box(string.format("Shard_%02d", i), fractured, 0, 0, 0, 1, 1, 1)
end
local breaks = newInstance("Folder", { Name = "BreaksAway", Parent = vault })
-- L-1017 (Clément, 24/12) : UI_EventTop répète Pop, PopScale et EventTimer dans ses lignes, rangées ici AVANT l'enfant direct.
local top = gui("ScreenGui", "UI_EventTop", StarterGui)
local function rowBefore(card) -- la ligne clonée d'une carte, avec ses propres Pop et PopScale
	local pop = gui("Frame", "Pop", gui("Frame", "Template", gui("Frame", "BoostList", card)))
	newInstance("UIScale", { Name = "PopScale", Parent = pop })
	return pop
end
local cardFull = gui("Frame", "CardFull", top)
rowBefore(cardFull)
newInstance("UIScale", { Name = "PopScale", Parent = gui("Frame", "Pop", cardFull) })
local startEvent = gui("Frame", "StartEvent", top)
local startPop = gui("Frame", "Pop", startEvent)
gui("Frame", "EventTimer", rowBefore(startPop)) -- pas la bonne classe, mais ce n'est pas lui que le code prend
gui("TextLabel", "EventTimer", startPop)
local recap = gui("Frame", "Recap", top) -- l'inverse : le bon plus bas, le mauvais en enfant direct
local recapPop = gui("Frame", "Pop", recap)
rowBefore(recapPop)
gui("Frame", "PopScale", recapPop)
local cardTarget = gui("Frame", "CardTarget", top) -- deux enfants directs du même nom
gui("Frame", "Pop", cardTarget)
gui("Frame", "Pop", cardTarget)
local tile = gui("Frame", "Tile", top) -- aucun enfant direct : deux plus bas
gui("Frame", "Pop", gui("Frame", "Left", tile))
gui("Frame", "Pop", gui("Frame", "Right", tile))
local Guards = newInstance("Folder", { Name = "Guards", Parent = Assets })
for _, name in { "Guard_Z1", "NightGuard" } do
	local m = newInstance("Model", { Name = name, Parent = Guards })
	newInstance("Humanoid", { Name = "Humanoid", RigType = Enum.HumanoidRigType.R15, Parent = m })
	local animations = newInstance("Folder", { Name = "Animations", Parent = m })
	for _, anim in { "Alert", "Pirouette" } do
		newInstance("Animation", { Name = anim, AnimationId = "", Parent = animations })
	end
end
local Checker = get("server/Services/ContractChecker")
local function run()
	table.clear(LOG)
	Checker.Start()
end
run()
check(logs("[Contrat] Contrat :") == 1, "le rapport va jusqu'à sa ligne de total")
for _, id in { "Z7_Eventail", "Z7_Katana", "Z9_Drakkar", "Z9_Hache", "Z9_Valkyrie" } do
	check(logs(id, "WARN") == 0, `{id} (zone préparée, éteinte) : ni rouge ni orange ({logs(id, "WARN")})`)
end
check(logs("zone 7 préparée, pas encore allumée : 2 objet(s) et 2 icône(s)", "PRINT") == 1, "zone 7 comptée à part : 2 et 2")
check(logs("zone 9 préparée, pas encore allumée : 3 objet(s) et 3 icône(s)", "PRINT") == 1, "zone 9 comptée à part : 3 et 3")
for _, id in { "Z7_Evantail", "Z1_NImporteQuoi", "Z13_Rien" } do
	check(logs(`ITM_{id} n'est pas au catalogue d'objets`, "WARN") == 1, `{id}, vrai inconnu : objet rouge`)
	check(logs(`: {id} n'est pas au catalogue d'objets`, "WARN") == 1, `{id}, vrai inconnu : icône rouge`)
end
check(logs("Template : 2 éléments portent ce nom") == 0, "Template dans un Template : pas un doublon")
check(logs("ENV_Event_FortuneVault.WindowFractured") == 0 and logs("ENV_Event_FortuneVault.BreaksAway") == 0, "coffre découpé de Clément : rien à dire")
check(logs("ENV_Event_FortuneVault : Shard_") == 0, "ses 40 éclats : rien à dire")
check(logs("UI_EventTop.CardFull.Pop : ") == 0 and logs("UI_EventTop.CardFull.Pop.PopScale : ") == 0, "Pop de la carte et Pop de sa ligne : pas un doublon")
check(logs("UI_EventTop.StartEvent.Pop.EventTimer") == 0, "EventTimer : l'enfant direct est contrôlé, pas celui de la ligne")
check(logs("UI_EventTop.Recap.Pop.PopScale doit être un UIScale", "WARN") == 1, "enfant direct de la mauvaise classe : signalé, même si la ligne en a un bon")
check(logs("UI_EventTop.CardTarget.Pop : 2 éléments portent ce nom", "WARN") == 1, "deux enfants directs : toujours un doublon")
check(logs("UI_EventTop.Tile.Pop : 2 éléments portent ce nom", "WARN") == 1, "aucun enfant direct, deux plus bas : toujours un doublon")
check(logs("Guard_Z1.Animations.Alert : animation hors contrat") == 0, "Alert d'un vigile de magasin : au contrat")
check(logs("Guard_Z1.Animations.Alert : AnimationId vide", "WARN") == 1, "Alert d'un vigile de magasin : contrôlée comme les autres")
check(logs("Guard_Z1.Animations.Pirouette : animation hors contrat", "WARN") == 1, "animation inconnue : toujours signalée")
check(logs("NightGuard.Animations.Alert : animation hors contrat", "WARN") == 1, "vigile de nuit : Alert reste hors contrat")
-- Vrai doublon : deux Template côte à côte.
gui("TextButton", "Template", list)
breaks.Parent = nil
newInstance("Model", { Name = "BreaksAway", Parent = vault })
fractured:FindFirstChild("Shard_07"):Destroy()
run()
check(logs("Template : 2 éléments portent ce nom", "WARN") == 1, "deux Template côte à côte : toujours un doublon")
check(logs("ENV_Event_FortuneVault.BreaksAway doit être un Folder", "WARN") == 1, "BreaksAway d'une autre classe : signalé")
check(logs("WindowFractured : Shard_07 introuvable(s) (facultatifs", "WARN") == 1, "un éclat manquant : un avertissement")
vault:FindFirstChild("BreaksAway").Parent = nil
fractured.Parent = nil
run()
check(logs("ENV_Event_FortuneVault.WindowFractured introuvable (facultatif", "WARN") == 1 and logs("ENV_Event_FortuneVault.BreaksAway introuvable (facultatif", "WARN") == 1, "sans eux : facultatifs, un avertissement chacun")
finish("contrat")

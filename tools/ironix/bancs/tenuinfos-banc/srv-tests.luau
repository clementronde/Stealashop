--!nocheck
-- Banc tenuinfos, partie serveur (Cantin 17/12 soir : « pour les objets tenus en main, il faudrait qu'on voie leur nom, leur
-- poids, leur mutation et leur prix, comme quand ils sont posés » ; Features.HeldItemInfo). Vrais HeldItemService et
-- DisplayService (harnais d'a142). BB_Item de Clément simulé dans Assets/UI comme livré (ItemName, Rarity, Income, Mutation,
-- Weight caché par défaut). Attentes en littéraux ; le « $/s » se compare à celui du même objet exposé sur un présentoir
-- (critère de Cantin : « comme quand ils sont posés »).
local ON = TENUINFOS_PASS == "on"
advance(1000)
startServer()
do
	local ui = ASSETS:FindFirstChild("UI") or folder(ASSETS, "UI")
	local board = make("BillboardGui", { Name = "BB_Item" })
	for _, name in { "ItemName", "Rarity", "Income", "Mutation", "Weight" } do
		make("TextLabel", { Name = name, Text = "", Visible = name ~= "Weight" }, board)
	end
	board.Parent = ui
end
local data = newProfile()
addItem(data, "phone", "Z3_Smartphone", nil, 3, 2)
data.Items.phone.Mutation = { Size = "Colossal" }
data.Items.phone.Weight = 237
addItem(data, "twin", "Z3_Smartphone", nil, 3, 3)
data.Items.twin.Mutation = { Size = "Colossal" }
data.Items.twin.Weight = 237
addItem(data, "small", "Z1_Banane", nil, 1, 4)
data.Items.small.Weight = 12.5
data.Items.locked = { Id = "Z3_TeleGeante", Source = "NPC", At = 5, Zone = 3, AntiTheft = true }
local ada = join("Ada", data)
local bobData = newProfile()
addItem(bobData, "bobs", "Z1_Banane", nil, 1, 0)
bobData.Items.bobs.Weight = 3
local bob = join("Bob", bobData)
advance(1.5)

local function boardOf(tool)
	local model = tool and tool:FindFirstChild("HeldItem")
	return model and model:FindFirstChild("BB_Item")
end
local function countBoards(tool)
	local n = 0
	for _, d in tool:GetDescendants() do
		if d.Name == "BB_Item" then
			n += 1
		end
	end
	return n
end
local function texts(board)
	if board == nil then
		return nil
	end
	local out = {}
	for _, name in { "ItemName", "Rarity", "Income", "Mutation", "Weight" } do
		local label = board:FindFirstChild(name)
		out[name] = label and label.Text
		out[name .. "Visible"] = label and label.Visible
	end
	return out
end

section("0. interrupteur (" .. TENUINFOS_PASS .. ")")
local Features = sharedModule("Config/Features", "server")
check((Features.HeldItemInfo == true) == ON and Features.HeldItemInfoDev == false, `HeldItemInfo = {tostring(ON)}, HeldItemInfoDev = false`)
local before = snapshot(ada)

section("1. objet muté et pesé, en main")
holdAs(ada, "phone")
local tool = heldTool(ada)
check(tool ~= nil and tool:GetAttribute("HeldItemUid") == "phone", "(banc) le Smartphone est en main")
local board = boardOf(tool)
check(snapshot(ada) == before, "P1 en main : profil inchangé (Items, Display, argent)")
if ON then
	local t = texts(board)
	check(board ~= nil and board:IsA("BillboardGui"), "T1 BB_Item posé sur le modèle tenu")
	check(tool and countBoards(tool) == 1, `T2 un seul BB_Item par objet tenu ({tool and countBoards(tool)})`)
	check(t and t.ItemName == "Smartphone", `T3 nom « Smartphone » ({t and t.ItemName})`)
	check(t and t.Rarity == "UNCOMMON", `T4 rareté « UNCOMMON » ({t and t.Rarity})`)
	check(t and t.Mutation == "COLOSSAL" and t.MutationVisible == true, `T5 mutation « COLOSSAL » montrée ({t and t.Mutation})`)
	check(t and t.Weight == "237 KG" and t.WeightVisible == true, `T6 poids « 237 KG » montré ({t and t.Weight})`)
	check(t and type(t.Income) == "string" and string.match(t.Income, "^%+%$[%d%.]+[KMBT]?/s$") ~= nil, `T7 prix au format « +$N/s » ({t and t.Income})`)
	local point = board and board.Adornee
	local part = point and point.Parent
	local weld = part and part:FindFirstChildOfClass("WeldConstraint")
	check(point ~= nil and point:IsA("Attachment") and part:IsDescendantOf(tool) and weld ~= nil and weld.Part0 == tool:FindFirstChild("Handle"),
		"T8 accroché à une pièce de l'objet soudée à la poignée (suit la main)")
	check(board and board.Parent == tool:FindFirstChild("HeldItem") and tool.Parent == ada.Character, "T9 dans le Tool du personnage : répliqué, vu par tous")

	section("2. même étiquette que le même objet exposé sur un présentoir")
	fireAs(ada, "PlaceItemAuto", "twin")
	flush()
	advance(0.2)
	local shown = displayModelOf(ada, "twin")
	local s = texts(shown and shown:FindFirstChild("BB_Item"))
	check(shown ~= nil and s ~= nil, "(banc) le jumeau est exposé, avec son BB_Item")
	for _, key in { "ItemName", "Rarity", "Income", "Mutation", "MutationVisible", "Weight", "WeightVisible" } do
		check(s and t and s[key] == t[key], `E.{key} en main = exposé ({t and tostring(t[key])} / {s and tostring(s[key])})`)
	end
else
	check(tool and countBoards(tool) == 0, "O1 coupé : aucun BB_Item sur l'objet tenu (comme avant)")
end

section("3. objet sans mutation, autre joueur, objet sous antivol")
holdAs(ada, "small")
local small = heldTool(ada)
check(small and small:GetAttribute("HeldItemUid") == "small", "(banc) la banane est en main")
check(tool == nil or tool.Parent == nil, "(banc) le Smartphone a quitté la main")
if ON then
	local t = texts(boardOf(small))
	check(t and t.ItemName == "Banana" and t.Rarity == "COMMON", `S1 « Banana », « COMMON » ({t and t.ItemName}, {t and t.Rarity})`)
	check(t and t.MutationVisible == false and t.Mutation == "", "S2 sans mutation : ligne Mutation cachée")
	check(t and t.Weight == "12.5 KG" and t.WeightVisible == true, `S3 poids « 12.5 KG » ({t and t.Weight})`)
	holdAs(bob, "bobs")
	local bt = texts(boardOf(heldTool(bob)))
	check(bt and bt.ItemName == "Banana" and bt.Weight == "3 KG", `S4 Bob aussi : son objet porte BB_Item ({bt and bt.Weight})`)
	holdAs(ada, "locked")
	local lt = heldTool(ada)
	local lm = lt and lt:FindFirstChild("HeldItem")
	check(lm and lm:GetAttribute("AntiTheft") == true and boardOf(lt) ~= nil, "S5 sous antivol : BB_Item posé, attribut AntiTheft (le client l'éteint, BB_AntiTheft le remplace)")
	check(texts(boardOf(lt)) and texts(boardOf(lt)).ItemName == "Giant TV", "S6 « Giant TV »")
else
	check(countBoards(small) == 0, "O3 coupé : rien sur la banane non plus")
end

check(not logHas("[Loader", "WARN"), "Z1 aucun module en échec")
check(not logHas("objet au sol", "WARN"), "Z2 aucun modèle non construit")
summary("banc tenuinfos serveur " .. TENUINFOS_PASS)

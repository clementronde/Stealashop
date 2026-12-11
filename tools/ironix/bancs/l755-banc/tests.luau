--!nocheck
-- Scenarios du banc L-755 point 3b : Carry/WeightLabel (poids de repli sur BB_Carry) et son cablage dans CarryService.

local shared = make("Folder", { Name = "Shared" }, ReplicatedStorage)
for key in SOURCES do
	local rel = string.match(key, "^shared/(.+)%.luau$")
	if rel then
		local parent = shared
		local segments = string.split(rel, "/")
		for i = 1, #segments - 1 do
			parent = parent:FindFirstChild(segments[i]) or make("Folder", { Name = segments[i] }, parent)
		end
		moduleScript(parent, segments[#segments], key)
	end
end
local server = make("Folder", { Name = "Server" }, ServerScriptService)
local services = make("Folder", { Name = "Services" }, server)
local carryFolder = make("Folder", { Name = "Carry" }, services)
local guardFolder = make("Folder", { Name = "Guard" }, services)
SOURCES["stub/Switch"] = "local S = { value = false }\nfunction S.On(name) return S.value and name == \"CarryWeightLabel\" end\nreturn S"
local switchModule = moduleScript(guardFolder, "Switch", "stub/Switch")
local weightModule = moduleScript(carryFolder, "WeightLabel", "server/Services/Carry/WeightLabel.luau")
local WeightLabel = requireModule(weightModule, "server")
local Features = requireModule(shared.Config.Features, "server")
local Switch = requireModule(switchModule, "server")
local ItemWeight = requireModule(shared.ItemWeight, "server")

local function section(t) print("-- " .. t) end
section("1. interrupteur")
check(Features.CarryWeightLabel == false and Features.CarryWeightLabelDev == true, "PROD coupe, DEV allume (convention des voisins)")
local function bb(withWeight)
	local gui = make("BillboardGui", { Name = "BB_Carry" })
	local card = make("Frame", { Name = "Card" }, gui)
	make("TextLabel", { Name = "Rarity" }, card)
	if withWeight then
		make("TextLabel", { Name = "Weight" }, gui)
	end
	return gui
end
local text = ItemWeight.Format(12.5)
check(text == "12.5 kg", "format du poids existant : " .. text)

Switch.value = false
local g1 = bb(false)
check(WeightLabel.Add(g1, text) == false and g1:FindFirstChild("Weight") == nil, "interrupteur coupe : aucun repli")

section("2. interrupteur allume")
Switch.value = true
local g2 = bb(false)
check(WeightLabel.Add(g2, text) == true, "repli ajoute")
local label = g2:FindFirstChild("Weight")
check(label ~= nil and label:IsA("TextLabel") and label.Text == "12.5 kg", "TextLabel Weight, texte « 12.5 kg »")
check(label.Parent == g2 and label.TextScaled == true, "pose sur le billboard, texte ajuste")
check(WeightLabel.Add(bb(false), nil) == false, "poids inconnu : rien")
check(WeightLabel.Add(bb(false), "") == false, "texte vide : rien")

section("3. element de Clement present")
local g3 = bb(true)
check(WeightLabel.Add(g3, text) == false, "Weight deja livre : pas de doublon")
local count = 0
for _, c in g3:GetChildren() do
	if c.Name == "Weight" then
		count += 1
	end
end
check(count == 1, "un seul Weight")

section("4. cablage CarryService")
local src = SOURCES["server/Services/CarryService.luau"]
check(string.find(src, "weightLabel.Add(gui", 1, true) ~= nil, "itemLabel appelle WeightLabel.Add")
check(string.find(src, 'FindFirstChild("WeightLabel")', 1, true) ~= nil, "module charge")

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
if FAILS > 0 then
	print("Sortie des modules :")
	dumpLog()
end

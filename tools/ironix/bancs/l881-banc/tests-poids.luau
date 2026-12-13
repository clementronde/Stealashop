--!nocheck
-- Banc l881, partie poids (L-881 point 4 ; Features.RewardsUnboxTidy). Le diagnostic de Clément (13/12) : dans BB_Carry,
-- le poids « 1.5 kg » est à y = -20, hors du billboard, coupé par le haut de l'écran. Cause : BB_Carry de Clément range ses
-- lignes par un UIListLayout (aligné en bas) ; le repli Weight du code (Carry/WeightLabel, 0,45 de haut) s'y ajoute en
-- tête et la pile (0,27 + 0,24 + 0,24 + 0,45 = 1,20) déborde de 0,20 au-dessus du cadre. Relevé de BB_Carry dans le DEV
-- (lecture seule, 13/12) : ItemName 0,2727, Rarity 0,2424, Income 0,2424, Mutation 0,2424 (cachée sans mutation).
-- POIDS_PASS = "on" (allumé) ou "off" (coupé). Attentes en littéraux.

-- UDim2 du faux Roblox d'a11 : X et Y nombres ; ici des UDim (Scale, Offset), comme Roblox (lu par Carry/WeightLabel).
UDim2.fromScale = function(x, y)
	return { X = { Scale = x, Offset = 0 }, Y = { Scale = y, Offset = 0 } }
end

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
-- Interrupteurs vus par le module : CarryWeightLabel allumé (L-755), RewardsUnboxTidy selon la passe.
SOURCES["stub/Switch"] = "local S = { tidy = false }\nfunction S.On(name) if name == \"CarryWeightLabel\" then return true end if name == \"RewardsUnboxTidy\" then return S.tidy end return false end\nreturn S"
local switchModule = moduleScript(guardFolder, "Switch", "stub/Switch")
local weightModule = moduleScript(carryFolder, "WeightLabel", "server/Services/Carry/WeightLabel.luau")
local WeightLabel = requireModule(weightModule, "server")
local Switch = requireModule(switchModule, "server")
local Features = requireModule(shared.Config.Features, "server")
local ON = POIDS_PASS == "on"
Switch.tidy = ON

print("-- interrupteur")
check(Features.RewardsUnboxTidy == true and Features.RewardsUnboxTidyDev == true, "fichier : PROD et DEV allumés (T-817 passé)")

-- BB_Carry tel que relevé dans le DEV (mutation : ligne Mutation visible).
local function carry(withLayout, mutation)
	local gui = make("BillboardGui", { Name = "BB_Carry" })
	make("TextLabel", { Name = "ItemName", Size = UDim2.fromScale(1, 0.2727), Visible = true }, gui)
	make("TextLabel", { Name = "Rarity", Size = UDim2.fromScale(1, 0.2424), Visible = true }, gui)
	make("TextLabel", { Name = "Income", Size = UDim2.fromScale(1, 0.2424), Visible = true }, gui)
	make("TextLabel", { Name = "Mutation", Size = UDim2.fromScale(1, 0.2424), Visible = mutation == true }, gui)
	if withLayout then
		make("UIListLayout", { Name = "UIListLayout" }, gui)
	end
	return gui
end
local function near(a, b)
	return math.abs(a - b) < 0.002
end

print("-- BB_Carry avec UIListLayout (le relevé du DEV)")
local g1 = carry(true, false)
check(WeightLabel.Add(g1, "1.5 kg") == true, "repli Weight ajouté")
local w1 = g1:FindFirstChild("Weight")
local h1 = w1 and w1.Size.Y.Scale
if ON then
	check(near(h1, 0.2425), `allumé : hauteur 0,2425 = la place libre (1 - 0,2727 - 0,2424 - 0,2424) ({h1})`)
	check(near(0.2727 + 0.2424 + 0.2424 + h1, 1), "allumé : la pile tient dans le cadre (somme 1)")
else
	check(near(h1, 0.45), `coupé : hauteur 0,45 comme avant ({h1})`)
	check(0.2727 + 0.2424 + 0.2424 + h1 > 1.19, "coupé : la pile déborde de 0,20 au-dessus du cadre (le défaut, constaté)")
end

print("-- objet muté (ligne Mutation visible) : place libre presque nulle")
local g2 = carry(true, true)
WeightLabel.Add(g2, "12.5 kg")
local h2 = g2.Weight.Size.Y.Scale
if ON then
	check(near(h2, 0.15), `allumé : plancher 0,15 ({h2})`)
else
	check(near(h2, 0.45), `coupé : 0,45 ({h2})`)
end

print("-- sans UIListLayout (repli au-dessus du cadre, L-755) : inchangé")
local g3 = carry(false, false)
WeightLabel.Add(g3, "1.5 kg")
check(near(g3.Weight.Size.Y.Scale, 0.45) and g3.Weight.Size.X.Scale == 0.8, "0,8 × 0,45 comme avant, allumé ou coupé")

print("-- Weight de Clément livré : pas de repli")
local g4 = carry(true, false)
make("TextLabel", { Name = "Weight" }, g4)
check(WeightLabel.Add(g4, "1.5 kg") == false, "aucun doublon")

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

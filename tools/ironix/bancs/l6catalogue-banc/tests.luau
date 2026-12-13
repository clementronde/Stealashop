--!nocheck
-- Banc l6catalogue (13/12, audit I3x, lot L6b) : un objet dont l'ItemId est sorti de tout catalogue est signalé au
-- chargement du profil par une ligne orange (WARN) de DataService ; rien n'est retiré ni remplacé. Vrais DataService et
-- Config/Items sur le faux Roblox d'a53 (catalogue v3 de main, zone 7 coupée).
-- Chaque section dit quelle régression elle attrape.
local PATTERN = "dont l'ItemId est sorti du catalogue"
advance(1000)
startServer()
local Items = sharedModule("Config/Items")

local function warnsFor(name)
	local out = {}
	for _, line in LOG do
		if line.kind == "WARN" and line.side == "server" and string.find(line.text, PATTERN, 1, true) and string.find(line.text, `] {name} (`, 1, true) then
			table.insert(out, line.text)
		end
	end
	return out
end
local function itemCount(data)
	local n = 0
	for _ in data.Items do
		n += 1
	end
	return n
end

---------------------------------------------------------------- 0. conditions du banc
-- Sans elles, les cas « gardé sous silence » ne prouvent rien.
section("0 conditions")
check(Items.Version == 3, `catalogue actif v3 ({Items.Version})`)
check(Items.Resolve("Z7_Eventail") == nil and Items.OtherAssets["ITM_Z7_Eventail"] == true, "Z7_Eventail : zone 7 coupée, reconnue (OtherAssets)")
check(Items.V2ToV3.Z1_CanetteDeSoda ~= nil, "Z1_CanetteDeSoda : objet v2 renommé au chargement")
check(Items.Resolve("Exclusive_DiscoBall") ~= nil and Items.Resolve("Z3_BouleANeige") ~= nil, "objet exclusif et objet du catalogue actif connus")
check(Items.Resolve("Z9_ObjetRetire") == nil and Items.OtherAssets["ITM_Z9_ObjetRetire"] == nil, "Z9_ObjetRetire : dans aucun catalogue")

---------------------------------------------------------------- 1. objets hors catalogue signalés
-- Régressions attrapées : aucune ligne (défaut I3x : objet invisible sans un mot) ; ligne sans le nombre ou sans les
-- ItemId ; un objet d'une zone à thème coupée, d'un autre catalogue, exclusif ou renommé compté comme sorti.
section("1 ligne au chargement")
local data = newProfile8()
addItem(data, "g1", "Z3_BouleANeige", 1, 3)
addItem(data, "g2", "Z9_ObjetRetire", nil, 2)
addItem(data, "g3", "Z9_ObjetRetire", nil, 2)
addItem(data, "g4", "Z1_Disparu", nil, 1)
addItem(data, "g5", "Z7_Eventail", nil, 7)
addItem(data, "g6", "Exclusive_DiscoBall", nil, 1)
addItem(data, "g7", "Z1_CanetteDeSoda", nil, 1)
local gus = join("Gus", data, 81)
advance(2)
local lines = warnsFor("Gus")
check(#lines == 1, `Gus : une ligne orange ({#lines})`)
local text = lines[1] or ""
check(string.find(text, "3 objet(s) dont l'ItemId est sorti du catalogue v3", 1, true) ~= nil, `Gus : 3 objets comptés ({text})`)
check(string.find(text, ": Z1_Disparu, Z9_ObjetRetire ×2", 1, true) ~= nil, "Gus : ItemId triés, doublon compté")
local quiet = true
for _, id in { "Z3_BouleANeige", "Z7_Eventail", "Exclusive_DiscoBall", "Z1_CanetteDeSoda" } do
	if string.find(text, id, 1, true) then
		quiet = false
	end
end
check(quiet, "Gus : ni l'objet actif, ni la zone 7 coupée, ni l'exclusif, ni l'objet v2 renommé")

---------------------------------------------------------------- 2. rien n'est changé
-- Régressions attrapées : objet hors catalogue retiré, remplacé ou renommé par le relevé ; chargement bloqué.
section("2 profil intact")
local loaded = dataOf(gus)
check(loaded ~= nil and gus:GetAttribute("ProfileLoaded") == true, "Gus : profil chargé")
check(loaded ~= nil and itemCount(loaded) == 7, `Gus : 7 objets gardés ({if loaded then itemCount(loaded) else "nil"})`)
check(loaded ~= nil and loaded.Items.g2.Id == "Z9_ObjetRetire" and loaded.Items.g3.Id == "Z9_ObjetRetire" and loaded.Items.g4.Id == "Z1_Disparu", "Gus : ItemId sortis gardés tels quels")
check(loaded ~= nil and loaded.Items.g5.Id == "Z7_Eventail", "Gus : objet de la zone 7 gardé tel quel")

---------------------------------------------------------------- 3. profil sans objet sorti
-- Régression attrapée : une ligne pour tout le monde (bruit à chaque arrivée).
section("3 profil propre")
local clean = newProfile8()
addItem(clean, "h1", "Z3_BouleANeige", 1, 3)
addItem(clean, "h2", "Z7_Eventail", nil, 7)
local hal = join("Hal", clean, 82)
advance(2)
check(dataOf(hal) ~= nil and #warnsFor("Hal") == 0, `Hal : aucune ligne ({#warnsFor("Hal")})`)

---------------------------------------------------------------- 4. liste coupée
-- Régression attrapée : une ligne sans fin pour un profil plein d'objets sortis.
section("4 dix ItemId au plus")
local many = newProfile8()
for i = 1, 12 do
	addItem(many, `i{i}`, string.format("Z9_Retire%02d", i), nil, 1)
end
local ivy = join("Ivy", many, 83)
advance(2)
local ivyLines = warnsFor("Ivy")
local ivyText = ivyLines[1] or ""
check(#ivyLines == 1 and string.find(ivyText, "12 objet(s)", 1, true) ~= nil, `Ivy : une ligne, 12 objets ({ivyText})`)
check(string.find(ivyText, "Z9_Retire10, …", 1, true) ~= nil and string.find(ivyText, "Z9_Retire11", 1, true) == nil, "Ivy : 10 ItemId puis « … »")
check(dataOf(ivy) ~= nil and itemCount(dataOf(ivy)) == 12, "Ivy : 12 objets gardés")

summary("scénario l6catalogue")

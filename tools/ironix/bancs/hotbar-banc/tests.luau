--!nocheck
-- Banc hotbar (13/12, lot L4 de fix-1312, couverture de l'inventaire) : HotbarService (vrai, avec le vrai DataService sur le
-- faux ProfileStore du harnais a53 et le vrai Shared/HotbarLayout, Net/Definitions et Net/Validate).
-- Règles écrites d'où se tirent les attendus (en-tête de HotbarService), jamais de la fonction testée :
--   H1 au chargement : une disposition sauvegardée est ramenée à 6 cases ; un uid qui n'est plus dans Items devient une case
--      vide, un doublon aussi ; "Tool" et "Bat" restent ; l'attribut HotbarLayout du Player en est le texte « a,b,c,d,e,f »
--   H2 un champ Hotbar abîmé (pas une table) est retiré du profil ; sans champ : attribut vide, Get = nil
--   H3 SetHotbar : refusé en entier (rien ne change) pour un uid pas à ce joueur (même si un autre joueur le possède), pour un
--      doublon, pour un identifiant mal formé ; un 7e argument est refusé par Net ; accepté pour "Tool", "Bat", ses objets
--   H4 acceptée : champ Hotbar remplacé, attribut remis, gardé après le départ (sauvegarde) et au retour
local ownUid, otherUid = "uid-own", "uid-other"

local function attr(player)
	return player:GetAttribute("HotbarLayout")
end

section("H1 nettoyage au chargement")
local data1 = newProfile8()
data1.Tutorial = { Step = 13, Done = true }
addItem(data1, ownUid, "Z1_Banane", 1, 1, 5)
data1.Hotbar = { "Tool", "Bat", ownUid, "uid-parti", ownUid, "zz" }
local ada = join("Ada", data1, 9101)
advance(1.5)
local layoutAda = DataService.Get(ada).Hotbar
check(type(layoutAda) == "table" and #layoutAda == 6, "H1a disposition de 6 cases gardée dans le profil")
check(layoutAda[1] == "Tool" and layoutAda[2] == "Bat" and layoutAda[3] == ownUid, "H1b Tool, Bat et l'objet à lui restent en place")
check(layoutAda[4] == "" and layoutAda[5] == "" and layoutAda[6] == "", "H1c objet parti, doublon et identifiant inconnu : cases vides")
check(attr(ada) == "Tool,Bat,uid-own,,,", `H1d attribut HotbarLayout = « Tool,Bat,uid-own,,, » (trouvé « {tostring(attr(ada))} »)`)
check(HotbarService.Get(ada) ~= nil and HotbarService.Get(ada)[3] == ownUid, "H1e HotbarService.Get rend une copie de la disposition")

section("H2 champ abîmé et champ absent")
local data2 = newProfile8()
data2.Tutorial = { Step = 13, Done = true }
data2.Hotbar = "n'importe quoi"
local bob = join("Bob", data2, 9102)
advance(1.5)
check(DataService.Get(bob).Hotbar == nil and attr(bob) == "", "H2a champ abîmé : retiré du profil, attribut vide")
local data3 = newProfile8()
data3.Tutorial = { Step = 13, Done = true }
addItem(data3, otherUid, "Z1_Banane", 1, 1, 5)
local cy = join("Cy", data3, 9103)
advance(1.5)
check(HotbarService.Get(cy) == nil and attr(cy) == "", "H2b sans champ : Get = nil, attribut vide")

section("H3 SetHotbar refusé en entier")
local function set(player, ...)
	advance(0.3)
	fireAs(player, "SetHotbar", ...)
	flush()
end
local before = table.concat(DataService.Get(ada).Hotbar, ",")
set(ada, "Tool", "Bat", ownUid, otherUid, "", "")
check(table.concat(DataService.Get(ada).Hotbar, ",") == before and attr(ada) == "Tool,Bat,uid-own,,,", "H3a objet d'un AUTRE joueur : refusé, disposition inchangée")
set(ada, "Tool", "Tool", "", "", "", "")
check(table.concat(DataService.Get(ada).Hotbar, ",") == before, "H3b doublon (Tool deux fois) : refusé, inchangé")
set(ada, ownUid, "Bat", ownUid, "", "", "")
check(table.concat(DataService.Get(ada).Hotbar, ",") == before, "H3c doublon d'un objet à lui : refusé, inchangé")
set(ada, "Tool", "Bat", "uid-inconnu", "", "", "")
check(table.concat(DataService.Get(ada).Hotbar, ",") == before, "H3d uid qui n'est pas dans Items : refusé, inchangé")
set(ada, "Tool", "Bat", ownUid, "", "", "", "Tool")
check(table.concat(DataService.Get(ada).Hotbar, ",") == before, "H3e 7e argument : refusé (Net), inchangé")
set(ada, "Tool", "Bat", string.rep("x", 65), "", "", "")
check(table.concat(DataService.Get(ada).Hotbar, ",") == before, "H3f identifiant de 65 caractères : refusé, inchangé")
set(ada, "Tool", "Bat", "a,b", "", "", "")
check(table.concat(DataService.Get(ada).Hotbar, ",") == before, "H3g identifiant avec une virgule : refusé, inchangé")

section("H4 SetHotbar accepté, gardé")
set(ada, "Bat", ownUid, "Tool")
local l = DataService.Get(ada).Hotbar
check(#l == 6 and l[1] == "Bat" and l[2] == ownUid and l[3] == "Tool" and l[4] == "" and l[6] == "", "H4a 3 arguments : les 3 autres cases vides, 6 cases gardées")
check(attr(ada) == "Bat,uid-own,Tool,,,", `H4b attribut remis (trouvé « {tostring(attr(ada))} »)`)
set(cy, ownUid)
check(HotbarService.Get(cy) == nil, "H4c un uid qui n'existe que chez AUTRUI : refusé aussi pour Cy (aucun champ créé)")
set(cy, "Bat", otherUid)
check(HotbarService.Get(cy) ~= nil and HotbarService.Get(cy)[2] == otherUid and attr(cy) == "Bat,uid-other,,,,", "H4d Cy accepte son propre objet")
leave(ada)
local saved = SAVED["Player_9101"]
check(saved ~= nil and saved.Hotbar ~= nil and saved.Hotbar[1] == "Bat" and saved.Hotbar[2] == ownUid, "H4e disposition gardée dans la sauvegarde du départ")
local back = join("Ada", nil, 9101)
advance(1.5)
check(attr(back) == "Bat,uid-own,Tool,,,", `H4f au retour : même disposition (trouvé « {tostring(attr(back))} »)`)

summary("scénario hotbar")

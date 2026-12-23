---------------------------------------------------------------- vigilesmagasin
-- Banc vigilesmagasin (L-1017) : ligne GuardModel du vrai ContractChecker. Arbre et faux Roblox du banc a22-core.
local Map = folder(Workspace, "Map")
local Assets = ReplicatedStorage:FindFirstChild("Assets") or folder(ReplicatedStorage, "Assets")
local Guards = Assets:FindFirstChild("Guards") or folder(Assets, "Guards")
local function vigile(name, humanoid, racine)
	local model = new("Model", { Name = name }, Guards)
	if humanoid then
		local hum = new("Humanoid", { Name = "Humanoid" }, model)
		rawget(hum, "_props").RigType = Enum.HumanoidRigType.R15 -- propriété absente du faux Humanoid
		rawget(hum, "_known").RigType = true
		new("Animator", { Name = "Animator" }, hum)
	end
	if racine then
		new("Part", { Name = "HumanoidRootPart" }, model)
	end
end
vigile("Guard_Z1_Momie", true, true)
vigile("SansHumanoid", false, true)
vigile("SansRacine", true, false)
local stores = {}
local function magasin(name, parent)
	local store = new("Model", { Name = name }, parent)
	store:SetAttribute("Zone", 1)
	addTag(store, "NPCStore")
	stores[name] = store
end
magasin("STORE_Z1_Un", Map)
magasin("STORE_Z1_Deux", Map)
magasin("STORE_Z1_Travail", folder(Workspace, "_SHOWROOM_CLEMENT"))
local Checker = requireModule(CheckerModule, "server")
local function lignes(un, deux, travail)
	stores.STORE_Z1_Un:SetAttribute("GuardModel", un)
	stores.STORE_Z1_Deux:SetAttribute("GuardModel", deux)
	stores.STORE_Z1_Travail:SetAttribute("GuardModel", travail)
	clearLog()
	Checker.Start()
	local list, bilan = {}, nil
	for _, line in LOG do
		if string.find(line.text, "GuardModel", 1, true) then
			table.insert(list, line)
		end
		bilan = bilan or string.match(line.text, "Contrat : (%d+) problème") or (string.find(line.text, "Contrat : OK", 1, true) and "0")
	end
	return list, bilan
end
local list, base = lignes(nil, nil, nil)
check(#list == 0 and base ~= nil, "C1 sans attribut : aucune ligne")
list = lignes("Guard_Z1_Momie", "Guard_Z1_Momie", nil)
check(#list == 0, "C2 bon nom : aucune ligne")
local bilan
list, bilan = lignes("Guard_Z1_Momy", "SansHumanoid", nil)
check(#list == 1 and list[1].kind == "WARN", "C3 deux noms faux : une seule ligne orange")
check(#list == 1 and string.find(list[1].text, "STORE_Z1_Deux = « SansHumanoid », STORE_Z1_Un = « Guard_Z1_Momy »", 1, true) ~= nil, "C4 elle nomme les magasins et les noms posés")
check(bilan == base, `C5 pas compté comme un problème ({bilan} contre {base})`)
list = lignes("SansRacine", nil, nil)
check(#list == 1, "C6 modèle sans HumanoidRootPart : signalé")
list = lignes(12, nil, nil)
check(#list == 1, "C7 attribut qui n'est pas un texte : signalé")
list = lignes(nil, nil, "Inconnu")
check(#list == 0, "C8 magasin d'un dossier de travail : ignoré")
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

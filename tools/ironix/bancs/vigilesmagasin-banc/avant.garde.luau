-- Banc vigilesmagasin : modèles d'Assets/Guards et attributs GuardModel, posés avant le démarrage du serveur (inséré par
-- run.sh avant tests.luau d'a193). CAS : propre (un modèle par magasin), sans (aucun attribut), faux (noms faux).
GUARDS_FOLDER = folder(ReplicatedStorage:FindFirstChild("Assets") or folder(ReplicatedStorage, "Assets"), "Guards")
function fauxVigile(name, quoi)
	local model = make("Model", { Name = name })
	if quoi ~= "sansracine" then
		model.PrimaryPart = make("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(0, 3, 0), Transparency = 1 }, model)
	end
	make("Part", { Name = "UpperTorso", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(0, 3, 0) }, model)
	make("Part", { Name = "Head", Size = Vector3.new(1.2, 1.2, 1.2), CFrame = CFrame.new(0, 5, 0) }, model)
	if quoi ~= "sanshumanoid" then
		make("Humanoid", { Name = "Humanoid", RigType = Enum.HumanoidRigType.R15, HipHeight = 2 }, model)
	end
	model.Parent = GUARDS_FOLDER
	return model
end
fauxVigile("Guard_Z1")
fauxVigile("Guard_Z1_Pharaon")
fauxVigile("Guard_Z1_Momie")
fauxVigile("SansHumanoid", "sanshumanoid")
fauxVigile("SansRacine", "sansracine")
if CAS == "propre" then
	STORE_A:SetAttribute("GuardModel", "Guard_Z1_Pharaon")
	STORE_B:SetAttribute("GuardModel", "Guard_Z1_Momie")
elseif CAS == "faux" then
	STORE_A:SetAttribute("GuardModel", "Guard_Z1_Pharaoh") -- mal écrit
	STORE_B:SetAttribute("GuardModel", "SansHumanoid")
end

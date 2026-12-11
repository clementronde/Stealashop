--!nocheck
-- OBJ-015 : icônes des objets de la zone 3 (Noël), en Decal ICON_<ItemId> dans ReplicatedStorage/Assets/Icons (même contrat
-- que les icônes des zones 1 à 3, Contract/Icons : Texture = rbxassetid://<image>). Copie adaptée de icons_z2_pirates_decals.luau.
-- Images : StealAShop-Art/Items/Z3_Noel/Icones/ICON/ICON_Z3_<Objet>.png (512 px, contour #040435), publiées au nom du groupe
-- RoundStone Studio par tools/clement/publier_objets_z3.ps1 (type Decal, ID dans Z3_Noel/Publication/ids_Z3.csv).
-- DECALS ci-dessous est rempli par ce script : lancer Publication/icons_z3_decals_pret.luau (même fichier avec la table collée
-- entre les marqueurs, écrit par publier_objets_z3.ps1), pas ce modèle vide. L'ID de l'image est lu ici par
-- InsertService:LoadAsset sur chaque Decal publié. À lancer en Edit (DEV, puis LAB si besoin).
-- Rejouable : un Decal du même nom est seulement mis à jour (Texture), jamais renommé ni supprimé (l'ancienne valeur est donnée
-- dans le rapport). Ne crée aucun script.
local DRY_RUN = true -- true : liste ce qui serait créé ou mis à jour, ne touche à rien (LoadAsset compris : seulement lu)

local DECALS = {
	-- DEBUT_IDS (écrit par publier_objets_z3.ps1, 2026-12-11 12:09)
		Z3_BonhommeDeNeige = 114725428685901,
		Z3_BouleANeige = 128741911879251,
		Z3_BouleDeNoel = 116966555612355,
		Z3_CasseNoisette = 72611531707966,
		Z3_ChaussetteGarnie = 77567856026499,
		Z3_ClocheDoree = 86634813441147,
		Z3_CouronneDeHoux = 129049679300675,
		Z3_FloconDeCristal = 85320699179565,
		Z3_HotteDeCadeaux = 83481794142782,
		Z3_RenneDore = 72609706925155,
		Z3_SapinDecore = 134430787170945,
		Z3_TraineauDuPereNoel = 114489895367280,
	-- FIN_IDS
}

local InsertService = game:GetService("InsertService")
local Assets = game:GetService("ReplicatedStorage"):WaitForChild("Assets")
local Icons = Assets:FindFirstChild("Icons")
assert(Icons, "ReplicatedStorage/Assets/Icons introuvable")
assert(next(DECALS) ~= nil, "DECALS vide : lancer Publication/icons_z3_decals_pret.luau, écrit par publier_objets_z3.ps1 après la publication")

local out = {}
local created, updated, same = 0, 0, 0
local ids = {}
for itemId in DECALS do table.insert(ids, itemId) end
table.sort(ids)
for _, itemId in ids do
	local decalId = DECALS[itemId]
	local ok, model = pcall(InsertService.LoadAsset, InsertService, decalId)
	local loaded = ok and model and model:FindFirstChildWhichIsA("Decal", true)
	if not loaded then
		table.insert(out, `{itemId} : Decal {decalId} illisible ({if ok then "vide" else tostring(model)})`)
		continue
	end
	local texture = loaded.Texture
	model:Destroy()
	local name = "ICON_" .. itemId
	local decal = Icons:FindFirstChild(name)
	if decal and decal:IsA("Decal") then
		if decal.Texture ~= texture then
			table.insert(out, `{name} : {if DRY_RUN then "serait mis à jour" else "mis à jour"} ({decal.Texture} -> {texture})`)
			if not DRY_RUN then decal.Texture = texture end
			updated += 1
		else
			same += 1
			table.insert(out, `{name} : déjà à jour`)
		end
	else
		table.insert(out, `{name} : {if DRY_RUN then "serait créé" else "créé"} = {texture}`)
		if not DRY_RUN then
			decal = Instance.new("Decal")
			decal.Name = name
			decal.Texture = texture
			decal.Parent = Icons
		end
		created += 1
	end
end
if not DRY_RUN then game:GetService("ChangeHistoryService"):SetWaypoint("Icônes des objets de Noël (Z3)") end
table.insert(out, string.format("%s%d Decals créés, %d mis à jour, %d déjà à jour", if DRY_RUN then "DRY_RUN : " else "", created, updated, same))
return table.concat(out, "\n")

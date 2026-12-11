--!nocheck
-- Liaison L-736 (11/12) : icônes des objets de la zone 6 (Grèce antique), en Decal ICON_<ItemId> dans ReplicatedStorage/Assets/Icons (même contrat
-- que les icônes des zones 1 à 3, Contract/Icons : Texture = rbxassetid://<image>). Copie adaptée de icons_z2_pirates_decals.luau.
-- Images : StealAShop-Art/Items/Z6_Grece/Icones/ICON/ICON_Z6_<Objet>.png (512 px, contour #040435), publiées au nom du groupe
-- RoundStone Studio par tools/clement/publier_objets_z6.ps1 (type Decal, ID dans Z6_Grece/Publication/ids_Z6.csv).
-- DECALS ci-dessous est rempli par ce script : lancer Publication/icons_z6_decals_pret.luau (même fichier avec la table collée
-- entre les marqueurs, écrit par publier_objets_z6.ps1), pas ce modèle vide. L'ID de l'image est lu ici par
-- InsertService:LoadAsset sur chaque Decal publié. À lancer en Edit (DEV, puis LAB si besoin).
-- Rejouable : un Decal du même nom est seulement mis à jour (Texture), jamais renommé ni supprimé. ICON_Z6_<Nom> existant
-- serait seulement mis à jour (l'ancienne valeur est donnée dans le rapport). Ne crée aucun script.
local DRY_RUN = true -- true : liste ce qui serait créé ou mis à jour, ne touche à rien (LoadAsset compris : seulement lu)

local DECALS = {
	-- DEBUT_IDS (écrit par publier_objets_z6.ps1, 2026-12-11 12:29)
		Z6_Amphore = 115909471308859,
		Z6_ArmureSpartiate = 111241155165659,
		Z6_BouclierDAthena = 127755578198430,
		Z6_CasqueSpartiate = 84006181468095,
		Z6_Cerbere = 113865036325203,
		Z6_ChevalDeTroie = 114005269580140,
		Z6_Colonne = 130274538452143,
		Z6_FoudreDeZeus = 92139972889350,
		Z6_Meduse = 135345246521471,
		Z6_Parthenon = 97734375837216,
		Z6_Pegase = 98142980550944,
		Z6_SandalesDHermes = 128628183191508,
	-- FIN_IDS
}

local InsertService = game:GetService("InsertService")
local Assets = game:GetService("ReplicatedStorage"):WaitForChild("Assets")
local Icons = Assets:FindFirstChild("Icons")
assert(Icons, "ReplicatedStorage/Assets/Icons introuvable")
assert(next(DECALS) ~= nil, "DECALS vide : lancer Publication/icons_z6_decals_pret.luau, écrit par publier_objets_z6.ps1 après la publication")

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
if not DRY_RUN then game:GetService("ChangeHistoryService"):SetWaypoint("Icônes des objets de la Grèce antique (Z6)") end
table.insert(out, string.format("%s%d Decals créés, %d mis à jour, %d déjà à jour", if DRY_RUN then "DRY_RUN : " else "", created, updated, same))
return table.concat(out, "\n")

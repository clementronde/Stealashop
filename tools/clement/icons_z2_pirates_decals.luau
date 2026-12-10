--!nocheck
-- L-728 (Cantin, 10/12) : icônes des 12 objets pirates de la zone 2, en Decal ICON_<ItemId> dans
-- ReplicatedStorage/Assets/Icons (même contrat que les icônes v2 et v3 : Texture = rbxassetid://<image>).
-- Images : StealAShop-Art/Items/Z2_Pirates/Icones/ICON/ICON_<ItemId>.png (512 px, contour #040435), rendues dans Blender
-- depuis les GLB publiés (Icones/_scripts/icon_render_glb.py, scène des aperçus du lot pirate), publiées au nom du groupe
-- RoundStone Studio par V3_Meshy/_scripts/publier_icones.ps1 (ID des Decals dans Z2_Pirates/Icones/icon_ids_Z2.csv).
-- DECALS ci-dessous : rempli depuis ce CSV par Icones/_scripts/remplir_decals.py. L'ID de l'image est lu ici par
-- InsertService:LoadAsset sur chaque Decal publié. À lancer en Edit (DEV, puis LAB si besoin). Rejouable : un Decal du
-- même nom est seulement mis à jour (Texture), jamais renommé ni supprimé. Ne crée aucun script.

local DECALS = {
	-- DEBUT_IDS
	Z2_BateauEnBouteille = 122003596429704,
	Z2_BateauPirate = 133980542291709,
	Z2_Boussole = 133956759074271,
	Z2_CarteAuTresor = 90390618198923,
	Z2_ChapeauDePirate = 92335744057326,
	Z2_CoeurMaudit = 91475222643774,
	Z2_CoffreAuTresor = 120445234563680,
	Z2_Kraken = 139008613971641,
	Z2_LongueVue = 118846059907061,
	Z2_PerroquetPirate = 77277342717394,
	Z2_SabreDeCorsaire = 109130635166569,
	Z2_TonneauDeRhum = 111251445139646,
	-- FIN_IDS
}

local InsertService = game:GetService("InsertService")
local Assets = game:GetService("ReplicatedStorage"):WaitForChild("Assets")
local Icons = Assets:FindFirstChild("Icons")
assert(Icons, "ReplicatedStorage/Assets/Icons introuvable")
assert(next(DECALS) ~= nil, "DECALS vide : lancer d'abord remplir_decals.py après la publication")

local out = {}
local created, updated = 0, 0
for itemId, decalId in DECALS do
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
			decal.Texture = texture
			updated += 1
		end
	else
		decal = Instance.new("Decal")
		decal.Name = name
		decal.Texture = texture
		decal.Parent = Icons
		created += 1
	end
	table.insert(out, `{name} = {texture}`)
end
game:GetService("ChangeHistoryService"):SetWaypoint("Icônes des objets pirates (Z2)")
table.insert(out, string.format("%d Decals créés, %d mis à jour", created, updated))
return table.concat(out, "\n")

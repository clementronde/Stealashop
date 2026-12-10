--!nocheck
-- L-728 (Cantin, 10/12) : icônes des 16 nouveaux trails (VFX-002, L-661), en Decal ICON_Trail_<Nom> dans
-- ReplicatedStorage/Assets/Icons, comme les 5 de L-171. <Nom> = champ Texture de Config/Cosmetics sans « FX_Trail_ »
-- (la boutique et l'Index lisent « ICON_ » .. Texture sans « FX_ » : AuraShopController.shopIconName).
-- Images : StealAShop-Art/Icons/Cosmetics/Trails21/ICON_Trail_<Nom>.png (512 px, fond transparent), publiées au nom du
-- groupe RoundStone Studio par Items/V3_Meshy/_scripts/publier_icones.ps1 (-Dossier et -Csv sur Trails21 ; ID dans
-- Trails21/icon_ids_trails21.csv). DECALS ci-dessous : rempli depuis ce CSV par Trails21/_scripts/remplir_decals_trails21.py.
-- L'ID de l'image est lu ici par InsertService:LoadAsset sur chaque Decal publié.
-- À lancer en Edit, dans le jeu DEV (puis le LAB si besoin). Rejouable : un Decal du même nom est seulement mis à jour
-- (Texture), jamais renommé ni supprimé. Ne touche ni aux 5 ICON_Trail_ d'avant ni aux Decals FX_Trail_* de Assets/FX
-- (texture du ruban en jeu). Ne crée aucun script.

local DECALS = {
	-- DEBUT_IDS
	Trail_ArcEnCiel = 123191111574354,
	Trail_Aurore = 114670803089540,
	Trail_CanneSucre = 119366512708023,
	Trail_Confettis = 108326523290789,
	Trail_Eclair = 106088907103171,
	Trail_Ecume = 113576834281462,
	Trail_Empreintes = 119144582378124,
	Trail_Encre = 78885799387686,
	Trail_Galaxie = 73952068050268,
	Trail_Lave = 134942877345603,
	Trail_Neige = 97431804475241,
	Trail_Phenix = 103289839768871,
	Trail_Pieces = 102424562548690,
	Trail_Sable = 104731433231647,
	Trail_Sueur = 77454815283707,
	Trail_TrouNoir = 79400493264289,
	-- FIN_IDS
}

local ATTENDUS = {
	"Sueur", "Confettis", "Ecume", "Encre", "Pieces", "Sable", "Neige", "Empreintes",
	"CanneSucre", "Aurore", "Eclair", "ArcEnCiel", "Lave", "Galaxie", "Phenix", "TrouNoir",
}

assert(game.PlaceId == 131580149465482 or game.PlaceId == 97573431489081, "à lancer dans le jeu DEV (ou le LAB) seulement")
local InsertService = game:GetService("InsertService")
local Assets = game:GetService("ReplicatedStorage"):WaitForChild("Assets")
local Icons = Assets:FindFirstChild("Icons")
assert(Icons, "ReplicatedStorage/Assets/Icons introuvable")
assert(next(DECALS) ~= nil, "DECALS vide : lancer d'abord remplir_decals_trails21.py après la publication")

local out = {}
local created, updated, same = 0, 0, 0
for _, nom in ATTENDUS do
	local key = "Trail_" .. nom
	local decalId = DECALS[key]
	if not decalId then
		table.insert(out, `{key} : pas d'ID (pas encore publié)`)
		continue
	end
	local ok, model = pcall(InsertService.LoadAsset, InsertService, decalId)
	local loaded = ok and model and model:FindFirstChildWhichIsA("Decal", true)
	if not loaded then
		table.insert(out, `{key} : Decal {decalId} illisible ({if ok then "vide" else tostring(model)})`)
		continue
	end
	local texture = loaded.Texture
	model:Destroy()
	local name = "ICON_" .. key
	-- un objet du même nom ailleurs dans Assets (pas un Decal, ou un autre Decal) : signalé, jamais touché
	for _, d in Assets:GetDescendants() do
		if d.Name == name and d.Parent ~= Icons then
			table.insert(out, `homonyme laissé en place : {d:GetFullName()} ({d.ClassName})`)
		end
	end
	local decal = Icons:FindFirstChild(name)
	if decal and decal:IsA("Decal") then
		if decal.Texture ~= texture then
			decal.Texture = texture
			updated += 1
		else
			same += 1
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
game:GetService("ChangeHistoryService"):SetWaypoint("Icônes des 16 trails (L-728)")
table.insert(out, string.format("%d Decals créés, %d mis à jour, %d inchangés (16 attendus)", created, updated, same))
return table.concat(out, "\n")

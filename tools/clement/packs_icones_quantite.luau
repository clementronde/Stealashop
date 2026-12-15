--!nocheck
-- packs_icones_quantite.luau (15/12, demande de Clément : « les bons icons d'argent, en fonction de la quantité achetée »).
--
-- BUT : dans la boutique Robux v26, chaque pack d'argent (Cash10 … Cash720) et de vitesse (Speed10 … Speed480) montre l'image
-- de la maquette (Figma fXjkvf39sRhlsL94YicwDH, cartes Preview_*), sans pastille ni temps écrit (la carte écrit déjà le temps).
-- Le code de Cantin (RobuxShopController.cloneCard) met dans l'« Icon » de la carte la Texture du Decal nommé comme l'icône de
-- l'offre (Config/Monetization) sous ReplicatedStorage/Assets. Ce script change la Texture de ces 11 Decals :
--   UI_Icon_DP_Cash_1  10 min  UI_F2R_IconCash10     1 liasse          (Figma c5d2367c)
--   UI_Icon_DP_Cash_2  30 min  UI_F2R_IconCash30     4 liasses         (c89e9f7c)
--   UI_Icon_DP_Cash_3  1 h     UI_F2R_Pile           pile              (765a8148)
--   UI_Icon_DP_Cash_4  3 h     UI_F2R_CoffreBillets  coffre            (f53d7292)
--   UI_Icon_DP_Cash_5  5 h     UI_F2R_PackCash300    2 coffres, comme la maquette (à publier) ; en attendant UI_F2R_IconCash300 (1)
--   UI_Icon_DP_Cash_6  12 h    UI_F2R_CoffreMax      1 coffre : le Template GridWide en pose 5 autres = 6, comme la maquette
--   UI_Icon_DP_Speed_1 10 min  chaussure rouge (UI_Icon_SpeedBoost, image 114903617420676)
--   UI_Icon_DP_Speed_2 30 min  UI_F2R_PackSpeed30    2 chaussures (à publier)
--   UI_Icon_DP_Speed_3 1 h     UI_F2R_PackSpeed60    3 chaussures (à publier)
--   UI_Icon_DP_Speed_4 3 h     1 chaussure : le Template GridLarge en pose 4 autres = 5, comme la maquette
--   UI_Icon_DP_Speed_5 8 h     idem (5 chaussures) : 8 h = 3 h tant que la retouche ci-dessous n'est pas faite.
-- Planche : StealAShop-Art/Icons/Packs_quantite_2026-12-15/planche_packs_quantite.jpg (et _zoom3) ; images et source au même endroit.
--
-- RETOUCHE_TEMPLATE_SPEED (false ; à passer à true seulement si Clément l'accepte) : 8 h ne peut pas montrer 8 chaussures avec le
-- Template actuel de SpeedSection.GridLarge (4 chaussures fixes + l'Icon, clonés pour 3 h ET 8 h). Avec true : ces 4 chaussures
-- sont cachées (Visible = false, attribut CacheParPacks) et l'Icon couvre leur carré (rotation 0) ; 3 h et 8 h prennent
-- UI_F2R_PackSpeed180 (5) et UI_F2R_PackSpeed480 (8), posées comme la maquette au pixel. Faite seulement si ces deux images sont
-- publiées. Elle est perdue si l'écran est refait par f2r_ui_boutique_v9_code_pret.luau : relancer ce script après.
--
-- MODÈLE, AUX ID À 0 pour les images pas encore publiées. tools/clement/publier_packs_quantite_2026-12-15.ps1 (lancé par Clément)
-- en écrit une copie aux ID remplis : StealAShop-Art/Icons/Packs_quantite_2026-12-15/packs_icones_quantite.luau <- celle à lancer.
-- Une ligne à 0 est signalée et sautée (le Decal garde son image).
--
-- À LANCER par l'exécutant Studio, en Edit (barre de commande), dans le DEV ou le LAB seulement (refus ailleurs).
-- DRY_RUN = true : rien n'est écrit, le script dit ce qu'il ferait. Ensuite DRY_RUN = false, save_place, une ligne au journal.
-- REJOUABLE : un Decal déjà à la bonne image est laissé. Aucun nom, aucun script, aucune couleur n'est touché ; rien n'est créé.
-- Retour arrière : Texture = attribut TextureAvantPacks (posé une seule fois, au premier changement ; TextureAvant, plus ancien,
-- est gardé, ou posé s'il manque) ; retouche : attributs AvantPacks_* de l'Icon, et Visible = true des CacheParPacks.
local DRY_RUN = true
local RETOUCHE_TEMPLATE_SPEED = true -- 15/12 soir : pris par le Chef de projet pour suivre la maquette validée (8 h montre plus de chaussures que 3 h), annoncé à Clément
local PLACES = { [131580149465482] = "DEV", [97573431489081] = "LAB" }

local PUBLIES = { -- ID de Decal des images du 15/12 (écrits par publier_packs_quantite_2026-12-15.ps1 ; 0 = pas encore publiée)
	UI_F2R_PackCash300 = 73191062806439,
	UI_F2R_PackSpeed30 = 100843890026342,
	UI_F2R_PackSpeed60 = 110815527075111,
	UI_F2R_PackSpeed180 = 78673886821374,
	UI_F2R_PackSpeed480 = 123237626313146,
}
-- Images déjà publiées au nom du groupe : ID de Decal (data/f2r_images_ids.csv, Manquantes_2026-12-14/ids.csv) ou ID d'image.
local DEJA = {
	UI_F2R_IconCash10 = { decal = 83487470064443 },
	UI_F2R_IconCash30 = { decal = 136512214531988 },
	UI_F2R_Pile = { decal = 76574730062937 },
	UI_F2R_CoffreBillets = { decal = 130114668670707 },
	UI_F2R_IconCash300 = { decal = 91855466402809 },
	UI_F2R_CoffreMax = { decal = 90582649498847 },
	Chaussure = { image = 114903617420676 }, -- UI_Icon_SpeedBoost (Figma 3416a49c), déjà dans le jeu
}
-- Decal du code -> images voulues, dans l'ordre de préférence (la première publiée gagne).
local CIBLES = {
	{ "UI_Icon_DP_Cash_1", { "UI_F2R_IconCash10" } },
	{ "UI_Icon_DP_Cash_2", { "UI_F2R_IconCash30" } },
	{ "UI_Icon_DP_Cash_3", { "UI_F2R_Pile" } },
	{ "UI_Icon_DP_Cash_4", { "UI_F2R_CoffreBillets" } },
	{ "UI_Icon_DP_Cash_5", { "UI_F2R_PackCash300", "UI_F2R_IconCash300" } },
	{ "UI_Icon_DP_Cash_6", { "UI_F2R_CoffreMax" } },
	{ "UI_Icon_DP_Speed_1", { "Chaussure" } },
	{ "UI_Icon_DP_Speed_2", { "UI_F2R_PackSpeed30" } },
	{ "UI_Icon_DP_Speed_3", { "UI_F2R_PackSpeed60" } },
	{ "UI_Icon_DP_Speed_4", { "Chaussure" } }, -- avec la retouche : UI_F2R_PackSpeed180
	{ "UI_Icon_DP_Speed_5", { "Chaussure" } }, -- avec la retouche : UI_F2R_PackSpeed480
}
-- Retouche : cadre de l'Icon (fraction de la carte 350,061 x 230,303 de la maquette ; AnchorPoint 0,5) = carré qui contient les
-- chaussures des cartes 3 h et 8 h (calculé par _src/build_packs_quantite.py) ; les 4 chaussures fixes du Template.
local RETOUCHE = {
	position = UDim2.new(0.164816, 0, 0.512304, 0),
	size = UDim2.new(0.706975, 0, 1.074603, 0),
	fixes = { "Icon_9731", "Icon_4444", "Icon_2905", "Icon_7730" },
}

local lieu = PLACES[game.PlaceId]
if not lieu then
	error("refus : ce n'est ni le DEV ni le LAB (PlaceId " .. tostring(game.PlaceId) .. ")")
end
local InsertService = game:GetService("InsertService")
local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
if not assets then
	error("ReplicatedStorage/Assets introuvable : rien n'est fait")
end

-- Texture (rbxassetid) d'une image : ID d'image direct, ou Texture du Decal publié (LoadAsset, modèle détruit aussitôt).
local textures = {}
local function texture(nom)
	if textures[nom] ~= nil then
		return textures[nom] or nil
	end
	local id = PUBLIES[nom]
	local def = DEJA[nom]
	local resultat = false
	if def and def.image then
		resultat = "rbxassetid://" .. def.image
	else
		local decalId = (def and def.decal) or id
		if decalId and decalId ~= 0 then
			local ok, modele = pcall(function()
				return InsertService:LoadAsset(decalId)
			end)
			local source = ok and modele and modele:FindFirstChildWhichIsA("Decal", true)
			if source and source.Texture ~= "" then
				resultat = source.Texture
			else
				warn(("[Packs] %s : LoadAsset(%d) n'a pas rendu de Decal avec une Texture"):format(nom, decalId))
			end
			if ok and modele then
				modele:Destroy()
			end
		end
	end
	textures[nom] = resultat
	return resultat or nil
end

local function chiffres(t)
	return t and string.match(t, "(%d+)%D*$") or "?"
end

-- 1. Retouche du Template (option) : décide aussi des images de 3 h et 8 h.
local retouche = RETOUCHE_TEMPLATE_SPEED and PUBLIES.UI_F2R_PackSpeed180 ~= 0 and PUBLIES.UI_F2R_PackSpeed480 ~= 0
if RETOUCHE_TEMPLATE_SPEED and not retouche then
	warn("[Packs] retouche demandée mais UI_F2R_PackSpeed180 ou _480 n'est pas publiée : pas de retouche, 3 h et 8 h = 1 chaussure")
end
local retouches = 0
if retouche then
	for _, cible in CIBLES do
		if cible[1] == "UI_Icon_DP_Speed_4" then
			cible[2] = { "UI_F2R_PackSpeed180" }
		elseif cible[1] == "UI_Icon_DP_Speed_5" then
			cible[2] = { "UI_F2R_PackSpeed480" }
		end
	end
	for _, gui in game:GetService("StarterGui"):GetChildren() do
		local section = gui:IsA("ScreenGui") and gui:FindFirstChild("SpeedSection", true)
		local grille = section and section:FindFirstChild("GridLarge")
		local modele = grille and grille:FindFirstChild("Template")
		-- l'Icon frère des chaussures fixes (pas RobuxIcon.Icon du bouton) ; le Template peut être enveloppé (Card, layouts v26)
		local repere = modele and modele:FindFirstChild("Icon_9731", true)
		local icone = repere and repere.Parent:FindFirstChild("Icon")
		if not (icone and icone:IsA("ImageLabel")) then
			continue -- pas l'écran v26
		end
		retouches += 1
		local deja = icone:GetAttribute("AvantPacks_Size") ~= nil
		print(("[Packs] %s : %s.Icon %s"):format(lieu, modele:GetFullName(), deja and "déjà retouché, recalé" or "retouché"))
		if not DRY_RUN then
			if not deja then
				icone:SetAttribute("AvantPacks_Position", icone.Position)
				icone:SetAttribute("AvantPacks_Size", icone.Size)
				icone:SetAttribute("AvantPacks_Rotation", icone.Rotation)
				icone:SetAttribute("AvantPacks_AnchorPoint", icone.AnchorPoint)
			end
			icone.AnchorPoint = Vector2.new(0.5, 0.5)
			icone.Position = RETOUCHE.position
			icone.Size = RETOUCHE.size
			icone.Rotation = 0
		end
		for _, nom in RETOUCHE.fixes do
			local fixe = icone.Parent:FindFirstChild(nom)
			if fixe and fixe:IsA("GuiObject") then
				print(("[Packs]   %s caché"):format(fixe.Name))
				if not DRY_RUN then
					fixe:SetAttribute("CacheParPacks", true)
					fixe.Visible = false
				end
			end
		end
	end
	if retouches == 0 then
		warn("[Packs] aucun écran v26 (SpeedSection.GridLarge.Template avec Icon_9731) dans StarterGui : retouche non faite")
	end
end

-- 2. Les Decals du code.
local faits, aJour, attente, rates = 0, 0, {}, {}
for _, cible in CIBLES do
	local nom, voulues = cible[1], cible[2]
	local choisie, tex = nil, nil
	for _, v in voulues do
		tex = texture(v)
		if tex then
			choisie = v
			break
		end
	end
	local decals = {}
	for _, d in assets:GetDescendants() do
		if d:IsA("Decal") and d.Name == nom then
			table.insert(decals, d)
		end
	end
	if not choisie then
		table.insert(attente, nom .. " (" .. table.concat(voulues, " ou ") .. " : pas encore publiée)")
	elseif #decals == 0 then
		table.insert(rates, nom .. " (aucun Decal de ce nom sous Assets : rien créé)")
	else
		if #decals > 1 then
			warn(("[Packs] %s : %d Decals de ce nom sous Assets, tous mis à jour"):format(nom, #decals))
		end
		for _, d in decals do
			if d.Texture == tex then
				aJour += 1
				print(("[Packs] %s : déjà %s (%s)"):format(d:GetFullName(), choisie, chiffres(tex)))
			else
				print(("[Packs] %s : %s -> %s (%s)%s"):format(d:GetFullName(), chiffres(d.Texture), choisie, chiffres(tex),
					DRY_RUN and " [essai]" or ""))
				if not DRY_RUN then
					if d:GetAttribute("TextureAvant") == nil then
						d:SetAttribute("TextureAvant", d.Texture)
					end
					if d:GetAttribute("TextureAvantPacks") == nil then
						d:SetAttribute("TextureAvantPacks", d.Texture)
					end
					d.Texture = tex
				end
				faits += 1
			end
		end
	end
end

print(("Packs selon la quantité (%s%s) : %d Decal(s) %s, %d déjà à jour ; retouche du Template : %s ; en attente de publication : %s ; ratés : %s"):format(
	lieu, DRY_RUN and ", ESSAI" or "", faits, DRY_RUN and "à changer" or "changés", aJour,
	retouche and (retouches .. " écran(s)") or "non",
	#attente > 0 and table.concat(attente, ", ") or "aucune", #rates > 0 and table.concat(rates, ", ") or "aucun"))

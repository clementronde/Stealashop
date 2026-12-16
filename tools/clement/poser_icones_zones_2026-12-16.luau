--!nocheck
-- Icônes de zone du 16/12 (faites par ChatGPT, validées par Clément le 16/12) : pose dans ReplicatedStorage/Assets/Icons
-- les 7 icônes UI_Icon_Zone1 à UI_Icon_Zone7 publiées par publier_icones_zones_2026-12-16.ps1 (une par zone : supérette,
-- drapeau pirate, chalet de Noël, volcan, station spatiale, temple grec, torii). Lues par le bandeau NEXT ZONE (UI-018) et,
-- quand le code de Cantin suivra L-931, par l'en-tête de zone de l'Index (ZoneHeader.ZoneIcon.Icon).
--
-- MODÈLE, AUX ID VIDES. publier_icones_zones_2026-12-16.ps1 en écrit une copie aux ID remplis :
--   StealAShop-Art/Icons/Zones_2026-12-16/poser_icones_zones_2026-12-16.luau  <- c'est elle qu'on lance.
-- En Edit (barre de commande), dans le DEV ou le LAB seulement. DRY_RUN = true : rien ne change ; puis DRY_RUN = false.
-- Un Decal du même nom, où qu'il soit sous Assets, reçoit la nouvelle image (Texture), son ancienne image est gardée dans
-- l'attribut TextureAvant ; un nom absent est créé dans Assets/Icons. Aucun script créé, rien renommé ni supprimé.
-- Ce sont des ID de Decal : l'image est la Texture du Decal (InsertService:LoadAsset).
local DRY_RUN = true
local PLACES = { [131580149465482] = "DEV", [97573431489081] = "LAB" }
local DECALS = { -- ID des Decals publiés au nom du groupe (écrits par le .ps1) ; 0 = pas encore publié, sauté
	UI_Icon_Zone1 = 0,
	UI_Icon_Zone2 = 0,
	UI_Icon_Zone3 = 0,
	UI_Icon_Zone4 = 0,
	UI_Icon_Zone5 = 0,
	UI_Icon_Zone6 = 0,
	UI_Icon_Zone7 = 0,
}
local ORDRE = {
	"UI_Icon_Zone1", "UI_Icon_Zone2", "UI_Icon_Zone3", "UI_Icon_Zone4", "UI_Icon_Zone5", "UI_Icon_Zone6", "UI_Icon_Zone7",
}

local lieu = PLACES[game.PlaceId]
if not lieu then
	error("refus : ce n'est ni le DEV ni le LAB (PlaceId " .. tostring(game.PlaceId) .. ")")
end
local InsertService = game:GetService("InsertService")
local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
local dossier = assets and assets:FindFirstChild("Icons")
if not dossier then
	error("ReplicatedStorage/Assets/Icons introuvable : rien n'est fait")
end

local faits, crees, sautes, rates, images = 0, 0, {}, {}, {}
for _, nom in ORDRE do
	local decalId = DECALS[nom]
	if not decalId or decalId == 0 then
		table.insert(sautes, nom)
		continue
	end
	local ok, modele = pcall(function()
		return InsertService:LoadAsset(decalId)
	end)
	local source = ok and modele and modele:FindFirstChildWhichIsA("Decal", true)
	local existant = assets:FindFirstChild(nom, true)
	if not source then
		table.insert(rates, nom .. " (LoadAsset " .. tostring(decalId) .. ")")
	elseif existant and not existant:IsA("Decal") then
		table.insert(rates, nom .. " (un " .. existant.ClassName .. " porte déjà ce nom : non touché)")
	else
		local texture = source.Texture
		images[nom] = "rbxassetid://" .. (string.match(texture, "(%d+)%D*$") or "?")
		if DRY_RUN then
			print(("[essai] %s : %s, image %s"):format(nom, existant and ("mettrait à jour " .. existant:GetFullName()) or "créerait dans Assets/Icons", texture))
		else
			local cible = existant
			if not cible then
				cible = Instance.new("Decal")
				cible.Name = nom
				cible.Parent = dossier
				crees += 1
			elseif cible:GetAttribute("TextureAvant") == nil then
				cible:SetAttribute("TextureAvant", cible.Texture)
			end
			cible.Texture = texture
		end
		faits += 1
	end
	if ok and modele then -- en cas d'échec, modele est le message d'erreur
		modele:Destroy()
	end
end

print(("Images manquantes 14/12 (%s%s) : %d icône(s) %s, dont %d créée(s) ; sautées (pas d'ID) : %s ; ratées : %s"):format(
	lieu, DRY_RUN and ", ESSAI" or "", faits, DRY_RUN and "vérifiées" or "posées", crees,
	#sautes > 0 and table.concat(sautes, ", ") or "aucune", #rates > 0 and table.concat(rates, ", ") or "aucune"))
-- Les lignes à donner à Cantin : l'ID d'image (Texture) de chaque icône, pour les champs Icon qui veulent un rbxassetid.
for _, nom in ORDRE do
	if images[nom] then
		print(("%s : %s"):format(nom, images[nom]))
	end
end

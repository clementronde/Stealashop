--!nocheck
-- ICO-001 (audit AUD-001) : pose les 18 icônes manquantes dans ReplicatedStorage/Assets, aux noms que lit le code
-- (Config/Monetization, champ Icon ; Config/Rewards, Texts.Icons). Les deux tuiles de l'arbre (ICON_SKILL_*) sont rangées
-- aussi dans Assets/Icons, et leur image (rbxassetid) est affichée à la fin pour Config/SkillTree (Icon de BoxLuck et
-- d'OfflineTime : 2 lignes pour Cantin, L-849).
-- Billets v2 (13/12) : UI_Icon_GP_x2Cash et UI_Icon_DP_Cash_1 à _6 existent déjà dans Assets/Icons (posés le 26/11, journal
-- de Studio) : ils reçoivent la nouvelle image ; leur TextureAvant, déjà posé le 26/11, garde l'image d'avant le 26/11 (les
-- Decals du 26/11 restent dans docs/claude/gamepasses/icones/offres_2026-11-26/icones_offres_ids.csv).
-- Page du cadeau (UI-015 v10) : UI_HowTo_Like, UI_HowTo_Favorite, UI_HowTo_JoinGroup sont créés dans Assets/Icons, où
-- tools/clement/ui013_cadeau_groupe.luau les lit.
-- Pastilles d'événements (13/12, L-866 point 6) : UI_Icon_Event_Speed, UI_Icon_Event_WeakGlass, UI_Icon_Event_Trucks et
-- UI_Icon_Event_ItemRain (PNG dans StealAShop-Art/Icons/Pastilles_2026-12-13) sont créés dans Assets/Icons ; leur image
-- (rbxassetid) est affichée à la fin pour le champ Icon de Config/AdminAbuse (boosts) et de Config/LiveEvents.Pills
-- (formats) : les lignes à donner à Cantin.
--
-- MODÈLE, AUX ID VIDES. tools/clement/publier_icones_manquantes.ps1 en écrit une copie aux ID remplis, à côté des PNG :
--   StealAShop-Art/Icons/Manquantes_2026-12-13/poser_icones_manquantes.luau  <- c'est elle qu'on lance.
-- En Edit (barre de commande), dans le DEV ou le LAB seulement (refus ailleurs). DRY_RUN = true : rien ne change, le
-- script dit ce qu'il ferait ; ensuite DRY_RUN = false.
-- Un Decal du même nom, où qu'il soit sous Assets, reçoit la nouvelle image (Texture) : jamais renommé, déplacé ni
-- supprimé ; son ancienne image est gardée dans l'attribut TextureAvant (une seule fois). Un nom absent est créé dans
-- Assets/Icons. Ne crée aucun script. Une ligne à 0 n'est pas encore publiée : elle est sautée.
local DRY_RUN = true
local PLACES = { [131580149465482] = "DEV", [97573431489081] = "LAB" }
local DECALS = { -- ID des Decals publiés au nom du groupe (écrits par publier_icones_manquantes.ps1)
	UI_Icon_GP_x4Training = 0,
	UI_Icon_GP_x8Training = 0,
	UI_Icon_GP_x16Training = 0,
	UI_Icon_GP_x32Training = 0,
	UI_Icon_GP_x64Training = 0,
	UI_Icon_GP_x4Cash = 0,
	UI_Icon_GP_x8Cash = 0,
	UI_Icon_GP_x16Cash = 0,
	UI_Icon_DP_Speed_1 = 0,
	UI_Icon_DP_Speed_2 = 0,
	UI_Icon_DP_Speed_3 = 0,
	UI_Icon_DP_Speed_4 = 0,
	UI_Icon_DP_Speed_5 = 0,
	UI_Icon_Reward_Box = 0,
	UI_Icon_Reward_Cash = 0,
	UI_Icon_Reward_Boost = 0,
	ICON_SKILL_BoxLuck = 0,
	ICON_SKILL_OfflineTime = 0,
	OBJ3D_Z5_SoucoupeVolante = 0, -- 13/12 : objet de 1 h des récompenses, en 3D sans contour (UI-015 v9)
	OBJ3D_Z3_RenneDore = 0, -- 13/12 : objet du cadeau du groupe, en 3D sans contour (UI-013, L-860)
	UI_Icon_GP_x2Cash = 0, -- 13/12 : billets v2 (Decal existant, mis à jour)
	UI_Icon_DP_Cash_1 = 0,
	UI_Icon_DP_Cash_2 = 0,
	UI_Icon_DP_Cash_3 = 0,
	UI_Icon_DP_Cash_4 = 0,
	UI_Icon_DP_Cash_5 = 0,
	UI_Icon_DP_Cash_6 = 0,
	UI_HowTo_Like = 0, -- 13/12 : dessins de la page du cadeau (UI-015 v10), lus par ui013_cadeau_groupe.luau
	UI_HowTo_Favorite = 0,
	UI_HowTo_JoinGroup = 0,
	UI_Icon_Gift = 0, -- 13/12 : icône du cadeau, onglet Free Gift et bouton CLAIM (lue par ui013_cadeau_groupe.luau)
	UI_Icon_Event_Speed = 0, -- 13/12 : pastilles d'événements (L-866), champ Icon de Config/AdminAbuse et de LiveEvents.Pills
	UI_Icon_Event_WeakGlass = 0,
	UI_Icon_Event_Trucks = 0,
	UI_Icon_Event_ItemRain = 0,
}
local ORDRE = {
	"UI_Icon_GP_x4Training", "UI_Icon_GP_x8Training", "UI_Icon_GP_x16Training", "UI_Icon_GP_x32Training",
	"UI_Icon_GP_x64Training", "UI_Icon_GP_x4Cash", "UI_Icon_GP_x8Cash", "UI_Icon_GP_x16Cash",
	"UI_Icon_DP_Speed_1", "UI_Icon_DP_Speed_2", "UI_Icon_DP_Speed_3", "UI_Icon_DP_Speed_4", "UI_Icon_DP_Speed_5",
	"UI_Icon_Reward_Box", "UI_Icon_Reward_Cash", "UI_Icon_Reward_Boost", "ICON_SKILL_BoxLuck", "ICON_SKILL_OfflineTime",
	"OBJ3D_Z5_SoucoupeVolante", "OBJ3D_Z3_RenneDore",
	"UI_Icon_GP_x2Cash", "UI_Icon_DP_Cash_1", "UI_Icon_DP_Cash_2", "UI_Icon_DP_Cash_3", "UI_Icon_DP_Cash_4",
	"UI_Icon_DP_Cash_5", "UI_Icon_DP_Cash_6", "UI_HowTo_Like", "UI_HowTo_Favorite", "UI_HowTo_JoinGroup",
	"UI_Icon_Gift", "UI_Icon_Event_Speed", "UI_Icon_Event_WeakGlass", "UI_Icon_Event_Trucks", "UI_Icon_Event_ItemRain",
}
local TUILES = { ICON_SKILL_BoxLuck = "BoxLuck", ICON_SKILL_OfflineTime = "OfflineTime" }
local PASTILLES = { -- où le code lit chaque image (champ Icon ; il remplace le Glyph, l'émoji d'attente)
	UI_Icon_Event_Speed = { "Config/AdminAbuse, boost Speed", "Config/LiveEvents.Pills, TrainingWeekend" },
	UI_Icon_Event_WeakGlass = { "Config/AdminAbuse, boost Glass", "Config/LiveEvents.Pills, SaleNight" },
	UI_Icon_Event_Trucks = { "Config/AdminAbuse, boost Trucks" },
	UI_Icon_Event_ItemRain = { "Config/LiveEvents.Pills, ItemRain" },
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

local faits, crees, sautes, rates, tuiles, pastilles = 0, 0, {}, {}, {}, {}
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
		if TUILES[nom] then
			tuiles[TUILES[nom]] = "rbxassetid://" .. (string.match(texture, "(%d+)%D*$") or "?")
		end
		if PASTILLES[nom] then
			pastilles[nom] = "rbxassetid://" .. (string.match(texture, "(%d+)%D*$") or "?")
		end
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

print(("ICO-001 (%s%s) : %d icône(s) %s, dont %d créée(s) ; sautées (pas d'ID) : %s ; ratées : %s"):format(
	lieu, DRY_RUN and ", ESSAI" or "", faits, DRY_RUN and "vérifiées" or "posées", crees,
	#sautes > 0 and table.concat(sautes, ", ") or "aucune", #rates > 0 and table.concat(rates, ", ") or "aucune"))
for _, cle in { "BoxLuck", "OfflineTime" } do
	if tuiles[cle] then
		print(("Config/SkillTree, %s : Icon = \"%s\"  (à donner à Cantin, L-849)"):format(cle, tuiles[cle]))
	end
end
for _, nom in { "UI_Icon_Event_Speed", "UI_Icon_Event_WeakGlass", "UI_Icon_Event_Trucks", "UI_Icon_Event_ItemRain" } do
	if pastilles[nom] then
		for _, champ in PASTILLES[nom] do
			print(("%s : Icon = \"%s\"  (%s ; à donner à Cantin, L-866)"):format(champ, pastilles[nom], nom))
		end
	end
end

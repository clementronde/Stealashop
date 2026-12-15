--!nocheck
-- L-910 point 5 (15/12) : icône de l'amélioration du tapis dans le bandeau Unlocked (UI_NextPurchase).
-- Le code (UnlockBannerController) ne cherche aucun Decal pour le tapis : il montre l'image que Clément laisse dans
-- l'ImageLabel du bandeau (Banner > IconTile > Icon, sinon Banner > Icon ; chaque nom cherché dans les descendants, comme
-- Contract/Find.path), lue quand l'écran est branché ; pour une arme ou un trail, il la remplace par leur icône.
-- Ce script :
--   1. crée ou met à jour le Decal UI_Icon_Upgrade_Treadmill dans ReplicatedStorage/Assets/Icons (image publiée au nom
--      du groupe par tools/clement/publier_icone_tapis_unlocked.ps1) ;
--   2. pose son image (ID d'image lu par LoadAsset, jamais l'ID du Decal) dans cette ImageLabel, dans StarterGui, pour
--      UI_NextPurchase et UI_NextPurchase_F2R s'ils existent ; l'ancienne image est gardée dans l'attribut ImageAvant.
-- Écran F2R : son Banner.Icon est la tuile (un Frame) et l'image s'appelle IconImage, que le code ne lit pas. Avec
-- RENOMMER_F2R = true (seulement avec l'accord de Clément), la tuile devient IconTile et IconImage devient Icon
-- (= Banner.IconTile.Icon, ce que le code lit en premier) ; sinon le script le signale et ne touche pas à cet écran.
--
-- MODÈLE, À L'ID VIDE. Le script PowerShell en écrit une copie à l'ID rempli, à côté des PNG :
--   docs/claude/produits-robux/icones_15-12/poser_icone_tapis_unlocked.luau  <- c'est elle qu'on lance.
-- En Edit (barre de commande), dans le DEV ou le LAB seulement (refus ailleurs). DRY_RUN = true : rien ne change, le
-- script dit ce qu'il ferait ; ensuite DRY_RUN = false, puis save_place et une ligne dans docs/claude/journal-studio.md.
-- Rien n'est supprimé ; aucun script créé.
local DRY_RUN = true
local RENOMMER_F2R = false
local NOM = "UI_Icon_Upgrade_Treadmill"
local DECAL_ID = 0 -- Decal publié au nom du groupe (écrit par publier_icone_tapis_unlocked.ps1)
local ECRANS = { "UI_NextPurchase", "UI_NextPurchase_F2R" }
local PLACES = { [131580149465482] = "DEV", [97573431489081] = "LAB" }

local lieu = PLACES[game.PlaceId]
if not lieu then
	error("refus : ce n'est ni le DEV ni le LAB (PlaceId " .. tostring(game.PlaceId) .. ")")
end
if DECAL_ID == 0 then
	error("DECAL_ID vide : lancer d'abord publier_icone_tapis_unlocked.ps1, puis la copie qu'il écrit à côté des PNG")
end
local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
local dossier = assets and assets:FindFirstChild("Icons")
if not dossier then
	error("ReplicatedStorage/Assets/Icons introuvable : rien n'est fait")
end

-- 1. L'image du Decal publié
local ok, modele = pcall(function()
	return game:GetService("InsertService"):LoadAsset(DECAL_ID)
end)
local source = ok and modele and modele:FindFirstChildWhichIsA("Decal", true)
local texture = source and source.Texture
if ok and modele then -- en cas d'échec, modele est le message d'erreur
	modele:Destroy()
end
if not texture or texture == "" then
	error("LoadAsset " .. tostring(DECAL_ID) .. " : aucun Decal (" .. tostring(modele) .. ")")
end
local existant = assets:FindFirstChild(NOM, true)
if existant and not existant:IsA("Decal") then
	error("un " .. existant.ClassName .. " porte déjà le nom " .. NOM .. " : rien n'est touché")
end

-- 2. L'ImageLabel que le code lit, écran par écran
local starter = game:GetService("StarterGui")
local cibles = {}
for _, nomEcran in ECRANS do
	local gui = starter:FindFirstChild(nomEcran)
	local banner = gui and gui:FindFirstChild("Banner", true)
	if not gui then
		print(("%s : absent de StarterGui, rien à faire"):format(nomEcran))
	elseif not banner then
		print(("%s : pas de Banner, rien n'est touché"):format(nomEcran))
	else
		local tuile = banner:FindFirstChild("IconTile", true)
		local icon = (tuile and tuile:FindFirstChild("Icon", true)) or banner:FindFirstChild("Icon", true)
		local interne = icon and icon:FindFirstChild("IconImage", true)
		if icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) then
			table.insert(cibles, { ecran = nomEcran, image = icon })
		elseif icon and interne and interne:IsA("ImageLabel") and RENOMMER_F2R then
			table.insert(cibles, { ecran = nomEcran, image = interne, tuile = icon })
		elseif icon and interne and interne:IsA("ImageLabel") then
			print(("%s : Banner.Icon est un %s (la tuile) et l'image s'appelle IconImage : le code ne la lit pas. "
				.. "RENOMMER_F2R = true (accord de Clément) en fait Banner.IconTile.Icon ; écran pas touché."):format(
				nomEcran,
				icon.ClassName
			))
		else
			print(("%s : aucune ImageLabel Icon dans Banner, rien n'est touché"):format(nomEcran))
		end
	end
end

if DRY_RUN then
	print(("[essai] tapis Unlocked (%s) : %s, image %s"):format(lieu,
		existant and ("mettrait à jour " .. existant:GetFullName()) or "créerait Assets/Icons/" .. NOM, texture))
	for _, c in cibles do
		print(("[essai] %s : %s%s -> %s (avant : %q)"):format(c.ecran,
			c.tuile and ("renommerait " .. c.tuile.Name .. " en IconTile et IconImage en Icon, puis ") or "",
			c.image:GetFullName(), texture, c.image.Image))
	end
	return
end

local decal = existant
if not decal then
	decal = Instance.new("Decal")
	decal.Name = NOM
	decal.Parent = dossier
elseif decal:GetAttribute("TextureAvant") == nil then
	decal:SetAttribute("TextureAvant", decal.Texture)
end
decal.Texture = texture
for _, c in cibles do
	if c.tuile then
		c.tuile.Name = "IconTile"
		c.image.Name = "Icon"
	end
	if c.image:GetAttribute("ImageAvant") == nil then
		c.image:SetAttribute("ImageAvant", c.image.Image)
	end
	c.image.Image = texture
	print(("%s : %s = %s"):format(c.ecran, c.image:GetFullName(), texture))
end
print(("Tapis Unlocked (%s) : Decal %s %s, %d écran(s). Pense à save_place et au journal de Studio."):format(lieu,
	decal:GetFullName(), existant and "mis à jour" or "créé", #cibles))

--!nocheck
-- Tuto, flèche au sol B (choix de Clément du 10/12 : gros chevrons jaunes détourés, sans ruban).
-- Change SEULEMENT deux propriétés du Beam ReplicatedStorage/Assets/FX/FX_Tutorial_Arrow :
--   Texture = l'image du Decal publié (DECAL_ID, écrit par publier_fleche_tuto_b.ps1) ;
--   Color   = blanc (l'image porte ses couleurs : or #FFD91C, contour #040435).
-- Rien d'autre ne bouge (largeurs, transparence, LightEmission, TextureLength, TextureSpeed, FaceCamera…) : le script
-- le vérifie et s'arrête sinon. Les anciennes valeurs sont gardées en attributs AvantTexture et AvantColor, posés
-- une seule fois (un second passage ne les écrase pas).
-- À lancer en Edit (barre de commande ou execute_luau), dans le DEV ou le LAB. Ne crée aucun script.
--   DRY_RUN = true  : dit ce qui changerait, ne change rien (par défaut).
--   ROLLBACK = true : remet Texture et Color d'origine depuis les attributs, puis efface les attributs.
local DRY_RUN = true
local ROLLBACK = false
local DECAL_ID = 71395170386812 -- écrit par publier_fleche_tuto_b.ps1

local PLACES = { [131580149465482] = "DEV", [97573431489081] = "LAB" }
local lieu = PLACES[game.PlaceId]
if not lieu then error("refus : ni le DEV ni le LAB (PlaceId " .. game.PlaceId .. ")") end

local fx = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
fx = fx and fx:FindFirstChild("FX")
local beam = fx and fx:FindFirstChild("FX_Tutorial_Arrow")
if not (beam and beam:IsA("Beam")) then error("ReplicatedStorage/Assets/FX/FX_Tutorial_Arrow introuvable ou pas un Beam") end

local BLANC = ColorSequence.new(Color3.new(1, 1, 1))
local function texteCouleur(cs)
	local t = {}
	for _, k in cs.Keypoints do
		table.insert(t, string.format("%.2f:%02X%02X%02X", k.Time, k.Value.R * 255 + 0.5, k.Value.G * 255 + 0.5, k.Value.B * 255 + 0.5))
	end
	return table.concat(t, " ")
end

-- photo des autres propriétés, pour vérifier qu'elles ne bougent pas
local AUTRES = { "Attachment0", "Attachment1", "Brightness", "CurveSize0", "CurveSize1", "Enabled", "FaceCamera", "LightEmission",
	"LightInfluence", "Segments", "TextureLength", "TextureMode", "TextureSpeed", "Transparency", "Width0", "Width1", "ZOffset", "Name", "Parent" }
local function photo()
	local p = {}
	for _, n in AUTRES do p[n] = tostring(beam[n]) end
	return p
end
local avantPhoto = photo()

local log = { "[" .. lieu .. "] FX_Tutorial_Arrow" .. (DRY_RUN and " (DRY_RUN, rien n'est changé)" or "") }
table.insert(log, "  actuel : Texture = " .. beam.Texture .. " ; Color = " .. texteCouleur(beam.Color))

if ROLLBACK then
	local t, c = beam:GetAttribute("AvantTexture"), beam:GetAttribute("AvantColor")
	if t == nil or c == nil then error("ROLLBACK : attributs AvantTexture / AvantColor absents, rien à remettre") end
	table.insert(log, "  ROLLBACK -> Texture = " .. t .. " ; Color = " .. texteCouleur(c))
	if not DRY_RUN then
		beam.Texture = t
		beam.Color = c
		beam:SetAttribute("AvantTexture", nil)
		beam:SetAttribute("AvantColor", nil)
	end
else
	if DECAL_ID == 0 then error("DECAL_ID vaut 0 : lancer d'abord publier_fleche_tuto_b.ps1 (Clément), qui écrit l'ID ici") end
	local ok, m = pcall(function() return game:GetService("InsertService"):LoadAsset(DECAL_ID) end)
	local decal = ok and m and m:FindFirstChildWhichIsA("Decal", true)
	if not decal then error("LoadAsset a échoué pour le Decal " .. DECAL_ID .. " : " .. tostring(m)) end
	local image = decal.Texture
	m:Destroy()
	if beam.Texture == image and beam.Color == BLANC then
		table.insert(log, "  déjà posé (Texture = " .. image .. ", Color blanc) : rien à faire")
	else
		table.insert(log, "  nouveau : Texture = " .. image .. " ; Color = blanc")
		if beam:GetAttribute("AvantTexture") == nil then
			table.insert(log, "  sauvegarde : AvantTexture = " .. beam.Texture .. " ; AvantColor = l'ancien dégradé")
			if not DRY_RUN then
				beam:SetAttribute("AvantTexture", beam.Texture)
				beam:SetAttribute("AvantColor", beam.Color)
			end
		else
			table.insert(log, "  sauvegarde déjà présente (AvantTexture = " .. beam:GetAttribute("AvantTexture") .. ") : gardée")
		end
		if not DRY_RUN then
			beam.Texture = image
			beam.Color = BLANC
		end
	end
end

-- vérification : seules Texture et Color ont pu changer
local apres = photo()
for _, n in AUTRES do
	if apres[n] ~= avantPhoto[n] then error("ARRÊT : " .. n .. " a changé (" .. avantPhoto[n] .. " -> " .. apres[n] .. ")") end
end
table.insert(log, "  vérifié : aucune autre propriété n'a changé")
print(table.concat(log, "\n"))
return table.concat(log, "\n")

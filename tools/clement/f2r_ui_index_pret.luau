--!nonstrict
-- f2r_ui_index.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 1239:4550 « UI_Index » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_Index_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_Index_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_Index, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   646697a2 : SpeedIcon 256x256 -> data/images/646697a2.png
--   cc407469 : PrizeLock 256x256 -> data/images/cc407469.png
--   d9e63e42 : Icon 60x60 -> data/images/d9e63e42.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   214bdeef = rbxassetid://113386846132929 : Weld Surface (losanges en tuile des boutons) (PNG exporté de Figma (data/images/214bdeef.png) ; à publier ou à remplacer par Quilt si Clément confirme que c'est la même texture)
--   3f94caf2 = rbxassetid://3014551673 : Studs (motif de la plaque du bandeau) (image déjà dans le DEV (BB_Rarest.Plaque.Studs), non republiée)
--   48d6dcc4 = rbxassetid://113386846132929 : Quilt (motif de CLAIM et de la croix) (Decal 75195276960665 -> Texture (lot 19))
--   65a29eb3 = rbxassetid://126825560930900 : ICON_Z2_BateauPirate (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_BateauPirate (DEV, lu le 15/12))
--   6798aa54 = rbxassetid://105184095154255 : icône d'argent du solde (BalanceBox.CashIcon, UI_Upgrades) (Texture du Decal UI_Icon_Reward_Cash (Decal 122984746669099, lu par LoadAsset le 14/12) : 105184095154255 charge dans un ImageLabel ; l'ID du Decal ne charge pas)
--   799494ab = rbxassetid://86335180426773 : Rays (rayons) (Decal 138431340184143 -> Texture (lot 19))
--   8a4b0198 = rbxassetid://76202664011512 : icône d'onglet Free Gift (DEV Tabs.GiftTab.TabIcon ; ui013_cadeau_groupe.luau)
--   c3e3b602 = rbxassetid://90733951567919 : Index : livre bleu (BookIcon de la barre UNLOCKED / CLAIM ALL) (Image déjà dans le DEV : BookIcon de UI_Index_v3 (tools/clement/index_v3.luau, rbxassetid 90733951567919), même livre que la maquette ; à vérifier au premier Play)
--   icz2bale = rbxassetid://85099185807942 : ICON_Z2_BateauEnBouteille (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_BateauEnBouteille (DEV, lu le 15/12))
--   icz2bate = rbxassetid://126825560930900 : ICON_Z2_BateauPirate (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_BateauPirate (DEV, lu le 15/12))
--   icz2bole = rbxassetid://123921045350587 : ICON_Z2_Boussole (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_Boussole (DEV, lu le 15/12))
--   icz2caor = rbxassetid://87813166969130 : ICON_Z2_CarteAuTresor (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_CarteAuTresor (DEV, lu le 15/12))
--   icz2chte = rbxassetid://131025286987194 : ICON_Z2_ChapeauDePirate (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_ChapeauDePirate (DEV, lu le 15/12))
--   icz2coit = rbxassetid://124536870558881 : ICON_Z2_CoeurMaudit (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_CoeurMaudit (DEV, lu le 15/12))
--   icz2kren = rbxassetid://109439224981393 : ICON_Z2_Kraken (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_Kraken (DEV, lu le 15/12))
--   icz2loue = rbxassetid://129587475854154 : ICON_Z2_LongueVue (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_LongueVue (DEV, lu le 15/12))
--   icz2pete = rbxassetid://82928871236913 : ICON_Z2_PerroquetPirate (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_PerroquetPirate (DEV, lu le 15/12))
--   icz2sare = rbxassetid://130192420926425 : ICON_Z2_SabreDeCorsaire (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_SabreDeCorsaire (DEV, lu le 15/12))
--   icz2toum = rbxassetid://98681061457555 : ICON_Z2_TonneauDeRhum (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_TonneauDeRhum (DEV, lu le 15/12))
--
local DRY_RUN = true
-- Capture d'une vue (facultatif) : POSE = { Tab = "AbuseTab", Sections = { "AdminAbuseSection" } } ; nil = état par défaut de la maquette.
local POSE: { Tab: string, Sections: { string }? }? = nil

local SCREEN = "UI_Index_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_Index"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui_index.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui_index.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["214bdeef"] = "rbxassetid://113386846132929", -- Rectangle 3
	["3f94caf2"] = "rbxassetid://3014551673", -- Studs (caché dans la maquette)
	["48d6dcc4"] = "rbxassetid://113386846132929", -- Quilt
	["65a29eb3"] = "rbxassetid://126825560930900", -- ZoneIcon
	["6798aa54"] = "rbxassetid://105184095154255", -- CashIcon, Icon
	["799494ab"] = "rbxassetid://86335180426773", -- Rays
	["8a4b0198"] = "rbxassetid://76202664011512", -- PrizeGift
	["c3e3b602"] = "rbxassetid://90733951567919", -- BookIcon
	["icz2bale"] = "rbxassetid://85099185807942", -- Silhouette
	["icz2bate"] = "rbxassetid://126825560930900", -- Silhouette
	["icz2bole"] = "rbxassetid://123921045350587", -- Icon
	["icz2caor"] = "rbxassetid://87813166969130", -- Icon
	["icz2chte"] = "rbxassetid://131025286987194", -- Icon, Silhouette
	["icz2coit"] = "rbxassetid://124536870558881", -- Silhouette
	["icz2kren"] = "rbxassetid://109439224981393", -- Silhouette
	["icz2loue"] = "rbxassetid://129587475854154", -- Icon
	["icz2pete"] = "rbxassetid://82928871236913", -- Silhouette
	["icz2sare"] = "rbxassetid://130192420926425", -- Silhouette
	["icz2toum"] = "rbxassetid://98681061457555", -- Silhouette
}
local DECALS = {
	["646697a2"] = "106643733560158", -- SpeedIcon
	["cc407469"] = "106090757235680", -- PrizeLock
	["d9e63e42"] = "100854042240370", -- Icon
}

-- Decal -> Image (AVANT la construction de SPEC, qui lit IMG) : la Texture du Decal publié (lecture seule : le modèle chargé est détruit aussitôt).
for key, decalId in DECALS do
	if decalId ~= "" then
		local ok, model = pcall(function()
			return InsertService:LoadAsset(tonumber(decalId) :: number)
		end)
		local texture = nil
		if ok and model then
			local decal = model:FindFirstChildWhichIsA("Decal", true)
			texture = decal and decal.Texture
			model:Destroy()
		end
		if texture and texture ~= "" then
			IMG[key] = texture
			print(`[F2R] {key} : Decal {decalId} -> image {texture} (à noter dans images_daily.json, champ id)`)
		else
			warn(`[F2R] {key} : LoadAsset({decalId}) n'a pas rendu de Decal avec une Texture ; image laissée vide.`)
		end
	end
end

local SPEC = {
	{n="Root",c="Frame",a={F2R="R1"},p={Position=UDim2.new(0.5,0,0.465,0),Size=UDim2.new(0.75,0,0.8,0),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=1},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=2.14297,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}},
		{c="UISizeConstraint",p={MaxSize=Vector2.new(1250,583.3)}},
		{n="Tabs",c="Frame",a={F2R="1239:4907"},p={Position=UDim2.new(0,0,0.165691,0),Size=UDim2.new(0.104696,0,0.330131,0),ZIndex=1},k={
			{n="WorldTab",c="TextButton",a={F2R="1239:4908"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.456311,0),ZIndex=1},k={
				{n="Relief",c="Frame",a={F2R="A:1"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1239:4909"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.999936,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.0549,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05192,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1239:4910"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadcff"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1239:4911"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.34,0,0.570743,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}}
					}},
					{n="Rim",c="Frame",a={F2R="1239:4910r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a4d7fe")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fefeff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1239:4909"},p={Position=UDim2.new(0,0,0.112702,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1239:4910"},p={Position=UDim2.new(0,0,0.112702,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1239:4911"},p={Position=UDim2.new(0,0,0.112702,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.34,0,0.570743,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}}
					}},
					{n="InnerTop",c="Frame",a={F2R="1239:4912"},p={Position=UDim2.new(0,0,0.112702,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="1239:4913"},p={Position=UDim2.new(0,0,0.112702,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1239:4910r"},p={Position=UDim2.new(0,0,0.112702,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=6},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.085714,0,0.406985,0),Size=UDim2.new(0.828571,0,0.349733,0),ZIndex=3,Text="WORLD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1239:4914"},p={Position=UDim2.new(0.085714,0,0.381453,0),Size=UDim2.new(0.828571,0,0.349733,0),ZIndex=4,Text="WORLD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Alert",c="Frame",a={F2R="WoTAb"},p={Position=UDim2.new(0.828571,0,-0.148936,0),Size=UDim2.new(0.228571,0,0.340426,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a6a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e01b1b"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.09375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="AlertLabel",c="TextLabel",a={F2R="WoTAl2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1.013756,0),ZIndex=1,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0762,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="LimitedTab",c="TextButton",a={F2R="1239:4915"},p={Position=UDim2.new(0,0,0.543689,0),Size=UDim2.new(1,0,0.456311,0),ZIndex=2},k={
				{n="Relief",c="Frame",a={F2R="A:5"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1239:4916"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#d09f16"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05489,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05191,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1239:4917"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd91c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fff1a9"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1239:4918"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.34,0,0.570743,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}}
					}},
					{n="Rim",c="Frame",a={F2R="1239:4917r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffed94")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fff8d7"))}),Rotation=90}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:6"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1239:4916"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#d09f16"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1239:4917"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#d1b217")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d1c68b"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1239:4918"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.34,0,0.570743,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1239_49153"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1239_49154"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1239:4917r"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=6},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818775")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b6b8"))}),Rotation=90}}}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.085714,0,0.294283,0),Size=UDim2.new(0.828571,0,0.349733,0),ZIndex=3,Text="LIMITED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1239:4919"},p={Position=UDim2.new(0.085714,0,0.268751,0),Size=UDim2.new(0.828571,0,0.349733,0),ZIndex=4,Text="LIMITED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Alert",c="Frame",a={F2R="LiTAb"},p={Position=UDim2.new(0.828571,0,-0.148936,0),Size=UDim2.new(0.228571,0,0.340426,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a6a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e01b1b"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.09375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="AlertLabel",c="TextLabel",a={F2R="LiTAl2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1.013756,0),ZIndex=1,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0762,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}}
		}},
		{n="F2R_Shadow_Window",c="Frame",a={F2R=""},p={Position=UDim2.new(0.109183,0,0.036209,0),Size=UDim2.new(0.876458,0,0.976612,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.4}},
		{n="Window",c="Frame",a={F2R="1239:4561"},p={Position=UDim2.new(0.109183,0,0.023388,0),Size=UDim2.new(0.876458,0,0.976612,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=0.00985,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="InnerLine",c="Frame",a={F2R="1239:4562"},p={Position=UDim2.new(0.008532,0,0.01641,0),Size=UDim2.new(0.982935,0,0.967181,0),ZIndex=1},k={
				{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.00407,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="F2R_Shadow_Header",c="Frame",a={F2R=""},p={Position=UDim2.new(-0.016382,0,-0.013433,0),Size=UDim2.new(1.032765,0,0.159252,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0577,0)}}
			}},
			{n="Header",c="Frame",a={F2R="1239:4742"},p={Position=UDim2.new(-0.016382,0,-0.023948,0),Size=UDim2.new(1.032765,0,0.159252,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0577,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5cc8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1e86e0"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.04717,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.004626,0,0,0),Size=UDim2.new(0.990747,0,0.047173,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.65}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.004626,0,0.943389,0),Size=UDim2.new(0.990747,0,0.056611,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.78}},
				{n="HeaderFill",c="Frame",a={F2R="1239:4743"},p={Position=UDim2.new(0,0,0.424573,0),Size=UDim2.new(0.892194,0,0.424532,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f059ac")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0388f"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06665,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Studs",c="ImageLabel",a={F2R="1239:4744"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.892194,0,0.849064,0),Visible=false,ZIndex=4,Image=(IMG["3f94caf2"] or ""),ImageTransparency=0.6,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.044078,0,1.15534,0)}},
				{n="Gloss",c="Frame",a={F2R="1239:4745"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.892194,0,0.849064,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.0007,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.4401,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.51,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.53,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5599,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.7097,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.8295,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9993,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=2.32,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.0007,1),NumberSequenceKeypoint.new(0.4401,1),NumberSequenceKeypoint.new(0.51,0.78),NumberSequenceKeypoint.new(0.53,1),NumberSequenceKeypoint.new(0.5599,0.82),NumberSequenceKeypoint.new(0.7097,1),NumberSequenceKeypoint.new(0.8295,0.86),NumberSequenceKeypoint.new(0.9993,1),NumberSequenceKeypoint.new(1,1)})}}
				}},
				{n="HeaderLine",c="Frame",a={F2R="1239:4746"},p={Position=UDim2.new(0,0,0.811454,0),Size=UDim2.new(0.892194,0,0.037734,0),Visible=false,ZIndex=6,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.038577,0,0.335174,0),Size=UDim2.new(0.194977,0,0.556426,0),ZIndex=7,Text="INDEX",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#1b1b24"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.014},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0.39831,0),PaddingTop=UDim.new(0.03044,0),PaddingBottom=UDim.new(0.03044,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1239:4747"},p={Position=UDim2.new(0.038577,0,0.302201,0),Size=UDim2.new(0.194977,0,0.556426,0),ZIndex=8,Text="INDEX",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.014},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0.39831,0),PaddingTop=UDim.new(0.03044,0),PaddingBottom=UDim.new(0.03044,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e3e9f2"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="CloseButton",c="TextButton",a={F2R="1239:4751"},p={Position=UDim2.new(0.945051,0,-0.001641,0),Size=UDim2.new(0.059621,0,0.114664,0),ZIndex=4},k={
				{n="Lip",c="Frame",a={F2R="1239:4752"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06483,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Face",c="Frame",a={F2R="1239:4753"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874979,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
					{n="Quilt",c="ImageLabel",a={F2R="1239:4754"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.905604,0,1.035002,0)}},
					{n="Rim",c="Frame",a={F2R="1239:4755"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Shade",c="Frame",a={F2R="1239:4756"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}}
				}},
				{n="LabelShadow",c="TextLabel",a={F2R="1239:4757"},p={Position=UDim2.new(0.187504,0,0.124993,0),Size=UDim2.new(0.624993,0,0.781241,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.19},k={
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="XLabel",c="TextLabel",a={F2R="1239:4759"},p={Position=UDim2.new(0.187504,0,0.086777,0),Size=UDim2.new(0.624993,0,0.781241,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.19},k={
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Body",c="Frame",a={F2R="1239:4761"},p={Position=UDim2.new(0,0,0.145711,0),Size=UDim2.new(1,0,0.853298,0),ZIndex=5},k={
				{n="Panel",c="Frame",a={F2R="1239:4762"},p={Position=UDim2.new(0.017065,0,0.023077,0),Size=UDim2.new(0.701365,0,0.784615,0),ZIndex=1},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.02941,0)}},
					{n="Zone2Tab",c="TextButton",a={F2R="1239:4763"},p={Position=UDim2.new(0.014599,0,0.029412,0),Size=UDim2.new(0.216545,0,0.95098,0),ZIndex=1},k={
						{n="Relief",c="Frame",a={F2R="A:7"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1},k={
							{n="Rectangle 1",c="Frame",a={F2R="1239:4764"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.999985,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03146,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02742,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1239:4765"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.97268,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03146,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f8375b")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1239:4766"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.97268,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.267416,0,0.126126,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03146,0)}}
							}}
						}},
						{n="Pressed",c="Frame",a={F2R="A:8"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{n="Rectangle 1",c="Frame",a={F2R="1239:4764"},p={Position=UDim2.new(0,0,0.027304,0),Size=UDim2.new(1,0,0.97268,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03146,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02742,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1239:4765"},p={Position=UDim2.new(0,0,0.027304,0),Size=UDim2.new(1,0,0.97268,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03146,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#cb2d4b")),ColorSequenceKeypoint.new(1,Color3.fromHex("#cd6a7d"))}),Rotation=-90}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1239:4766"},p={Position=UDim2.new(0,0,0.027304,0),Size=UDim2.new(1,0,0.97268,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.267416,0,0.126126,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03146,0)}}
							}},
							{n="InnerTop",c="Frame",a={F2R="1239:4767"},p={Position=UDim2.new(0,0,0.027304,0),Size=UDim2.new(1,0,0.97268,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03146,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="1239:4768"},p={Position=UDim2.new(0,0,0.027304,0),Size=UDim2.new(1,0,0.97268,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03146,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="ZoneName",c="TextLabel",a={F2R="1239:4769"},p={Position=UDim2.new(0.044944,0,0.055067,0),Size=UDim2.new(0.910112,0,0.171279,0),ZIndex=3,Text="PIRATE PORT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0867,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ZoneIcon",c="ImageLabel",a={F2R="1239:4770"},p={Position=UDim2.new(0.050562,0,0.305655,0),Size=UDim2.new(0.898876,0,0.412371,0),ZIndex=4,Image=(IMG["65a29eb3"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="ZonePercent",c="TextLabel",a={F2R="1239:4771"},p={Position=UDim2.new(0.044944,0,0.852153,0),Size=UDim2.new(0.910112,0,0.089509,0),ZIndex=5,Text="33%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Cards",c="ScrollingFrame",a={F2R="1239:4774"},p={Position=UDim2.new(0.245742,0,0.029412,0),Size=UDim2.new(0.739659,0,0.823529,0),ClipsDescendants=true,ZIndex=2,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,1.651961,0),ScrollingDirection=Enum.ScrollingDirection.Y},k={
						{c="UIGridLayout",p={CellSize=UDim2.new(0.30921,0,0.23739,0),CellPadding=UDim2.new(0.01645,0,0.01484,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=3}},
						{n="Template",c="TextButton",a={F2R="T1239:4775"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.309211,0,0.237389,0),Visible=false,ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Icon",c="ImageLabel",a={F2R="T1239:4777"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=1,Image=(IMG["icz2chte"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Shine",c="Frame",a={F2R="T1252:4549"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="ItemName",c="TextLabel",a={F2R="T1239:4778"},p={Position=UDim2.new(0.053191,0,0.023228,0),Size=UDim2.new(0.893617,0,0.347293,0),ZIndex=3,Text="Pirate Tricorn",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="T1239:4779"},p={Position=UDim2.new(0.042553,0,0.783205,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=4,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d7dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Silhouette",c="ImageLabel",a={F2R="TST1239:4777"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),Visible=false,ZIndex=5,Image=(IMG["icz2chte"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
							{n="Alert",c="Frame",a={F2R="TAl"},p={Position=UDim2.new(0.808511,0,0.025,0),Size=UDim2.new(0.170213,0,0.2,0),Visible=false,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a6a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e01b1b"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.09375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="AlertLabel",c="TextLabel",a={F2R="TAl2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1.013756,0),ZIndex=1,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
									{c="UITextSizeConstraint",p={MinTextSize=12.734}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0762,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}},
						{n="Preview_1",c="TextButton",a={F2R="1239:4775"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.309211,0,0.237389,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Icon",c="ImageLabel",a={F2R="1239:4777"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=1,Image=(IMG["icz2chte"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Shine",c="Frame",a={F2R="1252:4549"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="ItemName",c="TextLabel",a={F2R="1239:4778"},p={Position=UDim2.new(0.053191,0,0.039609,0),Size=UDim2.new(0.893617,0,0.347293,0),ZIndex=3,Text="Pirate Tricorn",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="1239:4779"},p={Position=UDim2.new(0.042553,0,0.777859,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=4,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d7dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}},
						{n="Preview_2",c="TextButton",a={F2R="1239:4780"},p={Position=UDim2.new(0.325658,0,0,0),Size=UDim2.new(0.309211,0,0.237389,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a4a8af")),ColorSequenceKeypoint.new(1,Color3.fromHex("#70757d"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="InnerTop",c="Frame",a={F2R="1239:4782"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="Shine",c="Frame",a={F2R="1252:4550"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="InnerSides",c="Frame",a={F2R="1239:4783"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}},
							{n="Icon",c="ImageLabel",a={F2R="1239:4784"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=4,Image=(IMG["icz2bole"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="ItemName",c="TextLabel",a={F2R="1239:4785"},p={Position=UDim2.new(0.053191,0,0.039609,0),Size=UDim2.new(0.893617,0,0.347293,0),ZIndex=5,Text="Brass Compass",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="1239:4786"},p={Position=UDim2.new(0.042553,0,0.777859,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=6,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d7dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}},
						{n="Preview_3",c="TextButton",a={F2R="1239:4789"},p={Position=UDim2.new(0.651316,0,0,0),Size=UDim2.new(0.309211,0,0.237389,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Icon",c="ImageLabel",a={F2R="1239:4791"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=1,Image=(IMG["icz2caor"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Shine",c="Frame",a={F2R="1252:4551"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="ItemName",c="TextLabel",a={F2R="1239:4792"},p={Position=UDim2.new(0.053191,0,0.039609,0),Size=UDim2.new(0.893617,0,0.347293,0),ZIndex=3,Text="Treasure Map",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="1239:4793"},p={Position=UDim2.new(0.042553,0,0.777859,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=4,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d7dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}},
						{n="Preview_4",c="TextButton",a={F2R="1239:4794"},p={Position=UDim2.new(0,0,0.252226,0),Size=UDim2.new(0.309211,0,0.237389,0),ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Silhouette",c="ImageLabel",a={F2R="1239:4796"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=1,Image=(IMG["icz2toum"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
							{n="Shine",c="Frame",a={F2R="1252:4552"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="ItemName",c="TextLabel",a={F2R="1239:4799"},p={Position=UDim2.new(0.053191,0,0.110052,0),Size=UDim2.new(0.893617,0,0.173647,0),ZIndex=3,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="1239:4800"},p={Position=UDim2.new(0.042553,0,0.777859,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=4,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d7dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}},
						{n="Preview_5",c="TextButton",a={F2R="1239:4801"},p={Position=UDim2.new(0.325658,0,0.252226,0),Size=UDim2.new(0.309211,0,0.237389,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6de9b1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Icon",c="ImageLabel",a={F2R="1239:4803"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=1,Image=(IMG["icz2loue"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Shine",c="Frame",a={F2R="1252:4553"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="ItemName",c="TextLabel",a={F2R="1239:4804"},p={Position=UDim2.new(0.053191,0,0.039609,0),Size=UDim2.new(0.893617,0,0.347293,0),ZIndex=3,Text="Brass Spyglass",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="1239:4805"},p={Position=UDim2.new(0.042553,0,0.777859,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=4,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97efc7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}},
						{n="Preview_6",c="TextButton",a={F2R="1239:4808"},p={Position=UDim2.new(0.651316,0,0.252226,0),Size=UDim2.new(0.309211,0,0.237389,0),ClipsDescendants=true,ZIndex=7,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6de9b1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Silhouette",c="ImageLabel",a={F2R="1239:4810"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=1,Image=(IMG["icz2sare"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
							{n="Shine",c="Frame",a={F2R="1252:4554"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="ItemName",c="TextLabel",a={F2R="1239:4813"},p={Position=UDim2.new(0.053191,0,0.110052,0),Size=UDim2.new(0.893617,0,0.173647,0),ZIndex=3,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="1239:4814"},p={Position=UDim2.new(0.042553,0,0.777859,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=4,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97efc7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}},
						{n="Preview_7",c="TextButton",a={F2R="1239:4815"},p={Position=UDim2.new(0,0,0.504451,0),Size=UDim2.new(0.309211,0,0.237389,0),ClipsDescendants=true,ZIndex=8,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6de9b1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Silhouette",c="ImageLabel",a={F2R="1239:4817"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=1,Image=(IMG["icz2bale"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
							{n="Shine",c="Frame",a={F2R="1252:4555"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="ItemName",c="TextLabel",a={F2R="1239:4820"},p={Position=UDim2.new(0.053191,0,0.110052,0),Size=UDim2.new(0.893617,0,0.173647,0),ZIndex=3,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="1239:4821"},p={Position=UDim2.new(0.042553,0,0.777859,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=4,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97efc7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}},
						{n="Preview_8",c="TextButton",a={F2R="1239:4822"},p={Position=UDim2.new(0.325658,0,0.504451,0),Size=UDim2.new(0.309211,0,0.237389,0),ClipsDescendants=true,ZIndex=9,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6de9b1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Silhouette",c="ImageLabel",a={F2R="1239:4824"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=1,Image=(IMG["icz2pete"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
							{n="Shine",c="Frame",a={F2R="1252:4556"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="ItemName",c="TextLabel",a={F2R="1239:4827"},p={Position=UDim2.new(0.053191,0,0.110052,0),Size=UDim2.new(0.893617,0,0.173647,0),ZIndex=3,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="1239:4828"},p={Position=UDim2.new(0.042553,0,0.777859,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=4,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97efc7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}},
						{n="Preview_9",c="TextButton",a={F2R="1239:4829"},p={Position=UDim2.new(0.651316,0,0.504451,0),Size=UDim2.new(0.309211,0,0.237389,0),ClipsDescendants=true,ZIndex=10,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6db9ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Silhouette",c="ImageLabel",a={F2R="1239:4831"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=1,Image=(IMG["icz2coit"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
							{n="Shine",c="Frame",a={F2R="1252:4557"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="ItemName",c="TextLabel",a={F2R="1239:4834"},p={Position=UDim2.new(0.053191,0,0.110052,0),Size=UDim2.new(0.893617,0,0.173647,0),ZIndex=3,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="1239:4835"},p={Position=UDim2.new(0.042553,0,0.777859,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=4,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97cdff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}},
						{n="Preview_10",c="TextButton",a={F2R="1239:4836"},p={Position=UDim2.new(0,0,0.756677,0),Size=UDim2.new(0.309211,0,0.237389,0),ClipsDescendants=true,ZIndex=11,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6db9ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Silhouette",c="ImageLabel",a={F2R="1239:4838"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=1,Image=(IMG["icz2kren"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
							{n="Shine",c="Frame",a={F2R="1252:4558"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="ItemName",c="TextLabel",a={F2R="1239:4841"},p={Position=UDim2.new(0.053191,0,0.110052,0),Size=UDim2.new(0.893617,0,0.173647,0),ZIndex=3,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="1239:4842"},p={Position=UDim2.new(0.042553,0,0.777859,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=4,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97cdff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}},
						{n="Preview_11",c="TextButton",a={F2R="1239:4843"},p={Position=UDim2.new(0.325658,0,0.756677,0),Size=UDim2.new(0.309211,0,0.237389,0),ClipsDescendants=true,ZIndex=12,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6db9ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Silhouette",c="ImageLabel",a={F2R="1239:4845"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=1,Image=(IMG["icz2bate"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
							{n="Shine",c="Frame",a={F2R="1252:4559"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="ItemName",c="TextLabel",a={F2R="1239:4848"},p={Position=UDim2.new(0.053191,0,0.110052,0),Size=UDim2.new(0.893617,0,0.173647,0),ZIndex=3,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="1239:4849"},p={Position=UDim2.new(0.042553,0,0.777859,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=4,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97cdff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}},
						{n="Preview_12",c="TextButton",a={F2R="1239:4850"},p={Position=UDim2.new(0.651316,0,0.756677,0),Size=UDim2.new(0.309211,0,0.237389,0),ClipsDescendants=true,ZIndex=13,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6db9ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Silhouette",c="ImageLabel",a={F2R="1239:4852"},p={Position=UDim2.new(0.361702,0,0.44375,0),Size=UDim2.new(0.276596,0,0.325,0),ZIndex=1,Image=(IMG["icz2chte"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
							{n="Shine",c="Frame",a={F2R="1252:4560"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
							{n="ItemName",c="TextLabel",a={F2R="1239:4855"},p={Position=UDim2.new(0.053191,0,0.110052,0),Size=UDim2.new(0.893617,0,0.173647,0),ZIndex=3,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0643,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="1239:4856"},p={Position=UDim2.new(0.042553,0,0.777859,0),Size=UDim2.new(0.914894,0,0.198045,0),ZIndex=4,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97cdff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
								{c="UITextSizeConstraint",p={MinTextSize=11,MaxTextSize=12}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="ZoneBar",c="Frame",a={F2R="1239:4857"},p={Position=UDim2.new(0.245742,0,0.872549,0),Size=UDim2.new(0.729927,0,0.107843,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#0b1224"),BackgroundTransparency=0.08},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09091,0)}},
						{n="Fill",c="Frame",a={F2R="1239:4858"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.333333,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a6ff3d")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#a6ff3d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#62d800"))}),Rotation=90}}
						}},
						{n="ZoneCount",c="TextLabel",a={F2R="1239:4859"},p={Position=UDim2.new(0.02,0,0.126422,0),Size=UDim2.new(0.133333,0,0.747156,0),ZIndex=2,Text="4/12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0771,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ZonePrizeText",c="TextLabel",a={F2R="1239:4860"},p={Position=UDim2.new(0.376667,0,0.131362,0),Size=UDim2.new(0.52,0,0.737277,0),ZIndex=3,Text="$4.7K AT 12/12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0846,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="PrizeGift",c="ImageLabel",a={F2R="1239:4861"},p={Position=UDim2.new(0.923333,0,0.045455,0),Size=UDim2.new(0.066667,0,0.909091,0),ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="ScrollTrack",c="Frame",a={F2R="1239:4862"},p={Position=UDim2.new(0.987835,0,0.029412,0),Size=UDim2.new(0.009732,0,0.95098,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#05070d"),BackgroundTransparency=0.1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{n="ScrollThumb",c="Frame",a={F2R="1239:4863"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.501546,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#aadbff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}}
					}}
				}},
				{n="ItemPanel",c="Frame",a={F2R="1239:4864"},p={Position=UDim2.new(0.725256,0,0.023077,0),Size=UDim2.new(0.254266,0,0.615385,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#0a0d18"),BackgroundTransparency=0.15},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.04027,0)}},
					{n="BigIcon",c="Frame",a={F2R="1239:4865"},p={Position=UDim2.new(0.04698,0,0.0375,0),Size=UDim2.new(0.90604,0,0.4,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
						{n="Rays",c="ImageLabel",a={F2R="1239:4866",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.059259,0,-0.515625,0),Size=UDim2.new(1.111111,0,2.03125,0),ZIndex=1,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Crop}},
						{n="Shine",c="Frame",a={F2R="1252:4561"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
						{n="Icon",c="ImageLabel",a={F2R="1239:4867"},p={Position=UDim2.new(0.262963,0,0,0),Size=UDim2.new(0.474074,0,1,0),ZIndex=3,Image=(IMG["d9e63e42"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="ItemName",c="TextLabel",a={F2R="1239:4868"},p={Position=UDim2.new(0.04698,0,0.433008,0),Size=UDim2.new(0.90604,0,0.102734,0),ZIndex=2,Text="Brass Compass",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0714,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="RarityChance",c="TextLabel",a={F2R="1239:4869"},p={Position=UDim2.new(0.04698,0,0.549312,0),Size=UDim2.new(0.90604,0,0.101376,0),ZIndex=3,Text="COMMON 74%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#b0b7c3"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="EarnsLabel",c="TextLabel",a={F2R="1239:4872"},p={Position=UDim2.new(0.187919,0,0.664937,0),Size=UDim2.new(0.322148,0,0.101376,0),ZIndex=4,Text="EARNS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="EarnsValue",c="TextLabel",a={F2R="1239:4873"},p={Position=UDim2.new(0.590604,0,0.664937,0),Size=UDim2.new(0.221477,0,0.101376,0),ZIndex=5,Text="$11/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#8dff4a"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="F2R_Shadow_ClaimedLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.04698,0,0.837456,0),Size=UDim2.new(0.90604,0,0.103838,0),ZIndex=6,Text="CLAIMED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.104,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ClaimedLabel",c="TextLabel",a={F2R="1247:4549"},p={Position=UDim2.new(0.04698,0,0.829331,0),Size=UDim2.new(0.90604,0,0.103838,0),ZIndex=7,Text="CLAIMED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#8dff4a"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.104,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ItemClaimButton",c="TextButton",a={F2R="1239:5588"},p={Position=UDim2.new(0.04698,0,0.7125,0),Size=UDim2.new(0.90604,0,0.275,0),Visible=false,ZIndex=8},k={
						{n="Rectangle 1",c="Frame",a={F2R="1239:5589"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.055,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1239:5590"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06205,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}}
						}},
						{n="Rim",c="Frame",a={F2R="1239:5590r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06205,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03949,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1239:5591"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=4,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.176296,0,0.610256,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06205,0)}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0,0,0.068022,0),Size=UDim2.new(1,0,0.377592,0),ZIndex=5,Text="CLAIM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1066,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1239:5592"},p={Position=UDim2.new(0,0,0.038477,0),Size=UDim2.new(1,0,0.377592,0),ZIndex=6,Text="CLAIM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.1066,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="CashIcon",c="ImageLabel",a={F2R="1239:5593"},p={Position=UDim2.new(0.074074,0,0.465909,0),Size=UDim2.new(0.103704,0,0.318182,0),ZIndex=7,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="RewardCash",c="TextLabel",a={F2R="1239:5595"},p={Position=UDim2.new(0.2,0,0.438211,0),Size=UDim2.new(0.259259,0,0.373578,0),ZIndex=8,Text="$33K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.1029,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1239:5597"},p={Position=UDim2.new(0.481481,0,0.465909,0),Size=UDim2.new(0.103704,0,0.318182,0),ZIndex=9,Image=(IMG["646697a2"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1239:5598"},p={Position=UDim2.new(0.607407,0,0.438211,0),Size=UDim2.new(0.318519,0,0.373578,0),ZIndex=10,Text="+13.3K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.1029,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="NotFoundLabel",c="TextLabel",a={F2R="NF1239:4872"},p={Position=UDim2.new(0,0,0.625,0),Size=UDim2.new(1,0,0.08125,0),Visible=false,ZIndex=9,Text="NOT FOUND YET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="ZonePanel",c="Frame",a={F2R="1239:4885"},p={Position=UDim2.new(0.725256,0,0.65,0),Size=UDim2.new(0.254266,0,0.346154,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#0a0d18"),BackgroundTransparency=0.15},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06667,0)}},
					{n="PrizeIcon",c="Frame",a={F2R="1239:4886"},p={Position=UDim2.new(0.040268,0,0.055556,0),Size=UDim2.new(0.241611,0,0.4,0),ClipsDescendants=true,ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11111,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1239:4887",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.222222,0,-0.222222,0),Size=UDim2.new(1.444444,0,1.444444,0),ZIndex=1,Image=(IMG["799494ab"] or ""),ImageTransparency=0.4,ScaleType=Enum.ScaleType.Crop}},
						{n="Icon",c="ImageLabel",a={F2R="1239:4888"},p={Position=UDim2.new(0.083333,0,0.083333,0),Size=UDim2.new(0.833333,0,0.833333,0),ZIndex=2,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="ZonePrizeLabel",c="TextLabel",a={F2R="1239:4889"},p={Position=UDim2.new(0.308725,0,0.043903,0),Size=UDim2.new(0.657718,0,0.145526,0),ZIndex=2,Text="ZONE 2 PRIZE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0846,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ZonePrizeName",c="TextLabel",a={F2R="1239:4890"},p={Position=UDim2.new(0.308725,0,0.226628,0),Size=UDim2.new(0.657718,0,0.180078,0),ZIndex=3,Text="$4.7K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0875,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ClaimButton",c="TextButton",a={F2R="1239:4891"},p={Position=UDim2.new(0.04698,0,0.494444,0),Size=UDim2.new(0.90604,0,0.488889,0),ZIndex=4},k={
						{n="Rectangle 1",c="Frame",a={F2R="1239:4892"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.055,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1239:4893"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06205,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}}
						}},
						{n="Rim",c="Frame",a={F2R="1239:4893r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06205,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03949,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1239:4894"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=4,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.176296,0,0.610256,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06205,0)}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.177778,0,0.283931,0),Size=UDim2.new(0.740741,0,0.377592,0),ZIndex=5,Text="LOCKED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1066,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1239:4895"},p={Position=UDim2.new(0.177778,0,0.254386,0),Size=UDim2.new(0.740741,0,0.377592,0),ZIndex=6,Text="LOCKED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.1066,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Dim",c="Frame",a={F2R="1239:4896"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#05070d"),BackgroundTransparency=0.5},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.055,0)}}
						}},
						{n="PrizeLock",c="ImageLabel",a={F2R="1239:4897"},p={Position=UDim2.new(0.103704,0,0.215909,0),Size=UDim2.new(0.148148,0,0.454545,0),ZIndex=8,Image=(IMG["cc407469"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
				}},
				{n="UnlockedBar",c="Frame",a={F2R="1247:4550"},p={Position=UDim2.new(0.023891,0,0.811538,0),Size=UDim2.new(0.687713,0,0.169231,0),ClipsDescendants=true,ZIndex=4},k={
					{n="Track",c="Frame",a={F2R="1247:4551"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#0b1224"),BackgroundTransparency=0.08},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06818,0)}},
						{n="Fill",c="Frame",a={F2R="1247:4552"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.126551,0,1,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a6ff3d")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#a6ff3d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#62d800"))}),Rotation=90}}
						}}
					}},
					{n="F2R_Shadow_Counter",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.137717,0,0.34075,0),Size=UDim2.new(0.744417,0,0.377592,0),ZIndex=2,Text="UNLOCKED 9 / 72",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.104,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Counter",c="TextLabel",a={F2R="1247:4553"},p={Position=UDim2.new(0.137717,0,0.311204,0),Size=UDim2.new(0.744417,0,0.377592,0),ZIndex=3,Text="UNLOCKED 9 / 72",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.104,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="BookIcon",c="ImageLabel",a={F2R="1247:4554"},p={Position=UDim2.new(0.014888,0,0.045455,0),Size=UDim2.new(0.099256,0,0.909091,0),ZIndex=4,Image=(IMG["c3e3b602"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="ClaimAllButton",c="TextButton",a={F2R="1247:4563"},p={Position=UDim2.new(0.023891,0,0.811538,0),Size=UDim2.new(0.687713,0,0.169231,0),Visible=false,ClipsDescendants=true,ZIndex=5},k={
					{n="Rectangle 1",c="Frame",a={F2R="1247:4564"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06364,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1247:4565"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.879545,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.07235,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}}
					}},
					{n="Rim",c="Frame",a={F2R="1247:4565r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.879545,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.07235,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03979,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1247:4566"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.879545,0),ZIndex=4,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.059057,0,0.614987,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.07235,0)}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.138958,0,0.280522,0),Size=UDim2.new(0.744417,0,0.377592,0),ZIndex=5,Text="CLAIM ALL (3)",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.104,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1247:4567"},p={Position=UDim2.new(0.138958,0,0.250977,0),Size=UDim2.new(0.744417,0,0.377592,0),ZIndex=6,Text="CLAIM ALL (3)",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.104,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="BookIcon",c="ImageLabel",a={F2R="1247:4568"},p={Position=UDim2.new(0.029777,0,0.045455,0),Size=UDim2.new(0.094293,0,0.863636,0),ZIndex=7,Image=(IMG["c3e3b602"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}}
			}}
		}}
	}}
}

local function build(s, parent)
	local inst = Instance.new(s.c)
	if s.n then
		inst.Name = s.n
	end
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
		inst.BackgroundTransparency = 1
		if inst:IsA("TextLabel") or inst:IsA("TextButton") then
			inst.Text = ""
			inst.TextScaled = false
			inst.RichText = false
		end
		if inst:IsA("GuiButton") then
			inst.AutoButtonColor = false
		end
	end
	for k, v in s.p do
		inst[k] = v
	end
	if s.a then
		for k, v in s.a do
			inst:SetAttribute(k, v)
		end
	end
	for _, child in s.k or {} do
		build(child, inst)
	end
	inst.Parent = parent
	return inst
end

local function count(list)
	local n = 0
	for _, s in list do
		n += 1 + count(s.k or {})
	end
	return n
end

local missing = {}
for key, id in IMG do
	if id == "" then
		table.insert(missing, key)
	end
end
for key, decalId in DECALS do
	if decalId == "" then
		table.insert(missing, key)
	end
end
table.sort(missing)
local total = count(SPEC)

if DRY_RUN then
	print(`[F2R] DRY_RUN : {total} instances seraient créées dans {SCREEN} (Enabled = false) ; ancien {SCREEN} {if StarterGui:FindFirstChild(SCREEN) then "présent (sauvegardé puis remplacé)" else "absent"}.`)
	print(`[F2R] images sans ID publié : {if #missing == 0 then "aucune" else table.concat(missing, ", ")}`)
else
	local old = StarterGui:FindFirstChild(SCREEN)
	if old then
		local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
		backups.Name = "MapBackups"
		backups.Parent = ServerStorage
		local folder = backups:FindFirstChild(BACKUP_FOLDER) or Instance.new("Folder")
		folder.Name = BACKUP_FOLDER
		folder.Parent = backups
		local copy = old:Clone()
		copy.Name = SCREEN .. "_" .. os.date("%H%M%S")
		copy.Parent = folder
		old:Destroy()
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = SCREEN
	gui.Enabled = false
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- sous la barre Roblox : la zone sûre fait 844 x 332 à 844 x 390 (le décor ne passe plus dessous)
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	for _, s in SPEC do
		build(s, gui)
	end
	if POSE then
		-- Pose d'une vue pour une capture : l'onglet choisi est enfoncé (Relief caché, Pressed montré), les autres en relief,
		-- et seules les sections citées sont visibles. Rien n'est changé quand POSE = nil (état par défaut de la maquette).
		for _, d in gui:GetDescendants() do
			if d:IsA("GuiButton") and d:FindFirstChild("Relief") and d:FindFirstChild("Pressed") then
				local on = d.Name == POSE.Tab
				local btn: any = d
				btn.Relief.Visible = not on
				btn.Pressed.Visible = on
			elseif POSE.Sections and d:IsA("GuiObject") and string.sub(d.Name, -7) == "Section" then
				d.Visible = table.find(POSE.Sections, d.Name) ~= nil
			end
		end
	end
	gui.Parent = StarterGui
	print(`[F2R] {SCREEN} construit : {total} instances, Enabled = false. Images sans ID : {if #missing == 0 then "aucune" else table.concat(missing, ", ")}`)
	if #missing > 0 then
		warn("[F2R] publier ces images (data/images/<clé>.png, publier_f2r_images.ps1) puis remplir DECALS ou IMG, sinon elles restent vides.")
	end
end

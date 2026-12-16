--!nonstrict
-- f2r_ui_index.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 1348:4294 « UI_Index » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_Index_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_Index_F2R dans ServerStorage/MapBackups/2026-12-16_UI_F2R_Index, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   2e08c17c : Icon -> data/images/2e08c17c.png
--   646697a2 : SpeedIcon 256x256 -> data/images/646697a2.png
--   cc407469 : PrizeLock 256x256 -> data/images/cc407469.png
--   d9e63e42 : Icon 60x60 -> data/images/d9e63e42.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   0082ccc9 = rbxassetid://124536870558881 : ICON_Z2_CoeurMaudit (silhouette) (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   18b38418 = rbxassetid://131025286987194 : ICON_Z2_ChapeauDePirate (carte modèle) (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   214bdeef = rbxassetid://113386846132929 : Weld Surface (losanges en tuile des boutons) (PNG exporté de Figma (data/images/214bdeef.png) ; à publier ou à remplacer par Quilt si Clément confirme que c'est la même texture)
--   3ae1cbbf = rbxassetid://73698957357856 : ICON_Z1_ChipsMystere (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   3f94caf2 = rbxassetid://3014551673 : Studs (motif de la plaque du bandeau) (image déjà dans le DEV (BB_Rarest.Plaque.Studs), non republiée)
--   455bc409 = rbxassetid://130192420926425 : ICON_Z2_SabreDeCorsaire (silhouette) (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   48d6dcc4 = rbxassetid://113386846132929 : Quilt (motif de CLAIM et de la croix) (Decal 75195276960665 -> Texture (lot 19))
--   5b558fb5 = rbxassetid://107271199763795 : ICON_Z1_ChocolatDeDubai (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   5be25dc6 = rbxassetid://107973013877721 : ICON_Z1_Canette67 (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   5d888d47 = rbxassetid://87813166969130 : ICON_Z2_CarteAuTresor (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   5e01909a = rbxassetid://137016548413970 : ICON_Z2_BusEnGelatine (icône de la zone 1 dans la maquette) (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   5fedd28d = rbxassetid://82928871236913 : ICON_Z2_PerroquetPirate (silhouette) (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   65a29eb3 = rbxassetid://126825560930900 : ICON_Z2_BateauPirate (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Z2_BateauPirate (DEV, lu le 15/12))
--   6798aa54 = rbxassetid://105184095154255 : icône d'argent du solde (BalanceBox.CashIcon, UI_Upgrades) (Texture du Decal UI_Icon_Reward_Cash (Decal 122984746669099, lu par LoadAsset le 14/12) : 105184095154255 charge dans un ImageLabel ; l'ID du Decal ne charge pas)
--   6f2a63ee = rbxassetid://85099185807942 : ICON_Z2_BateauEnBouteille (silhouette) (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   719fb7ea = rbxassetid://98681061457555 : ICON_Z2_TonneauDeRhum (silhouette) (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   799494ab = rbxassetid://86335180426773 : Rays (rayons) (Decal 138431340184143 -> Texture (lot 19))
--   7f35fe61 = rbxassetid://109439224981393 : ICON_Z2_Kraken (silhouette) (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   82cd973e = Decal 120445234563680 (image lue par LoadAsset au lancement) : ICON_Z2_CoffreAuTresor (silhouette ; Decal de Items/Z2_Pirates/Icones/icon_ids_Z2.csv)
--   8838ace4 = rbxassetid://129587475854154 : ICON_Z2_LongueVue (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   b9b529c5 = rbxassetid://90969681037986 : ICON_Z1_BananeScotchee (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--   c3e3b602 = rbxassetid://90733951567919 : Index : livre bleu (BookIcon de la barre UNLOCKED / CLAIM ALL) (Image déjà dans le DEV : BookIcon de UI_Index_v3 (tools/clement/index_v3.luau, rbxassetid 90733951567919), même livre que la maquette ; à vérifier au premier Play)
--   fa3ac019 = rbxassetid://71012190183697 : ICON_Z1_BoissonSigma (Index v18c (15/12) : aperçu de la maquette apparié à une icône déjà publiée (f2r_index_v18.py))
--
local DRY_RUN = true
-- Capture d'une vue (facultatif) : POSE = { Tab = "AbuseTab", Sections = { "AdminAbuseSection" } } ; nil = état par défaut de la maquette.
local POSE: { Tab: string, Sections: { string }? }? = nil

local SCREEN = "UI_Index_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-16_UI_F2R_Index"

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
	["0082ccc9"] = "rbxassetid://124536870558881", -- Silhouette
	["18b38418"] = "rbxassetid://131025286987194", -- Icon
	["214bdeef"] = "rbxassetid://113386846132929", -- Rectangle 3
	["3ae1cbbf"] = "rbxassetid://73698957357856", -- Icon
	["3f94caf2"] = "rbxassetid://3014551673", -- Studs (caché dans la maquette)
	["455bc409"] = "rbxassetid://130192420926425", -- Silhouette
	["48d6dcc4"] = "rbxassetid://113386846132929", -- Quilt
	["5b558fb5"] = "rbxassetid://107271199763795", -- Icon
	["5be25dc6"] = "rbxassetid://107973013877721", -- Icon
	["5d888d47"] = "rbxassetid://87813166969130", -- Icon
	["5e01909a"] = "rbxassetid://137016548413970", -- Icon, Silhouette
	["5fedd28d"] = "rbxassetid://82928871236913", -- Silhouette
	["65a29eb3"] = "rbxassetid://126825560930900", -- Icon, Silhouette
	["6798aa54"] = "rbxassetid://105184095154255", -- CashIcon
	["6f2a63ee"] = "rbxassetid://85099185807942", -- Silhouette
	["719fb7ea"] = "rbxassetid://98681061457555", -- Silhouette
	["799494ab"] = "rbxassetid://86335180426773", -- Rays
	["7f35fe61"] = "rbxassetid://109439224981393", -- Silhouette
	["8838ace4"] = "rbxassetid://129587475854154", -- Icon
	["b9b529c5"] = "rbxassetid://90969681037986", -- Icon
	["c3e3b602"] = "rbxassetid://90733951567919", -- BookIcon
	["fa3ac019"] = "rbxassetid://71012190183697", -- Icon
}
local DECALS = {
	["2e08c17c"] = "", -- Icon
	["646697a2"] = "106643733560158", -- SpeedIcon
	["82cd973e"] = "120445234563680", -- Silhouette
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
		{c="UIAspectRatioConstraint",p={AspectRatio=2.20707,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}},
		{c="UISizeConstraint",p={MaxSize=Vector2.new(1250,566.36)}},
		{n="Tabs",c="Frame",a={F2R="1323:4885"},p={Position=UDim2.new(0,0,0.165716,0),Size=UDim2.new(0.121987,0,0.50962,0),ZIndex=1},k={
			{n="WorldTab",c="TextButton",a={F2R="1323:4886"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.295597,0),ZIndex=1},k={
				{n="Relief",c="Frame",a={F2R="A:1"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1323:4887"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.999936,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.0549,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05192,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1323:4888"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadcff"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1323:4889"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.283333,0,0.570743,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}}
					}},
					{n="Rim",c="Frame",a={F2R="1323:4888r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a4d7fe")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fefeff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1323:4887"},p={Position=UDim2.new(0,0,0.112702,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1323:4888"},p={Position=UDim2.new(0,0,0.112702,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1323:4889"},p={Position=UDim2.new(0,0,0.112702,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.283333,0,0.570743,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}}
					}},
					{n="InnerTop",c="Frame",a={F2R="1323:4890"},p={Position=UDim2.new(0,0,0.112702,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="1323:4891"},p={Position=UDim2.new(0,0,0.112702,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1323:4888r"},p={Position=UDim2.new(0,0,0.112702,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=6},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.02381,0,0.401754,0),Size=UDim2.new(0.952381,0,0.360194,0),ZIndex=3,Text="WORLD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1323:4892"},p={Position=UDim2.new(0.02381,0,0.376222,0),Size=UDim2.new(0.952381,0,0.360194,0),ZIndex=4,Text="WORLD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Alert",c="Frame",a={F2R="WoTAb"},p={Position=UDim2.new(0.857143,0,-0.148936,0),Size=UDim2.new(0.190476,0,0.340426,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a6a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e01b1b"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.09375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="AlertLabel",c="TextLabel",a={F2R="WoTAl2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1.04408,0),ZIndex=1,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0762,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="LimitedTab",c="TextButton",a={F2R="1323:4893"},p={Position=UDim2.new(0,0,0.352201,0),Size=UDim2.new(1,0,0.295597,0),ZIndex=2},k={
				{n="Relief",c="Frame",a={F2R="A:5"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1323:4894"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#d09f16"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05489,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05191,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1323:4895"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd91c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fff1a9"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1323:4896"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.283333,0,0.570743,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}}
					}},
					{n="Rim",c="Frame",a={F2R="1323:4895r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffed94")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fff8d7"))}),Rotation=90}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:6"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1323:4894"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#d09f16"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1323:4895"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#d1b217")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d1c68b"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1323:4896"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.283333,0,0.570743,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1323_48933"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1323_48934"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1323:4895r"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=6},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818775")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b6b8"))}),Rotation=90}}}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.02381,0,0.289052,0),Size=UDim2.new(0.952381,0,0.360194,0),ZIndex=3,Text="LIMITED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1323:4897"},p={Position=UDim2.new(0.02381,0,0.26352,0),Size=UDim2.new(0.952381,0,0.360194,0),ZIndex=4,Text="LIMITED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Alert",c="Frame",a={F2R="LiTAb"},p={Position=UDim2.new(0.857143,0,-0.148936,0),Size=UDim2.new(0.190476,0,0.340426,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a6a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e01b1b"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.09375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="AlertLabel",c="TextLabel",a={F2R="LiTAl2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1.04408,0),ZIndex=1,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0762,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="MutationsTab",c="TextButton",a={F2R="1323:4898"},p={Position=UDim2.new(0,0,0.704403,0),Size=UDim2.new(1,0,0.295597,0),ZIndex=3},k={
				{n="Relief",c="Frame",a={F2R="A:9"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1323:4899"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05489,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05191,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1323:4900"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#b34ce5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c87eec"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1323:4901"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.283333,0,0.570743,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}}
					}},
					{n="Rim",c="Frame",a={F2R="1323:4900r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#dbabf3")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e5c2f6"))}),Rotation=90}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:10"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1323:4899"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1323:4900"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#933ebc")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a467c2"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1323:4901"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.283333,0,0.570743,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1323_48987"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1323_48988"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1323:4900r"},p={Position=UDim2.new(0,0,0.112766,0),Size=UDim2.new(1,0,0.887234,0),ZIndex=6},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06187,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05851,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#7169a0")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9997c9"))}),Rotation=90}}}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.016661,0,0.289052,0),Size=UDim2.new(0.966678,0,0.360194,0),ZIndex=3,Text="MUTATIONS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1323:4902"},p={Position=UDim2.new(0.016661,0,0.26352,0),Size=UDim2.new(0.966678,0,0.360194,0),ZIndex=4,Text="MUTATIONS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}}
		}},
		{n="F2R_Shadow_Window",c="Frame",a={F2R=""},p={Position=UDim2.new(0.135057,0,0.036209,0),Size=UDim2.new(0.851002,0,0.976612,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.4}},
		{n="Window",c="Frame",a={F2R="1323:4561"},p={Position=UDim2.new(0.135057,0,0.023388,0),Size=UDim2.new(0.851002,0,0.976612,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=0.00985,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="InnerLine",c="Frame",a={F2R="1323:4562"},p={Position=UDim2.new(0.008532,0,0.01641,0),Size=UDim2.new(0.982935,0,0.967181,0),ZIndex=1},k={
				{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.00407,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="F2R_Shadow_Header",c="Frame",a={F2R=""},p={Position=UDim2.new(-0.016382,0,-0.013433,0),Size=UDim2.new(1.032765,0,0.159252,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0577,0)}}
			}},
			{n="Header",c="Frame",a={F2R="1323:4563"},p={Position=UDim2.new(-0.016382,0,-0.023948,0),Size=UDim2.new(1.032765,0,0.159252,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0577,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5cc8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1e86e0"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.04717,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.004626,0,0,0),Size=UDim2.new(0.990747,0,0.047173,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.65}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.004626,0,0.943389,0),Size=UDim2.new(0.990747,0,0.056611,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.78}},
				{n="HeaderFill",c="Frame",a={F2R="1323:4564"},p={Position=UDim2.new(0,0,0.424718,0),Size=UDim2.new(0.892194,0,0.424532,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f059ac")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0388f"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06665,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Studs",c="ImageLabel",a={F2R="1323:4565"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.892194,0,0.849064,0),Visible=false,ZIndex=4,Image=(IMG["3f94caf2"] or ""),ImageTransparency=0.6,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.044078,0,1.15534,0)}},
				{n="Gloss",c="Frame",a={F2R="1323:4566"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.892194,0,0.849064,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.0007,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.4401,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.51,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.53,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5599,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.7097,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.8295,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9993,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=2.32,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.0007,1),NumberSequenceKeypoint.new(0.4401,1),NumberSequenceKeypoint.new(0.51,0.78),NumberSequenceKeypoint.new(0.53,1),NumberSequenceKeypoint.new(0.5599,0.82),NumberSequenceKeypoint.new(0.7097,1),NumberSequenceKeypoint.new(0.8295,0.86),NumberSequenceKeypoint.new(0.9993,1),NumberSequenceKeypoint.new(1,1)})}}
				}},
				{n="HeaderLine",c="Frame",a={F2R="1323:4567"},p={Position=UDim2.new(0,0,0.811454,0),Size=UDim2.new(0.892194,0,0.037734,0),Visible=false,ZIndex=6,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.038577,0,0.335009,0),Size=UDim2.new(0.194977,0,0.556426,0),ZIndex=7,Text="INDEX",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#1b1b24"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.014},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0.39831,0),PaddingTop=UDim.new(0.03044,0),PaddingBottom=UDim.new(0.03044,0)}},
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1323:4568"},p={Position=UDim2.new(0.038577,0,0.302036,0),Size=UDim2.new(0.194977,0,0.556426,0),ZIndex=8,Text="INDEX",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.014},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0.39831,0),PaddingTop=UDim.new(0.03044,0),PaddingBottom=UDim.new(0.03044,0)}},
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e3e9f2"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="CloseButton",c="TextButton",a={F2R="1323:4570"},p={Position=UDim2.new(0.928842,0,-0.022313,0),Size=UDim2.new(0.092041,0,0.177013,0),ZIndex=4},k={
				{n="Lip",c="Frame",a={F2R="1323:4571"},p={Position=UDim2.new(0.176115,0,0.176115,0),Size=UDim2.new(0.647771,0,0.647771,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06483,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Face",c="Frame",a={F2R="1323:4572"},p={Position=UDim2.new(0.176115,0,0.176115,0),Size=UDim2.new(0.647771,0,0.566786,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
					{n="Quilt",c="ImageLabel",a={F2R="1323:4573"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.905604,0,1.035002,0)}},
					{n="Rim",c="Frame",a={F2R="1323:4574"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Shade",c="Frame",a={F2R="1323:4575"},p={Position=UDim2.new(0.176115,0,0.176115,0),Size=UDim2.new(0.647771,0,0.647771,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}}
				}},
				{n="LabelShadow",c="TextLabel",a={F2R="1323:4576"},p={Position=UDim2.new(0.297574,0,0.25723,0),Size=UDim2.new(0.404852,0,0.506065,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.19},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="XLabel",c="TextLabel",a={F2R="1323:4578"},p={Position=UDim2.new(0.297574,0,0.234084,0),Size=UDim2.new(0.404852,0,0.506065,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.19},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Body",c="Frame",a={F2R="1323:4580"},p={Position=UDim2.new(0,0,0.145737,0),Size=UDim2.new(1,0,0.853298,0),ZIndex=5},k={
				{n="Panel",c="Frame",a={F2R="1323:4581"},p={Position=UDim2.new(0.017065,0,0.023077,0),Size=UDim2.new(0.701365,0,0.784615,0),ZIndex=1},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.02941,0)}},
					{n="List",c="ScrollingFrame",a={F2R="1323:4904"},p={Position=UDim2.new(0.014599,0,0.014706,0),Size=UDim2.new(0.958637,0,0.980392,0),ClipsDescendants=true,ZIndex=1,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y},k={
							{c="UIListLayout",p={SortOrder=Enum.SortOrder.LayoutOrder,FillDirection=Enum.FillDirection.Vertical,HorizontalAlignment=Enum.HorizontalAlignment.Center,Padding=UDim.new(0,0)}},
						{n="ZoneSection",c="Frame",a={F2R="M_1"},p={Position=UDim2.new(0.007614,0,0,0),Size=UDim2.new(0.984772,0,0.51777,0),SizeConstraint=Enum.SizeConstraint.RelativeXX,LayoutOrder=0,Visible=false,ZIndex=1},k={
							{n="ZoneHeader",c="Frame",a={F2R="M_2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.237113,0,0.980392,0),ZIndex=1},k={
								{n="Rectangle 1",c="Frame",a={F2R="M_3"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02652,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rectangle 2",c="Frame",a={F2R="M_4"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#cb2d4b")),ColorSequenceKeypoint.new(1,Color3.fromHex("#cd6a7d"))}),Rotation=-90}}
								}},
								{n="Rectangle 3",c="ImageLabel",a={F2R="M_5"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.51739,0,0.238,0)},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}}
								}},
								{n="InnerTop",c="Frame",a={F2R="M_6"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
								}},
								{n="InnerSides",c="Frame",a={F2R="M_7"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
								}},
								{n="ZoneName",c="TextLabel",a={F2R="M_8"},p={Position=UDim2.new(0.032609,0,0.586277,0),Size=UDim2.new(0.934783,0,0.067446,0),ZIndex=6,Text="PIRATE PORT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ZoneIcon",c="Frame",a={F2R="M_9"},p={Position=UDim2.new(0.152174,0,0.21,0),Size=UDim2.new(0.695652,0,0.32,0),ZIndex=7},k={
									{n="Icon",c="ImageLabel",a={F2R="M_10"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["65a29eb3"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Silhouette",c="ImageLabel",a={F2R="M_11"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2,Image=(IMG["65a29eb3"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="F2R_Shadow_ZoneCount",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.032609,0,0.709177,0),Size=UDim2.new(0.934783,0,0.084646,0),ZIndex=8,Text="4/12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0929,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ZoneCount",c="TextLabel",a={F2R="M_14"},p={Position=UDim2.new(0.032609,0,0.702677,0),Size=UDim2.new(0.934783,0,0.084646,0),ZIndex=9,Text="4/12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0929,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="Cards",c="Frame",a={F2R="M_15"},p={Position=UDim2.new(0.247423,0,0,0),Size=UDim2.new(0.752577,0,0.980392,0),ZIndex=2},k={
								{c="UIGridLayout",p={CellSize=UDim2.new(0.23973,0,0.32,0),CellPadding=UDim2.new(0.0137,0,0.02,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=4}},
								{n="Template",c="TextButton",a={F2R="M_16"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.246575,0,0.32,0),Visible=false,ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="M_17"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="M_18"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="M_19"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="M_20"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="M_21"},p={Position=UDim2.new(0.166667,0,0.203125,0),Size=UDim2.new(0.666667,0,0.75,0),Visible=false,ZIndex=2,Image=(IMG["455bc409"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Icon",c="ImageLabel",a={F2R="M_24"},p={Position=UDim2.new(0.166667,0,0.203125,0),Size=UDim2.new(0.666667,0,0.75,0),ZIndex=3,Image=(IMG["18b38418"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="M_25"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="M_26"},p={Position=UDim2.new(0.027778,0,0.015625,0),Size=UDim2.new(0.944444,0,0.421875,0),ZIndex=5,Text="Pirate Tricorn",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="M_27"},p={Position=UDim2.new(0.013889,0,0.780406,0),Size=UDim2.new(0.972222,0,0.203969,0),ZIndex=6,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d7dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Alert",c="Frame",a={F2R="TAl"},p={Position=UDim2.new(0.75,0,0.03125,0),Size=UDim2.new(0.222222,0,0.25,0),Visible=false,ZIndex=7,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a6a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e01b1b"))}),Rotation=90}},
										{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.09375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
										{n="AlertLabel",c="TextLabel",a={F2R="TAl2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1.04408,0),ZIndex=1,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0762,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}}
							}}
						}},
						{n="Preview_Zone1",c="Frame",a={F2R="Z1_1"},p={Position=UDim2.new(0.007614,0,0,0),Size=UDim2.new(0.984772,0,0.51777,0),SizeConstraint=Enum.SizeConstraint.RelativeXX,LayoutOrder=1,ZIndex=2},k={
							{n="ZoneHeader",c="Frame",a={F2R="Z1_2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.237113,0,0.980392,0),ZIndex=1},k={
								{n="Rectangle 1",c="Frame",a={F2R="Z1_3"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02652,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rectangle 2",c="Frame",a={F2R="Z1_4"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#3bd110")),ColorSequenceKeypoint.new(1,Color3.fromHex("#7ed107"))}),Rotation=-90}}
								}},
								{n="Rectangle 3",c="ImageLabel",a={F2R="Z1_5"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.51739,0,0.238,0)},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}}
								}},
								{n="InnerTop",c="Frame",a={F2R="Z1_6"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
								}},
								{n="InnerSides",c="Frame",a={F2R="Z1_7"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
								}},
								{n="ZoneName",c="TextLabel",a={F2R="Z1_8"},p={Position=UDim2.new(0.032609,0,0.586277,0),Size=UDim2.new(0.934783,0,0.067446,0),ZIndex=6,Text="MINI MART",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ZoneIcon",c="Frame",a={F2R="Z1_9"},p={Position=UDim2.new(0.152174,0,0.21,0),Size=UDim2.new(0.695652,0,0.32,0),ZIndex=7},k={
									{n="Icon",c="ImageLabel",a={F2R="Z1_10"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1,Image=(IMG["5e01909a"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z1_11"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,Image=(IMG["5e01909a"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="F2R_Shadow_ZoneCount",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.032609,0,0.709177,0),Size=UDim2.new(0.934783,0,0.084646,0),ZIndex=8,Text="5/12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0929,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ZoneCount",c="TextLabel",a={F2R="Z1_14"},p={Position=UDim2.new(0.032609,0,0.702677,0),Size=UDim2.new(0.934783,0,0.084646,0),ZIndex=9,Text="5/12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0929,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="Cards",c="Frame",a={F2R="Z1_15"},p={Position=UDim2.new(0.247423,0,0,0),Size=UDim2.new(0.752577,0,0.980392,0),ZIndex=2},k={
								{c="UIGridLayout",p={CellSize=UDim2.new(0.23973,0,0.32,0),CellPadding=UDim2.new(0.0137,0,0.02,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=4}},
								{n="Card_01",c="TextButton",a={F2R="Z1_28"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z1_29"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z1_30"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z1_31"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z1_32"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Icon",c="ImageLabel",a={F2R="Z1_33"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["5b558fb5"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z1_34"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z1_35"},p={Position=UDim2.new(0.028571,0,0.015625,0),Size=UDim2.new(0.942857,0,0.421875,0),ZIndex=4,Text="Dubai Chocolate",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z1_36"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d8dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_02",c="TextButton",a={F2R="Z1_37"},p={Position=UDim2.new(0.253425,0,0,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z1_38"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z1_39"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z1_40"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z1_41"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Icon",c="ImageLabel",a={F2R="Z1_42"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["fa3ac019"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z1_43"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z1_44"},p={Position=UDim2.new(0.028571,0,0.015625,0),Size=UDim2.new(0.942857,0,0.421875,0),ZIndex=4,Text="Sigma Drink",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z1_45"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d8dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_03",c="TextButton",a={F2R="Z1_46"},p={Position=UDim2.new(0.506849,0,0,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z1_47"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z1_48"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z1_49"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z1_50"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Icon",c="ImageLabel",a={F2R="Z1_51"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["5be25dc6"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z1_52"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z1_53"},p={Position=UDim2.new(0.028571,0,0.015625,0),Size=UDim2.new(0.942857,0,0.421875,0),ZIndex=4,Text="\"67\" Can",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z1_54"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d8dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_04",c="TextButton",a={F2R="Z1_55"},p={Position=UDim2.new(0.760274,0,0,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z1_56"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z1_57"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z1_58"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z1_59"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Icon",c="ImageLabel",a={F2R="Z1_60"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["b9b529c5"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z1_61"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z1_62"},p={Position=UDim2.new(0.028571,0,0.015625,0),Size=UDim2.new(0.942857,0,0.421875,0),ZIndex=4,Text="Taped Banana",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z1_63"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d8dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_05",c="TextButton",a={F2R="Z1_64"},p={Position=UDim2.new(0,0,0.34,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z1_65"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z1_66"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z1_67"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z1_68"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Icon",c="ImageLabel",a={F2R="Z1_69"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["3ae1cbbf"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z1_70"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z1_71"},p={Position=UDim2.new(0.028571,0,0.015625,0),Size=UDim2.new(0.942857,0,0.421875,0),ZIndex=4,Text="Mystery Chips",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z1_72"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d8dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_06",c="TextButton",a={F2R="Z1_73"},p={Position=UDim2.new(0.253425,0,0.34,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z1_74"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z1_75"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z1_76"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z1_77"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z1_78"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["719fb7ea"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z1_81"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z1_82"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z1_83"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d8dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_07",c="TextButton",a={F2R="Z1_84"},p={Position=UDim2.new(0.506849,0,0.34,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=7,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z1_85"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z1_86"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z1_87"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z1_88"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z1_89"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["455bc409"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z1_92"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z1_93"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z1_94"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d8dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_08",c="TextButton",a={F2R="Z1_95"},p={Position=UDim2.new(0.760274,0,0.34,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=8,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z1_96"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z1_97"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z1_98"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z1_99"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z1_100"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["6f2a63ee"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z1_103"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z1_104"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z1_105"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d8dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_09",c="TextButton",a={F2R="Z1_106"},p={Position=UDim2.new(0,0,0.68,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=9,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z1_107"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z1_108"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z1_109"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z1_110"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z1_111"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["5fedd28d"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z1_114"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z1_115"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z1_116"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d8dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_10",c="TextButton",a={F2R="Z1_117"},p={Position=UDim2.new(0.253425,0,0.68,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=10,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6de9b1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z1_118"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z1_119"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z1_120"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z1_121"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z1_122"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["82cd973e"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z1_125"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z1_126"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z1_127"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97f0c7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_11",c="TextButton",a={F2R="Z1_128"},p={Position=UDim2.new(0.506849,0,0.68,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=11,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6de9b1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z1_129"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z1_130"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z1_131"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z1_132"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z1_133"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["65a29eb3"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z1_136"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z1_137"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z1_138"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97f0c7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_12",c="TextButton",a={F2R="Z1_139"},p={Position=UDim2.new(0.760274,0,0.68,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=12,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6de9b1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z1_140"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z1_141"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z1_142"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z1_143"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z1_144"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["0082ccc9"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z1_147"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z1_148"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z1_149"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97f0c7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}}
							}}
						}},
						{n="Preview_Zone2",c="Frame",a={F2R="Z2_1"},p={Position=UDim2.new(0.007614,0,0.497561,0),Size=UDim2.new(0.984772,0,0.51777,0),SizeConstraint=Enum.SizeConstraint.RelativeXX,LayoutOrder=2,ZIndex=3},k={
							{n="ZoneHeader",c="Frame",a={F2R="Z2_2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.237113,0,0.980392,0),ZIndex=1},k={
								{n="Rectangle 1",c="Frame",a={F2R="Z2_3"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02652,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rectangle 2",c="Frame",a={F2R="Z2_4"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#cb2d4b")),ColorSequenceKeypoint.new(1,Color3.fromHex("#cd6a7d"))}),Rotation=-90}}
								}},
								{n="Rectangle 3",c="ImageLabel",a={F2R="Z2_5"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.51739,0,0.238,0)},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}}
								}},
								{n="InnerTop",c="Frame",a={F2R="Z2_6"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
								}},
								{n="InnerSides",c="Frame",a={F2R="Z2_7"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.03043,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
								}},
								{n="ZoneName",c="TextLabel",a={F2R="Z2_8"},p={Position=UDim2.new(0.032609,0,0.586277,0),Size=UDim2.new(0.934783,0,0.067446,0),ZIndex=6,Text="PIRATE PORT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ZoneIcon",c="Frame",a={F2R="Z2_9"},p={Position=UDim2.new(0.152174,0,0.21,0),Size=UDim2.new(0.695652,0,0.32,0),ZIndex=7},k={
									{n="Icon",c="ImageLabel",a={F2R="Z2_10"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["65a29eb3"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z2_11"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2,Image=(IMG["65a29eb3"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="F2R_Shadow_ZoneCount",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.032609,0,0.709177,0),Size=UDim2.new(0.934783,0,0.084646,0),ZIndex=8,Text="4/12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0929,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ZoneCount",c="TextLabel",a={F2R="Z2_14"},p={Position=UDim2.new(0.032609,0,0.702677,0),Size=UDim2.new(0.934783,0,0.084646,0),ZIndex=9,Text="4/12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0929,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="Cards",c="Frame",a={F2R="Z2_15"},p={Position=UDim2.new(0.247423,0,0,0),Size=UDim2.new(0.752577,0,0.980392,0),ZIndex=2},k={
								{c="UIGridLayout",p={CellSize=UDim2.new(0.23973,0,0.32,0),CellPadding=UDim2.new(0.0137,0,0.02,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=4}},
								{n="Card_01",c="TextButton",a={F2R="Z2_28"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z2_29"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z2_30"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z2_31"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z2_32"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Icon",c="ImageLabel",a={F2R="Z2_33"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["18b38418"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z2_34"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z2_35"},p={Position=UDim2.new(0.028571,0,0.015625,0),Size=UDim2.new(0.942857,0,0.421875,0),ZIndex=4,Text="Pirate Tricorn",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z2_36"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d7dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_02",c="TextButton",a={F2R="Z2_37"},p={Position=UDim2.new(0.253425,0,0,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z2_38"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z2_39"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z2_40"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z2_41"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Shine",c="Frame",a={F2R="Z2_42"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="Icon",c="ImageLabel",a={F2R="Z2_43"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=3,Image=(IMG["d9e63e42"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="ItemName",c="TextLabel",a={F2R="Z2_44"},p={Position=UDim2.new(0.028571,0,0.015625,0),Size=UDim2.new(0.942857,0,0.421875,0),ZIndex=4,Text="Brass Compass",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z2_45"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d7dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_03",c="TextButton",a={F2R="Z2_46"},p={Position=UDim2.new(0.506849,0,0,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z2_47"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z2_48"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z2_49"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z2_50"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Icon",c="ImageLabel",a={F2R="Z2_51"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["5d888d47"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z2_52"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z2_53"},p={Position=UDim2.new(0.028571,0,0.015625,0),Size=UDim2.new(0.942857,0,0.421875,0),ZIndex=4,Text="Treasure Map",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z2_54"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d7dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_04",c="TextButton",a={F2R="Z2_55"},p={Position=UDim2.new(0.760274,0,0,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z2_56"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z2_57"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z2_58"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z2_59"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z2_60"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["719fb7ea"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z2_63"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z2_64"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z2_65"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#d7dbe1"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_05",c="TextButton",a={F2R="Z2_66"},p={Position=UDim2.new(0,0,0.34,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6de9b1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z2_67"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z2_68"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z2_69"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z2_70"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Icon",c="ImageLabel",a={F2R="Z2_71"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["8838ace4"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z2_72"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z2_73"},p={Position=UDim2.new(0.028571,0,0.015625,0),Size=UDim2.new(0.942857,0,0.421875,0),ZIndex=4,Text="Brass Spyglass",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z2_74"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97efc7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_06",c="TextButton",a={F2R="Z2_75"},p={Position=UDim2.new(0.253425,0,0.34,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6de9b1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z2_76"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z2_77"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z2_78"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z2_79"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z2_80"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["455bc409"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z2_83"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z2_84"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z2_85"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97efc7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_07",c="TextButton",a={F2R="Z2_86"},p={Position=UDim2.new(0.506849,0,0.34,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=7,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6de9b1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z2_87"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z2_88"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z2_89"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z2_90"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z2_91"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["6f2a63ee"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z2_94"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z2_95"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z2_96"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97efc7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_08",c="TextButton",a={F2R="Z2_97"},p={Position=UDim2.new(0.760274,0,0.34,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=8,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6de9b1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z2_98"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z2_99"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z2_100"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z2_101"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z2_102"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["5fedd28d"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z2_105"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z2_106"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z2_107"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97efc7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_09",c="TextButton",a={F2R="Z2_108"},p={Position=UDim2.new(0,0,0.68,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=9,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6db9ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z2_109"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z2_110"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z2_111"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z2_112"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z2_113"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["82cd973e"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z2_116"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z2_117"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z2_118"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97cdff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_10",c="TextButton",a={F2R="Z2_119"},p={Position=UDim2.new(0.253425,0,0.68,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=10,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6db9ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z2_120"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z2_121"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z2_122"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z2_123"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z2_124"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["65a29eb3"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z2_127"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z2_128"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z2_129"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97cdff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_11",c="TextButton",a={F2R="Z2_130"},p={Position=UDim2.new(0.506849,0,0.68,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=11,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6db9ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z2_131"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z2_132"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z2_133"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z2_134"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z2_135"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["0082ccc9"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z2_138"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z2_139"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z2_140"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97cdff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="Card_12",c="TextButton",a={F2R="Z2_141"},p={Position=UDim2.new(0.760274,0,0.68,0),Size=UDim2.new(0.239726,0,0.32,0),ClipsDescendants=true,ZIndex=12,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6db9ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Selected",c="Frame",a={F2R="Z2_142"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Dim",c="Frame",a={F2R="Z2_143"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.82}},
										{n="InnerTop",c="Frame",a={F2R="Z2_144"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
										}},
										{n="InnerSides",c="Frame",a={F2R="Z2_145"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
											{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
										}}
									}},
									{n="Silhouette",c="ImageLabel",a={F2R="Z2_146"},p={Position=UDim2.new(0.157143,0,0.203125,0),Size=UDim2.new(0.685714,0,0.75,0),ZIndex=2,Image=(IMG["7f35fe61"] or ""),ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}},
									{n="Shine",c="Frame",a={F2R="Z2_149"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
									{n="ItemName",c="TextLabel",a={F2R="Z2_150"},p={Position=UDim2.new(0.028571,0,0.03125,0),Size=UDim2.new(0.942857,0,0.21875,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rarity",c="TextLabel",a={F2R="Z2_151"},p={Position=UDim2.new(0,0,0.780406,0),Size=UDim2.new(1,0,0.203969,0),ZIndex=5,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#97cdff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
										{c="UITextSizeConstraint",p={MinTextSize=8,MaxTextSize=10}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}}
							}}
						}}
					}},
					{n="ScrollTrack",c="Frame",a={F2R="1323:4765"},p={Position=UDim2.new(0.987835,0,0.014706,0),Size=UDim2.new(0.009732,0,0.980392,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#05070d"),BackgroundTransparency=0.1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{n="ScrollThumb",c="Frame",a={F2R="1323:4766"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.12,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#aadbff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}}
					}}
				}},
				{n="ItemPanel",c="Frame",a={F2R="1348:5402"},p={Position=UDim2.new(0.725256,0,0.023077,0),Size=UDim2.new(0.254266,0,0.476923,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#0a0d18"),BackgroundTransparency=0.15},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.04839,0)}},
					{n="BigIcon",c="Frame",a={F2R="1323:4768"},p={Position=UDim2.new(0.026846,0,0.153226,0),Size=UDim2.new(0.946309,0,0.564516,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05714,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8cdd5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
						{n="Rays",c="ImageLabel",a={F2R="1348:5404",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.060284,0,-0.478571,0),Size=UDim2.new(1.120567,0,1.957143,0),ZIndex=1,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Crop}},
						{n="Shine",c="Frame",a={F2R="1348:5405"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9}},
						{n="Icon",c="ImageLabel",a={F2R="1348:5406"},p={Position=UDim2.new(0.251773,0,0,0),Size=UDim2.new(0.496454,0,1,0),ZIndex=3,Image=(IMG["5b558fb5"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="ItemName",c="TextLabel",a={F2R="1348:5407"},p={Position=UDim2.new(0.04698,0,0.028662,0),Size=UDim2.new(0.90604,0,0.11203,0),ZIndex=2,Text="Dubai Chocolate",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0714,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="EarnsLabel",c="TextLabel",a={F2R="1348:5409"},p={Position=UDim2.new(0.04698,0,0.737939,0),Size=UDim2.new(0.456376,0,0.112831,0),ZIndex=3,Text="EARNS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="EarnsValue",c="TextLabel",a={F2R="1348:5410"},p={Position=UDim2.new(0.530201,0,0.737939,0),Size=UDim2.new(0.422819,0,0.112831,0),ZIndex=4,Text="$11/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#8dff4a"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="DetailMutations",c="TextLabel",a={F2R="1348:5412"},p={Position=UDim2.new(0.04698,0,0.862705,0),Size=UDim2.new(0.90604,0,0.13472,0),ZIndex=5,Text="Shiny · Gold",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ItemClaimButton",c="TextButton",a={F2R="1239:5588"},p={Position=UDim2.new(0.04698,0,0.66129,0),Size=UDim2.new(0.90604,0,0.322581,0),Visible=false,ZIndex=6},k={
						{n="Rectangle 1",c="Frame",a={F2R="1239:5589"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.0605,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0715,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1239:5590"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06914,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}}
						}},
						{n="Rim",c="Frame",a={F2R="1239:5590r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ZIndex=3},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06914,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.044,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1239:5591"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ZIndex=4,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.176296,0,0.68,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06914,0)}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0,0,0.043612,0),Size=UDim2.new(1,0,0.427776,0),ZIndex=5,Text="CLAIM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1066,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1239:5592"},p={Position=UDim2.new(0,0,0.011112,0),Size=UDim2.new(1,0,0.427776,0),ZIndex=6,Text="CLAIM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.1066,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="CashIcon",c="ImageLabel",a={F2R="1239:5593"},p={Position=UDim2.new(0.109222,0,0.4625,0),Size=UDim2.new(0.103704,0,0.35,0),ZIndex=7,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="RewardCash",c="TextLabel",a={F2R="1239:5595"},p={Position=UDim2.new(0.220636,0,0.425886,0),Size=UDim2.new(0.249995,0,0.423229,0),ZIndex=8,Text="$33K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.1029,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1239:5597"},p={Position=UDim2.new(0.478348,0,0.4625,0),Size=UDim2.new(0.103704,0,0.35,0),ZIndex=9,Image=(IMG["646697a2"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1239:5598"},p={Position=UDim2.new(0.585576,0,0.425886,0),Size=UDim2.new(0.312077,0,0.423229,0),ZIndex=10,Text="+13.3K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.1029,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="NotFoundLabel",c="TextLabel",a={F2R="NF1239:4872"},p={Position=UDim2.new(0,0,0.741935,0),Size=UDim2.new(1,0,0.104839,0),Visible=false,ZIndex=7,Text="NOT FOUND YET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="UnlockedBar",c="Frame",a={F2R="1323:4791"},p={Position=UDim2.new(0.017065,0,0.823077,0),Size=UDim2.new(0.701365,0,0.169231,0),ClipsDescendants=true,ZIndex=3},k={
					{n="Track",c="Frame",a={F2R="1323:4792"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#0b1224"),BackgroundTransparency=0.08},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06818,0)}},
						{n="Fill",c="Frame",a={F2R="1323:4793"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.124088,0,1,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a6ff3d")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#a6ff3d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#62d800"))}),Rotation=90}}
						}}
					}},
					{n="F2R_Shadow_Counter",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.135036,0,0.335102,0),Size=UDim2.new(0.729927,0,0.388887,0),ZIndex=2,Text="UNLOCKED 9 / 72",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.104,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Counter",c="TextLabel",a={F2R="1323:4794"},p={Position=UDim2.new(0.135036,0,0.305557,0),Size=UDim2.new(0.729927,0,0.388887,0),ZIndex=3,Text="UNLOCKED 9 / 72",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.104,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="BookIcon",c="ImageLabel",a={F2R="1323:4795"},p={Position=UDim2.new(0.014599,0,0.045455,0),Size=UDim2.new(0.097324,0,0.909091,0),ZIndex=4,Image=(IMG["c3e3b602"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="ClaimAllButton",c="TextButton",a={F2R="1247:4563"},p={Position=UDim2.new(0.017065,0,0.823077,0),Size=UDim2.new(0.701365,0,0.169231,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
					{n="Rectangle 1",c="Frame",a={F2R="1247:4564"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06364,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1247:4565"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.07179,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}}
					}},
					{n="Rim",c="Frame",a={F2R="1247:4565r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.07179,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03949,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1247:4566"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=4,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.057908,0,0.610256,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.07179,0)}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.135036,0,0.278284,0),Size=UDim2.new(0.729927,0,0.388887,0),ZIndex=5,Text="CLAIM ALL (3)",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.104,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1247:4567"},p={Position=UDim2.new(0.135036,0,0.248738,0),Size=UDim2.new(0.729927,0,0.388887,0),ZIndex=6,Text="CLAIM ALL (3)",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.104,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="BookIcon",c="ImageLabel",a={F2R="1247:4568"},p={Position=UDim2.new(0.014599,0,0.045455,0),Size=UDim2.new(0.097324,0,0.909091,0),ZIndex=7,Image=(IMG["c3e3b602"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="ZonePanel",c="Frame",a={F2R="1348:6578"},p={Position=UDim2.new(0.725256,0,0.515385,0),Size=UDim2.new(0.254266,0,0.476923,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#0a0d18"),BackgroundTransparency=0.15},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.04839,0)}},
					{n="ZonePrizeLabel",c="TextLabel",a={F2R="1348:6589"},p={Position=UDim2.new(0.04698,0,0.017317,0),Size=UDim2.new(0.90604,0,0.13472,0),ZIndex=1,Text="ZONE 1 PRIZE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0846,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="PrizeIcon",c="Frame",a={F2R="1348:6590"},p={Position=UDim2.new(0.379195,0,0.145161,0),Size=UDim2.new(0.241611,0,0.290323,0),ZIndex=2},k={
						{n="Icon",c="ImageLabel",a={F2R="1348:6591"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2e08c17c"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="ZonePrizeName",c="TextLabel",a={F2R="1348:6592"},p={Position=UDim2.new(0.04698,0,0.447133,0),Size=UDim2.new(0.90604,0,0.137992,0),ZIndex=3,Text="WRENCH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.0933,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ClaimButton",c="TextButton",a={F2R="1348:6593"},p={Position=UDim2.new(0.053691,0,0.612903,0),Size=UDim2.new(0.892617,0,0.354839,0),ZIndex=4},k={
						{n="Rectangle 1",c="Frame",a={F2R="1348:6594"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.055,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1348:6595"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06205,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}}
						}},
						{n="Rim",c="Frame",a={F2R="1348:6595r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06205,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03949,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1348:6596"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=4,Image=(IMG["214bdeef"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.178947,0,0.610256,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06205,0)}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.090226,0,0.278284,0),Size=UDim2.new(0.93985,0,0.388887,0),ZIndex=5,Text="LOCKED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1066,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1348:6597"},p={Position=UDim2.new(0.090226,0,0.248738,0),Size=UDim2.new(0.93985,0,0.388887,0),ZIndex=6,Text="LOCKED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#0d0f16"),Thickness=0.1066,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Dim",c="Frame",a={F2R="1348:6598"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#05070d"),BackgroundTransparency=0.5},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.055,0)}}
						}},
						{n="PrizeLock",c="ImageLabel",a={F2R="1348:6599"},p={Position=UDim2.new(0.221805,0,0.340909,0),Size=UDim2.new(0.105263,0,0.318182,0),ZIndex=8,Image=(IMG["cc407469"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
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

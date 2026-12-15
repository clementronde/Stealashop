--!nonstrict
-- f2r_ui_boutique.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud g3 « UI_RobuxShop_v2 » (780 x 1676). Noms des instances = noms des calques Figma.
-- Construit UI_RobuxShop_v2_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_RobuxShop_v2_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_RobuxShop, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   393d2642 : Img_1, Img_2, Img_3, Img_4, Img_5, Img_6 128x128 -> data/images/393d2642.png
--   765a8148 : Img_1 512x512 -> data/images/765a8148.png
--   a4a554c0 : Icon, Img_1, Watermark 512x512 -> data/images/a4a554c0.png
--   db9e951b : Outline 55x55 -> data/images/db9e951b.png
--   etoile4 : Sparkle 256x256 -> data/images/etoile4.png
--   f53d7292 : Img_1 512x512 -> data/images/f53d7292.png
--   gainarro : GainArrow 197x177 -> data/images/gainarro.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   0d0cd0c7 = rbxassetid://139320447847280 : icône Robux du bouton d'achat (RobuxIcon.Icon) (PNG exporté de Figma (data/images/0d0cd0c7.png), à publier | ID d'Image repris de Config/SkillTree ou des scripts UI (correspondance par le nom), à confirmer en lecture du DEV)
--   2ad3da3d = rbxassetid://106796926466727 : Pattern (motif de points, tuile) (Decal 120051321046632 -> Texture (lot 19, PreloadAsync Success))
--   3416a49c = rbxassetid://114903617420676 : basket rouge UI_Icon_SpeedBoost (SpeedIcon) (boutique Robux (v8.6, page Actuel), ID lu sur UI_RobuxShop_v2.Root.Window.List.Content.BoostsSection.Grid.Preview_1.ImageStack (DEV, lecture seule) ; déjà dans le jeu : Speed_2 ; même ID que UI_Icon_SpeedBoost)
--   48d6dcc4 = rbxassetid://113386846132929 : Quilt (motif de CLAIM et de la croix) (Decal 75195276960665 -> Texture (lot 19))
--   799494ab = rbxassetid://86335180426773 : Rays (rayons) (Decal 138431340184143 -> Texture (lot 19))
--   8a4b0198 = rbxassetid://76202664011512 : icône d'onglet Free Gift (DEV Tabs.GiftTab.TabIcon ; ui013_cadeau_groupe.luau)
--
local DRY_RUN = true

local SCREEN = "UI_RobuxShop_v2_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_RobuxShop"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui_boutique.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui_boutique.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["0d0cd0c7"] = "rbxassetid://139320447847280", -- Icon
	["2ad3da3d"] = "rbxassetid://106796926466727", -- Pattern
	["3416a49c"] = "rbxassetid://114903617420676", -- Icon, Img_1, Img_2, Img_3, Img_4, Img_5, Img_6, Img_7, Img_8, Watermark
	["48d6dcc4"] = "rbxassetid://113386846132929", -- Quilt
	["799494ab"] = "rbxassetid://86335180426773", -- Rays
	["8a4b0198"] = "rbxassetid://76202664011512", -- UI_Icon_Gift
}
local DECALS = {
	["393d2642"] = "90582649498847", -- Img_1, Img_2, Img_3, Img_4, Img_5, Img_6
	["765a8148"] = "76574730062937", -- Img_1
	["a4a554c0"] = "137117006964629", -- Icon, Img_1, Watermark
	["db9e951b"] = "73805733097526", -- Outline
	["etoile4"] = "82885490079718", -- Sparkle
	["f53d7292"] = "130114668670707", -- Img_1
	["gainarro"] = "89678114231906", -- GainArrow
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
	{n="BoostsSection",c="Frame",a={F2R="g2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
		{n="Grid",c="Frame",a={F2R="g1"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
			{n="F2R_Shadow_Template",c="Frame",a={F2R=""},p={Position=UDim2.new(0.042308,0,0.046214,0),Size=UDim2.new(0.915306,0,0.079699,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
			}},
			{n="Template",c="Frame",a={F2R="T1033:5274"},p={Position=UDim2.new(0.042308,0,0.044153,0),Size=UDim2.new(0.915306,0,0.079699,0),Visible=false,ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd45f")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#bf9114"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="Pattern",c="ImageLabel",a={F2R="T1033:5275",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
				{n="Sparkles",c="Frame",a={F2R="T1033:5276"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Sparkle",c="ImageLabel",a={F2R="T1033:5277"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="T1033:5278"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="T1033:5279"},p={Position=UDim2.new(0.273259,0,0.442565,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="T1033:5280"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="T1033:5281"},p={Position=UDim2.new(0.225291,0,0.538413,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="T1033:5282"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="Watermark",c="ImageLabel",a={F2R="T1033:5283"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["a4a554c0"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
				{n="Rays",c="ImageLabel",a={F2R="T1033:5284",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
				{n="Icon",c="ImageLabel",a={F2R="T1033:5285"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.329077,0,0.034482,0),Size=UDim2.new(0.275934,0,0.376735,0),ZIndex=6,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TitleMult",c="TextLabel",a={F2R="T1033:5286"},p={Position=UDim2.new(0.329077,0,0.021553,0),Size=UDim2.new(0.275934,0,0.376735,0),ZIndex=7,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.617782,0,0.137929,0),Size=UDim2.new(0.093846,0,0.194608,0),ZIndex=8,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="T1033:5287"},p={Position=UDim2.new(0.617782,0,0.125,0),Size=UDim2.new(0.093846,0,0.194608,0),ZIndex=9,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.359975,0,0.284482,0),Size=UDim2.new(0.093846,0,0.543896,0),ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="GainFrom",c="TextLabel",a={F2R="T1033:5288"},p={Position=UDim2.new(0.359975,0,0.271553,0),Size=UDim2.new(0.093846,0,0.543896,0),ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.112054,0,0.551375,0),ZIndex=12,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Gain",c="TextLabel",a={F2R="T1033:5289"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.112054,0,0.551375,0),ZIndex=13,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.423388,0,0.803879,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Effect",c="TextLabel",a={F2R="T1033:5290"},p={Position=UDim2.new(0.423388,0,0.79095,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BuyButton",c="TextButton",a={F2R="T1033:5291"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.439652,0),ZIndex=16},k={
					{n="Lip",c="Frame",a={F2R="T1033:5292"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06486,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="T1033:5293"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="T1033:5294"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,1.031215,0)}},
						{n="Rim",c="Frame",a={F2R="T1033:5295"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="T1033:5296"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}}
					}},
					{n="Content",c="Frame",a={F2R="T1033:5297"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
						{n="RobuxIcon",c="Frame",a={F2R="T1033:5298"},p={Position=UDim2.new(0.188131,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
							{n="Outline",c="ImageLabel",a={F2R="T1033:5299"},p={Position=UDim2.new(0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="T1033:5300"},p={Position=UDim2.new(0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="T1033:5301"},p={Position=UDim2.new(0,0,0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="T1033:5302"},p={Position=UDim2.new(-0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="T1033:5303"},p={Position=UDim2.new(-0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="T1033:5304"},p={Position=UDim2.new(-0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="T1033:5305"},p={Position=UDim2.new(0,0,-0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="T1033:5306"},p={Position=UDim2.new(0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="T1033:5307"},p={Position=UDim2.new(0,0,0.104993,0),Size=UDim2.new(1,0,1,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Icon",c="ImageLabel",a={F2R="T1033:5308"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.455081,0,-0.301801,0),Size=UDim2.new(0.375334,0,1.466319,0),ZIndex=2,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Price",c="TextLabel",a={F2R="T1033:5310"},p={Position=UDim2.new(0.455081,0,-0.348852,0),Size=UDim2.new(0.375334,0,1.466319,0),ZIndex=3,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
				}},
				{n="GiftButton",c="TextButton",a={F2R="T1033:5311"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="UI_Icon_Gift",c="ImageLabel",a={F2R="T1033:5312"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="GainArrow",c="ImageLabel",a={F2R="T1033:5313"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="ImageStack",c="Frame",a={F2R="T1033:5314"},p={Position=UDim2.new(0.054627,0,0.179673,0),Size=UDim2.new(0.120458,0,0.643828,0),ZIndex=20},k={
					{n="Cash_2",c="Frame",a={F2R="T1033:5314c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Img_1",c="ImageLabel",a={F2R="T1033:5315"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
				}}
			}},
			{n="F2R_Shadow_Preview_1",c="Frame",a={F2R=""},p={Position=UDim2.new(0.042308,0,0.046214,0),Size=UDim2.new(0.915306,0,0.079699,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
			}},
			{n="Preview_1",c="Frame",a={F2R="1033:5274"},p={Position=UDim2.new(0.042308,0,0.044153,0),Size=UDim2.new(0.915306,0,0.079699,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd45f")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#bf9114"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="Pattern",c="ImageLabel",a={F2R="1033:5275",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
				{n="Sparkles",c="Frame",a={F2R="1033:5276"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5277"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5278"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5279"},p={Position=UDim2.new(0.273259,0,0.442565,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5280"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5281"},p={Position=UDim2.new(0.225291,0,0.538413,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5282"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="Watermark",c="ImageLabel",a={F2R="1033:5283"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["a4a554c0"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
				{n="Rays",c="ImageLabel",a={F2R="1033:5284",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
				{n="Icon",c="ImageLabel",a={F2R="1033:5285"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.329077,0,0.034482,0),Size=UDim2.new(0.275934,0,0.376735,0),ZIndex=6,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TitleMult",c="TextLabel",a={F2R="1033:5286"},p={Position=UDim2.new(0.329077,0,0.021553,0),Size=UDim2.new(0.275934,0,0.376735,0),ZIndex=7,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.617782,0,0.137929,0),Size=UDim2.new(0.093846,0,0.194608,0),ZIndex=8,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1033:5287"},p={Position=UDim2.new(0.617782,0,0.125,0),Size=UDim2.new(0.093846,0,0.194608,0),ZIndex=9,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.359975,0,0.284482,0),Size=UDim2.new(0.093846,0,0.543896,0),ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="GainFrom",c="TextLabel",a={F2R="1033:5288"},p={Position=UDim2.new(0.359975,0,0.271553,0),Size=UDim2.new(0.093846,0,0.543896,0),ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.112054,0,0.551375,0),ZIndex=12,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Gain",c="TextLabel",a={F2R="1033:5289"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.112054,0,0.551375,0),ZIndex=13,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.423388,0,0.803879,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Effect",c="TextLabel",a={F2R="1033:5290"},p={Position=UDim2.new(0.423388,0,0.79095,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BuyButton",c="TextButton",a={F2R="1033:5291"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.439652,0),ZIndex=16},k={
					{n="Lip",c="Frame",a={F2R="1033:5292"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06486,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="1033:5293"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="1033:5294"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,1.031215,0)}},
						{n="Rim",c="Frame",a={F2R="1033:5295"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="1033:5296"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}}
					}},
					{n="Content",c="Frame",a={F2R="1033:5297"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
						{n="RobuxIcon",c="Frame",a={F2R="1033:5298"},p={Position=UDim2.new(0.188131,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
							{n="Outline",c="ImageLabel",a={F2R="1033:5299"},p={Position=UDim2.new(0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5300"},p={Position=UDim2.new(0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5301"},p={Position=UDim2.new(0,0,0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5302"},p={Position=UDim2.new(-0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5303"},p={Position=UDim2.new(-0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5304"},p={Position=UDim2.new(-0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5305"},p={Position=UDim2.new(0,0,-0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5306"},p={Position=UDim2.new(0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5307"},p={Position=UDim2.new(0,0,0.104993,0),Size=UDim2.new(1,0,1,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Icon",c="ImageLabel",a={F2R="1033:5308"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.455081,0,-0.301801,0),Size=UDim2.new(0.375334,0,1.466319,0),ZIndex=2,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Price",c="TextLabel",a={F2R="1033:5310"},p={Position=UDim2.new(0.455081,0,-0.348852,0),Size=UDim2.new(0.375334,0,1.466319,0),ZIndex=3,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
				}},
				{n="GiftButton",c="TextButton",a={F2R="1033:5311"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1033:5312"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="GainArrow",c="ImageLabel",a={F2R="1033:5313"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="ImageStack",c="Frame",a={F2R="1033:5314"},p={Position=UDim2.new(0.054627,0,0.179673,0),Size=UDim2.new(0.120458,0,0.643828,0),ZIndex=20},k={
					{n="Cash_2",c="Frame",a={F2R="1033:5314c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Img_1",c="ImageLabel",a={F2R="1033:5315"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
				}}
			}},
			{n="F2R_Shadow_Preview_2",c="Frame",a={F2R=""},p={Position=UDim2.new(0.042308,0,0.166739,0),Size=UDim2.new(0.915306,0,0.079699,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
			}},
			{n="Preview_2",c="Frame",a={F2R="1033:5317"},p={Position=UDim2.new(0.042308,0,0.164678,0),Size=UDim2.new(0.915306,0,0.079699,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd45f")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#bf9114"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="Pattern",c="ImageLabel",a={F2R="1033:5318",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
				{n="Sparkles",c="Frame",a={F2R="1033:5319"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5320"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5321"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5322"},p={Position=UDim2.new(0.273259,0,0.442565,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5323"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5324"},p={Position=UDim2.new(0.225291,0,0.538413,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5325"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="Watermark",c="ImageLabel",a={F2R="1033:5326"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["a4a554c0"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
				{n="Rays",c="ImageLabel",a={F2R="1033:5327",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
				{n="Icon",c="ImageLabel",a={F2R="1033:5328"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.426424,0,0.034482,0),Size=UDim2.new(0.081239,0,0.376735,0),ZIndex=6,Text="×4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TitleMult",c="TextLabel",a={F2R="1033:5329"},p={Position=UDim2.new(0.426424,0,0.021553,0),Size=UDim2.new(0.081239,0,0.376735,0),ZIndex=7,Text="×4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.520435,0,0.137929,0),Size=UDim2.new(0.093846,0,0.194608,0),ZIndex=8,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1033:5330"},p={Position=UDim2.new(0.520435,0,0.125,0),Size=UDim2.new(0.093846,0,0.194608,0),ZIndex=9,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.343167,0,0.284482,0),Size=UDim2.new(0.110654,0,0.543896,0),ZIndex=10,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="GainFrom",c="TextLabel",a={F2R="1033:5331"},p={Position=UDim2.new(0.343167,0,0.271553,0),Size=UDim2.new(0.110654,0,0.543896,0),ZIndex=11,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=12,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Gain",c="TextLabel",a={F2R="1033:5332"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=13,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.423388,0,0.803879,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Effect",c="TextLabel",a={F2R="1033:5333"},p={Position=UDim2.new(0.423388,0,0.79095,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BuyButton",c="TextButton",a={F2R="1033:5334"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.439652,0),ZIndex=16},k={
					{n="Lip",c="Frame",a={F2R="1033:5335"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06486,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="1033:5336"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="1033:5337"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,1.031215,0)}},
						{n="Rim",c="Frame",a={F2R="1033:5338"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="1033:5339"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}}
					}},
					{n="Content",c="Frame",a={F2R="1033:5340"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
						{n="RobuxIcon",c="Frame",a={F2R="1033:5341"},p={Position=UDim2.new(0.140294,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
							{n="Outline",c="ImageLabel",a={F2R="1033:5342"},p={Position=UDim2.new(0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5343"},p={Position=UDim2.new(0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5344"},p={Position=UDim2.new(0,0,0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5345"},p={Position=UDim2.new(-0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5346"},p={Position=UDim2.new(-0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5347"},p={Position=UDim2.new(-0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5348"},p={Position=UDim2.new(0,0,-0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5349"},p={Position=UDim2.new(0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5350"},p={Position=UDim2.new(0,0,0.104993,0),Size=UDim2.new(1,0,1,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Icon",c="ImageLabel",a={F2R="1033:5351"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.407245,0,-0.301801,0),Size=UDim2.new(0.471007,0,1.466319,0),ZIndex=2,Text="49",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Price",c="TextLabel",a={F2R="1033:5353"},p={Position=UDim2.new(0.407245,0,-0.348852,0),Size=UDim2.new(0.471007,0,1.466319,0),ZIndex=3,Text="49",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
				}},
				{n="GiftButton",c="TextButton",a={F2R="1033:5354"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1033:5355"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="GainArrow",c="ImageLabel",a={F2R="1033:5356"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="ImageStack",c="Frame",a={F2R="1033:5357"},p={Position=UDim2.new(0.046222,0,0.134755,0),Size=UDim2.new(0.137267,0,0.733665,0),ZIndex=20},k={
					{n="Cash_4",c="Frame",a={F2R="1033:5357c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Img_1",c="ImageLabel",a={F2R="1033:5358"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["765a8148"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
				}}
			}},
			{n="F2R_Shadow_Preview_3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.042308,0,0.287264,0),Size=UDim2.new(0.915306,0,0.079699,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
			}},
			{n="Preview_3",c="Frame",a={F2R="1033:5360"},p={Position=UDim2.new(0.042308,0,0.285203,0),Size=UDim2.new(0.915306,0,0.079699,0),ClipsDescendants=true,ZIndex=8,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd45f")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#bf9114"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="Pattern",c="ImageLabel",a={F2R="1033:5361",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
				{n="Sparkles",c="Frame",a={F2R="1033:5362"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5363"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5364"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5365"},p={Position=UDim2.new(0.273259,0,0.442565,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5366"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5367"},p={Position=UDim2.new(0.225291,0,0.538413,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5368"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="Watermark",c="ImageLabel",a={F2R="1033:5369"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["a4a554c0"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
				{n="Rays",c="ImageLabel",a={F2R="1033:5370",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
				{n="Icon",c="ImageLabel",a={F2R="1033:5371"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.427125,0,0.034482,0),Size=UDim2.new(0.079839,0,0.376735,0),ZIndex=6,Text="×8",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TitleMult",c="TextLabel",a={F2R="1033:5372"},p={Position=UDim2.new(0.427125,0,0.021553,0),Size=UDim2.new(0.079839,0,0.376735,0),ZIndex=7,Text="×8",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.519735,0,0.137929,0),Size=UDim2.new(0.093846,0,0.194608,0),ZIndex=8,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1033:5373"},p={Position=UDim2.new(0.519735,0,0.125,0),Size=UDim2.new(0.093846,0,0.194608,0),ZIndex=9,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.336163,0,0.284482,0),Size=UDim2.new(0.117657,0,0.543896,0),ZIndex=10,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="GainFrom",c="TextLabel",a={F2R="1033:5374"},p={Position=UDim2.new(0.336163,0,0.271553,0),Size=UDim2.new(0.117657,0,0.543896,0),ZIndex=11,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.117657,0,0.551375,0),ZIndex=12,Text="8x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Gain",c="TextLabel",a={F2R="1033:5375"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.117657,0,0.551375,0),ZIndex=13,Text="8x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.423388,0,0.803879,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Effect",c="TextLabel",a={F2R="1033:5376"},p={Position=UDim2.new(0.423388,0,0.79095,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BuyButton",c="TextButton",a={F2R="1033:5377"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.439652,0),ZIndex=16},k={
					{n="Lip",c="Frame",a={F2R="1033:5378"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06486,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="1033:5379"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="1033:5380"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,1.031215,0)}},
						{n="Rim",c="Frame",a={F2R="1033:5381"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="1033:5382"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}}
					}},
					{n="Content",c="Frame",a={F2R="1033:5383"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
						{n="RobuxIcon",c="Frame",a={F2R="1033:5384"},p={Position=UDim2.new(0.147653,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
							{n="Outline",c="ImageLabel",a={F2R="1033:5385"},p={Position=UDim2.new(0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5386"},p={Position=UDim2.new(0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5387"},p={Position=UDim2.new(0,0,0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5388"},p={Position=UDim2.new(-0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5389"},p={Position=UDim2.new(-0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5390"},p={Position=UDim2.new(-0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5391"},p={Position=UDim2.new(0,0,-0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5392"},p={Position=UDim2.new(0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5393"},p={Position=UDim2.new(0,0,0.104993,0),Size=UDim2.new(1,0,1,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Icon",c="ImageLabel",a={F2R="1033:5394"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.414604,0,-0.301801,0),Size=UDim2.new(0.456288,0,1.466319,0),ZIndex=2,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Price",c="TextLabel",a={F2R="1033:5396"},p={Position=UDim2.new(0.414604,0,-0.348852,0),Size=UDim2.new(0.456288,0,1.466319,0),ZIndex=3,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
				}},
				{n="GiftButton",c="TextButton",a={F2R="1033:5397"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1033:5398"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="GainArrow",c="ImageLabel",a={F2R="1033:5399"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="ImageStack",c="Frame",a={F2R="1033:5400"},p={Position=UDim2.new(0.039219,0,0.097323,0),Size=UDim2.new(0.151273,0,0.808528,0),ZIndex=20},k={
					{n="Cash_8",c="Frame",a={F2R="1033:5400c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Img_1",c="ImageLabel",a={F2R="1033:5401"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["f53d7292"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
				}}
			}},
			{n="F2R_Shadow_Preview_4",c="Frame",a={F2R=""},p={Position=UDim2.new(0.042308,0,0.407789,0),Size=UDim2.new(0.915306,0,0.079699,0),ZIndex=9,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
			}},
			{n="Preview_4",c="Frame",a={F2R="1033:5403"},p={Position=UDim2.new(0.042308,0,0.405728,0),Size=UDim2.new(0.915306,0,0.079699,0),ClipsDescendants=true,ZIndex=10,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd45f")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#bf9114"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="Pattern",c="ImageLabel",a={F2R="1033:5404",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
				{n="Sparkles",c="Frame",a={F2R="1033:5405"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5406"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5407"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5408"},p={Position=UDim2.new(0.273259,0,0.442565,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5409"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5410"},p={Position=UDim2.new(0.225291,0,0.538413,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5411"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="Watermark",c="ImageLabel",a={F2R="1033:5412"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["a4a554c0"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
				{n="Rays",c="ImageLabel",a={F2R="1033:5413",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
				{n="Icon",c="ImageLabel",a={F2R="1033:5414"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.415219,0,0.034482,0),Size=UDim2.new(0.10365,0,0.376735,0),ZIndex=6,Text="×16",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TitleMult",c="TextLabel",a={F2R="1033:5415"},p={Position=UDim2.new(0.415219,0,0.021553,0),Size=UDim2.new(0.10365,0,0.376735,0),ZIndex=7,Text="×16",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.531641,0,0.137929,0),Size=UDim2.new(0.093846,0,0.194608,0),ZIndex=8,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1033:5416"},p={Position=UDim2.new(0.531641,0,0.125,0),Size=UDim2.new(0.093846,0,0.194608,0),ZIndex=9,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.360483,0,0.284482,0),Size=UDim2.new(0.093846,0,0.543896,0),Visible=false,ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="GainFrom",c="TextLabel",a={F2R="1033:5417"},p={Position=UDim2.new(0.360483,0,0.271553,0),Size=UDim2.new(0.093846,0,0.543896,0),Visible=false,ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.43351,0,0.28017,0),Size=UDim2.new(0.152674,0,0.551375,0),ZIndex=12,Text="16x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Gain",c="TextLabel",a={F2R="1033:5418"},p={Position=UDim2.new(0.43351,0,0.267241,0),Size=UDim2.new(0.152674,0,0.551375,0),ZIndex=13,Text="16x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.423388,0,0.803879,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Effect",c="TextLabel",a={F2R="1033:5419"},p={Position=UDim2.new(0.423388,0,0.79095,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BuyButton",c="TextButton",a={F2R="1033:5420"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.439652,0),ZIndex=16},k={
					{n="Lip",c="Frame",a={F2R="1033:5421"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06486,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="1033:5422"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="1033:5423"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,1.031215,0)}},
						{n="Rim",c="Frame",a={F2R="1033:5424"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="1033:5425"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}}
					}},
					{n="Content",c="Frame",a={F2R="1033:5426"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
						{n="RobuxIcon",c="Frame",a={F2R="1033:5427"},p={Position=UDim2.new(0.05934,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),Visible=false,ZIndex=1},k={
							{n="Outline",c="ImageLabel",a={F2R="1033:5428"},p={Position=UDim2.new(0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5429"},p={Position=UDim2.new(0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5430"},p={Position=UDim2.new(0,0,0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5431"},p={Position=UDim2.new(-0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5432"},p={Position=UDim2.new(-0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5433"},p={Position=UDim2.new(-0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5434"},p={Position=UDim2.new(0,0,-0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5435"},p={Position=UDim2.new(0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5436"},p={Position=UDim2.new(0,0,0.104993,0),Size=UDim2.new(1,0,1,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Icon",c="ImageLabel",a={F2R="1033:5437"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.073139,0,-0.301801,0),Size=UDim2.new(0.853701,0,1.466319,0),ZIndex=2,Text="MAX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Price",c="TextLabel",a={F2R="1033:5439"},p={Position=UDim2.new(0.073139,0,-0.348852,0),Size=UDim2.new(0.853701,0,1.466319,0),ZIndex=3,Text="MAX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="DisabledVeil",c="Frame",a={F2R="1033:5443"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.15277,0)}}
					}}
				}},
				{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
				}},
				{n="GiftButton",c="TextButton",a={F2R="1033:5440"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1033:5441"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="GainArrow",c="ImageLabel",a={F2R="1033:5442"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),Visible=false,ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="ImageStack",c="Frame",a={F2R="1033:5444"},p={Position=UDim2.new(0.009805,0,0.09459,0),Size=UDim2.new(0.210102,0,0.813994,0),ZIndex=20},k={
					{n="Cash_16",c="Frame",a={F2R="1033:5444c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Img_1",c="ImageLabel",a={F2R="1033:5445"},p={Position=UDim2.new(0.197474,0,0.501476,0),Size=UDim2.new(0.464047,0,0.640182,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=1,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_2",c="ImageLabel",a={F2R="1033:5446"},p={Position=UDim2.new(0.769797,0,0.469471,0),Size=UDim2.new(0.464047,0,0.640182,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-7,ZIndex=2,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_3",c="ImageLabel",a={F2R="1033:5447"},p={Position=UDim2.new(0.251613,0,0,0),Size=UDim2.new(0.433113,0,0.597508,0),ZIndex=3,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_4",c="ImageLabel",a={F2R="1033:5448"},p={Position=UDim2.new(0.197473,0,0.07469,0),Size=UDim2.new(0.587793,0,0.810899,0),ZIndex=4,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_5",c="ImageLabel",a={F2R="1033:5449"},p={Position=UDim2.new(0.831661,0,0.693537,0),Size=UDim2.new(0.386707,0,0.533487,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=5,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_6",c="ImageLabel",a={F2R="1033:5450"},p={Position=UDim2.new(0.236143,0,0.714869,0),Size=UDim2.new(0.386707,0,0.533487,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=6,ZIndex=6,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
				}}
			}},
			{n="F2R_Shadow_Preview_5",c="Frame",a={F2R=""},p={Position=UDim2.new(0.042308,0,0.528314,0),Size=UDim2.new(0.915306,0,0.079699,0),ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
			}},
			{n="Preview_5",c="Frame",a={F2R="1033:5452"},p={Position=UDim2.new(0.042308,0,0.526253,0),Size=UDim2.new(0.915306,0,0.079699,0),ClipsDescendants=true,ZIndex=12,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6a9fe2")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a76d6")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2059a0"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="Pattern",c="ImageLabel",a={F2R="1033:5453",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
				{n="Sparkles",c="Frame",a={F2R="1033:5454"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5455"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5456"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5457"},p={Position=UDim2.new(0.273259,0,0.442557,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5458"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5459"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5460"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="Watermark",c="ImageLabel",a={F2R="1033:5461"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["3416a49c"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
				{n="Rays",c="ImageLabel",a={F2R="1033:5462",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
				{n="Icon",c="ImageLabel",a={F2R="1033:5463"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.317872,0,0.034482,0),Size=UDim2.new(0.275934,0,0.376735,0),ZIndex=6,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TitleMult",c="TextLabel",a={F2R="1033:5464"},p={Position=UDim2.new(0.317872,0,0.021553,0),Size=UDim2.new(0.275934,0,0.376735,0),ZIndex=7,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.606577,0,0.137929,0),Size=UDim2.new(0.116256,0,0.194608,0),ZIndex=8,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1033:5465"},p={Position=UDim2.new(0.606577,0,0.125,0),Size=UDim2.new(0.116256,0,0.194608,0),ZIndex=9,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.359975,0,0.284482,0),Size=UDim2.new(0.093846,0,0.543896,0),ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="GainFrom",c="TextLabel",a={F2R="1033:5466"},p={Position=UDim2.new(0.359975,0,0.271553,0),Size=UDim2.new(0.093846,0,0.543896,0),ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.112054,0,0.551375,0),ZIndex=12,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Gain",c="TextLabel",a={F2R="1033:5467"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.112054,0,0.551375,0),ZIndex=13,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.423388,0,0.803879,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Effect",c="TextLabel",a={F2R="1033:5468"},p={Position=UDim2.new(0.423388,0,0.79095,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BuyButton",c="TextButton",a={F2R="1033:5469"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.439652,0),ZIndex=16},k={
					{n="Lip",c="Frame",a={F2R="1033:5470"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06486,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="1033:5471"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="1033:5472"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,1.031215,0)}},
						{n="Rim",c="Frame",a={F2R="1033:5473"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="1033:5474"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}}
					}},
					{n="Content",c="Frame",a={F2R="1033:5475"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
						{n="RobuxIcon",c="Frame",a={F2R="1033:5476"},p={Position=UDim2.new(0.188131,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
							{n="Outline",c="ImageLabel",a={F2R="1033:5477"},p={Position=UDim2.new(0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5478"},p={Position=UDim2.new(0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5479"},p={Position=UDim2.new(0,0,0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5480"},p={Position=UDim2.new(-0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5481"},p={Position=UDim2.new(-0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5482"},p={Position=UDim2.new(-0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5483"},p={Position=UDim2.new(0,0,-0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5484"},p={Position=UDim2.new(0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5485"},p={Position=UDim2.new(0,0,0.104993,0),Size=UDim2.new(1,0,1,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Icon",c="ImageLabel",a={F2R="1033:5486"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.455081,0,-0.301801,0),Size=UDim2.new(0.375334,0,1.466319,0),ZIndex=2,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Price",c="TextLabel",a={F2R="1033:5488"},p={Position=UDim2.new(0.455081,0,-0.348852,0),Size=UDim2.new(0.375334,0,1.466319,0),ZIndex=3,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
				}},
				{n="GiftButton",c="TextButton",a={F2R="1033:5489"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1033:5490"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="GainArrow",c="ImageLabel",a={F2R="1033:5491"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="ImageStack",c="Frame",a={F2R="1033:5492"},p={Position=UDim2.new(0.054627,0,0.179673,0),Size=UDim2.new(0.120458,0,0.643828,0),ZIndex=20},k={
					{n="Speed_2",c="Frame",a={F2R="1033:5492c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Img_1",c="ImageLabel",a={F2R="1033:5493"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
				}}
			}},
			{n="F2R_Shadow_Preview_6",c="Frame",a={F2R=""},p={Position=UDim2.new(0.042308,0,0.648839,0),Size=UDim2.new(0.915306,0,0.079699,0),ZIndex=13,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
			}},
			{n="Preview_6",c="Frame",a={F2R="1033:5495"},p={Position=UDim2.new(0.042308,0,0.646778,0),Size=UDim2.new(0.915306,0,0.079699,0),ClipsDescendants=true,ZIndex=14,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6a9fe2")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a76d6")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2059a0"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="Pattern",c="ImageLabel",a={F2R="1033:5496",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
				{n="Sparkles",c="Frame",a={F2R="1033:5497"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5498"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5499"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5500"},p={Position=UDim2.new(0.273259,0,0.442557,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5501"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5502"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5503"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="Watermark",c="ImageLabel",a={F2R="1033:5504"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["3416a49c"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
				{n="Rays",c="ImageLabel",a={F2R="1033:5505",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
				{n="Icon",c="ImageLabel",a={F2R="1033:5506"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.415219,0,0.034482,0),Size=UDim2.new(0.081239,0,0.376735,0),ZIndex=6,Text="×4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TitleMult",c="TextLabel",a={F2R="1033:5507"},p={Position=UDim2.new(0.415219,0,0.021553,0),Size=UDim2.new(0.081239,0,0.376735,0),ZIndex=7,Text="×4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.50923,0,0.137929,0),Size=UDim2.new(0.116256,0,0.194608,0),ZIndex=8,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1033:5508"},p={Position=UDim2.new(0.50923,0,0.125,0),Size=UDim2.new(0.116256,0,0.194608,0),ZIndex=9,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.343167,0,0.284482,0),Size=UDim2.new(0.110654,0,0.543896,0),ZIndex=10,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="GainFrom",c="TextLabel",a={F2R="1033:5509"},p={Position=UDim2.new(0.343167,0,0.271553,0),Size=UDim2.new(0.110654,0,0.543896,0),ZIndex=11,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=12,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Gain",c="TextLabel",a={F2R="1033:5510"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=13,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.423388,0,0.803879,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Effect",c="TextLabel",a={F2R="1033:5511"},p={Position=UDim2.new(0.423388,0,0.79095,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BuyButton",c="TextButton",a={F2R="1033:5512"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.439652,0),ZIndex=16},k={
					{n="Lip",c="Frame",a={F2R="1033:5513"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06486,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="1033:5514"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="1033:5515"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,1.031215,0)}},
						{n="Rim",c="Frame",a={F2R="1033:5516"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="1033:5517"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}}
					}},
					{n="Content",c="Frame",a={F2R="1033:5518"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
						{n="RobuxIcon",c="Frame",a={F2R="1033:5519"},p={Position=UDim2.new(0.140294,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
							{n="Outline",c="ImageLabel",a={F2R="1033:5520"},p={Position=UDim2.new(0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5521"},p={Position=UDim2.new(0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5522"},p={Position=UDim2.new(0,0,0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5523"},p={Position=UDim2.new(-0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5524"},p={Position=UDim2.new(-0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5525"},p={Position=UDim2.new(-0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5526"},p={Position=UDim2.new(0,0,-0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5527"},p={Position=UDim2.new(0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5528"},p={Position=UDim2.new(0,0,0.104993,0),Size=UDim2.new(1,0,1,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Icon",c="ImageLabel",a={F2R="1033:5529"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.407245,0,-0.301801,0),Size=UDim2.new(0.471007,0,1.466319,0),ZIndex=2,Text="49",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Price",c="TextLabel",a={F2R="1033:5531"},p={Position=UDim2.new(0.407245,0,-0.348852,0),Size=UDim2.new(0.471007,0,1.466319,0),ZIndex=3,Text="49",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
				}},
				{n="GiftButton",c="TextButton",a={F2R="1033:5532"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1033:5533"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="GainArrow",c="ImageLabel",a={F2R="1033:5534"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="ImageStack",c="Frame",a={F2R="1033:5535"},p={Position=UDim2.new(0.059239,0,0.134755,0),Size=UDim2.new(0.111229,0,0.733665,0),ZIndex=20},k={
					{n="Speed_4",c="Frame",a={F2R="1033:5535c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Img_1",c="ImageLabel",a={F2R="1033:5536"},p={Position=UDim2.new(0.389735,0,0.419092,0),Size=UDim2.new(0.915843,0,0.742122,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=1,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_2",c="ImageLabel",a={F2R="1033:5537"},p={Position=UDim2.new(0.572919,0,0.602151,0),Size=UDim2.new(0.915843,0,0.742122,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-4,ZIndex=2,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
				}}
			}},
			{n="F2R_Shadow_Preview_7",c="Frame",a={F2R=""},p={Position=UDim2.new(0.042308,0,0.769365,0),Size=UDim2.new(0.915306,0,0.079699,0),ZIndex=15,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
			}},
			{n="Preview_7",c="Frame",a={F2R="1033:5539"},p={Position=UDim2.new(0.042308,0,0.767303,0),Size=UDim2.new(0.915306,0,0.079699,0),ClipsDescendants=true,ZIndex=16,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6a9fe2")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a76d6")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2059a0"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="Pattern",c="ImageLabel",a={F2R="1033:5540",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
				{n="Sparkles",c="Frame",a={F2R="1033:5541"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5542"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5543"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5544"},p={Position=UDim2.new(0.273259,0,0.442557,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5545"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5546"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5547"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="Watermark",c="ImageLabel",a={F2R="1033:5548"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["3416a49c"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
				{n="Rays",c="ImageLabel",a={F2R="1033:5549",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
				{n="Icon",c="ImageLabel",a={F2R="1033:5550"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.415919,0,0.034482,0),Size=UDim2.new(0.079839,0,0.376735,0),ZIndex=6,Text="×8",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TitleMult",c="TextLabel",a={F2R="1033:5551"},p={Position=UDim2.new(0.415919,0,0.021553,0),Size=UDim2.new(0.079839,0,0.376735,0),ZIndex=7,Text="×8",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.508529,0,0.137929,0),Size=UDim2.new(0.116256,0,0.194608,0),ZIndex=8,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1033:5552"},p={Position=UDim2.new(0.508529,0,0.125,0),Size=UDim2.new(0.116256,0,0.194608,0),ZIndex=9,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.336163,0,0.284482,0),Size=UDim2.new(0.117657,0,0.543896,0),ZIndex=10,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="GainFrom",c="TextLabel",a={F2R="1033:5553"},p={Position=UDim2.new(0.336163,0,0.271553,0),Size=UDim2.new(0.117657,0,0.543896,0),ZIndex=11,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.117657,0,0.551375,0),ZIndex=12,Text="8x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Gain",c="TextLabel",a={F2R="1033:5554"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.117657,0,0.551375,0),ZIndex=13,Text="8x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.423388,0,0.803879,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Effect",c="TextLabel",a={F2R="1033:5555"},p={Position=UDim2.new(0.423388,0,0.79095,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BuyButton",c="TextButton",a={F2R="1033:5556"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.439652,0),ZIndex=16},k={
					{n="Lip",c="Frame",a={F2R="1033:5557"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06486,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="1033:5558"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="1033:5559"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,1.031215,0)}},
						{n="Rim",c="Frame",a={F2R="1033:5560"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="1033:5561"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}}
					}},
					{n="Content",c="Frame",a={F2R="1033:5562"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
						{n="RobuxIcon",c="Frame",a={F2R="1033:5563"},p={Position=UDim2.new(0.147653,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
							{n="Outline",c="ImageLabel",a={F2R="1033:5564"},p={Position=UDim2.new(0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5565"},p={Position=UDim2.new(0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5566"},p={Position=UDim2.new(0,0,0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5567"},p={Position=UDim2.new(-0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5568"},p={Position=UDim2.new(-0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5569"},p={Position=UDim2.new(-0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5570"},p={Position=UDim2.new(0,0,-0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5571"},p={Position=UDim2.new(0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5572"},p={Position=UDim2.new(0,0,0.104993,0),Size=UDim2.new(1,0,1,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Icon",c="ImageLabel",a={F2R="1033:5573"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.414604,0,-0.301801,0),Size=UDim2.new(0.456288,0,1.466319,0),ZIndex=2,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Price",c="TextLabel",a={F2R="1033:5575"},p={Position=UDim2.new(0.414604,0,-0.348852,0),Size=UDim2.new(0.456288,0,1.466319,0),ZIndex=3,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
				}},
				{n="GiftButton",c="TextButton",a={F2R="1033:5576"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1033:5577"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="GainArrow",c="ImageLabel",a={F2R="1033:5578"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="ImageStack",c="Frame",a={F2R="1033:5579"},p={Position=UDim2.new(0.056816,0,0.097323,0),Size=UDim2.new(0.116086,0,0.808528,0),ZIndex=20},k={
					{n="Speed_8",c="Frame",a={F2R="1033:5579c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Img_1",c="ImageLabel",a={F2R="1033:5580"},p={Position=UDim2.new(0.319495,0,0.350149,0),Size=UDim2.new(0.787748,0,0.604509,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=10,ZIndex=1,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_2",c="ImageLabel",a={F2R="1033:5581"},p={Position=UDim2.new(0.052221,0,0.330722,0),Size=UDim2.new(0.872149,0,0.669278,0),ZIndex=2,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_3",c="ImageLabel",a={F2R="1033:5582"},p={Position=UDim2.new(0.657097,0,0.419238,0),Size=UDim2.new(0.787748,0,0.604509,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=3,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
				}}
			}},
			{n="F2R_Shadow_Preview_8",c="Frame",a={F2R=""},p={Position=UDim2.new(0.042308,0,0.88989,0),Size=UDim2.new(0.915306,0,0.079699,0),ZIndex=17,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
			}},
			{n="Preview_8",c="Frame",a={F2R="1033:5584"},p={Position=UDim2.new(0.042308,0,0.887828,0),Size=UDim2.new(0.915306,0,0.079699,0),ClipsDescendants=true,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6a9fe2")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a76d6")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2059a0"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="Pattern",c="ImageLabel",a={F2R="1033:5585",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
				{n="Sparkles",c="Frame",a={F2R="1033:5586"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5587"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5588"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5589"},p={Position=UDim2.new(0.273259,0,0.442557,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5590"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5591"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
					{n="Sparkle",c="ImageLabel",a={F2R="1033:5592"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="Watermark",c="ImageLabel",a={F2R="1033:5593"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["3416a49c"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
				{n="Rays",c="ImageLabel",a={F2R="1033:5594",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
				{n="Icon",c="ImageLabel",a={F2R="1033:5595"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.404014,0,0.034482,0),Size=UDim2.new(0.10365,0,0.376735,0),ZIndex=6,Text="×16",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TitleMult",c="TextLabel",a={F2R="1033:5596"},p={Position=UDim2.new(0.404014,0,0.021553,0),Size=UDim2.new(0.10365,0,0.376735,0),ZIndex=7,Text="×16",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.520435,0,0.137929,0),Size=UDim2.new(0.116256,0,0.194608,0),ZIndex=8,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1033:5597"},p={Position=UDim2.new(0.520435,0,0.125,0),Size=UDim2.new(0.116256,0,0.194608,0),ZIndex=9,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.360483,0,0.284482,0),Size=UDim2.new(0.093846,0,0.543896,0),Visible=false,ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="GainFrom",c="TextLabel",a={F2R="1033:5598"},p={Position=UDim2.new(0.360483,0,0.271553,0),Size=UDim2.new(0.093846,0,0.543896,0),Visible=false,ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.43351,0,0.28017,0),Size=UDim2.new(0.152674,0,0.551375,0),ZIndex=12,Text="16x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Gain",c="TextLabel",a={F2R="1033:5599"},p={Position=UDim2.new(0.43351,0,0.267241,0),Size=UDim2.new(0.152674,0,0.551375,0),ZIndex=13,Text="16x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.423388,0,0.803879,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Effect",c="TextLabel",a={F2R="1033:5600"},p={Position=UDim2.new(0.423388,0,0.79095,0),Size=UDim2.new(0.193294,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BuyButton",c="TextButton",a={F2R="1033:5601"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.439652,0),ZIndex=16},k={
					{n="Lip",c="Frame",a={F2R="1033:5602"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06486,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="1033:5603"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="1033:5604"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,1.031215,0)}},
						{n="Rim",c="Frame",a={F2R="1033:5605"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.1746,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="1033:5606"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}}
					}},
					{n="Content",c="Frame",a={F2R="1033:5607"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
						{n="RobuxIcon",c="Frame",a={F2R="1033:5608"},p={Position=UDim2.new(0.05934,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),Visible=false,ZIndex=1},k={
							{n="Outline",c="ImageLabel",a={F2R="1033:5609"},p={Position=UDim2.new(0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5610"},p={Position=UDim2.new(0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5611"},p={Position=UDim2.new(0,0,0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5612"},p={Position=UDim2.new(-0.05245,0,0.052512,0),Size=UDim2.new(1,0,1,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5613"},p={Position=UDim2.new(-0.075004,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5614"},p={Position=UDim2.new(-0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5615"},p={Position=UDim2.new(0,0,-0.075004,0),Size=UDim2.new(1,0,1,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5616"},p={Position=UDim2.new(0.05245,0,-0.052481,0),Size=UDim2.new(1,0,1,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Outline",c="ImageLabel",a={F2R="1033:5617"},p={Position=UDim2.new(0,0,0.104993,0),Size=UDim2.new(1,0,1,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Icon",c="ImageLabel",a={F2R="1033:5618"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.073139,0,-0.301801,0),Size=UDim2.new(0.853701,0,1.466319,0),ZIndex=2,Text="MAX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Price",c="TextLabel",a={F2R="1033:5620"},p={Position=UDim2.new(0.073139,0,-0.348852,0),Size=UDim2.new(0.853701,0,1.466319,0),ZIndex=3,Text="MAX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="DisabledVeil",c="Frame",a={F2R="1033:5624"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.15277,0)}}
					}}
				}},
				{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
				}},
				{n="GiftButton",c="TextButton",a={F2R="1033:5621"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1033:5622"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="GainArrow",c="ImageLabel",a={F2R="1033:5623"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),Visible=false,ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="ImageStack",c="Frame",a={F2R="1033:5625"},p={Position=UDim2.new(0.056268,0,0.059891,0),Size=UDim2.new(0.117181,0,0.883392,0),ZIndex=20},k={
					{n="Speed_16",c="Frame",a={F2R="1033:5625c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Img_1",c="ImageLabel",a={F2R="1033:5626"},p={Position=UDim2.new(0.238083,0,0,0),Size=UDim2.new(0.567213,0,0.402144,0),ZIndex=1,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_2",c="ImageLabel",a={F2R="1033:5627"},p={Position=UDim2.new(0.17136,0,0.413975,0),Size=UDim2.new(0.700681,0,0.496771,0),ZIndex=2,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_3",c="ImageLabel",a={F2R="1033:5628"},p={Position=UDim2.new(0.721876,0,0.780638,0),Size=UDim2.new(0.567213,0,0.402144,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-5,ZIndex=3,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_4",c="ImageLabel",a={F2R="1033:5629"},p={Position=UDim2.new(0.371573,0,0.78064,0),Size=UDim2.new(0.633947,0,0.449458,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=3,ZIndex=4,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_5",c="ImageLabel",a={F2R="1033:5630"},p={Position=UDim2.new(0.688536,0,0.579567,0),Size=UDim2.new(0.600586,0,0.425805,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-6,ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_6",c="ImageLabel",a={F2R="1033:5631"},p={Position=UDim2.new(0.288141,0,0.591392,0),Size=UDim2.new(0.633947,0,0.449458,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=5,ZIndex=6,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_7",c="ImageLabel",a={F2R="1033:5632"},p={Position=UDim2.new(0.738565,0,0.366666,0),Size=UDim2.new(0.600586,0,0.425805,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=7,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Img_8",c="ImageLabel",a={F2R="1033:5633"},p={Position=UDim2.new(0.304837,0,0.378495,0),Size=UDim2.new(0.600586,0,0.425805,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}}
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
	gui.ScreenInsets = Enum.ScreenInsets.None -- la zone fait tout l'écran (844 x 390), pas 844 x 370 sous la barre Roblox
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	for _, s in SPEC do
		build(s, gui)
	end
	gui.Parent = StarterGui
	print(`[F2R] {SCREEN} construit : {total} instances, Enabled = false. Images sans ID : {if #missing == 0 then "aucune" else table.concat(missing, ", ")}`)
	if #missing > 0 then
		warn("[F2R] publier ces images (data/images/<clé>.png, publier_f2r_images.ps1) puis remplir DECALS ou IMG, sinon elles restent vides.")
	end
end

--!nonstrict
-- f2r_ui015_daily.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 1014:6212 « v19 Daily 844 » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_Rewards_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_Rewards_F2R dans ServerStorage/MapBackups/2026-12-13_UI_F2R_Daily, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (ID manquant, Clément publie ; fichier PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   2ad3da3d : Pattern 48x48 -> data/images/2ad3da3d.png
--   3f94caf2 : Studs -> data/images/3f94caf2.png (calque caché : inutile)
--   48d6dcc4 : Quilt 70x70 -> data/images/48d6dcc4.png
--   799494ab : Rays 320x320 -> data/images/799494ab.png
--   ef60b00a : Selected 320x320 -> data/images/ef60b00a.png
-- IMAGES DÉJÀ PUBLIÉES (IDs réutilisés, lus dans le DEV ou les scripts du dépôt) :
--   0a8c80d1 = rbxassetid://132916962886674 : coffre Premium (Day4) (DEV Day4.Icon)
--   1cdc016f = rbxassetid://109112540374717 : coche verte (CheckIcon) (DEV Day1.Claimed.CheckIcon)
--   2767bb33 = rbxassetid://111068746694124 : icône d'onglet Daily (UI_Icon_Calendar) (DEV Tabs.DailyTab.TabIcon)
--   3051a4c9 = rbxassetid://130444952867875 : UI_Icon_Daily_Z3Box (caisse zone 3, Day2) (StealAShop-Art/Icons/Manquantes_2026-12-13/z3box_ids.csv ; l'image de ce calque est corrompue dans Figma, le PNG de data/images vient du fichier d'art)
--   6ec1179d = rbxassetid://137831162447641 : billets (Day1, 3, 6) (DEV UI_Rewards...Day1.Icon)
--   8a4b0198 = rbxassetid://76202664011512 : icône d'onglet Free Gift (DEV Tabs.GiftTab.TabIcon ; ui013_cadeau_groupe.luau)
--   9beff004 = rbxassetid://99920440823806 : couronne (Day7) (DEV Day7.Icon ; à vérifier : même image que la couronne de la maquette)
--   b53d9bd2 = rbxassetid://130850617844067 : lueur ronde (Glow) (DEV Day1.Glow (teintée par ImageColor3) ; à vérifier : même image que la maquette)
--   e74d949c = rbxassetid://90748953656553 : marteau (Day5) (DEV Day5.Icon)
--   fa2b4317 = rbxassetid://95075762072413 : icône d'onglet Playtime (DEV Tabs.PlaytimeTab.TabIcon)
--
local DRY_RUN = true

local SCREEN = "UI_Rewards_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-13_UI_F2R_Daily"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")

assert(RunService:IsEdit(), "f2r_ui015_daily.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui015_daily.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IDs d'image : "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["0a8c80d1"] = "rbxassetid://132916962886674", -- Icon
	["1cdc016f"] = "rbxassetid://109112540374717", -- CheckIcon
	["2767bb33"] = "rbxassetid://111068746694124", -- TabIcon
	["2ad3da3d"] = "", -- Pattern
	["3051a4c9"] = "rbxassetid://130444952867875", -- Icon
	["3f94caf2"] = "", -- Studs (caché dans la maquette)
	["48d6dcc4"] = "", -- Quilt
	["6ec1179d"] = "rbxassetid://137831162447641", -- Icon
	["799494ab"] = "", -- Rays
	["8a4b0198"] = "rbxassetid://76202664011512", -- TabIcon
	["9beff004"] = "rbxassetid://99920440823806", -- Icon
	["b53d9bd2"] = "rbxassetid://130850617844067", -- Glow
	["e74d949c"] = "rbxassetid://90748953656553", -- Icon
	["ef60b00a"] = "", -- Selected
	["fa2b4317"] = "rbxassetid://95075762072413", -- TabIcon
}

local SPEC = {
	{n="Root",c="Frame",a={F2R="1014:6213"},p={Position=UDim2.new(0.499289,0,0.545256,0),Size=UDim2.new(0.745024,0,0.905897,0),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=1},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=1.77979,DominantAxis=Enum.DominantAxis.Width}},
		{n="WindowShadow",c="Frame",a={F2R="1014:6214"},p={Position=UDim2.new(0.016015,0,0.050529,0),Size=UDim2.new(0.858779,0,0.911407,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
		{n="Window",c="Frame",a={F2R="1014:6215"},p={Position=UDim2.new(0.016015,0,0.041461,0),Size=UDim2.new(0.858779,0,0.911407,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=2.747,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
			{n="Studs",c="ImageLabel",a={F2R="1014:6216"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.919255,0),Visible=false,ZIndex=1,Image=IMG["3f94caf2"],ImageTransparency=0.994,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.441,0,0.441,0)}},
			{n="InnerLine",c="Frame",a={F2R="1014:6217"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
				{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.916,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
			}},
			{n="F2R_Shadow_Header",c="Frame",a={F2R=""},p={Position=UDim2.new(-0.017802,0,-0.012795,0),Size=UDim2.new(1.035522,0,0.150696,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0577,0)}}
			}},
			{n="Header",c="Frame",a={F2R="1014:6218"},p={Position=UDim2.new(-0.017802,0,-0.022745,0),Size=UDim2.new(1.035522,0,0.150696,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0577,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff7ac8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0388f"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=2.289,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005007,0,0,0),Size=UDim2.new(0.989986,0,0.047173,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.65}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005007,0,0.943389,0),Size=UDim2.new(0.989986,0,0.056611,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.78}},
				{n="HeaderFill",c="Frame",a={F2R="1014:6219"},p={Position=UDim2.new(0,0,0.424573,0),Size=UDim2.new(0.965618,0,0.424532,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f059ac")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0388f"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
				}},
				{n="Studs",c="ImageLabel",a={F2R="1014:6220"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.965618,0,0.849064,0),Visible=false,ZIndex=4,Image=IMG["3f94caf2"],ImageTransparency=0.6,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.425,0,0.425,0)}},
				{n="Gloss",c="Frame",a={F2R="1014:6221"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.965618,0,0.849064,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.0007,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.4401,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.51,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.53,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5599,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.7097,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.8295,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9993,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=2.32,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.0007,1),NumberSequenceKeypoint.new(0.4401,1),NumberSequenceKeypoint.new(0.51,0.78),NumberSequenceKeypoint.new(0.53,1),NumberSequenceKeypoint.new(0.5599,0.82),NumberSequenceKeypoint.new(0.7097,1),NumberSequenceKeypoint.new(0.8295,0.86),NumberSequenceKeypoint.new(0.9993,1),NumberSequenceKeypoint.new(1,1)})}}
				}},
				{n="HeaderLine",c="Frame",a={F2R="1014:6222"},p={Position=UDim2.new(0,0,0.811372,0),Size=UDim2.new(0.965618,0,0.037734,0),Visible=false,ZIndex=6,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.041754,0,0.370971,0),Size=UDim2.new(0.160949,0,0.420411,0),ZIndex=7,Text="Rewards",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=20,TextColor3=Color3.fromHex("#1b1b24"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0.01961,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.098,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1014:6223"},p={Position=UDim2.new(0.041754,0,0.337998,0),Size=UDim2.new(0.160949,0,0.420411,0),ZIndex=8,Text="Rewards",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=20,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0.01961,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e3e9f2"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.098,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_UpdateCountdown",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.537458,0,0.273926,0),Size=UDim2.new(0.362665,0,0.481143,0),ZIndex=9,Text="NEXT UPDATE IN 2d 04h",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextColor3=Color3.fromHex("#3f3103"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0.0515,0),PaddingRight=UDim.new(0.04782,0),PaddingTop=UDim.new(0.15694,0),PaddingBottom=UDim.new(0.15681,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#3f3103"),Thickness=0.0666,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="UpdateCountdown",c="TextLabel",a={F2R="1014:6225"},p={Position=UDim2.new(0.537458,0,0.255564,0),Size=UDim2.new(0.362665,0,0.481143,0),ZIndex=10,BackgroundColor3=Color3.fromHex("#0d0f17"),BackgroundTransparency=0.15,Text="NEXT UPDATE IN 2d 04h",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextColor3=Color3.fromHex("#ffd23a"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0.0515,0),PaddingRight=UDim.new(0.04782,0),PaddingTop=UDim.new(0.15694,0),PaddingBottom=UDim.new(0.15681,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=1.392,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
					{c="UIStroke",p={Color=Color3.fromHex("#3f3103"),Thickness=0.0666,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="DailyPage",c="Frame",a={F2R="1014:6227"},p={Position=UDim2.new(0,0,0.137907,0),Size=UDim2.new(1,0,0.862112,0),ZIndex=5},k={
				{n="Streak",c="Frame",a={F2R="1014:6228"},p={Position=UDim2.new(0.033333,0,0.028818,0),Size=UDim2.new(0.933333,0,0.74928,0),ZIndex=1},k={
					{n="F2R_Shadow_Day1",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.011005,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day1",c="Frame",a={F2R="1014:6229"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6cbd4")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#b0b7c3")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=1.6,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1014:6230"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=IMG["2ad3da3d"],ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1014:6231"},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=IMG["799494ab"],ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1014:6232"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1014:6233"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=IMG["b53d9bd2"],ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="Day 1",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0642,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1014:6234"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="Day 1",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0642,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1014:6236"},p={Position=UDim2.new(0.252341,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=IMG["6ec1179d"],ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.57194,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=8,Text="5 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1014:6237"},p={Position=UDim2.new(0.111765,0,0.56278,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=9,Text="5 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=10,Text="$75M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.055,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1014:6239"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$75M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.055,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1014:6241"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1014:6242"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=IMG["1cdc016f"],ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Today",c="Frame",a={F2R="1014:6243"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=5.502,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
							{n="TodayTag",c="Frame",a={F2R="1014:6244"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
								{n="TodayLabel",c="TextLabel",a={F2R="1014:6245"},p={Position=UDim2.new(0.097889,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=9,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
									{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.073,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}},
						{n="Rim",c="Frame",a={F2R="1014:6247"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=14},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=2.2,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
						}}
					}},
					{n="F2R_Shadow_Day2",c="Frame",a={F2R=""},p={Position=UDim2.new(0.184524,0,0.011005,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day2",c="Frame",a={F2R="1014:6248"},p={Position=UDim2.new(0.184524,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#69e9ae")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2fe08f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=1.6,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1014:6249"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=IMG["2ad3da3d"],ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1014:6250"},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=IMG["799494ab"],ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1014:6251"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1014:6252"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=IMG["b53d9bd2"],ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="Day 2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0642,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1014:6253"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="Day 2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0642,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1014:6255"},p={Position=UDim2.new(0.252341,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=IMG["3051a4c9"],ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.57194,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=8,Text="Zone 3 box",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1014:6268"},p={Position=UDim2.new(0.111765,0,0.56278,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=9,Text="Zone 3 box",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71916,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: ≈$150M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.055,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1014:6270"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: ≈$150M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.055,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1014:6272"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1014:6273"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=IMG["1cdc016f"],ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Today",c="Frame",a={F2R="1014:6274"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=5.502,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
							{n="TodayTag",c="Frame",a={F2R="1014:6275"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
								{n="TodayLabel",c="TextLabel",a={F2R="1014:6276"},p={Position=UDim2.new(0.097889,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=9,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
									{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.073,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}},
						{n="Rim",c="Frame",a={F2R="1014:6278"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=14},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=2.2,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
						}}
					}},
					{n="F2R_Shadow_Day3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.363597,0,-0.013207,0),Size=UDim2.new(0.179552,0,0.507183,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffe14a"),BackgroundTransparency=0}},
					{n="F2R_Shadow_Day3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.369048,0,0.011005,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day3",c="Frame",a={F2R="1014:6279"},p={Position=UDim2.new(0.369048,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=7,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#69b7ff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2f9bff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=1.6,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1014:6280"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=IMG["2ad3da3d"],ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1014:6281"},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=IMG["799494ab"],ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1014:6282"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1014:6283"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=IMG["b53d9bd2"],ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="Day 3",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0642,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1014:6284"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="Day 3",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0642,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1014:6286"},p={Position=UDim2.new(0.252341,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=IMG["6ec1179d"],ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.57194,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=8,Text="15 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1014:6287"},p={Position=UDim2.new(0.111765,0,0.56278,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=9,Text="15 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=10,Text="$225M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.055,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1014:6289"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$225M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.055,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1014:6291"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1014:6292"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=IMG["1cdc016f"],ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Today",c="Frame",a={F2R="1014:6293"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=5.502,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
							{n="TodayTag",c="Frame",a={F2R="1014:6294"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
								{n="TodayLabel",c="TextLabel",a={F2R="1014:6295"},p={Position=UDim2.new(0.097889,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=9,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
									{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.073,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}},
						{n="Rim",c="Frame",a={F2R="1014:6297"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=14},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=2.2,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
						}}
					}},
					{n="F2R_Shadow_Day4",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.530236,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day4",c="Frame",a={F2R="1014:6298"},p={Position=UDim2.new(0,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=9,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c085f9")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a855f7")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8342c1"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=1.6,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1014:6299"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=IMG["2ad3da3d"],ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1014:6300"},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=IMG["799494ab"],ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1014:6301"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1014:6302"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=IMG["b53d9bd2"],ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="Day 4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0642,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1014:6303"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="Day 4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0642,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1014:6305"},p={Position=UDim2.new(0.252341,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=IMG["0a8c80d1"],ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.57194,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=8,Text="Premium box",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1014:6306"},p={Position=UDim2.new(0.111765,0,0.56278,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=9,Text="Premium box",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71916,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: ≈$300M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.055,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1014:6308"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: ≈$300M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.055,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1014:6310"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1014:6311"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=IMG["1cdc016f"],ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Today",c="Frame",a={F2R="1014:6312"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=5.502,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
							{n="TodayTag",c="Frame",a={F2R="1014:6313"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
								{n="TodayLabel",c="TextLabel",a={F2R="1014:6314"},p={Position=UDim2.new(0.097889,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=9,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
									{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.073,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}},
						{n="Rim",c="Frame",a={F2R="1014:6316"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=14},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=2.2,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
						}}
					}},
					{n="F2R_Shadow_Day5",c="Frame",a={F2R=""},p={Position=UDim2.new(0.184524,0,0.530236,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=10,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day5",c="Frame",a={F2R="1014:6317"},p={Position=UDim2.new(0.184524,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=11,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd35a")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c79714"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=1.6,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1014:6318"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=IMG["2ad3da3d"],ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1014:6319"},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=IMG["799494ab"],ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1014:6320"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1014:6321"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=IMG["b53d9bd2"],ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="Day 5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0642,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1014:6322"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="Day 5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0642,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1014:6324"},p={Position=UDim2.new(0.252341,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=IMG["e74d949c"],ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.57206,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=8,Text="Sledge\nhammer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1014:6325"},p={Position=UDim2.new(0.111765,0,0.56328,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=9,Text="Sledge\nhammer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71878,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: $400M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0539,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1014:6327"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: $400M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0539,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1014:6329"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1014:6330"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=IMG["1cdc016f"],ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Today",c="Frame",a={F2R="1014:6331"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=5.502,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
							{n="TodayTag",c="Frame",a={F2R="1014:6332"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
								{n="TodayLabel",c="TextLabel",a={F2R="1014:6333"},p={Position=UDim2.new(0.097889,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=9,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
									{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.073,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}},
						{n="Rim",c="Frame",a={F2R="1014:6335"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=14},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=2.2,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
						}}
					}},
					{n="F2R_Shadow_Day6",c="Frame",a={F2R=""},p={Position=UDim2.new(0.369048,0,0.530236,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=12,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day6",c="Frame",a={F2R="1014:6336"},p={Position=UDim2.new(0.369048,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=13,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff728a")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ff3b5c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c72e48"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=1.6,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1014:6337"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=IMG["2ad3da3d"],ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1014:6338"},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=IMG["799494ab"],ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1014:6339"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1014:6340"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=IMG["b53d9bd2"],ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="Day 6",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0642,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1014:6341"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="Day 6",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0642,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1014:6343"},p={Position=UDim2.new(0.252341,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=IMG["6ec1179d"],ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.57194,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=8,Text="30 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1014:6344"},p={Position=UDim2.new(0.111765,0,0.56278,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=9,Text="30 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=10,Text="$450M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.055,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1014:6346"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$450M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.055,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1014:6348"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1014:6349"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=IMG["1cdc016f"],ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Today",c="Frame",a={F2R="1014:6350"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=5.502,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
							{n="TodayTag",c="Frame",a={F2R="1014:6351"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
								{n="TodayLabel",c="TextLabel",a={F2R="1014:6352"},p={Position=UDim2.new(0.097889,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=9,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
									{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.073,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}},
						{n="Rim",c="Frame",a={F2R="1014:6354"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=14},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=2.2,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
						}}
					}},
					{n="F2R_Shadow_Day7",c="Frame",a={F2R=""},p={Position=UDim2.new(0.553571,0,0.011005,0),Size=UDim2.new(0.446429,0,1,0),ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day7",c="Frame",a={F2R="1014:6355"},p={Position=UDim2.new(0.553571,0,0,0),Size=UDim2.new(0.446429,0,1,0),ClipsDescendants=true,ZIndex=15,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff4d4d")),ColorSequenceKeypoint.new(0.1408,Color3.fromHex("#ff4d4d")),ColorSequenceKeypoint.new(0.2608,Color3.fromHex("#ffb21a")),ColorSequenceKeypoint.new(0.38,Color3.fromHex("#fff02a")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#3ce15a")),ColorSequenceKeypoint.new(0.62,Color3.fromHex("#2ad8ff")),ColorSequenceKeypoint.new(0.7392,Color3.fromHex("#4d6bff")),ColorSequenceKeypoint.new(0.8592,Color3.fromHex("#d94dff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d94dff"))}),Rotation=58.01}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=1.6,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1014:6356"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=IMG["2ad3da3d"],ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.03904,0,0.042231,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1014:6357"},p={Position=UDim2.new(-0.233333,0,-0.293269,0),Size=UDim2.new(1.466667,0,1.586538,0),ZIndex=2,Image=IMG["799494ab"],ImageTransparency=0.68,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1014:6358"},p={Position=UDim2.new(0,0,0.011005,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1014:6359"},p={Position=UDim2.new(0,0,0.067308,0),Size=UDim2.new(1,0,0.913462,0),ZIndex=4,Image=IMG["b53d9bd2"],ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.013333,0,0.028274,0),Size=UDim2.new(0.973333,0,0.125,0),ZIndex=5,Text="Day 7",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=24,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1014:6360"},p={Position=UDim2.new(0.013333,0,0.024038,0),Size=UDim2.new(0.973333,0,0.125,0),ZIndex=6,Text="Day 7",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=24,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1014:6362"},p={Position=UDim2.new(0.255556,0,0.208019,0),Size=UDim2.new(0.488889,0,0.5,0),ZIndex=7,Image=IMG["9beff004"],ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.008889,0,0.742673,0),Size=UDim2.new(0.982222,0,0.115385,0),ZIndex=8,Text="Legendary Item",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0602,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1014:6363"},p={Position=UDim2.new(0.008889,0,0.736072,0),Size=UDim2.new(0.982222,0,0.115385,0),ZIndex=9,Text="Legendary Item",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0602,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.097778,0,0.858654,0),Size=UDim2.new(0.804444,0,0.115385,0),ZIndex=10,Text="$1.2M/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.1067,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1014:6365"},p={Position=UDim2.new(0.097778,0,0.852053,0),Size=UDim2.new(0.804444,0,0.115385,0),ZIndex=11,Text="$1.2M/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextColor3=Color3.fromHex("#8cff3b"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.833},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#040435"),Thickness=0.1067,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1014:6367"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1014:6368"},p={Position=UDim2.new(0.237778,0,0.216346,0),Size=UDim2.new(0.524444,0,0.567308,0),ZIndex=1,Image=IMG["1cdc016f"],ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Today",c="Frame",a={F2R="1014:6369"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=5.502,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
							{n="TodayTag",c="Frame",a={F2R="1014:6370"},p={Position=UDim2.new(0.195556,0,-0.035221,0),Size=UDim2.new(0.604267,0,0.070428,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
								{n="TodayLabel",c="TextLabel",a={F2R="1014:6371"},p={Position=UDim2.new(0.101,0,0.12506,0),Size=UDim2.new(0.801346,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=9,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
									{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.073,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}},
						{n="Rim",c="Frame",a={F2R="1014:6373"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=14},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=2.2,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
						}},
						{n="Particle_1",c="ImageLabel",a={F2R="1014:6374"},p={Position=UDim2.new(0.126667,0,0.259615,0),Size=UDim2.new(0.053333,0,0.057692,0),ZIndex=15,Image="rbxasset://textures/particles/sparkles_main.dds",ScaleType=Enum.ScaleType.Fit},k={
							{c="UIStroke",p={Color=Color3.fromHex("#ffc21a"),Thickness=1.4,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
						}},
						{n="Particle_2",c="ImageLabel",a={F2R="1014:6375"},p={Position=UDim2.new(0.797778,0,0.1875,0),Size=UDim2.new(0.062222,0,0.067308,0),ZIndex=16,Image="rbxasset://textures/particles/sparkles_main.dds",ScaleType=Enum.ScaleType.Fit},k={
							{c="UIStroke",p={Color=Color3.fromHex("#ffc21a"),Thickness=1.4,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
						}},
						{n="Particle_3",c="ImageLabel",a={F2R="1014:6376"},p={Position=UDim2.new(0.215556,0,0.605769,0),Size=UDim2.new(0.035556,0,0.038462,0),ZIndex=17,Image="rbxasset://textures/particles/sparkles_main.dds",ScaleType=Enum.ScaleType.Fit},k={
							{c="UIStroke",p={Color=Color3.fromHex("#ffc21a"),Thickness=1.4,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
						}},
						{n="Particle_4",c="ImageLabel",a={F2R="1014:6377"},p={Position=UDim2.new(0.835556,0,0.574519,0),Size=UDim2.new(0.04,0,0.043269,0),ZIndex=18,Image="rbxasset://textures/particles/sparkles_main.dds",ScaleType=Enum.ScaleType.Fit},k={
							{c="UIStroke",p={Color=Color3.fromHex("#ffc21a"),Thickness=1.4,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
						}},
						{n="Particle_5",c="ImageLabel",a={F2R="1014:6378"},p={Position=UDim2.new(0.395556,0,0.117788,0),Size=UDim2.new(0.031111,0,0.033654,0),ZIndex=19,Image="rbxasset://textures/particles/sparkles_main.dds",ScaleType=Enum.ScaleType.Fit},k={
							{c="UIStroke",p={Color=Color3.fromHex("#ffc21a"),Thickness=1.4,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
						}},
						{n="Particle_6",c="Frame",a={F2R="1014:6379"},p={Position=UDim2.new(0.693333,0,0.084135,0),Size=UDim2.new(0.022222,0,0.024038,0),ZIndex=20,BackgroundColor3=Color3.fromHex("#ffe680"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_7",c="Frame",a={F2R="1014:6380"},p={Position=UDim2.new(0.117778,0,0.413462,0),Size=UDim2.new(0.017778,0,0.019231,0),ZIndex=21,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_8",c="Frame",a={F2R="1014:6381"},p={Position=UDim2.new(0.88,0,0.391827,0),Size=UDim2.new(0.022222,0,0.024038,0),ZIndex=22,BackgroundColor3=Color3.fromHex("#ffe680"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_9",c="Frame",a={F2R="1014:6382"},p={Position=UDim2.new(0.293333,0,0.737981,0),Size=UDim2.new(0.022222,0,0.024038,0),ZIndex=23,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_10",c="Frame",a={F2R="1014:6383"},p={Position=UDim2.new(0.757778,0,0.730769,0),Size=UDim2.new(0.017778,0,0.019231,0),ZIndex=24,BackgroundColor3=Color3.fromHex("#ffe680"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_11",c="Frame",a={F2R="1014:6384"},p={Position=UDim2.new(0.535556,0,0.076923,0),Size=UDim2.new(0.017778,0,0.019231,0),ZIndex=25,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_12",c="Frame",a={F2R="1014:6385"},p={Position=UDim2.new(0.177778,0,0.141827,0),Size=UDim2.new(0.022222,0,0.024038,0),ZIndex=26,BackgroundColor3=Color3.fromHex("#ffe680"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="RandomBadge",c="Frame",a={F2R="1014:6386"},p={Position=UDim2.new(0.637778,0,0.534942,0),Size=UDim2.new(0.115556,0,0.125,0),ZIndex=27},k={
							{n="Ellipse",c="Frame",a={F2R="1014:6387"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#2a2f4a"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=2,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
							}},
							{n="?",c="TextLabel",a={F2R="1014:6388"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,Text="?",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true}}
						}}
					}}
				}},
				{n="DailyClaimButton",c="TextButton",a={F2R="1014:6389"},p={Position=UDim2.new(0.366667,0,0.806916,0),Size=UDim2.new(0.37037,0,0.165706,0),ZIndex=2},k={
					{n="Lip",c="Frame",a={F2R="1014:6390"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.10948,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=1.877,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
					}},
					{n="Face",c="Frame",a={F2R="1014:6391"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.908696,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.10952,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="1014:6392"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=IMG["48d6dcc4"],ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.13055,0,0.624641,0)}},
						{n="Rim",c="Frame",a={F2R="1014:6393"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10952,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.016,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="1014:6394"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.10948,0)}}
					}},
					{n="ClaimLabel",c="TextLabel",a={F2R="1014:6395"},p={Position=UDim2.new(0.1,0,0.242435,0),Size=UDim2.new(0.8,0,0.423913,0),ZIndex=4,Text="CLAIM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.16,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="F2R_Shadow_StreakLine",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.033333,0,0.860209,0),Size=UDim2.new(0.318519,0,0.061239,0),ZIndex=3,Text="Day 7 in 5 days!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0888,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="StreakLine",c="TextLabel",a={F2R="1014:6397"},p={Position=UDim2.new(0.033333,0,0.857349,0),Size=UDim2.new(0.318519,0,0.061239,0),ZIndex=4,Text="Day 7 in 5 days!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true},k={
					{c="UIStroke",p={Color=Color3.fromHex("#040435"),Thickness=0.0888,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="PlaytimePage",c="Frame",a={F2R="1014:6398"},p={Position=UDim2.new(0,0,0.137907,0),Size=UDim2.new(1,0,0.862112,0),Visible=false,ZIndex=6}},
			{n="CloseButton",c="TextButton",a={F2R="1014:6535"},p={Position=UDim2.new(0.934643,0,0.007457,0),Size=UDim2.new(0.054256,0,0.090988,0),ZIndex=7},k={
				{n="Lip",c="Frame",a={F2R="1014:6536"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.18749,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=1.9,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
				}},
				{n="Face",c="Frame",a={F2R="1014:6537"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875009,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17858,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
					{n="Quilt",c="ImageLabel",a={F2R="1014:6538"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=IMG["48d6dcc4"],ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.905523,0,1.034873,0)}},
					{n="Rim",c="Frame",a={F2R="1014:6539"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17858,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.03,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Shade",c="Frame",a={F2R="1014:6540"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.18749,0)}}
				}},
				{n="LabelShadow",c="TextLabel",a={F2R="1014:6541"},p={Position=UDim2.new(0.187521,0,0.125026,0),Size=UDim2.new(0.624991,0,0.781248,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=20,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1593,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="XLabel",c="TextLabel",a={F2R="1014:6543"},p={Position=UDim2.new(0.187521,0,0.06253,0),Size=UDim2.new(0.624991,0,0.781248,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=20,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1593,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="GiftPage",c="Frame",a={F2R="1014:6545"},p={Position=UDim2.new(0,0,0.137882,0),Size=UDim2.new(1,0,0.862112,0),Visible=false,ZIndex=8}}
		}},
		{n="Tabs",c="Frame",a={F2R="1014:6642"},p={Position=UDim2.new(0.882005,0,0.055715,0),Size=UDim2.new(0.10993,0,0.37362,0),ZIndex=3},k={
			{n="DailyTab",c="Frame",a={F2R="1014:6643"},p={Position=UDim2.new(0,0,0.000008,0),Size=UDim2.new(1,0,0.305182,0),ZIndex=1},k={
				{n="Selected",c="ImageLabel",a={F2R="1014:6644"},p={Position=UDim2.new(0.052977,0,-0.124963,0),Size=UDim2.new(0.900671,0,1.102274,0),ZIndex=1,Image=IMG["ef60b00a"],ScaleType=Enum.ScaleType.Crop}},
				{n="TabIcon",c="ImageLabel",a={F2R="1014:6645"},p={Position=UDim2.new(0.245038,0,0.000025,0),Size=UDim2.new(0.509939,0,0.886382,0),ZIndex=2,Image=IMG["2767bb33"],ScaleType=Enum.ScaleType.Fit}},
				{n="TabLabel",c="TextLabel",a={F2R="1014:6646"},p={Position=UDim2.new(0,0,0.704573,0),Size=UDim2.new(1,0,0.295452,0),ZIndex=3,Text="Daily",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(-0.11553,0),PaddingBottom=UDim.new(0.11553,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1602,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabAlert",c="Frame",a={F2R="1014:6648"},p={Position=UDim2.new(0.723598,0,-0.149042,0),Size=UDim2.new(0.376266,0,0.645641,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a5a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d8091c"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=2.243,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
					{n="Ring",c="Frame",a={F2R="1014:6649"},p={Position=UDim2.new(0.069976,0,0.070014,0),Size=UDim2.new(0.86001,0,0.86001,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.122,Transparency=0.15,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
					}},
					{n="Gloss",c="Frame",a={F2R="1014:6650"},p={Position=UDim2.new(0.119997,0,0.119997,0),Size=UDim2.new(0.300012,0,0.13999,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
					}},
					{n="AlertLabel",c="TextLabel",a={F2R="1014:6651"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(-0.01999,0),PaddingBottom=UDim.new(0.01999,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#590008"),Thickness=0.0727,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="PlaytimeTab",c="Frame",a={F2R="1014:6653"},p={Position=UDim2.new(0,0,0.336409,0),Size=UDim2.new(1,0,0.305182,0),ZIndex=2},k={
				{n="Selected",c="ImageLabel",a={F2R="1014:6654"},p={Position=UDim2.new(0.052977,0,-0.125037,0),Size=UDim2.new(0.900671,0,1.102274,0),Visible=false,ZIndex=1,Image=IMG["ef60b00a"],ScaleType=Enum.ScaleType.Crop}},
				{n="TabIcon",c="ImageLabel",a={F2R="1014:6655"},p={Position=UDim2.new(0.245038,0,-0.000025,0),Size=UDim2.new(0.509939,0,0.886382,0),ZIndex=2,Image=IMG["fa2b4317"],ScaleType=Enum.ScaleType.Fit}},
				{n="TabLabel",c="TextLabel",a={F2R="1014:6656"},p={Position=UDim2.new(0,0,0.704523,0),Size=UDim2.new(1,0,0.295452,0),ZIndex=3,Text="Playtime",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(-0.11553,0),PaddingBottom=UDim.new(0.11553,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1602,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabAlert",c="Frame",a={F2R="1014:6658"},p={Position=UDim2.new(0.723598,0,-0.149042,0),Size=UDim2.new(0.376266,0,0.645641,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a5a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d8091c"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=2.243,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
					{n="Ring",c="Frame",a={F2R="1014:6659"},p={Position=UDim2.new(0.069976,0,0.070014,0),Size=UDim2.new(0.86001,0,0.86001,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.122,Transparency=0.15,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
					}},
					{n="Gloss",c="Frame",a={F2R="1014:6660"},p={Position=UDim2.new(0.119997,0,0.119997,0),Size=UDim2.new(0.300012,0,0.13999,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
					}},
					{n="AlertLabel",c="TextLabel",a={F2R="1014:6661"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(-0.01999,0),PaddingBottom=UDim.new(0.01999,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#590008"),Thickness=0.0727,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="GiftTab",c="Frame",a={F2R="1014:6663"},p={Position=UDim2.new(0,0,0.672735,0),Size=UDim2.new(1,0,0.305182,0),ZIndex=3},k={
				{n="Selected",c="ImageLabel",a={F2R="1014:6664"},p={Position=UDim2.new(0.052977,0,-0.125012,0),Size=UDim2.new(0.900671,0,1.102274,0),Visible=false,ZIndex=1,Image=IMG["ef60b00a"],ScaleType=Enum.ScaleType.Crop}},
				{n="TabIcon",c="ImageLabel",a={F2R="1014:6665"},p={Position=UDim2.new(0.245038,0,0,0),Size=UDim2.new(0.509939,0,0.886382,0),ZIndex=2,Image=IMG["8a4b0198"],ScaleType=Enum.ScaleType.Fit}},
				{n="TabLabel",c="TextLabel",a={F2R="1014:6666"},p={Position=UDim2.new(0,0,0.704548,0),Size=UDim2.new(1,0,0.295452,0),ZIndex=3,Text="Free Gift",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(-0.11553,0),PaddingBottom=UDim.new(0.11553,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1602,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabAlert",c="Frame",a={F2R="1014:6668"},p={Position=UDim2.new(0.723598,0,-0.149042,0),Size=UDim2.new(0.376266,0,0.645641,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a5a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d8091c"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=2.243,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}},
					{n="Ring",c="Frame",a={F2R="1014:6669"},p={Position=UDim2.new(0.069976,0,0.070014,0),Size=UDim2.new(0.86001,0,0.86001,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=1.122,Transparency=0.15,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.FixedSize}}
					}},
					{n="Gloss",c="Frame",a={F2R="1014:6670"},p={Position=UDim2.new(0.119997,0,0.119997,0),Size=UDim2.new(0.300012,0,0.13999,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
					}},
					{n="AlertLabel",c="TextLabel",a={F2R="1014:6671"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(-0.01999,0),PaddingBottom=UDim.new(0.01999,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#590008"),Thickness=0.0727,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	for _, s in SPEC do
		build(s, gui)
	end
	gui.Parent = StarterGui
	print(`[F2R] {SCREEN} construit : {total} instances, Enabled = false. Images sans ID : {if #missing == 0 then "aucune" else table.concat(missing, ", ")}`)
	if #missing > 0 then
		warn("[F2R] publier ces images (data/images/<clé>.png) puis remplir IMG, sinon elles restent vides.")
	end
end

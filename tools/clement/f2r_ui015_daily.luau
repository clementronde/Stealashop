--!nonstrict
-- f2r_ui015_daily.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 1094:4549 « v22 Daily 844 (images d'argent de la boutique, speed avec l'argent) » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_Rewards_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_Rewards_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_Daily, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   0a8c80d1 : Icon 512x512 -> data/images/0a8c80d1.png
--   3f94caf2 : Studs -> data/images/3f94caf2.png (calque caché : inutile)
--   e74d949c : Icon 512x512 -> data/images/e74d949c.png
--   etoile4 : Particle_1, Particle_2, Particle_3, Particle_4, Particle_5 256x256 -> data/images/etoile4.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   1cdc016f = rbxassetid://109112540374717 : coche verte (CheckIcon) (DEV Day1.Claimed.CheckIcon)
--   2767bb33 = rbxassetid://111068746694124 : icône d'onglet Daily (UI_Icon_Calendar) (DEV Tabs.DailyTab.TabIcon)
--   2ad3da3d = rbxassetid://106796926466727 : Pattern (motif de points, tuile) (Decal 120051321046632 -> Texture (lot 19, PreloadAsync Success))
--   3051a4c9 = rbxassetid://76905082886646 : UI_Icon_Daily_Z3Box (caisse zone 3, Day2) (Decal 130444952867875 -> Texture (lot 19) ; PNG de data/images venu du fichier d'art (calque Figma corrompu))
--   3416a49c = rbxassetid://114903617420676 : basket rouge UI_Icon_SpeedBoost (SpeedIcon) (boutique Robux (v8.6, page Actuel), ID lu sur UI_RobuxShop_v2.Root.Window.List.Content.BoostsSection.Grid.Preview_1.ImageStack (DEV, lecture seule) ; déjà dans le jeu : Speed_2 ; même ID que UI_Icon_SpeedBoost)
--   48d6dcc4 = rbxassetid://113386846132929 : Quilt (motif de CLAIM et de la croix) (Decal 75195276960665 -> Texture (lot 19))
--   765a8148 = rbxassetid://137100581185838 : pile de billets, Cash x4 (Day3) (boutique Robux (v8.6, page Actuel), ID lu sur UI_RobuxShop_v2.Root.Window.List.Content.BoostsSection.Grid.Preview_1.ImageStack (DEV, lecture seule) ; déjà dans le jeu : Cash_4)
--   799494ab = rbxassetid://86335180426773 : Rays (rayons) (Decal 138431340184143 -> Texture (lot 19))
--   8a4b0198 = rbxassetid://76202664011512 : icône d'onglet Free Gift (DEV Tabs.GiftTab.TabIcon ; ui013_cadeau_groupe.luau)
--   9beff004 = rbxassetid://99920440823806 : couronne (Day7) (DEV Day7.Icon ; à vérifier : même image que la couronne de la maquette)
--   a4a554c0 = rbxassetid://126870071895711 : liasse, Cash x2 (Day1) (boutique Robux (v8.6, page Actuel), ID lu sur UI_RobuxShop_v2.Root.Window.List.Content.BoostsSection.Grid.Preview_1.ImageStack (DEV, lecture seule) ; déjà dans le jeu : Cash_2)
--   b53d9bd2 = rbxassetid://130850617844067 : lueur ronde (Glow) (DEV Day1.Glow (teintée par ImageColor3) ; à vérifier : même image que la maquette)
--   ef60b00a = rbxassetid://132077615745345 : Selected (onglet choisi) (Decal 105718417420872 -> Texture (lot 19))
--   f53d7292 = rbxassetid://133718146413524 : coffre de billets, Cash x8 (Day6) (boutique Robux (v8.6, page Actuel), ID lu sur UI_RobuxShop_v2.Root.Window.List.Content.BoostsSection.Grid.Preview_1.ImageStack (DEV, lecture seule) ; déjà dans le jeu : Cash_8)
--   fa2b4317 = rbxassetid://95075762072413 : icône d'onglet Playtime (DEV Tabs.PlaytimeTab.TabIcon)
--
local DRY_RUN = true

local SCREEN = "UI_Rewards_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_Daily"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui015_daily.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui015_daily.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["1cdc016f"] = "rbxassetid://109112540374717", -- CheckIcon
	["2767bb33"] = "rbxassetid://111068746694124", -- TabIcon
	["2ad3da3d"] = "rbxassetid://106796926466727", -- Pattern
	["3051a4c9"] = "rbxassetid://76905082886646", -- Icon
	["3416a49c"] = "rbxassetid://114903617420676", -- SpeedIcon
	["48d6dcc4"] = "rbxassetid://113386846132929", -- Quilt
	["765a8148"] = "rbxassetid://137100581185838", -- Icon
	["799494ab"] = "rbxassetid://86335180426773", -- Rays
	["8a4b0198"] = "rbxassetid://76202664011512", -- TabIcon
	["9beff004"] = "rbxassetid://99920440823806", -- Icon
	["a4a554c0"] = "rbxassetid://126870071895711", -- Icon
	["b53d9bd2"] = "rbxassetid://130850617844067", -- Glow
	["ef60b00a"] = "rbxassetid://132077615745345", -- Selected
	["f53d7292"] = "rbxassetid://133718146413524", -- Icon
	["fa2b4317"] = "rbxassetid://95075762072413", -- TabIcon
}
local DECALS = {
	["0a8c80d1"] = "", -- Icon
	["3f94caf2"] = "", -- Studs (caché dans la maquette)
	["e74d949c"] = "", -- Icon
	["etoile4"] = "", -- Particle_1, Particle_2, Particle_3, Particle_4, Particle_5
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
	{n="Root",c="Frame",a={F2R="1094:4550"},p={Position=UDim2.new(0.499289,0,0.545256,0),Size=UDim2.new(0.745024,0,0.905897,0),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=1},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=1.77979,DominantAxis=Enum.DominantAxis.Width}},
		{n="WindowShadow",c="Frame",a={F2R="1094:4551"},p={Position=UDim2.new(0.016015,0,0.050529,0),Size=UDim2.new(0.858779,0,0.911407,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
		{n="Window",c="Frame",a={F2R="1094:4552"},p={Position=UDim2.new(0.016015,0,0.041461,0),Size=UDim2.new(0.858779,0,0.911407,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=0.00509,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="Studs",c="ImageLabel",a={F2R="1094:4553"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.919255,0),Visible=false,ZIndex=1,Image=(IMG["3f94caf2"] or ""),ImageTransparency=0.994,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.441,0,0.441,0)}},
			{n="InnerLine",c="Frame",a={F2R="1094:4554"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
				{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.0017,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="F2R_Shadow_Header",c="Frame",a={F2R=""},p={Position=UDim2.new(-0.017802,0,-0.012795,0),Size=UDim2.new(1.035522,0,0.150696,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0577,0)}}
			}},
			{n="Header",c="Frame",a={F2R="1094:4555"},p={Position=UDim2.new(-0.017802,0,-0.022745,0),Size=UDim2.new(1.035522,0,0.150696,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0577,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff7ac8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0388f"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.00409,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005007,0,0,0),Size=UDim2.new(0.989986,0,0.047173,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.65}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005007,0,0.943389,0),Size=UDim2.new(0.989986,0,0.056611,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.78}},
				{n="HeaderFill",c="Frame",a={F2R="1094:4556"},p={Position=UDim2.new(0,0,0.424573,0),Size=UDim2.new(0.965618,0,0.424532,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f059ac")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0388f"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.00254,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Studs",c="ImageLabel",a={F2R="1094:4557"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.965618,0,0.849064,0),Visible=false,ZIndex=4,Image=(IMG["3f94caf2"] or ""),ImageTransparency=0.6,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.425,0,0.425,0)}},
				{n="Gloss",c="Frame",a={F2R="1094:4558"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.965618,0,0.849064,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.0007,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.4401,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.51,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.53,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5599,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.7097,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.8295,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9993,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=2.32,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.0007,1),NumberSequenceKeypoint.new(0.4401,1),NumberSequenceKeypoint.new(0.51,0.78),NumberSequenceKeypoint.new(0.53,1),NumberSequenceKeypoint.new(0.5599,0.82),NumberSequenceKeypoint.new(0.7097,1),NumberSequenceKeypoint.new(0.8295,0.86),NumberSequenceKeypoint.new(0.9993,1),NumberSequenceKeypoint.new(1,1)})}}
				}},
				{n="HeaderLine",c="Frame",a={F2R="1094:4559"},p={Position=UDim2.new(0,0,0.811372,0),Size=UDim2.new(0.965618,0,0.037734,0),Visible=false,ZIndex=6,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.041752,0,0.248578,0),Size=UDim2.new(0.211023,0,0.556426,0),ZIndex=7,Text="Rewards",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#1b1b24"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.014},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.03044,0),PaddingBottom=UDim.new(0.03044,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1094:4560"},p={Position=UDim2.new(0.041752,0,0.215605,0),Size=UDim2.new(0.211023,0,0.556426,0),ZIndex=8,Text="Rewards",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.014},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.03044,0),PaddingBottom=UDim.new(0.03044,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e3e9f2"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_UpdateCountdown",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.53746,0,0.273926,0),Size=UDim2.new(0.362665,0,0.481143,0),ZIndex=9,Text="NEXT UPDATE IN 2d 04h",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#3f3103"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.172},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0.05151,0),PaddingRight=UDim.new(0.04782,0),PaddingTop=UDim.new(0.16547,0),PaddingBottom=UDim.new(0.16534,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#3f3103"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="UpdateCountdown",c="TextLabel",a={F2R="1094:4562"},p={Position=UDim2.new(0.53746,0,0.255564,0),Size=UDim2.new(0.362665,0,0.481143,0),ZIndex=10,BackgroundColor3=Color3.fromHex("#0d0f17"),BackgroundTransparency=0.15,Text="NEXT UPDATE IN 2d 04h",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffd23a"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.172},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0.05151,0),PaddingRight=UDim.new(0.04782,0),PaddingTop=UDim.new(0.16547,0),PaddingBottom=UDim.new(0.16534,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00686,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{c="UIStroke",p={Color=Color3.fromHex("#3f3103"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="DailyPage",c="Frame",a={F2R="1094:4564"},p={Position=UDim2.new(0,0,0.137907,0),Size=UDim2.new(1,0,0.862112,0),ZIndex=5},k={
				{n="Streak",c="Frame",a={F2R="1094:4565"},p={Position=UDim2.new(0.033333,0,0.028818,0),Size=UDim2.new(0.933333,0,0.74928,0),ZIndex=1},k={
					{n="F2R_Shadow_Day1",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.011005,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day1",c="Frame",a={F2R="1094:4566",Gleam="Loop"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6cbd4")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#b0b7c3")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4567"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4568",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4569"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4570"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="Day 1",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4571"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="Day 1",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4573"},p={Position=UDim2.new(0.188235,0,0.235,0),Size=UDim2.new(0.470588,0,0.4,0),ZIndex=7,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1094:4998"},p={Position=UDim2.new(0.6,0,0.44,0),Size=UDim2.new(0.282353,0,0.24,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.714278,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=9,Text="5 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4574"},p={Position=UDim2.new(0.023529,0,0.705118,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=10,Text="5 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.814278,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=11,Text="+5 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1094:4999"},p={Position=UDim2.new(0.023529,0,0.805118,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=12,Text="+5 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=13,Text="$75M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4576"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$75M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1094:4578"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=15,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1094:4579"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1094:4584"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=16},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Day1",c="Frame",a={F2R="1094:4580"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),Visible=false,ZIndex=3},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1094:4581"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02097,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4582"},p={Position=UDim2.new(0.097904,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Day2",c="Frame",a={F2R=""},p={Position=UDim2.new(0.184524,0,0.011005,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day2",c="Frame",a={F2R="1094:4585",Gleam="Loop"},p={Position=UDim2.new(0.184524,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#69e9ae")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2fe08f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4586"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4587",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4588"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4589"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="Day 2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4590"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="Day 2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4592"},p={Position=UDim2.new(0.252353,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=(IMG["3051a4c9"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.57194,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=8,Text="Zone 3\nbox",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4593"},p={Position=UDim2.new(0.111765,0,0.56278,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=9,Text="Zone 3\nbox",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71916,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: ≈$150M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4595"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: ≈$150M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1094:4597"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1094:4598"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1094:4603"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Day2",c="Frame",a={F2R="1094:4599"},p={Position=UDim2.new(0.184524,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),Visible=false,ZIndex=6},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1094:4600"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02097,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4601"},p={Position=UDim2.new(0.097904,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Day3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.363597,0,-0.013207,0),Size=UDim2.new(0.179552,0,0.507183,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#ffe14a"),BackgroundTransparency=0}},
					{n="F2R_Shadow_Day3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.369048,0,0.011005,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day3",c="Frame",a={F2R="1094:4604",Gleam="Loop"},p={Position=UDim2.new(0.369048,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=9,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#69b7ff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2f9bff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4605"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4606",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4607"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4608"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="Day 3",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4609"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="Day 3",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4611"},p={Position=UDim2.new(0.158824,0,0.21,0),Size=UDim2.new(0.529412,0,0.45,0),ZIndex=7,Image=(IMG["765a8148"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1094:5001"},p={Position=UDim2.new(0.6,0,0.44,0),Size=UDim2.new(0.282353,0,0.24,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.714278,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=9,Text="15 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4612"},p={Position=UDim2.new(0.023529,0,0.705118,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=10,Text="15 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.814278,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=11,Text="+15 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1094:5002"},p={Position=UDim2.new(0.023529,0,0.805118,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=12,Text="+15 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=13,Text="$225M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4614"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$225M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1094:4616"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=15,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1094:4617"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1094:4622"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=16},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Day3",c="Frame",a={F2R="1094:4618"},p={Position=UDim2.new(0.369048,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=10},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1094:4619"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02097,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4620"},p={Position=UDim2.new(0.097904,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Day4",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.530236,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day4",c="Frame",a={F2R="1094:4623",Gleam="Loop"},p={Position=UDim2.new(0,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=12,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c085f9")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a855f7")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8342c1"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4624"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4625",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4626"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4627"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="Day 4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4628"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="Day 4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4630"},p={Position=UDim2.new(0.252353,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=(IMG["0a8c80d1"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.57194,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=8,Text="Premium\nbox",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4631"},p={Position=UDim2.new(0.111765,0,0.56278,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=9,Text="Premium\nbox",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71916,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: ≈$300M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4633"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: ≈$300M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1094:4635"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1094:4636"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1094:4641"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Day4",c="Frame",a={F2R="1094:4637"},p={Position=UDim2.new(0,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),Visible=false,ZIndex=13},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1094:4638"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02097,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4639"},p={Position=UDim2.new(0.097904,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Day5",c="Frame",a={F2R=""},p={Position=UDim2.new(0.184524,0,0.530236,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day5",c="Frame",a={F2R="1094:4642",Gleam="Loop"},p={Position=UDim2.new(0.184524,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=15,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd35a")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c79714"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4643"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4644",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4645"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4646"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="Day 5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4647"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="Day 5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4649"},p={Position=UDim2.new(0.252353,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=(IMG["e74d949c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.57206,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=8,Text="Sledge\nhammer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4650"},p={Position=UDim2.new(0.111765,0,0.56328,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=9,Text="Sledge\nhammer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71878,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: $400M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4652"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: $400M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1094:4654"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1094:4655"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1094:4660"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Day5",c="Frame",a={F2R="1094:4656"},p={Position=UDim2.new(0.184524,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),Visible=false,ZIndex=16},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1094:4657"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02097,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4658"},p={Position=UDim2.new(0.097904,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Day6",c="Frame",a={F2R=""},p={Position=UDim2.new(0.369048,0,0.530236,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=17,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day6",c="Frame",a={F2R="1094:4661",Gleam="Loop"},p={Position=UDim2.new(0.369048,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff728a")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ff3b5c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c72e48"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4662"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4663",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4664"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4665"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="Day 6",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4666"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="Day 6",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4668"},p={Position=UDim2.new(0.129412,0,0.185,0),Size=UDim2.new(0.588235,0,0.5,0),ZIndex=7,Image=(IMG["f53d7292"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1094:5004"},p={Position=UDim2.new(0.6,0,0.44,0),Size=UDim2.new(0.282353,0,0.24,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.714278,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=9,Text="30 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4669"},p={Position=UDim2.new(0.023529,0,0.705118,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=10,Text="30 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.814278,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=11,Text="+30 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1094:5005"},p={Position=UDim2.new(0.023529,0,0.805118,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=12,Text="+30 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=13,Text="$450M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4671"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$450M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1094:4673"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=15,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1094:4674"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1094:4679"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=16},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Day6",c="Frame",a={F2R="1094:4675"},p={Position=UDim2.new(0.369048,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),Visible=false,ZIndex=19},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1094:4676"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02097,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4677"},p={Position=UDim2.new(0.097904,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Day7",c="Frame",a={F2R=""},p={Position=UDim2.new(0.553571,0,0.011005,0),Size=UDim2.new(0.446429,0,1,0),ZIndex=20,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day7",c="Frame",a={F2R="1094:4680",Gleam="Loop"},p={Position=UDim2.new(0.553571,0,0,0),Size=UDim2.new(0.446429,0,1,0),ClipsDescendants=true,ZIndex=21,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff4d4d")),ColorSequenceKeypoint.new(0.1408,Color3.fromHex("#ff4d4d")),ColorSequenceKeypoint.new(0.2608,Color3.fromHex("#ffb21a")),ColorSequenceKeypoint.new(0.38,Color3.fromHex("#fff02a")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#3ce15a")),ColorSequenceKeypoint.new(0.62,Color3.fromHex("#2ad8ff")),ColorSequenceKeypoint.new(0.7392,Color3.fromHex("#4d6bff")),ColorSequenceKeypoint.new(0.8592,Color3.fromHex("#d94dff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d94dff"))}),Rotation=58.01}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00711,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4681"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.03904,0,0.042231,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4682",FigmaSpin=true,SpinSpeed=12},p={Position=UDim2.new(-0.233333,0,-0.293269,0),Size=UDim2.new(1.466667,0,1.586538,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.68,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4683"},p={Position=UDim2.new(0,0,0.011005,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4684"},p={Position=UDim2.new(0,0,0.067308,0),Size=UDim2.new(1,0,0.913462,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.013333,0,0.023987,0),Size=UDim2.new(0.973333,0,0.133574,0),ZIndex=5,Text="Day 7",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.992},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0321,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4685"},p={Position=UDim2.new(0.013333,0,0.019751,0),Size=UDim2.new(0.973333,0,0.133574,0),ZIndex=6,Text="Day 7",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.992},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0321,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4687",Idle="Wiggle"},p={Position=UDim2.new(0.255556,0,0.208019,0),Size=UDim2.new(0.488889,0,0.5,0),ZIndex=7,Image=(IMG["9beff004"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.008889,0,0.742673,0),Size=UDim2.new(0.982222,0,0.115385,0),ZIndex=8,Text="Legendary Item",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.04177,0),PaddingBottom=UDim.new(0.04177,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.052,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4688"},p={Position=UDim2.new(0.008889,0,0.736072,0),Size=UDim2.new(0.982222,0,0.115385,0),ZIndex=9,Text="Legendary Item",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.04177,0),PaddingBottom=UDim.new(0.04177,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.052,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.097778,0,0.858654,0),Size=UDim2.new(0.804444,0,0.115385,0),ZIndex=10,Text="$1.2M/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.021},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.13824,0),PaddingBottom=UDim.new(0.13824,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4690"},p={Position=UDim2.new(0.097778,0,0.852053,0),Size=UDim2.new(0.804444,0,0.115385,0),ZIndex=11,Text="$1.2M/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#8cff3b"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.021},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.13824,0),PaddingBottom=UDim.new(0.13824,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#040435"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1094:4692"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1094:4693"},p={Position=UDim2.new(0.237778,0,0.216346,0),Size=UDim2.new(0.524444,0,0.567308,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1094:4698"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00978,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Particle_1",c="ImageLabel",a={F2R="1094:4699",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.126667,0,0.259615,0),Size=UDim2.new(0.053333,0,0.057692,0),ZIndex=14,Image=(IMG["etoile4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Particle_2",c="ImageLabel",a={F2R="1094:4700",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.797778,0,0.1875,0),Size=UDim2.new(0.062222,0,0.067308,0),ZIndex=15,Image=(IMG["etoile4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Particle_3",c="ImageLabel",a={F2R="1094:4701",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.215556,0,0.605769,0),Size=UDim2.new(0.035556,0,0.038462,0),ZIndex=16,Image=(IMG["etoile4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Particle_4",c="ImageLabel",a={F2R="1094:4702",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.835556,0,0.574519,0),Size=UDim2.new(0.04,0,0.043269,0),ZIndex=17,Image=(IMG["etoile4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Particle_5",c="ImageLabel",a={F2R="1094:4703",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.395556,0,0.117788,0),Size=UDim2.new(0.031111,0,0.033654,0),ZIndex=18,Image=(IMG["etoile4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Particle_6",c="Frame",a={F2R="1094:4704",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.693333,0,0.084135,0),Size=UDim2.new(0.022222,0,0.024038,0),ZIndex=19,BackgroundColor3=Color3.fromHex("#ffe680"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_7",c="Frame",a={F2R="1094:4705",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.117778,0,0.413462,0),Size=UDim2.new(0.017778,0,0.019231,0),ZIndex=20,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_8",c="Frame",a={F2R="1094:4706",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.88,0,0.391827,0),Size=UDim2.new(0.022222,0,0.024038,0),ZIndex=21,BackgroundColor3=Color3.fromHex("#ffe680"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_9",c="Frame",a={F2R="1094:4707",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.293333,0,0.737981,0),Size=UDim2.new(0.022222,0,0.024038,0),ZIndex=22,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_10",c="Frame",a={F2R="1094:4708",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.757778,0,0.730769,0),Size=UDim2.new(0.017778,0,0.019231,0),ZIndex=23,BackgroundColor3=Color3.fromHex("#ffe680"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_11",c="Frame",a={F2R="1094:4709",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.535556,0,0.076923,0),Size=UDim2.new(0.017778,0,0.019231,0),ZIndex=24,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_12",c="Frame",a={F2R="1094:4710",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.177778,0,0.141827,0),Size=UDim2.new(0.022222,0,0.024038,0),ZIndex=25,BackgroundColor3=Color3.fromHex("#ffe680"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="RandomBadge",c="Frame",a={F2R="1094:4711"},p={Position=UDim2.new(0.637778,0,0.534942,0),Size=UDim2.new(0.115556,0,0.125,0),ZIndex=26},k={
							{n="Ellipse",c="Frame",a={F2R="1094:4712"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#2a2f4a"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.07692,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="?",c="TextLabel",a={F2R="1094:4713"},p={Position=UDim2.new(0,0,0.121539,0),Size=UDim2.new(1,0,0.756922,0),ZIndex=2,Text="?",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=20,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.199}}
						}}
					}},
					{n="Today_Day7",c="Frame",a={F2R="1094:4694"},p={Position=UDim2.new(0.553571,0,0,0),Size=UDim2.new(0.446429,0,1,0),Visible=false,ZIndex=22},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.02445,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1094:4695"},p={Position=UDim2.new(0.195556,0,-0.035221,0),Size=UDim2.new(0.604267,0,0.070428,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.0101,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4696"},p={Position=UDim2.new(0.101008,0,0.12506,0),Size=UDim2.new(0.801346,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}}
				}},
				{n="DailyClaimButton",c="TextButton",a={F2R="1094:4714"},p={Position=UDim2.new(0.366667,0,0.806916,0),Size=UDim2.new(0.37037,0,0.165706,0),ZIndex=2},k={
					{n="Lip",c="Frame",a={F2R="1094:4715"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.10948,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.00938,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="1094:4716",Gleam="Loop"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.908696,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.10952,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="1094:4717"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.13055,0,0.624641,0)}},
						{n="Rim",c="Frame",a={F2R="1094:4718"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10952,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.00508,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="1094:4719"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.10948,0)}}
					}},
					{n="ClaimLabel",c="TextLabel",a={F2R="1094:4720"},p={Position=UDim2.new(0.1,0,0.242435,0),Size=UDim2.new(0.8,0,0.423913,0),ZIndex=4,Text="CLAIM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.181},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.02014,0),PaddingBottom=UDim.new(0.02127,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.136,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="F2R_Shadow_StreakLine",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.033333,0,0.860209,0),Size=UDim2.new(0.318519,0,0.056298,0),ZIndex=3,Text="Day 7 in 5 days!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0749,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="StreakLine",c="TextLabel",a={F2R="1094:4722"},p={Position=UDim2.new(0.033333,0,0.857349,0),Size=UDim2.new(0.318519,0,0.056298,0),ZIndex=4,Text="Day 7 in 5 days!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#040435"),Thickness=0.0749,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="PlaytimePage",c="Frame",a={F2R="1094:4723"},p={Position=UDim2.new(0,0,0.137907,0),Size=UDim2.new(1,0,0.862112,0),Visible=false,ZIndex=6}},
			{n="CloseButton",c="TextButton",a={F2R="1094:4860"},p={Position=UDim2.new(0.940441,0,-0.001649,0),Size=UDim2.new(0.0647,0,0.108503,0),ZIndex=7},k={
				{n="Lip",c="Frame",a={F2R="1094:4861"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06483,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Face",c="Frame",a={F2R="1094:4862"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874979,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
					{n="Quilt",c="ImageLabel",a={F2R="1094:4863"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.905604,0,1.035002,0)}},
					{n="Rim",c="Frame",a={F2R="1094:4864"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03515,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Shade",c="Frame",a={F2R="1094:4865"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}}
				}},
				{n="LabelShadow",c="TextLabel",a={F2R="1094:4866"},p={Position=UDim2.new(0.187504,0,0.125021,0),Size=UDim2.new(0.624993,0,0.781241,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.19},k={
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="XLabel",c="TextLabel",a={F2R="1094:4868"},p={Position=UDim2.new(0.187504,0,0.062511,0),Size=UDim2.new(0.624993,0,0.781241,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.19},k={
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="GiftPage",c="Frame",a={F2R="1094:4870"},p={Position=UDim2.new(0,0,0.137882,0),Size=UDim2.new(1,0,0.862112,0),Visible=false,ZIndex=8}}
		}},
		{n="Tabs",c="Frame",a={F2R="1094:4967"},p={Position=UDim2.new(0.882004,0,0.055715,0),Size=UDim2.new(0.10993,0,0.37362,0),ZIndex=3},k={
			{n="DailyTab",c="Frame",a={F2R="1094:4968"},p={Position=UDim2.new(0,0,0.000008,0),Size=UDim2.new(1,0,0.305182,0),ZIndex=1},k={
				{n="Selected",c="ImageLabel",a={F2R="1094:4969"},p={Position=UDim2.new(0.052977,0,-0.124963,0),Size=UDim2.new(0.900671,0,1.102274,0),ZIndex=1,Image=(IMG["ef60b00a"] or ""),ScaleType=Enum.ScaleType.Crop}},
				{n="TabIcon",c="ImageLabel",a={F2R="1094:4970"},p={Position=UDim2.new(0.245038,0,0.000025,0),Size=UDim2.new(0.509939,0,0.886382,0),ZIndex=2,Image=(IMG["2767bb33"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="TabLabel",c="TextLabel",a={F2R="1094:4971"},p={Position=UDim2.new(0,0,0.652928,0),Size=UDim2.new(1,0,0.330477,0),ZIndex=3,Text="Daily",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.229},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1239,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabAlert",c="Frame",a={F2R="1094:4973",Idle="Wiggle"},p={Position=UDim2.new(0.723598,0,-0.149042,0),Size=UDim2.new(0.376266,0,0.645641,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a5a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d8091c"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.08624,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Ring",c="Frame",a={F2R="1094:4974"},p={Position=UDim2.new(0.070014,0,0.070014,0),Size=UDim2.new(0.86001,0,0.86001,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05016,Transparency=0.15,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Gloss",c="Frame",a={F2R="1094:4975"},p={Position=UDim2.new(0.119997,0,0.119997,0),Size=UDim2.new(0.300012,0,0.13999,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
					}},
					{n="AlertLabel",c="TextLabel",a={F2R="1094:4976"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.215},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.05167,0),PaddingBottom=UDim.new(0.09166,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#590008"),Thickness=0.0636,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="PlaytimeTab",c="Frame",a={F2R="1094:4978"},p={Position=UDim2.new(0,0,0.336409,0),Size=UDim2.new(1,0,0.305182,0),ZIndex=2},k={
				{n="Selected",c="ImageLabel",a={F2R="1094:4979"},p={Position=UDim2.new(0.052977,0,-0.125037,0),Size=UDim2.new(0.900671,0,1.102274,0),Visible=false,ZIndex=1,Image=(IMG["ef60b00a"] or ""),ScaleType=Enum.ScaleType.Crop}},
				{n="TabIcon",c="ImageLabel",a={F2R="1094:4980"},p={Position=UDim2.new(0.245038,0,-0.000025,0),Size=UDim2.new(0.509939,0,0.886382,0),ZIndex=2,Image=(IMG["fa2b4317"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="TabLabel",c="TextLabel",a={F2R="1094:4981"},p={Position=UDim2.new(0,0,0.652878,0),Size=UDim2.new(1,0,0.330477,0),ZIndex=3,Text="Playtime",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.229},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1239,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabAlert",c="Frame",a={F2R="1094:4983",Idle="Wiggle"},p={Position=UDim2.new(0.723598,0,-0.149042,0),Size=UDim2.new(0.376266,0,0.645641,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a5a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d8091c"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.08624,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Ring",c="Frame",a={F2R="1094:4984"},p={Position=UDim2.new(0.070014,0,0.070014,0),Size=UDim2.new(0.86001,0,0.86001,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05016,Transparency=0.15,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Gloss",c="Frame",a={F2R="1094:4985"},p={Position=UDim2.new(0.119997,0,0.119997,0),Size=UDim2.new(0.300012,0,0.13999,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
					}},
					{n="AlertLabel",c="TextLabel",a={F2R="1094:4986"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.215},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.05167,0),PaddingBottom=UDim.new(0.09166,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#590008"),Thickness=0.0636,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="GiftTab",c="Frame",a={F2R="1094:4988"},p={Position=UDim2.new(0,0,0.672735,0),Size=UDim2.new(1,0,0.305182,0),ZIndex=3},k={
				{n="Selected",c="ImageLabel",a={F2R="1094:4989"},p={Position=UDim2.new(0.052977,0,-0.125012,0),Size=UDim2.new(0.900671,0,1.102274,0),Visible=false,ZIndex=1,Image=(IMG["ef60b00a"] or ""),ScaleType=Enum.ScaleType.Crop}},
				{n="TabIcon",c="ImageLabel",a={F2R="1094:4990"},p={Position=UDim2.new(0.245038,0,0,0),Size=UDim2.new(0.509939,0,0.886382,0),ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="TabLabel",c="TextLabel",a={F2R="1094:4991"},p={Position=UDim2.new(0,0,0.652903,0),Size=UDim2.new(1,0,0.330477,0),ZIndex=3,Text="Free Gift",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.229},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1239,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabAlert",c="Frame",a={F2R="1094:4993",Idle="Wiggle"},p={Position=UDim2.new(0.723598,0,-0.149042,0),Size=UDim2.new(0.376266,0,0.645641,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a5a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d8091c"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.08624,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Ring",c="Frame",a={F2R="1094:4994"},p={Position=UDim2.new(0.070014,0,0.070014,0),Size=UDim2.new(0.86001,0,0.86001,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05016,Transparency=0.15,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Gloss",c="Frame",a={F2R="1094:4995"},p={Position=UDim2.new(0.119997,0,0.119997,0),Size=UDim2.new(0.300012,0,0.13999,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
					}},
					{n="AlertLabel",c="TextLabel",a={F2R="1094:4996"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.215},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.05167,0),PaddingBottom=UDim.new(0.09166,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#590008"),Thickness=0.0636,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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

--!nonstrict
-- f2r_ui015_playtime.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 1103:4549 « v23 Playtime 844 (recette du Daily v22) » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_Rewards_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_Rewards_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_Daily, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   3f94caf2 : Studs -> data/images/3f94caf2.png (calque caché : inutile)
--   etoile4 : Particle_1, Particle_2, Particle_3, Particle_4, Particle_5 256x256 -> data/images/etoile4.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   1cdc016f = rbxassetid://109112540374717 : coche verte (CheckIcon) (DEV Day1.Claimed.CheckIcon)
--   2767bb33 = rbxassetid://111068746694124 : icône d'onglet Daily (UI_Icon_Calendar) (DEV Tabs.DailyTab.TabIcon)
--   2ad3da3d = rbxassetid://106796926466727 : Pattern (motif de points, tuile) (Decal 120051321046632 -> Texture (lot 19, PreloadAsync Success))
--   3416a49c = rbxassetid://114903617420676 : basket rouge UI_Icon_SpeedBoost (SpeedIcon) (boutique Robux (v8.6, page Actuel), ID lu sur UI_RobuxShop_v2.Root.Window.List.Content.BoostsSection.Grid.Preview_1.ImageStack (DEV, lecture seule) ; déjà dans le jeu : Speed_2 ; même ID que UI_Icon_SpeedBoost)
--   3b8357ad = rbxassetid://123386984775846 : caisse 15 min (Zone box) (DEV, StarterGui.UI_Rewards.Root.Window.PlaytimePage.List.Preview_3.Icon.Image (lecture seule, déjà dans le jeu))
--   48d6dcc4 = rbxassetid://113386846132929 : Quilt (motif de CLAIM et de la croix) (Decal 75195276960665 -> Texture (lot 19))
--   765a8148 = rbxassetid://137100581185838 : pile de billets, Cash x4 (Day3) (boutique Robux (v8.6, page Actuel), ID lu sur UI_RobuxShop_v2.Root.Window.List.Content.BoostsSection.Grid.Preview_1.ImageStack (DEV, lecture seule) ; déjà dans le jeu : Cash_4)
--   799494ab = rbxassetid://86335180426773 : Rays (rayons) (Decal 138431340184143 -> Texture (lot 19))
--   8a4b0198 = rbxassetid://76202664011512 : icône d'onglet Free Gift (DEV Tabs.GiftTab.TabIcon ; ui013_cadeau_groupe.luau)
--   a4a554c0 = rbxassetid://126870071895711 : liasse, Cash x2 (Day1) (boutique Robux (v8.6, page Actuel), ID lu sur UI_RobuxShop_v2.Root.Window.List.Content.BoostsSection.Grid.Preview_1.ImageStack (DEV, lecture seule) ; déjà dans le jeu : Cash_2)
--   b53d9bd2 = rbxassetid://130850617844067 : lueur ronde (Glow) (DEV Day1.Glow (teintée par ImageColor3) ; à vérifier : même image que la maquette)
--   c2f5a826 = rbxassetid://97801885378809 : Rare box 45 min (DEV, StarterGui.UI_Rewards.Root.Window.PlaytimePage.List.Preview_6.Icon.Image (lecture seule, déjà dans le jeu))
--   ef60b00a = rbxassetid://132077615745345 : Selected (onglet choisi) (Decal 105718417420872 -> Texture (lot 19))
--   f1f85cf4 = rbxassetid://91356518012367 : Flying Saucer 1 h (DEV, StarterGui.UI_Rewards.Root.Window.PlaytimePage.List.Preview_7.Icon.Image (lecture seule, déjà dans le jeu))
--   f491d4b9 = rbxassetid://90748953656553 : x2 Cash 20 min (DEV, StarterGui.UI_Rewards.Root.Window.PlaytimePage.List.Preview_4.Icon.Image (lecture seule, déjà dans le jeu))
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

assert(RunService:IsEdit(), "f2r_ui015_playtime.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui015_playtime.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["1cdc016f"] = "rbxassetid://109112540374717", -- CheckIcon, ClaimedBadge
	["2767bb33"] = "rbxassetid://111068746694124", -- TabIcon
	["2ad3da3d"] = "rbxassetid://106796926466727", -- Pattern
	["3416a49c"] = "rbxassetid://114903617420676", -- SpeedIcon
	["3b8357ad"] = "rbxassetid://123386984775846", -- Icon
	["48d6dcc4"] = "rbxassetid://113386846132929", -- Quilt
	["765a8148"] = "rbxassetid://137100581185838", -- Icon
	["799494ab"] = "rbxassetid://86335180426773", -- Rays
	["8a4b0198"] = "rbxassetid://76202664011512", -- TabIcon
	["a4a554c0"] = "rbxassetid://126870071895711", -- Icon
	["b53d9bd2"] = "rbxassetid://130850617844067", -- Glow
	["c2f5a826"] = "rbxassetid://97801885378809", -- Icon
	["ef60b00a"] = "rbxassetid://132077615745345", -- Selected
	["f1f85cf4"] = "rbxassetid://91356518012367", -- Icon
	["f491d4b9"] = "rbxassetid://90748953656553", -- Icon
	["f53d7292"] = "rbxassetid://133718146413524", -- Icon
	["fa2b4317"] = "rbxassetid://95075762072413", -- TabIcon
}
local DECALS = {
	["3f94caf2"] = "", -- Studs (caché dans la maquette)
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
	{n="Root",c="Frame",a={F2R="1103:4550"},p={Position=UDim2.new(0.499289,0,0.545256,0),Size=UDim2.new(0.745024,0,0.905897,0),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=1},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=1.77979,DominantAxis=Enum.DominantAxis.Width}},
		{n="WindowShadow",c="Frame",a={F2R="1103:4551"},p={Position=UDim2.new(0.016015,0,0.050529,0),Size=UDim2.new(0.858779,0,0.911407,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
		{n="Window",c="Frame",a={F2R="1103:4552"},p={Position=UDim2.new(0.016015,0,0.041461,0),Size=UDim2.new(0.858779,0,0.911407,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=0.00509,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="Studs",c="ImageLabel",a={F2R="1103:4553"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.919255,0),Visible=false,ZIndex=1,Image=(IMG["3f94caf2"] or ""),ImageTransparency=0.994,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.441,0,0.441,0)}},
			{n="InnerLine",c="Frame",a={F2R="1103:4554"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
				{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.0017,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="F2R_Shadow_Header",c="Frame",a={F2R=""},p={Position=UDim2.new(-0.017802,0,-0.012795,0),Size=UDim2.new(1.035522,0,0.150696,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0577,0)}}
			}},
			{n="Header",c="Frame",a={F2R="1103:4555"},p={Position=UDim2.new(-0.017802,0,-0.022745,0),Size=UDim2.new(1.035522,0,0.150696,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0577,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff7ac8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0388f"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.00409,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005007,0,0,0),Size=UDim2.new(0.989986,0,0.047173,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.65}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005007,0,0.943389,0),Size=UDim2.new(0.989986,0,0.056611,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.78}},
				{n="HeaderFill",c="Frame",a={F2R="1103:4556"},p={Position=UDim2.new(0,0,0.424573,0),Size=UDim2.new(0.965618,0,0.424532,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f059ac")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0388f"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.00254,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Studs",c="ImageLabel",a={F2R="1103:4557"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.965618,0,0.849064,0),Visible=false,ZIndex=4,Image=(IMG["3f94caf2"] or ""),ImageTransparency=0.6,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.425,0,0.425,0)}},
				{n="Gloss",c="Frame",a={F2R="1103:4558"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.965618,0,0.849064,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.0007,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.4401,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.51,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.53,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5599,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.7097,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.8295,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9993,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=2.32,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.0007,1),NumberSequenceKeypoint.new(0.4401,1),NumberSequenceKeypoint.new(0.51,0.78),NumberSequenceKeypoint.new(0.53,1),NumberSequenceKeypoint.new(0.5599,0.82),NumberSequenceKeypoint.new(0.7097,1),NumberSequenceKeypoint.new(0.8295,0.86),NumberSequenceKeypoint.new(0.9993,1),NumberSequenceKeypoint.new(1,1)})}}
				}},
				{n="HeaderLine",c="Frame",a={F2R="1103:4559"},p={Position=UDim2.new(0,0,0.811372,0),Size=UDim2.new(0.965618,0,0.037734,0),Visible=false,ZIndex=6,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.041752,0,0.248578,0),Size=UDim2.new(0.211023,0,0.556426,0),ZIndex=7,Text="Rewards",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#1b1b24"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.014},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.03044,0),PaddingBottom=UDim.new(0.03044,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1103:4560"},p={Position=UDim2.new(0.041752,0,0.215605,0),Size=UDim2.new(0.211023,0,0.556426,0),ZIndex=8,Text="Rewards",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.014},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.03044,0),PaddingBottom=UDim.new(0.03044,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e3e9f2"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_UpdateCountdown",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.53746,0,0.273926,0),Size=UDim2.new(0.362665,0,0.481143,0),ZIndex=9,Text="NEXT UPDATE IN 2d 04h",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#3f3103"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.172},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0.05151,0),PaddingRight=UDim.new(0.04782,0),PaddingTop=UDim.new(0.16547,0),PaddingBottom=UDim.new(0.16534,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#3f3103"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="UpdateCountdown",c="TextLabel",a={F2R="1103:4562"},p={Position=UDim2.new(0.53746,0,0.255564,0),Size=UDim2.new(0.362665,0,0.481143,0),ZIndex=10,BackgroundColor3=Color3.fromHex("#0d0f17"),BackgroundTransparency=0.15,Text="NEXT UPDATE IN 2d 04h",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffd23a"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.172},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0.05151,0),PaddingRight=UDim.new(0.04782,0),PaddingTop=UDim.new(0.16547,0),PaddingBottom=UDim.new(0.16534,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00686,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{c="UIStroke",p={Color=Color3.fromHex("#3f3103"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="DailyPage",c="Frame",a={F2R="1103:4564"},p={Position=UDim2.new(0,0,0.137907,0),Size=UDim2.new(1,0,0.862112,0),Visible=false,ZIndex=5}},
			{n="PlaytimePage",c="Frame",a={F2R="1103:4732"},p={Position=UDim2.new(0,0,0.137907,0),Size=UDim2.new(1,0,0.862112,0),ZIndex=6},k={
				{n="Cards",c="Frame",a={F2R="1103:5013"},p={Position=UDim2.new(0.033333,0,0.172911,0),Size=UDim2.new(0.933333,0,0.74928,0),ZIndex=1},k={
					{n="F2R_Shadow_Preview_1",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.011005,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_1",c="Frame",a={F2R="1103:5014"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6cbd4")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#b0b7c3")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5015"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5016",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5017"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5018"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="5 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5019"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="5 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5021"},p={Position=UDim2.new(0.188235,0,0.235,0),Size=UDim2.new(0.470588,0,0.4,0),ZIndex=7,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1103:5022"},p={Position=UDim2.new(0.6,0,0.44,0),Size=UDim2.new(0.282353,0,0.24,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.714278,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=9,Text="2 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5023"},p={Position=UDim2.new(0.023529,0,0.705118,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=10,Text="2 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.814278,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=11,Text="+2 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1103:5025"},p={Position=UDim2.new(0.023529,0,0.805118,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=12,Text="+2 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=13,Text="$75M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1103:5027"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$75M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5029"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=15,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1108:4549"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5035"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=16},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Preview_1",c="Frame",a={F2R="1103:5031"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),Visible=false,ZIndex=3},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5032"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02097,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5033"},p={Position=UDim2.new(0.097904,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Preview_2",c="Frame",a={F2R=""},p={Position=UDim2.new(0.184524,0,0.011005,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_2",c="Frame",a={F2R="1103:5036"},p={Position=UDim2.new(0.184524,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#69e9ae")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2fe08f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5037"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5038",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5039"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5040"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="10 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5041"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="10 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5043"},p={Position=UDim2.new(0.158824,0,0.21,0),Size=UDim2.new(0.529412,0,0.45,0),ZIndex=7,Image=(IMG["765a8148"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1103:5044"},p={Position=UDim2.new(0.6,0,0.44,0),Size=UDim2.new(0.282353,0,0.24,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.714278,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=9,Text="5 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5045"},p={Position=UDim2.new(0.023529,0,0.705118,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=10,Text="5 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.814278,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=11,Text="+5 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1103:5047"},p={Position=UDim2.new(0.023529,0,0.805118,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=12,Text="+5 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=13,Text="$225M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1103:5049"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$225M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5051"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=15,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1108:4550"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5057"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=16},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Preview_2",c="Frame",a={F2R="1103:5053"},p={Position=UDim2.new(0.184524,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),Visible=false,ZIndex=6},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5054"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02097,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5055"},p={Position=UDim2.new(0.097904,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Preview_3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.363597,0,-0.013207,0),Size=UDim2.new(0.179552,0,0.507183,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#ffe14a"),BackgroundTransparency=0}},
					{n="F2R_Shadow_Preview_3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.369048,0,0.011005,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_3",c="Frame",a={F2R="1103:5058"},p={Position=UDim2.new(0.369048,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=9,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#69b7ff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2f9bff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5059"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5060",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5061"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5062"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="READY!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5063"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="READY!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#8cff3a"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5065"},p={Position=UDim2.new(0.252353,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=(IMG["3b8357ad"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.57194,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=8,Text="Zone\nbox",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5066"},p={Position=UDim2.new(0.111765,0,0.56278,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=9,Text="Zone\nbox",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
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
						{n="RewardValue",c="TextLabel",a={F2R="1103:5068"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: ≈$150M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5070"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1103:5071"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5076"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Preview_3",c="Frame",a={F2R="1103:5072"},p={Position=UDim2.new(0.369048,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=10},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5073"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02097,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5074"},p={Position=UDim2.new(0.097904,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Preview_4",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.530236,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_4",c="Frame",a={F2R="1103:5077"},p={Position=UDim2.new(0,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=12,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c085f9")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a855f7")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8342c1"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5078"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5079",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5080"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5081"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="20 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5082"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="20 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5084"},p={Position=UDim2.new(0.252353,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=(IMG["f491d4b9"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.57194,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=8,Text="×2 Cash\n10 min",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5085"},p={Position=UDim2.new(0.111765,0,0.56278,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=9,Text="×2 Cash\n10 min",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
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
						{n="RewardValue",c="TextLabel",a={F2R="1103:5087"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: ≈$300M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5089"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1103:5090"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5095"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Preview_4",c="Frame",a={F2R="1103:5091"},p={Position=UDim2.new(0,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),Visible=false,ZIndex=13},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5092"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02097,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5093"},p={Position=UDim2.new(0.097904,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Preview_5",c="Frame",a={F2R=""},p={Position=UDim2.new(0.184524,0,0.530236,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_5",c="Frame",a={F2R="1103:5096"},p={Position=UDim2.new(0.184524,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=15,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff728a")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ff3b5c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c72e48"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5097"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5098",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5099"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5100"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="30 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5101"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="30 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5103"},p={Position=UDim2.new(0.129412,0,0.185,0),Size=UDim2.new(0.588235,0,0.5,0),ZIndex=7,Image=(IMG["f53d7292"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1103:5104"},p={Position=UDim2.new(0.6,0,0.44,0),Size=UDim2.new(0.282353,0,0.24,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.714278,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=9,Text="25 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5105"},p={Position=UDim2.new(0.023529,0,0.705118,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=10,Text="25 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.814278,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=11,Text="+25 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1103:5107"},p={Position=UDim2.new(0.023529,0,0.805118,0),Size=UDim2.new(0.952941,0,0.115764,0),ZIndex=12,Text="+25 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=13,Text="$450M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1103:5109"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$450M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5111"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=15,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1103:5112"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5117"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=16},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Preview_5",c="Frame",a={F2R="1103:5113"},p={Position=UDim2.new(0.184524,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),Visible=false,ZIndex=16},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5114"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02097,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5115"},p={Position=UDim2.new(0.097904,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Preview_6",c="Frame",a={F2R=""},p={Position=UDim2.new(0.369048,0,0.530236,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=17,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_6",c="Frame",a={F2R="1103:5118"},p={Position=UDim2.new(0.369048,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#f08a10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0620a"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5119"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5120",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5121"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5122"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.01903,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=5,Text="45 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5123"},p={Position=UDim2.new(0.023529,0,0.01,0),Size=UDim2.new(0.952941,0,0.16,0),ZIndex=6,Text="45 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.013},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0562,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5125"},p={Position=UDim2.new(0.252353,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=(IMG["c2f5a826"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.57206,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=8,Text="Rare box\nZone 2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5126"},p={Position=UDim2.new(0.111765,0,0.56328,0),Size=UDim2.new(0.776471,0,0.35,0),ZIndex=9,Text="Rare box\nZone 2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71878,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: $400M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1103:5128"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: $400M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5130"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1103:5131"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5136"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Preview_6",c="Frame",a={F2R="1103:5132"},p={Position=UDim2.new(0.369048,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),Visible=false,ZIndex=19},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5133"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02097,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5134"},p={Position=UDim2.new(0.097904,0,0.12506,0),Size=UDim2.new(0.797211,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Preview_7",c="Frame",a={F2R=""},p={Position=UDim2.new(0.553571,0,0.011005,0),Size=UDim2.new(0.446429,0,1,0),ZIndex=20,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_7",c="Frame",a={F2R="1103:5137"},p={Position=UDim2.new(0.553571,0,0,0),Size=UDim2.new(0.446429,0,1,0),ClipsDescendants=true,ZIndex=21,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff4d4d")),ColorSequenceKeypoint.new(0.1408,Color3.fromHex("#ff4d4d")),ColorSequenceKeypoint.new(0.2608,Color3.fromHex("#ffb21a")),ColorSequenceKeypoint.new(0.38,Color3.fromHex("#fff02a")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#3ce15a")),ColorSequenceKeypoint.new(0.62,Color3.fromHex("#2ad8ff")),ColorSequenceKeypoint.new(0.7392,Color3.fromHex("#4d6bff")),ColorSequenceKeypoint.new(0.8592,Color3.fromHex("#d94dff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d94dff"))}),Rotation=58.01}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00711,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5138"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.03904,0,0.042231,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5139",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.233333,0,-0.293269,0),Size=UDim2.new(1.466667,0,1.586538,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.68,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5140"},p={Position=UDim2.new(0,0,0.011005,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5141"},p={Position=UDim2.new(0,0,0.067308,0),Size=UDim2.new(1,0,0.913462,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.013333,0,0.023987,0),Size=UDim2.new(0.973333,0,0.133574,0),ZIndex=5,Text="1 HOUR",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.992},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0321,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5142"},p={Position=UDim2.new(0.013333,0,0.019751,0),Size=UDim2.new(0.973333,0,0.133574,0),ZIndex=6,Text="1 HOUR",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.992},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0321,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5144"},p={Position=UDim2.new(0.144444,0,0.264423,0),Size=UDim2.new(0.711111,0,0.331731,0),ZIndex=7,Image=(IMG["f1f85cf4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.008889,0,0.742673,0),Size=UDim2.new(0.982222,0,0.115385,0),ZIndex=8,Text="Flying Saucer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.04177,0),PaddingBottom=UDim.new(0.04177,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.052,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5145"},p={Position=UDim2.new(0.008889,0,0.736072,0),Size=UDim2.new(0.982222,0,0.115385,0),ZIndex=9,Text="Flying Saucer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.04177,0),PaddingBottom=UDim.new(0.04177,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.052,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.097778,0,0.858654,0),Size=UDim2.new(0.804444,0,0.115385,0),ZIndex=10,Text="$156M/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.021},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.13824,0),PaddingBottom=UDim.new(0.13824,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1103:5147"},p={Position=UDim2.new(0.097778,0,0.852053,0),Size=UDim2.new(0.804444,0,0.115385,0),ZIndex=11,Text="$156M/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#8cff3b"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.021},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.13824,0),PaddingBottom=UDim.new(0.13824,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#040435"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5149"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1103:5150"},p={Position=UDim2.new(0.237778,0,0.216346,0),Size=UDim2.new(0.524444,0,0.567308,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5155"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00978,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Particle_1",c="ImageLabel",a={F2R="1103:5156",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.126667,0,0.259615,0),Size=UDim2.new(0.053333,0,0.057692,0),ZIndex=14,Image=(IMG["etoile4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Particle_2",c="ImageLabel",a={F2R="1103:5157",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.797778,0,0.1875,0),Size=UDim2.new(0.062222,0,0.067308,0),ZIndex=15,Image=(IMG["etoile4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Particle_3",c="ImageLabel",a={F2R="1103:5158",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.215556,0,0.605769,0),Size=UDim2.new(0.035556,0,0.038462,0),ZIndex=16,Image=(IMG["etoile4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Particle_4",c="ImageLabel",a={F2R="1103:5159",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.835556,0,0.574519,0),Size=UDim2.new(0.04,0,0.043269,0),ZIndex=17,Image=(IMG["etoile4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Particle_5",c="ImageLabel",a={F2R="1103:5160",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.395556,0,0.117788,0),Size=UDim2.new(0.031111,0,0.033654,0),ZIndex=18,Image=(IMG["etoile4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Particle_6",c="Frame",a={F2R="1103:5161",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.693333,0,0.084135,0),Size=UDim2.new(0.022222,0,0.024038,0),ZIndex=19,BackgroundColor3=Color3.fromHex("#ffe680"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_7",c="Frame",a={F2R="1103:5162",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.117778,0,0.413462,0),Size=UDim2.new(0.017778,0,0.019231,0),ZIndex=20,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_8",c="Frame",a={F2R="1103:5163",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.88,0,0.391827,0),Size=UDim2.new(0.022222,0,0.024038,0),ZIndex=21,BackgroundColor3=Color3.fromHex("#ffe680"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_9",c="Frame",a={F2R="1103:5164",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.293333,0,0.737981,0),Size=UDim2.new(0.022222,0,0.024038,0),ZIndex=22,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_10",c="Frame",a={F2R="1103:5165",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.757778,0,0.730769,0),Size=UDim2.new(0.017778,0,0.019231,0),ZIndex=23,BackgroundColor3=Color3.fromHex("#ffe680"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_11",c="Frame",a={F2R="1103:5166",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.535556,0,0.076923,0),Size=UDim2.new(0.017778,0,0.019231,0),ZIndex=24,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Particle_12",c="Frame",a={F2R="1103:5167",UIAnim="Twinkle",UIAnimPeriod=1.6},p={Position=UDim2.new(0.177778,0,0.141827,0),Size=UDim2.new(0.022222,0,0.024038,0),ZIndex=25,BackgroundColor3=Color3.fromHex("#ffe680"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}}
					}},
					{n="Today_Preview_7",c="Frame",a={F2R="1103:5151"},p={Position=UDim2.new(0.553571,0,0,0),Size=UDim2.new(0.446429,0,1,0),Visible=false,ZIndex=22},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.02445,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5152"},p={Position=UDim2.new(0.195556,0,-0.035221,0),Size=UDim2.new(0.604267,0,0.070428,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.0101,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5153"},p={Position=UDim2.new(0.101008,0,0.12506,0),Size=UDim2.new(0.801346,0,0.718752,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=12.734}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}}
				}},
				{n="PlaytimeHint",c="TextLabel",a={F2R="1103:5205"},p={Position=UDim2.new(0.033333,0,0.938312,0),Size=UDim2.new(0.933333,0,0.054212,0),ZIndex=2,Text="Keep playing to unlock every gift!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.003},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Progress",c="Frame",a={F2R="1103:5171"},p={Position=UDim2.new(0.033333,0,0.021614,0),Size=UDim2.new(0.842593,0,0.122478,0),ZIndex=3},k={
					{n="NextLabel",c="TextLabel",a={F2R="1103:5172"},p={Position=UDim2.new(0,0,-0.101349,0),Size=UDim2.new(1.107692,0,0.408581,0),ZIndex=1,Text="NEXT GIFT IN 4:12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.075},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1429,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Track",c="Frame",a={F2R="1103:5173"},p={Position=UDim2.new(0,0,0.470588,0),Size=UDim2.new(1.107692,0,0.411765,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
						{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.00278,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Fill",c="Frame",a={F2R="1103:5174"},p={Position=UDim2.new(0,0,0.470588,0),Size=UDim2.new(0.386813,0,0.411765,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
					}},
					{n="FillGloss",c="Frame",a={F2R="1103:5175"},p={Position=UDim2.new(0,0,0.470588,0),Size=UDim2.new(0.386813,0,0.173529,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}},
					{n="Marker_1",c="Frame",a={F2R="1103:5176"},p={Position=UDim2.new(0.043956,0,0.323529,0),Size=UDim2.new(0.052747,0,0.705882,0),ZIndex=5},k={
						{n="Disc",c="Frame",a={F2R="1103:5177"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.08333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Center,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5178"},p={Position=UDim2.new(0.1875,0,0.1875,0),Size=UDim2.new(0.625,0,0.625,0),ZIndex=2,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="ClaimedBadge",c="ImageLabel",a={F2R="1108:4551"},p={Position=UDim2.new(0.541667,0,0.541667,0),Size=UDim2.new(0.541667,0,0.541667,0),ZIndex=3,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="Marker_2",c="Frame",a={F2R="1103:5182"},p={Position=UDim2.new(0.202198,0,0.323529,0),Size=UDim2.new(0.052747,0,0.705882,0),ZIndex=6},k={
						{n="Disc",c="Frame",a={F2R="1103:5183"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.08333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Center,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5184"},p={Position=UDim2.new(0.1875,0,0.1875,0),Size=UDim2.new(0.625,0,0.625,0),ZIndex=2,Image=(IMG["765a8148"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="ClaimedBadge",c="ImageLabel",a={F2R="1108:4552"},p={Position=UDim2.new(0.541667,0,0.541667,0),Size=UDim2.new(0.541667,0,0.541667,0),ZIndex=3,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="Marker_3",c="Frame",a={F2R="1103:5188"},p={Position=UDim2.new(0.36044,0,0.323529,0),Size=UDim2.new(0.052747,0,0.705882,0),ZIndex=7},k={
						{n="Disc",c="Frame",a={F2R="1103:5189"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.08333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Center,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ReadyRing",c="Frame",a={F2R="1103:5190"},p={Position=UDim2.new(-0.125,0,-0.125,0),Size=UDim2.new(1.25,0,1.25,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.08333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Center,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5191"},p={Position=UDim2.new(0.1875,0,0.1875,0),Size=UDim2.new(0.625,0,0.625,0),ZIndex=3,Image=(IMG["3b8357ad"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="Marker_4",c="Frame",a={F2R="1103:5192"},p={Position=UDim2.new(0.518681,0,0.323529,0),Size=UDim2.new(0.052747,0,0.705882,0),ZIndex=8},k={
						{n="Disc",c="Frame",a={F2R="1103:5193"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#3b4061"),Thickness=0.08333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Center,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5194"},p={Position=UDim2.new(0.1875,0,0.1875,0),Size=UDim2.new(0.625,0,0.625,0),ZIndex=2,Image=(IMG["f491d4b9"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="Marker_5",c="Frame",a={F2R="1103:5195"},p={Position=UDim2.new(0.676923,0,0.323529,0),Size=UDim2.new(0.052747,0,0.705882,0),ZIndex=9},k={
						{n="Disc",c="Frame",a={F2R="1103:5196"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#3b4061"),Thickness=0.08333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Center,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5197"},p={Position=UDim2.new(0.1875,0,0.1875,0),Size=UDim2.new(0.625,0,0.625,0),ZIndex=2,Image=(IMG["f53d7292"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="Marker_6",c="Frame",a={F2R="1103:5198"},p={Position=UDim2.new(0.835165,0,0.323529,0),Size=UDim2.new(0.052747,0,0.705882,0),ZIndex=10},k={
						{n="Disc",c="Frame",a={F2R="1103:5199"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#3b4061"),Thickness=0.08333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Center,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5200"},p={Position=UDim2.new(0.1875,0,0.1875,0),Size=UDim2.new(0.625,0,0.625,0),ZIndex=2,Image=(IMG["c2f5a826"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="Marker_7",c="Frame",a={F2R="1103:5201"},p={Position=UDim2.new(0.991209,0,0.235294,0),Size=UDim2.new(0.065934,0,0.882353,0),ZIndex=11},k={
						{n="Disc",c="Frame",a={F2R="1103:5202"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.06667,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Center,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="GoldRing",c="Frame",a={F2R="1103:5203"},p={Position=UDim2.new(-0.1,0,-0.1,0),Size=UDim2.new(1.2,0,1.2,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#a855f7"),Thickness=0.06944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Center,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5204"},p={Position=UDim2.new(0.083333,0,0.318333,0),Size=UDim2.new(0.833333,0,0.363333,0),ZIndex=3,Image=(IMG["f1f85cf4"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
				}}
			}},
			{n="CloseButton",c="TextButton",a={F2R="1103:4875"},p={Position=UDim2.new(0.940441,0,-0.001649,0),Size=UDim2.new(0.0647,0,0.108503,0),ZIndex=7},k={
				{n="Lip",c="Frame",a={F2R="1103:4876"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06483,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Face",c="Frame",a={F2R="1103:4877"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874979,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
					{n="Quilt",c="ImageLabel",a={F2R="1103:4878"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.905604,0,1.035002,0)}},
					{n="Rim",c="Frame",a={F2R="1103:4879"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03515,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Shade",c="Frame",a={F2R="1103:4880"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}}
				}},
				{n="LabelShadow",c="TextLabel",a={F2R="1103:4881"},p={Position=UDim2.new(0.187504,0,0.125021,0),Size=UDim2.new(0.624993,0,0.781241,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.19},k={
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="XLabel",c="TextLabel",a={F2R="1103:4883"},p={Position=UDim2.new(0.187504,0,0.062511,0),Size=UDim2.new(0.624993,0,0.781241,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.19},k={
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="GiftPage",c="Frame",a={F2R="1103:4885"},p={Position=UDim2.new(0,0,0.137882,0),Size=UDim2.new(1,0,0.862112,0),Visible=false,ZIndex=8}}
		}},
		{n="Tabs",c="Frame",a={F2R="1103:4982"},p={Position=UDim2.new(0.882004,0,0.055715,0),Size=UDim2.new(0.10993,0,0.37362,0),ZIndex=3},k={
			{n="DailyTab",c="Frame",a={F2R="1103:4983"},p={Position=UDim2.new(0,0,0.000008,0),Size=UDim2.new(1,0,0.305182,0),ZIndex=1},k={
				{n="Selected",c="ImageLabel",a={F2R="1103:4984"},p={Position=UDim2.new(0.052977,0,-0.124963,0),Size=UDim2.new(0.900671,0,1.102274,0),ZIndex=1,Image=(IMG["ef60b00a"] or ""),ScaleType=Enum.ScaleType.Crop}},
				{n="TabIcon",c="ImageLabel",a={F2R="1103:4985"},p={Position=UDim2.new(0.245038,0,0.000025,0),Size=UDim2.new(0.509939,0,0.886382,0),ZIndex=2,Image=(IMG["2767bb33"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="TabLabel",c="TextLabel",a={F2R="1103:4986"},p={Position=UDim2.new(0,0,0.652928,0),Size=UDim2.new(1,0,0.330477,0),ZIndex=3,Text="Daily",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.229},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1239,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabAlert",c="Frame",a={F2R="1103:4988",Idle="Wiggle"},p={Position=UDim2.new(0.723598,0,-0.149042,0),Size=UDim2.new(0.376266,0,0.645641,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a5a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d8091c"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.08624,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Ring",c="Frame",a={F2R="1103:4989"},p={Position=UDim2.new(0.070014,0,0.070014,0),Size=UDim2.new(0.86001,0,0.86001,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05016,Transparency=0.15,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Gloss",c="Frame",a={F2R="1103:4990"},p={Position=UDim2.new(0.119997,0,0.119997,0),Size=UDim2.new(0.300012,0,0.13999,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
					}},
					{n="AlertLabel",c="TextLabel",a={F2R="1103:4991"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.215},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.05167,0),PaddingBottom=UDim.new(0.09166,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#590008"),Thickness=0.0636,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="PlaytimeTab",c="Frame",a={F2R="1103:4993"},p={Position=UDim2.new(0,0,0.336409,0),Size=UDim2.new(1,0,0.305182,0),ZIndex=2},k={
				{n="Selected",c="ImageLabel",a={F2R="1103:4994"},p={Position=UDim2.new(0.052977,0,-0.125037,0),Size=UDim2.new(0.900671,0,1.102274,0),Visible=false,ZIndex=1,Image=(IMG["ef60b00a"] or ""),ScaleType=Enum.ScaleType.Crop}},
				{n="TabIcon",c="ImageLabel",a={F2R="1103:4995"},p={Position=UDim2.new(0.245038,0,-0.000025,0),Size=UDim2.new(0.509939,0,0.886382,0),ZIndex=2,Image=(IMG["fa2b4317"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="TabLabel",c="TextLabel",a={F2R="1103:4996"},p={Position=UDim2.new(0,0,0.652878,0),Size=UDim2.new(1,0,0.330477,0),ZIndex=3,Text="Playtime",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.229},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1239,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabAlert",c="Frame",a={F2R="1103:4998",Idle="Wiggle"},p={Position=UDim2.new(0.723598,0,-0.149042,0),Size=UDim2.new(0.376266,0,0.645641,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a5a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d8091c"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.08624,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Ring",c="Frame",a={F2R="1103:4999"},p={Position=UDim2.new(0.070014,0,0.070014,0),Size=UDim2.new(0.86001,0,0.86001,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05016,Transparency=0.15,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Gloss",c="Frame",a={F2R="1103:5000"},p={Position=UDim2.new(0.119997,0,0.119997,0),Size=UDim2.new(0.300012,0,0.13999,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
					}},
					{n="AlertLabel",c="TextLabel",a={F2R="1103:5001"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.215},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.05167,0),PaddingBottom=UDim.new(0.09166,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#590008"),Thickness=0.0636,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="GiftTab",c="Frame",a={F2R="1103:5003"},p={Position=UDim2.new(0,0,0.672735,0),Size=UDim2.new(1,0,0.305182,0),ZIndex=3},k={
				{n="Selected",c="ImageLabel",a={F2R="1103:5004"},p={Position=UDim2.new(0.052977,0,-0.125012,0),Size=UDim2.new(0.900671,0,1.102274,0),Visible=false,ZIndex=1,Image=(IMG["ef60b00a"] or ""),ScaleType=Enum.ScaleType.Crop}},
				{n="TabIcon",c="ImageLabel",a={F2R="1103:5005"},p={Position=UDim2.new(0.245038,0,0,0),Size=UDim2.new(0.509939,0,0.886382,0),ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="TabLabel",c="TextLabel",a={F2R="1103:5006"},p={Position=UDim2.new(0,0,0.652903,0),Size=UDim2.new(1,0,0.330477,0),ZIndex=3,Text="Free Gift",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.229},k={
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1239,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabAlert",c="Frame",a={F2R="1103:5008",Idle="Wiggle"},p={Position=UDim2.new(0.723598,0,-0.149042,0),Size=UDim2.new(0.376266,0,0.645641,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a5a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d8091c"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.08624,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Ring",c="Frame",a={F2R="1103:5009"},p={Position=UDim2.new(0.070014,0,0.070014,0),Size=UDim2.new(0.86001,0,0.86001,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05016,Transparency=0.15,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Gloss",c="Frame",a={F2R="1103:5010"},p={Position=UDim2.new(0.119997,0,0.119997,0),Size=UDim2.new(0.300012,0,0.13999,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
					}},
					{n="AlertLabel",c="TextLabel",a={F2R="1103:5011"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.215},k={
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

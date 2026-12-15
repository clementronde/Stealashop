--!nonstrict
-- f2r_ui015_rewards.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 1094:4549 + 1103:4732 + 1014:5352 « v25 Rewards 844 (Daily v22 + Temps de jeu v23 + Free Gift v19 x1,1 + CLAIM recette boutique) » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_Rewards_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_Rewards_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_Daily, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   0a8c80d1 : Icon 512x512 -> data/images/0a8c80d1.png
--   3a0d557c : GroupIcon 113x113 -> data/images/3a0d557c.png
--   3cc833d5 : GiftIcon 186x250 -> data/images/3cc833d5.png
--   765a8148 : Icon 512x512 -> data/images/765a8148.png
--   a4a554c0 : Icon 512x512 -> data/images/a4a554c0.png
--   e74d949c : Icon 512x512 -> data/images/e74d949c.png
--   etoile4 : Particle_1, Particle_2, Particle_3, Particle_4, Particle_5, StarFill, StarOutline 256x256 -> data/images/etoile4.png
--   f53d7292 : Icon 512x512 -> data/images/f53d7292.png
--   howtofav : HowToShot 192x192 -> data/images/howtofav.png
--   howtolik : HowToShot 192x192 -> data/images/howtolik.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   1cdc016f = rbxassetid://109112540374717 : coche verte (CheckIcon) (DEV Day1.Claimed.CheckIcon)
--   214bdeef = rbxassetid://113386846132929 : Weld Surface (losanges en tuile des boutons) (PNG exporté de Figma (data/images/214bdeef.png) ; à publier ou à remplacer par Quilt si Clément confirme que c'est la même texture)
--   2767bb33 = rbxassetid://111068746694124 : icône d'onglet Daily (UI_Icon_Calendar) (DEV Tabs.DailyTab.TabIcon)
--   2ad3da3d = rbxassetid://106796926466727 : Pattern (motif de points, tuile) (Decal 120051321046632 -> Texture (lot 19, PreloadAsync Success))
--   3051a4c9 = rbxassetid://76905082886646 : UI_Icon_Daily_Z3Box (caisse zone 3, Day2) (Decal 130444952867875 -> Texture (lot 19) ; PNG de data/images venu du fichier d'art (calque Figma corrompu))
--   3416a49c = rbxassetid://114903617420676 : basket rouge UI_Icon_SpeedBoost (SpeedIcon) (boutique Robux (v8.6, page Actuel), ID lu sur UI_RobuxShop_v2.Root.Window.List.Content.BoostsSection.Grid.Preview_1.ImageStack (DEV, lecture seule) ; déjà dans le jeu : Speed_2 ; même ID que UI_Icon_SpeedBoost)
--   3b8357ad = rbxassetid://123386984775846 : caisse 15 min (Zone box) (DEV, StarterGui.UI_Rewards.Root.Window.PlaytimePage.List.Preview_3.Icon.Image (lecture seule, déjà dans le jeu))
--   48d6dcc4 = rbxassetid://113386846132929 : Quilt (motif de CLAIM et de la croix) (Decal 75195276960665 -> Texture (lot 19))
--   63a95130 = rbxassetid://70682642272028 : Sunburst (soleil des boutons) (Boutons_valides.md : rbxassetid://70682642272028 (caché sur BUY))
--   799494ab = rbxassetid://86335180426773 : Rays (rayons) (Decal 138431340184143 -> Texture (lot 19))
--   8a4b0198 = rbxassetid://76202664011512 : icône d'onglet Free Gift (DEV Tabs.GiftTab.TabIcon ; ui013_cadeau_groupe.luau)
--   b53d9bd2 = rbxassetid://130850617844067 : lueur ronde (Glow) (DEV Day1.Glow (teintée par ImageColor3) ; à vérifier : même image que la maquette)
--   c2f5a826 = rbxassetid://97801885378809 : Rare box 45 min (DEV, StarterGui.UI_Rewards.Root.Window.PlaytimePage.List.Preview_6.Icon.Image (lecture seule, déjà dans le jeu))
--   ea7eeb93 = rbxassetid://116843921147225 : Dragon Egg (Day7), ICON_Z5_OeufDeDragon (PNG StealAShop-Art/Items/Icons_V3/ICON_Z5_OeufDeDragon.png ; Image 116843921147225 (AssetTypeId 1, RoundStone Studio), Decal 112305202691214)
--   ef60b00a = rbxassetid://132077615745345 : Selected (onglet choisi) (Decal 105718417420872 -> Texture (lot 19))
--   f1f85cf4 = rbxassetid://91356518012367 : Flying Saucer 1 h (DEV, StarterGui.UI_Rewards.Root.Window.PlaytimePage.List.Preview_7.Icon.Image (lecture seule, déjà dans le jeu))
--   f491d4b9 = rbxassetid://90748953656553 : x2 Cash 20 min (DEV, StarterGui.UI_Rewards.Root.Window.PlaytimePage.List.Preview_4.Icon.Image (lecture seule, déjà dans le jeu))
--   fa2b4317 = rbxassetid://95075762072413 : icône d'onglet Playtime (DEV Tabs.PlaytimeTab.TabIcon)
--
local DRY_RUN = true
-- Capture d'une vue (facultatif) : POSE = { Tab = "AbuseTab", Sections = { "AdminAbuseSection" } } ; nil = état par défaut de la maquette.
local POSE: { Tab: string, Sections: { string }? }? = nil

local SCREEN = "UI_Rewards_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_Daily"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui015_rewards.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui015_rewards.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["1cdc016f"] = "rbxassetid://109112540374717", -- CheckIcon, ClaimedBadge
	["214bdeef"] = "rbxassetid://113386846132929", -- Rectangle 3
	["2767bb33"] = "rbxassetid://111068746694124", -- TabIcon
	["2ad3da3d"] = "rbxassetid://106796926466727", -- Pattern
	["3051a4c9"] = "rbxassetid://76905082886646", -- Icon
	["3416a49c"] = "rbxassetid://114903617420676", -- SpeedIcon, SpeedIcon2, SpeedIcon3
	["3b8357ad"] = "rbxassetid://123386984775846", -- Icon
	["48d6dcc4"] = "rbxassetid://113386846132929", -- Quilt
	["63a95130"] = "rbxassetid://70682642272028", -- Sunburst_spin
	["799494ab"] = "rbxassetid://86335180426773", -- Rays
	["8a4b0198"] = "rbxassetid://76202664011512", -- TabIcon
	["b53d9bd2"] = "rbxassetid://130850617844067", -- Glow
	["c2f5a826"] = "rbxassetid://97801885378809", -- Icon
	["ea7eeb93"] = "rbxassetid://116843921147225", -- Icon
	["ef60b00a"] = "rbxassetid://132077615745345", -- Selected
	["f1f85cf4"] = "rbxassetid://91356518012367", -- Icon
	["f491d4b9"] = "rbxassetid://90748953656553", -- Icon
	["fa2b4317"] = "rbxassetid://95075762072413", -- TabIcon
}
local DECALS = {
	["0a8c80d1"] = "106321312093405", -- Icon
	["3a0d557c"] = "140551930515894", -- GroupIcon
	["3cc833d5"] = "95035266249419", -- GiftIcon
	["765a8148"] = "76574730062937", -- Icon
	["a4a554c0"] = "137117006964629", -- Icon
	["e74d949c"] = "82866547710226", -- Icon
	["etoile4"] = "82885490079718", -- Particle_1, Particle_2, Particle_3, Particle_4, Particle_5, StarFill, StarOutline
	["f53d7292"] = "130114668670707", -- Icon
	["howtofav"] = "80713147610750", -- HowToShot
	["howtolik"] = "104862635791740", -- HowToShot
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
	{n="Root",c="Frame",a={F2R="1094:4550"},p={Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0.75,0,0.8,0),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=1},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=1.77979,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}},
		{c="UISizeConstraint",p={MaxSize=Vector2.new(1000,561.86)}},
		{n="WindowShadow",c="Frame",a={F2R="1094:4551"},p={Position=UDim2.new(0.016015,0,0.050529,0),Size=UDim2.new(0.858779,0,0.911407,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
		{n="Window",c="Frame",a={F2R="1094:4552"},p={Position=UDim2.new(0.016015,0,0.041461,0),Size=UDim2.new(0.858779,0,0.911407,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=0.00853,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="Studs",c="ImageLabel",a={F2R="1094:4553"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.919255,0),Visible=false,ZIndex=1}},
			{n="InnerLine",c="Frame",a={F2R="1094:4554"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
				{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.00284,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="F2R_Shadow_Header",c="Frame",a={F2R=""},p={Position=UDim2.new(-0.017802,0,-0.012795,0),Size=UDim2.new(1.035522,0,0.150696,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0577,0)}}
			}},
			{n="Header",c="Frame",a={F2R="1094:4555"},p={Position=UDim2.new(-0.017802,0,-0.022745,0),Size=UDim2.new(1.035522,0,0.150696,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0577,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff7ac8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0388f"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.04717,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005007,0,0,0),Size=UDim2.new(0.989986,0,0.047173,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.65}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005007,0,0.943389,0),Size=UDim2.new(0.989986,0,0.056611,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.78}},
				{n="HeaderFill",c="Frame",a={F2R="1094:4556"},p={Position=UDim2.new(0,0,0.424573,0),Size=UDim2.new(0.965618,0,0.424532,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f059ac")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0388f"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06665,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Studs",c="ImageLabel",a={F2R="1094:4557"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.965618,0,0.849064,0),Visible=false,ZIndex=4}},
				{n="Gloss",c="Frame",a={F2R="1094:4558"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.965618,0,0.849064,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.0007,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.4401,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.51,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.53,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5599,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.7097,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.8295,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9993,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=2.32,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.0007,1),NumberSequenceKeypoint.new(0.4401,1),NumberSequenceKeypoint.new(0.51,0.78),NumberSequenceKeypoint.new(0.53,1),NumberSequenceKeypoint.new(0.5599,0.82),NumberSequenceKeypoint.new(0.7097,1),NumberSequenceKeypoint.new(0.8295,0.86),NumberSequenceKeypoint.new(0.9993,1),NumberSequenceKeypoint.new(1,1)})}}
				}},
				{n="HeaderLine",c="Frame",a={F2R="1094:4559"},p={Position=UDim2.new(0,0,0.811372,0),Size=UDim2.new(0.965618,0,0.037734,0),Visible=false,ZIndex=6,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.041752,0,0.248578,0),Size=UDim2.new(0.211023,0,0.556426,0),ZIndex=7,Text="Rewards",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#1b1b24"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.014},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.03044,0),PaddingBottom=UDim.new(0.03044,0)}},
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1094:4560"},p={Position=UDim2.new(0.041752,0,0.215605,0),Size=UDim2.new(0.211023,0,0.556426,0),ZIndex=8,Text="Rewards",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.014},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.03044,0),PaddingBottom=UDim.new(0.03044,0)}},
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e3e9f2"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_UpdateCountdown",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.53746,0,0.225128,0),Size=UDim2.new(0.362665,0,0.578741,0),ZIndex=9,Text="NEXT UPDATE IN 2d 04h",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#3f3103"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.218},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0.02107,0),PaddingRight=UDim.new(0.01738,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#3f3103"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="UpdateCountdown",c="TextLabel",a={F2R="1094:4562"},p={Position=UDim2.new(0.53746,0,0.206766,0),Size=UDim2.new(0.362665,0,0.578741,0),ZIndex=10,BackgroundColor3=Color3.fromHex("#0d0f17"),BackgroundTransparency=0.15,Text="NEXT UPDATE IN 2d 04h",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffd23a"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.218},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0.02107,0),PaddingRight=UDim.new(0.01738,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05962,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{c="UIStroke",p={Color=Color3.fromHex("#3f3103"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="DailyPage",c="Frame",a={F2R="1094:4564"},p={Position=UDim2.new(0,0,0.137907,0),Size=UDim2.new(1,0,0.862112,0),ZIndex=5},k={
				{n="Streak",c="Frame",a={F2R="1094:4565"},p={Position=UDim2.new(0.033333,0,0.028818,0),Size=UDim2.new(0.933333,0,0.74928,0),ZIndex=1},k={
					{n="F2R_Shadow_Day1",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.011005,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day1",c="Frame",a={F2R="1094:4566",Gleam="Loop"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6cbd4")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#b0b7c3")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4567",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4568",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4569"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4570"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.044785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="Day 1",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4571"},p={Position=UDim2.new(0.023529,0,0.035755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="Day 1",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4573"},p={Position=UDim2.new(0.264706,0,0.2,0),Size=UDim2.new(0.470588,0,0.4,0),ZIndex=7,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1094:4998"},p={Position=UDim2.new(0.564706,0,0.39,0),Size=UDim2.new(0.258824,0,0.22,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035294,0,0.63416,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=9,Text="5 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4574"},p={Position=UDim2.new(0.035294,0,0.625,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=10,Text="5 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035294,0,0.79916,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=11,Text="+5 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1094:4999"},p={Position=UDim2.new(0.035294,0,0.79,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=12,Text="+5 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=13,Text="$75M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4576"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$75M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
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
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4582"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Day2",c="Frame",a={F2R=""},p={Position=UDim2.new(0.184524,0,0.011005,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day2",c="Frame",a={F2R="1094:4585",Gleam="Loop"},p={Position=UDim2.new(0.184524,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#69e9ae")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2fe08f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4586",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4587",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4588"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4589"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.044785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="Day 2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4590"},p={Position=UDim2.new(0.023529,0,0.035755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="Day 2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4592"},p={Position=UDim2.new(0.264706,0,0.2,0),Size=UDim2.new(0.470588,0,0.4,0),ZIndex=7,Image=(IMG["3051a4c9"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.591962,0),Size=UDim2.new(0.776471,0,0.344978,0),ZIndex=8,Text="Zone 3\nbox",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0404,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4593"},p={Position=UDim2.new(0.111765,0,0.582802,0),Size=UDim2.new(0.776471,0,0.344978,0),ZIndex=9,Text="Zone 3\nbox",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0404,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71916,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: ≈$150M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4595"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: ≈$150M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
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
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4601"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Day3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.363597,0,-0.013207,0),Size=UDim2.new(0.179552,0,0.507183,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#ffe14a"),BackgroundTransparency=0}},
					{n="F2R_Shadow_Day3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.369048,0,0.011005,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day3",c="Frame",a={F2R="1094:4604",Gleam="Loop"},p={Position=UDim2.new(0.369048,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=9,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#69b7ff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2f9bff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4605",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4606",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4607"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4608"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.044785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="Day 3",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4609"},p={Position=UDim2.new(0.023529,0,0.035755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="Day 3",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4611"},p={Position=UDim2.new(0.264706,0,0.2,0),Size=UDim2.new(0.470588,0,0.4,0),ZIndex=7,Image=(IMG["765a8148"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1094:5001"},p={Position=UDim2.new(0.529412,0,0.42,0),Size=UDim2.new(0.235294,0,0.2,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon2",c="ImageLabel",a={F2R="1094:5001_s2"},p={Position=UDim2.new(0.623529,0,0.38,0),Size=UDim2.new(0.235294,0,0.2,0),ZIndex=9,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035294,0,0.63416,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=10,Text="15 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4612"},p={Position=UDim2.new(0.035294,0,0.625,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=11,Text="15 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035294,0,0.79916,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=12,Text="+15 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1094:5002"},p={Position=UDim2.new(0.035294,0,0.79,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=13,Text="+15 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=14,Text="$225M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4614"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=15,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$225M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1094:4616"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=16,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1094:4617"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1094:4622"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=17},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Day3",c="Frame",a={F2R="1094:4618"},p={Position=UDim2.new(0.369048,0,0,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=10},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1094:4619"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4620"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Day4",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.530236,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day4",c="Frame",a={F2R="1094:4623",Gleam="Loop"},p={Position=UDim2.new(0,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=12,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c085f9")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a855f7")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8342c1"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4624",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4625",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4626"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4627"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.044785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="Day 4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4628"},p={Position=UDim2.new(0.023529,0,0.035755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="Day 4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4630"},p={Position=UDim2.new(0.264706,0,0.2,0),Size=UDim2.new(0.470588,0,0.4,0),ZIndex=7,Image=(IMG["0a8c80d1"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.064706,0,0.591962,0),Size=UDim2.new(0.870588,0,0.344978,0),ZIndex=8,Text="Premium\nbox",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0404,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4631"},p={Position=UDim2.new(0.064706,0,0.582802,0),Size=UDim2.new(0.870588,0,0.344978,0),ZIndex=9,Text="Premium\nbox",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0404,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71916,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: ≈$300M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4633"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: ≈$300M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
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
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4639"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Day5",c="Frame",a={F2R=""},p={Position=UDim2.new(0.184524,0,0.530236,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day5",c="Frame",a={F2R="1094:4642",Gleam="Loop"},p={Position=UDim2.new(0.184524,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=15,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd35a")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c79714"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4643",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4644",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4645"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4646"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.044785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="Day 5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4647"},p={Position=UDim2.new(0.023529,0,0.035755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="Day 5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4649"},p={Position=UDim2.new(0.264706,0,0.2,0),Size=UDim2.new(0.470588,0,0.4,0),ZIndex=7,Image=(IMG["e74d949c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.1,0,0.592082,0),Size=UDim2.new(0.8,0,0.344978,0),ZIndex=8,Text="Sledge\nhammer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0396,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4650"},p={Position=UDim2.new(0.1,0,0.583302,0),Size=UDim2.new(0.8,0,0.344978,0),ZIndex=9,Text="Sledge\nhammer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0396,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71878,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: $400M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4652"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: $400M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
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
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4658"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Day6",c="Frame",a={F2R=""},p={Position=UDim2.new(0.369048,0,0.530236,0),Size=UDim2.new(0.168651,0,0.480769,0),ZIndex=17,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day6",c="Frame",a={F2R="1094:4661",Gleam="Loop"},p={Position=UDim2.new(0.369048,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),ClipsDescendants=true,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff728a")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ff3b5c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c72e48"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4662",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4663",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4664"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4665"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.044785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="Day 6",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4666"},p={Position=UDim2.new(0.023529,0,0.035755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="Day 6",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4668"},p={Position=UDim2.new(0.264706,0,0.2,0),Size=UDim2.new(0.470588,0,0.4,0),ZIndex=7,Image=(IMG["f53d7292"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1094:5004"},p={Position=UDim2.new(0.517647,0,0.43,0),Size=UDim2.new(0.211765,0,0.18,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon2",c="ImageLabel",a={F2R="1094:5004_s2"},p={Position=UDim2.new(0.6,0,0.4,0),Size=UDim2.new(0.211765,0,0.18,0),ZIndex=9,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon3",c="ImageLabel",a={F2R="1094:5004_s3"},p={Position=UDim2.new(0.682353,0,0.37,0),Size=UDim2.new(0.211765,0,0.18,0),ZIndex=10,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035294,0,0.63416,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=11,Text="30 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4669"},p={Position=UDim2.new(0.035294,0,0.625,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=12,Text="30 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035294,0,0.79916,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=13,Text="+30 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1094:5005"},p={Position=UDim2.new(0.035294,0,0.79,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=14,Text="+30 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=15,Text="$450M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4671"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=16,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$450M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1094:4673"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1094:4674"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1094:4679"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=18},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Day6",c="Frame",a={F2R="1094:4675"},p={Position=UDim2.new(0.369048,0,0.519231,0),Size=UDim2.new(0.168651,0,0.480769,0),Visible=false,ZIndex=19},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1094:4676"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4677"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Day7",c="Frame",a={F2R=""},p={Position=UDim2.new(0.553571,0,0.011005,0),Size=UDim2.new(0.446429,0,1,0),ZIndex=20,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Day7",c="Frame",a={F2R="1094:4680",Gleam="Loop"},p={Position=UDim2.new(0.553571,0,0,0),Size=UDim2.new(0.446429,0,1,0),ClipsDescendants=true,ZIndex=21,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff4d4d")),ColorSequenceKeypoint.new(0.1408,Color3.fromHex("#ff4d4d")),ColorSequenceKeypoint.new(0.2608,Color3.fromHex("#ffb21a")),ColorSequenceKeypoint.new(0.38,Color3.fromHex("#fff02a")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#3ce15a")),ColorSequenceKeypoint.new(0.62,Color3.fromHex("#2ad8ff")),ColorSequenceKeypoint.new(0.7392,Color3.fromHex("#4d6bff")),ColorSequenceKeypoint.new(0.8592,Color3.fromHex("#d94dff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d94dff"))}),Rotation=58.01}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00769,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1094:4681",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.03904,0,0.042231,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1094:4682",FigmaSpin=true,SpinSpeed=12},p={Position=UDim2.new(-0.233333,0,-0.293269,0),Size=UDim2.new(1.466667,0,1.586538,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.68,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1094:4683"},p={Position=UDim2.new(0,0,0.011005,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1094:4684"},p={Position=UDim2.new(0,0,0.067308,0),Size=UDim2.new(1,0,0.913462,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_DayLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.013333,0,0.02591,0),Size=UDim2.new(0.973333,0,0.133574,0),ZIndex=5,Text="Day 7",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.992},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0321,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DayLabel",c="TextLabel",a={F2R="1094:4685"},p={Position=UDim2.new(0.013333,0,0.021674,0),Size=UDim2.new(0.973333,0,0.133574,0),ZIndex=6,Text="Day 7",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.992},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0321,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1094:4687",Idle="Wiggle"},p={Position=UDim2.new(0.255556,0,0.208019,0),Size=UDim2.new(0.488889,0,0.5,0),ZIndex=7,Image=(IMG["ea7eeb93"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.008889,0,0.742673,0),Size=UDim2.new(0.982222,0,0.115385,0),ZIndex=8,Text="Dragon Egg",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.04177,0),PaddingBottom=UDim.new(0.04177,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.052,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1094:4688"},p={Position=UDim2.new(0.008889,0,0.736072,0),Size=UDim2.new(0.982222,0,0.115385,0),ZIndex=9,Text="Dragon Egg",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.04177,0),PaddingBottom=UDim.new(0.04177,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.052,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.097778,0,0.858654,0),Size=UDim2.new(0.804444,0,0.115385,0),ZIndex=10,Text="$4.30B/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.021},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.13824,0),PaddingBottom=UDim.new(0.13824,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1094:4690"},p={Position=UDim2.new(0.097778,0,0.852053,0),Size=UDim2.new(0.804444,0,0.115385,0),ZIndex=11,Text="$4.30B/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#8cff3b"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.021},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.13824,0),PaddingBottom=UDim.new(0.13824,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#040435"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1094:4692"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1094:4693"},p={Position=UDim2.new(0.237778,0,0.216346,0),Size=UDim2.new(0.524444,0,0.567308,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1094:4698"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01058,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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
						}}
					}},
					{n="Today_Day7",c="Frame",a={F2R="1094:4694"},p={Position=UDim2.new(0.553571,0,0,0),Size=UDim2.new(0.446429,0,1,0),Visible=false,ZIndex=22},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.02645,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1094:4695"},p={Position=UDim2.new(0.195556,0,-0.035221,0),Size=UDim2.new(0.604267,0,0.070428,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1094:4696"},p={Position=UDim2.new(0.101008,0,0,0),Size=UDim2.new(0.801346,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}}
				}},
				{n="DailyClaimButton",c="TextButton",a={F2R="1094:4714"},p={Position=UDim2.new(0.366667,0,0.806916,0),Size=UDim2.new(0.37037,0,0.165706,0),ZIndex=2},k={
					{n="Lip",c="Frame",a={F2R="1094:4715"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="1094:4716",Gleam="Loop"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.876,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05708,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="1094:4717"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.26495,0,1.315019,0)}},
						{n="Rim",c="Frame",a={F2R="1094:4718"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05708,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03995,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="1094:4719"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}}
					}},
					{n="ClaimLabel",c="TextLabel",a={F2R="1094:4720"},p={Position=UDim2.new(0.1,0,0.226043,0),Size=UDim2.new(0.8,0,0.423913,0),ZIndex=4,Text="CLAIM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.181},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.02014,0),PaddingBottom=UDim.new(0.02127,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.136,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="F2R_Shadow_StreakLine",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.033333,0,0.860209,0),Size=UDim2.new(0.318519,0,0.062484,0),ZIndex=3,Text="Day 7 in 5 days!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0749,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="StreakLine",c="TextLabel",a={F2R="1094:4722"},p={Position=UDim2.new(0.033333,0,0.857349,0),Size=UDim2.new(0.318519,0,0.062484,0),ZIndex=4,Text="Day 7 in 5 days!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#040435"),Thickness=0.0749,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="PlaytimePage",c="Frame",a={F2R="1103:4732"},p={Position=UDim2.new(0,0,0.137907,0),Size=UDim2.new(1,0,0.862112,0),Visible=false,ZIndex=6},k={
				{n="List",c="ScrollingFrame",a={F2R="1103:5013"},p={Position=UDim2.new(0.018519,0,0.144092,0),Size=UDim2.new(0.962963,0,0.806916,0),ZIndex=1,ScrollBarThickness=0,CanvasSize=UDim2.new(0,0,0,0),ScrollingEnabled=false},k={
					{n="F2R_Shadow_Preview_1",c="Frame",a={F2R=""},p={Position=UDim2.new(0.015385,0,0.045933,0),Size=UDim2.new(0.163462,0,0.446429,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_1",c="Frame",a={F2R="1103:5014"},p={Position=UDim2.new(0.015385,0,0.035714,0),Size=UDim2.new(0.163462,0,0.446429,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6cbd4")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#b0b7c3")),ColorSequenceKeypoint.new(1,Color3.fromHex("#898f98"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5015",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5016",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5017"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5018"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.012785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="5 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5019"},p={Position=UDim2.new(0.023529,0,0.003755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="5 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5021"},p={Position=UDim2.new(0.2,0,0.2,0),Size=UDim2.new(0.447059,0,0.38,0),ZIndex=7,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1103:5022"},p={Position=UDim2.new(0.6,0,0.36,0),Size=UDim2.new(0.258824,0,0.22,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035294,0,0.63416,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=9,Text="2 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5023"},p={Position=UDim2.new(0.035294,0,0.625,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=10,Text="2 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035294,0,0.79916,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=11,Text="+2 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1103:5025"},p={Position=UDim2.new(0.035294,0,0.79,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=12,Text="+2 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=13,Text="$75M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1103:5027"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$75M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5029"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=15,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1108:4549"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5035"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=16},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Preview_1",c="Frame",a={F2R="1103:5031"},p={Position=UDim2.new(0.015385,0,0.035714,0),Size=UDim2.new(0.163462,0,0.446429,0),Visible=false,ZIndex=3},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5032"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5033"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Preview_2",c="Frame",a={F2R=""},p={Position=UDim2.new(0.194231,0,0.045933,0),Size=UDim2.new(0.163462,0,0.446429,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_2",c="Frame",a={F2R="1103:5036"},p={Position=UDim2.new(0.194231,0,0.035714,0),Size=UDim2.new(0.163462,0,0.446429,0),ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#69e9ae")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2fe08f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5037",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5038",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5039"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5040"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.012785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="10 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5041"},p={Position=UDim2.new(0.023529,0,0.003755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="10 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5043"},p={Position=UDim2.new(0.2,0,0.2,0),Size=UDim2.new(0.447059,0,0.38,0),ZIndex=7,Image=(IMG["765a8148"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1103:5044"},p={Position=UDim2.new(0.6,0,0.36,0),Size=UDim2.new(0.258824,0,0.22,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035294,0,0.63416,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=9,Text="5 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5045"},p={Position=UDim2.new(0.035294,0,0.625,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=10,Text="5 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035294,0,0.79916,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=11,Text="+5 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1103:5047"},p={Position=UDim2.new(0.035294,0,0.79,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=12,Text="+5 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=13,Text="$225M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1103:5049"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$225M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5051"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=15,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1108:4550"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5057"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=16},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Preview_2",c="Frame",a={F2R="1103:5053"},p={Position=UDim2.new(0.194231,0,0.035714,0),Size=UDim2.new(0.163462,0,0.446429,0),Visible=false,ZIndex=6},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5054"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5055"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Preview_3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.367794,0,0.023451,0),Size=UDim2.new(0.174027,0,0.470955,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#ffe14a"),BackgroundTransparency=0}},
					{n="F2R_Shadow_Preview_3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.373077,0,0.045933,0),Size=UDim2.new(0.163462,0,0.446429,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_3",c="Frame",a={F2R="1103:5058"},p={Position=UDim2.new(0.373077,0,0.035714,0),Size=UDim2.new(0.163462,0,0.446429,0),ClipsDescendants=true,ZIndex=9,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#69b7ff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2f9bff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5059",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5060",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5061"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5062"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.012785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="READY!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5063"},p={Position=UDim2.new(0.023529,0,0.003755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="READY!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#8cff3a"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5065"},p={Position=UDim2.new(0.252353,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=(IMG["3b8357ad"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.555005,0),Size=UDim2.new(0.776471,0,0.366935,0),ZIndex=8,Text="Zone\nbox",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5066"},p={Position=UDim2.new(0.111765,0,0.545845,0),Size=UDim2.new(0.776471,0,0.366935,0),ZIndex=9,Text="Zone\nbox",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71916,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: ≈$150M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1103:5068"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: ≈$150M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5070"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1103:5071"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5076"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Preview_3",c="Frame",a={F2R="1103:5072"},p={Position=UDim2.new(0.373077,0,0.035714,0),Size=UDim2.new(0.163462,0,0.446429,0),ZIndex=10},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5073"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5074"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Preview_4",c="Frame",a={F2R=""},p={Position=UDim2.new(0.015385,0,0.528076,0),Size=UDim2.new(0.163462,0,0.446429,0),ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_4",c="Frame",a={F2R="1103:5077"},p={Position=UDim2.new(0.015385,0,0.517857,0),Size=UDim2.new(0.163462,0,0.446429,0),ClipsDescendants=true,ZIndex=12,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c085f9")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a855f7")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8342c1"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5078",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5079",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5080"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5081"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.012785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="20 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5082"},p={Position=UDim2.new(0.023529,0,0.003755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="20 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5084"},p={Position=UDim2.new(0.252353,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=(IMG["f491d4b9"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.555005,0),Size=UDim2.new(0.776471,0,0.366935,0),ZIndex=8,Text="×2 Cash\n10 min",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5085"},p={Position=UDim2.new(0.111765,0,0.545845,0),Size=UDim2.new(0.776471,0,0.366935,0),ZIndex=9,Text="×2 Cash\n10 min",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71916,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: ≈$300M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1103:5087"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: ≈$300M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5089"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1103:5090"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5095"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Preview_4",c="Frame",a={F2R="1103:5091"},p={Position=UDim2.new(0.015385,0,0.517857,0),Size=UDim2.new(0.163462,0,0.446429,0),Visible=false,ZIndex=13},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5092"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5093"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Preview_5",c="Frame",a={F2R=""},p={Position=UDim2.new(0.194231,0,0.528076,0),Size=UDim2.new(0.163462,0,0.446429,0),ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_5",c="Frame",a={F2R="1103:5096"},p={Position=UDim2.new(0.194231,0,0.517857,0),Size=UDim2.new(0.163462,0,0.446429,0),ClipsDescendants=true,ZIndex=15,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff728a")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ff3b5c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c72e48"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5097",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5098",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5099"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5100"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.012785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="30 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5101"},p={Position=UDim2.new(0.023529,0,0.003755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="30 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5103"},p={Position=UDim2.new(0.2,0,0.2,0),Size=UDim2.new(0.447059,0,0.38,0),ZIndex=7,Image=(IMG["f53d7292"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1103:5104"},p={Position=UDim2.new(0.6,0,0.36,0),Size=UDim2.new(0.258824,0,0.22,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035294,0,0.63416,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=9,Text="25 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5105"},p={Position=UDim2.new(0.035294,0,0.625,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=10,Text="25 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035294,0,0.79916,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=11,Text="+25 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1103:5107"},p={Position=UDim2.new(0.035294,0,0.79,0),Size=UDim2.new(0.929412,0,0.17,0),ZIndex=12,Text="+25 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.042},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.19356,0),PaddingBottom=UDim.new(0.19356,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=7,MaxTextSize=40}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=13,Text="$450M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1103:5109"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$450M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5111"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=15,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1103:5112"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5117"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=16},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Preview_5",c="Frame",a={F2R="1103:5113"},p={Position=UDim2.new(0.194231,0,0.517857,0),Size=UDim2.new(0.163462,0,0.446429,0),Visible=false,ZIndex=16},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5114"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5115"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Preview_6",c="Frame",a={F2R=""},p={Position=UDim2.new(0.373077,0,0.528076,0),Size=UDim2.new(0.163462,0,0.446429,0),ZIndex=17,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_6",c="Frame",a={F2R="1103:5118"},p={Position=UDim2.new(0.373077,0,0.517857,0),Size=UDim2.new(0.163462,0,0.446429,0),ClipsDescendants=true,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#f08a10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0620a"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5119",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5120",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5121"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5122"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.012785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="45 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5123"},p={Position=UDim2.new(0.023529,0,0.003755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="45 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5125"},p={Position=UDim2.new(0.252353,0,0.21649,0),Size=UDim2.new(0.495294,0,0.421,0),ZIndex=7,Image=(IMG["c2f5a826"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.111765,0,0.568287,0),Size=UDim2.new(0.776471,0,0.353773,0),ZIndex=8,Text="Rare box\nZone 2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5126"},p={Position=UDim2.new(0.111765,0,0.559507,0),Size=UDim2.new(0.776471,0,0.353773,0),ZIndex=9,Text="Rare box\nZone 2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Bottom,TextWrapped=true,LineHeight=0.992},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.20619,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.71878,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=10,Text="VALUE: $400M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1103:5128"},p={Position=UDim2.new(0.082353,0,0.71,0),Size=UDim2.new(0.835294,0,0.275,0),Visible=false,ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="VALUE: $400M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.10909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5130"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1103:5131"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5136"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Today_Preview_6",c="Frame",a={F2R="1103:5132"},p={Position=UDim2.new(0.373077,0,0.517857,0),Size=UDim2.new(0.163462,0,0.446429,0),Visible=false,ZIndex=19},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5133"},p={Position=UDim2.new(0.258824,0,-0.07323,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5134"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Preview_7",c="Frame",a={F2R=""},p={Position=UDim2.new(0.551923,0,0.045933,0),Size=UDim2.new(0.432692,0,0.928571,0),ZIndex=20,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Preview_7",c="Frame",a={F2R="1103:5137"},p={Position=UDim2.new(0.551923,0,0.035714,0),Size=UDim2.new(0.432692,0,0.928571,0),ClipsDescendants=true,ZIndex=21,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff4d4d")),ColorSequenceKeypoint.new(0.1408,Color3.fromHex("#ff4d4d")),ColorSequenceKeypoint.new(0.2608,Color3.fromHex("#ffb21a")),ColorSequenceKeypoint.new(0.38,Color3.fromHex("#fff02a")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#3ce15a")),ColorSequenceKeypoint.new(0.62,Color3.fromHex("#2ad8ff")),ColorSequenceKeypoint.new(0.7392,Color3.fromHex("#4d6bff")),ColorSequenceKeypoint.new(0.8592,Color3.fromHex("#d94dff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d94dff"))}),Rotation=58.01}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00769,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1103:5138",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.03904,0,0.042231,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1103:5139",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.233333,0,-0.293269,0),Size=UDim2.new(1.466667,0,1.586538,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.68,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1103:5140"},p={Position=UDim2.new(0,0,0.011005,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1103:5141"},p={Position=UDim2.new(0,0,0.067308,0),Size=UDim2.new(1,0,0.913462,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.013333,0,0.023987,0),Size=UDim2.new(0.973333,0,0.133574,0),ZIndex=5,Text="1 HOUR",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.992},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0321,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1103:5142"},p={Position=UDim2.new(0.013333,0,0.019751,0),Size=UDim2.new(0.973333,0,0.133574,0),ZIndex=6,Text="1 HOUR",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.992},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0321,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1103:5144"},p={Position=UDim2.new(0.144444,0,0.264423,0),Size=UDim2.new(0.711111,0,0.331731,0),ZIndex=7,Image=(IMG["f1f85cf4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.008889,0,0.742673,0),Size=UDim2.new(0.982222,0,0.115385,0),ZIndex=8,Text="Flying Saucer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.04177,0),PaddingBottom=UDim.new(0.04177,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.052,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1103:5145"},p={Position=UDim2.new(0.008889,0,0.736072,0),Size=UDim2.new(0.982222,0,0.115385,0),ZIndex=9,Text="Flying Saucer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.04177,0),PaddingBottom=UDim.new(0.04177,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.052,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.097778,0,0.858654,0),Size=UDim2.new(0.804444,0,0.115385,0),ZIndex=10,Text="$156M/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.021},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.13824,0),PaddingBottom=UDim.new(0.13824,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1103:5147"},p={Position=UDim2.new(0.097778,0,0.852053,0),Size=UDim2.new(0.804444,0,0.115385,0),ZIndex=11,Text="$156M/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#8cff3b"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.021},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.13824,0),PaddingBottom=UDim.new(0.13824,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#040435"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1103:5149"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1103:5150"},p={Position=UDim2.new(0.237778,0,0.216346,0),Size=UDim2.new(0.524444,0,0.567308,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1103:5155"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=13},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01058,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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
					{n="Today_Preview_7",c="Frame",a={F2R="1103:5151"},p={Position=UDim2.new(0.551923,0,0.035714,0),Size=UDim2.new(0.432692,0,0.928571,0),Visible=false,ZIndex=22},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.02645,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1103:5152"},p={Position=UDim2.new(0.195556,0,-0.035221,0),Size=UDim2.new(0.604267,0,0.070428,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1103:5153"},p={Position=UDim2.new(0.101008,0,0,0),Size=UDim2.new(0.801346,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="F2R_Shadow_Template",c="Frame",a={F2R=""},p={Position=UDim2.new(0.015385,0,0.045933,0),Size=UDim2.new(0.163462,0,0.446429,0),Visible=false,ZIndex=23,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
					{n="Template",c="Frame",a={F2R="1110:4549"},p={Position=UDim2.new(0.015385,0,0.035714,0),Size=UDim2.new(0.163462,0,0.446429,0),Visible=false,ClipsDescendants=true,ZIndex=24,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#69e9ae")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2fe08f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#25af70"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.01882,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1110:4550",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.103341,0,0.08784,0)}},
						{n="Rays",c="ImageLabel",a={F2R="1110:4551",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.382353,0,-0.25,0),Size=UDim2.new(1.764706,0,1.5,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
						{n="DayShadow",c="Frame",a={F2R="1110:4552"},p={Position=UDim2.new(0,0,0.02289,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28}},
						{n="Glow",c="ImageLabel",a={F2R="1110:4553"},p={Position=UDim2.new(0,0,0.07,0),Size=UDim2.new(1,0,0.86,0),ZIndex=4,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
						{n="F2R_Shadow_RewardName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.012785,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=5,Text="10 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardName",c="TextLabel",a={F2R="1110:4554"},p={Position=UDim2.new(0.023529,0,0.003755,0),Size=UDim2.new(0.952941,0,0.172489,0),ZIndex=6,Text="10 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.015},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0529,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Icon",c="ImageLabel",a={F2R="1110:4556"},p={Position=UDim2.new(0.158824,0,0.21,0),Size=UDim2.new(0.529412,0,0.45,0),ZIndex=7,Image=(IMG["765a8148"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SpeedIcon",c="ImageLabel",a={F2R="1110:4557"},p={Position=UDim2.new(0.6,0,0.44,0),Size=UDim2.new(0.282353,0,0.24,0),ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_RewardDesc",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.701953,0),Size=UDim2.new(0.952941,0,0.140414,0),ZIndex=9,Text="5 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardDesc",c="TextLabel",a={F2R="1110:4558"},p={Position=UDim2.new(0.023529,0,0.692793,0),Size=UDim2.new(0.952941,0,0.140414,0),ZIndex=10,Text="5 min cash",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardSpeed",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.023529,0,0.728332,0),Size=UDim2.new(0.952941,0,0.280828,0),ZIndex=11,Text="+5 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardSpeed",c="TextLabel",a={F2R="1110:4560"},p={Position=UDim2.new(0.023529,0,0.719172,0),Size=UDim2.new(0.952941,0,0.280828,0),ZIndex=12,Text="+5 min speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.965},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0573,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_RewardValue",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.082353,0,0.83416,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=13,Text="$225M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#1f2a44"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="RewardValue",c="TextLabel",a={F2R="1110:4562"},p={Position=UDim2.new(0.082353,0,0.825,0),Size=UDim2.new(0.835294,0,0.14,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5,Text="$225M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffe45c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.034},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0491,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Claimed",c="Frame",a={F2R="1110:4564"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=15,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.28},k={
							{n="CheckIcon",c="ImageLabel",a={F2R="1110:4565"},p={Position=UDim2.new(0.229412,0,0.27,0),Size=UDim2.new(0.541176,0,0.46,0),ZIndex=1,Image=(IMG["1cdc016f"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rim",c="Frame",a={F2R="1110:4570"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=16},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02588,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Timer",c="TextLabel",a={F2R="1110:4572"},p={Position=UDim2.new(0.141176,0,0.84,0),Size=UDim2.new(0.705882,0,0.14,0),Visible=false,ClipsDescendants=true,ZIndex=17,Text="4:12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.194},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0,0),PaddingBottom=UDim.new(0.07143,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}},
						{n="ClaimButton",c="TextButton",a={F2R="1110:4573"},p={Position=UDim2.new(0.070588,0,0.8,0),Size=UDim2.new(0.870588,0,0.16,0),Visible=false,ZIndex=18},k={
							{n="Lip",c="Frame",a={F2R="1110:4574"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Face",c="Frame",a={F2R="1110:4575"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.876,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05708,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}}
							}},
							{n="ClaimLabel",c="TextLabel",a={F2R="1110:4576"},p={Position=UDim2.new(0,0,-0.032293,0),Size=UDim2.new(1,0,0.940586,0),ZIndex=3,Text="CLAIM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.918},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.12,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="Today_Template",c="Frame",a={F2R="1110:4566"},p={Position=UDim2.new(0.015385,0,0.035714,0),Size=UDim2.new(0.163462,0,0.446429,0),Visible=false,ZIndex=25},k={
						{c="UIStroke",p={Color=Color3.fromHex("#ffe600"),Thickness=0.06473,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="TodayTag",c="Frame",a={F2R="1110:4567"},p={Position=UDim2.new(0.258824,0,-0.07326,0),Size=UDim2.new(0.770141,0,0.14649,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe45c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa800"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.09373,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="TodayLabel",c="TextLabel",a={F2R="1110:4568"},p={Position=UDim2.new(0.097904,0,0,0),Size=UDim2.new(0.797211,0,1.204952,0),ZIndex=1,Text="TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=10,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.212},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#1f2a44"),Thickness=0.0637,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}}
				}},
				{n="PlaytimeHint",c="TextLabel",a={F2R="1103:5205"},p={Position=UDim2.new(0.033333,0,0.93435,0),Size=UDim2.new(0.933333,0,0.062136,0),ZIndex=2,Text="Keep playing to unlock every gift!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.885},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1176,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Progress",c="Frame",a={F2R="1103:5171"},p={Position=UDim2.new(0.033333,0,0.021614,0),Size=UDim2.new(0.842593,0,0.122478,0),ZIndex=3},k={
					{n="NextLabel",c="TextLabel",a={F2R="1103:5172"},p={Position=UDim2.new(0,0,-0.150719,0),Size=UDim2.new(1.107692,0,0.507321,0),ZIndex=1,Text="NEXT GIFT IN 4:12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.885},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1176,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Track",c="Frame",a={F2R="1103:5173"},p={Position=UDim2.new(0,0,0.470588,0),Size=UDim2.new(1.107692,0,0.411765,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
						{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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
			{n="CloseButton",c="TextButton",a={F2R="1094:4860"},p={Position=UDim2.new(0.926538,0,-0.024963,0),Size=UDim2.new(0.092505,0,0.155132,0),ZIndex=7},k={
				{n="Lip",c="Frame",a={F2R="1094:4861"},p={Position=UDim2.new(0.150287,0,0.150287,0),Size=UDim2.new(0.699425,0,0.699425,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06483,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Face",c="Frame",a={F2R="1094:4862"},p={Position=UDim2.new(0.150287,0,0.150287,0),Size=UDim2.new(0.699425,0,0.611982,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
					{n="Quilt",c="ImageLabel",a={F2R="1094:4863"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.905604,0,1.035002,0)}},
					{n="Rim",c="Frame",a={F2R="1094:4864"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Shade",c="Frame",a={F2R="1094:4865"},p={Position=UDim2.new(0.150287,0,0.150287,0),Size=UDim2.new(0.699425,0,0.699425,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}}
				}},
				{n="LabelShadow",c="TextLabel",a={F2R="1094:4866"},p={Position=UDim2.new(0.281432,0,0.237731,0),Size=UDim2.new(0.437136,0,0.54642,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.19},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="XLabel",c="TextLabel",a={F2R="1094:4868"},p={Position=UDim2.new(0.281432,0,0.215554,0),Size=UDim2.new(0.437136,0,0.54642,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.19},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="GiftPage",c="Frame",a={F2R="1014:5352"},p={Position=UDim2.new(0,0,0.137882,0),Size=UDim2.new(1,0,0.862112,0),Visible=false,ZIndex=8},k={
				{n="F2R_Shadow_GiftTitle",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.016204,0,0.044643,0),Size=UDim2.new(0.293333,0,0.099346,0),Visible=false,ZIndex=1,Text="FREE GIFT",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.985},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0943,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="GiftTitle",c="TextLabel",a={F2R="1014:5353"},p={Position=UDim2.new(0.016204,0,0.038303,0),Size=UDim2.new(0.293333,0,0.099346,0),Visible=false,ZIndex=2,Text="FREE GIFT",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.985},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff176")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff9a1a"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0943,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="GiftGlow",c="Frame",a={F2R="1014:5354"},p={Position=UDim2.new(0.020278,0,0.118876,0),Size=UDim2.new(0.285185,0,0.412104,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#2f9bff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
				}},
				{n="GiftIcon",c="ImageLabel",a={F2R="1014:5355"},p={Position=UDim2.new(0.010093,0,0.023775,0),Size=UDim2.new(0.252593,0,0.658415,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["3cc833d5"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="RewardLabel",c="TextLabel",a={F2R="1014:5356"},p={Position=UDim2.new(0.012181,0,0.705331,0),Size=UDim2.new(0.257794,0,0.133029,0),ZIndex=5,Text="GOLDEN\nREINDEER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=18,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.026},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1222,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="RewardNote",c="TextLabel",a={F2R="1014:5357"},p={Position=UDim2.new(0.01213,0,0.708173,0),Size=UDim2.new(0.301481,0,0.051377,0),Visible=false,ZIndex=6,Text="ONE TIME ONLY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.242},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1257,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="LikeCard",c="Frame",a={F2R="1014:5358"},p={Position=UDim2.new(0.27287,0,0.023775,0),Size=UDim2.new(0.228148,0,0.760807,0),ZIndex=7},k={
					{n="Panel",c="Frame",a={F2R="1014:5359"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.02857,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#4da3ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1a44c2"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02143,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="PanelRim",c="Frame",a={F2R="1014:5360"},p={Position=UDim2.new(0.021429,0,0.012491,0),Size=UDim2.new(0.957143,0,0.975,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.01493,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01119,Transparency=0.65,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.017857,0,0.607684,0),Size=UDim2.new(0.964286,0,0.078382,0),ZIndex=3,Text="Like the game",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.187},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1294,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Title",c="TextLabel",a={F2R="1014:5361"},p={Position=UDim2.new(0.017857,0,0.601434,0),Size=UDim2.new(0.964286,0,0.078382,0),ZIndex=4,Text="Like the game",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.187},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1294,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="LikeIcon",c="Frame",a={F2R="1014:5362"},p={Position=UDim2.new(0.071429,0,0.036458,0),Size=UDim2.new(0.267857,0,0.15625,0),Visible=false,ClipsDescendants=true,ZIndex=5},k={
						{n="Vector",c="Frame",a={F2R="1014:5363"},p={Position=UDim2.new(0.041667,0,0.041636,0),Size=UDim2.new(0.916667,0,0.833333,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#0a0d15"),BackgroundTransparency=0},k={
							{c="UIStroke",p={Color=Color3.fromHex("#0a0d15"),Thickness=0.17455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Center,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Vector",c="Frame",a={F2R="1014:5364"},p={Position=UDim2.new(0.041667,0,0.041636,0),Size=UDim2.new(0.916667,0,0.833333,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0}}
					}},
					{n="HowToShot",c="ImageLabel",a={F2R="1014:5365"},p={Position=UDim2.new(0.071429,0,0.052083,0),Size=UDim2.new(0.857143,0,0.5,0),ZIndex=6,Image=(IMG["howtolik"] or ""),ScaleType=Enum.ScaleType.Fit}},
					{n="LikeButton",c="TextButton",a={F2R="1014:5380"},p={Position=UDim2.new(0.098214,0,0.796875,0),Size=UDim2.new(0.803571,0,0.15625,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.08145,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1014:5381"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.08145,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1014:5382"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.88,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.09256,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1014:5383"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.88,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.132222,0,0.450758,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.09256,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1014:5384"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.66,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.12342,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:5386"},p={Position=UDim2.new(-0.2,0,-0.666667,0),Size=UDim2.new(1.4,0,2,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="Rim",c="Frame",a={F2R="1014:5382r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.88,0),ZIndex=5},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.09256,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.338889,0,0.238909,0),Size=UDim2.new(0.323757,0,0.463058,0),ZIndex=6,Text="LIKE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.242},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1327,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1014:5387"},p={Position=UDim2.new(0.338889,0,0.19,0),Size=UDim2.new(0.323757,0,0.463058,0),ZIndex=7,Text="LIKE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.242},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1327,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="DoneVeil",c="Frame",a={F2R="1014:5388"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#05050f"),BackgroundTransparency=0.38},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.02857,0)}}
					}},
					{n="DoneStamp",c="Frame",a={F2R="1014:5389"},p={Position=UDim2.new(0.52483,0,0.408638,0),Size=UDim2.new(0.785714,0,0.1875,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-12,ZIndex=9},k={
						{n="Rectangle",c="Frame",a={F2R="1014:5390"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.13889,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#8cff3b"),Thickness=0.08333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DONE",c="TextLabel",a={F2R="1014:5391"},p={Position=UDim2.new(0,0,0.267064,0),Size=UDim2.new(1,0,0.685871,0),ZIndex=2,Text="DONE",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#8cff3b"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.006},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}}
					}}
				}},
				{n="GroupCard",c="Frame",a={F2R="1014:5392"},p={Position=UDim2.new(0.745463,0,0.023775,0),Size=UDim2.new(0.228148,0,0.760807,0),ZIndex=8},k={
					{n="Panel",c="Frame",a={F2R="1014:5393"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.02857,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#d58bf2")),ColorSequenceKeypoint.new(1,Color3.fromHex("#7424b0"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02143,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="PanelRim",c="Frame",a={F2R="1014:5394"},p={Position=UDim2.new(0.021429,0,0.012491,0),Size=UDim2.new(0.957143,0,0.975,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.01493,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01119,Transparency=0.65,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.017857,0,0.607684,0),Size=UDim2.new(0.964286,0,0.078382,0),ZIndex=3,Text="Join group",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.187},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1294,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Title",c="TextLabel",a={F2R="1014:5395"},p={Position=UDim2.new(0.017857,0,0.601434,0),Size=UDim2.new(0.964286,0,0.078382,0),ZIndex=4,Text="Join group",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.187},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1294,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="GroupIcon",c="ImageLabel",a={F2R="1014:5396"},p={Position=UDim2.new(0.517857,0,0.041667,0),Size=UDim2.new(0.571429,0,0.333333,0),Visible=false,ClipsDescendants=true,ZIndex=5}},
					{n="GroupName",c="TextLabel",a={F2R="1014:5397"},p={Position=UDim2.new(0.035714,0,0.526324,0),Size=UDim2.new(1.535714,0,0.072353,0),Visible=false,ZIndex=6,Text="ROUNDSTONE STUDIO",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.242},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1173,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="JoinButton",c="TextButton",a={F2R="1014:5398"},p={Position=UDim2.new(0.098214,0,0.796875,0),Size=UDim2.new(0.803571,0,0.15625,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.08145,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1014:5399"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.08145,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1014:5400"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.88,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.09256,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1014:5401"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.88,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.132222,0,0.450758,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.09256,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1014:5402"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.66,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.12342,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:5404"},p={Position=UDim2.new(-0.2,0,-0.666667,0),Size=UDim2.new(1.4,0,2,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="Rim",c="Frame",a={F2R="1014:5400r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.88,0),ZIndex=5},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.09256,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.327778,0,0.238909,0),Size=UDim2.new(0.344444,0,0.463058,0),ZIndex=6,Text="JOIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.242},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1327,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1014:5405"},p={Position=UDim2.new(0.327778,0,0.19,0),Size=UDim2.new(0.344444,0,0.463058,0),ZIndex=7,Text="JOIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.242},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1327,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="HowToShot",c="Frame",a={F2R="1014:5406"},p={Position=UDim2.new(0.071429,0,0.052083,0),Size=UDim2.new(0.857143,0,0.5,0),ZIndex=8},k={
						{n="RobloxElement",c="Frame",a={F2R="1014:5407"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{n="RobloxCard",c="Frame",a={F2R="1014:5408"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#1e2023"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.07031,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#3a3d42"),Thickness=0.01172,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="GroupIcon",c="ImageLabel",a={F2R="1014:5409"},p={Position=UDim2.new(0.353523,0,0.058598,0),Size=UDim2.new(0.292973,0,0.292973,0),ZIndex=2,Image=(IMG["3a0d557c"] or ""),ScaleType=Enum.ScaleType.Crop},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.18666,0)}}
							}},
							{n="RoundStone Studio",c="TextLabel",a={F2R="1014:5410"},p={Position=UDim2.new(0.03125,0,0.363286,0),Size=UDim2.new(0.9375,0,0.332651,0),ZIndex=3,Text="RoundStone\nStudio",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.ExtraBold,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.206},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}}
							}},
							{n="JoinCommunityButton",c="TextButton",a={F2R="1014:5411"},p={Position=UDim2.new(0.015625,0,0.710938,0),Size=UDim2.new(0.96875,0,0.238286,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#335fff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.14756,0)}}
							}},
							{n="Join Community",c="TextLabel",a={F2R="1014:5412"},p={Position=UDim2.new(0.015625,0,0.654109,0),Size=UDim2.new(0.96875,0,0.345891,0),ZIndex=5,Text="Join Community",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Medium,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.254},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}}
							}}
						}}
					}},
					{n="DoneVeil",c="Frame",a={F2R="1014:5413"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=9,BackgroundColor3=Color3.fromHex("#05050f"),BackgroundTransparency=0.38},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.02857,0)}}
					}},
					{n="DoneStamp",c="Frame",a={F2R="1014:5414"},p={Position=UDim2.new(0.52483,0,0.408638,0),Size=UDim2.new(0.785714,0,0.1875,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-12,ZIndex=10},k={
						{n="Rectangle",c="Frame",a={F2R="1014:5415"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.13889,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#8cff3b"),Thickness=0.08333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DONE",c="TextLabel",a={F2R="1014:5416"},p={Position=UDim2.new(0,0,0.267064,0),Size=UDim2.new(1,0,0.685871,0),ZIndex=2,Text="DONE",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#8cff3b"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.006},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}}
					}}
				}},
				{n="ClaimHint",c="TextLabel",a={F2R="1014:5417"},p={Position=UDim2.new(0.01213,0,0.814584,0),Size=UDim2.new(0.301481,0,0.106423,0),Visible=false,ZIndex=9,Text="JOIN THE GROUP TO CLAIM!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.2},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1173,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="ClaimButton",c="TextButton",a={F2R="1014:5418"},p={Position=UDim2.new(0.27287,0,0.81866,0),Size=UDim2.new(0.700741,0,0.138689,0),ZIndex=10},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.07086,0)}},
					{n="Rectangle 1",c="Frame",a={F2R="1014:5419"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06499,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:5420"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.876,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05708,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:5421"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.876,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#65ff01"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.034593,0,0.388128,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05708,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:5422"},p={Position=UDim2.new(0,0,0.000026,0),Size=UDim2.new(1,0,0.742857,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09538,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:5424"},p={Position=UDim2.new(0.257267,0,-0.673112,0),Size=UDim2.new(0.27907,0,2.692308,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:5420r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.876,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05708,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03997,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.472384,0,0.166234,0),Size=UDim2.new(0.18314,0,0.59536,0),ZIndex=6,Text="CLAIM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=23,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.215},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0877,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1014:5425"},p={Position=UDim2.new(0.472384,0,0.123714,0),Size=UDim2.new(0.18314,0,0.59536,0),ZIndex=7,Text="CLAIM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=23,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.215},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.0877,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:5426"},p={Position=UDim2.new(0.344477,0,0.042857,0),Size=UDim2.new(0.104651,0,0.914286,0),ZIndex=8}},
					{n="DisabledShade",c="Frame",a={F2R="1014:5427"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=9,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05714,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#667087")),ColorSequenceKeypoint.new(1,Color3.fromHex("#474f63"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#212633"),Thickness=0.04,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="LockIcon",c="Frame",a={F2R="1014:5428"},p={Position=UDim2.new(0.361919,0,0.128571,0),Size=UDim2.new(0.063953,0,0.685714,0),Visible=false,ZIndex=10},k={
						{n="Ellipse",c="Frame",a={F2R="1014:5429"},p={Position=UDim2.new(0.204545,0,0,0),Size=UDim2.new(0.590909,0,0.583333,0),ZIndex=1},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#dbe3f2"),Thickness=0.24615,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle",c="Frame",a={F2R="1014:5430"},p={Position=UDim2.new(0,0,0.375,0),Size=UDim2.new(1,0,0.625,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#dbe3f2"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.2,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1a1f2e"),Thickness=0.09333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Ellipse",c="Frame",a={F2R="1014:5431"},p={Position=UDim2.new(0.395413,0,0.583333,0),Size=UDim2.new(0.204545,0,0.1875,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#474f63"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}}
					}},
					{n="LockLabel",c="TextLabel",a={F2R="1014:5432"},p={Position=UDim2.new(0.454942,0,0.157143,0),Size=UDim2.new(0.18314,0,0.59536,0),Visible=false,ZIndex=11,Text="CLAIM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=23,TextScaled=true,TextColor3=Color3.fromHex("#ccd4e3"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.215},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1052,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="RarityLabel",c="TextLabel",a={F2R="1014:5433"},p={Position=UDim2.new(0.01213,0,0.618156,0),Size=UDim2.new(0.301481,0,0.068808,0),Visible=false,ZIndex=11,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#2f9bff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.225},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1158,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="FavoriteCard",c="Frame",a={F2R="1014:5434"},p={Position=UDim2.new(0.509167,0,0.023775,0),Size=UDim2.new(0.228148,0,0.760807,0),ZIndex=12},k={
					{n="Panel",c="Frame",a={F2R="1014:5435"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.02857,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffb62e")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0650a"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02143,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="PanelRim",c="Frame",a={F2R="1014:5436"},p={Position=UDim2.new(0.021429,0,0.012491,0),Size=UDim2.new(0.957143,0,0.975,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.01493,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01119,Transparency=0.65,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.017857,0,0.607684,0),Size=UDim2.new(0.964286,0,0.078382,0),ZIndex=3,Text="Favorite",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.187},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1294,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Title",c="TextLabel",a={F2R="1014:5437"},p={Position=UDim2.new(0.017857,0,0.601434,0),Size=UDim2.new(0.964286,0,0.078382,0),ZIndex=4,Text="Favorite",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.187},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1294,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="FavoriteIcon",c="Frame",a={F2R="1014:5438"},p={Position=UDim2.new(0.071429,0,0.036458,0),Size=UDim2.new(0.267857,0,0.15625,0),Visible=false,ZIndex=5},k={
						{n="StarOutline",c="ImageLabel",a={F2R="1014:5439"},p={Position=UDim2.new(0.045424,0,0.068182,0),Size=UDim2.new(0.909091,0,0.909091,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="StarFill",c="ImageLabel",a={F2R="1014:5440"},p={Position=UDim2.new(0.045424,0,0.068182,0),Size=UDim2.new(0.909091,0,0.909091,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="HowToShot",c="ImageLabel",a={F2R="1014:5441"},p={Position=UDim2.new(0.071429,0,0.052083,0),Size=UDim2.new(0.857143,0,0.5,0),ZIndex=6,Image=(IMG["howtofav"] or ""),ScaleType=Enum.ScaleType.Fit}},
					{n="FavoriteButton",c="TextButton",a={F2R="1014:5446"},p={Position=UDim2.new(0.098214,0,0.796875,0),Size=UDim2.new(0.803571,0,0.15625,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.08145,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1014:5447"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.08145,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1014:5448"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.88,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.09256,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1014:5449"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.88,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.132222,0,0.450758,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.09256,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1014:5450"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.66,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.12342,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:5452"},p={Position=UDim2.new(-0.2,0,-0.666667,0),Size=UDim2.new(1.4,0,2,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="Rim",c="Frame",a={F2R="1014:5448r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.88,0),ZIndex=5},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.09256,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.138889,0,0.238909,0),Size=UDim2.new(0.725494,0,0.463058,0),ZIndex=6,Text="FAVORITE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.242},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1327,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1014:5453"},p={Position=UDim2.new(0.138889,0,0.19,0),Size=UDim2.new(0.725494,0,0.463058,0),ZIndex=7,Text="FAVORITE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.242},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1327,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="DoneVeil",c="Frame",a={F2R="1014:5454"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#05050f"),BackgroundTransparency=0.38},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.02857,0)}}
					}},
					{n="DoneStamp",c="Frame",a={F2R="1014:5455"},p={Position=UDim2.new(0.52483,0,0.408638,0),Size=UDim2.new(0.785714,0,0.1875,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-12,ZIndex=9},k={
						{n="Rectangle",c="Frame",a={F2R="1014:5456"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.13889,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#8cff3b"),Thickness=0.08333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="DONE",c="TextLabel",a={F2R="1014:5457"},p={Position=UDim2.new(0,0,0.267064,0),Size=UDim2.new(1,0,0.685871,0),ZIndex=2,Text="DONE",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#8cff3b"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.006},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}}
					}}
				}},
				{n="RewardIncome",c="TextLabel",a={F2R="1014:5458"},p={Position=UDim2.new(0.012181,0,0.862173,0),Size=UDim2.new(0.257794,0,0.08257,0),ZIndex=13,Text="$68.8K/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=23,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.215},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1435,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}}
		}},
		{n="Tabs",c="Frame",a={F2R="1094:4967"},p={Position=UDim2.new(0.882004,0,0.055715,0),Size=UDim2.new(0.10993,0,0.37362,0),ZIndex=3},k={
			{n="DailyTab",c="Frame",a={F2R="1094:4968"},p={Position=UDim2.new(0,0,0.000008,0),Size=UDim2.new(1,0,0.305182,0),ZIndex=1},k={
				{n="Selected",c="ImageLabel",a={F2R="1094:4969"},p={Position=UDim2.new(0.052977,0,-0.124963,0),Size=UDim2.new(0.900671,0,1.102274,0),ZIndex=1,Image=(IMG["ef60b00a"] or ""),ScaleType=Enum.ScaleType.Crop}},
				{n="TabIcon",c="ImageLabel",a={F2R="1094:4970"},p={Position=UDim2.new(0.245038,0,0.000025,0),Size=UDim2.new(0.509939,0,0.886382,0),ZIndex=2,Image=(IMG["2767bb33"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="TabLabel",c="TextLabel",a={F2R="1094:4971"},p={Position=UDim2.new(0,0,0.491971,0),Size=UDim2.new(1,0,0.428183,0),ZIndex=3,Text="Daily",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.218},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0948,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#590008"),Thickness=0.0636,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="PlaytimeTab",c="Frame",a={F2R="1094:4978"},p={Position=UDim2.new(0,0,0.336409,0),Size=UDim2.new(1,0,0.305182,0),ZIndex=2},k={
				{n="Selected",c="ImageLabel",a={F2R="1094:4979"},p={Position=UDim2.new(0.052977,0,-0.125037,0),Size=UDim2.new(0.900671,0,1.102274,0),Visible=false,ZIndex=1,Image=(IMG["ef60b00a"] or ""),ScaleType=Enum.ScaleType.Crop}},
				{n="TabIcon",c="ImageLabel",a={F2R="1094:4980"},p={Position=UDim2.new(0.245038,0,-0.000025,0),Size=UDim2.new(0.509939,0,0.886382,0),ZIndex=2,Image=(IMG["fa2b4317"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="TabLabel",c="TextLabel",a={F2R="1094:4981"},p={Position=UDim2.new(-0.028037,0,0.491971,0),Size=UDim2.new(1.056073,0,0.428183,0),ZIndex=3,Text="Playtime",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.218},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0948,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#590008"),Thickness=0.0636,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="GiftTab",c="Frame",a={F2R="1094:4988"},p={Position=UDim2.new(0,0,0.672735,0),Size=UDim2.new(1,0,0.305182,0),ZIndex=3},k={
				{n="Selected",c="ImageLabel",a={F2R="1094:4989"},p={Position=UDim2.new(0.052977,0,-0.125012,0),Size=UDim2.new(0.900671,0,1.102274,0),Visible=false,ZIndex=1,Image=(IMG["ef60b00a"] or ""),ScaleType=Enum.ScaleType.Crop}},
				{n="TabIcon",c="ImageLabel",a={F2R="1094:4990"},p={Position=UDim2.new(0.245038,0,0,0),Size=UDim2.new(0.509939,0,0.886382,0),ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="TabLabel",c="TextLabel",a={F2R="1094:4991"},p={Position=UDim2.new(-0.006336,0,0.491971,0),Size=UDim2.new(1.012673,0,0.428183,0),ZIndex=3,Text="Free Gift",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.218},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0948,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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
						{c="UITextSizeConstraint",p={MinTextSize=8}},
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

--!nonstrict
-- f2r_ui_odds.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 1014:4550 « UI_ChanceDetails » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_ChanceDetails_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_ChanceDetails_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_Daily, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   caf49ce0 : Icon_lean_wiggle 128x128 -> data/images/caf49ce0.png (calque caché : inutile)
--   chevnext : Chevron 88x88 -> data/images/chevnext.png
--   chevprev : Chevron 88x88 -> data/images/chevprev.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   214bdeef = rbxassetid://113386846132929 : Weld Surface (losanges en tuile des boutons) (PNG exporté de Figma (data/images/214bdeef.png) ; à publier ou à remplacer par Quilt si Clément confirme que c'est la même texture)
--   48d6dcc4 = rbxassetid://113386846132929 : Quilt (motif de CLAIM et de la croix) (Decal 75195276960665 -> Texture (lot 19))
--   63a95130 = rbxassetid://70682642272028 : Sunburst (soleil des boutons) (Boutons_valides.md : rbxassetid://70682642272028 (caché sur BUY))
--
local DRY_RUN = true

local SCREEN = "UI_ChanceDetails_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_Daily"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui_odds.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui_odds.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["214bdeef"] = "rbxassetid://113386846132929", -- Rectangle 3
	["48d6dcc4"] = "rbxassetid://113386846132929", -- Quilt
	["63a95130"] = "rbxassetid://70682642272028", -- Sunburst_spin
}
local DECALS = {
	["caf49ce0"] = "106511127219265", -- Icon_lean_wiggle (caché dans la maquette)
	["chevnext"] = "76600744142339", -- Chevron
	["chevprev"] = "79538092923754", -- Chevron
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
	{n="Root",c="Frame",a={F2R="1014:4553"},p={Position=UDim2.new(0.5,0,0.541026,0),Size=UDim2.new(0.938389,0,0.887179,0),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=1},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=2.28902,DominantAxis=Enum.DominantAxis.Width}},
		{n="Body",c="Frame",a={F2R="1014:4554"},p={Position=UDim2.new(0.007576,0,0.063584,0),Size=UDim2.new(0.984848,0,0.936416,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.01852,0)}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0f1730")),ColorSequenceKeypoint.new(1,Color3.fromHex("#060a16"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00385,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="RibbonLip",c="Frame",a={F2R="1014:4555"},p={Position=UDim2.new(0,0,0.011561,0),Size=UDim2.new(1,0,0.109827,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.10526,0)}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00379,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="RibbonFace",c="Frame",a={F2R="1014:4556"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.109827,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.10526,0)}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#aadbff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#62b1e8"))}),Rotation=90}}
		}},
		{n="RibbonGloss",c="Frame",a={F2R="1014:4557"},p={Position=UDim2.new(0.002525,0,0.00578,0),Size=UDim2.new(0.994949,0,0.026012,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.72},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.33333,0)}}
		}},
		{n="Close",c="TextButton",a={F2R="1014:4558"},p={Position=UDim2.new(0.934343,0,-0.011561,0),Size=UDim2.new(0.05813,0,0.133061,0),ZIndex=5},k={
			{n="Lip",c="Frame",a={F2R="1014:4559"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.18749,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06484,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Face",c="Frame",a={F2R="1014:4560"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874997,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.17858,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
				{n="Quilt",c="ImageLabel",a={F2R="1014:4561"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.906188,0,1.035647,0)}},
				{n="Rim",c="Frame",a={F2R="1014:4562"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17858,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03517,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
				}}
			}},
			{n="Shade",c="Frame",a={F2R="1014:4563"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.18749,0)}}
			}},
			{n="LabelShadow",c="TextLabel",a={F2R="1014:4564"},p={Position=UDim2.new(0.187493,0,0.124894,0),Size=UDim2.new(0.624992,0,0.781251,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=35,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
				{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.00933,0),PaddingBottom=UDim.new(0.00933,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1398,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="XLabel",c="TextLabel",a={F2R="1014:4566"},p={Position=UDim2.new(0.187493,0,0.062447,0),Size=UDim2.new(0.624992,0,0.781251,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=35,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
				{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.00933,0),PaddingBottom=UDim.new(0.00933,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1398,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}}
		}},
		{n="Title",c="TextLabel",a={F2R="1014:4568"},p={Position=UDim2.new(0,0,0.021977,0),Size=UDim2.new(0.921717,0,0.065873,0),ZIndex=6,Text="DROP CHANCES (%) · ×3 LUCK",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=23,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.991},k={
			{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.087,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="BoxTabs",c="Frame",a={F2R="1014:4569"},p={Position=UDim2.new(0.012626,0,0.150289,0),Size=UDim2.new(0.176768,0,0.508671,0),ClipsDescendants=true,ZIndex=7},k={
			{n="Template",c="TextButton",a={F2R="T1014:4570"},p={Position=UDim2.new(0.042857,0,0.034091,0),Size=UDim2.new(0.914286,0,0.25,0),Visible=false,ZIndex=1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
				{n="Relief",c="Frame",a={F2R="A:3"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="T1014:4571"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02234,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="T1014:4572"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="T1014:4573"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.185938,0,0.610256,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="T1014:4574"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(2.265625,0,1.818182,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="T1014:4576"},p={Position=UDim2.new(-0.386207,0,-1.0375,0),Size=UDim2.new(1.206897,0,3.225,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="Rim",c="Frame",a={F2R="T1014:4572r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01203,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:4"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="T1014:4571"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02234,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="T1014:4572"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="T1014:4573"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.185938,0,0.610256,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="T1014:4574"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(2.265625,0,1.818182,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="T1014:4576"},p={Position=UDim2.new(-0.386207,0,-1.0375,0),Size=UDim2.new(1.206897,0,3.225,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="ST1014_45701"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="ST1014_45702"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="T1014:4572r"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01203,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818fa5")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="F2R_Shadow_BoxName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.257812,0,0.340909,0),Size=UDim2.new(0.484375,0,0.315721,0),ZIndex=3,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BoxName",c="TextLabel",a={F2R="T1014:4577"},p={Position=UDim2.new(0.257812,0,0.272727,0),Size=UDim2.new(0.484375,0,0.315721,0),ZIndex=4,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="T1014:4578"},p={Position=UDim2.new(0,0,-0.181818,0),Size=UDim2.new(0.84375,0,2.181818,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="Preview_1",c="TextButton",a={F2R="1014:4570"},p={Position=UDim2.new(0.042857,0,0.034091,0),Size=UDim2.new(0.914286,0,0.25,0),ZIndex=2},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
				{n="Relief",c="Frame",a={F2R="A:7"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4571"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02234,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4572"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4573"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.185938,0,0.610256,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4574"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(2.265625,0,1.818182,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4576"},p={Position=UDim2.new(-0.386207,0,-1.0375,0),Size=UDim2.new(1.206897,0,3.225,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4572r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01203,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:8"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4571"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02234,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4572"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4573"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.185938,0,0.610256,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4574"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(2.265625,0,1.818182,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4576"},p={Position=UDim2.new(-0.386207,0,-1.0375,0),Size=UDim2.new(1.206897,0,3.225,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1014_45705"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1014_45706"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4572r"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01203,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818fa5")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="F2R_Shadow_BoxName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.257812,0,0.340909,0),Size=UDim2.new(0.503906,0,0.315721,0),ZIndex=3,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BoxName",c="TextLabel",a={F2R="1014:4577"},p={Position=UDim2.new(0.257812,0,0.272727,0),Size=UDim2.new(0.503906,0,0.315721,0),ZIndex=4,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:4578"},p={Position=UDim2.new(0,0,-0.181818,0),Size=UDim2.new(0.84375,0,2.181818,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="Preview_2",c="TextButton",a={F2R="1014:4579"},p={Position=UDim2.new(0.042857,0,0.375,0),Size=UDim2.new(0.914286,0,0.25,0),ZIndex=3},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
				{n="Relief",c="Frame",a={F2R="A:9"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4580"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02234,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4581"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadcff"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4582"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.185938,0,0.610256,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4583"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(2.265625,0,1.818182,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4585"},p={Position=UDim2.new(-0.386207,0,-1.0375,0),Size=UDim2.new(1.206897,0,3.225,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4581r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01203,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffffe")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#fefeff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#fefeff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fefeff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:10"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4580"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02234,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4581"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4582"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.185938,0,0.610256,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4583"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(2.265625,0,1.818182,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4585"},p={Position=UDim2.new(-0.386207,0,-1.0375,0),Size=UDim2.new(1.206897,0,3.225,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="1162:4672"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="1162:4673"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4581r"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01203,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818fa5")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="F2R_Shadow_BoxName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.183594,0,0.454545,0),Size=UDim2.new(0.654687,0,0.315721,0),ZIndex=3,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BoxName",c="TextLabel",a={F2R="1014:4586"},p={Position=UDim2.new(0.183594,0,0.386364,0),Size=UDim2.new(0.654687,0,0.315721,0),ZIndex=4,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:4587"},p={Position=UDim2.new(0,0,-0.068182,0),Size=UDim2.new(0.84375,0,2.181818,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="Preview_3",c="TextButton",a={F2R="1014:4589"},p={Position=UDim2.new(0.042857,0,0.715909,0),Size=UDim2.new(0.914286,0,0.25,0),ZIndex=4},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
				{n="Relief",c="Frame",a={F2R="A:13"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4590"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02234,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4591"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4592"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.185938,0,0.610256,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4593"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(2.265625,0,1.818182,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4595"},p={Position=UDim2.new(-0.386207,0,-1.0375,0),Size=UDim2.new(1.206897,0,3.225,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4591r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01203,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:14"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4590"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02234,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4591"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4592"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.185938,0,0.610256,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4593"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(2.265625,0,1.818182,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4595"},p={Position=UDim2.new(-0.386207,0,-1.0375,0),Size=UDim2.new(1.206897,0,3.225,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1014_458911"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1014_458912"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4591r"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01203,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818fa5")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="F2R_Shadow_BoxName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.359375,0,0.340909,0),Size=UDim2.new(0.28125,0,0.315721,0),ZIndex=3,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BoxName",c="TextLabel",a={F2R="1014:4596"},p={Position=UDim2.new(0.359375,0,0.272727,0),Size=UDim2.new(0.28125,0,0.315721,0),ZIndex=4,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:4597"},p={Position=UDim2.new(0,0,-0.181818,0),Size=UDim2.new(0.84375,0,2.181818,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}}
		}},
		{n="ZoneBar",c="Frame",a={F2R="1014:4598"},p={Position=UDim2.new(0.199495,0,0.179191,0),Size=UDim2.new(0.378788,0,0.127168,0),ZIndex=8},k={
			{n="PrevButton",c="TextButton",a={F2R="1014:4599"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.146667,0,1,0),ZIndex=1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
				{n="Rectangle 1",c="Frame",a={F2R="1014:4600"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.11364,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Rectangle 2",c="Frame",a={F2R="1014:4601"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.11364,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
				}},
				{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4602"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.540909,0,0.610256,0)},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}}
				}},
				{n="Group 1",c="Frame",a={F2R="1014:4603"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(6.590909,0,1.818182,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
					{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4605"},p={Position=UDim2.new(-0.386207,0,-1.0375,0),Size=UDim2.new(1.206897,0,3.225,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:4606"},p={Position=UDim2.new(0,0,-0.181818,0),Size=UDim2.new(2.454545,0,2.181818,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="Chevron",c="ImageLabel",a={F2R="1014:4607"},p={Position=UDim2.new(0.25,0,0.193182,0),Size=UDim2.new(0.5,0,0.5,0),ZIndex=6,Image=(IMG["chevprev"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="NextButton",c="TextButton",a={F2R="1014:4610"},p={Position=UDim2.new(0.853333,0,0,0),Size=UDim2.new(0.146667,0,1,0),ZIndex=2},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
				{n="Rectangle 1",c="Frame",a={F2R="1014:4611"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.11364,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Rectangle 2",c="Frame",a={F2R="1014:4612"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.11364,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
				}},
				{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4613"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.540909,0,0.610256,0)},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.12821,0)}}
				}},
				{n="Group 1",c="Frame",a={F2R="1014:4614"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(6.590909,0,1.818182,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
					{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4616"},p={Position=UDim2.new(-0.386207,0,-1.0375,0),Size=UDim2.new(1.206897,0,3.225,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:4617"},p={Position=UDim2.new(0,0,-0.181818,0),Size=UDim2.new(2.454545,0,2.181818,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="Chevron",c="ImageLabel",a={F2R="1014:4618"},p={Position=UDim2.new(0.25,0,0.193182,0),Size=UDim2.new(0.5,0,0.5,0),ZIndex=6,Image=(IMG["chevnext"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="ZoneName",c="TextLabel",a={F2R="1014:4621"},p={Position=UDim2.new(0.166667,0,0.250054,0),Size=UDim2.new(0.666667,0,0.499892,0),ZIndex=3,Text="ZONE 3",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.219},k={
				{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0909,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}}
		}},
		{n="Note",c="TextLabel",a={F2R="1014:4622"},p={Position=UDim2.new(0.590909,0,0.757225,0),Size=UDim2.new(0.383838,0,0.093682,0),ZIndex=9,Text="The ×3 Luck boosts the boxes you open. Item chances: all versions.",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.235}},
		{n="Rarities",c="Frame",a={F2R="1014:4623"},p={Position=UDim2.new(0.199495,0,0.33526,0),Size=UDim2.new(0.378788,0,0.433526,0),ClipsDescendants=true,ZIndex=10},k={
			{n="Heading",c="TextLabel",a={F2R="1014:4624"},p={Position=UDim2.new(0.006667,0,0.013694,0),Size=UDim2.new(0.46,0,0.092612,0),ZIndex=1,Text="ITEM RARITY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
				{c="UITextSizeConstraint",p={MinTextSize=12.734}}
			}},
			{n="ColNow",c="TextLabel",a={F2R="1014:4625"},p={Position=UDim2.new(0.433333,0,0.013694,0),Size=UDim2.new(0.226667,0,0.092612,0),ZIndex=2,Text="NOW",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
				{c="UITextSizeConstraint",p={MinTextSize=12.734}}
			}},
			{n="ColAfter",c="TextLabel",a={F2R="1014:4626"},p={Position=UDim2.new(0.666667,0,0.013694,0),Size=UDim2.new(0.326667,0,0.092612,0),ZIndex=3,Text="AFTER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
				{c="UITextSizeConstraint",p={MinTextSize=12.734}}
			}},
			{n="Template",c="Frame",a={F2R="T1014:4627"},p={Position=UDim2.new(0,0,0.146667,0),Size=UDim2.new(1,0,0.253333,0),Visible=false,ZIndex=4,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="Pill",c="Frame",a={F2R="T1014:4629"},p={Position=UDim2.new(0.013333,0,0.105263,0),Size=UDim2.new(0.38,0,0.789474,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#2f9bff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2f9bff"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.01404,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="RarityName",c="TextLabel",a={F2R="T1014:4630"},p={Position=UDim2.new(0.013333,0,0.28675,0),Size=UDim2.new(0.38,0,0.426501,0),ZIndex=2,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="T1014:4631"},p={Position=UDim2.new(0.4,0,0.271517,0),Size=UDim2.new(0.253333,0,0.456965,0),ZIndex=3,Text="0.94%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="T1014:4632"},p={Position=UDim2.new(0.68,0,0.256285,0),Size=UDim2.new(0.306667,0,0.487429,0),ZIndex=4,Text="3.19%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#c8ff5a"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.188},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0947,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_1",c="Frame",a={F2R="1014:4627"},p={Position=UDim2.new(0,0,0.146667,0),Size=UDim2.new(1,0,0.253333,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="Pill",c="Frame",a={F2R="1014:4629"},p={Position=UDim2.new(0.013333,0,0.105263,0),Size=UDim2.new(0.38,0,0.789474,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#2f9bff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2f9bff"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.01404,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="RarityName",c="TextLabel",a={F2R="1014:4630"},p={Position=UDim2.new(0.013333,0,0.28675,0),Size=UDim2.new(0.38,0,0.426501,0),ZIndex=2,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4631"},p={Position=UDim2.new(0.4,0,0.271517,0),Size=UDim2.new(0.253333,0,0.456965,0),ZIndex=3,Text="0.94%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4632"},p={Position=UDim2.new(0.68,0,0.256285,0),Size=UDim2.new(0.306667,0,0.487429,0),ZIndex=4,Text="3.19%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#c8ff5a"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.188},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0947,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_2",c="Frame",a={F2R="1014:4633"},p={Position=UDim2.new(0,0,0.426667,0),Size=UDim2.new(1,0,0.253333,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="Pill",c="Frame",a={F2R="1014:4635"},p={Position=UDim2.new(0.013333,0,0.105263,0),Size=UDim2.new(0.38,0,0.789474,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#2fe08f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2fe08f"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.01404,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="RarityName",c="TextLabel",a={F2R="1014:4636"},p={Position=UDim2.new(0.013333,0,0.28675,0),Size=UDim2.new(0.38,0,0.426501,0),ZIndex=2,Text="UNCOMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4637"},p={Position=UDim2.new(0.4,0,0.271517,0),Size=UDim2.new(0.253333,0,0.456965,0),ZIndex=3,Text="72.96%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4638"},p={Position=UDim2.new(0.68,0,0.256285,0),Size=UDim2.new(0.306667,0,0.487429,0),ZIndex=4,Text="71.30%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffb054"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.188},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0947,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_3",c="Frame",a={F2R="1014:4639"},p={Position=UDim2.new(0,0,0.706667,0),Size=UDim2.new(1,0,0.253333,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="Pill",c="Frame",a={F2R="1014:4641"},p={Position=UDim2.new(0.013333,0,0.105263,0),Size=UDim2.new(0.38,0,0.789474,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#b0b7c3")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b0b7c3"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.01404,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="RarityName",c="TextLabel",a={F2R="1014:4642"},p={Position=UDim2.new(0.013333,0,0.28675,0),Size=UDim2.new(0.38,0,0.426501,0),ZIndex=2,Text="COMMON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4643"},p={Position=UDim2.new(0.4,0,0.271517,0),Size=UDim2.new(0.253333,0,0.456965,0),ZIndex=3,Text="26.10%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4644"},p={Position=UDim2.new(0.68,0,0.256285,0),Size=UDim2.new(0.306667,0,0.487429,0),ZIndex=4,Text="25.51%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffb054"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.188},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0947,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}}
		}},
		{n="Items",c="Frame",a={F2R="1014:4645"},p={Position=UDim2.new(0.590909,0,0.179191,0),Size=UDim2.new(0.383838,0,0.543353,0),ClipsDescendants=true,ZIndex=11},k={
			{n="Heading",c="TextLabel",a={F2R="1014:4646"},p={Position=UDim2.new(0.006579,0,0.010926,0),Size=UDim2.new(0.552632,0,0.073892,0),ZIndex=1,Text="ITEMS · ALL VERSIONS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21}},
			{n="ColNow",c="TextLabel",a={F2R="1014:4647"},p={Position=UDim2.new(0.493421,0,0.010926,0),Size=UDim2.new(0.190789,0,0.073892,0),ZIndex=2,Text="NOW",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
				{c="UITextSizeConstraint",p={MinTextSize=12.734}}
			}},
			{n="ColAfter",c="TextLabel",a={F2R="1014:4648"},p={Position=UDim2.new(0.710526,0,0.010926,0),Size=UDim2.new(0.223684,0,0.073892,0),ZIndex=3,Text="AFTER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
				{c="UITextSizeConstraint",p={MinTextSize=12.734}}
			}},
			{n="Template",c="Frame",a={F2R="T1014:4649"},p={Position=UDim2.new(0,0,0.117021,0),Size=UDim2.new(0.973684,0,0.159574,0),Visible=false,ZIndex=4,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="ItemName",c="TextLabel",a={F2R="T1014:4650"},p={Position=UDim2.new(0.027027,0,0.229883,0),Size=UDim2.new(0.574324,0,0.540234,0),ZIndex=1,Text="Decorated Tree",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="T1014:4651"},p={Position=UDim2.new(0.506757,0,0.229883,0),Size=UDim2.new(0.209459,0,0.540234,0),ZIndex=2,Text="0.27%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="T1014:4652"},p={Position=UDim2.new(0.72973,0,0.210589,0),Size=UDim2.new(0.236486,0,0.578822,0),ZIndex=3,Text="0.91%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#c8ff5a"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1059,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_1",c="Frame",a={F2R="1014:4649"},p={Position=UDim2.new(0,0,0.117021,0),Size=UDim2.new(0.973684,0,0.159574,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="ItemName",c="TextLabel",a={F2R="1014:4650"},p={Position=UDim2.new(0.027027,0,0.229883,0),Size=UDim2.new(0.574324,0,0.540234,0),ZIndex=1,Text="Decorated Tree",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4651"},p={Position=UDim2.new(0.506757,0,0.229883,0),Size=UDim2.new(0.209459,0,0.540234,0),ZIndex=2,Text="0.27%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4652"},p={Position=UDim2.new(0.72973,0,0.210589,0),Size=UDim2.new(0.236486,0,0.578822,0),ZIndex=3,Text="0.91%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#c8ff5a"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1059,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_2",c="Frame",a={F2R="1014:4653"},p={Position=UDim2.new(0,0,0.297872,0),Size=UDim2.new(0.973684,0,0.159574,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="ItemName",c="TextLabel",a={F2R="1014:4654"},p={Position=UDim2.new(0.027027,0,0.229883,0),Size=UDim2.new(0.574324,0,0.540234,0),ZIndex=1,Text="Golden Reindeer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4655"},p={Position=UDim2.new(0.506757,0,0.229883,0),Size=UDim2.new(0.209459,0,0.540234,0),ZIndex=2,Text="0.25%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4656"},p={Position=UDim2.new(0.72973,0,0.210589,0),Size=UDim2.new(0.236486,0,0.578822,0),ZIndex=3,Text="0.83%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#c8ff5a"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1059,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_3",c="Frame",a={F2R="1014:4657"},p={Position=UDim2.new(0,0,0.478723,0),Size=UDim2.new(0.973684,0,0.159574,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="ItemName",c="TextLabel",a={F2R="1014:4658"},p={Position=UDim2.new(0.027027,0,0.229883,0),Size=UDim2.new(0.574324,0,0.540234,0),ZIndex=1,Text="Crystal Snowflake",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4659"},p={Position=UDim2.new(0.506757,0,0.229883,0),Size=UDim2.new(0.209459,0,0.540234,0),ZIndex=2,Text="0.22%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4660"},p={Position=UDim2.new(0.72973,0,0.210589,0),Size=UDim2.new(0.236486,0,0.578822,0),ZIndex=3,Text="0.76%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#c8ff5a"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1059,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_4",c="Frame",a={F2R="1014:4661"},p={Position=UDim2.new(0,0,0.659574,0),Size=UDim2.new(0.973684,0,0.159574,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="ItemName",c="TextLabel",a={F2R="1014:4662"},p={Position=UDim2.new(0.027027,0,0.229883,0),Size=UDim2.new(0.574324,0,0.540234,0),ZIndex=1,Text="Santa's Sleigh",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4663"},p={Position=UDim2.new(0.506757,0,0.229883,0),Size=UDim2.new(0.209459,0,0.540234,0),ZIndex=2,Text="0.20%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4664"},p={Position=UDim2.new(0.72973,0,0.210589,0),Size=UDim2.new(0.236486,0,0.578822,0),ZIndex=3,Text="0.69%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#c8ff5a"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1059,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_5",c="Frame",a={F2R="1014:4665"},p={Position=UDim2.new(0,0,0.840426,0),Size=UDim2.new(0.973684,0,0.159574,0),ZIndex=9,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="ItemName",c="TextLabel",a={F2R="1014:4666"},p={Position=UDim2.new(0.027027,0,0.229883,0),Size=UDim2.new(0.574324,0,0.540234,0),ZIndex=1,Text="Snow Globe",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4667"},p={Position=UDim2.new(0.506757,0,0.229883,0),Size=UDim2.new(0.209459,0,0.540234,0),ZIndex=2,Text="20.92%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4668"},p={Position=UDim2.new(0.72973,0,0.210589,0),Size=UDim2.new(0.236486,0,0.578822,0),ZIndex=3,Text="20.45%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffb054"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1059,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="ScrollTrack",c="Frame",a={F2R="1014:4669"},p={Position=UDim2.new(0.980263,0,0.117021,0),Size=UDim2.new(0.016447,0,0.882979,0),ZIndex=10,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0},k={
				{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.2,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="ScrollThumb",c="Frame",a={F2R="1014:4670"},p={Position=UDim2.new(0.980263,0,0.117021,0),Size=UDim2.new(0.016447,0,0.489362,0),ZIndex=11,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
			}}
		}},
		{n="Heading",c="TextLabel",a={F2R="1014:4671"},p={Position=UDim2.new(0.020202,0,0.133104,0),Size=UDim2.new(0.15404,0,0.04015,0),Visible=false,ZIndex=12,Text="BOX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}}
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

--!nonstrict
-- f2r_ui_odds_667.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 1014:4672 « UI_ChanceDetails » (667 x 317). Noms des instances = noms des calques Figma.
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

assert(RunService:IsEdit(), "f2r_ui_odds_667.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui_odds_667.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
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
	["caf49ce0"] = "", -- Icon_lean_wiggle (caché dans la maquette)
	["chevnext"] = "", -- Chevron
	["chevprev"] = "", -- Chevron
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
	{n="Root",c="Frame",a={F2R="1014:4675"},p={Position=UDim2.new(0.5,0,0.545372,0),Size=UDim2.new(0.925787,0,0.850997,0),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=1},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=2.28902,DominantAxis=Enum.DominantAxis.Width}},
		{n="Body",c="Frame",a={F2R="1014:4676"},p={Position=UDim2.new(0.007576,0,0.063596,0),Size=UDim2.new(0.984849,0,0.936419,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.01852,0)}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0f1730")),ColorSequenceKeypoint.new(1,Color3.fromHex("#060a16"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00385,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="RibbonLip",c="Frame",a={F2R="1014:4677"},p={Position=UDim2.new(0,0,0.011584,0),Size=UDim2.new(1,0,0.109829,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.10527,0)}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00379,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="RibbonFace",c="Frame",a={F2R="1014:4678"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.109829,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.10527,0)}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#aadbff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#62b1e8"))}),Rotation=90}}
		}},
		{n="RibbonGloss",c="Frame",a={F2R="1014:4679"},p={Position=UDim2.new(0.002526,0,0.005794,0),Size=UDim2.new(0.994949,0,0.026011,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.72},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.33333,0)}}
		}},
		{n="Close",c="TextButton",a={F2R="1014:4680"},p={Position=UDim2.new(0.934343,0,-0.011584,0),Size=UDim2.new(0.05813,0,0.13306,0),ZIndex=5},k={
			{n="Lip",c="Frame",a={F2R="1014:4681"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.18749,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06486,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Face",c="Frame",a={F2R="1014:4682"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874997,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.17859,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
				{n="Quilt",c="ImageLabel",a={F2R="1014:4683"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.906812,0,1.03636,0)}},
				{n="Rim",c="Frame",a={F2R="1014:4684"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17859,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03516,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
				}}
			}},
			{n="Shade",c="Frame",a={F2R="1014:4685"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.18749,0)}}
			}},
			{n="LabelShadow",c="TextLabel",a={F2R="1014:4686"},p={Position=UDim2.new(0.187491,0,0.12492,0),Size=UDim2.new(0.625017,0,0.781251,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.179},k={
				{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1362,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="XLabel",c="TextLabel",a={F2R="1014:4688"},p={Position=UDim2.new(0.187491,0,0.062683,0),Size=UDim2.new(0.625017,0,0.781251,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.179},k={
				{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1362,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}}
		}},
		{n="Title",c="TextLabel",a={F2R="1014:4690"},p={Position=UDim2.new(0,0,0.021991,0),Size=UDim2.new(0.921717,0,0.065873,0),ZIndex=6,Text="DROP CHANCES (%) · ×3 LUCK",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=18,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.987},k={
			{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0866,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="BoxTabs",c="Frame",a={F2R="1014:4691"},p={Position=UDim2.new(0.012627,0,0.150304,0),Size=UDim2.new(0.176768,0,0.652417,0),ClipsDescendants=true,ZIndex=7},k={
			{n="Template",c="TextButton",a={F2R="T1014:4692"},p={Position=UDim2.new(0.054968,0,-0.306818,0),Size=UDim2.new(0.890064,0,0.25,0),Visible=false,ZIndex=1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.08859,0)}},
				{n="Relief",c="Frame",a={F2R="A:3"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="T1014:4693"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.08859,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="T1014:4694"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="T1014:4695"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.194537,0,0.484615,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="T1014:4696"},p={Position=UDim2.new(0,0,-0.000364,0),Size=UDim2.new(2.327285,0,1.417591,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="T1014:4698"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="Rim",c="Frame",a={F2R="T1014:4694r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01585,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:4"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="T1014:4693"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="T1014:4694"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="T1014:4695"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.194537,0,0.484615,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="T1014:4696"},p={Position=UDim2.new(0,0,0.113273,0),Size=UDim2.new(2.327285,0,1.417591,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="T1014:4698"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="ST1014_46921"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="ST1014_46922"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="T1014:4694r"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01585,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818fa5")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="F2R_Shadow_BoxName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.314727,0,0.325886,0),Size=UDim2.new(0.370546,0,0.315721,0),ZIndex=3,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BoxName",c="TextLabel",a={F2R="T1014:4699"},p={Position=UDim2.new(0.314727,0,0.272727,0),Size=UDim2.new(0.370546,0,0.315721,0),ZIndex=4,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="T1014:4700"},p={Position=UDim2.new(0,0,-0.141682,0),Size=UDim2.new(0.866717,0,1.701091,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="Preview_1",c="TextButton",a={F2R="1014:4692"},p={Position=UDim2.new(0.054968,0,-0.306818,0),Size=UDim2.new(0.890064,0,0.25,0),ZIndex=2},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.08859,0)}},
				{n="Relief",c="Frame",a={F2R="A:7"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4693"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.08859,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4694"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4695"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.194537,0,0.484615,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4696"},p={Position=UDim2.new(0,0,-0.000364,0),Size=UDim2.new(2.327285,0,1.417591,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4698"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4694r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01585,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:8"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4693"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4694"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4695"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.194537,0,0.484615,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4696"},p={Position=UDim2.new(0,0,0.113273,0),Size=UDim2.new(2.327285,0,1.417591,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4698"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1014_46925"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1014_46926"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4694r"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01585,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818fa5")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="F2R_Shadow_BoxName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.314727,0,0.325886,0),Size=UDim2.new(0.370546,0,0.315721,0),ZIndex=3,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BoxName",c="TextLabel",a={F2R="1014:4699"},p={Position=UDim2.new(0.314727,0,0.272727,0),Size=UDim2.new(0.370546,0,0.315721,0),ZIndex=4,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:4700"},p={Position=UDim2.new(0,0,-0.141682,0),Size=UDim2.new(0.866717,0,1.701091,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="Preview_2",c="TextButton",a={F2R="1014:4701"},p={Position=UDim2.new(0.054968,0,0.034091,0),Size=UDim2.new(0.890064,0,0.25,0),ZIndex=3},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.08859,0)}},
				{n="Relief",c="Frame",a={F2R="A:11"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4702"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.08859,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4703"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4704"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.194537,0,0.484615,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4705"},p={Position=UDim2.new(0,0,-0.000364,0),Size=UDim2.new(2.327285,0,1.417591,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4707"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4703r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01585,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:12"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4702"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4703"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4704"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.194537,0,0.484615,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4705"},p={Position=UDim2.new(0,0,0.113273,0),Size=UDim2.new(2.327285,0,1.417591,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4707"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1014_47019"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1014_470110"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4703r"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01585,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818fa5")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="F2R_Shadow_BoxName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.345606,0,0.325886,0),Size=UDim2.new(0.333491,0,0.315721,0),ZIndex=3,Text="EPIC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BoxName",c="TextLabel",a={F2R="1014:4708"},p={Position=UDim2.new(0.345606,0,0.272727,0),Size=UDim2.new(0.333491,0,0.315721,0),ZIndex=4,Text="EPIC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:4709"},p={Position=UDim2.new(0,0,-0.141682,0),Size=UDim2.new(0.866717,0,1.701091,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="Preview_3",c="TextButton",a={F2R="1014:4710"},p={Position=UDim2.new(0.054968,0,0.375,0),Size=UDim2.new(0.890064,0,0.25,0),ZIndex=4},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.08859,0)}},
				{n="Relief",c="Frame",a={F2R="A:13"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4711"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.08859,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4712"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadcff"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4713"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.194537,0,0.484615,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4714"},p={Position=UDim2.new(0,0,-0.000364,0),Size=UDim2.new(2.327285,0,1.417591,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4716"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4712r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01585,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffffe")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#fefeff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#fefeff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fefeff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:14"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4711"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4712"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4713"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.194537,0,0.484615,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4714"},p={Position=UDim2.new(0,0,0.113273,0),Size=UDim2.new(2.327285,0,1.417591,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4716"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="1162:4674"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="1162:4675"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4712r"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01585,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818fa5")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="F2R_Shadow_BoxName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.088283,0,0.439523,0),Size=UDim2.new(0.846079,0,0.315721,0),ZIndex=3,Text="LEGENDARY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BoxName",c="TextLabel",a={F2R="1014:4717"},p={Position=UDim2.new(0.088283,0,0.386364,0),Size=UDim2.new(0.846079,0,0.315721,0),ZIndex=4,Text="LEGENDARY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:4718"},p={Position=UDim2.new(0,0,-0.028045,0),Size=UDim2.new(0.866717,0,1.701091,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="Preview_4",c="TextButton",a={F2R="1014:4719"},p={Position=UDim2.new(0.054968,0,0.715909,0),Size=UDim2.new(0.890064,0,0.25,0),ZIndex=5},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.08859,0)}},
				{n="Relief",c="Frame",a={F2R="A:17"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4720"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.08859,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4721"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4722"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.194537,0,0.484615,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4723"},p={Position=UDim2.new(0,0,-0.000364,0),Size=UDim2.new(2.327285,0,1.417591,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4725"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4721r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01585,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:18"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4720"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4721"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4722"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.194537,0,0.484615,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4723"},p={Position=UDim2.new(0,0,0.113273,0),Size=UDim2.new(2.327285,0,1.417591,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4725"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1014_471915"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1014_471916"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4721r"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01585,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818fa5")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="F2R_Shadow_BoxName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.23753,0,0.325886,0),Size=UDim2.new(0.546555,0,0.315721,0),ZIndex=3,Text="MYTHIC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BoxName",c="TextLabel",a={F2R="1014:4726"},p={Position=UDim2.new(0.23753,0,0.272727,0),Size=UDim2.new(0.546555,0,0.315721,0),ZIndex=4,Text="MYTHIC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:4727"},p={Position=UDim2.new(0,0,-0.141682,0),Size=UDim2.new(0.866717,0,1.701091,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="Preview_5",c="TextButton",a={F2R="1014:4728"},p={Position=UDim2.new(0.054968,0,1.056818,0),Size=UDim2.new(0.890064,0,0.25,0),ZIndex=6},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.08859,0)}},
				{n="Relief",c="Frame",a={F2R="A:21"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4729"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.08859,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4730"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4731"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.194537,0,0.484615,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4732"},p={Position=UDim2.new(0,0,-0.000364,0),Size=UDim2.new(2.327285,0,1.417591,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4734"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4730r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01585,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:22"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1014:4729"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02944,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1014:4730"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4731"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.194537,0,0.484615,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1014:4732"},p={Position=UDim2.new(0,0,0.113273,0),Size=UDim2.new(2.327285,0,1.417591,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4734"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1014_472819"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1014_472820"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}},
					{n="Rim",c="Frame",a={F2R="1014:4730r"},p={Position=UDim2.new(0,0,0.113636,0),Size=UDim2.new(1,0,0.886364,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09995,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01585,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818fa5")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#a7b9ce")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="F2R_Shadow_BoxName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.242677,0,0.325886,0),Size=UDim2.new(0.536262,0,0.315721,0),ZIndex=3,Text="SECRET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BoxName",c="TextLabel",a={F2R="1014:4735"},p={Position=UDim2.new(0.242677,0,0.272727,0),Size=UDim2.new(0.536262,0,0.315721,0),ZIndex=4,Text="SECRET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:4736"},p={Position=UDim2.new(0,0,-0.141682,0),Size=UDim2.new(0.866717,0,1.701091,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}}
		}},
		{n="ZoneBar",c="Frame",a={F2R="1014:4738"},p={Position=UDim2.new(0.199495,0,0.179207,0),Size=UDim2.new(0.378789,0,0.127169,0),ZIndex=8},k={
			{n="PrevButton",c="TextButton",a={F2R="1014:4739"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.146668,0,1,0),ZIndex=1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.11362,0)}},
				{n="Rectangle 1",c="Frame",a={F2R="1014:4740"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11362,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.11362,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Rectangle 2",c="Frame",a={F2R="1014:4741"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886346,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.12819,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.11362,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
				}},
				{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4742"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886346,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.550924,0,0.621567,0)},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.12819,0)}}
				}},
				{n="Group 1",c="Frame",a={F2R="1014:4743"},p={Position=UDim2.new(0,0,-0.000466,0),Size=UDim2.new(6.59083,0,1.818166,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4745"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:4746"},p={Position=UDim2.new(0,0,-0.181717,0),Size=UDim2.new(2.454527,0,2.181776,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="Chevron",c="ImageLabel",a={F2R="1014:4747"},p={Position=UDim2.new(0.249985,0,0.193115,0),Size=UDim2.new(0.5,0,0.5,0),ZIndex=6,Image=(IMG["chevprev"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="NextButton",c="TextButton",a={F2R="1014:4750"},p={Position=UDim2.new(0.853332,0,0,0),Size=UDim2.new(0.146668,0,1,0),ZIndex=2},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.11362,0)}},
				{n="Rectangle 1",c="Frame",a={F2R="1014:4751"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11362,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.11362,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Rectangle 2",c="Frame",a={F2R="1014:4752"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886346,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.12819,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.11362,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
				}},
				{n="Rectangle 3",c="ImageLabel",a={F2R="1014:4753"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.886346,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.550924,0,0.621567,0)},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.12819,0)}}
				}},
				{n="Group 1",c="Frame",a={F2R="1014:4754"},p={Position=UDim2.new(-0.000029,0,-0.000466,0),Size=UDim2.new(6.59083,0,1.818166,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{n="Sunburst_spin",c="ImageLabel",a={F2R="1014:4756"},p={Position=UDim2.new(-0.386206,0,-1.037596,0),Size=UDim2.new(1.206895,0,3.224982,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
				}},
				{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1014:4757"},p={Position=UDim2.new(0,0,-0.181717,0),Size=UDim2.new(2.454527,0,2.181776,0),Visible=false,ZIndex=5,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="Chevron",c="ImageLabel",a={F2R="1014:4758"},p={Position=UDim2.new(0.249985,0,0.193115,0),Size=UDim2.new(0.5,0,0.5,0),ZIndex=6,Image=(IMG["chevnext"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="ZoneName",c="TextLabel",a={F2R="1014:4761"},p={Position=UDim2.new(0.166664,0,0.250053,0),Size=UDim2.new(0.666664,0,0.499894,0),ZIndex=3,Text="ZONE 6",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.23},k={
				{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0917,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}}
		}},
		{n="Note",c="TextLabel",a={F2R="1014:4762"},p={Position=UDim2.new(0.59091,0,0.757253,0),Size=UDim2.new(0.383838,0,0.093679,0),ZIndex=9,Text="The ×3 Luck boosts the boxes you open. Item chances: all versions.",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.185}},
		{n="Rarities",c="Frame",a={F2R="1014:4763"},p={Position=UDim2.new(0.199495,0,0.335246,0),Size=UDim2.new(0.378789,0,0.433528,0),ClipsDescendants=true,ZIndex=10},k={
			{n="Heading",c="TextLabel",a={F2R="1014:4764"},p={Position=UDim2.new(0.008551,0,0.030795,0),Size=UDim2.new(0.458115,0,0.092611,0),ZIndex=1,Text="ITEM RARITY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=11,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.2}},
			{n="ColNow",c="TextLabel",a={F2R="1014:4765"},p={Position=UDim2.new(0.433331,0,0.021522,0),Size=UDim2.new(0.224782,0,0.111158,0),ZIndex=2,Text="NOW",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=11,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.2},k={
				{c="UITextSizeConstraint",p={MinTextSize=12.734}}
			}},
			{n="ColAfter",c="TextLabel",a={F2R="1014:4766"},p={Position=UDim2.new(0.666668,0,0.021522,0),Size=UDim2.new(0.324781,0,0.111158,0),ZIndex=3,Text="AFTER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=11,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.2},k={
				{c="UITextSizeConstraint",p={MinTextSize=12.734}}
			}},
			{n="Template",c="Frame",a={F2R="T1014:4767"},p={Position=UDim2.new(0,0,0.146694,0),Size=UDim2.new(1,0,0.253337,0),Visible=false,ZIndex=4,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="Pill",c="Frame",a={F2R="T1014:4769"},p={Position=UDim2.new(0.01333,0,0.105475,0),Size=UDim2.new(0.380001,0,0.789456,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.01403,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="RarityName",c="TextLabel",a={F2R="T1014:4770"},p={Position=UDim2.new(0.01333,0,0.280815,0),Size=UDim2.new(0.380001,0,0.438774,0),ZIndex=2,Text="LEGENDARY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="T1014:4771"},p={Position=UDim2.new(0.400001,0,0.271523,0),Size=UDim2.new(0.253333,0,0.456955,0),ZIndex=3,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.179},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0891,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="T1014:4772"},p={Position=UDim2.new(0.679998,0,0.256284,0),Size=UDim2.new(0.306667,0,0.487431,0),ZIndex=4,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.257},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_1",c="Frame",a={F2R="1014:4767"},p={Position=UDim2.new(0,0,0.146694,0),Size=UDim2.new(1,0,0.253337,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="Pill",c="Frame",a={F2R="1014:4769"},p={Position=UDim2.new(0.01333,0,0.105475,0),Size=UDim2.new(0.380001,0,0.789456,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.01403,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="RarityName",c="TextLabel",a={F2R="1014:4770"},p={Position=UDim2.new(0.01333,0,0.280815,0),Size=UDim2.new(0.380001,0,0.438774,0),ZIndex=2,Text="LEGENDARY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4771"},p={Position=UDim2.new(0.400001,0,0.271523,0),Size=UDim2.new(0.253333,0,0.456955,0),ZIndex=3,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.179},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0891,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4772"},p={Position=UDim2.new(0.679998,0,0.256284,0),Size=UDim2.new(0.306667,0,0.487431,0),ZIndex=4,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.257},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_2",c="Frame",a={F2R="1014:4773"},p={Position=UDim2.new(0,0,0.426726,0),Size=UDim2.new(1,0,0.253337,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="Pill",c="Frame",a={F2R="1014:4775"},p={Position=UDim2.new(0.01333,0,0.104935,0),Size=UDim2.new(0.380001,0,0.789456,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#a854f7"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.01403,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="RarityName",c="TextLabel",a={F2R="1014:4776"},p={Position=UDim2.new(0.01333,0,0.280275,0),Size=UDim2.new(0.380001,0,0.438774,0),ZIndex=2,Text="EPIC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4777"},p={Position=UDim2.new(0.400001,0,0.271523,0),Size=UDim2.new(0.253333,0,0.456955,0),ZIndex=3,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.179},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0891,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4778"},p={Position=UDim2.new(0.679998,0,0.256284,0),Size=UDim2.new(0.306667,0,0.487431,0),ZIndex=4,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.257},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_3",c="Frame",a={F2R="1014:4779"},p={Position=UDim2.new(0,0,0.706758,0),Size=UDim2.new(1,0,0.253337,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="Pill",c="Frame",a={F2R="1014:4781"},p={Position=UDim2.new(0.01333,0,0.104935,0),Size=UDim2.new(0.380001,0,0.789456,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#2e9cff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.01403,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="RarityName",c="TextLabel",a={F2R="1014:4782"},p={Position=UDim2.new(0.01333,0,0.280275,0),Size=UDim2.new(0.380001,0,0.438774,0),ZIndex=2,Text="RARE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4783"},p={Position=UDim2.new(0.400001,0,0.271523,0),Size=UDim2.new(0.253333,0,0.456955,0),ZIndex=3,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.179},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0891,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4784"},p={Position=UDim2.new(0.679998,0,0.256284,0),Size=UDim2.new(0.306667,0,0.487431,0),ZIndex=4,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.257},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}}
		}},
		{n="Items",c="Frame",a={F2R="1014:4785"},p={Position=UDim2.new(0.59091,0,0.179207,0),Size=UDim2.new(0.383838,0,0.543352,0),ClipsDescendants=true,ZIndex=11},k={
			{n="Heading",c="TextLabel",a={F2R="1014:4786"},p={Position=UDim2.new(0.008438,0,0.024571,0),Size=UDim2.new(0.550772,0,0.073892,0),ZIndex=1,Text="ITEMS · ALL VERSIONS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=11,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.2}},
			{n="ColNow",c="TextLabel",a={F2R="1014:4787"},p={Position=UDim2.new(0.493418,0,0.017172,0),Size=UDim2.new(0.188929,0,0.08869,0),ZIndex=2,Text="NOW",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=11,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.2},k={
				{c="UITextSizeConstraint",p={MinTextSize=12.734}}
			}},
			{n="ColAfter",c="TextLabel",a={F2R="1014:4788"},p={Position=UDim2.new(0.710527,0,0.017172,0),Size=UDim2.new(0.221825,0,0.08869,0),ZIndex=3,Text="AFTER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=11,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.2},k={
				{c="UITextSizeConstraint",p={MinTextSize=12.734}}
			}},
			{n="Template",c="Frame",a={F2R="T1014:4789"},p={Position=UDim2.new(0,0,0.117043,0),Size=UDim2.new(0.973686,0,0.159574,0),Visible=false,ZIndex=4,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="ItemName",c="TextLabel",a={F2R="T1014:4790"},p={Position=UDim2.new(0.027025,0,0.222103,0),Size=UDim2.new(0.574323,0,0.555793,0),ZIndex=1,Text="Item A",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="T1014:4791"},p={Position=UDim2.new(0.506753,0,0.222103,0),Size=UDim2.new(0.209461,0,0.555793,0),ZIndex=2,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="T1014:4792"},p={Position=UDim2.new(0.729729,0,0.210589,0),Size=UDim2.new(0.236486,0,0.578822,0),ZIndex=3,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.179},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_1",c="Frame",a={F2R="1014:4789"},p={Position=UDim2.new(0,0,0.117043,0),Size=UDim2.new(0.973686,0,0.159574,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="ItemName",c="TextLabel",a={F2R="1014:4790"},p={Position=UDim2.new(0.027025,0,0.222103,0),Size=UDim2.new(0.574323,0,0.555793,0),ZIndex=1,Text="Item A",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4791"},p={Position=UDim2.new(0.506753,0,0.222103,0),Size=UDim2.new(0.209461,0,0.555793,0),ZIndex=2,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4792"},p={Position=UDim2.new(0.729729,0,0.210589,0),Size=UDim2.new(0.236486,0,0.578822,0),ZIndex=3,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.179},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_2",c="Frame",a={F2R="1014:4793"},p={Position=UDim2.new(0,0,0.297835,0),Size=UDim2.new(0.973686,0,0.159574,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="ItemName",c="TextLabel",a={F2R="1014:4794"},p={Position=UDim2.new(0.027025,0,0.222103,0),Size=UDim2.new(0.574323,0,0.555793,0),ZIndex=1,Text="Item B",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4795"},p={Position=UDim2.new(0.506753,0,0.222103,0),Size=UDim2.new(0.209461,0,0.555793,0),ZIndex=2,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4796"},p={Position=UDim2.new(0.729729,0,0.210589,0),Size=UDim2.new(0.236486,0,0.578822,0),ZIndex=3,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.179},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_3",c="Frame",a={F2R="1014:4797"},p={Position=UDim2.new(0,0,0.478735,0),Size=UDim2.new(0.973686,0,0.159574,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="ItemName",c="TextLabel",a={F2R="1014:4798"},p={Position=UDim2.new(0.027025,0,0.222103,0),Size=UDim2.new(0.574323,0,0.555793,0),ZIndex=1,Text="Item C",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4799"},p={Position=UDim2.new(0.506753,0,0.222103,0),Size=UDim2.new(0.209461,0,0.555793,0),ZIndex=2,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4800"},p={Position=UDim2.new(0.729729,0,0.210589,0),Size=UDim2.new(0.236486,0,0.578822,0),ZIndex=3,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.179},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_4",c="Frame",a={F2R="1014:4801"},p={Position=UDim2.new(0,0,0.659526,0),Size=UDim2.new(0.973686,0,0.159574,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="ItemName",c="TextLabel",a={F2R="1014:4802"},p={Position=UDim2.new(0.027025,0,0.222103,0),Size=UDim2.new(0.574323,0,0.555793,0),ZIndex=1,Text="Item D",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4803"},p={Position=UDim2.new(0.506753,0,0.222103,0),Size=UDim2.new(0.209461,0,0.555793,0),ZIndex=2,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4804"},p={Position=UDim2.new(0.729729,0,0.210589,0),Size=UDim2.new(0.236486,0,0.578822,0),ZIndex=3,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.179},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="Preview_5",c="Frame",a={F2R="1014:4805"},p={Position=UDim2.new(0,0,0.840426,0),Size=UDim2.new(0.973686,0,0.159574,0),ZIndex=9,BackgroundColor3=Color3.fromHex("#131b38"),BackgroundTransparency=0},k={
				{n="ItemName",c="TextLabel",a={F2R="1014:4806"},p={Position=UDim2.new(0.027025,0,0.222103,0),Size=UDim2.new(0.574323,0,0.555793,0),ZIndex=1,Text="Item E",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Now",c="TextLabel",a={F2R="1014:4807"},p={Position=UDim2.new(0.506753,0,0.222103,0),Size=UDim2.new(0.209461,0,0.555793,0),ZIndex=2,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.185},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.0959,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="After",c="TextLabel",a={F2R="1014:4808"},p={Position=UDim2.new(0.729729,0,0.210589,0),Size=UDim2.new(0.236486,0,0.578822,0),ZIndex=3,Text="xx.xx%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#dbe5f5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.179},k={
					{c="UITextSizeConstraint",p={MinTextSize=12.734}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="ScrollTrack",c="Frame",a={F2R="1014:4809"},p={Position=UDim2.new(0.980263,0,0.117043,0),Size=UDim2.new(0.016446,0,0.882984,0),ZIndex=10,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0},k={
				{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.2001,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="ScrollThumb",c="Frame",a={F2R="1014:4810"},p={Position=UDim2.new(0.980263,0,0.117043,0),Size=UDim2.new(0.016446,0,0.489364,0),ZIndex=11,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
			}}
		}},
		{n="Heading",c="TextLabel",a={F2R="1014:4811"},p={Position=UDim2.new(0.020202,0,0.110935,0),Size=UDim2.new(0.15404,0,0.04819,0),Visible=false,ZIndex=12,Text="BOX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=11,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.2},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}}
		}},
		{n="TabsScrollTrack",c="Frame",a={F2R="1014:4812"},p={Position=UDim2.new(0.183079,0,0.172546,0),Size=UDim2.new(0.006316,0,0.607934,0),ZIndex=13,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0},k={
			{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.2,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="TabsScrollThumb",c="Frame",a={F2R="1014:4813"},p={Position=UDim2.new(0.183079,0,0.172546,0),Size=UDim2.new(0.006316,0,0.363278,0),ZIndex=14,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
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

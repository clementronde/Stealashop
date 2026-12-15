--!nonstrict
-- f2r_ui_feedback.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 760:4647 « UI_Feedback » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_Feedback_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_Feedback_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_Feedback, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   (aucune)
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   214bdeef = rbxassetid://113386846132929 : Weld Surface (losanges en tuile des boutons) (PNG exporté de Figma (data/images/214bdeef.png) ; à publier ou à remplacer par Quilt si Clément confirme que c'est la même texture)
--   48d6dcc4 = rbxassetid://113386846132929 : Quilt (motif de CLAIM et de la croix) (Decal 75195276960665 -> Texture (lot 19))
--   63a95130 = rbxassetid://70682642272028 : Sunburst (soleil des boutons) (Boutons_valides.md : rbxassetid://70682642272028 (caché sur BUY))
--
local DRY_RUN = true
-- Capture d'une vue (facultatif) : POSE = { Tab = "AbuseTab", Sections = { "AdminAbuseSection" } } ; nil = état par défaut de la maquette.
local POSE: { Tab: string, Sections: { string }? }? = nil

local SCREEN = "UI_Feedback_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_Feedback"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui_feedback.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui_feedback.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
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
	{n="Window",c="Frame",a={F2R="760:4650"},p={Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0.65,0,0.8,0),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
		{c="UICorner",p={CornerRadius=UDim.new(0.00714,0)}},
		{c="UIAspectRatioConstraint",p={AspectRatio=2.21429,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}},
		{c="UISizeConstraint",p={MaxSize=Vector2.new(1000,451.61)}},
		{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
		{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=0.01429,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
		{n="InnerLine",c="Frame",a={F2R="760:4651"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
			{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.005,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Header",c="Frame",a={F2R="1220:4549"},p={Position=UDim2.new(-0.022581,0,-0.059989,0),Size=UDim2.new(1.045161,0,0.171429,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.08333,0)}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#4fb0ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1f78e0"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.07083,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="Title",c="TextLabel",a={F2R="1220:4550"},p={Position=UDim2.new(0.04321,0,0.339521,0),Size=UDim2.new(0.166821,0,0.474834,0),ZIndex=1,Text="FEEDBACK",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=23,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=0.991},k={
				{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.1148,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="CloseButton",c="TextButton",a={F2R="1220:4551"},p={Position=UDim2.new(0.919526,0,0.041667,0),Size=UDim2.new(0.068128,0,0.919729,0),ZIndex=2},k={
				{n="Lip",c="Frame",a={F2R="1220:4552"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.18751,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06485,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Face",c="Frame",a={F2R="1220:4553"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875008,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
					{n="Quilt",c="ImageLabel",a={F2R="1220:4554"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.90697,0,1.036527,0)}},
					{n="Rim",c="Frame",a={F2R="1220:4555"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04018,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Shade",c="Frame",a={F2R="1220:4556"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.18751,0)}}
				}},
				{n="LabelShadow",c="TextLabel",a={F2R="1220:4557"},p={Position=UDim2.new(0.18751,0,0.124946,0),Size=UDim2.new(0.625003,0,0.781254,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=34,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.195},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.00933,0),PaddingBottom=UDim.new(0.00933,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.138,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="XLabel",c="TextLabel",a={F2R="1220:4559"},p={Position=UDim2.new(0.18751,0,0.06951,0),Size=UDim2.new(0.625003,0,0.781254,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=34,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.195},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.00933,0),PaddingBottom=UDim.new(0.00933,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.138,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}}
		}},
		{n="Hint",c="TextLabel",a={F2R="760:4664"},p={Position=UDim2.new(0.029032,0,0.149275,0),Size=UDim2.new(0.45948,0,0.051912,0),ZIndex=3,Text="TELL US WHAT TO FIX OR WHAT TO ADD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}}
		}},
		{n="BugButton",c="TextButton",a={F2R="760:4665"},p={Position=UDim2.new(0.029032,0,0.224275,0),Size=UDim2.new(0.225806,0,0.157143,0),ZIndex=4},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
			{n="Relief",c="Frame",a={F2R="A:1"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1},k={
				{n="Rectangle 1",c="Frame",a={F2R="760:4666"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.998729,0,1.000045,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#8f1a26"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05554,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Rectangle 2",c="Frame",a={F2R="760:4667"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f0414f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c92533"))}),Rotation=-90}}
				}},
				{n="Rectangle 3",c="ImageLabel",a={F2R="760:4668"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff3a4b"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.085108,0,0.304262,0)},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
				}},
				{n="Group 1",c="Frame",a={F2R="760:4669"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.998729,0,0.888886,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{n="Sunburst_spin",c="ImageLabel",a={F2R="760:4671"},p={Position=UDim2.new(-0.111892,0,-1.037509,0),Size=UDim2.new(1.223777,0,3.225001,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
				}},
				{n="Rim",c="Frame",a={F2R="760:4667r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=5},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03938,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
				}}
			}},
			{n="Pressed",c="Frame",a={F2R="A:2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
				{n="Rectangle 1",c="Frame",a={F2R="760:4666"},p={Position=UDim2.new(0,0,0.111159,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#8f1a26"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.07313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Rectangle 2",c="Frame",a={F2R="760:4667"},p={Position=UDim2.new(0,0,0.111159,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c53541")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a51e2a"))}),Rotation=-90}}
				}},
				{n="Rectangle 3",c="ImageLabel",a={F2R="760:4668"},p={Position=UDim2.new(0,0,0.111159,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff3a4b"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.085108,0,0.304262,0)},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
				}},
				{n="Group 1",c="Frame",a={F2R="760:4669"},p={Position=UDim2.new(0,0,0.111159,0),Size=UDim2.new(0.998729,0,0.888886,0),ClipsDescendants=true,ZIndex=4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{n="Sunburst_spin",c="ImageLabel",a={F2R="760:4671"},p={Position=UDim2.new(-0.111892,0,-1.037509,0),Size=UDim2.new(1.223777,0,3.225001,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
				}},
				{n="InnerTop",c="Frame",a={F2R="1163:4653"},p={Position=UDim2.new(0,0,0.111159,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
				}},
				{n="InnerSides",c="Frame",a={F2R="1163:4654"},p={Position=UDim2.new(0,0,0.111159,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
				}}
			}},
			{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.382143,0,0.405659,0),Size=UDim2.new(0.235714,0,0.368342,0),ZIndex=3,Text="BUG",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.147,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Label",c="TextLabel",a={F2R="760:4672"},p={Position=UDim2.new(0.382143,0,0.362386,0),Size=UDim2.new(0.235714,0,0.368342,0),ZIndex=4,Text="BUG",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.147,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}}
		}},
		{n="IdeaButton",c="TextButton",a={F2R="760:4674"},p={Position=UDim2.new(0.270968,0,0.224275,0),Size=UDim2.new(0.225806,0,0.157143,0),ZIndex=5},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
			{n="Relief",c="Frame",a={F2R="A:5"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
				{n="Rectangle 1",c="Frame",a={F2R="760:4675"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.998729,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Rectangle 2",c="Frame",a={F2R="760:4676"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}}
				}},
				{n="Rectangle 3",c="ImageLabel",a={F2R="760:4677"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.085108,0,0.304262,0)},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
				}},
				{n="Group 1",c="Frame",a={F2R="760:4678"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.998729,0,0.888886,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{n="Sunburst_spin",c="ImageLabel",a={F2R="760:4680"},p={Position=UDim2.new(-0.111892,0,-1.037509,0),Size=UDim2.new(1.223777,0,3.225001,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
				}},
				{n="Rim",c="Frame",a={F2R="760:4676r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=5},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03938,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
				}}
			}},
			{n="Pressed",c="Frame",a={F2R="A:6"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
				{n="Rectangle 1",c="Frame",a={F2R="760:4675"},p={Position=UDim2.new(0,0,0.111114,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.07313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Rectangle 2",c="Frame",a={F2R="760:4676"},p={Position=UDim2.new(0,0,0.111114,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}}
				}},
				{n="Rectangle 3",c="ImageLabel",a={F2R="760:4677"},p={Position=UDim2.new(0,0,0.111114,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.085108,0,0.304262,0)},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
				}},
				{n="Group 1",c="Frame",a={F2R="760:4678"},p={Position=UDim2.new(0,0,0.111114,0),Size=UDim2.new(0.998729,0,0.888886,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{n="Sunburst_spin",c="ImageLabel",a={F2R="760:4680"},p={Position=UDim2.new(-0.111892,0,-1.037509,0),Size=UDim2.new(1.223777,0,3.225001,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
				}},
				{n="InnerTop",c="Frame",a={F2R="S760_46743"},p={Position=UDim2.new(0,0,0.111114,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
				}},
				{n="InnerSides",c="Frame",a={F2R="S760_46744"},p={Position=UDim2.new(0,0,0.111114,0),Size=UDim2.new(0.998729,0,0.888886,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
				}}
			}},
			{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.364286,0,0.294523,0),Size=UDim2.new(0.271429,0,0.368342,0),ZIndex=3,Text="IDEA",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.147,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Label",c="TextLabel",a={F2R="760:4681"},p={Position=UDim2.new(0.364286,0,0.25125,0),Size=UDim2.new(0.271429,0,0.368342,0),ZIndex=4,Text="IDEA",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.147,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}}
		}},
		{n="MessageBox",c="TextBox",a={F2R="760:4684"},p={Position=UDim2.new(0.029032,0,0.409989,0),Size=UDim2.new(0.941935,0,0.242857,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="Write your message here…",PlaceholderColor3=Color3.fromHex("#6b7186"),ClearTextOnFocus=false,MultiLine=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.223},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.08824,0)}},
			{c="UIPadding",p={PaddingLeft=UDim.new(0.02055,0),PaddingRight=UDim.new(0.02055,0),PaddingTop=UDim.new(0.11765,0),PaddingBottom=UDim.new(0.66104,0)}},
			{c="UITextSizeConstraint",p={MinTextSize=12.734}},
			{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.02941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="CharCount",c="TextLabel",a={F2R="760:4686"},p={Position=UDim2.new(0.813112,0,0.663561,0),Size=UDim2.new(0.066258,0,0.051912,0),ZIndex=7,Text="0/300",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#9aa0b5"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.194},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}}
		}},
		{n="Status",c="TextLabel",a={F2R="760:4687"},p={Position=UDim2.new(0.029032,0,0.663561,0),Size=UDim2.new(0.533871,0,0.051912,0),ZIndex=8,Text="READY.",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#9aa0b5"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}}
		}},
		{n="SendButton",c="TextButton",a={F2R="760:4688"},p={Position=UDim2.new(0.696774,0,0.807143,0),Size=UDim2.new(0.274194,0,0.164286,0),ZIndex=9},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
			{n="Rectangle 1",c="Frame",a={F2R="760:4689"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1.001176,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.051,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Rectangle 2",c="Frame",a={F2R="760:4690"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1.001176,0,0.876,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05708,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}}
			}},
			{n="Rectangle 3",c="ImageLabel",a={F2R="760:4691"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1.001176,0,0.876,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#65ff01"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.074031,0,0.312686,0)},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05708,0)}}
			}},
			{n="Group 1",c="Frame",a={F2R="760:4692"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1.001176,0,0.888891,0),ClipsDescendants=true,ZIndex=4},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.06251,0)}},
				{n="Sunburst_spin",c="ImageLabel",a={F2R="760:4694"},p={Position=UDim2.new(-0.025523,0,-1.037492,0),Size=UDim2.new(1.051052,0,3.224999,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
			}},
			{n="Rim",c="Frame",a={F2R="760:4690r"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1.001176,0,0.876,0),ZIndex=5},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05708,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03995,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
			}},
			{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.376471,0,0.295717,0),Size=UDim2.new(0.247059,0,0.352327,0),ZIndex=6,Text="SEND",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1495,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Label",c="TextLabel",a={F2R="760:4695"},p={Position=UDim2.new(0.376471,0,0.253217,0),Size=UDim2.new(0.247059,0,0.352327,0),ZIndex=7,Text="SEND",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
				{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1495,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Dim",c="Frame",a={F2R="760:4746"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=8,BackgroundColor3=Color3.fromHex("#0a0b10"),BackgroundTransparency=0.5},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}}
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

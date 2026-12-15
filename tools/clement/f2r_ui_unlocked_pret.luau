--!nonstrict
-- f2r_ui_unlocked.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 1024:4590 « v7.4 844 : NEW TRAIL » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_NextPurchase_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_NextPurchase_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_NextPurchase, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   a4a554c0 : PriceIcon 512x512 -> data/images/a4a554c0.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   0fa512ff = rbxassetid://82637592101774 : ICON_Trail_Neige (Texture du Decal ReplicatedStorage/Assets/Icons/ICON_Trail_Neige (DEV, lu le 15/12) : image d'exemple que le code remplace)
--   214bdeef = rbxassetid://113386846132929 : Weld Surface (losanges en tuile des boutons) (PNG exporté de Figma (data/images/214bdeef.png) ; à publier ou à remplacer par Quilt si Clément confirme que c'est la même texture)
--   48d6dcc4 = rbxassetid://113386846132929 : Quilt (motif de CLAIM et de la croix) (Decal 75195276960665 -> Texture (lot 19))
--   63a95130 = rbxassetid://70682642272028 : Sunburst (soleil des boutons) (Boutons_valides.md : rbxassetid://70682642272028 (caché sur BUY))
--
local DRY_RUN = true
-- Capture d'une vue (facultatif) : POSE = { Tab = "AbuseTab", Sections = { "AdminAbuseSection" } } ; nil = état par défaut de la maquette.
local POSE: { Tab: string, Sections: { string }? }? = nil

local SCREEN = "UI_NextPurchase_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_NextPurchase"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui_unlocked.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui_unlocked.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["0fa512ff"] = "rbxassetid://82637592101774", -- IconImage
	["214bdeef"] = "rbxassetid://113386846132929", -- Rectangle 3
	["48d6dcc4"] = "rbxassetid://113386846132929", -- Quilt
	["63a95130"] = "rbxassetid://70682642272028", -- Sunburst_spin
}
local DECALS = {
	["a4a554c0"] = "137117006964629", -- PriceIcon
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
	{n="Banner",c="Frame",a={F2R="1024:4634"},p={Position=UDim2.new(0.5,0,0.0103,0),Size=UDim2.new(0.354502,0,0.251807,0),AnchorPoint=Vector2.new(0.5,0),ZIndex=1},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=3.57895,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}},
		{c="UISizeConstraint",p={MaxSize=Vector2.new(590.8,165.1)}},
		{n="Body",c="Frame",a={F2R="1024:4635"},p={Position=UDim2.new(0,0,0.315789,0),Size=UDim2.new(1,0,0.684211,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.02885,0)}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#142040")),ColorSequenceKeypoint.new(1,Color3.fromHex("#070c1a"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#0d0e14"),Thickness=0.03077,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="RibbonLip",c="Frame",a={F2R="1024:4636"},p={Position=UDim2.new(-0.029412,0,0.039474,0),Size=UDim2.new(1.058824,0,0.315789,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.13975,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="RibbonFace",c="Frame",a={F2R="1024:4637"},p={Position=UDim2.new(-0.029412,0,0,0),Size=UDim2.new(1.058824,0,0.315789,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#aadbff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#62b1e8"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#0d0e14"),Thickness=0.05833,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="RibbonGloss",c="Frame",a={F2R="1024:4638"},p={Position=UDim2.new(-0.022059,0,0.019737,0),Size=UDim2.new(1.044118,0,0.065789,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.9},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.2,0)}}
		}},
		{n="Title",c="TextLabel",a={F2R="1024:4639"},p={Position=UDim2.new(0.028676,0,0.098684,0),Size=UDim2.new(0.808824,0,0.171053,0),ZIndex=5,Text="NEW TRAIL UNLOCKED!",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=11,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.036},k={
			{c="UITextSizeConstraint",p={MinTextSize=8}},
			{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1525,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Icon",c="Frame",a={F2R="1024:4640"},p={Position=UDim2.new(0.036765,0,0.528987,0),Size=UDim2.new(0.095588,0,0.342105,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.05769,0)}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#2b4c9b")),ColorSequenceKeypoint.new(1,Color3.fromHex("#142457"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.129,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="TileEdge",c="Frame",a={F2R="1024:4641"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.21496,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#a5d9ff"),Thickness=0.06154,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Dot",c="Frame",a={F2R="1024:4642"},p={Position=UDim2.new(0.241423,0,0.241577,0),Size=UDim2.new(0.129,0,0.129,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.55},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
			}},
			{n="Dot",c="Frame",a={F2R="1024:4643"},p={Position=UDim2.new(1.408538,0,0.442923,0),Size=UDim2.new(0.1075,0,0.1075,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.55},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
			}},
			{n="Dot",c="Frame",a={F2R="1024:4644"},p={Position=UDim2.new(0.321923,0,1.408654,0),Size=UDim2.new(0.1075,0,0.1075,0),Visible=false,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.55},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
			}},
			{n="Dot",c="Frame",a={F2R="1024:4645"},p={Position=UDim2.new(1.489038,0,1.489192,0),Size=UDim2.new(0.129,0,0.129,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.55},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
			}},
			{n="Dot",c="Frame",a={F2R="1024:4646"},p={Position=UDim2.new(0.885385,0,0.201308,0),Size=UDim2.new(0.086,0,0.086,0),Visible=false,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.55},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
			}},
			{n="IconImage",c="ImageLabel",a={F2R="1024:4647"},p={Position=UDim2.new(0.076923,0,0.076923,0),Size=UDim2.new(0.846154,0,0.846154,0),ZIndex=7,Image=(IMG["0fa512ff"] or ""),ScaleType=Enum.ScaleType.Fit}}
		}},
		{n="Subtitle",c="TextLabel",a={F2R="1024:4648"},p={Position=UDim2.new(0.254816,0,0.632138,0),Size=UDim2.new(0.715125,0,0.221369,0),Visible=false,ZIndex=7,Text="YOU CAN NOW BUY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#d6deef"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.206},k={
			{c="UITextSizeConstraint",p={MinTextSize=8}}
		}},
		{n="ItemName",c="TextLabel",a={F2R="1024:4649"},p={Position=UDim2.new(0.147059,0,0.494412,0),Size=UDim2.new(0.227941,0,0.198018,0),ZIndex=8,Text="SNOW",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
			{c="UITextSizeConstraint",p={MinTextSize=8}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff58a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffcb32"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1267,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="PriceIcon",c="ImageLabel",a={F2R="1024:4650"},p={Position=UDim2.new(0.382353,0,0.527632,0),Size=UDim2.new(0.036765,0,0.131579,0),ZIndex=9,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
		{n="Price",c="TextLabel",a={F2R="1024:4651"},p={Position=UDim2.new(0.426471,0,0.494412,0),Size=UDim2.new(0.227941,0,0.198018,0),ZIndex=10,Text="$180K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
			{c="UITextSizeConstraint",p={MinTextSize=8}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8ff5a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#48ff14"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1043,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="BuyButton",c="TextButton",a={F2R="1024:4652"},p={Position=UDim2.new(0.669118,0,0.528987,0),Size=UDim2.new(0.294118,0,0.342105,0),ZIndex=11},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.06154,0)}},
			{n="Rectangle 1",c="Frame",a={F2R="1024:4653"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.06154,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.11465,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Rectangle 2",c="Frame",a={F2R="1024:4654"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.902269,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0682,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
				{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.12707,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
			}},
			{n="Rectangle 3",c="ImageLabel",a={F2R="1024:4655"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.902269,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.175,0,0.596786,0)},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.0682,0)}}
			}},
			{n="Group 1",c="Frame",a={F2R="1024:4656"},p={Position=UDim2.new(-0.000013,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.11465,0)}},
				{n="Sunburst_spin",c="ImageLabel",a={F2R="1024:4658"},p={Position=UDim2.new(-0.834688,0,-1.903231,0),Size=UDim2.new(2.608425,0,5.916231,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
			}},
			{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0,0,0.186006,0),Size=UDim2.new(1,0,0.667872,0),ZIndex=5,Text="BUY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
				{c="UITextSizeConstraint",p={MinTextSize=8}},
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Label",c="TextLabel",a={F2R="1024:4659"},p={Position=UDim2.new(0,0,0.117199,0),Size=UDim2.new(1,0,0.667872,0),ZIndex=6,Text="BUY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.245},k={
				{c="UITextSizeConstraint",p={MinTextSize=8}},
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0941,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1024:4660"},p={Position=UDim2.new(0,0,-0.137615,0),Size=UDim2.new(0.804888,0,2.201385,0),Visible=false,ZIndex=7},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.02795,0)}}
			}}
		}},
		{n="TimerBar",c="Frame",a={F2R="1024:4661"},p={Position=UDim2.new(0.169118,0,0.831618,0),Size=UDim2.new(0.455882,0,0.039474,0),ClipsDescendants=true,ZIndex=12,BackgroundColor3=Color3.fromHex("#30394e"),BackgroundTransparency=0},k={
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.37267,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="Fill",c="Frame",a={F2R="1024:4662"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.604839,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffa51f"))}),Rotation=90}}
			}}
		}},
		{n="CloseButton",c="TextButton",a={F2R="1024:4663"},p={Position=UDim2.new(0.903174,0,-0.138641,0),Size=UDim2.new(0.165711,0,0.593071,0),ZIndex=13},k={
			{n="Lip",c="Frame",a={F2R="1024:4664"},p={Position=UDim2.new(0.311419,0,0.311419,0),Size=UDim2.new(0.377162,0,0.377162,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.11765,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06482,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Face",c="Frame",a={F2R="1024:4665"},p={Position=UDim2.new(0.311419,0,0.311419,0),Size=UDim2.new(0.377162,0,0.330017,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.13445,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
				{n="Quilt",c="ImageLabel",a={F2R="1024:4666"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.905882,0,1.035294,0)}},
				{n="Rim",c="Frame",a={F2R="1024:4667"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17855,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.0402,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
				}}
			}},
			{n="Shade",c="Frame",a={F2R="1024:4668"},p={Position=UDim2.new(0.311419,0,0.311419,0),Size=UDim2.new(0.377162,0,0.377162,0),ZIndex=3},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.11765,0)}}
			}},
			{n="LabelShadow",c="TextLabel",a={F2R="1024:4669"},p={Position=UDim2.new(0.382148,0,0.351012,0),Size=UDim2.new(0.235726,0,0.309757,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.203},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.18824,0)}},
				{c="UITextSizeConstraint",p={MinTextSize=8}},
				{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1389,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="XLabel",c="TextLabel",a={F2R="1024:4671"},p={Position=UDim2.new(0.382148,0,0.32745,0),Size=UDim2.new(0.235726,0,0.309757,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.203},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.18824,0)}},
				{c="UITextSizeConstraint",p={MinTextSize=8}},
				{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1389,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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
	gui.ScreenInsets = Enum.ScreenInsets.None -- plein écran : le bandeau monte jusque dans la barre Roblox (entre ses boutons)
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

--!nonstrict
-- f2r_ui_admin.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 1076:4646 « UI_Admin » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_Admin_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_Admin_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_Admin, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   41897504 : TabIcon 60x60 -> data/images/41897504.png
--   4939ba99 : Icon_speed 90x90 -> data/images/4939ba99.png
--   646697a2 : Icon_speed 256x256 -> data/images/646697a2.png
--   73ef0b2c : TabIcon 64x64 -> data/images/73ef0b2c.png
--   7897f314 : Icon, Icon_zone 104x104 -> data/images/7897f314.png
--   97ce5297 : TabIcon 60x60 -> data/images/97ce5297.png
--   a02ba686 : Icon_clover, TabIcon 96x96 -> data/images/a02ba686.png
--   a3da51da : TabIcon 512x512 -> data/images/a3da51da.png
--   b22fe5a4 : TabIcon 256x256 -> data/images/b22fe5a4.png
--   cfa8b83e : TabIcon 60x60 -> data/images/cfa8b83e.png
--   d0bcf3a1 : TabIcon 72x72 -> data/images/d0bcf3a1.png
--   d9e63e42 : TabIcon 60x60 -> data/images/d9e63e42.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   214bdeef = rbxassetid://113386846132929 : Weld Surface (losanges en tuile des boutons) (PNG exporté de Figma (data/images/214bdeef.png) ; à publier ou à remplacer par Quilt si Clément confirme que c'est la même texture)
--   48d6dcc4 = rbxassetid://113386846132929 : Quilt (motif de CLAIM et de la croix) (Decal 75195276960665 -> Texture (lot 19))
--   63a95130 = rbxassetid://70682642272028 : Sunburst (soleil des boutons) (Boutons_valides.md : rbxassetid://70682642272028 (caché sur BUY))
--   6798aa54 = rbxassetid://105184095154255 : icône d'argent du solde (BalanceBox.CashIcon, UI_Upgrades) (Texture du Decal UI_Icon_Reward_Cash (Decal 122984746669099, lu par LoadAsset le 14/12) : 105184095154255 charge dans un ImageLabel ; l'ID du Decal ne charge pas)
--   8a4b0198 = rbxassetid://76202664011512 : icône d'onglet Free Gift (DEV Tabs.GiftTab.TabIcon ; ui013_cadeau_groupe.luau)
--
local DRY_RUN = true
-- Capture d'une vue (facultatif) : POSE = { Tab = "AbuseTab", Sections = { "AdminAbuseSection" } } ; nil = état par défaut de la maquette.
local POSE: { Tab: string, Sections: { string }? }? = nil

local SCREEN = "UI_Admin_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_Admin"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui_admin.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui_admin.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["214bdeef"] = "rbxassetid://113386846132929", -- Rectangle 3
	["48d6dcc4"] = "rbxassetid://113386846132929", -- Quilt
	["63a95130"] = "rbxassetid://70682642272028", -- Sunburst_spin
	["6798aa54"] = "rbxassetid://105184095154255", -- Icon_cash, TabIcon
	["8a4b0198"] = "rbxassetid://76202664011512", -- TabIcon
}
local DECALS = {
	["41897504"] = "129099058184169", -- TabIcon
	["4939ba99"] = "128399603841969", -- Icon_speed
	["646697a2"] = "106643733560158", -- Icon_speed
	["73ef0b2c"] = "107714282328973", -- TabIcon
	["7897f314"] = "93193852616368", -- Icon, Icon_zone
	["97ce5297"] = "77467940660666", -- TabIcon
	["a02ba686"] = "113577389543620", -- Icon_clover, TabIcon
	["a3da51da"] = "", -- TabIcon
	["b22fe5a4"] = "120207391871953", -- TabIcon
	["cfa8b83e"] = "81837399849258", -- TabIcon
	["d0bcf3a1"] = "125808407654323", -- TabIcon
	["d9e63e42"] = "100854042240370", -- TabIcon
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
	{n="Root",c="Frame",a={F2R="1076:4649"},p={Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0.65,0,0.8,0),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
		{c="UICorner",p={CornerRadius=UDim.new(0.00625,0)}},
		{c="UIAspectRatioConstraint",p={AspectRatio=2.375,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}},
		{c="UISizeConstraint",p={MaxSize=Vector2.new(1000,421.05)}},
		{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
		{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=0.0125,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
		{n="InnerLine",c="Frame",a={F2R="1076:4650"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
			{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.00437,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Header",c="Frame",a={F2R="1076:4651"},p={Position=UDim2.new(-0.018421,0,-0.052491,0),Size=UDim2.new(1.036842,0,0.15,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.08333,0)}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f0414f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c92433"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.07083,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="Title",c="TextLabel",a={F2R="1076:4652"},p={Position=UDim2.new(0.035533,0,0.339521,0),Size=UDim2.new(0.189086,0,0.474834,0),ZIndex=1,Text="ADMIN PANEL",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=23,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=0.991},k={
				{c="UITextSizeConstraint",p={MinTextSize=8}},
				{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.1148,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="CloseButton",c="TextButton",a={F2R="1076:4653"},p={Position=UDim2.new(0.903024,0,-0.215484,0),Size=UDim2.new(0.087166,0,1.430968,0),ZIndex=2},k={
				{n="Lip",c="Frame",a={F2R="1076:4654"},p={Position=UDim2.new(0.218768,0,0.218768,0),Size=UDim2.new(0.562464,0,0.562464,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.18751,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06485,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Face",c="Frame",a={F2R="1076:4655"},p={Position=UDim2.new(0.218768,0,0.218768,0),Size=UDim2.new(0.562464,0,0.492161,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
					{n="Quilt",c="ImageLabel",a={F2R="1076:4656"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.90697,0,1.036527,0)}},
					{n="Rim",c="Frame",a={F2R="1076:4657"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17857,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04018,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Shade",c="Frame",a={F2R="1076:4658"},p={Position=UDim2.new(0.218768,0,0.218768,0),Size=UDim2.new(0.562464,0,0.562464,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.18751,0)}}
				}},
				{n="LabelShadow",c="TextLabel",a={F2R="1076:4659"},p={Position=UDim2.new(0.324236,0,0.285398,0),Size=UDim2.new(0.351542,0,0.439427,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=34,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.195},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.00933,0),PaddingBottom=UDim.new(0.00933,0)}},
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.138,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="XLabel",c="TextLabel",a={F2R="1076:4661"},p={Position=UDim2.new(0.324236,0,0.275175,0),Size=UDim2.new(0.351542,0,0.439427,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=34,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.195},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.00933,0),PaddingBottom=UDim.new(0.00933,0)}},
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.138,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="ContextBar",c="Frame",a={F2R="1076:4663"},p={Position=UDim2.new(0.675,0,0.166667,0),Size=UDim2.new(0.236041,0,0.666667,0),ClipsDescendants=true,ZIndex=3},k={
				{n="EnvChip",c="TextLabel",a={F2R="1076:4664"},p={Position=UDim2.new(0.012366,0,0.0625,0),Size=UDim2.new(0.337097,0,0.875,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#c92433"),BackgroundTransparency=0,Text="PROD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
					{c="UIPadding",p={PaddingLeft=UDim.new(0.06,0),PaddingRight=UDim.new(0.06,0),PaddingTop=UDim.new(0.06,0),PaddingBottom=UDim.new(0.06,0)}},
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.07143,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TargetChip",c="Frame",a={F2R="1076:4666"},p={Position=UDim2.new(0.38172,0,0,0),Size=UDim2.new(0.61828,0,1,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#101219"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0625,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="TargetAvatar",c="ImageLabel",a={F2R="1076:4667"},p={Position=UDim2.new(0.06087,0,0.15625,0),Size=UDim2.new(0.191304,0,0.6875,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#5b8def"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.09091,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="TargetNameLabel",c="TextLabel",a={F2R="1076:4670"},p={Position=UDim2.new(0.292029,0,0.243656,0),Size=UDim2.new(0.704028,0,0.663141,0),ZIndex=2,Text="Player_01",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}}
				}}
			}}
		}},
		{n="Tabs",c="ScrollingFrame",a={F2R="1076:4808"},p={Position=UDim2.new(0.007895,0,0.116259,0),Size=UDim2.new(0.197368,0,0.85875,0),ClipsDescendants=true,ZIndex=3,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,1.8875,0),ScrollingDirection=Enum.ScrollingDirection.Y,BackgroundColor3=Color3.fromHex("#12141b"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.02,0)}},
			{n="PlayersTab",c="TextButton",a={F2R="1076:4809"},p={Position=UDim2.new(0.026667,0,0.006623,0),Size=UDim2.new(0.92,0,0.076159,0),ZIndex=1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
				{n="Relief",c="Frame",a={F2R="A:3"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1076:4810"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1076:4811"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a9d4f2")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4812"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.291032,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1076:4813"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4815"},p={Position=UDim2.new(-0.119971,0,-0.990878,0),Size=UDim2.new(1.239935,0,3.084766,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}}
				}},
				{n="Selected",c="Frame",a={F2R="A:4"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1076:4810"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1076:4811"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5d7d93")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9c7"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4812"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.258696,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1076:4813"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4815"},p={Position=UDim2.new(-0.119971,0,-0.880783,0),Size=UDim2.new(1.239935,0,2.742022,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1076_48091"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1076_48092"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.367971,0,0.298196,0),Size=UDim2.new(0.574179,0,0.461315,0),ZIndex=3,Text="PLAYERS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1076:4816"},p={Position=UDim2.new(0.367971,0,0.266304,0),Size=UDim2.new(0.574179,0,0.461315,0),ZIndex=4,Text="PLAYERS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabIcon",c="ImageLabel",a={F2R="1076:4817"},p={Position=UDim2.new(0.114348,0,0.118217,0),Size=UDim2.new(0.217391,0,0.652174,0),ZIndex=5,Image=(IMG["97ce5297"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="GiveTab",c="TextButton",a={F2R="1076:4818"},p={Position=UDim2.new(0.026667,0,0.098013,0),Size=UDim2.new(0.92,0,0.076159,0),ZIndex=2},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
				{n="Relief",c="Frame",a={F2R="A:5"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1076:4819"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.999957,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1076:4820"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fb91a5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4821"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.291032,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1076:4822"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4824"},p={Position=UDim2.new(-0.119971,0,-0.990878,0),Size=UDim2.new(1.239935,0,3.084766,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}}
				}},
				{n="Selected",c="Frame",a={F2R="A:6"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1076:4819"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1076:4820"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#cb2d4b")),ColorSequenceKeypoint.new(1,Color3.fromHex("#cd6a7d"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ab4860")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e499ae"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4821"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.258696,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1076:4822"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4824"},p={Position=UDim2.new(-0.119971,0,-0.880783,0),Size=UDim2.new(1.239935,0,2.742022,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="1163:4579"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="1163:4580"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.507246,0,0.297109,0),Size=UDim2.new(0.303483,0,0.461315,0),ZIndex=3,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1076:4825"},p={Position=UDim2.new(0.507246,0,0.265217,0),Size=UDim2.new(0.303483,0,0.461315,0),ZIndex=4,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabIcon",c="ImageLabel",a={F2R="1076:4826"},p={Position=UDim2.new(0.253623,0,0.117391,0),Size=UDim2.new(0.217391,0,0.652174,0),ClipsDescendants=true,ZIndex=5,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="TitlesTab",c="TextButton",a={F2R="1076:4827"},p={Position=UDim2.new(0.026667,0,0.189404,0),Size=UDim2.new(0.92,0,0.076159,0),ZIndex=3},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
				{n="Relief",c="Frame",a={F2R="A:9"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1076:4828"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#d09f16"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1076:4829"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd91c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fff1a9"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffea82")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4830"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ffe562"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.291032,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1076:4831"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4833"},p={Position=UDim2.new(-0.119971,0,-0.990878,0),Size=UDim2.new(1.239935,0,3.084766,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}}
				}},
				{n="Selected",c="Frame",a={F2R="A:10"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1076:4828"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#d09f16"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1076:4829"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#d1b217")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d1c68b"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#b19941")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ead598"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4830"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ffe562"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.258696,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1076:4831"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4833"},p={Position=UDim2.new(-0.119971,0,-0.880783,0),Size=UDim2.new(1.239935,0,2.742022,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1076_48277"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1076_48278"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.460145,0,0.298196,0),Size=UDim2.new(0.419495,0,0.461315,0),ZIndex=3,Text="TITLES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1076:4834"},p={Position=UDim2.new(0.460145,0,0.266304,0),Size=UDim2.new(0.419495,0,0.461315,0),ZIndex=4,Text="TITLES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabIcon",c="ImageLabel",a={F2R="1076:4835"},p={Position=UDim2.new(0.206522,0,0.118217,0),Size=UDim2.new(0.217391,0,0.652174,0),ZIndex=5,Image=(IMG["cfa8b83e"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="TeleportTab",c="TextButton",a={F2R="1076:4836"},p={Position=UDim2.new(0.026667,0,0.280795,0),Size=UDim2.new(0.92,0,0.076159,0),ZIndex=4},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
				{n="Relief",c="Frame",a={F2R="A:13"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1076:4837"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#3a7e95"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1076:4838"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#2ba2d1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1d9ad1"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#8acce6")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4839"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#2bc0ff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.291032,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1076:4840"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4842"},p={Position=UDim2.new(-0.119971,0,-0.990878,0),Size=UDim2.new(1.239935,0,3.084766,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}}
				}},
				{n="Selected",c="Frame",a={F2R="A:14"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1076:4837"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#3a7e95"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1076:4838"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#2385ab")),ColorSequenceKeypoint.new(1,Color3.fromHex("#187eab"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#508295")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a8c6d0"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4839"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#2bc1ff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.258696,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1076:4840"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4842"},p={Position=UDim2.new(-0.119971,0,-0.880783,0),Size=UDim2.new(1.239935,0,2.742022,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1076_483611"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1076_483612"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.295195,0,0.298196,0),Size=UDim2.new(0.646971,0,0.461315,0),ZIndex=3,Text="TELEPORT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1076:4843"},p={Position=UDim2.new(0.295195,0,0.266304,0),Size=UDim2.new(0.646971,0,0.461315,0),ZIndex=4,Text="TELEPORT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabIcon",c="ImageLabel",a={F2R="1076:4844"},p={Position=UDim2.new(0.041571,0,0.118217,0),Size=UDim2.new(0.217391,0,0.652174,0),ZIndex=5,Image=(IMG["d9e63e42"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="AnnounceTab",c="TextButton",a={F2R="1076:4845"},p={Position=UDim2.new(0.026667,0,0.372185,0),Size=UDim2.new(0.92,0,0.076159,0),ZIndex=5},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
				{n="Relief",c="Frame",a={F2R="A:17"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1076:4846"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#744195"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1076:4847"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a93eff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9d2dff"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#d095ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4848"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#a335ff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.291032,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1076:4849"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4851"},p={Position=UDim2.new(-0.119971,0,-0.990878,0),Size=UDim2.new(1.239935,0,3.084766,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}}
				}},
				{n="Selected",c="Frame",a={F2R="A:18"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1076:4846"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#744195"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1076:4847"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#8b33d1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8125d1"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#8157a0")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c2abd0"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4848"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#a335ff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.258696,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1076:4849"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4851"},p={Position=UDim2.new(-0.119971,0,-0.880783,0),Size=UDim2.new(1.239935,0,2.742022,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1076_484515"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1076_484516"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.22128,0,0.298196,0),Size=UDim2.new(0.720901,0,0.461315,0),ZIndex=3,Text="ANNOUNCE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1076:4852"},p={Position=UDim2.new(0.22128,0,0.266304,0),Size=UDim2.new(0.720901,0,0.461315,0),ZIndex=4,Text="ANNOUNCE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabIcon",c="ImageLabel",a={F2R="1076:4853"},p={Position=UDim2.new(0.021739,0,0.183435,0),Size=UDim2.new(0.173913,0,0.521739,0),ClipsDescendants=true,ZIndex=5,Image=(IMG["41897504"] or ""),ScaleType=Enum.ScaleType.Crop}}
			}},
			{n="PollsTab",c="TextButton",a={F2R="1078:5618"},p={Position=UDim2.new(0.026667,0,0.463576,0),Size=UDim2.new(0.92,0,0.076159,0),ZIndex=6},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
				{n="Relief",c="Frame",a={F2R="A:21"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1078:5619"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1078:5620"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff7e")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1078:5621"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.291032,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1078:5622"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:5624"},p={Position=UDim2.new(-0.119971,0,-0.990878,0),Size=UDim2.new(1.239935,0,3.084766,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}}
				}},
				{n="Selected",c="Frame",a={F2R="A:22"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1078:5619"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1078:5620"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#3bd110")),ColorSequenceKeypoint.new(1,Color3.fromHex("#7ed107"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5a9844")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aec59f"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1078:5621"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#70ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.258696,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1078:5622"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:5624"},p={Position=UDim2.new(-0.119971,0,-0.880783,0),Size=UDim2.new(1.239935,0,2.742022,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1078_561819"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1078_561820"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.463768,0,0.298196,0),Size=UDim2.new(0.406984,0,0.461315,0),ZIndex=3,Text="POLLS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1078:5625"},p={Position=UDim2.new(0.463768,0,0.266304,0),Size=UDim2.new(0.406984,0,0.461315,0),ZIndex=4,Text="POLLS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabIcon",c="ImageLabel",a={F2R="1078:5626"},p={Position=UDim2.new(0.210145,0,0.118217,0),Size=UDim2.new(0.217391,0,0.652174,0),ClipsDescendants=true,ZIndex=5,Image=(IMG["b22fe5a4"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="MailTab",c="TextButton",a={F2R="1077:9725"},p={Position=UDim2.new(0.026667,0,0.554967,0),Size=UDim2.new(0.92,0,0.076159,0),ZIndex=7},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
				{n="Relief",c="Frame",a={F2R="A:25"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1077:9726"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#8f1a26"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1077:9727"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f0414f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c92433"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7969e")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1077:9728"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff3a4b"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.291032,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1077:9729"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:9731"},p={Position=UDim2.new(-0.119971,0,-0.990878,0),Size=UDim2.new(1.239935,0,3.084766,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}}
				}},
				{n="Selected",c="Frame",a={F2R="A:26"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1077:9726"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#8f1a26"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1077:9727"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c53541")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a51e2a"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9b4b53")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ce9aa0"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1077:9728"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff3a4b"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.258696,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1077:9729"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:9731"},p={Position=UDim2.new(-0.119971,0,-0.880783,0),Size=UDim2.new(1.239935,0,2.742022,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1077_972523"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1077_972524"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.5,0,0.298196,0),Size=UDim2.new(0.320543,0,0.461315,0),ZIndex=3,Text="MAIL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1077:9732"},p={Position=UDim2.new(0.5,0,0.266304,0),Size=UDim2.new(0.320543,0,0.461315,0),ZIndex=4,Text="MAIL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabIcon",c="ImageLabel",a={F2R="1077:9733"},p={Position=UDim2.new(0.246377,0,0.118217,0),Size=UDim2.new(0.217391,0,0.652174,0),ZIndex=5,Image=(IMG["73ef0b2c"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="LogTab",c="TextButton",a={F2R="1078:5636"},p={Position=UDim2.new(0.026667,0,0.646358,0),Size=UDim2.new(0.92,0,0.076159,0),ZIndex=8},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
				{n="Relief",c="Frame",a={F2R="A:29"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1078:5637"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1078:5638"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a9d4f2")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1078:5639"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.291032,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1078:5640"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:5642"},p={Position=UDim2.new(-0.119971,0,-0.990878,0),Size=UDim2.new(1.239935,0,3.084766,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}}
				}},
				{n="Selected",c="Frame",a={F2R="A:30"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1078:5637"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1078:5638"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5d7d93")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9c7"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1078:5639"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.258696,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1078:5640"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:5642"},p={Position=UDim2.new(-0.119971,0,-0.880783,0),Size=UDim2.new(1.239935,0,2.742022,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1078_563627"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1078_563628"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.521739,0,0.298196,0),Size=UDim2.new(0.264812,0,0.461315,0),ZIndex=3,Text="LOG",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1078:5643"},p={Position=UDim2.new(0.521739,0,0.266304,0),Size=UDim2.new(0.264812,0,0.461315,0),ZIndex=4,Text="LOG",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabIcon",c="ImageLabel",a={F2R="1078:5644"},p={Position=UDim2.new(0.268116,0,0.118217,0),Size=UDim2.new(0.217391,0,0.652174,0),ZIndex=5,Image=(IMG["d0bcf3a1"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="StatsTab",c="TextButton",a={F2R="1080:4795"},p={Position=UDim2.new(0.026667,0,0.737748,0),Size=UDim2.new(0.92,0,0.076159,0),ZIndex=9},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
				{n="Relief",c="Frame",a={F2R="A:33"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1080:4796"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1080:4797"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fb91a5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1080:4798"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.291032,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1080:4799"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1080:4801"},p={Position=UDim2.new(-0.119971,0,-0.990878,0),Size=UDim2.new(1.239935,0,3.084766,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
					}}
				}},
				{n="Selected",c="Frame",a={F2R="A:34"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1080:4796"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1080:4797"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#cb2d4b")),ColorSequenceKeypoint.new(1,Color3.fromHex("#cd6a7d"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ab4860")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e499ae"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1080:4798"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.258696,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1080:4799"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1080:4801"},p={Position=UDim2.new(-0.119971,0,-0.880783,0),Size=UDim2.new(1.239935,0,2.742022,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1080_479531"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1080_479532"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.471014,0,0.298196,0),Size=UDim2.new(0.40016,0,0.461315,0),ZIndex=3,Text="STATS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1080:4802"},p={Position=UDim2.new(0.471014,0,0.266304,0),Size=UDim2.new(0.40016,0,0.461315,0),ZIndex=4,Text="STATS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabIcon",c="ImageLabel",a={F2R="1080:4803"},p={Position=UDim2.new(0.217391,0,0.118217,0),Size=UDim2.new(0.217391,0,0.652174,0),ClipsDescendants=true,ZIndex=5,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="AbuseTab",c="TextButton",a={F2R="1080:4804"},p={Position=UDim2.new(0.026667,0,0.829139,0),Size=UDim2.new(0.92,0,0.076159,0),ZIndex=10},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
				{n="Relief",c="Frame",a={F2R="A:35"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1080:4805"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.999957,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#d09f16"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1080:4806"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd91c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fff1a9"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffea82")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1080:4807"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ffe562"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.291032,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1080:4808"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1080:4810"},p={Position=UDim2.new(-0.119971,0,-0.990878,0),Size=UDim2.new(1.239935,0,3.084766,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
					}}
				}},
				{n="Selected",c="Frame",a={F2R="A:36"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1080:4805"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#d09f16"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1080:4806"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#d1b217")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d1c68b"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#b19941")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ead598"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1080:4807"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ffe562"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.258696,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1080:4808"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1080:4810"},p={Position=UDim2.new(-0.119971,0,-0.880783,0),Size=UDim2.new(1.239935,0,2.742022,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="1163:4641"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="1163:4642"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.456522,0,0.298196,0),Size=UDim2.new(0.429732,0,0.461315,0),ZIndex=3,Text="ABUSE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1080:4811"},p={Position=UDim2.new(0.456522,0,0.266304,0),Size=UDim2.new(0.429732,0,0.461315,0),ZIndex=4,Text="ABUSE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabIcon",c="ImageLabel",a={F2R="1080:4812"},p={Position=UDim2.new(0.202899,0,0.118565,0),Size=UDim2.new(0.217391,0,0.652174,0),ClipsDescendants=true,ZIndex=5,Image=(IMG["a02ba686"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="ResetTab",c="TextButton",a={F2R="1305:4858"},p={Position=UDim2.new(0.026667,0,0.92053,0),Size=UDim2.new(0.92,0,0.076159,0),ZIndex=11},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
				{n="Relief",c="Frame",a={F2R="A:90016"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Rectangle 1",c="Frame",a={F2R="1305:4859"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1305:4860"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05977,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fb91a5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1305:4861"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.291032,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1305:4862"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888891,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1305:4864"},p={Position=UDim2.new(-0.119971,0,-0.990878,0),Size=UDim2.new(1.239935,0,3.084766,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}}
				}},
				{n="Selected",c="Frame",a={F2R="A:90017"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Rectangle 1",c="Frame",a={F2R="1305:4859"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1305:4860"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#cb2d4b")),ColorSequenceKeypoint.new(1,Color3.fromHex("#cd6a7d"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ab4860")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e499ae"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1305:4861"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.086232,0,0.258696,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1305:4862"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05977,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1305:4864"},p={Position=UDim2.new(-0.119971,0,-0.880783,0),Size=UDim2.new(1.239935,0,2.742022,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="InnerTop",c="Frame",a={F2R="S1305_485890014"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="InnerSides",c="Frame",a={F2R="S1305_485890015"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05313,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
					}}
				}},
				{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.471014,0,0.297848,0),Size=UDim2.new(0.396748,0,0.387334,0),ZIndex=3,Text="RESET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Label",c="TextLabel",a={F2R="1305:4865"},p={Position=UDim2.new(0.471014,0,0.265957,0),Size=UDim2.new(0.396748,0,0.387334,0),ZIndex=4,Text="RESET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabIcon",c="ImageLabel",a={F2R="1305:4866"},p={Position=UDim2.new(0.217391,0,0.118217,0),Size=UDim2.new(0.217391,0,0.652174,0),ClipsDescendants=true,ZIndex=5,Image=(IMG["a3da51da"] or ""),ScaleType=Enum.ScaleType.Crop}}
			}}
		}},
		{n="Body",c="ScrollingFrame",a={F2R="1076:4856"},p={Position=UDim2.new(0.210526,0,0.116259,0),Size=UDim2.new(0.776316,0,0.85875,0),ZIndex=4,ScrollBarThickness=0,CanvasSize=UDim2.new(0,0,0,0),ScrollingEnabled=false},k={
			{n="TargetSection",c="Frame",a={F2R="A:90001"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1},k={
				{n="SectionTitle",c="TextLabel",a={F2R="1308:4811"},p={Position=UDim2.new(0.00339,0,0.006539,0),Size=UDim2.new(0.738722,0,0.064838,0),ZIndex=1,Text="TARGET : tap a player, every command aims at him",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TargetBar",c="Frame",a={F2R="1308:4812"},p={Position=UDim2.new(0,0,0.065502,0),Size=UDim2.new(0.983051,0,0.160116,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10131c"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#9aff09"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Avatar",c="Frame",a={F2R="1308:4813"},p={Position=UDim2.new(0.015517,0,0.25,0),Size=UDim2.new(0.037931,0,0.5,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#5b8def"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.09091,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Ellipse",c="Frame",a={F2R="1308:4814"},p={Position=UDim2.new(0.11,0,0.639909,0),Size=UDim2.new(0.78,0,0.62,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.1},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}},
						{n="Ellipse",c="Frame",a={F2R="1308:4815"},p={Position=UDim2.new(0.31,0,0.200273,0),Size=UDim2.new(0.38,0,0.38,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffe0b8"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
						}}
					}},
					{n="TargetLabel",c="TextLabel",a={F2R="1308:4816"},p={Position=UDim2.new(0.072414,0,0.313568,0),Size=UDim2.new(0.915517,0,0.598217,0),ZIndex=2,Text="TARGET :<font color=\"#ffffff\"> Player_01 (you)</font>",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextColor3=Color3.fromHex("#9aff09"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}}
				}},
				{n="PlayerList",c="ScrollingFrame",a={F2R="1308:4817"},p={Position=UDim2.new(0,0,0.247453,0),Size=UDim2.new(0.983051,0,0.5131,0),ClipsDescendants=true,ZIndex=3,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.0227,0)}},
					{c="UIGridLayout",p={CellSize=UDim2.new(0.49569,0,0.31206,0),CellPadding=UDim2.new(0.00862,0,0.03191,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=2}},
					{n="Template",c="TextButton",a={F2R="T1308:4818"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.49569,0,0.312057,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#10131c"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Selected",c="Frame",a={F2R="T1308:4819"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#1f6b3d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#123b21"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#9aff09"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="InnerSides",c="Frame",a={F2R="T1308:4820"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}},
							{n="InnerTop",c="Frame",a={F2R="T1308:4821"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}}
						}},
						{n="Avatar",c="Frame",a={F2R="T1308:4828"},p={Position=UDim2.new(0.031304,0,0.25,0),Size=UDim2.new(0.076522,0,0.5,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#5b8def"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.09091,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Ellipse",c="Frame",a={F2R="T1308:4829"},p={Position=UDim2.new(0.11,0,0.639909,0),Size=UDim2.new(0.78,0,0.62,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.1},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
							}},
							{n="Ellipse",c="Frame",a={F2R="T1308:4830"},p={Position=UDim2.new(0.31,0,0.200273,0),Size=UDim2.new(0.38,0,0.38,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffe0b8"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
							}}
						}},
						{n="EntryName",c="TextLabel",a={F2R="T1308:4831"},p={Position=UDim2.new(0.146087,0,0.313568,0),Size=UDim2.new(0.81913,0,0.404941,0),ZIndex=3,Text="Player_01",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}}
					}}
				}}
			}},
			{n="GiveSection",c="Frame",a={F2R="A:13"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
				{n="KindRow",c="Frame",a={F2R="A:9"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.160116,0),ZIndex=1},k={
					{n="ItemKindButton",c="TextButton",a={F2R="1076:4858"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.104525,0,1,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Relief",c="Frame",a={F2R="A:1"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4859"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1.000068,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05554,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05554,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4860"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadcff"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a2d7fe")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fefeff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4861"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.192963,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4862"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4864"},p={Position=UDim2.new(-0.846133,0,-1.035897,0),Size=UDim2.new(2.774623,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}}
						}},
						{n="Selected",c="Frame",a={F2R="A:2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4859"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4860"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#577da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4861"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.192963,0,0.270455,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4862"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4864"},p={Position=UDim2.new(-0.846133,0,-0.920818,0),Size=UDim2.new(2.774623,0,2.866659,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="InnerTop",c="Frame",a={F2R="1163:4581"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="1163:4582"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.113507,0,0.2915,0),Size=UDim2.new(0.772985,0,0.482284,0),ZIndex=3,Text="ITEM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1076:4865"},p={Position=UDim2.new(0.113507,0,0.258159,0),Size=UDim2.new(0.772985,0,0.482284,0),ZIndex=4,Text="ITEM",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="BoxKindButton",c="TextButton",a={F2R="1076:4866"},p={Position=UDim2.new(0.111305,0,0,0),Size=UDim2.new(0.098339,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Relief",c="Frame",a={F2R="A:5"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4867"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4868"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4869"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.205102,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4870"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4872"},p={Position=UDim2.new(-0.899362,0,-1.035897,0),Size=UDim2.new(2.949173,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}}
						}},
						{n="Selected",c="Frame",a={F2R="A:6"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4867"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4868"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4869"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.205102,0,0.270455,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4870"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4872"},p={Position=UDim2.new(-0.899362,0,-0.920818,0),Size=UDim2.new(2.949173,0,2.866659,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="InnerTop",c="Frame",a={F2R="S1076_48663"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="S1076_48664"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.120648,0,0.2915,0),Size=UDim2.new(0.758704,0,0.482284,0),ZIndex=3,Text="BOX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1076:4873"},p={Position=UDim2.new(0.120648,0,0.258159,0),Size=UDim2.new(0.758704,0,0.482284,0),ZIndex=4,Text="BOX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="TrailKindButton",c="TextButton",a={F2R="1076:4875"},p={Position=UDim2.new(0.216424,0,0,0),Size=UDim2.new(0.118983,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Relief",c="Frame",a={F2R="A:9"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4876"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4877"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4878"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.169516,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4879"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4881"},p={Position=UDim2.new(-0.743319,0,-1.035897,0),Size=UDim2.new(2.437479,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}}
						}},
						{n="Selected",c="Frame",a={F2R="A:10"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4876"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4877"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4878"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.169516,0,0.270455,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4879"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4881"},p={Position=UDim2.new(-0.743319,0,-0.920818,0),Size=UDim2.new(2.437479,0,2.866659,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="InnerTop",c="Frame",a={F2R="S1076_48757"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="S1076_48758"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.099715,0,0.2915,0),Size=UDim2.new(0.80057,0,0.482284,0),ZIndex=3,Text="TRAIL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1076:4882"},p={Position=UDim2.new(0.099715,0,0.258159,0),Size=UDim2.new(0.80057,0,0.482284,0),ZIndex=4,Text="TRAIL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="PotionKindButton",c="TextButton",a={F2R="1076:4884"},p={Position=UDim2.new(0.342186,0,0,0),Size=UDim2.new(0.146356,0,1,0),ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Relief",c="Frame",a={F2R="A:13"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4885"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4886"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4887"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.137811,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4888"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4890"},p={Position=UDim2.new(-0.604296,0,-1.035897,0),Size=UDim2.new(1.981598,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}}
						}},
						{n="Selected",c="Frame",a={F2R="A:14"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4885"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4886"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4887"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.137811,0,0.270455,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4888"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4890"},p={Position=UDim2.new(-0.604296,0,-0.920818,0),Size=UDim2.new(1.981598,0,2.866659,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="InnerTop",c="Frame",a={F2R="S1076_488411"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="S1076_488412"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.081065,0,0.2915,0),Size=UDim2.new(0.837869,0,0.482284,0),ZIndex=3,Text="POTION",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1076:4891"},p={Position=UDim2.new(0.081065,0,0.258159,0),Size=UDim2.new(0.837869,0,0.482284,0),ZIndex=4,Text="POTION",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="GamepassKindButton",c="TextButton",a={F2R="1076:4893"},p={Position=UDim2.new(0.495339,0,0,0),Size=UDim2.new(0.110983,0,1,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Relief",c="Frame",a={F2R="A:17"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4894"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4895"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4896"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.181735,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4897"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4899"},p={Position=UDim2.new(-0.7969,0,-1.035897,0),Size=UDim2.new(2.61318,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}}
						}},
						{n="Selected",c="Frame",a={F2R="A:18"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4894"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4895"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4896"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.181735,0,0.270455,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4897"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4899"},p={Position=UDim2.new(-0.7969,0,-0.920818,0),Size=UDim2.new(2.61318,0,2.866659,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="InnerTop",c="Frame",a={F2R="S1076_489315"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="S1076_489316"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.106903,0,0.2915,0),Size=UDim2.new(0.786194,0,0.482284,0),ZIndex=3,Text="PASS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1076:4900"},p={Position=UDim2.new(0.106903,0,0.258159,0),Size=UDim2.new(0.786194,0,0.482284,0),ZIndex=4,Text="PASS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="CashKindButton",c="TextButton",a={F2R="1076:4902"},p={Position=UDim2.new(0.613102,0,0,0),Size=UDim2.new(0.114593,0,1,0),ZIndex=6},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Relief",c="Frame",a={F2R="A:21"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4903"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4904"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4905"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.176009,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4906"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4908"},p={Position=UDim2.new(-0.771794,0,-1.035897,0),Size=UDim2.new(2.530853,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}}
						}},
						{n="Selected",c="Frame",a={F2R="A:22"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4903"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4904"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4905"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.176009,0,0.270455,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4906"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4908"},p={Position=UDim2.new(-0.771794,0,-0.920818,0),Size=UDim2.new(2.530853,0,2.866659,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="InnerTop",c="Frame",a={F2R="S1076_490219"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="S1076_490220"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.103535,0,0.2915,0),Size=UDim2.new(0.79293,0,0.482284,0),ZIndex=3,Text="CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1076:4909"},p={Position=UDim2.new(0.103535,0,0.258159,0),Size=UDim2.new(0.79293,0,0.482284,0),ZIndex=4,Text="CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="SpeedKindButton",c="TextButton",a={F2R="1076:4911"},p={Position=UDim2.new(0.734475,0,0,0),Size=UDim2.new(0.129068,0,1,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Relief",c="Frame",a={F2R="A:25"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4912"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4913"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4914"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.156271,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4915"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4917"},p={Position=UDim2.new(-0.68524,0,-1.035897,0),Size=UDim2.new(2.247026,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}}
						}},
						{n="Selected",c="Frame",a={F2R="A:26"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4912"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4913"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4914"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.156271,0,0.270455,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4915"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4917"},p={Position=UDim2.new(-0.68524,0,-0.920818,0),Size=UDim2.new(2.247026,0,2.866659,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="InnerTop",c="Frame",a={F2R="S1076_491123"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="S1076_491124"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.091924,0,0.2915,0),Size=UDim2.new(0.816152,0,0.482284,0),ZIndex=3,Text="SPEED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1076:4918"},p={Position=UDim2.new(0.091924,0,0.258159,0),Size=UDim2.new(0.816152,0,0.482284,0),ZIndex=4,Text="SPEED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="MegaKindButton",c="TextButton",a={F2R="1076:4920"},p={Position=UDim2.new(0.870322,0,0,0),Size=UDim2.new(0.119508,0,1,0),ZIndex=8},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Relief",c="Frame",a={F2R="A:29"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4921"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4922"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4923"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.16877,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4924"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4926"},p={Position=UDim2.new(-0.740051,0,-1.035897,0),Size=UDim2.new(2.426762,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}}
						}},
						{n="Selected",c="Frame",a={F2R="A:30"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
							{n="Rectangle 1",c="Frame",a={F2R="1076:4921"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1076:4922"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4923"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.16877,0,0.270455,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1076:4924"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4926"},p={Position=UDim2.new(-0.740051,0,-0.920818,0),Size=UDim2.new(2.426762,0,2.866659,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="InnerTop",c="Frame",a={F2R="S1076_492027"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="S1076_492028"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.099277,0,0.2915,0),Size=UDim2.new(0.801447,0,0.482284,0),ZIndex=3,Text="MEGA",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1076:4927"},p={Position=UDim2.new(0.099277,0,0.258159,0),Size=UDim2.new(0.801447,0,0.482284,0),ZIndex=4,Text="MEGA",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="SearchRow",c="Frame",a={F2R="A:10"},p={Position=UDim2.new(0,0,0.181951,0),Size=UDim2.new(0.805085,0,0.160116,0),ZIndex=2},k={
					{n="SearchBox",c="TextBox",a={F2R="1076:4929"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.610526,0,1,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="SEARCH ITEM...",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
						{c="UIPadding",p={PaddingLeft=UDim.new(0.04138,0),PaddingRight=UDim.new(0.04138,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="MutationButton",c="TextButton",a={F2R="1076:4931"},p={Position=UDim2.new(0.621053,0,0,0),Size=UDim2.new(0.378947,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1076:4932"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1076:4933"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4934"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.066111,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1076:4935"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4937"},p={Position=UDim2.new(-0.058644,0,-1.035897,0),Size=UDim2.new(0.950617,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.044444,0,0.2915,0),Size=UDim2.new(0.911111,0,0.482284,0),ZIndex=5,Text="MUTATION: NONE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1076:4938"},p={Position=UDim2.new(0.044444,0,0.258159,0),Size=UDim2.new(0.911111,0,0.482284,0),ZIndex=6,Text="MUTATION: NONE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="GiveRow",c="Frame",a={F2R="A:11"},p={Position=UDim2.new(0.813559,0,0.181951,0),Size=UDim2.new(0.186441,0,0.160116,0),ZIndex=3},k={
					{n="GiveButton",c="TextButton",a={F2R="1076:4939"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1076:4940"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1076:4941"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1076:4942"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.108182,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1076:4943"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1076:4945"},p={Position=UDim2.new(-0.277782,0,-1.035897,0),Size=UDim2.new(1.555555,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.35,0,0.2915,0),Size=UDim2.new(0.380733,0,0.482284,0),ZIndex=5,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1076:4946"},p={Position=UDim2.new(0.35,0,0.258159,0),Size=UDim2.new(0.380733,0,0.482284,0),ZIndex=6,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="ChoiceList",c="ScrollingFrame",a={F2R="1076:4947"},p={Position=UDim2.new(0,0,0.363901,0),Size=UDim2.new(1,0,0.545852,0),ClipsDescendants=true,ZIndex=4,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y},k={
					{c="UIGridLayout",p={CellSize=UDim2.new(0.15537,0,0.48,0),CellPadding=UDim2.new(0.01017,0,0.04,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=6}},
					{n="Template",c="TextButton",a={F2R="1076:4951"},p={Position=UDim2.new(0.165537,0,0,0),Size=UDim2.new(0.155368,0,0.48,0),Visible=false,ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.09722,0)}},
						{n="Relief",c="Frame",a={F2R="A:137"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.09722,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#7a8296")),ColorSequenceKeypoint.new(1,Color3.fromHex("#4a5164"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.03333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Pressed",c="Frame",a={F2R="A:140"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.09722,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#646b7b")),ColorSequenceKeypoint.new(1,Color3.fromHex("#3d4252"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.03333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="InnerTop",c="Frame",a={F2R="C1076_4951138"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.09722,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="C1076_4951139"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.09722,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="ItemIcon",c="ImageLabel",a={F2R="1210:4559"},p={Position=UDim2.new(0.314541,0,0.069444,0),Size=UDim2.new(0.370908,0,0.472222,0),ZIndex=3}},
						{n="EntryName",c="TextLabel",a={F2R="1076:4953"},p={Position=UDim2.new(0.085012,0,0.705514,0),Size=UDim2.new(0.829966,0,0.238587,0),ZIndex=4,Text="HOT DOG",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0688,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Selected",c="Frame",a={F2R="A:12"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=5},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.09722,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.04278,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="TargetBoostSection",c="Frame",a={F2R="A:90012"},p={Position=UDim2.new(0,0,0.181951,0),Size=UDim2.new(1,0,0.818049,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#222431")),ColorSequenceKeypoint.new(1,Color3.fromHex("#161820"))}),Rotation=90}},
					{n="MegaLuckCard",c="Frame",a={F2R="1308:6520"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.326554,0,0.542705,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05738,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a05cf0")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5e2ab8"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.01967,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="EntryName",c="TextLabel",a={F2R="1308:6521"},p={Position=UDim2.new(0.041522,0,0.06391,0),Size=UDim2.new(0.499288,0,0.140806,0),ZIndex=1,Text="MEGA LUCK",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Hint",c="TextLabel",a={F2R="1308:6522"},p={Position=UDim2.new(0.041522,0,0.223746,0),Size=UDim2.new(0.916955,0,0.173939,0),ZIndex=2,Text="Next box only.",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#f1f4ff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}},
						{n="MegaLuckBox",c="TextBox",a={F2R="1308:6523"},p={Position=UDim2.new(0.041522,0,0.57377,0),Size=UDim2.new(0.475779,0,0.360656,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="x 250",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0.13091,0),PaddingRight=UDim.new(0.13091,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="MegaLuckButton",c="TextButton",a={F2R="1308:6525"},p={Position=UDim2.new(0.543253,0,0.57377,0),Size=UDim2.new(0.415224,0,0.360656,0),ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{n="Rectangle 1",c="Frame",a={F2R="1308:6526"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1308:6527"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1308:6528"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.14875,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1308:6529"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1308:6531"},p={Position=UDim2.new(-0.56945,0,-1.035897,0),Size=UDim2.new(2.138888,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.29375,0,0.2915,0),Size=UDim2.new(0.523508,0,0.482284,0),ZIndex=5,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Label",c="TextLabel",a={F2R="1308:6532"},p={Position=UDim2.new(0.29375,0,0.258159,0),Size=UDim2.new(0.523508,0,0.482284,0),ZIndex=6,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="MegaLockCard",c="Frame",a={F2R="1308:6533"},p={Position=UDim2.new(0.336724,0,0,0),Size=UDim2.new(0.326554,0,0.542705,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05738,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#3c8bef")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1a4fb8"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.01967,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="EntryName",c="TextLabel",a={F2R="1308:6534"},p={Position=UDim2.new(0.041522,0,0.06391,0),Size=UDim2.new(0.504662,0,0.140806,0),ZIndex=1,Text="MEGA LOCK",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Hint",c="TextLabel",a={F2R="1308:6535"},p={Position=UDim2.new(0.041522,0,0.223746,0),Size=UDim2.new(0.956072,0,0.140806,0),ZIndex=2,Text="Duration: 45s, 10 or 2h.",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#f1f4ff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}},
						{n="MegaLockBox",c="TextBox",a={F2R="1308:6536"},p={Position=UDim2.new(0.041522,0,0.57377,0),Size=UDim2.new(0.475779,0,0.360656,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="45s",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0.13091,0),PaddingRight=UDim.new(0.13091,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="MegaLockButton",c="TextButton",a={F2R="1308:6538"},p={Position=UDim2.new(0.543253,0,0.57377,0),Size=UDim2.new(0.415224,0,0.360656,0),ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{n="Rectangle 1",c="Frame",a={F2R="1308:6539"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1308:6540"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1308:6541"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.14875,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1308:6542"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1308:6544"},p={Position=UDim2.new(-0.56945,0,-1.035897,0),Size=UDim2.new(2.138888,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.29375,0,0.2915,0),Size=UDim2.new(0.523508,0,0.482284,0),ZIndex=5,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Label",c="TextLabel",a={F2R="1308:6545"},p={Position=UDim2.new(0.29375,0,0.258159,0),Size=UDim2.new(0.523508,0,0.482284,0),ZIndex=6,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="MegaForceCard",c="Frame",a={F2R="1308:6546"},p={Position=UDim2.new(0.673446,0,0,0),Size=UDim2.new(0.326554,0,0.542705,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05738,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f5a02e")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c26a0b"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.01967,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="EntryName",c="TextLabel",a={F2R="1308:6547"},p={Position=UDim2.new(0.041522,0,0.06391,0),Size=UDim2.new(0.556098,0,0.140806,0),ZIndex=1,Text="MEGA FORCE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Hint",c="TextLabel",a={F2R="1308:6548"},p={Position=UDim2.new(0.001704,0,0.223746,0),Size=UDim2.new(0.998296,0,0.140806,0),ZIndex=2,Text="Duration, default 5 min.",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#f1f4ff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}},
						{n="MegaForceBox",c="TextBox",a={F2R="1308:6549"},p={Position=UDim2.new(0.041522,0,0.57377,0),Size=UDim2.new(0.475779,0,0.360656,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="5 min",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0.13091,0),PaddingRight=UDim.new(0.13091,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="MegaForceButton",c="TextButton",a={F2R="1308:6551"},p={Position=UDim2.new(0.543253,0,0.57377,0),Size=UDim2.new(0.415224,0,0.360656,0),ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{n="Rectangle 1",c="Frame",a={F2R="1308:6552"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1308:6553"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1308:6554"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.14875,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1308:6555"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1308:6557"},p={Position=UDim2.new(-0.56945,0,-1.035897,0),Size=UDim2.new(2.138888,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.29375,0,0.2915,0),Size=UDim2.new(0.523508,0,0.482284,0),ZIndex=5,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Label",c="TextLabel",a={F2R="1308:6558"},p={Position=UDim2.new(0.29375,0,0.258159,0),Size=UDim2.new(0.523508,0,0.482284,0),ZIndex=6,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="BoostStatusBar",c="Frame",a={F2R="1308:6559"},p={Position=UDim2.new(0,0,0.697496,0),Size=UDim2.new(0.664407,0,0.19573,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="BoostStatus",c="TextLabel",a={F2R="1308:6560"},p={Position=UDim2.new(0.030612,0,0.068182,0),Size=UDim2.new(1.831178,0,0.79845,0),ZIndex=1,Text="ACTIVE ON<font color=\"#ffffff\"> Player_01\nLUCK ×250 · LOCK 0:45 · FORCE off</font>",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextColor3=Color3.fromHex("#9aff09"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}}
					}},
					{n="ClearBoostsButton",c="TextButton",a={F2R="1308:6561"},p={Position=UDim2.new(0.677966,0,0.697496,0),Size=UDim2.new(0.322034,0,0.19573,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1308:6562"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1308:6563"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f98098")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1308:6564"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.062632,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1308:6565"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1308:6567"},p={Position=UDim2.new(0.049705,0,-1.037482,0),Size=UDim2.new(0.900584,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.202632,0,0.2915,0),Size=UDim2.new(0.69543,0,0.404941,0),ZIndex=5,Text="CLEAR BOOSTS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1308:6568"},p={Position=UDim2.new(0.202632,0,0.258159,0),Size=UDim2.new(0.69543,0,0.404941,0),ZIndex=6,Text="CLEAR BOOSTS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}}
			}},
			{n="TitlesSection",c="Frame",a={F2R="A:8"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3},k={
				{n="SectionTitle",c="TextLabel",a={F2R="1078:4809"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.334887,0,0.064838,0),ZIndex=1,Text="TITLE FOR THE TARGET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TitleRow",c="Frame",a={F2R="A:5"},p={Position=UDim2.new(0,0,0.065502,0),Size=UDim2.new(1,0,0.160116,0),ZIndex=2},k={
					{n="TitleOwnerButton",c="TextButton",a={F2R="1078:4810"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.243644,0,1,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
						{n="Relief",c="Frame",a={F2R="A:31"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f5a02e")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c26a0b"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Rim",c="Frame",a={F2R="R1078_4810_35"},p={Position=UDim2.new(0.016696,0,0.054545,0),Size=UDim2.new(0.966609,0,0.890909,0),ZIndex=1},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.11735,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03929,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
							}}
						}},
						{n="Pressed",c="Frame",a={F2R="A:34"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c98326")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9f5709"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Rim",c="Frame",a={F2R="R1078_4810_36"},p={Position=UDim2.new(0.016696,0,0.054545,0),Size=UDim2.new(0.966609,0,0.890909,0),ZIndex=1},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.11735,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03929,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.67),NumberSequenceKeypoint.new(0.55,0.67),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
							}},
							{n="InnerTop",c="Frame",a={F2R="C1078_481032"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="C1078_481033"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="EntryName",c="TextLabel",a={F2R="1078:4811"},p={Position=UDim2.new(0.305217,0,0.318182,0),Size=UDim2.new(0.476964,0,0.404941,0),ZIndex=3,Text="OWNER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Selected",c="Frame",a={F2R="A:1"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.07,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="TitleOgButton",c="TextButton",a={F2R="1078:4812"},p={Position=UDim2.new(0.252119,0,0,0),Size=UDim2.new(0.243644,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
						{n="Relief",c="Frame",a={F2R="A:37"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a05cf0")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5e2ab8"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Rim",c="Frame",a={F2R="R1078_4812_41"},p={Position=UDim2.new(0.016696,0,0.054545,0),Size=UDim2.new(0.966609,0,0.890909,0),ZIndex=1},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.11735,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03929,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
							}}
						}},
						{n="Pressed",c="Frame",a={F2R="A:40"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#834bc5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#4d2297"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Rim",c="Frame",a={F2R="R1078_4812_42"},p={Position=UDim2.new(0.016696,0,0.054545,0),Size=UDim2.new(0.966609,0,0.890909,0),ZIndex=1},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.11735,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03929,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.67),NumberSequenceKeypoint.new(0.55,0.67),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
							}},
							{n="InnerTop",c="Frame",a={F2R="C1078_481238"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="C1078_481239"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="EntryName",c="TextLabel",a={F2R="1078:4813"},p={Position=UDim2.new(0.423478,0,0.318182,0),Size=UDim2.new(0.186522,0,0.404941,0),ZIndex=3,Text="OG",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Selected",c="Frame",a={F2R="A:2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.07,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="TitleTesterButton",c="TextButton",a={F2R="1078:4814"},p={Position=UDim2.new(0.504237,0,0,0),Size=UDim2.new(0.243644,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
						{n="Relief",c="Frame",a={F2R="A:43"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#3c8bef")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1a4fb8"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Rim",c="Frame",a={F2R="R1078_4814_47"},p={Position=UDim2.new(0.016696,0,0.054545,0),Size=UDim2.new(0.966609,0,0.890909,0),ZIndex=1},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.11735,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03929,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
							}}
						}},
						{n="Pressed",c="Frame",a={F2R="A:46"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#3172c4")),ColorSequenceKeypoint.new(1,Color3.fromHex("#154197"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Rim",c="Frame",a={F2R="R1078_4814_48"},p={Position=UDim2.new(0.016696,0,0.054545,0),Size=UDim2.new(0.966609,0,0.890909,0),ZIndex=1},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.11735,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03929,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.67),NumberSequenceKeypoint.new(0.55,0.67),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
							}},
							{n="InnerTop",c="Frame",a={F2R="C1078_481444"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="C1078_481445"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="EntryName",c="TextLabel",a={F2R="1078:4815"},p={Position=UDim2.new(0.315652,0,0.318182,0),Size=UDim2.new(0.45185,0,0.404941,0),ZIndex=3,Text="TESTER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Selected",c="Frame",a={F2R="A:3"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.07,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="TitleVipButton",c="TextButton",a={F2R="1078:4816"},p={Position=UDim2.new(0.756356,0,0,0),Size=UDim2.new(0.243644,0,1,0),ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
						{n="Relief",c="Frame",a={F2R="A:49"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#e8408a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a4155e"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Rim",c="Frame",a={F2R="R1078_4816_53"},p={Position=UDim2.new(0.016696,0,0.054545,0),Size=UDim2.new(0.966609,0,0.890909,0),ZIndex=1},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.11735,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03929,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
							}}
						}},
						{n="Pressed",c="Frame",a={F2R="A:52"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#be3471")),ColorSequenceKeypoint.new(1,Color3.fromHex("#86114d"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Rim",c="Frame",a={F2R="R1078_4816_54"},p={Position=UDim2.new(0.016696,0,0.054545,0),Size=UDim2.new(0.966609,0,0.890909,0),ZIndex=1},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.11735,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03929,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.67),NumberSequenceKeypoint.new(0.55,0.67),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
							}},
							{n="InnerTop",c="Frame",a={F2R="C1078_481650"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="C1078_481651"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="EntryName",c="TextLabel",a={F2R="1078:4817"},p={Position=UDim2.new(0.413043,0,0.318182,0),Size=UDim2.new(0.214911,0,0.404941,0),ZIndex=3,Text="VIP",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Selected",c="Frame",a={F2R="A:4"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.07,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="TitleActionRow",c="Frame",a={F2R="A:6"},p={Position=UDim2.new(0,0,0.243814,0),Size=UDim2.new(1,0,0.160116,0),ZIndex=3},k={
					{n="GiveTitleButton",c="TextButton",a={F2R="1078:4818"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.495763,0,1,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1078:4819"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1078:4820"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1078:4821"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.040684,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1078:4822"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:4824"},p={Position=UDim2.new(0.207501,0,-1.035897,0),Size=UDim2.new(0.584995,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.373504,0,0.3075,0),Size=UDim2.new(0.317043,0,0.404941,0),ZIndex=5,Text="GIVE TITLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1078:4825"},p={Position=UDim2.new(0.373504,0,0.274159,0),Size=UDim2.new(0.317043,0,0.404941,0),ZIndex=6,Text="GIVE TITLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="RemoveTitleButton",c="TextButton",a={F2R="1078:4826"},p={Position=UDim2.new(0.504237,0,0,0),Size=UDim2.new(0.495763,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1078:4827"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1078:4828"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f98098")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1078:4829"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.040684,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1078:4830"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:4832"},p={Position=UDim2.new(0.207501,0,-1.037482,0),Size=UDim2.new(0.584995,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.32735,0,0.3075,0),Size=UDim2.new(0.429731,0,0.404941,0),ZIndex=5,Text="REMOVE TITLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1078:4833"},p={Position=UDim2.new(0.32735,0,0.274159,0),Size=UDim2.new(0.429731,0,0.404941,0),ZIndex=6,Text="REMOVE TITLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="SectionTitle",c="TextLabel",a={F2R="1078:4834"},p={Position=UDim2.new(0,0,0.433042,0),Size=UDim2.new(0.539731,0,0.064838,0),ZIndex=4,Text="WEEKLY TITLES : reset every Monday",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="WeeklyList",c="ScrollingFrame",a={F2R="A:7"},p={Position=UDim2.new(0,0,0.498544,0),Size=UDim2.new(1,0,0.501456,0),ClipsDescendants=true,ZIndex=5,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y},k={
					{c="UIGridLayout",p={CellSize=UDim2.new(0.32768,0,0.79826,0),CellPadding=UDim2.new(0.00847,0,0.03628,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=3}},
					{n="Template",c="Frame",a={F2R="1078:4835"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.327683,0,0.798258,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06364,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#e8408a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a4155e"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.02182,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Icon",c="ImageLabel",a={F2R="1078:4836"},p={Position=UDim2.new(0.041379,0,0.036364,0),Size=UDim2.new(0.113793,0,0.2,0),ClipsDescendants=true,ZIndex=1}},
						{n="EntryName",c="TextLabel",a={F2R="1078:4837"},p={Position=UDim2.new(0.175862,0,0.063636,0),Size=UDim2.new(0.391985,0,0.161976,0),ZIndex=2,Text="FASTEST",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0786,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Avatar",c="ImageLabel",a={F2R="1078:4838"},p={Position=UDim2.new(0.041379,0,0.254545,0),Size=UDim2.new(0.113793,0,0.2,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#e0607e"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.09091,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Head",c="Frame",a={F2R="1078:4839"},p={Position=UDim2.new(0.3,0,0.159818,0),Size=UDim2.new(0.4,0,0.4,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.1},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
							}},
							{n="Body",c="Frame",a={F2R="1078:4840"},p={Position=UDim2.new(0.14,0,0.620045,0),Size=UDim2.new(0.72,0,0.5,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.1},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
							}}
						}},
						{n="HolderLabel",c="TextLabel",a={F2R="1078:4841"},p={Position=UDim2.new(0.186207,0,0.263636,0),Size=UDim2.new(0.296998,0,0.161976,0),ZIndex=4,Text="Cantin",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.26},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}},
						{n="ValueLabel",c="TextLabel",a={F2R="1078:4842"},p={Position=UDim2.new(0.474059,0,0.263636,0),Size=UDim2.new(0.525941,0,0.161976,0),ZIndex=5,Text="12.4K speed",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}},
						{n="AwardButton",c="TextButton",a={F2R="1078:4843"},p={Position=UDim2.new(0.046552,0,0.518182,0),Size=UDim2.new(0.906896,0,0.4,0),ZIndex=6},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{n="Rectangle 1",c="Frame",a={F2R="1078:4844"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1078:4845"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1078:4846"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.067871,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1078:4847"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:4849"},p={Position=UDim2.new(0.01204,0,-1.035897,0),Size=UDim2.new(0.97592,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.343158,0,0.3075,0),Size=UDim2.new(0.402685,0,0.404941,0),ZIndex=5,Text="AWARD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Label",c="TextLabel",a={F2R="1078:4850"},p={Position=UDim2.new(0.343158,0,0.274159,0),Size=UDim2.new(0.402685,0,0.404941,0),ZIndex=6,Text="AWARD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}}
				}}
			}},
			{n="TeleportSection",c="Frame",a={F2R="A:2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=4},k={
				{n="SectionTitle",c="TextLabel",a={F2R="1077:5588"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.659445,0,0.064838,0),ZIndex=1,Text="TELEPORT : tap a place, the target goes there",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="ZoneList",c="ScrollingFrame",a={F2R="1077:5589"},p={Position=UDim2.new(0,0,0.065502,0),Size=UDim2.new(1,0,0.443959,0),ClipsDescendants=true,ZIndex=2,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y},k={
					{c="UIGridLayout",p={CellSize=UDim2.new(0.23814,0,0.47541,0),CellPadding=UDim2.new(0.01017,0,0.04918,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=4}},
					{n="Template",c="TextButton",a={F2R="1077:5593"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.238136,0,0.47541,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12069,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#e8408a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a4155e"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.04138,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Icon",c="ImageLabel",a={F2R="1077:5594"},p={Position=UDim2.new(0.407473,0,0.086207,0),Size=UDim2.new(0.185053,0,0.448276,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["7897f314"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="EntryName",c="TextLabel",a={F2R="1077:5595"},p={Position=UDim2.new(0.346975,0,0.655172,0),Size=UDim2.new(0.426554,0,0.307196,0),ZIndex=2,Text="ZONE 1",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.248},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0846,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Selected",c="Frame",a={F2R="A:1"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=3},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.12069,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.0531,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}}
			}},
			{n="AnnounceSection",c="Frame",a={F2R="A:90009"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=5},k={
				{n="SectionTitle",c="TextLabel",a={F2R="1308:5164"},p={Position=UDim2.new(0.00339,0,0.006539,0),Size=UDim2.new(0.857106,0,0.064838,0),ZIndex=1,Text="ANNOUNCE : one message for everybody, shown at the top",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="AnnounceField",c="Frame",a={F2R="1308:5165"},p={Position=UDim2.new(0,0,0.065502,0),Size=UDim2.new(1,0,0.363901,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.026,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.02,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="AnnounceBox",c="TextBox",a={F2R="A:90002"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.44,0),ClipsDescendants=true,ZIndex=1,Text="",PlaceholderText="Double luck weekend starts now!",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0.02034,0),PaddingRight=UDim.new(0.02034,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}}
				}},
				{n="AnnounceCount",c="TextLabel",a={F2R="1308:5167"},p={Position=UDim2.new(0.915254,0,0.334789,0),Size=UDim2.new(0.077103,0,0.064838,0),ZIndex=3,Text="31/70",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}}
				}},
				{n="SecondsLabel",c="TextLabel",a={F2R="1308:5168"},p={Position=UDim2.new(0.00339,0,0.516001,0),Size=UDim2.new(0.163563,0,0.064838,0),ZIndex=4,Text="SHOW FOR",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#9aff09"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}}
				}},
				{n="SecondsBox",c="TextBox",a={F2R="1308:5169"},p={Position=UDim2.new(0.176271,0,0.465793,0),Size=UDim2.new(0.152542,0,0.160116,0),ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="8 s",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
					{c="UIPadding",p={PaddingLeft=UDim.new(0.13333,0),PaddingRight=UDim.new(0.13333,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="SecondsHint",c="TextLabel",a={F2R="1308:5171"},p={Position=UDim2.new(0.345763,0,0.516001,0),Size=UDim2.new(0.238318,0,0.064838,0),ZIndex=6,Text="3 to 120 seconds",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}}
				}},
				{n="ScopeThisButton",c="TextButton",a={F2R="1308:5172"},p={Position=UDim2.new(0,0,0.752536,0),Size=UDim2.new(0.254237,0,0.160116,0),ZIndex=7},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{n="Relief",c="Frame",a={F2R="A:90003"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Rectangle 1",c="Frame",a={F2R="1308:5173"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1.000068,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05554,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05554,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1308:5174"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadcff"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a4d7fe")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fefeff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1308:5175"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.079333,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1308:5176"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1308:5178"},p={Position=UDim2.new(-0.070373,0,-1.035897,0),Size=UDim2.new(1.14074,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}}
					}},
					{n="Selected",c="Frame",a={F2R="A:90004"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{n="Rectangle 1",c="Frame",a={F2R="1308:5173"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1308:5174"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1308:5175"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.079333,0,0.270455,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1308:5176"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1308:5178"},p={Position=UDim2.new(-0.070373,0,-0.920818,0),Size=UDim2.new(1.14074,0,2.866659,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="InnerTop",c="Frame",a={F2R="1308:5180"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
						}},
						{n="InnerSides",c="Frame",a={F2R="1308:5179"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
						}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.183333,0,0.2915,0),Size=UDim2.new(0.74694,0,0.404941,0),ZIndex=3,Text="THIS SERVER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1308:5181"},p={Position=UDim2.new(0.183333,0,0.258159,0),Size=UDim2.new(0.74694,0,0.404941,0),ZIndex=4,Text="THIS SERVER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="ScopeAllButton",c="TextButton",a={F2R="1308:5182"},p={Position=UDim2.new(0.267797,0,0.752536,0),Size=UDim2.new(0.254237,0,0.160116,0),ZIndex=8},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{n="Relief",c="Frame",a={F2R="A:90007"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Rectangle 1",c="Frame",a={F2R="1308:5183"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1308:5184"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1308:5185"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.079333,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1308:5186"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1308:5188"},p={Position=UDim2.new(-0.070373,0,-1.035897,0),Size=UDim2.new(1.14074,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}}
					}},
					{n="Selected",c="Frame",a={F2R="A:90008"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
						{n="Rectangle 1",c="Frame",a={F2R="1308:5183"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1308:5184"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1308:5185"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.079333,0,0.270455,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1308:5186"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1308:5188"},p={Position=UDim2.new(-0.070373,0,-0.920818,0),Size=UDim2.new(1.14074,0,2.866659,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="InnerTop",c="Frame",a={F2R="S1308_518290005"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
						}},
						{n="InnerSides",c="Frame",a={F2R="S1308_518290006"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
						}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.17,0,0.2915,0),Size=UDim2.new(0.7731,0,0.404941,0),ZIndex=3,Text="ALL SERVERS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1308:5189"},p={Position=UDim2.new(0.17,0,0.258159,0),Size=UDim2.new(0.7731,0,0.404941,0),ZIndex=4,Text="ALL SERVERS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="SendAllButton",c="TextButton",a={F2R="1308:5190"},p={Position=UDim2.new(0.535593,0,0.752536,0),Size=UDim2.new(0.464407,0,0.160116,0),ZIndex=9},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{n="Rectangle 1",c="Frame",a={F2R="1308:5191"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1308:5192"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1308:5193"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.043431,0,0.304254,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1308:5194"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1308:5196"},p={Position=UDim2.new(0.187752,0,-1.035897,0),Size=UDim2.new(0.624493,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.187956,0,0.2915,0),Size=UDim2.new(0.72569,0,0.404941,0),ZIndex=5,Text="SEND ANNOUNCEMENT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1308:5197"},p={Position=UDim2.new(0.187956,0,0.258159,0),Size=UDim2.new(0.72569,0,0.404941,0),ZIndex=6,Text="SEND ANNOUNCEMENT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="PollsSection",c="Frame",a={F2R="A:7"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=6},k={
				{n="SectionTitle",c="TextLabel",a={F2R="1077:6329"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.535474,0,0.064838,0),ZIndex=1,Text="POLL : a question and 2 to 4 answers",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="PollQuestionBox",c="TextBox",a={F2R="1077:6330"},p={Position=UDim2.new(0,0,0.065502,0),Size=UDim2.new(1,0,0.160116,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="Which zone should we open next?",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
					{c="UIPadding",p={PaddingLeft=UDim.new(0.02034,0),PaddingRight=UDim.new(0.02034,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="AnswerBox1Row",c="Frame",a={F2R="A:1"},p={Position=UDim2.new(0,0,0.243814,0),Size=UDim2.new(0.495763,0,0.160116,0),ZIndex=3},k={
					{n="AnswerBox1",c="TextBox",a={F2R="1077:6332"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="Zone 3 next",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
						{c="UIPadding",p={PaddingLeft=UDim.new(0.15043,0),PaddingRight=UDim.new(0.15043,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Letter",c="Frame",a={F2R="1077:6334"},p={Position=UDim2.new(0.02735,0,0.204545,0),Size=UDim2.new(0.088889,0,0.590909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.15385,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#3c8bef")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1a4fb8"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.07692,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="LetterLabel",c="TextLabel",a={F2R="1077:6335"},p={Position=UDim2.new(0.288462,0,0.192308,0),Size=UDim2.new(0.542268,0,0.685284,0),ZIndex=1,Text="A",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}}
					}}
				}},
				{n="AnswerBox2Row",c="Frame",a={F2R="A:2"},p={Position=UDim2.new(0.504237,0,0.243814,0),Size=UDim2.new(0.495763,0,0.160116,0),ZIndex=4},k={
					{n="AnswerBox2",c="TextBox",a={F2R="1077:6336"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="Zone 4 next",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
						{c="UIPadding",p={PaddingLeft=UDim.new(0.15043,0),PaddingRight=UDim.new(0.15043,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Letter",c="Frame",a={F2R="1077:6338"},p={Position=UDim2.new(0.02735,0,0.204545,0),Size=UDim2.new(0.088889,0,0.590909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.15385,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#e8408a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a4155e"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.07692,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="LetterLabel",c="TextLabel",a={F2R="1077:6339"},p={Position=UDim2.new(0.288462,0,0.192308,0),Size=UDim2.new(0.518121,0,0.685284,0),ZIndex=1,Text="B",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}}
					}}
				}},
				{n="AnswerBox3Row",c="Frame",a={F2R="A:3"},p={Position=UDim2.new(0,0,0.422125,0),Size=UDim2.new(0.495763,0,0.160116,0),ZIndex=5},k={
					{n="AnswerBox3",c="TextBox",a={F2R="1077:6340"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="Other",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
						{c="UIPadding",p={PaddingLeft=UDim.new(0.15043,0),PaddingRight=UDim.new(0.15043,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Letter",c="Frame",a={F2R="1077:6342"},p={Position=UDim2.new(0.02735,0,0.204545,0),Size=UDim2.new(0.088889,0,0.590909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.15385,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#3fc07a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#177a44"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.07692,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="LetterLabel",c="TextLabel",a={F2R="1077:6343"},p={Position=UDim2.new(0.307692,0,0.192308,0),Size=UDim2.new(0.50001,0,0.685284,0),ZIndex=1,Text="C",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}}
					}}
				}},
				{n="AnswerBox4Row",c="Frame",a={F2R="A:4"},p={Position=UDim2.new(0.504237,0,0.422125,0),Size=UDim2.new(0.495763,0,0.160116,0),ZIndex=6},k={
					{n="AnswerBox4",c="TextBox",a={F2R="1077:6344"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="optional answer",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
						{c="UIPadding",p={PaddingLeft=UDim.new(0.15043,0),PaddingRight=UDim.new(0.15043,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Letter",c="Frame",a={F2R="1077:6346"},p={Position=UDim2.new(0.02735,0,0.204545,0),Size=UDim2.new(0.088889,0,0.590909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.15385,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a05cf0")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5e2ab8"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.07692,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="LetterLabel",c="TextLabel",a={F2R="1077:6347"},p={Position=UDim2.new(0.288462,0,0.192308,0),Size=UDim2.new(0.554342,0,0.685284,0),ZIndex=1,Text="D",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}}
					}}
				}},
				{n="PollDurationList",c="Frame",a={F2R="A:5"},p={Position=UDim2.new(0,0,0.600437,0),Size=UDim2.new(0.494915,0,0.160116,0),ZIndex=7},k={
					{c="UIGridLayout",p={CellSize=UDim2.new(0.31507,0,1,0),CellPadding=UDim2.new(0.0274,0,0,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=3}},
					{n="Template",c="TextButton",a={F2R="1077:6348"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.315068,0,1,0),Visible=false,ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Relief",c="Frame",a={F2R="A:57"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{n="Rectangle 1",c="Frame",a={F2R="1077:6349"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1077:6350"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1077:6351"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.129348,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1077:6352"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:6354"},p={Position=UDim2.new(-0.429957,0,-1.035897,0),Size=UDim2.new(1.859902,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}}
						}},
						{n="Pressed",c="Frame",a={F2R="A:58"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
							{n="Rectangle 1",c="Frame",a={F2R="1077:6349"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1077:6350"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1077:6351"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.129348,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1077:6352"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:6354"},p={Position=UDim2.new(-0.429957,0,-1.035897,0),Size=UDim2.new(1.859902,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="InnerTop",c="Frame",a={F2R="S1077_634855"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="InnerSides",c="Frame",a={F2R="S1077_634856"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.342391,0,0.3075,0),Size=UDim2.new(0.40063,0,0.404941,0),ZIndex=3,Text="30 S",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1077:6355"},p={Position=UDim2.new(0.342391,0,0.274159,0),Size=UDim2.new(0.40063,0,0.404941,0),ZIndex=4,Text="30 S",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Selected",c="Frame",a={F2R="A:6"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=5},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15909,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.07,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="LaunchPollButton",c="TextButton",a={F2R="1077:6374"},p={Position=UDim2.new(0.508475,0,0.600437,0),Size=UDim2.new(0.491525,0,0.160116,0),ZIndex=8},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{n="Rectangle 1",c="Frame",a={F2R="1077:6375"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1077:6376"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1077:6377"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.041034,0,0.304254,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1077:6378"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:6380"},p={Position=UDim2.new(0.204979,0,-1.035897,0),Size=UDim2.new(0.590038,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.331034,0,0.3075,0),Size=UDim2.new(0.420446,0,0.404941,0),ZIndex=5,Text="LAUNCH POLL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1077:6381"},p={Position=UDim2.new(0.331034,0,0.274159,0),Size=UDim2.new(0.420446,0,0.404941,0),ZIndex=6,Text="LAUNCH POLL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="PollLive",c="Frame",a={F2R="A:90013"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=9,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#242735")),ColorSequenceKeypoint.new(1,Color3.fromHex("#161820"))}),Rotation=90}},
					{n="SectionTitle",c="TextLabel",a={F2R="1308:6831"},p={Position=UDim2.new(0.00339,0,0.006539,0),Size=UDim2.new(0.736594,0,0.064838,0),ZIndex=1,Text="POLL RESULTS : Which zone should we open next?",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="PollResultList",c="ScrollingFrame",a={F2R="1308:6832"},p={Position=UDim2.new(0,0,0.065502,0),Size=UDim2.new(1,0,0.567686,0),ClipsDescendants=true,ZIndex=2,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.02051,0)}},
						{c="UIGridLayout",p={CellSize=UDim2.new(1,0,0.30769,0),CellPadding=UDim2.new(0,0,0.03846,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=1}},
						{n="Template",c="Frame",a={F2R="T1308:6833"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.307692,0),Visible=false,ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#10131c"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06667,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#9aff09"),Thickness=0.04167,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="BarFill",c="Frame",a={F2R="T1308:6834"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.47,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#3c8bef")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1a4fb8"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(1,0.45)})}}
							}},
							{n="Letter",c="Frame",a={F2R="T1308:6835"},p={Position=UDim2.new(0.013559,0,0.229167,0),Size=UDim2.new(0.044068,0,0.541667,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15385,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#3c8bef")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1a4fb8"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.07692,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="LetterLabel",c="TextLabel",a={F2R="T1308:6836"},p={Position=UDim2.new(0.288462,0,0.183827,0),Size=UDim2.new(0.542268,0,0.816173,0),ZIndex=1,Text="A",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}}
								}}
							}},
							{n="EntryName",c="TextLabel",a={F2R="T1308:6837"},p={Position=UDim2.new(0.074576,0,0.329104,0),Size=UDim2.new(0.835593,0,0.371196,0),ZIndex=3,Text="Zone 3 next",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}}
							}},
							{n="PercentLabel",c="TextLabel",a={F2R="T1308:6838"},p={Position=UDim2.new(0.923729,0,0.329104,0),Size=UDim2.new(0.063003,0,0.371196,0),ZIndex=4,Text="47%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}}
							}}
						}}
					}},
					{n="PollStatusBar",c="Frame",a={F2R="1308:6851"},p={Position=UDim2.new(0,0,0.752536,0),Size=UDim2.new(0.664407,0,0.160116,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="PollStatus",c="TextLabel",a={F2R="1308:6852"},p={Position=UDim2.new(0.030612,0,0.313568,0),Size=UDim2.new(0.959606,0,0.598217,0),ZIndex=1,Text="RUNNING<font color=\"#ffffff\"> · 38 votes · 0:42 left</font>",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextColor3=Color3.fromHex("#9aff09"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}}
					}},
					{n="EndPollButton",c="TextButton",a={F2R="1308:6853"},p={Position=UDim2.new(0.677966,0,0.752536,0),Size=UDim2.new(0.322034,0,0.160116,0),ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1308:6854"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1308:6855"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f98098")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1308:6856"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.062632,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1308:6857"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1308:6859"},p={Position=UDim2.new(0.049705,0,-1.037482,0),Size=UDim2.new(0.900584,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.305263,0,0.2915,0),Size=UDim2.new(0.455862,0,0.404941,0),ZIndex=5,Text="END POLL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1308:6860"},p={Position=UDim2.new(0.305263,0,0.258159,0),Size=UDim2.new(0.455862,0,0.404941,0),ZIndex=6,Text="END POLL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}}
			}},
			{n="StatsSection",c="Frame",a={F2R="A:1"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.487627,0),Visible=false,ZIndex=7},k={
				{n="SectionTitle",c="TextLabel",a={F2R="1078:5658"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.65173,0,0.132966,0),ZIndex=1,Text="CASH AND SPEED : type an amount, tap GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="CashRow",c="Frame",a={F2R="1078:5659"},p={Position=UDim2.new(0,0,0.134328,0),Size=UDim2.new(1,0,0.41791,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#161a26"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05357,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.03571,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Icon_cash",c="ImageLabel",a={F2R="1078:5660"},p={Position=UDim2.new(0.013559,0,0.196429,0),Size=UDim2.new(0.057627,0,0.607143,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
					{n="StatName",c="TextLabel",a={F2R="1078:5661"},p={Position=UDim2.new(0.081356,0,0.160714,0),Size=UDim2.new(0.082423,0,0.318168,0),ZIndex=2,Text="CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}},
					{n="NowLabel",c="TextLabel",a={F2R="1078:5662"},p={Position=UDim2.new(0.081356,0,0.482143,0),Size=UDim2.new(0.167819,0,0.318168,0),ZIndex=3,Text="now $1.25M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.248},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}},
					{n="CashBox",c="TextBox",a={F2R="1078:5663"},p={Position=UDim2.new(0.254237,0,0.107143,0),Size=UDim2.new(0.571186,0,0.785714,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="Amount (1.5M, 2B...)",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
						{c="UIPadding",p={PaddingLeft=UDim.new(0.03561,0),PaddingRight=UDim.new(0.03561,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="GiveCashButton",c="TextButton",a={F2R="1078:5665"},p={Position=UDim2.new(0.833898,0,0.107143,0),Size=UDim2.new(0.152542,0,0.785714,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1078:5666"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1078:5667"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1078:5668"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.132222,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1078:5669"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:5671"},p={Position=UDim2.new(-0.450622,0,-1.035897,0),Size=UDim2.new(1.901233,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.316667,0,0.3075,0),Size=UDim2.new(0.46534,0,0.404941,0),ZIndex=5,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1078:5672"},p={Position=UDim2.new(0.316667,0,0.274159,0),Size=UDim2.new(0.46534,0,0.404941,0),ZIndex=6,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="SpeedRow",c="Frame",a={F2R="1078:5673"},p={Position=UDim2.new(0,0,0.58209,0),Size=UDim2.new(1,0,0.41791,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#161a26"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05357,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.03571,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Icon_speed",c="ImageLabel",a={F2R="1078:5674"},p={Position=UDim2.new(0.013559,0,0.196429,0),Size=UDim2.new(0.057627,0,0.607143,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["646697a2"] or ""),ScaleType=Enum.ScaleType.Fit}},
					{n="StatName",c="TextLabel",a={F2R="1078:5675"},p={Position=UDim2.new(0.081356,0,0.160714,0),Size=UDim2.new(0.097321,0,0.318168,0),ZIndex=2,Text="SPEED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}},
					{n="NowLabel",c="TextLabel",a={F2R="1078:5676"},p={Position=UDim2.new(0.081356,0,0.482143,0),Size=UDim2.new(0.136694,0,0.318168,0),ZIndex=3,Text="now 3.4K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.248},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}},
					{n="SpeedBox",c="TextBox",a={F2R="1078:5677"},p={Position=UDim2.new(0.254237,0,0.107143,0),Size=UDim2.new(0.571186,0,0.785714,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="Amount (1.5K, 2M...)",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
						{c="UIPadding",p={PaddingLeft=UDim.new(0.03561,0),PaddingRight=UDim.new(0.03561,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="GiveSpeedButton",c="TextButton",a={F2R="1078:5679"},p={Position=UDim2.new(0.833898,0,0.107143,0),Size=UDim2.new(0.152542,0,0.785714,0),ZIndex=5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1078:5680"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1078:5681"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1078:5682"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.132222,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1078:5683"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:5685"},p={Position=UDim2.new(-0.450622,0,-1.035897,0),Size=UDim2.new(1.901233,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.316667,0,0.3075,0),Size=UDim2.new(0.46534,0,0.404941,0),ZIndex=5,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1078:5686"},p={Position=UDim2.new(0.316667,0,0.274159,0),Size=UDim2.new(0.46534,0,0.404941,0),ZIndex=6,Text="GIVE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}}
			}},
			{n="BaseSection",c="Frame",a={F2R="A:2"},p={Position=UDim2.new(0,0,0.502183,0),Size=UDim2.new(1,0,0.497817,0),Visible=false,ZIndex=8},k={
				{n="SectionTitle",c="TextLabel",a={F2R="1078:5687"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.486525,0,0.130244,0),ZIndex=1,Text="LEVELS : tap - or + to change now",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TreadmillRow",c="Frame",a={F2R="1078:5688"},p={Position=UDim2.new(0,0,0.131579,0),Size=UDim2.new(0.327683,0,0.657895,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#161a26"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.03333,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.02222,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="EntryName",c="TextLabel",a={F2R="1078:5689"},p={Position=UDim2.new(0.179312,0,0.055556,0),Size=UDim2.new(0.812526,0,0.197971,0),ZIndex=1,Text="TREADMILL LEVEL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.26},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}},
					{n="TreadmillMinusButton",c="TextButton",a={F2R="1078:5690"},p={Position=UDim2.new(0.041379,0,0.244444,0),Size=UDim2.new(0.227587,0,0.488889,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1078:5691"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1078:5692"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f98098")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1078:5693"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.270455,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1078:5694"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:5696"},p={Position=UDim2.new(-1.444455,0,-1.037482,0),Size=UDim2.new(3.888886,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.306818,0,0.114318,0),Size=UDim2.new(0.386364,0,0.684063,0),ZIndex=5,Text="−",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0603,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1078:5697"},p={Position=UDim2.new(0.306818,0,0.080977,0),Size=UDim2.new(0.386364,0,0.684063,0),ZIndex=6,Text="−",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0603,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="TreadmillLevelLabel",c="TextLabel",a={F2R="1078:5698"},p={Position=UDim2.new(0.289656,0,0.244444,0),Size=UDim2.new(0.538873,0,0.578812,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="LV 7",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
						{c="UIPadding",p={PaddingLeft=UDim.new(0.31558,0),PaddingRight=UDim.new(0.31557,0),PaddingTop=UDim.new(0.31818,0),PaddingBottom=UDim.new(0.33979,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="TreadmillPlusButton",c="TextButton",a={F2R="1078:5700"},p={Position=UDim2.new(0.731034,0,0.244444,0),Size=UDim2.new(0.227587,0,0.488889,0),ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1078:5701"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1078:5702"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1078:5703"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.270455,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1078:5704"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:5706"},p={Position=UDim2.new(-1.444455,0,-1.035897,0),Size=UDim2.new(3.888886,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.329545,0,0.148409,0),Size=UDim2.new(0.340909,0,0.631443,0),ZIndex=5,Text="+",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0646,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1078:5707"},p={Position=UDim2.new(0.329545,0,0.115068,0),Size=UDim2.new(0.340909,0,0.631443,0),ZIndex=6,Text="+",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0646,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="RangeHint",c="TextLabel",a={F2R="1078:5708"},p={Position=UDim2.new(0.391382,0,0.766667,0),Size=UDim2.new(0.292127,0,0.197971,0),ZIndex=5,Text="0 to 19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}}
				}},
				{n="ShopLevelRow",c="Frame",a={F2R="1078:5709"},p={Position=UDim2.new(0.336158,0,0.131579,0),Size=UDim2.new(0.327683,0,0.657895,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#161a26"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.03333,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.02222,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="EntryName",c="TextLabel",a={F2R="1078:5710"},p={Position=UDim2.new(0.282761,0,0.055556,0),Size=UDim2.new(0.552732,0,0.197971,0),ZIndex=1,Text="SHOP LEVEL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.26},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}},
					{n="ShopLevelMinusButton",c="TextButton",a={F2R="1078:5711"},p={Position=UDim2.new(0.041379,0,0.244444,0),Size=UDim2.new(0.227587,0,0.488889,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1078:5712"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1078:5713"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f98098")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1078:5714"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.270455,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1078:5715"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:5717"},p={Position=UDim2.new(-1.444455,0,-1.037482,0),Size=UDim2.new(3.888886,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.306818,0,0.114318,0),Size=UDim2.new(0.386364,0,0.684063,0),ZIndex=5,Text="−",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0603,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1078:5718"},p={Position=UDim2.new(0.306818,0,0.080977,0),Size=UDim2.new(0.386364,0,0.684063,0),ZIndex=6,Text="−",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0603,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="ShopLevelLevelLabel",c="TextLabel",a={F2R="1078:5719"},p={Position=UDim2.new(0.289656,0,0.244444,0),Size=UDim2.new(0.530069,0,0.578812,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="LV 3",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
						{c="UIPadding",p={PaddingLeft=UDim.new(0.31558,0),PaddingRight=UDim.new(0.31557,0),PaddingTop=UDim.new(0.31818,0),PaddingBottom=UDim.new(0.33979,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ShopLevelPlusButton",c="TextButton",a={F2R="1078:5721"},p={Position=UDim2.new(0.731034,0,0.244444,0),Size=UDim2.new(0.227587,0,0.488889,0),ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1078:5722"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1078:5723"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1078:5724"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.270455,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1078:5725"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:5727"},p={Position=UDim2.new(-1.444455,0,-1.035897,0),Size=UDim2.new(3.888886,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.329545,0,0.148409,0),Size=UDim2.new(0.340909,0,0.631443,0),ZIndex=5,Text="+",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0646,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1078:5728"},p={Position=UDim2.new(0.329545,0,0.115068,0),Size=UDim2.new(0.340909,0,0.631443,0),ZIndex=6,Text="+",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0646,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="RangeHint",c="TextLabel",a={F2R="1078:5729"},p={Position=UDim2.new(0.412071,0,0.766667,0),Size=UDim2.new(0.232861,0,0.197971,0),ZIndex=5,Text="1 to 5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}}
				}},
				{n="RayonsRow",c="Frame",a={F2R="1078:5730"},p={Position=UDim2.new(0.672317,0,0.131579,0),Size=UDim2.new(0.327683,0,0.657895,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#161a26"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.03333,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.02222,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="EntryName",c="TextLabel",a={F2R="1078:5731"},p={Position=UDim2.new(0.342244,0,0.055556,0),Size=UDim2.new(0.402539,0,0.197971,0),ZIndex=1,Text="SHELVES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.26},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}},
					{n="RayonsMinusButton",c="TextButton",a={F2R="1078:5732"},p={Position=UDim2.new(0.041379,0,0.244444,0),Size=UDim2.new(0.227587,0,0.488889,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1078:5733"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1078:5734"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f98098")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1078:5735"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.270455,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1078:5736"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:5738"},p={Position=UDim2.new(-1.444455,0,-1.037482,0),Size=UDim2.new(3.888886,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.306818,0,0.114318,0),Size=UDim2.new(0.386364,0,0.684063,0),ZIndex=5,Text="−",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0603,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1078:5739"},p={Position=UDim2.new(0.306818,0,0.080977,0),Size=UDim2.new(0.386364,0,0.684063,0),ZIndex=6,Text="−",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0603,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="RayonsLevelLabel",c="TextLabel",a={F2R="1078:5740"},p={Position=UDim2.new(0.289656,0,0.244444,0),Size=UDim2.new(0.530069,0,0.578812,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="LV 2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
						{c="UIPadding",p={PaddingLeft=UDim.new(0.31558,0),PaddingRight=UDim.new(0.31557,0),PaddingTop=UDim.new(0.31818,0),PaddingBottom=UDim.new(0.33979,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="RayonsPlusButton",c="TextButton",a={F2R="1078:5742"},p={Position=UDim2.new(0.731034,0,0.244444,0),Size=UDim2.new(0.227587,0,0.488889,0),ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1078:5743"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1078:5744"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1078:5745"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.270455,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1078:5746"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1078:5748"},p={Position=UDim2.new(-1.444455,0,-1.035897,0),Size=UDim2.new(3.888886,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.329545,0,0.148409,0),Size=UDim2.new(0.340909,0,0.631443,0),ZIndex=5,Text="+",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0646,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1078:5749"},p={Position=UDim2.new(0.329545,0,0.115068,0),Size=UDim2.new(0.340909,0,0.631443,0),ZIndex=6,Text="+",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0646,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="RangeHint",c="TextLabel",a={F2R="1078:5750"},p={Position=UDim2.new(0.412071,0,0.766667,0),Size=UDim2.new(0.232861,0,0.197971,0),ZIndex=5,Text="1 to 5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}}
				}}
			}},
			{n="AdminAbuseSection",c="Frame",a={F2R="A:8"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=9},k={
				{n="AbuseList",c="ScrollingFrame",a={F2R="A:7"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.983051,0,0.730713,0),ClipsDescendants=true,ZIndex=1,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,3.679039,0),ScrollingDirection=Enum.ScrollingDirection.Y},k={
					{n="SectionTitle",c="TextLabel",a={F2R="1308:6129"},p={Position=UDim2.new(0.003448,0,0.001777,0),Size=UDim2.new(0.550119,0,0.017624,0),ZIndex=1,Text="RUNNING NOW : tap STOP to end one",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="AbuseStatus",c="TextLabel",a={F2R="1308:6130"},p={Position=UDim2.new(0.836323,0,0.001777,0),Size=UDim2.new(0.163677,0,0.017624,0),ZIndex=2,Text="2 RUNNING",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#9aa0b8"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}},
					{n="RunningList",c="ScrollingFrame",a={F2R="1308:6131"},p={Position=UDim2.new(0,0,0.017804,0),Size=UDim2.new(1,0,0.114738,0),ClipsDescendants=true,ZIndex=3,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.02759,0)}},
						{c="UIGridLayout",p={CellSize=UDim2.new(1,0,0.48276,0),CellPadding=UDim2.new(0,0,0.03448,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=1}},
						{n="Template",c="Frame",a={F2R="T1308:6132"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.482759,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#10131c"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05714,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#9aff09"),Thickness=0.03571,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Icon_clover",c="ImageLabel",a={F2R="T1308:6133"},p={Position=UDim2.new(0.013793,0,0.232143,0),Size=UDim2.new(0.051724,0,0.535714,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["a02ba686"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="EntryName",c="TextLabel",a={F2R="T1308:6134"},p={Position=UDim2.new(0.07931,0,0.148161,0),Size=UDim2.new(0.748276,0,0.318168,0),ZIndex=2,Text="LUCK ×2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}}
							}},
							{n="StateLabel",c="TextLabel",a={F2R="T1308:6135"},p={Position=UDim2.new(0.07931,0,0.478518,0),Size=UDim2.new(0.748276,0,0.318168,0),ZIndex=3,Text="RUNNING 5:12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#9aff09"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}}
							}},
							{n="StopButton",c="TextButton",a={F2R="T1308:6136"},p={Position=UDim2.new(0.841379,0,0.107143,0),Size=UDim2.new(0.144828,0,0.785714,0),ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
								{n="Rectangle 1",c="Frame",a={F2R="T1308:6137"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rectangle 2",c="Frame",a={F2R="T1308:6138"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
									{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f98098")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
								}},
								{n="Rectangle 3",c="ImageLabel",a={F2R="T1308:6139"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.141667,0,0.304254,0)},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
								}},
								{n="Group 1",c="Frame",a={F2R="T1308:6140"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
									{n="Sunburst_spin",c="ImageLabel",a={F2R="T1308:6142"},p={Position=UDim2.new(-0.518524,0,-1.037482,0),Size=UDim2.new(2.037036,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
								}},
								{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.267857,0,0.2915,0),Size=UDim2.new(0.558372,0,0.404941,0),ZIndex=5,Text="STOP",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Label",c="TextLabel",a={F2R="T1308:6143"},p={Position=UDim2.new(0.267857,0,0.258159,0),Size=UDim2.new(0.558372,0,0.404941,0),ZIndex=6,Text="STOP",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}}
					}},
					{n="StopAllButton",c="TextButton",a={F2R="1308:6156"},p={Position=UDim2.new(0,0,0.140455,0),Size=UDim2.new(1,0,0.043521,0),ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1308:6157"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1308:6158"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f98098")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1308:6159"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.020517,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1308:6160"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1308:6162"},p={Position=UDim2.new(0.35249,0,-1.037482,0),Size=UDim2.new(0.295019,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.438793,0,0.2915,0),Size=UDim2.new(0.144463,0,0.404941,0),ZIndex=5,Text="STOP ALL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1308:6163"},p={Position=UDim2.new(0.438793,0,0.258159,0),Size=UDim2.new(0.144463,0,0.404941,0),ZIndex=6,Text="STOP ALL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="BoostsTitle",c="TextLabel",a={F2R="1080:4817"},p={Position=UDim2.new(0.003448,0,0.20277,0),Size=UDim2.new(0.73008,0,0.02099,0),ZIndex=5,Text="BOOSTS : fill a line to turn it on, then launch once",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="BoostList",c="Frame",a={F2R="A:2"},p={Position=UDim2.new(0,0,0.218595,0),Size=UDim2.new(1,0,0.135509,0),ZIndex=6},k={
						{c="UIGridLayout",p={CellSize=UDim2.new(0.49569,0,0.32117,0),CellPadding=UDim2.new(0.00862,0,0.01825,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=2}},
						{n="Template",c="TextButton",a={F2R="1216:5289"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.49569,0,0.321168,0),Visible=false,ZIndex=1},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
							{n="Relief",c="Frame",a={F2R="A:113"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10131c"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Pressed",c="Frame",a={F2R="A:116"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#1f6b3d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#123b21"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="InnerTop",c="Frame",a={F2R="C1216_5289114"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
								}},
								{n="InnerSides",c="Frame",a={F2R="C1216_5289115"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
								}}
							}},
							{n="EntryName",c="TextLabel",a={F2R="1216:5290"},p={Position=UDim2.new(0.146087,0,0.329545,0),Size=UDim2.new(0.19972,0,0.482284,0),ZIndex=3,Text="SPEED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}}
							}},
							{n="RowMinutesBox",c="TextBox",a={F2R="1216:5291"},p={Position=UDim2.new(0.742609,0,0.090909,0),Size=UDim2.new(0.229565,0,0.818182,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="min",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.07222,0)}},
								{c="UIPadding",p={PaddingLeft=UDim.new(0.18182,0),PaddingRight=UDim.new(0.18182,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.05556,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="RowFactorBox",c="TextBox",a={F2R="1216:5293"},p={Position=UDim2.new(0.54087,0,0.090909,0),Size=UDim2.new(0.187826,0,0.818182,0),ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="x ?",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.07222,0)}},
								{c="UIPadding",p={PaddingLeft=UDim.new(0.22222,0),PaddingRight=UDim.new(0.22222,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.05556,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="RowIcon",c="ImageLabel",a={F2R="1216:5295"},p={Position=UDim2.new(0.02087,0,0.159091,0),Size=UDim2.new(0.104348,0,0.681818,0),ClipsDescendants=true,ZIndex=6}},
							{n="Selected",c="Frame",a={F2R="A:1"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=7},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.13636,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.07,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="ThemesTitle",c="TextLabel",a={F2R="1080:4817"},p={Position=UDim2.new(0.003448,0,0.405539,0),Size=UDim2.new(0.724138,0,0.016991,0),ZIndex=7,Text="THEMES : pick a look, set the minutes, then launch",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ThemeList",c="Frame",a={F2R="A:4"},p={Position=UDim2.new(0,0,0.421365,0),Size=UDim2.new(1,0,0.135509,0),ZIndex=8},k={
						{c="UIGridLayout",p={CellSize=UDim2.new(0.49569,0,0.32117,0),CellPadding=UDim2.new(0.00862,0,0.01825,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=2}},
						{n="Template",c="TextButton",a={F2R="1216:5271"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.49569,0,0.321168,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#21643f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#133a25"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="InnerSides",c="Frame",a={F2R="1216:5272"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
							}},
							{n="InnerTop",c="Frame",a={F2R="1216:5273"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
							}},
							{n="EntryName",c="TextLabel",a={F2R="1216:5274"},p={Position=UDim2.new(0.146087,0,0.090909,0),Size=UDim2.new(0.392984,0,0.482284,0),ZIndex=3,Text="CLOVERFALL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}}
							}},
							{n="RowMinutesBox",c="TextBox",a={F2R="1216:5275"},p={Position=UDim2.new(0.742609,0,0.090909,0),Size=UDim2.new(0.229565,0,0.818182,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="6 min",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.07222,0)}},
								{c="UIPadding",p={PaddingLeft=UDim.new(0.18182,0),PaddingRight=UDim.new(0.18182,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.05556,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="RowIcon",c="ImageLabel",a={F2R="1216:5279"},p={Position=UDim2.new(0.02087,0,0.159091,0),Size=UDim2.new(0.104348,0,0.681818,0),ClipsDescendants=true,ZIndex=5}},
							{n="ThemeLabel",c="TextLabel",a={F2R="1216:5274"},p={Position=UDim2.new(0.146087,0,0.517716,0),Size=UDim2.new(0.333913,0,0.482284,0),ZIndex=6,Text="LUCK",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#c9cfe3"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}}
							}},
							{n="Selected",c="Frame",a={F2R="A:3"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=7},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.13636,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.07,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}},
					{n="EventsTitle",c="TextLabel",a={F2R="1080:5661"},p={Position=UDim2.new(0.003448,0,0.570722,0),Size=UDim2.new(0.724138,0,0.02099,0),ZIndex=9,Text="EVENTS : set the minutes, then tap GO or STOP",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="EventList",c="Frame",a={F2R="A:6"},p={Position=UDim2.new(0,0,0.586548,0),Size=UDim2.new(1,0,0.411474,0),ZIndex=10},k={
						{c="UIGridLayout",p={CellSize=UDim2.new(1,0,0.13462,0),CellPadding=UDim2.new(0,0,0.00962,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=1}},
						{n="Template",c="TextButton",a={F2R="1216:5350"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.134615,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#10131c"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05714,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.03571,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="EntryName",c="TextLabel",a={F2R="1216:5351"},p={Position=UDim2.new(0.07931,0,0.148161,0),Size=UDim2.new(0.199518,0,0.306755,0),ZIndex=1,Text="ADMIN ABUSE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}}
							}},
							{n="StateLabel",c="TextLabel",a={F2R="1216:5352"},p={Position=UDim2.new(0.07931,0,0.478518,0),Size=UDim2.new(0.06003,0,0.378938,0),ZIndex=2,Text="OFF",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}}
							}},
							{n="EventAction",c="Frame",a={F2R="1216:5353"},p={Position=UDim2.new(0.841379,0,0.107143,0),Size=UDim2.new(0.144828,0,0.785714,0),ZIndex=3},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{n="Rectangle 1",c="Frame",a={F2R="1216:5354"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rectangle 2",c="Frame",a={F2R="1216:5355"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
									{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
								}},
								{n="Rectangle 3",c="ImageLabel",a={F2R="1216:5356"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.141667,0,0.304254,0)},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
								}},
								{n="Group 1",c="Frame",a={F2R="1216:5357"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
									{n="Sunburst_spin",c="ImageLabel",a={F2R="1216:5359"},p={Position=UDim2.new(-0.518524,0,-1.035897,0),Size=UDim2.new(2.037036,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
								}},
								{n="F2R_Shadow_ActionLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.375,0,0.2915,0),Size=UDim2.new(0.319198,0,0.482284,0),ZIndex=5,Text="GO",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ActionLabel",c="TextLabel",a={F2R="1216:5360"},p={Position=UDim2.new(0.375,0,0.258159,0),Size=UDim2.new(0.319198,0,0.482284,0),ZIndex=6,Text="GO",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="RowIcon",c="ImageLabel",a={F2R="1216:5361"},p={Position=UDim2.new(0.013793,0,0.232143,0),Size=UDim2.new(0.051724,0,0.535714,0),ClipsDescendants=true,ZIndex=4}},
							{n="RowMinutesBox",c="TextBox",a={F2R="1216:5362"},p={Position=UDim2.new(0.717241,0,0.178571,0),Size=UDim2.new(0.113793,0,0.642857,0),ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="15 min",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.07222,0)}},
								{c="UIPadding",p={PaddingLeft=UDim.new(0.18182,0),PaddingRight=UDim.new(0.18182,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.05556,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="DurationLabel",c="TextLabel",a={F2R="1216:5364"},p={Position=UDim2.new(0.57069,0,0.353518,0),Size=UDim2.new(0.159888,0,0.378938,0),ZIndex=6,Text="DURATION",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}}
							}},
							{n="Selected",c="Frame",a={F2R="A:5"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=7},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.10714,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.055,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}}
				}},
				{n="ScopeThisButton",c="TextButton",a={F2R="1080:4866"},p={Position=UDim2.new(0,0,0.752536,0),Size=UDim2.new(0.254237,0,0.160116,0),ZIndex=2},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{n="Relief",c="Frame",a={F2R="A:87"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Rectangle 1",c="Frame",a={F2R="1080:4867"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1.000068,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05554,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05554,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1080:4868"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadcff"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a4d7fe")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fefeff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1080:4869"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.079333,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1080:4870"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1080:4872"},p={Position=UDim2.new(-0.070373,0,-1.035897,0),Size=UDim2.new(1.14074,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}}
					}},
					{n="Selected",c="Frame",a={F2R="A:88"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{n="Rectangle 1",c="Frame",a={F2R="1080:4867"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1080:4868"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1080:4869"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.079333,0,0.270455,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1080:4870"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1080:4872"},p={Position=UDim2.new(-0.070373,0,-0.920818,0),Size=UDim2.new(1.14074,0,2.866659,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="InnerTop",c="Frame",a={F2R="1192:4593"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
						}},
						{n="InnerSides",c="Frame",a={F2R="1192:4594"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
						}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.2,0,0.068772,0),Size=UDim2.new(0.633333,0,0.964569,0),ZIndex=3,Text="THIS SERVER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1080:4873"},p={Position=UDim2.new(0.2,0,0.035431,0),Size=UDim2.new(0.633333,0,0.964569,0),ZIndex=4,Text="THIS SERVER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="ScopeAllButton",c="TextButton",a={F2R="1080:4874"},p={Position=UDim2.new(0.267797,0,0.752536,0),Size=UDim2.new(0.254237,0,0.160116,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{n="Relief",c="Frame",a={F2R="A:91"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Rectangle 1",c="Frame",a={F2R="1080:4875"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1080:4876"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1080:4877"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.079333,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1080:4878"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1080:4880"},p={Position=UDim2.new(-0.070373,0,-1.035897,0),Size=UDim2.new(1.14074,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}}
					}},
					{n="Selected",c="Frame",a={F2R="A:92"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
						{n="Rectangle 1",c="Frame",a={F2R="1080:4875"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1080:4876"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1080:4877"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.079333,0,0.270455,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1080:4878"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1080:4880"},p={Position=UDim2.new(-0.070373,0,-0.920818,0),Size=UDim2.new(1.14074,0,2.866659,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="InnerTop",c="Frame",a={F2R="S1080_487489"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
						}},
						{n="InnerSides",c="Frame",a={F2R="S1080_487490"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
						}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.19,0,0.2915,0),Size=UDim2.new(0.72907,0,0.390415,0),ZIndex=3,Text="ALL SERVERS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1080:4881"},p={Position=UDim2.new(0.19,0,0.258159,0),Size=UDim2.new(0.72907,0,0.390415,0),ZIndex=4,Text="ALL SERVERS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="LaunchEventButton",c="TextButton",a={F2R="1080:4883"},p={Position=UDim2.new(0.535593,0,0.752536,0),Size=UDim2.new(0.464407,0,0.160116,0),ZIndex=4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{n="Rectangle 1",c="Frame",a={F2R="1080:4884"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1080:4885"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1080:4886"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.043431,0,0.304254,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1080:4887"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1080:4889"},p={Position=UDim2.new(0.187752,0,-1.035897,0),Size=UDim2.new(0.624493,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.304745,0,0.068772,0),Size=UDim2.new(0.416058,0,0.964569,0),ZIndex=5,Text="LAUNCH EVENT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1080:4890"},p={Position=UDim2.new(0.304745,0,0.035431,0),Size=UDim2.new(0.416058,0,0.964569,0),ZIndex=6,Text="LAUNCH EVENT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="LogSection",c="Frame",a={F2R="A:2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=10},k={
				{n="SectionTitle",c="TextLabel",a={F2R="1077:9747"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.833695,0,0.064838,0),ZIndex=1,Text="LOG : last admin actions (who, what, when, which server)",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="FilterAll",c="TextButton",a={F2R="1077:9748"},p={Position=UDim2.new(0,0,0.065502,0),Size=UDim2.new(0.169492,0,0.160116,0),ZIndex=2},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{n="Relief",c="Frame",a={F2R="A:73"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1},k={
						{n="Rectangle 1",c="Frame",a={F2R="1077:9749"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1077:9750"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1077:9751"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.119,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1077:9752"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:9754"},p={Position=UDim2.new(-0.35556,0,-1.035897,0),Size=UDim2.new(1.71111,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}}
					}},
					{n="Pressed",c="Frame",a={F2R="A:74"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{n="Rectangle 1",c="Frame",a={F2R="1077:9749"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1077:9750"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1077:9751"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.119,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1077:9752"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:9754"},p={Position=UDim2.new(-0.35556,0,-1.035897,0),Size=UDim2.new(1.71111,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="InnerTop",c="Frame",a={F2R="S1077_974871"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
						}},
						{n="InnerSides",c="Frame",a={F2R="S1077_974872"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
						}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.37,0,0.418591,0),Size=UDim2.new(0.335618,0,0.404941,0),ZIndex=3,Text="ALL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1077:9755"},p={Position=UDim2.new(0.37,0,0.38525,0),Size=UDim2.new(0.335618,0,0.404941,0),ZIndex=4,Text="ALL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="FilterMe",c="TextButton",a={F2R="1077:9756"},p={Position=UDim2.new(0.183051,0,0.065502,0),Size=UDim2.new(0.169492,0,0.160116,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{n="Relief",c="Frame",a={F2R="A:77"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Rectangle 1",c="Frame",a={F2R="1077:9757"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1077:9758"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1077:9759"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.119,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1077:9760"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:9762"},p={Position=UDim2.new(-0.35556,0,-1.035897,0),Size=UDim2.new(1.71111,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}}
					}},
					{n="Pressed",c="Frame",a={F2R="A:78"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
						{n="Rectangle 1",c="Frame",a={F2R="1077:9757"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1077:9758"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1077:9759"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.119,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1077:9760"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:9762"},p={Position=UDim2.new(-0.35556,0,-1.035897,0),Size=UDim2.new(1.71111,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="InnerTop",c="Frame",a={F2R="S1077_975675"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
						}},
						{n="InnerSides",c="Frame",a={F2R="S1077_975676"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
						}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.395,0,0.3075,0),Size=UDim2.new(0.268126,0,0.404941,0),ZIndex=3,Text="ME",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1077:9763"},p={Position=UDim2.new(0.395,0,0.274159,0),Size=UDim2.new(0.268126,0,0.404941,0),ZIndex=4,Text="ME",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Dim",c="Frame",a={F2R="1077:9764"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#0a0b10"),BackgroundTransparency=0.5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}}
					}}
				}},
				{n="FilterBans",c="TextButton",a={F2R="1077:9765"},p={Position=UDim2.new(0.366102,0,0.065502,0),Size=UDim2.new(0.169492,0,0.160116,0),ZIndex=4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{n="Relief",c="Frame",a={F2R="A:81"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Rectangle 1",c="Frame",a={F2R="1077:9766"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1077:9767"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1077:9768"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.119,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1077:9769"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:9771"},p={Position=UDim2.new(-0.35556,0,-1.035897,0),Size=UDim2.new(1.71111,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}}
					}},
					{n="Pressed",c="Frame",a={F2R="A:82"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
						{n="Rectangle 1",c="Frame",a={F2R="1077:9766"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1077:9767"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1077:9768"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.119,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1077:9769"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:9771"},p={Position=UDim2.new(-0.35556,0,-1.035897,0),Size=UDim2.new(1.71111,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="InnerTop",c="Frame",a={F2R="S1077_976579"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
						}},
						{n="InnerSides",c="Frame",a={F2R="S1077_976580"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
						}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.305,0,0.3075,0),Size=UDim2.new(0.491007,0,0.404941,0),ZIndex=3,Text="BANS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1077:9772"},p={Position=UDim2.new(0.305,0,0.274159,0),Size=UDim2.new(0.491007,0,0.404941,0),ZIndex=4,Text="BANS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Dim",c="Frame",a={F2R="1077:9773"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#0a0b10"),BackgroundTransparency=0.5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}}
					}}
				}},
				{n="FilterEvents",c="TextButton",a={F2R="1077:9774"},p={Position=UDim2.new(0.549153,0,0.065502,0),Size=UDim2.new(0.169492,0,0.160116,0),ZIndex=5},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{n="Relief",c="Frame",a={F2R="A:85"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{n="Rectangle 1",c="Frame",a={F2R="1077:9775"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1077:9776"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1077:9777"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.119,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1077:9778"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:9780"},p={Position=UDim2.new(-0.35556,0,-1.035897,0),Size=UDim2.new(1.71111,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}}
					}},
					{n="Pressed",c="Frame",a={F2R="A:86"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
						{n="Rectangle 1",c="Frame",a={F2R="1077:9775"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1077:9776"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1077:9777"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.119,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1077:9778"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:9780"},p={Position=UDim2.new(-0.35556,0,-1.035897,0),Size=UDim2.new(1.71111,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="InnerTop",c="Frame",a={F2R="S1077_977483"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
						}},
						{n="InnerSides",c="Frame",a={F2R="S1077_977484"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
						}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.23,0,0.3075,0),Size=UDim2.new(0.679357,0,0.404941,0),ZIndex=3,Text="EVENTS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1077:9781"},p={Position=UDim2.new(0.23,0,0.274159,0),Size=UDim2.new(0.679357,0,0.404941,0),ZIndex=4,Text="EVENTS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Dim",c="Frame",a={F2R="1077:9782"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#0a0b10"),BackgroundTransparency=0.5},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}}
					}}
				}},
				{n="DateLabel",c="TextLabel",a={F2R="1077:9783"},p={Position=UDim2.new(0.826328,0,0.116448,0),Size=UDim2.new(0.173672,0,0.064838,0),ZIndex=6,Text="13 DEC 2026",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}}
				}},
				{n="LogList",c="ScrollingFrame",a={F2R="1077:9784"},p={Position=UDim2.new(0,0,0.247453,0),Size=UDim2.new(1,0,0.655022,0),ClipsDescendants=true,ZIndex=7,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,BackgroundColor3=Color3.fromHex("#161a26"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.01667,0)}},
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.14444,0),PaddingBottom=UDim.new(0,0)}},
					{c="UIGridLayout",p={CellSize=UDim2.new(1,0,0.16667,0),CellPadding=UDim2.new(0,0,0,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=1}},
					{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.01111,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Template",c="Frame",a={F2R="1077:9789"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.166667,0),Visible=false,ZIndex=1},k={
						{n="Time",c="TextLabel",a={F2R="1077:9790"},p={Position=UDim2.new(0.016949,0,0.233333,0),Size=UDim2.new(0.074975,0,0.593913,0),ZIndex=1,Text="14:02",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.26},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}},
						{n="Who",c="TextLabel",a={F2R="1077:9791"},p={Position=UDim2.new(0.122034,0,0.233333,0),Size=UDim2.new(0.137226,0,0.593913,0),ZIndex=2,Text="Player_01",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.26},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}},
						{n="Action",c="TextLabel",a={F2R="1077:9792"},p={Position=UDim2.new(0.298305,0,0.233333,0),Size=UDim2.new(0.351381,0,0.593913,0),ZIndex=3,Text="ABUSE LUCK x2 · 60 min",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.26},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}},
						{n="Server",c="TextLabel",a={F2R="1077:9793"},p={Position=UDim2.new(0.864407,0,0.233333,0),Size=UDim2.new(0.056884,0,0.593913,0),ZIndex=4,Text="ALL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.26},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}}
					}}
				}},
				{n="LogHeader",c="Frame",a={F2R="A:1"},p={Position=UDim2.new(0,0,0.247453,0),Size=UDim2.new(1,0,0.094614,0),ZIndex=8},k={
					{n="HeaderTime",c="TextLabel",a={F2R="1077:9785"},p={Position=UDim2.new(0.016949,0,0.230769,0),Size=UDim2.new(0.072048,0,0.685284,0),ZIndex=1,Text="TIME",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.248},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}},
					{n="HeaderWho",c="TextLabel",a={F2R="1077:9786"},p={Position=UDim2.new(0.122034,0,0.230769,0),Size=UDim2.new(0.078433,0,0.685284,0),ZIndex=2,Text="WHO",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.248},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}},
					{n="HeaderAction",c="TextLabel",a={F2R="1077:9787"},p={Position=UDim2.new(0.298305,0,0.230769,0),Size=UDim2.new(0.114081,0,0.685284,0),ZIndex=3,Text="ACTION",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.248},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}},
					{n="HeaderServer",c="TextLabel",a={F2R="1077:9788"},p={Position=UDim2.new(0.864407,0,0.230769,0),Size=UDim2.new(0.116475,0,0.685284,0),ZIndex=4,Text="SERVER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.248},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}}
					}}
				}}
			}},
			{n="MailSection",c="Frame",a={F2R="A:8"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=11},k={
				{n="SectionTitle",c="TextLabel",a={F2R="1077:10584"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.768518,0,0.064838,0),ZIndex=1,Text="MAIL : mailbox messages (Feedback_v1), newest first",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.08,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="DayList",c="Frame",a={F2R="A:6"},p={Position=UDim2.new(0,0,0.065502,0),Size=UDim2.new(0.718644,0,0.160116,0),ZIndex=2},k={
					{c="UIGridLayout",p={CellSize=UDim2.new(0.23585,0,1,0),CellPadding=UDim2.new(0.01887,0,0,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=4}},
					{n="Template",c="Frame",a={F2R="A:5"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.235849,0,1,0),Visible=false,ZIndex=1},k={
						{n="DayButton",c="TextButton",a={F2R="1077:10593"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{n="Relief",c="Frame",a={F2R="A:95"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
								{n="Rectangle 1",c="Frame",a={F2R="1077:10594"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rectangle 2",c="Frame",a={F2R="1077:10595"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
									{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
								}},
								{n="Rectangle 3",c="ImageLabel",a={F2R="1077:10596"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.119,0,0.304254,0)},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
								}},
								{n="Group 1",c="Frame",a={F2R="1077:10597"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
									{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:10599"},p={Position=UDim2.new(-0.35556,0,-1.035897,0),Size=UDim2.new(1.71111,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
								}}
							}},
							{n="Pressed",c="Frame",a={F2R="A:96"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
								{n="Rectangle 1",c="Frame",a={F2R="1077:10594"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rectangle 2",c="Frame",a={F2R="1077:10595"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5091be")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8bb4d1"))}),Rotation=-90}},
									{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#587da5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
								}},
								{n="Rectangle 3",c="ImageLabel",a={F2R="1077:10596"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8bcfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.119,0,0.304254,0)},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
								}},
								{n="Group 1",c="Frame",a={F2R="1077:10597"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ClipsDescendants=true,ZIndex=4},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
									{n="Sunburst_spin",c="ImageLabel",a={F2R="1077:10599"},p={Position=UDim2.new(-0.35556,0,-1.035897,0),Size=UDim2.new(1.71111,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
								}},
								{n="InnerTop",c="Frame",a={F2R="S1077_1059393"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
								}},
								{n="InnerSides",c="Frame",a={F2R="S1077_1059394"},p={Position=UDim2.new(0,0,0.111091,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
								}}
							}},
							{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.27,0,0.3075,0),Size=UDim2.new(0.574195,0,0.404941,0),ZIndex=3,Text="12 DEC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Label",c="TextLabel",a={F2R="1077:10600"},p={Position=UDim2.new(0.27,0,0.274159,0),Size=UDim2.new(0.574195,0,0.404941,0),ZIndex=4,Text="12 DEC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.195},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1206,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Dim",c="Frame",a={F2R="1077:10601"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#0a0b10"),BackgroundTransparency=0.5},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}}
							}}
						}}
					}}
				}},
				{n="CountLabel",c="TextLabel",a={F2R="1077:10620"},p={Position=UDim2.new(0.870755,0,0.116448,0),Size=UDim2.new(0.129245,0,0.064838,0),ZIndex=3,Text="5 TODAY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.223},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}}
				}},
				{n="MailList",c="ScrollingFrame",a={F2R="A:7"},p={Position=UDim2.new(0,0,0.247453,0),Size=UDim2.new(0.983051,0,0.451237,0),ClipsDescendants=true,ZIndex=4,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y},k={
					{c="UIGridLayout",p={CellSize=UDim2.new(1,0,0.48387,0),CellPadding=UDim2.new(0,0,0.03226,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=1}},
					{n="Template",c="Frame",a={F2R="1077:10621"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.483871,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#161a26"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.03333,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Avatar",c="ImageLabel",a={F2R="1077:10622"},p={Position=UDim2.new(0.013793,0,0.233333,0),Size=UDim2.new(0.055172,0,0.533333,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#4fb37e"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0625,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="SenderName",c="TextLabel",a={F2R="1077:10625"},p={Position=UDim2.new(0.082759,0,0.1,0),Size=UDim2.new(0.088174,0,0.296956,0),ZIndex=2,Text="Zoe_x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.26},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}},
						{n="When",c="TextLabel",a={F2R="1077:10626"},p={Position=UDim2.new(0.165517,0,0.1,0),Size=UDim2.new(0.205623,0,0.296956,0),ZIndex=3,Text="14:32 · ZONE 2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#9aa2bc"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}},
						{n="MessageText",c="TextLabel",a={F2R="1077:10627"},p={Position=UDim2.new(0.082759,0,0.4,0),Size=UDim2.new(0.903817,0,0.374165,0),ZIndex=4,Text="Love the pirate zone! Please add more trails and a parrot pet.",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.26},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}}
					}}
				}}
			}},
			{n="DangerSection",c="Frame",a={F2R="A:90010"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=12},k={
				{n="SectionTitle",c="TextLabel",a={F2R="1308:5460"},p={Position=UDim2.new(0.00339,0,0.006539,0),Size=UDim2.new(0.781287,0,0.064838,0),ZIndex=1,Text="RESET : pick what to wipe on the target, then confirm",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="ResetList",c="ScrollingFrame",a={F2R="1308:5461"},p={Position=UDim2.new(0,0,0.065502,0),Size=UDim2.new(1,0,0.640466,0),ClipsDescendants=true,ZIndex=2,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.01818,0)}},
					{c="UIGridLayout",p={CellSize=UDim2.new(0.48729,0,0.31818,0),CellPadding=UDim2.new(0.00847,0,0.02273,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=2}},
					{n="Template",c="Frame",a={F2R="T1308:5462"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.487288,0,0.318182,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#10131c"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05714,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.03571,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="EntryName",c="TextLabel",a={F2R="T1308:5463"},p={Position=UDim2.new(0.048696,0,0.353518,0),Size=UDim2.new(0.603478,0,0.318168,0),ZIndex=1,Text="CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}}
						}},
						{n="ResetItemButton",c="TextButton",a={F2R="T1308:5464"},p={Position=UDim2.new(0.68,0,0.107143,0),Size=UDim2.new(0.292174,0,0.785714,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
							{n="Rectangle 1",c="Frame",a={F2R="T1308:5465"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="T1308:5466"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f98098")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="T1308:5467"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.141667,0,0.304254,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="T1308:5468"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="T1308:5470"},p={Position=UDim2.new(-0.518524,0,-1.037482,0),Size=UDim2.new(2.037036,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.22619,0,0.2915,0),Size=UDim2.new(0.6518,0,0.404941,0),ZIndex=5,Text="RESET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Label",c="TextLabel",a={F2R="T1308:5471"},p={Position=UDim2.new(0.22619,0,0.258159,0),Size=UDim2.new(0.6518,0,0.404941,0),ZIndex=6,Text="RESET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}}
				}},
				{n="ResetHint",c="TextLabel",a={F2R="1308:5512"},p={Position=UDim2.new(0.516102,0,0.545852,0),Size=UDim2.new(0.449153,0,0.154443,0),ZIndex=3,Text="Whole profile : you must type RESET to confirm.",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#7f86a0"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}}
				}},
				{n="ResetRow",c="Frame",a={F2R="1308:5513"},p={Position=UDim2.new(0,0,0.752536,0),Size=UDim2.new(1,0,0.160116,0),ZIndex=4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.07273,0)}},
					{n="ResetProfileButton",c="TextButton",a={F2R="1308:5514"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="1308:5515"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="1308:5516"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f98098")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="1308:5517"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.020169,0,0.304254,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="1308:5518"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="1308:5520"},p={Position=UDim2.new(0.35499,0,-1.037482,0),Size=UDim2.new(0.290019,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.35339,0,0.2915,0),Size=UDim2.new(0.34207,0,0.404941,0),ZIndex=5,Text="RESET WHOLE PROFILE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="1308:5521"},p={Position=UDim2.new(0.35339,0,0.258159,0),Size=UDim2.new(0.34207,0,0.404941,0),ZIndex=6,Text="RESET WHOLE PROFILE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}}
			}}
		}},
		{n="StatusLabel",c="TextLabel",a={F2R="1076:4857"},p={Position=UDim2.new(0.210526,0,0.907248,0),Size=UDim2.new(0.07803,0,0.066314,0),ZIndex=5,Text="Ready.",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#9aff09"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191},k={
			{c="UITextSizeConstraint",p={MinTextSize=8}}
		}},
		{n="ResetConfirm",c="Frame",a={F2R="A:90011"},p={Position=UDim2.new(0.210526,0,0.116259,0),Size=UDim2.new(0.776316,0,0.85875,0),Visible=false,ZIndex=6},k={
			{n="ResetDim",c="Frame",a={F2R="1309:4873"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.07}},
			{n="ConfirmPanel",c="Frame",a={F2R="1309:4874"},p={Position=UDim2.new(0.144068,0,0.301299,0),Size=UDim2.new(0.711864,0,0.611354,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10131c"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.01905,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#f7375c"),Thickness=0.0119,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="ConfirmText",c="TextLabel",a={F2R="1309:4875"},p={Position=UDim2.new(-0.422061,0,0.071429,0),Size=UDim2.new(1.844122,0,0.209118,0),ZIndex=1,Text="Reset WHOLE PROFILE of Player_01?\nType <font color=\"#ff6b86\">RESET</font> to confirm.",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.191}},
				{n="ConfirmBox",c="TextBox",a={F2R="1309:4876"},p={Position=UDim2.new(0.028571,0,0.321429,0),Size=UDim2.new(0.942857,0,0.261905,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#0c0e15"),BackgroundTransparency=0,Text="",PlaceholderText="RESET",PlaceholderColor3=Color3.fromHex("#7d849b"),ClearTextOnFocus=false,MultiLine=false,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05909,0)}},
					{c="UIPadding",p={PaddingLeft=UDim.new(0.0303,0),PaddingRight=UDim.new(0.0303,0),PaddingTop=UDim.new(0.22,0),PaddingBottom=UDim.new(0.22,0)}},
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.04545,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="CancelButton",c="TextButton",a={F2R="1309:4878"},p={Position=UDim2.new(0.028571,0,0.642857,0),Size=UDim2.new(0.452381,0,0.261905,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
					{n="Rectangle 1",c="Frame",a={F2R="1309:4879"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1309:4880"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1309:4881"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.062632,0,0.304254,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1309:4882"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1309:4884"},p={Position=UDim2.new(0.049705,0,-1.035897,0),Size=UDim2.new(0.900584,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.344737,0,0.2915,0),Size=UDim2.new(0.369122,0,0.404941,0),ZIndex=5,Text="CANCEL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1309:4885"},p={Position=UDim2.new(0.344737,0,0.258159,0),Size=UDim2.new(0.369122,0,0.404941,0),ZIndex=6,Text="CANCEL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="ConfirmButton",c="TextButton",a={F2R="1309:4886"},p={Position=UDim2.new(0.519048,0,0.642857,0),Size=UDim2.new(0.452381,0,0.261905,0),ZIndex=4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06,0)}},
					{n="Rectangle 1",c="Frame",a={F2R="1309:4887"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#c11748"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Rectangle 2",c="Frame",a={F2R="1309:4888"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f7375c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#fa8198"))}),Rotation=-90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f98098")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
					}},
					{n="Rectangle 3",c="ImageLabel",a={F2R="1309:4889"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#ff5e7d"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.062632,0,0.304254,0)},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
					}},
					{n="Group 1",c="Frame",a={F2R="1309:4890"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888909,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
						{n="Sunburst_spin",c="ImageLabel",a={F2R="1309:4892"},p={Position=UDim2.new(0.049705,0,-1.037482,0),Size=UDim2.new(0.900584,0,3.224918,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
					}},
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.378947,0,0.2915,0),Size=UDim2.new(0.288164,0,0.404941,0),ZIndex=5,Text="RESET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="1309:4893"},p={Position=UDim2.new(0.378947,0,0.258159,0),Size=UDim2.new(0.288164,0,0.404941,0),ZIndex=6,Text="RESET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.191},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1131,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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

--!nonstrict
-- f2r_ui_boutique_v9.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud c_tree « UI_RobuxShop_v2 » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_RobuxShop_v2_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_RobuxShop_v2_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_Boutique, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   06f5578c : Icon 78x78 -> data/images/06f5578c.png
--   1b4dc353 : Icon, Watermark 230x230 -> data/images/1b4dc353.png
--   23dedc7c : Icon 310x310 -> data/images/23dedc7c.png
--   29a8e70a : Icon 90x90 -> data/images/29a8e70a.png
--   2ccfefa4 : SectionIconL, SectionIconR 80x80 -> data/images/2ccfefa4.png
--   393d2642 : Icon, Icon_4372, Icon_4733, Icon_5894, Icon_7598, Icon_8807, Img_1, Img_2, Img_3, Img_4, Img_5, Img_6 128x128 -> data/images/393d2642.png
--   3df6bae1 : Icon 310x310 -> data/images/3df6bae1.png
--   4d0612d0 : Icon 200x200 -> data/images/4d0612d0.png
--   5ae5b0b9 : Icon, Icon_2 240x240 -> data/images/5ae5b0b9.png
--   5c177679 : Art, FallingCrown_1, FallingCrown_10, FallingCrown_11, FallingCrown_2, FallingCrown_3, FallingCrown_4, FallingCrown_5, FallingCrown_6, FallingCrown_7, FallingCrown_8, FallingCrown_9, Icon 267x267 -> data/images/5c177679.png
--   646697a2 : Icon 256x256 -> data/images/646697a2.png
--   765a8148 : Icon, Img_1 512x512 -> data/images/765a8148.png
--   7a1521f2 : Rays 438x438 -> data/images/7a1521f2.png
--   82864bba : Icon 98x98 -> data/images/82864bba.png
--   84eccef6 : Icon 104x104 -> data/images/84eccef6.png
--   8bc5a9c1 : Icon 260x201 -> data/images/8bc5a9c1.png
--   a4a554c0 : Icon, Img_1, Watermark 512x512 -> data/images/a4a554c0.png
--   b0ad0c67 : Icon, Watermark 230x230 -> data/images/b0ad0c67.png
--   c5d2367c : Icon 176x176 -> data/images/c5d2367c.png
--   c89e9f7c : Icon 132x132 -> data/images/c89e9f7c.png
--   c8fd38a1 : Icon 84x84 -> data/images/c8fd38a1.png
--   caf49ce0 : Icon_lean_wiggle 128x128 -> data/images/caf49ce0.png (calque caché : inutile)
--   d52b0264 : Icon 128x128 -> data/images/d52b0264.png
--   db9e951b : Outline 55x55 -> data/images/db9e951b.png
--   e7a685e1 : Icon 429x436 -> data/images/e7a685e1.png
--   etoile4 : Sparkle 256x256 -> data/images/etoile4.png
--   f53d7292 : Icon, Img_1 512x512 -> data/images/f53d7292.png
--   f55de05d : HeaderIcon 256x256 -> data/images/f55de05d.png
--   f9318308 : SectionIconL, SectionIconR, Tile 92x92 -> data/images/f9318308.png
--   gainarro : GainArrow 197x177 -> data/images/gainarro.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   0d0cd0c7 = rbxassetid://139320447847280 : icône Robux du bouton d'achat (RobuxIcon.Icon) (PNG exporté de Figma (data/images/0d0cd0c7.png), à publier | ID d'Image repris de Config/SkillTree ou des scripts UI (correspondance par le nom), à confirmer en lecture du DEV)
--   214bdeef = rbxassetid://113386846132929 : Weld Surface (losanges en tuile des boutons) (PNG exporté de Figma (data/images/214bdeef.png) ; à publier ou à remplacer par Quilt si Clément confirme que c'est la même texture)
--   2ad3da3d = rbxassetid://106796926466727 : Pattern (motif de points, tuile) (Decal 120051321046632 -> Texture (lot 19, PreloadAsync Success))
--   3416a49c = rbxassetid://114903617420676 : basket rouge UI_Icon_SpeedBoost (SpeedIcon) (boutique Robux (v8.6, page Actuel), ID lu sur UI_RobuxShop_v2.Root.Window.List.Content.BoostsSection.Grid.Preview_1.ImageStack (DEV, lecture seule) ; déjà dans le jeu : Speed_2 ; même ID que UI_Icon_SpeedBoost)
--   3f94caf2 = rbxassetid://3014551673 : Studs (motif de la plaque du bandeau) (image déjà dans le DEV (BB_Rarest.Plaque.Studs), non republiée)
--   48d6dcc4 = rbxassetid://113386846132929 : Quilt (motif de CLAIM et de la croix) (Decal 75195276960665 -> Texture (lot 19))
--   63a95130 = rbxassetid://70682642272028 : Sunburst (soleil des boutons) (Boutons_valides.md : rbxassetid://70682642272028 (caché sur BUY))
--   6798aa54 = rbxassetid://105184095154255 : icône d'argent du solde (BalanceBox.CashIcon, UI_Upgrades) (Texture du Decal UI_Icon_Reward_Cash (Decal 122984746669099, lu par LoadAsset le 14/12) : 105184095154255 charge dans un ImageLabel ; l'ID du Decal ne charge pas)
--   799494ab = rbxassetid://86335180426773 : Rays (rayons) (Decal 138431340184143 -> Texture (lot 19))
--   8a4b0198 = rbxassetid://76202664011512 : icône d'onglet Free Gift (DEV Tabs.GiftTab.TabIcon ; ui013_cadeau_groupe.luau)
--
local DRY_RUN = true
-- Capture d'une vue (facultatif) : POSE = { Tab = "AbuseTab", Sections = { "AdminAbuseSection" } } ; nil = état par défaut de la maquette.
local POSE: { Tab: string, Sections: { string }? }? = nil

local SCREEN = "UI_RobuxShop_v2_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_Boutique"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui_boutique_v9.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui_boutique_v9.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["0d0cd0c7"] = "rbxassetid://139320447847280", -- Icon
	["214bdeef"] = "rbxassetid://113386846132929", -- Rectangle 3
	["2ad3da3d"] = "rbxassetid://106796926466727", -- Pattern
	["3416a49c"] = "rbxassetid://114903617420676", -- Icon, Icon_1283, Icon_2, Icon_2905, Icon_296, Icon_3, Icon_4444, Icon_4998, Icon_5287, Icon_5693, Icon_6812, Icon_6819, Icon_7730, Icon_9731, Img_1, Img_2, Img_3, Img_4, Img_5, Img_6, Img_7, Img_8, SectionIconL, SectionIconR, Watermark
	["3f94caf2"] = "rbxassetid://3014551673", -- Studs (caché dans la maquette)
	["48d6dcc4"] = "rbxassetid://113386846132929", -- Quilt
	["63a95130"] = "rbxassetid://70682642272028", -- Sunburst_spin
	["6798aa54"] = "rbxassetid://105184095154255", -- GainIcon, Icon, SectionIconL, SectionIconR, Tile
	["799494ab"] = "rbxassetid://86335180426773", -- Rays
	["8a4b0198"] = "rbxassetid://76202664011512", -- Tile, UI_Icon_Gift
}
local DECALS = {
	["06f5578c"] = "124764941785832", -- Icon
	["1b4dc353"] = "108759580715827", -- Icon, Watermark
	["23dedc7c"] = "134407781717595", -- Icon
	["29a8e70a"] = "104502296647772", -- Icon
	["2ccfefa4"] = "76523608193562", -- SectionIconL, SectionIconR
	["393d2642"] = "90582649498847", -- Icon, Icon_4372, Icon_4733, Icon_5894, Icon_7598, Icon_8807, Img_1, Img_2, Img_3, Img_4, Img_5, Img_6
	["3df6bae1"] = "80275044377726", -- Icon
	["4d0612d0"] = "138447566613585", -- Icon
	["5ae5b0b9"] = "91855466402809", -- Icon, Icon_2
	["5c177679"] = "92754294309668", -- Art, FallingCrown_1, FallingCrown_10, FallingCrown_11, FallingCrown_2, FallingCrown_3, FallingCrown_4, FallingCrown_5, FallingCrown_6, FallingCrown_7, FallingCrown_8, FallingCrown_9, Icon
	["646697a2"] = "106643733560158", -- Icon
	["765a8148"] = "76574730062937", -- Icon, Img_1
	["7a1521f2"] = "74490459272040", -- Rays
	["82864bba"] = "101183804893722", -- Icon
	["84eccef6"] = "79702667066595", -- Icon
	["8bc5a9c1"] = "84968074795531", -- Icon
	["a4a554c0"] = "137117006964629", -- Icon, Img_1, Watermark
	["b0ad0c67"] = "127734442788465", -- Icon, Watermark
	["c5d2367c"] = "83487470064443", -- Icon
	["c89e9f7c"] = "136512214531988", -- Icon
	["c8fd38a1"] = "116529120386446", -- Icon
	["caf49ce0"] = "106511127219265", -- Icon_lean_wiggle (caché dans la maquette)
	["d52b0264"] = "121419520356215", -- Icon
	["db9e951b"] = "73805733097526", -- Outline
	["e7a685e1"] = "106202979089875", -- Icon
	["etoile4"] = "82885490079718", -- Sparkle
	["f53d7292"] = "130114668670707", -- Icon, Img_1
	["f55de05d"] = "115441714226681", -- HeaderIcon
	["f9318308"] = "130075355146018", -- SectionIconL, SectionIconR, Tile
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
	{n="Root",c="Frame",a={F2R="c_root"},p={Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0.75,0,0.8,0),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=2.1641,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}},
		{c="UISizeConstraint",p={MaxSize=Vector2.new(1000,462.09)}},
		{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#1a1f2b")),ColorSequenceKeypoint.new(1,Color3.fromHex("#080a12"))}),Rotation=90}},
		{n="Window",c="Frame",a={F2R="c_win"},p={Position=UDim2.new(0.032027,0,0.048874,0),Size=UDim2.new(0.935947,0,0.938149,0),ZIndex=1},k={
			{n="HeaderBand",c="Frame",a={F2R="c_band"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.215588,0),ClipsDescendants=true,ZIndex=1},k={
				{n="Panel",c="Frame",a={F2R="BBpanel"},p={Position=UDim2.new(0.018989,0,0.139454,0),Size=UDim2.new(0.9621,0,55.699872,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.02121,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=0.00455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Pattern",c="Frame",a={F2R="B1168:4551",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.029589,0),ClipsDescendants=true,ZIndex=1},k={
						{n="Tile",c="ImageLabel",a={F2R="B1168:4552"},p={Position=UDim2.new(0.052376,0,0.480484,0),Size=UDim2.new(0.060607,0,0.354315,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=1,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
						{n="Tile",c="ImageLabel",a={F2R="B1168:4553"},p={Position=UDim2.new(0.226126,0,0.394768,0),Size=UDim2.new(0.060607,0,0.354315,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=2,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
						{n="Tile",c="ImageLabel",a={F2R="B1168:4554"},p={Position=UDim2.new(0.370556,0,0.480484,0),Size=UDim2.new(0.060607,0,0.354315,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=3,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
						{n="Tile",c="ImageLabel",a={F2R="B1168:4555"},p={Position=UDim2.new(0.54431,0,0.394768,0),Size=UDim2.new(0.060607,0,0.354315,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=4,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
						{n="Tile",c="ImageLabel",a={F2R="B1168:4556"},p={Position=UDim2.new(0.688741,0,0.480484,0),Size=UDim2.new(0.060607,0,0.354315,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=5,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
						{n="Tile",c="ImageLabel",a={F2R="B1168:4557"},p={Position=UDim2.new(0.862489,0,0.394768,0),Size=UDim2.new(0.060607,0,0.354315,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=6,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
						{n="Tile",c="ImageLabel",a={F2R="B1168:4558"},p={Position=UDim2.new(1.006919,0,0.480484,0),Size=UDim2.new(0.060607,0,0.354315,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=7,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}}
					}}
				}},
				{n="F2R_Shadow_Header",c="Frame",a={F2R=""},p={Position=UDim2.new(0.000039,0,0.059167,0),Size=UDim2.new(1,0,0.890503,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.1},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05737,0)}}
				}},
				{n="Header",c="Frame",a={F2R="1168:4721"},p={Position=UDim2.new(0.000039,0,0.000773,0),Size=UDim2.new(1,0,0.890503,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.05737,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#8df03e")),ColorSequenceKeypoint.new(1,Color3.fromHex("#46c41a"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.04099,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005101,0,0,0),Size=UDim2.new(0.989797,0,0.049187,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.65}},
					{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005101,0,0.942627,0),Size=UDim2.new(0.989797,0,0.057373,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.78}},
					{n="HeaderFill",c="Frame",a={F2R="1168:4722"},p={Position=UDim2.new(0,0,0.447097,0),Size=UDim2.new(0.9621,0,0.447097,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6ada2c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#46c41a"))}),Rotation=90}}
					}},
					{n="Studs",c="ImageLabel",a={F2R="1168:4723"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.9621,0,0.90164,0),Visible=false,ZIndex=4,Image=(IMG["3f94caf2"] or ""),ImageTransparency=0.6,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.049589,0,1.190154,0)}},
					{n="Gloss",c="Frame",a={F2R="1168:4724"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.9621,0,0.90164,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.0009,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.4401,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.51,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5299,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5599,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.7096,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.8294,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9991,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=2.54,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.0009,1),NumberSequenceKeypoint.new(0.4401,1),NumberSequenceKeypoint.new(0.51,0.78),NumberSequenceKeypoint.new(0.5299,1),NumberSequenceKeypoint.new(0.5599,0.82),NumberSequenceKeypoint.new(0.7096,1),NumberSequenceKeypoint.new(0.8294,0.86),NumberSequenceKeypoint.new(0.9991,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="HeaderLine",c="Frame",a={F2R="1168:4725"},p={Position=UDim2.new(0,0,0.856937,0),Size=UDim2.new(0.9621,0,0.044703,0),Visible=false,ZIndex=6,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0}}
				}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.361553,0,0.329226,0),Size=UDim2.new(0.286098,0,0.353529,0),ZIndex=4,Text="Exclusive Shop!",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=0.996},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0761,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="1168:4726"},p={Position=UDim2.new(0.361553,0,0.307331,0),Size=UDim2.new(0.286098,0,0.353529,0),ZIndex=5,Text="Exclusive Shop!",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=0.996},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e3e9f2"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0761,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="HeaderIcon",c="ImageLabel",a={F2R="1168:4727"},p={Position=UDim2.new(0.290129,0,0.11756,0),Size=UDim2.new(0.065597,0,0.65693,0),ClipsDescendants=true,ZIndex=6,Image=(IMG["f55de05d"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="CloseButton",c="TextButton",a={F2R="1168:4729"},p={Position=UDim2.new(0.902426,0,0.030568,0),Size=UDim2.new(0.083687,0,0.83809,0),ZIndex=7},k={
					{n="Lip",c="Frame",a={F2R="1168:4730"},p={Position=UDim2.new(0.18211,0,0.18211,0),Size=UDim2.new(0.635781,0,0.635781,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18751,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06483,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="1168:4731"},p={Position=UDim2.new(0.18211,0,0.18211,0),Size=UDim2.new(0.635781,0,0.556319,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17856,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="1168:4732"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.90602,0,1.03543,0)}},
						{n="Rim",c="Frame",a={F2R="1168:4733"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17856,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04019,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="1168:4734"},p={Position=UDim2.new(0.18211,0,0.18211,0),Size=UDim2.new(0.635781,0,0.635781,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18751,0)}}
					}},
					{n="LabelShadow",c="TextLabel",a={F2R="1168:4735"},p={Position=UDim2.new(0.301294,0,0.261586,0),Size=UDim2.new(0.397367,0,0.496705,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=32,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.208},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.00933,0),PaddingBottom=UDim.new(0.00933,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1396,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="XLabel",c="TextLabel",a={F2R="1168:4737"},p={Position=UDim2.new(0.301294,0,0.236484,0),Size=UDim2.new(0.397367,0,0.496705,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=32,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.208},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.00933,0),PaddingBottom=UDim.new(0.00933,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1396,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="List",c="ScrollingFrame",a={F2R="c_list"},p={Position=UDim2.new(0.01895,0,0.215586,0),Size=UDim2.new(0.9621,0,0.784414,0),ClipsDescendants=true,ZIndex=2,ScrollBarThickness=5,ScrollBarImageColor3=Color3.fromHex("#8a90a8"),CanvasSize=UDim2.new(0,0,11.82785,0),ScrollingDirection=Enum.ScrollingDirection.Y},k={
				{n="Content",c="Frame",a={F2R="c_content"},p={Position=UDim2.new(0,0,-0.015713,0),Size=UDim2.new(1,0,1.015251,0),ZIndex=1},k={
					{n="Panel",c="Frame",a={F2R="panel"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.996358,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.02121,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=0.00455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="Frame",a={F2R="1168:4551",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1.010839,0),ClipsDescendants=true,ZIndex=1},k={
							{n="Tile",c="ImageLabel",a={F2R="1168:4552"},p={Position=UDim2.new(0.052376,0,0.014116,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=1,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4553"},p={Position=UDim2.new(0.226126,0,0.011598,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=2,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4554"},p={Position=UDim2.new(0.370556,0,0.014116,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=3,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4555"},p={Position=UDim2.new(0.54431,0,0.011598,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=4,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4556"},p={Position=UDim2.new(0.688741,0,0.014116,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=5,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4557"},p={Position=UDim2.new(0.862489,0,0.011598,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=6,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4558"},p={Position=UDim2.new(1.006919,0,0.014116,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=7,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4559"},p={Position=UDim2.new(0.146582,0,0.038922,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=8,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4560"},p={Position=UDim2.new(0.291013,0,0.04144,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=9,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4561"},p={Position=UDim2.new(0.464767,0,0.038922,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=10,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4562"},p={Position=UDim2.new(0.609192,0,0.04144,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=11,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4563"},p={Position=UDim2.new(0.782946,0,0.038922,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=12,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4564"},p={Position=UDim2.new(0.927376,0,0.04144,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=13,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4565"},p={Position=UDim2.new(0.067038,0,0.066246,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=14,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4566"},p={Position=UDim2.new(0.211464,0,0.068764,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=15,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4567"},p={Position=UDim2.new(0.385218,0,0.066246,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=16,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4568"},p={Position=UDim2.new(0.529648,0,0.068764,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=17,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4569"},p={Position=UDim2.new(0.703403,0,0.066246,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=18,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4570"},p={Position=UDim2.new(0.847827,0,0.068764,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=19,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4571"},p={Position=UDim2.new(1.021582,0,0.066246,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=20,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4572"},p={Position=UDim2.new(0.131919,0,0.096088,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=21,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4573"},p={Position=UDim2.new(0.305675,0,0.09357,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=22,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4574"},p={Position=UDim2.new(0.450105,0,0.096088,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=23,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4575"},p={Position=UDim2.new(0.623854,0,0.09357,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=24,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4576"},p={Position=UDim2.new(0.768284,0,0.096088,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=25,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4577"},p={Position=UDim2.new(0.942038,0,0.09357,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=26,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4578"},p={Position=UDim2.new(0.052376,0,0.123412,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=27,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4579"},p={Position=UDim2.new(0.226126,0,0.120894,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=28,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4580"},p={Position=UDim2.new(0.370556,0,0.123412,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=29,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4581"},p={Position=UDim2.new(0.54431,0,0.120894,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=30,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4582"},p={Position=UDim2.new(0.688741,0,0.123412,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=31,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4583"},p={Position=UDim2.new(0.862489,0,0.120894,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=32,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4584"},p={Position=UDim2.new(1.006919,0,0.123412,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=33,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4585"},p={Position=UDim2.new(0.146582,0,0.148218,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=34,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4586"},p={Position=UDim2.new(0.291013,0,0.150736,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=35,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4587"},p={Position=UDim2.new(0.464767,0,0.148218,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=36,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4588"},p={Position=UDim2.new(0.609192,0,0.150736,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=37,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4589"},p={Position=UDim2.new(0.782946,0,0.148218,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=38,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4590"},p={Position=UDim2.new(0.927376,0,0.150736,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=39,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4591"},p={Position=UDim2.new(0.067038,0,0.175542,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=40,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4592"},p={Position=UDim2.new(0.211464,0,0.178061,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=41,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4593"},p={Position=UDim2.new(0.385218,0,0.175542,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=42,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4594"},p={Position=UDim2.new(0.529648,0,0.178061,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=43,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4595"},p={Position=UDim2.new(0.703403,0,0.175542,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=44,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4596"},p={Position=UDim2.new(0.847827,0,0.178061,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=45,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4597"},p={Position=UDim2.new(1.021582,0,0.175542,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=46,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4598"},p={Position=UDim2.new(0.131919,0,0.205385,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=47,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4599"},p={Position=UDim2.new(0.305675,0,0.202866,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=48,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4600"},p={Position=UDim2.new(0.450105,0,0.205385,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=49,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4601"},p={Position=UDim2.new(0.623854,0,0.202866,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=50,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4602"},p={Position=UDim2.new(0.768284,0,0.205385,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=51,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4603"},p={Position=UDim2.new(0.942038,0,0.202866,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=52,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4604"},p={Position=UDim2.new(0.052376,0,0.232709,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=53,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4605"},p={Position=UDim2.new(0.226126,0,0.23019,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=54,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4606"},p={Position=UDim2.new(0.370556,0,0.232709,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=55,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4607"},p={Position=UDim2.new(0.54431,0,0.23019,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=56,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4608"},p={Position=UDim2.new(0.688741,0,0.232709,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=57,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4609"},p={Position=UDim2.new(0.862489,0,0.23019,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=58,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4610"},p={Position=UDim2.new(1.006919,0,0.232709,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=59,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4611"},p={Position=UDim2.new(0.146582,0,0.257515,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=60,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4612"},p={Position=UDim2.new(0.291013,0,0.260033,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=61,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4613"},p={Position=UDim2.new(0.464767,0,0.257515,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=62,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4614"},p={Position=UDim2.new(0.609192,0,0.260033,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=63,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4615"},p={Position=UDim2.new(0.782946,0,0.257515,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=64,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4616"},p={Position=UDim2.new(0.927376,0,0.260033,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=65,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4617"},p={Position=UDim2.new(0.067038,0,0.284839,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=66,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4618"},p={Position=UDim2.new(0.211464,0,0.287357,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=67,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4619"},p={Position=UDim2.new(0.385218,0,0.284839,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=68,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4620"},p={Position=UDim2.new(0.529648,0,0.287357,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=69,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4621"},p={Position=UDim2.new(0.703403,0,0.284839,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=70,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4622"},p={Position=UDim2.new(0.847827,0,0.287357,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=71,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4623"},p={Position=UDim2.new(1.021582,0,0.284839,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=72,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4624"},p={Position=UDim2.new(0.131919,0,0.314681,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=73,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4625"},p={Position=UDim2.new(0.305675,0,0.312163,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=74,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4626"},p={Position=UDim2.new(0.450105,0,0.314681,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=75,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4627"},p={Position=UDim2.new(0.623854,0,0.312163,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=76,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4628"},p={Position=UDim2.new(0.768284,0,0.314681,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=77,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4629"},p={Position=UDim2.new(0.942038,0,0.312163,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=78,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4630"},p={Position=UDim2.new(0.052376,0,0.342005,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=79,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4631"},p={Position=UDim2.new(0.226126,0,0.339487,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=80,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4632"},p={Position=UDim2.new(0.370556,0,0.342005,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=81,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4633"},p={Position=UDim2.new(0.54431,0,0.339487,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=82,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4634"},p={Position=UDim2.new(0.688741,0,0.342005,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=83,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4635"},p={Position=UDim2.new(0.862489,0,0.339487,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=84,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4636"},p={Position=UDim2.new(1.006919,0,0.342005,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=85,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4637"},p={Position=UDim2.new(0.146582,0,0.366811,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=86,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4638"},p={Position=UDim2.new(0.291013,0,0.369329,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=87,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4639"},p={Position=UDim2.new(0.464767,0,0.366811,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=88,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4640"},p={Position=UDim2.new(0.609192,0,0.369329,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=89,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4641"},p={Position=UDim2.new(0.782946,0,0.366811,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=90,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4642"},p={Position=UDim2.new(0.927376,0,0.369329,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=91,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4643"},p={Position=UDim2.new(0.067038,0,0.394135,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=92,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4644"},p={Position=UDim2.new(0.211464,0,0.396653,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=93,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4645"},p={Position=UDim2.new(0.385218,0,0.394135,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=94,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4646"},p={Position=UDim2.new(0.529648,0,0.396653,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=95,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4647"},p={Position=UDim2.new(0.703403,0,0.394135,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=96,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4648"},p={Position=UDim2.new(0.847827,0,0.396653,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=97,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4649"},p={Position=UDim2.new(1.021582,0,0.394135,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=98,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4650"},p={Position=UDim2.new(0.131919,0,0.423977,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=99,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4651"},p={Position=UDim2.new(0.305675,0,0.421459,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=100,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4652"},p={Position=UDim2.new(0.450105,0,0.423977,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=101,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4653"},p={Position=UDim2.new(0.623854,0,0.421459,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=102,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4654"},p={Position=UDim2.new(0.768284,0,0.423977,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=103,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4655"},p={Position=UDim2.new(0.942038,0,0.421459,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=104,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4656"},p={Position=UDim2.new(0.052376,0,0.451301,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=105,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4657"},p={Position=UDim2.new(0.226126,0,0.448783,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=106,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4658"},p={Position=UDim2.new(0.370556,0,0.451301,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=107,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4659"},p={Position=UDim2.new(0.54431,0,0.448783,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=108,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4660"},p={Position=UDim2.new(0.688741,0,0.451301,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=109,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4661"},p={Position=UDim2.new(0.862489,0,0.448783,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=110,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4662"},p={Position=UDim2.new(1.006919,0,0.451301,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=111,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4663"},p={Position=UDim2.new(0.146582,0,0.476107,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=112,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4664"},p={Position=UDim2.new(0.291013,0,0.478626,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=113,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4665"},p={Position=UDim2.new(0.464767,0,0.476107,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=114,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4666"},p={Position=UDim2.new(0.609192,0,0.478626,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=115,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4667"},p={Position=UDim2.new(0.782946,0,0.476107,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=116,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4668"},p={Position=UDim2.new(0.927376,0,0.478626,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=117,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4669"},p={Position=UDim2.new(0.052376,0,0.615246,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=118,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4670"},p={Position=UDim2.new(0.226126,0,0.612728,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=119,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4671"},p={Position=UDim2.new(0.370556,0,0.615246,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=120,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4672"},p={Position=UDim2.new(0.54431,0,0.612728,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=121,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4673"},p={Position=UDim2.new(0.688741,0,0.615246,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=122,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4674"},p={Position=UDim2.new(0.862489,0,0.612728,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=123,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4675"},p={Position=UDim2.new(1.006919,0,0.615246,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=124,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4676"},p={Position=UDim2.new(0.146582,0,0.640052,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=125,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4677"},p={Position=UDim2.new(0.291013,0,0.64257,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=126,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4678"},p={Position=UDim2.new(0.464767,0,0.640052,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=127,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4679"},p={Position=UDim2.new(0.609192,0,0.64257,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=128,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4680"},p={Position=UDim2.new(0.782946,0,0.640052,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=129,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4681"},p={Position=UDim2.new(0.927376,0,0.64257,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=130,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4682"},p={Position=UDim2.new(0.052376,0,0.669894,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=131,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4683"},p={Position=UDim2.new(0.226126,0,0.667376,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=132,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4684"},p={Position=UDim2.new(0.370556,0,0.669894,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=133,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4685"},p={Position=UDim2.new(0.54431,0,0.667376,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=134,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4686"},p={Position=UDim2.new(0.688741,0,0.669894,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=135,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4687"},p={Position=UDim2.new(0.862489,0,0.667376,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=136,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4688"},p={Position=UDim2.new(1.006919,0,0.669894,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=137,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4689"},p={Position=UDim2.new(0.146582,0,0.6947,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=138,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4690"},p={Position=UDim2.new(0.291013,0,0.697218,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=139,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4691"},p={Position=UDim2.new(0.464767,0,0.6947,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=140,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4692"},p={Position=UDim2.new(0.609192,0,0.697218,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=141,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4693"},p={Position=UDim2.new(0.782946,0,0.6947,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=142,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4694"},p={Position=UDim2.new(0.927376,0,0.697218,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=143,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4695"},p={Position=UDim2.new(0.052376,0,0.724542,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=144,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4696"},p={Position=UDim2.new(0.226126,0,0.722024,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=145,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4697"},p={Position=UDim2.new(0.370556,0,0.724542,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=146,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4698"},p={Position=UDim2.new(0.54431,0,0.722024,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=147,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4699"},p={Position=UDim2.new(0.688741,0,0.724542,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=148,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4700"},p={Position=UDim2.new(0.862489,0,0.722024,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=149,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4701"},p={Position=UDim2.new(1.006919,0,0.724542,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=150,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4702"},p={Position=UDim2.new(0.146582,0,0.749348,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=151,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4703"},p={Position=UDim2.new(0.291013,0,0.751866,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=152,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4704"},p={Position=UDim2.new(0.464767,0,0.749348,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=153,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4705"},p={Position=UDim2.new(0.609192,0,0.751866,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=154,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4706"},p={Position=UDim2.new(0.782946,0,0.749348,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=155,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4707"},p={Position=UDim2.new(0.927376,0,0.751866,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=156,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4708"},p={Position=UDim2.new(0.052376,0,0.779191,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=157,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4709"},p={Position=UDim2.new(0.226126,0,0.776672,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=158,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4710"},p={Position=UDim2.new(0.370556,0,0.779191,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=159,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4711"},p={Position=UDim2.new(0.54431,0,0.776672,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=160,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4712"},p={Position=UDim2.new(0.688741,0,0.779191,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=161,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4713"},p={Position=UDim2.new(0.862489,0,0.776672,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=162,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4714"},p={Position=UDim2.new(1.006919,0,0.779191,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=163,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4715"},p={Position=UDim2.new(0.146582,0,0.803996,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=164,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4716"},p={Position=UDim2.new(0.291013,0,0.806515,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=165,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4717"},p={Position=UDim2.new(0.464767,0,0.803996,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=166,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4718"},p={Position=UDim2.new(0.609192,0,0.806515,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=167,Image=(IMG["f9318308"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4719"},p={Position=UDim2.new(0.782946,0,0.803996,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=168,Image=(IMG["8a4b0198"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}},
							{n="Tile",c="ImageLabel",a={F2R="1168:4720"},p={Position=UDim2.new(0.927376,0,0.806515,0),Size=UDim2.new(0.060607,0,0.010409,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=14,ZIndex=169,Image=(IMG["6798aa54"] or ""),ImageTransparency=0.95,ScaleType=Enum.ScaleType.Fit}}
						}}
					}},
					{n="F2R_Shadow_Crate",c="Frame",a={F2R=""},p={Position=UDim2.new(0.030303,0,0.020442,0),Size=UDim2.new(0.939474,0,0.060986,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.02579,0)}}
					}},
					{n="Crate",c="Frame",a={F2R="1168:5552"},p={Position=UDim2.new(0.030303,0,0.019656,0),Size=UDim2.new(0.939474,0,0.060986,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.02579,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c76bff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#8a3cf0")),ColorSequenceKeypoint.new(1,Color3.fromHex("#4b1c9e"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.0086,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1168:5553",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023193,0,0.061804,0)}},
						{n="Sparkles",c="Frame",a={F2R="1168:5554"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{n="Sparkle",c="ImageLabel",a={F2R="1168:5555"},p={Position=UDim2.new(0.26191,0,0.154368,0),Size=UDim2.new(0.011291,0,0.030088,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
							{n="Sparkle",c="ImageLabel",a={F2R="1168:5556"},p={Position=UDim2.new(0.489332,0,0.194343,0),Size=UDim2.new(0.012018,0,0.032025,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
							{n="Sparkle",c="ImageLabel",a={F2R="1168:5557"},p={Position=UDim2.new(0.273235,0,0.220624,0),Size=UDim2.new(0.019636,0,0.052324,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
							{n="Sparkle",c="ImageLabel",a={F2R="1168:5558"},p={Position=UDim2.new(0.136303,0,0.320186,0),Size=UDim2.new(0.015832,0,0.042188,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
							{n="Sparkle",c="ImageLabel",a={F2R="1168:5559"},p={Position=UDim2.new(0.225272,0,0.268407,0),Size=UDim2.new(0.013557,0,0.036127,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
							{n="Sparkle",c="ImageLabel",a={F2R="1168:5560"},p={Position=UDim2.new(0.226563,0,0.060722,0),Size=UDim2.new(0.024622,0,0.065611,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rays",c="ImageLabel",a={F2R="1168:5561",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.026611,0,0.186606,0),Size=UDim2.new(0.229692,0,0.612068,0),ZIndex=3,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
						{n="Icon",c="ImageLabel",a={F2R="1168:5562"},p={Position=UDim2.new(0.014006,0,0.313498,0),Size=UDim2.new(0.140056,0,0.380676,0),ZIndex=4,Image=(IMG["e7a685e1"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="NewBadge",c="Frame",a={F2R="1168:5563"},p={Position=UDim2.new(0.081858,0,0.090265,0),Size=UDim2.new(0.120958,0,0.120331,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-6,ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.21429,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6b6b")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ff3b5c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c81e3c"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05356,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="F2R_Shadow_NewLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.166667,0,0.196421,0),Size=UDim2.new(0.729471,0,0.682193,0),ZIndex=1,Text="NEW!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0968,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="NewLabel",c="TextLabel",a={F2R="1168:5564"},p={Position=UDim2.new(0.166667,0,0.142857,0),Size=UDim2.new(0.729471,0,0.682193,0),ZIndex=2,Text="NEW!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=22,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0968,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}},
						{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.354807,0,0.021374,0),Size=UDim2.new(0.406162,0,0.134682,0),ZIndex=6,Text="EXCLUSIVE CRATE",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=36,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.002},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0592,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ItemName",c="TextLabel",a={F2R="1168:5565"},p={Position=UDim2.new(0.354807,0,0.014928,0),Size=UDim2.new(0.406162,0,0.134682,0),ZIndex=7,Text="EXCLUSIVE CRATE",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=36,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.002},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff6b0")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffc21a"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0592,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_Subtitle",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.400282,0,0.15573,0),Size=UDim2.new(0.306723,0,0.07172,0),ZIndex=8,Text="EXCLUSIVE ITEMS ONLY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1121,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Subtitle",c="TextLabel",a={F2R="1168:5566"},p={Position=UDim2.new(0.400282,0,0.149285,0),Size=UDim2.new(0.306723,0,0.07172,0),ZIndex=9,Text="EXCLUSIVE ITEMS ONLY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1121,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Odds",c="Frame",a={F2R="1168:5567"},p={Position=UDim2.new(0.165266,0,0.261248,0),Size=UDim2.new(0.823529,0,0.448113,0),ZIndex=10},k={
							{n="Odd_1",c="Frame",a={F2R="1168:5568"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.112245,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#140f29"),BackgroundTransparency=0.28},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.08548,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#a855f7"),Thickness=0.02442,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5569"},p={Position=UDim2.new(0.030303,0,0.212666,0),Size=UDim2.new(0.939394,0,0.516369,0),ZIndex=1,Image=(IMG["06f5578c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Chance",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.060606,0,-0.061342,0),Size=UDim2.new(0.878788,0,0.142821,0),ZIndex=2,Text="30%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.199},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0932,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Chance",c="TextLabel",a={F2R="1168:5570"},p={Position=UDim2.new(0.060606,0,-0.071411,0),Size=UDim2.new(0.878788,0,0.142821,0),ZIndex=3,Text="30%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.199},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0932,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Rarity",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.060606,0,0.835424,0),Size=UDim2.new(0.878788,0,0.142821,0),ZIndex=4,Text="EPIC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.223},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.105,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rarity",c="TextLabel",a={F2R="1168:5571"},p={Position=UDim2.new(0.060606,0,0.825038,0),Size=UDim2.new(0.878788,0,0.142821,0),ZIndex=5,Text="EPIC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#a855f7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.223},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.105,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="Odd_2",c="Frame",a={F2R="1168:5572"},p={Position=UDim2.new(0.119048,0,0,0),Size=UDim2.new(0.112245,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#140f29"),BackgroundTransparency=0.28},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.09282,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#a855f7"),Thickness=0.02652,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5573"},p={Position=UDim2.new(0.030303,0,0.212666,0),Size=UDim2.new(0.939394,0,0.516369,0),ZIndex=1,Image=(IMG["c8fd38a1"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Chance",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.060606,0,-0.060475,0),Size=UDim2.new(0.878788,0,0.142821,0),ZIndex=2,Text="30%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.199},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1012,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Chance",c="TextLabel",a={F2R="1168:5574"},p={Position=UDim2.new(0.060606,0,-0.071411,0),Size=UDim2.new(0.878788,0,0.142821,0),ZIndex=3,Text="30%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.199},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1012,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Rarity",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.060606,0,0.836315,0),Size=UDim2.new(0.878788,0,0.142821,0),ZIndex=4,Text="EPIC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.223},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.114,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rarity",c="TextLabel",a={F2R="1168:5575"},p={Position=UDim2.new(0.060606,0,0.825038,0),Size=UDim2.new(0.878788,0,0.142821,0),ZIndex=5,Text="EPIC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#a855f7"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.223},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.114,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="Odd_3",c="Frame",a={F2R="1168:5576"},p={Position=UDim2.new(0.238095,0,0,0),Size=UDim2.new(0.163265,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#140f29"),BackgroundTransparency=0.28},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06885,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffc21a"),Thickness=0.01967,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5577"},p={Position=UDim2.new(0.020833,0,0.087738,0),Size=UDim2.new(0.958333,0,0.766225,0),ZIndex=1,Image=(IMG["29a8e70a"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Chance",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.041667,0,-0.059618,0),Size=UDim2.new(0.916667,0,0.142821,0),ZIndex=2,Text="25%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.199},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1092,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Chance",c="TextLabel",a={F2R="1168:5578"},p={Position=UDim2.new(0.041667,0,-0.071411,0),Size=UDim2.new(0.916667,0,0.142821,0),ZIndex=3,Text="25%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.199},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1092,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Rarity",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.041667,0,0.837847,0),Size=UDim2.new(0.916667,0,0.142821,0),ZIndex=4,Text="LEGENDARY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.223},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1281,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rarity",c="TextLabel",a={F2R="1168:5579"},p={Position=UDim2.new(0.041667,0,0.825038,0),Size=UDim2.new(0.916667,0,0.142821,0),ZIndex=5,Text="LEGENDARY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffc21a"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.223},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1281,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="Odd_4",c="Frame",a={F2R="1168:5580"},p={Position=UDim2.new(0.408163,0,0,0),Size=UDim2.new(0.176871,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#140f29"),BackgroundTransparency=0.28},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.0682,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ff3b5c"),Thickness=0.01949,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5581"},p={Position=UDim2.new(0.052552,0,0.083285,0),Size=UDim2.new(0.894896,0,0.77513,0),ZIndex=1,Image=(IMG["82864bba"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Chance",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.038462,0,-0.058751,0),Size=UDim2.new(0.923077,0,0.142821,0),ZIndex=2,Text="10%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.199},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1172,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Chance",c="TextLabel",a={F2R="1168:5582"},p={Position=UDim2.new(0.038462,0,-0.071411,0),Size=UDim2.new(0.923077,0,0.142821,0),ZIndex=3,Text="10%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.199},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1172,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Rarity",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.038462,0,0.83878,0),Size=UDim2.new(0.923077,0,0.142821,0),ZIndex=4,Text="MYTHIC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.223},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rarity",c="TextLabel",a={F2R="1168:5583"},p={Position=UDim2.new(0.038462,0,0.825038,0),Size=UDim2.new(0.923077,0,0.142821,0),ZIndex=5,Text="MYTHIC",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ff3b5c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.223},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="Odd_5",c="Frame",a={F2R="1168:5584"},p={Position=UDim2.new(0.591837,0,0,0),Size=UDim2.new(0.190476,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#140f29"),BackgroundTransparency=0.28},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06765,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01933,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff3b3b")),ColorSequenceKeypoint.new(0.25,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#3be15a")),ColorSequenceKeypoint.new(0.75,Color3.fromHex("#2f9bff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a855f7"))}),Rotation=0}}}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5585"},p={Position=UDim2.new(0.084512,0,0.083285,0),Size=UDim2.new(0.830975,0,0.77513,0),ZIndex=1,Image=(IMG["84eccef6"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Chance",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035714,0,-0.057885,0),Size=UDim2.new(0.928571,0,0.142821,0),ZIndex=2,Text="4%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.199},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1251,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Chance",c="TextLabel",a={F2R="1168:5586"},p={Position=UDim2.new(0.035714,0,-0.071411,0),Size=UDim2.new(0.928571,0,0.142821,0),ZIndex=3,Text="4%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.199},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1251,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Rarity",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.035714,0,0.839721,0),Size=UDim2.new(0.928571,0,0.142821,0),ZIndex=4,Text="SECRET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.223},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1469,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rarity",c="TextLabel",a={F2R="1168:5587"},p={Position=UDim2.new(0.035714,0,0.825038,0),Size=UDim2.new(0.928571,0,0.142821,0),ZIndex=5,Text="SECRET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.223},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff3b3b")),ColorSequenceKeypoint.new(0.25,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#3be15a")),ColorSequenceKeypoint.new(0.75,Color3.fromHex("#2f9bff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a855f7"))}),Rotation=0}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1469,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="F2R_Shadow_Odd_6",c="Frame",a={F2R=""},p={Position=UDim2.new(0.787156,0,-0.009594,0),Size=UDim2.new(0.214803,0,1.019189,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#ffe9a8"),BackgroundTransparency=0.25},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06714,0)}}
							}},
							{n="Odd_6",c="Frame",a={F2R="1168:5588"},p={Position=UDim2.new(0.789116,0,0,0),Size=UDim2.new(0.210884,0,1,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06714,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5b34d6")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a1a6e")),ColorSequenceKeypoint.new(1,Color3.fromHex("#140f29"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffe9a8"),Thickness=0.01918,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5589",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(0.023915,0,0.008329,0),Size=UDim2.new(0.952171,0,0.983343,0),ZIndex=1,Image=(IMG["799494ab"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5590"},p={Position=UDim2.new(0.124721,0,0.083285,0),Size=UDim2.new(0.750558,0,0.77513,0),ZIndex=2,Image=(IMG["d52b0264"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Chance",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.032258,0,-0.057027,0),Size=UDim2.new(0.935484,0,0.142821,0),ZIndex=3,Text="1%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.199},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1331,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Chance",c="TextLabel",a={F2R="1168:5591"},p={Position=UDim2.new(0.032258,0,-0.071411,0),Size=UDim2.new(0.935484,0,0.142821,0),ZIndex=4,Text="1%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.199},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff1a8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffc21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1331,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Rarity",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.032258,0,0.839871,0),Size=UDim2.new(0.935484,0,0.142821,0),ZIndex=5,Text="DIVINE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.223},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.15,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Rarity",c="TextLabel",a={F2R="1168:5592"},p={Position=UDim2.new(0.032258,0,0.825038,0),Size=UDim2.new(0.935484,0,0.142821,0),ZIndex=6,Text="DIVINE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffe9a8"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.223},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.15,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5593"},p={Position=UDim2.new(0.178981,0,0.070304,0),Size=UDim2.new(0.07429,0,0.076722,0),ZIndex=7,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5594"},p={Position=UDim2.new(0.664396,0,0.039887,0),Size=UDim2.new(0.092863,0,0.095903,0),ZIndex=8,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5595"},p={Position=UDim2.new(0.19068,0,0.574612,0),Size=UDim2.new(0.065008,0,0.067136,0),ZIndex=9,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5596"},p={Position=UDim2.new(0.685884,0,0.454459,0),Size=UDim2.new(0.083581,0,0.086317,0),ZIndex=10,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5597"},p={Position=UDim2.new(0.613291,0,0.262252,0),Size=UDim2.new(0.055718,0,0.057542,0),ZIndex=11,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
							}}
						}},
						{n="ChancesButton",c="TextButton",a={F2R="1168:5669"},p={Position=UDim2.new(0.87395,0,0.033589,0),Size=UDim2.new(0.106443,0,0.119428,0),ZIndex=11},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.15625,0)}},
							{n="Rectangle 1",c="Frame",a={F2R="1168:5670"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15625,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0385,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="1168:5671"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.90625,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.17241,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04248,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="1168:5672"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.90625,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.313158,0,0.82069,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.17241,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="1168:5673"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(3.815513,0,2.499812,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="1168:5675"},p={Position=UDim2.new(-0.386207,0,-1.037503,0),Size=UDim2.new(1.206894,0,3.225004,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0,0,0.234375,0),Size=UDim2.new(1,0,0.59966,0),ZIndex=5,Text="ODDS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0781,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Label",c="TextLabel",a={F2R="1168:5676"},p={Position=UDim2.new(0,0,0.140625,0),Size=UDim2.new(1,0,0.59966,0),ZIndex=6,Text="ODDS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0781,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1168:5677"},p={Position=UDim2.new(0,0,-0.25,0),Size=UDim2.new(1.420947,0,2.999781,0),Visible=false,ZIndex=7,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="BuyRow",c="Frame",a={F2R="Crate_BuyRow"},p={Position=UDim2.new(0.326331,0,0.739218,0),Size=UDim2.new(0.668067,0,0.189872,0),ZIndex=12},k={
							{n="BuyButton1",c="Frame",a={F2R="1168:5599"},p={Position=UDim2.new(0.287782,0,-0.159535,0),Size=UDim2.new(0.213646,0,1.299414,0),ZIndex=1},k={
								{n="Lip",c="Frame",a={F2R="1168:5600"},p={Position=UDim2.new(0,0,0.122775,0),Size=UDim2.new(1,0,0.754451,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Face",c="Frame",a={F2R="1168:5601"},p={Position=UDim2.new(0,0,0.122775,0),Size=UDim2.new(1,0,0.660143,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
									{n="Quilt",c="ImageLabel",a={F2R="1168:5602"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.519972,0,1.214239,0)}},
									{n="Rim",c="Frame",a={F2R="1168:5603"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}}
								}},
								{n="Shade",c="Frame",a={F2R="1168:5604"},p={Position=UDim2.new(0,0,0.122775,0),Size=UDim2.new(1,0,0.754451,0),ZIndex=3},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
								}},
								{n="Content",c="Frame",a={F2R="1168:5605"},p={Position=UDim2.new(0,0,0.269472,0),Size=UDim2.new(1,0,0.47154,0),ZIndex=4},k={
									{n="RobuxIcon",c="Frame",a={F2R="1168:5606"},p={Position=UDim2.new(0.13983,0,-0.15933,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
										{n="Outline",c="ImageLabel",a={F2R="1168:5607"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5608"},p={Position=UDim2.new(0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5609"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5610"},p={Position=UDim2.new(-0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5611"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5612"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5613"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5614"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5615"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Icon",c="ImageLabel",a={F2R="1168:5616"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}},
									{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.406781,0,-0.333883,0),Size=UDim2.new(0.500445,0,1.294925,0),ZIndex=2,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=40,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.23},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0399,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Price",c="TextLabel",a={F2R="1168:5618"},p={Position=UDim2.new(0.406781,0,-0.375434,0),Size=UDim2.new(0.500445,0,1.294925,0),ZIndex=3,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=40,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.23},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0399,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="F2R_Shadow_Count",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0,0,0.83513,0),Size=UDim2.new(1,0,0.22012,0),ZIndex=5,Text="Buy x1",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.183},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1363,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Count",c="TextLabel",a={F2R="1168:5598_count"},p={Position=UDim2.new(0,0,0.812924,0),Size=UDim2.new(1,0,0.22012,0),ZIndex=6,Text="Buy x1",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.183},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1363,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="BuyButton2",c="Frame",a={F2R="1168:5624"},p={Position=UDim2.new(0.532875,0,-0.159535,0),Size=UDim2.new(0.213646,0,1.299414,0),ZIndex=2},k={
								{n="Lip",c="Frame",a={F2R="1168:5625"},p={Position=UDim2.new(0,0,0.122775,0),Size=UDim2.new(1,0,0.754451,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Face",c="Frame",a={F2R="1168:5626"},p={Position=UDim2.new(0,0,0.122775,0),Size=UDim2.new(1,0,0.660143,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
									{n="Quilt",c="ImageLabel",a={F2R="1168:5627"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.519972,0,1.214239,0)}},
									{n="Rim",c="Frame",a={F2R="1168:5628"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}}
								}},
								{n="Shade",c="Frame",a={F2R="1168:5629"},p={Position=UDim2.new(0,0,0.122775,0),Size=UDim2.new(1,0,0.754451,0),ZIndex=3},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
								}},
								{n="Content",c="Frame",a={F2R="1168:5630"},p={Position=UDim2.new(0,0,0.269472,0),Size=UDim2.new(1,0,0.47154,0),ZIndex=4},k={
									{n="RobuxIcon",c="Frame",a={F2R="1168:5631"},p={Position=UDim2.new(0.025412,0,-0.15933,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
										{n="Outline",c="ImageLabel",a={F2R="1168:5632"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5633"},p={Position=UDim2.new(0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5634"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5635"},p={Position=UDim2.new(-0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5636"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5637"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5638"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5639"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5640"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Icon",c="ImageLabel",a={F2R="1168:5641"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}},
									{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.29237,0,-0.333883,0),Size=UDim2.new(0.728589,0,1.294925,0),ZIndex=2,Text="249",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=40,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.23},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0399,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Price",c="TextLabel",a={F2R="1168:5643"},p={Position=UDim2.new(0.29237,0,-0.375434,0),Size=UDim2.new(0.728589,0,1.294925,0),ZIndex=3,Text="249",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=40,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.23},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0399,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="F2R_Shadow_Count",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0,0,0.83513,0),Size=UDim2.new(1,0,0.22012,0),ZIndex=5,Text="Buy x3",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.183},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1363,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Count",c="TextLabel",a={F2R="1168:5619_count"},p={Position=UDim2.new(0,0,0.812924,0),Size=UDim2.new(1,0,0.22012,0),ZIndex=6,Text="Buy x3",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.183},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1363,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="BuyButton3",c="Frame",a={F2R="1168:5649"},p={Position=UDim2.new(0.777968,0,-0.159535,0),Size=UDim2.new(0.213646,0,1.299414,0),ZIndex=3},k={
								{n="Lip",c="Frame",a={F2R="1168:5650"},p={Position=UDim2.new(0,0,0.122775,0),Size=UDim2.new(1,0,0.754451,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Face",c="Frame",a={F2R="1168:5651"},p={Position=UDim2.new(0,0,0.122775,0),Size=UDim2.new(1,0,0.660143,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
									{n="Quilt",c="ImageLabel",a={F2R="1168:5652"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.519972,0,1.214239,0)}},
									{n="Rim",c="Frame",a={F2R="1168:5653"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}}
								}},
								{n="Shade",c="Frame",a={F2R="1168:5654"},p={Position=UDim2.new(0,0,0.122775,0),Size=UDim2.new(1,0,0.754451,0),ZIndex=3},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
								}},
								{n="Content",c="Frame",a={F2R="1168:5655"},p={Position=UDim2.new(0,0,0.269472,0),Size=UDim2.new(1,0,0.47154,0),ZIndex=4},k={
									{n="RobuxIcon",c="Frame",a={F2R="1168:5656"},p={Position=UDim2.new(0.029666,0,-0.15933,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
										{n="Outline",c="ImageLabel",a={F2R="1168:5657"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5658"},p={Position=UDim2.new(0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5659"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5660"},p={Position=UDim2.new(-0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5661"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5662"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5663"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5664"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5665"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Icon",c="ImageLabel",a={F2R="1168:5666"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}},
									{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.296624,0,-0.333883,0),Size=UDim2.new(0.72123,0,1.294925,0),ZIndex=2,Text="799",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=40,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.23},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0399,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Price",c="TextLabel",a={F2R="1168:5668"},p={Position=UDim2.new(0.296624,0,-0.375434,0),Size=UDim2.new(0.72123,0,1.294925,0),ZIndex=3,Text="799",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=40,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.23},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0399,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}},
								{n="F2R_Shadow_Count",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0,0,0.83513,0),Size=UDim2.new(1,0,0.22012,0),ZIndex=5,Text="Buy x10",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.183},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.139,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Count",c="TextLabel",a={F2R="1168:5644_count"},p={Position=UDim2.new(0,0,0.812924,0),Size=UDim2.new(1,0,0.22012,0),ZIndex=6,Text="Buy x10",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.183},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.139,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}}
					}},
					{n="F2R_Shadow_Featured",c="Frame",a={F2R=""},p={Position=UDim2.new(0.030303,0,0.085361,0),Size=UDim2.new(0.939393,0,0.035383,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.04444,0)}}
					}},
					{n="Featured",c="Frame",a={F2R="1168:5678"},p={Position=UDim2.new(0.030303,0,0.084575,0),Size=UDim2.new(0.939393,0,0.035383,0),ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.04444,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffc15a")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ff8a1a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c9500a"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01481,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="1168:5679",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.106526,0)}},
						{n="Sparkles",c="Frame",a={F2R="1168:5680"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{n="Sparkle",c="ImageLabel",a={F2R="1168:5681"},p={Position=UDim2.new(0.261933,0,0.266071,0),Size=UDim2.new(0.011292,0,0.051861,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
							{n="Sparkle",c="ImageLabel",a={F2R="1168:5682"},p={Position=UDim2.new(0.489374,0,0.334972,0),Size=UDim2.new(0.012019,0,0.055199,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
							{n="Sparkle",c="ImageLabel",a={F2R="1168:5683"},p={Position=UDim2.new(0.273259,0,0.380271,0),Size=UDim2.new(0.019638,0,0.090187,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
							{n="Sparkle",c="ImageLabel",a={F2R="1168:5684"},p={Position=UDim2.new(0.136314,0,0.551877,0),Size=UDim2.new(0.015833,0,0.072716,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
							{n="Sparkle",c="ImageLabel",a={F2R="1168:5685"},p={Position=UDim2.new(0.225291,0,0.462629,0),Size=UDim2.new(0.013559,0,0.062269,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
							{n="Sparkle",c="ImageLabel",a={F2R="1168:5686"},p={Position=UDim2.new(0.226582,0,0.104661,0),Size=UDim2.new(0.024624,0,0.113087,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="Rays",c="ImageLabel",a={F2R="1168:5687",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.032259,0,-0.277778,0),Size=UDim2.new(0.33871,0,1.55555,0),ZIndex=3,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
						{n="Icon",c="ImageLabel",a={F2R="1168:5688"},p={Position=UDim2.new(-0.019352,0,0.074073,0),Size=UDim2.new(0.241935,0,0.859258,0),ZIndex=4,Image=(IMG["8bc5a9c1"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.290323,0,0.062964,0),Size=UDim2.new(0.301146,0,0.200484,0),ZIndex=5,Text="STARTER PACK",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=31,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.005},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ItemName",c="TextLabel",a={F2R="1168:5689"},p={Position=UDim2.new(0.290323,0,0.051854,0),Size=UDim2.new(0.301146,0,0.200484,0),ZIndex=6,Text="STARTER PACK",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=31,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.005},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_Subtitle",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.266342,0,0.275044,0),Size=UDim2.new(0.413201,0,0.123438,0),ZIndex=7,Text="ONLY DURING YOUR FIRST HOUR",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1291,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Subtitle",c="TextLabel",a={F2R="1168:5690"},p={Position=UDim2.new(0.266342,0,0.263935,0),Size=UDim2.new(0.413201,0,0.123438,0),ZIndex=8,Text="ONLY DURING YOUR FIRST HOUR",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1291,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_Perk1",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.290323,0,0.566666,0),Size=UDim2.new(0.166129,0,0.225924,0),ZIndex=9,Text="×2 Cash 1h",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=20,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.22952,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0.08737,0),PaddingRight=UDim.new(0.04421,0),PaddingTop=UDim.new(0.19672,0),PaddingBottom=UDim.new(0.23393,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Perk1",c="TextLabel",a={F2R="1168:5691"},p={Position=UDim2.new(0.290323,0,0.555556,0),Size=UDim2.new(0.166129,0,0.225924,0),ClipsDescendants=true,ZIndex=10,BackgroundColor3=Color3.fromHex("#1f0d05"),BackgroundTransparency=0.45,Text="×2 Cash 1h",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=20,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.22952,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0.08737,0),PaddingRight=UDim.new(0.04421,0),PaddingTop=UDim.new(0.19672,0),PaddingBottom=UDim.new(0.23393,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04917,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_Perk2",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.46774,0,0.566666,0),Size=UDim2.new(0.139516,0,0.225924,0),ZIndex=11,Text="Hammer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=20,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.198},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.22952,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0.10404,0),PaddingRight=UDim.new(0.0426,0),PaddingTop=UDim.new(0.20492,0),PaddingBottom=UDim.new(0.23523,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Perk2",c="TextLabel",a={F2R="1168:5693"},p={Position=UDim2.new(0.46774,0,0.555556,0),Size=UDim2.new(0.139516,0,0.225924,0),ClipsDescendants=true,ZIndex=12,BackgroundColor3=Color3.fromHex("#1f0d05"),BackgroundTransparency=0.45,Text="Hammer",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=20,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.198},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.22952,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0.10404,0),PaddingRight=UDim.new(0.0426,0),PaddingTop=UDim.new(0.20492,0),PaddingBottom=UDim.new(0.23523,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04917,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1065,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_Perk3",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.618547,0,0.566666,0),Size=UDim2.new(0.112903,0,0.225924,0),ZIndex=13,Text="+$2.6K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.22952,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0.12856,0),PaddingRight=UDim.new(0.10226,0),PaddingTop=UDim.new(0.21312,0),PaddingBottom=UDim.new(0.24051,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1133,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Perk3",c="TextLabel",a={F2R="1168:5695"},p={Position=UDim2.new(0.618547,0,0.555556,0),Size=UDim2.new(0.112903,0,0.225924,0),ClipsDescendants=true,ZIndex=14,BackgroundColor3=Color3.fromHex("#1f0d05"),BackgroundTransparency=0.45,Text="+$2.6K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.22952,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0.12856,0),PaddingRight=UDim.new(0.10226,0),PaddingTop=UDim.new(0.21312,0),PaddingBottom=UDim.new(0.24051,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04917,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1133,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="F2R_Shadow_Timer",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.768015,0,0.092226,0),Size=UDim2.new(0.198514,0,0.170371,0),ZIndex=15,Text="Ends in 42:10",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.26086,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0.08723,0),PaddingRight=UDim.new(0.0449,0),PaddingTop=UDim.new(0.12241,0),PaddingBottom=UDim.new(0.15201,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1317,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Timer",c="TextLabel",a={F2R="1168:5697"},p={Position=UDim2.new(0.768015,0,0.081483,0),Size=UDim2.new(0.198514,0,0.170371,0),ClipsDescendants=true,ZIndex=16,BackgroundColor3=Color3.fromHex("#c81e3c"),BackgroundTransparency=0,Text="Ends in 42:10",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.26086,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0.08723,0),PaddingRight=UDim.new(0.0449,0),PaddingTop=UDim.new(0.12241,0),PaddingBottom=UDim.new(0.15201,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06521,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1317,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="BuyButton",c="TextButton",a={F2R="1168:5699"},p={Position=UDim2.new(0.790322,0,0.360362,0),Size=UDim2.new(0.190323,0,0.427777,0),ZIndex=17},k={
							{n="Lip",c="Frame",a={F2R="1168:5700"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Face",c="Frame",a={F2R="1168:5701"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
								{n="Quilt",c="ImageLabel",a={F2R="1168:5702"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
								{n="Rim",c="Frame",a={F2R="1168:5703"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
								}}
							}},
							{n="Shade",c="Frame",a={F2R="1168:5704"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
							}},
							{n="Content",c="Frame",a={F2R="1168:5705"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
								{n="RobuxIcon",c="Frame",a={F2R="1168:5706"},p={Position=UDim2.new(0.13983,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
									{n="Outline",c="ImageLabel",a={F2R="1168:5707"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Outline",c="ImageLabel",a={F2R="1168:5708"},p={Position=UDim2.new(0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Outline",c="ImageLabel",a={F2R="1168:5709"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Outline",c="ImageLabel",a={F2R="1168:5710"},p={Position=UDim2.new(-0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Outline",c="ImageLabel",a={F2R="1168:5711"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Outline",c="ImageLabel",a={F2R="1168:5712"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Outline",c="ImageLabel",a={F2R="1168:5713"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Outline",c="ImageLabel",a={F2R="1168:5714"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Outline",c="ImageLabel",a={F2R="1168:5715"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Icon",c="ImageLabel",a={F2R="1168:5716"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.406781,0,-0.221604,0),Size=UDim2.new(0.500445,0,1.294925,0),ZIndex=2,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Price",c="TextLabel",a={F2R="1168:5718"},p={Position=UDim2.new(0.406781,0,-0.263155,0),Size=UDim2.new(0.500445,0,1.294925,0),ZIndex=3,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}},
						{n="F2R_Shadow_OncePerPlayer",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.770374,0,0.761693,0),Size=UDim2.new(0.219907,0,0.123438,0),ZIndex=18,Text="ONE PER PLAYER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="OncePerPlayer",c="TextLabel",a={F2R="1168:5719"},p={Position=UDim2.new(0.770374,0,0.752436,0),Size=UDim2.new(0.219907,0,0.123438,0),ZIndex=19,Text="ONE PER PLAYER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="GamepassesSection",c="Frame",a={F2R="sec_gp"},p={Position=UDim2.new(0.019737,0,0.124681,0),Size=UDim2.new(0.960607,0,0.157773,0),ZIndex=6},k={
						{n="F2R_Shadow_SectionTitle",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.372983,0,0.014076,0),Size=UDim2.new(0.262992,0,0.044172,0),ZIndex=1,Text="GAMEPASSES",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=31,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=0.988},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="SectionTitle",c="TextLabel",a={F2R="1168:4969"},p={Position=UDim2.new(0.372983,0,0.011584,0),Size=UDim2.new(0.262992,0,0.044172,0),ZIndex=2,Text="GAMEPASSES",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=31,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=0.988},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="SectionIconL",c="ImageLabel",a={F2R="1168:4970"},p={Position=UDim2.new(0.306741,0,0.00577,0),Size=UDim2.new(0.055205,0,0.058142,0),ZIndex=3,Image=(IMG["2ccfefa4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SectionIconR",c="ImageLabel",a={F2R="1168:4971"},p={Position=UDim2.new(0.638755,0,0.00577,0),Size=UDim2.new(0.055205,0,0.058142,0),ZIndex=4,Image=(IMG["2ccfefa4"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_VipFeatured",c="Frame",a={F2R=""},p={Position=UDim2.new(0.010999,0,0.091325,0),Size=UDim2.new(0.977917,0,0.315628,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.03158,0)}}
						}},
						{n="VipFeatured",c="Frame",a={F2R="1168:5720"},p={Position=UDim2.new(0.010999,0,0.086341,0),Size=UDim2.new(0.977917,0,0.315628,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.03158,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#b294ff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#8a5cf0")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5429bf"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01053,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Pattern",c="ImageLabel",a={F2R="1168:5721",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.07569,0)}},
							{n="Sparkles",c="Frame",a={F2R="1168:5722"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5723"},p={Position=UDim2.new(0.079707,0,0.368347,0),Size=UDim2.new(0.015846,0,0.051708,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5724"},p={Position=UDim2.new(0.202601,0,0.638198,0),Size=UDim2.new(0.026103,0,0.085178,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5725"},p={Position=UDim2.new(0.154594,0,0.50963,0),Size=UDim2.new(0.018102,0,0.059071,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5726"},p={Position=UDim2.new(0.019877,0,0.877672,0),Size=UDim2.new(0.02326,0,0.0759,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5727"},p={Position=UDim2.new(0.02118,0,0.877077,0),Size=UDim2.new(0.023898,0,0.077984,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5728"},p={Position=UDim2.new(0.181896,0,0.040619,0),Size=UDim2.new(0.019132,0,0.06243,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5729"},p={Position=UDim2.new(0.563576,0,0.294678,0),Size=UDim2.new(0.015846,0,0.051708,0),ZIndex=7,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5731"},p={Position=UDim2.new(0.698141,0,0.528758,0),Size=UDim2.new(0.018102,0,0.059071,0),ZIndex=8,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5732"},p={Position=UDim2.new(0.503752,0,0.883714,0),Size=UDim2.new(0.02326,0,0.0759,0),ZIndex=9,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5733"},p={Position=UDim2.new(0.53489,0,0.049029,0),Size=UDim2.new(0.023898,0,0.077984,0),ZIndex=10,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
								{n="Sparkle",c="ImageLabel",a={F2R="1168:5734"},p={Position=UDim2.new(0.725443,0,0.335128,0),Size=UDim2.new(0.019132,0,0.06243,0),ZIndex=11,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="Rays",c="ImageLabel",a={F2R="1168:5735",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.153227,0,-0.294737,0),Size=UDim2.new(0.51613,0,1.68421,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
							{n="FallingCrown_11",c="ImageLabel",a={F2R="1168:5736"},p={Position=UDim2.new(0.292473,0,0.46322,0),Size=UDim2.new(0.035483,0,0.115788,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-14,ZIndex=4,Image=(IMG["5c177679"] or ""),ImageTransparency=0.8,ScaleType=Enum.ScaleType.Fit}},
							{n="FallingCrown_10",c="ImageLabel",a={F2R="1168:5737"},p={Position=UDim2.new(0.90721,0,0.54748,0),Size=UDim2.new(0.040323,0,0.131579,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=20,ZIndex=5,Image=(IMG["5c177679"] or ""),ImageTransparency=0.8,ScaleType=Enum.ScaleType.Fit}},
							{n="FallingCrown_9",c="ImageLabel",a={F2R="1168:5738"},p={Position=UDim2.new(0.619284,0,0.874099,0),Size=UDim2.new(0.033871,0,0.110527,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-25,ZIndex=6,Image=(IMG["5c177679"] or ""),ImageTransparency=0.8,ScaleType=Enum.ScaleType.Fit}},
							{n="FallingCrown_8",c="ImageLabel",a={F2R="1168:5739"},p={Position=UDim2.new(0.503087,0,0.904271,0),Size=UDim2.new(0.045161,0,0.147366,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=7,Image=(IMG["5c177679"] or ""),ImageTransparency=0.8,ScaleType=Enum.ScaleType.Fit}},
							{n="FallingCrown_7",c="ImageLabel",a={F2R="1168:5740"},p={Position=UDim2.new(0.371579,0,0.827219,0),Size=UDim2.new(0.038709,0,0.126314,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-20,ZIndex=8,Image=(IMG["5c177679"] or ""),ImageTransparency=0.8,ScaleType=Enum.ScaleType.Fit}},
							{n="FallingCrown_6",c="ImageLabel",a={F2R="1168:5741"},p={Position=UDim2.new(0.721482,0,0.232988,0),Size=UDim2.new(0.030645,0,0.100001,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=12,ZIndex=9,Image=(IMG["5c177679"] or ""),ImageTransparency=0.8,ScaleType=Enum.ScaleType.Fit}},
							{n="FallingCrown_5",c="ImageLabel",a={F2R="1168:5742"},p={Position=UDim2.new(0.662776,0,0.058906,0),Size=UDim2.new(0.041935,0,0.13684,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-15,ZIndex=10,Image=(IMG["5c177679"] or ""),ImageTransparency=0.8,ScaleType=Enum.ScaleType.Fit}},
							{n="FallingCrown_4",c="ImageLabel",a={F2R="1168:5743"},p={Position=UDim2.new(0.565424,0,0.185697,0),Size=UDim2.new(0.037097,0,0.121053,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=25,ZIndex=11,Image=(IMG["5c177679"] or ""),ImageTransparency=0.8,ScaleType=Enum.ScaleType.Fit}},
							{n="FallingCrown_3",c="ImageLabel",a={F2R="1168:5744"},p={Position=UDim2.new(0.485543,0,0.04199,0),Size=UDim2.new(0.051612,0,0.168419,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-10,ZIndex=12,Image=(IMG["5c177679"] or ""),ImageTransparency=0.8,ScaleType=Enum.ScaleType.Fit}},
							{n="FallingCrown_2",c="ImageLabel",a={F2R="1168:5745"},p={Position=UDim2.new(0.400027,0,0.197506,0),Size=UDim2.new(0.032258,0,0.105262,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-22,ZIndex=13,Image=(IMG["5c177679"] or ""),ImageTransparency=0.8,ScaleType=Enum.ScaleType.Fit}},
							{n="FallingCrown_1",c="ImageLabel",a={F2R="1168:5746"},p={Position=UDim2.new(0.304821,0,0.119164,0),Size=UDim2.new(0.045161,0,0.147366,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=18,ZIndex=14,Image=(IMG["5c177679"] or ""),ImageTransparency=0.8,ScaleType=Enum.ScaleType.Fit}},
							{n="Art",c="ImageLabel",a={F2R="1168:5747"},p={Position=UDim2.new(-0.072578,0,-0.031579,0),Size=UDim2.new(0.354838,0,1.157893,0),ZIndex=15,Image=(IMG["5c177679"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.784337,0,0.084214,0),Size=UDim2.new(0.193294,0,0.319888,0),ZIndex=16,Text="VIP!",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=70,TextScaled=true,TextColor3=Color3.fromHex("#2b0f5c"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#2b0f5c"),Thickness=0.074,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="ItemName",c="TextLabel",a={F2R="1168:5748"},p={Position=UDim2.new(0.784337,0,0.068422,0),Size=UDim2.new(0.193294,0,0.319888,0),ZIndex=17,Text="VIP!",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=70,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff1a8")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff9e0a"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#2b0f5c"),Thickness=0.074,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="BuyButton",c="TextButton",a={F2R="1168:5749"},p={Position=UDim2.new(0.793551,0,0.673684,0),Size=UDim2.new(0.187097,0,0.303947,0),ZIndex=18},k={
								{n="Lip",c="Frame",a={F2R="1168:5750"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05615,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Face",c="Frame",a={F2R="1168:5751"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
									{n="Quilt",c="ImageLabel",a={F2R="1168:5752"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389366,0,0.893835,0)}},
									{n="Rim",c="Frame",a={F2R="1168:5753"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}}
								}},
								{n="Shade",c="Frame",a={F2R="1168:5754"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}}
								}},
								{n="Content",c="Frame",a={F2R="1168:5755"},p={Position=UDim2.new(0,0,0.194439,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
									{n="RobuxIcon",c="Frame",a={F2R="1168:5756"},p={Position=UDim2.new(0.02585,0,-0.047992,0),Size=UDim2.new(0.238868,0,0.886675,0),ZIndex=1},k={
										{n="Outline",c="ImageLabel",a={F2R="1168:5757"},p={Position=UDim2.new(0.075062,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5758"},p={Position=UDim2.new(0.052528,0,0.119594,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5759"},p={Position=UDim2.new(0,0,0.142097,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5760"},p={Position=UDim2.new(-0.052528,0,0.119594,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5761"},p={Position=UDim2.new(-0.075062,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5762"},p={Position=UDim2.new(-0.052528,0,0.014601,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5763"},p={Position=UDim2.new(0,0,-0.007901,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5764"},p={Position=UDim2.new(0.052528,0,0.014601,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Outline",c="ImageLabel",a={F2R="1168:5765"},p={Position=UDim2.new(0,0,0.17209,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Icon",c="ImageLabel",a={F2R="1168:5766"},p={Position=UDim2.new(0,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}},
									{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.288779,0,-0.215132,0),Size=UDim2.new(0.726178,0,1.269573,0),ZIndex=2,Text="249",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.214},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Price",c="TextLabel",a={F2R="1168:5768"},p={Position=UDim2.new(0.288779,0,-0.256684,0),Size=UDim2.new(0.726178,0,1.269573,0),ZIndex=3,Text="249",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.214},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}}
								}}
							}},
							{n="GiftButton",c="TextButton",a={F2R="1169:4738"},p={Position=UDim2.new(0.700001,0,0.673684,0),Size=UDim2.new(0.080646,0,0.263159,0),ZIndex=19},k={
								{n="Lip",c="Frame",a={F2R="1169:4739"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Face",c="Frame",a={F2R="1169:4740"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
									{n="Quilt",c="ImageLabel",a={F2R="1169:4741"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.903328,0,1.032375,0)},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
									}},
									{n="Rim",c="Frame",a={F2R="1169:4742"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}}
								}},
								{n="Shade",c="Frame",a={F2R="1169:4743"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
								}},
								{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4758"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="Perks",c="Frame",a={F2R="1168:5771"},p={Position=UDim2.new(0.306749,0,0.396036,0),Size=UDim2.new(0.681579,0,0.241572,0),ClipsDescendants=true,ZIndex=20},k={
								{n="Perk1",c="Frame",a={F2R="1168:5772"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.272761,0,1,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.10894,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d081f"),Thickness=0.0218,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Icon",c="ImageLabel",a={F2R="1168:5773"},p={Position=UDim2.new(0.060749,0,0.173197,0),Size=UDim2.new(0.260271,0,0.653605,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Label",c="Frame",a={F2R="1168:5774"},p={Position=UDim2.new(0.334242,0,0.017199,0),Size=UDim2.new(0.617809,0,0.965603,0),ZIndex=2},k={
										{n="+15%",c="TextLabel",a={F2R="1168:5775"},p={Position=UDim2.new(0.04878,0,0.117566,0),Size=UDim2.new(0.54878,0,0.375999,0),ZIndex=1,Text="+15%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.01},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0671,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="INCOME",c="TextLabel",a={F2R="1168:5776"},p={Position=UDim2.new(0.04878,0,0.50001,0),Size=UDim2.new(0.902439,0,0.375999,0),ZIndex=2,Text="INCOME",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.01},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0671,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="Perk2",c="Frame",a={F2R="1168:5777"},p={Position=UDim2.new(0.286961,0,0,0),Size=UDim2.new(0.2481,0,1,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.10894,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d081f"),Thickness=0.0218,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Icon",c="ImageLabel",a={F2R="1168:5778"},p={Position=UDim2.new(0.066787,0,0.173197,0),Size=UDim2.new(0.286141,0,0.653605,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["646697a2"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Label",c="Frame",a={F2R="1168:5779"},p={Position=UDim2.new(0.367465,0,0.017199,0),Size=UDim2.new(0.579821,0,0.965603,0),ZIndex=2},k={
										{n="+15%",c="TextLabel",a={F2R="1168:5780"},p={Position=UDim2.new(0.057143,0,0.117566,0),Size=UDim2.new(0.642857,0,0.375999,0),ZIndex=1,Text="+15%",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.01},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0671,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="SPEED",c="TextLabel",a={F2R="1168:5781"},p={Position=UDim2.new(0.057143,0,0.50001,0),Size=UDim2.new(0.885714,0,0.375999,0),ZIndex=2,Text="SPEED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.01},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0671,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="Perk3",c="Frame",a={F2R="1168:5782"},p={Position=UDim2.new(0.54926,0,0,0),Size=UDim2.new(0.225495,0,1,0),ClipsDescendants=true,ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.10894,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d081f"),Thickness=0.0218,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Icon",c="ImageLabel",a={F2R="1168:5783"},p={Position=UDim2.new(0.073482,0,0.173197,0),Size=UDim2.new(0.314827,0,0.653605,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["5c177679"] or ""),ScaleType=Enum.ScaleType.Fit}},
									{n="Label",c="Frame",a={F2R="1168:5784"},p={Position=UDim2.new(0.404303,0,0.017199,0),Size=UDim2.new(0.537698,0,0.965603,0),ZIndex=2},k={
										{n="VIP",c="TextLabel",a={F2R="1168:5785"},p={Position=UDim2.new(0.067797,0,0.117566,0),Size=UDim2.new(0.559322,0,0.375999,0),ZIndex=1,Text="VIP",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.01},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0671,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="TITLE",c="TextLabel",a={F2R="1168:5786"},p={Position=UDim2.new(0.067797,0,0.50001,0),Size=UDim2.new(0.864407,0,0.375999,0),ZIndex=2,Text="TITLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.01},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0671,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="Perk4",c="Frame",a={F2R="1168:5787"},p={Position=UDim2.new(0.788955,0,0,0),Size=UDim2.new(0.228982,0,0.915066,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.5},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11906,0)}},
									{c="UIStroke",p={Color=Color3.fromHex("#0d081f"),Thickness=0.02382,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Label",c="Frame",a={F2R="1168:5788"},p={Position=UDim2.new(0.036464,0,-0.027624,0),Size=UDim2.new(0.906447,0,1.055227,0),ZIndex=1},k={
										{n="[VIP]",c="TextLabel",a={F2R="1168:5789"},p={Position=UDim2.new(0.039604,0,0.117566,0),Size=UDim2.new(0.465347,0,0.375999,0),ZIndex=1,Text="[VIP]",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffd133"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.01},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0671,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="CHAT TAG",c="TextLabel",a={F2R="1168:5790"},p={Position=UDim2.new(0.039604,0,0.50001,0),Size=UDim2.new(0.920792,0,0.375999,0),ZIndex=2,Text="CHAT TAG",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.01},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0671,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}}
							}}
						}},
						{n="Grid",c="Frame",a={F2R="g_pass"},p={Position=UDim2.new(0.005479,0,0.41657,0),Size=UDim2.new(0.989042,0,0.577659,0),ZIndex=7},k={
							{n="F2R_Shadow_Template",c="Frame",a={F2R=""},p={Position=UDim2.new(0.00554,0,0.018618,0),Size=UDim2.new(0.484808,0,0.473059,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03647,0)}}
							}},
							{n="Template",c="Frame",a={F2R="T1168:5059"},p={Position=UDim2.new(0.00554,0,0.009989,0),Size=UDim2.new(0.484808,0,0.473059,0),Visible=false,ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03647,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fce47e")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#f9a81f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#db7206"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01216,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="T1168:5060",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.047306,0,0.087423,0)}},
								{n="Sparkles",c="Frame",a={F2R="T1168:5061"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5062"},p={Position=UDim2.new(0.384353,0,0.891064,0),Size=UDim2.new(0.033448,0,0.061814,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5063"},p={Position=UDim2.new(0.449185,0,0.339772,0),Size=UDim2.new(0.039242,0,0.07252,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5064"},p={Position=UDim2.new(0.305035,0,0.428647,0),Size=UDim2.new(0.044529,0,0.082292,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5065"},p={Position=UDim2.new(0.306329,0,0.444907,0),Size=UDim2.new(0.031743,0,0.058662,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5066"},p={Position=UDim2.new(0.198625,0,0.28082,0),Size=UDim2.new(0.038128,0,0.070461,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5067"},p={Position=UDim2.new(0.097583,0,0.453385,0),Size=UDim2.new(0.039787,0,0.073528,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="T1168:5075",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.312503,0,-0.349544,0),Size=UDim2.new(0.921051,0,1.702129,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="T1168:5076"},p={Position=UDim2.new(-0.074016,0,0.091187,0),Size=UDim2.new(0.44408,0,0.820672,0),ZIndex=4,Image=(IMG["23dedc7c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.369378,0,0.051672,0),Size=UDim2.new(0.591326,0,0.149546,0),ZIndex=5,Text="AUTO COLLECT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0761,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="T1168:5077"},p={Position=UDim2.new(0.369378,0,0.042555,0),Size=UDim2.new(0.591326,0,0.149546,0),ZIndex=6,Text="AUTO COLLECT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0761,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.467107,0,0.234041,0),Size=UDim2.new(0.49342,0,0.303907,0),ZIndex=7,Text="CASH COLLECTS ITSELF, ANYWHERE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextTransparency=0.25,TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1242,Transparency=0.25,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="T1168:5078"},p={Position=UDim2.new(0.467107,0,0.224924,0),Size=UDim2.new(0.49342,0,0.303907,0),ZIndex=8,Text="CASH COLLECTS ITSELF, ANYWHERE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#fff2db"),TextTransparency=0.25,TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1242,Transparency=0.25,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="T1168:5079"},p={Position=UDim2.new(0.578951,0,0.629181,0),Size=UDim2.new(0.381579,0,0.351064,0),ZIndex=9},k={
									{n="Lip",c="Frame",a={F2R="T1168:5080"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05615,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1168:5081"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1168:5082"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389366,0,0.893835,0)}},
										{n="Rim",c="Frame",a={F2R="T1168:5083"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1168:5084"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}}
									}},
									{n="Content",c="Frame",a={F2R="T1168:5085"},p={Position=UDim2.new(0,0,0.194439,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="T1168:5086"},p={Position=UDim2.new(0.142241,0,-0.047992,0),Size=UDim2.new(0.238868,0,0.886675,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="T1168:5087"},p={Position=UDim2.new(0.075062,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5088"},p={Position=UDim2.new(0.052528,0,0.119594,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5089"},p={Position=UDim2.new(0,0,0.142097,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5090"},p={Position=UDim2.new(-0.052528,0,0.119594,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5091"},p={Position=UDim2.new(-0.075062,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5092"},p={Position=UDim2.new(-0.052528,0,0.014601,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5093"},p={Position=UDim2.new(0,0,-0.007901,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5094"},p={Position=UDim2.new(0.052528,0,0.014601,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5095"},p={Position=UDim2.new(0,0,0.17209,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="T1168:5096"},p={Position=UDim2.new(0,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.40517,0,-0.215132,0),Size=UDim2.new(0.501587,0,1.269573,0),ZIndex=2,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.214},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="T1168:5098"},p={Position=UDim2.new(0.40517,0,-0.256684,0),Size=UDim2.new(0.501587,0,1.269573,0),ZIndex=3,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.214},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="T1169:4549"},p={Position=UDim2.new(0.388158,0,0.629181,0),Size=UDim2.new(0.164474,0,0.303953,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="T1169:4550"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1169:4551"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1169:4552"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.903328,0,1.032375,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="T1169:4553"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1169:4554"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="T1169:4569"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}}
							}},
							{n="F2R_Shadow_Preview_1",c="Frame",a={F2R=""},p={Position=UDim2.new(0.00554,0,0.018618,0),Size=UDim2.new(0.484808,0,0.473059,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03647,0)}}
							}},
							{n="Preview_1",c="Frame",a={F2R="1168:5059"},p={Position=UDim2.new(0.00554,0,0.009989,0),Size=UDim2.new(0.484808,0,0.473059,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03647,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fce47e")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#f9a81f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#db7206"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01216,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5060",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.047306,0,0.087423,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5061"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5062"},p={Position=UDim2.new(0.384353,0,0.891064,0),Size=UDim2.new(0.033448,0,0.061814,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5063"},p={Position=UDim2.new(0.449185,0,0.339772,0),Size=UDim2.new(0.039242,0,0.07252,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5064"},p={Position=UDim2.new(0.305035,0,0.428647,0),Size=UDim2.new(0.044529,0,0.082292,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5065"},p={Position=UDim2.new(0.306329,0,0.444907,0),Size=UDim2.new(0.031743,0,0.058662,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5066"},p={Position=UDim2.new(0.198625,0,0.28082,0),Size=UDim2.new(0.038128,0,0.070461,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5067"},p={Position=UDim2.new(0.097583,0,0.453385,0),Size=UDim2.new(0.039787,0,0.073528,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5075",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.312503,0,-0.349544,0),Size=UDim2.new(0.921051,0,1.702129,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5076"},p={Position=UDim2.new(-0.074016,0,0.091187,0),Size=UDim2.new(0.44408,0,0.820672,0),ZIndex=4,Image=(IMG["23dedc7c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.369378,0,0.051672,0),Size=UDim2.new(0.591326,0,0.149546,0),ZIndex=5,Text="AUTO COLLECT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0761,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5077"},p={Position=UDim2.new(0.369378,0,0.042555,0),Size=UDim2.new(0.591326,0,0.149546,0),ZIndex=6,Text="AUTO COLLECT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0761,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.467107,0,0.234041,0),Size=UDim2.new(0.49342,0,0.303907,0),ZIndex=7,Text="CASH COLLECTS ITSELF, ANYWHERE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextTransparency=0.25,TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1242,Transparency=0.25,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:5078"},p={Position=UDim2.new(0.467107,0,0.224924,0),Size=UDim2.new(0.49342,0,0.303907,0),ZIndex=8,Text="CASH COLLECTS ITSELF, ANYWHERE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#fff2db"),TextTransparency=0.25,TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1242,Transparency=0.25,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5079"},p={Position=UDim2.new(0.578951,0,0.629181,0),Size=UDim2.new(0.381579,0,0.351064,0),ZIndex=9},k={
									{n="Lip",c="Frame",a={F2R="1168:5080"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05615,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5081"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5082"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389366,0,0.893835,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5083"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5084"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5085"},p={Position=UDim2.new(0,0,0.194439,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5086"},p={Position=UDim2.new(0.142241,0,-0.047992,0),Size=UDim2.new(0.238868,0,0.886675,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5087"},p={Position=UDim2.new(0.075062,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5088"},p={Position=UDim2.new(0.052528,0,0.119594,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5089"},p={Position=UDim2.new(0,0,0.142097,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5090"},p={Position=UDim2.new(-0.052528,0,0.119594,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5091"},p={Position=UDim2.new(-0.075062,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5092"},p={Position=UDim2.new(-0.052528,0,0.014601,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5093"},p={Position=UDim2.new(0,0,-0.007901,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5094"},p={Position=UDim2.new(0.052528,0,0.014601,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5095"},p={Position=UDim2.new(0,0,0.17209,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5096"},p={Position=UDim2.new(0,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.40517,0,-0.215132,0),Size=UDim2.new(0.501587,0,1.269573,0),ZIndex=2,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.214},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5098"},p={Position=UDim2.new(0.40517,0,-0.256684,0),Size=UDim2.new(0.501587,0,1.269573,0),ZIndex=3,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.214},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4549"},p={Position=UDim2.new(0.388158,0,0.629181,0),Size=UDim2.new(0.164474,0,0.303953,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="1169:4550"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4551"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4552"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.903328,0,1.032375,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4553"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4554"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4569"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}}
							}},
							{n="F2R_Shadow_Preview_2",c="Frame",a={F2R=""},p={Position=UDim2.new(0.509652,0,0.018618,0),Size=UDim2.new(0.484808,0,0.473059,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03647,0)}}
							}},
							{n="Preview_2",c="Frame",a={F2R="1168:5101"},p={Position=UDim2.new(0.509652,0,0.009989,0),Size=UDim2.new(0.484808,0,0.473059,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03647,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#7e99fc")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#1f76f9")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0674db"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01216,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5102",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.047306,0,0.087423,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5103"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5105"},p={Position=UDim2.new(0.458257,0,0.134349,0),Size=UDim2.new(0.030063,0,0.055558,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5106"},p={Position=UDim2.new(0.347517,0,0.15015,0),Size=UDim2.new(0.026458,0,0.048896,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5107"},p={Position=UDim2.new(0.314354,0,0.817642,0),Size=UDim2.new(0.029518,0,0.05455,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5108"},p={Position=UDim2.new(0.122981,0,0.712977,0),Size=UDim2.new(0.035982,0,0.066496,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5109"},p={Position=UDim2.new(0.432336,0,0.424645,0),Size=UDim2.new(0.050454,0,0.093241,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5117",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.312503,0,-0.349544,0),Size=UDim2.new(0.921051,0,1.702129,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5118"},p={Position=UDim2.new(0.011427,0,0.158375,0),Size=UDim2.new(0.371364,0,0.686291,0),ZIndex=4,Image=(IMG["4d0612d0"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.50277,0,0.051672,0),Size=UDim2.new(0.457063,0,0.149546,0),ZIndex=5,Text="LONG LOCK",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0761,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5119"},p={Position=UDim2.new(0.50277,0,0.042555,0),Size=UDim2.new(0.457063,0,0.149546,0),ZIndex=6,Text="LONG LOCK",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0761,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.467107,0,0.234041,0),Size=UDim2.new(0.49342,0,0.202605,0),ZIndex=7,Text="ANTI-THEFT 2× LONGER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextTransparency=0.25,TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1242,Transparency=0.25,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:5120"},p={Position=UDim2.new(0.467107,0,0.224924,0),Size=UDim2.new(0.49342,0,0.202605,0),ZIndex=8,Text="ANTI-THEFT 2× LONGER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#dbeaff"),TextTransparency=0.25,TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1242,Transparency=0.25,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5121"},p={Position=UDim2.new(0.578951,0,0.629181,0),Size=UDim2.new(0.381579,0,0.351064,0),ZIndex=9},k={
									{n="Lip",c="Frame",a={F2R="1168:5122"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05615,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5123"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5124"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389366,0,0.893835,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5125"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5126"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5127"},p={Position=UDim2.new(0,0,0.194439,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5128"},p={Position=UDim2.new(0.142241,0,-0.047992,0),Size=UDim2.new(0.238868,0,0.886675,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5129"},p={Position=UDim2.new(0.075062,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5130"},p={Position=UDim2.new(0.052528,0,0.119594,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5131"},p={Position=UDim2.new(0,0,0.142097,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5132"},p={Position=UDim2.new(-0.052528,0,0.119594,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5133"},p={Position=UDim2.new(-0.075062,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5134"},p={Position=UDim2.new(-0.052528,0,0.014601,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5135"},p={Position=UDim2.new(0,0,-0.007901,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5136"},p={Position=UDim2.new(0.052528,0,0.014601,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5137"},p={Position=UDim2.new(0,0,0.17209,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5138"},p={Position=UDim2.new(0,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.40517,0,-0.215132,0),Size=UDim2.new(0.501587,0,1.269573,0),ZIndex=2,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.214},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5140"},p={Position=UDim2.new(0.40517,0,-0.256684,0),Size=UDim2.new(0.501587,0,1.269573,0),ZIndex=3,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.214},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4570"},p={Position=UDim2.new(0.388158,0,0.629181,0),Size=UDim2.new(0.164474,0,0.303953,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="1169:4571"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4572"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4573"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.903328,0,1.032375,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4574"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4575"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4590"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}}
							}},
							{n="F2R_Shadow_Preview_3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.257596,0,0.52558,0),Size=UDim2.new(0.484808,0,0.473059,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03647,0)}}
							}},
							{n="Preview_3",c="Frame",a={F2R="1168:5143"},p={Position=UDim2.new(0.257596,0,0.516952,0),Size=UDim2.new(0.484808,0,0.473059,0),ClipsDescendants=true,ZIndex=8,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03647,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ed7efc")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#b81ff9")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8106db"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01216,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5144",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.047306,0,0.087423,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5145"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5146"},p={Position=UDim2.new(0.16256,0,0.057664,0),Size=UDim2.new(0.032317,0,0.059723,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5147"},p={Position=UDim2.new(0.413199,0,0.369346,0),Size=UDim2.new(0.053236,0,0.098382,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5148"},p={Position=UDim2.new(0.315291,0,0.220854,0),Size=UDim2.new(0.036919,0,0.068228,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5149"},p={Position=UDim2.new(0.040539,0,0.645942,0),Size=UDim2.new(0.047437,0,0.087666,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5150"},p={Position=UDim2.new(0.043195,0,0.645256,0),Size=UDim2.new(0.04874,0,0.090073,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5151"},p={Position=UDim2.new(0.370972,0,0.135062,0),Size=UDim2.new(0.039019,0,0.072108,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5159",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.312503,0,-0.349544,0),Size=UDim2.new(0.921051,0,1.702129,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5160"},p={Position=UDim2.new(-0.074016,0,0.091187,0),Size=UDim2.new(0.44408,0,0.820672,0),ZIndex=4,Image=(IMG["3df6bae1"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.458192,0,0.051672,0),Size=UDim2.new(0.50277,0,0.149546,0),ZIndex=5,Text="+4 DISPLAYS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0761,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5161"},p={Position=UDim2.new(0.458192,0,0.042555,0),Size=UDim2.new(0.50277,0,0.149546,0),ZIndex=6,Text="+4 DISPLAYS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0761,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.467107,0,0.228762,0),Size=UDim2.new(0.49342,0,0.101302,0),ZIndex=7,Text="4 EXTRA DISPLAYS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextTransparency=0.25,TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1242,Transparency=0.25,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:5162"},p={Position=UDim2.new(0.467107,0,0.219645,0),Size=UDim2.new(0.49342,0,0.101302,0),ZIndex=8,Text="4 EXTRA DISPLAYS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#f4dbff"),TextTransparency=0.25,TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1242,Transparency=0.25,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5163"},p={Position=UDim2.new(0.578951,0,0.629181,0),Size=UDim2.new(0.381579,0,0.351064,0),ZIndex=9},k={
									{n="Lip",c="Frame",a={F2R="1168:5164"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05615,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5165"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5166"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389366,0,0.893835,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5167"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5168"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5169"},p={Position=UDim2.new(0,0,0.194439,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5170"},p={Position=UDim2.new(0.02585,0,-0.047992,0),Size=UDim2.new(0.238868,0,0.886675,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5171"},p={Position=UDim2.new(0.075062,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5172"},p={Position=UDim2.new(0.052528,0,0.119594,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5173"},p={Position=UDim2.new(0,0,0.142097,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5174"},p={Position=UDim2.new(-0.052528,0,0.119594,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5175"},p={Position=UDim2.new(-0.075062,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5176"},p={Position=UDim2.new(-0.052528,0,0.014601,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5177"},p={Position=UDim2.new(0,0,-0.007901,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5178"},p={Position=UDim2.new(0.052528,0,0.014601,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5179"},p={Position=UDim2.new(0,0,0.17209,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5180"},p={Position=UDim2.new(0,0,0.067098,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.288779,0,-0.215132,0),Size=UDim2.new(0.726178,0,1.269573,0),ZIndex=2,Text="349",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.214},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5182"},p={Position=UDim2.new(0.288779,0,-0.256684,0),Size=UDim2.new(0.726178,0,1.269573,0),ZIndex=3,Text="349",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.214},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4591"},p={Position=UDim2.new(0.388158,0,0.629181,0),Size=UDim2.new(0.164474,0,0.303953,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="1169:4592"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4593"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4594"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.903328,0,1.032375,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4595"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4596"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4611"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}}
							}}
						}}
					}},
					{n="BoostsSection",c="Frame",a={F2R="sec_boost"},p={Position=UDim2.new(0.019737,0,0.286683,0),Size=UDim2.new(0.960446,0,0.416196,0),ZIndex=7},k={
						{n="F2R_Shadow_SectionTitle",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.423323,0,0.005319,0),Size=UDim2.new(0.161657,0,0.016745,0),ZIndex=1,Text="BOOSTS",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=31,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=0.988},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="SectionTitle",c="TextLabel",a={F2R="1168:4739"},p={Position=UDim2.new(0.423323,0,0.004375,0),Size=UDim2.new(0.161657,0,0.016745,0),ZIndex=2,Text="BOOSTS",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=31,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=0.988},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0687,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="SectionIconL",c="ImageLabel",a={F2R="1168:5303"},p={Position=UDim2.new(0.357276,0,0.002187,0),Size=UDim2.new(0.055214,0,0.022041,0),ZIndex=3,Image=(IMG["f9318308"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SectionIconR",c="ImageLabel",a={F2R="1168:5304"},p={Position=UDim2.new(0.587597,0,0.002187,0),Size=UDim2.new(0.055214,0,0.022041,0),ZIndex=4,Image=(IMG["f9318308"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Grid",c="Frame",a={F2R="g_boost"},p={Position=UDim2.new(0.00548,0,0.030625,0),Size=UDim2.new(0.98904,0,0.967188,0),ZIndex=5},k={
							{n="F2R_Shadow_Template",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.004215,0),Size=UDim2.new(0.988919,0,0.075527,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Template",c="Frame",a={F2R="T1168:4740"},p={Position=UDim2.new(0.005541,0,0.002262,0),Size=UDim2.new(0.988919,0,0.075527,0),Visible=false,ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#82fc7e")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#4ef91f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#4ddb06"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="T1168:4741",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="T1168:4742"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:4743"},p={Position=UDim2.new(0.261933,0,0.309644,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:4744"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:4745"},p={Position=UDim2.new(0.273259,0,0.442557,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:4746"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:4747"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:4748"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="T1168:4749"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),ZIndex=3,Image=(IMG["b0ad0c67"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="T1168:4750",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.028227,0,-0.237071,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="T1168:4751"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),ZIndex=5,Image=(IMG["b0ad0c67"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.269358,0,0.034482,0),Size=UDim2.new(0.284338,0,0.376735,0),ZIndex=6,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="T1168:4752"},p={Position=UDim2.new(0.269358,0,0.021553,0),Size=UDim2.new(0.284338,0,0.376735,0),ZIndex=7,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.557258,0,0.137929,0),Size=UDim2.new(0.221307,0,0.194608,0),ZIndex=8,Text="Server Luck!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="T1168:4753"},p={Position=UDim2.new(0.557258,0,0.125,0),Size=UDim2.new(0.221307,0,0.194608,0),ZIndex=9,Text="Server Luck!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.360483,0,0.284475,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="T1168:4754"},p={Position=UDim2.new(0.360483,0,0.271546,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.566936,0,0.28017,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=12,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="T1168:4755"},p={Position=UDim2.new(0.566936,0,0.267241,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=13,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796386,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="T1168:4756"},p={Position=UDim2.new(0.419186,0,0.783457,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="T1168:4757"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="T1168:4758"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1168:4759"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1168:4760"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="T1168:4761"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1168:4762"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="T1168:4763"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="T1168:4764"},p={Position=UDim2.new(0.05934,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="T1168:4765"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4766"},p={Position=UDim2.new(0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4767"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4768"},p={Position=UDim2.new(-0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4769"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4770"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4771"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4772"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4773"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="T1168:4774"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.326261,0,-0.221604,0),Size=UDim2.new(0.662354,0,1.294925,0),ZIndex=2,Text="149",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="T1168:4776"},p={Position=UDim2.new(0.326261,0,-0.263155,0),Size=UDim2.new(0.662354,0,1.294925,0),ZIndex=3,Text="149",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="T1168:4777"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="T1168:4777r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="T1168:4778"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="T1168:4779"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="ChancesButton",c="TextButton",a={F2R="T1168:4780"},p={Position=UDim2.new(0.861495,0,0.059891,0),Size=UDim2.new(0.106452,0,0.239564,0),ZIndex=20},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15625,0)}},
									{n="Rectangle 1",c="Frame",a={F2R="T1168:4781"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15625,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0385,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rectangle 2",c="Frame",a={F2R="T1168:4782"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.90625,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17241,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04248,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
									}},
									{n="Rectangle 3",c="ImageLabel",a={F2R="T1168:4783"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.90625,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.313158,0,0.82069,0)},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17241,0)}}
									}},
									{n="Group 1",c="Frame",a={F2R="T1168:4784"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(3.815513,0,2.499812,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Sunburst_spin",c="ImageLabel",a={F2R="T1168:4786"},p={Position=UDim2.new(-0.386207,0,-1.037503,0),Size=UDim2.new(1.206894,0,3.225004,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
									}},
									{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0,0,0.234375,0),Size=UDim2.new(1,0,0.600528,0),ZIndex=5,Text="ODDS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.233},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1073,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Label",c="TextLabel",a={F2R="T1168:4787"},p={Position=UDim2.new(0,0,0.140625,0),Size=UDim2.new(1,0,0.600528,0),ZIndex=6,Text="ODDS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.233},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1073,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="T1168:4788"},p={Position=UDim2.new(0,0,-0.25,0),Size=UDim2.new(1.420947,0,2.999781,0),Visible=false,ZIndex=7,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}}
							}},
							{n="F2R_Shadow_Template_Cash",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.004215,0),Size=UDim2.new(0.988919,0,0.075527,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Template_Cash",c="Frame",a={F2R="T1168:6080"},p={Position=UDim2.new(0.005541,0,0.002262,0),Size=UDim2.new(0.988919,0,0.075527,0),Visible=false,ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd45f")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#bf9114"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="T1168:6081",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="T1168:6082"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:6083"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:6084"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:6085"},p={Position=UDim2.new(0.273259,0,0.442565,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:6086"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:6087"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:6088"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="T1168:6089"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["a4a554c0"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="T1168:6090",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="ImageStack",c="Frame",a={F2R="T1168:6080stk"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5},k={
									{n="Cash_2",c="Frame",a={F2R="T1168:6120v"},p={Position=UDim2.new(0.054627,0,0.179673,0),Size=UDim2.new(0.120458,0,0.643828,0),ZIndex=1},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6121"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}},
									{n="Cash_4",c="Frame",a={F2R="T1168:6162v"},p={Position=UDim2.new(0.046222,0,0.134755,0),Size=UDim2.new(0.137267,0,0.733665,0),Visible=false,ZIndex=2},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6163"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["765a8148"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}},
									{n="Cash_8",c="Frame",a={F2R="T1168:6204v"},p={Position=UDim2.new(0.039219,0,0.097323,0),Size=UDim2.new(0.151273,0,0.808528,0),Visible=false,ZIndex=3},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6205"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["f53d7292"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}},
									{n="Cash_16",c="Frame",a={F2R="T1168:6247v"},p={Position=UDim2.new(0.009805,0,0.09459,0),Size=UDim2.new(0.210102,0,0.813994,0),Visible=false,ZIndex=4},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6248"},p={Position=UDim2.new(0.197474,0,0.501476,0),Size=UDim2.new(0.464047,0,0.640182,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=1,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_2",c="ImageLabel",a={F2R="1168:6249"},p={Position=UDim2.new(0.769797,0,0.469471,0),Size=UDim2.new(0.464047,0,0.640182,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-7,ZIndex=2,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_3",c="ImageLabel",a={F2R="1168:6250"},p={Position=UDim2.new(0.251613,0,0,0),Size=UDim2.new(0.433113,0,0.597508,0),ZIndex=3,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_4",c="ImageLabel",a={F2R="1168:6251"},p={Position=UDim2.new(0.197473,0,0.07469,0),Size=UDim2.new(0.587793,0,0.810899,0),ZIndex=4,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_5",c="ImageLabel",a={F2R="1168:6252"},p={Position=UDim2.new(0.831661,0,0.693537,0),Size=UDim2.new(0.386707,0,0.533487,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=5,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_6",c="ImageLabel",a={F2R="1168:6253"},p={Position=UDim2.new(0.236143,0,0.714879,0),Size=UDim2.new(0.386707,0,0.533487,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=6,ZIndex=6,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}}
								}},
								{n="Icon",c="ImageLabel",a={F2R="T1168:6091"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=6,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.329077,0,0.034482,0),Size=UDim2.new(0.284338,0,0.376735,0),ZIndex=7,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="T1168:6092"},p={Position=UDim2.new(0.329077,0,0.021553,0),Size=UDim2.new(0.284338,0,0.376735,0),ZIndex=8,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.617782,0,0.137929,0),Size=UDim2.new(0.10225,0,0.194608,0),ZIndex=9,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="T1168:6093"},p={Position=UDim2.new(0.617782,0,0.125,0),Size=UDim2.new(0.10225,0,0.194608,0),ZIndex=10,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.359975,0,0.284482,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="T1168:6094"},p={Position=UDim2.new(0.359975,0,0.271553,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=12,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=13,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="T1168:6095"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=14,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796393,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="T1168:6096"},p={Position=UDim2.new(0.419186,0,0.783464,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=16,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="T1168:6097"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=17},k={
									{n="Lip",c="Frame",a={F2R="T1168:6098"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1168:6099"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1168:6100"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="T1168:6101"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1168:6102"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="T1168:6103"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="T1168:6104"},p={Position=UDim2.new(0.188131,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="T1168:6105"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6106"},p={Position=UDim2.new(0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6107"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6108"},p={Position=UDim2.new(-0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6109"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6110"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6111"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6112"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6113"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="T1168:6114"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.455081,0,-0.221604,0),Size=UDim2.new(0.419491,0,1.294925,0),ZIndex=2,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="T1168:6116"},p={Position=UDim2.new(0.455081,0,-0.263155,0),Size=UDim2.new(0.419491,0,1.294925,0),ZIndex=3,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="F2R_Shadow_MaxLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.073139,0,-0.221604,0),Size=UDim2.new(0.897858,0,1.294925,0),Visible=false,ZIndex=4,Text="MAX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="MaxLabel",c="TextLabel",a={F2R="T1168:6242"},p={Position=UDim2.new(0.073139,0,-0.263155,0),Size=UDim2.new(0.897858,0,1.294925,0),Visible=false,ZIndex=5,Text="MAX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="T1168:6117"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=19,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="T1168:6117r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="T1168:6118"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="T1168:6119"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=20,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="F2R_Shadow_Template_Speed",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.004215,0),Size=UDim2.new(0.988919,0,0.075527,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Template_Speed",c="Frame",a={F2R="T1168:6254"},p={Position=UDim2.new(0.005541,0,0.002262,0),Size=UDim2.new(0.988919,0,0.075527,0),Visible=false,ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6a9fe2")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a76d6")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2059a0"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="T1168:6255",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="T1168:6256"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:6257"},p={Position=UDim2.new(0.261933,0,0.309644,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:6258"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:6259"},p={Position=UDim2.new(0.273259,0,0.442557,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:6260"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:6261"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:6262"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="T1168:6263"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["3416a49c"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="T1168:6264",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="ImageStack",c="Frame",a={F2R="T1168:6254stk"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=5},k={
									{n="Speed_2",c="Frame",a={F2R="T1168:6294v"},p={Position=UDim2.new(0.054627,0,0.179673,0),Size=UDim2.new(0.120458,0,0.643828,0),ZIndex=1},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6295"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}},
									{n="Speed_4",c="Frame",a={F2R="T1168:6336v"},p={Position=UDim2.new(0.059239,0,0.134755,0),Size=UDim2.new(0.111229,0,0.733665,0),Visible=false,ZIndex=2},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6337"},p={Position=UDim2.new(0.389735,0,0.419092,0),Size=UDim2.new(0.915843,0,0.742122,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=1,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_2",c="ImageLabel",a={F2R="1168:6338"},p={Position=UDim2.new(0.572919,0,0.602151,0),Size=UDim2.new(0.915843,0,0.742122,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-4,ZIndex=2,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}},
									{n="Speed_8",c="Frame",a={F2R="T1168:6379v"},p={Position=UDim2.new(0.056816,0,0.097323,0),Size=UDim2.new(0.116086,0,0.808528,0),Visible=false,ZIndex=3},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6380"},p={Position=UDim2.new(0.319495,0,0.350149,0),Size=UDim2.new(0.787748,0,0.604509,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=10,ZIndex=1,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_2",c="ImageLabel",a={F2R="1168:6381"},p={Position=UDim2.new(0.052221,0,0.330722,0),Size=UDim2.new(0.872149,0,0.669278,0),ZIndex=2,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_3",c="ImageLabel",a={F2R="1168:6382"},p={Position=UDim2.new(0.657097,0,0.419238,0),Size=UDim2.new(0.787748,0,0.604509,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=3,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}},
									{n="Speed_16",c="Frame",a={F2R="T1168:6424v"},p={Position=UDim2.new(0.056268,0,0.059891,0),Size=UDim2.new(0.117181,0,0.883392,0),Visible=false,ZIndex=4},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6425"},p={Position=UDim2.new(0.238083,0,0,0),Size=UDim2.new(0.567213,0,0.402144,0),ZIndex=1,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_2",c="ImageLabel",a={F2R="1168:6426"},p={Position=UDim2.new(0.17136,0,0.413975,0),Size=UDim2.new(0.700681,0,0.496771,0),ZIndex=2,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_3",c="ImageLabel",a={F2R="1168:6427"},p={Position=UDim2.new(0.721876,0,0.780638,0),Size=UDim2.new(0.567213,0,0.402144,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-5,ZIndex=3,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_4",c="ImageLabel",a={F2R="1168:6428"},p={Position=UDim2.new(0.371573,0,0.78064,0),Size=UDim2.new(0.633947,0,0.449458,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=3,ZIndex=4,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_5",c="ImageLabel",a={F2R="1168:6429"},p={Position=UDim2.new(0.688536,0,0.579567,0),Size=UDim2.new(0.600586,0,0.425805,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-6,ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_6",c="ImageLabel",a={F2R="1168:6430"},p={Position=UDim2.new(0.288141,0,0.591392,0),Size=UDim2.new(0.633947,0,0.449458,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=5,ZIndex=6,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_7",c="ImageLabel",a={F2R="1168:6431"},p={Position=UDim2.new(0.738565,0,0.366666,0),Size=UDim2.new(0.600586,0,0.425805,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=7,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_8",c="ImageLabel",a={F2R="1168:6432"},p={Position=UDim2.new(0.304837,0,0.378495,0),Size=UDim2.new(0.600586,0,0.425805,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}}
								}},
								{n="Icon",c="ImageLabel",a={F2R="T1168:6265"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=6,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.317872,0,0.034482,0),Size=UDim2.new(0.284338,0,0.376735,0),ZIndex=7,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="T1168:6266"},p={Position=UDim2.new(0.317872,0,0.021553,0),Size=UDim2.new(0.284338,0,0.376735,0),ZIndex=8,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.606577,0,0.137929,0),Size=UDim2.new(0.124661,0,0.194608,0),ZIndex=9,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="T1168:6267"},p={Position=UDim2.new(0.606577,0,0.125,0),Size=UDim2.new(0.124661,0,0.194608,0),ZIndex=10,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.359975,0,0.284482,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="T1168:6268"},p={Position=UDim2.new(0.359975,0,0.271553,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=12,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=13,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="T1168:6269"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=14,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796386,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="T1168:6270"},p={Position=UDim2.new(0.419186,0,0.783457,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=16,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="T1168:6271"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=17},k={
									{n="Lip",c="Frame",a={F2R="T1168:6272"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1168:6273"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1168:6274"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="T1168:6275"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1168:6276"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="T1168:6277"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="T1168:6278"},p={Position=UDim2.new(0.188131,0,-0.047078,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="T1168:6279"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6280"},p={Position=UDim2.new(0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6281"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6282"},p={Position=UDim2.new(-0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6283"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6284"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6285"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6286"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:6287"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="T1168:6288"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.455081,0,-0.221604,0),Size=UDim2.new(0.419491,0,1.294925,0),ZIndex=2,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="T1168:6290"},p={Position=UDim2.new(0.455081,0,-0.263155,0),Size=UDim2.new(0.419491,0,1.294925,0),ZIndex=3,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="F2R_Shadow_MaxLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.073139,0,-0.221604,0),Size=UDim2.new(0.897858,0,1.294925,0),Visible=false,ZIndex=4,Text="MAX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="MaxLabel",c="TextLabel",a={F2R="T1168:6419"},p={Position=UDim2.new(0.073139,0,-0.263155,0),Size=UDim2.new(0.897858,0,1.294925,0),Visible=false,ZIndex=5,Text="MAX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="T1168:6291"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=19,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="T1168:6291r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="T1168:6292"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="T1168:6293"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=20,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="F2R_Shadow_Template_OpenNow",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.004215,0),Size=UDim2.new(0.988919,0,0.075527,0),Visible=false,ZIndex=7,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Template_OpenNow",c="Frame",a={F2R="T1168:4932"},p={Position=UDim2.new(0.005541,0,0.002262,0),Size=UDim2.new(0.988919,0,0.075527,0),Visible=false,ClipsDescendants=true,ZIndex=8,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#7efcfc")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#1ff9d2")),ColorSequenceKeypoint.new(1,Color3.fromHex("#06db9b"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="T1168:4933",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="T1168:4934"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:4935"},p={Position=UDim2.new(0.044724,0,0.736315,0),Size=UDim2.new(0.012063,0,0.064473,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:4936"},p={Position=UDim2.new(0.209057,0,0.507659,0),Size=UDim2.new(0.013047,0,0.069736,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:4937"},p={Position=UDim2.new(0.275868,0,0.139441,0),Size=UDim2.new(0.017366,0,0.092816,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:4938"},p={Position=UDim2.new(0.112131,0,0.525933,0),Size=UDim2.new(0.017403,0,0.093018,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:4939"},p={Position=UDim2.new(0.524867,0,0.133213,0),Size=UDim2.new(0.020173,0,0.107819,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:4940"},p={Position=UDim2.new(0.562849,0,0.69252,0),Size=UDim2.new(0.027089,0,0.144786,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="T1168:4941"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),ZIndex=3,Image=(IMG["1b4dc353"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="T1168:4942",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.028227,0,-0.237071,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="T1168:4943"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),ZIndex=5,Image=(IMG["1b4dc353"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.388711,0,0.079737,0),Size=UDim2.new(0.191893,0,0.189616,0),ZIndex=6,Text="Open Now!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="T1168:4944"},p={Position=UDim2.new(0.388711,0,0.066808,0),Size=UDim2.new(0.191893,0,0.189616,0),ZIndex=7,Text="Open Now!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.325001,0,0.284475,0),Size=UDim2.new(0.397793,0,0.513953,0),ZIndex=8,Text="INSTANT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=69,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0309,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="T1168:4945"},p={Position=UDim2.new(0.325001,0,0.271546,0),Size=UDim2.new(0.397793,0,0.513953,0),ZIndex=9,Text="INSTANT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=69,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0309,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.330878,0,0.800698,0),Size=UDim2.new(0.376783,0,0.177136,0),ZIndex=10,Text="OPENS YOUR BOX NOW",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=24,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0887,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="T1168:4946"},p={Position=UDim2.new(0.330878,0,0.787769,0),Size=UDim2.new(0.376783,0,0.177136,0),ZIndex=11,Text="OPENS YOUR BOX NOW",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=24,TextScaled=true,TextColor3=Color3.fromHex("#dbfff9"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0887,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="T1168:4947"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=12},k={
									{n="Lip",c="Frame",a={F2R="T1168:4948"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1168:4949"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1168:4950"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="T1168:4951"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1168:4952"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="T1168:4953"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="T1168:4954"},p={Position=UDim2.new(0.182206,0,-0.047078,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="T1168:4955"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4956"},p={Position=UDim2.new(0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4957"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4958"},p={Position=UDim2.new(-0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4959"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4960"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4961"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4962"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:4963"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="T1168:4964"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.449157,0,-0.221604,0),Size=UDim2.new(0.419491,0,1.294925,0),ZIndex=2,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="T1168:4966"},p={Position=UDim2.new(0.449157,0,-0.263155,0),Size=UDim2.new(0.419491,0,1.294925,0),ZIndex=3,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=13,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="T1168:4967"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="T1168:4967r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="T1168:4968"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}}
							}},
							{n="F2R_Shadow_Preview_1",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.004215,0),Size=UDim2.new(0.988919,0,0.075527,0),ZIndex=9,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Preview_1",c="Frame",a={F2R="1168:4740"},p={Position=UDim2.new(0.005541,0,0.002262,0),Size=UDim2.new(0.988919,0,0.075527,0),ClipsDescendants=true,ZIndex=10,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#82fc7e")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#4ef91f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#4ddb06"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:4741",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:4742"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4743"},p={Position=UDim2.new(0.261933,0,0.309644,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4744"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4745"},p={Position=UDim2.new(0.273259,0,0.442557,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4746"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4747"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4748"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="1168:4749"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),ZIndex=3,Image=(IMG["b0ad0c67"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="1168:4750",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.028227,0,-0.237071,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:4751"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),ZIndex=5,Image=(IMG["b0ad0c67"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.269358,0,0.042874,0),Size=UDim2.new(0.284338,0,0.376735,0),ZIndex=6,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="1168:4752"},p={Position=UDim2.new(0.269358,0,0.029945,0),Size=UDim2.new(0.284338,0,0.376735,0),ZIndex=7,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.557258,0,0.137929,0),Size=UDim2.new(0.221307,0,0.194608,0),ZIndex=8,Text="Server Luck!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:4753"},p={Position=UDim2.new(0.557258,0,0.125,0),Size=UDim2.new(0.221307,0,0.194608,0),ZIndex=9,Text="Server Luck!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.360483,0,0.284475,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="1168:4754"},p={Position=UDim2.new(0.360483,0,0.271546,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.566936,0,0.28017,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=12,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:4755"},p={Position=UDim2.new(0.566936,0,0.267241,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=13,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796386,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:4756"},p={Position=UDim2.new(0.419186,0,0.783457,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:4757"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="1168:4758"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:4759"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:4760"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="1168:4761"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:4762"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:4763"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:4764"},p={Position=UDim2.new(0.05934,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:4765"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4766"},p={Position=UDim2.new(0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4767"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4768"},p={Position=UDim2.new(-0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4769"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4770"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4771"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4772"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4773"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:4774"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.326261,0,-0.221604,0),Size=UDim2.new(0.662354,0,1.294925,0),ZIndex=2,Text="149",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:4776"},p={Position=UDim2.new(0.326261,0,-0.263155,0),Size=UDim2.new(0.662354,0,1.294925,0),ZIndex=3,Text="149",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1168:4777"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="1168:4777r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1168:4778"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="1168:4779"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="ChancesButton",c="TextButton",a={F2R="1168:4780"},p={Position=UDim2.new(0.861495,0,0.059891,0),Size=UDim2.new(0.106452,0,0.239564,0),ZIndex=20},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15625,0)}},
									{n="Rectangle 1",c="Frame",a={F2R="1168:4781"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15625,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0385,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rectangle 2",c="Frame",a={F2R="1168:4782"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.90625,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17241,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04248,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
									}},
									{n="Rectangle 3",c="ImageLabel",a={F2R="1168:4783"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.90625,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.313158,0,0.82069,0)},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17241,0)}}
									}},
									{n="Group 1",c="Frame",a={F2R="1168:4784"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(3.815513,0,2.499812,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Sunburst_spin",c="ImageLabel",a={F2R="1168:4786"},p={Position=UDim2.new(-0.386207,0,-1.037503,0),Size=UDim2.new(1.206894,0,3.225004,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
									}},
									{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0,0,0.234375,0),Size=UDim2.new(1,0,0.600528,0),ZIndex=5,Text="ODDS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.233},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1073,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Label",c="TextLabel",a={F2R="1168:4787"},p={Position=UDim2.new(0,0,0.140625,0),Size=UDim2.new(1,0,0.600528,0),ZIndex=6,Text="ODDS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.233},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1073,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1168:4788"},p={Position=UDim2.new(0,0,-0.25,0),Size=UDim2.new(1.420947,0,2.999781,0),Visible=false,ZIndex=7,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}}
							}},
							{n="F2R_Shadow_Preview_2",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.087333,0),Size=UDim2.new(0.988919,0,0.075527,0),ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Preview_2",c="Frame",a={F2R="1168:4789"},p={Position=UDim2.new(0.005541,0,0.085379,0),Size=UDim2.new(0.988919,0,0.075527,0),ClipsDescendants=true,ZIndex=12,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fcda7e")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#f9971f")),ColorSequenceKeypoint.new(1,Color3.fromHex("#db6106"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:4790",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:4791"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4792"},p={Position=UDim2.new(0.420526,0,0.541939,0),Size=UDim2.new(0.0148,0,0.079101,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4793"},p={Position=UDim2.new(0.279436,0,0.24604,0),Size=UDim2.new(0.020234,0,0.108148,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4794"},p={Position=UDim2.new(0.45405,0,0.061336,0),Size=UDim2.new(0.016255,0,0.086879,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4795"},p={Position=UDim2.new(0.332925,0,0.641874,0),Size=UDim2.new(0.014405,0,0.07699,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4796"},p={Position=UDim2.new(0.22743,0,0.785777,0),Size=UDim2.new(0.011508,0,0.061508,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4797"},p={Position=UDim2.new(0.069426,0,0.557031,0),Size=UDim2.new(0.019712,0,0.105356,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="1168:4798"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),ZIndex=3,Image=(IMG["b0ad0c67"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="1168:4799",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.028227,0,-0.237071,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:4800"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),ZIndex=5,Image=(IMG["b0ad0c67"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.370162,0,0.047411,0),Size=UDim2.new(0.085441,0,0.351784,0),ZIndex=6,Text="×4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="1168:4801"},p={Position=UDim2.new(0.370162,0,0.034482,0),Size=UDim2.new(0.085441,0,0.351784,0),ZIndex=7,Text="×4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.457256,0,0.137929,0),Size=UDim2.new(0.221307,0,0.194608,0),ZIndex=8,Text="Server Luck!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:4802"},p={Position=UDim2.new(0.457256,0,0.125,0),Size=UDim2.new(0.221307,0,0.194608,0),ZIndex=9,Text="Server Luck!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.361289,0,0.284482,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="1168:4803"},p={Position=UDim2.new(0.361289,0,0.271553,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.56774,0,0.303879,0),Size=UDim2.new(0.119058,0,0.508961,0),ZIndex=12,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=68,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:4804"},p={Position=UDim2.new(0.56774,0,0.29095,0),Size=UDim2.new(0.119058,0,0.508961,0),ZIndex=13,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=68,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0313,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796386,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:4805"},p={Position=UDim2.new(0.419186,0,0.783457,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#ffefdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:4806"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="1168:4807"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:4808"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:4809"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="1168:4810"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:4811"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:4812"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:4813"},p={Position=UDim2.new(0.03389,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:4814"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4815"},p={Position=UDim2.new(0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4816"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4817"},p={Position=UDim2.new(-0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4818"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4819"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4820"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4821"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4822"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:4823"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.300849,0,-0.221604,0),Size=UDim2.new(0.71387,0,1.294925,0),ZIndex=2,Text="399",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:4825"},p={Position=UDim2.new(0.300849,0,-0.263155,0),Size=UDim2.new(0.71387,0,1.294925,0),ZIndex=3,Text="399",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1168:4826"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="1168:4826r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1168:4827"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="1168:4828"},p={Position=UDim2.new(0.464496,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="ChancesButton",c="TextButton",a={F2R="1168:4833"},p={Position=UDim2.new(0.861495,0,0.059891,0),Size=UDim2.new(0.106452,0,0.239564,0),ZIndex=20},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15625,0)}},
									{n="Rectangle 1",c="Frame",a={F2R="1168:4834"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15625,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0385,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rectangle 2",c="Frame",a={F2R="1168:4835"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.90625,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17241,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04248,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
									}},
									{n="Rectangle 3",c="ImageLabel",a={F2R="1168:4836"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.90625,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.313158,0,0.82069,0)},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17241,0)}}
									}},
									{n="Group 1",c="Frame",a={F2R="1168:4837"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(3.815513,0,2.499812,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Sunburst_spin",c="ImageLabel",a={F2R="1168:4839"},p={Position=UDim2.new(-0.386207,0,-1.037503,0),Size=UDim2.new(1.206894,0,3.225004,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
									}},
									{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0,0,0.234375,0),Size=UDim2.new(1,0,0.600528,0),ZIndex=5,Text="ODDS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.233},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1073,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Label",c="TextLabel",a={F2R="1168:4840"},p={Position=UDim2.new(0,0,0.140625,0),Size=UDim2.new(1,0,0.600528,0),ZIndex=6,Text="ODDS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.233},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1073,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1168:4841"},p={Position=UDim2.new(0,0,-0.25,0),Size=UDim2.new(1.420947,0,2.999781,0),Visible=false,ZIndex=7,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}}
							}},
							{n="F2R_Shadow_Preview_3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.171016,0),Size=UDim2.new(0.988919,0,0.075527,0),ZIndex=13,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Preview_3",c="Frame",a={F2R="1168:4842"},p={Position=UDim2.new(0.005541,0,0.169063,0),Size=UDim2.new(0.988919,0,0.075527,0),ClipsDescendants=true,ZIndex=14,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#d57efc")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#8f1ff9")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5906db"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:4843",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:4844"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4845"},p={Position=UDim2.new(0.192413,0,0.797718,0),Size=UDim2.new(0.026759,0,0.14302,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4846"},p={Position=UDim2.new(0.410717,0,0.720459,0),Size=UDim2.new(0.011592,0,0.061957,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4847"},p={Position=UDim2.new(0.173931,0,0.189682,0),Size=UDim2.new(0.026602,0,0.142181,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4848"},p={Position=UDim2.new(0.537522,0,0.657334,0),Size=UDim2.new(0.024186,0,0.129267,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4849"},p={Position=UDim2.new(0.456419,0,0.408779,0),Size=UDim2.new(0.027417,0,0.146538,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4850"},p={Position=UDim2.new(0.354662,0,0.07157,0),Size=UDim2.new(0.015405,0,0.082335,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="1168:4851"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),ZIndex=3,Image=(IMG["b0ad0c67"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="1168:4852",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.028227,0,-0.237071,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:4853"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),ZIndex=5,Image=(IMG["b0ad0c67"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.370162,0,0.045255,0),Size=UDim2.new(0.084041,0,0.356776,0),ZIndex=6,Text="×8",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=48,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0444,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="1168:4854"},p={Position=UDim2.new(0.370162,0,0.032326,0),Size=UDim2.new(0.084041,0,0.356776,0),ZIndex=7,Text="×8",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=48,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0444,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.456452,0,0.137929,0),Size=UDim2.new(0.221307,0,0.194608,0),ZIndex=8,Text="Server Luck!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:4855"},p={Position=UDim2.new(0.456452,0,0.125,0),Size=UDim2.new(0.221307,0,0.194608,0),ZIndex=9,Text="Server Luck!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.362098,0,0.284482,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="1168:4856"},p={Position=UDim2.new(0.362098,0,0.271553,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.56855,0,0.297411,0),Size=UDim2.new(0.119058,0,0.518945,0),ZIndex=12,Text="8x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=69,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.225},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0309,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:4857"},p={Position=UDim2.new(0.56855,0,0.284482,0),Size=UDim2.new(0.119058,0,0.518945,0),ZIndex=13,Text="8x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=69,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.225},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0309,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796386,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:4858"},p={Position=UDim2.new(0.419186,0,0.783457,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#eedbff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:4859"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="1168:4860"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:4861"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:4862"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="1168:4863"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:4864"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:4865"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:4866"},p={Position=UDim2.new(0.025412,0,-0.047078,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:4867"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4868"},p={Position=UDim2.new(0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4869"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4870"},p={Position=UDim2.new(-0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4871"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4872"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4873"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4874"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4875"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:4876"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.29237,0,-0.221604,0),Size=UDim2.new(0.728589,0,1.294925,0),ZIndex=2,Text="999",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:4878"},p={Position=UDim2.new(0.29237,0,-0.263155,0),Size=UDim2.new(0.728589,0,1.294925,0),ZIndex=3,Text="999",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1168:4879"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="1168:4879r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1168:4880"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="1168:4881"},p={Position=UDim2.new(0.4653,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="ChancesButton",c="TextButton",a={F2R="1168:4886"},p={Position=UDim2.new(0.861495,0,0.059891,0),Size=UDim2.new(0.106452,0,0.239564,0),ZIndex=20},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.15625,0)}},
									{n="Rectangle 1",c="Frame",a={F2R="1168:4887"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#366180"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15625,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0385,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Rectangle 2",c="Frame",a={F2R="1168:4888"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.90625,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17241,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#62b1e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#aadbff"))}),Rotation=-90}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04248,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a3d8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
									}},
									{n="Rectangle 3",c="ImageLabel",a={F2R="1168:4889"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.90625,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#8ccfff"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.313158,0,0.82069,0)},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17241,0)}}
									}},
									{n="Group 1",c="Frame",a={F2R="1168:4890"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(3.815513,0,2.499812,0),Visible=false,ClipsDescendants=true,ZIndex=4},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
										{n="Sunburst_spin",c="ImageLabel",a={F2R="1168:4892"},p={Position=UDim2.new(-0.386207,0,-1.037503,0),Size=UDim2.new(1.206894,0,3.225004,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}}
									}},
									{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0,0,0.234375,0),Size=UDim2.new(1,0,0.600528,0),ZIndex=5,Text="ODDS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.233},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1073,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Label",c="TextLabel",a={F2R="1168:4893"},p={Position=UDim2.new(0,0,0.140625,0),Size=UDim2.new(1,0,0.600528,0),ZIndex=6,Text="ODDS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.233},k={
										{c="UITextSizeConstraint",p={MinTextSize=8}},
										{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1073,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Icon_lean_wiggle",c="ImageLabel",a={F2R="1168:4894"},p={Position=UDim2.new(0,0,-0.25,0),Size=UDim2.new(1.420947,0,2.999781,0),Visible=false,ZIndex=7,Image=(IMG["caf49ce0"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}}
							}},
							{n="F2R_Shadow_Preview_4",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.254699,0),Size=UDim2.new(0.988919,0,0.075527,0),ZIndex=15,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Preview_4",c="Frame",a={F2R="1168:6080"},p={Position=UDim2.new(0.005541,0,0.252746,0),Size=UDim2.new(0.988919,0,0.075527,0),ClipsDescendants=true,ZIndex=16,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd45f")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#bf9114"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:6081",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:6082"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6083"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6084"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6085"},p={Position=UDim2.new(0.273259,0,0.442565,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6086"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6087"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6088"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="1168:6089"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["a4a554c0"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="1168:6090",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:6091"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.329077,0,0.042874,0),Size=UDim2.new(0.284338,0,0.376735,0),ZIndex=6,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="1168:6092"},p={Position=UDim2.new(0.329077,0,0.029945,0),Size=UDim2.new(0.284338,0,0.376735,0),ZIndex=7,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.617782,0,0.137929,0),Size=UDim2.new(0.10225,0,0.194608,0),ZIndex=8,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:6093"},p={Position=UDim2.new(0.617782,0,0.125,0),Size=UDim2.new(0.10225,0,0.194608,0),ZIndex=9,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.359975,0,0.284482,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="1168:6094"},p={Position=UDim2.new(0.359975,0,0.271553,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=12,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:6095"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=13,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796393,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:6096"},p={Position=UDim2.new(0.419186,0,0.783464,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:6097"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="1168:6098"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:6099"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:6100"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="1168:6101"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:6102"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:6103"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:6104"},p={Position=UDim2.new(0.188131,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:6105"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6106"},p={Position=UDim2.new(0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6107"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6108"},p={Position=UDim2.new(-0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6109"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6110"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6111"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6112"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6113"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:6114"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.455081,0,-0.221604,0),Size=UDim2.new(0.419491,0,1.294925,0),ZIndex=2,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:6116"},p={Position=UDim2.new(0.455081,0,-0.263155,0),Size=UDim2.new(0.419491,0,1.294925,0),ZIndex=3,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1168:6117"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="1168:6117r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1168:6118"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="1168:6119"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="ImageStack",c="Frame",a={F2R="1168:6120"},p={Position=UDim2.new(0.054627,0,0.179673,0),Size=UDim2.new(0.120458,0,0.643828,0),ZIndex=20},k={
									{n="Cash_2",c="Frame",a={F2R="1168:6120c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6121"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}}
								}}
							}},
							{n="F2R_Shadow_Preview_5",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.338382,0),Size=UDim2.new(0.988919,0,0.075527,0),ZIndex=17,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Preview_5",c="Frame",a={F2R="1168:6122"},p={Position=UDim2.new(0.005541,0,0.336429,0),Size=UDim2.new(0.988919,0,0.075527,0),ClipsDescendants=true,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd45f")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#bf9114"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:6123",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:6124"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6125"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6126"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6127"},p={Position=UDim2.new(0.273259,0,0.442565,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6128"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6129"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6130"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="1168:6131"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["a4a554c0"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="1168:6132",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:6133"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.426424,0,0.042874,0),Size=UDim2.new(0.089644,0,0.376735,0),ZIndex=6,Text="×4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="1168:6134"},p={Position=UDim2.new(0.426424,0,0.029945,0),Size=UDim2.new(0.089644,0,0.376735,0),ZIndex=7,Text="×4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.520435,0,0.137929,0),Size=UDim2.new(0.10225,0,0.194608,0),ZIndex=8,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:6135"},p={Position=UDim2.new(0.520435,0,0.125,0),Size=UDim2.new(0.10225,0,0.194608,0),ZIndex=9,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.343167,0,0.284482,0),Size=UDim2.new(0.119058,0,0.543896,0),ZIndex=10,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="1168:6136"},p={Position=UDim2.new(0.343167,0,0.271553,0),Size=UDim2.new(0.119058,0,0.543896,0),ZIndex=11,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.128863,0,0.551375,0),ZIndex=12,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:6137"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.128863,0,0.551375,0),ZIndex=13,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796393,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:6138"},p={Position=UDim2.new(0.419186,0,0.783464,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:6139"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="1168:6140"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:6141"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:6142"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="1168:6143"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:6144"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:6145"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:6146"},p={Position=UDim2.new(0.140294,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:6147"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6148"},p={Position=UDim2.new(0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6149"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6150"},p={Position=UDim2.new(-0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6151"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6152"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6153"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6154"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6155"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:6156"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.407245,0,-0.221604,0),Size=UDim2.new(0.515164,0,1.294925,0),ZIndex=2,Text="49",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:6158"},p={Position=UDim2.new(0.407245,0,-0.263155,0),Size=UDim2.new(0.515164,0,1.294925,0),ZIndex=3,Text="49",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1168:6159"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="1168:6159r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1168:6160"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="1168:6161"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="ImageStack",c="Frame",a={F2R="1168:6162"},p={Position=UDim2.new(0.046222,0,0.134755,0),Size=UDim2.new(0.137267,0,0.733665,0),ZIndex=20},k={
									{n="Cash_4",c="Frame",a={F2R="1168:6162c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6163"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["765a8148"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}}
								}}
							}},
							{n="F2R_Shadow_Preview_6",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.422066,0),Size=UDim2.new(0.988919,0,0.075527,0),ZIndex=19,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Preview_6",c="Frame",a={F2R="1168:6164"},p={Position=UDim2.new(0.005541,0,0.420112,0),Size=UDim2.new(0.988919,0,0.075527,0),ClipsDescendants=true,ZIndex=20,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd45f")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#bf9114"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:6165",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:6166"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6167"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6168"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6169"},p={Position=UDim2.new(0.273259,0,0.442565,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6170"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6171"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6172"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="1168:6173"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["a4a554c0"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="1168:6174",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:6175"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.427125,0,0.042874,0),Size=UDim2.new(0.088243,0,0.376735,0),ZIndex=6,Text="×8",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="1168:6176"},p={Position=UDim2.new(0.427125,0,0.029945,0),Size=UDim2.new(0.088243,0,0.376735,0),ZIndex=7,Text="×8",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.519735,0,0.137929,0),Size=UDim2.new(0.10225,0,0.194608,0),ZIndex=8,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:6177"},p={Position=UDim2.new(0.519735,0,0.125,0),Size=UDim2.new(0.10225,0,0.194608,0),ZIndex=9,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.336163,0,0.284482,0),Size=UDim2.new(0.126061,0,0.543896,0),ZIndex=10,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="1168:6178"},p={Position=UDim2.new(0.336163,0,0.271553,0),Size=UDim2.new(0.126061,0,0.543896,0),ZIndex=11,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.126061,0,0.551375,0),ZIndex=12,Text="8x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:6179"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.126061,0,0.551375,0),ZIndex=13,Text="8x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796393,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:6180"},p={Position=UDim2.new(0.419186,0,0.783464,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:6181"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="1168:6182"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:6183"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:6184"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="1168:6185"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:6186"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:6187"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:6188"},p={Position=UDim2.new(0.147653,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:6189"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6190"},p={Position=UDim2.new(0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6191"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6192"},p={Position=UDim2.new(-0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6193"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6194"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6195"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6196"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6197"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:6198"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.414604,0,-0.221604,0),Size=UDim2.new(0.500445,0,1.294925,0),ZIndex=2,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:6200"},p={Position=UDim2.new(0.414604,0,-0.263155,0),Size=UDim2.new(0.500445,0,1.294925,0),ZIndex=3,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1168:6201"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="1168:6201r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1168:6202"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="1168:6203"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="ImageStack",c="Frame",a={F2R="1168:6204"},p={Position=UDim2.new(0.039219,0,0.097323,0),Size=UDim2.new(0.151273,0,0.808528,0),ZIndex=20},k={
									{n="Cash_8",c="Frame",a={F2R="1168:6204c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6205"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["f53d7292"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}}
								}}
							}},
							{n="F2R_Shadow_Preview_7",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.505749,0),Size=UDim2.new(0.988919,0,0.075527,0),ZIndex=21,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Preview_7",c="Frame",a={F2R="1168:6206"},p={Position=UDim2.new(0.005541,0,0.503795,0),Size=UDim2.new(0.988919,0,0.075527,0),ClipsDescendants=true,ZIndex=22,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd45f")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#bf9114"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:6207",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:6208"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6209"},p={Position=UDim2.new(0.261933,0,0.309651,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6210"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6211"},p={Position=UDim2.new(0.273259,0,0.442565,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6212"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6213"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6214"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="1168:6215"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["a4a554c0"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="1168:6216",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:6217"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["a4a554c0"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.415219,0,0.042874,0),Size=UDim2.new(0.112054,0,0.376735,0),ZIndex=6,Text="×16",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="1168:6218"},p={Position=UDim2.new(0.415219,0,0.029945,0),Size=UDim2.new(0.112054,0,0.376735,0),ZIndex=7,Text="×16",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.531641,0,0.137929,0),Size=UDim2.new(0.10225,0,0.194608,0),ZIndex=8,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:6219"},p={Position=UDim2.new(0.531641,0,0.125,0),Size=UDim2.new(0.10225,0,0.194608,0),ZIndex=9,Text="Cash!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.360483,0,0.284482,0),Size=UDim2.new(0.10225,0,0.543896,0),Visible=false,ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="1168:6220"},p={Position=UDim2.new(0.360483,0,0.271553,0),Size=UDim2.new(0.10225,0,0.543896,0),Visible=false,ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.43351,0,0.28017,0),Size=UDim2.new(0.161078,0,0.551375,0),ZIndex=12,Text="16x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:6221"},p={Position=UDim2.new(0.43351,0,0.267241,0),Size=UDim2.new(0.161078,0,0.551375,0),ZIndex=13,Text="16x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796393,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:6222"},p={Position=UDim2.new(0.419186,0,0.783464,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:6223"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="1168:6224"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:6225"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:6226"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="1168:6227"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:6228"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:6229"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:6230"},p={Position=UDim2.new(0.05934,0,-0.047051,0),Size=UDim2.new(0.239515,0,0.886664,0),Visible=false,ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:6231"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6232"},p={Position=UDim2.new(0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6233"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6234"},p={Position=UDim2.new(-0.05245,0,0.110956,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6235"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6236"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6237"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6238"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6239"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:6240"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.073139,0,-0.221604,0),Size=UDim2.new(0.897858,0,1.294925,0),ZIndex=2,Text="MAX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:6242"},p={Position=UDim2.new(0.073139,0,-0.263155,0),Size=UDim2.new(0.897858,0,1.294925,0),ZIndex=3,Text="MAX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1168:6244"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="1168:6244r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1168:6245"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="1168:6246"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),Visible=false,ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="ImageStack",c="Frame",a={F2R="1168:6247"},p={Position=UDim2.new(0.009805,0,0.09459,0),Size=UDim2.new(0.210102,0,0.813994,0),ZIndex=20},k={
									{n="Cash_16",c="Frame",a={F2R="1168:6247c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6248"},p={Position=UDim2.new(0.197474,0,0.501476,0),Size=UDim2.new(0.464047,0,0.640182,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=1,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_2",c="ImageLabel",a={F2R="1168:6249"},p={Position=UDim2.new(0.769797,0,0.469471,0),Size=UDim2.new(0.464047,0,0.640182,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-7,ZIndex=2,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_3",c="ImageLabel",a={F2R="1168:6250"},p={Position=UDim2.new(0.251613,0,0,0),Size=UDim2.new(0.433113,0,0.597508,0),ZIndex=3,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_4",c="ImageLabel",a={F2R="1168:6251"},p={Position=UDim2.new(0.197473,0,0.07469,0),Size=UDim2.new(0.587793,0,0.810899,0),ZIndex=4,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_5",c="ImageLabel",a={F2R="1168:6252"},p={Position=UDim2.new(0.831661,0,0.693537,0),Size=UDim2.new(0.386707,0,0.533487,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=5,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_6",c="ImageLabel",a={F2R="1168:6253"},p={Position=UDim2.new(0.236143,0,0.714879,0),Size=UDim2.new(0.386707,0,0.533487,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=6,ZIndex=6,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}}
								}}
							}},
							{n="F2R_Shadow_Preview_8",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.589432,0),Size=UDim2.new(0.988919,0,0.075527,0),ZIndex=23,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Preview_8",c="Frame",a={F2R="1168:6254"},p={Position=UDim2.new(0.005541,0,0.587478,0),Size=UDim2.new(0.988919,0,0.075527,0),ClipsDescendants=true,ZIndex=24,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6a9fe2")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a76d6")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2059a0"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:6255",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:6256"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6257"},p={Position=UDim2.new(0.261933,0,0.309644,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6258"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6259"},p={Position=UDim2.new(0.273259,0,0.442557,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6260"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6261"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6262"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="1168:6263"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["3416a49c"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="1168:6264",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:6265"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.317872,0,0.042874,0),Size=UDim2.new(0.284338,0,0.376735,0),ZIndex=6,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="1168:6266"},p={Position=UDim2.new(0.317872,0,0.029945,0),Size=UDim2.new(0.284338,0,0.376735,0),ZIndex=7,Text="DOUBLE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.606577,0,0.137929,0),Size=UDim2.new(0.124661,0,0.194608,0),ZIndex=8,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:6267"},p={Position=UDim2.new(0.606577,0,0.125,0),Size=UDim2.new(0.124661,0,0.194608,0),ZIndex=9,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.359975,0,0.284482,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="1168:6268"},p={Position=UDim2.new(0.359975,0,0.271553,0),Size=UDim2.new(0.10225,0,0.543896,0),ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=12,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:6269"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.120458,0,0.551375,0),ZIndex=13,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796386,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:6270"},p={Position=UDim2.new(0.419186,0,0.783457,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:6271"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="1168:6272"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:6273"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:6274"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="1168:6275"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:6276"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:6277"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:6278"},p={Position=UDim2.new(0.188131,0,-0.047078,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:6279"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6280"},p={Position=UDim2.new(0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6281"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6282"},p={Position=UDim2.new(-0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6283"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6284"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6285"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6286"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6287"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:6288"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.455081,0,-0.221604,0),Size=UDim2.new(0.419491,0,1.294925,0),ZIndex=2,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:6290"},p={Position=UDim2.new(0.455081,0,-0.263155,0),Size=UDim2.new(0.419491,0,1.294925,0),ZIndex=3,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1168:6291"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="1168:6291r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1168:6292"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="1168:6293"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="ImageStack",c="Frame",a={F2R="1168:6294"},p={Position=UDim2.new(0.054627,0,0.179673,0),Size=UDim2.new(0.120458,0,0.643828,0),ZIndex=20},k={
									{n="Speed_2",c="Frame",a={F2R="1168:6294c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6295"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}}
								}}
							}},
							{n="F2R_Shadow_Preview_9",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.673115,0),Size=UDim2.new(0.988919,0,0.075527,0),ZIndex=25,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Preview_9",c="Frame",a={F2R="1168:6296"},p={Position=UDim2.new(0.005541,0,0.671161,0),Size=UDim2.new(0.988919,0,0.075527,0),ClipsDescendants=true,ZIndex=26,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6a9fe2")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a76d6")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2059a0"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:6297",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:6298"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6299"},p={Position=UDim2.new(0.261933,0,0.309644,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6300"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6301"},p={Position=UDim2.new(0.273259,0,0.442557,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6302"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6303"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6304"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="1168:6305"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["3416a49c"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="1168:6306",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:6307"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.415219,0,0.042874,0),Size=UDim2.new(0.089644,0,0.376735,0),ZIndex=6,Text="×4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="1168:6308"},p={Position=UDim2.new(0.415219,0,0.029945,0),Size=UDim2.new(0.089644,0,0.376735,0),ZIndex=7,Text="×4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.50923,0,0.137929,0),Size=UDim2.new(0.124661,0,0.194608,0),ZIndex=8,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:6309"},p={Position=UDim2.new(0.50923,0,0.125,0),Size=UDim2.new(0.124661,0,0.194608,0),ZIndex=9,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.343167,0,0.284482,0),Size=UDim2.new(0.119058,0,0.543896,0),ZIndex=10,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="1168:6310"},p={Position=UDim2.new(0.343167,0,0.271553,0),Size=UDim2.new(0.119058,0,0.543896,0),ZIndex=11,Text="2x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.128863,0,0.551375,0),ZIndex=12,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:6311"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.128863,0,0.551375,0),ZIndex=13,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796386,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:6312"},p={Position=UDim2.new(0.419186,0,0.783457,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:6313"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="1168:6314"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:6315"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:6316"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="1168:6317"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:6318"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:6319"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:6320"},p={Position=UDim2.new(0.140294,0,-0.047078,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:6321"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6322"},p={Position=UDim2.new(0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6323"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6324"},p={Position=UDim2.new(-0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6325"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6326"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6327"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6328"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6329"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:6330"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.407245,0,-0.221604,0),Size=UDim2.new(0.515164,0,1.294925,0),ZIndex=2,Text="49",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:6332"},p={Position=UDim2.new(0.407245,0,-0.263155,0),Size=UDim2.new(0.515164,0,1.294925,0),ZIndex=3,Text="49",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1168:6333"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="1168:6333r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1168:6334"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="1168:6335"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="ImageStack",c="Frame",a={F2R="1168:6336"},p={Position=UDim2.new(0.059239,0,0.134755,0),Size=UDim2.new(0.111229,0,0.733665,0),ZIndex=20},k={
									{n="Speed_4",c="Frame",a={F2R="1168:6336c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6337"},p={Position=UDim2.new(0.389735,0,0.419092,0),Size=UDim2.new(0.915843,0,0.742122,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=1,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_2",c="ImageLabel",a={F2R="1168:6338"},p={Position=UDim2.new(0.572919,0,0.602151,0),Size=UDim2.new(0.915843,0,0.742122,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-4,ZIndex=2,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}}
								}}
							}},
							{n="F2R_Shadow_Preview_10",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.756798,0),Size=UDim2.new(0.988919,0,0.075527,0),ZIndex=27,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Preview_10",c="Frame",a={F2R="1168:6339"},p={Position=UDim2.new(0.005541,0,0.754845,0),Size=UDim2.new(0.988919,0,0.075527,0),ClipsDescendants=true,ZIndex=28,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6a9fe2")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a76d6")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2059a0"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:6340",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:6341"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6342"},p={Position=UDim2.new(0.261933,0,0.309644,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6343"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6344"},p={Position=UDim2.new(0.273259,0,0.442557,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6345"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6346"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6347"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="1168:6348"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["3416a49c"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="1168:6349",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:6350"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.415919,0,0.042874,0),Size=UDim2.new(0.088243,0,0.376735,0),ZIndex=6,Text="×8",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="1168:6351"},p={Position=UDim2.new(0.415919,0,0.029945,0),Size=UDim2.new(0.088243,0,0.376735,0),ZIndex=7,Text="×8",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.508529,0,0.137929,0),Size=UDim2.new(0.124661,0,0.194608,0),ZIndex=8,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:6352"},p={Position=UDim2.new(0.508529,0,0.125,0),Size=UDim2.new(0.124661,0,0.194608,0),ZIndex=9,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.336163,0,0.284482,0),Size=UDim2.new(0.126061,0,0.543896,0),ZIndex=10,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="1168:6353"},p={Position=UDim2.new(0.336163,0,0.271553,0),Size=UDim2.new(0.126061,0,0.543896,0),ZIndex=11,Text="4x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.567275,0,0.28017,0),Size=UDim2.new(0.126061,0,0.551375,0),ZIndex=12,Text="8x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:6354"},p={Position=UDim2.new(0.567275,0,0.267241,0),Size=UDim2.new(0.126061,0,0.551375,0),ZIndex=13,Text="8x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796386,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:6355"},p={Position=UDim2.new(0.419186,0,0.783457,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:6356"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="1168:6357"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:6358"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:6359"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="1168:6360"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:6361"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:6362"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:6363"},p={Position=UDim2.new(0.147653,0,-0.047078,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:6364"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6365"},p={Position=UDim2.new(0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6366"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6367"},p={Position=UDim2.new(-0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6368"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6369"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6370"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6371"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6372"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:6373"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.414604,0,-0.221604,0),Size=UDim2.new(0.500445,0,1.294925,0),ZIndex=2,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:6375"},p={Position=UDim2.new(0.414604,0,-0.263155,0),Size=UDim2.new(0.500445,0,1.294925,0),ZIndex=3,Text="99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1168:6376"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="1168:6376r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1168:6377"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="1168:6378"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="ImageStack",c="Frame",a={F2R="1168:6379"},p={Position=UDim2.new(0.056816,0,0.097323,0),Size=UDim2.new(0.116086,0,0.808528,0),ZIndex=20},k={
									{n="Speed_8",c="Frame",a={F2R="1168:6379c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6380"},p={Position=UDim2.new(0.319495,0,0.350149,0),Size=UDim2.new(0.787748,0,0.604509,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=10,ZIndex=1,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_2",c="ImageLabel",a={F2R="1168:6381"},p={Position=UDim2.new(0.052221,0,0.330722,0),Size=UDim2.new(0.872149,0,0.669278,0),ZIndex=2,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_3",c="ImageLabel",a={F2R="1168:6382"},p={Position=UDim2.new(0.657097,0,0.419238,0),Size=UDim2.new(0.787748,0,0.604509,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=3,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}}
								}}
							}},
							{n="F2R_Shadow_Preview_11",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.840481,0),Size=UDim2.new(0.988919,0,0.075527,0),ZIndex=29,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Preview_11",c="Frame",a={F2R="1168:6383"},p={Position=UDim2.new(0.005541,0,0.838528,0),Size=UDim2.new(0.988919,0,0.075527,0),ClipsDescendants=true,ZIndex=30,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6a9fe2")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a76d6")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2059a0"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:6384",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:6385"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6386"},p={Position=UDim2.new(0.261933,0,0.309644,0),Size=UDim2.new(0.011292,0,0.060355,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6387"},p={Position=UDim2.new(0.489374,0,0.389838,0),Size=UDim2.new(0.012019,0,0.064241,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6388"},p={Position=UDim2.new(0.273259,0,0.442557,0),Size=UDim2.new(0.019638,0,0.104959,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6389"},p={Position=UDim2.new(0.136314,0,0.642271,0),Size=UDim2.new(0.015833,0,0.084626,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6390"},p={Position=UDim2.new(0.225291,0,0.538405,0),Size=UDim2.new(0.013559,0,0.072468,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:6391"},p={Position=UDim2.new(0.226582,0,0.121803,0),Size=UDim2.new(0.024624,0,0.13161,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="1168:6392"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),Visible=false,ZIndex=3,Image=(IMG["3416a49c"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="1168:6393",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.006111,0,-0.144966,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:6394"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),Visible=false,ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_TitleMult",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.404014,0,0.042874,0),Size=UDim2.new(0.112054,0,0.376735,0),ZIndex=6,Text="×16",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="TitleMult",c="TextLabel",a={F2R="1168:6395"},p={Position=UDim2.new(0.404014,0,0.029945,0),Size=UDim2.new(0.112054,0,0.376735,0),ZIndex=7,Text="×16",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=50,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.227},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fffb7a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b8ff2e"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0426,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.520435,0,0.137929,0),Size=UDim2.new(0.124661,0,0.194608,0),ZIndex=8,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:6396"},p={Position=UDim2.new(0.520435,0,0.125,0),Size=UDim2.new(0.124661,0,0.194608,0),ZIndex=9,Text="Speed!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0819,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_GainFrom",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.360483,0,0.284482,0),Size=UDim2.new(0.10225,0,0.543896,0),Visible=false,ZIndex=10,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="GainFrom",c="TextLabel",a={F2R="1168:6397"},p={Position=UDim2.new(0.360483,0,0.271553,0),Size=UDim2.new(0.10225,0,0.543896,0),Visible=false,ZIndex=11,Text="1x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=73,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0292,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.43351,0,0.28017,0),Size=UDim2.new(0.161078,0,0.551375,0),ZIndex=12,Text="16x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:6398"},p={Position=UDim2.new(0.43351,0,0.267241,0),Size=UDim2.new(0.161078,0,0.551375,0),ZIndex=13,Text="16x",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=74,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0288,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.419186,0,0.796386,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=14,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:6399"},p={Position=UDim2.new(0.419186,0,0.783457,0),Size=UDim2.new(0.201698,0,0.184624,0),ZIndex=15,Text="30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#e3ffdb"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:6400"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="1168:6401"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:6402"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:6403"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="1168:6404"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:6405"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:6406"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:6407"},p={Position=UDim2.new(0.05934,0,-0.047078,0),Size=UDim2.new(0.239515,0,0.886664,0),Visible=false,ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:6408"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6409"},p={Position=UDim2.new(0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6410"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6411"},p={Position=UDim2.new(-0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6412"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6413"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6414"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6415"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:6416"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:6417"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.073139,0,-0.221604,0),Size=UDim2.new(0.897858,0,1.294925,0),ZIndex=2,Text="MAX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:6419"},p={Position=UDim2.new(0.073139,0,-0.263155,0),Size=UDim2.new(0.897858,0,1.294925,0),ZIndex=3,Text="MAX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=17,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1168:6421"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=18,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="1168:6421r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1168:6422"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainArrow",c="ImageLabel",a={F2R="1168:6423"},p={Position=UDim2.new(0.463687,0,0.356741,0),Size=UDim2.new(0.091978,0,0.441696,0),Visible=false,ZIndex=19,Image=(IMG["gainarro"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="ImageStack",c="Frame",a={F2R="1168:6424"},p={Position=UDim2.new(0.056268,0,0.059891,0),Size=UDim2.new(0.117181,0,0.883392,0),ZIndex=20},k={
									{n="Speed_16",c="Frame",a={F2R="1168:6424c"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
										{n="Img_1",c="ImageLabel",a={F2R="1168:6425"},p={Position=UDim2.new(0.238083,0,0,0),Size=UDim2.new(0.567213,0,0.402144,0),ZIndex=1,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_2",c="ImageLabel",a={F2R="1168:6426"},p={Position=UDim2.new(0.17136,0,0.413975,0),Size=UDim2.new(0.700681,0,0.496771,0),ZIndex=2,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_3",c="ImageLabel",a={F2R="1168:6427"},p={Position=UDim2.new(0.721876,0,0.780638,0),Size=UDim2.new(0.567213,0,0.402144,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-5,ZIndex=3,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_4",c="ImageLabel",a={F2R="1168:6428"},p={Position=UDim2.new(0.371573,0,0.78064,0),Size=UDim2.new(0.633947,0,0.449458,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=3,ZIndex=4,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_5",c="ImageLabel",a={F2R="1168:6429"},p={Position=UDim2.new(0.688536,0,0.579567,0),Size=UDim2.new(0.600586,0,0.425805,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-6,ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_6",c="ImageLabel",a={F2R="1168:6430"},p={Position=UDim2.new(0.288141,0,0.591392,0),Size=UDim2.new(0.633947,0,0.449458,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=5,ZIndex=6,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_7",c="ImageLabel",a={F2R="1168:6431"},p={Position=UDim2.new(0.738565,0,0.366666,0),Size=UDim2.new(0.600586,0,0.425805,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=7,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
										{n="Img_8",c="ImageLabel",a={F2R="1168:6432"},p={Position=UDim2.new(0.304837,0,0.378495,0),Size=UDim2.new(0.600586,0,0.425805,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}}
									}}
								}}
							}},
							{n="F2R_Shadow_Preview_12",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.924164,0),Size=UDim2.new(0.988919,0,0.075527,0),ZIndex=31,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}}
							}},
							{n="Preview_12",c="Frame",a={F2R="1168:4932"},p={Position=UDim2.new(0.005541,0,0.922211,0),Size=UDim2.new(0.988919,0,0.075527,0),ClipsDescendants=true,ZIndex=32,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05172,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#7efcfc")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#1ff9d2")),ColorSequenceKeypoint.new(1,Color3.fromHex("#06db9b"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01724,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:4933",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.123974,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:4934"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4935"},p={Position=UDim2.new(0.044724,0,0.736315,0),Size=UDim2.new(0.012063,0,0.064473,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4936"},p={Position=UDim2.new(0.209057,0,0.507659,0),Size=UDim2.new(0.013047,0,0.069736,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4937"},p={Position=UDim2.new(0.275868,0,0.139441,0),Size=UDim2.new(0.017366,0,0.092816,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4938"},p={Position=UDim2.new(0.112131,0,0.525933,0),Size=UDim2.new(0.017403,0,0.093018,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4939"},p={Position=UDim2.new(0.524867,0,0.133213,0),Size=UDim2.new(0.020173,0,0.107819,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:4940"},p={Position=UDim2.new(0.562849,0,0.69252,0),Size=UDim2.new(0.027089,0,0.144786,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Watermark",c="ImageLabel",a={F2R="1168:4941"},p={Position=UDim2.new(-0.048389,0,-0.215518,0),Size=UDim2.new(0.306452,0,1.637929,0),ZIndex=3,Image=(IMG["1b4dc353"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Fit}},
								{n="Rays",c="ImageLabel",a={F2R="1168:4942",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.028227,0,-0.237071,0),Size=UDim2.new(0.241935,0,1.293099,0),ZIndex=4,Image=(IMG["799494ab"] or ""),ImageTransparency=0.5,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:4943"},p={Position=UDim2.new(-0.029032,0,0.068964,0),Size=UDim2.new(0.161291,0,0.862071,0),ZIndex=5,Image=(IMG["1b4dc353"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.388711,0,0.079737,0),Size=UDim2.new(0.191893,0,0.189616,0),ZIndex=6,Text="Open Now!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:4944"},p={Position=UDim2.new(0.388711,0,0.066808,0),Size=UDim2.new(0.191893,0,0.189616,0),ZIndex=7,Text="Open Now!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0852,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.325001,0,0.284475,0),Size=UDim2.new(0.397793,0,0.513953,0),ZIndex=8,Text="INSTANT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=69,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0309,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:4945"},p={Position=UDim2.new(0.325001,0,0.271546,0),Size=UDim2.new(0.397793,0,0.513953,0),ZIndex=9,Text="INSTANT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=69,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.213},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff27a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffb21a"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0309,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_Effect",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.330878,0,0.800698,0),Size=UDim2.new(0.376783,0,0.177136,0),ZIndex=10,Text="OPENS YOUR BOX NOW",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=24,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0887,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Effect",c="TextLabel",a={F2R="1168:4946"},p={Position=UDim2.new(0.330878,0,0.787769,0),Size=UDim2.new(0.376783,0,0.177136,0),ZIndex=11,Text="OPENS YOUR BOX NOW",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=24,TextScaled=true,TextColor3=Color3.fromHex("#dbfff9"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.202},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0887,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:4947"},p={Position=UDim2.new(0.788709,0,0.465518,0),Size=UDim2.new(0.190323,0,0.497844,0),ZIndex=12},k={
									{n="Lip",c="Frame",a={F2R="1168:4948"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05728,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:4949"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874998,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:4950"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.389979,0,0.910679,0)}},
										{n="Rim",c="Frame",a={F2R="1168:4951"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15419,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:4952"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15946,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:4953"},p={Position=UDim2.new(0,0,0.194442,0),Size=UDim2.new(1,0,0.625011,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:4954"},p={Position=UDim2.new(0.182206,0,-0.047078,0),Size=UDim2.new(0.239515,0,0.886664,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:4955"},p={Position=UDim2.new(0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4956"},p={Position=UDim2.new(0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4957"},p={Position=UDim2.new(0,0,0.133447,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4958"},p={Position=UDim2.new(-0.05245,0,0.110925,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4959"},p={Position=UDim2.new(-0.075004,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4960"},p={Position=UDim2.new(-0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4961"},p={Position=UDim2.new(0,0,-0.01656,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4962"},p={Position=UDim2.new(0.05245,0,0.005962,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:4963"},p={Position=UDim2.new(0,0,0.163437,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:4964"},p={Position=UDim2.new(0,0,0.058444,0),Size=UDim2.new(1,0,0.883113,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.449157,0,-0.221604,0),Size=UDim2.new(0.419491,0,1.294925,0),ZIndex=2,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:4966"},p={Position=UDim2.new(0.449157,0,-0.263155,0),Size=UDim2.new(0.419491,0,1.294925,0),ZIndex=3,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=54,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.215},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0258,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="F2R_Shadow_GiftButton",c="Frame",a={F2R=""},p={Position=UDim2.new(0.558604,0,0.491376,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=13,BackgroundColor3=Color3.fromHex("#2a0928"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1168:4967"},p={Position=UDim2.new(0.558604,0,0.474135,0),Size=UDim2.new(0.096774,0,0.517241,0),Visible=false,ZIndex=14,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UICorner",p={CornerRadius=UDim.new(0.11667,0)}},
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff8bea")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c42db8"))}),Rotation=90}},
									{c="UIStroke",p={Color=Color3.fromHex("#370b34"),Thickness=0.025,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
									{n="Rim",c="Frame",a={F2R="1168:4967r"},p={Position=UDim2.new(0.024996,0,0.024996,0),Size=UDim2.new(0.950008,0,0.950008,0),ZIndex=1},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.0965,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05488,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1168:4968"},p={Position=UDim2.new(0.139989,0,0.120001,0),Size=UDim2.new(0.719992,0,0.719992,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}}
							}}
						}}
					}},
					{n="CashSection",c="Frame",a={F2R="sec_cash"},p={Position=UDim2.new(0.019776,0,0.707078,0),Size=UDim2.new(0.960449,0,0.167192,0),ZIndex=8},k={
						{n="F2R_Shadow_SectionTitle",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.405348,0,0.013283,0),Size=UDim2.new(0.197276,0,0.041312,0),ZIndex=1,Text="BUY CASH",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.012},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.071,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="SectionTitle",c="TextLabel",a={F2R="1168:5228"},p={Position=UDim2.new(0.405348,0,0.010932,0),Size=UDim2.new(0.197276,0,0.041312,0),ZIndex=2,Text="BUY CASH",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.012},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.071,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="SectionIconL",c="ImageLabel",a={F2R="1168:5229"},p={Position=UDim2.new(0.339096,0,0.005445,0),Size=UDim2.new(0.055214,0,0.054866,0),ClipsDescendants=true,ZIndex=3,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SectionIconR",c="ImageLabel",a={F2R="1168:5230"},p={Position=UDim2.new(0.605693,0,0.005445,0),Size=UDim2.new(0.055214,0,0.054866,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Grid",c="Frame",a={F2R="g_cash"},p={Position=UDim2.new(0.00548,0,0.076017,0),Size=UDim2.new(0.988252,0,0.269546,0),ZIndex=5},k={
							{n="F2R_Shadow_Template",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005545,0,0.037652,0),Size=UDim2.new(0.316866,0,0.959596,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}}
							}},
							{n="Template",c="Frame",a={F2R="T1168:5305"},p={Position=UDim2.new(0.005545,0,0.020202,0),Size=UDim2.new(0.316866,0,0.959596,0),Visible=false,ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#8cdb75")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#5bcb3a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#44982c"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01212,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="T1168:5306",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.072449,0,0.087158,0)}},
								{n="Sparkles",c="Frame",a={F2R="T1168:5307"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.55,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5308"},p={Position=UDim2.new(0.05554,0,0.368297,0),Size=UDim2.new(0.024718,0,0.054067,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5309"},p={Position=UDim2.new(0.488367,0,0.320182,0),Size=UDim2.new(0.022973,0,0.050249,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5310"},p={Position=UDim2.new(0.1165,0,0.567952,0),Size=UDim2.new(0.017163,0,0.037541,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5311"},p={Position=UDim2.new(0.091908,0,0.353617,0),Size=UDim2.new(0.021914,0,0.047933,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5312"},p={Position=UDim2.new(0.369356,0,0.525215,0),Size=UDim2.new(0.016835,0,0.036823,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5313"},p={Position=UDim2.new(0.325178,0,0.544191,0),Size=UDim2.new(0.011729,0,0.025656,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="T1168:5314",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.332493,0,-0.296968,0),Size=UDim2.new(0.957178,0,1.151516,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="T1168:5315"},p={Position=UDim2.new(0.00504,0,0.151516,0),Size=UDim2.new(0.38287,0,0.460605,0),ZIndex=4,Image=(IMG["c5d2367c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.47302,0,0.075758,0),Size=UDim2.new(0.48999,0,0.196446,0),ZIndex=5,Text="+$72K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="T1168:5316"},p={Position=UDim2.new(0.47302,0,0.066668,0),Size=UDim2.new(0.48999,0,0.196446,0),ZIndex=6,Text="+$72K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.471038,0,0.293332,0),Size=UDim2.new(0.478589,0,0.201991,0),ZIndex=7,Text="10 MINUTES OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1299,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="T1168:5317"},p={Position=UDim2.new(0.471038,0,0.284847,0),Size=UDim2.new(0.478589,0,0.201991,0),ZIndex=8,Text="10 MINUTES OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1299,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="T1168:5318"},p={Position=UDim2.new(0.436568,0,0.618421,0),Size=UDim2.new(0.523121,0,0.35,0),ZIndex=9},k={
									{n="Lip",c="Frame",a={F2R="T1168:5319"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.04941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1168:5320"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1168:5321"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382277,0,0.785575,0)}},
										{n="Rim",c="Frame",a={F2R="T1168:5322"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1168:5323"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}}
									}},
									{n="Content",c="Frame",a={F2R="T1168:5324"},p={Position=UDim2.new(0,0,0.194446,0),Size=UDim2.new(1,0,0.625002,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="T1168:5325"},p={Position=UDim2.new(0.245565,0,0.072726,0),Size=UDim2.new(0.16773,0,0.633341,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="T1168:5326"},p={Position=UDim2.new(0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5327"},p={Position=UDim2.new(0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5328"},p={Position=UDim2.new(0,0,0.194035,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5329"},p={Position=UDim2.new(-0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5330"},p={Position=UDim2.new(-0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5331"},p={Position=UDim2.new(-0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5332"},p={Position=UDim2.new(0,0,0.044055,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5333"},p={Position=UDim2.new(0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5334"},p={Position=UDim2.new(0,0,0.224001,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="T1168:5335"},p={Position=UDim2.new(0,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.442985,0,0.031529,0),Size=UDim2.new(0.359613,0,0.798016,0),ZIndex=2,Text="29",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="T1168:5337"},p={Position=UDim2.new(0.442985,0,-0.010023,0),Size=UDim2.new(0.359613,0,0.798016,0),ZIndex=3,Text="29",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="T1169:4612"},p={Position=UDim2.new(0.174603,0,0.684847,0),Size=UDim2.new(0.221664,0,0.266668,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="T1169:4613"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05599,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1169:4614"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1169:4615"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.902165,0,1.03106,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="T1169:4616"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1169:4617"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="T1169:4632"},p={Position=UDim2.new(0.145025,0,0.092368,0),Size=UDim2.new(0.709989,0,0.709989,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="T1168:5340"},p={Position=UDim2.new(2.020151,0,0.128789,0),Size=UDim2.new(0.25441,0,0.306063,0),Visible=false,ClipsDescendants=true,ZIndex=11,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="F2R_Shadow_Preview_1",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005545,0,0.037652,0),Size=UDim2.new(0.316866,0,0.959596,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}}
							}},
							{n="Preview_1",c="Frame",a={F2R="1168:5305"},p={Position=UDim2.new(0.005545,0,0.020202,0),Size=UDim2.new(0.316866,0,0.959596,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#8cdb75")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#5bcb3a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#44982c"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01212,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5306",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.072449,0,0.087158,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5307"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.55,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5308"},p={Position=UDim2.new(0.05554,0,0.368297,0),Size=UDim2.new(0.024718,0,0.054067,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5309"},p={Position=UDim2.new(0.488367,0,0.320182,0),Size=UDim2.new(0.022973,0,0.050249,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5310"},p={Position=UDim2.new(0.1165,0,0.567952,0),Size=UDim2.new(0.017163,0,0.037541,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5311"},p={Position=UDim2.new(0.091908,0,0.353617,0),Size=UDim2.new(0.021914,0,0.047933,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5312"},p={Position=UDim2.new(0.369356,0,0.525215,0),Size=UDim2.new(0.016835,0,0.036823,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5313"},p={Position=UDim2.new(0.325178,0,0.544191,0),Size=UDim2.new(0.011729,0,0.025656,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5314",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.332493,0,-0.296968,0),Size=UDim2.new(0.957178,0,1.151516,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5315"},p={Position=UDim2.new(0.00504,0,0.151516,0),Size=UDim2.new(0.38287,0,0.460605,0),ZIndex=4,Image=(IMG["c5d2367c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.47302,0,0.075758,0),Size=UDim2.new(0.48999,0,0.196446,0),ZIndex=5,Text="+$72K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:5316"},p={Position=UDim2.new(0.47302,0,0.066668,0),Size=UDim2.new(0.48999,0,0.196446,0),ZIndex=6,Text="+$72K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.471038,0,0.293332,0),Size=UDim2.new(0.478589,0,0.201991,0),ZIndex=7,Text="10 MINUTES OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1299,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5317"},p={Position=UDim2.new(0.471038,0,0.284847,0),Size=UDim2.new(0.478589,0,0.201991,0),ZIndex=8,Text="10 MINUTES OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1299,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5318"},p={Position=UDim2.new(0.436568,0,0.618421,0),Size=UDim2.new(0.523121,0,0.35,0),ZIndex=9},k={
									{n="Lip",c="Frame",a={F2R="1168:5319"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.04941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5320"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5321"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382277,0,0.785575,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5322"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5323"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5324"},p={Position=UDim2.new(0,0,0.194446,0),Size=UDim2.new(1,0,0.625002,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5325"},p={Position=UDim2.new(0.245565,0,0.072726,0),Size=UDim2.new(0.16773,0,0.633341,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5326"},p={Position=UDim2.new(0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5327"},p={Position=UDim2.new(0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5328"},p={Position=UDim2.new(0,0,0.194035,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5329"},p={Position=UDim2.new(-0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5330"},p={Position=UDim2.new(-0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5331"},p={Position=UDim2.new(-0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5332"},p={Position=UDim2.new(0,0,0.044055,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5333"},p={Position=UDim2.new(0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5334"},p={Position=UDim2.new(0,0,0.224001,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5335"},p={Position=UDim2.new(0,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.442985,0,0.031529,0),Size=UDim2.new(0.359613,0,0.798016,0),ZIndex=2,Text="29",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5337"},p={Position=UDim2.new(0.442985,0,-0.010023,0),Size=UDim2.new(0.359613,0,0.798016,0),ZIndex=3,Text="29",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4612"},p={Position=UDim2.new(0.174603,0,0.684847,0),Size=UDim2.new(0.221664,0,0.266668,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="1169:4613"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05599,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4614"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4615"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.902165,0,1.03106,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4616"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4617"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4632"},p={Position=UDim2.new(0.145025,0,0.092368,0),Size=UDim2.new(0.709989,0,0.709989,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="1168:5340"},p={Position=UDim2.new(2.020151,0,0.128789,0),Size=UDim2.new(0.25441,0,0.306063,0),Visible=false,ClipsDescendants=true,ZIndex=11,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="F2R_Shadow_Preview_2",c="Frame",a={F2R=""},p={Position=UDim2.new(0.341574,0,0.037652,0),Size=UDim2.new(0.316866,0,0.959596,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}}
							}},
							{n="Preview_2",c="Frame",a={F2R="1168:5341"},p={Position=UDim2.new(0.341574,0,0.020202,0),Size=UDim2.new(0.316866,0,0.959596,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#78cf80")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#3eba4a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2f8b38"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01212,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5342",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.072449,0,0.087158,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5343"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.55,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5344"},p={Position=UDim2.new(0.05554,0,0.368297,0),Size=UDim2.new(0.024718,0,0.054067,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5345"},p={Position=UDim2.new(0.488367,0,0.320182,0),Size=UDim2.new(0.022973,0,0.050249,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5346"},p={Position=UDim2.new(0.1165,0,0.567952,0),Size=UDim2.new(0.017163,0,0.037541,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5347"},p={Position=UDim2.new(0.091908,0,0.353617,0),Size=UDim2.new(0.021914,0,0.047933,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5348"},p={Position=UDim2.new(0.369356,0,0.525215,0),Size=UDim2.new(0.016835,0,0.036823,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5349"},p={Position=UDim2.new(0.325178,0,0.544191,0),Size=UDim2.new(0.011729,0,0.025656,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5350",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.332493,0,-0.296968,0),Size=UDim2.new(0.957178,0,1.151516,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5351"},p={Position=UDim2.new(0.00504,0,0.151516,0),Size=UDim2.new(0.38287,0,0.460605,0),ZIndex=4,Image=(IMG["c89e9f7c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.410047,0,0.075758,0),Size=UDim2.new(0.551239,0,0.196446,0),ZIndex=5,Text="+$216K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:5352"},p={Position=UDim2.new(0.410047,0,0.066668,0),Size=UDim2.new(0.551239,0,0.196446,0),ZIndex=6,Text="+$216K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.471038,0,0.293332,0),Size=UDim2.new(0.478589,0,0.201991,0),ZIndex=7,Text="30 MINUTES OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1299,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5353"},p={Position=UDim2.new(0.471038,0,0.284847,0),Size=UDim2.new(0.478589,0,0.201991,0),ZIndex=8,Text="30 MINUTES OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1299,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5354"},p={Position=UDim2.new(0.436568,0,0.618421,0),Size=UDim2.new(0.523121,0,0.35,0),ZIndex=9},k={
									{n="Lip",c="Frame",a={F2R="1168:5355"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.04941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5356"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5357"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382277,0,0.785575,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5358"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5359"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5360"},p={Position=UDim2.new(0,0,0.194446,0),Size=UDim2.new(1,0,0.625002,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5361"},p={Position=UDim2.new(0.240765,0,0.072726,0),Size=UDim2.new(0.16773,0,0.633341,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5362"},p={Position=UDim2.new(0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5363"},p={Position=UDim2.new(0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5364"},p={Position=UDim2.new(0,0,0.194035,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5365"},p={Position=UDim2.new(-0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5366"},p={Position=UDim2.new(-0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5367"},p={Position=UDim2.new(-0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5368"},p={Position=UDim2.new(0,0,0.044055,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5369"},p={Position=UDim2.new(0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5370"},p={Position=UDim2.new(0,0,0.224001,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5371"},p={Position=UDim2.new(0,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.438184,0,0.031529,0),Size=UDim2.new(0.367976,0,0.798016,0),ZIndex=2,Text="69",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5373"},p={Position=UDim2.new(0.438184,0,-0.010023,0),Size=UDim2.new(0.367976,0,0.798016,0),ZIndex=3,Text="69",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4633"},p={Position=UDim2.new(0.174603,0,0.684847,0),Size=UDim2.new(0.221664,0,0.266668,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="1169:4634"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05599,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4635"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4636"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.902165,0,1.03106,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4637"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4638"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4653"},p={Position=UDim2.new(0.145025,0,0.092368,0),Size=UDim2.new(0.709989,0,0.709989,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="1168:5376"},p={Position=UDim2.new(2.020151,0,0.128789,0),Size=UDim2.new(0.25441,0,0.306063,0),Visible=false,ClipsDescendants=true,ZIndex=11,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="F2R_Shadow_Preview_3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.677589,0,0.037652,0),Size=UDim2.new(0.316866,0,0.959596,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}}
							}},
							{n="Preview_3",c="Frame",a={F2R="1168:5377"},p={Position=UDim2.new(0.677589,0,0.020202,0),Size=UDim2.new(0.316866,0,0.959596,0),ClipsDescendants=true,ZIndex=8,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#64c28b")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#22a85a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1a7e44"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01212,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5378",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.072449,0,0.087158,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5379"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.55,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5380"},p={Position=UDim2.new(0.05554,0,0.368297,0),Size=UDim2.new(0.024718,0,0.054067,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5381"},p={Position=UDim2.new(0.488367,0,0.320182,0),Size=UDim2.new(0.022973,0,0.050249,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5382"},p={Position=UDim2.new(0.1165,0,0.567952,0),Size=UDim2.new(0.017163,0,0.037541,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5383"},p={Position=UDim2.new(0.091908,0,0.353617,0),Size=UDim2.new(0.021914,0,0.047933,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5384"},p={Position=UDim2.new(0.369356,0,0.525215,0),Size=UDim2.new(0.016835,0,0.036823,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5385"},p={Position=UDim2.new(0.325178,0,0.544191,0),Size=UDim2.new(0.011729,0,0.025656,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5386",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.332493,0,-0.296968,0),Size=UDim2.new(0.957178,0,1.151516,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5387"},p={Position=UDim2.new(0.00504,0,0.151516,0),Size=UDim2.new(0.38287,0,0.460605,0),ZIndex=4,Image=(IMG["765a8148"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.37479,0,0.075758,0),Size=UDim2.new(0.590613,0,0.196446,0),ZIndex=5,Text="+$432K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:5388"},p={Position=UDim2.new(0.37479,0,0.066668,0),Size=UDim2.new(0.590613,0,0.196446,0),ZIndex=6,Text="+$432K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.471038,0,0.293332,0),Size=UDim2.new(0.478589,0,0.201991,0),ZIndex=7,Text="1 HOUR OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5389"},p={Position=UDim2.new(0.471038,0,0.284847,0),Size=UDim2.new(0.478589,0,0.201991,0),ZIndex=8,Text="1 HOUR OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5390"},p={Position=UDim2.new(0.436568,0,0.618421,0),Size=UDim2.new(0.523121,0,0.35,0),ZIndex=9},k={
									{n="Lip",c="Frame",a={F2R="1168:5391"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.04941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5392"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5393"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382277,0,0.785575,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5394"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5395"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5396"},p={Position=UDim2.new(0,0,0.194446,0),Size=UDim2.new(1,0,0.625002,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5397"},p={Position=UDim2.new(0.221488,0,0.072726,0),Size=UDim2.new(0.16773,0,0.633341,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5398"},p={Position=UDim2.new(0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5399"},p={Position=UDim2.new(0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5400"},p={Position=UDim2.new(0,0,0.194035,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5401"},p={Position=UDim2.new(-0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5402"},p={Position=UDim2.new(-0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5403"},p={Position=UDim2.new(-0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5404"},p={Position=UDim2.new(0,0,0.044055,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5405"},p={Position=UDim2.new(0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5406"},p={Position=UDim2.new(0,0,0.224001,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5407"},p={Position=UDim2.new(0,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.418907,0,0.031529,0),Size=UDim2.new(0.409792,0,0.798016,0),ZIndex=2,Text="119",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5409"},p={Position=UDim2.new(0.418907,0,-0.010023,0),Size=UDim2.new(0.409792,0,0.798016,0),ZIndex=3,Text="119",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4654"},p={Position=UDim2.new(0.174603,0,0.684847,0),Size=UDim2.new(0.221664,0,0.266668,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="1169:4655"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05599,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4656"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4657"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.902165,0,1.03106,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4658"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4659"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4674"},p={Position=UDim2.new(0.145025,0,0.092368,0),Size=UDim2.new(0.709989,0,0.709989,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="1168:5412"},p={Position=UDim2.new(2.020151,0,0.128789,0),Size=UDim2.new(0.25441,0,0.306063,0),Visible=false,ClipsDescendants=true,ZIndex=11,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
							}}
						}},
						{n="GridLarge",c="Frame",a={F2R="g_cashL"},p={Position=UDim2.new(0.00548,0,0.353487,0),Size=UDim2.new(0.98904,0,0.324412,0),ZIndex=6},k={
							{n="F2R_Shadow_Template",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.031284,0),Size=UDim2.new(0.484889,0,0.966429,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03,0)}}
							}},
							{n="Template",c="Frame",a={F2R="T1168:5413"},p={Position=UDim2.new(0.005541,0,0.016785,0),Size=UDim2.new(0.484889,0,0.966429,0),Visible=false,ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#aac174")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#85a739")),ColorSequenceKeypoint.new(1,Color3.fromHex("#647d2b"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="T1168:5414",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.047306,0,0.071905,0)}},
								{n="Sparkles",c="Frame",a={F2R="T1168:5415"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.550002,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5416"},p={Position=UDim2.new(0.036265,0,0.303844,0),Size=UDim2.new(0.01614,0,0.044605,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5417"},p={Position=UDim2.new(0.318884,0,0.264149,0),Size=UDim2.new(0.015,0,0.041455,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5418"},p={Position=UDim2.new(0.07607,0,0.468559,0),Size=UDim2.new(0.011207,0,0.030971,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5419"},p={Position=UDim2.new(0.060012,0,0.291733,0),Size=UDim2.new(0.014309,0,0.039545,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5420"},p={Position=UDim2.new(0.241175,0,0.433301,0),Size=UDim2.new(0.010992,0,0.030379,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5421"},p={Position=UDim2.new(0.212329,0,0.448957,0),Size=UDim2.new(0.007659,0,0.021166,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="T1168:5422",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.276315,0,-0.165,0),Size=UDim2.new(0.874999,0,1.33,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="T1168:5423"},p={Position=UDim2.new(-0.069085,0,0.149998,0),Size=UDim2.new(0.460525,0,0.7,0),ZIndex=4,Image=(IMG["f53d7292"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.534193,0,0.0625,0),Size=UDim2.new(0.428497,0,0.202588,0),ZIndex=5,Text="+$1.3M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="T1168:5424"},p={Position=UDim2.new(0.534193,0,0.055001,0),Size=UDim2.new(0.428497,0,0.202588,0),ZIndex=6,Text="+$1.3M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.460523,0,0.289501,0),Size=UDim2.new(0.49342,0,0.083321,0),ZIndex=7,Text="3 HOURS OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1059,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="T1168:5425"},p={Position=UDim2.new(0.460523,0,0.282502,0),Size=UDim2.new(0.49342,0,0.083321,0),ZIndex=8,Text="3 HOURS OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1059,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="T1168:5426"},p={Position=UDim2.new(0.578951,0,0.694238,0),Size=UDim2.new(0.381579,0,0.28875,0),ZIndex=9},k={
									{n="Lip",c="Frame",a={F2R="T1168:5427"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15367,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.0552,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1168:5428"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.14861,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1168:5429"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382554,0,0.878195,0)}},
										{n="Rim",c="Frame",a={F2R="T1168:5430"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.14861,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1168:5431"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15367,0)}}
									}},
									{n="Content",c="Frame",a={F2R="T1168:5432"},p={Position=UDim2.new(0,0,0.194417,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="T1168:5433"},p={Position=UDim2.new(0.163705,0,0.072792,0),Size=UDim2.new(0.167725,0,0.633329,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="T1168:5434"},p={Position=UDim2.new(0.074987,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5435"},p={Position=UDim2.new(0.052491,0,0.127016,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5436"},p={Position=UDim2.new(0,0,0.149423,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5437"},p={Position=UDim2.new(-0.052491,0,0.127016,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5438"},p={Position=UDim2.new(-0.074987,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5439"},p={Position=UDim2.new(-0.052491,0,0.022035,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5440"},p={Position=UDim2.new(0,0,-0.000372,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5441"},p={Position=UDim2.new(0.052491,0,0.022035,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5442"},p={Position=UDim2.new(0,0,0.179507,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="T1168:5443"},p={Position=UDim2.new(0,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.361128,0,-0.011707,0),Size=UDim2.new(0.524046,0,0.891467,0),ZIndex=2,Text="249",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.221},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0259,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="T1168:5445"},p={Position=UDim2.new(0.361128,0,-0.058143,0),Size=UDim2.new(0.524046,0,0.891467,0),ZIndex=3,Text="249",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.221},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0259,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="T1169:4675"},p={Position=UDim2.new(0.388158,0,0.694238,0),Size=UDim2.new(0.164474,0,0.250001,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="T1169:4676"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1169:4677"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1169:4678"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.887523,0,1.014312,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="T1169:4679"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1169:4680"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="T1169:4695"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="T1168:5448"},p={Position=UDim2.new(1.319079,0,0.106251,0),Size=UDim2.new(0.16612,0,0.252502,0),Visible=false,ClipsDescendants=true,ZIndex=11,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Bonus",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.461482,0,0.3895,0),Size=UDim2.new(0.4942,0,0.127339,0),ZIndex=12,Text="+110% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=29,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0873,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Bonus",c="TextLabel",a={F2R="T1168:5449"},p={Position=UDim2.new(0.461482,0,0.3825,0),Size=UDim2.new(0.4942,0,0.127339,0),ZIndex=13,Text="+110% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=29,TextScaled=true,TextColor3=Color3.fromHex("#88f808"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#051f05"),Thickness=0.0873,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="F2R_Shadow_Preview_1",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.031284,0),Size=UDim2.new(0.484889,0,0.966429,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03,0)}}
							}},
							{n="Preview_1",c="Frame",a={F2R="1168:5413"},p={Position=UDim2.new(0.005541,0,0.016785,0),Size=UDim2.new(0.484889,0,0.966429,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#aac174")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#85a739")),ColorSequenceKeypoint.new(1,Color3.fromHex("#647d2b"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5414",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.047306,0,0.071905,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5415"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.550002,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5416"},p={Position=UDim2.new(0.036265,0,0.303844,0),Size=UDim2.new(0.01614,0,0.044605,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5417"},p={Position=UDim2.new(0.318884,0,0.264149,0),Size=UDim2.new(0.015,0,0.041455,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5418"},p={Position=UDim2.new(0.07607,0,0.468559,0),Size=UDim2.new(0.011207,0,0.030971,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5419"},p={Position=UDim2.new(0.060012,0,0.291733,0),Size=UDim2.new(0.014309,0,0.039545,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5420"},p={Position=UDim2.new(0.241175,0,0.433301,0),Size=UDim2.new(0.010992,0,0.030379,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5421"},p={Position=UDim2.new(0.212329,0,0.448957,0),Size=UDim2.new(0.007659,0,0.021166,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5422",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.276315,0,-0.165,0),Size=UDim2.new(0.874999,0,1.33,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5423"},p={Position=UDim2.new(-0.069085,0,0.149998,0),Size=UDim2.new(0.460525,0,0.7,0),ZIndex=4,Image=(IMG["f53d7292"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.534193,0,0.0625,0),Size=UDim2.new(0.428497,0,0.202588,0),ZIndex=5,Text="+$1.3M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:5424"},p={Position=UDim2.new(0.534193,0,0.055001,0),Size=UDim2.new(0.428497,0,0.202588,0),ZIndex=6,Text="+$1.3M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.460523,0,0.289501,0),Size=UDim2.new(0.49342,0,0.083321,0),ZIndex=7,Text="3 HOURS OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1059,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5425"},p={Position=UDim2.new(0.460523,0,0.282502,0),Size=UDim2.new(0.49342,0,0.083321,0),ZIndex=8,Text="3 HOURS OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1059,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5426"},p={Position=UDim2.new(0.578951,0,0.694238,0),Size=UDim2.new(0.381579,0,0.28875,0),ZIndex=9},k={
									{n="Lip",c="Frame",a={F2R="1168:5427"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15367,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.0552,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5428"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.14861,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5429"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382554,0,0.878195,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5430"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.14861,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5431"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15367,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5432"},p={Position=UDim2.new(0,0,0.194417,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5433"},p={Position=UDim2.new(0.163705,0,0.072792,0),Size=UDim2.new(0.167725,0,0.633329,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5434"},p={Position=UDim2.new(0.074987,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5435"},p={Position=UDim2.new(0.052491,0,0.127016,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5436"},p={Position=UDim2.new(0,0,0.149423,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5437"},p={Position=UDim2.new(-0.052491,0,0.127016,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5438"},p={Position=UDim2.new(-0.074987,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5439"},p={Position=UDim2.new(-0.052491,0,0.022035,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5440"},p={Position=UDim2.new(0,0,-0.000372,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5441"},p={Position=UDim2.new(0.052491,0,0.022035,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5442"},p={Position=UDim2.new(0,0,0.179507,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5443"},p={Position=UDim2.new(0,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.361128,0,-0.011707,0),Size=UDim2.new(0.524046,0,0.891467,0),ZIndex=2,Text="249",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.221},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0259,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5445"},p={Position=UDim2.new(0.361128,0,-0.058143,0),Size=UDim2.new(0.524046,0,0.891467,0),ZIndex=3,Text="249",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.221},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0259,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4675"},p={Position=UDim2.new(0.388158,0,0.694238,0),Size=UDim2.new(0.164474,0,0.250001,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="1169:4676"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4677"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4678"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.887523,0,1.014312,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4679"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4680"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4695"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="1168:5448"},p={Position=UDim2.new(1.319079,0,0.106251,0),Size=UDim2.new(0.16612,0,0.252502,0),Visible=false,ClipsDescendants=true,ZIndex=11,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Bonus",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.461482,0,0.3895,0),Size=UDim2.new(0.4942,0,0.127339,0),ZIndex=12,Text="+110% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=29,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0873,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Bonus",c="TextLabel",a={F2R="1168:5449"},p={Position=UDim2.new(0.461482,0,0.3825,0),Size=UDim2.new(0.4942,0,0.127339,0),ZIndex=13,Text="+110% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=29,TextScaled=true,TextColor3=Color3.fromHex("#88f808"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#051f05"),Thickness=0.0873,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="F2R_Shadow_Preview_2",c="Frame",a={F2R=""},p={Position=UDim2.new(0.509571,0,0.031284,0),Size=UDim2.new(0.484889,0,0.966429,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03,0)}}
							}},
							{n="Preview_2",c="Frame",a={F2R="1168:5450"},p={Position=UDim2.new(0.509571,0,0.016785,0),Size=UDim2.new(0.484889,0,0.966429,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#efc15d")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#e8a618")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ae7d12"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5451",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.047306,0,0.071905,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5452"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.550002,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5453"},p={Position=UDim2.new(0.036265,0,0.303844,0),Size=UDim2.new(0.01614,0,0.044605,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5454"},p={Position=UDim2.new(0.318884,0,0.264149,0),Size=UDim2.new(0.015,0,0.041455,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5455"},p={Position=UDim2.new(0.07607,0,0.468559,0),Size=UDim2.new(0.011207,0,0.030971,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5456"},p={Position=UDim2.new(0.060012,0,0.291733,0),Size=UDim2.new(0.014309,0,0.039545,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5457"},p={Position=UDim2.new(0.241175,0,0.433301,0),Size=UDim2.new(0.010992,0,0.030379,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5458"},p={Position=UDim2.new(0.212329,0,0.448957,0),Size=UDim2.new(0.007659,0,0.021166,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5459",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.276315,0,-0.165,0),Size=UDim2.new(0.874999,0,1.33,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_2",c="ImageLabel",a={F2R="1168:5460"},p={Position=UDim2.new(0.246705,0,0.437499,0),Size=UDim2.new(0.378288,0,0.574999,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-7,ZIndex=4,Image=(IMG["5ae5b0b9"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5461"},p={Position=UDim2.new(-0.069085,0,0.149998,0),Size=UDim2.new(0.460525,0,0.7,0),ZIndex=5,Image=(IMG["5ae5b0b9"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.511162,0,0.0625,0),Size=UDim2.new(0.45135,0,0.202588,0),ZIndex=6,Text="+$2.2M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:5462"},p={Position=UDim2.new(0.511162,0,0.055001,0),Size=UDim2.new(0.45135,0,0.202588,0),ZIndex=7,Text="+$2.2M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.460523,0,0.289501,0),Size=UDim2.new(0.49342,0,0.083321,0),ZIndex=8,Text="5 HOURS OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1059,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5463"},p={Position=UDim2.new(0.460523,0,0.282502,0),Size=UDim2.new(0.49342,0,0.083321,0),ZIndex=9,Text="5 HOURS OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1059,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5464"},p={Position=UDim2.new(0.578951,0,0.694238,0),Size=UDim2.new(0.381579,0,0.28875,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="1168:5465"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15367,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.0552,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5466"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.14861,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5467"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382554,0,0.878195,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5468"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.14861,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5469"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15367,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5470"},p={Position=UDim2.new(0,0,0.194417,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5471"},p={Position=UDim2.new(0.163705,0,0.072792,0),Size=UDim2.new(0.167725,0,0.633329,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5472"},p={Position=UDim2.new(0.074987,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5473"},p={Position=UDim2.new(0.052491,0,0.127016,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5474"},p={Position=UDim2.new(0,0,0.149423,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5475"},p={Position=UDim2.new(-0.052491,0,0.127016,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5476"},p={Position=UDim2.new(-0.074987,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5477"},p={Position=UDim2.new(-0.052491,0,0.022035,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5478"},p={Position=UDim2.new(0,0,-0.000372,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5479"},p={Position=UDim2.new(0.052491,0,0.022035,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5480"},p={Position=UDim2.new(0,0,0.179507,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5481"},p={Position=UDim2.new(0,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.361128,0,-0.011707,0),Size=UDim2.new(0.524046,0,0.891467,0),ZIndex=2,Text="349",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.221},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0259,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5483"},p={Position=UDim2.new(0.361128,0,-0.058143,0),Size=UDim2.new(0.524046,0,0.891467,0),ZIndex=3,Text="349",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.221},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0259,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4696"},p={Position=UDim2.new(0.388158,0,0.694238,0),Size=UDim2.new(0.164474,0,0.250001,0),ZIndex=11},k={
									{n="Lip",c="Frame",a={F2R="1169:4697"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4698"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4699"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.887523,0,1.014312,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4700"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4701"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4716"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="1168:5486"},p={Position=UDim2.new(1.319079,0,0.106251,0),Size=UDim2.new(0.16612,0,0.252502,0),Visible=false,ClipsDescendants=true,ZIndex=12,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Bonus",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.441743,0,0.3895,0),Size=UDim2.new(0.511339,0,0.127339,0),ZIndex=13,Text="+149% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=29,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0873,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Bonus",c="TextLabel",a={F2R="1168:5487"},p={Position=UDim2.new(0.441743,0,0.3825,0),Size=UDim2.new(0.511339,0,0.127339,0),ZIndex=14,Text="+149% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=29,TextScaled=true,TextColor3=Color3.fromHex("#88f808"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#051f05"),Thickness=0.0873,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}},
						{n="GridWide",c="Frame",a={F2R="g_cashW"},p={Position=UDim2.new(0.00548,0,0.685818,0),Size=UDim2.new(0.989037,0,0.308737,0),ZIndex=7},k={
							{n="F2R_Shadow_Template",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.032872,0),Size=UDim2.new(0.988919,0,0.964725,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03158,0)}}
							}},
							{n="Template",c="Frame",a={F2R="T1168:5488"},p={Position=UDim2.new(0.005541,0,0.017638,0),Size=UDim2.new(0.988919,0,0.964725,0),Visible=false,ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03158,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd45f")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#bf9114"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01053,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="T1168:5489",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.07569,0)}},
								{n="Sparkles",c="Frame",a={F2R="T1168:5490"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5491"},p={Position=UDim2.new(0.017782,0,0.17591,0),Size=UDim2.new(0.007914,0,0.025824,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5492"},p={Position=UDim2.new(0.156356,0,0.152929,0),Size=UDim2.new(0.007355,0,0.024,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5493"},p={Position=UDim2.new(0.037299,0,0.271272,0),Size=UDim2.new(0.005495,0,0.017931,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5494"},p={Position=UDim2.new(0.029425,0,0.168899,0),Size=UDim2.new(0.007016,0,0.022894,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5495"},p={Position=UDim2.new(0.118254,0,0.250859,0),Size=UDim2.new(0.00539,0,0.017588,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5496"},p={Position=UDim2.new(0.10411,0,0.259923,0),Size=UDim2.new(0.003755,0,0.012254,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5497"},p={Position=UDim2.new(0.337946,0,0.17591,0),Size=UDim2.new(0.007914,0,0.025824,0),ZIndex=7,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5498"},p={Position=UDim2.new(0.658107,0,0.17591,0),Size=UDim2.new(0.007914,0,0.025824,0),ZIndex=8,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5499"},p={Position=UDim2.new(0.476516,0,0.152929,0),Size=UDim2.new(0.007355,0,0.024,0),ZIndex=9,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5500"},p={Position=UDim2.new(0.796675,0,0.152929,0),Size=UDim2.new(0.007355,0,0.024,0),ZIndex=10,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5501"},p={Position=UDim2.new(0.357458,0,0.271272,0),Size=UDim2.new(0.005495,0,0.017931,0),ZIndex=11,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5502"},p={Position=UDim2.new(0.677617,0,0.271272,0),Size=UDim2.new(0.005495,0,0.017931,0),ZIndex=12,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5503"},p={Position=UDim2.new(0.349584,0,0.168899,0),Size=UDim2.new(0.007016,0,0.022894,0),ZIndex=13,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5504"},p={Position=UDim2.new(0.669749,0,0.168899,0),Size=UDim2.new(0.007016,0,0.022894,0),ZIndex=14,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5505"},p={Position=UDim2.new(0.438413,0,0.250859,0),Size=UDim2.new(0.00539,0,0.017588,0),ZIndex=15,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5506"},p={Position=UDim2.new(0.758577,0,0.250859,0),Size=UDim2.new(0.00539,0,0.017588,0),ZIndex=16,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5507"},p={Position=UDim2.new(0.424269,0,0.259923,0),Size=UDim2.new(0.003755,0,0.012254,0),ZIndex=17,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5508"},p={Position=UDim2.new(0.744433,0,0.259923,0),Size=UDim2.new(0.003755,0,0.012254,0),ZIndex=18,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5509"},p={Position=UDim2.new(0.096773,0,0.105262,0),Size=UDim2.new(0.020968,0,0.068422,0),ZIndex=19,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5510"},p={Position=UDim2.new(0.338707,0,0.078949,0),Size=UDim2.new(0.017742,0,0.057896,0),ZIndex=20,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5511"},p={Position=UDim2.new(0.451616,0,0.31579,0),Size=UDim2.new(0.014517,0,0.04737,0),ZIndex=21,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5512"},p={Position=UDim2.new(0.024194,0,0.552631,0),Size=UDim2.new(0.016129,0,0.052631,0),ZIndex=22,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5513"},p={Position=UDim2.new(0.241935,0,0.031579,0),Size=UDim2.new(0.024194,0,0.078949,0),ZIndex=23,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5514"},p={Position=UDim2.new(0.169356,0,0.894738,0),Size=UDim2.new(0.017742,0,0.057896,0),ZIndex=24,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5515"},p={Position=UDim2.new(0.419357,0,0.789477,0),Size=UDim2.new(0.019355,0,0.063157,0),ZIndex=25,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5516"},p={Position=UDim2.new(0.483869,0,0.105262,0),Size=UDim2.new(0.012903,0,0.042105,0),ZIndex=26,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5517"},p={Position=UDim2.new(0.290323,0,0.921051,0),Size=UDim2.new(0.014517,0,0.04737,0),ZIndex=27,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5518"},p={Position=UDim2.new(0.072578,0,0.842107,0),Size=UDim2.new(0.019355,0,0.063157,0),ZIndex=28,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="T1168:5519",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.104838,0,-0.5,0),Size=UDim2.new(0.612904,0,2,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_8807",c="ImageLabel",a={F2R="T1168:5520"},p={Position=UDim2.new(0.048389,0,0.565792,0),Size=UDim2.new(0.241935,0,0.789472,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=4,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_7598",c="ImageLabel",a={F2R="T1168:5521"},p={Position=UDim2.new(0.346776,0,0.526316,0),Size=UDim2.new(0.241935,0,0.789472,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-7,ZIndex=5,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_4733",c="ImageLabel",a={F2R="T1168:5522"},p={Position=UDim2.new(0.07661,0,-0.052631,0),Size=UDim2.new(0.225806,0,0.736841,0),ZIndex=6,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="T1168:5523"},p={Position=UDim2.new(0.048389,0,0.039472,0),Size=UDim2.new(0.306452,0,1,0),ZIndex=7,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_4372",c="ImageLabel",a={F2R="T1168:5524"},p={Position=UDim2.new(0.379031,0,0.80263,0),Size=UDim2.new(0.201612,0,0.657893,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=8,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_5894",c="ImageLabel",a={F2R="T1168:5525"},p={Position=UDim2.new(0.068548,0,0.828944,0),Size=UDim2.new(0.201612,0,0.657893,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=6,ZIndex=9,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.726444,0,0.055264,0),Size=UDim2.new(0.252122,0,0.243717,0),ZIndex=10,Text="+$5.2M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.226},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0402,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="T1168:5526"},p={Position=UDim2.new(0.726444,0,0.04737,0),Size=UDim2.new(0.252122,0,0.243717,0),ZIndex=11,Text="+$5.2M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.226},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0402,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.52258,0,0.323158,0),Size=UDim2.new(0.451613,0,0.097485,0),ZIndex=12,Text="12 HOURS OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=21,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.238},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.096,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="T1168:5527"},p={Position=UDim2.new(0.52258,0,0.31579,0),Size=UDim2.new(0.451613,0,0.097485,0),ZIndex=13,Text="12 HOURS OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=21,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.238},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.096,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="T1168:5528"},p={Position=UDim2.new(0.787095,0,0.673684,0),Size=UDim2.new(0.190323,0,0.303947,0),ZIndex=14},k={
									{n="Lip",c="Frame",a={F2R="T1168:5529"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05615,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1168:5530"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1168:5531"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382767,0,0.893835,0)}},
										{n="Rim",c="Frame",a={F2R="T1168:5532"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1168:5533"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}}
									}},
									{n="Content",c="Frame",a={F2R="T1168:5534"},p={Position=UDim2.new(0,0,0.194421,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="T1168:5535"},p={Position=UDim2.new(0.163719,0,0.072808,0),Size=UDim2.new(0.167723,0,0.633319,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="T1168:5536"},p={Position=UDim2.new(0.075077,0,0.067186,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5537"},p={Position=UDim2.new(0.052435,0,0.119665,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5538"},p={Position=UDim2.new(0,0,0.142087,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5539"},p={Position=UDim2.new(-0.052435,0,0.119665,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5540"},p={Position=UDim2.new(-0.075077,0,0.067186,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5541"},p={Position=UDim2.new(-0.052435,0,0.014706,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5542"},p={Position=UDim2.new(0,0,-0.007716,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5543"},p={Position=UDim2.new(0.052435,0,0.014706,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5544"},p={Position=UDim2.new(0,0,0.172144,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="T1168:5545"},p={Position=UDim2.new(0,0,0.067186,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.36113,0,-0.014027,0),Size=UDim2.new(0.522524,0,0.906842,0),ZIndex=2,Text="699",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=38,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.209},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0257,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="T1168:5547"},p={Position=UDim2.new(0.36113,0,-0.061257,0),Size=UDim2.new(0.522524,0,0.906842,0),ZIndex=3,Text="699",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=38,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.209},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0257,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="T1169:4717"},p={Position=UDim2.new(0.693549,0,0.673684,0),Size=UDim2.new(0.080646,0,0.263159,0),ZIndex=15},k={
									{n="Lip",c="Frame",a={F2R="T1169:4718"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1169:4719"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1169:4720"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.903328,0,1.032375,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="T1169:4721"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1169:4722"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="T1169:4737"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="T1168:5550"},p={Position=UDim2.new(0.646775,0,0.111843,0),Size=UDim2.new(0.081452,0,0.265792,0),Visible=false,ClipsDescendants=true,ZIndex=16,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Bonus",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.681113,0,0.441578,0),Size=UDim2.new(0.292742,0,0.158412,0),ZIndex=17,Text="+199% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=35,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.207},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0855,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Bonus",c="TextLabel",a={F2R="T1168:5551"},p={Position=UDim2.new(0.681113,0,0.43421,0),Size=UDim2.new(0.292742,0,0.158412,0),ZIndex=18,Text="+199% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=35,TextScaled=true,TextColor3=Color3.fromHex("#88f808"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.207},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#051f05"),Thickness=0.0855,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="F2R_Shadow_Preview_1",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.032872,0),Size=UDim2.new(0.988919,0,0.964725,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03158,0)}}
							}},
							{n="Preview_1",c="Frame",a={F2R="1168:5488"},p={Position=UDim2.new(0.005541,0,0.017638,0),Size=UDim2.new(0.988919,0,0.964725,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03158,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd45f")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffc21a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#bf9114"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01053,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5489",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.023195,0,0.07569,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5490"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5491"},p={Position=UDim2.new(0.017782,0,0.17591,0),Size=UDim2.new(0.007914,0,0.025824,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5492"},p={Position=UDim2.new(0.156356,0,0.152929,0),Size=UDim2.new(0.007355,0,0.024,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5493"},p={Position=UDim2.new(0.037299,0,0.271272,0),Size=UDim2.new(0.005495,0,0.017931,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5494"},p={Position=UDim2.new(0.029425,0,0.168899,0),Size=UDim2.new(0.007016,0,0.022894,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5495"},p={Position=UDim2.new(0.118254,0,0.250859,0),Size=UDim2.new(0.00539,0,0.017588,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5496"},p={Position=UDim2.new(0.10411,0,0.259923,0),Size=UDim2.new(0.003755,0,0.012254,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5497"},p={Position=UDim2.new(0.337946,0,0.17591,0),Size=UDim2.new(0.007914,0,0.025824,0),ZIndex=7,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5498"},p={Position=UDim2.new(0.658107,0,0.17591,0),Size=UDim2.new(0.007914,0,0.025824,0),ZIndex=8,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5499"},p={Position=UDim2.new(0.476516,0,0.152929,0),Size=UDim2.new(0.007355,0,0.024,0),ZIndex=9,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5500"},p={Position=UDim2.new(0.796675,0,0.152929,0),Size=UDim2.new(0.007355,0,0.024,0),ZIndex=10,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5501"},p={Position=UDim2.new(0.357458,0,0.271272,0),Size=UDim2.new(0.005495,0,0.017931,0),ZIndex=11,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5502"},p={Position=UDim2.new(0.677617,0,0.271272,0),Size=UDim2.new(0.005495,0,0.017931,0),ZIndex=12,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5503"},p={Position=UDim2.new(0.349584,0,0.168899,0),Size=UDim2.new(0.007016,0,0.022894,0),ZIndex=13,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5504"},p={Position=UDim2.new(0.669749,0,0.168899,0),Size=UDim2.new(0.007016,0,0.022894,0),ZIndex=14,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5505"},p={Position=UDim2.new(0.438413,0,0.250859,0),Size=UDim2.new(0.00539,0,0.017588,0),ZIndex=15,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5506"},p={Position=UDim2.new(0.758577,0,0.250859,0),Size=UDim2.new(0.00539,0,0.017588,0),ZIndex=16,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5507"},p={Position=UDim2.new(0.424269,0,0.259923,0),Size=UDim2.new(0.003755,0,0.012254,0),ZIndex=17,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5508"},p={Position=UDim2.new(0.744433,0,0.259923,0),Size=UDim2.new(0.003755,0,0.012254,0),ZIndex=18,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5509"},p={Position=UDim2.new(0.096773,0,0.105262,0),Size=UDim2.new(0.020968,0,0.068422,0),ZIndex=19,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5510"},p={Position=UDim2.new(0.338707,0,0.078949,0),Size=UDim2.new(0.017742,0,0.057896,0),ZIndex=20,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5511"},p={Position=UDim2.new(0.451616,0,0.31579,0),Size=UDim2.new(0.014517,0,0.04737,0),ZIndex=21,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5512"},p={Position=UDim2.new(0.024194,0,0.552631,0),Size=UDim2.new(0.016129,0,0.052631,0),ZIndex=22,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5513"},p={Position=UDim2.new(0.241935,0,0.031579,0),Size=UDim2.new(0.024194,0,0.078949,0),ZIndex=23,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5514"},p={Position=UDim2.new(0.169356,0,0.894738,0),Size=UDim2.new(0.017742,0,0.057896,0),ZIndex=24,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5515"},p={Position=UDim2.new(0.419357,0,0.789477,0),Size=UDim2.new(0.019355,0,0.063157,0),ZIndex=25,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5516"},p={Position=UDim2.new(0.483869,0,0.105262,0),Size=UDim2.new(0.012903,0,0.042105,0),ZIndex=26,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5517"},p={Position=UDim2.new(0.290323,0,0.921051,0),Size=UDim2.new(0.014517,0,0.04737,0),ZIndex=27,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5518"},p={Position=UDim2.new(0.072578,0,0.842107,0),Size=UDim2.new(0.019355,0,0.063157,0),ZIndex=28,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5519",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.104838,0,-0.5,0),Size=UDim2.new(0.612904,0,2,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_8807",c="ImageLabel",a={F2R="1168:5520"},p={Position=UDim2.new(0.048389,0,0.565792,0),Size=UDim2.new(0.241935,0,0.789472,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=4,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_7598",c="ImageLabel",a={F2R="1168:5521"},p={Position=UDim2.new(0.346776,0,0.526316,0),Size=UDim2.new(0.241935,0,0.789472,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-7,ZIndex=5,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_4733",c="ImageLabel",a={F2R="1168:5522"},p={Position=UDim2.new(0.07661,0,-0.052631,0),Size=UDim2.new(0.225806,0,0.736841,0),ZIndex=6,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5523"},p={Position=UDim2.new(0.048389,0,0.039472,0),Size=UDim2.new(0.306452,0,1,0),ZIndex=7,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_4372",c="ImageLabel",a={F2R="1168:5524"},p={Position=UDim2.new(0.379031,0,0.80263,0),Size=UDim2.new(0.201612,0,0.657893,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=8,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_5894",c="ImageLabel",a={F2R="1168:5525"},p={Position=UDim2.new(0.068548,0,0.828944,0),Size=UDim2.new(0.201612,0,0.657893,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=6,ZIndex=9,Image=(IMG["393d2642"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.726444,0,0.055264,0),Size=UDim2.new(0.252122,0,0.243717,0),ZIndex=10,Text="+$5.2M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.226},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0402,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:5526"},p={Position=UDim2.new(0.726444,0,0.04737,0),Size=UDim2.new(0.252122,0,0.243717,0),ZIndex=11,Text="+$5.2M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=53,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.226},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0402,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.52258,0,0.323158,0),Size=UDim2.new(0.451613,0,0.097485,0),ZIndex=12,Text="12 HOURS OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=21,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.238},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.096,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5527"},p={Position=UDim2.new(0.52258,0,0.31579,0),Size=UDim2.new(0.451613,0,0.097485,0),ZIndex=13,Text="12 HOURS OF CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=21,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.238},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.096,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5528"},p={Position=UDim2.new(0.787095,0,0.673684,0),Size=UDim2.new(0.190323,0,0.303947,0),ZIndex=14},k={
									{n="Lip",c="Frame",a={F2R="1168:5529"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05615,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5530"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5531"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382767,0,0.893835,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5532"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.15117,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5533"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15633,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5534"},p={Position=UDim2.new(0,0,0.194421,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5535"},p={Position=UDim2.new(0.163719,0,0.072808,0),Size=UDim2.new(0.167723,0,0.633319,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5536"},p={Position=UDim2.new(0.075077,0,0.067186,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5537"},p={Position=UDim2.new(0.052435,0,0.119665,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5538"},p={Position=UDim2.new(0,0,0.142087,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5539"},p={Position=UDim2.new(-0.052435,0,0.119665,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5540"},p={Position=UDim2.new(-0.075077,0,0.067186,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5541"},p={Position=UDim2.new(-0.052435,0,0.014706,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5542"},p={Position=UDim2.new(0,0,-0.007716,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5543"},p={Position=UDim2.new(0.052435,0,0.014706,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5544"},p={Position=UDim2.new(0,0,0.172144,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5545"},p={Position=UDim2.new(0,0,0.067186,0),Size=UDim2.new(1,0,0.865805,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.36113,0,-0.014027,0),Size=UDim2.new(0.522524,0,0.906842,0),ZIndex=2,Text="699",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=38,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.209},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0257,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5547"},p={Position=UDim2.new(0.36113,0,-0.061257,0),Size=UDim2.new(0.522524,0,0.906842,0),ZIndex=3,Text="699",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=38,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.209},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0257,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4717"},p={Position=UDim2.new(0.693549,0,0.673684,0),Size=UDim2.new(0.080646,0,0.263159,0),ZIndex=15},k={
									{n="Lip",c="Frame",a={F2R="1169:4718"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4719"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4720"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.903328,0,1.032375,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4721"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4722"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4737"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="1168:5550"},p={Position=UDim2.new(0.646775,0,0.111843,0),Size=UDim2.new(0.081452,0,0.265792,0),Visible=false,ClipsDescendants=true,ZIndex=16,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Bonus",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.681113,0,0.441578,0),Size=UDim2.new(0.292742,0,0.158412,0),ZIndex=17,Text="+199% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=35,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.207},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0855,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Bonus",c="TextLabel",a={F2R="1168:5551"},p={Position=UDim2.new(0.681113,0,0.43421,0),Size=UDim2.new(0.292742,0,0.158412,0),ZIndex=18,Text="+199% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=35,TextScaled=true,TextColor3=Color3.fromHex("#88f808"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.207},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#051f05"),Thickness=0.0855,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}}
					}},
					{n="SpeedSection",c="Frame",a={F2R="sec_speed"},p={Position=UDim2.new(0.019776,0,0.878486,0),Size=UDim2.new(0.960449,0,0.11425,0),ZIndex=9},k={
						{n="F2R_Shadow_SectionTitle",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.397457,0,0.019438,0),Size=UDim2.new(0.213716,0,0.060456,0),ZIndex=1,Text="BUY SPEED",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.012},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.071,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="SectionTitle",c="TextLabel",a={F2R="1168:5791"},p={Position=UDim2.new(0.397457,0,0.015997,0),Size=UDim2.new(0.213716,0,0.060456,0),ZIndex=2,Text="BUY SPEED",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.012},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.071,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="SectionIconL",c="ImageLabel",a={F2R="1168:5792"},p={Position=UDim2.new(0.329629,0,0.007969,0),Size=UDim2.new(0.055214,0,0.080291,0),ClipsDescendants=true,ZIndex=3,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="SectionIconR",c="ImageLabel",a={F2R="1168:5793"},p={Position=UDim2.new(0.615159,0,0.007969,0),Size=UDim2.new(0.055214,0,0.080291,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Grid",c="Frame",a={F2R="g_speed"},p={Position=UDim2.new(0.00548,0,0.111263,0),Size=UDim2.new(0.988252,0,0.394451,0),ZIndex=5},k={
							{n="F2R_Shadow_Template",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005545,0,0.037652,0),Size=UDim2.new(0.316866,0,0.959596,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}}
							}},
							{n="Template",c="Frame",a={F2R="T1168:5794"},p={Position=UDim2.new(0.005545,0,0.020202,0),Size=UDim2.new(0.316866,0,0.959596,0),Visible=false,ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#8cd8ff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#5bc8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#4496bf"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01212,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="T1168:5795",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.072449,0,0.087158,0)}},
								{n="Sparkles",c="Frame",a={F2R="T1168:5796"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.55,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5797"},p={Position=UDim2.new(0.05554,0,0.368297,0),Size=UDim2.new(0.024718,0,0.054067,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5798"},p={Position=UDim2.new(0.488367,0,0.320182,0),Size=UDim2.new(0.022973,0,0.050249,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5799"},p={Position=UDim2.new(0.1165,0,0.567952,0),Size=UDim2.new(0.017163,0,0.037541,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5800"},p={Position=UDim2.new(0.091908,0,0.353617,0),Size=UDim2.new(0.021914,0,0.047933,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5801"},p={Position=UDim2.new(0.369356,0,0.525215,0),Size=UDim2.new(0.016835,0,0.036823,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5802"},p={Position=UDim2.new(0.325178,0,0.544191,0),Size=UDim2.new(0.011729,0,0.025656,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="T1168:5803",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.332493,0,-0.296968,0),Size=UDim2.new(0.957178,0,1.151516,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="T1168:5804"},p={Position=UDim2.new(0.00504,0,0.151516,0),Size=UDim2.new(0.38287,0,0.460605,0),ZIndex=4,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.553632,0,0.075758,0),Size=UDim2.new(0.411242,0,0.196446,0),ZIndex=5,Text="+1.2K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="T1168:5805"},p={Position=UDim2.new(0.553632,0,0.066668,0),Size=UDim2.new(0.411242,0,0.196446,0),ZIndex=6,Text="+1.2K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.471038,0,0.293332,0),Size=UDim2.new(0.478589,0,0.302986,0),ZIndex=7,Text="SPEED FROM 10 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1299,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="T1168:5806"},p={Position=UDim2.new(0.471038,0,0.284847,0),Size=UDim2.new(0.478589,0,0.302986,0),ZIndex=8,Text="SPEED FROM 10 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1299,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="T1168:5807"},p={Position=UDim2.new(0.436568,0,0.618421,0),Size=UDim2.new(0.523121,0,0.35,0),ZIndex=9},k={
									{n="Lip",c="Frame",a={F2R="T1168:5808"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.04941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1168:5809"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1168:5810"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382277,0,0.785575,0)}},
										{n="Rim",c="Frame",a={F2R="T1168:5811"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1168:5812"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}}
									}},
									{n="Content",c="Frame",a={F2R="T1168:5813"},p={Position=UDim2.new(0,0,0.194446,0),Size=UDim2.new(1,0,0.625002,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="T1168:5814"},p={Position=UDim2.new(0.245565,0,0.072726,0),Size=UDim2.new(0.16773,0,0.633341,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="T1168:5815"},p={Position=UDim2.new(0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5816"},p={Position=UDim2.new(0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5817"},p={Position=UDim2.new(0,0,0.194035,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5818"},p={Position=UDim2.new(-0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5819"},p={Position=UDim2.new(-0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5820"},p={Position=UDim2.new(-0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5821"},p={Position=UDim2.new(0,0,0.044055,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5822"},p={Position=UDim2.new(0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5823"},p={Position=UDim2.new(0,0,0.224051,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="T1168:5824"},p={Position=UDim2.new(0,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.442985,0,0.031529,0),Size=UDim2.new(0.309434,0,0.798016,0),ZIndex=2,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="T1168:5826"},p={Position=UDim2.new(0.442985,0,-0.010023,0),Size=UDim2.new(0.309434,0,0.798016,0),ZIndex=3,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="T1169:4759"},p={Position=UDim2.new(0.174603,0,0.684847,0),Size=UDim2.new(0.221664,0,0.266668,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="T1169:4760"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05599,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1169:4761"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1169:4762"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.902165,0,1.03106,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="T1169:4763"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1169:4764"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="T1169:4779"},p={Position=UDim2.new(0.145025,0,0.092368,0),Size=UDim2.new(0.709989,0,0.709989,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="T1168:5829"},p={Position=UDim2.new(2.020151,0,0.128789,0),Size=UDim2.new(0.25441,0,0.306063,0),Visible=false,ClipsDescendants=true,ZIndex=11,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="F2R_Shadow_Preview_1",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005545,0,0.037652,0),Size=UDim2.new(0.316866,0,0.959596,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}}
							}},
							{n="Preview_1",c="Frame",a={F2R="1168:5794"},p={Position=UDim2.new(0.005545,0,0.020202,0),Size=UDim2.new(0.316866,0,0.959596,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#8cd8ff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#5bc8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#4496bf"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01212,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5795",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.072449,0,0.087158,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5796"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.55,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5797"},p={Position=UDim2.new(0.05554,0,0.368297,0),Size=UDim2.new(0.024718,0,0.054067,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5798"},p={Position=UDim2.new(0.488367,0,0.320182,0),Size=UDim2.new(0.022973,0,0.050249,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5799"},p={Position=UDim2.new(0.1165,0,0.567952,0),Size=UDim2.new(0.017163,0,0.037541,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5800"},p={Position=UDim2.new(0.091908,0,0.353617,0),Size=UDim2.new(0.021914,0,0.047933,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5801"},p={Position=UDim2.new(0.369356,0,0.525215,0),Size=UDim2.new(0.016835,0,0.036823,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5802"},p={Position=UDim2.new(0.325178,0,0.544191,0),Size=UDim2.new(0.011729,0,0.025656,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5803",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.332493,0,-0.296968,0),Size=UDim2.new(0.957178,0,1.151516,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5804"},p={Position=UDim2.new(0.00504,0,0.151516,0),Size=UDim2.new(0.38287,0,0.460605,0),ZIndex=4,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.553632,0,0.075758,0),Size=UDim2.new(0.411242,0,0.196446,0),ZIndex=5,Text="+1.2K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:5805"},p={Position=UDim2.new(0.553632,0,0.066668,0),Size=UDim2.new(0.411242,0,0.196446,0),ZIndex=6,Text="+1.2K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.471038,0,0.293332,0),Size=UDim2.new(0.478589,0,0.302986,0),ZIndex=7,Text="SPEED FROM 10 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1299,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5806"},p={Position=UDim2.new(0.471038,0,0.284847,0),Size=UDim2.new(0.478589,0,0.302986,0),ZIndex=8,Text="SPEED FROM 10 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1299,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5807"},p={Position=UDim2.new(0.436568,0,0.618421,0),Size=UDim2.new(0.523121,0,0.35,0),ZIndex=9},k={
									{n="Lip",c="Frame",a={F2R="1168:5808"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.04941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5809"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5810"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382277,0,0.785575,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5811"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5812"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5813"},p={Position=UDim2.new(0,0,0.194446,0),Size=UDim2.new(1,0,0.625002,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5814"},p={Position=UDim2.new(0.245565,0,0.072726,0),Size=UDim2.new(0.16773,0,0.633341,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5815"},p={Position=UDim2.new(0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5816"},p={Position=UDim2.new(0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5817"},p={Position=UDim2.new(0,0,0.194035,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5818"},p={Position=UDim2.new(-0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5819"},p={Position=UDim2.new(-0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5820"},p={Position=UDim2.new(-0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5821"},p={Position=UDim2.new(0,0,0.044055,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5822"},p={Position=UDim2.new(0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5823"},p={Position=UDim2.new(0,0,0.224051,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5824"},p={Position=UDim2.new(0,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.442985,0,0.031529,0),Size=UDim2.new(0.309434,0,0.798016,0),ZIndex=2,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5826"},p={Position=UDim2.new(0.442985,0,-0.010023,0),Size=UDim2.new(0.309434,0,0.798016,0),ZIndex=3,Text="19",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4759"},p={Position=UDim2.new(0.174603,0,0.684847,0),Size=UDim2.new(0.221664,0,0.266668,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="1169:4760"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05599,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4761"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4762"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.902165,0,1.03106,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4763"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4764"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4779"},p={Position=UDim2.new(0.145025,0,0.092368,0),Size=UDim2.new(0.709989,0,0.709989,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="1168:5829"},p={Position=UDim2.new(2.020151,0,0.128789,0),Size=UDim2.new(0.25441,0,0.306063,0),Visible=false,ClipsDescendants=true,ZIndex=11,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="F2R_Shadow_Preview_2",c="Frame",a={F2R=""},p={Position=UDim2.new(0.341574,0,0.037652,0),Size=UDim2.new(0.316866,0,0.959596,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}}
							}},
							{n="Preview_2",c="Frame",a={F2R="1168:5830"},p={Position=UDim2.new(0.341574,0,0.020202,0),Size=UDim2.new(0.316866,0,0.959596,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#79c8f8")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#3fb1f5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2f85b8"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01212,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5831",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.072449,0,0.087158,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5832"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.55,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5833"},p={Position=UDim2.new(0.05554,0,0.368297,0),Size=UDim2.new(0.024718,0,0.054067,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5834"},p={Position=UDim2.new(0.488367,0,0.320182,0),Size=UDim2.new(0.022973,0,0.050249,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5835"},p={Position=UDim2.new(0.1165,0,0.567952,0),Size=UDim2.new(0.017163,0,0.037541,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5836"},p={Position=UDim2.new(0.091908,0,0.353617,0),Size=UDim2.new(0.021914,0,0.047933,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5837"},p={Position=UDim2.new(0.369356,0,0.525215,0),Size=UDim2.new(0.016835,0,0.036823,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5838"},p={Position=UDim2.new(0.325178,0,0.544191,0),Size=UDim2.new(0.011729,0,0.025656,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5839",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.332493,0,-0.296968,0),Size=UDim2.new(0.957178,0,1.151516,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5840"},p={Position=UDim2.new(0.188917,0,0.448487,0),Size=UDim2.new(0.377835,0,0.454547,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=4,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_2",c="ImageLabel",a={F2R="1168:5841"},p={Position=UDim2.new(0.26449,0,0.560608,0),Size=UDim2.new(0.377835,0,0.454547,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-4,ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.52089,0,0.075758,0),Size=UDim2.new(0.441866,0,0.196446,0),ZIndex=6,Text="+3.6K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:5842"},p={Position=UDim2.new(0.52089,0,0.066668,0),Size=UDim2.new(0.441866,0,0.196446,0),ZIndex=7,Text="+3.6K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.471038,0,0.293332,0),Size=UDim2.new(0.478589,0,0.302986,0),ZIndex=8,Text="SPEED FROM 30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1299,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5843"},p={Position=UDim2.new(0.471038,0,0.284847,0),Size=UDim2.new(0.478589,0,0.302986,0),ZIndex=9,Text="SPEED FROM 30 MINUTES",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1299,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5844"},p={Position=UDim2.new(0.436568,0,0.618421,0),Size=UDim2.new(0.523121,0,0.35,0),ZIndex=10},k={
									{n="Lip",c="Frame",a={F2R="1168:5845"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.04941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5846"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5847"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382277,0,0.785575,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5848"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5849"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5850"},p={Position=UDim2.new(0,0,0.194446,0),Size=UDim2.new(1,0,0.625002,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5851"},p={Position=UDim2.new(0.240765,0,0.072726,0),Size=UDim2.new(0.16773,0,0.633341,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5852"},p={Position=UDim2.new(0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5853"},p={Position=UDim2.new(0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5854"},p={Position=UDim2.new(0,0,0.194035,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5855"},p={Position=UDim2.new(-0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5856"},p={Position=UDim2.new(-0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5857"},p={Position=UDim2.new(-0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5858"},p={Position=UDim2.new(0,0,0.044055,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5859"},p={Position=UDim2.new(0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5860"},p={Position=UDim2.new(0,0,0.224051,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5861"},p={Position=UDim2.new(0,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.438184,0,0.031529,0),Size=UDim2.new(0.384702,0,0.798016,0),ZIndex=2,Text="49",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5863"},p={Position=UDim2.new(0.438184,0,-0.010023,0),Size=UDim2.new(0.384702,0,0.798016,0),ZIndex=3,Text="49",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4780"},p={Position=UDim2.new(0.174603,0,0.684847,0),Size=UDim2.new(0.221664,0,0.266668,0),ZIndex=11},k={
									{n="Lip",c="Frame",a={F2R="1169:4781"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05599,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4782"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4783"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.902165,0,1.03106,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4784"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4785"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4800"},p={Position=UDim2.new(0.145025,0,0.092368,0),Size=UDim2.new(0.709989,0,0.709989,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="1168:5866"},p={Position=UDim2.new(2.020151,0,0.128789,0),Size=UDim2.new(0.25441,0,0.306063,0),Visible=false,ClipsDescendants=true,ZIndex=12,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="F2R_Shadow_Preview_3",c="Frame",a={F2R=""},p={Position=UDim2.new(0.677589,0,0.037652,0),Size=UDim2.new(0.316866,0,0.959596,0),ZIndex=7,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}}
							}},
							{n="Preview_3",c="Frame",a={F2R="1168:5867"},p={Position=UDim2.new(0.677589,0,0.020202,0),Size=UDim2.new(0.316866,0,0.959596,0),ClipsDescendants=true,ZIndex=8,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03636,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6db5ef")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2f95e8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2370ae"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01212,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5868",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.072449,0,0.087158,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5869"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.55,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5870"},p={Position=UDim2.new(0.05554,0,0.368297,0),Size=UDim2.new(0.024718,0,0.054067,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5871"},p={Position=UDim2.new(0.488367,0,0.320182,0),Size=UDim2.new(0.022973,0,0.050249,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5872"},p={Position=UDim2.new(0.1165,0,0.567952,0),Size=UDim2.new(0.017163,0,0.037541,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5873"},p={Position=UDim2.new(0.091908,0,0.353617,0),Size=UDim2.new(0.021914,0,0.047933,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5874"},p={Position=UDim2.new(0.369356,0,0.525215,0),Size=UDim2.new(0.016835,0,0.036823,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5875"},p={Position=UDim2.new(0.325178,0,0.544191,0),Size=UDim2.new(0.011729,0,0.025656,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5876",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.332493,0,-0.296968,0),Size=UDim2.new(0.957178,0,1.151516,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5877"},p={Position=UDim2.new(0.125937,0,0.339391,0),Size=UDim2.new(0.352644,0,0.424242,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=10,ZIndex=4,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_3",c="ImageLabel",a={F2R="1168:5878"},p={Position=UDim2.new(0.006291,0,0.325758,0),Size=UDim2.new(0.390426,0,0.469695,0),ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_2",c="ImageLabel",a={F2R="1168:5879"},p={Position=UDim2.new(0.277076,0,0.387877,0),Size=UDim2.new(0.352644,0,0.424242,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=6,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.525913,0,0.075758,0),Size=UDim2.new(0.437491,0,0.196446,0),ZIndex=7,Text="+7.2K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:5880"},p={Position=UDim2.new(0.525913,0,0.066668,0),Size=UDim2.new(0.437491,0,0.196446,0),ZIndex=8,Text="+7.2K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.23},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0576,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.471038,0,0.293332,0),Size=UDim2.new(0.478589,0,0.302986,0),ZIndex=9,Text="SPEED FROM 1 HOUR",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5881"},p={Position=UDim2.new(0.471038,0,0.284847,0),Size=UDim2.new(0.478589,0,0.302986,0),ZIndex=10,Text="SPEED FROM 1 HOUR",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5882"},p={Position=UDim2.new(0.436568,0,0.618421,0),Size=UDim2.new(0.523121,0,0.35,0),ZIndex=11},k={
									{n="Lip",c="Frame",a={F2R="1168:5883"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.04941,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5884"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5885"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382277,0,0.785575,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5886"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.13304,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5887"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.13756,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5888"},p={Position=UDim2.new(0,0,0.194446,0),Size=UDim2.new(1,0,0.625002,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5889"},p={Position=UDim2.new(0.221488,0,0.072726,0),Size=UDim2.new(0.16773,0,0.633341,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5890"},p={Position=UDim2.new(0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5891"},p={Position=UDim2.new(0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5892"},p={Position=UDim2.new(0,0,0.194035,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5893"},p={Position=UDim2.new(-0.052603,0,0.171548,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5894"},p={Position=UDim2.new(-0.07499,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5895"},p={Position=UDim2.new(-0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5896"},p={Position=UDim2.new(0,0,0.044055,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5897"},p={Position=UDim2.new(0.052603,0,0.066542,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5898"},p={Position=UDim2.new(0,0,0.224051,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5899"},p={Position=UDim2.new(0,0,0.119045,0),Size=UDim2.new(1,0,0.76191,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.418907,0,0.031529,0),Size=UDim2.new(0.367976,0,0.798016,0),ZIndex=2,Text="79",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5901"},p={Position=UDim2.new(0.418907,0,-0.010023,0),Size=UDim2.new(0.367976,0,0.798016,0),ZIndex=3,Text="79",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.225},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0262,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4801"},p={Position=UDim2.new(0.174603,0,0.684847,0),Size=UDim2.new(0.221664,0,0.266668,0),ZIndex=12},k={
									{n="Lip",c="Frame",a={F2R="1169:4802"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.05599,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4803"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.874988,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4804"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.902165,0,1.03106,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4805"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17486,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4806"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4821"},p={Position=UDim2.new(0.145025,0,0.092368,0),Size=UDim2.new(0.709989,0,0.709989,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="1168:5904"},p={Position=UDim2.new(2.020151,0,0.128789,0),Size=UDim2.new(0.25441,0,0.306063,0),Visible=false,ClipsDescendants=true,ZIndex=13,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
							}}
						}},
						{n="GridLarge",c="Frame",a={F2R="g_speedL"},p={Position=UDim2.new(0.00548,0,0.517289,0),Size=UDim2.new(0.98904,0,0.474742,0),ZIndex=6},k={
							{n="F2R_Shadow_Template",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.031284,0),Size=UDim2.new(0.484889,0,0.966429,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03,0)}}
							}},
							{n="Template",c="Frame",a={F2R="T1168:5905"},p={Position=UDim2.new(0.005541,0,0.016785,0),Size=UDim2.new(0.484889,0,0.966429,0),Visible=false,ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6a9fe2")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a76d6")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2059a0"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="T1168:5906",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.047306,0,0.071905,0)}},
								{n="Sparkles",c="Frame",a={F2R="T1168:5907"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5908"},p={Position=UDim2.new(0.036265,0,0.167115,0),Size=UDim2.new(0.01614,0,0.024533,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5909"},p={Position=UDim2.new(0.318884,0,0.145283,0),Size=UDim2.new(0.015,0,0.0228,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5910"},p={Position=UDim2.new(0.07607,0,0.257708,0),Size=UDim2.new(0.011207,0,0.017034,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5911"},p={Position=UDim2.new(0.060012,0,0.160454,0),Size=UDim2.new(0.014309,0,0.02175,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5912"},p={Position=UDim2.new(0.241175,0,0.238316,0),Size=UDim2.new(0.010992,0,0.016708,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5913"},p={Position=UDim2.new(0.212329,0,0.246927,0),Size=UDim2.new(0.007659,0,0.011641,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5914"},p={Position=UDim2.new(0.032897,0,0.149998,0),Size=UDim2.new(0.036185,0,0.055001,0),ZIndex=7,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5915"},p={Position=UDim2.new(0.41118,0,0.175,0),Size=UDim2.new(0.032894,0,0.049999,0),ZIndex=8,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5916"},p={Position=UDim2.new(0.394743,0,0.825,0),Size=UDim2.new(0.039473,0,0.059999,0),ZIndex=9,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="T1168:5917"},p={Position=UDim2.new(0.016449,0,0.750003,0),Size=UDim2.new(0.029606,0,0.045002,0),ZIndex=10,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="T1168:5918",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.276315,0,-0.165,0),Size=UDim2.new(0.874999,0,1.33,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="T1168:5919"},p={Position=UDim2.new(0.082232,0,0.300001,0),Size=UDim2.new(0.3125,0,0.475,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=4,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_9731",c="ImageLabel",a={F2R="T1168:5920"},p={Position=UDim2.new(0.024673,0,0.475,0),Size=UDim2.new(0.345394,0,0.525,0),ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_4444",c="ImageLabel",a={F2R="T1168:5921"},p={Position=UDim2.new(0.271381,0,0.5375,0),Size=UDim2.new(0.328948,0,0.500002,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-5,ZIndex=6,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_2905",c="ImageLabel",a={F2R="T1168:5922"},p={Position=UDim2.new(0.106906,0,0.550002,0),Size=UDim2.new(0.328948,0,0.500002,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=4,ZIndex=7,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_7730",c="ImageLabel",a={F2R="T1168:5923"},p={Position=UDim2.new(0.271381,0,0.275,0),Size=UDim2.new(0.3125,0,0.475,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.560505,0,0.0625,0),Size=UDim2.new(0.402787,0,0.202588,0),ZIndex=9,Text="+21.6K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="T1168:5924"},p={Position=UDim2.new(0.560505,0,0.055001,0),Size=UDim2.new(0.402787,0,0.202588,0),ZIndex=10,Text="+21.6K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.374043,0,0.285159,0),Size=UDim2.new(0.579899,0,0.083321,0),ZIndex=11,Text="SPEED FROM 3 HOURS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1141,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="T1168:5925"},p={Position=UDim2.new(0.374043,0,0.27816,0),Size=UDim2.new(0.579899,0,0.083321,0),ZIndex=12,Text="SPEED FROM 3 HOURS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1141,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="T1168:5926"},p={Position=UDim2.new(0.578951,0,0.694238,0),Size=UDim2.new(0.381579,0,0.28875,0),ZIndex=13},k={
									{n="Lip",c="Frame",a={F2R="T1168:5927"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15367,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.0552,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1168:5928"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.14861,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1168:5929"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382554,0,0.878195,0)}},
										{n="Rim",c="Frame",a={F2R="T1168:5930"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.14861,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1168:5931"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15367,0)}}
									}},
									{n="Content",c="Frame",a={F2R="T1168:5932"},p={Position=UDim2.new(0,0,0.194417,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="T1168:5933"},p={Position=UDim2.new(0.163705,0,0.072792,0),Size=UDim2.new(0.167725,0,0.633329,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="T1168:5934"},p={Position=UDim2.new(0.074987,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5935"},p={Position=UDim2.new(0.052491,0,0.127016,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5936"},p={Position=UDim2.new(0,0,0.149423,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5937"},p={Position=UDim2.new(-0.052491,0,0.127016,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5938"},p={Position=UDim2.new(-0.074987,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5939"},p={Position=UDim2.new(-0.052491,0,0.022035,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5940"},p={Position=UDim2.new(0,0,-0.000372,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5941"},p={Position=UDim2.new(0.052491,0,0.022035,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="T1168:5942"},p={Position=UDim2.new(0,0,0.179507,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="T1168:5943"},p={Position=UDim2.new(0,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.361128,0,-0.011707,0),Size=UDim2.new(0.464155,0,0.891467,0),ZIndex=2,Text="179",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.221},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0259,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="T1168:5945"},p={Position=UDim2.new(0.361128,0,-0.058143,0),Size=UDim2.new(0.464155,0,0.891467,0),ZIndex=3,Text="179",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.221},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0259,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="T1169:4822"},p={Position=UDim2.new(0.388158,0,0.694238,0),Size=UDim2.new(0.164474,0,0.250001,0),ZIndex=14},k={
									{n="Lip",c="Frame",a={F2R="T1169:4823"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="T1169:4824"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="T1169:4825"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.887523,0,1.014312,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="T1169:4826"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="T1169:4827"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="T1169:4842"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="T1168:5948"},p={Position=UDim2.new(1.319079,0,0.106251,0),Size=UDim2.new(0.16612,0,0.252502,0),Visible=false,ClipsDescendants=true,ZIndex=15,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Bonus",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.492726,0,0.3895,0),Size=UDim2.new(0.462776,0,0.127339,0),ZIndex=16,Text="+91% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=29,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0873,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Bonus",c="TextLabel",a={F2R="T1168:5949"},p={Position=UDim2.new(0.492726,0,0.3825,0),Size=UDim2.new(0.462776,0,0.127339,0),ZIndex=17,Text="+91% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=29,TextScaled=true,TextColor3=Color3.fromHex("#88f808"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#051f05"),Thickness=0.0873,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="F2R_Shadow_Preview_1",c="Frame",a={F2R=""},p={Position=UDim2.new(0.005541,0,0.031284,0),Size=UDim2.new(0.484889,0,0.966429,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03,0)}}
							}},
							{n="Preview_1",c="Frame",a={F2R="1168:5905"},p={Position=UDim2.new(0.005541,0,0.016785,0),Size=UDim2.new(0.484889,0,0.966429,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6a9fe2")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a76d6")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2059a0"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5906",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.047306,0,0.071905,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5907"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5908"},p={Position=UDim2.new(0.036265,0,0.167115,0),Size=UDim2.new(0.01614,0,0.024533,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5909"},p={Position=UDim2.new(0.318884,0,0.145283,0),Size=UDim2.new(0.015,0,0.0228,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5910"},p={Position=UDim2.new(0.07607,0,0.257708,0),Size=UDim2.new(0.011207,0,0.017034,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5911"},p={Position=UDim2.new(0.060012,0,0.160454,0),Size=UDim2.new(0.014309,0,0.02175,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5912"},p={Position=UDim2.new(0.241175,0,0.238316,0),Size=UDim2.new(0.010992,0,0.016708,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5913"},p={Position=UDim2.new(0.212329,0,0.246927,0),Size=UDim2.new(0.007659,0,0.011641,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5914"},p={Position=UDim2.new(0.032897,0,0.149998,0),Size=UDim2.new(0.036185,0,0.055001,0),ZIndex=7,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5915"},p={Position=UDim2.new(0.41118,0,0.175,0),Size=UDim2.new(0.032894,0,0.049999,0),ZIndex=8,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5916"},p={Position=UDim2.new(0.394743,0,0.825,0),Size=UDim2.new(0.039473,0,0.059999,0),ZIndex=9,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5917"},p={Position=UDim2.new(0.016449,0,0.750003,0),Size=UDim2.new(0.029606,0,0.045002,0),ZIndex=10,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5918",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.276315,0,-0.165,0),Size=UDim2.new(0.874999,0,1.33,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5919"},p={Position=UDim2.new(0.082232,0,0.300001,0),Size=UDim2.new(0.3125,0,0.475,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=4,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_9731",c="ImageLabel",a={F2R="1168:5920"},p={Position=UDim2.new(0.024673,0,0.475,0),Size=UDim2.new(0.345394,0,0.525,0),ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_4444",c="ImageLabel",a={F2R="1168:5921"},p={Position=UDim2.new(0.271381,0,0.5375,0),Size=UDim2.new(0.328948,0,0.500002,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-5,ZIndex=6,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_2905",c="ImageLabel",a={F2R="1168:5922"},p={Position=UDim2.new(0.106906,0,0.550002,0),Size=UDim2.new(0.328948,0,0.500002,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=4,ZIndex=7,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_7730",c="ImageLabel",a={F2R="1168:5923"},p={Position=UDim2.new(0.271381,0,0.275,0),Size=UDim2.new(0.3125,0,0.475,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.560505,0,0.0625,0),Size=UDim2.new(0.402787,0,0.202588,0),ZIndex=9,Text="+21.6K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:5924"},p={Position=UDim2.new(0.560505,0,0.055001,0),Size=UDim2.new(0.402787,0,0.202588,0),ZIndex=10,Text="+21.6K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.374043,0,0.285159,0),Size=UDim2.new(0.579899,0,0.083321,0),ZIndex=11,Text="SPEED FROM 3 HOURS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1141,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5925"},p={Position=UDim2.new(0.374043,0,0.27816,0),Size=UDim2.new(0.579899,0,0.083321,0),ZIndex=12,Text="SPEED FROM 3 HOURS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1141,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5926"},p={Position=UDim2.new(0.578951,0,0.694238,0),Size=UDim2.new(0.381579,0,0.28875,0),ZIndex=13},k={
									{n="Lip",c="Frame",a={F2R="1168:5927"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15367,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.0552,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5928"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.14861,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5929"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382554,0,0.878195,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5930"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.14861,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5931"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15367,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5932"},p={Position=UDim2.new(0,0,0.194417,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5933"},p={Position=UDim2.new(0.163705,0,0.072792,0),Size=UDim2.new(0.167725,0,0.633329,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5934"},p={Position=UDim2.new(0.074987,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5935"},p={Position=UDim2.new(0.052491,0,0.127016,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5936"},p={Position=UDim2.new(0,0,0.149423,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5937"},p={Position=UDim2.new(-0.052491,0,0.127016,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5938"},p={Position=UDim2.new(-0.074987,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5939"},p={Position=UDim2.new(-0.052491,0,0.022035,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5940"},p={Position=UDim2.new(0,0,-0.000372,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5941"},p={Position=UDim2.new(0.052491,0,0.022035,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5942"},p={Position=UDim2.new(0,0,0.179507,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5943"},p={Position=UDim2.new(0,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.361128,0,-0.011707,0),Size=UDim2.new(0.464155,0,0.891467,0),ZIndex=2,Text="179",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.221},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0259,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5945"},p={Position=UDim2.new(0.361128,0,-0.058143,0),Size=UDim2.new(0.464155,0,0.891467,0),ZIndex=3,Text="179",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.221},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0259,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4822"},p={Position=UDim2.new(0.388158,0,0.694238,0),Size=UDim2.new(0.164474,0,0.250001,0),ZIndex=14},k={
									{n="Lip",c="Frame",a={F2R="1169:4823"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4824"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4825"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.887523,0,1.014312,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4826"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4827"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4842"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="1168:5948"},p={Position=UDim2.new(1.319079,0,0.106251,0),Size=UDim2.new(0.16612,0,0.252502,0),Visible=false,ClipsDescendants=true,ZIndex=15,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Bonus",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.492726,0,0.3895,0),Size=UDim2.new(0.462776,0,0.127339,0),ZIndex=16,Text="+91% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=29,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0873,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Bonus",c="TextLabel",a={F2R="1168:5949"},p={Position=UDim2.new(0.492726,0,0.3825,0),Size=UDim2.new(0.462776,0,0.127339,0),ZIndex=17,Text="+91% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=29,TextScaled=true,TextColor3=Color3.fromHex("#88f808"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#051f05"),Thickness=0.0873,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}},
							{n="F2R_Shadow_Preview_2",c="Frame",a={F2R=""},p={Position=UDim2.new(0.509571,0,0.031284,0),Size=UDim2.new(0.484889,0,0.966429,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03,0)}}
							}},
							{n="Preview_2",c="Frame",a={F2R="1168:5950"},p={Position=UDim2.new(0.509571,0,0.016785,0),Size=UDim2.new(0.484889,0,0.966429,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.03,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6a89d4")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#2a57c2")),ColorSequenceKeypoint.new(1,Color3.fromHex("#204192"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Pattern",c="ImageLabel",a={F2R="1168:5951",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.047306,0,0.071905,0)}},
								{n="Sparkles",c="Frame",a={F2R="1168:5952"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5953"},p={Position=UDim2.new(0.036265,0,0.167115,0),Size=UDim2.new(0.01614,0,0.024533,0),ZIndex=1,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5954"},p={Position=UDim2.new(0.318884,0,0.145283,0),Size=UDim2.new(0.015,0,0.0228,0),ZIndex=2,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5955"},p={Position=UDim2.new(0.07607,0,0.257708,0),Size=UDim2.new(0.011207,0,0.017034,0),ZIndex=3,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5956"},p={Position=UDim2.new(0.060012,0,0.160454,0),Size=UDim2.new(0.014309,0,0.02175,0),ZIndex=4,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5957"},p={Position=UDim2.new(0.241175,0,0.238316,0),Size=UDim2.new(0.010992,0,0.016708,0),ZIndex=5,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5958"},p={Position=UDim2.new(0.212329,0,0.246927,0),Size=UDim2.new(0.007659,0,0.011641,0),ZIndex=6,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5959"},p={Position=UDim2.new(0.049343,0,0.099999,0),Size=UDim2.new(0.039473,0,0.059999,0),ZIndex=7,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5960"},p={Position=UDim2.new(0.394743,0,0.149998,0),Size=UDim2.new(0.032894,0,0.049999,0),ZIndex=8,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5961"},p={Position=UDim2.new(0.032897,0,0.850002,0),Size=UDim2.new(0.036185,0,0.055001,0),ZIndex=9,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5962"},p={Position=UDim2.new(0.41118,0,0.825,0),Size=UDim2.new(0.039473,0,0.059999,0),ZIndex=10,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5963"},p={Position=UDim2.new(0.23026,0,0.025002,0),Size=UDim2.new(0.042764,0,0.065001,0),ZIndex=11,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}},
									{n="Sparkle",c="ImageLabel",a={F2R="1168:5964"},p={Position=UDim2.new(0.427625,0,0.499998,0),Size=UDim2.new(0.029606,0,0.045002,0),ZIndex=12,Image=(IMG["etoile4"] or ""),ImageTransparency=0.15,ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="Rays",c="ImageLabel",a={F2R="1168:5965",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.276315,0,-0.165,0),Size=UDim2.new(0.874999,0,1.33,0),ZIndex=3,Image=(IMG["7a1521f2"] or ""),ImageTransparency=0.25,ScaleType=Enum.ScaleType.Fit}},
								{n="Icon",c="ImageLabel",a={F2R="1168:5966"},p={Position=UDim2.new(0.024673,0,-0.024998,0),Size=UDim2.new(0.279606,0,0.425001,0),ZIndex=4,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_6819",c="ImageLabel",a={F2R="1168:5967"},p={Position=UDim2.new(-0.008224,0,0.4125,0),Size=UDim2.new(0.345394,0,0.525,0),ZIndex=5,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_5287",c="ImageLabel",a={F2R="1168:5968"},p={Position=UDim2.new(0.263156,0,0.799998,0),Size=UDim2.new(0.279606,0,0.425001,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-5,ZIndex=6,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_1283",c="ImageLabel",a={F2R="1168:5969"},p={Position=UDim2.new(0.090457,0,0.800001,0),Size=UDim2.new(0.3125,0,0.475,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=3,ZIndex=7,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_6812",c="ImageLabel",a={F2R="1168:5970"},p={Position=UDim2.new(0.246713,0,0.587499,0),Size=UDim2.new(0.296051,0,0.449998,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-6,ZIndex=8,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_296",c="ImageLabel",a={F2R="1168:5971"},p={Position=UDim2.new(0.049342,0,0.600001,0),Size=UDim2.new(0.3125,0,0.475,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=5,ZIndex=9,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_4998",c="ImageLabel",a={F2R="1168:5972"},p={Position=UDim2.new(0.271377,0,0.362501,0),Size=UDim2.new(0.296051,0,0.449998,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-8,ZIndex=10,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="Icon_5693",c="ImageLabel",a={F2R="1168:5973"},p={Position=UDim2.new(0.05757,0,0.374999,0),Size=UDim2.new(0.296051,0,0.449998,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=8,ZIndex=11,Image=(IMG["3416a49c"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Gain",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.535832,0,0.0625,0),Size=UDim2.new(0.42564,0,0.202588,0),ZIndex=12,Text="+57.6K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Gain",c="TextLabel",a={F2R="1168:5974"},p={Position=UDim2.new(0.535832,0,0.055001,0),Size=UDim2.new(0.42564,0,0.202588,0),ZIndex=13,Text="+57.6K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=47,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0453,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.371187,0,0.285159,0),Size=UDim2.new(0.582756,0,0.083321,0),ZIndex=14,Text="SPEED FROM 8 HOURS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1141,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="ItemName",c="TextLabel",a={F2R="1168:5975"},p={Position=UDim2.new(0.371187,0,0.27816,0),Size=UDim2.new(0.582756,0,0.083321,0),ZIndex=15,Text="SPEED FROM 8 HOURS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,LineHeight=1.231},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1141,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="BuyButton",c="TextButton",a={F2R="1168:5976"},p={Position=UDim2.new(0.578951,0,0.694238,0),Size=UDim2.new(0.381579,0,0.28875,0),ZIndex=16},k={
									{n="Lip",c="Frame",a={F2R="1168:5977"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#5b920e"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15367,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.0552,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1168:5978"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.14861,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6eff03")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5dff00"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1168:5979"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.382554,0,0.878195,0)}},
										{n="Rim",c="Frame",a={F2R="1168:5980"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.14861,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05958,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1168:5981"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.15367,0)}}
									}},
									{n="Content",c="Frame",a={F2R="1168:5982"},p={Position=UDim2.new(0,0,0.194417,0),Size=UDim2.new(1,0,0.625,0),ZIndex=4},k={
										{n="RobuxIcon",c="Frame",a={F2R="1168:5983"},p={Position=UDim2.new(0.163705,0,0.072792,0),Size=UDim2.new(0.167725,0,0.633329,0),ZIndex=1},k={
											{n="Outline",c="ImageLabel",a={F2R="1168:5984"},p={Position=UDim2.new(0.074987,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=1,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5985"},p={Position=UDim2.new(0.052491,0,0.127016,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=2,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5986"},p={Position=UDim2.new(0,0,0.149423,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=3,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5987"},p={Position=UDim2.new(-0.052491,0,0.127016,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=4,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5988"},p={Position=UDim2.new(-0.074987,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=5,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5989"},p={Position=UDim2.new(-0.052491,0,0.022035,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=6,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5990"},p={Position=UDim2.new(0,0,-0.000372,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=7,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5991"},p={Position=UDim2.new(0.052491,0,0.022035,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=8,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Outline",c="ImageLabel",a={F2R="1168:5992"},p={Position=UDim2.new(0,0,0.179507,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=9,Image=(IMG["db9e951b"] or ""),ScaleType=Enum.ScaleType.Fit}},
											{n="Icon",c="ImageLabel",a={F2R="1168:5993"},p={Position=UDim2.new(0,0,0.074525,0),Size=UDim2.new(1,0,0.851128,0),ZIndex=10,Image=(IMG["0d0cd0c7"] or ""),ScaleType=Enum.ScaleType.Fit}}
										}},
										{n="F2R_Shadow_Price",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.361128,0,-0.011707,0),Size=UDim2.new(0.509073,0,0.891467,0),ZIndex=2,Text="399",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.221},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0259,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}},
										{n="Price",c="TextLabel",a={F2R="1168:5995"},p={Position=UDim2.new(0.361128,0,-0.058143,0),Size=UDim2.new(0.509073,0,0.891467,0),ZIndex=3,Text="399",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=37,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.221},k={
											{c="UITextSizeConstraint",p={MinTextSize=8}},
											{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0259,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
										}}
									}}
								}},
								{n="GiftButton",c="TextButton",a={F2R="1169:4843"},p={Position=UDim2.new(0.388158,0,0.694238,0),Size=UDim2.new(0.164474,0,0.250001,0),ZIndex=17},k={
									{n="Lip",c="Frame",a={F2R="1169:4844"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#683087"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}},
										{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.056,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
									}},
									{n="Face",c="Frame",a={F2R="1169:4845"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
										{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c87eec")),ColorSequenceKeypoint.new(1,Color3.fromHex("#b34ce5"))}),Rotation=90}},
										{n="Quilt",c="ImageLabel",a={F2R="1169:4846"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.887523,0,1.014312,0)},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}}
										}},
										{n="Rim",c="Frame",a={F2R="1169:4847"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
											{c="UICorner",p={CornerRadius=UDim.new(0.17485,0)}},
											{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05957,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(0.55,0.4),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
										}}
									}},
									{n="Shade",c="Frame",a={F2R="1169:4848"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
										{c="UICorner",p={CornerRadius=UDim.new(0.18001,0)}}
									}},
									{n="UI_Icon_Gift",c="ImageLabel",a={F2R="1169:4863"},p={Position=UDim2.new(0.144991,0,0.091184,0),Size=UDim2.new(0.710001,0,0.710001,0),ClipsDescendants=true,ZIndex=4,Image=(IMG["8a4b0198"] or ""),ScaleType=Enum.ScaleType.Fit}}
								}},
								{n="GainIcon",c="ImageLabel",a={F2R="1168:5998"},p={Position=UDim2.new(1.319079,0,0.106251,0),Size=UDim2.new(0.16612,0,0.252502,0),Visible=false,ClipsDescendants=true,ZIndex=18,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
								{n="F2R_Shadow_Bonus",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.449967,0,0.3895,0),Size=UDim2.new(0.505626,0,0.127339,0),ZIndex=19,Text="+129% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=29,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0873,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}},
								{n="Bonus",c="TextLabel",a={F2R="1168:5999"},p={Position=UDim2.new(0.449967,0,0.3825,0),Size=UDim2.new(0.505626,0,0.127339,0),ZIndex=20,Text="+129% MORE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=29,TextScaled=true,TextColor3=Color3.fromHex("#88f808"),TextXAlignment=Enum.TextXAlignment.Right,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.233},k={
									{c="UITextSizeConstraint",p={MinTextSize=8}},
									{c="UIStroke",p={Color=Color3.fromHex("#051f05"),Thickness=0.0873,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
								}}
							}}
						}}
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

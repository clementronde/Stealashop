--!nonstrict
-- f2r_ui_ameliorations.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 953:4669 « UI_Upgrades — Defense · téléphone 844 × 390 v4 » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_Upgrades_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_Upgrades_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_Upgrades, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   026e03ab : Icon 96x96 -> data/images/026e03ab.png
--   15b89164 : Icon 96x96 -> data/images/15b89164.png
--   42d764a9 : StarIcon 96x96 -> data/images/42d764a9.png (calque caché : inutile)
--   677fb272 : Icon 96x96 -> data/images/677fb272.png
--   91dd6f22 : Icon 128x128 -> data/images/91dd6f22.png
--   c55f2a8b : Icon 96x96 -> data/images/c55f2a8b.png
--   cc407469 : Icon 256x256 -> data/images/cc407469.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   137df22a = rbxassetid://87205372288170 : icône Offline Time (Money, rang 2) (PNG exporté de Figma (data/images/137df22a.png), à publier | ID d'Image repris de Config/SkillTree ou des scripts UI (correspondance par le nom), à confirmer en lecture du DEV)
--   214bdeef = rbxassetid://113386846132929 : Weld Surface (losanges en tuile des boutons) (PNG exporté de Figma (data/images/214bdeef.png) ; à publier ou à remplacer par Quilt si Clément confirme que c'est la même texture)
--   2ad3da3d = rbxassetid://106796926466727 : Pattern (motif de points, tuile) (Decal 120051321046632 -> Texture (lot 19, PreloadAsync Success))
--   3e1c6292 = rbxassetid://136054647571033 : icône Box Luck (Money, rang 1) (PNG exporté de Figma (data/images/3e1c6292.png), à publier | ID d'Image repris de Config/SkillTree ou des scripts UI (correspondance par le nom), à confirmer en lecture du DEV)
--   3f94caf2 = rbxassetid://3014551673 : Studs (motif de la plaque du bandeau) (image déjà dans le DEV (BB_Rarest.Plaque.Studs), non republiée)
--   48d6dcc4 = rbxassetid://113386846132929 : Quilt (motif de CLAIM et de la croix) (Decal 75195276960665 -> Texture (lot 19))
--   63a95130 = rbxassetid://70682642272028 : Sunburst (soleil des boutons) (Boutons_valides.md : rbxassetid://70682642272028 (caché sur BUY))
--   6798aa54 = rbxassetid://105184095154255 : icône d'argent du solde (BalanceBox.CashIcon, UI_Upgrades) (Texture du Decal UI_Icon_Reward_Cash (Decal 122984746669099, lu par LoadAsset le 14/12) : 105184095154255 charge dans un ImageLabel ; l'ID du Decal ne charge pas)
--
local DRY_RUN = true
-- Capture d'une vue (facultatif) : POSE = { Tab = "AbuseTab", Sections = { "AdminAbuseSection" } } ; nil = état par défaut de la maquette.
local POSE: { Tab: string, Sections: { string }? }? = nil

local SCREEN = "UI_Upgrades_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_Upgrades"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui_ameliorations.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui_ameliorations.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["137df22a"] = "rbxassetid://87205372288170", -- Icon
	["214bdeef"] = "rbxassetid://113386846132929", -- Rectangle 3
	["2ad3da3d"] = "rbxassetid://106796926466727", -- Pattern
	["3e1c6292"] = "rbxassetid://136054647571033", -- Icon
	["3f94caf2"] = "rbxassetid://3014551673", -- Studs (caché dans la maquette)
	["48d6dcc4"] = "rbxassetid://113386846132929", -- Quilt
	["63a95130"] = "rbxassetid://70682642272028", -- Sunburst_spin (caché dans la maquette)
	["6798aa54"] = "rbxassetid://105184095154255", -- CashIcon
}
local DECALS = {
	["026e03ab"] = "72693469252715", -- Icon
	["15b89164"] = "", -- Icon
	["42d764a9"] = "139590649159042", -- StarIcon (caché dans la maquette)
	["677fb272"] = "", -- Icon
	["91dd6f22"] = "89720147123949", -- Icon
	["c55f2a8b"] = "137845560560412", -- Icon
	["cc407469"] = "106090757235680", -- Icon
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
	{n="Root",c="Frame",a={F2R="953:4671"},p={Position=UDim2.new(0.490521,0,0.555128,0),Size=UDim2.new(0.962085,0,0.828205,0),AnchorPoint=Vector2.new(0.5,0.5),ZIndex=1},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=2.51393,DominantAxis=Enum.DominantAxis.Width}},
		{n="Window",c="Frame",a={F2R="953:4672"},p={Position=UDim2.new(0.162562,0,0.021672,0),Size=UDim2.new(0.837438,0,0.978328,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=0.00869,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="Studs",c="ImageLabel",a={F2R="953:4673"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1,Image=(IMG["3f94caf2"] or ""),ImageTransparency=0.994,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.036318,0,0.156304,0)}},
			{n="InnerLine",c="Frame",a={F2R="953:4674"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
				{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.0029,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="F2R_Shadow_Header",c="Frame",a={F2R=""},p={Position=UDim2.new(-0.014706,0,-0.012013,0),Size=UDim2.new(1.029412,0,0.164557,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.1},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05385,0)}}
			}},
			{n="Header",c="Frame",a={F2R="953:4675"},p={Position=UDim2.new(-0.014706,0,-0.022152,0),Size=UDim2.new(1.029412,0,0.164557,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.05385,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff7ac8")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0388f"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.04402,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.004,0,0,0),Size=UDim2.new(0.991999,0,0.044019,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.65}},
				{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.004,0,0.947173,0),Size=UDim2.new(0.991999,0,0.052827,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.78}},
				{n="HeaderFill",c="Frame",a={F2R="953:4676"},p={Position=UDim2.new(0,0,0.396192,0),Size=UDim2.new(0.689937,0,0.396154,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#f059ac")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0388f"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06665,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Studs",c="ImageLabel",a={F2R="953:4677"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.689937,0,0.792308,0),Visible=false,ZIndex=4,Image=(IMG["3f94caf2"] or ""),ImageTransparency=0.6,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.04928,0,1.15534,0)}},
				{n="Gloss",c="Frame",a={F2R="953:4678"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.689937,0,0.792308,0),Visible=false,ZIndex=5,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.0009,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.4401,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.51,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5299,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5599,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.7096,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.8294,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9991,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=2.6,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.0009,1),NumberSequenceKeypoint.new(0.4401,1),NumberSequenceKeypoint.new(0.51,0.78),NumberSequenceKeypoint.new(0.5299,1),NumberSequenceKeypoint.new(0.5599,0.82),NumberSequenceKeypoint.new(0.7096,1),NumberSequenceKeypoint.new(0.8294,0.86),NumberSequenceKeypoint.new(0.9991,1),NumberSequenceKeypoint.new(1,1)})}}
				}},
				{n="HeaderLine",c="Frame",a={F2R="953:4679"},p={Position=UDim2.new(0,0,0.757135,0),Size=UDim2.new(0.689937,0,0.035212,0),Visible=false,ZIndex=6,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0}},
				{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.031429,0,0.280769,0),Size=UDim2.new(0.195714,0,0.538462,0),ZIndex=7,Text="Upgrades",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#1b1b24"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=0.985},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.02517,0),PaddingBottom=UDim.new(0.02517,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.1016,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Title",c="TextLabel",a={F2R="953:4680"},p={Position=UDim2.new(0.031429,0,0.25,0),Size=UDim2.new(0.195714,0,0.538462,0),ZIndex=8,Text="Upgrades",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=0.985},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.02517,0),PaddingBottom=UDim.new(0.02517,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e3e9f2"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.1016,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BalanceBox",c="Frame",a={F2R="953:4682"},p={Position=UDim2.new(0.753103,0,0.192615,0),Size=UDim2.new(0.141186,0,0.615385,0),ClipsDescendants=true,ZIndex=9,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.4},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.0625,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.04688,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="CashIcon",c="ImageLabel",a={F2R="953:4683"},p={Position=UDim2.new(0.096125,0,0.03125,0),Size=UDim2.new(0.342305,0,0.9375,0),ZIndex=1,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
					{n="F2R_Shadow_BalanceLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.478883,0,0.233344,0),Size=UDim2.new(0.433067,0,0.578822,0),ZIndex=2,Text="5.2M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.188},k={
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0952,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="BalanceLabel",c="TextLabel",a={F2R="953:4684"},p={Position=UDim2.new(0.478883,0,0.1875,0),Size=UDim2.new(0.433067,0,0.578822,0),ZIndex=3,Text="5.2M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.188},k={
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0952,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="CloseButton",c="TextButton",a={F2R="953:4685"},p={Position=UDim2.new(0.935144,0,-0.008332,0),Size=UDim2.new(0.047412,0,0.102025,0),ZIndex=5},k={
				{n="Lip",c="Frame",a={F2R="953:4686"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06486,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Face",c="Frame",a={F2R="953:4687"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17855,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
					{n="Quilt",c="ImageLabel",a={F2R="953:4688"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.905397,0,1.034739,0)}},
					{n="Rim",c="Frame",a={F2R="953:4689"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17855,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04016,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
					}}
				}},
				{n="Shade",c="Frame",a={F2R="953:4690"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}}
				}},
				{n="LabelShadow",c="TextLabel",a={F2R="953:4691"},p={Position=UDim2.new(0.187562,0,0.125031,0),Size=UDim2.new(0.625,0,0.781266,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.186},k={
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.137,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="XLabel",c="TextLabel",a={F2R="953:4693"},p={Position=UDim2.new(0.187562,0,0.062531,0),Size=UDim2.new(0.625,0,0.781266,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=25,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.186},k={
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.137,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="List",c="ScrollingFrame",a={F2R="953:4695"},p={Position=UDim2.new(0.011765,0,0.158228,0),Size=UDim2.new(0.976471,0,0.791139,0),ZIndex=6,ScrollBarThickness=0,CanvasSize=UDim2.new(0,0,0,0),ScrollingEnabled=false},k={
				{n="F2R_Shadow_Preview_Curtain",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.012,0),Size=UDim2.new(1,0,0.232,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#0a0d12"),BackgroundTransparency=0.35},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}}
				}},
				{n="Preview_Curtain",c="Frame",a={F2R="953:4696"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.232,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6fd8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1b80e0"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02586,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Pattern",c="ImageLabel",a={F2R="953:4697",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.9,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.034627,0,0.396414,0)}},
					{n="IconTile",c="Frame",a={F2R="953:4698"},p={Position=UDim2.new(0.012048,0,0.137931,0),Size=UDim2.new(0.063253,0,0.724138,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.58},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.14286,0)}},
						{n="Icon",c="ImageLabel",a={F2R="953:4699"},p={Position=UDim2.new(0.071429,0,0.071429,0),Size=UDim2.new(0.857143,0,0.857143,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["cc407469"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="SkillName",c="TextLabel",a={F2R="953:4700"},p={Position=UDim2.new(0.087349,0,0.172414,0),Size=UDim2.new(0.125,0,0.279432,0),ZIndex=3,Text="LOCK TIME",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0875,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Pips",c="Frame",a={F2R="953:4701"},p={Position=UDim2.new(0.087349,0,0.594828,0),Size=UDim2.new(0.158133,0,0.206897,0),ZIndex=4},k={
						{n="Pip_1",c="Frame",a={F2R="953:4702"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4703"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4704"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_2",c="Frame",a={F2R="953:4705"},p={Position=UDim2.new(0.257143,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4706"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4707"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_3",c="Frame",a={F2R="953:4708"},p={Position=UDim2.new(0.514286,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4709"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4710"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_4",c="Frame",a={F2R="953:4711"},p={Position=UDim2.new(0.771429,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4712"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4713"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}}
					}},
					{n="LevelLabel",c="TextLabel",a={F2R="953:4714"},p={Position=UDim2.new(0.25753,0,0.551724,0),Size=UDim2.new(0.071084,0,0.279432,0),ZIndex=5,Text="LV 1/4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ValueLabel",c="TextLabel",a={F2R="953:4715"},p={Position=UDim2.new(0.494729,0,0.258621,0),Size=UDim2.new(0.13253,0,0.372994,0),ZIndex=6,Text="60s<font color=\"#ffe45c\"> </font>→<font color=\"#ffe45c\"> </font><font color=\"#9aff09\">90s</font>",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.188},k={
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0842,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="BuyButton",c="TextButton",a={F2R="953:4716"},p={Position=UDim2.new(0.774432,0,0.12069,0),Size=UDim2.new(0.213521,0,0.758621,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="953:4717"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="953:4718"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="953:4719"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.083934,0,0.304262,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="953:4720"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="953:4722"},p={Position=UDim2.new(-0.386195,0,-1.037509,0),Size=UDim2.new(1.206894,0,3.225001,0),Visible=false,ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_PriceLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.572416,0,0.266659,0),Size=UDim2.new(0.246865,0,0.38589,0),ZIndex=5,Text="1.8M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="PriceLabel",c="TextLabel",a={F2R="953:4723"},p={Position=UDim2.new(0.572416,0,0.233318,0),Size=UDim2.new(0.246865,0,0.38589,0),ZIndex=6,Text="1.8M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="CashIcon",c="ImageLabel",a={F2R="953:4724"},p={Position=UDim2.new(0,0,-0.066682,0),Size=UDim2.new(0.372413,0,1.066659,0),ZIndex=7,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
				}},
				{n="F2R_Shadow_Preview_GlassThickness",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.268,0),Size=UDim2.new(1,0,0.232,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#0a0d12"),BackgroundTransparency=0.35},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}}
				}},
				{n="Preview_GlassThickness",c="Frame",a={F2R="953:4725"},p={Position=UDim2.new(0,0,0.256,0),Size=UDim2.new(1,0,0.232,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6fd8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1b80e0"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02586,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Pattern",c="ImageLabel",a={F2R="953:4726",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.9,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.034627,0,0.396414,0)}},
					{n="IconTile",c="Frame",a={F2R="953:4727"},p={Position=UDim2.new(0.012048,0,0.137931,0),Size=UDim2.new(0.063253,0,0.724138,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.58},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.14286,0)}},
						{n="Icon",c="ImageLabel",a={F2R="953:4728"},p={Position=UDim2.new(0.071429,0,0.071429,0),Size=UDim2.new(0.857143,0,0.857143,0),ZIndex=1,Image=(IMG["15b89164"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="SkillName",c="TextLabel",a={F2R="953:4729"},p={Position=UDim2.new(0.087349,0,0.172414,0),Size=UDim2.new(0.108434,0,0.279432,0),ZIndex=3,Text="DOOR HP",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0875,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Pips",c="Frame",a={F2R="953:4730"},p={Position=UDim2.new(0.087349,0,0.594828,0),Size=UDim2.new(0.198795,0,0.206897,0),ZIndex=4},k={
						{n="Pip_1",c="Frame",a={F2R="953:4731"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4732"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4733"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_2",c="Frame",a={F2R="953:4734"},p={Position=UDim2.new(0.204545,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4735"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4736"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_3",c="Frame",a={F2R="953:4737"},p={Position=UDim2.new(0.409091,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4738"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4739"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_4",c="Frame",a={F2R="953:4740"},p={Position=UDim2.new(0.613636,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4741"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4742"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_5",c="Frame",a={F2R="953:4743"},p={Position=UDim2.new(0.818182,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4744"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4745"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}}
					}},
					{n="LevelLabel",c="TextLabel",a={F2R="953:4746"},p={Position=UDim2.new(0.298193,0,0.551724,0),Size=UDim2.new(0.070783,0,0.279432,0),ZIndex=5,Text="LV 2/5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ValueLabel",c="TextLabel",a={F2R="953:4747"},p={Position=UDim2.new(0.464608,0,0.258621,0),Size=UDim2.new(0.192771,0,0.372994,0),ZIndex=6,Text="38 HP<font color=\"#ffe45c\"> </font>→<font color=\"#ffe45c\"> </font><font color=\"#9aff09\">42 HP</font>",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.188},k={
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0842,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="BuyButton",c="TextButton",a={F2R="953:4748"},p={Position=UDim2.new(0.774432,0,0.12069,0),Size=UDim2.new(0.213521,0,0.758621,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="953:4749"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="953:4750"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="953:4751"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.083934,0,0.304262,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="953:4752"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="953:4754"},p={Position=UDim2.new(-0.386195,0,-1.037509,0),Size=UDim2.new(1.206894,0,3.225001,0),Visible=false,ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_PriceLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.565532,0,0.266659,0),Size=UDim2.new(0.276489,0,0.38589,0),ZIndex=5,Text="7.7M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="PriceLabel",c="TextLabel",a={F2R="953:4755"},p={Position=UDim2.new(0.565532,0,0.233318,0),Size=UDim2.new(0.276489,0,0.38589,0),ZIndex=6,Text="7.7M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="CashIcon",c="ImageLabel",a={F2R="953:4756"},p={Position=UDim2.new(0,0,-0.066682,0),Size=UDim2.new(0.372413,0,1.066659,0),ZIndex=7,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="Shade",c="Frame",a={F2R="953:4757"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.65},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
						}}
					}}
				}},
				{n="F2R_Shadow_Preview_GlassRegen",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.524,0),Size=UDim2.new(1,0,0.232,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#0a0d12"),BackgroundTransparency=0.35},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}}
				}},
				{n="Preview_GlassRegen",c="Frame",a={F2R="953:4758"},p={Position=UDim2.new(0,0,0.512,0),Size=UDim2.new(1,0,0.232,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6fd8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1b80e0"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02586,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Pattern",c="ImageLabel",a={F2R="953:4759",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.9,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.034627,0,0.396414,0)}},
					{n="IconTile",c="Frame",a={F2R="953:4760"},p={Position=UDim2.new(0.012048,0,0.137931,0),Size=UDim2.new(0.063253,0,0.724138,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.58},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.14286,0)}},
						{n="Icon",c="ImageLabel",a={F2R="953:4761"},p={Position=UDim2.new(0.071429,0,0.071429,0),Size=UDim2.new(0.857143,0,0.857143,0),ZIndex=1,Image=(IMG["677fb272"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="SkillName",c="TextLabel",a={F2R="953:4762"},p={Position=UDim2.new(0.087349,0,0.172414,0),Size=UDim2.new(0.161145,0,0.279432,0),ZIndex=3,Text="DOOR REPAIR",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0875,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Pips",c="Frame",a={F2R="953:4763"},p={Position=UDim2.new(0.087349,0,0.594828,0),Size=UDim2.new(0.198795,0,0.206897,0),ZIndex=4},k={
						{n="Pip_1",c="Frame",a={F2R="953:4764"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4765"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4766"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_2",c="Frame",a={F2R="953:4767"},p={Position=UDim2.new(0.204545,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4768"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4769"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_3",c="Frame",a={F2R="953:4770"},p={Position=UDim2.new(0.409091,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4771"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4772"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_4",c="Frame",a={F2R="953:4773"},p={Position=UDim2.new(0.613636,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4774"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4775"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_5",c="Frame",a={F2R="953:4776"},p={Position=UDim2.new(0.818182,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4777"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4778"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}}
					}},
					{n="LevelLabel",c="TextLabel",a={F2R="953:4779"},p={Position=UDim2.new(0.298193,0,0.551724,0),Size=UDim2.new(0.072289,0,0.279432,0),ZIndex=5,Text="LV 0/5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ValueLabel",c="TextLabel",a={F2R="953:4780"},p={Position=UDim2.new(0.480422,0,0.258621,0),Size=UDim2.new(0.164458,0,0.372994,0),ZIndex=6,Text="3%/s<font color=\"#ffe45c\"> </font>→<font color=\"#ffe45c\"> </font><font color=\"#9aff09\">4%/s</font>",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.188},k={
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0842,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="BuyButton",c="TextButton",a={F2R="953:4781"},p={Position=UDim2.new(0.774432,0,0.12069,0),Size=UDim2.new(0.213521,0,0.758621,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="953:4782"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="953:4783"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="953:4784"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.083934,0,0.304262,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="953:4785"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="953:4787"},p={Position=UDim2.new(-0.386195,0,-1.037509,0),Size=UDim2.new(1.206894,0,3.225001,0),Visible=false,ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_PriceLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.574123,0,0.266659,0),Size=UDim2.new(0.239812,0,0.38589,0),ZIndex=5,Text="3.5K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="PriceLabel",c="TextLabel",a={F2R="953:4788"},p={Position=UDim2.new(0.574123,0,0.233318,0),Size=UDim2.new(0.239812,0,0.38589,0),ZIndex=6,Text="3.5K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="CashIcon",c="ImageLabel",a={F2R="953:4789"},p={Position=UDim2.new(0,0,-0.066682,0),Size=UDim2.new(0.372413,0,1.066659,0),ZIndex=7,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}}
				}},
				{n="F2R_Shadow_Template",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.012,0),Size=UDim2.new(1,0,0.232,0),Visible=false,ZIndex=7,BackgroundColor3=Color3.fromHex("#0a0d12"),BackgroundTransparency=0.35},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}}
				}},
				{n="Template",c="Frame",a={F2R="953:4822"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.232,0),Visible=false,ClipsDescendants=true,ZIndex=8,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6fd8ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1b80e0"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02586,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="Pattern",c="ImageLabel",a={F2R="953:4823",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.9,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.034627,0,0.396414,0)}},
					{n="IconTile",c="Frame",a={F2R="953:4824"},p={Position=UDim2.new(0.012048,0,0.137931,0),Size=UDim2.new(0.063253,0,0.724138,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.58},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.14286,0)}},
						{n="Icon",c="ImageLabel",a={F2R="953:4825"},p={Position=UDim2.new(0.071429,0,0.071429,0),Size=UDim2.new(0.857143,0,0.857143,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["cc407469"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="SkillName",c="TextLabel",a={F2R="953:4826"},p={Position=UDim2.new(0.087349,0,0.172414,0),Size=UDim2.new(0.125,0,0.279432,0),ZIndex=3,Text="LOCK TIME",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0875,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Pips",c="Frame",a={F2R="953:4827"},p={Position=UDim2.new(0.087349,0,0.594828,0),Size=UDim2.new(0.158133,0,0.206897,0),ZIndex=4},k={
						{n="Pip_1",c="Frame",a={F2R="953:4828"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4829"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4830"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_2",c="Frame",a={F2R="953:4831"},p={Position=UDim2.new(0.257143,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4832"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4833"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_3",c="Frame",a={F2R="953:4834"},p={Position=UDim2.new(0.514286,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4835"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4836"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}},
						{n="Pip_4",c="Frame",a={F2R="953:4837"},p={Position=UDim2.new(0.771429,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{n="Fill",c="Frame",a={F2R="953:4838"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
							}},
							{n="FillGloss",c="Frame",a={F2R="953:4839"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
						}}
					}},
					{n="LevelLabel",c="TextLabel",a={F2R="953:4840"},p={Position=UDim2.new(0.25753,0,0.551724,0),Size=UDim2.new(0.067771,0,0.279432,0),ZIndex=5,Text="LV 1/4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ValueLabel",c="TextLabel",a={F2R="953:4841"},p={Position=UDim2.new(0.494729,0,0.258621,0),Size=UDim2.new(0.13253,0,0.372994,0),ZIndex=6,Text="60s<font color=\"#ffe45c\"> </font>→<font color=\"#ffe45c\"> </font><font color=\"#9aff09\">90s</font>",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.188},k={
						{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0842,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="BuyButton",c="TextButton",a={F2R="953:4842"},p={Position=UDim2.new(0.774432,0,0.12069,0),Size=UDim2.new(0.213521,0,0.758621,0),ZIndex=7},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
						{n="Rectangle 1",c="Frame",a={F2R="953:4843"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Rectangle 2",c="Frame",a={F2R="953:4844"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="Rectangle 3",c="ImageLabel",a={F2R="953:4845"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.083934,0,0.304262,0)},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
						}},
						{n="Group 1",c="Frame",a={F2R="953:4846"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ClipsDescendants=true,ZIndex=4},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
							{n="Sunburst_spin",c="ImageLabel",a={F2R="953:4848"},p={Position=UDim2.new(-0.386195,0,-1.037509,0),Size=UDim2.new(1.206894,0,3.225001,0),Visible=false,ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
						}},
						{n="F2R_Shadow_PriceLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.572416,0,0.266659,0),Size=UDim2.new(0.246865,0,0.38589,0),ZIndex=5,Text="1.8M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="PriceLabel",c="TextLabel",a={F2R="953:4849"},p={Position=UDim2.new(0.572416,0,0.233318,0),Size=UDim2.new(0.246865,0,0.38589,0),ZIndex=6,Text="1.8M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="CashIcon",c="ImageLabel",a={F2R="953:4850"},p={Position=UDim2.new(0,0,-0.066682,0),Size=UDim2.new(0.372413,0,1.066659,0),ZIndex=7,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
					}},
					{n="BestTag",c="TextLabel",a={F2R="A968:4551"},p={Position=UDim2.new(0.012048,0,-0.137931,0),Size=UDim2.new(0.066265,0,0.275862,0),Visible=false,ZIndex=8,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0,Text="BEST",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
						{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.09375,0),PaddingBottom=UDim.new(0.09375,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.09375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="ProposalTag",c="TextLabel",a={F2R="A953:5009"},p={Position=UDim2.new(0.216867,0,0.143121,0),Size=UDim2.new(0.124699,0,0.351724,0),Visible=false,ZIndex=9,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06,Text="PROPOSAL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
						{c="UIPadding",p={PaddingLeft=UDim.new(0.06519,0),PaddingRight=UDim.new(0.06524,0),PaddingTop=UDim.new(0.1323,0),PaddingBottom=UDim.new(0.18673,0)}},
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.07353,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1029,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="ComingSoon",c="TextLabel",a={F2R="M968:4555"},p={Position=UDim2.new(0,0,0.512,0),Size=UDim2.new(1,0,0.232,0),Visible=false,ZIndex=9,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.75,Text="MORE UPGRADES COMING SOON",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#aeb6cc"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}},
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.36028,0),PaddingBottom=UDim.new(0.36028,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#55607a"),Thickness=0.02586,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="AttackPreview",c="Frame",a={F2R="A:1"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=10},k={
					{n="F2R_Shadow_Preview_DoorBreaker",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.012,0),Size=UDim2.new(1,0,0.232,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#0a0d12"),BackgroundTransparency=0.35},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}}
					}},
					{n="Preview_DoorBreaker",c="Frame",a={F2R="A953:4916"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.232,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c77dff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8a2be2"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffc21a"),Thickness=0.0431,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="A953:4917",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.9,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.034627,0,0.396414,0)}},
						{n="IconTile",c="Frame",a={F2R="A953:4918"},p={Position=UDim2.new(0.012048,0,0.137931,0),Size=UDim2.new(0.063253,0,0.724138,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.58},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.14286,0)}},
							{n="Icon",c="ImageLabel",a={F2R="A953:4919"},p={Position=UDim2.new(0.071429,0,0.071429,0),Size=UDim2.new(0.857143,0,0.857143,0),ZIndex=1,Image=(IMG["91dd6f22"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="SkillName",c="TextLabel",a={F2R="A953:4920"},p={Position=UDim2.new(0.087349,0,0.172414,0),Size=UDim2.new(0.185241,0,0.279432,0),ZIndex=3,Text="DOOR BREAKER",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0875,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Pips",c="Frame",a={F2R="A953:4921"},p={Position=UDim2.new(0.087349,0,0.594828,0),Size=UDim2.new(0.198795,0,0.206897,0),ZIndex=4},k={
							{n="Pip_1",c="Frame",a={F2R="A953:4922"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:4923"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:4924"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_2",c="Frame",a={F2R="A953:4925"},p={Position=UDim2.new(0.204545,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:4926"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:4927"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_3",c="Frame",a={F2R="A953:4928"},p={Position=UDim2.new(0.409091,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:4929"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:4930"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_4",c="Frame",a={F2R="A953:4931"},p={Position=UDim2.new(0.613636,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:4932"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:4933"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_5",c="Frame",a={F2R="A953:4934"},p={Position=UDim2.new(0.818182,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:4935"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:4936"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}}
						}},
						{n="LevelLabel",c="TextLabel",a={F2R="A953:4937"},p={Position=UDim2.new(0.298193,0,0.551724,0),Size=UDim2.new(0.066265,0,0.279432,0),ZIndex=5,Text="LV 1/5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ValueLabel",c="TextLabel",a={F2R="A953:4938"},p={Position=UDim2.new(0.440512,0,0.258621,0),Size=UDim2.new(0.240964,0,0.372994,0),ZIndex=6,Text="1.2 dmg<font color=\"#ffe45c\"> </font>→<font color=\"#ffe45c\"> </font><font color=\"#9aff09\">1.4 dmg</font>",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.188},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0842,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="BuyButton",c="TextButton",a={F2R="A953:4939"},p={Position=UDim2.new(0.774432,0,0.12069,0),Size=UDim2.new(0.213521,0,0.758621,0),ZIndex=7},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{n="Rectangle 1",c="Frame",a={F2R="A953:4940"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="A953:4941"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="A953:4942"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.083934,0,0.304262,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="A953:4943"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="A953:4945"},p={Position=UDim2.new(-0.386195,0,-1.037509,0),Size=UDim2.new(1.206894,0,3.225001,0),Visible=false,ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="F2R_Shadow_PriceLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.560348,0,0.266659,0),Size=UDim2.new(0.268025,0,0.38589,0),ZIndex=5,Text="140K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="PriceLabel",c="TextLabel",a={F2R="A953:4946"},p={Position=UDim2.new(0.560348,0,0.233318,0),Size=UDim2.new(0.268025,0,0.38589,0),ZIndex=6,Text="140K",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="CashIcon",c="ImageLabel",a={F2R="A953:4947"},p={Position=UDim2.new(0,0,-0.066682,0),Size=UDim2.new(0.372413,0,1.066659,0),ZIndex=7,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="BestTag",c="TextLabel",a={F2R="A968:4551"},p={Position=UDim2.new(0.012048,0,-0.137931,0),Size=UDim2.new(0.066265,0,0.275862,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0,Text="BEST",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.09375,0),PaddingBottom=UDim.new(0.09375,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.09375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="F2R_Shadow_Preview_BatStun",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.268,0),Size=UDim2.new(1,0,0.232,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#0a0d12"),BackgroundTransparency=0.35},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}}
					}},
					{n="Preview_BatStun",c="Frame",a={F2R="A953:4980"},p={Position=UDim2.new(0,0,0.256,0),Size=UDim2.new(1,0,0.232,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c77dff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8a2be2"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02586,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="A953:4981",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.9,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.034627,0,0.396414,0)}},
						{n="IconTile",c="Frame",a={F2R="A953:4982"},p={Position=UDim2.new(0.012048,0,0.137931,0),Size=UDim2.new(0.063253,0,0.724138,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.58},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.14286,0)}},
							{n="Icon",c="ImageLabel",a={F2R="A953:4983"},p={Position=UDim2.new(0.071429,0,0.071429,0),Size=UDim2.new(0.857143,0,0.857143,0),ZIndex=1,Image=(IMG["c55f2a8b"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="SkillName",c="TextLabel",a={F2R="A953:4984"},p={Position=UDim2.new(0.087349,0,0.172414,0),Size=UDim2.new(0.114458,0,0.279432,0),ZIndex=3,Text="BAT STUN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0875,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Pips",c="Frame",a={F2R="A953:4985"},p={Position=UDim2.new(0.087349,0,0.594828,0),Size=UDim2.new(0.158133,0,0.206897,0),ZIndex=4},k={
							{n="Pip_1",c="Frame",a={F2R="A953:4986"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:4987"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:4988"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_2",c="Frame",a={F2R="A953:4989"},p={Position=UDim2.new(0.257143,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:4990"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:4991"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_3",c="Frame",a={F2R="A953:4992"},p={Position=UDim2.new(0.514286,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:4993"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:4994"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_4",c="Frame",a={F2R="A953:4995"},p={Position=UDim2.new(0.771429,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:4996"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:4997"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}}
						}},
						{n="LevelLabel",c="TextLabel",a={F2R="A953:4998"},p={Position=UDim2.new(0.25753,0,0.551724,0),Size=UDim2.new(0.072289,0,0.279432,0),ZIndex=5,Text="LV 0/4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ValueLabel",c="TextLabel",a={F2R="A953:4999"},p={Position=UDim2.new(0.493976,0,0.258621,0),Size=UDim2.new(0.134036,0,0.372994,0),ZIndex=6,Text="2s → <font color=\"#9aff09\">2.25s</font>",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.188},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0842,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="BuyButton",c="TextButton",a={F2R="A953:5000"},p={Position=UDim2.new(0.774432,0,0.12069,0),Size=UDim2.new(0.213521,0,0.758621,0),ZIndex=7},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{n="Rectangle 1",c="Frame",a={F2R="A953:5001"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="A953:5002"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="A953:5003"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.083934,0,0.304262,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="A953:5004"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="A953:5006"},p={Position=UDim2.new(-0.386195,0,-1.037509,0),Size=UDim2.new(1.206894,0,3.225001,0),Visible=false,ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="F2R_Shadow_PriceLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.574454,0,0.266659,0),Size=UDim2.new(0.239812,0,0.38589,0),ZIndex=5,Text="TBD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="PriceLabel",c="TextLabel",a={F2R="A953:5007"},p={Position=UDim2.new(0.574454,0,0.233318,0),Size=UDim2.new(0.239812,0,0.38589,0),ZIndex=6,Text="TBD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="CashIcon",c="ImageLabel",a={F2R="A953:5008"},p={Position=UDim2.new(0,0,-0.066682,0),Size=UDim2.new(0.372413,0,1.066659,0),ZIndex=7,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="ProposalTag",c="TextLabel",a={F2R="A953:5009"},p={Position=UDim2.new(0.216867,0,0.143121,0),Size=UDim2.new(0.124699,0,0.351724,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06,Text="PROPOSAL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0.06519,0),PaddingRight=UDim.new(0.06524,0),PaddingTop=UDim.new(0.1323,0),PaddingBottom=UDim.new(0.18673,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.07353,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1029,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="F2R_Shadow_Preview_QuickGrab",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.524,0),Size=UDim2.new(1,0,0.232,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#0a0d12"),BackgroundTransparency=0.35},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}}
					}},
					{n="Preview_QuickGrab",c="Frame",a={F2R="A953:5011"},p={Position=UDim2.new(0,0,0.512,0),Size=UDim2.new(1,0,0.232,0),ClipsDescendants=true,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c77dff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8a2be2"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02586,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="A953:5012",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.9,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.034627,0,0.396414,0)}},
						{n="IconTile",c="Frame",a={F2R="A953:5013"},p={Position=UDim2.new(0.012048,0,0.137931,0),Size=UDim2.new(0.063253,0,0.724138,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.58},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.14286,0)}},
							{n="Icon",c="ImageLabel",a={F2R="A953:5014"},p={Position=UDim2.new(0.071429,0,0.071429,0),Size=UDim2.new(0.857143,0,0.857143,0),ZIndex=1,Image=(IMG["026e03ab"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="SkillName",c="TextLabel",a={F2R="A953:5015"},p={Position=UDim2.new(0.087349,0,0.172414,0),Size=UDim2.new(0.146084,0,0.279432,0),ZIndex=3,Text="QUICK GRAB",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0875,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Pips",c="Frame",a={F2R="A953:5016"},p={Position=UDim2.new(0.087349,0,0.594828,0),Size=UDim2.new(0.198795,0,0.206897,0),ZIndex=4},k={
							{n="Pip_1",c="Frame",a={F2R="A953:5017"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:5018"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:5019"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_2",c="Frame",a={F2R="A953:5020"},p={Position=UDim2.new(0.204545,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:5021"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:5022"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_3",c="Frame",a={F2R="A953:5023"},p={Position=UDim2.new(0.409091,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:5024"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:5025"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_4",c="Frame",a={F2R="A953:5026"},p={Position=UDim2.new(0.613636,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:5027"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:5028"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_5",c="Frame",a={F2R="A953:5029"},p={Position=UDim2.new(0.818182,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="A953:5030"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="A953:5031"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}}
						}},
						{n="LevelLabel",c="TextLabel",a={F2R="A953:5032"},p={Position=UDim2.new(0.298193,0,0.551724,0),Size=UDim2.new(0.072289,0,0.279432,0),ZIndex=5,Text="LV 0/5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ValueLabel",c="TextLabel",a={F2R="A953:5033"},p={Position=UDim2.new(0.502259,0,0.258621,0),Size=UDim2.new(0.11747,0,0.372994,0),ZIndex=6,Text="1s → <font color=\"#9aff09\">0.9s</font>",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.188},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0842,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="BuyButton",c="TextButton",a={F2R="A953:5034"},p={Position=UDim2.new(0.774432,0,0.12069,0),Size=UDim2.new(0.213521,0,0.758621,0),ZIndex=7},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{n="Rectangle 1",c="Frame",a={F2R="A953:5035"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="A953:5036"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="A953:5037"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.083934,0,0.304262,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="A953:5038"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="A953:5040"},p={Position=UDim2.new(-0.386195,0,-1.037509,0),Size=UDim2.new(1.206894,0,3.225001,0),Visible=false,ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="F2R_Shadow_PriceLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.574454,0,0.266659,0),Size=UDim2.new(0.239812,0,0.38589,0),ZIndex=5,Text="TBD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="PriceLabel",c="TextLabel",a={F2R="A953:5041"},p={Position=UDim2.new(0.574454,0,0.233318,0),Size=UDim2.new(0.239812,0,0.38589,0),ZIndex=6,Text="TBD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="CashIcon",c="ImageLabel",a={F2R="A953:5042"},p={Position=UDim2.new(0,0,-0.066682,0),Size=UDim2.new(0.372413,0,1.066659,0),ZIndex=7,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="ProposalTag",c="TextLabel",a={F2R="A953:5043"},p={Position=UDim2.new(0.248494,0,0.143121,0),Size=UDim2.new(0.124699,0,0.351724,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06,Text="PROPOSAL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
							{c="UIPadding",p={PaddingLeft=UDim.new(0.06519,0),PaddingRight=UDim.new(0.06524,0),PaddingTop=UDim.new(0.1323,0),PaddingBottom=UDim.new(0.18673,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.07353,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
							{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.1029,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}},
				{n="MoneyPreview",c="Frame",a={F2R="A:2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=11},k={
					{n="F2R_Shadow_Preview_BoxLuck",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.012,0),Size=UDim2.new(1,0,0.232,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#0a0d12"),BackgroundTransparency=0.35},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}}
					}},
					{n="Preview_BoxLuck",c="Frame",a={F2R="M953:5111"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.232,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd23a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e8850c"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffc21a"),Thickness=0.0431,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="M953:5112",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.9,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.034627,0,0.396414,0)}},
						{n="IconTile",c="Frame",a={F2R="M953:5113"},p={Position=UDim2.new(0.012048,0,0.137931,0),Size=UDim2.new(0.063253,0,0.724138,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.58},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.14286,0)}},
							{n="Icon",c="ImageLabel",a={F2R="M953:5114"},p={Position=UDim2.new(0.071429,0,0.071429,0),Size=UDim2.new(0.857143,0,0.857143,0),ZIndex=1,Image=(IMG["3e1c6292"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="SkillName",c="TextLabel",a={F2R="M953:5116"},p={Position=UDim2.new(0.087349,0,0.172414,0),Size=UDim2.new(0.11747,0,0.279432,0),ZIndex=3,Text="BOX LUCK",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0875,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Pips",c="Frame",a={F2R="M953:5117"},p={Position=UDim2.new(0.087349,0,0.594828,0),Size=UDim2.new(0.198795,0,0.206897,0),ZIndex=4},k={
							{n="Pip_1",c="Frame",a={F2R="M953:5118"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="M953:5119"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="M953:5120"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_2",c="Frame",a={F2R="M953:5121"},p={Position=UDim2.new(0.204545,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="M953:5122"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="M953:5123"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_3",c="Frame",a={F2R="M953:5124"},p={Position=UDim2.new(0.409091,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="M953:5125"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="M953:5126"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_4",c="Frame",a={F2R="M953:5127"},p={Position=UDim2.new(0.613636,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="M953:5128"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="M953:5129"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_5",c="Frame",a={F2R="M953:5130"},p={Position=UDim2.new(0.818182,0,0,0),Size=UDim2.new(0.181818,0,1,0),ZIndex=5,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="M953:5131"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="M953:5132"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}}
						}},
						{n="LevelLabel",c="TextLabel",a={F2R="M953:5133"},p={Position=UDim2.new(0.298193,0,0.551724,0),Size=UDim2.new(0.066265,0,0.279432,0),ZIndex=5,Text="LV 1/5",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ValueLabel",c="TextLabel",a={F2R="M953:5134"},p={Position=UDim2.new(0.496235,0,0.258621,0),Size=UDim2.new(0.129518,0,0.372994,0),ZIndex=6,Text="×1.1<font color=\"#ffe45c\"> </font>→<font color=\"#ffe45c\"> </font><font color=\"#9aff09\">×1.2</font>",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.188},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0842,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="BuyButton",c="TextButton",a={F2R="M953:5135"},p={Position=UDim2.new(0.774432,0,0.12069,0),Size=UDim2.new(0.213521,0,0.758621,0),ZIndex=7},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{n="Rectangle 1",c="Frame",a={F2R="M953:5136"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="M953:5137"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="M953:5138"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.083934,0,0.304262,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="M953:5139"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="M953:5141"},p={Position=UDim2.new(-0.386195,0,-1.037509,0),Size=UDim2.new(1.206894,0,3.225001,0),Visible=false,ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="F2R_Shadow_PriceLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.556906,0,0.266659,0),Size=UDim2.new(0.275078,0,0.38589,0),ZIndex=5,Text="4.6M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="PriceLabel",c="TextLabel",a={F2R="M953:5142"},p={Position=UDim2.new(0.556906,0,0.233318,0),Size=UDim2.new(0.275078,0,0.38589,0),ZIndex=6,Text="4.6M",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="CashIcon",c="ImageLabel",a={F2R="M953:5143"},p={Position=UDim2.new(0,0,-0.066682,0),Size=UDim2.new(0.372413,0,1.066659,0),ZIndex=7,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="BestTag",c="TextLabel",a={F2R="M968:4553"},p={Position=UDim2.new(0.012048,0,-0.137931,0),Size=UDim2.new(0.066265,0,0.275862,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#ffc21a"),BackgroundTransparency=0,Text="BEST",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.194},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.25,0)}},
							{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.09375,0),PaddingBottom=UDim.new(0.09375,0)}},
							{c="UITextSizeConstraint",p={MinTextSize=12.734}},
							{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.09375,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="F2R_Shadow_Preview_OfflineTime",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.268,0),Size=UDim2.new(1,0,0.232,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#0a0d12"),BackgroundTransparency=0.35},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}}
					}},
					{n="Preview_OfflineTime",c="Frame",a={F2R="M953:5144"},p={Position=UDim2.new(0,0,0.256,0),Size=UDim2.new(1,0,0.232,0),ClipsDescendants=true,ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.06897,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffd23a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e8850c"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.02586,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
						{n="Pattern",c="ImageLabel",a={F2R="M953:5145",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.9,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.034627,0,0.396414,0)}},
						{n="IconTile",c="Frame",a={F2R="M953:5146"},p={Position=UDim2.new(0.012048,0,0.137931,0),Size=UDim2.new(0.063253,0,0.724138,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#0d0f16"),BackgroundTransparency=0.58},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.14286,0)}},
							{n="Icon",c="ImageLabel",a={F2R="M953:5147"},p={Position=UDim2.new(0.071429,0,0.071429,0),Size=UDim2.new(0.857143,0,0.857143,0),ClipsDescendants=true,ZIndex=1,Image=(IMG["137df22a"] or ""),ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="SkillName",c="TextLabel",a={F2R="M953:5148"},p={Position=UDim2.new(0.087349,0,0.172414,0),Size=UDim2.new(0.159639,0,0.279432,0),ZIndex=3,Text="OFFLINE TIME",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0875,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Pips",c="Frame",a={F2R="M953:5149"},p={Position=UDim2.new(0.087349,0,0.594828,0),Size=UDim2.new(0.158133,0,0.206897,0),ZIndex=4},k={
							{n="Pip_1",c="Frame",a={F2R="M953:5150"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="M953:5151"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="M953:5152"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_2",c="Frame",a={F2R="M953:5153"},p={Position=UDim2.new(0.257143,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="M953:5154"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="M953:5155"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_3",c="Frame",a={F2R="M953:5156"},p={Position=UDim2.new(0.514286,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="M953:5157"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="M953:5158"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}},
							{n="Pip_4",c="Frame",a={F2R="M953:5159"},p={Position=UDim2.new(0.771429,0,0,0),Size=UDim2.new(0.228571,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#10152e"),BackgroundTransparency=0.06},k={
								{c="UIStroke",p={Color=Color3.fromHex("#05070f"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
								{n="Fill",c="Frame",a={F2R="M953:5160"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.75,0),Visible=false,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
									{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c6ff4f")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#7de81a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#55c410"))}),Rotation=90}}
								}},
								{n="FillGloss",c="Frame",a={F2R="M953:5161"},p={Position=UDim2.new(0.0625,0,0.125,0),Size=UDim2.new(0.875,0,0.316667,0),Visible=false,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.78}}
							}}
						}},
						{n="LevelLabel",c="TextLabel",a={F2R="M953:5162"},p={Position=UDim2.new(0.25753,0,0.551724,0),Size=UDim2.new(0.067771,0,0.279432,0),ZIndex=5,Text="LV 1/4",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.235},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.075,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ValueLabel",c="TextLabel",a={F2R="M953:5163"},p={Position=UDim2.new(0.42997,0,0.258621,0),Size=UDim2.new(0.262048,0,0.372994,0),ZIndex=6,Text="2h30 max<font color=\"#ffe45c\"> </font>→<font color=\"#ffe45c\"> </font><font color=\"#9aff09\">3h max</font>",RichText=true,FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.188},k={
							{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0842,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="BuyButton",c="TextButton",a={F2R="M953:5164"},p={Position=UDim2.new(0.774432,0,0.12069,0),Size=UDim2.new(0.213521,0,0.758621,0),ZIndex=7},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
							{n="Rectangle 1",c="Frame",a={F2R="M953:5165"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}},
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05555,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rectangle 2",c="Frame",a={F2R="M953:5166"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#48ff14")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9aff09"))}),Rotation=-90}},
								{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.06249,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
							}},
							{n="Rectangle 3",c="ImageLabel",a={F2R="M953:5167"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ZIndex=3,Image=(IMG["214bdeef"] or ""),ImageColor3=Color3.fromHex("#71ff0e"),ImageTransparency=0.75,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.083934,0,0.304262,0)},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}}
							}},
							{n="Group 1",c="Frame",a={F2R="M953:5168"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.888886,0),ClipsDescendants=true,ZIndex=4},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.06249,0)}},
								{n="Sunburst_spin",c="ImageLabel",a={F2R="M953:5170"},p={Position=UDim2.new(-0.386195,0,-1.037509,0),Size=UDim2.new(1.206894,0,3.225001,0),Visible=false,ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.55,ScaleType=Enum.ScaleType.Crop}}
							}},
							{n="F2R_Shadow_PriceLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.558613,0,0.266659,0),Size=UDim2.new(0.275078,0,0.38589,0),ZIndex=5,Text="200T",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#000000"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="PriceLabel",c="TextLabel",a={F2R="M953:5171"},p={Position=UDim2.new(0.558613,0,0.233318,0),Size=UDim2.new(0.275078,0,0.38589,0),ZIndex=6,Text="200T",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=17,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.218},k={
								{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1064,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="CashIcon",c="ImageLabel",a={F2R="M953:5172"},p={Position=UDim2.new(0,0,-0.066682,0),Size=UDim2.new(0.372413,0,1.066659,0),ZIndex=7,Image=(IMG["6798aa54"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Shade",c="Frame",a={F2R="M953:5173"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.65},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05555,0)}}
							}}
						}}
					}}
				}}
			}}
		}},
		{n="Tabs",c="Frame",a={F2R="953:4851"},p={Position=UDim2.new(0,0,0.027864,0),Size=UDim2.new(0.142315,0,0.556359,0),ZIndex=2},k={
			{n="DefenseTab",c="TextButton",a={F2R="953:4852"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.998062,0,0.256722,0),ZIndex=1},k={
				{n="Relief",c="Frame",a={F2R="A:1"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1},k={
					{n="Lip",c="Frame",a={F2R="953:4853"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#3a7e95"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06501,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="953:4854"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875016,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#34c6ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#23bcff"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="953:4855"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.361119,0,1.031758,0)}},
						{n="Rim",c="Frame",a={F2R="953:4856"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.0625,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#8fe0ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:2"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Lip",c="Frame",a={F2R="953:4853"},p={Position=UDim2.new(0,0,0.124984,0),Size=UDim2.new(1,0,0.875016,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#3a7e95"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.20635,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.07429,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="953:4854"},p={Position=UDim2.new(0,0,0.124984,0),Size=UDim2.new(1,0,0.875016,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#2ba2d1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1d9ad1"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="953:4855"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.361119,0,1.031758,0)}},
						{n="Rim",c="Frame",a={F2R="953:4856"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.0625,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#4f81a5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="InnerTop",c="Frame",a={F2R="1163:4549"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
						}},
						{n="InnerSides",c="Frame",a={F2R="1163:4550"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
						}}
					}}
				}},
				{n="Shade",c="Frame",a={F2R="953:4857"},p={Position=UDim2.new(0,0,0.124984,0),Size=UDim2.new(1,0,0.875016,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.20635,0)}}
				}},
				{n="Label",c="TextLabel",a={F2R="953:4858"},p={Position=UDim2.new(0.0611,0,0.340291,0),Size=UDim2.new(0.877775,0,0.444444,0),ZIndex=4,Text="DEFENSE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=20,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1377,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Selected",c="Frame",a={F2R="953:4860"},p={Position=UDim2.new(-0.022213,0,-0.055534,0),Size=UDim2.new(1.050002,0,1.125005,0),Visible=false,ZIndex=5},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17285,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.04235,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabAlert",c="Frame",a={F2R="953:4861",Idle="Wiggle"},p={Position=UDim2.new(0.89443,0,-0.166623,0),Size=UDim2.new(0.172219,0,0.43055,0),Visible=false,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.48386,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a6a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e01b1b"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.09938,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="AlertLabel",c="TextLabel",a={F2R="953:4862"},p={Position=UDim2.new(0.193526,0,0.129034,0),Size=UDim2.new(0.612898,0,0.709712,0),ZIndex=1,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.166},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="AttackTab",c="TextButton",a={F2R="953:4864"},p={Position=UDim2.new(0,0,0.333337,0),Size=UDim2.new(0.998062,0,0.256722,0),ZIndex=2},k={
				{n="Relief",c="Frame",a={F2R="A:5"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Lip",c="Frame",a={F2R="953:4865"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#744195"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06501,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="953:4866"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875016,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a93eff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#9d2dff"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="953:4867"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.361119,0,1.031758,0)}},
						{n="Rim",c="Frame",a={F2R="953:4868"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.0625,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#d095ff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:6"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Lip",c="Frame",a={F2R="953:4865"},p={Position=UDim2.new(0,0,0.124984,0),Size=UDim2.new(1,0,0.875016,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#744195"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.20635,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.07429,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="953:4866"},p={Position=UDim2.new(0,0,0.124984,0),Size=UDim2.new(1,0,0.875016,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#8b33d1")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8125d1"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="953:4867"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.361119,0,1.031758,0)}},
						{n="Rim",c="Frame",a={F2R="953:4868"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.0625,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6c5fa5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="InnerTop",c="Frame",a={F2R="S953_48643"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
						}},
						{n="InnerSides",c="Frame",a={F2R="S953_48644"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
						}}
					}}
				}},
				{n="Shade",c="Frame",a={F2R="953:4869"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}}
				}},
				{n="Label",c="TextLabel",a={F2R="953:4870"},p={Position=UDim2.new(0.0611,0,0.215329,0),Size=UDim2.new(0.877775,0,0.444444,0),ZIndex=4,Text="ATTACK",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=18,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.202},k={
					{c="UIPadding",p={PaddingLeft=UDim.new(0,0),PaddingRight=UDim.new(0,0),PaddingTop=UDim.new(0.10943,0),PaddingBottom=UDim.new(0.0115,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1388,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="StarIcon",c="ImageLabel",a={F2R="953:4872"},p={Position=UDim2.new(-0.150005,0,-0.124984,0),Size=UDim2.new(0.5,0,1.250011,0),Visible=false,ZIndex=5,Image=(IMG["42d764a9"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="Selected",c="Frame",a={F2R="953:4873"},p={Position=UDim2.new(-0.022213,0,-0.055534,0),Size=UDim2.new(1.050002,0,1.125005,0),Visible=false,ZIndex=6},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17285,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.04235,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabAlert",c="Frame",a={F2R="953:4874",Idle="Wiggle"},p={Position=UDim2.new(0.89443,0,-0.166623,0),Size=UDim2.new(0.172219,0,0.43055,0),Visible=false,ZIndex=7,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.48386,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a6a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e01b1b"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.09938,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="AlertLabel",c="TextLabel",a={F2R="953:4875"},p={Position=UDim2.new(0.193526,0,0.129034,0),Size=UDim2.new(0.612898,0,0.709712,0),ZIndex=1,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.166},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="MoneyTab",c="TextButton",a={F2R="953:4877"},p={Position=UDim2.new(0,0,0.666657,0),Size=UDim2.new(0.998062,0,0.256722,0),ZIndex=3},k={
				{n="Relief",c="Frame",a={F2R="A:9"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Lip",c="Frame",a={F2R="953:4878"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#928141"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06501,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="953:4879"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875016,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffcd3a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffc529"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="953:4880"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.361119,0,1.031758,0)}},
						{n="Rim",c="Frame",a={F2R="953:4881"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.0625,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffe493")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="A:10"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Lip",c="Frame",a={F2R="953:4878"},p={Position=UDim2.new(0,0,0.124984,0),Size=UDim2.new(1,0,0.875016,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#928141"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.20635,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.07429,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="953:4879"},p={Position=UDim2.new(0,0,0.124984,0),Size=UDim2.new(1,0,0.875016,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#d1a830")),ColorSequenceKeypoint.new(1,Color3.fromHex("#d1a222"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="953:4880"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.361119,0,1.031758,0)}},
						{n="Rim",c="Frame",a={F2R="953:4881"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.0625,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#818375")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a7b9ce"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
						}},
						{n="InnerTop",c="Frame",a={F2R="S953_48777"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
						}},
						{n="InnerSides",c="Frame",a={F2R="S953_48778"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17459,0)}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.14,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.86,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=0,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.72),NumberSequenceKeypoint.new(0.14,1),NumberSequenceKeypoint.new(0.86,1),NumberSequenceKeypoint.new(1,0.72)})}}
						}}
					}}
				}},
				{n="Shade",c="Frame",a={F2R="953:4882"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.18056,0)}}
				}},
				{n="Label",c="TextLabel",a={F2R="953:4883"},p={Position=UDim2.new(0.0611,0,0.215329,0),Size=UDim2.new(0.877775,0,0.444444,0),ZIndex=4,Text="MONEY",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=20,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.202},k={
					{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.1377,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Selected",c="Frame",a={F2R="953:4885"},p={Position=UDim2.new(-0.022213,0,-0.055534,0),Size=UDim2.new(1.050002,0,1.125005,0),Visible=false,ZIndex=5},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.17285,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#ffd91c"),Thickness=0.04235,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="TabAlert",c="Frame",a={F2R="953:4886",Idle="Wiggle"},p={Position=UDim2.new(0.89443,0,-0.166623,0),Size=UDim2.new(0.172219,0,0.43055,0),Visible=false,ZIndex=6,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.48386,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff6a6a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e01b1b"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.09938,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
					{n="AlertLabel",c="TextLabel",a={F2R="953:4887"},p={Position=UDim2.new(0.193526,0,0.129034,0),Size=UDim2.new(0.612898,0,0.709712,0),ZIndex=1,Text="!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.166},k={
						{c="UITextSizeConstraint",p={MinTextSize=12.734}},
						{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1002,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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

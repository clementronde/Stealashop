--!nonstrict
-- f2r_ui_events.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 1165:4549 « UI_EventPills » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_EventPills_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_EventPills_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_EventPills, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   1a6d4305 : Icon 512x512 -> data/images/1a6d4305.png
--   64ff546b : Icon 512x512 -> data/images/64ff546b.png
--   bd4cc2a7 : Icon 512x512 -> data/images/bd4cc2a7.png
--   f84942dc : Icon 512x512 -> data/images/f84942dc.png
--   fd3ac2c5 : Icon 512x512 -> data/images/fd3ac2c5.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   018feb6a = rbxassetid://115034674544322 : trèfle (Luck, FX_Clover_Single) (StealAShop-Art/VFX/Events/Cloverfall/FX_Clover_Single_500.png ; ID d'image déjà publié : Config/AdminAbuse (Luck.Icon))
--   b2f3874b = rbxassetid://114903617420676 : basket rouge (Speed, UI_Icon_SpeedBoost) (StealAShop-Art/References/UI/_Notre_jeu/Images_UI/generees/UI_Icon_SpeedBoost.png ; ID d'image du HUD (EVT-002 V5))
--   be96d2eb = rbxassetid://70607106051026 : billet seul (Cash, FX_Cash_Single) (StealAShop-Art/VFX/Events/MoneyRain/FX_Cash_Single.png ; ID d'image déjà publié : Config/AdminAbuse (Cash.Icon))
--
local DRY_RUN = true
-- Capture d'une vue (facultatif) : POSE = { Tab = "AbuseTab", Sections = { "AdminAbuseSection" } } ; nil = état par défaut de la maquette.
local POSE: { Tab: string, Sections: { string }? }? = nil

local SCREEN = "UI_EventPills_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_EventPills"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui_events.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui_events.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["018feb6a"] = "rbxassetid://115034674544322", -- Icon
	["b2f3874b"] = "rbxassetid://114903617420676", -- Icon
	["be96d2eb"] = "rbxassetid://70607106051026", -- Icon
}
local DECALS = {
	["1a6d4305"] = "88208285178999", -- Icon
	["64ff546b"] = "99496514430434", -- Icon
	["bd4cc2a7"] = "99978185979480", -- Icon
	["f84942dc"] = "140062625931041", -- Icon
	["fd3ac2c5"] = "90084031559477", -- Icon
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
	{n="Ribbon",c="TextLabel",a={F2R="1165:4550"},p={Position=UDim2.new(0.5,0,0.0105,0),Size=UDim2.new(1,0,0.180723,0),AnchorPoint=Vector2.new(0.5,0),ZIndex=1,Text="×2 LUCK 6 MIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#5cff4a"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.228},k={
		{c="UIPadding",p={PaddingLeft=UDim.new(0.39218,0),PaddingRight=UDim.new(0.38981,0),PaddingTop=UDim.new(0.25833,0),PaddingBottom=UDim.new(0.28826,0)}},
		{c="UIAspectRatioConstraint",p={AspectRatio=14.06667,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}},
		{c="UISizeConstraint",p={MaxSize=Vector2.new(1333.3,94.8)}},
		{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0889,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
	}},
	{n="Pills",c="Frame",a={F2R="1165:4552"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
		{n="Pill_Abuse_Luck",c="Frame",a={F2R="1165:4553"},p={Position=UDim2.new(0.970092,0,0.89,0),Size=UDim2.new(0.043246,0,0.10994,0),AnchorPoint=Vector2.new(1,1),ZIndex=1},k={
			{c="UIAspectRatioConstraint",p={AspectRatio=1,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}},
			{c="UISizeConstraint",p={MaxSize=Vector2.new(57.7,57.7)}},
			{n="Icon",c="ImageLabel",a={F2R="1165:4554"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["018feb6a"] or ""),ScaleType=Enum.ScaleType.Fit}},
			{n="FactorLabel",c="TextLabel",a={F2R="1165:4555"},p={Position=UDim2.new(0.612808,0,0.151345,0),Size=UDim2.new(0.387192,0,0.356808,0),ZIndex=2,Text="×2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.221},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0885,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Hit",c="TextButton",a={F2R="1165:4560"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3}},
			{n="Bubble",c="Frame",a={F2R="1165:4556"},p={Position=UDim2.new(-3.736986,0,-1.760274,0),Size=UDim2.new(4.736986,0,1.691781,0),ZIndex=4,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.02308,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=0.04615,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="BubbleName",c="TextLabel",a={F2R="1165:4557"},p={Position=UDim2.new(0.054945,0,0.107692,0),Size=UDim2.new(0.582418,0,0.267149,0),ZIndex=1,Text="CLOVERFALL",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=33,TextScaled=true,TextColor3=Color3.fromHex("#5cff4a"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.219},k={
					{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0633,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="BubbleLine",c="TextLabel",a={F2R="1165:4558"},p={Position=UDim2.new(0.054945,0,0.4,0),Size=UDim2.new(0.89011,0,0.222624,0),ZIndex=2,Text="×2 LUCK ON EVERY BOX",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.241}},
				{n="BubbleTimer",c="TextLabel",a={F2R="1165:4559"},p={Position=UDim2.new(0.054945,0,0.646154,0),Size=UDim2.new(0.357143,0,0.222624,0),ZIndex=3,Text="5:42 LEFT",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=27,TextScaled=true,TextColor3=Color3.fromHex("#ffd91c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.241}}
			}}
		}}
	}},
	{n="Catalogue",c="Frame",a={F2R="1165:4561"},p={Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(1,0,1,0),AnchorPoint=Vector2.new(0.5,0.5),Visible=false,ZIndex=3},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=2.1641,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}},
		{c="UISizeConstraint",p={MaxSize=Vector2.new(1333.3,616.1)}},
		{n="Pill_Abuse_Luck",c="Frame",a={F2R="1165:4562"},p={Position=UDim2.new(0.190166,0,0.179487,0),Size=UDim2.new(0.086493,0,0.187179,0),ZIndex=1},k={
			{n="Icon",c="ImageLabel",a={F2R="1165:4563"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["018feb6a"] or ""),ScaleType=Enum.ScaleType.Fit}},
			{n="FactorLabel",c="TextLabel",a={F2R="1165:4564"},p={Position=UDim2.new(0.580479,0,0.605092,0),Size=UDim2.new(0.383562,0,0.356808,0),ZIndex=2,Text="×2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.221},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0885,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Hit",c="TextButton",a={F2R="1165:4593"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3}}
		}},
		{n="Pill_Abuse_Cash",c="Frame",a={F2R="1165:4565"},p={Position=UDim2.new(0.367891,0,0.179487,0),Size=UDim2.new(0.086493,0,0.187179,0),ZIndex=2},k={
			{n="Icon",c="ImageLabel",a={F2R="1165:4566"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["be96d2eb"] or ""),ScaleType=Enum.ScaleType.Fit}},
			{n="FactorLabel",c="TextLabel",a={F2R="1165:4567"},p={Position=UDim2.new(0.580479,0,0.605092,0),Size=UDim2.new(0.383562,0,0.356808,0),ZIndex=2,Text="×2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.221},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0885,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Hit",c="TextButton",a={F2R="1165:4594"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3}}
		}},
		{n="Pill_Abuse_Speed",c="Frame",a={F2R="1165:4568"},p={Position=UDim2.new(0.545616,0,0.179487,0),Size=UDim2.new(0.086493,0,0.187179,0),ZIndex=3},k={
			{n="Icon",c="ImageLabel",a={F2R="1165:4569"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["b2f3874b"] or ""),ScaleType=Enum.ScaleType.Fit}},
			{n="FactorLabel",c="TextLabel",a={F2R="1165:4570"},p={Position=UDim2.new(0.580479,0,0.605092,0),Size=UDim2.new(0.383562,0,0.356808,0),ZIndex=2,Text="×2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.221},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0885,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Hit",c="TextButton",a={F2R="1165:4595"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3}}
		}},
		{n="Pill_Theme_Disco",c="Frame",a={F2R="1165:4571"},p={Position=UDim2.new(0.723341,0,0.179487,0),Size=UDim2.new(0.086493,0,0.187179,0),ZIndex=4},k={
			{n="Icon",c="ImageLabel",a={F2R="1165:4572"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["f84942dc"] or ""),ScaleType=Enum.ScaleType.Fit}},
			{n="FactorLabel",c="TextLabel",a={F2R="1165:4573"},p={Position=UDim2.new(0.580479,0,0.605092,0),Size=UDim2.new(0.383562,0,0.356808,0),ZIndex=2,Text="×2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.221},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0885,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Hit",c="TextButton",a={F2R="1165:4596"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3}}
		}},
		{n="Pill_Theme_MeteorShower",c="Frame",a={F2R="1165:4574"},p={Position=UDim2.new(0.190166,0,0.451282,0),Size=UDim2.new(0.086493,0,0.187179,0),ZIndex=5},k={
			{n="Icon",c="ImageLabel",a={F2R="1165:4575"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["1a6d4305"] or ""),ScaleType=Enum.ScaleType.Fit}},
			{n="FactorLabel",c="TextLabel",a={F2R="1165:4576"},p={Position=UDim2.new(0.580479,0,0.605092,0),Size=UDim2.new(0.383562,0,0.356808,0),ZIndex=2,Text="×2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.221},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0885,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Hit",c="TextButton",a={F2R="1165:4597"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3}}
		}},
		{n="Pill_Abuse_Glass",c="Frame",a={F2R="1165:4577"},p={Position=UDim2.new(0.367891,0,0.451282,0),Size=UDim2.new(0.086493,0,0.187179,0),ZIndex=6},k={
			{n="Icon",c="ImageLabel",a={F2R="1165:4578"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["64ff546b"] or ""),ScaleType=Enum.ScaleType.Fit}},
			{n="FactorLabel",c="TextLabel",a={F2R="1165:4579"},p={Position=UDim2.new(0.580479,0,0.605092,0),Size=UDim2.new(0.383562,0,0.356808,0),ZIndex=2,Text="×2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.221},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0885,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Hit",c="TextButton",a={F2R="1165:4598"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3}}
		}},
		{n="Pill_Abuse_Trucks",c="Frame",a={F2R="1165:4580"},p={Position=UDim2.new(0.545616,0,0.451282,0),Size=UDim2.new(0.086493,0,0.187179,0),ZIndex=7},k={
			{n="Icon",c="ImageLabel",a={F2R="1165:4581"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["bd4cc2a7"] or ""),ScaleType=Enum.ScaleType.Fit}},
			{n="FactorLabel",c="TextLabel",a={F2R="1165:4582"},p={Position=UDim2.new(0.580479,0,0.605092,0),Size=UDim2.new(0.383562,0,0.356808,0),ZIndex=2,Text="×2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.221},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0885,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Hit",c="TextButton",a={F2R="1165:4599"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3}}
		}},
		{n="Pill_Live_ItemRain",c="Frame",a={F2R="1165:4583"},p={Position=UDim2.new(0.723341,0,0.451282,0),Size=UDim2.new(0.086493,0,0.187179,0),ZIndex=8},k={
			{n="Icon",c="ImageLabel",a={F2R="1165:4584"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["fd3ac2c5"] or ""),ScaleType=Enum.ScaleType.Fit}},
			{n="Hit",c="TextButton",a={F2R="1165:4600"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2}}
		}},
		{n="Nom_Abuse_Luck",c="TextLabel",a={F2R="1165:4585"},p={Position=UDim2.new(0.212678,0,0.389744,0),Size=UDim2.new(0.041469,0,0.03562,0),ZIndex=9,Text="LUCK",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Nom_Abuse_Cash",c="TextLabel",a={F2R="1165:4586"},p={Position=UDim2.new(0.38981,0,0.389744,0),Size=UDim2.new(0.042654,0,0.03562,0),ZIndex=10,Text="CASH",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Nom_Abuse_Speed",c="TextLabel",a={F2R="1165:4587"},p={Position=UDim2.new(0.563389,0,0.389744,0),Size=UDim2.new(0.050948,0,0.03562,0),ZIndex=11,Text="SPEED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Nom_Theme_Disco",c="TextLabel",a={F2R="1165:4588"},p={Position=UDim2.new(0.742299,0,0.389744,0),Size=UDim2.new(0.048578,0,0.03562,0),ZIndex=12,Text="DISCO",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Nom_Theme_MeteorShower",c="TextLabel",a={F2R="1165:4589"},p={Position=UDim2.new(0.200829,0,0.661538,0),Size=UDim2.new(0.065166,0,0.03562,0),ZIndex=13,Text="METEOR",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Nom_Abuse_Glass",c="TextLabel",a={F2R="1165:4590"},p={Position=UDim2.new(0.359597,0,0.661538,0),Size=UDim2.new(0.103081,0,0.03562,0),ZIndex=14,Text="WEAK GLASS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Nom_Abuse_Trucks",c="TextLabel",a={F2R="1165:4591"},p={Position=UDim2.new(0.558057,0,0.661538,0),Size=UDim2.new(0.061611,0,0.03562,0),ZIndex=15,Text="TRUCKS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Nom_Live_ItemRain",c="TextLabel",a={F2R="1165:4592"},p={Position=UDim2.new(0.726303,0,0.661538,0),Size=UDim2.new(0.080569,0,0.03562,0),ZIndex=16,Text="ITEM RAIN",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,LineHeight=1.21},k={
			{c="UITextSizeConstraint",p={MinTextSize=12.734}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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

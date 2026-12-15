--!nonstrict
-- f2r_ui_treadmill_ad.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud 1297:4550 « UI_TreadmillAd » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_TreadmillAd_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_TreadmillAd_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_TreadmillAd, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   4939ba99 : Icon 90x90 -> data/images/4939ba99.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   3f94caf2 = rbxassetid://3014551673 : Studs (motif de la plaque du bandeau) (image déjà dans le DEV (BB_Rarest.Plaque.Studs), non republiée)
--   63a95130 = rbxassetid://70682642272028 : Sunburst (soleil des boutons) (Boutons_valides.md : rbxassetid://70682642272028 (caché sur BUY))
--
local DRY_RUN = true
-- Capture d'une vue (facultatif) : POSE = { Tab = "AbuseTab", Sections = { "AdminAbuseSection" } } ; nil = état par défaut de la maquette.
local POSE: { Tab: string, Sections: { string }? }? = nil

local SCREEN = "UI_TreadmillAd_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_TreadmillAd"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui_treadmill_ad.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui_treadmill_ad.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["3f94caf2"] = "rbxassetid://3014551673", -- Studs
	["63a95130"] = "rbxassetid://70682642272028", -- Rays
}
local DECALS = {
	["4939ba99"] = "128399603841969", -- Icon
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
	{n="F2R_RailAnchor",c="Frame",p={Position=UDim2.new(0.981000,0,0.5,0),Size=UDim2.new(0.079200,0,0.664800,0),AnchorPoint=Vector2.new(1,0.5),ZIndex=1},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=0.269755,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}},
	{n="AdCard",c="Frame",a={F2R="1297:4634",PcPosition=UDim2.new(1,0,0.320736,0),PcSize=UDim2.new(0.705777,0,0.810352,0)},p={Position=UDim2.new(1,0,0.368580,0),Size=UDim2.new(1.743341,0,0.593951,0),AnchorPoint=Vector2.new(1,1),ZIndex=1},k={
		{n="Panel",c="Frame",a={F2R="1297:4635"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.05195,0)}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#7a2dc0")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8f45d4"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.00974,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Studs",c="ImageLabel",a={F2R="1297:4785"},p={Position=UDim2.new(0.00974,0,0.00775,0),Size=UDim2.new(0.980519,0,0.984576,0),ZIndex=2,Image=(IMG["3f94caf2"] or ""),ImageTransparency=0.88,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.198086,0,0.312386,0)},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.04305,0)}}
		}},
		{n="PanelRim",c="Frame",a={F2R="1297:4636"},p={Position=UDim2.new(0.00974,0,0.00775,0),Size=UDim2.new(0.980519,0,0.984576,0),ZIndex=3},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.04305,0)}},
			{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.01325,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#d3b5fb")),ColorSequenceKeypoint.new(1,Color3.fromHex("#a959ef"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.1)})}}}}
		}},
		{n="Title",c="TextLabel",a={F2R="1297:4637"},p={Position=UDim2.new(0.012987,0,0.049859,0),Size=UDim2.new(0.974026,0,0.121262,0),ZIndex=4,Text="2X SPEED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.236},k={
			{c="UITextSizeConstraint",p={MinTextSize=8}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1123,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="IconTile",c="Frame",a={F2R="1297:4638"},p={Position=UDim2.new(0.498382,0,0.466555,0),Size=UDim2.new(0.600649,0,0.475578,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=4,ClipsDescendants=true,ZIndex=5,BackgroundColor3=Color3.fromHex("#620ac3"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.15135,0)}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02703,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="Rays",c="ImageLabel",a={F2R="1297:4639",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.3919,0,-0.156757,0),Size=UDim2.new(1.783784,0,1.313514,0),ZIndex=1,Image=(IMG["63a95130"] or ""),ImageTransparency=0.7,ScaleType=Enum.ScaleType.Crop}},
			{n="Icon",c="ImageLabel",a={F2R="1297:4640"},p={Position=UDim2.new(0.064849,0,0.02159,0),Size=UDim2.new(0.837838,0,0.837838,0),ClipsDescendants=true,ZIndex=2,Image=(IMG["4939ba99"] or ""),ScaleType=Enum.ScaleType.Fit}}
		}},
		{n="IconX2",c="TextLabel",a={F2R="1297:4641"},p={Position=UDim2.new(0.590909,0,0.591006,0),Size=UDim2.new(0.357143,0,0.162485,0),AnchorPoint=Vector2.new(0.5,0.5),Rotation=-6,ZIndex=6,Text="x2",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=21,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.236},k={
			{c="UITextSizeConstraint",p={MinTextSize=8}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0963,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Duration",c="TextLabel",a={F2R="1297:4642"},p={Position=UDim2.new(0.012987,0,0.734254,0),Size=UDim2.new(0.974026,0,0.094589,0),ZIndex=7,Text="FOR 30 SECONDS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=8,TextScaled=true,TextColor3=Color3.fromHex("#f7e9ff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.248},k={
			{c="UITextSizeConstraint",p={MinTextSize=8}},
			{c="UIStroke",p={Color=Color3.fromHex("#3a0a63"),Thickness=0.1264,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="AdButton",c="TextButton",a={F2R="1297:4643"},p={Position=UDim2.new(0.087662,0,0.710683,0),Size=UDim2.new(0.824675,0,0.378211,0),ZIndex=8},k={
			{n="Lip",c="Frame",a={F2R="1297:4644"},p={Position=UDim2.new(0.011823,0,0.302665,0),Size=UDim2.new(0.976378,0,0.394225,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#467b25"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.13793,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.05172,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Face",c="Frame",a={F2R="1297:4645"},p={Position=UDim2.new(0.011823,0,0.302665,0),Size=UDim2.new(0.976378,0,0.353443,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.15385,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#48ff14"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.05769,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9aff09")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.25)})}}}}
			}},
			{n="Label",c="TextLabel",a={F2R="1297:4646"},p={Position=UDim2.new(0.01576,0,0.328665,0),Size=UDim2.new(0.968504,0,0.301425,0),ZIndex=3,Text="Watch ad",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=9,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.162},k={
				{c="UITextSizeConstraint",p={MinTextSize=8}},
				{c="UIStroke",p={Color=Color3.fromHex("#14400d"),Thickness=0.1498,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}}
		}},
		{n="Timer",c="TextLabel",a={F2R="1297:4743"},p={Position=UDim2.new(0.094156,0,0.8194,0),Size=UDim2.new(0.811688,0,0.160701,0),Visible=false,ZIndex=9,Text="0:24",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=21,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.223},k={
			{c="UITextSizeConstraint",p={MinTextSize=8}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0963,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="CloseButton",c="TextButton",a={F2R="1297:4647"},p={Position=UDim2.new(0.660769,0,-0.033373,0),Size=UDim2.new(0.477675,0,0.378211,0),ZIndex=10},k={
			{n="Face",c="Frame",a={F2R="1297:4647_face"},p={Position=UDim2.new(0.458681,0,0,0),Size=UDim2.new(0.319459,0,0.312662,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.17391,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff3f58")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e0001a"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.06522,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Rim",c="Frame",a={F2R="1297:4648"},p={Position=UDim2.new(0.458681,0,0,0),Size=UDim2.new(0.319459,0,0.312662,0),ZIndex=2},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.17391,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#ff8a9a"),Thickness=0.06522,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="X",c="TextLabel",a={F2R="1297:4649"},p={Position=UDim2.new(0.458681,0,0,0),Size=UDim2.new(0.319459,0,0.328921,0),ZIndex=3,Text="X",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=12,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.268},k={
				{c="UITextSizeConstraint",p={MinTextSize=8}},
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.0842,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}}
		}}
	}}
	}},
	{n="F2R_RailPC",c="Frame",p={Position=UDim2.new(0.980200,0,0.5,0),Size=UDim2.new(0.149000,0,0.308000,0),AnchorPoint=Vector2.new(1,0.5),ZIndex=1},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=0.909091,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}}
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

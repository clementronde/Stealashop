--!nonstrict
-- f2r_ui_alerte.luau : GÉNÉRÉ par tools/clement/figma2roblox/f2r_convert.py, ne pas modifier à la main (relancer le convertisseur).
-- Source Figma : fichier fXjkvf39sRhlsL94YicwDH, nœud alertB « UI_TheftAlert » (844 x 390). Noms des instances = noms des calques Figma.
-- Construit UI_TheftAlert_F2R (ScreenGui de TEST, Enabled = false, dans StarterGui) ; ne touche à AUCUN autre écran (UI_Rewards compris).
-- À lancer par l'exécutant Studio, en Edit, dans le LAB (ou le DEV), jamais le TEST. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde l'ancien UI_TheftAlert_F2R dans ServerStorage/MapBackups/2026-12-14_UI_F2R_TheftAlert, le détruit, le recrée. Aucun script laissé dans l'UI.
--
-- Les nœuds F2R_* sont fabriqués par l'outil (ombres portées, remplissages en plus, liserés d'ombre intérieure) : le code du jeu ne les lit pas.
-- Chaque instance porte l'attribut F2R = id du calque Figma (pour comparer capture et maquette).
--
-- IMAGES À PUBLIER (pas d'ID ; Clément publie en Decal par publier_f2r_images.ps1, PNG exporté de Figma dans tools/clement/figma2roblox/data/images/) :
--   thfarrow : Arrow 99x111 -> data/images/thfarrow.png
-- IMAGES DÉJÀ PUBLIÉES (ID d'image qui charge, ou Decal lu par LoadAsset) :
--   2ad3da3d = rbxassetid://106796926466727 : Pattern (motif de points, tuile) (Decal 120051321046632 -> Texture (lot 19, PreloadAsync Success))
--   799494ab = rbxassetid://86335180426773 : Rays (rayons) (Decal 138431340184143 -> Texture (lot 19))
--   b53d9bd2 = rbxassetid://130850617844067 : lueur ronde (Glow) (DEV Day1.Glow (teintée par ImageColor3) ; à vérifier : même image que la maquette)
--
local DRY_RUN = true
-- Capture d'une vue (facultatif) : POSE = { Tab = "AbuseTab", Sections = { "AdminAbuseSection" } } ; nil = état par défaut de la maquette.
local POSE: { Tab: string, Sections: { string }? }? = nil

local SCREEN = "UI_TheftAlert_F2R"
local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP_FOLDER = "2026-12-14_UI_F2R_TheftAlert"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "f2r_ui_alerte.luau : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`f2r_ui_alerte.luau : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- IMG : IDs d'IMAGE (ceux qui chargent dans un ImageLabel). Un ID de Decal, lui, ne charge pas : un Decal publié sert
-- de contenant, son image est sa Texture. DECALS : ID de Decal publiés (publier_f2r_images.ps1) dont le script lit la Texture
-- par InsertService:LoadAsset au lancement (IMG reçoit alors l'ID d'image, imprimé : à noter dans images_daily.json).
-- "" = pas encore publié (l'image reste vide et le script le dit).
local IMG = {
	["2ad3da3d"] = "rbxassetid://106796926466727", -- Pattern
	["799494ab"] = "rbxassetid://86335180426773", -- Rays
	["b53d9bd2"] = "rbxassetid://130850617844067", -- Glow
}
local DECALS = {
	["thfarrow"] = "101177698704435", -- Arrow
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
	{n="Banner",c="Frame",a={F2R="1143:4549"},p={Position=UDim2.new(0.5,0,0.0103,0),Size=UDim2.new(0.364929,0,0.261446,0),AnchorPoint=Vector2.new(0.5,0),ZIndex=1},k={
		{c="UIAspectRatioConstraint",p={AspectRatio=3.54839,DominantAxis=Enum.DominantAxis.Width,AspectType=Enum.AspectType.FitWithinMaxSize}},
		{c="UISizeConstraint",p={MaxSize=Vector2.new(486.6,137.1)}},
		{n="Window",c="Frame",a={F2R="1143:4550"},p={Position=UDim2.new(0.022727,0,0.096774,0),Size=UDim2.new(0.954545,0,0.903226,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#262938")),ColorSequenceKeypoint.new(1,Color3.fromHex("#16181f"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#0b0c12"),Thickness=0.02453,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="InnerLine",c="Frame",a={F2R="1143:4552"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
				{c="UIStroke",p={Color=Color3.fromHex("#3a4060"),Thickness=0.00818,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}}
		}},
		{n="F2R_Shadow_Header",c="Frame",a={F2R=""},p={Position=UDim2.new(0,0,0.025839,0),Size=UDim2.new(1,0,0.274194,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.1},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.08235,0)}}
		}},
		{n="Header",c="Frame",a={F2R="1143:4980"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.274194,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UICorner",p={CornerRadius=UDim.new(0.08235,0)}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fa8198")),ColorSequenceKeypoint.new(1,Color3.fromHex("#f7375c"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.06732,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.006363,0,0,0),Size=UDim2.new(0.987273,0,0.067324,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0.65}},
			{n="F2R_Inner",c="Frame",a={F2R=""},p={Position=UDim2.new(0.006363,0,0.919206,0),Size=UDim2.new(0.987273,0,0.080794,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.78}}
		}},
		{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(-0.135907,0,0.081884,0),Size=UDim2.new(1,0,0.168489,0),ZIndex=4,Text="YOUR SHOP IS BEING ROBBED!",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=21,TextScaled=true,TextColor3=Color3.fromHex("#1b1b24"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.995},k={
			{c="UITextSizeConstraint",p={MinTextSize=8}},
			{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0952,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Title",c="TextLabel",a={F2R="1143:4989"},p={Position=UDim2.new(-0.135907,0,0.068981,0),Size=UDim2.new(1,0,0.168489,0),ZIndex=5,Text="YOUR SHOP IS BEING ROBBED!",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=21,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.995},k={
			{c="UITextSizeConstraint",p={MinTextSize=8}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e3e9f2"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#1b1b24"),Thickness=0.0952,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="F2R_Shadow_ArrowCard",c="Frame",a={F2R=""},p={Position=UDim2.new(0.054545,0,0.349105,0),Size=UDim2.new(0.127273,0,0.629032,0),ZIndex=6,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
		{n="ArrowCard",c="Frame",a={F2R="1143:4990"},p={Position=UDim2.new(0.054545,0,0.330645,0),Size=UDim2.new(0.127273,0,0.629032,0),ClipsDescendants=true,ZIndex=7,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff728a")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ff3b5c")),ColorSequenceKeypoint.new(1,Color3.fromHex("#c72e48"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02857,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="Pattern",c="ImageLabel",a={F2R="1143:4991",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.156857,0,0.112615,0)}},
			{n="Rays",c="ImageLabel",a={F2R="1143:4992",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.839286,0,-0.461538,0),Size=UDim2.new(2.678571,0,1.923077,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
			{n="Glow",c="ImageLabel",a={F2R="1143:4994"},p={Position=UDim2.new(0,0,0.050282,0),Size=UDim2.new(1,0,0.862821,0),ZIndex=3,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
			{n="Rim",c="Frame",a={F2R="1143:5011"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=4},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.03929,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}}
		}},
		{n="Arrow",c="ImageLabel",a={F2R="1143:5012"},p={Position=UDim2.new(0.068182,0,0.49731,0),Size=UDim2.new(0.074243,0,0.295702,0),ZIndex=8,Image=(IMG["thfarrow"] or ""),ScaleType=Enum.ScaleType.Fit}},
		{n="ThiefName",c="TextLabel",a={F2R="1143:5013"},p={Position=UDim2.new(0.213636,0,0.452486,0),Size=UDim2.new(0.431818,0,0.22406,0),ZIndex=9,Text="BACONHAIR_99",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.21},k={
			{c="UITextSizeConstraint",p={MinTextSize=8}},
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff58a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffcb32"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.1071,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
		}},
		{n="Hint",c="Frame",a={F2R="1143:5014f"},p={Position=UDim2.new(0.213636,0,0.685484,0),Size=UDim2.new(0.454545,0,0.16129,0),ZIndex=10},k={
			{n="HintLabel",c="TextLabel",a={F2R="1143:5014"},p={Position=UDim2.new(0,0,0.036942,0),Size=UDim2.new(1,0,0.926116,0),ZIndex=1,Text="HIT THEM!",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#d6deef"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.188},k={
				{c="UITextSizeConstraint",p={MinTextSize=8}}
			}}
		}},
		{n="F2R_Shadow_ItemChip",c="Frame",a={F2R=""},p={Position=UDim2.new(0.668182,0,0.349105,0),Size=UDim2.new(0.277273,0,0.629032,0),ZIndex=11,BackgroundColor3=Color3.fromHex("#000000"),BackgroundTransparency=0.45}},
		{n="ItemChip",c="Frame",a={F2R="1143:5015"},p={Position=UDim2.new(0.668182,0,0.330645,0),Size=UDim2.new(0.277273,0,0.629032,0),ClipsDescendants=true,ZIndex=12,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
			{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c085f9")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#a855f7")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8342c1"))}),Rotation=90}},
			{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02051,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
			{n="Pattern",c="ImageLabel",a={F2R="1143:5016",UIAnim="Scroll",UIAnimDirX=1,UIAnimDirY=1,UIAnimSpeed=0.05},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["2ad3da3d"] or ""),ImageTransparency=0.84,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.072,0,0.112615,0)}},
			{n="Rays",c="ImageLabel",a={F2R="1143:5017",FigmaSpin=true,SpinSpeed=18},p={Position=UDim2.new(-0.114754,0,-0.461538,0),Size=UDim2.new(1.229508,0,1.923077,0),ZIndex=2,Image=(IMG["799494ab"] or ""),ImageTransparency=0.66,ScaleType=Enum.ScaleType.Fit}},
			{n="Glow",c="ImageLabel",a={F2R="1143:5019"},p={Position=UDim2.new(0,0,0.050282,0),Size=UDim2.new(1,0,0.862821,0),ZIndex=3,Image=(IMG["b53d9bd2"] or ""),ScaleType=Enum.ScaleType.Crop}},
			{n="Rim",c="Frame",a={F2R="1143:5033"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=4},k={
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.02821,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="ItemViewport",c="ViewportFrame",a={F2R="1143:5034"},p={Position=UDim2.new(0.090164,0,0.038462,0),Size=UDim2.new(0.819672,0,0.717949,0),ZIndex=5}},
			{n="ItemRate",c="TextLabel",a={F2R="1143:5035"},p={Position=UDim2.new(0,0,0.683757,0),Size=UDim2.new(1,0,0.290911,0),ZIndex=6,Text="$68.8K/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.235},k={
				{c="UITextSizeConstraint",p={MinTextSize=8}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c8ff5a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#48ff14"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#000000"),Thickness=0.125,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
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

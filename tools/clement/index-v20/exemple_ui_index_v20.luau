--!nonstrict
-- ui_index_v20_2026-12-26.luau : GÉNÉRÉ par figma2roblox/f2r_index_v20_pose.py, ne pas modifier à la main.
-- Index v20, version 1, validée par Clément le 26/12. En Edit, dans le DEV (ou le LAB), par l'opérateur. DRY_RUN = true : rien n'est écrit.
--   MODE = "POSE"       crée StarterGui.UI_Index_v20, éteint. UI_Index et UI_Index_F2R ne sont pas touchés : le jeu garde l'ancien Index.
--   MODE = "APERCU"     crée StarterGui._PHONE_CLAUDE, allumé, rempli comme la maquette (ZONE = 1 ou 10), pour la capture. MODE = "FIN_APERCU" le retire.
--   MODE = "BRANCHER"   quand le code de Cantin est prêt : range UI_Index et UI_Index_F2R dans la sauvegarde, renomme UI_Index_v20 en UI_Index.
--   MODE = "RETOUR"     défait BRANCHER (les anciens reviennent) ; sans BRANCHER, retire UI_Index_v20.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-26_UI_index_v20.
-- Images : publier_index_v20_2026-12-26.ps1 écrit le _pret avec les ID ; c'est le _pret qu'on lance. Aucun script dans l'UI.

local DRY_RUN = true
local MODE = "POSE"
local ZONE = 1
local NEW, LOT, BACKUP_FOLDER = "UI_Index_v20", "index_v20", "2026-12-26_UI_index_v20"
local OLD = { "UI_Index", "UI_Index_F2R" }
local PLACES = { [131580149465482] = "DEV", [97573431489081] = "LAB" }

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local InsertService = game:GetService("InsertService")
local History = game:GetService("ChangeHistoryService")

assert(RunService:IsEdit(), "Index v20 : à lancer en Edit, pas en Play.")
assert(PLACES[game.PlaceId], `Index v20 : place {game.PlaceId} refusée (DEV ou LAB seulement).`)
assert(table.find({ "POSE", "APERCU", "FIN_APERCU", "BRANCHER", "RETOUR" }, MODE), `Index v20 : MODE {MODE} inconnu.`)

local function mine(name)
	local gui = StarterGui:FindFirstChild(name)
	return if gui and gui:GetAttribute("UiLot") == LOT then gui else nil
end
local branched = mine("UI_Index")

if MODE == "FIN_APERCU" then
	local gui = mine("_PHONE_CLAUDE")
	print(`[Index v20] aperçu : {if gui then "à retirer" else "absent"}.`)
	if gui and not DRY_RUN then
		gui:Destroy()
	end
	return
end

if MODE == "BRANCHER" or MODE == "RETOUR" then
	local backups = ServerStorage:FindFirstChild("MapBackups")
	local folder = backups and backups:FindFirstChild(BACKUP_FOLDER)
	if MODE == "BRANCHER" then
		local screen = mine(NEW)
		assert(not branched, "BRANCHER : déjà fait.")
		assert(screen, `BRANCHER : {NEW} n'est pas posé, rien n'est changé.`)
		for _, name in OLD do
			assert(not (folder and folder:FindFirstChild(name)), `BRANCHER : {name} est déjà dans la sauvegarde, rien n'est changé.`)
			print(`[Index v20] {name} : {if StarterGui:FindFirstChild(name) then "à ranger" else "absent"}`)
		end
		if DRY_RUN then
			print("DRY_RUN : rien n'est écrit.")
			return
		end
		if not backups then
			backups = Instance.new("Folder")
			backups.Name = "MapBackups"
			backups.Parent = ServerStorage
		end
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = BACKUP_FOLDER
			folder.Parent = backups
		end
		for _, name in OLD do
			local old = StarterGui:FindFirstChild(name)
			if old then
				old.Parent = folder
			end
		end
		screen.Name = "UI_Index"
	elseif branched then
		assert(folder, "RETOUR : pas de sauvegarde, rien n'est changé.")
		print(`[Index v20] RETOUR : {#folder:GetChildren()} ancien(s) écran(s) à remettre ; {NEW} reste posé, éteint.`)
		if DRY_RUN then
			print("DRY_RUN : rien n'est écrit.")
			return
		end
		branched.Name = NEW
		for _, old in folder:GetChildren() do
			old.Parent = StarterGui
		end
	else
		local screen = mine(NEW)
		assert(screen, `RETOUR : {NEW} n'est pas posé, rien n'est changé.`)
		print(`[Index v20] RETOUR : {NEW} à retirer.`)
		if DRY_RUN then
			print("DRY_RUN : rien n'est écrit.")
			return
		end
		screen:Destroy()
	end
	History:SetWaypoint("UI Index v20 " .. MODE)
	print(`[Index v20] {MODE} fait.`)
	return
end

if MODE == "POSE" then
	assert(not branched, "POSE : UI_Index est déjà la v20. Faire RETOUR d'abord.")
	local other = StarterGui:FindFirstChild(NEW)
	assert(other == nil or mine(NEW), `POSE : {NEW} existe et vient d'ailleurs, rien n'est changé.`)
end

-- Images déjà publiées (ID d'image).
local IMG = {
	["48d6dcc4"] = "rbxassetid://113386846132929",
}
-- Images à publier ou déjà en Decal : la Texture est lue ici. "" = pas encore publiée.
local DECALS = {
	["sed5aaa3"] = "115476634426298",
	["u04175ed"] = "", -- Item_Mythic
	["u0c2289a"] = "", -- Prize_9
	["u10b524c"] = "", -- Prize_5
	["u144660c"] = "", -- Prize_12
	["u173c013"] = "", -- Zone_4
	["u18d7d2e"] = "", -- Card_Epic
	["u1dd4728"] = "", -- Card_Rare
	["u1e38f93"] = "", -- Prize_7
	["u29c6da0"] = "", -- Prize_10
	["u2aaa807"] = "", -- Zone_8
	["u3082b0f"] = "", -- Card_Mythic
	["u4307172"] = "", -- Prize_2
	["u49fce37"] = "", -- Zone_10
	["u4a27507"] = "", -- Lock
	["u56bf6fd"] = "", -- Zone_9
	["u57a7e29"] = "", -- Item_Epic
	["u5c37cc0"] = "", -- Card_Secret
	["u64a8636"] = "", -- Card_Legendary
	["u6d06f91"] = "", -- Item_Uncommon
	["u7176210"] = "", -- Card_Common
	["u7542505"] = "", -- Item_Legendary
	["u76b2784"] = "", -- Zone_3
	["u7b12829"] = "", -- Card_Divine
	["u82a6c29"] = "", -- Rays
	["u83be0c7"] = "", -- Book
	["u8fbc32d"] = "", -- Zone_2
	["u93e8840"] = "", -- Zone_5
	["u95e868b"] = "", -- Prize_8
	["ua176f46"] = "", -- Zone_1
	["ua3b45a8"] = "", -- Prize_11
	["ua58b21d"] = "", -- Zone_6
	["ua8711bd"] = "", -- Item_Divine
	["uae58619"] = "", -- Zone_7
	["uaf26293"] = "", -- Zone_12
	["ubc154a2"] = "", -- Prize_6
	["uc173362"] = "", -- Card_Uncommon
	["uc296624"] = "", -- Item_Common
	["uc9bf281"] = "", -- Prize_1
	["ud6d0dd7"] = "", -- Prize_4
	["ue8b4d3c"] = "", -- Item_Secret
	["ued78ecd"] = "", -- Item_Rare
	["ufafa65d"] = "", -- Prize_3
	["ufb8c0db"] = "", -- Zone_11
}
-- Attributs de l'écran : fond de carte, de fiche, d'en-tête de zone et de prix.
local BACKDROPS = {
	Card_Common = "u7176210",
	Item_Common = "uc296624",
	Card_Uncommon = "uc173362",
	Item_Uncommon = "u6d06f91",
	Card_Rare = "u1dd4728",
	Item_Rare = "ued78ecd",
	Card_Epic = "u18d7d2e",
	Item_Epic = "u57a7e29",
	Card_Legendary = "u64a8636",
	Item_Legendary = "u7542505",
	Card_Mythic = "u3082b0f",
	Item_Mythic = "u04175ed",
	Card_Secret = "u5c37cc0",
	Item_Secret = "ue8b4d3c",
	Card_Divine = "u7b12829",
	Item_Divine = "ua8711bd",
	Zone_1 = "ua176f46",
	Prize_1 = "uc9bf281",
	Zone_2 = "u8fbc32d",
	Prize_2 = "u4307172",
	Zone_3 = "u76b2784",
	Prize_3 = "ufafa65d",
	Zone_4 = "u173c013",
	Prize_4 = "ud6d0dd7",
	Zone_5 = "u93e8840",
	Prize_5 = "u10b524c",
	Zone_6 = "ua58b21d",
	Prize_6 = "ubc154a2",
	Zone_7 = "uae58619",
	Prize_7 = "u1e38f93",
	Zone_8 = "u2aaa807",
	Prize_8 = "u95e868b",
	Zone_9 = "u56bf6fd",
	Prize_9 = "u0c2289a",
	Zone_10 = "u49fce37",
	Prize_10 = "u29c6da0",
	Zone_11 = "ufb8c0db",
	Prize_11 = "ua3b45a8",
	Zone_12 = "uaf26293",
	Prize_12 = "u144660c",
}
-- Attributs de l'écran : couleur du texte de rareté.
local RARITY_TEXT = {
	Text_Common = "#ffffff",
	Text_Uncommon = "#a9ffd6",
	Text_Rare = "#b9e6ff",
	Text_Epic = "#ecd0ff",
	Text_Legendary = "#fff0a0",
	Text_Mythic = "#ffd0d8",
	Text_Secret = "#ffffff",
	Text_Divine = "#fff6cf",
}

local missing = {}
for key, decalId in DECALS do
	if decalId == "" then
		table.insert(missing, key)
		continue
	end
	local ok, model = pcall(function()
		return InsertService:LoadAsset(tonumber(decalId) :: number)
	end)
	local decal = ok and model and model:FindFirstChildWhichIsA("Decal", true)
	if decal and decal.Texture ~= "" then
		IMG[key] = decal.Texture
	else
		table.insert(missing, key)
	end
	if ok and model then
		model:Destroy()
	end
end

local SPEC = {n="Root",c="Frame",a={F2R="U:1"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
		{n="Tabs",c="Frame",a={F2R="U:2"},p={Position=UDim2.new(0,0,0.135838,0),Size=UDim2.new(0.133869,0,0.294798,0),ZIndex=1},k={
			{n="WorldTab",c="TextButton",a={F2R="U:3"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.431373,0),ZIndex=1},k={
				{n="Relief",c="Frame",a={F2R="U:4"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=1},k={
					{n="Face",c="Frame",a={F2R="U:5"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#6db9ff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#4999e3")),ColorSequenceKeypoint.new(1,Color3.fromHex("#2579c7"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="RimTint",c="Frame",a={F2R="U:6"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03636,Transparency=0.15,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="U:7"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{n="Face",c="Frame",a={F2R="U:8"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#5998d1")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#3c7dba")),ColorSequenceKeypoint.new(1,Color3.fromHex("#1e63a3"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="InnerTopTint",c="Frame",a={F2R="U:9"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="RimTint",c="Frame",a={F2R="U:10"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03636,Transparency=0.7,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="LabelBox",c="Frame",a={F2R="U:11"},p={Position=UDim2.new(0,0,0.275611,0),Size=UDim2.new(1,0,0.403323,0),ZIndex=3},k={
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.0066,0,0.267282,0),Size=UDim2.new(1,0,0.782799,0),ZIndex=1,Text="WORLD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.992},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0703,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="U:12"},p={Position=UDim2.new(0,0,0.2213,0),Size=UDim2.new(1,0,0.782799,0),ZIndex=2,Text="WORLD",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.992},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e4e8f4"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0703,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="MutationsTab",c="TextButton",a={F2R="U:13"},p={Position=UDim2.new(0,0,0.568627,0),Size=UDim2.new(1,0,0.431373,0),ZIndex=2},k={
				{n="Relief",c="Frame",a={F2R="U:14"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
					{n="Face",c="Frame",a={F2R="U:15"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#c288f9")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#a265dd")),ColorSequenceKeypoint.new(1,Color3.fromHex("#8342c1"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="RimTint",c="Frame",a={F2R="U:16"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03636,Transparency=0.15,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="Pressed",c="Frame",a={F2R="U:17"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2},k={
					{n="Face",c="Frame",a={F2R="U:18"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#9f70cc")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#8553b5")),ColorSequenceKeypoint.new(1,Color3.fromHex("#6b369e"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="InnerTopTint",c="Frame",a={F2R="U:19"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.5),NumberSequenceKeypoint.new(0.55,1),NumberSequenceKeypoint.new(1,1)})}}
					}},
					{n="RimTint",c="Frame",a={F2R="U:20"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.03636,Transparency=0.7,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="LabelBox",c="Frame",a={F2R="U:21"},p={Position=UDim2.new(0,0,0.275611,0),Size=UDim2.new(1,0,0.403323,0),ZIndex=3},k={
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.0066,0,0.154582,0),Size=UDim2.new(1,0,0.782799,0),ZIndex=1,Text="MUTATIONS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.992},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0703,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="U:22"},p={Position=UDim2.new(0,0,0.1086,0),Size=UDim2.new(1,0,0.782799,0),ZIndex=2,Text="MUTATIONS",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.992},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e4e8f4"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0703,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}}
		}},
		{n="Window",c="Frame",a={F2R="U:23"},p={Position=UDim2.new(0.153949,0,0.098266,0),Size=UDim2.new(0.846051,0,0.901734,0),ZIndex=2},k={
			{n="WindowBackdrop",c="Frame",a={F2R="U:24"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.02564,0)}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#1c1f31")),ColorSequenceKeypoint.new(1,Color3.fromHex("#10121d"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#05060c"),Thickness=0.01122,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Pattern",c="Frame",a={F2R="U:25"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=2},k={
				{n="WindowPattern",c="ImageLabel",a={F2R="U:26"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,2.270421,0),ZIndex=1,Image=(IMG["sed5aaa3"] or ""),ScaleType=Enum.ScaleType.Fit}}
			}},
			{n="TitleIcon",c="ImageLabel",a={F2R="U:27"},p={Position=UDim2.new(0.380881,0,-0.123932,0),Size=UDim2.new(0.091772,0,0.16453,0),ZIndex=3,Image=(IMG["u83be0c7"] or ""),ScaleType=Enum.ScaleType.Fit}},
			{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.474045,0,-0.08688,0),Size=UDim2.new(0.138555,0,0.097402,0),ZIndex=4,Text="INDEX",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.013},k={
				{c="UITextSizeConstraint",p={MinTextSize=8}},
				{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0811,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="F2R_Shadow_Title",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.475438,0,-0.083393,0),Size=UDim2.new(0.138555,0,0.097402,0),ZIndex=5,Text="INDEX",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.013},k={
				{c="UITextSizeConstraint",p={MinTextSize=8}},
				{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0811,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="Title",c="TextLabel",a={F2R="U:28"},p={Position=UDim2.new(0.472653,0,-0.090368,0),Size=UDim2.new(0.138555,0,0.097402,0),ZIndex=6,Text="INDEX",FontFace=Font.new("rbxasset://fonts/families/LuckiestGuy.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=30,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=false,LineHeight=1.013},k={
				{c="UITextSizeConstraint",p={MinTextSize=8}},
				{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff9b0")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffd23a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff9f0f"))}),Rotation=90}},
				{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0811,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
			}},
			{n="List",c="ScrollingFrame",a={F2R="U:29"},p={Position=UDim2.new(0.014241,0,0.032051,0),Size=UDim2.new(0.722152,0,0.962821,0),ClipsDescendants=true,ZIndex=7,ScrollBarThickness=0,CanvasSize=UDim2.new(0,0,0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y},k={{c="UIListLayout",p={SortOrder=Enum.SortOrder.LayoutOrder,FillDirection=Enum.FillDirection.Vertical,Padding=UDim.new(0,0)}},
				{n="ZoneSection",c="Frame",a={F2R="U:30"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.658195,0),SizeConstraint=Enum.SizeConstraint.RelativeXX,Visible=false,ZIndex=1},k={
					{n="ZoneHeader",c="Frame",a={F2R="U:31"},p={Position=UDim2.new(0.006573,0,0.009987,0),Size=UDim2.new(0.184049,0,0.955393,0),ZIndex=1},k={
						{n="Backdrop",c="ImageLabel",a={F2R="U:32"},p={Position=UDim2.new(-0.035714,0,-0.010453,0),Size=UDim2.new(1.071429,0,1.020906,0),ZIndex=1,Image=(IMG["ua176f46"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_ZoneName",c="TextLabel",a={F2R="",Z10Pos=UDim2.fromScale(0.032584,0.038811),Z10Size=UDim2.fromScale(0.952381,0.108106),Z11Pos=UDim2.fromScale(0.032648,0.042051),Z11Size=UDim2.fromScale(0.952381,0.054446),Z12Pos=UDim2.fromScale(0.031755,0.041675),Z12Size=UDim2.fromScale(0.952381,0.048946),Z1Pos=UDim2.fromScale(0.034940,0.038941),Z1Size=UDim2.fromScale(0.952381,0.137143),Z2Pos=UDim2.fromScale(0.034493,0.038916),Z2Size=UDim2.fromScale(0.952381,0.131630),Z3Pos=UDim2.fromScale(0.031012,0.037798),Z3Size=UDim2.fromScale(0.952381,0.090592),Z4Pos=UDim2.fromScale(0.030808,0.036532),Z4Size=UDim2.fromScale(0.952381,0.090592),Z5Pos=UDim2.fromScale(0.032703,0.038818),Z5Size=UDim2.fromScale(0.952381,0.109577),Z6Pos=UDim2.fromScale(0.032584,0.038811),Z6Size=UDim2.fromScale(0.952381,0.108106),Z7Pos=UDim2.fromScale(0.034940,0.043017),Z7Size=UDim2.fromScale(0.952381,0.068571),Z8Pos=UDim2.fromScale(0.034940,0.038941),Z8Size=UDim2.fromScale(0.952381,0.137143),Z9Pos=UDim2.fromScale(0.034912,0.043006),Z9Size=UDim2.fromScale(0.952381,0.068396)},p={Position=UDim2.new(0.03494,0,0.038941,0),Size=UDim2.new(0.952381,0,0.137143,0),ZIndex=2,Text="MINI\nMART",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=20,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.846},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0697,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ZoneName",c="TextLabel",a={F2R="U:33",Z10Pos=UDim2.fromScale(0.023810,0.035636),Z10Size=UDim2.fromScale(0.952381,0.108106),Z11Pos=UDim2.fromScale(0.023810,0.038853),Z11Size=UDim2.fromScale(0.952381,0.054446),Z12Pos=UDim2.fromScale(0.023810,0.038800),Z12Size=UDim2.fromScale(0.952381,0.048946),Z1Pos=UDim2.fromScale(0.023810,0.034913),Z1Size=UDim2.fromScale(0.952381,0.137143),Z2Pos=UDim2.fromScale(0.023810,0.035050),Z2Size=UDim2.fromScale(0.952381,0.131630),Z3Pos=UDim2.fromScale(0.023810,0.035192),Z3Size=UDim2.fromScale(0.952381,0.090592),Z4Pos=UDim2.fromScale(0.023810,0.033999),Z4Size=UDim2.fromScale(0.952381,0.090592),Z5Pos=UDim2.fromScale(0.023810,0.035599),Z5Size=UDim2.fromScale(0.952381,0.109577),Z6Pos=UDim2.fromScale(0.023810,0.035636),Z6Size=UDim2.fromScale(0.952381,0.108106),Z7Pos=UDim2.fromScale(0.023810,0.038990),Z7Size=UDim2.fromScale(0.952381,0.068571),Z8Pos=UDim2.fromScale(0.023810,0.034913),Z8Size=UDim2.fromScale(0.952381,0.137143),Z9Pos=UDim2.fromScale(0.023810,0.038988),Z9Size=UDim2.fromScale(0.952381,0.068396)},p={Position=UDim2.new(0.02381,0,0.034913,0),Size=UDim2.new(0.952381,0,0.137143,0),ZIndex=3,Text="MINI\nMART",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=20,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.846},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e4e8f4"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0697,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ShadowBox",c="Frame",a={F2R="U:34"},p={Position=UDim2.new(0.107143,0,0.362369,0),Size=UDim2.new(0.809524,0,0.236934,0),ZIndex=4},k={
							{n="IconShadow",c="ImageLabel",a={F2R="U:35"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image="",ImageColor3=Color3.fromHex("#000000"),ImageTransparency=0.59,ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="ZoneIcon",c="Frame",a={F2R="U:36",R=1},p={Position=UDim2.new(0.095238,0,0.351916,0),Size=UDim2.new(0.809524,0,0.236934,0),ZIndex=5},k={
							{n="Icon",c="ImageLabel",a={F2R="U:37"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image="",ScaleType=Enum.ScaleType.Fit}}
						}},
						{n="F2R_Shadow_ZoneCount",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.039524,0,0.873659,0),Size=UDim2.new(0.952381,0,0.096807,0),ZIndex=6,Text="5/12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.853},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0651,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="ZoneCount",c="TextLabel",a={F2R="U:38"},p={Position=UDim2.new(0.02381,0,0.867973,0),Size=UDim2.new(0.952381,0,0.096807,0),ZIndex=7,Text="5/12",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=28,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.853},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e4e8f4"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0651,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="Cards",c="Frame",a={F2R="U:39"},p={Position=UDim2.new(0.219982,0,0.009987,0),Size=UDim2.new(0.773444,0,0.955393,0),ZIndex=2},k={
						{c="UIGridLayout",p={CellSize=UDim2.new(0.22153,0,0.302207,0),CellPadding=UDim2.new(0.03796,0,0.04669,0),SortOrder=Enum.SortOrder.LayoutOrder,FillDirectionMaxCells=4}},
						{n="Template",c="TextButton",a={F2R="U:40"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.22153,0,0.302207,0),Visible=false,ZIndex=1},k={
							{n="Backdrop",c="ImageLabel",a={F2R="U:41"},p={Position=UDim2.new(-0.038363,0,-0.034589,0),Size=UDim2.new(1.076726,0,1.069178,0),ZIndex=1,Image=(IMG["u7176210"] or ""),ScaleType=Enum.ScaleType.Fit}},
							{n="Glow",c="Frame",a={F2R="U:42"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=2},k={
								{n="Rays",c="ImageLabel",a={F2R="U:43",L1Pos=UDim2.fromScale(-0.331841,-0.226960),L1Size=UDim2.fromScale(1.663683,1.500000),L2Pos=UDim2.fromScale(-0.331841,-0.159339),L2Size=UDim2.fromScale(1.663683,1.500000),L3Pos=UDim2.fromScale(-0.331841,-0.129535),L3Size=UDim2.fromScale(1.663683,1.500000)},p={Position=UDim2.new(-0.331841,0,-0.22696,0),Size=UDim2.new(1.663683,0,1.5,0),ZIndex=1,Image=(IMG["u82a6c29"] or ""),ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="Selected",c="Frame",a={F2R="U:44"},p={Position=UDim2.new(0.019182,0,0.017294,0),Size=UDim2.new(0.961637,0,0.965411,0),Visible=false,ZIndex=3,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
								{c="UICorner",p={CornerRadius=UDim.new(0.05984,0)}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(0.5554,Color3.fromHex("#0a0b10")),ColorSequenceKeypoint.new(1,Color3.fromHex("#0a0b10"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.381),NumberSequenceKeypoint.new(0.5554,0.7),NumberSequenceKeypoint.new(1,0.7)})}}
							}},
							{n="ShadowBox",c="Frame",a={F2R="U:45",L1Pos=UDim2.fromScale(0.076726,0.250538),L1Size=UDim2.fromScale(0.872123,0.614181),L2Pos=UDim2.fromScale(0.076726,0.385780),L2Size=UDim2.fromScale(0.872123,0.478939),L3Pos=UDim2.fromScale(0.076726,0.445388),L3Size=UDim2.fromScale(0.872123,0.419331)},p={Position=UDim2.new(0.076726,0,0.250538,0),Size=UDim2.new(0.872123,0,0.614181,0),ZIndex=4},k={
								{n="IconShadow",c="ImageLabel",a={F2R="U:46"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image="",ImageColor3=Color3.fromHex("#000000"),ImageTransparency=0.59,ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="IconBox",c="Frame",a={F2R="U:47",L1Pos=UDim2.fromScale(0.063939,0.215949),L1R=1.28027,L1Size=UDim2.fromScale(0.872123,0.614181),L2Pos=UDim2.fromScale(0.063939,0.351191),L2R=1.64179,L2Size=UDim2.fromScale(0.872123,0.478939),L3Pos=UDim2.fromScale(0.063939,0.410799),L3R=1.87517,L3Size=UDim2.fromScale(0.872123,0.419331)},p={Position=UDim2.new(0.063939,0,0.215949,0),Size=UDim2.new(0.872123,0,0.614181,0),ZIndex=5},k={
								{n="Icon",c="ImageLabel",a={F2R="U:48"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image="",ScaleType=Enum.ScaleType.Fit}},
								{n="Silhouette",c="ImageLabel",a={F2R="U:49"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),Visible=false,ZIndex=2,Image="",ImageColor3=Color3.fromHex("#000000"),ScaleType=Enum.ScaleType.Fit}}
							}},
							{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R="",L1Pos=UDim2.fromScale(0.065633,0.068146),L1Size=UDim2.fromScale(0.884910,0.153492),L2Pos=UDim2.fromScale(0.065633,0.059021),L2Size=UDim2.fromScale(0.884910,0.306985),L3Pos=UDim2.fromScale(0.064930,0.012902),L3Size=UDim2.fromScale(0.884910,0.449654)},p={Position=UDim2.new(0.065633,0,0.068146,0),Size=UDim2.new(0.88491,0,0.153492,0),ZIndex=6,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.881},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0725,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="ItemName",c="TextLabel",a={F2R="U:50",L1Pos=UDim2.fromScale(0.057545,0.059130),L1Size=UDim2.fromScale(0.884910,0.153492),L2Pos=UDim2.fromScale(0.057545,0.050005),L2Size=UDim2.fromScale(0.884910,0.306985),L3Pos=UDim2.fromScale(0.057545,0.004669),L3Size=UDim2.fromScale(0.884910,0.449654)},p={Position=UDim2.new(0.057545,0,0.05913,0),Size=UDim2.new(0.88491,0,0.153492,0),ZIndex=7,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.881},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e4e8f4"))}),Rotation=90}},
								{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0725,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="F2R_Shadow_Rarity",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.007737,0,0.801091,0),Size=UDim2.new(1,0,0.149885,0),ZIndex=8,Text="Common",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.842},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0694,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}},
							{n="Rarity",c="TextLabel",a={F2R="U:51"},p={Position=UDim2.new(0,0,0.792467,0),Size=UDim2.new(1,0,0.149885,0),ZIndex=9,Text="Common",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.842},k={
								{c="UITextSizeConstraint",p={MinTextSize=8}},
								{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0694,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
							}}
						}}
					}}
				}}
			}},
			{n="ScrollTrack",c="Frame",a={F2R="U:52"},p={Position=UDim2.new(0.748734,0,0.041667,0),Size=UDim2.new(0.006329,0,0.919872,0),ZIndex=8,BackgroundColor3=Color3.fromHex("#090a14"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}},
				{n="ScrollThumb",c="Frame",a={F2R="U:53"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.125436,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.5,0)}}
				}}
			}},
			{n="ItemPanel",c="Frame",a={F2R="U:54"},p={Position=UDim2.new(0.772152,0,0.041667,0),Size=UDim2.new(0.208861,0,0.355769,0),ZIndex=9},k={
				{n="Backdrop",c="ImageLabel",a={F2R="U:55"},p={Position=UDim2.new(-0.022727,0,-0.027027,0),Size=UDim2.new(1.045455,0,1.054054,0),ZIndex=1,Image=(IMG["uc296624"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="ShadowBox",c="Frame",a={F2R="U:56",L1MPos=UDim2.fromScale(0.159091,0.108108),L1MSize=UDim2.fromScale(0.696970,0.333333),L1Pos=UDim2.fromScale(0.159091,0.108108),L1Size=UDim2.fromScale(0.696970,0.450450),L2MPos=UDim2.fromScale(0.159091,0.108108),L2MSize=UDim2.fromScale(0.696970,0.243243),L2Pos=UDim2.fromScale(0.159091,0.108108),L2Size=UDim2.fromScale(0.696970,0.360360)},p={Position=UDim2.new(0.159091,0,0.108108,0),Size=UDim2.new(0.69697,0,0.333333,0),ZIndex=2},k={
					{n="IconShadow",c="ImageLabel",a={F2R="U:57"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image="",ImageColor3=Color3.fromHex("#000000"),ImageTransparency=0.59,ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="BigIcon",c="Frame",a={F2R="U:58",L1MPos=UDim2.fromScale(0.151515,0.081081),L1MR=2.48649,L1MSize=UDim2.fromScale(0.696970,0.333333),L1Pos=UDim2.fromScale(0.151515,0.081081),L1R=1.84,L1Size=UDim2.fromScale(0.696970,0.450450),L2MPos=UDim2.fromScale(0.151515,0.081081),L2MR=3.40741,L2MSize=UDim2.fromScale(0.696970,0.243243),L2Pos=UDim2.fromScale(0.151515,0.081081),L2R=2.3,L2Size=UDim2.fromScale(0.696970,0.360360)},p={Position=UDim2.new(0.151515,0,0.081081,0),Size=UDim2.new(0.69697,0,0.333333,0),ZIndex=3},k={
					{n="Icon",c="ImageLabel",a={F2R="U:59"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image="",ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="F2R_Shadow_ItemName",c="TextLabel",a={F2R="",L1MPos=UDim2.fromScale(0.081174,0.444678),L1MSize=UDim2.fromScale(0.848485,0.135580),L1Pos=UDim2.fromScale(0.081174,0.566300),L1Size=UDim2.fromScale(0.848485,0.135580),L2MPos=UDim2.fromScale(0.080133,0.348775),L2MSize=UDim2.fromScale(0.848485,0.234234),L2Pos=UDim2.fromScale(0.080133,0.470396),L2Size=UDim2.fromScale(0.848485,0.234234)},p={Position=UDim2.new(0.081174,0,0.444678,0),Size=UDim2.new(0.848485,0,0.13558,0),ZIndex=4,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.863},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0711,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="ItemName",c="TextLabel",a={F2R="U:60",L1MPos=UDim2.fromScale(0.075758,0.436714),L1MSize=UDim2.fromScale(0.848485,0.135580),L1Pos=UDim2.fromScale(0.075758,0.558336),L1Size=UDim2.fromScale(0.848485,0.135580),L2MPos=UDim2.fromScale(0.075758,0.342342),L2MSize=UDim2.fromScale(0.848485,0.234234),L2Pos=UDim2.fromScale(0.075758,0.463964),L2Size=UDim2.fromScale(0.848485,0.234234)},p={Position=UDim2.new(0.075758,0,0.436714,0),Size=UDim2.new(0.848485,0,0.13558,0),ZIndex=5,Text="???",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=15,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.863},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e4e8f4"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0711,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_EarnsValue",c="TextLabel",a={F2R="",L1MPos=UDim2.fromScale(0.052538,0.610955),L1MSize=UDim2.fromScale(0.909091,0.177297),L1Pos=UDim2.fromScale(0.053163,0.739187),L1Size=UDim2.fromScale(0.909091,0.192941),L2MPos=UDim2.fromScale(0.052538,0.610955),L2MSize=UDim2.fromScale(0.909091,0.177297),L2Pos=UDim2.fromScale(0.053163,0.739187),L2Size=UDim2.fromScale(0.909091,0.192941)},p={Position=UDim2.new(0.052538,0,0.610955,0),Size=UDim2.new(0.909091,0,0.177297,0),ZIndex=6,Text="$3/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=20,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.846},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0697,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="EarnsValue",c="TextLabel",a={F2R="U:61",L1MPos=UDim2.fromScale(0.045455,0.600541),L1MSize=UDim2.fromScale(0.909091,0.177297),L1Pos=UDim2.fromScale(0.045455,0.727854),L1Size=UDim2.fromScale(0.909091,0.192941),L2MPos=UDim2.fromScale(0.045455,0.600541),L2MSize=UDim2.fromScale(0.909091,0.177297),L2Pos=UDim2.fromScale(0.045455,0.727854),L2Size=UDim2.fromScale(0.909091,0.192941)},p={Position=UDim2.new(0.045455,0,0.600541,0),Size=UDim2.new(0.909091,0,0.177297,0),ZIndex=7,Text="$3/s",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=20,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.846},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff9b0")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffd23a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff9f0f"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0697,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_NotFoundLabel",c="TextLabel",a={F2R="",L1MPos=UDim2.fromScale(0.050455,0.633965),L1MSize=UDim2.fromScale(0.909091,0.125151),L1Pos=UDim2.fromScale(0.050455,0.769100),L1Size=UDim2.fromScale(0.909091,0.125151),L2MPos=UDim2.fromScale(0.050455,0.633965),L2MSize=UDim2.fromScale(0.909091,0.125151),L2Pos=UDim2.fromScale(0.050455,0.769100),L2Size=UDim2.fromScale(0.909091,0.125151)},p={Position=UDim2.new(0.050455,0,0.633965,0),Size=UDim2.new(0.909091,0,0.125151,0),Visible=false,ZIndex=8,Text="NOT FOUND YET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.853},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0703,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="NotFoundLabel",c="TextLabel",a={F2R="U:62",L1MPos=UDim2.fromScale(0.045455,0.626614),L1MSize=UDim2.fromScale(0.909091,0.125151),L1Pos=UDim2.fromScale(0.045455,0.761749),L1Size=UDim2.fromScale(0.909091,0.125151),L2MPos=UDim2.fromScale(0.045455,0.626614),L2MSize=UDim2.fromScale(0.909091,0.125151),L2Pos=UDim2.fromScale(0.045455,0.761749),L2Size=UDim2.fromScale(0.909091,0.125151)},p={Position=UDim2.new(0.045455,0,0.626614,0),Size=UDim2.new(0.909091,0,0.125151,0),Visible=false,ZIndex=9,Text="NOT FOUND YET",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.853},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e4e8f4"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0703,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_DetailMutations",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.050038,0,0.813045,0),Size=UDim2.new(0.909091,0,0.117117,0),ZIndex=10,Text="",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.842},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0694,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="DetailMutations",c="TextLabel",a={F2R="U:63"},p={Position=UDim2.new(0.045455,0,0.806306,0),Size=UDim2.new(0.909091,0,0.117117,0),ZIndex=11,Text="",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.842},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e4e8f4"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0694,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="ZonePanel",c="Frame",a={F2R="U:64"},p={Position=UDim2.new(0.772152,0,0.440385,0),Size=UDim2.new(0.208861,0,0.333333,0),ZIndex=10},k={
				{n="Backdrop",c="ImageLabel",a={F2R="U:65"},p={Position=UDim2.new(-0.022727,0,-0.028846,0),Size=UDim2.new(1.045455,0,1.057692,0),ZIndex=1,Image=(IMG["uc9bf281"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="ShadowBox",c="Frame",a={F2R="U:66"},p={Position=UDim2.new(0.075758,0,0.115385,0),Size=UDim2.new(0.174242,0,0.25,0),ZIndex=2},k={
					{n="IconShadow",c="ImageLabel",a={F2R="U:67"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image="",ImageColor3=Color3.fromHex("#000000"),ImageTransparency=0.59,ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="PrizeIcon",c="Frame",a={F2R="U:68",R=0.88462},p={Position=UDim2.new(0.068182,0,0.086538,0),Size=UDim2.new(0.174242,0,0.25,0),ZIndex=3},k={
					{n="Icon",c="ImageLabel",a={F2R="U:69"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image="",ScaleType=Enum.ScaleType.Fit}}
				}},
				{n="F2R_Shadow_ZonePrizeLabel",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.254583,0,0.080586,0),Size=UDim2.new(0.704545,0,0.122443,0),ZIndex=4,Text="ZONE 1 PRIZE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.842},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0694,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="ZonePrizeLabel",c="TextLabel",a={F2R="U:70"},p={Position=UDim2.new(0.25,0,0.073394,0),Size=UDim2.new(0.704545,0,0.122443,0),ZIndex=5,Text="ZONE 1 PRIZE",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=13,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.842},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e4e8f4"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0694,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="F2R_Shadow_ZonePrizeName",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.262784,0,0.23668,0),Size=UDim2.new(0.666667,0,0.13914,0),ZIndex=6,Text="Wrench",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.889},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0732,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="ZonePrizeName",c="TextLabel",a={F2R="U:71"},p={Position=UDim2.new(0.257576,0,0.228507,0),Size=UDim2.new(0.666667,0,0.13914,0),ZIndex=7,Text="Wrench",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=14,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.889},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#fff9b0")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffd23a")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff9f0f"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0732,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="ClaimButton",c="TextButton",a={F2R="U:72"},p={Position=UDim2.new(0.083333,0,0.475962,0),Size=UDim2.new(0.833333,0,0.423077,0),ZIndex=8},k={
					{n="Face",c="Frame",a={F2R="U:73"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12273,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a6ff48")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5ee00f"))}),Rotation=90}},
						{n="InnerStroke",c="Frame",a={F2R="U:74"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.12273,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04295,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}},
					{n="OuterStroke",c="Frame",a={F2R="U:75"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.12273,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Dim",c="Frame",a={F2R="U:76"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3,BackgroundColor3=Color3.fromHex("#15132e"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11364,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.05455,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Content",c="Frame",a={F2R="U:77"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=4},k={
						{n="PrizeLock",c="ImageLabel",a={F2R="U:78"},p={Position=UDim2.new(0.077269,0,0.068182,0),Size=UDim2.new(0.306061,0,0.818182,0),ZIndex=1,Image=(IMG["u4a27507"] or ""),ScaleType=Enum.ScaleType.Fit}},
						{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.367572,0,0.245081,0),Size=UDim2.new(0.521221,0,0.526202,0),ZIndex=2,Text="LOCKED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=23,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.866},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0713,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}},
						{n="Label",c="TextLabel",a={F2R="U:79"},p={Position=UDim2.new(0.357572,0,0.214172,0),Size=UDim2.new(0.521221,0,0.526202,0),ZIndex=3,Text="LOCKED",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=23,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.866},k={
							{c="UITextSizeConstraint",p={MinTextSize=8}},
							{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e4e8f4"))}),Rotation=90}},
							{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0713,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
						}}
					}}
				}}
			}},
			{n="UnlockedBar",c="Frame",a={F2R="U:80"},p={Position=UDim2.new(0.772152,0,0.816667,0),Size=UDim2.new(0.208861,0,0.144872,0),ZIndex=11,BackgroundColor3=Color3.fromHex("#15132e"),BackgroundTransparency=0},k={
				{c="UICorner",p={CornerRadius=UDim.new(0.11062,0)}},
				{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0531,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}},
				{n="Fill",c="Frame",a={F2R="U:81"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(0.04545,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0,5)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#b8ff5c")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#84e82e")),ColorSequenceKeypoint.new(1,Color3.fromHex("#4fd000"))}),Rotation=90}}
				}},
				{n="BookIcon",c="ImageLabel",a={F2R="U:82"},p={Position=UDim2.new(0.126866,0,0.121436,0),Size=UDim2.new(0.292929,0,0.757129,0),ZIndex=2,Image=(IMG["u83be0c7"] or ""),ScaleType=Enum.ScaleType.Fit}},
				{n="F2R_Shadow_Counter",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.446664,0,0.319178,0),Size=UDim2.new(0.5297,0,0.409786,0),ZIndex=3,Text="2 / 145",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.975},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0691,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Counter",c="TextLabel",a={F2R="U:83"},p={Position=UDim2.new(0.439997,0,0.295107,0),Size=UDim2.new(0.5297,0,0.409786,0),ZIndex=4,Text="2 / 145",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=19,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.975},k={
					{c="UITextSizeConstraint",p={MinTextSize=8}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e4e8f4"))}),Rotation=90}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0691,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}}
			}},
			{n="ClaimAllButton",c="TextButton",a={F2R="U:84"},p={Position=UDim2.new(0.772152,0,0.816667,0),Size=UDim2.new(0.208861,0,0.144872,0),Visible=false,ZIndex=12},k={
				{n="Face",c="Frame",a={F2R="U:85"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ClipsDescendants=true,ZIndex=1,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11947,0)}},
					{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#a6ff48")),ColorSequenceKeypoint.new(1,Color3.fromHex("#5ee00f"))}),Rotation=90}},
					{n="InnerStroke",c="Frame",a={F2R="U:86"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.11947,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04181,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}},
				{n="OuterStroke",c="Frame",a={F2R="U:87"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
					{c="UICorner",p={CornerRadius=UDim.new(0.11947,0)}},
					{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0531,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
				}},
				{n="Content",c="Frame",a={F2R="U:88"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
					{n="F2R_Shadow_Label",c="TextLabel",a={F2R=""},p={Position=UDim2.new(0.05108,0,0.325307,0),Size=UDim2.new(0.909091,0,0.345757,0),ZIndex=1,Text="CLAIM ALL (1)",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#0c0d1c"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.977},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Label",c="TextLabel",a={F2R="U:89"},p={Position=UDim2.new(0.045455,0,0.304998,0),Size=UDim2.new(0.909091,0,0.345757,0),ZIndex=2,Text="CLAIM ALL (1)",FontFace=Font.new("rbxasset://fonts/families/Montserrat.json",Enum.FontWeight.Heavy,Enum.FontStyle.Normal),TextSize=16,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=0.977},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.5,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#e4e8f4"))}),Rotation=90}},
						{c="UIStroke",p={Color=Color3.fromHex("#0c0d1c"),Thickness=0.0692,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}},
			{n="CloseButton",c="TextButton",a={F2R="U:90"},p={Position=UDim2.new(0.963608,0,-0.092949,0),Size=UDim2.new(0.06962,0,0.141026,0),ZIndex=13},k={
				{n="Dessin",c="Frame",a={F2R="U:91"},p={Position=UDim2.new(0.113636,0,0.113636,0),Size=UDim2.new(0.772727,0,0.772727,0),ZIndex=1},k={
					{n="Lip",c="Frame",a={F2R="U:92"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,BackgroundColor3=Color3.fromHex("#922755"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.06485,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Outer,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="Face",c="Frame",a={F2R="U:93"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,0.875,0),ClipsDescendants=true,ZIndex=2,BackgroundColor3=Color3.fromHex("#ffffff"),BackgroundTransparency=0},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.17855,0)}},
						{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ff1c5d")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ff0f4c"))}),Rotation=90}},
						{n="Quilt",c="ImageLabel",a={F2R="U:94"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=1,Image=(IMG["48d6dcc4"] or ""),ImageTransparency=0.91,ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.new(0.905882,0,1.035294,0)}},
						{n="Rim",c="Frame",a={F2R="U:95"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=2},k={
							{c="UICorner",p={CornerRadius=UDim.new(0.17855,0)}},
							{c="UIStroke",p={Color=Color3.fromHex("#ffffff"),Thickness=0.04017,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,BorderStrokePosition=Enum.BorderStrokePosition.Inner,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize},k={{c="UIGradient",p={Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.55,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(0.9,Color3.fromHex("#ffffff")),ColorSequenceKeypoint.new(1,Color3.fromHex("#ffffff"))}),Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.45),NumberSequenceKeypoint.new(0.55,0.45),NumberSequenceKeypoint.new(0.9,1),NumberSequenceKeypoint.new(1,1)})}}}}
						}}
					}},
					{n="Shade",c="Frame",a={F2R="U:96"},p={Position=UDim2.new(0,0,0,0),Size=UDim2.new(1,0,1,0),ZIndex=3},k={
						{c="UICorner",p={CornerRadius=UDim.new(0.1875,0)}}
					}},
					{n="LabelShadow",c="TextLabel",a={F2R="U:97"},p={Position=UDim2.new(0.1875,0,0.125,0),Size=UDim2.new(0.625,0,0.781265,0),ZIndex=4,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#0d0d14"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.203},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.139,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}},
					{n="XLabel",c="TextLabel",a={F2R="U:99"},p={Position=UDim2.new(0.1875,0,0.0625,0),Size=UDim2.new(0.625,0,0.781265,0),ZIndex=5,Text="X",FontFace=Font.new("rbxasset://fonts/families/FredokaOne.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal),TextSize=26,TextScaled=true,TextColor3=Color3.fromHex("#ffffff"),TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,TextWrapped=true,LineHeight=1.203},k={
						{c="UITextSizeConstraint",p={MinTextSize=8}},
						{c="UIStroke",p={Color=Color3.fromHex("#0d0d14"),Thickness=0.139,LineJoinMode=Enum.LineJoinMode.Round,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual,StrokeSizingMode=Enum.StrokeSizingMode.ScaledSize}}
					}}
				}}
			}}
		}}
	}}

local made = 0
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
	for key, value in s.p do
		inst[key] = value
	end
	for key, value in s.a or {} do
		if key ~= "F2R" then
			inst:SetAttribute(key, value)
		end
	end
	if inst:IsA("TextLabel") and inst.TextScaled then
		inst.TextWrapped = true
	end
	for _, child in s.k or {} do
		build(child, inst)
	end
	inst.Parent = parent
	made += 1
	return inst
end

-- L'écran, avec les réglages de l'Index en service.
local screen = Instance.new("ScreenGui")
local model = StarterGui:FindFirstChild("UI_Index_F2R") or StarterGui:FindFirstChild("UI_Index")
if model then
	screen.DisplayOrder = model.DisplayOrder
	for name, value in model:GetAttributes() do
		screen:SetAttribute(name, value)
	end
end
screen.Name = NEW
screen.Enabled = false -- le code l'allume
screen.ResetOnSpawn = false
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets -- 390 px utiles au téléphone, comme la planche
screen:SetAttribute("UiLot", LOT)
for name, key in BACKDROPS do
	screen:SetAttribute(name, IMG[key] or "")
end
for name, hex in RARITY_TEXT do
	screen:SetAttribute(name, Color3.fromHex(hex))
end
local root = build(SPEC, nil)
root.AnchorPoint = Vector2.new(0.5, 0.5) -- elle grossit depuis son centre
root.Position = UDim2.new(0.5, 0, 0.494203, 6.261)
root.Size = UDim2.new(0.946768, -15.148, 0.488913, 155.324)
local ratio = Instance.new("UIAspectRatioConstraint")
ratio.AspectRatio = 2.158960
ratio.DominantAxis = Enum.DominantAxis.Height
ratio.AspectType = Enum.AspectType.FitWithinMaxSize
ratio.Parent = root
root.Parent = screen

-- Contrat de UI_Index (Contract/UI.luau, origin/main) : chaque nom est cherché comme le code le fait.
local problems = {}
for path, class in
	{
		CloseButton = "GuiButton", ["Tabs.WorldTab"] = "GuiButton", ["Tabs.MutationsTab"] = "GuiButton", ["Tabs.WorldTab.Pressed"] = "", ["Tabs.WorldTab.Relief"] = "", ["Tabs.WorldTab.Label"] = "TextLabel",
		List = "ScrollingFrame", ["List.ZoneSection"] = "", Cards = "Frame", ["Cards.Template"] = "GuiButton", ["Cards.Template.Icon"] = "ImageLabel", ["Cards.Template.Silhouette"] = "ImageLabel",
		["Cards.Template.Selected"] = "", ["Cards.Template.ItemName"] = "TextLabel", ["Cards.Template.Rarity"] = "TextLabel", ["Cards.Template.Backdrop"] = "ImageLabel",
		["ZoneHeader.ZoneName"] = "TextLabel", ["ZoneHeader.ZoneIcon.Icon"] = "ImageLabel", ["ZoneHeader.ZoneCount"] = "TextLabel", ["ZoneHeader.Backdrop"] = "ImageLabel",
		ItemPanel = "", ["ItemPanel.BigIcon.Icon"] = "ImageLabel", ["ItemPanel.ItemName"] = "TextLabel", ["ItemPanel.EarnsValue"] = "TextLabel", ["ItemPanel.NotFoundLabel"] = "TextLabel",
		["ItemPanel.DetailMutations"] = "TextLabel", ["ItemPanel.Backdrop"] = "ImageLabel", ["ZonePanel.ClaimButton"] = "GuiButton", ["ZonePanel.ClaimButton.Label"] = "TextLabel",
		["ZonePanel.ClaimButton.Dim"] = "", ["ZonePanel.ClaimButton.PrizeLock"] = "ImageLabel", ["ZonePanel.ZonePrizeLabel"] = "TextLabel", ["ZonePanel.ZonePrizeName"] = "TextLabel",
		["ZonePanel.PrizeIcon.Icon"] = "ImageLabel", ["ZonePanel.Backdrop"] = "ImageLabel", ["UnlockedBar.Counter"] = "TextLabel", ["UnlockedBar.Fill"] = "", ClaimAllButton = "GuiButton",
		["ClaimAllButton.Label"] = "TextLabel", ["ScrollTrack.ScrollThumb"] = "",
	}
do
	local current = screen
	for segment in string.gmatch(path, "[^%.]+") do
		current = current and current:FindFirstChild(segment, true)
	end
	if not current then
		table.insert(problems, path .. " absent")
	elseif class ~= "" and not current:IsA(class) then
		table.insert(problems, `{path} : {current.ClassName} au lieu de {class}`)
	end
end
for _, d in screen:GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		table.insert(problems, "script " .. d.Name)
	end
end
print(`[Index v20] {made} éléments construits. Images manquantes : {#missing}.`)
if #missing > 0 then
	warn(`[Index v20] images sans ID : {table.concat(missing, ", ")}`)
end
assert(#problems == 0, "Index v20 : " .. table.concat(problems, ", "))

-- APERCU : remplit l'écran comme le code devra le faire (texte pour Cantin, fonctions disposer et cadrer).
local VISUAL = {
	Items = {
		Z1_ChocolatDeDubai = { Card = "Dubai\nChocolate", Panel = "Dubai Chocolate", Box = { 0.0664, 0.0293, 0.9336, 0.9727 } },
		Z1_BoissonSigma = { Card = "Sigma Drink", Panel = "Sigma Drink", Box = { 0.2324, 0.0332, 0.7695, 0.9707 } },
		Z1_Canette67 = { Card = "\"67\" Can", Panel = "\"67\" Can", Box = { 0.0273, 0.0918, 0.9727, 0.9082 } },
		Z1_BananeScotchee = { Card = "Taped\nBanana", Panel = "Taped Banana", Box = { 0.1582, 0.0293, 0.8438, 0.9727 } },
		Z1_ChipsMystere = { Card = "Mystery\nChips", Panel = "Mystery Chips", Box = { 0.1914, 0.0312, 0.8086, 0.9688 } },
		Z1_PouletALunettes = { Card = "Cool Fried\nChicken", Panel = "Cool Fried Chicken", Box = { 0.1816, 0.0312, 0.8242, 0.9688 } },
		Z1_GlaceArcEnCiel = { Card = "Rainbow\nIce Cream", Panel = "Rainbow Ice Cream", Box = { 0.2383, 0.0312, 0.7656, 0.9707 } },
		Z1_SachetSurprise = { Card = "Mystery\nBag", Panel = "Mystery Bag", Box = { 0.1523, 0.0332, 0.8477, 0.9707 } },
		Z1_PastequeMewing = { Card = "Mewing\nWater-\nmelon", Panel = "Mewing\nWatermelon", Box = { 0.0293, 0.0449, 0.9746, 0.957 } },
		Z2_OursGelifieGeant = { Card = "Giant\nGummy\nBear", Panel = "Giant Gummy Bear", Box = { 0.166, 0.0312, 0.8379, 0.9707 } },
		Z2_MachineABonbons = { Card = "Candy\nMachine", Panel = "Candy Machine", Box = { 0.2012, 0.0312, 0.7988, 0.9707 } },
		Z2_BusEnGelatine = { Card = "Jelly\nDouble-\nDecker", Panel = "Jelly Double-\nDecker", Box = { 0.0293, 0.1191, 0.9727, 0.8848 } },
		Z2_ChapeauDePirate = { Card = "Pirate\nTricorn", Panel = "Pirate Tricorn", Box = { 0.0898, 0.0605, 0.877, 0.6738 } },
		Z2_Boussole = { Card = "Brass\nCompass", Panel = "Brass Compass", Box = { 0.2676, 0.0605, 0.7949, 0.748 } },
		Z2_CarteAuTresor = { Card = "Treasure\nMap", Panel = "Treasure Map", Box = { 0.0293, 0.1895, 0.9707, 0.6699 } },
		Z2_TonneauDeRhum = { Card = "Rum Barrel", Panel = "Rum Barrel", Box = { 0.1953, 0.0605, 0.8047, 0.8438 } },
		Z2_LongueVue = { Card = "Brass\nSpyglass", Panel = "Brass Spyglass", Box = { 0.0293, 0.1562, 0.9707, 0.5977 } },
		Z2_SabreDeCorsaire = { Card = "Corsair\nCutlass", Panel = "Corsair Cutlass", Box = { 0.0293, 0.1738, 0.9707, 0.6836 } },
		Z2_BateauEnBouteille = { Card = "Ship in\na Bottle", Panel = "Ship in a Bottle", Box = { 0.0703, 0.0605, 0.8809, 0.6621 } },
		Z2_PerroquetPirate = { Card = "Pirate\nParrot", Panel = "Pirate Parrot", Box = { 0.2246, 0.0605, 0.7754, 0.8281 } },
		Z2_CoffreAuTresor = { Card = "Treasure\nChest", Panel = "Treasure Chest", Box = { 0.1133, 0.0605, 0.8867, 0.8789 } },
		Z2_BateauPirate = { Card = "Pirate\nGalleon", Panel = "Pirate Galleon", Box = { 0.0957, 0.0605, 0.9043, 0.8633 } },
		Z2_CoeurMaudit = { Card = "Cursed\nHeart", Panel = "Cursed Heart", Box = { 0.1875, 0.0605, 0.8027, 0.6816 } },
		Z2_Kraken = { Card = "Kraken", Panel = "Kraken", Box = { 0.0293, 0.2246, 0.9707, 0.748 } },
		Z3_BouleDeNoel = { Card = "Glass\nOrnament", Panel = "Glass Ornament", Box = { 0.2305, 0.0605, 0.7773, 0.7305 } },
		Z3_ChaussetteGarnie = { Card = "Stuffed\nStocking", Panel = "Stuffed Stocking", Box = { 0.0918, 0.0605, 0.9082, 0.7129 } },
		Z3_CouronneDeHoux = { Card = "Holly\nWreath", Panel = "Holly Wreath", Box = { 0.1973, 0.0605, 0.8027, 0.7461 } },
		Z3_ClocheDoree = { Card = "Golden Bell", Panel = "Golden Bell", Box = { 0.248, 0.0605, 0.752, 0.7578 } },
		Z3_BouleANeige = { Card = "Snow Globe", Panel = "Snow Globe", Box = { 0.1914, 0.0605, 0.8086, 0.7949 } },
		Z3_CasseNoisette = { Card = "Nutcracker", Panel = "Nutcracker", Box = { 0.3262, 0.0605, 0.6387, 0.7891 } },
		Z3_BonhommeDeNeige = { Card = "Snowman", Panel = "Snowman", Box = { 0.3047, 0.0605, 0.7168, 0.7891 } },
		Z3_HotteDeCadeaux = { Card = "Gift Sack", Panel = "Gift Sack", Box = { 0.2246, 0.0605, 0.7754, 0.8262 } },
		Z3_SapinDecore = { Card = "Decorated\nTree", Panel = "Decorated Tree", Box = { 0.2812, 0.0605, 0.7168, 0.7969 } },
		Z3_RenneDore = { Card = "Golden\nReindeer", Panel = "Golden Reindeer", Box = { 0.2871, 0.0605, 0.7129, 0.8516 } },
		Z3_FloconDeCristal = { Card = "Crystal\nSnowflake", Panel = "Crystal Snowflake", Box = { 0.2305, 0.0605, 0.7695, 0.75 } },
		Z3_TraineauDuPereNoel = { Card = "Santa's\nSleigh", Panel = "Santa's Sleigh", Box = { 0.0293, 0.2031, 0.9707, 0.7344 } },
		Z4_FeuDeCamp = { Card = "Campfire", Panel = "Campfire", Box = { 0.0293, 0.084, 0.9707, 0.8223 } },
		Z4_Fossile = { Card = "Fossil", Panel = "Fossil", Box = { 0.0977, 0.0605, 0.9023, 0.7773 } },
		Z4_OeufDeDinosaure = { Card = "Dino Egg", Panel = "Dino Egg", Box = { 0.2031, 0.0605, 0.7969, 0.7637 } },
		Z4_Crane = { Card = "Dino Skull", Panel = "Dino Skull", Box = { 0.1777, 0.0605, 0.8223, 0.8047 } },
		Z4_AmbreMoustique = { Card = "Stone\nPhone", Panel = "Stone Phone", Box = { 0.1621, 0.0605, 0.8379, 0.8105 } },
		Z4_TigreDentsDeSabre = { Card = "Sabertooth\nTiger", Panel = "Sabertooth Tiger", Box = { 0.0859, 0.0605, 0.9141, 0.7402 } },
		Z4_Pterodactyle = { Card = "Pterodactyl", Panel = "Pterodactyl", Box = { 0.0293, 0.1445, 0.9688, 0.5547 } },
		Z4_Volcan = { Card = "Volcano", Panel = "Volcano", Box = { 0.0605, 0.0605, 0.9395, 0.8906 } },
		Z4_Mammouth = { Card = "Mammoth", Panel = "Mammoth", Box = { 0.082, 0.0605, 0.918, 0.7969 } },
		Z4_Triceratops = { Card = "Triceratops", Panel = "Triceratops", Box = { 0.0664, 0.0605, 0.9316, 0.8242 } },
		Z4_Brachiosaure = { Card = "Brachio-\nsaurus", Panel = "Brachiosaurus", Box = { 0.2246, 0.0605, 0.7754, 0.8945 } },
		Z4_TRex = { Card = "T-Rex", Panel = "T-Rex", Box = { 0.0293, 0.0723, 0.9707, 0.7793 } },
		Z5_PistoletLaser = { Card = "Ray Gun", Panel = "Ray Gun", Box = { 0.0293, 0.1934, 0.9707, 0.5996 } },
		Z5_RobotDore = { Card = "Golden\nRobot", Panel = "Golden Robot", Box = { 0.3066, 0.0605, 0.7031, 0.7969 } },
		Z5_EtoileTombee = { Card = "Fallen Star", Panel = "Fallen Star", Box = { 0.1641, 0.0605, 0.8359, 0.7832 } },
		Z5_RoverSpatial = { Card = "Space Rover", Panel = "Space Rover", Box = { 0.0293, 0.0898, 0.9707, 0.8203 } },
		Z5_Meteorite = { Card = "Meteorite", Panel = "Meteorite", Box = { 0.1992, 0.0605, 0.8008, 0.8164 } },
		Z5_CombinaisonDoree = { Card = "Golden\nSpace Suit", Panel = "Golden Space Suit", Box = { 0.3145, 0.0605, 0.6855, 0.8496 } },
		Z5_EpeePlasma = { Card = "Plasma\nSword", Panel = "Plasma Sword", Box = { 0.0312, 0.3047, 0.9707, 0.6387 } },
		Z5_Fusee = { Card = "Golden\nRocket", Panel = "Golden Rocket", Box = { 0.293, 0.0605, 0.6699, 0.877 } },
		Z5_SoucoupeVolante = { Card = "Flying\nSaucer", Panel = "Flying Saucer", Box = { 0.0293, 0.2266, 0.9707, 0.6797 } },
		Z5_AlienEnBocal = { Card = "Alien\nSpecimen", Panel = "Alien Specimen", Box = { 0.2617, 0.0605, 0.7383, 0.8594 } },
		Z5_PlaneteAnneaux = { Card = "Ringed\nPlanet", Panel = "Ringed Planet", Box = { 0.0293, 0.082, 0.9707, 0.7812 } },
		Z5_TrouNoir = { Card = "Black Hole", Panel = "Black Hole", Box = { 0.0293, 0.1465, 0.9707, 0.7891 } },
		Z6_Amphore = { Card = "Amphora", Panel = "Amphora", Box = { 0.291, 0.0605, 0.709, 0.8477 } },
		Z6_Colonne = { Card = "Greek\nColumn", Panel = "Greek Column", Box = { 0.2402, 0.0605, 0.7598, 0.8691 } },
		Z6_CasqueSpartiate = { Card = "Spartan\nHelmet", Panel = "Spartan Helmet", Box = { 0.2227, 0.0605, 0.7773, 0.875 } },
		Z6_SandalesDHermes = { Card = "Hermes'\nWinged\nSandals", Panel = "Hermes'\nWinged Sandals", Box = { 0.0293, 0.0781, 0.9707, 0.8594 } },
		Z6_ArmureSpartiate = { Card = "Spartan\nArmor", Panel = "Spartan Armor", Box = { 0.2812, 0.0605, 0.7188, 0.8105 } },
		Z6_BouclierDAthena = { Card = "Athena's\nShield", Panel = "Athena's Shield", Box = { 0.1582, 0.0605, 0.8418, 0.832 } },
		Z6_Meduse = { Card = "Medusa", Panel = "Medusa", Box = { 0.1074, 0.0605, 0.8926, 0.8223 } },
		Z6_Parthenon = { Card = "Parthenon", Panel = "Parthenon", Box = { 0.0293, 0.1133, 0.9707, 0.8867 } },
		Z6_Pegase = { Card = "Pegasus", Panel = "Pegasus", Box = { 0.2031, 0.0605, 0.7969, 0.8633 } },
		Z6_Cerbere = { Card = "Cerberus", Panel = "Cerberus", Box = { 0.0293, 0.0664, 0.9707, 0.8477 } },
		Z6_ChevalDeTroie = { Card = "Trojan\nHorse", Panel = "Trojan Horse", Box = { 0.0957, 0.0605, 0.9043, 0.8691 } },
		Z6_FoudreDeZeus = { Card = "Zeus'\nLightning\nBolt", Panel = "Zeus' Lightning Bolt", Box = { 0.3691, 0.0605, 0.625, 0.8086 } },
		Z7_Eventail = { Card = "Folding Fan", Panel = "Folding Fan", Box = { 0.082, 0.0605, 0.918, 0.7637 } },
		Z7_BolDeRamen = { Card = "Ramen\nBowl", Panel = "Ramen Bowl", Box = { 0.0703, 0.0605, 0.9297, 0.7832 } },
		Z7_Shuriken = { Card = "Shuriken", Panel = "Shuriken", Box = { 0.1934, 0.0605, 0.8066, 0.8496 } },
		Z7_ChatPorteBonheur = { Card = "Lucky Cat", Panel = "Lucky Cat", Box = { 0.2305, 0.0605, 0.7695, 0.8047 } },
		Z7_MasqueDOni = { Card = "Oni Mask", Panel = "Oni Mask", Box = { 0.1387, 0.0605, 0.8613, 0.8379 } },
		Z7_BonsaiCerisier = { Card = "Cherry\nBlossom\nBonsai", Panel = "Cherry Blossom\nBonsai", Box = { 0.0684, 0.0605, 0.9316, 0.8281 } },
		Z7_CarpeKoi = { Card = "Koi Carp", Panel = "Koi Carp", Box = { 0.1309, 0.0605, 0.8691, 0.8086 } },
		Z7_Katana = { Card = "Katana", Panel = "Katana", Box = { 0.0293, 0.2793, 0.9707, 0.6133 } },
		Z7_ArmureDeSamourai = { Card = "Samurai\nArmor", Panel = "Samurai Armor", Box = { 0.3086, 0.0605, 0.6914, 0.8496 } },
		Z7_TempleMiniature = { Card = "Miniature\nTemple", Panel = "Miniature Temple", Box = { 0.2402, 0.0605, 0.7617, 0.8711 } },
		Z7_DragonJaponais = { Card = "Eastern\nDragon", Panel = "Eastern Dragon", Box = { 0.0293, 0.0938, 0.9707, 0.8613 } },
		Z7_RenardANeufQueues = { Card = "Nine-Tailed\nFox", Panel = "Nine-Tailed Fox", Box = { 0.0742, 0.0605, 0.9258, 0.8398 } },
		Z8_Hamster = { Card = "Hamster", Panel = "Hamster", Box = { 0.0508, 0.0488, 0.9492, 0.9512 } },
		Z8_Lapin = { Card = "Bunny", Panel = "Bunny", Box = { 0.1797, 0.0488, 0.8203, 0.9512 } },
		Z8_Fennec = { Card = "Fennec Fox", Panel = "Fennec Fox", Box = { 0.0918, 0.0488, 0.9082, 0.9512 } },
		Z8_Chiot = { Card = "Puppy", Panel = "Puppy", Box = { 0.0586, 0.0488, 0.9414, 0.9512 } },
		Z8_Husky = { Card = "Husky", Panel = "Husky", Box = { 0.0723, 0.0488, 0.9277, 0.9512 } },
		Z8_PandaRoux = { Card = "Red Panda", Panel = "Red Panda", Box = { 0.0488, 0.2051, 0.9512, 0.7949 } },
		Z8_Paon = { Card = "Peacock", Panel = "Peacock", Box = { 0.1309, 0.0488, 0.8691, 0.9512 } },
		Z8_Cameleon = { Card = "Chameleon", Panel = "Chameleon", Box = { 0.0488, 0.1426, 0.9512, 0.8574 } },
		Z8_BebeTigreBlanc = { Card = "White\nTiger Cub", Panel = "White Tiger Cub", Box = { 0.0488, 0.0801, 0.9512, 0.9199 } },
		Z8_BebePanda = { Card = "Baby Panda", Panel = "Baby Panda", Box = { 0.0488, 0.0957, 0.9512, 0.9043 } },
		Z8_AxolotlDore = { Card = "Golden\nAxolotl", Panel = "Golden Axolotl", Box = { 0.0488, 0.1699, 0.9512, 0.8301 } },
		Z8_BebeLicorne = { Card = "Baby\nUnicorn", Panel = "Baby Unicorn", Box = { 0.1016, 0.0488, 0.8984, 0.9512 } },
		Z9_ChopeDHydromel = { Card = "Mead\nTankard", Panel = "Mead Tankard", Box = { 0.1113, 0.0488, 0.8887, 0.9512 } },
		Z9_CorneABoire = { Card = "Drinking\nHorn", Panel = "Drinking Horn", Box = { 0.0488, 0.209, 0.9512, 0.791 } },
		Z9_PierreRunique = { Card = "Rune Stone", Panel = "Rune Stone", Box = { 0.1074, 0.0488, 0.8926, 0.9512 } },
		Z9_BouclierRond = { Card = "Round\nShield", Panel = "Round Shield", Box = { 0.0664, 0.0488, 0.9336, 0.9512 } },
		Z9_CasqueViking = { Card = "Viking\nHelmet", Panel = "Viking Helmet", Box = { 0.0488, 0.0645, 0.9512, 0.9355 } },
		Z9_Hache = { Card = "Bearded\nAxe", Panel = "Bearded Axe", Box = { 0.0488, 0.127, 0.9512, 0.873 } },
		Z9_CorbeauDOdin = { Card = "Odin's\nRaven", Panel = "Odin's Raven", Box = { 0.0488, 0.1465, 0.9512, 0.8535 } },
		Z9_SerpentDeMer = { Card = "Sea Serpent", Panel = "Sea Serpent", Box = { 0.1875, 0.0488, 0.8125, 0.9512 } },
		Z9_Drakkar = { Card = "Longship", Panel = "Longship", Box = { 0.0488, 0.0996, 0.9512, 0.9004 } },
		Z9_LoupGeant = { Card = "Giant Wolf", Panel = "Giant Wolf", Box = { 0.0488, 0.1641, 0.9512, 0.8359 } },
		Z9_Valkyrie = { Card = "Valkyrie\nStatue", Panel = "Valkyrie Statue", Box = { 0.1543, 0.0488, 0.8457, 0.9512 } },
		Z9_MarteauDeThor = { Card = "Thor's\nHammer", Panel = "Thor's Hammer", Box = { 0.0918, 0.0488, 0.9082, 0.9512 } },
		Z10_Ankh = { Card = "Ankh", Panel = "Ankh", Box = { 0.1465, 0.0488, 0.8516, 0.9512 } },
		Z10_ScarabeeSacre = { Card = "Sacred\nScarab", Panel = "Sacred Scarab", Box = { 0.2324, 0.0488, 0.7656, 0.9512 } },
		Z10_OeilDHorus = { Card = "Eye of\nHorus", Panel = "Eye of Horus", Box = { 0.0488, 0.0957, 0.9512, 0.9043 } },
		Z10_ChatEgyptien = { Card = "Egyptian\nCat", Panel = "Egyptian Cat", Box = { 0.2949, 0.0488, 0.7051, 0.9512 } },
		Z10_Cobra = { Card = "Cobra", Panel = "Cobra", Box = { 0.2148, 0.0488, 0.7852, 0.9512 } },
		Z10_Chameau = { Card = "Camel", Panel = "Camel", Box = { 0.1699, 0.0488, 0.8301, 0.9512 } },
		Z10_SceptreDuPharaon = { Card = "Pharaoh's\nScepter", Panel = "Pharaoh's Scepter", Box = { 0.0625, 0.0488, 0.9375, 0.9512 } },
		Z10_Momie = { Card = "Mummy", Panel = "Mummy", Box = { 0.2285, 0.0488, 0.7715, 0.9512 } },
		Z10_Sarcophage = { Card = "Sarco-\nphagus", Panel = "Sarcophagus", Box = { 0.1074, 0.0488, 0.8926, 0.9512 } },
		Z10_Sphinx = { Card = "Sphinx", Panel = "Sphinx", Box = { 0.0488, 0.0703, 0.9512, 0.9297 } },
		Z10_PyramideDOr = { Card = "Golden\nPyramid", Panel = "Golden Pyramid", Box = { 0.0488, 0.082, 0.9512, 0.918 } },
		Z10_MasqueDeToutankhamon = { Card = "Mask of\nTutan-\nkhamun", Panel = "Mask of\nTutankhamun", Box = { 0.1035, 0.0488, 0.8965, 0.9512 } },
		Z11_Bouclier = { Card = "Knight's\nShield", Panel = "Knight's Shield", Box = { 0.1738, 0.0488, 0.8262, 0.9512 } },
		Z11_Epee = { Card = "Knight's\nSword", Panel = "Knight's Sword", Box = { 0.293, 0.0488, 0.707, 0.9512 } },
		Z11_Grimoire = { Card = "Spellbook", Panel = "Spellbook", Box = { 0.1055, 0.0488, 0.8945, 0.9512 } },
		Z11_Couronne = { Card = "Royal\nCrown", Panel = "Royal Crown", Box = { 0.0488, 0.1035, 0.9512, 0.8965 } },
		Z11_Armure = { Card = "Knight's\nArmor", Panel = "Knight's Armor", Box = { 0.1406, 0.0488, 0.8594, 0.9512 } },
		Z11_ChevalEnArmure = { Card = "Armored\nHorse", Panel = "Armored Horse", Box = { 0.05, 0.05, 0.95, 0.95 } },
		Z11_Graal = { Card = "Holy Grail", Panel = "Holy Grail", Box = { 0.1836, 0.0488, 0.8164, 0.9512 } },
		Z11_ChateauMiniature = { Card = "Miniature\nCastle", Panel = "Miniature Castle", Box = { 0.1426, 0.0488, 0.8574, 0.9512 } },
		Z11_Trone = { Card = "Royal\nThrone", Panel = "Royal Throne", Box = { 0.1973, 0.0488, 0.8027, 0.9512 } },
		Z11_Princesse = { Card = "Princess", Panel = "Princess", Box = { 0.05, 0.05, 0.95, 0.95 } },
		Z11_DragonDeGlace = { Card = "Ice Dragon", Panel = "Ice Dragon", Box = { 0.05, 0.05, 0.95, 0.95 } },
		Z11_DragonDeFeu = { Card = "Fire Dragon", Panel = "Fire Dragon", Box = { 0.0547, 0.0488, 0.9453, 0.9512 } },
		Z12_Corail = { Card = "Coral", Panel = "Coral", Box = { 0.1211, 0.0488, 0.8789, 0.9512 } },
		Z12_CoquillageAPerle = { Card = "Pearl Shell", Panel = "Pearl Shell", Box = { 0.084, 0.0488, 0.916, 0.9512 } },
		Z12_Meduse = { Card = "Jellyfish", Panel = "Jellyfish", Box = { 0.1191, 0.0488, 0.8809, 0.9512 } },
		Z12_Hippocampe = { Card = "Seahorse", Panel = "Seahorse", Box = { 0.2031, 0.0488, 0.7969, 0.9512 } },
		Z12_Tortue = { Card = "Sea Turtle", Panel = "Sea Turtle", Box = { 0.0488, 0.1973, 0.9512, 0.8027 } },
		Z12_Scaphandre = { Card = "Diving Suit", Panel = "Diving Suit", Box = { 0.2148, 0.0488, 0.7852, 0.9512 } },
		Z12_Requin = { Card = "Shark", Panel = "Shark", Box = { 0.0488, 0.1504, 0.9512, 0.8496 } },
		Z12_EpaveDeBateau = { Card = "Shipwreck", Panel = "Shipwreck", Box = { 0.0801, 0.0488, 0.9199, 0.9512 } },
		Z12_SousMarin = { Card = "Submarine", Panel = "Submarine", Box = { 0.0488, 0.0664, 0.9512, 0.9336 } },
		Z12_Sirene = { Card = "Mermaid", Panel = "Mermaid", Box = { 0.1738, 0.0488, 0.8262, 0.9512 } },
		Z12_TempleEnglouti = { Card = "Sunken\nTemple", Panel = "Sunken Temple", Box = { 0.0488, 0.0605, 0.9512, 0.9395 } },
		Z12_TridentDePoseidon = { Card = "Poseidon's\nTrident", Panel = "Poseidon's Trident", Box = { 0.2891, 0.0488, 0.7109, 0.9512 } },
	},
	Zones = {
		[1] = { 0.0703, 0.1357, 0.9297, 0.8643 },
		[2] = { 0.0996, 0.1387, 0.9004, 0.8604 },
		[3] = { 0.0801, 0.1104, 0.9199, 0.8896 },
		[4] = { 0.1045, 0.0947, 0.8936, 0.9053 },
		[5] = { 0.0703, 0.084, 0.9297, 0.9141 },
		[6] = { 0.0215, 0.0371, 0.9785, 0.9609 },
		[7] = { 0.0713, 0.1367, 0.9287, 0.8633 },
		[8] = { 0.0234, 0.0547, 0.9785, 0.9434 },
		[9] = { 0.0215, 0.0938, 0.9785, 0.9062 },
		[10] = { 0.0215, 0.0684, 0.9766, 0.9297 },
		[11] = { 0.0508, 0.0215, 0.9473, 0.9785 },
		[12] = { 0.0215, 0.0332, 0.9785, 0.9648 },
	},
	Prizes = {
		TOOL_Wrench = { 0.0898, 0.0605, 0.9102, 0.9395 },
		TOOL_Sledgehammer = { 0.0664, 0.0605, 0.9336, 0.9395 },
		Trail_Turbo = { 0.0352, 0.0527, 0.9746, 0.9297 },
		Trail_Hyperespace = { 0.0234, 0.0703, 0.9766, 0.9434 },
		WHEEL_Cash = { 0, 0.0739, 0.9943, 0.9205 },
	},
}
local TOTAL = 145
local MOCK = {
	[1] = { nom = "MINI MART", total = 12, prix = "Wrench", icone = "TOOL_Wrench", trouves = 2, choisi = 1, compte = "2/12", claim = 0, mutations = "Shiny · Gold", debloques = 2, objets = {
		{ "Z1_ChocolatDeDubai", "Common", "$3/s" },
		{ "Z1_BoissonSigma", "Common", "$3.3/s" },
		{ "Z1_Canette67", "Common", "$3.6/s" },
		{ "Z1_BananeScotchee", "Common", "$3.9/s" },
		{ "Z1_ChipsMystere", "Common", "$4.3/s" },
		{ "Z1_PouletALunettes", "Common", "$4.8/s" },
		{ "Z1_GlaceArcEnCiel", "Common", "$5.3/s" },
		{ "Z1_SachetSurprise", "Common", "$5.8/s" },
		{ "Z1_PastequeMewing", "Common", "$6.4/s" },
		{ "Z2_OursGelifieGeant", "Uncommon", "$30/s" },
		{ "Z2_MachineABonbons", "Uncommon", "$33/s" },
		{ "Z2_BusEnGelatine", "Uncommon", "$36.3/s" },
	} },
	[10] = { nom = "ANCIENT EGYPT", total = 11, prix = "$150Qi", icone = "WHEEL_Cash", trouves = 11, choisi = 11, compte = "11/11", claim = 1, mutations = "", debloques = 116, objets = {
		{ "Z10_Ankh", "Epic", "$15.6T/s" },
		{ "Z10_ScarabeeSacre", "Epic", "$17.1T/s" },
		{ "Z10_OeilDHorus", "Epic", "$18.9T/s" },
		{ "Z10_ChatEgyptien", "Epic", "$20.7T/s" },
		{ "Z10_Cobra", "Legendary", "$390T/s" },
		{ "Z10_Chameau", "Legendary", "$429T/s" },
		{ "Z10_SceptreDuPharaon", "Legendary", "$472T/s" },
		{ "Z10_Momie", "Legendary", "$519T/s" },
		{ "Z10_Sarcophage", "Mythic", "$9.7Qa/s" },
		{ "Z10_Sphinx", "Mythic", "$10.7Qa/s" },
		{ "Z10_PyramideDOr", "Mythic", "$11.8Qa/s" },
		{ "Z10_MasqueDeToutankhamon", "Secret", "$244Qa/s" },
	} },
}

local function find(from, path)
	for segment in string.gmatch(path, "[^%.]+") do
		from = from:FindFirstChild(segment, true)
	end
	return from
end
-- Range les textes et l'objet selon la disposition `key` posée en attributs.
local function arrange(frame, key)
	for _, d in frame:GetDescendants() do
		local position = d:GetAttribute(key .. "Pos")
		if position then
			d.Position = position
			d.Size = d:GetAttribute(key .. "Size")
		end
	end
end
-- Montre `texture` à la taille de la boîte : `box` = partie dessinée de l'image, `ratio` = largeur / hauteur de la boîte.
local function fit(image, texture, box, ratio)
	local s = math.min(ratio / (box[3] - box[1]), 1 / (box[4] - box[2]))
	image.Image = texture
	image.Size = UDim2.fromScale(s / ratio, s)
	image.Position = UDim2.fromScale(0.5 - (box[1] + box[3]) / 2 * s / ratio, 0.5 - (box[2] + box[4]) / 2 * s)
end
local function write(label, text)
	label.Text = text
	local shadow = label.Parent:FindFirstChild("F2R_Shadow_" .. label.Name)
	if shadow then
		shadow.Text = text
	end
end
local function lines(text)
	return select(2, string.gsub(text, "\n", "")) + 1
end
local function texture(name)
	local found = ReplicatedStorage.Assets:FindFirstChild(name, true)
	if not (found and found:IsA("Decal")) then
		warn(`[Index v20] aperçu : Decal {name} introuvable dans Assets`)
		return ""
	end
	return found.Texture
end

local function preview(zone)
	local m = MOCK[zone]
	assert(m, "APERCU : ZONE = 1 ou 10.")
	local section = find(screen, "List.ZoneSection"):Clone()
	section.Name = "Zone_" .. zone
	local header = find(section, "ZoneHeader")
	arrange(header, "Z" .. zone)
	find(header, "Backdrop").Image = screen:GetAttribute("Zone_" .. zone)
	write(find(header, "ZoneName"), (string.gsub(m.nom, " ", "\n")))
	write(find(header, "ZoneCount"), m.compte)
	for _, path in { "ShadowBox.IconShadow", "ZoneIcon.Icon" } do
		fit(find(header, path), texture("UI_Icon_Zone" .. zone), VISUAL.Zones[zone], 1)
	end
	local cards = find(section, "Cards")
	local template = cards:FindFirstChild("Template")
	template.Parent = nil
	for rank, item in m.objets do
		local card = template:Clone()
		local visual = VISUAL.Items[item[1]]
		local found = rank <= m.trouves
		local name = if found then visual.Card else "???"
		local key = "L" .. lines(name)
		card.Name = "Card_" .. rank
		card.LayoutOrder = rank
		arrange(card, key)
		find(card, "Backdrop").Image = screen:GetAttribute("Card_" .. item[2])
		find(card, "Selected").Visible = rank == m.choisi
		write(find(card, "ItemName"), name)
		write(find(card, "Rarity"), item[2])
		find(card, "Rarity").TextColor3 = screen:GetAttribute("Text_" .. item[2])
		for _, path in { "ShadowBox.IconShadow", "IconBox.Icon", "IconBox.Silhouette" } do
			fit(find(card, path), texture("ICON_" .. item[1]), visual.Box, find(card, "IconBox"):GetAttribute(key .. "R"))
		end
		find(card, "Icon").Visible = found
		find(card, "Silhouette").Visible = not found
		card.Visible = true
		card.Parent = cards
	end
	section.Visible = true
	section.Parent = find(screen, "List")
	local thumb = find(screen, "ScrollTrack.ScrollThumb")
	thumb.Size = UDim2.fromScale(1, 0.12544)
	thumb.Position = UDim2.fromScale(0, (1 - 0.12544) * (zone - 1) / 11)
	local item = m.objets[m.choisi]
	local visual = VISUAL.Items[item[1]]
	local panel = find(screen, "ItemPanel")
	local key = `L{math.min(2, lines(visual.Panel))}{if m.mutations ~= "" then "M" else ""}`
	arrange(panel, key)
	find(panel, "Backdrop").Image = screen:GetAttribute("Item_" .. item[2])
	write(find(panel, "ItemName"), visual.Panel)
	write(find(panel, "EarnsValue"), item[3])
	write(find(panel, "DetailMutations"), m.mutations)
	for _, path in { "ShadowBox.IconShadow", "BigIcon.Icon" } do
		fit(find(panel, path), texture("ICON_" .. item[1]), visual.Box, find(panel, "BigIcon"):GetAttribute(key .. "R"))
	end
	local prize = find(screen, "ZonePanel")
	find(prize, "Backdrop").Image = screen:GetAttribute("Prize_" .. zone)
	write(find(prize, "ZonePrizeLabel"), `ZONE {zone} PRIZE`)
	write(find(prize, "ZonePrizeName"), m.prix)
	for _, path in { "ShadowBox.IconShadow", "PrizeIcon.Icon" } do
		fit(find(prize, path), texture("ICON_" .. m.icone), VISUAL.Prizes[m.icone], find(prize, "PrizeIcon"):GetAttribute("R"))
	end
	if m.claim > 0 then
		local label = find(prize, "ClaimButton.Label")
		write(label, "CLAIM")
		for _, each in { label, label.Parent:FindFirstChild("F2R_Shadow_Label") } do
			each.Position = UDim2.new(0, 0, each.Position.Y.Scale, 0)
			each.Size = UDim2.new(1, 0, each.Size.Y.Scale, 0)
		end
		find(prize, "Dim").Visible = false
		find(prize, "PrizeLock").Visible = false
	end
	find(screen, "UnlockedBar").Visible = m.claim == 0
	find(screen, "ClaimAllButton").Visible = m.claim > 0
	write(find(screen, "UnlockedBar.Counter"), `{m.debloques} / {TOTAL}`)
	find(screen, "UnlockedBar.Fill").Size = UDim2.fromScale(math.max(0.04545, m.debloques / TOTAL), 1)
	write(find(screen, "ClaimAllButton.Label"), `CLAIM ALL ({m.claim})`)
end

if MODE == "APERCU" then
	preview(ZONE)
	screen.Name = "_PHONE_CLAUDE"
	screen.Enabled = true
	screen.DisplayOrder = 1000
end

local target = screen.Name
local old = StarterGui:FindFirstChild(target)
assert(old == nil or mine(target), `Index v20 : {target} existe et vient d'ailleurs, rien n'est changé.`)
if DRY_RUN then
	screen:Destroy()
	print(`[Index v20] DRY_RUN {MODE} : contrat bon, rien n'est écrit. Passer DRY_RUN à false pour écrire {target}.`)
	return
end
assert(#missing == 0 or MODE == "APERCU", "Index v20 : il manque des images, rien n'est écrit.")
if old then
	old:Destroy()
end
screen.Parent = StarterGui
if MODE == "POSE" then
	History:SetWaypoint("UI Index v20 POSE")
end
print(`[Index v20] {target} écrit. {if MODE == "POSE" then "Les anciens Index ne sont pas touchés." else "À retirer après la capture : MODE = FIN_APERCU."}`)

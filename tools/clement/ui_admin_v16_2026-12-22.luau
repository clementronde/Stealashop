--!nonstrict
-- ui_admin_v16_2026-12-22.luau : GÉNÉRÉ (maquette admin v16, agent UI), ne pas modifier à la main.
-- Pose DEUX écrans éteints dans StarterGui : UI_Admin_V16 (PC) et UI_Admin_V16_Phone (téléphone), noms du contrat 2.2.
-- Ne touche à AUCUN autre écran (l'admin en service reste tel quel). Aucun script laissé dans l'UI.
-- Lancer en Edit, dans le LAB ou le DEV, jamais le TEST ni la PROD. DRY_RUN = true : rien n'est écrit.
-- Rejouable : sauvegarde les anciens écrans V16 dans ServerStorage/MapBackups/2026-12-22_UI_Admin_V16, les recrée.
-- KEEP_SAMPLES = true : garde des entrées d'exemple (pour une capture) ; false : listes vides avec un Template caché (pour le code).
-- PAGE : page affichée au départ (« AdminAbuseSection », « GiveSection », « StatsSection », …).
local DRY_RUN = true
local KEEP_SAMPLES = false
local PAGE = "AdminAbuseSection"

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local BACKUP = "2026-12-22_UI_Admin_V16"

local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InsertService = game:GetService("InsertService")

assert(RunService:IsEdit(), "À lancer en Edit, pas en Play.")
assert(game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID, `place {game.PlaceId} refusée (DEV ou LAB seulement)`)

-- ID d'IMAGE (chargent dans un ImageLabel), puis ID de Decal (leur Texture est lue au lancement), puis images à publier
-- (remplies par publier_admin_v16.ps1 dans la copie _pret).
local IMG = {
	["9beff004"] = "rbxassetid://99920440823806",
	["8a4b0198"] = "rbxassetid://76202664011512",
	["1cdc016f"] = "rbxassetid://109112540374717",
	["214bdeef"] = "rbxassetid://113386846132929",
}
local DECALS = {
	["677fb272"] = "110874833282975",
	["42d764a9"] = "139590649159042",
	["UI_Icon_Chevron"] = "82564545120532",
	["UI_Icon_Zone2"] = "111586549044400",
	["UI_Icon_Zone3"] = "82912408722633",
	["UI_Icon_Zone4"] = "98702016259857",
	["UI_Icon_Zone5"] = "122045498556572",
	["UI_Icon_Zone6"] = "92081514275927",
	["UI_Icon_Zone7"] = "131996343518169",
}
local PUBLISHED = {
	["UI_Admin_Announce"] = "",
	["UI_Admin_CashBoost"] = "",
	["UI_Admin_Cloverfall"] = "",
	["UI_Admin_Disco"] = "",
	["UI_Admin_Dots"] = "",
	["UI_Admin_Events"] = "",
	["UI_Admin_Feedback"] = "",
	["UI_Admin_Give"] = "",
	["UI_Admin_ItemRain"] = "",
	["UI_Admin_Log"] = "",
	["UI_Admin_LuckBoost"] = "",
	["UI_Admin_MeteorShower"] = "",
	["UI_Admin_Money"] = "",
	["UI_Admin_MoneyRain"] = "",
	["UI_Admin_Player"] = "",
	["UI_Admin_Polls"] = "",
	["UI_Admin_Reset"] = "",
	["UI_Admin_SaleNight"] = "",
	["UI_Admin_SpeedBoost"] = "",
	["UI_Admin_SpeedStorm"] = "",
	["UI_Admin_Stripes_42"] = "",
	["UI_Admin_Stripes_58"] = "",
	["UI_Admin_Teleport"] = "",
	["UI_Admin_Titles"] = "",
	["UI_Admin_Truck"] = "",
	["UI_Admin_Van"] = "",
	["UI_Admin_WeakGlass"] = "",
}
for key, id in PUBLISHED do
	if id ~= "" then
		DECALS[key] = id
	end
end

local missing: { [string]: boolean } = {}
local icons = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Icons")

local function image(key: string): string
	if key == "" then
		return ""
	end
	if IMG[key] then
		return IMG[key]
	end
	local item = string.match(key, "^item:(.+)$")
	if item then
		local found = icons and icons:FindFirstChild(item, true)
		return if found and found:IsA("Decal") then found.Texture else ""
	end
	local decal = DECALS[key]
	if decal and not DRY_RUN then
		local ok, model = pcall(InsertService.LoadAsset, InsertService, tonumber(decal))
		if ok then
			local found = model:FindFirstChildWhichIsA("Decal", true)
			if found then
				IMG[key] = found.Texture
			end
			model:Destroy()
		end
		if IMG[key] then
			return IMG[key]
		end
	end
	if not decal then
		missing[key] = true
	end
	return ""
end

local function color(hex: string): Color3
	return Color3.fromHex(hex)
end

local function corner(parent: Instance, scale: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(scale, 0)
	c.Parent = parent
end

local function stroke(parent: Instance, col: string, thick: number, mode: Enum.ApplyStrokeMode): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color(col)
	s.ApplyStrokeMode = mode
	pcall(function()
		(s :: any).StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	end)
	s.Thickness = thick
	s.Parent = parent
	return s
end

local count = 0

local function build(s, parent: Instance, inList: boolean)
	local node = Instance.new(s.c)
	count += 1
	node.Name = s.n
	node.Position = UDim2.fromScale(s.x, s.y)
	node.Size = UDim2.fromScale(s.w, s.h)
	node.ZIndex = s.z
	node.BorderSizePixel = 0
	if s.vis == false then
		node.Visible = false
	end
	node.BackgroundTransparency = 1
	if s.bg then
		node.BackgroundTransparency = s.t or 0
		node.BackgroundColor3 = if s.bg2 then Color3.new(1, 1, 1) else color(s.bg)
		if s.bg2 then
			local g = Instance.new("UIGradient")
			g.Rotation = 90
			g.Color = ColorSequence.new(color(s.bg), color(s.bg2))
			g.Parent = node
		end
	end
	if s.r and s.r > 0 then
		corner(node, s.r)
	end
	if s.st then
		local u = stroke(node, s.st[1], s.st[2], Enum.ApplyStrokeMode.Border)
		u.Transparency = s.sta or 0
		if s.fade then
			local g = Instance.new("UIGradient")
			g.Rotation = 90
			g.Transparency = NumberSequence.new(s.fade[1], s.fade[2])
			g.Parent = u
		end
	end
	if s.c == "ImageLabel" then
		node.Image = image(s.img or "")
		node.ImageTransparency = s.it or 0
		node.Rotation = s.rot or 0
		if s.tile then
			node.ScaleType = Enum.ScaleType.Tile
			node.TileSize = UDim2.fromScale(s.tile[1], s.tile[2])
		elseif s.fit then
			node.ScaleType = Enum.ScaleType.Fit
		end
		if s.img and s.img ~= "" then
			node:SetAttribute("IconFile", s.img)
		end
	elseif s.c == "TextLabel" then
		node.Text = s.txt or ""
		node.TextColor3 = color(s.col or "#ffffff")
		node.Font = if s.font == "L" then Enum.Font.LuckiestGuy else Enum.Font.GothamBlack
		node.TextScaled = true
		node.TextWrapped = true
		node.TextXAlignment = if s.ax == "c" then Enum.TextXAlignment.Center elseif s.ax == "r" then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = math.clamp(math.ceil((s.size or 16) * 1.6), 8, 100)
		limit.Parent = node
		if s.ol then
			stroke(node, "#000000", 0.085, Enum.ApplyStrokeMode.Contextual)
		end
	elseif s.c == "TextButton" then
		node.Text = ""
		node.AutoButtonColor = false
	elseif s.c == "TextBox" then
		node.Text = ""
		node.PlaceholderText = s.ph or ""
		node.PlaceholderColor3 = color("#8e95ad")
		node.TextColor3 = Color3.new(1, 1, 1)
		node.Font = Enum.Font.GothamBlack
		node.ClearTextOnFocus = false
		node.TextScaled = true
		node.TextWrapped = true
		node.TextXAlignment = Enum.TextXAlignment.Left
		if s.tall then
			node.TextYAlignment = Enum.TextYAlignment.Top
			node.MultiLine = true
		end
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = math.clamp(math.ceil((s.size or 16) * 1.3), 8, 100)
		limit.Parent = node
		if s.pad then
			local inner = Instance.new("UIPadding")
			inner.PaddingLeft = UDim.new(s.pad[1], 0)
			inner.PaddingRight = UDim.new(s.pad[1], 0)
			inner.PaddingTop = UDim.new(s.pad[2], 0)
			inner.PaddingBottom = UDim.new(s.pad[2], 0)
			inner.Parent = node
		end
	elseif s.c == "ScrollingFrame" then
		node.ScrollBarThickness = 4
		node.CanvasSize = UDim2.new()
		node.AutomaticCanvasSize = Enum.AutomaticSize.Y
		node.ScrollingDirection = Enum.ScrollingDirection.Y
	end
	if s.page then
		node:SetAttribute("Page", s.page)
	end
	if s.order then
		node.LayoutOrder = s.order
	end
	if s.grid then
		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.fromScale(s.grid[1], s.grid[2])
		grid.CellPadding = UDim2.fromScale(s.grid[3], s.grid[4])
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = node
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(s.grid[5], 0)
		pad.PaddingTop = UDim.new(s.grid[6], 0)
		pad.Parent = node
	end
	node.Parent = parent
	for _, child in s.k or {} do
		build(child, node, s.template ~= nil)
	end
	if s.template then
		local first = node:FindFirstChild(s.template)
		if first then
			local template = first:Clone()
			template.Name = "Template"
			template.Visible = false
			template.LayoutOrder = 0
			for _, name in s.need or {} do
				local child = template:FindFirstChild(name)
				if not child then
					child = Instance.new(if string.sub(name, -6) == "Button" then "TextButton" elseif name == "Selected" then "Frame" else "TextLabel")
					child.Name = name
					child.BackgroundTransparency = 1
					child.Size = UDim2.fromScale(1, if name == "Selected" then 1 else 0.3)
					child.Position = UDim2.fromScale(0, if name == "Selected" then 0 else 0.68)
					child.ZIndex = 5000
					if name == "Selected" then
						corner(child, 0.12)
						stroke(child, "#ffffff", 0.05, Enum.ApplyStrokeMode.Border)
					elseif child:IsA("TextLabel") then
						child.Text = ""
						child.TextScaled = true
						child.Font = Enum.Font.GothamBlack
						child.TextColor3 = Color3.new(1, 1, 1)
					elseif child:IsA("TextButton") then
						child.Text = ""
					end
					child.Parent = template
				end
				if name == "Selected" then
					child.Visible = false
				end
			end
			template.Parent = node
		end
		if not KEEP_SAMPLES then
			for _, child in node:GetChildren() do
				if string.sub(child.Name, 1, 7) == "Sample_" then
					child:Destroy()
				end
			end
		end
	end
	return node
end

local SPEC_PC = {n="Root",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Body",c="Frame",x=-0.00314,y=0.00539,w=1.00627,h=1,z=1,k={
{n="AdminAbuseSection",c="Frame",x=0,y=0,w=1,h=1,z=1,vis=true,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=1,r=0.0175,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00546,y=0.07547,w=0.98909,h=0.91914,z=2,r=0.0132,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00546,y=0.08356,w=0.98909,h=0.91105,z=3,img="UI_Admin_Dots",it=0.965,tile={0.015,0.0281}},
{n="Rim",c="Frame",x=0.00748,y=0.07763,w=0.98504,h=0.91348,z=4,t=1,r=0.0094,st={"#545b7a",0.0024},sta=0},
{n="Fill_3",c="Frame",x=0.01403,y=0.09973,w=0.1668,h=0.87871,z=27,r=0.0467,t=0,bg="#1a1d2c"},
{n="Fill_4",c="Frame",x=0.81099,y=0.09838,w=0.17615,h=0.88005,z=201,r=0.0487,t=0,bg="#07080c"},
{n="Fill_5",c="Frame",x=0.81372,y=0.1031,w=0.17069,h=0.87062,z=202,r=0.0365,t=0,bg="#232738",bg2="#1c2030"},
{n="Label",c="TextLabel",x=0.8574,y=0.12466,w=0.08332,h=0.031,z=203,txt="Live now",size=23,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label",c="TextLabel",x=0.19564,y=0.11422,w=0.07759,h=0.03841,z=47,txt="Events",size=28.5,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_2",c="TextLabel",x=0.19564,y=0.16947,w=0.37958,h=0.02224,z=48,txt="Pick events, then press Start. You can run several at once.",size=16.5,col="#c9d0e2",font="M",ax="l",ol=false},
{n="SelectAllButton",c="TextButton",x=0.60951,y=0.11051,w=0.09587,h=0.04987,z=49,k={
{n="Fill",c="Frame",x=-0.01626,y=-0.05405,w=1.03252,h=1.10811,z=49,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=50,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=51,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.02114,y=0.07027,w=0.95772,h=0.80541,z=52,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.19136,y=0.25676,w=0.61728,h=0.43243,z=53,txt="Select all",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="ClearButton",c="TextButton",x=0.7272,y=0.11051,w=0.05612,h=0.04987,z=54,k={
{n="Fill",c="Frame",x=-0.02778,y=-0.05405,w=1.05556,h=1.10811,z=54,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=55,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=56,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.03611,y=0.07027,w=0.92778,h=0.80541,z=57,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.1842,y=0.25676,w=0.6316,h=0.43243,z=58,txt="Clear",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="EventList",c="ScrollingFrame",x=0.19252,y=0.20755,w=0.61029,h=0.36658,z=59,grid={0.23499,0.28676,0.01405,0.04412,0.00766,0.02206},template="Sample_Cloverfall",need={"EntryName","StateLabel","ActionLabel","Selected"},k={
{n="Sample_Cloverfall",c="TextButton",x=0.00766,y=0.02206,w=0.23499,h=0.28676,z=59,order=1,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02564,w=1.02174,h=1.05128,z=59,r=0.1098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=60,r=0.0897,t=0,bg="#1e6b2e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=61,r=0.0955,t=0,bg="#63de7d",bg2="#36c153"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=62,img="214bdeef",it=0.949,tile={0.0761,0.1909},r=0.0955},
{n="Rim",c="Frame",x=0.02178,y=0.05138,w=0.95643,h=0.83723,z=63,t=1,r=0.0489,st={"#ffffff",0.043},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.07364,y=0.12385,w=0.29348,h=0.69231,z=64,img="UI_Admin_Cloverfall",fit=true},
{n="EntryName",c="TextLabel",x=0.39871,y=0.36103,w=0.45258,h=0.21795,z=65,txt="Cloverfall",size=17,col="#ffffff",font="M",ax="c",ol=true},
{n="Selected",c="Frame",x=0.02989,y=0.05128,w=0.94837,h=0.83974,z=66,k={
{n="Ring",c="Frame",x=0,y=0.0229,w=0.9914,h=0.9771,z=66,t=1,r=0.0312,st={"#ffffff",0.0469},sta=0},
{n="Check",c="ImageLabel",x=0.851,y=0,w=0.149,h=0.36519,z=67,img="1cdc016f",fit=true}}}}},
{n="Sample_MoneyRain",c="TextButton",x=0.2567,y=0.02206,w=0.23499,h=0.28676,z=68,order=2,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02564,w=1.02174,h=1.05128,z=68,r=0.1098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=69,r=0.0897,t=0,bg="#0c6251"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=70,r=0.0955,t=0,bg="#45cfb5",bg2="#15b092"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=71,img="214bdeef",it=0.949,tile={0.0761,0.1909},r=0.0955},
{n="Rim",c="Frame",x=0.02178,y=0.05138,w=0.95643,h=0.83723,z=72,t=1,r=0.0489,st={"#ffffff",0.043},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.07092,y=0.12385,w=0.29348,h=0.69231,z=73,img="UI_Admin_MoneyRain",fit=true},
{n="EntryName",c="TextLabel",x=0.39368,y=0.36103,w=0.54959,h=0.21795,z=74,txt="Money Rain",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_SpeedStorm",c="TextButton",x=0.50575,y=0.02206,w=0.23499,h=0.28676,z=75,order=3,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02564,w=1.02174,h=1.05128,z=75,r=0.1098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=76,r=0.0897,t=0,bg="#805a00"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=77,r=0.0955,t=0,bg="#ffc333",bg2="#e6a200"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=78,img="214bdeef",it=0.949,tile={0.0761,0.1909},r=0.0955},
{n="Rim",c="Frame",x=0.02178,y=0.05138,w=0.95643,h=0.83723,z=79,t=1,r=0.0489,st={"#ffffff",0.043},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.04918,y=0.12385,w=0.29348,h=0.69231,z=80,img="UI_Admin_SpeedStorm",fit=true},
{n="EntryName",c="TextLabel",x=0.37086,y=0.36103,w=0.59524,h=0.21795,z=81,txt="Speed Storm",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Disco",c="TextButton",x=0.75479,y=0.02206,w=0.23499,h=0.28676,z=82,order=4,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02564,w=1.02174,h=1.05128,z=82,r=0.1098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=83,r=0.0897,t=0,bg="#74256b"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=84,r=0.0955,t=0,bg="#ed6ede",bg2="#d143c1"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=85,img="214bdeef",it=0.949,tile={0.0761,0.1909},r=0.0955},
{n="Rim",c="Frame",x=0.02178,y=0.05138,w=0.95643,h=0.83723,z=86,t=1,r=0.0489,st={"#ffffff",0.043},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.20408,y=0.12385,w=0.29348,h=0.69231,z=87,img="UI_Admin_Disco",fit=true},
{n="EntryName",c="TextLabel",x=0.53349,y=0.36103,w=0.26997,h=0.21795,z=88,txt="Disco",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_MeteorShower",c="TextButton",x=0.00766,y=0.35294,w=0.23499,h=0.28676,z=89,order=5,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02564,w=1.02174,h=1.05128,z=89,r=0.1098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=90,r=0.0897,t=0,bg="#803a13"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=91,r=0.0955,t=0,bg="#ff9051",bg2="#e66822"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=92,img="214bdeef",it=0.949,tile={0.0761,0.1909},r=0.0955},
{n="Rim",c="Frame",x=0.02178,y=0.05138,w=0.95643,h=0.83723,z=93,t=1,r=0.0489,st={"#ffffff",0.043},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.11712,y=0.12385,w=0.29348,h=0.69231,z=94,img="UI_Admin_MeteorShower",fit=true},
{n="EntryName",c="TextLabel",x=0.44436,y=0.2466,w=0.36128,h=0.44679,z=95,txt="Meteor Shower",size=17,col="#ffffff",font="M",ax="c",ol=true},
{n="Selected",c="Frame",x=0.02989,y=0.05128,w=0.94837,h=0.83974,z=97,k={
{n="Ring",c="Frame",x=0,y=0.0229,w=0.9914,h=0.9771,z=97,t=1,r=0.0312,st={"#ffffff",0.0469},sta=0},
{n="Check",c="ImageLabel",x=0.851,y=0,w=0.149,h=0.36519,z=98,img="1cdc016f",fit=true}}}}},
{n="Sample_ItemRain",c="TextButton",x=0.2567,y=0.35294,w=0.23499,h=0.28676,z=99,order=6,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02564,w=1.02174,h=1.05128,z=99,r=0.1098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=100,r=0.0897,t=0,bg="#4a3280"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=101,r=0.0955,t=0,bg="#aa82ff",bg2="#8659e6"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=102,img="214bdeef",it=0.949,tile={0.0761,0.1909},r=0.0955},
{n="Rim",c="Frame",x=0.02178,y=0.05138,w=0.95643,h=0.83723,z=103,t=1,r=0.0489,st={"#ffffff",0.043},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.11712,y=0.12385,w=0.29348,h=0.69231,z=104,img="UI_Admin_ItemRain",fit=true},
{n="EntryName",c="TextLabel",x=0.44219,y=0.36103,w=0.45258,h=0.21795,z=105,txt="Item Rain",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Truck",c="TextButton",x=0.50575,y=0.35294,w=0.23499,h=0.28676,z=106,order=7,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02564,w=1.02174,h=1.05128,z=106,r=0.1098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=107,r=0.0897,t=0,bg="#1a4680"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=108,r=0.0955,t=0,bg="#5da3ff",bg2="#307ee6"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=109,img="214bdeef",it=0.949,tile={0.0761,0.1909},r=0.0955},
{n="Rim",c="Frame",x=0.02178,y=0.05138,w=0.95643,h=0.83723,z=110,t=1,r=0.0489,st={"#ffffff",0.043},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.19864,y=0.12385,w=0.29348,h=0.69231,z=111,img="UI_Admin_Truck",fit=true},
{n="EntryName",c="TextLabel",x=0.52779,y=0.36103,w=0.28139,h=0.21795,z=112,txt="Truck",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Van",c="TextButton",x=0.75479,y=0.35294,w=0.23499,h=0.28676,z=113,order=8,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02564,w=1.02174,h=1.05128,z=113,r=0.1098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=114,r=0.0897,t=0,bg="#414862"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=115,r=0.0955,t=0,bg="#9ba7d0",bg2="#7582b0"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=116,img="214bdeef",it=0.949,tile={0.0761,0.1909},r=0.0955},
{n="Rim",c="Frame",x=0.02178,y=0.05138,w=0.95643,h=0.83723,z=117,t=1,r=0.0489,st={"#ffffff",0.043},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.23804,y=0.12385,w=0.29348,h=0.69231,z=118,img="UI_Admin_Van",fit=true},
{n="EntryName",c="TextLabel",x=0.56916,y=0.36103,w=0.19864,h=0.21795,z=119,txt="Van",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_LuckBoost",c="TextButton",x=0.00766,y=0.68382,w=0.23499,h=0.28676,z=120,order=9,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02564,w=1.02174,h=1.05128,z=120,r=0.1098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=121,r=0.0897,t=0,bg="#3c6618"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=122,r=0.0955,t=0,bg="#94d65a",bg2="#6db82c"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=123,img="214bdeef",it=0.949,tile={0.0761,0.1909},r=0.0955},
{n="Rim",c="Frame",x=0.02178,y=0.05138,w=0.95643,h=0.83723,z=124,t=1,r=0.0489,st={"#ffffff",0.043},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.08179,y=0.12385,w=0.29348,h=0.69231,z=125,img="UI_Admin_LuckBoost",fit=true},
{n="EntryName",c="TextLabel",x=0.4051,y=0.36103,w=0.52677,h=0.21795,z=126,txt="Luck Boost",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_CashBoost",c="TextButton",x=0.2567,y=0.68382,w=0.23499,h=0.28676,z=127,order=10,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02564,w=1.02174,h=1.05128,z=127,r=0.1098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=128,r=0.0897,t=0,bg="#76580b"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=129,r=0.0955,t=0,bg="#f1c045",bg2="#d59e14"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=130,img="214bdeef",it=0.949,tile={0.0761,0.1909},r=0.0955},
{n="Rim",c="Frame",x=0.02178,y=0.05138,w=0.95643,h=0.83723,z=131,t=1,r=0.0489,st={"#ffffff",0.043},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.08179,y=0.12385,w=0.29348,h=0.69231,z=132,img="UI_Admin_CashBoost",fit=true},
{n="EntryName",c="TextLabel",x=0.4051,y=0.36103,w=0.52677,h=0.21795,z=133,txt="Cash Boost",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_SpeedBoost",c="TextButton",x=0.50575,y=0.68382,w=0.23499,h=0.28676,z=134,order=11,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02564,w=1.02174,h=1.05128,z=134,r=0.1098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=135,r=0.0897,t=0,bg="#13597a"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=136,r=0.0955,t=0,bg="#51c1f7",bg2="#22a0dc"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=137,img="214bdeef",it=0.949,tile={0.0761,0.1909},r=0.0955},
{n="Rim",c="Frame",x=0.02178,y=0.05138,w=0.95643,h=0.83723,z=138,t=1,r=0.0489,st={"#ffffff",0.043},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.05462,y=0.12385,w=0.29348,h=0.69231,z=139,img="UI_Admin_SpeedBoost",fit=true},
{n="EntryName",c="TextLabel",x=0.37656,y=0.36103,w=0.58383,h=0.21795,z=140,txt="Speed Boost",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_WeakGlass",c="TextButton",x=0.75479,y=0.68382,w=0.23499,h=0.28676,z=141,order=12,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02564,w=1.02174,h=1.05128,z=141,r=0.1098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=142,r=0.0897,t=0,bg="#0c636f"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=143,r=0.0955,t=0,bg="#47d1e5",bg2="#16b2c8"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=144,img="214bdeef",it=0.949,tile={0.0761,0.1909},r=0.0955},
{n="Rim",c="Frame",x=0.02178,y=0.05138,w=0.95643,h=0.83723,z=145,t=1,r=0.0489,st={"#ffffff",0.043},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.07092,y=0.12385,w=0.29348,h=0.69231,z=146,img="UI_Admin_WeakGlass",fit=true},
{n="EntryName",c="TextLabel",x=0.39368,y=0.36103,w=0.54959,h=0.21795,z=147,txt="Weak Glass",size=17,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="AbuseStatus",c="TextLabel",x=0.19564,y=0.5876,w=0.3538,h=0.02156,z=148,txt="Selected: Cloverfall (x2 Luck), Meteor Shower (x1.5 Luck)",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Fill",c="Frame",x=0.19719,y=0.62803,w=0.60327,h=0.00337,z=149,r=0.4,t=0,bg="#343a54"},
{n="Label_4",c="TextLabel",x=0.19564,y=0.66105,w=0.09641,h=0.02291,z=150,txt="Duration (min)",size=17,col="#ffffff",font="M",ax="l",ol=true},
{n="MinutesBox",c="TextBox",x=0.19719,y=0.69811,w=0.16212,h=0.06199,z=551,ph="Empty = default",size=16,pad={0.0673,0.2826},tall=false},
{n="Label_5",c="TextLabel",x=0.38581,y=0.66105,w=0.05222,h=0.02291,z=154,txt="Send to",size=17,col="#ffffff",font="M",ax="l",ol=true},
{n="ScopeThisButton",c="TextButton",x=0.38737,y=0.69811,w=0.08885,h=0.06199,z=155,k={
{n="Fill",c="Frame",x=-0.01754,y=-0.04348,w=1.03509,h=1.08696,z=155,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=156,r=0.1522,t=0,bg="#184680"},
{n="Fill_3",c="Frame",x=0,y=0.03261,w=1,h=0.96739,z=157,r=0.1573,t=0,bg="#59a2ff",bg2="#2a7de6"},
{n="Pattern",c="ImageLabel",x=0,y=0.03261,w=1,h=0.96739,z=158,img="214bdeef",it=0.949,tile={0.1228,0.3146},r=0.1573},
{n="Fill_4",c="Frame",x=0,y=0.03261,w=1,h=0.11609,z=159,r=0.5,t=0.706,bg="#05060a"},
{n="Rim",c="Frame",x=0.02505,y=0.0947,w=0.94989,h=0.84322,z=160,t=1,r=0.112,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.09792,y=0.34239,w=0.80417,h=0.34783,z=161,txt="This server",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="ScopeAllButton",c="TextButton",x=0.48402,y=0.69811,w=0.08885,h=0.06199,z=162,k={
{n="Fill",c="Frame",x=-0.01754,y=-0.04348,w=1.03509,h=1.08696,z=162,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=163,r=0.1522,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95652,z=164,r=0.1591,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.02505,y=0.06209,w=0.94989,h=0.83235,z=165,t=1,r=0.1135,st={"#ffffff",0.0433},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.11173,y=0.30435,w=0.77654,h=0.34783,z=166,txt="All servers",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label_6",c="TextLabel",x=0.59626,y=0.66105,w=0.08496,h=0.02291,z=167,txt="Boost power",size=17,col="#ffffff",font="M",ax="l",ol=true},
{n="FactorList",c="ScrollingFrame",x=0.59314,y=0.69003,w=0.14497,h=0.08086,z=168,grid={0.27957,0.76667,0.04301,0.13333,0.03226,0.1},template="Sample_x2",need={"EntryName","Selected"},k={
{n="Sample_x2",c="TextButton",x=0.03226,y=0.1,w=0.27957,h=0.76667,z=168,order=1,sample=true,k={
{n="Fill",c="Frame",x=-0.03846,y=-0.04348,w=1.07692,h=1.08696,z=168,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=169,r=0.1522,t=0,bg="#184680"},
{n="Fill_3",c="Frame",x=0,y=0.03261,w=1,h=0.96739,z=170,r=0.1573,t=0,bg="#59a2ff",bg2="#2a7de6"},
{n="Pattern",c="ImageLabel",x=0,y=0.03261,w=1,h=0.96739,z=171,img="214bdeef",it=0.949,tile={0.2692,0.3146},r=0.1573},
{n="Fill_4",c="Frame",x=0,y=0.03261,w=1,h=0.11609,z=172,r=0.5,t=0.706,bg="#05060a"},
{n="Rim",c="Frame",x=0.05492,y=0.0947,w=0.89015,h=0.84322,z=173,t=1,r=0.112,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="EntryName",c="TextLabel",x=0.27476,y=0.33152,w=0.45048,h=0.36957,z=174,txt="x2",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_x3",c="TextButton",x=0.35484,y=0.1,w=0.27957,h=0.76667,z=175,order=2,sample=true,k={
{n="Fill",c="Frame",x=-0.03846,y=-0.04348,w=1.07692,h=1.08696,z=175,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=176,r=0.1522,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95652,z=177,r=0.1591,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.05492,y=0.06209,w=0.89015,h=0.83235,z=178,t=1,r=0.1135,st={"#ffffff",0.0433},fade={0.902,0.569}},
{n="EntryName",c="TextLabel",x=0.27476,y=0.29348,w=0.45048,h=0.36957,z=179,txt="x3",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_x5",c="TextButton",x=0.67742,y=0.1,w=0.27957,h=0.76667,z=180,order=3,sample=true,k={
{n="Fill",c="Frame",x=-0.03846,y=-0.04348,w=1.07692,h=1.08696,z=180,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=181,r=0.1522,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95652,z=182,r=0.1591,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.05492,y=0.06209,w=0.89015,h=0.83235,z=183,t=1,r=0.1135,st={"#ffffff",0.0433},fade={0.902,0.569}},
{n="EntryName",c="TextLabel",x=0.27476,y=0.29348,w=0.45048,h=0.36957,z=184,txt="x5",size=17,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="FactorBox",c="TextBox",x=0.74123,y=0.70216,w=0.05924,h=0.05391,z=585,ph="x ?",size=16,pad={0.1842,0.25},tall=false},
{n="LaunchEventButton",c="TextButton",x=0.19719,y=0.80593,w=0.36165,h=0.08356,z=188,k={
{n="Fill",c="Frame",x=-0.00431,y=-0.03226,w=1.00862,h=1.06452,z=188,r=0.1515,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=189,r=0.129,t=0,bg="#1c5f17"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=190,r=0.1373,t=0,bg="#60cb58",bg2="#32ab29"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=191,img="214bdeef",it=0.949,tile={0.0302,0.2402},r=0.1373},
{n="Rim",c="Frame",x=0.0074,y=0.05535,w=0.98521,h=0.82929,z=192,t=1,r=0.0927,st={"#ffffff",0.0434},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.39375,y=0.17968,w=0.07759,h=0.58065,z=193,img="UI_Admin_Events",fit=true},
{n="Label",c="TextLabel",x=0.4948,y=0.30468,w=0.11385,h=0.33065,z=194,txt="Start",size=20.5,col="#ffffff",font="M",ax="c",ol=true}}},
{n="StopEventButton",c="TextButton",x=0.56976,y=0.80593,w=0.23071,h=0.08356,z=195,k={
{n="Fill",c="Frame",x=-0.00676,y=-0.03226,w=1.01351,h=1.06452,z=195,r=0.1515,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=196,r=0.129,t=0,bg="#521d27"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=197,r=0.1373,t=0,bg="#b76171",bg2="#943446"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=198,img="214bdeef",it=0.949,tile={0.0473,0.2402},r=0.1373},
{n="Rim",c="Frame",x=0.01159,y=0.05535,w=0.97681,h=0.82929,z=199,t=1,r=0.0927,st={"#ffffff",0.0434},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.2609,y=0.30468,w=0.47821,h=0.33065,z=200,txt="Stop selected",size=20.5,col="#ffffff",font="M",ax="c",ol=true}}},
{n="RunningList",c="ScrollingFrame",x=0.81341,y=0.16119,w=0.17288,h=0.35957,z=204,grid={0.93688,0.30285,0.03607,0.01949,0.02705,0.02249},template="Sample_132",need={"EntryName","StateLabel","StopButton"},k={
{n="Sample_132",c="Frame",x=0.02705,y=0.02249,w=0.93688,h=0.30285,z=204,order=1,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=204,r=0.1163,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01155,y=0.0297,w=0.9769,h=0.94059,z=205,r=0.0921,t=0,bg="#2b3048"},
{n="Icon",c="ImageLabel",x=0.04042,y=0.25248,w=0.19249,h=0.49505,z=206,img="UI_Admin_Cloverfall",fit=true},
{n="EntryName",c="TextLabel",x=0.25217,y=0.26485,w=0.38811,h=0.19802,z=207,txt="Cloverfall",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="StateLabel",c="TextLabel",x=0.25217,y=0.58045,w=0.29716,h=0.18564,z=208,txt="4:12 left",size=15,col="#6dff7e",font="M",ax="l",ol=false},
{n="StopButton",c="TextButton",x=0.71415,y=0.26485,w=0.24543,h=0.4703,z=209,k={
{n="Fill",c="Frame",x=-0.03922,y=-0.05263,w=1.07843,h=1.10526,z=209,r=0.1905,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=210,r=0.1579,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94737,z=211,r=0.1667,t=0,bg="#873b4c",bg2="#762738"},
{n="Rim",c="Frame",x=0.05098,y=0.06842,w=0.89804,h=0.81053,z=212,t=1,r=0.1169,st={"#ffffff",0.0455},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.12623,y=0.27632,w=0.74755,h=0.39474,z=213,txt="Stop",size=15,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_218",c="Frame",x=0.02705,y=0.34483,w=0.93688,h=0.30285,z=214,order=2,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=214,r=0.1163,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01155,y=0.0297,w=0.9769,h=0.94059,z=215,r=0.0921,t=0,bg="#2b3048"},
{n="Icon",c="ImageLabel",x=0.04042,y=0.25248,w=0.19249,h=0.49505,z=216,img="UI_Admin_SaleNight",fit=true},
{n="EntryName",c="TextLabel",x=0.25217,y=0.26485,w=0.41338,h=0.19802,z=217,txt="Sale Night",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="StateLabel",c="TextLabel",x=0.25217,y=0.58045,w=0.31232,h=0.18564,z=218,txt="8:03 left",size=15,col="#6dff7e",font="M",ax="l",ol=false},
{n="StopButton",c="TextButton",x=0.71415,y=0.26485,w=0.24543,h=0.4703,z=219,k={
{n="Fill",c="Frame",x=-0.03922,y=-0.05263,w=1.07843,h=1.10526,z=219,r=0.1905,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=220,r=0.1579,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94737,z=221,r=0.1667,t=0,bg="#873b4c",bg2="#762738"},
{n="Rim",c="Frame",x=0.05098,y=0.06842,w=0.89804,h=0.81053,z=222,t=1,r=0.1169,st={"#ffffff",0.0455},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.12623,y=0.27632,w=0.74755,h=0.39474,z=223,txt="Stop",size=15,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_304",c="Frame",x=0.02705,y=0.66717,w=0.93688,h=0.30285,z=224,order=3,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=224,r=0.1163,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01155,y=0.0297,w=0.9769,h=0.94059,z=225,r=0.0921,t=0,bg="#2b3048"},
{n="Icon",c="ImageLabel",x=0.04042,y=0.25248,w=0.19249,h=0.49505,z=226,img="UI_Admin_Truck",fit=true},
{n="EntryName",c="TextLabel",x=0.25217,y=0.26485,w=0.24158,h=0.19802,z=227,txt="Truck",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="StateLabel",c="TextLabel",x=0.25217,y=0.58045,w=0.45885,h=0.18564,z=228,txt="in the street",size=15,col="#6dff7e",font="M",ax="l",ol=false},
{n="StopButton",c="TextButton",x=0.71415,y=0.26485,w=0.24543,h=0.4703,z=229,k={
{n="Fill",c="Frame",x=-0.03922,y=-0.05263,w=1.07843,h=1.10526,z=229,r=0.1905,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=230,r=0.1579,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94737,z=231,r=0.1667,t=0,bg="#873b4c",bg2="#762738"},
{n="Rim",c="Frame",x=0.05098,y=0.06842,w=0.89804,h=0.81053,z=232,t=1,r=0.1169,st={"#ffffff",0.0455},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.12623,y=0.27632,w=0.74755,h=0.39474,z=233,txt="Stop",size=15,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="Fill_2",c="Frame",x=0.81995,y=0.84367,w=0.15822,h=0.00337,z=234,r=0.4,t=0,bg="#7d2233"},
{n="StopAllButton",c="TextButton",x=0.82151,y=0.87466,w=0.15511,h=0.06199,z=235,k={
{n="Fill",c="Frame",x=-0.01005,y=-0.04348,w=1.0201,h=1.08696,z=235,r=0.2,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=236,r=0.1739,t=0,bg="#741928"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=237,r=0.186,t=0,bg="#ed5b72",bg2="#d12d47"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=238,img="214bdeef",it=0.949,tile={0.0704,0.3256},r=0.186},
{n="Rim",c="Frame",x=0.01435,y=0.06209,w=0.9713,h=0.81061,z=239,t=1,r=0.1433,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.32374,y=0.27174,w=0.35251,h=0.3913,z=240,txt="Stop all",size=18,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label_7",c="TextLabel",x=0.8437,y=0.94744,w=0.11074,h=0.02156,z=241,txt="Ends every event",size=16,col="#ff9aa6",font="M",ax="c",ol=false},
{n="MinutesBoxBg",c="Frame",x=0.19719,y=0.69811,w=0.16212,h=0.06199,z=151,k={
{n="Fill",c="Frame",x=-0.01154,y=-0.05217,w=1.02308,h=1.10435,z=151,r=0.185,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=152,r=0.1522,t=0,bg="#161927"}}},
{n="FactorBoxBg",c="Frame",x=0.74123,y=0.70216,w=0.05924,h=0.05391,z=185,k={
{n="Fill",c="Frame",x=-0.03158,y=-0.06,w=1.06316,h=1.12,z=185,r=0.2098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=186,r=0.175,t=0,bg="#161927"}}}}},
{n="GiveSection",c="Frame",x=0,y=0,w=1,h=1,z=1,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=1,r=0.0175,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00546,y=0.07547,w=0.98909,h=0.91914,z=2,r=0.0132,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00546,y=0.08356,w=0.98909,h=0.91105,z=3,img="UI_Admin_Dots",it=0.965,tile={0.015,0.0281}},
{n="Rim",c="Frame",x=0.00748,y=0.07763,w=0.98504,h=0.91348,z=4,t=1,r=0.0094,st={"#545b7a",0.0024},sta=0},
{n="Fill_3",c="Frame",x=0.01403,y=0.09973,w=0.1668,h=0.87871,z=27,r=0.0467,t=0,bg="#1a1d2c"},
{n="Fill_4",c="Frame",x=0.81099,y=0.09838,w=0.17615,h=0.88005,z=175,r=0.0487,t=0,bg="#07080c"},
{n="Fill_5",c="Frame",x=0.81372,y=0.1031,w=0.17069,h=0.87062,z=176,r=0.0365,t=0,bg="#232738",bg2="#1c2030"},
{n="Label",c="TextLabel",x=0.86436,y=0.12466,w=0.06941,h=0.031,z=177,txt="Players",size=23,col="#ffffff",font="M",ax="c",ol=true},
{n="KindBar",c="Frame",x=0.19564,y=0.21024,w=0.60639,h=0.0566,z=900,bg="#07080c",r=0.5,t=0}}},
{n="Label",c="TextLabel",x=0.19564,y=0.11422,w=0.0514,h=0.03841,z=47,txt="Give",size=28.5,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_2",c="TextLabel",x=0.19564,y=0.16947,w=0.33498,h=0.02224,z=48,txt="Pick an item, then give it to the player on the right.",size=16.5,col="#c9d0e2",font="M",ax="l",ol=false},
{n="SearchRow",c="Frame",x=0.19719,y=0.11051,w=0.60327,h=0.61995,z=49,k={
{n="SearchBox",c="TextBox",x=0.68734,y=0,w=0.31266,h=0.08261,z=449,ph="Search items...",size=16,pad={0.0579,0.2368},tall=false},
{n="MutationButton",c="TextButton",x=0,y=0.91957,w=0.28424,h=0.08043,z=153,k={
{n="Fill",c="Frame",x=-0.00909,y=-0.05405,w=1.01818,h=1.10811,z=153,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=154,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=155,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.01182,y=0.07027,w=0.97636,h=0.80541,z=156,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.06364,y=0.25676,w=0.20909,h=0.43243,z=157,txt="None",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="Icon",c="ImageLabel",x=0.87273,y=0.31081,w=0.05,h=0.35135,z=158,img="UI_Icon_Chevron",fit=true,rot=-90}}},
{n="SearchBoxBg",c="Frame",x=0.68734,y=0,w=0.31266,h=0.08261,z=49,k={
{n="Fill",c="Frame",x=-0.00992,y=-0.06316,w=1.01983,h=1.12632,z=49,r=0.2196,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=50,r=0.1842,t=0,bg="#161927"}}}}},
{n="Fill",c="Frame",x=0.19564,y=0.21024,w=0.60639,h=0.0566,z=52,r=0.5,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.19875,y=0.21496,w=0.0834,h=0.04717,z=53,r=0.4857,t=0,bg="#5aa8ff",bg2="#1f6fe0"},
{n="Label_3",c="TextLabel",x=0.2213,y=0.22776,w=0.03831,h=0.02156,z=54,txt="Items",size=16,col="#ffffff",font="M",ax="c",ol=true},
{n="Label_4",c="TextLabel",x=0.30599,y=0.22776,w=0.04117,h=0.02156,z=55,txt="Boxes",size=16,col="#c9cede",font="M",ax="c",ol=true},
{n="Label_5",c="TextLabel",x=0.38148,y=0.22776,w=0.06245,h=0.02156,z=56,txt="Weapons",size=16,col="#c9cede",font="M",ax="c",ol=true},
{n="Label_6",c="TextLabel",x=0.48029,y=0.22776,w=0.03708,h=0.02156,z=57,txt="Trails",size=16,col="#c9cede",font="M",ax="c",ol=true},
{n="Label_7",c="TextLabel",x=0.56192,y=0.22776,w=0.04608,h=0.02156,z=58,txt="Passes",size=16,col="#c9cede",font="M",ax="c",ol=true},
{n="Label_8",c="TextLabel",x=0.64559,y=0.22776,w=0.05099,h=0.02156,z=59,txt="Potions",size=16,col="#c9cede",font="M",ax="c",ol=true},
{n="Label_9",c="TextLabel",x=0.73867,y=0.22776,w=0.03708,h=0.02156,z=60,txt="Mega",size=16,col="#c9cede",font="M",ax="c",ol=true},
{n="ChoiceList",c="ScrollingFrame",x=0.19252,y=0.27224,w=0.61029,h=0.32884,z=61,grid={0.23499,0.28689,0.01405,0.04098,0.00766,0.02459},template="Sample_Donut",need={"EntryName","Selected"},k={
{n="Sample_Donut",c="TextButton",x=0.00766,y=0.02459,w=0.23499,h=0.28689,z=61,order=1,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02857,w=1.02174,h=1.05714,z=61,r=0.1216,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=62,r=0.1,t=0,bg="#464a54"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=63,r=0.1064,t=0,bg="#a3aab9",bg2="#7e8697"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=64,img="214bdeef",it=0.949,tile={0.0761,0.2128},r=0.1064},
{n="Rim",c="Frame",x=0.02022,y=0.05314,w=0.95957,h=0.83371,z=65,t=1,r=0.0596,st={"#ffffff",0.0432},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.20136,y=0.11286,w=0.27174,h=0.71429,z=66,img="item:ICON_Z1_Donut",fit=true},
{n="EntryName",c="TextLabel",x=0.50836,y=0.34857,w=0.29851,h=0.24286,z=67,txt="Donut",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_HotDog",c="TextButton",x=0.2567,y=0.02459,w=0.23499,h=0.28689,z=68,order=2,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02857,w=1.02174,h=1.05714,z=68,r=0.1216,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=69,r=0.1,t=0,bg="#464a54"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=70,r=0.1064,t=0,bg="#a3aab9",bg2="#7e8697"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=71,img="214bdeef",it=0.949,tile={0.0761,0.2128},r=0.1064},
{n="Rim",c="Frame",x=0.02022,y=0.05314,w=0.95957,h=0.83371,z=72,t=1,r=0.0596,st={"#ffffff",0.0432},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.15652,y=0.11286,w=0.27174,h=0.71429,z=73,img="item:ICON_Z1_HotDog",fit=true},
{n="EntryName",c="TextLabel",x=0.46128,y=0.34857,w=0.39266,h=0.24286,z=74,txt="Hot Dog",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_PirateTricorn",c="TextButton",x=0.50575,y=0.02459,w=0.23499,h=0.28689,z=75,order=3,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02857,w=1.02174,h=1.05714,z=75,r=0.1216,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=76,r=0.1,t=0,bg="#464a54"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=77,r=0.1064,t=0,bg="#a3aab9",bg2="#7e8697"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=78,img="214bdeef",it=0.949,tile={0.0761,0.2128},r=0.1064},
{n="Rim",c="Frame",x=0.02022,y=0.05314,w=0.95957,h=0.83371,z=79,t=1,r=0.0596,st={"#ffffff",0.0432},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.03967,y=0.11286,w=0.27174,h=0.71429,z=80,img="item:ICON_Z2_ChapeauDePirate",fit=true},
{n="EntryName",c="TextLabel",x=0.33859,y=0.34857,w=0.63804,h=0.24286,z=81,txt="Pirate Tricorn",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_BrassCompass",c="TextButton",x=0.75479,y=0.02459,w=0.23499,h=0.28689,z=82,order=4,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02857,w=1.02174,h=1.05714,z=82,r=0.1216,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=83,r=0.1,t=0,bg="#464a54"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=84,r=0.1064,t=0,bg="#a3aab9",bg2="#7e8697"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=85,img="214bdeef",it=0.949,tile={0.0761,0.2128},r=0.1064},
{n="Rim",c="Frame",x=0.02022,y=0.05314,w=0.95957,h=0.83371,z=86,t=1,r=0.0596,st={"#ffffff",0.0432},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.13886,y=0.11286,w=0.27174,h=0.71429,z=87,img="item:ICON_Z2_Boussole",fit=true},
{n="EntryName",c="TextLabel",x=0.44273,y=0.22107,w=0.42976,h=0.49786,z=88,txt="Brass Compass",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_PirateParrot",c="TextButton",x=0.00766,y=0.35246,w=0.23499,h=0.28689,z=90,order=5,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02857,w=1.02174,h=1.05714,z=90,r=0.1216,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=91,r=0.1,t=0,bg="#10603c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=92,r=0.1064,t=0,bg="#4ccc92",bg2="#1cac6b"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=93,img="214bdeef",it=0.949,tile={0.0761,0.2128},r=0.1064},
{n="Rim",c="Frame",x=0.02022,y=0.05314,w=0.95957,h=0.83371,z=94,t=1,r=0.0596,st={"#ffffff",0.0432},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.05598,y=0.11286,w=0.27174,h=0.71429,z=95,img="item:ICON_Z2_PerroquetPirate",fit=true},
{n="EntryName",c="TextLabel",x=0.35571,y=0.34857,w=0.6038,h=0.24286,z=96,txt="Pirate Parrot",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_BrassSpyglass",c="TextButton",x=0.2567,y=0.35246,w=0.23499,h=0.28689,z=97,order=6,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02857,w=1.02174,h=1.05714,z=97,r=0.1216,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=98,r=0.1,t=0,bg="#10603c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=99,r=0.1064,t=0,bg="#4ccc92",bg2="#1cac6b"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=100,img="214bdeef",it=0.949,tile={0.0761,0.2128},r=0.1064},
{n="Rim",c="Frame",x=0.02022,y=0.05314,w=0.95957,h=0.83371,z=101,t=1,r=0.0596,st={"#ffffff",0.0432},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.14429,y=0.11286,w=0.27174,h=0.71429,z=102,img="item:ICON_Z2_LongueVue",fit=true},
{n="EntryName",c="TextLabel",x=0.44844,y=0.22107,w=0.41834,h=0.49786,z=103,txt="Brass Spyglass",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_TreasureChest",c="TextButton",x=0.50575,y=0.35246,w=0.23499,h=0.28689,z=105,order=7,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02857,w=1.02174,h=1.05714,z=105,r=0.1216,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=106,r=0.1,t=0,bg="#184678"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=107,r=0.1064,t=0,bg="#59a3f3",bg2="#2a7ed8"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=108,img="214bdeef",it=0.949,tile={0.0761,0.2128},r=0.1064},
{n="Rim",c="Frame",x=0.02022,y=0.05314,w=0.95957,h=0.83371,z=109,t=1,r=0.0596,st={"#ffffff",0.0432},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.10217,y=0.11286,w=0.27174,h=0.71429,z=110,img="item:ICON_Z2_CoffreAuTresor",fit=true},
{n="EntryName",c="TextLabel",x=0.40639,y=0.22107,w=0.41549,h=0.49786,z=111,txt="Treasure Chest",size=17,col="#ffffff",font="M",ax="c",ol=true},
{n="Selected",c="Frame",x=0.02989,y=0.05714,w=0.94837,h=0.82143,z=113,k={
{n="Ring",c="Frame",x=0,y=0.02609,w=0.9914,h=0.97391,z=113,t=1,r=0.0357,st={"#ffffff",0.0536},sta=0},
{n="Check",c="ImageLabel",x=0.851,y=0,w=0.149,h=0.416,z=114,img="1cdc016f",fit=true}}}}},
{n="Sample_Kraken",c="TextButton",x=0.75479,y=0.35246,w=0.23499,h=0.28689,z=115,order=8,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02857,w=1.02174,h=1.05714,z=115,r=0.1216,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=116,r=0.1,t=0,bg="#184678"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=117,r=0.1064,t=0,bg="#59a3f3",bg2="#2a7ed8"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=118,img="214bdeef",it=0.949,tile={0.0761,0.2128},r=0.1064},
{n="Rim",c="Frame",x=0.02022,y=0.05314,w=0.95957,h=0.83371,z=119,t=1,r=0.0596,st={"#ffffff",0.0432},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.17826,y=0.11286,w=0.27174,h=0.71429,z=120,img="item:ICON_Z2_Kraken",fit=true},
{n="EntryName",c="TextLabel",x=0.4841,y=0.34857,w=0.34701,h=0.24286,z=121,txt="Kraken",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Amphora",c="TextButton",x=0.00766,y=0.68033,w=0.23499,h=0.28689,z=122,order=9,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02857,w=1.02174,h=1.05714,z=122,r=0.1216,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=123,r=0.1,t=0,bg="#184678"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=124,r=0.1064,t=0,bg="#59a3f3",bg2="#2a7ed8"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=125,img="214bdeef",it=0.949,tile={0.0761,0.2128},r=0.1064},
{n="Rim",c="Frame",x=0.02022,y=0.05314,w=0.95957,h=0.83371,z=126,t=1,r=0.0596,st={"#ffffff",0.0432},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.13614,y=0.11286,w=0.27174,h=0.71429,z=127,img="item:ICON_Z6_Amphore",fit=true},
{n="EntryName",c="TextLabel",x=0.43988,y=0.34857,w=0.43546,h=0.24286,z=128,txt="Amphora",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Pegasus",c="TextButton",x=0.2567,y=0.68033,w=0.23499,h=0.28689,z=129,order=10,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02857,w=1.02174,h=1.05714,z=129,r=0.1216,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=130,r=0.1,t=0,bg="#7a5400"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=131,r=0.1064,t=0,bg="#f7b933",bg2="#dc9700"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=132,img="214bdeef",it=0.949,tile={0.0761,0.2128},r=0.1064},
{n="Rim",c="Frame",x=0.02022,y=0.05314,w=0.95957,h=0.83371,z=133,t=1,r=0.0596,st={"#ffffff",0.0432},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.15245,y=0.11286,w=0.27174,h=0.71429,z=134,img="item:ICON_Z6_Pegase",fit=true},
{n="EntryName",c="TextLabel",x=0.457,y=0.34857,w=0.40122,h=0.24286,z=135,txt="Pegasus",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_ZeusBolt",c="TextButton",x=0.50575,y=0.68033,w=0.23499,h=0.28689,z=136,order=11,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02857,w=1.02174,h=1.05714,z=136,r=0.1216,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=137,r=0.1,t=0,bg="#78192d"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=138,r=0.1064,t=0,bg="#f35b7b",bg2="#d82d51"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=139,img="214bdeef",it=0.949,tile={0.0761,0.2128},r=0.1064},
{n="Rim",c="Frame",x=0.02022,y=0.05314,w=0.95957,h=0.83371,z=140,t=1,r=0.0596,st={"#ffffff",0.0432},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.12255,y=0.11286,w=0.27174,h=0.71429,z=141,img="item:ICON_Z6_FoudreDeZeus",fit=true},
{n="EntryName",c="TextLabel",x=0.42561,y=0.34857,w=0.46399,h=0.24286,z=142,txt="Zeus' Bolt",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_GoldenLuckyCat",c="TextButton",x=0.75479,y=0.68033,w=0.23499,h=0.28689,z=143,order=12,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.02857,w=1.02174,h=1.05714,z=143,r=0.1216,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=144,r=0.1,t=0,bg="#701316"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=145,r=0.1064,t=0,bg="#e65155",bg2="#ca2227"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=146,img="214bdeef",it=0.949,tile={0.0761,0.2128},r=0.1064},
{n="Rim",c="Frame",x=0.02022,y=0.05314,w=0.95957,h=0.83371,z=147,t=1,r=0.0596,st={"#ffffff",0.0432},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.11712,y=0.11286,w=0.27174,h=0.71429,z=148,img="item:ICON_Secret_ChatPorteBonheurDore",fit=true},
{n="EntryName",c="TextLabel",x=0.4199,y=0.22107,w=0.47541,h=0.49786,z=149,txt="Golden Lucky Cat",size=17,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Label_10",c="TextLabel",x=0.19564,y=0.60647,w=0.247,h=0.02156,z=151,txt="Selected: Treasure Chest (Rare, Zone 2)",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Label_11",c="TextLabel",x=0.19564,y=0.64623,w=0.06122,h=0.02291,z=152,txt="Mutation",size=17,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_12",c="TextLabel",x=0.38737,y=0.64623,w=0.23186,h=0.02291,z=159,txt="Weight (kg), for your next box only",size=17,col="#ffffff",font="M",ax="l",ol=true},
{n="GiveRow",c="Frame",x=0.19719,y=0.75606,w=0.36165,h=0.08086,z=163,k={
{n="GiveButton",c="TextButton",x=0,y=0,w=1,h=1,z=163,k={
{n="Fill",c="Frame",x=-0.00431,y=-0.03333,w=1.00862,h=1.06667,z=163,r=0.1562,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=164,r=0.1333,t=0,bg="#1c5f17"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=165,r=0.1418,t=0,bg="#60cb58",bg2="#32ab29"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=166,img="214bdeef",it=0.949,tile={0.0302,0.2482},r=0.1418},
{n="Rim",c="Frame",x=0.00724,y=0.056,w=0.98552,h=0.828,z=167,t=1,r=0.0974,st={"#ffffff",0.0435},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.30504,y=0.29917,w=0.38992,h=0.34167,z=168,txt="Give to Night Owl",size=20.5,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="KindRow",c="Frame",x=0.19875,y=0.21496,w=0.60016,h=0.04717,z=901,k={
{n="ItemKindButton",c="TextButton",x=0,y=0,w=0.13896,h=1,z=901,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#5aa8ff",bg2="#1f6fe0",r=0.5,t=0,vis=true},
{n="Label",c="TextLabel",x=0,y=0.27143,w=1,h=0.45714,z=2,txt="Items",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="BoxKindButton",c="TextButton",x=0.14351,y=0,w=0.13896,h=1,z=902,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#5aa8ff",bg2="#1f6fe0",r=0.5,t=0,vis=false},
{n="Label",c="TextLabel",x=0,y=0.27143,w=1,h=0.45714,z=2,txt="Boxes",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="WeaponKindButton",c="TextButton",x=0.28701,y=0,w=0.13896,h=1,z=903,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#5aa8ff",bg2="#1f6fe0",r=0.5,t=0,vis=false},
{n="Label",c="TextLabel",x=0,y=0.27143,w=1,h=0.45714,z=2,txt="Weapons",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="TrailKindButton",c="TextButton",x=0.43052,y=0,w=0.13896,h=1,z=904,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#5aa8ff",bg2="#1f6fe0",r=0.5,t=0,vis=false},
{n="Label",c="TextLabel",x=0,y=0.27143,w=1,h=0.45714,z=2,txt="Trails",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="GamepassKindButton",c="TextButton",x=0.57403,y=0,w=0.13896,h=1,z=905,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#5aa8ff",bg2="#1f6fe0",r=0.5,t=0,vis=false},
{n="Label",c="TextLabel",x=0,y=0.27143,w=1,h=0.45714,z=2,txt="Passes",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="PotionKindButton",c="TextButton",x=0.71753,y=0,w=0.13896,h=1,z=906,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#5aa8ff",bg2="#1f6fe0",r=0.5,t=0,vis=false},
{n="Label",c="TextLabel",x=0,y=0.27143,w=1,h=0.45714,z=2,txt="Potions",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="MegaKindButton",c="TextButton",x=0.86104,y=0,w=0.13896,h=1,z=907,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#5aa8ff",bg2="#1f6fe0",r=0.5,t=0,vis=false},
{n="Label",c="TextLabel",x=0,y=0.27143,w=1,h=0.45714,z=2,txt="Mega",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="ForceSection",c="Frame",x=0.38893,y=0.68194,w=0.41154,h=0.15499,z=160,vis=false,k={
{n="WeightBox",c="TextBox",x=0,y=0,w=0.56818,h=0.30435,z=560,ph="Empty = random",size=16,pad={0.0467,0.2143},tall=false},
{n="ForceButton",c="TextButton",x=0.43939,y=0.47826,w=0.56061,h=0.52174,z=169,k={
{n="Fill",c="Frame",x=-0.00676,y=-0.03333,w=1.01351,h=1.06667,z=169,r=0.1562,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=170,r=0.1333,t=0,bg="#1e4b80"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=171,r=0.1418,t=0,bg="#63abff",bg2="#3687e6"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=172,img="214bdeef",it=0.949,tile={0.0473,0.2482},r=0.1418},
{n="Rim",c="Frame",x=0.01135,y=0.056,w=0.9773,h=0.828,z=173,t=1,r=0.0974,st={"#ffffff",0.0435},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.28307,y=0.29917,w=0.43387,h=0.34167,z=174,txt="My next box",size=20.5,col="#ffffff",font="M",ax="c",ol=true}}},
{n="WeightBoxBg",c="Frame",x=0,y=0,w=0.56818,h=0.30435,z=160,k={
{n="Fill",c="Frame",x=-0.008,y=-0.06857,w=1.016,h=1.13714,z=160,r=0.2362,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=161,r=0.2,t=0,bg="#161927"}}}}},
{n="StatsSection",c="Frame",x=0,y=0,w=1,h=0.88949,z=1,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=1,r=0.0197,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00546,y=0.08485,w=0.98909,h=0.90909,z=2,r=0.015,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00546,y=0.09394,w=0.98909,h=0.9,z=3,img="UI_Admin_Dots",it=0.965,tile={0.015,0.032}},
{n="Rim",c="Frame",x=0.00748,y=0.08727,w=0.98504,h=0.90273,z=4,t=1,r=0.0107,st={"#545b7a",0.0027},sta=0},
{n="Fill_3",c="Frame",x=0.01403,y=0.11212,w=0.1668,h=0.86364,z=27,r=0.0467,t=0,bg="#1a1d2c"},
{n="Fill_4",c="Frame",x=0.81099,y=0.11061,w=0.17615,h=0.86515,z=98,r=0.0487,t=0,bg="#07080c"},
{n="Fill_5",c="Frame",x=0.81372,y=0.11591,w=0.17069,h=0.85455,z=99,r=0.0365,t=0,bg="#232738",bg2="#1c2030"},
{n="Label",c="TextLabel",x=0.86436,y=0.14015,w=0.06941,h=0.03485,z=100,txt="Players",size=23,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label",c="TextLabel",x=0.19564,y=0.12841,w=0.07227,h=0.04318,z=47,txt="Player",size=28.5,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_2",c="TextLabel",x=0.19564,y=0.19053,w=0.17703,h=0.025,z=48,txt="For the player on the right.",size=16.5,col="#c9d0e2",font="M",ax="l",ol=false},
{n="CashRow",c="Frame",x=0.19719,y=0.35152,w=0.60327,h=0.22424,z=71,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=71,r=0.0676,t=0,bg="#2b3048"},
{n="Icon",c="ImageLabel",x=0.02196,y=0.10811,w=0.06977,h=0.36486,z=72,img="UI_Admin_Money",fit=true},
{n="StatName",c="TextLabel",x=0.10724,y=0.21622,w=0.0791,h=0.16216,z=73,txt="Cash",size=24,col="#ffffff",font="M",ax="l",ol=true},
{n="NowLabel",c="TextLabel",x=0.83246,y=0.23649,w=0.14557,h=0.12162,z=74,txt="Now: $12.4M",size=18,col="#6dff7e",font="M",ax="r",ol=true},
{n="CashBox",c="TextBox",x=0.02196,y=0.55405,w=0.64599,h=0.35135,z=475,ph="Amount, e.g. 2Qa or 2e15",size=18,pad={0.028,0.2837},tall=false},
{n="GiveCashButton",c="TextButton",x=0.68863,y=0.54054,w=0.28941,h=0.37838,z=78,k={
{n="Fill",c="Frame",x=-0.00893,y=-0.03571,w=1.01786,h=1.07143,z=78,r=0.1667,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=79,r=0.1429,t=0,bg="#1c5f17"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=80,r=0.152,t=0,bg="#60cb58",bg2="#32ab29"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=81,img="214bdeef",it=0.949,tile={0.0625,0.266},r=0.152},
{n="Rim",c="Frame",x=0.01436,y=0.05743,w=0.97129,h=0.82514,z=82,t=1,r=0.1079,st={"#ffffff",0.0436},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.27545,y=0.29143,w=0.44911,h=0.35714,z=83,txt="Give cash",size=20,col="#ffffff",font="M",ax="c",ol=true}}},
{n="CashBoxBg",c="Frame",x=0.02196,y=0.55405,w=0.64599,h=0.35135,z=75,k={
{n="Fill",c="Frame",x=-0.0048,y=-0.04615,w=1.0096,h=1.09231,z=75,r=0.1655,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=76,r=0.1346,t=0,bg="#161927"}}}}},
{n="SpeedRow",c="Frame",x=0.19719,y=0.6,w=0.60327,h=0.22424,z=84,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=84,r=0.0676,t=0,bg="#2b3048"},
{n="Icon",c="ImageLabel",x=0.02196,y=0.10811,w=0.06977,h=0.36486,z=85,img="UI_Admin_SpeedBoost",fit=true},
{n="StatName",c="TextLabel",x=0.10724,y=0.21622,w=0.09945,h=0.16216,z=86,txt="Speed",size=24,col="#ffffff",font="M",ax="l",ol=true},
{n="NowLabel",c="TextLabel",x=0.86705,y=0.23649,w=0.11098,h=0.12162,z=87,txt="Now: 420",size=18,col="#6dff7e",font="M",ax="r",ol=true},
{n="SpeedBox",c="TextBox",x=0.02196,y=0.55405,w=0.64599,h=0.35135,z=488,ph="Amount, e.g. 10K",size=18,pad={0.028,0.2837},tall=false},
{n="GiveSpeedButton",c="TextButton",x=0.68863,y=0.54054,w=0.28941,h=0.37838,z=91,k={
{n="Fill",c="Frame",x=-0.00893,y=-0.03571,w=1.01786,h=1.07143,z=91,r=0.1667,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=92,r=0.1429,t=0,bg="#1c5f17"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=93,r=0.152,t=0,bg="#60cb58",bg2="#32ab29"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=94,img="214bdeef",it=0.949,tile={0.0625,0.266},r=0.152},
{n="Rim",c="Frame",x=0.01436,y=0.05743,w=0.97129,h=0.82514,z=95,t=1,r=0.1079,st={"#ffffff",0.0436},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.24381,y=0.29143,w=0.51239,h=0.35714,z=96,txt="Give speed",size=20,col="#ffffff",font="M",ax="c",ol=true}}},
{n="SpeedBoxBg",c="Frame",x=0.02196,y=0.55405,w=0.64599,h=0.35135,z=88,k={
{n="Fill",c="Frame",x=-0.0048,y=-0.04615,w=1.0096,h=1.09231,z=88,r=0.1655,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=89,r=0.1346,t=0,bg="#161927"}}}}},
{n="Label_3",c="TextLabel",x=0.19564,y=0.8697,w=0.238,h=0.02424,z=97,txt="Very big amounts ask you to confirm.",size=16,col="#c9d0e2",font="M",ax="l",ol=false}}},
{n="AnnounceSection",c="Frame",x=0,y=0,w=1,h=0.88949,z=1,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=1,r=0.0197,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00546,y=0.08485,w=0.98909,h=0.90909,z=2,r=0.015,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00546,y=0.09394,w=0.98909,h=0.9,z=3,img="UI_Admin_Dots",it=0.965,tile={0.015,0.032}},
{n="Rim",c="Frame",x=0.00748,y=0.08727,w=0.98504,h=0.90273,z=4,t=1,r=0.0107,st={"#545b7a",0.0027},sta=0},
{n="Fill_3",c="Frame",x=0.01403,y=0.11212,w=0.1668,h=0.86364,z=27,r=0.0467,t=0,bg="#1a1d2c"}}},
{n="Label",c="TextLabel",x=0.19564,y=0.12841,w=0.11401,h=0.04318,z=47,txt="Announce",size=28.5,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_2",c="TextLabel",x=0.19564,y=0.19053,w=0.31779,h=0.025,z=48,txt="A banner on top of every screen, in every server.",size=16.5,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Label_3",c="TextLabel",x=0.19564,y=0.25379,w=0.05959,h=0.02576,z=49,txt="Message",size=17,col="#ffffff",font="M",ax="l",ol=true},
{n="AnnounceCount",c="TextLabel",x=0.75308,y=0.25455,w=0.04895,h=0.02424,z=50,txt="38 / 150",size=16,col="#c9d0e2",font="M",ax="r",ol=false},
{n="AnnounceField",c="Frame",x=0.19532,y=0.2903,w=0.79096,h=0.18909,z=51,k={
{n="AnnounceBox",c="TextBox",x=0,y=0,w=1,h=1,z=451,ph="Write your message...",size=16,pad={0.0138,0.0962},tall=true},
{n="AnnounceBoxBg",c="Frame",x=0,y=0,w=1,h=1,z=51,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=51,r=0.0753,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00236,y=0.01923,w=0.99527,h=0.96154,z=52,r=0.0583,t=0,bg="#161927"}}}}},
{n="Label_5",c="TextLabel",x=0.19564,y=0.50833,w=0.07882,h=0.02576,z=54,txt="Duration (s)",size=17,col="#ffffff",font="M",ax="l",ol=true},
{n="SecondsBox",c="TextBox",x=0.19719,y=0.54848,w=0.19174,h=0.06667,z=455,ph="Empty = default",size=16,pad={0.0569,0.2727},tall=false},
{n="Label_6",c="TextLabel",x=0.19564,y=0.65379,w=0.0559,h=0.02576,z=58,txt="Preview",size=17,col="#ffffff",font="M",ax="l",ol=true},
{n="Fill",c="Frame",x=0.19532,y=0.6903,w=0.79096,h=0.09515,z=59,r=0.1592,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.19719,y=0.69394,w=0.78722,h=0.08788,z=60,r=0.1379,t=0,bg="#ffd23f",bg2="#f0a400"},
{n="Icon",c="ImageLabel",x=0.212,y=0.70606,w=0.03274,h=0.06364,z=61,img="UI_Admin_Announce",fit=true},
{n="Label_7",c="TextLabel",x=0.44868,y=0.72121,w=0.28424,h=0.03333,z=62,txt="Sale night in 5 minutes, be ready!",size=22,col="#ffffff",font="M",ax="c",ol=true},
{n="Fill_3",c="Frame",x=0.19719,y=0.82424,w=0.78722,h=0.00379,z=63,r=0.4,t=0,bg="#7d2233"},
{n="SendAllButton",c="TextButton",x=0.19719,y=0.85455,w=0.29618,h=0.09091,z=64,k={
{n="Fill",c="Frame",x=-0.00526,y=-0.03333,w=1.01053,h=1.06667,z=64,r=0.1562,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=65,r=0.1333,t=0,bg="#4c0e19"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=66,r=0.1418,t=0,bg="#ad495b",bg2="#89182d"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=67,img="214bdeef",it=0.949,tile={0.0368,0.2482},r=0.1418},
{n="Rim",c="Frame",x=0.00884,y=0.056,w=0.98232,h=0.828,z=68,t=1,r=0.0974,st={"#ffffff",0.0435},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.2502,y=0.29917,w=0.49961,h=0.34167,z=69,txt="Send to all servers",size=20.5,col="#ffffff",font="M",ax="c",ol=true}}},
{n="ClearAnnounceButton",c="TextButton",x=0.50896,y=0.85455,w=0.14809,h=0.09091,z=70,k={
{n="Fill",c="Frame",x=-0.01053,y=-0.03333,w=1.02105,h=1.06667,z=70,r=0.1562,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=71,r=0.1333,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=72,r=0.1418,t=0,bg="#626679",bg2="#353a4f"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=73,img="214bdeef",it=0.949,tile={0.0737,0.2482},r=0.1418},
{n="Rim",c="Frame",x=0.01768,y=0.056,w=0.96463,h=0.828,z=74,t=1,r=0.0974,st={"#ffffff",0.0435},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.21039,y=0.32833,w=0.57921,h=0.28333,z=75,txt="Clear banner",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label_8",c="TextLabel",x=0.66952,y=0.88788,w=0.13079,h=0.02424,z=76,txt="Both ask to confirm.",size=16,col="#ff9aa6",font="M",ax="l",ol=false},
{n="SecondsBoxBg",c="Frame",x=0.19719,y=0.54848,w=0.19174,h=0.06667,z=55,k={
{n="Fill",c="Frame",x=-0.00976,y=-0.05455,w=1.01951,h=1.10909,z=55,r=0.1926,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=56,r=0.1591,t=0,bg="#161927"}}}}},
{n="PollsSection",c="Frame",x=0,y=0,w=1,h=0.88949,z=1,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=1,r=0.0197,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00546,y=0.08485,w=0.98909,h=0.90909,z=2,r=0.015,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00546,y=0.09394,w=0.98909,h=0.9,z=3,img="UI_Admin_Dots",it=0.965,tile={0.015,0.032}},
{n="Rim",c="Frame",x=0.00748,y=0.08727,w=0.98504,h=0.90273,z=4,t=1,r=0.0107,st={"#545b7a",0.0027},sta=0},
{n="Fill_3",c="Frame",x=0.01403,y=0.11212,w=0.1668,h=0.86364,z=27,r=0.0467,t=0,bg="#1a1d2c"},
{n="Fill_4",c="Frame",x=0.81099,y=0.11061,w=0.17615,h=0.86515,z=90,r=0.0487,t=0,bg="#07080c"},
{n="Fill_5",c="Frame",x=0.81372,y=0.11591,w=0.17069,h=0.85455,z=91,r=0.0365,t=0,bg="#232738",bg2="#1c2030"},
{n="Label",c="TextLabel",x=0.86006,y=0.14015,w=0.078,h=0.03485,z=92,txt="Live poll",size=23,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label",c="TextLabel",x=0.19564,y=0.12841,w=0.0559,h=0.04318,z=47,txt="Polls",size=28.5,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_2",c="TextLabel",x=0.19564,y=0.19053,w=0.27114,h=0.025,z=48,txt="Ask a question to everyone in this server.",size=16.5,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Label_3",c="TextLabel",x=0.19564,y=0.25379,w=0.06122,h=0.02576,z=49,txt="Question",size=17,col="#ffffff",font="M",ax="l",ol=true},
{n="PollQuestionBox",c="TextBox",x=0.19719,y=0.29242,w=0.60327,h=0.07273,z=450,ph="Which zone should we update next?",size=17,pad={0.0181,0.2786},tall=false},
{n="Label_4",c="TextLabel",x=0.19564,y=0.39621,w=0.05836,h=0.02576,z=53,txt="Answers",size=17,col="#ffffff",font="M",ax="l",ol=true},
{n="AnswerBox1Row",c="Frame",x=0.19719,y=0.43485,w=0.29618,h=0.0697,z=54,k={
{n="AnswerBox1",c="TextBox",x=0,y=0,w=1,h=1,z=454,ph="Zone 2",size=17,pad={0.0368,0.269},tall=false},
{n="AnswerBox1Bg",c="Frame",x=0,y=0,w=1,h=1,z=54,k={
{n="Fill",c="Frame",x=-0.00632,y=-0.05217,w=1.01263,h=1.10435,z=54,r=0.185,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=55,r=0.1522,t=0,bg="#161927"}}}}},
{n="AnswerBox2Row",c="Frame",x=0.50429,y=0.43485,w=0.29618,h=0.0697,z=57,k={
{n="AnswerBox2",c="TextBox",x=0,y=0,w=1,h=1,z=457,ph="Zone 5",size=17,pad={0.0368,0.269},tall=false},
{n="AnswerBox2Bg",c="Frame",x=0,y=0,w=1,h=1,z=57,k={
{n="Fill",c="Frame",x=-0.00632,y=-0.05217,w=1.01263,h=1.10435,z=57,r=0.185,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=58,r=0.1522,t=0,bg="#161927"}}}}},
{n="AnswerBox3Row",c="Frame",x=0.19719,y=0.52879,w=0.29618,h=0.0697,z=60,k={
{n="AnswerBox3",c="TextBox",x=0,y=0,w=1,h=1,z=460,ph="Zone 6",size=17,pad={0.0368,0.269},tall=false},
{n="AnswerBox3Bg",c="Frame",x=0,y=0,w=1,h=1,z=60,k={
{n="Fill",c="Frame",x=-0.00632,y=-0.05217,w=1.01263,h=1.10435,z=60,r=0.185,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=61,r=0.1522,t=0,bg="#161927"}}}}},
{n="AnswerBox4Row",c="Frame",x=0.50429,y=0.52879,w=0.29618,h=0.0697,z=63,k={
{n="AnswerBox4",c="TextBox",x=0,y=0,w=1,h=1,z=463,ph="Answer 4 (optional)",size=17,pad={0.0368,0.269},tall=false},
{n="AnswerBox4Bg",c="Frame",x=0,y=0,w=1,h=1,z=63,k={
{n="Fill",c="Frame",x=-0.00632,y=-0.05217,w=1.01263,h=1.10435,z=63,r=0.185,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=64,r=0.1522,t=0,bg="#161927"}}}}},
{n="Label_5",c="TextLabel",x=0.19564,y=0.64773,w=0.05959,h=0.02576,z=66,txt="Duration",size=17,col="#ffffff",font="M",ax="l",ol=true},
{n="PollDurationList",c="ScrollingFrame",x=0.19252,y=0.67879,w=0.25877,h=0.07727,z=67,grid={0.3012,0.72549,0.02711,0.15686,0.01807,0.11765},template="Sample_30S",need={"Label","Selected"},k={
{n="Sample_30S",c="TextButton",x=0.01807,y=0.11765,w=0.3012,h=0.72549,z=67,order=1,sample=true,k={
{n="Fill",c="Frame",x=-0.02,y=-0.05405,w=1.04,h=1.10811,z=67,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=68,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=69,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.026,y=0.07027,w=0.948,h=0.80541,z=70,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.3225,y=0.25676,w=0.355,h=0.43243,z=71,txt="30 s",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_1Min",c="TextButton",x=0.34639,y=0.11765,w=0.3012,h=0.72549,z=72,order=2,sample=true,k={
{n="Fill",c="Frame",x=-0.02,y=-0.05405,w=1.04,h=1.10811,z=72,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=73,r=0.1892,t=0,bg="#184680"},
{n="Fill_3",c="Frame",x=0,y=0.04054,w=1,h=0.95946,z=74,r=0.1972,t=0,bg="#59a2ff",bg2="#2a7de6"},
{n="Pattern",c="ImageLabel",x=0,y=0.04054,w=1,h=0.95946,z=75,img="214bdeef",it=0.949,tile={0.14,0.3944},r=0.1972},
{n="Fill_4",c="Frame",x=0,y=0.04054,w=1,h=0.11514,z=76,r=0.5,t=0.706,bg="#05060a"},
{n="Rim",c="Frame",x=0.026,y=0.11081,w=0.948,h=0.81892,z=77,t=1,r=0.1518,st={"#ffffff",0.0462},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.27525,y=0.30405,w=0.4495,h=0.43243,z=78,txt="1 min",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_2Min",c="TextButton",x=0.6747,y=0.11765,w=0.3012,h=0.72549,z=79,order=3,sample=true,k={
{n="Fill",c="Frame",x=-0.02,y=-0.05405,w=1.04,h=1.10811,z=79,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=80,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=81,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.026,y=0.07027,w=0.948,h=0.80541,z=82,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.26212,y=0.25676,w=0.47575,h=0.43243,z=83,txt="2 min",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="LaunchPollButton",c="TextButton",x=0.19719,y=0.8303,w=0.36165,h=0.09091,z=84,k={
{n="Fill",c="Frame",x=-0.00431,y=-0.03333,w=1.00862,h=1.06667,z=84,r=0.1562,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=85,r=0.1333,t=0,bg="#1c5f17"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=86,r=0.1418,t=0,bg="#60cb58",bg2="#32ab29"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=87,img="214bdeef",it=0.949,tile={0.0302,0.2482},r=0.1418},
{n="Rim",c="Frame",x=0.00724,y=0.056,w=0.98552,h=0.828,z=88,t=1,r=0.0974,st={"#ffffff",0.0435},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.39669,y=0.29917,w=0.20663,h=0.34167,z=89,txt="Start poll",size=20.5,col="#ffffff",font="M",ax="c",ol=true}}},
{n="PollLive",c="Frame",x=0.8212,y=0.19394,w=0.15573,h=0.76364,z=93,k={
{n="PollResultList",c="ScrollingFrame",x=-0.03003,y=-0.0119,w=1.07007,h=0.39365,z=93,grid={0.93452,0.22379,0.03742,0.12903,0.02806,0.03024},template="Sample_0",need={"EntryName"},k={
{n="Sample_0",c="Frame",x=0.02806,y=0.03024,w=0.93452,h=0.22379,z=93,order=1,sample=true,k={
{n="EntryName",c="TextLabel",x=0.002,y=0,w=0.28541,h=0.36036,z=93,txt="Zone 2",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="PercentLabel",c="TextLabel",x=0.82032,y=0,w=0.17768,h=0.36036,z=94,txt="52%",size=16,col="#ffffff",font="M",ax="r",ol=true},
{n="Fill",c="Frame",x=0,y=0.48649,w=1,h=0.51351,z=95,r=0.3246,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01201,y=0.54054,w=0.97598,h=0.40541,z=96,r=0.2778,t=0,bg="#161927"},
{n="BarFill",c="Frame",x=0.01702,y=0.56306,w=0.5023,h=0.36036,z=97,r=0.25,t=0,bg="#5aa8ff",bg2="#1f6fe0"}}},
{n="Sample_1",c="Frame",x=0.02806,y=0.38306,w=0.93452,h=0.22379,z=98,order=2,sample=true,k={
{n="EntryName",c="TextLabel",x=0.002,y=0,w=0.28541,h=0.36036,z=98,txt="Zone 5",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="PercentLabel",c="TextLabel",x=0.83346,y=0,w=0.16454,h=0.36036,z=99,txt="31%",size=16,col="#ffffff",font="M",ax="r",ol=true},
{n="Fill",c="Frame",x=0,y=0.48649,w=1,h=0.51351,z=100,r=0.3246,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01201,y=0.54054,w=0.97598,h=0.40541,z=101,r=0.2778,t=0,bg="#161927"},
{n="BarFill",c="Frame",x=0.01702,y=0.56306,w=0.29945,h=0.36036,z=102,r=0.25,t=0,bg="#5aa8ff",bg2="#1f6fe0"}}},
{n="Sample_2",c="Frame",x=0.02806,y=0.73589,w=0.93452,h=0.22379,z=103,order=3,sample=true,k={
{n="EntryName",c="TextLabel",x=0.002,y=0,w=0.29067,h=0.36036,z=103,txt="Zone 6",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="PercentLabel",c="TextLabel",x=0.83083,y=0,w=0.16717,h=0.36036,z=104,txt="17%",size=16,col="#ffffff",font="M",ax="r",ol=true},
{n="Fill",c="Frame",x=0,y=0.48649,w=1,h=0.51351,z=105,r=0.3246,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01201,y=0.54054,w=0.97598,h=0.40541,z=106,r=0.2778,t=0,bg="#161927"},
{n="BarFill",c="Frame",x=0.01702,y=0.56306,w=0.16421,h=0.36036,z=107,r=0.25,t=0,bg="#5aa8ff",bg2="#1f6fe0"}}}}},
{n="EndPollButton",c="TextButton",x=0.002,y=0.90873,w=0.996,h=0.09127,z=109,k={
{n="Fill",c="Frame",x=-0.01005,y=-0.04348,w=1.0201,h=1.08696,z=109,r=0.2,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=110,r=0.1739,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=111,r=0.186,t=0,bg="#975563",bg2="#702636"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=112,img="214bdeef",it=0.949,tile={0.0704,0.3256},r=0.186},
{n="Rim",c="Frame",x=0.01435,y=0.06209,w=0.9713,h=0.81061,z=113,t=1,r=0.1433,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.30923,y=0.27174,w=0.38153,h=0.3913,z=114,txt="End poll",size=18,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="PollStatus",c="TextLabel",x=0.84165,y=0.53636,w=0.11483,h=0.02424,z=108,txt="23 votes - 0:41 left",size=16,col="#6dff7e",font="M",ax="c",ol=false},
{n="PollQuestionBoxBg",c="Frame",x=0.19719,y=0.29242,w=0.60327,h=0.07273,z=50,k={
{n="Fill",c="Frame",x=-0.0031,y=-0.05,w=1.0062,h=1.1,z=50,r=0.178,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=51,r=0.1458,t=0,bg="#161927"}}}}},
{n="MailSection",c="Frame",x=0,y=0,w=1,h=0.86253,z=1,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=1,r=0.0203,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00546,y=0.0875,w=0.98909,h=0.90625,z=2,r=0.0155,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00546,y=0.09688,w=0.98909,h=0.89687,z=3,img="UI_Admin_Dots",it=0.965,tile={0.015,0.0331}},
{n="Rim",c="Frame",x=0.00748,y=0.09,w=0.98504,h=0.89969,z=4,t=1,r=0.0111,st={"#545b7a",0.0028},sta=0},
{n="Fill_3",c="Frame",x=0.01403,y=0.11563,w=0.1668,h=0.85938,z=27,r=0.0467,t=0,bg="#1a1d2c"}}},
{n="Label",c="TextLabel",x=0.19564,y=0.13242,w=0.10992,h=0.04453,z=47,txt="Feedback",size=28.5,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_2",c="TextLabel",x=0.19564,y=0.19648,w=0.17171,h=0.02578,z=48,txt="Messages sent by players.",size=16.5,col="#c9d0e2",font="M",ax="l",ol=false},
{n="DayList",c="ScrollingFrame",x=0.19252,y=0.24688,w=0.5986,h=0.07969,z=49,grid={0.13021,0.72549,0.01172,0.15686,0.00781,0.11765},template="Sample_Today",need={"DayButton"},k={
{n="Sample_Today",c="Frame",x=0.00781,y=0.11765,w=0.13021,h=0.72549,z=49,order=1,sample=true,k={
{n="DayButton",c="TextButton",x=0,y=0,w=1,h=1,z=49,k={
{n="Fill",c="Frame",x=-0.02,y=-0.05405,w=1.04,h=1.10811,z=49,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=50,r=0.1892,t=0,bg="#184680"},
{n="Fill_3",c="Frame",x=0,y=0.04054,w=1,h=0.95946,z=51,r=0.1972,t=0,bg="#59a2ff",bg2="#2a7de6"},
{n="Pattern",c="ImageLabel",x=0,y=0.04054,w=1,h=0.95946,z=52,img="214bdeef",it=0.949,tile={0.14,0.3944},r=0.1972},
{n="Fill_4",c="Frame",x=0,y=0.04054,w=1,h=0.11514,z=53,r=0.5,t=0.706,bg="#05060a"},
{n="Rim",c="Frame",x=0.026,y=0.11081,w=0.948,h=0.81892,z=54,t=1,r=0.1518,st={"#ffffff",0.0462},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.23587,y=0.30405,w=0.52825,h=0.43243,z=55,txt="Today",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_Yesterday",c="Frame",x=0.14974,y=0.11765,w=0.13021,h=0.72549,z=56,order=2,sample=true,k={
{n="DayButton",c="TextButton",x=0,y=0,w=1,h=1,z=56,k={
{n="Fill",c="Frame",x=-0.02,y=-0.05405,w=1.04,h=1.10811,z=56,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=57,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=58,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.026,y=0.07027,w=0.948,h=0.80541,z=59,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.07575,y=0.25676,w=0.8485,h=0.43243,z=60,txt="Yesterday",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_2Days",c="Frame",x=0.29167,y=0.11765,w=0.13021,h=0.72549,z=61,order=3,sample=true,k={
{n="DayButton",c="TextButton",x=0,y=0,w=1,h=1,z=61,k={
{n="Fill",c="Frame",x=-0.02,y=-0.05405,w=1.04,h=1.10811,z=61,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=62,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=63,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.026,y=0.07027,w=0.948,h=0.80541,z=64,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.22538,y=0.25676,w=0.54925,h=0.43243,z=65,txt="2 days",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_3Days",c="Frame",x=0.43359,y=0.11765,w=0.13021,h=0.72549,z=66,order=4,sample=true,k={
{n="DayButton",c="TextButton",x=0,y=0,w=1,h=1,z=66,k={
{n="Fill",c="Frame",x=-0.02,y=-0.05405,w=1.04,h=1.10811,z=66,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=67,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=68,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.026,y=0.07027,w=0.948,h=0.80541,z=69,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.22538,y=0.25676,w=0.54925,h=0.43243,z=70,txt="3 days",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_4Days",c="Frame",x=0.57552,y=0.11765,w=0.13021,h=0.72549,z=71,order=5,sample=true,k={
{n="DayButton",c="TextButton",x=0,y=0,w=1,h=1,z=71,k={
{n="Fill",c="Frame",x=-0.02,y=-0.05405,w=1.04,h=1.10811,z=71,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=72,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=73,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.026,y=0.07027,w=0.948,h=0.80541,z=74,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.2175,y=0.25676,w=0.565,h=0.43243,z=75,txt="4 days",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_5Days",c="Frame",x=0.71745,y=0.11765,w=0.13021,h=0.72549,z=76,order=6,sample=true,k={
{n="DayButton",c="TextButton",x=0,y=0,w=1,h=1,z=76,k={
{n="Fill",c="Frame",x=-0.02,y=-0.05405,w=1.04,h=1.10811,z=76,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=77,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=78,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.026,y=0.07027,w=0.948,h=0.80541,z=79,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.22538,y=0.25676,w=0.54925,h=0.43243,z=80,txt="5 days",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_6Days",c="Frame",x=0.85938,y=0.11765,w=0.13021,h=0.72549,z=81,order=7,sample=true,k={
{n="DayButton",c="TextButton",x=0,y=0,w=1,h=1,z=81,k={
{n="Fill",c="Frame",x=-0.02,y=-0.05405,w=1.04,h=1.10811,z=81,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=82,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=83,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.026,y=0.07027,w=0.948,h=0.80541,z=84,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.22013,y=0.25676,w=0.55975,h=0.43243,z=85,txt="6 days",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="CountLabel",c="TextLabel",x=0.90727,y=0.27344,w=0.07636,h=0.025,z=86,txt="4 messages",size=16,col="#c9d0e2",font="M",ax="r",ol=false},
{n="MailList",c="ScrollingFrame",x=0.19065,y=0.33063,w=0.80187,h=0.59812,z=87,grid={0.98639,0.22675,0.00778,0.01881,0.00583,0.01567},template="Sample_0",need={"SenderName","When","MessageText","Avatar"},k={
{n="Sample_0",c="Frame",x=0.00583,y=0.01567,w=0.98639,h=0.22675,z=87,order=1,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=87,r=0.1083,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00236,y=0.02765,w=0.99527,h=0.9447,z=88,r=0.0854,t=0,bg="#2b3048"},
{n="Avatar",c="ImageLabel",x=0.01912,y=0.24654,w=0.04336,h=0.50691,z=89,bg="#b36be0",r=0.5,img=""},
{n="SenderName",c="TextLabel",x=0.0743,y=0.23502,w=0.05257,h=0.20737,z=90,txt="Moon",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="When",c="TextLabel",x=0.92614,y=0.24654,w=0.05671,h=0.18433,z=91,txt="2h ago",size=16,col="#c9d0e2",font="M",ax="r",ol=false},
{n="MessageText",c="TextLabel",x=0.0743,y=0.58065,w=0.32625,h=0.18433,z=92,txt="The truck got stuck behind the fountain.",size=16,col="#dfe3f0",font="M",ax="l",ol=false}}},
{n="Sample_1",c="Frame",x=0.00583,y=0.26123,w=0.98639,h=0.22675,z=93,order=2,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=93,r=0.1083,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00236,y=0.02765,w=0.99527,h=0.9447,z=94,r=0.0854,t=0,bg="#2b3048"},
{n="Avatar",c="ImageLabel",x=0.01912,y=0.24654,w=0.04336,h=0.50691,z=95,bg="#ef8a3c",r=0.5,img=""},
{n="SenderName",c="TextLabel",x=0.0743,y=0.23502,w=0.0831,h=0.20737,z=96,txt="Pixel Fox",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="When",c="TextLabel",x=0.92614,y=0.24654,w=0.05671,h=0.18433,z=97,txt="5h ago",size=16,col="#c9d0e2",font="M",ax="r",ol=false},
{n="MessageText",c="TextLabel",x=0.0743,y=0.58065,w=0.26675,h=0.18433,z=98,txt="Can we get a pet that follows us?",size=16,col="#dfe3f0",font="M",ax="l",ol=false}}},
{n="Sample_2",c="Frame",x=0.00583,y=0.50679,w=0.98639,h=0.22675,z=99,order=3,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=99,r=0.1083,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00236,y=0.02765,w=0.99527,h=0.9447,z=100,r=0.0854,t=0,bg="#2b3048"},
{n="Avatar",c="ImageLabel",x=0.01912,y=0.24654,w=0.04336,h=0.50691,z=101,bg="#e85d75",r=0.5,img=""},
{n="SenderName",c="TextLabel",x=0.0743,y=0.23502,w=0.09292,h=0.20737,z=102,txt="Speedy Jo",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="When",c="TextLabel",x=0.92873,y=0.24654,w=0.05412,h=0.18433,z=103,txt="1d ago",size=16,col="#c9d0e2",font="M",ax="r",ol=false},
{n="MessageText",c="TextLabel",x=0.0743,y=0.58065,w=0.31228,h=0.18433,z=104,txt="I love the new shop! More skins please.",size=16,col="#dfe3f0",font="M",ax="l",ol=false}}},
{n="Sample_3",c="Frame",x=0.00583,y=0.75235,w=0.98639,h=0.22675,z=105,order=4,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=105,r=0.1083,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00236,y=0.02765,w=0.99527,h=0.9447,z=106,r=0.0854,t=0,bg="#2b3048"},
{n="Avatar",c="ImageLabel",x=0.01912,y=0.24654,w=0.04336,h=0.50691,z=107,bg="#2fb4c8",r=0.5,img=""},
{n="SenderName",c="TextLabel",x=0.0743,y=0.23502,w=0.03602,h=0.20737,z=108,txt="Zoe",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="When",c="TextLabel",x=0.92614,y=0.24654,w=0.05671,h=0.18433,z=109,txt="2d ago",size=16,col="#c9d0e2",font="M",ax="r",ol=false},
{n="MessageText",c="TextLabel",x=0.0743,y=0.58065,w=0.29883,h=0.18433,z=110,txt="The night wall closed on me, too fast.",size=16,col="#dfe3f0",font="M",ax="l",ol=false}}}}}}},
{n="LogSection",c="Frame",x=0,y=0,w=1,h=1,z=1,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=1,r=0.0175,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00546,y=0.07547,w=0.98909,h=0.91914,z=2,r=0.0132,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00546,y=0.08356,w=0.98909,h=0.91105,z=3,img="UI_Admin_Dots",it=0.965,tile={0.015,0.0281}},
{n="Rim",c="Frame",x=0.00748,y=0.07763,w=0.98504,h=0.91348,z=4,t=1,r=0.0094,st={"#545b7a",0.0024},sta=0},
{n="Fill_3",c="Frame",x=0.01403,y=0.09973,w=0.1668,h=0.87871,z=27,r=0.0467,t=0,bg="#1a1d2c"}}},
{n="Label",c="TextLabel",x=0.19564,y=0.11422,w=0.04322,h=0.03841,z=47,txt="Log",size=28.5,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_2",c="TextLabel",x=0.19564,y=0.16947,w=0.20035,h=0.02224,z=48,txt="What admins did, newest first.",size=16.5,col="#c9d0e2",font="M",ax="l",ol=false},
{n="FilterAll",c="TextButton",x=0.19719,y=0.22102,w=0.08574,h=0.04987,z=49,k={
{n="Fill",c="Frame",x=-0.01818,y=-0.05405,w=1.03636,h=1.10811,z=49,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=50,r=0.1892,t=0,bg="#184680"},
{n="Fill_3",c="Frame",x=0,y=0.04054,w=1,h=0.95946,z=51,r=0.1972,t=0,bg="#59a2ff",bg2="#2a7de6"},
{n="Pattern",c="ImageLabel",x=0,y=0.04054,w=1,h=0.95946,z=52,img="214bdeef",it=0.949,tile={0.1273,0.3944},r=0.1972},
{n="Fill_4",c="Frame",x=0,y=0.04054,w=1,h=0.11514,z=53,r=0.5,t=0.706,bg="#05060a"},
{n="Rim",c="Frame",x=0.02364,y=0.11081,w=0.95273,h=0.81892,z=54,t=1,r=0.1518,st={"#ffffff",0.0462},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.38398,y=0.30405,w=0.23205,h=0.43243,z=55,txt="All",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="FilterMe",c="TextButton",x=0.28995,y=0.22102,w=0.08574,h=0.04987,z=56,k={
{n="Fill",c="Frame",x=-0.01818,y=-0.05405,w=1.03636,h=1.10811,z=56,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=57,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=58,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.02364,y=0.07027,w=0.95273,h=0.80541,z=59,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.37443,y=0.25676,w=0.25114,h=0.43243,z=60,txt="Me",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="FilterBans",c="TextButton",x=0.3827,y=0.22102,w=0.08574,h=0.04987,z=61,k={
{n="Fill",c="Frame",x=-0.01818,y=-0.05405,w=1.03636,h=1.10811,z=61,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=62,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=63,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.02364,y=0.07027,w=0.95273,h=0.80541,z=64,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.30045,y=0.25676,w=0.39909,h=0.43243,z=65,txt="Bans",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="FilterEvents",c="TextButton",x=0.47545,y=0.22102,w=0.08574,h=0.04987,z=66,k={
{n="Fill",c="Frame",x=-0.01818,y=-0.05405,w=1.03636,h=1.10811,z=66,r=0.2195,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=67,r=0.1892,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94595,z=68,r=0.2,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.02364,y=0.07027,w=0.95273,h=0.80541,z=69,t=1,r=0.1544,st={"#ffffff",0.047},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.23364,y=0.25676,w=0.53273,h=0.43243,z=70,txt="Events",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label_3",c="TextLabel",x=0.20889,y=0.2965,w=0.0334,h=0.02156,z=71,txt="Time",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Label_4",c="TextLabel",x=0.27436,y=0.2965,w=0.03299,h=0.02156,z=72,txt="Who",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Label_5",c="TextLabel",x=0.3523,y=0.2965,w=0.04445,h=0.02156,z=73,txt="Action",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Label_6",c="TextLabel",x=0.92128,y=0.2965,w=0.04322,h=0.02156,z=74,txt="Server",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="LogList",c="ScrollingFrame",x=0.19252,y=0.32615,w=0.79813,h=0.61456,z=75,grid={0.98633,0.10965,0.00781,0.01316,0.00586,0.01316},template="Sample_0",need={"Time","Who","Action","Server"},k={
{n="Sample_0",c="Frame",x=0.00586,y=0.01316,w=0.98633,h=0.10965,z=75,order=1,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=75,r=0.14,t=0,bg="#2b3048"},
{n="Time",c="TextLabel",x=0.01485,y=0.34,w=0.04295,h=0.32,z=76,txt="14:32",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.09802,y=0.34,w=0.03671,h=0.32,z=77,txt="Bolt",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.19703,y=0.34,w=0.29973,h=0.32,z=78,txt="GiveItem > Night Owl  Treasure Chest",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.9198,y=0.34,w=0.03411,h=0.32,z=79,txt="this",size=16,col="#ffffff",font="M",ax="l",ol=false}}},
{n="Sample_1",c="Frame",x=0.00586,y=0.13596,w=0.98633,h=0.10965,z=80,order=2,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=80,r=0.14,t=0,bg="#242940"},
{n="Time",c="TextLabel",x=0.01485,y=0.34,w=0.04399,h=0.32,z=81,txt="14:30",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.09802,y=0.34,w=0.03671,h=0.32,z=82,txt="Bolt",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.19703,y=0.34,w=0.1729,h=0.32,z=83,txt="StartEvent  Cloverfall",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.9198,y=0.34,w=0.03411,h=0.32,z=84,txt="this",size=16,col="#ffffff",font="M",ax="l",ol=false}}},
{n="Sample_2",c="Frame",x=0.00586,y=0.25877,w=0.98633,h=0.10965,z=85,order=3,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=85,r=0.14,t=0,bg="#2b3048"},
{n="Time",c="TextLabel",x=0.01485,y=0.34,w=0.04035,h=0.32,z=86,txt="14:21",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.09802,y=0.34,w=0.03671,h=0.32,z=87,txt="Bolt",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.19703,y=0.34,w=0.19109,h=0.32,z=88,txt="Teleport > Moon  zone 3",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.9198,y=0.34,w=0.03411,h=0.32,z=89,txt="this",size=16,col="#ffffff",font="M",ax="l",ol=false}}},
{n="Sample_3",c="Frame",x=0.00586,y=0.38158,w=0.98633,h=0.10965,z=90,order=4,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=90,r=0.14,t=0,bg="#242940"},
{n="Time",c="TextLabel",x=0.01485,y=0.34,w=0.04399,h=0.32,z=91,txt="14:02",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.09802,y=0.34,w=0.03671,h=0.32,z=92,txt="Bolt",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.19703,y=0.34,w=0.24463,h=0.32,z=93,txt="Announce  Sale night in 5 min!",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.9198,y=0.34,w=0.02267,h=0.32,z=94,txt="all",size=16,col="#ffffff",font="M",ax="l",ol=false}}},
{n="Sample_4",c="Frame",x=0.00586,y=0.50439,w=0.98633,h=0.10965,z=95,order=5,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=95,r=0.14,t=0,bg="#2b3048"},
{n="Time",c="TextLabel",x=0.01485,y=0.34,w=0.04347,h=0.32,z=96,txt="13:47",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.09802,y=0.34,w=0.03671,h=0.32,z=97,txt="Bolt",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.19703,y=0.34,w=0.17446,h=0.32,z=98,txt="ResetStat > Zoe  Cash",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.9198,y=0.34,w=0.03411,h=0.32,z=99,txt="this",size=16,col="#ffffff",font="M",ax="l",ol=false}}},
{n="Sample_5",c="Frame",x=0.00586,y=0.62719,w=0.98633,h=0.10965,z=100,order=6,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=100,r=0.14,t=0,bg="#242940"},
{n="Time",c="TextLabel",x=0.01485,y=0.34,w=0.04243,h=0.32,z=101,txt="13:20",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.09802,y=0.34,w=0.03671,h=0.32,z=102,txt="Bolt",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.19703,y=0.34,w=0.17809,h=0.32,z=103,txt="GiveCash > Moon  2Qa",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.9198,y=0.34,w=0.03411,h=0.32,z=104,txt="this",size=16,col="#ffffff",font="M",ax="l",ol=false}}},
{n="Sample_6",c="Frame",x=0.00586,y=0.75,w=0.98633,h=0.10965,z=105,order=7,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=105,r=0.14,t=0,bg="#2b3048"},
{n="Time",c="TextLabel",x=0.01485,y=0.34,w=0.04243,h=0.32,z=106,txt="13:05",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.09802,y=0.34,w=0.03671,h=0.32,z=107,txt="Bolt",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.19703,y=0.34,w=0.15574,h=0.32,z=108,txt="GiveTitle > Zoe  VIP",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.9198,y=0.34,w=0.03411,h=0.32,z=109,txt="this",size=16,col="#ffffff",font="M",ax="l",ol=false}}},
{n="Sample_7",c="Frame",x=0.00586,y=0.87281,w=0.98633,h=0.10965,z=110,order=8,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=110,r=0.14,t=0,bg="#242940"},
{n="Time",c="TextLabel",x=0.01485,y=0.34,w=0.04035,h=0.32,z=111,txt="12:41",size=16,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.09802,y=0.34,w=0.03671,h=0.32,z=112,txt="Bolt",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.19703,y=0.34,w=0.17601,h=0.32,z=113,txt="AdminAbuse  Luck x2",size=16,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.9198,y=0.34,w=0.02267,h=0.32,z=114,txt="all",size=16,col="#ffffff",font="M",ax="l",ol=false}}}}}}},
{n="DangerSection",c="Frame",x=0,y=0,w=1,h=0.88949,z=1,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=1,r=0.0197,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00546,y=0.08485,w=0.98909,h=0.90909,z=2,r=0.015,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00546,y=0.09394,w=0.98909,h=0.9,z=3,img="UI_Admin_Dots",it=0.965,tile={0.015,0.032}},
{n="Rim",c="Frame",x=0.00748,y=0.08727,w=0.98504,h=0.90273,z=4,t=1,r=0.0107,st={"#545b7a",0.0027},sta=0},
{n="Fill_3",c="Frame",x=0.01403,y=0.11212,w=0.1668,h=0.86364,z=27,r=0.0467,t=0,bg="#1a1d2c"},
{n="Fill_4",c="Frame",x=0.81099,y=0.11061,w=0.17615,h=0.86515,z=105,r=0.0487,t=0,bg="#07080c"},
{n="Fill_5",c="Frame",x=0.81372,y=0.11591,w=0.17069,h=0.85455,z=106,r=0.0365,t=0,bg="#232738",bg2="#1c2030"},
{n="Label",c="TextLabel",x=0.86436,y=0.14015,w=0.06941,h=0.03485,z=107,txt="Players",size=23,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label",c="TextLabel",x=0.19564,y=0.12841,w=0.06532,h=0.04318,z=47,txt="Reset",size=28.5,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_2",c="TextLabel",x=0.19564,y=0.19053,w=0.37958,h=0.025,z=48,txt="For Night Owl. Each one asks you to type RESET. No undo.",size=16.5,col="#c9d0e2",font="M",ax="l",ol=false},
{n="ResetList",c="ScrollingFrame",x=0.19065,y=0.23879,w=0.61793,h=0.5103,z=49,grid={0.98234,0.17458,0.01009,0.02138,0.00757,0.01781},template="Sample_Cash",need={"EntryName","ResetItemButton"},k={
{n="Sample_Cash",c="Frame",x=0.00757,y=0.01781,w=0.98234,h=0.17458,z=49,order=1,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=49,r=0.1599,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00308,y=0.04082,w=0.99384,h=0.91837,z=50,r=0.1296,t=0,bg="#2b3048"},
{n="EntryName",c="TextLabel",x=0.02491,y=0.34694,w=0.06109,h=0.30612,z=51,txt="Cash",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="ResetItemButton",c="TextButton",x=0.80303,y=0.15986,w=0.1772,h=0.68027,z=52,k={
{n="Fill",c="Frame",x=-0.01449,y=-0.05,w=1.02899,h=1.1,z=52,r=0.2273,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=53,r=0.2,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.925,z=54,r=0.2162,t=0,bg="#975563",bg2="#702636"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.925,z=55,img="214bdeef",it=0.949,tile={0.1014,0.3784},r=0.2162},
{n="Rim",c="Frame",x=0.01913,y=0.066,w=0.96174,h=0.793,z=56,t=1,r=0.1753,st={"#ffffff",0.0454},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.32192,y=0.2625,w=0.35616,h=0.4,z=57,txt="Reset",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_Speed",c="Frame",x=0.00757,y=0.21378,w=0.98234,h=0.17458,z=58,order=2,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=58,r=0.1599,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00308,y=0.04082,w=0.99384,h=0.91837,z=59,r=0.1296,t=0,bg="#2b3048"},
{n="EntryName",c="TextLabel",x=0.02491,y=0.34694,w=0.07524,h=0.30612,z=60,txt="Speed",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="ResetItemButton",c="TextButton",x=0.80303,y=0.15986,w=0.1772,h=0.68027,z=61,k={
{n="Fill",c="Frame",x=-0.01449,y=-0.05,w=1.02899,h=1.1,z=61,r=0.2273,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=62,r=0.2,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.925,z=63,r=0.2162,t=0,bg="#975563",bg2="#702636"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.925,z=64,img="214bdeef",it=0.949,tile={0.1014,0.3784},r=0.2162},
{n="Rim",c="Frame",x=0.01913,y=0.066,w=0.96174,h=0.793,z=65,t=1,r=0.1753,st={"#ffffff",0.0454},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.32192,y=0.2625,w=0.35616,h=0.4,z=66,txt="Reset",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_BaseLevels",c="Frame",x=0.00757,y=0.40974,w=0.98234,h=0.17458,z=67,order=3,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=67,r=0.1599,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00308,y=0.04082,w=0.99384,h=0.91837,z=68,r=0.1296,t=0,bg="#2b3048"},
{n="EntryName",c="TextLabel",x=0.02491,y=0.34694,w=0.13254,h=0.30612,z=69,txt="Base levels",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="ResetItemButton",c="TextButton",x=0.80303,y=0.15986,w=0.1772,h=0.68027,z=70,k={
{n="Fill",c="Frame",x=-0.01449,y=-0.05,w=1.02899,h=1.1,z=70,r=0.2273,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=71,r=0.2,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.925,z=72,r=0.2162,t=0,bg="#975563",bg2="#702636"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.925,z=73,img="214bdeef",it=0.949,tile={0.1014,0.3784},r=0.2162},
{n="Rim",c="Frame",x=0.01913,y=0.066,w=0.96174,h=0.793,z=74,t=1,r=0.1753,st={"#ffffff",0.0454},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.32192,y=0.2625,w=0.35616,h=0.4,z=75,txt="Reset",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_GivenTitles",c="Frame",x=0.00757,y=0.6057,w=0.98234,h=0.17458,z=76,order=4,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=76,r=0.1599,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00308,y=0.04082,w=0.99384,h=0.91837,z=77,r=0.1296,t=0,bg="#2b3048"},
{n="EntryName",c="TextLabel",x=0.02491,y=0.34694,w=0.13389,h=0.30612,z=78,txt="Given titles",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="ResetItemButton",c="TextButton",x=0.80303,y=0.15986,w=0.1772,h=0.68027,z=79,k={
{n="Fill",c="Frame",x=-0.01449,y=-0.05,w=1.02899,h=1.1,z=79,r=0.2273,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=80,r=0.2,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.925,z=81,r=0.2162,t=0,bg="#975563",bg2="#702636"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.925,z=82,img="214bdeef",it=0.949,tile={0.1014,0.3784},r=0.2162},
{n="Rim",c="Frame",x=0.01913,y=0.066,w=0.96174,h=0.793,z=83,t=1,r=0.1753,st={"#ffffff",0.0454},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.32192,y=0.2625,w=0.35616,h=0.4,z=84,txt="Reset",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_TargetBoosts",c="Frame",x=0.00757,y=0.80166,w=0.98234,h=0.17458,z=85,order=5,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=85,r=0.1599,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00308,y=0.04082,w=0.99384,h=0.91837,z=86,r=0.1296,t=0,bg="#2b3048"},
{n="EntryName",c="TextLabel",x=0.02491,y=0.34694,w=0.1622,h=0.30612,z=87,txt="Target boosts",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="ResetItemButton",c="TextButton",x=0.80303,y=0.15986,w=0.1772,h=0.68027,z=88,k={
{n="Fill",c="Frame",x=-0.01449,y=-0.05,w=1.02899,h=1.1,z=88,r=0.2273,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=89,r=0.2,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.925,z=90,r=0.2162,t=0,bg="#975563",bg2="#702636"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.925,z=91,img="214bdeef",it=0.949,tile={0.1014,0.3784},r=0.2162},
{n="Rim",c="Frame",x=0.01913,y=0.066,w=0.96174,h=0.793,z=92,t=1,r=0.1753,st={"#ffffff",0.0454},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.32192,y=0.2625,w=0.35616,h=0.4,z=93,txt="Reset",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="Fill",c="Frame",x=0.19719,y=0.76667,w=0.60327,h=0.00379,z=94,r=0.4,t=0,bg="#7d2233"},
{n="Fill_2",c="Frame",x=0.19532,y=0.80242,w=0.60701,h=0.14667,z=95,r=0.1033,t=0,bg="#e8324f"},
{n="Fill_3",c="Frame",x=0.19719,y=0.80606,w=0.60327,h=0.13939,z=96,r=0.087,t=0,bg="#2a0c15"},
{n="Label_3",c="TextLabel",x=0.21044,y=0.83409,w=0.12424,h=0.03485,z=97,txt="Whole profile",size=23,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_4",c="TextLabel",x=0.21044,y=0.89091,w=0.25355,h=0.02424,z=98,txt="Everything goes back to a new account.",size=16,col="#ff9aa6",font="M",ax="l",ol=false},
{n="ResetRow",c="Frame",x=0.61107,y=0.83333,w=0.17771,h=0.08485,z=99,k={
{n="ResetProfileButton",c="TextButton",x=0,y=0,w=1,h=1,z=99,k={
{n="Fill",c="Frame",x=-0.00877,y=-0.03571,w=1.01754,h=1.07143,z=99,r=0.1667,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=100,r=0.1429,t=0,bg="#741928"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=101,r=0.152,t=0,bg="#ed5b72",bg2="#d12d47"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=102,img="214bdeef",it=0.949,tile={0.0614,0.266},r=0.152},
{n="Rim",c="Frame",x=0.01411,y=0.05743,w=0.97179,h=0.82514,z=103,t=1,r=0.1079,st={"#ffffff",0.0436},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.32544,y=0.30929,w=0.34912,h=0.32143,z=104,txt="Reset all",size=18,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="TeleportSection",c="Frame",x=0,y=0,w=1,h=0.88949,z=1,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=1,r=0.0197,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00546,y=0.08485,w=0.98909,h=0.90909,z=2,r=0.015,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00546,y=0.09394,w=0.98909,h=0.9,z=3,img="UI_Admin_Dots",it=0.965,tile={0.015,0.032}},
{n="Rim",c="Frame",x=0.00748,y=0.08727,w=0.98504,h=0.90273,z=4,t=1,r=0.0107,st={"#545b7a",0.0027},sta=0},
{n="Fill_3",c="Frame",x=0.01403,y=0.11212,w=0.1668,h=0.86364,z=27,r=0.0467,t=0,bg="#1a1d2c"},
{n="Fill_4",c="Frame",x=0.81099,y=0.11061,w=0.17615,h=0.86515,z=121,r=0.0487,t=0,bg="#07080c"},
{n="Fill_5",c="Frame",x=0.81372,y=0.11591,w=0.17069,h=0.85455,z=122,r=0.0365,t=0,bg="#232738",bg2="#1c2030"},
{n="Label",c="TextLabel",x=0.86436,y=0.14015,w=0.06941,h=0.03485,z=123,txt="Players",size=23,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label",c="TextLabel",x=0.19564,y=0.12841,w=0.07227,h=0.04318,z=47,txt="Player",size=28.5,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_2",c="TextLabel",x=0.19564,y=0.19053,w=0.17703,h=0.025,z=48,txt="For the player on the right.",size=16.5,col="#c9d0e2",font="M",ax="l",ol=false},
{n="ZoneList",c="ScrollingFrame",x=0.19252,y=0.34242,w=0.61029,h=0.45455,z=71,grid={0.23499,0.45333,0.01405,0.04667,0.00766,0.02},template="Sample_SafeZone",need={"EntryName","Selected"},k={
{n="Sample_SafeZone",c="TextButton",x=0.00766,y=0.02,w=0.23499,h=0.45333,z=71,order=1,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.01471,w=1.02174,h=1.02941,z=71,r=0.0643,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=72,r=0.0515,t=0,bg="#343948"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=73,r=0.0548,t=0,bg="#858ea5",bg2="#5d6781"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=74,img="214bdeef",it=0.949,tile={0.0761,0.1095},r=0.0548},
{n="Rim",c="Frame",x=0.03313,y=0.04482,w=0.93374,h=0.85035,z=75,t=1,r=0.0095,st={"#ffffff",0.0423},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.27174,y=0.08824,w=0.45652,h=0.54412,z=76,img="UI_Admin_Teleport",fit=true},
{n="EntryName",c="TextLabel",x=0.23947,y=0.72426,w=0.52106,h=0.13971,z=77,txt="Safe zone",size=19,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Zone1",c="TextButton",x=0.2567,y=0.02,w=0.23499,h=0.45333,z=78,order=2,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.01471,w=1.02174,h=1.02941,z=78,r=0.0643,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=79,r=0.0515,t=0,bg="#643310"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=80,r=0.0548,t=0,bg="#d4854c",bg2="#b55c1c"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=81,img="214bdeef",it=0.949,tile={0.0761,0.1095},r=0.0548},
{n="Rim",c="Frame",x=0.03313,y=0.04482,w=0.93374,h=0.85035,z=82,t=1,r=0.0095,st={"#ffffff",0.0423},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.27174,y=0.08824,w=0.45652,h=0.54412,z=83,img="item:ICON_Z1_Donut",fit=true},
{n="EntryName",c="TextLabel",x=0.32649,y=0.72426,w=0.34701,h=0.13971,z=84,txt="Zone 1",size=19,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Zone2",c="TextButton",x=0.50575,y=0.02,w=0.23499,h=0.45333,z=85,order=3,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.01471,w=1.02174,h=1.02941,z=85,r=0.0643,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=86,r=0.0515,t=0,bg="#15406b"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=87,r=0.0548,t=0,bg="#5599de",bg2="#2672c1"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=88,img="214bdeef",it=0.949,tile={0.0761,0.1095},r=0.0548},
{n="Rim",c="Frame",x=0.03313,y=0.04482,w=0.93374,h=0.85035,z=89,t=1,r=0.0095,st={"#ffffff",0.0423},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.27174,y=0.08824,w=0.45652,h=0.54412,z=90,img="UI_Icon_Zone2",fit=true},
{n="EntryName",c="TextLabel",x=0.31793,y=0.72426,w=0.36413,h=0.13971,z=91,txt="Zone 2",size=19,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Zone3",c="TextButton",x=0.75479,y=0.02,w=0.23499,h=0.45333,z=92,order=4,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.01471,w=1.02174,h=1.02941,z=92,r=0.0643,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=93,r=0.0515,t=0,bg="#641e25"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=94,r=0.0548,t=0,bg="#d2626e",bg2="#b33543"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=95,img="214bdeef",it=0.949,tile={0.0761,0.1095},r=0.0548},
{n="Rim",c="Frame",x=0.03313,y=0.04482,w=0.93374,h=0.85035,z=96,t=1,r=0.0095,st={"#ffffff",0.0423},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.27174,y=0.08824,w=0.45652,h=0.54412,z=97,img="UI_Icon_Zone3",fit=true},
{n="EntryName",c="TextLabel",x=0.31793,y=0.72426,w=0.36413,h=0.13971,z=98,txt="Zone 3",size=19,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Zone4",c="TextButton",x=0.00766,y=0.52,w=0.23499,h=0.45333,z=99,order=5,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.01471,w=1.02174,h=1.02941,z=99,r=0.0643,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=100,r=0.0515,t=0,bg="#50381e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=101,r=0.0548,t=0,bg="#b38d63",bg2="#906636"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=102,img="214bdeef",it=0.949,tile={0.0761,0.1095},r=0.0548},
{n="Rim",c="Frame",x=0.03313,y=0.04482,w=0.93374,h=0.85035,z=103,t=1,r=0.0095,st={"#ffffff",0.0423},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.27174,y=0.08824,w=0.45652,h=0.54412,z=104,img="UI_Icon_Zone4",fit=true},
{n="EntryName",c="TextLabel",x=0.31223,y=0.72426,w=0.37554,h=0.13971,z=105,txt="Zone 4",size=19,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Zone5",c="TextButton",x=0.2567,y=0.52,w=0.23499,h=0.45333,z=106,order=6,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.01471,w=1.02174,h=1.02941,z=106,r=0.0643,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=107,r=0.0515,t=0,bg="#392a6c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=108,r=0.0548,t=0,bg="#8e76e0",bg2="#674cc2"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=109,img="214bdeef",it=0.949,tile={0.0761,0.1095},r=0.0548},
{n="Rim",c="Frame",x=0.03313,y=0.04482,w=0.93374,h=0.85035,z=110,t=1,r=0.0095,st={"#ffffff",0.0423},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.27174,y=0.08824,w=0.45652,h=0.54412,z=111,img="UI_Icon_Zone5",fit=true},
{n="EntryName",c="TextLabel",x=0.31793,y=0.72426,w=0.36413,h=0.13971,z=112,txt="Zone 5",size=19,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Zone6",c="TextButton",x=0.50575,y=0.52,w=0.23499,h=0.45333,z=113,order=7,sample=true,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.01471,w=1.02174,h=1.02941,z=113,r=0.0643,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=114,r=0.0515,t=0,bg="#104f47"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=115,r=0.0548,t=0,bg="#4cb1a5",bg2="#1c8e80"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=116,img="214bdeef",it=0.949,tile={0.0761,0.1095},r=0.0548},
{n="Rim",c="Frame",x=0.03313,y=0.04482,w=0.93374,h=0.85035,z=117,t=1,r=0.0095,st={"#ffffff",0.0423},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.27174,y=0.08824,w=0.45652,h=0.54412,z=118,img="UI_Icon_Zone6",fit=true},
{n="EntryName",c="TextLabel",x=0.31508,y=0.72426,w=0.36984,h=0.13971,z=119,txt="Zone 6",size=19,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Label_3",c="TextLabel",x=0.19564,y=0.83939,w=0.17784,h=0.02424,z=120,txt="One click sends them there.",size=16,col="#c9d0e2",font="M",ax="l",ol=false}}},
{n="TitlesSection",c="Frame",x=0,y=0,w=1,h=0.88949,z=1,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=1,r=0.0197,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00546,y=0.08485,w=0.98909,h=0.90909,z=2,r=0.015,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00546,y=0.09394,w=0.98909,h=0.9,z=3,img="UI_Admin_Dots",it=0.965,tile={0.015,0.032}},
{n="Rim",c="Frame",x=0.00748,y=0.08727,w=0.98504,h=0.90273,z=4,t=1,r=0.0107,st={"#545b7a",0.0027},sta=0},
{n="Fill_3",c="Frame",x=0.01403,y=0.11212,w=0.1668,h=0.86364,z=27,r=0.0467,t=0,bg="#1a1d2c"},
{n="Fill_4",c="Frame",x=0.81099,y=0.11061,w=0.17615,h=0.86515,z=114,r=0.0487,t=0,bg="#07080c"},
{n="Fill_5",c="Frame",x=0.81372,y=0.11591,w=0.17069,h=0.85455,z=115,r=0.0365,t=0,bg="#232738",bg2="#1c2030"},
{n="Label",c="TextLabel",x=0.86436,y=0.14015,w=0.06941,h=0.03485,z=116,txt="Players",size=23,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label",c="TextLabel",x=0.19564,y=0.12841,w=0.07227,h=0.04318,z=47,txt="Player",size=28.5,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_2",c="TextLabel",x=0.19564,y=0.19053,w=0.17703,h=0.025,z=48,txt="For the player on the right.",size=16.5,col="#c9d0e2",font="M",ax="l",ol=false},
{n="TitleOwnerButton",c="TextButton",x=0.19719,y=0.35152,w=0.14341,h=0.24242,z=71,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.0125,w=1.02174,h=1.025,z=71,r=0.0549,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=72,r=0.0437,t=0,bg="#6a4e0a"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=73,r=0.0465,t=0,bg="#ddb043",bg2="#bf8c12"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=74,img="214bdeef",it=0.949,tile={0.0761,0.0931},r=0.0465},
{n="Rim",c="Frame",x=0.03783,y=0.0435,w=0.92435,h=0.853,z=75,t=1,r=0.0018,st={"#ffffff",0.0422},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.27174,y=0.0875,w=0.45652,h=0.525,z=76,img="UI_Admin_Titles",fit=true},
{n="Label",c="TextLabel",x=0.27514,y=0.75,w=0.44973,h=0.125,z=77,txt="OWNER",size=20,col="#ffffff",font="M",ax="c",ol=true}}},
{n="TitleOgButton",c="TextButton",x=0.34918,y=0.35152,w=0.14341,h=0.24242,z=78,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.0125,w=1.02174,h=1.025,z=78,r=0.0549,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=79,r=0.0437,t=0,bg="#422b76"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=80,r=0.0465,t=0,bg="#9d78f0",bg2="#774dd4"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=81,img="214bdeef",it=0.949,tile={0.0761,0.0931},r=0.0465},
{n="Rim",c="Frame",x=0.03783,y=0.0435,w=0.92435,h=0.853,z=82,t=1,r=0.0018,st={"#ffffff",0.0422},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.27174,y=0.0875,w=0.45652,h=0.525,z=83,img="42d764a9",fit=true},
{n="Label",c="TextLabel",x=0.40781,y=0.75,w=0.18437,h=0.125,z=84,txt="OG",size=20,col="#ffffff",font="M",ax="c",ol=true}}},
{n="TitleTesterButton",c="TextButton",x=0.50117,y=0.35152,w=0.14341,h=0.24242,z=85,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.0125,w=1.02174,h=1.025,z=85,r=0.0549,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=86,r=0.0437,t=0,bg="#183e74"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=87,r=0.0465,t=0,bg="#5995ed",bg2="#2a6fd1"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=88,img="214bdeef",it=0.949,tile={0.0761,0.0931},r=0.0465},
{n="Rim",c="Frame",x=0.03783,y=0.0435,w=0.92435,h=0.853,z=89,t=1,r=0.0018,st={"#ffffff",0.0422},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.27174,y=0.0875,w=0.45652,h=0.525,z=90,img="677fb272",fit=true},
{n="Label",c="TextLabel",x=0.28512,y=0.75,w=0.42976,h=0.125,z=91,txt="TESTER",size=20,col="#ffffff",font="M",ax="c",ol=true},
{n="Selected",c="Frame",x=0.02989,y=0.025,w=0.94837,h=0.92188,z=92,k={
{n="Ring",c="Frame",x=0,y=0.01017,w=0.9914,h=0.98983,z=92,t=1,r=0.0137,st={"#ffffff",0.0205},sta=0},
{n="Check",c="ImageLabel",x=0.851,y=0,w=0.149,h=0.16217,z=93,img="1cdc016f",fit=true}}}}},
{n="TitleVipButton",c="TextButton",x=0.65316,y=0.35152,w=0.14341,h=0.24242,z=94,k={
{n="Fill",c="Frame",x=-0.01087,y=-0.0125,w=1.02174,h=1.025,z=94,r=0.0549,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=95,r=0.0437,t=0,bg="#68205f"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=96,r=0.0465,t=0,bg="#d965cb",bg2="#ba39ab"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=97,img="214bdeef",it=0.949,tile={0.0761,0.0931},r=0.0465},
{n="Rim",c="Frame",x=0.03783,y=0.0435,w=0.92435,h=0.853,z=98,t=1,r=0.0018,st={"#ffffff",0.0422},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.27174,y=0.0875,w=0.45652,h=0.525,z=99,img="9beff004",fit=true},
{n="Label",c="TextLabel",x=0.39497,y=0.75,w=0.21005,h=0.125,z=100,txt="VIP",size=20,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label_3",c="TextLabel",x=0.43323,y=0.64091,w=0.1312,h=0.02727,z=101,txt="Night Owl has: VIP",size=18,col="#c9d0e2",font="M",ax="c",ol=false},
{n="GiveTitleButton",c="TextButton",x=0.19719,y=0.71515,w=0.36165,h=0.09091,z=102,k={
{n="Fill",c="Frame",x=-0.00431,y=-0.03333,w=1.00862,h=1.06667,z=102,r=0.1562,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=103,r=0.1333,t=0,bg="#1c5f17"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=104,r=0.1418,t=0,bg="#60cb58",bg2="#32ab29"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=105,img="214bdeef",it=0.949,tile={0.0302,0.2482},r=0.1418},
{n="Rim",c="Frame",x=0.00724,y=0.056,w=0.98552,h=0.828,z=106,t=1,r=0.0974,st={"#ffffff",0.0435},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.25525,y=0.29917,w=0.48949,h=0.34167,z=107,txt="Give title to Night Owl",size=20.5,col="#ffffff",font="M",ax="c",ol=true}}},
{n="RemoveTitleButton",c="TextButton",x=0.56976,y=0.71515,w=0.23071,h=0.09091,z=108,k={
{n="Fill",c="Frame",x=-0.00676,y=-0.03333,w=1.01351,h=1.06667,z=108,r=0.1562,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=109,r=0.1333,t=0,bg="#4c0e19"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=110,r=0.1418,t=0,bg="#ad495b",bg2="#89182d"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=111,img="214bdeef",it=0.949,tile={0.0473,0.2482},r=0.1418},
{n="Rim",c="Frame",x=0.01135,y=0.056,w=0.9773,h=0.828,z=112,t=1,r=0.0974,st={"#ffffff",0.0435},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.27774,y=0.29917,w=0.44451,h=0.34167,z=113,txt="Remove title",size=20.5,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="BaseSection",c="Frame",x=0,y=0,w=1,h=0.88949,z=1,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=1,r=0.0197,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00546,y=0.08485,w=0.98909,h=0.90909,z=2,r=0.015,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00546,y=0.09394,w=0.98909,h=0.9,z=3,img="UI_Admin_Dots",it=0.965,tile={0.015,0.032}},
{n="Rim",c="Frame",x=0.00748,y=0.08727,w=0.98504,h=0.90273,z=4,t=1,r=0.0107,st={"#545b7a",0.0027},sta=0},
{n="Fill_3",c="Frame",x=0.01403,y=0.11212,w=0.1668,h=0.86364,z=27,r=0.0467,t=0,bg="#1a1d2c"},
{n="Fill_4",c="Frame",x=0.81099,y=0.11061,w=0.17615,h=0.86515,z=111,r=0.0487,t=0,bg="#07080c"},
{n="Fill_5",c="Frame",x=0.81372,y=0.11591,w=0.17069,h=0.85455,z=112,r=0.0365,t=0,bg="#232738",bg2="#1c2030"},
{n="Label",c="TextLabel",x=0.86436,y=0.14015,w=0.06941,h=0.03485,z=113,txt="Players",size=23,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label",c="TextLabel",x=0.19564,y=0.12841,w=0.07227,h=0.04318,z=47,txt="Player",size=28.5,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_2",c="TextLabel",x=0.19564,y=0.19053,w=0.17703,h=0.025,z=48,txt="For the player on the right.",size=16.5,col="#c9d0e2",font="M",ax="l",ol=false},
{n="TreadmillRow",c="Frame",x=0.19719,y=0.35152,w=0.60327,h=0.12121,z=71,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=71,r=0.125,t=0,bg="#2b3048"},
{n="Label",c="TextLabel",x=0.02713,y=0.3625,w=0.13676,h=0.275,z=72,txt="Treadmill",size=22,col="#ffffff",font="M",ax="l",ol=true},
{n="TreadmillLevelLabel",c="TextLabel",x=0.75946,y=0.375,w=0.09606,h=0.25,z=73,txt="Level 3",size=20,col="#ffffff",font="M",ax="c",ol=true},
{n="TreadmillMinusButton",c="TextButton",x=0.63178,y=0.175,w=0.06718,h=0.65,z=74,k={
{n="Fill",c="Frame",x=-0.03846,y=-0.03846,w=1.07692,h=1.07692,z=74,r=0.1964,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=75,r=0.1731,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.96154,z=76,r=0.18,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.05908,y=0.05908,w=0.88185,h=0.84338,z=77,t=1,r=0.1397,st={"#ffffff",0.0427},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.36563,y=0.21154,w=0.26875,h=0.53846,z=78,txt="-",size=28,col="#ffffff",font="M",ax="c",ol=true}}},
{n="TreadmillPlusButton",c="TextButton",x=0.91344,y=0.175,w=0.06718,h=0.65,z=79,k={
{n="Fill",c="Frame",x=-0.03846,y=-0.03846,w=1.07692,h=1.07692,z=79,r=0.1964,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=80,r=0.1731,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.96154,z=81,r=0.18,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.05908,y=0.05908,w=0.88185,h=0.84338,z=82,t=1,r=0.1397,st={"#ffffff",0.0427},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.3101,y=0.21154,w=0.37981,h=0.53846,z=83,txt="+",size=28,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="ShopLevelRow",c="Frame",x=0.19719,y=0.49091,w=0.60327,h=0.12121,z=84,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=84,r=0.125,t=0,bg="#2b3048"},
{n="Label",c="TextLabel",x=0.02713,y=0.3625,w=0.15032,h=0.275,z=85,txt="Shop level",size=22,col="#ffffff",font="M",ax="l",ol=true},
{n="ShopLevelLevelLabel",c="TextLabel",x=0.75912,y=0.375,w=0.09674,h=0.25,z=86,txt="Level 5",size=20,col="#ffffff",font="M",ax="c",ol=true},
{n="ShopLevelMinusButton",c="TextButton",x=0.63178,y=0.175,w=0.06718,h=0.65,z=87,k={
{n="Fill",c="Frame",x=-0.03846,y=-0.03846,w=1.07692,h=1.07692,z=87,r=0.1964,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=88,r=0.1731,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.96154,z=89,r=0.18,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.05908,y=0.05908,w=0.88185,h=0.84338,z=90,t=1,r=0.1397,st={"#ffffff",0.0427},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.36563,y=0.21154,w=0.26875,h=0.53846,z=91,txt="-",size=28,col="#ffffff",font="M",ax="c",ol=true}}},
{n="ShopLevelPlusButton",c="TextButton",x=0.91344,y=0.175,w=0.06718,h=0.65,z=92,k={
{n="Fill",c="Frame",x=-0.03846,y=-0.03846,w=1.07692,h=1.07692,z=92,r=0.1964,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=93,r=0.1731,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.96154,z=94,r=0.18,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.05908,y=0.05908,w=0.88185,h=0.84338,z=95,t=1,r=0.1397,st={"#ffffff",0.0427},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.3101,y=0.21154,w=0.37981,h=0.53846,z=96,txt="+",size=28,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="RayonsRow",c="Frame",x=0.19719,y=0.6303,w=0.60327,h=0.12121,z=97,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=97,r=0.125,t=0,bg="#2b3048"},
{n="Label",c="TextLabel",x=0.02713,y=0.3625,w=0.11302,h=0.275,z=98,txt="Shelves",size=22,col="#ffffff",font="M",ax="l",ol=true},
{n="RayonsLevelLabel",c="TextLabel",x=0.75946,y=0.375,w=0.09606,h=0.25,z=99,txt="Level 2",size=20,col="#ffffff",font="M",ax="c",ol=true},
{n="RayonsMinusButton",c="TextButton",x=0.63178,y=0.175,w=0.06718,h=0.65,z=100,k={
{n="Fill",c="Frame",x=-0.03846,y=-0.03846,w=1.07692,h=1.07692,z=100,r=0.1964,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=101,r=0.1731,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.96154,z=102,r=0.18,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.05908,y=0.05908,w=0.88185,h=0.84338,z=103,t=1,r=0.1397,st={"#ffffff",0.0427},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.36563,y=0.21154,w=0.26875,h=0.53846,z=104,txt="-",size=28,col="#ffffff",font="M",ax="c",ol=true}}},
{n="RayonsPlusButton",c="TextButton",x=0.91344,y=0.175,w=0.06718,h=0.65,z=105,k={
{n="Fill",c="Frame",x=-0.03846,y=-0.03846,w=1.07692,h=1.07692,z=105,r=0.1964,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=106,r=0.1731,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.96154,z=107,r=0.18,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.05908,y=0.05908,w=0.88185,h=0.84338,z=108,t=1,r=0.1397,st={"#ffffff",0.0427},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.3101,y=0.21154,w=0.37981,h=0.53846,z=109,txt="+",size=28,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Label_3",c="TextLabel",x=0.19564,y=0.78485,w=0.2339,h=0.02424,z=110,txt="Changes the level of their shop base.",size=16,col="#c9d0e2",font="M",ax="l",ol=false}}},
{n="TargetSection",c="Frame",x=0.81808,y=0.16658,w=0.16196,h=0.67763,z=178,vis=false,k={
{n="PlayerList",c="ScrollingFrame",x=-0.02887,y=-0.01193,w=1.06737,h=1.02784,z=178,grid={0.93688,0.137,0.03607,0,0.02705,0.01161},template="Sample_130",need={"EntryName","Selected"},k={
{n="Sample_130",c="TextButton",x=0.02705,y=0.01161,w=0.93688,h=0.08669,z=178,order=1,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=178,r=0.2098,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01155,y=0.05357,w=0.9769,h=0.89286,z=179,r=0.175,t=0,bg="#161927"},
{n="EntryName",c="TextLabel",x=0.0693,y=0.32143,w=0.35022,h=0.35714,z=180,txt="Search...",size=16,col="#8e95ad",font="M",ax="l",ol=false}}},
{n="Sample_182",c="TextButton",x=0.02705,y=0.11223,w=0.93688,h=0.137,z=181,order=2,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=181,r=0.1328,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01155,y=0.0339,w=0.9769,h=0.9322,z=182,r=0.1061,t=0,bg="#2b3048"},
{n="Avatar",c="ImageLabel",x=0.05486,y=0.23164,w=0.18287,h=0.53672,z=183,bg="#5b8def",r=0.5,img=""},
{n="EntryName",c="TextLabel",x=0.27141,y=0.25989,w=0.17842,h=0.22599,z=184,txt="Bolt",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="UserLabel",c="TextLabel",x=0.27141,y=0.58121,w=0.51696,h=0.2048,z=185,txt="@Bolt_7  (you)",size=14.5,col="#c9d0e2",font="M",ax="l",ol=false}}},
{n="Sample_258",c="TextButton",x=0.02705,y=0.25929,w=0.93688,h=0.137,z=186,order=3,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=186,r=0.1328,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01155,y=0.0339,w=0.9769,h=0.9322,z=187,r=0.1061,t=0,bg="#2b3048"},
{n="Selected",c="Frame",x=0.02599,y=0.07627,w=0.94803,h=0.84746,z=188,k={
{n="Ring",c="Frame",x=0,y=0,w=1,h=1,z=188,t=1,r=0.0667,st={"#43e052",0.05},sta=0}}},
{n="Avatar",c="ImageLabel",x=0.05486,y=0.23164,w=0.18287,h=0.53672,z=189,bg="#35b37e",r=0.5,img=""},
{n="EntryName",c="TextLabel",x=0.27141,y=0.25989,w=0.4058,h=0.22599,z=190,txt="Night Owl",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="UserLabel",c="TextLabel",x=0.27141,y=0.58121,w=0.48665,h=0.2048,z=191,txt="@NightOwl_9",size=14.5,col="#c9d0e2",font="M",ax="l",ol=false}}},
{n="Sample_334",c="TextButton",x=0.02705,y=0.40635,w=0.93688,h=0.137,z=192,order=4,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=192,r=0.1328,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01155,y=0.0339,w=0.9769,h=0.9322,z=193,r=0.1061,t=0,bg="#2b3048"},
{n="Avatar",c="ImageLabel",x=0.05486,y=0.23164,w=0.18287,h=0.53672,z=194,bg="#b36be0",r=0.5,img=""},
{n="EntryName",c="TextLabel",x=0.27141,y=0.25989,w=0.234,h=0.22599,z=195,txt="Moon",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="UserLabel",c="TextLabel",x=0.27141,y=0.58121,w=0.34769,h=0.2048,z=196,txt="@Moon_3",size=14.5,col="#c9d0e2",font="M",ax="l",ol=false}}},
{n="Sample_410",c="TextButton",x=0.02705,y=0.55341,w=0.93688,h=0.137,z=197,order=5,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=197,r=0.1328,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01155,y=0.0339,w=0.9769,h=0.9322,z=198,r=0.1061,t=0,bg="#2b3048"},
{n="Avatar",c="ImageLabel",x=0.05486,y=0.23164,w=0.18287,h=0.53672,z=199,bg="#ef8a3c",r=0.5,img=""},
{n="EntryName",c="TextLabel",x=0.27141,y=0.25989,w=0.3679,h=0.22599,z=200,txt="Pixel Fox",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="UserLabel",c="TextLabel",x=0.27141,y=0.58121,w=0.37801,h=0.2048,z=201,txt="@PixelFox",size=14.5,col="#c9d0e2",font="M",ax="l",ol=false}}},
{n="Sample_486",c="TextButton",x=0.02705,y=0.70046,w=0.93688,h=0.137,z=202,order=6,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=202,r=0.1328,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01155,y=0.0339,w=0.9769,h=0.9322,z=203,r=0.1061,t=0,bg="#2b3048"},
{n="Avatar",c="ImageLabel",x=0.05486,y=0.23164,w=0.18287,h=0.53672,z=204,bg="#e85d75",r=0.5,img=""},
{n="EntryName",c="TextLabel",x=0.27141,y=0.25989,w=0.41085,h=0.22599,z=205,txt="Speedy Jo",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="UserLabel",c="TextLabel",x=0.27141,y=0.58121,w=0.4159,h=0.2048,z=206,txt="@SpeedyJo",size=14.5,col="#c9d0e2",font="M",ax="l",ol=false}}},
{n="Sample_562",c="TextButton",x=0.02705,y=0.84752,w=0.93688,h=0.137,z=207,order=7,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=207,r=0.1328,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01155,y=0.0339,w=0.9769,h=0.9322,z=208,r=0.1061,t=0,bg="#2b3048"},
{n="Avatar",c="ImageLabel",x=0.05486,y=0.23164,w=0.18287,h=0.53672,z=209,bg="#2fb4c8",r=0.5,img=""},
{n="EntryName",c="TextLabel",x=0.27141,y=0.25989,w=0.16073,h=0.22599,z=210,txt="Zoe",size=16,col="#ffffff",font="M",ax="l",ol=true},
{n="UserLabel",c="TextLabel",x=0.27141,y=0.58121,w=0.28705,h=0.2048,z=211,txt="@Zoe_9",size=14.5,col="#c9d0e2",font="M",ax="l",ol=false}}}}}}},
{n="PlayerSubTabs",c="Frame",x=0.19719,y=0.21833,w=0.60327,h=0.06469,z=950,vis=false,k={
{n="SubMoneyButton",c="TextButton",x=0,y=0,w=0.24031,h=1,z=950,page="StatsSection",k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.1667,t=0,st={"#07080c",0.0417}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.1667,t=0,st={"#ffffff",0.0417},vis=true},
{n="Label",c="TextLabel",x=0,y=0.3125,w=1,h=0.375,z=3,txt="Money",size=18,col="#ffffff",font="M",ax="c",ol=true}}},
{n="SubTeleportButton",c="TextButton",x=0.25323,y=0,w=0.24031,h=1,z=951,page="TeleportSection",k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.1667,t=0,st={"#07080c",0.0417}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.1667,t=0,st={"#ffffff",0.0417},vis=false},
{n="Label",c="TextLabel",x=0,y=0.3125,w=1,h=0.375,z=3,txt="Teleport",size=18,col="#ffffff",font="M",ax="c",ol=true}}},
{n="SubTitlesButton",c="TextButton",x=0.50646,y=0,w=0.24031,h=1,z=952,page="TitlesSection",k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.1667,t=0,st={"#07080c",0.0417}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.1667,t=0,st={"#ffffff",0.0417},vis=false},
{n="Label",c="TextLabel",x=0,y=0.3125,w=1,h=0.375,z=3,txt="Titles",size=18,col="#ffffff",font="M",ax="c",ol=true}}},
{n="SubBaseButton",c="TextButton",x=0.75969,y=0,w=0.24031,h=1,z=953,page="BaseSection",k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.1667,t=0,st={"#07080c",0.0417}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.1667,t=0,st={"#ffffff",0.0417},vis=false},
{n="Label",c="TextLabel",x=0,y=0.3125,w=1,h=0.375,z=3,txt="Base",size=18,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="Header",c="Frame",x=-0.00314,y=-0.00539,w=1.00627,h=0.09973,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=5,r=0.1757,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00312,y=0.05405,w=0.99376,h=0.89189,z=6,r=0.1364,t=0,bg="#FF6A80",bg2="#D22541"},
{n="Dots",c="ImageLabel",x=0.00312,y=0.05405,w=0.99376,h=0.89189,z=7,img="UI_Admin_Dots",it=0.937,tile={0.0149,0.2879}},
{n="Stripes",c="ImageLabel",x=0.36945,y=0.10811,w=0.4053,h=0.78378,z=8,img="UI_Admin_Stripes_58"},
{n="Rim",c="Frame",x=0.0067,y=0.11622,w=0.98659,h=0.76757,z=9,t=1,r=0.0951,st={"#ffffff",0.0458},fade={0.725,0.157}},
{n="Icon",c="ImageLabel",x=0.01403,y=0.14865,w=0.04209,h=0.7027,z=10,img="9beff004",fit=true},
{n="Title",c="TextLabel",x=0.0608,y=0.31081,w=0.15861,h=0.40541,z=11,txt="ADMIN PANEL",size=30,col="#ffffff",font="L",ax="l",ol=true},
{n="Fill_3",c="Frame",x=0.72299,y=0.21081,w=0.07857,h=0.56486,z=12,r=0.201,t=0,bg="#07080c"},
{n="Fill_4",c="Frame",x=0.72486,y=0.24324,w=0.07482,h=0.5,z=13,r=0.1622,t=0,bg="#4d0c1a"},
{n="ContextBar",c="Frame",x=0.74537,y=0.37162,w=0.03381,h=0.25676,z=14,k={
{n="EnvChip",c="TextLabel",x=0,y=0,w=1,h=1,z=14,txt="DEV",size=19,col="#ffffff",font="M",ax="c",ol=true}}},
{n="RoleChip",c="TextButton",x=0.81372,y=0.22973,w=0.12003,h=0.52703,z=15,k={
{n="Fill",c="Frame",x=-0.01299,y=-0.05128,w=1.02597,h=1.10256,z=15,r=0.186,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=16,r=0.1538,t=0,bg="#7a590d"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.92308,z=17,r=0.1667,t=0,bg="#f7c148",bg2="#dca017"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.92308,z=18,img="214bdeef",it=0.949,tile={0.0909,0.3889},r=0.1667},
{n="Rim",c="Frame",x=0.01691,y=0.06677,w=0.96618,h=0.78954,z=19,t=1,r=0.1168,st={"#ffffff",0.0456},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.24497,y=0.21795,w=0.51006,h=0.48718,z=20,txt="OWNER",size=19,col="#ffffff",font="M",ax="c",ol=true}}},
{n="CloseButton",c="TextButton",x=0.94934,y=0.17568,w=0.03819,h=0.64865,z=21,k={
{n="Fill",c="Frame",x=-0.04082,y=-0.04167,w=1.08163,h=1.08333,z=21,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=22,r=0.1458,t=0,bg="#741928"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=23,r=0.1556,t=0,bg="#ed5b72",bg2="#d12d47"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=24,img="214bdeef",it=0.949,tile={0.2857,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.05976,y=0.061,w=0.88049,h=0.8155,z=25,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.27168,y=0.19792,w=0.45663,h=0.58333,z=26,txt="X",size=28,col="#ffffff",font="L",ax="c",ol=true}}}}},
{n="ResetConfirm",c="Frame",x=0.00235,y=0.08895,w=0.99529,h=0.79784,z=10,vis=false,k={
{n="ConfirmPanel",c="Frame",x=0.29236,y=0.32264,w=0.4145,h=0.39865,z=143,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=143,r=0.0508,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.0057,y=0.01271,w=0.98859,h=0.97458,z=144,r=0.0391,t=0,bg="#2d3249",bg2="#232738"},
{n="Rim",c="Frame",x=0.01065,y=0.02373,w=0.97871,h=0.95254,z=145,t=1,r=0.0285,st={"#7b83a6",0.0071},sta=0},
{n="ConfirmText",c="TextLabel",x=0.24268,y=0.09746,w=0.51464,h=0.10169,z=146,txt="Reset all of Night Owl?",size=24,col="#ffffff",font="M",ax="c",ol=true},
{n="Label",c="TextLabel",x=0.20575,y=0.25212,w=0.5885,h=0.06356,z=147,txt="Type RESET to confirm. There is no undo.",size=15,col="#ff9aa6",font="M",ax="c",ol=false},
{n="ConfirmBox",c="TextBox",x=0.05133,y=0.37712,w=0.89734,h=0.19492,z=548,ph="RESET",size=17,pad={0.0297,0.269},tall=false},
{n="CancelButton",c="TextButton",x=0.05133,y=0.69915,w=0.43726,h=0.21186,z=151,k={
{n="Fill",c="Frame",x=-0.0087,y=-0.04,w=1.01739,h=1.08,z=151,r=0.1852,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=152,r=0.16,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=153,r=0.1702,t=0,bg="#626679",bg2="#353a4f"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=154,img="214bdeef",it=0.949,tile={0.0609,0.2979},r=0.1702},
{n="Rim",c="Frame",x=0.01304,y=0.06,w=0.97391,h=0.82,z=155,t=1,r=0.1268,st={"#ffffff",0.0439},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.3612,y=0.29,w=0.27761,h=0.36,z=156,txt="Cancel",size=18,col="#ffffff",font="M",ax="c",ol=true}}},
{n="ConfirmButton",c="TextButton",x=0.51141,y=0.69915,w=0.43726,h=0.21186,z=157,k={
{n="Fill",c="Frame",x=-0.0087,y=-0.04,w=1.01739,h=1.08,z=157,r=0.1852,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=158,r=0.16,t=0,bg="#741928"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=159,r=0.1702,t=0,bg="#ed5b72",bg2="#d12d47"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=160,img="214bdeef",it=0.949,tile={0.0609,0.2979},r=0.1702},
{n="Rim",c="Frame",x=0.01304,y=0.06,w=0.97391,h=0.82,z=161,t=1,r=0.1268,st={"#ffffff",0.0439},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.33723,y=0.29,w=0.32554,h=0.36,z=162,txt="Confirm",size=18,col="#ffffff",font="M",ax="c",ol=true}}},
{n="ConfirmBoxBg",c="Frame",x=0.05133,y=0.37712,w=0.89734,h=0.19492,z=148,k={
{n="Fill",c="Frame",x=-0.00508,y=-0.05217,w=1.01017,h=1.10435,z=148,r=0.185,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=149,r=0.1522,t=0,bg="#161927"}}}}},
{n="ResetDim",c="Frame",x=0,y=0,w=1,h=1,z=142,r=0.0135,t=0.314,bg="#06080e"}}},
{n="Tabs",c="ScrollingFrame",x=0.01098,y=0.10512,w=0.16784,h=0.75472,z=2,k={
{n="GiveTab",c="TextButton",x=0.03738,y=0.02143,w=0.92523,h=0.08214,z=10,page="GiveSection",order=0,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2174,t=0,st={"#07080c",0.0435},vis=false},
{n="TabIcon",c="ImageLabel",x=0.06566,y=0.13043,w=0.17172,h=0.73913,z=2,img="UI_Admin_Give",fit=true},
{n="Label",c="TextLabel",x=0.29293,y=0.30435,w=0.67677,h=0.3913,z=3,txt="Give",size=18,col="#ffffff",font="M",ax="l",ol=true}}},
{n="AbuseTab",c="TextButton",x=0.03738,y=0.12143,w=0.92523,h=0.08214,z=11,page="AdminAbuseSection",order=1,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2174,t=0,st={"#07080c",0.0435},vis=true},
{n="TabIcon",c="ImageLabel",x=0.06566,y=0.13043,w=0.17172,h=0.73913,z=2,img="UI_Admin_Events",fit=true},
{n="Label",c="TextLabel",x=0.29293,y=0.30435,w=0.67677,h=0.3913,z=3,txt="Events",size=18,col="#ffffff",font="M",ax="l",ol=true}}},
{n="StatsTab",c="TextButton",x=0.03738,y=0.22143,w=0.92523,h=0.08214,z=12,page="StatsSection",order=2,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2174,t=0,st={"#07080c",0.0435},vis=false},
{n="TabIcon",c="ImageLabel",x=0.06566,y=0.13043,w=0.17172,h=0.73913,z=2,img="UI_Admin_Player",fit=true},
{n="Label",c="TextLabel",x=0.29293,y=0.30435,w=0.67677,h=0.3913,z=3,txt="Player",size=18,col="#ffffff",font="M",ax="l",ol=true}}},
{n="AnnounceTab",c="TextButton",x=0.03738,y=0.32143,w=0.92523,h=0.08214,z=13,page="AnnounceSection",order=3,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2174,t=0,st={"#07080c",0.0435},vis=false},
{n="TabIcon",c="ImageLabel",x=0.06566,y=0.13043,w=0.17172,h=0.73913,z=2,img="UI_Admin_Announce",fit=true},
{n="Label",c="TextLabel",x=0.29293,y=0.30435,w=0.67677,h=0.3913,z=3,txt="Announce",size=18,col="#ffffff",font="M",ax="l",ol=true}}},
{n="PollsTab",c="TextButton",x=0.03738,y=0.42143,w=0.92523,h=0.08214,z=14,page="PollsSection",order=4,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2174,t=0,st={"#07080c",0.0435},vis=false},
{n="TabIcon",c="ImageLabel",x=0.06566,y=0.13043,w=0.17172,h=0.73913,z=2,img="UI_Admin_Polls",fit=true},
{n="Label",c="TextLabel",x=0.29293,y=0.30435,w=0.67677,h=0.3913,z=3,txt="Polls",size=18,col="#ffffff",font="M",ax="l",ol=true}}},
{n="MailTab",c="TextButton",x=0.03738,y=0.52143,w=0.92523,h=0.08214,z=15,page="MailSection",order=5,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2174,t=0,st={"#07080c",0.0435},vis=false},
{n="TabIcon",c="ImageLabel",x=0.06566,y=0.13043,w=0.17172,h=0.73913,z=2,img="UI_Admin_Feedback",fit=true},
{n="Label",c="TextLabel",x=0.29293,y=0.30435,w=0.67677,h=0.3913,z=3,txt="Feedback",size=18,col="#ffffff",font="M",ax="l",ol=true}}},
{n="LogTab",c="TextButton",x=0.03738,y=0.62143,w=0.92523,h=0.08214,z=16,page="LogSection",order=6,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2174,t=0,st={"#07080c",0.0435},vis=false},
{n="TabIcon",c="ImageLabel",x=0.06566,y=0.13043,w=0.17172,h=0.73913,z=2,img="UI_Admin_Log",fit=true},
{n="Label",c="TextLabel",x=0.29293,y=0.30435,w=0.67677,h=0.3913,z=3,txt="Log",size=18,col="#ffffff",font="M",ax="l",ol=true}}},
{n="ResetTab",c="TextButton",x=0.03738,y=0.74643,w=0.92523,h=0.08214,z=17,page="DangerSection",order=7,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2174,t=0,st={"#07080c",0.0435},vis=false},
{n="TabIcon",c="ImageLabel",x=0.06566,y=0.13043,w=0.17172,h=0.73913,z=2,img="UI_Admin_Reset",fit=true},
{n="Label",c="TextLabel",x=0.29293,y=0.30435,w=0.67677,h=0.3913,z=3,txt="Reset",size=18,col="#ff8a98",font="M",ax="l",ol=true}}}}},
{n="StatusLabel",c="TextLabel",x=0,y=1.00809,w=1,h=0.02156,z=11,txt="",size=14,col="#ffffff",font="M",ax="c",ol=true},
{n="ConfirmScrim",c="Frame",x=0.00235,y=0.08895,w=0.99529,h=0.79784,z=20,r=0.0135,t=0.314,bg="#06080e",vis=false},
{n="ConfirmDialog",c="Frame",x=0.29333,y=0.34636,w=0.41255,h=0.31806,z=21,vis=false,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=143,r=0.0508,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.0057,y=0.01271,w=0.98859,h=0.97458,z=144,r=0.0391,t=0,bg="#2d3249",bg2="#232738"},
{n="Rim",c="Frame",x=0.01065,y=0.02373,w=0.97871,h=0.95254,z=145,t=1,r=0.0285,st={"#7b83a6",0.0071},sta=0},
{n="DialogTitle",c="TextLabel",x=0.24268,y=0.09746,w=0.51464,h=0.10169,z=146,txt="Send to all servers?",size=24,col="#ffffff",font="M",ax="c",ol=true},
{n="DialogText",c="TextLabel",x=0.20575,y=0.25212,w=0.5885,h=0.06356,z=147,txt="This reaches every server.",size=15,col="#ff9aa6",font="M",ax="c",ol=false},
{n="DialogNoButton",c="TextButton",x=0.05133,y=0.69915,w=0.43726,h=0.21186,z=151,k={
{n="Fill",c="Frame",x=-0.0087,y=-0.04,w=1.01739,h=1.08,z=151,r=0.1852,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=152,r=0.16,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=153,r=0.1702,t=0,bg="#626679",bg2="#353a4f"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=154,img="214bdeef",it=0.949,tile={0.0609,0.2979},r=0.1702},
{n="Rim",c="Frame",x=0.01304,y=0.06,w=0.97391,h=0.82,z=155,t=1,r=0.1268,st={"#ffffff",0.0439},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.3612,y=0.29,w=0.27761,h=0.36,z=156,txt="Cancel",size=18,col="#ffffff",font="M",ax="c",ol=true}}},
{n="DialogYesButton",c="TextButton",x=0.51141,y=0.69915,w=0.43726,h=0.21186,z=157,k={
{n="Fill",c="Frame",x=-0.0087,y=-0.04,w=1.01739,h=1.08,z=157,r=0.1852,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=158,r=0.16,t=0,bg="#741928"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=159,r=0.1702,t=0,bg="#ed5b72",bg2="#d12d47"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=160,img="214bdeef",it=0.949,tile={0.0609,0.2979},r=0.1702},
{n="Rim",c="Frame",x=0.01304,y=0.06,w=0.97391,h=0.82,z=161,t=1,r=0.1268,st={"#ffffff",0.0439},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.33723,y=0.29,w=0.32554,h=0.36,z=162,txt="Yes, send",size=18,col="#ffffff",font="M",ax="c",ol=true}}},
{n="ConfirmBoxBg",c="Frame",x=0.05133,y=0.37712,w=0.89734,h=0.19492,z=148,k={
{n="Fill",c="Frame",x=-0.00508,y=-0.05217,w=1.01017,h=1.10435,z=148,r=0.185,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=149,r=0.1522,t=0,bg="#161927"}}}}}}}

local SPEC_PHONE = {n="Root",c="Frame",x=0,y=0,w=1,h=1,z=1,k={
{n="Body",c="Frame",x=-0.00518,y=0.01223,w=1.01036,h=1,z=1,k={
{n="AdminAbuseSection",c="Frame",x=0,y=0,w=1,h=1,z=3,vis=true,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=3,r=0.0398,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00769,y=0.11621,w=0.98462,h=0.87156,z=4,r=0.0316,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00769,y=0.13456,w=0.98462,h=0.85321,z=5,img="UI_Admin_Dots",it=0.965,tile={0.0247,0.0681}},
{n="Rim",c="Frame",x=0.01103,y=0.1211,w=0.97795,h=0.85872,z=6,t=1,r=0.0228,st={"#545b7a",0.0057},sta=0},
{n="Fill_3",c="Frame",x=0.01282,y=0.14679,w=0.16667,h=0.82875,z=30,r=0.0692,t=0,bg="#1a1d2c"}}},
{n="EventList",c="ScrollingFrame",x=0.19103,y=0.14067,w=0.79872,h=0.50765,z=44,grid={0.23596,0.27711,0.01124,0.04217,0.00963,0.03614},template="Sample_Cloverfall",need={"EntryName","StateLabel","ActionLabel","Selected"},k={
{n="Sample_Cloverfall",c="TextButton",x=0.00963,y=0.03614,w=0.23596,h=0.27711,z=44,order=1,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04348,w=1.02721,h=1.08696,z=44,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=45,r=0.1522,t=0,bg="#1e6b2e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=46,r=0.1628,t=0,bg="#63de7d",bg2="#36c153"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=47,img="214bdeef",it=0.949,tile={0.0952,0.3256},r=0.1628},
{n="Rim",c="Frame",x=0.01943,y=0.06209,w=0.96114,h=0.81061,z=48,t=1,r=0.1165,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.10442,y=0.11957,w=0.21769,h=0.69565,z=49,img="UI_Admin_Cloverfall",fit=true},
{n="EntryName",c="TextLabel",x=0.34821,y=0.31522,w=0.47364,h=0.30435,z=50,txt="Cloverfall",size=14,col="#ffffff",font="M",ax="c",ol=true},
{n="Selected",c="Frame",x=0.03197,y=0.08696,w=0.94082,h=0.74565,z=51,k={
{n="Ring",c="Frame",x=0,y=0.02041,w=0.99494,h=0.97959,z=51,t=1,r=0.0833,st={"#ffffff",0.0655},sta=0},
{n="Check",c="ImageLabel",x=0.86262,y=0,w=0.13738,h=0.50962,z=52,img="1cdc016f",fit=true}}}}},
{n="Sample_MoneyRain",c="TextButton",x=0.25682,y=0.03614,w=0.23596,h=0.27711,z=53,order=2,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04348,w=1.02721,h=1.08696,z=53,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=54,r=0.1522,t=0,bg="#0c6251"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=55,r=0.1628,t=0,bg="#45cfb5",bg2="#15b092"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=56,img="214bdeef",it=0.949,tile={0.0952,0.3256},r=0.1628},
{n="Rim",c="Frame",x=0.01943,y=0.06209,w=0.96114,h=0.81061,z=57,t=1,r=0.1165,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.10272,y=0.11957,w=0.21769,h=0.69565,z=58,img="UI_Admin_MoneyRain",fit=true},
{n="EntryName",c="TextLabel",x=0.34422,y=0.31522,w=0.57007,h=0.30435,z=59,txt="Money Rain",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_SpeedStorm",c="TextButton",x=0.50401,y=0.03614,w=0.23596,h=0.27711,z=60,order=3,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04348,w=1.02721,h=1.08696,z=60,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=61,r=0.1522,t=0,bg="#805a00"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=62,r=0.1628,t=0,bg="#ffc333",bg2="#e6a200"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=63,img="214bdeef",it=0.949,tile={0.0952,0.3256},r=0.1628},
{n="Rim",c="Frame",x=0.01943,y=0.06209,w=0.96114,h=0.81061,z=64,t=1,r=0.1165,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.07551,y=0.11957,w=0.21769,h=0.69565,z=65,img="UI_Admin_SpeedStorm",fit=true},
{n="EntryName",c="TextLabel",x=0.31565,y=0.31522,w=0.62721,h=0.30435,z=66,txt="Speed Storm",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Disco",c="TextButton",x=0.7512,y=0.03614,w=0.23596,h=0.27711,z=67,order=4,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04348,w=1.02721,h=1.08696,z=67,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=68,r=0.1522,t=0,bg="#74256b"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=69,r=0.1628,t=0,bg="#ed6ede",bg2="#d143c1"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=70,img="214bdeef",it=0.949,tile={0.0952,0.3256},r=0.1628},
{n="Rim",c="Frame",x=0.01943,y=0.06209,w=0.96114,h=0.81061,z=71,t=1,r=0.1165,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.23707,y=0.11957,w=0.21769,h=0.69565,z=72,img="UI_Admin_Disco",fit=true},
{n="EntryName",c="TextLabel",x=0.48529,y=0.31522,w=0.28793,h=0.30435,z=73,txt="Disco",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_MeteorShower",c="TextButton",x=0.00963,y=0.35542,w=0.23596,h=0.27711,z=74,order=5,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04348,w=1.02721,h=1.08696,z=74,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=75,r=0.1522,t=0,bg="#803a13"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=76,r=0.1628,t=0,bg="#ff9051",bg2="#e66822"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=77,img="214bdeef",it=0.949,tile={0.0952,0.3256},r=0.1628},
{n="Rim",c="Frame",x=0.01943,y=0.06209,w=0.96114,h=0.81061,z=78,t=1,r=0.1165,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.14864,y=0.11957,w=0.21769,h=0.69565,z=79,img="UI_Admin_MeteorShower",fit=true},
{n="EntryName",c="TextLabel",x=0.39464,y=0.15543,w=0.38078,h=0.62391,z=80,txt="Meteor Shower",size=14,col="#ffffff",font="M",ax="c",ol=true},
{n="Selected",c="Frame",x=0.03197,y=0.08696,w=0.94082,h=0.74565,z=82,k={
{n="Ring",c="Frame",x=0,y=0.02041,w=0.99494,h=0.97959,z=82,t=1,r=0.0833,st={"#ffffff",0.0655},sta=0},
{n="Check",c="ImageLabel",x=0.86262,y=0,w=0.13738,h=0.50962,z=83,img="1cdc016f",fit=true}}}}},
{n="Sample_ItemRain",c="TextButton",x=0.25682,y=0.35542,w=0.23596,h=0.27711,z=84,order=6,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04348,w=1.02721,h=1.08696,z=84,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=85,r=0.1522,t=0,bg="#4a3280"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=86,r=0.1628,t=0,bg="#aa82ff",bg2="#8659e6"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=87,img="214bdeef",it=0.949,tile={0.0952,0.3256},r=0.1628},
{n="Rim",c="Frame",x=0.01943,y=0.06209,w=0.96114,h=0.81061,z=88,t=1,r=0.1165,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.14864,y=0.11957,w=0.21769,h=0.69565,z=89,img="UI_Admin_ItemRain",fit=true},
{n="EntryName",c="TextLabel",x=0.39243,y=0.31522,w=0.47364,h=0.30435,z=90,txt="Item Rain",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Truck",c="TextButton",x=0.50401,y=0.35542,w=0.23596,h=0.27711,z=91,order=7,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04348,w=1.02721,h=1.08696,z=91,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=92,r=0.1522,t=0,bg="#1a4680"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=93,r=0.1628,t=0,bg="#5da3ff",bg2="#307ee6"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=94,img="214bdeef",it=0.949,tile={0.0952,0.3256},r=0.1628},
{n="Rim",c="Frame",x=0.01943,y=0.06209,w=0.96114,h=0.81061,z=95,t=1,r=0.1165,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.23197,y=0.11957,w=0.21769,h=0.69565,z=96,img="UI_Admin_Truck",fit=true},
{n="EntryName",c="TextLabel",x=0.47993,y=0.31522,w=0.29864,h=0.30435,z=97,txt="Truck",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Van",c="TextButton",x=0.7512,y=0.35542,w=0.23596,h=0.27711,z=98,order=8,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04348,w=1.02721,h=1.08696,z=98,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=99,r=0.1522,t=0,bg="#414862"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=100,r=0.1628,t=0,bg="#9ba7d0",bg2="#7582b0"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=101,img="214bdeef",it=0.949,tile={0.0952,0.3256},r=0.1628},
{n="Rim",c="Frame",x=0.01943,y=0.06209,w=0.96114,h=0.81061,z=102,t=1,r=0.1165,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.27449,y=0.11957,w=0.21769,h=0.69565,z=103,img="UI_Admin_Van",fit=true},
{n="EntryName",c="TextLabel",x=0.52457,y=0.31522,w=0.20935,h=0.30435,z=104,txt="Van",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_LuckBoost",c="TextButton",x=0.00963,y=0.6747,w=0.23596,h=0.27711,z=105,order=9,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04348,w=1.02721,h=1.08696,z=105,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=106,r=0.1522,t=0,bg="#3c6618"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=107,r=0.1628,t=0,bg="#94d65a",bg2="#6db82c"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=108,img="214bdeef",it=0.949,tile={0.0952,0.3256},r=0.1628},
{n="Rim",c="Frame",x=0.01943,y=0.06209,w=0.96114,h=0.81061,z=109,t=1,r=0.1165,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.11122,y=0.11957,w=0.21769,h=0.69565,z=110,img="UI_Admin_LuckBoost",fit=true},
{n="EntryName",c="TextLabel",x=0.35315,y=0.31522,w=0.55221,h=0.30435,z=111,txt="Luck Boost",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_CashBoost",c="TextButton",x=0.25682,y=0.6747,w=0.23596,h=0.27711,z=112,order=10,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04348,w=1.02721,h=1.08696,z=112,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=113,r=0.1522,t=0,bg="#76580b"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=114,r=0.1628,t=0,bg="#f1c045",bg2="#d59e14"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=115,img="214bdeef",it=0.949,tile={0.0952,0.3256},r=0.1628},
{n="Rim",c="Frame",x=0.01943,y=0.06209,w=0.96114,h=0.81061,z=116,t=1,r=0.1165,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.11122,y=0.11957,w=0.21769,h=0.69565,z=117,img="UI_Admin_CashBoost",fit=true},
{n="EntryName",c="TextLabel",x=0.35315,y=0.31522,w=0.55221,h=0.30435,z=118,txt="Cash Boost",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_SpeedBoost",c="TextButton",x=0.50401,y=0.6747,w=0.23596,h=0.27711,z=119,order=11,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04348,w=1.02721,h=1.08696,z=119,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=120,r=0.1522,t=0,bg="#13597a"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=121,r=0.1628,t=0,bg="#51c1f7",bg2="#22a0dc"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=122,img="214bdeef",it=0.949,tile={0.0952,0.3256},r=0.1628},
{n="Rim",c="Frame",x=0.01943,y=0.06209,w=0.96114,h=0.81061,z=123,t=1,r=0.1165,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.08061,y=0.11957,w=0.21769,h=0.69565,z=124,img="UI_Admin_SpeedBoost",fit=true},
{n="EntryName",c="TextLabel",x=0.321,y=0.31522,w=0.6165,h=0.30435,z=125,txt="Speed Boost",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_WeakGlass",c="TextButton",x=0.7512,y=0.6747,w=0.23596,h=0.27711,z=126,order=12,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04348,w=1.02721,h=1.08696,z=126,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=127,r=0.1522,t=0,bg="#0c636f"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=128,r=0.1628,t=0,bg="#47d1e5",bg2="#16b2c8"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=129,img="214bdeef",it=0.949,tile={0.0952,0.3256},r=0.1628},
{n="Rim",c="Frame",x=0.01943,y=0.06209,w=0.96114,h=0.81061,z=130,t=1,r=0.1165,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="RowIcon",c="ImageLabel",x=0.10102,y=0.11957,w=0.21769,h=0.69565,z=131,img="UI_Admin_WeakGlass",fit=true},
{n="EntryName",c="TextLabel",x=0.34243,y=0.31522,w=0.57364,h=0.30435,z=132,txt="Weak Glass",size=14,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="MinutesBox",c="TextBox",x=0.19564,y=0.65627,w=0.17026,h=0.14924,z=533,ph="Minutes: default",size=15,pad={0.1054,0.3079},tall=false},
{n="PowerMenuButton",c="TextButton",x=0.37436,y=0.66361,w=0.17436,h=0.13456,z=137,k={
{n="Fill",c="Frame",x=-0.01471,y=-0.04545,w=1.02941,h=1.09091,z=137,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=138,r=0.1591,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95455,z=139,r=0.1667,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.02047,y=0.06327,w=0.95906,h=0.828,z=140,t=1,r=0.1212,st={"#ffffff",0.0435},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.22307,y=0.31818,w=0.46563,h=0.31818,z=141,txt="Boost x2",size=14,col="#ffffff",font="M",ax="c",ol=true},
{n="Icon",c="ImageLabel",x=0.84559,y=0.36364,w=0.06618,h=0.25,z=142,img="UI_Icon_Chevron",fit=true,rot=-90}}},
{n="ScopeMenuButton",c="TextButton",x=0.56026,y=0.66361,w=0.23333,h=0.13456,z=143,k={
{n="Fill",c="Frame",x=-0.01099,y=-0.04545,w=1.02198,h=1.09091,z=143,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=144,r=0.1591,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95455,z=145,r=0.1667,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.0153,y=0.06327,w=0.96941,h=0.828,z=146,t=1,r=0.1212,st={"#ffffff",0.0435},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.18777,y=0.31818,w=0.55852,h=0.31818,z=147,txt="To: this server",size=14,col="#ffffff",font="M",ax="c",ol=true},
{n="Icon",c="ImageLabel",x=0.88462,y=0.36364,w=0.04945,h=0.25,z=148,img="UI_Icon_Chevron",fit=true,rot=-90}}},
{n="ClearButton",c="TextButton",x=0.80513,y=0.66361,w=0.17564,h=0.13456,z=149,k={
{n="Fill",c="Frame",x=-0.0146,y=-0.04545,w=1.0292,h=1.09091,z=149,r=0.2083,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=150,r=0.1818,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93182,z=151,r=0.1951,t=0,bg="#626679",bg2="#353a4f"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93182,z=152,img="214bdeef",it=0.949,tile={0.1022,0.3415},r=0.1951},
{n="Rim",c="Frame",x=0.02032,y=0.06327,w=0.95936,h=0.80527,z=153,t=1,r=0.1529,st={"#ffffff",0.0447},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.27847,y=0.30682,w=0.44307,h=0.31818,z=154,txt="Clear (2)",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="LaunchEventButton",c="TextButton",x=0.19872,y=0.83792,w=0.4641,h=0.13761,z=155,k={
{n="Fill",c="Frame",x=-0.00552,y=-0.04444,w=1.01105,h=1.08889,z=155,r=0.2041,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=156,r=0.1778,t=0,bg="#1c5f17"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93333,z=157,r=0.1905,t=0,bg="#60cb58",bg2="#32ab29"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93333,z=158,img="214bdeef",it=0.949,tile={0.0387,0.3333},r=0.1905},
{n="Rim",c="Frame",x=0.00779,y=0.06267,w=0.98442,h=0.808,z=159,t=1,r=0.148,st={"#ffffff",0.0446},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.43864,y=0.27778,w=0.12272,h=0.37778,z=160,txt="Start",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="StopEventButton",c="TextButton",x=0.67308,y=0.83792,w=0.30769,h=0.13761,z=161,k={
{n="Fill",c="Frame",x=-0.00833,y=-0.04444,w=1.01667,h=1.08889,z=161,r=0.2041,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=162,r=0.1778,t=0,bg="#521d27"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93333,z=163,r=0.1905,t=0,bg="#b76171",bg2="#943446"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93333,z=164,img="214bdeef",it=0.949,tile={0.0583,0.3333},r=0.1905},
{n="Rim",c="Frame",x=0.01175,y=0.06267,w=0.9765,h=0.808,z=165,t=1,r=0.148,st={"#ffffff",0.0446},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.2576,y=0.27778,w=0.48479,h=0.37778,z=166,txt="Stop selected",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="MinutesBoxBg",c="Frame",x=0.19564,y=0.65627,w=0.17026,h=0.14924,z=133,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=133,r=0.1926,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.01807,y=0.04918,w=0.96386,h=0.90164,z=134,r=0.1591,t=0,bg="#161927"}}}}},
{n="GiveSection",c="Frame",x=0,y=0,w=1,h=1,z=3,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=3,r=0.0398,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00769,y=0.11621,w=0.98462,h=0.87156,z=4,r=0.0316,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00769,y=0.13456,w=0.98462,h=0.85321,z=5,img="UI_Admin_Dots",it=0.965,tile={0.0247,0.0681}},
{n="Rim",c="Frame",x=0.01103,y=0.1211,w=0.97795,h=0.85872,z=6,t=1,r=0.0228,st={"#545b7a",0.0057},sta=0},
{n="Fill_3",c="Frame",x=0.01282,y=0.14679,w=0.16667,h=0.82875,z=37,r=0.0692,t=0,bg="#1a1d2c"}}},
{n="SearchRow",c="Frame",x=0.19872,y=0.15902,w=0.78205,h=0.13456,z=51,k={
{n="KindMenuButton",c="TextButton",x=0,y=0,w=0.2459,h=1,z=51,k={
{n="Fill",c="Frame",x=-0.01333,y=-0.04545,w=1.02667,h=1.09091,z=51,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=52,r=0.1591,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95455,z=53,r=0.1667,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.01856,y=0.06327,w=0.96288,h=0.828,z=54,t=1,r=0.1212,st={"#ffffff",0.0435},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.28,y=0.30682,w=0.30667,h=0.34091,z=55,txt="Items",size=15,col="#ffffff",font="M",ax="c",ol=true},
{n="Icon",c="ImageLabel",x=0.84,y=0.36364,w=0.06667,h=0.27273,z=56,img="UI_Icon_Chevron",fit=true,rot=-90}}},
{n="SearchBox",c="TextBox",x=0.26393,y=0,w=0.47541,h=1,z=457,ph="Search items...",size=14,pad={0.0483,0.3011},tall=false},
{n="MutationButton",c="TextButton",x=0.75738,y=0,w=0.24262,h=1,z=60,k={
{n="Fill",c="Frame",x=-0.01351,y=-0.04545,w=1.02703,h=1.09091,z=60,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=61,r=0.1591,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95455,z=62,r=0.1667,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.01881,y=0.06327,w=0.96238,h=0.828,z=63,t=1,r=0.1212,st={"#ffffff",0.0435},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.13834,y=0.31818,w=0.60169,h=0.31818,z=64,txt="No mutation",size=14,col="#ffffff",font="M",ax="c",ol=true},
{n="Icon",c="ImageLabel",x=0.83784,y=0.36364,w=0.06081,h=0.25,z=65,img="UI_Icon_Chevron",fit=true,rot=-90}}},
{n="SearchBoxBg",c="Frame",x=0.26393,y=0,w=0.47541,h=1,z=57,k={
{n="Fill",c="Frame",x=-0.00828,y=-0.05455,w=1.01655,h=1.10909,z=57,r=0.1926,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=58,r=0.1591,t=0,bg="#161927"}}}}},
{n="ChoiceList",c="ScrollingFrame",x=0.19103,y=0.29969,w=0.79872,h=0.52599,z=66,grid={0.23596,0.27907,0.01124,0.0407,0.00963,0.03488},template="Sample_Donut",need={"EntryName","Selected"},k={
{n="Sample_Donut",c="TextButton",x=0.00963,y=0.03488,w=0.23596,h=0.27907,z=66,order=1,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04167,w=1.02721,h=1.08333,z=66,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=67,r=0.1458,t=0,bg="#464a54"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=68,r=0.1556,t=0,bg="#a3aab9",bg2="#7e8697"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=69,img="214bdeef",it=0.949,tile={0.0952,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.01992,y=0.061,w=0.96016,h=0.8155,z=70,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.22347,y=0.13542,w=0.21769,h=0.66667,z=71,img="item:ICON_Z1_Donut",fit=true},
{n="EntryName",c="TextLabel",x=0.471,y=0.32292,w=0.3165,h=0.29167,z=72,txt="Donut",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_HotDog",c="TextButton",x=0.25682,y=0.03488,w=0.23596,h=0.27907,z=73,order=2,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04167,w=1.02721,h=1.08333,z=73,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=74,r=0.1458,t=0,bg="#464a54"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=75,r=0.1556,t=0,bg="#a3aab9",bg2="#7e8697"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=76,img="214bdeef",it=0.949,tile={0.0952,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.01992,y=0.061,w=0.96016,h=0.8155,z=77,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.18095,y=0.13542,w=0.21769,h=0.66667,z=78,img="item:ICON_Z1_HotDog",fit=true},
{n="EntryName",c="TextLabel",x=0.42636,y=0.32292,w=0.40578,h=0.29167,z=79,txt="Hot Dog",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_PirateTricorn",c="TextButton",x=0.50401,y=0.03488,w=0.23596,h=0.27907,z=80,order=3,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04167,w=1.02721,h=1.08333,z=80,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=81,r=0.1458,t=0,bg="#464a54"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=82,r=0.1556,t=0,bg="#a3aab9",bg2="#7e8697"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=83,img="214bdeef",it=0.949,tile={0.0952,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.01992,y=0.061,w=0.96016,h=0.8155,z=84,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.0551,y=0.13542,w=0.21769,h=0.66667,z=85,img="item:ICON_Z2_ChapeauDePirate",fit=true},
{n="EntryName",c="TextLabel",x=0.29422,y=0.32292,w=0.65136,h=0.29167,z=86,txt="Pirate Tricorn",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_BrassCompass",c="TextButton",x=0.7512,y=0.03488,w=0.23596,h=0.27907,z=87,order=4,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04167,w=1.02721,h=1.08333,z=87,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=88,r=0.1458,t=0,bg="#464a54"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=89,r=0.1556,t=0,bg="#a3aab9",bg2="#7e8697"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=90,img="214bdeef",it=0.949,tile={0.0952,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.01992,y=0.061,w=0.96016,h=0.8155,z=91,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.15884,y=0.13542,w=0.21769,h=0.66667,z=92,img="item:ICON_Z2_Boussole",fit=true},
{n="EntryName",c="TextLabel",x=0.40315,y=0.16979,w=0.45221,h=0.59792,z=93,txt="Brass Compass",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_PirateParrot",c="TextButton",x=0.00963,y=0.35465,w=0.23596,h=0.27907,z=95,order=5,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04167,w=1.02721,h=1.08333,z=95,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=96,r=0.1458,t=0,bg="#10603c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=97,r=0.1556,t=0,bg="#4ccc92",bg2="#1cac6b"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=98,img="214bdeef",it=0.949,tile={0.0952,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.01992,y=0.061,w=0.96016,h=0.8155,z=99,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.07551,y=0.13542,w=0.21769,h=0.66667,z=100,img="item:ICON_Z2_PerroquetPirate",fit=true},
{n="EntryName",c="TextLabel",x=0.31565,y=0.32292,w=0.62721,h=0.29167,z=101,txt="Pirate Parrot",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_BrassSpyglass",c="TextButton",x=0.25682,y=0.35465,w=0.23596,h=0.27907,z=102,order=6,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04167,w=1.02721,h=1.08333,z=102,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=103,r=0.1458,t=0,bg="#10603c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=104,r=0.1556,t=0,bg="#4ccc92",bg2="#1cac6b"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=105,img="214bdeef",it=0.949,tile={0.0952,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.01992,y=0.061,w=0.96016,h=0.8155,z=106,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.16395,y=0.13542,w=0.21769,h=0.66667,z=107,img="item:ICON_Z2_LongueVue",fit=true},
{n="EntryName",c="TextLabel",x=0.4085,y=0.16979,w=0.4415,h=0.59792,z=108,txt="Brass Spyglass",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_TreasureChest",c="TextButton",x=0.50401,y=0.35465,w=0.23596,h=0.27907,z=110,order=7,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04167,w=1.02721,h=1.08333,z=110,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=111,r=0.1458,t=0,bg="#184678"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=112,r=0.1556,t=0,bg="#59a3f3",bg2="#2a7ed8"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=113,img="214bdeef",it=0.949,tile={0.0952,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.01992,y=0.061,w=0.96016,h=0.8155,z=114,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.11973,y=0.13542,w=0.21769,h=0.66667,z=115,img="item:ICON_Z2_CoffreAuTresor",fit=true},
{n="EntryName",c="TextLabel",x=0.36429,y=0.16979,w=0.4415,h=0.59792,z=116,txt="Treasure Chest",size=14,col="#ffffff",font="M",ax="c",ol=true},
{n="Selected",c="Frame",x=0.03197,y=0.08333,w=0.94082,h=0.75625,z=118,k={
{n="Ring",c="Frame",x=0,y=0.01928,w=0.99494,h=0.98072,z=118,t=1,r=0.0787,st={"#ffffff",0.0618},sta=0},
{n="Check",c="ImageLabel",x=0.86262,y=0,w=0.13738,h=0.48154,z=119,img="1cdc016f",fit=true}}}}},
{n="Sample_Kraken",c="TextButton",x=0.7512,y=0.35465,w=0.23596,h=0.27907,z=120,order=8,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04167,w=1.02721,h=1.08333,z=120,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=121,r=0.1458,t=0,bg="#184678"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=122,r=0.1556,t=0,bg="#59a3f3",bg2="#2a7ed8"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=123,img="214bdeef",it=0.949,tile={0.0952,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.01992,y=0.061,w=0.96016,h=0.8155,z=124,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.20136,y=0.13542,w=0.21769,h=0.66667,z=125,img="item:ICON_Z2_Kraken",fit=true},
{n="EntryName",c="TextLabel",x=0.44779,y=0.32292,w=0.36293,h=0.29167,z=126,txt="Kraken",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Amphora",c="TextButton",x=0.00963,y=0.67442,w=0.23596,h=0.27907,z=127,order=9,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04167,w=1.02721,h=1.08333,z=127,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=128,r=0.1458,t=0,bg="#184678"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=129,r=0.1556,t=0,bg="#59a3f3",bg2="#2a7ed8"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=130,img="214bdeef",it=0.949,tile={0.0952,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.01992,y=0.061,w=0.96016,h=0.8155,z=131,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.15714,y=0.13542,w=0.21769,h=0.66667,z=132,img="item:ICON_Z6_Amphore",fit=true},
{n="EntryName",c="TextLabel",x=0.40136,y=0.32292,w=0.45578,h=0.29167,z=133,txt="Amphora",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Pegasus",c="TextButton",x=0.25682,y=0.67442,w=0.23596,h=0.27907,z=134,order=10,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04167,w=1.02721,h=1.08333,z=134,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=135,r=0.1458,t=0,bg="#7a5400"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=136,r=0.1556,t=0,bg="#f7b933",bg2="#dc9700"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=137,img="214bdeef",it=0.949,tile={0.0952,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.01992,y=0.061,w=0.96016,h=0.8155,z=138,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.17245,y=0.13542,w=0.21769,h=0.66667,z=139,img="item:ICON_Z6_Pegase",fit=true},
{n="EntryName",c="TextLabel",x=0.41743,y=0.32292,w=0.42364,h=0.29167,z=140,txt="Pegasus",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_ZeusBolt",c="TextButton",x=0.50401,y=0.67442,w=0.23596,h=0.27907,z=141,order=11,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04167,w=1.02721,h=1.08333,z=141,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=142,r=0.1458,t=0,bg="#78192d"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=143,r=0.1556,t=0,bg="#f35b7b",bg2="#d82d51"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=144,img="214bdeef",it=0.949,tile={0.0952,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.01992,y=0.061,w=0.96016,h=0.8155,z=145,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.14014,y=0.13542,w=0.21769,h=0.66667,z=146,img="item:ICON_Z6_FoudreDeZeus",fit=true},
{n="EntryName",c="TextLabel",x=0.3835,y=0.32292,w=0.4915,h=0.29167,z=147,txt="Zeus' Bolt",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_GoldenLuckyCat",c="TextButton",x=0.7512,y=0.67442,w=0.23596,h=0.27907,z=148,order=12,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04167,w=1.02721,h=1.08333,z=148,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=149,r=0.1458,t=0,bg="#701316"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.9375,z=150,r=0.1556,t=0,bg="#e65155",bg2="#ca2227"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.9375,z=151,img="214bdeef",it=0.949,tile={0.0952,0.3111},r=0.1556},
{n="Rim",c="Frame",x=0.01992,y=0.061,w=0.96016,h=0.8155,z=152,t=1,r=0.1091,st={"#ffffff",0.0441},fade={0.725,0.216}},
{n="ItemIcon",c="ImageLabel",x=0.14014,y=0.13542,w=0.21769,h=0.66667,z=153,img="item:ICON_Secret_ChatPorteBonheurDore",fit=true},
{n="EntryName",c="TextLabel",x=0.3835,y=0.16979,w=0.4915,h=0.59792,z=154,txt="Golden Lucky Cat",size=14,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="GiveRow",c="Frame",x=0.19872,y=0.83792,w=0.4641,h=0.13761,z=156,k={
{n="GiveButton",c="TextButton",x=0,y=0,w=1,h=1,z=156,k={
{n="Fill",c="Frame",x=-0.00552,y=-0.04444,w=1.01105,h=1.08889,z=156,r=0.2041,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=157,r=0.1778,t=0,bg="#1c5f17"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93333,z=158,r=0.1905,t=0,bg="#60cb58",bg2="#32ab29"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93333,z=159,img="214bdeef",it=0.949,tile={0.0387,0.3333},r=0.1905},
{n="Rim",c="Frame",x=0.00779,y=0.06267,w=0.98442,h=0.808,z=160,t=1,r=0.148,st={"#ffffff",0.0446},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.29361,y=0.27778,w=0.41278,h=0.37778,z=161,txt="Give to Night Owl",size=17,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="KindRow",c="Frame",x=0.19103,y=0.29358,w=0.79744,h=0.34251,z=1200,vis=false,k={
{n="KindRowBg",c="Frame",x=0,y=0,w=1,h=1,z=1200,bg="#141826",r=0.1,t=0,st={"#ffffff",0.018}},
{n="ItemKindButton",c="TextButton",x=0.00965,y=0.05357,w=0.23553,h=0.39286,z=1201,k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.18,t=0,st={"#07080c",0.045}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.18,t=0,st={"#ffffff",0.045},vis=true},
{n="Label",c="TextLabel",x=0,y=0.31818,w=1,h=0.36364,z=3,txt="Items",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="BoxKindButton",c="TextButton",x=0.25643,y=0.05357,w=0.23553,h=0.39286,z=1202,k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.18,t=0,st={"#07080c",0.045}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.18,t=0,st={"#ffffff",0.045},vis=false},
{n="Label",c="TextLabel",x=0,y=0.31818,w=1,h=0.36364,z=3,txt="Boxes",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="WeaponKindButton",c="TextButton",x=0.50322,y=0.05357,w=0.23553,h=0.39286,z=1203,k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.18,t=0,st={"#07080c",0.045}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.18,t=0,st={"#ffffff",0.045},vis=false},
{n="Label",c="TextLabel",x=0,y=0.31818,w=1,h=0.36364,z=3,txt="Weapons",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="TrailKindButton",c="TextButton",x=0.75,y=0.05357,w=0.23553,h=0.39286,z=1204,k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.18,t=0,st={"#07080c",0.045}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.18,t=0,st={"#ffffff",0.045},vis=false},
{n="Label",c="TextLabel",x=0,y=0.31818,w=1,h=0.36364,z=3,txt="Trails",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="GamepassKindButton",c="TextButton",x=0.00965,y=0.51786,w=0.23553,h=0.39286,z=1205,k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.18,t=0,st={"#07080c",0.045}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.18,t=0,st={"#ffffff",0.045},vis=false},
{n="Label",c="TextLabel",x=0,y=0.31818,w=1,h=0.36364,z=3,txt="Passes",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="PotionKindButton",c="TextButton",x=0.25643,y=0.51786,w=0.23553,h=0.39286,z=1206,k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.18,t=0,st={"#07080c",0.045}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.18,t=0,st={"#ffffff",0.045},vis=false},
{n="Label",c="TextLabel",x=0,y=0.31818,w=1,h=0.36364,z=3,txt="Potions",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="MegaKindButton",c="TextButton",x=0.50322,y=0.51786,w=0.23553,h=0.39286,z=1207,k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.18,t=0,st={"#07080c",0.045}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.18,t=0,st={"#ffffff",0.045},vis=false},
{n="Label",c="TextLabel",x=0,y=0.31818,w=1,h=0.36364,z=3,txt="Mega",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="ForceSection",c="Frame",x=0.67308,y=0.83792,w=0.30769,h=0.13761,z=162,vis=false,k={
{n="ForceButton",c="TextButton",x=0,y=0,w=1,h=1,z=162,k={
{n="Fill",c="Frame",x=-0.00833,y=-0.04444,w=1.01667,h=1.08889,z=162,r=0.2041,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=163,r=0.1778,t=0,bg="#1e4b80"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93333,z=164,r=0.1905,t=0,bg="#63abff",bg2="#3687e6"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93333,z=165,img="214bdeef",it=0.949,tile={0.0583,0.3333},r=0.1905},
{n="Rim",c="Frame",x=0.01175,y=0.06267,w=0.9765,h=0.808,z=166,t=1,r=0.148,st={"#ffffff",0.0446},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.27839,y=0.27778,w=0.44323,h=0.37778,z=167,txt="My next box",size=17,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="StatsSection",c="Frame",x=0,y=0,w=1,h=1,z=3,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=3,r=0.0398,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00769,y=0.11621,w=0.98462,h=0.87156,z=4,r=0.0316,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00769,y=0.13456,w=0.98462,h=0.85321,z=5,img="UI_Admin_Dots",it=0.965,tile={0.0247,0.0681}},
{n="Rim",c="Frame",x=0.01103,y=0.1211,w=0.97795,h=0.85872,z=6,t=1,r=0.0228,st={"#545b7a",0.0057},sta=0},
{n="Fill_3",c="Frame",x=0.01282,y=0.14679,w=0.16667,h=0.82875,z=37,r=0.0692,t=0,bg="#1a1d2c"}}},
{n="CashRow",c="Frame",x=0.19564,y=0.31376,w=0.78821,h=0.31743,z=73,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=73,r=0.1002,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.0039,y=0.02312,w=0.99219,h=0.95376,z=74,r=0.0808,t=0,bg="#2b3048"},
{n="Icon",c="ImageLabel",x=0.02342,y=0.09056,w=0.05856,h=0.34682,z=75,img="UI_Admin_Money",fit=true},
{n="StatName",c="TextLabel",x=0.09336,y=0.17726,w=0.07738,h=0.17341,z=76,txt="Cash",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="NowLabel",c="TextLabel",x=0.80705,y=0.1869,w=0.1679,h=0.15414,z=77,txt="Now: $12.4M",size=16,col="#6dff7e",font="M",ax="r",ol=true},
{n="CashBox",c="TextBox",x=0.02342,y=0.47592,w=0.63435,h=0.42389,z=478,ph="Amount, e.g. 2Qa",size=15,pad={0.0359,0.2869},tall=false},
{n="GiveCashButton",c="TextButton",x=0.67892,y=0.47592,w=0.29766,h=0.42389,z=81,k={
{n="Fill",c="Frame",x=-0.01093,y=-0.04545,w=1.02186,h=1.09091,z=81,r=0.2083,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=82,r=0.1818,t=0,bg="#1c5f17"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93182,z=83,r=0.1951,t=0,bg="#60cb58",bg2="#32ab29"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93182,z=84,img="214bdeef",it=0.949,tile={0.0765,0.3415},r=0.1951},
{n="Rim",c="Frame",x=0.01521,y=0.06327,w=0.96957,h=0.80527,z=85,t=1,r=0.1529,st={"#ffffff",0.0447},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.27964,y=0.28409,w=0.44071,h=0.36364,z=86,txt="Give cash",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="CashBoxBg",c="Frame",x=0.02342,y=0.47592,w=0.63435,h=0.42389,z=78,k={
{n="Fill",c="Frame",x=-0.00615,y=-0.05455,w=1.01231,h=1.10909,z=78,r=0.1926,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=79,r=0.1591,t=0,bg="#161927"}}}}},
{n="SpeedRow",c="Frame",x=0.19564,y=0.64098,w=0.78821,h=0.31743,z=87,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=87,r=0.1002,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.0039,y=0.02312,w=0.99219,h=0.95376,z=88,r=0.0808,t=0,bg="#2b3048"},
{n="Icon",c="ImageLabel",x=0.02342,y=0.09056,w=0.05856,h=0.34682,z=89,img="UI_Admin_SpeedBoost",fit=true},
{n="StatName",c="TextLabel",x=0.09336,y=0.17726,w=0.09532,h=0.17341,z=90,txt="Speed",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="NowLabel",c="TextLabel",x=0.84719,y=0.1869,w=0.12777,h=0.15414,z=91,txt="Now: 420",size=16,col="#6dff7e",font="M",ax="r",ol=true},
{n="SpeedBox",c="TextBox",x=0.02342,y=0.47592,w=0.63435,h=0.42389,z=492,ph="Amount, e.g. 10K",size=15,pad={0.0359,0.2869},tall=false},
{n="GiveSpeedButton",c="TextButton",x=0.67892,y=0.47592,w=0.29766,h=0.42389,z=95,k={
{n="Fill",c="Frame",x=-0.01093,y=-0.04545,w=1.02186,h=1.09091,z=95,r=0.2083,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=96,r=0.1818,t=0,bg="#1c5f17"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93182,z=97,r=0.1951,t=0,bg="#60cb58",bg2="#32ab29"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93182,z=98,img="214bdeef",it=0.949,tile={0.0765,0.3415},r=0.1951},
{n="Rim",c="Frame",x=0.01521,y=0.06327,w=0.96957,h=0.80527,z=99,t=1,r=0.1529,st={"#ffffff",0.0447},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.24952,y=0.28409,w=0.50096,h=0.36364,z=100,txt="Give speed",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="SpeedBoxBg",c="Frame",x=0.02342,y=0.47592,w=0.63435,h=0.42389,z=92,k={
{n="Fill",c="Frame",x=-0.00615,y=-0.05455,w=1.01231,h=1.10909,z=92,r=0.1926,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=93,r=0.1591,t=0,bg="#161927"}}}}}}},
{n="AnnounceSection",c="Frame",x=0,y=0,w=1,h=1,z=3,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=3,r=0.0398,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00769,y=0.11621,w=0.98462,h=0.87156,z=4,r=0.0316,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00769,y=0.13456,w=0.98462,h=0.85321,z=5,img="UI_Admin_Dots",it=0.965,tile={0.0247,0.0681}},
{n="Rim",c="Frame",x=0.01103,y=0.1211,w=0.97795,h=0.85872,z=6,t=1,r=0.0228,st={"#545b7a",0.0057},sta=0},
{n="Fill_3",c="Frame",x=0.01282,y=0.14679,w=0.16667,h=0.82875,z=30,r=0.0692,t=0,bg="#1a1d2c"}}},
{n="AnnounceField",c="Frame",x=0.19564,y=0.16391,w=0.78821,h=0.27156,z=45,k={
{n="AnnounceBox",c="TextBox",x=0,y=0,w=1,h=1,z=445,ph="Write your message...",size=16,pad={0.0228,0.1351},tall=true},
{n="AnnounceBoxBg",c="Frame",x=0,y=0,w=1,h=1,z=45,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=45,r=0.1059,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.0039,y=0.02703,w=0.99219,h=0.94595,z=46,r=0.0833,t=0,bg="#161927"},
{n="AnnounceCount",c="TextLabel",x=0.89562,y=0.71959,w=0.08421,h=0.1464,z=48,txt="38 / 150",size=13,col="#c9d0e2",font="M",ax="r",ol=false}}}}},
{n="SecondsBox",c="TextBox",x=0.19872,y=0.46483,w=0.25641,h=0.13456,z=449,ph="Seconds: default",size=14,pad={0.07,0.3011},tall=false},
{n="Fill",c="Frame",x=0.19744,y=0.63914,w=0.78462,h=0.15291,z=52,r=0.18,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.19872,y=0.6422,w=0.78205,h=0.14679,z=53,r=0.1667,t=0,bg="#ffd23f",bg2="#f0a400"},
{n="Icon",c="ImageLabel",x=0.21282,y=0.66667,w=0.04359,h=0.09786,z=54,img="UI_Admin_Announce",fit=true},
{n="Label",c="TextLabel",x=0.43194,y=0.69113,w=0.34638,h=0.04893,z=55,txt="Sale night in 5 minutes, be ready!",size=16,col="#ffffff",font="M",ax="c",ol=true},
{n="SendAllButton",c="TextButton",x=0.19872,y=0.82569,w=0.5641,h=0.14067,z=56,k={
{n="Fill",c="Frame",x=-0.00455,y=-0.04348,w=1.00909,h=1.08696,z=56,r=0.2,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=57,r=0.1739,t=0,bg="#4c0e19"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=58,r=0.186,t=0,bg="#ad495b",bg2="#89182d"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=59,img="214bdeef",it=0.949,tile={0.0318,0.3256},r=0.186},
{n="Rim",c="Frame",x=0.00649,y=0.06209,w=0.98702,h=0.81061,z=60,t=1,r=0.1433,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.32244,y=0.28261,w=0.35511,h=0.36957,z=61,txt="Send to all servers",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="ClearAnnounceButton",c="TextButton",x=0.77564,y=0.82569,w=0.20513,h=0.14067,z=62,k={
{n="Fill",c="Frame",x=-0.0125,y=-0.04348,w=1.025,h=1.08696,z=62,r=0.2,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=63,r=0.1739,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93478,z=64,r=0.186,t=0,bg="#626679",bg2="#353a4f"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93478,z=65,img="214bdeef",it=0.949,tile={0.0875,0.3256},r=0.186},
{n="Rim",c="Frame",x=0.01785,y=0.06209,w=0.9643,h=0.81061,z=66,t=1,r=0.1433,st={"#ffffff",0.0444},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.19055,y=0.30435,w=0.61891,h=0.32609,z=67,txt="Clear banner",size=15,col="#ffffff",font="M",ax="c",ol=true}}},
{n="SecondsBoxBg",c="Frame",x=0.19872,y=0.46483,w=0.25641,h=0.13456,z=49,k={
{n="Fill",c="Frame",x=-0.012,y=-0.05455,w=1.024,h=1.10909,z=49,r=0.1926,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=50,r=0.1591,t=0,bg="#161927"}}}}},
{n="PollsSection",c="Frame",x=0,y=0,w=1,h=1,z=3,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=3,r=0.0398,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00769,y=0.11621,w=0.98462,h=0.87156,z=4,r=0.0316,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00769,y=0.13456,w=0.98462,h=0.85321,z=5,img="UI_Admin_Dots",it=0.965,tile={0.0247,0.0681}},
{n="Rim",c="Frame",x=0.01103,y=0.1211,w=0.97795,h=0.85872,z=6,t=1,r=0.0228,st={"#545b7a",0.0057},sta=0},
{n="Fill_3",c="Frame",x=0.01282,y=0.14679,w=0.16667,h=0.82875,z=30,r=0.0692,t=0,bg="#1a1d2c"}}},
{n="PollQuestionBox",c="TextBox",x=0.19872,y=0.16208,w=0.78205,h=0.13456,z=445,ph="Which zone should we update next?",size=15,pad={0.023,0.2869},tall=false},
{n="AnswerBox1Row",c="Frame",x=0.19872,y=0.33333,w=0.3859,h=0.13456,z=48,k={
{n="AnswerBox1",c="TextBox",x=0,y=0,w=1,h=1,z=448,ph="Zone 2",size=15,pad={0.0465,0.2869},tall=false},
{n="AnswerBox1Bg",c="Frame",x=0,y=0,w=1,h=1,z=48,k={
{n="Fill",c="Frame",x=-0.00797,y=-0.05455,w=1.01595,h=1.10909,z=48,r=0.1926,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=49,r=0.1591,t=0,bg="#161927"}}}}},
{n="AnswerBox2Row",c="Frame",x=0.59487,y=0.33333,w=0.3859,h=0.13456,z=51,k={
{n="AnswerBox2",c="TextBox",x=0,y=0,w=1,h=1,z=451,ph="Zone 5",size=15,pad={0.0465,0.2869},tall=false},
{n="AnswerBox2Bg",c="Frame",x=0,y=0,w=1,h=1,z=51,k={
{n="Fill",c="Frame",x=-0.00797,y=-0.05455,w=1.01595,h=1.10909,z=51,r=0.1926,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=52,r=0.1591,t=0,bg="#161927"}}}}},
{n="AnswerBox3Row",c="Frame",x=0.19872,y=0.50459,w=0.3859,h=0.13456,z=54,k={
{n="AnswerBox3",c="TextBox",x=0,y=0,w=1,h=1,z=454,ph="Zone 6",size=15,pad={0.0465,0.2869},tall=false},
{n="AnswerBox3Bg",c="Frame",x=0,y=0,w=1,h=1,z=54,k={
{n="Fill",c="Frame",x=-0.00797,y=-0.05455,w=1.01595,h=1.10909,z=54,r=0.1926,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=55,r=0.1591,t=0,bg="#161927"}}}}},
{n="AnswerBox4Row",c="Frame",x=0.59487,y=0.50459,w=0.3859,h=0.13456,z=57,k={
{n="AnswerBox4",c="TextBox",x=0,y=0,w=1,h=1,z=457,ph="Answer 4 (optional)",size=15,pad={0.0465,0.2869},tall=false},
{n="AnswerBox4Bg",c="Frame",x=0,y=0,w=1,h=1,z=57,k={
{n="Fill",c="Frame",x=-0.00797,y=-0.05455,w=1.01595,h=1.10909,z=57,r=0.1926,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=58,r=0.1591,t=0,bg="#161927"}}}}},
{n="PollDurationList",c="ScrollingFrame",x=0.19103,y=0.66667,w=0.4641,h=0.17737,z=60,grid={0.30387,0.75862,0.02486,0.13793,0.01657,0.10345},template="Sample_30S",need={"Label","Selected"},k={
{n="Sample_30S",c="TextButton",x=0.01657,y=0.10345,w=0.30387,h=0.75862,z=60,order=1,sample=true,k={
{n="Fill",c="Frame",x=-0.01818,y=-0.04545,w=1.03636,h=1.09091,z=60,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=61,r=0.1591,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95455,z=62,r=0.1667,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.02531,y=0.06327,w=0.94938,h=0.828,z=63,t=1,r=0.1212,st={"#ffffff",0.0435},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.3458,y=0.30682,w=0.30841,h=0.34091,z=64,txt="30 s",size=15,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_1Min",c="TextButton",x=0.3453,y=0.10345,w=0.30387,h=0.75862,z=65,order=2,sample=true,k={
{n="Fill",c="Frame",x=-0.01818,y=-0.04545,w=1.03636,h=1.09091,z=65,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=66,r=0.1591,t=0,bg="#184680"},
{n="Fill_3",c="Frame",x=0,y=0.03409,w=1,h=0.96591,z=67,r=0.1647,t=0,bg="#59a2ff",bg2="#2a7de6"},
{n="Pattern",c="ImageLabel",x=0,y=0.03409,w=1,h=0.96591,z=68,img="214bdeef",it=0.949,tile={0.1273,0.3294},r=0.1647},
{n="Fill_4",c="Frame",x=0,y=0.03409,w=1,h=0.11591,z=69,r=0.5,t=0.706,bg="#05060a"},
{n="Rim",c="Frame",x=0.02531,y=0.09736,w=0.94938,h=0.83936,z=70,t=1,r=0.1196,st={"#ffffff",0.0429},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.31,y=0.34659,w=0.38,h=0.34091,z=71,txt="1 min",size=15,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_2Min",c="TextButton",x=0.67403,y=0.10345,w=0.30387,h=0.75862,z=72,order=3,sample=true,k={
{n="Fill",c="Frame",x=-0.01818,y=-0.04545,w=1.03636,h=1.09091,z=72,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=73,r=0.1591,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95455,z=74,r=0.1667,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.02531,y=0.06327,w=0.94938,h=0.828,z=75,t=1,r=0.1212,st={"#ffffff",0.0435},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.29807,y=0.30682,w=0.40386,h=0.34091,z=76,txt="2 min",size=15,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="PollLive",c="Frame",x=0.67308,y=0.68502,w=0.30769,h=0.13456,z=77,k={
{n="EndPollButton",c="TextButton",x=0,y=0,w=1,h=1,z=77,k={
{n="Fill",c="Frame",x=-0.00833,y=-0.04545,w=1.01667,h=1.09091,z=77,r=0.2083,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=78,r=0.1818,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93182,z=79,r=0.1951,t=0,bg="#975563",bg2="#702636"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93182,z=80,img="214bdeef",it=0.949,tile={0.0583,0.3415},r=0.1951},
{n="Rim",c="Frame",x=0.0116,y=0.06327,w=0.9768,h=0.80527,z=81,t=1,r=0.1529,st={"#ffffff",0.0447},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.2751,y=0.29545,w=0.44979,h=0.34091,z=82,txt="End poll (0:41)",size=15,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="LaunchPollButton",c="TextButton",x=0.19872,y=0.83792,w=0.78205,h=0.13761,z=83,k={
{n="Fill",c="Frame",x=-0.00328,y=-0.04444,w=1.00656,h=1.08889,z=83,r=0.2041,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=84,r=0.1778,t=0,bg="#1c5f17"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.93333,z=85,r=0.1905,t=0,bg="#60cb58",bg2="#32ab29"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.93333,z=86,img="214bdeef",it=0.949,tile={0.023,0.3333},r=0.1905},
{n="Rim",c="Frame",x=0.00462,y=0.06267,w=0.99075,h=0.808,z=87,t=1,r=0.148,st={"#ffffff",0.0446},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.43475,y=0.27778,w=0.13049,h=0.37778,z=88,txt="Start poll",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="PollQuestionBoxBg",c="Frame",x=0.19872,y=0.16208,w=0.78205,h=0.13456,z=45,k={
{n="Fill",c="Frame",x=-0.00393,y=-0.05455,w=1.00787,h=1.10909,z=45,r=0.1926,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=46,r=0.1591,t=0,bg="#161927"}}}}},
{n="MailSection",c="Frame",x=0,y=0,w=1,h=1,z=3,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=3,r=0.0398,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00769,y=0.11621,w=0.98462,h=0.87156,z=4,r=0.0316,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00769,y=0.13456,w=0.98462,h=0.85321,z=5,img="UI_Admin_Dots",it=0.965,tile={0.0247,0.0681}},
{n="Rim",c="Frame",x=0.01103,y=0.1211,w=0.97795,h=0.85872,z=6,t=1,r=0.0228,st={"#545b7a",0.0057},sta=0},
{n="Fill_3",c="Frame",x=0.01282,y=0.14679,w=0.16667,h=0.82875,z=30,r=0.0692,t=0,bg="#1a1d2c"}}},
{n="DayList",c="ScrollingFrame",x=0.19103,y=0.14067,w=0.79872,h=0.17737,z=44,grid={0.23596,0.75862,0.01124,0.13793,0.00963,0.10345},template="Sample_Today",need={"DayButton"},k={
{n="Sample_Today",c="Frame",x=0.00963,y=0.10345,w=0.23596,h=0.75862,z=44,order=1,sample=true,k={
{n="DayButton",c="TextButton",x=0,y=0,w=1,h=1,z=44,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04545,w=1.02721,h=1.09091,z=44,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=45,r=0.1591,t=0,bg="#184680"},
{n="Fill_3",c="Frame",x=0,y=0.03409,w=1,h=0.96591,z=46,r=0.1647,t=0,bg="#59a2ff",bg2="#2a7de6"},
{n="Pattern",c="ImageLabel",x=0,y=0.03409,w=1,h=0.96591,z=47,img="214bdeef",it=0.949,tile={0.0952,0.3294},r=0.1647},
{n="Fill_4",c="Frame",x=0,y=0.03409,w=1,h=0.11591,z=48,r=0.5,t=0.706,bg="#05060a"},
{n="Rim",c="Frame",x=0.01894,y=0.09736,w=0.96212,h=0.83936,z=49,t=1,r=0.1196,st={"#ffffff",0.0429},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.34532,y=0.35795,w=0.30935,h=0.31818,z=50,txt="Today",size=14,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_Yesterday",c="Frame",x=0.25682,y=0.10345,w=0.23596,h=0.75862,z=51,order=2,sample=true,k={
{n="DayButton",c="TextButton",x=0,y=0,w=1,h=1,z=51,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04545,w=1.02721,h=1.09091,z=51,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=52,r=0.1591,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95455,z=53,r=0.1667,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.01894,y=0.06327,w=0.96212,h=0.828,z=54,t=1,r=0.1212,st={"#ffffff",0.0435},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.25068,y=0.31818,w=0.49864,h=0.31818,z=55,txt="Yesterday",size=14,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_2Days",c="Frame",x=0.50401,y=0.10345,w=0.23596,h=0.75862,z=56,order=3,sample=true,k={
{n="DayButton",c="TextButton",x=0,y=0,w=1,h=1,z=56,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04545,w=1.02721,h=1.09091,z=56,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=57,r=0.1591,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95455,z=58,r=0.1667,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.01894,y=0.06327,w=0.96212,h=0.828,z=59,t=1,r=0.1212,st={"#ffffff",0.0435},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.33818,y=0.31818,w=0.32364,h=0.31818,z=60,txt="2 days",size=14,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_Older",c="Frame",x=0.7512,y=0.10345,w=0.23596,h=0.75862,z=61,order=4,sample=true,k={
{n="DayButton",c="TextButton",x=0,y=0,w=1,h=1,z=61,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04545,w=1.02721,h=1.09091,z=61,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=62,r=0.1591,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95455,z=63,r=0.1667,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.01894,y=0.06327,w=0.96212,h=0.828,z=64,t=1,r=0.1212,st={"#ffffff",0.0435},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.35782,y=0.31818,w=0.28435,h=0.31818,z=65,txt="Older",size=14,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="MailList",c="ScrollingFrame",x=0.18795,y=0.29847,w=0.80615,h=0.67523,z=66,grid={0.97774,0.30254,0.01272,0.01449,0.00954,0.02717},template="Sample_0",need={"SenderName","When","MessageText","Avatar"},k={
{n="Sample_0",c="Frame",x=0.00954,y=0.02717,w=0.97774,h=0.30254,z=66,order=1,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=66,r=0.1407,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.0039,y=0.03593,w=0.99219,h=0.92814,z=67,r=0.1129,t=0,bg="#2b3048"},
{n="Avatar",c="ImageLabel",x=0.02505,y=0.23054,w=0.05856,h=0.53892,z=68,bg="#b36be0",r=0.5,img=""},
{n="SenderName",c="TextLabel",x=0.09662,y=0.22305,w=0.07397,h=0.22455,z=69,txt="Moon",size=15,col="#ffffff",font="M",ax="l",ol=true},
{n="When",c="TextLabel",x=0.89997,y=0.23428,w=0.07824,h=0.2021,z=70,txt="2h ago",size=13.5,col="#c9d0e2",font="M",ax="r",ol=false},
{n="MessageText",c="TextLabel",x=0.09662,y=0.57485,w=0.46251,h=0.20958,z=71,txt="The truck got stuck behind the fountain.",size=14,col="#dfe3f0",font="M",ax="l",ol=false}}},
{n="Sample_1",c="Frame",x=0.00954,y=0.3442,w=0.97774,h=0.30254,z=72,order=2,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=72,r=0.1407,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.0039,y=0.03593,w=0.99219,h=0.92814,z=73,r=0.1129,t=0,bg="#2b3048"},
{n="Avatar",c="ImageLabel",x=0.02505,y=0.23054,w=0.05856,h=0.53892,z=74,bg="#ef8a3c",r=0.5,img=""},
{n="SenderName",c="TextLabel",x=0.09662,y=0.22305,w=0.11666,h=0.22455,z=75,txt="Pixel Fox",size=15,col="#ffffff",font="M",ax="l",ol=true},
{n="When",c="TextLabel",x=0.89997,y=0.23428,w=0.07824,h=0.2021,z=76,txt="5h ago",size=13.5,col="#c9d0e2",font="M",ax="r",ol=false},
{n="MessageText",c="TextLabel",x=0.09662,y=0.57485,w=0.37882,h=0.20958,z=77,txt="Can we get a pet that follows us?",size=14,col="#dfe3f0",font="M",ax="l",ol=false}}},
{n="Sample_2",c="Frame",x=0.00954,y=0.66123,w=0.97774,h=0.30254,z=78,order=3,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=78,r=0.1407,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.0039,y=0.03593,w=0.99219,h=0.92814,z=79,r=0.1129,t=0,bg="#2b3048"},
{n="Avatar",c="ImageLabel",x=0.02505,y=0.23054,w=0.05856,h=0.53892,z=80,bg="#e85d75",r=0.5,img=""},
{n="SenderName",c="TextLabel",x=0.09662,y=0.22305,w=0.13033,h=0.22455,z=81,txt="Speedy Jo",size=15,col="#ffffff",font="M",ax="l",ol=true},
{n="When",c="TextLabel",x=0.90338,y=0.23428,w=0.07482,h=0.2021,z=82,txt="1d ago",size=13.5,col="#c9d0e2",font="M",ax="r",ol=false},
{n="MessageText",c="TextLabel",x=0.09662,y=0.57485,w=0.44458,h=0.20958,z=83,txt="I love the new shop! More skins please.",size=14,col="#dfe3f0",font="M",ax="l",ol=false}}}}}}},
{n="LogSection",c="Frame",x=0,y=0,w=1,h=1,z=3,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=3,r=0.0398,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00769,y=0.11621,w=0.98462,h=0.87156,z=4,r=0.0316,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00769,y=0.13456,w=0.98462,h=0.85321,z=5,img="UI_Admin_Dots",it=0.965,tile={0.0247,0.0681}},
{n="Rim",c="Frame",x=0.01103,y=0.1211,w=0.97795,h=0.85872,z=6,t=1,r=0.0228,st={"#545b7a",0.0057},sta=0},
{n="Fill_3",c="Frame",x=0.01282,y=0.14679,w=0.16667,h=0.82875,z=30,r=0.0692,t=0,bg="#1a1d2c"}}},
{n="FilterAll",c="TextButton",x=0.19872,y=0.15902,w=0.18846,h=0.13456,z=44,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04545,w=1.02721,h=1.09091,z=44,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=45,r=0.1591,t=0,bg="#184680"},
{n="Fill_3",c="Frame",x=0,y=0.03409,w=1,h=0.96591,z=46,r=0.1647,t=0,bg="#59a2ff",bg2="#2a7de6"},
{n="Pattern",c="ImageLabel",x=0,y=0.03409,w=1,h=0.96591,z=47,img="214bdeef",it=0.949,tile={0.0952,0.3294},r=0.1647},
{n="Fill_4",c="Frame",x=0,y=0.03409,w=1,h=0.11591,z=48,r=0.5,t=0.706,bg="#05060a"},
{n="Rim",c="Frame",x=0.01894,y=0.09736,w=0.96212,h=0.83936,z=49,t=1,r=0.1196,st={"#ffffff",0.0429},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.42389,y=0.35795,w=0.15221,h=0.31818,z=50,txt="All",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="FilterMe",c="TextButton",x=0.39615,y=0.15902,w=0.18846,h=0.13456,z=51,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04545,w=1.02721,h=1.09091,z=51,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=52,r=0.1591,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95455,z=53,r=0.1667,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.01894,y=0.06327,w=0.96212,h=0.828,z=54,t=1,r=0.1212,st={"#ffffff",0.0435},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.41675,y=0.31818,w=0.1665,h=0.31818,z=55,txt="Me",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="FilterBans",c="TextButton",x=0.59359,y=0.15902,w=0.18846,h=0.13456,z=56,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04545,w=1.02721,h=1.09091,z=56,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=57,r=0.1591,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95455,z=58,r=0.1667,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.01894,y=0.06327,w=0.96212,h=0.828,z=59,t=1,r=0.1212,st={"#ffffff",0.0435},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.37032,y=0.31818,w=0.25935,h=0.31818,z=60,txt="Bans",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="FilterEvents",c="TextButton",x=0.79103,y=0.15902,w=0.18846,h=0.13456,z=61,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.04545,w=1.02721,h=1.09091,z=61,r=0.1875,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=62,r=0.1591,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95455,z=63,r=0.1667,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.01894,y=0.06327,w=0.96212,h=0.828,z=64,t=1,r=0.1212,st={"#ffffff",0.0435},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.32747,y=0.31818,w=0.34507,h=0.31818,z=65,txt="Events",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="LogList",c="ScrollingFrame",x=0.19103,y=0.30581,w=0.8,h=0.67278,z=66,grid={0.97756,0.17273,0.01282,0.01818,0.00962,0.02727},template="Sample_0",need={"Time","Who","Action","Server"},k={
{n="Sample_0",c="Frame",x=0.00962,y=0.02727,w=0.97756,h=0.17273,z=66,order=1,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=66,r=0.1579,t=0,bg="#2b3048"},
{n="Time",c="TextLabel",x=0.01639,y=0.32895,w=0.05734,h=0.34211,z=67,txt="14:32",size=13,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.1,y=0.31579,w=0.05303,h=0.36842,z=68,txt="Bolt",size=14,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.18525,y=0.31579,w=0.42742,h=0.36842,z=69,txt="GiveItem > Night Owl  Treasure Chest",size=14,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.93918,y=0.32895,w=0.04443,h=0.34211,z=70,txt="this",size=13,col="#c9d0e2",font="M",ax="r",ol=false}}},
{n="Sample_1",c="Frame",x=0.00962,y=0.21818,w=0.97756,h=0.17273,z=71,order=2,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=71,r=0.1579,t=0,bg="#242940"},
{n="Time",c="TextLabel",x=0.01639,y=0.32895,w=0.05906,h=0.34211,z=72,txt="14:30",size=13,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.1,y=0.31579,w=0.05303,h=0.36842,z=73,txt="Bolt",size=14,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.18525,y=0.31579,w=0.24582,h=0.36842,z=74,txt="StartEvent  Cloverfall",size=14,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.93918,y=0.32895,w=0.04443,h=0.34211,z=75,txt="this",size=13,col="#c9d0e2",font="M",ax="r",ol=false}}},
{n="Sample_2",c="Frame",x=0.00962,y=0.40909,w=0.97756,h=0.17273,z=76,order=3,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=76,r=0.1579,t=0,bg="#2b3048"},
{n="Time",c="TextLabel",x=0.01639,y=0.32895,w=0.05303,h=0.34211,z=77,txt="14:21",size=13,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.1,y=0.31579,w=0.05303,h=0.36842,z=78,txt="Bolt",size=14,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.18525,y=0.31579,w=0.27422,h=0.36842,z=79,txt="Teleport > Moon  zone 3",size=14,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.93918,y=0.32895,w=0.04443,h=0.34211,z=80,txt="this",size=13,col="#c9d0e2",font="M",ax="r",ol=false}}},
{n="Sample_3",c="Frame",x=0.00962,y=0.6,w=0.97756,h=0.17273,z=81,order=4,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=81,r=0.1579,t=0,bg="#242940"},
{n="Time",c="TextLabel",x=0.01639,y=0.32895,w=0.0582,h=0.34211,z=82,txt="14:02",size=13,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.1,y=0.31579,w=0.05303,h=0.36842,z=83,txt="Bolt",size=14,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.18525,y=0.31579,w=0.34996,h=0.36842,z=84,txt="Announce  Sale night in 5 min!",size=14,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.95295,y=0.32895,w=0.03066,h=0.34211,z=85,txt="all",size=13,col="#c9d0e2",font="M",ax="r",ol=false}}},
{n="Sample_4",c="Frame",x=0.00962,y=0.79091,w=0.97756,h=0.17273,z=86,order=5,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=86,r=0.1579,t=0,bg="#2b3048"},
{n="Time",c="TextLabel",x=0.01639,y=0.32895,w=0.0582,h=0.34211,z=87,txt="13:47",size=13,col="#c9d0e2",font="M",ax="l",ol=false},
{n="Who",c="TextLabel",x=0.1,y=0.31579,w=0.05303,h=0.36842,z=88,txt="Bolt",size=14,col="#ffffff",font="M",ax="l",ol=false},
{n="Action",c="TextLabel",x=0.18525,y=0.31579,w=0.25012,h=0.36842,z=89,txt="ResetStat > Zoe  Cash",size=14,col="#ffffff",font="M",ax="l",ol=false},
{n="Server",c="TextLabel",x=0.93918,y=0.32895,w=0.04443,h=0.34211,z=90,txt="this",size=13,col="#c9d0e2",font="M",ax="r",ol=false}}}}}}},
{n="DangerSection",c="Frame",x=0,y=0,w=1,h=1,z=3,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=3,r=0.0398,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00769,y=0.11621,w=0.98462,h=0.87156,z=4,r=0.0316,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00769,y=0.13456,w=0.98462,h=0.85321,z=5,img="UI_Admin_Dots",it=0.965,tile={0.0247,0.0681}},
{n="Rim",c="Frame",x=0.01103,y=0.1211,w=0.97795,h=0.85872,z=6,t=1,r=0.0228,st={"#545b7a",0.0057},sta=0},
{n="Fill_3",c="Frame",x=0.01282,y=0.14679,w=0.16667,h=0.82875,z=37,r=0.0692,t=0,bg="#1a1d2c"}}},
{n="ResetList",c="ScrollingFrame",x=0.19103,y=0.14679,w=0.8,h=0.53823,z=51,grid={0.48237,0.27273,0.01282,0.05114,0.00962,0.03409},template="Sample_Cash",need={"EntryName","ResetItemButton"},k={
{n="Sample_Cash",c="Frame",x=0.00962,y=0.03409,w=0.48237,h=0.27273,z=51,order=1,sample=true,k={
{n="ResetItemButton",c="TextButton",x=0,y=0,w=1,h=1,z=51,k={
{n="Fill",c="Frame",x=-0.00664,y=-0.04167,w=1.01329,h=1.08333,z=51,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=52,r=0.1458,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95833,z=53,r=0.1522,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.00973,y=0.061,w=0.98054,h=0.83633,z=54,t=1,r=0.1064,st={"#ffffff",0.043},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.81603,y=0.33333,w=0.1441,h=0.29167,z=56,txt="Reset",size=14,col="#ff8a98",font="M",ax="r",ol=true}}},
{n="EntryName",c="TextLabel",x=0.03987,y=0.32292,w=0.13364,h=0.3125,z=55,txt="Cash",size=15,col="#ffffff",font="M",ax="l",ol=true}}},
{n="Sample_Speed",c="Frame",x=0.50481,y=0.03409,w=0.48237,h=0.27273,z=57,order=2,sample=true,k={
{n="ResetItemButton",c="TextButton",x=0,y=0,w=1,h=1,z=57,k={
{n="Fill",c="Frame",x=-0.00664,y=-0.04167,w=1.01329,h=1.08333,z=57,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=58,r=0.1458,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95833,z=59,r=0.1522,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.00973,y=0.061,w=0.98054,h=0.83633,z=60,t=1,r=0.1064,st={"#ffffff",0.043},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.81603,y=0.33333,w=0.1441,h=0.29167,z=62,txt="Reset",size=14,col="#ff8a98",font="M",ax="r",ol=true}}},
{n="EntryName",c="TextLabel",x=0.03987,y=0.32292,w=0.16503,h=0.3125,z=61,txt="Speed",size=15,col="#ffffff",font="M",ax="l",ol=true}}},
{n="Sample_BaseLevels",c="Frame",x=0.00962,y=0.35795,w=0.48237,h=0.27273,z=63,order=3,sample=true,k={
{n="ResetItemButton",c="TextButton",x=0,y=0,w=1,h=1,z=63,k={
{n="Fill",c="Frame",x=-0.00664,y=-0.04167,w=1.01329,h=1.08333,z=63,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=64,r=0.1458,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95833,z=65,r=0.1522,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.00973,y=0.061,w=0.98054,h=0.83633,z=66,t=1,r=0.1064,st={"#ffffff",0.043},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.81603,y=0.33333,w=0.1441,h=0.29167,z=68,txt="Reset",size=14,col="#ff8a98",font="M",ax="r",ol=true}}},
{n="EntryName",c="TextLabel",x=0.03987,y=0.32292,w=0.29061,h=0.3125,z=67,txt="Base levels",size=15,col="#ffffff",font="M",ax="l",ol=true}}},
{n="Sample_GivenTitles",c="Frame",x=0.50481,y=0.35795,w=0.48237,h=0.27273,z=69,order=4,sample=true,k={
{n="ResetItemButton",c="TextButton",x=0,y=0,w=1,h=1,z=69,k={
{n="Fill",c="Frame",x=-0.00664,y=-0.04167,w=1.01329,h=1.08333,z=69,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=70,r=0.1458,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95833,z=71,r=0.1522,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.00973,y=0.061,w=0.98054,h=0.83633,z=72,t=1,r=0.1064,st={"#ffffff",0.043},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.81603,y=0.33333,w=0.1441,h=0.29167,z=74,txt="Reset",size=14,col="#ff8a98",font="M",ax="r",ol=true}}},
{n="EntryName",c="TextLabel",x=0.03987,y=0.32292,w=0.29236,h=0.3125,z=73,txt="Given titles",size=15,col="#ffffff",font="M",ax="l",ol=true}}},
{n="Sample_TargetBoosts",c="Frame",x=0.00962,y=0.68182,w=0.48237,h=0.27273,z=75,order=5,sample=true,k={
{n="ResetItemButton",c="TextButton",x=0,y=0,w=1,h=1,z=75,k={
{n="Fill",c="Frame",x=-0.00664,y=-0.04167,w=1.01329,h=1.08333,z=75,r=0.1731,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=76,r=0.1458,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95833,z=77,r=0.1522,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.00973,y=0.061,w=0.98054,h=0.83633,z=78,t=1,r=0.1064,st={"#ffffff",0.043},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.81603,y=0.33333,w=0.1441,h=0.29167,z=80,txt="Reset",size=14,col="#ff8a98",font="M",ax="r",ol=true}}},
{n="EntryName",c="TextLabel",x=0.03987,y=0.32292,w=0.35689,h=0.3125,z=79,txt="Target boosts",size=15,col="#ffffff",font="M",ax="l",ol=true}}}}},
{n="Fill",c="Frame",x=0.19615,y=0.7156,w=0.78718,h=0.25688,z=81,r=0.119,t=0,bg="#e8324f"},
{n="Fill_2",c="Frame",x=0.19872,y=0.72171,w=0.78205,h=0.24465,z=82,r=0.1,t=0,bg="#2a0c15"},
{n="Label",c="TextLabel",x=0.21795,y=0.7737,w=0.15926,h=0.05505,z=83,txt="Whole profile",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="Label_2",c="TextLabel",x=0.21795,y=0.87156,w=0.23061,h=0.04281,z=84,txt="You type RESET. No undo.",size=14,col="#ff9aa6",font="M",ax="l",ol=false},
{n="ResetRow",c="Frame",x=0.70769,y=0.77064,w=0.25641,h=0.15291,z=85,k={
{n="ResetProfileButton",c="TextButton",x=0,y=0,w=1,h=1,z=85,k={
{n="Fill",c="Frame",x=-0.01,y=-0.04,w=1.02,h=1.08,z=85,r=0.1852,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=86,r=0.16,t=0,bg="#741928"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=87,r=0.1702,t=0,bg="#ed5b72",bg2="#d12d47"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=88,img="214bdeef",it=0.949,tile={0.07,0.2979},r=0.1702},
{n="Rim",c="Frame",x=0.015,y=0.06,w=0.97,h=0.82,z=89,t=1,r=0.1268,st={"#ffffff",0.0439},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.31938,y=0.31,w=0.36125,h=0.32,z=90,txt="Reset all",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="TeleportSection",c="Frame",x=0,y=0,w=1,h=1,z=3,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=3,r=0.0398,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00769,y=0.11621,w=0.98462,h=0.87156,z=4,r=0.0316,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00769,y=0.13456,w=0.98462,h=0.85321,z=5,img="UI_Admin_Dots",it=0.965,tile={0.0247,0.0681}},
{n="Rim",c="Frame",x=0.01103,y=0.1211,w=0.97795,h=0.85872,z=6,t=1,r=0.0228,st={"#545b7a",0.0057},sta=0},
{n="Fill_3",c="Frame",x=0.01282,y=0.14679,w=0.16667,h=0.82875,z=37,r=0.0692,t=0,bg="#1a1d2c"}}},
{n="ZoneList",c="ScrollingFrame",x=0.19103,y=0.30581,w=0.79872,h=0.65749,z=73,grid={0.23596,0.44651,0.01124,0.04186,0.00963,0.02791},template="Sample_SafeZone",need={"EntryName","Selected"},k={
{n="Sample_SafeZone",c="TextButton",x=0.00963,y=0.02791,w=0.23596,h=0.44651,z=73,order=1,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.02083,w=1.02721,h=1.04167,z=73,r=0.09,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=74,r=0.0729,t=0,bg="#343948"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=75,r=0.0776,t=0,bg="#858ea5",bg2="#5d6781"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=76,img="214bdeef",it=0.949,tile={0.0952,0.1551},r=0.0776},
{n="Rim",c="Frame",x=0.03167,y=0.0485,w=0.93665,h=0.843,z=77,t=1,r=0.0314,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.30612,y=0.07292,w=0.38776,h=0.54167,z=78,img="UI_Admin_Teleport",fit=true},
{n="EntryName",c="TextLabel",x=0.25961,y=0.69792,w=0.48078,h=0.14583,z=79,txt="Safe zone",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Zone1",c="TextButton",x=0.25682,y=0.02791,w=0.23596,h=0.44651,z=80,order=2,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.02083,w=1.02721,h=1.04167,z=80,r=0.09,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=81,r=0.0729,t=0,bg="#643310"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=82,r=0.0776,t=0,bg="#d4854c",bg2="#b55c1c"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=83,img="214bdeef",it=0.949,tile={0.0952,0.1551},r=0.0776},
{n="Rim",c="Frame",x=0.03167,y=0.0485,w=0.93665,h=0.843,z=84,t=1,r=0.0314,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.30612,y=0.07292,w=0.38776,h=0.54167,z=85,img="item:ICON_Z1_Donut",fit=true},
{n="EntryName",c="TextLabel",x=0.33997,y=0.69792,w=0.32007,h=0.14583,z=86,txt="Zone 1",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Zone2",c="TextButton",x=0.50401,y=0.02791,w=0.23596,h=0.44651,z=87,order=3,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.02083,w=1.02721,h=1.04167,z=87,r=0.09,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=88,r=0.0729,t=0,bg="#15406b"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=89,r=0.0776,t=0,bg="#5599de",bg2="#2672c1"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=90,img="214bdeef",it=0.949,tile={0.0952,0.1551},r=0.0776},
{n="Rim",c="Frame",x=0.03167,y=0.0485,w=0.93665,h=0.843,z=91,t=1,r=0.0314,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.30612,y=0.07292,w=0.38776,h=0.54167,z=92,img="UI_Icon_Zone2",fit=true},
{n="EntryName",c="TextLabel",x=0.33104,y=0.69792,w=0.33793,h=0.14583,z=93,txt="Zone 2",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Zone3",c="TextButton",x=0.7512,y=0.02791,w=0.23596,h=0.44651,z=94,order=4,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.02083,w=1.02721,h=1.04167,z=94,r=0.09,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=95,r=0.0729,t=0,bg="#641e25"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=96,r=0.0776,t=0,bg="#d2626e",bg2="#b33543"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=97,img="214bdeef",it=0.949,tile={0.0952,0.1551},r=0.0776},
{n="Rim",c="Frame",x=0.03167,y=0.0485,w=0.93665,h=0.843,z=98,t=1,r=0.0314,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.30612,y=0.07292,w=0.38776,h=0.54167,z=99,img="UI_Icon_Zone3",fit=true},
{n="EntryName",c="TextLabel",x=0.33104,y=0.69792,w=0.33793,h=0.14583,z=100,txt="Zone 3",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Zone4",c="TextButton",x=0.00963,y=0.51628,w=0.23596,h=0.44651,z=101,order=5,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.02083,w=1.02721,h=1.04167,z=101,r=0.09,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=102,r=0.0729,t=0,bg="#50381e"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=103,r=0.0776,t=0,bg="#b38d63",bg2="#906636"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=104,img="214bdeef",it=0.949,tile={0.0952,0.1551},r=0.0776},
{n="Rim",c="Frame",x=0.03167,y=0.0485,w=0.93665,h=0.843,z=105,t=1,r=0.0314,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.30612,y=0.07292,w=0.38776,h=0.54167,z=106,img="UI_Icon_Zone4",fit=true},
{n="EntryName",c="TextLabel",x=0.32747,y=0.69792,w=0.34507,h=0.14583,z=107,txt="Zone 4",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Zone5",c="TextButton",x=0.25682,y=0.51628,w=0.23596,h=0.44651,z=108,order=6,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.02083,w=1.02721,h=1.04167,z=108,r=0.09,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=109,r=0.0729,t=0,bg="#392a6c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=110,r=0.0776,t=0,bg="#8e76e0",bg2="#674cc2"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=111,img="214bdeef",it=0.949,tile={0.0952,0.1551},r=0.0776},
{n="Rim",c="Frame",x=0.03167,y=0.0485,w=0.93665,h=0.843,z=112,t=1,r=0.0314,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.30612,y=0.07292,w=0.38776,h=0.54167,z=113,img="UI_Icon_Zone5",fit=true},
{n="EntryName",c="TextLabel",x=0.33104,y=0.69792,w=0.33793,h=0.14583,z=114,txt="Zone 5",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Sample_Zone6",c="TextButton",x=0.50401,y=0.51628,w=0.23596,h=0.44651,z=115,order=7,sample=true,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.02083,w=1.02721,h=1.04167,z=115,r=0.09,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=116,r=0.0729,t=0,bg="#104f47"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=117,r=0.0776,t=0,bg="#4cb1a5",bg2="#1c8e80"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=118,img="214bdeef",it=0.949,tile={0.0952,0.1551},r=0.0776},
{n="Rim",c="Frame",x=0.03167,y=0.0485,w=0.93665,h=0.843,z=119,t=1,r=0.0314,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.30612,y=0.07292,w=0.38776,h=0.54167,z=120,img="UI_Icon_Zone6",fit=true},
{n="EntryName",c="TextLabel",x=0.32925,y=0.69792,w=0.3415,h=0.14583,z=121,txt="Zone 6",size=14,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="TitlesSection",c="Frame",x=0,y=0,w=1,h=1,z=3,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=3,r=0.0398,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00769,y=0.11621,w=0.98462,h=0.87156,z=4,r=0.0316,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00769,y=0.13456,w=0.98462,h=0.85321,z=5,img="UI_Admin_Dots",it=0.965,tile={0.0247,0.0681}},
{n="Rim",c="Frame",x=0.01103,y=0.1211,w=0.97795,h=0.85872,z=6,t=1,r=0.0228,st={"#545b7a",0.0057},sta=0},
{n="Fill_3",c="Frame",x=0.01282,y=0.14679,w=0.16667,h=0.82875,z=37,r=0.0692,t=0,bg="#1a1d2c"}}},
{n="TitleOwnerButton",c="TextButton",x=0.19872,y=0.33028,w=0.18846,h=0.29358,z=73,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.02083,w=1.02721,h=1.04167,z=73,r=0.09,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=74,r=0.0729,t=0,bg="#6a4e0a"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=75,r=0.0776,t=0,bg="#ddb043",bg2="#bf8c12"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=76,img="214bdeef",it=0.949,tile={0.0952,0.1551},r=0.0776},
{n="Rim",c="Frame",x=0.03167,y=0.0485,w=0.93665,h=0.843,z=77,t=1,r=0.0314,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.31973,y=0.07292,w=0.35374,h=0.52083,z=78,img="UI_Admin_Titles",fit=true},
{n="Label",c="TextLabel",x=0.28818,y=0.70312,w=0.42364,h=0.15625,z=79,txt="OWNER",size=15,col="#ffffff",font="M",ax="c",ol=true}}},
{n="TitleOgButton",c="TextButton",x=0.39615,y=0.33028,w=0.18846,h=0.29358,z=80,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.02083,w=1.02721,h=1.04167,z=80,r=0.09,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=81,r=0.0729,t=0,bg="#422b76"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=82,r=0.0776,t=0,bg="#9d78f0",bg2="#774dd4"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=83,img="214bdeef",it=0.949,tile={0.0952,0.1551},r=0.0776},
{n="Rim",c="Frame",x=0.03167,y=0.0485,w=0.93665,h=0.843,z=84,t=1,r=0.0314,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.31973,y=0.07292,w=0.35374,h=0.52083,z=85,img="42d764a9",fit=true},
{n="Label",c="TextLabel",x=0.41139,y=0.70312,w=0.17721,h=0.15625,z=86,txt="OG",size=15,col="#ffffff",font="M",ax="c",ol=true}}},
{n="TitleTesterButton",c="TextButton",x=0.59359,y=0.33028,w=0.18846,h=0.29358,z=87,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.02083,w=1.02721,h=1.04167,z=87,r=0.09,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=88,r=0.0729,t=0,bg="#183e74"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=89,r=0.0776,t=0,bg="#5995ed",bg2="#2a6fd1"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=90,img="214bdeef",it=0.949,tile={0.0952,0.1551},r=0.0776},
{n="Rim",c="Frame",x=0.03167,y=0.0485,w=0.93665,h=0.843,z=91,t=1,r=0.0314,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.31973,y=0.07292,w=0.35374,h=0.52083,z=92,img="677fb272",fit=true},
{n="Label",c="TextLabel",x=0.29711,y=0.70312,w=0.40578,h=0.15625,z=93,txt="TESTER",size=15,col="#ffffff",font="M",ax="c",ol=true},
{n="Selected",c="Frame",x=0.03741,y=0.04167,w=0.93537,h=0.86979,z=94,k={
{n="Ring",c="Frame",x=0,y=0.01796,w=0.98909,h=0.98204,z=94,t=1,r=0.0244,st={"#ffffff",0.0366},sta=0},
{n="Check",c="ImageLabel",x=0.81091,y=0,w=0.18909,h=0.28647,z=95,img="1cdc016f",fit=true}}}}},
{n="TitleVipButton",c="TextButton",x=0.79103,y=0.33028,w=0.18846,h=0.29358,z=96,k={
{n="Fill",c="Frame",x=-0.01361,y=-0.02083,w=1.02721,h=1.04167,z=96,r=0.09,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=97,r=0.0729,t=0,bg="#68205f"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=98,r=0.0776,t=0,bg="#d965cb",bg2="#ba39ab"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=99,img="214bdeef",it=0.949,tile={0.0952,0.1551},r=0.0776},
{n="Rim",c="Frame",x=0.03167,y=0.0485,w=0.93665,h=0.843,z=100,t=1,r=0.0314,st={"#ffffff",0.0427},fade={0.725,0.216}},
{n="Icon",c="ImageLabel",x=0.31973,y=0.07292,w=0.35374,h=0.52083,z=101,img="9beff004",fit=true},
{n="Label",c="TextLabel",x=0.40068,y=0.70312,w=0.19864,h=0.15625,z=102,txt="VIP",size=15,col="#ffffff",font="M",ax="c",ol=true}}},
{n="Label",c="TextLabel",x=0.49127,y=0.68502,w=0.19696,h=0.04893,z=103,txt="Night Owl has: VIP",size=16,col="#c9d0e2",font="M",ax="c",ol=false},
{n="GiveTitleButton",c="TextButton",x=0.19872,y=0.79511,w=0.4641,h=0.15902,z=104,k={
{n="Fill",c="Frame",x=-0.00552,y=-0.03846,w=1.01105,h=1.07692,z=104,r=0.1786,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=105,r=0.1538,t=0,bg="#1c5f17"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=106,r=0.1637,t=0,bg="#60cb58",bg2="#32ab29"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=107,img="214bdeef",it=0.949,tile={0.0387,0.2864},r=0.1637},
{n="Rim",c="Frame",x=0.00849,y=0.05908,w=0.98303,h=0.82185,z=108,t=1,r=0.12,st={"#ffffff",0.0438},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.39223,y=0.30654,w=0.21554,h=0.32692,z=109,txt="Give title",size=17,col="#ffffff",font="M",ax="c",ol=true}}},
{n="RemoveTitleButton",c="TextButton",x=0.68846,y=0.79511,w=0.29231,h=0.15902,z=110,k={
{n="Fill",c="Frame",x=-0.00877,y=-0.03846,w=1.01754,h=1.07692,z=110,r=0.1786,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=111,r=0.1538,t=0,bg="#4c0e19"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=112,r=0.1637,t=0,bg="#ad495b",bg2="#89182d"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=113,img="214bdeef",it=0.949,tile={0.0614,0.2864},r=0.1637},
{n="Rim",c="Frame",x=0.01347,y=0.05908,w=0.97305,h=0.82185,z=114,t=1,r=0.12,st={"#ffffff",0.0438},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.25981,y=0.30654,w=0.48037,h=0.32692,z=115,txt="Remove title",size=17,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="BaseSection",c="Frame",x=0,y=0,w=1,h=1,z=3,vis=false,k={
{n="Backdrop",c="Frame",x=0,y=0,w=1,h=1,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=3,r=0.0398,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00769,y=0.11621,w=0.98462,h=0.87156,z=4,r=0.0316,t=0,bg="#262b40",bg2="#1e2234"},
{n="Dots",c="ImageLabel",x=0.00769,y=0.13456,w=0.98462,h=0.85321,z=5,img="UI_Admin_Dots",it=0.965,tile={0.0247,0.0681}},
{n="Rim",c="Frame",x=0.01103,y=0.1211,w=0.97795,h=0.85872,z=6,t=1,r=0.0228,st={"#545b7a",0.0057},sta=0},
{n="Fill_3",c="Frame",x=0.01282,y=0.14679,w=0.16667,h=0.82875,z=37,r=0.0692,t=0,bg="#1a1d2c"}}},
{n="TreadmillRow",c="Frame",x=0.19564,y=0.31682,w=0.78821,h=0.20428,z=73,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=73,r=0.1557,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.0039,y=0.03593,w=0.99219,h=0.92814,z=74,r=0.129,t=0,bg="#2b3048"},
{n="Label",c="TextLabel",x=0.0283,y=0.36527,w=0.14143,h=0.26946,z=75,txt="Treadmill",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="TreadmillLevelLabel",c="TextLabel",x=0.55345,y=0.37275,w=0.10129,h=0.25449,z=76,txt="Level 3",size=17,col="#ffffff",font="M",ax="c",ol=true},
{n="TreadmillMinusButton",c="TextButton",x=0.44144,y=0.14072,w=0.07807,h=0.71856,z=77,k={
{n="Fill",c="Frame",x=-0.04167,y=-0.04167,w=1.08333,h=1.08333,z=77,r=0.1923,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=78,r=0.1667,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95833,z=79,r=0.1739,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.061,y=0.061,w=0.878,h=0.83633,z=80,t=1,r=0.1313,st={"#ffffff",0.043},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.37083,y=0.22917,w=0.25833,h=0.5,z=81,txt="-",size=24,col="#ffffff",font="M",ax="c",ol=true}}},
{n="TreadmillPlusButton",c="TextButton",x=0.68868,y=0.14072,w=0.07807,h=0.71856,z=82,k={
{n="Fill",c="Frame",x=-0.04167,y=-0.04167,w=1.08333,h=1.08333,z=82,r=0.1923,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=83,r=0.1667,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95833,z=84,r=0.1739,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.061,y=0.061,w=0.878,h=0.83633,z=85,t=1,r=0.1313,st={"#ffffff",0.043},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.32161,y=0.22917,w=0.35677,h=0.5,z=86,txt="+",size=24,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="ShopLevelRow",c="Frame",x=0.19564,y=0.53089,w=0.78821,h=0.20428,z=87,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=87,r=0.1557,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.0039,y=0.03593,w=0.99219,h=0.92814,z=88,r=0.129,t=0,bg="#2b3048"},
{n="Label",c="TextLabel",x=0.0283,y=0.36527,w=0.15509,h=0.26946,z=89,txt="Shop level",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="ShopLevelLevelLabel",c="TextLabel",x=0.55345,y=0.37275,w=0.10129,h=0.25449,z=90,txt="Level 5",size=17,col="#ffffff",font="M",ax="c",ol=true},
{n="ShopLevelMinusButton",c="TextButton",x=0.44144,y=0.14072,w=0.07807,h=0.71856,z=91,k={
{n="Fill",c="Frame",x=-0.04167,y=-0.04167,w=1.08333,h=1.08333,z=91,r=0.1923,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=92,r=0.1667,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95833,z=93,r=0.1739,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.061,y=0.061,w=0.878,h=0.83633,z=94,t=1,r=0.1313,st={"#ffffff",0.043},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.37083,y=0.22917,w=0.25833,h=0.5,z=95,txt="-",size=24,col="#ffffff",font="M",ax="c",ol=true}}},
{n="ShopLevelPlusButton",c="TextButton",x=0.68868,y=0.14072,w=0.07807,h=0.71856,z=96,k={
{n="Fill",c="Frame",x=-0.04167,y=-0.04167,w=1.08333,h=1.08333,z=96,r=0.1923,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=97,r=0.1667,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95833,z=98,r=0.1739,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.061,y=0.061,w=0.878,h=0.83633,z=99,t=1,r=0.1313,st={"#ffffff",0.043},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.32161,y=0.22917,w=0.35677,h=0.5,z=100,txt="+",size=24,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="RayonsRow",c="Frame",x=0.19564,y=0.74495,w=0.78821,h=0.20428,z=101,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=101,r=0.1557,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.0039,y=0.03593,w=0.99219,h=0.92814,z=102,r=0.129,t=0,bg="#2b3048"},
{n="Label",c="TextLabel",x=0.0283,y=0.36527,w=0.11752,h=0.26946,z=103,txt="Shelves",size=18,col="#ffffff",font="M",ax="l",ol=true},
{n="RayonsLevelLabel",c="TextLabel",x=0.55345,y=0.37275,w=0.10129,h=0.25449,z=104,txt="Level 2",size=17,col="#ffffff",font="M",ax="c",ol=true},
{n="RayonsMinusButton",c="TextButton",x=0.44144,y=0.14072,w=0.07807,h=0.71856,z=105,k={
{n="Fill",c="Frame",x=-0.04167,y=-0.04167,w=1.08333,h=1.08333,z=105,r=0.1923,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=106,r=0.1667,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95833,z=107,r=0.1739,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.061,y=0.061,w=0.878,h=0.83633,z=108,t=1,r=0.1313,st={"#ffffff",0.043},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.37083,y=0.22917,w=0.25833,h=0.5,z=109,txt="-",size=24,col="#ffffff",font="M",ax="c",ol=true}}},
{n="RayonsPlusButton",c="TextButton",x=0.68868,y=0.14072,w=0.07807,h=0.71856,z=110,k={
{n="Fill",c="Frame",x=-0.04167,y=-0.04167,w=1.08333,h=1.08333,z=110,r=0.1923,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=111,r=0.1667,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.95833,z=112,r=0.1739,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.061,y=0.061,w=0.878,h=0.83633,z=113,t=1,r=0.1313,st={"#ffffff",0.043},fade={0.902,0.569}},
{n="Label",c="TextLabel",x=0.32161,y=0.22917,w=0.35677,h=0.5,z=114,txt="+",size=24,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="PlayerSubTabs",c="Frame",x=0.19872,y=0.15902,w=0.78205,h=0.13456,z=950,vis=false,k={
{n="SubMoneyButton",c="TextButton",x=0,y=0,w=0.24016,h=1,z=950,page="StatsSection",k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.1818,t=0,st={"#07080c",0.0455}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.1818,t=0,st={"#ffffff",0.0455},vis=true},
{n="Label",c="TextLabel",x=0,y=0.31818,w=1,h=0.36364,z=3,txt="Money",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="SubTeleportButton",c="TextButton",x=0.25328,y=0,w=0.24016,h=1,z=951,page="TeleportSection",k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.1818,t=0,st={"#07080c",0.0455}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.1818,t=0,st={"#ffffff",0.0455},vis=false},
{n="Label",c="TextLabel",x=0,y=0.31818,w=1,h=0.36364,z=3,txt="Teleport",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="SubTitlesButton",c="TextButton",x=0.50656,y=0,w=0.24016,h=1,z=952,page="TitlesSection",k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.1818,t=0,st={"#07080c",0.0455}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.1818,t=0,st={"#ffffff",0.0455},vis=false},
{n="Label",c="TextLabel",x=0,y=0.31818,w=1,h=0.36364,z=3,txt="Titles",size=16,col="#ffffff",font="M",ax="c",ol=true}}},
{n="SubBaseButton",c="TextButton",x=0.75984,y=0,w=0.24016,h=1,z=953,page="BaseSection",k={
{n="Base",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#4a5070",bg2="#373c55",r=0.1818,t=0,st={"#07080c",0.0455}},
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=2,bg="#5aa8ff",bg2="#1f6fe0",r=0.1818,t=0,st={"#ffffff",0.0455},vis=false},
{n="Label",c="TextLabel",x=0,y=0.31818,w=1,h=0.36364,z=3,txt="Base",size=16,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="Header",c="Frame",x=-0.00518,y=-0.01223,w=1.01036,h=0.17125,z=3,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=7,r=0.2321,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00513,y=0.07143,w=0.98974,h=0.85714,z=8,r=0.1875,t=0,bg="#FF6A80",bg2="#D22541"},
{n="Dots",c="ImageLabel",x=0.00513,y=0.07143,w=0.98974,h=0.85714,z=9,img="UI_Admin_Dots",it=0.937,tile={0.0246,0.3958}},
{n="Stripes",c="ImageLabel",x=0.25641,y=0.125,w=0.66667,h=0.75,z=10,img="UI_Admin_Stripes_42"},
{n="Rim",c="Frame",x=0.01103,y=0.15357,w=0.97795,h=0.69286,z=11,t=1,r=0.1392,st={"#ffffff",0.067},fade={0.725,0.157}},
{n="Icon",c="ImageLabel",x=0.01667,y=0.17857,w=0.04615,h=0.625,z=12,img="9beff004",fit=true},
{n="Title",c="TextLabel",x=0.06923,y=0.32143,w=0.25128,h=0.39286,z=13,txt="GIVE",size=22,col="#ffffff",font="L",ax="l",ol=true},
{n="LiveMenuButton",c="TextButton",x=0.41026,y=0,w=0.15641,h=1,z=14,k={
{n="Fill",c="Frame",x=-0.01639,y=0.08929,w=1.03279,h=0.82143,z=14,r=0.1739,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0.125,w=1,h=0.75,z=15,r=0.1429,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0.125,w=1,h=0.71429,z=16,r=0.15,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.02223,y=0.17343,w=0.95554,h=0.61743,z=17,t=1,r=0.1009,st={"#ffffff",0.0437},fade={0.902,0.569}},
{n="Fill_4",c="Frame",x=0.09836,y=0.39286,w=0.08197,h=0.17857,z=18,r=0.5,t=0,bg="#4dff66"},
{n="Label",c="TextLabel",x=0.22951,y=0.34821,w=0.42008,h=0.26786,z=19,txt="Live: 3",size=15,col="#ffffff",font="M",ax="l",ol=true},
{n="Icon",c="ImageLabel",x=0.81967,y=0.375,w=0.08197,h=0.21429,z=20,img="UI_Icon_Chevron",fit=true,rot=-90}}},
{n="PlayerMenuButton",c="TextButton",x=0.58205,y=0,w=0.23077,h=1,z=21,k={
{n="Fill",c="Frame",x=-0.01111,y=0.08929,w=1.02222,h=0.82143,z=21,r=0.1739,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0.125,w=1,h=0.75,z=22,r=0.1429,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0.125,w=1,h=0.71429,z=23,r=0.15,t=0,bg="#4b4f65",bg2="#373c53"},
{n="Rim",c="Frame",x=0.01507,y=0.17343,w=0.96987,h=0.61743,z=24,t=1,r=0.1009,st={"#ffffff",0.0437},fade={0.902,0.569}},
{n="Avatar",c="ImageLabel",x=0.03889,y=0.25,w=0.14444,h=0.46429,z=25,bg="#35b37e",r=0.5,img=""},
{n="TargetChipLabel",c="TextLabel",x=0.21111,y=0.34821,w=0.43056,h=0.26786,z=26,txt="Night Owl",size=15,col="#ffffff",font="M",ax="l",ol=true},
{n="Icon",c="ImageLabel",x=0.87778,y=0.375,w=0.05556,h=0.21429,z=27,img="UI_Icon_Chevron",fit=true,rot=-90}}},
{n="Fill_3",c="Frame",x=0.83026,y=0.225,w=0.08308,h=0.56786,z=28,r=0.2327,t=0,bg="#07080c"},
{n="Fill_4",c="Frame",x=0.83333,y=0.26786,w=0.07692,h=0.48214,z=29,r=0.1852,t=0,bg="#4d0c1a"},
{n="ContextBar",c="Frame",x=0.85072,y=0.39286,w=0.04215,h=0.25,z=30,k={
{n="EnvChip",c="TextLabel",x=0,y=0,w=1,h=1,z=30,txt="DEV",size=14,col="#ffffff",font="M",ax="c",ol=true}}},
{n="CloseButton",c="TextButton",x=0.92308,y=0,w=0.07179,h=1,z=31,k={
{n="Fill",c="Frame",x=0.10714,y=0.10714,w=0.78571,h=0.78571,z=31,r=0.1818,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.14286,y=0.14286,w=0.71429,h=0.71429,z=32,r=0.15,t=0,bg="#741928"},
{n="Fill_3",c="Frame",x=0.14286,y=0.14286,w=0.71429,h=0.66071,z=33,r=0.1622,t=0,bg="#ed5b72",bg2="#d12d47"},
{n="Pattern",c="ImageLabel",x=0.14286,y=0.14286,w=0.71429,h=0.66071,z=34,img="214bdeef",it=0.949,tile={0.35,0.3784},r=0.1622},
{n="Rim",c="Frame",x=0.19,y=0.19,w=0.62,h=0.56643,z=35,t=1,r=0.1122,st={"#ffffff",0.0454},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.32835,y=0.27679,w=0.3433,h=0.42857,z=36,txt="X",size=24,col="#ffffff",font="L",ax="c",ol=true}}}}},
{n="ResetConfirm",c="Frame",x=0.00259,y=0.14679,w=0.99482,h=0.84709,z=10,vis=false,k={
{n="ConfirmPanel",c="Frame",x=0.22266,y=0.03249,w=0.55469,h=0.85199,z=92,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=92,r=0.0508,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00704,y=0.01271,w=0.98592,h=0.97458,z=93,r=0.0391,t=0,bg="#2d3249",bg2="#232738"},
{n="Rim",c="Frame",x=0.01315,y=0.02373,w=0.97371,h=0.95254,z=94,t=1,r=0.0285,st={"#7b83a6",0.0071},sta=0},
{n="ConfirmText",c="TextLabel",x=0.22664,y=0.10593,w=0.54671,h=0.08475,z=95,txt="Reset all of Night Owl?",size=20,col="#ffffff",font="M",ax="c",ol=true},
{n="Label",c="TextLabel",x=0.16502,y=0.25424,w=0.66995,h=0.05932,z=96,txt="Type RESET to confirm. There is no undo.",size=14,col="#ff9aa6",font="M",ax="c",ol=false},
{n="ConfirmBox",c="TextBox",x=0.06338,y=0.37712,w=0.87324,h=0.19492,z=497,ph="RESET",size=17,pad={0.0376,0.269},tall=false},
{n="CancelButton",c="TextButton",x=0.06338,y=0.69915,w=0.42254,h=0.21186,z=100,k={
{n="Fill",c="Frame",x=-0.01111,y=-0.04,w=1.02222,h=1.08,z=100,r=0.1852,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=101,r=0.16,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=102,r=0.1702,t=0,bg="#626679",bg2="#353a4f"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=103,img="214bdeef",it=0.949,tile={0.0778,0.2979},r=0.1702},
{n="Rim",c="Frame",x=0.01667,y=0.06,w=0.96667,h=0.82,z=104,t=1,r=0.1268,st={"#ffffff",0.0439},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.32264,y=0.29,w=0.35472,h=0.36,z=105,txt="Cancel",size=18,col="#ffffff",font="M",ax="c",ol=true}}},
{n="ConfirmButton",c="TextButton",x=0.51408,y=0.69915,w=0.42254,h=0.21186,z=106,k={
{n="Fill",c="Frame",x=-0.01111,y=-0.04,w=1.02222,h=1.08,z=106,r=0.1852,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=107,r=0.16,t=0,bg="#741928"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=108,r=0.1702,t=0,bg="#ed5b72",bg2="#d12d47"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=109,img="214bdeef",it=0.949,tile={0.0778,0.2979},r=0.1702},
{n="Rim",c="Frame",x=0.01667,y=0.06,w=0.96667,h=0.82,z=110,t=1,r=0.1268,st={"#ffffff",0.0439},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.29201,y=0.29,w=0.41597,h=0.36,z=111,txt="Confirm",size=18,col="#ffffff",font="M",ax="c",ol=true}}},
{n="ConfirmBoxBg",c="Frame",x=0.06338,y=0.37712,w=0.87324,h=0.19492,z=97,k={
{n="Fill",c="Frame",x=-0.00645,y=-0.05217,w=1.0129,h=1.10435,z=97,r=0.185,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=98,r=0.1522,t=0,bg="#161927"}}}}},
{n="ResetDim",c="Frame",x=0,y=0,w=1,h=1,z=91,r=0.0289,t=0.314,bg="#06080e"}}},
{n="LiveMenu",c="Frame",x=0.00259,y=0.14679,w=0.99482,h=0.84709,z=8,vis=false,k={
{n="Dim",c="Frame",x=0,y=0,w=1,h=1,z=167,r=0.0289,t=0.353,bg="#06080e"},
{n="Fill",c="Frame",x=0.31901,y=0.01444,w=0.38802,h=0.96751,z=168,r=0.0448,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.32292,y=0.02527,w=0.38021,h=0.94585,z=169,r=0.0344,t=0,bg="#2d3249",bg2="#232738"},
{n="Rim",c="Frame",x=0.3263,y=0.03466,w=0.37344,h=0.92708,z=170,t=1,r=0.0249,st={"#7b83a6",0.0062},sta=0},
{n="RunningList",c="ScrollingFrame",x=0.3224,y=0.02383,w=0.38385,h=0.68881,z=171,grid={0.95251,0.29769,0.02714,0.01677,0.02035,0.03145},template="Sample_63",need={"EntryName","StateLabel","StopButton"},k={
{n="Sample_63",c="Frame",x=0.02035,y=0.03145,w=0.95251,h=0.29769,z=171,order=1,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=171,r=0.1655,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00855,y=0.04225,w=0.98291,h=0.91549,z=172,r=0.1346,t=0,bg="#343a56"},
{n="Icon",c="ImageLabel",x=0.03704,y=0.2007,w=0.12108,h=0.59859,z=173,img="UI_Admin_Cloverfall",fit=true},
{n="EntryName",c="TextLabel",x=0.18661,y=0.20951,w=0.26665,h=0.26408,z=174,txt="Cloverfall",size=15,col="#ffffff",font="M",ax="l",ol=true},
{n="StateLabel",c="TextLabel",x=0.18661,y=0.58363,w=0.18625,h=0.22007,z=175,txt="4:12 left",size=12.5,col="#6dff7e",font="M",ax="l",ol=false},
{n="StopButton",c="TextButton",x=0.70655,y=0.07746,w=0.27066,h=0.84507,z=176,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=176,r=0.2083,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.02632,y=0.04167,w=0.94737,h=0.91667,z=177,r=0.1818,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0.02632,y=0.04167,w=0.94737,h=0.85417,z=178,r=0.1951,t=0,bg="#975563",bg2="#702636"},
{n="Pattern",c="ImageLabel",x=0.02632,y=0.04167,w=0.94737,h=0.85417,z=179,img="214bdeef",it=0.949,tile={0.1944,0.3415},r=0.1951},
{n="Rim",c="Frame",x=0.06295,y=0.09967,w=0.87411,h=0.73817,z=180,t=1,r=0.1529,st={"#ffffff",0.0447},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.24918,y=0.3125,w=0.50164,h=0.3125,z=181,txt="Stop",size=15,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_123",c="Frame",x=0.02035,y=0.34591,w=0.95251,h=0.29769,z=182,order=2,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=182,r=0.1655,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00855,y=0.04225,w=0.98291,h=0.91549,z=183,r=0.1346,t=0,bg="#343a56"},
{n="Icon",c="ImageLabel",x=0.03704,y=0.2007,w=0.12108,h=0.59859,z=184,img="UI_Admin_SaleNight",fit=true},
{n="Extra",c="TextLabel",x=0.18661,y=0.20951,w=0.28348,h=0.26408,z=185,txt="Sale Night",size=15,col="#ffffff",font="M",ax="l",ol=true},
{n="Extra_2",c="TextLabel",x=0.18661,y=0.58363,w=0.19747,h=0.22007,z=186,txt="8:03 left",size=12.5,col="#6dff7e",font="M",ax="l",ol=false},
{n="StopButton",c="TextButton",x=0.70655,y=0.07746,w=0.27066,h=0.84507,z=187,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=187,r=0.2083,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.02632,y=0.04167,w=0.94737,h=0.91667,z=188,r=0.1818,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0.02632,y=0.04167,w=0.94737,h=0.85417,z=189,r=0.1951,t=0,bg="#975563",bg2="#702636"},
{n="Pattern",c="ImageLabel",x=0.02632,y=0.04167,w=0.94737,h=0.85417,z=190,img="214bdeef",it=0.949,tile={0.1944,0.3415},r=0.1951},
{n="Rim",c="Frame",x=0.06295,y=0.09967,w=0.87411,h=0.73817,z=191,t=1,r=0.1529,st={"#ffffff",0.0447},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.24918,y=0.3125,w=0.50164,h=0.3125,z=192,txt="Stop",size=15,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="Sample_183",c="Frame",x=0.02035,y=0.66038,w=0.95251,h=0.29769,z=193,order=3,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=193,r=0.1655,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00855,y=0.04225,w=0.98291,h=0.91549,z=194,r=0.1346,t=0,bg="#343a56"},
{n="Icon",c="ImageLabel",x=0.03704,y=0.2007,w=0.12108,h=0.59859,z=195,img="UI_Admin_Truck",fit=true},
{n="Extra",c="TextLabel",x=0.18661,y=0.20951,w=0.16756,h=0.26408,z=196,txt="Truck",size=15,col="#ffffff",font="M",ax="l",ol=true},
{n="Extra_2",c="TextLabel",x=0.18661,y=0.58363,w=0.28535,h=0.22007,z=197,txt="in the street",size=12.5,col="#6dff7e",font="M",ax="l",ol=false},
{n="StopButton",c="TextButton",x=0.70655,y=0.07746,w=0.27066,h=0.84507,z=198,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=198,r=0.2083,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.02632,y=0.04167,w=0.94737,h=0.91667,z=199,r=0.1818,t=0,bg="#3e151e"},
{n="Fill_3",c="Frame",x=0.02632,y=0.04167,w=0.94737,h=0.85417,z=200,r=0.1951,t=0,bg="#975563",bg2="#702636"},
{n="Pattern",c="ImageLabel",x=0.02632,y=0.04167,w=0.94737,h=0.85417,z=201,img="214bdeef",it=0.949,tile={0.1944,0.3415},r=0.1951},
{n="Rim",c="Frame",x=0.06295,y=0.09967,w=0.87411,h=0.73817,z=202,t=1,r=0.1529,st={"#ffffff",0.0447},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.24918,y=0.3125,w=0.50164,h=0.3125,z=203,txt="Stop",size=15,col="#ffffff",font="M",ax="c",ol=true}}}}}}},
{n="Fill_3",c="Frame",x=0.33333,y=0.73285,w=0.35938,h=0.00903,z=204,r=0.4,t=0,bg="#7d2233"},
{n="StopAllButton",c="TextButton",x=0.33073,y=0.76895,w=0.36458,h=0.1769,z=205,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=205,r=0.2041,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00714,y=0.04082,w=0.98571,h=0.91837,z=206,r=0.1778,t=0,bg="#741928"},
{n="Fill_3",c="Frame",x=0.00714,y=0.04082,w=0.98571,h=0.85714,z=207,r=0.1905,t=0,bg="#ed5b72",bg2="#d12d47"},
{n="Pattern",c="ImageLabel",x=0.00714,y=0.04082,w=0.98571,h=0.85714,z=208,img="214bdeef",it=0.949,tile={0.0507,0.3333},r=0.1905},
{n="Rim",c="Frame",x=0.01721,y=0.09837,w=0.96557,h=0.74204,z=209,t=1,r=0.148,st={"#ffffff",0.0446},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.27442,y=0.29592,w=0.45116,h=0.34694,z=210,txt="Stop all events",size=17,col="#ffffff",font="M",ax="c",ol=true}}}}},
{n="PlayerMenu",c="Frame",x=0.00259,y=0.14679,w=0.99482,h=0.84709,z=9,vis=false,k={
{n="Dim",c="Frame",x=0,y=0,w=1,h=1,z=168,r=0.0289,t=0.353,bg="#06080e"},
{n="Fill",c="Frame",x=0.50911,y=0.01444,w=0.38281,h=0.96751,z=169,r=0.0448,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.51302,y=0.02527,w=0.375,h=0.94585,z=170,r=0.0344,t=0,bg="#2d3249",bg2="#232738"},
{n="Rim",c="Frame",x=0.51641,y=0.03466,w=0.36823,h=0.92708,z=171,t=1,r=0.0249,st={"#7b83a6",0.0062},sta=0},
{n="PlayerSearchBox",c="TextBox",x=0.52031,y=0.04549,w=0.36042,h=0.14007,z=572,ph="Search...",size=14,pad={0.0506,0.2745},tall=false},
{n="PlayerList",c="ScrollingFrame",x=0.5125,y=0.17545,w=0.37865,h=0.80433,z=175,grid={0.95186,0.23698,0.02751,0,0.02063,0.02693},template="Sample_105",need={"EntryName","Selected"},k={
{n="Sample_105",c="TextButton",x=0.02063,y=0.02693,w=0.95186,h=0.23698,z=175,order=1,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=175,r=0.178,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00867,y=0.04545,w=0.98266,h=0.90909,z=176,r=0.1458,t=0,bg="#343a56"},
{n="Avatar",c="ImageLabel",x=0.04118,y=0.17803,w=0.12283,h=0.64394,z=177,bg="#5b8def",r=0.5,img=""},
{n="EntryName",c="TextLabel",x=0.18931,y=0.1875,w=0.12446,h=0.28409,z=178,txt="Bolt",size=15,col="#ffffff",font="M",ax="l",ol=true},
{n="UserLabel",c="TextLabel",x=0.18931,y=0.58523,w=0.33878,h=0.24621,z=179,txt="@Bolt_7  (you)",size=13,col="#c9d0e2",font="M",ax="l",ol=false}}},
{n="Sample_157",c="TextButton",x=0.02063,y=0.26032,w=0.95186,h=0.23698,z=180,order=2,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=180,r=0.178,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00867,y=0.04545,w=0.98266,h=0.90909,z=181,r=0.1458,t=0,bg="#343a56"},
{n="Rim",c="Frame",x=0.01951,y=0.10227,w=0.96098,h=0.79545,z=182,t=1,r=0.0952,st={"#43e052",0.0714},sta=0},
{n="Icon",c="ImageLabel",x=0.86127,y=0.25379,w=0.09754,h=0.47348,z=183,img="1cdc016f",fit=true},
{n="Avatar",c="ImageLabel",x=0.04118,y=0.17803,w=0.12283,h=0.64394,z=184,bg="#35b37e",r=0.5,img=""},
{n="Extra",c="TextLabel",x=0.18931,y=0.1875,w=0.27999,h=0.28409,z=185,txt="Night Owl",size=15,col="#ffffff",font="M",ax="l",ol=true},
{n="Extra_2",c="TextLabel",x=0.18931,y=0.58523,w=0.32361,h=0.24621,z=186,txt="@NightOwl_9",size=13,col="#c9d0e2",font="M",ax="l",ol=false}}},
{n="Sample_209",c="TextButton",x=0.02063,y=0.49372,w=0.95186,h=0.23698,z=187,order=3,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=187,r=0.178,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00867,y=0.04545,w=0.98266,h=0.90909,z=188,r=0.1458,t=0,bg="#343a56"},
{n="Avatar",c="ImageLabel",x=0.04118,y=0.17803,w=0.12283,h=0.64394,z=189,bg="#b36be0",r=0.5,img=""},
{n="Extra",c="TextLabel",x=0.18931,y=0.1875,w=0.16429,h=0.28409,z=190,txt="Moon",size=15,col="#ffffff",font="M",ax="l",ol=true},
{n="Extra_2",c="TextLabel",x=0.18931,y=0.58523,w=0.23067,h=0.24621,z=191,txt="@Moon_3",size=13,col="#c9d0e2",font="M",ax="l",ol=false}}},
{n="Sample_261",c="TextButton",x=0.02063,y=0.72711,w=0.95186,h=0.23698,z=192,order=4,sample=true,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=192,r=0.178,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00867,y=0.04545,w=0.98266,h=0.90909,z=193,r=0.1458,t=0,bg="#343a56"},
{n="Avatar",c="ImageLabel",x=0.04118,y=0.17803,w=0.12283,h=0.64394,z=194,bg="#ef8a3c",r=0.5,img=""},
{n="Extra",c="TextLabel",x=0.18931,y=0.1875,w=0.25912,h=0.28409,z=195,txt="Pixel Fox",size=15,col="#ffffff",font="M",ax="l",ol=true},
{n="Extra_2",c="TextLabel",x=0.18931,y=0.58523,w=0.24964,h=0.24621,z=196,txt="@PixelFox",size=13,col="#c9d0e2",font="M",ax="l",ol=false}}}}},
{n="PlayerSearchBoxBg",c="Frame",x=0.52031,y=0.04549,w=0.36042,h=0.14007,z=172,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=172,r=0.2423,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00867,y=0.06186,w=0.98266,h=0.87629,z=173,r=0.2059,t=0,bg="#161927"}}}}},
{n="Tabs",c="ScrollingFrame",x=0.01036,y=0.1682,w=0.16839,h=0.75229,z=2,k={
{n="GiveTab",c="TextButton",x=0.02308,y=0.00407,w=0.92308,h=0.17886,z=10,page="GiveSection",order=0,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2273,t=0,st={"#07080c",0.0455},vis=false},
{n="TabIcon",c="ImageLabel",x=0.05,y=0.18182,w=0.23333,h=0.63636,z=2,img="UI_Admin_Give",fit=true},
{n="Label",c="TextLabel",x=0.33333,y=0.34091,w=0.63333,h=0.31818,z=3,txt="Give",size=14,col="#ffffff",font="M",ax="l",ol=true}}},
{n="AbuseTab",c="TextButton",x=0.02308,y=0.20325,w=0.92308,h=0.17886,z=11,page="AdminAbuseSection",order=1,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2273,t=0,st={"#07080c",0.0455},vis=true},
{n="TabIcon",c="ImageLabel",x=0.05,y=0.18182,w=0.23333,h=0.63636,z=2,img="UI_Admin_Events",fit=true},
{n="Label",c="TextLabel",x=0.33333,y=0.34091,w=0.63333,h=0.31818,z=3,txt="Events",size=14,col="#ffffff",font="M",ax="l",ol=true}}},
{n="StatsTab",c="TextButton",x=0.02308,y=0.40244,w=0.92308,h=0.17886,z=12,page="StatsSection",order=2,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2273,t=0,st={"#07080c",0.0455},vis=false},
{n="TabIcon",c="ImageLabel",x=0.05,y=0.18182,w=0.23333,h=0.63636,z=2,img="UI_Admin_Player",fit=true},
{n="Label",c="TextLabel",x=0.33333,y=0.34091,w=0.63333,h=0.31818,z=3,txt="Player",size=14,col="#ffffff",font="M",ax="l",ol=true}}},
{n="AnnounceTab",c="TextButton",x=0.02308,y=0.60163,w=0.92308,h=0.17886,z=13,page="AnnounceSection",order=3,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2273,t=0,st={"#07080c",0.0455},vis=false},
{n="TabIcon",c="ImageLabel",x=0.05,y=0.18182,w=0.23333,h=0.63636,z=2,img="UI_Admin_Announce",fit=true},
{n="Label",c="TextLabel",x=0.33333,y=0.34091,w=0.63333,h=0.31818,z=3,txt="Announce",size=14,col="#ffffff",font="M",ax="l",ol=true}}},
{n="PollsTab",c="TextButton",x=0.02308,y=0.80081,w=0.92308,h=0.17886,z=14,page="PollsSection",order=4,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2273,t=0,st={"#07080c",0.0455},vis=false},
{n="TabIcon",c="ImageLabel",x=0.05,y=0.18182,w=0.23333,h=0.63636,z=2,img="UI_Admin_Polls",fit=true},
{n="Label",c="TextLabel",x=0.33333,y=0.34091,w=0.63333,h=0.31818,z=3,txt="Polls",size=14,col="#ffffff",font="M",ax="l",ol=true}}},
{n="MailTab",c="TextButton",x=0.02308,y=1,w=0.92308,h=0.17886,z=15,page="MailSection",order=5,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2273,t=0,st={"#07080c",0.0455},vis=false},
{n="TabIcon",c="ImageLabel",x=0.05,y=0.18182,w=0.23333,h=0.63636,z=2,img="UI_Admin_Feedback",fit=true},
{n="Label",c="TextLabel",x=0.33333,y=0.34091,w=0.63333,h=0.31818,z=3,txt="Feedback",size=14,col="#ffffff",font="M",ax="l",ol=true}}},
{n="LogTab",c="TextButton",x=0.02308,y=1.19919,w=0.92308,h=0.17886,z=16,page="LogSection",order=6,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2273,t=0,st={"#07080c",0.0455},vis=false},
{n="TabIcon",c="ImageLabel",x=0.05,y=0.18182,w=0.23333,h=0.63636,z=2,img="UI_Admin_Log",fit=true},
{n="Label",c="TextLabel",x=0.33333,y=0.34091,w=0.63333,h=0.31818,z=3,txt="Log",size=14,col="#ffffff",font="M",ax="l",ol=true}}},
{n="ResetTab",c="TextButton",x=0.02308,y=1.39837,w=0.92308,h=0.17886,z=17,page="DangerSection",order=7,k={
{n="Selected",c="Frame",x=0,y=0,w=1,h=1,z=1,bg="#2F8BFF",r=0.2273,t=0,st={"#07080c",0.0455},vis=false},
{n="TabIcon",c="ImageLabel",x=0.05,y=0.18182,w=0.23333,h=0.63636,z=2,img="UI_Admin_Reset",fit=true},
{n="Label",c="TextLabel",x=0.33333,y=0.34091,w=0.63333,h=0.31818,z=3,txt="Reset",size=14,col="#ff8a98",font="M",ax="l",ol=true}}}}},
{n="TabsMoreHint",c="ImageLabel",x=0.08808,y=0.92966,w=0.01554,h=0.06116,z=5,img="UI_Icon_Chevron",fit=true,rot=-90},
{n="StatusLabel",c="TextLabel",x=0,y=1.01835,w=1,h=0.04893,z=11,txt="",size=14,col="#ffffff",font="M",ax="c",ol=true},
{n="ConfirmScrim",c="Frame",x=0.00259,y=0.14679,w=0.99482,h=0.84709,z=20,r=0.0289,t=0.314,bg="#06080e",vis=false},
{n="ConfirmDialog",c="Frame",x=0.22409,y=0.17431,w=0.55181,h=0.72171,z=21,vis=false,k={
{n="Fill",c="Frame",x=0,y=0,w=1,h=1,z=92,r=0.0508,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0.00704,y=0.01271,w=0.98592,h=0.97458,z=93,r=0.0391,t=0,bg="#2d3249",bg2="#232738"},
{n="Rim",c="Frame",x=0.01315,y=0.02373,w=0.97371,h=0.95254,z=94,t=1,r=0.0285,st={"#7b83a6",0.0071},sta=0},
{n="DialogTitle",c="TextLabel",x=0.22664,y=0.10593,w=0.54671,h=0.08475,z=95,txt="Send to all servers?",size=20,col="#ffffff",font="M",ax="c",ol=true},
{n="DialogText",c="TextLabel",x=0.16502,y=0.25424,w=0.66995,h=0.05932,z=96,txt="This reaches every server.",size=14,col="#ff9aa6",font="M",ax="c",ol=false},
{n="DialogNoButton",c="TextButton",x=0.06338,y=0.69915,w=0.42254,h=0.21186,z=100,k={
{n="Fill",c="Frame",x=-0.01111,y=-0.04,w=1.02222,h=1.08,z=100,r=0.1852,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=101,r=0.16,t=0,bg="#1e202c"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=102,r=0.1702,t=0,bg="#626679",bg2="#353a4f"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=103,img="214bdeef",it=0.949,tile={0.0778,0.2979},r=0.1702},
{n="Rim",c="Frame",x=0.01667,y=0.06,w=0.96667,h=0.82,z=104,t=1,r=0.1268,st={"#ffffff",0.0439},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.32264,y=0.29,w=0.35472,h=0.36,z=105,txt="Cancel",size=18,col="#ffffff",font="M",ax="c",ol=true}}},
{n="DialogYesButton",c="TextButton",x=0.51408,y=0.69915,w=0.42254,h=0.21186,z=106,k={
{n="Fill",c="Frame",x=-0.01111,y=-0.04,w=1.02222,h=1.08,z=106,r=0.1852,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=107,r=0.16,t=0,bg="#741928"},
{n="Fill_3",c="Frame",x=0,y=0,w=1,h=0.94,z=108,r=0.1702,t=0,bg="#ed5b72",bg2="#d12d47"},
{n="Pattern",c="ImageLabel",x=0,y=0,w=1,h=0.94,z=109,img="214bdeef",it=0.949,tile={0.0778,0.2979},r=0.1702},
{n="Rim",c="Frame",x=0.01667,y=0.06,w=0.96667,h=0.82,z=110,t=1,r=0.1268,st={"#ffffff",0.0439},fade={0.725,0.216}},
{n="Label",c="TextLabel",x=0.29201,y=0.29,w=0.41597,h=0.36,z=111,txt="Yes, send",size=18,col="#ffffff",font="M",ax="c",ol=true}}},
{n="ConfirmBoxBg",c="Frame",x=0.06338,y=0.37712,w=0.87324,h=0.19492,z=97,k={
{n="Fill",c="Frame",x=-0.00645,y=-0.05217,w=1.0129,h=1.10435,z=97,r=0.185,t=0,bg="#07080c"},
{n="Fill_2",c="Frame",x=0,y=0,w=1,h=1,z=98,r=0.1522,t=0,bg="#161927"}}}}}}}

local TITLES = {
	GiveSection = "GIVE", AdminAbuseSection = "EVENTS", StatsSection = "PLAYER", TeleportSection = "PLAYER",
	TitlesSection = "PLAYER", BaseSection = "PLAYER", AnnounceSection = "ANNOUNCE", PollsSection = "POLLS",
	MailSection = "FEEDBACK", LogSection = "LOG", DangerSection = "RESET",
}

local function screen(name: string, spec, sizeX: number, sizeY: number, ratio: number, centerY: number)
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.Enabled = false
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true -- mesures prises sur l'écran entier (la fenêtre reste sous la barre Roblox)
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 20
	local root = build(spec, gui, false)
	root:SetAttribute("F2R", "admin v16") -- le code lit cet écran comme une maquette F2R (PanelF2R.Is)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, centerY)
	root.Size = UDim2.fromScale(sizeX, sizeY)
	root:SetAttribute("F2R", "admin_v16")
	if name == "UI_Admin_V16" then -- petits écrans : plus grande (textes lisibles) ; grands écrans : taille de la maquette
		local cap = Instance.new("UISizeConstraint")
		cap.MaxSize = Vector2.new(1325, 772)
		cap.Parent = root
	end
	local keep = Instance.new("UIAspectRatioConstraint")
	keep.AspectRatio = ratio
	keep.Parent = root
	local body = root:FindFirstChild("Body")
	if body then
		for _, section in body:GetChildren() do
			section.Visible = section.Name == PAGE
		end
		local target = body:FindFirstChild("TargetSection")
		if target then
			target.Visible = PAGE == "GiveSection" or PAGE == "StatsSection" or PAGE == "DangerSection"
				or PAGE == "TeleportSection" or PAGE == "TitlesSection" or PAGE == "BaseSection"
		end
		local force = body:FindFirstChild("ForceSection")
		if force then
			force.Visible = PAGE == "GiveSection"
		end
		local sub = body:FindFirstChild("PlayerSubTabs")
		if sub then
			for _, button in sub:GetChildren() do
				local selected = button:FindFirstChild("Selected")
				if selected then
					selected.Visible = button:GetAttribute("Page") == PAGE
				end
			end
			sub.Visible = PAGE == "StatsSection" or PAGE == "TeleportSection" or PAGE == "TitlesSection" or PAGE == "BaseSection"
		end
	end
	-- téléphone : le titre de l'en-tête est le nom de la page (le code le mettra à jour au changement d'onglet)
	local header = root:FindFirstChild("Header")
	local title = header and header:FindFirstChild("Title")
	if title and name == "UI_Admin_V16_Phone" then
		title.Text = TITLES[PAGE] or "ADMIN"
	end
	-- téléphone : le choix du joueur ne se voit que là où il sert (Give, Player, Reset)
	local who = header and header:FindFirstChild("PlayerMenuButton")
	if who and who:IsA("GuiObject") then
		who.Visible = PAGE == "GiveSection" or PAGE == "StatsSection" or PAGE == "DangerSection"
			or PAGE == "TeleportSection" or PAGE == "TitlesSection" or PAGE == "BaseSection"
	end
	local tabs = root:FindFirstChild("Tabs")
	if tabs then
		for _, tab in tabs:GetChildren() do
			local selected = tab:FindFirstChild("Selected")
			if selected then
				selected.Visible = tab:GetAttribute("Page") == PAGE
			end
		end
	end
	return gui
end

if DRY_RUN then
	print("[admin v16] DRY_RUN : aucun écran écrit. Mettre DRY_RUN = false pour poser.")
	for _, name in { "UI_Admin_V16", "UI_Admin_V16_Phone" } do
		print(`  {name} : {if StarterGui:FindFirstChild(name) then "existe (serait sauvegardé puis recréé)" else "absent (serait créé)"}`)
	end
	return
end

local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
for _, spec in
	{
		{ "UI_Admin_V16", SPEC_PC, 0.96, 0.84, 1275 / 742, 0.52 },
		{ "UI_Admin_V16_Phone", SPEC_PHONE, 0.915, 0.84, 772 / 327, 0.575 },
	}
do
	local old = StarterGui:FindFirstChild(spec[1])
	if old then
		local folder = backups:FindFirstChild(BACKUP) or Instance.new("Folder")
		folder.Name = BACKUP
		folder.Parent = backups
		old.Name = `{spec[1]}_{os.time()}`
		old.Parent = folder
	end
	screen(spec[1], spec[2], spec[3], spec[4], spec[5], spec[6]).Parent = StarterGui
end

local list = {}
for key in missing do
	table.insert(list, key)
end
table.sort(list)
print(`[admin v16] posé : {count} instances. Images à publier : {if #list > 0 then table.concat(list, ", ") else "aucune"}`)

---------------------------------------------------------------- cadeaututo : ce que Clément a posé le 26/12 (relevé en Edit au DEV)
PROPS.Attachment.WorldPosition = Vector3.new(0, 0, 0)
PROPS.ProximityPrompt = PROPS.ProximityPrompt or {}
for k, v in { ActionText = "", ObjectText = "", MaxActivationDistance = 10, RequiresLineOfSight = true, HoldDuration = 0, Enabled = true } do PROPS.ProximityPrompt[k] = v end
for _, name in { "Triggered", "TriggerEnded", "PromptButtonHoldBegan", "PromptButtonHoldEnded" } do EVENTS[name] = true end
do -- le joueur, vivant
	local character = new("Model", { Name = "Moi" }, Workspace)
	new("Part", { Name = "HumanoidRootPart", CFrame = CFrame.new(0, 3, 0) }, character)
	new("Humanoid", { Health = 100 }, character)
	P1.Character = character
end
moduleScript(CONTROLLERS.EventTop, "Gift", "client/Controllers/EventTop/Gift.luau")
for _, name in { "TutoReward", "PanelFocus" } do
	if UI_FOLDER:FindFirstChild(name) == nil then moduleScript(UI_FOLDER, name, `client/Controllers/UI/{name}.luau`) end
end
folder(CONTROLLERS, "Unbox") -- ni chaînes, ni prix : pas l'objet de ce banc
C.UnboxController = moduleScript(CONTROLLERS, "UnboxController", "client/Controllers/UnboxController.luau")
for _, gui in { StarterGuiStub.UI_EventTop, EVENT_TOP } do
	local gift = new("Folder", { Name = "Gift_Z3_Hoverboard" }, gui.Looks)
	for key, value in { Action = "Display it now!", AnnounceTitle = "HOVERBOARD UNLOCKED!", AnnounceWidth = 483, BoostLeft = 263, LineWidth = 104, TitleWidth = 345 } do gift:SetAttribute(key, value) end
	new("UIGradient", { Name = "Announce", Color = "annonce:Gift", Rotation = 90, Offset = 0, Transparency = 0 }, gift)
	new("ImageLabel", { Name = "Icon", Image = "rbxassetid://hoverboard", Visible = false, Size = UDim2.fromScale(1, 1) }, gift)
	new("ImageLabel", { Name = "Lock", Image = "rbxassetid://cadenas", Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.82, 0.72), Size = UDim2.fromScale(0.42, 0.42), ZIndex = 4 }, gift)
end
do -- UI_TutoReward : l'essentiel, aux places de Clément
	local gui = new("ScreenGui", { Name = "UI_TutoReward", Enabled = false, ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 21 }, PLAYER_GUI)
	local stage = new("Frame", { Name = "Stage", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1) }, gui)
	local middle = { AnchorPoint = Vector2.new(0.5, 0.5) }
	local function at(class, name, x, y, w, h, props)
		local all = { Name = name, AnchorPoint = middle.AnchorPoint, Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h) }
		for k, v in props or {} do all[k] = v end
		return new(class, all, stage)
	end
	at("Frame", "Band", 0.5, 0.5, 1.6, 0.667)
	for _, name in { "ItemShadow", "Item" } do
		local item = at("ImageLabel", name, 0.2536, 0.5026, 0.5462, 1.182, { Image = "rbxassetid://objet" })
		item:SetAttribute("Z3_Hoverboard", "rbxassetid://objet") item:SetAttribute("Scale_Z3_Hoverboard", 1)
		new("UIScale", { Scale = 1 }, item)
	end
	for i, name in { "Title", "RewardLabel", "ItemName", "Gain", "UnlockHint" } do at("TextLabel", name, 0.71, 0.33 + 0.08 * i, 0.355, 0.05, { Text = name }) end
	at("TextButton", "OkButton", 0.94, 0.71, 0.083, 0.128)
	OBJ.Reward = gui
end
do -- BB_AntiTheft
	local bb = new("BillboardGui", { Name = "BB_AntiTheft", Size = UDim2.fromOffset(100, 60) }, ASSETS.UI)
	for _, name in { "ItemName", "TimeLabel", "RewardLabel" } do new("TextLabel", { Name = name, Text = if name == "RewardLabel" then "Your reward" else "", Visible = name ~= "RewardLabel" }, bb) end
	new("ImageLabel", { Name = "LockIcon" }, bb)
end

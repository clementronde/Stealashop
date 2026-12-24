--!nocheck
-- finitions2412, monde de la boutique : interrupteurs de la passe, services d'entrée du faux Roblox (manette, souris, doigt),
-- sélection de GuiService avec ses signaux, tweens relevés. Lu après le pre.luau de boutiquev38 (switch, replace, Net faux).
switch("CashShortOffer", true)
for _, name in { "PadFixes2412", "PadFixes2412Dev" } do
	switch(name, FIN_PASS == "on")
end
SUPER.TextBox = { "GuiObject", "GuiBase2d" }
CLASS_EVENTS.SelectionGained = true
CLASS_EVENTS.SelectionLost = true
CLASS_EVENTS.AttributeChanged = true
do
	local setAttribute = Methods.SetAttribute
	function Methods.SetAttribute(self, name, value)
		local before = self:GetAttribute(name)
		setAttribute(self, name, value)
		if before ~= value then
			self.AttributeChanged:Fire(name)
		end
	end
end
SOURCES["fake/ChaseController.luau"] = "return { IsChased = function() return false end, IsClose = function() return false end }"

FIN = { images = {}, tweens = {}, binds = {} }
do
	local function item(name)
		return setmetatable({ Name = name }, { __type = "EnumItem" })
	end
	local INPUTS = { KeyboardAndMouse = item("KeyboardAndMouse"), Touch = item("Touch"), Gamepad = item("Gamepad") }
	rawset(Enum, "PreferredInput", INPUTS)
	local preferredChanged = newSignal()
	local uis = {
		PreferredInput = INPUTS.KeyboardAndMouse,
		TouchEnabled = false,
		KeyboardEnabled = true,
		InputBegan = newSignal(),
		InputEnded = newSignal(),
		InputChanged = newSignal(),
		LastInputTypeChanged = newSignal(),
		GetPropertyChangedSignal = function(_, name)
			return if name == "PreferredInput" then preferredChanged else newSignal()
		end,
		GetStringForKeyCode = function(_, key)
			return (string.gsub(key, "^Enum%.KeyCode%.", ""))
		end,
		GetImageForKeyCode = function(_, key)
			return "touche:" .. string.gsub(key, "^Enum%.KeyCode%.", "")
		end,
		GetFocusedTextBox = function()
			return nil
		end,
	}
	local selected = nil
	local gui = setmetatable({
		IsTenFootInterface = function()
			return false
		end,
	}, {
		__index = function(_, key)
			return if key == "SelectedObject" then selected else nil
		end,
		__newindex = function(_, key, value)
			assert(key == "SelectedObject", "GuiService." .. key)
			if value == selected then
				return
			end
			local before = selected
			selected = value
			if before then
				before.SelectionLost:Fire()
			end
			if value then
				value.SelectionGained:Fire()
			end
		end,
	})
	local actions = {
		BindActionAtPriority = function(_, name, fn, _touch, _priority, ...)
			FIN.binds[name] = { fn = fn, keys = { ... } }
		end,
		UnbindAction = function(_, name)
			FIN.binds[name] = nil
		end,
	}
	local tweens = {
		Create = function(_, inst, info, goal)
			local tween = { Completed = newSignal() }
			function tween.Play(t)
				local parent = inst.Parent
				table.insert(FIN.tweens, {
					Name = inst.Name,
					On = if parent then parent.Name else "",
					From = inst.Scale,
					To = goal.Scale,
					Time = info.Time,
					Anchor = if parent then parent.AnchorPoint else nil,
				})
				for key, value in goal do
					inst[key] = value
				end
				t.Completed:Fire("Enum.PlaybackState.Completed")
			end
			function tween.Cancel() end
			return tween
		end,
		GetValue = function(_, alpha)
			return alpha
		end,
	}
	local base = games.client
	local mine = { UserInputService = uis, GuiService = gui, ContextActionService = actions, TweenService = tweens }
	games.client = {
		GetService = function(_, name)
			return mine[name] or base:GetService(name)
		end,
		IsLoaded = base.IsLoaded,
		Loaded = base.Loaded,
	}
	FIN.gui = gui
	FIN.uis = uis
	-- Le joueur prend la souris (« KeyboardAndMouse »), le doigt (« Touch ») ou la manette (« Gamepad »).
	function FIN.input(name)
		uis.PreferredInput = INPUTS[name]
		uis.TouchEnabled = name == "Touch"
		uis.KeyboardEnabled = name ~= "Touch"
		preferredChanged:Fire()
		flush()
	end
	function FIN.select(object)
		gui.SelectedObject = object
		flush()
	end
	-- ButtonA : Roblox clique le GuiButton choisi.
	function FIN.pressA()
		local object = gui.SelectedObject
		if object and object:IsA("GuiButton") then
			click(object)
		end
		uis.InputBegan:Fire({ KeyCode = "Enum.KeyCode.ButtonA" }, true)
		flush()
	end
	-- ButtonB : rend vrai si le jeu l'a pris.
	function FIN.pressB()
		local bind = FIN.binds.GamepadBack
		assert(bind and bind.keys[1] == "Enum.KeyCode.ButtonB", "ButtonB pas branché")
		local result = bind.fn("GamepadBack", "Enum.UserInputState.Begin", {})
		flush()
		return result == "Enum.ContextActionResult.Sink"
	end
end

-- Écrans de Clément et contrôleurs, avant le démarrage du client.
local function spot(x, y)
	return Vector2.new(x, y)
end
local function button(name, parent, x, y, class)
	return make(class or "TextButton", { Name = name, Text = "", Selectable = true, AbsolutePosition = spot(x, y), AbsoluteSize = spot(120, 50) }, parent)
end
local function label(name, text, parent)
	make("TextLabel", { Name = "F2R_Shadow_" .. name, Text = text }, parent)
	return make("TextLabel", { Name = name, Text = text }, parent)
end
function FIN_AVANT()
	local ui = CONTROLLERS:FindFirstChild("UI")
	for _, name in { "HudMask", "PanelFocus", "PressedState" } do
		if ui:FindFirstChild(name) == nil then
			moduleScript(ui, name, `client/Controllers/UI/{name}.luau`)
		end
	end
	moduleScript(CONTROLLERS, "ChaseController", "fake/ChaseController.luau")
	for _, name in { "CashShortController", "GamepadController", "FeedbackController", "EventPillsController" } do
		moduleScript(CONTROLLERS, name, `client/Controllers/{name}.luau`)
	end

	-- UI_CashOffer (capture validée du 24/12) : Card en haut à gauche (AnchorPoint 0, 0) exprès, pour voir le recentrage.
	local offer = make("ScreenGui", { Name = "UI_CashOffer", Enabled = false, ResetOnSpawn = false, DisplayOrder = 40 }, PLAYER_GUI)
	make("Frame", { Name = "Dim", Size = UDim2.fromScale(1, 1), AnchorPoint = spot(0, 0), Position = UDim2.fromScale(0, 0) }, offer)
	local card = make("Frame", { Name = "Card", AnchorPoint = spot(0, 0), Position = UDim2.fromScale(0.2, 0.2), Size = UDim2.fromScale(0.6, 0.6) }, offer)
	label("Message", "NOT ENOUGH CASH!", card)
	label("ItemName", "Sample", card)
	label("Missing", "You need $9 more", card)
	label("PackAmount", "+$9", card)
	local images = make("Frame", { Name = "PackImages" }, card)
	for _, key in { "Cash10", "Cash30", "Cash60", "Cash180", "Cash300", "Cash720" } do
		make("ImageLabel", { Name = key, Image = "pack:" .. key, Visible = key == "Cash720" }, images)
	end
	label("Price", "699", button("BuyButton", card, 900, 600))
	button("MoreButton", card, 700, 612)
	button("CloseButton", card, 1100, 300)

	-- UI_Feedback (place DEV, relevé du 24/12) : boutons BUG et IDEA à Relief et Pressed, texte dans une TextBox.
	local feedback = make("ScreenGui", { Name = "UI_Feedback", Enabled = false, ResetOnSpawn = false, DisplayOrder = 0 }, PLAYER_GUI)
	local window = make("Frame", { Name = "Window" }, feedback)
	button("CloseButton", make("Frame", { Name = "Header" }, window), 1500, 60)
	for index, name in { "BugButton", "IdeaButton" } do
		local kind = button(name, window, 200 + 250 * (index - 1), 300)
		make("Frame", { Name = "Relief", Visible = index == 2 }, kind)
		make("Frame", { Name = "Pressed", Visible = index == 1 }, kind)
		make("TextLabel", { Name = "Label", Text = name, Position = UDim2.fromScale(0.38, if index == 1 then 0.362386 else 0.25125) }, kind)
	end
	button("MessageBox", window, 200, 450, "TextBox")
	button("SendButton", window, 1200, 850)
	make("TextLabel", { Name = "CharCount", Text = "0/300" }, window)
	make("TextLabel", { Name = "Status", Text = "READY." }, window)
	addTag(make("Part", { Name = "Mailbox", Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(0, 2, 0) }, Workspace), "FeedbackBox")

	-- UI_EventPills_F2R (même relevé).
	local pills = make("ScreenGui", { Name = "UI_EventPills_F2R", Enabled = false, ResetOnSpawn = false, DisplayOrder = 0 }, PLAYER_GUI)
	make("TextLabel", { Name = "Ribbon", Text = "×2 LUCK 6 MIN" }, pills)
	local pill = make("Frame", { Name = "Pill_Abuse_Luck", Position = UDim2.fromScale(0.970092, 0.89) }, make("Frame", { Name = "Pills" }, pills))
	make("ImageLabel", { Name = "Icon", Image = "" }, pill)
	make("TextLabel", { Name = "FactorLabel", Text = "×2" }, pill)
	button("Hit", pill, 1800, 900)
	local bubble = make("Frame", { Name = "Bubble", Visible = false }, pill)
	for _, name in { "BubbleName", "BubbleLine", "BubbleTimer" } do
		make("TextLabel", { Name = name, Text = "" }, bubble)
	end

	-- Aides des touches, facultatives (Config/Gamepad.Hints), cachées dans la place.
	local bar = make("Frame", { Name = "Bar" }, make("ScreenGui", { Name = "UI_Hotbar", Enabled = true, ResetOnSpawn = false }, PLAYER_GUI))
	make("ImageLabel", { Name = "PadPrev", Image = "", Visible = false }, bar)
	make("ImageLabel", { Name = "KeyIcon", Image = "" }, make("Frame", { Name = "PadNext", Visible = false }, bar))
	local back = make("Frame", { Name = "PadBack", Visible = false }, make("ScreenGui", { Name = "UI_PadHints", Enabled = true, ResetOnSpawn = false }, PLAYER_GUI))
	make("ImageLabel", { Name = "KeyIcon", Image = "" }, back)

	-- Une fenêtre ordinaire (groupe « Menu ») et UI_Offline, que B ne ferme pas.
	for _, name in { "UI_Essai", "UI_Offline" } do
		local gui = make("ScreenGui", { Name = name, Enabled = false, ResetOnSpawn = false, DisplayOrder = 5 }, PLAYER_GUI)
		gui:SetAttribute("ScreenGroup", "Menu")
		button("FirstButton", make("Frame", { Name = "Root" }, gui), 300, 300)
	end
end

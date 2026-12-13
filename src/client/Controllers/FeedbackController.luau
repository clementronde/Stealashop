--!strict
-- FeedbackController (Clément, 11/12, validé par Cantin ; Features.FeedbackBox / FeedbackBoxDev ; client) : la boîte aux
-- lettres du hub. Sur chaque objet taggé FeedbackBox (ENV_Hub_Mailbox de Clément, Model ou pièce ; repli DEV du serveur), un
-- ProximityPrompt « Send feedback » (créé ici, côté client) ouvre l'écran UI_Feedback :
--   Window.MessageBox (TextBox), Window.SendButton, Window.CloseButton, Window.CharCount (« 12/300 »), Window.Status,
--   Window.Title (facultatif). Noms proposés à Clément (Contract/UI) ; écran absent : une version grise construite ici aux
--   mêmes noms. Le client borne la saisie à Config/Feedback.MaxLength caractères et refuse un texte trop court sans appeler
--   le serveur ; le serveur nettoie, filtre et décide (FeedbackService), répond par FeedbackResult.
-- Interrupteur coupé (lu au démarrage) : aucun prompt, aucun écran. Rien n'est jamais écrit dans l'objet de Clément en
-- dehors du prompt (enfant « FeedbackPrompt »).
--
-- API (client) : FeedbackController.Open(), FeedbackController.Close(), FeedbackController.IsOpen() -> boolean

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Feedback = require(Shared:WaitForChild("Config"):WaitForChild("Feedback"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion")) -- a290 : clic des boutons par Motion.Activated

local PROMPT_NAME = "FeedbackPrompt"
local CLOSE_DELAY = 1.5 -- s entre « merci » et la fermeture

local localPlayer = Players.LocalPlayer

local FeedbackController = {}

local net: any = nil
local gui: ScreenGui? = nil
local box: TextBox? = nil
local sendButton: GuiButton? = nil
local countLabel: TextLabel? = nil
local statusLabel: TextLabel? = nil
local waiting = false -- un envoi est parti, la réponse n'est pas revenue
-- L-858 (Features.FeedbackKind) : catégorie choisie (clé de Feedback.Kinds), boutons BugButton / IdeaButton de l'écran.
local kindOn = false
local kind: string? = nil
local kindButtons: { [string]: GuiButton } = {}

local function first(root: Instance, name: string, class: string): Instance?
	for _, found in Find.all(root, name) do
		if found:IsA(class) then
			return found
		end
	end
	return nil
end

-- Écran gris construit par le code (UI_Feedback de Clément absent) ; tailles en Scale + UIAspectRatioConstraint.
local function buildFallback(playerGui: Instance): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = Feedback.ScreenName
	screen.ResetOnSpawn = false
	screen.Enabled = false
	screen.DisplayOrder = 50
	local window = Instance.new("Frame")
	window.Name = "Window"
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Size = UDim2.fromScale(0.5, 0.6)
	window.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
	window.Parent = screen
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1.2
	ratio.Parent = window
	local function label(name: string, text: string, position: UDim2, size: UDim2, textSize: number): TextLabel
		local item = Instance.new("TextLabel")
		item.Name = name
		item.BackgroundTransparency = 1
		item.Position = position
		item.Size = size
		item.Text = text
		item.TextColor3 = Color3.new(1, 1, 1)
		item.TextScaled = true
		item.Font = Enum.Font.GothamBold
		item.Parent = window
		item.TextSize = textSize
		return item
	end
	label("Title", "FEEDBACK", UDim2.fromScale(0.05, 0.03), UDim2.fromScale(0.7, 0.1), 24)
	local field = Instance.new("TextBox")
	field.Name = "MessageBox"
	field.Position = UDim2.fromScale(0.05, 0.16)
	field.Size = UDim2.fromScale(0.9, 0.4)
	field.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
	field.TextColor3 = Color3.new(1, 1, 1)
	field.PlaceholderText = "Tell us what you think, report a bug..."
	field.Text = ""
	field.MultiLine = true
	field.ClearTextOnFocus = false
	field.TextWrapped = true
	field.TextXAlignment = Enum.TextXAlignment.Left
	field.TextYAlignment = Enum.TextYAlignment.Top
	field.TextSize = 18
	field.Font = Enum.Font.Gotham
	field.Parent = window
	local count = label("CharCount", "", UDim2.fromScale(0.65, 0.57), UDim2.fromScale(0.3, 0.07), 14)
	count.TextXAlignment = Enum.TextXAlignment.Right
	local status = label("Status", "", UDim2.fromScale(0.05, 0.65), UDim2.fromScale(0.9, 0.1), 16)
	status.TextWrapped = true
	local function button(name: string, text: string, position: UDim2, size: UDim2, color: Color3)
		local item = Instance.new("TextButton")
		item.Name = name
		item.Position = position
		item.Size = size
		item.Text = text
		item.BackgroundColor3 = color
		item.TextColor3 = Color3.new(1, 1, 1)
		item.TextScaled = true
		item.Font = Enum.Font.GothamBold
		item.Parent = window
		local minHeight = Instance.new("UISizeConstraint")
		minHeight.MinSize = Vector2.new(0, 44)
		minHeight.Parent = item
	end
	if kindOn then
		button("BugButton", "BUG", UDim2.fromScale(0.05, 0.6), UDim2.fromScale(0.2, 0.06), Color3.fromRGB(150, 70, 70))
		button("IdeaButton", "IDEA", UDim2.fromScale(0.28, 0.6), UDim2.fromScale(0.2, 0.06), Color3.fromRGB(70, 110, 170))
	end
	button("SendButton", "SEND", UDim2.fromScale(0.55, 0.78), UDim2.fromScale(0.4, 0.15), Color3.fromRGB(60, 160, 80))
	button("CloseButton", "CLOSE", UDim2.fromScale(0.05, 0.78), UDim2.fromScale(0.3, 0.15), Color3.fromRGB(120, 60, 60))
	screen.Parent = playerGui
	return screen
end

local function refreshCount()
	local field = box
	if field == nil then
		return
	end
	-- Saisie bornée à MaxLength caractères (coupée à la frontière d'un caractère).
	local length = utf8.len(field.Text)
	if length ~= nil and length > Feedback.MaxLength then
		local cut = utf8.offset(field.Text, Feedback.MaxLength + 1)
		if cut ~= nil then
			field.Text = string.sub(field.Text, 1, cut - 1)
		end
		length = Feedback.MaxLength
	end
	-- L-858 : préfixe + texte doivent tenir dans WireMaxBytes (Net) ; coupé à la frontière d'un caractère.
	local maxBytes = Feedback.WireMaxBytes - Feedback.PrefixMaxBytes
	if kindOn and #field.Text > maxBytes then
		local cut = maxBytes
		while cut > 0 and utf8.len(string.sub(field.Text, 1, cut)) == nil do
			cut -= 1
		end
		field.Text = string.sub(field.Text, 1, cut)
		length = utf8.len(field.Text)
	end
	if countLabel then
		countLabel.Text = `{length or 0}/{Feedback.MaxLength}`
	end
end

-- Anneau doré sur le bouton choisi (UIStroke du bouton, créé s'il manque).
local function refreshKind()
	for key, item in kindButtons do
		local ring = item:FindFirstChild("SelectRing")
		if ring == nil then
			local stroke = Instance.new("UIStroke")
			stroke.Name = "SelectRing"
			stroke.Color = Color3.fromRGB(255, 200, 40)
			stroke.Thickness = 3
			stroke.Parent = item
			ring = stroke
		end
		(ring :: UIStroke).Enabled = (key == kind)
	end
end

local function setStatus(text: string)
	if statusLabel then
		statusLabel.Text = text
	end
end

function FeedbackController.IsOpen(): boolean
	return gui ~= nil and gui.Enabled
end

function FeedbackController.Close()
	if gui then
		gui.Enabled = false
	end
end

function FeedbackController.Open()
	if gui == nil then
		return
	end
	setStatus("")
	refreshKind()
	gui.Enabled = true
	refreshCount()
end

local function send()
	local field = box
	if field == nil or waiting or net == nil then
		return
	end
	local clean = Feedback.Normalize(field.Text)
	local status = Feedback.Check(clean)
	if status ~= "Ok" then
		setStatus(Feedback.Message(status))
		return
	end
	local wire = clean
	if kindOn then
		if kind == nil then
			setStatus(Feedback.Messages.PickKind)
			return
		end
		wire = Feedback.Wrap(kind :: string, clean)
	end
	waiting = true
	if sendButton then
		sendButton.Active = false
	end
	setStatus("Sending...")
	net.Client.SendFeedback:Fire(wire)
end

local function bindScreen(screen: ScreenGui)
	gui = screen
	box = first(screen, "MessageBox", "TextBox") :: TextBox?
	sendButton = first(screen, "SendButton", "GuiButton") :: GuiButton?
	countLabel = first(screen, "CharCount", "TextLabel") :: TextLabel?
	statusLabel = first(screen, "Status", "TextLabel") :: TextLabel?
	local close = first(screen, "CloseButton", "GuiButton") :: GuiButton?
	if kindOn then
		kindButtons = {}
		for _, pair in { { "bug", "BugButton" }, { "idea", "IdeaButton" } } do
			local key, name = pair[1], pair[2]
			local item = first(screen, name, "GuiButton") :: GuiButton?
			if item then
				kindButtons[key] = item
				Motion.Activated(item):Connect(function()
					kind = key
					refreshKind()
				end)
			end
		end
		-- Écran sans les deux boutons : tout part en « idée » (le serveur exige une catégorie).
		if next(kindButtons) == nil then
			kind = "idea"
		end
	end
	if box then
		(box :: TextBox):GetPropertyChangedSignal("Text"):Connect(refreshCount)
	end
	if sendButton then
		Motion.Activated(sendButton :: GuiButton):Connect(send)
	end
	if close then
		Motion.Activated(close :: GuiButton):Connect(FeedbackController.Close)
	end
end

------------------------------------------------------------------------------
-- Prompt sur chaque boîte
------------------------------------------------------------------------------

-- L-805 (13/12, Features.FeedbackPromptStreaming) : boîtes suivies après leur tag (StreamingEnabled), clés faibles.
local streamingOn = false
local watched: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function attach(instance: Instance)
	-- L-805 (12/12) : une boîte devant chaque boutique de joueur (PlotIndex 1 à 6) ; celle du modèle de parcelle rangé
	-- (ReplicatedStorage/Assets/Plots/PLOT_Shop) n'a pas d'invite, ses copies posées dans Workspace en ont une.
	if not instance:IsDescendantOf(workspace) then
		return
	end
	local part: BasePart? = nil
	if instance:IsA("BasePart") then
		part = instance
	elseif instance:IsA("Model") then
		part = instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
	end
	if streamingOn then
		-- L-805 (13/12) : avec StreamingEnabled, le Model taggé arrive chez le client avant ses pièces (PromptAnchor
		-- comprise) : l'invite se pose quand une pièce arrive, va sur PromptAnchor dès que PrimaryPart est connue, et
		-- revient quand la pièce ressort puis rentre du streaming. Jamais deux invites par boîte.
		if not watched[instance] and instance:IsA("Model") then
			watched[instance] = true
			instance.DescendantAdded:Connect(function(descendant: Instance)
				if descendant:IsA("BasePart") then
					attach(instance)
				end
			end)
			instance:GetPropertyChangedSignal("PrimaryPart"):Connect(function()
				attach(instance)
			end)
		end
		if part == nil then
			return
		end
		local existing = instance:FindFirstChild(PROMPT_NAME, true)
		if existing ~= nil then
			if existing.Parent ~= part then
				existing.Parent = part
			end
			return
		end
	elseif part == nil or part:FindFirstChild(PROMPT_NAME) then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	prompt.ActionText = Feedback.PromptAction
	prompt.ObjectText = Feedback.PromptObject
	prompt.MaxActivationDistance = Feedback.PromptDistance
	prompt.HoldDuration = Feedback.PromptHold
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function(who: Player)
		if who == localPlayer then
			FeedbackController.Open()
		end
	end)
	prompt.Parent = part
end

function FeedbackController.Start()
	if not LiveFeatures.On("FeedbackBox") then
		return
	end
	kindOn = LiveFeatures.On("FeedbackKind")
	streamingOn = LiveFeatures.On("FeedbackPromptStreaming")
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	local existing = playerGui:FindFirstChild(Feedback.ScreenName)
	if existing and existing:IsA("ScreenGui") then
		bindScreen(existing)
	else
		bindScreen(buildFallback(playerGui))
	end
	net.Client.FeedbackResult:Connect(function(status: string, message: string)
		waiting = false
		if sendButton then
			sendButton.Active = true
		end
		setStatus(message)
		if status == "Sent" then
			if box then
				box.Text = ""
			end
			if next(kindButtons) ~= nil then
				kind = nil
				refreshKind()
			end
			task.delay(CLOSE_DELAY, FeedbackController.Close)
		end
	end)
	CollectionService:GetInstanceAddedSignal(Feedback.Tag):Connect(attach)
	for _, instance in CollectionService:GetTagged(Feedback.Tag) do
		attach(instance)
	end
end

return FeedbackController

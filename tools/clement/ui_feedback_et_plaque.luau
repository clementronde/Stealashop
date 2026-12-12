--!nonstrict
-- ui_feedback_et_plaque.luau (UI-020, demandes de Clément 12/12 nuit : « il faut un UI pour que le joueur mette un texte »
-- et « le rectangle de couleur avec "<Pseudo> Shop" ne sert à rien »).
-- À lancer en Edit par l'exécutant Studio, dans le LAB (ou le DEV), jamais le TEST. NON LANCÉ à l'écriture de ce fichier.
-- Maquette Figma « Steal a Shop — UI », page Actuel, section « UI-020 » (Feedback écriture, merci ; plaque avant, après).
--
-- Deux travaux, chacun avec son interrupteur :
--   1. BUILD_FEEDBACK : crée StarterGui/UI_Feedback (ScreenGui, Enabled = false : le code l'ouvre) aux noms de Contract/UI :
--        Window > Title, MessageBox (TextBox), SendButton, CloseButton, CharCount, Status.
--      Ajouts FACULTATIFS (à annoncer à Cantin, le code ne les lit pas encore) : BugButton, IdeaButton (choix de la catégorie).
--      VERSION GRISE (aucun style) ; l'habillage (entête bleu, boutons validés Index/Shop, croix des récompenses) vient après
--      le oui de Clément, sans changer un nom.
--   2. PLAQUE : sur chaque parcelle (Workspace/Map/Hub/Shops/PLOT_Shop_* et le modèle ReplicatedStorage/Assets/Plots/PLOT_Shop*),
--      PlotDoor.NameSign.LabelGui_Front.OwnerName (le TextLabel « <Pseudo>'s Shop » que PlotService écrit) est CACHÉ
--      (Visible = false : le code continue d'écrire son Text, rien ne casse) et un ImageLabel ShopEmblem (l'icône de la
--      boutique) prend sa place. Le nom, le revenu et la vie des portes restent dans BB_ShopInfo, au-dessus.
--      Retour en arrière : mettre EMBLEM = false puis relancer, ou rendre OwnerName.Visible = true.
-- Constantes : DRY_RUN = true : rien n'est écrit. Sauvegarde : ServerStorage/MapBackups/<date>_UI_feedback_plaque.

local DRY_RUN = true
local BUILD_FEEDBACK = true
local EMBLEM = true -- true : plaque sans nom + emblème ; false : remet le nom (OwnerName visible), retire l'emblème

local DEV_PLACE_ID = 131580149465482
local LAB_PLACE_ID = 97573431489081
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")

assert(RunService:IsEdit(), "ui_feedback_et_plaque : à lancer en Edit, pas en Play.")
assert(
	game.PlaceId == DEV_PLACE_ID or game.PlaceId == LAB_PLACE_ID,
	`ui_feedback_et_plaque : place {game.PlaceId} refusée (seulement le DEV {DEV_PLACE_ID} ou le LAB {LAB_PLACE_ID}).`
)

-- Les plaques : tout NameSign.LabelGui_Front.OwnerName des parcelles (Workspace et modèles d'Assets/Plots).
local signs = {}
local function collect(root)
	if not root then
		return
	end
	for _, d in root:GetDescendants() do
		if d.Name == "OwnerName" and d:IsA("TextLabel") and d.Parent and d.Parent.Name == "LabelGui_Front" then
			table.insert(signs, d)
		end
	end
end
local hubShops = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Hub")
collect(hubShops and hubShops:FindFirstChild("Shops"))
local plots = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Plots")
collect(plots)

-- L'icône de la boutique : celle du bouton Shop du HUD (lue, jamais modifiée).
local emblemImage = nil
local hud = StarterGui:FindFirstChild("UI_HUD")
if hud then
	for _, d in hud:GetDescendants() do
		if (d.Name == "ShopButton" or d.Name == "WeaponShopButton") and d:FindFirstChild("Icon") and d.Icon:IsA("ImageLabel") then
			emblemImage = d.Icon.Image
			break
		end
	end
end

print(
	`[UI-020] {if DRY_RUN then "DRY_RUN, rien n'est écrit" else "écriture"} ; UI_Feedback {if StarterGui:FindFirstChild("UI_Feedback") then "existe (recréé)" else "à créer"} ; `
		.. `plaques trouvées : {#signs} ; emblème : {if emblemImage and emblemImage ~= "" then emblemImage else "ABSENT (le nom est seulement caché)"} ; `
		.. `EMBLEM = {EMBLEM}`
)
if DRY_RUN then
	return
end

-- Sauvegarde ------------------------------------------------------------------------------------------------------------
local backups = ServerStorage:FindFirstChild("MapBackups") or Instance.new("Folder")
backups.Name = "MapBackups"
backups.Parent = ServerStorage
local folderName = `{os.date("!%Y-%m-%d")}_UI_feedback_plaque`
local previous = backups:FindFirstChild(folderName)
if previous then
	previous:Destroy()
end
local backup = Instance.new("Folder")
backup.Name = folderName
backup.Parent = backups
local oldFeedback = StarterGui:FindFirstChild("UI_Feedback")
if oldFeedback then
	oldFeedback:Clone().Parent = backup
end
for i, label in signs do
	local gui = label.Parent
	local copy = gui:Clone()
	copy.Name = `{i}_{gui.Parent.Parent.Parent.Name}_LabelGui_Front`
	copy.Parent = backup
end

-- 1. UI_Feedback (gris) -------------------------------------------------------------------------------------------------
local FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local function make(class, name, parent, props)
	local inst = Instance.new(class)
	inst.Name = name
	for k, v in props or {} do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end
local function textProps(props)
	props.FontFace = FONT
	props.TextScaled = true
	props.TextWrapped = true
	props.TextColor3 = Color3.new(1, 1, 1)
	return props
end
local function limit(parent, minSize, maxSize)
	make("UITextSizeConstraint", "UITextSizeConstraint", parent, { MinTextSize = minSize, MaxTextSize = maxSize })
end

if BUILD_FEEDBACK then
	if oldFeedback then
		oldFeedback:Destroy()
	end
	local gui = make("ScreenGui", "UI_Feedback", nil, {
		Enabled = false,
		ResetOnSpawn = false,
		DisplayOrder = 60,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	-- Fenêtre centrée à rapport fixe (téléphone d'abord : 2,2 de large pour 1 de haut, 70 % de la largeur au plus).
	local win = make("Frame", "Window", gui, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.56),
		Size = UDim2.fromScale(0.74, 0.7),
		BackgroundColor3 = Color3.fromHex("22222A"),
		BorderSizePixel = 0,
	})
	make("UIAspectRatioConstraint", "UIAspectRatioConstraint", win, { AspectRatio = 2.3, DominantAxis = Enum.DominantAxis.Width })
	make("UISizeConstraint", "UISizeConstraint", win, { MaxSize = Vector2.new(1000, 440) })
	local title = make("TextLabel", "Title", win, textProps({
		Text = "FEEDBACK",
		Size = UDim2.fromScale(0.6, 0.14),
		Position = UDim2.fromScale(0.04, 0.03),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
	}))
	limit(title, 14, 40)
	-- La croix : un bouton de 44 px au moins ; l'habillage y clonera la croix des récompenses.
	local close = make("TextButton", "CloseButton", win, textProps({
		Text = "X",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 8),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = Color3.fromHex("5A5A66"),
	}))
	limit(close, 14, 24)
	local bug = make("TextButton", "BugButton", win, textProps({
		Text = "BUG",
		Position = UDim2.fromScale(0.04, 0.2),
		Size = UDim2.fromScale(0.22, 0.14),
		BackgroundColor3 = Color3.fromHex("5A5A66"),
	}))
	limit(bug, 11, 22)
	make("UISizeConstraint", "UISizeConstraint", bug, { MinSize = Vector2.new(96, 44) })
	local idea = make("TextButton", "IdeaButton", win, textProps({
		Text = "IDEA",
		Position = UDim2.fromScale(0.28, 0.2),
		Size = UDim2.fromScale(0.22, 0.14),
		BackgroundColor3 = Color3.fromHex("5A5A66"),
	}))
	limit(idea, 11, 22)
	make("UISizeConstraint", "UISizeConstraint", idea, { MinSize = Vector2.new(96, 44) })
	local box = make("TextBox", "MessageBox", win, textProps({
		Text = "",
		PlaceholderText = "Tell us what to fix or what to add (10 to 300 characters)",
		Position = UDim2.fromScale(0.04, 0.42),
		Size = UDim2.fromScale(0.92, 0.28),
		BackgroundColor3 = Color3.fromHex("14141A"),
		ClearTextOnFocus = false,
		MultiLine = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	}))
	-- TextScaled sur un champ de plusieurs lignes : le texte reste lisible (11 px au moins), jamais en dehors du cadre.
	limit(box, 11, 20)
	local count = make("TextLabel", "CharCount", win, textProps({
		Text = "0/300",
		Position = UDim2.fromScale(0.5, 0.72),
		Size = UDim2.fromScale(0.18, 0.07),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Right,
	}))
	limit(count, 11, 16)
	local status = make("TextLabel", "Status", win, textProps({
		Text = "",
		Position = UDim2.fromScale(0.04, 0.72),
		Size = UDim2.fromScale(0.44, 0.07),
		BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left,
	}))
	limit(status, 11, 16)
	local send = make("TextButton", "SendButton", win, textProps({
		Text = "SEND",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(0.96, 0.97),
		Size = UDim2.fromScale(0.26, 0.14),
		BackgroundColor3 = Color3.fromHex("5A5A66"),
	}))
	limit(send, 11, 24)
	make("UISizeConstraint", "UISizeConstraint", send, { MinSize = Vector2.new(120, 44) })
	for _, b in { close, bug, idea, send } do
		make("UICorner", "UICorner", b, { CornerRadius = UDim.new(0.06, 0) })
	end
	gui.Parent = StarterGui
end

-- 2. Plaque -------------------------------------------------------------------------------------------------------------
for _, label in signs do
	local gui = label.Parent
	local old = gui:FindFirstChild("ShopEmblem")
	if old then
		old:Destroy()
	end
	if EMBLEM then
		label.Visible = false
		if emblemImage and emblemImage ~= "" then
			local img = make("ImageLabel", "ShopEmblem", gui, {
				BackgroundTransparency = 1,
				Image = emblemImage,
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.6, 0.8),
			})
			img.ZIndex = label.ZIndex
		end
	else
		label.Visible = true
	end
end

print(`[UI-020] fait : UI_Feedback {if BUILD_FEEDBACK then "posé (gris)" else "non touché"} ; {#signs} plaque(s) {if EMBLEM then "sans nom" else "avec nom"}. Sauvegarde : {folderName}`)

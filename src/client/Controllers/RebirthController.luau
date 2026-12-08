--!strict
-- RebirthController (UI-120, client) : l'écran UI_Rebirth de Clément, en aperçu (Partie 2, section
-- 3.2 ; noms validés par Ironix en L-047 ; décision de Clément du 2026-11-08 : les boutons Shop, Index
-- et Rebirth du HUD sont visibles dès maintenant, L-071). La renaissance elle-même (DEV-120, MAJ 3)
-- n'est pas codée : l'écran montre la prochaine renaissance du tableau (Config/Rebirths), sans rien
-- pouvoir confirmer. Seulement si Features.Rebirth (a438 : Features.RebirthPreview retiré, inutile depuis
-- Rebirth = true) : sinon rien n'est branché et HudController cache le bouton.
--
-- Rôle :
--   - UI_HUD.RebirthButton ouvre l'écran (un 2e appui le ferme) ; CloseButton le ferme. Ouverture et
--     fermeture animées par UI/Motion (DEV-052), comme les boutiques ;
--   - la prochaine renaissance : aucun joueur n'en a encore (rien dans le profil, 9.5), donc la 1re
--     pour tous :
--       Level          « Level 0 → 1 »
--       CashAmount     argent requis (Format.money : « $10K »)
--       CashLabel      « $6.4K / $10K » : argent du joueur (attribut Cash du Player, DataService) sur
--                      l'argent requis ; « … » tant que l'attribut n'est pas posé
--       CashBar.Fill   largeur = argent du joueur / argent requis, au plus 1 ; seule la largeur en
--                      Scale change (comme GuardMeter.Fill du HUD)
--       ItemName       nom de l'objet requis (Config/Items) ; Rarity : sa rareté (Config/Rarities)
--       Icon           l'icône ICON_<ItemId> de l'objet (Contract/Icons) quand elle est livrée, sinon
--                      l'image posée par Clément
--       GainList       dans la ligne TIER_ROW (« Rebirth Aura » sur la maquette), la récompense propre
--                      au palier : depuis L-173 (a183), les tuiles de l'arbre qu'il ouvre (« New skill: Lock » ;
--                      Config/Rebirths, RewardText ; ligne cachée quand il est vide) ; ses autres lignes et les colonnes Lose
--                      et Keep gardent les textes de Clément
--       Status         texte de Clément gardé (« Not owned yet ») : le client ne peut pas savoir si le
--                      joueur a l'objet (son inventaire et son coffre-fort ne lui sont pas envoyés, et
--                      ses présentoirs peuvent être hors du streaming) ; il faudra un attribut ou un
--                      remote du serveur avec DEV-120
--       ConfirmButton  reste dans l'état Disabled (Ready et Confirm cachés) ; un clic ne fait rien
--       Hint           HINT_TEXT (« Coming soon ») à la place de « Tap twice to confirm »
--     Les textes de l'argent suivent l'attribut Cash tant que l'écran est ouvert.
-- Vague 51 (a164, DEV-120 ; RebirthService) : renaissance ouverte = l'attribut Rebirths (renaissances
-- faites) posé par le serveur sur le Player, seulement avec Features.Rebirth (ou RebirthTest en Studio).
-- Sans lui, l'aperçu ci-dessus, inchangé. Avec lui :
--       Level          « Level n → n+1 » (n = Rebirths) ; argent, objet et récompense du palier n+1
--       Status         OWNED_TEXT si l'attribut RebirthItemOwned est vrai, sinon le texte de Clément ;
--                      « Owned! » prend la couleur de l'attribut OwnedColor de Status (vert, L-168 Q4 ;
--                      facultatif), le texte de Clément retrouve sa couleur d'origine (rouge)
--       ConfirmButton  confirmation en 2 temps (L-047) : Disabled tant qu'il manque l'argent (attribut Cash)
--                      ou l'objet ; Ready sinon ; un appui → Confirm pendant CONFIRM_WINDOW s ; un 2e appui
--                      envoie Rebirth(n+1) au serveur, qui décide tout (refus : un Notify)
--       Hint           texte de Clément en Ready, HINT_CONFIRM en Confirm (a419, à la manette : Config/Gamepad.Texts.
--                      RebirthConfirm, « Press A again to rebirth », Cross sur PlayStation), HINT_LOCKED en Disabled ;
--                      Cantin (06/12) : HINT_ZONE (« Rob the zone 6 first! ») en Disabled tant que l'attribut
--                      RebirthZoneReady est false (verrou de zone de la table 2, Config/Rebirths.RequiredHeistZone ;
--                      absent : aucun verrou). Aucun élément de l'écran n'est dédié à cette condition : seul Hint la dit
--       KeepList.Row1  KEEP_TEXT (les 3 objets qui rapportent le plus sont gardés : le choix de Clément est
--                      retiré, L-158) ; les autres lignes des colonnes gardent leurs textes ; L-545 (Features.RebirthKeepAll :
--                      seul l'argent part) : rien n'est écrit, la ligne de Clément reste
--     L'écran se ferme quand Rebirths monte (renaissance faite) ; vague 72 (a244, L-229) : le son « Rebirth »
--     part alors en 2D (muet s'il manque). Features.Rebirth est vrai depuis la vague 72 : l'aperçu ne se voit
--     plus que si le serveur ne pose pas l'attribut (profil pas encore chargé).
-- Textes en capitales si le texte d'exemple de Clément l'est (« INSTANT NOODLES », « RARE »), comme
-- dans les boutiques. Éléments cherchés par leur nom parmi les descendants (Contract/Find) ; un
-- élément absent est sauté (le ContractChecker le signale). Seuls sont touchés : Enabled de l'écran,
-- les textes, la visibilité des états du bouton, la largeur de Fill et l'image de Icon (2.2, « Libre
-- pour Ironix ») ; jamais un style, ni la couleur de Rarity. Un écran recréé (ResetOnSpawn) est
-- rebranché, fermé.
--
-- API (client) : aucune.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Items = require(Config:WaitForChild("Items"))
local Rarities = require(Config:WaitForChild("Rarities"))
local Rebirths = require(Config:WaitForChild("Rebirths"))
local Contract = Shared:WaitForChild("Contract")
local Find = require(Contract:WaitForChild("Find"))
local Icons = require(Contract:WaitForChild("Icons"))
local Format = require(Shared:WaitForChild("Format"))
local Gamepad = require(Shared:WaitForChild("Gamepad")) -- a419 : aide de la confirmation au bouton de la manette
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))

-- L-545 (Clément, 28/11 : « Seul l'argent part ») : Features.RebirthKeepAll (partout) ou RebirthKeepAllDev (jeu DEV et
-- TEST, Config/ProductIds.IsDev ; module absent ou en erreur : non), lus une fois, comme RebirthService.
local KEEP_ALL: boolean = (function(): boolean
	local ok, result = pcall(function(): boolean
		local features = require(Config:WaitForChild("Features")) :: any
		local productIds = require(Config:WaitForChild("ProductIds")) :: any
		return features.RebirthKeepAll == true or (features.RebirthKeepAllDev == true and productIds.IsDev == true)
	end)
	return ok and result == true
end)()

-- Cantin (08/12) : Features.RebirthCashWarning (partout) ou RebirthCashWarningDev (jeu DEV et TEST), lus une fois comme
-- KEEP_ALL : l'écran dit que TOUT le solde part (RebirthService : SpendCash(data.Cash)) et ce qui est gardé selon la règle
-- active. Texte écrit dans Hint (aucun élément dédié dans UI_Rebirth) : à l'étape Ready (avec ce qui est gardé) et à
-- l'étape Confirm (avec « Tap again »).
local CASH_WARNING: boolean = (function(): boolean
	local ok, result = pcall(function(): boolean
		local features = require(Config:WaitForChild("Features")) :: any
		local productIds = require(Config:WaitForChild("ProductIds")) :: any
		return features.RebirthCashWarning == true or (features.RebirthCashWarningDev == true and productIds.IsDev == true)
	end)
	return ok and result == true
end)()
local WARN_CASH_TEXT = "All your cash will be reset (%s)"
local WARN_KEPT_ALL = "Kept: your items, index, skill tree and Robux purchases"
local WARN_KEPT_3 = "Kept: your 3 best items, index, skill tree and Robux purchases. All the rest resets"

-- Écran branché.
type Screen = {
	gui: ScreenGui,
	fill: GuiObject?, -- CashBar.Fill
	fillSize: UDim2, -- taille de Fill posée par Clément : seule la largeur en Scale change
	connections: { RBXScriptConnection },
	-- Textes de Clément relevés au branchement, remis quand l'état change (vague 51).
	statusText: string?,
	hintText: string?,
	-- L-168 Q4 (a183) : ItemRequirement.Status, sa couleur de Clément et son attribut OwnedColor (Color3, facultatif).
	status: TextLabel?,
	statusColor: Color3,
	ownedColor: Color3?,
}

local SCREEN = "UI_Rebirth"
local HUD = "UI_HUD"
local HUD_BUTTON = "RebirthButton"
local CASH_ATTRIBUTE = "Cash" -- posé par DataService sur le Player

-- Aperçu (renaissance coupée) : tous les joueurs sont au niveau 0.
local PREVIEW_LEVEL = 0
-- Vague 51 : attributs posés par RebirthService quand la renaissance est ouverte.
local COUNT_ATTRIBUTE = "Rebirths"
local OWNED_ATTRIBUTE = "RebirthItemOwned"
-- Cantin (06/12) : verrou de zone (RebirthService), posé seulement avec la table 2 de l'économie.
local ZONE_ATTRIBUTE = "RebirthZoneReady"
local HINT_ZONE = "Rob the zone %d first!" -- même texte que le refus du serveur (V0 du chef code)
-- V0 proposés, absents du doc : textes et délai de la confirmation en 2 temps, ligne de la colonne Keep.
local CONFIRM_WINDOW = 4 -- s pendant lesquelles le 2e appui confirme
local OWNED_TEXT = "Owned!"
local OWNED_COLOR_ATTRIBUTE = "OwnedColor" -- Color3 posé par Clément sur ItemRequirement.Status (L-168 Q4)
local HINT_CONFIRM = "Tap again to rebirth"
local HINT_LOCKED = "Get the cash and the item first"
local KEEP_ROW = "KeepList.Row1.RowLabel"
local KEEP_TEXT = "Your 3 best items"

-- V0 proposés, absents du doc : textes de l'écran, en anglais (L-036).
local LEVEL_TEXT = "Level %d → %d" -- niveau actuel, niveau suivant
local CASH_TEXT = "%s / %s" -- argent du joueur, argent requis
local HINT_TEXT = "Coming soon"
local UNKNOWN_TEXT = "…" -- argent pas encore posé par le serveur (comme le HUD)
-- V0 proposé, absent du contrat : la ligne de GainList (nom relevé dans Studio le 2026-11-08) qui
-- montre la récompense propre au palier, et le TextLabel de chaque ligne.
local TIER_ROW = "Row2"
local ROW_LABEL = "RowLabel"
-- Vague 72 (a244, L-229) : son de la renaissance faite (Assets/Sounds/…/Rebirth, 2D).
local REBIRTH_SOUND = "Rebirth"
-- États du bouton en 2 temps (L-047), un seul visible : Disabled seul en aperçu.
local BUTTON_STATES = { "Disabled", "Ready", "Confirm" }

local IS_STUDIO = RunService:IsStudio()

local RebirthController = {}

local localPlayer = Players.LocalPlayer
local screen: Screen? = nil
local isOpen = false
local reported: { [string]: boolean } = {}
local armedUntil = 0 -- os.clock() de fin de la confirmation en cours (0 : aucune)
local net: any = nil -- Shared/Net, chargé au premier envoi

-- Une ligne de sortie par sujet, en Studio seulement.
local function reportOnce(key: string, message: string)
	if IS_STUDIO and not reported[key] then
		reported[key] = true
		print(message)
	end
end

-- Textes ---------------------------------------------------------------------------------------

-- En capitales si le texte d'exemple de Clément l'est (« INSTANT NOODLES »), sinon tel quel.
local function matchCase(sample: string, text: string): string
	if string.find(sample, "%a") ~= nil and sample == string.upper(sample) then
		return string.upper(text)
	end
	return text
end

-- Écrit `text` dans l'élément `path` de `root` s'il affiche un texte, à la casse de son texte actuel ;
-- élément absent : rien.
local function setText(root: Instance, path: string, text: string)
	local found = Find.path(root, path)
	if found and (found:IsA("TextLabel") or found:IsA("TextButton")) then
		local label = found :: any
		local written = matchCase(label.Text, text)
		if label.Text ~= written then
			label.Text = written
		end
	end
end

local function guiObject(root: Instance, path: string): GuiObject?
	local found = Find.path(root, path)
	return if found and found:IsA("GuiObject") then found :: GuiObject else nil
end

local function setVisible(element: GuiObject?, visible: boolean)
	if element and element.Visible ~= visible then
		element.Visible = visible
	end
end

local function cashOf(): number?
	local value = localPlayer:GetAttribute(CASH_ATTRIBUTE)
	return if type(value) == "number" and value == value then value else nil
end

-- Écran -----------------------------------------------------------------------------------------

-- Renaissances faites (attribut du serveur), nil en aperçu.
local function liveCount(): number?
	local value = localPlayer:GetAttribute(COUNT_ATTRIBUTE)
	if type(value) == "number" and value == value and value >= 0 and value < math.huge then
		return math.floor(value)
	end
	return nil
end

local function currentLevel(): number
	return liveCount() or PREVIEW_LEVEL
end

local function nextTier(): Rebirths.Tier?
	return Rebirths.Get(currentLevel() + 1)
end

-- Cantin (06/12) : la zone demandée n'est pas encore braquée (attribut du serveur false ; absent : aucun verrou).
local function zoneLocked(): boolean
	return localPlayer:GetAttribute(ZONE_ATTRIBUTE) == false
end

-- La renaissance ouverte et possible d'après ce que le client voit (le serveur revérifie tout).
local function canRebirth(): boolean
	local tier = nextTier()
	local cash = cashOf()
	return liveCount() ~= nil
		and tier ~= nil
		and cash ~= nil
		and cash >= tier.Cash
		and localPlayer:GetAttribute(OWNED_ATTRIBUTE) == true
		and not zoneLocked()
end

local function isArmed(): boolean
	return armedUntil > 0 and os.clock() < armedUntil
end

-- Cantin (08/12) : « All your cash will be reset ($X) », X = le solde réel (attribut Cash), pas le prix du palier.
local function cashWarning(): string
	local cash = cashOf()
	return string.format(WARN_CASH_TEXT, if cash then Format.money(cash) else UNKNOWN_TEXT)
end

-- Argent : CashAmount, CashLabel et la largeur de CashBar.Fill.
local function refreshCash(current: Screen)
	local tier = nextTier()
	if tier == nil then
		return
	end
	local cash = cashOf()
	setText(current.gui, "CashRequirement.CashAmount", Format.money(tier.Cash))
	setText(current.gui, "CashRequirement.CashLabel", string.format(CASH_TEXT, if cash then Format.money(cash) else UNKNOWN_TEXT, Format.money(tier.Cash)))
	local fill = current.fill
	if fill then
		local size = current.fillSize
		local fraction = if cash and tier.Cash > 0 then math.clamp(cash / tier.Cash, 0, 1) else 0
		local wanted = UDim2.new(fraction, size.X.Offset, size.Y.Scale, size.Y.Offset)
		if fill.Size ~= wanted then
			fill.Size = wanted
		end
	end
end

-- Tout l'écran : niveau, argent, objet, récompense, bouton et indication.
local function refresh(current: Screen)
	local gui = current.gui
	local tier = nextTier()
	if tier == nil then
		return
	end
	setText(gui, "Level", string.format(LEVEL_TEXT, currentLevel(), tier.Level))
	refreshCash(current)

	local item = Items.ById[tier.ItemId]
	if item then
		setText(gui, "ItemRequirement.ItemName", item.DisplayName)
		local rarity = Rarities.ById[item.Rarity]
		if rarity then
			setText(gui, "ItemRequirement.Rarity", rarity.DisplayName)
		end
		local texture = Icons.get(item.Id)
		local icon = Find.path(gui, "ItemRequirement.Icon")
		if texture and icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) and (icon :: any).Image ~= texture then
			(icon :: any).Image = texture
		end
	end
	setText(gui, `GainList.{TIER_ROW}.{ROW_LABEL}`, tier.RewardText)
	-- Vague 54 : palier sans récompense propre (RewardText vide, 2e renaissance) : sa ligne est cachée.
	local tierRow = Find.path(gui, `GainList.{TIER_ROW}`)
	if tierRow and tierRow:IsA("GuiObject") then
		tierRow.Visible = tier.RewardText ~= ""
	end

	local live = liveCount() ~= nil
	local shown = "Disabled"
	local hint = HINT_TEXT
	if live then
		local owned = localPlayer:GetAttribute(OWNED_ATTRIBUTE) == true
		local status = if owned then OWNED_TEXT else current.statusText
		if status then
			setText(gui, "ItemRequirement.Status", status)
		end
		-- L-168 Q4 : « Owned! » à la couleur OwnedColor de Clément (vert), sinon sa couleur d'origine (rouge).
		local statusLabel = current.status
		if statusLabel then
			local color = (if owned then current.ownedColor else nil) or current.statusColor
			if statusLabel.TextColor3 ~= color then
				statusLabel.TextColor3 = color
			end
		end
		if not KEEP_ALL then -- L-545 : tout gardé, la ligne de Clément (« Everything except Cash ») reste
			setText(gui, KEEP_ROW, KEEP_TEXT)
		end
		if not canRebirth() then
			armedUntil = 0
			local zone = Rebirths.RequiredHeistZone
			hint = if zoneLocked() and zone ~= nil then string.format(HINT_ZONE, zone) else HINT_LOCKED
		elseif isArmed() then
			local pad = if Gamepad.IsActive() then Gamepad.Config() else nil -- a419 : « Press A again to rebirth »
			shown, hint = "Confirm", if pad then string.format(pad.Texts.RebirthConfirm, Gamepad.KeyText(Enum.KeyCode.ButtonA)) else HINT_CONFIRM
			if CASH_WARNING then
				hint = cashWarning() .. "\n" .. hint
			end
		else
			armedUntil = 0
			shown, hint = "Ready", current.hintText or HINT_TEXT
			if CASH_WARNING then
				hint = cashWarning() .. "\n" .. (if KEEP_ALL then WARN_KEPT_ALL else WARN_KEPT_3)
			end
		end
	end
	local button = Find.path(gui, "ConfirmButton")
	if button then
		for _, state in BUTTON_STATES do
			setVisible(guiObject(button, state), state == shown)
		end
	end
	setText(gui, "Hint", hint)
end

-- Appui sur ConfirmButton : rien en aperçu ou sans les conditions ; Ready → Confirm ; Confirm → envoi.
local function onConfirm()
	local current = screen
	if current == nil or liveCount() == nil or not canRebirth() then
		return
	end
	if not isArmed() then
		armedUntil = os.clock() + CONFIRM_WINDOW
		refresh(current)
		task.delay(CONFIRM_WINDOW, function()
			local now = screen
			if now and now.gui.Parent ~= nil and armedUntil > 0 and not isArmed() then
				armedUntil = 0
				refresh(now)
			end
		end)
		return
	end
	armedUntil = 0
	local tier = nextTier()
	if tier then
		if net == nil then
			net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
		end
		net.Client.Rebirth:Fire(tier.Level)
	end
	refresh(current)
end

local function close()
	isOpen = false
	local current = screen
	if current then
		Motion.Close(current.gui)
	end
end

local function bind(gui: ScreenGui)
	local old = screen
	if old then
		for _, connection in old.connections do
			connection:Disconnect()
		end
	end
	isOpen = false
	gui.Enabled = false -- fermé jusqu'au bouton du HUD
	Motion.SetCloser(gui, close) -- un autre écran du groupe ScreenGroup s'ouvre (L-089)

	local fill = guiObject(gui, "CashRequirement.CashBar.Fill")
	local function textOf(path: string): string?
		local found = Find.path(gui, path)
		return if found and (found:IsA("TextLabel") or found:IsA("TextButton")) then (found :: any).Text else nil
	end
	local statusFound = Find.path(gui, "ItemRequirement.Status")
	local status: TextLabel? = if statusFound and statusFound:IsA("TextLabel") then statusFound :: TextLabel else nil
	local ownedColor: any = if status then status:GetAttribute(OWNED_COLOR_ATTRIBUTE) else nil
	local current: Screen = {
		gui = gui,
		fill = fill,
		fillSize = if fill then fill.Size else UDim2.new(),
		connections = {},
		statusText = textOf("ItemRequirement.Status"),
		hintText = textOf("Hint"),
		status = status,
		statusColor = if status then status.TextColor3 else Color3.new(),
		ownedColor = if typeof(ownedColor) == "Color3" then ownedColor else nil,
	}
	screen = current
	armedUntil = 0
	local closeButton = Find.path(gui, "CloseButton")
	if closeButton and closeButton:IsA("GuiButton") then
		table.insert(current.connections, Motion.Activated(closeButton :: GuiButton):Connect(close))
	end
	local confirmButton = Find.path(gui, "ConfirmButton")
	if confirmButton and confirmButton:IsA("GuiButton") then
		table.insert(current.connections, Motion.Activated(confirmButton :: GuiButton):Connect(onConfirm))
	end
	refresh(current)
end

-- Écran branché encore présent, ou celui de PlayerGui (branché au passage), ou nil.
local function currentScreen(): Screen?
	local current = screen
	if current and current.gui.Parent ~= nil then
		return current
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if playerGui then playerGui:FindFirstChild(SCREEN) else nil
	if gui and gui:IsA("ScreenGui") then
		bind(gui :: ScreenGui)
		return screen
	end
	return nil
end

local function open()
	local current = currentScreen()
	if current == nil then
		reportOnce("screen", `[Rebirth] écran {SCREEN} absent de PlayerGui : le bouton Rebirth n'ouvre rien`)
		return
	end
	isOpen = true
	refresh(current)
	Motion.Open(current.gui)
end

local function toggle()
	if isOpen then
		close()
	else
		open()
	end
end

-- Son ---------------------------------------------------------------------------------------------

-- Vague 72 (a244, L-229) : le son REBIRTH_SOUND en 2D quand l'attribut Rebirths monte (renaissance faite).
-- Cherché par MarkerSounds.find (Assets/Sounds, sous-dossiers compris) ; absent : muet, jamais d'erreur.
local function playRebirthSound()
	local ok, err = pcall(function(): boolean
		local anim = Shared:FindFirstChild("Anim")
		local module = if anim then anim:FindFirstChild("MarkerSounds") else nil
		if module == nil or not module:IsA("ModuleScript") then
			return false
		end
		local sounds = require(module) :: any
		local template = sounds.find(REBIRTH_SOUND)
		if template then
			sounds.playSound(template, nil)
		else
			reportOnce("sound", `[Rebirth] son « {REBIRTH_SOUND} » absent de ReplicatedStorage.Assets.Sounds : renaissance muette`)
		end
		return true
	end)
	if not ok then
		reportOnce("soundError", `[Rebirth] son « {REBIRTH_SOUND} » : {err}`)
	end
end

-- Bouton du HUD ---------------------------------------------------------------------------------

local hudBound: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function bindHud(gui: Instance)
	if hudBound[gui] then
		return
	end
	-- Chaque exemplaire du bouton (L-099 point 1 : UI_HUD.LeftRail sur PC et UI_HUD.LeftRailTouch sur
	-- téléphone ont les mêmes boutons) ouvre et ferme l'écran.
	local bound = 0
	for _, found in Find.all(gui, HUD_BUTTON) do
		if found:IsA("GuiButton") then
			Motion.Activated(found :: GuiButton):Connect(toggle)
			bound += 1
		end
	end
	if bound == 0 then
		reportOnce("hud", `[Rebirth] {HUD}.{HUD_BUTTON} introuvable ou pas un bouton : l'écran {SCREEN} ne s'ouvre pas`)
		return
	end
	hudBound[gui] = true
end

function RebirthController.Start()
	if not Rebirths.Enabled then
		return -- renaissance coupée : rien n'est branché
	end
	localPlayer:GetAttributeChangedSignal(CASH_ATTRIBUTE):Connect(function()
		local current = screen
		if isOpen and current and current.gui.Parent ~= nil then
			if liveCount() ~= nil then
				refresh(current) -- l'argent change aussi l'état du bouton
			else
				refreshCash(current)
			end
		end
	end)
	-- Vague 51 : renaissance ouverte ou faite, objet requis trouvé ou perdu (RebirthService).
	local lastCount = liveCount()
	localPlayer:GetAttributeChangedSignal(COUNT_ATTRIBUTE):Connect(function()
		local count = liveCount()
		local done = count ~= nil and lastCount ~= nil and count > lastCount
		lastCount = count
		armedUntil = 0
		if done then
			playRebirthSound()
		end
		local current = screen
		if current and current.gui.Parent ~= nil then
			refresh(current)
			if done and isOpen then
				close() -- renaissance faite
			end
		end
	end)
	localPlayer:GetAttributeChangedSignal(OWNED_ATTRIBUTE):Connect(function()
		local current = screen
		if current and current.gui.Parent ~= nil then
			refresh(current)
		end
	end)
	-- Cantin (06/12) : zone demandée braquée ou pas (verrou de la table 2).
	localPlayer:GetAttributeChangedSignal(ZONE_ATTRIBUTE):Connect(function()
		local current = screen
		if current and current.gui.Parent ~= nil then
			refresh(current)
		end
	end)

	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == SCREEN and child:IsA("ScreenGui") then
			bind(child :: ScreenGui)
		elseif child.Name == HUD and child:IsA("ScreenGui") then
			bindHud(child)
		end
	end)
	local existing = playerGui:FindFirstChild(SCREEN)
	if existing and existing:IsA("ScreenGui") then
		bind(existing :: ScreenGui)
	end
	local hud = playerGui:FindFirstChild(HUD)
	if hud and hud:IsA("ScreenGui") then
		bindHud(hud)
	end
end

return RebirthController

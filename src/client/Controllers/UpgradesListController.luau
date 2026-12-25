--!strict
-- UpgradesListController (L-801, Clément 12/12, UPG-001 : « une liste en 3 onglets remplace l'arbre » ; client). Allumé
-- seulement avec Features.UpgradesList / …Dev, lu au chargement par Config/SkillTree (SkillTree.UpgradesList) ; coupé, ce
-- contrôleur ne fait rien et le bouton Upgrades ouvre l'arbre comme avant (SkillTreeController).
--
-- Rôle : UI_HUD.SkillTreeButton (tous ses exemplaires) ouvre et ferme l'écran UI_Upgrades de Clément ; tant qu'il manque
-- dans PlayerGui, un repli gris construit par le code (ScreenGui UI_UpgradesFallback, mêmes noms, aucune couleur de
-- Clément). Onglets Defense, Attack, Money (SkillTree.ListTabs) ; une ligne par compétence dont Category est l'onglet
-- (Config/SkillTree), dans l'ordre de SkillTree.List, sauf une compétence cachée sur ce serveur (HiddenHere) ou retirée.
-- Le serveur décide de tout (SkillTreeService, remote BuySkill) : le client n'envoie qu'un Id ; un 2e appui sur le même
-- bouton est ignoré tant que la réponse n'est pas arrivée (PENDING_TIMEOUT). Le niveau vient de l'attribut Skill_<Id>
-- du joueur, l'argent de l'attribut Cash.
--
-- Noms lus dans UI_Upgrades (Contract/UI ; noms proposés par l'équipe de Clément, UPG-001, section « Écran ») :
--   Tabs.DefenseTab, Tabs.AttackTab, Tabs.MoneyTab (chacun : Selected, visible sur l'onglet choisi ; TabAlert, visible
--   quand une ligne de l'onglet s'achète avec l'argent du joueur) ; Window.CloseButton ; Window.List (ScrollingFrame) et
--   son Template caché, cloné par le code (les lignes Preview_<Id> d'exemple sont cachées) ; dans le Template :
--   IconTile.Icon (image de Config/SkillTree si Icon), SkillName, Pips.Pip_1 à Pip_5 (chacun avec Fill, visible si le
--   niveau est acheté ; pastilles au-delà de MaxLevel cachées), LevelLabel (« LV 1/4 »), ValueLabel (« 60s → 90s »,
--   « 150s » au dernier niveau), BuyButton (PriceLabel, Shade visible quand l'argent manque, jamais avec SmallScreens2212), MaxBadge (MaxLabel),
--   LockedBadge (LockedLabel : « OPENS AFTER REINFORCED DOOR LV 1 », « REACH REBIRTH 1 », « SOON »). Un élément absent
--   est sauté. Seuls Visible, Text, Icon.Image et (L-1001) la couleur du UIGradient des lignes clonées sont écrits.
--   L-1001 (Cantin, 22/12 ; Features.UpgradesBoardLook / …Dev, lu à chaque construction des lignes et à chaque
--   rafraîchissement) : les textes et les couleurs de la planche de Clément, dans CET écran seulement : noms en capitales
--   (« DOOR HP », « LOCK TIME », aussi dans « OPENS AFTER … »), prix sans « $ » (« 2.6K »), textes courts de Luck Pick ;
--   lignes d'ATTACK et de MONEY à la couleur du UIGradient des lignes d'exemple de Clément (ROW_SAMPLES), lue au moment
--   de l'affichage. Exemple absent : la ligne garde la couleur du Template. Coupé : comme avant.
--   L-801 v4 (Features.UpgradesBestTag / …Dev, lu à chaque rafraîchissement ; coupé : ces éléments ne sont jamais montrés) :
--   BestTag (> BestLabel) dans une ligne, « BEST », visible sur UNE seule ligne par onglet : la moins chère que le joueur peut
--   payer maintenant (état Buy ; aucune si rien n'est payable ; à prix égal, la première de la liste) ; BestOutline (le
--   contour doré, GuiObject ou UIStroke, facultatif : sans lui, rien) suit BestTag. L-1001 : éteint (« y a pas de best », Clément).
--   ComingSoon (> ComingSoonLabel) dans List, sans interrupteur depuis L-1001 (il ne part pas
--   avec BEST), montré quand l'onglet a moins de COMING_SOON_BELOW lignes (son LayoutOrder passe après les lignes s'il est plus bas).
-- Chantier de fidélité du 16/12, lot D :
--   - F-042 (Features.F2RPressedStates / …Dev, Controllers/UI/PressedState) : onglets F2R à Relief et Pressed : l'onglet
--     choisi enfoncé (Pressed), les autres en relief, texte Label entre ses deux places de la maquette ; Selected comme avant ;
--   - F-063 (Features.SpendFxL338 / …Dev, Controllers/UI/SpendFx) : achat confirmé (Skill_<Id> monte au plus 5 s après le
--     clic) : gerbe SpendBit depuis le BuyButton de la ligne.
--   Coupés : comme avant.
-- Cantin 16/12 (Play DEV : « je vois juste Lock, Doorbreaker et Offline Time », « je clique dans le vide, ça achète des
-- trucs » ; Features.UpgradesListSlots / …Dev, lu à chaque construction des lignes et à chaque appui) : l'écran F2R de
-- Clément n'a ni UIListLayout ni UIGridLayout dans List, ses lignes d'exemple Preview_* sont posées à la main ; les lignes
-- clonées tombaient toutes à la place du Template (une seule visible par onglet, la dernière), et un appui sur la place
-- vide d'une ligne fermée allait au BuyButton d'une ligne cachée dessous. Allumé, sans layout dans List : la ligne n prend
-- la place de la n-ième ligne de la maquette (place du Template + (n − 1) × l'écart entre les deux premières Preview_*,
-- sinon la hauteur du Template), avec une copie de l'ombre F2R_Shadow_<Template> au même décalage ; ComingSoon à la place
-- qui suit la dernière ligne. Avec un layout, places laissées au layout (comme avant). Dans tous les cas : ombres
-- F2R_Shadow_Preview_* cachées avec leurs lignes ; ombre du prix (F2R_Shadow_PriceLabel) = prix ; ValueLabel au texte riche
-- du Template de la maquette (« a<…>→<…><font …>b</font> »), texte brut sinon ; un achat ne part que du BuyButton visible
-- d'une ligne de l'écran ouvert. Coupé : comme avant.
--
-- L-1050 point 7 (Clément, 25/12 : « on ne peut pas faire défiler jusqu'aux défenses » ; Features.Screens2512 / …Dev, lu à chaque
-- construction des lignes) : l'ancien écran livrait List avec ScrollingEnabled = false et un canvas nul, tout était coupé à partir de la
-- 4e ligne ; le nouveau (25/12) a un canvas fixe pour 4 lignes. Le code ne touche à rien tant que les lignes tiennent dans le canvas
-- livré ; sinon (ancien écran, ou une 5e ligne) il l'agrandit juste ce qu'il faut et la liste défile. Un onglet choisi repart en
-- haut. ScrollBarThickness reste celle de Clément.
--
-- API (client ; barre de commande en Studio, bancs) :
--   UpgradesListController.Open() / .Close() / .Toggle()
--   UpgradesListController.SelectTab(name) -> boolean       « Defense », « Attack » ou « Money »
--   UpgradesListController.GetState() -> { Enabled, Open, Tab, Rows = { [Id] = état }, Fallback }
--       état : « Buy », « Need », « Max », « Locked » ou « Soon »

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local SkillTree = require(Config:WaitForChild("SkillTree"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Format = require(Shared:WaitForChild("Format"))
-- F-048 : repli signalé en DEV, rattachement tardif (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()
local features = require(Config:WaitForChild("Features")) :: any
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))
-- Chantier de fidélité, lot D (F-063, Features.SpendFxL338) : Controllers/UI/SpendFx s'il est là ; absent (bancs à liste de
-- modules fixe) : aucune gerbe, comme avant.
local SpendFx: any = (function(): any
	local ok, result = pcall(function(): any
		local ui = script.Parent:FindFirstChild("UI")
		local module = if ui then ui:FindFirstChild("SpendFx") else nil
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		return (require :: any)(module)
	end)
	return if ok and type(result) == "table" then result else nil
end)()
-- Lot D (F-042) : Controllers/UI/PressedState s'il est là ; absent (bancs à liste de modules fixe) : comme avant.
local PressedState: any = (function(): any
	local ok, result = pcall(function(): any
		local ui = script.Parent:FindFirstChild("UI")
		local module = if ui then ui:FindFirstChild("PressedState") else nil
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		return (require :: any)(module)
	end)
	return if ok and type(result) == "table" then result else nil
end)()

type Skill = SkillTree.Skill
type RowState = "Buy" | "Need" | "Max" | "Locked" | "Soon"
type Row = {
	skill: Skill,
	frame: GuiObject,
	state: RowState,
}
type Screen = {
	gui: ScreenGui,
	list: Instance,
	template: GuiObject,
	tabs: { [string]: GuiObject },
	rows: { Row },
	connections: { RBXScriptConnection },
	fallback: boolean,
	pressed: any, -- lot D (F-042) : groupe PressedState des onglets (nil sans le module)
	-- UpgradesListSlots : places de la maquette (laidOut : List a un layout, les places sont les siennes), ombre du Template,
	-- copies d'ombre des lignes, texte riche de ValueLabel coupé en deux autour de la valeur suivante (nil : texte brut).
	laidOut: boolean,
	slotStep: UDim,
	shadow: GuiObject?,
	shadows: { GuiObject },
	valueRich: { string }?,
	canvas: { size: UDim2, enabled: boolean, direction: Enum.ScrollingDirection }?, -- L-1050 point 7 : List telle que livrée
}

local SCREEN = "UI_Upgrades"
local FALLBACK = "UI_UpgradesFallback"
local HUD = "UI_HUD"
local HUD_BUTTON = "SkillTreeButton"
local REMOTE = "BuySkill"
local CASH_ATTRIBUTE = "Cash" -- posé par DataService sur le Player
local PENDING_TIMEOUT = 1 -- s, comme SkillTreeController
local MAX_PIPS = 5
local COMING_SOON_BELOW = 4 -- L-801 v4 : « MORE UPGRADES COMING SOON » sous ce nombre de lignes (V0 ; Money en a 2)
local PREVIEW_PREFIX = "Preview_"
local SHADOW_PREFIX = "F2R_Shadow_" -- ombre d'un élément de l'écran F2R (sœur de l'élément, même nom préfixé)
local LAYOUTS = { "UIListLayout", "UIGridLayout", "UITableLayout", "UIPageLayout" }
-- Textes du jeu en anglais (L-036), V0 à valider par Clément.
local TEXT = {
	Title = "UPGRADES",
	Level = "LV %d/%d",
	Value = "%s → %s",
	None = "None",
	Max = "MAX",
	Opens = "OPENS AFTER %s LV %d",
	Rebirth = "REACH REBIRTH %d",
	Soon = "SOON",
	Tabs = { Defense = "DEFENSE", Attack = "ATTACK", Money = "MONEY" } :: { [string]: string },
}

-- L-1001 : noms de la planche qui ne sont pas le DisplayName en capitales ; textes courts de Luck Pick (V0 : ceux de
-- Config/SkillTree débordent de la ligne, « Even bigger zone → Huge zone ») ; ligne d'exemple de Clément dont chaque
-- onglet prend les couleurs (Defense : celles du Template).
local BOARD_NAMES: { [string]: string } = { GlassThickness = "DOOR HP", Curtain = "LOCK TIME" }
local BOARD_PICK: { [number]: string } = { [0] = "Locked", "Open", "Big zone", "Bigger", "Huge", "Max zone" }
local ROW_SAMPLES: { [string]: string } = {
	Attack = "AttackPreview.Preview_DoorBreaker",
	Money = "MoneyPreview.Preview_BoxLuck",
}

local localPlayer = Players.LocalPlayer

-- Jeu DEV (Config/ProductIds.IsDev) : variantes …Dev des interrupteurs. Module absent ou en erreur : non.
local isDevGame = (function(): boolean
	local module = Config:FindFirstChild("ProductIds")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, result = pcall(require, module :: any)
	return ok and type(result) == "table" and (result :: any).IsDev == true
end)()

local function bestOn(): boolean
	return features.UpgradesBestTag == true or (features.UpgradesBestTagDev == true and isDevGame)
end

-- L-900 point 6 (Features.UiMatchMockups / UiMatchMockupsDev, lu à chaque rafraîchissement) : Header.BalanceBox.BalanceLabel
-- (et son ombre de texte F2R_Shadow_BalanceLabel s'il y en a une) = solde du joueur, « 5.2M » comme la maquette ; seul le
-- texte est écrit, la visibilité reste celle de Clément. Coupé : rien n'est écrit, comme avant.
local BALANCE_LABELS = { "BalanceLabel", "F2R_Shadow_BalanceLabel" }
local function matchOn(): boolean
	return features.UiMatchMockups == true or (features.UiMatchMockupsDev == true and isDevGame)
end

-- Cantin 16/12 (Features.UpgradesListSlots / …Dev) : lignes aux places de la maquette, clic seulement sur un vrai bouton.
local function slotsOn(): boolean
	return features.UpgradesListSlots == true or (features.UpgradesListSlotsDev == true and isDevGame)
end

-- L-1050 point 7 (Features.Screens2512 / …Dev) : la liste défile.
local function scrollOn(): boolean
	return features.Screens2512 == true or (features.Screens2512Dev == true and isDevGame)
end

-- L-1001 (Features.UpgradesBoardLook / …Dev) : textes et couleurs de la planche de Clément.
local function boardOn(): boolean
	return features.UpgradesBoardLook == true or (features.UpgradesBoardLookDev == true and isDevGame)
end

-- L-801 (Clément 14/12 : « le bouton n'est jamais grisé », l'alerte vient après le clic ; Features.SmallScreens2212 / …Dev).
local function neverGrey(): boolean
	return features.SmallScreens2212 == true or (features.SmallScreens2212Dev == true and isDevGame)
end

-- Nom d'une compétence sur cet écran.
local function nameOf(skill: Skill): string
	if not boardOn() then
		return skill.DisplayName
	end
	return BOARD_NAMES[skill.Id] or string.upper(skill.DisplayName)
end

local UpgradesListController = {}

local screen: Screen? = nil
local isOpen = false
-- Onglets dans l'ordre (SkillTree.ListTabs, nil coupé : ce contrôleur ne fait alors rien).
local TABS: { string } = SkillTree.ListTabs or { "Defense", "Attack", "Money" }
local tab: string = TABS[1]
local pending: { [string]: number } = {}
local hudBound: { [Instance]: boolean } = {}
local net: any = nil
local reported: { [string]: boolean } = {}

local function enabled(): boolean
	return SkillTree.UpgradesList == true
end

local function reportOnce(key: string, message: string)
	if not reported[key] then
		reported[key] = true
		warn(message)
	end
end

local function setText(object: Instance?, text: string)
	if object and (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then
		if (object :: any).Text ~= text then
			(object :: any).Text = text
		end
	end
end

local function setVisible(object: Instance?, visible: boolean)
	if object and object:IsA("GuiObject") and (object :: GuiObject).Visible ~= visible then
		(object :: GuiObject).Visible = visible
	end
end

local function levelOf(id: string): number
	local value = localPlayer:GetAttribute(SkillTree.AttributePrefix .. id)
	return if type(value) == "number" and value == value then math.max(0, math.floor(value)) else 0
end

local function cashOf(): number
	local value = localPlayer:GetAttribute(CASH_ATTRIBUTE)
	return if type(value) == "number" then value else 0
end

-- Compétences de l'onglet `category`, dans l'ordre de SkillTree.List.
local function skillsOf(category: string): { Skill }
	local list: { Skill } = {}
	for _, skill in SkillTree.List do
		if skill.Category == category and skill.HiddenHere ~= true and SkillTree.Removed[skill.Id] == nil then
			table.insert(list, skill)
		end
	end
	return list
end

-- État d'une ligne, le prix du niveau suivant et le texte de la ligne fermée.
local function stateOf(skill: Skill): (RowState, number?, string?)
	local level = levelOf(skill.Id)
	if level >= skill.MaxLevel then
		return "Max", nil, nil
	end
	local rebirth = SkillTree.NeedsRebirth(skill, level, SkillTree.RebirthsOf(localPlayer:GetAttribute(SkillTree.RebirthsAttribute)))
	if rebirth ~= nil then
		return "Locked", nil, string.format(TEXT.Rebirth, rebirth)
	end
	local opens = skill.OpensWhen
	if opens and levelOf(opens.Id) < opens.Level then
		local neighbour = SkillTree.ById[opens.Id]
		local name = string.upper(if neighbour then nameOf(neighbour) else opens.Id)
		return "Locked", nil, string.format(TEXT.Opens, name, opens.Level)
	end
	local nextLevel = level + 1
	local price = skill.Prices[nextLevel]
	if nextLevel > skill.Coded or type(price) ~= "number" then
		return "Soon", nil, TEXT.Soon
	end
	if cashOf() >= price then
		return "Buy", price, nil
	end
	return "Need", price, nil
end

-- Une valeur posée dans un texte riche (« < », « > » et « & » échappés).
local function escapeRich(text: string): string
	return (string.gsub(text, "[<>&]", { ["<"] = "&lt;", [">"] = "&gt;", ["&"] = "&amp;" }))
end

local function labelAt(skill: Skill, level: number): string
	if skill.Id == "BoxLuck" and SkillTree.LockpickSkill == true and boardOn() and BOARD_PICK[level] then
		return BOARD_PICK[level]
	end
	return skill.Labels[level] or (if level == 0 then TEXT.None else `level {level}`)
end

local function fillRow(row: Row)
	local skill, frame = row.skill, row.frame
	local level = math.min(levelOf(skill.Id), skill.MaxLevel)
	local state, price, reason = stateOf(skill)
	row.state = state :: any -- :: any : l'ancien solveur lit les états en string
	setText(Find.path(frame, "SkillName"), nameOf(skill))
	setText(Find.path(frame, "LevelLabel"), string.format(TEXT.Level, level, skill.MaxLevel))
	-- UpgradesListSlots : le texte riche du Template de la maquette autour des deux valeurs (nil : texte brut, comme avant).
	local current = screen
	local rich = if current ~= nil and slotsOn() then current.valueRich else nil
	local valueText
	if rich then
		valueText = if level >= skill.MaxLevel
			then escapeRich(labelAt(skill, level))
			else escapeRich(labelAt(skill, level)) .. rich[1] .. escapeRich(labelAt(skill, level + 1)) .. rich[2]
	else
		valueText = if level >= skill.MaxLevel then labelAt(skill, level) else string.format(TEXT.Value, labelAt(skill, level), labelAt(skill, level + 1))
	end
	setText(Find.path(frame, "ValueLabel"), valueText)
	local icon = Find.path(frame, "IconTile.Icon")
	if icon and skill.Icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) and (icon :: any).Image ~= skill.Icon then
		(icon :: any).Image = skill.Icon
	end
	local pips = Find.path(frame, "Pips")
	if pips then
		for index = 1, MAX_PIPS do
			local pip = Find.path(pips, `Pip_{index}`)
			setVisible(pip, index <= skill.MaxLevel)
			if pip then
				setVisible(Find.path(pip, "Fill"), index <= level)
			end
		end
	end
	local buy = Find.path(frame, "BuyButton")
	setVisible(buy, state == "Buy" or state == "Need")
	if buy and price then
		local priceText = if boardOn() then Format.short(price) else Format.money(price) -- L-1001 : sans « $ »
		setText(Find.path(buy, "PriceLabel"), priceText)
		if slotsOn() then
			setText(Find.path(buy, SHADOW_PREFIX .. "PriceLabel"), priceText) -- ombre du prix de l'écran F2R
		end
		setVisible(Find.path(buy, "Shade"), state == "Need" and not neverGrey())
	end
	local maxBadge = Find.path(frame, "MaxBadge")
	setVisible(maxBadge, state == "Max")
	if maxBadge then
		setText(Find.path(maxBadge, "MaxLabel"), TEXT.Max)
	end
	local locked = Find.path(frame, "LockedBadge")
	setVisible(locked, state == "Locked" or state == "Soon")
	if locked and reason then
		setText(Find.path(locked, "LockedLabel"), reason)
	end
end

local function sendBuy(id: string)
	local api = net
	if api == nil then
		reportOnce("net", `[UpgradesList] Net pas encore prêt : {REMOTE}({id}) pas envoyé`)
		return
	end
	local ok, err = pcall(function()
		api.Client[REMOTE]:Fire(id)
	end)
	if not ok then
		reportOnce("fire", `[UpgradesList] {REMOTE} : envoi impossible ({err})`)
	end
end

local function onBuy(row: Row)
	local skill = row.skill
	if slotsOn() then
		-- Un achat ne part que du BuyButton visible d'une ligne de l'écran ouvert (ni ligne détruite, ni bouton caché).
		local current = screen
		local button = Find.path(row.frame, "BuyButton")
		if not isOpen or current == nil or table.find(current.rows, row) == nil or not row.frame.Visible
			or button == nil or not button:IsA("GuiObject") or not (button :: GuiObject).Visible then
			return
		end
	end
	local state = stateOf(skill)
	-- L-801 : argent manquant, la demande part quand même : le serveur refuse et prévient (Notify « Warning », texte rouge et
	-- son d'erreur) ; au plus une par PENDING_TIMEOUT s, comme un achat.
	if state ~= "Buy" and not (state == "Need" and neverGrey()) then
		return -- ligne fermée ou au maximum (et argent manquant, coupé) : le serveur refuserait
	end
	local sentAt = pending[skill.Id]
	if sentAt ~= nil and os.clock() - sentAt < PENDING_TIMEOUT then
		return -- réponse du serveur pas encore arrivée
	end
	pending[skill.Id] = os.clock()
	if SpendFx ~= nil and state == "Buy" then
		local button = Find.path(row.frame, "BuyButton")
		if button ~= nil and button:IsA("GuiObject") then
			SpendFx.Ask(`Skill:{skill.Id}`, button) -- lot D (F-063) : rien sans l'interrupteur
		end
	end
	sendBuy(skill.Id)
end

local function setOutline(object: Instance?, shown: boolean)
	if object and object:IsA("UIStroke") then
		if (object :: UIStroke).Enabled ~= shown then
			(object :: UIStroke).Enabled = shown
		end
	else
		setVisible(object, shown)
	end
end

-- UpgradesListSlots : le code pose lui-même les lignes (List sans layout) ?
local function placed(current: Screen): boolean
	return slotsOn() and not current.laidOut
end

-- Hauteur (Y) de la place `n` de la maquette : celle du Template, plus n − 1 écarts entre lignes.
local function slotY(current: Screen, n: number): UDim
	local base = current.template.Position.Y
	return UDim.new(base.Scale + (n - 1) * current.slotStep.Scale, base.Offset + (n - 1) * current.slotStep.Offset)
end

-- L-801 v4 : BestTag sur la seule ligne la moins chère parmi celles que le joueur peut payer (aucune si rien n'est payable),
-- son contour doré avec elle ; coupé : BestTag et contour restent cachés. ComingSoon quand l'onglet a peu de lignes (L-1001 :
-- plus lié à l'interrupteur de BEST).
local function applyBest(current: Screen)
	local on = bestOn()
	local best: Row? = nil
	if on then
		local bestPrice = math.huge
		for _, row in current.rows do
			local state, price = stateOf(row.skill)
			if state == "Buy" and price ~= nil and price < bestPrice then
				best, bestPrice = row, price
			end
		end
	end
	for _, row in current.rows do
		local isBest = row == best
		setVisible(Find.path(row.frame, "BestTag"), isBest)
		setOutline(Find.path(row.frame, "BestOutline"), isBest)
	end
	local soon = Find.path(current.list, "ComingSoon")
	if soon and soon:IsA("GuiObject") then
		local show = #current.rows < COMING_SOON_BELOW
		if show and (soon :: GuiObject).LayoutOrder <= #current.rows then
			(soon :: GuiObject).LayoutOrder = #current.rows + 1
		end
		if show and placed(current) then
			-- UpgradesListSlots, List sans layout : la place qui suit la dernière ligne (sa colonne gardée).
			local x = (soon :: GuiObject).Position.X
			local position = UDim2.new(x.Scale, x.Offset, slotY(current, #current.rows + 1).Scale, slotY(current, #current.rows + 1).Offset)
			if (soon :: GuiObject).Position ~= position then
				(soon :: GuiObject).Position = position
			end
		end
		setVisible(soon, show)
	end
end

local function clearRows(current: Screen)
	for _, row in current.rows do
		row.frame:Destroy()
	end
	table.clear(current.rows)
	for _, shadow in current.shadows do
		shadow:Destroy()
	end
	table.clear(current.shadows)
end

-- UpgradesListSlots : ombres des lignes d'exemple cachées avec elles (F2R_Shadow_Preview_*).
local function hidePreviewShadows(current: Screen)
	for _, child in current.list:GetChildren() do
		if string.sub(child.Name, 1, #SHADOW_PREFIX + #PREVIEW_PREFIX) == SHADOW_PREFIX .. PREVIEW_PREFIX then
			setVisible(child, false)
		end
	end
end

-- L-1001 : la ligne clonée prend la couleur de la ligne d'exemple de Clément de son onglet (seule la couleur du
-- UIGradient est copiée ; exemple ou gradient absent : la couleur du Template reste).
local function paintRow(current: Screen, frame: GuiObject)
	local path = ROW_SAMPLES[tab]
	if path == nil or not boardOn() then
		return
	end
	local sample = Find.path(current.list, path)
	local source = if sample then sample:FindFirstChild("UIGradient") else nil
	local target = frame:FindFirstChild("UIGradient")
	if source and source:IsA("UIGradient") and target and target:IsA("UIGradient") then
		(target :: UIGradient).Color = (source :: UIGradient).Color
	end
end

-- L-1050 point 7 : le canvas de List contient toutes les lignes posées par le code. Dans un ScrollingFrame, la Scale d'un enfant se lit
-- sur le canvas, et celle de CanvasSize sur le parent de la liste (mesuré dans la place, 25/12) : quand il faut `k` fois le canvas
-- livré, lignes et ombres sont divisées par `k` et gardent leur taille et leur place à l'écran.
local function fitCanvas(current: Screen)
	local list = current.list
	if not list:IsA("ScrollingFrame") or not placed(current) then
		return
	end
	local frame = list :: ScrollingFrame
	local made = current.canvas or { size = frame.CanvasSize, enabled = frame.ScrollingEnabled, direction = frame.ScrollingDirection }
	current.canvas = made
	local top, height = current.template.Position.Y.Scale, current.template.Size.Y.Scale
	local bottom = slotY(current, #current.rows).Scale + height
	local k = if scrollOn() and bottom > 1 then bottom + top else 1 -- agrandi : même marge en bas qu'en haut
	if k <= 1 then
		frame.CanvasSize, frame.ScrollingEnabled, frame.ScrollingDirection = made.size, made.enabled, made.direction
	else
		local objects = table.clone(current.shadows)
		for _, row in current.rows do
			table.insert(objects, row.frame)
		end
		for _, object in objects do
			local position, size = object.Position, object.Size
			object.Position = UDim2.new(position.X.Scale, position.X.Offset, position.Y.Scale / k, position.Y.Offset)
			object.Size = UDim2.new(size.X.Scale, size.X.Offset, size.Y.Scale / k, size.Y.Offset)
		end
		-- Canvas livré nul : Roblox prend la fenêtre, donc la hauteur de la liste.
		local whole = if made.size.Y.Scale > 0 or made.size.Y.Offset > 0 then made.size.Y else frame.Size.Y
		frame.CanvasSize = UDim2.new(made.size.X.Scale, made.size.X.Offset, whole.Scale * k, whole.Offset * k)
		frame.ScrollingDirection = Enum.ScrollingDirection.Y
		frame.ScrollingEnabled = true
	end
	if scrollOn() then
		frame.CanvasPosition = Vector2.zero
	end
end

-- Lignes de l'onglet choisi, clonées du Template.
local function buildRows(current: Screen)
	clearRows(current)
	local slots = placed(current)
	if slotsOn() then
		hidePreviewShadows(current)
	end
	for order, skill in skillsOf(tab) do
		local frame = current.template:Clone()
		frame.Name = `Row_{skill.Id}`
		frame.LayoutOrder = order
		frame.Visible = true
		if slots then
			-- Place de la ligne `order` de la maquette (colonne du Template) ; son ombre au même décalage que celle du Template.
			local base = current.template.Position
			local y = slotY(current, order)
			frame.Position = UDim2.new(base.X.Scale, base.X.Offset, y.Scale, y.Offset)
			local model = current.shadow
			if model then
				local shadow = model:Clone()
				shadow.Name = `{SHADOW_PREFIX}Row_{skill.Id}`
				local sp = model.Position
				shadow.Position = UDim2.new(sp.X.Scale, sp.X.Offset, sp.Y.Scale - base.Y.Scale + y.Scale, sp.Y.Offset - base.Y.Offset + y.Offset)
				shadow.Visible = true
				shadow.Parent = current.list
				table.insert(current.shadows, shadow)
			end
		end
		local row: Row = { skill = skill, frame = frame, state = "Soon" }
		local buy = Find.path(frame, "BuyButton")
		if buy and buy:IsA("GuiButton") then
			Motion.Activated(buy :: GuiButton):Connect(function()
				onBuy(row)
			end)
		end
		paintRow(current, frame)
		fillRow(row)
		frame.Parent = current.list
		table.insert(current.rows, row)
	end
	applyBest(current)
	fitCanvas(current)
end

-- Un onglet a-t-il une ligne qui s'achète avec l'argent du joueur ?
local function tabHasBuy(category: string): boolean
	for _, skill in skillsOf(category) do
		if stateOf(skill) == "Buy" then
			return true
		end
	end
	return false
end

local function refreshTabs(current: Screen)
	for name, button in current.tabs do
		setVisible(Find.path(button, "Selected"), name == tab)
		setVisible(Find.path(button, "TabAlert"), tabHasBuy(name))
	end
	if current.pressed ~= nil then
		PressedState.Set(current.pressed, current.tabs[tab]) -- lot D (F-042) : rien sans l'interrupteur
	end
end

local function paintBalance(current: Screen)
	local box = if matchOn() then Find.path(current.gui, "BalanceBox") else nil
	if box then
		local text = Format.short(math.max(0, cashOf()))
		for _, name in BALANCE_LABELS do
			setText(box:FindFirstChild(name, true), text) -- L-900 point 6
		end
	end
end

local function refresh()
	local current = screen
	if current == nil or current.gui.Parent == nil then
		return
	end
	for _, row in current.rows do
		fillRow(row)
	end
	applyBest(current)
	refreshTabs(current)
	paintBalance(current)
end

------------------------------------------------------------------------------
-- Écran (celui de Clément, sinon le repli gris)
------------------------------------------------------------------------------

local function close()
	if not isOpen then
		return
	end
	isOpen = false
	local current = screen
	if current and current.gui.Parent ~= nil then
		Motion.Close(current.gui)
	end
end

local function unbind(current: Screen)
	for _, connection in current.connections do
		connection:Disconnect()
	end
	table.clear(current.connections)
	clearRows(current)
end

local function selectTab(name: string): boolean
	if not table.find(TABS, name) then
		return false
	end
	tab = name
	local current = screen
	if current and current.gui.Parent ~= nil then
		buildRows(current)
		refreshTabs(current)
	end
	return true
end

-- UpgradesListSlots : ce que la maquette dit des lignes, lu une fois au branchement, sans rien écrire : un layout dans
-- List ? l'écart entre les deux premières lignes d'exemple (Preview_*, triées de haut en bas ; sinon la hauteur du
-- Template) ; l'ombre F2R du Template ; le texte riche de son ValueLabel coupé autour de la valeur suivante.
local function readMockup(current: Screen)
	local list, template = current.list, current.template
	for _, child in list:GetChildren() do
		for _, class in LAYOUTS do
			if child:IsA(class) then
				current.laidOut = true
			end
		end
	end
	local previews: { GuiObject } = {}
	for _, child in list:GetChildren() do
		if string.sub(child.Name, 1, #PREVIEW_PREFIX) == PREVIEW_PREFIX and child:IsA("GuiObject") then
			table.insert(previews, child :: GuiObject)
		end
	end
	table.sort(previews, function(a: GuiObject, b: GuiObject): boolean
		local ay, by = a.Position.Y, b.Position.Y
		return if ay.Scale ~= by.Scale then ay.Scale < by.Scale else ay.Offset < by.Offset
	end)
	if #previews >= 2 then
		local first, second = previews[1].Position.Y, previews[2].Position.Y
		current.slotStep = UDim.new(second.Scale - first.Scale, second.Offset - first.Offset)
	end
	local parent = template.Parent
	local shadow = if parent then parent:FindFirstChild(SHADOW_PREFIX .. template.Name) else nil
	current.shadow = if shadow and shadow:IsA("GuiObject") then shadow :: GuiObject else nil
	local value = Find.path(template, "ValueLabel")
	if value and value:IsA("TextLabel") and (value :: TextLabel).RichText then
		-- « 60s<font …> </font>→<font …> </font><font color="#9aff09">90s</font> » : avant, milieu, valeur suivante, fin.
		local now, middle, nextValue, tail = string.match((value :: TextLabel).Text, "^([^<]*)(<.*>)([^<>]*)(</font>)$")
		if now ~= nil and now ~= "" and nextValue ~= nil and nextValue ~= "" and middle ~= nil and tail ~= nil then
			current.valueRich = { middle, tail }
		end
	end
end

local function bind(gui: ScreenGui, fallback: boolean): Screen?
	local list = Find.path(gui, "List")
	local template = if list then Find.path(list, "Template") else nil
	if list == nil or template == nil or not template:IsA("GuiObject") then
		reportOnce(`template:{gui.Name}`, `[UpgradesList] {gui.Name} : List.Template introuvable, écran pas branché`)
		return nil
	end
	local old = screen
	if old then
		unbind(old)
	end
	local current: Screen = {
		gui = gui,
		list = list,
		template = template :: GuiObject,
		tabs = {},
		rows = {},
		connections = {},
		fallback = fallback,
		pressed = nil,
		laidOut = false,
		slotStep = (template :: GuiObject).Size.Y,
		shadow = nil,
		shadows = {},
		valueRich = nil,
		canvas = nil,
	}
	(template :: GuiObject).Visible = false
	readMockup(current) -- UpgradesListSlots : lecture seule de la maquette (rien n'est écrit ici)
	for _, child in list:GetChildren() do
		if string.sub(child.Name, 1, #PREVIEW_PREFIX) == PREVIEW_PREFIX then
			setVisible(child, false) -- lignes d'exemple de la maquette
		end
	end
	for _, name in TABS do
		local button = Find.path(gui, `Tabs.{name}Tab`)
		if button and button:IsA("GuiObject") then
			current.tabs[name] = button :: GuiObject
			if button:IsA("GuiButton") then
				table.insert(
					current.connections,
					Motion.Activated(button :: GuiButton):Connect(function()
						-- Audit copie conforme 15/12 (Motion.ProtoFidelity) : les lignes sortent, l'onglet change, les
						-- nouvelles entrent (Motion.Swap, ui_feel_proto) ; coupé, ou onglet déjà montré : comme avant.
						if tab ~= name and Motion.ProtoFidelity() then
							Motion.Swap(current.gui, function()
								selectTab(name)
							end)
						else
							selectTab(name)
						end
					end)
				)
			end
		end
	end
	if PressedState ~= nil then
		local list: { GuiObject } = {}
		for _, name in TABS do
			local button: GuiObject? = current.tabs[name]
			if button then
				table.insert(list, button)
			end
		end
		current.pressed = PressedState.Group(list, "Label") -- lot D (F-042) : états de pose lus ici
	end
	local closeButton = Find.path(gui, "CloseButton")
	if closeButton and closeButton:IsA("GuiButton") then
		table.insert(current.connections, Motion.Activated(closeButton :: GuiButton):Connect(close))
	end
	gui.Enabled = false
	Motion.SetCloser(gui, close) -- un autre écran du groupe ScreenGroup s'ouvre
	screen = current
	isOpen = false
	return current
end

local function make(className: string, props: { [string]: any }, parent: Instance?): any
	local object = Instance.new(className)
	for key, value in props do
		(object :: any)[key] = value
	end
	if parent then
		object.Parent = parent
	end
	return object
end

local GREY = Color3.fromRGB(70, 70, 70)
local DARK = Color3.fromRGB(40, 40, 40)
local LIGHT = Color3.fromRGB(150, 150, 150)
local WHITE = Color3.new(1, 1, 1)

local function label(name: string, parent: Instance, position: UDim2, size: UDim2, text: string?): TextLabel
	return make("TextLabel", {
		Name = name,
		Position = position,
		Size = size,
		BackgroundTransparency = 1,
		Text = text or "",
		TextScaled = true,
		TextColor3 = WHITE,
		Font = Enum.Font.GothamBold,
	}, parent)
end

-- Repli gris (version grise, aucune couleur ni image de Clément), mêmes noms que le contrat.
local function buildFallback(playerGui: Instance): ScreenGui
	local gui = make("ScreenGui", { Name = FALLBACK, ResetOnSpawn = false, Enabled = false }, nil)
	local tabs = make("Frame", {
		Name = "Tabs",
		Position = UDim2.fromScale(0.08, 0.2),
		Size = UDim2.fromScale(0.14, 0.45),
		BackgroundTransparency = 1,
	}, gui)
	make("UIListLayout", { Padding = UDim.new(0.04, 0), SortOrder = Enum.SortOrder.LayoutOrder }, tabs)
	for order, name in TABS do
		local button = make("TextButton", {
			Name = `{name}Tab`,
			LayoutOrder = order,
			Size = UDim2.fromScale(1, 0.28),
			BackgroundColor3 = GREY,
			Text = TEXT.Tabs[name] or string.upper(name),
			TextScaled = true,
			TextColor3 = WHITE,
			Font = Enum.Font.GothamBold,
		}, tabs)
		make("Frame", { Name = "Selected", Position = UDim2.fromScale(0, 0.9), Size = UDim2.fromScale(1, 0.1), BackgroundColor3 = WHITE, Visible = false }, button)
		label("TabAlert", button, UDim2.fromScale(0.85, 0), UDim2.fromScale(0.15, 0.5), "!").Visible = false
	end
	local window = make("Frame", {
		Name = "Window",
		Position = UDim2.fromScale(0.24, 0.12),
		Size = UDim2.fromScale(0.6, 0.76),
		BackgroundColor3 = DARK,
	}, gui)
	local header = make("Frame", { Name = "Header", Size = UDim2.fromScale(1, 0.12), BackgroundColor3 = GREY }, window)
	label("Title", header, UDim2.fromScale(0.05, 0.1), UDim2.fromScale(0.7, 0.8), TEXT.Title)
	make("TextButton", {
		Name = "CloseButton",
		Position = UDim2.fromScale(0.9, 0.01),
		Size = UDim2.fromScale(0.09, 0.1),
		BackgroundColor3 = LIGHT,
		Text = "X",
		TextScaled = true,
		Font = Enum.Font.GothamBold,
	}, window)
	local list = make("ScrollingFrame", {
		Name = "List",
		Position = UDim2.fromScale(0.02, 0.14),
		Size = UDim2.fromScale(0.96, 0.84),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
	}, window)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	local row = make("Frame", { Name = "Template", Size = UDim2.new(1, -8, 0, 64), BackgroundColor3 = GREY, Visible = false }, list)
	local iconTile = make("Frame", { Name = "IconTile", Position = UDim2.fromScale(0.01, 0.1), Size = UDim2.fromScale(0.08, 0.8), BackgroundColor3 = DARK }, row)
	make("ImageLabel", { Name = "Icon", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, iconTile)
	label("SkillName", row, UDim2.fromScale(0.11, 0.05), UDim2.fromScale(0.3, 0.45))
	label("LevelLabel", row, UDim2.fromScale(0.11, 0.55), UDim2.fromScale(0.12, 0.4))
	label("ValueLabel", row, UDim2.fromScale(0.42, 0.2), UDim2.fromScale(0.3, 0.6))
	local pips = make("Frame", { Name = "Pips", Position = UDim2.fromScale(0.25, 0.6), Size = UDim2.fromScale(0.15, 0.3), BackgroundTransparency = 1 }, row)
	for index = 1, MAX_PIPS do
		local pip = make("Frame", {
			Name = `Pip_{index}`,
			Position = UDim2.fromScale((index - 1) * 0.2, 0),
			Size = UDim2.fromScale(0.16, 1),
			BackgroundColor3 = DARK,
		}, pips)
		make("Frame", { Name = "Fill", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, Visible = false }, pip)
	end
	local buy = make("TextButton", {
		Name = "BuyButton",
		Position = UDim2.fromScale(0.75, 0.12),
		Size = UDim2.fromScale(0.23, 0.76), -- 64 px de haut : au moins 44 px sur téléphone
		BackgroundColor3 = LIGHT,
		Text = "",
	}, row)
	local bestTag = make("Frame", { Name = "BestTag", Position = UDim2.fromScale(0.62, 0), Size = UDim2.fromScale(0.1, 0.3), BackgroundColor3 = LIGHT, Visible = false }, row)
	label("BestLabel", bestTag, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), "BEST")
	label("PriceLabel", buy, UDim2.fromScale(0.05, 0.1), UDim2.fromScale(0.9, 0.8))
	make("Frame", { Name = "Shade", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5, Visible = false }, buy)
	local maxBadge = make("Frame", { Name = "MaxBadge", Position = UDim2.fromScale(0.75, 0.12), Size = UDim2.fromScale(0.23, 0.76), BackgroundColor3 = DARK, Visible = false }, row)
	label("MaxLabel", maxBadge, UDim2.fromScale(0.05, 0.1), UDim2.fromScale(0.9, 0.8), TEXT.Max)
	local lockedBadge = make("Frame", { Name = "LockedBadge", Position = UDim2.fromScale(0.75, 0.12), Size = UDim2.fromScale(0.23, 0.76), BackgroundColor3 = DARK, Visible = false }, row)
	label("LockedLabel", lockedBadge, UDim2.fromScale(0.05, 0.1), UDim2.fromScale(0.9, 0.8))
	local soon = make("Frame", { Name = "ComingSoon", Size = UDim2.new(1, -8, 0, 48), BackgroundColor3 = DARK, LayoutOrder = 100, Visible = false }, list)
	label("ComingSoonLabel", soon, UDim2.fromScale(0.05, 0.1), UDim2.fromScale(0.9, 0.8), "MORE UPGRADES COMING SOON")
	gui.Parent = playerGui
	return gui
end

-- L'écran de Clément s'il est dans PlayerGui, sinon le repli (construit au premier besoin).
local function currentScreen(): Screen?
	local current = screen
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return current
	end
	local clement = playerGui:FindFirstChild(SCREEN)
	if clement and clement:IsA("ScreenGui") then
		if current and current.gui == clement then
			return current
		end
		local bound = bind(clement :: ScreenGui, false)
		if bound then
			-- F-048 (Features.FallbackSignal) : l'écran de Clément arrivé après le repli le remplace ; le repli fermé est
			-- détruit (ses connexions avec lui). Ouvert, il reste jusqu'à sa fermeture. Coupé : le repli reste, comme avant.
			local old = if FallbackSignal.On() then playerGui:FindFirstChild(FALLBACK) else nil
			if old and old:IsA("ScreenGui") and not old.Enabled then
				old:Destroy()
				FallbackSignal.Withdraw("UpgradesList", `PlayerGui.{SCREEN}`)
			end
			return bound
		end
		-- Écran de Clément sans List.Template : le repli, plus bas.
		current = screen
	end
	if current and current.gui.Parent ~= nil then
		return current
	end
	local fallback = playerGui:FindFirstChild(FALLBACK)
	if fallback == nil or not fallback:IsA("ScreenGui") then
		reportOnce("fallback", `[UpgradesList] {SCREEN} absent de PlayerGui : repli gris du code`)
		FallbackSignal.Report(
			"UpgradesList",
			if clement then "écran incomplet : List.Template manquant (ou pas un ScreenGui)" else "écran absent",
			`PlayerGui.{SCREEN}`
		)
		fallback = buildFallback(playerGui)
	end
	return bind(fallback :: ScreenGui, true)
end

local function open()
	if not enabled() then
		return
	end
	local current = currentScreen()
	if current == nil then
		return
	end
	isOpen = true
	buildRows(current)
	refreshTabs(current)
	paintBalance(current) -- L-900 point 6 ; coupé : rien
	Motion.Open(current.gui)
end

local function toggle()
	if isOpen then
		close()
	else
		-- L-935 point 28 (Features.AlertBadgeOpens, Motion.AlertTab) : par le bouton du HUD, l'onglet qui a un achat possible
		-- (pastille TabAlert : l'actuel s'il en a un, sinon Defense, Attack puis Money) ; coupé : le dernier onglet, comme avant.
		tab = Motion.AlertTab(tab, TABS, tabHasBuy)
		open()
	end
end

local function bindHud(gui: Instance)
	if hudBound[gui] then
		return
	end
	hudBound[gui] = true
	for _, found in Find.all(gui, HUD_BUTTON) do
		if found:IsA("GuiButton") then
			Motion.Activated(found :: GuiButton):Connect(toggle)
		end
	end
end

------------------------------------------------------------------------------
-- API
------------------------------------------------------------------------------

function UpgradesListController.Open()
	if not isOpen then
		open()
	end
end

function UpgradesListController.Close()
	close()
end

function UpgradesListController.Toggle()
	toggle()
end

function UpgradesListController.SelectTab(name: string): boolean
	return selectTab(name)
end

function UpgradesListController.GetState(): { Enabled: boolean, Open: boolean, Tab: string, Rows: { [string]: string }, Fallback: boolean }
	local rows: { [string]: string } = {}
	local current = screen
	if current then
		for _, row in current.rows do
			rows[row.skill.Id] = row.state
		end
	end
	return { Enabled = enabled(), Open = isOpen, Tab = tab, Rows = rows, Fallback = current ~= nil and current.fallback }
end

function UpgradesListController.Start()
	if not enabled() then
		return -- coupé : l'arbre, comme avant
	end
	for _, skill in SkillTree.List do
		if skill.Category ~= nil then
			localPlayer:GetAttributeChangedSignal(SkillTree.AttributePrefix .. skill.Id):Connect(function()
				if pending[skill.Id] ~= nil and SpendFx ~= nil then
					SpendFx.Confirm(`Skill:{skill.Id}`) -- lot D (F-063) : niveau acheté, gerbe d'achat
				end
				pending[skill.Id] = nil
				refresh()
			end)
		end
	end
	localPlayer:GetAttributeChangedSignal(CASH_ATTRIBUTE):Connect(refresh)
	localPlayer:GetAttributeChangedSignal(SkillTree.RebirthsAttribute):Connect(refresh)

	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if child.Name == HUD and child:IsA("ScreenGui") then
			bindHud(child)
		end
	end)
	local hud = playerGui:FindFirstChild(HUD)
	if hud and hud:IsA("ScreenGui") then
		bindHud(hud)
	end

	-- Peut attendre que le serveur ait créé les remotes : en dernier.
	local ok, result = pcall(function(): any
		return require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	end)
	if ok then
		net = result
	else
		reportOnce("net", `[UpgradesList] Net introuvable : les achats ne partent pas ({result})`)
	end
end

return UpgradesListController

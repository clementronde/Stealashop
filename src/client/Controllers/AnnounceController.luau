--!strict
-- AnnounceController (client ; vague 73, a254, L-240 point 3) : les annonces à tout le serveur (remote Announce,
-- envoyé par Shared/Announce) dans l'écran UI_Announce de Clément (facultatif au contrat : Banner, Icon, Message en
-- RichText, Detail). Une annonce à la fois : écran allumé (Banner entre par son Appear de Clément, UiMotionController),
-- Config/Announce.Hold s, puis Motion.Close, puis Gap s avant la suivante. En attente : Config/Announce.MaxQueue au
-- plus (la plus ancienne part). Rien n'est envoyé au serveur.
-- Cantin 17/12 (Features.TopAnnounceQueue / …Dev) : allumé, chaque annonce passe par la file du haut (Controllers/UI/TopSlot),
-- partagée avec le ruban des boosts et les annonces des admins : une seule à la fois, dans l'ordre d'arrivée, la suivante
-- après la fin de la sortie de Clément (Motion.Close attendue, au plus CLOSE_LIMIT s) et le Gap ; rien n'est jeté avant
-- Config/Announce.TopQueueMax (MaxQueue ne joue plus). Coupé : comme avant.
--
-- L-1008 point 4 (b) (Features.BigAnnounceRarity / …Dev ; seulement avec la carte de Clément du 22/12, qui a
-- BigAnnounce.RarityBack) : Message = « <joueur> GOT », et RarityBack prend la couleur de la rareté de l'objet
-- (Config/Rarities ; Secret : l'arc-en-ciel défile), seule sa teinte change, rendue après l'annonce.
-- L-1042 point 9 (Features.TopBannerOrder) : sur cette carte, « ALEX GOT » et le nom de l'objet en capitales.
--
-- L-1013 (Features.BoxAnnounceCard / …Dev ; Clément 23/12) : une annonce de colis Légendaire, Mythique ou Secret
-- (Announce.boxes, Announce.dawnBox) montre UI_Announce.BoxCard à la place de Banner, le temps de cette annonce : même
-- file, même durée, même entrée et même sortie (l'Appear de Banner, le texte qui défile à l'aube). Rareté et zone : celles
-- que le serveur a envoyées. Divin, élément ou image absent : Banner.
--
-- Touché : Enabled de l'écran, Text de Message et de Detail, Image d'Icon (première icône livrée parmi celles de
-- l'annonce, sinon l'image de Clément). Message sans RichText chez Clément : le texte sans balises.
-- Écran absent (ou sans Banner.Message) : le texte sans balises part dans NotifyController.Show (catégorie
-- Config/Announce.NotifyKind), tout de suite.
--
-- API (client) :
--   AnnounceController.GetState() -> { Shown: string?, Queue: number, Fallbacks: number }   (bancs, tests en Play)
--   AnnounceController.GetLastHold() -> number?   a457 : durée de la dernière annonce montée à l'écran (bancs)
--   AnnounceController.GetLastExit() -> string?   a457 (L-379) : "Scroll" (sortie qui défile) ou "Close" (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Settings = require(Shared:WaitForChild("Config"):WaitForChild("Announce"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Icons = require(Shared:WaitForChild("Contract"):WaitForChild("Icons"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()

-- a543 (L-495) : objet d'une annonce venue d'un autre serveur (remote BigAnnounce), montré dans BigAnnounce.
type Big = { ItemId: string, Who: string, Name: string, Income: number, Weight: number }
type Entry = { Message: string, Detail: string, Icon: string, Plain: string, Hold: number?, Scroll: boolean?, Big: Big? } -- a457 : Hold et Scroll de cette annonce

local AnnounceController = {}

local queue: { Entry } = {}
local shown: string? = nil
local running = false
local fallbacks = 0
local lastHold: number? = nil -- a457 : durée de la dernière annonce montrée
local lastExit: string? = nil -- a457 (L-379) : "Scroll" ou "Close", sortie de la dernière annonce montrée
local pendingScroll: any = nil -- a457 : Message à remettre en place (ScrollState) avant la prochaine annonce
local defaultImages: { [Instance]: string } = {} -- image de Clément de chaque Icon vu

-- Module frère chargé seulement s'il est là (bancs réduits).
local function sibling(name: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok: boolean, result: any = pcall(require, module)
	return if ok then result else nil
end

local function screen(): ScreenGui?
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if playerGui then playerGui:FindFirstChild(Settings.Screen) else nil
	return if gui and gui:IsA("ScreenGui") then gui else nil
end

-- Texture du premier Decal livré parmi `names` (« A|B »), nil sinon.
local function iconTexture(names: string): string?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	for name in string.gmatch(names, "[^|]+") do
		local prefix = Icons.Prefix
		if string.sub(name, 1, #prefix) == prefix then
			local texture = Icons.get(string.sub(name, #prefix + 1))
			if texture then
				return texture
			end
		elseif assets then
			for _, descendant in assets:GetDescendants() do
				if descendant.Name == name and descendant:IsA("Decal") and descendant.Texture ~= "" then
					return descendant.Texture
				end
			end
		end
	end
	return nil
end

local function fallback(entry: Entry)
	fallbacks += 1
	local notify: any = sibling("NotifyController")
	local show: any = if notify then notify.Show else nil
	if show ~= nil then
		(show :: any)(entry.Plain, Settings.NotifyKind)
	end
end

-- Remplit l'écran ; faux s'il manque (repli).
local function fill(gui: ScreenGui, entry: Entry): boolean
	local message = Find.path(gui, "Banner.Message")
	if Find.path(gui, "Banner") == nil or message == nil or not message:IsA("TextLabel") then
		return false
	end
	message.Text = if message.RichText then entry.Message else entry.Plain
	local detail = Find.path(gui, "Banner.Detail")
	if detail and detail:IsA("TextLabel") then
		detail.Text = entry.Detail
	end
	local icon = Find.path(gui, "Banner.Icon")
	if icon and icon:IsA("ImageLabel") then
		if defaultImages[icon] == nil then
			defaultImages[icon] = icon.Image
		end
		icon.Image = (if entry.Icon ~= "" then iconTexture(entry.Icon) else nil) or defaultImages[icon]
	end
	return true
end

-- a543 (L-495) : UI_Announce.BigAnnounce de Clément (copie de UI_Escape.Card) : Message, Detail, ItemName, Rarity,
-- Income, Weight, ItemIcon, et l'objet en 3D dans Preview (Escape/SecuredCard, info.Card). Rend le cadre montré, nil si
-- BigAnnounce manque (Banner sert).
local function text(parent: Instance, name: string, value: string): TextLabel?
	local found = Find.path(parent, name)
	if found and found:IsA("TextLabel") then
		found.Text = value
		return found
	end
	return nil
end

-- Features.<name> (partout) ou Features.<name>Dev dans le jeu DEV.
local function featureOn(name: string): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:WaitForChild("Config")
		local features = require(config:FindFirstChild("Features") :: ModuleScript) :: any
		if features[name] == true then
			return true
		end
		if features[name .. "Dev"] ~= true then
			return false
		end
		return (require(config:FindFirstChild("ProductIds") :: ModuleScript) :: any).IsDev == true
	end)
	return ok and on == true
end

-- L-1008 point 4 (b)
local function bigRarityOn(): boolean
	return featureOn("BigAnnounceRarity")
end

-- « Bob got a » (Config/SecuredCard.Cross.BigMessage, écrit par le serveur) devient « Bob GOT » ; autre forme : telle quelle.
local function gotText(who: string): string
	local name = string.match(who, "^(.+) got an?$")
	return if name then `{name} GOT` else who
end

-- Teinte le fond de la carte à la couleur de la rareté ; renvoie ce qui remet la couleur de Clément.
local function tintBack(back: ImageLabel, rarity: any): () -> ()
	local original = back.ImageColor3
	local connection: RBXScriptConnection? = nil
	local colors: { Color3 }? = rarity.RainbowColors
	if colors and #colors > 0 then -- Secret : la suite défile, comme les rayons de la carte (Config/SecuredCard)
		local ok, settings = pcall(function(): any
			return require(Shared:WaitForChild("Config"):FindFirstChild("SecuredCard") :: ModuleScript) :: any
		end)
		local period = if ok and type(settings.RainbowPeriod) == "number" then math.max(settings.RainbowPeriod, 0.1) else 3
		local elapsed = 0
		back.ImageColor3 = colors[1]
		connection = game:GetService("RunService").Heartbeat:Connect(function(dt: number)
			elapsed += dt
			local position = (elapsed / period % 1) * #colors
			local index = math.floor(position)
			back.ImageColor3 = colors[index + 1]:Lerp(colors[(index + 1) % #colors + 1], position - index)
		end)
	else
		back.ImageColor3 = rarity.Color
	end
	return function()
		if connection then
			connection:Disconnect()
		end
		back.ImageColor3 = original
	end
end

local function fillBig(gui: ScreenGui, entry: Entry): (GuiObject?, (() -> ())?)
	local big = entry.Big
	local found = Find.path(gui, "BigAnnounce")
	if big == nil or found == nil or not found:IsA("GuiObject") then
		return nil, nil
	end
	local card = found :: GuiObject
	local config = Shared:WaitForChild("Config")
	local Items = require(config:WaitForChild("Items")) :: any
	local Rarities = require(config:WaitForChild("Rarities")) :: any
	local Format = require(Shared:WaitForChild("Format")) :: any
	local def = Items.ById[big.ItemId]
	local rarity = if def then Rarities.ById[def.Rarity] else nil
	local back = Find.path(card, "RarityBack") -- absent de l'ancienne carte : comme avant
	local styled = back ~= nil and back:IsA("ImageLabel") and bigRarityOn()
	local who = if styled then gotText(big.Who) else big.Who
	local itemName = if big.Name ~= "" then big.Name elseif def then def.DisplayName else ""
	if styled and featureOn("TopBannerOrder") then -- L-1042
		who, itemName = string.upper(who), string.upper(itemName)
	end
	text(card, "Message", who)
	text(card, "Detail", entry.Detail)
	text(card, "ItemName", itemName)
	text(card, "Income", `+{Format.money(big.Income)}/s`)
	local weightText = ""
	local weightModule = Shared:FindFirstChild("ItemWeight")
	if big.Weight > 0 and weightModule and weightModule:IsA("ModuleScript") then
		local ok, formatted = pcall(function(): any
			return (require(weightModule) :: any).Format(big.Weight)
		end)
		weightText = if ok and type(formatted) == "string" then formatted else ""
	end
	text(card, "Weight", weightText)
	local rarityLabel = text(card, "Rarity", if rarity then rarity.DisplayNameUpper else "")
	local ui = script.Parent:FindFirstChild("UI")
	local fx = if ui then ui:FindFirstChild("RarityFx") else nil
	if fx and fx:IsA("ModuleScript") and def then
		pcall(function()
			local apply = (require(fx) :: any).Apply
			local name = Find.path(card, "ItemName")
			if name and name:IsA("TextLabel") then
				apply(name, def.Rarity)
			end
			if rarityLabel then
				apply(rarityLabel, def.Rarity)
			end
		end)
	end
	local icon = Find.path(card, "ItemIcon")
	if icon and icon:IsA("ImageLabel") and entry.Icon ~= "" then
		local texture = iconTexture(entry.Icon)
		if texture then
			icon.Image = texture
		end
	end
	local escape = script.Parent:FindFirstChild("Escape")
	local module = if escape then escape:FindFirstChild("SecuredCard") else nil
	if module and module:IsA("ModuleScript") then
		pcall(function()
			(require(module) :: any).Play(gui, { ItemId = big.ItemId, Income = big.Income, Card = card })
		end)
	end
	return card, if styled and rarity then tintBack(back :: ImageLabel, rarity) else nil
end

-- L-1013 : raretés qui ont une carte ; valeur = Detail en doré (sinon blanc). Divin : Banner.
local CARD_GOLD: { [string]: boolean } = { Legendary = false, Mythic = true, Secret = true }

-- Zone écrite par le serveur dans `text`, construit sur `template` (Config/Announce) ; nil si `text` n'en vient pas.
local function zoneIn(template: any, text: string): string?
	if type(template) ~= "string" then
		return nil
	end
	local pattern = string.gsub(template, "%p", "%%%0")
	pattern = string.gsub(pattern, "%%{(%a+)%%}", function(key: string): string
		return if key == "zone" then "(%d+)" else ".-"
	end)
	local zone = string.match(text, `^{pattern}$`)
	return zone
end

-- Annonce de colis à montrer dans BoxCard : sa rareté et sa zone ; nil : une autre annonce, ou une rareté sans carte.
local function boxOf(entry: Entry): (string?, string?)
	local prefix = Settings.BoxIconPrefix
	local rarity = string.sub(entry.Icon, #prefix + 1)
	if string.sub(entry.Icon, 1, #prefix) ~= prefix or CARD_GOLD[rarity] == nil then
		return nil, nil
	end
	local zone = zoneIn((Settings :: any).DawnBoxText, entry.Plain) or zoneIn(Settings.NightDetail, entry.Detail) or zoneIn(Settings.DayDetail, entry.Detail)
	return if zone then rarity else nil, zone
end

-- Decal `name` de Clément (Assets/Icons, sous-dossiers compris).
local function cardImage(name: string): string?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local icons = if assets then assets:FindFirstChild("Icons") else nil
	local decal = if icons then icons:FindFirstChild(name, true) else nil
	return if decal and decal:IsA("Decal") and decal.Texture ~= "" then decal.Texture else nil
end

-- L-1013 : remplit UI_Announce.BoxCard et rend le cadre ; nil (rien d'écrit) si ce n'est pas une annonce de colis à carte,
-- interrupteur coupé, ou élément ou image absent : Banner sert.
local function fillBox(gui: ScreenGui, entry: Entry): GuiObject?
	local rarity, zone = boxOf(entry)
	if rarity == nil or zone == nil or not featureOn("BoxAnnounceCard") then
		return nil
	end
	local card = Find.path(gui, "BoxCard")
	if card == nil or not card:IsA("GuiObject") then
		return nil
	end
	local message = Find.path(card, "Message")
	local detail = Find.path(card, "Detail")
	local gold = Find.path(card, "Detail.Gold")
	local back = Find.path(card, "Fond")
	local icon = Find.path(card, "Icon")
	local backImage = cardImage(`ANNONCEFOND_{rarity}`)
	local iconImage = cardImage(`ANNONCE_Z{zone}_{rarity}`) or cardImage(`ANNONCE_{rarity}`)
	local Rarities = require(Shared:WaitForChild("Config"):WaitForChild("Rarities")) :: any
	local def = Rarities.ById[rarity]
	if
		def == nil
		or backImage == nil
		or iconImage == nil
		or not (message and message:IsA("TextLabel"))
		or not (detail and detail:IsA("TextLabel"))
		or not (gold and gold:IsA("UIGradient"))
		or not (back and back:IsA("ImageLabel"))
		or not (icon and icon:IsA("ImageLabel"))
	then
		return nil
	end
	message.Text = `{def.DisplayNameUpper} BOX`
	detail.Text = `ZONE {zone}`
	gold.Enabled = CARD_GOLD[rarity]
	back.Image = backImage
	icon.Image = iconImage
	return card :: GuiObject
end

local function stopBig()
	local escape = script.Parent:FindFirstChild("Escape")
	local module = if escape then escape:FindFirstChild("SecuredCard") else nil
	if module and module:IsA("ModuleScript") then
		pcall(function()
			(require(module) :: any).Stop()
		end)
	end
end

local function motion(): any
	local folder = script.Parent:FindFirstChild("UI")
	local module = if folder then folder:FindFirstChild("Motion") else nil
	if module and module:IsA("ModuleScript") then
		local ok: boolean, result: any = pcall(require, module)
		return if ok then result else nil
	end
	return nil
end

-- Motion.Open et Motion.Close (Banner entre et sort par son Appear) ; sans Motion : Enabled d'un coup.
local function setShown(gui: ScreenGui, on: boolean)
	local api = motion()
	local fn = if api then (if on then api.Open else api.Close) else nil
	if type(fn) == "function" then
		fn(gui)
	else
		gui.Enabled = on
	end
end

-- a457 (L-379, Clément 25/11 : « partir au bout de 5 secondes en défilement comme du texte par message ») : Message
-- monte de Config/Announce.ScrollShift hauteurs et s'efface en ScrollTime s ; rendu à sa place et à sa transparence
-- par restoreScroll une fois l'écran fermé. Le bandeau (Banner) ne bouge jamais.
-- L-1013 : la même sortie pour le texte de BoxCard (Message et Detail, `wait` faux pour le premier) ; `path` donné, le
-- contour du texte (UIStroke) s'efface aussi : il ne suit pas TextTransparency.
type ScrollState = { Label: TextLabel, Position: UDim2, Text: number, Stroke: number, Outline: UIStroke?, OutlineStart: number }
local function scrollOut(gui: ScreenGui, path: string?, wait: boolean?): ScrollState?
	local message = Find.path(gui, path or "Banner.Message")
	if message == nil or not message:IsA("TextLabel") then
		return nil
	end
	local label = message :: TextLabel
	local settings: any = Settings
	local time = if type(settings.ScrollTime) == "number" then math.max(settings.ScrollTime, 0) else 0
	local shift = if type(settings.ScrollShift) == "number" then settings.ScrollShift else -1
	local outline = if path ~= nil then label:FindFirstChildOfClass("UIStroke") else nil
	local state: ScrollState = {
		Label = label,
		Position = label.Position,
		Text = label.TextTransparency,
		Stroke = label.TextStrokeTransparency,
		Outline = outline,
		OutlineStart = if outline then outline.Transparency else 0,
	}
	local target = state.Position + UDim2.fromScale(0, shift * label.Size.Y.Scale) + UDim2.fromOffset(0, shift * label.Size.Y.Offset)
	local ok = pcall(function()
		TweenService:Create(label, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = target,
			TextTransparency = 1,
			TextStrokeTransparency = 1,
		}):Play()
		if outline then
			TweenService:Create(outline, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
		end
	end)
	if not ok then
		label.Position, label.TextTransparency, label.TextStrokeTransparency = target, 1, 1
	end
	if wait ~= false then
		task.wait(time)
	end
	return state
end

local function restoreScroll(state: ScrollState?)
	if state then
		state.Label.Position = state.Position
		state.Label.TextTransparency = state.Text
		state.Label.TextStrokeTransparency = state.Stroke
		if state.Outline then
			state.Outline.Transparency = state.OutlineStart
		end
	end
end

-- Cantin 17/12 (Features.TopAnnounceQueue / …Dev ; Controllers/UI/TopSlot) : l'emplacement du haut, partagé avec le ruban des
-- boosts et les annonces des admins ; nil coupé ou module absent (comme avant).
local function topSlot(): any
	local parent = script.Parent -- absent d'un faux arbre de banc : coupé
	local folder = if parent then parent:FindFirstChild("UI") else nil
	local module = if folder then folder:FindFirstChild("TopSlot") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok: boolean, result: any = pcall(require, module)
	return if ok and type(result) == "table" and result.On() == true then result else nil
end

-- Cantin 26/12 (Features.RobberyAlertFirst) : l'annonce laisse la place dès que l'alerte de vol arrive (TopSlot.Rest).
local function stay(seconds: number)
	local slot: any = topSlot()
	local rest: ((seconds: number) -> ())? = if slot then slot.Rest else nil
	if rest then
		rest(seconds)
	else
		task.wait(seconds)
	end
end

local CLOSE_LIMIT = 2 -- V0 : s au plus d'attente de la sortie de Clément (Motion.Close) avant la suivante, file du haut
local CLOSE_POLL = 0.05

-- File du haut : l'écran sort par Motion.Close et on attend la fin de cette sortie (au plus CLOSE_LIMIT s) ; sinon comme
-- setShown(gui, false).
local function closeAndWait(gui: ScreenGui)
	local api = motion()
	local fn = if api then api.Close else nil
	if type(fn) ~= "function" then
		gui.Enabled = false
		return
	end
	local done = false
	fn(gui, function()
		done = true
	end)
	local waited = 0
	while not done and waited < CLOSE_LIMIT do
		task.wait(CLOSE_POLL)
		waited += CLOSE_POLL
	end
end

-- Une annonce, de son entrée à la fin de son Gap. top : file du haut (la sortie est attendue).
local function showOne(entry: Entry, top: boolean)
	local function close(gui: ScreenGui)
		if top then
			closeAndWait(gui)
		else
			setShown(gui, false)
		end
	end
	restoreScroll(pendingScroll) -- a457 (L-379) : Message remis à sa place avant d'être rempli
	pendingScroll = nil
	local gui = screen()
	local bigCard: GuiObject? = nil
	local restoreBack: (() -> ())? = nil
	local boxCard: GuiObject? = nil
	if gui then
		bigCard, restoreBack = fillBig(gui, entry)
		boxCard = if bigCard == nil then fillBox(gui, entry) else nil
	end
	if gui and boxCard then
		-- L-1013 : BoxCard à la place de Banner, le temps de cette annonce ; tout est remis ensuite.
		local banner = Find.path(gui, "Banner")
		local bannerObject = if banner and banner:IsA("GuiObject") then banner :: GuiObject else nil
		local bannerShown = bannerObject ~= nil and bannerObject.Visible
		local appear = boxCard:GetAttribute("Appear")
		local place = boxCard.Position
		if bannerObject then
			-- Cantin 24/12 : la carte était posée au milieu de l'écran (42 % de la hauteur) ; « elles devraient être en haut » : la
			-- place de Banner, rangée des événements comprise (EventTop/Under). Mêmes AnchorPoint dans l'écran de Clément.
			if featureOn("TopNoOverlap") and boxCard.AnchorPoint == bannerObject.AnchorPoint then
				boxCard.Position = bannerObject.Position
			end
			bannerObject.Visible = false
			boxCard:SetAttribute("Appear", bannerObject:GetAttribute("Appear")) -- même entrée et même sortie
		end
		boxCard.Visible = true
		shown = entry.Plain
		local hold = math.max(entry.Hold or Settings.Hold, 0)
		lastHold = hold
		setShown(gui, true)
		stay(hold)
		local scrolled: { ScrollState? } = {}
		if entry.Scroll == true and gui.Parent ~= nil then
			scrolled = { scrollOut(gui, "BoxCard.Detail", false), scrollOut(gui, "BoxCard.Message") }
		end
		lastExit = if #scrolled > 0 then "Scroll" else "Close"
		shown = nil
		if gui.Parent ~= nil then
			close(gui)
		end
		task.wait(math.max(Settings.Gap, 0))
		boxCard.Visible = false
		boxCard:SetAttribute("Appear", appear)
		boxCard.Position = place
		for _, state in scrolled do
			restoreScroll(state)
		end
		if bannerObject then
			bannerObject.Visible = bannerShown
		end
	elseif gui and bigCard then
		-- a543 (L-495) : BigAnnounce à la place de Banner, le temps de cette annonce ; tout est remis ensuite.
		local banner = Find.path(gui, "Banner")
		local bannerShown = if banner and banner:IsA("GuiObject") then banner.Visible else nil
		if banner and banner:IsA("GuiObject") then
			banner.Visible = false
		end
		bigCard.Visible = true
		shown = entry.Plain
		local hold = math.max(entry.Hold or Settings.Hold, 0)
		lastHold = hold
		lastExit = "Close"
		setShown(gui, true)
		stay(hold)
		shown = nil
		if gui.Parent ~= nil then
			close(gui)
		end
		task.wait(math.max(Settings.Gap, 0))
		stopBig()
		bigCard.Visible = false
		if restoreBack then
			restoreBack()
		end
		if banner and banner:IsA("GuiObject") and bannerShown ~= nil then
			banner.Visible = bannerShown
		end
	elseif gui == nil or not fill(gui, entry) then
		FallbackSignal.Report(
			"Announce",
			if gui == nil then "écran absent" else "écran incomplet : Banner et Banner.Message (TextLabel) attendus",
			`PlayerGui.{Settings.Screen}`
		)
		fallback(entry)
	else
		shown = entry.Plain
		lastHold = math.max(entry.Hold or Settings.Hold, 0)
		setShown(gui, true)
		stay(math.max(entry.Hold or Settings.Hold, 0)) -- a457 : l'aube a sa propre durée (DawnBoxHold)
		local scrolled = if entry.Scroll == true and gui.Parent ~= nil then scrollOut(gui) else nil -- a457 (L-379)
		lastExit = if scrolled then "Scroll" else "Close"
		shown = nil
		if gui.Parent ~= nil then
			close(gui)
		end
		pendingScroll = scrolled -- rendu avant la prochaine annonce (le texte reste effacé pendant la fermeture)
		task.wait(math.max(Settings.Gap, 0))
	end
end

local function pump()
	if running then
		return
	end
	running = true
	while #queue > 0 do
		showOne(table.remove(queue, 1) :: Entry, false)
	end
	running = false
end

function AnnounceController.Push(message: string, detail: string?, icon: string?, plain: string?, hold: number?, scroll: boolean?, big: Big?)
	if type(message) ~= "string" or message == "" then
		return
	end
	local entry: Entry = {
		Message = message,
		Detail = if type(detail) == "string" then detail else "",
		Icon = if type(icon) == "string" then icon else "",
		Plain = if type(plain) == "string" and plain ~= "" then plain else (string.gsub(message, "<[^>]*>", "")),
		-- a457 (L-335) : durée envoyée par le serveur (l'aube : 5 s), bornée ; absente : Config/Announce.Hold.
		Hold = if type(hold) == "number" and hold == hold and hold > 0 and hold <= 30 then hold else nil,
		Scroll = scroll == true, -- a457 (L-379) : sortie qui défile (annonce de l'aube)
		Big = if type(big) == "table" then big else nil, -- a543 (L-495) : jamais par le remote Announce (6 arguments)
	}
	local slot = topSlot()
	if slot then
		-- Cantin 17/12 : file du haut, rien n'est jeté avant Config/Announce.TopQueueMax (TopSlot).
		slot.Enqueue("Announce", function()
			showOne(entry, true)
		end)
		return
	end
	table.insert(queue, entry)
	while #queue > math.max(Settings.MaxQueue, 1) do
		table.remove(queue, 1)
	end
	task.spawn(pump)
end

-- a543 (L-495) : remote BigAnnounce (CrossServerAnnounce) ; sans BigAnnounce chez Clément : Banner, comme Push.
function AnnounceController.PushBig(
	message: string,
	detail: string?,
	icon: string?,
	plain: string?,
	itemId: string,
	who: string?,
	name: string?,
	income: number?,
	weight: number?
)
	local cfg = Shared:WaitForChild("Config"):FindFirstChild("SecuredCard")
	local ok, settings = pcall(require, cfg :: any)
	local hold = if ok and type(settings) == "table" and settings.Cross then settings.Cross.BigHold else nil
	local big: Big? = if type(itemId) == "string"
		then {
			ItemId = itemId,
			Who = if type(who) == "string" then who else "",
			Name = if type(name) == "string" then name else "",
			Income = if type(income) == "number" then income else 0,
			Weight = if type(weight) == "number" then weight else 0,
		}
		else nil
	AnnounceController.Push(message, detail, icon, plain, if type(hold) == "number" and hold > 0 then hold else nil, nil, big)
end

function AnnounceController.GetState(): { Shown: string?, Queue: number, Fallbacks: number }
	local waiting = 0
	local slot = topSlot()
	if slot then -- Cantin 17/12 : annonces en attente dans la file du haut
		for _, owner in slot.GetState().Waiting do
			if owner == "Announce" then
				waiting += 1
			end
		end
	end
	return { Shown = shown, Queue = #queue + waiting, Fallbacks = fallbacks }
end

function AnnounceController.GetLastHold(): number?
	return lastHold
end

function AnnounceController.GetLastExit(): string?
	return lastExit
end

function AnnounceController.Start()
	local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	Net.Client.Announce:Connect(AnnounceController.Push)
	if Net.Client.BigAnnounce then
		Net.Client.BigAnnounce:Connect(AnnounceController.PushBig)
	end
end

return AnnounceController

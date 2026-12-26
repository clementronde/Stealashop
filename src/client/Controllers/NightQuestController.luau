--!strict
-- NightQuestController (client ; L-1043, L-1024 point 1 ; Features.NightQuests / …Dev, lu au démarrage) : montre l'alarme en panne avec
-- les écrans de Clément. Qui voit quoi, textes et mouvements : docs/claude/notes/2026-12-24_alarme_et_batbat_code.md ; réglages :
-- Config/NightQuests. Le serveur décide tout (NightQuestService) ; l'état vient d'attributs répliqués, rien n'est envoyé.
--   - Propriétaire (son attribut NightQuest) : UI_AlarmBands.Broken quand sa panne commence, puis UI_AlarmTop.Reminder jusqu'à l'aube, à la
--     place de « Dawn in » ; à l'aube DawnWon ou DawnLost.
--   - Les autres : UI_AlarmTop.Announce par la file du haut (UI/TopSlot), puis un Marker par boutique (NightQuest/Marker).
--   - Rien pendant le tuto, un duel, une ouverture, une poursuite ou un panneau ouvert : bandeaux et annonce attendent WaitSeconds au plus
--     puis sont perdus ; Reminder et Marker se cachent, puis reviennent sans rejouer l'entrée.
--   - Haut de l'écran : une seule carte à la fois (UI/TopSpace). Announce attend sa place, la rangée des événements se cache pour elle ;
--     Reminder s'efface devant toute autre carte et se tient sous la rangée des événements.
--   - Gyrophares et ouvriers : NightQuest/Decor. État du verrou (OutOfOrder) : ShopLockController.
-- Un écran absent : rien ici, le serveur envoie l'annonce ordinaire. Portrait (avatar) : vide en attendant AlarmPortrait de Clément.
--
-- API (client ; bancs) : NightQuestController.Refresh()     un passage

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local NightQuests = require(Shared:WaitForChild("Config"):WaitForChild("NightQuests"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local UI = script.Parent:WaitForChild("UI")
local HudMask = require(UI:WaitForChild("HudMask"))
local TopSlot = require(UI:WaitForChild("TopSlot"))
local TopSpace = require(UI:WaitForChild("TopSpace"))
local Folder = script.Parent:WaitForChild("NightQuest")
local Decor = require(Folder:WaitForChild("Decor"))
local Marker = require(Folder:WaitForChild("Marker"))
local Show = require(Folder:WaitForChild("Show"))

-- L-1057 (Shared/MomentSounds, Features.MomentSounds) : le son des bandeaux de l'aube, quand ils se montrent (la panne sonne à la boutique :
-- ShopAlarmController). Absent : rien.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
local BAND_SOUNDS: { [string]: string } = { DawnWon = "NightQuest_Win", DawnLost = "NightQuest_Lose" }

local REFRESH = 0.25 -- s entre deux passages
local OWNER = "AlarmBroken" -- nom dans la file du haut et le masque du HUD

local NightQuestController = {}

local states: { [Player]: string } = {} -- dernier état vu de chaque joueur (« » : aucun)
local band: string? = nil -- bandeau plein écran montré
local announcing = false
local reminded = false -- l'entrée du rappel de cette nuit est jouée
local hudHidden = false -- « Dawn in » du HUD caché par le rappel
local rests: { [GuiObject]: UDim2 } = setmetatable({}, { __mode = "k" }) :: any -- place de Clément du rappel

local function chased(): boolean
	local module = script.Parent:FindFirstChild("ChaseController")
	local ok, value = pcall(function(): any
		return (require(module :: any) :: any).IsChased()
	end)
	return ok and value == true
end

-- `gui` peut-il montrer quelque chose maintenant ? Un film, une fenêtre et la poursuite le masquent (UI/HudMask).
local function allowed(gui: ScreenGui): boolean
	local player = Players.LocalPlayer
	local step = player:GetAttribute("TutorialStep")
	if (type(step) == "number" and step > 0) or player:GetAttribute("RevealProtected") == true then
		return false
	end
	local duel = Show.Screen("UI_LockDuel")
	return not (duel and duel.Enabled) and not HudMask.IsMasked(gui) and not chased()
end

local function stateOf(player: Player): string
	local value = player:GetAttribute(NightQuests.StateAttribute)
	return if type(value) == "string" then value else ""
end

-- Bandeaux plein écran du propriétaire -------------------------------------------------------------------------------------------

local function paintBand(name: string, object: GuiObject)
	local count = NightQuests.Count(Players.LocalPlayer:GetAttribute(NightQuests.CountAttribute))
	if name == "Broken" then
		local word = Show.Reward(object, count + 1)
		Show.Text(object, "RewardText", if word then `WIN THIS {word}` else "")
	elseif name == "DawnWon" then
		Show.Reward(object, count)
		Show.Text(object, "NightText", `NIGHT {NightQuests.Progress(count)}`)
		Show.Nights(object, count)
	else -- DawnLost : rien à garder sans nuit gagnée (Clément)
		for _, part in { "KeepText", "KeepCount", "Nights" } do
			Show.Visible(object, part, count > 0)
		end
		Show.Text(object, "KeepCount", NightQuests.Progress(count))
		Show.Nights(object, count)
	end
end

-- Montre le bandeau `name` dès que c'est possible, tant que l'état du joueur est encore `state`.
local function showBand(name: string, state: string)
	local gui = Show.Screen(NightQuests.Bands)
	local object = Show.Part(gui, name)
	if gui == nil or object == nil then
		return
	end
	local limit = os.clock() + NightQuests.WaitSeconds
	while band ~= nil or announcing or not allowed(gui) do
		if os.clock() >= limit then
			return
		end
		task.wait(REFRESH)
	end
	if stateOf(Players.LocalPlayer) ~= state then
		return
	end
	band = name
	local ok, err = pcall(function()
		paintBand(name, object)
		object.Visible = true
		HudMask.SetShown(gui, true)
		if moments and BAND_SOUNDS[name] then
			moments.Play(BAND_SOUNDS[name])
		end
		Show.Enter(object)
		local seconds = object:GetAttribute("Seconds")
		local stop = os.clock() + (if type(seconds) == "number" then seconds else NightQuests.BandSeconds[name])
		while os.clock() < stop and allowed(gui) do
			task.wait()
		end
		Show.Fade(object)
	end)
	object.Visible = false
	HudMask.SetShown(gui, false)
	band = nil
	if not ok then
		warn(`[NightQuestController] {name} : {err}`)
	end
end

-- Haut de l'écran ---------------------------------------------------------------------------------------------------------------

local function announce(owner: Player, limit: number)
	local gui = Show.Screen(NightQuests.Top)
	local object = Show.Part(gui, "Announce")
	if gui == nil or object == nil then
		return
	end
	local function free(): boolean
		return band == nil and allowed(gui) and TopSpace.Taken(object, object.Position) == nil
	end
	while not free() do
		if os.clock() >= limit then
			return
		end
		task.wait(REFRESH)
	end
	TopSlot.Enqueue(OWNER, function()
		if os.clock() >= limit or owner:GetAttribute(NightQuests.SpotAttribute) == nil then -- plus en panne
			return
		elseif not free() then
			task.spawn(announce, owner, limit) -- sa place vient d'être prise : elle attend de nouveau, sans bloquer la file
			return
		end
		announcing = true
		HudMask.Push(OWNER, { HideScreens = { "UI_EventTop" } })
		local ok, err = pcall(function()
			Show.Text(object, "OwnerLabel", NightQuests.Possessive(owner.DisplayName))
			object.Visible = true
			NightQuestController.Refresh()
			Show.Enter(object)
			local stop = os.clock() + NightQuests.AnnounceSeconds
			while os.clock() < stop and allowed(gui) do
				task.wait()
			end
			Show.Fade(object)
		end)
		object.Visible = false
		HudMask.Pop(OWNER)
		announcing = false
		if not ok then
			warn(`[NightQuestController] annonce : {err}`)
		end
	end)
end

-- Rappel du propriétaire. Rend s'il est montré.
local function refreshReminder(gui: ScreenGui, now: boolean): boolean
	local object = Show.Part(gui, "Reminder")
	if object == nil then
		return false
	end
	local rest = rests[object] or object.Position
	rests[object] = rest
	local on = now and band == nil and not announcing and TopSpace.Taken(object, rest) == nil
	object.Visible = on
	if on then
		Show.Text(object, "DawnTimer", Show.Clock())
		Show.Reward(object, NightQuests.Count(Players.LocalPlayer:GetAttribute(NightQuests.CountAttribute)) + 1)
		object.Position = TopSpace.Below(object, rest)
		if not reminded then
			reminded = true
			Show.Enter(object)
		end
	end
	return on
end

-- « Dawn in » du HUD : caché tant que le rappel le dit.
local function hideHudClock(hide: boolean)
	local label = Show.Part(Show.Screen("UI_HUD"), "NightCountdown")
	if label and (hide or hudHidden) then
		label.Visible = not hide
	end
	hudHidden = hide and label ~= nil
end

local function refreshTop()
	local gui = Show.Screen(NightQuests.Top)
	if gui == nil then
		hideHudClock(false)
		return
	end
	local localPlayer = Players.LocalPlayer
	local can = allowed(gui)
	local reminder = refreshReminder(gui, can and stateOf(localPlayer) == "Holding")
	hideHudClock(reminder)
	local targets: { [Player]: Vector3 } = {}
	if can and band == nil then
		for _, player in Players:GetPlayers() do
			local spot = player:GetAttribute(NightQuests.SpotAttribute)
			if player ~= localPlayer and typeof(spot) == "Vector3" then
				targets[player] = spot
			end
		end
	end
	Marker.Set(Show.Part(gui, "Marker"), targets)
	HudMask.SetShown(gui, reminder or announcing or next(targets) ~= nil)
end

-- Passages ------------------------------------------------------------------------------------------------------------------------

local function onState(player: Player, state: string)
	if player == Players.LocalPlayer then
		if state == "Holding" then
			reminded = false
			task.spawn(showBand, "Broken", state)
		elseif state == "Won" then
			task.spawn(showBand, "DawnWon", state)
		elseif state == "Lost" then
			task.spawn(showBand, "DawnLost", state)
		end
	elseif state == "Holding" then
		task.spawn(announce, player, os.clock() + NightQuests.WaitSeconds)
	end
end

function NightQuestController.Refresh()
	for _, player in Players:GetPlayers() do
		local state, known = stateOf(player), states[player]
		states[player] = state
		if known ~= nil and known ~= state then -- premier passage : état d'avant l'arrivée, rien à annoncer
			onState(player, state)
		end
	end
	for player in states do
		if player.Parent ~= Players then
			states[player] = nil
		end
	end
	refreshTop()
	Decor.Refresh()
end

function NightQuestController.Start()
	if not LiveFeatures.On("NightQuests") then
		return
	end
	while true do
		local ok, err = pcall(NightQuestController.Refresh :: any) -- :: any : l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok then
			warn(`[NightQuestController] {err}`)
		end
		task.wait(REFRESH)
	end
end

return NightQuestController

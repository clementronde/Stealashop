--!strict
-- Truck/SceneSafe (L-1029, Features.TruckCutscene / …Dev) : pendant la scène d'arrivée du camion, un spectateur ne peut être ni
-- frappé, ni attrapé, ni immobilisé par un équipement. Module d'aide de TruckEventService (sous-dossier : le Loader ne le
-- charge pas). La protection est l'attribut TruckSceneSafe du Player, lu au même endroit que RevealProtected, la protection
-- déjà en place pour l'ouverture d'une caisse (BatService et GuardService, RevealState.IsProtected ; GearService passe par
-- BatService) : un vigile qui le voit l'ignore. Attribut à part : la fin de l'une ne lève jamais l'autre.
--
-- Donnée par le serveur seul, une fois par camion, à sa pose (Grant) : aucun remote n'en donne. Elle dure au plus la scène
-- (impact + dernier plan + retour) et tombe avant, au pas suivant de TruckEventService (0,1 s), dès que le joueur :
--   - dit qu'il ne regarde pas, ou plus (remote TruckSceneDone ; il ne lève que la sienne) ;
--   - bouge de plus de SafeMove studs, passé SafeSettle s (il courait encore, retard du réseau) ;
--   - n'est plus libre (busy) : porte un objet, vole, ouvre une caisse, est poursuivi, en tuto, à terre ou mort, chez un
--     autre joueur ; ou frappe quelqu'un ou une vitre (écouteurs de BatService et de WindowService).
-- Jamais donnée à un joueur qui n'est pas libre à ce moment : ni voleur, ni porteur, ni poursuivi.
-- Ne protège pas sa boutique : sa scène s'arrête à l'alerte de vol (TruckSceneController).
-- L-1050 point 16 : la même pour ceux qui regardent arriver le coffre de la Fortune Tower (FortuneTowerService, Grant(sa durée et
-- ses réglages)). Un seul événement à la fois : une nouvelle protection remplace celle d'avant.
-- L-1029 (26/12) : et ceux qui regardent partir le fourgon blindé (ArmoredVanService, les réglages du camion), jamais pendant une autre.
--
-- API (serveur, sans yield) : Init() · Grant(show?) · Step(now) · Drop(player) · Clear() · Active() -> boolean · Length() -> number
--   show : { Length, SafeSettle, SafeMove } ; nil : la scène du camion

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local TruckEvent = require(Shared.Config.TruckEvent)

local ATTRIBUTE = "TruckSceneSafe" -- mêmes lettres dans BatService et GuardService

type Safe = { Since: number, From: Vector3? }
export type Show = { Length: number, SafeSettle: number, SafeMove: number }
local safe: { [Player]: Safe } = {}
local shown: Show? = nil -- la scène protégée ; nil : celle du camion
local started = false

local SceneSafe = {}

-- Service voisin, cherché au besoin et protégé (absent d'un faux arbre de banc).
local cache: { [string]: any } = {}
local function service(name: string): any
	if cache[name] == nil then
		local module = script.Parent.Parent:FindFirstChild(name)
		local ok, result = pcall(function(): any
			return if module then (require :: any)(module) else nil
		end)
		cache[name] = if ok and type(result) == "table" then result else false
	end
	return if cache[name] then cache[name] else nil
end

local function says(name: string, method: string, player: Player): boolean
	local api = service(name)
	if api == nil or type(api[method]) ~= "function" then
		return false
	end
	local ok, value = pcall(api[method], player)
	return ok and value == true
end

function SceneSafe.Length(): number
	if shown then
		return shown.Length
	end
	local cut = TruckEvent.Cutscene
	local impact = TruckEvent.ArriveDriveTime + TruckEvent.ArriveSkidTime + TruckEvent.ArriveTipTime
	return impact + (cut.Plans[#cut.Plans].After :: number) + cut.ReturnTime
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return nil
	end
	return root :: BasePart
end

-- Un joueur chez un autre joueur (porte cassée, pas encore d'objet) : un voleur.
local function intruding(player: Player): boolean
	local pvp = service("PvPService")
	if pvp == nil or type(pvp.GetIntruders) ~= "function" then
		return false
	end
	for _, victim in Players:GetPlayers() do
		local ok, list = pcall(pvp.GetIntruders, victim)
		if ok and type(list) == "table" and table.find(list, player) ~= nil then
			return true
		end
	end
	return false
end

local function busy(player: Player): boolean
	local step = player:GetAttribute("TutorialStep")
	return (type(step) == "number" and step > 0)
		or player:GetAttribute("Carrying") ~= nil
		or player:GetAttribute("StealthStore") ~= nil
		or player:GetAttribute("RevealProtected") == true
		or player:GetAttribute("BatStun") ~= nil
		or says("GuardService", "IsChased", player)
		or says("GuardService", "IsNightChased", player)
		or says("GuardService", "IsStunned", player)
		or intruding(player)
end

function SceneSafe.Drop(player: Player)
	if safe[player] ~= nil then
		safe[player] = nil
		player:SetAttribute(ATTRIBUTE, nil)
	end
end

function SceneSafe.Active(): boolean
	return next(safe) ~= nil
end

function SceneSafe.Clear()
	for player in table.clone(safe) do
		SceneSafe.Drop(player)
	end
end

function SceneSafe.Grant(show: Show?)
	SceneSafe.Clear()
	shown = show
	local now = os.clock()
	for _, player in Players:GetPlayers() do
		if rootOf(player) ~= nil and not busy(player) then
			safe[player] = { Since = now, From = nil }
			player:SetAttribute(ATTRIBUTE, true)
		end
	end
end

function SceneSafe.Step(now: number)
	if next(safe) == nil then
		return
	end
	local cut: { SafeSettle: number, SafeMove: number } = shown or TruckEvent.Cutscene
	for player, state in table.clone(safe) do
		local root = rootOf(player)
		if root == nil or now - state.Since >= SceneSafe.Length() or busy(player) then
			SceneSafe.Drop(player)
		elseif now - state.Since >= cut.SafeSettle then
			local from = state.From
			if from == nil then
				state.From = root.Position
			elseif (root.Position - from).Magnitude > cut.SafeMove then
				SceneSafe.Drop(player)
			end
		end
	end
end

function SceneSafe.Init()
	if started then
		return -- camion et coffre l'appellent tous les deux
	end
	started = true
	local ok, err = pcall(function()
		local Net = require(Shared.Net.Net) :: any
		Net.Server.TruckSceneDone:Connect(SceneSafe.Drop)
	end)
	if not ok then
		warn(`[SceneSafe] TruckSceneDone pas branché : {err}`)
	end
	for _, name in { "WindowService", "BatService" } do
		local api = service(name)
		if api ~= nil and type(api.OnHit) == "function" then
			(api :: any).OnHit(SceneSafe.Drop :: any) -- premier argument des deux : celui qui frappe
		end
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		safe[player] = nil
	end)
end

return SceneSafe

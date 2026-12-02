--!strict
-- PvPChaseFeelService (serveur, a599, 02/12 ; Cantin : « quand on vole chez un joueur, le même ressenti que pendant une
-- poursuite de magasin PNJ »). Interrupteur Features.PvPChaseFeel (PROD) / PvPChaseFeelDev (DEV et TEST), lu toutes les
-- REFRESH s (Config/LiveFeatures : rallumable sans republier).
--
-- Pendant le portage d'un objet volé dans une boutique (payload PlayerItem de PvPService : chez un vrai joueur ou chez le
-- bot, objet d'un présentoir ou objet sous antivol au sol), le voleur reçoit ChaseState(true, poursuivant), le même
-- remote que pour un vigile (GuardService.SetFeelChaser ; un vigile qui le poursuit passe toujours avant). Son client
-- joue donc tout ce qu'il joue pour un vigile, sans rien de nouveau : UI_Chase (RUN!, bords rouges, UiFeelController),
-- MUS_Chase (MusicController), Heist_Grab puis Chase_Whistle et la bulle BB_GuardShout sur le poursuivant
-- (ChaseFeelController), le contour rouge du poursuivant (VfxController), HUD masqué, jauge GuardMeter et battements de
-- cœur à la distance du poursuivant (HudController). La course avec l'objet (CarryIdle, CarryRun, vitesse fixe
-- Balance.Carry.StolenItemWalkSpeed) était déjà la même (CarryController, CarryService) : rien ne change.
--
-- Poursuivant montré (revu toutes les REFRESH s, aucune nouvelle règle de jeu) :
--   1. le garde du corps de la boutique volée (ShopDefenseService, tuile Bodyguards) s'il poursuit ce voleur ;
--   2. sinon, chez le bot : son avatar (BotService.GetAvatar, il défend sa boutique et poursuit le voleur) ;
--   3. sinon, chez un joueur : le personnage du propriétaire (prévenu par TheftAlert, batte en main, Adrénaline).
-- Introuvable un moment (personnage qui réapparaît, avatar pas encore posé) : le dernier montré tant qu'il est en jeu,
-- sinon rien (ChaseState(false)) jusqu'à ce qu'il revienne.
-- Fin du portage (dépôt, coup de batte, capture du garde du corps, départ…) : ChaseState(false), sauf vigile.
-- Éteint : rien n'est annoncé, exactement comme avant ; éteint en cours de vol : retiré au passage suivant.
--
-- API (serveur, pour les bancs) :
--   PvPChaseFeelService.Refresh()                       un passage tout de suite
--   PvPChaseFeelService.GetShown(thief) -> Model?       le poursuivant annoncé à ce voleur, nil sinon

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local CarryService = require(script.Parent.CarryService)
local GuardService = require(script.Parent.GuardService)
local PlotService = require(script.Parent.PlotService)
local Switch = require(script.Parent.Guard.Switch) :: any

local SWITCH = "PvPChaseFeel"
local KIND = "PlayerItem" -- même valeur que PvPService (beginTheft)
local REFRESH = 0.25 -- V0 proposé, absent du doc : poursuivant revu à ce rythme (s)

local PvPChaseFeelService = {}

local carriers: { [Player]: number } = {} -- voleur -> UserId de la victime (0 : le bot)
local shown: { [Player]: Model } = {}
local optional: { [string]: any } = {}

-- BotService et ShopDefenseService, chargés au premier besoin et protégés (bancs sans eux : on passe au suivant).
local function service(name: string): any
	local cached = optional[name]
	if cached == nil then
		cached = false
		local module = script.Parent:FindFirstChild(name)
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require, module :: any)
			if ok and type(result) == "table" then
				cached = result
			end
		end
		optional[name] = cached
	end
	return if cached == false then nil else cached
end

local function inGame(model: any): boolean
	if typeof(model) ~= "Instance" then
		return false
	end
	local instance = model :: Instance
	return instance:IsA("Model") and instance:IsDescendantOf(Workspace)
end

-- Le poursuivant de `thief`, qui vole la victime `victimId` (0 : le bot), ou nil.
local function chaserFor(thief: Player, victimId: number): Model?
	if victimId ~= 0 then
		local victim = Players:GetPlayerByUserId(victimId)
		if victim == nil then
			return nil
		end
		local defense = service("ShopDefenseService")
		local plot = PlotService.GetPlot(victim)
		if defense and plot and type(defense.GetGuards) == "function" then
			local ok, guards = pcall(defense.GetGuards, plot)
			local body = if ok and type(guards) == "table" then guards.Body else nil
			if type(body) == "table" and body.Phase == "Chase" and body.Target == thief and inGame(body.Avatar) then
				return body.Avatar
			end
		end
		local character = victim.Character
		return if inGame(character) then character else nil
	end
	local bot = service("BotService")
	if bot and type(bot.GetAvatar) == "function" then
		local ok, avatar = pcall(bot.GetAvatar)
		if ok and inGame(avatar) then
			return avatar
		end
	end
	return nil
end

local function show(thief: Player, model: Model?)
	if model then
		shown[thief] = model
	else
		shown[thief] = nil
	end
	pcall(GuardService.SetFeelChaser, thief, model)
end

function PvPChaseFeelService.Refresh()
	local on = Switch.On(SWITCH) == true
	for thief, victimId in carriers do
		if thief.Parent ~= Players then
			carriers[thief] = nil
			shown[thief] = nil
			continue
		end
		local model: Model? = nil
		if on then
			model = chaserFor(thief, victimId)
			local last = shown[thief]
			if model == nil and last and inGame(last) then
				model = last
			end
		end
		if shown[thief] ~= model then
			show(thief, model)
		end
	end
end

function PvPChaseFeelService.GetShown(thief: Player): Model?
	return shown[thief]
end

function PvPChaseFeelService.Start()
	CarryService.OnCarryStarted(function(player: Player, payload: any)
		if type(payload) ~= "table" or payload.Kind ~= KIND then
			return
		end
		carriers[player] = if type(payload.VictimUserId) == "number" then payload.VictimUserId else 0
		PvPChaseFeelService.Refresh()
	end)
	CarryService.OnCarryEnded(function(player: Player, _payload: any, _result: string, _reason: string)
		if carriers[player] == nil then
			return
		end
		carriers[player] = nil
		local current: Model? = shown[player]
		if current then
			show(player, nil)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		carriers[player] = nil
		shown[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(REFRESH)
			local ok, err = pcall(function()
				PvPChaseFeelService.Refresh()
			end)
			if not ok then
				warn(`[PvPChaseFeelService] {err}`)
			end
		end
	end)
end

return PvPChaseFeelService

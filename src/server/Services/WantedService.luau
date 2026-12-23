--!strict
-- WantedService (Cantin 21/12, lancé le 22/12 ; Features.WantedList / WantedListDev) : liste « WANTED » des intrus présents dans
-- la boutique d'un joueur, envoyée à lui seul (écran UI_Wanted de Clément, WantedController).
--
-- Règle : est sur la liste qui est DANS la boutique (PvPService.IsInside : volume Bounds, étage compris, devant le mur du fond)
-- pendant que sa porte est cassée ou que la fenêtre de vol tient encore (attribut StealOpen de PvPService). Il y reste tant
-- qu'il est dedans, même si la porte se refait ou se verrouille derrière lui. Il en sort dès qu'il n'est plus dedans, quelle que
-- soit la raison : porte, vitre, éjecté, mort, déconnecté.
--   - Pas d'exception pour les amis (le jeu n'en a pas pour le vol) ; quelqu'un d'entré sans casse n'est pas WANTED (V0).
--   - Le casseur resté devant la porte n'y est pas : UI_TheftAlert l'annonce déjà (PvPService, ScoutDistance).
--   - Un joueur interdit de vol sur cette boutique n'y entre pas (PvPService le sort).
--   - Boutique libre ou du bot : pas de liste.
-- Réseau : remote Wanted(userId, name, inside, holding, itemId?, income?), un message par changement (entrée, objet pris ou perdu, sortie), rien
-- entre deux ; `holding` = il porte un objet de ce propriétaire (PvPService.GetTheft), itemId et income ($/s) = lequel.
-- Interrupteur lu à chaque passage ; coupé : ni liste, ni message.
--
-- API (serveur ; banc, barre de commande) :
--   WantedService.GetWanted(owner) -> { [Player]: boolean }   intrus annoncés ; valeur : porte un objet du propriétaire

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)
local TheftScreens = require(Shared.TheftScreens)

local DataService = require(script.Parent.DataService)
local PlotService = require(script.Parent.PlotService)
local PvPService = require(script.Parent.PvPService)

local TICK = 0.2 -- s, V0 : cinq passages par seconde
local EXIT_MARGIN = 2 -- studs, V0 : sorti seulement 2 studs hors du volume (pas de croix qui clignote sur le seuil)
local OPEN_ATTRIBUTE = "StealOpen" -- posé par PvPService sur la parcelle : fenêtre de vol ouverte

type Wanted = { Owner: Player, Inside: { [Player]: boolean } }

local WantedService = {}
WantedService.Priority = 130 -- après PvPService (120) et TheftAlertService (125)

local lists: { [Model]: Wanted } = {}

local function holds(intruder: Player, owner: Player): boolean
	local theft = PvPService.GetTheft(intruder)
	return theft ~= nil and theft.Victim == owner
end

local function send(owner: Player, intruder: Player, inside: boolean, holding: boolean)
	if owner.Parent == Players then
		local itemId, income = TheftScreens.Carried(PvPService.GetTheft(intruder), owner, DataService.Get(owner))
		Net.Server.Wanted:Fire(owner, intruder.UserId, intruder.DisplayName, inside, holding, itemId, income)
	end
end

local function stepPlot(plot: Model, owner: Player)
	local list = lists[plot]
	local open = plot:GetAttribute(OPEN_ATTRIBUTE) == true
	if list == nil then
		if not open then
			return
		end
		list = { Owner = owner, Inside = {} }
		lists[plot] = list
	end
	local inside = (list :: Wanted).Inside
	for intruder, held in table.clone(inside) do
		if not PvPService.IsInside(intruder, plot, EXIT_MARGIN) then
			inside[intruder] = nil
			send(owner, intruder, false, held)
		else
			local holding = holds(intruder, owner)
			if holding ~= held then
				inside[intruder] = holding
				send(owner, intruder, true, holding)
			end
		end
	end
	if open then
		for _, player in Players:GetPlayers() do
			if
				player ~= owner
				and inside[player] == nil
				and DataService.Get(player) ~= nil
				and PvPService.IsInside(player, plot)
				and PvPService.GetRobCooldown(player, plot) <= 0
			then
				local holding = holds(player, owner)
				inside[player] = holding
				send(owner, player, true, holding)
			end
		end
	elseif next(inside) == nil then
		lists[plot] = nil
	end
end

local function step()
	local on = LiveFeatures.On("WantedList")
	for _, plot in PlotService.GetPlots() do
		local owner = PlotService.GetOwner(plot)
		local list = lists[plot]
		if list and (not on or list.Owner ~= owner) then
			lists[plot] = nil
			for intruder, held in list.Inside do
				send(list.Owner, intruder, false, held)
			end
		end
		if on and owner then
			stepPlot(plot, owner)
		end
	end
end

function WantedService.GetWanted(owner: Player): { [Player]: boolean }
	for _, list in lists do
		if list.Owner == owner then
			return table.clone(list.Inside)
		end
	end
	return {}
end

function WantedService.Start()
	while true do
		task.wait(TICK)
		xpcall(step, function(err: any)
			warn(`[WantedService] {err}\n{debug.traceback()}`)
		end)
	end
end

return WantedService

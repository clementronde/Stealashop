--!strict
-- EventReach (serveur ; Cantin 23/12, L-1028) : jusqu'à quelle zone un événement peut tirer sa place dans la rue. Avec les zones
-- neuves (7 à 12) la rue double : une caisse au fond serait hors d'atteinte des joueurs présents.
--
--   EventReach.Of(player) -> number     dernière zone que `player` peut braquer, 1 au moins : de la zone 1 à la dernière dont il
--                                       atteint les deux chiffres du panneau (Shared/AdvicePanel, les couleurs vues par le joueur)
--   EventReach.Last() -> number?        la plus haute parmi les joueurs présents (personne : 1) ; nil : pas de limite, tant que
--                                       seules les zones 1 à 6 sont ouvertes (le tirage d'avant, exactement)
--   EventReach.Keep(zones) -> { number }   les zones de la liste permises maintenant (la liste elle-même sans limite)
--
-- Lu par EventActionsService (DISCO, METEOR SHOWER), ItemRainService (pluie), TruckEventService et AdminService (camion) ;
-- Of : FeaturedStoreService.

local Players = game:GetService("Players")

local AdvicePanel = require(script.Parent:WaitForChild("AdvicePanel"))
local Zones = require(script.Parent:WaitForChild("Config"):WaitForChild("Zones"))

local OLD_ZONES = 6

local EventReach = {}

function EventReach.Of(player: Player): number
	local reach = 1
	for index = 2, #Zones do
		local damage, speed = AdvicePanel.levels(player, Zones[index])
		if damage ~= "Green" or speed ~= "Green" then
			break
		end
		reach = index
	end
	return reach
end

function EventReach.Last(): number?
	if #Zones <= OLD_ZONES then
		return nil
	end
	local last = 1
	for _, player in Players:GetPlayers() do
		last = math.max(last, EventReach.Of(player))
	end
	return last
end

function EventReach.Keep(zones: { number }): { number }
	local last = EventReach.Last()
	if last == nil then
		return zones
	end
	local kept: { number } = {}
	for _, zone in zones do
		if zone <= last then
			table.insert(kept, zone)
		end
	end
	return kept
end

return EventReach

--!strict
-- Tension/Trip (L-959, Clément 18/12 ; Features.StealReturnChevrons / …Dev) : le trajet du retour après un vol, sans effet de
-- bord (bancs hors Studio). Module d'aide de TensionController (sous-dossier : le Loader ne le démarre pas).
--   Vol identifié à la prise (attribut Carrying posé) : le joueur est dans le volume d'une boutique d'un autre joueur (PvP)
--   ou dans un magasin PNJ (NPC) ; ailleurs (objet ramassé au sol, camion…) : aucun trajet.
--   Phase Carry : tant que l'objet est porté. Vol PvP : entrée de sa boutique, puis DepositZone une fois dedans ; arrêt au
--   dépôt (fin du portage).
--   Phase Extend : vol PNJ mis à l'abri (fin du portage, vivant, dans la zone safe, pas encore chez lui) : guidage seul
--   jusqu'au seuil de sa boutique, ExtendMax s au plus ; fini à l'arrivée, à la sortie de la zone safe (changement de
--   trajet), à la mort ou à un nouveau portage.
--   Fin du portage ailleurs (perte, capture, mort, vol PvP) : plus de trajet.
--
-- API :
--   Trip.Classify(inStore, inOtherPlot) -> Kind?
--   Trip.Started(kind, now) -> Trip?
--   Trip.Ended(trip, alive, inSafe, home, now) -> Trip?
--   Trip.Keep(trip, frame, extendMax) -> Trip?      frame = { Carrying, Alive, InSafe, Home, Now }
--   Trip.Goal(trip, inside) -> "Door" | "Deposit"   inside : le joueur est dans le volume de sa boutique

export type Kind = "NPC" | "PvP"
export type Phase = "Carry" | "Extend"
export type Trip = { Kind: Kind, Phase: Phase, Since: number }
export type Frame = { Carrying: boolean, Alive: boolean, InSafe: boolean, Home: boolean, Now: number }

local Trip = {}

function Trip.Classify(inStore: boolean, inOtherPlot: boolean): Kind?
	if inOtherPlot then
		return "PvP"
	end
	if inStore then
		return "NPC"
	end
	return nil
end

function Trip.Started(kind: Kind?, now: number): Trip?
	if kind == nil then
		return nil
	end
	return { Kind = kind, Phase = "Carry", Since = now }
end

function Trip.Ended(trip: Trip?, alive: boolean, inSafe: boolean, home: boolean, now: number): Trip?
	if trip == nil or trip.Phase ~= "Carry" or trip.Kind ~= "NPC" then
		return nil
	end
	if not alive or not inSafe or home then
		return nil
	end
	return { Kind = "NPC", Phase = "Extend", Since = now }
end

function Trip.Keep(trip: Trip?, frame: Frame, extendMax: number): Trip?
	if trip == nil or not frame.Alive then
		return nil
	end
	if trip.Phase == "Carry" then
		return if frame.Carrying then trip else nil
	end
	if frame.Carrying or frame.Home or not frame.InSafe or frame.Now - trip.Since > extendMax then
		return nil
	end
	return trip
end

function Trip.Goal(trip: Trip, inside: boolean): "Door" | "Deposit"
	if trip.Phase == "Carry" and inside then
		return "Deposit"
	end
	return "Door"
end

return Trip

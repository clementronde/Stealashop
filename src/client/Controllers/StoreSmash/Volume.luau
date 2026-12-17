--!strict
-- L-953 : Navire (Clément, importé tel quel) lit son voisin « Volume » avec quatre arguments (objet, poids, repère,
-- effet) ; la règle est commune au serveur et au client (Shared/StoreSmash/Volume, copie de son fichier avec ses blocs
-- ADAPT déclarés). StoreSmashController pose `Real` (pied réel de l'objet, mutation du serveur) juste avant de créer
-- Navire, qui appelle Volume tout de suite ; nil : la pose du tournage.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local shape = require((ReplicatedStorage :: any).Shared.StoreSmash.Volume) :: any

local Volume = { Real = nil :: any }

return setmetatable(Volume, {
	__call = function(_self: any, id: string, mass: number, frame: CFrame, effect: any): any
		return shape(id, mass, frame, effect, Volume.Real)
	end,
})

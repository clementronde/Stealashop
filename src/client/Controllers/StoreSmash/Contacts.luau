--!strict
-- L-953 : Navire (Clément, importé tel quel) lit son voisin « Contacts » ; la règle est commune au serveur et au client
-- (Shared/StoreSmash/Contacts, copie de son fichier avec ses blocs ADAPT déclarés). Cantin 18/12 (Features.SmashKeepShelves) :
-- ses retours passent par Shared/StoreSmash/Shelves, comme au serveur (colis et étagères hors de l'index et des contacts).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local contacts = require(Shared.StoreSmash.Contacts) :: any
local Shelves = require(Shared.StoreSmash.Shelves) :: any

return function(shop: any): ...any
	return Shelves.Wrap(shop, contacts(shop))
end

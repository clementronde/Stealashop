--!strict
-- L-953 : Navire (Clément, importé tel quel) lit son voisin « Contacts » ; la règle est commune au serveur et au client
-- (Shared/StoreSmash/Contacts, copie de son fichier avec ses blocs ADAPT déclarés).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require((ReplicatedStorage :: any).Shared.StoreSmash.Contacts) :: any

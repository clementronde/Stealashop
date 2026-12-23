--!strict
-- NightReset (Cantin, 23/12 ; Features.NightStreetOpen) : « au passage du jour à la nuit, ça reset ; au passage de la nuit au
-- jour, ça reset ». Ordre et moment de la remise à neuf des magasins PNJ ; StoreHeistService dit si un magasin est occupé et
-- le remet à neuf (rayons et vitrine).
--   Tournée : Begin marque tous les magasins ; Step (0,1 s) en remet un seul à neuf à chaque pas, jamais deux dans la même image.
--   Occupé  : il garde sa marque et passe dès qu'il est libre. Une marque ne compte qu'une fois : le passage suivant arrivé
--             avant ne l'ajoute pas une seconde fois.
--   Fin     : quand la tournée a vu tous les magasins (occupés compris), `finish`, puis les fonctions données à AfterRound.
-- Sans Begin (interrupteur coupé) : Step ne fait que relire les marques, toutes absentes.
--
-- API (serveur) :
--   NightReset.Begin(stores) -> number
--   NightReset.Step(stores, busy, reset, finish)   reset(store, inRound)
--   NightReset.Active() -> boolean                 une tournée est en cours
--   NightReset.AfterRound(callback)                à la fin de la tournée en cours ; tout de suite s'il n'y en a pas

type StoreLike = { Id: string, Model: Instance, ResetPending: boolean? }

local NightReset = {}

local queue: { StoreLike }? = nil
local after: { () -> () } = {}

function NightReset.Begin(stores: { [any]: any }): number
	local list: { StoreLike } = {}
	for _, store in stores do
		store.ResetPending = true
		table.insert(list, store)
	end
	table.sort(list, function(a: StoreLike, b: StoreLike): boolean
		return a.Id < b.Id
	end)
	queue = list
	return #list
end

function NightReset.Active(): boolean
	return queue ~= nil
end

function NightReset.AfterRound(callback: () -> ())
	if queue == nil then
		callback()
	else
		table.insert(after, callback)
	end
end

function NightReset.Step(stores: { [any]: any }, busy: (store: any) -> boolean, reset: (store: any, inRound: boolean) -> (), finish: () -> ())
	local list = queue
	if list == nil then
		for _, store in stores do
			if store.ResetPending and not busy(store) then
				store.ResetPending = nil
				reset(store, false)
				return
			end
		end
		return
	end
	while #list > 0 do
		local store = table.remove(list, 1) :: StoreLike
		if stores[store.Model] == store and store.ResetPending and not busy(store) then
			store.ResetPending = nil
			reset(store, true)
			break
		end
	end
	if #list == 0 then
		queue = nil
		local callbacks = after
		after = {}
		finish()
		for _, callback in callbacks do
			task.spawn(callback)
		end
	end
end

return NightReset

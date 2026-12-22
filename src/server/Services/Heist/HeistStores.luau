--!strict
-- HeistStores (Cantin, 11/12, jeu public ; Features.RefusedHitNoFx / RefusedHitNoFxDev, Shared/RefusedHit) : à chaque pas
-- de StoreHeistService (0,1 s), les magasins PNJ du braquage en cours de chaque joueur, publiés dans son attribut
-- RefusedHit.HeistStoresAttribute (liste triée, séparée par RefusedHit.Separator ; retiré quand elle est vide). Même règle
-- que otherHeist de StoreHeistService (« un seul braquage à la fois », Balance.Heist.OneAtATimeMessage) : un magasin
-- ouvert dont il a cassé la vitrine (Breaker) et qui n'est pas fermé pour lui (Locked), plus le magasin de l'objet PNJ
-- qu'il porte (« ? » si ce magasin est inconnu : tous les autres sont refusés, comme otherHeist). Son client sait ainsi
-- qu'un coup sur la vitrine d'un magasin absent de la liste, quand elle n'est pas vide, sera refusé : il n'en joue pas
-- l'impact (HitController). La règle elle-même reste dans StoreHeistService, inchangée.
-- Interrupteur coupé : attribut retiré, rien d'autre.
-- Audit 13/12 n° 9 (Features.HeistGreedyFix / …Dev, lu à chaque appel d'Ids, comme otherHeist) : un magasin dont le chrono
-- est fini (ChronoOver) n'en fait plus partie, même resté ouvert pour un autre joueur dedans. Coupé : comme avant.
-- 22/12 (Features.HeistFixes2212 / …Dev, lu à chaque appel d'Ids) : un magasin dont il est sorti librement
-- (HeistStores.IsOut, StoreReentryFree) n'en fait plus partie, comme otherHeist depuis le 16/12. Coupé : comme avant.
--
-- API (serveur) :
--   HeistStores.Ids(player, stores, payload) -> { string }   magasins de son braquage en cours (non triés, doublons possibles)
--   HeistStores.Publish(stores, getPayload)                  pour chaque joueur présent ; sans yield
--   HeistStores.IsOut = (store, player) -> boolean            posé par StoreHeistService ; absent : personne n'est sorti

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RefusedHit = require(ReplicatedStorage.Shared.RefusedHit)
local LiveFeatures = require(ReplicatedStorage.Shared.LiveFeatures)

-- Ce qui est lu d'un magasin de StoreHeistService (ChronoOver absent : chrono pas fini).
export type StoreLike = { Id: string, Open: boolean, Breaker: Player?, Locked: { [Player]: any }, ChronoOver: boolean? }

local UNKNOWN_STORE = "?" -- même repli qu'otherHeist

local HeistStores = {}

HeistStores.IsOut = nil :: ((store: any, player: Player) -> boolean)?

function HeistStores.Ids(player: Player, stores: { [any]: StoreLike }, payload: any): { string }
	local ids: { string } = {}
	local chronoRule = LiveFeatures.On("HeistGreedyFix") -- audit 13/12 n° 9
	local isOut = if LiveFeatures.On("HeistFixes2212") then HeistStores.IsOut else nil -- 22/12
	for _, store in stores do
		if store.Open and store.Breaker == player and not store.Locked[player] and not (chronoRule and store.ChronoOver == true)
			and not (isOut ~= nil and isOut(store, player))
		then
			table.insert(ids, store.Id)
		end
	end
	if type(payload) == "table" and payload.Kind == "NPCItem" then
		table.insert(ids, if type(payload.StoreId) == "string" then payload.StoreId else UNKNOWN_STORE)
	end
	return ids
end

function HeistStores.Publish(stores: { [any]: StoreLike }, getPayload: (Player) -> any)
	local on = RefusedHit.on()
	local name = RefusedHit.HeistStoresAttribute
	for _, player in Players:GetPlayers() do
		local value: string? = nil
		if on then
			local ok, payload = pcall(getPayload, player)
			value = RefusedHit.encodeStores(HeistStores.Ids(player, stores, if ok then payload else nil))
		end
		if player:GetAttribute(name) ~= value then
			player:SetAttribute(name, value)
		end
	end
end

return HeistStores

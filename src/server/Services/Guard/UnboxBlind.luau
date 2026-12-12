--!strict
-- Guard/UnboxBlind (serveur, 12/12 ; liaison L-806) : module d'aide de GuardService (sous-dossier : le Loader ne le démarre
-- pas). Interrupteur Features.GuardBlindDuringUnbox (PROD) / GuardBlindDuringUnboxDev (DEV et TEST), lu à chaque appel
-- (Guard/Switch, Config/LiveFeatures.Hot). Décision seulement : GuardService arrête le vigile (_UnboxBlindStop).
--
-- Clément (12/12) : « quand on ouvre une boîte, le pirate ne doit pas nous attendre pour nous attraper. Il doit passer comme
-- s'il ne nous voyait pas quand on est en ouverture de boîte. Mais après l'ouverture de boîte, il peut nous attraper. »
-- « En ouverture » = l'attribut RevealProtected du Player (Shared/ShelfOpenState.ProtectedAttribute, posé par
-- StoreHeistService du lancement de l'ouverture, crochetage compris, jusqu'à l'objet en main ; lu sans require, comme
-- GuardService). Le contrôle de _AlertTick ne le compte déjà plus (ni jauge, ni « ! », ni repérage, vague 62) ; restait le
-- vigile de ronde qui le suivait (Guard/Notice : trot, course de Guard/StoreRun) ou le cherchait (recherche de
-- GuardLostSearch) : il allait jusqu'à sa dernière place vue, donc à côté de lui, et l'attendait. Allumé : ce joueur-là est
-- lâché sur-le-champ (Target), le vigile reprend sa ronde. Poursuite déjà en cours (Wait, Chase) : hors de ce module.
--
-- API :
--   UnboxBlind.On() -> boolean
--   UnboxBlind.Hidden(player) -> boolean                    interrupteur allumé et `player` en ouverture
--   UnboxBlind.Target(notice, inspection, runState) -> Player?
--       le joueur que ce vigile suit (Guard/Notice, phase ≠ Idle : rec.target) ou cherche (Guard/Inspect, recherche en
--       cours : runState.searchPlayer, comme GuardService._ExitStop), s'il est en ouverture ; sinon nil

local Switch = require(script.Parent.Switch) :: any

local SWITCH = "GuardBlindDuringUnbox"
local PROTECTED = "RevealProtected" -- Shared/ShelfOpenState.ProtectedAttribute

local UnboxBlind = {}

function UnboxBlind.On(): boolean
	return Switch.On(SWITCH)
end

function UnboxBlind.Hidden(player: any): boolean
	if player == nil or not UnboxBlind.On() then
		return false
	end
	local ok, value = pcall(function(): any
		return player:GetAttribute(PROTECTED)
	end)
	return ok and value == true
end

function UnboxBlind.Target(notice: any, inspection: any, runState: any): Player?
	local player: any = nil
	if notice ~= nil and notice.phase ~= "Idle" then
		player = notice.target
	elseif inspection ~= nil and inspection.phase ~= "Idle" and inspection.search == true and runState ~= nil then
		player = runState.searchPlayer
	end
	return if UnboxBlind.Hidden(player) then player else nil
end

return UnboxBlind

--!strict
-- Guard/StoreRun (serveur, Cantin 08/12) : module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas).
-- Le vigile de ronde d'un magasin de jour qui a repéré un joueur (Guard/Notice, avec GuardAlert et StoreStealth).
--   1. Features.GuardLostSearch (PROD) / GuardLostSearchDev (DEV et TEST), valeurs Config/Guards.Search (Cantin : « il
--      faudrait qu'il me suive encore un petit peu, et qu'au bout d'un moment il arrête si vraiment il ne me trouve
--      plus […] qu'il coure jusqu'à me voir finalement ») : perdu de vue Search.LoseTime s, il court jusqu'au dernier
--      endroit vu (une seule destination, Guard/Inspect en mode recherche) ; revu, il reprend aussitôt ; sinon il cherche
--      sur place et abandonne après Search.GiveUpTime s.
--   2. Features.GuardStoreCatch (PROD) / GuardStoreCatchDev (DEV et TEST), valeurs Config/Guards.StoreCatch (Cantin : « il
--      doit courir direct et essayer de nous choper. S'il t'attrape, ça te fait sortir du magasin, comme s'il
--      t'attrapait avec l'objet ») : joueur repéré sans objet, il court droit sur lui à sa vitesse de poursuite (Speed)
--      et l'attrape au contact (Contact : la règle de la poursuite), capture de GuardService (ragdoll, sortie du magasin).
-- Calculs et relevé seulement : GuardService déplace le vigile et décide la capture (_NoticeStep, _StoreRunCatch).
--
-- API :
--   StoreRun.SearchOn() -> boolean ; StoreRun.CatchOn() -> boolean
--   StoreRun.Search() -> table (Config/Guards.Search) ; StoreRun.Catch() -> table (Config/Guards.StoreCatch)
--   StoreRun.Speed(trot, base, walk) -> number        max(trot, base, walk) + StoreCatch.ExtraSpeed
--   StoreRun.Contact(state, seenAt, thief, front, side, now) -> (boolean, string, number)
--       `state` : une table par vigile (relevé du pas d'avant) ; touché de face (portée `front`, CatchReach.InRange : à
--       plat et en hauteur) ou corps balayé depuis le pas d'avant (Shared/ChaseClose.Touch, portée d'épaule `side`) ;
--       rend aussi la façon (« contact » ou « croisé ») et la distance à plat. Le mur se teste dans GuardService.
--   StoreRun.SideReach(state, model, front) -> number portée d'épaule du corps de ce vigile (demi-largeur gardée)
--   StoreRun.Forget(state)                            nouvelle course : plus de relevé d'avant
--   StoreRun.Log(prefix, message)                     relevé temporaire, en Studio seulement (préfixes [VigieRecherche],
--                                                     [VigieCourse]) ; rien dans les jeux publiés

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = (ReplicatedStorage :: any).Shared
local Guards = require(Shared.Config.Guards) :: any
local CatchReach = require(Shared.CatchReach) :: any
local ChaseClose = require(Shared.ChaseClose) :: any
local Switch = require(script.Parent.Switch) :: any

local SEARCH_SWITCH = "GuardLostSearch"
local CATCH_SWITCH = "GuardStoreCatch"
local MEMORY = 0.25 -- relevé du pas d'avant gardé ce temps au plus (s), comme GuardService._LawCross

local IS_STUDIO = (function(): boolean
	local ok, studio = pcall(function(): boolean
		return RunService:IsStudio()
	end)
	return ok and studio == true
end)()

local StoreRun = {}

local function positive(value: any): boolean
	return type(value) == "number" and value == value and value > 0 and value < math.huge
end

function StoreRun.Search(): any
	return Guards.Search
end

function StoreRun.Catch(): any
	return Guards.StoreCatch
end

function StoreRun.SearchOn(): boolean
	return type(Guards.Search) == "table" and Switch.On(SEARCH_SWITCH) == true
end

function StoreRun.CatchOn(): boolean
	return type(Guards.StoreCatch) == "table" and Switch.On(CATCH_SWITCH) == true
end

function StoreRun.Speed(trot: number, base: number, walk: number): number
	local speed = 0
	for _, value in { trot, base, walk } do
		if positive(value) and value > speed then
			speed = value
		end
	end
	local c = Guards.StoreCatch
	local extra = if type(c) == "table" and positive(c.ExtraSpeed) then c.ExtraSpeed else 0
	return speed + extra
end

-- Portée d'épaule du corps de ce vigile (Shared/ChaseClose.SideReach : sa demi-largeur, bras compris, + celle du joueur),
-- demi-largeur gardée dans `state`.
function StoreRun.SideReach(state: any, model: Instance, front: number): number
	local half = state.half
	if type(half) ~= "number" then
		half = ChaseClose.HalfWidth(model)
		state.half = half
	end
	return ChaseClose.SideReach(half, front)
end

function StoreRun.Forget(state: any)
	state.before = nil
	state.beforeAt = nil
end

function StoreRun.Contact(state: any, seenAt: Vector3, thief: Vector3, front: number, side: number, now: number): (boolean, string, number)
	local offset = Vector3.new(thief.X - seenAt.X, 0, thief.Z - seenAt.Z)
	local before: Vector3?, beforeAt: number? = state.before, state.beforeAt
	state.before, state.beforeAt = offset, now
	local distance = offset.Magnitude
	if CatchReach.InRange(seenAt, thief, front) then
		return true, "contact", distance
	end
	if before == nil or beforeAt == nil or now - beforeAt > MEMORY or now < beforeAt then
		return false, "", distance
	end
	-- Corps balayé entre les deux pas (cercle de face, épaule sur le côté), au même étage.
	if ChaseClose.Touch(before, offset, front, side) == true and CatchReach.InRange(seenAt, thief, math.huge) then
		return true, "croisé", distance
	end
	return false, "", distance
end

function StoreRun.Log(prefix: string, message: string)
	if IS_STUDIO then
		print(`{prefix} {message}`)
	end
end

return StoreRun

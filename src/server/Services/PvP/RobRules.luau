--!strict
-- PvP/RobRules (Cantin 11/12) : voleur de la boutique d'un AUTRE joueur frappé par tous, derrière l'interrupteur
-- Features.ThiefHitByAnyone / ThiefHitByAnyoneDev (lu à chaque appel : Config/LiveFeatures.Hot). Module d'aide, dans un
-- sous-dossier de Services : le Loader ne le charge pas comme un service. Il ne requiert aucun service : BatService le
-- lit, PvPService y branche ce qu'il sait (points d'accroche plus bas). Absent (faux arbre d'un banc ancien) ou point
-- d'accroche pas branché : la règle est coupée, comme avant.
--
-- Le voleur qui porte l'objet d'un vrai joueur et qui est sorti de la boutique volée (LooseThief) se frappe par n'importe
-- qui, zone safe comprise ; frappé par un autre que le propriétaire, l'objet tombe au sol (CarryService.DropStolen) ;
-- l'objet volé au sol se ramasse aussi en zone safe (StolenGrabAnywhere). Frappé par le propriétaire : comme avant.
--
-- API (serveur, sans yield) :
--   RobRules.HitOn() -> boolean           règle allumée sur ce serveur
--   RobRules.LooseThief(target) -> boolean   règle allumée et `target` voleur d'un joueur, sorti de la boutique volée
--   RobRules.StolenGrabAnywhere(payload) -> boolean   règle allumée et `payload` un objet volé à un vrai joueur
-- Points d'accroche, remplacés par PvPService (false par défaut) :
--   RobRules.IsOutsideRobbedShop(target) -> boolean
--   RobRules.Recover(owner, dropId) -> boolean   le propriétaire ramasse son objet volé au sol : il retourne sur son
--       présentoir (true) ; false : ce n'est pas le sien, ramassage normal (BatService.GrabDropped)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RobRules = {}

local function load(name: string): any
	local ok, result = pcall(function(): any
		local module = (ReplicatedStorage :: any).Shared.Config:FindFirstChild(name)
		return if module ~= nil and module:IsA("ModuleScript") then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end
local Features: any = load("Features")
local ids: any = load("ProductIds")
local IN_DEV_GAME = ids ~= nil and ids.IsDev == true

function RobRules.HitOn(): boolean
	local features = Features
	return features ~= nil
		and (features.ThiefHitByAnyone == true or (IN_DEV_GAME and features.ThiefHitByAnyoneDev == true))
end

function RobRules.IsOutsideRobbedShop(_target: Player): boolean
	return false
end

function RobRules.Recover(_owner: Player, _dropId: string): boolean
	return false
end

function RobRules.LooseThief(target: Player): boolean
	if not RobRules.HitOn() then
		return false
	end
	local ok, value = pcall(RobRules.IsOutsideRobbedShop, target) -- une erreur compte pour false (comme avant)
	return ok and value == true
end

function RobRules.StolenGrabAnywhere(payload: any): boolean
	return RobRules.HitOn()
		and type(payload) == "table"
		and payload.Kind == "PlayerItem"
		and type(payload.VictimUserId) == "number"
		and payload.VictimUserId > 0 -- 0 : le bot (règle coupée pour lui)
end

return RobRules

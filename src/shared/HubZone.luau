--!strict
-- HubZone (L-165, vague 50, a160) : calculs communs au serveur (HubService) et au client (HubController) pour
-- les zones du hub (cadeau, noob « invite un ami »), le bonus d'amis et les étiquettes BB_ZoneLabel. Valeurs :
-- Config/Hub. Sans état et sans service : testé hors Studio.
--
--   HubZone.contains(cframe, size, position, margin) -> boolean
--       position dans la boîte de la pièce Zone (cframe, size), élargie de margin à l'horizontale ; en hauteur,
--       de Hub.ZoneBelow (+ margin) sous son bas à Hub.ZoneAbove (+ margin) au-dessus de son haut.
--   HubZone.step(wasInside, cframe, size, position?) -> (inside, entered)
--       Entrée sans marge, sortie au-delà de Hub.ExitMargin ; position nil (pas de personnage vivant) = dehors.
--       entered = true seulement au passage de dehors à dedans (une fois par entrée).
--   HubZone.friendBonus(count) -> number
--       Bonus de revenus en fraction pour `count` amis présents : min(count, MaxFriends) × PerFriend.
--   HubZone.labelText(key) -> string?
--       Texte anglais de LabelKey (Hub.Labels), nil pour une clé inconnue ou qui n'est pas un texte. L-647 : auras
--       retirées (Config/AuraMerge.On, relu à chaque appel), Hub.AurasRemovedLabels passe avant (AuraShop : « TRAILS »).

local Hub = require(script.Parent:WaitForChild("Config"):WaitForChild("Hub"))

local HubZone = {}

function HubZone.contains(cframe: CFrame, size: Vector3, position: Vector3, margin: number): boolean
	local p = cframe:PointToObjectSpace(position)
	if math.abs(p.X) > size.X / 2 + margin or math.abs(p.Z) > size.Z / 2 + margin then
		return false
	end
	return p.Y >= -size.Y / 2 - Hub.ZoneBelow - margin and p.Y <= size.Y / 2 + Hub.ZoneAbove + margin
end

function HubZone.step(wasInside: boolean, cframe: CFrame, size: Vector3, position: Vector3?): (boolean, boolean)
	if position == nil then
		return false, false
	end
	if wasInside then
		return HubZone.contains(cframe, size, position, Hub.ExitMargin), false
	end
	local inside = HubZone.contains(cframe, size, position, 0)
	return inside, inside
end

function HubZone.friendBonus(count: number): number
	if type(count) ~= "number" or count ~= count or count <= 0 then
		return 0
	end
	return math.min(math.floor(count), Hub.FriendBonus.MaxFriends) * Hub.FriendBonus.PerFriend
end

-- L-647 : Config/AuraMerge, cherché au premier besoin ; absent (bancs à liste de modules fixe) : étiquettes d'avant.
local auraMergeModule: any = nil
local function aurasRemoved(): boolean
	if auraMergeModule == nil then
		local ok, result = pcall(function(): any
			local module = script.Parent:WaitForChild("Config"):FindFirstChild("AuraMerge")
			return if module ~= nil then (require :: any)(module) else nil
		end)
		auraMergeModule = if ok and type(result) == "table" then result else false
	end
	return auraMergeModule ~= false and auraMergeModule.On() == true
end

function HubZone.labelText(key: any): string?
	if type(key) ~= "string" then
		return nil
	end
	-- L-647 : auras retirées, le texte de Hub.AurasRemovedLabels (« TRAILS ») passe avant celui de Labels.
	local removed = Hub.AurasRemovedLabels[key]
	if removed ~= nil and aurasRemoved() then
		return removed
	end
	return Hub.Labels[key]
end

return HubZone

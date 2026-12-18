--!nocheck
-- Banc perf3, partie « portage » (Cantin 18/12, perf phase 3, Features.CarryVisualOutside / …Dev) : vrai CarryService
-- sur le faux Roblox d'a202 (comme carrynotlost). Allumé : le CarryVisual porté n'est plus dans le personnage mais dans
-- Workspace/CarryVisuals/<UserId> (attribut CarrierUserId), toujours soudé à la tête ; la boîte du personnage ne le
-- contient pas ; Shared/CarryVisualFind le retrouve ; dossier retiré au dépôt (Consume), à la chute au sol, à la mort et
-- au départ. Coupé (P3_PASS = "off") : dans le personnage, comme avant. Attentes en littéraux.
local ON = P3_PASS ~= "off"
startAll(true)
local Features = sharedModule("Config/Features")
local Find = sharedModule("CarryVisualFind")
if Players.GetPlayerFromCharacter == nil then -- absent du faux Roblox : même règle que Roblox
	function Players.GetPlayerFromCharacter(_, character)
		for _, p in Players:GetPlayers() do
			if p.Character == character then
				return p
			end
		end
		return nil
	end
end
local A = player("Alice", Vector3.new(40, 3, 50))
flush()
local function payload(rarity)
	return { Kind = "NPCItem", ItemId = "Z1_ChocolatDeDubai", Rarity = rarity, Zone = 1, StoreId = "Truck_P3", SlotId = "Truck_P3/01", Luck = 1 }
end
local function slot(p)
	local folder = Workspace:FindFirstChild("CarryVisuals")
	return if folder then folder:FindFirstChild(tostring(p.UserId)) else nil
end
local function weldedToHead(model, character)
	for _, d in model:GetDescendants() do
		if d.Name == "CarryWeld" and d.Part0 == character:FindFirstChild("Head") then
			return true
		end
	end
	return false
end

section("0. Réglages (" .. P3_PASS .. ")")
check(Features.CarryVisualOutside == ON and Features.CarryVisualOutsideDev == ON, "0a CarryVisualOutside et …Dev = " .. tostring(ON))
check(type(Find) == "table" and type(Find.Find) == "function", "0b Shared/CarryVisualFind présent")

section("1. Prise")
local character = A.Character
local boxBefore = character:GetExtentsSize()
check(Carry.StartCarry(A, payload("Common")) == true, "1a portage commencé")
flush()
local inside = character:FindFirstChild("CarryVisual")
local visual = Find.Find(character)
check(visual ~= nil and visual.Name == "CarryVisual", "1b CarryVisualFind trouve le modèle porté")
check(visual ~= nil and weldedToHead(visual, character), "1c toujours soudé à la tête (CarryWeld)")
check(visual ~= nil and hasTag(visual, "CarriedItem"), "1d tag CarriedItem gardé")
if ON then
	check(inside == nil, "1e allumé : rien dans le personnage")
	check(visual ~= nil and visual.Parent == slot(A), "1f allumé : dans Workspace/CarryVisuals/<UserId>")
	check(visual ~= nil and visual:GetAttribute("CarrierUserId") == A.UserId, "1g allumé : attribut CarrierUserId")
	local boxAfter = character:GetExtentsSize()
	check(math.abs(boxAfter.Y - boxBefore.Y) < 1e-6, "1h allumé : boîte du personnage inchangée (" .. boxBefore.Y .. " → " .. boxAfter.Y .. ")")
else
	check(inside ~= nil and inside == visual, "1e coupé : dans le personnage, comme avant")
	check(slot(A) == nil, "1f coupé : aucun dossier CarryVisuals/<UserId>")
end

section("2. Fin du portage : dépôt, chute, mort, départ")
Carry.Consume(A, "Banc")
flush()
check(visual.Parent == nil and slot(A) == nil and Find.Find(character) == nil, "2a dépôt (Consume) : modèle et dossier retirés")
check(Carry.StartCarry(A, payload("Common")) == true, "2b deuxième portage")
flush()
local v2 = Find.Find(character)
local dropId = Carry.Drop(A, Vector3.new(40, 0, 50))
flush()
check(dropId ~= nil and v2 ~= nil and v2.Parent == nil and slot(A) == nil and not Carry.IsCarrying(A), "2c chute au sol (Drop) : modèle et dossier retirés")
if Carry.IsCarrying(A) then
	Carry.Consume(A, "Banc")
	flush()
end
check(Carry.StartCarry(A, payload("Common")) == true, "2d troisième portage")
flush()
local v3 = Find.Find(character)
character:FindFirstChildOfClass("Humanoid").Died:Fire()
flush()
check(v3 ~= nil and v3.Parent == nil and slot(A) == nil and not Carry.IsCarrying(A), "2e mort : modèle et dossier retirés")
local B = player("Bob", Vector3.new(60, 3, 50))
flush()
check(Carry.StartCarry(B, payload("Common")) == true, "2f Bob porte")
flush()
local v4 = Find.Find(B.Character)
leave(B)
check(v4 ~= nil and v4.Parent == nil and slot(B) == nil, "2g départ : modèle et dossier retirés")
summary("banc perf3 portage " .. P3_PASS)

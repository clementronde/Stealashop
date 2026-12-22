--!nocheck
-- Banc prendre, partie « tete » (L-989) : vrai CarryService (faux Roblox d'a202, comme perf3) : demi-tour fixe de l'objet sur
-- la tête, pour tous ; coupé, sens d'avant. Attentes en littéraux.
local ON = PR_PASS ~= "off"
startAll(true)
local Find = sharedModule("CarryVisualFind")
if Players.GetPlayerFromCharacter == nil then
	function Players.GetPlayerFromCharacter(_, character)
		for _, p in Players:GetPlayers() do
			if p.Character == character then return p end
		end
		return nil
	end
end
local A = player("Alice", Vector3.new(40, 3, 50))
flush()
section("Tête (" .. PR_PASS .. ")")
check(Carry.StartCarry(A, { Kind = "NPCItem", ItemId = "Z1_ChocolatDeDubai", Rarity = "Common", Zone = 1, StoreId = "Truck_P3", SlotId = "Truck_P3/01", Luck = 1 }) == true, "T1 portage commencé")
flush()
local visual = Find.Find(A.Character)
local head = A.Character:FindFirstChild("Head")
local weld
for _, d in visual:GetDescendants() do
	if d.Name == "CarryWeld" then weld = d end
end
local facing = visual:GetPivot().LookVector:Dot(head.CFrame.LookVector)
check(math.abs(facing - (if ON then -1 else 1)) < 1e-6, "T2 face de l'objet : " .. (if ON then "vers l'arrière du porteur" else "comme avant, vers l'avant") .. " (" .. facing .. ")")
local grip = head.CFrame:Inverse() * (weld.Part1.CFrame * weld.C1)
check(math.abs(grip.Position.X) < 1e-6 and math.abs(grip.Position.Z) < 1e-6, "T3 toujours centré sur la tête")
check(math.abs(grip.Position.Y - (head.Size.Y / 2 + 0.25)) < 1e-6, "T4 toujours à 0,25 stud au-dessus de la tête")
check((weld.C0.Position - grip.Position).Magnitude < 1e-6, "T5 soudure et pose d'accord (aucun déplacement du porteur)")
summary("banc prendre tete " .. PR_PASS)

-- scenes2412, passe « colis » : un joueur en scène (attribut CutsceneSafe, posé par CutsceneService : voir les autres passes) ouvre un
-- colis de rayon avec un client modifié. Harnais du banc gracefilm (vrais StoreHeistService, WindowService, CarryService, GuardService).
-- Collé après les aides de tests.a249.luau et tests.luau d'a193.
local step0 = BEFORE_FRAME
BEFORE_FRAME = function(dt) -- les vigiles de ronde sont tenus loin : ce n'est pas eux qu'on essaie
	step0(dt)
	local active = Workspace:FindFirstChild("ActiveGuards")
	for _, model in if active then active:GetChildren() else {} do
		local root = model:FindFirstChild("HumanoidRootPart")
		if root then
			root.CFrame = CFrame.new(-900, root.Position.Y, -900)
		end
	end
end
local P = thief(speedFor(40))
ensureOpen(P, STORE_A)
local box = shelfBoxes(STORE_A)[1]
local slot = box:GetAttribute("SlotId")
local at = box:GetPivot().Position
local center = STORE_A:FindFirstChild("Bounds").Position
place(P, Vector3.new(at.X, rootOf(P).Position.Y, at.Z + (if at.Z > center.Z then -3 else 3)), Vector3.new(0, 0, 1))
advance(0.3)
local function reveals()
	local n = 0
	for _, e in REMOTE_LOG do
		n += if e.name == "RevealStarted" then 1 else 0
	end
	return n
end
local function open()
	fireAs(P, "OpenShelfBox", slot, "Begin")
	flush()
	advance(1.2)
	fireAs(P, "OpenShelfBox", slot, "End")
	flush()
	advance(0.3)
end
P:SetAttribute("CutsceneSafe", true)
open()
check(reveals() == 0 and P:GetAttribute("RevealProtected") == nil and box.Parent ~= nil, "en scène : le colis ne s'ouvre pas, il reste fermé sur son rayon")
fireAs(P, "GrabItem", slot, "Begin")
flush()
check(Carry.IsCarrying(P) == false, "ni prise au rayon")
P:SetAttribute("CutsceneSafe", nil)
open()
check(reveals() >= 1, "la scène finie, le même geste l'ouvre")
summary()

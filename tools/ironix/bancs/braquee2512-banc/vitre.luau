---------------------------------------------------------------- braquee2512, point 4 chez le joueur : vitre trouée pendant un braquage
-- Après le monde du banc l953casse, comme ouvriers2212 (client) : pas d'ouvriers tant que la boutique est ouverte au vol.
local ON = SMASH_PASS == "vitre"
section(SMASH_PASS)
Methods.GetPivot = Methods.GetPivot or function(self) return self.CFrame end
do
	local g = requireModule(probe, "client")
	local before = g.GetService
	g.GetService = function(self, name)
		return if name == "UserInputService" then { PreferredInput = Enum.PreferredInput.KeyboardAndMouse } else before(self, name)
	end
end
local repairModule = moduleScript(controllers, "WindowRepairController", "client/Controllers/WindowRepairController.luau")
local PREFIX = "StoreSmash_Repair_"
local function working()
	for _, child in Workspace:GetChildren() do
		if string.sub(child.Name, 1, #PREFIX) == PREFIX then
			return true
		end
	end
	return false
end
local plot = make("Model", { Name = "PLOT_Shop_01" }, folder(Workspace, "Hub"))
part(plot, "Bounds", Vector3.new(64, 36, 80), Vector3.new(0, 18, 160), { Transparency = 1, CanCollide = false })
part(make("Model", { Name = "PlotDoor" }, plot), "Window", Vector3.new(18, 10.5, 0.6), Vector3.new(0, 5.9, 120), { Transparency = 0.5 })
local pane = part(folder(plot, "Stage_1"), "Pane_FR", Vector3.new(20, 14, 0.3), Vector3.new(20, 8, 120.4))
addTag(plot, "PlayerPlot")
local net = shared("Net/Net", "server").Server
requireModule(repairModule, "client").Start()
camera.CFrame = CFrame.new(0, 10, 70)
advance(0.2)
local function hole()
	net.GlassThrow:FireAll("Hole", pane, Vector3.new(20, 8, 120.4), Vector3.new(0, 0, -1), nil, nil, true)
	advance(2)
end
plot:SetAttribute("StealOpen", true)
hole()
check(working() == not ON, if ON then "voleurs dans la boutique : pas d'ouvriers pour la vitre" else "coupé : ouvriers, comme avant")
advance(6)
plot:SetAttribute("StealOpen", nil)
hole()
check(working(), "braquage fini : ouvriers")
advance(6)
check(not working(), "et ils repartent")
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

---------------------------------------------------------------- vitrine2112 : ouvriers à la réparation
-- Après le monde du banc l953casse (faux Roblox d'a53, magasin STORE_Z1_Banc). Vrai WindowRepairController, vrais Nuage,
-- Ouvriers et Cadence de Clément. ouvriers : 5 s d'ouvriers visibles, puis plus rien ; trop loin ou trop tard : rien.
-- ouvrierscoupe : NpcCatchWorkers coupé, rien du tout.
local ON = SMASH_PASS == "ouvriers"
section(SMASH_PASS)
local repairModule = moduleScript(controllers, "WindowRepairController", "client/Controllers/WindowRepairController.luau")
local NAME = "StoreSmash_Repair_STORE_Z1_Banc"
local function scene()
	return Workspace:FindFirstChild(NAME)
end
local function visibleWorkers()
	local count = 0
	for _, name in { "CharpentierBabord", "CharpentierTribord" } do
		local group = scene() and scene():FindFirstChild(name)
		for _, p in (if group then group:GetChildren() else {}) do
			if p.Transparency < 1 then
				count += 1
			end
		end
	end
	return count
end
do -- 22/12 : UserInputService et les remotes, lus par WindowRepairController, absents du faux Roblox d'a53
	local g = requireModule(probe, "client")
	local before = g.GetService
	g.GetService = function(self, name)
		return if name == "UserInputService" then { PreferredInput = Enum.PreferredInput.KeyboardAndMouse } else before(self, name)
	end
	shared("Net/Net", "server")
end
requireModule(repairModule, "client").Start()
advance(0.2)
check(scene() == nil, "O1 rien avant une réparation")
shop:SetAttribute("WindowRepairAt", Workspace:GetServerTimeNow())
local best = 0
for _ = 1, 24 do
	advance(0.1)
	best = math.max(best, visibleWorkers())
end
if ON then
	check(scene() ~= nil and best >= 20, "O2 ouvriers visibles pendant les 2,4 premières secondes (" .. best .. " pièces)")
	advance(2.3)
	check(scene() ~= nil, "O3 encore là à 4,7 s")
	advance(0.5)
	check(scene() == nil, "O4 tout est retiré à 5,2 s")
	check(shop.Window.Transparency == 0.5, "O5 la vitre n'est pas touchée")
	shop:SetAttribute("WindowRepairAt", Workspace:GetServerTimeNow() - 6)
	advance(0.2)
	check(scene() == nil, "O6 appris 6 s après : rien")
	Workspace.CurrentCamera.CFrame = CFrame.new(0, 10, 400)
	shop:SetAttribute("WindowRepairAt", Workspace:GetServerTimeNow())
	advance(0.2)
	check(scene() == nil, "O7 à 380 studs : rien")
else
	check(scene() == nil and best == 0, "O2 coupé : rien")
end
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

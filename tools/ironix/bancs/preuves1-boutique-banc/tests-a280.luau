---------------------------------------------------------------- preuves1-boutique, monde a280 (boutique à étage d'a280/a427)
-- T-318 (P0) : au niveau 6 des présentoirs (étage acheté au niveau 5), DisplayStand_31 et CollectPad_31 apparaissent
-- ensemble (vrais RayonService, ShopStageService), places 32 à 38 cachées ; la construction « Lego » vise le présentoir 31
-- (Shared/ShopBuildPlan.newStands avec Shared/ShopFloor.StandAt, ce que ShopBuildController appelle à l'achat).
-- Mise en place reprise d'a427 (part-scenarios.luau) : Floor_2 au plan livré (L-321), places 31 à 38 et bonus 21 à 24.
-- Attendus en littéraux (numéros de places de L-321). Passe P1B_PASS (coupee / candidate) posée par run.sh.
SOURCES["stub/DisplayService.luau"] = [[
local DisplayService = {}
function DisplayService.GetExtraSlots(player) return FAKE_EXTRA[player] or 0 end
return DisplayService
]]
FAKE_EXTRA = {}
moduleScript(Services, "DisplayService", "stub/DisplayService.luau")

local floor2 = new("Model", "Floor_2", template)
floor2.WorldPivot = T * CFrame.new(0, 22.8, 0)
box("Floor2_A", floor2, T, -32, 22.8, -40, 32, 23.7, 8)
local ROWS = { -33, -23, -13, -3 }
local function place(n, x, z, padX)
	local stand = box(string.format("DisplayStand_%02d", n), floor2, T, x - 2, 23.7, z - 2, x + 2, 26, z + 2)
	new("Attachment", string.format("DisplaySlot_%02d", n), stand).CFrame = CFrame.new(0, 1.3, 0)
	local pad = box(string.format("CollectPad_%02d", n), floor2, T, padX - 2.3, 23.7, z - 2.5, padX + 2.3, 24.3, z + 2.5)
	pad.Transparency = 1
	box("PadBase", pad, T, padX - 2.3, 23.7, z - 2.5, padX + 2.3, 24, z + 2.5)
end
for n = 1, 8 do
	local x = if n % 2 == 1 then -24 else 24
	place(30 + n, x, ROWS[math.ceil(n / 2)], if x < 0 then -19.1 else 19.1)
end
for _, b in { { 21, -9, -30 }, { 22, 9, -30 }, { 23, -9, -16 }, { 24, 9, -16 } } do
	place(b[1], b[2], b[3], if b[2] < 0 then -4.5 else 4.5)
end

local ShopFloor = requireModule(find(Shared, "ShopFloor"), "server")
local Plan = requireModule(find(Shared, "ShopBuildPlan"), "server")
local PlotService = requireModule(PlotModule, "server")
PlotService.Plots = { plot1, plot2 }
local Stage = requireModule(StageModule, "server")
local Rayon = requireModule(RayonModule, "server")
taskLib.spawn(Rayon.Start)
advance(0)

local cleo = new("Player", "Cleo", Players)
rawget(cleo, "_props").UserId = 318
new("PlayerGui", "PlayerGui", cleo)
local function setData(p, level)
	FAKE_DATA[p] = { Upgrades = { DisplaySlots = level, Treadmill = 0, Bench = 0 }, Rebirths = 0, ShopLayout = 1 }
	p:SetAttribute("TreadmillLevel", 0)
	p:SetAttribute("BenchLevel", 0)
	p:SetAttribute("DisplaySlotsLevel", level)
	advance(0)
end
local function shown(part)
	return part ~= nil and part.Transparency < 1 and part.CanCollide
end
local function hidden(part)
	return part ~= nil and part.Transparency == 1 and not part.CanCollide and not part.CanQuery
end
local function places(copy, numbers, visible)
	for _, n in numbers do
		local stand = copy:FindFirstChild(string.format("DisplayStand_%02d", n))
		local pad = copy:FindFirstChild(string.format("CollectPad_%02d", n))
		local base = pad and pad:FindFirstChild("PadBase")
		local ok = if visible then shown(stand) and shown(base) else hidden(stand) and hidden(base)
		if not ok then
			return false
		end
	end
	return true
end

print(`\nT-318 passe {P1B_PASS}`)
-- Construction visée à l'achat du niveau 6 (ShopBuildController.onLevel → ShopBuildPlan.newStands(StartSlots 4, 5, 6,
-- StandAt avec 8 places d'étage)) : le présentoir 31, et lui seul.
do
	local function at8(level)
		return ShopFloor.StandAt(level, 8)
	end
	local built = Plan.newStands(4, 5, 6, at8)
	check(#built == 1 and built[1] == 31, `T-318 achat 5 → 6 : la construction vise DisplayStand_31 et lui seul ({table.concat(built, ", ")})`)
	check(ShopFloor.StandAt(6, 8) == 31 and ShopFloor.StandAt(7, 8) == 32 and ShopFloor.StandAt(5, 8) == nil, "T-318 niveau 6 → 31, niveau 7 → 32, niveau 5 (étage) → aucun présentoir")
	check(ShopFloor.NextSlot(6, 8) == 32, "T-318 après le niveau 6, prochain présentoir verrouillé : 32 (panneau)")
end

setData(cleo, 4)
PlotService.Assign(cleo, plot2)
advance(0.1)
setData(cleo, 5)
advance(0.1)
local copy = Stage.EnsureFloor(plot2)
check(copy ~= nil and copy.Parent == plot2, "T-318 étage acheté (niveau 5) : Floor_2 dans la boutique")
if copy then
	check(places(copy, { 31, 32, 33, 34, 35, 36, 37, 38 }, false), "T-318 niveau 5 : DisplayStand_31 à _38 et leurs CollectPad cachés")
	setData(cleo, 6)
	local stand31 = copy:FindFirstChild("DisplayStand_31")
	local pad31 = copy:FindFirstChild("CollectPad_31")
	check(shown(stand31), "T-318 niveau 6 : DisplayStand_31 montré (visible et solide)")
	check(pad31 ~= nil and shown(pad31:FindFirstChild("PadBase")), "T-318 niveau 6 : CollectPad_31 (sa PadBase) apparaît avec lui")
	check(places(copy, { 32, 33, 34, 35, 36, 37, 38 }, false), "T-318 niveau 6 : places 32 à 38 (socles et plaques) cachées")
	check(stand31 and stand31:FindFirstChild("DisplaySlot_31") ~= nil, "T-318 niveau 6 : DisplaySlot_31 présent (l'objet peut s'y poser)")
	setData(cleo, 7)
	check(places(copy, { 31, 32 }, true) and places(copy, { 33, 34, 35, 36, 37, 38 }, false), "T-318 niveau 7 : 31 et 32 montrés, 33 à 38 cachés")
end

summary()

-- L-723 / T-680 (10/12) : lampe à thème posée par Clément (TOOL_Guard_Flashlight : lanterne, HitPoint décalé) dans le modèle du vigile.
-- Collé après les aides du harnais d l616 (assemble.sh du banc l616, scénario « lampe » : GuardFlashlight allumé).
--   gardee    la lampe du modèle est gardée (pas de copie du jeu, pas de lampe grise), le faisceau part de HitPoint
--             (décalé, lanterne), au repos ; Unequip laisse la lampe de Clément
--   sanshp    lampe sans HitPoint : repli silencieux sur le bout avant de Handle, faisceau quand même
--   sanslampe pas de lampe dans le modèle : lampe du code posée comme avant
local Guard = serverModule("GuardService")
local Flash = sharedModule("Config/Guards").Flashlight
local SC = SCN_THEME
section("lampe à thème : " .. SC)

local OFF = CFrame.new(0.7, 0.9, -1.2) -- HitPoint par rapport à Handle (lanterne : lentille en haut à droite, devant)
local HANDLE_AT = CFrame.new(0, -0.3, -0.2) -- Handle par rapport à la main au repos

local function build(withLamp, withHitPoint)
	local rig = make("Model", { Name = "RigTheme" }, Workspace)
	local base = CFrame.new(200, 5, 200)
	local rroot = make("Part", { Name = "HumanoidRootPart", Anchored = true, Size = Vector3.new(2, 2, 1), CFrame = base }, rig)
	local function limb(name, parent, c0, c1, size)
		local part = make("Part", { Name = name, Size = size, CFrame = parent.CFrame * c0 * c1:Inverse() }, rig)
		make("Motor6D", { Name = name .. "Joint", Part0 = parent, Part1 = part, C0 = c0, C1 = c1 }, part)
		return part
	end
	local lower = limb("LowerTorso", rroot, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.2, 0), Vector3.new(2, 0.4, 1))
	local upper = limb("UpperTorso", lower, CFrame.new(0, 0.4, 0), CFrame.new(0, -0.8, 0), Vector3.new(2, 1.6, 1))
	local uarm = limb("RightUpperArm", upper, CFrame.new(1, 0.56, 0), CFrame.new(-0.5, 0.4, 0), Vector3.new(1, 1.2, 1))
	local larm = limb("RightLowerArm", uarm, CFrame.new(0, -0.33, 0), CFrame.new(0, 0.26, 0), Vector3.new(1, 1, 1))
	local rhand = limb("RightHand", larm, CFrame.new(0, -0.5, 0), CFrame.new(0, 0.125, 0), Vector3.new(1, 0.3, 1))
	local restHand = rhand.CFrame
	rhand.CFrame = restHand * CFrame.Angles(math.rad(35), 0, 0) * CFrame.new(0, 0, -0.6) -- bras qui balance
	local lamp, handle
	if withLamp then
		lamp = make("Model", { Name = Flash.ModelName }, rig)
		handle = make("Part", { Name = "Handle", Size = Vector3.new(0.4, 0.8, 0.4), CFrame = rhand.CFrame * HANDLE_AT }, lamp)
		lamp.PrimaryPart = handle
		if withHitPoint then
			make("Attachment", { Name = "HitPoint", CFrame = OFF }, handle)
		end
		make("WeldConstraint", { Name = "Soudure", Part0 = rhand, Part1 = handle }, handle)
	end
	return rig, rroot, restHand, lamp, handle, base
end

local rig, rroot, restHand, lamp, handle, base = build(SC ~= "sanslampe", SC == "gardee")
local count0 = #rig:GetDescendants()
local beam = Guard._Flashlight.Equip(rig)
check(beam ~= nil and beam.Parent == rroot, "T1 faisceau posé dans le HumanoidRootPart")
if SC == "sanslampe" then
	local made = rig:FindFirstChild(Flash.ModelName, true)
	check(made ~= nil and made:GetAttribute("CodeFlashlight") == true, "T2 sans lampe livrée : lampe du code posée comme avant")
else
	local lamps = 0
	for _, inst in rig:GetChildren() do
		if inst.Name == Flash.ModelName then
			lamps += 1
		end
	end
	check(lamps == 1 and rig:FindFirstChild(Flash.ModelName) == lamp and lamp:GetAttribute("CodeFlashlight") == nil
		and #rig:GetDescendants() == count0 + 1, "T2 la lampe de Clément est gardée : ni copie du jeu, ni lampe grise, rien d'ajouté sauf le faisceau")
	local got = if beam then beam.Position else Vector3.new(math.huge, 0, 0)
	if SC == "gardee" then
		local expected = base:PointToObjectSpace((restHand * HANDLE_AT * OFF).Position)
		print(string.format("  mesure lampe : faisceau (%.2f, %.2f, %.2f), HitPoint au repos (%.2f, %.2f, %.2f)",
			got.X, got.Y, got.Z, expected.X, expected.Y, expected.Z))
		check((got - expected).Magnitude < 1e-3, "T3 le faisceau part de HitPoint (décalé), au repos, pas à la pose du bras balancé")
		local frontOfHandle = base:PointToObjectSpace((restHand * HANDLE_AT * CFrame.new(0, 0, -handle.Size.Z / 2)).Position)
		check((got - frontOfHandle).Magnitude > 0.8, "T4 pas le bout avant de Handle : la forme de la lampe ne compte pas")
	else
		local fallback = base:PointToObjectSpace((restHand * HANDLE_AT * CFrame.new(0, 0, -handle.Size.Z / 2)).Position)
		check((got - fallback).Magnitude < 1e-3, "T3 sans HitPoint : repli silencieux sur le bout avant de Handle")
	end
	Guard._Flashlight.Unequip(rig)
	check(Guard._Flashlight.Beam(rig) == nil and rig:FindFirstChild(Flash.ModelName) == lamp and lamp.Parent == rig,
		"T5 Unequip retire le faisceau mais laisse la lampe de Clément")
end
rig:Destroy()
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

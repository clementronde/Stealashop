--!nocheck
-- Conducteurs du camion (L-1049) : pour que l'Idle de Clément les fasse bouger, seule leur racine est ancrée ; membres et
-- accessoire restent libres, que le corps ait des Motor6D ou des AnimationConstraint. Vrai TruckEventService, camion posé par
-- la commande admin (rue de camion2312-banc, mise en scène coupée).
section("Conducteurs du camion : Motor6D ou AnimationConstraint")
PLAYED = {} -- conducteurs dont l'Idle est jouée
function Methods.LoadAnimation(self, animation)
	return { IsPlaying = false, Looped = true, Play = function(track) track.IsPlaying = true PLAYED[self.Parent.Parent.Name] = animation.Name end }
end
local JOINTS = { { "Root", "HumanoidRootPart", "LowerTorso" }, { "Waist", "LowerTorso", "UpperTorso" }, { "Neck", "UpperTorso", "Head" }, { "RightShoulder", "UpperTorso", "RightUpperArm" } }
local LIMBS = { "LowerTorso", "UpperTorso", "Head", "RightUpperArm" }

-- Livré comme par Clément : tout ancré. `kind(nom)` : classe de l'articulation ; `Detached` : une pièce reliée à rien.
local function driver(name, kind, hat, idle)
	local rig = make("Model", { Name = name }, TRUCK_ASSET)
	local parts = {}
	local function part(n, parent)
		parts[n] = make("Part", { Name = n, Anchored = true, CanCollide = false, Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(0, 5, -13) }, parent or rig)
		return parts[n]
	end
	rig.PrimaryPart = part("HumanoidRootPart")
	for _, limb in LIMBS do part(limb) end
	part("Handle", make("Accessory", { Name = "Hat" }, rig))
	part("Detached")
	make("Humanoid", { Name = "Humanoid" }, rig)
	local function join(class, n, p0, p1)
		if class == "Motor6D" or class == "Weld" then
			make(class, { Name = n, Part0 = p0, Part1 = p1 }, p1)
		else
			local a0, a1 = make("Attachment", { Name = n .. "RigAttachment" }, p0), make("Attachment", { Name = n .. "RigAttachment" }, p1)
			make(class, { Name = n, Attachment0 = a0, Attachment1 = a1, Enabled = true }, p1)
		end
	end
	for _, j in JOINTS do join(kind(j[1]), j[1], parts[j[2]], parts[j[3]]) end
	join(hat, "HatJoint", parts.Head, parts.Handle)
	if idle then
		make("Animation", { Name = "Idle", AnimationId = "rbxassetid://1" }, make("Folder", { Name = "Animations" }, rig))
	end
end
local function all(class) return function() return class end end
driver("Moteurs", all("Motor6D"), "Weld", true)
driver("Contraintes", all("AnimationConstraint"), "RigidConstraint", true)
driver("Melange", function(n) return if n == "Waist" then "Motor6D" else "AnimationConstraint" end, "RigidConstraint", true)
driver("SansIdle", all("AnimationConstraint"), "RigidConstraint", false)

call(2)
local truck = currentTruck()
check(truck ~= nil, "le camion est posé")
for _, name in { "Moteurs", "Contraintes", "Melange", "SansIdle" } do
	local rig = truck and truck:FindFirstChild(name)
	check(rig ~= nil, name .. " : dans le camion")
	if rig then
		local held, loose = {}, {}
		for _, d in rig:GetDescendants() do
			if d:IsA("BasePart") then table.insert(if d.Anchored then held else loose, d.Name) end
		end
		table.sort(held)
		table.sort(loose)
		local h, l = table.concat(held, " "), table.concat(loose, " ")
		if name == "SansIdle" then
			check(l == "" and PLAYED[name] == nil, `{name} : pas d'Idle, tout reste ancré (libres : {l})`)
		else
			check(h == "Detached HumanoidRootPart", `{name} : ancrés, la racine et la pièce reliée à rien ({h})`)
			check(l == "Handle Head LowerTorso RightUpperArm UpperTorso", `{name} : membres et chapeau libres ({l})`)
			check(PLAYED[name] == "Idle", name .. " : son Idle est jouée")
		end
	end
end
local body = 0
if truck then
	for _, d in truck:FindFirstChild("Pieces"):GetDescendants() do
		if d:IsA("BasePart") and not d.Anchored then body += 1 end
	end
end
check(truck ~= nil and body == 0, "les pièces du camion restent toutes ancrées")
local given = 0
for _, d in TRUCK_ASSET:GetDescendants() do
	if d:IsA("BasePart") and not d.Anchored then given += 1 end
end
check(given == 0, "le modèle de Clément n'est pas touché")

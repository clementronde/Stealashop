-- L-443 : contours dans sa boutique. Vrais OutlineController, Outlines, ShopInside, SafeZone, Contract. ON : OutlineOwnShopOff.
local get = mountAll({ ["shared/Config/ProductIds"] = { IsDev = true, Environment = "Dev" } })
local Map = newInstance("Folder", { Name = "Map", Parent = Workspace })
addTag(box("SafeZone", Map, 0, 75, 0, 600, 200, 600, { Transparency = 1, CanCollide = false }), "SafeZone")
local function model(name, x, z, parent, tag)
	local m = newInstance("Model", { Name = name })
	m.PrimaryPart = box("Body", m, x, 5, z, 4, 4, 4)
	m.Parent = parent
	if tag then
		addTag(m, tag)
	end
	return m
end
local function plot(name, x, owner)
	local m = newInstance("Model", { Name = name, PivotFrame = CFrame.new(x, 0, 0) })
	m:SetAttribute("OwnerUserId", owner)
	box("Bounds", m, x, 18, 0, 64, 36.3, 80, { Transparency = 1 })
	m.Parent = Map
	addTag(m, "PlayerPlot")
	return m, model("PlotDoor", x, -39.5, m), model("TM_Basic", x + 10, 0, m, "Treadmill")
end
local mine, myDoor, myMill = plot("PLOT_01", 0, 101)
local _, otherDoor = plot("PLOT_02", 70, 202)
local item = model("ITM_Z1_Soda", 5, -10, mine, "DisplayItem")
item:SetAttribute("OwnerUserId", 101)
local hub = {
	comptoir = model("ENV_Hub_WeaponShop", 0, -60, Map, "WeaponShop"),
	["comptoir loin"] = model("ENV_Hub_PawnShop", 0, -200, Map, "PawnShop"),
	roue = model("ENV_Hub_Wheel", 10, -150, Map),
	vendeur = model("Vendor_Weapons", 3, -58, Map),
}
local character = newInstance("Model", { Name = "Ada", Parent = Workspace })
local root = box("HumanoidRootPart", character, 0, 3, 0, 2, 2, 1)
newInstance("Humanoid", { Name = "Humanoid", Health = 100, Parent = character })
character.PrimaryPart = root
LocalPlayer.Character = character
get("client/Controllers/OutlineController").Start()
runDeferred()
local function at(x, z)
	root.CFrame = CFrame.new(x, 3, z)
	Camera.CFrame = CFrame.new(x, 8, z + 10)
	stepFor(0.6)
end
local function outlined(target)
	for _, h in Workspace:FindFirstChild("BdOutlines"):GetChildren() do
		if h.Adornee == target and h.Enabled then
			return true
		end
	end
	return false
end
local function hubSeen(expected, where)
	for label, target in hub do
		check(outlined(target) == expected, `{where} : {label} {if expected then "contourné" else "sans contour"}`)
	end
	check(outlined(myDoor) == expected, `{where} : ma porte (vitre comprise) {if expected then "contournée" else "sans contour"}`)
end
at(0, -70)
hubSeen(true, "dans le hub")
at(0, -20)
hubSeen(not ON, "dans ma boutique")
check(outlined(myMill) and outlined(item), "dans ma boutique : mon tapis et mon objet exposé gardent leur contour")
PromptShown:Fire(newInstance("ProximityPrompt", { Name = "Prompt", Parent = myDoor.PrimaryPart }))
stepFor(0.6)
check(outlined(myDoor) == not ON, "dans ma boutique : même avec une invite affichée sur la porte")
at(28, -30)
check(outlined(otherDoor) == not ON, "dans ma boutique, près du voisin : sa porte")
at(0, -70)
hubSeen(true, "ressorti")
at(0, 20)
check(outlined(myDoor), "derrière le mur du fond (niveau 1, z 20) : dehors, ma porte garde son contour")
at(70, -20)
check(outlined(myDoor) and outlined(hub.comptoir), "dans la boutique du voisin : comme dans le hub")
root.Parent = nil
stepFor(0.6)
check(outlined(myDoor), "sans personnage : comme avant, sans erreur")
check(warnCount() == 0, "aucune erreur")
finish("contours")

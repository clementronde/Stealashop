posed(new, assets, { "Heist_Alarm" })
windowB:SetAttribute("Broken", true) -- magasin déjà cassé quand ce joueur arrive
local plot = new("Model", { Name = "PLOT_Shop_01" })
local door = new("Part", { Name = "Window", Size = Vector3.new(12, 7, 0.4), CFrame = CFrame.new(-60, 4, 20), Material = Enum.Material.Glass }, plot)
plot.Parent = map
addTag(plot, "PlayerPlot")
local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
WS.Init()
taskLib.spawn(WS.Start)
if door:GetAttribute("WindowId") == nil then
	door:SetAttribute("WindowId", "PLOT_Shop_01")
end
windowB:SetAttribute("Broken", true)
local WC = requireModule(MODULES["client/Controllers/WindowController.luau"], "client")
local SC = requireModule(MODULES["client/Controllers/ShatterController.luau"], "client")
WC.Init()
taskLib.spawn(WC.Start)
taskLib.spawn(SC.Start)
step(1)
local function alarms()
	return #heard("Heist_Alarm")
end
local function smash(id, at)
	FAKE_REMOTES.WindowBroken.clientSignal:Fire(id, at, OTHER)
	step(1)
end
ok(alarms() == 0, "chargement avec un magasin déjà cassé : silence")
storeB.Parent = nil
CollectionServiceRemoved(storeB, "NPCStore")
step(0.5)
storeB.Parent = map
addTag(storeB, "NPCStore")
step(1)
ok(alarms() == 0, "magasin cassé qui revient avec le streaming : silence")
windowA:SetAttribute("Broken", true)
local thuds = #heard("Glass_BreakThud")
smash("STORE_Z1_Superette", Vector3.new(1, 4, 19.8))
ok(alarms() == (if ON then 1 else 0), `vitrine cassée sous ses yeux : {alarms()} alarme(s)`)
ok(#heard("Glass_BreakThud") == thuds + 1 and #heard("Glass_BreakShatter") == 1, "les sons de verre d'avant, tels quels")
if ON then
	local at = heard("Heist_Alarm")[1].at
	ok(at:IsA("Attachment") and (at.WorldPosition - Vector3.new(1, 4, 19.8)).Magnitude < 0.01, "son 3D à la vitrine")
end
step(5)
ok(alarms() == (if ON then 1 else 0), "une fois par casse")
windowA:SetAttribute("Broken", false)
step(0.5)
ok(alarms() == (if ON then 1 else 0), "vitrine refaite : rien")
windowA:SetAttribute("Broken", true)
smash("STORE_Z1_Superette", Vector3.new(1, 4, 19.8))
ok(alarms() == (if ON then 2 else 0), "recassée : une nouvelle alarme")
local n = alarms()
smash("PLOT_Shop_01", Vector3.new(-60, 4, 20))
ok(alarms() == n, "porte d'une boutique de joueur : pas l'alarme d'un magasin")
smash("STORE_Z6_PasCharge", Vector3.new(0, 4, 2000))
ok(alarms() == n, "magasin pas chargé chez ce joueur : silence")
ok(not logHas("Heist_Alarm", "WARN", "client"), "aucun avertissement pour un son absent")
fin()

--!nocheck
section("Les deux coupés : exactement comme avant")
local names = { "TruckZone", "TruckPosition", "TruckEndsAt", "TruckHP", "TruckMaxHP" }
local seen = 0
for _, name in names do Workspace:GetAttributeChangedSignal(name):Connect(function() seen += 1 end) end
call(2)
check(currentTruck() ~= nil, "le camion est posé tout de suite, sans annonce")
check(#notifies("A truck appeared in Zone 2! Break it together!") == 2 or #notifies("A truck appeared in Zone 2! Break it together!") == 1, "le message d'aujourd'hui part")
local cameraBefore = CAMERA.CFrame
for _ = 1, 60 do
	advance(0.1)
	if Scene.IsPlaying() or CAMERA.CameraType ~= "Enum.CameraType.Custom" or HudMask.IsActive() then check(false, "scène jouée coupée") end
end
check(cfClose(CAMERA.CFrame, cameraBefore), "caméra jamais touchée")
check(seen == 0, "aucun attribut du Workspace")
check(ALICE:GetAttribute("TruckSceneSafe") == nil and #serverCalls("TruckSceneDone") == 0 and #STREAMS == 0, "ni protection, ni remote, ni chargement")
check(find("TruckSmoke") == nil and not SCREEN.Enabled and next(BINDS) == nil, "ni fumée, ni icône, ni travail par image")
check(find("TruckArrival") == nil and currentTruck():FindFirstChild("Beacon", true):FindFirstChildOfClass("PointLight") == nil, "l'arrivée finit comme avant, le camion n'a rien de plus")
Workspace:SetAttribute("TruckSpawnNow", "Leave")
flush()
check(currentTruck() == nil and seen == 0, "il part comme avant")

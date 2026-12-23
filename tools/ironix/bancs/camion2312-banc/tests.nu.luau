--!nocheck
section("UI_TruckGuide absent")
clearLog()
playTo(2, 2.5)
check(Scene.IsPlaying() and CAMERA.CameraType == "Enum.CameraType.Scriptable", "la scène se joue sans l'écran")
check(ALICE:FindFirstChildOfClass("PlayerGui"):FindFirstChild("UI_TruckGuide") == nil and #ALICE:FindFirstChildOfClass("PlayerGui"):GetChildren() <= 6, "aucun écran construit par le code")
local guis = 0
for _, d in ALICE:FindFirstChildOfClass("PlayerGui"):GetDescendants() do if string.find(d.Name, "Truck") and d:IsA("ScreenGui") then guis += 1 end end
check(guis == 0, "aucun écran « Truck » ajouté")
INPUT.InputBegan:Fire({ UserInputType = Enum.UserInputType.Touch })
check(leftovers() == "" and Controller.GetState().Last == "Skip", "un toucher la passe : " .. leftovers())
advance(3)
check(find("TruckSmoke") ~= nil, "la fumée reste")
check(leftovers() == "", "tout est rendu : " .. leftovers())
check(logCount("", "WARN", "client") == 0, "aucun avertissement")

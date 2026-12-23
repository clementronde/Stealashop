--!nocheck
section("Scène seule (TruckGuide coupé)")
playTo(2, 3)
check(Scene.IsPlaying() and find("TruckSmoke") ~= nil, "la scène se joue, avec sa fumée")
advance(2)
check(leftovers() == "" and Controller.GetState().Last == "End", "elle finit et rend tout : " .. leftovers())
check(not SCREEN.Enabled and not ui("Marker").Visible, "pas d'icône ensuite")
advance(9)
check(find("TruckSmoke") == nil, "sa fumée s'efface")

---------------------------------------------------------------- barrezone9, paires : le tapis rapporte pendant les suites de hautecran
-- (collé avant hautecran/tests.luau) : « + » en vol, zone 2 débloquée de temps en temps, pendant que les autres cartes arrivent.
SEEN = { plus = 0, party = 0 }
taskLib.delay(0.5, function()
	requireModule(GAIN_MODULE, "client").Start()
	requireModule(C.TreadmillRhythmController, "client").Start()
	SERVER.speed = 2000
	publish()
	local was = false
	while true do
		taskLib.wait(1)
		if P1:GetAttribute("TrainingMachine") == "Treadmill" then
			credit(250)
		elseif SERVER.speed > 4000 then
			SERVER.speed = 2000
			publish()
		end
		for _, object in PLAYER_GUI.UI_HUD:GetChildren() do
			if object.Name == "ZoneGain" and object.Visible then SEEN.plus += 1 break end
		end
		local bar = PLAYER_GUI.UI_HUD:FindFirstChild("NextZoneGoal")
		local party = bar ~= nil and bar.Visible and bar.BandOpen.Visible
		if party and not was then SEEN.party += 1 end
		was = party
	end
end)
do
	local plain = summary
	function summary()
		check(SEEN.plus > 50 and SEEN.party > 10, `pendant ces suites, {SEEN.plus} s avec des « + » en vol et {SEEN.party} fêtes`)
		plain()
	end
end

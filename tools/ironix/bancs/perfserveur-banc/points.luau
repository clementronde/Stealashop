-- perfserveur, ronde : la ronde du 1er magasin passe par ces points (Supérette du banc), à travers la vraie DayPatrol.Points.
do
	local day = serverModule("GuardService")._DayPatrol
	local points = day.Points
	day.Points = function(store, spawn, clearance)
		if store ~= STORE_A then
			return points(store, spawn, clearance)
		end
		local list = {}
		for _, p in { { 319, -4 }, { 319, 20 }, { 319, 33 }, { 340, 33 }, { 340, 4 }, { 362, 4 }, { 362, 33 }, { 340, -6 } } do
			table.insert(list, Vector3.new(p[1], spawn.Y, -230 + p[2]))
		end
		PS_POINTS = list
		return list
	end
end

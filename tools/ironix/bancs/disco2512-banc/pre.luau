-- Banc disco2512 : promenade allumée ou non, et mutants (collé après discovolcan/pre.luau : voit switch, patch, CTL, S).
if DEPART == "promenade" then
	switch("EventZones", true)
end
do
	local THEMES = "client/Controllers/EventThemeController.luau"
	local mine = {
		scene = { CTL, "if evening >= 1 then -- avant,", "if true then -- avant," },
		ciel = { CTL, "if evening >= SKY_AT then\n\t\t\tsetSky", "if true then\n\t\t\tsetSky" },
		attente = { CTL, "refresh() -- le ciel, puis la scène", "-- le ciel, puis la scène" },
		suivi = { THEMES, "ReplicatedStorage.ChildAdded:Connect(onScene)", "" },
		sortie = { THEMES, "if decor ~= state.decor and isWanted(state.id) then", "if decor ~= state.decor then" },
		contour = { S, "\t\t\toutline:Destroy()", "\t\t\toutline.Enabled = false" },
	}
	local name = string.match(DEPART, "^mut%-(.+)$")
	if name then
		patch(table.unpack((assert(mine[name], "mutant inconnu"))))
	end
end

---------------------------------------------------------------- banc pistesarmes : interrupteurs et mutants (avant le pre.luau de coups2212)
do
	local mode, mutant = string.match(SCENARIO, "^(%w+):?(%w*)$")
	MODE, MUTANT = mode, if mutant ~= "" then mutant else nil
	SCENARIO = MODE
	local function patch(key, from, to)
		local src = if key == "AC" then REAL_ANIMATION_CONTROLLER else assert(SOURCES[key], key)
		local a, b = string.find(src, from, 1, true)
		assert(a, "texte absent de " .. key .. " : " .. from)
		src = string.sub(src, 1, a - 1) .. to .. string.sub(src, b + 1)
		if key == "AC" then REAL_ANIMATION_CONTROLLER = src else SOURCES[key] = src end
	end
	local F, T, C = "shared/Config/Features.luau", "shared/Config/Tools.luau", "shared/Contract/Animations.luau"
	ON = MODE ~= "avant" and MODE ~= "sanslefix"
	if not ON then
		patch(F, "\tWeaponAnimsOnDemand = true,\n\tWeaponAnimsOnDemandDev = true,\n", "\tWeaponAnimsOnDemand = false,\n\tWeaponAnimsOnDemandDev = false,\n")
	end
	-- Les 39 armes : zones 7 à 12 ouvertes, les 14 neuves livrées.
	patch(F, "\tZoneWeapons3 = false,", "\tZoneWeapons3 = true,")
	for zone = 7, 12 do patch(F, `\tZone{zone} = false,`, `\tZone{zone} = true,`) end
	patch(T, "local placed: { [string]: boolean } = {}", "local placed: any = setmetatable({}, { __index = function() return true end })")
	-- Les 7 animations du joueur à venir (L-982, note 2026-12-24_cutscenes_home_run_police.md).
	patch(C, "\nAnimations.ZoneWeapons3 = {\n", [[

for _, name in { "HomeRunHitter", "HomeRunThiefSeen", "HomeRunVictim", "HomeRunSpace", "HomeRunCrash", "PoliceCaught", "PoliceHome" } do
	table.insert(Animations.Player, { Name = name, Loop = false, Priority = "Action", Marker = "Impact" })
end
Animations.ZoneWeapons3 = {
]])
	local WA, AP = "shared/Anim/WeaponAnims.luau", "shared/Anim/AnimPlayer.luau"
	local MUTANTS = {
		toutrecharge = { AP, "if not (onDemand and onDemand(name)) and load(self, name, false) then", "if load(self, name, false) then" },
		marqueurs = { AP, "if onDemand and onDemand(name) then self.tracks[name] else load(self, name, false)", "load(self, name, false)" },
		jamaislibere = { WA, "local BUDGET = 110", "local BUDGET = 100000" },
		premiercoup = { WA, "\t\tanims:GetTrack(name)\n", "" },
		sansattribut = { "AC", "player:GetAttributeChangedSignal(EQUIPPED_TOOL):Connect(function()", "player:GetAttributeChangedSignal(\"Rien\"):Connect(function()" },
		sansson = { AP, "\t\tif sub.anim == name and connection then\n\t\t\tconnection:Disconnect()\n\t\t\tsub.connection = nil\n", "\t\tif sub.anim == name and connection then\n\t\t\tconnection:Disconnect()\n" },
		encours = { AP, "\tif track.IsPlaying then\n\t\treturn false\n\tend\n\tfor _, sub in self.subs do", "\tfor _, sub in self.subs do" },
		corps = { WA, "\t\tif def.FullHits then\n", "\t\tif false then\n" },
	}
	if MUTANT then
		patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu : " .. MUTANT))))
	end
end

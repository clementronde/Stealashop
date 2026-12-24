---------------------------------------------------------------- banc armes14 : interrupteurs et mutants (avant le pre.luau de coups2212)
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
	local F, T = "shared/Config/Features.luau", "shared/Config/Tools.luau"
	-- Les 39 armes, animations chargées à l'équipement, comme au DEV.
	patch(F, "\tWeaponAnimsOnDemand = false,", "\tWeaponAnimsOnDemand = true,")
	patch(F, "\tZoneWeapons3 = false,", "\tZoneWeapons3 = true,")
	for zone = 7, 12 do patch(F, `\tZone{zone} = false,`, `\tZone{zone} = true,`) end
	patch(T, "local placed: { [string]: boolean } = {}", "local placed: any = setmetatable({}, { __index = function() return true end })")
	if MODE == "coupes" then
		for _, name in { "WeaponOwnAnims", "ToolIdleOwnPoses" } do
			patch(F, `\t{name} = true,`, `\t{name} = false,`)
			patch(F, `\t{name}Dev = true,`, `\t{name}Dev = false,`)
		end
	end
	local WA, TI, HV = "shared/Anim/WeaponAnims.luau", "shared/Anim/ToolIdle.luau", "shared/Anim/HitVariants.luau"
	local MUTANTS = {
		fondu = { "AC", "anims:Play(name, 0)", "anims:Play(name, STANCE_FADE)" },
		alademande = { WA, " and not alwaysLoaded[name]", "" },
		reprise = { "AC", "\tcarryAnim = nil\n\theldIdle = nil\n", "\tcarryAnim = nil\n" },
		priorite = { "AC", "track.Priority = Enum.AnimationPriority.Core", "track.Priority = Enum.AnimationPriority.Action" },
		partie = { "AC", "\t\tanims:Stop(heldIdle, 0)\n", "" },
		ordre = { HV, "\tif inOrder then", "\tif false then" },
		toutes = { TI, "return if def and def.HoldIdle then", "return if def and def.Idle then" },
		sienne = { TI, "\tif def.HoldIdle then", "\tif false then" },
	}
	if MODE == "sanssocle" then
		patch("AC", "if api and tool and api.on() then api.heldFor(tool) else nil", "nil")
	end
	if MUTANT then
		patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu : " .. MUTANT))))
	end
end

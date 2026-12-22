---------------------------------------------------------------- banc armes2212 : interrupteur et mutants (avant le pre.luau de coups2212)
do
	local mutant, base = string.match(SCENARIO, "^mut:(%w+):(%w+)$")
	MODE = base or SCENARIO
	MUTANT = mutant
	SCENARIO = MODE
	local AC = "AC"
	local function patch(key, from, to)
		local src = if key == AC then REAL_ANIMATION_CONTROLLER else assert(SOURCES[key], key)
		local a, b = string.find(src, from, 1, true)
		assert(a, "texte absent de " .. key .. " : " .. from)
		src = string.sub(src, 1, a - 1) .. to .. string.sub(src, b + 1)
		if key == AC then
			REAL_ANIMATION_CONTROLLER = src
		else
			SOURCES[key] = src
		end
	end
	if MODE == "coupe" then
		patch("shared/Config/Features.luau", "\tWeaponOwnAnims = true,\n\tWeaponOwnAnimsDev = true,\n", "\tWeaponOwnAnims = false,\n\tWeaponOwnAnimsDev = false,\n")
	end
	local HV, BH, TI = "shared/Anim/HitVariants.luau", "shared/Anim/BodyHits.luau", "shared/Anim/ToolIdle.luau"
	local MUTANTS = {
		marche = { BH, "if not moving and has(name .. FULL)", "if has(name .. FULL)" },
		arret = { BH, "if not moving and has(name .. FULL)", "if false" },
		repli = { BH, "if not moving and has(name .. FULL)", "if not moving" },
		avant = { HV, "ready = ready and has(name)", "ready = ready" },
		coupe = { HV, "local ready = Features.WeaponOwnAnims == true or", "local ready = true or" },
		relais = { BH, "or string.match(name, `^(.+){FULL}$`)", "" },
		son = { "shared/Anim/MarkerSounds.luau", '	{ Anim = "Hit_Machete_Slice_Full", Marker = "Impact", Sound = "HitWindow_Impact" },\n', "" },
		hitstop = { "shared/Config/AnimFeel.luau", "		Hit_Chainsaw_Cut_Full = 0.1,\n		Hit_Chainsaw_Sweep_Full = 0.1,\n		Hit_Chainsaw_Rise_Full = 0.1,\n", "" },
		attcoupe = { TI, "and (Features.WeaponOwnAnims == true or", "and (true or" },
		attrepli = { "shared/Config/Tools.luau", "IdleFallback[own] = before.Idle", "" },
		attmarche = { AC, "humanoid.MoveDirection.Magnitude > STANCE_MOVE or horizontalSpeed() > CARRY_RUN_SPEED", "false" },
		attsaut = { AC, "state ~= Enum.HumanoidStateType.Running and state ~= Enum.HumanoidStateType.RunningNoPhysics", "false" },
		attboucle = { AC, "		if anims:IsPlaying(name) then\n			return false", "		if false then\n			return false" },
		attpriorite = { AC, "track.Priority = Enum.AnimationPriority.Movement", "" },
		attcorps = { AC, "if api and tool and api.on() then api.fullFor(tool) else nil", "nil :: string?" },
	}
	if mutant then
		patch(table.unpack((assert(MUTANTS[mutant], "mutant inconnu : " .. mutant))))
	end
end

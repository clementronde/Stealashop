---------------------------------------------------------------- banc armes9 : interrupteurs et mutants (avant le pre.luau de coups2212)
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
	local FEATURES = "shared/Config/Features.luau"
	VARIANTS = MODE ~= "videvar" and MODE ~= "coupevar"
	CUT = MODE == "coupe" or MODE == "coupevar"
	if CUT then
		patch(FEATURES, "\tWeaponOwnAnims = true,\n\tWeaponOwnAnimsDev = true,\n", "\tWeaponOwnAnims = false,\n\tWeaponOwnAnimsDev = false,\n")
	end
	if not VARIANTS then
		patch(FEATURES, "\tHitVariants = true,", "\tHitVariants = false,")
		patch(FEATURES, "\tHitVariantsDev = true,", "\tHitVariantsDev = false,")
	end
	local HV, TI, HC = "shared/Anim/HitVariants.luau", "shared/Anim/ToolIdle.luau", "client/Controllers/HitController.luau"
	local TOOLS = "shared/Config/Tools.luau"
	local MUTANTS = {
		-- Le repli lu avant forWeapon (l'arme neuve), et l'ancien HitAnimation oublié dans Before.
		repli = { HC, "local fallback = if def then def.HitAnimation else DEFAULT_ANIMATION", 'local fallback = if def then Tools.ById[toolId :: string].HitAnimation else DEFAULT_ANIMATION' },
		avantcoup = { HV, "before.HitAnimation or def.HitAnimation", "def.HitAnimation" },
		avant = { HV, "ready = ready and has(name)", "ready = ready" },
		coupe = { HV, "local ready = Features.WeaponOwnAnims == true or", "local ready = true or" },
		attcoupe = { TI, "and (Features.WeaponOwnAnims == true or", "and (true or" },
		obsidienne = { TOOLS, '{ "Hit_Obsidian_Cleave", "Hit_Obsidian_Reap", "Hit_Obsidian_Rise" }', '{ "Hit_Axe_DiagDown", "Hit_Axe_DiagBack", "Hit_Axe_DiagUp" }' },
		marteau = { TOOLS, 'Idle = "Hammer", Before', 'FullHits = true, Idle = "Hammer", Before' },
		marteauatt = { TOOLS, 'Idle = "Hammer", Before = { Idle = "Shoulder" }', 'Idle = "Hammer"' },
		corps = { TOOLS, 'FullHits = true, Idle = "Shovel"', 'Idle = "Shovel"' },
		son = { "shared/Anim/MarkerSounds.luau", '	{ Anim = "Hit_Obsidian_Reap_Full", Marker = "Impact", Sound = "HitWindowHeavy_Impact" },\n', "" },
		hitstop = { "shared/Config/AnimFeel.luau", "		Hit_Obsidian_Reap_Full = 0.07,\n", "" },
		idvide = { AC, "AnimationController.HasPlayer(candidate)", 'anim.AnimationId ~= ""' },
		contrat = { "shared/Contract/Animations.luau", 'Name = "Hit_Grinder_Cut", Loop = false, Priority = "Action", Marker = "Impact", UpperBodyOnly = true', 'Name = "Hit_Grinder_Cut", Loop = false, Priority = "Action", Marker = "Impact"' },
		cadence = { HC, "local MIN_INTERVAL = 1 / Balance.Hit.MaxHitsPerSecond", "local MIN_INTERVAL = 0.6" },
	}
	if mutant then
		patch(table.unpack((assert(MUTANTS[mutant], "mutant inconnu : " .. mutant))))
	end
end

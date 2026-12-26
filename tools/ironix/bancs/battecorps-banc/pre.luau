---------------------------------------------------------------- banc battecorps : interrupteurs et mutants, avant l'arbre des modules
MODE, MUTANT = string.match(SCENARIO, "^([^:]+):?(.*)$")
do
	local function patch(key, from, to)
		local src = if key == "AC" then REAL_ANIMATION_CONTROLLER else SOURCES[key]
		local a, b = string.find(src, from, 1, true)
		assert(a, "texte absent de " .. key .. " : " .. from)
		src = string.sub(src, 1, a - 1) .. to .. string.sub(src, b + 1)
		if key == "AC" then REAL_ANIMATION_CONTROLLER = src else SOURCES[key] = src end
	end
	local function set(name, value, optional)
		for _, key in { name, name .. "Dev" } do
			local text, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\n\t" .. key .. " = %a+,", "\n\t" .. key .. " = " .. tostring(value) .. ",")
			assert(n == 1 or optional, key .. " introuvable")
			SOURCES["shared/Config/Features.luau"] = text
		end
	end
	set("BatFullSwing", MODE ~= "off", true) -- code d'avant : sans l'interrupteur, le journal seul sert (GARDER)
	set("BatSeenHit", MODE ~= "marqueur")
	set("BatServerRewind", true)
	set("StrikeFeel", true)
	local BC = "client/Controllers/BatController.luau"
	local MUTANTS = {
		partout = { BC, "and not isMoving() and", "and" },
		relais = { BC, "relay = (api.SwapPlayer :: any)(from, to, shift, fade)", "" },
		arret = { BC, "relay or track)", "track)" },
		souffle = { BC, "RefusedHit.setMuted(swing.Track, true)", "local _ = 0" },
		etourdi = { BC, "return isMoving() and not isStunned()", "return isMoving()" },
		tapis = { BC, 'return player:GetAttribute("TrainingMachine") ~= nil', "return false" },
		interrupteur = { BC, 'featureOn("BatFullSwing") and', "" },
		deuxsons = { "AC", "if shadows[entry.Anim] then", "if false then" },
	}
	if MUTANT ~= "" then
		patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu : " .. MUTANT))))
	end
end

---------------------------------------------------------------- banc batimpact, passe client : interrupteurs et mutants
MODE, MUTANT = string.match(SCENARIO, "^client%-([^:]+):?(.*)$")
do
	local function patch(key, from, to)
		local a, b = string.find(SOURCES[key], from, 1, true)
		assert(a, "texte absent de " .. key .. " : " .. from)
		SOURCES[key] = string.sub(SOURCES[key], 1, a - 1) .. to .. string.sub(SOURCES[key], b + 1)
	end
	local function set(name, value)
		for _, key in { name, name .. "Dev" } do
			local text, n = string.gsub(SOURCES["shared/Config/Features.luau"], "\n\t" .. key .. " = %a+,", "\n\t" .. key .. " = " .. tostring(value) .. ",")
			assert(n == 1, key .. " introuvable")
			SOURCES["shared/Config/Features.luau"] = text
		end
	end
	set("BatImpactFeel", MODE ~= "off")
	for _, name in { "BatFullSwing", "BatSeenHit", "BatServerRewind", "BatFreePvP", "StrikeFeel", "CameraShakeOwner" } do
		set(name, true)
	end
	local BC, BI = "client/Controllers/BatController.luau", "shared/Anim/BatImpact.luau"
	local MUTANTS = {
		depart = { BI, "setRate(current, Feel.StartRate)", "" },
		relais = { BC, "impact.Follow(relay)", "" },
		arret = { BC, "impact.Touch(relay or track)", "" },
		trainee = { BI, "trail.Enabled = false\n\t\t\t\t\tend\n\t\t\t\tend,", "end\n\t\t\t\tend," },
		refus = { BI, "if not preview.Confirmed then", "if false then" },
		double = { BI, "if played ~= track and isLaunch(played) then", "if false then" },
		sol = { BI, "or not playing() or not airborne(character) then", "or true then" },
		chezmoi = { BC, "and not inMyShop(target.Root.Position)\n\t\t\tthen", "then" },
		porteur = { BC, "and target.Player:GetAttribute(CARRYING_ATTRIBUTE) == nil", "" },
		clic = { BC, "Net.Client.SwingBat:Fire(atClick)", "Net.Client.SwingBat:Fire(false)" },
		interrupteur = { BI, 'return LiveFeatures.On("BatImpactFeel") == true', "return true" },
	}
	if MUTANT ~= "" then
		patch(table.unpack((assert(MUTANTS[MUTANT], "mutant inconnu : " .. MUTANT))))
	end
end

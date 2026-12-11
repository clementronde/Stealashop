local checks, fails = 0, 0
local function check(ok: boolean, what: string)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	end
end
local function read(rel: string): string
	return SOURCES[rel] or ""
end

-- rule
check(not Rule.StealAllowed(true, true, false), "prise sans être repéré : pas de MUS_Steal")
check(Rule.StealAllowed(true, true, true), "porté et poursuivi : MUS_Steal")
check(not Rule.StealAllowed(true, false, true), "rien porté, poursuivi : pas de MUS_Steal (MUS_Chase seule)")
check(not Rule.StealAllowed(true, false, false), "rien porté, calme : rien")
check(Rule.StealAllowed(false, true, false), "interrupteur coupé : MUS_Steal dès la prise, comme avant")
check(Rule.StealAllowed(false, true, true), "interrupteur coupé, poursuivi : comme avant")
check(not Rule.StealAllowed(false, false, true), "interrupteur coupé, rien porté : rien")

-- flow : choix de la piste, comme eventTrack (steal > chase > fond)
local function pick(ruleOn: boolean, carrying: boolean, chased: boolean): string
	if Rule.StealAllowed(ruleOn, carrying, chased) then
		return "MUS_Steal"
	end
	if chased then
		return "MUS_Chase"
	end
	return "fond"
end
local steps = { { false, false }, { true, false }, { true, true }, { true, false }, { false, false } }
local want = { "fond", "fond", "MUS_Steal", "fond", "fond" }
for i, s in steps do
	check(pick(true, s[1], s[2]) == want[i], "règle allumée, étape " .. i .. " : " .. want[i])
end
check(pick(true, false, true) == "MUS_Chase", "poursuivi sans rien porter : MUS_Chase")
check(pick(false, true, false) == "MUS_Steal", "règle coupée, prise : MUS_Steal comme avant")

-- wiring
local features = read("shared/Config/Features.luau")
check(features:find("\tChaseMusicOnSpotted = false,", 1, true) ~= nil, "PROD : ChaseMusicOnSpotted = false")
check(features:find("\tChaseMusicOnSpottedDev = true,", 1, true) ~= nil, "DEV : ChaseMusicOnSpottedDev = true")
local live = read("shared/Config/LiveFeatures.luau")
check(live:find("ChaseMusicOnSpotted = true", 1, true) ~= nil and live:find("ChaseMusicOnSpottedDev = true", 1, true) ~= nil, "enregistré à chaud")
local music = read("client/Controllers/MusicController.luau")
check(music:find('On("ChaseMusicOnSpotted")', 1, true) ~= nil, "MusicController lit l'interrupteur à chaque revue")
check(music:find("ChaseMusicRule.StealAllowed(spottedRule(), carrying(), chased)", 1, true) ~= nil, "MusicController passe par la règle")
check(music:find("chaseApi.IsChased()", 1, true) ~= nil, "poursuite réelle = ChaseController.IsChased")

print(string.format("banc chasemusique : %d vérification(s), %d échec(s)", checks, fails))

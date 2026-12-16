-- Banc admin1612, partie D (L-935 point 3, Clément : « tap a number first » pour 2 Qa) : la vraie fonction parseBig
-- d'AdminController (extraite du fichier par run.sh, au-dessus de ces lignes), sur un texte déjà nettoyé comme ParseNumber le
-- fait (minuscules, sans espaces, virgules, _ ni $). Attentes en littéraux.
local checks, fails = 0, 0
local function check(label, cond, detail)
	checks += 1
	if cond then
		if VERBOSE then
			print("ok    " .. label)
		end
	else
		fails += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	end
end
local cases = {
	{ "2qa", 2e15 },
	{ "1.5qa", 1.5e15 },
	{ "3qi", 3e18 },
	{ "7sx", 7e21 },
	{ "2sp", 2e24 },
	{ "4oc", 4e27 },
	{ "1no", 1e30 },
	{ "5dc", 5e33 },
	{ "1.5m", 1.5e6 },
	{ "2b", 2e9 },
	{ "10k", 1e4 },
	{ "3t", 3e12 },
	{ "2000000000000000", 2e15 },
	{ "2e15", 2e15 },
	{ "1.5e18", 1.5e18 },
	{ "42", 42 },
}
for _, case in cases do
	local got = parseBig(case[1])
	check(`P « {case[1]} » = {case[2]}`, got == case[2], got)
end
for _, bad in { "", "abc", "2xx", "qa", "1.2.3", "2e", "e5", "0x10", "1e999", "-5", "2q" } do
	check(`P « {bad} » illisible : nil`, parseBig(bad) == nil, parseBig(bad))
end
print(`banc admin1612 D : {checks} vérification(s), {fails} échec(s)`)

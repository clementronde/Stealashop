local checks, fails = 0, 0
local function check(ok, what)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC : " .. what)
	end
end
check(FILES.Prod == 1, "PROD : ProtoFidelityChase = true (PROD = DEV, Cantin 17/12), une seule ligne")
check(FILES.Dev == 1, "DEV : ProtoFidelityChaseDev = true, une seule ligne")
print(string.format("scénario wiring : %d vérification(s), %d échec(s)", checks, fails))

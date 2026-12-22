-- Banc ouvriers2212 (Cantin 22/12), côté serveur, magasin PNJ. Harnais de vitrepnj (vrais StoreHeistService, WindowService,
-- GuardService). Attentes en littéraux : vitrine refaite 10 s après la casse, ouvriers annoncés 5 s avant (scène de 5 s).
--   pnj        heure des ouvriers à la casse, à l'aube, à la capture, à la recasse ; heure de la vitre inchangée
--   pnjcoupe   WindowRepairWorkers coupé : rien, sauf après une capture ; heure de la vitre inchangée
local S = A193_SCENARIO
local ON = S == "pnj"
local WIN = STORE_A:FindFirstChild("Window")
local IN, OUT = Vector3.new(65, 3, 45), Vector3.new(65, 3, 15)
check(sharedModule("Config/Features").WindowRepairWorkers == ON, "0 interrupteur du scénario")
local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function repairAt()
	return STORE_A:GetAttribute("WindowRepairAt")
end
local function close(a, b, eps)
	return type(a) == "number" and math.abs(a - b) <= (eps or 0.05)
end
local function till(t)
	while serverNow() < t do
		advance(FRAME)
	end
end
local function calm()
	for _, player in Players:GetPlayers() do
		if rootOf(player) then
			place(player, OUT)
		end
	end
	till(serverNow() + 25)
end
local function smash(player)
	breakStore(player, STORE_A)
	check(WIN:GetAttribute("Broken") == true, "   vitrine cassée")
	return STORE_A:GetAttribute("WindowRegenAt") - 10
end
advance(2)
section(S .. " : 10 s après la casse")
local P, Q = thief(speedFor(30)), thief(speedFor(30))
local at = smash(P)
if ON then
	check(close(repairAt(), at + 5), "P1 ouvriers annoncés 5 s après la casse (fin à 10 s, avec la vitre)")
else
	check(repairAt() == nil, "P1 coupé : rien d'annoncé")
end
till(at + 9.8)
check(WIN:GetAttribute("Broken") == true, "P2 encore cassée à 9,8 s (temps pour entrer et voler inchangé)")
till(at + 10.2)
check(WIN:GetAttribute("Broken") == false and WIN.CanCollide == true, "P3 refaite à 10,2 s")
check(if ON then close(repairAt(), at + 5) else repairAt() == nil, "P4 la vitre qui revient n'annonce pas une 2e scène")

section(S .. " : refaite à l'aube, avant le début prévu")
calm()
at = smash(P)
till(at + 3)
check(Window.Rebuild(WIN:GetAttribute("WindowId")) == true, "A1 refaite à 3 s")
check(if ON then close(repairAt(), at + 3, 0.1) else repairAt() == nil, "A2 ouvriers à cet instant")
advance(1)
at = smash(P)
check(if ON then close(repairAt(), at + 5) else repairAt() == nil, "A3 recassée 1 s après : l'ancienne heure est remplacée")
till(at + 7)
Window.Rebuild(WIN:GetAttribute("WindowId"))
check(if ON then close(repairAt(), at + 5) else repairAt() == nil, "A4 refaite à 7 s, ouvriers déjà là : pas de 2e scène")
till(at + 12)
check(WIN:GetAttribute("Broken") == false, "A5 toujours entière ensuite")

section(S .. " : attrapé dedans")
calm()
at = smash(P)
local before = repairAt()
advance(1.1)
place(P, IN)
place(Q, Vector3.new(76, 3, 55))
advance(0.2)
local n = #CATCHES
Guard.ChaseIntruder(P, STORE_A)
while #CATCHES == n and serverNow() < at + 9 do
	advance(FRAME)
end
check(#CATCHES > n and serverNow() < at + 7, "C1 attrapé dans le magasin")
while WIN:GetAttribute("Broken") == true and serverNow() < at + 9.5 do
	advance(FRAME)
end
local fixed = serverNow()
print(string.format("  mesure %s : refaite %.2f s après la casse, ouvriers à %.2f s", S, fixed - at, (repairAt() or 0 / 0) - at))
check(WIN:GetAttribute("Broken") == false and fixed < at + 9.4, "C2 vitrine refaite à la capture")
if ON then
	-- Avant 5 s : ouvriers à cet instant. Après : ceux de la réparation prévue travaillent déjà.
	check(close(repairAt(), math.min(fixed, before), 0.1), "C3 une seule scène, au bon moment")
else
	check(close(repairAt(), fixed, 0.1), "C3 coupé : ouvriers après une capture, comme avant (NpcCatchWorkers)")
end
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

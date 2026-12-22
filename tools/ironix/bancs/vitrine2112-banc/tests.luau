-- Banc vitrine2112 (Cantin 21/12). Harnais de vitrepnj (vrais StoreHeistService, WindowService, GuardService). Magasin A :
-- Bounds de z 32 à 58 en x = 65, vitrine en z = 30,75, rue vers −z. Attentes en littéraux (10 s, coup de 2,4 s).
--   chemins        la vitrine cassée est entière 10 s après, dans chaque cas : casseur dedans, parti, mort, déconnecté,
--                  rayons vides, nuit tombée, refaite à l'aube puis recassée, recassée avec un intrus dedans, vigile sorti
--   capture        attrapé DANS le magasin par le vrai vigile : sorti après le coup, vitrine entière au même moment, l'autre
--                  joueur dedans y reste ; il recasse et rentre sans être ressorti ; capture juste avant les 10 s : sorti
--                  quand même ; recassée par un autre pendant le coup : pas refaite
--   capturecoupe   interrupteur coupé : le symptôme (vitrine cassée après la sortie, ressorti à chaque entrée)
local S = A193_SCENARIO
local FeatT = sharedModule("Config/Features")
local WIN = STORE_A:FindFirstChild("Window")
local IN, OUT = Vector3.new(65, 3, 45), Vector3.new(65, 3, 15)
local GLASS = WIN.Transparency
check(FeatT.NpcCatchRepair == (S ~= "capturecoupe") and FeatT.NpcWindowRegen == true, "0 interrupteurs du scénario")

local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function insideA(player)
	local root = rootOf(player)
	if root == nil then
		return false
	end
	local box = STORE_A:FindFirstChild("Bounds")
	local p = box.CFrame:Inverse() * root.Position
	return math.abs(p.X) <= box.Size.X / 2 and math.abs(p.Y) <= box.Size.Y / 2 and math.abs(p.Z) <= box.Size.Z / 2
end
local function whole()
	return WIN:GetAttribute("Broken") == false and WIN.CanCollide == true and WIN.Transparency == GLASS
end
local function till(t)
	while serverNow() < t do
		advance(FRAME)
	end
end
-- Vide le magasin et le laisse se refermer, vitrine entière, avant le cas suivant.
local function calm()
	for _, player in Players:GetPlayers() do
		if rootOf(player) then
			place(player, OUT)
		end
	end
	till(serverNow() + 25)
	check(whole() and STORE_A:GetAttribute("HeistOpen") ~= true, "   (magasin A fermé, vitrine entière avant le cas suivant)")
end
-- Casse maintenant ; rend l'heure de la casse.
local function smash(player)
	breakStore(player, STORE_A)
	check(WIN:GetAttribute("Broken") == true, "   vitrine cassée")
	return STORE_A:GetAttribute("WindowRegenAt") - 10
end

advance(2)
if S == "chemins" then
	local function case(name, act, breaker)
		section("chemin : " .. name)
		local P = breaker or thief(speedFor(30))
		local at = smash(P)
		act(P, at)
		till(at + 9.7)
		check(WIN:GetAttribute("Broken") == true, name .. " : encore cassée à 9,7 s")
		till(at + 10.3)
		check(whole(), name .. " : entière à 10,3 s (visible, solide)")
		check(STORE_A:GetAttribute("WindowRepairAt") == nil, name .. " : pas d'ouvriers sans capture")
		calm()
	end
	case("casseur dedans", function(P)
		place(P, IN)
	end)
	case("casseur parti loin", function(P)
		place(P, Vector3.new(400, 3, 0))
	end)
	case("casseur mort dedans", function(P)
		place(P, IN)
		advance(0.5)
		kill(P)
	end)
	case("casseur déconnecté", function(P)
		place(P, IN)
		advance(0.5)
		Players.PlayerRemoving:Fire(P)
		P.Character:Destroy()
		P:Destroy()
	end)
	case("rayons vides", function(P)
		place(P, IN)
		local boxes = STORE_A:FindFirstChild("ShelfBoxes")
		for _, child in (if boxes then boxes:GetChildren() else {}) do
			child:Destroy()
		end
	end)
	case("nuit tombée pendant le décompte", function()
		Workspace:SetAttribute("NightPhase", "Night")
		advance(1)
		Workspace:SetAttribute("NightPhase", "Day")
	end)
	section("chemin : refaite à l'aube puis recassée")
	local P = thief(speedFor(30))
	local first = smash(P)
	till(first + 4)
	check(Window.Rebuild(WIN:GetAttribute("WindowId")) == true and whole(), "aube : refaite à 4 s")
	local second = smash(P)
	till(first + 10.3)
	check(second - first < 9 and WIN:GetAttribute("Broken") == true, "l'ancien décompte ne refait pas la nouvelle casse")
	till(second + 10.3)
	check(whole(), "entière 10,3 s après la 2e casse")
	section("chemin : recassée, intrus resté dedans")
	calm()
	local Q = thief(speedFor(30))
	local at = smash(P)
	place(Q, IN)
	till(at + 12)
	at = smash(P)
	till(at + 10.3)
	check(whole() and insideA(Q), "2e casse avec un intrus : entière à 10,3 s, il est resté dedans")
	section("chemin : vigile à la poursuite")
	calm()
	at = smash(P)
	place(P, Vector3.new(150, 3, 0))
	Guard.ChaseIntruder(P, STORE_A)
	walk(P, Vector3.new(720, 3, 0))
	till(at + 10.3)
	check(whole(), "vigile sorti : entière à 10,3 s")
else
	-- Attrapé par le vrai vigile, dedans et immobile. Rend l'heure de la capture.
	local function caughtInside(P)
		local n = #CATCHES
		Guard.ChaseIntruder(P, STORE_A)
		local limit = serverNow() + 9
		while #CATCHES == n and serverNow() < limit do
			advance(FRAME)
		end
		return if #CATCHES > n and CATCHES[#CATCHES].player == P then serverNow() else nil
	end
	section(S .. " : attrapé dans le magasin")
	local P, Q = thief(speedFor(30)), thief(speedFor(30))
	local at = smash(P)
	advance(1.1)
	place(P, IN)
	place(Q, Vector3.new(76, 3, 55))
	advance(0.2)
	local caughtAt = caughtInside(P)
	print(string.format("  mesure %s : attrapé %.2f s après la casse", S, (caughtAt or 0 / 0) - at))
	check(caughtAt ~= nil and caughtAt < at + 7, "B1 attrapé dans le magasin, vitrine encore cassée")
	local outAt = nil
	while outAt == nil and serverNow() < caughtAt + 4 do
		advance(FRAME)
		if not insideA(P) and serverNow() >= caughtAt + 2.3 then
			outAt = serverNow()
		end
	end
	print(string.format("  mesure %s : hors du magasin %.2f s après la capture", S, (outAt or 0 / 0) - caughtAt))
	check(outAt ~= nil and outAt - caughtAt <= 2.7, "B2 sorti après le coup (2,4 s)")
	till(caughtAt + 2.7) -- la projection du coup peut l'avoir sorti juste avant la fin des 2,4 s
	if S == "capture" then
		check(serverNow() < at + 9.5 and whole(), "B3 sorti : vitrine entière tout de suite, avant les 10 s")
		check(STORE_A:GetAttribute("WindowRegenAt") == nil, "B4 décompte retiré")
		local repairAt = STORE_A:GetAttribute("WindowRepairAt")
		check(type(repairAt) == "number" and math.abs(repairAt - serverNow()) < 0.5, "B4b heure de la réparation publiée (ouvriers)")
		check(insideA(Q), "B5 l'autre joueur dedans y reste")
		till(at + 10.5)
		check(insideA(Q) and whole(), "B6 toujours dedans après les 10 s, rien ne le ressort")
		at = smash(P)
		advance(1.1)
		place(P, IN)
		local stayed = true
		for _ = 1, 40 do
			advance(FRAME)
			stayed = stayed and insideA(P)
		end
		check(stayed, "B7 il recasse et rentre : plus ressorti en boucle")
		section("capture juste avant les 10 s")
		calm()
		at = smash(P)
		place(P, IN)
		till(at + 5)
		local limit = 0
		local got = caughtInside(P)
		while got ~= nil and got < at + 7.8 and limit < 3 do -- trop tôt : on recommence plus tard
			limit += 1
			calm()
			at = smash(P)
			place(P, IN)
			till(at + 5 + 1.5 * limit)
			got = caughtInside(P)
		end
		print(string.format("  mesure tard : attrapé %.2f s après la casse", (got or 0 / 0) - at))
		check(got ~= nil and got > at + 7.6 and got < at + 10, "B8 attrapé entre 7,6 et 10 s (coup à cheval sur les 10 s)")
		till(got + 2.8)
		check(not insideA(P) and whole(), "B9 sorti quand même, vitrine entière")
		section("recassée par un autre pendant le coup")
		calm()
		at = smash(P)
		advance(1.1)
		place(P, IN)
		advance(0.2)
		got = caughtInside(P)
		check(got ~= nil, "B10 attrapé")
		Window.Rebuild(WIN:GetAttribute("WindowId"))
		local again = smash(Q)
		check(again < got + 2, "B11 recassée par un autre pendant le coup")
		till(got + 2.8)
		check(not insideA(P) and WIN:GetAttribute("Broken") == true, "B12 il est sorti, la nouvelle casse reste ouverte à l'autre")
		till(again + 10.3)
		check(whole(), "B13 entière 10,3 s après la nouvelle casse")
		section("attrapé, puis un autre magasin tout de suite")
		calm()
		at = smash(P)
		advance(1.1)
		place(P, IN)
		advance(0.2)
		got = caughtInside(P)
		check(got ~= nil, "B14 attrapé")
		till(got + 2.8)
		local otherWindow = STORE_B:FindFirstChild("Window")
		local openedAt = nil
		while openedAt == nil and serverNow() < got + 6 do
			pcall(breakStore, P, STORE_B)
			if otherWindow:GetAttribute("Broken") == true then
				openedAt = serverNow()
			else
				advance(0.3)
			end
		end
		print(string.format("  mesure autre magasin : cassé %.2f s après la capture", (openedAt or 0 / 0) - got))
		check(openedAt ~= nil and openedAt < got + 4, "B15 après la capture, il casse un autre magasin sans attendre la fin du chrono")
	else
		check(serverNow() < at + 9.5 and WIN:GetAttribute("Broken") == true, "B3 coupé : sorti, vitrine encore cassée")
		local kicks = 0
		for _ = 1, 3 do
			if serverNow() < at + 9.5 then
				place(P, IN)
				advance(0.3)
				kicks += if insideA(P) then 0 else 1
			end
		end
		print("  mesure capturecoupe : ressorti " .. kicks .. " fois")
		check(kicks >= 2, "B4 coupé : ressorti à chaque entrée (la boucle)")
		till(at + 10.3)
		check(whole(), "B5 coupé : entière à 10,3 s seulement")
	end
end
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

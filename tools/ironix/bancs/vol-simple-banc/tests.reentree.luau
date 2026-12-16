-- Banc vol-simple, point 5 (Cantin 16/12 : « on casse la vitrine, on entre, on ressort, et en rentrant on est téléporté
-- dehors » ; Features.StoreReentryFree, avec NpcWindowRegen) : harnais de vitrepnj (vrais StoreHeistService, WindowService,
-- GuardService). Magasin A : Bounds de z 32 à 58 en x = 65, rue vers −z. Attentes en littéraux.
--   reentree       casse → entre → sort → rentre : jamais sorti de force, pas « fermé pour lui » ; vitrine refaite puis recassée
--                  par un autre joueur : il entre librement
--   reentreecoupe  le code d'avant : à la ré-entrée, sorti de force (« fermé pour lui »)
local SR = A193_SCENARIO
local ONR = SR == "reentree"
local FeatR = sharedModule("Config/Features")
local HeistR = serverModule("StoreHeistService")

check(FeatR.StoreReentryFreeDev == true and (FeatR.StoreReentryFree == true) == ONR and FeatR.NpcWindowRegen == true,
	"R0 Features : StoreReentryFreeDev allumé ; StoreReentryFree " .. (if ONR then "allumé par le banc" else "à false (fichier)") .. " ; NpcWindowRegen allumé")
check(type(HeistR.ReentryFree) == "function" and HeistR.ReentryFree() == ONR, "R0b StoreHeistService.ReentryFree() = " .. tostring(ONR))

local function insideA(player)
	local box = STORE_A:FindFirstChild("Bounds")
	local root = rootOf(player)
	if root == nil then
		return false
	end
	local p = box.CFrame:Inverse() * root.Position
	return math.abs(p.X) <= box.Size.X / 2 and math.abs(p.Y) <= box.Size.Y / 2 and math.abs(p.Z) <= box.Size.Z / 2
end
-- Avance de `seconds` s ; vrai si `player` a quitté le magasin pendant ce temps.
local function stays(player, seconds)
	local t0 = now()
	local out = false
	while now() - t0 < seconds do
		advance(FRAME)
		if not insideA(player) then
			out = true
		end
	end
	return not out
end
local IN, OUT = Vector3.new(65, 3, 45), Vector3.new(65, 3, 20)
local WINDOW_A = STORE_A:FindFirstChild("Window")
local id = STORE_A.Name

advance(2)
local P = thief(speedFor(30))
ensureOpen(P, STORE_A)
check(WINDOW_A:GetAttribute("Broken") == true, "R1 vitrine cassée")
place(P, IN)
check(stays(P, 0.5) and logHas(`{P.Name} entre dans`), "R2 il entre")
place(P, OUT)
advance(0.5)
place(P, IN)
local kept = stays(P, 1)
print(string.format("  mesure %s : resté dedans à la ré-entrée : %s", SR, tostring(kept)))
if ONR then
	check(kept, "R3 casse → entre → sort → rentre : pas téléporté dehors")
	check(not logHas("(fermé pour lui)") and not logHas("rideau baissé pour lui jusqu'à la réouverture"), "R4 aucun « fermé pour lui » (pas de Locked à la sortie)")
	check(logHas("entrée libre tant que la vitrine est cassée (StoreReentryFree)"), "R5 sortie : une ligne StoreReentryFree")
	place(P, OUT)
	advance(0.3)
	place(P, IN)
	check(stays(P, 0.5), "R6 sort et rentre une 2e fois : toujours libre")
else
	check(not kept and logHas(`{P.Name} sorti de {id} (fermé pour lui)`), "R3 coupé : sorti de force à la ré-entrée (le code d'avant)")
	check(not logHas("StoreReentryFree"), "R4 coupé : rien de StoreReentryFree")
end

-- Vitrine refaite (10 s), puis recassée par un autre joueur : entrée libre pour P (rien d'hérité).
place(P, OUT)
local regenAt = STORE_A:GetAttribute("WindowRegenAt")
while type(regenAt) == "number" and Workspace:GetServerTimeNow() < regenAt + 0.5 do
	advance(FRAME)
end
check(WINDOW_A:GetAttribute("Broken") ~= true, "R7 vitrine refaite après le décompte")
local Q = thief(speedFor(30))
if STORE_A:GetAttribute("HeistOpen") == true then
	breakStore(Q, STORE_A)
	advance(1.1)
else
	ensureOpen(Q, STORE_A)
end
check(WINDOW_A:GetAttribute("Broken") == true, "R8 recassée par un autre joueur")
advance(1.2) -- avance du casseur passée
place(P, IN)
check(stays(P, 1), "R9 vitrine recassée : P entre librement (aucun verrou hérité)")

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

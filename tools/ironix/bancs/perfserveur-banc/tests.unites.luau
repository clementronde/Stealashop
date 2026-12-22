-- perfserveur, unites : Guard/Nav seul (vraies fonctions), à la suite de la tête de tests.nav.luau. Attendus écrits ici.
local Nav = Guard._Nav
-- 1. Rayons du corps : 600 lignes au hasard entre des pavés au hasard. L'attendu refait les dix rayons du vigile à la main.
local rng = 12345
local function rand(lo, hi)
	rng = (rng * 1103515245 + 12345) % 2147483648
	return lo + (hi - lo) * rng / 2147483648
end
local same, saved, clearCount, casts = 0, 0, 0, 0
for _ = 1, 600 do
	local walls = {}
	for i = 1, 2 do
		walls[i] = { x = rand(4, 16), z = rand(-6, 6), r = rand(0.2, 1.2), top = rand(1, 6) }
	end
	local function hit(a, b)
		casts += 1
		for _, w in walls do
			for i = 0, 60 do
				local p = a + (b - a) * (i / 60)
				if p.Y <= w.top and math.abs(p.X - w.x) <= w.r and math.abs(p.Z - w.z) <= w.r then
					return true
				end
			end
		end
		return false
	end
	local goal = Vector3.new(20, 0, rand(-6, 6))
	local dir = goal.Unit
	local across = Vector3.new(-dir.Z, 0, dir.X)
	local outline, whole = true, true
	for _, h in { 1.5, 4.5 } do
		for _, side in { 0, 1.8, -1.8, 0.9, -0.9 } do
			local a = Vector3.new(0, h, 0) + across * side
			if hit(a, a + goal) then
				whole = false
				if math.abs(side) ~= 0.9 then
					outline = false
				end
			end
		end
	end
	casts = 0
	local got = outline and Nav.Sweep(Vector3.new(0, 4.5, 0), goal, 0, { 1.5, 4.5 }, 1.8, 2, 0, hit, true)
	if got == whole then
		same += 1
	end
	if whole then
		clearCount += 1
		saved += casts
	end
end
check(same == 600, "U1 six rayons déjà libres : même réponse que les dix rayons (" .. same .. " / 600)")
check(clearCount > 50 and clearCount < 550 and saved == 4 * clearCount, "U2 passage libre : quatre rayons au lieu de dix (" .. clearCount .. " libres)")
-- 2. OutlineDone : seulement si « Default » heurte tout ce que heurte le groupe du vigile.
local fakeRoot = make("Part", { Name = "HumanoidRootPart", Size = Vector3.new(3, 3, 1.5), CFrame = CFrame.new(2000, 4.5, 2000), Anchored = true, CanCollide = false }, Workspace)
local fake = { model = make("Model", { Name = "PsFaux" }), root = fakeRoot, humanoid = { WalkSpeed = 10 }, state = "Patrol", rootHeight = 4.5, agentRadius = 2.5 }
fakeRoot.CollisionGroup = "Default"
check(Nav.OutlineDone(fake) == true, "U3 vigile dans « Default » : oui")
fakeRoot.CollisionGroup = "Guards"
check(Nav.OutlineDone(fake) == true, "U4 vigile dans « Guards » : oui")
COLLISION_GROUPS.PsSeulVigile = true
COLLIDABLE["Default|PsSeulVigile"], COLLIDABLE["PsSeulVigile|Default"] = false, false
advance(5.1)
check(Nav.OutlineDone(fake) == false, "U5 un groupe que seul le vigile heurte : non, tous les rayons")
COLLISION_GROUPS.PsSeulVigile = nil
advance(5.1)
check(Nav.OutlineDone(fake) == true, "U6 groupe retiré : oui")
-- 3. KeepFilter : gardée si identique, refaite sinon.
local a1, a2, a3 = {}, {}, {}
Nav.KeepFilter({ a3 }, true)
check(Nav.KeepFilter({ a1, a2 }, false) == false, "U7 liste neuve : posée")
check(Nav.KeepFilter({ a1, a2 }, false) == true, "U8 même liste : gardée")
check(Nav.KeepFilter({ a1, a2 }, true) == false and Nav.KeepFilter({ a1, a2 }, true) == true, "U9 Guard/Nav rallumé : reposée une fois pour ses rayons")
check(Nav.KeepFilter({ a1, a3 }, true) == false, "U10 un membre change (réapparition) : reposée")
check(Nav.KeepFilter({ a1 }, true) == false, "U11 un joueur parti : reposée")
-- 4. PatrolClear : loin de tous, 2 vérifications par seconde ; un joueur près, un autre but, un mur : tout de suite.
local L = thief(speedFor(20))
place(L, Vector3.new(-200, 3, 500), Vector3.new(0, 0, 1))
local goal = Vector3.new(2060, 0, 2000)
local function boxes(seconds, target, move)
	local n0, t0 = BLOCKCASTS, now()
	while now() - t0 < seconds - 1e-6 do
		Nav.NewStep()
		Nav.PatrolClear(fake, target, now())
		if move then
			fakeRoot.CFrame = CFrame.new(fakeRoot.Position + Vector3.new(1, 0, 0))
		end
		advance(0.1)
	end
	return BLOCKCASTS - n0
end
local far = boxes(3, goal, true)
check(far >= 5 and far <= 7, "U12 loin : 2 vérifications par seconde (" .. far .. " en 3 s)")
place(L, Vector3.new(2000, 3, 2290), Vector3.new(0, 0, 1))
local near = boxes(1, goal, false)
check(near >= 9, "U13 un joueur à moins de 300 studs : 10 par seconde (" .. near .. " en 1 s)")
place(L, Vector3.new(-200, 3, 500), Vector3.new(0, 0, 1))
advance(1)
Nav.NewStep()
check(Nav.PatrolClear(fake, goal, now()) == true, "U14 libre")
local n1 = BLOCKCASTS
Nav.NewStep()
Nav.PatrolClear(fake, goal + Vector3.new(0, 0, 5), now())
check(BLOCKCASTS == n1 + 1, "U15 autre but : revérifié")
Nav.NewStep()
Nav.PatrolClear(fake, goal, now())
local n2 = BLOCKCASTS
fakeRoot.CFrame = CFrame.new(fakeRoot.Position + Vector3.new(0, 0, 1))
Nav.NewStep()
Nav.PatrolClear(fake, goal, now())
check(BLOCKCASTS == n2 + 1, "U16 écarté de la ligne d'un stud : revérifié")
local wall = make("Part", { Name = "PsMur", Anchored = true, CanCollide = true, CanQuery = true, Size = Vector3.new(1, 12, 12), CFrame = CFrame.new(2050, 6, 2001) }, Workspace)
advance(0.5)
Nav.NewStep()
check(Nav.PatrolClear(fake, goal, now()) == false, "U17 un mur posé : vu une demi-seconde après au plus")
Nav.NewStep()
check(Nav.PatrolClear(fake, goal, now()) == false, "U18 passage bouché : jamais retenu comme libre")
wall:Destroy()
-- 5. Les vrais rayons et la vraie boîte de Clear et de Reach.
local at = fakeRoot.Position
Nav.NewStep()
check(Nav.Clear(fake, goal) == true and Nav.Reach(fake, goal, true) == true, "U19 mur retiré : libre")
local plank = make("Part", { Name = "PsPlanche", Anchored = true, CanCollide = true, CanQuery = true, Size = Vector3.new(1, 0.2, 12), CFrame = CFrame.new(2050, 3, 2000) }, Workspace)
check(Nav.Reach(fake, goal, true) == false, "U20 planche fine entre les hauteurs des rayons : vue par la boîte, rayons déjà faits compris")
plank:Destroy()
-- Une pièce qui touche déjà le bord de la boîte au départ (Blockcast l'ignore) et barre le rayon de flanc.
local half = Nav.HalfWidth(fake)
local flank = make("Part", { Name = "PsFlanc", Anchored = true, CanCollide = true, CanQuery = true, Size = Vector3.new(2, 9, 1),
	CFrame = CFrame.new(at.X + 1.03, 4.5, at.Z + half + 0.4) }, Workspace)
local n3 = BLOCKCASTS
Nav.NewStep()
check(Nav.Clear(fake, Vector3.new(goal.X, 0, at.Z)) == false, "U21 flanc barré dès le départ : vu par le rayon de flanc")
flank:Destroy()
check(Nav.Clear(fake, Vector3.new(goal.X, 0, at.Z)) == false, "U22 même pas, même place, même but : la réponse gardée")
Nav.NewStep()
check(Nav.Clear(fake, Vector3.new(goal.X, 0, at.Z)) == true and BLOCKCASTS == n3 + 1, "U23 pas suivant : refait")
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

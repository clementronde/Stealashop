-- perfserveur, ronde : à la suite de la tête de tests.nav.luau (la Supérette du banc, A* à grille). Le vrai vigile de ronde du
-- 1er magasin fait son tour dans cette Supérette (rayons à contourner : lignes droites et chemins). Déroulé fixe :
--   loin   30 s, aucun joueur à moins de 300 studs ; pres   30 s, un joueur à 200 studs ; puis il est
--   téléporté à côté du vigile ; un rayon posé d'un coup barre sa ligne ; un vol, la poursuite, l'abandon, le retour à pied.
local G = Guard
local store = STORE_A
local model
for _ = 1, 600 do
	advance(FRAME)
	local active = Workspace:FindFirstChild("ActiveGuards")
	for _, m in (if active then active:GetChildren() else {}) do
		if m:GetAttribute("GuardPatrol") == true and model == nil and (m.HumanoidRootPart.Position - store:FindFirstChild("Bounds").Position).Magnitude < 60 then
			model = m
		end
	end
	if model then
		break
	end
end
check(model ~= nil, "P1 un vigile de ronde dans le 1er magasin")
local root = model.HumanoidRootPart
-- Ses points sont changés une fois, dans la vraie table de la ronde (GuardService garde celle que DayPatrol.Points rend).
check(PS_POINTS ~= nil and #PS_POINTS > 0, "P2 la ronde du vigile est celle du banc")
root.CFrame = CFrame.new(PS_POINTS[1].X, root.Position.Y, PS_POINTS[1].Z)
buildGrid()
PATH_VIA250 = gridPath
local L = thief(speedFor(20))
place(L, Vector3.new(-200, 3, 500), Vector3.new(0, 0, 1))
advance(1)
local function phase(name, seconds)
	local a, t0, walked, last = psDepuis(), now(), 0, root.Position
	while now() - t0 < seconds do
		advance(FRAME)
		walked += flatv(root.Position - last).Magnitude
		last = root.Position
	end
	psComptes(name, PS_FRAMES - a.f, a)
	return walked, (RAYCASTS - a.r + BLOCKCASTS - a.b) / seconds
end
local farWalk, farCasts = phase("ronde, joueur à plus de 300 studs", 30)
check(farWalk > 100, "P3 il fait sa ronde (" .. fmt(farWalk) .. " studs en 30 s)")
place(L, Vector3.new(340, 3, Z0 - 200), Vector3.new(0, 0, 1))
local nearWalk, nearCasts = phase("ronde, joueur à 200 studs", 30)
check(nearWalk > 100, "P4 il fait sa ronde, joueur près (" .. fmt(nearWalk) .. " studs)")
print(string.format("LOINPRES %.1f %.1f", farCasts, nearCasts))
-- Un rayon barre soudain la ligne droite, joueur loin puis près.
place(L, Vector3.new(-200, 3, 500), Vector3.new(0, 0, 1))
local blocker = box("Shelf_Pose", 336, 0, -9, 345, 7.5, -7)
buildGrid()
advance(12)
blocker:Destroy()
buildGrid()
-- Le joueur arrive d'un coup à côté de lui.
place(L, Vector3.new(root.Position.X + 6, 3, root.Position.Z), Vector3.new(0, 0, 1))
advance(3)
place(L, Vector3.new(-200, 3, 500), Vector3.new(0, 0, 1))
advance(8)
PATH_VIA250 = nil
-- Un vol : poursuite, abandon (portage fini), essoufflement, retour à pied, ronde reprise.
nextStore() -- le 2e magasin : son vigile de ronde fait le tour ordinaire
local Pl, chaser = start249(speedFor(30))
check(chaser ~= nil, "P5 un vol : un vigile poursuit")
advance(3)
finish({ P = Pl })
local a = psDepuis()
advance(30)
psComptes("retour après un vol", PS_FRAMES - a.f, a)
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))

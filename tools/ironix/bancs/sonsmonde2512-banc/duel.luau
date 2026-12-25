local NAMES = { "Duel_Start", "Duel_Tick", "Duel_Win", "Duel_Lose" }
posed(make, ASSETS, NAMES)
startViewer(true)
local ServerNet = requireModule(SHARED:FindFirstChild("Net"):FindFirstChild("Net"), "server")
local function counts(from)
	return `{#heard("Duel_Start", from)} {#heard("Duel_Tick", from)} {#heard("Duel_Win", from)} {#heard("Duel_Lose", from)}`
end
-- Verrou avec Eve dedans ; rend l'heure (serveur) d'ouverture de l'écran et l'heure du banc au verrou.
local function begin()
	moveTo(ada, P(0, 3, -20))
	moveTo(eve, P(0, 3, 4))
	advance(0.2)
	local from = now()
	lock(600)
	advance(0.05)
	local list = duels(eve)
	return list[#list].args[3], from
end
local MINE = VOIT ~= "tiers" and ON
local function expect(from, thief, owner, text)
	local want = if not MINE then "0 0 0 0" elseif VOIT == "voleuse" then thief else owner
	local got = counts(from)
	ok(got == want, `{text} : départ, tics, gagné, perdu = {got} (attendu {want})`)
end
enter(eve, S.center)

section("les 15 s tenues")
local opens, from = begin()
advanceUntil(opens - 0.05)
expect(from, "0 0 0 0", "0 0 0 0", "avant l'ouverture")
advanceUntil(opens + 1.2)
expect(from, "1 0 0 0", "1 0 0 0", "écran ouvert : le départ seul, pas de tic pendant l'écran")
advanceUntil(opens + 1.4)
expect(from, "1 1 0 0", "1 1 0 0", "écran fini : premier tic (« 15 s »)")
advanceUntil(opens + 1.3 + 14.9)
expect(from, "1 15 0 0", "1 15 0 0", "à 1 s de la fin : quinze tics")
local ticks, even = heard("Duel_Tick", from), true
for i = 2, #ticks do
	even = even and math.abs(ticks[i].t - ticks[i - 1].t - 1) < 0.1
end
ok(even, "un tic par seconde, jamais deux")
advanceUntil(opens + 1.3 + 15.4)
expect(from, "1 15 1 0", "1 15 0 1", "encore dedans à la fin : Eve gagne, Ada perd")
advance(20)
expect(from, "1 15 1 0", "1 15 0 1", "20 s après : rien de plus")

section("frappée dehors")
unlock()
moveTo(eve, FRONT * 60) -- ressortie : un nouveau verrou la renferme
advance(1)
opens, from = begin()
advanceUntil(opens + 1.3 + 3.5)
moveTo(ada, P(0, 3, 0))
holdBat(ada)
advance(0.1)
local hit = swing(ada, eve)
advance(0.5)
ok(hit and stateOf(eve) == nil, "Ada sort Eve")
expect(from, "1 4 0 1", "1 4 1 0", "le coup : Eve perd, Ada gagne, plus de tic")
advance(16)
expect(from, "1 4 0 1", "1 4 1 0", "16 s après : rien de plus")

section("projetée par la vitre à la dernière seconde : le verdict au coup, pas à l'arrivée")
unlock()
advance(62)
opens, from = begin()
advanceUntil(opens + 1.3 + 14.5)
ServerNet.Server.GlassThrow:FireAll("Throw", bounds, Vector3.new(0, 5, 0), Vector3.new(0, 0, -1), eve, ada, true)
advance(0.2)
expect(from, "1 15 0 1", "1 15 1 0", "au coup : Eve perd, Ada gagne")
advance(3) -- encore en vol quand les 15 s passent
expect(from, "1 15 0 1", "1 15 1 0", "15 s passées pendant le vol : pas de second verdict")

section("boutique plus verrouillée avant la fin")
unlock()
moveTo(eve, FRONT * 60)
advance(62)
opens, from = begin()
advanceUntil(opens + 1.3 + 2.5)
unlock()
advance(16)
expect(from, "1 3 0 0", "1 3 0 0", "verrou parti : plus de tic, pas de verdict")
ok(not logHas("[LockDuelController]", "WARN"), "aucune erreur du contrôleur")
ok(not logHas("Duel_", "WARN"), "aucun avertissement pour un son absent")
fin()

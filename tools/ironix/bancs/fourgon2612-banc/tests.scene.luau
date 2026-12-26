--!nocheck
-- Interrupteur allumé. Plans et instants : la scène du camion (Clément), en littéraux, posés sur la place du fourgon.
advance(1)
section("A. Annonce, puis départ")
callVan()
local position, spawned = vanAttrs()
check(position ~= nil and close(position, VAN_AT, 0.01) and spawned == nil and fourgon() == nil, `annoncé, pas encore parti ({position})`)
check(#STREAMS == 1 and STREAMS[1].timeout == 1 and close(STREAMS[1].position, VAN_AT, 0.01), "la rue est demandée, 1 s au plus")
check(AV.IsActive() and AV.HoldsTruck() and not Scene.IsPlaying() and not safeOf(ALICE), "compté comme en route, personne protégé")
callVan()
advance(0.95)
check(fourgon() == nil, "0,95 s : toujours pas là")
advance(0.1)
check(fourgon() ~= nil and #CollectionService:GetTagged("ArmoredVan") == 1 and vanAge() < 0.07, "une seconde après, un seul fourgon, malgré les deux demandes")
check(Scene.IsPlaying() and safeOf(ALICE) and safeOf(BOB) and HUD.Enabled == false, "la caméra part, spectateurs protégés, HUD caché")
check(near(fourgon():GetAttribute("PathPoint_1").X, 45.7475, 0.01), "VanPosition était sa vraie place de départ")

section("B. Déroulé : les plans du camion, sur un fourgon qui roule")
MOVES = 0
advance(0.6 - vanAge())
check(MOVES >= 5, "le joueur ne marche pas")
check(SCREEN.Enabled and ui("Scene.Banner").Visible and ui("Scene.Banner.EventTitle").Text == "ARMORED VAN !" and ui("Scene.Banner.EventText").Text == "", "bandeau : ARMORED VAN !")
check(ui("Scene.Banner.FaceIncoming.TitleShadow").Text == "ARMORED VAN !" and ui("Scene.Banner.Pop.EventIcon").Image == "rbxassetid://132055595343927", "ombre et icône du fourgon")
check(ui("Scene.SkipLabel").Visible and not ui("Scene.Prompt").Visible, "« Tap to skip » là, pas encore la consigne")
for _, plan in {
	{ 1.25, Vector3.new(5.28, 8.5, -10), 64 }, { 2.105, Vector3.new(13.06, 9.5, -13), 60 },
	{ 2.505, Vector3.new(17.83, 12, -14), 56 }, { 4.005, Vector3.new(27.47, 11.5, -14), 53 },
} do
	if plan[1] == 4.005 then
		advance(3.9 - vanAge())
		check(ui("Scene.Prompt").Visible and ui("Scene.Prompt.HitText").Visible and ui("Scene.Prompt.HitText").Text == "Break it together !" and ui("Scene.Prompt.CratesText").Text == "" and ui("Scene.Bat").Visible, "Break it together ! et la batte")
	end
	advance(plan[1] - vanAge())
	local eye = CAMERA.CFrame.Position
	check(close(eye, plan[2], 0.35) and near(CAMERA.FieldOfView, plan[3], 0.3), `{plan[1]} s : plan au fourgon ({eye}, {CAMERA.FieldOfView})`)
	check(near(fourgon():GetPivot().Position.X, 45.7475 + SPEED * plan[1], 0.15), `… qui roule ({fourgon():GetPivot().Position.X})`)
	if plan[1] == 2.505 then check(not ui("Scene.Prompt").Visible and ui("Scene.Banner.FaceIncoming").Visible and not ui("Scene.Banner.FaceCrash").Visible, "ni CRASH, ni CRATES") end
end
check(heard("SFX_TruckHit") == 0 and heard("SFX_TruckAlarm") == 0 and find("TruckSmoke") == nil and CAMERA:FindFirstChild("BOX_Rare") == nil, "rien du camion : ni choc, ni alarme, ni fumée, ni caisses")
advance(4.5 - vanAge())
check(Scene.IsPlaying() and safeOf(ALICE), "4,50 s : encore en scène")
advance(4.62 - vanAge())
check(leftovers() == "" and last() == "End" and done() == 1 and screenBack(), `4,555 s : caméra, HUD, marche et écran du camion rendus ({last()}) {leftovers()}`)
advance(0.15)
check(not safeOf(ALICE) and not safeOf(BOB), "protection finie avant 4,8 s")
check(Controller.GetState().Van == 1 and Controller.GetState().Played == 0 and Controller.GetState().Vault == 0, "une scène de fourgon, aucune autre")
check(fourgon() ~= nil and vanAge() ~= nil, "le fourgon continue sa route")
local camera = CAMERA.CFrame
advance(2)
check(cfClose(CAMERA.CFrame, camera) and next(BINDS) == nil, "la caméra ne bouge plus")

section("C. Ce que le joueur voit : le fourgon au même endroit de l'écran qu'un camion immobile")
cleanVan()
vanTo(2.6)
local sight = {}
ON_FRAME = function()
	if Scene.IsPlaying() and vanAge() < 4 then
		table.insert(sight, CAMERA.CFrame:PointToObjectSpace(fourgon():GetPivot().Position + Vector3.new(0, 9, 0)))
	end
end
advance(1.3)
ON_FRAME = nil
local worst = 0
for i = 2, #sight do worst = math.max(worst, (sight[i] - sight[i - 1]).Magnitude) end
check(#sight > 60 and worst < 0.12, `suivi sans saut : {worst} stud au plus par image`)
local before, jump = CAMERA.CFrame.Position, 0
ON_FRAME = function()
	jump = math.max(jump, (CAMERA.CFrame.Position - before).Magnitude)
	before = CAMERA.CFrame.Position
end
advance(4.08 - vanAge())
ON_FRAME = nil
check(jump < 1, `le retour part du fourgon où il en est : {jump} stud au plus par image`)

section("D. Joueur occupé : pas de caméra, le fourgon part quand même")
local function alice(name, value) return function() ALICE:SetAttribute(name, value) end end
local REFUSALS = {
	{ "objet porté", alice("Carrying", "Item"), "Heist" }, { "dans un magasin qu'il braque", alice("StealthStore", "Z1"), "Heist" },
	{ "poursuivi", function() BUSY.Chased = true end, "Chased" }, { "ouvre une caisse", alice("RevealProtected", true), "Unbox" },
	{ "tuto", alice("TutorialStep", 2), "Tutorial" }, { "assommé", alice("BatStun", "Stun"), "Down" },
	{ "fenêtre ouverte", function() WINDOW.Enabled = true end, "Window" }, { "on vole sa boutique", function() BUSY.Alert = true end, "Robbed" },
}
for _, when in { "avant l'annonce", "entre l'annonce et le départ" } do
	for _, case in REFUSALS do
		cleanVan()
		if when == "avant l'annonce" then case[2]() callVan() else callVan() advance(0.5) case[2]() end
		local before, scenes = CAMERA.CFrame, Controller.GetState().Van
		advance(1.4)
		check(not Scene.IsPlaying() and Controller.GetState().Van == scenes and cfClose(CAMERA.CFrame, before) and leftovers() == "", `{case[1]}, {when} : caméra pas touchée {leftovers()}`)
		check(last() == case[3] and done() == 1 and not safeOf(ALICE) and fourgon() ~= nil, `… raison {last()}, pas protégé, le fourgon roule`)
	end
end
for _, case in { { "rue pas arrivée en 1 s", function() STREAM_TIME = 5 end }, { "chargement refusé", function() STREAM_ERROR = true end } } do
	cleanVan()
	case[2]()
	callVan()
	advance(1.4)
	check(not Scene.IsPlaying() and last() == "Street" and not safeOf(ALICE) and fourgon() ~= nil, `{case[1]} : pas de caméra ({last()})`)
end
cleanVan()
local hide = CollectionService:GetInstanceAddedSignal("ArmoredVan"):Connect(function(model) CollectionService:RemoveTag(model, "ArmoredVan") end)
callVan()
advance(1.05)
check(Scene.IsPlaying(), "fourgon pas encore reçu : la caméra part")
advance(1.35 - vanAge())
hide:Disconnect()
check(leftovers() == "" and last() == "NoTruck" and screenBack(), `toujours pas là à 1,25 s : rendue ({last()}) {leftovers()}`)

section("E. Arrêts en pleine scène")
local STOPS = {
	{ "objet porté", alice("Carrying", "Item"), "Heist" }, { "poursuite", function() BUSY.Chased = true end, "Chased" },
	{ "caisse qui s'ouvre", alice("RevealProtected", true), "Unbox" }, { "coup de batte", alice("BatStun", "Stun"), "Down" },
	{ "vol de sa boutique", function() BUSY.Alert = true end, "Robbed" }, { "un clic", tap, "Skip", true },
	{ "mort", function() local h = ALICE.Character:FindFirstChildOfClass("Humanoid") h.Health = 0 h.Died:Fire() end, "Dead" },
	{ "fourgon cassé", function() callVan("Break") end, "Gone", false, true }, { "fourgon échappé", function() callVan("Escape") end, "Gone", false, true },
	{ "STOP de l'admin", function() check(AV.Stop() == true, "STOP accepté") flush() end, "Gone", false, true },
	{ "la nuit tombe", function() NIGHT._set("Night", 60) flush() end, "Gone", false, true },
}
for _, moment in { 0.5, 2.2, 4.2 } do
	for _, case in STOPS do
		if case[4] and moment < 1 then continue end
		cleanVan()
		vanTo(moment)
		check(Scene.IsPlaying() and safeOf(ALICE), `{case[1]} à {moment} s : la scène tournait, joueur protégé`)
		case[2]()
		advance(FRAME)
		check(leftovers() == "" and last() == case[3] and done() == 1 and screenBack(), `… tout est rendu à l'image même ({last()}, {done()}) {leftovers()}`)
		advance(0.15)
		check(not safeOf(ALICE), "… la protection tombe")
		local at, since = vanAttrs()
		if case[5] then check(at == nil and since == nil and not safeOf(BOB), "… plus d'attribut, plus de protection") else check(at ~= nil and since ~= nil, "… le fourgon roule toujours") end
	end
end

section("F. Passer : la règle du camion")
cleanVan()
callVan()
local nextAt, presses = 0.05, 0
ON_FRAME = function()
	local t = vanAge()
	if t and Scene.IsPlaying() and t >= nextAt then
		nextAt += 0.2
		presses += 1
		INPUT.InputBegan:Fire({ UserInputType = Enum.UserInputType.Keyboard, KeyCode = if t < 0.7 then Enum.KeyCode.Space else Enum.KeyCode.W, Position = Vector3.new(0, 0, 0) })
		tap()
	end
end
advance(1.05)
advance(4.65 - vanAge())
ON_FRAME = nil
check(last() == "End" and done() == 1 and presses >= 22, `marche, saute et frappe : vue en entier ({last()}, {presses})`)
cleanVan()
vanTo(0.7)
tap()
check(Scene.IsPlaying(), "un clic à 0,70 s ne la passe pas")
advance(1.4 - vanAge())
tap()
check(leftovers() == "" and last() == "Skip" and screenBack(), `un clic neuf à 1,40 s la passe ({last()})`)

section("G. Protection : jamais plus longue que la scène")
cleanVan()
local held, most = {}, 0
ON_FRAME = function()
	for _, player in { ALICE, BOB } do
		held[player] = if safeOf(player) then (held[player] or 0) + FRAME else 0
		most = math.max(most, held[player])
	end
end
RENDER = false -- fenêtre réduite : ce client ne dit jamais qu'il a fini
callVan()
advance(8)
RENDER = true
ON_FRAME = nil
check(most > 4.3 and most <= 4.7, `client muet : {most} s, celle du camion (4,555 s, au pas de 0,1 s près)`)
cleanVan()
vanTo(1)
moveTo(BOB, Vector3.new(-10, 3, 10))
advance(0.15)
check(not safeOf(BOB) and safeOf(ALICE), "qui bouge la perd")

section("H. Avec le camion et le coffre : une seule scène")
cleanVan()
call(2)
advance(1.2)
advance(0.5 - age())
check(Scene.IsPlaying() and safeOf(ALICE), "scène du camion en cours")
callVan() -- à la main : l'horaire, lui, ne fait jamais partir le fourgon avec un camion
advance(1.1)
check(fourgon() ~= nil and vanAttrs() == nil and vanAge() == nil and Scene.IsPlaying(), "le fourgon part sans scène, celle du camion continue")
check(ui("Scene.Banner.EventTitle").Text == "TRUCK INCOMING !" and screenBack(), "… avec ses textes")
advance(4.5 - age())
check(Scene.IsPlaying() and safeOf(ALICE), "… jusqu'à sa fin")
advance(0.3)
check(last() == "End" and not safeOf(ALICE) and leftovers() == "", `… puis tout est rendu ({last()}) {leftovers()}`)
cleanVan()
vanTo(1)
callVan("Escape")
advance(0.2)
spawnVault()
advance(1.2)
check(coffre() ~= nil and Scene.IsPlaying() and safeOf(ALICE), "le coffre a sa scène après un fourgon parti")
check(SCREEN.Enabled == false, "… sans l'écran du camion")
cleanVan()
vanTo(4.7)
spawnVault()
advance(1.1)
check(Scene.IsPlaying() and safeOf(ALICE), "scène du coffre, fourgon en route")
advance(1)
callVan("Escape")
advance(0.05)
check(Scene.IsPlaying() and safeOf(ALICE), "le fourgon s'échappe : la scène du coffre et sa protection continuent")
advance(3 - vaultAge())
check(last() == "End" and leftovers() == "", `… jusqu'au bout ({last()})`)

section("I. Annulé pendant l'annonce")
cleanVan()
callVan()
advance(0.5)
check(AV.Stop() == true and vanGone() and not AV.IsActive(), "STOP pendant l'annonce : plus rien d'annoncé")
advance(2)
check(vanGone() and AV.Stop() == false and not Scene.IsPlaying(), "… il ne part pas")
callVan()
advance(0.5)
FLAGS.VanCutscene = false
advance(0.7)
local at, since = vanAttrs()
check(fourgon() ~= nil and at == nil and since == nil and not Scene.IsPlaying() and not safeOf(ALICE), "coupé à chaud pendant l'annonce : il part, sans scène")
FLAGS.VanCutscene = true
cleanVan()
check(logCount("ArmoredVanService]", "WARN") == 0, "aucun avertissement du service")
clearLog()
check(WARNED == 0, `aucun avertissement du client ({WARNED})`)

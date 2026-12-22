--!nocheck
-- L-953 : MUS_Heist pendant l'ouverture. Braquage : attribut StealthStore du joueur (HeistController.InHeist, qui rend faux
-- dès que RevealProtected est posé) ; ouverture : vraies musicDuck, handOverPick et finish de RevealController.
local FRAME = 1 / 30
addMusic("MUS_Heist", 0.4)
addSfx("Heist_Breath", { Volume = 0.3 })
local alice = newPlayer("Alice")
spawnCharacter(alice, Vector3.new(zoneMiddle(3), 3, 0))
startClient(alice)
local Controller = clientModule("MusicController")
local function state() return Controller.GetState() end
local function heist() return state().Levels["MUS_Heist"] or 0 end
local function copyOf(name)
	for _, child in SoundService:GetDescendants() do
		if child:IsA("Sound") and child.Name == name then
			return child
		end
	end
	return nil
end
local function breath()
	local copy = copyOf("Heist_Breath")
	return if copy and copy.Playing then copy.Volume else 0
end
-- Avance de `seconds`, image par image : plus petite part de MUS_Heist vue.
local function lowest(seconds)
	local low = 1
	for _ = 1, math.floor(seconds / FRAME + 0.5) do
		advance(FRAME)
		low = math.min(low, heist())
	end
	return low
end

-- Vraies fonctions de RevealController autour d'une scène (mêmes noms que ses variables).
local RC = SOURCES["client/Controllers/RevealController.luau"]
local function extract(name)
	local s = string.find(RC, "\nlocal function " .. name .. "(", 1, true)
	assert(s, name .. " introuvable")
	local e = string.find(RC, "\nend\n", s, true)
	return string.sub(RC, s + 1, e + 4)
end
local nothing = function() end
local scenes, order = {}, {}
local names = { "takeCamera", "giveCamera", "releaseOpener", "stopV29", "stopCinema", "stopTrack", "stopFocus", "startReturn", "playSound", "showHidden", "hideLocal", "sayOnce" }
local chunk = assert(loadstring("local sibling, scenes, order, nothing = ...\nlocal finished, picksFinished = 0, 0\nlocal Unbox, Chest, CinemaV29Scene, CinemaV22Scene, Shelf, RevealGrow, IS_STUDIO = nil, nil, nil, nil, { Forget = nothing }, { SetPending = nothing }, false\nlocal "
	.. table.concat(names, ", ") .. " = " .. string.rep("nothing, ", #names - 1) .. "nothing\n"
	.. extract("musicDuck") .. extract("finish") .. extract("handOverPick") .. "return musicDuck, finish, handOverPick\n", "=RevealController (extrait)"))
local musicDuck, finish, handOverPick = chunk(function(name) return if name == "MusicController" then Controller else nil end, scenes, order, nothing)
local function openScene(id, pick, opener)
	local scene = { id = id, opener = opener, pick = pick, payload = { RevealId = id, SlotName = "ShelfSlot_01" }, connections = {}, hidden = {}, created = {} }
	scenes[id] = scene
	table.insert(order, id)
	musicDuck(scene, true) -- la ligne de `begin`
	return scene
end
check(string.find(RC, "\n\tstarted += 1\n\tmusicDuck(scene, true)", 1, true) ~= nil, "O0 begin prévient la musique dès la scène créée, crochetage compris")

advance(3)
local bg = state().Track
check(bg ~= nil and bg ~= "MUS_Heist", `O1 le fond joue ({bg})`)
alice:SetAttribute("StealthStore", "STORE_Z3_Test")
advance(3)
check(state().Track == "MUS_Heist" and heist() == 1, `O2 en braquage : MUS_Heist pleine ({state().Track}, {heist()})`)
check(math.abs(breath() - 0.3) < 1e-3, `O3 respiration au volume de Clément ({breath()})`)
local copy = copyOf("MUS_Heist")
copy.TimePosition = 42

section("Ouverture en plein braquage : crochetage, film, fuite")
alice:SetAttribute("RevealProtected", true)
openScene("R1", true, true)
local low = lowest(4)
if ON then
	check(low == 1 and state().Track == "MUS_Heist", `O4 crochetage (4 s) : MUS_Heist ne baisse jamais (au plus bas {low})`)
	check(breath() == 0, `O5 pas de respiration pour la seule ouverture ({breath()})`)
else
	check(low == 0 and state().Track == bg, `O4 coupé : MUS_Heist retombe, le fond revient, comme avant ({state().Track}, {low})`)
end
handOverPick("R1")
openScene("R1", false, true)
low = lowest(6)
finish(scenes["R1"], "fin")
low = math.min(low, lowest(1)) -- le serveur n'a pas encore rendu la main
if ON then
	check(low == 1, `O6 film (6 s) puis attente du serveur (1 s) : toujours pleine ({low})`)
end
alice:SetAttribute("RevealProtected", nil)
low = lowest(2)
if ON then
	check(low == 1 and copy.TimePosition == 42, `O7 retour à la fuite : pleine, sans repartir du début ({low}, tête à {copy.TimePosition})`)
	check(math.abs(breath() - 0.3) < 1e-3, `O8 la respiration revient avec le braquage ({breath()})`)
else
	check(copy.TimePosition == 0, `O7 coupé : MUS_Heist repart du début à la fuite, comme avant (tête à {copy.TimePosition})`)
end

section("Fin du braquage, annulation, spectateur")
alice:SetAttribute("StealthStore", nil)
advance(3)
check(heist() == 0 and state().Track == bg, `O9 plus de braquage : le fond revient ({state().Track})`)
alice:SetAttribute("RevealProtected", true)
openScene("R2", false, true)
advance(0.5) -- 0,25 s de relevé au plus et 0,18 s de fondu
if ON then
	check(state().Track == "MUS_Heist" and heist() == 1, `O10 ouverture sans braquage : MUS_Heist pleine en 0,18 s ({heist()})`)
	check(breath() == 0, `O11 toujours sans respiration ({breath()})`)
else
	check(state().Track == bg and heist() == 0, "O10 coupé : le fond reste")
end
alice:SetAttribute("RevealProtected", nil)
finish(scenes["R2"], "annulée")
advance(3)
check(heist() == 0 and state().Track == bg, `O12 annulée : le fond revient, rien ne reste bloqué ({state().Track})`)
openScene("R3", false, false)
advance(1)
check(state().Track == bg and heist() == 0, "O13 ouverture d'un autre joueur : rien chez moi")
finish(scenes["R3"], "fin")

section("Une alerte garde sa priorité")
addMusic("MUS_Chase", 0.4)
advance(0.5)
openScene("R4", false, true)
advance(1)
local guard = make("Model", { Name = "Guard_Z3" }, folder(Workspace, "ActiveGuards"))
local root = make("Part", { Name = "HumanoidRootPart", Anchored = true, CFrame = CFrame.new(zoneMiddle(3) + 20, 3, 0) }, guard)
guard.PrimaryPart = root
guard:SetAttribute("TargetUserId", alice.UserId)
serverFire("ChaseState", alice, true, guard)
advance(3)
check(state().Track == "MUS_Chase", `O14 poursuite pendant l'ouverture : MUS_Chase ({state().Track})`)
summary()

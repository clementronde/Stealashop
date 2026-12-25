-- Banc sonscasse2512 : voir run.sh. Attentes à la main : Impact 1 = Loading_GlassHit1, Impact 2 = Loading_GlassHit2, chute des derniers
-- morceaux = Loading_GlassBreak ; rien d'autre ; SKIP : le son en cours éteint en 0,1 s.
local checks, fails = 0, 0
local function check(cond, label, detail)
	checks += 1
	if not cond then
		fails += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	elseif VERBOSE then
		print("ok    " .. label)
	end
end
local NAMES = { "Loading_GlassHit1", "Loading_GlassHit2", "Loading_GlassBreak" }
local LENGTHS = { 0.9, 1.1, 2.2 } -- le dernier dépasse la fermeture, comme le sien
local VOLUMES = { 0.31, 0.42, 0.53 }

-- opts.sounds : noms posés dans Assets/Sounds/UI ; nil, dossier absent. opts.soundStuck : jamais chargés ; opts.soundError : leur
-- préchargement échoue ; opts.playError : Play lève une erreur.
function poserSons(w, opts)
	w.played = {}
	w.services.SoundService = node("SoundService", "SoundService", w.game)
	if opts.sounds then
		local ui = node("Folder", "UI", node("Folder", "Sounds", w.ReplicatedStorage.Assets))
		for index, name in NAMES do
			if table.find(opts.sounds, name) then
				node("Sound", name, ui, {
					Volume = VOLUMES[index], TimeLength = LENGTHS[index], TimePosition = 0, IsLoaded = false, IsPlaying = false, PlaybackSpeed = 1,
					Play = function(self)
						if opts.playError then error("son cassé") end
						self.IsPlaying, self.StartedAt = true, NOW
						table.insert(w.played, { name = self.Name, t = NOW, volume = self.Volume, speed = self.PlaybackSpeed, from = self.Parent, sound = self })
					end,
				})
			end
		end
	end
	local provider = w.services.ContentProvider
	local preload = provider.PreloadAsync
	provider.PreloadAsync = function(self, list, callback)
		if list[1] and list[1].ClassName == "Sound" and list[1].Parent == w.services.SoundService then
			if opts.soundError then error("préchargement cassé") end
			fakeTask.wait(if opts.soundStuck then 1000 else 0.4)
			for _, sound in list do sound.IsLoaded = true end
			return
		end
		preload(self, list, callback)
	end
end
-- Position et fin des sons, à chaque image.
local base = advance
function advance(seconds, each)
	base(seconds, function()
		for _, shot in W.played do
			local sound = shot.sound
			if sound.IsPlaying then
				sound.TimePosition = NOW - sound.StartedAt
				if sound.TimePosition >= sound.TimeLength then sound.IsPlaying = false end
				if sound.Destroyed and shot.cut == nil then
					shot.cut = NOW - shot.t
					sound.IsPlaying = false
				end
			end
		end
		if each then each() end
	end)
end
local function momentAt(w, name, rank)
	for _, m in w.moments do
		if m.name == name and m.rank == rank then return m.t end
	end
	return nil
end
local function story(w) -- tout ce que voit le joueur, à l'image près
	local list = {}
	for _, m in w.moments do table.insert(list, string.format("%s%d@%.3f", m.name, m.rank, m.t)) end
	table.insert(list, string.format("jeu@%.3f", if w.done[1] then w.done[1].t else -1))
	return table.concat(list, " ")
end
local function warned(w, text)
	for _, line in w.warns do
		if string.find(line, text, 1, true) then return true end
	end
	return false
end
local function playedNames(w)
	local list = {}
	for _, shot in w.played do table.insert(list, shot.name) end
	return table.concat(list, " ")
end

-- 1. Sans son : la référence, celle d'aujourd'hui ----------------------------------------------------------------
local w = launch({ seen = false })
advance(15)
local reference = story(w)
check(momentAt(w, "Impact", 1) ~= nil and momentAt(w, "Impact", 2) ~= nil and momentAt(w, "Drop", 1) ~= nil and #w.done == 1, "sans son : la casse entière, puis le jeu", reference)
check(#w.played == 0 and #w.services.SoundService:GetChildren() == 0 and #w.warns == 0 and ERRORS == 0, "dossier absent : rien, ni copie, ni avertissement, ni erreur", w.warns[1])

-- 2. Les trois sons ------------------------------------------------------------------------------------------------
w = launch({ seen = false, sounds = NAMES })
local leftOpen = nil
advance(15, function()
	if #w.done == 1 and leftOpen == nil then
		leftOpen = w.played[3] ~= nil and w.played[3].sound.IsPlaying
	end
end)
check(playedNames(w) == "Loading_GlassHit1 Loading_GlassHit2 Loading_GlassBreak", "un son par moment, dans l'ordre", playedNames(w))
local times = { momentAt(w, "Impact", 1), momentAt(w, "Impact", 2), momentAt(w, "Drop", 1) }
for index, shot in w.played do
	check(shot.t == times[index], `{shot.name} : à l'instant même de son moment`, `{shot.t} / {times[index]}`)
	check(shot.volume == VOLUMES[index] and shot.speed == 1 and shot.from == w.services.SoundService, `{shot.name} : volume de l'objet, vitesse 1, en 2D`)
	check(shot.cut == nil, `{shot.name} : joué jusqu'au bout`, shot.cut)
end
check(leftOpen == true, "le dernier dépasse la fermeture de l'écran")
check(#w.services.SoundService:GetChildren() == 0, "puis plus aucune copie", #w.services.SoundService:GetChildren())
check(#w.ReplicatedStorage.Assets.Sounds.UI:GetChildren() == 3 and w.ReplicatedStorage.Assets.Sounds.UI.Loading_GlassHit1.IsPlaying == false, "les objets de Clément ne sont pas touchés")
check(story(w) == reference and ERRORS == 0 and #w.warns == 0, "même casse, même entrée, à l'image près", story(w))

-- 3. Un son manque, pas chargé, en erreur : même casse, même entrée ------------------------------------------------------
for _, case in {
	{ "un seul posé (la chute)", { sounds = { "Loading_GlassBreak" } }, "Loading_GlassBreak" },
	{ "pas encore chargés", { sounds = NAMES, soundStuck = true }, "" },
	{ "préchargement en erreur", { sounds = NAMES, soundError = true }, "" },
	{ "Play en erreur", { sounds = NAMES, playError = true }, "" },
} do
	case[2].seen = false
	w = launch(case[2])
	advance(15)
	check(playedNames(w) == case[3], `{case[1]} : {if case[3] == "" then "aucun son" else case[3] .. " seul"}`, playedNames(w))
	check(story(w) == reference and ERRORS == 0, `{case[1]} : même casse, même entrée`, story(w))
	check(#w.services.SoundService:GetChildren() == 0, `{case[1]} : aucune copie qui reste`)
	check(not warned(w, "pas de casse") and not warned(w, "arrêtée"), `{case[1]} : la casse n'est ni annulée ni coupée`, w.warns[1])
end

-- 4. SKIP ----------------------------------------------------------------------------------------------------------------------
do
	w = launch({ seen = false, sounds = NAMES })
	while momentAt(w, "Impact", 1) == nil do advance(FRAME) end
	advance(0.2)
	local first = w.played[1]
	w.playerGui.UI_Loading.Root.SkipButton.Activated:Fire()
	check(#w.done == 1, "SKIP pendant le premier son : le jeu tout de suite")
	local tween = nil
	for _, t in w.tweens do
		if t.inst == first.sound then tween = t end
	end
	check(tween ~= nil and tween.time == 0.1 and tween.goal.Volume == 0, "le son en cours s'éteint en 0,1 s", tween and tween.time)
	check(first.sound.Destroyed ~= true, "sans coupure sèche")
	check(#w.services.SoundService:GetChildren() <= 3, "copies encore là")
	advance(0.15)
	check(first.sound.Destroyed == true and #w.services.SoundService:GetChildren() == 0, "0,15 s après : plus aucune copie")
	advance(10)
	check(#w.played == 1 and ERRORS == 0, "les deux autres ne partent jamais", playedNames(w))

	w = launch({ seen = false, sounds = NAMES })
	advance(1)
	while w.camera.CameraType ~= "CameraType.Scriptable" do advance(FRAME) end
	w.playerGui.UI_Loading.Root.SkipButton.Activated:Fire()
	advance(5)
	check(#w.played == 0 and #w.services.SoundService:GetChildren() == 0 and ERRORS == 0, "SKIP avant le premier coup : aucun son, aucune copie")
end

-- 5. Pas de casse : pas de son ---------------------------------------------------------------------------------------------------
w = launch({ seen = true, sounds = NAMES })
advance(15)
check(#w.played == 0 and #w.services.SoundService:GetChildren() == 0 and #w.done == 1, "visite suivante : demi-tour muet")
w = launch({ seen = false, sounds = NAMES, appearance = false })
advance(20)
check(#w.played == 0 and #w.services.SoundService:GetChildren() == 0 and #w.done == 1 and warned(w, "pas de casse"), "casse abandonnée (avatar jamais là) : entrée normale, muette, aucune copie", #w.services.SoundService:GetChildren())
w = launch({ seen = false, sounds = NAMES, off = true })
advance(15)
check(#w.played == 0 and #w.services.SoundService:GetChildren() == 0 and #w.done == 1, "LoadingBreak coupé : rien")

print(`banc sonscasse2512 : {checks} vérification(s), {fails} échec(s)`)

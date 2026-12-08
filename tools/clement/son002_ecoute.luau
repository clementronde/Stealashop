-- SON-002 : séance d'écoute des sons demandés par Cantin (L-651, réponse de Clément du 08/12), à lancer dans le LAB, en Edit,
-- sans Play, par l'exécutant Studio (barre de commande ; le script attend (task.wait) : ne pas fermer Studio pendant la recherche).
-- Rien ne joue tout seul : la recherche et la mesure se font en MUET (AudioPlayer -> AudioFader à 0 -> sortie, et AudioPlayer ->
-- AudioAnalyzer) ; un son n'est entendu que par _G.SON002_AVEUGLE / _G.SON002_ECOUTE, lancés à la main.
--
-- Candidats : bibliothèque Roblox sous licence seulement. La recherche (AssetService:SearchAudioAsync, AudioSubType.SoundEffect, un
-- mot-clé à la fois) garde les résultats dont Creator.Name est ProSoundEffects, APMOfficial ou Roblox (compte officiel, pour les
-- sons familiers de Roblox) ; tout le reste est jeté (sons de jeux ou de joueurs). Aucun téléchargement, rien du cache rbx-storage.
-- Les IDs ne sont pas connus à l'avance : c'est ce script qui les trouve, puis il les range en Sounds dans
-- Workspace/_ECOUTE_Son002/NN_<NomDuSon>/k_<Titre> (3 par nom), avec en attributs Id, Auteur, Titre, Duree, StartAt, FinS, Pic, Centre.
-- Le script ne touche à rien d'autre ; PlaybackSpeed toujours 1.
--
-- Mesure (muet) : durée, début et fin audibles, pic, centre du spectre (Hz), part des graves. Écartés : centre trop aigu (3,2 kHz ;
-- 4,2 kHz pour un clic de texte), trop court ou trop long pour le geste, pic trop bas, titre contenant un mot d'une série « qui
-- monte » (rise, riser, whistle, ascend, power up, build up) : pas de note qui monte (L-386, goût de Clément).
--
-- Mode d'emploi (coller le script dans la barre de commande, puis, une ligne à la fois) :
--   _G.SON002_LISTE()           les 11 numéros et leurs noms (voir plus bas)
--   _G.SON002_CHERCHER(n)       cherche, mesure (muet) et pose les 3 candidats du nom n (1 à 11) ; 1 à 3 minutes par nom
--   _G.SON002_CHERCHER_TOUT()   les 11, l'un après l'autre (une vingtaine de minutes) ; peut se relancer, il refait chaque dossier
--   _G.SON002_CANDIDATS()       le tableau (nom, k, titre, auteur, ID, durée, région de lecture) à recopier dans la tâche
--   _G.SON002_AVEUGLE(n)        nom n : les 3 candidats mélangés, A, B, C, une fois chacun ; puis, pour un son répété (bip de
--                               texte, tic), une série à la cadence du jeu pour chacun
--   _G.SON002_REVELER()         qui était A, B, C au dernier tirage
--   _G.SON002_ECOUTE(n[, k])    les candidats du nom n avec leur nom (ou le seul k)
--   _G.SON002_ARRET()           coupe tout ce qui joue
--
-- Numéros (noms exacts que le code appelle, ou noms proposés pour Ironix) :
--   1 Heist_ServerWin   2 Guard_Notice   3 Trap_Slip   4 Trap_Door   5 Unbox_ChargeBrace   6 Unbox_ChargeHold
--   7 UI_TextBlip (proposé)   8 Store_Enter (proposé)   9 Store_Exit (proposé)
--   10 Cash_Whoosh (en veille : UiMotion.CollectFeel est éteint)   11 Cash_Tick (idem)
-- Les 7 autres noms de la liste de L-651 (Truck_ItemRain, Guard_Fallback, Unbox_Crowbar, Unbox_Hammer, Unbox_Inspect,
-- Unbox_Search, Unbox_Slam, Unbox_Stomp) ne sont pas des sons : voir la tâche SON-002, section Résultat. Aucun candidat.

local AssetService = game:GetService("AssetService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local CFG = {
	Allowed = { ProSoundEffects = true, APMOfficial = true, Roblox = true }, -- Creator.Name admis, rien d'autre
	MaxCentroid = 3200, -- Hz : au-delà, trop aigu (sauf groupe avec MaxCentroid propre)
	MinPeak = 0.04, -- pic linéaire mesuré en dessous duquel le son est trop faible pour juger
	MaxMeasured = 14, -- au plus ce nombre de sons mesurés par nom (le muet se joue en temps réel)
	MaxListen = 3.0, -- s : on ne mesure jamais plus que cela d'un son (6 s pour une boucle)
	Lead = 0.002, -- s avant l'attaque mesurée (PlaybackRegion)
	Tail = 0.04, -- s après la fin audible
	Root = "_ECOUTE_Son002",
	AvoidTitle = { "rise", "riser", "rising", "whistle", "ascend", "power up", "powerup", "build up", "buildup", "siren" },
}

-- Un nom = un dossier du LAB. Words : mots-clés de recherche (anglais, comme les titres de ProSoundEffects). Dur : durée
-- demandée à la recherche (s). Aud : durée audible visée (s) ; hors de cet intervalle, le score baisse. Vol : volume proposé
-- (étages de la fiche : petits 0,2 à 0,3 ; moyens 0,5 ; grands 0,8 à 1). Rep : { nombre, écart (s) } pour un son répété.
-- n° 1 et 3 : la recherche automatique donnait des sons hors sujet (pied-de-biche, servo) ; leurs 3 candidats ont été choisis
-- par titre et posés à la main dans le LAB le 08/12 (v178, voir SON-002) : ne pas relancer _G.SON002_CHERCHER(1) ni (3).
local GROUPS = {
	{ n = 1, name = "Heist_ServerWin", folder = "Heist", words = { "cash register", "cha ching", "ka-ching", "jackpot", "coins jingle", "coins", "treasure chest", "money bag", "reward", "achievement", "success", "victory", "win", "fanfare" },
		dur = { 0.2, 3.0 }, aud = { 0.4, 1.8 }, vol = 0.8,
		note = "3D chez les autres joueurs quand quelqu'un ramène un objet ; portée réglée par le code (30 à 350 studs)" },
	{ n = 2, name = "Guard_Notice", folder = "Chase", words = { "sonar", "radar ping", "alert beep", "notification", "blip", "button", "warning" },
		dur = { 0.05, 1.2 }, aud = { 0.1, 0.6 }, vol = 0.6,
		note = "2D, chez le joueur vu seulement ; le code garde la moitié du volume (SoundVolume 0,5) ; remplace CameraRadar_Beep" },
	{ n = 3, name = "Trap_Slip", folder = "Traps", words = { "banana peel slip", "cartoon slip", "slip", "skid", "cartoon slide", "comedy fall", "banana", "shoe squeak", "rubber squeak", "squeak", "cartoon fall", "fall down", "trip", "boing", "slide", "wet" },
		dur = { 0.15, 2.5 }, aud = { 0.3, 1.2 }, vol = 0.6,
		note = "peau de banane : glissade de 1,5 s ; joué une fois, sur le piège, à son déclenchement" },
	{ n = 4, name = "Trap_Door", folder = "Traps", words = { "trap door", "wooden trapdoor", "hatch", "door creak", "floor collapse", "wooden door" },
		dur = { 0.2, 2.5 }, aud = { 0.3, 1.5 }, vol = 0.6,
		note = "trappe : le voleur tombe et ressort devant la porte ; joué une fois, sur le piège" },
	{ n = 5, name = "Unbox_ChargeBrace", folder = "Unbox", words = { "low thud", "ground impact", "stomp", "body drop", "bass hit", "cloth movement" },
		dur = { 0.05, 1.0 }, aud = { 0.1, 0.45 }, vol = 0.8,
		note = "un coup grave et court au marqueur Land de l'animation Unbox_ChargeBrace (via V5.LandSounds : Ironix doit y inscrire le nom)" },
	{ n = 6, name = "Unbox_ChargeHold", folder = "Unbox", words = { "rumble loop", "low rumble", "vibration", "engine idle", "machine hum", "heartbeat", "low drone" },
		dur = { 1.0, 8.0 }, aud = { 1.0, 6.0 }, vol = 0.5, loop = true,
		note = "boucle sourde pendant la charge (0,9 à 4,5 s selon la rareté), arrêtée en fondu à l'éclatement ; aucune montée : le code n'a pas encore de crochet" },
	{ n = 7, name = "UI_TextBlip", folder = "UI", words = { "keyboard typing", "computer keyboard", "typewriter", "key press", "small click", "tick", "pop small", "blip" },
		dur = { 0.01, 0.4 }, aud = { 0.01, 0.12 }, vol = 0.25, rep = { 12, 0.06 }, maxCentroid = 4200,
		note = "un bip toutes les 1 à 2 lettres (jusqu'à 20 par seconde) ; clic court et sec, façon clavier ; le code peut alterner deux des 3 choisis" },
	{ n = 8, name = "Store_Enter", folder = "Shop", words = { "door open", "shop door", "wooden door open", "door swing", "automatic door", "door bell" },
		dur = { 0.2, 2.0 }, aud = { 0.3, 1.5 }, vol = 0.5,
		note = "2D, quand le joueur passe la porte d'un magasin PNJ vers l'intérieur" },
	{ n = 9, name = "Store_Exit", folder = "Shop", words = { "door close", "door shut", "wooden door close", "door closing soft", "automatic door" },
		dur = { 0.2, 1.5 }, aud = { 0.2, 1.0 }, vol = 0.5,
		note = "2D, quand le joueur ressort d'un magasin PNJ" },
	{ n = 10, name = "Cash_Whoosh", folder = "Cash", words = { "paper whoosh", "money whoosh", "swish", "cloth swish", "air whoosh small" },
		dur = { 0.1, 1.2 }, aud = { 0.15, 0.6 }, vol = 0.4,
		note = "EN VEILLE : départ des billets, seulement si UiMotion.CollectFeel est rallumé (éteint depuis L-299)" },
	{ n = 11, name = "Cash_Tick", folder = "Cash", words = { "coin", "coin drop", "cash register tick", "tick", "small click" },
		dur = { 0.02, 0.5 }, aud = { 0.02, 0.25 }, vol = 0.25, rep = { 5, 0.12 }, maxCentroid = 4500,
		note = "EN VEILLE : arrivées des billets, un tic par arrivée, sans montée (TickSemitones 0)" },
}

local function rootFolder(create: boolean): Folder?
	local r = Workspace:FindFirstChild(CFG.Root)
	if r == nil and create then
		r = Instance.new("Folder")
		r.Name = CFG.Root
		r.Parent = Workspace
	end
	return r :: Folder?
end
local function groupOf(n: number)
	for _, g in GROUPS do
		if g.n == n then return g end
	end
	error("nom n° " .. tostring(n) .. " inconnu (1 à " .. #GROUPS .. ")")
end
local function folderName(g): string
	return string.format("%02d_%s", g.n, g.name)
end
local function wire(a: Instance, b: Instance, parent: Instance)
	local w = Instance.new("Wire")
	w.SourceInstance = a
	w.TargetInstance = b
	w.Parent = parent
end
local function clean(s: string): string
	return (s:gsub("[^%w]+", "_"):gsub("^_+", ""):gsub("_+$", ""))
end
local function avoided(title: string): boolean
	local t = title:lower()
	for _, w in CFG.AvoidTitle do
		if t:find(w, 1, true) then return true end
	end
	return false
end
local function baseTitle(title: string): string -- « Door Close 3 » et « Door Close 7 » : même base
	return (title:lower():gsub("[%s%d%-_]+%a?$", ""))
end

-- 1. Recherche : mots-clés un par un, créateurs admis seulement, sans doublon d'ID --------------------------------------------
local function search(g)
	local found, order, seen, rejected = {}, {}, {}, 0
	for _, word in g.words do
		local ok, result = pcall(function()
			local p = Instance.new("AudioSearchParams") -- AudioSearchParams.new() n'existe pas dans ce Studio (08/12)
			p.SearchKeyword = word
			p.AudioSubType = Enum.AudioSubType.SoundEffect
			p.MinDuration = g.dur[1]
			p.MaxDuration = g.dur[2]
			p.MaxPageSize = 40
			return AssetService:SearchAudioAsync(p):GetCurrentPage()
		end)
		if ok and type(result) == "table" then
			for _, r in result do
				local id = r.Id or r.AssetId
				local creator = if type(r.Creator) == "table" or typeof(r.Creator) == "Instance" then r.Creator.Name else nil
				local title = tostring(r.Title or r.Name or "?")
				if id and not seen[id] then
					seen[id] = true
					if creator and CFG.Allowed[creator] and not avoided(title) then
						found[id] = { id = id, title = title, author = creator, dur = r.Duration or 0, word = word }
						table.insert(order, id)
					else
						rejected += 1
					end
				end
			end
		else
			warn("[SON002] recherche « " .. word .. " » : " .. tostring(result))
		end
		task.wait(0.4)
	end
	local list = {}
	for _, id in order do table.insert(list, found[id]) end
	return list, rejected
end

-- 2. Mesure en muet ------------------------------------------------------------------------------------------------------------
local function measure(c, loop: boolean?)
	local h = Instance.new("Folder")
	h.Name = "_Son002Mesure"
	h.Parent = SoundService
	local ok, res = pcall(function()
		local pl = Instance.new("AudioPlayer")
		pl.Asset = "rbxassetid://" .. c.id
		pl.Volume = 1
		pl.Looping = false
		pl.PlaybackSpeed = 1
		pl.Parent = h
		local fader = Instance.new("AudioFader")
		fader.Volume = 0 -- muet : on n'entend rien
		fader.Parent = h
		local an = Instance.new("AudioAnalyzer")
		pcall(function() an.SpectrumEnabled = true end)
		an.Parent = h
		local out = Instance.new("AudioDeviceOutput")
		out.Parent = h
		wire(pl, fader, h)
		wire(fader, out, h)
		wire(pl, an, h)
		local t0 = os.clock()
		while not pl.IsReady and os.clock() - t0 < 6 do task.wait() end
		if not pl.IsReady or pl.TimeLength <= 0 then return nil end
		local len = pl.TimeLength
		local limit = math.min(len + 0.05, if loop then 6 else CFG.MaxListen)
		pl:Play()
		local samples = {}
		local s0 = os.clock()
		while os.clock() - s0 < limit do
			local spec = an:GetSpectrum()
			table.insert(samples, { t = os.clock() - s0, peak = an.PeakLevel, spec = spec })
			task.wait(0.02)
		end
		pl:Stop()
		local pmax = 0
		for _, s in samples do pmax = math.max(pmax, s.peak) end
		if pmax < CFG.MinPeak then return { len = len, pmax = pmax, muet = true } end
		local startAt, finS = nil, 0
		for _, s in samples do
			if startAt == nil and s.peak >= 0.1 * pmax then startAt = s.t end
			if s.peak >= 0.05 * pmax then finS = s.t end
		end
		startAt = startAt or 0
		local wsum, fsum, low = 0, 0, 0
		for _, s in samples do
			if s.peak >= 0.2 * pmax and type(s.spec) == "table" then
				local bins = #s.spec
				for i, a in s.spec do
					local f = (i - 0.5) * 24000 / bins
					wsum += a
					fsum += a * f
					if f < 300 then low += a end
				end
			end
		end
		return { len = len, pmax = pmax, startAt = startAt, finS = math.max(finS, startAt + 0.01),
			centre = if wsum > 0 then fsum / wsum else 0, graves = if wsum > 0 then low / wsum else 0 }
	end)
	h:Destroy()
	if ok then return res end
	return nil
end

local function score(g, m): number?
	if m == nil or m.muet then return nil end
	local maxC = g.maxCentroid or CFG.MaxCentroid
	if m.centre > maxC then return nil end
	local aud = m.finS - m.startAt
	local s = 100
	-- timbre : médium (250 à 2200 Hz) préféré ; plus on monte, plus on perd
	if m.centre > 2200 then s -= (m.centre - 2200) / 40 end
	if m.centre < 120 and not g.loop then s -= 10 end
	-- durée audible : hors de l'intervalle visé, on perd 60 points par seconde d'écart
	if aud < g.aud[1] then s -= (g.aud[1] - aud) * 60 end
	if aud > g.aud[2] then s -= (aud - g.aud[2]) * 60 end
	-- grave voulu pour la boucle de charge et le coup de brace
	if g.name == "Unbox_ChargeHold" or g.name == "Unbox_ChargeBrace" then s += m.graves * 25 end
	return s
end

-- 3. Pose des 3 candidats dans le LAB ------------------------------------------------------------------------------------------
local function build(n: number)
	local g = groupOf(n)
	local root = rootFolder(true) :: Folder
	local old = root:FindFirstChild(folderName(g))
	if old then old:Destroy() end
	local list, rejected = search(g)
	table.sort(list, function(a, b) return a.dur < b.dur end) -- stable pour la reproductibilité
	local pool = {}
	for _, c in list do
		if #pool < CFG.MaxMeasured then table.insert(pool, c) end
	end
	-- on mélange un peu le pool pour ne pas ne mesurer que les plus courts quand il y en a plus de MaxMeasured
	if #list > CFG.MaxMeasured then
		pool = {}
		local step = #list / CFG.MaxMeasured
		for i = 1, CFG.MaxMeasured do table.insert(pool, list[math.floor((i - 1) * step) + 1]) end
	end
	local scored = {}
	for _, c in pool do
		local m = measure(c, g.loop)
		local sc = score(g, m)
		if sc then
			c.m = m
			c.score = sc
			table.insert(scored, c)
		end
	end
	table.sort(scored, function(a, b) return a.score > b.score end)
	local picked, bases = {}, {}
	for _, c in scored do
		local b = baseTitle(c.title)
		if not bases[b] and #picked < 3 then
			bases[b] = true
			table.insert(picked, c)
		end
	end
	for _, c in scored do -- complète si moins de 3 titres différents
		if #picked < 3 and not table.find(picked, c) then table.insert(picked, c) end
	end
	local folder = Instance.new("Folder")
	folder.Name = folderName(g)
	folder:SetAttribute("Nom", g.name)
	folder:SetAttribute("Dossier", g.folder)
	folder:SetAttribute("Note", g.note)
	folder:SetAttribute("Boucle", g.loop == true)
	folder.Parent = root
	for k, c in picked do
		local m = c.m
		local s = Instance.new("Sound")
		s.Name = k .. "_" .. clean(c.title)
		s.SoundId = "rbxassetid://" .. c.id
		s.Volume = g.vol
		s.PlaybackSpeed = 1
		s.Looped = g.loop == true
		s.RollOffMode = Enum.RollOffMode.Linear
		s.RollOffMinDistance = 8
		s.RollOffMaxDistance = 45
		local st, en
		if g.loop then
			st, en = 0, math.min(m.len, 6)
		else
			st = math.max(0, m.startAt - CFG.Lead)
			en = math.min(m.len, m.finS + CFG.Tail)
		end
		pcall(function()
			s.PlaybackRegionsEnabled = true
			s.PlaybackRegion = NumberRange.new(st, math.max(en, st + 0.02))
		end)
		s:SetAttribute("Id", c.id)
		s:SetAttribute("Auteur", c.author)
		s:SetAttribute("Titre", c.title)
		s:SetAttribute("Duree", math.floor(m.len * 1000 + 0.5) / 1000)
		s:SetAttribute("StartAt", math.floor(m.startAt * 1000 + 0.5) / 1000)
		s:SetAttribute("FinS", math.floor(m.finS * 1000 + 0.5) / 1000)
		s:SetAttribute("Pic", math.floor(m.pmax * 1000 + 0.5) / 1000)
		s:SetAttribute("Centre", math.floor(m.centre))
		s:SetAttribute("Graves", math.floor(m.graves * 100 + 0.5) / 100)
		s:SetAttribute("Note", c.title .. " (" .. c.author .. ", " .. c.id .. ")")
		s.Parent = folder
	end
	return string.format("%s : %d résultats gardés (%d écartés : auteur non admis ou titre en montée), %d mesurés, %d candidats posés",
		folder.Name, #list, rejected, #pool, #picked)
end

_G.SON002_LISTE = function()
	local t = {}
	for _, g in GROUPS do table.insert(t, g.n .. " " .. g.name) end
	return table.concat(t, " | ")
end
_G.SON002_CHERCHER = function(n)
	return build(n)
end
_G.SON002_CHERCHER_TOUT = function()
	local out = {}
	for _, g in GROUPS do
		table.insert(out, build(g.n))
		print("[SON002] " .. out[#out])
	end
	return table.concat(out, "\n")
end

-- 4. Écoute ---------------------------------------------------------------------------------------------------------------------
local function folderOf(n: number): Folder
	local g = groupOf(n)
	local root = rootFolder(false)
	local f = if root then root:FindFirstChild(folderName(g)) else nil
	assert(f, folderName(g) .. " absent : lancer _G.SON002_CHERCHER(" .. n .. ")")
	return f :: Folder
end
local function sounds(f: Folder)
	local list = {}
	for _, s in f:GetChildren() do
		if s:IsA("Sound") then table.insert(list, s) end
	end
	table.sort(list, function(a, b) return a.Name < b.Name end)
	return list
end
local function region(s: Sound): (number, number)
	local r = s.PlaybackRegion
	return r.Min, r.Max
end
-- volume d'écoute égalisé sur le pic mesuré, pour comparer des candidats seulement (pas le volume du jeu)
local function listenVolume(s: Sound, list): number
	local ref = 0
	for _, x in list do ref = math.max(ref, x:GetAttribute("Pic") or 0) end
	local pic = s:GetAttribute("Pic")
	if not pic or pic <= 0 or ref <= 0 then return s.Volume end
	return math.clamp(s.Volume * ref / pic, 0.1, 2)
end
local playing = {}
local function play(s: Sound, vol: number, cut: number?)
	local h = Instance.new("Folder")
	h.Name = "_Son002Ecoute"
	h.Parent = SoundService
	table.insert(playing, h)
	local pl = Instance.new("AudioPlayer")
	pl.Asset = s.SoundId
	pl.Volume = vol
	pl.PlaybackSpeed = 1
	pl.Looping = s.Looped
	pl.Parent = h
	local out = Instance.new("AudioDeviceOutput")
	out.Parent = h
	wire(pl, out, h)
	local t0 = os.clock()
	while not pl.IsReady and os.clock() - t0 < 5 do task.wait() end
	local st, en = region(s)
	local ok = pcall(function() pl.PlaybackRegion = NumberRange.new(st, en) end)
	if not ok then pl.TimePosition = st end
	pl:Play()
	local life = if s.Looped then (cut or 2.5) else math.min(cut or 3, (en - st) + 0.05)
	task.delay(life, function() if h.Parent then h:Destroy() end end)
end
_G.SON002_ARRET = function()
	for _, h in playing do
		if h.Parent then h:Destroy() end
	end
	table.clear(playing)
	return "coupé"
end

local secret = nil
_G.SON002_AVEUGLE = function(n)
	local g = groupOf(n)
	local f = folderOf(n)
	local list = sounds(f)
	local order = table.clone(list)
	for i = #order, 2, -1 do
		local j = math.random(i)
		order[i], order[j] = order[j], order[i]
	end
	secret = { nom = g.name, map = {} }
	local labels = { "A", "B", "C", "D" }
	for i, s in order do
		secret.map[labels[i]] = s:GetAttribute("Note") or s.Name
		play(s, listenVolume(s, list))
		task.wait(if g.loop then 3.0 else 1.2)
	end
	if g.rep then
		task.wait(0.6)
		for _, s in order do
			for _ = 1, g.rep[1] do
				play(s, listenVolume(s, list), 0.4)
				task.wait(g.rep[2])
			end
			task.wait(1.2)
		end
	end
	return g.name .. " : A, B, C une fois chacun" .. (if g.rep then ", puis " .. g.rep[1] .. " fois à " .. g.rep[2] .. " s chacun" else "")
		.. " ; _G.SON002_REVELER() pour les noms"
end
_G.SON002_REVELER = function()
	if not secret then return "aucun tirage" end
	local t = {}
	for k, v in secret.map do table.insert(t, k .. " = " .. v) end
	table.sort(t)
	return secret.nom .. " : " .. table.concat(t, " ; ")
end
_G.SON002_ECOUTE = function(n, k)
	local g = groupOf(n)
	local list = sounds(folderOf(n))
	local done = {}
	for i, s in list do
		if not k or i == k then
			play(s, listenVolume(s, list))
			task.wait(if g.loop then 3.0 else 1.2)
			table.insert(done, i .. " = " .. (s:GetAttribute("Note") or s.Name))
			task.wait(0.2)
		end
	end
	return g.name .. " : " .. table.concat(done, " ; ")
end
_G.SON002_CANDIDATS = function()
	local lines = { "nom | k | titre | auteur | ID | durée (s) | région (s) | centre (Hz) | graves" }
	local root = rootFolder(false)
	if root == nil then return "rien posé : _G.SON002_CHERCHER(n)" end
	for _, g in GROUPS do
		local f = root:FindFirstChild(folderName(g))
		if f then
			for i, s in sounds(f :: Folder) do
				local st, en = region(s)
				table.insert(lines, string.format("%s | %d | %s | %s | %s | %.3f | %.3f à %.3f | %s | %s", g.name, i,
					tostring(s:GetAttribute("Titre")), tostring(s:GetAttribute("Auteur")), tostring(s:GetAttribute("Id")),
					s:GetAttribute("Duree") or 0, st, en, tostring(s:GetAttribute("Centre")), tostring(s:GetAttribute("Graves"))))
			end
		end
	end
	local text = table.concat(lines, "\n")
	print(text)
	return text
end

return "prêt (rien ne joue) : _G.SON002_LISTE() ; _G.SON002_CHERCHER(n) ou _G.SON002_CHERCHER_TOUT() ; _G.SON002_AVEUGLE(n) ; _G.SON002_REVELER() ; _G.SON002_CANDIDATS()"

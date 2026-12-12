-- EVT-002 : boucles de musique candidates pour les décors d'admin abuse (chef VFX et son, 12/12).
-- Un thème = une boucle douce, volume de jeu 0,15, qui passe devant le fond le temps de l'événement (fondu de 2 s, code de
-- Cantin). Candidats de la bibliothèque Roblox sous licence seulement : créateurs APMOfficial, Roblox, ProSoundEffects, tout
-- le reste est jeté (jamais un son mis en ligne par un joueur, jamais le cache rbx-storage).
-- À coller dans la barre de commande du LAB, en Edit, sans Play. Rien ne s'entend pendant la mesure (AudioPlayer -> AudioFader
-- à 0 -> AudioDeviceOutput, AudioAnalyzer en dérivation). Les ID ne sont PAS connus d'avance : la recherche les trouve.
--   _G.EVT002_MUSIQUE_CHERCHER("Cloverfall")   cherche, mesure en muet (environ 4 min), pose 3 Sound dans
--                                              Workspace/_ECOUTE_Evt002/<Thème>/k_<Titre> avec leurs attributs
--   _G.EVT002_MUSIQUE_LISTE("Cloverfall")      les 3 candidats : numéro, titre, auteur, ID, durée, mesures
--   _G.EVT002_MUSIQUE_AVEUGLE("Cloverfall")    joue A, B, C dans un ordre mélangé, 15 s chacun, même volume
--   _G.EVT002_MUSIQUE_REVELER()                qui était A, B, C au dernier tirage
--   _G.EVT002_MUSIQUE_LIVRER("Cloverfall", k)  (après le choix de Clément) pose MUS_Event_<Thème> dans Assets/Music ;
--                                              DRY_RUN vrai tant qu'on n'a pas écrit _G.EVT002_MUSIQUE_ECRIRE = true
-- Chaînes de recherche et seuils : voir THEMES (une ligne par thème). Mots-clés et tags relevés le 07/11 (roblox-music-search) :
-- tags qui répondent : world, easy-listening, indie, jazz, funk, retro, electronic, children, comedy ; tags vides : lofi,
-- christmas, 80s, heist.
local AssetService = game:GetService("AssetService")
local SoundService = game:GetService("SoundService")

local CFG = {
	Allowed = { APMOfficial = true, Roblox = true, ProSoundEffects = true },
	DurMin = 70, DurMax = 300, -- une boucle d'une minute à cinq, jamais un jingle
	PageSize = 60,
	MaxMeasured = 14, -- candidats mesurés au plus par thème
	MeasureFrom = 12, -- s : on mesure après l'intro
	MeasureLen = 18, -- s mesurées
	MaxCentre = 2600, -- Hz : plus clair que ça = aigu, écarté
	MaxRmsCV = 0.9, -- coefficient de variation du niveau : plus nerveux que ça, écarté
	ListenVolume = 0.30, -- écoute égalisée, pas le volume de jeu
	ListenSeconds = 15,
	GameVolume = 0.15,
	Bad = { "vocal", "vocals", "lyrics", "sing", "choir", "chorus", "scream", "horror", "creepy", "alarm", "siren" },
}

-- Une ligne par thème : mots-clés (un à la fois), tags exacts, ambiance voulue.
local THEMES = {
	Cloverfall = { Words = { "irish", "celtic", "folk", "lucky", "spring", "acoustic", "waltz", "pastoral" },
		Tags = { "world", "indie", "easy-listening" }, Mood = "folk doux, irlandais ou pastoral, pas de voix, rien d'aigu" },
	MoneyRain = { Words = { "ragtime", "swing", "jazz piano", "bounce", "playful", "upbeat jazz", "easy" },
		Tags = { "jazz", "retro", "easy-listening", "comedy" }, Mood = "swing ou ragtime léger, piano et contrebasse, pas de cuivres aigus" },
	MeteorShower = { Words = { "ambient", "dreamy", "night sky", "space", "floating", "cosmic", "calm" },
		Tags = { "electronic", "easy-listening", "world" }, Mood = "nappe lente et grave, ciel de nuit, pas de note qui monte" },
	DiscoAlibi = { Words = { "disco", "groove", "funk", "soft funk", "bass groove", "dance" },
		Tags = { "funk", "electronic", "retro" }, Mood = "groove disco posé, basse ronde, pas de cuivres ni de synthé aigu" },
}

local function say(...) print("[EVT002-MUSIQUE]", ...) end
local function wire(a, b, parent)
	local w = Instance.new("Wire")
	w.SourceInstance = a
	w.TargetInstance = b
	w.Parent = parent
end
local function baseTitle(t: string): string
	local s = string.lower(t)
	s = (string.gsub(s, "%s*%b()", "")) -- « (a) », « (b) » : versions d'un même titre
	s = (string.gsub(s, "%s*%- .*$", ""))
	return s
end
local function bad(text: string): boolean
	local low = string.lower(text or "")
	for _, w in CFG.Bad do
		if string.find(low, "%f[%a]" .. w .. "%f[%A]") then return true end
	end
	return false
end

-- 1. recherche : créateurs admis seulement, sans doublon de titre ---------------------------------------------------------
local function search(theme)
	local found, order, seenId, seenTitle = {}, {}, {}, {}
	local function ingest(page, why)
		if type(page) ~= "table" then return end
		for _, r in page do
			local id = r.Id or r.AssetId
			local creator = if type(r.Creator) == "table" or typeof(r.Creator) == "Instance" then r.Creator.Name else nil
			local title = tostring(r.Title or r.Name or "?")
			local desc = tostring(r.Description or "")
			local tags = if type(r.Tags) == "table" then table.concat(r.Tags, " ") else tostring(r.Tags or "")
			local dur = tonumber(r.Duration) or 0
			if id and not seenId[id] then
				seenId[id] = true
				local key = baseTitle(title)
				if creator and CFG.Allowed[creator] and dur >= CFG.DurMin and dur <= CFG.DurMax
					and not bad(title .. " " .. desc .. " " .. tags) and not seenTitle[key] then
					seenTitle[key] = true
					found[id] = { id = id, title = title, author = tostring(r.Artist or "?"), creator = creator, dur = dur,
						desc = desc, tags = tags, why = why }
					table.insert(order, id)
				end
			end
		end
	end
	local function run(setup, why)
		local ok, res = pcall(function()
			local p = Instance.new("AudioSearchParams") -- AudioSearchParams.new() n'existe pas dans ce Studio (08/12)
			p.AudioSubType = Enum.AudioSubType.Music
			p.MinDuration = CFG.DurMin
			p.MaxDuration = CFG.DurMax
			p.MaxPageSize = CFG.PageSize
			setup(p)
			return AssetService:SearchAudioAsync(p):GetCurrentPage()
		end)
		if ok then ingest(res, why) else warn("[EVT002-MUSIQUE] recherche « " .. why .. " » : " .. tostring(res)) end
	end
	for _, tag in theme.Tags do run(function(p) p.Tag = tag end, "tag " .. tag) end
	for _, word in theme.Words do run(function(p) p.SearchKeyword = word end, "mot " .. word) end
	local list = {}
	for _, id in order do table.insert(list, found[id]) end
	return list
end

-- 2. mesure en muet --------------------------------------------------------------------------------------------------------
local function measure(c)
	local h = Instance.new("Folder")
	h.Name = "_Evt002Mesure"
	h.Parent = SoundService
	local ok, res = pcall(function()
		local pl = Instance.new("AudioPlayer")
		pl.Asset = "rbxassetid://" .. c.id
		pl.Volume = 1
		pl.Looping = false
		pl.Parent = h
		local fader = Instance.new("AudioFader")
		fader.Volume = 0 -- muet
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
		while not pl.IsReady and os.clock() - t0 < 8 do task.wait() end
		if not pl.IsReady or pl.TimeLength <= 0 then return nil end
		local from = math.min(CFG.MeasureFrom, math.max(0, pl.TimeLength - CFG.MeasureLen - 1))
		pl.TimePosition = from
		pl:Play()
		local rms, fsum, wsum, low, n = {}, 0, 0, 0, 0
		local s0 = os.clock()
		while os.clock() - s0 < CFG.MeasureLen do
			table.insert(rms, an.RmsLevel)
			local spec = an:GetSpectrum()
			if type(spec) == "table" then
				local bins = #spec
				for i, a in spec do
					local f = (i - 0.5) * 24000 / bins
					wsum += a
					fsum += a * f
					if f < 300 then low += a end
				end
				n += 1
			end
			task.wait(0.25)
		end
		pl:Stop()
		local mean = 0
		for _, v in rms do mean += v end
		mean /= math.max(#rms, 1)
		local var = 0
		for _, v in rms do var += (v - mean) ^ 2 end
		local cv = if mean > 1e-4 then math.sqrt(var / math.max(#rms, 1)) / mean else 9
		return { len = pl.TimeLength, rms = mean, cv = cv, centre = if wsum > 0 then fsum / wsum else 0,
			graves = if wsum > 0 then low / wsum else 0 }
	end)
	h:Destroy()
	if ok then return res end
	return nil
end

local function folderFor(themeId)
	local root = workspace:FindFirstChild("_ECOUTE_Evt002")
	if not root then
		root = Instance.new("Folder")
		root.Name = "_ECOUTE_Evt002"
		root:SetAttribute("Note", "Écoute des musiques d'admin abuse (EVT-002). Dossier de travail du chef VFX et son : jamais lu par le jeu.")
		root.Parent = workspace
	end
	local f = root:FindFirstChild(themeId)
	if f then f:Destroy() end
	f = Instance.new("Folder")
	f.Name = themeId
	f.Parent = root
	return f
end
local function candidates(themeId)
	local root = workspace:FindFirstChild("_ECOUTE_Evt002")
	local f = root and root:FindFirstChild(themeId)
	assert(f, "Aucun candidat pour " .. tostring(themeId) .. " : lancer _G.EVT002_MUSIQUE_CHERCHER d'abord")
	local list = {}
	for _, s in f:GetChildren() do if s:IsA("Sound") then table.insert(list, s) end end
	table.sort(list, function(a, b) return a.Name < b.Name end)
	return list
end

_G.EVT002_MUSIQUE_CHERCHER = function(themeId: string)
	local theme = assert(THEMES[themeId], "thème inconnu : " .. tostring(themeId))
	say(themeId, "recherche (" .. theme.Mood .. ")")
	local list = search(theme)
	say(#list, "candidats sous licence, durée " .. CFG.DurMin .. " à " .. CFG.DurMax .. " s")
	local kept = {}
	for i, c in list do
		if i > CFG.MaxMeasured then break end
		local m = measure(c)
		if m then
			c.m = m
			say(string.format("%2d  %-42s %-18s centre %4.0f Hz  graves %.2f  nervosité %.2f", i, string.sub(c.title, 1, 42),
				string.sub(c.author, 1, 18), m.centre, m.graves, m.cv))
			if m.centre <= CFG.MaxCentre and m.cv <= CFG.MaxRmsCV and m.rms > 0.005 then table.insert(kept, c) end
		end
	end
	-- les plus graves et les plus régulières d'abord
	table.sort(kept, function(a, b) return a.m.centre * (1 + a.m.cv) < b.m.centre * (1 + b.m.cv) end)
	local f = folderFor(themeId)
	for k = 1, math.min(3, #kept) do
		local c = kept[k]
		local s = Instance.new("Sound")
		s.Name = k .. "_" .. string.gsub(c.title, "[^%w]+", "")
		s.SoundId = "rbxassetid://" .. c.id
		s.Volume = CFG.GameVolume
		s.Looped = true
		s:SetAttribute("Id", c.id)
		s:SetAttribute("Titre", c.title)
		s:SetAttribute("Auteur", c.author)
		s:SetAttribute("Createur", c.creator)
		s:SetAttribute("Duree", c.dur)
		s:SetAttribute("CentreHz", math.floor(c.m.centre))
		s:SetAttribute("Graves", math.floor(c.m.graves * 100) / 100)
		s:SetAttribute("Nervosite", math.floor(c.m.cv * 100) / 100)
		s:SetAttribute("Trouve", c.why)
		s.Parent = f
	end
	say(themeId, math.min(3, #kept), "candidats posés dans Workspace/_ECOUTE_Evt002/" .. themeId .. (#kept < 3 and " (moins de 3 : élargir les mots de THEMES)" or ""))
	return #kept
end

_G.EVT002_MUSIQUE_LISTE = function(themeId: string)
	for k, s in candidates(themeId) do
		say(k, s:GetAttribute("Titre"), "|", s:GetAttribute("Auteur"), "|", s:GetAttribute("Createur"), "| rbxassetid://" .. tostring(s:GetAttribute("Id")),
			"|", s:GetAttribute("Duree"), "s | centre", s:GetAttribute("CentreHz"), "Hz | graves", s:GetAttribute("Graves"))
	end
end

local secret = nil
local function play(s, seconds)
	local h = Instance.new("Folder")
	h.Name = "_Evt002Ecoute"
	h.Parent = SoundService
	local pl = Instance.new("AudioPlayer")
	pl.Asset = s.SoundId
	pl.Volume = CFG.ListenVolume
	pl.Looping = false
	pl.Parent = h
	local out = Instance.new("AudioDeviceOutput")
	out.Parent = h
	wire(pl, out, h)
	local t0 = os.clock()
	while not pl.IsReady and os.clock() - t0 < 8 do task.wait() end
	pl.TimePosition = math.min(12, math.max(0, pl.TimeLength - seconds - 1))
	pl:Play()
	task.wait(seconds)
	h:Destroy()
end
_G.EVT002_MUSIQUE_AVEUGLE = function(themeId: string)
	local list = candidates(themeId)
	local order = table.clone(list)
	for i = #order, 2, -1 do local j = math.random(i); order[i], order[j] = order[j], order[i] end
	secret = { theme = themeId, map = {} }
	local labels = { "A", "B", "C" }
	for i, s in order do
		secret.map[labels[i]] = s.Name
		say("écoute", labels[i])
		play(s, CFG.ListenSeconds)
		task.wait(1.0)
	end
	say("fini : dire A, B, C ou « rien »")
end
_G.EVT002_MUSIQUE_REVELER = function()
	if not secret then return say("aucun tirage") end
	for l, n in secret.map do say(l, "=", n) end
end

_G.EVT002_MUSIQUE_LIVRER = function(themeId: string, k: number)
	local list = candidates(themeId)
	local s = assert(list[k], "candidat " .. tostring(k) .. " absent")
	local write = _G.EVT002_MUSIQUE_ECRIRE == true
	local name = "MUS_Event_" .. themeId
	say(write and "ÉCRITURE" or "DRY_RUN", name, "<-", s.SoundId, s:GetAttribute("Titre"), "|", s:GetAttribute("Auteur"))
	if not write then return end
	local music = game:GetService("ReplicatedStorage").Assets.Music
	local old = music:FindFirstChild(name)
	if old then old:Destroy() end -- on remplace seulement cette piste-là
	local n = Instance.new("Sound")
	n.Name = name
	n.SoundId = s.SoundId
	n.Looped = true
	n.Volume = CFG.GameVolume
	n.PlaybackSpeed = 1
	n:SetAttribute("Titre", s:GetAttribute("Titre"))
	n:SetAttribute("Auteur", s:GetAttribute("Auteur"))
	n:SetAttribute("Source", s:GetAttribute("Createur") .. " (bibliothèque Roblox sous licence), choisi par Clément")
	n.Parent = music
end

say("prêt : _G.EVT002_MUSIQUE_CHERCHER(\"Cloverfall\") (thèmes : Cloverfall, MoneyRain, MeteorShower, DiscoAlibi)")

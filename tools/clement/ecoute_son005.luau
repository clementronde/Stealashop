-- SON-005 : séance d'écoute des sons de l'ouverture du colis v5 (essai 4 de VFX-005, validé le 10/12, voulu en jeu le 11/12).
-- À lancer dans le LAB, en Edit, sans Play, par l'exécutant Studio (jeton LAB ; barre de commande ; le script attend (task.wait) :
-- ne pas fermer Studio pendant la mesure, environ 2 minutes pour les 5 moments).
--
-- Rien ne joue tout seul. La mesure se fait en MUET : AudioPlayer -> AudioFader à 0 -> sortie, et AudioPlayer -> AudioAnalyzer.
-- Un son n'est entendu que par _G.SON005_AVEUGLE, _G.SON005_ECOUTE ou _G.SON005_ENCHAINEMENT, lancés à la main, jamais en Play.
--
-- Candidats : bibliothèque Roblox sous licence seulement (ProSoundEffects et APMOfficial ; APM est réservé à Roblox, donc permis
-- dans le jeu). Les ID viennent d'une recherche publique du catalogue (titre, auteur, durée) faite le 12/12 ; le script les
-- RE-VÉRIFIE avant de les mesurer : MarketplaceService:GetProductInfo(id).Creator.Name doit être ProSoundEffects, APMOfficial ou
-- Roblox, sinon le candidat est jeté. Aucun son de joueur, aucun son d'un autre jeu, rien du cache rbx-storage, aucun téléchargement.
-- Les « réserves » ne servent que si un des 3 premiers est écarté par la mesure (trop aigu, muet, ne se charge pas).
--
-- Mesure : durée, début et fin audibles, pic, centre du spectre (Hz), part des graves (< 300 Hz). Écarté : centre trop aigu
-- (limite propre à chaque moment), muet, titre d'une série « qui monte » (rise, riser, whistle, ascend, power up, build up).
-- Pose : Workspace/_ECOUTE_Son005/NN_<Nom>/k_<Titre> (Sound, sans script), avec PlaybackRegion (2 ms avant l'attaque) et les
-- attributs Id, Auteur, Titre, Duree, StartAt, FinS, Pic, Centre, Graves, Coupe. Rien d'autre n'est touché ; PlaybackSpeed 1.
--
-- Mode d'emploi (coller le script, puis une ligne à la fois ; les _G meurent à la fermeture de Studio : tout recoller) :
--   _G.SON005_LISTE()              les 5 moments et leurs numéros
--   _G.SON005_MESURER(n)           mesure (muet) et pose les 3 candidats du moment n (1 à 5) ; 20 à 40 s
--   _G.SON005_MESURER_TOUT()       les 5, l'un après l'autre
--   _G.SON005_CANDIDATS()          le tableau (moment, k, titre, auteur, ID, durée, région, centre, graves) à recopier dans la tâche
--   _G.SON005_REGIONS()            les lignes « [ID] = { début, fin }, » à coller dans tools/clement/son005_ranger.luau
--   _G.SON005_AVEUGLE(n)           moment n : les 3 candidats mélangés, A, B, C, comme dans le jeu (voir « Comment » plus bas)
--   _G.SON005_REJOUER(n[, i])      réécoute le dernier tirage du moment n dans le même ordre (ou la seule lettre i : 1 = A, 2 = B, 3 = C)
--   _G.SON005_REVELER([n])         qui était A, B, C au dernier tirage (du moment n, ou du dernier moment tiré)
--   _G.SON005_ECOUTE(n[, k])       les candidats du moment n avec leur numéro (ou le seul k)
--   _G.SON005_ENCHAINEMENT(k1,k2,k3,k4,k5)  toute la séquence avec un candidat par moment (ex. 1,1,1,1,1) : à faire en dernier
--   _G.SON005_ARRET()              coupe tout ce qui joue
--
-- Comment chaque moment est joué (comme le jeu le jouera) :
--   1 un coup, coupé à 1,5 s ;
--   2 cinq étapes de suite, 0,6 s d'écart, volume qui monte de 55 à 100 % (la montée passe par le volume, jamais par la hauteur) ;
--   3 le blocage : le son part et s'éteint en fondu de 0,1 s après 0,35 s (le « bam » le coupera) ;
--   4 un coup, coupé en fondu à 3,0 s ;
--   5 un coup, coupé en fondu à 4,0 s.
-- Les volumes d'écoute sont égalisés sur le pic mesuré : on compare les timbres, pas la force. Les volumes du jeu sont dans le
-- tableau MOMENTS (champ vol) et dans tools/clement/son005_ranger.luau.

local AssetService = game:GetService("AssetService")
local MarketplaceService = game:GetService("MarketplaceService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local CFG = {
	Allowed = { ProSoundEffects = true, APMOfficial = true, Roblox = true },
	MinPeak = 0.04, -- pic linéaire sous lequel le son est trop faible pour juger
	Lead = 0.002, -- s avant l'attaque mesurée (PlaybackRegion)
	Tail = 0.04, -- s après la fin audible
	Root = "_ECOUTE_Son005",
	AvoidTitle = { "rise", "riser", "rising", "whistle", "ascend", "power up", "powerup", "build up", "buildup", "siren" },
}

-- Un moment = un dossier du LAB. vol : volume proposé dans le jeu (étages de la fiche : petits 0,2 à 0,3 ; moyens 0,5 ; grands 1
-- à 1,5 ; très grands 1,5 à 2). maxC : centre du spectre toléré (Hz). listen : durée mesurée au plus (s). cands : les 3 premiers ;
-- reserves : remplaçants, dans l'ordre. Chaque entrée : { id, titre }.
local MOMENTS = {
	{ n = 1, name = "Unbox_LidRip", folder = "Unbox", vol = 1.0, maxC = 3600, listen = 3,
		note = "le couvercle cède : marqueur Impact de l'animation Unbox_Open (le perso arrache le couvercle à deux mains)",
		cands = {
			{ 9120801590, "Wood Break 1 (SFX)" },
			{ 9120967605, "Wood Tear Ripping Bursts Sharp Crackling 3 (SFX)" },
			{ 1841352268, "Into The Tomb Lid Crack Open" },
		},
		reserves = {
			{ 9126242612, "Wood Crate Smash Crunching Cracking Splinter (SFX)" },
			{ 9120804350, "Wood Break 16 (SFX)" },
		} },
	{ n = 2, name = "Reveal_GrowStep", folder = "Reveal", vol = 0.3, maxC = 3000, listen = 3, rep = { 5, 0.6 },
		note = "chaque étape du poids : le compteur monte en rafale et l'objet fait le ressort ; volume qui monte étape après étape",
		cands = {
			{ 9120708843, "Whoosh Fast Short Dull Several Versions 3 (SFX)" },
			{ 9120709480, "Whoosh Fast Short Dull Several Versions 1 (SFX)" },
			{ 9120275818, "Tube Sucks Short Low Pitch Whooshes 5 (SFX)" },
		},
		reserves = {
			{ 9120708826, "Whoosh Fast Short Dull Several Versions 4 (SFX)" },
			{ 9120709195, "Whoosh Fast Short Dull Several Versions 1 (SFX)" },
		} },
	{ n = 3, name = "Reveal_MilestoneHold", folder = "Reveal", vol = 0.5, maxC = 2500, listen = 3, hold = 0.35,
		note = "le compteur bute sur 99 (ou 999) : l'objet vibre ; le son part au début du blocage et se coupe en fondu au bam",
		cands = {
			{ 9120921318, "Wood Lattice Heavy Rattle 4 (SFX)" },
			{ 9119193004, "Slee Air Compressor 5 (SFX)" },
			{ 9119415101, "Spaceship Pass By Deep Humming 2 (SFX)" },
		},
		reserves = {
			{ 9120921325, "Wood Lattice Heavy Rattle 6 (SFX)" },
			{ 9114344217, "Energy Presence 11 (SFX)" },
		} },
	{ n = 4, name = "Reveal_MilestoneBam", folder = "Reveal", vol = 1.1, maxC = 2000, listen = 4, cut = 3.0,
		note = "le « bam » : 100 puis 1 000 s'affichent avec le flash et les étoiles (une fois à 100, plus fort à 1 000)",
		cands = {
			{ 9114036511, "Deep Impacts 7 (SFX)" },
			{ 9113551995, "Boom Thump Rumble Deep Resonant Impact 1 (SFX)" },
			{ 1837830050, "BOOM-Sub Boom 01" },
		},
		reserves = {
			{ 100032818568787, "Boom Sub Punch" },
			{ 9125404320, "Boom Impact Deep Distant Thumping Hits Boomi (SFX)" },
		} },
	{ n = 5, name = "Reveal_SizeClass", folder = "Reveal", vol = 1.6, maxC = 2000, listen = 5, cut = 4.0,
		note = "la classe de taille tombe (COLOSSAL!) : LEGENDARY! se réduit, grande colonne de lumière ; marqueur Top",
		cands = {
			{ 1843023670, "Rumble Slam" },
			{ 9125484367, "Deep Hits Big Reverberant Booms Rumbling Tail (SFX)" },
			{ 1835337001, "Fear Enhancer Low Boom" },
		},
		reserves = {
			{ 1843519314, "Earth Destroyer - SFX Bass Drop Hit" },
			{ 9116892160, "Metal Tank Impact Deep Metallic Boom 1 (SFX)" },
		} },
}

local function momentOf(n: number)
	for _, m in MOMENTS do
		if m.n == n then return m end
	end
	error("moment n° " .. tostring(n) .. " inconnu (1 à " .. #MOMENTS .. ")")
end
local function folderName(m): string
	return string.format("%02d_%s", m.n, m.name)
end
local function rootFolder(create: boolean): Folder?
	local r = Workspace:FindFirstChild(CFG.Root)
	if r == nil and create then
		r = Instance.new("Folder")
		r.Name = CFG.Root
		r.Parent = Workspace
	end
	return r :: Folder?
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
local function r3(x: number): number
	return math.floor(x * 1000 + 0.5) / 1000
end

-- 1. Auteur : lecture seule, jamais un son de joueur ---------------------------------------------------------------------------
local function creatorOf(id: number): string?
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(id, Enum.InfoType.Asset)
	end)
	if ok and type(info) == "table" and type(info.Creator) == "table" then
		return tostring(info.Creator.Name)
	end
	return nil
end

-- 2. Mesure en muet ----------------------------------------------------------------------------------------------------------
local function measure(id: number, listen: number)
	local h = Instance.new("Folder")
	h.Name = "_Son005Mesure"
	h.Parent = SoundService
	local ok, res = pcall(function()
		local pl = Instance.new("AudioPlayer")
		pl.Asset = "rbxassetid://" .. id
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
		local limit = math.min(len + 0.05, listen)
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
		return {
			len = len, pmax = pmax, startAt = startAt, finS = math.max(finS, startAt + 0.01),
			centre = if wsum > 0 then fsum / wsum else 0, graves = if wsum > 0 then low / wsum else 0,
			coupe = len > limit + 0.1 and finS > limit - 0.1, -- la mesure s'est arrêtée avant la fin du fichier
		}
	end)
	h:Destroy()
	if ok then return res end
	return nil
end

-- 3. Pose des 3 candidats -------------------------------------------------------------------------------------------------------
local function build(n: number): string
	local m = momentOf(n)
	local root = rootFolder(true) :: Folder
	local old = root:FindFirstChild(folderName(m))
	if old then old:Destroy() end
	local folder = Instance.new("Folder")
	folder.Name = folderName(m)
	folder:SetAttribute("Nom", m.name)
	folder:SetAttribute("Dossier", m.folder)
	folder:SetAttribute("Volume", m.vol)
	folder:SetAttribute("Note", m.note)
	folder.Parent = root
	local queue = {}
	for _, c in m.cands do table.insert(queue, c) end
	for _, c in m.reserves do table.insert(queue, c) end
	local picked, report = 0, {}
	for _, c in queue do
		if picked >= 3 then break end
		local id, title = c[1], c[2]
		local why = nil
		local author = creatorOf(id)
		if author == nil then
			why = "auteur illisible"
		elseif not CFG.Allowed[author] then
			why = "auteur non admis (" .. author .. ")"
		elseif avoided(title) then
			why = "titre en montée"
		end
		local mes = if why == nil then measure(id, m.listen) else nil
		if why == nil then
			if mes == nil then
				why = "ne se charge pas"
			elseif mes.muet then
				why = "muet (pic " .. r3(mes.pmax) .. ")"
			elseif mes.centre > m.maxC then
				why = "trop aigu (centre " .. math.floor(mes.centre) .. " Hz > " .. m.maxC .. ")"
			end
		end
		if why then
			table.insert(report, "écarté " .. id .. " « " .. title .. " » : " .. why)
		else
			picked += 1
			local s = Instance.new("Sound")
			s.Name = picked .. "_" .. clean(title)
			s.SoundId = "rbxassetid://" .. id
			s.Volume = m.vol
			s.PlaybackSpeed = 1
			s.Looped = false
			s.RollOffMode = Enum.RollOffMode.Linear
			s.RollOffMinDistance = 10
			s.RollOffMaxDistance = 60
			local st = math.max(0, mes.startAt - CFG.Lead)
			local en = math.min(mes.len, mes.finS + CFG.Tail)
			pcall(function()
				s.PlaybackRegionsEnabled = true
				s.PlaybackRegion = NumberRange.new(st, math.max(en, st + 0.02))
			end)
			s:SetAttribute("Id", id)
			s:SetAttribute("Auteur", author)
			s:SetAttribute("Titre", title)
			s:SetAttribute("Duree", r3(mes.len))
			s:SetAttribute("StartAt", r3(mes.startAt))
			s:SetAttribute("FinS", r3(mes.finS))
			s:SetAttribute("Pic", r3(mes.pmax))
			s:SetAttribute("Centre", math.floor(mes.centre))
			s:SetAttribute("Graves", math.floor(mes.graves * 100 + 0.5) / 100)
			s:SetAttribute("Coupe", mes.coupe == true)
			s:SetAttribute("Note", title .. " (" .. tostring(author) .. ", " .. id .. ")")
			s.Parent = folder
			if mes.coupe then
				table.insert(report, "coupé " .. id .. " : la queue dépasse " .. m.listen .. " s, le code la finit par un fondu")
			end
		end
	end
	local text = string.format("%s : %d candidats posés", folder.Name, picked)
	if picked < 3 then text ..= " (MOINS DE 3 : à signaler au chef son)" end
	if #report > 0 then text ..= "\n  " .. table.concat(report, "\n  ") end
	return text
end

_G.SON005_LISTE = function()
	local t = {}
	for _, m in MOMENTS do table.insert(t, m.n .. " " .. m.name) end
	return table.concat(t, " | ")
end
_G.SON005_MESURER = function(n)
	return build(n)
end
_G.SON005_MESURER_TOUT = function()
	local out = {}
	for _, m in MOMENTS do
		table.insert(out, build(m.n))
		print("[SON005] " .. out[#out])
	end
	return table.concat(out, "\n")
end

-- 4. Écoute -------------------------------------------------------------------------------------------------------------------
local function folderOf(n: number): Folder
	local m = momentOf(n)
	local root = rootFolder(false)
	local f = if root then root:FindFirstChild(folderName(m)) else nil
	assert(f, folderName(m) .. " absent : lancer _G.SON005_MESURER(" .. n .. ")")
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
-- volume d'écoute égalisé sur le pic mesuré (on compare des timbres), borné
local function listenVolume(s: Sound, list, base: number): number
	local ref = 0
	for _, x in list do ref = math.max(ref, x:GetAttribute("Pic") or 0) end
	local pic = s:GetAttribute("Pic")
	if not pic or pic <= 0 or ref <= 0 then return base end
	return math.clamp(base * ref / pic, 0.1, 2)
end

local playing = {}
-- cut : durée de lecture (s) ; fade : durée du fondu de sortie à la fin (s)
local function play(s: Sound, vol: number, cut: number?, fade: number?)
	local h = Instance.new("Folder")
	h.Name = "_Son005Ecoute"
	h.Parent = SoundService
	table.insert(playing, h)
	local pl = Instance.new("AudioPlayer")
	pl.Asset = s.SoundId
	pl.Volume = vol
	pl.PlaybackSpeed = 1
	pl.Looping = false
	pl.Parent = h
	local out = Instance.new("AudioDeviceOutput")
	out.Parent = h
	wire(pl, out, h)
	local t0 = os.clock()
	while not pl.IsReady and os.clock() - t0 < 5 do task.wait() end
	local r = s.PlaybackRegion
	local ok = pcall(function() pl.PlaybackRegion = NumberRange.new(r.Min, r.Max) end)
	if not ok then pl.TimePosition = r.Min end
	pl:Play()
	local life = math.min(cut or 3, (r.Max - r.Min) + 0.05)
	task.spawn(function()
		local f = math.min(fade or 0, life)
		task.wait(life - f)
		if f > 0 and h.Parent then
			local steps = 5
			for i = 1, steps do
				if not h.Parent then return end
				pl.Volume = vol * (1 - i / steps)
				task.wait(f / steps)
			end
		end
		if h.Parent then h:Destroy() end
	end)
end
_G.SON005_ARRET = function()
	for _, h in playing do
		if h.Parent then h:Destroy() end
	end
	table.clear(playing)
	return "coupé"
end

-- joue le candidat s du moment m comme le jeu le jouera
local function playMoment(m, s: Sound, list)
	local base = m.vol
	if m.rep then
		for i = 1, m.rep[1] do
			local ratio = 0.55 + 0.45 * (i - 1) / (m.rep[1] - 1) -- 55 % à 100 % : la montée passe par le volume
			play(s, listenVolume(s, list, base * ratio), 0.5, 0.1)
			task.wait(m.rep[2])
		end
	elseif m.hold then
		play(s, listenVolume(s, list, base), m.hold + 0.1, 0.1)
		task.wait(m.hold + 0.4)
	else
		play(s, listenVolume(s, list, base), m.cut or 1.5, if m.cut then 0.4 else 0.05)
		task.wait((m.cut or 1.5) + 0.2)
	end
end

local drawn = {} -- par moment : { ordre des Sound, dernier tirage }
local lastN = nil
local function playOrder(m, order, list, only: number?)
	for i, s in order do
		if only == nil or i == only then
			playMoment(m, s, list)
			task.wait(1.0)
		end
	end
end
_G.SON005_AVEUGLE = function(n)
	local m = momentOf(n)
	local list = sounds(folderOf(n))
	local order = table.clone(list)
	for i = #order, 2, -1 do
		-- faux positif : script d'écoute en Edit, math.random ne sert qu'à mélanger A, B, C ; GetProductInfo lit l'auteur d'un son
		-- lihfolk-ignore: paid-random-no-policy ; fwjelaa-ignore: paid-random-no-policy
		local j = math.random(i)
		order[i], order[j] = order[j], order[i]
	end
	drawn[n] = order
	lastN = n
	playOrder(m, order, list)
	return m.name .. " : A, B, C une fois chacun ; _G.SON005_REJOUER(" .. n .. ") pour réécouter, _G.SON005_REVELER() pour les noms"
end
-- réécoute le dernier tirage du moment n dans le même ordre (A, B, C), ou la seule lettre donnée (1 = A, 2 = B, 3 = C)
_G.SON005_REJOUER = function(n, lettre)
	local order = drawn[n]
	assert(order, "aucun tirage pour le moment " .. tostring(n) .. " : _G.SON005_AVEUGLE(" .. tostring(n) .. ")")
	playOrder(momentOf(n), order, sounds(folderOf(n)), lettre)
	lastN = n
	return "rejoué"
end
-- qui était A, B, C : le dernier moment tiré, ou le moment n
_G.SON005_REVELER = function(n)
	n = n or lastN
	local order = n and drawn[n]
	if not order then return "aucun tirage" end
	local labels = { "A", "B", "C", "D" }
	local t = {}
	for i, s in order do
		table.insert(t, labels[i] .. " = candidat " .. string.sub(s.Name, 1, 1) .. " : " .. tostring(s:GetAttribute("Note") or s.Name))
	end
	return momentOf(n).name .. " : " .. table.concat(t, " ; ")
end
_G.SON005_ECOUTE = function(n, k)
	local m = momentOf(n)
	local list = sounds(folderOf(n))
	local done = {}
	for i, s in list do
		if not k or i == k then
			playMoment(m, s, list)
			table.insert(done, i .. " = " .. (s:GetAttribute("Note") or s.Name))
			task.wait(1.0)
		end
	end
	return m.name .. " : " .. table.concat(done, " ; ")
end

-- La séquence entière avec un candidat par moment. Les écarts sont approximatifs (le jeu suit les marqueurs et le plan de croissance,
-- jamais des secondes) : c'est seulement pour juger si les cinq sons vont ensemble et si l'un d'eux couvre les autres.
_G.SON005_ENCHAINEMENT = function(k1, k2, k3, k4, k5)
	local ks = { k1 or 1, k2 or 1, k3 or 1, k4 or 1, k5 or 1 }
	local pick, lists = {}, {}
	for i = 1, 5 do
		lists[i] = sounds(folderOf(i))
		pick[i] = assert(lists[i][ks[i]], "moment " .. i .. " : candidat " .. ks[i] .. " absent")
	end
	local function one(i: number, mult: number?, cut: number?, fade: number?)
		play(pick[i], listenVolume(pick[i], lists[i], MOMENTS[i].vol * (mult or 1)), cut, fade)
	end
	one(1, 1, 1.5, 0.05) -- Impact : le couvercle cède
	task.wait(2.0)
	local ladder = { 0.55, 0.68, 0.8, 0.9, 1.0, 1.0 }
	for i = 1, 3 do -- étapes 1 à 3
		one(2, ladder[i], 0.5, 0.1)
		task.wait(0.9)
	end
	one(2, ladder[4], 0.5, 0.1) -- étape 4 finit sur 99
	task.wait(0.5)
	one(3, 1, 0.45, 0.1) -- blocage et vibration (0,25 s)
	task.wait(0.35)
	one(4, 1, 3.0, 0.4) -- bam de 100
	task.wait(1.8)
	one(2, ladder[5], 0.5, 0.1)
	task.wait(0.9)
	one(2, ladder[6], 0.5, 0.1) -- étape qui finit sur 999
	task.wait(0.5)
	one(3, 1.4, 0.55, 0.1) -- blocage plus long, vibration plus forte (0,375 s)
	task.wait(0.5)
	one(4, 1.5, 3.0, 0.4) -- bam de 1 000
	task.wait(2.4)
	one(5, 1, 4.0, 0.4) -- Top : COLOSSAL!
	return "séquence jouée avec les candidats " .. table.concat(ks, ", ")
end

-- 5. Tableaux à recopier ---------------------------------------------------------------------------------------------------------
_G.SON005_CANDIDATS = function()
	local lines = { "moment | k | titre | auteur | ID | durée (s) | région (s) | centre (Hz) | graves | coupé" }
	local root = rootFolder(false)
	if root == nil then return "rien posé : _G.SON005_MESURER(n)" end
	for _, m in MOMENTS do
		local f = root:FindFirstChild(folderName(m))
		if f then
			for i, s in sounds(f :: Folder) do
				local r = s.PlaybackRegion
				table.insert(lines, string.format("%s | %d | %s | %s | %s | %.3f | %.3f à %.3f | %s | %s | %s", m.name, i,
					tostring(s:GetAttribute("Titre")), tostring(s:GetAttribute("Auteur")), tostring(s:GetAttribute("Id")),
					s:GetAttribute("Duree") or 0, r.Min, r.Max, tostring(s:GetAttribute("Centre")),
					tostring(s:GetAttribute("Graves")), tostring(s:GetAttribute("Coupe"))))
			end
		end
	end
	local text = table.concat(lines, "\n")
	print(text)
	return text
end
_G.SON005_REGIONS = function()
	local lines = {}
	local root = rootFolder(false)
	if root == nil then return "rien posé : _G.SON005_MESURER(n)" end
	for _, m in MOMENTS do
		local f = root:FindFirstChild(folderName(m))
		if f then
			for _, s in sounds(f :: Folder) do
				local r = s.PlaybackRegion
				table.insert(lines, string.format("\t[%s] = { %.3f, %.3f }, -- %s", tostring(s:GetAttribute("Id")), r.Min, r.Max, tostring(s:GetAttribute("Titre"))))
			end
		end
	end
	local text = table.concat(lines, "\n")
	print(text)
	return text
end

return "prêt (rien ne joue) : _G.SON005_LISTE() ; _G.SON005_MESURER_TOUT() ; _G.SON005_AVEUGLE(n) ; _G.SON005_REVELER() ; _G.SON005_ENCHAINEMENT(1,1,1,1,1) ; _G.SON005_CANDIDATS() ; _G.SON005_REGIONS()"

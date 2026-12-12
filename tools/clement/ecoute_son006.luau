-- SON-006 : séance d'écoute des 12 sons qui manquent au jeu (audit du 12/12 après la sortie, « manque énormément de sound design »)
-- + un 13e hors liste : le remplaçant licencié du kaching de l'encaissement (Cash_Pad, mis en ligne par un joueur).
-- À lancer dans le LAB, en Edit, sans Play, par l'exécutant Studio (jeton LAB ; barre de commande ; le script attend (task.wait) :
-- ne pas fermer Studio pendant la mesure, environ 4 minutes pour les 13 moments).
--
-- Rien ne joue tout seul. La mesure se fait en MUET : AudioPlayer -> AudioFader à 0 -> sortie, et AudioPlayer -> AudioAnalyzer.
-- Un son n'est entendu que par _G.SON006_AVEUGLE ou _G.SON006_ECOUTE, lancés à la main, jamais en Play.
--
-- Candidats : bibliothèque Roblox sous licence seulement (ProSoundEffects, APMOfficial, compte Roblox ; APM est réservé à Roblox, donc
-- permis dans le jeu). Les ID viennent d'une recherche publique du catalogue (titre, auteur, durée) faite le 12/12 ; le script les
-- RE-VÉRIFIE avant de les mesurer : MarketplaceService:GetProductInfo(id).Creator.Name doit être ProSoundEffects, APMOfficial ou
-- Roblox, sinon le candidat est jeté. Aucun son de joueur, aucun son d'un autre jeu, rien du cache rbx-storage, aucun téléchargement.
-- Les « réserves » ne servent que si un des 3 premiers est écarté par la mesure (trop aigu, muet, ne se charge pas).
--
-- Mesure : durée, début et fin audibles, pic, centre du spectre (Hz), part des graves (< 300 Hz). Écarté : centre trop aigu
-- (limite propre à chaque moment), muet, titre d'une série « qui monte » (rise, riser, whistle, ascend, power up, build up).
-- Pose : Workspace/_ECOUTE_Son006/NN_<Nom>/k_<Titre> (Sound, sans script), avec PlaybackRegion (2 ms avant l'attaque) et les
-- attributs Id, Auteur, Titre, Duree, StartAt, FinS, Pic, Centre, Graves, Coupe. Rien d'autre n'est touché ; PlaybackSpeed 1.
-- Les ambiances (moments 1 et 11) ne sont pas découpées : le Sound entier, en boucle dans le jeu.
--
-- Mode d'emploi (coller le script, puis une ligne à la fois ; les _G meurent à la fermeture de Studio : tout recoller) :
--   _G.SON006_LISTE()              les 13 moments et leurs numéros
--   _G.SON006_MESURER(n)           mesure (muet) et pose les 3 candidats du moment n (1 à 13) ; 15 à 40 s
--   _G.SON006_MESURER_TOUT()       les 13, l'un après l'autre
--   _G.SON006_CANDIDATS()          le tableau (moment, k, titre, auteur, ID, durée, région, centre, graves) à recopier dans la tâche
--   _G.SON006_REGIONS()            les lignes « [ID] = { début, fin }, » à coller dans tools/clement/son006_ranger.luau
--   _G.SON006_AVEUGLE(n)           moment n : les 3 candidats mélangés, A, B, C, comme dans le jeu (voir « Comment » plus bas)
--   _G.SON006_REJOUER(n[, i])      réécoute le dernier tirage du moment n dans le même ordre (ou la seule lettre i : 1 = A, 2 = B, 3 = C)
--   _G.SON006_REVELER([n])         qui était A, B, C au dernier tirage (du moment n, ou du dernier moment tiré)
--   _G.SON006_ECOUTE(n[, k])       les candidats du moment n avec leur numéro (ou le seul k)
--   _G.SON006_ARRET()              coupe tout ce qui joue
--   _G.SON006_LICENCES()           LECTURE SEULE : l'auteur de chaque Sound de Assets/Sounds et Assets/Music du place ouvert (DEV de
--                                  préférence), et la liste de ceux qui ne sont ni ProSoundEffects, ni APMOfficial, ni Roblox (30 s)
--
-- Comment chaque moment est joué (comme le jeu le jouera) :
--   1 et 11  l'ambiance : 14 s en boucle, fondu d'entrée de 1 s, fondu de sortie de 2 s (c'est ce que fait AmbienceController) ;
--   8        la roue : 8 tics qui ralentissent (0,08 s puis de plus en plus d'écart jusqu'à 0,5 s), même volume, jamais plus aigus ;
--   3        un coup de cloche d'alarme, coupé en fondu à 3 s ;
--   les autres : un coup, coupé en fondu à la fin du son ou à la durée « cut ».
-- Les volumes d'écoute sont égalisés sur le pic mesuré : on compare les timbres, pas la force. Les volumes du jeu sont dans le
-- tableau MOMENTS (champ vol) et dans tools/clement/son006_ranger.luau.

local AssetService = game:GetService("AssetService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local CFG = {
	Allowed = { ProSoundEffects = true, APMOfficial = true, Roblox = true },
	MinPeak = 0.04, -- pic linéaire sous lequel le son est trop faible pour juger
	Lead = 0.002, -- s avant l'attaque mesurée (PlaybackRegion)
	Tail = 0.04, -- s après la fin audible
	Root = "_ECOUTE_Son006",
	AvoidTitle = { "rise", "riser", "rising", "whistle", "ascend", "power up", "powerup", "build up", "buildup" },
}

-- Un moment = un dossier du LAB.
--   name, folder : le nom du Sound dans Assets/Sounds/<folder> (un son déjà livré garde son nom : on change son SoundId) ;
--   vol : volume proposé (étages de la fiche : petits 0,2 à 0,3 ; moyens 0,5 ; grands 1 à 1,5) ; maxC : centre du spectre toléré (Hz) ;
--   listen : durée mesurée au plus (s) ; cut : durée jouée à l'écoute (s) ; full : ambiance, pas de découpe ; loop : durée de l'écoute
--   d'une ambiance ; ticks : écarts (s) entre les tics rejoués ; clip : durée maximale gardée (un seul tic dans un fichier qui en a dix) ;
--   cands : les 3 premiers ; reserves : remplaçants dans l'ordre. Chaque entrée : { id, titre }.
local MOMENTS = {
	{ n = 1, name = "Amb_Z1_Jour", folder = "Ambience", vol = 0.25, maxC = 2800, listen = 6, full = true, loop = 14,
		note = "tu marches dans le couloir de la zone 1 (marché), de jour : un fond de foule et de rue, très bas, en boucle ; posé dans la map avec l'attribut PlayAt = Day",
		cands = {
			{ 9112841002, "Outdoor Walla 1 (SFX)" },
			{ 9120112286, "Tokyo Fish Market 2 (SFX)" },
			{ 9112758500, "City Ambience 3 (SFX)" },
		},
		reserves = {
			{ 9112820865, "Las Vegas Shopping Mall 1 (SFX)" },
			{ 9112766358, "Crowd Mumble 2 (SFX)" },
			{ 9112834179, "Neighborhood Ambience 4 (SFX)" },
		} },
	{ n = 2, name = "Store_Enter", folder = "Shop", vol = 0.5, maxC = 3800, listen = 3, cut = 2.5,
		note = "tu passes la porte d'un magasin : la clochette de porte de boutique (la même, plus basse, à la sortie, ou rien)",
		cands = {
			{ 9119081659, "Shop Door Bell Small Ceramic Teapot 1 (SFX)" },
			{ 9125935023, "Shop Door Bell Ceramic Mug Cowbell Hits Ring (SFX)" },
			{ 9125934750, "Shop Door Bell Big Cowbell- Like Deeper Tone (SFX)" },
		},
		reserves = {
			{ 9119642644, "Store Entry Bell 1 (SFX)" },
			{ 9119081982, "Shop Door Bell Small Ceramic Teapot 4 (SFX)" },
		} },
	{ n = 3, name = "Heist_Alarm", folder = "Heist", vol = 0.8, maxC = 3800, listen = 4, cut = 3.0,
		note = "tu viens de casser la vitrine d'un magasin : l'alarme antivol du magasin sonne (une cloche d'alarme, pas des bips de synthé)",
		cands = {
			{ 9113084849, "Alarm Bell On Carpet Constant Ring 1 (SFX)" },
			{ 9125544264, "Elevator Alarm Bell Emergency Several Rings (SFX)" },
			{ 1841710250, "Alarm Bells sting b" },
		},
		reserves = {
			{ 9113085006, "Alarm Bell On Carpet Constant Ring 3 (SFX)" },
			{ 9113085114, "Alarm Bell On Hard Surface 1 (SFX)" },
		} },
	{ n = 4, name = "Guard_Notice", folder = "Chase", vol = 0.8, maxC = 3200, listen = 3, cut = 1.6,
		note = "un vigile te repère : un « ! » apparaît au-dessus de sa tête et il s'arrête pour se tourner vers toi",
		cands = {
			{ 9118910062, "Sergeant Shouts 9 (SFX)" },
			{ 9120456889, "Walkie Talkie 12 (SFX)" },
			{ 9118909467, "Sergeant Shouts 3 (SFX)" },
		},
		reserves = {
			{ 9120458059, "Walkie Talkie 5 (SFX)" },
			{ 9118909725, "Sergeant Shouts 7 (SFX)" },
		} },
	{ n = 5, name = "Catch_Slam", folder = "Chase", vol = 0.8, maxC = 2600, listen = 2, cut = 1.2,
		note = "le vigile t'attrape : un seul choc sourd et rembourré, qui remplace les 3 ou 4 sons de la prise (la scène « CAUGHT! »)",
		cands = {
			{ 9114739086, "Gut Hit 7 (SFX)" },
			{ 9113510368, "Body Hits Forceful 2 (SFX)" },
			{ 9119331231, "Soccer Ball Tackle 16 (SFX)" },
		},
		reserves = {
			{ 9113484620, "Body Hit 4 (SFX)" },
			{ 9113506505, "Body Hits 2 (SFX)" },
		} },
	{ n = 6, name = "Heist_Safe", folder = "Heist", vol = 0.9, maxC = 4600, listen = 3, cut = 2.0,
		note = "tu arrives à l'abri avec l'objet volé : un seul son à la place des deux d'aujourd'hui (un éclat de synthé aigu, puis un jingle « Winner »)",
		cands = {
			{ 9113728625, "Cash Register 1 (SFX)" },
			{ 9116742347, "Metal Locker Door 1 (SFX)" },
			{ 9113849651, "Coin Throws 3 (SFX)" },
		},
		reserves = {
			{ 9119634588, "Steel Lockers Open Close Full Length 14 (SFX)" },
			{ 9113849583, "Coin Throws 2 (SFX)" },
		} },
	{ n = 7, name = "Reward_Claim", folder = "UI", vol = 0.6, maxC = 3800, listen = 3, cut = 2.0,
		note = "tu récupères une récompense (jour de connexion, temps de jeu, cadeau, lot de la roue) : un seul son de gain, qui n'est pas le kaching de l'encaissement",
		cands = {
			{ 9113849492, "Coins Or Keys Jingle 6 (SFX)" },
			{ 9119218550, "Slot Machine 15 (SFX)" },
			{ 17208327798, "Roblox GUI - Aura" },
		},
		reserves = {
			{ 16480549189, "Audio/Roblox_Pinball_Token_Insert_03" },
			{ 9113849445, "Coins Or Keys Jingle 5 (SFX)" },
		} },
	{ n = 8, name = "Wheel_Tick", folder = "UI", vol = 0.25, maxC = 4200, listen = 1.2, clip = 0.12, ticks = { 0.08, 0.09, 0.11, 0.14, 0.2, 0.3, 0.5 },
		note = "la roue de la fortune tourne : un tic à chaque case qui passe sous la flèche, de plus en plus lents jusqu'à l'arrêt",
		cands = {
			{ 16480567946, "Audio/Roblox_Pinball_Bumper_Weighted_Click_01" },
			{ 9116784575, "Metal Ratchet Small Ratchet Clicks 7 (SFX)" },
			{ 16480551554, "Audio/Roblox_Pinball_Small_Metal_Click_01" },
		},
		reserves = {
			{ 16480550292, "Audio/Roblox_Pinball_Tiny_Button_Press_01" },
			{ 9116784578, "Metal Ratchet Small Ratchet Clicks 6 (SFX)" },
		} },
	{ n = 9, name = "Heist_ServerWin", folder = "Heist", vol = 0.4, maxC = 3800, listen = 3, cut = 1.8,
		note = "un autre joueur ramène un objet à sa boutique : sa bannière apparaît chez toi avec un zoom et un flash sur les côtés ; juste un ding",
		cands = {
			{ 9125485591, "Desk Bell Counter Service Single Ringing Ding (SFX)" },
			{ 9114132512, "Door Chime 10 (SFX)" },
			{ 9114058905, "Desk Bell Rings 6 (SFX)" },
		},
		reserves = {
			{ 9125485659, "Desk Bell Counter Service Single Ringing Ding (SFX)" },
			{ 9114058992, "Desk Bell Rings 7 (SFX)" },
		} },
	{ n = 10, name = "Night_Warning", folder = "Night", vol = 0.7, maxC = 2800, listen = 5, cut = 3.5,
		note = "« NIGHT FALLS IN 30s » s'affiche : la nuit va tomber et le couloir va se fermer ; un seul signal de fermeture, à l'apparition du texte",
		cands = {
			{ 9113584577, "Brass Hand Bell 4 (SFX)" },
			{ 9114160617, "Double Conch Shell Blowing Into Shell 2 (SFX)" },
			{ 9119561244, "Stadium Buzzer 1 (SFX)" },
		},
		reserves = {
			{ 9120385289, "Vehicle Horn In Tunnel 2 (SFX)" },
			{ 9113803904, "Church Bells 5 (SFX)" },
		} },
	{ n = 11, name = "Amb_Night", folder = "Ambience", vol = 0.2, maxC = 2400, listen = 6, full = true, loop = 14,
		note = "la nuit, le couloir est fermé par un mur et les vigiles de nuit patrouillent : un fond de ville vide, grave, en boucle ; attribut PlayAt = Night",
		cands = {
			{ 9112759541, "City Night Ambience 1 (SFX)" },
			{ 9112835836, "Night Ambience 3 (SFX)" },
			{ 9119643864, "Storm Drain Presence 1 (SFX)" },
		},
		reserves = {
			{ 9112792684, "Harbor Night Presence 2 (SFX)" },
			{ 9112767683, "Desert Night 1 (SFX)" },
		} },
	{ n = 12, name = "Zone_Enter", folder = "UI", vol = 0.5, maxC = 2800, listen = 4, cut = 3.0,
		note = "tu passes l'arche d'une nouvelle zone : le bandeau avec le nom de la zone apparaît (un seul son doux, grave, sans note)",
		cands = {
			{ 9125404581, "Boom Pass By Subtle Low End Five Variations (SFX)" },
			{ 15675046931, "Roblox_UI_Sweep" },
			{ 9120698183, "Whoosh By Howling Wind Light Rumbling 7 (SFX)" },
		},
		reserves = {
			{ 15674975792, "Roblox_UI_Whoosh_03" },
			{ 9119415649, "Spaceship Pass By Deep Humming 12 (SFX)" },
		} },
	{ n = 13, name = "Cash_Pad", folder = "Cash", vol = 0.5, maxC = 5000, listen = 3, cut = 2.0,
		note = "HORS LISTE (licence) : le kaching de l'encaissement, validé par Clément le 23/11, a été mis en ligne par un joueur (WengerLylia_35) ; trois kachings de la bibliothèque sous licence pour le remplacer, ou garder l'actuel si Clément le veut",
		cands = {
			{ 9113728042, "Cash Register 1 (SFX)" },
			{ 9113728756, "Cash Register 5 (SFX)" },
			{ 9113728049, "Cash Register 2 (SFX)" }, -- le son déjà posé sur tous les achats (Shop_Buy) : achat et encaissement seraient identiques
		},
		reserves = {
			{ 9113728625, "Cash Register 1 (SFX)" },
			{ 17208319162, "Roblox GUI - Pickup" },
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
	h.Name = "_Son006Mesure"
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
			s.Looped = m.full == true
			s.RollOffMode = Enum.RollOffMode.Linear
			s.RollOffMinDistance = 10
			s.RollOffMaxDistance = 60
			if not m.full then
				local st = math.max(0, mes.startAt - CFG.Lead)
				local en = math.min(mes.len, mes.finS + CFG.Tail)
				if m.clip then en = math.min(en, st + m.clip) end
				pcall(function()
					s.PlaybackRegionsEnabled = true
					s.PlaybackRegion = NumberRange.new(st, math.max(en, st + 0.02))
				end)
			end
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
			if mes.coupe and not m.full then
				table.insert(report, "coupé " .. id .. " : la queue dépasse " .. m.listen .. " s, le code la finit par un fondu")
			end
		end
	end
	local text = string.format("%s : %d candidats posés", folder.Name, picked)
	if picked < 3 then text ..= " (MOINS DE 3 : à signaler au chef son)" end
	if #report > 0 then text ..= "\n  " .. table.concat(report, "\n  ") end
	return text
end

_G.SON006_LISTE = function()
	local t = {}
	for _, m in MOMENTS do table.insert(t, m.n .. " " .. m.name) end
	return table.concat(t, " | ")
end
_G.SON006_MESURER = function(n)
	return build(n)
end
_G.SON006_MESURER_TOUT = function()
	local out = {}
	for _, m in MOMENTS do
		table.insert(out, build(m.n))
		print("[SON006] " .. out[#out])
	end
	return table.concat(out, "\n")
end

-- 4. Écoute -------------------------------------------------------------------------------------------------------------------
local function folderOf(n: number): Folder
	local m = momentOf(n)
	local root = rootFolder(false)
	local f = if root then root:FindFirstChild(folderName(m)) else nil
	assert(f, folderName(m) .. " absent : lancer _G.SON006_MESURER(" .. n .. ")")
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
-- cut : durée de lecture (s) ; fade : durée du fondu de sortie à la fin (s) ; fadeIn : fondu d'entrée (s, ambiances)
local function play(s: Sound, vol: number, cut: number?, fade: number?, fadeIn: number?)
	local h = Instance.new("Folder")
	h.Name = "_Son006Ecoute"
	h.Parent = SoundService
	table.insert(playing, h)
	local pl = Instance.new("AudioPlayer")
	pl.Asset = s.SoundId
	pl.Volume = if fadeIn then 0 else vol
	pl.PlaybackSpeed = 1
	pl.Looping = s.Looped
	pl.Parent = h
	local out = Instance.new("AudioDeviceOutput")
	out.Parent = h
	wire(pl, out, h)
	local t0 = os.clock()
	while not pl.IsReady and os.clock() - t0 < 5 do task.wait() end
	local r = if s.PlaybackRegionsEnabled then s.PlaybackRegion else NumberRange.new(0, math.max(pl.TimeLength, 1))
	if s.PlaybackRegionsEnabled then
		local ok = pcall(function() pl.PlaybackRegion = NumberRange.new(r.Min, r.Max) end)
		if not ok then pl.TimePosition = r.Min end
	end
	pl:Play()
	local life = math.min(cut or 3, if s.Looped then (cut or 3) else (r.Max - r.Min) + 0.05)
	task.spawn(function()
		if fadeIn then
			local steps = 5
			for i = 1, steps do
				if not h.Parent then return end
				pl.Volume = vol * i / steps
				task.wait(fadeIn / steps)
			end
		end
		local f = math.min(fade or 0, life)
		task.wait(math.max(0, life - f - (fadeIn or 0)))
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
_G.SON006_ARRET = function()
	for _, h in playing do
		if h.Parent then h:Destroy() end
	end
	table.clear(playing)
	return "coupé"
end

-- joue le candidat s du moment m comme le jeu le jouera
local function playMoment(m, s: Sound, list)
	local base = listenVolume(s, list, m.vol)
	if m.loop then
		play(s, base, m.loop, 2, 1)
		task.wait(m.loop + 0.3)
	elseif m.ticks then
		play(s, base, 0.2, 0.02)
		for _, gap in m.ticks do
			task.wait(gap)
			play(s, base, 0.2, 0.02) -- même volume, même hauteur : le ralentissement vient des écarts seulement
		end
		task.wait(0.4)
	else
		play(s, base, m.cut or 1.5, 0.3)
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
_G.SON006_AVEUGLE = function(n)
	local m = momentOf(n)
	local list = sounds(folderOf(n))
	local order = table.clone(list)
	for i = #order, 2, -1 do
		-- script d'écoute en Edit : math.random ne sert qu'à mélanger A, B, C
		local j = math.random(i)
		order[i], order[j] = order[j], order[i]
	end
	drawn[n] = order
	lastN = n
	playOrder(m, order, list)
	return m.name .. " : A, B, C une fois chacun ; _G.SON006_REJOUER(" .. n .. ") pour réécouter, _G.SON006_REVELER() pour les noms"
end
-- réécoute le dernier tirage du moment n dans le même ordre (A, B, C), ou la seule lettre donnée (1 = A, 2 = B, 3 = C)
_G.SON006_REJOUER = function(n, lettre)
	local order = drawn[n]
	assert(order, "aucun tirage pour le moment " .. tostring(n) .. " : _G.SON006_AVEUGLE(" .. tostring(n) .. ")")
	playOrder(momentOf(n), order, sounds(folderOf(n)), lettre)
	lastN = n
	return "rejoué"
end
-- qui était A, B, C : le dernier moment tiré, ou le moment n
_G.SON006_REVELER = function(n)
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
_G.SON006_ECOUTE = function(n, k)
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

-- 5. Tableaux à recopier ---------------------------------------------------------------------------------------------------------
_G.SON006_CANDIDATS = function()
	local lines = { "moment | k | titre | auteur | ID | durée (s) | région (s) | centre (Hz) | graves | coupé" }
	local root = rootFolder(false)
	if root == nil then return "rien posé : _G.SON006_MESURER(n)" end
	for _, m in MOMENTS do
		local f = root:FindFirstChild(folderName(m))
		if f then
			for i, s in sounds(f :: Folder) do
				local region = if s.PlaybackRegionsEnabled then string.format("%.3f à %.3f", s.PlaybackRegion.Min, s.PlaybackRegion.Max) else "entier (boucle)"
				table.insert(lines, string.format("%s | %d | %s | %s | %s | %.3f | %s | %s | %s | %s", m.name, i,
					tostring(s:GetAttribute("Titre")), tostring(s:GetAttribute("Auteur")), tostring(s:GetAttribute("Id")),
					s:GetAttribute("Duree") or 0, region, tostring(s:GetAttribute("Centre")),
					tostring(s:GetAttribute("Graves")), tostring(s:GetAttribute("Coupe"))))
			end
		end
	end
	local text = table.concat(lines, "\n")
	print(text)
	return text
end
_G.SON006_REGIONS = function()
	local lines = {}
	local root = rootFolder(false)
	if root == nil then return "rien posé : _G.SON006_MESURER(n)" end
	for _, m in MOMENTS do
		local f = root:FindFirstChild(folderName(m))
		if f then
			for _, s in sounds(f :: Folder) do
				if s.PlaybackRegionsEnabled then
					local r = s.PlaybackRegion
					table.insert(lines, string.format("\t[%s] = { %.3f, %.3f }, -- %s", tostring(s:GetAttribute("Id")), r.Min, r.Max, tostring(s:GetAttribute("Titre"))))
				end
			end
		end
	end
	local text = table.concat(lines, "\n")
	print(text)
	return text
end

-- 6. Licences : lecture seule du place ouvert ---------------------------------------------------------------------------------------
-- Pour chaque Sound de ReplicatedStorage/Assets/Sounds et Assets/Music : l'auteur du SoundId (GetProductInfo). Liste ceux qui ne sont
-- ni ProSoundEffects, ni APMOfficial, ni Roblox. Ne modifie rien.
_G.SON006_LICENCES = function()
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	assert(assets, "ReplicatedStorage/Assets absent : à lancer dans le DEV")
	local roots = {}
	for _, name in { "Sounds", "Music" } do
		local f = assets:FindFirstChild(name)
		if f then table.insert(roots, f) end
	end
	local total, bad, unread = 0, {}, {}
	local cache = {}
	for _, root in roots do
		for _, d in root:GetDescendants() do
			if d:IsA("Sound") then
				total += 1
				local id = tonumber(string.match(d.SoundId, "%d+"))
				if id == nil then
					table.insert(unread, d:GetFullName() .. " : pas de SoundId")
				else
					if cache[id] == nil then
						local ok, info = pcall(function()
							return MarketplaceService:GetProductInfo(id, Enum.InfoType.Asset)
						end)
						if ok and type(info) == "table" and type(info.Creator) == "table" then
							cache[id] = { author = tostring(info.Creator.Name), title = tostring(info.Name) }
						else
							cache[id] = { author = "?", title = "?" }
						end
						task.wait(0.08)
					end
					local c = cache[id]
					if c.author == "?" then
						table.insert(unread, d:GetFullName() .. " : " .. id .. " illisible")
					elseif not CFG.Allowed[c.author] then
						table.insert(bad, string.format("%s | %d | %s | %s", d:GetFullName(), id, c.title, c.author))
					end
				end
			end
		end
	end
	local text = string.format("%d sons relus, %d hors licence, %d illisibles", total, #bad, #unread)
	if #bad > 0 then text ..= "\nHORS LICENCE (nom | ID | titre | auteur) :\n  " .. table.concat(bad, "\n  ") end
	if #unread > 0 then text ..= "\nILLISIBLES :\n  " .. table.concat(unread, "\n  ") end
	print(text)
	return text
end

return "prêt (rien ne joue) : _G.SON006_LISTE() ; _G.SON006_MESURER_TOUT() ; _G.SON006_AVEUGLE(n) ; _G.SON006_REVELER() ; _G.SON006_CANDIDATS() ; _G.SON006_REGIONS() ; _G.SON006_LICENCES()"

-- SON-008 : séance d'écoute « un son pour chaque changement visible du jeu » (rattrapage BENCH-OEUFS, 12/12).
-- Les 12 trous qui ne sont PAS déjà dans SON-006 (alarme, vigile, prise, abri, récompense, roue, ambiances, zone, nuit…) :
-- onglet, nouvel objet dans l'Index, pastille « prête », verrou, palier du tapis, départ de la roue, début d'événement,
-- objet posé, objet retiré, mutation, gardien qui dort, nouvelle consigne du tuto. Inventaire : docs/claude/taches/SON-008.md.
--
-- À lancer par l'exécutant Studio, dans le LAB, en Edit, sans Play (jeton LAB ; barre de commande ; le script attend (task.wait) :
-- ne pas fermer Studio pendant la mesure, environ 3 minutes pour les 12 moments).
--
-- DRY_RUN D'ABORD (valeur par défaut : true). En DRY_RUN le script LIT et MESURE, il ne pose RIEN :
--   * il revérifie l'auteur de chaque candidat (MarketplaceService:GetProductInfo, lecture seule) ;
--   * il mesure en MUET (AudioPlayer -> AudioFader à 0 -> sortie ; AudioPlayer -> AudioAnalyzer) : durée, début et fin
--     audibles, pic, centre du spectre, part des graves ;
--   * il imprime et renvoie le tableau (_G.SON008_CANDIDATS) ; aucun Sound, aucun dossier n'est créé dans le Workspace.
-- Quand le tableau est sain (3 candidats par moment), _G.SON008_DRY_RUN(false) puis _G.SON008_MESURER_TOUT() posent les
-- Sound dans Workspace/_ECOUTE_Son008/NN_<Nom>/k_<Titre> (LAB seulement, jamais le DEV) ; Clément écoute alors à l'aveugle.
--
-- Candidats : bibliothèque Roblox sous licence seulement (compte Roblox, ProSoundEffects, APMOfficial ; APM est réservé à Roblox,
-- permis dans le jeu). Les ID viennent d'une recherche publique du catalogue (titre, auteur, durée) faite le 12/12 ; le script les
-- RE-VÉRIFIE : le créateur doit être ProSoundEffects, APMOfficial ou Roblox, sinon le candidat est jeté. Aucun son de joueur, aucun
-- son d'un autre jeu ou de leurs vidéos, rien du cache rbx-storage, aucun téléchargement. Les « réserves » ne servent que si un des
-- 3 premiers est écarté par la mesure (trop aigu, muet, ne se charge pas, titre « qui monte »).
--
-- Écarté à la mesure : centre du spectre au-dessus de la limite du moment (maxC), son muet (pic < 0,04), titre contenant rise,
-- riser, rising, whistle, ascend, power up, build up (rien ne monte).
--
-- Mode d'emploi (coller le script, puis une ligne à la fois ; les _G meurent à la fermeture de Studio : tout recoller) :
--   _G.SON008_LISTE()              les 12 moments et leurs numéros
--   _G.SON008_DRY_RUN([b])         lit ou change le mode (true = rien n'est posé)
--   _G.SON008_MESURER(n)           mesure (muet) les candidats du moment n ; en DRY_RUN, rien n'est posé
--   _G.SON008_MESURER_TOUT()       les 12, l'un après l'autre
--   _G.SON008_CANDIDATS()          le tableau (moment, k, titre, auteur, ID, durée, région, centre, graves) à recopier dans la tâche
--   _G.SON008_REGIONS()            les lignes « [ID] = { début, fin }, » pour le rangement (après le choix de Clément)
--   _G.SON008_AVEUGLE(n)           (hors DRY_RUN) moment n : les 3 candidats mélangés A, B, C, comme dans le jeu
--   _G.SON008_SUIVANT()            (hors DRY_RUN) tire le moment suivant dans l'ordre 1 à 12
--   _G.SON008_REJOUER(n[, i])      réécoute le dernier tirage du moment n (ou la lettre i : 1 = A, 2 = B, 3 = C)
--   _G.SON008_REVELER([n])         qui était A, B, C
--   _G.SON008_ECOUTE(n[, k])       les candidats du moment n avec leur numéro
--   _G.SON008_ARRET()              coupe tout ce qui joue
--
-- Comment chaque moment est joué (comme le jeu le jouera) : un coup, coupé en fondu à la durée « cut » ; 11 (gardien qui dort) : 10 s
-- en boucle, fondu d'entrée de 1 s et de sortie de 2 s. Les volumes d'écoute sont égalisés sur le pic mesuré : on compare les timbres,
-- pas la force. Les volumes du jeu sont dans le tableau MOMENTS (champ vol). PlaybackSpeed toujours 1.

local MarketplaceService = game:GetService("MarketplaceService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local DRY_RUN = true -- true : lecture et mesure seulement, aucun Sound posé

local CFG = {
	Allowed = { ProSoundEffects = true, APMOfficial = true, Roblox = true },
	MinPeak = 0.04, -- pic linéaire sous lequel le son est trop faible pour juger
	Lead = 0.002, -- s avant l'attaque mesurée (PlaybackRegion)
	Tail = 0.04, -- s après la fin audible
	Root = "_ECOUTE_Son008",
	AvoidTitle = { "rise", "riser", "rising", "whistle", "ascend", "power up", "powerup", "build up", "buildup" },
}

-- Un moment = un dossier du LAB.
--   name, folder : le nom du Sound dans Assets/Sounds/<folder> ; vol : volume de jeu proposé (étages de la fiche : petits 0,2 à 0,3 ;
--   moyens 0,5 ; grands 0,8 à 1,5) ; maxC : centre du spectre toléré (Hz) ; listen : durée mesurée au plus (s) ; cut : durée jouée
--   à l'écoute (s) ; clip : durée maximale gardée (un seul clic dans un fichier plus long) ; full : boucle d'ambiance, pas de découpe ;
--   loop : durée de l'écoute d'une boucle ; cands : les 3 premiers ; reserves : remplaçants dans l'ordre. Entrée : { id, titre }.
local MOMENTS = {
	{ n = 1, name = "Tab_Switch", folder = "UI", vol = 0.25, maxC = 3200, listen = 1.2, cut = 0.4, clip = 0.15,
		note = "tu changes d'onglet (Index, récompenses, boutiques, inventaire) : un petit clic sec, plus bas que le clic des boutons ; jamais en rafale",
		cands = {
			{ 17208408337, "Roblox GUI - Tab" },
			{ 9116158538, "Keyboard Typing 3 (SFX)" },
			{ 15675032796, "Roblox_UI_Small_Click" },
		},
		reserves = {
			{ 9116159128, "Keyboard Typing 11 (SFX)" },
			{ 9119719019, "Switches Big And Small Clicks 3 (SFX)" },
		} },
	{ n = 2, name = "Index_New", folder = "Shop", vol = 0.4, maxC = 3500, listen = 2.5, cut = 1.4,
		note = "un objet que tu n'avais jamais eu s'ajoute à l'Index (la silhouette devient l'objet) : une petite découverte, un seul son, rien qui monte",
		cands = {
			{ 16480570986, "Audio/Roblox_Pinball_Bumper_Low_Bells_02" },
			{ 15675055424, "Roblox_UI_Cute_Pop" },
			{ 17208204604, "Roblox GUI - Bubble" },
		},
		reserves = {
			{ 9117841338, "Pop Airy 1 (SFX)" },
			{ 15675043410, "Roblox_UI_Tonal_Stinger" },
		} },
	{ n = 3, name = "Badge_Pop", folder = "UI", vol = 0.25, maxC = 3500, listen = 2.5, cut = 1.0, clip = 0.7,
		note = "une pastille « ! » s'allume sur un bouton du HUD (récompense prête, cadeau, quête finie) : un petit pop discret, une seule fois",
		cands = {
			{ 17208372272, "Roblox GUI - Notification Low" },
			{ 9117839765, "Pop Airy 26 (SFX)" },
			{ 15675085146, "Roblox_UI_Indicator" },
		},
		reserves = {
			{ 16480553937, "Audio/Roblox_Pinball_Small_Button_Press_02" },
			{ 17208339919, "Roblox GUI - Hover 01" },
		} },
	{ n = 4, name = "Shop_Lock", folder = "Shop", vol = 0.5, maxC = 3500, listen = 3, cut = 1.5, clip = 1.2,
		note = "tu verrouilles ou déverrouilles ta boutique (le verrou, l'invite « Lock ») : un cadenas ou un pêne qui tourne, un seul son",
		cands = {
			{ 9116175991, "Keys In Padlock 1 (SFX)" },
			{ 9114144270, "Door Lock Turn Deadbolt 11 (SFX)" },
			{ 9117185722, "Padlock Open Lock Pick Up Throw Down 1 (SFX)" },
		},
		reserves = {
			{ 9116176070, "Keys In Padlock 3 (SFX)" },
			{ 9114143852, "Door Lock Turn Deadbolt 3 (SFX)" },
		} },
	{ n = 5, name = "Tier_Up", folder = "Shop", vol = 0.8, maxC = 3800, listen = 4, cut = 2.2,
		note = "un palier du tapis est franchi (×2 SPEED acheté, ou la vitesse de la zone suivante atteinte) : un son plein et sourd, un seul, sans note qui monte",
		cands = {
			{ 17208380755, "Roblox GUI - Purchase" },
			{ 15675043410, "Roblox_UI_Tonal_Stinger" },
			{ 9120103827, "Toggle Switch Metal Industrial Equipment 30 (SFX)" },
		},
		reserves = {
			{ 9114630316, "Gong Hit Resonant Trail 1 (SFX)" },
			{ 16480560696, "Audio/Roblox_Pinball_Giant_Button_Press_02" },
		} },
	{ n = 6, name = "Wheel_Spin", folder = "UI", vol = 0.4, maxC = 3500, listen = 2.5, cut = 1.2,
		note = "tu lances la roue de la fortune : un départ net (un souffle ou un cliquet qui s'enclenche), avant les tics de la roue",
		cands = {
			{ 15675028888, "Roblox_UI_Whoosh_02" },
			{ 17208405682, "Roblox GUI - Swipe" },
			{ 9118046160, "Ratchet Wrench Gear Winding 1 (SFX)" },
		},
		reserves = {
			{ 15675012262, "Roblox_UI_Whoosh_04" },
			{ 15675024286, "Roblox_UI_Whoosh_01" },
		} },
	{ n = 7, name = "Event_Start", folder = "UI", vol = 0.5, maxC = 3200, listen = 4, cut = 2.5,
		note = "un événement ou une chance serveur démarre (la bannière du bas apparaît, ou une annonce à tout le serveur) : un seul signal doux, une fois",
		cands = {
			{ 17208335138, "Roblox GUI - Hello" },
			{ 9119447936, "Sparkle Bell Tree Wind Chimes 1 (SFX)" },
			{ 9125585534, "Gong Chinese Style Single Hits Various Versi (SFX)" },
		},
		reserves = {
			{ 15675016548, "Roblox_UI_Piano_Hello" },
			{ 9114630316, "Gong Hit Resonant Trail 1 (SFX)" },
		} },
	{ n = 8, name = "Item_Place", folder = "Shop", vol = 0.6, maxC = 2600, listen = 2.5, cut = 1.0, clip = 0.6,
		note = "tu poses un objet sur son présentoir : un petit choc de bois ou de carton, mat, qui dit « posé » (remplace le frottement de Place_Release)",
		cands = {
			{ 9114054266, "Department Store Box 1 (SFX)" },
			{ 9114061295, "Desk Drawer 4 (SFX)" },
			{ 9113562640, "Box Grab Department Store Type 8 (SFX)" },
		},
		reserves = {
			{ 9113722325, "Cardboard Carton 4 (SFX)" },
			{ 9118733774, "Rubber Mat Hits Drops Impacts 2 (SFX)" },
		} },
	{ n = 9, name = "Item_Remove", folder = "Shop", vol = 0.35, maxC = 3000, listen = 2.5, cut = 1.0, clip = 0.6,
		note = "tu retires un objet de son présentoir ou tu le déséquipes : plus bas et plus doux que la pose, un seul son",
		cands = {
			{ 17208389987, "Roblox GUI - Recycle" },
			{ 17208319162, "Roblox GUI - Pickup" },
			{ 9114061142, "Desk Drawer 1 (SFX)" },
		},
		reserves = {
			{ 15675037413, "Roblox_UI_Paper_Swipe" },
			{ 9117449635, "Plastic Case 3 (SFX)" },
		} },
	{ n = 10, name = "Mutation_Reveal", folder = "Reveal", vol = 0.8, maxC = 3600, listen = 5, cut = 3.0,
		note = "un objet sort avec une mutation (Big, Gold, Rainbow…) : un grand moment court, un coup et sa queue, sans note qui monte",
		cands = {
			{ 1841209502, "Beautiful Shimmer" },
			{ 1847237532, "Game Cue E" },
			{ 1847237754, "Timpanissimo B" },
		},
		reserves = {
			{ 1847254868, "Mini Sting 21" },
			{ 1847231491, "Cool Crunch G" },
		} },
	{ n = 11, name = "Guard_Snore", folder = "Chase", vol = 0.25, maxC = 1800, listen = 6, full = true, loop = 10,
		note = "un vigile dort (Sleeping Guards) : un ronflement bas et lent, en boucle, entendu de près seulement (3D, portée courte)",
		cands = {
			{ 9113587030, "Breath Snoring 2 (SFX)" },
			{ 9113862735, "Comic Snoring Male Vocals Steady Pace 5 (SFX)" },
			{ 9113862581, "Comic Snoring Male Vocals Steady Pace 2 (SFX)" },
		},
		reserves = {
			{ 9113862741, "Comic Snoring Male Vocals Steady Pace 4 (SFX)" },
			{ 9113862899, "Comic Snoring Male Vocals Steady Pace 8 (SFX)" },
		} },
	{ n = 12, name = "Tutorial_Step", folder = "UI", vol = 0.3, maxC = 3500, listen = 2, cut = 0.8, clip = 0.5,
		note = "une nouvelle consigne du tuto apparaît (« BREAK THE WINDOW! », « FIND A BOX! »…) : un petit pop doux, sans texte qui crépite",
		cands = {
			{ 17208396156, "Roblox GUI - Select" },
			{ 16480568148, "Audio/Roblox_Pinball_Bumper_Soft_Click_05" },
			{ 15675059323, "Roblox_UI_Bright_Click" },
		},
		reserves = {
			{ 16480553937, "Audio/Roblox_Pinball_Small_Button_Press_02" },
			{ 17208399163, "Roblox GUI - Send" },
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

-- 1. Auteur : lecture seule, jamais un son de joueur -------------------------------------------------------------------------
local function creatorOf(id: number): string?
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(id, Enum.InfoType.Asset)
	end)
	if ok and type(info) == "table" and type(info.Creator) == "table" then
		return tostring(info.Creator.Name)
	end
	return nil
end

-- 2. Mesure en muet ------------------------------------------------------------------------------------------------------------
local function measure(id: number, listen: number)
	local h = Instance.new("Folder")
	h.Name = "_Son008Mesure"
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

-- 3. Mesure d'un moment (et pose si DRY_RUN est false) ---------------------------------------------------------------------------
local RESULTS = {} -- [n] = { { k, id, titre, auteur, mes } }

local function build(n: number): string
	local m = momentOf(n)
	local folder: Folder? = nil
	if not DRY_RUN then
		local root = rootFolder(true) :: Folder
		local old = root:FindFirstChild(folderName(m))
		if old then old:Destroy() end
		local f = Instance.new("Folder")
		f.Name = folderName(m)
		f:SetAttribute("Nom", m.name)
		f:SetAttribute("Dossier", m.folder)
		f:SetAttribute("Volume", m.vol)
		f:SetAttribute("Note", m.note)
		f.Parent = root
		folder = f
	end
	local queue = {}
	for _, c in m.cands do table.insert(queue, c) end
	for _, c in m.reserves do table.insert(queue, c) end
	local picked, report = 0, {}
	RESULTS[n] = {}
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
			table.insert(RESULTS[n], { k = picked, id = id, titre = title, auteur = author, mes = mes, clip = m.clip })
			if mes.coupe and not m.full then
				table.insert(report, "coupé " .. id .. " : la queue dépasse " .. m.listen .. " s, le code la finit par un fondu")
			end
			if folder then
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
			end
		end
	end
	local text = string.format("%02d_%s : %d candidats mesurés%s", m.n, m.name, picked, if DRY_RUN then " (DRY_RUN : rien posé)" else " et posés")
	if picked < 3 then text ..= " (MOINS DE 3 : à signaler au chef son)" end
	if #report > 0 then text ..= "\n  " .. table.concat(report, "\n  ") end
	return text
end

_G.SON008_LISTE = function()
	local t = {}
	for _, m in MOMENTS do table.insert(t, m.n .. " " .. m.name) end
	return table.concat(t, " | ")
end
_G.SON008_DRY_RUN = function(b)
	if b ~= nil then DRY_RUN = b == true end
	return "DRY_RUN = " .. tostring(DRY_RUN) .. (if DRY_RUN then " (rien n'est posé)" else " (les Sound sont posés dans Workspace/" .. CFG.Root .. ", LAB seulement)")
end
_G.SON008_MESURER = function(n)
	return build(n)
end
_G.SON008_MESURER_TOUT = function()
	local out = {}
	for _, m in MOMENTS do
		table.insert(out, build(m.n))
		print("[SON008] " .. out[#out])
	end
	return table.concat(out, "\n")
end

-- 4. Écoute (hors DRY_RUN) --------------------------------------------------------------------------------------------------------
local function folderOf(n: number): Folder
	assert(not DRY_RUN, "DRY_RUN est true : rien n'est posé, rien à écouter. _G.SON008_DRY_RUN(false) puis _G.SON008_MESURER_TOUT()")
	local m = momentOf(n)
	local root = rootFolder(false)
	local f = if root then root:FindFirstChild(folderName(m)) else nil
	assert(f, folderName(m) .. " absent : lancer _G.SON008_MESURER(" .. n .. ")")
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
-- cut : durée de lecture (s) ; fade : fondu de sortie (s) ; fadeIn : fondu d'entrée (s, boucles)
local function play(s: Sound, vol: number, cut: number?, fade: number?, fadeIn: number?)
	local h = Instance.new("Folder")
	h.Name = "_Son008Ecoute"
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
_G.SON008_ARRET = function()
	for _, h in playing do
		if h.Parent then h:Destroy() end
	end
	table.clear(playing)
	return "coupé"
end

local function playMoment(m, s: Sound, list)
	local base = listenVolume(s, list, m.vol)
	if m.loop then
		play(s, base, m.loop, 2, 1)
		task.wait(m.loop + 0.3)
	else
		play(s, base, m.cut or 1.5, 0.15)
		task.wait((m.cut or 1.5) + 0.2)
	end
end

local drawn = {} -- par moment : ordre des Sound du dernier tirage
local lastN = nil
local function playOrder(m, order, list, only: number?)
	for i, s in order do
		if only == nil or i == only then
			playMoment(m, s, list)
			task.wait(1.0)
		end
	end
end
_G.SON008_AVEUGLE = function(n)
	local m = momentOf(n)
	local list = sounds(folderOf(n))
	local order = table.clone(list)
	for i = #order, 2, -1 do
		-- script d'écoute en Edit : math.random ne sert qu'à mélanger A, B, C (aucun achat ; MarketplaceService ne sert qu'à lire l'auteur d'un son)
		-- fwjelaa-ignore: paid-random-no-policy (faux positif : aucun achat) lihfolk-ignore: paid-random-no-policy
		local j = math.random(i)
		order[i], order[j] = order[j], order[i]
	end
	drawn[n] = order
	lastN = n
	playOrder(m, order, list)
	return m.name .. " : A, B, C une fois chacun ; _G.SON008_REJOUER(" .. n .. ") pour réécouter, _G.SON008_REVELER() pour les noms"
end
local nextN = 0
_G.SON008_SUIVANT = function()
	nextN = nextN % #MOMENTS + 1
	return _G.SON008_AVEUGLE(MOMENTS[nextN].n)
end
_G.SON008_REJOUER = function(n, lettre)
	local order = drawn[n]
	assert(order, "aucun tirage pour le moment " .. tostring(n) .. " : _G.SON008_AVEUGLE(" .. tostring(n) .. ")")
	playOrder(momentOf(n), order, sounds(folderOf(n)), lettre)
	lastN = n
	return "rejoué"
end
_G.SON008_REVELER = function(n)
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
_G.SON008_ECOUTE = function(n, k)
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

-- 5. Tableaux à recopier (valables en DRY_RUN : ils lisent les résultats de la mesure, pas le Workspace) -------------------------
_G.SON008_CANDIDATS = function()
	local lines = { "moment | k | titre | auteur | ID | durée (s) | début (s) | fin (s) | pic | centre (Hz) | graves | coupé" }
	for _, m in MOMENTS do
		for _, r in RESULTS[m.n] or {} do
			local mes = r.mes
			table.insert(lines, string.format("%s | %d | %s | %s | %d | %.3f | %.3f | %.3f | %.2f | %d | %.2f | %s", m.name, r.k, r.titre,
				r.auteur, r.id, mes.len, mes.startAt, mes.finS, mes.pmax, math.floor(mes.centre), mes.graves, tostring(mes.coupe == true)))
		end
	end
	if #lines == 1 then return "rien mesuré : _G.SON008_MESURER_TOUT()" end
	local text = table.concat(lines, "\n")
	print(text)
	return text
end
_G.SON008_REGIONS = function()
	local lines = {}
	for _, m in MOMENTS do
		for _, r in RESULTS[m.n] or {} do
			if not m.full then
				local st = math.max(0, r.mes.startAt - CFG.Lead)
				local en = math.min(r.mes.len, r.mes.finS + CFG.Tail)
				if m.clip then en = math.min(en, st + m.clip) end
				table.insert(lines, string.format("\t[%d] = { %.3f, %.3f }, -- %s (%s)", r.id, st, math.max(en, st + 0.02), r.titre, m.name))
			end
		end
	end
	if #lines == 0 then return "rien mesuré : _G.SON008_MESURER_TOUT()" end
	local text = table.concat(lines, "\n")
	print(text)
	return text
end

return "prêt, DRY_RUN = true (rien ne joue, rien n'est posé) : _G.SON008_LISTE() ; _G.SON008_MESURER_TOUT() ; _G.SON008_CANDIDATS() ; puis _G.SON008_DRY_RUN(false) pour poser et écouter"

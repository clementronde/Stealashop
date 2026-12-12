-- SON-007 : écoute à l'aveugle de l'échelle des billets (une plaque, puis la suivante un peu plus aiguë, etc.).
-- À coller dans la barre de commande de Studio, en Edit, dans le LAB (pas le DEV). Ne crée que des AudioPlayer
-- temporaires, détruits à la fin ; aucun Sound, aucun fichier, aucun Play.
--
-- Fonctions laissées dans _G :
--   _G.SON007_MESURER()          en muet : durée, pic, centre du spectre de chaque candidat à ×1 et au plafond (sans rien jouer)
--   _G.SON007_ECHELLE(n)         joue l'échelle du candidat n à l'aveugle (n = 1 à #CANDIDATS) ; Clément dit lequel il préfère
--   _G.SON007_REGLAGES(pas, max, delai) change le pas (0,06 = +6 %), le nombre de pas et l'écart entre plaques (s)
--   _G.SON007_RETOUR()           joue 4 plaques, une pause plus longue que le délai de retour, puis 1 plaque : doit repartir du ton de base
--   _G.SON007_REVELER()          affiche la liste numérotée avec auteur et durée (GetProductInfo)
--   _G.SON007_ARRET()
-- Règle du projet : sons de ProSoundEffects, APMOfficial ou Roblox seulement ; SON007_REVELER relit l'auteur de chaque ID.

local CANDIDATS = {
	{ id = 9113728756, nom = "Cash Register 5 (ProSoundEffects, 1,4 s)", debut = 0 },
	{ id = 9113728625, nom = "Cash Register 1 (ProSoundEffects, 1,5 s)", debut = 0 },
	{ id = 9113728042, nom = "Cash Register 1 long (ProSoundEffects, 2,1 s)", debut = 0 },
	{ id = 17208319162, nom = "Roblox GUI - Pickup (Roblox)", debut = 0 },
}

local PAS = 0.06 -- +6 % par plaque
local MAX_PAS = 8 -- plafond
local ECART = 0.5 -- s entre deux plaques de la série (à régler sur la vitesse de course : 0,3 à 1 s)
local DELAI_RETOUR = 1.2 -- s sans plaque avant le retour au ton de base
local VOLUME = 0.5 -- le Volume de Cash_Pad

local old = rawget(_G, "SON007_ARRET")
if type(old) == "function" then
	pcall(old)
end

local live: { Instance } = {}
local stopped = false
local function wire(a: Instance, b: Instance, parent: Instance)
	local w = Instance.new("Wire")
	w.SourceInstance = a
	w.TargetInstance = b
	w.Parent = parent
end

local function hit(c: any, speed: number)
	local f = Instance.new("Folder")
	f.Name = "_SON007_HIT"
	f.Parent = workspace
	table.insert(live, f)
	local pl = Instance.new("AudioPlayer")
	pl.Asset = "rbxassetid://" .. c.id
	pl.Volume = VOLUME
	pl.PlaybackSpeed = speed
	pl.Parent = f
	local out = Instance.new("AudioDeviceOutput")
	out.Parent = f
	wire(pl, out, f)
	local t0 = os.clock()
	while not pl.IsReady and os.clock() - t0 < 5 do
		task.wait()
	end
	pl.TimePosition = c.debut
	pl:Play()
	task.delay(3, function()
		f:Destroy()
	end)
end

local function echelle(c: any)
	for k = 0, MAX_PAS do
		if stopped then
			return
		end
		hit(c, (1 + PAS) ^ k)
		task.wait(ECART)
	end
end

local selection: number? = nil
local function numero(n: number)
	stopped = false
	local c = CANDIDATS[n]
	if not c then
		warn("SON007 : candidat " .. n .. " absent")
		return
	end
	selection = n
	print(string.format("[SON-007] écoute n° %d : %d pas de +%.0f %% toutes les %.2f s", n, MAX_PAS + 1, PAS * 100, ECART))
	echelle(c)
end

_G.SON007_ECHELLE = function(n: number)
	task.spawn(numero, n)
end
_G.SON007_REGLAGES = function(pas: number?, maxPas: number?, ecart: number?)
	PAS = pas or PAS
	MAX_PAS = maxPas or MAX_PAS
	ECART = ecart or ECART
	print(string.format("[SON-007] pas %.2f, plafond %d, écart %.2f s, retour après %.2f s", PAS, MAX_PAS, ECART, DELAI_RETOUR))
end
_G.SON007_RETOUR = function()
	task.spawn(function()
		stopped = false
		local c = CANDIDATS[selection or 1]
		for k = 0, 3 do
			hit(c, (1 + PAS) ^ k)
			task.wait(ECART)
		end
		task.wait(DELAI_RETOUR + 0.3)
		hit(c, 1)
		print("[SON-007] retour : la dernière plaque doit sonner comme la première")
	end)
end
_G.SON007_ARRET = function()
	stopped = true
	for _, f in live do
		pcall(function()
			f:Destroy()
		end)
	end
	table.clear(live)
end

local function measureOne(id: number, speed: number): string
	local tmp = Instance.new("Folder")
	tmp.Name = "_SON007_MESURE"
	tmp.Parent = workspace
	local pl = Instance.new("AudioPlayer")
	pl.Asset = "rbxassetid://" .. id
	pl.PlaybackSpeed = speed
	pl.Parent = tmp
	local an = Instance.new("AudioAnalyzer")
	an.SpectrumEnabled = true
	an.Parent = tmp
	local fa = Instance.new("AudioFader")
	fa.Volume = 0
	fa.Parent = tmp
	local out = Instance.new("AudioDeviceOutput")
	out.Parent = tmp
	wire(pl, an, tmp)
	wire(pl, fa, tmp)
	wire(fa, out, tmp)
	local t0 = os.clock()
	while not pl.IsReady and os.clock() - t0 < 6 do
		task.wait()
	end
	if not pl.IsReady then
		tmp:Destroy()
		return "non chargé"
	end
	local len = pl.TimeLength
	pl:Play()
	local s0, cent, n, peak, first, last = os.clock(), 0, 0, 0, nil, 0
	while os.clock() - s0 < math.min(len / speed, 4) + 0.1 do
		local r = an.RmsLevel
		peak = math.max(peak, an.PeakLevel)
		if r > 0.01 then
			local t = os.clock() - s0
			first = first or t
			last = t
			local sp = an:GetSpectrum()
			local tot, wsum = 0, 0
			for i, v in sp do
				tot += v
				wsum += v * (i - 0.5) * 24000 / #sp
			end
			if tot > 0 then
				cent += wsum / tot
				n += 1
			end
		end
		task.wait()
	end
	tmp:Destroy()
	return string.format("audible %.2f-%.2f s | pic %.2f | centre %d Hz", first or 0, last, peak, if n > 0 then math.floor(cent / n) else 0)
end

_G.SON007_MESURER = function()
	task.spawn(function()
		local lines = {}
		for i, c in CANDIDATS do
			local base = measureOne(c.id, 1)
			local top = measureOne(c.id, (1 + PAS) ^ MAX_PAS)
			table.insert(lines, string.format("%d | %s\n   ×1 : %s\n   ×%.2f : %s", i, c.nom, base, (1 + PAS) ^ MAX_PAS, top))
		end
		print("[SON-007] mesure en muet\n" .. table.concat(lines, "\n"))
	end)
end

_G.SON007_REVELER = function()
	local MPS = game:GetService("MarketplaceService")
	for i, c in CANDIDATS do
		local ok, info = pcall(function()
			return MPS:GetProductInfo(c.id, Enum.InfoType.Asset)
		end)
		local auteur = if ok then tostring(info.Creator.Name) else "illisible"
		local ok2 = auteur == "ProSoundEffects" or auteur == "APMOfficial" or auteur == "Roblox"
		print(string.format("%d | %d | %s | auteur %s | %s", i, c.id, c.nom, auteur, if ok2 then "licence OK" else "HORS LICENCE : ne pas utiliser"))
	end
end

print("[SON-007] prêt : _G.SON007_MESURER(), _G.SON007_ECHELLE(1 à " .. #CANDIDATS .. "), _G.SON007_RETOUR(), _G.SON007_REVELER(), _G.SON007_ARRET()")

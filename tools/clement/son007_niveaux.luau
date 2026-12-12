-- SON-007 : audit des niveaux sonores du jeu, puis correction du Volume seulement (jamais un SoundId, un nom, un code).
-- À coller dans la barre de commande de Studio, en Edit, dans le DEV (placeId 131580149465482). Rejouable.
--
-- Trois réglages en haut :
--   APPLY   = false : essai à blanc (DRY_RUN). Mesure et affiche le tableau, n'écrit rien. true : écrit les Volume.
--   RESTORE = true  : remet les Volume d'avant (attribut Volume_Avant_SON007), et rien d'autre.
--   MODE    = "mediane" : la cible d'un son est le niveau médian de sa famille (tous à la même hauteur dans la famille,
--             l'équilibre général du jeu est gardé). "absolu" : cible fixe en dB par famille (TARGET_DB).
--
-- Mesure sans jouer (méthode du projet) : AudioPlayer -> AudioAnalyzer, plus AudioFader à 0 -> AudioDeviceOutput. Pour
-- chaque son, RMS pondéré en A (poids par case du spectre, 0 à 24 000 Hz) sur les images où le son est audible (effets :
-- les 3 premières secondes ; musiques : les 12 premières), puis niveau ressenti = RMS pondéré × Volume, en dB.
-- Durée : 6 mesures en parallèle, environ 6 à 8 minutes pour les ~180 sons. Ne laisse rien (dossier _MESURE_TMP détruit).
--
-- Sécurité :
--   * Avant toute écriture : attribut Volume_Avant_SON007 sur chaque Sound touché (posé une seule fois, jamais écrasé) et
--     une copie JSON dans ServerStorage/MapBackups (StringValue SON007_volumes_avant_<date>).
--   * Un son n'est corrigé que si l'écart dépasse TOLERANCE_DB, d'au plus MAX_STEP_DB par passage, Volume entre 0,05 et
--     2, arrondi à 0,05.
--   * PROTEGES : sons validés par Clément à l'écoute (jamais touchés, seulement mesurés et listés).
-- Après un APPLY : save_place, ligne au journal de Studio (docs/claude/journal-studio.md).

local APPLY = false
local RESTORE = false
local MODE = "mediane" -- "mediane" ou "absolu"
local TOLERANCE_DB = 3
local MAX_STEP_DB = 6
local PARALLEL = 6
local LISTEN_EFFECT = 3 -- s mesurées pour un effet
local LISTEN_MUSIC = 12 -- s mesurées pour une musique ou une boucle

local ATTR = "Volume_Avant_SON007"

-- Cibles absolues (mode "absolu"), en dB : RMS pondéré A × Volume. V0 à caler sur la 1re sortie en mode "mediane".
local TARGET_DB = {
	petit = -34, moyen = -28, grand = -22, tres_grand = -18, boucle = -32, musique = -30,
}

-- Famille de chaque son (reprise des 4 étages de tools/clement/sons_volumes_4etages.luau, skill sound-design §3).
local FAMILLES: { [string]: { string } } = {
	petit = { "UI_Hover", "UI_SliderTick", "Unbox_OddsTick", "Train_Tick", "Treadmill_BoostTick", "Bubble_Pop", "UI_Click_Classic",
		"UI_Click_Sharp", "UI_Click_Tick", "UI_Click_Bubble", "UI_Click_Soft", "Shop_BuildClick", "Unbox_Rummage", "Unbox_BoxSlide",
		"Unbox_Toss", "Unbox_InspectHmm", "CameraRadar_Beep" },
	moyen = { "UI_Click", "UI_Open", "UI_Close", "UI_Whoosh", "UI_Success", "UI_Equip", "UI_Deny", "Place_Release", "Cash_Pad",
		"Unbox_TierNote", "Unbox_Rattle", "Unbox_Swing", "Unbox_Kick", "Unbox_KickWhoosh", "Unbox_Windup", "Unbox_InspectDing",
		"Unbox_InspectScan", "Unbox_JunkBoing", "Unbox_JunkSqueak", "Unbox_Silhouette", "Unbox_Tier", "Unbox_Smoke", "Potion_Pick",
		"Potion_Drink", "Witness_Photo", "Witness_Call", "Guard_Radio", "Crowd_Cheer", "Crowd_Boo", "Crowd_Shout", "Crowd_Scream",
		"Crowd_Gasp", "Crowd_Clap", "Crowd_PhotoBurst", "Glass_Hit", "Chase_Whistle", "Shop_Buy", "Unlock", "BenchLift_Top",
		"Trap_Slip", "Trap_Alarm", "Trap_Glue", "Trap_Net", "Night_Start", "Night_End", "Shutter_Close", "Police_Arrive",
		"Throw_Whoosh", "Unbox_CrowbarCreak", "Unbox_CrowbarWedge", "Unbox_DrillThrough", "Unbox_Drill", "Unbox_Saw" },
	grand = { "Cash_Collect", "Cash_Collect_B", "Cash_Collect_C", "Cash_Collect_D", "Offline_Claim", "Heist_Grab", "Grab_Grab",
		"Unbox_Burst", "Unbox_UpgradePop", "Unbox_Confetti", "Heist_Escape", "Glass_BreakShatter", "Glass_BreakThud",
		"Glass_BreakDebris", "Throw_GlassBurst", "Throw_GlassDebris", "Throw_GlassReform", "HitWindow_Impact",
		"HitWindowHeavy_Impact", "SwingBat_Impact", "SwingBat_Hit", "Catch_Impact", "Catch_Slam", "Knockdown_Land", "Arrested_Grab",
		"Throw_Hit", "Shelf_Break", "Ceiling_Crash", "Ceiling_Debris", "Reveal_RarityLow", "Reveal_RarityMid", "Reveal_Land",
		"Reveal_GrowSmall", "Reveal_GrowLarge", "SFX_ChaseStart", "SFX_TruckHit", "SFX_TruckAlarm", "SFX_TruckArrive",
		"SFX_TruckBrake", "Night_WallRise", "Index_Reward", "Unbox_HammerHit", "Unbox_CrowbarCrack", "Bubble_PopBig",
		"TheftAlert_Siren", "Unbox_Open", "Train_Gain" },
	tres_grand = { "Heist_SafeFlash", "Reveal_RarityHigh", "Reveal_GrowColossal", "Reveal_LandColossal", "Rebirth",
		"SFX_TruckExplosion" },
	boucle = { "Heist_Breath", "Chase_Heartbeat", "Chase_Siren" },
	musique = { "MUS_Hub", "MUS_Z1", "MUS_Z2", "MUS_Z3", "MUS_Z4", "MUS_Z5", "MUS_Z6", "MUS_Chase", "MUS_Truck", "MUS_Heist",
		"MUS_Steal", "MUS_Victim", "MUS_Ambient_MorningMood", "MUS_Ambient_Spring", "MUS_Ambient_TurkishMarch",
		"MUS_Ambient_Gymnopedie", "MUS_Ambient_ClairDeLune", "MUS_Ambient_ClassicEaster" },
}
local FAMILLE_DE: { [string]: string } = {}
for fam, names in FAMILLES do
	for _, n in names do
		FAMILLE_DE[n] = fam
	end
end
-- Les sons du Workspace dont le nom commence par Amb_ (ambiances SON-006) : famille "ambiance", cible -36 dB.
TARGET_DB.ambiance = -36

-- Validés par Clément à l'écoute : mesurés, listés, jamais corrigés.
local PROTEGES: { [string]: string } = {
	Train_Gain = "tic du tapis validé le 10/12 (Volume 1,7 voulu, même fichier que Train_Tick)",
	Train_Tick = "tic du tapis validé le 28/11",
	Glass_Hit = "validé (Glass Breaks 4)",
	Glass_BreakThud = "casse de la vitre validée", Glass_BreakShatter = "casse de la vitre validée",
	Glass_BreakDebris = "casse de la vitre validée",
	Bubble_Pop = "bulles validées le 10/12", Bubble_PopBig = "bulles validées le 10/12",
	Unbox_TierNote = "ouverture du colis (SON-005) : séance à part", Unbox_OddsTick = "ouverture du colis (SON-005)",
	Cash_Pad = "kaching choisi par Clément le 23/11 : à remplacer par la recette SON-007, pas à retoucher ici",
}
local function proteged(s: Sound): string?
	if PROTEGES[s.Name] then
		return PROTEGES[s.Name]
	end
	-- l'ouverture du colis (Unbox_*, Reveal_*, Ceiling_*, Shelf_Break) a sa séance d'écoute (SON-005)
	if s.Name:match("^Unbox_") or s.Name:match("^Reveal_") or s.Name:match("^Ceiling_") or s.Name == "Shelf_Break" then
		return "ouverture du colis (SON-005) : séance à part"
	end
	return nil
end

----------------------------------------------------------------------------------------------------------------------
local HttpService = game:GetService("HttpService")
local ServerStorage = game:GetService("ServerStorage")
local RS = game:GetService("ReplicatedStorage")

local function collect(): { Sound }
	local list: { Sound } = {}
	local assets = RS:FindFirstChild("Assets")
	for _, folderName in { "Sounds", "Music" } do
		local f = if assets then assets:FindFirstChild(folderName) else nil
		if f then
			for _, d in f:GetDescendants() do
				if d:IsA("Sound") then
					table.insert(list, d)
				end
			end
		end
	end
	for _, d in workspace:GetDescendants() do
		if d:IsA("Sound") then
			table.insert(list, d)
		end
	end
	return list
end

local function familleOf(s: Sound): string
	if FAMILLE_DE[s.Name] then
		return FAMILLE_DE[s.Name]
	end
	if s.Name:match("^Amb_") then
		return "ambiance"
	end
	if s:IsDescendantOf(workspace) then
		return "ambiance"
	end
	if s:FindFirstAncestor("Music") then
		return "musique"
	end
	if s.Looped then
		return "boucle"
	end
	return "moyen" -- sans autre indication
end

-- Poids A par case (spectre de 0 à 24 000 Hz).
local function aWeight(f: number): number
	local f2 = f * f
	local function ra(x2: number): number
		return (12194 ^ 2 * x2 * x2) / ((x2 + 20.6 ^ 2) * math.sqrt((x2 + 107.7 ^ 2) * (x2 + 737.9 ^ 2)) * (x2 + 12194 ^ 2))
	end
	return ra(f2) / ra(1000 * 1000)
end
local WEIGHTS: { number } = {}

local function wire(a: Instance, b: Instance, parent: Instance)
	local w = Instance.new("Wire")
	w.SourceInstance = a
	w.TargetInstance = b
	w.Parent = parent
end

-- Renvoie (RMS pondéré A moyen sur les images audibles, pic, durée du fichier) ou nil si le son ne se charge pas.
local function measure(tmp: Folder, soundId: string, seconds: number): (number?, number, number)
	local f = Instance.new("Folder")
	f.Parent = tmp
	local pl = Instance.new("AudioPlayer")
	pl.Asset = soundId
	pl.Parent = f
	local an = Instance.new("AudioAnalyzer")
	an.SpectrumEnabled = true
	an.Parent = f
	local fa = Instance.new("AudioFader")
	fa.Volume = 0
	fa.Parent = f
	local out = Instance.new("AudioDeviceOutput")
	out.Parent = f
	wire(pl, an, f)
	wire(pl, fa, f)
	wire(fa, out, f)
	local t0 = os.clock()
	while not pl.IsReady and os.clock() - t0 < 6 do
		task.wait()
	end
	if not pl.IsReady or pl.TimeLength <= 0 then
		f:Destroy()
		return nil, 0, 0
	end
	local len = pl.TimeLength
	pl:Play()
	local sum, n, peak = 0, 0, 0
	local s0 = os.clock()
	while os.clock() - s0 < math.min(len, seconds) + 0.05 do
		local r = an.RmsLevel
		peak = math.max(peak, an.PeakLevel)
		if r > 0.003 then
			local sp = an:GetSpectrum()
			local e, ew = 0, 0
			for i, v in sp do
				if WEIGHTS[i] == nil then
					WEIGHTS[i] = aWeight((i - 0.5) * 24000 / #sp)
				end
				e += v * v
				ew += (v * WEIGHTS[i]) ^ 2
			end
			local factor = if e > 0 then math.sqrt(ew / e) else 0
			sum += r * factor
			n += 1
		end
		task.wait()
	end
	pl:Stop()
	f:Destroy()
	if n == 0 then
		return 0, peak, len
	end
	return sum / n, peak, len
end

local function toDb(x: number): number
	return if x > 1e-6 then 20 * math.log10(x) else -120
end

local function median(t: { number }): number
	table.sort(t)
	local n = #t
	if n == 0 then
		return 0
	end
	return if n % 2 == 1 then t[(n + 1) // 2] else (t[n // 2] + t[n // 2 + 1]) / 2
end

----------------------------------------------------------------------------------------------------------------------
if RESTORE then
	local back = 0
	for _, s in collect() do
		local old = s:GetAttribute(ATTR)
		if type(old) == "number" then
			s.Volume = old
			back += 1
		end
	end
	local msg = "[SON-007] RESTORE : " .. back .. " Volume remis (l'attribut " .. ATTR .. " reste, retirable à la main)."
	print(msg)
	return msg
end

local sounds = collect()
local tmp = Instance.new("Folder")
tmp.Name = "_MESURE_TMP"
tmp.Parent = workspace

local results: { [Sound]: { rms: number?, peak: number, len: number } } = {}
local pending, active, idx = #sounds, 0, 0
local function launch(s: Sound)
	active += 1
	task.spawn(function()
		local seconds = if familleOf(s) == "musique" or familleOf(s) == "boucle" or familleOf(s) == "ambiance" then LISTEN_MUSIC else LISTEN_EFFECT
		local ok, rms, peak, len = pcall(measure, tmp, s.SoundId, seconds)
		results[s] = if ok then { rms = rms, peak = peak, len = len } else { rms = nil, peak = 0, len = 0 }
		active -= 1
		pending -= 1
	end)
end
while idx < #sounds or pending > 0 do
	while active < PARALLEL and idx < #sounds do
		idx += 1
		launch(sounds[idx])
	end
	task.wait(0.1)
end
tmp:Destroy()

-- Niveau ressenti par son, médiane par famille.
type Row = { s: Sound, fam: string, rmsDb: number?, ressenti: number?, peakDb: number, len: number }
local rows: { Row } = {}
local byFam: { [string]: { number } } = {}
for _, s in sounds do
	local r = results[s]
	local fam = familleOf(s)
	local rmsDb: number? = nil
	local ressenti: number? = nil
	if r and r.rms and r.rms > 0 then
		rmsDb = toDb(r.rms)
		ressenti = toDb(r.rms * s.Volume)
		byFam[fam] = byFam[fam] or {}
		if proteged(s) == nil then
			table.insert(byFam[fam], ressenti :: number)
		end
	end
	table.insert(rows, { s = s, fam = fam, rmsDb = rmsDb, ressenti = ressenti, peakDb = toDb(if r then r.peak else 0), len = if r then r.len else 0 })
end
local medians: { [string]: number } = {}
for fam, list in byFam do
	medians[fam] = median(list)
end

local function targetOf(fam: string): number?
	if MODE == "absolu" then
		return TARGET_DB[fam]
	end
	return medians[fam]
end

table.sort(rows, function(a: Row, b: Row)
	if a.fam ~= b.fam then
		return a.fam < b.fam
	end
	return (a.ressenti or -999) > (b.ressenti or -999)
end)

local out: { string } = {}
local changes: { [Sound]: number } = {}
table.insert(out, "famille | son | Volume | fichier dB | ressenti dB | cible dB | écart dB | Volume proposé | note")
for _, row in rows do
	local s = row.s
	local tgt = targetOf(row.fam)
	local note = ""
	local newVol: number? = nil
	local gap: number? = nil
	if row.ressenti == nil then
		note = "non mesuré (ne se charge pas ou silencieux)"
	elseif tgt then
		gap = row.ressenti - tgt
		local prot = proteged(s)
		if prot then
			note = "PROTÉGÉ : " .. prot
		elseif math.abs(gap :: number) > TOLERANCE_DB then
			local move = -math.clamp(gap :: number, -MAX_STEP_DB, MAX_STEP_DB)
			local v = s.Volume * 10 ^ (move / 20)
			v = math.clamp(math.floor(v / 0.05 + 0.5) * 0.05, 0.05, 2)
			if math.abs(v - s.Volume) >= 0.049 then
				newVol = v
				changes[s] = v
				note = if math.abs(gap :: number) > MAX_STEP_DB then "écart plus grand que " .. MAX_STEP_DB .. " dB : une 2e passe sera utile" else "corrigé"
			end
		end
	end
	table.insert(out, string.format("%s | %s | %.2f | %s | %s | %s | %s | %s | %s",
		row.fam, s:GetFullName():gsub("^ReplicatedStorage%.Assets%.", ""), s.Volume,
		if row.rmsDb then string.format("%.1f", row.rmsDb) else "-",
		if row.ressenti then string.format("%.1f", row.ressenti) else "-",
		if tgt then string.format("%.1f", tgt) else "-",
		if gap then string.format("%+.1f", gap) else "-",
		if newVol then string.format("%.2f", newVol) else "=", note))
end
table.insert(out, "")
table.insert(out, "Médiane par famille (dB ressentis), hors protégés :")
local order = { "petit", "moyen", "grand", "tres_grand", "boucle", "musique", "ambiance" }
for _, fam in order do
	if medians[fam] then
		table.insert(out, string.format("  %s : %.1f dB (%d sons)", fam, medians[fam], #byFam[fam]))
	end
end
local nChanges = 0
for _ in changes do
	nChanges += 1
end
table.insert(out, string.format("Corrections proposées : %d sons sur %d (MODE %s, tolérance %d dB, pas max %d dB).", nChanges, #sounds, MODE, TOLERANCE_DB, MAX_STEP_DB))

if APPLY and nChanges > 0 then
	local backups = ServerStorage:FindFirstChild("MapBackups")
	if not backups then
		backups = Instance.new("Folder")
		backups.Name = "MapBackups"
		backups.Parent = ServerStorage
	end
	local before: { [string]: number } = {}
	for s in changes do
		before[s:GetFullName()] = s.Volume
	end
	local sv = Instance.new("StringValue")
	sv.Name = "SON007_volumes_avant_" .. os.date("%Y-%m-%d_%H%M%S")
	sv.Value = HttpService:JSONEncode(before)
	sv.Parent = backups
	for s, v in changes do
		if s:GetAttribute(ATTR) == nil then
			s:SetAttribute(ATTR, s.Volume)
		end
		s.Volume = v
	end
	table.insert(out, "ÉCRIT : " .. nChanges .. " Volume ; sauvegarde " .. sv.Name .. " dans ServerStorage/MapBackups. Penser à save_place.")
else
	table.insert(out, if APPLY then "Rien à écrire." else "ESSAI À BLANC (APPLY = false) : rien n'a été écrit.")
end

local text = table.concat(out, "\n")
print(text)
return text

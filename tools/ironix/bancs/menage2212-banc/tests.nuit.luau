--!nocheck
-- Banc menage2212, partie « nuit » : après le harnais a30 (copie a66) et la tête du banc a103 (vrai StoreHeistService, 12 magasins de
-- 10 rayons). Écrit une TRACE (magasin rempli à quelle image, raretés posées, annonce tenue, lignes de sortie, envois aux clients)
-- que run.sh compare d'une variante à l'autre ; vérifie ici ce qui se calcule à la main.
function ORDRE(stores)
	local list = {}
	for _, magasin in stores do -- (pas « store » : run.sh remplace cette boucle-là)
		table.insert(list, magasin)
	end
	table.sort(list, function(a, b)
		return a.Model.Name < b.Model.Name
	end)
	return ipairs(list)
end
local extra = {}
for i = 1, 10 do
	local zone = 1 + (i + 1) // 2 -- zones 2 à 6, deux magasins chacune (les deux du harnais sont en zone 1)
	table.insert(extra, buildStore(string.format("STORE_Z%d_Nuit%02d", zone, i), zone, 130 + 60 * ((i - 1) // 2), if i % 2 == 0 then -1 else 1))
end
startAll(true)
flush()
local all = { STORE_A, STORE_B }
for _, s in extra do
	table.insert(all, s)
end
local FRAME60 = 1 / 60
local isSpread = Heist.A595.RefillSpread == true
print(`INTERRUPTEUR {VARIANTE} : RefillSpread = {tostring(Heist.A595.RefillSpread)}`)
if VARIANTE == "on" then
	check(isSpread, "interrupteur vraiment allumé dans cette variante")
else
	check(not isSpread, "interrupteur coupé ou retiré dans cette variante")
end

local TRACE = {}
local function out(section, text)
	table.insert(TRACE, `TRACE {section} | {text}`)
end
local function firstBoxes()
	local list = {}
	for k, s in all do
		list[k] = boxAt(s, 1)
	end
	return list
end
local function rarities(store)
	local list = {}
	for n = 1, 10 do
		local box = boxAt(store, n)
		table.insert(list, if box then tostring(box:GetAttribute("BoxRarity")) else "-")
	end
	return table.concat(list, ",")
end
local function show(value)
	if type(value) == "table" then
		local keys = {}
		for k in value do
			table.insert(keys, tostring(k))
		end
		table.sort(keys)
		local parts = {}
		for _, k in keys do
			table.insert(parts, `{k}={show(value[k] or value[tonumber(k)])}`)
		end
		return `\{{table.concat(parts, ";")}\}`
	end
	return tostring(value)
end

-- Une nuit : tombée (attribut, puis RefillAll comme NightCycleService), `dawnAt` images plus tard l'aube, puis 5 s. Rend les images
-- de remplissage dans l'ordre et le nombre d'annonces d'aube.
local function night(section, window, dawnAt)
	local old = firstBoxes()
	local l0, r0, t0 = #LOG, #REMOTE_LOG, now()
	Workspace:SetAttribute("NightPhase", "Night")
	Heist.RefillAll(true, window)
	local frames, done, held = {}, {}, nil
	for frame = 0, math.max(dawnAt, 200) + 300 do
		if frame > 0 then
			advance(FRAME60, FRAME60)
		end
		if frame == dawnAt then
			Workspace:SetAttribute("NightPhase", "Day")
		end
		for k, s in all do
			local box = boxAt(s, 1)
			if not done[k] and box ~= nil and box ~= old[k] and boxCount(s) == 10 then
				done[k] = true
				table.insert(frames, frame)
				out(section, `image {frame} : magasin {k} = {rarities(s)}`)
			end
		end
		local h = Heist._NightFlushHeld ~= nil
		if h ~= held then
			held = h
			out(section, `image {frame} : annonce tenue = {h}`)
		end
	end
	local dawns = 0
	for i = l0 + 1, #LOG do
		local line = LOG[i]
		out(section, string.format("sortie %.3f %s %s", line.t - t0, line.kind, line.text))
		if string.find(line.text, "annonce du lever du jour", 1, true) then
			dawns += 1
		end
	end
	for i = r0 + 1, #REMOTE_LOG do
		local e = REMOTE_LOG[i]
		local args = {}
		for a = 1, e.args.n or #e.args do
			table.insert(args, show(e.args[a]))
		end
		out(section, string.format("envoi %.3f %s %s", e.t - t0, e.name, table.concat(args, " ")))
	end
	return frames, dawns
end

local WINDOW = sharedModule("Config/Night").FreezeFixWindow
check(WINDOW == 2.4, `Config/Night.FreezeFixWindow = {WINDOW} (attendu 2.4)`)
local function near(frames, expected)
	if #frames ~= #expected then
		return false
	end
	for i, f in frames do
		if math.abs(f - expected[i]) > 1 then
			return false
		end
	end
	return true
end
-- NightFreezeFix allumé (le jeu d'aujourd'hui) : 2,4 s pour 12 magasins = un toutes les 12 images, le premier à la 6e.
local ATTENDU = { 6, 18, 30, 42, 54, 66, 78, 90, 102, 114, 126, 138 }
local dawns = 0
for n = 1, 6 do
	local frames, d = night(`fenetre nuit {n}`, WINDOW, 7200) -- 2 min, la nuit du jeu
	dawns += d
	if VARIANTE ~= "mut" then
		check(near(frames, ATTENDU), `nuit {n} : magasins remplis aux images {table.concat(frames, " ")} (attendu {table.concat(ATTENDU, " ")}, à 1 près)`)
	end
end
check(dawns >= 1, `au moins une annonce de l'aube sur 6 nuits : {dawns}`)
night("fenetre aube forcee", WINDOW, 60) -- aube forcée 1 s après : rayons à moitié remplis
-- NightFreezeFix coupé (soupape à chaud) : `window` nil. Informatif pour « on » ; « off » et « retire » doivent être égaux.
local framesNil = night("sans fenetre", nil, 7200)
if VARIANTE == "on" then
	check(framesNil[12] >= 44 and framesNil[12] <= 47, `NightFreezeFix coupé, interrupteur allumé : étalé sur 0,75 s (45 images) : {framesNil[12]}`)
elseif VARIANTE ~= "mut" then
	check(near(framesNil, { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 }), `NightFreezeFix coupé : un magasin par image : {table.concat(framesNil, " ")}`)
end
check(logCount("tick :", "WARN", "server") == 0, "aucune erreur du tick")
for _, line in TRACE do
	print(line)
end
summary(`scénario nuit {VARIANTE}`)

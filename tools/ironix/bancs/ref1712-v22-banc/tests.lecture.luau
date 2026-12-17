--!nocheck
-- Banc ref1712-v22, partie « lecture » (lot REF-1712, D4 (a) et (c)) : lecture du code de la copie du DEV de référence
-- (SOURCES posé par run.sh : tous les .luau de src). Question : UnboxCamera = false (repli de la clé Configs de la PROD) et
-- les anciennes ouvertures E2 coupées (RevealOnCrate, UnboxChestV5, UnboxCinemaV2) retirent-ils quelque chose dont la v22b
-- a besoin ? Les lignes de code sont lues sans leurs commentaires « -- … ». Attentes en littéraux.
--   R  lecteurs de chaque interrupteur (hors Config/Features, Config/LiveFeatures, liste du panneau Config/Admin) ;
--   V  modules de la chaîne v22b (film, adaptateur, ouvertures sans magasin, crochetage serveur et client, modèle de zone) :
--      aucun ne lit ces interrupteurs ni n'appelle la mise en scène L-768, l'ouverture v5, la montée sur le colis ;
--   B  RevealController.begin : beginV22 passe avant tout le reste et rend la main quand le film part ; la mise en scène
--      (scene.cinema) n'est posée qu'après ce retour ; cinemaStep ne fait rien sans elle ;
--   U  Reveal/Unbox.place (où le film pose le colis) ne lit ni UnboxChestV5 ni son plancher.
local total, failed = 0, 0
local function check(cond, label)
	total += 1
	if cond then
		if VERBOSE then
			print("  ok   " .. label)
		end
	else
		failed += 1
		print("  ÉCHEC " .. label)
	end
end
local function code(text)
	local out = {}
	for line in string.gmatch(text .. "\n", "([^\n]*)\n") do
		local cut = string.find(line, "--", 1, true)
		table.insert(out, if cut then string.sub(line, 1, cut - 1) else line)
	end
	return table.concat(out, "\n")
end
local CODE = {}
for key, text in SOURCES do
	CODE[key] = code(text)
end
local function readers(name)
	local list = {}
	for key, text in CODE do
		if key ~= "shared/Config/Features.luau" and key ~= "shared/Config/LiveFeatures.luau" and key ~= "shared/Config/Admin.luau" then
			if string.find(text, "%f[%w]" .. name .. "%f[^%w]") or string.find(text, "%f[%w]" .. name .. "Dev%f[^%w]") then
				table.insert(list, key)
			end
		end
	end
	table.sort(list)
	return table.concat(list, ", ")
end

-- R ---------------------------------------------------------------------------------------------------------------------------
check(SOURCES["client/Controllers/RevealController.luau"] ~= nil and SOURCES["shared/UnboxPlan.luau"] ~= nil, "R sources du jeu lues")
local EXPECT = {
	UnboxCamera = "client/Controllers/Reveal/UnboxCinema.luau",
	UnboxCinemaV2 = "client/Controllers/Reveal/UnboxCinema.luau",
	UnboxChestV5 = "client/Controllers/Reveal/Chest.luau, client/Controllers/Reveal/Unbox.luau",
	RevealOnCrate = "shared/UnboxPlan.luau",
}
for _, name in { "UnboxCamera", "UnboxCinemaV2", "UnboxChestV5", "RevealOnCrate" } do
	local got = readers(name)
	check(got == EXPECT[name], `R {name} lu seulement par {EXPECT[name]} (lu par : {got})`)
end
-- UnboxPlan.revealOnCrate : appelée seulement par UnboxPlan.longest (plafonds), RevealController.begin (montée, après le film),
-- (ouverture d'aujourd'hui, après le film) ; les autres mentions sont des commentaires.
do
	local list = {}
	for key, text in CODE do
		if string.find(text, "revealOnCrate", 1, true) then
			table.insert(list, key)
		end
	end
	table.sort(list)
	check(table.concat(list, ", ") == "client/Controllers/RevealController.luau, shared/UnboxPlan.luau",
		`R UnboxPlan.revealOnCrate appelée par ({table.concat(list, ", ")})`)
end

-- V ---------------------------------------------------------------------------------------------------------------------------
local CHAIN = {
	"client/Controllers/ShelfOpen/CinemaV22.luau",
	"client/Controllers/ShelfOpen/CinemaV22Scene.luau",
	"client/Controllers/ShelfOpen/LuckTierStyle.luau",
	"client/Controllers/Reveal/Everywhere.luau",
	"client/Controllers/Reveal/HideShelves.luau",
	"client/Controllers/LockpickController.luau",
	"shared/BoxModel.luau",
	"shared/Lockpick.luau",
	"server/Services/Reveal/OpenPick.luau",
}
local FORBIDDEN = { "%f[%w]UnboxCamera%f[^%w]", "%f[%w]UnboxCinemaV2%f[^%w]", "%f[%w]UnboxChestV5%f[^%w]", "%f[%w]RevealOnCrate%f[^%w]", "%f[%w]revealOnCrate%f[^%w]", "%f[%w]UnboxCinema%f[^%w]", "%f[%w]RevealGrow%f[^%w]", "Reveal%.Chest", "\"Chest\"", "%f[%w]longest%(" }
for _, key in CHAIN do
	local text = CODE[key]
	check(text ~= nil, `V {key} présent`)
	if text then
		local hits = {}
		for _, word in FORBIDDEN do
			if string.find(text, word) then
				table.insert(hits, word)
			end
		end
		check(#hits == 0, `V {key} : ni UnboxCamera, ni mise en scène L-768, ni ouverture v5, ni montée sur le colis ({table.concat(hits, ", ")})`)
	end
end

-- B ---------------------------------------------------------------------------------------------------------------------------
local rc = CODE["client/Controllers/RevealController.luau"] or ""
local beginAt = string.find(rc, "\nlocal function begin(payload: Payload)\n", 1, true)
local beginEnd = beginAt and string.find(rc, "\nend\n", beginAt, true)
check(beginAt ~= nil and beginEnd ~= nil, "B RevealController.begin trouvée")
local v22Call = beginAt and string.find(rc, "\tbeginV22(scene, slotFrame or CFrame.new(at), aisleDir) \n\tif scene.v22 then\n\t\treturn\n\tend\n", beginAt, true)
check(v22Call ~= nil and v22Call < (beginEnd or 0), "B begin : beginV22 puis « if scene.v22 then return end »")
local after = (v22Call or math.huge)
for _, word in { "beginChest(scene", "RevealGrow.Begin", "UnboxCinema.Begin", "UnboxCinema.Enabled()", "revealOnCrate", "beginUnbox(scene" } do
	local at = beginAt and string.find(rc, word, beginAt, true)
	check(at ~= nil and at > after and at < (beginEnd or 0), `B begin : « {word} » seulement après le retour du film`)
end
do
	local n, last = 0, nil
	local from = 1
	while true do
		local at = string.find(rc, "scene.cinema = if ", from, true)
		if at == nil then
			break
		end
		n += 1
		last = at
		from = at + 1
	end
	check(n == 1 and last ~= nil and last > after and last < (beginEnd or 0), `B scene.cinema posée (« scene.cinema = if … ») une seule fois, dans begin après le retour du film ({n})`)
end
local v22At = string.find(rc, "\nlocal function beginV22(scene: Scene, slotFrame: CFrame, aisleDir: Vector3)\n", 1, true)
local v22End = v22At and string.find(rc, "\nend\n", v22At, true)
check(v22At ~= nil and v22End ~= nil, "B beginV22 trouvée")
if v22At and v22End then
	local body = string.sub(rc, v22At, v22End)
	local hits = {}
	for _, word in FORBIDDEN do
		if string.find(body, word) then
			table.insert(hits, word)
		end
	end
	check(#hits == 0, `B beginV22 ne consulte ni UnboxCamera ni les anciennes ouvertures ({table.concat(hits, ", ")})`)
	check(string.find(body, "pcall(CinemaV22Scene.Enabled)", 1, true) ~= nil, "B beginV22 : seul interrupteur du film, CinemaV22Scene.Enabled (UnboxCinemaV22)")
end
check(string.find(rc, "local function cinemaStep(scene: Scene, dt: number)\n\tlocal cinema = scene.cinema\n\tif cinema == nil then\n\t\treturn\n\tend\n", 1, true) ~= nil,
	"B cinemaStep : rien sans mise en scène (scene.cinema nil pendant le film v22b)")

-- U ---------------------------------------------------------------------------------------------------------------------------
local unbox = CODE["client/Controllers/Reveal/Unbox.luau"] or ""
local placeAt = string.find(unbox, "\nlocal function place(ctx: Context): (Vector3, Vector3)\n", 1, true)
local placeEnd = placeAt and string.find(unbox, "\nend\n", placeAt, true)
check(placeAt ~= nil and placeEnd ~= nil, "U Reveal/Unbox.place trouvée")
if placeAt and placeEnd then
	local body = string.sub(unbox, placeAt, placeEnd)
	check(string.find(body, "noFloor", 1, true) == nil and string.find(body, "UnboxChestV5", 1, true) == nil and string.find(body, "featureOn", 1, true) == nil,
		"U place (point du colis du film) : aucun interrupteur, ni plancher de l'ouverture v5")
end
check(string.find(unbox, "function Unbox.Place(ctx: Context): (Vector3, Vector3)\n\treturn place(ctx)\nend", 1, true) ~= nil, "U Unbox.Place = place, sans autre lecture")

-- N (D4 (d), tombée de la nuit) : le renvoi de nuit appelle StoreHeistService.CancelReveal (joué par la partie interruptions),
-- ou FinishReveal pour l'objet du tuto déjà tiré ; NightCycleService.teleportHomeAtNightfall lancée pour chaque joueur.
local night = CODE["server/Services/NightCycleService.luau"] or ""
local nAt = string.find(night, "\nlocal function teleportHomeAtNightfall(player: Player)\n", 1, true)
local nEnd = nAt and string.find(night, "\nend\n", nAt, true)
local nBody = if nAt and nEnd then string.sub(night, nAt, nEnd) else ""
check(string.find(nBody, "\t\t\t\tcancel(player, \"renvoi de nuit\")\n", 1, true) ~= nil and string.find(nBody, "\t\t\theist.FinishReveal(player, \"nuit, premier objet du tuto\")\n", 1, true) ~= nil,
	"N tombée de la nuit : CancelReveal (ou FinishReveal pour l'objet du tuto) avant le renvoi chez lui")
check(string.find(night, "task.spawn(teleportHomeAtNightfall, player)", 1, true) ~= nil, "N teleportHomeAtNightfall lancée pour les joueurs du couloir")

print(`banc ref1712-v22 lecture : {total} vérification(s), {failed} échec(s)`)

--!nocheck
-- Banc ref1712-v22, partie « interruptions » (lot REF-1712, D4 (d) : « les interruptions ne provoquent aucune perte ou
-- duplication d'objet »). Vrais StoreHeistService, Reveal/OpenPick, CarryService, GuardService… sur le harnais gelé du banc
-- a453 (comme crochetage-banc et crochetarbre-banc, dont les aides sont reprises), sur la copie du DEV de référence vue
-- PROD (ref1712-commun/config.sh prod : LockpickOnOpen, LockpickSkill, UnboxV22Fixes, UnboxCinemaV22,
-- UnboxFullInventoryGuard, CarryNeverLost… allumés ; UnboxCamera et anciennes ouvertures coupées ; jeu hors DEV).
-- REF_SCENARIO est posé par run.sh ; « serie-* » : l'ouvreur a le crochetage (Skill_BoxLuck 1), l'interruption tombe pendant
-- la série ; « film-* » : sans crochetage (niveau 0), elle tombe pendant la cinématique (après RevealStarted, avant RevealDone).
--   serie-depart, film-depart   le joueur quitte le jeu ;
--   serie-mort, film-mort       il meurt ;
--   serie-nuit, film-nuit       tombée de la nuit (NightCycleService.teleportHomeAtNightfall → StoreHeistService.CancelReveal) ;
--   serie-capture, film-capture vigile lancé contre lui (GuardService.ChaseIntruder) et chrono du magasin fini : refusé ;
--   film-plein                  inventaire plein pendant la cinématique (faux DisplayService.HasInventoryRoom = false) ;
--   debut-plein                 inventaire plein à l'ouverture : refusée, colis intact ;
--   film-plafond                aucun RevealDone (film plus long, client figé) : fin au plafond du serveur, ≥ 38,7 s ;
--   film-reconnexion            départ puis retour du même compte (même UserId, nouvel objet Player) ;
--   film-double                 RevealDone envoyé deux fois, puis le plafond passe ;
--   nuit-remplissage            remplissage des rayons (RefillAll) pendant la cinématique : différé.
-- Bilan par scénario : un seul objet sorti du colis, porté OU posé sur le rayon (jamais les deux, jamais aucun), aucun doublon
-- (census du harnais : portés, au sol, établis), colis retiré une seule fois. Attentes en littéraux.
local MODE = REF_SCENARIO
local SERIE = string.sub(MODE, 1, 6) == "serie-"
local function patch(key, from, to)
	local a, b = string.find(SOURCES[key], from, 1, true)
	assert(a, `remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, a - 1) .. to .. string.sub(SOURCES[key], b + 1)
end
-- Faux DisplayService : seule la place dans l'inventaire (StoreHeistService.FullGuard, CarryService.NeverLost).
FULL = {}
SOURCES["banc/DisplayService"] = "return { HasInventoryRoom = function(p) return true end }"
local displayModule = moduleScript(SERVICES, "DisplayService", "banc/DisplayService")
local REVEAL_FOLDER = folder(SERVICES, "Reveal")
moduleScript(REVEAL_FOLDER, "OpenPick", "server/Services/Reveal/OpenPick.luau")
STORE_D = buildStore("STORE_Z4_Banc", 4, 140, 1)
startAll(true)
local Display = requireModule(displayModule, SERVER_SIDE)
Display.HasInventoryRoom = function(p)
	return FULL[p] ~= true
end
local OpenPick = requireModule(REVEAL_FOLDER:FindFirstChild("OpenPick"), SERVER_SIDE)
local Plan = sharedModule("UnboxPlan")
local FeaturesCfg = sharedModule("Config/Features")
local Guard = serverModule("GuardService")
local A = player("Alice", Vector3.new(60, 3, 10))
flush()
local data = serverModule("DataService").Get(A)
if data and data.Stats then
	data.Stats.Strength = 1e9
end
local LEVEL = if SERIE then 1 else 0
A:SetAttribute("Skill_BoxLuck", LEVEL)
if data then
	data.SkillTree = data.SkillTree or {}
	data.SkillTree.BoxLuck = LEVEL
end

local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function lastOf(list)
	return list[#list]
end
local function nextAt(p, angle)
	local s = OpenPick.GetSession(p)
	local a = angle % 360
	if s.Dir == -1 then
		a = (360 - a) % 360
	end
	local t = s.Origin + a / 360 * s.Turn
	local start = math.max(serverNow(), s.Origin + 1e-6)
	while t < start do
		t += s.Turn
	end
	return t, s
end
local function play(p, inZone)
	local s = OpenPick.GetSession(p)
	local t = nextAt(p, if inZone then s.Center else s.Center + 180)
	advance(t - serverNow())
	fireAs(p, "LockpickPress", s.Step, t)
	flush()
end
local function openAt(p, n, luck)
	standAt(p, STORE_D, n)
	local box = boxAt(STORE_D, n)
	assert(box, "pas de colis au rayon " .. n)
	HEIST_FORCED = { luckRoll(luck) }
	fireOpen(p, box:GetAttribute("SlotId"))
	table.clear(HEIST_FORCED)
	return box
end
-- Objets sortis de colis de ce magasin : portés (StoreId), au sol, posés sur ses rayons ; doublons du census.
local function tally()
	local c = census()
	return { carried = outCount(STORE_D, c.carried), ground = outCount(STORE_D, c.ground), shelf = itemCount(STORE_D), boxes = boxCount(STORE_D), dup = #c.duplicates, dups = table.concat(c.duplicates, " ; ") }
end
local function one(tag, want)
	local t = tally()
	local total = t.carried + t.ground + t.shelf
	check(total == 1 and t.dup == 0, `{tag} un seul objet sorti (porté {t.carried}, au sol {t.ground}, rayon {t.shelf}), aucun doublon ({t.dups})`)
	if want == "porte" then
		check(t.carried == 1 and t.shelf == 0, `{tag} objet porté, rien sur le rayon`)
	elseif want == "rayon" then
		check(t.shelf == 1 and t.carried == 0, `{tag} objet posé sur le rayon, porté par personne`)
	end
	return t
end

check(Heist.Pick ~= nil and Heist.Pick.On() == true, "0 vue PROD de référence : crochetage de l'ouverture allumé (LockpickOnOpen)")
check(FeaturesCfg.LockpickSkill == true and FeaturesCfg.UnboxV22Fixes == true and FeaturesCfg.UnboxCinemaV22 == true and FeaturesCfg.UnboxCamera == false and FeaturesCfg.RevealOnCrate == false and FeaturesCfg.UnboxChestV5 == false,
	"0 vue PROD de référence : LockpickSkill, UnboxV22Fixes, UnboxCinemaV22 allumés ; UnboxCamera, RevealOnCrate, UnboxChestV5 coupés")
check(Heist.Pick.Allowed(A) == SERIE, `0 crochetage pour l'ouvreur : {SERIE} (Skill_BoxLuck {LEVEL})`)
reopen(A, STORE_D)
local boxes0 = boxCount(STORE_D)
local t0 = tally()
check(t0.carried + t0.ground + t0.shelf == 0 and boxes0 >= 2, `0 départ : {boxes0} colis, aucun objet sorti`)

-- Ouverture jusqu'à l'instant de l'interruption : pendant la série (1 réussite) ou pendant la cinématique (RevealStarted).
local function start()
	local box = openAt(A, 1, 1)
	if SERIE then
		check(OpenPick.GetSession(A) ~= nil and #revealsOf(A) == 0, "1 série de crochetage en cours, rien de tiré")
		play(A, true)
		check(OpenPick.GetSession(A) ~= nil and #revealsOf(A) == 0 and protected(A), "1 une réussite, série en cours, ouvreur protégé")
	else
		local ev = lastOf(revealsOf(A))
		check(ev ~= nil and ev.args[10] == "R1" and OpenPick.GetSession(A) == nil and protected(A), "1 cinématique R1 en cours (sans série), ouvreur protégé")
	end
	check(boxCount(STORE_D) == boxes0, "1 colis encore sur le rayon pendant l'ouverture")
	return box
end
local function finished(tag)
	check(#endedFor("R1") == 1, `{tag} la cinématique R1 finit une seule fois (RevealEnded)`)
	check(boxCount(STORE_D) == boxes0 - 1, `{tag} colis retiré une seule fois ({boxCount(STORE_D)} sur {boxes0})`)
	check(OpenPick.GetSession(A) == nil, `{tag} aucune série restante`)
end

------------------------------------------------------------------------------------------------------------------------
if MODE == "serie-depart" or MODE == "film-depart" then
	start()
	leave(A)
	advance(0.5)
	finished("2")
	local item = itemAt(STORE_D, 1)
	one("2", "rayon")
	local until_ = item and item:GetAttribute("ShelfReservedUntil")
	check(item ~= nil and (until_ == nil or until_ <= serverNow()), `2 parti : objet posé, libre pour tous (réservé jusqu'à {tostring(until_)}, maintenant {serverNow()})`)
	advance(60)
	one("3 une minute après", "rayon")
	summary("scénario " .. MODE)
	return
end

------------------------------------------------------------------------------------------------------------------------
if MODE == "serie-mort" or MODE == "film-mort" then
	start()
	humanoidOf(A).Health = 0
	advance(0.5)
	finished("2")
	local item = itemAt(STORE_D, 1)
	one("2", "rayon")
	check(item ~= nil and item:GetAttribute("ShelfReservedBy") == A.UserId and not protected(A), "2 mort : objet réservé à l'ouvreur, protection levée")
	-- Il réapparaît, revient et le prend : une seule fois.
	spawnCharacter(A, Vector3.new(60, 3, 10))
	advance(1)
	local took = takeItem(A, STORE_D, 1)
	check(took == true, "3 réapparu, il prend son objet réservé")
	one("3", "porte")
	local again = takeItem(A, STORE_D, 1)
	check(again == false, "3 rien à reprendre une 2e fois")
	one("4", "porte")
	summary("scénario " .. MODE)
	return
end

------------------------------------------------------------------------------------------------------------------------
if MODE == "serie-nuit" or MODE == "film-nuit" then
	start()
	-- Ce que fait NightCycleService.teleportHomeAtNightfall (hors tuto) : relu dans run.sh (partie lecture).
	local cancelled = Heist.CancelReveal(A, "renvoi de nuit")
	advance(0.5)
	check(cancelled == true, "2 CancelReveal : une ouverture était en cours")
	finished("2")
	one("2", "rayon")
	check(not Carry.IsCarrying(A) and not protected(A), "2 nuit : rien sur sa tête (renvoyé chez lui), protection levée")
	check(Heist.CancelReveal(A, "renvoi de nuit") == false, "3 2e CancelReveal : plus rien en cours")
	one("3", "rayon")
	summary("scénario " .. MODE)
	return
end

------------------------------------------------------------------------------------------------------------------------
if MODE == "serie-capture" or MODE == "film-capture" then
	start()
	check(Guard.ChaseIntruder(A, STORE_D) == false and guardFor(A) == nil, "2 vigile lancé contre l'ouvreur protégé : refusé, aucun vigile")
	-- Chrono du magasin fini pendant l'ouverture : ni fermeture, ni vigile pour lui.
	local endsAt = STORE_D:GetAttribute("HeistEndsAt")
	if type(endsAt) == "number" and endsAt > serverNow() then
		advance(math.min(endsAt - serverNow() + 0.5, 20))
	end
	check(guardFor(A) == nil and protected(A), "2 toujours protégé, aucun vigile")
	if SERIE then
		-- La série va à son terme sans appui.
		local OPEN = sharedModule("Config/Lockpick").OnOpen
		advance(OPEN.MaxTurns * OPEN.TurnSeconds[1] + OPEN.MaxLag + 0.5)
	end
	local ev = lastOf(revealsOf(A))
	check(ev ~= nil and ev.args[10] == "R1", "3 cinématique R1 lancée")
	revealDone(A, "R1")
	advance(0.3)
	finished("3")
	one("3", "porte")
	summary("scénario " .. MODE)
	return
end

------------------------------------------------------------------------------------------------------------------------
if MODE == "film-plein" then
	start()
	FULL[A] = true
	revealDone(A, "R1")
	advance(0.3)
	finished("2")
	one("2 inventaire plein pendant le film :", "porte")
	advance(30)
	one("3 trente secondes après (immobile, le vigile peut le rattraper : l'objet revole sur son rayon) :")
	summary("scénario " .. MODE)
	return
end

------------------------------------------------------------------------------------------------------------------------
if MODE == "debut-plein" then
	FULL[A] = true
	standAt(A, STORE_D, 1)
	local box = boxAt(STORE_D, 1)
	HEIST_FORCED = { luckRoll(1) }
	fireOpen(A, box:GetAttribute("SlotId"))
	table.clear(HEIST_FORCED)
	advance(0.5)
	local t = tally()
	check(#revealsOf(A) == 0 and OpenPick.GetSession(A) == nil and not protected(A), "1 inventaire plein : ouverture refusée (ni série, ni cinématique)")
	check(boxCount(STORE_D) == boxes0 and boxAt(STORE_D, 1) ~= nil and t.carried + t.ground + t.shelf == 0, "1 colis intact, aucun objet sorti")
	FULL[A] = nil
	advance(4)
	HEIST_FORCED = { luckRoll(1) }
	fireOpen(A, boxAt(STORE_D, 1):GetAttribute("SlotId"))
	table.clear(HEIST_FORCED)
	local ev = lastOf(revealsOf(A))
	check(ev ~= nil and ev.args[10] == "R1", "2 place libérée : l'ouverture part (R1)")
	revealDone(A, "R1")
	advance(0.3)
	finished("2")
	one("2", "porte")
	summary("scénario " .. MODE)
	return
end

------------------------------------------------------------------------------------------------------------------------
if MODE == "film-plafond" then
	start()
	local startedAt = serverNow()
	local endedAt = nil
	for _ = 1, 1200 do
		advance(0.1)
		if #endedFor("R1") > 0 then
			endedAt = serverNow()
			break
		end
	end
	local took = if endedAt then endedAt - startedAt else -1
	check(endedAt ~= nil and took >= 38.7 - 0.2 and took <= 60, `2 sans RevealDone : fin au plafond du serveur, après le film le plus long (38,7 s au moins), {string.format("%.1f", took)} s`)
	finished("2")
	one("2", "porte")
	revealDone(A, "R1")
	advance(0.3)
	check(#endedFor("R1") == 1, "3 RevealDone tardif : ignoré")
	one("3", "porte")
	summary("scénario " .. MODE)
	return
end

------------------------------------------------------------------------------------------------------------------------
if MODE == "film-reconnexion" then
	start()
	local userId = A.UserId
	leave(A)
	advance(2)
	finished("2")
	one("2 parti :", "rayon")
	-- Retour du même compte : nouvel objet Player, même UserId.
	local B = make("Player", { Name = "Alice", DisplayName = "Alice", UserId = userId }, Players)
	make("Backpack", { Name = "Backpack" }, B)
	make("PlayerGui", { Name = "PlayerGui" }, B)
	Players.PlayerAdded:Fire(B)
	local profile = newProfile()
	PROFILES[B] = profile
	serverModule("DataService")._load(B, profile)
	spawnCharacter(B, Vector3.new(60, 3, 10))
	B:SetAttribute("Skill_BoxLuck", 0)
	advance(1)
	revealDone(B, "R1")
	advance(0.3)
	check(#endedFor("R1") == 1 and not Carry.IsCarrying(B), "3 revenu : RevealDone de l'ancienne cinématique ignoré, rien donné")
	one("3", "rayon")
	reopen(B, STORE_D)
	local took = takeItem(B, STORE_D, 1)
	check(took == true, "4 revenu : il reprend l'objet posé sur le rayon")
	one("4", "porte")
	summary("scénario " .. MODE)
	return
end

------------------------------------------------------------------------------------------------------------------------
if MODE == "film-double" then
	start()
	revealDone(A, "R1")
	revealDone(A, "R1")
	advance(0.3)
	finished("2")
	one("2 deux RevealDone :", "porte")
	advance(45)
	check(#endedFor("R1") == 1, "3 le plafond passé : rien de plus")
	one("3 après le plafond (immobile, le vigile peut le rattraper : l'objet revole sur son rayon) :")
	summary("scénario " .. MODE)
	return
end

------------------------------------------------------------------------------------------------------------------------
if MODE == "nuit-remplissage" then
	start()
	local placed = Heist.RefillAll(false)
	advance(0.3)
	check(boxCount(STORE_D) == boxes0 and #endedFor("R1") == 0 and protected(A), `2 remplissage pendant la cinématique : magasin occupé, différé (colis gardé, cinématique en cours ; {placed} colis posés ailleurs)`)
	revealDone(A, "R1")
	advance(0.3)
	check(#endedFor("R1") == 1, "3 la cinématique finit normalement")
	one("3", "porte")
	summary("scénario " .. MODE)
	return
end

error("scénario inconnu : " .. tostring(MODE))

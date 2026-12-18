--!nocheck
-- Banc crochetfilm (Cantin 17/12 tard : « le crochetage du colis empiète sur l'animation […] les deux se lancent en même
-- temps » ; L-953 suite QTE ; Features.UnboxV29Qte / UnboxV29QteDev) : vrais StoreHeistService et Reveal/OpenPick sur le harnais
-- gelé du banc a453 (aides reprises de crochetarbre-banc/tests.rayon.luau). FILM_SCENARIO est posé par run.sh.
-- Attentes écrites à la main (pas lues dans Config) : la roue montre son résultat 1,2 s puis s'efface en 0,2 s
-- (LockpickController : OnOpen.ResultHold, Skin.FadeTime) : le film (RevealStarted) ne part qu'après ces 1,4 s.
local MODE = FILM_SCENARIO
local HOLD = 1.4
local function patch(key, from, to)
	local a, b = string.find(SOURCES[key], from, 1, true)
	assert(a, `remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, a - 1) .. to .. string.sub(SOURCES[key], b + 1)
end
patch("shared/Config/ProductIds.luau", 'local ENVIRONMENT: Environment = "Auto"', 'local ENVIRONMENT: Environment = "Dev"')
local REVEAL_FOLDER = folder(SERVICES, "Reveal")
moduleScript(REVEAL_FOLDER, "OpenPick", "server/Services/Reveal/OpenPick.luau")
STORE_D = buildStore("STORE_Z4_Banc", 4, 140, 1)
startAll(true)
local OpenPick = requireModule(REVEAL_FOLDER:FindFirstChild("OpenPick"), SERVER_SIDE)
local Plan = sharedModule("UnboxPlan")
local FeaturesCfg = sharedModule("Config/Features")
local A = player("Alice", Vector3.new(60, 3, 10))
flush()
local data = serverModule("DataService").Get(A)
if data and data.Stats then
	data.Stats.Strength = 1e9
end
A:SetAttribute("Skill_BoxLuck", 5)
if data then
	data.SkillTree = data.SkillTree or {}
	data.SkillTree.BoxLuck = 5
end

local function rounds(p)
	return remotes("LockpickRound", function(e)
		return e.to == p
	end)
end
local function lastOf(list)
	return list[#list]
end
local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function play(p, inZone)
	local s = OpenPick.GetSession(p)
	local a = (if inZone then s.Center else s.Center + 180) % 360
	if s.Dir == -1 then
		a = (360 - a) % 360
	end
	local t = s.Origin + a / 360 * s.Turn
	local start = math.max(serverNow(), s.Origin + 1e-6)
	while t < start do
		t += s.Turn
	end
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

local ON = MODE ~= "coupe"
check(Heist.Pick ~= nil and Heist.Pick.Module ~= nil and Heist.Pick.On() == true, "0 jeu DEV : crochetage de l'ouverture allumé")
check(type(Heist.Pick.FilmHold) == "function", "0b StoreHeistService.Pick.FilmHold existe")
local hold = if type(Heist.Pick.FilmHold) == "function" then Heist.Pick.FilmHold() else -1
if ON then
	check(FeaturesCfg.UnboxV29QteDev == true and near(hold, HOLD), `0c UnboxV29QteDev allumé : attente de {HOLD} s (lu {hold})`)
else
	check(FeaturesCfg.UnboxV29Qte == false and FeaturesCfg.UnboxV29QteDev == false and hold == 0, `0c copie coupée : aucune attente (lu {hold})`)
end
reopen(A, STORE_D)

local base = 1
openAt(A, 1, base)
check(#rounds(A) == 1 and #revealsOf(A) == 0, "1 série lancée, pas encore de tirage")
local HITS = if MODE == "rate" then 0 else 4
if MODE == "rate" then
	play(A, false)
else
	for _ = 1, 4 do
		play(A, true)
	end
end
local last = lastOf(rounds(A))
local KIND = if MODE == "rate" then "Fail" else "Picked"
check(last ~= nil and last.args[1] == KIND and OpenPick.GetSession(A) == nil, `2 série finie : « {KIND} » envoyé à la roue (lu {last and last.args[1]})`)
local endedAt = serverNow()

if not ON then
	-- Comme avant : le tirage et RevealStarted dans le même instant que le dernier message de la roue.
	check(#revealsOf(A) == 1 and serverNow() == endedAt, `C1 coupé : RevealStarted dans le même instant que « {KIND} » ({#revealsOf(A)})`)
	local plan = Plan.parse(lastOf(revealsOf(A)).args[11])
	-- Luck additive (validation finale de Cantin, 18/12 nuit ; LuckP3 allumé dans le jeu DEV de ce banc) : +1 par réussite, +4 à
	-- 4/4 (avant : +1,5 et +6 ; copie tests.luau.avant-additif).
	check(plan ~= nil and plan.Luck == base + 4, `C2 coupé : tirage à ×5 (lu ×{plan and plan.Luck})`)
	summary(`scénario {MODE}`)
	return
end

-- Le symptôme de Cantin : le film ne part PAS dans l'instant de la fin de la série.
check(#revealsOf(A) == 0, `3 aucun RevealStarted dans l'instant de « {KIND} » : le film ne joue pas sous la roue (lu {#revealsOf(A)})`)
check(protected(A) == true, "3b ouvreur toujours protégé pendant le résultat de la roue")

if MODE == "parti" then
	advance(0.5)
	check(#revealsOf(A) == 0, "P1 0,5 s après : toujours pas de film")
	leave(A)
	advance(0.2)
	flush()
	local box = boxAt(STORE_D, 1)
	check(OpenPick.GetSession(A) == nil and (box == nil or not isOpening(box)), "P2 ouvreur parti pendant l'attente : plus d'ouverture en cours sur le colis, rien de figé")
	advance(HOLD + 1)
	check(true, "P3 la fin de l'attente après le départ ne casse rien (aucune erreur)")
	summary(`scénario {MODE}`)
	return
end

advance(HOLD - 0.15)
check(#revealsOf(A) == 0, `4 à {HOLD - 0.15} s (roue encore à l'écran) : toujours aucun RevealStarted (lu {#revealsOf(A)})`)
advance(0.3)
flush()
local started = revealsOf(A)
check(#started == 1, `5 à {HOLD + 0.15} s (roue fermée) : un seul RevealStarted (lu {#started})`)
local plan = started[1] and Plan.parse(started[1].args[11])
-- Luck additive (18/12 nuit, LuckP3 allumé dans le jeu DEV de ce banc) : +1 par réussite (avant : +1,5 ; copie tests.luau.avant-additif).
check(plan ~= nil and plan.Luck == base + 1 * HITS, `6 tirage à la luck gagnée ×{base + 1 * HITS}, inchangée par l'attente (lu ×{plan and plan.Luck})`)
-- Rien en double : la fin tardive (filet de la série) ne relance rien.
local roundsAtDraw = #rounds(A)
advance(20)
check(#revealsOf(A) == 1, `7 20 s plus tard : toujours un seul RevealStarted (lu {#revealsOf(A)})`)
-- L-953 suite QTE : une seule série par ouverture (Clément : « une seule série avant le film, sans rejouer les réussites ») :
-- aucun message de roue après le tirage, et une seule série commencée (un seul « Step » de rang 1).
local firstSteps = 0
for _, e in rounds(A) do
	if e.args[1] == "Step" and e.args[2] == 1 then
		firstSteps += 1
	end
end
check(#rounds(A) == roundsAtDraw and firstSteps == 1, `8 une seule série : aucune roue après le tirage ({#rounds(A) - roundsAtDraw}), un seul départ de série (lu {firstSteps})`)
summary(`scénario {MODE}`)

--!nocheck
-- Banc crochetarbre, partie « rayon » (L-941, lot L) : vrais StoreHeistService et Reveal/OpenPick sur le harnais gelé du
-- banc a453 (comme crochetage-banc/tests.rayon.luau, dont les aides sont reprises ici). ARBRE_SCENARIO est posé par run.sh :
--   niveau0   jeu DEV (LockpickSkillDev allumé), ouvreur sans le crochetage (Skill_BoxLuck 0) : ouverture comme sans
--             crochetage (RevealStarted tout de suite, aucun RevealPick ni test) ; profil et attribut jamais écrits
--   niveau1   jeu DEV, Skill_BoxLuck 1 : série, demi-zones 23, 19,5, 16, 12,5 ; vitesses inchangées, gains de la luck additive du 18/12 (×1 → ×5)
--   niveau5   jeu DEV, Skill_BoxLuck 5 : série, 23° à chaque test
--   coupe     copie de src où LockpickSkillDev = false, jeu DEV, Skill_BoxLuck 0 : série pour tous, 23, 21, 19, 17 (avant)
--   tuto      jeu DEV, Skill_BoxLuck 3 : chance imposée par le tuto : pas de série (comme avant)
--   sanspick  copie de src où LockpickOnOpenDev = false (crochetage de l'ouverture coupé), jeu DEV, LockpickSkillDev allumé,
--             Skill_BoxLuck 5 : aucune série, et Box Luck s'applique comme avant (tirage à ×1,5 pour une chance tirée de ×1)
local MODE = ARBRE_SCENARIO
local function patch(key, from, to)
	local a, b = string.find(SOURCES[key], from, 1, true)
	assert(a, `remplacement introuvable dans {key} : {from}`)
	SOURCES[key] = string.sub(SOURCES[key], 1, a - 1) .. to .. string.sub(SOURCES[key], b + 1)
end
patch("shared/Config/ProductIds.luau", 'local ENVIRONMENT: Environment = "Auto"', 'local ENVIRONMENT: Environment = "Dev"')
local REVEAL_FOLDER = folder(SERVICES, "Reveal")
local PICK_MODULE = moduleScript(REVEAL_FOLDER, "OpenPick", "server/Services/Reveal/OpenPick.luau")
STORE_D = buildStore("STORE_Z4_Banc", 4, 140, 1)
startAll(true)
local OpenPick = requireModule(REVEAL_FOLDER:FindFirstChild("OpenPick"), SERVER_SIDE)
local Plan = sharedModule("UnboxPlan")
local FeaturesCfg = sharedModule("Config/Features")
local SkillTreeCfg = sharedModule("Config/SkillTree")
local A = player("Alice", Vector3.new(60, 3, 10))
flush()
local data = serverModule("DataService").Get(A)
if data and data.Stats then
	data.Stats.Strength = 1e9
end
local LEVEL = ({ niveau0 = 0, niveau1 = 1, niveau5 = 5, coupe = 0, tuto = 3, sanspick = 5 })[MODE]
assert(LEVEL ~= nil, "scénario inconnu : " .. tostring(MODE))
-- Niveau de la tuile Box Luck, comme le pose SkillTreeService (attribut Skill_BoxLuck du Player, profil SkillTree).
A:SetAttribute("Skill_BoxLuck", LEVEL)
if data then
	data.SkillTree = data.SkillTree or {}
	data.SkillTree.BoxLuck = LEVEL
end
local function snapshot(t)
	local keys = {}
	for k, v in t or {} do
		table.insert(keys, `{k}={v}`)
	end
	table.sort(keys)
	return table.concat(keys, ",")
end
local treeBefore = snapshot(data and data.SkillTree)

local function picks(p)
	return remotes("RevealPick", function(e)
		return e.args[1] == p
	end)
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

local SKILL_ON = MODE ~= "coupe"
local PICK = MODE ~= "sanspick"
check(Heist.Pick ~= nil and Heist.Pick.Module ~= nil and Heist.Pick.On() == PICK,
	`0 jeu DEV : crochetage de l'ouverture {if PICK then "allumé" else "coupé (copie LockpickOnOpenDev = false)"} (lu {Heist.Pick.On()})`)
check((SkillTreeCfg.LockpickSkill == true) == SKILL_ON and FeaturesCfg.LockpickSkill == SKILL_ON,
	`0b LockpickSkill (PROD) allumé dans le dépôt depuis l'alignement du 17/12 tard, coupé avec …Dev dans la copie ; LockpickSkillDev {if SKILL_ON then "allumé" else "coupé (copie)"}`)
check(A:GetAttribute("Skill_BoxLuck") == LEVEL, `0c ouvreur : Skill_BoxLuck {LEVEL}`)
reopen(A, STORE_D)

local function checkProfile(tag)
	check(A:GetAttribute("Skill_BoxLuck") == LEVEL and snapshot(data and data.SkillTree) == treeBefore,
		`{tag} profil non écrit : niveau {LEVEL} gardé dans l'attribut et dans SkillTree du profil ({snapshot(data and data.SkillTree)})`)
end

if MODE == "niveau0" or MODE == "tuto" or MODE == "sanspick" then
	if MODE == "tuto" then
		-- Accroche du tuto : chance imposée (comme le 2e colis du tuto, TutorialSecondBoxLuck).
		Heist.SetLuckOverride(function()
			return 3
		end)
	end
	openAt(A, 1, 1)
	local started = revealsOf(A)
	check(#started == 1 and #picks(A) == 0 and #rounds(A) == 0,
		`N1 {MODE} : RevealStarted tout de suite ({#started}), aucun RevealPick ({#picks(A)}), aucun test ({#rounds(A)})`)
	check(OpenPick.GetSession(A) == nil and #remotes("RevealPick") == 0 and #remotes("LockpickRound") == 0, "N2 aucune série, aucun remote du crochetage")
	if MODE == "niveau0" then
		check(Heist.Pick.Allowed(A) == false, "N3 Pick.Allowed(Alice) faux au niveau 0")
		local ev = started[1]
		local plan = ev and ev.args[11] and Plan.parse(ev.args[11])
		check(plan ~= nil and plan.Luck == 1, `N4 tirage à la chance de base ×1 (lu ×{plan and plan.Luck})`)
	elseif MODE == "sanspick" then
		-- Relecture du chef : LockpickSkill allumé mais crochetage coupé : le bonus de Box Luck (niveau 5 : ×1,5) reste.
		local ev = started[1]
		local plan = ev and ev.args[11] and Plan.parse(ev.args[11])
		-- ×2,25 : valeur relevée sur la base f40d9b7e (sans le lot L), même scénario, même copie (LockpickOnOpenDev = false),
		-- Box Luck 5 : la chance achetée ×1,5 décale la table du ×N tirée (R2) puis la multiplie (OpenLuck.V2) ; sans Box Luck : ×1.
		check(plan ~= nil and plan.Luck == 2.25, `N4 Box Luck niveau 5 appliqué comme avant : tirage à ×2,25, la valeur de la base (lu ×{plan and plan.Luck})`)
	end
	checkProfile("N5")
	summary(`scénario {MODE}`)
	return
end

-- Série : niveau1, niveau5, coupe.
local HALVES = ({
	niveau1 = { 23, 19.5, 16, 12.5 },
	niveau5 = { 23, 23, 23, 23 },
	coupe = { 23, 21, 19, 17 },
})[MODE]
local TURNS = { 2.43, 1.98, 1.6, 1.3 } -- Cantin 17/12 : accélération comme avant (16/12 : 2,43 / 2,4 / 2,37 / 2,33)
local base = 1
openAt(A, 1, base)
check(#picks(A) == 1 and #rounds(A) == 1 and #revealsOf(A) == 0, `S1 {MODE} : série lancée (un RevealPick, un test, pas encore de tirage)`)
check(Heist.Pick.Allowed(A) == true, `S2 Pick.Allowed(Alice) vrai (niveau {LEVEL}{if SKILL_ON then "" else ", interrupteur coupé"})`)
for k = 1, 4 do
	local rk = lastOf(rounds(A))
	check(rk.args[7] == HALVES[k] and near(rk.args[5], TURNS[k]), `S3 test {k} : demi-zone {HALVES[k]}° envoyée (lu {rk.args[7]}), un tour en {TURNS[k]} s (lu {rk.args[5]})`)
	play(A, true)
	local pk = lastOf(picks(A))
	-- Luck additive (validation finale de Cantin, 18/12 nuit ; LuckP3 allumé dans le jeu DEV de ce banc) : +1 par réussite, « +4M
	-- LUCK MAX! » à 4/4 (avant : +1,5 et +6M ; copie tests.rayon.luau.avant-additif).
	check(pk.args[6] == base + 1 * k and pk.args[7] == k, `S4 test {k} réussi : luck ×{base + 1 * k} (lu ×{pk.args[6]})`)
end
-- Jeu DEV : gain MONTRÉ à l'échelle de la zone 4 (L-912, ZoneLuckScale), la vraie luck est +4 (S6).
check(lastOf(rounds(A)).args[1] == "Picked" and lastOf(rounds(A)).args[9] == "+4M LUCK MAX!", `S5 4 réussites : Picked, « +4M LUCK MAX! » (lu « {lastOf(rounds(A)).args[9]} »)`)
-- 22/12 : le tirage attend 1,4 s que la roue ait montré son résultat (UnboxV29Qte, L-953, Cantin 17/12 tard) ; +1 par réussite
-- (luck additive, Cantin 18/12 : 4 réussites = base + 4, avant : +1,5 chacune, base + 6). Détail de l'attente : crochetfilm-banc.
advance(1.6)
local ev = lastOf(revealsOf(A))
local plan = ev and Plan.parse(ev.args[11])
check(ev ~= nil and plan ~= nil and plan.Luck == 5, `S6 tirage après la série à ×5 (base 1 + 4 réussites ; lu ×{plan and plan.Luck})`)
checkProfile("S7")
summary(`scénario {MODE}`)

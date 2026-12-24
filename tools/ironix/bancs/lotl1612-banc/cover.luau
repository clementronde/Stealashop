--!nocheck
---------------------------------------------------------------- lotl1612, passe « couverture » (Luau seul, sources en texte)
-- Attentes en littéraux : 44 replis branchés et 9 pas encore branchés (fichiers réservés à d'autres lots le 16/12), relevés
-- à la main le 16/12 dans src/ (rapport agents/protocole/replis-rapport.md).
-- 17/12 (mini-jeu du verrou, Cantin) : 45, le repli « LockTrap » de LockTrapController s'ajoute (copie d'avant : cover.luau.avant-verroupiege).
local CHECKS, FAILS = 0, 0
local function check(cond, label)
	CHECKS += 1
	if cond then
		if VERBOSE then
			print("  ok   " .. label)
		end
	else
		FAILS += 1
		print("  ÉCHEC " .. label)
	end
end

local MODULE = "shared/FallbackSignal.luau"
-- 17/12 tard (Cantin, annonces admin) : 46, le repli « AdminAnnounceClear » d'AdminController s'ajoute (copie : cover.luau.avant-annonceclear).
-- 23/12 (L-1030) : 47, le repli « EventTop » d'EventTopController (UI_EventTop absent : les pastilles d'avant ; copie : cover.luau.avant-eventtop).
local COVERED_COUNT = 47
local LATER_COUNT = 9
-- Fichiers client qui construisent un ScreenGui, un BillboardGui ou un SurfaceGui sans être un repli d'un asset de Clément
-- (création du code assumée, outil de test du DEV ou calque technique), relevés le 16/12. Un nouveau fichier qui en construit
-- un doit entrer dans FallbackSignal.Known (repli) ou ici (avec sa raison).
local CODE_ONLY = {
	["client/Controllers/ArmoredVanController.luau"] = "bulle « trop faible » du fourgon, aucun asset de Clément prévu",
	["client/Controllers/ChaseLogController.luau"] = "repères du parcours de test de la poursuite (DEV)",
	["client/Controllers/GuardNavCourseController.luau"] = "repères du parcours de test des vigiles (DEV)",
	["client/Controllers/GuardNoticeCourseController.luau"] = "repères du parcours de test des vigiles (DEV)",
	["client/Controllers/GuardSeenEdgeController.luau"] = "bord rouge « vu » construit par le code (SeenEdge_Code)",
	["client/Controllers/HotbarController.luau"] = "calque du glisser-déposer de la barre",
	["client/Controllers/PotionController.luau"] = "affichage V0 des potions, aucun asset de Clément prévu",
	["client/Controllers/UI/InventoryFullAlert.luau"] = "alerte « inventaire plein » du code (police d'UI_Toast empruntée)",
	["client/Controllers/GearController.luau"] = "panneau gris V0 des équipements (21/12, Features.Gear coupé), écran à demander à Clément",
	-- 22/12 (L-996, accord de Cantin : « Sans ton modèle, il garde le dessin de Roblox ») : repli voulu et annoncé, aspect de Roblox.
	["client/Controllers/PromptDynamicController.luau"] = "écran des invites, partagé avec celui de Roblox (L-996)",
	["client/Controllers/PromptDynamic/Look.luau"] = "invite E au dessin de Roblox tant que BB_Prompt n'est pas posé (L-996)",
	["client/Controllers/Reveal/Unbox.luau"] = "fichier réservé au lot ouverture du 16/12 (panneau de l'ouverture, non relu)",
	-- 24/12 (L-982) : traits de vitesse, voile blanc et vue de l'espace, aux mesures de la démo de Clément ; aucun écran à lui remplacé.
	["client/Controllers/Cutscene/Overlay.luau"] = "calque des scènes home run et police (L-982)",
}

section = function(name)
	print("--- " .. name)
end

section("module et liste")
local source = SOURCES[MODULE]
check(source ~= nil, "Shared/FallbackSignal présent")
local Module = nil
if source then
	local fn, err = loadstring(source, MODULE)
	check(fn ~= nil, `Shared/FallbackSignal se compile ({err})`)
	if fn then
		local ok, result = pcall(fn)
		check(ok and type(result) == "table" and type(result.Known) == "table", "Shared/FallbackSignal rend Known")
		Module = if ok then result else nil
	end
end
local known = if Module then Module.Known else {}
local covered, later, ids = {}, {}, {}
local duplicate = nil
for _, entry in known do
	if ids[entry.Id] then
		duplicate = entry.Id
	end
	ids[entry.Id] = entry
	table.insert(if entry.Later then later else covered, entry)
end
check(duplicate == nil, `Id uniques ({duplicate})`)
check(#covered == COVERED_COUNT, `{COVERED_COUNT} replis branchés ({#covered})`)
check(#later == LATER_COUNT, `{LATER_COUNT} replis pas encore branchés ({#later})`)

section("chaque repli branché se signale dans son fichier")
local function reportsId(text, id)
	if text == nil then
		return false
	end
	-- Premier argument de Report : "Id", if … then "Id" else "Id2", ou `Id:<nom>` (CosmeticFx).
	for call in string.gmatch(text, "%.Report%(%s*([^,]+),") do
		if string.find(call, `"{id}"`, 1, true) or string.find(call, "`" .. id .. ":", 1, true) then
			return true
		end
	end
	return false
end
for _, entry in covered do
	local text = SOURCES[entry.File]
	check(text ~= nil, `{entry.Id} : fichier {entry.File} présent`)
	check(reportsId(text, entry.Id), `{entry.Id} : Report("{entry.Id}") dans {entry.File}`)
end
for _, entry in later do
	check(SOURCES[entry.File] ~= nil, `{entry.Id} (pas encore branché) : fichier {entry.File} présent`)
	check(type(entry.Later) == "string" and #entry.Later > 0, `{entry.Id} : raison donnée`)
end

section("chaque Report du code a son Id dans la liste")
local unknown = {}
local seen, distinct = {}, 0
local function saw(id)
	if ids[id] and not seen[id] then
		seen[id] = true
		distinct += 1
	end
end
for key, text in SOURCES do
	if key ~= MODULE and string.find(text, "FallbackSignal", 1, true) then
		for first in string.gmatch(text, "%.Report%(%s*([^,]+),") do
			local inner = string.match(first, "^if .- then \"([%w_]+)\"") or string.match(first, "^\"([%w_]+)\"$") or string.match(first, "^`([%w_]+):")
			if string.find(text, "FallbackSignal", 1, true) and (string.match(first, "^[\"`]") or string.match(first, "^if ")) then
				if inner == nil or ids[inner] == nil then
					table.insert(unknown, `{key} : {first}`)
				else
					saw(inner)
					-- second Id d'un « if … then "A" else "B" »
					local other = string.match(first, " else \"([%w_]+)\"")
					if other and ids[other] == nil then
						table.insert(unknown, `{key} : {other}`)
					elseif other then
						saw(other)
					end
				end
			end
		end
	end
end
check(distinct == COVERED_COUNT, `{COVERED_COUNT} Id distincts signalés par le code ({distinct})`)
check(#unknown == 0, `aucun Id hors liste ({table.concat(unknown, " ; ")})`)

section("aucun repli connu n'échappe au signal")
local files = {}
for _, entry in known do
	files[entry.File] = true
end
local escaped = {}
for key, text in SOURCES do
	if string.sub(key, 1, 7) == "client/" then
		local builds = string.find(text, 'Instance.new("ScreenGui")', 1, true)
			or string.find(text, 'Instance.new("BillboardGui")', 1, true)
			or string.find(text, 'Instance.new("SurfaceGui")', 1, true)
		if builds and not files[key] and CODE_ONLY[key] == nil then
			table.insert(escaped, key)
		end
	end
end
table.sort(escaped)
check(#escaped == 0, `fichiers qui construisent une interface sans être dans la liste ni déclarés ({table.concat(escaped, ", ")})`)
for key in CODE_ONLY do
	check(SOURCES[key] ~= nil, `création du code déclarée : {key} présent`)
end

section("interrupteurs et ContractChecker")
local features = SOURCES["shared/Config/Features.luau"] or ""
-- Cantin 23/12 (« Oui, au DEV ») : cadeaux au DEV seul, sans version grise du code (l'attente d'avant : cover.luau.avant-cadeaux).
for _, name in { "RobuxGift", "RobuxGiftPasses", "RobuxGiftTiers", "RobuxGiftTiersDev" } do
	check(string.find(features, `\n\t{name} = false,`, 1, true) ~= nil, `Features.{name} = false`)
end
check(string.find(features, "\n\tFallbackSignal = false,", 1, true) ~= nil, "Features.FallbackSignal = false (PROD)")
check(string.find(features, "\n\tFallbackSignalDev = true,", 1, true) ~= nil, "Features.FallbackSignalDev = true (DEV)")
local checker = SOURCES["server/Services/ContractChecker.luau"] or ""
check(string.find(checker, "\n\tcheckFallbacks() -- F-048", 1, true) ~= nil, "ContractChecker : checkFallbacks() appelé dans run()")
check(string.find(checker, "signal.On()", 1, true) ~= nil, "ContractChecker : la ligne des replis suit l'interrupteur")

print(string.format("lotl1612 couverture : %d vérification(s), %d échec(s)", CHECKS, FAILS))

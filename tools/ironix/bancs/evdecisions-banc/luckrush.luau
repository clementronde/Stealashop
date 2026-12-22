-- Banc evdecisions, partie luckrush (décision n° 10 de Cantin, 13/12 ; Features.LuckRushEffect / LuckRushEffectDev) :
-- l'événement live LUCK ×3 (Config/LiveEvents, LuckRush) annonce « ×3 luck on every shelf box » mais, depuis la vague 62, ne
-- touche plus les colis des magasins PNJ (StoreHeistService.startReveal lit AdminAbuseShelfLuck tant que
-- Config/ShelfOpen.Reveal.EventLuck est coupé). Vrais modules : EventService (attributs du Workspace), Config/LiveEvents,
-- Config/ShelfOpen (interrupteur), Shared/OpenLuck (formule) et le TEXTE de startReveal et startOpening (StoreHeistService),
-- dont les expressions de la part Event sont extraites et évaluées telles quelles. Attentes en littéraux.
local checks, fails = 0, 0
local function check(label, ok, detail)
	checks += 1
	if not ok then
		fails += 1
		print("ÉCHEC " .. label .. (if detail ~= nil then " (" .. tostring(detail) .. ")" else ""))
	elseif VERBOSE then
		print("ok    " .. label)
	end
end

-- Faux arbre de modules ----------------------------------------------------------------------------------------------
local cache = {}
local Node = {}
Node.__index = function(self, k)
	return Node[k] or rawget(self, "_children")[k]
end
function Node:FindFirstChild(name)
	return self._children[name]
end
function Node:WaitForChild(name)
	return assert(self._children[name], "WaitForChild " .. name)
end
local function node(name, parent)
	local n = setmetatable({ Name = name, _children = {} }, Node)
	if parent then
		n.Parent = parent
		parent._children[name] = n
	end
	return n
end
local function drop(parent, name)
	local old = parent._children[name]
	if old then
		parent._children[name] = nil
		cache[old] = nil
	end
end
local GAME, SERVICES
local function req(m)
	if cache[m] ~= nil then
		return cache[m]
	end
	if m._value ~= nil then
		cache[m] = m._value
		return m._value
	end
	local fn = assert(loadstring(assert(SOURCES[m._key], m._key), m._key))
	setfenv(fn, setmetatable({ script = m, require = req, game = GAME, workspace = SERVICES.Workspace, print = function() end }, { __index = _G }))
	local v = fn()
	cache[m] = v
	return v
end

-- Faux Roblox (EventService)
local NOW = 1765400000 -- mercredi 10/12/2025 21:33 UTC : hors du rendez-vous du samedi (LiveEvents.Weekly)
local attrs = {}
local Workspace = {
	GetServerTimeNow = function()
		return NOW
	end,
	SetAttribute = function(_, k, v)
		attrs[k] = v
	end,
	GetAttribute = function(_, k)
		return attrs[k]
	end,
}
local ReplicatedStorage = node("ReplicatedStorage")
local Shared = node("Shared", ReplicatedStorage)
local Config = node("Config", Shared)
local Services = node("Services")
SERVICES = {
	Players = { GetPlayers = function()
		return {}
	end },
	ReplicatedStorage = ReplicatedStorage,
	Workspace = Workspace,
}
GAME = { GetService = function(_, n)
	return assert(SERVICES[n], n)
end }
local function mod(name, parent, key, value)
	local m = node(name, parent)
	m._key = key
	m._value = value
	return m
end
mod("DeepFreeze", Config, "shared/Config/DeepFreeze.luau")
mod("LiveEvents", Config, "shared/Config/LiveEvents.luau")
mod("ShelfOpen", Config, "shared/Config/ShelfOpen.luau")
mod("SkillTree", Config, nil, { ById = {}, AttributePrefix = "Skill_" })
mod("OpenLuck", Shared, "shared/OpenLuck.luau")
mod("DisplayService", Services, nil, { GetIncomeMultiplier = function()
	return 1
end })
mod("MonetizationService", Services, nil, { GetTemporaryIncomeMultiplier = function()
	return 1
end })
mod("TelemetryService", Services, nil, { LogEvent = function()
	return true
end })
mod("TrainingService", Services, nil, { GetGainMultiplier = function()
	return 1
end })
local eventScript = mod("EventService", Services, "server/Services/EventService.luau")

-- Interrupteurs : `features` = table de Config/Features (nil : module absent ; "file" : le vrai fichier du dépôt) ;
-- isDev = Config/ProductIds.IsDev (nil : module absent, PROD).
local function setup(features, isDev)
	table.clear(cache)
	drop(Config, "Features")
	drop(Config, "ProductIds")
	if features == "file" then
		mod("Features", Config, "shared/Config/Features.luau")
	elseif features ~= nil then
		mod("Features", Config, nil, features)
	end
	if isDev ~= nil then
		mod("ProductIds", Config, nil, { IsDev = isDev })
	end
	return req(Config.ShelfOpen)
end

-- Expressions de la part Event, extraites du texte de StoreHeistService ----------------------------------------------
local HEIST = SOURCES["server/Services/StoreHeistService.luau"]
local function body(name)
	local first = string.find(HEIST, "\nlocal function " .. name .. "(", 1, true)
	assert(first, "fonction introuvable dans StoreHeistService : " .. name)
	local last = string.find(HEIST, "\nend\n", first, true)
	return string.sub(HEIST, first, last)
end
local REVEAL, OPENING = body("startReveal"), body("startOpening")
local revealCombine = string.match(REVEAL, "\n%s*Event = (if config%.EventLuck then [^\n]+),\n")
local revealV2 = string.match(REVEAL, "drawLuckV2%(player, config%.TableLuck, (if config%.EventLuck then [^\n]+)%)\n")
local openingCombine = string.match(OPENING, "\n%s*Event = ([^\n]+),\n")
local openingV2 = string.match(OPENING, "drawLuckV2%(player, true, ([^\n]+)%)\n")
check("X1 startReveal : part Event de Combine et de drawLuckV2 trouvées (EventLuck décide)", revealCombine ~= nil and revealV2 ~= nil)
check("X2 startOpening (camion, fourgon) : part Event de Combine et de drawLuckV2 trouvées", openingCombine ~= nil and openingV2 ~= nil)
local function eval(expr, reveal)
	local fn = assert(loadstring("return " .. expr, "expression"))
	setfenv(fn, { config = reveal, Workspace = Workspace })
	return fn()
end
-- Part Event lue par les deux chemins de startReveal (doivent être égales), et par startOpening.
local function npcEvent(reveal)
	local a, b = eval(revealCombine or "nil", reveal), eval(revealV2 or "nil", reveal)
	return if a == b then a else "écart Combine/V2"
end
local function truckEvent(reveal)
	return eval(openingCombine or "nil", reveal), eval(openingV2 or "nil", reveal)
end
-- Vue des chances (décision n° 2, fusionnée le 13/12) : la part Event de ChanceDetails.PartsOf, extraite du texte et évaluée
-- (AdminAbuse.LuckAttribute = « AdminAbuseShelfLuck », vérifié par le banc chancesvraies).
local CHANCES = SOURCES["shared/ChanceDetails.luau"]
local partsBody = string.match(CHANCES, "\nfunction ChanceDetails%.PartsOf%(.-\nend\n") or ""
local viewExpr = string.match(partsBody, "\n%s*Event = ([^\n]+),")
-- Luck P3 (Cantin 18/12, 34f1fea9) : l'expression est rangée dans une variable locale, que la règle P3 remplace (V4 à V6) ; ici,
-- la règle d'avant.
if viewExpr == "event" then
	viewExpr = string.match(partsBody, "\n%s*local event: any = ([^\n]+)\n")
end
check("X3 ChanceDetails.PartsOf : part Event trouvée", viewExpr ~= nil)
local function viewEvent(reveal)
	local fn = assert(loadstring("return " .. (viewExpr or "nil"), "vue"))
	setfenv(fn, { reveal = reveal, workspace = Workspace, AdminAbuse = { LuckAttribute = "AdminAbuseShelfLuck" } })
	return fn()
end
-- La vue montre-t-elle le même bonus que le tirage d'un colis PNJ, coupé et allumé ?
local function viewMatches(ON, OFF)
	return viewEvent(ON) == npcEvent(ON) and viewEvent(OFF) == npcEvent(OFF)
end

---------------------------------------------------------------- B bannière et effet du format (Config/LiveEvents)
setup(nil)
local LiveEvents = req(Config.LiveEvents)
local format = LiveEvents.ById.LuckRush
check("B1 format LuckRush : « LUCK ×3 », « ×3 luck on every shelf box », ShelfLuck 3, 15 min", format ~= nil and format.DisplayName == "LUCK ×3" and format.Effect == "×3 luck on every shelf box" and format.Effects.ShelfLuck == 3 and format.Duration == 900)

---------------------------------------------------------------- I interrupteur lu par Config/ShelfOpen.Reveal.EventLuck
check("I1 LuckRushEffect = true : EventLuck allumé", setup({ LuckRushEffect = true }).Reveal.EventLuck == true)
check("I2 LuckRushEffect = false : EventLuck coupé (comme avant)", setup({ LuckRushEffect = false }).Reveal.EventLuck == false)
check("I3 LuckRushEffectDev dans le jeu DEV : allumé", setup({ LuckRushEffectDev = true }, true).Reveal.EventLuck == true)
check("I4 LuckRushEffectDev hors du jeu DEV : coupé", setup({ LuckRushEffectDev = true }, false).Reveal.EventLuck == false)
check("I5 sans Config/Features (banc à liste fixe) : coupé", setup(nil).Reveal.EventLuck == false)
check("I6 le fichier du dépôt en PROD : allumé (alignement du 17/12 tard ; avant : coupé, décision C2)", setup("file").Reveal.EventLuck == true)
check("I7 le fichier du dépôt dans le jeu DEV : allumé", setup("file", true).Reveal.EventLuck == true)

---------------------------------------------------------------- E attributs posés par le vrai EventService
setup(nil)
local Events = req(eventScript)
Events.Init()
local ok, message = Events.Launch("LuckRush", "banc")
check("E1 Launch LuckRush : lancé, bannière LiveEvent = LuckRush, LiveEventShelfLuck = 3", ok == true and attrs.LiveEvent == "LuckRush" and attrs.LiveEventShelfLuck == 3, message)
local ON = setup({ LuckRushEffect = true }).Reveal
local OFF = setup({ LuckRushEffect = false }).Reveal

---------------------------------------------------------------- R chance d'une ouverture de colis de magasin PNJ
-- A : LUCK ×3 seul.
check("R1 coupé, LUCK ×3 en cours : colis PNJ sans le ×3 (le défaut : part Event absente)", npcEvent(OFF) == nil, npcEvent(OFF))
check("R2 allumé, LUCK ×3 en cours : colis PNJ ×3", npcEvent(ON) == 3, npcEvent(ON))
local t1, t2 = truckEvent(OFF)
local u1, u2 = truckEvent(ON)
check("R3 camion et fourgon : ×3, coupé ou allumé (inchangés)", t1 == 3 and t2 == 3 and u1 == 3 and u2 == 3)
check("V1 LUCK ×3 : la vue des chances montre le bonus du tirage (allumé ×3, coupé aucun)", viewMatches(ON, OFF) and viewEvent(ON) == 3, viewEvent(ON))
-- B : admin abuse Luck ×2 en plus (AdminAbuseService : surcouche d'EventService + attribut AdminAbuseShelfLuck).
Events.SetOverlay({ ShelfLuck = 2 })
attrs.AdminAbuseShelfLuck = 2
check("R4 LUCK ×3 et admin abuse Luck ×2 : LiveEventShelfLuck = 6 (EventService multiplie)", attrs.LiveEventShelfLuck == 6, attrs.LiveEventShelfLuck)
check("R5 coupé, les deux : ×2 (le boost de l'admin abuse seul, comme avant)", npcEvent(OFF) == 2, npcEvent(OFF))
check("R6 allumé, les deux : ×6, le ×2 compté une seule fois (pas ×12)", npcEvent(ON) == 6, npcEvent(ON))
check("V2 LUCK ×3 et admin abuse ×2 : la vue montre le bonus du tirage (allumé ×6, coupé ×2)", viewMatches(ON, OFF) and viewEvent(ON) == 6 and viewEvent(OFF) == 2)
-- Règle d'aujourd'hui (Luck P3, Cantin 18/12 : les sources s'additionnent) : tirage et vue lisent OpenLuck.P3Event, chaque ×N à part.
local function p3Event(features)
	setup(features)
	local rush, admin = req(Shared.OpenLuck).P3Event()
	return tostring(rush) .. " / " .. tostring(admin)
end
check("V4 Luck P3, LUCK ×3 et admin abuse ×2 : 3 et 2, chacun à part (pas 6)", p3Event({ LuckRushEffect = true }) == "3 / 2", p3Event({ LuckRushEffect = true }))
check("V5 Luck P3, LuckRushEffect coupé : l'admin abuse seul", p3Event({ LuckRushEffect = false }) == "nil / 2", p3Event({ LuckRushEffect = false }))
check("V6 Luck P3 : la vue lit P3Event, le tirage P3Parts (qui lit P3Event)", string.find(partsBody, "event, admin = OpenLuck.P3Event()", 1, true) ~= nil
	and string.find(REVEAL, "OpenLuck.P3Parts(player", 1, true) ~= nil and string.find(SOURCES["shared/OpenLuck.luau"], "event, admin = OpenLuck.P3Event(always)", 1, true) ~= nil)
-- C : LUCK ×3 arrêté, admin abuse seul : rien ne change pour l'admin abuse.
Events.Stop("banc")
check("R7 LUCK ×3 arrêté : bannière retirée, LiveEventShelfLuck = 2 (admin abuse seul)", attrs.LiveEvent == nil and attrs.LiveEventShelfLuck == 2, attrs.LiveEventShelfLuck)
check("R8 admin abuse seul : ×2 coupé comme allumé", npcEvent(OFF) == 2 and npcEvent(ON) == 2)
check("V3 admin abuse seul : la vue montre ×2, coupé comme allumé", viewMatches(ON, OFF) and viewEvent(ON) == 2)
-- D : plus rien.
Events.SetOverlay(nil)
attrs.AdminAbuseShelfLuck = nil
check("R9 aucun événement : aucune part Event, coupé comme allumé", npcEvent(OFF) == nil and npcEvent(ON) == nil and attrs.LiveEventShelfLuck == nil)

---------------------------------------------------------------- C chance finale (vrai OpenLuck.Combine), Server Luck comprise
-- Additif (Features.LuckAdditive, PROD) : ×N tiré × Event × somme des bonus actifs ; produit sinon.
local function openLuck(additive)
	setup({ LuckModelV2 = true, LuckAdditive = additive })
	return req(Shared.OpenLuck)
end
local add, prod = openLuck(true), openLuck(false)
local function final(O, event, tableLuck, server, personal)
	return O.Combine({ Table = tableLuck, Event = event, Server = server, Skill = 1, Personal = personal })
end
check("C1 additif, ×1 tiré, Server Luck ×2, LUCK ×3 : ×6 allumé (coupé : ×2)", final(add, 3, 1, 2, 1) == 6 and final(add, nil, 1, 2, 1) == 2)
check("C2 additif, ×4 tiré, rien d'acheté, LUCK ×3 : ×12 (coupé : ×4)", final(add, 3, 4, 1, 1) == 12 and final(add, nil, 4, 1, 1) == 4)
check("C3 additif, Server ×2 + ×3 Luck (somme ×5), LUCK ×3 et admin abuse ×2 : ×30 (coupé : ×10)", final(add, 6, 1, 2, 3) == 30 and final(add, 2, 1, 2, 3) == 10)
check("C4 produit, Server ×2 et ×3 Luck, LUCK ×3 et admin abuse ×2 : ×36 (coupé : ×12)", final(prod, 6, 1, 2, 3) == 36 and final(prod, 2, 1, 2, 3) == 12)

print(`partie luckrush : {checks} vérification(s), {fails} échec(s)`)

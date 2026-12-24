--!nocheck
-- Banc mesures2412 (L-1048) : faux AnalyticsService qui note tout, commun aux parties à vrais services.
ENVOIS = {} -- { t, nom, id, a, b, c, valeur }
PANNE = false -- true : chaque envoi lève une erreur, comme un quota dépassé qui casserait
ESSAIS = 0
NEUFS = { Blocked = true, GaveUp = true, Lost = true, EscMenu = true, LeaveSpot = true, SessionTech = true, FirstSession = true }
local function note(nom, player, a, b, c, valeur)
	ESSAIS += 1
	if PANNE then
		error("AnalyticsService : quota dépassé (banc)")
	end
	table.insert(ENVOIS, { t = now(), nom = nom, id = player.UserId, a = a, b = b, c = c, valeur = valeur })
end
ANALYTICS = {
	LogCustomEvent = function(_, player, nom, valeur, champs)
		champs = champs or {}
		note(nom, player, champs.CustomField01, champs.CustomField02, champs.CustomField03, valeur)
	end,
	LogEconomyEvent = function(_, player, flow, _currency, montant, solde, _transaction, sku, _champs)
		note("Economy", player, tostring(if type(flow) == "table" then flow.Name else flow), tostring(sku), tostring(solde), montant)
	end,
	LogFunnelStepEvent = function(_, player, funnel, _session, step, nom)
		note("Funnel", player, funnel, tostring(step), nom, 1)
	end,
	LogOnboardingFunnelStepEvent = function(_, player, step, nom)
		note("Onboarding", player, tostring(step), nom, nil, 1)
	end,
}
PING = 0.09 -- s
-- Services de Roblox que ces faux n'ont pas tous : signaux branchés notés, à lancer à la main.
local function signal(liste)
	return { Connect = function(_, fn) table.insert(liste, fn) return { Disconnect = function() end } end }
end
MENU, ACHATS = {}, {}
GUISERVICE = { MenuOpened = signal(MENU), MenuClosed = signal({}) }
MARCHE = { PromptProductPurchaseFinished = signal(ACHATS), PromptGamePassPurchaseFinished = signal({}) }
LECTURES = 0 -- lectures de Stats.FrameTime
FRAMETIME = 1 / 60
STATS = setmetatable({}, { __index = function(_, cle)
	if cle == "FrameTime" then
		LECTURES += 1
		return FRAMETIME
	end
	return nil
end })

function texte(e)
	return if e == nil then "rien" else `{e.nom} ({tostring(e.a)}, {tostring(e.b)}, {tostring(e.c)}) = {tostring(e.valeur)}`
end
-- Envois d'un événement à partir du rang `depuis` (nil : tous).
function envois(nom, player, depuis)
	local out = {}
	for i = (depuis or 0) + 1, #ENVOIS do
		local e = ENVOIS[i]
		if e.nom == nom and (player == nil or e.id == player.UserId) then
			table.insert(out, e)
		end
	end
	return out
end
function liste(l)
	local out = {}
	for _, e in l do table.insert(out, texte(e)) end
	return table.concat(out, " ; ")
end
-- Attendu : exactement ces envois (texte), dans l'ordre. Rien n'est attendu sans le module (SANS) ou interrupteur coupé.
function attendu(nom, player, depuis, voulu, quoi)
	local lu = liste(envois(nom, player, depuis))
	local cible = if ALLUME then voulu else ""
	check(lu == cible, `{quoi} : « {cible} » (lu « {lu} »)`)
end
function brancheMesures()
	SOURCES["stub/TelemetryService"] = SOURCES["server/Services/TelemetryService.luau"]
	local vieux = SERVICES:FindFirstChild("TelemetryService")
	if vieux == nil then
		moduleScript(SERVICES, "TelemetryService", "server/Services/TelemetryService.luau")
	end
	local dossier = folder(SERVICES, "Telemetry")
	moduleScript(dossier, "Quit", "server/Services/Telemetry/Quit.luau")
	if SOURCES["server/Services/Telemetry/Friction.luau"] then
		moduleScript(dossier, "Friction", "server/Services/Telemetry/Friction.luau")
	end
end
-- Le faux Humanoid n'a pas de saut, que le poids porté change (CarryWeightPhysics).
function completeCorps()
	local avant = spawnCharacter
	function spawnCharacter(...)
		local character = avant(...)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		humanoid.JumpHeight, humanoid.JumpPower, humanoid.UseJumpPower = 7.2, 50, false
		return character
	end
end
-- Remote Friction, absent d'un arbre sans la mesure.
function client(player, kind, value)
	if ReplicatedStorage.Remotes:FindFirstChild("Friction") then
		fireAs(player, "Friction", kind, value)
		flush()
	end
end
-- Tous les envois, pour comparer deux arbres (run.sh) : [E] les mesures d'avant, [N] les neuves.
function depose()
	for _, e in ENVOIS do
		print(`{if NEUFS[e.nom] then "[N]" else "[E]"}{string.format("%.2f", e.t)}|{e.id}|{texte(e)}`)
	end
end
-- Arbre Shared (parties sans mise en place d'un autre banc).
function plante()
	local racine = folder(ReplicatedStorage, "Shared")
	local dossiers = { [""] = racine }
	local function dossier(chemin)
		if dossiers[chemin] == nil then
			local parent, nom = string.match(chemin, "^(.-)/?([^/]+)$")
			dossiers[chemin] = folder(dossier(parent), nom)
		end
		return dossiers[chemin]
	end
	for cle in SOURCES do
		local reste = string.match(cle, "^shared/(.+)%.luau$")
		if reste then
			local parent, nom = string.match(reste, "^(.-)/?([^/]+)$")
			moduleScript(dossier(parent), nom, cle)
		end
	end
	SHARED = racine
	return racine
end
function partage(chemin, cote)
	local actuel = SHARED
	for morceau in string.gmatch(chemin, "[^/]+") do actuel = actuel:FindFirstChild(morceau) end
	return requireModule(actuel, cote or "server")
end

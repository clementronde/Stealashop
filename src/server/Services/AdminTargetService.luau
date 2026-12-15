--!strict
-- AdminTargetService (L-797, Clément 12/12, pour tourner des vidéos) : boosts d'un admin pour UN joueur ciblé du serveur,
-- lancés par les commandes MegaLuck, MegaLock, MegaForce et GiveTitle d'AdminService (remote AdminCommand, cible =
-- joueur présent, déjà vérifiée). Règles, bornes et textes : Config/AdminTarget. Derrière Features.AdminTargetBoosts
-- (partout) / AdminTargetBoostsDev (jeu DEV, TEST, LAB : Config/ProductIds.IsDev), lus à chaque appel. Coupé : commandes
-- refusées, boosts en cours retirés au tour suivant, aucune accroche n'agit (tout comme avant).
--
-- Qui : un admin de Config/Admin.UserIds ; en Studio, tout le monde (Admin.StudioEveryone). Comme l'admin abuse : permis
-- en PROD (AdminService les laisse passer), chaque commande va au journal d'AdminService.
--
--   - Méga tirage : facteur gardé par joueur (attribut AdminMegaLuck), rendu UNE fois à StoreHeistService par l'accroche
--     StoreHeistService.AdminLuckBoost (TakeLuck) à sa prochaine ouverture au contenu tiré, puis effacé.
--   - Méga lock : fin gardée par joueur (attribut AdminMegaLockEndsAt) ; WindowService.AddHitGate refuse tout coup sur la
--     porte de SA boutique jusqu'à la fin, que le verrou du jeu (Features.ShopLock, SkillTree.LockOn) soit allumé ou non.
--     Attribut LockedUntil de la parcelle (SkillTree.Lock.UntilAttribute) posé à la fin du méga lock (grille et texte du
--     verrou chez les clients), remis s'il est effacé ou raccourci en route (fin du verrou normal), retiré à la fin.
--     L-823 (Features.ShopLockNoReentry / …Dev) : porte cassée refaite à la pose (WindowService.Rebuild).
--   - Méga force : fin gardée par joueur (attribut AdminMegaForceEndsAt) ; accroche WindowService.GetHitDamageMultiplier
--     (chaînée, celle d'avant gardée) : un coup sur la vitrine d'un magasin PNJ retire ses PV max × Margin (casse d'un
--     coup). Le genre de la cible est lu par un point d'accroche AddHitGate (appelé juste avant les dégâts, il laisse
--     toujours passer) ; porte de boutique et camion : rien ne change.
--   - Titre : PlayerTitleService.AdminGrant (session, jamais sauvegardé comme possédé) ; attribut AdminGivenTitle.
-- Joueur parti : tout est oublié (verrou de sa parcelle retiré).
--
-- API (serveur, bancs) :
--   AdminTargetService.IsOn() -> boolean
--   AdminTargetService.Command(admin, commandId, target, value?, text?) -> (ok, message)
--   AdminTargetService.TakeLuck(player) -> number          facteur du méga tirage (1 sans), effacé à la lecture
--   AdminTargetService.Step()                              fins à l'heure, interrupteur coupé, attribut des admins
--   AdminTargetService.GetState(player) -> { Luck, LockEndsAt, ForceEndsAt }

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Admin = require(Shared.Config.Admin)
local AdminAbuse = require(Shared.Config.AdminAbuse)
local AdminTarget = require(Shared.Config.AdminTarget)
local Features = require(Shared.Config.Features)

local IS_STUDIO = RunService:IsStudio()
local MESSAGES = AdminTarget.Messages
local LOCK_ATTRIBUTE = "LockedUntil" -- repli : Config/SkillTree.Lock.UntilAttribute, lu à la demande
local NOTICE_INTERVAL = 2 -- s : au plus un message au voleur par porte méga verrouillée

local AdminTargetService = {}
AdminTargetService.Priority = 110 -- après WindowService, StoreHeistService, PotionService (accroches chaînées)

type Lock = { EndsAt: number, Plot: Instance? }

local megaLuck: { [Player]: number } = {}
local megaLock: { [Player]: Lock } = {}
local megaForce: { [Player]: number } = {} -- fin, heure du serveur
local lastKind: { [Player]: { Kind: string, Model: Instance? } } = {} -- dernier coup vu par le point d'accroche
local noticeAt: { [Player]: number } = {}
local hooked = false
local loopStarted = false

local function log(message: string)
	print(`[AdminTargetService] {message}`)
end

local function now(): number
	return Workspace:GetServerTimeNow()
end

-- Module voisin (services) ou de Config, cherché à la demande ; absent (faux arbre de banc) : nil.
local cache: { [string]: any } = {}
local function sibling(name: string): any
	local found = cache[name]
	if found ~= nil then
		return if found == false then nil else found
	end
	local ok, result = pcall(function(): any
		local module = script.Parent:FindFirstChild(name)
		return if module ~= nil then (require :: any)(module) else nil
	end)
	cache[name] = if ok and type(result) == "table" then result else false
	return if ok and type(result) == "table" then result else nil
end

local function config(name: string): any
	local key = "Config/" .. name
	local found = cache[key]
	if found ~= nil then
		return if found == false then nil else found
	end
	local ok, result = pcall(function(): any
		local module = Shared.Config:FindFirstChild(name)
		return if module ~= nil then (require :: any)(module) else nil
	end)
	cache[key] = if ok and type(result) == "table" then result else false
	return if ok and type(result) == "table" then result else nil
end

local function isDev(): boolean
	local ids = config("ProductIds")
	return ids ~= nil and ids.IsDev == true
end

function AdminTargetService.IsOn(): boolean
	local features = Features :: any
	if features.AdminTargetBoosts == true then
		return true
	end
	return features.AdminTargetBoostsDev == true and isDev()
end

local function listed(userId: number): boolean
	if IS_STUDIO and Admin.StudioEveryone then
		return true
	end
	return table.find(Admin.UserIds, userId) ~= nil
end

local function finite(value: any): number?
	return if type(value) == "number" and value == value and value > -math.huge and value < math.huge then value else nil
end

local function lockAttribute(): string
	local skillTree = config("SkillTree")
	local lock = if skillTree then skillTree.Lock else nil
	return if type(lock) == "table" and type(lock.UntilAttribute) == "string" then lock.UntilAttribute else LOCK_ATTRIBUTE
end

-- Verrou du jeu allumé (Features.ShopLock) : son point d'accroche prévient le voleur, pas le nôtre.
local function gameLockOn(): boolean
	local skillTree = config("SkillTree")
	if skillTree == nil or type(skillTree.LockOn) ~= "function" then
		return false
	end
	local ok, on = pcall(skillTree.LockOn)
	return ok and on == true
end

local function notify(player: Player, message: string, kind: string)
	pcall(function()
		local Net = require(Shared.Net.Net) :: any
		Net.Server.Notify:Fire(player, message, kind)
	end)
end

-- Durée tapée (« 45s », « 10 », « 90m », « 2h ») en secondes, dans les bornes de `rule` ; vide : rule.DefaultSeconds.
local function seconds(text: string?, rule: { MinSeconds: number, MaxSeconds: number, DefaultSeconds: number }): number?
	local clean = if text then (string.gsub(text, "^%s*(.-)%s*$", "%1")) else ""
	if clean == "" then
		return rule.DefaultSeconds
	end
	local minutes = AdminAbuse.ParseMinutes(clean)
	local value = if minutes then minutes * 60 else nil
	if value == nil or value < rule.MinSeconds - 0.001 or value > rule.MaxSeconds + 0.001 then
		return nil
	end
	return math.floor(value + 0.5)
end

local function badDuration(rule: { MinSeconds: number, MaxSeconds: number }): string
	return string.format(MESSAGES.BadDuration, AdminAbuse.MinutesText(rule.MinSeconds / 60), AdminAbuse.MinutesText(rule.MaxSeconds / 60))
end

local function durationText(value: number): string
	return AdminAbuse.MinutesText(value / 60)
end

local function setAttribute(player: Player, name: string, value: any)
	if player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

------------------------------------------------------------------------------
-- Méga lock
------------------------------------------------------------------------------

local function plotOf(player: Player): Instance?
	local plots = sibling("PlotService")
	if plots == nil or type(plots.GetPlot) ~= "function" then
		return nil
	end
	local ok, plot = pcall(plots.GetPlot, player)
	return if ok and plot ~= nil then plot :: Instance else nil
end

-- Fin de verrou affichée sur la parcelle : au moins celle du méga lock (un verrou du jeu plus long reste).
local function showLock(lock: Lock)
	local plot = lock.Plot
	if plot == nil or plot.Parent == nil then
		return
	end
	local name = lockAttribute()
	local current = finite(plot:GetAttribute(name))
	if current == nil or current < lock.EndsAt then
		plot:SetAttribute(name, lock.EndsAt)
	end
end

local function endLock(player: Player, why: string)
	local lock = megaLock[player]
	if lock == nil then
		return
	end
	megaLock[player] = nil
	local plot = lock.Plot
	if plot ~= nil and plot.Parent ~= nil then
		local name = lockAttribute()
		if finite(plot:GetAttribute(name)) == lock.EndsAt then
			plot:SetAttribute(name, nil)
		end
	end
	setAttribute(player, AdminTarget.LockEndsAtAttribute, nil)
	log(`méga lock de {player.Name} fini ({why})`)
end

-- Point d'accroche de WindowService (avant les dégâts) : retient le genre de la cible (méga force) et refuse un coup sur
-- la porte d'une boutique sous méga lock.
local function hitGate(player: Player, _windowId: string, kind: string, model: Instance?): boolean
	lastKind[player] = { Kind = kind, Model = model }
	if kind ~= "Plot" or model == nil or not AdminTargetService.IsOn() then
		return true
	end
	local t = now()
	for owner, lock in megaLock do
		if lock.Plot == model and lock.EndsAt > t and owner ~= player then
			if not gameLockOn() then
				local clock = os.clock()
				if clock - (noticeAt[player] or -math.huge) >= NOTICE_INTERVAL then
					noticeAt[player] = clock
					notify(player, string.format(MESSAGES.LockedDoor, math.ceil(lock.EndsAt - t)), "Alert")
				end
			end
			return false
		end
	end
	return true
end

------------------------------------------------------------------------------
-- Méga force
------------------------------------------------------------------------------

local function forceOn(player: Player): boolean
	local endsAt = megaForce[player]
	return endsAt ~= nil and endsAt > now() and AdminTargetService.IsOn()
end

-- PV max de la vitrine du magasin `model` (attribut MaxHP posé par WindowService sur son objet Window) ; nil si illisible.
local function windowMaxHP(model: Instance?): number?
	if model == nil then
		return nil
	end
	local window = model:FindFirstChild("Window")
	local value = if window then finite(window:GetAttribute("MaxHP")) else nil
	return if value and value > 0 then value else nil
end

-- Multiplicateur des dégâts d'un coup de `player` : `base` (accroche d'avant), ou assez pour casser la vitrine PNJ d'un coup.
local function forceMultiplier(player: Player, base: number): number
	if not forceOn(player) then
		return base
	end
	local hit = lastKind[player]
	if hit == nil or hit.Kind ~= "NPC" then
		return base
	end
	local maxHP = windowMaxHP(hit.Model)
	local tools = sibling("ToolService")
	local damage = 0
	if tools ~= nil and type(tools.GetHitDamage) == "function" then
		local ok, value = pcall(tools.GetHitDamage, player)
		damage = if ok then finite(value) or 0 else 0
	end
	if maxHP == nil or damage <= 0 then
		return base
	end
	return math.max(base, maxHP * AdminTarget.MegaForce.Margin / damage)
end

------------------------------------------------------------------------------
-- Méga tirage
------------------------------------------------------------------------------

function AdminTargetService.TakeLuck(player: Player): number
	local factor = megaLuck[player]
	if factor == nil then
		return 1
	end
	megaLuck[player] = nil
	setAttribute(player, AdminTarget.LuckAttribute, nil)
	if not AdminTargetService.IsOn() then
		log(`méga tirage de {player.Name} effacé sans servir (interrupteur coupé)`)
		return 1
	end
	log(`{player.Name} ({player.UserId}) : méga tirage ×{factor} pris par cette ouverture`)
	return factor
end

------------------------------------------------------------------------------
-- Accroches
------------------------------------------------------------------------------

local function installHooks()
	if hooked then
		return
	end
	hooked = true
	local heist = sibling("StoreHeistService")
	if heist ~= nil then
		heist.AdminLuckBoost = AdminTargetService.TakeLuck
	else
		log("StoreHeistService absent : méga tirage sans effet")
	end
	local windows = sibling("WindowService")
	if windows ~= nil and windows.AddHitGate ~= nil then
		(windows.AddHitGate :: any)(hitGate)
		local before = windows.GetHitDamageMultiplier
		windows.GetHitDamageMultiplier = function(player: Player): number
			local base = 1
			if type(before) == "function" then
				local ok, value = pcall(before, player)
				base = if ok and type(value) == "number" then value else 1
			end
			return forceMultiplier(player, base)
		end
	else
		log("WindowService absent : méga lock et méga force sans effet")
	end
end

------------------------------------------------------------------------------
-- Commandes (AdminService a déjà vérifié l'admin et la cible présente)
------------------------------------------------------------------------------

local function isClear(text: string?): boolean
	return text == AdminTarget.ClearText
end

local function commandLuck(target: Player, value: number?, text: string?): (boolean, string)
	if isClear(text) then
		megaLuck[target] = nil
		setAttribute(target, AdminTarget.LuckAttribute, nil)
		return true, string.format(MESSAGES.LuckCleared, target.Name)
	end
	local rule = AdminTarget.MegaLuck
	local factor = finite(value)
	if factor ~= nil then
		factor = math.round(factor * 100) / 100
	end
	if factor == nil or factor <= rule.MinFactor or factor > rule.MaxFactor then
		return false, string.format(MESSAGES.BadFactor, tostring(rule.MinFactor), tostring(rule.MaxFactor))
	end
	megaLuck[target] = factor
	setAttribute(target, AdminTarget.LuckAttribute, factor)
	return true, string.format(MESSAGES.LuckSet, AdminAbuse.FactorText(factor), target.Name)
end

-- L-823 (Features.ShopLockNoReentry / …Dev) : sous le méga lock, une porte déjà cassée laissait entrer tout le monde sous
-- la grille (le serveur ne sort personne d'une boutique à la porte cassée). Elle est refaite (PV max) juste après la pose
-- du verrou, comme le verrou porte cassée (L-800 d) : PvPService ferme la fenêtre de vol et sort les non-propriétaires.
local function noReentryOn(): boolean
	local features = Features :: any
	return features.ShopLockNoReentry == true or (features.ShopLockNoReentryDev == true and isDev())
end

local function rebuildBrokenDoor(plot: Instance)
	local windows: any = sibling("WindowService")
	if not noReentryOn() or windows == nil then
		return
	end
	local ok, rebuilt = pcall(function(): boolean
		local id = (windows.GetWindowId :: any)(plot)
		return type(id) == "string" and (windows.IsBroken :: any)(id) == true and (windows.Rebuild :: any)(id) == true
	end)
	if ok and rebuilt then
		log(`méga lock sur {plot.Name} : porte cassée refaite`)
	elseif not ok then
		warn(`[AdminTargetService] porte du méga lock : {rebuilt}`)
	end
end

local function commandLock(target: Player, text: string?): (boolean, string)
	if isClear(text) then
		endLock(target, "retiré par un admin")
		return true, string.format(MESSAGES.LockCleared, target.Name)
	end
	local rule = AdminTarget.MegaLock
	local duration = seconds(text, rule)
	if duration == nil then
		return false, badDuration(rule)
	end
	local plot = plotOf(target)
	if plot == nil then
		return false, string.format(MESSAGES.LockNoShop, target.Name)
	end
	local old = megaLock[target]
	if old ~= nil and old.Plot ~= plot then
		endLock(target, "boutique changée")
	end
	local lock: Lock = { EndsAt = now() + duration, Plot = plot }
	megaLock[target] = lock
	-- Relancé plus court : la fin affichée suit le nouveau méga lock.
	plot:SetAttribute(lockAttribute(), lock.EndsAt)
	setAttribute(target, AdminTarget.LockEndsAtAttribute, lock.EndsAt)
	rebuildBrokenDoor(plot)
	return true, string.format(MESSAGES.LockSet, target.Name, durationText(duration))
end

local function commandForce(target: Player, text: string?): (boolean, string)
	if isClear(text) then
		megaForce[target] = nil
		setAttribute(target, AdminTarget.ForceEndsAtAttribute, nil)
		return true, string.format(MESSAGES.ForceCleared, target.Name)
	end
	local rule = AdminTarget.MegaForce
	local duration = seconds(text, rule)
	if duration == nil then
		return false, badDuration(rule)
	end
	local endsAt = now() + duration
	megaForce[target] = endsAt
	setAttribute(target, AdminTarget.ForceEndsAtAttribute, endsAt)
	return true, string.format(MESSAGES.ForceSet, target.Name, durationText(duration))
end

local function commandTitle(target: Player, text: string?): (boolean, string)
	local titles = sibling("PlayerTitleService")
	if titles == nil or type(titles.AdminGrant) ~= "function" then
		return false, MESSAGES.TitlesOff
	end
	local clear = isClear(text) or text == nil or text == ""
	local id: string? = if clear then nil else text
	local okCall, ok, why = pcall(titles.AdminGrant, target, id)
	if not okCall then
		warn(`[AdminTargetService] PlayerTitleService.AdminGrant : {ok}`)
		return false, "Server error."
	end
	if ok ~= true then
		if why == "Off" then
			return false, MESSAGES.TitlesOff
		elseif why == "NotReady" then
			return false, string.format(MESSAGES.TitleNotReady, target.Name)
		end
		return false, MESSAGES.TitleUnknown
	end
	setAttribute(target, AdminTarget.TitleAttribute, id)
	if id == nil then
		return true, string.format(MESSAGES.TitleCleared, target.Name)
	end
	if why == "Saved" and type((MESSAGES :: any).TitleSaved) == "string" then -- L-856 : GIVE TITLE pour toujours (AdminTitlesTab)
		return true, string.format((MESSAGES :: any).TitleSaved, id, target.Name)
	end
	return true, string.format(MESSAGES.TitleSet, id, target.Name)
end

function AdminTargetService.Command(admin: Player, commandId: string, target: Player, value: number?, text: string?): (boolean, string)
	if not AdminTargetService.IsOn() then
		return false, MESSAGES.Off
	end
	if not listed(admin.UserId) then
		return false, MESSAGES.NotListed
	end
	installHooks()
	local ok: boolean, message: string
	if commandId == "MegaLuck" then
		ok, message = commandLuck(target, value, text)
	elseif commandId == "MegaLock" then
		ok, message = commandLock(target, text)
	elseif commandId == "MegaForce" then
		ok, message = commandForce(target, text)
	elseif commandId == "GiveTitle" then
		ok, message = commandTitle(target, text)
	else
		return false, "Unknown command."
	end
	if ok then
		log(`{admin.Name} → {target.Name} : {message}`)
	end
	return ok, message
end

------------------------------------------------------------------------------
-- Tours et démarrage
------------------------------------------------------------------------------

function AdminTargetService.Step()
	local on = AdminTargetService.IsOn()
	local t = now()
	for player, lock in megaLock do
		if not on or t >= lock.EndsAt then
			endLock(player, if on then "temps écoulé" else "interrupteur coupé")
		else
			showLock(lock) -- remis si le verrou du jeu l'a effacé ou raccourci en route
		end
	end
	for player, endsAt in megaForce do
		if not on or t >= endsAt then
			megaForce[player] = nil
			setAttribute(player, AdminTarget.ForceEndsAtAttribute, nil)
			log(`méga force de {player.Name} finie ({if on then "temps écoulé" else "interrupteur coupé"})`)
		end
	end
	if not on then
		for player in megaLuck do
			megaLuck[player] = nil
			setAttribute(player, AdminTarget.LuckAttribute, nil)
		end
	end
	for _, player in Players:GetPlayers() do
		setAttribute(player, AdminTarget.OnAttribute, if on and listed(player.UserId) then true else nil)
	end
end

function AdminTargetService.GetState(player: Player): { Luck: number?, LockEndsAt: number?, ForceEndsAt: number? }
	local lock = megaLock[player]
	return { Luck = megaLuck[player], LockEndsAt = if lock then lock.EndsAt else nil, ForceEndsAt = megaForce[player] }
end

local function forget(player: Player)
	endLock(player, "joueur parti")
	megaLuck[player] = nil
	megaForce[player] = nil
	lastKind[player] = nil
	noticeAt[player] = nil
end

function AdminTargetService.Init()
	installHooks()
	Players.PlayerRemoving:Connect(forget)
end

function AdminTargetService.Start()
	if loopStarted then
		return
	end
	loopStarted = true
	while true do
		local ok, err = pcall(AdminTargetService.Step :: any) -- :: any : ancien solveur (pcall à une valeur)
		if not ok then
			warn(`[AdminTargetService] tour : {err}`)
		end
		task.wait(1)
	end
end

return AdminTargetService

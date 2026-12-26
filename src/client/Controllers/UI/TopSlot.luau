--!strict
-- TopSlot (client ; Cantin 17/12, Features.TopAnnounceQueue / TopAnnounceQueueDev) : l'emplacement des annonces du haut de
-- l'écran, une seule à la fois, dans l'ordre d'arrivée. Module d'aide des contrôleurs (sous-dossier UI : le Loader ne le
-- démarre pas). Mots de Cantin : « il faut que ça soit à la suite, il ne faut pas que ça se superpose […] s'il y a un
-- décalage de 20 secondes entre la réalité et quand la personne a payé, c'est pas grave ».
--
-- Passent par la file : annonces à tout le serveur (AnnounceController : Banner et BigAnnounce d'UI_Announce), ruban d'un
-- boost (EventPillsController), annonces des admins (AdminAnnouncementController). Chaque annonce est une fonction qui
-- montre, attend sa durée et sa sortie de Clément, puis rend la main : la suivante ne commence qu'à ce moment-là. Au plus
-- Config/Announce.TopQueueMax en attente (V0 : 30 ; au-delà, la plus ancienne en attente part).
-- L'entrée de zone (ZoneBannerController) n'attend pas : elle ne s'affiche que si rien n'est montré ni en attente (Busy),
-- et réserve l'emplacement le temps de son fondu (Hold / Release) ; une annonce arrivée pendant ce temps attend au plus la
-- durée réservée.
-- L-1045 (Clément 24/12, Features.TopBannerOrder ; UI/TopSpace) : l'annonce d'un admin attend aussi la fin de RUN!, et avec elle
-- celles qui la suivent. Coupé : montrée tout de suite, cachée par la poursuite.
-- L-1053 (Clément 25/12, Features.TopAnnounceV4) : l'entrée de zone et l'annonce d'un événement se remplacent, sans file : la
-- dernière gagne. Celle qui est là donne sa façon de s'en aller (Hold, Yield) ; celle qui arrive la fait partir et prend la place
-- (Enqueue avec swap, Swap). Les écrans d'avant n'en donnent pas : ils attendent, comme avant.
-- Cantin 26/12 (Features.RobberyAlertFirst) : « quand on se fait braquer, il faut que ça soit prioritaire ». Pendant l'alerte de vol
-- (TheftAlertController.IsShown), aucune annonce ne commence, elles attendent la fin ; celle qui est à l'écran s'en va (Rest).
-- L-1036 (Clément et Cantin 26/12) : pareil pendant le décompte du verrou sur la carte à droite (LockTrapController.Counting).
-- L'annonce d'un événement (EventTopController) se retire déjà d'elle-même : elle passe son tour comme avant. Coupé : comme avant.
-- Coupé (ou module absent) : les contrôleurs font exactement comme avant.
--
-- API (client) :
--   TopSlot.On() -> boolean                     Features.TopAnnounceQueue, ou TopAnnounceQueueDev dans le jeu DEV (IsDev)
--   TopSlot.Enqueue(owner: string, run: () -> (), tag: any?, swap: boolean?)   run montre l'annonce et ne rend la main qu'une fois
--                                               sortie ; swap : elle fait partir l'entrée de zone au lieu d'attendre sa fin
--   TopSlot.Rest(seconds: number)               temps d'une annonce à l'écran ; rend la main plus tôt si l'alerte de vol arrive
--   TopSlot.Yield(leave: (() -> ())?)           annonce à l'écran : comment la faire partir tout de suite
--   TopSlot.Swap() -> boolean                   fait partir l'annonce à l'écran ; faux si elle ne sait pas, ou si une autre attend
--   TopSlot.Drop(owner: string, tag: any) -> number   Cantin 17/12 (retrait d'une annonce admin) : retire de l'attente les
--                                               annonces de `owner` marquées `tag` ; l'ordre et les durées des autres ne
--                                               changent pas ; rend le nombre retiré
--   TopSlot.Busy() -> boolean                   une annonce est montrée ou attend
--   TopSlot.Hold(owner: string, seconds: number, leave: (() -> ())?)  réserve l'emplacement (entrée de zone), au plus `seconds` ;
--                                               leave : comment la faire partir tout de suite
--   TopSlot.Release(owner: string)              libère la réservation de `owner`
--   TopSlot.GetState() -> { Shown: string?, Waiting: { string }, Held: string?, Dropped: number }   (bancs)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

type Job = { Owner: string, Run: () -> (), Tag: any, Swap: boolean }

local TopSlot = {}

local POLL = 0.1 -- s entre deux regards (seulement pendant qu'une annonce attend l'entrée de zone, ou RUN!)
local DEFAULT_MAX = 30
local ADMIN = "Admin" -- AdminAnnouncementController
local EVENTS = "EventTop" -- EventTopController

local jobs: { Job } = {}
local running = false
local shown: string? = nil
local held: string? = nil
local heldLeave: (() -> ())? = nil -- L-1053 : l'entrée de zone sait s'en aller
local shownLeave: (() -> ())? = nil -- L-1053 : l'annonce à l'écran sait s'en aller
local holdToken = 0 -- change à chaque Hold et Release : la fin de réservation d'un ancien Hold ne libère rien
local dropped = 0

local function config(name: string): any
	local ok, value = pcall(function(): any
		local folder = ReplicatedStorage:FindFirstChild("Shared")
		local cfg = if folder then folder:FindFirstChild("Config") else nil
		local module = if cfg then cfg:FindFirstChild(name) else nil
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" then value else nil
end

function TopSlot.On(): boolean
	local features = config("Features")
	if features == nil then
		return false
	end
	if features.TopAnnounceQueue == true then
		return true
	end
	if features.TopAnnounceQueueDev ~= true then
		return false
	end
	local ids = config("ProductIds")
	return ids ~= nil and ids.IsDev == true
end

local function maxQueue(): number
	local settings = config("Announce")
	local value = if settings then settings.TopQueueMax else nil
	return if type(value) == "number" and value >= 1 then value else DEFAULT_MAX
end

-- L-1045 : RUN! est à l'écran (UI/TopSpace ; absent d'un banc ou coupé : non).
local function runShown(): boolean
	local ok, name = pcall(function(): any
		return (require(script.Parent:FindFirstChild("TopSpace") :: any) :: any).Banner()
	end)
	return ok and name == "Run"
end

-- Cantin 26/12 : l'alerte de vol passe avant tout (module absent d'un banc, ou coupé : non).
local function robbedFirst(): boolean
	local ok, on = pcall(function(): any
		local shared = ReplicatedStorage:FindFirstChild("Shared") :: any
		return (require :: any)(shared.LiveFeatures).On("RobberyAlertFirst")
	end)
	return ok and on == true
end

local function ask(controller: string, question: string): boolean
	local ok, on = pcall(function(): any
		local controllers = script.Parent.Parent :: any
		return (require :: any)(controllers:FindFirstChild(controller))[question]()
	end)
	return ok and on == true
end

-- … et elle est à l'écran, ou le décompte du verrou.
local function robbedShown(): boolean
	return robbedFirst() and (ask("TheftAlertController", "IsShown") or ask("LockTrapController", "Counting"))
end

local function free()
	held, heldLeave = nil, nil
	holdToken += 1
end

local function pump()
	if running then
		return
	end
	running = true
	while #jobs > 0 do
		local leave = if held ~= nil and jobs[1].Swap then heldLeave else nil
		if leave then
			free()
			leave()
		end
		-- Entrée de zone à l'écran : on attend sa fin (Release), au plus le temps qu'elle a réservé (Hold). Relu à chaque tour :
		-- l'annonce qui attend peut être retirée entre-temps (Drop).
		if held ~= nil or (jobs[1].Owner == ADMIN and runShown()) or (jobs[1].Owner ~= EVENTS and robbedShown()) then
			task.wait(POLL)
			continue
		end
		local job = table.remove(jobs, 1) :: Job
		shown = job.Owner
		local ok: boolean, err: any = pcall(job.Run :: any)
		if not ok then
			warn(`[TopSlot] annonce {job.Owner} en erreur : {err}`)
		end
		shown, shownLeave = nil, nil
	end
	running = false
end

function TopSlot.Enqueue(owner: string, run: () -> (), tag: any?, swap: boolean?)
	table.insert(jobs, { Owner = owner, Run = run, Tag = tag, Swap = swap == true })
	while #jobs > maxQueue() do
		table.remove(jobs, 1)
		dropped += 1
	end
	task.spawn(pump)
end

function TopSlot.Drop(owner: string, tag: any): number
	local removed = 0
	for index = #jobs, 1, -1 do
		local job = jobs[index]
		if job.Owner == owner and tag ~= nil and job.Tag == tag then
			table.remove(jobs, index)
			removed += 1
		end
	end
	return removed
end

function TopSlot.Busy(): boolean
	return running or #jobs > 0
end

function TopSlot.Rest(seconds: number)
	if not robbedFirst() then
		task.wait(seconds)
		return
	end
	local over = false
	task.delay(seconds, function()
		over = true
	end)
	while not over and not robbedShown() do
		task.wait(1 / 60)
	end
end

function TopSlot.Yield(leave: (() -> ())?)
	shownLeave = leave
end

function TopSlot.Swap(): boolean
	local leave = shownLeave
	if leave == nil or #jobs > 0 then
		return false
	end
	leave()
	return true
end

function TopSlot.Hold(owner: string, seconds: number, leave: (() -> ())?)
	held, heldLeave = owner, leave
	holdToken += 1
	local mine = holdToken
	task.delay(math.max(seconds, 0), function()
		if holdToken == mine then
			held, heldLeave = nil, nil
		end
	end)
end

function TopSlot.Release(owner: string)
	if held == owner then
		free()
	end
end

function TopSlot.GetState(): { Shown: string?, Waiting: { string }, Held: string?, Dropped: number }
	local waiting = {}
	for _, job in jobs do
		table.insert(waiting, job.Owner)
	end
	return { Shown = shown, Waiting = waiting, Held = held, Dropped = dropped }
end

return TopSlot

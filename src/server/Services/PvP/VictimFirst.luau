--!strict
-- PvP/VictimFirst (Cantin 09/12, « victime d'abord » ; Features.StealSaveVictimFirst / StealSaveVictimFirstDev, lus par
-- PvPService à chaque dépôt). Module d'aide, dans un sous-dossier de Services : le Loader ne le charge pas comme un service.
--
-- Après le transfert d'un objet volé (PvPService.deposit : retiré des Items de la victime, ajouté chez le voleur avec le
-- même uid), les deux sauvegardes partaient ensemble (Profile:Save lance chacune dans sa tâche) : un arrêt brutal du
-- serveur entre l'écriture du voleur et celle de la victime dupliquait l'objet. Ici, pour chaque vol en attente :
--   1. la victime est sauvegardée, puis on attend qu'une écriture de son profil terminée APRÈS le dépôt n'ait plus
--      l'objet (Profile.LastSavedData, DataService.SavedState ; une écriture lancée avant le dépôt et terminée après
--      peut encore porter l'objet : elle ne compte que si elle ne l'a plus) ;
--   2. pas de confirmation ConfirmWait[k] s après le k-ième essai : nouvel essai, jusqu'à #ConfirmWait essais ;
--   3. le voleur n'est sauvegardé que quand TOUS ses vols en attente sont confirmés ;
--   4. victime partie (profil fermé) : sa sauvegarde de fin de session compte, le vol est confirmé ;
--   5. un joueur qui a lui-même un vol en attente (voleur pas encore confirmé) n'est pas sauvegardé comme victime : son
--      profil porte un objet dont la victime n'est pas encore écrite ; il attend (chaîne de vols) ;
--   6. plus de confirmation après le dernier essai, ou attente plus longue que la somme de ConfirmWait (vols croisés) :
--      le vol est abandonné, son voleur n'est PAS forcé (sa sauvegarde automatique ou celle de son départ l'écrira) ;
--      avertissement dans la sortie ;
--   7. vol au bot (pas de victime) : confirmé tout de suite ; le voleur suit la règle 3.
-- Une seule file pour tout le serveur, relue toutes les Step s par une tâche à part ; le dépôt ne yield jamais (Push
-- fait un premier passage sans attente : la victime est demandée tout de suite, comme avant).
--
-- Ce qui reste possible (hors de portée sans réécrire ProfileStore) : la sauvegarde automatique du voleur (toutes les
-- 300 s par profil) ou une sauvegarde demandée ailleurs peut tomber pendant l'attente de la victime ; au départ de la
-- victime, sa dernière écriture et celle du voleur partent presque ensemble.
--
-- API :
--   VictimFirst.New(deps) -> Queue
--   Queue.Push(victim: Player?, thief: Player, uid: string)   sans yield
--   Queue.Pending() -> number                                  vols encore en attente

local VictimFirst = {}

export type Deps = {
	-- true : dernière écriture confirmée vérifie isSaved ; false : pas encore ; nil : profil fermé (DataService.SavedState).
	savedState: (player: Player, isSaved: (saved: any) -> boolean) -> boolean?,
	save: (player: Player) -> boolean, -- DataService.Save : lance une écriture, sans yield
	clock: () -> number,
	wait: (seconds: number) -> (),
	spawn: (fn: () -> ()) -> (),
	warn: (message: string) -> (),
}

export type Queue = {
	Push: (victim: Player?, thief: Player, uid: string) -> (),
	Pending: () -> number,
}

-- V0 proposé (absent du doc) : attente de la confirmation après chaque essai, en secondes (4 essais, 75 s en tout ;
-- une écriture réussie prend d'habitude moins d'une seconde). File relue toutes les Step s.
VictimFirst.ConfirmWait = { 5, 10, 20, 40 }
VictimFirst.Step = 0.25

type Job = {
	victim: Player?,
	thief: Player,
	uid: string,
	pushedAt: number,
	tries: number,
	nextTry: number,
	done: boolean,
	gaveUp: boolean,
	before: any, -- LastSavedData de la victime au dépôt : toute écriture terminée ensuite le remplace
}

function VictimFirst.New(deps: Deps): Queue
	local jobs: { Job } = {}
	local running = false

	local function totalWait(): number
		local total = 0
		for _, seconds in VictimFirst.ConfirmWait do
			total += seconds
		end
		return total
	end

	local function confirm()
		for _, job in jobs do
			local victim = job.victim
			if not job.done and victim ~= nil then
				local uid, before = job.uid, job.before
				local state = deps.savedState(victim, function(saved: any): boolean
					if saved == before then
						return false -- aucune écriture terminée depuis le dépôt
					end
					local items = saved.Items
					return type(items) ~= "table" or items[uid] == nil
				end)
				if state ~= false then
					job.done = true -- écrite sans l'objet (true) ou profil fermé (nil)
				end
			elseif victim == nil then
				job.done = true -- vol au bot
			end
		end
	end

	local function giveUp(job: Job, why: string)
		job.done = true
		job.gaveUp = true
		local victim = job.victim
		deps.warn(
			`[PvPService] sauvegarde de {if victim then victim.Name else "?"} pas confirmée ({why}, objet {job.uid}) : {job.thief.Name} n'est pas sauvegardé tout de suite (sauvegarde automatique)`
		)
	end

	local function pass(): boolean
		local now = deps.clock()
		confirm()
		-- Règle 5 : voleurs dont un vol attend encore sa victime.
		local blocked: { [Player]: boolean } = {}
		for _, job in jobs do
			if not job.done then
				blocked[job.thief] = true
			end
		end
		local asked: { [Player]: boolean } = {}
		local waits = VictimFirst.ConfirmWait
		for _, job in jobs do
			local victim = job.victim
			if job.done or victim == nil then
				continue
			end
			if now - job.pushedAt >= totalWait() then
				giveUp(job, "attente trop longue")
			elseif not blocked[victim] and now >= job.nextTry then
				if job.tries >= #waits then
					giveUp(job, `{job.tries} essais`)
				else
					if job.tries > 0 then
						deps.warn(`[PvPService] sauvegarde de {victim.Name} pas confirmée en {waits[job.tries]} s (objet {job.uid}) : nouvel essai`)
					end
					job.tries += 1
					job.nextTry = now + waits[job.tries]
					if not asked[victim] then
						asked[victim] = true
						deps.save(victim)
					end
				end
			end
		end
		confirm()
		-- Règle 3 : un voleur dont tous les vols sont confirmés est sauvegardé une fois, ses vols retirés.
		local pending: { [Player]: boolean } = {}
		local abandoned: { [Player]: boolean } = {}
		for _, job in jobs do
			if not job.done then
				pending[job.thief] = true
			elseif job.gaveUp then
				abandoned[job.thief] = true
			end
		end
		local kept: { Job } = {}
		local toSave: { Player } = {}
		for _, job in jobs do
			if pending[job.thief] then
				table.insert(kept, job)
			elseif not abandoned[job.thief] and not table.find(toSave, job.thief) then
				table.insert(toSave, job.thief)
			end
		end
		jobs = kept
		for _, thief in toSave do
			deps.save(thief)
		end
		return true
	end

	local function safePass()
		local ok, err = pcall(pass)
		if not ok then
			deps.warn(`[PvPService] file des sauvegardes de vol en erreur : {err}`)
			table.clear(jobs) -- comme avant : la sauvegarde automatique prend le relais
		end
	end

	local function worker()
		while #jobs > 0 do
			deps.wait(VictimFirst.Step)
			safePass()
		end
		running = false
	end

	local queue = {}
	function queue.Push(victim: Player?, thief: Player, uid: string)
		local before: any = nil
		if victim ~= nil then
			deps.savedState(victim, function(saved: any): boolean
				before = saved
				return false
			end)
		end
		table.insert(jobs, {
			victim = victim,
			thief = thief,
			uid = uid,
			pushedAt = deps.clock(),
			tries = 0,
			nextTry = 0,
			done = false,
			gaveUp = false,
			before = before,
		})
		safePass()
		if #jobs > 0 and not running then
			running = true
			deps.spawn(worker)
		end
	end
	function queue.Pending(): number
		return #jobs
	end
	return queue :: Queue
end

return VictimFirst

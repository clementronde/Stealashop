--!strict
-- PreRoll (L-911, 15/12 ; Features.PreRollWait / PreRollWaitDev) : pub de chargement de Roblox (pre-roll ads, mobile,
-- depuis le 15/12/2026). Pendant la pub, le joueur est déjà dans Players mais Player.Presence n'est pas encore
-- Enum.PlayerPresence.Connected ; Roblox demande de ne rien lancer contre lui et de ne lui donner aucun avantage tant
-- qu'il n'est pas Connected. Ici : la lecture sûre de Presence et l'attente de Connected. PREROLL-1712 (Cantin 17/12,
-- recommandation Roblox « le jeu se charge derrière la pub ») : DataService charge le profil pendant la pub et n'attend
-- Connected que pour le donner au jeu (tout le jeu d'un joueur part du profil chargé : voir son en-tête).
--
-- Presence illisible (propriété absente de ce Roblox, banc, erreur) ou nil : le joueur est Connected (on n'attend
-- jamais sur un doute : comme avant). Interrupteur coupé : WaitConnected ne lit rien et rend « Off » tout de suite.
--
-- API (serveur ; aucun service demandé au chargement) :
--   PreRoll.MaxWait                          s au plus depuis l'arrivée (secours si Connected ne vient jamais), puis
--                                            le profil chargé est donné au jeu quand même
--   PreRoll.Step                             s entre deux lectures de Presence (V0)
--   PreRoll.On() -> boolean                  Features.PreRollWait, ou PreRollWaitDev dans le jeu DEV (lu à l'appel)
--   PreRoll.IsWaiting(player) -> boolean     Presence lisible et différente de Connected
--   PreRoll.WaitConnected(player, maxWait?) -> (string, number)
--       Yield jusqu'à Connected, départ du joueur (Parent ≠ Players) ou maxWait s (PreRoll.MaxWait par défaut). Rend
--       « Off » (interrupteur coupé), « Connected », « Gone » ou « Timeout », et les secondes attendues (os.clock).

local Players = game:GetService("Players")

local PreRoll = {}

PreRoll.MaxWait = 30 -- Cantin 17/12 (était 120) : secours seulement, si le signal de fin de pub ne vient jamais
PreRoll.Step = 0.25 -- V0 : le jeu démarre au plus 0,25 s après la fin de la pub

function PreRoll.On(): boolean
	local ok, result = pcall(function(): any
		-- Relecture du 15/12 : jamais d'attente sans fin ici (Shared est déjà répliqué quand le serveur charge un profil).
		local module = script.Parent:FindFirstChild("LiveFeatures")
		if module == nil then
			return false
		end
		local LiveFeatures = require(module :: any) :: any
		return LiveFeatures.On("PreRollWait")
	end)
	return ok and result == true
end

function PreRoll.IsWaiting(player: Player): boolean
	local ok, waiting = pcall(function(): boolean
		local presence = (player :: any).Presence
		if presence == nil then
			return false
		end
		return presence ~= (Enum :: any).PlayerPresence.Connected
	end)
	return ok and waiting == true
end

function PreRoll.WaitConnected(player: Player, maxWait: number?): (string, number)
	if not PreRoll.On() then
		return "Off", 0
	end
	local limit = if type(maxWait) == "number" and maxWait >= 0 then maxWait else PreRoll.MaxWait
	local started = os.clock()
	while true do
		if player.Parent ~= Players then
			return "Gone", os.clock() - started
		end
		if not PreRoll.IsWaiting(player) then
			return "Connected", os.clock() - started
		end
		if os.clock() - started >= limit then
			return "Timeout", os.clock() - started
		end
		task.wait(PreRoll.Step)
	end
end

return PreRoll

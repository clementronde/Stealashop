--!strict
-- AntiCheatService (DEV-060) : contrôle des déplacements et journal des anomalies (Partie 1,
-- sections 9.3, 9.6 et 14.3 ; valeurs : Config/AntiCheat ; interrupteur : Config/Features.AntiCheat).
--
-- V0 prudente : un faux positif gâche la partie d'un joueur honnête, donc mieux vaut laisser passer
-- un tricheur qu'accuser un innocent. Chaque marge penche du côté du joueur.
--
-- Contrôle, côté serveur, toutes les AntiCheat.CheckInterval s (0,25), pour chaque personnage vivant
-- (position du HumanoidRootPart, celle que le client du joueur réplique) :
--   - seul le déplacement à l'horizontale compte : chutes et sauts sont normaux ;
--   - vitesse autorisée = la plus haute Humanoid.WalkSpeed des AntiCheat.SpeedMemory dernières
--     secondes (StatsService l'applique : formule 7.1, trail, Adrénaline, malus de portage,
--     étourdissement, entraînement), jamais moins que MinSpeed (16). Un autre joueur ou un vigile à
--     PushRadius studs ou moins peut pousser : sa vitesse compte aussi. Porteur (colis PNJ ou objet
--     volé, audit du 2026-11-14) : un autre joueur ne compte qu'à la vitesse du porteur ×
--     CarrierPushFactor (1,5) au plus, un vigile toujours à la sienne ;
--   - vol (audit du 2026-11-14) : un rayon vers le bas sous le HumanoidRootPart (personnages et
--     vigiles ignorés, RespectCanCollide). Plus de FlyHeight (12) studs entre ses pieds et le sol
--     pendant FlyTime (1,5) s sans tomber (descendre en moyenne d'au moins FlyFallSpeed studs/s) =
--     détection « Fly », tout de suite. Position figée (rien n'a bougé du tout : le réseau s'est
--     arrêté) : le compte attend, au plus StaleMax (3) s ; un joueur immobile en l'air est donc vu
--     après FlyTime + StaleMax s ;
--   - réserve (latence, rafales du réseau) : chaque contrôle accorde vitesse autorisée ×
--     SpeedTolerance (1,25) × temps réellement écoulé ; ce qui ne sert pas reste en réserve, au plus
--     BurstSeconds s de déplacement + SlackStuds. Aller plus loin que la réserve = une anomalie (la
--     réserve repart de 0 : une rafale ne fait qu'une anomalie). MaxAnomalies (3) anomalies en
--     AnomalyWindow (5 s) = détection « Speed » ;
--   - téléport : un saut plus long que vitesse autorisée × 1,25 × (temps écoulé + TeleportLag) +
--     SlackStuds, et que TeleportDistance (30 studs, 9.6) = détection « Teleport », tout de suite ;
--   - réseau figé : position inchangée alors que la vitesse répliquée du HumanoidRootPart dépasse
--     StaleSpeed (le réseau du joueur s'est arrêté, lui court toujours) : ce temps, au plus
--     StaleMax, s'ajoute à la réserve et au seuil du téléport, pour la position qui revient d'un coup.
--
-- Ce que le code fait lui-même n'est jamais pris pour de la triche :
--   - chaque service qui déplace un joueur appelle Allow juste avant (liste plus bas) ;
--   - apparition d'un personnage (réapparition comprise) : AntiCheat.SpawnGrace s sans contrôle ;
--   - arrivée en retard d'un déplacement du code (AntiCheat.LateArrival s après la fin de l'Allow) :
--     un saut vers un point qu'on peut atteindre en marchant depuis sa destination est accepté, un
--     retour près de son point de départ (position d'avant encore en route) est ignoré ;
--   - personnage mort : plus contrôlé jusqu'au suivant ;
--   - retour en arrière fait par ce service : pendant AntiCheat.RollbackGrace s (+ ping), seule une
--     position qu'on peut atteindre depuis le point du retour est prise (sans contrôle), les autres
--     sont ignorées (le client envoie encore ses positions d'avant). Ensuite, tout est contrôlé : un
--     client resté loin du point (retour refusé, nouveau téléport) est de nouveau détecté.
-- Déplacements autorisés (DEV-060) : PlotService (placement sur sa parcelle à chaque apparition et
-- TeleportHome, donc le renvoi de nuit et la commande Teleport d'AdminService ; PutOutside, sortie d'une boutique du hub
-- par PvPService), StoreHeistService (sortie d'un magasin fermé ou reconstruit), NightCycleService
-- (renvoi derrière le mur, quand le joueur n'a pas de parcelle), TrainingService (placement sur le
-- tapis ou le banc), BatService et GuardService (poussées : coup de batte, capture).
--
-- Détection (Teleport, Speed ou Fly) :
--   - toujours : une ligne dans la sortie (warn), la récidive comptée (par UserId, pour tout le
--     serveur ; attribut AntiCheat.StrikesAttribute du Player), une entrée au journal (GetLog) et
--     OnDetection ;
--   - sanction V0, hors de Studio, ou en Studio avec workspace:SetAttribute("AntiCheatStrict", true) :
--     ce que le joueur porte est rendu (CarryService.ReportAnomaly : le colis revole vers son rayon,
--     l'objet volé vers son présentoir), puis il revient en arrière : après un téléport, à la position
--     du contrôle d'avant ; après un excès de vitesse, là où il a commencé (dernier contrôle avec la
--     réserve pleine), réserve vide : continuer à tricher le ramène au même point ; après un vol, au
--     dernier contrôle où il avait le sol sous les pieds. Jamais d'expulsion
--     en V0 : les récidives sont seulement comptées.
--   - En Studio sans l'attribut : détection et ligne seulement, ni retour ni colis rendu (le Claude
--     principal téléporte souvent son personnage pour tester), le contrôle repart de la nouvelle
--     position.
--
-- Filet de chute (L-828 point 2 ; Features.FallSafetyNet / FallSafetyNetDev, AntiCheat.FallMinY et FallMargin) : un personnage
-- vivant dont le HumanoidRootPart passe sous FallMinY - FallMargin (sous le sol de la map) est remis, vivant, à son dernier
-- point au sol (track.LastGround, sinon la dernière position valide), vitesse remise à 0 ; ce qu'il porte reste sur lui
-- (CarryService n'est pas appelé). Une ligne (warn) par chute avec la position. Jamais pendant un déplacement du code (Allow :
-- nuit, tuto, parcelle, apparition) ni sur un personnage mort. Un seul test de hauteur par contrôle et par joueur. Pas de
-- point sûr connu (chute avant tout contrôle) : la ligne seulement. Interrupteur coupé : rien n'est lu ni changé.
--
-- 22/12 (Features.AntiCheat2212 / AntiCheat2212Dev, lu à chaque contrôle ; coupé : exactement comme avant) :
--   - Verify : un déplacement du serveur après la prise n'excuse plus tout le trajet, seulement sa propre distance (départ →
--     arrivée, plus la portée d'une poussée : AntiCheat.PushSpeedMax). Le reste est comparé à la somme des vitesses autorisées
--     pendant le trajet (pas seulement à celle de la fin : un joueur rapide qui ralentit en arrivant n'est pas puni) ;
--   - pendant un Allow : une position qu'on ne peut atteindre ni depuis le départ ni depuis l'arrivée du déplacement est
--     ignorée (jamais prise pour nouveau départ, aucune détection) et Verify refuse l'action sans rien retirer ;
--   - position qui n'est pas un nombre fini : ignorée, Verify refuse sans rien retirer ; si elle dure (AntiCheat.InvalidSeconds),
--     le personnage est remis à sa dernière position valide, avec ce qu'il porte, sans détection ;
--   - réseau arrêté pendant la fenêtre d'un Allow : ce temps compte encore après elle, et une position encore au départ est
--     ignorée (StaleMax s au plus après le déplacement) au lieu de passer pour un téléport ;
--   - déplacement du serveur de distance inconnue : le trajet passe, avec une ligne (dans le doute, jamais de sanction).
--
-- API (serveur) :
--   AntiCheatService.Allow(player, seconds, reason)
--       Le code va déplacer `player` lui-même pendant `seconds` s (0 = téléport instantané) : rien
--       n'est contrôlé jusqu'à seconds + AntiCheat.AllowSettle + ping × AllowPingFactor (au plus
--       AllowPingMax), puis le contrôle repart de sa nouvelle position. À appeler juste avant le
--       déplacement (PivotTo, poussée). `reason` (texte court, nom du service) est rappelé dans la
--       ligne d'une détection qui suivrait de près. Plusieurs appels : la fin la plus tardive compte.
--       Arguments invalides : avertissement, rien ne change. Features.AntiCheat = false : rien.
--   AntiCheatService.Verify(player, from?, since?) -> boolean
--       Contrôle tout de suite, sans attendre le suivant (même règle, même état), juste avant qu'un
--       portage réussisse : dépôt d'un objet volé (PvPService). Avec `from` (Vector3) et `since`
--       (os.clock()) : en plus, le trajet entier depuis `from`, en ligne droite, ne peut pas dépasser
--       vitesse autorisée × SpeedTolerance × (temps écoulé + TeleportLag) + SlackStuds (« Speed »,
--       sinon un speed hack sur un trajet court arrive avant la 3e anomalie) ; sauté si le code l'a
--       déplacé (Allow) depuis `since` (AntiCheat2212 : plus sauté, et false aussi sans sanction pour une position
--       ignorée, voir plus haut). false = détection sanctionnée (le portage vient d'échouer, le
--       joueur est revenu en arrière) ; true sinon, y compris en Studio sans AntiCheatStrict, pendant
--       un Allow et quand le service est coupé.
--   AntiCheatService.GetStrikes(player) -> number    détections de ce joueur sur ce serveur
--   AntiCheatService.GetLog() -> { Detection }       les AntiCheat.LogSize dernières (copie)
--   AntiCheatService.OnDetection(listener) -> déconnexion
--       listener(player, detection) après chaque détection, sanction déjà appliquée (télémétrie).
--
-- Exemple (dans un service qui téléporte un joueur) :
--   AntiCheatService.Allow(player, 0, "StoreHeistService")
--   character:PivotTo(target)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local AntiCheat = require(Shared.Config.AntiCheat)
local Features = require(Shared.Config.Features)

local CarryService = require(script.Parent.CarryService)

export type Kind = "Teleport" | "Speed" | "Fly"

export type Detection = {
	At: number, -- os.time()
	UserId: number,
	Name: string,
	Kind: Kind,
	Detail: string,
	Carrying: boolean, -- portait un colis ou un objet volé
	Sanctioned: boolean, -- portage rendu et retour en arrière (false en Studio sans AntiCheatStrict)
	Strikes: number, -- détections de ce joueur sur ce serveur, celle-ci comprise
}

type DetectionListener = (player: Player, detection: Detection) -> ()

-- Une WalkSpeed remplacée, gardée jusqu'à Until (AntiCheat.SpeedMemory).
type SpeedMark = { Speed: number, Until: number }

-- Relevé (AntiCheat2212) : distance permise jusqu'à At, et la dernière position acceptée à ce moment.
type Sample = { At: number, Budget: number, Position: Vector3? }

type Track = {
	Character: Model,
	Root: BasePart,
	Humanoid: Humanoid,
	LastPos: Vector3?, -- position au dernier contrôle ; nil = à reprendre
	LastAt: number, -- os.clock() du dernier contrôle
	LastValid: Vector3?, -- position du dernier contrôle sans anomalie (retour après un téléport)
	LastFull: Vector3?, -- position du dernier contrôle réserve pleine (retour après un excès de vitesse)
	Hold: Vector3?, -- point d'un retour en arrière, retenu jusqu'à HoldUntil (voir evaluate)
	HoldAt: number,
	HoldUntil: number,
	Credit: number, -- réserve de distance (studs)
	Stale: number, -- temps (s) où la position est restée figée par le réseau
	Anomalies: { number }, -- os.clock() des anomalies récentes
	AirSince: number?, -- os.clock() du début du compte « en l'air » (vol) ; nil = au sol
	AirY: number, -- hauteur du HumanoidRootPart au début de ce compte
	AirPaused: number, -- temps (s) de ce compte où la position est restée figée (au plus StaleMax)
	LastGround: Vector3?, -- position du dernier contrôle avec le sol sous les pieds (retour après un vol)
	Speed: number, -- Humanoid.WalkSpeed actuelle
	Marks: { SpeedMark },
	Dead: boolean,
	FallLogged: boolean, -- la chute en cours a déjà sa ligne de journal (remis à false une fois remonté)
	-- AntiCheat2212 seulement :
	Budget: number, -- distance (studs) permise depuis le début du suivi : somme des vitesses autorisées × SpeedTolerance
	BudgetAt: number,
	BudgetSpeed: number,
	Samples: { Sample }, -- relevés de Budget, un par seconde, AntiCheat.HistorySeconds au plus
	InvalidSince: number?, -- os.clock() de la première position non finie de suite ; nil = position finie
	InvalidCount: number,
	FullHold: number, -- LastFull n'avance pas avant cette heure (après un rattrapage de temps figé) ; 0 : libre
	Refused: boolean, -- dernière position vue pendant un Allow, ou juste après : ignorée (inatteignable)
	Connections: { RBXScriptConnection },
}

-- Un joueur ou un vigile qui peut pousser (règle PushRadius).
type Pusher = { Position: Vector3, Speed: number, Player: Player? }

-- Dossier des vigiles en jeu (GuardService) ; même nom dans BatService.
local GUARDS_FOLDER = "ActiveGuards"
-- V0 proposé, absent du doc : attente maximale du HumanoidRootPart et du Humanoid d'un personnage.
local CHARACTER_WAIT = 10
-- En dessous (studs), la position n'a pas bougé du tout : c'est elle qui est figée, pas le joueur.
local STILL = 0.01
-- Après Loader : juste après DataService (1), StatsService et PlotService (10), avant les services
-- de jeu ; Allow peut être appelé avant (l'autorisation attend le personnage).
local PRIORITY = 20

local IS_STUDIO = RunService:IsStudio()
local ENABLED: boolean = Features.AntiCheat

local AntiCheatService = {}
AntiCheatService.Priority = PRIORITY

local tracks: { [Player]: Track } = {}
local allowUntil: { [Player]: number } = {} -- os.clock() de la fin de l'autorisation
local allowReason: { [Player]: string } = {}
local lastAllowAt: { [Player]: number } = {} -- os.clock() du dernier Allow (trajet de Verify)
-- Dernier déplacement du code (Allow) : départ et destination vus par le serveur (AntiCheat.LateArrival).
type CodeMove = { At: number, Origin: Vector3?, Destination: Vector3? }
local codeMoves: { [Player]: CodeMove } = {}
-- AntiCheat2212 : tous les déplacements du code des AntiCheat.HistorySeconds dernières secondes, du plus ancien au plus récent.
type ServerMove = {
	At: number,
	Until: number, -- fin de sa fenêtre
	Origin: Vector3?, -- départ (dernière position acceptée si celle du moment est inatteignable)
	Destination: Vector3?, -- nil : pas encore lue (même image) ou inconnue
	Push: number, -- studs de plus pour une poussée (0 : déplacement instantané)
	Stale: number, -- temps (s) où la position était déjà figée au départ
	Used: boolean, -- arrivée en retard déjà acceptée
}
local serverMoves: { [Player]: { ServerMove } } = {}
local spawnUntil: { [Player]: number } = {} -- fin de l'autorisation d'apparition : tout est accepté, comme avant
local doubtAt: { [Player]: number } = {} -- dernière ligne « dans le doute » du joueur
local NO_MOVES: { ServerMove } = {}
local function movesOf(player: Player): { ServerMove }
	return serverMoves[player] or NO_MOVES
end
local strikes: { [number]: number } = {} -- UserId → détections (récidives, gardées après un départ)
local journal: { Detection } = {}
local listeners: { DetectionListener } = {}
local elapsed = 0

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function isFinite(n: any): boolean
	return type(n) == "number" and n == n and n > -math.huge and n < math.huge
end

local function isFiniteVector(v: Vector3): boolean
	return isFinite(v.X) and isFinite(v.Y) and isFinite(v.Z)
end

-- Interrupteur AntiCheat2212 (PROD), ou AntiCheat2212Dev dans le jeu DEV (Config/ProductIds.IsDev).
local function refined(): boolean
	if (Features :: any).AntiCheat2212 == true then
		return true
	end
	if (Features :: any).AntiCheat2212Dev ~= true then
		return false
	end
	local ok, dev = pcall(function(): any
		return (require(Shared.Config.ProductIds) :: any).IsDev
	end)
	return ok and dev == true
end

local function sanctionsActive(): boolean
	return not IS_STUDIO or Workspace:GetAttribute(AntiCheat.StrictAttribute) == true
end

local function isCarrying(player: Player): boolean
	local ok, carrying = pcall(CarryService.IsCarrying, player)
	return ok and carrying == true
end

-- Ping du joueur (s) ; 0 s'il est inconnu.
local function pingOf(player: Player): number
	local ok, ping = pcall(function(): number
		return player:GetNetworkPing()
	end)
	if ok and isFinite(ping) and ping > 0 then
		return ping
	end
	return 0
end

-- Marge ajoutée après un déplacement fait par le code (voir Allow).
local function settleOf(player: Player, base: number): number
	return base + math.min(pingOf(player) * AntiCheat.AllowPingFactor, AntiCheat.AllowPingMax)
end

-- Pas de contrôle jusqu'à `untilAt` (os.clock()) ; la fin la plus tardive l'emporte.
local function extend(player: Player, untilAt: number, reason: string)
	local current = allowUntil[player]
	if current == nil or untilAt > current then
		allowUntil[player] = untilAt
	end
	allowReason[player] = reason
	local track = tracks[player]
	if track then
		table.clear(track.Anomalies) -- le code a déplacé le joueur : on repart de zéro
		track.Hold = nil
	end
end

local function rate(speed: number): number
	return speed * AntiCheat.SpeedTolerance
end

-- Réserve pleine pour la vitesse autorisée `speed`, sans temps figé.
local function fullCredit(speed: number): number
	return rate(speed) * AntiCheat.BurstSeconds + AntiCheat.SlackStuds
end

-- Vitesse autorisée par ses propres WalkSpeed (voir l'en-tête), sans les voisins.
local function ownSpeed(track: Track, now: number): number
	local best = if isFinite(track.Speed) then math.max(track.Speed, 0) else 0
	local marks = track.Marks
	local i = 1
	while i <= #marks do
		local mark = marks[i]
		if mark.Until < now then
			table.remove(marks, i)
		else
			if mark.Speed > best then
				best = mark.Speed
			end
			i += 1
		end
	end
	return math.max(best, AntiCheat.MinSpeed)
end

-- Joueurs (vivants, contrôlés) et vigiles qui peuvent pousser.
local function pushers(now: number): { Pusher }
	local list: { Pusher } = {}
	for player, track in tracks do
		if not track.Dead and track.Root.Parent ~= nil then
			table.insert(list, { Position = track.Root.Position, Speed = ownSpeed(track, now), Player = player })
		end
	end
	local folder = Workspace:FindFirstChild(GUARDS_FOLDER)
	if folder then
		for _, model in folder:GetChildren() do
			local root = model:FindFirstChild("HumanoidRootPart")
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if root and root:IsA("BasePart") and humanoid and isFinite(humanoid.WalkSpeed) then
				table.insert(list, { Position = root.Position, Speed = humanoid.WalkSpeed })
			end
		end
	end
	return list
end

-- Vitesse autorisée de `player` en `position` : la sienne, ou celle d'un voisin qui peut le pousser.
-- Porteur (audit du 2026-11-14) : un autre joueur ne le pousse qu'à sa vitesse × CarrierPushFactor au plus
-- (un complice rapide collé à lui ne lui ouvre plus sa vitesse) ; un vigile, à la sienne.
local function allowedSpeed(player: Player, track: Track, position: Vector3, list: { Pusher }, now: number): number
	local own = ownSpeed(track, now)
	local speed = own
	local playerCap = if isCarrying(player) then own * AntiCheat.CarrierPushFactor else math.huge
	local radius = AntiCheat.PushRadius
	local last = track.LastPos
	for _, other in list do
		local push = if other.Player ~= nil then math.min(other.Speed, playerCap) else other.Speed
		if other.Player ~= player and push > speed then
			local close = flat(other.Position - position).Magnitude <= radius
				or (last ~= nil and flat(other.Position - last).Magnitude <= radius)
			if close then
				speed = push
			end
		end
	end
	return speed
end

-- Nombre pour la sortie, avec `decimals` chiffres après la virgule.
local function fmt(n: number, decimals: number): string
	return string.format(`%.{decimals}f`, n)
end

-- Le contrôle repart de `position` (tenue pour valide), avec `credit` studs de réserve.
local function rebase(track: Track, position: Vector3, now: number, credit: number)
	track.LastPos = position
	track.LastAt = now
	track.LastValid = position
	track.LastFull = position
	track.Hold = nil
	track.Credit = credit
	track.Stale = 0
	track.AirSince = nil -- le compte « en l'air » repart de zéro
end

-- Rayon du sol (vol) : ni les personnages ni les vigiles ne portent ; ce qui ne bloque pas non plus.
local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Exclude
groundParams.RespectCanCollide = true

local function refreshGroundFilter()
	local list: { Instance } = {}
	for _, track in tracks do
		table.insert(list, track.Character)
	end
	local folder = Workspace:FindFirstChild(GUARDS_FOLDER)
	if folder then
		table.insert(list, folder)
	end
	groundParams.FilterDescendantsInstances = list
end

-- Le sol est-il à FlyHeight studs au plus sous ses pieds ? Si oui, `position` devient son dernier point au sol.
local function onGround(track: Track, position: Vector3): boolean
	local feet = track.Humanoid.HipHeight + track.Root.Size.Y / 2
	if Workspace:Raycast(position, Vector3.new(0, -(feet + AntiCheat.FlyHeight), 0), groundParams) then
		track.LastGround = position
		return true
	end
	return false
end

-- Vol (voir l'en-tête) : nil, ou le détail d'une détection « Fly ». `moved` : distance (3D) depuis le
-- contrôle d'avant, il y a `dt` s.
local function airborne(track: Track, position: Vector3, moved: number, dt: number, now: number): string?
	if onGround(track, position) then
		track.AirSince = nil
		return nil
	end
	local since = track.AirSince
	if since == nil or position.Y <= track.AirY - AntiCheat.FlyFallSpeed * (now - since) then
		track.AirSince = now -- il vient de quitter le sol, ou il tombe : le compte (re)part d'ici
		track.AirY = position.Y
		track.AirPaused = 0
		return nil
	end
	if moved < STILL and track.AirPaused < AntiCheat.StaleMax then
		-- Position figée : réseau arrêté (le compte attend), au plus StaleMax s par compte (comme Stale) ;
		-- au-delà, c'est un joueur immobile en l'air.
		track.AirSince = since + dt
		track.AirPaused += dt
		return nil
	end
	if now - since < AntiCheat.FlyTime then
		return nil
	end
	track.AirSince = nil
	return `en l'air depuis {fmt(now - since, 1)} s à plus de {AntiCheat.FlyHeight} studs du sol, sans tomber (hauteur {fmt(position.Y, 0)})`
end

-- Distance la plus longue d'un seul contrôle à l'autre, au-delà de laquelle c'est un téléport.
local function teleportReach(speed: number, seconds: number, stale: number): number
	return math.max(AntiCheat.TeleportDistance, rate(speed) * (seconds + AntiCheat.TeleportLag + stale) + AntiCheat.SlackStuds)
end

-- AntiCheat2212 ------------------------------------------------------------------------------------

-- Le contrôle laisse passer ou ignore, sans sanction : une ligne au plus toutes les 5 s par joueur.
local DOUBT_INTERVAL = 5
local function noteDoubt(player: Player, text: string, now: number)
	local last = doubtAt[player]
	if last == nil or now - last >= DOUBT_INTERVAL then
		doubtAt[player] = now
		warn(`[AntiCheatService] {player.Name} : {text} (aucune sanction)`)
	end
end

-- Compte la distance permise jusqu'à maintenant (vitesse autorisée `speed`), avec un relevé par seconde.
local SAMPLE_INTERVAL = 1
local function spend(track: Track, speed: number, now: number)
	track.Budget += rate(math.max(speed, track.BudgetSpeed)) * math.max(now - track.BudgetAt, 0)
	track.BudgetAt = now
	track.BudgetSpeed = speed
	local samples = track.Samples
	local newest = samples[#samples]
	if newest == nil or now - newest.At >= SAMPLE_INTERVAL then
		table.insert(samples, { At = now, Budget = track.Budget, Position = track.LastPos })
		while now - samples[1].At > AntiCheat.HistorySeconds do
			table.remove(samples, 1)
		end
	end
end

-- Dernier relevé fait à `at` ou avant (à défaut, le plus ancien).
local function sampleAt(track: Track, at: number): Sample?
	local samples = track.Samples
	for i = #samples, 1, -1 do
		if samples[i].At <= at then
			return samples[i]
		end
	end
	return samples[1]
end

-- Distance qu'un joueur honnête a pu parcourir depuis `since` : la plus grande de sa vitesse actuelle × temps et de la somme
-- de ses vitesses autorisées, plus les marges de toujours (TeleportLag, SlackStuds).
local function walkable(track: Track, speed: number, since: number, now: number): number
	local distance = rate(speed) * math.max(now - since, 0)
	local sample = sampleAt(track, since)
	if sample then
		distance = math.max(distance, track.Budget - sample.Budget)
	end
	return distance + rate(speed) * AntiCheat.TeleportLag + AntiCheat.SlackStuds
end

-- Pendant un Allow : `position` est-elle atteignable depuis le départ ou l'arrivée d'un déplacement récent ? Dans le
-- doute (apparition, départ ou arrivée inconnus, aucun déplacement ouvert), oui.
local function plausible(player: Player, track: Track, position: Vector3, speed: number, now: number): boolean
	local spawning = spawnUntil[player]
	if spawning ~= nil and now < spawning then
		return true
	end
	local open = false
	for _, move in movesOf(player) do
		-- Fenêtre finie mais arrivée peut-être en retard (LateArrival) : ses deux bouts comptent encore, sans ouvrir la fenêtre.
		if now < move.Until + AntiCheat.LateArrival then
			local origin, destination = move.Origin, move.Destination
			if origin == nil or destination == nil then
				return true
			end
			open = open or now < move.Until
			local reach = math.max(AntiCheat.TeleportDistance, walkable(track, speed, move.At, now)) + rate(speed) * move.Stale + move.Push
			if flat(position - origin).Magnitude <= reach or flat(position - destination).Magnitude <= reach then
				return true
			end
		end
	end
	return not open
end

-- Note un déplacement du code qui commence maintenant (Allow).
local function recordMove(player: Player, root: BasePart?, seconds: number, now: number)
	local list = serverMoves[player]
	if list == nil then
		list = {}
		serverMoves[player] = list
	end
	while list[1] ~= nil and now - list[1].At > AntiCheat.HistorySeconds do
		table.remove(list, 1)
	end
	local track = tracks[player]
	local raw = if root then root.Position else nil
	local origin = raw
	if raw and track and track.Root == root and track.LastPos then
		-- Le départ compté est une position que le contrôle accepterait : sinon la distance excusée serait celle d'un joueur
		-- qui n'a pas le droit d'être là.
		local allowedTo = allowUntil[player]
		local speed = ownSpeed(track, now)
		local fine = isFiniteVector(raw)
			and (if allowedTo ~= nil and now < allowedTo
				then plausible(player, track, raw, speed, now)
				else flat(raw - track.LastPos).Magnitude <= teleportReach(speed, math.max(now - track.LastAt, 0), track.Stale))
		if not fine then
			origin = track.LastPos
		end
	elseif raw and not isFiniteVector(raw) then
		origin = nil
	end
	local move: ServerMove = {
		At = now,
		Until = now + settleOf(player, seconds + AntiCheat.AllowSettle),
		Origin = origin,
		Destination = nil,
		Push = if seconds > 0 then math.min(seconds * AntiCheat.PushSpeedMax + AntiCheat.PushSlack, AntiCheat.PushReachMax) else 0,
		Stale = if track then track.Stale else 0,
		Used = false,
	}
	table.insert(list, move)
	if root == nil then
		return
	end
	task.defer(function()
		if root.Parent == nil then
			return
		end
		-- Un autre déplacement dans la même image : l'arrivée de celui-ci est le départ du suivant.
		local index = table.find(list, move)
		local after = if index then list[index + 1] else nil
		local position = if after and after.Origin then after.Origin else root.Position
		if not isFiniteVector(position) or (raw and isFiniteVector(raw) and (position - raw).Magnitude < STILL) then
			move.Destination = origin -- pas de déplacement instantané (poussée)
		else
			move.Destination = position
		end
	end)
end

-- Distance que le serveur a fait faire au joueur depuis `since` ; nil : inconnue.
local function movedByServer(player: Player, since: number): number?
	local total = 0
	for _, move in movesOf(player) do
		if move.At >= since then
			local origin, destination = move.Origin, move.Destination
			if origin == nil or destination == nil then
				return nil
			end
			total += flat(destination - origin).Magnitude + move.Push
		end
	end
	return total
end

-- Un vrai saut fait par le serveur il y a peu (AntiCheat.LateArrival), pas encore utilisé, va-t-il des environs de `start` aux
-- environs de `finish` ? Pour une suite de déplacements rapprochés aussi : le client peut être encore au départ du premier
-- quand il reçoit l'arrivée du dernier. « Environs » : ce qu'on a pu marcher depuis (il peut avoir déjà repris sa course quand
-- sa position parvient au serveur). Renvoie le premier déplacement de la suite, ou nil.
local function recentJump(player: Player, track: Track, start: Vector3, finish: Vector3, speed: number, threshold: number, now: number, oldest: number?): number?
	local list = serverMoves[player]
	local allowedTo = allowUntil[player]
	if list == nil or allowedTo == nil or now > allowedTo + AntiCheat.LateArrival then
		return nil
	end
	local first = #list + 1
	while first > 1 do
		local move, after = list[first - 1], list[first]
		if move.Used or (oldest and move.At < oldest) or (after ~= nil and move.Until + AntiCheat.LateArrival < after.At) then
			break
		end
		first -= 1
	end
	local function near(point: Vector3, target: Vector3, move: ServerMove): boolean
		return flat(point - target).Magnitude <= math.max(threshold, walkable(track, speed, move.At, now) + rate(speed) * move.Stale)
	end
	for j = #list, first, -1 do
		local destination = list[j].Destination
		if destination and flat(finish - destination).Magnitude <= threshold then
			for i = j, first, -1 do
				local origin = list[i].Origin
				if origin
					and flat(destination - origin).Magnitude > AntiCheat.TeleportDistance -- un vrai saut, pas un petit placement
					and near(start, origin, list[i])
				then
					return first
				end
			end
		end
	end
	return nil
end

-- Arrivée en retard d'un déplacement du code (AntiCheat.LateArrival) : true si le dernier Allow était un
-- vrai saut (plus long que `threshold`, le seuil du téléport de ce contrôle), que le serveur voyait
-- encore le joueur autour de son point de départ (`last`, positions d'avant) et que `position` tombe à
-- `threshold` au plus de sa destination. Ne sert qu'une fois par Allow.
local function lateArrival(player: Player, last: Vector3, position: Vector3, speed: number, threshold: number, now: number): boolean
	local move = codeMoves[player]
	local allowedTo = allowUntil[player]
	if move == nil or allowedTo == nil or now > allowedTo + AntiCheat.LateArrival then
		return false
	end
	local origin, destination = move.Origin, move.Destination
	if origin == nil or destination == nil or flat(destination - origin).Magnitude <= threshold then
		return false
	end
	local aroundOrigin = flat(last - origin).Magnitude <= teleportReach(speed, math.max(now - move.At, 0), 0)
	if not aroundOrigin or flat(position - destination).Magnitude > threshold then
		return false
	end
	codeMoves[player] = nil
	return true
end

-- Temps figé par le réseau après un contrôle de `dt` s où la position a bougé de `moved` studs (AntiCheat.StaleSpeed).
-- AntiCheat2212 (`strict`) : une position qui n'a pas bougé du tout compte même sans vitesse : un joueur qui part juste avant
-- un trou du réseau n'a encore montré aucune vitesse, et son retour passait pour un téléport. Le temps figé ne permet jamais
-- plus que la marche pendant ce temps. Après un serveur figé (contrôle de plus d'une seconde), le temps pas encore utilisé
-- compte aussi : la position lue peut dater d'avant.
local function staleAfter(track: Track, moved: number, dt: number, r: number, strict: boolean): number
	if strict then
		if moved < STILL then
			-- Sans vitesse vue, à l'arrêt ou réseau coupé juste avant le départ de sa course : compté, mais bien moins longtemps.
			local seen = flat(track.Root.AssemblyLinearVelocity).Magnitude
			local running = isFinite(seen) and seen >= AntiCheat.StaleSpeed
			return math.min(track.Stale + dt, if running then AntiCheat.StaleMax else math.max(track.Stale, AntiCheat.IdleStaleMax))
		elseif dt > 1 then
			return math.clamp(dt - moved / r, 0, AntiCheat.StaleMax)
		end
		return 0
	end
	local velocity = flat(track.Root.AssemblyLinearVelocity).Magnitude
	if moved < STILL and isFinite(velocity) and velocity >= AntiCheat.StaleSpeed then
		return math.min(track.Stale + dt, AntiCheat.StaleMax)
	end
	return 0
end

-- Un contrôle (voir l'en-tête). Renvoie nil (rien), "Anomaly" (une anomalie, pas encore une
-- détection), "Teleport", "Speed" ou "Fly", et le détail pour la sortie.
local function evaluate(player: Player, track: Track, position: Vector3, speed: number, now: number, strict: boolean): (string?, string)
	local last = track.LastPos
	local allowedTo = allowUntil[player]
	track.Refused = false
	if last == nil or (allowedTo ~= nil and now < allowedTo) then
		if strict and last ~= nil and not plausible(player, track, position, speed, now) then
			track.Refused = true
			noteDoubt(player, `position à {fmt(flat(position - last).Magnitude, 0)} studs, hors du déplacement du code ({allowReason[player]}) : ignorée`, now)
			return nil, ""
		end
		-- AntiCheat2212 : un réseau figé pendant la fenêtre compte encore après elle (sinon la position qui revient d'un coup
		-- juste après la fin d'un Allow passait pour un téléport).
		local frozen = 0
		if strict and last ~= nil then
			frozen = staleAfter(track, flat(position - last).Magnitude, math.max(now - track.LastAt, 0), rate(speed), strict)
		end
		rebase(track, position, now, fullCredit(speed))
		track.Stale = frozen
		onGround(track, position) -- point du retour après un vol, même pendant un déplacement du code
		return nil, ""
	end
	-- Retenue après un retour en arrière : jusqu'à ce que le client l'ait reçu, il envoie encore ses
	-- positions d'avant. Une position qu'on peut atteindre depuis le point du retour devient le point de
	-- départ du contrôle suivant, sans être contrôlée ; les autres sont ignorées. Après HoldUntil, tout
	-- est contrôlé : un client toujours loin du point (retour refusé, nouveau téléport) est de nouveau
	-- détecté, et la dernière position valide reste le point du retour.
	local hold = track.Hold
	if hold ~= nil then
		if now < track.HoldUntil then
			if flat(position - hold).Magnitude <= teleportReach(speed, now - track.HoldAt, 0) then
				track.LastPos = position
				track.LastAt = now
			end
			return nil, ""
		end
		track.Hold = nil
	end
	local dt = math.max(now - track.LastAt, 0)
	local moved = flat(position - last).Magnitude
	local r = rate(speed)
	local stale = track.Stale
	local cap = r * (AntiCheat.BurstSeconds + stale) + AntiCheat.SlackStuds
	local available = math.min(track.Credit, cap) + r * dt
	local threshold = teleportReach(speed, dt, stale)

	-- AntiCheat2212 : le client n'a pas encore reçu le déplacement du code (réseau arrêté pendant toute la fenêtre) : une
	-- position encore du côté du départ est ignorée, comme pendant la fenêtre ; StaleMax s au plus après le déplacement.
	local jump: number? = nil
	local early = false
	if strict and moved > available then
		-- S'approche-t-il de l'arrivée la plus récente (il vient de la recevoir) ou s'en éloigne-t-il (pas encore reçue) ?
		local moves = serverMoves[player]
		local newest = if moves and #moves > 0 then moves[#moves] else nil
		local latest = if newest then newest.Destination else nil
		if newest and latest and flat(position - latest).Magnitude > flat(last - latest).Magnitude then
			-- Seulement s'il n'a pas bougé de l'arrivée depuis, et le temps d'un trou de réseau (StaleMax) après le déplacement.
			early = moved > threshold
				and flat(last - latest).Magnitude < STILL
				-- Un trou de réseau ne cache que les déplacements faits pendant lui : aucun plus ancien que StaleMax.
				and recentJump(player, track, position, last, speed, threshold, now, now - AntiCheat.StaleMax) ~= nil
		else
			jump = recentJump(player, track, last, position, speed, threshold, now)
		end
	end
	if early then
		track.Refused = true
		noteDoubt(player, `position à {fmt(moved, 0)} studs, encore au départ du déplacement du code ({allowReason[player]}) : ignorée`, now)
		return nil, ""
	end

	-- Un déplacement du code arrivé en retard chez le client n'est ni un téléport ni une anomalie.
	if moved > available and (if strict then jump ~= nil else lateArrival(player, last, position, speed, threshold, now)) then
		if jump then
			for _, move in movesOf(player) do
				move.Used = true -- ne sert qu'une fois
			end
		end
		if IS_STUDIO then
			print(`[AntiCheatService] {player.Name} : arrivée en retard d'un déplacement du code ({fmt(moved, 0)} studs, {allowReason[player]}), acceptée`)
		end
		rebase(track, position, now, fullCredit(speed))
		return nil, ""
	end

	track.Stale = staleAfter(track, moved, dt, r, strict)
	track.LastPos = position
	track.LastAt = now

	if moved > threshold then
		track.Credit = 0
		return "Teleport",
			`téléport de {fmt(moved, 0)} studs en {fmt(dt, 2)} s (seuil {fmt(threshold, 0)}, vitesse autorisée {fmt(speed, 1)})`
	end
	if moved > available then
		track.Credit = 0
		local anomalies = track.Anomalies
		local i = 1
		while i <= #anomalies do
			if now - anomalies[i] > AntiCheat.AnomalyWindow then
				table.remove(anomalies, i)
			else
				i += 1
			end
		end
		table.insert(anomalies, now)
		local detail = `{fmt(moved, 1)} studs en {fmt(dt, 2)} s (permis {fmt(available, 1)}, vitesse autorisée {fmt(speed, 1)})`
		if #anomalies >= AntiCheat.MaxAnomalies then
			table.clear(anomalies)
			return "Speed", `trop rapide : {AntiCheat.MaxAnomalies} anomalies en {AntiCheat.AnomalyWindow} s, la dernière {detail}`
		end
		return "Anomaly", `anomalie de vitesse {#anomalies}/{AntiCheat.MaxAnomalies} : {detail}`
	end
	track.Credit = available - moved
	if strict and stale > 0 and moved >= STILL then
		-- Le temps figé cache un excès pendant le rattrapage : le point du retour n'avance pas avec lui (aucun effet sur la détection).
		track.FullHold = now + AntiCheat.BurstSeconds
	end
	track.LastValid = position
	if track.Credit >= r * AntiCheat.BurstSeconds and now >= track.FullHold then
		track.LastFull = position -- réserve (presque) pleine : rien d'emprunté jusqu'ici
	end
	local flying = airborne(track, position, (position - last).Magnitude, dt, now)
	if flying then
		return "Fly", flying
	end
	return nil, ""
end

-- Dernière autorisation, pour la ligne d'une détection (aide à repérer un Allow trop court).
local function lastAllowText(player: Player, now: number): string
	local reason = allowReason[player]
	local untilAt = allowUntil[player]
	if reason == nil or untilAt == nil then
		return ""
	end
	return ` ; dernière autorisation : {reason}, finie il y a {fmt(math.max(now - untilAt, 0), 1)} s`
end

-- Remet le personnage à `target` (position de son HumanoidRootPart), vitesse nulle, puis la retenue de RollbackGrace s.
-- `broken` : son CFrame actuel n'est pas fini, rien n'en est lu (l'assemblage suit la racine).
local function restore(player: Player, track: Track, target: Vector3, credit: number, now: number, broken: boolean?)
	local character = track.Character
	local root = track.Root
	if broken then
		root.CFrame = CFrame.new(target)
	else
		local frame = CFrame.new(target) * root.CFrame.Rotation
		-- Le pivot d'un personnage standard est son HumanoidRootPart ; le décalage couvre les autres cas.
		character:PivotTo(frame * root.CFrame:ToObjectSpace(character:GetPivot()))
	end
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	rebase(track, target, now, credit)
	track.Hold = target
	track.HoldAt = now
	track.HoldUntil = now + settleOf(player, AntiCheat.RollbackGrace)
end

-- Retour en arrière (sanction) : après un téléport, à la dernière position valide (le contrôle
-- d'avant) ; après un excès de vitesse, là où il a commencé (dernier contrôle réserve pleine), réserve
-- vide : continuer à tricher le ramène au même point ; après un vol, au dernier point au sol. Puis la
-- retenue de RollbackGrace s (evaluate).
local function rollback(player: Player, track: Track, kind: Kind, now: number)
	local target = if kind == "Speed"
		then track.LastFull or track.LastValid
		elseif kind == "Fly" then track.LastGround or track.LastValid
		else track.LastValid
	local character = track.Character
	local root = track.Root
	if target == nil or character.Parent == nil or root.Parent == nil then
		return
	end
	restore(player, track, target, if kind == "Speed" then 0 else fullCredit(ownSpeed(track, now)), now)
end

local function detect(player: Player, track: Track, kind: Kind, detail: string, now: number): boolean
	local count = (strikes[player.UserId] or 0) + 1
	strikes[player.UserId] = count
	if player.Parent == Players then
		player:SetAttribute(AntiCheat.StrikesAttribute, count)
	end
	local carrying = isCarrying(player)
	local sanctioned = sanctionsActive()
	local detection: Detection = {
		At = os.time(),
		UserId = player.UserId,
		Name = player.Name,
		Kind = kind,
		Detail = detail,
		Carrying = carrying,
		Sanctioned = sanctioned,
		Strikes = count,
	}
	table.freeze(detection :: any) -- partagée par le journal et les écouteurs : lue, jamais modifiée
	table.insert(journal, detection)
	while #journal > AntiCheat.LogSize do
		table.remove(journal, 1)
	end

	local context = `({count}e détection de {player.Name} sur ce serveur{lastAllowText(player, now)})`
	if sanctioned then
		local where = if kind == "Speed"
			then "là où l'excès a commencé"
			elseif kind == "Fly" then "au dernier point au sol"
			else "à la dernière position valide"
		local what = if carrying then "portage rendu et retour" else "retour"
		warn(`[AntiCheatService] {player.Name} : {detail} : {what} {where} {context}`)
		if carrying then
			local ok, err = pcall(CarryService.ReportAnomaly, player, detail)
			if not ok then
				warn(`[AntiCheatService] CarryService.ReportAnomaly({player.Name}) : {err}`)
			end
		end
		rollback(player, track, kind, now)
	else
		warn(
			`[AntiCheatService] {player.Name} : {detail} : Studio, détection seule (workspace:SetAttribute("{AntiCheat.StrictAttribute}", true) pour sanctionner) {context}`
		)
		rebase(track, track.Root.Position, now, fullCredit(ownSpeed(track, now)))
	end
	for _, listener in table.clone(listeners) do
		task.spawn(listener, player, detection)
	end
	return sanctioned
end

-- Filet de chute (voir l'en-tête) : interrupteur de la PROD, ou celui du jeu DEV (Config/ProductIds.IsDev) ; lu seulement
-- quand le joueur est déjà sous la limite.
local function fallNetOn(): boolean
	if Features.FallSafetyNet == true then
		return true
	end
	if Features.FallSafetyNetDev ~= true then
		return false
	end
	local ok, dev = pcall(function(): any
		return (require(Shared.Config.ProductIds) :: any).IsDev
	end)
	return ok and dev == true
end

-- Joueur sous la limite : true s'il a été remis à son dernier point au sol (pas de contrôle de vitesse pour ce tour).
local function recoverFall(player: Player, track: Track, position: Vector3, now: number): boolean
	local allowedTo = allowUntil[player]
	if not fallNetOn() or track.Humanoid.Health <= 0 or (allowedTo ~= nil and now < allowedTo) then
		return false
	end
	if track.Hold ~= nil and now < track.HoldUntil then
		return true -- retour tout juste fait : le client envoie encore sa position d'avant (une ligne par chute)
	end
	local target = track.LastGround or track.LastValid
	if target == nil or target.Y < AntiCheat.FallMinY - AntiCheat.FallMargin then
		if track.FallLogged then
			return false
		end
		track.FallLogged = true
		warn(`[AntiCheatService] chute de {player.Name} en ({fmt(position.X, 0)}, {fmt(position.Y, 0)}, {fmt(position.Z, 0)}) : aucun point sûr connu, laissé tel quel`)
		return false
	end
	warn(`[AntiCheatService] chute de {player.Name} en ({fmt(position.X, 0)}, {fmt(position.Y, 0)}, {fmt(position.Z, 0)}) : remis au dernier point au sol ({fmt(target.X, 0)}, {fmt(target.Y, 0)}, {fmt(target.Z, 0)})`)
	track.FallLogged = true
	restore(player, track, target, fullCredit(ownSpeed(track, now)), now)
	return true
end

-- AntiCheat2212 : position non finie. Rien n'est enregistré (le contrôle reprend depuis la dernière position acceptée) ; si
-- elle dure, le personnage est remis à sa dernière position valide, avec ce qu'il porte, sans détection.
local function invalidPosition(player: Player, track: Track, now: number)
	local since = track.InvalidSince
	if since == nil then
		track.InvalidSince = now
		track.InvalidCount = 1
		return
	end
	track.InvalidCount += 1
	local allowedTo = allowUntil[player]
	if
		now - since < AntiCheat.InvalidSeconds
		or track.InvalidCount < AntiCheat.InvalidChecks
		or (allowedTo ~= nil and now < allowedTo)
	then
		return
	end
	local target = track.LastValid or track.LastGround
	if target == nil then
		noteDoubt(player, "position invalide, aucun point sûr connu : laissé tel quel", now)
		return
	end
	warn(`[AntiCheatService] {player.Name} : position invalide depuis {fmt(now - since, 1)} s : remis à sa dernière position valide (aucune sanction)`)
	restore(player, track, target, fullCredit(ownSpeed(track, now)), now, true)
	track.InvalidSince = now -- toujours invalide : nouvel essai dans InvalidSeconds s
	track.InvalidCount = 1
end

-- Contrôle de `player` maintenant ; true si une sanction vient d'être appliquée.
local function checkPlayer(player: Player, track: Track, list: { Pusher }, now: number): boolean
	if track.Dead or track.Root.Parent == nil or not track.Character:IsDescendantOf(Workspace) then
		track.LastPos = nil -- repris de là où il réapparaît
		track.InvalidSince = nil
		track.Refused = false
		return false
	end
	local position = track.Root.Position
	local strict = refined()
	if strict and not isFiniteVector(position) then
		invalidPosition(player, track, now)
		return false
	end
	track.InvalidSince = nil
	if position.Y >= AntiCheat.FallMinY - AntiCheat.FallMargin then
		track.FallLogged = false
	elseif recoverFall(player, track, position, now) then
		return false
	end
	local speed = allowedSpeed(player, track, position, list, now)
	if strict then
		spend(track, speed, now)
	end
	local outcome, detail = evaluate(player, track, position, speed, now, strict)
	if outcome == "Teleport" or outcome == "Speed" or outcome == "Fly" then
		return detect(player, track, outcome :: Kind, detail, now)
	elseif outcome == "Anomaly" and IS_STUDIO then
		print(`[AntiCheatService] {player.Name} : {detail}`)
	end
	return false
end

local function step()
	local now = os.clock()
	local list = pushers(now)
	refreshGroundFilter()
	for player, track in table.clone(tracks) do
		if tracks[player] == track then
			checkPlayer(player, track, list, now)
		end
	end
end

-- Suivi des personnages ---------------------------------------------------------------------------

local function untrack(player: Player)
	local track = tracks[player]
	if track == nil then
		return
	end
	tracks[player] = nil
	for _, connection in track.Connections do
		connection:Disconnect()
	end
end

local function watch(player: Player, character: Model)
	local rootInstance = character:WaitForChild("HumanoidRootPart", CHARACTER_WAIT)
	local found = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", CHARACTER_WAIT)
	if rootInstance == nil or not rootInstance:IsA("BasePart") or found == nil or not found:IsA("Humanoid") then
		return
	end
	if player.Character ~= character or player.Parent ~= Players then
		return
	end
	local root = rootInstance :: BasePart
	local humanoid = found :: Humanoid
	untrack(player)
	local track: Track = {
		Character = character,
		Root = root,
		Humanoid = humanoid,
		LastPos = nil,
		LastAt = os.clock(),
		LastValid = nil,
		LastFull = nil,
		Hold = nil,
		HoldAt = 0,
		HoldUntil = 0,
		Credit = 0,
		Stale = 0,
		Anomalies = {},
		AirSince = nil,
		AirY = 0,
		AirPaused = 0,
		LastGround = nil,
		Speed = humanoid.WalkSpeed,
		Marks = {},
		Dead = humanoid.Health <= 0,
		FallLogged = false,
		Budget = 0,
		BudgetAt = os.clock(),
		BudgetSpeed = 0,
		Samples = {},
		InvalidSince = nil,
		InvalidCount = 0,
		Refused = false,
		FullHold = 0,
		Connections = {},
	}
	tracks[player] = track
	table.insert(
		track.Connections,
		humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			local speed = humanoid.WalkSpeed
			if speed ~= track.Speed then
				table.insert(track.Marks, { Speed = track.Speed, Until = os.clock() + AntiCheat.SpeedMemory })
				track.Speed = speed
			end
		end)
	)
	table.insert(
		track.Connections,
		humanoid.Died:Connect(function()
			track.Dead = true
		end)
	)
end

local function onCharacterAdded(player: Player, character: Model)
	untrack(player)
	serverMoves[player] = nil -- ceux du personnage d'avant (un portage ne survit pas à la mort)
	spawnUntil[player] = os.clock() + settleOf(player, AntiCheat.SpawnGrace)
	-- Apparition (réapparition comprise) : le personnage arrive au point d'apparition, puis PlotService
	-- le pose sur sa parcelle (avec son propre Allow).
	extend(player, os.clock() + settleOf(player, AntiCheat.SpawnGrace), "apparition du personnage")
	task.spawn(watch, player, character)
end

local function onPlayerAdded(player: Player)
	player.CharacterAdded:Connect(function(character: Model)
		onCharacterAdded(player, character)
	end)
	player.CharacterRemoving:Connect(function(character: Model)
		local track = tracks[player]
		if track and track.Character == character then
			untrack(player)
		end
	end)
	local character = player.Character
	if character then
		onCharacterAdded(player, character)
	end
end

local function onPlayerRemoving(player: Player)
	untrack(player)
	allowUntil[player] = nil
	allowReason[player] = nil
	lastAllowAt[player] = nil
	codeMoves[player] = nil
	serverMoves[player] = nil
	spawnUntil[player] = nil
	doubtAt[player] = nil
	-- strikes[UserId] reste : un tricheur qui revient sur ce serveur garde ses récidives.
end

-- API ------------------------------------------------------------------------------------------------

function AntiCheatService.Allow(player: Player, seconds: number, reason: string)
	if not ENABLED then
		return
	end
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		warn(debug.traceback(`[AntiCheatService] Allow : joueur invalide ({player})`, 2))
		return
	end
	if not isFinite(seconds) or seconds < 0 then
		warn(debug.traceback(`[AntiCheatService] Allow({player.Name}) : durée invalide ({seconds})`, 2))
		return
	end
	local text = if type(reason) == "string" and reason ~= "" then reason else "raison inconnue"
	local now = os.clock()
	lastAllowAt[player] = now
	local characterNow = player.Character
	local rootNow = characterNow and characterNow:FindFirstChild("HumanoidRootPart")
	if refined() then -- AntiCheat2212 ; lu avant l'ouverture de la fenêtre ; une erreur n'arrête jamais un déplacement du code
		local ok, err = pcall(recordMove :: any, player, if rootNow and rootNow:IsA("BasePart") then rootNow else nil, seconds, now)
		if not ok then
			warn(`[AntiCheatService] déplacement du code non noté : {err}`)
		end
	end
	extend(player, now + settleOf(player, seconds + AntiCheat.AllowSettle), text)
	-- Départ maintenant ; destination lue juste après le déplacement (PivotTo du même fil, juste après).
	-- Lu sur le personnage (son suivi peut ne pas exister encore, juste après l'apparition).
	local character = player.Character
	local found = character and character:FindFirstChild("HumanoidRootPart")
	local root: BasePart? = if found and found:IsA("BasePart") then found else nil
	local move: CodeMove = { At = now, Origin = if root then root.Position else nil, Destination = nil }
	codeMoves[player] = move
	if root then
		task.defer(function()
			if codeMoves[player] == move and root.Parent ~= nil then
				move.Destination = root.Position
			end
		end)
	end
end

function AntiCheatService.Verify(player: Player, from: Vector3?, since: number?): boolean
	if not ENABLED then
		return true
	end
	local track = tracks[player]
	if track == nil then
		return true
	end
	local now = os.clock()
	local list = pushers(now)
	refreshGroundFilter()
	if checkPlayer(player, track, list, now) then
		return false
	end
	-- AntiCheat2212 : position invalide, ou ignorée pendant un déplacement du code : action refusée, rien n'est retiré.
	if track.InvalidSince ~= nil or (track.Refused and sanctionsActive()) then
		return false
	end
	-- Trajet entier, en ligne droite, depuis `from` (à os.clock() `since`) : un speed hack sur un trajet
	-- court (entre deux boutiques) arrive avant la 3e anomalie. Rien si le code l'a déplacé entre-temps.
	if typeof(from) ~= "Vector3" or not isFinite(since) or track.Dead or track.LastPos == nil then
		return true
	end
	local start = since :: number
	-- Seul un déplacement du code fait APRÈS la prise excuse le trajet : une fenêtre Allow ouverte avant
	-- (tapis, réapparition) laissait sinon téléporter au magasin puis en zone safe (audit du 2026-11-10).
	local movedAt = lastAllowAt[player]
	local strict = refined()
	if not strict and movedAt ~= nil and movedAt >= start then
		return true
	end
	local position = track.Root.Position
	local speed = allowedSpeed(player, track, position, list, now)
	local elapsed = math.max(now - start, 0)
	local origin = from :: Vector3
	local limit = rate(speed) * (elapsed + AntiCheat.TeleportLag) + AntiCheat.SlackStuds
	if strict then
		-- 22/12 : seule la distance faite par le serveur est excusée ; le reste se compare aux vitesses de tout le trajet.
		if not isFiniteVector(origin) then
			local sample = sampleAt(track, start)
			local known = if sample then sample.Position else nil
			if known == nil then
				noteDoubt(player, "point de départ du trajet invalide : trajet non contrôlé", now)
				return true
			end
			origin = known
		end
		local excused = movedByServer(player, start)
		if excused == nil then
			noteDoubt(player, `déplacement du code de distance inconnue ({allowReason[player]}) : trajet non contrôlé`, now)
			return true
		end
		limit = walkable(track, speed, start, now) + excused
	end
	local distance = flat(position - origin).Magnitude
	if distance <= limit then
		return true
	end
	local detail = `trajet de {fmt(distance, 0)} studs en {fmt(elapsed, 1)} s (permis {fmt(limit, 0)}, vitesse autorisée {fmt(speed, 1)})`
	return not detect(player, track, "Speed", detail, now)
end

function AntiCheatService.GetStrikes(player: Player): number
	return strikes[player.UserId] or 0
end

function AntiCheatService.GetLog(): { Detection }
	return table.clone(journal)
end

function AntiCheatService.OnDetection(listener: DetectionListener): () -> ()
	table.insert(listeners, listener)
	return function()
		local index = table.find(listeners, listener)
		if index then
			table.remove(listeners, index)
		end
	end
end

function AntiCheatService.Init()
	if not ENABLED then
		print("[AntiCheatService] coupé (Features.AntiCheat = false) : aucun contrôle des déplacements")
		return
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < AntiCheat.CheckInterval then
			return
		end
		elapsed = 0
		step()
	end)
	if IS_STUDIO then
		local function mode(): string
			return if sanctionsActive()
				then "sanctions actives (AntiCheatStrict)"
				else `détection et ligne seulement (workspace:SetAttribute("{AntiCheat.StrictAttribute}", true) pour les sanctions)`
		end
		print(`[AntiCheatService] contrôle des déplacements toutes les {AntiCheat.CheckInterval} s ; Studio : {mode()}`)
		Workspace:GetAttributeChangedSignal(AntiCheat.StrictAttribute):Connect(function()
			print(`[AntiCheatService] Studio : {mode()}`)
		end)
	end
end

return AntiCheatService

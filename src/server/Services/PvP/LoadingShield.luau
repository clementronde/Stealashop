--!strict
-- PvP/LoadingShield (Cantin 18/12 : « tant que la personne n'a pas passé l'étape de chargement, n'est pas arrivée à 100 %, on
-- ne peut pas la voler […] à partir du moment où c'est à 100 %, tout apparaît pour tout le monde ») : la boutique d'un joueur
-- qui charge est cachée et intouchable. Module d'aide, dans un sous-dossier de Services : le Loader ne le charge pas comme
-- un service. Il ne requiert aucun service : PvPService le tient (arrivée, signal, actions, départ) et en tire le reste
-- (porte non cassable, prises refusées, objets exposés cachés par DisplayService.SetHidden).
--
-- Interrupteur Features.ShopHiddenWhileLoading / …Dev (jeu DEV), relu à chaque appel (Config/LiveFeatures : rallumable sans
-- republier). Coupé : personne n'est protégé (comme avant) ; coupé en cours de protection, elle tombe au pas suivant (Due).
--
-- Règle (V0 du chef, 18/12) :
--   - à l'arrivée (Start), le joueur est protégé, sauf si Player.Presence est illisible (faux Roblox des bancs : rien ne
--     change pour eux, comme avant) ;
--   - la protection tombe au signal de fin de chargement (Signal : remote LoadingFinished de l'écran de chargement), accepté
--     une seule fois, pas avant PvP.LoadingShield.MinSeconds s après l'arrivée et seulement quand Player.Presence vaut
--     Connected (Roblox : le jeu est chargé sur l'appareil, publicité d'avant-partie finie) ; un signal trop tôt est
--     refusé sans rien consommer (un vrai signal plus tard passe). Cantin 25/12 (« durant le loading screen, personne peut se
--     faire braquer ») : au signal (100 %), l'écran est encore là quelques secondes ; la boutique se voit, mais reste intouchable
--     AfterSeconds s de plus ;
--   - sans signal, MaxSeconds s après la première lecture de Connected, jamais compté depuis l'arrivée : une longue pub ou un
--     téléphone lent mangeait tout le délai avant l'écran de chargement (un tricheur ne garde pas sa boutique à l'abri en ne
--     finissant jamais de charger). Jamais Connected : MaxTotalSeconds s après l'arrivée ;
--   - tout de suite à une action de jeu (Drop : coup sur une vitre, prise d'un objet, sortie de sa boutique).
--
-- API (serveur, sans yield ; `now` = os.clock()) :
--   LoadingShield.On() -> boolean
--   LoadingShield.Start(player, now) -> boolean                  protégé à partir de maintenant (une seule fois par joueur)
--   LoadingShield.Signal(player, now) -> (boolean, string)       true, "Accepted" (à montrer, encore protégé AfterSeconds s) ;
--                                                               false et la raison : "NotShielded", "TooEarly", "NotConnected"
--   LoadingShield.Drop(player) -> boolean                         true s'il était protégé (la protection tombe)
--   LoadingShield.IsShielded(player, now) -> boolean
--   LoadingShield.SeenInside(player) -> boolean  /  LoadingShield.MarkInside(player)   déjà vu dans sa boutique (sortie)
--   LoadingShield.Due(now) -> { Player }                           protections finies par le temps (ou interrupteur coupé),
--                                                               retirées : à l'appelant de tout montrer
--   LoadingShield.Pending() -> { Player }                         joueurs encore protégés (pas suivant)
--   LoadingShield.Forget(player)                                  départ
--   LoadingShield.MinSeconds() / AfterSeconds() / MaxSeconds() / MaxTotalSeconds() -> number

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadingShield = {}

local function load(name: string): any
	local ok, result = pcall(function(): any
		local module = (ReplicatedStorage :: any).Shared.Config:FindFirstChild(name)
		return if module ~= nil and module:IsA("ModuleScript") then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end
local Features: any = load("Features")
local PvP: any = load("PvP")
local ids: any = load("ProductIds")
local IN_DEV_GAME = ids ~= nil and ids.IsDev == true

-- Valeurs de repli si Config/PvP n'a pas ces lignes (faux arbre d'un banc) : celles du 18/12.
local DEFAULT_MIN = 3
local DEFAULT_AFTER = 6
local DEFAULT_MAX = 60
local DEFAULT_TOTAL = 180

type State = {
	JoinedAt: number,
	Inside: boolean,
	ConnectedAt: number?, -- première lecture de Presence Connected
	EndsAt: number?, -- signal accepté : fin de la protection
}
local states: { [Player]: State } = setmetatable({}, { __mode = "k" }) :: any

local function setting(name: string, fallback: number): number
	local block = if PvP ~= nil then PvP.LoadingShield else nil
	local value = if type(block) == "table" then block[name] else nil
	return if type(value) == "number" and value == value and value >= 0 then value else fallback
end

function LoadingShield.MinSeconds(): number
	return setting("MinSeconds", DEFAULT_MIN)
end

function LoadingShield.AfterSeconds(): number
	return setting("AfterSeconds", DEFAULT_AFTER)
end

function LoadingShield.MaxSeconds(): number
	return setting("MaxSeconds", DEFAULT_MAX)
end

function LoadingShield.MaxTotalSeconds(): number
	return setting("MaxTotalSeconds", DEFAULT_TOTAL)
end

function LoadingShield.On(): boolean
	local features = Features
	return features ~= nil
		and (features.ShopHiddenWhileLoading == true or (IN_DEV_GAME and features.ShopHiddenWhileLoadingDev == true))
end

-- Player.Presence (nil : illisible, faux Roblox d'un banc ; une erreur compte pour illisible).
local function presenceOf(player: Player): any
	local ok, value = pcall(function(): any
		return (player :: any).Presence
	end)
	return if ok then value else nil
end

-- Une seule protection par joueur et par passage sur le serveur (`started` : déjà vue, même finie).
local started: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any

function LoadingShield.Start(player: Player, now: number): boolean
	if started[player] or not LoadingShield.On() or presenceOf(player) == nil then
		return false
	end
	started[player] = true
	states[player] = { JoinedAt = now, Inside = false }
	return true
end

-- Protection finie par le temps. Lu 10 fois par seconde (Due) : c'est là que Connected est daté.
local function expired(player: Player, state: State, now: number): boolean
	local endsAt = state.EndsAt
	if endsAt ~= nil then
		return now >= endsAt
	end
	if state.ConnectedAt == nil and presenceOf(player) == (Enum :: any).PlayerPresence.Connected then
		state.ConnectedAt = now
	end
	local connectedAt = state.ConnectedAt
	if connectedAt ~= nil then
		return now - connectedAt >= LoadingShield.MaxSeconds()
	end
	return now - state.JoinedAt >= LoadingShield.MaxTotalSeconds()
end

function LoadingShield.IsShielded(player: Player, now: number): boolean
	local state = states[player]
	return state ~= nil and LoadingShield.On() and not expired(player, state, now)
end

function LoadingShield.Signal(player: Player, now: number): (boolean, string)
	local state = states[player]
	if state == nil or state.EndsAt ~= nil then
		return false, "NotShielded" -- deuxième signal, protection déjà tombée, ou jamais protégé
	end
	if now - state.JoinedAt < LoadingShield.MinSeconds() then
		return false, "TooEarly"
	end
	local presence = presenceOf(player)
	if presence ~= nil and presence ~= (Enum :: any).PlayerPresence.Connected then
		return false, "NotConnected"
	end
	state.EndsAt = now + LoadingShield.AfterSeconds()
	return true, "Accepted"
end

function LoadingShield.Drop(player: Player): boolean
	if states[player] == nil then
		return false
	end
	states[player] = nil
	return true
end

function LoadingShield.SeenInside(player: Player): boolean
	local state = states[player]
	return state ~= nil and state.Inside
end

function LoadingShield.MarkInside(player: Player)
	local state = states[player]
	if state then
		state.Inside = true
	end
end

function LoadingShield.Pending(): { Player }
	local list = {}
	for player in states do
		table.insert(list, player)
	end
	return list
end

function LoadingShield.Due(now: number): { Player }
	local due = {}
	local on = LoadingShield.On()
	for player, state in table.clone(states) do
		if not on or expired(player, state, now) then
			states[player] = nil
			table.insert(due, player)
		end
	end
	return due
end

function LoadingShield.Forget(player: Player)
	states[player] = nil
	started[player] = nil
end

return LoadingShield

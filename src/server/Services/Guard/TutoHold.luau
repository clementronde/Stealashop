--!strict
-- Guard/TutoHold (serveur ; Cantin 14/12 : « pour le tuto, il faudrait que le vigile n'attrape jamais le joueur. En gros, il
-- fait semblant […] Tu le fais juste courir jusqu'à la personne et après il lui reste tout le temps à la même distance »).
-- Module d'aide de GuardService (sous-dossier : le Loader ne le démarre pas). Interrupteur : Features.TutorialGuardNoCatch
-- (TutorialGuardNoCatchDev dans le jeu DEV et TEST), lu à chaque appel par Guard/Switch ; distance : Config/Guards.TutorialHold ;
-- retour vers la distance : celui de la poursuite V3 (Config/Chase.V3.ReturnGain et ReturnSurplusFactor).
--
-- Joueur « en tuto » : attribut TutorialStep du Player (posé par TutorialService, 0 à la fin) supérieur à 0. Seulement les
-- vigiles (de jour, kind « Day », et de nuit, « Night ») ; ni le policier ni le conducteur du camion. Ce que fait
-- GuardService pour un tel joueur, interrupteur allumé :
--   - poursuite simple (followsDistanceRule faux : ni loi V3, ni fantôme, ni interception, ni retenue du client au contact) ;
--   - à chaque image, sa vitesse = Speed(...) ci-dessous : il court jusqu'à Distance studs du joueur, puis tient cette distance ;
--   - aucune capture (poursuite, coincé, croisement, à l'arrêt) ; dans le magasin, pas de course pour l'attraper sans objet
--     (GuardStoreCatch, GuardService._StoreRunSpeed) : le trot d'avant.
-- Coupé, ou tout autre joueur : rien ne change.
--
-- API :
--   TutoHold.InTutorial(player) -> boolean     TutorialStep > 0
--   TutoHold.Applies(kind, player) -> boolean  interrupteur allumé, vigile de jour ou de nuit, joueur en tuto
--   TutoHold.Config() -> table                 { Distance (Config/Guards.TutorialHold), ReturnGain, ReturnSurplusFactor (Chase.V3) }
--   TutoHold.Speed(cfg, base, walk, gap, away) -> number
--       Vitesse du vigile (studs/s), calcul pur : fuite + ReturnGain × (écart − Distance), entre 0 et
--       max(base, (1 + ReturnSurplusFactor) × walk), le retour de la poursuite V3 (Guard/ChaseLaw : marche + ReturnGain ×
--       (écart − D), au plus ce plafond) avec la fuite réelle à la place de la marche et 0 pour plancher.
--       `base` = sa vitesse de poursuite d'avant (zone, ou vigile lent du tuto),
--       `walk` = WalkSpeed du joueur, `gap` = écart à plat (studs), `away` = part de la vitesse du joueur qui l'éloigne du
--       vigile (bornée entre 0 et walk). Plus loin que Distance : il revient (au plus le plafond) ; à Distance : la vitesse
--       à laquelle le joueur s'éloigne (l'écart ne bouge plus) ; plus près, ou joueur arrêté ou qui revient vers lui : il
--       ralentit jusqu'à s'arrêter, il n'avance jamais vers lui.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = (ReplicatedStorage :: any).Shared.Config
local Guards = require(Config.Guards) :: any
local Chase = require(Config.Chase) :: any
local Switch = require(script.Parent.Switch)

local STEP_ATTRIBUTE = "TutorialStep"

local TutoHold = {}

local function positive(value: any): boolean
	return type(value) == "number" and value > 0 and value < math.huge
end

-- Lu une fois (tables de Config gelées) : la distance du tuto et le retour de la poursuite V3.
local CONFIG = {
	Distance = if type(Guards.TutorialHold) == "table" then Guards.TutorialHold.Distance else nil,
	ReturnGain = Chase.V3.ReturnGain,
	ReturnSurplusFactor = Chase.V3.ReturnSurplusFactor,
}

function TutoHold.Config(): any
	return CONFIG
end

function TutoHold.InTutorial(player: Player): boolean
	local step = player:GetAttribute(STEP_ATTRIBUTE)
	return type(step) == "number" and step > 0
end

function TutoHold.Applies(kind: string, player: Player?): boolean
	if player == nil or (kind ~= "Day" and kind ~= "Night") then
		return false
	end
	if type(Guards.TutorialHold) ~= "table" or not Switch.On("TutorialGuardNoCatch") then
		return false
	end
	return TutoHold.InTutorial(player)
end

function TutoHold.Speed(cfg: any, base: number, walk: number, gap: number, away: number): number
	local distance = if positive(cfg.Distance) then cfg.Distance else 0
	local gain = if positive(cfg.ReturnGain) then cfg.ReturnGain else 0
	local factor = 1 + (if positive(cfg.ReturnSurplusFactor) then cfg.ReturnSurplusFactor else 0)
	local theirs = if positive(walk) then walk else 0
	local flee = if away == away then math.clamp(away, 0, theirs) else 0
	local top = math.max(if positive(base) then base else 0, theirs * factor)
	local speed = flee + gain * ((if gap == gap then gap else distance) - distance)
	return math.clamp(speed, 0, top)
end

return TutoHold

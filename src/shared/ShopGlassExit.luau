--!strict
-- ShopGlassExit (Cantin, 11/12, jeu public ; Features.ShopGlassExitThrough / …Dev) : la vitre revenue d'une boutique de
-- joueur (porte PlotDoor/Window intacte) se traverse de l'intérieur vers l'extérieur seulement.
--
-- Règle : un non-propriétaire qui est DANS la boutique (Shared/ShopInside, et derrière le plan de la vitre de la porte)
-- peut la traverser pour sortir ; il garde ce droit tant qu'il sort (moins de ExitMargin studs devant la vitre, près de
-- Bounds) ; au-delà, la vitre redevient solide pour lui et il ne peut plus revenir à travers. De dehors, rien ne change :
-- personne n'entre sans casser la porte. Vitre cassée : rien ne change (elle ne bloque déjà plus).
-- Pas de traversée, et la sortie par le serveur d'avant, quand la grille du verrou tombe : boutique verrouillée
-- (attribut LockedUntil, Config/SkillTree.Lock) pour tous, ou joueur interdit de cette boutique (RobCooldown_<PlotIndex>,
-- PvPService) pour lui seul.
--
-- Où : la collision est coupée sur le seul client du joueur qui sort (ShopGlassExitController), comme le passage du
-- propriétaire dans sa porte (PlotDoorController) : le personnage est simulé par son client, une pièce sans collision
-- chez lui le laisse passer, et rien ne change chez les autres. Le serveur (PvPService) ne téléporte plus devant la porte
-- le non-propriétaire resté dedans porte intacte (LetsWalkOut).
--
-- Calcul pur (sauf la lecture des interrupteurs et des attributs) : bancs hors Studio.
--   ShopGlassExit.On() -> boolean                       interrupteur, relu à chaque appel (rallumable sans republier)
--   ShopGlassExit.Locked(plot, now) -> boolean          verrou du propriétaire en cours (heure serveur)
--   ShopGlassExit.Banned(player, plot, now) -> boolean  joueur interdit de cette boutique (heure serveur)
--   ShopGlassExit.LetsWalkOut(plot, now) -> boolean     serveur : On() et pas verrouillée
--   ShopGlassExit.RebuildWithInside(plot, now) -> boolean
--       serveur (Cantin 12/12, Features.ShopGlassRebuildWithInside / …Dev) : la porte cassée se reconstruit à son heure
--       même avec un non-propriétaire dedans (qui garde le droit de voler tant qu'il y reste, PvPService) ; LetsWalkOut(plot, now) en plus (sinon il serait enfermé : ancienne attente)
--   ShopGlassExit.Outward(boxCf, boxSize, boundsCenter, point) -> number
--       distance signée du point au plan milieu de la vitre (boîte boxCf, boxSize ; axe mince = normale), positive du
--       côté rue (à l'opposé du centre de Bounds), négative dedans
--   ShopGlassExit.Latch(was, inside, near, outward) -> boolean
--       droit de traverser au tour suivant : dedans et derrière la vitre ; ou déjà acquis, près de Bounds et à moins de
--       ExitMargin studs devant la vitre
--   ShopGlassExit.NoReentry() -> boolean               L-823 (Features.ShopLockNoReentry / …Dev), relu à chaque appel
--   ShopGlassExit.LatchOut(was, peak, inside, near, outward) -> (boolean, number)
--       L-823 : Latch dans le sens de la sortie seulement. `peak` = plus grande distance devant la vitre depuis qu'il l'a
--       passée (0 dedans) ; le droit se perd s'il revient de plus de ReturnSlack studs vers la vitre. Renvoie le droit et
--       le nouveau `peak`.

local Config = script.Parent:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features")) :: any

local ROB_COOLDOWN_FORMAT = "RobCooldown_%d" -- sur le Player, posé par PvPService
local PLOT_INDEX_ATTRIBUTE = "PlotIndex"
local DEFAULT_LOCK_ATTRIBUTE = "LockedUntil" -- Config/SkillTree.Lock.UntilAttribute

-- Config/ProductIds et Config/SkillTree chargés s'ils sont là (comme Shared/ShopInside) ; sans eux : PROD, verrou d'avant.
local function optional(name: string): any
	local module = Config:FindFirstChild(name)
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end
local productIds = optional("ProductIds")
local isDev = productIds ~= nil and productIds.IsDev == true
local skillTree = optional("SkillTree")

local ShopGlassExit = {}

-- V0 proposé (Cantin, 11/12) : studs devant le plan de la vitre au-delà desquels le joueur est « sorti » (le personnage
-- R15 fait environ 2 studs d'épaisseur, la vitre moins d'1 : à 3 studs, plus rien ne la touche).
ShopGlassExit.ExitMargin = 3
-- V0 proposé (Cantin, 11/12) : marge autour de Bounds pour « près de la boutique » pendant la sortie.
ShopGlassExit.NearMargin = 4
-- L-823, V0 proposé (à confirmer par Cantin) : recul toléré vers la vitre pendant la sortie (petits à-coups de la
-- physique) ; au-delà, le joueur revient : le droit de traverser se perd.
ShopGlassExit.ReturnSlack = 0.5

function ShopGlassExit.On(): boolean
	return Features.ShopGlassExitThrough == true or (Features.ShopGlassExitThroughDev == true and isDev)
end

function ShopGlassExit.NoReentry(): boolean
	return Features.ShopLockNoReentry == true or (Features.ShopLockNoReentryDev == true and isDev)
end

local function numberAttribute(instance: Instance, name: string): number?
	local value = instance:GetAttribute(name)
	return if type(value) == "number" then value else nil
end

function ShopGlassExit.Locked(plot: Instance, now: number): boolean
	if skillTree ~= nil and type(skillTree.LockOn) == "function" then
		local ok, on = pcall(skillTree.LockOn)
		if ok and on == false then
			return false -- verrou éteint (Features.ShopLock) : aucun coup ignoré, aucune grille qui compte
		end
	end
	local lock = if skillTree ~= nil then skillTree.Lock else nil
	local name = if type(lock) == "table" and type(lock.UntilAttribute) == "string" then lock.UntilAttribute else DEFAULT_LOCK_ATTRIBUTE
	local untilAt = numberAttribute(plot, name)
	return untilAt ~= nil and untilAt > now
end

function ShopGlassExit.Banned(player: Player, plot: Instance, now: number): boolean
	local index = numberAttribute(plot, PLOT_INDEX_ATTRIBUTE)
	local endsAt = if index then numberAttribute(player, string.format(ROB_COOLDOWN_FORMAT, index)) else nil
	return endsAt ~= nil and endsAt > now
end

function ShopGlassExit.LetsWalkOut(plot: Instance, now: number): boolean
	return ShopGlassExit.On() and not ShopGlassExit.Locked(plot, now)
end

function ShopGlassExit.RebuildWithInside(plot: Instance, now: number): boolean
	local on = Features.ShopGlassRebuildWithInside == true or (Features.ShopGlassRebuildWithInsideDev == true and isDev)
	return on and ShopGlassExit.LetsWalkOut(plot, now)
end

function ShopGlassExit.Outward(boxCf: CFrame, boxSize: Vector3, boundsCenter: Vector3, point: Vector3): number
	-- Axe mince horizontal de la boîte = normale de la vitre (X ou Z de la boîte ; une vitre est debout).
	local p = boxCf:PointToObjectSpace(point)
	local c = boxCf:PointToObjectSpace(boundsCenter)
	local alongX = boxSize.X < boxSize.Z
	local d = if alongX then p.X else p.Z
	local inner = if alongX then c.X else c.Z
	return if inner > 0 then -d else d
end

function ShopGlassExit.Latch(was: boolean, inside: boolean, near: boolean, outward: number): boolean
	if inside and outward <= 0 then
		return true
	end
	return was and near and outward < ShopGlassExit.ExitMargin
end

-- L-823 : avec Latch, un joueur sorti mais encore à moins de ExitMargin studs pouvait revenir à travers la vitre (et
-- `inside and outward <= 0` lui redonnait le droit) : il rentrait sans casser la porte, puis, verrou fini, par la grille.
function ShopGlassExit.LatchOut(was: boolean, peak: number, inside: boolean, near: boolean, outward: number): (boolean, number)
	if was and outward > 0 then
		local top = math.max(peak, outward)
		if near and outward < ShopGlassExit.ExitMargin and outward > top - ShopGlassExit.ReturnSlack then
			return true, top
		end
		return false, 0
	end
	if was and outward <= 0 and peak >= ShopGlassExit.ReturnSlack then
		return false, 0 -- revenu à travers la vitre entre deux relevés : droit perdu (rendu au relevé suivant s'il est dedans)
	end
	if inside and outward <= 0 then
		return true, 0
	end
	return false, 0
end

return ShopGlassExit

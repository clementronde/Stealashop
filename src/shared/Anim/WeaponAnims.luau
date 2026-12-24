--!strict
-- WeaponAnims (L-1034, 24/12) : les animations d'arme du joueur local (coups Hit_*, attentes ToolIdle_*) se chargent à
-- l'équipement de l'arme, pas toutes à l'apparition du personnage. Un Animator n'accepte que 256 pistes ; au-delà, des animations
-- au hasard ne se jouent plus. Le contrat en compte plus de 300 depuis les armes des zones 7 à 12.
-- Branché par AnimationController : l'arme équipée (attribut EquippedTool, ShopService) dès l'apparition et à chaque changement,
-- l'arme en main dès qu'elle y arrive, toujours avant son premier coup. Les fichiers, eux, sont toujours téléchargés à l'arrivée
-- (AnimPlayer.preload) : une piste chargée ici est prête comme avant. Une animation demandée sans être chargée l'est à ce moment.
-- Les pistes des armes rangées restent, pour ne rien recharger, et partent de la plus ancienne à la plus récente quand l'ensemble
-- dépasse BUDGET (jamais une piste qui joue, jamais celles de l'arme équipée ni en main).
-- Interrupteur Features.WeaponAnimsOnDemand / WeaponAnimsOnDemandDev, lu à chaque apparition ; coupé : tout à l'apparition.
--
--   WeaponAnims.on() -> boolean
--   WeaponAnims.onDemand(name) -> boolean              une animation d'arme (Contract/Animations.Player), sauf l'attente d'une arme
--                                                      HoldIdle (Config/Tools), qui doit jouer dès l'image où l'arme arrive en main
--   WeaponAnims.namesOf(toolId, has) -> { string }     ce que cette arme joue : ses coups, leurs _Full, son attente corps entier ;
--                                                      `has(name)` : l'animation est livrée. L'attente haut du corps n'y est pas :
--                                                      le script Animate la charge lui-même.
--   WeaponAnims.prepare(anims, recent, toolId, has)    charge cette arme ; `recent` : les armes chargées, la dernière à la fin
--                                                      (une table neuve par personnage)

local Shared = script.Parent.Parent
local ConfigFolder = Shared:WaitForChild("Config")
local Features = require(ConfigFolder:WaitForChild("Features")) :: any
local Tools = require(ConfigFolder:WaitForChild("Tools"))
local AnimPlayer = require(script.Parent:WaitForChild("AnimPlayer"))
local HitVariants = require(script.Parent:WaitForChild("HitVariants"))

-- Pistes gardées par AnimationController, tout compris : 40 hors armes, le reste pour une dizaine d'armes. Le même Animator porte aussi
-- celles du script Animate de Roblox (une vingtaine, plus une par attente d'arme) et de l'ouverture d'un colis (12).
local BUDGET = 110
local KEPT = 2 -- l'arme équipée et l'arme en main ne partent jamais

local WeaponAnims = {}

local isDev = (function(): boolean
	local module = ConfigFolder:FindFirstChild("ProductIds")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, result = pcall(require, module :: any)
	return ok and type(result) == "table" and (result :: any).IsDev == true
end)()

function WeaponAnims.on(): boolean
	return Features.WeaponAnimsOnDemand == true or (Features.WeaponAnimsOnDemandDev == true and isDev)
end

local alwaysLoaded: { [string]: boolean } = {}
for _, tool in Tools.List do
	if tool.HoldIdle then
		alwaysLoaded[`ToolIdle_{tool.Idle}`] = true
	end
end

function WeaponAnims.onDemand(name: string): boolean
	return string.sub(name, 1, 4) == "Hit_" or (string.sub(name, 1, 9) == "ToolIdle_" and not alwaysLoaded[name])
end

function WeaponAnims.namesOf(toolId: string, has: (string) -> boolean): { string }
	local names: { string } = {}
	local tool = Tools.ById[toolId]
	if tool == nil then
		return names
	end
	local def = HitVariants.forWeapon(tool :: any, has) -- ses coups, ou ceux d'avant (L-998)
	for _, name in def.HitAnimations do
		table.insert(names, name)
		if def.FullHits then
			table.insert(names, `{name}_Full`)
		end
	end
	local full: { string } = def.HitAnimationsFull or {}
	for _, name in full do
		table.insert(names, name)
	end
	if def.FinishAnimation then
		table.insert(names, def.FinishAnimation)
	end
	if tool.Idle then
		table.insert(names, `ToolIdle_{tool.Idle}_Full`)
	end
	return names
end

local function count(anims: AnimPlayer.AnimPlayer): number
	local total = 0
	for _ in anims.tracks do
		total += 1
	end
	return total
end

function WeaponAnims.prepare(anims: AnimPlayer.AnimPlayer, recent: { string }, toolId: string, has: (string) -> boolean)
	if Tools.ById[toolId] == nil then
		return
	end
	local at = table.find(recent, toolId)
	if at then
		table.remove(recent, at)
	end
	table.insert(recent, toolId)
	for _, name in WeaponAnims.namesOf(toolId, has) do
		anims:GetTrack(name)
	end
	while count(anims) > BUDGET and #recent > KEPT do
		local used: { [string]: boolean } = {}
		for index = 2, #recent do
			for _, name in WeaponAnims.namesOf(recent[index], has) do
				used[name] = true
			end
		end
		for _, name in WeaponAnims.namesOf(recent[1], has) do
			if not used[name] and not anims:Unload(name) then
				return -- un de ses coups se termine : au prochain changement
			end
		end
		table.remove(recent, 1)
	end
end

return WeaponAnims

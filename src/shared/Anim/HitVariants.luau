--!strict
-- HitVariants (a538, L-505, Clément 27/11) : coups variés, côté client, sur le joueur local.
-- Allumé par Features.HitVariants partout, ou Features.HitVariantsDev dans le jeu DEV (Config/ProductIds.IsDev), lu à
-- chaque appel. Les séries sont dans Config/Tools (HitAnimations de chaque arme), les noms dans Contract/Animations.Player.
--
--   HitVariants.on() -> boolean
--   HitVariants.StopFade : number                      Config/AnimFeel.VariantStopFade
--   HitVariants.pick(series, last, roll?, inOrder?) -> string?   un coup de `series` tiré au hasard, jamais `last` si la série en a
--                                                       plusieurs ; nil si la série est vide. `roll(n)` rend un entier de
--                                                       1 à n (défaut : Random). `inOrder` (L-1034, Config/Tools.HitsInOrder) :
--                                                       celui qui suit `last`, le premier s'il n'y est pas.
--   HitVariants.swapOn() -> boolean                    L-562 : Features.MovingKickSwap, ou MovingKickSwapDev dans le jeu DEV
--   HitVariants.forMotion(series, moveMagnitude) -> { string }
--                                                       L-562 : la série à tirer. Perso en mouvement (moveMagnitude au-dessus
--                                                       de Config/AnimFeel.MovingKick.MoveThreshold) et swapOn() : chaque coup
--                                                       de MovingKick.Replace (Hit_Fists_Kick) remplacé par sa liste, sans
--                                                       doublon ; sinon `series` telle quelle.
--   HitVariants.forWeapon(def, has) -> def             L-998 : les coups de l'arme `def` (Config/Tools). Features.WeaponOwnAnims
--                                                       coupé, ou un de ses coups neufs pas posé (`has`) : ceux d'avant
--                                                       (Before), sans corps entier.

local Shared = script.Parent.Parent
local ConfigFolder = Shared:WaitForChild("Config")
local Features = require(ConfigFolder:WaitForChild("Features")) :: any
local AnimFeel = require(ConfigFolder:WaitForChild("AnimFeel"))

export type WeaponDef = {
	HitAnimation: string,
	HitAnimations: { string },
	HitAnimationsFull: { string }?,
	FinishAnimation: string?,
	FullHits: boolean?,
	Before: { HitAnimation: string?, HitAnimations: { string }? }?,
}

local HitVariants = {
	-- Fondu (s) d'arrêt du coup d'avant quand le suivant est un autre (Config/AnimFeel.VariantStopFade).
	StopFade = AnimFeel.VariantStopFade :: number,
}

local isDev = (function(): boolean
	local module = ConfigFolder:FindFirstChild("ProductIds")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, result = pcall(require, module :: any)
	return ok and type(result) == "table" and (result :: any).IsDev == true
end)()

local rng = Random.new()

local function defaultRoll(n: number): number
	return rng:NextInteger(1, n)
end

function HitVariants.on(): boolean
	return Features.HitVariants == true or (Features.HitVariantsDev == true and isDev)
end

function HitVariants.swapOn(): boolean
	return Features.MovingKickSwap == true or (Features.MovingKickSwapDev == true and isDev)
end

function HitVariants.forMotion(series: { string }, moveMagnitude: number): { string }
	local moving = AnimFeel.MovingKick
	if moveMagnitude <= moving.MoveThreshold or not HitVariants.swapOn() then
		return series
	end
	local replace = moving.Replace
	local out: { string } = {}
	local changed = false
	local function keep(name: string)
		if not table.find(out, name) then
			table.insert(out, name)
		end
	end
	for _, name in series do
		local swap = replace[name]
		if swap then
			changed = true
			for _, other in swap do
				keep(other)
			end
		else
			keep(name)
		end
	end
	return if changed then out else series
end

function HitVariants.forWeapon(def: WeaponDef, has: (string) -> boolean): WeaponDef
	local before = def.Before
	if before == nil then
		return def
	end
	local ready = Features.WeaponOwnAnims == true or (Features.WeaponOwnAnimsDev == true and isDev)
	if ready and before.HitAnimations then
		for _, name in def.HitAnimations do
			ready = ready and has(name)
		end
	end
	if ready then
		return def
	end
	return {
		HitAnimation = before.HitAnimation or def.HitAnimation,
		HitAnimations = before.HitAnimations or def.HitAnimations,
		HitAnimationsFull = def.HitAnimationsFull,
		FinishAnimation = def.FinishAnimation,
	}
end

function HitVariants.pick(series: { string }, last: string?, roll: ((number) -> number)?, inOrder: boolean?): string?
	local count = #series
	if count == 0 then
		return nil
	end
	local draw = roll or defaultRoll
	if count == 1 then
		return series[1]
	end
	local skip = table.find(series, last :: any)
	if inOrder then
		return series[(skip or 0) % count + 1]
	end
	if skip == nil then
		return series[draw(count)]
	end
	-- Tirage parmi les autres : un rang de 1 à count - 1, décalé d'un cran à partir du coup d'avant.
	local index = draw(count - 1)
	if index >= skip then
		index += 1
	end
	return series[index]
end

return HitVariants

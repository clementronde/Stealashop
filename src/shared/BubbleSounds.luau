--!strict
-- BubbleSounds (L-703, Clément 10/12 ; Features.BubbleSounds / BubbleSoundsDev) : les règles des sons des bulles du
-- tapis, sans Roblox (testées par un banc). Les noms et les chiffres sont dans Config/Bubbles.Sounds ; les Sound sont
-- ceux de Clément (volume et vitesse posés sur l'objet : on ne multiplie la vitesse que de la variation permise).
--
--   BubbleSounds.PopName(multiplier, bigFrom, pop, popBig) -> string   Bubble_PopBig à partir de bigFrom, sinon Bubble_Pop
--   BubbleSounds.Jitter(roll, amount) -> number                        1 ± amount (roll entre 0 et 1), jamais en dehors
--   BubbleSounds.newTicker(maxPerSecond) -> Ticker                     Ticker.Allow(now) : au plus maxPerSecond vrais par seconde

local BubbleSounds = {}

export type Ticker = {
	Allow: (self: Ticker, now: number) -> boolean,
	Reset: (self: Ticker) -> (),
	_last: number?,
	_gap: number,
}

function BubbleSounds.PopName(multiplier: number, bigFrom: number, pop: string, popBig: string): string
	if multiplier >= bigFrom then
		return popBig
	end
	return pop
end

function BubbleSounds.Jitter(roll: number, amount: number): number
	local r = math.clamp(roll, 0, 1)
	local a = math.max(amount, 0)
	return 1 + (r * 2 - 1) * a
end

local Ticker = {}
Ticker.__index = Ticker

-- Vrai si ce pop peut faire son tic : le premier, puis jamais avant 1 / maxPerSecond s après le dernier tic joué (donc au
-- (1e-6 s de tolérance : des pops à exactement 12 par seconde, sommés en flottants, ne perdent pas un tic.)
-- plus maxPerSecond tic par seconde, quelle que soit la cadence des pops : à 40 pops/s, un tic tous les 4 pops).
function Ticker.Allow(self: Ticker, now: number): boolean
	local last = self._last
	if last ~= nil and now - last < self._gap - 1e-6 then
		return false
	end
	self._last = now
	return true
end

function Ticker.Reset(self: Ticker)
	self._last = nil
end

function BubbleSounds.newTicker(maxPerSecond: number): Ticker
	local rate = if maxPerSecond > 0 then maxPerSecond else 1
	return setmetatable({ _last = nil, _gap = 1 / rate }, Ticker) :: any
end

return BubbleSounds

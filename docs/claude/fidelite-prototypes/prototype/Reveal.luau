--!strict
-- Gabarit de Clément. Démonstration du seul segment de révélation.
-- La scène et les ressources sont déjà prêtes. Aucun effet au require.
-- Les durées et la courbe illustrent le contrat, pas la v22b.
export type Result = { label: string }
export type View = {
    paint: (label: string, opacity: number) -> (),
    accent: () -> (),
    clear: () -> (),
}
export type Session = {
    step: (elapsed: number) -> boolean,
    close: () -> (),
}

local function sample(elapsed: number, reduced: boolean): number
    if reduced then return 1 end
    return math.clamp(elapsed / 0.30, 0, 1)
end

local function play(view: View, result: Result, reduced: boolean): Session
    local closed, fired = false, false
    local label = result.label
    local previous = -1
    local function close()
        if closed then return end
        closed = true
        view.clear()
    end
    local function step(elapsed: number): boolean
        if closed then return true end
        assert(elapsed >= 0 and elapsed < math.huge and elapsed >= previous,
            "elapsed must be finite, non-negative and monotonic")
        previous = elapsed
        view.paint(label, sample(elapsed, reduced))
        if not closed and not fired and elapsed >= 0.15 then
            fired = true
            view.accent()
        end
        return closed or elapsed >= 0.80
    end
    return { step = step, close = close }
end

return table.freeze({ play = play, sample = sample })

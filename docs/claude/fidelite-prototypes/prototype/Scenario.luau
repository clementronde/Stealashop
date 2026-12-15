--!strict
-- Outil de démonstration isolé. Ne jamais copier dans le client du jeu.
-- Ce lanceur utilise require relatif pour la CLI Luau uniquement.
local Reveal = require("./Reveal")
local function run(label: string, reduced: boolean)
    local view: Reveal.View = {
        paint = function(text, opacity) print(text, opacity) end,
        accent = function() print("accent") end,
        clear = function() print("fermé") end,
    }
    local session = Reveal.play(view, { label = label }, reduced)
    local ok, err = pcall(function()
        for _, t in {0, 0.10, 0.15, 0.30, 0.55, 0.80} do
            if session.step(t) then break end
        end
    end)
    session.close()
    if not ok then error(tostring(err)) end
end
run("Commun", false)
run("Or", false)
run("Grosse", false)
run("Or", true)

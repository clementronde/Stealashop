--!strict
-- Exécuter avec la CLI Luau depuis le dossier contenant Reveal.luau.
local Reveal = require("./Reveal")
local n = 0
local function check(value: boolean, desc: string)
    assert(value, desc)
    n += 1
end
local function stub()
    local s = { paints = 0, hits = 0, clears = 0, text = "", opacity = -1 }
    local v: Reveal.View = {
        paint = function(text, opacity)
            s.paints += 1
            s.text, s.opacity = text, opacity
        end,
        accent = function() s.hits += 1 end,
        clear = function() s.clears += 1 end,
    }
    return v, s
end
local va, a = stub()
local vb, b = stub()
local input = { label = "Or" }
local A = Reveal.play(va, input, false)
input.label = "Autre"
local B = Reveal.play(vb, { label = "Commun" }, true)
check(a.paints == 0 and b.paints == 0, "pas de rendu au démarrage")
check(not A.step(0) and a.opacity == 0, "début")
check(a.text == "Or", "libellé figé à la création")
check(not B.step(0) and b.opacity == 1, "mouvement réduit")
check(b.text == "Commun" and a.text == "Or", "isolation")
A.step(0.149)
check(a.hits == 0, "aucun accent anticipé")
A.step(0.15)
check(a.hits == 1 and a.opacity == 0.5, "franchissement exact")
A.step(0.15)
check(a.hits == 1 and b.hits == 0, "même instant, aucun doublon")
check(not B.step(0.50) and b.hits == 1, "une image franchit le repère")
check(not A.step(0.30) and a.opacity == 1, "plateau")
check(not pcall(A.step, 0.20), "temps décroissant refusé")
check(not pcall(A.step, 0/0), "NaN refusé")
check(not pcall(A.step, math.huge), "infini refusé")
A.close()
A.close()
check(a.clears == 1 and b.clears == 0, "nettoyage local idempotent")
local old = a.paints
check(A.step(1) and a.paints == old and a.hits == 1, "aucun effet après arrêt")
check(B.step(0.80) and b.hits == 1, "fin normale")
B.close()
check(b.clears == 1, "fin nettoyée")
for _, hz in {15, 30, 60, 120} do
    local v, s = stub()
    local session = Reveal.play(v, { label = "Grosse" }, false)
    local done = false
    for i = 0, hz do
        if session.step(i / hz) then
            done = true
            break
        end
    end
    session.close()
    check(done and s.opacity == 1 and s.hits == 1 and s.clears == 1, "cadence " .. hz)
end
local badView, state = stub()
badView.paint = function(_: string, _opacity: number): () error("erreur simulée") end
local failed = Reveal.play(badView, { label = "Or" }, false)
local ok = pcall(failed.step, 0.2)
failed.close()
check(not ok and state.clears == 1 and state.hits == 0, "l'hôte ferme après erreur")
local vc, c = stub()
local cancelled = Reveal.play(vc, { label = "Or" }, false)
cancelled.close()
check(cancelled.step(0.5) and c.hits == 0 and c.paints == 0, "annulé avant première image")
print(n, "contrôles réussis, hors moteur Roblox")

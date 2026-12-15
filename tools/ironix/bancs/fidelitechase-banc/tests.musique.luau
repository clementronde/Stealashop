--!nocheck
-- Fondus de MUS_Heist (audit copie conforme 15/12). Valeurs du prototype en littéraux : montée 0,6 s
-- (tools/clement/feel2_proto.luau:149), descente 0,5 s (:122). Coupé : 2 s et 2 s, comme avant (Music.FadeTime d'avant).
-- Le fond garde 2 s dans les deux cas. MUS_Heist part au 1er coup sur la porte d'une boutique de joueur (comme a477 plot).
local LABEL = if PROTO_ON then "scénario musique-on" else "scénario musique-off"
local IN = if PROTO_ON then 0.6 else 2
local OUT = if PROTO_ON then 0.5 else 2
local BG = 2
local FRAME = 1 / 30
addMusic("MUS_Heist", 0.4)
addSfx("Heist_Breath", { Volume = 0.3 })
local alice = newPlayer("Alice")
local bob = newPlayer("Bob")
local P = Vector3.new(-150, 0, 0)
spawnCharacter(alice, P + Vector3.new(0, 3, -30))
startClient(alice)
local Controller = clientModule("MusicController")
local function state() return Controller.GetState() end
local function level(name) return state().Levels[name] or 0 end
local function breathCopy()
	for _, child in SoundService:GetChildren() do
		if child:IsA("Sound") and child.Name == "Heist_Breath" then
			return child
		end
	end
	return nil
end
advance(BG + 1)
local bg = state().Track
check(bg ~= nil and level(bg) == 1, `M0 le fond joue, plein ({bg})`)
local shops = folder(MAP, "zShops")
local m = make("Model", { Name = "PLOT_Shop_02" }, shops)
m.PrimaryPart = make("Part", { Name = "Root", Anchored = true, Size = Vector3.new(4, 1, 4), CFrame = CFrame.new(P) }, m)
m:SetAttribute("PlotIndex", 2)
addTag(m, "PlayerPlot")

section("M1. Montée de MUS_Heist")
serverFire("WindowHit", alice, "Plot_2", P, alice, 5)
local started = nil
for _ = 1, 30 do
	advance(FRAME)
	if state().Track == "MUS_Heist" then
		started = now()
		break
	end
end
check(started ~= nil, "M1 MUS_Heist visée après le coup")
local function at(t)
	local left = t - (now() - started)
	if left > 0 then
		advance(left)
	end
end
-- Fondu linéaire par image : une image (1/30 s) de jeu dans chaque fourchette.
at(0.3)
local l03 = level("MUS_Heist")
at(0.65)
local l065 = level("MUS_Heist")
local b = breathCopy()
local breath065 = b and b.Volume
at(1)
local l1 = level("MUS_Heist")
at(2.05)
local l205 = level("MUS_Heist")
if PROTO_ON then
	check(l03 >= 0.4 and l03 <= 0.6, `M2 à 0,3 s : la moitié de la montée de 0,6 s du prototype ({l03})`)
	check(l065 == 1, `M3 pleine 0,6 s après le départ, comme le prototype ({l065})`)
	check(breath065 ~= nil and near(breath065, 0.3, 1e-3), `M4 respiration pleine avec MUS_Heist ({breath065})`)
else
	check(l03 >= 0.1 and l03 <= 0.2, `M2 coupé : à 0,3 s, environ 15 % (2 s, comme avant) ({l03})`)
	check(l065 > 0.27 and l065 < 0.38, `M3 coupé : à 0,65 s, environ un tiers ({l065})`)
	check(l1 >= 0.45 and l1 <= 0.6, `M3b coupé : à 1 s, la moitié ({l1})`)
	check(breath065 ~= nil and breath065 > 0 and breath065 < 0.15, `M4 coupé : respiration qui suit MUS_Heist, comme avant ({breath065})`)
end
check(l205 == 1, `M5 pleine à 2,05 s ({l205})`)

section("M2. Descente de MUS_Heist")
local ended = nil
for _ = 1, 30 * 10 do
	advance(FRAME)
	if state().Track ~= "MUS_Heist" then
		ended = now()
		break
	end
end
check(ended ~= nil and state().Track == bg, `M6 plus de coup, boutique fermée : retour au fond ({state().Track})`)
started = ended
at(0.25)
local d025 = level("MUS_Heist")
at(0.55)
local d055 = level("MUS_Heist")
local b055 = b and b.Volume
at(1)
local d1 = level("MUS_Heist")
local bg1 = level(bg)
at(2.05)
local d205 = level("MUS_Heist")
local bg205 = level(bg)
if PROTO_ON then
	check(d025 >= 0.4 and d025 <= 0.6, `M7 à 0,25 s : la moitié de la descente de 0,5 s du prototype ({d025})`)
	check(d055 == 0, `M8 éteinte 0,5 s après la fin, comme le prototype ({d055})`)
	check(b055 == nil or b055 == 0 or b.Playing == false, `M9 respiration éteinte avec elle ({b055})`)
else
	check(d025 >= 0.82 and d025 <= 0.92, `M7 coupé : à 0,25 s, encore presque pleine (2 s, comme avant) ({d025})`)
	check(d055 >= 0.68 and d055 <= 0.78, `M8 coupé : à 0,55 s, encore aux trois quarts ({d055})`)
	check(d1 >= 0.4 and d1 <= 0.55, `M9 coupé : à 1 s, la moitié ({d1})`)
end
check(d205 == 0, `M10 éteinte à 2,05 s ({d205})`)
check(bg1 >= 0.45 and bg1 <= 0.6, `M11 le fond remonte en 2 s dans les deux cas : à 1 s, la moitié ({bg1})`)
check(bg205 == 1, `M12 le fond plein à 2,05 s ({bg205})`)
check(not logHas("[MusicController]", "WARN", "client"), "M13 aucune ligne d'erreur")
summary(LABEL)

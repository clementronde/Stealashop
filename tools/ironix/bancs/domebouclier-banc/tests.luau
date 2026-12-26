-- Banc domebouclier (L-981, 26/12) : VRAIS BaseShieldDomeController, Config/BaseShield, Settings, ShopFloor, ShopInside et leurs Config, sur
-- le monde à CFrame complètes de convoite-banc/feu.luau (collé avant, jusqu'à ses modèles). Attentes en littéraux, d'après la notice de
-- Clément (docs/claude/notes/2026-12-26_dome_bouclier.md) et la place DEV (pivots des boutiques 1 et 3).
local function vpres(a, b, e) return (a - b).Magnitude < (e or 1e-3) end
local function proche(a, b, e) return math.abs(a - b) < (e or 1e-3) end

-- Ce que ce monde n'a pas : CFrame − Vector3, échelle, PivotTo d'une PrimaryPart, sa copie, PreRender, listes d'Enum.
C.__sub = function(a, v) return cf(a.Position - v, a.r) end
function M.GetPivot(o)
	local tete = o._p.PrimaryPart
	return if tete then tete._p.CFrame else o._p.Pivot
end
function M.PivotTo(o, cible)
	local delta = cible * o:GetPivot():Inverse()
	for _, d in o:GetDescendants() do if d:IsA("BasePart") then d.CFrame = delta * d.CFrame end end
end
function M.ScaleTo(o, k)
	local pivot = o:GetPivot()
	for _, d in o:GetDescendants() do
		if d:IsA("BasePart") then
			d.Size = d.Size * k
			d.CFrame = pivot * CFrame.new((pivot:ToObjectSpace(d.CFrame)).Position * k)
		elseif d:IsA("Attachment") then
			d.CFrame = CFrame.new(d.CFrame.Position * k) * d.CFrame.Rotation
		end
	end
end
local copier, copies = M.Clone, 0
function M.Clone(o)
	copies += 1
	local copie = copier(o)
	local tete = o._p.PrimaryPart
	if tete then copie._p.PrimaryPart = copie:FindFirstChild(tete._p.Name) end
	return copie
end
local rendu = signal()
services.RunService.PreRender = rendu
battement:Connect(function() rendu:Fire() end)
services.GuiService = { ReducedMotionEnabled = false }
services.UserInputService = { PreferredInput = "clavier" }
local joueurs = {}
services.Players.GetPlayerByUserId = function(_, id) return joueurs[id] end
M.GetServerTimeNow = function() return 1_800_000_000 + horloge end

local ALLUME, BOUCLIER = true, true
for _, m in Shared.Config:GetChildren() do m.Parent = nil end
for chemin in SOURCES.actuel do
	local nom = string.match(chemin, "^shared/Config/(%w+)%.luau$")
	if nom then cree("ModuleScript", nom, Shared.Config, { Chemin = chemin }) end
end
for _, nom in { "ShopFloor", "ShopInside" } do cree("ModuleScript", nom, Shared, { Chemin = `shared/{nom}.luau` }) end
charges[cree("ModuleScript", "LiveFeatures", Shared)] = {
	On = function(nom) if nom == "BaseShieldDome" then return ALLUME elseif nom == "BaseShield" then return BOUCLIER end error("interrupteur inattendu : " .. nom) end,
}
charge = function(module)
	if charges[module] == nil then
		local fn = assert(loadstring(SOURCES.actuel[module._p.Chemin] or error("module absent : " .. module._p.Chemin), module._p.Chemin))
		setfenv(fn, setmetatable({
			script = module, require = charge, task = tache, Vector3 = Vector3, CFrame = CFrame, os = { clock = function() return horloge end },
			Instance = { new = function(c) return cree(c, c) end }, Enum = setmetatable({ PreferredInput = { Touch = "doigt" } }, { __index = function() return setmetatable({}, { __index = function(_, k) return k end }) end }),
			game = { GetService = function(_, n) return services[n] or error("service absent : " .. n) end },
			Color3 = { fromRGB = couleur, fromHex = couleur, new = couleur }, NumberRange = { new = function(a, b) return { a, b } end },
			UDim2 = { new = function(...) return { ... } end, fromScale = function(...) return { ... } end, fromOffset = function(...) return { ... } end }, Vector2 = { new = function(...) return { ... } end },
		}, { __index = _G }))
		charges[module] = fn()
	end
	return charges[module]
end

-- Les trois modèles, réduits : mêmes noms, tailles, transparences et 277 attaches ; une couleur par palier.
local Assets = cree("Folder", "Assets", RS)
local FX = cree("Folder", "FX", Assets)
local function modele(palier)
	local teinte = "palier" .. palier
	local m = cree("Model", "FX_Shield_" .. palier, FX, {}, { Tier = palier, Radius = 48.2, OffsetZ = -18.5 })
	local root = cree("Part", "Root", m, { Size = vec(1, 0.2, 1), Transparency = 1, CanQuery = true, CanCollide = true, CanTouch = true })
	m._p.PrimaryPart = root
	for i = 1, 277 do
		cree("Attachment", string.format("C%03d", i), root, { CFrame = cf(vec(48.2 * math.cos(i), 48.2 * i / 277, 0)) }, { CellRadius = 2 })
	end
	cree("Attachment", "TimerPoint", root, { CFrame = cf(vec(0, 24, -42.9)) })
	if palier == 3 then cree("ParticleEmitter", "ParticleEmitter", cree("Attachment", "Shard0", root), { Enabled = true, Rate = 1.5 }) end
	for nom, t in { Veil = 0.2, Lines = 0.05, LinesInside = 1, Glow = 0.78, Ring = 0, RingGlow = 0.72, TileFace = 1, TileRim = 1 } do
		cree("Part", nom, m, { Size = vec(96.4, 48.2, 96.4), CFrame = cf(vec(0, 24, 0)), Transparency = t, Color = teinte, CanQuery = true, CanCollide = true, CanTouch = true },
			if nom == "LinesInside" then { ShownTransparency = 0.05 } else {})
	end
	return m
end
for palier = 1, 3 do modele(palier) end

-- Boutiques 1 et 3 de la place, et le gabarit rangé dans ReplicatedStorage (il porte aussi le tag).
local function boutique(nom, pivot, parent)
	local plot = cree("Model", nom, parent, { Pivot = pivot }, { OwnerUserId = 0, StageLevel = 1 })
	pose(plot, "PlayerPlot")
	return plot
end
local une = boutique("PLOT_Shop_01", cf(vec(-42, 0, 217)), Workspace)
local trois = boutique("PLOT_Shop_03", cf(vec(-201, 0, 40), { 0, 0, -1, 0, 1, 0, 1, 0, 0 }), Workspace)
local gabarit = boutique("PLOT_Shop", cf(vec()), RS)
local function arrive_(plot, id)
	joueurs[id] = cree("Player", "J" .. id, nil, nil, { DisplaySlotsLevel = 0, FloorStands = 8 })
	plot:SetAttribute("OwnerUserId", id)
	return joueurs[id]
end
local function bouclier(plot, secondes, palier)
	plot:SetAttribute("BaseShieldTier", palier)
	plot:SetAttribute("BaseShieldUntil", if secondes then M.GetServerTimeNow() + secondes else nil)
end
local rang
local function dome(palier) return rang:FindFirstChild("FX_Shield_" .. palier) end
local function nbDomes() local n = 0 for _, d in rang:GetChildren() do if d.ClassName == "Model" then n += 1 end end return n end
local function tuiles() local out = {} for _, d in rang:GetChildren() do if d.ClassName == "Part" then table.insert(out, d) end end return out end

print("== arrivée d'un joueur alors qu'un bouclier dure déjà")
local alice = arrive_(une, 11)
bouclier(une, 600, 1)
gabarit:SetAttribute("OwnerUserId", 11)
bouclier(gabarit, 600, 2)
camera(-42, 5, 120) -- dehors, devant la boutique 1, à 78,5 studs du centre du dôme
tache.spawn(controleur("BaseShieldDomeController").Start)
rang = Workspace:FindFirstChild("BaseShieldDomes")
local d1 = dome(1)
verifie(d1 ~= nil and nbDomes() == 1 and #tuiles() == 0, "posé au premier relevé, sans animation, rien pour le gabarit", nbDomes())
verifie(vpres(d1.Root.CFrame.Position, vec(-42, 0, 198.5)), "boutique 1 : centre 18,5 studs devant son pivot", d1.Root.CFrame.Position)
verifie(vpres(d1.Veil.Size, vec(96.4, 48.2, 96.4)) and d1.Veil.Transparency == 0.2 and d1.Lines.Transparency == 0.05 and d1.Glow.Transparency == 0.78, "taille et transparences de Clément")
local libre = 0
for _, d in d1:GetDescendants() do if d:IsA("BasePart") and d.Anchored and d.CanQuery == false and d.CanCollide == false and d.CanTouch == false then libre += 1 end end
verifie(libre == 9, "ses 9 pièces : ancrées, ni collision, ni toucher, ni rayon", libre)
verifie(#une:GetChildren() == 0, "rien rangé dans la boutique")
verifie(#rendu.liste == 0, "rien à chaque image")
local avantCopies = copies
avance(5)
verifie(copies == avantCopies and dome(1) == d1 and #rendu.liste == 0, "5 s plus tard : la même copie", copies - avantCopies)

print("== dedans, dehors")
verifie(d1.LinesInside.Transparency == 1, "dehors : lignes intérieures cachées")
camera(-42, 5, 151) -- 47,8 studs du centre
avance(0.3)
verifie(d1.LinesInside.Transparency == 0.05, "caméra à 47,8 studs du centre : visibles", d1.LinesInside.Transparency)
camera(-42, 5, 149.9) -- 48,9 studs
avance(0.3)
verifie(d1.LinesInside.Transparency == 1, "à 48,9 studs : cachées")

print("== palier")
bouclier(une, 259200, 3)
avance(0.3)
verifie(nbDomes() == 1 and dome(1) == nil and dome(3) ~= nil and dome(3).Veil.Color == "palier3" and #tuiles() == 0, "72 h ajoutées : le dôme violet remplace le cyan")
verifie(dome(3).Root.Shard0.ParticleEmitter.Enabled == true, "ses éclats montent")

print("== boutique agrandie, étage")
une:SetAttribute("StageLevel", 3)
une:SetAttribute("StageDepth", 8)
avance(0.3)
verifie(proche(dome(3).Veil.Size.X, 96.4), "fond à +8 : taille de départ", dome(3).Veil.Size.X)
une:SetAttribute("StageDepth", 24)
avance(0.3)
verifie(nbDomes() == 1 and proche(dome(3).Veil.Size.X, 114) and vpres(dome(3).Root.CFrame.Position, vec(-42, 0, 217)), "fond à +24 : rayon 57, centré sur le pivot", dome(3).Veil.Size.X)
une:SetAttribute("StageDepth", nil)
avance(0.3)
verifie(proche(dome(3).Veil.Size.X, 114), "boutique entière : rayon 57")
camera(-42, 5, 162) -- 55,2 studs du centre
avance(0.3)
verifie(dome(3).LinesInside.Transparency == 0.05, "dedans suit la taille du dôme")
camera(-42, 5, 120)
une:SetAttribute("StageLevel", 2)
une:SetAttribute("StageDepth", 8)
alice:SetAttribute("DisplaySlotsLevel", 4)
avance(0.3)
verifie(proche(dome(3).Veil.Size.X, 96.4), "8 présentoirs, étage pas encore acheté : taille de départ", dome(3).Veil.Size.X)
alice:SetAttribute("DisplaySlotsLevel", 5)
avance(0.3)
verifie(nbDomes() == 1 and proche(dome(3).Veil.Size.X, 118) and vpres(dome(3).Root.CFrame.Position, vec(-42, 0, 198.5)), "étage acheté : rayon 59, centré comme la boutique de départ", dome(3).Veil.Size.X)
alice:SetAttribute("DisplaySlotsLevel", 0)

print("== un bouclier s'allume")
camera(-201, 30, -60)
arrive_(trois, 22)
avance(0.3)
verifie(nbDomes() == 1, "boutique 3 sans bouclier : pas de dôme")
bouclier(trois, 4, 2)
avance(0.27)
local d2 = dome(2)
verifie(d2 ~= nil and vpres(d2.Root.CFrame.Position, vec(-182.5, 0, 40)), "boutique 3, tournée : 18,5 studs devant elle", d2 and d2.Root.CFrame.Position)
verifie(d2.Lines.Transparency == 1 and d2.Veil.Transparency == 1 and d2.Glow.Transparency == 1 and d2.Ring.Transparency == 0, "les tuiles d'abord : lignes, voile et halo cachés")
avance(0.4)
local posees, haut = tuiles(), 0
for _, t in posees do haut = math.max(haut, t.CFrame.Position.Y) end
verifie(#posees > 60 and #posees < 220 and proche(haut, 48.2 * #posees / 277, 0.01) and posees[1].Color == "palier2", "du sol vers le sommet, à la couleur du palier", `{#posees} tuiles, {haut}`)
verifie(vpres(posees[1].Size, vec(4, 0.3, 3.46)), "taille d'une tuile (r = 2)", posees[1].Size)
avance(0.7)
verifie(#tuiles() == 0 and #rendu.liste == 0 and d2.Lines.Transparency == 0.05 and d2.Veil.Transparency == 0.2 and d2.Glow.Transparency == 0.78 and d2.LinesInside.Transparency == 1, "1 s plus tard : le dôme, plus de tuile, plus rien à chaque image")

print("== il finit")
local fin, vuFin, tuilesFin = trois:GetAttribute("BaseShieldUntil"), nil, 0
avance(3, function()
	if vuFin == nil and dome(2) == nil then vuFin, tuilesFin = M.GetServerTimeNow() - fin, #tuiles() end
end)
verifie(vuFin ~= nil and vuFin >= 0 and vuFin < 0.3 and nbDomes() == 1 and tuilesFin == 277, "à l'heure : dôme retiré, 277 tuiles", `{vuFin} s, {tuilesFin}`)
avance(0.6)
local cachees = 0
for _, t in tuiles() do if t.Transparency == 1 then cachees += 1 end end
verifie(cachees > 20 and cachees < 200, "elles tombent une par une", cachees)
avance(1)
verifie(#tuiles() == 0 and #rendu.liste == 0, "puis disparaissent")

print("== téléphone")
services.UserInputService.PreferredInput = "doigt"
local plus = 0
local function compte() plus = math.max(plus, #tuiles()) end
bouclier(trois, 600, 1)
avance(1.6, compte)
verifie(plus == 80 and dome(1).Lines.Transparency == 0.05, "au plus 80 tuiles pour l'allumage", plus)
plus = 0
bouclier(trois, nil, nil)
avance(2, compte)
verifie(plus == 80 and nbDomes() == 1 and #tuiles() == 0, "et pour la fin (bouclier perdu avant l'heure)", plus)
services.UserInputService.PreferredInput = "clavier"

print("== joueur parti")
bouclier(trois, 600, 1)
avance(0.6)
verifie(#tuiles() > 0, "en plein allumage")
trois:SetAttribute("OwnerUserId", 0)
bouclier(trois, nil, nil)
avance(0.3)
verifie(nbDomes() == 1 and #tuiles() == 0 and #rendu.liste == 0, "parcelle libérée : dôme et tuiles retirés d'un coup")
arrive_(trois, 33)
bouclier(trois, 600, 1)
avance(0.3)
local ancien = dome(1)
trois:SetAttribute("OwnerUserId", 44)
avance(0.3)
verifie(dome(1) ~= nil and dome(1) ~= ancien and nbDomes() == 2 and #tuiles() == 0, "parcelle reprise par un autre joueur protégé : son dôme à lui")
trois.Parent = nil
avance(0.3)
verifie(nbDomes() == 1, "parcelle retirée de la place : dôme retiré")
trois.Parent = Workspace
bouclier(trois, nil, nil)
avance(0.3)

print("== réglages du joueur")
moi:SetAttribute(charge(Shared.Config.Settings).VfxAttribute, false)
bouclier(trois, 600, 2)
avance(0.3)
verifie(dome(2) ~= nil and #tuiles() == 0 and dome(2).Lines.Transparency == 0.05, "VISUAL EFFECTS sur OFF : le dôme, sans animation")
verifie(dome(3).Root.Shard0.ParticleEmitter.Enabled == false, "sans particules")
bouclier(trois, nil, nil)
avance(0.3)
verifie(dome(2) == nil and #tuiles() == 0, "retiré sans animation")
moi:SetAttribute(charge(Shared.Config.Settings).VfxAttribute, true)
avance(0.3)
verifie(dome(3).Root.Shard0.ParticleEmitter.Enabled == true, "rallumé : les éclats reviennent")
camera(2000, 5, 0)
bouclier(trois, 600, 2)
avance(0.3)
verifie(dome(2) ~= nil and #tuiles() == 0, "très loin : le dôme, sans animation")

print("== modèle absent, interrupteurs")
bouclier(trois, nil, nil)
avance(0.3)
FX.FX_Shield_2.Parent = nil
bouclier(trois, 600, 2)
avance(0.6)
verifie(nbDomes() == 1 and dome(3) ~= nil, "modèle du palier absent : rien, l'autre dôme reste")
ALLUME = false
avance(0.3)
verifie(#rang:GetChildren() == 0, "BaseShieldDome coupé : plus aucun dôme")
ALLUME = true
avance(0.3)
verifie(nbDomes() == 1 and #tuiles() == 0, "rallumé : il revient")
BOUCLIER = false
avance(0.3)
verifie(nbDomes() == 0, "BaseShield coupé : plus de dôme")
print(`{total} vérification(s), {echecs} échec(s)`)

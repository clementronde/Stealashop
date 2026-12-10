--[[ VFX-005 v5, essai 2 : la séquence v4 gardée par Clément (texte, agrandissement, caméra, voiles, flashs d'écran,
barres) jouée en temps réel côté client, avec les effets 3D de la v5 (FX_v5) à la place des effets refusés du tour 6.
LAB seulement, pendant un Play. Rien n'est enregistré : tout disparaît à l'arrêt du Play.

Refusé par Clément le 09/12 (tour 6) et coupé ici à chaque image : les plaques en calques (Foudre, ImpactCalques,
ArcAura_1 et 2 : arc de slash réutilisé, éclair dans une colonne), les colonnes en panneaux (Colonne_1 à 4), les anneaux
qui tournent (AnneauH_1 et 2, AnneauTour_1 et 2), l'onde en plaque (OndeSol), les éclairs d'écran (Eclair_1 à 6), les
particules en pièces Neon (Particule_*) et le contour blanc de l'œuf (OeufContour, « catastrophe »).
Gardé de la v4 : Oeuf et OeufTeinte, colis, voiles VoileSol et VoileFond, lueurs radiales (DisqueSol, Lueur,
CoeurFinal, FoyerG et D), et sur l'écran : Flash, GrandHalo, AuraOr, AuraBlanche, Cote, Pile, Etoile_*, barres.

Mode d'emploi (Play dans le LAB, aucun Roblox Player à l'écran) :
  1. côté Client, faire tourner dans l'ordre ouverture_lab_v4.luau (il refait _PROTO_OUVERTURE_V4 en local et donne
     _G.OV4_FRAME), puis ouverture_v5_particules.luau (FX_v5 dans ce proto local), puis CE fichier ;
     pour ne pas recoller 68 Ko à chaque essai : les deux premiers peuvent être posés en Edit dans des ModuleScript
     temporaires `Workspace/_V5_CODE/OV4` et `FXV5` (require côté client), à détruire après le tournage, avant save_place ;
  2. video_capture start, puis « return _G.V5S_JOUER() » côté Client (14,5 s), puis video_capture stop ;
  3. arrêter le Play ; en Edit : caméra Fixed, FOV 70, StarterGui.ShowDevelopmentGui = true ; détruire _V5_CODE.

Temps : ceux de la référence (secondes depuis 1:33), de 4,10 à 18,60 s, comme _G.OV4_FRAME. Coups des effets 3D :
fiche analyse/fiche.md, § 2.7 (flashs 7,333 · 8,467 · 9,80 · 11,567 · 13,267 · 15,033 · 15,90 ; colonnes lavande 7,33,
or 8,47, rayons fins 8,7 à 10, rose-blanc sur les côtés 13,73, violet-rose 15,27, très large jaune 16,2).
Les effets suivent l'œuf et gardent leur taille à l'écran : FX_v5 a été réglé pour le cadrage de l'essai 1 (caméra à
6,77 studs de l'œuf) ; à chaque image, positions, tailles, vitesses et largeurs sont multipliées par
(distance caméra-œuf / 6,77). Essai 2a (à l'échelle de l'œuf) : étoiles 3 fois trop grandes à la fin.
]]

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")

assert(_G.OV4_FRAME, "faire tourner d'abord ouverture_lab_v4.luau côté client")
local P = workspace:WaitForChild("_PROTO_OUVERTURE_V4", 10)
local fx = P:WaitForChild("FX_v5", 10)
assert(fx, "faire tourner d'abord ouverture_v5_particules.luau côté client")
local ui = P:WaitForChild("Ecran"):WaitForChild("UI")

local lp = Players.LocalPlayer
local char = lp.Character or lp.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart", 10)
if hrp then hrp.Anchored = true end
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local pg = lp:WaitForChild("PlayerGui")
for _, e in game:GetService("Lighting"):GetChildren() do
	if e:IsA("BlurEffect") then e.Enabled = false end
end

------------------------------------------------------------------------------------------------ ce qui est coupé
local CACHER_PLAQUES = { "Foudre", "ImpactCalques", "ArcAura_1", "ArcAura_2", "Colonne_1", "Colonne_2", "Colonne_3",
	"Colonne_4", "AnneauH_1", "AnneauH_2", "OndeSol" }
local CACHER_ECRAN = { "AnneauTour_1", "AnneauTour_2", "Eclair_1", "Eclair_2", "Eclair_3", "Eclair_4", "Eclair_5", "Eclair_6" }
local plaques, ecranCache, partsCachees = {}, {}, {}
for _, nom in CACHER_PLAQUES do
	local p = P:FindFirstChild(nom)
	if p then
		for _, g in p:GetDescendants() do
			if g:IsA("SurfaceGui") then table.insert(plaques, g) end
		end
	end
end
for _, nom in CACHER_ECRAN do
	local f = ui:FindFirstChild(nom)
	if f then table.insert(ecranCache, f) end
end
for _, c in P:GetChildren() do
	if c.Name:match("^Particule_") and c:IsA("BasePart") then table.insert(partsCachees, c) end
end
local contour = P:FindFirstChild("OeufContour")
if contour then
	for _, d in contour:GetDescendants() do
		if d:IsA("BasePart") then table.insert(partsCachees, d) end
	end
end
local function couper()
	for _, g in plaques do g.Enabled = false end
	for _, f in ecranCache do f.Visible = false end
	for _, p in partsCachees do p.LocalTransparencyModifier = 1 end
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 1 end
	end
	for _, g in pg:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled then g.Enabled = false end
	end
end

------------------------------------------------------------------------- effets v5 à l'échelle de l'écran
-- Essai 2a (10/12) : à l'échelle de l'œuf, les étoiles finissaient 3 fois trop grandes à l'écran (l'œuf grandit ×12,6,
-- la caméra ne recule que ×4,2). Comme dans la référence, les effets gardent leur taille à l'écran : échelle = distance
-- caméra-œuf / 6,77 (distance du cadrage de l'essai 1, pour lequel FX_v5 est réglé).
local D_REF = 6.77
local PIED_REF = Vector3.new(-118, 0.55, 6) -- pied de l'œuf à ce moment (CENTRE de ouverture_v5_particules.luau)
local AU_SOL = { Sol = true, Onde = true } -- posés sur le sol : seule leur taille suit l'échelle
-- Essai 2a : colonnes trop fines (la lavande n'était qu'un trait ; dans la référence, f222, elle couvre près d'un tiers
-- de l'image) : enveloppes élargies et plus opaques
local ELARGIR = { Enveloppe = 1.6, CoeurCol = 1.25 }
local ELARGIR_COL = { ColLavande = 1.5, RayonBiaisLavande = 1.4, ColOr = 1.2 }
local OPACITE_ENVELOPPE = 0.18 -- TransparenceBase de l'enveloppe (0,3 dans FX_v5)

local function echelleNS(ns, k)
	local kp = {}
	for _, p in ns.Keypoints do
		table.insert(kp, NumberSequenceKeypoint.new(p.Time, p.Value * k, p.Envelope * k))
	end
	return NumberSequence.new(kp)
end

local bases = { parts = {}, emetteurs = {}, beams = {}, attaches = {} }
for _, p in fx:GetChildren() do
	if p:IsA("BasePart") then
		bases.parts[p] = { pos = p.Position, taille = p.Size }
		for _, d in p:GetChildren() do
			if d:IsA("ParticleEmitter") then
				bases.emetteurs[d] = { taille = d.Size, vitesse = d.Speed, accel = d.Acceleration }
			elseif d:IsA("Beam") then
				local f = (ELARGIR[d.Name] or 1) * (ELARGIR_COL[p.Name] or 1)
				bases.beams[d] = { w0 = d.Width0 * f, w1 = d.Width1 * f }
				if d.Name == "Enveloppe" then d:SetAttribute("TransparenceBase", OPACITE_ENVELOPPE) end
			elseif d:IsA("Attachment") then
				bases.attaches[d] = d.WorldPosition
			end
		end
	end
end

local kCourant = -1
local function suivreOeuf()
	local cf, taille = P.Oeuf:GetBoundingBox()
	local k = math.max((workspace.CurrentCamera.CFrame.Position - cf.Position).Magnitude / D_REF, 0.2)
	local pied = Vector3.new(cf.X, cf.Y - taille.Y / 2, cf.Z)
	for p, b in bases.parts do
		if AU_SOL[p.Name] then
			p.Position = Vector3.new(pied.X, b.pos.Y, pied.Z)
		else
			p.Position = pied + (b.pos - PIED_REF) * k
		end
		p.Size = b.taille * (AU_SOL[p.Name] and 1 or k)
	end
	for a, w in bases.attaches do
		a.WorldPosition = pied + (w - PIED_REF) * k
	end
	if math.abs(k - kCourant) > 0.01 then -- les séquences ne sont refaites que si la taille a changé
		kCourant = k
		for e, b in bases.emetteurs do
			e.Size = echelleNS(b.taille, k)
			e.Speed = NumberRange.new(b.vitesse.Min * k, b.vitesse.Max * k)
			e.Acceleration = b.accel * k
		end
		for bm, b in bases.beams do
			bm.Width0 = b.w0 * k
			bm.Width1 = b.w1 * k
		end
	end
end

------------------------------------------------------------------------------------------------- la séquence
_G.V5S_JOUER = function()
	local OR = Color3.fromHex("FFD45A")
	local BLANC = Color3.new(1, 1, 1)

	local colonnes = {}
	local function regleColonne(ancre, visible)
		for _, b in ancre:GetChildren() do
			if b:IsA("Beam") then
				local base = b:GetAttribute("TransparenceBase") or 0.3
				local t = base + (1 - base) * (1 - visible)
				b.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, math.max(t, 0.9 + 0.1 * (1 - visible))),
					NumberSequenceKeypoint.new(0.55, t),
					NumberSequenceKeypoint.new(1, t),
				})
			end
		end
	end
	local T -- temps de la référence
	local function colonne(nom, duree)
		local a = fx:FindFirstChild(nom)
		colonnes[a] = { T, duree }
		regleColonne(a, 1)
	end
	local function emet(chemin, n)
		local e = fx
		for nom in string.gmatch(chemin, "[^%.]+") do e = e:FindFirstChild(nom) end
		e:Emit(n)
	end
	local function eclairs(c, n)
		fx.Eclairs.Eclairs.Color = ColorSequence.new(c)
		fx.Eclairs.Eclairs2.Color = ColorSequence.new(c)
		emet("Eclairs.Eclairs", math.ceil(n / 2))
		emet("Eclairs.Eclairs2", math.floor(n / 2))
	end
	local function rythmeMontee(k)
		local base = { DisquesFlous = 2.2, Etincelles4 = 2.5, Anneaux = 1.0, Petales = 1.2, Paillettes = 2.0, Scintille = 1.6 }
		for nom, r in base do
			local e = fx.Montee:FindFirstChild(nom)
			if e then e.Rate = r * k; e.Enabled = k > 0 end
		end
	end
	local function teinteColonne(nom, enveloppe, coeur)
		local a = fx:FindFirstChild(nom)
		a.Enveloppe.Color = ColorSequence.new(enveloppe)
		a.CoeurCol.Color = ColorSequence.new(coeur)
	end

	-- départ : tout éteint (les lueurs v5 Halo et DisqueSol restent éteintes : les lueurs radiales v4 font ce travail)
	for _, d in fx:GetDescendants() do
		if d:IsA("ParticleEmitter") then d.Enabled = false; d:Clear() end
	end
	for _, a in fx:GetChildren() do regleColonne(a, 0) end
	teinteColonne("ColLavande", Color3.fromHex("A98BF0"), Color3.fromHex("E6DCFF"))

	local evenements = {
		{ 6.267, function() rythmeMontee(0.5) end }, -- la cote apparaît : le calme
		{ 7.333, function() -- Épique : flash violet
			colonne("ColLavande", 0.45); colonne("RayonBiaisLavande", 0.4)
			eclairs(BLANC, 2); emet("Onde.Onde", 1); emet("Rafale.Etoiles", 10)
			rythmeMontee(0.8)
		end },
		{ 8.467, function() -- révélation dorée
			colonne("ColOr", 0.6)
			eclairs(OR, 4)
			emet("Rafale.EtoilesOr", 1); emet("Rafale.EclatOr", 1); emet("Rafale.Eclat", 1)
			emet("Rafale.PaillettesRafale", 14); emet("Rafale.Etoiles", 12)
			emet("Onde.Onde", 1); emet("Onde.OndeRayons", 1)
			rythmeMontee(1.4)
		end },
		{ 8.75, function() colonne("RayonFin1", 0.3) end }, -- rayons blancs fins en biais (8,7 à 10 s)
		{ 9.35, function() colonne("RayonFin2", 0.3) end },
		{ 9.80, function() eclairs(Color3.fromHex("FFE45C"), 2); emet("Rafale.EclatOr", 1); emet("Rafale.Etoiles", 8) end },
		{ 10.733, function() emet("Rafale.Etoiles", 6); emet("Rafale.PaillettesRafale", 6) end },
		{ 11.567, function()
			eclairs(Color3.fromHex("FFE343"), 3); emet("Rafale.EtoilesOr", 1); emet("Rafale.Etoiles", 10); emet("Rafale.PaillettesRafale", 8)
		end },
		{ 12.40, function() emet("Rafale.Etoiles", 6); emet("Rafale.PaillettesRafale", 6) end },
		{ 13.267, function() eclairs(Color3.fromHex("F4B474"), 3); emet("Rafale.EclatOr", 1); emet("Rafale.Etoiles", 10) end },
		{ 13.73, function() -- colonnes rose-blanc sur les côtés
			colonne("ColRoseG", 0.45); colonne("ColRoseD", 0.45)
			eclairs(Color3.fromHex("FF5879"), 2); emet("Onde.Onde", 1)
		end },
		{ 14.167, function() emet("Rafale.Etoiles", 6); emet("Rafale.PaillettesRafale", 6) end },
		{ 15.033, function()
			eclairs(Color3.fromHex("FFD65A"), 3); emet("Rafale.EtoilesOr", 1); emet("Rafale.EclatOr", 1); emet("Rafale.Etoiles", 10)
		end },
		{ 15.27, function() -- colonne violet-rose
			teinteColonne("ColLavande", Color3.fromHex("DF69FF"), Color3.fromHex("FFD6F5"))
			colonne("ColLavande", 0.45)
			eclairs(Color3.fromHex("DF69FF"), 2)
		end },
		{ 15.90, function() -- COLOSSAL!
			eclairs(OR, 5)
			emet("Rafale.Eclat", 1); emet("Rafale.EclatOr", 1); emet("Rafale.EtoilesOr", 1)
			emet("Rafale.PaillettesRafale", 24); emet("Rafale.Etoiles", 24)
			emet("Onde.Onde", 1); emet("Onde.OndeRayons", 1)
			rythmeMontee(2.0)
		end },
		{ 16.20, function() colonne("ColFinale", 0.9) end }, -- très large colonne jaune
		{ 17.31, function() rythmeMontee(0) end }, -- textes et cote s'effacent
	}

	local cam = workspace.CurrentCamera
	local prochain, images, erreurs = 1, 0, {}
	local fini = false
	local t0
	pcall(function() RunService:UnbindFromRenderStep("v5s_sequence") end)
	RunService:BindToRenderStep("v5s_sequence", Enum.RenderPriority.Last.Value + 10, function()
		if fini then return end
		if not t0 then t0 = os.clock() end
		T = 4.10 + (os.clock() - t0)
		if T > 18.60 then
			fini = true
			return
		end
		local ok, err = pcall(function()
			_G.OV4_FRAME(T) -- caméra, objet, textes, voiles, flashs d'écran, barres
			couper()
			suivreOeuf()
			while evenements[prochain] and evenements[prochain][1] <= T do
				evenements[prochain][2]()
				prochain += 1
			end
			for a, c in colonnes do
				local dt = T - c[1]
				if dt > 1 / 30 then
					local v = math.clamp(1 - (dt - 1 / 30) / c[2], 0, 1)
					regleColonne(a, v)
					if v <= 0 then colonnes[a] = nil end
				end
			end
		end)
		if not ok and #erreurs < 5 then table.insert(erreurs, tostring(err)) end
		images += 1
		cam.FieldOfView = 70
	end)
	while not fini do task.wait() end
	RunService:UnbindFromRenderStep("v5s_sequence")
	return ("fini, %d images%s"):format(images, #erreurs > 0 and (", erreurs : " .. table.concat(erreurs, " | ")) or "")
end

_G.OV4_FRAME(4.10)
couper()
suivreOeuf()
return "prêt : video_capture start, puis « return _G.V5S_JOUER() »"

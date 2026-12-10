--[[ VFX-005 v5, essai 2 : la séquence v4 gardée par Clément (texte, agrandissement, caméra, voiles, flashs d'écran,
barres) jouée en temps réel côté client, avec les effets 3D de la v5 (FX_v5) à la place des effets refusés du tour 6.
LAB seulement, pendant un Play. Rien n'est enregistré : tout disparaît à l'arrêt du Play.

Refusé par Clément le 09/12 (tour 6) et coupé ici à chaque image : les plaques en calques (Foudre, ImpactCalques,
ArcAura_1 et 2 : arc de slash réutilisé, éclair dans une colonne), les colonnes en panneaux (Colonne_1 à 4), les anneaux
qui tournent (AnneauH_1 et 2, AnneauTour_1 et 2), l'onde en plaque (OndeSol), les éclairs d'écran (Eclair_1 à 6), les
particules en pièces Neon (Particule_*) et le contour blanc de l'œuf (OeufContour, « catastrophe »).
Gardé de la v4 : Oeuf et OeufTeinte, colis, voiles VoileSol et VoileFond, lueurs radiales (DisqueSol, Lueur,
CoeurFinal, FoyerG et D), et sur l'écran : Flash, GrandHalo, AuraOr, AuraBlanche, Cote, Pile, Etoile_*, barres.

Essai 3 (10/12) : l'objet fait comme un ressort (demande de Clément), il s'étire, se recompacte et se réétire à chaque
étape, et la pile de textes monte, descend et regonfle avec lui ; colonnes deux fois plus larges, derrière l'œuf.
Paliers de poids (Clément, 10/12) : le compteur bute sur 99 puis 999, l'objet et la pile vibrent en se tassant 0,35 s,
puis 100 et 1 000 claquent (flash de l'étape, gerbe, onde, ressort), et la montée reprend.
Essai 4 (10/12, relecture du DA, avis de ChatGPT, ordre du Chef de projet) : contours du jeu éteints en local pendant
la séquence (ils passaient sur LEGENDARY!) ; paliers : blocage 0,25 s puis 0,375 s, vibration en sinus deux à trois fois
plus ample, écrasement de 2 puis 3 images, gel de 1 puis 2 images ; ressort porté par la ligne du poids ; halo proche
de la silhouette entre les frappes ; à COLOSSAL!, LEGENDARY! réduit et l'objet qui ressort plus tôt de son remplissage.
Sans ouverture_v5_ressort.luau, ce fichier rejoue l'essai 2 (colonnes larges en plus).

Mode d'emploi (Play dans le LAB, aucun Roblox Player à l'écran) :
  0. essai 3 : côté Client, faire tourner d'abord ouverture_v5_ressort.luau (hauteur mesurée et étirement) ;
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
-- Essai 4 (relecture du DA) : de 7,3 à 9,5 s de l'essai 3, des traits bleu nuit en pointillé passaient sur « LEGENDARY! ».
-- Ce sont les contours « façon BD » du jeu (OutlineController : Highlight sur la roue et les comptoirs du hub, à portée
-- de la caméra) : le calque d'écran est une SurfaceGui sur une pièce invisible, qui n'écrit pas la profondeur, et les
-- Highlight (DepthMode Occluded) étaient dessinés par-dessus. AlwaysOnTop sur le calque efface tout le calque de la
-- capture, en Edit comme en Play (essayé le 10/12) : les contours sont donc éteints en local pendant la séquence, à
-- chaque image (le contrôleur les rallume toutes les 0,25 s). Prototype seulement : dans le vrai jeu, les billboards
-- de l'ouverture (BB_UnboxOdds, BB_Reveal) sont déjà AlwaysOnTop, et le décor y garde ses contours sous le texte.
local contoursJeu = {}
local function noterContour(d)
	if d:IsA("Highlight") and not d:IsDescendantOf(P) then table.insert(contoursJeu, d) end
end
for _, d in workspace:GetDescendants() do noterContour(d) end
workspace.DescendantAdded:Connect(noterContour)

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
	for _, h in contoursJeu do
		if h.Enabled then h.Enabled = false end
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
-- Essai 3 (10/12) : au côte à côte de l'essai 2, nos colonnes restent deux fois plus fines que celles de la référence,
-- et l'œuf se perd dans la lavande. Colonnes ×2 (la finale, déjà très large, ×1,2), posées derrière l'œuf.
-- Colonne d'or gardée à la largeur de l'essai 2 : à ×2, la caméra (8,8 studs, la plus proche de la séquence) tombait
-- dans la demi-largeur de son enveloppe (13,8 studs) et Roblox dessinait un trait jaune horizontal de 8,47 à 8,75 s.
local LARGEUR_COLONNES = { ColLavande = 2, RayonBiaisLavande = 1.5, ColOr = 1, ColRoseG = 2, ColRoseD = 2, ColFinale = 1.2 }
local DERRIERE_OEUF = 0.75 -- recul des colonnes derrière l'œuf, en largeurs d'œuf (vu de la caméra)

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
				local f = (ELARGIR[d.Name] or 1) * (ELARGIR_COL[p.Name] or 1) * (LARGEUR_COLONNES[p.Name] or 1)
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
	local versCam = workspace.CurrentCamera.CFrame.Position - cf.Position
	local derriere = -Vector3.new(versCam.X, 0, versCam.Z).Unit * math.max(taille.X, taille.Z) * DERRIERE_OEUF
	for a, w in bases.attaches do
		a.WorldPosition = pied + (w - PIED_REF) * k + (LARGEUR_COLONNES[a.Parent.Name] and derriere or Vector3.zero)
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

------------------------------------------------------------------------------- ressort de l'objet (essai 3)
-- Demande de Clément (10/12) : l'objet fait comme un ressort, il s'étire, se recompacte, se réétire.
-- ouverture_v5_ressort.luau (chargé avant la v4) donne la hauteur mesurée sur la référence et _G.V5R_ETIREMENT(t).
-- La v4 pose l'œuf à la bonne hauteur (échelle uniforme) ; ici, sa largeur (X et Z, autour de l'axe du pied) est
-- divisée par (1 + écart) : étiré = plus fin, écrasé = plus large, même rapport hauteur/largeur que la référence.
-- La forme posée par la v4 est rendue avant chaque image, sinon ScaleTo cumulerait la déformation.
local deformes = {}
for _, nom in { "Oeuf", "OeufTeinte" } do
	local m = P:FindFirstChild(nom)
	if m then
		local parts = {}
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then table.insert(parts, d) end
		end
		table.insert(deformes, { modele = m, parts = parts })
	end
end
local formeV4 = {}
local function rendreForme()
	for p, e in formeV4 do
		p.Size = e[1]
		p.CFrame = e[2]
	end
	table.clear(formeV4)
end
-- Essai 4 : la hauteur peut aussi changer (écrasement avant un palier de poids) et la taille entière peut être figée
-- (gel au bam) ; échelle rx sur X et Z, ry sur Y, autour du pied (pivot de la v4 au bas de l'objet).
local function deformer(rx, ry)
	if math.abs(rx - 1) < 0.002 and math.abs(ry - 1) < 0.002 then return end
	local function f(v) return Vector3.new(v.X * rx, v.Y * ry, v.Z * rx).Magnitude end
	for _, d in deformes do
		local piv = d.modele:GetPivot()
		for _, p in d.parts do
			formeV4[p] = { p.Size, p.CFrame }
			local rel = piv:ToObjectSpace(p.CFrame)
			local rot = rel - rel.Position
			p.Size = Vector3.new(p.Size.X * f(rot.RightVector), p.Size.Y * f(rot.UpVector), p.Size.Z * f(rot.LookVector))
			p.CFrame = piv * CFrame.new(rel.Position.X * rx, rel.Position.Y * ry, rel.Position.Z * rx) * rot
		end
	end
end

-- Pose de l'objet à l'instant T (essai 4, relecture du DA et avis de ChatGPT) : largeur rx et hauteur ry (taille
-- entière comprise), et vibration (fraction de la hauteur de l'écran, vers la droite de l'écran).
--   ressort : étirement mesuré sur la référence (ouverture_v5_ressort.luau) ;
--   palier de poids, blocage : vibration en sinus piloté par le temps (9 puis 7 Hz ; l'essai 3 tirait au hasard à
--     chaque image, et ne bougeait que de 3 à 5 px : trop faible pour le DA) ;
--   écrasement (2 puis 3 images) : Y -5 puis -9 %, X et Z +3 puis +6 %, sans vibration ;
--   gel (1 puis 2 images) : la pose écrasée reste, taille comprise (la hauteur mesurée continue de monter dans la v4).
local function pose(T)
	local rx = 1 / (1 + (_G.V5R_ETIREMENT and _G.V5R_ETIREMENT(T) or 0))
	local ry, vib = 1, 0
	local etat = _G.V5R_PALIER and _G.V5R_PALIER(T)
	if etat then
		local p = etat.p
		if etat.phase == "bloc" then
			vib = etat.k * p.amp * math.sin(2 * math.pi * p.freq * (T - (p.t - p.bloc)))
		else
			local s = etat.phase == "gel" and 1 or 1 - (1 - etat.k) ^ 2
			rx *= 1 + p.ecX * s
			ry = 1 - p.ecY * s
			if etat.phase == "gel" and _G.V5R_HAUTEUR then
				local kT = _G.V5R_HAUTEUR(p.t) / _G.V5R_HAUTEUR(T)
				rx, ry = rx * kT, ry * kT
			end
		end
	end
	return rx, ry, vib
end
local function vibrer(vib)
	if vib == 0 or not deformes[1] then return end
	local cam = workspace.CurrentCamera
	local dist = (cam.CFrame.Position - deformes[1].modele:GetPivot().Position).Magnitude
	local dep = cam.CFrame.RightVector * vib * 2 * dist * math.tan(math.rad(cam.FieldOfView) / 2)
	for _, d in deformes do
		for _, p in d.parts do
			if not formeV4[p] then formeV4[p] = { p.Size, p.CFrame } end
			p.CFrame += dep
		end
	end
end
-- la pile de textes reste collée au haut de l'objet quand sa hauteur change (écrasement, gel) ; pas de vibration
-- (avis de ChatGPT : texte et caméra sans vibration latérale, les chiffres restent lisibles). Avant deformer().
local function decalerPile(ry)
	if math.abs(ry - 1) < 0.002 then return end
	local pile = ui:FindFirstChild("Pile")
	if not (pile and pile.Visible) then return end
	local cf, taille = P.Oeuf:GetBoundingBox() -- forme de la v4
	local bas = cf.Y - taille.Y / 2
	local cam = workspace.CurrentCamera
	local a = cam:WorldToViewportPoint(Vector3.new(cf.X, bas + taille.Y, cf.Z))
	local b = cam:WorldToViewportPoint(Vector3.new(cf.X, bas + taille.Y * ry, cf.Z))
	pile.Position += UDim2.fromOffset(b.X - a.X, b.Y - a.Y)
end

-- Ressort du texte. Mesuré sur la référence : la pile reste collée au haut de l'œuf (la hauteur mesurée le donne déjà
-- à la v4) ; la ligne du poids prend +15 à +40 % en une image à chaque étape et revient en 0,25 s ; le gros mot ne
-- change plus de taille après 12,8 s. Essai 3 : le second gonflement (+10 %) était ajouté à toute la pile, et le couple
-- sommet-texte respirait moins que dans la référence (ChatGPT, écart n° 1). Essai 4 : seule la ligne du poids fait le
-- ressort, sur les clés de ChatGPT (+25 % à la 1re image, creux vers 0,23 s, regonfle à +10 % vers 0,54 s, posée à
-- 0,83 s), interpolées en cosinus d'un extrême au suivant (pas de freinage sur une clé de passage). Aux deux paliers,
-- la v4 pulse déjà le poids de +31 et +35 % au changement de couleur : seule la seconde moitié s'ajoute.
local ETAPES_TEXTE = { 9.80, 10.733, 11.567, 12.40, 13.267, 14.167, 15.033 }
local PULSE_V4 = { [11.567] = true, [13.267] = true }
local RESSORT_POIDS = { { 0, 1 }, { 1 / 24, 1.25 }, { 0.23, 1 }, { 0.54, 1.10 }, { 0.83, 1 } }
local function echellePoids(T)
	for i = #ETAPES_TEXTE, 1, -1 do
		local tp = ETAPES_TEXTE[i]
		local u = T - tp
		if u >= 0 then
			if u >= RESSORT_POIDS[#RESSORT_POIDS][1] or (PULSE_V4[tp] and u < 0.23) then return 1 end
			for j = 1, #RESSORT_POIDS - 1 do
				local a, b = RESSORT_POIDS[j], RESSORT_POIDS[j + 1]
				if u <= b[1] then
					local x = (u - a[1]) / (b[1] - a[1])
					if j > 1 then x = (1 - math.cos(x * math.pi)) / 2 end -- attaque linéaire
					return a[2] + (b[2] - a[2]) * x
				end
			end
		end
	end
	return 1
end
local function ressortPoids(T)
	local poids = ui:FindFirstChild("Pile") and ui.Pile:FindFirstChild("Weight")
	local e = poids and poids:FindFirstChildOfClass("UIScale")
	if e and ui.Pile.Visible then e.Scale *= echellePoids(T) end -- la v4 repose cette échelle à chaque image
end

-- Halo proche de la silhouette entre les frappes (ChatGPT, écart n° 2 : dans la référence, l'aura reste visible ; chez
-- nous, l'œuf retrouve vite ses couleurs ordinaires). La plaque radiale CoeurFinal de la v4 (1,9 × la largeur de
-- l'objet, derrière lui, éteinte avant COLOSSAL!) sert de 9,80 à 15,90 s : fond 35 %, +30 % à chaque étape, or doux.
local anneauxCoeur = {}
do
	local g = P:FindFirstChild("CoeurFinal") and P.CoeurFinal:FindFirstChildOfClass("SurfaceGui")
	if g then
		for _, f in g:GetChildren() do
			if f:IsA("Frame") then table.insert(anneauxCoeur, f) end
		end
	end
end
local HALO = { debut = 9.80, fin = 15.90, fond = 0.35, pulse = 0.30, couleur = Color3.fromHex("FFD25A") }
local function haloProche(T)
	if T < HALO.debut or T >= HALO.fin or #anneauxCoeur == 0 then return end
	local op = HALO.fond
	for _, tp in ETAPES_TEXTE do
		local u = T - tp
		if u >= 0 and u < 0.5 then op = math.max(op, HALO.fond + HALO.pulse * (1 - u / 0.5)) end
	end
	op *= math.clamp((T - HALO.debut) / 0.3, 0, 1)
	local a = op <= 0 and 0 or 1 - (1 - math.min(op, 0.97)) ^ (1 / #anneauxCoeur) -- comme plaqueRadiale de la v4
	for _, f in anneauxCoeur do
		f.BackgroundColor3 = HALO.couleur
		f.BackgroundTransparency = 1 - a
	end
end

-- Révélation finale (ChatGPT, écart n° 3 : LEGENDARY! et COLOSSAL! dominent un œuf noyé dans l'éclat). À COLOSSAL! :
-- LEGENDARY! passe à 78 % en 0,15 s et se rapproche (le nom aussi), et le remplissage clair de l'objet s'efface en
-- 0,55 s au lieu de 1,6 s, pour que son contour revienne plus tôt (éclat or et rayons de l'onde retirés au même coup).
local T_CLASSE = 15.90
local partsTeinte = {}
for _, d in deformes do
	if d.modele.Name == "OeufTeinte" then partsTeinte = d.parts end
end
local FIN_REMPLISSAGE = { { 0, 0.9 }, { 0.1, 0.55 }, { 0.2, 0.3 }, { 0.35, 0.12 }, { 0.55, 0 } }
local function finale(T)
	if T < T_CLASSE then return end
	local u = T - T_CLASSE
	local pile = ui:FindFirstChild("Pile")
	if pile and pile.Visible then
		local e = 1 - (1 - math.clamp(u / 0.15, 0, 1)) ^ 2
		local r, n = pile:FindFirstChild("Rarity"), pile:FindFirstChild("ItemName")
		local s = r and r:FindFirstChildOfClass("UIScale")
		if s then s.Scale *= 1 - 0.22 * e end
		if r then r.Position += UDim2.fromOffset(0, 10 * e) end
		if n then n.Position += UDim2.fromOffset(0, 18 * e) end
	end
	local o = 0
	for j = 1, #FIN_REMPLISSAGE - 1 do
		local a, b = FIN_REMPLISSAGE[j], FIN_REMPLISSAGE[j + 1]
		if u <= b[1] then
			o = a[2] + (b[2] - a[2]) * (u - a[1]) / (b[1] - a[1])
			break
		end
	end
	for _, pt in partsTeinte do
		if pt.Material == Enum.Material.Neon then pt.Transparency = math.max(pt.Transparency, 1 - o) end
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
	-- palier de poids qui claque : gerbe de paillettes et d'étoiles, onde au sol, éclat (en plus du flash de l'étape)
	local function bam()
		emet("Rafale.PaillettesRafale", 22); emet("Rafale.Etoiles", 10); emet("Rafale.Eclat", 1)
		emet("Onde.Onde", 1); emet("Onde.OndeRayons", 1)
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
			if _G.V5R_PALIERS then bam() end -- 99 → 100
		end },
		{ 12.40, function() emet("Rafale.Etoiles", 6); emet("Rafale.PaillettesRafale", 6) end },
		{ 13.267, function()
			-- avec les paliers, le rouge arrive avec le 1 000 : éclairs rouges au lieu d'orange
			eclairs(Color3.fromHex(_G.V5R_PALIERS and "F38270" or "F4B474"), 3); emet("Rafale.EclatOr", 1); emet("Rafale.Etoiles", 10)
			if _G.V5R_PALIERS then bam() end -- 999 → 1 000
		end },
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
		{ 15.90, function() -- COLOSSAL! (essai 4 : sans l'éclat or ni les rayons de l'onde, l'objet n'est plus noyé)
			eclairs(OR, 5)
			emet("Rafale.Eclat", 1); emet("Rafale.EtoilesOr", 1)
			emet("Rafale.PaillettesRafale", 24); emet("Rafale.Etoiles", 24)
			emet("Onde.Onde", 1)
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
			rendreForme()
			_G.OV4_FRAME(T) -- caméra, objet, textes, voiles, flashs d'écran, barres
			suivreOeuf() -- essai 4 : avant la déformation et la vibration, les effets ne tremblent plus avec l'objet
			local rx, ry, vib = pose(T)
			decalerPile(ry)
			deformer(rx, ry)
			vibrer(vib)
			ressortPoids(T)
			haloProche(T)
			finale(T)
			couper()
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
	rendreForme()
	return ("fini, %d images%s"):format(images, #erreurs > 0 and (", erreurs : " .. table.concat(erreurs, " | ")) or "")
end

_G.OV4_FRAME(4.10)
couper()
suivreOeuf()
return "prêt : video_capture start, puis « return _G.V5S_JOUER() »"

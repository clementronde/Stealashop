--[[ VFX-005 v5 : joue l'essai d'effets FX_v5 en temps réel, côté client, pendant un Play du LAB.
À lancer par le MCP (datamodel Client) après ouverture_v5_particules.luau. Rien n'est enregistré :
tout ce que ce code change disparaît à l'arrêt du Play.

Mode d'emploi (essai 1 du 2026-12-10, vidéo References/VFX/Apercus/2026-12-10_ouverture_v5/essai1) :
  1. Play dans le LAB (personne ne joue : aucun Roblox Player à l'écran) ;
  2. lancer CE fichier côté Client : il prépare le plan (caméra fixe, UI coupée, œuf seul) et range
     la séquence dans _G.V5_JOUER sans la jouer ;
  3. video_capture start, puis lancer côté Client « return _G.V5_JOUER() » (appel court : la capture
     garde au plus 30 s, un long code collé après le start mange ce temps), puis video_capture stop ;
  4. arrêter le Play ; en Edit : caméra Fixed, FOV 70, StarterGui.ShowDevelopmentGui = true.

Minutage calqué sur la référence (fiche 2026-12-09_ouverture_ref_mutation, section 2.7), resserré pour l'essai :
  0,00-0,75 assombrissement (×0,53 dans la référence) ;
  1,00 flash lavande : colonne lavande + rayon en biais, éclairs blancs, onde, étoiles ;
  2,13 révélation dorée : plus fort flash, colonne or et blanc, étoiles d'or, éclairs dorés, œuf doré ;
  2,45 et 3,00 rayons blancs fins en biais ;
  3,50 flash de rafale ;
  4,40 deux colonnes rose-blanc sur les côtés, éclairs roses ;
  5,30 final : le plus grand flash, retour de la lumière, très large colonne jaune ;
  7,6 fin.
Colonnes : apparition en une image, effacement en 0,3 à 0,55 s. Flashes : montée en une image, retombée en 0,25 s.
]]

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer
local char = lp.Character or lp.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart", 10)
if hrp then hrp.Anchored = true end
pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local pg = lp:WaitForChild("PlayerGui")
local cam = workspace.CurrentCamera

-- plan fixe de la référence vers T = 7 s (_G.OV4_FRAME du proto v4), tenu à chaque image
_G.V5_CAM = CFrame.lookAt(Vector3.new(-118.37, 2.03, -0.70), Vector3.new(-118, 1.49, 6))
_G.V5_ROT = 0
pcall(function() RunService:UnbindFromRenderStep("v5_cadre") end)
RunService:BindToRenderStep("v5_cadre", Enum.RenderPriority.Last.Value + 10, function()
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = 70
	cam.CFrame = _G.V5_CAM * CFrame.Angles(0, 0, math.rad(_G.V5_ROT or 0))
	for _, g in pg:GetChildren() do
		if g:IsA("ScreenGui") and g.Enabled then g.Enabled = false end
	end
end)
for _, e in game:GetService("Lighting"):GetChildren() do
	if e:IsA("BlurEffect") then e.Enabled = false end
end

local P = workspace:WaitForChild("_PROTO_OUVERTURE_V4", 10)
local fx = P:WaitForChild("FX_v5", 10)
if P:FindFirstChild("Ecran") then P.Ecran.UI.Enabled = false end

-- état de la référence à T ≈ 7 s : la caisse a éclaté, l'œuf est seul (côté client seulement)
local function montrer(m, v)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then d.LocalTransparencyModifier = v and 0 or 1 end
	end
end
montrer(P.BOX_Common, false)
montrer(P.Oeuf, true)
montrer(P.OeufTeinte, false)
montrer(P.OeufContour, false)
local function teinte(couleur, matiere, transp)
	for _, d in P.OeufTeinte:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			d.Color = couleur; d.Material = matiere; d.Transparency = transp; d.LocalTransparencyModifier = 0
		end
	end
end

_G.V5_JOUER = function()
	local LAVANDE = Color3.fromHex("C9B6F5")
	local OR = Color3.fromHex("FFD45A")
	local BLANC = Color3.new(1, 1, 1)
	local TEINTE_NUIT = Color3.fromRGB(150, 160, 215)
	local cc = cam:FindFirstChild("_v5_jeu") or Instance.new("ColorCorrectionEffect")
	cc.Name = "_v5_jeu"
	cc.Parent = cam

	local colonnes, flashs, secousses = {}, {}, {}
	local t0 = os.clock()
	local function maintenant() return os.clock() - t0 end
	local function regleColonne(ancre, visible) -- visible de 0 à 1, toujours fondue vers le haut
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
	local function colonne(nom, duree)
		local a = fx:FindFirstChild(nom)
		colonnes[a] = { maintenant(), duree }
		regleColonne(a, 1)
	end
	local function flash(force) table.insert(flashs, { maintenant(), force }) end
	local function secousse(duree, amp) table.insert(secousses, { maintenant(), duree, amp }) end
	local function emet(chemin, n)
		local e = fx
		for nom in string.gmatch(chemin, "[^%.]+") do e = e:FindFirstChild(nom) end
		e:Emit(n)
	end
	local function couleurEclairs(c)
		fx.Eclairs.Eclairs.Color = ColorSequence.new(c)
		fx.Eclairs.Eclairs2.Color = ColorSequence.new(c)
	end
	local function rythmeMontee(k)
		local base = { DisquesFlous = 2.2, Etincelles4 = 2.5, Anneaux = 1.0, Petales = 1.2, Paillettes = 2.0, Scintille = 1.6 }
		for nom, r in base do
			local e = fx.Montee:FindFirstChild(nom)
			if e then e.Rate = r * k; e.Enabled = k > 0 end
		end
	end

	-- départ : tout éteint sauf le calme du début
	for _, d in fx:GetDescendants() do
		if d:IsA("ParticleEmitter") then d.Enabled = false; d:Clear() end
	end
	for _, a in fx:GetChildren() do regleColonne(a, 0) end
	montrer(P.OeufTeinte, false)
	couleurEclairs(BLANC)
	rythmeMontee(0.5)
	fx.Coeur.Halo.Enabled = true
	fx.Coeur.Halo.Color = ColorSequence.new(BLANC)
	fx.Sol.DisqueSol.Enabled = true
	fx.Sol.DisqueSol.Color = ColorSequence.new(BLANC)

	local sombre = 0 -- -1 = retour de la lumière
	local evenements = {
		{ 1.00, function()
			flash(0.32); secousse(0.4, 0.35)
			colonne("ColLavande", 0.45); colonne("RayonBiaisLavande", 0.4)
			couleurEclairs(BLANC); emet("Eclairs.Eclairs", 2); emet("Eclairs.Eclairs2", 2)
			emet("Onde.Onde", 1); emet("Rafale.Etoiles", 10)
			fx.Coeur.Halo.Color = ColorSequence.new(LAVANDE); fx.Sol.DisqueSol.Color = ColorSequence.new(LAVANDE)
			rythmeMontee(0.8)
		end },
		{ 2.13, function()
			flash(0.5); secousse(0.6, 0.55)
			colonne("ColOr", 0.5)
			couleurEclairs(OR); emet("Eclairs.Eclairs", 3); emet("Eclairs.Eclairs2", 2)
			emet("Rafale.EtoilesOr", 1); emet("Rafale.EclatOr", 1); emet("Rafale.Eclat", 1)
			emet("Rafale.PaillettesRafale", 14); emet("Rafale.Etoiles", 12)
			emet("Onde.Onde", 1); emet("Onde.OndeRayons", 1)
			fx.Coeur.Halo.Color = ColorSequence.new(Color3.fromHex("FFF1C4")); fx.Sol.DisqueSol.Color = ColorSequence.new(OR)
			teinte(Color3.fromHex("FFD970"), Enum.Material.Neon, 0.45)
			rythmeMontee(1.4)
		end },
		{ 2.45, function() colonne("RayonFin1", 0.3) end },
		{ 3.00, function() colonne("RayonFin2", 0.3) end },
		{ 3.50, function()
			flash(0.28); secousse(0.35, 0.3)
			emet("Rafale.EclatOr", 1); emet("Rafale.Etoiles", 8); emet("Rafale.PaillettesRafale", 8)
			emet("Eclairs.Eclairs", 2)
		end },
		{ 4.40, function()
			flash(0.32); secousse(0.4, 0.35)
			colonne("ColRoseG", 0.45); colonne("ColRoseD", 0.45)
			couleurEclairs(Color3.fromHex("FF8FC8")); emet("Eclairs.Eclairs", 2); emet("Eclairs.Eclairs2", 2)
			emet("Rafale.EtoilesOr", 1); emet("Rafale.Etoiles", 12); emet("Onde.Onde", 1)
		end },
		{ 5.30, function()
			flash(0.6); secousse(0.43, 0.6)
			sombre = -1
			colonne("ColFinale", 0.55)
			couleurEclairs(OR); emet("Eclairs.Eclairs", 3); emet("Eclairs.Eclairs2", 3)
			emet("Rafale.Eclat", 1); emet("Rafale.EclatOr", 1); emet("Rafale.EtoilesOr", 1)
			emet("Rafale.PaillettesRafale", 24); emet("Rafale.Etoiles", 24)
			emet("Onde.Onde", 1); emet("Onde.OndeRayons", 1)
			rythmeMontee(2.0)
		end },
		{ 6.30, function() rythmeMontee(0) end },
	}

	task.wait(0.6)
	local prochain = 1
	t0 = os.clock()
	local images = 0
	while maintenant() < 7.6 do
		local t = maintenant()
		while evenements[prochain] and evenements[prochain][1] <= t do
			evenements[prochain][2]()
			prochain += 1
		end
		-- assombrissement de 0 à 0,75 s, retour en 0,35 s au final
		local niv = sombre == -1 and math.max(0, 1 - (t - 5.3) / 0.35) or math.clamp(t / 0.75, 0, 1)
		local f = 0
		for _, fl in flashs do
			local dt = t - fl[1]
			if dt >= 0 and dt < 0.25 then f += fl[2] * (1 - dt / 0.25) ^ 2 end
		end
		cc.Brightness = -0.14 * niv + f
		cc.Contrast = 0.05 * niv
		cc.TintColor = BLANC:Lerp(TEINTE_NUIT, niv)
		for a, c in colonnes do
			local dt = t - c[1]
			if dt > 1 / 30 then
				local v = math.clamp(1 - (dt - 1 / 30) / c[2], 0, 1)
				regleColonne(a, v)
				if v <= 0 then colonnes[a] = nil end
			end
		end
		local rot = 0
		for _, s in secousses do
			local dt = t - s[1]
			if dt >= 0 and dt < s[2] then rot += math.sin(dt * 55) * s[3] * (1 - dt / s[2]) end
		end
		_G.V5_ROT = rot
		images += 1
		RunService.RenderStepped:Wait()
	end
	_G.V5_ROT = 0
	cc:Destroy()
	return "fini, " .. images .. " images"
end

task.wait(1)
return "prêt : video_capture start, puis « return _G.V5_JOUER() »"

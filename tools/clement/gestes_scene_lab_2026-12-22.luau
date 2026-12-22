-- Steal a Shop, animation (22/12) : LES GESTES DU JOUEUR FILMÉS DANS STUDIO, vrai avatar, vrai décor (règle de Clément). LAB, en Edit, sans Play.
-- Module : gestes_scene_lancer_2026-12-22.luau le charge depuis le contenu local de Studio (Guards/_scripts/gestes_studio_prepare.py l'y pose).
--   M.verifier()       ne crée rien : décor, fichiers, place devant la vitrine, couloir de course libre, coupelle à os importée ou non.
--   M.monter()         crée l'avatar, la ventouse molle, l'objet et la copie du comptoir dans Workspace/_PROTO_GESTES.
--   M.controle()       mesure sur le vrai avatar : articulations, contact avec la vitre, pieds, écart ventouse-corps.
--   M.fige(plan, t)    pose une image (plans "A" à "J") et la caméra.   M.film({"A", …}) joue les plans, un clap magenta avant chacun.
--   M.nettoyer()       retire tout et rend la caméra. Toujours à la fin.
-- Rien d'existant n'est changé : ni magasin, ni boutique, ni vendeur, ni outil, ni lumière. Rien n'est publié.
-- v2 (22/12, après studio_v2) : le film montre TROIS PROPOSITIONS qui ne sont pas dans le jeu : fissures au point d'impact (FX_Fissures_1..3),
--   objet qui monte avec les mains jusqu'à la tête (posé au marqueur Grab), vendeur au bandana relevé (vendeur_bandana_mains_2026-12-22.luau, sur la copie seulement).
--   Bouffée d'air plus petite et plus courte ; la coupelle ne traverse plus la vitre ; cadrages et décor du comptoir repris de studio_v2.
-- v3 (22/12, après studio_v3) : les mains touchent l'objet dès le contact et ne le quittent plus, il ne tourne plus sur lui-même ; ventouse levée dans le cadre ;
--   fissures posées par fissures_pose_2026-12-22.luau, le fichier donné à Cantin : porte de boutique (K) et bord d'une vitrine d'une autre zone (L).
--   RÈGLE DE LA JOIE : A à D, le dernier coup casse la vitre, la joie suit. K et L, trois coups qui ne cassent pas : aucune joie.
--   La vraie vitre n'est jamais modifiée : cachée par LocalTransparencyModifier (jamais enregistré), rendue par M.nettoyer().
-- Plans, 25 s, puis 5 s pour K et L : A/B poings, C/D ventouse, E/F prendre et poser, G/H course portée, I/J vendeur (le premier de côté, le second de dos).
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Provider = game:GetService("KeyframeSequenceProvider")
local AssetService = game:GetService("AssetService")
assert(game.GameId == 10779757060, "LAB seulement")
assert(RunService:IsEdit(), "en Edit seulement")

local CONTENU = "rbxasset://textures/StealAShopGestes/@@VERSION@@/"
local DOSSIER = "_PROTO_GESTES"
local LOIN = Vector3.new(0, 0, 3000) -- copie du comptoir et de ses alentours
local FICHIERS = {
	Jab = "Player_Hit_Fists_Jab_Full", Hook = "Player_Hit_Fists_Hook_Full", Finish = "Player_Hit_Fists_Finish",
	VStick = "Player_Hit_Plunger_Stick_Full", VJab = "Player_Hit_Plunger_Jab_Full", VFinish = "Player_Hit_Plunger_Finish",
	Grab = "Player_Grab", Place = "Player_Place", CarryIdle = "Player_CarryIdle", CarryRun = "Player_CarryRun",
	Vendeur = "Vendor_Idle", Splat = "Ventouse_Splat",
}
local COUPS = { A = { "Jab", "Hook", "Finish" }, C = { "VStick", "VJab", "VFinish" }, K = { "Jab", "Hook", "Jab" } }
local SERIE = { A = "A", B = "A", C = "C", D = "C", K = "K", L = "K" }
local ECRASE = { VStick = 0.27, VJab = 0.27, VFinish = 0.33 } -- la coupelle s'écrase d'autant : on s'approche d'autant
local HEAD_GAP = 0.25 -- Balance.Carry.HeadGap
local VITESSE, REF, MAX_RATE = 44.8, 16, 2 -- voleur : 16 x 2 x 1,4 ; AnimFeel.Run.RefSpeed ; MaxRate proposé
local OBJET = "ITM_Z1_PastequeMewing"
-- du présentoir (0) à la tête (1), où en est l'écart entre l'objet et les mains : il suit les mains, contourne la tête par devant, puis se pose dessus
local TRAJET = { U = { 0, 0.25, 0.5, 0.625, 0.75, 0.875, 1 }, Haut = { 0, 0.17, 0.33, 0.51, 0.78, 0.94, 1 }, Fond = { 0, -0.08, -0.39, -0.62, -0.48, 0.2, 1 } }
local DEPART = 0.067 -- secondes après le début de Place : les mains quittent la tête
local SAISIE = 0.10 -- secondes après le début de Grab : les mains sont sur l'objet (marqueur « Lift » demandé à Cantin) ; au marqueur Grab, elles sont sur la tête
local assets = game.ReplicatedStorage.Assets
local map = workspace.Map
local M = {}
local X: any = nil

-- ---------------------------------------------------------------- animations locales
local suites: { [string]: KeyframeSequence } = {}
local ids: { [string]: string } = {}
local marques: { [string]: { [string]: number } } = {}
local images: { [string]: any } = {}
local function charger()
	for nom, fichier in FICHIERS do
		if suites[nom] then
			continue
		end
		local ks = game:GetObjects(CONTENU .. fichier .. ".rbxmx")[1] :: KeyframeSequence
		assert(ks and ks:IsA("KeyframeSequence"), "animation illisible : " .. fichier)
		suites[nom], ids[nom], marques[nom], images[nom] = ks, Provider:RegisterKeyframeSequence(ks), {}, {}
		for _, kf in ks:GetKeyframes() do
			local poses = {}
			for _, d in kf:GetDescendants() do
				if d:IsA("Pose") then
					poses[d.Name] = d.CFrame
				elseif d:IsA("KeyframeMarker") then
					marques[nom][d.Name] = kf.Time
				end
			end
			table.insert(images[nom], { t = kf.Time, poses = poses })
		end
		table.sort(images[nom], function(a, b)
			return a.t < b.t
		end)
	end
end
local function duree(nom: string): number
	return images[nom][#images[nom]].t
end

-- ---------------------------------------------------------------- outils
local function cacher(v: BasePart, oui: boolean) -- la vraie vitre et ses reflets, à l'écran seulement
	for _, x in { v, table.unpack(v:GetDescendants()) } do
		if x:IsA("BasePart") or x:IsA("Decal") then
			(x :: any).LocalTransparencyModifier = if oui then 1 else 0
		end
	end
end
local function neutre(p: BasePart, ancre: boolean)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = ancre, false, false, false
end
local function propre(racine: Instance)
	for _, d in racine:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("ProximityPrompt") or d:IsA("BallSocketConstraint") or d:IsA("NoCollisionConstraint") then
			d:Destroy()
		end
	end
	for _, d in { racine, table.unpack(racine:GetDescendants()) } do
		for _, tag in CollectionService:GetTags(d) do
			CollectionService:RemoveTag(d, tag)
		end
	end
end
local function souder(a: BasePart, b: BasePart, nom: string, c0: CFrame, c1: CFrame)
	local w = Instance.new("Weld")
	w.Name, w.Part0, w.Part1, w.C0, w.C1 = nom, a, b, c0, c1
	w.Parent = b
	return w
end
-- en Edit, une AnimationConstraint ne bouge pas les pièces : la copie passe en Motor6D, mêmes attaches, mêmes noms
local function rig(m: Model, ancre: boolean): any
	local joints: { [string]: any } = {}
	for _, d in m:GetDescendants() do
		if d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
			local j = Instance.new("Motor6D")
			j.Name, j.C0, j.C1 = d.Name, d.Attachment0.CFrame, d.Attachment1.CFrame
			j.Part0, j.Part1 = d.Attachment0.Parent :: BasePart, d.Attachment1.Parent :: BasePart
			local p1 = j.Part1 :: BasePart
			d:Destroy()
			j.Parent = p1
			joints[p1.Name] = j
		elseif d:IsA("Motor6D") and d.Part1 then
			joints[d.Part1.Name] = d
		end
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			neutre(d, d.Name == "HumanoidRootPart")
		end
	end
	local h = m:FindFirstChildOfClass("Humanoid") :: Humanoid
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	local hrp = m:FindFirstChild("HumanoidRootPart") :: BasePart
	hrp.Transparency = 1
	local animator = h:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = h
	end
	return { m = m, hrp = hrp, joints = joints, animator = animator, haut = h.HipHeight + hrp.Size.Y / 2, pistes = {} }
end
local function piste(G: any, nom: string, id: string?): AnimationTrack
	local tr = G.pistes[nom]
	if not tr then
		local a = Instance.new("Animation")
		a.AnimationId = id or ids[nom]
		tr = G.animator:LoadAnimation(a)
		G.pistes[nom] = tr
		local t0 = os.clock()
		while tr.Length <= 0 and os.clock() - t0 < 6 do
			task.wait()
		end
	end
	return tr
end
local function arreter(G: any)
	for _, tr in G.pistes do
		tr:Stop(0)
	end
	G.animator:StepAnimations(0)
end
-- ce que la boîte d'une pièce avance le plus dans la direction dir, depuis le point o
local function avancee(p: BasePart, o: Vector3, dir: Vector3): number
	local c, s = p.CFrame, p.Size / 2
	return (c.Position - o):Dot(dir) + math.abs(c.RightVector:Dot(dir)) * s.X + math.abs(c.UpVector:Dot(dir)) * s.Y + math.abs(c.LookVector:Dot(dir)) * s.Z
end
-- premier objet VISIBLE sur le trajet (les murs invisibles de la map sont passés ; nos personnages ne comptent pas, CanQuery = false)
local function rayon(o: Vector3, vers: Vector3): RaycastResult?
	local passes: { Instance } = {}
	for _ = 1, 20 do
		local p = RaycastParams.new()
		p.FilterType = Enum.RaycastFilterType.Exclude
		p.FilterDescendantsInstances = passes
		local r = workspace:Raycast(o, vers, p)
		if not r or r.Instance.Transparency < 0.9 then
			return r
		end
		table.insert(passes, r.Instance)
	end
	return nil
end
local function sol(x: number, z: number, y: number?): number
	local r = rayon(Vector3.new(x, y or 12, z), Vector3.new(0, -40, 0))
	return if r then r.Position.Y else 0.45
end

-- ---------------------------------------------------------------- lieux lus dans la vraie map
local function vitrine(): any
	local w = map.Zone_1.STORE_Z1_Superette.Window :: BasePart
	local face = w.Position.Z - w.Size.Z / 2 -- la rue est du côté -Z
	for _, dx in { 0, -4, 4, -8, 8, -12, 12, -16, 16 } do -- la première place où rien ne cache la vitre
		local libre = true
		for _, y in { 2.5, 4, 5.5 } do
			for _, e in { -1.6, 0, 1.6 } do
				local r = rayon(Vector3.new(w.Position.X + dx + e, y, face - 9), Vector3.new(0, 0, 12))
				libre = libre and r ~= nil and r.Instance == w
			end
		end
		if libre then
			return { w = w, x = w.Position.X + dx, z = face, sol = sol(w.Position.X + dx, face - 4), libre = true }
		end
	end
	return { w = w, x = w.Position.X, z = face, sol = sol(w.Position.X, face - 4), libre = false }
end
-- deux autres vitres du jeu, pour les fissures : un vantail de boutique de joueur, et le bord d'une vitrine de la zone 3
local function autreVitre(vitres: { BasePart }, cible: BasePart, n: Vector3, ecarts: { number }): any
	local d = Vector3.new(0, 1, 0):Cross(n)
	local s = cible.Size
	local e = math.min(s.X, s.Z) / 2
	local dernier
	for _, dx in ecarts do
		local pt = cible.Position + n * e + d * dx
		local libre = true
		for _, y in { 2.5, 4, 5.5 } do
			local o = Vector3.new(pt.X, y, pt.Z)
			local r = rayon(o + n * 8, n * -10)
			libre = libre and r ~= nil and r.Instance == cible
		end
		local f = pt + n * 3
		local y = sol(f.X, f.Z)
		dernier = { vitres = vitres, pt = Vector3.new(pt.X, y, pt.Z), n = n, d = d, sol = y, libre = libre }
		if libre then
			break
		end
	end
	return dernier
end
local function porte(): any
	local boutique = map.Hub.Shops.PLOT_Shop_03
	local g, d = boutique.PlotDoor.Window.Leaf_L.Glass :: BasePart, boutique.PlotDoor.Window.Leaf_R.Glass :: BasePart
	local n = g.CFrame.LookVector
	n = if (boutique.Rayon_01.DisplayStand_02.Position - g.Position):Dot(n) > 0 then -n else n
	local vers = (d.Position - g.Position):Dot(Vector3.new(0, 1, 0):Cross(n)) -- le coup tombe près du montant du milieu
	return autreVitre({ g, d }, g, n, { math.sign(vers) * 2.6, 0 })
end
local function bord(): any
	local w = map.Zone_3.STORE_Z3_MagasinNord.Window :: BasePart
	return autreVitre({ w }, w, Vector3.new(0, 0, -1), { 21, -21, 18, -18, 14, -14 })
end
local function presentoir(): any
	local r = map.Hub.Shops.PLOT_Shop_03.Rayon_01
	local s, p = r.DisplayStand_02 :: BasePart, r.CollectPad_02 :: BasePart
	local devant = Vector3.new(p.Position.X - s.Position.X, 0, p.Position.Z - s.Position.Z).Unit
	local haut = s.Position.Y + s.Size.Y / 2
	local pied = s.Position + devant * (s.Size.Z / 2 + 1.0)
	return { haut = Vector3.new(s.Position.X, haut, s.Position.Z), devant = devant, pied = Vector3.new(pied.X, sol(pied.X, pied.Z, haut + 3), pied.Z) }
end
-- couloir de course : 70 studs droit devant la superette, sans obstacle, ni pour lui ni pour la caméra
local function couloir(): any
	local x = map.Zone_1.STORE_Z1_Superette.Window.Position.X + 34
	for _, z in { 0, 8, -8, 16, -16, 24, -24, 32 } do
		local libre = true
		for _, e in { -2.5, 0, 2.5, 7, 13 } do
			for _, y in { 2, 4.5, 7 } do
				libre = libre and rayon(Vector3.new(x + 16, y, z + e), Vector3.new(-90, 0, 0)) == nil
			end
		end
		if libre then
			return { x = x, z = z, sol = sol(x, z), fin = sol(x - 66, z), libre = true }
		end
	end
	return { x = x, z = 0, sol = sol(x, 0), fin = sol(x - 66, 0), libre = false }
end
local function importee(): MeshPart? -- la coupelle à 17 os, si quelqu'un a importé le FBX
	for _, lieu in { workspace, game.ServerStorage } do
		for _, d in lieu:GetDescendants() do
			if d:IsA("MeshPart") and d.Name ~= "Coupelle_molle" and d:FindFirstChild("Coupelle", true) then
				return d
			end
		end
	end
	return nil
end

-- ---------------------------------------------------------------- la ventouse : vraie pièce Handle, coupelle molle
local function ventouse(G: any, d: Instance)
	local source = assets.Tools.TOOL_Ventouse
	local manche, tete0 = source.Handle:Clone() :: BasePart, source.Head :: MeshPart
	for _, x in manche:GetChildren() do
		if x:IsA("JointInstance") or x:IsA("WeldConstraint") then
			x:Destroy()
		end
	end
	neutre(manche, false)
	manche.Name, manche.Parent = "Manche", d
	local rel = (source.Handle :: BasePart).CFrame:ToObjectSpace(tete0.CFrame)
	local V: any = { manche = manche }
	local fbx = importee()
	local tete: MeshPart
	if fbx then -- test d'import : les os et l'animation Splat sont joués par Studio
		local prov = Instance.new("Model")
		tete = fbx:Clone()
		tete.Parent = prov
		prov:ScaleTo(tete0.Size.Y / tete.Size.Y)
		tete.Parent = d
		prov:Destroy()
		V.mode = "FBX importé"
	else -- pas d'import : même maillage, mêmes os et mêmes poses, calculés ici sommet par sommet
		local data = game:GetService("HttpService"):JSONDecode((game:GetObjects(CONTENU .. "coupelle.rbxmx")[1] :: any).Value)
		local em = AssetService:CreateEditableMesh()
		local vs, uv = {}, {}
		for i, v in data.v do
			vs[i] = em:AddVertex(Vector3.new(v[1], v[2], v[3]))
		end
		for i, u in data.uv do
			uv[i] = em:AddUV(Vector2.new(u[1], u[2]))
		end
		for _, f in data.f do
			local id = em:AddTriangle(vs[f[1]], vs[f[2]], vs[f[3]])
			em:SetFaceUVs(id, { uv[f[4]], uv[f[5]], uv[f[6]] })
		end
		tete = AssetService:CreateMeshPartAsync(Content.fromObject(em))
		V.mode, V.em, V.vs, V.data = "maillage calculé (FBX pas importé)", em, vs, data
	end
	tete.Name = "Coupelle_molle"
	tete.TextureID, tete.Material, tete.Color, tete.Transparency = tete0.TextureID, tete0.Material, tete0.Color, tete0.Transparency
	V.taille, V.attendue = tete.Size, tete0.Size
	neutre(tete, false)
	tete.Parent = d
	souder(manche, tete, "CoupelleWeld", rel, CFrame.new())
	local main = G.m:FindFirstChild("RightHand") :: BasePart
	local prise = main:FindFirstChild("RightGripAttachment") :: Attachment
	V.weld = souder(main, manche, "RightGrip", prise.CFrame, source.Grip)
	V.tete = tete
	if fbx then
		local c = Instance.new("AnimationController")
		c.Parent = tete
		local a = Instance.new("Animator")
		a.Parent = c
		V.corps = { animator = a, pistes = {} }
		V.splat = piste(V.corps, "Splat")
	end
	-- la vraie bouffée d'air, avec sa vraie texture (fichier local tant qu'elle n'est pas publiée)
	V.air = game:GetObjects(CONTENU .. "FX_VentouseAir.rbxmx")[1]
	V.air.Parent = d
	V.emetteur = V.air:FindFirstChildWhichIsA("ParticleEmitter", true)
	V.emetteur.Texture = CONTENU .. "FX_Air_Doux.png"
	return V
end
-- la vague, t secondes après l'Impact (nil : au repos)
local function vague(V: any, t: number?)
	if V.splat then
		if t and t <= V.splat.Length then
			if not V.splat.IsPlaying then
				V.splat:Play(0, 1, 0)
			end
			V.splat.TimePosition = math.min(t, V.splat.Length - 1e-3)
		else
			V.splat:Stop(0)
		end
		V.corps.animator:StepAnimations(0)
		return
	end
	local L = images.Splat
	local actif = t ~= nil and t < L[#L].t
	if not actif and V.repos then
		return
	end
	V.repos = not actif
	local poses = {}
	if actif then
		local i = 1
		while i < #L - 1 and L[i + 1].t <= t :: number do
			i += 1
		end
		local u = math.clamp(((t :: number) - L[i].t) / (L[i + 1].t - L[i].t), 0, 1)
		for j, nom in V.data.os do
			local a, b = L[i].poses[nom], L[i + 1].poses[nom]
			poses[j] = if a and b then a:Lerp(b, u) else CFrame.new()
		end
	end
	for i, v in V.data.v do
		local p = Vector3.new(v[1], v[2], v[3])
		if actif then
			local s = Vector3.zero
			for _, w in V.data.w[i] do
				local r = V.data.repos[w[1]]
				local o = Vector3.new(r[1], r[2], r[3])
				s += (o + poses[w[1]] * (p - o)) * w[2]
			end
			p = s
		end
		V.em:SetPosition(V.vs[i], p)
	end
end
local function porter(V: any, oui: boolean) -- hors des plans ventouse, elle attend sous la map
	V.weld.Enabled = oui
	V.manche.Anchored = not oui
	if not oui then
		V.manche.CFrame = CFrame.new(X.vitre.x, -150, X.vitre.z)
	end
end

-- ---------------------------------------------------------------- caméra : première position sans mur entre elle et le sujet
local function camera(cible: Vector3, choix: { Vector3 }): Vector3
	local mieux, dist = nil, -1
	for _, c in choix do
		local v = c - cible
		local r = rayon(cible, v)
		if not r then
			return c
		end
		local l = (r.Position - cible).Magnitude * 0.92
		if l > dist then
			mieux, dist = cible + v.Unit * l, l
		end
	end
	return mieux :: Vector3
end
local function cadrer(pos: Vector3, cible: Vector3, f: number)
	local v = workspace.CurrentCamera.ViewportSize
	-- le montage coupe les 158 pixels de droite (cube d'orientation de Studio) : on ouvre un peu et on tourne d'autant
	local large = math.min(v.X - 158, v.Y * 16 / 9)
	local tan = math.tan(math.rad(f) / 2) * v.Y / (large * 9 / 16)
	local cote = math.atan((v.X - large) / v.Y * tan)
	X.cam, X.fov = CFrame.lookAt(pos, cible) * CFrame.Angles(0, -cote, 0), math.deg(2 * math.atan(tan))
end
function M.nettoyer(): string
	pcall(function()
		RunService:UnbindFromRenderStep("GESTES_Cam")
	end)
	local d = workspace:FindFirstChild(DOSSIER)
	if d then
		d:Destroy()
	end
	cacher(map.Zone_1.STORE_Z1_Superette.Window, false)
	X = nil
	local g = _G.GESTES_CAMERA
	if g then
		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView, cam.CFrame, cam.Focus = g[3], g[1], g[2]
		game:GetService("StarterGui").ShowDevelopmentGui = g[4]
		_G.GESTES_CAMERA = nil
	end
	task.delay(1, function()
		workspace.CurrentCamera.CameraType = Enum.CameraType.Fixed
	end)
	return "scène retirée, caméra rendue ; reste dans Workspace : " .. tostring(workspace:FindFirstChild(DOSSIER))
end
local function brancherCamera()
	local cam = workspace.CurrentCamera
	local sg = game:GetService("StarterGui")
	_G.GESTES_CAMERA = _G.GESTES_CAMERA or { cam.CFrame, cam.Focus, cam.FieldOfView, sg.ShowDevelopmentGui }
	sg.ShowDevelopmentGui = false
	pcall(function()
		RunService:UnbindFromRenderStep("GESTES_Cam")
	end)
	cam.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep("GESTES_Cam", Enum.RenderPriority.Last.Value + 50, function()
		if X and X.cam then
			cam.FieldOfView, cam.CFrame, cam.Focus = X.fov, X.cam, X.cam * CFrame.new(0, 0, -10)
		end
	end)
end

-- ---------------------------------------------------------------- lecture seule
function M.verifier(): string
	charger()
	local out = {}
	local function dit(...)
		table.insert(out, (string.format(...)))
	end
	for nom, f in FICHIERS do
		local m = {}
		for k, t in marques[nom] do
			table.insert(m, ("%s %.3f"):format(k, t))
		end
		dit("%s : %d images, %.2f s, boucle %s, %s, %s", f, #images[nom], duree(nom), tostring(suites[nom].Loop), tostring(suites[nom].Priority), table.concat(m, " "))
	end
	local v, p, c = vitrine(), presentoir(), couloir()
	dit("vitrine : x %.1f, face z %.2f, sol %.2f, dégagée %s", v.x, v.z, v.sol, tostring(v.libre))
	for nom, l in { ["porte de boutique (K)"] = porte(), ["bord de vitrine, zone 3 (L)"] = bord() } do
		dit("%s : au sol %s, dégagée %s", nom, tostring(l.pt), tostring(l.libre))
	end
	dit("présentoir : dessus %s, joueur en %s", tostring(p.haut), tostring(p.pied))
	dit("course : z %.0f, sol %.2f au départ et %.2f à l'arrivée, dégagée %s", c.z, c.sol, c.fin, tostring(c.libre))
	dit("objet %s : %s", OBJET, tostring(assets.Items.Zone_1:FindFirstChild(OBJET) ~= nil))
	dit("vendeur : %s", tostring(map.Hub.Stalls.ENV_Hub_WeaponStall:FindFirstChild("Vendor_Weapons") ~= nil))
	local ok, e = pcall(function()
		return AssetService:CreateEditableMesh()
	end)
	dit("maillage calculé possible : %s", if ok and e then "oui" else "NON, " .. tostring(e))
	dit("coupelle à os : %s", if importee() then "FBX importé, test d'import possible" else "FBX PAS importé : le film se fait quand même, le test d'import reste à faire")
	return table.concat(out, "\n")
end

-- ---------------------------------------------------------------- mise en place
local function piece(nom: string, taille: Vector3, cf: CFrame, couleur: string, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = nom, taille, cf, Color3.fromHex(couleur), Enum.Material.Neon
	neutre(p, true)
	p.Parent = parent
	return p
end
local function comptoir(d: Instance): any
	local vrai = map.Hub.Stalls.ENV_Hub_WeaponStall.Vendor_Weapons :: Model
	local centre, avant = (vrai :: any).HumanoidRootPart.CFrame, vrai:GetPivot()
	local lot = Instance.new("Folder")
	lot.Name, lot.Parent = "Comptoir_copie", d
	-- tout le décor du hub à moins de 130 studs, vendeur exclu, copié à l'écart (9 000 pièces au plus)
	local p = OverlapParams.new()
	p.FilterType = Enum.RaycastFilterType.Include
	p.FilterDescendantsInstances = { map.Hub }
	p.MaxParts = 9000
	local n, pris = 0, {}
	for _, x in workspace:GetPartBoundsInRadius(centre.Position, 130, p) do
		pris[x] = true
	end
	for x in pris do
		local a, dedans = x.Parent, false
		while a and a ~= map do
			dedans = dedans or pris[a] == true
			a = a.Parent
		end
		if not dedans and not x:IsDescendantOf(vrai) and x.Archivable then
			local c = x:Clone()
			propre(c)
			if c:IsA("BasePart") then
				neutre(c, true)
			end
			for _, y in c:GetDescendants() do
				if y:IsA("JointInstance") or y:IsA("Constraint") or y:IsA("WeldConstraint") then
					y:Destroy()
				elseif y:IsA("BasePart") then
					neutre(y, true)
					y.CFrame += LOIN
					y.CanQuery = true
				end
			end
			c.CFrame += LOIN
			c.CanQuery = true -- la caméra évite les murs de la copie
			c.Parent = lot
			n += 1
		end
	end
	local m = vrai:Clone()
	propre(m)
	for _, x in m:GetDescendants() do
		if x:IsA("JointInstance") and not (x.Part0 and x.Part1 and x.Part0:IsDescendantOf(m) and x.Part1:IsDescendantOf(m)) then
			x:Destroy() -- jamais de soudure vers l'original
		end
	end
	m.Name, m.Parent = "Vendeur", d
	local corriger = (loadstring :: any)((game:GetObjects(CONTENU .. "vendeur.rbxmx")[1] :: any).Value, "vendeur")("fonction")
	M.vendeur = corriger(m) -- la proposition, sur la copie seulement
	local G = rig(m, true)
	G.hrp.CFrame = centre + LOIN
	piste(G, "Vendeur")
	assert((vrai:GetPivot().Position - avant.Position).Magnitude < 1e-3, "le vrai vendeur a bougé")
	return { G = G, cf = centre + LOIN, n = n }
end
-- où mettre le joueur pour que chaque coup touche la vitre juste à l'Impact
local function mesurer(G: any, V: any, nom: string): number
	arreter(G)
	G.hrp.CFrame = CFrame.new(0, 50, 0)
	porter(V, ECRASE[nom] ~= nil)
	local tr = piste(G, nom)
	tr:Play(0, 1, 0)
	tr.TimePosition = marques[nom].Impact
	G.animator:StepAnimations(0)
	local o, dir = G.hrp.Position, Vector3.new(0, 0, -1)
	local a = 0
	if ECRASE[nom] then
		a = avancee(V.tete, o, dir) - ECRASE[nom]
	else -- le poing avance encore un peu pendant l'arrêt : le plus loin des trois images qui suivent
		for i = 0, 3 do
			tr.TimePosition = marques[nom].Impact + i / 30
			G.animator:StepAnimations(0)
			a = math.max(a, avancee(G.m.RightHand, o, dir), avancee(G.m.LeftHand, o, dir))
		end
	end
	arreter(G)
	return a
end
local function surTete(): CFrame -- sa place d'aujourd'hui sur la tête, mais il garde le sens qu'il a sur le présentoir : face à celui qui le prend
	local tete = X.G.m.Head :: BasePart
	return tete.CFrame * CFrame.new(0, tete.Size.Y / 2 + HEAD_GAP, 0) * CFrame.Angles(0, math.pi, 0)
end
function M.monter(): string
	charger()
	local ancien = workspace:FindFirstChild(DOSSIER)
	if ancien then
		ancien:Destroy()
	end
	X = nil
	local v, p, c = vitrine(), presentoir(), couloir()
	local d = Instance.new("Folder")
	d.Name, d.Parent = DOSSIER, workspace
	X = { d = d, vitre = v, stand = p, route = c, autres = { K = porte(), L = bord() } }
	-- l'avatar de départ de Roblox (bacon hair), corps classique
	local desc = Instance.new("HumanoidDescription")
	desc.HairAccessory, desc.Shirt, desc.Pants = "63690008", 382538295, 382537569
	desc.BodyTypeScale, desc.ProportionScale = 0, 0
	for _, k in { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do
		(desc :: any)[k] = Color3.fromHex("CC8E69")
	end
	local m = game:GetService("Players"):CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
	propre(m)
	m.Name, m.Parent = "Joueur", d
	local G = rig(m, true)
	G.hrp.CFrame = CFrame.new(v.x, v.sol + G.haut, v.z - 5) * CFrame.Angles(0, math.pi, 0)
	X.G = G
	for nom in FICHIERS do
		if nom ~= "Vendeur" and nom ~= "Splat" then
			piste(G, nom)
		end
	end
	-- jambes : les animations de base de Roblox, comme en jeu ; pour la course, repli sur la nôtre
	for nom, id in { Repos = "rbxassetid://507766388", Course = "rbxassetid://913376220" } do
		pcall(piste, G, nom, id)
	end
	if not (G.pistes.Course and G.pistes.Course.Length > 0) then
		local t = assets.Animations.Player:FindFirstChild("TreadmillRun")
		G.pistes.Course = nil
		if t then
			pcall(piste, G, "Course", t.AnimationId)
		end
	end
	for _, nom in { "Repos", "Course" } do
		if G.pistes[nom] then
			G.pistes[nom].Priority, G.pistes[nom].Looped = Enum.AnimationPriority.Core, true
		end
	end
	local V = ventouse(G, d)
	X.V = V
	X.portee = {}
	for _, liste in COUPS do
		for _, nom in liste do
			X.portee[nom] = mesurer(G, V, nom)
		end
	end
	porter(V, false)
	-- fissures : posées au premier impact par le fichier donné à Cantin ; les images sont chargées d'avance
	X.poser = (loadstring :: any)((game:GetObjects(CONTENU .. "fissures.rbxmx")[1] :: any).Value, "fissures")()
	X.images = {}
	for i = 1, 3 do
		X.images[i] = CONTENU .. "FX_Fissures_" .. i .. ".png"
	end
	local essai = X.poser({ v.w }, v.w.Position, v.w.Position - Vector3.new(0, 0, 9), X.images)
	pcall(function()
		game:GetService("ContentProvider"):PreloadAsync(essai.vues)
	end)
	essai.piece:Destroy()
	-- les vrais éclats de cette vitrine, copiés : ils partent vers l'intérieur du magasin au coup qui casse
	X.eclats = {}
	local lot = Instance.new("Folder")
	lot.Name, lot.Parent = "Eclats", d
	for i, x in map.Zone_1.STORE_Z1_Superette.WindowFractured:GetChildren() do
		if x:IsA("BasePart") then
			local e, h = x:Clone(), Random.new(i)
			neutre(e, true)
			e.Parent, e.Transparency = lot, 1
			table.insert(X.eclats, { p = e, cf = x.CFrame, v = Vector3.new(h:NextNumber(-5, 5), h:NextNumber(-1, 6), h:NextNumber(6, 15)), axe = Vector3.new(h:NextNumber(-1, 1), h:NextNumber(-1, 1), 0.3).Unit, w = h:NextNumber(2, 6) })
		end
	end
	-- l'objet : un vrai modèle du catalogue, 2,2 studs de haut
	local o = assets.Items.Zone_1:FindFirstChild(OBJET):Clone()
	propre(o)
	for _, x in o:GetDescendants() do
		if x:IsA("BasePart") then
			neutre(x, true)
		end
	end
	o.Name, o.Parent = "Objet", d
	o:ScaleTo(o:GetScale() * 2.2 / o:GetExtentsSize().Y)
	X.objet = o
	-- l'écart entre l'objet et les mains aux quatre instants qui comptent : contact, sur la tête, départ de la tête, dépôt
	G.hrp.CFrame = CFrame.lookAt(Vector3.new(p.pied.X, p.pied.Y + G.haut, p.pied.Z), Vector3.new(p.haut.X, p.pied.Y + G.haut, p.haut.Z))
	X.ecarts = {}
	for _, e in { { "contact", "Grab", SAISIE }, { "tete", "Grab", marques.Grab.Grab }, { "depart", "Place", DEPART }, { "depot", "Place", marques.Place.Release } } do
		local tr = piste(G, e[2])
		tr:Play(0, 1, 0)
		tr.TimePosition = e[3]
		G.animator:StepAnimations(0)
		local cible = if e[1] == "contact" or e[1] == "depot" then p.haut else surTete().Position
		X.ecarts[e[1]] = cible - (G.m.RightHand.Position + G.m.LeftHand.Position) / 2
		arreter(G)
	end
	X.C = comptoir(d)
	X.clap = piece("Clap", Vector3.new(60, 60, 0.1), CFrame.new(0, -300, 0), "FF00FF", d)
	local l = {}
	for nom, a in X.portee do
		table.insert(l, ("%s %.2f"):format(nom, a))
	end
	table.sort(l)
	return "vendeur (copie) : " .. tostring(M.vendeur) .. "\n" .. ("monté : ventouse en %s, taille %s (attendue %s) ; distance du joueur à la vitre à l'Impact : %s ; repos %s, course %s ; décor du comptoir : %d pièces"):format(V.mode, tostring(V.taille), tostring(V.attendue), table.concat(l, ", "), tostring(G.pistes.Repos and G.pistes.Repos.Length > 0), tostring(G.pistes.Course and G.pistes.Course.Length > 0), X.C.n)
end

-- ---------------------------------------------------------------- les plans : { instant, action } ; tout est rejoué depuis 0
local DEBUT, ENCHAINE = 0.25, 0.40
local DUREES = { A = 2.6, B = 2.6, C = 2.6, D = 2.6, E = 2.3, F = 2.3, G = 1.4, H = 1.4, I = 3.6, J = 3.6, K = 2.6, L = 2.6 }
local POSE = 1.15 -- le clic pour poser
local ARRET = { Finish = 0.20, VFinish = 0.20 }
local function doux(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end
local function lancer(tr: AnimationTrack, fondu: number, vitesse: number, depart: number?)
	tr:Play(fondu, 1, vitesse)
	if depart then
		tr.TimePosition = depart
	end
end
local function preparer(plan: string)
	local G, V, v0 = X.G, X.V, X.vitre.w
	arreter(G)
	porter(V, plan == "C" or plan == "D")
	vague(V, nil)
	if X.fissures then
		X.fissures.piece:Destroy()
		X.fissures = nil
	end
	X.objet:PivotTo(CFrame.new(X.vitre.x, -150, X.vitre.z))
	G.hrp.CFrame = CFrame.new(X.vitre.x, -120, X.vitre.z)
	local v = X.vitre
	local lieu = X.autres[plan] or { vitres = { v0 }, pt = Vector3.new(v.x, v.sol, v.z), n = Vector3.new(0, 0, -1), d = Vector3.new(-1, 0, 0), sol = v.sol }
	cacher(v0, false)
	for _, e in X.eclats do
		e.p.Transparency = 1
	end
	local E: any = { plan = plan, lieu = lieu, t = 0, suivant = 1, ev = {}, impacts = {}, places = {} }
	X.etat = E
	local function ev(t: number, f: () -> ())
		table.insert(E.ev, { t, f })
	end
	local coups = COUPS[SERIE[plan] or ""]
	if coups then
		if G.pistes.Repos then
			ev(0, function()
				lancer(G.pistes.Repos, 0, 1)
			end)
		end
		local t = DEBUT
		for i, nom in coups do
			local impact, arret = marques[nom].Impact, ARRET[nom] or 0.04
			local casse = t + impact + arret
			ev(t, function()
				if i > 1 then
					G.pistes[coups[i - 1]]:Stop(0.05)
				end
				lancer(G.pistes[nom], 0.05, 1)
			end)
			ev(t + impact, function()
				G.pistes[nom]:AdjustSpeed(0.07)
				if i == 1 then -- le réseau naît sous le premier coup et n'en bouge plus
					local r, l = G.m.RightHand.Position, G.m.LeftHand.Position
					local bout = if ECRASE[nom] then V.tete.Position elseif (r - l):Dot(lieu.n) < 0 then r else l
					X.fissures = X.poser(lieu.vitres, bout, G.hrp.Position, X.images)
					X.fissures.piece.Parent = X.d
				end
				X.fissures.montrer(i)
				if ECRASE[nom] then
					local bout = Vector3.new(V.tete.Position.X, V.tete.Position.Y, X.vitre.z - 0.06)
					V.air:PivotTo(CFrame.new(bout) * CFrame.Angles(math.rad(-90), 0, 0)) -- l'axe du cylindre (Y) sort de la vitre
					V.emetteur:Emit(12)
				end
			end)
			ev(t + impact + arret, function()
				G.pistes[nom]:AdjustSpeed(1)
				if marques[nom].CheerStart then -- ce coup met la vitre à 0 : elle casse à la fin de l'arrêt
					E.casse = casse
					cacher(v0, true)
					X.fissures.montrer(0)
				end
			end)
			if marques[nom].CheerStart then -- la règle donnée à Cantin : pas de vitre cassée par ce coup, pas de joie
				ev(t + arret + marques[nom].CheerStart, function()
					if not E.casse then
						G.pistes[nom]:Stop(0.10)
					end
				end)
			end
			table.insert(E.impacts, t + impact)
			table.insert(E.places, { t + impact - 0.10, X.portee[nom] })
			t += if i < #coups then ENCHAINE + arret else duree(nom) + arret
		end
		ev(t, function()
			G.pistes[coups[#coups]]:Stop(0.15)
		end)
	elseif plan == "E" or plan == "F" then
		if G.pistes.Repos then
			ev(0, function()
				lancer(G.pistes.Repos, 0, 1)
			end)
		end
		ev(0.2, function()
			lancer(G.pistes.Grab, 0.1, 1)
		end)
		ev(0.2 + marques.Grab.Grab, function() -- comme le code : fondu de 0,2 s vers CarryIdle au marqueur
			G.pistes.Grab:Stop(0.2)
			lancer(G.pistes.CarryIdle, 0.2, 1)
		end)
		ev(POSE, function()
			G.pistes.CarryIdle:Stop(0.05)
			lancer(G.pistes.Place, 0.05, 1)
		end)
		ev(POSE + duree("Place"), function()
			G.pistes.Place:Stop(0.1)
		end)
	elseif plan == "G" or plan == "H" then
		ev(0, function()
			if G.pistes.Course then
				lancer(G.pistes.Course, 0, VITESSE / REF)
			end
			lancer(G.pistes.CarryRun, 0, math.min(VITESSE / REF, MAX_RATE))
		end)
	else
		ev(0, function() -- 4,2 s : le raccord de la boucle (6 s) tombe au milieu du plan
			lancer(X.C.G.pistes.Vendeur, 0, 1, 4.2)
		end)
	end
end
local function sur(liste: { number }, u: number): number
	for i = 2, #TRAJET.U do
		if u <= TRAJET.U[i] then
			return liste[i - 1] + (liste[i] - liste[i - 1]) * (u - TRAJET.U[i - 1]) / (TRAJET.U[i] - TRAJET.U[i - 1])
		end
	end
	return liste[#liste]
end
local function objet(t: number) -- où est l'objet dans les plans E et F
	local G, S = X.G, X.stand
	local regard, tete = CFrame.lookAt(Vector3.zero, S.devant), surTete()
	local mains = (G.m.RightHand.Position + G.m.LeftHand.Position) / 2
	local saisi, pris = 0.2 + SAISIE, 0.2 + marques.Grab.Grab
	local quitte, lache = POSE + DEPART, POSE + marques.Place.Release
	local u, ecart, fin
	if t < saisi or t >= lache then -- à sa place, visible, jusqu'à ce que les mains le touchent
		return regard + S.haut
	elseif t < pris then
		u, ecart, fin = (t - saisi) / (pris - saisi), X.ecarts.contact, X.ecarts.tete
	elseif t < quitte then
		return tete
	else
		u, ecart, fin = 1 - (t - quitte) / (lache - quitte), X.ecarts.depot, X.ecarts.depart
	end
	-- PROPOSITION : il reste dans les mains, de l'écart du contact à celui de la tête, en passant devant le visage
	local haut, fond = sur(TRAJET.Haut, u), sur(TRAJET.Fond, u)
	local e = ecart:Lerp(fin, fond)
	return (regard:Lerp(tete.Rotation, u)).Rotation + mains + Vector3.new(e.X, ecart.Y + (fin.Y - ecart.Y) * haut, e.Z)
end
local function aller(t: number)
	local E, G, V = X.etat, X.G, X.V
	local plan = E.plan
	local corps = if plan == "I" or plan == "J" then X.C.G else G
	-- la place du corps se pose avant chaque action : les actions lisent les mains
	local function placer(q: number)
		if E.places[1] then
			local dist = E.places[1][2]
			for i = 2, #E.places do -- glissé de 0,10 s avant chaque Impact jusqu'à la bonne distance
				dist += (E.places[i][2] - E.places[i - 1][2]) * doux((q - E.places[i][1]) / 0.10)
			end
			local o = E.lieu.pt + E.lieu.n * dist + Vector3.new(0, G.haut, 0)
			G.hrp.CFrame = CFrame.lookAt(o, o - E.lieu.n)
		elseif plan == "E" or plan == "F" then
			local S = X.stand
			G.hrp.CFrame = CFrame.lookAt(Vector3.new(S.pied.X, S.pied.Y + G.haut, S.pied.Z), Vector3.new(S.haut.X, S.pied.Y + G.haut, S.haut.Z))
		end
		corps.animator:StepAnimations(0)
	end
	while true do
		local e = E.ev[E.suivant]
		if e and e[1] <= E.t + 1e-6 then
			placer(E.t)
			e[2]()
			E.suivant += 1
			continue
		end
		if E.t >= t - 1e-6 then
			break
		end
		local dt = math.min((if e then math.min(t, e[1]) else t) - E.t, 1 / 30)
		E.t += dt
		corps.animator:StepAnimations(dt)
	end
	if COUPS[SERIE[plan] or ""] then
		placer(t)
		for _, e in X.eclats do
			local q = if E.casse then t - E.casse else -1
			e.p.Transparency = if q < 0 then 1 else 0.45 + 0.55 * math.clamp((q - 0.6) / 0.4, 0, 1)
			if q >= 0 then
				local o = e.cf.Position + e.v * q + Vector3.new(0, -45 * q * q, 0)
				e.p.CFrame = CFrame.new(o.X, math.max(o.Y, X.vitre.sol + 0.3), o.Z) * CFrame.fromAxisAngle(e.axe, e.w * q)
			end
		end
		if ECRASE[COUPS.C[1]] and (plan == "C" or plan == "D") then
			local depuis = nil
			for _, i in E.impacts do
				if t >= i then
					depuis = t - i
				end
			end
			vague(V, depuis)
			if depuis and V.em then -- la coupelle reprend sa forme contre la vitre : elle repousse le joueur, elle ne la traverse pas
				local tc, fond = V.tete.CFrame, -math.huge
				for i in V.data.v do
					fond = math.max(fond, (tc * V.em:GetPosition(V.vs[i])).Z)
				end
				E.trop = math.max(0, fond - (X.vitre.z - 0.02))
				if E.trop > 0 then
					G.hrp.CFrame += Vector3.new(0, 0, -E.trop)
					corps.animator:StepAnimations(0)
				end
			end
		end
		local L = E.lieu
		local c = L.pt + Vector3.new(0, 3.3, 0) + L.n * 2.6
		-- la ventouse levée monte à 9,8 studs : on recule et on vise plus haut
		local recul, vise = if plan == "C" then 1.5 elseif plan == "D" then 1.3 else 1, if plan == "C" then 0.7 elseif plan == "D" then 0.5 else -0.45
		if not E.cam then
			local choix = {}
			for _, o in if plan == "A" or plan == "C" then { { 9, 1, -1.4 }, { -9, 1, -1.4 }, { 9, 1, 3.4 }, { -9, 1, 3.4 } } else { { -3.2, 2.6, 10.2 }, { 3.2, 2.6, 10.2 } } do
				table.insert(choix, c + (L.d * o[1] + Vector3.new(0, o[2], 0) + L.n * o[3]) * recul)
			end
			E.cam = camera(c, choix)
		end
		cadrer(E.cam, c + Vector3.new(0, vise, 0), 45)
	elseif plan == "E" or plan == "F" then
		local S = X.stand
		placer(t)
		X.objet:PivotTo(objet(t))
		local c = (S.pied + Vector3.new(S.haut.X, S.pied.Y, S.haut.Z)) / 2 + Vector3.new(0, 3.5, 0)
		local cote = Vector3.new(0, 1, 0):Cross(S.devant)
		if not E.cam then
			E.cam = if plan == "E" then camera(c, { c + cote * 9.5 + Vector3.new(0, 1.5, 0) - S.devant * 2, c - cote * 9.5 + Vector3.new(0, 1.5, 0) - S.devant * 2 }) else camera(c, { c + S.devant * 10 + cote * 3.5 + Vector3.new(0, 3, 0), c + S.devant * 10 - cote * 3.5 + Vector3.new(0, 3, 0) })
		end
		cadrer(E.cam, c, 42)
	elseif plan == "G" or plan == "H" then
		local R = X.route
		local x = R.x - VITESSE * t
		G.hrp.CFrame = CFrame.new(x, R.sol + G.haut, R.z) * CFrame.Angles(0, math.pi / 2, 0) -- court vers -X
		corps.animator:StepAnimations(0)
		X.objet:PivotTo(surTete())
		local c = Vector3.new(x, R.sol + 3.8, R.z)
		cadrer(c + (if plan == "G" then Vector3.new(-3.5, 0.8, 11) else Vector3.new(11.5, 3.2, 2.5)), c, 42)
	else
		local cf = X.C.cf
		local f, r = cf.LookVector, cf.RightVector
		local c = cf.Position + Vector3.new(0, 0.9, 0)
		if not E.cam then
			E.cam = if plan == "I" then camera(c, { c + f * 6.5 + r * 1.5 + Vector3.new(0, 2.3, 0), c + f * 6.5 - r * 1.5 + Vector3.new(0, 2.3, 0) }) else camera(c, { c - f * 6 + r * 4 + Vector3.new(0, 2.2, 0), c - f * 6 - r * 4 + Vector3.new(0, 2.2, 0), c - f * 2.5 + r * 7 + Vector3.new(0, 1.5, 0), c - f * 2.5 - r * 7 + Vector3.new(0, 1.5, 0) })
		end
		cadrer(E.cam, c, 42)
	end
end
function M.fige(plan: string, t: number): string
	assert(X, "M.monter d'abord")
	preparer(plan)
	brancherCamera()
	aller(0)
	aller(t)
	return ("plan %s, image à %.2f s ; M.nettoyer() à la fin"):format(plan, t)
end
function M.film(plans: { string }): string
	assert(X, "M.monter d'abord")
	brancherCamera()
	local journal = {}
	local ok, err = pcall(function()
		for i, plan in plans do
			preparer(plan)
			aller(0)
			task.wait(if i == 1 then 2.5 else 1)
			X.clap.CFrame = X.cam * CFrame.new(0, 0, -3)
			task.wait(0.2)
			X.clap.CFrame = CFrame.new(0, -300, 0)
			local t0, n = os.clock(), 0
			while os.clock() - t0 < DUREES[plan] do
				aller(os.clock() - t0)
				n += 1
				RunService.Heartbeat:Wait()
			end
			table.insert(journal, ("%s : %.2f s, %.0f images par seconde"):format(plan, DUREES[plan], n / DUREES[plan]))
		end
	end)
	return (if ok then "OK" else "ERREUR " .. tostring(err)) .. "\n" .. table.concat(journal, "\n") .. "\nensuite : M.nettoyer()"
end

-- ---------------------------------------------------------------- mesures sur le vrai avatar
local PARENT = { LowerTorso = "HumanoidRootPart", UpperTorso = "LowerTorso", Head = "UpperTorso", RightUpperArm = "UpperTorso", RightLowerArm = "RightUpperArm", RightHand = "RightLowerArm", LeftUpperArm = "UpperTorso", LeftLowerArm = "LeftUpperArm", LeftHand = "LeftLowerArm", RightUpperLeg = "LowerTorso", RightLowerLeg = "RightUpperLeg", RightFoot = "RightLowerLeg", LeftUpperLeg = "LowerTorso", LeftLowerLeg = "LeftUpperLeg", LeftFoot = "LeftLowerLeg" }
local function ecartBoite(p: BasePart, q: Vector3): number
	local l, s = p.CFrame:PointToObjectSpace(q), p.Size / 2
	return Vector3.new(math.max(0, math.abs(l.X) - s.X), math.max(0, math.abs(l.Y) - s.Y), math.max(0, math.abs(l.Z) - s.Z)).Magnitude
end
function M.controle(): string
	assert(X, "M.monter d'abord")
	local G, V, out = X.G, X.V, {}
	for _, nom in { "Jab", "Hook", "Finish", "VStick", "VJab", "VFinish", "Grab", "Place", "CarryIdle", "CarryRun" } do
		arreter(G)
		porter(V, ECRASE[nom] ~= nil)
		G.hrp.CFrame = CFrame.new(X.vitre.x, X.vitre.sol + G.haut, X.vitre.z - 12)
		local tr = piste(G, nom)
		tr:Play(0, 1, 0)
		local angle, quoi, bas, haut, libre = 0, "", 9, -9, 9
		for i, k in images[nom] do
			tr.TimePosition = math.min(k.t, tr.Length - 1e-3)
			G.animator:StepAnimations(0)
			for os_, parent in PARENT do
				local pose = k.poses[os_]
				local j = G.joints[os_]
				if pose and j then
					local voulu = (j.C0 * pose * j.C1:Inverse()).Rotation
					local lu = G.m[parent].CFrame:ToObjectSpace(G.m[os_].CFrame).Rotation
					local _, a = (voulu:Inverse() * lu):ToAxisAngle()
					if math.deg(math.abs(a)) > angle then
						angle, quoi = math.deg(math.abs(a)), os_
					end
				end
			end
			local y = X.vitre.sol
			for _, pied in { G.m.LeftFoot, G.m.RightFoot } do
				local e = -avancee(pied, Vector3.new(0, y, 0), Vector3.new(0, -1, 0))
				bas, haut = math.min(bas, e), math.max(haut, e)
			end
			if ECRASE[nom] then
				for _, p in { G.m.UpperTorso, G.m.LowerTorso, G.m.Head } do
					libre = math.min(libre, ecartBoite(p, V.tete.Position) - V.tete.Size.X / 2, ecartBoite(p, V.manche.Position))
				end
			end
			if i % 60 == 0 then
				task.wait()
			end
		end
		table.insert(out, ("%-10s articulations %.2f° au plus %s | pieds de %.2f à %.2f stud | %s%s"):format(nom, angle, quoi, bas, haut, if X.portee[nom] then ("touche à %.2f studs"):format(X.portee[nom]) else "", if libre < 9 then (" | ventouse à %.2f stud du corps"):format(libre) else ""))
	end
	arreter(G)
	porter(V, false)
	return table.concat(out, "\n")
end
return M

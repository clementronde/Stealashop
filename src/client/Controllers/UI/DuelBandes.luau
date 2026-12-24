--[[ DuelBandes.luau : fait vivre UI_LockDuel (écran « deux bandes », direction 2, choix de Clément du 24/12). Sans dépendance ; à reprendre côté client.
	local d = DuelBandes.preparer(ecran, { proprio = J, voleurs = { J, … }, reduit = bool, secousse = bool, taille = Vector2 })   -- voleurs : tous ceux enfermés au verrou, cinq au plus
	    J = { nom = "DisplayName", modele = Model du personnage ou nil, arme = Tool tenu, sinon la batte de base }
	d.poser(t)      à chaque image, t = secondes depuis le départ ; rend false quand c'est fini
	d.ajuster(v)    la taille de l'écran a changé
	d.fermer()      enlève les copies d'avatars
	preparer s'étale sur plusieurs images (3 ms de travail à la fois) : l'appeler dans un task.spawn dès que le voleur entre, écran éteint. Rien ne se crée ensuite.
	Un modèle absent ou incomplet : un bonhomme en blocs prend sa place, avec la même pose, le même contour et la même arme. ]]
local Duel = {
	ENTREE = 0.12, ROUGE = 0.06, -- bande bleue à 0, rouge 0,06 s après ; 1-(1-u)^4
	VS = 0.20, VS_MONTE = 0.07, VS_POSE = 0.09, -- grossit depuis son centre, dépasse de 22 %, se pose
	SORTIE = 1.17, DUREE_SORTIE = 0.13, -- u^3, chacune par son bord
	FIXE = 0.90, -- effets coupés : une image fixe, puis plus rien
	ANGLE = -8,
}
Duel.FIN = Duel.SORTIE + Duel.DUREE_SORTIE -- 1,30 s

-- ---------------------------------------------------------------- les avatars
local rad = math.rad
local function A(x, y, z) return CFrame.Angles(rad(x), rad(y), rad(z)) end
local function miroir(p)
	local r = {}
	for k, a in p do
		local n = if string.find(k, "^Right") then "Left" .. string.sub(k, 6) elseif string.find(k, "^Left") then "Right" .. string.sub(k, 5) else k
		r[n] = { a[1], -a[2], -a[3] }
	end
	return r
end
-- poses relevées sur le dessin (degrés) ; tete = place de la tête, en pixels dans le portrait ; pps = pixels par stud
local VOLEUR = miroir({ Head = { 4, 6, 0 }, RightUpperArm = { 58, -31, 0 }, RightLowerArm = { 81, 0, 0 }, LeftUpperArm = { -6, 0, -22 }, LeftLowerArm = { 18, 0, 0 } })
Duel.POSES = {
	Owner = { haut = "1F6FE0", yaw = 30, main = "Right", pps = 60, tete = Vector2.new(-238.9, -139.7), a = { Head = { 4, 6, 0 }, RightUpperArm = { -1, -53, 28 }, RightLowerArm = { 84, 0, 0 }, RightHand = { 9, 0, 1 }, LeftUpperArm = { -6, 0, -16 }, LeftLowerArm = { 16, 0, 0 }, Arme = { 30, 0, 0 } } },
	Thief_1 = { haut = "2A2A34", yaw = -30, main = "Left", pps = 60, tete = Vector2.new(234.8, 3.7), a = VOLEUR },
	Thief_2 = { haut = "2A2A34", yaw = -30, main = "Right", pps = 29, tete = Vector2.new(139.7, -9.6), a = { Head = { 4, -6, 0 }, RightUpperArm = { 35, 39, 6 }, RightLowerArm = { 68, 0, 0 }, Arme = { 0, 0, -11 }, LeftUpperArm = { -6, 0, -16 }, LeftLowerArm = { 16, 0, 0 } } },
	Thief_3 = { haut = "2A2A34", yaw = -30, main = "Left", pps = 29, tete = Vector2.new(354.2, 16.4), a = VOLEUR },
	Thief_4 = { haut = "2A2A34", yaw = -30, main = "Right", pps = 24, tete = Vector2.new(163, -46), a = { Head = { 4, -6, 0 }, RightUpperArm = { 35, 39, 6 }, RightLowerArm = { 68, 0, 0 }, Arme = { 0, 0, -11 }, LeftUpperArm = { -6, 0, -16 }, LeftLowerArm = { 16, 0, 0 } } },
	Thief_5 = { haut = "2A2A34", yaw = -30, main = "Left", pps = 24, tete = Vector2.new(309, -40), a = VOLEUR },
}
local OS = { -- os, parent, attache commune
	{ "LowerTorso", "UpperTorso", "WaistRigAttachment" }, { "Head", "UpperTorso", "NeckRigAttachment" },
	{ "RightUpperArm", "UpperTorso", "RightShoulderRigAttachment" }, { "RightLowerArm", "RightUpperArm", "RightElbowRigAttachment" }, { "RightHand", "RightLowerArm", "RightWristRigAttachment" },
	{ "LeftUpperArm", "UpperTorso", "LeftShoulderRigAttachment" }, { "LeftLowerArm", "LeftUpperArm", "LeftElbowRigAttachment" }, { "LeftHand", "LeftLowerArm", "LeftWristRigAttachment" },
}
local CORPS = { "UpperTorso", "LowerTorso", "Head", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand" } -- les jambes sont hors cadre
local function attache(p, nom)
	local a = p:FindFirstChild(nom)
	return if a and a:IsA("Attachment") then a.CFrame else nil
end
-- la préparation s'étale : au-delà de BUDGET secondes de travail, on laisse passer une image
Duel.BUDGET = 0.003
local function allure(mesure)
	local t0 = os.clock()
	return function(fin)
		local dt = os.clock() - t0
		mesure.pire, mesure.total = math.max(mesure.pire, dt), mesure.total + (if fin or dt > Duel.BUDGET then dt else 0)
		if fin or dt > Duel.BUDGET then
			if not fin then
				mesure.images += 1
				task.wait()
			end
			t0 = os.clock()
		end
	end
end
-- une pièce seule, immobile, avec seulement ce qui se voit
local GARDE = { SpecialMesh = true, Decal = true, Texture = true, SurfaceAppearance = true, WrapTarget = true, WrapLayer = true }
local function piece(source, nue)
	local p = source:Clone()
	for _, e in p:GetChildren() do
		if not GARDE[e.ClassName] or (nue and e.ClassName ~= "SpecialMesh") then e:Destroy() elseif nue then e.TextureId, e.VertexColor = "", Vector3.one end
	end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end
-- un joueur pas encore chargé ou incomplet : un bonhomme en blocs, même pose, même contour, même arme
local BLOCS = { UpperTorso = { 2, 1.6, 1 }, LowerTorso = { 2, 0.4, 1 }, Head = { 2, 1, 1 } }
local LIENS = { { "UpperTorso", "LowerTorso", "Waist", { 0, -0.8 }, { 0, 0.2 } }, { "UpperTorso", "Head", "Neck", { 0, 0.8 }, { 0, -0.6 } } }
for i, s in { "Right", "Left" } do
	local k = 3 - 2 * i
	BLOCS[s .. "UpperArm"], BLOCS[s .. "LowerArm"], BLOCS[s .. "Hand"] = { 1, 1.17, 1 }, { 1, 1.05, 1 }, { 1, 0.3, 1 }
	table.insert(LIENS, { "UpperTorso", s .. "UpperArm", s .. "Shoulder", { k, 0.56 }, { -0.5 * k, 0.39 } })
	table.insert(LIENS, { s .. "UpperArm", s .. "LowerArm", s .. "Elbow", { 0, -0.33 }, { 0, 0.26 } })
	table.insert(LIENS, { s .. "LowerArm", s .. "Hand", s .. "Wrist", { 0, -0.5 }, { 0, 0.125 } })
end
local function bonhomme(haut)
	local m = Instance.new("Model")
	for n, t in BLOCS do
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color = n, Vector3.new(t[1], t[2], t[3]), Color3.fromHex(if n == "Head" or string.find(n, "Hand") or string.find(n, "LowerArm") then "F5CD30" else haut)
		p.TopSurface, p.BottomSurface, p.Material = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth, Enum.Material.SmoothPlastic
		p.Parent = m
	end
	local f = Instance.new("SpecialMesh")
	f.MeshType, f.Scale, f.Parent = Enum.MeshType.Head, Vector3.one * 1.25, m.Head
	local v = Instance.new("Decal")
	v.Texture, v.Face, v.Parent = "rbxasset://textures/face.png", Enum.NormalId.Front, m.Head
	for _, l in LIENS do
		for i = 1, 2 do
			local a = Instance.new("Attachment")
			a.Name, a.CFrame, a.Parent = l[3] .. "RigAttachment", CFrame.new(l[3 + i][1], l[3 + i][2], 0), m[l[i]]
		end
	end
	return m
end
local function complet(s)
	if not s then return false end
	for _, o in OS do
		local p, q = s:FindFirstChild(o[1]), s:FindFirstChild(o[2])
		if not p or not q or not attache(p, o[3]) or not attache(q, o[3]) then return false end
	end
	return true
end
-- une copie immobile du personnage, dans la pose du dessin ; rend aussi ses pièces { pièce, accessoire ?, vêtement à couches ? }
local function figer(source, pose, arme, souffle)
	local m, liste, couches = Instance.new("Model"), {}, false
	m.Name = "Avatar"
	for _, n in CORPS do
		local p = piece(source[n])
		p.LocalTransparencyModifier = 0
		p.Parent = m
		table.insert(liste, { p, false })
		souffle()
	end
	local function angles(n) local q = pose.a[n] return if q then A(q[1], q[2], q[3]) else CFrame.identity end
	m.UpperTorso.CFrame = A(0, pose.yaw, 0)
	for _, o in OS do
		m[o[1]].CFrame = m[o[2]].CFrame * attache(source[o[2]], o[3]) * angles(o[1]) * attache(source[o[1]], o[3]):Inverse()
	end
	for _, x in source:GetChildren() do
		local h = if x:IsA("Accessory") then x:FindFirstChild("Handle") else nil
		if h and h:IsA("BasePart") then
			local s, porte, place = h:FindFirstChild("AccessoryWeld"), nil, nil
			if s and s:IsA("Weld") and s.Part1 then
				porte, place = m:FindFirstChild(s.Part1.Name), s.C1 * s.C0:Inverse()
			else
				local a = h:FindFirstChildOfClass("Attachment")
				for _, n in CORPS do
					local q = if a then attache(source[n], a.Name) else nil
					if a and q then porte, place = m[n], q * a.CFrame:Inverse() break end
				end
			end
			if porte and place then
				local p = piece(h)
				p.LocalTransparencyModifier = 0
				p.CFrame = porte.CFrame * place
				if p:FindFirstChildOfClass("WrapLayer") then
					couches = true
					local boite = Instance.new("Accessory") -- un vêtement à couches n'épouse le corps que dans un accessoire
					p.Parent, boite.Parent = boite, m
				else
					p.Parent = m
					table.insert(liste, { p, true })
				end
				souffle()
			end
		elseif x:IsA("Clothing") or x:IsA("ShirtGraphic") or x:IsA("BodyColors") then
			x:Clone().Parent = m
		end
	end
	local manche = if arme then arme:FindFirstChild("Handle", true) else nil
	if manche and manche:IsA("BasePart") then -- l'arme tenue en jeu, au même Grip
		local prise = attache(source[pose.main .. "Hand"], pose.main .. "GripAttachment") or (CFrame.new(0, -0.158, 0) * A(-90, 0, 0))
		local grip = if arme:IsA("Tool") then arme.Grip else CFrame.identity
		local but = m[pose.main .. "Hand"].CFrame * prise * grip:Inverse() * angles("Arme")
		for _, x in arme:GetDescendants() do
			if x:IsA("BasePart") and x.Transparency < 0.95 then
				local p = piece(x)
				p.CFrame = but * manche.CFrame:ToObjectSpace(x.CFrame)
				p.Parent = m
				table.insert(liste, { p, false })
				souffle()
			end
		end
	end
	local h = Instance.new("Humanoid") -- sans lui, la chemise ne se dessine pas
	h.RigType, h.AutomaticScalingEnabled, h.RequiresNeck, h.EvaluateStateMachine = Enum.HumanoidRigType.R15, false, false, false
	h.DisplayDistanceType, h.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	h.Parent = m
	return m, liste, couches
end
local FOV = 3 -- presque sans perspective, comme le dessin
function Duel.portrait(vue, joueur, pose, souffle)
	local entier = complet(joueur.modele)
	local source = if entier then joueur.modele else bonhomme(pose.haut)
	local m, liste, couches = figer(source, pose, joueur.arme, souffle)
	if not entier then source:Destroy() end
	-- la taille se règle sur la hauteur tête-taille : un avatar grand ou petit remplit le même cadre
	local tete = m.Head.Position
	local pps = pose.pps * math.clamp(2.186 / math.max(0.2, tete.Y - m.LowerTorso.Position.Y), 0.55, 1.8)
	local W, H = vue.Size.X.Offset, vue.Size.Y.Offset
	local x, y = pose.tete.X - vue.Position.X.Offset - W / 2, pose.tete.Y - vue.Position.Y.Offset - H / 2 -- place de la tête depuis le milieu du cadre
	local dist = H / pps / 2 / math.tan(rad(FOV / 2))
	local cam = Instance.new("Camera")
	cam.FieldOfView = FOV
	-- la bande penche de -8° : la caméra penche d'autant, le joueur reste droit et la bande le coupe net
	local rot = CFrame.lookAt(Vector3.zero, Vector3.zAxis) * CFrame.Angles(0, 0, -rad(Duel.ANGLE))
	cam.CFrame = rot + (tete - rot.RightVector * (x / pps) + rot.UpVector * (y / pps) - rot.LookVector * dist)
	cam.Parent = vue
	vue.CurrentCamera = cam
	-- contour noir puis filet blanc, reculés dans l'axe de la vue. Un bloc : une seule copie, élargie. Une coiffure (3 au plus) : quatre copies décalées, plus fidèles
	local petit = pose.pps < 40
	local contour, fins = Instance.new("Model"), 0
	contour.Name = "Outline"
	for _, q in liste do
		local p = q[1]
		local f = p:FindFirstChildOfClass("SpecialMesh")
		local fin = (q[2] and not petit and fins < 3) or (f ~= nil and f.MeshType == Enum.MeshType.FileMesh)
		if fin then fins += 1 end
		if p.Transparency < 0.9 then
			local nu = piece(p, true)
			if nu:IsA("MeshPart") then nu.TextureID = "" end
			nu.Material = Enum.Material.Neon
			for i, c in { { if petit then 2.6 else 4, Color3.fromHex("140617"), 4 }, { if petit then 4.2 else 6.6, Color3.new(1, 1, 1), 8 } } do
				local e = c[1] / pps
				for k = 1, if fin then 4 else 1 do
					local o = nu:Clone()
					o.Name, o.Color = if i == 1 then "Outline_" .. k else "Rim_" .. k, c[2]
					local pos = p.Position + (p.Position - cam.CFrame.Position).Unit * c[3]
					if fin then
						local an = (k - 0.5) * math.pi / 2
						pos += (rot.RightVector * math.cos(an) + rot.UpVector * math.sin(an)) * (e * 1.15)
					else
						o.Size += Vector3.one * (2 * (e + (if couches and not q[2] then 0.1 else 0)))
					end
					o.CFrame = CFrame.new(pos) * p.CFrame.Rotation
					o.Parent = contour
				end
			end
			nu:Destroy()
			souffle()
		end
	end
	local monde = Instance.new("WorldModel")
	contour.Parent, m.Parent = monde, monde
	souffle()
	monde.Parent = vue
	souffle()
end

-- ---------------------------------------------------------------- les noms
local function largeur(label, txt, taille)
	local ok, v = pcall(function()
		local p = Instance.new("GetTextBoundsParams")
		p.Text, p.Font, p.Size, p.Width = txt, label.FontFace, taille, 4000
		return game:GetService("TextService"):GetTextBoundsAsync(p).X
	end)
	return if ok and v and v > 0 then v else #txt * taille * 0.60
end
local function ecrire(g, nom, txt, mini)
	local a, b = g:FindFirstChild(nom), g:FindFirstChild(nom .. "Shadow")
	if not a then return end
	local pleine = a:GetAttribute("Taille") or a.TextSize
	a:SetAttribute("Taille", pleine)
	local taille = math.max(mini, math.min(pleine, math.floor(pleine * (a.Size.X.Offset - 6) / math.max(1, largeur(a, txt, pleine)) * 2) / 2))
	for _, l in { a, b } do l.Text, l.TextSize = txt, taille end
end

-- ---------------------------------------------------------------- l'écran
function Duel.preparer(ecran, o)
	local scene = ecran.Stage
	local bandes = scene.Bands
	local haut, bas, vs, fond = bandes.OwnerBand, bandes.ThiefBand, scene.Versus, ecran:FindFirstChild("Dim")
	local d = { fini = false, mesure = { pire = 0, total = 0, images = 1 } } -- mesure : pire tranche et travail total (secondes), nombre d'images
	local souffle = allure(d.mesure)
	local W, H, s = 844, 390, 1
	local traits, mots, faits = {}, {}, {}
	local function mettre(g, m, nom, j)
		g.Visible, m.Visible = j ~= nil, j ~= nil
		if not j then return end
		ecrire(m, "PlayerName", j.nom, 14)
		souffle()
		g.Portrait:ClearAllChildren()
		Duel.portrait(g.Portrait, j, Duel.POSES[nom], souffle)
		table.insert(faits, g.Portrait)
	end
	mettre(haut.Owner, haut.Owner_Text, "Owner", o.proprio)
	for i = 1, 5 do mettre(bas["Thief_" .. i], bas["Thief_" .. i .. "_Text"], "Thief_" .. i, o.voleurs[i]) end
	for _, q in { "Role", "RoleShadow" } do bas.Thief_1_Text[q].Text = if #o.voleurs > 1 then "THIEVES" else "THIEF" end
	vs.VersusText.Visible = not vs.IsLoaded
	for _, b in { haut, bas } do
		for _, l in b.Speed:GetChildren() do if l:IsA("Frame") then table.insert(traits, { l, l.Position.X.Offset, if b == haut then 1 else -1, 70 + 37 * (#traits % 4) }) end end
	end
	for i, q in { { haut.Owner_Text, 1 }, { bas.Thief_1_Text, -1 } } do
		for k, nom in { "PlayerNameShadow", "PlayerName", "RoleShadow", "Role" } do
			local l = q[1]:FindFirstChild(nom)
			if l then table.insert(mots, { l, l.Position, q[2], if k > 2 then 0.06 else 0.03, if i == 1 then 0 else Duel.ROUGE }) end
		end
	end
	local yH, yB, taille0, dim0 = haut.Position.Y.Offset, bas.Position.Y.Offset, vs.Size, if fond then fond.BackgroundTransparency else 1
	function d.ajuster(v)
		W, H = v.X, v.Y
		s = math.min(W / 844, H / 390)
		scene.Fit.Scale = s
	end
	d.ajuster(o.taille or Vector2.new(844, 390))
	local function entre(t) return (1 - math.clamp(t / Duel.ENTREE, 0, 1)) ^ 4 end
	function d.poser(t)
		local fixe = o.reduit
		if t < 0 or t >= (if fixe then Duel.FIXE else Duel.FIN) then
			ecran.Enabled, d.fini = false, t >= 0
			return t < 0
		end
		ecran.Enabled = true
		if fixe then return true end -- tout est déjà à sa place au repos
		local sort = math.clamp((t - Duel.SORTIE) / Duel.DUREE_SORTIE, 0, 1) ^ 3
		local loin = 860 + W / s / 2 -- une bande et son joueur entièrement hors de l'écran
		haut.Position = UDim2.new(0.5, -loin * (entre(t) + sort), 0.5, yH)
		bas.Position = UDim2.new(0.5, loin * (entre(t - Duel.ROUGE) + sort), 0.5, yB)
		for _, q in traits do q[1].Position = UDim2.fromOffset(q[2] + q[3] * q[4] * math.max(0, t - 0.1), q[1].Position.Y.Offset) end
		for _, q in mots do
			local x = -q[3] * 110 * entre(t - q[5] - q[4]) + q[3] * 9 * (t - 0.6) -- en retard sur la bande, puis un glissement très lent
			q[1].Position = q[2] + UDim2.fromOffset(x, 0)
		end
		-- VS : depuis son centre, jamais d'un coin
		local a, e = t - Duel.VS, 0
		if a > 0 then
			local m = math.clamp(a / Duel.VS_MONTE, 0, 1)
			local p = math.clamp((a - Duel.VS_MONTE) / Duel.VS_POSE, 0, 1)
			e = 1.22 * (1 - (1 - m) ^ 2) - 0.22 * (1 - (1 - p) ^ 2)
		end
		e *= 1 - math.clamp((t - Duel.SORTIE + 0.05) / 0.08, 0, 1) ^ 2
		vs.Visible = e > 0.01
		vs.Size = UDim2.fromOffset(taille0.X.Offset * e, taille0.Y.Offset * e)
		-- le choc du VS : l'écran de duel tremble un instant, jamais la caméra
		local c = t - Duel.VS - 0.05
		local k = if o.secousse == false or c < 0 then 0 else 7 * math.exp(-16 * c)
		scene.Position = UDim2.new(0.5, k * math.cos(c * 95) * s, 0.5, k * 0.6 * math.sin(c * 120) * s)
		if fond then fond.BackgroundTransparency = 1 - (1 - dim0) * math.min(1, t / 0.08) * (1 - sort) end
		return true
	end
	souffle(true)
	function d.fermer()
		ecran.Enabled = false
		for _, v in faits do
			v.CurrentCamera = nil
			v:ClearAllChildren()
		end
	end
	return d
end
return Duel

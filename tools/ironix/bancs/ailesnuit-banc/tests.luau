-- Banc ailesnuit (L-1043, 26/12) : VRAIS NightWingsController et Config/NightQuests sur le monde de convoite-banc/feu.luau (collé avant).
-- Attentes en littéraux, d'après la notice de Clément (2026-12-26_ailes_nuit.md).
local proche = function(a, b, e) return a ~= nil and math.abs(a - b) < (e or 1e-3) end
local function vpres(a, b, e) return (a - b).Magnitude < (e or 1e-3) end
V.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
CLASSES.Accessory, CLASSES.Decal = {}, {}
-- Ce que ce monde n'a pas : échelle, copie qui garde ses liens, PivotTo.
function M.ScaleTo(o, k)
	o._p.Echelle = k
	for _, d in o:GetDescendants() do
		if d:IsA("BasePart") then
			local rel = o._p.Pivot:ToObjectSpace(d.CFrame)
			d.Size, d.CFrame = d.Size * k, o._p.Pivot * CFrame.new(rel.Position * k) * rel.Rotation
		elseif d:IsA("Attachment") then
			d.CFrame = CFrame.new(d.CFrame.Position * k) * d.CFrame.Rotation
		end
	end
end
function M.PivotTo(o, cible)
	for _, d in o:GetDescendants() do
		if d:IsA("BasePart") then d.CFrame = cible * o._p.Pivot:ToObjectSpace(d.CFrame) end
	end
	o._p.Pivot = cible
end
local copier = M.Clone
function M.Clone(o)
	local copie = copier(o)
	if o._p.PrimaryPart then copie._p.PrimaryPart = copie:FindFirstChild(o._p.PrimaryPart._p.Name, true) end
	return copie
end
-- La soudure tient la pièce au buste, comme Roblox à chaque image.
local function soude(ailes)
	local w = ailes.Attache.NightWingsWeld
	ailes:PivotTo(w.Part0.CFrame * w.C0 * w.C1:Inverse() * ailes.Attache.CFrame:ToObjectSpace(ailes._p.Pivot))
end

-- Services -------------------------------------------------------------------------------------------------------------------
local Players = cree("Players", "Players")
Players._p.LocalPlayer = moi
moi.Parent = Players
function M.GetPlayers(o) return o:GetChildren() end
services.Players = Players
local simulation = signal()
services.RunService.PreSimulation = simulation
battement:Connect(function(dt) simulation:Fire(dt) end)
local SERVEUR = true
services.RunService.IsServer = function() return SERVEUR end
services.RunService.IsRunning = function() return true end
services.RunService.IsStudio = function() return false end
-- Caméra : regarde vers -Z, comme Roblox.
function Workspace._p.CurrentCamera.WorldToViewportPoint(self, p)
	local l = self.CFrame:PointToObjectSpace(p)
	local f = 540 / math.tan(math.rad(35))
	return vec(960 + l.X / -l.Z * f, 540 - l.Y / -l.Z * f, -l.Z)
end

local Config = Shared.Config
for _, nom in { "Features", "Disguise" } do cree("ModuleScript", nom, Config, { Chemin = `shared/Config/{nom}.luau` }) end
charges[cree("ModuleScript", "GameEnv", Config)] = { IsDevLike = SCENARIO ~= "prod" }
charges[cree("ModuleScript", "Tools", Config)] = { ById = { BatBat = {} }, NightWeapon = { Id = "BatBat" } }
local module = cree("ModuleScript", "NightQuests", Config, { Chemin = "shared/Config/NightQuests.luau" })

-- Le modèle de Clément, réduit : l'attache et ses huit pièces ; « Dos » n'est pas à l'origine de l'attache.
local modele = cree("Model", "FX_AilesNuit", nil, { Pivot = cf(vec(50, 10, 50)), Archivable = true })
local attache = cree("Part", "Attache", modele, { Size = vec(1, 1, 0.2), CFrame = cf(vec(50, 10, 50)), Anchored = true, CanCollide = true, CanQuery = true })
modele._p.PrimaryPart = attache
cree("Attachment", "Dos", attache, { CFrame = cf(vec(0, 0.4, -0.1)) })
for cote, lettre in { [1] = "D", [-1] = "G" } do
	for i, piece in { "A", "B", "C", "D" } do
		local p = cree("Part", piece .. lettre, modele, { Size = vec(0.5, 1, 0.1), CFrame = cf(vec(50 + cote * i / 2, 10, 50)), Anchored = true, CanCollide = true, CanQuery = true })
		cree("Motor6D", piece .. lettre, p)
	end
end
local function livre() modele.Parent = FX end

local function personnage(joueur, x, largeur)
	local ancien = joueur._p.Character
	if ancien then ancien:Destroy() end
	local c = cree("Model", joueur.Name, nil, { Pivot = cf(vec(x, 3, 0)) })
	cree("Part", "HumanoidRootPart", c, { Size = vec(2, 2, 1), CFrame = cf(vec(x, 3, 0)), AssemblyLinearVelocity = vec() })
	cree("Part", "UpperTorso", c, { Size = vec(largeur or 1.94, 1.6, 1), CFrame = cf(vec(x, 3.4, 0)) })
	joueur._p.Character = c
	c.Parent = Workspace
	return c
end
local function accessoire(c, nom, genre)
	local a = cree("Accessory", nom, c, { AccessoryType = genre })
	local h = cree("Part", "Handle", a, { Size = vec(1, 1, 1), Transparency = 0.25 })
	cree("Decal", "Image", h, { Transparency = 0 })
	return h
end
local function joueur(nom, nuits)
	local j = cree("Player", nom, Players)
	if nuits then j:SetAttribute("NightsSurvived", nuits) end
	return j
end
local function nombre(c)
	local n = 0
	for _, e in c:GetChildren() do if e.Name == "FX_AilesNuit" then n += 1 end end
	return n
end

-- Le serveur lit la place au chargement, puis le client charge le même module.
if SCENARIO ~= "absent" then livre() end
local cote = charge(module)
if SCENARIO ~= "pose" then
	local quoi = if SCENARIO == "absent" then "modèle absent : " else SCENARIO .. " : "
	verifie(cote.TierAt(2) == nil and not cote.Has(2, "Aura") and not cote.Has(9, "Aura"), quoi .. "2e nuit pas promise, serveur")
	verifie(cote.TierAt(1).Name == "NIGHT SURVIVOR" and cote.Has(1, "Title") and cote.TierAt(3).Name == "BAT BAT" and not cote.Has(2, "Weapon"), quoi .. "nuits 1 et 3 comme avant")
	SERVEUR, charges[module] = false, nil
	livre() -- arrivé après le chargement du serveur : ne change rien avant le prochain serveur
	local client = charge(module)
	verifie(client.TierAt(2) == nil, quoi .. "2e nuit pas promise, client")
	moi:SetAttribute("NightsSurvived", 2)
	local c = personnage(moi, 0)
	local h = accessoire(c, "Sac", "Back")
	tache.spawn(controleur("NightWingsController").Start)
	avance(1)
	verifie(nombre(c) == 0 and h.Transparency == 0.25 and #simulation.liste == 0 and #attente == 0, quoi .. "rien n'est posé, caché ni branché")
	print(string.format("%d vérification(s), %d échec(s)", total, echecs))
	return
end

print("== palier")
verifie(cote.TierAt(2).Name == "BAT WINGS" and cote.Has(2, "Aura") and not cote.Has(1, "Aura"), "serveur : 2e nuit livrée")
verifie(cote.TierAt(4) == nil and cote.TierAt(5) == nil and not cote.Has(5, "Shop") and not cote.Has(5, "Item"), "nuits 4 et 5 : rien de promis")
SERVEUR, charges[module] = false, nil
modele.Parent = nil -- pas encore arrivé chez le client quand il charge
verifie(charge(module).TierAt(2) ~= nil, "le client suit le serveur, pas ce qu'il a déjà reçu")

print("== qui les porte")
local A = controleur("NightWingsController")
camera(0, 5, 20)
local une, deux, zero = joueur("Une", 1), joueur("Deux", 2), joueur("Zero", nil)
moi:SetAttribute("NightsSurvived", 7)
local cUne, cDeux, cZero, cMoi = personnage(une, 4), personnage(deux, 0), personnage(zero, 6), personnage(moi, -4, 1)
local sac, chapeau = accessoire(cDeux, "Sac", "Back"), accessoire(cDeux, "Chapeau", "Hat")
local sacUne = accessoire(cUne, "Sac", "Back")
tache.spawn(A.Start)
avance(0.3)
verifie(nombre(cDeux) == 0, "modèle pas encore arrivé chez le client : rien, sans erreur")
livre()
avance(0.3)
verifie(nombre(cDeux) == 1 and nombre(cMoi) == 1, "2 nuits et plus : des ailes, les miennes et celles des autres", nombre(cDeux))
verifie(nombre(cUne) == 0 and nombre(cZero) == 0 and sacUne.Transparency == 0.25, "1 nuit : pas d'ailes, sac gardé")
local ailes = A.Worn(deux)
local libres = 0
for _, p in ailes:GetChildren() do if not p.Anchored and p.CanCollide == false and p.CanTouch == false and p.CanQuery == false and p.Massless then libres += 1 end end
verifie(libres == 9, "neuf pièces, ni collision, ni masse, ni contact, ni requête", libres)
verifie(ailes.Archivable == false and modele.Archivable == true, "une copie du personnage n'a pas d'ailes ; le modèle, lui, se copie encore")
local place = vec(0, 3.5, 0.55)
verifie(vpres(ailes.Attache.Dos.WorldPosition, place), "« Dos » 0,1 stud au-dessus du milieu et 0,05 derrière le dos, dès la pose", ailes.Attache.Dos.WorldPosition)
cDeux.UpperTorso.CFrame = cf(vec(0, 3.4, 0)) * axe(0, math.pi / 2, 0)
soude(ailes)
verifie(vpres(ailes.Attache.Dos.WorldPosition, vec(0.55, 3.5, 0)), "le buste tourne : elles suivent, toujours derrière le dos", ailes.Attache.Dos.WorldPosition)
cDeux.UpperTorso.CFrame = cf(vec(0, 3.4, 0))
soude(ailes)
verifie(proche(A.Worn(moi)._p.Echelle, 0.75) and vpres(A.Worn(moi).Attache.Size, vec(0.75, 0.75, 0.15)) and vpres(A.Worn(moi).Attache.Dos.WorldPosition, vec(-4, 3.475, 0.55)), "petit buste : ailes à 0,75", A.Worn(moi).Attache.Size)

print("== mouvement")
local function inclinaison(a, piece) local v = a[piece][piece].Transform * vec(0, 1, 0) return math.deg(math.atan2(v.Z, v.Y)) end
local function releve(a, piece, s)
	local bas, haut, saut, avant = math.huge, -math.huge, 0, inclinaison(a, piece)
	avance(s, function()
		local v = inclinaison(a, piece)
		bas, haut = math.min(bas, v), math.max(haut, v)
		saut = math.max(saut, math.abs(v - avant))
		avant = v
	end)
	return bas, haut, saut
end
local bas, haut = releve(ailes, "DD", 5)
verifie(proche(bas, 29, 0.1) and proche(haut, 35, 0.1), "à l'arrêt : le bout respire de 29° à 35°", `{bas} à {haut}`)
local racine = cDeux.HumanoidRootPart
racine.AssemblyLinearVelocity = vec(0, -60, 0)
bas, haut = releve(ailes, "DD", 1)
verifie(bas > 28.9, "il tombe droit : elles ne battent pas", bas)
racine.AssemblyLinearVelocity = vec(0, 0, 16)
local _, _, saut = releve(ailes, "CD", 0.4)
verifie(saut < 8, "de l'arrêt à la course : jamais d'un coup", saut)
bas, haut = releve(ailes, "DD", 1)
verifie(proche(bas, -8, 0.3) and proche(haut, 24, 0.3), "en course : le bout bat de -8° à 24°", `{bas} à {haut}`)
bas, haut = releve(ailes, "DG", 1)
verifie(proche(bas, -8, 0.3) and proche(haut, 24, 0.3), "l'aile gauche aussi")
racine.AssemblyLinearVelocity = vec()
avance(0.4)
bas = releve(ailes, "DD", 1)
verifie(bas > 28.9, "arrêté : repliées de nouveau", bas)
deux:SetAttribute("TrainingMachine", "Treadmill")
avance(0.4)
bas = releve(ailes, "DD", 1)
verifie(bas < 0, "sur le tapis : elles battent", bas)

print("== rien de calculé quand on ne les voit pas")
local function fige(label)
	avance(0.05)
	local b, h = releve(ailes, "DD", 1)
	verifie(b == h, label, `{b} à {h}`)
end
camera(0, 5, 95)
fige("loin : figées")
camera(0, 5, 85)
bas = releve(ailes, "DD", 1)
verifie(bas < 0, "à 85 studs : elles battent")
camera(60, 5, 20)
fige("hors de l'écran : figées")
camera(0, 5, -20)
fige("derrière la caméra : figées")
camera(3.5, 5, 3)
bas = releve(ailes, "DD", 1)
verifie(bas < 0, "buste juste hors de l'image, aile visible : elles battent")
camera(0, 5, 20)

print("== réglages")
for _, attribut in { charge(Config.Settings).VfxAttribute, "UltraPerfMode" } do
	local off = attribut == "UltraPerfMode"
	moi:SetAttribute(attribut, off)
	avance(0.3)
	bas, haut = releve(ailes, "DD", 1)
	local a, g = ailes.AD.AD.Transform * vec(1, 0, 0), ailes.AG.AG.Transform * vec(1, 0, 0)
	verifie(nombre(cDeux) == 1 and proche(bas, 32) and proche(haut, 32), if off then "ULTRA PERFORMANCE : immobiles" else "VISUAL EFFECTS sur OFF : immobiles", `{bas} à {haut}`)
	verifie(vpres(a, vec(0.48688, -0.22755, 0.84331)) and vpres(g, vec(0.48688, 0.22755, -0.84331)), "à demi repliées, les deux ailes en miroir", a)
	moi:SetAttribute(attribut, not off)
	avance(0.6)
	bas = releve(ailes, "DD", 1)
	verifie(bas < 0, "rallumé : elles battent de nouveau")
end
deux:SetAttribute("TrainingMachine", nil)

print("== accessoires de dos")
verifie(sac.Transparency == 1 and sac.Image.Transparency == 1 and sac.Parent.Parent == cDeux, "sac à dos caché, pas supprimé")
verifie(chapeau.Transparency == 0.25 and chapeau.Image.Transparency == 0, "le chapeau reste")
local cape = accessoire(cDeux, "Cape", "Back")
avance(0.3)
verifie(cape.Transparency == 1, "arrivé après les ailes : caché aussi")
deux:SetAttribute("Disguised", 3)
avance(0.3)
verifie(nombre(cDeux) == 0 and A.Worn(deux) == nil, "déguisé : pas d'ailes")
verifie(sac.Transparency == 0.25 and sac.Image.Transparency == 0 and cape.Transparency == 0.25, "ailes retirées : accessoires rendus", sac.Transparency)
deux:SetAttribute("Disguised", nil)
avance(0.3)
verifie(nombre(cDeux) == 1 and sac.Transparency == 1, "fin du déguisement : ailes remises, sac caché")

print("== buste, réapparition, départ")
cDeux.UpperTorso.Size = vec(3, 2, 1.4)
avance(0.3)
verifie(nombre(cDeux) == 1 and proche(A.Worn(deux)._p.Echelle, 1.1) and vpres(A.Worn(deux).Attache.Dos.WorldPosition, vec(0, 3.51, 0.75)), "buste agrandi : refaites à 1,1, une seule paire", nombre(cDeux))
cDeux.UpperTorso:Destroy()
avance(0.02)
verifie(nombre(cDeux) == 0, "buste remplacé : retirées à l'image même")
cree("Part", "UpperTorso", cDeux, { Size = vec(1.94, 1.6, 1), CFrame = cf(vec(0, 3.4, 0)) })
avance(0.3)
verifie(nombre(cDeux) == 1 and A.Worn(deux).Attache.NightWingsWeld.Part0 == cDeux.UpperTorso, "puis soudées au nouveau")
local avant = A.Worn(deux)
local cNeuf = personnage(deux, 2)
local sacNeuf = accessoire(cNeuf, "Sac", "Back")
avance(0.3)
verifie(nombre(cNeuf) == 1 and A.Worn(deux) ~= avant and avant.Parent == nil and sacNeuf.Transparency == 1, "réapparu : des ailes neuves, sac caché de nouveau")
une:SetAttribute("NightsSurvived", 2)
avance(0.3)
verifie(nombre(cUne) == 1 and sacUne.Transparency == 1, "2e nuit gagnée en jeu : elles arrivent seules")
deux.Parent = nil
cNeuf:Destroy()
avance(0.3)
local restes = 0
for _, d in Workspace:GetDescendants() do if d.Name == "FX_AilesNuit" then restes += 1 end end
verifie(A.Worn(deux) == nil and restes == 2, "parti : oublié, aucune aile orpheline", restes)
print(string.format("%d vérification(s), %d échec(s)", total, echecs))

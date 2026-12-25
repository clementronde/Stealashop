-- Banc aurasobjets (L-1054, 25/12) : VRAIS ObjectAuraController et Config/ObjectAuras sur le monde à CFrame complètes de convoite-banc/feu.luau
-- (collé avant, jusqu'à ses modèles). Attentes en littéraux, calculées à part d'après la fiche et la démo de Clément.
local proche = function(a, b, e) return math.abs(a - b) < (e or 1e-4) end
local function vpres(a, b, e) return (a - b).Magnitude < (e or 1e-4) end
-- Ce que ce monde n'a pas : mise à l'échelle, Position d'un Attachment, couleurs mélangées, PreRender.
function M.ScaleTo(o, k)
	local pivot = o._p.Pivot
	for _, d in o:GetDescendants() do
		if d:IsA("BasePart") then
			local rel = pivot:ToObjectSpace(d.CFrame)
			d.Size = d.Size * k
			d.CFrame = pivot * CFrame.new(rel.Position * k) * rel.Rotation
		elseif d:IsA("Attachment") then
			d.CFrame = CFrame.new(d.CFrame.Position * k) * d.CFrame.Rotation
		end
	end
end
-- Une copie a sa propre PrimaryPart (Roblox la suit ; ce monde gardait celle de l'original).
local copier = M.Clone
function M.Clone(o)
	local copie = copier(o)
	local tete = o._p.PrimaryPart
	if tete then copie._p.PrimaryPart = copie:FindFirstChild(tete._p.Name, true) end
	return copie
end
local ecrire = meta.__newindex
meta.__newindex = function(o, k, v)
	if k == "Position" and o.ClassName == "Attachment" then k, v = "CFrame", CFrame.new(v) * o._p.CFrame.Rotation end
	ecrire(o, k, v)
end
local function teinte(n) return { couleur = n, Lerp = function(_, autre, f) return teinte(n .. ">" .. autre.couleur .. "@" .. string.format("%.2f", f)) end } end
couleur = function(r, g, b) return teinte(if g then `{r},{g},{b}` else tostring(r)) end
local rendu = signal()
services.RunService.PreRender = rendu
battement:Connect(function() rendu:Fire() end)

local ALLUME = true
cree("ModuleScript", "ObjectAuras", Shared.Config, { Chemin = "shared/Config/ObjectAuras.luau" })
charges[cree("ModuleScript", "LiveFeatures", Shared)] = { On = function(nom) return nom == "ObjectAuras" and ALLUME end }
charges[cree("ModuleScript", "RarityHalo", Shared)] = { DisplayPart = "RarityHalo", DisplayMargin = tonumber(string.match(SOURCES.actuel["shared/RarityHalo.luau"], "local HALO_MARGIN = ([%d%.]+)")) }
verifie(string.find(SOURCES.actuel["shared/RarityHalo.luau"], "RarityHalo.DisplayMargin = HALO_MARGIN", 1, true) ~= nil, "RarityHalo donne sa marge")

-- Modèles de Clément, réduits : objet de 5 studs de haut, 4 de large, 2 de profondeur.
local dossier = cree("Folder", "AurasObjets", FX)
local DEMI = axe(0, math.pi, 0)
local function modele(id)
	local m = cree("Model", "FX_AuraObjet_" .. id, dossier, { Pivot = cf(vec()) }, { HauteurObjet = 5 })
	local root = cree("Part", "Root", m, { Size = vec(4, 5, 2), CFrame = cf(vec(0, 2.5, 0)) })
	m._p.PrimaryPart = root
	return m, root
end
local g, gRoot = modele("Z11_Grimoire")
cree("PointLight", "Aura", cree("Attachment", "LumiereOeil", gRoot, { CFrame = cf(vec(0, 0.25, -2)) }), { Enabled = true, Brightness = 1.6, Color = teinte("violet") })
-- Places de repos comme dans la place : cercle à t = 0 sans balancement, demi-tour de l'import, pivot de ∓0,6 rad pour les pages.
local function piece(nom, pos, rot, orbite) return cree("Part", nom, g, { Size = vec(1, 1, 0.3), CFrame = cf(pos) * rot, Transparency = 0 }, { Orbite = orbite }) end
piece("Pierre1", vec(0, -0.1, -2.25), DEMI, 0)
piece("Signe1Devant", vec(0, -0.1, -2.385), DEMI)
piece("Signe1Derriere", vec(0, -0.1, -2.115), DEMI)
piece("Page1", vec(3, 2.4, 0), axe(0, -0.6, 0) * DEMI, 1)
piece("Pierre2", vec(0, 4.9, 2.25), DEMI, 2)
piece("Page2", vec(-3, 2.4, 0), axe(0, 0.6, 0) * DEMI, 3)
piece("Oeil_bord", vec(-0.2, 3, -0.8), DEMI).Transparency = 1
cree("ParticleEmitter", "Volutes", cree("Part", "MagiePages", g, { Size = vec(1, 1, 1), CFrame = cf(vec(0, 4.75, 0)) }), { Rate = 8, Enabled = true })
cree("ParticleEmitter", "Braises", g.MagiePages, { Rate = 7, Enabled = true })
cree("ParticleEmitter", "Gerbe", cree("Part", "GerbeOeil", g, { Size = vec(1, 1, 1), CFrame = cf(vec(-0.2, 3, -0.85)) }), { Rate = 45, Enabled = false })
local c, cRoot = modele("Z11_Graal")
cree("PointLight", "Aura", cree("Attachment", "LumiereFeu", cRoot, { CFrame = cf(vec(0, 2.4, -0.4)) }), { Enabled = true, Brightness = 1.5, Color = teinte("orange") })
cree("ParticleEmitter", "Flammes", cree("Part", "Feu", c, { Size = vec(1, 0.1, 1), CFrame = cf(vec(0, 4.3, 0)) }), { Rate = 9, Enabled = true })
cree("ParticleEmitter", "Braises", c.Feu, { Rate = 4, Enabled = true })

-- Objet exposé de `haut` studs, bas à y = 3 ; son halo dépasse de 0,3 stud de chaque côté.
local function expose(id, x, haut, tour, attrs)
	local a = attrs or {}
	a.ItemId = id
	local pivot = cf(vec(x, 3, 0)) * axe(0, tour or 0, 0)
	local m = cree("Model", "Expose", Workspace, { Pivot = pivot }, a)
	local halo = cree("Part", "RarityHalo", m, { Size = vec(4.6, haut + 0.6, 2.6), CFrame = pivot * CFrame.new(0, haut / 2, 0) })
	cree("ParticleEmitter", "HaloSparkles", halo, { Enabled = true })
	cree("PointLight", "HaloLight", halo, { Enabled = true })
	pose(m, "DisplayItem")
	return m, halo
end
local Reglages = charge(Shared.Config.ObjectAuras)
local A = controleur("ObjectAuraController")

print("== la fiche de Clément")
for _, l in { { 0.06, 0.5 }, { 0.3, 1 }, { 0.775, 0.5 }, { 2, 0 }, { 4.56, 0.5 } } do
	verifie(proche(A.EyeAt(l[1]), l[2]), `œil à {l[1]} s : {l[2]}`, A.EyeAt(l[1]))
end
local taille = vec(4, 5, 2)
verifie(vpres(A.OrbitAt(1, 0, taille, 1, false).Position, vec(1.5, 0.0712811, -1.9485572)), "orbite à 1 s (un douzième de tour)", A.OrbitAt(1, 0, taille, 1, false).Position)
verifie(vpres(A.OrbitAt(0, 1, taille, 1, true).Position, vec(3, 2.4 + 0.2 * -0.6118579, 0)), "deuxième place : un quart de tour plus loin", A.OrbitAt(0, 1, taille, 1, true).Position)
verifie(vpres(A.OrbitAt(6, 0, taille, 1, false).Position - A.OrbitAt(0, 2, taille, 1, false).Position, vec(0, 0.2 * (0.6215240 + 0.5506855), 0), 0.3), "un demi-tour en 6 s", A.OrbitAt(6, 0, taille, 1, false).Position)

print("== posé et suivi")
tache.spawn(A.Start)
camera(0, 5, 20)
local livre, livreHalo = expose("Z11_Grimoire", 0, 10, math.pi / 2)
local naissance = nil
avance(0.3, function() if naissance == nil and next(A.GetState()) then naissance = horloge end end)
local ranges = Workspace:FindFirstChild("ObjectAuras")
local aura = ranges:FindFirstChild("FX_AuraObjet_Z11_Grimoire") or livre:FindFirstChild("FX_AuraObjet_Z11_Grimoire")
verifie(aura ~= nil and #livre:GetChildren() == 1, "copie rangée hors de l'objet", #livre:GetChildren())
verifie(vpres(aura.Root.Size, vec(8, 10, 4)) and vpres(aura.Root.CFrame.Position, vec(0, 8, 0)), "objet de 10 studs : aura deux fois plus grande, au bas de l'objet", aura.Root.CFrame.Position)
verifie(vpres(aura.MagiePages.CFrame.Position, vec(0, 12.5, 0)), "le feu des pages à sa place", aura.MagiePages.CFrame.Position)
local signe = aura.Pierre1.CFrame:ToObjectSpace(aura.Signe1Devant.CFrame).Position
verifie(vpres(signe, vec(0, 0, 0.27)), "le signe suit sa pierre, à l'échelle", signe)
-- Quart de tour de l'objet : la pierre part devant lui (−Z local = −X du monde).
local depart = aura.Pierre1.CFrame.Position
verifie(depart.X < -4 and math.abs(depart.Z) < 1.2, "la première pierre part devant l'objet tourné", depart)
local droite = (livreHalo.CFrame.Rotation:Inverse() * aura.Page1.CFrame.Rotation * DEMI:Inverse())
local attendue = A.OrbitAt(horloge - naissance, 1, vec(8, 10, 4), 2, true).Rotation
verifie(vpres(droite * vec(0, 0, 1), attendue * vec(0, 0, 1), 0.001) and vpres(droite * vec(0, 1, 0), attendue * vec(0, 1, 0), 0.001), "page : le demi-tour de l'import gardé, son pivot pas compté deux fois", droite * vec(0, 0, 1))
local avantSaut = aura.MagiePages.CFrame.Position.Y
livreHalo.CFrame = CFrame.new(0, 0.9, 0) * livreHalo.CFrame
avance(0.02)
verifie(proche(aura.MagiePages.CFrame.Position.Y - avantSaut, 0.9), "l'objet saute de 0,9 stud : l'aura aussi", aura.MagiePages.CFrame.Position.Y - avantSaut)
local vu, pleine, gerbe, forte = 0, 0, 0, 0
avance(4.5, function()
	if aura.Oeil_bord.Transparency < 1 then vu += 1 end
	if aura.Oeil_bord.Transparency == 0 then pleine += 1 end
	if aura.GerbeOeil.Gerbe.Enabled then gerbe += 1 end
	forte = math.max(forte, aura.Root.LumiereOeil.Aura.Brightness)
end)
verifie(math.abs(vu - 66) <= 2 and math.abs(pleine - 20) <= 2, "œil : visible 1,1 s toutes les 4,5 s, plein 0,33 s (60 images/s)", `{vu}, {pleine}`)
verifie(math.abs(gerbe - 7) <= 1 and proche(forte, 3.8, 0.01), "gerbe 0,12 s, lumière jusqu'à 3,8", `{gerbe}, {forte}`)

print("== distances")
camera(0, 8.9, 60)
avance(0.3)
verifie(A.GetState()[livre] == "Far" and aura.MagiePages.Volutes.Rate == 4 and not aura.Root.LumiereOeil.Aura.Enabled, "à 60 studs : débit divisé par 2, sans lumière", A.GetState()[livre])
local fige = aura.Pierre1.CFrame.Position
avance(1)
verifie(vpres(aura.Pierre1.CFrame.Position, fige) and aura.Oeil_bord.Transparency == 1 and not aura.GerbeOeil.Gerbe.Enabled, "pièces figées, œil éteint")
camera(0, 8.9, 20)
avance(0.3)
verifie(A.GetState()[livre] == "Lit" and aura.MagiePages.Volutes.Rate == 8 and (aura.Pierre1.CFrame.Position - fige).Magnitude < 1.5, "revenu : complète, elle repart d'où elle s'était figée", (aura.Pierre1.CFrame.Position - fige).Magnitude)
camera(0, 8.9, 91)
avance(0.3)
verifie(A.GetState()[livre] == "Far", "91 studs : gardée (pas de clignotement à la limite)")
camera(0, 8.9, 94)
avance(0.3)
verifie(next(A.GetState()) == nil and #ranges:GetChildren() == 0, "au-delà : retirée")
camera(0, 8.9, 91)
avance(0.3)
verifie(next(A.GetState()) == nil, "91 studs en arrivant : pas encore")
camera(0, 8.9, 20)

print("== mutation, réglage, interrupteur")
livre:SetAttribute("Autre", 1)
local coupe = expose("Z11_Graal", 5, 5, 0, { MutationEffect = "Gold" })
avance(0.3)
local feuMute = ranges:FindFirstChild("FX_AuraObjet_Z11_Graal")
verifie(feuMute.Feu.Flammes.Enabled and not feuMute.Feu.Braises.Enabled and not feuMute.Root.LumiereFeu.Aura.Enabled, "mutation : ni braises ni lumière, le feu reste")
retire(coupe, "DisplayItem")
verifie(ranges:FindFirstChild("FX_AuraObjet_Z11_Graal") == nil, "objet repris : aura retirée tout de suite")
local graal = expose("Z11_Graal", 5, 5, 0, { MutationSize = "Big" })
avance(0.3)
local feu = ranges:FindFirstChild("FX_AuraObjet_Z11_Graal")
verifie(feu.Feu.Braises.Enabled and feu.Root.LumiereFeu.Aura.Enabled and vpres(feu.Feu.CFrame.Position, vec(5, 7.3, 0)), "Graal sans mutation d'effet : feu, braises et lumière, dans la coupe", feu.Feu.CFrame.Position)
local bas, haut = math.huge, -math.huge
avance(3, function() local b = feu.Root.LumiereFeu.Aura.Brightness bas, haut = math.min(bas, b), math.max(haut, b) end)
verifie(bas < 1.3 and haut > 1.7 and bas >= 0 and haut <= 3, "la lumière du feu vacille autour de 1,5", `{bas} à {haut}`)
moi:SetAttribute(charge(Shared.Config.Settings).VfxAttribute, false)
avance(0.3)
verifie(#ranges:GetChildren() == 0, "VISUAL EFFECTS sur OFF : aucune aura")
moi:SetAttribute(charge(Shared.Config.Settings).VfxAttribute, true)
avance(0.3)
verifie(#ranges:GetChildren() == 2, "rallumé : elles reviennent")
ALLUME = false
avance(0.3)
verifie(#ranges:GetChildren() == 0, "interrupteur coupé : aucune aura")
Reglages.StripSparkles(graal, "Z11_Graal", "RarityHalo")
verifie(graal.RarityHalo:FindFirstChild("HaloSparkles") ~= nil, "coupé : les étincelles du halo restent")
ALLUME = true
Reglages.StripSparkles(graal, "Z11_Graal", "RarityHalo")
verifie(graal.RarityHalo:FindFirstChild("HaloSparkles") == nil and graal.RarityHalo:FindFirstChild("HaloLight") ~= nil, "allumé : l'aura remplace les étincelles, la lumière du halo reste")
local banane = expose("Z1_Banane", 8, 5)
Reglages.StripSparkles(banane, "Z1_Banane", "RarityHalo")
avance(0.3)
verifie(banane.RarityHalo:FindFirstChild("HaloSparkles") ~= nil and A.GetState()[banane] == nil, "objet sans aura : rien ne change")

print("== au plus 12 auras et 6 lumières")
retire(livre, "DisplayItem")
retire(graal, "DisplayItem")
local file = {}
for i = 1, 15 do file[i] = expose("Z11_Graal", i * 2, 5) end
camera(0, 5.5, 0)
avance(0.3)
local etat, allumees, posees = A.GetState(), "", 0
for i, m in file do
	if etat[m] then posees += 1 end
	if etat[m] == "Lit" then allumees ..= i .. " " end
end
verifie(posees == 12 and etat[file[12]] ~= nil and etat[file[13]] == nil, "les 12 plus proches", posees)
verifie(allumees == "1 2 3 4 5 6 ", "lumière aux 6 plus proches", allumees)
print(string.format("%d vérification(s), %d échec(s)", total, echecs))

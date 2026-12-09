--!nocheck
-- MAP-009, script 09 : zone 3 (Noel), les symboles des plaques et des affiches deviennent plus grands (deuxieme passe, map-zones, 09/12).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, APRES le script 04. Les scripts 01 a 07 ne se relancent pas.
-- Retour du Chef (09/12) : les symboles sont trop petits sur leurs plaques ; l'etoile de WISH LIST ressemble a une fleur.
-- Ce que fait le script : pour chacun des 7 symboles de Workspace/_PROTO_ZONE3_NOEL/Z3_Symboles, il retrouve la plaque qui le porte (SignPart, Aff_Bande1, Aff_Bande2,
-- Patinoire_PortiquePl), lit sa taille, supprime l'ancien dossier de symbole et le reconstruit :
--   - plaques d'enseigne (SignPart, 83 x 12) : le symbole fait 62 % de la hauteur, trois exemplaires cote a cote (cadeaux de trois couleurs a l'atelier, enveloppes a la poste) ;
--   - affiches (12 x 6,5) : 66 % de la hauteur, deux exemplaires ;
--   - portique de la patinoire (11,6 x 3,4) : flocon a 75 % de la hauteur, trois exemplaires.
--   (A la lecture du script 04 : le cadeau et l'enveloppe faisaient deja 71 % et 53 % de la plaque en hauteur ; c'est la largeur de 83 studs qui restait vide. Les trois exemplaires la remplissent.)
--   - l'etoile de WISH LIST est une vraie etoile a cinq branches (cinq barres doree en pentagramme epais sur la pastille creme, coeur rouge), plus la fleur de 4 batons.
-- Rien d'autre : les SignPart, les affiches et le reste de la facade ne bougent pas. Aucun texte, aucun Script, aucun Highlight, aucun tag.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-09_MAP009_enseignes_plus_grandes (copie de Z3_Symboles). Un second lancement ne fait rien (attribut MAP009_Z3_SYMBOLES2).
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE3_NOEL"
local DATE = "2026-12-09"
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 09] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
local symRoot = pilote and pilote:FindFirstChild("Z3_Symboles")
if not (symRoot and pilote:FindFirstChild("GAB_Magasin_Nord") and pilote:FindFirstChild("GAB_Magasin_Sud")) then
	note("[MAP009 09] ARRET : Z3_Symboles introuvable (le script 04 n'a pas ete lance ?). Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute("MAP009_Z3_SYMBOLES2") then
	note("[MAP009 09] deja fait (attribut MAP009_Z3_SYMBOLES2) : rien a faire.")
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local MS = game:GetService("MaterialService")
CS:SetWaypoint("map009_09 debut")
local STUDS_OK = MS:FindFirstChild("Studs") ~= nil
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = DATE .. "_MAP009_enseignes_plus_grandes"
local nm, kk = bname, 1
while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
local bk = symRoot:Clone(); bk.Name = nm; bk.Parent = mb
note(("[MAP009 09] sauvegarde : MapBackups/%s (copie de Z3_Symboles, %d descendants)."):format(nm, #bk:GetDescendants()))

-- ---------------------------------------------------------------- aides (memes que le script 04)
local function hex(h) return Color3.fromHex(h) end
local CREAM, RED, DRED, NAVY, GOLD, GREEN, BLUE, ICE, YELLOW = "F1E9D2", "C8362C", "A82820", "1E3F8A", "C39443", "2FA36B", "2F6FB5", "BFE3F5", "F2B53B"
local nParts = 0
local function pc(parent, F, name, w, h, d, x, y, layer, color, rotZ, round)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Color = hex(color)
	p.Material = Enum.Material.Plastic
	if STUDS_OK then p.MaterialVariant = "Studs" end
	local cf = F * CFrame.new(x, y, layer + d / 2) * CFrame.Angles(0, 0, math.rad(rotZ or 0))
	if round then
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(d, w, h)
		p.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
	else
		p.Size = Vector3.new(w, h, d)
		p.CFrame = cf
	end
	p.Parent = parent
	nParts += 1
	return p
end

-- ---------------------------------------------------------------- symboles (s = echelle ; H = hauteur a l'echelle 1 ; cy = decalage du centre visuel)
local SYM = {}
-- cadeau : palette { corps, couvercle, ruban }
SYM.gift = function(par, F, s, pal)
	pal = pal or { RED, DRED, CREAM }
	pc(par, F, "Cadeau_Corps", 8.2 * s, 5.2 * s, 0.5 * s, 0, -1.3 * s, 0, pal[1])
	pc(par, F, "Cadeau_Couvercle", 9.0 * s, 1.5 * s, 0.6 * s, 0, 1.95 * s, 0, pal[2])
	pc(par, F, "Cadeau_RubanV", 1.5 * s, 6.9 * s, 0.8 * s, 0, 0.3 * s, 0, pal[3])
	pc(par, F, "Cadeau_RubanH", 8.2 * s, 1.1 * s, 0.7 * s, 0, -1.3 * s, 0, pal[3])
	pc(par, F, "Cadeau_NoeudG", 2.3 * s, 2.3 * s, 0.6 * s, -1.7 * s, 3.5 * s, 0, GOLD, 45)
	pc(par, F, "Cadeau_NoeudD", 2.3 * s, 2.3 * s, 0.6 * s, 1.7 * s, 3.5 * s, 0, GOLD, 45)
	pc(par, F, "Cadeau_Noeud", 1.2 * s, 1.2 * s, 0.9 * s, 0, 3.2 * s, 0, pal[3])
end
-- enveloppe : corps et cachet de couleurs donnees
SYM.envelope = function(par, F, s, pal)
	pal = pal or { NAVY, RED }
	pc(par, F, "Enveloppe_Corps", 10.0 * s, 6.4 * s, 0.5 * s, 0, -0.4 * s, 0, pal[1])
	pc(par, F, "Enveloppe_RabatG", 5.83 * s, 0.45 * s, 0.7 * s, -2.5 * s, 1.3 * s, 0, CREAM, -31)
	pc(par, F, "Enveloppe_RabatD", 5.83 * s, 0.45 * s, 0.7 * s, 2.5 * s, 1.3 * s, 0, CREAM, 31)
	pc(par, F, "Enveloppe_Cachet", 1.9 * s, 1.9 * s, 0.9 * s, 0, -0.2 * s, 0, pal[2], 0, true)
end
-- vraie etoile a cinq branches : pastille creme, cinq barres dorees en pentagramme (chacune a une epaisseur differente : pas de z-fighting), coeur rouge
SYM.star = function(par, F, s)
	pc(par, F, "Etoile_Plaque", 5.2 * s, 5.2 * s, 0.3 * s, 0, 0, 0, CREAM, 0, true)
	local R, t = 2.2 * s, 0.46 * s
	local v = {}
	for k = 0, 4 do
		local a = math.rad(90 + 72 * k)
		v[k] = { R * math.cos(a), R * math.sin(a) }
	end
	for k = 0, 4 do
		local a, b = v[k], v[(k + 2) % 5]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local len = math.sqrt(dx * dx + dy * dy) + t * 0.5
		pc(par, F, "Etoile_Branche" .. (k + 1), len, t, (0.45 + k * 0.03) * s, (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, 0.3 * s, GOLD, math.deg(math.atan2(dy, dx)))
	end
	pc(par, F, "Etoile_Coeur", 1.5 * s, 1.5 * s, 0.75 * s, 0, 0, 0.3 * s, RED, 0, true)
end
SYM.blocks = function(par, F, s)
	pc(par, F, "Cubes_Plaque", 5.2 * s, 5.2 * s, 0.3 * s, 0, 0, 0, CREAM, 0, true)
	pc(par, F, "Cube_Rouge", 1.7 * s, 1.7 * s, 0.5 * s, -0.95 * s, -0.95 * s, 0.3 * s, RED)
	pc(par, F, "Cube_Bleu", 1.7 * s, 1.7 * s, 0.5 * s, 0.95 * s, -0.95 * s, 0.3 * s, BLUE)
	pc(par, F, "Cube_Vert", 1.7 * s, 1.7 * s, 0.5 * s, 0, 0.8 * s, 0.3 * s, GREEN)
	pc(par, F, "Cube_Rond", 0.8 * s, 0.8 * s, 0.7 * s, 0, 0.8 * s, 0.3 * s, GOLD, 0, true)
end
SYM.airmail = function(par, F, s)
	pc(par, F, "Courrier_Plaque", 5.2 * s, 5.2 * s, 0.3 * s, 0, 0, 0, CREAM, 0, true)
	for i = 0, 4 do pc(par, F, "Courrier_Bande" .. i, 0.7 * s, 2.7 * s, 0.45 * s, (-1.6 + i * 0.8) * s, 0, 0.3 * s, i % 2 == 0 and RED or NAVY, 25) end
end
SYM.stamp = function(par, F, s)
	pc(par, F, "Timbre_Plaque", 5.2 * s, 5.2 * s, 0.3 * s, 0, 0, 0, CREAM, 0, true)
	pc(par, F, "Timbre_Cadre", 3.2 * s, 3.8 * s, 0.4 * s, 0, 0, 0.3 * s, RED)
	pc(par, F, "Timbre_Fond", 2.5 * s, 3.1 * s, 0.5 * s, 0, 0, 0.3 * s, CREAM)
	pc(par, F, "Timbre_Medaillon", 1.5 * s, 1.5 * s, 0.6 * s, 0, 0, 0.3 * s, NAVY, 0, true)
end
SYM.snowflake = function(par, F, s)
	for i, a in { 0, 60, 120 } do pc(par, F, "Flocon_Branche" .. i, 5.6 * s, 0.6 * s, (0.4 + i * 0.001) * s + 0.02 * i, 0, 0, 0, ICE, a) end
	pc(par, F, "Flocon_Coeur", 1.2 * s, 1.2 * s, 0.7 * s, 0, 0, 0, CREAM, 0, true)
end
-- hauteur a l'echelle 1, decalage du centre, part de la hauteur de la plaque, nombre d'exemplaires, ecart (part de la largeur), palettes par exemplaire
local CFG = {
	gift = { H = 9.0, cy = 0.6, frac = 0.62, n = 3, gap = 0.31, pals = { { RED, DRED, CREAM }, { BLUE, NAVY, CREAM }, { YELLOW, "D9942A", RED } } },
	envelope = { H = 6.4, cy = -0.4, frac = 0.62, n = 3, gap = 0.31, pals = { { NAVY, RED }, { "C8362C", NAVY }, { NAVY, RED } } },
	star = { H = 5.2, cy = 0, frac = 0.66, n = 2, gap = 0.255 },
	blocks = { H = 5.2, cy = 0, frac = 0.66, n = 2, gap = 0.255 },
	airmail = { H = 5.2, cy = 0, frac = 0.66, n = 2, gap = 0.255 },
	stamp = { H = 5.2, cy = 0, frac = 0.66, n = 2, gap = 0.255 },
	snowflake = { H = 5.6, cy = 0, frac = 0.75, n = 3, gap = 0.31 },
}

-- ---------------------------------------------------------------- reperes
local function findHost(owner, hostName)
	local scope
	if owner == "Nord" then scope = pilote:FindFirstChild("GAB_Magasin_Nord")
	elseif owner == "Sud" then scope = pilote:FindFirstChild("GAB_Magasin_Sud")
	else scope = pilote:FindFirstChild("Z3_Decor") end
	return scope and scope:FindFirstChild(hostName, true)
end
-- plaque mince alignee sur les axes : la normale est son axe le plus court, orientee du cote ou se trouvait l'ancien symbole
local function frameOf(host, oldFolder)
	local axes = { host.CFrame.RightVector, host.CFrame.UpVector, host.CFrame.LookVector }
	local sizes = { host.Size.X, host.Size.Y, host.Size.Z }
	local ai = 1
	for i = 2, 3 do if sizes[i] < sizes[ai] then ai = i end end
	local axis = axes[ai]
	local sum, n = Vector3.zero, 0
	for _, p in oldFolder:GetChildren() do
		if p:IsA("BasePart") then sum += p.Position - host.Position; n += 1 end
	end
	if n == 0 then return nil end
	local nrm = (sum / n):Dot(axis) >= 0 and axis or -axis
	local up = Vector3.yAxis
	local right = up:Cross(nrm)
	local function ext(dir)
		return math.abs(dir:Dot(axes[1])) * sizes[1] + math.abs(dir:Dot(axes[2])) * sizes[2] + math.abs(dir:Dot(axes[3])) * sizes[3]
	end
	local F = CFrame.fromMatrix(host.Position + nrm * (sizes[ai] / 2 + 0.03), right, up, nrm)
	return F, ext(right), ext(up)
end

-- ---------------------------------------------------------------- reconstruction
local nDone, report = 0, {}
for _, owner in symRoot:GetChildren() do
	if owner:IsA("Folder") then
		for _, sub in owner:GetChildren() do
			if sub:IsA("Folder") then
				local hostName, kind = sub.Name:match("^(.*)_([^_]+)$")
				local cfg = kind and CFG[kind]
				local host = hostName and findHost(owner.Name, hostName)
				if cfg and host and SYM[kind] then
					local F, W, Hh = frameOf(host, sub)
					if F then
						local newF = Instance.new("Folder")
						newF.Name = sub.Name
						local s = cfg.frac * Hh / cfg.H
						local before = nParts
						for j = 1, cfg.n do
							local xoff = (j - (cfg.n + 1) / 2) * cfg.gap * W
							SYM[kind](newF, F * CFrame.new(xoff, -cfg.cy * s, 0), s, cfg.pals and cfg.pals[j])
						end
						-- controle : hauteur et largeur occupees par le symbole contre la plaque
						local ymin, ymax, xmin, xmax = math.huge, -math.huge, math.huge, -math.huge
						for _, p in newF:GetChildren() do
							local cf, sz = p.CFrame, p.Size
							local hy = (math.abs(cf.RightVector.Y) * sz.X + math.abs(cf.UpVector.Y) * sz.Y + math.abs(cf.LookVector.Y) * sz.Z) / 2
							local rel = F:PointToObjectSpace(cf.Position)
							local hx = (math.abs(F.RightVector:Dot(cf.RightVector)) * sz.X + math.abs(F.RightVector:Dot(cf.UpVector)) * sz.Y + math.abs(F.RightVector:Dot(cf.LookVector)) * sz.Z) / 2
							ymin = math.min(ymin, cf.Position.Y - hy); ymax = math.max(ymax, cf.Position.Y + hy)
							xmin = math.min(xmin, rel.X - hx); xmax = math.max(xmax, rel.X + hx)
						end
						sub:Destroy()
						newF.Parent = owner
						nDone += 1
						local ok = (ymax - ymin) <= Hh * 0.96 and (xmax - xmin) <= W * 0.98
						report[#report + 1] = ("   %s/%s sur %s (%.1f x %.1f) : %d exemplaire(s), echelle %.2f, hauteur %.1f = %.0f %% de la plaque, largeur %.1f = %.0f %% ; %d pieces %s"):format(
							owner.Name, sub.Name, host.Name, W, Hh, cfg.n, s, ymax - ymin, 100 * (ymax - ymin) / Hh, xmax - xmin, 100 * (xmax - xmin) / W, nParts - before, ok and "OK" or "ECART : depasse la plaque")
					else
						report[#report + 1] = ("   %s/%s : dossier vide, laisse tel quel."):format(owner.Name, sub.Name)
					end
				else
					report[#report + 1] = ("   %s/%s : plaque ou type inconnu (%s, %s), laisse tel quel."):format(owner.Name, sub.Name, tostring(hostName), tostring(kind))
				end
			end
		end
	end
end
note(("[MAP009 09] %d symbole(s) reconstruit(s) sur 7 :"):format(nDone))
for _, l in report do note(l) end
local nScript, nHl, nText = 0, 0, 0
for _, d in symRoot:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
	if d:IsA("TextLabel") then nText += 1 end
end
note(("   controle : %d pieces posees ; scripts %d, Highlight %d, TextLabel %d (0 attendu partout)."):format(nParts, nScript, nHl, nText))
if nDone ~= 7 then note("   ECART : tous les symboles n'ont pas ete reconstruits, lire les lignes ci-dessus.") end
pilote:SetAttribute("MAP009_Z3_SYMBOLES2", true)
CS:SetWaypoint("map009_09 fin")
return fin()

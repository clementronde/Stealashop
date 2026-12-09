--!nocheck
-- L-681 points 1 et 2 / MAP-020 (09/12) : les ecrans de l'etage de la boutique du joueur.
--   Point 1 : les 8 Attachments `DisplayUpgradePoint` de `Floor_2/Floor2_A` (ForSlot 31 a 38) sont tournes de 180 degres autour de l'axe vertical : ils regardaient la facade
--             (-Z), ils regardent l'endroit ou l'on arrive par l'echelle. Rien n'est touche au rez-de-chaussee (DisplayUpgradePoint de PlotFloor).
--   Point 2 : l'ecran des presentoirs au niveau max (celui de StageUpgradePoint_n, n le plus grand sans depasser StageLevel) monte a l'etage, contre le mur en face de
--             l'echelle (le mur de facade de Floor_2, derriere Pane_Etage_C), tourne vers l'echelle. Choix : le point `StageUpgradePoint_2` QUITTE PlotFloor et est RECREE
--             dans Floor_2/Floor2_A (meme nom). Raisons (code lu sur origin/main, UpgradeController.signTarget, RayonService, ShopStageService) :
--               * StageLevel = nombre de rayons montres : avec l'etage (8 presentoirs au sol), StageLevel vaut au plus 2 ; un StageUpgradePoint_3 ou plus ne serait JAMAIS lu ;
--               * a StageLevel 2, _2 (z 37,6 dans le gabarit) est avance par le serveur jusqu'au fond de la boutique, MinBack = 8 : il tombe a z 5,6, a cote de l'echelle, c'est
--                 l'endroit ou Cantin voit l'ecran aujourd'hui ; StageUpgradePoint (niveau 1) est deja a z 5,6 : le repli reste au meme endroit ;
--               * Floor_2 est rangee hors du monde (ServerStorage/ShopFloorParking) tant que l'etage n'est pas achete : le code ne trouve alors pas _2 (FindFirstChild dans la
--                 boutique) et retombe sur StageUpgradePoint, au pied de l'echelle ; une fois l'etage montre, _2 est a l'etage ;
--               * deux points de meme nom dans une boutique rendraient la recherche ambigue (FindFirstChild recursif) : _2 est donc RETIRE de PlotFloor dans le gabarit
--                 PLOT_Shop ET dans les 6 parcelles PLOT_Shop_01 a _06 (les parcelles n'ont pas de Floor_2 : ShopStageService en pose une copie du gabarit).
--             Exclusion du serveur : ShopStageService.placePoints n'avance un StageUpgradePoint_n que s'il est a moins de BackZone (4) du fond du gabarit (z 40) ; le point de l'etage
--             est a z -38,9 : il n'avance JAMAIS, aucune exclusion a demander a Ironix (on peut quand meme ignorer les points sous Floor_2, par prudence).
-- Position : sur le plancher de l'etage, au centre (x 0), a 0,5 devant la face interieure du mur de facade (derriere Pane_Etage_C), tourne de +Z (vers l'echelle, z 5,6).
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, apres l'accord du Chef. DRY_RUN = true par defaut (rien n'est ecrit).
-- RESTAURER = true : remet les orientations, retire les StageUpgradePoint_2 de l'etage et rend ceux de PlotFloor (depuis la sauvegarde).
-- Sauvegarde : ServerStorage/MapBackups/2026-12-09_l681_ecrans_etage.
-- Point 3 de L-681 (barre de PV BB_WindowHP) : cote code, rien ici. Jamais touches : DisplayUpgradePoint du rez-de-chaussee, StageUpgradePoint (niveau 1), UpgradeSign, tags, scripts.

local DRY_RUN = true
local RESTAURER = false
local SUPPRIMER_AU_SOL = true      -- retirer StageUpgradePoint_2 de PlotFloor (gabarit et parcelles) ; false = ambiguite a regler cote code

local DATE = "2026-12-09"
local ETIQUETTE = "l681_ecrans_etage"
local DEV_PLACE_ID = 131580149465482
local MARQUE = "L681_Point"
local DISTANCE_MUR = 0.5
local BACK_ZONE, FOND_GABARIT = 4, 40

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local nOk, nEchec = 0, 0
local function check(cond, msg)
	if cond then nOk += 1; note("[OK] " .. msg) else nEchec += 1; note("[ECHEC] " .. msg) end
	return cond
end

if game.PlaceId ~= DEV_PLACE_ID then
	note(("[L681] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local function waypoint(s) pcall(function() CS:SetWaypoint(s) end) end
note(("[L681] ecrans de l'etage : %s%s"):format(RESTAURER and "RESTAURER" or "pose", DRY_RUN and " en DRY_RUN (rien n'est ecrit)" or " en ECRITURE"))

local function resoudre(nom)
	local c = game
	for seg in string.gmatch(nom, "[^%.]+") do c = c and c:FindFirstChild(seg) end
	return c
end
local function dossierSauvegarde(creer)
	local mb = SS:FindFirstChild("MapBackups")
	if not mb then
		if not creer then return nil end
		mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS
	end
	local nom = DATE .. "_" .. ETIQUETTE
	local f = mb:FindFirstChild(nom)
	if not f and creer then f = Instance.new("Folder"); f.Name = nom; f.Parent = mb end
	return f
end
local function plat(v) return Vector3.new(v.X, 0, v.Z) end

-- =========================================================== RESTAURER
if RESTAURER then
	local d = dossierSauvegarde(false)
	if not d then note("ARRET : aucune sauvegarde " .. DATE .. "_" .. ETIQUETTE); return fin() end
	waypoint("L681 avant restauration")
	local nRot, nSol, nPts = 0, 0, 0
	for _, c in d:GetChildren() do
		local kind = c:GetAttribute("Kind")
		if kind == "Rot" then
			local cont = resoudre(c:GetAttribute("Container") or "")
			local slot = c:GetAttribute("ForSlot")
			local cf = c:GetAttribute("CF")
			if cont then
				for _, a in cont:GetChildren() do
					if a:IsA("Attachment") and a.Name == "DisplayUpgradePoint" and a:GetAttribute("ForSlot") == slot then
						nRot += 1
						if not DRY_RUN then a.CFrame = cf end
					end
				end
			else
				check(false, "conteneur introuvable : " .. tostring(c:GetAttribute("Container")))
			end
		elseif kind == "Sol" then
			local parent = resoudre(c:GetAttribute("ParentPath") or "")
			if parent then
				nSol += 1
				local pt = c:FindFirstChild("StageUpgradePoint_2")
				if not DRY_RUN and pt then
					-- jamais deux points de meme nom : ceux du sol d'abord absents, ceux d'etage retires plus bas
					local copie = pt:Clone()
					copie.Parent = parent
				end
			else
				check(false, "parent introuvable : " .. tostring(c:GetAttribute("ParentPath")))
			end
		end
	end
	-- les points crees par ce script
	local places = { RS.Assets.Plots:FindFirstChild("PLOT_Shop") }
	local shops = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Hub") and workspace.Map.Hub:FindFirstChild("Shops")
	if shops then for _, s in shops:GetChildren() do places[#places + 1] = s end end
	for _, p in places do
		for _, x in p:GetDescendants() do
			if x:IsA("Attachment") and x:GetAttribute(MARQUE) then
				nPts += 1
				if not DRY_RUN then x:Destroy() end
			end
		end
	end
	note(("RESTAURER : %d orientations remises, %d points du sol rendus, %d points d'etage retires %s"):format(nRot, nSol, nPts, DRY_RUN and "(simule)" or ""))
	waypoint("L681 apres restauration")
	note(("[L681] RESTAURER termine : %d [OK], %d [ECHEC]"):format(nOk, nEchec))
	return fin()
end

-- =========================================================== LES BOUTIQUES CONCERNEES
local plots = {}
local gabarit = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Plots") and RS.Assets.Plots:FindFirstChild("PLOT_Shop")
if gabarit then plots[#plots + 1] = { nom = "gabarit PLOT_Shop", modele = gabarit } end
local shops = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Hub") and workspace.Map.Hub:FindFirstChild("Shops")
if shops then
	for _, s in shops:GetChildren() do
		if s:IsA("Model") and string.match(s.Name, "^PLOT_Shop_%d+$") then plots[#plots + 1] = { nom = s.Name, modele = s } end
	end
end
if not check(gabarit ~= nil, "gabarit ReplicatedStorage/Assets/Plots/PLOT_Shop trouve") then return fin() end
check(#plots >= 7, ("%d boutiques a traiter : le gabarit et %d parcelles du hub (6 attendues)"):format(#plots, #plots - 1))

local panneau = RS.Assets:FindFirstChild("UI") and RS.Assets.UI:FindFirstChild("UpgradeSign")
local signeTaille = Vector3.new(4.6, 4, 0.6)
if panneau then
	local _, s = panneau:GetBoundingBox()
	signeTaille = s
end
note(("panneau UpgradeSign : boite %.2f x %.2f x %.2f"):format(signeTaille.X, signeTaille.Y, signeTaille.Z))

-- l'etat d'avant : CFrame de tous les DisplayUpgradePoint hors etage (pour prouver qu'on n'y touche pas)
local function horsEtage(a, plot)
	local f = plot:FindFirstChild("Floor_2")
	return not (f and a:IsDescendantOf(f))
end
local avant = {}
for _, p in plots do
	for _, a in p.modele:GetDescendants() do
		if a:IsA("Attachment") and a.Name == "DisplayUpgradePoint" and horsEtage(a, p.modele) then avant[a] = a.CFrame end
	end
end
local nAvant = 0
for _ in avant do nAvant += 1 end
note(("%d DisplayUpgradePoint du rez-de-chaussee relus (ils ne seront pas touches)"):format(nAvant))

-- Floor_2 : seulement dans le gabarit aujourd'hui ; le script traite aussi une Floor_2 qui serait posee dans une parcelle.
local etages = {}
for _, p in plots do
	local f = p.modele:FindFirstChild("Floor_2")
	if f then etages[#etages + 1] = { plot = p, etage = f } end
end
note(("%d Floor_2 trouvee(s) : %s"):format(#etages, #etages > 0 and (function() local t = {} for _, e in etages do t[#t + 1] = e.plot.nom end return table.concat(t, ", ") end)() or "-"))
if #etages == 1 and etages[1].plot.modele == gabarit then
	note("INFO : les parcelles du hub n'ont pas de Floor_2 posee (ShopStageService en copie une depuis le gabarit au Play) : seul le gabarit porte l'etage")
end

local ordres = {}     -- ce qui sera ecrit
local function reperes(e)
	local f = e.etage
	local sol = f:FindFirstChild("Floor2_A")
	local echelle = f:FindFirstChild("Ladder")
	local mat = echelle and (echelle:FindFirstChild("ClimbTruss") or echelle:FindFirstChildWhichIsA("BasePart", true))
	local vitre = f:FindFirstChild("Pane_Etage_C")
	return sol, mat, vitre
end

for _, e in etages do
	note(("--- %s / Floor_2"):format(e.plot.nom))
	local sol, mat, vitre = reperes(e)
	if not check(sol ~= nil and sol:IsA("BasePart"), e.plot.nom .. " : Floor2_A trouve") then continue end
	if not check(mat ~= nil, e.plot.nom .. " : l'echelle (Ladder/ClimbTruss) trouvee") then continue end
	local echellePos = mat.Position

	-- point 1 : orientations
	local pts = {}
	for _, a in sol:GetChildren() do
		if a:IsA("Attachment") and a.Name == "DisplayUpgradePoint" then pts[#pts + 1] = a end
	end
	table.sort(pts, function(a, b) return (a:GetAttribute("ForSlot") or 0) < (b:GetAttribute("ForSlot") or 0) end)
	check(#pts == 8, ("%s : %d DisplayUpgradePoint dans Floor2_A (8 attendus, ForSlot 31 a 38)"):format(e.plot.nom, #pts))
	local aTourner = 0
	for _, a in pts do
		local v = plat(a.WorldCFrame.LookVector)
		local versEchelle = plat(echellePos - a.WorldCFrame.Position)
		local deja = v.Magnitude > 1e-3 and v.Unit:Dot(versEchelle.Unit) > 0
		note(("  ForSlot %s : regard (%.2f ; %.2f), vers l'echelle %s"):format(tostring(a:GetAttribute("ForSlot")), v.X, v.Z, deja and "oui, deja" or "non -> a tourner de 180"))
		if not deja then
			aTourner += 1
			ordres[#ordres + 1] = { genre = "rot", att = a, cf = a.CFrame, conteneur = sol:GetFullName(), slot = a:GetAttribute("ForSlot") }
		end
	end
	note(("%s : %d points a tourner"):format(e.plot.nom, aTourner))

	-- point 2 : StageUpgradePoint_2 a l'etage
	local interieur = sol.CFrame * CFrame.new(0, 0, -sol.Size.Z / 2 + 1.1)
	if vitre then interieur = vitre.CFrame * CFrame.new(0, 0, vitre.Size.Z / 2) end
	local wp = (interieur * CFrame.new(0, 0, DISTANCE_MUR)).Position
	wp = Vector3.new(wp.X, sol.Position.Y + sol.Size.Y / 2, wp.Z)
	local dir = plat(echellePos - wp).Unit
	local cible = sol.CFrame:ToObjectSpace(CFrame.lookAt(wp, wp + dir))
	local existant = sol:FindFirstChild("StageUpgradePoint_2")
	note(("%s : StageUpgradePoint_2 de l'etage en (%.2f ; %.2f ; %.2f), regard (%.2f ; %.2f)%s"):format(e.plot.nom, wp.X, wp.Y, wp.Z, dir.X, dir.Z, existant and " (existe deja : mis a jour)" or ""))
	ordres[#ordres + 1] = { genre = "etage", sol = sol, cf = cible, existant = existant, pos = wp, dir = dir, plot = e.plot, etage = e.etage }
end

-- le point _2 au sol : gabarit et parcelles
local nSol = 0
for _, p in plots do
	local pf = p.modele:FindFirstChild("PlotFloor")
	for _, a in p.modele:GetDescendants() do
		if a:IsA("Attachment") and a.Name == "StageUpgradePoint_2" and horsEtage(a, p.modele) and not a:GetAttribute(MARQUE) then
			nSol += 1
			note(("  %s : StageUpgradePoint_2 au sol dans %s, (%.2f ; %.2f ; %.2f) -> %s"):format(p.nom, a.Parent and a.Parent.Name or "?", a.WorldCFrame.Position.X, a.WorldCFrame.Position.Y, a.WorldCFrame.Position.Z, SUPPRIMER_AU_SOL and "retire" or "garde (SUPPRIMER_AU_SOL = false)"))
			if SUPPRIMER_AU_SOL then ordres[#ordres + 1] = { genre = "sol", att = a, plot = p } end
		end
	end
	local niveau1 = pf and pf:FindFirstChild("StageUpgradePoint")
	note(("  %s : StageUpgradePoint (niveau 1) %s, gardé tel quel"):format(p.nom, niveau1 and "present" or "ABSENT"))
end
note(("%d StageUpgradePoint_2 au sol dans les boutiques"):format(nSol))

-- INFO : presentoirs bonus (ForSlot 21 a 30) dont le point est dans PlotFloor mais qui sont physiquement a l'etage
for _, p in plots do
	local pf = p.modele:FindFirstChild("PlotFloor")
	if pf then
		local n = 0
		for _, a in pf:GetChildren() do
			if a:IsA("Attachment") and a.Name == "DisplayUpgradePoint" and a.WorldCFrame.Position.Y - pf.Position.Y > 10 then n += 1 end
		end
		if n > 0 then note(("INFO %s : %d DisplayUpgradePoint de PlotFloor sont a l'etage (non touches, hors de L-681)"):format(p.nom, n)) end
	end
end

-- boite du panneau contre le mur : rien d'autre dans Floor_2 ne la coupe ?
local function aabb(cf, s)
	local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, sx in { -1, 1 } do for _, sy in { -1, 1 } do for _, sz in { -1, 1 } do
		local p = cf:PointToWorldSpace(Vector3.new(sx * s.X / 2, sy * s.Y / 2, sz * s.Z / 2))
		lo = Vector3.new(math.min(lo.X, p.X), math.min(lo.Y, p.Y), math.min(lo.Z, p.Z))
		hi = Vector3.new(math.max(hi.X, p.X), math.max(hi.Y, p.Y), math.max(hi.Z, p.Z))
	end end end
	return lo, hi
end
local function coupe(l1, h1, l2, h2)
	return l1.X < h2.X and h1.X > l2.X and l1.Y < h2.Y and h1.Y > l2.Y and l1.Z < h2.Z and h1.Z > l2.Z
end
for _, o in ordres do
	if o.genre == "etage" then
		local centre = CFrame.lookAt(o.pos + Vector3.new(0, signeTaille.Y / 2, 0), o.pos + Vector3.new(0, signeTaille.Y / 2, 0) + o.dir)
		local lo, hi = aabb(centre, signeTaille - Vector3.new(0.1, 0.1, 0.02))
		local gene = {}
		for _, x in o.etage:GetDescendants() do
			if x:IsA("BasePart") then
				local l2, h2 = aabb(x.CFrame, x.Size)
				if coupe(lo, hi, l2, h2) then gene[#gene + 1] = x.Name end
			end
		end
		o.gene = gene
		note(("%s : panneau (%.1f x %.1f x %.1f) contre le mur : %d piece(s) de Floor_2 le coupent%s"):format(o.plot.nom, signeTaille.X, signeTaille.Y, signeTaille.Z, #gene, #gene > 0 and (" : " .. table.concat(gene, ", ")) or ""))
		-- ecart au fond du gabarit (BackZone) : le point n'avance jamais avec StageDepth
		local zPlot = o.plot.modele:GetPivot():PointToObjectSpace(o.pos).Z
		note(("%s : z du point dans le repere de la boutique = %.1f, fond du gabarit %d, BackZone %d -> %s"):format(o.plot.nom, zPlot, FOND_GABARIT, BACK_ZONE,
			(FOND_GABARIT - zPlot > BACK_ZONE) and "il n'avance jamais avec le fond" or "ATTENTION : dans la zone des points du fond"))
	end
end

if DRY_RUN then
	local r = { rot = 0, etage = 0, sol = 0 }
	for _, o in ordres do r[o.genre] += 1 end
	note(("[L681] termine en DRY_RUN : %d points a tourner, %d points d'etage a poser, %d points du sol a retirer ; %d [OK], %d [ECHEC] (relancer avec DRY_RUN = false pour ecrire)"):format(r.rot, r.etage, r.sol, nOk, nEchec))
	return fin()
end

-- =========================================================== ECRITURE
waypoint("L681 avant")
local d = dossierSauvegarde(true)
local deja = {}
for _, c in d:GetChildren() do deja[c.Name] = true end
local k = 0
for _, o in ordres do
	k += 1
	if o.genre == "rot" then
		local nom = ("Rot_%s_%s"):format(o.conteneur, tostring(o.slot))
		if not deja[nom] then
			local f = Instance.new("Folder"); f.Name = nom
			f:SetAttribute("Kind", "Rot"); f:SetAttribute("Container", o.conteneur); f:SetAttribute("ForSlot", o.slot); f:SetAttribute("CF", o.cf)
			f.Parent = d
		end
		o.att.CFrame = o.att.CFrame * CFrame.Angles(0, math.pi, 0)
	elseif o.genre == "sol" then
		local nom = ("Sol_%s"):format(o.plot.nom)
		if not deja[nom] then
			local f = Instance.new("Folder"); f.Name = nom
			f:SetAttribute("Kind", "Sol"); f:SetAttribute("ParentPath", o.att.Parent:GetFullName())
			local copie = o.att:Clone()
			copie.Name = "StageUpgradePoint_2"
			copie.Parent = f
			f.Parent = d
		end
		o.att:Destroy()
	elseif o.genre == "etage" then
		local a = o.existant
		if not a then
			a = Instance.new("Attachment")
			a.Name = "StageUpgradePoint_2"
			a.Parent = o.sol
		end
		a.CFrame = o.cf
		a:SetAttribute(MARQUE, true)
	end
end

-- =========================================================== CONTROLES
for _, e in etages do
	local sol, mat = reperes(e)
	if not sol or not mat then continue end
	local bons, total = 0, 0
	for _, a in sol:GetChildren() do
		if a:IsA("Attachment") and a.Name == "DisplayUpgradePoint" then
			total += 1
			local v = plat(a.WorldCFrame.LookVector)
			if v.Magnitude > 1e-3 and v.Unit:Dot(plat(mat.Position - a.WorldCFrame.Position).Unit) > 0.3 then bons += 1 end
		end
	end
	check(total == 8 and bons == 8, ("%s : %d DisplayUpgradePoint sur %d regardent vers l'echelle"):format(e.plot.nom, bons, total))
	local pts2 = {}
	for _, x in e.etage:GetDescendants() do
		if x:IsA("Attachment") and x.Name == "StageUpgradePoint_2" then pts2[#pts2 + 1] = x end
	end
	if check(#pts2 == 1, ("%s : un seul StageUpgradePoint_2 dans Floor_2 (%d)"):format(e.plot.nom, #pts2)) then
		local a = pts2[1]
		local w = a.WorldCFrame
		local plancher = sol.Position.Y + sol.Size.Y / 2
		check(math.abs(w.Position.Y - plancher) < 0.05, ("%s : le point est sur le plancher (y %.2f, plancher %.2f)"):format(e.plot.nom, w.Position.Y, plancher))
		local v = plat(w.LookVector)
		check(v.Unit:Dot(plat(mat.Position - w.Position).Unit) > 0.99, ("%s : le point regarde l'echelle"):format(e.plot.nom))
		local local_ = sol.CFrame:PointToObjectSpace(w.Position)
		check(math.abs(local_.X) <= sol.Size.X / 2 and math.abs(local_.Z) <= sol.Size.Z / 2, ("%s : le point est sur Floor2_A"):format(e.plot.nom))
	end
end
local reste = 0
for _, p in plots do
	for _, a in p.modele:GetDescendants() do
		if a:IsA("Attachment") and a.Name == "StageUpgradePoint_2" and horsEtage(a, p.modele) then reste += 1 end
	end
	local pf = p.modele:FindFirstChild("PlotFloor")
	check(pf ~= nil and pf:FindFirstChild("StageUpgradePoint") ~= nil, p.nom .. " : StageUpgradePoint (niveau 1) toujours dans PlotFloor")
end
if SUPPRIMER_AU_SOL then
	check(reste == 0, ("plus aucun StageUpgradePoint_2 au sol dans les %d boutiques (%d restants)"):format(#plots, reste))
end
local touches = 0
for a, cf in avant do
	if a.Parent == nil or a.CFrame ~= cf then touches += 1 end
end
check(touches == 0, ("les %d DisplayUpgradePoint du rez-de-chaussee sont inchanges (%d changes)"):format(nAvant, touches))
for _, p in plots do
	for _, x in p.modele:GetDescendants() do
		if x:IsA("LuaSourceContainer") then check(false, p.nom .. " : script trouve " .. x:GetFullName()) end
	end
end
waypoint("L681 apres")
note(("[L681] termine : %d [OK], %d [ECHEC]"):format(nOk, nEchec))
return fin()

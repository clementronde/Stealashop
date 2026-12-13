--!nocheck
-- MAP-036 (13/12), etape 7b du lot : RETIRER CE QUI RESSEMBLE A UNE ENTREE AUTRE QUE LA VITRE sur TOUS les magasins PNJ (zones 1 a 6) et les magasins d'appoint.
-- Demande de Clement (13/12) : « arrete de mettre des portes sur les boutiques, sur les bateaux : les gens pensent qu'ils peuvent passer par la porte. Tu retires tous ces elements superflus
-- qui peuvent rendre confus l'utilisateur sur l'entree dans la boutique. » Generalise map036_porte_navire.luau (les navires restent faits par lui : ici on les verifie seulement).
-- Contrat : la Part « Door » RESTE (GuardService s'en sert comme point devant la porte ; Contract/Models.luau l'exige) : Transparency 1, CanCollide inchange, ni renommee ni deplacee.
-- Seul ce qui se voit part. Par magasin le script :
--   1. RANGE (jamais Destroy) dans ServerStorage/MapBackups/<DATE>_map036_portes/<magasin>/ les elements visuels d'entree reconnus par leur NOM (liste STRONG plus bas : encadrements, poignees,
--      vitre de porte, neon OPEN, paillasson, auvent de porte, perron, empreintes qui mènent a la porte...) et les enseignes dont le TEXTE dit entree/open/push/pull a moins de 12 studs de la porte ;
--   2. met Door.Transparency a 1 (attribut Map036D_Transp), coupe ses SurfaceGui / Decal / Texture (attribut) ; CanCollide, Size, Position, nom, parent : identiques (controle apres) ;
--   3. BOUCHE le trou, SEULEMENT s'il y en a un : 48 rayons de la rue vers l'emplacement de la porte (les pieces rangees, Door, Window, Shutter, Bounds et les pieces invisibles sont ignorees) ;
--      si des rayons traversent, pose « Bouchon_Porte » = CLONE de la piece de mur voisine (meme couleur, meme matiere, meme MaterialVariant, memes Texture / SurfaceAppearance, memes StudsPerTile),
--      redimensionne a la porte ; la face avant est reculee de 0,02 derriere les voisines (aucun z-fighting) : la recette du navire (matiere de la coque), jamais un aplat d'une couleur a part.
--      Sur un magasin dont le mur est deja plein (zones 1, 3, 4 d'apres les scripts de construction), rien n'est pose ;
--   4. LISTE sans toucher (SUSPECTS) ce qui est visible pres de la porte mais que le nom ne designe pas, et les fausses fenetres au niveau du sol : a juger par le Chef / Clement.
-- Navires (zone 2) : traites par map036_porte_navire.luau (Bouchon_Porte pose, Porte_Pirate rangee). Ici : « fait » si Bouchon_Porte existe, sinon « lancer map036_porte_navire d'abord ».
-- Ne touche : ni Window, WindowFractured, Shutter, Bounds, SignPart, ShelfSlot, GuardSpawn, InfoPoint, ReqSignPoint, Floor, ni une piece taguee, ni un Attachment du contrat, ni Lighting, ni src/, ni scripts.
-- A lancer APRES map036_retrecir.luau et map036_progression.luau (il lit les tailles reelles), juste apres map036_porte_navire.luau. Garde : DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement.
-- DRY_RUN = true par defaut. MODE = "RESTAURER" remet tout depuis la sauvegarde et detruit les Bouchon_Porte posés ici.
local DRY_RUN = true
local MODE = "RETIRER" -- ou "RESTAURER"
local SUSPECTS_AUSSI = false -- true : range aussi les SUSPECTS (a ne mettre qu'apres avoir lu la liste du DRY_RUN)
local DATE = "2026-12-13"
local ETAPE = "map036_portes"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local DIST_TEXTE = 12 -- studs : un texte « OPEN » plus loin que ca de la porte n'est pas touche (listé)

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local TAGS = game:GetService("CollectionService")
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[PORTES] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[PORTES] ARRET : Play en cours, Edit seulement."); return fin() end
local WRITE = not DRY_RUN
local NOM_SAUV = DATE .. "_" .. ETAPE
local MB = SS:FindFirstChild("MapBackups")
local map = workspace:FindFirstChild("Map")
if not map then note("[PORTES] ARRET : Workspace/Map absent."); return fin() end
note(("[PORTES] %s : %s"):format(MODE, WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)"))

-- ------------------------------------------------------------------ restaurer
if MODE == "RESTAURER" then
	local bk = MB and MB:FindFirstChild(NOM_SAUV)
	if not bk then note("ARRET : sauvegarde absente."); return fin() end
	local rec = WRITE and CS:TryBeginRecording("MAP036_portes_restaurer")
	local nb, nr, nd = 0, 0, 0
	for _, d in map:GetDescendants() do
		if d.Name == "Bouchon_Porte" and d:GetAttribute("Map036D_Bouchon") then nb += 1; if WRITE then d:Destroy() end end
	end
	for _, sub in bk:GetChildren() do
		for _, it in sub:GetChildren() do
			local idx = it:GetAttribute("Map036D_Idx")
			if idx then
				local v = sub:FindFirstChild("P_" .. idx)
				if v and v.Value then nr += 1; if WRITE then it:SetAttribute("Map036D_Idx", nil); it.Parent = v.Value end
				else note("   ! " .. it.Name .. " : parent d'origine introuvable, laisse dans la sauvegarde") end
			end
		end
	end
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("Map036D_Transp") ~= nil then
			nd += 1
			if WRITE then
				d.Transparency = d:GetAttribute("Map036D_Transp"); d:SetAttribute("Map036D_Transp", nil)
				for _, c in d:GetChildren() do
					if c:GetAttribute("Map036D_En") ~= nil then
						if c:IsA("SurfaceGui") then c.Enabled = c:GetAttribute("Map036D_En") else c.Transparency = c:GetAttribute("Map036D_En") end
						c:SetAttribute("Map036D_En", nil)
					end
				end
			end
		end
	end
	note(("restaure : %d elements remis, %d bouchons retires, %d Door redevenues visibles"):format(nr, nb, nd))
	if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	return fin()
end

-- ------------------------------------------------------------------ outils
local CONTRAT = { Window = true, WindowFractured = true, Shutter = true, Door = true, Bounds = true, SignPart = true, Floor = true, GuardSpawn = true, GuardPatrol = true,
	InfoPoint = true, ReqSignPoint = true, HealthBarPoint = true, Collision_Coque = true }
local STRONG = { "^Porte_C[GDH]$", "^Porte_Cadre", "^Porte_Poignee$", "^Porte_Vitre$", "^Porte_Pirate$", "^Door_Cadre", "^Sparte_Porte", "^Open_Neon$", "^Open_Cadre$", "^EntranceMat$",
	"^Paillasson", "^Tapis_Entree", "^Tapis_Porte", "^Auvent_Porte", "^Poignee_Porte", "^Perron", "^Marche_Entree", "^Escalier_Entree", "^Seuil", "^Enseigne_Entree", "^Chemin_Porte",
	"^Allee_Porte", "^Neige_Trace_[NS]P%d+$" }
local MARCHES = { "[Ss]tep", "[Ss]tair", "^Marche", "[Dd]egre", "[Ee]scalier", "[Tt]hreshold" }
local MURS = { "^Mur_Jambe", "^Mur_Linteau", "^FrontWall", "^Facade_[GD]", "^Mur_Devant", "^Facade_Haut", "^Facade_Allege", "^Mur_Haut", "^Mur_Appui", "^Plinth", "^Plinthe", "^Corniche", "^Lintel", "^UpperFacade", "^Socle" }
local FENETRES = { "^Fenetre", "^Hublot", "^Vitre", "^Faux" }
local TEXTES = { "entrance", "entree", "entrée", "open", "enter", "push", "pull", "welcome", "door", "porte", "exit", "sortie" }
local function matche(n, liste) for _, p in liste do if n:find(p) then return true end end return false end
local function ab(i) -- boite alignee sur les axes (min, max)
	local cf, s
	if i:IsA("BasePart") then cf, s = i.CFrame, i.Size else cf, s = i:GetBoundingBox() end
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local h = Vector3.new(
		(math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2,
		(math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2,
		(math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2)
	return cf.Position - h, cf.Position + h
end
local function porteContrat(i) -- vrai si i ou un descendant porte un tag, un Attachment du contrat ou un ProximityPrompt : jamais range
	local function un(x)
		if #TAGS:GetTags(x) > 0 then return true end
		if x:IsA("ProximityPrompt") then return true end
		if x:IsA("Attachment") and (CONTRAT[x.Name] or x.Name:find("^ShelfSlot")) then return true end
		return false
	end
	if un(i) then return true end
	for _, d in i:GetDescendants() do if un(d) then return true end end
	return false
end
local function sous(i, nom) local p = i.Parent; while p and p ~= map do if p.Name == nom then return true end p = p.Parent end return false end

-- ------------------------------------------------------------------ 1. les magasins (tag NPCStore, plus les magasins d'appoint : Door + Bounds + Window sans tag)
local stores, vus = {}, {}
for _, m in TAGS:GetTagged("NPCStore") do
	if m:IsDescendantOf(map) and not vus[m] then vus[m] = true; stores[#stores + 1] = { m = m, appoint = false } end
end
for _, m in map:GetDescendants() do
	if m:IsA("Model") and not vus[m] and m:FindFirstChild("Door") and m:FindFirstChild("Bounds") and m:FindFirstChild("Window") then
		vus[m] = true; stores[#stores + 1] = { m = m, appoint = true }
	end
end
table.sort(stores, function(a, b)
	local za, zb = a.m:GetAttribute("Zone") or 99, b.m:GetAttribute("Zone") or 99
	if za ~= zb then return za < zb end
	return a.m.Name < b.m.Name
end)
local storeSet = {}
for _, s in stores do storeSet[s.m] = s end
note(("magasins : %d (dont %d d'appoint sans tag NPCStore)"):format(#stores, (function() local n = 0 for _, s in stores do if s.appoint then n += 1 end end return n end)()))

for _, s in stores do
	local m = s.m
	s.zone = m:GetAttribute("Zone") or tonumber(m.Name:match("Z(%d)")) or tonumber((m:GetFullName()):match("Zone_(%d)")) or 0
	s.door = m:FindFirstChild("Door")
	s.bounds = m:FindFirstChild("Bounds")
	s.ship = m.Name:find("Navire") ~= nil
	s.items, s.texte, s.suspects, s.fausses, s.tagges = {}, {}, {}, {}, {}
	if s.door and s.door:IsA("BasePart") then
		local lo, hi = ab(s.door)
		s.dlo, s.dhi = lo, hi
		local ref = s.bounds and s.bounds.Position.Z or 0
		s.sg = (s.door.Position.Z - ref) >= 0 and 1 or -1
		s.plane = s.sg > 0 and hi.Z or lo.Z -- face avant de la Door (cote rue)
		s.aligned = math.abs(s.door.CFrame.LookVector.Z) > 0.99 or math.abs(s.door.CFrame.RightVector.Z) > 0.99
	end
end

-- ------------------------------------------------------------------ 2. un seul passage sur la Map : ce que le NOM designe
local function ajouter(s, it, motif)
	if it:IsDescendantOf(s.door) then return end
	for _, e in s.items do if e.it == it or it:IsDescendantOf(e.it) then return end end
	if porteContrat(it) then s.tagges[#s.tagges + 1] = it.Name; return end
	local lo, hi = ab(it)
	s.items[#s.items + 1] = { it = it, motif = motif, c = (lo + hi) / 2 }
end
local function proprietaire(d) local p = d.Parent; while p and p ~= map do if storeSet[p] then return storeSet[p] end p = p.Parent end return nil end
for _, d in map:GetDescendants() do
	if (d:IsA("BasePart") or d:IsA("Model")) and matche(d.Name, STRONG) and not CONTRAT[d.Name] then
		if not (sous(d, "Window") or sous(d, "WindowFractured") or sous(d, "Shutter") or sous(d, "Door") or sous(d, "Bounds")) then
			local s = proprietaire(d)
			if not s then -- hors du magasin (empreintes, paillasson de rue) : le magasin le plus proche, meme cote de la rue, dans l'axe de la porte
				local lo, hi = ab(d)
				local c = (lo + hi) / 2
				local best, bd = nil, 8
				for _, t in stores do
					if t.door and t.sg and math.sign(c.Z) == t.sg then
						local lat = math.abs(c.X - t.door.Position.X)
						if lat <= bd and math.abs(c.Z) < math.abs(t.plane) + 2 and math.abs(c.Z) > math.abs(t.plane) - 70 then best, bd = t, lat end
					end
				end
				s = best
			end
			if s and s.door and not s.ship then ajouter(s, d, "nom") end
			if s and s.ship then s.navireItems = (s.navireItems or 0) + 1 end
		end
	end
end

-- ------------------------------------------------------------------ 3. par magasin : texte d'entree, suspects, fausses fenetres, marches
for _, s in stores do
	if s.door and s.dlo then
		local dc = (s.dlo + s.dhi) / 2
		for _, d in s.m:GetDescendants() do
			if d:IsA("TextLabel") and d.Parent:IsA("SurfaceGui") and d.Parent.Parent:IsA("BasePart") then
				local part, txt = d.Parent.Parent, d.Text:lower()
				if part.Name ~= "SignPart" and not porteContrat(part) and not sous(part, "Interior") and matche(txt, TEXTES) then
					local lo, hi = ab(part)
					local lat = math.abs((lo.X + hi.X) / 2 - dc.X)
					if lat <= DIST_TEXTE and not matche(part.Name, STRONG) and not (part.Name:find("^Pub_") or part.Name:find("^Sign") or part.Name:find("^Enseigne")) then
						s.texte[#s.texte + 1] = { it = part, txt = d.Text, proche = true }
					else
						s.texte[#s.texte + 1] = { it = part, txt = d.Text, proche = false }
					end
				end
			elseif d:IsA("BasePart") and not CONTRAT[d.Name] and d.Transparency < 0.9 and not sous(d, "Door") and not sous(d, "Window") and not sous(d, "WindowFractured") and not sous(d, "Shutter")
				and not sous(d, "Interior") and not sous(d, "Interieur") and not sous(d, "Salle") then
				local lo, hi = ab(d)
				local dejaListe = false
				for _, e in s.items do if e.it == d or d:IsDescendantOf(e.it) then dejaListe = true; break end end
				if not dejaListe then
					local proche = lo.X < s.dhi.X + 2.5 and hi.X > s.dlo.X - 2.5 and lo.Y < s.dhi.Y + 3 and hi.Y > s.dlo.Y - 0.5
						and (s.sg > 0 and (lo.Z < s.plane + 6 and hi.Z > s.plane - 1) or (hi.Z > s.plane - 6 and lo.Z < s.plane + 1))
					if proche and not matche(d.Name, MURS) and not (d.Name:find("^Cadre") or d.Name:find("^Sign")) then
						if matche(d.Name, MARCHES) then s.items[#s.items + 1] = { it = d, motif = "marche", c = (lo + hi) / 2 }
						else s.suspects[#s.suspects + 1] = d end
					end
					if matche(d.Name, FENETRES) and lo.Y < s.dlo.Y + 5 and math.abs((s.sg > 0 and hi.Z or lo.Z) - s.plane) < 3 then s.fausses[#s.fausses + 1] = d end
				end
			end
		end
		for _, e in s.texte do if e.proche then s.items[#s.items + 1] = { it = e.it, motif = "texte « " .. e.txt .. " »", c = Vector3.zero } end end
		if SUSPECTS_AUSSI then for _, p in s.suspects do s.items[#s.items + 1] = { it = p, motif = "suspect", c = Vector3.zero } end end
	end
end

-- ------------------------------------------------------------------ 4. rayons de la rue vers l'emplacement de la porte (48 : 6 x 8)
local function trous(s, excl)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.RespectCanCollide = false
	local ex = { s.door }
	for _, n in { "Window", "WindowFractured", "Shutter", "Bounds" } do local o = s.m:FindFirstChild(n); if o then ex[#ex + 1] = o end end
	for _, e in excl do ex[#ex + 1] = e end
	rp.FilterDescendantsInstances = ex
	local lo, hi = s.dlo, s.dhi
	local n, tot = 0, 0
	for i = 0, 5 do
		for j = 0, 7 do
			local x = lo.X + 0.3 + (hi.X - lo.X - 0.6) * i / 5
			local y = lo.Y + 0.3 + (hi.Y - lo.Y - 0.6) * j / 7
			local from = Vector3.new(x, y, s.plane + s.sg * 3)
			local dir = Vector3.new(0, 0, -s.sg * 43)
			local hit
			for _ = 1, 10 do
				local r = workspace:Raycast(from, dir, rp)
				if r and r.Instance.Transparency >= 0.9 then local e2 = rp.FilterDescendantsInstances; e2[#e2 + 1] = r.Instance; rp.FilterDescendantsInstances = e2 else hit = r; break end
			end
			tot += 1
			if not hit or hit.Distance > 3 + 1.6 then n += 1 end
		end
	end
	return n, tot
end
-- modele de mur voisin (meme matiere que la facade) pour le bouchon
local function modeleMur(s)
	local best, bs
	for _, d in s.m:GetDescendants() do
		if d:IsA("Part") and not CONTRAT[d.Name] and d.Transparency < 0.1 and matche(d.Name, MURS) and d.Material ~= Enum.Material.Neon and d.Material ~= Enum.Material.Glass
			and not d.Name:find("^Plinth") and not d.Name:find("^Plinthe") and not d.Name:find("^Corniche") and not d.Name:find("^Socle") then
			local lo, hi = ab(d)
			local zlo, zhi = s.dlo.Z - 1.6, s.dhi.Z + 1.6
			local yov = math.min(hi.Y, s.dhi.Y) - math.max(lo.Y, s.dlo.Y)
			if hi.Z > zlo and lo.Z < zhi and yov > 0.5 and math.abs(d.CFrame.RightVector.X) > 0.99 then
				local gap = math.max(lo.X - s.dhi.X, s.dlo.X - hi.X, 0)
				local sc = gap * 10 - yov
				if not bs or sc < bs then best, bs = d, sc end
			end
		end
	end
	return best
end

-- ------------------------------------------------------------------ 5. rapport et ecriture
local rec, bk
if WRITE then
	if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SS end
	if MB:FindFirstChild(NOM_SAUV) then note("ARRET : MapBackups/" .. NOM_SAUV .. " existe deja (RESTAURER d'abord)."); return fin() end
	bk = Instance.new("Folder"); bk.Name = NOM_SAUV; bk.Parent = MB
	rec = CS:TryBeginRecording("MAP036_portes")
end
local resume, nOK, nBang = {}, 0, 0
for _, s in stores do
	local z = s.zone
	resume[z] = resume[z] or { stores = 0, items = 0, doors = 0, bouchons = 0, suspects = 0, fausses = 0, texte = 0 }
	local R = resume[z]
	R.stores += 1
	local tete = ("%s (zone %d%s)"):format(s.m.Name, z, s.appoint and ", appoint" or "")
	if s.ship then
		local b = s.m:FindFirstChild("Bouchon_Porte")
		local pp = s.m:FindFirstChild("Porte_Pirate")
		note(("%s : navire. Bouchon_Porte %s ; Porte_Pirate %s ; Door %s -> %s"):format(tete, b and "pose (fait par map036_porte_navire)" or "ABSENT", pp and "encore presente" or "rangee",
			s.door and (s.door.Transparency >= 0.9 and "invisible" or "VISIBLE") or "ABSENTE", (b and pp == nil and s.door and s.door.Transparency >= 0.9) and "OK" or "! lancer map036_porte_navire.luau d'abord (etape 7)"))
		if not (b and not pp) then nBang += 1 else nOK += 1 end
	elseif not (s.door and s.door:IsA("BasePart") and s.dlo) then
		note(("! %s : Door absente ou pas une Part : rien fait"):format(tete)); nBang += 1
	else
		local d = s.door
		local etatAvant = { pos = d.Position, size = d.Size, coll = d.CanCollide, nom = d.Name, parent = d.Parent }
		local visible = d.Transparency < 0.9
		local liste = {}
		for _, e in s.items do liste[#liste + 1] = e.it end
		local excl = {}
		for _, e in s.items do excl[#excl + 1] = e.it end
		local nT, tot = trous(s, excl)
		R.items += #s.items; R.doors += visible and 1 or 0; R.suspects += #s.suspects; R.fausses += #s.fausses; R.texte += #s.texte
		note(("%s : Door %s x %s x %s a (%s ; %s ; %s), face rue z %s, %s -> %s, CanCollide %s (inchange)"):format(tete, f1(d.Size.X), f1(d.Size.Y), f1(d.Size.Z), f1(d.Position.X), f1(d.Position.Y), f1(d.Position.Z),
			f1(s.plane), visible and "VISIBLE" or "deja invisible", "invisible", tostring(d.CanCollide)))
		if not s.aligned then note("   ! Door pas alignee sur les axes : bouchon impossible, a la main") end
		local noms = {}
		for _, e in s.items do noms[#noms + 1] = ("%s [%s]"):format(e.it.Name, e.motif) end
		note(("   a ranger (%d) : %s"):format(#s.items, #noms > 0 and table.concat(noms, ", ") or "rien"))
		for _, e in s.texte do note(("   texte d'entree « %s » sur %s : %s"):format(e.txt, e.it.Name, e.proche and "proche de la porte, range" or "loin de la porte, NON touche")) end
		if #s.tagges > 0 then note("   ! gardes (tag, Attachment du contrat ou ProximityPrompt dedans) : " .. table.concat(s.tagges, ", ")); nBang += 1 end
		if #s.suspects > 0 then
			local n2 = {}
			for _, p in s.suspects do n2[#n2 + 1] = p.Name end
			note(("   SUSPECTS visibles pres de la porte, %s : %s"):format(SUSPECTS_AUSSI and "ranges" or "NON touches", table.concat(n2, ", ")))
		end
		if #s.fausses > 0 then
			local n3 = {}
			for _, p in s.fausses do n3[#n3 + 1] = p.Name end
			note("   fausses fenetres basses (a juger, non touchees) : " .. table.concat(n3, ", "))
		end
		note(("   rayons rue -> porte (pieces rangees et Door ignorees) : %d / %d traversent %s"):format(nT, tot, nT == 0 and "(mur deja plein : pas de bouchon)" or "(trou : bouchon)"))
		local mod
		if nT > 0 then
			mod = modeleMur(s)
			if mod and s.aligned then
				local lo, hi = ab(mod)
				note(("   bouchon : clone de %s (%s, %s, variante « %s »), taille prevue %s x %s x %s, face avant reculee de 0,02"):format(mod.Name, mod.Material.Name, "#" .. mod.Color:ToHex(), mod.MaterialVariant,
					f1(s.dhi.X - s.dlo.X), f1(s.dhi.Y - s.dlo.Y), f1(hi.Z - lo.Z - 0.02)))
			else
				note("   ! AUCUNE piece de mur voisine (ou Door non alignee) : bouchon a faire a la main, rien pose"); nBang += 1
			end
		end
		if WRITE then
			local sub = Instance.new("Folder"); sub.Name = s.m.Name; sub.Parent = bk
			for i, e in s.items do
				local v = Instance.new("ObjectValue"); v.Name = "P_" .. i; v.Value = e.it.Parent; v.Parent = sub
				e.it:SetAttribute("Map036D_Idx", i)
				e.it.Parent = sub
			end
			if visible then d:SetAttribute("Map036D_Transp", d.Transparency); d.Transparency = 1 end
			for _, c in d:GetChildren() do
				if c:IsA("SurfaceGui") and c.Enabled then c:SetAttribute("Map036D_En", true); c.Enabled = false
				elseif (c:IsA("Decal") or c:IsA("Texture")) and c.Transparency < 1 then c:SetAttribute("Map036D_En", c.Transparency); c.Transparency = 1 end
			end
			if nT > 0 and mod and s.aligned then
				local lo, hi = ab(mod)
				local b = mod:Clone()
				for _, tg in TAGS:GetTags(b) do TAGS:RemoveTag(b, tg) end
				for _, ch in b:GetDescendants() do for _, tg in TAGS:GetTags(ch) do TAGS:RemoveTag(ch, tg) end end
				b.Name = "Bouchon_Porte"
				b:SetAttribute("Map036D_Bouchon", true)
				local ez = hi.Z - lo.Z - 0.02
				b.Size = Vector3.new(s.dhi.X - s.dlo.X, s.dhi.Y - s.dlo.Y, ez)
				local cz = (lo.Z + hi.Z) / 2 - s.sg * 0.01
				b.CFrame = CFrame.new((s.dlo.X + s.dhi.X) / 2, (s.dlo.Y + s.dhi.Y) / 2, cz) * (mod.CFrame - mod.CFrame.Position)
				b.CanCollide = false; b.CanTouch = false; b.CastShadow = mod.CastShadow
				b.Parent = mod.Parent
				R.bouchons += 1
			end
			local ok = d.Parent == etatAvant.parent and d.Name == etatAvant.nom and d.CanCollide == etatAvant.coll and (d.Position - etatAvant.pos).Magnitude < 0.001 and (d.Size - etatAvant.size).Magnitude < 0.001
			local nA, tA = trous(s, {})
			note(("   ECRIT : %d ranges, Door invisible%s ; Door inchangee (nom, parent, CanCollide, position, taille) : %s ; rayons apres : %d / %d traversent"):format(#s.items, (nT > 0 and mod) and ", bouchon pose" or "", ok and "oui" or "NON !", nA, tA))
			if not ok or nA > 0 then nBang += 1 else nOK += 1 end
			for _, n in { "Window", "WindowFractured", "Shutter", "Bounds", "SignPart" } do if not s.m:FindFirstChild(n) then note("   ! contrat : " .. n .. " absent"); nBang += 1 end end
		else
			if nT == 0 or mod then nOK += 1 end
		end
	end
end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end

note("---- resume par zone ----")
for z = 0, 9 do
	local R = resume[z]
	if R then note(("zone %d : %d magasins, %d elements visuels a ranger, %d Door a rendre invisibles, %d bouchons, %d textes d'entree, %d suspects, %d fausses fenetres basses"):format(z, R.stores, R.items, R.doors, R.bouchons, R.texte, R.suspects, R.fausses)) end
end
note(("bilan : %d magasins OK, %d points a revoir (lignes « ! »)."):format(nOK, nBang))
note(WRITE and "[PORTES] FAIT. Sauvegarde : ServerStorage/MapBackups/" .. NOM_SAUV .. ". Prendre les captures de face (zone 3, zone 5), relancer map036_99_controle.luau et le ContractChecker, puis save_place et le journal."
	or "[PORTES] DRY_RUN termine, rien n'est ecrit.")
return fin()

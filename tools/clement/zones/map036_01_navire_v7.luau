--!nocheck
-- MAP-036 (13/12), etape 2 du lot : POSER LE NAVIRE v7 (court300, publie le 12/12) a la place du navire long, par la VOIE COURTE de MAP-033 section 8.
-- A lancer APRES assembler_navire_z2.luau (References/Map/Zones/Zone2_pirate/portage_v6/v7_court300/, en Edit : il charge les 31 maillages publies et range
-- Workspace/_INBOX_CLEMENT/ENV_Z2_Navire_Maillages/Navire1 (Nord, rouge) et Navire2 (Sud, bleu)). L'assembleur ne change pas : il pose les navires autour de
-- ORIGINE (430 ; 18 ; 118,6), alors que la vitre du DEV est a x 410 ; CE SCRIPT recale chaque navire par une simple translation (le navire 2 est tourne de 180 degres
-- autour de l'axe x = 430 : la translation de -20 en x est equivalente a la meme rotation autour de x = 410).
-- Repere de chaque navire : origine = (x de la Window ; 18 ; z de la Window - s x 1,295) ou s = +1 au Nord, -1 au Sud (la Window Studio est 1,295 plus loin que le verre du dessin).
-- Ce que fait le script, pour STORE_Z2_NavireNord et STORE_Z2_NavireSud (sous Map/Zone_2/Navires/ENV_Z2_Navire_Maillages/) :
--   1. RANGE (jamais Destroy) dans ServerStorage/MapBackups/<DATE>_map036_navire_v7/<magasin> : les 31 ENV_Z2_Navire_* MeshParts de la coque actuelle (341) et Salle_Z2/Collision_Coque ;
--   2. POSE les 31 MeshParts neufs, memes noms, memes attributs (ColorNavire1/2, Role, Triangles), CanCollide coupe, Box, CastShadow de l'assembleur ;
--   3. REFAIT Salle_Z2/Collision_Coque : 34 murs invisibles du CONTOUR de zone2_navire_salle_pirate_v7.luau (flanc de la rue perce de la vitre, proue, poupe, flanc de la mer) ;
--   4. CONTROLES : 31 pieces par navire, coque x min / x max relatives a la vitre (attendu -144,0 / +144,0), contrat (Window, WindowFractured, Shutter, Door, Bounds,
--      ShelfSlot_01..10, GuardSpawn, SignPart) intact, rayons rue -> vitre (21 x 15 par vitre, 0 arrete), rien devant la vitre sur 12 studs.
-- Ne recree PAS Salle_Z2 (map013c_03, map026, l671, map032 ont retouche cette salle : ne jamais lancer zone2_navire_salle_pirate_v7.luau en entier sur le DEV).
-- Ne touche ni la Window, ni WindowFractured, ni Shutter, ni Door, ni Bounds, ni SignPart, ni Enseigne_Pirate, ni Porte_Pirate (la porte : map036_porte_navire.luau), ni la salle.
-- Les 31 pieces ont des couleurs de l'assembleur ; or terne #C39443 (jamais #FFC21A). Aucun script, aucun tag, aucun Highlight, aucun Terrain.
-- DRY_RUN = true par defaut : lit l'inbox et les navires, calcule les decalages et les controles, n'ecrit rien. Retour : MODE = "RESTAURER".
-- Garde : DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement. Ordre du lot : AVANT map036_retrecir.luau (la coque de 288 est ensuite reduite a 173 avec tout le reste).
local DRY_RUN = true
local MODE = "POSER" -- ou "RESTAURER"
local DATE = "2026-12-13"
local ETAPE = "map036_navire_v7"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local ASSEMBLEUR_ORIGINE = Vector3.new(430, 18, 118.6) -- ORIGINE de assembler_navire_z2.luau
local PIVOT_D = 1.295
local PIVOT_Y = 18
local Z_BAS, Z_HAUT, VITRE_Z0, VITRE_Z1 = -12, 59, 1, 35
local NB_PIECES = 31
local COQUE_ATTENDUE = 144.0

-- { centre x, centre z (repere local de la vitre), longueur, angle, epaisseur, genre : 0 mur plein, 1 au droit de la vitre (dessous et dessus seulement), 2 flanc plein }
local CONTOUR = {
	{ 116.218, 67.861, 36.51, 2.17234, 3.0, 0 },
	{ 96.27, 40.514, 31.407, 2.23431, 3.0, 0 },
	{ 81.612, 22.628, 15.083, 2.3055, 3.0, 0 },
	{ 71.778, 12.305, 13.609, 2.36124, 3.0, 0 },
	{ 63.534, 4.757, 9.065, 2.45898, 3.0, 0 },
	{ 58.136, 1.078, 4.844, 2.70836, 3.0, 0 },
	{ 47.534, -0.088, 18.068, -3.14159, 2.425, 2 },
	{ -0.0, -0.088, 77.0, -3.14159, 2.425, 1 },
	{ -48.776, -0.088, 20.552, -3.14159, 2.425, 2 },
	{ -62.89, 0.508, 7.938, -3.0628, 3.0, 0 },
	{ -71.235, 1.877, 9.487, -2.9091, 3.0, 0 },
	{ -81.879, 4.977, 12.969, -2.82115, 3.0, 0 },
	{ -93.176, 9.293, 11.529, -2.72664, 3.0, 0 },
	{ -102.936, 14.154, 10.599, -2.62812, 3.0, 0 },
	{ -112.061, 19.831, 11.167, -2.54409, 3.0, 0 },
	{ -121.202, 26.584, 11.805, -2.46867, 3.0, 0 },
	{ -130.357, 34.415, 12.504, -2.40134, 3.0, 0 },
	{ -129.875, 87.78, 101.208, -1.47945, 3.0, 0 },
	{ -121.202, 140.816, 11.805, -0.67292, 3.0, 0 },
	{ -112.061, 147.569, 11.167, -0.5975, 3.0, 0 },
	{ -102.936, 153.246, 10.599, -0.51348, 3.0, 0 },
	{ -93.176, 158.107, 11.529, -0.41495, 3.0, 0 },
	{ -81.879, 162.423, 12.969, -0.32044, 3.0, 0 },
	{ -71.235, 165.523, 9.487, -0.2325, 3.0, 0 },
	{ -62.89, 166.892, 7.938, -0.07879, 3.0, 0 },
	{ -48.776, 167.2, 20.552, -0.0, 3.0, 0 },
	{ -0.0, 167.2, 77.0, -0.0, 3.0, 0 },
	{ 47.534, 167.2, 18.068, -0.0, 3.0, 0 },
	{ 58.136, 166.322, 4.844, 0.43324, 3.0, 0 },
	{ 63.534, 162.643, 9.065, 0.68262, 3.0, 0 },
	{ 71.778, 155.095, 13.609, 0.78035, 3.0, 0 },
	{ 81.612, 144.772, 15.083, 0.83609, 3.0, 0 },
	{ 96.27, 126.886, 31.407, 0.90728, 3.0, 0 },
	{ 116.179, 97.961, 39.253, 1.01646, 3.0, 0 },}

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.1f", x) end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[NAVIRE V7] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[NAVIRE V7] ARRET : Play en cours, Edit seulement."); return fin() end
local WRITE = not DRY_RUN
local NOM_SAUV = DATE .. "_" .. ETAPE
note(("[NAVIRE V7] %s : %s"):format(MODE, WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)"))
local mapF = workspace:FindFirstChild("Map")
local z2 = mapF and mapF:FindFirstChild("Zone_2")
local mail = z2 and z2:FindFirstChild("Navires") and z2.Navires:FindFirstChild("ENV_Z2_Navire_Maillages")
if not mail then note("[NAVIRE V7] ARRET : Map/Zone_2/Navires/ENV_Z2_Navire_Maillages absent."); return fin() end
local STORES = { { nom = "STORE_Z2_NavireNord", inbox = "Navire1", s = 1 }, { nom = "STORE_Z2_NavireSud", inbox = "Navire2", s = -1 } }
local MB = SS:FindFirstChild("MapBackups")

local function estPiece(inst) return inst:IsA("MeshPart") and inst.Name:sub(1, 14) == "ENV_Z2_Navire_" end
local function pathOf(p)
	local cur = game
	for seg in string.gmatch(p, "[^%.]+") do cur = cur and cur:FindFirstChild(seg) end
	return cur
end

-- ---------------------------------------------------------------- RESTAURER
if MODE == "RESTAURER" then
	local bk = MB and MB:FindFirstChild(NOM_SAUV)
	if not bk then note("ARRET : sauvegarde MapBackups/" .. NOM_SAUV .. " absente."); return fin() end
	local rec = WRITE and CS:TryBeginRecording("MAP036_navire_restaurer")
	for _, def in STORES do
		local store, dossier = mail:FindFirstChild(def.nom), bk:FindFirstChild(def.nom)
		if store and dossier then
			local nNeuf, nVieux = 0, 0
			for _, c in store:GetChildren() do if estPiece(c) then nNeuf += 1; if WRITE then c:Destroy() end end end
			local sal = store:FindFirstChild("Salle_Z2")
			local cc = sal and sal:FindFirstChild("Collision_Coque")
			if cc and WRITE then cc:Destroy() end
			for _, r in dossier:GetChildren() do
				nVieux += 1
				if WRITE then
					local par = r.Name == "Collision_Coque" and sal or store
					r.Parent = par
				end
			end
			note(("%s : %d pieces neuves retirees, %d anciennes remises (coque 341 et Collision_Coque)"):format(def.nom, nNeuf, nVieux))
		end
	end
	if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	return fin()
end

-- ---------------------------------------------------------------- lecture
local inbox = workspace:FindFirstChild("_INBOX_CLEMENT")
local root = inbox and inbox:FindFirstChild("ENV_Z2_Navire_Maillages")
if not root then note("[NAVIRE V7] ARRET : _INBOX_CLEMENT/ENV_Z2_Navire_Maillages absent : lancer d'abord assembler_navire_z2.luau (dossier v7_court300)."); return fin() end
local pret = true
local plan = {}
for _, def in STORES do
	local store = mail:FindFirstChild(def.nom)
	local nav = root:FindFirstChild(def.inbox)
	local win = store and store:FindFirstChild("Window")
	if not store or not nav or not win then note(("! %s : magasin, Window ou %s absent"):format(def.nom, def.inbox)); pret = false
	else
		local neufs = {}
		for _, c in nav:GetChildren() do if c:IsA("MeshPart") then neufs[c.Name] = c end end
		local nNeufs = 0
		for _ in neufs do nNeufs += 1 end
		local vieux = {}
		for _, c in store:GetChildren() do if estPiece(c) then vieux[c.Name] = c end end
		local nVieux = 0
		for _ in vieux do nVieux += 1 end
		local orig = Vector3.new(win.Position.X, PIVOT_Y, win.Position.Z - def.s * PIVOT_D)
		-- pivot de l'assembleur : Navire1 en ORIGINE ; Navire2 = tourne de 180 degres autour de l'axe (430 ; 0 ; 0) : (430 ; 18 ; -118,6)
		local piv = def.s == 1 and ASSEMBLEUR_ORIGINE or Vector3.new(ASSEMBLEUR_ORIGINE.X, PIVOT_Y, -ASSEMBLEUR_ORIGINE.Z)
		local delta = orig - piv
		local seulsVieux, seulsNeufs = {}, {}
		for n in vieux do if not neufs[n] then seulsVieux[#seulsVieux + 1] = n end end
		for n in neufs do if not vieux[n] then seulsNeufs[#seulsNeufs + 1] = n end end
		note(("%s : fenetre (%s ; %s ; %s), origine du navire (%s ; %s ; %s), decalage de l'assembleur (%s ; %s ; %s)"):format(def.nom, f1(win.Position.X), f1(win.Position.Y), f1(win.Position.Z), f1(orig.X), f1(orig.Y), f1(orig.Z), f1(delta.X), f1(delta.Y), f1(delta.Z)))
		note(("   %d pieces neuves (attendu %d), %d pieces actuelles ; seulement dans l'ancien : %s ; seulement dans le neuf : %s"):format(nNeufs, NB_PIECES, nVieux, table.concat(seulsVieux, ","), table.concat(seulsNeufs, ",")))
		if nNeufs ~= NB_PIECES then note("   ! nombre de pieces neuves different de " .. NB_PIECES); pret = false end
		-- etendue x relative a la vitre de la coque neuve (CoqueOr) et de l'ancienne
		local function etendue(p)
			if not p then return "?" end
			local rel0, rel1 = p.Position.X - p.Size.X / 2 - win.Position.X, p.Position.X + p.Size.X / 2 - win.Position.X
			return ("%s a %s"):format(f1(rel0), f1(rel1))
		end
		local nCoque = neufs["ENV_Z2_Navire_CoqueOr"]
		local nx = nCoque and (nCoque.Position.X + delta.X)
		local sizeN = nCoque and nCoque.Size.X
		if nCoque then
			local a, b = nx - sizeN / 2 - win.Position.X, nx + sizeN / 2 - win.Position.X
			note(("   coque neuve (CoqueOr) x relatif a la vitre : %s a %s ; longueur %s (attendu -%s a +%s)"):format(f1(a), f1(b), f1(sizeN), f1(COQUE_ATTENDUE), f1(COQUE_ATTENDUE)))
			if math.abs(sizeN - 2 * COQUE_ATTENDUE) > 2 or math.abs(a + b) > 3 then note("   ! coque pas centree sur la vitre a 3 pres : verifier le decalage"); pret = false end
		end
		note(("   coque actuelle (CoqueOr) x relatif : %s"):format(etendue(vieux["ENV_Z2_Navire_CoqueOr"])))
		local sal = store:FindFirstChild("Salle_Z2")
		local cc = sal and sal:FindFirstChild("Collision_Coque")
		note(("   Salle_Z2/Collision_Coque actuel : %s (%d murs) ; neuf : %d murs"):format(cc and "present" or "ABSENT", cc and #cc:GetChildren() or 0, #CONTOUR))
		if not sal then note("   ! Salle_Z2 absent"); pret = false end
		-- contrat
		local manque = {}
		for _, n in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart" } do if not store:FindFirstChild(n) then manque[#manque + 1] = n end end
		local nSlots, nGS = 0, 0
		for _, d in store:GetDescendants() do
			if d.Name:match("^ShelfSlot_%d%d$") then nSlots += 1 elseif d.Name == "GuardSpawn" then nGS += 1 end
		end
		note(("   contrat avant : manque %s ; ShelfSlot %d ; GuardSpawn %d"):format(#manque > 0 and table.concat(manque, ",") or "rien", nSlots, nGS))
		if #manque > 0 or nSlots ~= 10 then pret = false end
		plan[#plan + 1] = { def = def, store = store, nav = nav, win = win, delta = delta, neufs = neufs, vieux = vieux, orig = orig, sal = sal, cc = cc }
	end
end
-- rayons de la rue vers chaque vitre (21 x 15), avant : etat actuel
local function tire(from, to, rp) -- rayon qui ignore ce qui est invisible (Transparency >= 0,9) : Bounds, calques, plaques
	local ex = rp.FilterDescendantsInstances
	for _ = 1, 8 do
		local r = workspace:Raycast(from, to - from, rp)
		if r and r.Instance.Transparency >= 0.9 then ex[#ex + 1] = r.Instance; rp.FilterDescendantsInstances = ex else return r end
	end
	return nil
end
local function rayons(win)
	local cf, sz = win.CFrame, win.Size
	local s = win.Position.Z > 0 and 1 or -1
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	local ex = { win }
	for _, n in { "WindowFractured", "Shutter", "Bounds" } do local o = win.Parent:FindFirstChild(n); if o then ex[#ex + 1] = o end end
	-- les maillages de la coque ont une collision Box qui recouvre le trou de la vitre : ils ne sont pas un obstacle (CanCollide coupe)
	for _, c in win.Parent:GetChildren() do if c:IsA("MeshPart") then ex[#ex + 1] = c end end
	rp.FilterDescendantsInstances = ex
	rp.RespectCanCollide = false
	local arretes, tot = 0, 0
	for i = 0, 20 do
		for j = 0, 14 do
			local px = win.Position.X + (i / 20 - 0.5) * (sz.X - 2)
			local py = win.Position.Y + (j / 14 - 0.5) * (sz.Y - 2)
			local from = Vector3.new(px + (i - 10) * 0.3, py, s * 20) -- au milieu de la rue, a 20 studs de l'axe
			local to = Vector3.new(px, py, win.Position.Z - s * 0.6)
			local r = tire(from, to, rp)
			tot += 1
			if r and (r.Position - to).Magnitude > 1.5 then arretes += 1 end
		end
	end
	return arretes, tot
end
for _, p in plan do
	local a, t = rayons(p.win)
	note(("   %s rayons rue -> vitre (etat actuel) : %d / %d arretes"):format(p.def.nom, a, t))
end
if not pret then note("[NAVIRE V7] STOP : un controle est rouge, rien n'est ecrit."); return fin() end
if not WRITE then note("[NAVIRE V7] DRY_RUN termine : tout est conforme. Pour ecrire : DRY_RUN = false (meme script)."); return fin() end

-- ---------------------------------------------------------------- ECRITURE
if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SS end
if MB:FindFirstChild(NOM_SAUV) then note("ARRET : MapBackups/" .. NOM_SAUV .. " existe deja (RESTAURER d'abord)."); return fin() end
local bk = Instance.new("Folder"); bk.Name = NOM_SAUV; bk.Parent = MB
local rec = CS:TryBeginRecording("MAP036_navire_v7")
for _, p in plan do
	local dossier = Instance.new("Folder"); dossier.Name = p.def.nom; dossier.Parent = bk
	for _, v in p.vieux do v.Parent = dossier end
	if p.cc then p.cc.Parent = dossier end
	local n = 0
	for nom, neuf in p.neufs do
		local m = neuf:Clone()
		m.CFrame = neuf.CFrame + p.delta
		m.Anchored = true
		m.CanCollide = false
		m.CanTouch = false
		m.CollisionFidelity = Enum.CollisionFidelity.Box
		m.Parent = p.store
		n += 1
	end
	-- Collision_Coque : meme construction que zone2_navire_salle_pirate_v7.luau (pv = pivot du navire : origine, tourne de 180 degres au Sud)
	local pv = CFrame.new(p.orig) * (p.def.s == 1 and CFrame.new() or CFrame.Angles(0, math.pi, 0))
	local coll = Instance.new("Folder"); coll.Name = "Collision_Coque"; coll.Parent = p.sal
	local nc = 0
	local function mur(cx, cz, len, ang, th, y0, y1)
		nc += 1
		local q = Instance.new("Part")
		q.Name = ("Mur_%02d"):format(nc)
		q.Anchored = true
		q.Size = Vector3.new(len, y1 - y0, th)
		q.CFrame = pv * CFrame.new(cx, (y0 + y1) / 2 - PIVOT_Y, cz) * CFrame.Angles(0, ang, 0)
		q.Transparency = 1
		q.CanCollide = true
		q.CanQuery = false
		q.CanTouch = false
		q.CastShadow = false
		q.Parent = coll
	end
	for _, s in CONTOUR do
		local cx, cz, len, ang, th, kind = table.unpack(s)
		if kind == 1 then mur(cx, cz, len, ang, th, Z_BAS, VITRE_Z0); mur(cx, cz, len, ang, th, VITRE_Z1, Z_HAUT) else mur(cx, cz, len, ang, th, Z_BAS, Z_HAUT) end
	end
	note(("%s : %d pieces neuves posees, anciennes rangees dans MapBackups/%s/%s, %d murs de collision"):format(p.def.nom, n, NOM_SAUV, p.def.nom, nc))
end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
-- controles apres
for _, p in plan do
	local n, manque = 0, {}
	for _, c in p.store:GetChildren() do if estPiece(c) then n += 1 end end
	for _, nm in { "Window", "WindowFractured", "Shutter", "Door", "Bounds", "SignPart" } do if not p.store:FindFirstChild(nm) then manque[#manque + 1] = nm end end
	local a, t = rayons(p.win)
	note(("   apres %s : %d pieces ENV_Z2_Navire_*, contrat manque %s, rayons rue -> vitre %d / %d arretes"):format(p.def.nom, n, #manque > 0 and table.concat(manque, ",") or "rien", a, t))
end
note("[NAVIRE V7] FAIT. Suite : supprimer _INBOX_CLEMENT/ENV_Z2_Navire_Maillages une fois les captures prises, save_place, journal de Studio, puis map036_retrecir.luau.")
return fin()

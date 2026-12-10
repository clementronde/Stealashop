--!nocheck
-- MODELE du portage du REX & CO. v17b dans la zone 4 (MAP-016, 10/12, valide par Clement : « oui, valide »). NE PAS LANCER TEL QUEL :
-- tools/clement/zones/publier_rex_v17b.ps1 remplace le marqueur de la liste des pieces (double souligne, LIGNES, double souligne) par les 14 maillages publies
-- (un ID par piece) et ecrit tools/clement/zones/zone4_13_rex_v17b.luau a cote.
--
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton. DRY_RUN = true par defaut : les maillages sont charges, poses en memoire,
-- controles, puis detruits ; rien n'est ecrit. Garde DEV par PlaceId. Ne touche que le magasin SUD (REX & CO.) du pilote _PROTO_ZONE4_PREHISTOIRE.
-- Le magasin NORD (MAMMOTH MART, v11) n'est JAMAIS modifie : son nombre de pieces et sa boite sont mesures avant et apres.
-- Aucun Script, aucun Highlight, aucun tag, aucun attribut de jeu ajoute (le pilote n'est pas lu par le jeu : le portage dans Workspace/Map pose NPCStore et Zone = 4).
--
-- CE QUE FAIT LE SCRIPT (MODE = "POSER") :
--   1. sauvegarde dans ServerStorage/MapBackups/<date>_zone4_13_rex_v17b : la copie complete du magasin Sud (Sud_complet) ET les pieces de l'ancien Rex, rangees
--      (deplacees, pas detruites) dans Rex_ancien_retire ; ce sont Facade_G, Facade_D, Facade_Haut, Facade_Allege, Decor_Facade, Coque, Toit, Decor_Mesh (gabarit en Parts),
--      Maillages (ancien Rex en maillages, si zone4_08 est passe), Collision_Coque, Rex_FX ;
--   2. pose les 14 maillages ENV_Z4_Rex_* dans Sud/Maillages (origine du GLB = centre de la vitre, le Sud est le Nord tourne de 180 degres autour de l'axe de la rue) ;
--   3. garde le SignPart (contrat) INVISIBLE (Transparency 1, CanCollide false, plus de texte) a z 50 ; rallonge Floor a 157,5 ; ramene la Salle sous le plafond de 23,85
--      (memes regles que zone4_08) ; le contrat (Window, WindowFractured, Shutter, Door, Bounds, ShelfSlot_01..10, GuardSpawn, InfoPoint, ReqSignPoint) n'est pas touche ;
--   4. refait les collisions du Sud comme zone4_09 (flancs, fond, dalle de plafond, facade en 4 pieces) ; les boites Masse suivent le flanc reel du crane (4 tranches) ;
--   5. pose les deux torches (FX_Torche_G, FX_Torche_D : ParticleEmitter natif + PointLight) sur la flamme de la piece Lueur ;
--   6. controles : Mammouth inchange, rayons de la rue vers la vitre, 12 studs libres devant la vitre, croisement avec le Nord et ses defenses,
--      chevauchement avec Canyon_Devant_* et Cycas_*, comptes (pieces, lumieres, scripts, Highlight).
-- MODE = "RESTAURER" : remet l'ancien Rex (les pieces rangees, SignPart, Floor, Salle de la copie) et retire le v17b ; la sauvegarde reste, marquee Restaure.
--
-- ORDRE : apres zone4_08 et zone4_09 s'ils sont passes (zone4_09 refait Collision_Coque du Sud avec les anciennes valeurs : ne PAS le relancer apres celui-ci).
-- Choix de ce script, a trancher par l'executant ou Clement : CAN_QUERY = false (voir plus bas) ; lanternes de vitrine non posees (la Salle a deja Lanterne_G et Lanterne_D).
local MODE = "POSER"            -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DATE = "2026-12-10"
local STEP = "zone4_13"
local NOM_SAUVEGARDE = "zone4_13_rex_v17b"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local NOM_SUD, NOM_NORD = "GAB_Magasin_Sud", "GAB_Magasin_Nord"
local PLAFOND = 23.4                                  -- limite haute des objets de la salle (sous-face du plafond 23,85, moins de la marge)
local FLOOR_PROF = 157.5                              -- profondeur de la salle de reference (112,5 x 157,5)
local PLANCHES_NEUVES = { 3.9, 11.0, 18.1 }           -- hauteur (au-dessus de la rue) des 3 planches de l'etagere de fond
local ENSEIGNE_Y = 50                                 -- centre du SignPart, invisible (hauteur au-dessus de la rue)
-- CAN_QUERY : false = les maillages ne repondent a aucun rayon ni requete (CanCollide est deja faux). Avec Box, une requete verrait la BOITE du crane (165 x 108 x 270, devant la vitre
-- comprise) : un rayon d'arme, la ligne de vue d'un ProximityPrompt ou d'un vigile serait coupe devant la vitre. Les collisions sont des Parts invisibles. Mettre true pour retrouver zone4_08.
local CAN_QUERY = false
local TORCHE_X, TORCHE_Y, TORCHE_Z = 63.0, 15.86, -5.375   -- relatif au centre de la vitre, repere Nord (Z negatif = devant la facade) : centre de la flamme de la piece Lueur, mesure sur le GLB
local AVEC_LUMIERES_TORCHES = true                    -- un PointLight par torche (ocre chaud #FFB347, portee 24, sans ombre) ; false = flammes seules
local PIECES = {
	{ n = "ENV_Z4_Rex_Bois", id = 111230443245189, c = Vector3.new(-0, -4.037, -3.6), s = Vector3.new(129, 28, 6.55), col = "#8A5A2B", role = "facade", ombre = false, tri = 156 },
	{ n = "ENV_Z4_Rex_Cailloux", id = 87756350039312, c = Vector3.new(-4.996, -16.929, -8.365), s = Vector3.new(138.008, 2.216, 12.128), col = "#8C7B66", role = "facade", ombre = false, tri = 114 },
	{ n = "ENV_Z4_Rex_CoqueInterieur", id = 87160444920508, c = Vector3.new(-0, -0.519, 79.125), s = Vector3.new(112.5, 35.037, 159), col = "#7A5A3C", role = "salle", ombre = false, tri = 39 },
	{ n = "ENV_Z4_Rex_Crane", id = 72747343800623, c = Vector3.new(-0, 36.077, 30.215), s = Vector3.new(165.477, 108.227, 270.571), col = "#FEDDA7", role = "facade", ombre = true, tri = 1108 },
	{ n = "ENV_Z4_Rex_Dents", id = 105614801082712, c = Vector3.new(0.489, 30.368, -67.119), s = Vector3.new(88.376, 21.474, 72.364), col = "#FEE0AA", role = "facade", ombre = false, tri = 2788 },
	{ n = "ENV_Z4_Rex_Dessous", id = 115691694838699, c = Vector3.new(-0, 46.264, -50.688), s = Vector3.new(139.109, 21.401, 100.625), col = "#F3CB93", role = "facade", ombre = false, tri = 52 },
	{ n = "ENV_Z4_Rex_Fer", id = 84327456988975, c = Vector3.new(-0, 0.013, -4.35), s = Vector3.new(132, 26.3, 8.05), col = "#3B2A1A", role = "facade", ombre = false, tri = 192 },
	{ n = "ENV_Z4_Rex_Fougeres", id = 75015916088741, c = Vector3.new(1.091, -15.171, -9.304), s = Vector3.new(153.596, 5.731, 16.094), col = "#4E7A3A", role = "facade", ombre = false, tri = 162 },
	{ n = "ENV_Z4_Rex_Lianes", id = 86642821918622, c = Vector3.new(0.613, 30.71, 95.85), s = Vector3.new(124.085, 88.587, 111.719), col = "#4A7A32", role = "facade", ombre = false, tri = 270 },
	{ n = "ENV_Z4_Rex_Lueur", id = 99511103710677, c = Vector3.new(-0, 16.463, -5.375), s = Vector3.new(130.203, 7.4, 4.29), col = "#C39443", role = "facade", ombre = false, tri = 112 },
	{ n = "ENV_Z4_Rex_Mousse", id = 129706428226804, c = Vector3.new(0.051, 31.946, 66.706), s = Vector3.new(143.436, 99.966, 147.227), col = "#6E8B3D", role = "facade", ombre = false, tri = 550 },
	{ n = "ENV_Z4_Rex_Orbites", id = 91873859562872, c = Vector3.new(-0, 30.182, 40.41), s = Vector3.new(158.841, 86.439, 250.18), col = "#633812", role = "facade", ombre = false, tri = 253 },
	{ n = "ENV_Z4_Rex_OsSol", id = 107017665085755, c = Vector3.new(0.995, -17.037, -9.567), s = Vector3.new(159.127, 2.944, 5.265), col = "#FFE8BE", role = "facade", ombre = false, tri = 136 },
	{ n = "ENV_Z4_Rex_Palais", id = 83681739095415, c = Vector3.new(-0, 51.632, -52.723), s = Vector3.new(139.109, 32.139, 104.696), col = "#E2B87D", role = "facade", ombre = false, tri = 30 },
}
local RETIRER = { "Facade_G", "Facade_D", "Facade_Haut", "Facade_Allege", "Decor_Facade", "Coque", "Toit", "Decor_Mesh", "Maillages", "Collision_Coque", "Rex_FX" }
local REMPLACES = { "SignPart", "Floor", "Salle" }    -- modifies sur place : remis a partir de la copie complete par RESTAURER

-- collisions (memes valeurs que zone4_09) -----------------------------------------------------------------------------------------------------------------------------
local Z_VITRE = 120.375            -- distance de la vitre a l'axe de la rue
local PLAN = -0.375                -- plan de facade, depuis la vitre
local Y_SALLE0, Y_SALLE1 = 1.125, 158.625
local DEMI = 56.25                 -- demi-largeur de la salle
local E = 2.0                      -- epaisseur des flancs et du fond
local HAUT = 26.0                  -- hauteur des murs de collision (dalle de plafond comprise)
local PLAF0 = 23.85                -- dessous de la dalle de plafond
local TUN = 38.485                 -- demi-largeur du tunnel de vitre
local V0, V1 = 1.037, 35.037       -- bas et haut de la vitre au-dessus de la rue
local MURS = {
	{ "Flanc_G", -DEMI - E, -DEMI, Y_SALLE0, Y_SALLE1 + E, 0, HAUT },
	{ "Flanc_D", DEMI, DEMI + E, Y_SALLE0, Y_SALLE1 + E, 0, HAUT },
	{ "Fond", -DEMI - E, DEMI + E, Y_SALLE1, Y_SALLE1 + E, 0, HAUT },
	{ "Dalle_Plafond", -DEMI - E, DEMI + E, Y_SALLE0, Y_SALLE1 + E, PLAF0, HAUT },
	{ "Facade_G", -DEMI - E, -TUN, PLAN, Y_SALLE0, 0, HAUT },
	{ "Facade_D", TUN, DEMI + E, PLAN, Y_SALLE0, 0, HAUT },
	{ "Facade_Haut", -TUN, TUN, PLAN, Y_SALLE0, V1, HAUT },
	{ "Facade_Appui", -TUN, TUN, PLAN, Y_SALLE0, 0, V0 },
}
-- Masse : le flanc du crane au-dela de la salle, en 4 tranches de profondeur (depuis le centre de la vitre) ; demi-largeur retenue = largeur reelle du crane la plus etroite de la tranche,
-- mesuree sur le maillage entre 3 et 25 au-dessus de la rue, moins 0,6 (le v17b est plus large devant : 64 a 77 ; derriere 60) : aucun mur invisible hors de la peau.
local MASSE_H = 30.0
local MASSE = { { PLAN, 10, 63.5 }, { 10, 50, 70.0 }, { 50, 70, 62.0 }, { 70, 157, 59.5 } }

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z4 13] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local IS = game:GetService("InsertService")
local AS = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
note(("[Z4 13] Rex v17b : %s, %s"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))
if MODE ~= "POSER" and MODE ~= "RESTAURER" then note("ARRET : MODE doit valoir POSER ou RESTAURER."); return fin() end

local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then note("ARRET : " .. PILOTE .. " absent de Workspace."); return fin() end
local sud = pilote:FindFirstChild(NOM_SUD)
local nord = pilote:FindFirstChild(NOM_NORD)
if not sud then note("ARRET : " .. NOM_SUD .. " absent du pilote (zone4_01 et zone4_02 d'abord)."); return fin() end
if not nord then note("   ATTENTION : " .. NOM_NORD .. " absent : le controle « Mammouth inchange » est impossible.") end
local win = sud:FindFirstChild("Window", true)
if not win or not win:IsA("BasePart") then note("ARRET : le Sud n'a pas de Window (contrat)."); return fin() end
local WP = win.Position
local XC = WP.X
local STREET_Y = WP.Y - 18.037                        -- le dessus de la rue
if math.abs(WP.Z + Z_VITRE) > 0.6 or math.abs(WP.Y - 18.037) > 0.6 then
	note(("ARRET : la vitre du Sud est en %s au lieu de (x, 18,037, -120,375) : le repere du pilote a change, ce script ne sait pas poser ici."):format(tostring(WP)))
	return fin()
end

-- empreinte d'un magasin : nombre de pieces, somme pondérée des positions et tailles, boite
local function empreinte(m)
	local n, h = 0, 0
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
			h += d.Position.X * 1.3 + d.Position.Y * 1.7 + d.Position.Z * 1.9 + d.Size.X + d.Size.Y * 2 + d.Size.Z * 3
		end
	end
	local cf, sz = m:GetBoundingBox()
	return { n = n, h = h, cf = cf, sz = sz }
end
local function memeEmpreinte(a, b)
	return a.n == b.n and math.abs(a.h - b.h) < 0.01 and (a.cf.Position - b.cf.Position).Magnitude < 0.01 and (a.sz - b.sz).Magnitude < 0.01
end
local nordAvant = nord and empreinte(nord)
if nordAvant then note(("Mammouth (Nord) avant : %d pieces, boite %s a %s."):format(nordAvant.n, tostring(nordAvant.sz), tostring(nordAvant.cf.Position))) end

-- contrat du magasin PNJ (src/shared/Contract/Models.luau, lecture seule) -------------------------------------------------------------------------------------------
local function nombre(root, nom)
	local n, premier = 0, nil
	for _, d in root:GetDescendants() do
		if d.Name == nom then n += 1; premier = premier or d end
	end
	return n, premier
end
local function verifContrat(m)
	local bad = {}
	local attendu = {
		{ "Window", "BasePart" }, { "WindowFractured", "Model" }, { "Shutter", "BasePart" }, { "Door", "BasePart" }, { "Bounds", "BasePart" }, { "SignPart", "BasePart" },
		{ "GuardSpawn", "Attachment" }, { "InfoPoint", "Attachment" }, { "ReqSignPoint", "Attachment" },
	}
	for i = 1, 10 do attendu[#attendu + 1] = { ("ShelfSlot_%02d"):format(i), "Attachment" } end
	for _, a in attendu do
		local n, d = nombre(m, a[1])
		if n ~= 1 then bad[#bad + 1] = a[1] .. "=" .. n
		elseif not d:IsA(a[2]) then bad[#bad + 1] = a[1] .. " (" .. d.ClassName .. ")" end
	end
	local wf, shards = m:FindFirstChild("WindowFractured"), 0
	if wf then for _, s in wf:GetChildren() do if s.Name:match("^Shard_%d%d$") then shards += 1 end end end
	if shards < 30 then bad[#bad + 1] = "Shard=" .. shards end
	local tag, zone = CollectionService:HasTag(m, "NPCStore"), m:GetAttribute("Zone")
	if tag and zone ~= 4 then bad[#bad + 1] = "Zone=" .. tostring(zone) .. " (4 attendu)" end
	return bad, shards, tag, zone
end
do
	local bad, shards, tag, zone = verifContrat(sud)
	note(("contrat du Sud avant : %s ; %d eclats ; tag NPCStore %s%s."):format(#bad == 0 and "complet" or ("ANOMALIES " .. table.concat(bad, " ")), shards, tag and "present" or "absent (gabarit du pilote : normal)", tag and (", Zone " .. tostring(zone)) or ""))
	if #bad > 0 then note("ARRET : le contrat du Sud n'est pas complet, rien n'est ecrit."); return fin() end
end

local function etatSud()
	if sud:FindFirstChild("Maillages") then
		return sud.Maillages:GetAttribute("Version") == "v17b" and "v17b deja pose" or "ancien Rex en maillages (v11, zone4_08)"
	end
	if sud:FindFirstChild("Facade_G") then return "gabarit en Parts (zone4_01 et zone4_02)" end
	return "inconnu"
end
note("etat du Sud : " .. etatSud() .. ".")

local function restaurerTags(root)
	for _, d in root:GetDescendants() do
		local t = d:GetAttribute("TagsSauvegarde")
		if t then
			for x in string.gmatch(t, "[^,]+") do CollectionService:AddTag(d, x) end
			d:SetAttribute("TagsSauvegarde", nil)
		end
	end
end

-- RESTAURER ------------------------------------------------------------------------------------------------------------------------------------------------------------
if MODE == "RESTAURER" then
	local mb = SS:FindFirstChild("MapBackups")
	local bk, bt = nil, -1
	if mb then
		for _, f in mb:GetChildren() do
			if f:GetAttribute("Etape") == STEP and not f:GetAttribute("Restaure") and (f:GetAttribute("Horodatage") or 0) > bt then
				bk, bt = f, f:GetAttribute("Horodatage") or 0
			end
		end
	end
	if not bk then note("ARRET : aucune sauvegarde zone4_13 non restauree dans ServerStorage/MapBackups."); return fin() end
	local retires, complet = bk:FindFirstChild("Rex_ancien_retire"), bk:FindFirstChild("Sud_complet")
	if not retires or not complet then note("ARRET : la sauvegarde " .. bk.Name .. " est incomplete (Rex_ancien_retire ou Sud_complet manque)."); return fin() end
	note(("sauvegarde choisie : MapBackups/%s (etat avant : %s ; %d pieces rangees)."):format(bk.Name, tostring(bk:GetAttribute("EtatAvant")), #retires:GetChildren()))
	if DRY_RUN then
		note("[Z4 13] DRY_RUN termine : la restauration remettrait les pieces rangees, SignPart, Floor et Salle de la copie, et retirerait Maillages, Collision_Coque et Rex_FX du v17b.")
		return fin()
	end
	CS:SetWaypoint("zone4_13 restaurer debut")
	for _, nm in { "Maillages", "Collision_Coque", "Rex_FX" } do
		local f = sud:FindFirstChild(nm)
		if f then f:Destroy() end
	end
	for _, nm in REMPLACES do
		local vivant, copie = sud:FindFirstChild(nm), complet:FindFirstChild(nm)
		if vivant and copie then
			vivant:Destroy()
			local c = copie:Clone()
			c.Parent = sud
			restaurerTags(c)
		end
	end
	local n = 0
	for _, p in retires:GetChildren() do p.Parent = sud; n += 1 end
	bk:SetAttribute("Restaure", true)
	CS:SetWaypoint("zone4_13 restaurer fin")
	note(("[Z4 13] RESTAURATION terminee : %d pieces remises, SignPart, Floor et Salle repris de la copie, v17b retire (la sauvegarde reste, marquee Restaure)."):format(n))
	if nordAvant then
		note(("   Mammouth inchange : %s."):format(memeEmpreinte(nordAvant, empreinte(nord)) and "OUI" or "NON, A VERIFIER"))
	end
	return fin()
end

-- POSER : 1) chargement des maillages ---------------------------------------------------------------------------------------------------------------------------------
local loaded, manque = {}, 0
for _, p in PIECES do
	local ok, src = pcall(function() return IS:LoadAsset(p.id) end)
	local mp = ok and src:FindFirstChildWhichIsA("MeshPart", true)
	if not mp then
		manque += 1
		note(p.n .. " : asset " .. tostring(p.id) .. " introuvable (" .. tostring(src) .. ")")
		continue
	end
	local n = 0
	for _, d in src:GetDescendants() do if d:IsA("MeshPart") then n += 1 end end
	if n ~= 1 then note(p.n .. " : " .. n .. " MeshPart dans le modele charge (1 attendu)") end
	loaded[p.n] = { part = mp:Clone(), def = p }
	src:Destroy()
end
if manque > 0 or #PIECES ~= 14 then
	note(("ARRET : %d maillage(s) introuvable(s) sur %d attendus (14), rien n'est ecrit."):format(manque, #PIECES))
	for _, L in loaded do L.part:Destroy() end
	return fin()
end

-- 2) ce que fait l'importeur : echelle K (taille lue / taille du fichier) et retournement (position lue contre position attendue), comme zone4_08
local ks, votesId, votesFlip = {}, 0, 0
for _, L in loaded do
	local p, mp = L.def, L.part
	local k = (mp.Size.X + mp.Size.Y + mp.Size.Z) / (p.s.X + p.s.Y + p.s.Z)
	table.insert(ks, k)
	if p.c.Magnitude * k > 8 then
		local dId = (mp.Position - p.c * k).Magnitude
		local dFlip = (mp.Position - Vector3.new(-p.c.X, p.c.Y, -p.c.Z) * k).Magnitude
		if dId < 1 + 0.01 * p.c.Magnitude and dId <= dFlip then votesId += 1
		elseif dFlip < 1 + 0.01 * p.c.Magnitude then votesFlip += 1 end
	end
end
table.sort(ks)
local K = ks[math.ceil(#ks / 2)] or 1
local FLIP = votesFlip > votesId
note(("importeur : echelle lue x%.4f (mediane sur %d pieces), positions conformes : %d, retournees de 180 degres : %d%s"):format(
	K, #ks, votesId, votesFlip, (votesId + votesFlip == 0) and " (position non lisible : repere attendu suppose, A CONTROLER a l'oeil)" or ""))
if math.abs(K - 1) > 0.02 then note("   ATTENTION : l'echelle lue n'est pas 1 : les tailles du CSV sont reimposees piece par piece.") end

-- 3) les 14 pieces posees en memoire (cf du monde), pas encore dans le Workspace
local function cfPiece(p)
	local cf = CFrame.new(WP) * CFrame.Angles(0, math.pi, 0) * CFrame.new(p.c)      -- le Sud est le Nord tourne de 180 degres ; origine du GLB = centre de la vitre
	if FLIP then cf = cf * CFrame.Angles(0, math.pi, 0) end
	return cf
end
local mism = 0
local pieces = {}
for _, p in PIECES do
	local mp = loaded[p.n].part
	local tol = 0.05 * p.s.Magnitude + 0.1
	if (mp.Size - p.s).Magnitude > tol then
		if (mp.Size - p.s * K).Magnitude > tol then
			mism += 1
			note(p.n .. " : taille lue " .. tostring(mp.Size) .. " au lieu de " .. tostring(p.s * K))
		end
		mp.Size = p.s
	end
	for _, c in mp:GetChildren() do c:Destroy() end
	mp.Name = p.n
	mp.CFrame = cfPiece(p)
	mp.Anchored = true
	mp.CanCollide = false
	mp.CanTouch = false
	mp.CanQuery = CAN_QUERY
	mp.CollisionFidelity = Enum.CollisionFidelity.Box
	mp.CastShadow = p.ombre
	mp.TextureID = ""
	mp.Color = Color3.fromHex(p.col)
	mp.Material = p.n:match("_Lueur$") and Enum.Material.Neon or Enum.Material.Plastic   -- flammes des torches : ocre terne #C39443, jamais l'or vif de l'objet vole
	mp:SetAttribute("Role", p.role)
	mp:SetAttribute("Triangles", p.tri)
	pieces[#pieces + 1] = mp
end
local tris = 0
for _, p in PIECES do tris += p.tri end
note(("Rex v17b : %d pieces, %d triangles (budget 12 000 dehors / 15 000 dedans ; le CSV donne 5 923 dehors et 39 dedans)."):format(#pieces, tris))

-- 4) ce qui sera retire / remplace
local function compte(root)
	local n = 0
	for _, d in root:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	return n
end
local retires = 0
for _, nm in RETIRER do
	local f = sud:FindFirstChild(nm)
	if f then retires += (f:IsA("BasePart") and 1 or 0) + compte(f) end
end
note(("a ranger dans la sauvegarde : %d pieces (%s) ; remplaces sur place : SignPart, Floor, Salle."):format(retires, table.concat(RETIRER, ", ")))

-- 5) la salle : planches, objets, lanternes, tout sous le plafond (idempotent, meme logique que zone4_08)
local function ajusteSalle(gab, apply)
	local salle = gab:FindFirstChild("Salle")
	if not salle then return 0, 0, 0 end
	local ancien = {}
	for i = 1, 3 do
		local p = salle:FindFirstChild("Etagere_Planche_" .. i)
		if p then ancien[#ancien + 1] = p.Position.Y end
	end
	table.sort(ancien)
	local deplaces, rognes, detruits = 0, 0, 0
	local todo = {}
	for _, d in salle:GetChildren() do
		if d:IsA("BasePart") then todo[#todo + 1] = d end
	end
	for _, d in todo do
		local nm = d.Name
		local pos, size = d.Position, d.Size
		if nm:match("^Etagere_Planche_%d$") then
			local i = tonumber(nm:sub(-1))
			if PLANCHES_NEUVES[i] and math.abs(pos.Y - PLANCHES_NEUVES[i]) > 0.001 then
				deplaces += 1
				if apply then d.Position = Vector3.new(pos.X, PLANCHES_NEUVES[i], pos.Z) end
			end
		elseif nm:match("^Lanterne_Corde_") then
			deplaces += 1
			if apply then
				local bas = 19.5 + 1.8
				local h = 23.85 - bas
				d.Size = Vector3.new(size.X, h, size.Z)
				d.Position = Vector3.new(pos.X, bas + h / 2, pos.Z)
			end
		elseif nm:match("^Lanterne_[GD]$") then
			deplaces += 1
			if apply then d.Position = Vector3.new(pos.X, 19.5, pos.Z) end
		elseif nm:match("^Fourrure_") or nm:match("^Pot_") or nm:match("^Crane_Petit_") then
			local iPl
			for i, y in ancien do if y <= pos.Y + 0.01 then iPl = i end end
			if iPl and PLANCHES_NEUVES[iPl] and math.abs(PLANCHES_NEUVES[iPl] - ancien[iPl]) > 0.001 then
				deplaces += 1
				if apply then d.Position = Vector3.new(pos.X, pos.Y + (PLANCHES_NEUVES[iPl] - ancien[iPl]), pos.Z) end
			end
		end
	end
	for _, d in todo do
		if d.Parent == nil then continue end
		local top = d.Position.Y + d.Size.Y / 2
		local bas = d.Position.Y - d.Size.Y / 2
		if d.Name:match("^Lanterne") then continue end
		if top > PLAFOND + 0.001 then
			if bas >= PLAFOND - 0.2 then
				detruits += 1
				if apply then d:Destroy() end
			else
				rognes += 1
				if apply then
					local h = PLAFOND - bas
					d.Size = Vector3.new(d.Size.X, h, d.Size.Z)
					d.Position = Vector3.new(d.Position.X, bas + h / 2, d.Position.Z)
				end
			end
		end
	end
	return deplaces, rognes, detruits
end
do
	local a, b, c = ajusteSalle(sud, false)
	note(("Salle du Sud sous le plafond de 23,85 : %d pieces a deplacer, %d a rogner, %d a retirer."):format(a, b, c))
end

-- 6) controles (lecture seule), faits sur les pieces en memoire (DRY_RUN) ou posees (ECRITURE) -----------------------------------------------------------------------------
local function aabb(cf, size)
	local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
	local mn, mx = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local p = cf:PointToWorldSpace(Vector3.new(sx * hx, sy * hy, sz * hz))
				mn = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z))
				mx = Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
			end
		end
	end
	return mn, mx
end
local function boitesSeCoupent(a0, a1, b0, b1, marge)
	return a0.X < b1.X - marge and a1.X > b0.X + marge and a0.Y < b1.Y - marge and a1.Y > b0.Y + marge and a0.Z < b1.Z - marge and a1.Z > b0.Z + marge
end

-- geometrie exacte des maillages (EditableMesh) : sommets en repere du monde et triangles. Si l'API est refusee (reglage « Allow mesh & image APIs »), les controles
-- retombent sur les boites et le disent ; le controle exact de reference reste celui de Blender (controles_rex_v17b.txt : 3 629 rayons, 0 arrete).
local meshOK = true
local meshErr = nil
local cache = {}
local function geometrie(mp)
	if cache[mp] ~= nil then return cache[mp] or nil end
	if not meshOK then return nil end
	local ok, res = pcall(function()
		local em = AS:CreateEditableMeshAsync(Content.fromUri(mp.MeshId))
		local idx, v = {}, {}
		for _, vid in em:GetVertices() do
			v[#v + 1] = em:GetPosition(vid)
			idx[vid] = #v
		end
		local t = {}
		-- API actuelle : GetFaces / GetFaceVertices (GetTriangles n'existe plus, DRY_RUN du 10/12) ; une face de plus de 3 sommets est coupee en eventail
		for _, fid in em:GetFaces() do
			local fv = em:GetFaceVertices(fid)
			for i = 2, #fv - 1 do
				t[#t + 1] = { idx[fv[1]], idx[fv[i]], idx[fv[i + 1]] }
			end
		end
		em:Destroy()
		return { v = v, t = t }
	end)
	if not ok then
		meshOK = false
		meshErr = tostring(res)
		cache[mp] = false
		return nil
	end
	local mn, mx = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
	for _, p in res.v do
		mn = Vector3.new(math.min(mn.X, p.X), math.min(mn.Y, p.Y), math.min(mn.Z, p.Z))
		mx = Vector3.new(math.max(mx.X, p.X), math.max(mx.Y, p.Y), math.max(mx.Z, p.Z))
	end
	local cen, ext = (mn + mx) / 2, mx - mn
	local sc = Vector3.new(ext.X > 1e-6 and mp.Size.X / ext.X or 1, ext.Y > 1e-6 and mp.Size.Y / ext.Y or 1, ext.Z > 1e-6 and mp.Size.Z / ext.Z or 1)
	local w = {}
	for i, p in res.v do w[i] = mp.CFrame:PointToWorldSpace((p - cen) * sc) end
	local g = { v = w, t = res.t }
	cache[mp] = g
	return g
end
local function coupeTriangle(o, d, a, b, c, tmax)
	local e1, e2 = b - a, c - a
	local p = d:Cross(e2)
	local det = e1:Dot(p)
	if math.abs(det) < 1e-9 then return false end
	local inv = 1 / det
	local s = o - a
	local u = s:Dot(p) * inv
	if u < 0 or u > 1 then return false end
	local q = s:Cross(e1)
	local v = d:Dot(q) * inv
	if v < 0 or u + v > 1 then return false end
	local t = e2:Dot(q) * inv
	return t > 1e-4 and t < tmax
end

local function controles(listePieces, ecrit)
	note("-- controles --")
	-- 6a. Mammouth inchange (en ecriture : compare a l'empreinte d'avant ; a blanc : rien ne bouge)
	if nord and nordAvant then
		local apres = empreinte(nord)
		note(("6a. Mammouth inchange : %s (%d pieces avant, %d apres ; boite %s avant, %s apres)."):format(
			memeEmpreinte(nordAvant, apres) and "OUI" or "NON, A VERIFIER", nordAvant.n, apres.n, tostring(nordAvant.sz), tostring(apres.sz)))
	end
	-- 6b. rayons de la rue vers la vitre : 7 origines x 6 profondeurs x (6 x 3) cibles = 756 rayons ; yeux a 5,4 ; la rue et le trottoir d'en face
	local excl = {}
	for _, d in sud:GetDescendants() do if d:IsA("BasePart") then excl[#excl + 1] = d end end
	for _, mp in listePieces do excl[#excl + 1] = mp end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = excl
	local geos = {}
	for _, mp in listePieces do
		local g = geometrie(mp)
		if g then
			local mn, mx = aabb(mp.CFrame, mp.Size)
			geos[#geos + 1] = { g = g, mn = mn - Vector3.new(1, 1, 1), mx = mx + Vector3.new(1, 1, 1), nom = mp.Name }
		end
	end
	local exact = #geos == #listePieces
	local total, stopMonde, stopMaillage, noms = 0, 0, 0, {}
	local hx = 76.97 / 2 - 1.0
	for ox = -75, 75, 25 do
		for _, oz in { -60, -30, 0, 30, 60, 100 } do
			local zz = -oz                                    -- le Sud : on tire depuis la chaussee ET le trottoir d'en face
			local o = Vector3.new(XC + ox, math.abs(zz) < 90 and 5.4 or 5.8, zz)
			for i = 0, 5 do
				for j = 0, 2 do
					local t = Vector3.new(XC - hx + 2 * hx * i / 5, 4 + 14 * j, WP.Z)
					local d = t - o
					local len = d.Magnitude - 0.05
					total += 1
					local res = workspace:Raycast(o, d.Unit * len, rp)
					if res then
						stopMonde += 1
						if #noms < 6 then noms[#noms + 1] = res.Instance:GetFullName() end
					elseif exact then
						local u = d.Unit
						local seg0 = Vector3.new(math.min(o.X, o.X + u.X * len), math.min(o.Y, o.Y + u.Y * len), math.min(o.Z, o.Z + u.Z * len))
						local seg1 = Vector3.new(math.max(o.X, o.X + u.X * len), math.max(o.Y, o.Y + u.Y * len), math.max(o.Z, o.Z + u.Z * len))
						local arrete = false
						for _, G in geos do
							if boitesSeCoupent(seg0, seg1, G.mn, G.mx, 0) then
								for _, tr in G.g.t do
									if coupeTriangle(o, u, G.g.v[tr[1]], G.g.v[tr[2]], G.g.v[tr[3]], len) then
										arrete = true
										if #noms < 6 then noms[#noms + 1] = G.nom end
										break
									end
								end
							end
							if arrete then break end
						end
						if arrete then stopMaillage += 1 end
					end
				end
			end
		end
	end
	if exact then
		note(("6b. rayons de la rue vers la vitre : %d lances (maillage exact, triangle par triangle), %d arretes par le decor, %d arretes par le Rex %s (attendu 0 et 0)."):format(
			total, stopMonde, stopMaillage, #noms > 0 and ("(premiers : " .. table.concat(noms, " ; ") .. ")") or ""))
	else
		note(("6b. rayons de la rue vers la vitre : %d lances, %d arretes par le decor %s ; le maillage du Rex n'a pas pu etre lu (%s) : controle exact des rayons NON FAIT ici, voir Blender (controles_rex_v17b.txt : 3 629 rayons, 0 arrete)."):format(
			total, stopMonde, #noms > 0 and ("(premiers : " .. table.concat(noms, " ; ") .. ")") or "", tostring(meshErr)))
	end
	-- 6c. 12 studs libres devant la vitre : sommets du Rex dans le volume (x +-38,5 ; 1,04 a 35,04 au-dessus de la rue ; 12 studs devant) et autres pieces du pilote
	local dedans = 0
	-- tolerance de 0,02 stud en bas (precision des sommets d'un maillage publie) : un sommet pose sur l'appui de la vitre n'est pas « devant » (DRY_RUN du 10/12 : 1 sommet du crane a +0,0004 au-dessus de l'appui)
	local vMin, vMax = Vector3.new(XC - 38.485, STREET_Y + 1.037 + 0.02, WP.Z), Vector3.new(XC + 38.485, STREET_Y + 35.037, WP.Z + 12)
	if exact then
		for _, G in geos do
			for _, p in G.g.v do
				if p.X > vMin.X and p.X < vMax.X and p.Y > vMin.Y and p.Y < vMax.Y and p.Z > vMin.Z and p.Z < vMax.Z then dedans += 1 end
			end
		end
	end
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = excl
	local autres = {}
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(XC, STREET_Y + 17.65, WP.Z + 6.5), Vector3.new(76.6, 34.7, 11.8), op) do
		local a = p
		while a.Parent and a.Parent ~= pilote do a = a.Parent end
		local okSkip = (a.Name == "Sol" or a.Name == "Rue" or a.Name == "Trajets" or a.Name == "Figurants" or a.Name == "Passants")
		if not okSkip and p.Transparency < 0.95 then autres[#autres + 1] = p:GetFullName() end
	end
	note(("6c. 12 studs devant la vitre : %s ; %d autre(s) piece(s) du pilote %s."):format(
		exact and (dedans .. " sommet(s) du Rex dedans (attendu 0)") or "sommets non lisibles ici (Blender : 0 sommet)", #autres, table.concat(autres, " ; ", 1, math.min(#autres, 5))))
	-- 6d. croisement avec le Nord et ses defenses : boites des pieces du Rex contre chaque piece du Nord (le bec finit a 15,3 avant l'axe de la rue, les defenses sont de l'autre cote)
	local croise = {}
	local boitesRex = {}
	for _, mp in listePieces do
		local mn, mx = aabb(mp.CFrame, mp.Size)
		boitesRex[#boitesRex + 1] = { mn = mn, mx = mx, nom = mp.Name, mp = mp }
	end
	if nord then
		for _, d in nord:GetDescendants() do
			if d:IsA("BasePart") then
				local mn, mx = aabb(d.CFrame, d.Size)
				for _, B in boitesRex do
					if boitesSeCoupent(mn, mx, B.mn, B.mx, 0.05) then croise[#croise + 1] = B.nom .. " <> " .. d:GetFullName() end
				end
			end
		end
	end
	local zLo, zHi = math.huge, -math.huge
	for _, B in boitesRex do
		zLo = math.min(zLo, B.mn.Z)
		zHi = math.max(zHi, B.mx.Z)
	end
	note(("6d. croisement avec le Mammouth et ses defenses : %d boite(s) qui se coupent %s (attendu 0) ; boite du Rex entre z %.1f et %.1f (le bec doit finir avant l'axe de la rue, z 0)."):format(
		#croise, table.concat(croise, " ; ", 1, math.min(#croise, 4)), zLo, zHi))
	-- 6e. chevauchement avec Canyon_Devant_* et Cycas_* : boite d'abord, puis sommets du Rex dans la piece (boite orientee de l'autre)
	local cibles = {}
	for _, d in pilote:GetDescendants() do
		if d:IsA("BasePart") and d:FindFirstAncestor(NOM_SUD) == nil then
			local a, hit = d, false
			while a and a ~= pilote do
				if a.Name:match("^Canyon_Devant_") or a.Name:match("^Cycas_") then hit = true break end
				a = a.Parent
			end
			if hit then cibles[#cibles + 1] = d end
		end
	end
	local chev, sommetsDans = {}, 0
	for _, c in cibles do
		local mn, mx = aabb(c.CFrame, c.Size)
		for _, B in boitesRex do
			if B.nom ~= "ENV_Z4_Rex_CoqueInterieur" and boitesSeCoupent(mn, mx, B.mn, B.mx, 0.05) then
				local n = 0
				local g = geometrie(B.mp)
				if g then
					local h = c.Size / 2
					for _, p in g.v do
						local l = c.CFrame:PointToObjectSpace(p)
						if math.abs(l.X) < h.X and math.abs(l.Y) < h.Y and math.abs(l.Z) < h.Z then n += 1 end
					end
				end
				if g == nil or n > 0 then
					chev[#chev + 1] = B.nom .. " <> " .. c:GetFullName() .. (g and (" (" .. n .. " sommets dedans)") or " (boite seule)")
					sommetsDans += n
				end
			end
		end
	end
	note(("6e. chevauchement avec Canyon_Devant_* et Cycas_* : %d piece(s) du decor a controler, %d chevauchement(s) %s (attendu 0)."):format(#cibles, #chev, table.concat(chev, " ; ", 1, math.min(#chev, 4))))
	-- 6f. comptes
	local scripts, highlights, lights, emitters = 0, 0, 0, 0
	for _, d in sud:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then highlights += 1 end
		if d:IsA("PointLight") then lights += 1 end
		if d:IsA("ParticleEmitter") then emitters += 1 end
	end
	local pl = 0
	for _, d in pilote:GetDescendants() do if d:IsA("PointLight") then pl += 1 end end
	note(("6f. Sud : %d script, %d Highlight, %d PointLight, %d ParticleEmitter ; pilote entier : %d PointLight%s."):format(
		scripts, highlights, lights, emitters, pl, ecrit and "" or " (avant la pose des torches : +2 si AVEC_LUMIERES_TORCHES)"))
end

if DRY_RUN then
	controles(pieces, false)
	for _, mp in pieces do mp:Destroy() end
	note(("[Z4 13] DRY_RUN termine : rien n'a ete ecrit (%d pieces a ranger, 14 maillages a poser, collisions : %d murs + %d boites Masse, 2 torches)."):format(retires, #MURS, #MASSE * 2))
	return fin()
end

-- ECRITURE ---------------------------------------------------------------------------------------------------------------------------------------------------------------
CS:SetWaypoint("zone4_13 debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local base = ("%s_%s"):format(DATE, NOM_SAUVEGARDE)
local nmB, kB = base, 1
while mb:FindFirstChild(nmB) do kB += 1; nmB = base .. "_" .. kB end
local bk = Instance.new("Folder")
bk.Name = nmB
bk:SetAttribute("Etape", STEP)
bk:SetAttribute("Horodatage", os.time())
bk:SetAttribute("EtatAvant", etatSud())
local complet = sud:Clone()
complet.Name = "Sud_complet"
local nTags = 0
for _, d in complet:GetDescendants() do
	local t = CollectionService:GetTags(d)
	if #t > 0 then
		d:SetAttribute("TagsSauvegarde", table.concat(t, ","))
		for _, x in t do CollectionService:RemoveTag(d, x) end
		nTags += 1
	end
end
complet.Parent = bk
local rangement = Instance.new("Folder")
rangement.Name = "Rex_ancien_retire"
rangement.Parent = bk
bk.Parent = mb
note(("sauvegarde : MapBackups/%s (copie complete du Sud : %d descendants, %d objets dont les tags ont ete retires de la copie)."):format(nmB, #complet:GetDescendants(), nTags))

local rangees = 0
for _, nm in RETIRER do
	local f = sud:FindFirstChild(nm)
	if f then f.Parent = rangement; rangees += 1 end        -- deplace, jamais detruit
end

-- maillages
local dossier = Instance.new("Folder")
dossier.Name = "Maillages"
dossier:SetAttribute("Version", "v17b")
for _, mp in pieces do mp.Parent = dossier end
dossier.Parent = sud

-- enseigne : le SignPart (contrat) reste, invisible
local sp = sud:FindFirstChild("SignPart")
sp.Position = Vector3.new(sp.Position.X, STREET_Y + ENSEIGNE_Y, sp.Position.Z)
sp.Transparency = 1
sp.CanCollide = false
sp.CastShadow = false
for _, d in sp:GetDescendants() do
	if d:IsA("SurfaceGui") or d:IsA("Decal") or d:IsA("Texture") then d:Destroy() end      -- plus de texte ni d'image sur l'enseigne
end

-- sol : profondeur de reference, les attachements (ShelfSlot, GuardSpawn) gardent leur place dans le monde
local fl = sud:FindFirstChild("Floor")
local sens = (fl.Position.Z >= 0) and 1 or -1
local monde = {}
for _, a in fl:GetChildren() do
	if a:IsA("Attachment") then monde[a] = a.WorldCFrame end
end
fl.Size = Vector3.new(112.5, fl.Size.Y, FLOOR_PROF)
fl.Position = Vector3.new(XC, fl.Position.Y, sens * (120.375 + 1.125 + FLOOR_PROF / 2))
for a, wcf in monde do a.WorldCFrame = wcf end
local d1, d2, d3 = ajusteSalle(sud, true)
note(("Sud : %d pieces rangees, 14 maillages poses, SignPart a %d au-dessus de la rue (invisible), Floor %.1f de profondeur, salle : %d deplacees, %d rognees, %d retirees."):format(
	rangees, ENSEIGNE_Y, FLOOR_PROF, d1, d2, d3))

-- collisions (zone4_09, Sud seulement)
local function boite(parent, nom, cx, cy, cz, sx, sy, sz)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = Vector3.new(sx, sy, sz)
	p.Position = Vector3.new(cx, cy, cz)
	p.Transparency = 1
	p.CanCollide = true
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local coll = Instance.new("Folder")
coll.Name = "Collision_Coque"
for _, w in MURS do
	local nom, x0, x1, y0, y1, z0, z1 = table.unpack(w)
	if z1 - z0 <= 0 then continue end -- 10/12 : Facade_Haut (35,04 -> 26) aurait une hauteur negative ; la vitre monte plus haut que les murs, rien a poser au-dessus
	-- profondeur y : le Sud va vers -z
	boite(coll, "Mur_" .. nom, XC + (x0 + x1) / 2, STREET_Y + (z0 + z1) / 2, WP.Z - (y0 + y1) / 2, x1 - x0, z1 - z0, y1 - y0)
end
for k, b in MASSE do
	local d0, d1b, demi = b[1], b[2], b[3]
	for _, cote in { -1, 1 } do
		local xa = DEMI + E
		boite(coll, ("Masse_%d_%s"):format(k, cote < 0 and "G" or "D"), XC + cote * (xa + demi) / 2, STREET_Y + MASSE_H / 2, WP.Z - (d0 + d1b) / 2, demi - xa, MASSE_H, d1b - d0)
	end
end
coll.Parent = sud
note(("collisions : %d pieces invisibles (%d murs de salle et de facade, %d boites Masse en 4 tranches suivant le flanc du crane)."):format(#coll:GetChildren(), #MURS, #MASSE * 2))

-- torches : un ParticleEmitter natif et un PointLight chaud par torche, sur la flamme de la piece Lueur (aucun script)
local fx = Instance.new("Folder")
fx.Name = "Rex_FX"
for _, cote in { { "G", 1 }, { "D", -1 } } do
	local rel = Vector3.new(cote[2] * TORCHE_X, TORCHE_Y, TORCHE_Z)         -- relatif a la vitre, repere Nord (G = x +63, D = x -63, comme points_accroche_rex_v17b.json)
	local pos = WP + CFrame.Angles(0, math.pi, 0):VectorToWorldSpace(rel)
	local t = Instance.new("Part")
	t.Name = "FX_Torche_" .. cote[1]
	t.Anchored = true
	t.Size = Vector3.new(1, 1, 1)
	t.Position = pos
	t.Transparency = 1
	t.CanCollide = false
	t.CanQuery = false
	t.CanTouch = false
	t.CastShadow = false
	local em = Instance.new("ParticleEmitter")
	em.Name = "Flamme"
	em.Color = ColorSequence.new(Color3.fromHex("#E8B35A"), Color3.fromHex("#C39443"))
	em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.2), NumberSequenceKeypoint.new(1, 0) })
	em.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	em.Lifetime = NumberRange.new(0.5, 0.9)
	em.Rate = 14
	em.Speed = NumberRange.new(3, 5)
	em.SpreadAngle = Vector2.new(12, 12)
	em.Acceleration = Vector3.new(0, 4, 0)
	em.LightEmission = 0.6
	em.LockedToPart = false
	em.EmissionDirection = Enum.NormalId.Top
	em.Parent = t
	if AVEC_LUMIERES_TORCHES then
		local pl = Instance.new("PointLight")
		pl.Color = Color3.fromHex("#FFB347")
		pl.Range = 24
		pl.Brightness = 1.2
		pl.Shadows = false
		pl.Parent = t
	end
	t.Parent = fx
end
fx.Parent = sud

controles(pieces, true)
CS:SetWaypoint("zone4_13 fin")
note(("[Z4 13] ECRITURE terminee : 14 maillages (%d triangles), %d pieces rangees dans %s ; tailles hors tolerance : %d. Lancer ensuite zone4_07_repasse.luau (les maillages ne repondent plus aux rayons : CAN_QUERY = %s) puis les captures. Retour en arriere : MODE = \"RESTAURER\"."):format(
	tris, rangees, nmB, mism, tostring(CAN_QUERY)))
return fin()

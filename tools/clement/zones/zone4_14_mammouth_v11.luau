--!nocheck
-- MODELE du portage du MAMMOTH MART v11 dans la zone 4 (MAP-016, 10/12, valide par Clement : « seul le mammouth est bien »). NE PAS LANCER TEL QUEL :
-- tools/clement/zones/publier_mammouth_v11.ps1 remplace le marqueur de la liste des pieces (double souligne, LIGNES, double souligne) par les 20 maillages publies
-- (un ID par piece) et ecrit tools/clement/zones/zone4_14_mammouth_v11.luau a cote. Calque sur zone4_13_rex_v17b (Rex v17b, deja pose dans le DEV).
--
-- A lancer en Edit dans le DEV, SANS Play, par l'executant Studio, avec le jeton. DRY_RUN = true par defaut : les maillages sont charges, poses en memoire,
-- controles, puis detruits ; rien n'est ecrit. Garde DEV par PlaceId. Ne touche que le magasin NORD (MAMMOTH MART) du pilote _PROTO_ZONE4_PREHISTOIRE.
-- Le magasin SUD (REX & CO., v17b) n'est JAMAIS modifie : son nombre de pieces et sa boite sont mesures avant et apres.
-- JAMAIS zone4_08 ni zone4_09 (ils reposeraient l'ancien Rex et refont Collision_Coque du Sud avec d'anciennes valeurs).
-- Aucun Script, aucun Highlight, aucun tag, aucun attribut de jeu ajoute (le pilote n'est pas lu par le jeu : le portage dans Workspace/Map pose NPCStore et Zone = 4).
--
-- CE QUE FAIT LE SCRIPT (MODE = "POSER") :
--   1. sauvegarde dans ServerStorage/MapBackups/<date>_zone4_14_mammouth_v11 : la copie complete du Nord (Nord_complet) ET les pieces de l'ancien gabarit, rangees
--      (deplacees, pas detruites, attribut OrigParent = ou elles etaient) dans Mammouth_ancien_retire : Facade_G, Facade_D, Facade_Haut, Facade_Allege, Decor_Facade,
--      Coque, Toit, Decor_Mesh, Maillages, Collision_Coque, Mammouth_FX ; les objets de la Salle qui ne tiennent pas sous le plafond vont dans Salle_retiree (rien n'est detruit) ;
--   2. pose les 20 maillages ENV_Z4_Mammoth_* dans Nord/Maillages (origine du GLB = centre de la vitre, le Nord est le repere de reference, pas de rotation) ;
--   3. garde le SignPart (contrat) INVISIBLE (Transparency 1, CanCollide false, plus de texte) a 52 de haut ; rallonge Floor a 157,5 (112,5 x 157,5, ShelfSlot et GuardSpawn gardent
--      leur place dans le monde) ; ramene la Salle sous 23,85 (3 planches a 3,9 / 11 / 18,1, objets reposes sur leur planche, lanternes a 19,5, le reste rogne ou range) ;
--      le contrat (Window, WindowFractured, Shutter, Door, Bounds, ShelfSlot_01..10, GuardSpawn, InfoPoint, ReqSignPoint) n'est pas touche ;
--   4. collisions en Parts invisibles Collision_Coque (flancs, fond, dalle de plafond, facade en 4 pieces, boites Masse suivant le flanc reel de la hutte), CanQuery VRAI :
--      les rayons du vigile s'y arretent (les maillages, eux, sont CanQuery faux : une boite de maillage couperait un tir devant la vitre) ;
--   5. deux torches FX_Torche_G / FX_Torche_D (ParticleEmitter natif + PointLight, aucun script) sur la flamme de la piece Lueur ;
--   6. controles (6a a 6g), imprimes.
-- MODE = "RESTAURER" : remet le gabarit (pieces rangees, SignPart, Floor, Salle de la copie) et retire le v11 ; la sauvegarde reste, marquee Restaure.
--
-- VERIFICATION DU CONTRAT : recursive (FindFirstChild avec recursion, comptage par GetDescendants) : GuardSpawn, InfoPoint, ReqSignPoint, ShelfSlot_01..10 sont des Attachment
-- poses dans Floor, SignPart, Bounds ; la liste de zone4_08 les cherchait a plat et s'arretait sur « n'a pas de GuardSpawn ».
-- ORDRE : apres zone4_13 (Rex) ; sinon l'ordre n'a pas d'importance. Ne PAS relancer zone4_09 apres celui-ci (il refait Collision_Coque du Nord avec d'anciennes valeurs).
local MODE = "POSER"            -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DATE = "2026-12-10"
local STEP = "zone4_14"
local NOM_SAUVEGARDE = "zone4_14_mammouth_v11"
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE4_PREHISTOIRE"
local NOM_NORD, NOM_SUD = "GAB_Magasin_Nord", "GAB_Magasin_Sud"
local PLAFOND = 23.4                                  -- limite haute des objets de la salle (sous-face du plafond 23,85, moins de la marge)
local FLOOR_PROF = 157.5                              -- profondeur de la salle de reference (112,5 x 157,5)
local PLANCHES_NEUVES = { 3.9, 11.0, 18.1 }           -- hauteur (au-dessus de la rue) des 3 planches de l'etagere de fond
local ENSEIGNE_Y = 52                                 -- centre du SignPart, invisible (hauteur au-dessus de la rue ; 52 comme zone4_08 pour le Nord)
-- CAN_QUERY des MAILLAGES : false = aucun rayon ni requete (CanCollide est deja faux). Avec Box, une requete verrait la boite d'un maillage (l'os fait 273 x 162 x 152, devant la vitre
-- comprise) : un tir, un ProximityPrompt ou la ligne de vue d'un vigile serait coupe. La collision et les rayons passent par Collision_Coque (CanQuery vrai).
local CAN_QUERY = false
local COLLISION_CAN_QUERY = true                      -- les Parts de Collision_Coque repondent aux rayons (vigile) ; Transparency 1, CanCollide vrai
-- Flammes : centre de la flamme de la piece Lueur, mesure sur le GLB v11 (x +-64,0 ; 14,863 au-dessus du centre de la vitre ; 5,375 devant la facade) ; repere du Nord, Z negatif = devant
local TORCHE_X, TORCHE_Y, TORCHE_Z = 64.0, 14.863, -5.375
local AVEC_LUMIERES_TORCHES = true                    -- un PointLight par torche (ocre chaud #FFB347, portee 24, sans ombre) ; false = flammes seules. Le pilote passe de 6 a 8 PointLight (zone4_07 signale au-dela de 4)
-- Couleurs du v11 valide gardees (comme le Rex, valide en jeu tel quel le 10/12) : on ne recolore pas un design valide.
local LUEUR_COULEUR = "#C39443"
local RECOLORER_LANTERNES = false
local LANTERNE_COULEUR = "#B08A3C"
local PIECES = {
	{ n = "ENV_Z4_Mammoth_Bois", id = 121050569044646, c = Vector3.new(-0, 2.688, -3.6), s = Vector3.new(131, 12.55, 6.55), col = "#8A5A2B", role = "facade", ombre = false, tri = 132 },
	{ n = "ENV_Z4_Mammoth_Cailloux", id = 86523468861232, c = Vector3.new(-1.528, -16.888, -9.133), s = Vector3.new(128.864, 2.298, 12.061), col = "#8C7B66", role = "facade", ombre = false, tri = 114 },
	{ n = "ENV_Z4_Mammoth_CoqueInterieur", id = 100140663798751, c = Vector3.new(-0, -0.669, 79.125), s = Vector3.new(112.5, 35.337, 159), col = "#7A5A3C", role = "salle", ombre = false, tri = 54 },
	{ n = "ENV_Z4_Mammoth_CoquePeau", id = 73712356110477, c = Vector3.new(-0, 5.813, 82.412), s = Vector3.new(174.605, 48.3, 165.575), col = "#F07F1A", role = "facade", ombre = true, tri = 316 },
	{ n = "ENV_Z4_Mammoth_CoquePeauB", id = 117246609662949, c = Vector3.new(-0, 5.813, 82.412), s = Vector3.new(174.605, 48.3, 165.575), col = "#B55420", role = "facade", ombre = false, tri = 316 },
	{ n = "ENV_Z4_Mammoth_Coutures", id = 81604888090673, c = Vector3.new(-0, 33.078, 78.989), s = Vector3.new(177.454, 95.33, 174.282), col = "#FDDDA8", role = "facade", ombre = false, tri = 1104 },
	{ n = "ENV_Z4_Mammoth_CouturesFonce", id = 102507652854621, c = Vector3.new(-0, 5.771, 81.46), s = Vector3.new(175.379, 46.793, 164.238), col = "#4A2410", role = "facade", ombre = false, tri = 444 },
	{ n = "ENV_Z4_Mammoth_Fer", id = 103353697799659, c = Vector3.new(-0, 7.063, -4.35), s = Vector3.new(134, 10.2, 8.05), col = "#3B2A1A", role = "facade", ombre = false, tri = 168 },
	{ n = "ENV_Z4_Mammoth_Fougeres", id = 110527604764118, c = Vector3.new(0.417, -15.135, -9.703), s = Vector3.new(148.138, 5.803, 17.953), col = "#4E7A3A", role = "facade", ombre = false, tri = 162 },
	{ n = "ENV_Z4_Mammoth_Lianes", id = 136207946228051, c = Vector3.new(-2.168, 103.661, 54.488), s = Vector3.new(84.399, 24.641, 36.044), col = "#4A7A32", role = "facade", ombre = false, tri = 168 },
	{ n = "ENV_Z4_Mammoth_Lueur", id = 75422643611065, c = Vector3.new(-0, 15.463, -5.375), s = Vector3.new(132.203, 7.4, 4.29), col = "#C39443", role = "facade", ombre = false, tri = 112 },
	{ n = "ENV_Z4_Mammoth_Mousse", id = 134514621748018, c = Vector3.new(1.071, 50.731, 34.649), s = Vector3.new(151.408, 137.535, 86.2), col = "#6E8B3D", role = "facade", ombre = false, tri = 394 },
	{ n = "ENV_Z4_Mammoth_Orbites", id = 125418622867581, c = Vector3.new(-0, 71.127, 31.183), s = Vector3.new(84.739, 50.329, 41.907), col = "#603516", role = "facade", ombre = false, tri = 266 },
	{ n = "ENV_Z4_Mammoth_Os", id = 82335171076120, c = Vector3.new(-0, 53.343, 17.96), s = Vector3.new(273.339, 152.36, 161.895), col = "#FDDDA8", role = "facade", ombre = false, tri = 4878 },
	{ n = "ENV_Z4_Mammoth_OsSol", id = 130080792132954, c = Vector3.new(0.468, -17.037, -10.165), s = Vector3.new(160.069, 2.944, 5.983), col = "#FFE8BE", role = "facade", ombre = false, tri = 136 },
	{ n = "ENV_Z4_Mammoth_ToitFourrure", id = 104815356108058, c = Vector3.new(-0, 59.663, 76.988), s = Vector3.new(178.214, 59.4, 176.725), col = "#7C4524", role = "facade", ombre = true, tri = 1310 },
	{ n = "ENV_Z4_Mammoth_ToitFourrureD", id = 82348169665380, c = Vector3.new(0.457, 62.563, 74.902), s = Vector3.new(177.3, 46.8, 172.554), col = "#5C2E16", role = "facade", ombre = false, tri = 140 },
	{ n = "ENV_Z4_Mammoth_ToitFourrureL", id = 140105614615097, c = Vector3.new(0.089, 68.663, 79.557), s = Vector3.new(169.481, 41.4, 155.613), col = "#965830", role = "facade", ombre = false, tri = 228 },
	{ n = "ENV_Z4_Mammoth_ToitFranges", id = 77634493327931, c = Vector3.new(-0, 31.765, 76.337), s = Vector3.new(180.814, 18.997, 178.025), col = "#965830", role = "facade", ombre = false, tri = 200 },
	{ n = "ENV_Z4_Mammoth_ToitTouffes", id = 79821398804455, c = Vector3.new(-0, 31.851, 76.337), s = Vector3.new(180.814, 18.824, 178.025), col = "#A0613A", role = "facade", ombre = false, tri = 360 },
}
local NB_PIECES = 20
local RETIRER = { "Facade_G", "Facade_D", "Facade_Haut", "Facade_Allege", "Decor_Facade", "Coque", "Toit", "Decor_Mesh", "Maillages", "Collision_Coque", "Mammouth_FX" }
local REMPLACES = { "SignPart", "Floor", "Salle" }    -- modifies sur place : remis a partir de la copie complete par RESTAURER

-- collisions (memes valeurs que zone4_09 / zone4_13) ---------------------------------------------------------------------------------------------------------------------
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
-- Masse : le flanc de la hutte au-dela de la salle, en tranches de profondeur (depuis le centre de la vitre) ; demi-largeur = demi-largeur EXTERIEURE la plus etroite de la tranche, mesuree
-- sur la peau (CoquePeau, CoquePeauB, CouturesFonce) du GLB v11 par rayons de l'exterieur vers le centre, aux hauteurs 3 a 30 au-dessus de la rue (le mur rentre vers le haut : c'est la
-- hauteur 30 qui regle), moins 0,6 : aucun mur invisible hors de la peau. Facade bombee aux coins (61 a 85 sur les 25 premiers studs), plate ensuite (85,9), retrecissement au fond.
-- { profondeur de, profondeur a, demi-largeur }
local MASSE_H = 30.0
local MASSE = {
	{ PLAN, 2.5, 61.3 }, { 2.5, 5, 67.7 }, { 5, 7.5, 71.8 }, { 7.5, 10, 75.4 }, { 10, 15, 77.6 }, { 15, 20, 81.2 }, { 20, 30, 83.5 },
	{ 30, 135, 85.2 }, { 135, 142.5, 83.9 }, { 142.5, 150, 80.6 }, { 150, 157.5, 73.7 }, { 157.5, 160.625, 69.9 },
}

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[Z4 14] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local IS = game:GetService("InsertService")
local AS = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
note(("[Z4 14] Mammouth v11 : %s, %s"):format(MODE, DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))
if MODE ~= "POSER" and MODE ~= "RESTAURER" then note("ARRET : MODE doit valoir POSER ou RESTAURER."); return fin() end

local pilote = workspace:FindFirstChild(PILOTE)
if not pilote then note("ARRET : " .. PILOTE .. " absent de Workspace."); return fin() end
local nord = pilote:FindFirstChild(NOM_NORD)
local sud = pilote:FindFirstChild(NOM_SUD)
if not nord then note("ARRET : " .. NOM_NORD .. " absent du pilote (zone4_01 et zone4_02 d'abord)."); return fin() end
if not sud then note("   ATTENTION : " .. NOM_SUD .. " absent : les controles « Rex inchange » et « meme salle que le Rex » sont impossibles.") end
local win = nord:FindFirstChild("Window", true)
if not win or not win:IsA("BasePart") then note("ARRET : le Nord n'a pas de Window (contrat)."); return fin() end
local WP = win.Position
local XC = WP.X
local STREET_Y = WP.Y - 18.037                        -- le dessus de la rue
if math.abs(WP.Z - Z_VITRE) > 0.6 or math.abs(WP.Y - 18.037) > 0.6 then
	note(("ARRET : la vitre du Nord est en %s au lieu de (x, 18,037, +120,375) : le repere du pilote a change, ce script ne sait pas poser ici."):format(tostring(WP)))
	return fin()
end

-- empreinte d'un magasin : nombre de pieces, somme ponderee des positions et tailles, boite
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
local sudAvant = sud and empreinte(sud)
if sudAvant then note(("Rex (Sud) avant : %d pieces, boite %s a %s."):format(sudAvant.n, tostring(sudAvant.sz), tostring(sudAvant.cf.Position))) end

-- contrat du magasin PNJ (src/shared/Contract/Models.luau, lecture seule) : RECURSIF -------------------------------------------------------------------------------------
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
	local wf, shards = m:FindFirstChild("WindowFractured", true), 0
	if wf then for _, s in wf:GetChildren() do if s.Name:match("^Shard_%d%d$") then shards += 1 end end end
	if shards < 30 then bad[#bad + 1] = "Shard=" .. shards end
	local tag, zone = CollectionService:HasTag(m, "NPCStore"), m:GetAttribute("Zone")
	if tag and zone ~= 4 then bad[#bad + 1] = "Zone=" .. tostring(zone) .. " (4 attendu)" end
	return bad, shards, tag, zone
end
do
	local bad, shards, tag, zone = verifContrat(nord)
	note(("contrat du Nord avant : %s ; %d eclats ; tag NPCStore %s%s."):format(#bad == 0 and "complet" or ("ANOMALIES " .. table.concat(bad, " ")), shards, tag and "present" or "absent (gabarit du pilote : normal)", tag and (", Zone " .. tostring(zone)) or ""))
	if #bad > 0 then note("ARRET : le contrat du Nord n'est pas complet, rien n'est ecrit."); return fin() end
end

local function etatNord()
	local mail = nord:FindFirstChild("Maillages")
	if mail then
		return mail:GetAttribute("Version") == "v11" and "Mammouth v11 deja pose" or "maillages d'une autre version (zone4_08 ?)"
	end
	if nord:FindFirstChild("Facade_G") then return "gabarit en Parts (zone4_01 et zone4_02)" end
	return "inconnu"
end
note("etat du Nord : " .. etatNord() .. ".")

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
	if not bk then note("ARRET : aucune sauvegarde zone4_14 non restauree dans ServerStorage/MapBackups."); return fin() end
	local retires, complet = bk:FindFirstChild("Mammouth_ancien_retire"), bk:FindFirstChild("Nord_complet")
	if not retires or not complet then note("ARRET : la sauvegarde " .. bk.Name .. " est incomplete (Mammouth_ancien_retire ou Nord_complet manque)."); return fin() end
	note(("sauvegarde choisie : MapBackups/%s (etat avant : %s ; %d pieces rangees)."):format(bk.Name, tostring(bk:GetAttribute("EtatAvant")), #retires:GetChildren()))
	if DRY_RUN then
		note("[Z4 14] DRY_RUN termine : la restauration remettrait les pieces rangees (a leur OrigParent), SignPart, Floor et Salle de la copie, et retirerait Maillages, Collision_Coque et Mammouth_FX du v11.")
		return fin()
	end
	CS:SetWaypoint("zone4_14 restaurer debut")
	for _, nm in { "Maillages", "Collision_Coque", "Mammouth_FX" } do
		local f = nord:FindFirstChild(nm)
		if f then f:Destroy() end
	end
	for _, nm in REMPLACES do
		local vivant, copie = nord:FindFirstChild(nm), complet:FindFirstChild(nm)
		if vivant and copie then
			vivant:Destroy()
			local c = copie:Clone()
			c.Parent = nord
			restaurerTags(c)
		end
	end
	local n = 0
	for _, p in retires:GetChildren() do
		p:SetAttribute("OrigParent", nil)
		p.Parent = nord
		n += 1
	end
	bk:SetAttribute("Restaure", true)
	CS:SetWaypoint("zone4_14 restaurer fin")
	note(("[Z4 14] RESTAURATION terminee : %d pieces remises, SignPart, Floor et Salle repris de la copie, v11 retire (la sauvegarde reste, marquee Restaure ; Salle_retiree n'est pas rejouee : la Salle vient de la copie)."):format(n))
	if sudAvant then
		note(("   Rex inchange : %s."):format(memeEmpreinte(sudAvant, empreinte(sud)) and "OUI" or "NON, A VERIFIER"))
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
if manque > 0 or #PIECES ~= NB_PIECES then
	note(("ARRET : %d maillage(s) introuvable(s) sur %d attendus (%d), rien n'est ecrit."):format(manque, #PIECES, NB_PIECES))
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

-- 3) les 20 pieces posees en memoire (cf du monde), pas encore dans le Workspace
local function cfPiece(p)
	local cf = CFrame.new(WP) * CFrame.new(p.c)      -- le Nord est le repere de reference ; origine du GLB = centre de la vitre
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
	if p.n:match("_Lueur$") then
		mp.Color = Color3.fromHex(LUEUR_COULEUR)           -- flammes des torches : or terne, jamais l'or vif de l'objet vole (le Neon eclaircit : teinte de base plus sombre)
		mp.Material = Enum.Material.Neon
	else
		mp.Color = Color3.fromHex(p.col)
		mp.Material = Enum.Material.Plastic
	end
	mp:SetAttribute("Role", p.role)
	mp:SetAttribute("Triangles", p.tri)
	pieces[#pieces + 1] = mp
end
local tris = 0
for _, p in PIECES do tris += p.tri end
note(("Mammouth v11 : %d pieces, %d triangles (budget 12 000 dehors / 15 000 dedans ; le CSV donne 10 948 dehors et 54 dedans)."):format(#pieces, tris))

-- 4) ce qui sera retire / remplace
local function compte(root)
	local n = 0
	for _, d in root:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	return n
end
local retires = 0
for _, nm in RETIRER do
	local f = nord:FindFirstChild(nm)
	if f then retires += (f:IsA("BasePart") and 1 or 0) + compte(f) end
end
note(("a ranger dans la sauvegarde : %d pieces (%s) ; remplaces sur place : SignPart, Floor, Salle."):format(retires, table.concat(RETIRER, ", ")))

-- 5) la salle : planches, objets, lanternes, tout sous le plafond (idempotent, meme logique que zone4_08 et zone4_13) ; ce qui sort est RANGE (rangement), jamais detruit
local function ajusteSalle(gab, apply, rangement)
	local salle = gab:FindFirstChild("Salle")
	if not salle then return 0, 0, 0 end
	local ancien = {}
	for i = 1, 3 do
		local p = salle:FindFirstChild("Etagere_Planche_" .. i)
		if p then ancien[#ancien + 1] = p.Position.Y end
	end
	table.sort(ancien)
	local deplaces, rognes, ranges = 0, 0, 0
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
			if apply then
				d.Position = Vector3.new(pos.X, 19.5, pos.Z)
				if RECOLORER_LANTERNES then d.Color = Color3.fromHex(LANTERNE_COULEUR) end
			end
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
		if d.Parent == nil or d.Parent ~= salle then continue end
		local top = d.Position.Y + d.Size.Y / 2
		local bas = d.Position.Y - d.Size.Y / 2
		if d.Name:match("^Lanterne") then continue end
		if top > PLAFOND + 0.001 then
			if bas >= PLAFOND - 0.2 then
				ranges += 1
				if apply and rangement then
					d:SetAttribute("OrigParent", gab.Name .. ".Salle")
					d.Parent = rangement
				end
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
	return deplaces, rognes, ranges
end
do
	local a, b, c = ajusteSalle(nord, false, nil)
	note(("Salle du Nord sous le plafond de 23,85 : %d pieces a deplacer, %d a rogner, %d a ranger."):format(a, b, c))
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

-- geometrie exacte des maillages (EditableMesh) : sommets en repere du monde et triangles (avec leur boite, pour ecarter vite). Si l'API est refusee (reglage « Allow mesh & image APIs »),
-- les controles retombent sur les boites et le disent ; le controle exact de reference reste celui de Blender (3 640 rayons, 0 arrete, journal de la v11).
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
	-- boite de chaque triangle (min x, y, z, max x, y, z), pour ne tester que les triangles proches du segment (l'os en compte 4 878)
	local bb = {}
	for i, tr in res.t do
		local a, b, c = w[tr[1]], w[tr[2]], w[tr[3]]
		bb[i] = {
			math.min(a.X, b.X, c.X), math.min(a.Y, b.Y, c.Y), math.min(a.Z, b.Z, c.Z),
			math.max(a.X, b.X, c.X), math.max(a.Y, b.Y, c.Y), math.max(a.Z, b.Z, c.Z),
		}
	end
	local g = { v = w, t = res.t, bb = bb }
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

-- mesure de la salle sur les pieces de collision d'un magasin (faces interieures), sans rayon : largeur, profondeur (du plan avant de la salle a la face du fond), hauteur sous plafond.
local function mesureCollision(m, sens, wz)
	local cc = m:FindFirstChild("Collision_Coque")
	local fl = m:FindFirstChild("Floor")
	if not cc or not fl then return nil end
	local g, d, fo, dalle = cc:FindFirstChild("Mur_Flanc_G"), cc:FindFirstChild("Mur_Flanc_D"), cc:FindFirstChild("Mur_Fond"), cc:FindFirstChild("Mur_Dalle_Plafond")
	if not (g and d and fo and dalle) then return nil end
	local solTop = fl.Position.Y + fl.Size.Y / 2
	local larg = (d.Position.X - d.Size.X / 2) - (g.Position.X + g.Size.X / 2)
	local faceFond = fo.Position.Z - sens * fo.Size.Z / 2
	local prof = (faceFond - (wz + sens * 1.125)) * sens
	local plaf = dalle.Position.Y - dalle.Size.Y / 2
	return { larg = larg, prof = prof, plaf = plaf, haut = plaf - solTop, sol = solTop, floorL = fl.Size.X, floorP = fl.Size.Z }
end

local function controles(listePieces, ecrit)
	note("-- controles --")
	-- 6a. Rex inchange (en ecriture : compare a l'empreinte d'avant ; a blanc : rien ne bouge)
	if sud and sudAvant then
		local apres = empreinte(sud)
		note(("6a. Rex inchange : %s (%d pieces avant, %d apres ; boite %s avant, %s apres)."):format(
			memeEmpreinte(sudAvant, apres) and "OUI" or "NON, A VERIFIER", sudAvant.n, apres.n, tostring(sudAvant.sz), tostring(apres.sz)))
	end
	-- 6b. rayons de la rue vers la vitre : 7 origines x 6 profondeurs x (6 x 3) cibles = 756 rayons ; yeux a 5,4 ; la rue et le trottoir d'en face (le Nord regarde vers -z)
	local excl = {}
	for _, d in nord:GetDescendants() do if d:IsA("BasePart") then excl[#excl + 1] = d end end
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
			local zz = oz                                     -- le Nord : on tire depuis la chaussee ET le trottoir d'en face (z de -60 a 100, la vitre est a 120,375)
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
								for ti, tr in G.g.t do
									local b = G.g.bb[ti]
									if b[1] <= seg1.X and b[4] >= seg0.X and b[2] <= seg1.Y and b[5] >= seg0.Y and b[3] <= seg1.Z and b[6] >= seg0.Z
										and coupeTriangle(o, u, G.g.v[tr[1]], G.g.v[tr[2]], G.g.v[tr[3]], len) then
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
		note(("6b. rayons de la rue vers la vitre : %d lances (maillage exact, triangle par triangle), %d arretes par le decor, %d arretes par le Mammouth %s (attendu 0 et 0)."):format(
			total, stopMonde, stopMaillage, #noms > 0 and ("(premiers : " .. table.concat(noms, " ; ") .. ")") or ""))
	else
		note(("6b. rayons de la rue vers la vitre : %d lances, %d arretes par le decor %s ; les maillages du Mammouth n'ont pas pu etre lus (%s) : controle exact des rayons NON FAIT ici, voir Blender (3 640 rayons, 0 arrete, journal de la v11)."):format(
			total, stopMonde, #noms > 0 and ("(premiers : " .. table.concat(noms, " ; ") .. ")") or "", tostring(meshErr)))
	end
	-- 6c. 12 studs libres devant la vitre : sommets du Mammouth dans le volume (x +-38,5 ; 1,04 a 35,04 au-dessus de la rue ; 12 studs devant, vers la rue = -z) et autres pieces du pilote.
	-- Tolerance de 0,02 stud en bas ET en haut (precision des sommets d'un maillage publie) : un sommet pose sur l'appui ou sur le linteau de la vitre n'est pas « devant » (v11 : 21 sommets exactement
	-- sur le bord haut 35,037 de la vitre, dans le plan de la facade, dont ceux de la peau et de la salle ; v17b : 1 sommet a +0,0004 de l'appui).
	local dedans = 0
	local vMin, vMax = Vector3.new(XC - 38.485, STREET_Y + 1.037 + 0.02, WP.Z - 12), Vector3.new(XC + 38.485, STREET_Y + 35.037 - 0.02, WP.Z)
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
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(XC, STREET_Y + 17.65, WP.Z - 6.5), Vector3.new(76.6, 34.7, 11.8), op) do
		local a = p
		while a.Parent and a.Parent ~= pilote do a = a.Parent end
		local okSkip = (a.Name == "Sol" or a.Name == "Rue" or a.Name == "Trajets" or a.Name == "Figurants" or a.Name == "Passants")
		if not okSkip and p.Transparency < 0.95 then autres[#autres + 1] = p:GetFullName() end
	end
	note(("6c. 12 studs devant la vitre : %s ; %d autre(s) piece(s) du pilote %s."):format(
		exact and (dedans .. " sommet(s) du Mammouth dedans (attendu 0)") or "sommets non lisibles ici (Blender : 0 sommet)", #autres, table.concat(autres, " ; ", 1, math.min(#autres, 5))))
	-- 6c bis (a part) : sommets des autres pieces DANS la salle (volume libre, marge 0,05 des murs, 0,5 du sol, plafond a 23,4), hors CoqueInterieur. Blender en annonce 6 (ENV_Z4_Mammoth_Os, os du pied
	-- de facade, 0,1 a 0,6 stud dans les coins avant, |x| 41,6 a 45,2, 1,5 de haut) : tolere, a juger a l'oeil (ShelfSlot de coin).
	if exact then
		local parPiece, n = {}, 0
		for _, G in geos do
			if not G.nom:match("_CoqueInterieur$") then
				for _, p in G.g.v do
					if p.X > XC - 56.2 and p.X < XC + 56.2 and p.Z > WP.Z + 1.2 and p.Z < WP.Z + 158.5 and p.Y > STREET_Y + 0.5 and p.Y < STREET_Y + 23.35 then
						parPiece[G.nom] = (parPiece[G.nom] or 0) + 1
						n += 1
					end
				end
			end
		end
		local l = {}
		for k, v in parPiece do l[#l + 1] = ("%s %d"):format(k, v) end
		table.sort(l)
		note(("6c bis. sommets d'autres pieces dans le volume libre de la salle : %d %s (Blender : 6 sommets de ENV_Z4_Mammoth_Os, 0,1 a 0,6 stud dans les coins avant, toleres)."):format(n, #l > 0 and ("(" .. table.concat(l, ", ") .. ")") or ""))
	else
		note("6c bis. sommets dans la salle : non lisibles ici (Blender : 6 sommets de ENV_Z4_Mammoth_Os dans les coins avant, 0,1 a 0,6 stud).")
	end
	-- 6d. croisement avec le Rex (le Sud est de l'autre cote de la rue : z negatif) : boites des pieces du Mammouth contre chaque piece du Sud ; les defenses finissent a z 54,7 (la chaussee finit a z 64,
	-- le bec du Rex a z -28,7) ; plus bas sommet au-dessus de la chaussee (|z| < 64) : le tube est a 55 de haut au minimum ailleurs, 72 au-dessus de la chaussee (joueur 5, camion 12).
	local croise = {}
	local boitesM = {}
	for _, mp in listePieces do
		local mn, mx = aabb(mp.CFrame, mp.Size)
		boitesM[#boitesM + 1] = { mn = mn, mx = mx, nom = mp.Name, mp = mp }
	end
	if sud then
		for _, d in sud:GetDescendants() do
			if d:IsA("BasePart") then
				local mn, mx = aabb(d.CFrame, d.Size)
				for _, B in boitesM do
					if boitesSeCoupent(mn, mx, B.mn, B.mx, 0.05) then croise[#croise + 1] = B.nom .. " <> " .. d:GetFullName() end
				end
			end
		end
	end
	local zLo, zHi = math.huge, -math.huge
	for _, B in boitesM do
		zLo = math.min(zLo, B.mn.Z)
		zHi = math.max(zHi, B.mx.Z)
	end
	local bas, basNom = math.huge, nil
	if exact then
		for _, G in geos do
			for _, p in G.g.v do
				if p.Z < 64 and p.Y - STREET_Y < bas then bas = p.Y - STREET_Y; basNom = G.nom end
			end
		end
	end
	note(("6d. croisement avec le Rex : %d boite(s) qui se coupent %s (attendu 0) ; boite du Mammouth entre z %.1f et %.1f (defenses attendues a z 54,7 environ, du cote de la rue ou la chaussee finit a 64) ; plus bas sommet au-dessus de la chaussee : %s (attendu 55 ou plus)."):format(
		#croise, table.concat(croise, " ; ", 1, math.min(#croise, 4)), zLo, zHi, exact and ("%.1f (%s)"):format(bas, tostring(basNom)) or "non lisible ici (Blender : 55)"))
	-- 6e. chevauchement avec Canyon_Devant_* et Cycas_* : boite d'abord, puis sommets du Mammouth dans la piece (boite orientee de l'autre). A part, a titre d'information : Mare, Volcan, Canyon_Fond_*
	-- (conflits connus de la v4 a v6 : le volcan recouvre le flanc droit, a deplacer derriere le mur du nord ; la mare est surplombee a 76 de haut).
	local cibles, infos = {}, {}
	for _, d in pilote:GetDescendants() do
		if d:IsA("BasePart") and d:FindFirstAncestor(NOM_NORD) == nil then
			local a, hit, info = d, false, false
			while a and a ~= pilote do
				if a.Name:match("^Canyon_Devant_") or a.Name:match("^Cycas_") then hit = true break end
				if a.Name:match("^Mare") or a.Name:match("^Volcan") or a.Name:match("^Canyon_Fond_") then info = true break end
				a = a.Parent
			end
			if hit then cibles[#cibles + 1] = d elseif info then infos[#infos + 1] = d end
		end
	end
	local function chevauche(liste)
		local chev = {}
		for _, c in liste do
			local mn, mx = aabb(c.CFrame, c.Size)
			for _, B in boitesM do
				if B.nom ~= "ENV_Z4_Mammoth_CoqueInterieur" and boitesSeCoupent(mn, mx, B.mn, B.mx, 0.05) then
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
					end
				end
			end
		end
		return chev
	end
	local chev, chevInfo = chevauche(cibles), chevauche(infos)
	note(("6e. chevauchement avec Canyon_Devant_* et Cycas_* : %d piece(s) du decor a controler, %d chevauchement(s) %s (attendu 0)."):format(#cibles, #chev, table.concat(chev, " ; ", 1, math.min(#chev, 4))))
	note(("6e bis (information). Mare, Volcan, Canyon_Fond_* : %d piece(s), %d chevauchement(s) %s (le volcan est a deplacer derriere le mur du nord, hors de cette tache)."):format(#infos, #chevInfo, table.concat(chevInfo, " ; ", 1, math.min(#chevInfo, 4))))
	-- 6f. comptes
	local scripts, highlights, lights, emitters = 0, 0, 0, 0
	for _, d in nord:GetDescendants() do
		if d:IsA("LuaSourceContainer") then scripts += 1 end
		if d:IsA("Highlight") then highlights += 1 end
		if d:IsA("PointLight") then lights += 1 end
		if d:IsA("ParticleEmitter") then emitters += 1 end
	end
	local pl = 0
	for _, d in pilote:GetDescendants() do if d:IsA("PointLight") then pl += 1 end end
	note(("6f. Nord : %d script, %d Highlight, %d PointLight, %d ParticleEmitter ; pilote entier : %d PointLight%s."):format(
		scripts, highlights, lights, emitters, pl, ecrit and "" or (" (avant la pose des torches : +%d si AVEC_LUMIERES_TORCHES)"):format(AVEC_LUMIERES_TORCHES and 2 or 0)))
	-- 6g. la salle : interieur libre mesure sur les Collision_Coque et le Floor (et par rayons sur Collision_Coque seule, qui est CanQuery vrai) ; reference 112,5 x 157,5 x 23,4, plafond 23,85,
	-- vitre 77 x 34 au meme endroit que celle du Rex (au sens pres : le Nord regarde vers -z, le Sud vers +z)
	local fl = nord:FindFirstChild("Floor")
	local m = ecrit and mesureCollision(nord, 1, WP.Z) or nil
	local prevu = false
	if not m then
		-- a blanc : valeurs prevues par le script (Floor 112,5 x 157,5, murs de MURS), le Floor reel est lu pour dire l'ecart actuel
		prevu = true
		m = { larg = (DEMI + 0) * 2, prof = Y_SALLE1 - Y_SALLE0, plaf = PLAF0, haut = PLAF0 - (fl.Position.Y + fl.Size.Y / 2), sol = fl.Position.Y + fl.Size.Y / 2, floorL = 112.5, floorP = FLOOR_PROF }
		note(("6g. (prevu, rien n'est pose) Floor actuel %.1f x %.1f -> %.1f x %.1f apres la pose."):format(fl.Size.X, fl.Size.Z, 112.5, FLOOR_PROF))
	end
	local ecarts = {}
	local function verifie(nom, v, ref, tol)
		if v == nil then return end
		if math.abs(v - ref) > (tol or 0.5) then ecarts[#ecarts + 1] = ("%s %.3f au lieu de %s (ecart %+.3f)"):format(nom, v, ref, v - ref) end
	end
	verifie("largeur libre", m.larg, 112.5)
	verifie("profondeur", m.prof, 157.5)
	verifie("hauteur sous plafond", m.haut, 23.4)
	verifie("sous-face du plafond", m.plaf, 23.85, 0.05)
	verifie("Floor largeur", m.floorL, 112.5)
	verifie("Floor profondeur", m.floorP, 157.5)
	verifie("vitre largeur", win.Size.X, 77, 0.1)
	verifie("vitre hauteur", win.Size.Y, 34, 0.1)
	verifie("bas de la vitre au-dessus de la rue", win.Position.Y - win.Size.Y / 2 - STREET_Y, 1.037, 0.05)
	local swin = sud and sud:FindFirstChild("Window")
	local comp = "Rex non lu"
	if swin and swin:IsA("BasePart") then
		local dS = (swin.Size - win.Size).Magnitude
		local dY = math.abs(swin.Position.Y - win.Position.Y)
		local dZ = math.abs(math.abs(swin.Position.Z) - math.abs(win.Position.Z))
		local dX = math.abs(swin.Position.X - win.Position.X)
		comp = ("vitre comme celle du Rex : ecarts taille %.3f, hauteur %.3f, distance a l'axe %.3f, x %.3f"):format(dS, dY, dZ, dX)
		if dS > 0.05 or dY > 0.05 or dZ > 0.05 or dX > 0.05 then ecarts[#ecarts + 1] = "vitre differente de celle du Rex (" .. comp .. ")" end
		local ms = mesureCollision(sud, -1, swin.Position.Z)
		if ms then
			comp ..= (" ; salle du Rex pose : %.3f x %.3f x %.3f (ecart de largeur %+.3f, profondeur %+.3f, hauteur %+.3f)"):format(ms.larg, ms.prof, ms.haut, m.larg - ms.larg, m.prof - ms.prof, m.haut - ms.haut)
			if math.abs(m.larg - ms.larg) > 0.5 or math.abs(m.prof - ms.prof) > 0.5 or math.abs(m.haut - ms.haut) > 0.5 then ecarts[#ecarts + 1] = "salle differente de celle du Rex" end
		end
	end
	local rayons = ""
	if ecrit then
		local cc = nord:FindFirstChild("Collision_Coque")
		local rpi = RaycastParams.new()
		rpi.FilterType = Enum.RaycastFilterType.Include
		rpi.FilterDescendantsInstances = { cc }
		local lg, ld, pf, pa, n, rate = {}, {}, {}, {}, 0, 0
		for _, f in { 0.25, 0.5, 0.75 } do
			for _, h in { 5, 12 } do
				local o = Vector3.new(XC, m.sol + h, WP.Z + 1.125 + FLOOR_PROF * f)
				local g1, d1, f1, u1 = workspace:Raycast(o, Vector3.new(-200, 0, 0), rpi), workspace:Raycast(o, Vector3.new(200, 0, 0), rpi), workspace:Raycast(o, Vector3.new(0, 0, 400), rpi), workspace:Raycast(o, Vector3.new(0, 200, 0), rpi)
				n += 4
				if g1 and d1 then lg[#lg + 1] = d1.Position.X - g1.Position.X else rate += 1 end
				if f1 then pf[#pf + 1] = f1.Position.Z - (WP.Z + 1.125) else rate += 1 end
				if u1 then pa[#pa + 1] = u1.Position.Y - m.sol else rate += 1 end
			end
		end
		local function mm(t) if #t == 0 then return "-" end local a, b = t[1], t[1] for _, v in t do a = math.min(a, v); b = math.max(b, v) end return ("%.3f a %.3f"):format(a, b) end
		rayons = (" ; rayons sur Collision_Coque (%d lances, %d sans arret, attendu 0) : largeur %s, profondeur %s, hauteur sous plafond %s"):format(n, rate, mm(lg), mm(pf), mm(pa))
		if rate > 0 then ecarts[#ecarts + 1] = rate .. " rayon(s) de salle sans arret (Collision_Coque pas CanQuery ?)" end
	end
	note(("6g. salle %s : largeur libre %.3f, profondeur %.3f, sous-face du plafond a y %.3f (%.3f au-dessus du sol), Floor %.1f x %.1f%s ; vitre %.2f x %.2f ; %s."):format(
		prevu and "(prevue)" or "(mesuree sur les pieces de collision)", m.larg, m.prof, m.plaf, m.haut, m.floorL, m.floorP, rayons, win.Size.X, win.Size.Y, comp))
	note(("6g. => salle du Mammouth CONFORME : %s (reference 112,5 x 157,5 x 23,4, plafond 23,85, vitre 77 x 34 ; tolerance 0,5)%s"):format(#ecarts == 0 and "OUI" or "NON", #ecarts == 0 and "" or (" : " .. table.concat(ecarts, " ; "))))
end

if DRY_RUN then
	controles(pieces, false)
	for _, mp in pieces do mp:Destroy() end
	note(("[Z4 14] DRY_RUN termine : rien n'a ete ecrit (%d pieces a ranger, %d maillages a poser, collisions : %d murs + %d boites Masse, 2 torches)."):format(retires, NB_PIECES, #MURS, #MASSE * 2))
	return fin()
end

-- ECRITURE ---------------------------------------------------------------------------------------------------------------------------------------------------------------
CS:SetWaypoint("zone4_14 debut")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local base = ("%s_%s"):format(DATE, NOM_SAUVEGARDE)
local nmB, kB = base, 1
while mb:FindFirstChild(nmB) do kB += 1; nmB = base .. "_" .. kB end
local bk = Instance.new("Folder")
bk.Name = nmB
bk:SetAttribute("Etape", STEP)
bk:SetAttribute("Horodatage", os.time())
bk:SetAttribute("EtatAvant", etatNord())
local complet = nord:Clone()
complet.Name = "Nord_complet"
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
rangement.Name = "Mammouth_ancien_retire"
rangement.Parent = bk
local rangementSalle = Instance.new("Folder")
rangementSalle.Name = "Salle_retiree"
rangementSalle.Parent = bk
bk.Parent = mb
note(("sauvegarde : MapBackups/%s (copie complete du Nord : %d descendants, %d objets dont les tags ont ete retires de la copie)."):format(nmB, #complet:GetDescendants(), nTags))

local rangees = 0
for _, nm in RETIRER do
	local f = nord:FindFirstChild(nm)
	if f then
		f:SetAttribute("OrigParent", NOM_NORD)
		f.Parent = rangement; rangees += 1        -- deplace, jamais detruit
	end
end

-- maillages
local dossier = Instance.new("Folder")
dossier.Name = "Maillages"
dossier:SetAttribute("Version", "v11")
for _, mp in pieces do mp.Parent = dossier end
dossier.Parent = nord

-- enseigne : le SignPart (contrat) reste, invisible
local sp = nord:FindFirstChild("SignPart")
sp.Position = Vector3.new(sp.Position.X, STREET_Y + ENSEIGNE_Y, sp.Position.Z)
sp.Transparency = 1
sp.CanCollide = false
sp.CastShadow = false
for _, d in sp:GetDescendants() do
	if d:IsA("SurfaceGui") or d:IsA("Decal") or d:IsA("Texture") then d:Destroy() end      -- plus de texte ni d'image sur l'enseigne (la copie de la sauvegarde les garde)
end

-- sol : profondeur de reference, les attachements (ShelfSlot, GuardSpawn) gardent leur place dans le monde
local fl = nord:FindFirstChild("Floor")
local sens = (fl.Position.Z >= 0) and 1 or -1
local monde = {}
for _, a in fl:GetChildren() do
	if a:IsA("Attachment") then monde[a] = a.WorldCFrame end
end
fl.Size = Vector3.new(112.5, fl.Size.Y, FLOOR_PROF)
fl.Position = Vector3.new(XC, fl.Position.Y, sens * (Z_VITRE + 1.125 + FLOOR_PROF / 2))
for a, wcf in monde do a.WorldCFrame = wcf end
local d1, d2, d3 = ajusteSalle(nord, true, rangementSalle)
note(("Nord : %d pieces rangees, %d maillages poses, SignPart a %d au-dessus de la rue (invisible), Floor %.1f de profondeur, salle : %d deplacees, %d rognees, %d rangees dans Salle_retiree."):format(
	rangees, NB_PIECES, ENSEIGNE_Y, FLOOR_PROF, d1, d2, d3))

-- collisions (calque sur zone4_09 / zone4_13, Nord seulement) ; la profondeur y va vers +z
local function boite(parent, nom, cx, cy, cz, sx, sy, sz)
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = Vector3.new(sx, sy, sz)
	p.Position = Vector3.new(cx, cy, cz)
	p.Transparency = 1
	p.CanCollide = true
	p.CanQuery = COLLISION_CAN_QUERY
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
	boite(coll, "Mur_" .. nom, XC + (x0 + x1) / 2, STREET_Y + (z0 + z1) / 2, WP.Z + (y0 + y1) / 2, x1 - x0, z1 - z0, y1 - y0)
end
for k, b in MASSE do
	local d0, d1b, demi = b[1], b[2], b[3]
	for _, cote in { -1, 1 } do
		local xa = DEMI + E
		boite(coll, ("Masse_%02d_%s"):format(k, cote < 0 and "G" or "D"), XC + cote * (xa + demi) / 2, STREET_Y + MASSE_H / 2, WP.Z + (d0 + d1b) / 2, demi - xa, MASSE_H, d1b - d0)
	end
end
coll.Parent = nord
note(("collisions : %d pieces invisibles, CanQuery %s (%d murs de salle et de facade, %d boites Masse en %d tranches suivant le flanc de la hutte)."):format(#coll:GetChildren(), tostring(COLLISION_CAN_QUERY), #MURS, #MASSE * 2, #MASSE))

-- torches : un ParticleEmitter natif et un PointLight chaud par torche, sur la flamme de la piece Lueur (aucun script)
local fx = Instance.new("Folder")
fx.Name = "Mammouth_FX"
for _, cote in { { "G", 1 }, { "D", -1 } } do
	local rel = Vector3.new(cote[2] * TORCHE_X, TORCHE_Y, TORCHE_Z)         -- relatif a la vitre, repere Nord (G = x +64, D = x -64, comme points_accroche_magasins_z4.json)
	local pos = WP + rel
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
fx.Parent = nord

controles(pieces, true)
CS:SetWaypoint("zone4_14 fin")
note(("[Z4 14] ECRITURE terminee : %d maillages (%d triangles), %d pieces rangees dans %s ; tailles hors tolerance : %d. Lancer ensuite zone4_07_repasse.luau (les maillages ne repondent plus aux rayons : CAN_QUERY = %s ; Collision_Coque : %s) puis les captures. Retour en arriere : MODE = \"RESTAURER\"."):format(
	#PIECES, tris, rangees, nmB, mism, tostring(CAN_QUERY), tostring(COLLISION_CAN_QUERY)))  -- 10/12 : le nombre de maillages manquait (plantage du format)
return fin()

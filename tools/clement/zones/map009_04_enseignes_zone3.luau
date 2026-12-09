--!nocheck
-- MAP-009, script 04 : zone 3 (Noel), les textes d'enseigne deviennent des symboles en relief (map-zones, 08/12). A lancer en Edit dans le DEV, SANS Play,
-- par l'executant Studio. Demande de Clement (08/12) : « retirer aussi les textes au-dessus des boutiques, ou alors faire quelque chose pour que ca fasse moins IA slope ».
-- Solution recommandee (une seule) : on retire le texte (le SurfaceGui), on garde la plaque d'enseigne SignPart (contrat) et les affiches, et on pose a leur place
-- un symbole en relief fait de Parts, sans aucune lettre, dans la DA de la zone 1 (briques a tenons : Plastic + MaterialVariant « Studs », couleurs saturees, or du decor #C39443) :
--   SANTA'S WORKSHOP  -> un cadeau (boite rouge, ruban creme, noeud or)            sur la plaque verte de l'atelier
--   NORTH POLE POST   -> une enveloppe (marine, rabat creme, cachet rouge)           sur la plaque creme de la poste
--   WISH LIST         -> une etoile or sur pastille creme                             sur l'affiche rouge de l'atelier
--   TOYS              -> trois cubes rouge, bleu et vert sur pastille creme           sur l'affiche de l'atelier
--   AIR MAIL          -> des bandes obliques rouges et marine (bord de courrier aerien) sur pastille creme, affiche de la poste
--   STAMPS            -> un timbre (cadre rouge, creme, medaillon marine) sur pastille   affiche de la poste
--   ICE RINK          -> un flocon bleu glace sur le portique de la patinoire
-- Les textes interieurs (Int_Pancarte*, derriere la vitre, invisibles) ne sont pas touches. Tout texte inconnu est liste, jamais retire.
-- La zone 1 (KIOSK, MINI MART, validees le 01/12) et la zone 2 ne sont pas touchees.
-- Aucun Script, aucun Highlight, aucun tag. Les symboles sont ranges dans Workspace/_PROTO_ZONE3_NOEL/Z3_Symboles (un dossier par magasin) : rien n'est ajoute aux modeles du contrat.
-- Sauvegarde : ServerStorage/MapBackups/2026-12-08_MAP009_enseignes_zone3 (le pilote entier). Un second lancement ne fait rien (attribut MAP009_Z3_SYMBOLES).
local DEV_PLACE_ID = 131580149465482
local PILOTE = "_PROTO_ZONE3_NOEL"
local DATE = "2026-12-08"
local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP009 04] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local pilote = workspace:FindFirstChild(PILOTE)
if not (pilote and pilote:FindFirstChild("GAB_Magasin_Nord") and pilote:FindFirstChild("GAB_Magasin_Sud")) then
	note("[MAP009 04] ARRET : pilote de la zone 3 (ou ses deux magasins GAB_) introuvable. Rien n'a ete touche.")
	return fin()
end
if pilote:GetAttribute("MAP009_Z3_SYMBOLES") then
	note("[MAP009 04] deja fait (attribut MAP009_Z3_SYMBOLES) : rien a faire.")
	return fin()
end
local CS = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local MS = game:GetService("MaterialService")
CS:SetWaypoint("map009_04 debut")
local STUDS_OK = MS:FindFirstChild("Studs") ~= nil

local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = DATE .. "_MAP009_enseignes_zone3"
local nm, kk = bname, 1
while mb:FindFirstChild(nm) do kk += 1; nm = bname .. "_" .. kk end
local bk = pilote:Clone(); bk.Name = nm; bk.Parent = mb
note(("[MAP009 04] sauvegarde : MapBackups/%s (%d descendants)."):format(nm, #bk:GetDescendants()))

-- ---------------------------------------------------------------- aides
local function hex(h) return Color3.fromHex(h) end
local CREAM, RED, DRED, NAVY, GOLD, GREEN, BLUE, ICE = "F1E9D2", "C8362C", "A82820", "1E3F8A", "C39443", "2FA36B", "2F6FB5", "BFE3F5"
local nParts = 0
-- piece dans le repere F de la surface (Z sortant) : w x h x d, centre (x, y), dos a z = layer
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
-- repere de la surface : Z sortant, Y vers le haut, X vers la droite vue de face
local function faceFrame(part, face, off)
	local n = part.CFrame:VectorToWorldSpace(Vector3.FromNormalId(face))
	local half = (face == Enum.NormalId.Front or face == Enum.NormalId.Back) and part.Size.Z / 2 or part.Size.X / 2
	local up = Vector3.yAxis
	local right = up:Cross(n)
	return CFrame.fromMatrix(part.Position + n * (half + off), right, up, n)
end

-- ---------------------------------------------------------------- symboles (s = echelle)
local SYM = {}
SYM.gift = function(par, F, s)
	pc(par, F, "Cadeau_Corps", 8.2 * s, 5.2 * s, 0.5 * s, 0, -1.3 * s, 0, RED)
	pc(par, F, "Cadeau_Couvercle", 9.0 * s, 1.5 * s, 0.6 * s, 0, 1.95 * s, 0, DRED)
	pc(par, F, "Cadeau_RubanV", 1.5 * s, 6.9 * s, 0.8 * s, 0, 0.3 * s, 0, CREAM)
	pc(par, F, "Cadeau_RubanH", 8.2 * s, 1.1 * s, 0.7 * s, 0, -1.3 * s, 0, CREAM)
	pc(par, F, "Cadeau_NoeudG", 2.3 * s, 2.3 * s, 0.6 * s, -1.7 * s, 3.5 * s, 0, GOLD, 45)
	pc(par, F, "Cadeau_NoeudD", 2.3 * s, 2.3 * s, 0.6 * s, 1.7 * s, 3.5 * s, 0, GOLD, 45)
	pc(par, F, "Cadeau_Noeud", 1.2 * s, 1.2 * s, 0.9 * s, 0, 3.2 * s, 0, CREAM)
end
SYM.envelope = function(par, F, s)
	pc(par, F, "Enveloppe_Corps", 10.0 * s, 6.4 * s, 0.5 * s, 0, -0.4 * s, 0, NAVY)
	pc(par, F, "Enveloppe_RabatG", 5.83 * s, 0.45 * s, 0.7 * s, -2.5 * s, 1.3 * s, 0, CREAM, -31)
	pc(par, F, "Enveloppe_RabatD", 5.83 * s, 0.45 * s, 0.7 * s, 2.5 * s, 1.3 * s, 0, CREAM, 31)
	pc(par, F, "Enveloppe_Cachet", 1.9 * s, 1.9 * s, 0.9 * s, 0, -0.2 * s, 0, RED, 0, true)
end
SYM.star = function(par, F, s)
	pc(par, F, "Etoile_Plaque", 5.2 * s, 5.2 * s, 0.3 * s, 0, 0, 0, CREAM, 0, true)
	for i, a in { 0, 90, 45, 135 } do pc(par, F, "Etoile_Branche" .. i, 4.2 * s, 0.9 * s, (0.45 + i * 0.03) * s, 0, 0, 0.3 * s, GOLD, a) end
	pc(par, F, "Etoile_Coeur", 1.3 * s, 1.3 * s, 0.75 * s, 0, 0, 0.3 * s, RED, 0, true)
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
local KIND = {
	["SANTA'S WORKSHOP"] = { "gift", 1.0 }, ["NORTH POLE POST"] = { "envelope", 1.0 },
	["WISH LIST"] = { "star", 0.9 }, ["TOYS"] = { "blocks", 0.9 }, ["AIR MAIL"] = { "airmail", 0.9 }, ["STAMPS"] = { "stamp", 0.9 },
	["ICE RINK"] = { "snowflake", 1.0 },
}

-- ---------------------------------------------------------------- balayage des textes
local symRoot = Instance.new("Folder")
symRoot.Name = "Z3_Symboles"
symRoot.Parent = pilote
local done, kept, unknown = {}, {}, {}
for _, g in pilote:GetDescendants() do
	if g:IsA("SurfaceGui") and g.Parent and g.Parent:IsA("BasePart") then
		local host = g.Parent
		local label
		for _, c in g:GetChildren() do if c:IsA("TextLabel") then label = c break end end
		if label then
			local inInterior = false
			for _, a in { "Interior", "Z3_Interieurs" } do
				if host:FindFirstAncestor(a) then inInterior = true end
			end
			local txt = string.upper(label.Text)
			if inInterior then
				kept[#kept + 1] = ("%s = « %s » (interieur, derriere la vitre : laisse)"):format(host:GetFullName(), label.Text)
			elseif KIND[txt] then
				local kind, s = KIND[txt][1], KIND[txt][2]
				local owner = host:FindFirstAncestor("GAB_Magasin_Nord") and "Nord" or host:FindFirstAncestor("GAB_Magasin_Sud") and "Sud" or "Patinoire"
				local f = symRoot:FindFirstChild(owner)
				if not f then f = Instance.new("Folder"); f.Name = owner; f.Parent = symRoot end
				local sub = Instance.new("Folder")
				sub.Name = host.Name .. "_" .. kind
				sub.Parent = f
				local F = faceFrame(host, g.Face, 0.03)
				local small = math.min(host.Size.X, host.Size.Y, host.Size.Z)
				local scale = s
				-- sur une affiche (6,5 de haut) le symbole tient dans la pastille de 4,7 ; sur une enseigne (12 de haut) a l'echelle 1
				if host.Name:match("^Aff_Bande") then scale = 0.8 end
				SYM[kind](sub, F, scale)
				done[#done + 1] = ("%s « %s » -> %s (%s)"):format(host:GetFullName():gsub("^Workspace%.", ""), label.Text, kind, tostring(g.Face))
				g:Destroy()
			else
				unknown[#unknown + 1] = ("%s = « %s »"):format(host:GetFullName(), label.Text)
			end
		end
	end
end
note(("[MAP009 04] %d texte(s) remplace(s) par un symbole :"):format(#done))
for _, l in done do note("   " .. l) end
note(("   %d texte(s) laisse(s) (interieur) : %s"):format(#kept, #kept > 0 and table.concat(kept, " ; ", 1, math.min(5, #kept)) or "aucun"))
note(("   %d texte(s) inconnu(s) non touche(s) : %s"):format(#unknown, #unknown > 0 and table.concat(unknown, " ; ") or "aucun"))

-- ---------------------------------------------------------------- controles
local nScript, nHl, nText = 0, 0, 0
for _, d in pilote:GetDescendants() do
	if d:IsA("LuaSourceContainer") then nScript += 1 end
	if d:IsA("Highlight") then nHl += 1 end
end
for _, st in { pilote.GAB_Magasin_Nord, pilote.GAB_Magasin_Sud } do
	for _, d in st:GetDescendants() do
		if d:IsA("TextLabel") and not d:FindFirstAncestor("Interior") then nText += 1 end
	end
end
local sp = { pilote.GAB_Magasin_Nord:FindFirstChild("SignPart"), pilote.GAB_Magasin_Sud:FindFirstChild("SignPart") }
note(("   controle : %d piece(s) de symbole posee(s) ; textes restants sur les facades et enseignes : %d (0 attendu) ; SignPart presents : %s ; scripts %d, Highlight %d."):format(nParts, nText, tostring(sp[1] ~= nil and sp[2] ~= nil), nScript, nHl))
pilote:SetAttribute("MAP009_Z3_SYMBOLES", true)
CS:SetWaypoint("map009_04 fin")
return fin()

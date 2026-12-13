--!nocheck
-- MAP-036 (13/12), etape 5 du lot (juste AVANT map036_hub.luau) : ELARGIR LE NIGHTWALL pour couvrir la porte elargie du hub (ouverture |z| < 72,2) avec 2 studs de marge de chaque cote.
-- Mesures du DEV (13/12, lecture seule) : Map/Entry/NightWall = Model, pivot (27 ; -24,2 ; 0), attribut RiseHeight 24, 69 enfants (175 descendants, dont Barricade = 94 pieces) ; au repos il est sous le sol ;
-- planches Slat_01 a _11 de 1,8 x 2 x 126,2 (z), montants Post_1 / Post_2 a z +-63,8 (2,8 x 22 x 1,4), Hazard_1 a _43, SignPanel_*, SignBorder_*, WarningLight_* ; largeur totale = 129 (|z| <= 64,5).
-- Map/Entry/NightWallSlot = la fente au sol (SlotPlate 2,8 x 0,03 x 129 a x 27, SlotEdge_1 et _2) : elargie de la meme facon.
-- D'apres le code (origin/main, lu par le Chef de projet) : le mur est deplace en bloc par son pivot (ClientMotionController, NightWallClientSync gardent la place de chaque piece dans le modele) ;
-- NightRoutes ne lit que sa position. Donc ce script ne change NI le pivot, NI les noms, NI les tags, NI les attributs (RiseHeight, CorridorWiden), NI x et y d'aucune piece.
-- Methode : un seul facteur r = (OPEN + MARGE) / (demi-largeur mesuree du modele), applique a z autour de z = 0 :
--   * piece alignee sur les axes dont l'etendue en z est >= 8 (planches, bandes de danger, panneaux, cadres de barricade) : sa taille le long de z x r, son centre z x r ;
--   * piece courte (montants, lumieres d'avertissement, barres) : son centre z x r, taille gardee ;
--   * piece non alignee : centre z x r seulement, listee (a regarder).
-- Le pivot (WorldPivot) du modele et de chaque sous-modele est relu avant et remis apres (le deplacement des pieces ne doit pas le recalculer) ; le script le verifie.
-- Rien devant les vitres, rien dans le hub : x et y inchanges ; le mur reste a x 27, de part et d'autre des montants du hub qui seront decales par map036_hub.luau.
-- DRY_RUN = true par defaut : mesure et plan (largeur avant, apres, pieces par categorie, pivot), rien n'est ecrit. Sauvegarde : ServerStorage/MapBackups/<DATE>_map036_nightwall (clones, tags retires) +
-- attributs Map036N_CF et Map036N_Size sur chaque piece changee ; MODE = "RESTAURER" remet CFrame et taille en place (sans detruire le modele, donc sans toucher aux tags).
-- Garde : DEV (131580149465482) ou LAB (univers 10779757060), Edit seulement. A faire verifier de nuit par Cantin (le mur doit monter et fermer la porte de bord a bord).
local DRY_RUN = true
local MODE = "ELARGIR" -- ou "RESTAURER"
local ABANDONNE = true -- PLAN V2 (13/12) : la chaussee garde ses 128 (porte du hub 129) et les vitrines viennent au bord de la route ; cette etape n est plus necessaire. Mettre false seulement si Clement choisit la variante B (route reduite).
if ABANDONNE then print("[MAP036] etape abandonnee (plan v2 : route 128 gardee). Rien fait."); return end
local DATE = "2026-12-13"
local ETAPE = "map036_nightwall"
local DEV_PLACE_ID = 131580149465482
local LAB_UNIVERSE_ID = 10779757060
local OPEN = 72.2
local MARGE = 2
local COURT = 8 -- une piece dont l'etendue en z est inferieure garde sa taille

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local function f1(x) return string.format("%.2f", x) end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local Tags = game:GetService("CollectionService")
if game.PlaceId ~= DEV_PLACE_ID and game.GameId ~= LAB_UNIVERSE_ID then note("[NIGHTWALL] ARRET : ni le DEV ni le LAB, rien touche."); return fin() end
if game:GetService("RunService"):IsRunning() then note("[NIGHTWALL] ARRET : Play en cours, Edit seulement."); return fin() end
local WRITE = not DRY_RUN
local NOM_SAUV = DATE .. "_" .. ETAPE
local MB = SS:FindFirstChild("MapBackups")
local entry = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Entry")
if not entry then note("[NIGHTWALL] ARRET : Map/Entry absent."); return fin() end
local CIBLES = {}
for _, n in { "NightWall", "NightWallSlot" } do
	local m = entry:FindFirstChild(n)
	if m then CIBLES[#CIBLES + 1] = m else note("! " .. n .. " absent de Map/Entry") end
end
if #CIBLES == 0 then return fin() end
note(("[NIGHTWALL] %s : %s"):format(MODE, WRITE and "ECRITURE" or "DRY_RUN (rien n'est ecrit)"))

local function bz(p)
	local c, s = p.CFrame, p.Size
	local hz = (math.abs(c.RightVector.Z) * s.X + math.abs(c.UpVector.Z) * s.Y + math.abs(c.LookVector.Z) * s.Z) / 2
	return c.Position.Z - hz, c.Position.Z + hz
end
local function mesure(m)
	local z0, z1 = math.huge, -math.huge
	for _, p in m:GetDescendants() do if p:IsA("BasePart") then local a, b = bz(p); if a < z0 then z0 = a end if b > z1 then z1 = b end end end
	return z0, z1
end

if MODE == "RESTAURER" then
	local rec = WRITE and CS:TryBeginRecording("MAP036_nightwall_restaurer")
	local n = 0
	for _, m in CIBLES do
		local piv = m:GetAttribute("Map036N_Pivot")
		for _, p in m:GetDescendants() do
			local cf = p:GetAttribute("Map036N_CF")
			if cf and p:IsA("BasePart") then
				n += 1
				if WRITE then
					local sz = p:GetAttribute("Map036N_Size")
					if sz then p.Size = sz end
					p.CFrame = cf
					p:SetAttribute("Map036N_CF", nil); p:SetAttribute("Map036N_Size", nil)
				end
			end
		end
		if WRITE and piv then m.WorldPivot = piv; m:SetAttribute("Map036N_Pivot", nil) end
	end
	if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("[NIGHTWALL] RESTAURER %s : %d pieces."):format(WRITE and "fait" or "(simulation)", n))
	return fin()
end

-- plan
local HALF_NEW = OPEN + MARGE
local plans = {}
for _, m in CIBLES do
	local z0, z1 = mesure(m)
	local half = math.max(math.abs(z0), math.abs(z1))
	local r = HALF_NEW / half
	local nLong, nCourt, nOblique, nTot = 0, 0, 0, 0
	local liste = {}
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			nTot += 1
			local a, b = bz(p)
			local c = p.CFrame
			local ax
			if math.abs(c.RightVector.Z) > 0.999 then ax = "X" elseif math.abs(c.LookVector.Z) > 0.999 then ax = "Z" elseif math.abs(c.UpVector.Z) > 0.999 then ax = "Y" end
			local kind
			if not ax then kind = "oblique"; nOblique += 1; liste[#liste + 1] = p.Name
			elseif b - a >= COURT then kind = "long"; nLong += 1
			else kind = "court"; nCourt += 1 end
			liste[p] = { kind = kind, ax = ax }
		end
	end
	note(("%s : z %s a %s (largeur %s, demi-largeur %s), cible demi-largeur %s (ouverture %s + marge %s), facteur r = %s ; pieces : %d (dont %d longues, %d courtes, %d obliques)"):format(m.Name, f1(z0), f1(z1), f1(z1 - z0), f1(half), f1(HALF_NEW), f1(OPEN), f1(MARGE), f1(r), nTot, nLong, nCourt, nOblique))
	if nOblique > 0 then note("   ! pieces obliques (centre deplace, taille gardee) : " .. table.concat((function() local t = {} for i, v in ipairs(liste) do t[#t + 1] = v end return t end)(), ", ", 1, math.min(nOblique, 8))) end
	plans[#plans + 1] = { m = m, r = r, info = liste, half = half, z0 = z0, z1 = z1 }
end
-- pivots
for _, P in plans do
	local c = P.m:GetPivot()
	note(("   pivot de %s : (%s ; %s ; %s) conserve ; sous-modeles : %d"):format(P.m.Name, f1(c.X), f1(c.Y), f1(c.Z), (function() local k = 0 for _, d in P.m:GetDescendants() do if d:IsA("Model") then k += 1 end end return k end)()))
end
if not WRITE then
	note("[NIGHTWALL] DRY_RUN termine. Seuil pour continuer : demi-largeur cible = " .. f1(HALF_NEW) .. ", 0 piece oblique non expliquee. Pour ecrire : DRY_RUN = false.")
	return fin()
end

-- ecriture
if not MB then MB = Instance.new("Folder"); MB.Name = "MapBackups"; MB.Parent = SS end
if MB:FindFirstChild(NOM_SAUV) then note("ARRET : MapBackups/" .. NOM_SAUV .. " existe deja (RESTAURER d'abord)."); return fin() end
local bk = Instance.new("Folder"); bk.Name = NOM_SAUV; bk.Parent = MB
local rec = CS:TryBeginRecording("MAP036_nightwall")
for _, P in plans do
	local m = P.m
	local c = m:Clone()
	for _, d in c:GetDescendants() do for _, tg in Tags:GetTags(d) do Tags:RemoveTag(d, tg) end end
	for _, tg in Tags:GetTags(c) do Tags:RemoveTag(c, tg) end
	c.Parent = bk
	local pivs = {}
	local pivModel = m:GetPivot()
	m:SetAttribute("Map036N_Pivot", m.WorldPivot)
	for _, d in m:GetDescendants() do if d:IsA("Model") then pivs[d] = d.WorldPivot end end
	local n = 0
	for p, inf in P.info do
		if typeof(p) == "Instance" then
			p:SetAttribute("Map036N_CF", p.CFrame)
			local c0 = p.CFrame
			local pos = c0.Position
			if inf.kind == "long" then
				p:SetAttribute("Map036N_Size", p.Size)
				local s = p.Size
				if inf.ax == "X" then p.Size = Vector3.new(s.X * P.r, s.Y, s.Z) elseif inf.ax == "Z" then p.Size = Vector3.new(s.X, s.Y, s.Z * P.r) else p.Size = Vector3.new(s.X, s.Y * P.r, s.Z) end
			end
			p.CFrame = CFrame.new(pos.X, pos.Y, pos.Z * P.r) * (c0 - pos)
			n += 1
		end
	end
	m.WorldPivot = m:GetAttribute("Map036N_Pivot")
	for d, pv in pivs do d.WorldPivot = pv end
	local z0, z1 = mesure(m)
	local pivOk = (m:GetPivot().Position - pivModel.Position).Magnitude < 0.01
	note(("%s : %d pieces changees, largeur %s -> %s (demi-largeur %s, cible %s), pivot %s"):format(m.Name, n, f1(P.z1 - P.z0), f1(z1 - z0), f1(math.max(math.abs(z0), math.abs(z1))), f1(HALF_NEW), pivOk and "inchange" or "CHANGE : A REMETTRE"))
	if not pivOk then note("   ! le pivot a bouge : verifier WorldPivot et RESTAURER si besoin") end
end
if rec then CS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note("[NIGHTWALL] FAIT. Suite : map036_hub.luau (NIGHTWALL_OK se regle seul). A verifier de nuit par Cantin : le mur monte et ferme la porte de bord a bord.")
return fin()

--!nocheck
-- MAP-030 : tons des interieurs (revue DA du 10/12 sur MAP028_z3_riche et MAP027_retouches_da_v3).
-- La lumiere de la salle et le verre bleu de la vitre tirent tout vers le mauve / lavande : les cremes paraissent lavande.
-- On compense par des tons plus chauds, en NAPPES (Parts minces, CanCollide/CanQuery/CanTouch = false) posees sur le sol et sous le plafond,
-- jamais en recolorant le Floor ni la coque (contrat, salle mesuree par rayons inchangee).
--   Zone 3 (Noel)        : nappe de sol en planches de bois chaud (sol uni des deux magasins, plus de tenons visibles), nappe de plafond creme chaud.
--   Zone 4 (prehistoire) : nappe de plafond Tapis_Plafond_Z4 (posee par zone4_18 v2) recoloree plus chaud ; sol sable garde.
-- Hauteur de salle : gabarit commun MAP-025, 23,4 entre le dessus du Floor et le dessous du plafond (Z3 : sol 0,45, plafond 23,85 ; Z4 idem).
-- DRY_RUN = true par defaut. MODE = "RESTAURER" retire les nappes de ce script et remet la couleur d'origine de Tapis_Plafond_Z4 (attribut OrigColor).
-- Ne touche que les dossiers d'interieur des 4 magasins (Map028_NoelRiche, Interieur_Z4). Aucun Script, Highlight ni lumiere.
-- A lancer en Edit dans le DEV, sans Play, par l'executant Studio, apres map028_z3_noel_riche et zone4_18 v2 (avant ou apres map029 : les nappes ne bougent pas).

local MODE = "POSER"          -- "POSER" ou "RESTAURER"
local DRY_RUN = true
local DEV_PLACE_ID = 131580149465482
local HAUT_SALLE = 23.4

local PLAN = {
	{ zone = "Zone_3", dossier = "Map028_NoelRiche", sol = { "#B07A4A", Enum.Material.WoodPlanks }, plafond = { "#EBC48C", Enum.Material.SmoothPlastic } },
	{ zone = "Zone_4", dossier = "Interieur_Z4", plafond = { "#E3B27A", Enum.Material.SmoothPlastic }, plafondExistant = "Tapis_Plafond_Z4",
		plafondPar = { Mammoth = "#C9967A" } }, -- v2 (DA du 10/12) : Mammoth Mart (nord) trop orange et sature -> plafond desature
	-- v2 (DA du 10/12) : zone 1 delavee (blanc-lavande, dalle bleu clair) -> sol terracotta comme le trottoir, murs et plafond creme chaud
	-- le sol de zone 1 a des carreaux poses sur le Floor : la nappe est plus haute (dessus a +0,25) pour passer au-dessus
	{ zone = "Zone_1", dossier = "Map029_Etageres", sol = { "#C27A4A", Enum.Material.SmoothPlastic }, solDy = 0.20, murs = "#F4E4C8", plafondInt = "#F7ECD6" },
}
local MURS = { Int_FlancG = true, Int_FlancD = true, Int_Fond = true, InnerWall_L = true, InnerWall_R = true, InnerWall_B = true } -- Int_* (gabarit MAP-025), InnerWall_* (zone 1 ; les _Plinthe ne changent pas)
local PLAFONDS = { Int_Plafond = true, Ceiling = true } -- zone 1 : Ceiling dans Interior (recolore, avec ses Texture : une nappe cacherait les CeilingLight)
local function teinter(d, hex) -- couleur de la piece et de ses Texture / Decal ; origines gardees en attributs
	if d:GetAttribute("Map030_OrigColor") == nil then d:SetAttribute("Map030_OrigColor", d.Color) end
	d.Color = Color3.fromHex(hex)
	if d:IsA("UnionOperation") and not d.UsePartColor then d:SetAttribute("Map030_OrigUPC", false); d.UsePartColor = true end -- sinon la couleur ne se voit pas
	for _, t in d:GetChildren() do
		if t:IsA("Decal") then -- Texture herite de Decal
			if t:GetAttribute("Map030_OrigColor") == nil then t:SetAttribute("Map030_OrigColor", t.Color3) end
			t.Color3 = Color3.fromHex(hex)
		end
	end
end
local NOM_SOL, NOM_PLAF = "Nappe_Sol_M030", "Nappe_Plafond_M030"

local CHS = game:GetService("ChangeHistoryService")
local lignes = {}
local function note(s) lignes[#lignes + 1] = s; print(s) end
local function fin() return table.concat(lignes, "\n") end

if game.PlaceId ~= DEV_PLACE_ID then note("ARRET : pas le DEV (PlaceId " .. game.PlaceId .. ")."); return fin() end
if game:GetService("RunService"):IsRunning() then note("ARRET : Play en cours, Edit seulement."); return fin() end
local map = workspace:FindFirstChild("Map")
if not map then note("ARRET : Workspace/Map absent."); return fin() end

local function storesDe(zoneName, dossier)
	local z = map:FindFirstChild(zoneName)
	local t = {}
	if not z then return t end
	local CSv = game:GetService("CollectionService")
	for _, d in z:GetDescendants() do
		if d.Name == dossier then
			-- le magasin = l'ancetre qui porte le tag NPCStore (en zone 3, le dossier est dans un Model Interior, sous STORE_Z3_*)
			local m = d.Parent
			while m and m ~= z and not CSv:HasTag(m, "NPCStore") do m = m.Parent end
			if m and m ~= z then t[#t + 1] = { m = m, it = d } else note("! " .. d:GetFullName() .. " : aucun ancetre tague NPCStore, saute.") end
		end
	end
	return t
end

local function nappe(it, nom, f, dy, colHex, mat)
	local t = it:FindFirstChild(nom)
	local neuf = t == nil
	if not DRY_RUN then
		if not t then
			t = Instance.new("Part")
			t.Name = nom
			t.Anchored = true
			t.CanCollide = false
			t.CanQuery = false
			t.CanTouch = false
			t.CastShadow = false
			t.TopSurface = Enum.SurfaceType.Smooth
			t.BottomSurface = Enum.SurfaceType.Smooth
			t:SetAttribute("Map030", true)
			t.Parent = it
		end
		t.Size = Vector3.new(math.min(f.Size.X - 0.1, 112.4), 0.1, math.min(f.Size.Z - 0.1, 157.4)) -- jamais plus grand que la salle (le Floor de zone 1 passe sous les murs : 117 x 162)
		t.CFrame = f.CFrame * CFrame.new(0, dy, 0)
		t.Color = Color3.fromHex(colHex)
		t.Material = mat
	end
	return neuf
end

local rec = (not DRY_RUN) and CHS:TryBeginRecording("map030 tons interieurs") or nil
local problemes = 0
for _, P in PLAN do
	local stores = storesDe(P.zone, P.dossier)
	if #stores == 0 then note(("! %s : aucun dossier %s trouve (script d'interieur pas passe ?)."):format(P.zone, P.dossier)); problemes += 1 end
	for _, s in stores do
		local m, it = s.m, s.it
		if MODE == "RESTAURER" then
			local n = 0
			for _, nm in { NOM_SOL, NOM_PLAF } do
				local t = it:FindFirstChild(nm)
				if t and t:GetAttribute("Map030") then n += 1; if not DRY_RUN then t:Destroy() end end -- nappes de ce script : ses propres objets
			end
			local pe = P.plafondExistant and it:FindFirstChild(P.plafondExistant)
			if pe and pe:GetAttribute("OrigColor") then
				n += 1
				if not DRY_RUN then pe.Color = pe:GetAttribute("OrigColor"); pe:SetAttribute("OrigColor", nil) end
			end
			for _, d in m:GetDescendants() do
				local oc = d:GetAttribute("Map030_OrigColor")
				if oc and d:IsA("BasePart") then
					n += 1
					if not DRY_RUN then
						d.Color = oc; d:SetAttribute("Map030_OrigColor", nil)
						if d:GetAttribute("Map030_OrigUPC") == false then d.UsePartColor = false; d:SetAttribute("Map030_OrigUPC", nil) end
					end
				elseif oc and d:IsA("Decal") then if not DRY_RUN then d.Color3 = oc; d:SetAttribute("Map030_OrigColor", nil) end end
			end
			note(("%s RESTAURER%s : %d element(s)."):format(m.Name, DRY_RUN and " (DRY_RUN)" or "", n))
			continue
		end
		local f = m:FindFirstChild("Floor")
		if not (f and f:IsA("BasePart")) then -- sinon le plus grand Floor du magasin (jamais un petit Floor de decor)
			f = nil
			for _, d in m:GetDescendants() do
				if d.Name == "Floor" and d:IsA("BasePart") and (not f or d.Size.X * d.Size.Z > f.Size.X * f.Size.Z) then f = d end
			end
		end
		if not (f and f:IsA("BasePart")) then note("! " .. m.Name .. " : Floor introuvable, magasin saute."); problemes += 1; continue end
		if f.CFrame.UpVector.Y < 0.99 then note("! " .. m.Name .. " : Floor incline, magasin saute."); problemes += 1; continue end
		if f.Size.X > 118 or f.Size.Z > 163 then note(("! %s : Floor %.1f x %.1f plus grand que la salle, magasin saute."):format(m.Name, f.Size.X, f.Size.Z)); problemes += 1; continue end
		local top = f.Size.Y / 2
		-- zone 1 : le sol visible est FloorShop (Interior), pose sur Floor : la nappe se cale sur le plus haut des deux
		local fs = m:FindFirstChild("FloorShop", true)
		if fs and fs:IsA("BasePart") then
			local fsTop = fs.Position.Y + fs.Size.Y / 2 - f.Position.Y
			if fsTop > top then top = fsTop end
		end
		local fait = {}
		if P.sol then
			local neuf = nappe(it, NOM_SOL, f, top + (P.solDy or 0.02), P.sol[1], P.sol[2]) -- dessus a +0,07 (au-dessus d'une eventuelle nappe a +0,06 : aucune face commune)
			fait[#fait + 1] = ("sol %s %s"):format(P.sol[1], neuf and "pose" or "mis a jour")
		end
		if P.plafond then
			local pe = P.plafondExistant and it:FindFirstChild(P.plafondExistant)
			if pe then
				local col = P.plafond[1]
				for k, v in (P.plafondPar or {}) do if string.find(m.Name, k, 1, true) then col = v end end
				if not DRY_RUN then
					if pe:GetAttribute("OrigColor") == nil then pe:SetAttribute("OrigColor", pe.Color) end
					pe.Color = Color3.fromHex(col)
				end
				fait[#fait + 1] = ("plafond existant %s recolore %s (ancienne couleur dans OrigColor)"):format(pe.Name, col)
			else
				local neuf = nappe(it, NOM_PLAF, f, top + HAUT_SALLE - 0.06 - 0.05, P.plafond[1], P.plafond[2])
				fait[#fait + 1] = ("plafond %s %s"):format(P.plafond[1], neuf and "pose" or "mis a jour")
			end
		end
		if P.murs or P.plafondInt then
			local nM, plafTrouve = 0, false
			for _, d in m:GetDescendants() do
				local hex = (MURS[d.Name] and P.murs) or (PLAFONDS[d.Name] and P.plafondInt) or nil
				if hex and d:IsA("BasePart") then
					nM += 1
					if PLAFONDS[d.Name] then plafTrouve = true end
					if not DRY_RUN then teinter(d, hex) end
				end
			end
			fait[#fait + 1] = ("%d mur(s)/plafond recolore(s) (Int_*, InnerWall_*, Ceiling ; couleur d'origine dans Map030_OrigColor)"):format(nM)
			if P.plafondInt and not plafTrouve then
				local neuf = nappe(it, NOM_PLAF, f, top + HAUT_SALLE - 0.06 - 0.05, P.plafondInt, Enum.Material.SmoothPlastic)
				fait[#fait + 1] = ("ni Int_Plafond ni Ceiling : nappe de plafond %s %s"):format(P.plafondInt, neuf and "posee" or "mise a jour")
			end
			if nM == 0 then note("! " .. m.Name .. " : aucun mur ni plafond connu (Int_*, InnerWall_L/R/B, Ceiling) : rien recolore.") end
		end
		note(("%s : %s%s"):format(m.Name, table.concat(fait, " ; "), DRY_RUN and " (DRY_RUN, rien ecrit)" or ""))
	end
end
if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
note(("[map030] %s : %d probleme(s)."):format(DRY_RUN and "DRY_RUN" or "ECRITURE", problemes))
return fin()

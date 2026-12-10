--!nocheck
-- MAP-013 (10/12), script 03 : l'interieur des deux navires de la zone 2 « moins hangar moderne ».
--
-- CE QUE LA LECTURE DES FICHIERS A MONTRE : la salle posee dans le DEV est deja la phase 1d (zone2_navire_salle_pirate.luau, lancee le 07/12) : planches, bois sombre,
-- 6 rateliers muraux, 3 gondoles, 11 ilots, produits de pirates (rhum, poudre, boulets, cartes, tresor, sabres, tricornes...), lanternes de bronze, canons, ancre.
-- Le « bureau moderne bleu aux neons blancs » de la capture z2_navire_nord_rideau_leve vient donc d'AILLEURS : (1) le verre de la vitre, clone de celui de la zone 3,
-- teinte « BFE6FF » (bleu glace) a 55 % de transparence : tout l'interieur passe au bleu ; (2) les verres des lanternes, en Neon creme #FFE2A8, qui brillent en
-- grands rectangles BLANCS sous ce verre bleu. Ce script traite ces deux causes et cherche le reste (neons blancs, pieces bleu vif) sans rien supposer :
--   a. Window et morceaux de WindowFractured : couleur du verre BFE6FF -> verre clair teinte parchemin #EBDDB5 (la transparence ne change pas) ;
--   b. verres des lanternes (Salle_Z2/Lanternes, Neon) : creme -> ambre #FF9A3C ; PointLight (eteintes) : couleur ambre #FFB45A, Enabled non touche ;
--   c. tout autre Neon blanc au plafond (hors Lanternes) : retire (copie dans la sauvegarde) ; Neon blanc plus bas : passe en ambre ;
--   d. pieces bleu vif ou bleu clair (teinte 0,50 a 0,72, saturation >= 0,30, valeur >= 0,40) : parchemin #C9B58A (clair) ou bois #6A402B (sombre). Le bleu marine
--      sombre de la palette (#34465E, valeur 0,37) n'est PAS touche : c'est le mur de cale du navire 2.
-- Aucune piece n'est ajoutee : l'interieur a deja 1 160 pieces par navire. Les 10 ShelfSlot, les 10 plots, les colis temoins, Collision_Coque : non touches.
-- Chaque couleur changee garde l'ancienne dans l'attribut MAP013C_ColorAvant (RESTAURER = true la remet). DRY_RUN = true par defaut : tout est compte, rien n'est ecrit.
-- Sauvegarde : ServerStorage/MapBackups/<DATE>_map013_03_interieur/<navire>/ (clones des pieces retirees, du Window). Edit, sans Play, jeton DEV. Ctrl+Z possible.
-- Aucun Script, aucun Highlight, aucune lumiere creee ou allumee. Lighting non touche (l'ambiance se propose a Cantin).
local DRY_RUN = true
local RESTAURER = false
local DATE = "2026-12-10"
local ETAPE = "map013_03_interieur"
local DEV_PLACE_ID = 131580149465482

local VERRE = "#EBDDB5"
local LANTERNE = "#FF9A3C"
local LUMIERE = "#FFB45A"
local PARCHEMIN = "#C9B58A"
local BOIS = "#6A402B"
local PLAFOND_Y = 20.0 -- au-dessus : plafond (le plafond de la salle est a y 23,95)
local MAX_LISTE = 8

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
local nOk, nEchec = 0, 0
local function check(cond, msg)
	if cond then nOk += 1; note("[OK] " .. msg) else nEchec += 1; note("[ECHEC] " .. msg) end
	return cond
end
if game.PlaceId ~= DEV_PLACE_ID then
	note(("[MAP013C %s] ARRET : ce n'est pas le DEV (PlaceId %d au lieu de %d), rien n'a ete touche."):format(ETAPE, game.PlaceId, DEV_PLACE_ID))
	return fin()
end
local SS = game:GetService("ServerStorage")
local CS = game:GetService("ChangeHistoryService")
local CollectionService = game:GetService("CollectionService")
local function waypoint(s) pcall(function() CS:SetWaypoint(s) end) end
note(("[MAP013C %s] interieur pirate : %s%s"):format(ETAPE, RESTAURER and "RESTAURER les couleurs, " or "", DRY_RUN and "DRY_RUN (rien n'est ecrit)" or "ECRITURE"))

local map = workspace:FindFirstChild("Map")
if not map then note("ARRET : Workspace/Map absent."); return fin() end
local SHIPS = { "STORE_Z2_NavireNord", "STORE_Z2_NavireSud" }
local VERRE_ANCIEN = Color3.fromHex("BFE6FF")

local function rangerTags(racine)
	local liste = { racine }
	for _, d in racine:GetDescendants() do liste[#liste + 1] = d end
	for _, x in liste do
		local tags = CollectionService:GetTags(x)
		if #tags > 0 then
			x:SetAttribute("TagsSauvegarde", table.concat(tags, ","))
			for _, t in tags do CollectionService:RemoveTag(x, t) end
		end
	end
end
local function proche(a, b) return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) < 0.06 end
local function dans(inst, nom) -- inst est-il sous un dossier du nom donne
	local p = inst.Parent
	while p do
		if p.Name == nom then return true end
		p = p.Parent
	end
	return false
end

-- RESTAURER ------------------------------------------------------------------------------------------------
if RESTAURER then
	waypoint("MAP013C 03 avant restauration")
	local n = 0
	for _, nm in SHIPS do
		local ship = map:FindFirstChild(nm, true)
		if ship then
			for _, d in ship:GetDescendants() do
				local c = d:GetAttribute("MAP013C_ColorAvant")
				if typeof(c) == "Color3" then
					if not DRY_RUN then d.Color = c; d:SetAttribute("MAP013C_ColorAvant", nil) end
					n += 1
				end
				local lc = d:GetAttribute("MAP013C_LightAvant")
				if typeof(lc) == "Color3" and d:IsA("Light") then
					if not DRY_RUN then d.Color = lc; d:SetAttribute("MAP013C_LightAvant", nil) end
					n += 1
				end
			end
		end
	end
	note(("%d couleur(s) %s. Les pieces retirees sont dans la sauvegarde (a remettre a la main)."):format(n, DRY_RUN and "seraient remises" or "remises"))
	waypoint("MAP013C 03 apres restauration")
	return fin()
end

-- audit ---------------------------------------------------------------------------------------------------------
local plans = {}
local blocage = false
for _, n in SHIPS do
	local ship = map:FindFirstChild(n, true)
	if not ship then note("ARRET : " .. n .. " introuvable."); return fin() end
	local salle = ship:FindFirstChild("Salle_Z2")
	if not salle then note("ARRET : " .. n .. " n'a pas de Salle_Z2 (relancer zone2_navire_salle_pirate.luau, hors de cette tache)."); return fin() end
	note("--- " .. n)
	local noms = {}
	for _, f in salle:GetChildren() do noms[#noms + 1] = ("%s=%d"):format(f.Name, #f:GetDescendants()) end
	note("  Salle_Z2 : " .. table.concat(noms, ", "))
	for _, f in { "Etageres", "Gondoles", "Ilots", "Produits", "Lanternes", "Plots" } do
		if not check(salle:FindFirstChild(f) ~= nil, ("%s : dossier %s present (rayons garnis, lanternes, plots)"):format(n, f)) then blocage = true end
	end
	local slots = 0
	for i = 1, 10 do if ship:FindFirstChild(("ShelfSlot_%02d"):format(i), true) then slots += 1 end end
	check(slots == 10, ("%s : 10 ShelfSlot sur 10 (%d)"):format(n, slots))
	local P = { ship = ship, salle = salle, win = ship:FindFirstChild("Window", true), wf = ship:FindFirstChild("WindowFractured", true),
		verre = {}, lanternes = {}, lumieres = {}, neonsPlafond = {}, neonsBas = {}, bleus = {} }
	local nParts, nLights, nNeon = 0, 0, 0
	for _, d in salle:GetDescendants() do
		if d:IsA("Light") then
			nLights += 1
			P.lumieres[#P.lumieres + 1] = d
		elseif d:IsA("BasePart") then
			nParts += 1
			local inLant = dans(d, "Lanternes")
			if d.Material == Enum.Material.Neon then
				nNeon += 1
				if inLant then
					if not proche(d.Color, Color3.fromHex(LANTERNE)) then P.lanternes[#P.lanternes + 1] = d end
				else
					local c = d.Color
					local blanc = math.min(c.R, c.G, c.B) >= 0.7
					if blanc then
						if d.Position.Y >= PLAFOND_Y then P.neonsPlafond[#P.neonsPlafond + 1] = d else P.neonsBas[#P.neonsBas + 1] = d end
					end
				end
			end
			if not inLant and d.Material ~= Enum.Material.Neon and not dans(d, "Plots") and not string.find(d.Name, "^Colis_Temoin") then
				local h, s, v = d.Color:ToHSV()
				if h >= 0.50 and h <= 0.72 and s >= 0.30 and v >= 0.40 then P.bleus[#P.bleus + 1] = d end
			end
		end
	end
	note(("  pieces %d, dont Neon %d ; PointLight/lumieres %d"):format(nParts, nNeon, nLights))
	note(("  a traiter : %d verre(s) de lanterne creme -> ambre ; %d lumiere(s) -> ambre ; %d neon(s) blanc(s) au plafond (hors lanternes) a RETIRER ; %d neon(s) blanc(s) plus bas -> ambre ; %d piece(s) bleu vif -> parchemin ou bois"):format(
		#P.lanternes, #P.lumieres, #P.neonsPlafond, #P.neonsBas, #P.bleus))
	local function liste(t, titre)
		if #t == 0 then return end
		local l = {}
		for i = 1, math.min(#t, MAX_LISTE) do
			local d = t[i]
			l[#l + 1] = ("%s (%s #%s)"):format(d.Name, d.Material.Name, d.Color:ToHex())
		end
		note(("  %s : %s%s"):format(titre, table.concat(l, "; "), #t > MAX_LISTE and (" ... (+" .. (#t - MAX_LISTE) .. ")") or ""))
	end
	liste(P.neonsPlafond, "neons blancs au plafond")
	liste(P.neonsBas, "neons blancs plus bas")
	liste(P.bleus, "pieces bleu vif")
	if P.win then
		note(("  Window : couleur #%s, matiere %s, transparence %.2f, reflet %.2f"):format(P.win.Color:ToHex(), P.win.Material.Name, P.win.Transparency, P.win.Reflectance))
	end
	plans[n] = P
end
if blocage then
	note("ARRET : une salle n'est pas la 1d complete, rien n'est ecrit. Rendre le rapport au Chef.")
	return fin()
end

if DRY_RUN then
	note(("DRY_RUN termine : %d [OK], %d [ECHEC]. Rien n'a ete ecrit. Mettre DRY_RUN = false pour ecrire."):format(nOk, nEchec))
	return fin()
end
if nEchec > 0 then note("ARRET : au moins un [ECHEC], rien n'est ecrit."); return fin() end

-- ecriture ----------------------------------------------------------------------------------------------------
waypoint("MAP013C 03 avant")
local mb = SS:FindFirstChild("MapBackups")
if not mb then mb = Instance.new("Folder"); mb.Name = "MapBackups"; mb.Parent = SS end
local bname = ("%s_%s"):format(DATE, ETAPE)
if mb:FindFirstChild(bname) then bname = bname .. "_" .. os.date("%H%M") end
local bfold = Instance.new("Folder"); bfold.Name = bname; bfold.Parent = mb
note("sauvegarde : ServerStorage/MapBackups/" .. bname)

local function recolor(d, hex)
	if d:GetAttribute("MAP013C_ColorAvant") == nil then d:SetAttribute("MAP013C_ColorAvant", d.Color) end
	d.Color = Color3.fromHex(hex)
end

for _, n in SHIPS do
	local P = plans[n]
	note("--- ecriture " .. n)
	local f = Instance.new("Folder"); f.Name = n; f.Parent = bfold
	-- a. verre
	local nv = 0
	if P.win and proche(P.win.Color, VERRE_ANCIEN) then
		local c = P.win:Clone(); rangerTags(c); c.Name = "Window"; c.Parent = f
		recolor(P.win, VERRE)
		P.win.Reflectance = math.min(P.win.Reflectance, 0.08)
		nv += 1
	end
	if P.wf then
		for _, s in P.wf:GetChildren() do
			if s:IsA("BasePart") and proche(s.Color, VERRE_ANCIEN) then recolor(s, VERRE); nv += 1 end
		end
	end
	note(("  verre : %d piece(s) en #%s"):format(nv, VERRE:sub(2)))
	-- b. lanternes et lumieres
	for _, d in P.lanternes do recolor(d, LANTERNE) end
	for _, l in P.lumieres do
		if l:GetAttribute("MAP013C_LightAvant") == nil then l:SetAttribute("MAP013C_LightAvant", l.Color) end
		l.Color = Color3.fromHex(LUMIERE)
	end
	note(("  %d verre(s) de lanterne en ambre, %d lumiere(s) recolorees (Enabled non touche)"):format(#P.lanternes, #P.lumieres))
	-- c. neons blancs
	local ret = 0
	for _, d in P.neonsPlafond do
		local c = d:Clone(); rangerTags(c); c:SetAttribute("BackupParent", d.Parent:GetFullName()); c.Parent = f
		d:Destroy()
		ret += 1
	end
	for _, d in P.neonsBas do recolor(d, LANTERNE) end
	note(("  %d neon(s) blanc(s) du plafond retire(s), %d plus bas en ambre"):format(ret, #P.neonsBas))
	-- d. bleus
	for _, d in P.bleus do
		local _, _, v = d.Color:ToHSV()
		recolor(d, v >= 0.7 and PARCHEMIN or BOIS)
	end
	note(("  %d piece(s) bleue(s) reteintes"):format(#P.bleus))
end

-- controles -----------------------------------------------------------------------------------------------------
note("--- controles")
for _, n in SHIPS do
	local ship = map:FindFirstChild(n, true)
	local salle = ship:FindFirstChild("Salle_Z2")
	local blancs, bleus, scripts = 0, 0, 0
	for _, d in salle:GetDescendants() do
		if d:IsA("BasePart") and not dans(d, "Lanternes") then
			if d.Material == Enum.Material.Neon and math.min(d.Color.R, d.Color.G, d.Color.B) >= 0.7 then blancs += 1 end
			if d.Material ~= Enum.Material.Neon and not dans(d, "Plots") and not string.find(d.Name, "^Colis_Temoin") then
				local h, s, v = d.Color:ToHSV()
				if h >= 0.50 and h <= 0.72 and s >= 0.30 and v >= 0.40 then bleus += 1 end
			end
		end
		if d:IsA("LuaSourceContainer") or d:IsA("Highlight") then scripts += 1 end
	end
	check(blancs == 0, n .. " : 0 neon blanc dans la salle")
	check(bleus == 0, n .. " : 0 piece bleu vif dans la salle")
	check(scripts == 0, n .. " : aucun script ni Highlight")
	local slots = 0
	for i = 1, 10 do if ship:FindFirstChild(("ShelfSlot_%02d"):format(i), true) then slots += 1 end end
	check(slots == 10, n .. " : 10 ShelfSlot gardes")
end
waypoint("MAP013C 03 apres")
note(("[MAP013C %s] termine : %d [OK], %d [ECHEC]"):format(ETAPE, nOk, nEchec))
return fin()

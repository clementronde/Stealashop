--!nocheck
-- map032_01 (MAP-032 point 1, retours de Clement du 12/12 : « Retirer les fausses caisses dans la zone 2 »).
-- Les joueurs prennent des caisses decoratives de la zone 2 (port pirate) pour de vrais colis BOX_Z2_*. Ce script les retire (rien n'est detruit :
-- les pieces vont dans ServerStorage/MapBackups/2026-12-12_map032_01_fausses_caisses_z2, avec leur ancien parent ; MODE = "RESTAURER" les remet).
--
-- CE QUI EST RETIRE (jamais ce qui porte un tag, un enfant ou un nom du contrat) :
--   1. Colis_Temoin_01..10 (Plots des 2 navires) : cubes gris 2 x 2 x 2 (SmoothPlastic #9AA0A8) poses a l'emplacement de chaque ShelfSlot, du meme gris que
--      le colis Common de zone 2 (#B0B7C3) ; ils restent visibles quand le vrai colis est pris ou ouvert ;
--   2. Produits/Caisse001.. (rayons, ~20 par navire) : caisses de bois 2 x 1,2 x 2,2, de la taille d'un colis Z2 ;
--   3. Decor/AmasN_Caisse (3 par navire) : caisses de bois 2,8 x 2,6 x 2,8 en tas de tonneaux et de caisses ;
--   4. Gondoles/PileN_CaisseM, si encore la (anciennes piles de 6,3 x 1,95 x 5,77 : rangees plates, gardees si elles ne sont pas cubiques) ;
--   5. Plage (Map/Zone_2, hors Navires) : Caisse, Caisseb, Caissec (+ les 8 WedgePart de chanfrein) au pied du mat `Reperes/04_Mat_*` : deux caisses
--      orange 2,2 x 2,2 empilees (SmoothPlastic #AB622F), a ~12 studs de la rue.
-- CE QUI EST TRAITE A PART : Ilots/IlotNN_Caisse1..4 (2,8 x 2,55 x 2,8) tiennent le plateau de l'ilot (6,6 x 6,6) : les retirer le ferait flotter.
--   ILOTS = "PIEDS" : chaque caisse devient un pied de 1,2 x 2,55 x 1,2 (meme centre, renomme IlotNN_PiedM ; ancienne taille et ancien nom dans des attributs) ;
--   ILOTS = "GARDER" : on ne touche pas.
-- CE QUI EST GARDE (liste dans le rapport) : tonneaux (Tonneau*, Amas*_Tonneau*, Tonnelet*), coffres au tresor (Coffre*, Coffret*), canons, jarres, sacs.
--   Un coffre n'a pas la forme d'un colis (4,6 x 2,4 x 2,9, couvercle bombe, sangles et or) ; un coffret est long (1,6 x 0,9 x 2,4) avec une bande d'or.
-- Rien devant les vitres n'est touche. Aucun nom du contrat (ShelfSlot_*, Plot_NN, BOX_*, ShelfBox*, Window, Door, Bounds, GuardSpawn, SignPart...) n'est modifie.
-- DRY_RUN = true : liste seulement. Garde DEV (place 131580149465482) : PROD refusee. Aucun Script, aucun Highlight.

local DRY_RUN = true
local MODE = "RETIRER" -- ou "RESTAURER"
local ILOTS = "PIEDS" -- "PIEDS" ou "GARDER"
local PLAGE = true -- retire aussi les caisses de la plage
local DEV_PLACE_ID = 131580149465482
local NOM = "2026-12-12_map032_01_fausses_caisses_z2"

local out = {}
local function note(s) out[#out + 1] = s end
local function fin() local r = table.concat(out, "\n"); print(r); return r end
if game.PlaceId ~= DEV_PLACE_ID then note("! place " .. game.PlaceId .. " : DEV seulement (131580149465482)"); return fin() end
if game:GetService("RunService"):IsRunning() then note("! Play en cours : Edit seulement"); return fin() end

local CS = game:GetService("CollectionService")
local CH = game:GetService("ChangeHistoryService")
local SS = game:GetService("ServerStorage")
local map = workspace:FindFirstChild("Map")
local z2 = map and map:FindFirstChild("Zone_2")
if not z2 then note("! Workspace/Map/Zone_2 absent"); return fin() end

local mb = SS:FindFirstChild("MapBackups")
local backup = mb and mb:FindFirstChild(NOM)

-- ---------------------------------------------------------------------------------------------------- restauration
if MODE == "RESTAURER" then
	if not backup then note("! sauvegarde " .. NOM .. " introuvable : rien a restaurer"); return fin() end
	local retires, parents = backup:FindFirstChild("Retires"), backup:FindFirstChild("Parents")
	local rec = (not DRY_RUN) and CH:TryBeginRecording("map032_01 restaurer") or nil
	local nb, nbad = 0, 0
	if retires and parents then
		local byIdx = {}
		for _, p in retires:GetChildren() do byIdx[p:GetAttribute("Map032_Idx")] = p end
		for _, ov in parents:GetChildren() do
			local p = byIdx[tonumber(ov.Name)]
			if p and ov.Value then
				nb += 1
				note(("  remet %s dans %s"):format(p.Name, ov.Value:GetFullName()))
				if not DRY_RUN then p:SetAttribute("Map032_Idx", nil); p.Parent = ov.Value end
			else
				nbad += 1; note("! parent ou piece introuvable pour l'index " .. ov.Name)
			end
		end
	end
	-- pieds d'ilots : retour a la taille et au nom d'origine
	for _, d in z2:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("Map032_OrigSize") then
			nb += 1
			note("  ilot " .. d:GetFullName() .. " : retour a " .. tostring(d:GetAttribute("Map032_OrigSize")))
			if not DRY_RUN then
				d.Size = d:GetAttribute("Map032_OrigSize")
				d.Name = d:GetAttribute("Map032_OrigName") or d.Name
				d:SetAttribute("Map032_OrigSize", nil); d:SetAttribute("Map032_OrigName", nil)
			end
		end
	end
	if rec then CH:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
	note(("[map032_01] RESTAURER %s : %d element(s), %d probleme(s)"):format(DRY_RUN and "(DRY_RUN)" or "ecrit", nb, nbad))
	return fin()
end

-- ---------------------------------------------------------------------------------------------------- outils
local CONTRACT_TAGS = { ShelfBox = true, ShelfItem = true, CarriedItem = true, FloorItem = true, DisplayItem = true, NPCStore = true, ShopGlass = true }
local CONTRACT_NAME = { "^ShelfSlot_", "^BOX_", "^ShelfBox", "^ShelfItem", "^Plot_%d", "^Window", "^Door", "^Bounds$", "^GuardSpawn", "^SignPart", "^Shutter", "^Shard_", "^InfoPoint", "^ReqSignPoint", "^HealthBarPoint" }
local function contractName(n)
	for _, pat in CONTRACT_NAME do if n:match(pat) then return true end end
	return false
end
-- vrai si la piece est protegee : tag de code, enfants (attachement ShelfSlot, decal, lumiere), nom du contrat, ou dans un ensemble du contrat.
local function protegee(p)
	if #p:GetChildren() > 0 then return "a des enfants" end
	if contractName(p.Name) then return "nom du contrat" end
	for _, t in CS:GetTags(p) do if CONTRACT_TAGS[t] then return "tag " .. t end end
	local a = p.Parent
	while a and a ~= z2 and a ~= workspace do
		if contractName(a.Name) and a.Name ~= "Bounds" then return "dans " .. a.Name end
		a = a.Parent
	end
	return nil
end
local function dims(p) local s = p.Size; return math.max(s.X, s.Y, s.Z), math.min(s.X, s.Y, s.Z) end
-- cubique : un colis ressemble a un volume de 1 a 3,6 studs, ratio plus grand / plus petit <= 3.
local function cubique(p)
	if not p:IsA("BasePart") then return false end
	local mx, mn = dims(p)
	return mx <= 3.6 and mn >= 0.85 and mx / mn <= 3
end
local function chemin(p) return (p:GetFullName():gsub("^Workspace%.Map%.Zone_2%.", "")) end

local liste, ilots, garde, avoir, ecarts = {}, {}, {}, {}, {}
local function classer(p, genre)
	local pr = protegee(p)
	if pr then ecarts[#ecarts + 1] = ("%s (%s) : %s"):format(chemin(p), genre, pr); return end
	if genre == "ilot" then
		if cubique(p) then ilots[#ilots + 1] = p else garde[#garde + 1] = p end
	elseif cubique(p) or genre == "temoin" or genre == "plage" then
		liste[#liste + 1] = { Part = p, Genre = genre }
	else
		garde[#garde + 1] = p
		note(("  garde (forme non cubique %s x %s x %s) : %s"):format(("%.1f"):format(p.Size.X), ("%.1f"):format(p.Size.Y), ("%.1f"):format(p.Size.Z), chemin(p)))
	end
end

local navires = z2:FindFirstChild("Navires")
local nTon, nCof, nCoffret = 0, 0, 0
for _, d in z2:GetDescendants() do
	if not d:IsA("BasePart") then continue end
	local n = d.Name
	local dansNavire = navires ~= nil and d:IsDescendantOf(navires)
	if dansNavire then
		if n:match("^Colis_Temoin_%d+$") then classer(d, "temoin")
		elseif n:match("^Caisse%d+$") and d.Parent and d.Parent.Name == "Produits" then classer(d, "produit")
		elseif n:match("^Amas%d+_Caisse$") then classer(d, "amas")
		elseif n:match("^Pile%d+_Caisse%d+$") then classer(d, "pile")
		elseif n:match("^Ilot%d+_Caisse%d+$") then classer(d, "ilot")
		elseif n:lower():match("caisse") or n:lower():match("crate") or n:lower():match("cargo") or n:lower():match("colis") then
			if not n:match("^LampeColis") then avoir[#avoir + 1] = chemin(d) .. " (nom de caisse non prevu)" end
		elseif n:match("^Tonneau") or n:match("_Tonneau") or n:match("^Tonnelet") then nTon += 1
		elseif n:match("^Coffret") then nCoffret += 1
		elseif n:match("^Coffre") then nCof += 1
		end
	elseif PLAGE and n:match("^Caisse[bc]?$") then
		classer(d, "plage")
	elseif n:match("^Tonneau") then nTon += 1
	elseif n:match("^Coffre") then nCof += 1
	elseif n:lower():match("caisse") or n:lower():match("crate") then
		avoir[#avoir + 1] = chemin(d) .. " (nom de caisse hors navires)"
	end
end

-- repere par la forme : pieces cubiques de bois ou gris dans la salle qui ne portent aucun nom de caisse (jamais retirees seules, a regarder)
if navires then
	local n = 0
	for _, d in navires:GetDescendants() do
		if d:IsA("Part") and d.Shape == Enum.PartType.Block and n < 40 then
			local mx, mn = dims(d)
			if mx <= 3.2 and mn >= 1.2 and mx / mn <= 1.5 and not d.Name:match("Caisse") and not d.Name:match("Colis_Temoin") and not d.Name:match("^Plot_") and not d.Name:match("Tonneau") and not d.Name:match("Coffre") and d.Transparency < 0.9 and d:FindFirstAncestor("Salle_Z2") then
				local m = d.Material
				if m == Enum.Material.WoodPlanks or m == Enum.Material.Wood then
					n += 1
					avoir[#avoir + 1] = ("%s (cube %.1f x %.1f x %.1f, %s) : forme de caisse, nom different"):format(chemin(d), d.Size.X, d.Size.Y, d.Size.Z, tostring(m):gsub("Enum.Material.", ""))
				end
			end
		end
	end
end

-- ---------------------------------------------------------------------------------------------------- rapport
local par = {}
for _, e in liste do par[e.Genre] = (par[e.Genre] or 0) + 1 end
note(("== MAP-032 point 1 : fausses caisses de la zone 2 (%s, ILOTS = %s, PLAGE = %s)"):format(DRY_RUN and "DRY_RUN" or "ECRITURE", ILOTS, tostring(PLAGE)))
note(("  a retirer : %d  (temoins %d, produits %d, amas %d, piles %d, plage %d)"):format(#liste, par.temoin or 0, par.produit or 0, par.amas or 0, par.pile or 0, par.plage or 0))
note(("  ilots : %d caisses sous plateau -> %s"):format(#ilots, ILOTS == "PIEDS" and "pieds 1,2 x h x 1,2" or "gardees"))
note(("  gardes : tonneaux %d, coffres %d, coffrets %d, pieces non cubiques %d"):format(nTon, nCof, nCoffret, #garde))
for _, e in ecarts do note("! protegee, jamais touchee : " .. e) end
for i, s in avoir do if i <= 60 then note("  A VOIR (non retire) : " .. s) end end
if #avoir > 60 then note(("  ... et %d autres a voir"):format(#avoir - 60)) end
for i, e in liste do if i <= 25 or DRY_RUN and i % 10 == 0 then note(("   - %s [%s] %.1f x %.1f x %.1f"):format(chemin(e.Part), e.Genre, e.Part.Size.X, e.Part.Size.Y, e.Part.Size.Z)) end end

if DRY_RUN then note("[map032_01] DRY_RUN : rien n'est ecrit. Passer DRY_RUN = false apres lecture."); return fin() end
if backup then note("! la sauvegarde " .. NOM .. " existe deja : la renommer ou la retirer d'abord (RESTAURER d'abord si c'est un essai)"); return fin() end

-- ---------------------------------------------------------------------------------------------------- ecriture
local rec = CH:TryBeginRecording("map032_01 fausses caisses zone 2")
local ok, err = pcall(function()
	mb = mb or Instance.new("Folder")
	if not mb.Parent then mb.Name = "MapBackups"; mb.Parent = SS end
	backup = Instance.new("Folder"); backup.Name = NOM; backup.Parent = mb
	local retires = Instance.new("Folder"); retires.Name = "Retires"; retires.Parent = backup
	local parents = Instance.new("Folder"); parents.Name = "Parents"; parents.Parent = backup
	for i, e in liste do
		local ov = Instance.new("ObjectValue"); ov.Name = tostring(i); ov.Value = e.Part.Parent; ov.Parent = parents
		e.Part:SetAttribute("Map032_Idx", i)
		e.Part.Parent = retires
	end
	if ILOTS == "PIEDS" then
		for _, p in ilots do
			p:SetAttribute("Map032_OrigSize", p.Size)
			p:SetAttribute("Map032_OrigName", p.Name)
			p.Size = Vector3.new(1.2, p.Size.Y, 1.2)
			p.Name = (p.Name:gsub("_Caisse", "_Pied"))
		end
	end
end)
if rec then CH:FinishRecording(rec, ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel) end
if not ok then note("! ERREUR : " .. tostring(err)) else
	note(("[map032_01] ecrit : %d piece(s) retiree(s) (sauvegarde %s), %d pied(s) d'ilot. Contrat intact : aucune piece protegee touchee."):format(#liste, NOM, ILOTS == "PIEDS" and #ilots or 0))
end
return fin()
